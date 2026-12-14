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


def _welded_topology(
    P: np.ndarray,
    T: np.ndarray,
    tol_mm: float = 1.0,
) -> Tuple[np.ndarray, int, List[List[int]], np.ndarray]:
    """Weld coincident UV-seam vertices (<= tol_mm) and compute welded adjacency + TRUE open-boundary mask.
    UV-seam duplicates become interior edges once welded, so smoothing NEVER rips sleeve or skirt seams open!
    """
    scale = 1000.0 / max(float(tol_mm), 0.1)
    qkeys = np.rint(P.astype(np.float64) * scale).astype(np.int64)
    _, weld_inv, weld_cnt = np.unique(qkeys, axis=0, return_inverse=True, return_counts=True)
    n_w = len(weld_cnt)
    T_w = weld_inv[T.astype(np.int64)]
    valid = (T_w[:, 0] != T_w[:, 1]) & (T_w[:, 1] != T_w[:, 2]) & (T_w[:, 0] != T_w[:, 2])
    T_w = T_w[valid]

    adj_w: List[List[int]] = [[] for _ in range(n_w)]
    for a, b, c in T_w:
        ia, ib, ic = int(a), int(b), int(c)
        adj_w[ia].extend((ib, ic))
        adj_w[ib].extend((ia, ic))
        adj_w[ic].extend((ia, ib))
    adj_w = [list(set(nbs)) for nbs in adj_w]

    e0 = np.sort(T_w[:, [0, 1]], axis=1)
    e1 = np.sort(T_w[:, [1, 2]], axis=1)
    e2 = np.sort(T_w[:, [2, 0]], axis=1)
    edges = np.vstack([e0, e1, e2])
    uniq, counts = np.unique(edges, axis=0, return_counts=True)
    b_edges = uniq[counts == 1]
    bnd_w = np.zeros(n_w, dtype=bool)
    if len(b_edges) > 0:
        bnd_w[np.unique(b_edges.reshape(-1))] = True
    return weld_inv, n_w, adj_w, bnd_w


def _welded_laplacian_smooth(
    P: np.ndarray,
    T: np.ndarray,
    active_mask: Optional[np.ndarray] = None,
    n_iters: int = 2,
    alpha: float = 0.42,
    lock_boundary: bool = False,
) -> np.ndarray:
    """Laplacian smoothing on position-welded topology so UV seams remain 0.000 mm watertight shut."""
    P_f = P.astype(np.float64)
    weld_inv, n_w, adj_w, bnd_w = _welded_topology(P_f, T, tol_mm=1.0)
    P_w = np.zeros((n_w, 3), dtype=np.float64)
    cnt_w = np.zeros(n_w, dtype=np.float64)
    np.add.at(P_w, weld_inv, P_f)
    np.add.at(cnt_w, weld_inv, 1.0)
    P_w /= np.maximum(cnt_w[:, None], 1.0)

    if active_mask is None:
        act_w = np.ones(n_w, dtype=bool)
    else:
        act_w = np.zeros(n_w, dtype=bool)
        np.logical_or.at(act_w, weld_inv, active_mask.astype(bool))
    if lock_boundary:
        act_w &= ~bnd_w
    act_idxs = np.nonzero(act_w)[0]

    for _ in range(int(n_iters)):
        P_nx = P_w.copy()
        for wi in act_idxs:
            nbs = adj_w[wi]
            if nbs:
                P_nx[wi] = (1.0 - alpha) * P_w[wi] + alpha * P_w[nbs].mean(axis=0)
        P_w = P_nx

    return P_w[weld_inv].astype(np.float32)


def enforce_bilateral_symmetry(P: np.ndarray, include_sleeves: bool = True) -> Tuple[np.ndarray, float]:
    """Enforce clean left/right mirror symmetry across X=0 on trunk and sleeves without cross-matching armpits."""
    P_out = P.astype(np.float64).copy()
    mir = P_out.copy()
    mir[:, 0] = -mir[:, 0]
    tree = cKDTree(P_out)
    d, idx = tree.query(mir)
    x_lim = 0.65 if include_sleeves else 0.235
    d_lim = 0.020
    matched = (d < d_lim) & (np.abs(P_out[:, 0]) < x_lim)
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


def _find_boundary_vertices(T: np.ndarray, P: Optional[np.ndarray] = None) -> np.ndarray:
    """Return sorted indices of vertices lying on TRUE open mesh boundary edges (ignoring UV-seam duplicates when P given)."""
    if P is not None:
        weld_inv, _, _, bnd_w = _welded_topology(P, T, tol_mm=1.0)
        return np.nonzero(bnd_w[weld_inv])[0].astype(np.int32)
    e0 = np.sort(T[:, [0, 1]], axis=1)
    e1 = np.sort(T[:, [1, 2]], axis=1)
    e2 = np.sort(T[:, [2, 0]], axis=1)
    edges = np.vstack([e0, e1, e2])
    uniq, counts = np.unique(edges, axis=0, return_counts=True)
    b_edges = uniq[counts == 1]
    if len(b_edges) == 0:
        return np.zeros((0,), dtype=np.int32)
    return np.unique(b_edges.reshape(-1)).astype(np.int32)


def _arm_radius_profile(body_ctx: BodyContext, A: np.ndarray, axis: np.ndarray, sgn: float) -> Tuple[np.ndarray, np.ndarray]:
    """Sample p95 bare-arm radius along upper-arm axis parameter t in [0.05..0.95]."""
    alen = max(float(np.linalg.norm(axis)), 1e-6)
    u_arm = axis / alen
    waist_y = float(body_ctx.meas.waist_y)
    cand = body_ctx.BP[(body_ctx.BP[:, 0] * sgn > abs(A[0]) - 0.015) & (body_ctx.BP[:, 1] > waist_y + 0.04)]
    t_bins = np.linspace(0.05, 0.95, 9)
    r_bins = np.full(len(t_bins), 0.052, dtype=np.float64)
    if len(cand) > 12:
        rel = cand - A[None, :]
        t_c = (rel @ u_arm) / alen
        rad_v = rel - (t_c * alen)[:, None] * u_arm[None, :]
        rad_c = np.linalg.norm(rad_v, axis=1)
        for bi, tb in enumerate(t_bins):
            m = (np.abs(t_c - tb) < 0.14) & (rad_c < 0.095)
            if np.sum(m) >= 6:
                r_bins[bi] = min(max(float(np.percentile(rad_c[m], 95)), 0.036), 0.062)
    return t_bins, r_bins


def _relax_stretched_edges(P: np.ndarray, T: np.ndarray, max_edge_m: float = 0.052, n_iters: int = 6) -> np.ndarray:
    """Relax any abnormally stretched sleeve/armpit triangles (> max_edge_m) on welded topology so razor flaps cannot form."""
    P_f = P.astype(np.float64)
    weld_inv, n_w, adj_w, _ = _welded_topology(P_f, T, tol_mm=1.0)
    P_w = np.zeros((n_w, 3), dtype=np.float64)
    cnt_w = np.zeros(n_w, dtype=np.float64)
    np.add.at(P_w, weld_inv, P_f)
    np.add.at(cnt_w, weld_inv, 1.0)
    P_w /= np.maximum(cnt_w[:, None], 1.0)
    T_w = weld_inv[T.astype(np.int64)]

    for _ in range(int(n_iters)):
        e0 = np.linalg.norm(P_w[T_w[:, 1]] - P_w[T_w[:, 0]], axis=1)
        e1 = np.linalg.norm(P_w[T_w[:, 2]] - P_w[T_w[:, 1]], axis=1)
        e2 = np.linalg.norm(P_w[T_w[:, 0]] - P_w[T_w[:, 2]], axis=1)
        bad_t = (e0 > max_edge_m) | (e1 > max_edge_m) | (e2 > max_edge_m)
        if not np.any(bad_t):
            break
        bad_vs = np.unique(T_w[bad_t].reshape(-1))
        P_nx = P_w.copy()
        for wi in bad_vs:
            nbs = adj_w[int(wi)]
            if nbs:
                P_nx[wi] = 0.45 * P_w[wi] + 0.55 * P_w[nbs].mean(axis=0)
        P_w = P_nx
    return P_w[weld_inv].astype(np.float32)


def clean_sleeve_cuffs(
    P: np.ndarray,
    T: np.ndarray,
    body_ctx: BodyContext,
    max_ease_m: float = 0.0115,
    n_smooth: int = 6,
) -> np.ndarray:
    """Eliminate sleeve cuff flaps & UV-seam notches via welded topology + smooth armscye blend (ZERO armpit tearing!)."""
    P_out = P.astype(np.float64).copy()
    waist_y = float(body_ctx.meas.waist_y)
    weld_inv, n_w, adj_w, bnd_w = _welded_topology(P_out, T, tol_mm=1.0)
    is_real_bnd = bnd_w[weld_inv]

    sleeve_mask = np.zeros(len(P_out), dtype=bool)
    raw_specs: List[Tuple[np.ndarray, np.ndarray, float, np.ndarray, np.ndarray, np.ndarray, float]] = []
    for side_prefix in ("Left", "Right"):
        if (side_prefix + "Arm") not in body_ctx.jpos or (side_prefix + "ForeArm") not in body_ctx.jpos:
            continue
        A = np.asarray(body_ctx.jpos[side_prefix + "Arm"], dtype=np.float64)
        B = np.asarray(body_ctx.jpos[side_prefix + "ForeArm"], dtype=np.float64)
        sgn = 1.0 if A[0] >= 0.0 else -1.0
        axis = B - A
        alen = max(float(np.linalg.norm(axis)), 1e-6)
        u_arm = axis / alen
        t_bins, r_bins = _arm_radius_profile(body_ctx, A, axis, sgn)

        rel_all = P_out - A[None, :]
        t_all = (rel_all @ u_arm) / alen
        rad_all = np.linalg.norm(rel_all - (t_all * alen)[:, None] * u_arm[None, :], axis=1)
        # Strictly sleeve vertices OUT on the arm (never grab ribcage/armpit torso vertices!)
        m_side = (
            (P_out[:, 0] * sgn > abs(A[0]) + 0.004)
            & (t_all > 0.12)
            & (t_all < 1.25)
            & (P_out[:, 1] > waist_y + 0.08)
            & (rad_all < 0.165)
        )
        idxs = np.nonzero(m_side)[0]
        if len(idxs) < 8:
            continue
        cuff_idxs = idxs[is_real_bnd[idxs] & (t_all[idxs] > 0.22)]
        if len(cuff_idxs) >= 4:
            t_cuff = float(np.percentile(t_all[cuff_idxs], 52))
        else:
            t_cuff = float(np.percentile(t_all[idxs], 75))
        t_cuff = max(0.30, min(t_cuff, 0.90))
        sleeve_mask[idxs] = True
        raw_specs.append((A, u_arm, alen, idxs, t_bins, r_bins, t_cuff))

    if not raw_specs:
        return P_out.astype(np.float32)

    # Shared symmetric bilateral cuff length so Left & Right sleeves match cleanly
    shared_t_cuff = float(np.mean([sp[6] for sp in raw_specs]))
    side_specs = [(A, u_arm, alen, idxs, t_bins, r_bins, shared_t_cuff) for (A, u_arm, alen, idxs, t_bins, r_bins, _) in raw_specs]

    def _clamp_sleeves() -> None:
        for A, u_arm, alen, idxs, t_bins, r_bins, t_cuff in side_specs:
            pts = P_out[idxs]
            rel = pts - A[None, :]
            t_raw = (rel @ u_arm) / alen
            rad_v = rel - (t_raw * alen)[:, None] * u_arm[None, :]
            rad_d = np.linalg.norm(rad_v, axis=1)
            # Smooth armscye ramp: 0 at t<=0.12 (armpit untouched!), 1 at t>=0.34 (snug cuff!)
            u_w = np.clip((t_raw - 0.12) / 0.22, 0.0, 1.0)
            w_arm = u_w * u_w * (3.0 - 2.0 * u_w)

            t_target = np.minimum(t_raw, t_cuff)
            # Level TRUE open cuff boundary rim smoothly onto circular cuff plane
            is_cuff_bnd = is_real_bnd[idxs] & (t_raw > t_cuff * 0.60)
            if np.any(is_cuff_bnd):
                t_target[is_cuff_bnd] = 0.20 * t_target[is_cuff_bnd] + 0.80 * t_cuff
            t_val = (1.0 - w_arm) * t_raw + w_arm * t_target

            arm_r = np.interp(np.clip(t_val, 0.05, 0.95), t_bins, r_bins)
            cuff_t = np.clip((t_val - t_cuff * 0.55) / max(t_cuff * 0.45, 0.08), 0.0, 1.0)
            max_r = arm_r + max_ease_m * (1.28 - 0.26 * cuff_t)
            min_r = arm_r + 0.0085
            clamped_r = np.clip(rad_d, min_r, max_r)
            cuff_r = arm_r + 0.0110
            clamped_r = (1.0 - 0.78 * cuff_t) * clamped_r + (0.78 * cuff_t) * cuff_r
            target_r = (1.0 - w_arm) * rad_d + w_arm * clamped_r
            proj = A[None, :] + (t_val * alen)[:, None] * u_arm[None, :]
            P_out[idxs] = proj + rad_v * (target_r / np.maximum(rad_d, 1e-6))[:, None]

    _clamp_sleeves()
    # Welded Laplacian smoothing on sleeves + armscye transition keeps UV seam 100% closed!
    P_out = _welded_laplacian_smooth(P_out, T, active_mask=sleeve_mask, n_iters=min(n_smooth, 5), alpha=0.44).astype(np.float64)
    _clamp_sleeves()
    P_out = _welded_laplacian_smooth(P_out, T, active_mask=sleeve_mask, n_iters=2, alpha=0.35).astype(np.float64)
    P_res = _relax_stretched_edges(P_out.astype(np.float32), T, max_edge_m=0.055, n_iters=5)
    return P_res


def _clamp_sleeve_outliers_post_clearance(
    P: np.ndarray,
    T: np.ndarray,
    body_ctx: BodyContext,
    max_ease_m: float = 0.0125,
) -> np.ndarray:
    """Post-clearance smooth sleeve cuff tidy-up on welded topology (ZERO armpit tearing, ZERO cuff gaps/flaps)."""
    P_f, _ = enforce_skin_clearance(P.astype(np.float32), T, body_ctx.BP, body_ctx.VN, min_gap=0.0085, check_edges=False)
    P_out = P_f.astype(np.float64)
    waist_y = float(body_ctx.meas.waist_y)
    weld_inv, _, _, bnd_w = _welded_topology(P_out, T, tol_mm=1.0)
    is_real_bnd = bnd_w[weld_inv]

    sleeve_mask = np.zeros(len(P_out), dtype=bool)
    side_data = []
    for side_prefix in ("Left", "Right"):
        if (side_prefix + "Arm") not in body_ctx.jpos or (side_prefix + "ForeArm") not in body_ctx.jpos:
            continue
        A = np.asarray(body_ctx.jpos[side_prefix + "Arm"], dtype=np.float64)
        B = np.asarray(body_ctx.jpos[side_prefix + "ForeArm"], dtype=np.float64)
        sgn = 1.0 if A[0] >= 0.0 else -1.0
        axis = B - A
        alen = max(float(np.linalg.norm(axis)), 1e-6)
        u_arm = axis / alen
        t_bins, r_bins = _arm_radius_profile(body_ctx, A, axis, sgn)

        rel_all = P_out - A[None, :]
        t_all = (rel_all @ u_arm) / alen
        rad_all = np.linalg.norm(rel_all - (t_all * alen)[:, None] * u_arm[None, :], axis=1)
        m_side = (
            (P_out[:, 0] * sgn > abs(A[0]) + 0.006)
            & (t_all > 0.14)
            & (t_all < 1.25)
            & (P_out[:, 1] > waist_y + 0.08)
            & (rad_all < 0.165)
        )
        idxs = np.nonzero(m_side)[0]
        if len(idxs) < 6:
            continue
        cuff_idxs = idxs[is_real_bnd[idxs] & (t_all[idxs] > 0.22)]
        t_cuff = float(np.percentile(t_all[cuff_idxs], 54)) if len(cuff_idxs) >= 4 else float(np.percentile(t_all[idxs], 75))
        t_cuff = max(0.30, min(t_cuff, 0.90))
        sleeve_mask[idxs] = True
        side_data.append((A, u_arm, alen, idxs, t_bins, r_bins, t_cuff))

    if side_data:
        shared_t_cuff = float(np.mean([sd[6] for sd in side_data]))
        for A, u_arm, alen, idxs, t_bins, r_bins, _ in side_data:
            pts = P_out[idxs]
            rel = pts - A[None, :]
            t_raw = (rel @ u_arm) / alen
            u_w = np.clip((t_raw - 0.14) / 0.22, 0.0, 1.0)
            w_arm = u_w * u_w * (3.0 - 2.0 * u_w)
            t_val = (1.0 - w_arm) * t_raw + w_arm * np.minimum(t_raw, shared_t_cuff)
            rad_v = rel - (t_raw * alen)[:, None] * u_arm[None, :]
            rad_d = np.linalg.norm(rad_v, axis=1)
            arm_r = np.interp(np.clip(t_val, 0.05, 0.95), t_bins, r_bins)
            cuff_t = np.clip((t_val - shared_t_cuff * 0.55) / max(shared_t_cuff * 0.45, 0.08), 0.0, 1.0)
            max_r = arm_r + max_ease_m * (1.22 - 0.20 * cuff_t)
            clamped_r = np.clip(rad_d, arm_r + 0.0092, max_r)
            new_r = (1.0 - w_arm) * rad_d + w_arm * clamped_r
            proj = A[None, :] + (t_val * alen)[:, None] * u_arm[None, :]
            P_out[idxs] = proj + rad_v * (new_r / np.maximum(rad_d, 1e-6))[:, None]

    P_res = _welded_laplacian_smooth(P_out.astype(np.float32), T, active_mask=sleeve_mask, n_iters=2, alpha=0.35)
    P_res = _relax_stretched_edges(P_res, T, max_edge_m=0.055, n_iters=5)
    # Final vertex-only safety pass (8.2mm general, 11.2mm front thighs/skirt for Run clearance!)
    d_v, nn_v = body_ctx.tree.query(P_res)
    clr_v = ((P_res - body_ctx.BP[nn_v]) * body_ctx.VN[nn_v]).sum(axis=1)
    req_gap = np.full(len(P_res), 0.0082, dtype=np.float32)
    front_skirt = (P_res[:, 1] < waist_y - 0.03) & (P_res[:, 2] > -0.02)
    req_gap[front_skirt] = 0.0115
    bad_v = (clr_v < req_gap) & (d_v < 0.050)
    if np.any(bad_v):
        P_res[bad_v] += body_ctx.VN[nn_v[bad_v]] * (req_gap[bad_v] + 0.0004 - clr_v[bad_v])[:, None]
    # Keep UV-seam duplicates locked identical after final clearance!
    weld_inv2, n_w2, _, _ = _welded_topology(P_res, T, tol_mm=1.0)
    P_w2 = np.zeros((n_w2, 3), dtype=np.float64)
    cnt2 = np.zeros(n_w2, dtype=np.float64)
    np.add.at(P_w2, weld_inv2, P_res)
    np.add.at(cnt2, weld_inv2, 1.0)
    P_res = (P_w2 / np.maximum(cnt2[:, None], 1.0))[weld_inv2].astype(np.float32)
    return P_res


def _symmetrize_mesh_from_pos_x(
    P: np.ndarray,
    UV: np.ndarray,
    T: np.ndarray,
) -> Tuple[np.ndarray, np.ndarray, np.ndarray]:
    """Exact Sutherland-Hodgman plane clip against x >= 0 followed by X=0 mirror with flipped winding.
    Guarantees 0.000 mm watertight seam along x = 0 and clones the clean +X sleeve onto -X (eliminating
    MeshTailor's asymmetric right-bicep hole/chord defect completely!).
    """
    P_in = P.astype(np.float64)
    UV_in = UV.astype(np.float64)
    T_in = T.astype(np.int64)

    new_P: List[np.ndarray] = []
    new_UV: List[np.ndarray] = []
    v_map: Dict[int, int] = {}
    edge_cut: Dict[Tuple[int, int], int] = {}

    def _get_v(idx: int) -> int:
        ni = v_map.get(idx)
        if ni is None:
            ni = len(new_P)
            p_v = P_in[idx].copy()
            if abs(p_v[0]) < 1e-6:
                p_v[0] = 0.0
            new_P.append(p_v)
            new_UV.append(UV_in[idx].copy())
            v_map[idx] = ni
        return ni

    def _cut_edge(i0: int, i1: int) -> int:
        key = (i0, i1) if i0 < i1 else (i1, i0)
        ni = edge_cut.get(key)
        if ni is None:
            x0, x1 = P_in[i0, 0], P_in[i1, 0]
            t = x0 / (x0 - x1) if abs(x0 - x1) > 1e-12 else 0.5
            t = max(0.0, min(1.0, float(t)))
            p_c = (1.0 - t) * P_in[i0] + t * P_in[i1]
            p_c[0] = 0.0
            uv_c = (1.0 - t) * UV_in[i0] + t * UV_in[i1]
            ni = len(new_P)
            new_P.append(p_c)
            new_UV.append(uv_c)
            edge_cut[key] = ni
        return ni

    tris_pos: List[Tuple[int, int, int]] = []
    for a, b, c in T_in:
        ia, ib, ic = int(a), int(b), int(c)
        vs = [ia, ib, ic]
        inside = [P_in[v, 0] >= -1e-6 for v in vs]
        n_in = sum(inside)
        if n_in == 0:
            continue
        if n_in == 3:
            tris_pos.append((_get_v(ia), _get_v(ib), _get_v(ic)))
        elif n_in == 1:
            k = inside.index(True)
            v0, v1, v2 = vs[k], vs[(k + 1) % 3], vs[(k + 2) % 3]
            tris_pos.append((_get_v(v0), _cut_edge(v0, v1), _cut_edge(v0, v2)))
        else:
            k = inside.index(False)
            v0, v1, v2 = vs[k], vs[(k + 1) % 3], vs[(k + 2) % 3]
            c01 = _cut_edge(v0, v1)
            c02 = _cut_edge(v0, v2)
            nv1, nv2 = _get_v(v1), _get_v(v2)
            tris_pos.append((c01, nv1, nv2))
            tris_pos.append((c01, nv2, c02))

    if not tris_pos:
        return P, UV, T

    P_pos = np.asarray(new_P, dtype=np.float32)
    UV_pos = np.asarray(new_UV, dtype=np.float32)
    T_pos = np.asarray(tris_pos, dtype=np.uint32)

    n_pos = len(P_pos)
    mir_map = np.full(n_pos, -1, dtype=np.int32)
    P_neg_list: List[np.ndarray] = []
    UV_neg_list: List[np.ndarray] = []
    for i in range(n_pos):
        if abs(float(P_pos[i, 0])) <= 1e-6:
            mir_map[i] = i
        else:
            mir_map[i] = n_pos + len(P_neg_list)
            pm = P_pos[i].copy()
            pm[0] = -pm[0]
            P_neg_list.append(pm)
            UV_neg_list.append(UV_pos[i].copy())

    P_all = np.vstack([P_pos, np.asarray(P_neg_list, dtype=np.float32)]) if P_neg_list else P_pos
    UV_all = np.vstack([UV_pos, np.asarray(UV_neg_list, dtype=np.float32)]) if UV_neg_list else UV_pos
    T_neg = np.stack([mir_map[T_pos[:, 0]], mir_map[T_pos[:, 2]], mir_map[T_pos[:, 1]]], axis=1).astype(np.uint32)
    T_all = np.vstack([T_pos, T_neg])
    return P_all, UV_all, T_all


def drape_parametric_garment(
    body_ctx: BodyContext,
    spec: ppat.TailoredBlockSpec,
    belted: bool = True,
    sleeveless: bool = False,
    uv_scale: float = 2.4,
    min_gap: float = 0.0082,
    symmetrize: bool = True,
) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray, Dict[str, Any]]:
    """Run F1 (parametric block) + F2 (symmetric PBD drape) + exact X=0 mirror + welded sleeve cuff cleanup + skin clearance."""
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
    if symmetrize:
        P, UV, T = _symmetrize_mesh_from_pos_x(P, UV, T)
    if not sleeveless:
        P = clean_sleeve_cuffs(P, T, body_ctx, max_ease_m=0.0115, n_smooth=6)
    asym_mm = 0.0
    if symmetrize:
        P, asym_mm = enforce_bilateral_symmetry(P)
    P, pen = enforce_skin_clearance(P, T, body_ctx.BP, body_ctx.VN, min_gap=min_gap, check_edges=False)
    if not sleeveless:
        P = _clamp_sleeve_outliers_post_clearance(P, T, body_ctx, max_ease_m=0.0125)
    else:
        waist_y = float(body_ctx.meas.waist_y)
        d_v, nn_v = body_ctx.tree.query(P)
        clr_v = ((P - body_ctx.BP[nn_v]) * body_ctx.VN[nn_v]).sum(axis=1)
        front_skirt = (P[:, 1] < waist_y - 0.03) & (P[:, 2] > -0.02)
        bad_v = front_skirt & (clr_v < 0.0115) & (d_v < 0.050)
        if np.any(bad_v):
            P[bad_v] += body_ctx.VN[nn_v[bad_v]] * (0.0119 - clr_v[bad_v])[:, None]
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
    min_gap: float = 0.0082,
    sleeveless: bool = False,
) -> Tuple[np.ndarray, np.ndarray, Dict[str, Any]]:
    """F4: Cross-sex hm08 _VIDX retarget + welded sleeve cuff cleanup + skin clearance."""
    t0 = time.perf_counter()
    P_raw = gcore.retarget_mhclo_cross_sex(
        P_src, src_body=src_body, dst_body=dst_ctx.body_id, use_trunk=True, space="gl"
    ).astype(np.float32)
    retarget_ms = (time.perf_counter() - t0) * 1000.0
    if not sleeveless:
        P_raw = clean_sleeve_cuffs(P_raw, T_src, dst_ctx, max_ease_m=0.0115, n_smooth=6)
    P_dst, pen = enforce_skin_clearance(P_raw, T_src, dst_ctx.BP, dst_ctx.VN, min_gap=min_gap, check_edges=False)
    if not sleeveless:
        P_dst = _clamp_sleeve_outliers_post_clearance(P_dst, T_src, dst_ctx, max_ease_m=0.0125)
    else:
        waist_y = float(dst_ctx.meas.waist_y)
        d_v, nn_v = dst_ctx.tree.query(P_dst)
        clr_v = ((P_dst - dst_ctx.BP[nn_v]) * dst_ctx.VN[nn_v]).sum(axis=1)
        front_skirt = (P_dst[:, 1] < waist_y - 0.03) & (P_dst[:, 2] > -0.02)
        bad_v = front_skirt & (clr_v < 0.0115) & (d_v < 0.050)
        if np.any(bad_v):
            P_dst[bad_v] += dst_ctx.VN[nn_v[bad_v]] * (0.0119 - clr_v[bad_v])[:, None]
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
    height: float = 0.048,
    flare_top: float = 0.002,
    base_ease: float = 0.005,
    front_gap_deg: float = 34.0,
    n_ring: int = 40,
    n_rows: int = 6,
    P_cloth: Optional[np.ndarray] = None,
    T_cloth: Optional[np.ndarray] = None,
) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """Tailored Mandarin/Chancery standing collar extruded directly from the actual draped cloth neckline (zero neck-hole gap)."""
    neck_y = float(body_ctx.meas.neck_y)
    bust_y = float(body_ctx.meas.bust_y)
    sh_max_x = abs(float(body_ctx.jpos["LeftArm"][0])) - 0.022
    eff_h = min(float(height), 0.048)

    nmask = np.abs(body_ctx.BP[:, 1] - (neck_y - 0.005)) <= 0.024
    sub_n = body_ctx.BP[nmask] if np.any(nmask) else body_ctx.BP
    cz = float(np.median(sub_n[:, 2]))
    rx_neck = float(np.percentile(np.abs(sub_n[:, 0]), 94))
    rz_neck = float(np.percentile(np.abs(sub_n[:, 2] - cz), 94))

    gap_rad = math.radians(front_gap_deg)
    ang_start = 0.5 * math.pi - 0.5 * gap_rad  # +Z front is pi/2
    angs = np.linspace(ang_start + gap_rad, ang_start + 2.0 * math.pi, n_ring)

    # Extract actual topological neck-hole boundary vertices from (P_cloth, T_cloth)
    rim_r = np.zeros(n_ring, dtype=np.float64)
    rim_y = np.zeros(n_ring, dtype=np.float64)
    used_topo = False
    if P_cloth is not None and len(P_cloth) > 20:
        if T_cloth is not None and len(T_cloth) > 10:
            bverts = _find_boundary_vertices(T_cloth, P=P_cloth)
            cand = P_cloth[bverts] if len(bverts) > 0 else P_cloth
        else:
            cand = P_cloth
        neck_cand = cand[
            (cand[:, 1] > bust_y + 0.035)
            & (np.abs(cand[:, 0]) < min(rx_neck + 0.055, sh_max_x))
            & (np.abs(cand[:, 2] - cz) < rz_neck + 0.065)
        ]
        if len(neck_cand) >= 10:
            # Measure radial distance and height per angular direction around (0, cz)
            ca_c = neck_cand[:, 0]
            cz_c = neck_cand[:, 2] - cz
            r_c = np.hypot(ca_c, cz_c)
            a_c = np.arctan2(cz_c, ca_c)
            # Keep inner rim (exclude outer shoulder boundary points if any slipped in)
            keep_inner = r_c <= max(rx_neck, rz_neck) + 0.048
            if np.sum(keep_inner) >= 8:
                ca_c, cz_c, r_c, a_c = ca_c[keep_inner], cz_c[keep_inner], r_c[keep_inner], a_c[keep_inner]
                y_c = neck_cand[keep_inner, 1]
                # Bilaterally mirror samples across X=0 for crisp symmetry
                r_both = np.concatenate([r_c, r_c])
                y_both = np.concatenate([y_c, y_c])
                a_both = np.concatenate([a_c, np.arctan2(cz_c, -ca_c)])
                for j, an in enumerate(angs):
                    da = np.abs(np.arctan2(np.sin(a_both - an), np.cos(a_both - an)))
                    w = np.exp(-((da / 0.28) ** 2))
                    ws = float(w.sum())
                    if ws > 1e-6:
                        rim_r[j] = float((w * r_both).sum() / ws)
                        rim_y[j] = float((w * y_both).sum() / ws)
                    else:
                        rim_r[j] = rx_neck + 0.008
                        rim_y[j] = neck_y - 0.020
                # Keep collar snugly hugged against actual neck skin (never wider than neck + 16 mm!)
                for j, an in enumerate(angs):
                    ca, sa = math.cos(an), math.sin(an)
                    r_skin_ang = 1.0 / max(math.hypot(ca / max(rx_neck, 0.04), sa / max(rz_neck, 0.04)), 1e-6)
                    rim_r[j] = min(max(rim_r[j], r_skin_ang + 0.0058), r_skin_ang + 0.0155)
                # Smooth along ring
                for _ in range(3):
                    rim_r[1:-1] = 0.25 * rim_r[:-2] + 0.50 * rim_r[1:-1] + 0.25 * rim_r[2:]
                    rim_y[1:-1] = 0.25 * rim_y[:-2] + 0.50 * rim_y[1:-1] + 0.25 * rim_y[2:]
                used_topo = True

    if not used_topo:
        for j, an in enumerate(angs):
            ca, sa = math.cos(an), math.sin(an)
            r_skin_ang = 1.0 / max(math.hypot(ca / max(rx_neck, 0.04), sa / max(rz_neck, 0.04)), 1e-6)
            rim_r[j] = r_skin_ang + 0.0085
            back_t = 0.5 * (1.0 - sa)
            rim_y[j] = neck_y - 0.024 + 0.010 * back_t

    P_out = np.zeros((n_rows, n_ring, 3), dtype=np.float32)
    P_in = np.zeros((n_rows, n_ring, 3), dtype=np.float32)
    thick = 0.0032
    for j, an in enumerate(angs):
        ca, sa = math.cos(an), math.sin(an)
        back_t = 0.5 * (1.0 - sa)
        edge_fade = math.sin(math.pi * (j / float(max(n_ring - 1, 1)))) ** 0.42
        r_skin_ang = 1.0 / max(math.hypot(ca / max(rx_neck, 0.04), sa / max(rz_neck, 0.04)), 1e-6)
        # Seat base -9 mm cleanly INTO the cloth neckline seam so ZERO gap and ZERO cloth rim peeks inside!
        y0 = float(rim_y[j]) - 0.009
        r_bot = float(rim_r[j]) + 0.0012
        # Top edge hugs cleanly inward toward neck skin (tailored Mandarin collar, never flaring open!)
        r_top = min(r_bot, r_skin_ang + 0.0085) + min(float(flare_top), 0.0010)
        local_h = eff_h * (0.42 + 0.58 * back_t) * (0.45 + 0.55 * edge_fade) + 0.008
        for ri in range(n_rows):
            tf = ri / max(n_rows - 1, 1)
            rad = (1.0 - tf) * r_bot + tf * r_top
            rad = min(rad, sh_max_x / max(abs(ca), 0.25))
            yv = y0 + local_h * tf
            P_out[ri, j] = (ca * rad, yv, cz + sa * rad)
            P_in[ri, j] = (ca * max(rad - thick, 0.03), yv, cz + sa * max(rad - thick, 0.03))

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
    P_flat, _ = enforce_skin_clearance(P_flat, T_arr, body_ctx.BP, body_ctx.VN, min_gap=0.0050, max_dist=0.040)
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

def tighten_under_breeches(
    P_p: np.ndarray,
    T_p: np.ndarray,
    body_ctx: BodyContext,
    max_skin_offset: float = 0.0180,
    min_skin_gap: float = 0.0085,
) -> np.ndarray:
    """Keep under-breeches sleekly fitted to pelvis/hips while giving front knees clean Run-stride ease (+14 mm)."""
    P_out = P_p.astype(np.float32).copy()
    d_b, nn_b = body_ctx.tree.query(P_out)
    too_far = d_b > max_skin_offset
    if np.any(too_far):
        v_dir = P_out[too_far] - body_ctx.BP[nn_b[too_far]]
        v_len = np.maximum(np.linalg.norm(v_dir, axis=1, keepdims=True), 1e-6)
        P_out[too_far] = body_ctx.BP[nn_b[too_far]] + (v_dir / v_len) * (max_skin_offset - 0.0015)
    P_out, _ = enforce_skin_clearance(P_out, T_p, body_ctx.BP, body_ctx.VN, min_gap=min_skin_gap, max_dist=0.055, check_edges=False)
    # Front knee cap Run-stride ease (+14.0 mm) so bent knees never LBS-pinch through breeches
    knee_y = float(body_ctx.jpos["LeftLeg"][1]) if "LeftLeg" in body_ctx.jpos else float(body_ctx.meas.waist_y) - 0.50
    d_k, nn_k = body_ctx.tree.query(P_out)
    clr_k = ((P_out - body_ctx.BP[nn_k]) * body_ctx.VN[nn_k]).sum(axis=1)
    knee_front = (np.abs(P_out[:, 1] - knee_y) < 0.10) & (P_out[:, 2] > -0.01) & (d_k < 0.055)
    need_k = knee_front & (clr_k < 0.0140)
    if np.any(need_k):
        P_out[need_k] += body_ctx.VN[nn_k[need_k]] * (0.0144 - clr_k[need_k])[:, None]
    return P_out


def fit_sculpted_kilt_over_breeches(
    kilt_part: gcore.Part,
    V_breeches: np.ndarray,
    body_ctx: BodyContext,
    open_dorsal_tail: bool = False,
) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """Fit a sleek, tailored pteruges war-kilt smoothly over `V_breeches`:
      - Drops bloated raw hoop-skirt radii (fits directly to tailored breech contour + athletic A-line flare)
      - Keeps raised pteruges strap ridges strictly non-negative (>= 0) so valleys NEVER dip into hip breeches!
      - Smooths on position-welded topology + locks col 0 == col C_k so center-back UV seam stays 0.000 mm shut!
    """
    R_k, C_k = kilt_part.P.shape[:2]
    G_k = arms2.to_gl(kilt_part.P.reshape(-1, 3)).reshape(R_k, C_k, 3).astype(np.float64)
    y_rows = G_k[:, :, 1].mean(axis=1)
    cz_rows = np.median(G_k[:, :, 2], axis=1)
    top_to_bot = np.argsort(-y_rows)
    y_top, y_bot = float(y_rows[top_to_bot[0]]), float(y_rows[top_to_bot[-1]])
    y_span = max(y_top - y_bot, 0.10)

    hip_b = V_breeches[(V_breeches[:, 1] >= y_bot - 0.03) & (V_breeches[:, 1] <= y_top + 0.03)]
    cz_global = float(np.median(hip_b[:, 2])) if len(hip_b) > 20 else float(np.median(cz_rows))

    udir = np.zeros((R_k, C_k, 2), dtype=np.float64)
    strap_detail = np.zeros((R_k, C_k), dtype=np.float64)
    req_smooth = np.zeros((R_k, C_k), dtype=np.float64)

    for r_i in range(R_k):
        cz_r = 0.5 * cz_rows[r_i] + 0.5 * cz_global
        cz_rows[r_i] = cz_r
        dx = G_k[r_i, :, 0]
        dz = G_k[r_i, :, 2] - cz_r
        rr = np.maximum(np.hypot(dx, dz), 1e-6)
        udir[r_i, :, 0] = dx / rr
        udir[r_i, :, 1] = dz / rr
        spec_f = np.fft.rfft(rr)
        spec_low = np.zeros_like(spec_f)
        spec_low[:4] = spec_f[:4]
        sm = np.fft.irfft(spec_low, n=C_k)
        sd_raw = rr - sm
        strap_detail[r_i] = np.clip(sd_raw - float(np.percentile(sd_raw, 12)), 0.0, 0.0065)

        drop_f = max(0.0, min(1.0, (y_top - float(y_rows[r_i])) / y_span))
        ease_row = 0.0095 + 0.0070 * drop_f
        band_m = np.abs(V_breeches[:, 1] - y_rows[r_i]) <= 0.032
        if np.any(band_m):
            sub_q = V_breeches[band_m]
            q_r = np.hypot(sub_q[:, 0], sub_q[:, 2] - cz_r) + ease_row
            dots = sub_q[:, 0:1] * udir[r_i, :, 0][None, :] + (sub_q[:, 2:3] - cz_r) * udir[r_i, :, 1][None, :]
            best_c = np.argmax(dots, axis=1)
            bins = np.full(C_k, float(np.percentile(q_r, 35)), dtype=np.float64)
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
            for _ in range(2):
                env = np.maximum(bins, 0.22 * np.roll(env, -1) + 0.56 * env + 0.22 * np.roll(env, 1))
            req_smooth[r_i] = env + 0.0010
        else:
            req_smooth[r_i] = np.minimum(sm, 0.175)

    rad_final_base = req_smooth.copy()
    for k_ord in range(1, R_k):
        r_prev = int(top_to_bot[k_ord - 1])
        r_cur = int(top_to_bot[k_ord])
        if k_ord >= 2:
            cz_rows[r_cur] = 0.72 * cz_rows[r_cur] + 0.28 * cz_rows[r_prev]
        rad_final_base[r_cur] = np.maximum(rad_final_base[r_cur], rad_final_base[r_prev] * 0.985)
    for _ in range(3):
        for k_ord in range(1, R_k - 1):
            r_up = int(top_to_bot[k_ord - 1])
            r_cur = int(top_to_bot[k_ord])
            r_dn = int(top_to_bot[k_ord + 1])
            rad_final_base[r_cur] = np.maximum(
                req_smooth[r_cur],
                0.28 * rad_final_base[r_up] + 0.44 * rad_final_base[r_cur] + 0.28 * rad_final_base[r_dn],
            )

    for r_i in range(R_k):
        r_tot = rad_final_base[r_i] + strap_detail[r_i]
        G_k[r_i, :, 0] = udir[r_i, :, 0] * r_tot
        G_k[r_i, :, 2] = cz_rows[r_i] + udir[r_i, :, 1] * r_tot

    kilt_part.P = np.stack([G_k[:, :, 0], -G_k[:, :, 2], G_k[:, :, 1]], axis=-1)
    P_p, N_p, UV_p, T_p = part_to_gl_mesh(kilt_part)

    # Final outward clearance against breeches + body skin (guarantee 0 hip clipping!)
    _, nn_sk = body_ctx.tree.query(V_breeches)
    VN_br = body_ctx.VN[nn_sk]
    P_p, _ = enforce_skin_clearance(P_p, T_p, V_breeches, VN_br, min_gap=0.0070, max_dist=0.055, check_edges=False)
    # Position-welded Laplacian smooth so center-back UV seam (col 0 vs col C_k) NEVER splits open!
    P_p = _welded_laplacian_smooth(P_p, T_p, n_iters=2, alpha=0.42)
    P_p, _ = enforce_skin_clearance(P_p, T_p, V_breeches, VN_br, min_gap=0.0070, max_dist=0.055, check_edges=False)
    P_p, _ = enforce_skin_clearance(P_p, T_p, body_ctx.BP, body_ctx.VN, min_gap=0.0100, max_dist=0.055, check_edges=False)
    if kilt_part.closed:
        cols_uv = C_k + 1
        P_grid = P_p.reshape(R_k, cols_uv, 3).copy()
        seam_mid = 0.5 * (P_grid[:, 0, :] + P_grid[:, C_k, :])
        P_grid[:, 0, :] = seam_mid
        P_grid[:, C_k, :] = seam_mid
        P_p = P_grid.reshape(-1, 3)

    if open_dorsal_tail:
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


def _mirror_mesh_x(P: np.ndarray, UV: np.ndarray, T: np.ndarray) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """Exact bilateral X=0 mirror with flipped triangle winding so outward normals stay 100% consistent."""
    P_m = P.astype(np.float32).copy()
    P_m[:, 0] = -P_m[:, 0]
    T_m = T[:, [0, 2, 1]].astype(np.uint32).copy()
    N_m = compute_smooth_normals(P_m, T_m)
    return P_m, N_m, UV.astype(np.float32).copy(), T_m


def _extend_lame_shingle_overlap(P_in: np.ndarray, body_ctx: BodyContext) -> np.ndarray:
    """Extend lower pauldron lames +2.4 cm upward along -u_arm so consecutive lames overlap like airtight roof shingles."""
    P_out = P_in.astype(np.float64).copy()
    sh = np.asarray(body_ctx.jpos["LeftArm"], dtype=np.float64)
    el = np.asarray(body_ctx.jpos["LeftForeArm"], dtype=np.float64)
    arm_vec = el - sh
    arm_len = max(float(np.linalg.norm(arm_vec)), 1e-6)
    u_arm = arm_vec / arm_len

    t_arm = ((P_out - sh[None, :]) @ u_arm) / arm_len
    t_mean = float(t_arm.mean())
    t_min, t_max = float(t_arm.min()), float(t_arm.max())
    if t_mean > 0.14 and (t_max - t_min) > 0.035:
        # Upper half of each lame slides smoothly +2.4 cm under the lame/cop above it (ZERO horizontal slits!)
        up_w = np.clip((t_max - t_arm) / max(t_max - t_min, 1e-4), 0.0, 1.0)
        P_out -= (up_w * 0.024)[:, None] * u_arm[None, :]
        # Slightly flare lower edge outward (+2.5 mm) so roof-shingle cascade clears inner lame cleanly
        anchor = np.array([sh[0] - 0.035, sh[1] - 0.035, sh[2]], dtype=np.float64)
        rad_v = P_out - anchor[None, :]
        rad_u = rad_v / np.maximum(np.linalg.norm(rad_v, axis=1, keepdims=True), 1e-6)
        dn_w = 1.0 - up_w
        P_out += rad_u * (dn_w * 0.0025)[:, None]
    return P_out


def _seat_left_pauldron_assembly(
    left_meshes: List[Tuple[np.ndarray, np.ndarray]],
    V_host: Optional[np.ndarray],
    body_ctx: BodyContext,
    min_host_gap: float = 0.0040,
    min_skin_gap: float = 0.0070,
) -> List[Tuple[np.ndarray, np.ndarray]]:
    """Seat an entire +X (Left) pauldron assembly (cop + haute-piece + lames) TOGETHER with ONE shared
    thickness-preserving radial shift. Preserves 100% of the 4.4 mm solid double-walled shell thickness and
    prevents cop and lames from separating into see-through horizontal gaps!
    """
    if not left_meshes:
        return []
    sh = np.asarray(body_ctx.jpos["LeftArm"], dtype=np.float64)
    anchor = np.array([sh[0] - 0.035, sh[1] - 0.035, sh[2]], dtype=np.float64)

    ext_pts = [_extend_lame_shingle_overlap(P_in, body_ctx) for P_in, _ in left_meshes]
    P_all = np.vstack(ext_pts)
    asm_dir = P_all.mean(axis=0) - anchor
    u_rad = asm_dir / max(float(np.linalg.norm(asm_dir)), 1e-6)

    # Single shared host clearance shift for the whole assembly (lames stay locked to cop!)
    shift_tot = 0.0
    if V_host is not None and len(V_host) > 0:
        hm = (V_host[:, 0] > sh[0] - 0.14) & (V_host[:, 1] > sh[1] - 0.24)
        Vh = V_host[hm] if np.any(hm) else V_host
        htree = cKDTree(Vh)
        d_h, nn_h = htree.query(P_all)
        near_h = d_h < 0.034
        if np.any(near_h):
            r_loc = P_all[near_h] - anchor[None, :]
            r_loc /= np.maximum(np.linalg.norm(r_loc, axis=1, keepdims=True), 1e-6)
            clr_h = ((P_all[near_h] - Vh[nn_h[near_h]]) * r_loc).sum(axis=1)
            worst_h = float(np.percentile(clr_h, 4))
            if worst_h < min_host_gap:
                shift_tot = max(shift_tot, min(min_host_gap - worst_h, 0.016))

    # Single shared skin clearance shift (never per-vertex crushing!)
    P_chk = (P_all + u_rad[None, :] * shift_tot).astype(np.float32)
    d_s, nn_s = body_ctx.tree.query(P_chk)
    near_s = d_s < 0.045
    if np.any(near_s):
        clr_s = ((P_chk[near_s] - body_ctx.BP[nn_s[near_s]]) * body_ctx.VN[nn_s[near_s]]).sum(axis=1)
        worst_s = float(clr_s.min())
        if worst_s < min_skin_gap:
            shift_tot += min(min_skin_gap - worst_s + 0.001, 0.018)

    results: List[Tuple[np.ndarray, np.ndarray]] = []
    for P_e, (_, T_in) in zip(ext_pts, left_meshes):
        P_f = (P_e + u_rad[None, :] * shift_tot).astype(np.float32)
        N_f = compute_smooth_normals(P_f, T_in)
        results.append((P_f, N_f))
    return results


def _seat_single_left_pauldron(
    P_in: np.ndarray,
    T_in: np.ndarray,
    V_host: Optional[np.ndarray],
    body_ctx: BodyContext,
    min_host_gap: float = 0.0040,
    min_skin_gap: float = 0.0070,
    max_skin_offset: float = 0.042,
) -> Tuple[np.ndarray, np.ndarray]:
    """Single-part convenience wrapper over `_seat_left_pauldron_assembly`."""
    return _seat_left_pauldron_assembly(
        [(P_in, T_in)], V_host, body_ctx, min_host_gap=min_host_gap, min_skin_gap=min_skin_gap
    )[0]


def snug_pauldrons_over_cloth(
    pauldron_parts: Sequence[gcore.Part],
    P_cloth: np.ndarray,
    N_cloth: np.ndarray,
    body_ctx: BodyContext,
    max_float_m: float = 0.0105,
    min_cloth_gap: float = 0.0035,
    min_skin_gap: float = 0.0075,
) -> List[Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]]:
    """Seat sculpted `forged_pauldrons` snugly onto an underlying coat/tunic as ONE cohesive assembly with exact ±X symmetry."""
    left_records: List[Tuple[np.ndarray, np.ndarray, np.ndarray]] = []
    for pt in pauldron_parts:
        if pt is None or getattr(pt, "P", None) is None:
            continue
        P_p, _, UV_p, T_p = part_to_gl_mesh(pt)
        if float(P_p[:, 0].mean()) < 0.0:
            continue
        left_records.append((P_p, UV_p, T_p))
    seated = _seat_left_pauldron_assembly(
        [(r[0], r[2]) for r in left_records], P_cloth, body_ctx, min_host_gap=min_cloth_gap, min_skin_gap=min_skin_gap
    )
    out: List[Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]] = []
    for (_, UV_p, T_p), (P_L, N_L) in zip(left_records, seated):
        out.append((P_L, N_L, UV_p, T_p))
        out.append(_mirror_mesh_x(P_L, UV_p, T_p))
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
        P_out = _welded_laplacian_smooth(P_out, T_p, active_mask=spike, n_iters=3, alpha=0.50)
        P_out, _ = enforce_skin_clearance(P_out, T_p, body_ctx.BP, body_ctx.VN, min_gap=min_skin_gap, max_dist=0.055, check_edges=False)
    return P_out


def fit_forged_pauldrons_over_cuirass(
    P_p: np.ndarray,
    T_p: np.ndarray,
    V_cuir: Optional[np.ndarray],
    VN_cuir: Optional[np.ndarray],
    body_ctx: BodyContext,
    min_cuir_gap: float = 0.0045,
    min_skin_gap: float = 0.0070,
    max_body_offset: float = 0.042,
) -> Tuple[np.ndarray, np.ndarray]:
    """Seat a single forged armor pauldron cleanly outside cuirass+gorget (0 sideways explosions)."""
    if float(P_p[:, 0].mean()) >= 0.0:
        return _seat_single_left_pauldron(
            P_p, T_p, V_cuir, body_ctx, min_host_gap=min_cuir_gap, min_skin_gap=min_skin_gap, max_skin_offset=max_body_offset
        )
    P_flip = P_p.copy()
    P_flip[:, 0] *= -1.0
    T_flip = T_p[:, [0, 2, 1]]
    P_L, _ = _seat_single_left_pauldron(
        P_flip, T_flip, V_cuir, body_ctx, min_host_gap=min_cuir_gap, min_skin_gap=min_skin_gap, max_skin_offset=max_body_offset
    )
    P_R = P_L.copy()
    P_R[:, 0] *= -1.0
    N_R = compute_smooth_normals(P_R, T_p)
    return P_R, N_R


def fit_forged_pauldrons_symmetric(
    paul_parts: Sequence[gcore.Part],
    V_cuir: Optional[np.ndarray],
    body_ctx: BodyContext,
    min_cuir_gap: float = 0.0045,
    min_skin_gap: float = 0.0070,
    max_skin_offset: float = 0.042,
) -> List[Tuple[str, np.ndarray, np.ndarray, np.ndarray, np.ndarray]]:
    """Build 100% bit-for-bit bilaterally symmetric cohesive forged armor pauldrons (canonical +X assembly mirrored to -X)."""
    left_records: List[Tuple[str, np.ndarray, np.ndarray, np.ndarray]] = []
    for pt in paul_parts:
        if pt is None or getattr(pt, "P", None) is None:
            continue
        fab = str((pt.paint or {}).get("fabric", ""))
        P_p, _, UV_p, T_p = part_to_gl_mesh(pt)
        if float(P_p[:, 0].mean()) < 0.0:
            continue
        left_records.append((fab, P_p, UV_p, T_p))
    seated = _seat_left_pauldron_assembly(
        [(r[1], r[3]) for r in left_records], V_cuir, body_ctx, min_host_gap=min_cuir_gap, min_skin_gap=min_skin_gap
    )
    out: List[Tuple[str, np.ndarray, np.ndarray, np.ndarray, np.ndarray]] = []
    for (fab, _, UV_p, T_p), (P_L, N_L) in zip(left_records, seated):
        out.append((fab, P_L, N_L, UV_p, T_p))
        P_R, N_R, UV_R, T_R = _mirror_mesh_x(P_L, UV_p, T_p)
        out.append((fab, P_R, N_R, UV_R, T_R))
    return out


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
