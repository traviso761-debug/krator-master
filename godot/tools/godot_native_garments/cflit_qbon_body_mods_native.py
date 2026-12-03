#!/usr/bin/env python3
"""Fleet-Born (`cflit_qbon`) Dive-Lineage Body Mods & Skin Detail Builder
(`godot/tools/godot_native_garments/cflit_qbon_body_mods_native.py`).

Builds for BOTH `mpfb_male` and `mpfb_female`:
  1. `mod_cflit_valved_nostrils` (`slot: "mods"`, `group: "nostrils"`, `replaces_head: false`):
     Subtle sculpted diagonal pinniped-like muscular alar nostril valve-folds + smooth hydrodynamic
     supra-orbital dive-brow contour weighted to `Head`, morph-locked to `Human.body` via `_VIDX`
     (`.gshapes.bin`), with 1K PBR skin-compatible shading (`UV2` bevel, `1024x1024` JPEG Q95 Albedo
     & OpenGL Normal + `512x512` 4:4:4 ORM + Lengyel `TANGENT`s).
  2. `skin_cflit_myoglobin_salt` (`slot: "mods"`, `group: "skin_detail"`):
     `1024x1024` MakeHuman-UV `mask_tex` + `1024x1024` micro-normal detail giving subtle plum-indigo
     vermilion/cuticle myoglobin flush, evaporative sea-salt rime along collarbones & deltoids, and
     pressure-collapsible costal-arch sternal shading.

Strict Isolation:
  - Writes ONLY `godot/tools/godot_native_garments/out/cflit_qbon_body_mods_manifest.json` and
    `godot/data/characters/pieces/{mpfb_male,mpfb_female}/{mod_cflit_valved_nostrils,skin_cflit_myoglobin_salt}.{glb,gshapes.bin}`.
  - Does NOT touch `core/charactermodels/`, `peoples.json`, or `merge_native_overlay.py`.
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import copy
import io
import json
import math
import struct
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Optional, Sequence, Tuple

import numpy as np
from PIL import Image, ImageFilter
from scipy.spatial import cKDTree

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
TOOLS_DIR = GODOT_DIR / "tools"
CORE_CHAR_DIR = REPO_ROOT / "core" / "charactermodels"
CHAR_TOOLS = CORE_CHAR_DIR / "tools"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"

for _p in (str(HERE), str(TOOLS_DIR), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import amphibian as AM  # noqa: E402
import compiler as gnat  # noqa: E402
import glbio  # noqa: E402
import make_mpfb as mm  # noqa: E402
import mods  # noqa: E402
import reptile as RP  # noqa: E402
from _trailside_pbr import assert_glb_100pct_pbr  # noqa: E402


def _encode_jpeg_rgb(arr01: np.ndarray, quality: int = 95, subsampling: int = 1) -> Tuple[bytes, str]:
    bio = io.BytesIO()
    im = Image.fromarray(np.rint(np.clip(arr01, 0.0, 1.0) * 255.0).astype(np.uint8), "RGB")
    im.save(bio, "JPEG", quality=quality, subsampling=subsampling, optimize=True)
    return bio.getvalue(), "image/jpeg"


def _joint_delta_fn_from_kit(kit: Dict[str, Any], skel: Dict[str, Any]):
    j_list = skel["joints"]
    t_cnt = len(kit["morph"]["targets"])
    d_arr = np.zeros((t_cnt, len(j_list), 3), dtype=np.float64)
    for t_str, rows in kit["morph"]["morph_joints"].items():
        ti = int(t_str)
        if ti < t_cnt:
            for r in rows:
                if int(r[0]) < len(j_list):
                    d_arr[ti, int(r[0])] = r[1:4]
    for i_f in kit["morph"]["follow"]:
        idx_f = int(i_f)
        if idx_f < len(j_list) and int(j_list[idx_f]["parent"]) >= 0:
            d_arr[:, idx_f] = d_arr[:, int(j_list[idx_f]["parent"])]
    by_name = {j["name"]: idx for idx, j in enumerate(j_list)}
    return (lambda nm: d_arr[:, by_name[nm]]), d_arr


def _ray_hit_barycentric(
    origin: np.ndarray,
    direction: np.ndarray,
    P: np.ndarray,
    T: np.ndarray,
    UV: np.ndarray,
) -> Optional[Tuple[np.ndarray, np.ndarray, np.ndarray]]:
    """Ray-cast `origin + t * direction` (`nearest=True`) against triangle subset `(P, T, UV)`."""
    dir_n = direction / max(float(np.linalg.norm(direction)), 1e-12)
    a, b, c = P[T[:, 0]], P[T[:, 1]], P[T[:, 2]]
    e1, e2 = b - a, c - a
    h = np.cross(dir_n, e2)
    det = (e1 * h).sum(axis=1)
    ok = np.abs(det) > 1e-10
    inv = np.where(ok, 1.0 / np.where(ok, det, 1.0), 0.0)
    s = origin - a
    u_b = (s * h).sum(axis=1) * inv
    q = np.cross(s, e1)
    v_b = (q * dir_n).sum(axis=1) * inv
    t = (e2 * q).sum(axis=1) * inv
    hit = ok & (u_b >= -1e-4) & (v_b >= -1e-4) & (u_b + v_b <= 1.0002) & (t > 0.0)
    if not np.any(hit):
        return None
    hit_idx = np.nonzero(hit)[0]
    k = hit_idx[int(np.argmin(t[hit_idx]))]
    w1, w2 = float(u_b[k]), float(v_b[k])
    w0 = 1.0 - w1 - w2
    tri = T[k]
    p_hit = origin + float(t[k]) * dir_n
    fn = np.cross(P[tri[1]] - P[tri[0]], P[tri[2]] - P[tri[0]])
    fn /= max(float(np.linalg.norm(fn)), 1e-12)
    if float(np.dot(fn, dir_n)) > 0.0:
        fn = -fn
    uv_hit = w0 * UV[tri[0]] + w1 * UV[tri[1]] + w2 * UV[tri[2]]
    return p_hit, fn, uv_hit


def _finalize_mod_glb_with_tangents_and_orm(glb_path: Path) -> None:
    """Add Lengyel `TANGENT`s + `occlusionTexture`, quantize `WEIGHTS_0` (`u8`), and strip `_VIDX`
    after `.gshapes.bin` has been emitted."""
    j, b = glbio.read_glb(glb_path.read_bytes())
    bv_blobs: Dict[int, bytes] = {}
    for idx_bv, bv_meta in enumerate(j["bufferViews"]):
        o = bv_meta.get("byteOffset", 0)
        bv_blobs[idx_bv] = bytes(b[o:o + bv_meta["byteLength"]])

    for mat in j.get("materials", []):
        mat["doubleSided"] = True
        mr_tex = mat.get("pbrMetallicRoughness", {}).get("metallicRoughnessTexture")
        if mr_tex is not None and "occlusionTexture" not in mat:
            mat["occlusionTexture"] = {"index": mr_tex["index"], "strength": 0.90}

    for mesh_obj in j.get("meshes", []):
        for pr in mesh_obj.get("primitives", []):
            at = pr["attributes"]
            at.pop("_VIDX", None)
            P_v = glbio.accessor(j, b, at["POSITION"]).astype(np.float32)
            N_v = glbio.accessor(j, b, at["NORMAL"]).astype(np.float32)
            UV_v = glbio.accessor(j, b, at["TEXCOORD_0"]).astype(np.float32)
            T_v = glbio.accessor(j, b, pr["indices"]).reshape(-1, 3).astype(np.int32)
            tan_v = gnat.compute_lengyel_tangents(P_v, N_v, UV_v, T_v)
            tan_bv = len(j["bufferViews"])
            raw_tan = np.ascontiguousarray(tan_v).tobytes()
            j["bufferViews"].append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw_tan), "target": 34962})
            bv_blobs[tan_bv] = raw_tan
            tan_acc = len(j["accessors"])
            j["accessors"].append({"bufferView": tan_bv, "componentType": 5126, "count": len(tan_v), "type": "VEC4"})
            at["TANGENT"] = tan_acc

            if "WEIGHTS_0" in at:
                w_acc = j["accessors"][at["WEIGHTS_0"]]
                if w_acc.get("componentType") == 5126 and w_acc.get("type") == "VEC4":
                    W_f = glbio.accessor(j, b, at["WEIGHTS_0"]).astype(np.float32)
                    w_sum = np.maximum(W_f.sum(axis=1, keepdims=True), 1e-6)
                    W_i = np.clip(np.rint((W_f / w_sum) * 255.0), 0, 255).astype(np.int32)
                    diff_w = 255 - W_i.sum(axis=1)
                    max_c = np.argmax(W_i, axis=1)
                    W_i[np.arange(len(W_i)), max_c] = np.clip(W_i[np.arange(len(W_i)), max_c] + diff_w, 0, 255)
                    w_acc["componentType"] = 5121
                    w_acc["normalized"] = True
                    w_bv = w_acc["bufferView"]
                    j["bufferViews"][w_bv].pop("byteStride", None)
                    bv_blobs[w_bv] = np.ascontiguousarray(W_i.astype(np.uint8)).tobytes()

    used_accs: List[int] = []
    for m_obj in j.get("meshes", []):
        for p_obj in m_obj.get("primitives", []):
            for acc_i in p_obj.get("attributes", {}).values():
                if acc_i not in used_accs:
                    used_accs.append(acc_i)
            if "indices" in p_obj and p_obj["indices"] not in used_accs:
                used_accs.append(p_obj["indices"])
    for sk_obj in j.get("skins", []):
        if "inverseBindMatrices" in sk_obj and sk_obj["inverseBindMatrices"] not in used_accs:
            used_accs.append(sk_obj["inverseBindMatrices"])

    used_accs.sort()
    acc_map = {old_i: new_i for new_i, old_i in enumerate(used_accs)}
    new_accs = [copy.deepcopy(j["accessors"][old_i]) for old_i in used_accs]
    for m_obj in j.get("meshes", []):
        for p_obj in m_obj.get("primitives", []):
            p_obj["attributes"] = {k: acc_map[v] for k, v in p_obj["attributes"].items()}
            if "indices" in p_obj:
                p_obj["indices"] = acc_map[p_obj["indices"]]
    for sk_obj in j.get("skins", []):
        if "inverseBindMatrices" in sk_obj:
            sk_obj["inverseBindMatrices"] = acc_map[sk_obj["inverseBindMatrices"]]
    j["accessors"] = new_accs

    used_bvs: List[int] = []
    for a_obj in j["accessors"]:
        if "bufferView" in a_obj and a_obj["bufferView"] not in used_bvs:
            used_bvs.append(a_obj["bufferView"])
    for im_obj in j.get("images", []):
        if "bufferView" in im_obj and im_obj["bufferView"] not in used_bvs:
            used_bvs.append(im_obj["bufferView"])
    used_bvs.sort()
    bv_map = {old_b: new_b for new_b, old_b in enumerate(used_bvs)}

    new_bvs, buf_parts, off = [], [], 0
    for old_b in used_bvs:
        bv_c = copy.deepcopy(j["bufferViews"][old_b])
        data = bv_blobs[old_b]
        pad = (-off) % 4
        buf_parts.append(b"\0" * pad)
        off += pad
        bv_c["byteOffset"] = off
        bv_c["byteLength"] = len(data)
        new_bvs.append(bv_c)
        buf_parts.append(data)
        off += len(data)
    for a_obj in j["accessors"]:
        if "bufferView" in a_obj:
            a_obj["bufferView"] = bv_map[a_obj["bufferView"]]
    for im_obj in j["images"]:
        if "bufferView" in im_obj:
            im_obj["bufferView"] = bv_map[im_obj["bufferView"]]
    j["bufferViews"] = new_bvs

    binb = b"".join(buf_parts) + b"\0" * ((-off) % 4)
    j["buffers"] = [{"byteLength": len(binb)}]
    js = json.dumps(j, separators=(",", ":"), allow_nan=False).encode("utf-8")
    js += b" " * ((-len(js)) % 4)
    glb_path.write_bytes(
        struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb))
        + struct.pack("<II", len(js), 0x4E4F534A) + js
        + struct.pack("<II", len(binb), 0x004E4942) + binb
    )


# ===========================================================================================================
# 1. `mod_cflit_valved_nostrils` — Sculpted Muscular Pinniped-Like Alar Valve-Folds & Supra-Orbital Brow
# ===========================================================================================================

def _extract_body_skin_1k_srgb(body: mods.Body) -> np.ndarray:
    raw = body.texture("Human.body", 1024)
    assert raw is not None, "Missing Human.body base texture"
    im = Image.open(io.BytesIO(raw[0])).convert("RGB")
    if im.size != (1024, 1024):
        im = im.resize((1024, 1024), Image.Resampling.LANCZOS)
    return np.asarray(im, dtype=np.float32) / 255.0


def build_valved_nostrils_for_body(
    body: mods.Body,
    body_id: str,
    d_base: np.ndarray,
) -> Dict[str, Any]:
    """Sculpt `mod_cflit_valved_nostrils.{glb,gshapes.bin}` directly conformed & morph-locked to `Human.body`."""
    B = body.prims["Human.body"]
    P = B["POSITION"].astype(np.float64)
    UV = B["TEXCOORD_0"].astype(np.float64)
    T = B["T"]
    H_pos = body.P("Head")
    hj = body.jidx["Head"]

    # Facial triangle subset on the anterior cranium & nose
    rel_p = P - H_pos
    is_face_v = (rel_p[:, 1] > -0.04) & (rel_p[:, 1] < 0.16) & (rel_p[:, 2] > 0.04) & (np.abs(rel_p[:, 0]) < 0.085)
    face_v_idx = np.nonzero(is_face_v)[0]
    face_tree = cKDTree(P[face_v_idx])
    face_t_mask = is_face_v[T].all(axis=1)
    T_face = T[face_t_mask]

    mid_nose = np.nonzero((np.abs(rel_p[:, 0]) < 0.008) & (rel_p[:, 1] > 0.01) & (rel_p[:, 1] < 0.10))[0]
    tip_vi = mid_nose[int(np.argmax(rel_p[mid_nose, 2]))]
    p_tip = P[tip_vi]
    cx_mid = float(p_tip[0])
    y_tip = float(p_tip[1])
    z_tip = float(p_tip[2])

    P_out: List[np.ndarray] = []
    N_out: List[np.ndarray] = []
    UV_out: List[np.ndarray] = []
    UV2_out: List[Tuple[float, float]] = []
    J_out: List[List[int]] = []
    W_out: List[List[float]] = []
    VID_out: List[int] = []
    T_out: List[List[int]] = []

    # Paintable 1K UV crease & cushion masks so the 1K normal, ORM & crease shading align pixel-for-pixel with `UV`
    uv_crease_pts: List[Tuple[float, float, float]] = []
    uv_cushion_pts: List[Tuple[float, float, float]] = []

    def _append_sculpted_strip(
        curve_pts: List[np.ndarray],
        curve_nrms: List[np.ndarray],
        curve_uvs: List[np.ndarray],
        profile_dn: Sequence[Tuple[float, float]],
        crease_row: Optional[int] = None,
    ) -> None:
        n_st = len(curve_pts)
        n_pr = len(profile_dn)
        assert n_st >= 6
        c_arr = np.asarray(curve_pts, dtype=np.float64)
        n_arr = np.asarray(curve_nrms, dtype=np.float64)
        uv_arr = np.asarray(curve_uvs, dtype=np.float64)
        base_idx = len(P_out)

        for i in range(n_st):
            u = i / float(n_st - 1)
            end_taper = math.sin(math.pi * u) ** 0.78
            tang = c_arr[min(i + 1, n_st - 1)] - c_arr[max(i - 1, 0)]
            tang /= max(float(np.linalg.norm(tang)), 1e-12)
            # Perpendicular tangent pointing down-and-medial across the strip
            perp = np.cross(tang, n_arr[i])
            if perp[1] > 0.0:
                perp = -perp
            perp /= max(float(np.linalg.norm(perp)), 1e-12)

            for r_i, (dd, nn) in enumerate(profile_dn):
                v_frac = r_i / float(n_pr - 1)
                eff_nn = -0.00018 + (nn + 0.00018) * end_taper
                pt = c_arr[i] + perp * (dd * (0.45 + 0.55 * end_taper)) + n_arr[i] * eff_nn
                _, q_loc = face_tree.query(pt)
                nb = int(face_v_idx[int(q_loc)])
                # Blend hit UV slightly toward nearest vertex UV so wide strips track MakeHuman skin UVs cleanly
                uv_v = 0.65 * uv_arr[i] + 0.35 * UV[nb]
                P_out.append(pt)
                N_out.append(n_arr[i])
                UV_out.append(uv_v)
                UV2_out.append((2.0 * v_frac - 1.0, 2.0 * u - 1.0))
                J_out.append([hj, 0, 0, 0])
                W_out.append([1.0, 0.0, 0.0, 0.0])
                VID_out.append(int(B["VID"][nb]))

                if crease_row is not None and r_i == crease_row and end_taper > 0.15:
                    uv_crease_pts.append((float(uv_v[0]), float(uv_v[1]), float(end_taper)))
                elif eff_nn > 0.0008:
                    uv_cushion_pts.append((float(uv_v[0]), float(uv_v[1]), float(eff_nn / 0.0025)))

        for i in range(n_st - 1):
            for r_i in range(n_pr - 1):
                a = base_idx + i * n_pr + r_i
                b_i = a + n_pr
                c_i = b_i + 1
                d_i = a + 1
                T_out.append([a, b_i, c_i])
                T_out.append([a, c_i, d_i])

    # A. Diagonal Pinniped-Like Muscular Alar Nostril Valve-Folds (`sx = +1` Left, `sx = -1` Right)
    # Conformed cleanly onto the outer alar wing (clear of eyebrow cards and upper-lip philtrum)
    VALVE_PROF = [
        (-0.0046, -0.00012),
        (-0.0026, 0.00072),
        (-0.0007, 0.00125),
        (0.0007, 0.00095),
        (0.0017, 0.00014),  # Diagonal muscular valve-slit furrow (`crease_row = 4`)
        (0.0029, 0.00048),
        (0.0042, -0.00012),
    ]
    for sx in (1.0, -1.0):
        c_pts, c_nrms, c_uvs = [], [], []
        for i in range(14):
            u = i / 13.0
            # Diagonal pinniped alar sweep along smooth outer alar wing toward dorsal nostril apex
            qx = cx_mid + sx * (0.0158 * (1.0 - u) + 0.0062 * u)
            qy = y_tip - 0.0064 * (1.0 - u) - 0.0006 * u + 0.0014 * math.sin(math.pi * u)
            ray_o = np.array([qx + sx * 0.012, qy + 0.002, z_tip + 0.045], dtype=np.float64)
            ray_d = np.array([-sx * 0.32, -0.02, -1.0], dtype=np.float64)
            hit = _ray_hit_barycentric(ray_o, ray_d, P, T_face, UV)
            if hit is not None:
                c_pts.append(hit[0])
                c_nrms.append(hit[1])
                c_uvs.append(hit[2])
        _append_sculpted_strip(c_pts, c_nrms, c_uvs, VALVE_PROF, crease_row=4)

    Pp = np.asarray(P_out, dtype=np.float64)
    Tt = np.asarray(T_out, dtype=np.int32)
    N_hint = np.asarray(N_out, dtype=np.float64)

    # Smooth vertex normals wound strictly outward along `N_hint`
    fn = np.cross(Pp[Tt[:, 1]] - Pp[Tt[:, 0]], Pp[Tt[:, 2]] - Pp[Tt[:, 0]])
    tri_hint = N_hint[Tt].mean(axis=1)
    flip = (fn * tri_hint).sum(axis=1) < 0.0
    Tt[flip] = Tt[flip][:, ::-1]
    fn[flip] = -fn[flip]
    Nv = np.zeros_like(Pp)
    for k_c in range(3):
        np.add.at(Nv, Tt[:, k_c], fn)
    Nv = 0.72 * (Nv / np.maximum(np.linalg.norm(Nv, axis=1, keepdims=True), 1e-12)) + 0.28 * N_hint
    Nv /= np.maximum(np.linalg.norm(Nv, axis=1, keepdims=True), 1e-12)

    # Synthesize 1K (`1024x1024`) JPEG Q95 skin-matched Albedo + 1K OpenGL Tangent Normal + `512x512` 4:4:4 ORM
    H_tex = W_tex = 1024
    skin_srgb = _extract_body_skin_1k_srgb(body).copy()
    crease_map = np.zeros((H_tex, W_tex), dtype=np.float32)
    cushion_map = np.zeros((H_tex, W_tex), dtype=np.float32)
    for u_c, v_c, w_c in uv_crease_pts:
        px_x = int(np.clip(round(u_c * (W_tex - 1)), 0, W_tex - 1))
        px_y = int(np.clip(round(v_c * (H_tex - 1)), 0, H_tex - 1))
        y0, y1 = max(0, px_y - 3), min(H_tex, px_y + 4)
        x0, x1 = max(0, px_x - 3), min(W_tex, px_x + 4)
        crease_map[y0:y1, x0:x1] = np.maximum(crease_map[y0:y1, x0:x1], w_c)
    for u_c, v_c, w_c in uv_cushion_pts:
        px_x = int(np.clip(round(u_c * (W_tex - 1)), 0, W_tex - 1))
        px_y = int(np.clip(round(v_c * (H_tex - 1)), 0, H_tex - 1))
        y0, y1 = max(0, px_y - 5), min(H_tex, px_y + 6)
        x0, x1 = max(0, px_x - 5), min(W_tex, px_x + 6)
        cushion_map[y0:y1, x0:x1] = np.maximum(cushion_map[y0:y1, x0:x1], w_c)

    crease_blur = np.asarray(
        Image.fromarray(np.rint(crease_map * 255.0).astype(np.uint8), "L").filter(ImageFilter.GaussianBlur(radius=2.6)),
        dtype=np.float32,
    ) / 255.0
    cushion_blur = np.asarray(
        Image.fromarray(np.rint(cushion_map * 255.0).astype(np.uint8), "L").filter(ImageFilter.GaussianBlur(radius=4.5)),
        dtype=np.float32,
    ) / 255.0

    # Subtle neutral cavity shadow inside the diagonal nostril valve-slit only (tints cleanly across Beluga, Boto, Dugong & Humpback skin!)
    plum_mult = np.array([0.76, 0.74, 0.79], dtype=np.float32)
    cr_w = np.clip(crease_blur * 0.65, 0.0, 0.34)[..., None]
    alb_srgb = np.clip(skin_srgb * ((1.0 - cr_w) + cr_w * plum_mult[None, None, :]), 0.0, 1.0)

    yy = (np.arange(H_tex, dtype=np.float32)[:, None] + 0.5) / H_tex
    xx = (np.arange(W_tex, dtype=np.float32)[None, :] + 0.5) / W_tex
    pores = 0.5 + 0.5 * np.sin(2.0 * math.pi * xx * 96.0) * np.cos(2.0 * math.pi * yy * 96.0)
    hgt_1k = np.clip(0.50 + 0.28 * cushion_blur - 0.38 * crease_blur + 0.06 * pores, 0.0, 1.0).astype(np.float32)
    nrm_1k = np.clip(gnat._sobel_height_to_normal(hgt_1k, 2.8) * 0.5 + 0.5, 0.0, 1.0)

    ao_512 = np.clip(1.0 - 0.48 * crease_blur[::2, ::2] + 0.04 * cushion_blur[::2, ::2], 0.45, 1.0).astype(np.float32)
    rgh_512 = np.clip(0.52 - 0.08 * cushion_blur[::2, ::2] + 0.10 * crease_blur[::2, ::2], 0.38, 0.68).astype(np.float32)
    orm_512 = np.dstack([ao_512, rgh_512, np.zeros((512, 512), dtype=np.float32)])

    prim = {
        "material": {"name": "Mod.cflit_valved_nostrils", "rough": 0.52, "metallic": 0.0, "normal_scale": 0.85},
        "image": _encode_jpeg_rgb(alb_srgb, quality=95, subsampling=1),
        "mr": _encode_jpeg_rgb(orm_512, quality=95, subsampling=0),
        "normal": _encode_jpeg_rgb(nrm_1k, quality=95, subsampling=1),
        "P": Pp,
        "N": Nv,
        "UV": np.asarray(UV_out, dtype=np.float32),
        "UV2": np.asarray(UV2_out, dtype=np.float32),
        "J": np.asarray(J_out, dtype=np.uint16),
        "W": np.asarray(W_out, dtype=np.float32),
        "VID": np.asarray(VID_out, dtype=np.int32),
        "T": Tt,
    }

    mod_id = "mod_cflit_valved_nostrils"
    out_dir = GODOT_CHAR_DIR / "pieces" / body_id
    out_dir.mkdir(parents=True, exist_ok=True)
    out_glb = out_dir / f"{mod_id}.glb"
    out_gsh = out_dir / f"{mod_id}.gshapes.bin"
    mods.write_piece(body, str(out_glb), mod_id, [prim])

    # Direct `d_base` morph deltas for every `_VIDX` so nose & brow sliders move the valve folds 1:1
    vid_arr = np.asarray(VID_out, dtype=np.int32)
    max_vid = int(vid_arr.max())
    D_mod = d_base[:, :max_vid + 1, :].astype(np.float32)
    out_gsh.write_bytes(mm.godot_shapes(str(out_glb), lambda _n: mod_id, {"d_" + mod_id: D_mod}))

    _finalize_mod_glb_with_tangents_and_orm(out_glb)
    assert_glb_100pct_pbr(out_glb)

    return {
        "id": mod_id,
        "name": "cFlīt-qBōn Muscular Valved Nostrils & Dive-Brow Contour",
        "slot": "mods",
        "role": "mod",
        "glb": f"pieces/{body_id}/{mod_id}.glb",
        "grants": {"valved_nostrils": True},
        "group": "nostrils",
        "kind": "genetic",
        "replaces_head": False,
        "crease_uv2": True,
        "edge_bevel": 0.0012,
        "mesh_tangents": True,
        "made_by": "godot_native_v2",
        "godot_native": True,
    }


# ===========================================================================================================
# 2. `skin_cflit_myoglobin_salt` — 1K MakeHuman-UV Myoglobin Flush, Sea-Salt Rime & Costal-Arch Sternal Detail
# ===========================================================================================================

def _point_to_segment_dist(pts: np.ndarray, a: np.ndarray, b: np.ndarray) -> np.ndarray:
    ab = b - a
    denom = max(float(np.dot(ab, ab)), 1e-12)
    t = np.clip(((pts - a[None, :]) @ ab) / denom, 0.0, 1.0)
    proj = a[None, :] + t[:, None] * ab[None, :]
    return np.linalg.norm(pts - proj, axis=1)


def _bake_cflit_skin_mask_and_normal_1k(
    body: mods.Body,
    px: int = 1024,
) -> Tuple[Tuple[bytes, str], Tuple[bytes, str], Tuple[bytes, str], Tuple[bytes, str]]:
    """Bake 1K MakeHuman-UV `mask_tex` (PNG RGBA) + 1K `detail_ntex` (JPEG Q95) + 1K Albedo + 512 ORM."""
    S = body.prims["Human.body"]
    P_v = S["POSITION"].astype(np.float64)
    U_v = S["TEXCOORD_0"].astype(np.float64)
    T_v = S["T"]

    fn = np.cross(P_v[T_v[:, 1]] - P_v[T_v[:, 0]], P_v[T_v[:, 2]] - P_v[T_v[:, 0]])
    Nv = np.zeros_like(P_v)
    for c_i in range(3):
        np.add.at(Nv, T_v[:, c_i], fn)
    Nv /= np.maximum(np.linalg.norm(Nv, axis=1, keepdims=True), 1e-12)

    # Exact anatomical proximity fields on `Human.body`:
    # 1) Nail cuticles (`Human.fingernails`, `Human.toenails`) — `Human.lips` is tinted directly in `kchar_figure.gd`
    #    so zero lip-halo bleeds onto surrounding facial skin!
    nail_pts = np.vstack([
        body.prims["Human.fingernails"]["POSITION"].astype(np.float64),
        body.prims["Human.toenails"]["POSITION"].astype(np.float64),
    ])
    nail_tree = cKDTree(nail_pts)
    d_nails, _ = nail_tree.query(P_v)
    vermilion_flush = np.zeros(len(P_v), dtype=np.float64)
    cuticle_flush = np.exp(-((d_nails / 0.0080) ** 2))

    # 2) Pressure-collapsible costal-arch & xiphoid sternal groove
    sp1_y = float(body.P("Spine1")[1])
    sp2_y = float(body.P("Spine2")[1])
    neck_y = float(body.P("Neck")[1])
    xiphoid_y = sp2_y + 0.22 * (neck_y - sp2_y)
    ant_mask = np.clip((Nv[:, 2] - 0.22) / 0.55, 0.0, 1.0)
    abs_x = np.abs(P_v[:, 0])

    # Midline sternal furrow from xiphoid up to manubrium
    y_stern_span = np.clip(1.0 - np.abs(P_v[:, 1] - (0.5 * (xiphoid_y + neck_y - 0.05))) / max(0.5 * (neck_y - xiphoid_y), 0.06), 0.0, 1.0)
    sternal_furrow = np.exp(-((abs_x / 0.018) ** 2)) * y_stern_span * ant_mask

    # Inverted-V collapsible subcostal arch (`y = xiphoid_y - 1.15 * (|x| - 0.012)`) + 3 lower rib intercostals
    y_costal = xiphoid_y - 1.12 * np.maximum(abs_x - 0.012, 0.0)
    in_costal_x = np.clip((abs_x - 0.010) / 0.020, 0.0, 1.0) * np.clip((0.125 - abs_x) / 0.030, 0.0, 1.0)
    costal_arch = np.exp(-(((P_v[:, 1] - y_costal) / 0.014) ** 2)) * in_costal_x * ant_mask
    intercostals = np.zeros(len(P_v), dtype=np.float64)
    for rib_k in range(3):
        y_rib = xiphoid_y + (0.026 + 0.032 * rib_k) - 0.42 * abs_x
        in_rib_x = np.clip((abs_x - 0.022) / 0.020, 0.0, 1.0) * np.clip((0.135 - abs_x) / 0.030, 0.0, 1.0)
        intercostals = np.maximum(intercostals, 0.65 * np.exp(-(((P_v[:, 1] - y_rib) / 0.0085) ** 2)) * in_rib_x * ant_mask)

    myo_v = np.clip(0.95 * vermilion_flush + 0.85 * cuticle_flush + 0.58 * costal_arch + 0.48 * sternal_furrow + 0.42 * intercostals, 0.0, 1.0)
    costal_relief_v = np.clip(-0.75 * costal_arch - 0.55 * sternal_furrow - 0.45 * intercostals, -1.0, 0.0)

    # 3) Collarbone (clavicle) & upper-deltoid sea-salt rime envelope
    l_sh = body.P("LeftShoulder")
    l_arm = body.P("LeftArm")
    clav_med_l = np.array([0.020, neck_y - 0.048, l_sh[2] + 0.055], dtype=np.float64)
    clav_lat_l = np.array([abs(float(l_arm[0])) * 0.90, float(l_arm[1]) + 0.028, float(l_arm[2]) + 0.025], dtype=np.float64)
    clav_med_r = clav_med_l * np.array([-1.0, 1.0, 1.0])
    clav_lat_r = clav_lat_l * np.array([-1.0, 1.0, 1.0])
    d_clav = np.minimum(_point_to_segment_dist(P_v, clav_med_l, clav_lat_l), _point_to_segment_dist(P_v, clav_med_r, clav_lat_r))
    clav_band = np.exp(-((d_clav / 0.026) ** 2)) * np.clip(Nv[:, 1] * 0.55 + Nv[:, 2] * 0.65, 0.0, 1.0)

    delt_c_l = np.array([abs(float(l_arm[0])) * 1.06, float(l_arm[1]) - 0.022, float(l_arm[2])], dtype=np.float64)
    delt_c_r = delt_c_l * np.array([-1.0, 1.0, 1.0])
    d_delt = np.minimum(np.linalg.norm(P_v - delt_c_l[None, :], axis=1), np.linalg.norm(P_v - delt_c_r[None, :], axis=1))
    delt_band = np.exp(-((d_delt / 0.052) ** 2)) * np.clip(Nv[:, 1] * 0.55 + np.abs(Nv[:, 0]) * 0.60, 0.0, 1.0)
    salt_env_v = np.clip(np.maximum(clav_band, 0.88 * delt_band), 0.0, 1.0)

    # Rasterize 3D positions & anatomical weights onto `1024x1024` MakeHuman UV atlas
    acc_pos = np.zeros((px, px, 3), dtype=np.float64)
    acc_myo = np.zeros((px, px), dtype=np.float64)
    acc_salt = np.zeros((px, px), dtype=np.float64)
    acc_rel = np.zeros((px, px), dtype=np.float64)
    have = np.zeros((px, px), dtype=bool)
    UVp = U_v * px - 0.5

    for t in T_v:
        a, b_p, c = UVp[t]
        lo = np.clip(np.floor(np.minimum(np.minimum(a, b_p), c)).astype(np.int32), 0, px - 1)
        hi = np.clip(np.ceil(np.maximum(np.maximum(a, b_p), c)).astype(np.int32), 0, px - 1)
        if (hi < lo).any():
            continue
        X, Y = np.meshgrid(np.arange(lo[0], hi[0] + 1), np.arange(lo[1], hi[1] + 1))
        Q = np.stack([X.ravel(), Y.ravel()], axis=1).astype(np.float64)
        v0, v1, v2 = b_p - a, c - a, Q - a
        den = v0[0] * v1[1] - v1[0] * v0[1]
        if abs(den) < 1e-12:
            continue
        w1 = (v2[:, 0] * v1[1] - v1[0] * v2[:, 1]) / den
        w2 = (v0[0] * v2[:, 1] - v2[:, 0] * v0[1]) / den
        w0 = 1.0 - w1 - w2
        ins = (w0 >= -0.025) & (w1 >= -0.025) & (w2 >= -0.025)
        if not ins.any():
            continue
        W_b = np.stack([w0, w1, w2], axis=1)[ins]
        q = Q[ins].astype(np.int32)
        acc_pos[q[:, 1], q[:, 0]] = W_b @ P_v[t]
        acc_myo[q[:, 1], q[:, 0]] = W_b @ myo_v[t]
        acc_salt[q[:, 1], q[:, 0]] = W_b @ salt_env_v[t]
        acc_rel[q[:, 1], q[:, 0]] = W_b @ costal_relief_v[t]
        have[q[:, 1], q[:, 0]] = True

    ii = np.nonzero(have)
    pts_3d = acc_pos[ii]

    # Multi-scale 3D Worley & crystalline tide-line noise for evaporative sea-salt rime
    f1_s, f2_s = AM.worley(pts_3d, 0.022, 131)
    f1_f, f2_f = AM.worley(pts_3d, 0.009, 137)
    n_rime = 0.55 * RP._noise(pts_3d, 0.030, 149) + 0.45 * RP._noise(pts_3d, 0.011, 157)
    salt_lace = np.clip(1.0 - ((f2_s - f1_s) / 0.34), 0.0, 1.0) * 0.65 + np.clip(1.0 - (f1_f / 0.42), 0.0, 1.0) * 0.35
    salt_lace = np.clip(salt_lace * (0.45 + 0.85 * n_rime), 0.0, 1.0)

    F = np.zeros((px, px, 4), dtype=np.float32)
    F[..., 2] = 0.22  # Baseline `pm.b = 0.22 < 0.54` -> `m = 0.0` (100% pure natural skin outside target zones!)
    # `kind = 'marble'`, `amount = 0.42` -> `smoothstep(0.54, 0.62, pm.b)`:
    # Map `acc_myo` (`0..1`) smoothly across `0.50..0.608` so vermilion/cuticles/costal-arch blend `c2` subtly!
    myo_px = np.clip(acc_myo[ii], 0.0, 1.0)
    b_val = np.where(myo_px > 0.02, 0.525 + 0.088 * (myo_px ** 0.85) + 0.012 * (n_rime - 0.5), 0.22)
    a_val = np.clip(acc_salt[ii], 0.0, 1.0) * (0.08 + 0.28 * salt_lace)
    a_val = np.clip(a_val, 0.0, 0.32)

    F[ii[0], ii[1], 0] = np.clip(f1_s, 0.0, 1.0)
    F[ii[0], ii[1], 1] = np.clip(salt_lace, 0.0, 1.0)
    F[ii[0], ii[1], 2] = np.clip(b_val, 0.0, 1.0)
    F[ii[0], ii[1], 3] = a_val

    hgt_uv = np.full((px, px), 0.50, dtype=np.float32)
    hgt_uv[ii[0], ii[1]] = np.clip(0.50 + 0.28 * acc_rel[ii] + 0.32 * a_val, 0.05, 0.95)

    # Dilate 8 texels past UV island seams
    have_h = have.copy()
    for _ in range(8):
        grow = ~have
        for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)):
            src_m = np.roll(np.roll(have, dy, 0), dx, 1) & grow
            F[src_m] = np.roll(np.roll(F, dy, 0), dx, 1)[src_m]
            hgt_uv[src_m] = np.roll(np.roll(hgt_uv, dy, 0), dx, 1)[src_m]
            have = have | src_m
            grow = ~have
    _ = have_h

    # Fine micro-pore + crystalline salt-rime & costal-arch sternal normal map (`1024x1024` JPEG Q95)
    yy = (np.arange(px, dtype=np.float32)[:, None] + 0.5) / px
    xx = (np.arange(px, dtype=np.float32)[None, :] + 0.5) / px
    micro_pore = 0.035 * np.sin(2.0 * math.pi * xx * 128.0) * np.cos(2.0 * math.pi * yy * 128.0)
    hgt_smooth = np.asarray(
        Image.fromarray(np.rint(hgt_uv * 255.0).astype(np.uint8), "L").filter(ImageFilter.GaussianBlur(radius=1.2)),
        dtype=np.float32,
    ) / 255.0
    nrm_uv = np.clip(gnat._sobel_height_to_normal(hgt_smooth + micro_pore, 2.6) * 0.5 + 0.5, 0.0, 1.0)

    alb_det = np.full((px, px, 3), 0.82, dtype=np.float32)
    orm_512 = np.dstack([
        np.clip(0.88 + 0.12 * hgt_smooth[::2, ::2], 0.65, 1.0).astype(np.float32),
        np.clip(0.54 + 0.18 * F[::2, ::2, 3], 0.42, 0.78).astype(np.float32),
        np.zeros((512, 512), dtype=np.float32),
    ])

    bio_mask = io.BytesIO()
    im_rgba = Image.fromarray(np.rint(np.clip(F, 0.0, 1.0) * 255.0).astype(np.uint8), "RGBA")
    im_rgba = im_rgba.filter(ImageFilter.GaussianBlur(radius=1.25))
    q_arr = (np.rint(np.asarray(im_rgba, dtype=np.float32) / 8.0) * 8.0).clip(0.0, 255.0).astype(np.uint8)
    Image.fromarray(q_arr, "RGBA").save(bio_mask, "PNG", optimize=True, compress_level=9)

    return (
        (bio_mask.getvalue(), "image/png"),
        _encode_jpeg_rgb(alb_det, quality=95, subsampling=1),
        _encode_jpeg_rgb(orm_512, quality=95, subsampling=0),
        _encode_jpeg_rgb(nrm_uv, quality=95, subsampling=1),
    )


def build_myoglobin_salt_skin_for_body(
    body: mods.Body,
    body_id: str,
    d_base: np.ndarray,
    d_joint,
    s_hips: np.ndarray,
) -> Dict[str, Any]:
    """Build `skin_cflit_myoglobin_salt.{glb,gshapes.bin}` (`slot: 'mods'`, `group: 'skin_detail'`)."""
    skin_id = "skin_cflit_myoglobin_salt"
    det_mat_nm = "Skin.cflit_myoglobin_detail"
    mask_mat_nm = "Skin.cflit_myoglobin_mask"

    H_pos = body.P("Head")
    hj = body.jidx["Head"]
    rec = mods.Recipe()
    det_m = mods._Smooth(rec)
    msk_m = mods._Smooth(rec)
    for uv_pt in ((0.0, 0.0), (1.0, 0.0), (0.0, 1.0)):
        det_m.v(H_pos, uv_pt, [(hj, 1.0)], RP.RIGID)
        msk_m.v(H_pos, uv_pt, [(hj, 1.0)], RP.RIGID)
    det_m.T = [[0, 1, 2]]
    msk_m.T = [[0, 1, 2]]

    mask_png, alb_jpg, orm_jpg, nrm_jpg = _bake_cflit_skin_mask_and_normal_1k(body, px=1024)

    p_det = det_m.prim({"name": det_mat_nm, "normal_scale": 0.72}, alb_jpg)
    p_det.update({"mr": orm_jpg, "normal": nrm_jpg, "UV2": np.zeros((3, 2), dtype=np.float32)})

    p_msk = msk_m.prim({"name": mask_mat_nm}, mask_png)
    p_msk.update({"mr": orm_jpg, "normal": nrm_jpg, "UV2": np.zeros((3, 2), dtype=np.float32)})

    out_dir = GODOT_CHAR_DIR / "pieces" / body_id
    out_dir.mkdir(parents=True, exist_ok=True)
    out_glb = out_dir / f"{skin_id}.glb"
    out_gsh = out_dir / f"{skin_id}.gshapes.bin"
    mods.write_piece(body, str(out_glb), skin_id, [p_det, p_msk])

    D_sk = rec.deltas(d_base, d_joint, s_hips)
    out_gsh.write_bytes(mm.godot_shapes(str(out_glb), lambda _n: skin_id, {"d_" + skin_id: D_sk}))
    _finalize_mod_glb_with_tangents_and_orm(out_glb)
    # `Skin.cflit_myoglobin_mask` intentionally carries an RGBA PNG (`\x89PNG`) for `pm.a` sea-salt rime in `kchar_skin.gdshader`
    j_chk, _ = glbio.read_glb(out_glb.read_bytes())
    for pr_chk in j_chk["meshes"][0]["primitives"]:
        assert "TEXCOORD_0" in pr_chk["attributes"] and "TANGENT" in pr_chk["attributes"]
    assert len(j_chk["materials"]) == 2 and "normalTexture" in j_chk["materials"][0] and "metallicRoughnessTexture" in j_chk["materials"][0]["pbrMetallicRoughness"]

    return {
        "id": skin_id,
        "name": "cFlīt-qBōn Myoglobin Flush, Sea-Salt Rime & Collapsible Costal-Arch Shading",
        "slot": "mods",
        "role": "mod",
        "glb": f"pieces/{body_id}/{skin_id}.glb",
        "group": "skin_detail",
        "kind": "genetic",
        "skin_detail": {
            "material": det_mat_nm,
            "repeat": 0.0,
            "nscale": 0.72,
            "mask": mask_mat_nm,
        },
        "pattern": {
            "skin2": "#3e2248",
            "skin3": "#dce2ea",
            "kind": "marble",
            "amount": 0.42,
        },
        "made_by": "godot_native_v2",
        "godot_native": True,
    }


def main() -> None:
    t0 = time.perf_counter()
    male_items: List[Dict[str, Any]] = []
    female_items: List[Dict[str, Any]] = []

    for body_id, dst_list in (("mpfb_male", male_items), ("mpfb_female", female_items)):
        base_glb = GODOT_CHAR_DIR / "pieces" / body_id / "base.glb"
        base_morph = CORE_CHAR_DIR / "pieces" / body_id / "base.morph.bin"
        kit_doc = json.loads((GODOT_CHAR_DIR / body_id / "kit.json").read_text(encoding="utf-8"))
        skel_doc = json.loads((GODOT_CHAR_DIR / body_id / "skeleton.json").read_text(encoding="utf-8"))

        body = mods.Body(str(base_glb))
        n_targets = len(kit_doc["morph"]["targets"])
        ents_base = mm.unpack_morphs(base_morph.read_bytes())
        d_base = mm.dense_morphs(next(e for e in ents_base if "Human.body" in e[0]), n_targets)
        d_joint, _ = _joint_delta_fn_from_kit(kit_doc, skel_doc)
        s_hips = d_joint("Hips")[:, 1] / max(float(body.P("Hips")[1]), 0.1)

        it_nostrils = build_valved_nostrils_for_body(body, body_id, d_base)
        it_skin = build_myoglobin_salt_skin_for_body(body, body_id, d_base, d_joint, s_hips)
        dst_list.extend([it_nostrils, it_skin])
        print(f"  [{body_id}] Built {it_nostrils['id']} + {it_skin['id']}")

    elapsed = time.perf_counter() - t0
    gnat.write_culture_manifest(
        culture_id="cflit_qbon",
        people_entry=None,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=elapsed,
        manifest_stem="cflit_qbon_body_mods",
    )


if __name__ == "__main__":
    main()
