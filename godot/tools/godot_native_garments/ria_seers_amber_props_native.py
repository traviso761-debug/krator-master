#!/usr/bin/env python3
"""Godot-Native 1K PBR Hand Props & Edibles Builder for:
  - Ria Dynasties (4)
  - Visionary Order of the Needle / Seers (11 — STRICT 0% FERROUS IRON)
  - Court of the Amber Seal (3)
(`godot/tools/godot_native_garments/ria_seers_amber_props_native.py`)

Strict Isolation:
  - Writes ONLY `godot/tools/godot_native_garments/out/ria_seers_amber_props_manifest.json`
    and `godot/data/characters/pieces/props/<id>.glb` for the 18 owned props.
  - Does NOT touch `godot_native_peoples.json`, `kit_godot_native.json`,
    `base_godot_native.gshapes.bin`, or `godot_native_props.json`.
"""
from __future__ import annotations

import gc
import io
import json
import math
import os
import struct
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
TOOLS_DIR = GODOT_DIR / "tools"
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"
OUT_PROPS_DIR = GODOT_CHAR_DIR / "pieces" / "props"
MANIFEST_OUT = HERE / "out" / "ria_seers_amber_props_manifest.json"

for _p in (str(HERE), str(TOOLS_DIR), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import arms_wardrobe_lib as lib  # noqa: E402
import ash_andaru_props_native as aap  # noqa: E402
import compiler as gnat  # noqa: E402
from _trailside_pbr import assert_glb_100pct_pbr  # noqa: E402

_add_lathe_y = aap._add_lathe_y
_add_swept_tube = aap._add_swept_tube
_add_helical_cord = aap._add_helical_cord

EXPECTED_18_PROPS: List[str] = [
    # Ria Dynasties (4)
    "ria_ceremonial_eben_blade",
    "ria_wicker_gold_round_shield",
    "ria_polychrome_tiger_shield",
    "ria_triple_barrel_arquebus",
    # Visionary Order of the Needle / Seers (11 — 0% ferrous iron)
    "seer_floating_lodestone_staff",
    "seer_bismuth_diamagnetic_plumb",
    "seer_future_flux_hand_receiver",
    "seer_extraplanar_phase_ward_rod",
    "seer_nonferrous_flux_anneal_tongs",
    "seer_alloy_resonance_chisel",
    "seer_context_window_punch_reel",
    "seer_silk_flux_declination_scroll",
    "seer_sealed_vothic_dispatch_tube",
    "Sip_SeerGinsengClarityFlask",
    "Bite_SeerFastingDateSeedCake",
    # Court of the Amber Seal (3)
    "as_amber_nephrite_bond_tally",
    "as_paktong_escrow_strongbox",
    "as_seal_bank_wax_matrix",
]


def _export_prop_glb(
    prop_id: str,
    mesh: gnat.NativePropMesh,
    slot_materials: List[Dict[str, Any]],
    prop_meta: Dict[str, Any],
    stage_nodes: Optional[List[Tuple[str, gnat.NativePropMesh, Tuple[float, float, float], Dict[str, Any]]]] = None,
    marker_nodes: Optional[List[Tuple[str, Tuple[float, float, float], Dict[str, Any]]]] = None,
) -> Dict[str, Any]:
    assert prop_id in EXPECTED_18_PROPS, f"Unexpected prop_id: {prop_id}"
    OUT_PROPS_DIR.mkdir(parents=True, exist_ok=True)
    out_path = OUT_PROPS_DIR / f"{prop_id}.glb"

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
        rgh_arr = np.full((sh, W), rgh, dtype=np.float32)

        if sm.get("emissive") is not None:
            if em_full is None:
                em_full = np.zeros((H, W, 3), dtype=np.float32)
            ec = np.asarray(
                gnat.srgb_hex_to_lin(sm["emissive"]) if isinstance(sm["emissive"], str) else sm["emissive"],
                dtype=np.float32,
            )
            e_en = float(sm.get("emissive_energy", 2.0))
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
    orm_512 = np.dstack([np.clip(ao_512, 0.0, 1.0), np.clip(rgh_512, 0.06, 1.0), np.clip(met_512, 0.0, 1.0)])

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
    Image.fromarray(np.rint(alb_srgb * 255.0).astype(np.uint8), "RGB").save(alb_buf, "JPEG", quality=95, subsampling=1, optimize=True)
    tx_alb = _put_img_bytes(alb_buf.getvalue(), "image/jpeg", "albedo")

    orm_buf = io.BytesIO()
    Image.fromarray(np.rint(np.clip(orm_512, 0.0, 1.0) * 255.0).astype(np.uint8), "RGB").save(orm_buf, "JPEG", quality=95, subsampling=0, optimize=True)
    tx_orm = _put_img_bytes(orm_buf.getvalue(), "image/jpeg", "orm")

    nrm_buf = io.BytesIO()
    Image.fromarray(np.rint(np.clip(nrm, 0.0, 1.0) * 255.0).astype(np.uint8), "RGB").save(nrm_buf, "JPEG", quality=95, subsampling=1, optimize=True)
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
        "asset": {"version": "2.0", "generator": "Krator Ria/Seers/AmberSeal 1K Prop Compiler v2"},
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
    gc.collect()
    return rec


def _add_ring_xz(
    mesh: gnat.NativePropMesh,
    center: Tuple[float, float, float],
    major_r: float,
    minor_r: float,
    mat_slot: int = 0,
    n_u: int = 28,
    n_v: int = 10,
    tilt_x: float = 0.0,
    tilt_z: float = 0.0,
) -> None:
    cx, cy, cz = center
    ca_x, sa_x = math.cos(tilt_x), math.sin(tilt_x)
    ca_z, sa_z = math.cos(tilt_z), math.sin(tilt_z)
    pts: List[Tuple[float, float, float]] = []
    rads: List[Tuple[float, float]] = []
    for i in range(n_u + 1):
        ang = (2.0 * math.pi * i) / n_u
        lx = major_r * math.cos(ang)
        ly = 0.0
        lz = major_r * math.sin(ang)
        # Rotate around X then Z
        y1 = ly * ca_x - lz * sa_x
        z1 = ly * sa_x + lz * ca_x
        x2 = lx * ca_z - y1 * sa_z
        y2 = lx * sa_z + y1 * ca_z
        pts.append((cx + x2, cy + y2, cz + z1))
        rads.append((minor_r, minor_r))
    _add_swept_tube(mesh, pts, rads, mat_slot=mat_slot, n_seg=n_v, cap_ends=False)


def _add_domed_round_shield(
    mesh: gnat.NativePropMesh,
    radius: float,
    depth: float,
    thickness: float,
    mat_front: int = 0,
    mat_rim: int = 1,
    mat_boss: int = 2,
    mat_back: int = 3,
    n_seg: int = 32,
) -> None:
    """Shield lying in XY plane, front facing +Z, palm grip at origin."""
    # Front & back domed shell via _append_grid
    rings = 7
    for side in (0, 1):
        mat = mat_front if side == 0 else mat_back
        z_off = 0.022 if side == 0 else (0.022 - thickness)
        pts_g = np.zeros((rings + 1, n_seg + 1, 3), dtype=np.float32)
        uvs_g = np.zeros((rings + 1, n_seg + 1, 2), dtype=np.float32)
        uv2s_g = np.zeros((rings + 1, n_seg + 1, 2), dtype=np.float32)
        for ri in range(rings + 1):
            t = ri / rings
            rr = max(0.004, t * radius)
            zz = z_off + depth * (1.0 - t * t)
            for si in range(n_seg + 1):
                ang = (2.0 * math.pi * si) / n_seg
                pts_g[ri, si] = (rr * math.cos(ang), rr * math.sin(ang), zz)
                uvs_g[ri, si] = (0.5 + 0.48 * t * math.cos(ang), 0.5 + 0.48 * t * math.sin(ang))
                uv2s_g[ri, si] = (0.0, 2.0 * t - 1.0)
        mesh._append_grid(pts_g, uvs_g, mat, flip=(side == 1), uv2s=uv2s_g)

    # Rim torus in XY plane
    rim_pts = [(radius * math.cos(2.0 * math.pi * i / n_seg), radius * math.sin(2.0 * math.pi * i / n_seg), 0.022 - thickness * 0.5) for i in range(n_seg + 1)]
    _add_swept_tube(mesh, rim_pts, [(thickness * 0.65, thickness * 0.72)] * len(rim_pts), mat_slot=mat_rim, n_seg=10, cap_ends=False)

    # Central domed boss protruding along +Z
    boss_pts = [
        (0.0, 0.0, 0.022 + depth - 0.008),
        (0.0, 0.0, 0.022 + depth + 0.014),
        (0.0, 0.0, 0.022 + depth + 0.036),
        (0.0, 0.0, 0.022 + depth + 0.052),
        (0.0, 0.0, 0.022 + depth + 0.062),
    ]
    boss_r = [(0.088, 0.088), (0.078, 0.078), (0.058, 0.058), (0.028, 0.028), (0.005, 0.005)]
    _add_swept_tube(mesh, boss_pts, boss_r, mat_slot=mat_boss, n_seg=22, cap_ends=True)

    # Rear leather/wood grip handle centered on palm (0,0,0)
    mesh.add_box((0.0, 0.0, -0.006), (0.014, 0.072, 0.012), mat_slot=mat_back)
    mesh.add_box((0.0, 0.066, 0.008), (0.016, 0.012, 0.018), mat_slot=mat_rim)
    mesh.add_box((0.0, -0.066, 0.008), (0.016, 0.012, 0.018), mat_slot=mat_rim)


def build_all_18_props() -> List[Dict[str, Any]]:
    props: List[Dict[str, Any]] = []

    # =========================================================================
    # A. RIA DYNASTIES (4)
    # =========================================================================

    # 1. ria_ceremonial_eben_blade — Broad hooked Benin-style ceremonial sword
    #    with chased geometric relief & brass-wrapped hilt
    m = gnat.NativePropMesh()
    # Brass-wrapped hilt & twin flared ring pommel (y = -0.14 .. +0.10)
    _add_lathe_y(m, [
        (-0.145, 0.005), (-0.135, 0.028), (-0.118, 0.022), (-0.105, 0.015),
        (-0.070, 0.016), (0.0, 0.017), (0.068, 0.018), (0.088, 0.026), (0.102, 0.016),
    ], n_seg=24, mat_slot=1)
    _add_helical_cord(m, lambda t: (math.cos(t * 28.0) * 0.0175, -0.095 + 0.165 * t, math.sin(t * 28.0) * 0.0175), 34, 0.0032, mat_slot=2, n_seg=8)
    # Ring pommel loop
    _add_ring_xz(m, (0.0, -0.165, 0.0), 0.024, 0.0055, mat_slot=1, n_u=20, n_v=8, tilt_x=math.pi * 0.5)
    # Ceremonial broad leaf-hooked Eben blade (y = 0.10 .. 0.88) with openwork ribs
    blade_spine = [
        (0.000, 0.100, 0.0),
        (0.004, 0.220, 0.0),
        (0.012, 0.360, 0.0),
        (0.020, 0.520, 0.0),
        (0.014, 0.680, 0.0),
        (-0.018, 0.800, 0.0),
        (-0.068, 0.865, 0.0),
    ]
    blade_r = [
        (0.022, 0.0065),
        (0.048, 0.0060),
        (0.082, 0.0055),
        (0.098, 0.0050),
        (0.076, 0.0045),
        (0.042, 0.0038),
        (0.012, 0.0025),
    ]
    _add_swept_tube(m, blade_spine, blade_r, mat_slot=0, n_seg=18, cap_ends=True)
    # Raised chased central spine & geometric relief bosses along blade face
    _add_swept_tube(m, blade_spine[:-1], [(0.010, 0.0085)] * (len(blade_spine) - 1), mat_slot=1, n_seg=12, cap_ends=True)
    for yb, xb, rb in ((0.30, 0.010, 0.016), (0.44, 0.018, 0.020), (0.58, 0.0130, 0.0130)):
        m.add_box((xb, yb, 0.0), (rb, rb * 0.72, 0.0078), mat_slot=1)
    props.append(_export_prop_glb(
        "ria_ceremonial_eben_blade",
        m,
        [
            {"color": "#c99638", "metallic": 0.90, "roughness": 0.26, "relief": "watered_fluted"},
            {"color": "#e2b84a", "metallic": 0.95, "roughness": 0.18, "relief": "watered_fluted"},
            {"color": "#7c1c16", "metallic": 0.00, "roughness": 0.52, "relief": "pleated_hakama"},
        ],
        {
            "label": "Ria Ceremonial Eben Chased Brass-Hilted Broad Blade",
            "hand": "R",
            "kind": "sword",
            "grip": "fist",
            "blade": [0.10, 0.87],
            "people": "lower_ria",
            "culture_label": "Ria Dynasties",
            "subset": "Ria Dynasties Arms",
        },
    ))

    # 2. ria_wicker_gold_round_shield — Woven bamboo & gilded-lacquer round shield with domed boss
    m = gnat.NativePropMesh()
    _add_domed_round_shield(m, radius=0.31, depth=0.055, thickness=0.014, mat_front=0, mat_rim=1, mat_boss=2, mat_back=3, n_seg=32)
    # Concentric gilded rattan filigree rings on front
    for rr, zz in ((0.145, 0.068), (0.235, 0.048)):
        ring_pts = [(rr * math.cos(2.0 * math.pi * i / 28), rr * math.sin(2.0 * math.pi * i / 28), zz) for i in range(29)]
        _add_swept_tube(m, ring_pts, [(0.005, 0.005)] * len(ring_pts), mat_slot=2, n_seg=8, cap_ends=False)
    props.append(_export_prop_glb(
        "ria_wicker_gold_round_shield",
        m,
        [
            {"color": "#c49440", "metallic": 0.18, "roughness": 0.42, "relief": "pleated_hakama"},
            {"color": "#8e2018", "metallic": 0.04, "roughness": 0.22, "relief": "salamander_scute"},
            {"color": "#e2b642", "metallic": 0.94, "roughness": 0.20, "relief": "watered_fluted"},
            {"color": "#5c3b20", "metallic": 0.00, "roughness": 0.62, "relief": "pleated_hakama"},
        ],
        {
            "label": "Ria Woven Bamboo & Gilded-Lacquer Round Shield",
            "hand": "L",
            "kind": "shield",
            "grip": "fist",
            "shield_rot": [0.0, 0.0, 0.0],
            "people": "upper_ria",
            "culture_label": "Ria Dynasties",
            "subset": "Ria Dynasties Arms",
        },
    ))

    # 3. ria_polychrome_tiger_shield — Rectangular red-and-black lacquered slatted war-shield
    #    with vermilion serpent/tiger motif
    m = gnat.NativePropMesh()
    # Curved slatted body (5 vertical lacquered slats forming a slightly arched rectangle)
    for si in range(-2, 3):
        sx = si * 0.088
        sz = 0.032 - (si * si) * 0.0055
        m.add_box((sx, 0.0, sz), (0.042, 0.34, 0.0085), mat_slot=0 if (si % 2 == 0) else 1)
    # Horizontal gilded bamboo binding battens top/mid/bottom
    for yb in (-0.28, 0.0, 0.28):
        m.add_box((0.0, yb, 0.038), (0.228, 0.018, 0.009), mat_slot=2)
    # Polychrome vermilion-and-gold tiger/serpent crest relief on front face
    m.add_box((0.0, 0.08, 0.042), (0.115, 0.095, 0.006), mat_slot=0)
    m.add_box((0.0, -0.10, 0.042), (0.092, 0.075, 0.006), mat_slot=2)
    # Paired gold-rimmed eyes & chevron fangs
    for sx in (-0.048, 0.048):
        m.add_box((sx, 0.115, 0.048), (0.022, 0.014, 0.005), mat_slot=2)
    # Rear wood grip & forearm loop
    m.add_box((0.0, 0.0, -0.004), (0.015, 0.078, 0.012), mat_slot=3)
    m.add_box((0.0, 0.072, 0.012), (0.018, 0.012, 0.018), mat_slot=2)
    m.add_box((0.0, -0.072, 0.012), (0.018, 0.012, 0.018), mat_slot=2)
    props.append(_export_prop_glb(
        "ria_polychrome_tiger_shield",
        m,
        [
            {"color": "#b4241a", "metallic": 0.02, "roughness": 0.20, "relief": "salamander_scute"},
            {"color": "#1a181c", "metallic": 0.05, "roughness": 0.18, "relief": "salamander_scute"},
            {"color": "#dca838", "metallic": 0.88, "roughness": 0.24, "relief": "watered_fluted"},
            {"color": "#4c321c", "metallic": 0.00, "roughness": 0.60, "relief": "pleated_hakama"},
        ],
        {
            "label": "Ria Polychrome Red-and-Black Lacquered Slatted Tiger War-Shield",
            "hand": "R" if False else "L",
            "kind": "shield",
            "grip": "fist",
            "shield_rot": [0.0, 0.0, 0.0],
            "people": "upper_ria",
            "culture_label": "Ria Dynasties",
            "subset": "Ria Dynasties Arms",
        },
    ))

    # 4. ria_triple_barrel_arquebus — Jade-lacquered & brass-bound three-barrel matchlock arquebus
    m = gnat.NativePropMesh()
    # Curved jade-lacquered stock (y = -0.34 .. +0.34, oriented +Y barrel up for hand-prop rig)
    stock_pts = [
        (0.0, -0.34, -0.048),
        (0.0, -0.20, -0.032),
        (0.0, -0.06, -0.012),
        (0.0, 0.08, -0.006),
        (0.0, 0.36, -0.006),
        (0.0, 0.62, -0.006),
    ]
    stock_r = [
        (0.022, 0.044),
        (0.020, 0.032),
        (0.016, 0.022),
        (0.018, 0.024),
        (0.017, 0.020),
        (0.015, 0.016),
    ]
    _add_swept_tube(m, stock_pts, stock_r, mat_slot=0, n_seg=14, cap_ends=True)
    # Three triangular-clustered bronze/steel barrels (y = 0.04 .. 0.96)
    barrel_offsets = [(0.0, 0.016), (-0.013, 0.002), (0.013, 0.002)]
    for bx, bz in barrel_offsets:
        _add_lathe_y(m, [
            (0.04, 0.004), (0.05, 0.0115), (0.50, 0.0105), (0.94, 0.010), (0.96, 0.013), (0.97, 0.007),
        ], n_seg=14, mat_slot=2, offset=(bx, 0.0, bz))
    # Brass binding collars & flared muzzle band
    for yc in (0.14, 0.34, 0.56, 0.78, 0.92):
        _add_lathe_y(m, [(yc - 0.012, 0.026), (yc, 0.028), (yc + 0.012, 0.026)], n_seg=20, mat_slot=1, offset=(0.0, 0.0, 0.006))
    # Brass matchlock serpentine arm, flash pan & trigger guard
    m.add_box((0.024, 0.06, 0.004), (0.006, 0.052, 0.016), mat_slot=1)
    _add_swept_tube(m, [(0.028, 0.03, 0.012), (0.032, 0.075, 0.026), (0.022, 0.115, 0.016)], [(0.0035, 0.0035)] * 3, mat_slot=1, n_seg=8)
    m.add_box((0.0, -0.02, -0.030), (0.008, 0.045, 0.014), mat_slot=1)
    # Glow-tipped slowmatch cord wrapped on serpentine
    _add_helical_cord(m, lambda t: (0.026 + 0.008 * math.cos(t * 14.0), 0.06 + 0.06 * t, 0.018 + 0.008 * math.sin(t * 14.0)), 16, 0.0028, mat_slot=3, n_seg=6)
    props.append(_export_prop_glb(
        "ria_triple_barrel_arquebus",
        m,
        [
            {"color": "#26684c", "metallic": 0.04, "roughness": 0.22, "relief": "salamander_scute"},
            {"color": "#ddb042", "metallic": 0.94, "roughness": 0.20, "relief": "watered_fluted"},
            {"color": "#484c52", "metallic": 0.88, "roughness": 0.30, "relief": "watered_fluted"},
            {"color": "#c84c20", "metallic": 0.00, "roughness": 0.55, "emissive": "#ff6a1a", "emissive_energy": 1.6},
        ],
        {
            "label": "Ria Jade-Lacquered Brass-Bound Triple-Barrel Matchlock Arquebus",
            "hand": "R",
            "kind": "gun",
            "grip": "fist",
            "stock": [0.0, -0.32, -0.042],
            "support": [0.0, 0.36, -0.008, 0.0, 0.44, -0.008],
            "aim": [0.0, 0.97, 0.008],
            "people": "upper_ria",
            "culture_label": "Ria Dynasties",
            "subset": "Ria Dynasties Arms",
        },
    ))

    # =========================================================================
    # B. VISIONARY ORDER OF THE NEEDLE / SEERS (11 — STRICT 0% FERROUS IRON)
    # =========================================================================

    # 5. seer_floating_lodestone_staff — Bronze & copper yoke staff with levitating
    #    bismuth-caged diamagnetic lodestone ring & dielectric silk grip
    m = gnat.NativePropMesh()
    # Non-ferrous bronze shaft (y = -0.78 .. +0.74)
    _add_lathe_y(m, [
        (-0.78, 0.005), (-0.74, 0.017), (-0.42, 0.015), (-0.12, 0.016),
        (0.16, 0.016), (0.58, 0.017), (0.72, 0.024), (0.76, 0.018),
    ], n_seg=20, mat_slot=0)
    # Dielectric indigo-and-gold silk grip wrap around palm
    _add_helical_cord(m, lambda t: (math.cos(t * 32.0) * 0.0175, -0.14 + 0.28 * t, math.sin(t * 32.0) * 0.0175), 40, 0.0032, mat_slot=3, n_seg=8)
    # Twin curved copper tuning-fork yoke cradling the floating lodestone (y = 0.74 .. 1.08)
    for sgn in (-1.0, 1.0):
        yoke_pts = [
            (0.0, 0.74, 0.0),
            (sgn * 0.052, 0.80, 0.0),
            (sgn * 0.088, 0.90, 0.0),
            (sgn * 0.072, 1.02, 0.0),
            (sgn * 0.032, 1.09, 0.0),
        ]
        _add_swept_tube(m, yoke_pts, [(0.010, 0.010), (0.009, 0.009), (0.0085, 0.0085), (0.0075, 0.0075), (0.005, 0.005)], mat_slot=1, n_seg=12)
    # Floating diamagnetic bismuth-and-quartz harmonic cage ring + central suspended core
    _add_ring_xz(m, (0.0, 0.92, 0.0), 0.052, 0.0065, mat_slot=2, n_u=26, n_v=8, tilt_x=0.35, tilt_z=0.22)
    _add_ring_xz(m, (0.0, 0.92, 0.0), 0.038, 0.005, mat_slot=1, n_u=24, n_v=8, tilt_x=-0.55, tilt_z=0.78)
    # Suspended luminous quartz-bismuth octahedron core
    _add_lathe_y(m, [(0.888, 0.002), (0.920, 0.022), (0.952, 0.002)], n_seg=8, mat_slot=4)
    props.append(_export_prop_glb(
        "seer_floating_lodestone_staff",
        m,
        [
            {"color": "#b88440", "metallic": 0.90, "roughness": 0.26, "relief": "watered_fluted"},
            {"color": "#c86d3b", "metallic": 0.92, "roughness": 0.22, "relief": "watered_fluted"},
            {"color": "#7c8ca8", "metallic": 0.88, "roughness": 0.16, "relief": "salamander_scute"},
            {"color": "#1e325c", "metallic": 0.00, "roughness": 0.56, "relief": "pleated_hakama"},
            {"color": "#6ee8e0", "metallic": 0.10, "roughness": 0.10, "emissive": "#44e0d8", "emissive_energy": 2.4},
        ],
        {
            "label": "Seer Floating Bismuth-Caged Lodestone Divining Staff (0% Iron)",
            "hand": "R",
            "kind": "staff",
            "grip": "fist",
            "blade": [0.74, 1.09],
            "people": "seers",
            "culture_label": "Visionary Order of the Needle",
            "subset": "Seer Non-Ferrous Instruments",
        },
    ))

    # 6. seer_bismuth_diamagnetic_plumb — Stepped hopper-crystal bismuth plumb-bob in bronze frame
    m = gnat.NativePropMesh()
    # Turned bronze handle & U-frame caliper (y = -0.08 .. +0.22)
    _add_lathe_y(m, [(-0.085, 0.005), (-0.075, 0.015), (0.045, 0.014), (0.062, 0.022), (0.070, 0.012)], n_seg=20, mat_slot=0)
    # Sighting arm extending +Z
    _add_swept_tube(m, [(0.0, 0.065, 0.0), (0.0, 0.145, 0.018), (0.0, 0.165, 0.095)], [(0.007, 0.007), (0.006, 0.006), (0.005, 0.005)], mat_slot=0, n_seg=10)
    # Dielectric silk plumb line hanging down from (0, 0.165, 0.095) to (0, 0.035, 0.095)
    _add_swept_tube(m, [(0.0, 0.165, 0.095), (0.0, 0.035, 0.095)], [(0.0018, 0.0018), (0.0018, 0.0018)], mat_slot=3, n_seg=8)
    # Stepped hopper-crystal bismuth plumb-bob
    for yi, ri in ((0.032, 0.022), (0.018, 0.026), (0.004, 0.020), (-0.010, 0.013), (-0.024, 0.005)):
        m.add_box((0.0, yi, 0.095), (ri, 0.0065, ri), mat_slot=1)
    # Nephrite calibration ring around plumb tip
    _add_ring_xz(m, (0.0, 0.010, 0.095), 0.044, 0.0045, mat_slot=2, n_u=24, n_v=8)
    props.append(_export_prop_glb(
        "seer_bismuth_diamagnetic_plumb",
        m,
        [
            {"color": "#c08c44", "metallic": 0.92, "roughness": 0.24, "relief": "watered_fluted"},
            {"color": "#8e7ca8", "metallic": 0.90, "roughness": 0.14, "relief": "salamander_scute"},
            {"color": "#2c6c50", "metallic": 0.06, "roughness": 0.18, "relief": "salamander_scute"},
            {"color": "#d8b44c", "metallic": 0.00, "roughness": 0.50, "relief": "pleated_hakama"},
        ],
        {
            "label": "Seer Stepped Bismuth Diamagnetic Plumb & Sighting Caliper",
            "hand": "L",
            "kind": "tool",
            "grip": "fist",
            "upright": [0, 1, 0],
            "people": "seers",
            "culture_label": "Visionary Order of the Needle",
            "subset": "Seer Non-Ferrous Instruments",
        },
    ))

    # 7. seer_future_flux_hand_receiver — Copper-coil resonant receiver cone with nephrite dial & quartz core
    m = gnat.NativePropMesh()
    # Dielectric silk-wrapped pistol grip (y = -0.10 .. +0.05)
    _add_lathe_y(m, [(-0.10, 0.006), (-0.09, 0.016), (0.04, 0.017), (0.06, 0.024)], n_seg=18, mat_slot=3)
    # Resonant copper receiver barrel/horn extending along +Z (z = -0.04 .. +0.26)
    horn_pts = [
        (0.0, 0.075, -0.045),
        (0.0, 0.075, 0.020),
        (0.0, 0.075, 0.110),
        (0.0, 0.075, 0.195),
        (0.0, 0.075, 0.255),
    ]
    horn_r = [(0.026, 0.026), (0.032, 0.032), (0.040, 0.040), (0.058, 0.058), (0.076, 0.076)]
    _add_swept_tube(m, horn_pts, horn_r, mat_slot=0, n_seg=24, cap_ends=True)
    # Helical copper induction coil wrapping the horn
    _add_helical_cord(m, lambda t: (math.cos(t * 36.0) * (0.036 + 0.028 * t), 0.075 + math.sin(t * 36.0) * (0.036 + 0.028 * t), 0.03 + 0.18 * t), 46, 0.0036, mat_slot=1, n_seg=8)
    # Nephrite tuning dial on top & glowing quartz crystal core inside horn throat
    _add_lathe_y(m, [(0.108, 0.022), (0.122, 0.022), (0.128, 0.010)], n_seg=20, mat_slot=2, offset=(0.0, 0.0, 0.04))
    _add_swept_tube(m, [(0.0, 0.075, 0.14), (0.0, 0.075, 0.23)], [(0.0130, 0.0130), (0.005, 0.005)], mat_slot=4, n_seg=8)
    props.append(_export_prop_glb(
        "seer_future_flux_hand_receiver",
        m,
        [
            {"color": "#b8823c", "metallic": 0.90, "roughness": 0.24, "relief": "watered_fluted"},
            {"color": "#d0703c", "metallic": 0.94, "roughness": 0.18, "relief": "watered_fluted"},
            {"color": "#2a6e50", "metallic": 0.05, "roughness": 0.16, "relief": "salamander_scute"},
            {"color": "#203054", "metallic": 0.00, "roughness": 0.56, "relief": "pleated_hakama"},
            {"color": "#82f0e8", "metallic": 0.08, "roughness": 0.08, "emissive": "#50e8df", "emissive_energy": 2.2},
        ],
        {
            "label": "Seer Copper-Coil Future-Flux Hand Receiver & Quartz Core",
            "hand": "R",
            "kind": "tool",
            "grip": "fist",
            "aim": [0.0, 0.075, 0.26],
            "people": "seers",
            "culture_label": "Visionary Order of the Needle",
            "subset": "Seer Non-Ferrous Instruments",
        },
    ))

    # 8. seer_extraplanar_phase_ward_rod — Tapered bronze & nephrite phase-ward spike with resonance rings
    m = gnat.NativePropMesh()
    # Tapered bronze ground-anchor spike (y = -0.32 .. +0.62)
    _add_lathe_y(m, [
        (-0.32, 0.002), (-0.22, 0.012), (-0.08, 0.016), (0.08, 0.017),
        (0.28, 0.016), (0.48, 0.013), (0.58, 0.020), (0.63, 0.004),
    ], n_seg=20, mat_slot=0)
    # Nephrite insulating collars
    for yc in (0.18, 0.34, 0.48):
        _add_lathe_y(m, [(yc - 0.018, 0.022), (yc, 0.025), (yc + 0.018, 0.022)], n_seg=20, mat_slot=2)
    # Twin intersecting bismuth phase-ward halo rings near crown
    _add_ring_xz(m, (0.0, 0.48, 0.0), 0.068, 0.0055, mat_slot=1, n_u=26, n_v=8, tilt_x=0.45)
    _add_ring_xz(m, (0.0, 0.48, 0.0), 0.056, 0.0050, mat_slot=4, n_u=24, n_v=8, tilt_x=-0.52, tilt_z=0.68)
    # Dielectric silk grip
    _add_helical_cord(m, lambda t: (math.cos(t * 24.0) * 0.0185, -0.08 + 0.16 * t, math.sin(t * 24.0) * 0.0185), 28, 0.0030, mat_slot=3, n_seg=8)
    props.append(_export_prop_glb(
        "seer_extraplanar_phase_ward_rod",
        m,
        [
            {"color": "#c28c42", "metallic": 0.92, "roughness": 0.24, "relief": "watered_fluted"},
            {"color": "#8278a8", "metallic": 0.90, "roughness": 0.16, "relief": "salamander_scute"},
            {"color": "#28684c", "metallic": 0.06, "roughness": 0.16, "relief": "salamander_scute"},
            {"color": "#1d2d52", "metallic": 0.00, "roughness": 0.54, "relief": "pleated_hakama"},
            {"color": "#74ece4", "metallic": 0.12, "roughness": 0.10, "emissive": "#4be0d6", "emissive_energy": 2.3},
        ],
        {
            "label": "Seer Extraplanar Phase-Ward Grounding Rod (Bronze & Bismuth)",
            "hand": "R",
            "kind": "spear",
            "grip": "fist",
            "blade": [0.22, 0.63],
            "people": "seers",
            "culture_label": "Visionary Order of the Needle",
            "subset": "Seer Non-Ferrous Instruments",
        },
    ))

    # 9. seer_nonferrous_flux_anneal_tongs — Silicon-bronze & copper crucible/annealing tongs
    m = gnat.NativePropMesh()
    for sgn in (-1.0, 1.0):
        # Handle reins + scissor pivot + curved crucible jaws
        rein = [
            (sgn * 0.018, -0.14, 0.0),
            (sgn * 0.014, 0.02, 0.0),
            (sgn * 0.005, 0.16, 0.0),
            (sgn * 0.026, 0.26, 0.0),
            (sgn * 0.032, 0.35, 0.0),
            (sgn * 0.010, 0.42, 0.0),
        ]
        _add_swept_tube(m, rein, [(0.0065, 0.0065)] * 3 + [(0.007, 0.0055)] * 2 + [(0.005, 0.004)], mat_slot=0, n_seg=10)
        # Silk dielectric grip sleeve on lower handle
        _add_swept_tube(m, [(sgn * 0.017, -0.11, 0.0), (sgn * 0.014, 0.04, 0.0)], [(0.0095, 0.0095), (0.0095, 0.0095)], mat_slot=2, n_seg=10)
    # Copper rivet boss at pivot
    _add_swept_tube(m, [(0.0, 0.16, -0.012), (0.0, 0.16, 0.012)], [(0.011, 0.011), (0.011, 0.011)], mat_slot=1, n_seg=14)
    props.append(_export_prop_glb(
        "seer_nonferrous_flux_anneal_tongs",
        m,
        [
            {"color": "#bc863e", "metallic": 0.92, "roughness": 0.28, "relief": "watered_fluted"},
            {"color": "#cc6e3a", "metallic": 0.94, "roughness": 0.22, "relief": "watered_fluted"},
            {"color": "#263860", "metallic": 0.00, "roughness": 0.56, "relief": "pleated_hakama"},
        ],
        {
            "label": "Seer Silicon-Bronze & Copper Flux-Annealing Crucible Tongs",
            "hand": "R",
            "kind": "tool",
            "grip": "fist",
            "people": "seers",
            "culture_label": "Visionary Order of the Needle",
            "subset": "Seer Non-Ferrous Instruments",
        },
    ))

    # 10. seer_alloy_resonance_chisel — Acoustic bronze & nephrite tuning chisel
    m = gnat.NativePropMesh()
    # Nephrite octagonal grip & bronze ferrule (y = -0.10 .. +0.06)
    _add_lathe_y(m, [
        (-0.105, 0.005), (-0.095, 0.016), (-0.01, 0.015), (0.045, 0.017), (0.062, 0.013),
    ], n_seg=8, mat_slot=1)
    # Bronze bolster & chamfered acoustic chisel blade (y = 0.06 .. 0.27)
    _add_lathe_y(m, [(0.055, 0.019), (0.072, 0.019), (0.082, 0.011)], n_seg=16, mat_slot=0)
    m.add_box((0.0, 0.165, 0.0), (0.012, 0.092, 0.0045), mat_slot=0)
    m.add_box((0.0, 0.264, 0.0), (0.013, 0.012, 0.0020), mat_slot=2)
    # Tuning-fork prongs at pommel end (y = -0.16 .. -0.10)
    for sgn in (-1.0, 1.0):
        _add_swept_tube(m, [(sgn * 0.008, -0.10, 0.0), (sgn * 0.011, -0.155, 0.0)], [(0.0038, 0.0038), (0.0032, 0.0032)], mat_slot=2, n_seg=8)
    props.append(_export_prop_glb(
        "seer_alloy_resonance_chisel",
        m,
        [
            {"color": "#c69244", "metallic": 0.92, "roughness": 0.22, "relief": "watered_fluted"},
            {"color": "#2b6c50", "metallic": 0.05, "roughness": 0.18, "relief": "salamander_scute"},
            {"color": "#d47a44", "metallic": 0.94, "roughness": 0.18, "relief": "watered_fluted"},
        ],
        {
            "label": "Seer Acoustic Bronze & Nephrite Alloy-Resonance Tuning Chisel",
            "hand": "R",
            "kind": "tool",
            "grip": "fist",
            "people": "seers",
            "culture_label": "Visionary Order of the Needle",
            "subset": "Seer Non-Ferrous Instruments",
        },
    ))

    # 11. seer_context_window_punch_reel — Brass-and-copper twin-spool punch-tape hand reel
    m = gnat.NativePropMesh()
    # Bronze baseplate frame held in hand
    m.add_box((0.0, 0.02, 0.0), (0.115, 0.052, 0.008), mat_slot=0)
    # Twin copper tape spools on left/right (x = -0.068, +0.068)
    for sx in (-0.068, 0.068):
        _add_swept_tube(m, [(sx, 0.02, 0.008), (sx, 0.02, 0.042)], [(0.038, 0.038), (0.038, 0.038)], mat_slot=1, n_seg=22)
        _add_swept_tube(m, [(sx, 0.02, 0.042), (sx, 0.02, 0.048)], [(0.044, 0.044), (0.044, 0.044)], mat_slot=0, n_seg=22)
        _add_swept_tube(m, [(sx, 0.02, 0.048), (sx, 0.02, 0.062)], [(0.008, 0.008), (0.008, 0.008)], mat_slot=2, n_seg=12)
    # Ivory/silk perforated punch-tape bridge spanning between spools
    m.add_box((0.0, 0.055, 0.025), (0.072, 0.003, 0.018), mat_slot=3)
    # Nephrite indexing window gate at center
    m.add_box((0.0, 0.058, 0.025), (0.022, 0.009, 0.022), mat_slot=2)
    props.append(_export_prop_glb(
        "seer_context_window_punch_reel",
        m,
        [
            {"color": "#c08c40", "metallic": 0.92, "roughness": 0.24, "relief": "watered_fluted"},
            {"color": "#cc6c38", "metallic": 0.92, "roughness": 0.22, "relief": "watered_fluted"},
            {"color": "#2c6c50", "metallic": 0.06, "roughness": 0.16, "relief": "salamander_scute"},
            {"color": "#e8dec4", "metallic": 0.00, "roughness": 0.62, "relief": "pleated_hakama"},
        ],
        {
            "label": "Seer Twin-Spool Context-Window Punch-Tape Hand Reel",
            "hand": "L",
            "kind": "tool",
            "grip": "wide",
            "people": "seers",
            "culture_label": "Visionary Order of the Needle",
            "subset": "Seer Non-Ferrous Instruments",
        },
    ))

    # 12. seer_silk_flux_declination_scroll — Twin nephrite-capped bronze rollers unfurling silk chart
    m = gnat.NativePropMesh()
    # Left & right turned bronze rollers with nephrite finials
    for sx in (-0.115, 0.115):
        _add_lathe_y(m, [
            (-0.145, 0.004), (-0.132, 0.015), (-0.115, 0.011), (0.115, 0.011), (0.132, 0.015), (0.145, 0.004),
        ], n_seg=18, mat_slot=0, offset=(sx, 0.02, 0.0))
        for yf in (-0.152, 0.152):
            _add_lathe_y(m, [(yf - 0.010, 0.006), (yf, 0.013), (yf + 0.010, 0.006)], n_seg=14, mat_slot=2, offset=(sx, 0.02, 0.0))
    # Unfurled indigo-and-gold dielectric silk flux declination chart
    m.add_box((0.0, 0.02, 0.004), (0.112, 0.108, 0.0022), mat_slot=1)
    # Raised gold-thread declination arc & meridian bars on chart
    _add_ring_xz(m, (0.0, 0.02, 0.007), 0.058, 0.0022, mat_slot=3, n_u=24, n_v=6, tilt_x=math.pi * 0.5)
    m.add_box((0.0, 0.02, 0.007), (0.088, 0.003, 0.002), mat_slot=3)
    m.add_box((0.0, 0.02, 0.007), (0.003, 0.082, 0.002), mat_slot=3)
    props.append(_export_prop_glb(
        "seer_silk_flux_declination_scroll",
        m,
        [
            {"color": "#c28e42", "metallic": 0.90, "roughness": 0.24, "relief": "watered_fluted"},
            {"color": "#1c2c52", "metallic": 0.02, "roughness": 0.48, "relief": "pleated_hakama"},
            {"color": "#2a6e52", "metallic": 0.06, "roughness": 0.16, "relief": "salamander_scute"},
            {"color": "#e0b444", "metallic": 0.86, "roughness": 0.22, "relief": "watered_fluted"},
        ],
        {
            "label": "Seer Indigo Dielectric-Silk Flux Declination Chart Scroll",
            "hand": "L",
            "kind": "tool",
            "grip": "wide",
            "people": "seers",
            "culture_label": "Visionary Order of the Needle",
            "subset": "Seer Non-Ferrous Instruments",
        },
    ))

    # 13. seer_sealed_vothic_dispatch_tube — Flanged bronze & copper courier cylinder with wax-cord seal
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [
        (-0.155, 0.005), (-0.148, 0.026), (-0.125, 0.026), (-0.118, 0.021),
        (0.118, 0.021), (0.125, 0.027), (0.152, 0.027), (0.160, 0.005),
    ], n_seg=24, mat_slot=0)
    # Copper geometric relief bands
    for yb in (-0.06, 0.0, 0.06):
        _add_lathe_y(m, [(yb - 0.010, 0.0225), (yb, 0.024), (yb + 0.010, 0.0225)], n_seg=24, mat_slot=1)
    # Amber-red diplomatic wax seal medallion & braided silk cord
    _add_swept_tube(m, [(0.0, 0.095, 0.021), (0.0, 0.095, 0.032)], [(0.016, 0.016), (0.014, 0.014)], mat_slot=2, n_seg=16)
    _add_helical_cord(m, lambda t: (math.cos(t * 14.0) * 0.0235, 0.075 + 0.048 * t, math.sin(t * 14.0) * 0.0235), 20, 0.0025, mat_slot=3, n_seg=6)
    props.append(_export_prop_glb(
        "seer_sealed_vothic_dispatch_tube",
        m,
        [
            {"color": "#bc863e", "metallic": 0.90, "roughness": 0.26, "relief": "watered_fluted"},
            {"color": "#ce6e3a", "metallic": 0.92, "roughness": 0.22, "relief": "watered_fluted"},
            {"color": "#b8441c", "metallic": 0.02, "roughness": 0.28, "relief": "salamander_scute"},
            {"color": "#1e325c", "metallic": 0.00, "roughness": 0.56, "relief": "pleated_hakama"},
        ],
        {
            "label": "Seer Sealed Non-Ferrous Bronze Vothic Dispatch Tube",
            "hand": "R",
            "kind": "tool",
            "grip": "fist",
            "people": "seers",
            "culture_label": "Visionary Order of the Needle",
            "subset": "Seer Non-Ferrous Instruments",
        },
    ))

    # 14. Sip_SeerGinsengClarityFlask — Nephrite-glazed stoneware & bronze-collared clarity flask
    #     with progressive Sip_0, Sip_1, Sip_2 amber-gold ginseng infusion levels
    m = gnat.NativePropMesh()
    fx = 0.022
    _add_lathe_y(m, [
        (-0.078, 0.004), (-0.074, 0.036), (-0.042, 0.046), (0.008, 0.044),
        (0.048, 0.028), (0.078, 0.020), (0.104, 0.022), (0.108, 0.018),
        (0.078, 0.016), (0.045, 0.022),
    ], n_seg=28, mat_slot=0, offset=(fx, 0.0, 0.0), flute_amp=0.035, flute_freq=10)
    # Bronze neck collar & foot ring + silk carrying cord
    for yb, rb in ((-0.072, 0.037), (0.068, 0.0225), (0.102, 0.0235)):
        _add_lathe_y(m, [(yb - 0.004, rb * 0.96), (yb, rb), (yb + 0.004, rb * 0.96)], n_seg=24, mat_slot=1, offset=(fx, 0.0, 0.0))
    _add_helical_cord(m, lambda t: (fx + math.cos(t * 18.0) * 0.045, -0.035 + 0.065 * t, math.sin(t * 18.0) * 0.045), 24, 0.0028, mat_slot=2, n_seg=6)

    sip_stages = []
    for si_k, (snm, sy_l, sr_l) in enumerate([
        ("Sip_0", 0.092, 0.0175),
        ("Sip_1", 0.068, 0.0165),
        ("Sip_2", 0.042, 0.0150),
    ]):
        sm_w = gnat.NativePropMesh()
        _add_lathe_y(sm_w, [(-0.002, 0.002), (0.0, sr_l), (0.002, 0.002)], n_seg=22, mat_slot=3)
        sip_stages.append((snm, sm_w, (fx, sy_l, 0.0), {"stage": si_k, "edible": "drink"}))

    props.append(_export_prop_glb(
        "Sip_SeerGinsengClarityFlask",
        m,
        [
            {"color": "#2c6c52", "metallic": 0.04, "roughness": 0.16, "relief": "salamander_scute"},
            {"color": "#c48e42", "metallic": 0.92, "roughness": 0.22, "relief": "watered_fluted"},
            {"color": "#1e325c", "metallic": 0.00, "roughness": 0.56, "relief": "pleated_hakama"},
            {"color": "#d69224", "metallic": 0.04, "roughness": 0.08, "relief": ""},
        ],
        {
            "label": "Seer Nephrite-Glazed Ginseng Clarity Flask",
            "hand": "R",
            "kind": "tool",
            "grip": "wide",
            "upright": [0, 1, 0],
            "point": [0.040, 0.106, -0.014],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "people": "seers",
            "culture_label": "Visionary Order of the Needle",
            "subset": "Seer Provisions & Edibles",
        },
        stage_nodes=sip_stages,
        marker_nodes=[("Sip_Pos", (0.040, 0.106, -0.014), {"socket": "Sip_Pos"})],
    ))

    # 15. Bite_SeerFastingDateSeedCake — Woven silk napkin holding 3-segment compressed date-and-sesame cake
    #     with progressive Bite_0, Bite_1, Bite_2 stages
    m = gnat.NativePropMesh()
    # Folded indigo-and-gold dielectric silk napkin base cradled in hand
    m.add_box((0.0, -0.012, 0.0), (0.048, 0.005, 0.052), mat_slot=0)
    m.add_box((0.0, 0.004, -0.046), (0.046, 0.018, 0.005), mat_slot=0)

    bite_stages = []
    for st_i, (st_nm, zc) in enumerate([
        ("Bite_0", 0.032),
        ("Bite_1", 0.002),
        ("Bite_2", -0.028),
    ]):
        bm = gnat.NativePropMesh()
        # Rich dark-amber pressed date-cake block + toasted sesame crust cap
        bm.add_box((0.0, 0.012, zc), (0.036, 0.016, 0.0135), mat_slot=1)
        bm.add_box((0.0, 0.028, zc), (0.033, 0.003, 0.012), mat_slot=2)
        bite_stages.append((st_nm, bm, (0.0, 0.0, 0.0), {"stage": st_i, "edible": "food"}))

    props.append(_export_prop_glb(
        "Bite_SeerFastingDateSeedCake",
        m,
        [
            {"color": "#22345c", "metallic": 0.00, "roughness": 0.54, "relief": "pleated_hakama"},
            {"color": "#4e2a16", "metallic": 0.00, "roughness": 0.68, "relief": "salamander_scute"},
            {"color": "#d8bc86", "metallic": 0.00, "roughness": 0.64, "relief": "pleated_hakama"},
        ],
        {
            "label": "Seer Fasting Compressed Date-and-Sesame Seed Cake",
            "hand": "R",
            "kind": "tool",
            "grip": "wide",
            "point": [0.030, 0.014, 0.037],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "seers",
            "culture_label": "Visionary Order of the Needle",
            "subset": "Seer Provisions & Edibles",
        },
        stage_nodes=bite_stages,
        marker_nodes=[("Bite_Pos", (0.030, 0.014, 0.037), {"socket": "Bite_Pos"})],
    ))

    # =========================================================================
    # C. COURT OF THE AMBER SEAL (3)
    # =========================================================================

    # 16. as_amber_nephrite_bond_tally — Split-notched Baltic-amber & nephrite double-entry bond tally
    m = gnat.NativePropMesh()
    # Left dark-nephrite half & right translucent honey-amber half (interlocking notched bars)
    m.add_box((-0.016, 0.045, 0.0), (0.015, 0.145, 0.009), mat_slot=0)
    m.add_box((0.016, 0.045, 0.0), (0.015, 0.145, 0.009), mat_slot=1)
    # Raised tally notches along the outer edges
    for yn in (-0.06, -0.02, 0.02, 0.06, 0.10, 0.14):
        m.add_box((-0.031, yn, 0.0), (0.004, 0.006, 0.010), mat_slot=2)
        m.add_box((0.031, yn, 0.0), (0.004, 0.006, 0.010), mat_slot=2)
    # Paktong & gold-wire binding clasps top & bottom + honey-amber seal boss
    for yc in (-0.088, 0.178):
        m.add_box((0.0, yc, 0.0), (0.036, 0.012, 0.012), mat_slot=2)
    _add_swept_tube(m, [(0.0, 0.045, 0.009), (0.0, 0.045, 0.018)], [(0.0130, 0.0130), (0.015, 0.015)], mat_slot=1, n_seg=18)
    props.append(_export_prop_glb(
        "as_amber_nephrite_bond_tally",
        m,
        [
            {"color": "#245a42", "metallic": 0.06, "roughness": 0.16, "relief": "salamander_scute"},
            {"color": "#d8881e", "metallic": 0.04, "roughness": 0.10, "emissive": "#a85c08", "emissive_energy": 0.45},
            {"color": "#cfd6dc", "metallic": 0.94, "roughness": 0.20, "relief": "watered_fluted"},
        ],
        {
            "label": "Court of the Amber Seal Split-Notched Amber & Nephrite Bond Tally",
            "hand": "L",
            "kind": "tool",
            "grip": "wide",
            "people": "amber_seal",
            "culture_label": "Court of the Amber Seal",
            "subset": "Amber Seal Chancery & Escrow",
        },
    ))

    # 17. as_paktong_escrow_strongbox — Brushed silvery paktong double-hasp escrow strongbox
    #     with inset honey-amber seal medallion
    m = gnat.NativePropMesh()
    # Main strongbox body & beveled lid (hung below carry handle at origin)
    m.add_box((0.0, -0.095, 0.0), (0.125, 0.068, 0.082), mat_slot=0)
    m.add_box((0.0, -0.022, 0.0), (0.128, 0.016, 0.085), mat_slot=0)
    # Gilded bronze corner reinforcement straps & double hasps on +Z face
    for sx in (-0.116, 0.116):
        m.add_box((sx, -0.088, 0.0), (0.014, 0.076, 0.088), mat_slot=2)
    for hx in (-0.056, 0.056):
        m.add_box((hx, -0.045, 0.086), (0.012, 0.036, 0.007), mat_slot=2)
    # Inset honey-amber chancery seal medallion on front (+Z)
    _add_swept_tube(m, [(0.0, -0.085, 0.082), (0.0, -0.085, 0.094)], [(0.028, 0.028), (0.024, 0.024)], mat_slot=1, n_seg=20)
    # Arched carry bail handle centered at palm (0,0,0)
    bail_pts = [
        (-0.065, -0.012, 0.0),
        (-0.065, 0.018, 0.0),
        (0.0, 0.026, 0.0),
        (0.065, 0.018, 0.0),
        (0.065, -0.012, 0.0),
    ]
    _add_swept_tube(m, bail_pts, [(0.008, 0.008)] * len(bail_pts), mat_slot=3, n_seg=12)
    props.append(_export_prop_glb(
        "as_paktong_escrow_strongbox",
        m,
        [
            {"color": "#cfd6dc", "metallic": 0.95, "roughness": 0.22, "relief": "watered_fluted"},
            {"color": "#dc8c1c", "metallic": 0.04, "roughness": 0.10, "emissive": "#b0620a", "emissive_energy": 0.55},
            {"color": "#d4a63c", "metallic": 0.92, "roughness": 0.22, "relief": "watered_fluted"},
            {"color": "#265c44", "metallic": 0.06, "roughness": 0.24, "relief": "salamander_scute"},
        ],
        {
            "label": "Court of the Amber Seal Paktong Double-Hasp Escrow Strongbox",
            "hand": "R",
            "kind": "tool",
            "grip": "fist",
            "upright": [0, 1, 0],
            "people": "amber_seal",
            "culture_label": "Court of the Amber Seal",
            "subset": "Amber Seal Chancery & Escrow",
        },
    ))

    # 18. as_seal_bank_wax_matrix — Turned nephrite & paktong chancery seal-stamp with carved amber matrix
    m = gnat.NativePropMesh()
    # Turned nephrite & paktong grip handle (y = -0.02 .. +0.13)
    _add_lathe_y(m, [
        (-0.015, 0.032), (0.002, 0.036), (0.016, 0.022), (0.045, 0.014),
        (0.088, 0.018), (0.115, 0.024), (0.132, 0.018), (0.140, 0.005),
    ], n_seg=24, mat_slot=0)
    # Paktong collar & heavy stamp die plinth
    _add_lathe_y(m, [(-0.036, 0.038), (-0.014, 0.038), (-0.008, 0.034)], n_seg=24, mat_slot=1)
    # Carved honey-amber / gold seal matrix face at bottom (y = -0.046 .. -0.036)
    _add_lathe_y(m, [(-0.046, 0.034), (-0.036, 0.036)], n_seg=24, mat_slot=2)
    # Silk cord loop on pommel
    _add_ring_xz(m, (0.0, 0.148, 0.0), 0.016, 0.0032, mat_slot=3, n_u=18, n_v=6, tilt_x=math.pi * 0.5)
    props.append(_export_prop_glb(
        "as_seal_bank_wax_matrix",
        m,
        [
            {"color": "#265e46", "metallic": 0.05, "roughness": 0.16, "relief": "salamander_scute"},
            {"color": "#cfd6dc", "metallic": 0.95, "roughness": 0.20, "relief": "watered_fluted"},
            {"color": "#dc8c1e", "metallic": 0.18, "roughness": 0.14, "emissive": "#9c5608", "emissive_energy": 0.35},
            {"color": "#a82c1c", "metallic": 0.00, "roughness": 0.52, "relief": "pleated_hakama"},
        ],
        {
            "label": "Court of the Amber Seal Nephrite & Paktong Chancery Wax Matrix",
            "hand": "R",
            "kind": "tool",
            "grip": "fist",
            "upright": [0, 1, 0],
            "people": "amber_seal",
            "culture_label": "Court of the Amber Seal",
            "subset": "Amber Seal Chancery & Escrow",
        },
    ))

    return props


def main() -> None:
    t0 = time.perf_counter()
    print("=== Building 18 1K PBR Props & Edibles (Ria Dynasties, Seers [0% Iron], Court of the Amber Seal) ===")
    props = build_all_18_props()
    built_ids = [p["id"] for p in props]
    assert built_ids == EXPECTED_18_PROPS, f"Mismatch: {built_ids} != {EXPECTED_18_PROPS}"

    total_bytes = 0
    for idx, rec in enumerate(props, 1):
        glb_path = OUT_PROPS_DIR / f"{rec['id']}.glb"
        assert glb_path.is_file() and glb_path.stat().st_size > 1024, f"Missing/empty GLB: {glb_path}"
        assert_glb_100pct_pbr(glb_path)
        sz = glb_path.stat().st_size
        total_bytes += sz
        print(f"  [{idx:2d}/18] {rec['id'] + '.glb':<40} | {sz / 1024.0:6.1f} KB | 100% 1K PBR OK")

    elapsed = time.perf_counter() - t0
    manifest = {
        "compiler_version": 2,
        "culture": "ria_seers_amber",
        "module": "ria_seers_amber_props",
        "compile_seconds": round(elapsed, 2),
        "male_count": 0,
        "female_count": 0,
        "prop_count": len(props),
        "avg_garment_kb": 0.0,
        "total_glb_mb": round(total_bytes / (1024.0 * 1024.0), 2),
        "people": None,
        "male_items": [],
        "female_items": [],
        "props": props,
    }
    MANIFEST_OUT.parent.mkdir(parents=True, exist_ok=True)
    MANIFEST_OUT.write_text(json.dumps(manifest, indent=1) + "\n", encoding="utf-8")
    print(f"[OK] Built 18/18 props ({manifest['total_glb_mb']} MB) in {elapsed:.2f}s -> {MANIFEST_OUT}")


if __name__ == "__main__":
    main()
