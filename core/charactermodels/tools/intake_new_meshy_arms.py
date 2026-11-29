#!/usr/bin/env python3
"""Additive, non-destructive intake pipeline for the 25 new 2026-11-29 Meshy arms & shields
from Downloads (iziz_talia_*, voth_drum_*, voth_elegant_*).

Writes ONLY:
  - pieces/props/msh_{iziz_talia,voth_drum,voth_elegant}_*.glb
  - dist/thumbs/props/msh_{iziz_talia,voth_drum,voth_elegant}_*.png (256x256 RGBA)
  - tools/garments/cultures/new_meshy_props_manifest.json
  - Contact sheet PNG for visual verification

Does NOT modify data/props.json, kit.json, peoples.json, src/*, dist/*.html, or build outputs.
"""
import io
import json
import math
import os
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(HERE, 'tools'))
import glbio
from import_arms import (
    rot_x,
    rot_y,
    rot_z,
    submesh,
    connected_components_tris,
    make_handle_strap_mesh,
    orient_and_place,
    write_prop_glb,
)

DL = r'C:\Users\travi\Downloads'
OUT_PROPS = os.path.join(HERE, 'pieces', 'props')
OUT_THUMBS = os.path.join(HERE, 'dist', 'thumbs', 'props')
OUT_MANIFEST = os.path.join(HERE, 'tools', 'garments', 'cultures', 'new_meshy_props_manifest.json')
CONTACT_SHEET = r'C:\Users\travi\.gemini\antigravity\brain\90fc1231-0f9f-4770-9ae3-2ed1dc1add67\scratch\new_meshy_arms_contact_sheet.png'


# Exact 25 unique 2026-11-29 Meshy GLBs:
# (filename, pid, label, kind, length, people, culture_label, subset, sheath_id, for_weapon, post_rot_deg)
NEW_MESHY_ITEMS = [
    # 1. Iziz Talia (9 items)
    ('Meshy_AI_iziz_talia_scutum_20261129_texture_remesh_tri.glb',
     'msh_iziz_talia_scutum', 'Iziz Talia Scutum', 'shield', 1.02,
     'izani', 'Izani (Talia March)', 'Talia Highland Legion', None, None, None),
    ('Meshy_AI_iziz_talia_oval_shield_20261129_texture_remesh_tri.glb',
     'msh_iziz_talia_oval_shield', 'Iziz Talia Oval Shield', 'shield', 0.92,
     'izani', 'Izani (Talia March)', 'Talia Highland Legion', None, None, None),
    ('Meshy_AI_iziz_talia_clipeus_20261129_texture_remesh_tri.glb',
     'msh_iziz_talia_clipeus', 'Iziz Talia Clipeus', 'shield', 0.86,
     'izani', 'Izani (Talia March)', 'Talia Highland Legion', None, None, None),
    ('Meshy_AI_iziz_talia_buckler_20261129_texture_remesh_tri.glb',
     'msh_iziz_talia_buckler', 'Iziz Talia Buckler', 'shield', 0.62,
     'izani', 'Izani (Talia March)', 'Talia Highland Legion', None, None, None),
    ('Meshy_AI_iziz_talia_baton_20261129_texture_remesh_tri.glb',
     'msh_iziz_talia_baton', 'Iziz Talia Baton', 'mace', 0.78,
     'izani', 'Izani (Talia March)', 'Talia Highland Legion', None, None, None),
    ('Meshy_AI_iziz_talia_pugio_20261129_texture_remesh_tri.glb',
     'msh_iziz_talia_pugio', 'Iziz Talia Pugio', 'dagger', 0.46,
     'izani', 'Izani (Talia March)', 'Talia Highland Legion', 'msh_iziz_talia_pugio_scabbard', None, None),
    ('Meshy_AI_iziz_talia_pugio_scabbard_20261129_texture_remesh_tri.glb',
     'msh_iziz_talia_pugio_scabbard', 'Iziz Talia Pugio Scabbard', 'sheath', 0.40,
     'izani', 'Izani (Talia March)', 'Talia Highland Legion', None, 'msh_iziz_talia_pugio', None),
    ('Meshy_AI_iziz_talia_spatha_scabbard_20261129_texture_remesh_tri.glb',
     'msh_iziz_talia_spatha_scabbard', 'Iziz Talia Spatha Scabbard', 'sheath', 0.82,
     'izani', 'Izani (Talia March)', 'Talia Highland Legion', None, None, None),
    ('Meshy_AI_iziz_talia_pilum_20261129_texture_remesh_tri.glb',
     'msh_iziz_talia_pilum', 'Iziz Talia Pilum', 'spear', 1.95,
     'izani', 'Izani (Talia March)', 'Talia Highland Legion', None, None, None),

    # 2. Voth Drum (7 items)
    ('Meshy_AI_voth_drum_rail_sword_base_20261129_image-to-3d-texture.glb',
     'msh_voth_drum_rail_sword', 'Voth Drum Rail Sword', 'sword', 0.98,
     'voth_arcologies', 'Drum & Torus Arcologies', 'Drum Scrap-Vothic Arms', 'msh_voth_drum_rail_sword_scabbard', None, None),
    ('Meshy_AI_voth_drum_rail_sword_scabbard_base_20261129_image-to-3d-texture.glb',
     'msh_voth_drum_rail_sword_scabbard', 'Voth Drum Rail Sword Scabbard', 'sheath', 0.82,
     'voth_arcologies', 'Drum & Torus Arcologies', 'Drum Scrap-Vothic Arms', None, 'msh_voth_drum_rail_sword', None),
    ('Meshy_AI_voth_drum_barrel_shield_20261129_texture_remesh_tri.glb',
     'msh_voth_drum_barrel_shield', 'Voth Drum Barrel Shield', 'shield', 0.90,
     'voth_arcologies', 'Drum & Torus Arcologies', 'Drum Scrap-Vothic Arms', None, None, None),
    ('Meshy_AI_voth_drum_panel_shield_20261129_texture_remesh_tri.glb',
     'msh_voth_drum_panel_shield', 'Voth Drum Panel Shield', 'shield', 0.92,
     'voth_arcologies', 'Drum & Torus Arcologies', 'Drum Scrap-Vothic Arms', None, None, None),
    ('Meshy_AI_voth_drum_tower_panel_shield_20261129_texture_remesh_tri.glb',
     'msh_voth_drum_tower_panel_shield', 'Voth Drum Tower Panel Shield', 'shield', 1.06,
     'voth_arcologies', 'Drum & Torus Arcologies', 'Drum Scrap-Vothic Arms', None, None, None),
    ('Meshy_AI_voth_drum_door_shield_20261129_texture_remesh_tri.glb',
     'msh_voth_drum_door_shield', 'Voth Drum Door Shield', 'shield', 1.04,
     'voth_arcologies', 'Drum & Torus Arcologies', 'Drum Scrap-Vothic Arms', None, None, None),
    ('Meshy_AI_voth_drum_hubcap_shield_20261129_texture_remesh_tri.glb',
     'msh_voth_drum_hubcap_shield', 'Voth Drum Hubcap Shield', 'shield', 0.74,
     'voth_arcologies', 'Drum & Torus Arcologies', 'Drum Scrap-Vothic Arms', None, None, None),

    # 3. Voth Elegant (9 items)
    ('Meshy_AI_voth_elegant_kilij_20261129_texture_remesh_tri.glb',
     'msh_voth_elegant_kilij', 'Voth Elegant Kilij', 'scimitar', 0.96,
     'chichani', 'Chichani (Voth)', 'Vothic Court Panoply', 'msh_voth_elegant_kilij_scabbard', None, None),
    ('Meshy_AI_voth_elegant_kilij_scabbard_20261129_texture_remesh_tri.glb',
     'msh_voth_elegant_kilij_scabbard', 'Voth Elegant Kilij Scabbard', 'sheath', 0.80,
     'chichani', 'Chichani (Voth)', 'Vothic Court Panoply', None, 'msh_voth_elegant_kilij', None),
    ('Meshy_AI_voth_elegant_sword_base_20261129_image-to-3d-texture.glb',
     'msh_voth_elegant_sword', 'Voth Elegant Sword', 'sword', 0.98,
     'chichani', 'Chichani (Voth)', 'Vothic Court Panoply', 'msh_voth_elegant_sword_scabbard', None, None),
    ('Meshy_AI_voth_elegant_sword_scabbard_base_20261129_image-to-3d-texture.glb',
     'msh_voth_elegant_sword_scabbard', 'Voth Elegant Sword Scabbard', 'sheath', 0.82,
     'chichani', 'Chichani (Voth)', 'Vothic Court Panoply', None, 'msh_voth_elegant_sword', None),
    ('Meshy_AI_voth_elegant_spear_base_20261129_image-to-3d-texture.glb',
     'msh_voth_elegant_spear', 'Voth Elegant Spear', 'spear', 1.98,
     'chichani', 'Chichani (Voth)', 'Vothic Court Panoply', None, None, None),
    ('Meshy_AI_voth_elegant_composite_bow_base_20261129_image-to-3d-texture.glb',
     'msh_voth_elegant_composite_bow', 'Voth Elegant Composite Bow', 'bow', 1.44,
     'chichani', 'Chichani (Voth)', 'Vothic Court Panoply', None, None, None),
    ('Meshy_AI_voth_elegant_rectangu_1129112415_texture.glb',
     'msh_voth_elegant_rectangular_shield', 'Voth Elegant Rectangular Shield', 'shield', 0.96,
     'chichani', 'Chichani (Voth)', 'Vothic Court Panoply', None, None, None),
    ('voth_elegant_oval_shi.glb',
     'msh_voth_elegant_oval_shield', 'Voth Elegant Oval Shield', 'shield', 0.92,
     'chichani', 'Chichani (Voth)', 'Vothic Court Panoply', None, None, None),
    ('voth_elegant_kalkan.glb',
     'msh_voth_elegant_kalkan', 'Voth Elegant Kalkan', 'shield', 0.78,
     'chichani', 'Chichani (Voth)', 'Vothic Court Panoply', None, None, None),
]


def encode_textures_hq(rig):
    """Encode PBR textures cleanly from Meshy source GLB."""
    src = rig.material
    pbr = src.get('pbrMetallicRoughness', {})
    blobs = {}

    def enc(ti, px, q=86):
        img = glbio.image(rig, ti).convert('RGB')
        if max(img.size) > px:
            img = img.resize((px, px), Image.LANCZOS)
        out = io.BytesIO()
        img.save(out, 'JPEG', quality=q)
        return out.getvalue(), img

    base_img = None
    if 'baseColorTexture' in pbr:
        blobs['base'], base_img = enc(pbr['baseColorTexture']['index'], 1024, 86)
    if 'metallicRoughnessTexture' in pbr:
        blobs['mr'], _ = enc(pbr['metallicRoughnessTexture']['index'], 512, 85)
    if 'normalTexture' in src:
        blobs['nrm'], _ = enc(src['normalTexture']['index'], 512, 85)
    blobs['metallicFactor'] = pbr.get('metallicFactor', 1.0)
    blobs['roughnessFactor'] = pbr.get('roughnessFactor', 1.0)
    blobs['baseColorFactor'] = pbr.get('baseColorFactor', [0.8, 0.8, 0.8, 1.0])
    blobs['base_pil'] = base_img
    return blobs


def decimate_adaptive_uv(pos, nrm, uv, tri, target_tris=4200):
    """Adaptive UV-preserving vertex-clustering decimator that handles elongated high-poly Meshy _base_ meshes
    (145k-500k tris) without collapsing thin spear shafts or sword edges."""
    if len(tri) <= target_tris:
        return pos, nrm, uv, tri

    p_min = pos.min(axis=0)
    exts = np.ptp(pos, axis=0)
    span = float(np.max(exts))
    # Estimate surface area scale from sorted bounding box extents (long * mid + long * thin)
    s_exts = np.sort(exts)
    approx_area = max(1e-6, 2.0 * (s_exts[2] * s_exts[1] + s_exts[2] * s_exts[0] + s_exts[1] * s_exts[0]))
    cell_lo = span / 950.0
    cell_hi = span / 18.0
    cell_size = float(np.clip(math.sqrt(approx_area / float(target_tris * 0.9)), cell_lo, cell_hi))

    best = None
    best_err = 1e18

    for _ in range(10):
        q = np.floor((pos - p_min) / cell_size).astype(np.int64)
        q = np.clip(q, 0, 1020)
        uv_bin = np.floor(np.clip(uv, 0.0, 1.0) * 31.0).astype(np.int64)
        key = ((q[:, 0] * 1024 + q[:, 1]) * 1024 + q[:, 2]) * 1024 + (uv_bin[:, 0] * 32 + uv_bin[:, 1])
        u_keys, first_v, inv = np.unique(key, return_index=True, return_inverse=True)
        n_c = len(u_keys)
        counts = np.maximum(np.bincount(inv, minlength=n_c), 1)
        c_nrm = np.column_stack([np.bincount(inv, nrm[:, k], minlength=n_c) / counts for k in range(3)])
        c_nrm /= np.maximum(np.linalg.norm(c_nrm, axis=1, keepdims=True), 1e-9)
        c_uv = np.column_stack([np.bincount(inv, uv[:, k], minlength=n_c) / counts for k in range(2)]).astype(np.float32)

        q_key = (q[:, 0] * 1024 + q[:, 1]) * 1024 + q[:, 2]
        _, q_inv = np.unique(q_key, return_inverse=True)
        q_counts = np.maximum(np.bincount(q_inv), 1)
        q_pos = np.column_stack([np.bincount(q_inv, pos[:, k]) / q_counts for k in range(3)])
        c_pos = q_pos[q_inv[first_v]]

        tc = inv[tri]
        tq = q_inv[tri]
        non_deg = (tq[:, 0] != tq[:, 1]) & (tq[:, 1] != tq[:, 2]) & (tq[:, 2] != tq[:, 0])
        tc_nd = tc[non_deg]
        tq_nd = np.sort(tq[non_deg], axis=1)
        _, u_t = np.unique(tq_nd, axis=0, return_index=True)
        final_tri = tc_nd[np.sort(u_t)]
        n_t = len(final_tri)

        err = abs(n_t - target_tris)
        if n_t >= 400 and err < best_err:
            best_err = err
            best = (c_pos, c_nrm, c_uv, final_tri)

        if int(target_tris * 0.78) <= n_t <= int(target_tris * 1.25):
            best = (c_pos, c_nrm, c_uv, final_tri)
            break
        if n_t > target_tris:
            cell_lo = cell_size
            cell_size = 0.5 * (cell_size + cell_hi) if cell_hi < span / 19.0 else min(cell_hi, cell_size * math.sqrt(n_t / float(target_tris)))
        else:
            cell_hi = cell_size
            cell_size = max(cell_lo, cell_size * max(0.55, math.sqrt(max(n_t, 50) / float(target_tris))))

    c_pos, c_nrm, c_uv, final_tri = best
    used_c, final_tri = np.unique(final_tri, return_inverse=True)
    final_tri = final_tri.reshape(-1, 3)
    return c_pos[used_c], c_nrm[used_c], c_uv[used_c], final_tri


def orient_shield_upright(P, N, UV, T, length, extra_rx_deg=0.0):
    """Orient standalone Meshy shield so front face (+Z in Meshy) faces -X (outward from LeftHand forearm),
    Meshy +Y (world up) maps to -Y in LeftHand grip frame (which stands upright in world space), and add rear handle if thin."""
    P = P.copy()
    N = N.copy()
    P -= 0.5 * (P.min(0) + P.max(0))

    # In Meshy raw GLB, Z is thin axis with front artwork on +Z, and +Y is world UP.
    exts = [np.ptp(P[:, 0]), np.ptp(P[:, 1]), np.ptp(P[:, 2])]
    thin = int(np.argmin(exts))
    if thin == 2:
        R = rot_y(-90)  # +Z (front) -> -X, +Y (up) -> +Y, +X (right) -> +Z
        P = P @ R.T
        N = N @ R.T
    elif thin == 1:
        R = rot_z(-90)
        P = P @ R.T
        N = N @ R.T

    if abs(extra_rx_deg) > 1e-3:
        Rx_extra = rot_x(extra_rx_deg)
        P = P @ Rx_extra.T
        N = N @ Rx_extra.T

    # Verify front normals point predominantly toward -X (outward); if Meshy exported front on -Z, flip 180 around Y
    nx_neg = int((N[:, 0] < -0.25).sum())
    nx_pos = int((N[:, 0] > 0.25).sum())
    if nx_pos > nx_neg * 1.25:
        Ry180 = rot_y(180)
        P = P @ Ry180.T
        N = N @ Ry180.T

    span = max(1e-4, max(np.ptp(P[:, 1]), np.ptp(P[:, 2])))
    P *= length / span
    board_back = float(np.percentile(P[:, 0], 88))
    if np.ptp(P[:, 0]) < 0.14 * length:
        Ph, Nh, UVh, Th = make_handle_strap_mesh(np.ptp(P[:, 1]), np.ptp(P[:, 2]), board_back, UV.mean(axis=0))
        n_prev = len(P)
        P = np.vstack([P, Ph])
        N = np.vstack([N, Nh])
        UV = np.vstack([UV, UVh])
        T = np.vstack([T, Th + n_prev])

    grip = np.array([
        board_back + 0.042,
        0.5 * (P[:, 1].min() + P[:, 1].max()),
        0.5 * (P[:, 2].min() + P[:, 2].max()),
    ])
    P -= grip

    # Rotate 180 deg around X so top (+Y) becomes -Y (upright in skel.hands.L.grip & render_prop_thumb_256)
    Rx180 = rot_x(180)
    P = P @ Rx180.T
    N = N @ Rx180.T
    return P, N, UV, T


def render_prop_thumb_256(out_png, P, N, UV, T, base_pil=None, kind='sword', bow_string=None):
    """Supersampled 448x448 -> 256x256 RGBA software rasterizer with UV texture sampling & 3-point lighting."""
    W = H = 448
    P_v = P.copy()
    N_v = N.copy()
    if kind == 'shield':
        R = rot_x(10) @ rot_y(102) @ rot_x(180)
    elif kind in ('rifle', 'pistol', 'crossbow', 'arrow'):
        R = rot_z(28) @ rot_x(14) @ rot_y(-75)
    elif kind == 'bow':
        R = rot_z(-32) @ rot_x(12) @ rot_y(-78)
    else:
        R = rot_z(-34) @ rot_x(12) @ rot_y(-72)

    P_v = P_v @ R.T
    N_v = N_v @ R.T

    lo, hi = P_v.min(0), P_v.max(0)
    mid = 0.5 * (lo + hi)
    P_v -= mid
    span = max(1e-4, max(hi[0] - lo[0], hi[1] - lo[1]))
    scale = (W * 0.86) / span
    sx = P_v[:, 0] * scale + W * 0.5
    sy = -P_v[:, 1] * scale + H * 0.5
    sz = P_v[:, 2] * scale

    t0, t1, t2 = T[:, 0], T[:, 1], T[:, 2]
    n_tri = N_v[t0] + N_v[t1] + N_v[t2]
    n_len = np.linalg.norm(n_tri, axis=1, keepdims=True)
    face_n = np.cross(P_v[t1] - P_v[t0], P_v[t2] - P_v[t0])
    fn_len = np.linalg.norm(face_n, axis=1, keepdims=True)
    n_tri = np.where(n_len > 1e-6, n_tri / np.maximum(n_len, 1e-6), face_n / np.maximum(fn_len, 1e-6))
    flip_n = n_tri[:, 2] < 0
    n_tri[flip_n] *= -1.0

    l1 = np.array([0.38, 0.52, 0.76])
    l2 = np.array([-0.55, -0.25, 0.45])
    shade = (0.40 + 0.54 * np.clip(n_tri @ l1, 0.0, 1.0) + 0.18 * np.clip(n_tri @ l2, 0.0, 1.0)).astype(np.float32)

    tex_arr = None
    th = tw = 0
    if base_pil is not None:
        tex_arr = np.asarray(base_pil.convert('RGB'), dtype=np.float32)
        th, tw = tex_arr.shape[:2]

    z_avg = (sz[t0] + sz[t1] + sz[t2]) / 3.0
    order = np.argsort(z_avg)

    img_buf = np.zeros((H, W, 4), dtype=np.uint8)
    z_buf = np.full((H, W), -1e9, dtype=np.float32)

    x0_a, y0_a, z0_a = sx[t0], sy[t0], sz[t0]
    x1_a, y1_a, z1_a = sx[t1], sy[t1], sz[t1]
    x2_a, y2_a, z2_a = sx[t2], sy[t2], sz[t2]
    u0_a, v0_a = UV[t0, 0], UV[t0, 1]
    u1_a, v1_a = UV[t1, 0], UV[t1, 1]
    u2_a, v2_a = UV[t2, 0], UV[t2, 1]

    for idx in order:
        x0, y0, z0 = x0_a[idx], y0_a[idx], z0_a[idx]
        x1, y1, z1 = x1_a[idx], y1_a[idx], z1_a[idx]
        x2, y2, z2 = x2_a[idx], y2_a[idx], z2_a[idx]
        ix0 = max(0, int(min(x0, x1, x2)))
        ix1 = min(W - 1, int(max(x0, x1, x2)) + 1)
        iy0 = max(0, int(min(y0, y1, y2)))
        iy1 = min(H - 1, int(max(y0, y1, y2)) + 1)
        if ix0 > ix1 or iy0 > iy1:
            continue
        denom = (y1 - y2) * (x0 - x2) + (x2 - x1) * (y0 - y2)
        if abs(denom) < 1e-5:
            continue
        inv_d = 1.0 / denom
        py, px = np.mgrid[iy0:iy1 + 1, ix0:ix1 + 1]
        px = px + 0.5
        py = py + 0.5
        w0 = ((y1 - y2) * (px - x2) + (x2 - x1) * (py - y2)) * inv_d
        w1 = ((y2 - y0) * (px - x2) + (x0 - x2) * (py - y2)) * inv_d
        w2 = 1.0 - w0 - w1
        inside = (w0 >= -1e-4) & (w1 >= -1e-4) & (w2 >= -1e-4)
        if not inside.any():
            continue
        pz = w0 * z0 + w1 * z1 + w2 * z2
        z_slice = z_buf[iy0:iy1 + 1, ix0:ix1 + 1]
        hit = inside & (pz >= z_slice)
        if hit.any():
            z_slice[hit] = pz[hit]
            c_slice = img_buf[iy0:iy1 + 1, ix0:ix1 + 1]
            if tex_arr is not None:
                pu = np.mod(w0[hit] * u0_a[idx] + w1[hit] * u1_a[idx] + w2[hit] * u2_a[idx], 1.0)
                pv = np.mod(w0[hit] * v0_a[idx] + w1[hit] * v1_a[idx] + w2[hit] * v2_a[idx], 1.0)
                tx = np.clip((pu * (tw - 1)).astype(int), 0, tw - 1)
                ty = np.clip((pv * (th - 1)).astype(int), 0, th - 1)
                c_slice[hit, :3] = np.clip(tex_arr[ty, tx] * shade[idx], 0, 255).astype(np.uint8)
            else:
                v = int(np.clip(185 * shade[idx], 0, 255))
                c_slice[hit, :3] = v
            c_slice[hit, 3] = 255

    im = Image.fromarray(img_buf, 'RGBA')
    if bow_string is not None:
        a3 = (np.array(bow_string[:3], dtype=float) @ R.T) - mid
        b3 = (np.array(bow_string[3:6], dtype=float) @ R.T) - mid
        ax, ay = float(a3[0] * scale + W * 0.5), float(-a3[1] * scale + H * 0.5)
        bx, by = float(b3[0] * scale + W * 0.5), float(-b3[1] * scale + H * 0.5)
        d = ImageDraw.Draw(im)
        d.line([(ax, ay), (bx, by)], fill=(217, 204, 173, 235), width=2)

    im = im.resize((256, 256), Image.LANCZOS)
    im.save(out_png)


def build_contact_sheet(entries, out_path):
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    cols = 5
    rows = int(math.ceil(len(entries) / float(cols)))
    cell_w, cell_h = 280, 320
    sheet = Image.new('RGBA', (cols * cell_w, rows * cell_h), (24, 26, 32, 255))
    draw = ImageDraw.Draw(sheet)
    try:
        font = ImageFont.truetype('arial.ttf', 13)
        font_sm = ImageFont.truetype('arial.ttf', 11)
    except Exception:
        font = ImageFont.load_default()
        font_sm = font

    for idx, e in enumerate(entries):
        r, c = divmod(idx, cols)
        x0, y0 = c * cell_w, r * cell_h
        draw.rectangle([x0 + 4, y0 + 4, x0 + cell_w - 5, y0 + cell_h - 5], fill=(36, 40, 48, 255), outline=(72, 78, 92, 255))
        tp = os.path.join(OUT_THUMBS, f"{e['id']}.png")
        if os.path.isfile(tp):
            th = Image.open(tp).convert('RGBA')
            sheet.alpha_composite(th, (x0 + (cell_w - th.width) // 2, y0 + 10))
        draw.text((x0 + 10, y0 + 272), e['id'], fill=(235, 240, 248, 255), font=font)
        meta = f"{e['kind']} | hand={e['hand']} | {e['subset']}"
        draw.text((x0 + 10, y0 + 292), meta, fill=(165, 178, 198, 255), font=font_sm)

    sheet.save(out_path)


def run_intake():
    os.makedirs(OUT_PROPS, exist_ok=True)
    os.makedirs(OUT_THUMBS, exist_ok=True)
    os.makedirs(os.path.dirname(OUT_MANIFEST), exist_ok=True)

    manifest_props = []
    entry_by_id = {}

    print(f"=== Ingesting {len(NEW_MESHY_ITEMS)} New 2026-11-29 Meshy Arms & Shields ===")
    for fname, pid, label, kind, length, people, clabel, subset, sheath_id, for_weapon, post_rot in NEW_MESHY_ITEMS:
        src_path = os.path.join(DL, fname)
        if not os.path.isfile(src_path):
            raise FileNotFoundError(f"Missing source GLB: {src_path}")

        rig = glbio.read_mesh(src_path)
        tex_blobs = encode_textures_hq(rig)
        P, N, UV, T = rig.pos, rig.nrm, rig.uv, rig.tri
        raw_tris = len(T)

        extracted_arrow = None
        if kind == 'bow':
            # 1. Check for detached arrow component (>= 150 tris)
            comps = connected_components_tris(P, T, min_tris=20)
            if len(comps) > 1:
                comps.sort(key=lambda c: -len(c))
                if len(comps[1]) >= 150:
                    amask = np.zeros(len(T), dtype=bool)
                    amask[comps[1]] = True
                    extracted_arrow = submesh(P, N, UV, T, amask)
                tmask = np.zeros(len(T), dtype=bool)
                tmask[comps[0]] = True
                P, N, UV, T = submesh(P, N, UV, T, tmask)

            # 2. Strip static molded Meshy bowstring cylinder so 50-figure.js live bowString() draws cleanly
            #    and riser grip centers accurately on the handle rather than halfway to the string!
            if pid == 'msh_voth_elegant_composite_bow':
                tc = P[T].mean(axis=1)
                static_str = (np.abs(tc[:, 0]) < 0.768) & (tc[:, 1] > 0.062) & (np.abs(tc[:, 2]) < 0.013)
                if static_str.any():
                    P, N, UV, T = submesh(P, N, UV, T, ~static_str)

        P_d, N_d, UV_d, T_d = decimate_adaptive_uv(P, N, UV, T, target_tris=4200)

        blade = support = None
        if kind == 'shield':
            extra_rx = float(post_rot) if post_rot is not None else 0.0
            P_f, N_f, UV_f, T_f = orient_shield_upright(P_d, N_d, UV_d, T_d, length, extra_rx_deg=extra_rx)
        else:
            P_f, N_f, UV_f, T_f, blade, support = orient_and_place(P_d, N_d, UV_d, T_d, kind, length)

        # Verify curved saber (kilij) matches msh_xanadu_shamshir.glb:
        # Center [0,0,0] cleanly on the narrow leather grip between pommel bulb and crossguard,
        # with convex cutting edge & pommel hook facing +Z and concave spine & tip sweeping toward -Z.
        if pid == 'msh_voth_elegant_kilij':
            P_f[:, 1] -= 0.032
            if blade:
                blade = [round(max(0.05, blade[0] - 0.032), 3), round(blade[1] - 0.032, 3)]
            y_lo, y_hi = float(P_f[:, 1].min()), float(P_f[:, 1].max())
            L_k = y_hi - y_lo
            mid_m = (P_f[:, 1] > y_lo + 0.42 * L_k) & (P_f[:, 1] < y_lo + 0.68 * L_k)
            tip_m = P_f[:, 1] > y_hi - 0.10 * L_k
            z_mid = float(P_f[mid_m, 2].mean())
            z_tip = float(P_f[tip_m, 2].mean())
            if z_tip > z_mid:
                Ry180 = rot_y(180)
                P_f = P_f @ Ry180.T
                N_f = N_f @ Ry180.T

        # Verify curved scabbard (kilij_scabbard) matches msh_xanadu_shamshir_scabbard.glb:
        # Chape tip (-Y) and suspension rings curve toward +Z (z_chape > z_mid) so saber hangs edge-down at hip.
        if pid == 'msh_voth_elegant_kilij_scabbard':
            y_lo, y_hi = float(P_f[:, 1].min()), float(P_f[:, 1].max())
            L_s = y_hi - y_lo
            chape_m = P_f[:, 1] < y_lo + 0.14 * L_s
            mid_m = (P_f[:, 1] > y_lo + 0.40 * L_s) & (P_f[:, 1] < y_lo + 0.65 * L_s)
            if float(P_f[chape_m, 2].mean()) < float(P_f[mid_m, 2].mean()):
                Ry180 = rot_y(180)
                P_f = P_f @ Ry180.T
                N_f = N_f @ Ry180.T

        # Compute accurate bow string endpoints right inside the oriented siyah nocks
        bow_string = None
        if kind == 'bow':
            y_abs = np.abs(P_f[:, 1])
            y_max = float(y_abs.max())
            nock_band = (y_abs >= 0.89 * y_max) & (y_abs <= 0.93 * y_max)
            if nock_band.any():
                y_nock = round(float(np.median(y_abs[nock_band])), 3)
                z_nock = round(float(P_f[nock_band, 2].mean()), 3)
            else:
                y_nock = round(float(0.45 * length), 3)
                z_nock = -0.09
            bow_string = [0.0, y_nock, z_nock, 0.0, -y_nock, z_nock]

        glb_path = os.path.join(OUT_PROPS, f"{pid}.glb")
        write_prop_glb(glb_path, pid, P_f, N_f, UV_f, T_f, tex_blobs)

        thumb_path = os.path.join(OUT_THUMBS, f"{pid}.png")
        render_prop_thumb_256(
            thumb_path, P_f, N_f, UV_f, T_f,
            base_pil=tex_blobs.get('base_pil'),
            kind=kind,
            bow_string=bow_string,
        )

        hand = 'L' if kind in ('shield', 'bow', 'sheath') else 'R'
        e = {
            'id': pid,
            'label': label,
            'hand': hand,
            'kind': kind,
            'glb': f"pieces/props/{pid}.glb",
            'grip': 'fist',
            'people': people,
            'culture_label': clabel,
            'subset': subset,
            'src': fname,
        }
        if sheath_id:
            e['sheath'] = sheath_id
        if for_weapon:
            e['for_weapon'] = for_weapon
        if support:
            e['support'] = [round(float(x), 3) for x in support]
        if blade:
            e['blade'] = [round(float(x), 3) for x in blade]
        if kind == 'shield':
            e['low_turn'] = 90
        if kind == 'bow':
            e['arrow_arm'] = 1.65
            e['string'] = bow_string
            e['arrow'] = 'arrow'

        manifest_props.append(e)
        entry_by_id[pid] = e
        print(f"  {pid:38s} | {kind:8s} | raw={raw_tris:6d} -> dec={len(T_d):4d} tris | bbox_y=[{P_f[:,1].min():+.3f}, {P_f[:,1].max():+.3f}]")

        if extracted_arrow is not None:
            Pa, Na, UVa, Ta = extracted_arrow
            Pa_d, Na_d, UVa_d, Ta_d = decimate_adaptive_uv(Pa, Na, UVa, Ta, target_tris=1200)
            Pa_f, Na_f, UVa_f, Ta_f, _, _ = orient_and_place(Pa_d, Na_d, UVa_d, Ta_d, 'arrow', 0.78)
            a_pid = 'msh_voth_elegant_arrow'
            a_glb = os.path.join(OUT_PROPS, f"{a_pid}.glb")
            a_thumb = os.path.join(OUT_THUMBS, f"{a_pid}.png")
            write_prop_glb(a_glb, a_pid, Pa_f, Na_f, UVa_f, Ta_f, tex_blobs)
            render_prop_thumb_256(a_thumb, Pa_f, Na_f, UVa_f, Ta_f, base_pil=tex_blobs.get('base_pil'), kind='arrow')
            ae = {
                'id': a_pid,
                'label': 'Voth Elegant Arrow',
                'hand': 'R',
                'kind': 'arrow',
                'glb': f"pieces/props/{a_pid}.glb",
                'grip': 'fist',
                'people': people,
                'culture_label': clabel,
                'subset': subset,
                'src': fname,
                'for_weapon': pid,
                'length': 0.78,
            }
            manifest_props.append(ae)
            entry_by_id[a_pid] = ae
            e['arrow'] = a_pid
            print(f"  {a_pid:38s} | arrow    | extracted from {pid}")

    with open(OUT_MANIFEST, 'w', encoding='utf-8', newline='\n') as f:
        json.dump({'props': manifest_props}, f, indent=2)

    build_contact_sheet(manifest_props, CONTACT_SHEET)
    print(f"=== Wrote {len(manifest_props)} props to {OUT_MANIFEST} and contact sheet to {CONTACT_SHEET} ===")


if __name__ == '__main__':
    run_intake()
