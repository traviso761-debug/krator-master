#!/usr/bin/env python3
"""Godot-Native 1K PBR Hand Props & Edibles Builder for Wave #8 — War & War Camps:
  1. war_legion_cornu_horn
  2. war_cohort_vexillum_standard
  3. war_sapper_fascine_billhook
  4. war_chirurgeon_bone_saw_kit
  5. war_mehter_kettle_drumstick
  6. war_artillery_powder_ladle
  7. Bite_LegionBucellatumHardtack
  8. Sip_LegionPoscaVinegarCanteen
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
MANIFEST_OUT = HERE / "out" / "war_camps_props_manifest.json"

for _p in (str(HERE), str(TOOLS_DIR), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import bandits_screamers_mercs_props_native as bsmp  # noqa: E402
from _trailside_pbr import assert_glb_100pct_pbr  # noqa: E402

gnat = bsmp.gnat
_add_lathe_y = bsmp._add_lathe_y
_add_swept_tube = bsmp._add_swept_tube
_add_helical_cord = bsmp._add_helical_cord

EXPECTED_8_PROPS: List[str] = [
    "war_legion_cornu_horn",
    "war_cohort_vexillum_standard",
    "war_sapper_fascine_billhook",
    "war_chirurgeon_bone_saw_kit",
    "war_mehter_kettle_drumstick",
    "war_artillery_powder_ladle",
    "Bite_LegionBucellatumHardtack",
    "Sip_LegionPoscaVinegarCanteen",
]


def _export_prop_glb(
    prop_id: str,
    mesh: gnat.NativePropMesh,
    slot_materials: List[Dict[str, Any]],
    prop_meta: Dict[str, Any],
    stage_nodes: Optional[List[Tuple[str, gnat.NativePropMesh, Tuple[float, float, float], Dict[str, Any]]]] = None,
    marker_nodes: Optional[List[Tuple[str, Tuple[float, float, float], Dict[str, Any]]]] = None,
) -> Dict[str, Any]:
    assert prop_id in EXPECTED_8_PROPS, f"Unexpected prop_id: {prop_id}"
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
        "asset": {"version": "2.0", "generator": "Krator War Camps 1K Prop Compiler v2"},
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


def build_all_8_props() -> List[Dict[str, Any]]:
    props: List[Dict[str, Any]] = []

    # 1. war_legion_cornu_horn — Curved G-shaped cast-bronze legionary cornu horn w/ turned ash crossbar
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [
        (-0.34, 0.008), (-0.30, 0.017), (-0.08, 0.015), (0.08, 0.015), (0.34, 0.017), (0.38, 0.010),
    ], n_seg=18, mat_slot=2)
    _add_helical_cord(m, lambda t: (math.cos(t * 24.0) * 0.0165, -0.09 + 0.18 * t, math.sin(t * 24.0) * 0.0165), 30, 0.003, mat_slot=3, n_seg=7)
    # Sweeping G-coil bronze horn tube rising from mouthpiece (+Z) into a 290-deg loop to flared bell
    n_arc = 28
    horn_pts: List[Tuple[float, float, float]] = []
    horn_r: List[Tuple[float, float]] = []
    for i in range(n_arc + 1):
        u = i / n_arc
        ang = -0.35 * math.pi + u * 1.72 * math.pi
        rad = 0.28 + 0.08 * u
        hy = 0.04 + rad * math.sin(ang)
        hz = 0.05 + rad * math.cos(ang)
        hx = 0.03 * math.sin(u * math.pi)
        tr = 0.011 + 0.048 * (u ** 2.4)
        horn_pts.append((hx, hy, hz))
        horn_r.append((tr, tr))
    _add_swept_tube(m, horn_pts, horn_r, mat_slot=0, n_seg=16, cap_ends=True)
    # Flared bronze bell rim & decorative ferrules
    bx, by, bz = horn_pts[-1]
    _add_swept_tube(m, [horn_pts[-2], (bx, by + 0.035, bz + 0.045)], [(0.064, 0.064), (0.098, 0.098)], mat_slot=1, n_seg=20, cap_ends=True)
    props.append(_export_prop_glb(
        "war_legion_cornu_horn",
        m,
        [
            {"color": "#b6883a", "metallic": 0.92, "roughness": 0.24, "relief": "watered_fluted"},
            {"color": "#dfb44c", "metallic": 0.95, "roughness": 0.18, "relief": "watered_fluted"},
            {"color": "#5e4128", "metallic": 0.00, "roughness": 0.56, "relief": "pleated_hakama"},
            {"color": "#8b241c", "metallic": 0.00, "roughness": 0.52, "relief": "pleated_hakama"},
        ],
        {
            "label": "Brazen Legionary Cornu Signal Horn",
            "hand": "R", "kind": "tool", "grip": "fist", "upright": [0, 1, 0],
            "people": "mercenaries", "culture_label": "War Camps & Free Companies", "subset": "War-Camp Command & Signals",
        },
    ))

    # 2. war_cohort_vexillum_standard — Brass-shod standard pole bearing crimson-and-gold cohort vexillum
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [
        (-0.78, 0.004), (-0.70, 0.018), (-0.64, 0.015), (0.88, 0.015), (0.94, 0.022), (0.98, 0.016),
    ], n_seg=18, mat_slot=2)
    # Bronze phalerae discs along upper shaft & sunburst/spearhead finial at top
    for yp in (0.48, 0.62, 0.76):
        _add_swept_tube(m, [(0.0, yp, 0.014), (0.0, yp, 0.026)], [(0.038, 0.038), (0.034, 0.034)], mat_slot=1, n_seg=18)
    _add_lathe_y(m, [(0.98, 0.016), (1.04, 0.042), (1.14, 0.014), (1.22, 0.003)], n_seg=16, mat_slot=1)
    # Horizontal brass traverse yardarm at y = 0.92 + draped crimson vexillum cloth & gold fringe
    _add_swept_tube(m, [(-0.22, 0.92, 0.018), (0.22, 0.92, 0.018)], [(0.011, 0.011), (0.011, 0.011)], mat_slot=1, n_seg=12)
    m.add_box((0.0, 0.73, 0.022), (0.19, 0.18, 0.006), mat_slot=0)
    m.add_box((0.0, 0.535, 0.023), (0.19, 0.022, 0.007), mat_slot=1)
    # Embossed golden wreath/sunburst relief on vexillum face (0% English!)
    _add_swept_tube(m, [(0.0, 0.74, 0.027), (0.0, 0.74, 0.033)], [(0.068, 0.068), (0.058, 0.058)], mat_slot=1, n_seg=20)
    props.append(_export_prop_glb(
        "war_cohort_vexillum_standard",
        m,
        [
            {"color": "#9b221c", "metallic": 0.04, "roughness": 0.48, "relief": "pleated_hakama"},
            {"color": "#dcb044", "metallic": 0.94, "roughness": 0.20, "relief": "watered_fluted"},
            {"color": "#583c24", "metallic": 0.00, "roughness": 0.56, "relief": "pleated_hakama"},
        ],
        {
            "label": "Crimson & Gilt-Phalerae Cohort Vexillum Standard",
            "hand": "R", "kind": "spear", "grip": "fist",
            "support": [0.0, 0.28, 0.0, 0.0, 0.58, 0.0],
            "people": "mercenaries", "culture_label": "War Camps & Free Companies", "subset": "War-Camp Command & Signals",
        },
    ))

    # 3. war_sapper_fascine_billhook — Heavy hooked steel pioneer fascine & gabion-stake billhook
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [
        (-0.16, 0.022), (-0.13, 0.016), (0.0, 0.017), (0.09, 0.018), (0.12, 0.023),
    ], n_seg=20, mat_slot=1)
    _add_lathe_y(m, [(0.105, 0.024), (0.135, 0.024)], n_seg=20, mat_slot=2)
    # Broad heavy steel chopper spine curving forward (+Z) into a sharp fascine-cutting beak
    hook_spine = [
        (0.0, 0.13, 0.002),
        (0.0, 0.24, 0.010),
        (0.0, 0.36, 0.016),
        (0.0, 0.45, 0.036),
        (0.0, 0.48, 0.078),
        (0.0, 0.44, 0.112),
    ]
    hook_r = [(0.0055, 0.026), (0.0055, 0.038), (0.0050, 0.042), (0.0045, 0.034), (0.0038, 0.020), (0.0020, 0.005)]
    _add_swept_tube(m, hook_spine, hook_r, mat_slot=0, n_seg=14, cap_ends=True)
    # Rear stake-splitting spike on -Z back
    m.add_box((0.0, 0.34, -0.034), (0.005, 0.022, 0.026), mat_slot=0)
    props.append(_export_prop_glb(
        "war_sapper_fascine_billhook",
        m,
        [
            {"color": "#737a82", "metallic": 0.90, "roughness": 0.30, "relief": "watered_fluted"},
            {"color": "#6a4a2e", "metallic": 0.00, "roughness": 0.58, "relief": "pleated_hakama"},
            {"color": "#b88c3a", "metallic": 0.90, "roughness": 0.26, "relief": "watered_fluted"},
        ],
        {
            "label": "Pioneer Sapper's Heavy Fascine & Stake Billhook",
            "hand": "R", "kind": "axe", "grip": "fist", "blade": [0.13, 0.49],
            "people": "mercenaries", "culture_label": "War Camps & Free Companies", "subset": "Sapper & Siege Tools",
        },
    ))

    # 4. war_chirurgeon_bone_saw_kit — Brass-framed bow amputation saw w/ turned walnut grip
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [
        (-0.12, 0.008), (-0.10, 0.020), (-0.05, 0.015), (0.03, 0.017), (0.075, 0.022), (0.09, 0.014),
    ], n_seg=20, mat_slot=2)
    # Arched brass bow-frame rising along +Y and curving back to tension wing-nut above blade (+Z)
    bow_pts = [
        (0.0, 0.09, -0.006),
        (0.0, 0.14, -0.052),
        (0.0, 0.28, -0.058),
        (0.0, 0.42, -0.048),
        (0.0, 0.46, 0.005),
        (0.0, 0.44, 0.036),
    ]
    _add_swept_tube(m, bow_pts, [(0.008, 0.010)] * len(bow_pts), mat_slot=0, n_seg=12)
    # Steel toothed surgical saw blade tensioned along +Z edge (y = 0.09 .. 0.44)
    m.add_box((0.0, 0.265, 0.030), (0.0018, 0.175, 0.014), mat_slot=1)
    # Brass wing-nut tensioner at tip + rolled crimson-lined leather cautery case strapped beside grip
    m.add_box((0.0, 0.455, 0.036), (0.018, 0.008, 0.008), mat_slot=0)
    _add_lathe_y(m, [(-0.08, 0.022), (0.04, 0.022)], n_seg=14, mat_slot=3, offset=(-0.032, 0.0, -0.018))
    props.append(_export_prop_glb(
        "war_chirurgeon_bone_saw_kit",
        m,
        [
            {"color": "#cba042", "metallic": 0.94, "roughness": 0.20, "relief": "watered_fluted"},
            {"color": "#cfd6de", "metallic": 0.95, "roughness": 0.20, "relief": "watered_fluted"},
            {"color": "#4e3320", "metallic": 0.00, "roughness": 0.52, "relief": "salamander_scute"},
            {"color": "#6e281e", "metallic": 0.00, "roughness": 0.58, "relief": "pleated_hakama"},
        ],
        {
            "label": "Camp Chirurgeon's Brass-Bow Bone Saw & Cautery Roll",
            "hand": "R", "kind": "tool", "grip": "fist",
            "people": "mercenaries", "culture_label": "War Camps & Free Companies", "subset": "Field Triage & Medical",
        },
    ))

    # 5. war_mehter_kettle_drumstick — Curved leather-bound kös war-drum beater w/ brass pommel ring
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.14, 0.022), (-0.11, 0.015), (0.08, 0.014)], n_seg=18, mat_slot=0)
    _add_helical_cord(m, lambda t: (math.cos(t * 22.0) * 0.0155, -0.09 + 0.16 * t, math.sin(t * 22.0) * 0.0155), 26, 0.0028, mat_slot=2, n_seg=7)
    beater_pts = [
        (0.0, 0.08, 0.0),
        (0.0, 0.20, 0.008),
        (0.0, 0.31, 0.032),
        (0.0, 0.39, 0.076),
        (0.0, 0.41, 0.118),
    ]
    _add_swept_tube(m, beater_pts, [(0.014, 0.014), (0.013, 0.013), (0.013, 0.013), (0.016, 0.016), (0.032, 0.032)], mat_slot=0, n_seg=16)
    _add_swept_tube(m, [(0.0, 0.41, 0.105), (0.0, 0.41, 0.142)], [(0.034, 0.034), (0.026, 0.026)], mat_slot=2, n_seg=18)
    _add_swept_tube(m, [(-0.018, -0.155, 0.0), (0.0, -0.172, 0.0), (0.018, -0.155, 0.0)], [(0.0045, 0.0045)] * 3, mat_slot=1, n_seg=8)
    props.append(_export_prop_glb(
        "war_mehter_kettle_drumstick",
        m,
        [
            {"color": "#784e2c", "metallic": 0.00, "roughness": 0.48, "relief": "pleated_hakama"},
            {"color": "#d4a63e", "metallic": 0.93, "roughness": 0.22, "relief": "watered_fluted"},
            {"color": "#8c261e", "metallic": 0.00, "roughness": 0.56, "relief": "salamander_scute"},
        ],
        {
            "label": "Curved Mehter Kös Kettle-Drum Beater",
            "hand": "R", "kind": "blunt", "grip": "fist",
            "people": "mercenaries", "culture_label": "War Camps & Free Companies", "subset": "War-Camp Command & Signals",
        },
    ))

    # 6. war_artillery_powder_ladle — Ash-hafted non-sparking copper cannon-charging scoop & fleece sponge
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [
        (-0.68, 0.038), (-0.54, 0.042), (-0.50, 0.018), (0.64, 0.016), (0.68, 0.024),
    ], n_seg=18, mat_slot=2)
    # Fleece bore-sponge cylinder at butt (-0.68 .. -0.51)
    _add_lathe_y(m, [(-0.69, 0.044), (-0.51, 0.046), (-0.49, 0.022)], n_seg=18, mat_slot=3)
    # Riveted non-sparking hammered-copper half-cylinder powder charging scoop at top (+0.68 .. +1.02)
    _add_lathe_y(m, [(0.66, 0.022), (0.72, 0.038), (0.98, 0.038), (1.03, 0.012)], n_seg=18, mat_slot=0)
    for yr in (0.70, 0.84, 0.96):
        _add_lathe_y(m, [(yr - 0.008, 0.041), (yr + 0.008, 0.041)], n_seg=18, mat_slot=1)
    props.append(_export_prop_glb(
        "war_artillery_powder_ladle",
        m,
        [
            {"color": "#c46838", "metallic": 0.93, "roughness": 0.26, "relief": "watered_fluted"},
            {"color": "#d4a640", "metallic": 0.92, "roughness": 0.22, "relief": "watered_fluted"},
            {"color": "#7c5c3a", "metallic": 0.00, "roughness": 0.58, "relief": "pleated_hakama"},
            {"color": "#ded6c2", "metallic": 0.00, "roughness": 0.84, "relief": "salamander_scute"},
        ],
        {
            "label": "Artillerist's Copper Powder-Charging Ladle & Bore Sponge",
            "hand": "R", "kind": "spear", "grip": "fist",
            "support": [0.0, 0.22, 0.0, 0.0, 0.50, 0.0],
            "people": "mercenaries", "culture_label": "War Camps & Free Companies", "subset": "Sapper & Siege Tools",
        },
    ))

    # 7. Bite_LegionBucellatumHardtack — Linen ration cloth holding scored bucellatum biscuit & cured cheese
    m = gnat.NativePropMesh()
    m.add_box((0.0, -0.012, 0.0), (0.050, 0.005, 0.054), mat_slot=0)
    bite_stages = []
    for st_i, (st_nm, zc) in enumerate([("Bite_0", 0.032), ("Bite_1", 0.002), ("Bite_2", -0.028)]):
        bm = gnat.NativePropMesh()
        bm.add_box((0.0, 0.010, zc), (0.038, 0.012, 0.0135), mat_slot=1)
        bm.add_box((0.0, 0.024, zc), (0.028, 0.006, 0.011), mat_slot=2)
        bite_stages.append((st_nm, bm, (0.0, 0.0, 0.0), {"stage": st_i, "edible": "food"}))
    props.append(_export_prop_glb(
        "Bite_LegionBucellatumHardtack",
        m,
        [
            {"color": "#bfb49c", "metallic": 0.00, "roughness": 0.68, "relief": "pleated_hakama"},
            {"color": "#b88a4e", "metallic": 0.00, "roughness": 0.72, "relief": "salamander_scute"},
            {"color": "#dfc26a", "metallic": 0.00, "roughness": 0.58, "relief": "salamander_scute"},
        ],
        {
            "label": "Twice-Baked Legionary Bucellatum Hardtack & Cured Cheese",
            "hand": "R", "kind": "tool", "grip": "wide",
            "point": [0.032, 0.014, 0.037],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "mercenaries", "culture_label": "War Camps & Free Companies", "subset": "Campaign Rations",
        },
        stage_nodes=bite_stages,
        marker_nodes=[("Bite_Pos", (0.032, 0.014, 0.037), {"socket": "Bite_Pos"})],
    ))

    # 8. Sip_LegionPoscaVinegarCanteen — Bronze-rimmed flattened oak soldier's posca canteen
    m = gnat.NativePropMesh()
    # Flattened drum canteen body centered around palm w/ bronze hoop & neck spout at y = +0.105
    _add_swept_tube(m, [(0.0, 0.0, -0.032), (0.0, 0.0, 0.032)], [(0.082, 0.082), (0.082, 0.082)], mat_slot=0, n_seg=22)
    _add_swept_tube(m, [(0.0, 0.0, -0.035), (0.0, 0.0, 0.035)], [(0.085, 0.085), (0.085, 0.085)], mat_slot=1, n_seg=22, cap_ends=False)
    _add_lathe_y(m, [(0.075, 0.020), (0.104, 0.018), (0.112, 0.022), (0.116, 0.015)], n_seg=18, mat_slot=1)
    sip_stages = []
    for st_i, (st_nm, r_liq) in enumerate([("Sip_0", 0.013), ("Sip_1", 0.010), ("Sip_2", 0.006)]):
        sm_m = gnat.NativePropMesh()
        _add_lathe_y(sm_m, [(0.108, 0.002), (0.114, r_liq)], n_seg=14, mat_slot=2)
        sip_stages.append((st_nm, sm_m, (0.0, 0.0, 0.0), {"stage": st_i, "edible": "drink"}))
    props.append(_export_prop_glb(
        "Sip_LegionPoscaVinegarCanteen",
        m,
        [
            {"color": "#6e4b2c", "metallic": 0.00, "roughness": 0.58, "relief": "pleated_hakama"},
            {"color": "#b4863a", "metallic": 0.90, "roughness": 0.26, "relief": "watered_fluted"},
            {"color": "#8e2c24", "metallic": 0.02, "roughness": 0.12, "relief": "salamander_scute"},
        ],
        {
            "label": "Bronze-Hooped Soldier's Posca Sour-Wine Canteen",
            "hand": "R", "kind": "tool", "grip": "wide", "upright": [0, 1, 0],
            "point": [0.017, 0.112, -0.013],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "people": "mercenaries", "culture_label": "War Camps & Free Companies", "subset": "Campaign Rations",
        },
        stage_nodes=sip_stages,
        marker_nodes=[("Sip_Pos", (0.017, 0.112, -0.013), {"socket": "Sip_Pos"})],
    ))

    return props


def main() -> None:
    t0 = time.perf_counter()
    print("=== Building 8 War-Camps 1K PBR Hand Props & Edibles ===")
    props = build_all_8_props()
    built_ids = [p["id"] for p in props]
    assert built_ids == EXPECTED_8_PROPS, f"Mismatch: {built_ids} != {EXPECTED_8_PROPS}"

    total_bytes = 0
    for idx, rec in enumerate(props, 1):
        glb_path = OUT_PROPS_DIR / f"{rec['id']}.glb"
        assert glb_path.is_file() and glb_path.stat().st_size > 1024, f"Missing/empty GLB: {glb_path}"
        assert_glb_100pct_pbr(glb_path)
        sz = glb_path.stat().st_size
        total_bytes += sz
        print(f"  [{idx}/8] {rec['id'] + '.glb':<40} | {sz / 1024.0:6.1f} KB | 100% 1K PBR OK")

    elapsed = time.perf_counter() - t0
    manifest = {
        "compiler_version": 2,
        "culture": "war_camps",
        "module": "war_camps_props",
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
    with open(MANIFEST_OUT, "w", encoding="utf-8", newline="\n") as fh:
        fh.write(json.dumps(manifest, indent=1) + "\n")
    print(f"[OK] Built 8/8 War-Camps props ({manifest['total_glb_mb']} MB) in {elapsed:.2f}s -> {MANIFEST_OUT}")


if __name__ == "__main__":
    main()
