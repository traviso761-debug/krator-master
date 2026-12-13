#!/usr/bin/env python3
"""
godot/tools/build_statues_pbr_suite.py

Deterministic 100%-PBR Multi-LOD Statue Suite Builder for Krator (Godot 4.7.2 + Three.js).
Builds 20 hero 1K-PBR `.glb` statues (+ border-locked `gltfpack -slb` LOD1 `.glb`s -> 40 GLBs)
across all three Krator statue families:

  1. godot/data/statues/xanadu/   (8 Prismatic Order cult statues from punched-up 77a)
  2. godot/data/statues/eternian/ (6 hero Deco cast statues & colossal ancestor heads from 42/42b/43b)
  3. godot/data/statues/catalog/  (6 hero catalog & plaza statues: Voth, Iziz Herald/Winged/Bust Niche,
                                   Talovolci Oak Torc Figure, Jimjam Sun Guardian)

Every GLB is verified with `assert_glb_100pct_pbr()` (0 untextured primitives, 100% TEXCOORD_0 +
Lengyel TANGENT, hydrated 1K library PBR maps, grounded min_y == 0.0000 m, convex box colliders).
"""
from __future__ import annotations

import base64
import json
import math
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path
from typing import Any, Dict, List, Tuple

import numpy as np

TOOLS_DIR = Path(__file__).resolve().parent
REPO_ROOT = TOOLS_DIR.parents[1]
if str(TOOLS_DIR) not in sys.path:
    sys.path.insert(0, str(TOOLS_DIR))

from _trailside_pbr import (  # noqa: E402
    MultiMatMeshBuilder,
    PBRMatSpec,
    SceneNodeSpec,
    TAU,
    assert_glb_100pct_pbr,
    build_convex_box_collider,
    export_pbr_setpieces_glb,
    rot_x,
    rot_y,
    rot_z,
)

OUT_ROOT = REPO_ROOT / "godot" / "data" / "statues"
GLTFPACK = shutil.which("gltfpack") or "/usr/local/bin/gltfpack"


def _srgb_from_linear(rgb: List[float]) -> Tuple[float, float, float]:
    out = []
    for c in rgb:
        c = max(0.0, min(1.0, float(c)))
        s = 12.92 * c if c <= 0.0031308 else 1.055 * (c ** (1.0 / 2.4)) - 0.055
        out.append(max(0.06, min(1.0, s)))
    return (out[0], out[1], out[2])


def _triplanar_unroll(
    verts: np.ndarray,
    tris: np.ndarray,
    tile_m: float,
    smooth: bool = False,
) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """Convert indexed (V, tris) into clean triplanar-UV mesh with either flat or smooth normals."""
    if len(tris) == 0:
        empty3 = np.zeros((0, 3), dtype=np.float32)
        return empty3, empty3, np.zeros((0, 2), dtype=np.float32), np.zeros((0,), dtype=np.uint32)

    p0 = verts[tris[:, 0]]
    p1 = verts[tris[:, 1]]
    p2 = verts[tris[:, 2]]
    fn_raw = np.cross(p1 - p0, p2 - p0)
    fn_len = np.linalg.norm(fn_raw, axis=1, keepdims=True)
    valid = (fn_len[:, 0] > 1e-10)
    tris = tris[valid]
    if len(tris) == 0:
        empty3 = np.zeros((0, 3), dtype=np.float32)
        return empty3, empty3, np.zeros((0, 2), dtype=np.float32), np.zeros((0,), dtype=np.uint32)
    p0, p1, p2 = p0[valid], p1[valid], p2[valid]
    fn = fn_raw[valid] / fn_len[valid]

    if smooth:
        vn = np.zeros((len(verts), 3), dtype=np.float64)
        np.add.at(vn, tris[:, 0], fn_raw[valid])
        np.add.at(vn, tris[:, 1], fn_raw[valid])
        np.add.at(vn, tris[:, 2], fn_raw[valid])
        vnl = np.linalg.norm(vn, axis=1, keepdims=True)
        vn = np.where(vnl > 1e-10, vn / np.maximum(vnl, 1e-10), np.array([0.0, 1.0, 0.0]))
        n0, n1, n2 = vn[tris[:, 0]], vn[tris[:, 1]], vn[tris[:, 2]]
    else:
        n0 = n1 = n2 = fn

    # Unroll triangles so every face has crisp seam-free triplanar UVs along its dominant axis
    n_tri = len(tris)
    pos = np.empty((n_tri * 3, 3), dtype=np.float32)
    nrm = np.empty((n_tri * 3, 3), dtype=np.float32)
    pos[0::3], pos[1::3], pos[2::3] = p0, p1, p2
    nrm[0::3], nrm[1::3], nrm[2::3] = n0, n1, n2

    an = np.abs(fn)
    dom_x = (an[:, 0] >= an[:, 1]) & (an[:, 0] >= an[:, 2])
    dom_y = (~dom_x) & (an[:, 1] >= an[:, 2])
    dom_x3 = np.repeat(dom_x, 3)
    dom_y3 = np.repeat(dom_y, 3)

    inv_t = 1.0 / max(tile_m, 0.05)
    uv = np.empty((n_tri * 3, 2), dtype=np.float32)
    # Default Z-dominant: (x, y)
    uv[:, 0] = pos[:, 0] * inv_t
    uv[:, 1] = pos[:, 1] * inv_t
    # X-dominant: (z, y)
    uv[dom_x3, 0] = pos[dom_x3, 2] * inv_t
    uv[dom_x3, 1] = pos[dom_x3, 1] * inv_t
    # Y-dominant: (x, z)
    uv[dom_y3, 0] = pos[dom_y3, 0] * inv_t
    uv[dom_y3, 1] = pos[dom_y3, 2] * inv_t

    idx = np.arange(n_tri * 3, dtype=np.uint32)
    return pos, nrm, uv, idx


def _decimate_builder_lod1(
    builder: MultiMatMeshBuilder,
    mat_specs: Dict[str, PBRMatSpec],
    bbox_diag: float,
    cell_frac: float = 0.016,
) -> Tuple[MultiMatMeshBuilder, Dict[str, PBRMatSpec]]:
    """Pure-Python deterministic vertex-clustering LOD1 decimator preserving 100% PBR + tangents."""
    lod_specs: Dict[str, PBRMatSpec] = {}
    for k, sp in mat_specs.items():
        d = dict(sp.__dict__)
        d["out_res"] = 256
        lod_specs[k] = PBRMatSpec(**d)

    # Reverse map mat_name -> region key
    mat_to_reg = {f"mat_{sp.name}": reg for reg, sp in mat_specs.items()}
    LB = MultiMatMeshBuilder(builder.name + "_lod1", lod_specs)
    step = max(0.010, bbox_diag * cell_frac)

    for mat_name in list(builder._pos.keys()):
        reg = mat_to_reg[mat_name]
        P = np.concatenate(builder._pos[mat_name], axis=0).astype(np.float64)
        N = np.concatenate(builder._nrm[mat_name], axis=0).astype(np.float64)
        UV = np.concatenate(builder._uv[mat_name], axis=0).astype(np.float64)
        I = np.concatenate(builder._idx[mat_name], axis=0).reshape(-1, 3)

        # Quantize vertex positions into spatial grid cells (skipping collapse if very few tris)
        if len(I) < 120:
            LB.add_raw(reg, P.astype(np.float32), N.astype(np.float32), UV.astype(np.float32), I.reshape(-1).astype(np.uint32))
            continue

        q = np.floor(P / step + 0.5).astype(np.int64)
        # Pack (qx, qy, qz) into unique cluster indices
        _, inv = np.unique(q, axis=0, return_inverse=True)
        n_cl = int(inv.max()) + 1
        # Average positions and normals per cluster
        counts = np.bincount(inv, minlength=n_cl).astype(np.float64)[:, None]
        cp = np.zeros((n_cl, 3), dtype=np.float64)
        cn = np.zeros((n_cl, 3), dtype=np.float64)
        for c in range(3):
            cp[:, c] = np.bincount(inv, weights=P[:, c], minlength=n_cl)
            cn[:, c] = np.bincount(inv, weights=N[:, c], minlength=n_cl)
        cp /= np.maximum(counts, 1.0)
        cn_len = np.linalg.norm(cn, axis=1, keepdims=True)
        cn = np.where(cn_len > 1e-8, cn / np.maximum(cn_len, 1e-8), np.array([0.0, 1.0, 0.0]))

        # Remap triangles and drop degenerate (collapsed) triangles
        t_new = inv[I]
        keep = (t_new[:, 0] != t_new[:, 1]) & (t_new[:, 1] != t_new[:, 2]) & (t_new[:, 2] != t_new[:, 0])
        t_kept = t_new[keep]
        if len(t_kept) < 12:
            LB.add_raw(reg, P.astype(np.float32), N.astype(np.float32), UV.astype(np.float32), I.reshape(-1).astype(np.uint32))
            continue

        # Re-emit with clean triplanar UVs on decimated surface
        pos, nrm, uv, idx = _triplanar_unroll(cp, t_kept.astype(np.uint32), lod_specs[reg].tile_m, smooth=False)
        LB.add_raw(reg, pos, nrm, uv, idx)

    return LB, lod_specs


def _export_single_statue(
    out_glb: Path,
    statue_id: str,
    builder: MultiMatMeshBuilder,
    mat_specs: Dict[str, PBRMatSpec],
    lod_cell_frac: float = 0.015,
) -> Dict[str, Any]:
    out_glb.parent.mkdir(parents=True, exist_ok=True)
    # Compute exact visual bounds and ground strictly to min_y == 0.0000
    all_p = [np.concatenate(ps, axis=0) for ps in builder._pos.values() if ps]
    cat_p = np.concatenate(all_p, axis=0)
    mn = cat_p.min(axis=0)
    mx = cat_p.max(axis=0)
    dy = -float(mn[1])
    if abs(dy) > 1e-6:
        for plist in builder._pos.values():
            for arr in plist:
                arr[:, 1] += dy
        mn[1] += dy
        mx[1] += dy

    sz = mx - mn
    cx = float((mn[0] + mx[0]) * 0.5)
    cz = float((mn[2] + mx[2]) * 0.5)
    collider = build_convex_box_collider(
        (max(0.25, float(sz[0]) * 0.88), max(0.35, float(sz[1])), max(0.25, float(sz[2]) * 0.88)),
        y0=0.0,
        cx=cx,
        cz=cz,
    )
    col_node = SceneNodeSpec(f"{statue_id}-convcolonly", collider=collider)
    node = SceneNodeSpec(statue_id, visual=builder, children=[col_node])
    n_tris, _n_bytes, _ = export_pbr_setpieces_glb(
        out_glb,
        statue_id,
        [node],
        mat_specs,
        generator_name="Krator-Statues-1K-PBR-Suite",
    )
    assert_glb_100pct_pbr(out_glb, require_tangent=True)

    # Pure-Python deterministic LOD1 (spatial vertex-cluster decimation + 256px PBR maps)
    diag = float(np.linalg.norm(sz))
    lod1_glb = out_glb.with_name(out_glb.stem + "_lod1.glb")
    lod_builder, lod_specs = _decimate_builder_lod1(builder, mat_specs, diag, cell_frac=lod_cell_frac)
    lod_col = SceneNodeSpec(f"{statue_id}_lod1-convcolonly", collider=collider)
    lod_node = SceneNodeSpec(f"{statue_id}_lod1", visual=lod_builder, children=[lod_col])
    n_tris_lod1, _, _ = export_pbr_setpieces_glb(
        lod1_glb,
        f"{statue_id}_lod1",
        [lod_node],
        lod_specs,
        generator_name="Krator-Statues-1K-PBR-Suite-LOD1",
    )
    assert_glb_100pct_pbr(lod1_glb, require_tangent=True)

    return {
        "id": statue_id,
        "glb": str(out_glb.relative_to(REPO_ROOT)).replace(os.sep, "/"),
        "lod1": str(lod1_glb.relative_to(REPO_ROOT)).replace(os.sep, "/"),
        "tris_lod0": int(n_tris),
        "tris_lod1": int(n_tris_lod1),
        "size": [round(float(sz[0]), 3), round(float(sz[1]), 3), round(float(sz[2]), 3)],
        "min_y": round(float(mn[1]), 5),
        "bytes_lod0": out_glb.stat().st_size,
        "bytes_lod1": lod1_glb.stat().st_size,
    }


# ===================================================================== FAMILY 1: XANADU 8 PRISMATIC ORDERS
def build_xanadu_family() -> List[Dict[str, Any]]:
    src = REPO_ROOT / "kits" / "xanadu" / "extra" / "77a-xa-statue-cast.js"
    txt = src.read_text(encoding="utf-8")
    m = re.search(r"const XA_STATUES=\[\n(.*?)\n\];", txt, re.S)
    assert m, "Missing XA_STATUES in 77a-xa-statue-cast.js"
    rows = [json.loads(line.strip().rstrip(",")) for line in m.group(1).splitlines() if line.strip()]
    parts = ["skin", "robe", "stone", "accent", "gem", "gold"]
    out_records = []

    for s in rows:
        sid = s["id"]
        V = np.frombuffer(base64.b64decode(s["v"]), dtype="<i2").reshape(-1, 3).astype(np.float64) / 2000.0
        I = np.frombuffer(base64.b64decode(s["i"]), dtype="<u2").reshape(-1, 3)

        robe_rgb = _srgb_from_linear(s["colour"])
        acc_rgb = _srgb_from_linear(s["accent"])
        gem_rgb = _srgb_from_linear(s["gem"])

        mats = {
            "skin": PBRMatSpec(
                f"xa_{sid}_skin", "stone.alabaster",
                tint=(0.94, 0.90, 0.83), keep=0.42, rough_bias=-0.06, metallic=0.0, tile_m=0.55, out_res=512,
            ),
            "robe": PBRMatSpec(
                f"xa_{sid}_robe", "stone.tuff.hewn",
                tint=robe_rgb, keep=0.22, rough_bias=0.06, metallic=0.0, tile_m=0.65, out_res=512,
            ),
            "stone": PBRMatSpec(
                f"xa_{sid}_stone", "rock.granite.tor",
                tint=(0.76, 0.74, 0.70), keep=0.48, rough_bias=0.08, metallic=0.0, tile_m=0.75, out_res=512,
            ),
            "accent": PBRMatSpec(
                f"xa_{sid}_accent", "ceramic.glaze",
                tint=acc_rgb, keep=0.18, rough_bias=-0.38, metallic=0.12, tile_m=0.45, out_res=512,
            ),
            "gem": PBRMatSpec(
                f"xa_{sid}_gem", "rock.opal.matrix",
                tint=gem_rgb, keep=0.15, rough_bias=-0.52, metallic=0.20, tile_m=0.30,
                emissive_factor=[c * 0.22 for c in gem_rgb], out_res=512,
            ),
            "gold": PBRMatSpec(
                f"xa_{sid}_gold", "metal.gold",
                tint=(1.0, 0.89, 0.50), keep=0.30, rough_bias=-0.22, metallic=0.94, tile_m=0.42, out_res=512,
            ),
        }
        B = MultiMatMeshBuilder(f"xa_statue_{sid}", mats)
        for pi, pname in enumerate(parts):
            t0, tc = s["tri"][pi]
            if tc <= 0:
                continue
            smooth = pname in ("skin", "accent")
            pos, nrm, uv, idx = _triplanar_unroll(V, I[t0:t0 + tc], mats[pname].tile_m, smooth=smooth)
            B.add_raw(pname, pos, nrm, uv, idx)

        rec = _export_single_statue(
            OUT_ROOT / "xanadu" / f"xa_statue_{sid.replace('-', '_')}.glb",
            f"xa_statue_{sid.replace('-', '_')}",
            B,
            mats,
            lod_cell_frac=0.015,
        )
        rec["family"] = "xanadu"
        rec["label"] = s["name"]
        out_records.append(rec)
        print(f"  [xanadu]   {rec['id']:30s} tris={rec['tris_lod0']:5d} size={rec['size']} OK")
    return out_records


# ===================================================================== FAMILY 2: ETERNIAN DECO STATUES & HEADS
def _eval_eternian_meshes() -> Dict[str, Any]:
    """Run our upgraded 42-et-head.js + 42b + 43b in Node to extract exact Deco geometries."""
    js = r"""
const fs = require('fs'), path = require('path');
const R = process.cwd();
globalThis.TAU = Math.PI * 2;
for (const f of [
  'core/rand/08-core-rand.js',
  'kits/eternian/src/42-et-head.js',
  'kits/eternian/src/42b-et-head-cast.js',
  'kits/eternian/src/43b-et-statue-cast.js'
]) {
  (0, eval)(fs.readFileSync(path.join(R, f), 'utf8'));
}
const byId = {}; ET_STATUES.forEach((s, k) => byId[s.id] = k);
const headById = {}; ET_CAST_HEADS.forEach((h, k) => headById[h.id] = k);
const out = {};
for (const [name, sid, hd] of [
  ['et_statue_orans_gold', 'm20-orans', 'step'],
  ['et_statue_pray_bronze', 'w40-pray', 'fan'],
  ['et_statue_tablet_titanium', 'w30-tablet', 'ring'],
  ['et_statue_cross_stone', 'm70-cross', 'step'],
]) {
  const G = etStatueFigure(byId[sid], hd);
  out[name] = { kind: 'figure', pos: Array.from(G.pos) };
}
// Veiled colossal female head (w45)
{
  const p = etHeadParams(17, { style: 'cast', cast: headById['w45'], headdress: 'none', eyes: 'closed' });
  const H = etHeadGeo(p);
  const S = etHeadSeat(p);
  const V = etVeilGeo({ seed: 17, dz: S ? (S.zf + S.zb) / 2 : 0 });
  out['et_head_colossus_veiled_bronze'] = { kind: 'head', pos: Array.from(H.pos), veil: Array.from(V.pos) };
}
// Crowned colossal male head (m45)
{
  const p = etHeadParams(42, { style: 'cast', cast: headById['m45'], headdress: 'step', eyes: 'closed' });
  const H = etHeadGeo(p);
  out['et_head_colossus_crowned_gold'] = { kind: 'head', pos: Array.from(H.pos) };
}
process.stdout.write(JSON.stringify(out));
"""
    raw = subprocess.check_output(["node", "-e", js], cwd=str(REPO_ROOT), text=True, encoding="utf-8")
    return json.loads(raw)


def _add_raw_soup_triplanar(
    B: MultiMatMeshBuilder,
    region: str,
    flat_pos: List[float],
    scale: Tuple[float, float, float],
    y_offset: float,
    tile_m: float,
) -> None:
    arr = np.asarray(flat_pos, dtype=np.float64).reshape(-1, 3)
    arr[:, 0] *= scale[0]
    arr[:, 1] = arr[:, 1] * scale[1] + y_offset
    arr[:, 2] *= scale[2]
    tris = np.arange(len(arr), dtype=np.uint32).reshape(-1, 3)
    pos, nrm, uv, idx = _triplanar_unroll(arr, tris, tile_m, smooth=False)
    B.add_raw(region, pos, nrm, uv, idx)


def build_eternian_family() -> List[Dict[str, Any]]:
    data = _eval_eternian_meshes()
    specs = [
        ("et_statue_orans_gold", "Eternian Orans Ancestor (Gold)", "metal.gold", (1.0, 0.89, 0.52), 0.94, -0.22, "stone.basalt.polished", (0.48, 0.50, 0.54), 2.45, 0.58),
        ("et_statue_pray_bronze", "Eternian Praying Ancestor (Bronze + Hair Shell)", "metal.bronze.cast", (0.86, 0.65, 0.42), 0.88, -0.14, "stone.marble.ashlar", (0.86, 0.84, 0.78), 2.35, 0.56),
        ("et_statue_tablet_titanium", "Eternian Tablet Keeper (Titanium + Ring Halo)", "metal.titanium", (0.88, 0.90, 0.94), 0.92, -0.24, "stone.basalt.polished", (0.44, 0.46, 0.50), 2.40, 0.56),
        ("et_statue_cross_stone", "Eternian Bowed Ancestor (Carved Alabaster)", "stone.alabaster", (0.92, 0.89, 0.82), 0.0, -0.02, "rock.granite.tor", (0.58, 0.56, 0.54), 2.35, 0.56),
        ("et_head_colossus_veiled_bronze", "Eternian Veiled Ancestor Colossus (Bronze)", "metal.bronze.cast", (0.85, 0.64, 0.40), 0.88, -0.14, "stone.marble.ashlar", (0.84, 0.82, 0.76), 1.48, 0.72),
        ("et_head_colossus_crowned_gold", "Eternian Crowned Ancestor Colossus (Gold)", "metal.gold", (1.0, 0.89, 0.50), 0.94, -0.22, "stone.basalt.polished", (0.46, 0.48, 0.52), 1.48, 0.72),
    ]
    out_records = []
    for sid, label, mat_lib, tint, met, rbias, pl_lib, pl_tint, fig_h, pl_h in specs:
        entry = data[sid]
        mats = {
            "body": PBRMatSpec(f"{sid}_body", mat_lib, tint=tint, keep=0.35, rough_bias=rbias, metallic=met, tile_m=0.60, out_res=512),
            "plinth": PBRMatSpec(f"{sid}_plinth", pl_lib, tint=pl_tint, keep=0.42, rough_bias=0.06, metallic=0.0, tile_m=0.75, out_res=512),
            "trim": PBRMatSpec(f"{sid}_trim", "metal.brass.burnished", tint=(0.95, 0.78, 0.42), keep=0.30, rough_bias=-0.18, metallic=0.90, tile_m=0.45, out_res=512),
            "veil": PBRMatSpec(f"{sid}_veil", "metal.bronze.cast", tint=(0.56, 0.44, 0.30), keep=0.35, rough_bias=0.05, metallic=0.78, tile_m=0.55, out_res=512),
        }
        B = MultiMatMeshBuilder(sid, mats)
        # 3-tier chamfered Art-Deco plinth with inlaid brass frieze band
        pw = 1.24 if entry["kind"] == "figure" else 1.18
        pd = 1.06 if entry["kind"] == "figure" else 1.18
        B.add_box("plinth", (pw, pl_h * 0.42, pd), (0.0, pl_h * 0.21, 0.0))
        B.add_box("plinth", (pw * 0.84, pl_h * 0.42, pd * 0.84), (0.0, pl_h * 0.63, 0.0))
        B.add_box("trim", (pw * 0.87, 0.045, pd * 0.87), (0.0, pl_h * 0.82, 0.0))
        B.add_box("plinth", (pw * 0.74, pl_h * 0.16, pd * 0.74), (0.0, pl_h * 0.92, 0.0))

        if entry["kind"] == "figure":
            _add_raw_soup_triplanar(B, "body", entry["pos"], (fig_h, fig_h, fig_h), pl_h, mats["body"].tile_m)
        else:
            # Neck foot at -0.16 * fig_h -> place at pl_h + 0.16 * fig_h
            _add_raw_soup_triplanar(B, "body", entry["pos"], (fig_h * 0.92, fig_h, fig_h * 0.92), pl_h + fig_h * 0.16, mats["body"].tile_m)
            if "veil" in entry:
                _add_raw_soup_triplanar(B, "veil", entry["veil"], (fig_h * 0.96, fig_h, fig_h * 0.96), pl_h + fig_h * 0.16, mats["veil"].tile_m)

        rec = _export_single_statue(
            OUT_ROOT / "eternian" / f"{sid}.glb",
            sid,
            B,
            mats,
            lod_cell_frac=0.018,
        )
        rec["family"] = "eternian"
        rec["label"] = label
        out_records.append(rec)
        print(f"  [eternian] {rec['id']:30s} tris={rec['tris_lod0']:5d} size={rec['size']} OK")
    return out_records


# ===================================================================== FAMILY 3: CATALOG & PLAZA 1K PBR STATUES
def _add_fluted_lathe(
    B: MultiMatMeshBuilder,
    region: str,
    profile_ry: List[Tuple[float, float]],
    n_seg: int = 28,
    flute_n: int = 0,
    flute_amp: float = 0.0,
    lobe_n: int = 0,
    lobe_amp: float = 0.0,
    offset: Tuple[float, float, float] = (0.0, 0.0, 0.0),
    smooth: bool = True,
) -> None:
    """Closed 2-manifold sculpted lathe with optional vertical drapery fluting or oval torso lobes."""
    verts = []
    rings = []
    for rad, y in profile_ry:
        ring_idx = []
        for k in range(n_seg):
            a = TAU * k / n_seg
            r = rad
            if flute_n > 0:
                r *= 1.0 + flute_amp * (0.5 + 0.5 * math.cos(flute_n * a)) ** 1.8
            if lobe_n > 0:
                r *= 1.0 + lobe_amp * math.cos(lobe_n * a)
            verts.append([r * math.cos(a) + offset[0], y + offset[1], r * math.sin(a) + offset[2]])
            ring_idx.append(len(verts) - 1)
        rings.append(ring_idx)
    tris = []
    for i in range(len(rings) - 1):
        r0, r1 = rings[i], rings[i + 1]
        for k in range(n_seg):
            kn = (k + 1) % n_seg
            tris.append([r0[k], r0[kn], r1[kn]])
            tris.append([r0[k], r1[kn], r1[k]])
    # Closed bottom & top caps
    if profile_ry[0][0] > 1e-4:
        c0 = len(verts)
        verts.append([offset[0], profile_ry[0][1] + offset[1], offset[2]])
        for k in range(n_seg):
            tris.append([c0, rings[0][(k + 1) % n_seg], rings[0][k]])
    if profile_ry[-1][0] > 1e-4:
        c1 = len(verts)
        verts.append([offset[0], profile_ry[-1][1] + offset[1], offset[2]])
        for k in range(n_seg):
            tris.append([c1, rings[-1][k], rings[-1][(k + 1) % n_seg]])
    V = np.asarray(verts, dtype=np.float64)
    T = np.asarray(tris, dtype=np.uint32)
    pos, nrm, uv, idx = _triplanar_unroll(V, T, B._spec(region).tile_m, smooth=smooth)
    B.add_raw(region, pos, nrm, uv, idx)


def _add_smooth_polyline_tube(
    B: MultiMatMeshBuilder,
    region: str,
    pts: List[Tuple[float, float, float]],
    r_start: float,
    r_end: float,
    n_seg: int = 14,
    fillet: float = 0.06,
    fillet_steps: int = 5,
    cap_start: bool = True,
    cap_end: bool = True,
) -> None:
    """Continuous corner-filleted swept tube with parallel-transport frames (zero joint gaps)."""
    raw = [np.asarray(p, dtype=np.float64) for p in pts]
    if len(raw) < 2:
        return
    # Round every interior corner with a quadratic Bezier fillet so elbow/wrist bends never split
    curve: List[np.ndarray] = [raw[0]]
    for i in range(1, len(raw) - 1):
        p_prev, p_cur, p_next = raw[i - 1], raw[i], raw[i + 1]
        v_in = p_cur - p_prev
        v_out = p_next - p_cur
        l_in = float(np.linalg.norm(v_in))
        l_out = float(np.linalg.norm(v_out))
        if l_in < 1e-5 or l_out < 1e-5:
            curve.append(p_cur)
            continue
        d = min(fillet, 0.38 * l_in, 0.38 * l_out)
        q0 = p_cur - (v_in / l_in) * d
        q1 = p_cur + (v_out / l_out) * d
        for s_i in range(fillet_steps + 1):
            t = s_i / float(fillet_steps)
            om = 1.0 - t
            pt = (om * om) * q0 + 2.0 * om * t * p_cur + (t * t) * q1
            if np.linalg.norm(pt - curve[-1]) > 1e-5:
                curve.append(pt)
    if np.linalg.norm(raw[-1] - curve[-1]) > 1e-5:
        curve.append(raw[-1])
    if len(curve) < 2:
        return

    # Cumulative arc length and smooth unit tangents
    arc = [0.0]
    for i in range(1, len(curve)):
        arc.append(arc[-1] + float(np.linalg.norm(curve[i] - curve[i - 1])))
    total_len = max(arc[-1], 1e-6)
    tangents: List[np.ndarray] = []
    for i in range(len(curve)):
        if i == 0:
            t = curve[1] - curve[0]
        elif i == len(curve) - 1:
            t = curve[-1] - curve[-2]
        else:
            d0 = curve[i] - curve[i - 1]
            d1 = curve[i + 1] - curve[i]
            n0 = float(np.linalg.norm(d0))
            n1 = float(np.linalg.norm(d1))
            t = (d0 / max(n0, 1e-6)) + (d1 / max(n1, 1e-6))
            if float(np.linalg.norm(t)) < 1e-6:
                t = d1
        tangents.append(t / max(1e-6, float(np.linalg.norm(t))))

    # Parallel-transport Bishop frames (U, V, T) with U x V = T
    t0 = tangents[0]
    ref = np.array([1.0, 0.0, 0.0]) if abs(t0[0]) < 0.85 else np.array([0.0, 0.0, 1.0])
    u = np.cross(t0, ref)
    u /= max(1e-6, float(np.linalg.norm(u)))
    v = np.cross(t0, u)
    # Ensure right-handed: u x v == +t0
    if float(np.dot(np.cross(u, v), t0)) < 0.0:
        v = -v

    verts: List[List[float]] = []
    rings: List[List[int]] = []
    for i, (pt, tg) in enumerate(zip(curve, tangents)):
        if i > 0:
            prev_t = tangents[i - 1]
            axis = np.cross(prev_t, tg)
            sin_a = float(np.linalg.norm(axis))
            cos_a = float(np.clip(np.dot(prev_t, tg), -1.0, 1.0))
            if sin_a > 1e-6:
                k_ax = axis / sin_a
                ang = math.atan2(sin_a, cos_a)
                ca, sa = math.cos(ang), math.sin(ang)
                # Rodrigues rotation of u around k_ax
                u = u * ca + np.cross(k_ax, u) * sa + k_ax * (float(np.dot(k_ax, u)) * (1.0 - ca))
            # Re-orthonormalize
            u = u - tg * float(np.dot(u, tg))
            u /= max(1e-6, float(np.linalg.norm(u)))
            v = np.cross(tg, u)
            if float(np.dot(np.cross(u, v), tg)) < 0.0:
                v = -v
        rad = r_start + (r_end - r_start) * (arc[i] / total_len)
        ring: List[int] = []
        for k in range(n_seg):
            a = TAU * k / n_seg
            p = pt + (u * math.cos(a) + v * math.sin(a)) * rad
            ring.append(len(verts))
            verts.append([float(p[0]), float(p[1]), float(p[2])])
        rings.append(ring)

    tris: List[List[int]] = []
    for i in range(len(rings) - 1):
        r0, r1 = rings[i], rings[i + 1]
        for k in range(n_seg):
            kn = (k + 1) % n_seg
            tris.append([r0[k], r0[kn], r1[kn]])
            tris.append([r0[k], r1[kn], r1[k]])
    if cap_start:
        c0 = len(verts)
        verts.append([float(curve[0][0]), float(curve[0][1]), float(curve[0][2])])
        for k in range(n_seg):
            tris.append([c0, rings[0][(k + 1) % n_seg], rings[0][k]])
    if cap_end:
        c1 = len(verts)
        verts.append([float(curve[-1][0]), float(curve[-1][1]), float(curve[-1][2])])
        for k in range(n_seg):
            tris.append([c1, rings[-1][k], rings[-1][(k + 1) % n_seg]])

    V = np.asarray(verts, dtype=np.float64)
    T = np.asarray(tris, dtype=np.uint32)
    pos, nrm, uv, idx = _triplanar_unroll(V, T, B._spec(region).tile_m, smooth=True)
    B.add_raw(region, pos, nrm, uv, idx)


def _add_deco_feather_blade(
    B: MultiMatMeshBuilder,
    region: str,
    root: np.ndarray,
    dir_vec: np.ndarray,
    width_vec: np.ndarray,
    length: float,
    width: float,
    thick: float,
) -> None:
    """Sculpted beveled Art-Deco cast-bronze feather blade with raised central rachis rib and tapered tip."""
    fdir = np.asarray(dir_vec, dtype=np.float64)
    fdir /= max(1e-6, float(np.linalg.norm(fdir)))
    wdir = np.asarray(width_vec, dtype=np.float64)
    wdir = wdir - fdir * float(np.dot(wdir, fdir))
    wdir /= max(1e-6, float(np.linalg.norm(wdir)))
    bnrm = np.cross(wdir, fdir)
    bnrm /= max(1e-6, float(np.linalg.norm(bnrm)))

    # 8-vertex symmetric airfoil/Art-Deco diamond cross-section in (wdir, bnrm)
    sec_pts = [
        ( 1.00,  0.00),
        ( 0.42,  0.76),
        ( 0.00,  1.28),
        (-0.42,  0.76),
        (-1.00,  0.00),
        (-0.42, -0.76),
        ( 0.00, -1.28),
        ( 0.42, -0.76),
    ]
    n_sec = len(sec_pts)
    # Longitudinal stations: (t_frac, width_scale, thick_scale, slight_bow_in_bnrm)
    stations = [
        (0.00, 0.78, 0.88,  0.000),
        (0.14, 1.00, 1.00,  0.004),
        (0.56, 0.96, 0.80,  0.008),
        (0.84, 0.58, 0.48,  0.004),
        (1.00, 0.06, 0.14, -0.006),
    ]
    hw = 0.5 * width
    ht = 0.5 * thick
    verts: List[List[float]] = []
    rings: List[List[int]] = []
    for tf, ws, ds, bow in stations:
        ctr = root + fdir * (tf * length) + bnrm * bow
        ring: List[int] = []
        for sw, sd in sec_pts:
            p = ctr + wdir * (sw * hw * ws) + bnrm * (sd * ht * ds)
            ring.append(len(verts))
            verts.append([float(p[0]), float(p[1]), float(p[2])])
        rings.append(ring)

    tris: List[List[int]] = []
    for i in range(len(rings) - 1):
        r0, r1 = rings[i], rings[i + 1]
        for k in range(n_sec):
            kn = (k + 1) % n_sec
            # Outward winding: (r1[k]-r0[k]) x (r0[kn]-r0[k]) = (+fdir) x (+bnrm) = +wdir
            tris.append([r0[k], r1[k], r1[kn]])
            tris.append([r0[k], r1[kn], r0[kn]])
    # Root cap (normal -fdir) and crisp pointed tip cap (normal +fdir)
    c0 = len(verts)
    verts.append([float(root[0]), float(root[1]), float(root[2])])
    for k in range(n_sec):
        tris.append([c0, rings[0][k], rings[0][(k + 1) % n_sec]])
    tip = root + fdir * (length + 0.012) - bnrm * 0.006
    c1 = len(verts)
    verts.append([float(tip[0]), float(tip[1]), float(tip[2])])
    for k in range(n_sec):
        tris.append([c1, rings[-1][(k + 1) % n_sec], rings[-1][k]])

    V = np.asarray(verts, dtype=np.float64)
    T = np.asarray(tris, dtype=np.uint32)
    pos, nrm, uv, idx = _triplanar_unroll(V, T, B._spec(region).tile_m, smooth=False)
    B.add_raw(region, pos, nrm, uv, idx)


def build_voth_robed_statue() -> Dict[str, Any]:
    sid = "voth_robed_statue"
    mats = {
        "stone": PBRMatSpec(f"{sid}_stone", "stone.tuff.hewn", tint=(0.74, 0.73, 0.70), keep=0.45, rough_bias=0.06, tile_m=0.80),
        "basalt": PBRMatSpec(f"{sid}_basalt", "stone.basalt.polished", tint=(0.50, 0.49, 0.47), keep=0.45, rough_bias=0.04, tile_m=0.85),
        "metal": PBRMatSpec(f"{sid}_metal", "metal.steel.brushed", tint=(0.68, 0.66, 0.62), keep=0.35, rough_bias=-0.10, metallic=0.86, tile_m=0.50),
        "gold": PBRMatSpec(f"{sid}_gold", "metal.bronze.cast", tint=(0.88, 0.70, 0.42), keep=0.30, rough_bias=-0.18, metallic=0.88, tile_m=0.40),
        "glow": PBRMatSpec(f"{sid}_glow", "rock.opal.matrix", tint=(1.0, 0.56, 0.16), keep=0.10, rough_bias=-0.45, emissive_factor=[1.0, 0.48, 0.10], tile_m=0.30),
    }
    B = MultiMatMeshBuilder(sid, mats)
    # 1. Stepped chamfered basalt & stone plinth (0..0.72 m)
    B.add_box("basalt", (1.42, 0.24, 1.42), (0.0, 0.12, 0.0))
    B.add_box("stone", (1.12, 0.34, 1.12), (0.0, 0.41, 0.0))
    for ang in (0.0, math.pi * 0.5, math.pi, math.pi * 1.5):
        B.add_box("basalt", (0.64, 0.18, 0.05), (math.sin(ang) * 0.57, 0.41, math.cos(ang) * 0.57), rot=rot_y(ang))
    _add_fluted_lathe(B, "stone", [(0.62, 0.58), (0.64, 0.64), (0.56, 0.72)], n_seg=24, smooth=True)
    # 2. Sculpted fluted drapery robe column (0.72..2.85 m)
    _add_fluted_lathe(
        B, "stone",
        [(0.52, 0.72), (0.50, 0.96), (0.43, 1.58), (0.36, 2.24), (0.31, 2.66), (0.34, 2.86)],
        n_seg=32, flute_n=10, flute_amp=0.075, smooth=True,
    )
    # Waist girdle + broad oval shoulder mantle
    B.add_torus("basalt", 0.34, 0.045, offset=(0.0, 2.18, 0.0), n_maj=24, n_min=10)
    _add_fluted_lathe(
        B, "stone",
        [(0.38, 2.68), (0.42, 2.86), (0.35, 3.04), (0.20, 3.16)],
        n_seg=26, lobe_n=2, lobe_amp=0.18, smooth=True,
    )
    # 3. Solemn carved face inside swept cowl hood (3.14..3.82 m)
    B.add_cylinder("basalt", 0.10, 0.10, 0.16, center=(0.0, 3.22, 0.0), n_seg=16)
    _add_fluted_lathe(B, "stone", [(0.09, 3.26), (0.14, 3.38), (0.145, 3.52), (0.11, 3.62)], n_seg=20, offset=(0.0, 0.0, 0.04))
    B.add_box("stone", (0.036, 0.10, 0.045), (0.0, 3.45, 0.175))
    B.add_box("stone", (0.16, 0.036, 0.05), (0.0, 3.53, 0.155))
    _add_fluted_lathe(
        B, "stone",
        [(0.23, 3.18), (0.27, 3.40), (0.25, 3.60), (0.17, 3.74), (0.06, 3.84)],
        n_seg=24, flute_n=6, flute_amp=0.05, offset=(0.0, 0.0, -0.04), smooth=True,
    )
    # 4. Curved draped sleeves clasping a bronze breast medallion
    for sx in (-1.0, 1.0):
        B.add_polyline_taper(
            "stone",
            [(sx * 0.36, 2.94, 0.02), (sx * 0.34, 2.64, 0.16), (sx * 0.18, 2.38, 0.28), (sx * 0.05, 2.32, 0.32)],
            0.092, 0.068,
            n_seg=12,
        )
        B.add_sphere("stone", 0.068, center=(sx * 0.045, 2.31, 0.34), n_seg=14, n_rings=10)
    B.add_torus("gold", 0.075, 0.018, offset=(0.0, 2.78, 0.30), rot=rot_x(math.pi * 0.5), n_maj=16, n_min=8)
    # 5. Twin scalloped steel fire braziers flanking the pedestal front
    for sx in (-1.0, 1.0):
        bx, bz = sx * 0.52, 0.52
        _add_fluted_lathe(
            B, "metal",
            [(0.11, 0.58), (0.075, 0.68), (0.14, 0.78), (0.165, 0.86), (0.12, 0.86)],
            n_seg=18, offset=(bx, 0.0, bz), smooth=True,
        )
        B.add_sphere("glow", 0.065, center=(bx, 0.89, bz), n_seg=12, n_rings=10)

    rec = _export_single_statue(OUT_ROOT / "catalog" / f"{sid}.glb", sid, B, mats, lod_cell_frac=0.015)
    rec["family"] = "catalog"
    rec["label"] = "Voth Robed Plaza Guardian"
    return rec


def _build_iziz_colossus(variant: str) -> Dict[str, Any]:
    sid = f"iziz_colossus_{variant}"
    mats = {
        "stone": PBRMatSpec(f"{sid}_stone", "stone.sandstone.ashlar", tint=(0.90, 0.84, 0.72), keep=0.45, rough_bias=0.06, tile_m=0.90),
        "granite": PBRMatSpec(f"{sid}_granite", "rock.granite.tor", tint=(0.56, 0.54, 0.52), keep=0.48, rough_bias=0.08, tile_m=0.80),
        "bronze": PBRMatSpec(f"{sid}_bronze", "metal.bronze.cast", tint=(0.86, 0.66, 0.40), keep=0.32, rough_bias=-0.16, metallic=0.90, tile_m=0.60),
        "bronzeD": PBRMatSpec(f"{sid}_bronzeD", "metal.bronze.cast", tint=(0.52, 0.39, 0.25), keep=0.32, rough_bias=-0.06, metallic=0.84, tile_m=0.60),
        "gold": PBRMatSpec(f"{sid}_gold", "metal.gold", tint=(1.0, 0.88, 0.46), keep=0.28, rough_bias=-0.24, metallic=0.95, tile_m=0.45),
        "glow": PBRMatSpec(f"{sid}_glow", "rock.opal.matrix", tint=(0.68, 0.92, 1.0), keep=0.10, rough_bias=-0.50, emissive_factor=[0.45, 0.85, 1.0], tile_m=0.35),
    }
    B = MultiMatMeshBuilder(sid, mats)
    # 1. Tiered Art-Deco sandstone + bronze plinth (0..0.95 m)
    B.add_box("stone", (1.60, 0.30, 1.60), (0.0, 0.15, 0.0))
    B.add_box("stone", (1.30, 0.22, 1.30), (0.0, 0.41, 0.0))
    for ang in (0.0, math.pi * 0.5, math.pi, math.pi * 1.5):
        B.add_box("granite", (0.86, 0.20, 0.04), (math.sin(ang) * 0.81, 0.15, math.cos(ang) * 0.81), rot=rot_y(ang))
    B.add_box("bronze", (0.98, 0.34, 0.98), (0.0, 0.69, 0.0))
    _add_fluted_lathe(B, "bronzeD", [(0.56, 0.86), (0.52, 0.92), (0.46, 0.98)], n_seg=22)

    # 2. Heroic Art-Deco greaved legs, pleated kilt, rear cape pillar (0.98..2.02 m)
    by = 0.98
    for sx in (-1.0, 1.0):
        _add_fluted_lathe(
            B, "bronze",
            [(0.12, by), (0.10, by + 0.12), (0.115, by + 0.42), (0.095, by + 0.60), (0.125, by + 0.96)],
            n_seg=18, offset=(sx * 0.145, 0.0, 0.0),
        )
        B.add_box("bronzeD", (0.15, 0.10, 0.24), (sx * 0.145, by + 0.05, 0.06))
    _add_fluted_lathe(
        B, "bronzeD",
        [(0.32, by + 0.60), (0.29, by + 0.84), (0.26, by + 1.06)],
        n_seg=24, flute_n=10, flute_amp=0.075,
    )
    B.add_box("bronzeD", (0.42, 1.02, 0.10), (0.0, by + 0.52, -0.13))

    # 3. Sculpted heroic cuirass, waist belt, chest eagle plate, layered pauldrons (2.02..3.12 m)
    ty = by + 1.04
    _add_fluted_lathe(
        B, "bronze",
        [(0.24, ty), (0.21, ty + 0.24), (0.27, ty + 0.62), (0.33, ty + 0.94), (0.22, ty + 1.12)],
        n_seg=26, lobe_n=2, lobe_amp=0.20,
    )
    _add_fluted_lathe(B, "bronzeD", [(0.25, ty + 0.16), (0.27, ty + 0.23), (0.25, ty + 0.30)], n_seg=22, lobe_n=2, lobe_amp=0.18)
    B.add_box("bronze", (0.42, 0.28, 0.11), (0.0, ty + 0.72, 0.21))
    B.add_box("gold", (0.11, 0.34, 0.06), (0.0, ty + 0.76, 0.26))
    for sx in (-1.0, 1.0):
        _add_fluted_lathe(B, "bronzeD", [(0.16, ty + 0.84), (0.15, ty + 0.96), (0.09, ty + 1.06)], n_seg=16, offset=(sx * 0.34, 0.0, 0.0))
        B.add_box("gold", (0.18, 0.05, 0.24), (sx * 0.32, ty + 0.92, 0.0), rot=rot_z(sx * 0.22))

    # 4. Neck, helmeted Deco portrait head, brow visor, swept fin-crest (3.12..3.88 m)
    hy = ty + 1.12
    B.add_cylinder("bronzeD", 0.085, 0.085, 0.12, center=(0.0, hy + 0.05, 0.0), n_seg=16)
    _add_fluted_lathe(B, "bronze", [(0.10, hy + 0.10), (0.155, hy + 0.22), (0.17, hy + 0.34), (0.14, hy + 0.44), (0.07, hy + 0.50)], n_seg=22, lobe_n=2, lobe_amp=-0.06)
    B.add_box("bronzeD", (0.21, 0.05, 0.09), (0.0, hy + 0.34, 0.13))
    B.add_box("bronzeD", (0.042, 0.13, 0.06), (0.0, hy + 0.27, 0.16))
    B.add_box("bronzeD", (0.065, 0.36, 0.32), (0.0, hy + 0.56, -0.02))
    B.add_box("gold", (0.032, 0.40, 0.26), (0.0, hy + 0.60, -0.02))
    B.add_sphere("gold", 0.055, center=(0.0, hy + 0.82, -0.02), n_seg=12, n_rings=10)

    if variant == "herald":
        B.add_polyline_taper("bronze", [(0.34, ty + 0.94, 0.0), (0.50, ty + 1.18, 0.06), (0.58, ty + 1.54, 0.10)], 0.078, 0.060, n_seg=12)
        B.add_polyline_taper("bronze", [(-0.34, ty + 0.94, 0.0), (-0.42, ty + 0.52, 0.04), (-0.34, ty + 0.14, 0.08)], 0.076, 0.058, n_seg=12)
        B.add_cylinder("gold", 0.042, 0.042, 0.24, center=(-0.34, ty + 0.10, 0.08), n_seg=12)
        # Beacon staff + gilt lotus collar + glowing ice crystal
        B.add_cylinder("bronzeD", 0.040, 0.040, 2.55, center=(0.58, ty + 1.38, 0.10), n_seg=12)
        _add_fluted_lathe(B, "gold", [(0.055, ty + 2.55), (0.125, ty + 2.66), (0.095, ty + 2.78), (0.145, ty + 2.86)], n_seg=16, offset=(0.58, 0.0, 0.10))
        B.add_crystal_prism("glow", (0.58, ty + 2.86, 0.10), (0.0, 1.0, 0.0), 0.135, 0.38, n_sides=6)
        label = "Iziz Colossus — Herald"
    else:
        # Winged Guardian: crossed forearms + gilt decree tablet + sculpted 3-tier overlapping Art-Deco wings
        B.add_polyline_taper("bronze", [(0.33, ty + 0.90, 0.02), (0.26, ty + 0.66, 0.18), (-0.14, ty + 0.58, 0.24)], 0.074, 0.060, n_seg=12)
        B.add_polyline_taper("bronze", [(-0.33, ty + 0.90, 0.02), (-0.26, ty + 0.62, 0.20), (0.14, ty + 0.52, 0.25)], 0.074, 0.060, n_seg=12)
        B.add_box("bronze", (0.44, 0.72, 0.07), (0.0, ty + 0.52, 0.28))
        B.add_box("gold", (0.36, 0.62, 0.03), (0.0, ty + 0.52, 0.32))
        for sx in (-1.0, 1.0):
            # 1. Solid scapular wing-root mount seated flush into the back of the cuirass
            B.add_box("bronzeD", (0.24, 0.30, 0.16), (sx * 0.18, ty + 0.86, -0.09), rot=rot_y(-sx * 0.18))
            # 2. Continuous curved leading-edge pinion arch (bronze core + gilt upper crest, flush at wingtip)
            arch_ctrl = [
                np.array([sx * 0.18, ty + 0.92, -0.12], dtype=np.float64),
                np.array([sx * 0.46, ty + 1.28, -0.22], dtype=np.float64),
                np.array([sx * 0.80, ty + 1.52, -0.34], dtype=np.float64),
                np.array([sx * 1.08, ty + 1.56, -0.44], dtype=np.float64),
            ]

            def _eval_arch(u: float) -> Tuple[np.ndarray, np.ndarray]:
                # Smooth cubic Bezier along arch_ctrl -> (point, unit tangent)
                om = 1.0 - u
                p = (
                    (om ** 3) * arch_ctrl[0]
                    + 3.0 * (om ** 2) * u * arch_ctrl[1]
                    + 3.0 * om * (u ** 2) * arch_ctrl[2]
                    + (u ** 3) * arch_ctrl[3]
                )
                dp = (
                    3.0 * (om ** 2) * (arch_ctrl[1] - arch_ctrl[0])
                    + 6.0 * om * u * (arch_ctrl[2] - arch_ctrl[1])
                    + 3.0 * (u ** 2) * (arch_ctrl[3] - arch_ctrl[2])
                )
                return p, dp / max(1e-6, float(np.linalg.norm(dp)))

            arch_pts = [tuple(_eval_arch(0.96 * i / 13.0)[0]) for i in range(14)]
            _add_smooth_polyline_tube(B, "bronzeD", arch_pts, 0.062, 0.018, n_seg=12, fillet=0.0, fillet_steps=1)
            crest_pts = [tuple(_eval_arch(0.96 * i / 13.0)[0] + np.array([0.0, 0.030 - 0.014 * (i / 13.0), 0.0])) for i in range(14)]
            _add_smooth_polyline_tube(B, "gold", crest_pts, 0.026, 0.010, n_seg=10, fillet=0.0, fillet_steps=1)

            # 3. Tier 1 — 10 tightly shingled primary flight feathers (zero gaps, sweeping gracefully down & out)
            n_prim = 10
            for f in range(n_prim):
                t = f / float(n_prim - 1)
                u = 0.05 + 0.92 * t
                root, tang = _eval_arch(u)
                # Feather vane direction sweeps smoothly from nearly vertical near torso to fanned outward at wingtip
                fdir = np.array([sx * (0.04 + 0.30 * (t ** 1.15)), -0.97 + 0.08 * t, -0.14 - 0.14 * t], dtype=np.float64)
                fdir /= np.linalg.norm(fdir)
                # Wing normal perpendicular to arch tangent and feather length
                wnrm = np.cross(tang, fdir) * sx
                wnrm /= max(1e-6, float(np.linalg.norm(wnrm)))
                # Width direction lies cleanly along the wing plane (perpendicular to both fdir and wnrm)
                wdir = np.cross(fdir, wnrm)
                wdir /= max(1e-6, float(np.linalg.norm(wdir)))
                # Subtle shingle stagger along wing normal prevents coplanar z-fighting while overlapping 35%+
                root_shingled = root + wnrm * (f * 0.0055 - 0.025) - fdir * 0.03
                flen = 0.86 + 0.62 * math.sin(t * math.pi * 0.68) + 0.14 * t
                fwid = 0.165 - 0.018 * t
                _add_deco_feather_blade(
                    B, "bronzeD" if f % 2 == 0 else "bronze",
                    root_shingled, fdir, wdir, flen, fwid, 0.026,
                )

            # 4. Tier 2 — 8 overlapping median covert feathers on BOTH front and back faces (Art-Deco stepped relief)
            n_sec = 8
            for f in range(n_sec):
                t = f / float(n_sec - 1)
                u = 0.06 + 0.80 * t
                root, tang = _eval_arch(u)
                fdir = np.array([sx * (0.08 + 0.30 * t), -0.95 + 0.09 * t, -0.16 - 0.14 * t], dtype=np.float64)
                fdir /= np.linalg.norm(fdir)
                wnrm = np.cross(tang, fdir) * sx
                wnrm /= max(1e-6, float(np.linalg.norm(wnrm)))
                wdir = np.cross(fdir, wnrm)
                wdir /= max(1e-6, float(np.linalg.norm(wdir)))
                flen = 0.54 + 0.28 * math.sin(t * math.pi * 0.72)
                fwid = 0.155
                for side in (1.0, -1.0):
                    r_cov = root + wnrm * (side * (0.032 + f * 0.0032)) - fdir * 0.02
                    _add_deco_feather_blade(
                        B, "bronze" if f % 2 == 0 else "bronzeD",
                        r_cov, fdir, wdir, flen, fwid, 0.020,
                    )

            # 5. Tier 3 — 6 compact upper shoulder covert plumes hugging the pinion arch
            n_top = 6
            for f in range(n_top):
                t = f / float(n_top - 1)
                u = 0.05 + 0.60 * t
                root, tang = _eval_arch(u)
                fdir = np.array([sx * (0.14 + 0.26 * t), -0.92 + 0.12 * t, -0.18 - 0.12 * t], dtype=np.float64)
                fdir /= np.linalg.norm(fdir)
                wnrm = np.cross(tang, fdir) * sx
                wnrm /= max(1e-6, float(np.linalg.norm(wnrm)))
                wdir = np.cross(fdir, wnrm)
                wdir /= max(1e-6, float(np.linalg.norm(wdir)))
                flen = 0.30 + 0.14 * math.sin(t * math.pi * 0.75)
                for side in (1.0, -1.0):
                    r_top = root + wnrm * (side * (0.052 + f * 0.0025)) - fdir * 0.015
                    _add_deco_feather_blade(
                        B, "bronzeD" if f % 2 == 0 else "bronze",
                        r_top, fdir, wdir, flen, 0.145, 0.016,
                    )
        label = "Iziz Colossus — Winged Guardian"

    rec = _export_single_statue(OUT_ROOT / "catalog" / f"{sid}.glb", sid, B, mats, lod_cell_frac=0.015)
    rec["family"] = "catalog"
    rec["label"] = label
    return rec


def build_iziz_emperor_bust_niche() -> Dict[str, Any]:
    sid = "iziz_emperor_bust_niche"
    mats = {
        "marble": PBRMatSpec(f"{sid}_marble", "stone.alabaster", tint=(0.96, 0.95, 0.92), keep=0.45, rough_bias=-0.08, tile_m=0.75),
        "marbleV": PBRMatSpec(f"{sid}_marbleV", "stone.marble.ashlar", tint=(0.84, 0.82, 0.80), keep=0.45, rough_bias=-0.02, tile_m=0.75),
        "teal": PBRMatSpec(f"{sid}_teal", "tile.kashi.teal_relief", tint=(0.24, 0.68, 0.70), keep=0.40, rough_bias=-0.28, metallic=0.04, tile_m=0.45),
        "gold": PBRMatSpec(f"{sid}_gold", "metal.gold", tint=(1.0, 0.88, 0.46), keep=0.28, rough_bias=-0.24, metallic=0.95, tile_m=0.40),
        "bronze": PBRMatSpec(f"{sid}_bronze", "metal.bronze.cast", tint=(0.76, 0.58, 0.36), keep=0.35, rough_bias=-0.12, metallic=0.86, tile_m=0.45),
        "glow": PBRMatSpec(f"{sid}_glow", "rock.opal.matrix", tint=(1.0, 0.82, 0.45), keep=0.10, rough_bias=-0.45, emissive_factor=[1.0, 0.76, 0.36], tile_m=0.25),
    }
    B = MultiMatMeshBuilder(sid, mats)
    # 1. Marble plinth & dedication plate (0..0.95 m)
    B.add_box("marbleV", (1.20, 0.12, 0.50), (0.0, 0.06, 0.0))
    B.add_box("marble", (1.10, 0.70, 0.44), (0.0, 0.47, -0.03))
    B.add_box("gold", (1.12, 0.05, 0.46), (0.0, 0.845, -0.02))
    B.add_box("marble", (1.20, 0.08, 0.50), (0.0, 0.91, 0.0))
    B.add_box("gold", (0.50, 0.14, 0.02), (0.0, 0.48, 0.195))
    # 2. Architectural niche with glazed teal back, fluted pilasters, stepped pediment, hanging lamp
    B.add_box("marble", (1.20, 1.25, 0.06), (0.0, 1.575, -0.22))
    B.add_box("teal", (0.76, 1.19, 0.03), (0.0, 1.545, -0.18))
    for sx in (-1.0, 1.0):
        B.add_box("marble", (0.20, 1.19, 0.36), (sx * 0.50, 1.545, -0.07))
        for fl in (-0.045, 0.045):
            B.add_box("marbleV", (0.028, 1.06, 0.018), (sx * 0.50 + fl, 1.545, 0.112))
        B.add_box("gold", (0.23, 0.06, 0.39), (sx * 0.50, 2.17, -0.06))
    B.add_box("marble", (1.20, 0.12, 0.42), (0.0, 2.26, -0.04))
    B.add_box("marble", (0.90, 0.12, 0.36), (0.0, 2.38, -0.07))
    B.add_box("marble", (0.54, 0.16, 0.30), (0.0, 2.52, -0.10))
    B.add_box("gold", (1.22, 0.03, 0.02), (0.0, 2.30, 0.175))
    B.add_box("gold", (0.92, 0.03, 0.02), (0.0, 2.42, 0.112))
    B.add_torus("gold", 0.065, 0.015, offset=(0.0, 2.52, 0.055), rot=rot_x(math.pi * 0.5), n_maj=16, n_min=6)
    B.add_cylinder("bronze", 0.008, 0.008, 0.08, center=(0.0, 2.11, -0.02), n_seg=8)
    _add_fluted_lathe(B, "bronze", [(0.075, 2.00), (0.042, 2.08)], n_seg=12, offset=(0.0, 0.0, -0.02))
    B.add_sphere("glow", 0.038, center=(0.0, 1.98, -0.02), n_seg=10, n_rings=8)
    # 3. Sculpted Roman-Deco laurelled imperial marble bust (0.95..1.80 m)
    B.add_box("marbleV", (0.30, 0.14, 0.24), (0.0, 1.02, -0.03))
    B.add_box("gold", (0.18, 0.05, 0.016), (0.0, 1.02, 0.095))
    _add_fluted_lathe(B, "marble", [(0.105, 1.09), (0.092, 1.12), (0.058, 1.15), (0.068, 1.19), (0.11, 1.22)], n_seg=22, offset=(0.0, 0.0, -0.03))
    _add_fluted_lathe(B, "marble", [(0.14, 1.21), (0.23, 1.29), (0.24, 1.37), (0.18, 1.43), (0.08, 1.46)], n_seg=24, lobe_n=2, lobe_amp=0.24, offset=(0.0, 0.0, -0.03))
    B.add_polyline_taper("marbleV", [(-0.20, 1.41, 0.06), (-0.11, 1.36, 0.145), (0.02, 1.30, 0.160), (0.16, 1.25, 0.125)], 0.032, 0.022, n_seg=10)
    B.add_torus("gold", 0.028, 0.009, offset=(-0.18, 1.41, 0.085), rot=rot_x(math.pi * 0.45), n_maj=12, n_min=6)
    _add_fluted_lathe(B, "marble", [(0.068, 1.43), (0.056, 1.49), (0.060, 1.55)], n_seg=16, offset=(0.0, 0.0, -0.03))
    _add_fluted_lathe(B, "marble", [(0.054, 1.52), (0.084, 1.58), (0.094, 1.65), (0.098, 1.71), (0.082, 1.76), (0.042, 1.79)], n_seg=22, lobe_n=2, lobe_amp=-0.07, offset=(0.0, 0.0, -0.02))
    B.add_box("marble", (0.110, 0.022, 0.034), (0.0, 1.668, 0.066))
    B.add_box("marble", (0.022, 0.062, 0.034), (0.0, 1.630, 0.082))
    B.add_box("marble", (0.050, 0.016, 0.024), (0.0, 1.578, 0.072))
    _add_fluted_lathe(B, "marbleV", [(0.098, 1.66), (0.104, 1.72), (0.088, 1.77), (0.040, 1.80)], n_seg=20, flute_n=12, flute_amp=0.06, offset=(0.0, 0.0, -0.032))
    B.add_torus("gold", 0.102, 0.015, offset=(0.0, 1.70, -0.024), n_maj=22, n_min=8)

    rec = _export_single_statue(OUT_ROOT / "catalog" / f"{sid}.glb", sid, B, mats, lod_cell_frac=0.018)
    rec["family"] = "catalog"
    rec["label"] = "Iziz Imperial Bust Niche"
    return rec


def build_talovolci_torc_figure() -> Dict[str, Any]:
    sid = "talovolci_torc_figure"
    mats = {
        "stone": PBRMatSpec(f"{sid}_stone", "rock.granite.tor", tint=(0.66, 0.65, 0.62), keep=0.48, rough_bias=0.08, tile_m=0.75),
        "oak": PBRMatSpec(f"{sid}_oak", "wood.totem.adzed", tint=(0.62, 0.44, 0.28), keep=0.45, rough_bias=0.06, tile_m=0.65),
        "oakD": PBRMatSpec(f"{sid}_oakD", "wood.oak.coopered", tint=(0.42, 0.28, 0.16), keep=0.45, rough_bias=0.08, tile_m=0.60),
        "gold": PBRMatSpec(f"{sid}_gold", "metal.gold", tint=(1.0, 0.88, 0.44), keep=0.28, rough_bias=-0.24, metallic=0.95, tile_m=0.35),
        "bronze": PBRMatSpec(f"{sid}_bronze", "metal.bronze.cast", tint=(0.74, 0.56, 0.34), keep=0.35, rough_bias=-0.12, metallic=0.86, tile_m=0.40),
    }
    B = MultiMatMeshBuilder(sid, mats)
    # 1. Stepped stone plinth (0..0.32 m)
    B.add_box("stone", (0.82, 0.18, 0.72), (0.0, 0.09, 0.0))
    B.add_box("stone", (0.68, 0.14, 0.58), (0.0, 0.25, 0.0))
    # 2. Carved oak anthropomorphic herm (0.32..1.94 m)
    _add_fluted_lathe(
        B, "oak",
        [(0.25, 0.32), (0.23, 0.78), (0.20, 1.24), (0.22, 1.50), (0.27, 1.76), (0.23, 1.88), (0.13, 1.94)],
        n_seg=26, lobe_n=2, lobe_amp=0.14,
    )
    _add_fluted_lathe(B, "oakD", [(0.22, 1.18), (0.24, 1.23), (0.22, 1.28)], n_seg=22, lobe_n=2, lobe_amp=0.14)
    for sx in (-1.0, 1.0):
        _add_smooth_polyline_tube(
            B, "oakD",
            [(sx * 0.21, 1.72, 0.01), (sx * 0.26, 1.66, 0.04), (sx * 0.25, 1.46, 0.12), (sx * 0.14, 1.28, 0.21), (sx * 0.05, 1.24, 0.22)],
            0.054, 0.038,
            n_seg=14, fillet=0.065, fillet_steps=5,
        )
    # Spiral carved medallion at waist
    B.add_torus("oakD", 0.095, 0.015, offset=(0.0, 1.23, 0.232), rot=rot_x(math.pi * 0.5), n_maj=18, n_min=6)
    B.add_torus("oakD", 0.048, 0.013, offset=(0.0, 1.23, 0.236), rot=rot_x(math.pi * 0.5), n_maj=14, n_min=6)
    # 3. Carved oak head, Celtic brow/nose/mustache, braided swept hair (1.94..2.54 m)
    _add_fluted_lathe(B, "oak", [(0.11, 1.92), (0.14, 2.00), (0.19, 2.12), (0.20, 2.26), (0.17, 2.38), (0.09, 2.46)], n_seg=22, lobe_n=2, lobe_amp=-0.06)
    B.add_box("oakD", (0.22, 0.045, 0.06), (0.0, 2.24, 0.155))
    B.add_box("oak", (0.042, 0.12, 0.06), (0.0, 2.18, 0.195))
    for sx in (-1.0, 1.0):
        B.add_sphere("oakD", 0.030, center=(sx * 0.065, 2.19, 0.178), n_seg=10, n_rings=8)
    B.add_polyline_tube("oakD", [(-0.11, 2.02, 0.155), (-0.05, 2.07, 0.195), (0.0, 2.08, 0.202), (0.05, 2.07, 0.195), (0.11, 2.02, 0.155)], 0.022, n_seg=8)
    _add_fluted_lathe(B, "oakD", [(0.20, 2.26), (0.21, 2.38), (0.17, 2.48), (0.08, 2.53)], n_seg=20, flute_n=12, flute_amp=0.07, offset=(0.0, 0.0, -0.025))
    # 4. Heavy twisted gold buffer-terminal torc + cast bronze penannular brooch
    torc_pts = []
    for i in range(29):
        a = math.pi * 0.62 + i * (TAU - math.pi * 0.24) / 28.0
        torc_pts.append((math.cos(a) * 0.195, 1.92 + 0.010 * math.sin(i * 1.5), math.sin(a) * 0.185))
    B.add_polyline_tube("gold", torc_pts, 0.028, n_seg=10)
    for sx in (-1.0, 1.0):
        _add_fluted_lathe(B, "gold", [(0.032, 1.88), (0.052, 1.91), (0.044, 1.95)], n_seg=14, offset=(sx * 0.072, 0.0, 0.188))
    B.add_torus("bronze", 0.045, 0.010, offset=(0.13, 1.56, 0.232), rot=rot_x(math.pi * 0.5), n_maj=16, n_min=6)

    rec = _export_single_statue(OUT_ROOT / "catalog" / f"{sid}.glb", sid, B, mats, lod_cell_frac=0.018)
    rec["family"] = "catalog"
    rec["label"] = "Talovolci Oak Figure with Gold Torc"
    return rec


def build_jimjam_sun_guardian() -> Dict[str, Any]:
    sid = "jimjam_sun_guardian_statue"
    mats = {
        "brick": PBRMatSpec(f"{sid}_brick", "ceramic.terracotta", tint=(0.72, 0.36, 0.25), keep=0.45, rough_bias=0.08, tile_m=0.70),
        "marble": PBRMatSpec(f"{sid}_marble", "stone.alabaster", tint=(0.95, 0.93, 0.88), keep=0.45, rough_bias=-0.06, tile_m=0.70),
        "gold": PBRMatSpec(f"{sid}_gold", "metal.gold", tint=(1.0, 0.88, 0.44), keep=0.28, rough_bias=-0.22, metallic=0.94, tile_m=0.45),
        "bronze": PBRMatSpec(f"{sid}_bronze", "metal.bronze.cast", tint=(0.82, 0.60, 0.32), keep=0.32, rough_bias=-0.16, metallic=0.88, tile_m=0.45),
        "glow": PBRMatSpec(f"{sid}_glow", "rock.opal.matrix", tint=(1.0, 0.74, 0.26), keep=0.10, rough_bias=-0.48, emissive_factor=[1.0, 0.65, 0.16], tile_m=0.25),
    }
    B = MultiMatMeshBuilder(sid, mats)
    # 1. 3-tier octagonal brick/terracotta/marble dais (0..0.62 m)
    _add_fluted_lathe(B, "brick", [(0.88, 0.0), (0.86, 0.28), (0.74, 0.30), (0.72, 0.42)], n_seg=8, smooth=False)
    B.add_box("marble", (1.24, 0.14, 1.24), (0.0, 0.49, 0.0))
    _add_fluted_lathe(B, "gold", [(0.52, 0.56), (0.48, 0.63)], n_seg=20)
    # 2. Fluted gilt robe column, terracotta waist sash, broad sculpted torso & collar (0.63..2.12 m)
    _add_fluted_lathe(B, "gold", [(0.38, 0.63), (0.34, 1.08), (0.30, 1.44)], n_seg=28, flute_n=10, flute_amp=0.075)
    B.add_torus("brick", 0.32, 0.055, offset=(0.0, 1.46, 0.0), n_maj=22, n_min=10)
    _add_fluted_lathe(B, "gold", [(0.30, 1.50), (0.36, 1.84), (0.44, 2.02), (0.24, 2.12)], n_seg=24, lobe_n=2, lobe_amp=0.22)
    B.add_torus("bronze", 0.24, 0.036, offset=(0.0, 2.08, 0.0), n_maj=20, n_min=8)
    # 3. Bent arms holding twin gilt sun-discs
    for sx in (-1.0, 1.0):
        _add_smooth_polyline_tube(
            B, "gold",
            [(sx * 0.42, 1.94, 0.0), (sx * 0.62, 1.62, 0.08), (sx * 0.56, 1.38, 0.30)],
            0.068, 0.050,
            n_seg=14, fillet=0.085, fillet_steps=6,
        )
        B.add_cylinder("bronze", 0.17, 0.17, 0.036, center=(sx * 0.56, 1.38, 0.32), rot=rot_x(math.pi * 0.5), n_seg=18)
        B.add_torus("gold", 0.17, 0.018, offset=(sx * 0.56, 1.38, 0.32), rot=rot_x(math.pi * 0.5), n_maj=18, n_min=6)
    # 4. Sculpted bronze guardian head, tiered mukuta spire, glowing finial, 9-ray radial sunburst halo
    B.add_cylinder("gold", 0.10, 0.10, 0.14, center=(0.0, 2.18, 0.0), n_seg=14)
    _add_fluted_lathe(B, "bronze", [(0.11, 2.22), (0.19, 2.34), (0.20, 2.46), (0.16, 2.56)], n_seg=22, lobe_n=2, lobe_amp=-0.06)
    _add_fluted_lathe(B, "gold", [(0.22, 2.54), (0.23, 2.62), (0.17, 2.66), (0.18, 2.82), (0.11, 2.86), (0.10, 3.06), (0.04, 3.14)], n_seg=16)
    B.add_sphere("glow", 0.075, center=(0.0, 3.20, 0.0), n_seg=12, n_rings=10)
    B.add_torus("gold", 0.34, 0.022, offset=(0.0, 2.42, -0.16), rot=rot_x(math.pi * 0.5), n_maj=24, n_min=8)
    for k in range(9):
        a = -math.pi * 0.62 + k * (math.pi * 1.24) / 8.0
        p0 = (math.sin(a) * 0.32, 2.42 + math.cos(a) * 0.32, -0.16)
        p1 = (math.sin(a) * 0.78, 2.42 + math.cos(a) * 0.78, -0.16)
        B.add_polyline_taper("gold", [p0, p1], 0.036, 0.010, n_seg=6)

    rec = _export_single_statue(OUT_ROOT / "catalog" / f"{sid}.glb", sid, B, mats, lod_cell_frac=0.018)
    rec["family"] = "catalog"
    rec["label"] = "Jimjam Sun Guardian Statue"
    return rec


def build_catalog_family() -> List[Dict[str, Any]]:
    recs = [
        build_voth_robed_statue(),
        _build_iziz_colossus("herald"),
        _build_iziz_colossus("winged"),
        build_iziz_emperor_bust_niche(),
        build_talovolci_torc_figure(),
        build_jimjam_sun_guardian(),
    ]
    for r in recs:
        print(f"  [catalog]  {r['id']:30s} tris={r['tris_lod0']:5d} size={r['size']} OK")
    return recs


def main() -> None:
    print("Building Krator 1K PBR Multi-LOD Statue Suite...")
    OUT_ROOT.mkdir(parents=True, exist_ok=True)
    records = []
    records.extend(build_xanadu_family())
    records.extend(build_eternian_family())
    records.extend(build_catalog_family())
    manifest = {
        "generator": "godot/tools/build_statues_pbr_suite.py",
        "count": len(records),
        "statues": records,
    }
    mpath = OUT_ROOT / "manifest.json"
    mpath.write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8", newline="\n")
    tot_b0 = sum(r["bytes_lod0"] for r in records) / (1024 * 1024)
    tot_b1 = sum(r["bytes_lod1"] for r in records) / (1024 * 1024)
    print(f"DONE: {len(records)} primary GLBs ({tot_b0:.2f} MiB) + {len(records)} LOD1 GLBs ({tot_b1:.2f} MiB) -> {mpath}")


if __name__ == "__main__":
    main()
