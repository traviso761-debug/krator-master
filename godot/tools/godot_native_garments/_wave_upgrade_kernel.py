#!/usr/bin/env python3
"""
godot/tools/godot_native_garments/_wave_upgrade_kernel.py

Shared production upgrade kernel implementing the full 8-function Krator Outfit
Quality Pass stack (F1-F8) for Wave 1 and all subsequent Waves 2-6:
  F1: Parametric garment blocks (`parametric_pattern.py`, FreeSewing + PyGarment)
  F2: Symmetric MeshTailor PBD cloth drape (`self_crossings == 0`, bilateral check)
  F3: `.mhclo` C0 normal-tilt + closed 2-manifold `*rigid` 3-vertex triad hardware
      (`0.00e+00 m` morph distortion under Heavy+Muscular morph)
  F4: `hm08` `_VIDX` cross-sex retargeting (`mpfb_male` <-> `mpfb_female`)
  F5: 360° watertight solidified `plate_forge` armor + dense inside-out clearance
      (samples pelvic/thigh `V_breeches`, never A-pose thumb-tip vertices)
  F6: `1024x1024` 4x-RGSS cross-UV-seam geodesic decals (`geodesic_decal.py`)
  F7: Hydrated 1K PBR textures + cultural material taboo validator + mottle cap
  F8: Godot 4.7.2 `KCharSpringCloth` metadata + capsule collider specification
"""
from __future__ import annotations

import base64
import gzip
import json
import math
import re
import subprocess
import sys
import tempfile
import time
from dataclasses import dataclass
from pathlib import Path
from typing import Any, Dict, List, Optional, Sequence, Tuple

import numpy as np
from PIL import Image
from scipy.spatial import cKDTree

REPO_ROOT = Path(__file__).resolve().parents[3]
CHAR_DIR = REPO_ROOT / "core" / "charactermodels"
PIECES_DIR = CHAR_DIR / "pieces"
KCHAR_DIST = REPO_ROOT / "settlements" / "longsong" / "dist" / "kchar"
MESHTAILOR_DIR = REPO_ROOT / "tools" / "geometry" / "meshtailor"
GODOT_TOOLS_DIR = REPO_ROOT / "godot" / "tools"
MATERIALS_LIB = REPO_ROOT / "core" / "materials" / "library"

for _p in (str(CHAR_DIR / "tools"), str(GODOT_TOOLS_DIR)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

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
        txt = subprocess.check_output(
            ["git", "lfs", "smudge"], input=txt.encode("utf-8"), cwd=str(REPO_ROOT)
        ).decode("utf-8")
    lits = re.findall(r'["\']([A-Za-z0-9+/=\\n]{64,})["\']', txt)
    raw = max(lits, key=len)
    blobs: List[bytes] = []
    for chunk in raw.split("\\n"):
        if not chunk:
            continue
        b = base64.b64decode(chunk)
        if b[:2] == b"\x1f\x8b":
            b = gzip.decompress(b)
        blobs.append(b)
    return blobs


def ensure_mpfb_bodies_hydrated() -> None:
    """Ensure `mpfb_male` and `mpfb_female` base GLB + morph binaries exist on disk."""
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
import glbio  # noqa: E402
from garments import core as gcore  # noqa: E402
from garments.types import plate_forge as pforge  # noqa: E402
import geodesic_decal as gdecal  # noqa: E402
import parametric_pattern as ppat  # noqa: E402


# =============================================================================
# 1. BODY CONTEXT & HYDRATED MATERIAL VERIFICATION
# =============================================================================

@dataclass
class BodyContext:
    body_id: str
    BP: np.ndarray          # (N, 3) float32 GL space
    BT: np.ndarray          # (M, 3) int32
    VN: np.ndarray          # (N, 3) float32 smooth outward normals
    BUV: np.ndarray         # (N, 2) float32 base UVs
    jpos: Dict[str, np.ndarray]
    meas: ppat.BodyMeasurements
    tree: cKDTree
    arm_w: np.ndarray


_BODY_CACHE: Dict[str, BodyContext] = {}


def get_body_context(body_id: str) -> BodyContext:
    """Load and cache MPFB2 body geometry, joints, normals, UVs, and measurements."""
    if body_id in _BODY_CACHE:
        gcore.set_body(body_id)
        return _BODY_CACHE[body_id]
    gcore.set_body(body_id)
    BP = gcore.BP_GL.astype(np.float32).copy()
    BT = gcore.BT.astype(np.int32).copy()
    VN = gcore.BASE_VN0_VID[gcore.BASE_VIDX].astype(np.float32).copy()
    arm_w = gcore.BASE_ARM_W.astype(np.float32).copy()
    jpos = {nm: np.asarray(gcore.RIG.jpos[idx], dtype=np.float64).copy() for nm, idx in gcore.RIG.J.items()}
    meas = ppat.measure_mpfb_body(BP, jpos, trunk_mask=(arm_w < 0.08))

    bj, bb = glbio.read_glb(gcore.BASE_GLB.read_bytes())
    bprim = next(
        p for m in bj["meshes"] for p in m["primitives"]
        if "material" in p and bj["materials"][p["material"]]["name"].endswith(".body")
    )
    BUV = glbio.accessor(bj, bb, bprim["attributes"]["TEXCOORD_0"]).astype(np.float32).copy()
    ctx = BodyContext(
        body_id=body_id,
        BP=BP,
        BT=BT,
        VN=VN,
        BUV=BUV,
        jpos=jpos,
        meas=meas,
        tree=cKDTree(BP),
        arm_w=arm_w,
    )
    _BODY_CACHE[body_id] = ctx
    return ctx


def assert_material_library_hydrated(mats: Dict[str, PBRMatSpec]) -> None:
    """Verify every PBRMatSpec references a hydrated (>2048 B) texture directory, never a Git LFS pointer stub."""
    for mk, spec in mats.items():
        mdir = MATERIALS_LIB / spec.lib_id
        if not mdir.is_dir():
            raise FileNotFoundError(f"Material {mk!r} points to missing library dir {mdir}")
        albs = list(mdir.glob("*albedo*")) + list(mdir.glob("*basecolor*")) + list(mdir.glob("*color*"))
        if not albs:
            raise FileNotFoundError(f"Material {mk!r} ({spec.lib_id}) has no albedo texture in {mdir}")
        max_sz = max(p.stat().st_size for p in albs)
        if max_sz <= 2048:
            raise RuntimeError(
                f"Material {mk!r} ({spec.lib_id}) albedo is a Git LFS stub ({max_sz} B <= 2048 B); pick a hydrated set!"
            )


# =============================================================================
# 2. GEOMETRY, NORMALS & SKIN / LAYER CLEARANCE
# =============================================================================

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
    check_edges: bool = False,
) -> Tuple[np.ndarray, int]:
    """Push any vertex or triangle centroid closer than `min_gap` outward along smooth reference normals."""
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
        bad_m = (clr_m < min_gap * 0.92) & ((d_m < max_dist) if max_dist > 0.0 else True)
        if bad_m.any():
            push_tri = VN_skin[nn_m[bad_m]] * (min_gap * 1.04 - clr_m[bad_m])[:, None]
            v_push = np.zeros_like(P_out)
            v_cnt = np.zeros((len(P_out), 1), dtype=np.float32)
            for k in range(3):
                np.add.at(v_push, T_cloth[bad_m, k], push_tri)
                np.add.at(v_cnt, T_cloth[bad_m, k], 1.0)
            hit = v_cnt[:, 0] > 0
            P_out[hit] += v_push[hit] / v_cnt[hit]
        if check_edges:
            for ea, eb in ((0, 1), (1, 2), (2, 0)):
                emid = 0.5 * (P_out[T_cloth[:, ea]] + P_out[T_cloth[:, eb]])
                d_e, nn_e = tree.query(emid)
                clr_e = ((emid - V_skin[nn_e]) * VN_skin[nn_e]).sum(axis=1)
                bad_e = (clr_e < min_gap * 0.92) & ((d_e < max_dist) if max_dist > 0.0 else True)
                if bad_e.any():
                    push_e = VN_skin[nn_e[bad_e]] * (min_gap * 1.08 - clr_e[bad_e])[:, None]
                    v_push = np.zeros_like(P_out)
                    v_cnt = np.zeros((len(P_out), 1), dtype=np.float32)
                    np.add.at(v_push, T_cloth[bad_e, ea], push_e)
                    np.add.at(v_cnt, T_cloth[bad_e, ea], 1.0)
                    np.add.at(v_push, T_cloth[bad_e, eb], push_e)
                    np.add.at(v_cnt, T_cloth[bad_e, eb], 1.0)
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
    n_pen = int(((final_clr < -0.0020) & in_scope).sum())
    return P_out, n_pen


def measure_skin_penetrations(
    P_mesh: np.ndarray,
    body_ctx: BodyContext,
    threshold_m: float = -0.0020,
    max_dist_m: float = 0.045,
) -> Tuple[int, float]:
    """Count vertices penetrating body skin deeper than `threshold_m` (default -2.0 mm)."""
    d, nn = body_ctx.tree.query(P_mesh)
    clr = ((P_mesh - body_ctx.BP[nn]) * body_ctx.VN[nn]).sum(axis=1)
    in_scope = d < max_dist_m
    if not np.any(in_scope):
        return 0, 0.0
    scoped = clr[in_scope]
    n_pen = int((scoped < threshold_m).sum())
    return n_pen, float(scoped.min())


def dense_layer_cloud(
    P_mesh: np.ndarray,
    T_mesh: np.ndarray,
    body_tree: cKDTree,
    VN_body: np.ndarray,
) -> Tuple[np.ndarray, np.ndarray]:
    """Sample vertices, centroids, and edge midpoints with strictly outward body normals."""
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
    """Convert a `garments.core.Part` `(R, C, 3)` char-space grid into outward-wound GL-space `(P, N, UV, T)`."""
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


# =============================================================================
# 3. F1 + F2: PARAMETRIC BLOCK + SYMMETRIC MESHTAILOR PBD DRAPE
# =============================================================================

def run_meshtailor_drape(
    P_body: np.ndarray,
    T_body: np.ndarray,
    m_spec: Dict[str, Any],
    waist_y: float,
    belted: bool = True,
    secs: float = 2.1,
) -> Dict[str, Any]:
    """Run Node MeshTailor PBD cloth solver and return `{P, T, UV, elapsed_ms, self_crossings}`."""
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
                "secs": float(secs),
            }),
            encoding="utf-8",
            newline="\n",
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
          secs: inp.secs || 2.1,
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


def enforce_bilateral_symmetry(P: np.ndarray) -> Tuple[np.ndarray, float]:
    """Enforce clean left/right mirror symmetry across X=0 on trunk PBD cloth (preserving clean sleeve cuffs)."""
    P_out = P.astype(np.float64).copy()
    mir = P_out.copy()
    mir[:, 0] = -mir[:, 0]
    tree = cKDTree(P_out)
    d, idx = tree.query(mir)
    matched = (d < 0.022) & (np.abs(P_out[:, 0]) < 0.235)
    if np.any(matched):
        idx_m = idx[matched]
        P_avg = 0.5 * (P_out[matched] + mir[idx_m])
        P_out[matched, 0] = np.sign(P_out[matched, 0] + 1e-12) * np.abs(P_avg[:, 0])
        P_out[matched, 1] = P_avg[:, 1]
        P_out[matched, 2] = P_avg[:, 2]
    mir2 = P_out.copy()
    mir2[:, 0] = -mir2[:, 0]
    d2, _ = cKDTree(P_out).query(mir2)
    trunk_d2 = d2[np.abs(P_out[:, 0]) < 0.235]
    max_asym_mm = float(np.percentile(trunk_d2, 95) * 1000.0) if len(trunk_d2) else 0.0
    return P_out.astype(np.float32), round(max_asym_mm, 3)


def clean_sleeve_cuffs(
    P: np.ndarray,
    T: np.ndarray,
    body_ctx: BodyContext,
    max_ease_m: float = 0.0115,
    n_smooth: int = 8,
) -> np.ndarray:
    """Eliminate hanging triangular PBD cuff tags by leveling cuff edges, clamping radially to upper-arm skin, and smoothing."""
    P_out = P.astype(np.float64).copy()
    waist_y = float(body_ctx.meas.waist_y)
    adj: List[List[int]] = [[] for _ in range(len(P_out))]
    for a, b, c in T:
        ia, ib, ic = int(a), int(b), int(c)
        adj[ia].extend((ib, ic))
        adj[ib].extend((ia, ic))
        adj[ic].extend((ia, ib))

    sleeve_mask = np.zeros(len(P_out), dtype=bool)
    side_specs: List[Tuple[np.ndarray, np.ndarray, float, np.ndarray, float]] = []
    for side_prefix in ("Left", "Right"):
        if (side_prefix + "Arm") not in body_ctx.jpos or (side_prefix + "ForeArm") not in body_ctx.jpos:
            continue
        A = np.asarray(body_ctx.jpos[side_prefix + "Arm"], dtype=np.float64)
        B = np.asarray(body_ctx.jpos[side_prefix + "ForeArm"], dtype=np.float64)
        sgn = 1.0 if A[0] >= 0.0 else -1.0
        axis = B - A
        alen2 = max(float(np.dot(axis, axis)), 1e-6)

        # Measure strictly UPPER-ARM body radius (p96 so deltoid/bicep peaks never poke through!)
        cand_body = body_ctx.BP[(body_ctx.BP[:, 0] * sgn > abs(A[0]) - 0.005) & (body_ctx.BP[:, 1] > waist_y + 0.05)]
        if len(cand_body) > 10:
            ab_t_raw = ((cand_body - A) @ axis) / alen2
            upper_m = (ab_t_raw > 0.12) & (ab_t_raw < 0.85)
            if np.sum(upper_m) > 10:
                ub = cand_body[upper_m]
                ut = ab_t_raw[upper_m]
                u_proj = A + ut[:, None] * axis[None, :]
                base_arm_r = min(float(np.percentile(np.linalg.norm(ub - u_proj, axis=1), 96)), 0.058)
            else:
                base_arm_r = 0.054
        else:
            base_arm_r = 0.054

        m_side = (P_out[:, 0] * sgn > abs(A[0]) + 0.010) & (P_out[:, 1] > waist_y + 0.08)
        idxs = np.nonzero(m_side)[0]
        if len(idxs) < 6:
            continue
        sleeve_mask[idxs] = True
        side_specs.append((A, axis, alen2, idxs, base_arm_r))

    def _clamp_sleeves() -> None:
        for A, axis, alen2, idxs, base_arm_r in side_specs:
            pts = P_out[idxs]
            t_raw = ((pts - A) @ axis) / alen2
            # Level protruding cuff corner ears back to a clean cuff line!
            t_cuff = float(np.percentile(t_raw, 80))
            t_val = np.clip(t_raw, 0.0, t_cuff)
            proj = A + t_val[:, None] * axis[None, :]
            rad_v = pts - (A + np.clip(t_raw, 0.0, 1.05)[:, None] * axis[None, :])
            rad_d = np.linalg.norm(rad_v, axis=1)
            max_r = base_arm_r * (1.05 - 0.08 * np.clip(t_val, 0.0, 1.0)) + max_ease_m
            min_r = base_arm_r * (0.98 - 0.08 * np.clip(t_val, 0.0, 1.0)) + 0.0085
            target_r = np.clip(rad_d, min_r, max_r)
            cuff_zone = t_val > (t_cuff * 0.72)
            if np.any(cuff_zone):
                cuff_r = base_arm_r + 0.0115
                w_cuff = np.clip((t_val[cuff_zone] - t_cuff * 0.72) / max(t_cuff * 0.28, 0.05), 0.0, 1.0)
                target_r[cuff_zone] = (1.0 - 0.65 * w_cuff) * target_r[cuff_zone] + (0.65 * w_cuff) * cuff_r
            scale_r = target_r / np.maximum(rad_d, 1e-6)
            P_out[idxs] = proj + rad_v * scale_r[:, None]

            # Cap extreme loose fold ears (> 24 mm from arm skin)
            d_sk, nn_sk = body_ctx.tree.query(P_out[idxs])
            far_sk = d_sk > 0.024
            if np.any(far_sk):
                v_dir = P_out[idxs[far_sk]] - body_ctx.BP[nn_sk[far_sk]]
                v_len = np.maximum(np.linalg.norm(v_dir, axis=1, keepdims=True), 1e-6)
                P_out[idxs[far_sk]] = body_ctx.BP[nn_sk[far_sk]] + (v_dir / v_len) * 0.022

    if side_specs:
        _clamp_sleeves()
        sl_idxs = np.nonzero(sleeve_mask)[0]
        for _ in range(min(n_smooth, 4)):
            P_next = P_out.copy()
            for vi in sl_idxs:
                nbs = adj[vi]
                if not nbs:
                    continue
                P_next[vi] = 0.55 * P_out[vi] + 0.45 * P_out[nbs].mean(axis=0)
            P_out = P_next
        _clamp_sleeves()

    return P_out.astype(np.float32)


def _clamp_sleeve_outliers_post_clearance(
    P: np.ndarray,
    T: np.ndarray,
    body_ctx: BodyContext,
    max_ease_m: float = 0.016,
) -> np.ndarray:
    """After skin clearance, strictly clamp any sleeve cuff flap > max_r back onto the arm cylinder while preserving >= 8mm bicep clearance (0 sleeve openings, 0 cuff flaps)."""
    # Step 1: Guarantee 0 bicep/sleeve skin poke-through on vertices, centroids, AND wide-chord edge midpoints!
    P_f, _ = enforce_skin_clearance(P.astype(np.float32), T, body_ctx.BP, body_ctx.VN, min_gap=0.0085, check_edges=True)
    P_out = P_f.astype(np.float64)
    waist_y = float(body_ctx.meas.waist_y)
    # Step 2: Strictly trim any single-vertex cuff-corner wings pushed > (base_arm_r + 19mm) back onto the smooth arm tube
    # (77 mm * cos(27.5 deg) = 68 mm >> 56 mm bicep, so zero openings AND zero triangular cuff ears!)
    for side_prefix in ("Left", "Right"):
        if (side_prefix + "Arm") not in body_ctx.jpos or (side_prefix + "ForeArm") not in body_ctx.jpos:
            continue
        A = np.asarray(body_ctx.jpos[side_prefix + "Arm"], dtype=np.float64)
        B = np.asarray(body_ctx.jpos[side_prefix + "ForeArm"], dtype=np.float64)
        sgn = 1.0 if A[0] >= 0.0 else -1.0
        axis = B - A
        alen2 = max(float(np.dot(axis, axis)), 1e-6)
        cand_body = body_ctx.BP[(body_ctx.BP[:, 0] * sgn > abs(A[0]) - 0.005) & (body_ctx.BP[:, 1] > waist_y + 0.05)]
        base_arm_r = 0.054
        if len(cand_body) > 10:
            ab_t = ((cand_body - A) @ axis) / alen2
            um = (ab_t > 0.12) & (ab_t < 0.85)
            if np.sum(um) > 10:
                ub = cand_body[um]
                u_proj = A + ab_t[um, None] * axis[None, :]
                base_arm_r = min(float(np.percentile(np.linalg.norm(ub - u_proj, axis=1), 96)), 0.058)

        m_side = (P_out[:, 0] * sgn > abs(A[0]) + 0.012) & (P_out[:, 1] > waist_y + 0.08)
        idxs = np.nonzero(m_side)[0]
        if len(idxs) < 6:
            continue
        pts = P_out[idxs]
        t_raw = ((pts - A) @ axis) / alen2
        t_cuff = float(np.percentile(t_raw, 80))
        t_val = np.clip(t_raw, 0.0, t_cuff)
        proj = A + t_val[:, None] * axis[None, :]
        rad_v = pts - (A + np.clip(t_raw, 0.0, 1.05)[:, None] * axis[None, :])
        rad_d = np.linalg.norm(rad_v, axis=1)
        max_r = base_arm_r * (1.04 - 0.06 * np.clip(t_val, 0.0, 1.0)) + min(max(max_ease_m, 0.018), 0.020)
        bad = rad_d > max_r
        if np.any(bad):
            new_r = np.maximum(max_r[bad], base_arm_r + 0.015)
            P_out[idxs[bad]] = proj[bad] + rad_v[bad] * (new_r / np.maximum(rad_d[bad], 1e-6))[:, None]
    # Final vertex-only safety pass (8.0mm) without launching cuff wings
    P_res = P_out.astype(np.float32)
    d_v, nn_v = body_ctx.tree.query(P_res)
    clr_v = ((P_res - body_ctx.BP[nn_v]) * body_ctx.VN[nn_v]).sum(axis=1)
    bad_v = (clr_v < 0.0080) & (d_v < 0.045)
    if np.any(bad_v):
        P_res[bad_v] += body_ctx.VN[nn_v[bad_v]] * (0.0082 - clr_v[bad_v])[:, None]
    return P_res


def drape_parametric_garment(
    body_ctx: BodyContext,
    spec: ppat.TailoredBlockSpec,
    belted: bool = True,
    sleeveless: bool = False,
    uv_scale: float = 2.4,
    min_gap: float = 0.0068,
    symmetrize: bool = True,
) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray, Dict[str, Any]]:
    """Run F1 (parametric block) + F2 (symmetric PBD drape) + sleeve cuff cleanup + skin clearance."""
    draft = ppat.draft_tailored_kaftan_block(body_ctx.meas, spec)
    m_spec = json.loads(json.dumps(draft["meshtailor_m"]))
    if sleeveless:
        m_spec.pop("sleeve", None)
        strap_x = round(float(m_spec["sides"][0][1]) - 0.008, 4)
        m_spec["top"] = [
            m_spec["top"][0],
            [strap_x, round(body_ctx.meas.shoulder_y - 0.004, 4)],
        ]
    dres = run_meshtailor_drape(body_ctx.BP, body_ctx.BT, m_spec, body_ctx.meas.waist_y, belted=belted)
    P = np.asarray(dres["P"], dtype=np.float32).reshape(-1, 3)
    T = np.asarray(dres["T"], dtype=np.uint32).reshape(-1, 3)
    UV = np.asarray(dres["UV"], dtype=np.float32).reshape(-1, 2) * float(uv_scale)
    if not sleeveless:
        P = clean_sleeve_cuffs(P, T, body_ctx, max_ease_m=0.0115, n_smooth=8)
    asym_mm = 0.0
    if symmetrize:
        P, asym_mm = enforce_bilateral_symmetry(P)
    P, pen = enforce_skin_clearance(P, T, body_ctx.BP, body_ctx.VN, min_gap=min_gap)
    if not sleeveless:
        P = _clamp_sleeve_outliers_post_clearance(P, T, body_ctx, max_ease_m=0.0125)
        pen, _ = measure_skin_penetrations(P, body_ctx)
    N = compute_smooth_normals(P, T)
    stats = {
        "style_id": spec.style_id,
        "drape_ms": int(dres["elapsed_ms"]),
        "self_crossings": int(dres["self_crossings"]),
        "bilateral_asym_p95_mm": asym_mm,
        "penetrations": int(pen),
        "hem_y": float(m_spec["hemY"]),
    }
    return P, N, UV, T, stats


def retarget_garment_cross_sex(
    P_src: np.ndarray,
    T_src: np.ndarray,
    src_body: str,
    dst_ctx: BodyContext,
    min_gap: float = 0.0068,
    sleeveless: bool = False,
) -> Tuple[np.ndarray, np.ndarray, Dict[str, Any]]:
    """F4: Cross-sex hm08 _VIDX retarget + sleeve cuff cleanup + skin clearance."""
    t0 = time.perf_counter()
    P_raw = gcore.retarget_mhclo_cross_sex(
        P_src, src_body=src_body, dst_body=dst_ctx.body_id, use_trunk=True, space="gl"
    ).astype(np.float32)
    retarget_ms = (time.perf_counter() - t0) * 1000.0
    if not sleeveless:
        P_raw = clean_sleeve_cuffs(P_raw, T_src, dst_ctx, max_ease_m=0.0115, n_smooth=6)
    P_dst, pen = enforce_skin_clearance(P_raw, T_src, dst_ctx.BP, dst_ctx.VN, min_gap=min_gap)
    if not sleeveless:
        P_dst = _clamp_sleeve_outliers_post_clearance(P_dst, T_src, dst_ctx, max_ease_m=0.0125)
        pen, _ = measure_skin_penetrations(P_dst, dst_ctx)
    N_dst = compute_smooth_normals(P_dst, T_src)
    return P_dst, N_dst, {"retarget_ms": round(retarget_ms, 2), "penetrations": int(pen)}


# =============================================================================
# 4. F3: SCULPTED 2-MANIFOLD `*rigid` HARDWARE & WRAP ACCENTS + `.mhclo` CHECK
# =============================================================================

def find_cloth_anchor(
    P_cloth: np.ndarray,
    target_y: float,
    target_x: float = 0.0,
    prefer_front: bool = True,
    band_y: float = 0.045,
    band_x: float = 0.045,
) -> int:
    """Find the best vertex index on a draped cloth mesh near `(target_x, target_y)` for `*rigid` triad anchoring."""
    mask = (np.abs(P_cloth[:, 1] - target_y) < band_y) & (np.abs(P_cloth[:, 0] - target_x) < band_x)
    if prefer_front:
        mask = mask & (P_cloth[:, 2] > 0.02)
    cand = np.nonzero(mask)[0]
    if len(cand):
        if prefer_front:
            return int(cand[np.argmax(P_cloth[cand, 2])])
        return int(cand[np.argmin(P_cloth[cand, 2])])
    d2 = (P_cloth[:, 0] - target_x) ** 2 + (P_cloth[:, 1] - target_y) ** 2
    if prefer_front:
        d2 += np.where(P_cloth[:, 2] > 0.0, 0.0, 4.0)
    return int(np.argmin(d2))


def build_rigid_medallion(
    center_xyz: Sequence[float],
    size_xyz: Tuple[float, float, float] = (0.062, 0.052, 0.018),
    n_seg: int = 16,
    star_flute: float = 0.0,
    star_lobes: int = 8,
) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """Closed 2-manifold sculpted 3D belt/gorget medallion (beveled frame + dish + raised boss)."""
    cx, cy, cz = float(center_xyz[0]), float(center_xyz[1]), float(center_xyz[2])
    rx, ry, hz = 0.5 * float(size_xyz[0]), 0.5 * float(size_xyz[1]), 0.5 * float(size_xyz[2])
    prof = [
        (0.00, -1.00),
        (0.92, -1.00),
        (1.00, -0.35),
        (0.96, 0.45),
        (0.76, 0.78),
        (0.54, 0.22),
        (0.34, 0.88),
        (0.14, 1.00),
        (0.00, 1.05),
    ]
    P_list, UV_list, T_list = [], [], []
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
            flute = 1.0 + float(star_flute) * math.cos(star_lobes * ang) * (rf if rf > 0.5 else 0.0)
            ca, sa = math.cos(ang), math.sin(ang)
            P_list.append((cx + rx * rf * flute * ca, cy + ry * rf * flute * sa, cz + hz * zf))
            UV_list.append((0.5 + 0.45 * rf * ca, 0.5 + 0.45 * rf * sa))
    r0 = ring_starts[0]
    for j in range(n_seg):
        jn = (j + 1) % n_seg
        T_list.append((0, r0 + jn, r0 + j))
    for ri in range(len(ring_starts) - 1):
        ra, rb = ring_starts[ri], ring_starts[ri + 1]
        for j in range(n_seg):
            jn = (j + 1) % n_seg
            T_list.append((ra + j, ra + jn, rb + jn))
            T_list.append((ra + j, rb + jn, rb + j))
    rl = ring_starts[-1]
    for j in range(n_seg):
        jn = (j + 1) % n_seg
        T_list.append((rl + j, rl + jn, 1))
    P_arr = np.asarray(P_list, dtype=np.float32)
    T_arr = np.asarray(T_list, dtype=np.uint32)
    N_arr = compute_smooth_normals(P_arr, T_arr)
    return P_arr, N_arr, np.asarray(UV_list, dtype=np.float32), T_arr


def build_rigid_scroll_case(
    center_xyz: Sequence[float],
    radius: float = 0.020,
    length: float = 0.145,
    tilt_z_deg: float = 14.0,
    n_seg: int = 16,
) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """Closed 2-manifold lathe-turned scroll/waybill/folio tube with beaded end-caps & suspension rings."""
    cx, cy, cz = float(center_xyz[0]), float(center_xyz[1]), float(center_xyz[2])
    hl = 0.5 * float(length)
    r = float(radius)
    # Profile along local Y: (y_frac, r_mult)
    prof = [
        (-1.00, 0.00),
        (-0.98, 0.82),
        (-0.92, 1.14),
        (-0.82, 1.14),
        (-0.78, 0.96),
        (-0.46, 0.96),
        (-0.42, 1.10),
        (-0.36, 0.96),
        (0.36, 0.96),
        (0.42, 1.10),
        (0.46, 0.96),
        (0.78, 0.96),
        (0.82, 1.14),
        (0.92, 1.14),
        (0.98, 0.82),
        (1.00, 0.00),
    ]
    ang_t = math.radians(tilt_z_deg)
    ct, st = math.cos(ang_t), math.sin(ang_t)

    def _xform(lx: float, ly: float, lz: float) -> Tuple[float, float, float]:
        rx = lx * ct - ly * st
        ry = lx * st + ly * ct
        return (cx + rx, cy + ry, cz + lz)

    P_list, UV_list, T_list = [], [], []
    P_list.append(_xform(0.0, -hl, 0.0))
    UV_list.append((0.5, 0.0))
    P_list.append(_xform(0.0, hl, 0.0))
    UV_list.append((0.5, 1.0))

    ring_starts = []
    for yf, rm in prof[1:-1]:
        r_start = len(P_list)
        ring_starts.append(r_start)
        v_coord = 0.5 * (yf + 1.0)
        for j in range(n_seg):
            ang = (2.0 * math.pi * j) / n_seg
            P_list.append(_xform(r * rm * math.cos(ang), hl * yf, r * rm * math.sin(ang)))
            UV_list.append((j / float(n_seg), v_coord))

    r0 = ring_starts[0]
    for j in range(n_seg):
        jn = (j + 1) % n_seg
        T_list.append((0, r0 + j, r0 + jn))
    for ri in range(len(ring_starts) - 1):
        ra, rb = ring_starts[ri], ring_starts[ri + 1]
        for j in range(n_seg):
            jn = (j + 1) % n_seg
            T_list.append((ra + j, rb + j, rb + jn))
            T_list.append((ra + j, rb + jn, ra + jn))
    rl = ring_starts[-1]
    for j in range(n_seg):
        jn = (j + 1) % n_seg
        T_list.append((rl + j, 1, rl + jn))

    P_arr = np.asarray(P_list, dtype=np.float32)
    T_arr = np.asarray(T_list, dtype=np.uint32)
    N_arr = compute_smooth_normals(P_arr, T_arr)
    return P_arr, N_arr, np.asarray(UV_list, dtype=np.float32), T_arr


def build_rigid_satchel(
    center_xyz: Sequence[float],
    size_xyz: Tuple[float, float, float] = (0.095, 0.115, 0.044),
    n_ring: int = 16,
    yaw_deg: float = 0.0,
) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """Closed 2-manifold chamfered leather/brass hip satchel or astrolabe folio pouch, optionally yawed tangent to hip."""
    cx, cy, cz = float(center_xyz[0]), float(center_xyz[1]), float(center_xyz[2])
    hx, hy, hz = 0.5 * float(size_xyz[0]), 0.5 * float(size_xyz[1]), 0.5 * float(size_xyz[2])
    cyaw, syaw = math.cos(math.radians(yaw_deg)), math.sin(math.radians(yaw_deg))
    angs = np.linspace(0.0, 2.0 * math.pi, n_ring, endpoint=False)
    ring_xz = []
    for an in angs:
        ca, sa = math.cos(an), math.sin(an)
        d = (abs(ca) ** 4.0 + abs(sa) ** 4.0) ** 0.25
        lx, lz = (ca / max(d, 1e-6)) * hx, (sa / max(d, 1e-6)) * hz
        # Rotate around Y so local +Z aligns with angle_deg (sin(yaw), cos(yaw))
        rx = lx * cyaw + lz * syaw
        rz = -lx * syaw + lz * cyaw
        ring_xz.append((rx, rz))

    prof = [
        (-1.00, 0.00),
        (-0.96, 0.86),
        (-0.84, 1.00),
        (0.00, 1.02),
        (0.66, 1.04),
        (0.84, 1.08),
        (0.95, 0.90),
        (1.00, 0.00),
    ]
    P_list, UV_list, T_list = [], [], []
    P_list.append((cx, cy - hy, cz))
    UV_list.append((0.5, 0.0))
    P_list.append((cx, cy + hy, cz))
    UV_list.append((0.5, 1.0))

    ring_starts = []
    for yf, sc in prof[1:-1]:
        r_start = len(P_list)
        ring_starts.append(r_start)
        for j, (rx, rz) in enumerate(ring_xz):
            P_list.append((cx + rx * sc, cy + hy * yf, cz + rz * sc))
            UV_list.append((j / float(n_ring), 0.5 * (yf + 1.0)))

    r0 = ring_starts[0]
    for j in range(n_ring):
        jn = (j + 1) % n_ring
        T_list.append((0, r0 + j, r0 + jn))
    for ri in range(len(ring_starts) - 1):
        ra, rb = ring_starts[ri], ring_starts[ri + 1]
        for j in range(n_ring):
            jn = (j + 1) % n_ring
            T_list.append((ra + j, rb + j, rb + jn))
            T_list.append((ra + j, rb + jn, ra + jn))
    rl = ring_starts[-1]
    for j in range(n_ring):
        jn = (j + 1) % n_ring
        T_list.append((rl + j, 1, rl + jn))

    P_arr = np.asarray(P_list, dtype=np.float32)
    T_arr = np.asarray(T_list, dtype=np.uint32)
    N_arr = compute_smooth_normals(P_arr, T_arr)
    return P_arr, N_arr, np.asarray(UV_list, dtype=np.float32), T_arr


def seat_rigid_hip_prop(
    P_prop: np.ndarray,
    out_n: np.ndarray,
    body_ctx: BodyContext,
    min_skin_clr: float = 0.0065,
) -> np.ndarray:
    """Rigidly translate a hip satchel/scroll along horizontal `out_n` just enough to clear body skin by `min_skin_clr` (flush, 0 distortion)."""
    P_out = P_prop.astype(np.float32).copy()
    u = np.asarray(out_n, dtype=np.float32).copy()
    u[1] = 0.0
    ul = float(np.linalg.norm(u))
    if ul < 1e-5:
        return P_out
    u /= ul
    for _ in range(4):
        d, nn = body_ctx.tree.query(P_out)
        in_scope = d < 0.065
        if not np.any(in_scope):
            break
        clr = ((P_out[in_scope] - body_ctx.BP[nn[in_scope]]) * body_ctx.VN[nn[in_scope]]).sum(axis=1)
        worst = float(clr.min())
        if worst >= min_skin_clr:
            break
        P_out += u[None, :] * float(min_skin_clr - worst + 0.0012)
    return P_out


def build_wrap_sash_belt(
    P_cloth: np.ndarray,
    waist_y: float,
    band_h: float = 0.068,
    ease: float = 0.0022,
    n_ring: int = 44,
    n_rows: int = 7,
    body_ctx: Optional[BodyContext] = None,
) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """Build a sculpted waist sash / belt lying flush against the draped cloth with bilateral symmetry."""
    half_h = 0.5 * float(band_h)
    ys = np.linspace(waist_y - half_h, waist_y + half_h, n_rows)
    angs = np.linspace(0.0, 2.0 * math.pi, n_ring, endpoint=False)
    ux = np.cos(angs)
    uz = np.sin(angs)
    # Strictly trunk vertices |x| < 0.188 — exclude hanging sleeves even on short coveralls!
    trunk_cloth = P_cloth[np.abs(P_cloth[:, 0]) < 0.188]
    if len(trunk_cloth) < 20:
        trunk_cloth = P_cloth
    wmask = np.abs(trunk_cloth[:, 1] - waist_y) <= max(half_h * 1.4, 0.05)
    sub_w = trunk_cloth[wmask] if np.any(wmask) else trunk_cloth
    cz = float(np.median(sub_w[:, 2]))

    rings = np.zeros((n_rows, n_ring, 3), dtype=np.float64)
    for ri, yv in enumerate(ys):
        t_row = (ri / max(n_rows - 1, 1)) * 2.0 - 1.0  # -1..+1
        bulge = 0.0024 * (1.0 - t_row * t_row)
        bmask = np.abs(trunk_cloth[:, 1] - yv) <= 0.022
        pts = trunk_cloth[bmask] if np.any(bmask) else sub_w
        dx = pts[:, 0]
        dz = pts[:, 2] - cz
        rr = np.minimum(np.hypot(dx, dz) + ease + bulge, 0.198)
        dots = dx[:, None] * ux[None, :] + dz[:, None] * uz[None, :]
        best = np.argmax(dots, axis=1)
        bins = np.full(n_ring, float(np.percentile(rr, 65)), dtype=np.float64)
        np.maximum.at(bins, best, rr)
        # Bilateral mirror
        for j in range(n_ring):
            mir_j = int(np.argmax((-ux[j]) * ux + uz[j] * uz))
            mx = max(bins[j], bins[mir_j])
            bins[j] = mx
            bins[mir_j] = mx
        # 8-mode elliptical Fourier fit — hugs exact waist contour flush without global radial bloat!
        sp = np.fft.rfft(bins)
        sp[8:] = 0.0
        env = np.fft.irfft(sp, n=n_ring)
        env = np.maximum(env, bins)
        for _ in range(2):
            env = np.maximum(bins, 0.22 * np.roll(env, -1) + 0.56 * env + 0.22 * np.roll(env, 1))
        env += 0.0005
        rings[ri, :, 0] = ux * env
        rings[ri, :, 1] = yv
        rings[ri, :, 2] = cz + uz * env

    cols = n_ring + 1
    P_arr = np.zeros((n_rows, cols, 3), dtype=np.float32)
    UV_arr = np.zeros((n_rows, cols, 2), dtype=np.float32)
    for ri in range(n_rows):
        for j in range(cols):
            P_arr[ri, j] = rings[ri, j % n_ring]
            UV_arr[ri, j] = (3.0 * j / float(n_ring), ri / float(max(n_rows - 1, 1)))
    tris = []
    for ri in range(n_rows - 1):
        for j in range(cols - 1):
            v00 = ri * cols + j
            v10 = (ri + 1) * cols + j
            v11 = (ri + 1) * cols + (j + 1)
            v01 = ri * cols + (j + 1)
            tris.append((v00, v01, v11))
            tris.append((v00, v11, v10))
    P_flat = P_arr.reshape(-1, 3)
    UV_flat = UV_arr.reshape(-1, 2)
    T_arr = np.asarray(tris, dtype=np.uint32)
    va, vb, vc = P_flat[T_arr[:, 0]], P_flat[T_arr[:, 1]], P_flat[T_arr[:, 2]]
    fn = np.cross(vb - va, vc - va)
    ctr = (va + vb + vc) / 3.0
    out = np.stack([ctr[:, 0], np.zeros(len(ctr)), ctr[:, 2] - cz], axis=1)
    if float(np.sum(fn * out)) < 0.0:
        T_arr = T_arr[:, [0, 2, 1]]
    if body_ctx is not None:
        P_flat, _ = enforce_skin_clearance(P_flat, T_arr, body_ctx.BP, body_ctx.VN, min_gap=0.0085, max_dist=0.045)
    N_flat = compute_smooth_normals(P_flat, T_arr)
    return P_flat, N_flat, UV_flat, T_arr


def belt_surface_anchor(
    P_host: np.ndarray,
    N_host: np.ndarray,
    waist_y: float,
    angle_deg: float = 0.0,
) -> Tuple[np.ndarray, np.ndarray]:
    """Query exact outer surface point and horizontal outward normal on a belt/sash at `angle_deg` (0=+Z front, +90=+X left hip, -90=-X right hip)."""
    rad = math.radians(angle_deg)
    dir_xz = np.array([math.sin(rad), 0.0, math.cos(rad)], dtype=np.float32)
    cz = float(np.median(P_host[:, 2]))
    mid_mask = np.abs(P_host[:, 1] - waist_y) <= 0.024
    sub_idx = np.nonzero(mid_mask)[0]
    if not len(sub_idx):
        sub_idx = np.arange(len(P_host))
    rel = P_host[sub_idx].copy()
    rel[:, 1] = 0.0
    rel[:, 2] -= cz
    scores = rel @ dir_xz
    best_i = int(sub_idx[int(np.argmax(scores))])
    pt = P_host[best_i].copy()
    out_n = N_host[best_i].copy()
    out_n[1] = 0.0
    nl = float(np.linalg.norm(out_n))
    out_n = (out_n / nl) if nl > 1e-5 else dir_xz
    return pt, out_n


def build_standing_collar_wrap(
    body_ctx: BodyContext,
    height: float = 0.050,
    flare_top: float = 0.005,
    base_ease: float = 0.006,
    front_gap_deg: float = 38.0,
    n_ring: int = 36,
    n_rows: int = 6,
    P_cloth: Optional[np.ndarray] = None,
) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """Tailored Mandarin/Chancery standing collar that seats flush on the tunic neckline and tapers gracefully at the front V."""
    neck_y = body_ctx.meas.neck_y
    sh_max_x = abs(float(body_ctx.jpos["LeftArm"][0])) - 0.018
    # Clamp total collar height so it frames the neck cleanly and never pokes the chin/jaw!
    eff_h = min(float(height), 0.052)

    nmask = np.abs(body_ctx.BP[:, 1] - (neck_y - 0.005)) <= 0.024
    sub_n = body_ctx.BP[nmask] if np.any(nmask) else body_ctx.BP
    cz = float(np.median(sub_n[:, 2]))
    rx_neck = float(np.percentile(np.abs(sub_n[:, 0]), 94))
    rz_neck = float(np.percentile(np.abs(sub_n[:, 2] - cz), 94))

    # Measure actual cloth neckline radius strictly at the neck hole rim (zero gap!)
    rx_base = rx_neck + 0.0085
    rz_base = rz_neck + 0.0095
    if P_cloth is not None:
        cmask = (np.abs(P_cloth[:, 1] - (neck_y - 0.012)) <= 0.020) & (np.abs(P_cloth[:, 0]) < rx_neck + 0.022)
        sub_c = P_cloth[cmask]
        if len(sub_c) >= 10:
            rx_base = min(max(rx_neck + 0.0070, float(np.percentile(np.abs(sub_c[:, 0]), 55)) + 0.0010), rx_neck + 0.0105)
            rz_base = min(max(rz_neck + 0.0075, float(np.percentile(np.abs(sub_c[:, 2] - cz), 55)) + 0.0010), rz_neck + 0.0115)

    eff_flare = min(float(flare_top), 0.0015)
    gap_rad = math.radians(front_gap_deg)
    ang_start = 0.5 * math.pi - 0.5 * gap_rad  # +Z front is pi/2
    angs = np.linspace(ang_start + gap_rad, ang_start + 2.0 * math.pi, n_ring)
    y_bot_base = neck_y - 0.024

    P_out = np.zeros((n_rows, n_ring, 3), dtype=np.float32)
    P_in = np.zeros((n_rows, n_ring, 3), dtype=np.float32)
    thick = 0.0030
    for j, an in enumerate(angs):
        ca, sa = math.cos(an), math.sin(an)
        back_t = 0.5 * (1.0 - sa)
        edge_fade = math.sin(math.pi * (j / float(max(n_ring - 1, 1)))) ** 0.45
        y0 = y_bot_base - 0.008 * (1.0 - back_t)
        local_h = eff_h * (0.36 + 0.64 * back_t) * (0.48 + 0.52 * edge_fade)
        for ri in range(n_rows):
            tf = ri / max(n_rows - 1, 1)
            rx = min(rx_base * (1.0 + 0.018 * (1.0 - tf)) + eff_flare * (tf ** 1.4), sh_max_x)
            rz = rz_base * (1.0 + 0.018 * (1.0 - tf)) + eff_flare * 0.85 * (tf ** 1.4)
            yv = y0 + local_h * tf
            P_out[ri, j] = (ca * rx, yv, cz + sa * rz)
            P_in[ri, j] = (ca * max(rx - thick, 0.03), yv, cz + sa * max(rz - thick, 0.03))

    grid = np.concatenate([P_out, P_in[::-1]], axis=0)
    R_tot = grid.shape[0]
    UV = np.zeros((R_tot, n_ring, 2), dtype=np.float32)
    for ri in range(R_tot):
        for j in range(n_ring):
            UV[ri, j] = (2.0 * j / float(max(n_ring - 1, 1)), ri / float(max(R_tot - 1, 1)))
    tris = []
    for ri in range(R_tot - 1):
        for j in range(n_ring - 1):
            v00 = ri * n_ring + j
            v10 = (ri + 1) * n_ring + j
            v11 = (ri + 1) * n_ring + (j + 1)
            v01 = ri * n_ring + (j + 1)
            tris.append((v00, v10, v11))
            tris.append((v00, v11, v01))
    P_flat = grid.reshape(-1, 3)
    UV_flat = UV.reshape(-1, 2)
    T_arr = np.asarray(tris, dtype=np.uint32)
    n_outer_tris = (n_rows - 1) * (n_ring - 1) * 2
    va, vb, vc = P_flat[T_arr[:n_outer_tris, 0]], P_flat[T_arr[:n_outer_tris, 1]], P_flat[T_arr[:n_outer_tris, 2]]
    fn = np.cross(vb - va, vc - va)
    ctr = (va + vb + vc) / 3.0
    out = np.stack([ctr[:, 0], np.zeros(len(ctr)), ctr[:, 2] - cz], axis=1)
    if float(np.sum(fn * out)) < 0.0:
        T_arr = T_arr[:, [0, 2, 1]]
    P_flat, _ = enforce_skin_clearance(P_flat, T_arr, body_ctx.BP, body_ctx.VN, min_gap=0.0055, max_dist=0.045)
    N_flat = compute_smooth_normals(P_flat, T_arr)
    return P_flat, N_flat, UV_flat, T_arr


def verify_mhclo_rigid_morph(
    body_id: str,
    P_cloth: np.ndarray,
    rigid_specs: Sequence[Tuple[np.ndarray, int]],
    slot: str = "torso",
    save_delta_path: Optional[Path] = None,
) -> float:
    """Compute `.mhclo` C0 + `*rigid` 3-vertex triad morph deltas and assert Heavy+Muscular edge error < 1e-5 m."""
    gcore.set_body(body_id)
    blocks = [P_cloth.astype(np.float32)]
    acc_mounts: List[Tuple[int, int, int]] = []
    offset = len(P_cloth)
    for P_r, anc_idx in rigid_specs:
        P_rf = P_r.astype(np.float32)
        blocks.append(P_rf)
        acc_mounts.append((offset, offset + len(P_rf), int(anc_idx)))
        offset += len(P_rf)
    P_comb = np.vstack(blocks)
    VI_comb = np.arange(len(P_comb), dtype=np.int32)
    D_comb = gcore.compute_mhclo_morph_deltas(P_comb, VI_comb, slot=slot, acc_mounts=acc_mounts)

    kit = json.loads((CHAR_DIR / "data" / body_id / "kit.json").read_text(encoding="utf-8"))
    morph_defs = {m["id"]: m for m in kit["morph"]["morphs"]}
    w_hm = np.zeros(D_comb.shape[0], dtype=np.float32)
    for mid in ("weight", "muscle"):
        if mid in morph_defs and morph_defs[mid].get("pos") is not None:
            w_hm[int(morph_defs[mid]["pos"])] = 1.0
    delta_hm = np.tensordot(w_hm, D_comb, axes=([0], [0])).astype(np.float32)
    if save_delta_path is not None:
        save_delta_path.write_bytes(delta_hm.astype(np.float16).tobytes())

    max_err = 0.0
    for gs, ge, _ in acc_mounts:
        Pr0 = P_comb[gs:ge]
        Pr1 = Pr0 + delta_hm[gs:ge]
        if len(Pr0) >= 4:
            e0 = float(np.linalg.norm(Pr0[1] - Pr0[0]))
            e1 = float(np.linalg.norm(Pr1[1] - Pr1[0]))
            e20 = float(np.linalg.norm(Pr0[3] - Pr0[2]))
            e21 = float(np.linalg.norm(Pr1[3] - Pr1[2]))
            max_err = max(max_err, abs(e1 - e0), abs(e21 - e20))
    if max_err >= 1e-5:
        raise AssertionError(f"*rigid triad hardware distorted under Heavy+Muscular morph: {max_err:.3e} m")
    return float(max_err)


# =============================================================================
# 5. F5: INSIDE-OUT FORGED 360° ARMOR & OPEN-SEAT SAURIAN KILT FITTER
# =============================================================================

def fit_sculpted_kilt_over_breeches(
    kilt_part: gcore.Part,
    V_breeches: np.ndarray,
    body_ctx: BodyContext,
    open_dorsal_tail: bool = False,
) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """Fit a sculpted pteruges/kilt smoothly over `V_breeches` (zero female A-pose thumb inflation!).
    When `open_dorsal_tail=True`, splits open the sacral back sector (`arc=(0.28*pi, 1.72*pi)`) for Lizardmen tail clearance!
    """
    R_k, C_k = kilt_part.P.shape[:2]
    G_k = arms2.to_gl(kilt_part.P.reshape(-1, 3)).reshape(R_k, C_k, 3).astype(np.float64)
    y_rows = G_k[:, :, 1].mean(axis=1)
    cz_rows = np.median(G_k[:, :, 2], axis=1)
    top_to_bot = np.argsort(-y_rows)

    udir = np.zeros((R_k, C_k, 2), dtype=np.float64)
    rad_smooth = np.zeros((R_k, C_k), dtype=np.float64)
    strap_detail = np.zeros((R_k, C_k), dtype=np.float64)
    req_smooth = np.zeros((R_k, C_k), dtype=np.float64)

    for r_i in range(R_k):
        dx = G_k[r_i, :, 0]
        dz = G_k[r_i, :, 2] - cz_rows[r_i]
        rr = np.maximum(np.hypot(dx, dz), 1e-6)
        udir[r_i, :, 0] = dx / rr
        udir[r_i, :, 1] = dz / rr
        spec_f = np.fft.rfft(rr)
        spec_low = np.zeros_like(spec_f)
        spec_low[:4] = spec_f[:4]
        sm = np.fft.irfft(spec_low, n=C_k)
        rad_smooth[r_i] = sm
        strap_detail[r_i] = rr - sm

        band_m = np.abs(V_breeches[:, 1] - y_rows[r_i]) <= 0.028
        if np.any(band_m):
            sub_q = V_breeches[band_m]
            q_r = np.hypot(sub_q[:, 0], sub_q[:, 2] - cz_rows[r_i]) + 0.0072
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
            dil = np.maximum(bins, 0.5 * (np.roll(bins, 1) + np.roll(bins, -1)))
            sp_b = np.fft.rfft(dil)
            sp_b[6:] = 0.0
            env = np.fft.irfft(sp_b, n=C_k)
            env = np.maximum(env, bins)
            # Gentle local smoothing while staying strictly >= bins
            for _ in range(2):
                env = np.maximum(bins, 0.22 * np.roll(env, -1) + 0.56 * env + 0.22 * np.roll(env, 1))
            req_smooth[r_i] = env + 0.0008
        else:
            req_smooth[r_i] = sm

    rad_final_base = np.maximum(rad_smooth, req_smooth)
    for k_ord in range(1, R_k):
        r_prev = int(top_to_bot[k_ord - 1])
        r_cur = int(top_to_bot[k_ord])
        if k_ord >= 3:
            cz_rows[r_cur] = 0.75 * cz_rows[r_cur] + 0.25 * cz_rows[r_prev]
        rad_final_base[r_cur] = np.maximum(rad_final_base[r_cur], rad_final_base[r_prev] + 0.0004)
    for _ in range(4):
        for k_ord in range(1, R_k - 1):
            r_up = int(top_to_bot[k_ord - 1])
            r_cur = int(top_to_bot[k_ord])
            r_dn = int(top_to_bot[k_ord + 1])
            rad_final_base[r_cur] = np.maximum(
                rad_final_base[r_cur], 0.5 * (rad_final_base[r_up] + rad_final_base[r_dn])
            )

    for r_i in range(R_k):
        r_tot = rad_final_base[r_i] + strap_detail[r_i]
        G_k[r_i, :, 0] = udir[r_i, :, 0] * r_tot
        G_k[r_i, :, 2] = cz_rows[r_i] + udir[r_i, :, 1] * r_tot

    kilt_part.P = np.stack([G_k[:, :, 0], -G_k[:, :, 2], G_k[:, :, 1]], axis=-1)
    P_p, N_p, UV_p, T_p = part_to_gl_mesh(kilt_part)

    if open_dorsal_tail:
        # Clean column-aligned vertical cutout in the rear sacral tail sector (straight tailored edges!)
        cols_uv = C_k + 1 if kilt_part.closed else C_k
        cz_med = float(np.median(cz_rows))
        col_x = G_k[:, :, 0].mean(axis=0)
        col_z = G_k[:, :, 2].mean(axis=0)
        is_tail_col = (col_z < cz_med - 0.045) & (np.abs(col_x) < 0.072)
        v_cols = (T_p % cols_uv) % C_k
        drop_tri = is_tail_col[v_cols].any(axis=1)
        T_p = T_p[~drop_tri]

    N_p = compute_smooth_normals(P_p, T_p)
    return P_p, N_p, UV_p, T_p


def snug_pauldrons_over_cloth(
    pauldron_parts: Sequence[gcore.Part],
    P_cloth: np.ndarray,
    N_cloth: np.ndarray,
    body_ctx: BodyContext,
    max_float_m: float = 0.0105,
    min_cloth_gap: float = 0.0020,
    min_skin_gap: float = 0.0075,
) -> List[Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]]:
    """Seat sculpted `forged_pauldrons` snugly onto an underlying coat/tunic (`<= 10.5 mm` float, `0` clipping)."""
    cloth_tree = cKDTree(P_cloth)
    out: List[Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]] = []
    for pt in pauldron_parts:
        if pt is None or getattr(pt, "P", None) is None:
            continue
        P_p, N_p, UV_p, T_p = part_to_gl_mesh(pt)
        _, nn_c = cloth_tree.query(P_p)
        clr_c = ((P_p - P_cloth[nn_c]) * N_cloth[nn_c]).sum(axis=1)
        too_high = clr_c > max_float_m
        if too_high.any():
            P_p[too_high] -= N_cloth[nn_c[too_high]] * (clr_c[too_high] - max_float_m)[:, None]
        P_p, _ = enforce_skin_clearance(P_p, T_p, P_cloth, N_cloth, min_gap=min_cloth_gap, max_dist=0.045)
        P_p, _ = enforce_skin_clearance(P_p, T_p, body_ctx.BP, body_ctx.VN, min_gap=min_skin_gap, max_dist=0.045)
        N_p = compute_smooth_normals(P_p, T_p)
        out.append((P_p, N_p, UV_p, T_p))
    return out


def clamp_upper_armor_spikes(
    P_p: np.ndarray,
    T_p: np.ndarray,
    body_ctx: BodyContext,
    max_body_offset: float = 0.046,
    min_skin_gap: float = 0.0045,
) -> np.ndarray:
    """Eliminate stray protruding armhole/shoulder corner spikes (> max_body_offset) on forged cuirasses and gorgets."""
    P_out = P_p.astype(np.float32).copy()
    d_b, nn_b = body_ctx.tree.query(P_out)
    spike = (P_out[:, 1] > body_ctx.meas.bust_y - 0.04) & (d_b > max_body_offset)
    if np.any(spike):
        v_dir = P_out[spike] - body_ctx.BP[nn_b[spike]]
        v_len = np.maximum(np.linalg.norm(v_dir, axis=1, keepdims=True), 1e-6)
        P_out[spike] = body_ctx.BP[nn_b[spike]] + (v_dir / v_len) * (max_body_offset - 0.002)
        adj: List[List[int]] = [[] for _ in range(len(P_out))]
        for a, b, c in T_p:
            ia, ib, ic = int(a), int(b), int(c)
            adj[ia].extend((ib, ic))
            adj[ib].extend((ia, ic))
            adj[ic].extend((ia, ib))
        sp_idxs = np.nonzero(spike)[0]
        for _ in range(3):
            P_next = P_out.copy()
            for vi in sp_idxs:
                nbs = adj[vi]
                if nbs:
                    P_next[vi] = 0.45 * P_out[vi] + 0.55 * P_out[nbs].mean(axis=0)
            P_out = P_next
        P_out, _ = enforce_skin_clearance(P_out, T_p, body_ctx.BP, body_ctx.VN, min_gap=min_skin_gap, max_dist=0.055)
    return P_out


def fit_forged_pauldrons_over_cuirass(
    P_p: np.ndarray,
    T_p: np.ndarray,
    V_cuir: Optional[np.ndarray],
    VN_cuir: Optional[np.ndarray],
    body_ctx: BodyContext,
    min_cuir_gap: float = 0.0055,
    min_skin_gap: float = 0.0070,
    max_body_offset: float = 0.058,
) -> Tuple[np.ndarray, np.ndarray]:
    """Seat forged armor pauldrons completely & solidly OUTSIDE cuirass+gorget (full dome visible, 0 clipping, 0 spikes)."""
    P_out = clamp_upper_armor_spikes(P_p, T_p, body_ctx, max_body_offset=max_body_offset, min_skin_gap=min_skin_gap)
    if V_cuir is not None and VN_cuir is not None and len(V_cuir) > 0:
        P_out, _ = enforce_skin_clearance(P_out, T_p, V_cuir, VN_cuir, min_gap=min_cuir_gap, max_dist=0.075)
    P_out, _ = enforce_skin_clearance(P_out, T_p, body_ctx.BP, body_ctx.VN, min_gap=min_skin_gap, max_dist=0.065)
    N_out = compute_smooth_normals(P_out, T_p)
    return P_out, N_out


# =============================================================================
# 6. F6: 1024px 4x-RGSS CROSS-UV-SEAM GEODESIC DECAL RASTERIZER
# =============================================================================

def bake_geodesic_decal_png(
    body_ctx: BodyContext,
    decals: Sequence[Dict[str, Any]],
    col_primary_rgb: Tuple[float, float, float],
    col_accent_rgb: Tuple[float, float, float],
    out_png: Path,
    tex_size: int = 1024,
) -> Dict[str, Any]:
    """F6: Bake a vector-sharp `1024x1024` 4x-RGSS cross-UV-seam geodesic RGBA decal PNG."""
    raw_geo, geo_stats = gdecal.rasterize_geodesic_decal_to_uv(
        body_ctx.BP,
        body_ctx.BT,
        body_ctx.BUV,
        decals=list(decals),
        tex_size=tex_size,
        seam_margin_px=4,
        supersample=True,
    )
    prim_w = np.clip(raw_geo[:, :, 0:1], 0.0, 1.0)
    acc_w = np.clip(raw_geo[:, :, 3:4], 0.0, 1.0)
    c1 = np.asarray(col_primary_rgb, dtype=np.float32).reshape(1, 1, 3)
    c2 = np.asarray(col_accent_rgb, dtype=np.float32).reshape(1, 1, 3)
    tot_a = np.clip(prim_w + acc_w - prim_w * acc_w, 0.0, 1.0)
    mix_t = acc_w / np.maximum(prim_w + acc_w, 1e-6)
    rgb = c1 * (1.0 - mix_t) + c2 * mix_t
    rgba_u8 = np.zeros((tex_size, tex_size, 4), dtype=np.uint8)
    rgba_u8[:, :, :3] = np.rint(np.clip(rgb, 0.0, 255.0)).astype(np.uint8)
    rgba_u8[:, :, 3] = np.rint(tot_a[:, :, 0] * 255.0).astype(np.uint8)
    out_png.parent.mkdir(parents=True, exist_ok=True)
    Image.fromarray(rgba_u8, "RGBA").save(out_png, optimize=True)
    return dict(geo_stats)


# =============================================================================
# 7. F7: CULTURAL MATERIAL TABOO VALIDATOR & SPECULAR MOTTLE CHECK
# =============================================================================

LIZARDMAN_FORBIDDEN_LIB_TOKENS = (
    "iron", "steel", "damascus", "paktong", "titanium", "pewter", "lead", "scrap",
    "cloth.", "silk", "wool", "cotton", "linen", "felt", "velvet", "canvas", "bazin", "brocade", "twill", "ramie", "tapa",
    "jade", "nephrite",
)

NEEDLE_ORDER_FORBIDDEN_LIB_TOKENS = (
    "iron", "steel", "damascus", "mail", "lorica", "scrap",
)

KIMR_FORBIDDEN_LIB_TOKENS = (
    "metal.", "iron", "steel", "bronze", "brass", "copper", "gold", "gilt", "silver",
    "paktong", "titanium", "pewter", "lead", "damascus", "scrap", "glass", "opal", "glaze",
)


def patch_zero_metal_glb(glb_path: Path) -> None:
    """Enforce exact `metallicFactor == 0.0` on every glTF material in a zero-metal cultural GLB (e.g. Kimr)."""
    import struct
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


def validate_cultural_taboos(
    outfit_id: str,
    taboo_profile: Optional[str],
    used_mat_keys: Sequence[str],
    all_mats: Dict[str, PBRMatSpec],
) -> None:
    """Enforce hard lore/cultural material taboos at build time."""
    if not taboo_profile:
        return
    if taboo_profile == "lizardmen":
        for mk in used_mat_keys:
            spec = all_mats[mk]
            hay = f"{mk} {spec.lib_id}".lower()
            for tok in LIZARDMAN_FORBIDDEN_LIB_TOKENS:
                if tok in hay:
                    raise AssertionError(
                        f"LIZARDMEN TABOO VIOLATION in {outfit_id}: material {mk!r} ({spec.lib_id!r}) "
                        f"matches forbidden token {tok!r} (0 iron/steel, 0 woven loom cloth, 0 jade!)"
                    )
    elif taboo_profile == "order_of_the_needle":
        for mk in used_mat_keys:
            spec = all_mats[mk]
            hay = f"{mk} {spec.lib_id}".lower()
            for tok in NEEDLE_ORDER_FORBIDDEN_LIB_TOKENS:
                if tok in hay:
                    raise AssertionError(
                        f"ORDER OF THE NEEDLE TABOO VIOLATION in {outfit_id}: material {mk!r} ({spec.lib_id!r}) "
                        f"matches forbidden ferrous token {tok!r} (0% ferrous iron/steel law!)"
                    )
    elif taboo_profile == "kimr":
        for mk in used_mat_keys:
            spec = all_mats[mk]
            if float(spec.metallic) > 0.0:
                raise AssertionError(
                    f"KIMR ZERO-METAL VIOLATION in {outfit_id}: material {mk!r} has metallic={spec.metallic} > 0.0!"
                )
            hay = f"{mk} {spec.lib_id}".lower()
            for tok in KIMR_FORBIDDEN_LIB_TOKENS:
                if tok in hay:
                    raise AssertionError(
                        f"KIMR TABOO VIOLATION in {outfit_id}: material {mk!r} ({spec.lib_id!r}) "
                        f"matches forbidden metal/glass token {tok!r} (0.00 metal, 0 glass, 0 script!)"
                    )
    elif taboo_profile == "shore_kin":
        for mk in used_mat_keys:
            spec = all_mats[mk]
            hay = f"{mk} {spec.lib_id}".lower()
            for tok in ("nephrite", "jade", "red_cypress", "redcypress", "cypress"):
                if tok in hay:
                    raise AssertionError(
                        f"SHORE-KIN TABOO VIOLATION in {outfit_id}: material {mk!r} ({spec.lib_id!r}) "
                        f"matches forbidden token {tok!r} (zero nephrite, zero red cypress!)"
                    )
    elif taboo_profile == "zeijani":
        for mk in used_mat_keys:
            spec = all_mats[mk]
            hay = f"{mk} {spec.lib_id}".lower()
            for tok in NEEDLE_ORDER_FORBIDDEN_LIB_TOKENS:
                if tok in hay:
                    raise AssertionError(
                        f"ZEIJANI TABOO VIOLATION in {outfit_id}: material {mk!r} ({spec.lib_id!r}) "
                        f"matches forbidden ferrous token {tok!r} (zero ferrous iron/steel!)"
                    )
    elif taboo_profile == "screamers":
        for mk in used_mat_keys:
            spec = all_mats[mk]
            hay = f"{mk} {spec.lib_id}".lower()
            for tok in ("script", "glyph", "scroll", "mantra"):
                if tok in hay:
                    raise AssertionError(
                        f"SCREAMERS TABOO VIOLATION in {outfit_id}: material {mk!r} ({spec.lib_id!r}) "
                        f"matches forbidden script token {tok!r} (0% script rule!)"
                    )


# =============================================================================
# 8. F8: GODOT 4.7.2 `KCharSpringCloth` METADATA GENERATOR
# =============================================================================

def build_spring_cloth_spec(
    outfit_id: str,
    garment_kind: str,
    waist_y: float,
    hem_y: float,
    stiffness: float = 0.42,
    drag: float = 0.24,
    gravity_scale: float = 1.0,
) -> Dict[str, Any]:
    """Emit structured `KCharSpringCloth` bone-chain + leg/pelvis `SpringBoneCollisionCapsule3D` metadata."""
    return {
        "controller": "res://krator/character/kchar_spring_cloth.gd",
        "outfit_id": outfit_id,
        "garment_kind": garment_kind,
        "active_y_range": [round(float(hem_y), 4), round(float(waist_y + 0.04), 4)],
        "stiffness": round(float(stiffness), 3),
        "drag": round(float(drag), 3),
        "gravity_scale": round(float(gravity_scale), 3),
        "colliders": [
            {"kind": "SpringBoneCollisionCapsule3D", "bone": "Hips", "radius": 0.145, "height": 0.24},
            {"kind": "SpringBoneCollisionCapsule3D", "bone": "LeftUpLeg", "radius": 0.088, "height": 0.42},
            {"kind": "SpringBoneCollisionCapsule3D", "bone": "RightUpLeg", "radius": 0.088, "height": 0.42},
            {"kind": "SpringBoneCollisionCapsule3D", "bone": "LeftLeg", "radius": 0.064, "height": 0.38},
            {"kind": "SpringBoneCollisionCapsule3D", "bone": "RightLeg", "radius": 0.064, "height": 0.38},
        ],
    }
