#!/usr/bin/env python3
"""Godot-Native 1K PBR Ash Nomad & Andaru Hand/Edible/Carrier Props Builder
(`godot/tools/godot_native_garments/ash_andaru_props_native.py`).

Builds 8 sculpted, 1K PBR textured (`1024x1024` JPEG Q95 Albedo + Normal + `512x512` 4:4:4 ORM,
`TEXCOORD_0` + `TEXCOORD_1` (`UV2`) + Lengyel `TANGENT`, zero bare vertex-color surfaces!) props:
  1. `ash_grub_wine_goblet`        (`R`, `upright: [0,1,0]`, progressive `Sip_0..2` crimson grub-wine)
  2. `ash_smoked_runner_skewer`    (`R`, progressive `Bite_0..2` smoked six-legged runner meat & herbs)
  3. `ash_pickled_egg_bowl`        (`L`, `upright: [0,1,0]`, Nazca step-fret red-clay bowl + `Bite_0..2` runner eggs)
  4. `andaru_cagebulb_lantern`     (`L`, `hang: [0,0,1]`, bioluminescent amber/chartreuse chitin cagebulb lantern)
  5. `ash_gas_giant_censer`        (`R`, blackened-iron & brass Gas-Giant banded-orb censer on 3-node Verlet `Tassel_0 -> Tassel_0_tip`)
  6. `ash_chitin_tally_board`      (`L`, `upright: [1,0,0]`, carved beetle-scute & bone herd-counting board + `Slot_Tally_0`)
  7. `andaru_plume_barometer_staff`(`R`, `kind: "spear"`, Throne volcanic plume-reader's obsidian & electrum aneroid tube staff)
  8. `ash_beetle_goad_crook`       (`R`, `kind: "spear"`, curved chitin-hooked staghorn-beetle & millipede goad + yellow/red `Tassel_0 -> Tassel_0_tip`)

Strict File Ownership:
  - Writes ONLY `godot/tools/godot_native_garments/out/ash_andaru_props_manifest.json`
    and `godot/data/characters/pieces/props/{ash_*,andaru_*}.glb`.
  - Does NOT run `merge_native_overlay.py` or touch shared overlay JSONs.
"""
from __future__ import annotations

import io
import json
import math
import os
import struct
import sys
import time
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Sequence, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
PATTERNS_ROOT = REPO_ROOT / "core" / "materials" / "patterns"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"

for _p in (str(HERE), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
import glbio  # noqa: E402


# ===========================================================================================================
# 1. SCULPTED 3D PROP GEOMETRY PRIMITIVES & 1K PBR MULTI-NODE GLB EXPORTER
# ===========================================================================================================

def _add_swept_tube(
    mesh: gnat.NativePropMesh,
    spine_pts: Sequence[Tuple[float, float, float]],
    radii: Sequence[Tuple[float, float]],
    mat_slot: int = 0,
    n_seg: int = 16,
    cap_ends: bool = True,
    twist_rad: float = 0.0,
    flute_amp: float = 0.0,
    flute_freq: int = 6,
) -> None:
    pts_c = np.asarray(spine_pts, dtype=np.float64)
    r_arr = np.asarray(radii, dtype=np.float64)
    if cap_ends:
        t0 = pts_c[1] - pts_c[0]
        t0 /= max(float(np.linalg.norm(t0)), 1e-9)
        t1 = pts_c[-1] - pts_c[-2]
        t1 /= max(float(np.linalg.norm(t1)), 1e-9)
        pts_c = np.vstack([pts_c[0] - t0 * 0.0018, pts_c, pts_c[-1] + t1 * 0.0018])
        r_arr = np.vstack([[r_arr[0] * 0.04], r_arr, [r_arr[-1] * 0.04]])

    R_n = len(pts_c)
    C_n = n_seg + 1
    grid = np.zeros((R_n, C_n, 3), dtype=np.float32)
    uvs = np.zeros((R_n, C_n, 2), dtype=np.float32)
    uv2s = np.zeros((R_n, C_n, 2), dtype=np.float32)
    prev_n = np.array([1.0, 0.0, 0.0], dtype=np.float64)
    for i in range(R_n):
        tang = (
            (pts_c[1] - pts_c[0])
            if i == 0
            else ((pts_c[-1] - pts_c[-2]) if i == R_n - 1 else (pts_c[i + 1] - pts_c[i - 1]))
        )
        tang /= max(float(np.linalg.norm(tang)), 1e-9)
        n_vec = prev_n - tang * float(np.dot(prev_n, tang))
        if float(np.linalg.norm(n_vec)) < 1e-5:
            alt = np.array([0.0, 0.0, 1.0]) if abs(tang[2]) < 0.85 else np.array([0.0, 1.0, 0.0])
            n_vec = np.cross(tang, alt)
        n_vec /= max(float(np.linalg.norm(n_vec)), 1e-9)
        b_vec = np.cross(tang, n_vec)
        b_vec /= max(float(np.linalg.norm(b_vec)), 1e-9)
        prev_n = n_vec
        rn, rb = float(r_arr[i, 0]), float(r_arr[i, 1])
        vc = i / float(max(R_n - 1, 1))
        for j in range(C_n):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            fl = 1.0 + flute_amp * math.cos(flute_freq * ang + twist_rad * vc)
            grid[i, j] = pts_c[i] + n_vec * (math.cos(ang) * rn * fl) + b_vec * (math.sin(ang) * rb * fl)
            uvs[i, j] = (j / float(n_seg), vc)
            uv2s[i, j] = (0.0, 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


def _add_helical_cord(
    mesh: gnat.NativePropMesh,
    center_fn: Callable[[float], Tuple[float, float, float]],
    n_steps: int,
    r_cord: float,
    mat_slot: int,
    n_seg: int = 8,
) -> None:
    pts = [center_fn(i / float(max(n_steps - 1, 1))) for i in range(n_steps)]
    _add_swept_tube(
        mesh,
        pts,
        [(r_cord, r_cord)] * n_steps,
        mat_slot=mat_slot,
        n_seg=n_seg,
        flute_amp=0.14,
        flute_freq=3,
        twist_rad=18.0,
    )


def _add_lathe_y(
    mesh: gnat.NativePropMesh,
    profile_yr: Sequence[Tuple[float, float]],
    n_seg: int = 28,
    mat_slot: int = 0,
    offset: Tuple[float, float, float] = (0.0, 0.0, 0.0),
    scale_xz: Tuple[float, float] = (1.0, 1.0),
    flute_amp: float = 0.0,
    flute_freq: int = 8,
) -> None:
    R_n = len(profile_yr)
    C_n = n_seg + 1
    grid = np.zeros((R_n, C_n, 3), dtype=np.float32)
    uvs = np.zeros((R_n, C_n, 2), dtype=np.float32)
    uv2s = np.zeros((R_n, C_n, 2), dtype=np.float32)
    ox, oy, oz = offset
    sx, sz = scale_xz
    for i, (yv, rv) in enumerate(profile_yr):
        vc = i / float(max(R_n - 1, 1))
        for j in range(C_n):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            fl = 1.0 + flute_amp * math.cos(flute_freq * ang) * math.sin(vc * math.pi)
            grid[i, j] = (ox + math.cos(ang) * rv * sx * fl, oy + yv, oz + math.sin(ang) * rv * sz * fl)
            uvs[i, j] = (j / float(n_seg), vc)
            uv2s[i, j] = (0.0, 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


def _add_lathe_z(
    mesh: gnat.NativePropMesh,
    profile_zr: Sequence[Tuple[float, float]],
    n_seg: int = 28,
    mat_slot: int = 0,
    offset: Tuple[float, float, float] = (0.0, 0.0, 0.0),
    scale_xy: Tuple[float, float] = (1.0, 1.0),
    flute_amp: float = 0.0,
    flute_freq: int = 8,
) -> None:
    """High-resolution Z-axis lathe for `hang: [0,0,1]` lanterns and `Tassel_0_tip` censers."""
    R_n = len(profile_zr)
    C_n = n_seg + 1
    grid = np.zeros((R_n, C_n, 3), dtype=np.float32)
    uvs = np.zeros((R_n, C_n, 2), dtype=np.float32)
    uv2s = np.zeros((R_n, C_n, 2), dtype=np.float32)
    ox, oy, oz = offset
    sx, sy = scale_xy
    for i, (zv, rv) in enumerate(profile_zr):
        vc = i / float(max(R_n - 1, 1))
        for j in range(C_n):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            fl = 1.0 + flute_amp * math.cos(flute_freq * ang) * math.sin(vc * math.pi)
            grid[i, j] = (ox + math.cos(ang) * rv * sx * fl, oy + math.sin(ang) * rv * sy * fl, oz + zv)
            uvs[i, j] = (j / float(n_seg), vc)
            uv2s[i, j] = (0.0, 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


def _add_ribbon_banner_z(
    mesh: gnat.NativePropMesh,
    z0: float,
    z1: float,
    half_widths: Sequence[float],
    thick: float = 0.0045,
    mat_slot: int = 0,
    wave_x: float = 0.0,
) -> None:
    """Watertight 2-sided woven pennant ribbon extending along `+Z` (`[0,0,z0]..[0,0,z1]`) for Verlet `Tassel_0`."""
    Rn = len(half_widths)
    Cn = 7
    grid = np.zeros((Rn, Cn, 3), dtype=np.float32)
    uvs = np.zeros((Rn, Cn, 2), dtype=np.float32)
    uv2s = np.zeros((Rn, Cn, 2), dtype=np.float32)
    for i in range(Rn):
        t = i / float(max(Rn - 1, 1))
        zv = z0 + (z1 - z0) * t
        hw = float(half_widths[i])
        wx = wave_x * math.sin(t * math.pi * 1.5)
        ht = 0.5 * thick
        ring = [
            (wx - ht, -hw, zv),
            (wx + ht, -0.5 * hw, zv),
            (wx + ht, 0.5 * hw, zv),
            (wx - ht, hw, zv),
            (wx - ht, 0.5 * hw, zv),
            (wx - ht, -0.5 * hw, zv),
            (wx - ht, -hw, zv),
        ]
        for j in range(Cn):
            grid[i, j] = ring[j]
            uvs[i, j] = (j / 6.0, t)
            uv2s[i, j] = (2.0 * (j / 6.0) - 1.0, 2.0 * t - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


def _export_ash_andaru_prop_glb(
    prop_id: str,
    mesh: gnat.NativePropMesh,
    slot_materials: Sequence[Dict[str, Any]],
    prop_meta: Dict[str, Any],
    tassel_spec: Optional[Tuple[Tuple[float, float, float], float, float, gnat.NativePropMesh, gnat.NativePropMesh]] = None,
    stage_nodes: Optional[Sequence[Tuple[str, gnat.NativePropMesh, Tuple[float, float, float], Dict[str, Any]]]] = None,
    marker_nodes: Optional[Sequence[Tuple[str, Tuple[float, float, float], Dict[str, Any]]]] = None,
) -> Dict[str, Any]:
    """Export a `1024x1024` JPEG Q95 Albedo + Normal + `512x512` 4:4:4 ORM prop `.glb`."""
    assert prop_id.startswith(("ash_", "andaru_")), f"Forbidden prop prefix: {prop_id}"
    out_dir = GODOT_CHAR_DIR / "pieces" / "props"
    out_dir.mkdir(parents=True, exist_ok=True)
    out_path = out_dir / f"{prop_id}.glb"

    n_slots = max(1, len(slot_materials))
    H = W = 1024
    alb = np.zeros((H, W, 3), dtype=np.float32)
    ao_1k = np.ones((H, W), dtype=np.float32)
    rgh_1k = np.full((H, W), 0.50, dtype=np.float32)
    met_1k = np.zeros((H, W), dtype=np.float32)
    nrm = np.dstack([np.zeros((H, W), np.float32), np.zeros((H, W), np.float32), np.ones((H, W), np.float32)])
    em_full: Optional[np.ndarray] = None
    em_max = 0.0

    band_h = H // n_slots
    for si, sm in enumerate(slot_materials):
        y0 = si * band_h
        y1 = H if si == n_slots - 1 else (si + 1) * band_h
        sh = y1 - y0
        col_lin = np.asarray(
            gnat.srgb_hex_to_lin(sm["color"]) if isinstance(sm["color"], str) else sm["color"],
            dtype=np.float32,
        )
        met = float(sm.get("metallic", 0.0))
        rgh = float(sm.get("roughness", 0.50))
        relief = str(sm.get("relief", "watered_fluted" if met > 0.5 else "salamander_scute"))
        hgt_s, ao_s, _ = gnat._procedural_relief(relief, sh, W, 0.28, 0.36)
        nrm_s = gnat._sobel_height_to_normal(hgt_s, float(sm.get("relief_strength", 2.8)))
        alb_s = np.clip(col_lin[None, None, :] * (0.86 + 0.28 * hgt_s[..., None]), 0.0, 1.0)

        lib_id = sm.get("library")
        if lib_id:
            lp = lib.lfs_load_library_pbr(str(lib_id), size=256)
            if lp is not None and lp.get("normal_xyz") is not None:
                lnrm = gnat._tile_sample_2d(lp["normal_xyz"], sh, W, 2.0, 2.0)
                nrm_s = gnat._blend_rnm(nrm_s, lnrm, 0.58)
            if lp is not None and lp.get("roughness") is not None:
                lrgh = gnat._tile_sample_2d(lp["roughness"], sh, W, 2.0, 2.0)
                rgh_arr = np.clip(0.65 * rgh + 0.35 * lrgh, 0.08, 0.94)
            else:
                rgh_arr = np.full((sh, W), rgh, dtype=np.float32)
        else:
            rgh_arr = np.full((sh, W), rgh, dtype=np.float32)

        pat_rel = sm.get("pattern")
        if pat_rel:
            pat = lib.lfs_load_pattern_pbr(str(pat_rel), size=256)
            if pat is not None:
                rep_u = float(sm.get("pat_rep_u", 2.0))
                rep_v = float(sm.get("pat_rep_v", 1.5))
                palb = gnat._tile_sample_2d(pat["albedo_lin"], sh, W, rep_u, rep_v)
                pnrm = gnat._tile_sample_2d(pat["normal_xyz"], sh, W, rep_u, rep_v)
                mix_a = float(sm.get("pat_mix", 0.68))
                alb_s = alb_s * (1.0 - mix_a) + palb * mix_a
                nrm_s = gnat._blend_rnm(nrm_s, pnrm, 0.72)

        if sm.get("emissive") is not None:
            if em_full is None:
                em_full = np.zeros((H, W, 3), dtype=np.float32)
            ec = np.asarray(
                gnat.srgb_hex_to_lin(sm["emissive"]) if isinstance(sm["emissive"], str) else sm["emissive"],
                dtype=np.float32,
            )
            e_en = float(sm.get("emissive_energy", 2.2))
            em_val = ec[None, None, :] * e_en * (0.78 + 0.22 * hgt_s[..., None])
            em_full[y0:y1] = em_val
            em_max = max(em_max, float(em_val.max()))

        alb[y0:y1] = np.clip(alb_s, 0.0, 1.0)
        ao_1k[y0:y1] = ao_s
        rgh_1k[y0:y1] = rgh_arr
        met_1k[y0:y1] = met
        nrm[y0:y1] = np.clip(nrm_s * 0.5 + 0.5, 0.0, 1.0)

    ao_512 = 0.25 * (ao_1k[0::2, 0::2] + ao_1k[1::2, 0::2] + ao_1k[0::2, 1::2] + ao_1k[1::2, 1::2])
    rgh_512 = 0.25 * (rgh_1k[0::2, 0::2] + rgh_1k[1::2, 0::2] + rgh_1k[0::2, 1::2] + rgh_1k[1::2, 1::2])
    met_512 = 0.25 * (met_1k[0::2, 0::2] + met_1k[1::2, 0::2] + met_1k[0::2, 1::2] + met_1k[1::2, 1::2])
    orm_512 = np.dstack([
        np.clip(ao_512, 0.0, 1.0),
        np.clip(rgh_512, 0.06, 1.0),
        np.clip(met_512, 0.0, 1.0),
    ])

    bvs: List[Dict[str, Any]] = []
    accs: List[Dict[str, Any]] = []
    blobs: List[bytes] = []

    def _put_arr(arr: np.ndarray, ctype: int, vtype: str, target: int, minmax: bool = False) -> int:
        raw = np.ascontiguousarray(arr).tobytes()
        bv_i = len(bvs)
        bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw), "target": target})
        blobs.append(raw)
        a_obj: Dict[str, Any] = {"bufferView": bv_i, "componentType": ctype, "count": len(arr), "type": vtype}
        if minmax:
            a_obj["min"] = [float(x) for x in arr.min(axis=0)]
            a_obj["max"] = [float(x) for x in arr.max(axis=0)]
        ai = len(accs)
        accs.append(a_obj)
        return ai

    def _emit_mesh_obj(m_obj: gnat.NativePropMesh, m_name: str) -> Dict[str, Any]:
        P_all = np.concatenate(m_obj.P, axis=0).astype(np.float32)
        N_all = np.concatenate(m_obj.N, axis=0).astype(np.float32)
        UV_raw = np.concatenate(m_obj.UV, axis=0).astype(np.float32)
        UV2_all = np.concatenate(m_obj.UV2, axis=0).astype(np.float32)
        M_all = np.concatenate(m_obj.MAT_ID, axis=0)
        assert len(P_all) < 65535, f"{prop_id}:{m_name} exceeds u16 index limit ({len(P_all)})"
        T_all = np.concatenate(m_obj.T, axis=0).astype(np.uint16)

        UV_all = UV_raw.copy()
        for si in range(n_slots):
            mask = M_all == si
            v0 = (si * band_h + 2.0) / H
            v1 = (((si + 1) * band_h if si < n_slots - 1 else H) - 2.0) / H
            UV_all[mask, 1] = v0 + np.clip(UV_raw[mask, 1], 0.0, 1.0) * (v1 - v0)

        TAN_all = gnat.compute_lengyel_tangents(P_all, N_all, UV_all, T_all.astype(np.int32))
        return {
            "name": m_name,
            "primitives": [{
                "attributes": {
                    "POSITION": _put_arr(P_all, 5126, "VEC3", 34962, minmax=True),
                    "NORMAL": _put_arr(N_all, 5126, "VEC3", 34962),
                    "TANGENT": _put_arr(TAN_all, 5126, "VEC4", 34962),
                    "TEXCOORD_0": _put_arr(UV_all, 5126, "VEC2", 34962),
                    "TEXCOORD_1": _put_arr(UV2_all, 5126, "VEC2", 34962),
                },
                "indices": _put_arr(T_all.reshape(-1), 5123, "SCALAR", 34963),
                "material": 0,
            }],
        }

    gltf_meshes: List[Dict[str, Any]] = []
    root_children: List[int] = []
    if len(mesh.P) > 0:
        gltf_meshes.append(_emit_mesh_obj(mesh, prop_id))
        gltf_nodes: List[Dict[str, Any]] = [{"name": prop_id, "mesh": 0}]
    else:
        gltf_nodes = [{"name": prop_id}]

    if tassel_spec is not None:
        sock_xyz, l1_v, l2_v, m_t1, m_t2 = tassel_spec
        m1_i = len(gltf_meshes)
        gltf_meshes.append(_emit_mesh_obj(m_t1, "Tassel_0"))
        m2_i = len(gltf_meshes)
        gltf_meshes.append(_emit_mesh_obj(m_t2, "Tassel_0_tip"))
        n1_i = len(gltf_nodes)
        n2_i = n1_i + 1
        root_children.append(n1_i)
        gltf_nodes.append({
            "name": "Tassel_0",
            "mesh": m1_i,
            "translation": [round(float(x), 4) for x in sock_xyz],
            "children": [n2_i],
            "extras": {"l1": round(float(l1_v), 4), "l2": round(float(l2_v), 4)},
        })
        gltf_nodes.append({
            "name": "Tassel_0_tip",
            "mesh": m2_i,
            "translation": [0.0, 0.0, round(float(l1_v), 4)],
        })

    if stage_nodes is not None:
        for st_name, st_mesh, st_tr, st_ex in stage_nodes:
            m_i = len(gltf_meshes)
            gltf_meshes.append(_emit_mesh_obj(st_mesh, f"{st_name}_mesh"))
            nd_i = len(gltf_nodes)
            root_children.append(nd_i)
            nd_obj: Dict[str, Any] = {"name": st_name, "mesh": m_i, "extras": dict(st_ex)}
            if any(abs(float(c)) > 1e-6 for c in st_tr):
                nd_obj["translation"] = [round(float(c), 4) for c in st_tr]
            gltf_nodes.append(nd_obj)

    if marker_nodes is not None:
        for mk_name, mk_tr, mk_ex in marker_nodes:
            nd_i = len(gltf_nodes)
            root_children.append(nd_i)
            gltf_nodes.append({
                "name": mk_name,
                "translation": [round(float(c), 4) for c in mk_tr],
                "extras": dict(mk_ex),
            })

    if root_children:
        gltf_nodes[0]["children"] = root_children

    images: List[Dict[str, Any]] = []
    textures: List[Dict[str, Any]] = []

    def _put_img_bytes(raw: bytes, mime: str, tag: str) -> int:
        bv_i = len(bvs)
        bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw)})
        blobs.append(raw)
        im_i = len(images)
        images.append({"bufferView": bv_i, "mimeType": mime, "name": f"{prop_id}_{tag}"})
        tx_i = len(textures)
        textures.append({"sampler": 0, "source": im_i})
        return tx_i

    alb_srgb = np.power(np.clip(alb, 0.0, 1.0), 1.0 / 2.2)
    alb_buf = io.BytesIO()
    Image.fromarray(np.rint(alb_srgb * 255.0).astype(np.uint8), "RGB").save(
        alb_buf, "JPEG", quality=95, subsampling=1, optimize=True
    )
    tx_alb = _put_img_bytes(alb_buf.getvalue(), "image/jpeg", "albedo")

    orm_buf = io.BytesIO()
    Image.fromarray(np.rint(np.clip(orm_512, 0.0, 1.0) * 255.0).astype(np.uint8), "RGB").save(
        orm_buf, "JPEG", quality=95, subsampling=0, optimize=True
    )
    tx_orm = _put_img_bytes(orm_buf.getvalue(), "image/jpeg", "orm")

    nrm_buf = io.BytesIO()
    Image.fromarray(np.rint(np.clip(nrm, 0.0, 1.0) * 255.0).astype(np.uint8), "RGB").save(
        nrm_buf, "JPEG", quality=95, subsampling=1, optimize=True
    )
    tx_nrm = _put_img_bytes(nrm_buf.getvalue(), "image/jpeg", "normal")

    mat_def: Dict[str, Any] = {
        "name": prop_id,
        "doubleSided": True,
        "pbrMetallicRoughness": {
            "baseColorFactor": [1.0, 1.0, 1.0, 1.0],
            "baseColorTexture": {"index": tx_alb},
            "metallicFactor": 1.0,
            "roughnessFactor": 1.0,
            "metallicRoughnessTexture": {"index": tx_orm},
        },
        "occlusionTexture": {"index": tx_orm, "strength": 0.90},
        "normalTexture": {"index": tx_nrm, "scale": 0.92},
    }
    if em_full is not None and em_max > 1e-4:
        em_srgb = np.power(np.clip(em_full / em_max, 0.0, 1.0), 1.0 / 2.2)
        em_buf = io.BytesIO()
        Image.fromarray(np.rint(em_srgb * 255.0).astype(np.uint8), "RGB").save(em_buf, "JPEG", quality=95)
        tx_em = _put_img_bytes(em_buf.getvalue(), "image/jpeg", "emissive")
        mat_def["emissiveTexture"] = {"index": tx_em}
        mat_def["emissiveFactor"] = [round(em_max, 4)] * 3

    off = 0
    packed_parts: List[bytes] = []
    for k_i, raw in enumerate(blobs):
        pad = (-off) % 4
        packed_parts.append(b"\0" * pad)
        off += pad
        bvs[k_i]["byteOffset"] = off
        bvs[k_i]["byteLength"] = len(raw)
        packed_parts.append(raw)
        off += len(raw)
    binb = b"".join(packed_parts) + b"\0" * ((-off) % 4)

    gltf_j = {
        "asset": {"version": "2.0", "generator": "Krator Ash-Nomad & Andaru 1K Prop Compiler v2"},
        "scene": 0,
        "scenes": [{"nodes": [0]}],
        "nodes": gltf_nodes,
        "meshes": gltf_meshes,
        "materials": [mat_def],
        "samplers": [{}],
        "images": images,
        "textures": textures,
        "bufferViews": bvs,
        "accessors": accs,
        "buffers": [{"byteLength": len(binb)}],
    }
    js = json.dumps(gltf_j, separators=(",", ":")).encode("utf-8")
    js += b" " * ((-len(js)) % 4)
    out_path.write_bytes(
        struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb))
        + struct.pack("<II", len(js), 0x4E4F534A) + js
        + struct.pack("<II", len(binb), 0x004E4942) + binb
    )

    rec = dict(prop_meta)
    rec["id"] = prop_id
    rec.setdefault("name", rec.get("label", prop_id))
    rec["glb"] = f"pieces/props/{prop_id}.glb"
    rec.setdefault("grip", "fist")
    rec["godot_native"] = True
    del alb, ao_1k, rgh_1k, met_1k, nrm, em_full, orm_512
    import gc
    gc.collect()
    return rec


# ===========================================================================================================
# 2. EIGHT SCULPTED 1K PBR ASH NOMAD & ANDARU PROPS
# ===========================================================================================================

def build_all_ash_andaru_props() -> List[Dict[str, Any]]:
    props: List[Dict[str, Any]] = []

    # -------------------------------------------------------------------------------------------------------
    # 1. `ash_grub_wine_goblet`
    #    `hand: "R"`, `upright: [0, 1, 0]`, lacquered beetle-chitin & gold-rimmed goblet of crimson grub-wine
    #    with progressive `Sip_0`, `Sip_1`, `Sip_2` liquid levels!
    # -------------------------------------------------------------------------------------------------------
    p1 = gnat.NativePropMesh()
    gob_ox = 0.026
    gob_prof = [
        (-0.088, 0.003), (-0.084, 0.044), (-0.076, 0.040), (-0.064, 0.018),
        (-0.036, 0.014), (-0.008, 0.014), (0.014, 0.022), (0.034, 0.038),
        (0.062, 0.050), (0.092, 0.055), (0.114, 0.057), (0.118, 0.053),
        (0.090, 0.049), (0.058, 0.043), (0.032, 0.030), (0.022, 0.004),
    ]
    _add_lathe_y(p1, gob_prof, n_seg=36, mat_slot=0, offset=(gob_ox, 0.0, 0.0), flute_amp=0.045, flute_freq=12)
    # Gold lip rim, stem knop, & foot ring + Nazca fret collar band
    for yb, rb in ((-0.080, 0.043), (-0.022, 0.021), (0.114, 0.0585)):
        _add_lathe_y(p1, [(yb - 0.005, rb * 0.96), (yb, rb), (yb + 0.005, rb * 0.96)], n_seg=36, mat_slot=1, offset=(gob_ox, 0.0, 0.0))
    _add_lathe_y(p1, [(0.072, 0.053), (0.098, 0.0565)], n_seg=36, mat_slot=2, offset=(gob_ox, 0.0, 0.0))
    # Twin carved staghorn-mandible & bone handles on +-Z
    for sgn in (-1.0, 1.0):
        mand_pts = [
            (gob_ox, 0.032, sgn * 0.036),
            (gob_ox, 0.055, sgn * 0.066),
            (gob_ox, 0.088, sgn * 0.074),
            (gob_ox, 0.110, sgn * 0.056),
            (gob_ox, 0.122, sgn * 0.062),
        ]
        _add_swept_tube(p1, mand_pts, [(0.006, 0.008), (0.0055, 0.0075), (0.005, 0.007), (0.0045, 0.006), (0.002, 0.003)], mat_slot=3, n_seg=12)

    sip_stages = []
    for si_k, (snm, sy_l, sr_l) in enumerate([
        ("Sip_0", 0.104, 0.050),
        ("Sip_1", 0.078, 0.045),
        ("Sip_2", 0.050, 0.036),
    ]):
        sm_w = gnat.NativePropMesh()
        _add_lathe_y(
            sm_w,
            [(-0.0025, 0.002), (-0.001, 0.55 * sr_l), (0.0, sr_l), (0.0012, 0.58 * sr_l), (0.0025, 0.002)],
            n_seg=28,
            mat_slot=4,
        )
        sip_stages.append((snm, sm_w, (gob_ox, sy_l, 0.0), {"stage": si_k, "edible": "drink"}))

    props.append(_export_ash_andaru_prop_glb(
        "ash_grub_wine_goblet",
        p1,
        [
            {"color": "#5c381c", "metallic": 0.00, "roughness": 0.17, "relief": "salamander_scute", "library": "leather.chitin.carapace"},
            {"color": "#d8a43a", "metallic": 0.96, "roughness": 0.20, "relief": "watered_fluted"},
            {"color": "#c8401e", "metallic": 0.00, "roughness": 0.34, "pattern": "ashnomad/fret-band", "pat_mix": 0.78},
            {"color": "#e2d6bc", "metallic": 0.00, "roughness": 0.38, "relief": "pleated_hakama"},
            {"color": "#6e1828", "metallic": 0.04, "roughness": 0.10, "relief": ""},
        ],
        {
            "label": "Ash-Nomad Lacquered Beetle-Chitin & Gold Goblet of Crimson Grub-Wine",
            "hand": "R",
            "kind": "tool",
            "grip": "wide",
            "upright": [0, 1, 0],
            "point": [0.070, 0.119, -0.035],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "people": "ashnomad",
            "culture_label": "Ash Nomads of the Plumelands",
            "subset": "Ash-Nomad & Andaru Hand Props",
        },
        stage_nodes=sip_stages,
        marker_nodes=[("Sip_Pos", (0.070, 0.119, -0.035), {"socket": "Sip_Pos"})],
    ))

    # -------------------------------------------------------------------------------------------------------
    # 2. `ash_smoked_runner_skewer`
    #    `hand: "R"`, smoked six-legged ash-runner meat & herb skewer with progressive `Bite_0`, `Bite_1`, `Bite_2`!
    # -------------------------------------------------------------------------------------------------------
    p2 = gnat.NativePropMesh()
    # Forged black-iron twisted skewer shaft (`y = -0.105 .. +0.275`) + carved bone grip & guard ring
    _add_swept_tube(
        p2,
        [(0.0, -0.105 + 0.038 * i, 0.0) for i in range(11)],
        [(0.006, 0.006)] * 3 + [(0.0045, 0.0045)] * 6 + [(0.0035, 0.0035), (0.0012, 0.0012)],
        mat_slot=0,
        n_seg=14,
        flute_amp=0.12,
        flute_freq=4,
        twist_rad=14.0,
    )
    _add_lathe_y(p2, [(-0.095, 0.004), (-0.088, 0.015), (-0.015, 0.014), (0.038, 0.015), (0.046, 0.024), (0.052, 0.022), (0.056, 0.006)], n_seg=20, mat_slot=1)
    _add_helical_cord(p2, lambda t: (math.cos(t * 16.0) * 0.0155, -0.065 + 0.095 * t, math.sin(t * 16.0) * 0.0155), 22, 0.0032, mat_slot=4, n_seg=8)

    skewer_bites = []
    for st_i, (st_nm, yc, ang_tw) in enumerate([
        ("Bite_0", 0.218, 0.35),
        ("Bite_1", 0.148, -0.40),
        ("Bite_2", 0.082, 0.22),
    ]):
        bm = gnat.NativePropMesh()
        # Char-glazed six-legged ash-runner meat cut + crispy smoked fat cap + aromatic sage/pyre-herb leaf
        _add_lathe_y(
            bm,
            [(yc - 0.028, 0.006), (yc - 0.018, 0.030), (yc, 0.035), (yc + 0.018, 0.029), (yc + 0.028, 0.006)],
            n_seg=22,
            mat_slot=2,
            scale_xz=(0.86, 1.12),
            flute_amp=0.10,
            flute_freq=5,
        )
        # Aromatic ash-sage herb leaves & roasted red pyre-pod slice tucked under meat chunk
        _add_lathe_y(
            bm,
            [(yc - 0.032, 0.005), (yc - 0.026, 0.033), (yc - 0.021, 0.006)],
            n_seg=18,
            mat_slot=3,
            scale_xz=(1.15, 0.72),
            flute_amp=0.16,
            flute_freq=6,
        )
        _add_swept_tube(
            bm,
            [
                (0.0, yc + 0.020, 0.0),
                (math.sin(ang_tw) * 0.026, yc + 0.026, math.cos(ang_tw) * 0.026),
                (math.sin(ang_tw) * 0.040, yc + 0.030, math.cos(ang_tw) * 0.040),
            ],
            [(0.008, 0.004), (0.012, 0.003), (0.003, 0.0015)],
            mat_slot=3,
            n_seg=10,
        )
        skewer_bites.append((st_nm, bm, (0.0, 0.0, 0.0), {"stage": st_i, "edible": "food"}))

    props.append(_export_ash_andaru_prop_glb(
        "ash_smoked_runner_skewer",
        p2,
        [
            {"color": "#2a2826", "metallic": 0.89, "roughness": 0.36, "relief": "watered_fluted"},
            {"color": "#e2d6bc", "metallic": 0.00, "roughness": 0.40, "relief": "pleated_hakama"},
            {"color": "#7d3120", "metallic": 0.00, "roughness": 0.36, "relief": "salamander_scute"},
            {"color": "#5e7434", "metallic": 0.00, "roughness": 0.64, "relief": "quilted_kazaghand"},
            {"color": "#a88c5e", "metallic": 0.00, "roughness": 0.82},
        ],
        {
            "label": "Ash-Nomad Smoked Six-Legged Runner Meat & Pyre-Herb Skewer",
            "hand": "R",
            "kind": "tool",
            "grip": "fist",
            "point": [0.033, 0.218, 0.0],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "ashnomad",
            "culture_label": "Ash Nomads of the Plumelands",
            "subset": "Ash-Nomad & Andaru Hand Props",
        },
        stage_nodes=skewer_bites,
        marker_nodes=[("Bite_Pos", (0.033, 0.218, 0.0), {"socket": "Bite_Pos"})],
    ))

    # -------------------------------------------------------------------------------------------------------
    # 3. `ash_pickled_egg_bowl`
    #    `hand: "L"`, `upright: [0, 1, 0]`, Nazca step-fret red-clay bowl with leathery ash-incubated
    #    runner eggs `Bite_0..2`!
    # -------------------------------------------------------------------------------------------------------
    p3 = gnat.NativePropMesh()
    bwl_ox = 0.038
    bowl_prof = [
        (-0.044, 0.004), (-0.040, 0.046), (-0.032, 0.044), (-0.016, 0.068),
        (0.010, 0.088), (0.036, 0.098), (0.052, 0.102), (0.054, 0.095),
        (0.032, 0.090), (0.006, 0.078), (-0.018, 0.056), (-0.024, 0.004),
    ]
    _add_lathe_y(p3, bowl_prof, n_seg=36, mat_slot=0, offset=(bwl_ox, 0.0, 0.0), flute_amp=0.02, flute_freq=12)
    # Exterior Nazca & Dunmer step-fret painted band (`ashnomad/fret-band`) + black-iron lip ring + pickled brine bed
    _add_lathe_y(p3, [(0.008, 0.0895), (0.038, 0.0995)], n_seg=36, mat_slot=1, offset=(bwl_ox, 0.0, 0.0))
    _add_lathe_y(p3, [(0.048, 0.099), (0.055, 0.103), (0.056, 0.096)], n_seg=36, mat_slot=2, offset=(bwl_ox, 0.0, 0.0))
    _add_lathe_y(p3, [(0.006, 0.003), (0.012, 0.076), (0.016, 0.003)], n_seg=28, mat_slot=3, offset=(bwl_ox, 0.0, 0.0), flute_amp=0.05, flute_freq=9)

    egg_specs = [
        ("Bite_0", (bwl_ox + 0.006, 0.044, 0.004), (0.92, 0.88), 0.031),
        ("Bite_1", (bwl_ox - 0.024, 0.034, 0.028), (0.86, 0.94), 0.028),
        ("Bite_2", (bwl_ox + 0.022, 0.032, -0.028), (0.94, 0.85), 0.028),
    ]
    egg_stages = []
    for st_i, (st_nm, (ex, ey, ez), sxz, er) in enumerate(egg_specs):
        em = gnat.NativePropMesh()
        egg_prof = [
            (-1.15 * er, 0.002), (-0.85 * er, 0.68 * er), (-0.35 * er, 0.98 * er),
            (0.15 * er, 0.94 * er), (0.68 * er, 0.72 * er), (1.12 * er, 0.34 * er), (1.28 * er, 0.002),
        ]
        _add_lathe_y(em, egg_prof, n_seg=22, mat_slot=4, offset=(0.0, 0.0, 0.0), scale_xz=sxz, flute_amp=0.03, flute_freq=7)
        # Pickled crimson herb & sage garnish atop each leathery ash-incubated egg
        _add_swept_tube(
            em,
            [(-0.012, 1.16 * er, -0.004), (0.0, 1.26 * er, 0.0), (0.014, 1.15 * er, 0.005)],
            [(0.004, 0.002), (0.006, 0.0025), (0.004, 0.002)],
            mat_slot=1,
            n_seg=8,
        )
        egg_stages.append((st_nm, em, (ex, ey, ez), {"stage": st_i, "edible": "food"}))

    props.append(_export_ash_andaru_prop_glb(
        "ash_pickled_egg_bowl",
        p3,
        [
            {"color": "#9a4a30", "metallic": 0.00, "roughness": 0.68, "relief": "pleated_hakama"},
            {"color": "#d49a24", "metallic": 0.00, "roughness": 0.56, "pattern": "ashnomad/fret-band", "pat_mix": 0.82},
            {"color": "#2a2826", "metallic": 0.88, "roughness": 0.38, "relief": "watered_fluted"},
            {"color": "#4b2c1a", "metallic": 0.02, "roughness": 0.22, "relief": "quilted_kazaghand"},
            {"color": "#d8ccb0", "metallic": 0.00, "roughness": 0.42, "relief": "salamander_scute"},
        ],
        {
            "label": "Ash-Nomad Nazca Step-Fret Red-Clay Bowl of Pickled Runner Eggs",
            "hand": "L",
            "kind": "tool",
            "grip": "wide",
            "upright": [0, 1, 0],
            "point": [0.056, 0.073, 0.012],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "ashnomad",
            "culture_label": "Ash Nomads of the Plumelands",
            "subset": "Ash-Nomad & Andaru Hand Props",
        },
        stage_nodes=egg_stages,
        marker_nodes=[("Bite_Pos", (0.056, 0.073, 0.012), {"socket": "Bite_Pos"})],
    ))

    # -------------------------------------------------------------------------------------------------------
    # 4. `andaru_cagebulb_lantern`
    #    `hand: "L"`, `hang: [0, 0, 1]`, bioluminescent amber/chartreuse chitin `cagebulb` lantern with emissive core!
    # -------------------------------------------------------------------------------------------------------
    p4 = gnat.NativePropMesh()
    # Suspension ring & curved electrum/copper bail at `[0,0,0]` extending along `+Z` (`hang: [0, 0, 1]`)
    for sgn in (-1.0, 1.0):
        _add_swept_tube(
            p4,
            [(0.0, 0.0, 0.0), (sgn * 0.052, 0.0, 0.042), (sgn * 0.060, 0.0, 0.098)],
            [(0.0055, 0.0055), (0.005, 0.005), (0.005, 0.005)],
            mat_slot=1,
            n_seg=12,
        )
    # Scarab-carapace upper hood (`z = 0.078 .. 0.125`) & lower cup (`z = 0.242 .. 0.298`)
    _add_lathe_z(
        p4,
        [(0.078, 0.006), (0.086, 0.026), (0.102, 0.066), (0.118, 0.074), (0.126, 0.062)],
        n_seg=28,
        mat_slot=0,
        flute_amp=0.05,
        flute_freq=6,
    )
    _add_lathe_z(
        p4,
        [(0.240, 0.060), (0.252, 0.072), (0.276, 0.054), (0.294, 0.028), (0.300, 0.005)],
        n_seg=28,
        mat_slot=0,
        flute_amp=0.05,
        flute_freq=6,
    )
    # Fret-stamped electrum/brimstone collar bands
    _add_lathe_z(p4, [(0.116, 0.0755), (0.126, 0.066)], n_seg=28, mat_slot=1)
    _add_lathe_z(p4, [(0.242, 0.066), (0.254, 0.0735)], n_seg=28, mat_slot=1)
    # 6 bowed chitin-and-electrum protective cage ribs (`z = 0.120 .. 0.248`)
    for kr in range(6):
        ang = kr * (math.pi / 3.0)
        rib_pts = [
            (math.cos(ang) * 0.062, math.sin(ang) * 0.062, 0.120),
            (math.cos(ang) * 0.078, math.sin(ang) * 0.078, 0.184),
            (math.cos(ang) * 0.062, math.sin(ang) * 0.062, 0.248),
        ]
        _add_swept_tube(p4, rib_pts, [(0.0055, 0.0055), (0.0065, 0.0065), (0.0055, 0.0055)], mat_slot=0, n_seg=10)
    # Bioluminescent amber/chartreuse organic `cagebulb` core (`z = 0.124 .. 0.244`)
    _add_lathe_z(
        p4,
        [(0.124, 0.006), (0.142, 0.042), (0.184, 0.052), (0.226, 0.042), (0.244, 0.006)],
        n_seg=28,
        mat_slot=2,
        flute_amp=0.07,
        flute_freq=8,
    )
    _add_lathe_z(
        p4,
        [(0.145, 0.004), (0.184, 0.032), (0.222, 0.004)],
        n_seg=20,
        mat_slot=3,
    )

    props.append(_export_ash_andaru_prop_glb(
        "andaru_cagebulb_lantern",
        p4,
        [
            {"color": "#473423", "metallic": 0.00, "roughness": 0.20, "relief": "salamander_scute", "library": "leather.chitin.carapace"},
            {"color": "#cfa044", "metallic": 0.94, "roughness": 0.24, "pattern": "andaru/brimstone-plume-weave", "pat_mix": 0.28},
            {"color": "#c8f235", "metallic": 0.00, "roughness": 0.16, "emissive": "#c2f232", "emissive_energy": 2.6, "relief": "salamander_scute"},
            {"color": "#ffd238", "metallic": 0.00, "roughness": 0.14, "emissive": "#ffca28", "emissive_energy": 2.8, "relief": ""},
        ],
        {
            "label": "Andaru Scarab-Chitin & Electrum Bioluminescent Cagebulb Lantern",
            "hand": "L",
            "kind": "tool",
            "grip": "fist",
            "hang": [0, 0, 1],
            "hang_clear": [0.084, 0.055, 0.30],
            "people": "andaru",
            "culture_label": "Andaru · Throne Ash-Nomads",
            "subset": "Ash-Nomad & Andaru Hand Props",
        },
    ))

    # -------------------------------------------------------------------------------------------------------
    # 5. `ash_gas_giant_censer`
    #    `hand: "R"`, blackened-iron & brass Gas-Giant banded-orb incense censer on a dynamic 3-node Verlet
    #    `Tassel_0 -> Tassel_0_tip` chain with `extras: {"l1": 0.135, "l2": 0.185}`!
    # -------------------------------------------------------------------------------------------------------
    p5_rod = gnat.NativePropMesh()
    # Sculpted bone & blackened-iron censer handle rod (`y = -0.11 .. +0.165`) curving forward (`+Z`) to chain eye `(0.0, 0.155, 0.056)`
    _add_lathe_y(p5_rod, [(-0.115, 0.004), (-0.105, 0.020), (-0.085, 0.015), (0.045, 0.015), (0.068, 0.022), (0.080, 0.016)], n_seg=22, mat_slot=3)
    _add_helical_cord(p5_rod, lambda t: (math.cos(t * 18.0) * 0.0165, -0.065 + 0.105 * t, math.sin(t * 18.0) * 0.0165), 24, 0.0032, mat_slot=0, n_seg=8)
    _add_swept_tube(
        p5_rod,
        [(0.0, 0.075, 0.0), (0.0, 0.125, 0.014), (0.0, 0.162, 0.038), (0.0, 0.155, 0.058)],
        [(0.013, 0.013), (0.011, 0.011), (0.009, 0.009), (0.007, 0.007)],
        mat_slot=0,
        n_seg=14,
    )
    _add_lathe_z(p5_rod, [(-0.008, 0.016), (0.0, 0.020), (0.008, 0.016)], n_seg=18, mat_slot=1, offset=(0.0, 0.155, 0.056))

    # Child `Tassel_0` (`[0,0,0]..[0,0,l1]` where `l1 = 0.135`): triple blackened-iron chain & brass junction ring
    l1_cen, l2_cen = 0.135, 0.185
    p5_chain = gnat.NativePropMesh()
    for kc in range(3):
        ang = kc * (2.0 * math.pi / 3.0)
        c_pts = [
            (math.cos(ang) * 0.008, math.sin(ang) * 0.008, 0.0),
            (math.cos(ang + 0.5) * 0.016, math.sin(ang + 0.5) * 0.016, 0.5 * l1_cen),
            (math.cos(ang + 1.0) * 0.024, math.sin(ang + 1.0) * 0.024, l1_cen),
        ]
        _add_swept_tube(p5_chain, c_pts, [(0.0042, 0.0042)] * 3, mat_slot=0, n_seg=10, flute_amp=0.22, flute_freq=4, twist_rad=16.0)
    _add_lathe_z(p5_chain, [(l1_cen - 0.008, 0.026), (l1_cen, 0.030), (l1_cen + 0.006, 0.026)], n_seg=20, mat_slot=1)

    # Grandchild `Tassel_0_tip` (`[0,0,0]..[0,0,l2]` where `l2 = 0.185`): lower suspension chains + Gas-Giant banded orb censer!
    p5_orb = gnat.NativePropMesh()
    for kc in range(3):
        ang = kc * (2.0 * math.pi / 3.0) + 1.0
        _add_swept_tube(
            p5_orb,
            [(math.cos(ang) * 0.024, math.sin(ang) * 0.024, 0.0), (math.cos(ang) * 0.054, math.sin(ang) * 0.054, 0.055)],
            [(0.0040, 0.0040), (0.0042, 0.0042)],
            mat_slot=0,
            n_seg=8,
        )
    # Glowing incense ember heart (`z = 0.068 .. 0.142`) inside pierced blackened-iron Gas-Giant sphere (`z = 0.042 .. 0.168`)
    _add_lathe_z(p5_orb, [(0.068, 0.005), (0.105, 0.046), (0.142, 0.005)], n_seg=20, mat_slot=4)
    orb_prof = [
        (0.038, 0.004), (0.048, 0.028), (0.068, 0.052), (0.092, 0.063),
        (0.118, 0.063), (0.142, 0.052), (0.162, 0.028), (0.176, 0.012), (0.185, 0.003),
    ]
    _add_lathe_z(p5_orb, orb_prof, n_seg=28, mat_slot=2, flute_amp=0.045, flute_freq=8)
    # Raised brass Gas-Giant cloud-bands & tilted planetary ring halo!
    for zb, rb in ((0.078, 0.058), (0.105, 0.066), (0.132, 0.058)):
        _add_lathe_z(p5_orb, [(zb - 0.004, rb * 0.97), (zb, rb), (zb + 0.004, rb * 0.97)], n_seg=28, mat_slot=1)
    ring_pts = []
    for jr in range(29):
        ar = jr * (2.0 * math.pi / 28.0)
        rx = math.cos(ar) * 0.088
        ry = math.sin(ar) * 0.088
        rz = 0.105 + 0.024 * math.sin(ar)
        ring_pts.append((rx, ry, rz))
    _add_swept_tube(p5_orb, ring_pts, [(0.0032, 0.011)] * len(ring_pts), mat_slot=1, n_seg=10, cap_ends=False)

    props.append(_export_ash_andaru_prop_glb(
        "ash_gas_giant_censer",
        p5_rod,
        [
            {"color": "#262422", "metallic": 0.90, "roughness": 0.36, "relief": "watered_fluted"},
            {"color": "#d6a438", "metallic": 0.95, "roughness": 0.23, "relief": "watered_fluted"},
            {"color": "#332e2a", "metallic": 0.86, "roughness": 0.32, "pattern": "ashnomad/medallion-giant", "pat_mix": 0.48},
            {"color": "#e2d6bc", "metallic": 0.00, "roughness": 0.38, "relief": "pleated_hakama"},
            {"color": "#ff8e28", "metallic": 0.00, "roughness": 0.18, "emissive": "#ff6418", "emissive_energy": 2.4, "relief": ""},
        ],
        {
            "label": "Ash-Nomad Blackened-Iron & Brass Gas-Giant Banded-Orb Incense Censer",
            "hand": "R",
            "kind": "tool",
            "grip": "fist",
            "people": "ashnomad",
            "culture_label": "Ash Nomads of the Plumelands",
            "subset": "Ash-Nomad & Andaru Hand Props",
        },
        tassel_spec=((0.0, 0.155, 0.056), l1_cen, l2_cen, p5_chain, p5_orb),
    ))

    # -------------------------------------------------------------------------------------------------------
    # 6. `ash_chitin_tally_board`
    #    `hand: "L"`, carved beetle-scute & bone herd-counting board with `Slot_Tally_0`
    # -------------------------------------------------------------------------------------------------------
    p6 = gnat.NativePropMesh()
    # Glossy carved beetle-scute board (`x = +-0.014`, `y = -0.145..+0.155`, `z = -0.10..+0.10`) framed in pale bone & black iron
    p6.add_box((0.0, 0.010, 0.0), (0.012, 0.148, 0.102), mat_slot=0, bevel=0.0045)
    p6.add_box((0.004, 0.010, 0.0), (0.010, 0.132, 0.086), mat_slot=1, bevel=0.0035)
    for sy in (-0.132, 0.152):
        p6.add_box((0.0, sy, 0.0), (0.015, 0.012, 0.105), mat_slot=2, bevel=0.0035)
    for sz in (-0.096, 0.096):
        p6.add_box((0.0, 0.010, sz), (0.015, 0.148, 0.011), mat_slot=2, bevel=0.0035)
    # 4 black-iron herd-counting rods across the face (`+X`) with sliding bone & amber-chitin runner/millipede beads
    for kr, yr in enumerate((-0.075, -0.025, 0.025, 0.075)):
        _add_swept_tube(p6, [(0.016, yr, -0.084), (0.016, yr, 0.084)], [(0.0032, 0.0032)] * 2, mat_slot=3, n_seg=10)
        for kb in range(4):
            zb = -0.058 + kb * 0.036 + (0.008 if (kr + kb) % 2 == 0 else -0.006)
            _add_lathe_z(
                p6,
                [(zb - 0.008, 0.004), (zb, 0.0115), (zb + 0.008, 0.004)],
                n_seg=14,
                mat_slot=(2 if kb % 2 == 0 else 0),
                offset=(0.016, yr, 0.0),
            )

    # Detachable `Slot_Tally_0`: carved bone & gilt-chitin clan master herd-seal peg docked at upper socket
    p6_tally = gnat.NativePropMesh()
    _add_swept_tube(
        p6_tally,
        [(-0.006, 0.0, 0.0), (0.022, 0.0, 0.0), (0.036, 0.012, 0.0)],
        [(0.008, 0.016), (0.010, 0.022), (0.006, 0.014)],
        mat_slot=2,
        n_seg=16,
    )
    _add_lathe_y(
        p6_tally,
        [(-0.008, 0.004), (0.0, 0.026), (0.008, 0.004)],
        n_seg=20,
        mat_slot=4,
        offset=(0.026, 0.006, 0.0),
        scale_xz=(0.38, 1.0),
    )

    props.append(_export_ash_andaru_prop_glb(
        "ash_chitin_tally_board",
        p6,
        [
            {"color": "#4a3826", "metallic": 0.00, "roughness": 0.19, "relief": "salamander_scute", "library": "leather.chitin.carapace"},
            {"color": "#3a3530", "metallic": 0.00, "roughness": 0.42, "pattern": "ashnomad/nazca-panel", "pat_mix": 0.76},
            {"color": "#e2d6bc", "metallic": 0.00, "roughness": 0.36, "relief": "pleated_hakama"},
            {"color": "#282624", "metallic": 0.89, "roughness": 0.35, "relief": "watered_fluted"},
            {"color": "#cfa03c", "metallic": 0.94, "roughness": 0.22, "pattern": "ashnomad/medallion-sun", "pat_mix": 0.42},
        ],
        {
            "label": "Ash-Nomad Carved Beetle-Scute & Bone Herd-Counting Tally Board",
            "hand": "L",
            "kind": "tool",
            "grip": "flat",
            "upright": [1, 0, 0],
            "slots": {"Slot_Tally_0": "ash_chitin_herd_tally_peg"},
            "people": "ashnomad",
            "culture_label": "Ash Nomads of the Plumelands",
            "subset": "Ash-Nomad & Andaru Hand Props",
        },
        stage_nodes=[("Slot_Tally_0", p6_tally, (0.014, 0.118, 0.0), {"slot": "tally_0", "prop_id": "ash_chitin_herd_tally_peg"})],
    ))

    # -------------------------------------------------------------------------------------------------------
    # 7. `andaru_plume_barometer_staff`
    #    `kind: "spear"`, `hand: "R"`, Throne volcanic plume-reader's obsidian-and-electrum aneroid tube staff
    # -------------------------------------------------------------------------------------------------------
    p7 = gnat.NativePropMesh()
    # Fluted obsidian-tachylite staff (`y = -0.68 .. +0.88`) + volcanic-silver butt spike + brimstone-weave grip
    _add_lathe_y(
        p7,
        [
            (-0.68, 0.003), (-0.60, 0.018), (-0.54, 0.017), (-0.28, 0.017),
            (-0.08, 0.017), (0.0, 0.017), (0.12, 0.0168), (0.48, 0.0165),
            (0.84, 0.016), (0.88, 0.026),
        ],
        n_seg=22,
        mat_slot=0,
        flute_amp=0.05,
        flute_freq=8,
    )
    _add_lathe_y(p7, [(-0.68, 0.003), (-0.60, 0.019), (-0.55, 0.0185)], n_seg=20, mat_slot=2)
    _add_lathe_y(p7, [(-0.24, 0.0185), (-0.08, 0.0185), (0.0, 0.0185), (0.15, 0.0184), (0.46, 0.0182)], n_seg=20, mat_slot=3)
    for yr in (-0.24, 0.08, 0.46, 0.87):
        _add_lathe_y(p7, [(yr - 0.010, 0.021), (yr, 0.0235), (yr + 0.010, 0.021)], n_seg=22, mat_slot=1)
    # Electrum instrument cage (`y = 0.88 .. 1.20`): corrugated aneroid bellows drum + glowing sulfur-glass barometric tube
    _add_lathe_y(
        p7,
        [(0.89, 0.014), (0.91, 0.044), (0.925, 0.038), (0.94, 0.045), (0.955, 0.038), (0.97, 0.044), (0.985, 0.020)],
        n_seg=26,
        mat_slot=1,
    )
    _add_lathe_y(
        p7,
        [(0.985, 0.018), (1.08, 0.020), (1.175, 0.018), (1.195, 0.030), (1.22, 0.016)],
        n_seg=22,
        mat_slot=4,
    )
    for ks in range(4):
        ang = (ks + 0.5) * (0.5 * math.pi)
        _add_swept_tube(
            p7,
            [
                (math.cos(ang) * 0.026, 0.88, math.sin(ang) * 0.026),
                (math.cos(ang) * 0.052, 1.04, math.sin(ang) * 0.052),
                (math.cos(ang) * 0.028, 1.20, math.sin(ang) * 0.028),
            ],
            [(0.005, 0.005), (0.0055, 0.0055), (0.005, 0.005)],
            mat_slot=1,
            n_seg=10,
        )
    # Obsidian plume-vane finial spearhead (`y = 1.21 .. 1.31`)
    p7.add_blade(
        [(1.20, 0.0, 0.028, 0.009), (1.24, 0.008, 0.052, 0.008), (1.28, 0.004, 0.032, 0.006), (1.315, 0.0, 0.003, 0.002)],
        mat_slot=0,
    )

    props.append(_export_ash_andaru_prop_glb(
        "andaru_plume_barometer_staff",
        p7,
        [
            {"color": "#22262b", "metallic": 0.00, "roughness": 0.18, "pattern": "andaru/obsidian-tachylite-scale", "pat_mix": 0.45},
            {"color": "#d4a442", "metallic": 0.95, "roughness": 0.22, "relief": "watered_fluted"},
            {"color": "#bcc2c9", "metallic": 0.94, "roughness": 0.24, "relief": "watered_fluted"},
            {"color": "#5c422c", "metallic": 0.00, "roughness": 0.68, "pattern": "andaru/brimstone-plume-weave", "pat_mix": 0.62},
            {"color": "#ffd032", "metallic": 0.05, "roughness": 0.14, "emissive": "#ffbc24", "emissive_energy": 2.2, "relief": ""},
        ],
        {
            "label": "Andaru Plume-Reader's Obsidian & Electrum Aneroid Barometer Staff",
            "hand": "R",
            "kind": "spear",
            "grip": "fist",
            "support": [0.0, -0.22, 0.0, 0.0, 0.44, 0.0],
            "blade": [0.88, 1.315],
            "people": "andaru",
            "culture_label": "Andaru · Throne Ash-Nomads",
            "subset": "Ash-Nomad & Andaru Hand Props",
        },
    ))

    # -------------------------------------------------------------------------------------------------------
    # 8. `ash_beetle_goad_crook`
    #    `kind: "spear"`, `hand: "R"`, curved chitin-hooked staghorn-beetle & millipede drover's goad with
    #    yellow/red woven `Tassel_0 -> Tassel_0_tip` pennant!
    # -------------------------------------------------------------------------------------------------------
    p8 = gnat.NativePropMesh()
    # Ash-timber & segmented millipede-chitin ringed shaft (`y = -0.68 .. +0.92`) + black-iron butt ferrule
    _add_lathe_y(
        p8,
        [(-0.68, 0.004), (-0.61, 0.018), (-0.25, 0.0178), (0.0, 0.0176), (0.35, 0.0173), (0.90, 0.017), (0.94, 0.024)],
        n_seg=20,
        mat_slot=0,
    )
    _add_lathe_y(p8, [(-0.68, 0.004), (-0.60, 0.0195), (-0.55, 0.0185)], n_seg=18, mat_slot=2)
    # Segmented millipede carapace rings along upper shaft (`y = 0.48 .. 0.88`) + smoked hide grip
    for seg_i in range(6):
        ys = 0.50 + seg_i * 0.062
        _add_lathe_y(p8, [(ys - 0.024, 0.0185), (ys, 0.0225), (ys + 0.024, 0.019)], n_seg=20, mat_slot=1)
    _add_helical_cord(p8, lambda t: (math.cos(t * 24.0) * 0.0185, -0.22 + 0.64 * t, math.sin(t * 24.0) * 0.0185), 36, 0.0032, mat_slot=3, n_seg=8)
    # Curved glossy staghorn-beetle mandible shepherd's crook (`y = 0.92 .. 1.27`, sweeping forward `+Z` with inner tine)
    crook_pts = [
        (0.0, 0.92, 0.0),
        (0.0, 1.04, 0.018),
        (0.0, 1.16, 0.062),
        (0.0, 1.25, 0.042),
        (0.0, 1.27, -0.018),
        (0.0, 1.20, -0.072),
        (0.0, 1.12, -0.068),
    ]
    crook_rads = [
        (0.022, 0.024), (0.019, 0.022), (0.016, 0.020), (0.014, 0.017),
        (0.011, 0.014), (0.008, 0.010), (0.003, 0.004),
    ]
    _add_swept_tube(p8, crook_pts, crook_rads, mat_slot=1, n_seg=18)
    # Secondary staghorn inner bifurcation spur + carved bone goad point (`+Z`)
    _add_swept_tube(
        p8,
        [(0.0, 1.03, 0.016), (0.0, 1.09, 0.068), (0.0, 1.14, 0.102)],
        [(0.012, 0.012), (0.008, 0.009), (0.0025, 0.003)],
        mat_slot=3,
        n_seg=12,
    )
    _add_lathe_y(p8, [(0.89, 0.024), (0.915, 0.028), (0.94, 0.024)], n_seg=20, mat_slot=2)

    # Dynamic 3-node Verlet yellow/red Nazca step-fret pennant (`Tassel_0 -> Tassel_0_tip`)
    l1_gd, l2_gd = 0.145, 0.185
    p8_pen1 = gnat.NativePropMesh()
    _add_ribbon_banner_z(p8_pen1, 0.0, l1_gd, [0.012, 0.032, 0.038, 0.036, 0.034], thick=0.0045, mat_slot=4, wave_x=0.006)
    p8_pen2 = gnat.NativePropMesh()
    _add_ribbon_banner_z(p8_pen2, 0.0, l2_gd, [0.034, 0.036, 0.030, 0.020, 0.005], thick=0.0040, mat_slot=4, wave_x=-0.008)
    _add_lathe_z(p8_pen2, [(-0.008, 0.004), (0.0, 0.012), (0.008, 0.004)], n_seg=14, mat_slot=3)

    props.append(_export_ash_andaru_prop_glb(
        "ash_beetle_goad_crook",
        p8,
        [
            {"color": "#524030", "metallic": 0.00, "roughness": 0.58, "relief": "pleated_hakama"},
            {"color": "#4a3624", "metallic": 0.00, "roughness": 0.18, "relief": "salamander_scute", "library": "leather.chitin.carapace"},
            {"color": "#2a2826", "metallic": 0.89, "roughness": 0.36, "relief": "watered_fluted"},
            {"color": "#e2d6bc", "metallic": 0.00, "roughness": 0.38, "relief": "pleated_hakama"},
            {"color": "#e6b830", "metallic": 0.00, "roughness": 0.68, "pattern": "ashnomad/fret-band", "pat_mix": 0.86},
        ],
        {
            "label": "Ash-Nomad Staghorn-Beetle & Millipede Chitin Drover's Goad Crook",
            "hand": "R",
            "kind": "spear",
            "grip": "fist",
            "support": [0.0, -0.22, 0.0, 0.0, 0.44, 0.0],
            "blade": [0.90, 1.27],
            "people": "ashnomad",
            "culture_label": "Ash Nomads of the Plumelands",
            "subset": "Ash-Nomad & Andaru Hand Props",
        },
        tassel_spec=((0.0, 0.905, -0.036), l1_gd, l2_gd, p8_pen1, p8_pen2),
    ))

    return props


def verify_ash_andaru_props(props_list: Sequence[Dict[str, Any]]) -> None:
    expected_ids = [
        "ash_grub_wine_goblet",
        "ash_smoked_runner_skewer",
        "ash_pickled_egg_bowl",
        "andaru_cagebulb_lantern",
        "ash_gas_giant_censer",
        "ash_chitin_tally_board",
        "andaru_plume_barometer_staff",
        "ash_beetle_goad_crook",
    ]
    got_ids = [p["id"] for p in props_list]
    assert got_ids == expected_ids, f"Prop ID mismatch: {got_ids} != {expected_ids}"

    for pr in props_list:
        pid = pr["id"]
        gp = GODOT_CHAR_DIR / pr["glb"]
        assert gp.is_file() and gp.stat().st_size > 8192, f"Missing/undersized prop GLB: {gp}"
        j, b = glbio.read_glb(gp.read_bytes())

        # Verify 1024x1024 JPEG Q95 Albedo + Normal + 512x512 ORM (zero bare vertex-color surfaces)
        imgs = j.get("images", [])
        assert len(imgs) >= 3, f"{pid}: expected >=3 PBR textures, got {len(imgs)}"
        sizes = {}
        for im_meta in imgs:
            assert im_meta.get("mimeType") == "image/jpeg", f"{pid}: non-JPEG image {im_meta}"
            bv = j["bufferViews"][im_meta["bufferView"]]
            raw = bytes(b[bv.get("byteOffset", 0):bv.get("byteOffset", 0) + bv["byteLength"]])
            pil_im = Image.open(io.BytesIO(raw))
            sizes[im_meta["name"]] = pil_im.size
        assert sizes[f"{pid}_albedo"] == (1024, 1024), f"{pid}: albedo size {sizes[f'{pid}_albedo']}"
        assert sizes[f"{pid}_normal"] == (1024, 1024), f"{pid}: normal size {sizes[f'{pid}_normal']}"
        assert sizes[f"{pid}_orm"] == (512, 512), f"{pid}: orm size {sizes[f'{pid}_orm']}"

        tot_tris = 0
        for m_obj in j["meshes"]:
            prim = m_obj["primitives"][0]
            attrs = prim["attributes"]
            for req in ("POSITION", "NORMAL", "TANGENT", "TEXCOORD_0", "TEXCOORD_1"):
                assert req in attrs, f"{pid} missing {req}"
            assert "COLOR_0" not in attrs, f"{pid} has bare vertex colors!"
            tot_tris += j["accessors"][prim["indices"]]["count"] // 3
        assert tot_tris >= 800, f"{pid} too low poly ({tot_tris} tris)"

        nd_by_name = {nd.get("name"): nd for nd in j.get("nodes", [])}
        if pid == "ash_grub_wine_goblet":
            assert pr["hand"] == "R" and pr["upright"] == [0, 1, 0]
            for st in ("Sip_0", "Sip_1", "Sip_2", "Sip_Pos"):
                assert st in nd_by_name, f"{pid} missing {st}"
        elif pid == "ash_smoked_runner_skewer":
            assert pr["hand"] == "R"
            for st in ("Bite_0", "Bite_1", "Bite_2", "Bite_Pos"):
                assert st in nd_by_name, f"{pid} missing {st}"
        elif pid == "ash_pickled_egg_bowl":
            assert pr["hand"] == "L" and pr["upright"] == [0, 1, 0]
            for st in ("Bite_0", "Bite_1", "Bite_2", "Bite_Pos"):
                assert st in nd_by_name, f"{pid} missing {st}"
        elif pid == "andaru_cagebulb_lantern":
            assert pr["hand"] == "L" and pr.get("hang") == [0, 0, 1]
            assert "emissiveTexture" in j["materials"][0], f"{pid} missing emissiveTexture!"
        elif pid in ("ash_gas_giant_censer", "ash_beetle_goad_crook"):
            assert "Tassel_0" in nd_by_name and "Tassel_0_tip" in nd_by_name, f"{pid} missing Tassel chain"
            ex = nd_by_name["Tassel_0"].get("extras", {})
            assert ex.get("l1", 0) > 0.05 and ex.get("l2", 0) > 0.05, f"{pid} invalid Tassel extras: {ex}"
        elif pid == "ash_chitin_tally_board":
            assert pr["hand"] == "L" and "Slot_Tally_0" in nd_by_name
        elif pid == "andaru_plume_barometer_staff":
            assert pr["hand"] == "R" and pr["kind"] == "spear"


def main() -> None:
    t0 = time.perf_counter()
    print("[ash_andaru_props_native] Sculpting & compiling 8 1K PBR Ash-Nomad & Andaru hand props...")
    props_list = build_all_ash_andaru_props()
    verify_ash_andaru_props(props_list)
    elapsed = time.perf_counter() - t0
    gnat.write_culture_manifest(
        culture_id="ashnomad",
        people_entry=None,
        male_items=[],
        female_items=[],
        props_list=props_list,
        elapsed_sec=elapsed,
        manifest_stem="ash_andaru_props",
    )


if __name__ == "__main__":
    main()
