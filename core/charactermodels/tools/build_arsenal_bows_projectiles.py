#!/usr/bin/env python3
"""Phase 2 Arsenal Builder — 21 Bespoke Procedural 512x512 PBR Cultural Ranged Weapons:
Bows, Blowguns, Staff-Slings, War-Slings, Returning Kylies, Atlatls & Harpoons.

Outputs ONLY:
  - pieces/props/<id>.glb (21 GLBs, including 3-node Tassel_0 -> Tassel_0_tip on harpoons & slings)
  - dist/thumbs/props/<id>.png (21 crisp 256x256 RGBA shaded renders)
  - tools/garments/cultures/arsenal_bows_manifest.json ({"props": [...]})
  - Optional (--sheet <path>): high-res visual contact sheet with cyan live-bowstring verification lines!

CRITICAL BOW CONTRACT:
  Every "kind": "bow" uses "hand": "L", "grip": "fist", riser grip centered at [0,0,0],
  limbs extending along +-Y, belly/nocks curving toward -Z (back of bow facing +Z),
  ZERO static string geometry in the GLB, and exact live "string": [0.0, +y_nock, z_nock, 0.0, -y_nock, z_nock],
  "arrow": "arrow", "arrow_arm": 1.65 in the manifest for 50-figure.js bowString().
"""
import io
import json
import math
import os
import sys
import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAT_ROOT = os.path.join(os.path.dirname(HERE), 'materials')
LIB_DIR = os.path.join(MAT_ROOT, 'library')
PAT_DIR = os.path.join(MAT_ROOT, 'patterns')
OUT_PROPS = os.path.join(HERE, 'pieces', 'props')
OUT_THUMBS = os.path.join(HERE, 'dist', 'thumbs', 'props')
OUT_MANIFEST = os.path.join(HERE, 'tools', 'garments', 'cultures', 'arsenal_bows_manifest.json')
DEFAULT_SHEET = r'C:\Users\travi\.gemini\antigravity\brain\90fc1231-0f9f-4770-9ae3-2ed1dc1add67\scratch\arsenal_bows_sheet.png'

sys.path.insert(0, os.path.join(HERE, 'tools'))
import glbio


# ==============================================================================
# Linear Algebra & Rotation Helpers
# ==============================================================================
def rot_x(deg):
    a = math.radians(deg)
    c, s = math.cos(a), math.sin(a)
    return np.array([[1.0, 0.0, 0.0], [0.0, c, -s], [0.0, s, c]], dtype=float)


def rot_y(deg):
    a = math.radians(deg)
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, 0.0, s], [0.0, 1.0, 0.0], [-s, 0.0, c]], dtype=float)


def rot_z(deg):
    a = math.radians(deg)
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, -s, 0.0], [s, c, 0.0], [0.0, 0.0, 1.0]], dtype=float)


# ==============================================================================
# Real Hydrated Material Library & Pattern Loader + 512x512 PBR Atlas Baker
# ==============================================================================
_TEX_CACHE = {}


def load_pbr_source(folder, size=256):
    """Load real hydrated (albedo, roughness, normal) from core/materials/{library,patterns}/<folder>."""
    key = (folder, size)
    if key in _TEX_CACHE:
        return _TEX_CACHE[key]
    d = os.path.join(PAT_DIR, folder)
    if not os.path.isdir(d):
        d = os.path.join(LIB_DIR, folder)
    alb = None
    for fn in ('albedo.jpg', 'albedo.png', 'color.jpg', 'color.png'):
        fp = os.path.join(d, fn)
        if os.path.isfile(fp) and os.path.getsize(fp) > 2048:
            alb = Image.open(fp).convert('RGB').resize((size, size), Image.LANCZOS)
            break
    if alb is None:
        raise RuntimeError(f"Missing or unhydrated PBR texture source: {folder}")

    rgh = None
    for fn in ('roughness.png', 'roughness.jpg'):
        fp = os.path.join(d, fn)
        if os.path.isfile(fp) and os.path.getsize(fp) > 2048:
            rgh = Image.open(fp).convert('L').resize((size, size), Image.LANCZOS)
            break
    if rgh is None:
        rgh = Image.new('L', (size, size), 175)

    nrm = None
    for fn in ('normal.jpg', 'normal.png'):
        fp = os.path.join(d, fn)
        if os.path.isfile(fp) and os.path.getsize(fp) > 2048:
            nrm = Image.open(fp).convert('RGB').resize((size, size), Image.LANCZOS)
            break
    if nrm is None:
        nrm = Image.new('RGB', (size, size), (128, 128, 255))

    res = (
        np.asarray(alb, dtype=np.float32) / 255.0,
        np.asarray(rgh, dtype=np.float32) / 255.0,
        np.asarray(nrm, dtype=np.float32) / 255.0,
    )
    _TEX_CACHE[key] = res
    return res


def sample_tiled(src_tuple, h, w, repeat_y=1.0, repeat_x=1.0, tint=(1.0, 1.0, 1.0), contrast=1.0,
                 metallic=0.0, rough_bias=0.0, rough_scale=1.0):
    alb0, rgh0, nrm0 = src_tuple
    sh, sw = alb0.shape[:2]
    yy = (np.linspace(0.0, repeat_y, h, endpoint=False) % 1.0) * (sh - 1)
    xx = (np.linspace(0.0, repeat_x, w, endpoint=False) % 1.0) * (sw - 1)
    yi = np.clip(yy.astype(int), 0, sh - 1)
    xi = np.clip(xx.astype(int), 0, sw - 1)
    alb = alb0[np.ix_(yi, xi)].copy()
    mean_c = alb.mean(axis=(0, 1), keepdims=True)
    alb = np.clip((alb - mean_c) * contrast + mean_c, 0.02, 0.99)
    alb *= np.array(tint, dtype=np.float32).reshape(1, 1, 3)
    alb = np.clip(alb, 0.0, 1.0)
    rgh = np.clip(rgh0[np.ix_(yi, xi)] * rough_scale + rough_bias, 0.04, 0.98)
    met = np.full((h, w), metallic, dtype=np.float32)
    nrm = nrm0[np.ix_(yi, xi)].copy()
    return alb, rgh, met, nrm


def height_to_normal(height_field, strength=3.0):
    gy, gx = np.gradient(height_field.astype(np.float32))
    nx = -gx * strength
    ny = -gy * strength
    nz = np.ones_like(nx)
    ln = np.maximum(np.sqrt(nx * nx + ny * ny + nz * nz), 1e-6)
    return np.clip(np.stack([(nx / ln) * 0.5 + 0.5, (ny / ln) * 0.5 + 0.5, (nz / ln) * 0.5 + 0.5], axis=-1), 0.0, 1.0)


def blend_normal(nrm_base, nrm_detail, weight=0.65):
    b = nrm_base * 2.0 - 1.0
    d = nrm_detail * 2.0 - 1.0
    rx = b[..., 0] + d[..., 0] * weight
    ry = b[..., 1] + d[..., 1] * weight
    rz = b[..., 2]
    ln = np.maximum(np.sqrt(rx * rx + ry * ry + rz * rz), 1e-6)
    return np.stack([rx / ln * 0.5 + 0.5, ry / ln * 0.5 + 0.5, rz / ln * 0.5 + 0.5], axis=-1)


class PbrAtlas512:
    """512x512 unified PBR atlas:
      - Left half  x in [0..256], y in [0..512]: Hero artwork canvas (painted bow limbs, kylie wing, blowgun, crystal)
      - Right half x in [256..512], y in [0..512]: 8 padded 128x128 material swatch tiles (2 cols x 4 rows)
    """
    UV_HERO = (0.015, 0.015, 0.485, 0.985)
    SLOTS = [
        (256,   0, 128, 128),  # slot 0
        (384,   0, 128, 128),  # slot 1
        (256, 128, 128, 128),  # slot 2
        (384, 128, 128, 128),  # slot 3
        (256, 256, 128, 128),  # slot 4
        (384, 256, 128, 128),  # slot 5
        (256, 384, 128, 128),  # slot 6
        (384, 384, 128, 128),  # slot 7
    ]

    def __init__(self):
        self.alb = np.full((512, 512, 3), 0.35, dtype=np.float32)
        self.rgh = np.full((512, 512), 0.70, dtype=np.float32)
        self.met = np.zeros((512, 512), dtype=np.float32)
        self.ao = np.ones((512, 512), dtype=np.float32)
        self.nrm = np.dstack([
            np.full((512, 512), 0.5, dtype=np.float32),
            np.full((512, 512), 0.5, dtype=np.float32),
            np.ones((512, 512), dtype=np.float32),
        ])

    @classmethod
    def slot_uv(cls, idx, pad=8.0):
        x0, y0, w, h = cls.SLOTS[idx]
        return ((x0 + pad) / 512.0, (y0 + pad) / 512.0, (x0 + w - pad) / 512.0, (y0 + h - pad) / 512.0)

    def set_slot(self, idx, folder, tint=(1.0, 1.0, 1.0), contrast=1.0, metallic=0.0,
                 rough_bias=0.0, rough_scale=1.0, repeat=1.0):
        x0, y0, w, h = self.SLOTS[idx]
        src = load_pbr_source(folder, 256)
        a, r, m, n = sample_tiled(src, h, w, repeat, repeat, tint, contrast, metallic, rough_bias, rough_scale)
        self.alb[y0:y0 + h, x0:x0 + w] = a
        self.rgh[y0:y0 + h, x0:x0 + w] = r
        self.met[y0:y0 + h, x0:x0 + w] = m
        self.nrm[y0:y0 + h, x0:x0 + w] = n
        return self.slot_uv(idx)

    def set_hero_base(self, folder, tint=(1.0, 1.0, 1.0), contrast=1.0, metallic=0.0,
                      rough_bias=0.0, rough_scale=1.0, repeat_y=2.0, repeat_x=1.0):
        src = load_pbr_source(folder, 512)
        a, r, m, n = sample_tiled(src, 512, 256, repeat_y, repeat_x, tint, contrast, metallic, rough_bias, rough_scale)
        self.alb[:, :256] = a
        self.rgh[:, :256] = r
        self.met[:, :256] = m
        self.nrm[:, :256] = n

    def overlay_hero_art(self, rgba_pil, met_val=0.0, rough_val=0.52, bump_strength=3.2, met_pil=None, rough_pil=None):
        arr = np.asarray(rgba_pil.convert('RGBA'), dtype=np.float32) / 255.0
        alpha = arr[..., 3:4]
        a_2d = arr[..., 3]
        self.alb[:, :256] = self.alb[:, :256] * (1.0 - alpha) + arr[..., :3] * alpha
        if rough_pil is not None:
            rv = np.asarray(rough_pil.convert('L'), dtype=np.float32) / 255.0
            self.rgh[:, :256] = self.rgh[:, :256] * (1.0 - a_2d) + rv * a_2d
        else:
            self.rgh[:, :256] = self.rgh[:, :256] * (1.0 - a_2d) + rough_val * a_2d
        if met_pil is not None:
            mv = np.asarray(met_pil.convert('L'), dtype=np.float32) / 255.0
            self.met[:, :256] = self.met[:, :256] * (1.0 - a_2d) + mv * a_2d
        else:
            self.met[:, :256] = self.met[:, :256] * (1.0 - a_2d) + met_val * a_2d
        lum = 0.299 * arr[..., 0] + 0.587 * arr[..., 1] + 0.114 * arr[..., 2]
        h_map = a_2d * (0.45 + 0.55 * lum)
        n_det = height_to_normal(h_map, strength=bump_strength)
        self.nrm[:, :256] = blend_normal(self.nrm[:, :256], n_det, weight=0.75)
        edge_ao = np.clip(1.0 - 0.16 * np.abs(np.gradient(a_2d)[0] + np.gradient(a_2d)[1]), 0.72, 1.0)
        self.ao[:, :256] *= edge_ao

    def encode_blobs(self):
        base_pil = Image.fromarray(np.clip(self.alb * 255.0, 0, 255).astype(np.uint8), 'RGB')
        mr_arr = np.dstack([
            np.clip(self.ao * 255.0, 0, 255).astype(np.uint8),
            np.clip(self.rgh * 255.0, 0, 255).astype(np.uint8),
            np.clip(self.met * 255.0, 0, 255).astype(np.uint8),
        ])
        mr_pil = Image.fromarray(mr_arr, 'RGB')
        nrm_pil = Image.fromarray(np.clip(self.nrm * 255.0, 0, 255).astype(np.uint8), 'RGB')

        def png_bytes(im):
            b = io.BytesIO()
            im.save(b, 'PNG', optimize=True)
            return b.getvalue()

        return {
            'base': png_bytes(base_pil),
            'mr': png_bytes(mr_pil),
            'nrm': png_bytes(nrm_pil),
            'mime': 'image/png',
            'metallicFactor': 1.0,
            'roughnessFactor': 1.0,
            'base_pil': base_pil,
            'mr_pil': mr_pil,
            'nrm_pil': nrm_pil,
        }


# ==============================================================================
# Smooth Sculptural Mesh Primitives
# ==============================================================================
class SculptMesh:
    def __init__(self):
        self.P_list = []
        self.N_list = []
        self.UV_list = []
        self.T_list = []
        self.v_count = 0

    def add_raw(self, P, N, UV, T):
        P = np.asarray(P, dtype=float)
        N = np.asarray(N, dtype=float)
        UV = np.asarray(UV, dtype=np.float32)
        T = np.asarray(T, dtype=np.int64)
        if len(T) == 0:
            return
        e1 = P[T[:, 1]] - P[T[:, 0]]
        e2 = P[T[:, 2]] - P[T[:, 0]]
        keep = np.linalg.norm(np.cross(e1, e2), axis=1) > 1e-11
        T = T[keep]
        if len(T) == 0:
            return
        n_len = np.linalg.norm(N, axis=1, keepdims=True)
        N = np.where(n_len > 1e-8, N / np.maximum(n_len, 1e-8), np.array([0.0, 1.0, 0.0]))
        self.P_list.append(P)
        self.N_list.append(N)
        self.UV_list.append(np.clip(UV, 0.001, 0.999))
        self.T_list.append(T + self.v_count)
        self.v_count += len(P)

    def finalize(self):
        P = np.vstack(self.P_list)
        N = np.vstack(self.N_list)
        UV = np.vstack(self.UV_list).astype(np.float32)
        T = np.vstack(self.T_list).astype(np.int64)
        N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-8)
        return P, N, UV, T


def compute_smooth_normals(P, T, seam_pairs=None):
    N = np.zeros_like(P)
    v0, v1, v2 = P[T[:, 0]], P[T[:, 1]], P[T[:, 2]]
    fn = np.cross(v1 - v0, v2 - v0)
    np.add.at(N, T[:, 0], fn)
    np.add.at(N, T[:, 1], fn)
    np.add.at(N, T[:, 2], fn)
    if seam_pairs:
        sp = np.asarray(seam_pairs, dtype=np.int64)
        s = N[sp[:, 0]] + N[sp[:, 1]]
        N[sp[:, 0]] = s
        N[sp[:, 1]] = s
    ln = np.linalg.norm(N, axis=1, keepdims=True)
    return np.where(ln > 1e-9, N / np.maximum(ln, 1e-9), np.array([0.0, 1.0, 0.0]))


def add_loft(mesh, rings, uv_rect, cap0=True, cap1=True, flip=False):
    rings = np.asarray(rings, dtype=float)
    M, K, _ = rings.shape
    u0, v0, u1, v1 = uv_rect

    P_side = np.zeros((M, K + 1, 3), dtype=float)
    P_side[:, :K, :] = rings
    P_side[:, K, :] = rings[:, 0, :]

    c0 = rings[0].mean(axis=0)
    test_a = P_side[0, 0]
    test_b = P_side[0, 1]
    test_c = P_side[min(1, M - 1), 1]
    fn_test = np.cross(test_b - test_a, test_c - test_a)
    rad_test = 0.5 * (test_a + test_b) - c0
    need_flip = (np.dot(fn_test, rad_test) < 0)
    if flip:
        need_flip = not need_flip

    UV_side = np.zeros((M, K + 1, 2), dtype=np.float32)
    us = np.linspace(u0, u1, K + 1)
    vs = np.linspace(v1, v0, M)
    for i in range(M):
        UV_side[i, :, 0] = us
        UV_side[i, :, 1] = vs[i]

    P_flat = P_side.reshape(-1, 3)
    UV_flat = UV_side.reshape(-1, 2)
    T_list = []
    stride = K + 1
    for i in range(M - 1):
        r0 = i * stride
        r1 = (i + 1) * stride
        for k in range(K):
            a, b, c, d = r0 + k, r0 + k + 1, r1 + k + 1, r1 + k
            if need_flip:
                T_list.append([a, c, b])
                T_list.append([a, d, c])
            else:
                T_list.append([a, b, c])
                T_list.append([a, c, d])
    T_side = np.array(T_list, dtype=np.int64)
    seam_pairs = [(i * stride, i * stride + K) for i in range(M)]
    N_side = compute_smooth_normals(P_flat, T_side, seam_pairs=seam_pairs)
    mesh.add_raw(P_flat, N_side, UV_flat, T_side)

    uc, vc = 0.5 * (u0 + u1), 0.5 * (v0 + v1)
    du, dv = 0.45 * (u1 - u0), 0.45 * (v1 - v0)
    for is_end, ring_pts in ((False, rings[0]), (True, rings[-1])):
        if (not is_end and not cap0) or (is_end and not cap1):
            continue
        ctr = ring_pts.mean(axis=0)
        if np.max(np.linalg.norm(ring_pts - ctr, axis=1)) < 1e-5:
            continue
        P_cap = np.vstack([ctr.reshape(1, 3), ring_pts])
        angles = np.linspace(0.0, 2.0 * math.pi, K, endpoint=False)
        UV_cap = np.zeros((K + 1, 2), dtype=np.float32)
        UV_cap[0] = [uc, vc]
        UV_cap[1:, 0] = uc + du * np.cos(angles)
        UV_cap[1:, 1] = vc + dv * np.sin(angles)
        T_cap = []
        for k in range(K):
            i1 = 1 + k
            i2 = 1 + ((k + 1) % K)
            if is_end ^ need_flip:
                T_cap.append([0, i1, i2])
            else:
                T_cap.append([0, i2, i1])
        T_cap = np.array(T_cap, dtype=np.int64)
        mesh.add_raw(P_cap, compute_smooth_normals(P_cap, T_cap), UV_cap, T_cap)


def sweep_curve(mesh, centerline, radii_z, radii_x, uv_rect, n_sides=16, twist_deg=None, cap0=True, cap1=True,
                flute_amp=0.0, flute_freq=6, d_section=0.0):
    """Sweep an elliptical / fluted / D-section profile along a 3D curve using parallel-transport frames.
    d_section > 0 flattens the +u (+Z back) face and rounds the -u (-Z belly) face like a true yew/palm longbow!
    """
    pts = np.asarray(centerline, dtype=float)
    M = len(pts)
    rz = np.broadcast_to(np.asarray(radii_z, dtype=float), (M,))
    rx = np.broadcast_to(np.asarray(radii_x, dtype=float), (M,))
    tw = np.zeros(M) if twist_deg is None else np.radians(np.broadcast_to(np.asarray(twist_deg, dtype=float), (M,)))

    tangents = np.zeros_like(pts)
    for i in range(M):
        d = pts[min(i + 1, M - 1)] - pts[max(i - 1, 0)]
        ln = np.linalg.norm(d)
        tangents[i] = d / ln if ln > 1e-8 else np.array([0.0, 1.0, 0.0])

    t0 = tangents[0]
    ref = np.array([0.0, 0.0, 1.0])
    if abs(np.dot(t0, ref)) > 0.92:
        ref = np.array([1.0, 0.0, 0.0])
    u = ref - np.dot(ref, t0) * t0
    u /= np.linalg.norm(u)
    v = np.cross(t0, u)

    angles = np.linspace(0.0, 2.0 * math.pi, n_sides, endpoint=False)
    rings = np.zeros((M, n_sides, 3), dtype=float)
    for i in range(M):
        if i > 0:
            ti = tangents[i]
            u = u - np.dot(u, ti) * ti
            if np.linalg.norm(u) < 1e-6:
                u = np.cross(ti, v)
            u /= np.linalg.norm(u)
            v = np.cross(ti, u)
        ct, st = math.cos(tw[i]), math.sin(tw[i])
        ui = ct * u + st * v
        vi = -st * u + ct * v
        fl = 1.0 + flute_amp * np.cos(flute_freq * angles)
        for k, a in enumerate(angles):
            ca, sa = math.cos(a), math.sin(a)
            if d_section > 0.0 and ca > 0.0:
                ca *= (1.0 - 0.55 * d_section)
            rings[i, k] = pts[i] + ui * (rz[i] * fl[k] * ca) + vi * (rx[i] * fl[k] * sa)

    add_loft(mesh, rings, uv_rect, cap0=cap0, cap1=cap1)


def add_blade_loft(mesh, spine_yz, edge_yz, thick_arr, uv_rect, fuller=0.18, diamond_sharp=0.25, asym_camber=0.0):
    """Sculpt a beveled/fullered blade or airfoil wing between spine_yz and edge_yz.
    asym_camber > 0 creates a true convex-top / flat-underside aerodynamic boomerang (kylie) airfoil!
    """
    sp = np.asarray(spine_yz, dtype=float)
    ed = np.asarray(edge_yz, dtype=float)
    M = len(sp)
    th = np.broadcast_to(np.asarray(thick_arr, dtype=float), (M,))

    s_loop = [1.0, 0.86, 0.68, 0.46, 0.22, 0.0, 0.22, 0.46, 0.68, 0.86]
    x_pos = [0.0, 0.48, 0.82, 1.0 - fuller, 0.95, 0.0 if diamond_sharp < 0.05 else 0.45]
    x_neg_scale = max(0.22, 1.0 - 0.72 * asym_camber)
    x_mult = [
        0.0, x_pos[1], x_pos[2], x_pos[3], x_pos[4], 0.0,
        -x_pos[4] * x_neg_scale, -x_pos[3] * x_neg_scale, -x_pos[2] * x_neg_scale, -x_pos[1] * x_neg_scale
    ]
    K = len(s_loop)
    rings = np.zeros((M, K, 3), dtype=float)
    for i in range(M):
        zs, ys = sp[i]
        ze, ye = ed[i]
        t_half = 0.5 * th[i]
        for k in range(K):
            s = s_loop[k]
            rings[i, k] = [x_mult[k] * t_half, ys + s * (ye - ys), zs + s * (ze - zs)]

    u0, v0, u1, v1 = uv_rect
    P_side = np.zeros((M, K + 1, 3), dtype=float)
    P_side[:, :K, :] = rings
    P_side[:, K, :] = rings[:, 0, :]

    z_all, y_all = P_side[..., 2], P_side[..., 1]
    z_min, z_max = float(z_all.min()), float(z_all.max())
    y_min, y_max = float(y_all.min()), float(y_all.max())
    UV = np.zeros((M, K + 1, 2), dtype=np.float32)
    UV[..., 0] = u0 + ((z_all - z_min) / max(1e-5, z_max - z_min)) * (u1 - u0)
    UV[..., 1] = v1 - ((y_all - y_min) / max(1e-5, y_max - y_min)) * (v1 - v0)

    P_flat = P_side.reshape(-1, 3)
    UV_flat = UV.reshape(-1, 2)
    mid = M // 2
    c_mid = rings[mid].mean(axis=0)
    fn_t = np.cross(P_side[mid, 1] - P_side[mid, 0], P_side[min(M - 1, mid + 1), 1] - P_side[mid, 0])
    flip = np.dot(fn_t, P_side[mid, 1] - c_mid) < 0

    T_list = []
    stride = K + 1
    for i in range(M - 1):
        r0, r1 = i * stride, (i + 1) * stride
        for k in range(K):
            a, b, c, d = r0 + k, r0 + k + 1, r1 + k + 1, r1 + k
            if flip:
                T_list.append([a, c, b])
                T_list.append([a, d, c])
            else:
                T_list.append([a, b, c])
                T_list.append([a, c, d])
    T_arr = np.array(T_list, dtype=np.int64)
    seam_pairs = [(i * stride, i * stride + K) for i in range(M)]
    mesh.add_raw(P_flat, compute_smooth_normals(P_flat, T_arr, seam_pairs=seam_pairs), UV_flat, T_arr)


def add_octahedron_gem(mesh, center_xyz, rx, ry, rz, uv_rect, subdivide=True):
    """Faceted crystal / polyhedron / lead glans / cullet glass shard with sharp or smooth faceted normals."""
    cx, cy, cz = center_xyz
    # 14-vertex rhombicubocta-like faceted gem (2 poles + 2 equatorial 6-rings) for crisp crystal facets!
    rings = []
    for fy, sc in ((-1.0, 0.002), (-0.52, 0.78), (0.0, 1.0), (0.52, 0.78), (1.0, 0.002)):
        ang = np.linspace(0.0, 2.0 * math.pi, 6 if not subdivide else 8, endpoint=False) + (0.25 if abs(fy) == 0.52 else 0.0)
        rings.append([[cx + rx * sc * math.sin(a), cy + ry * fy, cz + rz * sc * math.cos(a)] for a in ang])
    add_loft(mesh, np.array(rings, dtype=float), uv_rect, cap0=False, cap1=False)


def add_torus_ring(mesh, center_xyz, major_r, minor_r, axis, uv_rect, n_maj=28, n_min=10, tooth_amp=0.0, tooth_n=12):
    """Sculpted ring / chakram / wrist-loop perpendicular to axis ('x', 'y', or 'z')."""
    cx, cy, cz = center_xyz
    c = np.array([cx, cy, cz], dtype=float)
    e1, e2 = {
        'x': (np.array([0.0, 1.0, 0.0]), np.array([0.0, 0.0, 1.0])),
        'y': (np.array([0.0, 0.0, 1.0]), np.array([1.0, 0.0, 0.0])),
        'z': (np.array([1.0, 0.0, 0.0]), np.array([0.0, 1.0, 0.0])),
    }[axis]
    n_ax = np.cross(e1, e2)
    maj_angs = np.linspace(0.0, 2.0 * math.pi, n_maj + 1)
    min_angs = np.linspace(0.0, 2.0 * math.pi, n_min, endpoint=False)
    rings = np.zeros((n_maj + 1, n_min, 3), dtype=float)
    for i, a in enumerate(maj_angs):
        rad_dir = math.cos(a) * e1 + math.sin(a) * e2
        r_cur = major_r * (1.0 + tooth_amp * max(0.0, math.cos(tooth_n * a)))
        ctr = c + r_cur * rad_dir
        for k, b in enumerate(min_angs):
            rings[i, k] = ctr + minor_r * (math.cos(b) * rad_dir + math.sin(b) * n_ax)
    add_loft(mesh, rings, uv_rect, cap0=False, cap1=False)


# ==============================================================================
# Parametric Bow Builder Helper (Guarantees Exact Riser [0,0,0] & Nock String Alignment!)
# ==============================================================================
def build_symmetric_bow_limbs(
    mesh, half_len, nock_frac, z_func_raw, rz_fn, rx_fn, uv_limb, uv_nock, uv_riser,
    target_z_nock=-0.095, n_pts=28, n_sides=16, d_section=0.0,
    band_fracs=(0.18, 0.42, 0.68), uv_band=None, flute_amp=0.0, flute_freq=6,
    riser_half=0.085
):
    """Sculpts upper & lower limbs from [0,0,0] to +-half_len so z(0)==0 and z(+-y_nock) == target_z_nock!
    Returns exact string array: [0.0, +y_nock, z_string, 0.0, -y_nock, z_string].
    """
    y_nock = round(half_len * nock_frac, 3)
    z0 = z_func_raw(0.0)
    zn_raw = z_func_raw(nock_frac) - z0
    scale_z = target_z_nock / zn_raw if abs(zn_raw) > 1e-5 else 1.0

    def z_at(u):
        return (z_func_raw(u) - z0) * scale_z

    for sgn in (1.0, -1.0):
        us = np.linspace(0.0, 1.0, n_pts)
        pts = [[0.0, sgn * u * half_len, z_at(u)] for u in us]
        rz = [rz_fn(u) for u in us]
        rx = [rx_fn(u) for u in us]
        sweep_curve(mesh, pts, rz, rx, uv_limb, n_sides=n_sides, cap0=False, cap1=True,
                    d_section=d_section, flute_amp=flute_amp, flute_freq=flute_freq)

        # Decorative / structural sinew or metal bands along each limb
        if uv_band is not None:
            for bf in band_fracs:
                ub0, ub1 = max(0.02, bf - 0.022), min(0.96, bf + 0.022)
                sweep_curve(
                    mesh,
                    [[0.0, sgn * ub0 * half_len, z_at(ub0)], [0.0, sgn * ub1 * half_len, z_at(ub1)]],
                    rz_fn(bf) * 1.12, rx_fn(bf) * 1.10, uv_band, n_sides=14
                )

        # Carved horn/bone/bronze nock collar right around y_nock!
        un0, un1 = max(0.75, nock_frac - 0.028), min(1.0, nock_frac + 0.028)
        sweep_curve(
            mesh,
            [[0.0, sgn * un0 * half_len, z_at(un0)], [0.0, sgn * nock_frac * half_len, z_at(nock_frac)],
             [0.0, sgn * un1 * half_len, z_at(un1)]],
            [rz_fn(nock_frac) * 1.15, rz_fn(nock_frac) * 1.32, rz_fn(nock_frac) * 1.08],
            [rx_fn(nock_frac) * 1.15, rx_fn(nock_frac) * 1.28, rx_fn(nock_frac) * 1.05],
            uv_nock, n_sides=12
        )

    # Ergonomic riser grip centered squarely at [0, 0, 0]!
    ys_g = np.linspace(-riser_half, riser_half, 11)
    pts_g = [[0.0, y, z_at(abs(y) / half_len)] for y in ys_g]
    swell = [1.0 + 0.14 * math.cos(0.5 * math.pi * (y / riser_half)) for y in ys_g]
    sweep_curve(mesh, pts_g, [rz_fn(0.0) * 1.16 * s for s in swell], [rx_fn(0.0) * 1.14 * s for s in swell],
                uv_riser, n_sides=16, flute_amp=0.04, flute_freq=6)

    # String attaches right on the -Z nock groove of the collar!
    z_string = round(float(z_at(nock_frac) - rz_fn(nock_frac) * 0.55), 3)
    return [0.0, y_nock, z_string, 0.0, -y_nock, z_string], z_at


# ==============================================================================
# Reusable Staff-Sling Cradle Tassel Builder (Tassel_0 -> Tassel_0_tip)
# ==============================================================================
def make_sling_tassel(attach_xyz, l1, l2, uv_cord, uv_pouch, uv_ammo, ammo_rx=0.032, ammo_ry=0.030, ammo_rz=0.040, faceted=False):
    """Build articulated 2-segment sling cords + woven pouch + projectile along +Z for Tassel_0 -> Tassel_0_tip."""
    m1 = SculptMesh()
    for sx in (-1.0, 1.0):
        pts1 = [[sx * (0.008 + 0.010 * (z / l1)), 0.0, z] for z in np.linspace(-0.002, l1 + 0.002, 8)]
        sweep_curve(m1, pts1, 0.0045, 0.0045, uv_cord, n_sides=8)

    m2 = SculptMesh()
    pouch_z0 = l2 * 0.42
    for sx in (-1.0, 1.0):
        pts2 = [[sx * (0.018 + 0.012 * math.sin(math.pi * (z / pouch_z0))), 0.0, z] for z in np.linspace(-0.002, pouch_z0 + 0.01, 7)]
        sweep_curve(m2, pts2, 0.0045, 0.0045, uv_cord, n_sides=8)

    # Cupped woven leather/rawhide cradle wrapping the projectile underside
    zs_p = np.linspace(pouch_z0, l2, 11)
    r_pz = [0.008 + (ammo_ry + 0.005) * (max(0.0, math.sin(math.pi * (z - pouch_z0) / (l2 - pouch_z0))) ** 0.75) for z in zs_p]
    r_px = [0.010 + (ammo_rx + 0.006) * (max(0.0, math.sin(math.pi * (z - pouch_z0) / (l2 - pouch_z0))) ** 0.75) for z in zs_p]
    pts_p = [[0.0, -0.009 * max(0.0, math.sin(math.pi * (z - pouch_z0) / (l2 - pouch_z0))), z] for z in zs_p]
    sweep_curve(m2, pts_p, r_pz * np.array([0.55] * len(zs_p)), r_px, uv_pouch, n_sides=14)

    # Projectile seated proudly in the sling pouch!
    zc_ammo = 0.5 * (pouch_z0 + l2)
    if faceted:
        add_octahedron_gem(m2, [0.0, 0.006, zc_ammo], ammo_rx, ammo_ry, ammo_rz, uv_ammo, subdivide=True)
    else:
        zs_a = np.linspace(zc_ammo - ammo_rz, zc_ammo + ammo_rz, 13)
        ra = [max(0.002, max(0.0, math.sin(math.pi * (z - (zc_ammo - ammo_rz)) / (2 * ammo_rz))) ** 0.65) for z in zs_a]
        sweep_curve(m2, [[0.0, 0.006, z] for z in zs_a], [ammo_ry * s for s in ra], [ammo_rx * s for s in ra], uv_ammo, n_sides=16)

    return {
        'translation': [float(x) for x in attach_xyz],
        'l1': float(l1),
        'l2': float(l2),
        'seg1': m1.finalize(),
        'seg2': m2.finalize(),
    }


# ==============================================================================
# 21 Cultural Ranged Weapon Sculptors
# ==============================================================================

# 1. msh_clan_ardent_yew_bow (rustic_clansmen, bow, 1.62m)
def build_clan_ardent_yew_bow():
    atlas = PbrAtlas512()
    atlas.set_hero_base('wood.totem.adzed', tint=(0.82, 0.52, 0.28), contrast=1.15, rough_bias=-0.08, repeat_y=3.2, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    # Pale creamy sapwood strip along the +Z outer back of the yew stave, rich amber heartwood on the -Z belly!
    hd.rectangle([0, 0, 76, 512], fill=(228, 206, 158, 215))
    hd.rectangle([196, 0, 256, 512], fill=(228, 206, 158, 215))
    atlas.overlay_hero_art(hero_im, rough_val=0.46, bump_strength=1.8)

    uv_falu = atlas.set_slot(0, 'free-clans/falu-fir-check', tint=(1.08, 0.85, 0.82), contrast=1.2)
    uv_antler = atlas.set_slot(1, 'plaster.ganch.carved', tint=(0.94, 0.90, 0.78), contrast=0.9, rough_bias=-0.18)
    uv_leather = atlas.set_slot(2, 'leather.polished', tint=(0.56, 0.20, 0.16), contrast=1.15)
    uv_copper = atlas.set_slot(3, 'armor.lamellar.bronze', tint=(1.12, 0.72, 0.48), metallic=0.86, rough_bias=-0.22)

    m = SculptMesh()
    # Classic 1.62m D-section river self-yew war longbow (half_len = 0.81m, horn nocks at +-0.775m)
    string_arr, z_at = build_symmetric_bow_limbs(
        m, half_len=0.81, nock_frac=0.957,
        z_func_raw=lambda u: -0.105 * (u ** 2.05),
        rz_fn=lambda u: 0.0165 * (1.0 - 0.56 * (u ** 1.5)) + 0.0025,
        rx_fn=lambda u: 0.0185 * (1.0 - 0.58 * (u ** 1.5)) + 0.0025,
        uv_limb=PbrAtlas512.UV_HERO, uv_nock=uv_antler, uv_riser=uv_leather,
        target_z_nock=-0.102, d_section=0.85, band_fracs=(0.14, 0.52), uv_band=uv_copper, riser_half=0.095
    )
    # Falu-red check arrow-pass wrap & antler tip cones beyond nock!
    sweep_curve(m, [[0.0, 0.075, z_at(0.09)], [0.0, 0.125, z_at(0.15)]], 0.0185, 0.0205, uv_falu, n_sides=14)
    for sgn in (1.0, -1.0):
        sweep_curve(m, [[0.0, sgn * 0.775, z_at(0.957)], [0.0, sgn * 0.810, z_at(1.0) - 0.006]],
                    [0.0095, 0.0022], [0.0095, 0.0022], uv_antler, n_sides=12)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_clan_ardent_yew_bow',
        'label': 'Free Clans Ardent Self-Yew Longbow',
        'hand': 'L', 'kind': 'bow', 'glb': 'pieces/props/msh_clan_ardent_yew_bow.glb', 'grip': 'fist',
        'people': 'rustic_clansmen', 'culture_label': 'Free Clans (Rustic Clansmen)', 'subset': 'Free Clans Arms',
        'src': 'build_arsenal_bows_projectiles.py', 'arrow_arm': 1.65, 'string': string_arr, 'arrow': 'arrow',
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 2. msh_hayrant_larch_bow (hayrant, bow, 1.46m)
def build_hayrant_larch_bow():
    atlas = PbrAtlas512()
    # Spiral birch-bark wrapped larch & horn composite ku bow!
    atlas.set_hero_base('cloth.bark.tapa', tint=(0.94, 0.86, 0.74), contrast=1.15, rough_bias=-0.06, repeat_y=3.0, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    for yk in range(0, 512, 22):
        hd.line([(0, yk), (256, yk + 14)], fill=(42, 30, 24, 215), width=4)
        hd.line([(40, yk + 6), (110, yk + 9)], fill=(78, 56, 44, 180), width=2)
    atlas.overlay_hero_art(hero_im, rough_val=0.48, bump_strength=2.4)

    uv_applique = atlas.set_slot(0, 'hayrant/ainu-silver-applique', tint=(1.02, 1.02, 1.06), contrast=1.2, metallic=0.35)
    uv_horn = atlas.set_slot(1, 'armor.lamellar.horn', tint=(0.28, 0.26, 0.25), contrast=1.15, rough_bias=-0.20)
    uv_bronze = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.04, 0.82, 0.48), metallic=0.88, rough_bias=-0.25)
    uv_celadon = atlas.set_slot(3, 'roof.tile.zsolnay.teal', tint=(0.86, 1.04, 0.94), contrast=0.95, rough_bias=-0.38)

    m = SculptMesh()
    string_arr, z_at = build_symmetric_bow_limbs(
        m, half_len=0.73, nock_frac=0.915,
        z_func_raw=lambda u: 0.24 * u * ((1.0 - u) ** 2) - 0.21 * (u ** 2) + 0.11 * (u ** 4),
        rz_fn=lambda u: 0.0135 * (1.0 - 0.42 * u) + 0.003,
        rx_fn=lambda u: 0.0195 * (1.0 - 0.48 * (u ** 1.6)) + 0.0035,
        uv_limb=PbrAtlas512.UV_HERO, uv_nock=uv_horn, uv_riser=uv_applique,
        target_z_nock=-0.094, band_fracs=(0.18, 0.46, 0.72), uv_band=uv_bronze, riser_half=0.090
    )
    # Celadon Mirabilis porcelain bead charm wrap hanging snug beside upper riser throat (y = +0.12..+0.19)
    z_ch = z_at(0.18)
    for dy, r_b in ((0.145, 0.012), (0.168, 0.015), (0.192, 0.011)):
        sweep_curve(m, [[0.018, dy - r_b, z_ch + 0.006], [0.020, dy + r_b, z_ch + 0.006]], r_b, r_b, uv_celadon, n_sides=12)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_hayrant_larch_bow',
        'label': 'Hayrant Birch-Wrapped Larch Ku Bow',
        'hand': 'L', 'kind': 'bow', 'glb': 'pieces/props/msh_hayrant_larch_bow.glb', 'grip': 'fist',
        'people': 'hayrant', 'culture_label': 'Hayrant', 'subset': 'Hayrant Arms',
        'src': 'build_arsenal_bows_projectiles.py', 'arrow_arm': 1.65, 'string': string_arr, 'arrow': 'arrow',
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 3. msh_timpar_throwing_harpoon_dart (timpar_kuran, spear, 1.45m)
def build_timpar_throwing_harpoon_dart():
    atlas = PbrAtlas512()
    atlas.set_hero_base('armor.lamellar.bronze', tint=(1.22, 0.68, 0.46), contrast=1.18, metallic=0.90, rough_bias=-0.28, repeat_y=2.0, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 232)
    hd = ImageDraw.Draw(hero_im)
    # Engraved black & verdigris Tlingit formline ovoids down the cold-forged copper harpoon head!
    for yk in (90, 210, 330):
        hd.rounded_rectangle([82, yk, 174, yk + 68], radius=18, outline=(24, 28, 30, 235), width=5)
        hd.ellipse([106, yk + 18, 150, yk + 50], fill=(48, 146, 128, 225))
    atlas.overlay_hero_art(hero_im, rough_val=0.30, bump_strength=2.8, met_pil=met_im)

    uv_cedar = atlas.set_slot(0, 'wood.totem.adzed', tint=(0.74, 0.40, 0.24), contrast=1.18)
    uv_formline = atlas.set_slot(1, 'timpar/formline-crest', tint=(1.0, 0.98, 0.94), contrast=1.2)
    uv_bone = atlas.set_slot(2, 'plaster.ganch.carved', tint=(0.94, 0.90, 0.80), contrast=0.90)
    uv_spruce = atlas.set_slot(3, 'fibre.rope', tint=(0.68, 0.52, 0.34), contrast=1.15)
    uv_feather = atlas.set_slot(4, 'plumage.feathers.raptor', tint=(0.95, 0.92, 0.86), contrast=1.2)

    m = SculptMesh()
    # 1.45 m feathered veilcedar & twin-barbed cold-copper throwing harpoon-javelin (y = -0.55 butt to y = +0.90 tip)
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.55, 0.56, 22)],
                [0.011 + 0.004 * math.sin(math.pi * (y + 0.55) / 1.11) for y in np.linspace(-0.55, 0.56, 22)],
                [0.011 + 0.004 * math.sin(math.pi * (y + 0.55) / 1.11) for y in np.linspace(-0.55, 0.56, 22)],
                uv_cedar, n_sides=18)
    # Formline painted bands & spruce-root grip wrap around y = 0
    for yb0, yb1 in ((-0.34, -0.18), (0.20, 0.38)):
        sweep_curve(m, [[0.0, yb0, 0.0], [0.0, yb1, 0.0]], 0.0155, 0.0155, uv_formline, n_sides=14)
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.08, 0.09, 7)], 0.0165, 0.0165, uv_spruce, n_sides=14, flute_amp=0.05, flute_freq=7)

    # 3 sculpted sea-eagle fletching vanes at butt (y = -0.53 .. -0.36)
    for k in range(3):
        a = 2.0 * math.pi * k / 3.0 + math.pi / 6.0
        dx, dz = math.cos(a), math.sin(a)
        pts_v = [[0.008 * dx, -0.53, 0.008 * dz], [0.028 * dx, -0.47, 0.028 * dz],
                 [0.024 * dx, -0.39, 0.024 * dz], [0.009 * dx, -0.35, 0.009 * dz]]
        sweep_curve(m, pts_v, [0.002, 0.009, 0.008, 0.002], [0.0015, 0.0025, 0.0025, 0.0015], uv_feather, n_sides=8)

    # Socketed bone foreshaft (y = 0.55..0.68) + twin-barbed cold-forged native copper harpoon point (y = 0.67..0.90)
    sweep_curve(m, [[0.0, 0.54, 0.0], [0.0, 0.58, 0.0], [0.0, 0.68, 0.0]], [0.016, 0.020, 0.012], [0.016, 0.020, 0.012], uv_bone, n_sides=12)
    sp_c = [(-0.012, 0.67), (-0.022, 0.74), (-0.018, 0.82), (0.0, 0.90)]
    ed_c = [(0.012, 0.67), (0.028, 0.74), (0.022, 0.82), (0.0, 0.90)]
    add_blade_loft(m, sp_c, ed_c, [0.011, 0.010, 0.007, 0.0012], PbrAtlas512.UV_HERO, fuller=0.22, diamond_sharp=0.35)
    # Twin dramatic bilateral & unilateral cold-copper harpoon barbs!
    for yb, sz in ((0.73, 1.0), (0.77, -1.0), (0.81, 1.0)):
        sweep_curve(m, [[0.0, yb + 0.025, sz * 0.014], [0.0, yb - 0.026, sz * 0.044]],
                    [0.0075, 0.0015], [0.0045, 0.0012], PbrAtlas512.UV_HERO, n_sides=8)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_timpar_throwing_harpoon_dart',
        'label': 'Timpar-Kuran Copper Throwing Harpoon-Javelin',
        'hand': 'R', 'kind': 'spear', 'glb': 'pieces/props/msh_timpar_throwing_harpoon_dart.glb', 'grip': 'fist',
        'people': 'timpar_kuran', 'culture_label': 'Timpar-Kuran', 'subset': 'Timpar-Kuran Arms',
        'src': 'build_arsenal_bows_projectiles.py', 'support': [0.0, 0.16, 0.0, 0.0, 0.46, 0.0], 'blade': [0.58, 0.90],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 4. msh_hueru_baleen_recurve_bow (hueru_kuran, bow, 1.34m)
def build_hueru_baleen_recurve_bow():
    atlas = PbrAtlas512()
    atlas.set_hero_base('armor.lamellar.horn', tint=(0.24, 0.27, 0.32), contrast=1.20, rough_bias=-0.24, repeat_y=2.8, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    # Driftwood core side-stripe + white/emerald moreu wave spirals painted on black baleen limbs
    hd.rectangle([88, 0, 168, 512], fill=(158, 146, 128, 210))
    for cy_s in range(54, 470, 82):
        pts = [(44 + (2.5 + 2.0 * t) * math.cos(t), cy_s + (2.5 + 2.0 * t) * math.sin(t)) for t in np.linspace(0, 2.8 * math.pi, 36)]
        hd.line(pts, fill=(236, 232, 218, 240), width=4)
        hd.ellipse([200, cy_s - 9, 218, cy_s + 9], fill=(48, 186, 134, 245))
    atlas.overlay_hero_art(hero_im, rough_val=0.38, bump_strength=2.5)

    uv_kamleika = atlas.set_slot(0, 'hueru-kuran/kamleika-baleen-seam', tint=(1.02, 0.92, 0.76), contrast=1.15)
    uv_bone = atlas.set_slot(1, 'plaster.ganch.carved', tint=(0.95, 0.92, 0.82), contrast=0.90)
    uv_sinew = atlas.set_slot(2, 'fibre.rope', tint=(0.76, 0.68, 0.54), contrast=1.2)
    uv_nephrite = atlas.set_slot(3, 'stone.ammolite.opalshell', tint=(0.24, 0.96, 0.62), contrast=1.2, rough_bias=-0.35)

    m = SculptMesh()
    # Compact 1.34m waterproof baleen, driftwood & raised sinew-cable catamaran recurve bow (half_len = 0.67m)
    string_arr, z_at = build_symmetric_bow_limbs(
        m, half_len=0.67, nock_frac=0.910,
        z_func_raw=lambda u: 0.30 * u * ((1.0 - u) ** 2) - 0.24 * (u ** 2) + 0.145 * (u ** 4),
        rz_fn=lambda u: 0.0125 * (1.0 - 0.38 * u) + 0.003,
        rx_fn=lambda u: 0.0235 * (1.0 - 0.50 * (u ** 1.8)) + 0.004,
        uv_limb=PbrAtlas512.UV_HERO, uv_nock=uv_bone, uv_riser=uv_kamleika,
        target_z_nock=-0.092, band_fracs=(0.24, 0.50, 0.74), uv_band=uv_sinew, riser_half=0.082
    )
    # Authentic Arctic/Maritime raised dorsal sinew-cable backing along +Z supported on carved whalebone bridges!
    us_c = np.linspace(-0.82, 0.82, 25)
    cable_pts = [[0.0, u * 0.67, z_at(abs(u)) + 0.018 + 0.008 * math.cos(0.5 * math.pi * (u / 0.82))] for u in us_c]
    sweep_curve(m, cable_pts, 0.0048, 0.0065, uv_sinew, n_sides=10)
    for bf in (-0.50, -0.24, 0.24, 0.50):
        zb = z_at(abs(bf))
        sweep_curve(m, [[0.0, bf * 0.67, zb + 0.004], [0.0, bf * 0.67, zb + 0.026]], 0.009, 0.015, uv_bone, n_sides=10)
    # Nephrite horizon-eye disc inlaid on +Z riser front
    sweep_curve(m, [[0.0, 0.0, 0.014], [0.0, 0.0, 0.022]], [0.018, 0.013], [0.014, 0.010], uv_nephrite, n_sides=12)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_hueru_baleen_recurve_bow',
        'label': 'Hueru-Kuran Sinew-Cable Baleen Recurve Bow',
        'hand': 'L', 'kind': 'bow', 'glb': 'pieces/props/msh_hueru_baleen_recurve_bow.glb', 'grip': 'fist',
        'people': 'hueru_kuran', 'culture_label': 'Hueru-Kuran', 'subset': 'Hueru-Kuran Arms',
        'src': 'build_arsenal_bows_projectiles.py', 'arrow_arm': 1.65, 'string': string_arr, 'arrow': 'arrow',
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 5. msh_painted_returning_kylies (painted_men, mace, 0.68m)
def build_painted_returning_kylies():
    atlas = PbrAtlas512()
    atlas.set_hero_base('rock.danxia.handstencils.b', tint=(1.04, 0.90, 0.80), contrast=1.18, rough_bias=0.02, repeat_y=2.2, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    # Polychrome Arnhem rarrk cross-hatching + concentric gypsum/ochre elbow waterhole rings!
    cols = [(194, 54, 30, 240), (244, 236, 214, 242), (218, 160, 48, 235), (56, 156, 140, 235)]
    for b in range(9):
        y0, y1 = b * 56, (b + 1) * 56
        c0 = cols[b % 4]
        for k in range(-120, 280, 9):
            hd.line([(k, y0), (k + 56 if b % 2 == 0 else k - 56, y1)], fill=c0, width=2)
        hd.line([(0, y0), (256, y0)], fill=(244, 238, 222, 248), width=3)
        hd.line([(0, y0 + 3), (256, y0 + 3)], fill=(28, 25, 24, 240), width=2)
    for r, col in ((62, (28, 26, 26, 248)), (48, (244, 238, 220, 248)), (34, (194, 54, 30, 248)), (18, (56, 156, 140, 248))):
        hd.ellipse([128 - r, 236 - r, 128 + r, 236 + r], outline=col, width=5)
    atlas.overlay_hero_art(hero_im, rough_val=0.58, bump_strength=3.0)

    uv_resin = atlas.set_slot(0, 'leather.cuir_bouilli', tint=(0.26, 0.18, 0.15), contrast=1.15)
    uv_sinew = atlas.set_slot(1, 'fibre.rope', tint=(0.82, 0.68, 0.48), contrast=1.15)

    m = SculptMesh()
    # Wide asymmetrical airfoil-section war-boomerang (kylie / karli, 0.68m: y = -0.12 grip wing tip to y = +0.56 upper wing tip)
    # Convex elbow curve faces forward (+Z = +0.145m at y = +0.23m), concave inner belly faces -Z!
    ts = np.linspace(0.0, 1.0, 62)
    sp_yz, ed_yz, th = [], [], []
    # Smooth Bezier centerline from (-0.12, -0.02) -> grip (0.0, 0.0) -> convex elbow (+0.23, +0.128) -> distal tip (+0.56, -0.055)
    p0 = np.array([-0.022, -0.12])
    p1 = np.array([+0.025, +0.04])
    p2 = np.array([+0.235, +0.25])
    p3 = np.array([-0.055, +0.56])
    for t in ts:
        mt = 1.0 - t
        ctr = (mt ** 3) * p0 + 3 * (mt ** 2) * t * p1 + 3 * mt * (t ** 2) * p2 + (t ** 3) * p3
        # Tangent along (z, y)
        dctr = 3 * (mt ** 2) * (p1 - p0) + 6 * mt * t * (p2 - p1) + 3 * (t ** 2) * (p3 - p2)
        nrm_zy = np.array([dctr[1], -dctr[0]])  # Points toward +Z convex outer edge!
        nrm_zy /= max(1e-6, np.linalg.norm(nrm_zy))
        # Asymmetric kylie chord width: broader across the elbow & upper striking wing (up to 7.6 cm wide!)
        end_taper = math.sin(math.pi * max(0.02, min(0.98, t))) ** 0.42
        w_half = (0.024 + 0.015 * math.sin(math.pi * (t ** 0.85))) * end_taper
        sp_yz.append((ctr[0] - nrm_zy[0] * w_half, ctr[1] - nrm_zy[1] * w_half))
        ed_yz.append((ctr[0] + nrm_zy[0] * w_half, ctr[1] + nrm_zy[1] * w_half))
        th.append((0.015 + 0.004 * math.sin(math.pi * t)) * end_taper + 0.002)
    add_blade_loft(m, sp_yz, ed_yz, th, PbrAtlas512.UV_HERO, fuller=0.05, diamond_sharp=0.12, asym_camber=0.75)

    # Spinifex-resin & sinew grip band around [0, -0.045..+0.045, 0] so the fist seats cleanly!
    sweep_curve(m, [[0.0, y, -0.004 + 0.14 * y] for y in np.linspace(-0.045, 0.045, 8)],
                0.023, 0.011, uv_sinew, n_sides=14, flute_amp=0.05, flute_freq=6)
    sweep_curve(m, [[0.0, -0.118, -0.021], [0.0, -0.088, -0.015]], [0.013, 0.019], [0.007, 0.009], uv_resin, n_sides=12)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_painted_returning_kylies',
        'label': 'Painted Men Rarrk War-Kylie Boomerang',
        'hand': 'R', 'kind': 'mace', 'glb': 'pieces/props/msh_painted_returning_kylies.glb', 'grip': 'fist',
        'people': 'painted_men', 'culture_label': 'Painted Men', 'subset': 'Payntja-Mana Arms',
        'src': 'build_arsenal_bows_projectiles.py', 'support': [0.0, -0.08, 0.0, 0.0, 0.18, 0.06], 'blade': [0.16, 0.56],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 6. msh_dasri_jabal_reflex_bow (dasri, bow, 1.32m)
def build_dasri_jabal_reflex_bow():
    atlas = PbrAtlas512()
    atlas.set_hero_base('dasri/sadu-desert-horn', tint=(1.04, 0.96, 0.90), contrast=1.18, rough_bias=-0.10, repeat_y=2.8, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    gold_im = Image.new('L', (256, 512), 0)
    hd = ImageDraw.Draw(hero_im)
    gd = ImageDraw.Draw(gold_im)
    # Painted crimson, charcoal-black & gold Bedouin-Apache chevron bands!
    palette = [(186, 34, 28, 240), (24, 22, 24, 242), (218, 174, 62, 248), (238, 228, 204, 235)]
    for k, y0 in enumerate(range(24, 488, 34)):
        col = palette[k % 4]
        pts = [(0, y0 + 18), (128, y0 - 10), (256, y0 + 18), (256, y0 + 32), (128, y0 + 4), (0, y0 + 32)]
        hd.polygon(pts, fill=col)
        if k % 4 == 2:
            gd.polygon(pts, fill=230)
    atlas.overlay_hero_art(hero_im, rough_val=0.36, bump_strength=2.6, met_pil=gold_im)

    uv_leather = atlas.set_slot(0, 'leather.polished', tint=(0.68, 0.22, 0.16), contrast=1.15)
    uv_horn = atlas.set_slot(1, 'armor.lamellar.horn', tint=(0.24, 0.22, 0.20), contrast=1.2, rough_bias=-0.24)
    uv_brass = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.12, 0.92, 0.46), metallic=0.90, rough_bias=-0.28)
    uv_bone = atlas.set_slot(3, 'plaster.ganch.carved', tint=(0.95, 0.91, 0.80), contrast=0.90)

    m = SculptMesh()
    # Deeply sculpted recurved horse/camel-outrider horn-and-sinew reflex bow (1.32m, half_len = 0.66m)
    string_arr, z_at = build_symmetric_bow_limbs(
        m, half_len=0.66, nock_frac=0.906,
        z_func_raw=lambda u: 0.36 * u * ((1.0 - u) ** 2) - 0.27 * (u ** 2) + 0.175 * (u ** 4),
        rz_fn=lambda u: 0.012 * (1.0 - 0.30 * u) + 0.0035,
        rx_fn=lambda u: 0.021 * (1.0 + 0.18 * math.sin(math.pi * min(1.0, u / 0.72))) * (1.0 - 0.55 * (u ** 2.0)) + 0.0035,
        uv_limb=PbrAtlas512.UV_HERO, uv_nock=uv_bone, uv_riser=uv_leather,
        target_z_nock=-0.100, band_fracs=(0.20, 0.48, 0.74), uv_band=uv_brass, riser_half=0.080
    )
    # Bone-stiffened siyah cheek plates & dark horn string-bridges at u = 0.78
    for sgn in (1.0, -1.0):
        zb = z_at(0.78)
        sweep_curve(m, [[0.0, sgn * 0.505, zb - 0.006], [0.0, sgn * 0.525, zb - 0.012]], 0.011, 0.015, uv_horn, n_sides=10)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_dasri_jabal_reflex_bow',
        'label': 'Dasri Jabal Horn-and-Sinew Reflex Bow',
        'hand': 'L', 'kind': 'bow', 'glb': 'pieces/props/msh_dasri_jabal_reflex_bow.glb', 'grip': 'fist',
        'people': 'dasri', 'culture_label': 'Dasri Confederacy', 'subset': 'Dasri Arms',
        'src': 'build_arsenal_bows_projectiles.py', 'arrow_arm': 1.65, 'string': string_arr, 'arrow': 'arrow',
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 7. msh_jimjam_chakram_bow (jimjam, bow, 1.38m)
def build_jimjam_chakram_bow():
    atlas = PbrAtlas512()
    # Watered wootz steel limbs inlaid with gold koftgari scrollwork!
    atlas.set_hero_base('shumari/shamshir-watered-steel', tint=(0.88, 0.90, 0.95), contrast=1.20, metallic=0.88,
                        rough_bias=-0.28, rough_scale=0.65, repeat_y=2.5, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 235)
    hd = ImageDraw.Draw(hero_im)
    for yk in range(28, 490, 44):
        hd.ellipse([86, yk, 170, yk + 28], outline=(228, 186, 72, 245), width=4)
        hd.line([(60, yk + 14), (196, yk + 14)], fill=(228, 186, 72, 225), width=2)
    atlas.overlay_hero_art(hero_im, rough_val=0.28, bump_strength=2.5, met_pil=met_im)

    uv_zari = atlas.set_slot(0, 'jimjam/three-wheels-zari', tint=(1.04, 0.98, 0.92), contrast=1.2, metallic=0.35)
    uv_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.15, 0.94, 0.46), metallic=0.92, rough_bias=-0.30)
    uv_steel = atlas.set_slot(2, 'metal.steel.hammered', tint=(0.92, 0.94, 0.98), metallic=0.92, rough_bias=-0.32)

    m = SculptMesh()
    # 1.38m Indo-Persian steel-and-brass twin-limb kaman bow (half_len = 0.69m)
    string_arr, z_at = build_symmetric_bow_limbs(
        m, half_len=0.69, nock_frac=0.910,
        z_func_raw=lambda u: 0.28 * u * ((1.0 - u) ** 2) - 0.23 * (u ** 2) + 0.14 * (u ** 4),
        rz_fn=lambda u: 0.0095 * (1.0 - 0.35 * u) + 0.0028,
        rx_fn=lambda u: 0.020 * (1.0 - 0.52 * (u ** 1.6)) + 0.0035,
        uv_limb=PbrAtlas512.UV_HERO, uv_nock=uv_brass, uv_riser=uv_zari,
        target_z_nock=-0.096, band_fracs=(0.16, 0.44, 0.72), uv_band=uv_brass, riser_half=0.085
    )
    # Decorative toothed brass GEAR-CHAKRAM handguard ring mounted on the +Z front of the riser!
    # Placed in the YZ plane (axis='x', plus thin concentric steel razor outer rim) projecting forward (+Z) around the fist!
    add_torus_ring(m, [0.0, 0.0, 0.044], major_r=0.086, minor_r=0.0075, axis='x', uv_rect=uv_brass,
                   n_maj=26, n_min=8, tooth_amp=0.11, tooth_n=13)
    add_torus_ring(m, [0.0, 0.0, 0.044], major_r=0.098, minor_r=0.0035, axis='x', uv_rect=uv_steel, n_maj=24, n_min=6)
    # Brass mounting struts joining chakram ring cleanly to upper/lower riser collars (leaving [0,0,0] fist space open!)
    for sy in (-1.0, 1.0):
        sweep_curve(m, [[0.0, sy * 0.082, 0.006], [0.0, sy * 0.084, 0.044]], 0.010, 0.011, uv_brass, n_sides=10)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_jimjam_chakram_bow',
        'label': 'Jimjam Brass Chakram-Guard Steel Kaman Bow',
        'hand': 'L', 'kind': 'bow', 'glb': 'pieces/props/msh_jimjam_chakram_bow.glb', 'grip': 'fist',
        'people': 'jimjam', 'culture_label': 'Jimjam', 'subset': 'Jimjam Concordance Arms',
        'src': 'build_arsenal_bows_projectiles.py', 'arrow_arm': 1.65, 'string': string_arr, 'arrow': 'arrow',
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 8. msh_hykkousoi_toxotes_horn_bow (hykkousoi, bow, 1.30m)
def build_hykkousoi_toxotes_horn_bow():
    atlas = PbrAtlas512()
    # Annulated Cretan/Scythian ibex-horn limbs with transverse growth ridges!
    atlas.set_hero_base('armor.lamellar.horn', tint=(0.42, 0.36, 0.28), contrast=1.22, rough_bias=-0.16, repeat_y=3.0, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    for yk in range(8, 504, 14):
        hd.line([(0, yk), (256, yk)], fill=(24, 20, 16, 195), width=3)
        hd.line([(0, yk + 4), (256, yk + 4)], fill=(142, 122, 92, 140), width=2)
    atlas.overlay_hero_art(hero_im, rough_val=0.40, bump_strength=3.0)

    uv_meander = atlas.set_slot(0, 'hykkousoi/nacre-meander-inlay', tint=(1.0, 1.0, 1.0), contrast=1.2, metallic=0.45)
    uv_bronze = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.06, 0.84, 0.48), metallic=0.90, rough_bias=-0.26)
    uv_wave = atlas.set_slot(2, 'hykkousoi/wind-wave-border', tint=(1.0, 1.0, 1.0), contrast=1.18)

    m = SculptMesh()
    # Iconic Scythian/Cretan double-curved sigma ("Cupid's bow") profile: set-back riser, bold +Z limb bellies, sharp recurved -Z tips!
    string_arr, z_at = build_symmetric_bow_limbs(
        m, half_len=0.65, nock_frac=0.912,
        z_func_raw=lambda u: 0.62 * (u ** 1.35) * ((1.0 - u) ** 1.65) - 0.28 * (u ** 2.6),
        rz_fn=lambda u: 0.0155 * (1.0 - 0.42 * u) + 0.003,
        rx_fn=lambda u: 0.0175 * (1.0 - 0.44 * u) + 0.003,
        uv_limb=PbrAtlas512.UV_HERO, uv_nock=uv_bronze, uv_riser=uv_meander,
        target_z_nock=-0.098, band_fracs=(0.16, 0.40, 0.68), uv_band=uv_bronze,
        flute_amp=0.05, flute_freq=8, riser_half=0.082
    )
    # Curled bronze ibex/swan finial tips beyond the nocks!
    for sgn in (1.0, -1.0):
        yn = 0.65 * 0.912
        zn = z_at(0.912)
        sweep_curve(m, [[0.0, sgn * yn, zn], [0.0, sgn * 0.635, zn + 0.018], [0.0, sgn * 0.650, zn + 0.036]],
                    [0.009, 0.0065, 0.003], [0.009, 0.0065, 0.003], uv_bronze, n_sides=10)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_hykkousoi_toxotes_horn_bow',
        'label': 'Hykkousoi Toxotes Ibex-Horn Composite Bow',
        'hand': 'L', 'kind': 'bow', 'glb': 'pieces/props/msh_hykkousoi_toxotes_horn_bow.glb', 'grip': 'fist',
        'people': 'hykkousoi', 'culture_label': 'Hykkousoi', 'subset': 'Hykkousoi Panoply',
        'src': 'build_arsenal_bows_projectiles.py', 'arrow_arm': 1.65, 'string': string_arr, 'arrow': 'arrow',
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 9. msh_isl_stingray_longbow (islanders, bow, 1.58m)
def build_isl_stingray_longbow():
    atlas = PbrAtlas512()
    # Dense dark black-palm stave inlaid with luminous diamond nacre shell lozenges!
    atlas.set_hero_base('wood.kundal.abysslac', tint=(0.56, 0.42, 0.34), contrast=1.22, rough_bias=-0.16, repeat_y=3.0, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 0)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    for yk in range(36, 484, 52):
        pts = [(128, yk - 14), (150, yk), (128, yk + 14), (106, yk)]
        hd.polygon(pts, fill=(218, 242, 238, 245), outline=(140, 210, 198, 255))
        md.polygon(pts, fill=140)
    atlas.overlay_hero_art(hero_im, rough_val=0.22, bump_strength=2.2, met_pil=met_im)

    uv_ikat = atlas.set_slot(0, 'islander/kautoa-hinggi-ikat', tint=(1.04, 0.98, 0.94), contrast=1.2)
    uv_sennit = atlas.set_slot(1, 'fibre.rope', tint=(0.82, 0.64, 0.38), contrast=1.2)
    uv_nacre = atlas.set_slot(2, 'stone.ammolite.opalshell', tint=(0.72, 0.96, 0.98), contrast=1.2, metallic=0.35, rough_bias=-0.35)
    uv_bone = atlas.set_slot(3, 'plaster.ganch.carved', tint=(0.96, 0.93, 0.84), contrast=0.90)

    m = SculptMesh()
    # 1.58m Ring Sea black-palm sea-bow bound in braided sennit coir & stingray-spine spurs (half_len = 0.79m)
    string_arr, z_at = build_symmetric_bow_limbs(
        m, half_len=0.79, nock_frac=0.939,
        z_func_raw=lambda u: -0.095 * (u ** 1.95),
        rz_fn=lambda u: 0.0155 * (1.0 - 0.56 * (u ** 1.45)) + 0.0025,
        rx_fn=lambda u: 0.0205 * (1.0 - 0.60 * (u ** 1.45)) + 0.0025,
        uv_limb=PbrAtlas512.UV_HERO, uv_nock=uv_sennit, uv_riser=uv_ikat,
        target_z_nock=-0.092, d_section=0.70, band_fracs=(0.16, 0.34, 0.54, 0.74), uv_band=uv_sennit, riser_half=0.095
    )
    # Barbed pale stingray-spine / bone finials extending from +-0.742 to +-0.790!
    for sgn in (1.0, -1.0):
        sweep_curve(m, [[0.0, sgn * 0.742, z_at(0.939)], [0.0, sgn * 0.790, z_at(1.0) - 0.004]],
                    [0.0085, 0.0018], [0.0085, 0.0018], uv_bone, n_sides=10)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_isl_stingray_longbow',
        'label': 'Ring Sea Black-Palm & Nacre Longbow',
        'hand': 'L', 'kind': 'bow', 'glb': 'pieces/props/msh_isl_stingray_longbow.glb', 'grip': 'fist',
        'people': 'islanders', 'culture_label': 'Ring Sea Islanders', 'subset': 'Islander Arms',
        'src': 'build_arsenal_bows_projectiles.py', 'arrow_arm': 1.65, 'string': string_arr, 'arrow': 'arrow',
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 10. msh_khaayken_whale_harpoon (khaayken, spear, 1.95m, WITH Tassel_0!)
def build_khaayken_whale_harpoon():
    atlas = PbrAtlas512()
    # Dark hammered Qoold Lheek meteoric-iron toggle head with scrimshawed mammoth-ivory socket!
    atlas.set_hero_base('metal.steel.hammered', tint=(0.56, 0.60, 0.68), contrast=1.25, metallic=0.88,
                        rough_bias=-0.22, rough_scale=0.70, repeat_y=2.0, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    # Mammoth-ivory socket collar at base of hero map with dark scrimshawed Amur scroll lines
    hd.rectangle([0, 340, 256, 512], fill=(228, 214, 184, 248))
    for yk in (368, 418, 468):
        hd.line([(16, yk), (240, yk)], fill=(38, 30, 24, 225), width=4)
    atlas.overlay_hero_art(hero_im, met_val=0.10, rough_val=0.38, bump_strength=2.6)

    uv_ivory = atlas.set_slot(0, 'plaster.ganch.carved', tint=(0.94, 0.88, 0.74), contrast=0.95, rough_bias=-0.14)
    uv_lamellar = atlas.set_slot(1, 'khaayken/ivory-bog-iron-lamellar', tint=(1.0, 0.98, 0.94), contrast=1.2)
    uv_fur = atlas.set_slot(2, 'khaayken/amur-scroll-fur-mosaic', tint=(1.0, 0.98, 0.94), contrast=1.18)
    uv_hide = atlas.set_slot(3, 'hide.sealslick.oiled', tint=(0.48, 0.36, 0.28), contrast=1.15)
    uv_rope = atlas.set_slot(4, 'fibre.rope', tint=(0.38, 0.30, 0.24), contrast=1.2)

    m = SculptMesh()
    # 1.95 m mammoth-ivory & meteoric-iron toggle whale-harpoon (y = -0.682 ice-pick butt to y = +1.268 toggle blade)
    sweep_curve(m, [[0.0, y, 0.0] for y in (-0.682, -0.63, -0.54)], [0.003, 0.019, 0.017], [0.003, 0.019, 0.017], uv_ivory, n_sides=12)
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.54, 0.72, 16)], 0.0180, 0.0180, uv_lamellar, n_sides=14)
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.10, 0.14, 7)], 0.0205, 0.0205, uv_fur, n_sides=14)
    # Heavy braided seal-hide line-coil on upper shaft (y = 0.50 .. 0.69)
    for yc in np.linspace(0.51, 0.68, 8):
        sweep_curve(m, [[0.0, yc - 0.009, 0.0], [0.0, yc + 0.009, 0.0]], 0.025, 0.025, uv_rope, n_sides=16)
    # Curved mammoth-ivory socket & thick ivory foreshaft (y = 0.72 .. 1.03)
    sweep_curve(m, [[0.0, 0.72, 0.0], [0.0, 0.78, 0.0], [0.0, 0.84, 0.0]], [0.020, 0.028, 0.019], [0.020, 0.028, 0.019], uv_ivory, n_sides=14)
    sweep_curve(m, [[0.0, y, 0.004 * math.sin(math.pi * (y - 0.84) / 0.19)] for y in np.linspace(0.84, 1.03, 7)],
                [0.016, 0.015, 0.014, 0.013, 0.013, 0.012, 0.011], 0.013, uv_ivory, n_sides=12)
    # Twin ivory toggling spurs + broad meteoric-iron harpoon head (y = 1.02 .. 1.268)
    for sz in (-1.0, 1.0):
        sweep_curve(m, [[0.0, 1.08, 0.0], [0.0, 1.02, sz * 0.028], [0.0, 0.97, sz * 0.052]],
                    [0.014, 0.009, 0.0025], [0.012, 0.008, 0.0025], uv_ivory, n_sides=10)
    sp_m = [(-0.016, 1.03), (-0.042, 1.09), (-0.030, 1.17), (-0.014, 1.23), (0.0, 1.268)]
    ed_m = [(0.016, 1.03), (0.042, 1.09), (0.030, 1.17), (0.014, 1.23), (0.0, 1.268)]
    add_blade_loft(m, sp_m, ed_m, [0.015, 0.013, 0.009, 0.005, 0.0012], PbrAtlas512.UV_HERO, fuller=0.22, diamond_sharp=0.35)

    # Dynamic Tassel_0 -> Tassel_0_tip: braided seal-hide line + carved mammoth-ivory & oiled seal-bladder drag float!
    l1, l2 = 0.145, 0.215
    m1 = SculptMesh()
    sweep_curve(m1, [[0.0, 0.0, z] for z in np.linspace(-0.003, l1 + 0.003, 9)], 0.0085, 0.0085, uv_rope, n_sides=10)
    sweep_curve(m1, [[0.0, 0.0, l1 - 0.018], [0.0, 0.0, l1 + 0.005]], [0.014, 0.011], [0.014, 0.011], uv_ivory, n_sides=10)
    m2 = SculptMesh()
    zs_f = np.linspace(-0.003, 0.165, 13)
    rf = [0.009 + 0.034 * math.sin(math.pi * max(0.0, min(1.0, (z + 0.003) / 0.168))) ** 0.80 for z in zs_f]
    sweep_curve(m2, [[0.0, 0.0, z] for z in zs_f], rf, [r * 0.88 for r in rf], uv_hide, n_sides=14)
    sweep_curve(m2, [[0.0, 0.0, 0.158], [0.0, 0.0, l2]], [0.016, 0.003], [0.016, 0.003], uv_ivory, n_sides=10)

    P, N, UV, T = m.finalize()
    tassel_spec = {'translation': [0.010, 0.68, 0.025], 'l1': l1, 'l2': l2, 'seg1': m1.finalize(), 'seg2': m2.finalize()}
    entry = {
        'id': 'msh_khaayken_whale_harpoon',
        'label': 'Khaayken Mammoth-Ivory & Meteoric Harpoon',
        'hand': 'R', 'kind': 'spear', 'glb': 'pieces/props/msh_khaayken_whale_harpoon.glb', 'grip': 'fist',
        'people': 'khaayken', 'culture_label': 'Khaayken', 'subset': 'Khaayken Arms',
        'src': 'build_arsenal_bows_projectiles.py', 'support': [0.0, 0.25, 0.0, 0.0, 0.72, 0.0], 'blade': [0.84, 1.268],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, tassel_spec


# 11. msh_geo_quartz_sling_staff (geomancers, spear, 1.68m, WITH Tassel_0!)
def build_geo_quartz_sling_staff():
    atlas = PbrAtlas512()
    # Luminous piezo-quartz crystal & brass geodetic survey vernier!
    atlas.set_hero_base('stone.ammolite.opalshell', tint=(0.82, 0.96, 1.08), contrast=1.22, metallic=0.25,
                        rough_bias=-0.42, repeat_y=1.8, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    for k in range(8):
        y0 = 40 + k * 56
        hd.line([(20, y0), (128, y0 - 28), (236, y0 + 12)], fill=(238, 252, 255, 190), width=4)
    atlas.overlay_hero_art(hero_im, rough_val=0.14, bump_strength=2.4)

    uv_shaft = atlas.set_slot(0, 'wood.totem.adzed.b', tint=(0.48, 0.42, 0.38), contrast=1.18)
    uv_strata = atlas.set_slot(1, 'geomancers/circuit-strata-trim', tint=(1.04, 1.02, 0.98), contrast=1.2, metallic=0.40)
    uv_brass = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.15, 0.92, 0.46), metallic=0.92, rough_bias=-0.30)
    uv_leather = atlas.set_slot(3, 'leather.polished', tint=(0.48, 0.30, 0.18), contrast=1.15)
    uv_rope = atlas.set_slot(4, 'fibre.rope', tint=(0.66, 0.50, 0.34), contrast=1.15)

    m = SculptMesh()
    # 1.68 m Geodetic Lithomancer brass-forked staff-sling (y = -0.58 plumb-bob ferrule to y = +1.10 brass Y-fork)
    sweep_curve(m, [[0.0, y, 0.0] for y in (-0.58, -0.52, -0.45)], [0.003, 0.022, 0.017], [0.003, 0.022, 0.017], uv_brass, n_sides=8)
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.45, 0.88, 16)], 0.0165, 0.0165, uv_shaft, n_sides=8)
    for yb0, yb1 in ((-0.10, 0.12), (0.42, 0.58)):
        sweep_curve(m, [[0.0, yb0, 0.0], [0.0, yb1, 0.0]], 0.0182, 0.0182, uv_strata, n_sides=12)
    # Calibrated brass Y-fork & top release hook (y = 0.87 .. 1.10)
    sweep_curve(m, [[0.0, 0.87, 0.0], [0.0, 0.94, 0.0]], [0.019, 0.025], [0.019, 0.025], uv_brass, n_sides=12)
    for sz in (-1.0, 1.0):
        pts_fk = [[0.0, 0.93, 0.0], [0.0, 0.99, sz * 0.044], [0.0, 1.065, sz * 0.052], [0.0, 1.10, sz * 0.036]]
        sweep_curve(m, pts_fk, [0.015, 0.012, 0.010, 0.006], [0.012, 0.010, 0.009, 0.006], uv_brass, n_sides=10)
    # Central forward release hook pin
    sweep_curve(m, [[0.0, 1.065, 0.036], [0.0, 1.095, 0.056], [0.0, 1.078, 0.068]], [0.007, 0.005, 0.003], 0.005, uv_brass, n_sides=8)

    tassel_spec = make_sling_tassel(
        attach_xyz=[0.0, 1.06, 0.022], l1=0.155, l2=0.185,
        uv_cord=uv_rope, uv_pouch=uv_leather, uv_ammo=PbrAtlas512.UV_HERO,
        ammo_rx=0.034, ammo_ry=0.034, ammo_rz=0.040, faceted=True
    )
    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_geo_quartz_sling_staff',
        'label': 'Geomancer Brass-Forked Piezo-Quartz Staff-Sling',
        'hand': 'R', 'kind': 'spear', 'glb': 'pieces/props/msh_geo_quartz_sling_staff.glb', 'grip': 'fist',
        'people': 'geomancers', 'culture_label': 'Geomancers', 'subset': 'Lithomancer Guild Arms',
        'src': 'build_arsenal_bows_projectiles.py', 'support': [0.0, 0.22, 0.0, 0.0, 0.65, 0.0], 'blade': [0.86, 1.10],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, tassel_spec


# 12. msh_caravan_desert_bow (catch_twins_caravaneers, bow, 1.36m)
def build_caravan_desert_bow():
    atlas = PbrAtlas512()
    atlas.set_hero_base('wood.totem.adzed', tint=(0.86, 0.60, 0.34), contrast=1.16, rough_bias=-0.08, repeat_y=2.8, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    # Laminated dark horn belly stripe + stitched dyed camel-leather diamond bindings
    hd.rectangle([92, 0, 164, 512], fill=(38, 30, 26, 225))
    for yk in range(44, 476, 68):
        hd.rectangle([0, yk, 256, yk + 22], fill=(168, 68, 36, 220))
        hd.line([(0, yk + 3), (256, yk + 3)], fill=(232, 192, 96, 235), width=2)
        hd.line([(0, yk + 19), (256, yk + 19)], fill=(232, 192, 96, 235), width=2)
    atlas.overlay_hero_art(hero_im, rough_val=0.44, bump_strength=2.2)

    uv_camel = atlas.set_slot(0, 'leather.buckskin', tint=(0.82, 0.48, 0.26), contrast=1.18)
    uv_mudcloth = atlas.set_slot(1, 'bandits/desert-bandolier-mudcloth', tint=(1.04, 0.96, 0.88), contrast=1.18)
    uv_brass = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.10, 0.88, 0.46), metallic=0.88, rough_bias=-0.24)
    uv_bone = atlas.set_slot(3, 'plaster.ganch.carved', tint=(0.95, 0.90, 0.78), contrast=0.90)

    m = SculptMesh()
    string_arr, z_at = build_symmetric_bow_limbs(
        m, half_len=0.68, nock_frac=0.912,
        z_func_raw=lambda u: 0.26 * u * ((1.0 - u) ** 2) - 0.22 * (u ** 2) + 0.13 * (u ** 4),
        rz_fn=lambda u: 0.013 * (1.0 - 0.36 * u) + 0.003,
        rx_fn=lambda u: 0.021 * (1.0 - 0.50 * (u ** 1.7)) + 0.0035,
        uv_limb=PbrAtlas512.UV_HERO, uv_nock=uv_bone, uv_riser=uv_camel,
        target_z_nock=-0.094, band_fracs=(0.22, 0.52, 0.76), uv_band=uv_brass, riser_half=0.086
    )
    sweep_curve(m, [[0.0, -0.11, z_at(0.16)], [0.0, -0.075, z_at(0.11)]], 0.0165, 0.023, uv_mudcloth, n_sides=14)
    sweep_curve(m, [[0.0, +0.075, z_at(0.11)], [0.0, +0.11, z_at(0.16)]], 0.0165, 0.023, uv_mudcloth, n_sides=14)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_caravan_desert_bow',
        'label': 'Caravaneer Tamarisk & Horn Outrider Bow',
        'hand': 'L', 'kind': 'bow', 'glb': 'pieces/props/msh_caravan_desert_bow.glb', 'grip': 'fist',
        'people': 'catch_twins_caravaneers', 'culture_label': 'Caravaneers of the Catch & The Twins',
        'subset': 'Caravaneer Arms', 'src': 'build_arsenal_bows_projectiles.py',
        'arrow_arm': 1.65, 'string': string_arr, 'arrow': 'arrow',
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 13. msh_kimr_aurochs_horn_bow (kimr, bow, 1.38m)
def build_kimr_aurochs_horn_bow():
    atlas = PbrAtlas512()
    # Twin Aurochs horns painted with Minoan-Anatolian kaolin-white & madder-red running wave spirals!
    atlas.set_hero_base('armor.lamellar.horn', tint=(0.30, 0.25, 0.22), contrast=1.20, rough_bias=-0.22, repeat_y=2.6, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    for cy_s in range(46, 480, 72):
        pts = [(128 + (3.5 + 2.6 * t) * math.cos(t), cy_s + (3.5 + 2.6 * t) * math.sin(t)) for t in np.linspace(0, 3.1 * math.pi, 42)]
        hd.line(pts, fill=(242, 236, 224, 245), width=5)
        hd.ellipse([116, cy_s - 10, 140, cy_s + 10], fill=(182, 52, 42, 240))
    atlas.overlay_hero_art(hero_im, rough_val=0.35, bump_strength=2.8)

    uv_mosaic = atlas.set_slot(0, 'kimr/turquoise-spondylus-mosaic', tint=(1.0, 1.0, 1.0), contrast=1.2)
    uv_madder = atlas.set_slot(1, 'kimr/madder-labyrinth-weave', tint=(1.04, 0.98, 0.94), contrast=1.18)
    uv_bronze = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.08, 0.82, 0.46), metallic=0.90, rough_bias=-0.28)

    m = SculptMesh()
    # Twin sweeping Aurochs-horn arches socketed into a heavy repousse bronze Labyrinth center sleeve (1.38m)
    string_arr, z_at = build_symmetric_bow_limbs(
        m, half_len=0.69, nock_frac=0.906,
        z_func_raw=lambda u: 0.44 * (u ** 1.2) * ((1.0 - u) ** 1.8) - 0.25 * (u ** 2.3),
        rz_fn=lambda u: 0.0185 * (1.0 - 0.56 * (u ** 1.3)) + 0.0025,
        rx_fn=lambda u: 0.0195 * (1.0 - 0.56 * (u ** 1.3)) + 0.0025,
        uv_limb=PbrAtlas512.UV_HERO, uv_nock=uv_bronze, uv_riser=uv_bronze,
        target_z_nock=-0.100, band_fracs=(0.20, 0.48), uv_band=uv_mosaic, riser_half=0.095
    )
    # Minoan double-axe (labrys) flanged bronze crest cheeks on the +Z front of the riser sleeve!
    sp_lb = [(0.012, -0.055), (0.012, 0.0), (0.012, 0.055)]
    ed_lb = [(0.042, -0.072), (0.024, 0.0), (0.042, 0.072)]
    add_blade_loft(m, sp_lb, ed_lb, [0.016, 0.012, 0.016], uv_bronze, fuller=0.10, diamond_sharp=0.25)
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.048, 0.048, 7)], 0.0215, 0.0225, uv_madder, n_sides=14)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_kimr_aurochs_horn_bow',
        'label': 'Kimr Twin Aurochs-Horn Labyrinth Bow',
        'hand': 'L', 'kind': 'bow', 'glb': 'pieces/props/msh_kimr_aurochs_horn_bow.glb', 'grip': 'fist',
        'people': 'kimr', 'culture_label': 'Kimr (Labyrinth Canyon)', 'subset': 'Kimr Labyrinth Arms',
        'src': 'build_arsenal_bows_projectiles.py', 'arrow_arm': 1.65, 'string': string_arr, 'arrow': 'arrow',
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 14. msh_lizardman_jade_atlatl_dart (lizardmen, spear, 0.98m)
def build_lizardman_jade_atlatl_dart():
    atlas = PbrAtlas512()
    # Carved emerald-jade feathered-serpent body with Shang bronze leiwen scroll collars!
    atlas.set_hero_base('stone.ammolite.opalshell', tint=(0.22, 0.96, 0.54), contrast=1.22, rough_bias=-0.36, repeat_y=2.4, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    gold_im = Image.new('L', (256, 512), 0)
    hd = ImageDraw.Draw(hero_im)
    gd = ImageDraw.Draw(gold_im)
    # Carved Shang-Mesoamerican serpent scales & gold-bronze leiwen fret ridges
    for yk in range(24, 488, 36):
        for xk in (48, 128, 208):
            hd.arc([xk - 34, yk, xk + 34, yk + 42], start=0, end=180, fill=(14, 62, 38, 225), width=4)
        if yk in (96, 276, 420):
            hd.rectangle([0, yk, 256, yk + 16], fill=(196, 158, 68, 240))
            gd.rectangle([0, yk, 256, yk + 16], fill=225)
    atlas.overlay_hero_art(hero_im, rough_val=0.22, bump_strength=3.0, met_pil=gold_im)

    uv_bronze = atlas.set_slot(0, 'lizardmen/shang-leiwen-lamellar', tint=(1.05, 0.96, 0.78), contrast=1.2, metallic=0.78, rough_bias=-0.18)
    uv_obsidian = atlas.set_slot(1, 'stone.obsidian.pancake_flaked', tint=(0.45, 0.48, 0.55), contrast=1.3, rough_bias=-0.40)
    uv_reed = atlas.set_slot(2, 'wood.beam', tint=(0.86, 0.74, 0.46), contrast=1.15)
    uv_quetzal = atlas.set_slot(3, 'plumage.feathers.raptor', tint=(0.26, 0.95, 0.62), contrast=1.25)
    uv_gold = atlas.set_slot(4, 'armor.lamellar.bronze', tint=(1.16, 0.92, 0.44), metallic=0.92, rough_bias=-0.30)

    m = SculptMesh()
    # Exact 0.98 m total length (y = -0.42 serpent-spur rear to y = +0.56 barbed obsidian dart tip)!
    # A. Carved emerald-jade & Shang-bronze feathered-serpent atlatl (y = -0.42 .. +0.12)
    ys_a = np.linspace(-0.42, 0.12, 22)
    pts_a = [[0.0, y, -0.010 * math.sin(math.pi * (y + 0.42) / 0.54)] for y in ys_a]
    rz_a = [0.013 + 0.007 * math.sin(math.pi * (y + 0.42) / 0.54) for y in ys_a]
    rx_a = [0.018 + 0.010 * math.sin(math.pi * (y + 0.42) / 0.54) for y in ys_a]
    sweep_curve(m, pts_a, rz_a, rx_a, PbrAtlas512.UV_HERO, n_sides=14)
    # Twin bronze shell finger-loops flanking grip at y = 0.01, x = +-0.026!
    for sx in (-1.0, 1.0):
        add_torus_ring(m, [sx * 0.026, 0.01, 0.0], major_r=0.016, minor_r=0.0042, axis='z', uv_rect=uv_gold, n_maj=18, n_min=8)
    # Coiled serpent-head bronze hook spur at rear (y = -0.42 .. -0.37 -> engaging dart nock at z = +0.028)
    sweep_curve(m, [[0.0, -0.415, 0.0], [0.0, -0.398, 0.018], [0.0, -0.405, 0.029]], [0.014, 0.010, 0.004], [0.016, 0.011, 0.004], uv_bronze, n_sides=10)

    # B. Poised barbed obsidian-tipped feathered dart (y = -0.405 .. +0.560, z = +0.029)
    sweep_curve(m, [[0.0, y, 0.029] for y in np.linspace(-0.405, 0.40, 14)], 0.0072, 0.0072, uv_reed, n_sides=12)
    for k in range(3):
        a = 2.0 * math.pi * k / 3.0
        dx, dz = math.cos(a), math.sin(a)
        sweep_curve(m, [[0.005 * dx, -0.39, 0.029 + 0.005 * dz], [0.020 * dx, -0.33, 0.029 + 0.020 * dz],
                        [0.016 * dx, -0.25, 0.029 + 0.016 * dz], [0.005 * dx, -0.22, 0.029 + 0.005 * dz]],
                    [0.002, 0.007, 0.006, 0.002], 0.002, uv_quetzal, n_sides=8)
    # Bronze collar + serrated black obsidian harpoon point (y = 0.39 .. 0.56)
    sweep_curve(m, [[0.0, 0.385, 0.029], [0.0, 0.420, 0.029]], 0.011, 0.011, uv_gold, n_sides=12)
    sp_ob = [(0.029 - 0.012, 0.415), (0.029 - 0.028, 0.445), (0.029 - 0.018, 0.495), (0.029, 0.560)]
    ed_ob = [(0.029 + 0.012, 0.415), (0.029 + 0.028, 0.445), (0.029 + 0.018, 0.495), (0.029, 0.560)]
    add_blade_loft(m, sp_ob, ed_ob, [0.011, 0.009, 0.006, 0.0012], uv_obsidian, fuller=0.12, diamond_sharp=0.35)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_lizardman_jade_atlatl_dart',
        'label': 'Lizardman Feathered-Serpent Jade Atlatl & Obsidian Dart',
        'hand': 'R', 'kind': 'spear', 'glb': 'pieces/props/msh_lizardman_jade_atlatl_dart.glb', 'grip': 'fist',
        'people': 'lizardmen', 'culture_label': 'Lizardmen', 'subset': 'Lizardmen Arms',
        'src': 'build_arsenal_bows_projectiles.py', 'support': [0.0, 0.14, 0.029, 0.0, 0.34, 0.029], 'blade': [0.38, 0.56],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 15. msh_frog_fen_venom_blowgun (frogmen, spear, 1.62m)
def build_frog_fen_venom_blowgun():
    atlas = PbrAtlas512()
    # Spiral rattan-bound swamp-reed barrel sealed in dark glossy marsh pitch!
    atlas.set_hero_base('wood.beam', tint=(0.42, 0.46, 0.28), contrast=1.18, rough_bias=-0.18, repeat_y=3.2, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    for yk in range(-40, 520, 20):
        hd.line([(0, yk), (256, yk + 28)], fill=(198, 158, 76, 235), width=5)
        hd.line([(0, yk + 5), (256, yk + 33)], fill=(24, 28, 18, 220), width=2)
    atlas.overlay_hero_art(hero_im, rough_val=0.34, bump_strength=2.8)

    uv_amber = atlas.set_slot(0, 'stone.ammolite.opalshell', tint=(1.18, 0.72, 0.18), contrast=1.22, rough_bias=-0.40)
    uv_bone = atlas.set_slot(1, 'plaster.ganch.carved', tint=(0.94, 0.90, 0.78), contrast=0.90)
    uv_wicker = atlas.set_slot(2, 'fibre.wicker', tint=(0.56, 0.62, 0.36), contrast=1.2)
    uv_tuft = atlas.set_slot(3, 'plumage.feathers.raptor', tint=(0.98, 0.36, 0.22), contrast=1.25)

    m = SculptMesh()
    # 1.62 m swamp-reed blowgun (y = -0.42 carved amber poison-frog mouthpiece to y = +1.20 flared bone sight-muzzle)
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.34, 1.12, 26)],
                [0.0175 - 0.0045 * ((y + 0.34) / 1.46) for y in np.linspace(-0.34, 1.12, 26)],
                [0.0175 - 0.0045 * ((y + 0.34) / 1.46) for y in np.linspace(-0.34, 1.12, 26)],
                PbrAtlas512.UV_HERO, n_sides=18)

    # Carved glowing-amber poison-frog mouthpiece (-0.42 .. -0.32) with bulging dorsal frog eyes on +Z!
    sweep_curve(m, [[0.0, y, 0.0] for y in (-0.42, -0.40, -0.36, -0.32)],
                [0.025, 0.028, 0.024, 0.019], [0.025, 0.029, 0.025, 0.019], uv_amber, n_sides=16)
    for sx in (-1.0, 1.0):
        sweep_curve(m, [[sx * 0.014, -0.365, 0.018], [sx * 0.018, -0.355, 0.028]], [0.0085, 0.006], [0.0085, 0.006], uv_amber, n_sides=10)

    # Side-lashed woven reed mini dart-quiver sleeve (y = 0.28 .. 0.50) holding 3 scarlet-tufted venom darts!
    sweep_curve(m, [[0.0, 0.28, 0.0], [0.0, 0.50, 0.0]], 0.0195, 0.0195, uv_wicker, n_sides=14)
    for k, ang in enumerate((-0.45, 0.0, 0.45)):
        dx, dz = math.sin(ang) * 0.024, math.cos(ang) * 0.024
        sweep_curve(m, [[dx, 0.26, dz], [dx, 0.56, dz]], 0.0028, 0.0028, uv_bone, n_sides=6)
        sweep_curve(m, [[dx, 0.23, dz], [dx, 0.275, dz]], [0.0075, 0.003], [0.0075, 0.003], uv_tuft, n_sides=8)

    # Flared carved bone sight-muzzle & dorsal sighting fin at tip (y = 1.11 .. 1.20)
    sweep_curve(m, [[0.0, y, 0.0] for y in (1.11, 1.15, 1.185, 1.20)],
                [0.014, 0.018, 0.023, 0.021], [0.014, 0.018, 0.023, 0.021], uv_bone, n_sides=16)
    sweep_curve(m, [[0.0, 1.13, 0.018], [0.0, 1.17, 0.032], [0.0, 1.195, 0.022]], [0.005, 0.007, 0.003], 0.004, uv_bone, n_sides=8)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_frog_fen_venom_blowgun',
        'label': 'Frogmen Amber-Mouthpiece Fen Venom Blowgun',
        'hand': 'R', 'kind': 'spear', 'glb': 'pieces/props/msh_frog_fen_venom_blowgun.glb', 'grip': 'fist',
        'people': 'frogmen', 'culture_label': 'Frogmen', 'subset': 'Frogmen Fen Arms',
        'src': 'build_arsenal_bows_projectiles.py', 'support': [0.0, 0.18, 0.0, 0.0, 0.55, 0.0], 'blade': [0.85, 1.20],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 16. msh_screamer_whistling_staff_sling (screamers, spear, 1.70m, WITH Tassel_0!)
def build_screamer_whistling_staff_sling():
    atlas = PbrAtlas512()
    # Perforated acoustic brass Helmholtz whistle resonator bulb with dark whistling sound-slits!
    atlas.set_hero_base('armor.lamellar.bronze', tint=(1.15, 0.90, 0.44), contrast=1.20, metallic=0.90,
                        rough_bias=-0.26, repeat_y=2.0, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 230)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    for yk in range(60, 460, 58):
        for xk in (36, 98, 160, 220):
            hd.rounded_rectangle([xk - 14, yk, xk + 14, yk + 34], radius=7, fill=(14, 12, 14, 248))
            md.rounded_rectangle([xk - 14, yk, xk + 14, yk + 34], radius=7, fill=10)
    atlas.overlay_hero_art(hero_im, rough_val=0.30, bump_strength=3.6, met_pil=met_im)

    uv_skullwood = atlas.set_slot(0, 'screamers/dot-skull-hardwood', tint=(1.04, 0.96, 0.90), contrast=1.2)
    uv_rust = atlas.set_slot(1, 'screamers/plastic-rust-mosaic', tint=(1.0, 0.96, 0.92), contrast=1.2)
    uv_iron = atlas.set_slot(2, 'armor.lamellar.iron', tint=(0.68, 0.66, 0.68), metallic=0.84, rough_bias=-0.14)
    uv_leather = atlas.set_slot(3, 'leather.cuir_bouilli', tint=(0.36, 0.22, 0.16), contrast=1.15)
    uv_rope = atlas.set_slot(4, 'fibre.rope', tint=(0.48, 0.38, 0.28), contrast=1.2)

    m = SculptMesh()
    # 1.70 m Hexahedron acoustic sling-staff (y = -0.58 iron spike to y = +1.12 whistling resonance bulb + release hook)
    sweep_curve(m, [[0.0, y, 0.0] for y in (-0.58, -0.51, -0.44)], [0.003, 0.020, 0.017], [0.003, 0.020, 0.017], uv_iron, n_sides=10)
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.44, 0.86, 16)], 0.017, 0.017, uv_skullwood, n_sides=12)
    sweep_curve(m, [[0.0, -0.09, 0.0], [0.0, 0.12, 0.0]], 0.019, 0.019, uv_rust, n_sides=12)

    # Perforated brass whistling Helmholtz resonance bulb (y = 0.86 .. 1.05) + curved hook horn (1.04 .. 1.12)!
    ys_b = [0.86, 0.89, 0.935, 0.985, 1.025, 1.055]
    rs_b = [0.019, 0.036, 0.048, 0.046, 0.032, 0.018]
    sweep_curve(m, [[0.0, y, 0.0] for y in ys_b], rs_b, rs_b, PbrAtlas512.UV_HERO, n_sides=20, flute_amp=0.05, flute_freq=6)
    sweep_curve(m, [[0.0, 1.05, 0.0], [0.0, 1.095, 0.022], [0.0, 1.12, 0.046], [0.0, 1.105, 0.062]],
                [0.016, 0.011, 0.008, 0.004], [0.014, 0.010, 0.007, 0.004], PbrAtlas512.UV_HERO, n_sides=10)

    tassel_spec = make_sling_tassel(
        attach_xyz=[0.0, 1.06, 0.026], l1=0.160, l2=0.185,
        uv_cord=uv_rope, uv_pouch=uv_leather, uv_ammo=PbrAtlas512.UV_HERO,
        ammo_rx=0.030, ammo_ry=0.030, ammo_rz=0.038, faceted=False
    )
    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_screamer_whistling_staff_sling',
        'label': 'Screamer Brass Resonance Whistling Staff-Sling',
        'hand': 'R', 'kind': 'spear', 'glb': 'pieces/props/msh_screamer_whistling_staff_sling.glb', 'grip': 'fist',
        'people': 'screamers', 'culture_label': 'Screamers of the Hexahedron', 'subset': 'Screamer Arms',
        'src': 'build_arsenal_bows_projectiles.py', 'support': [0.0, 0.22, 0.0, 0.0, 0.65, 0.0], 'blade': [0.85, 1.12],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, tassel_spec


# 17. msh_arena_lead_sling (captives_and_arena, mace, 0.86m, WITH Tassel_0 -> Tassel_0_tip!)
def build_arena_lead_sling():
    atlas = PbrAtlas512()
    # Cast dull-grey lead glans bullet embossed with raised arena thunderbolt & winged-victory mark!
    atlas.set_hero_base('metal.steel.hammered', tint=(0.62, 0.64, 0.68), contrast=1.18, metallic=0.82,
                        rough_bias=-0.06, repeat_y=1.6, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    bolt = [(128, 120), (96, 236), (134, 236), (104, 384), (168, 252), (126, 252)]
    hd.polygon(bolt, fill=(212, 218, 226, 245), outline=(42, 46, 52, 245))
    atlas.overlay_hero_art(hero_im, met_val=0.85, rough_val=0.38, bump_strength=3.4)

    uv_hemp = atlas.set_slot(0, 'fibre.rope', tint=(0.84, 0.70, 0.48), contrast=1.22)
    uv_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.14, 0.90, 0.46), metallic=0.90, rough_bias=-0.28)
    uv_leather = atlas.set_slot(2, 'leather.cuir_bouilli', tint=(0.52, 0.30, 0.18), contrast=1.18)

    m = SculptMesh()
    # RightHand grip unit at [0,0,0]: braided leather/hemp fist-bar (-0.06..+0.11), heavy brass retention ring at -0.085,
    # and brass swivel-eyelet at y = +0.115 from which the 0.74m 2-segment Balearic sling hangs (total extended = 0.86m)!
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.065, 0.105, 10)], 0.0155, 0.0145, uv_leather, n_sides=14, flute_amp=0.05, flute_freq=6)
    add_torus_ring(m, [0.0, -0.088, 0.0], major_r=0.028, minor_r=0.0065, axis='x', uv_rect=uv_brass, n_maj=22, n_min=10)
    sweep_curve(m, [[0.0, 0.095, 0.0], [0.0, 0.125, 0.012]], [0.018, 0.014], [0.018, 0.014], uv_brass, n_sides=12)
    # knotted hemp release-tassel tail past thumb (+0.11..+0.16)
    sweep_curve(m, [[0.0, 0.12, -0.006], [0.0, 0.155, -0.018]], [0.011, 0.004], [0.011, 0.004], uv_hemp, n_sides=10)

    tassel_spec = make_sling_tassel(
        attach_xyz=[0.0, 0.118, 0.016], l1=0.355, l2=0.385,
        uv_cord=uv_hemp, uv_pouch=uv_leather, uv_ammo=PbrAtlas512.UV_HERO,
        ammo_rx=0.026, ammo_ry=0.026, ammo_rz=0.048, faceted=False
    )
    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_arena_lead_sling',
        'label': 'Arena Braided Balearic Lead-Glans War-Sling',
        'hand': 'R', 'kind': 'mace', 'glb': 'pieces/props/msh_arena_lead_sling.glb', 'grip': 'fist',
        'people': 'captives_and_arena', 'culture_label': 'Captives, Gladiators & Manhunters',
        'subset': 'Arena & Manhunter Arms', 'src': 'build_arsenal_bows_projectiles.py',
        'blade': [0.10, 0.48],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, tassel_spec


# 18. msh_beast_canopy_blowgun_bow (beast_riders, bow, 1.36m)
def build_beast_canopy_blowgun_bow():
    atlas = PbrAtlas512()
    # Iridescent Hyperjungle beetle-chitin & liana limbs with scarlet macaw bands!
    atlas.set_hero_base('beast-riders/crab-carapace-lacquer', tint=(0.76, 1.06, 0.88), contrast=1.22, metallic=0.38,
                        rough_bias=-0.26, repeat_y=2.6, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    for yk in range(42, 476, 66):
        hd.rectangle([0, yk, 256, yk + 18], fill=(214, 38, 28, 238))
        hd.rectangle([0, yk + 18, 256, yk + 26], fill=(238, 194, 42, 235))
    atlas.overlay_hero_art(hero_im, rough_val=0.32, bump_strength=2.6)

    uv_saurian = atlas.set_slot(0, 'beast-riders/quetzal-saurian-lamellar', tint=(1.0, 1.04, 0.96), contrast=1.2)
    uv_liana = atlas.set_slot(1, 'wood.totem.adzed', tint=(0.54, 0.38, 0.22), contrast=1.18)
    uv_macaw = atlas.set_slot(2, 'plumage.feathers.raptor', tint=(1.15, 0.28, 0.22), contrast=1.25)
    uv_claw = atlas.set_slot(3, 'keratin.beak.hornbill', tint=(0.95, 0.88, 0.68), contrast=1.15, rough_bias=-0.18)

    m = SculptMesh()
    # 1.36m Hyperjungle chitin-and-liana recurve saddle-bow (half_len = 0.68m)
    string_arr, z_at = build_symmetric_bow_limbs(
        m, half_len=0.68, nock_frac=0.909,
        z_func_raw=lambda u: 0.32 * u * ((1.0 - u) ** 2) - 0.24 * (u ** 2) + 0.145 * (u ** 4),
        rz_fn=lambda u: 0.0135 * (1.0 - 0.38 * u) + 0.003,
        rx_fn=lambda u: 0.0225 * (1.0 - 0.50 * (u ** 1.7)) + 0.0035,
        uv_limb=PbrAtlas512.UV_HERO, uv_nock=uv_claw, uv_riser=uv_saurian,
        target_z_nock=-0.095, band_fracs=(0.22, 0.50, 0.75), uv_band=uv_liana,
        flute_amp=0.05, flute_freq=6, riser_half=0.085
    )
    # Integrated short bamboo canopy-dart guide tube lashed across upper riser (+Z/+X arrow shelf) + scarlet macaw plumes!
    sweep_curve(m, [[0.020, 0.085, -0.032], [0.020, 0.085, 0.058]], 0.010, 0.010, uv_liana, n_sides=12)
    for sgn in (1.0, -1.0):
        zb = z_at(0.76)
        for k in (-1, 1):
            sweep_curve(m, [[k * 0.010, sgn * 0.51, zb + 0.006], [k * 0.028, sgn * 0.46, zb + 0.028]],
                        [0.007, 0.002], [0.004, 0.0015], uv_macaw, n_sides=8)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_beast_canopy_blowgun_bow',
        'label': 'Beast Rider Chitin-and-Liana Canopy Saddle-Bow',
        'hand': 'L', 'kind': 'bow', 'glb': 'pieces/props/msh_beast_canopy_blowgun_bow.glb', 'grip': 'fist',
        'people': 'beast_riders', 'culture_label': 'Beast Riders', 'subset': 'Beast Rider Arms',
        'src': 'build_arsenal_bows_projectiles.py', 'arrow_arm': 1.65, 'string': string_arr, 'arrow': 'arrow',
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 19. msh_dalab_boulder_staff_sling (dalabites, spear, 1.76m, WITH Tassel_0!)
def build_dalab_boulder_staff_sling():
    atlas = PbrAtlas512()
    # Craggy highland granite & copper-veined boulder seated in rawhide fustibalus cradle!
    atlas.set_hero_base('rock.danxia.handstencils', tint=(0.68, 0.70, 0.72), contrast=1.22, rough_bias=0.14, repeat_y=1.6, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    for yk in (110, 240, 370):
        hd.line([(20, yk), (140, yk + 28), (242, yk - 14)], fill=(192, 118, 64, 185), width=5)
    atlas.overlay_hero_art(hero_im, met_val=0.12, rough_val=0.82, bump_strength=3.6)

    uv_ash = atlas.set_slot(0, 'wood.beam', tint=(0.74, 0.58, 0.38), contrast=1.18)
    uv_copper = atlas.set_slot(1, 'dalab/cahokia-copper-repousse', tint=(1.06, 0.92, 0.84), contrast=1.2, metallic=0.72)
    uv_iron = atlas.set_slot(2, 'armor.lamellar.iron', tint=(0.58, 0.60, 0.64), metallic=0.86, rough_bias=-0.16)
    uv_rawhide = atlas.set_slot(3, 'armor.lamellar.rawhide', tint=(0.86, 0.70, 0.48), contrast=1.18)
    uv_rope = atlas.set_slot(4, 'fibre.rope', tint=(0.72, 0.58, 0.38), contrast=1.2)

    m = SculptMesh()
    # 1.76 m Dalab highland iron-shod ash fustibalus staff-sling (y = -0.62 iron ground-spike to y = +1.14 iron release hook)
    sweep_curve(m, [[0.0, y, 0.0] for y in (-0.62, -0.54, -0.46)], [0.003, 0.022, 0.018], [0.003, 0.022, 0.018], uv_iron, n_sides=10)
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.46, 0.94, 16)], 0.0185, 0.0185, uv_ash, n_sides=12)
    for yb0, yb1 in ((-0.12, 0.14), (0.50, 0.64)):
        sweep_curve(m, [[0.0, yb0, 0.0], [0.0, yb1, 0.0]], 0.0205, 0.0205, uv_copper, n_sides=12)
    # Heavy riveted iron head sleeve & curved fustibalus release hook (y = 0.92 .. 1.14)
    sweep_curve(m, [[0.0, 0.92, 0.0], [0.0, 1.03, 0.0]], [0.021, 0.024], [0.021, 0.024], uv_iron, n_sides=12)
    sweep_curve(m, [[0.0, 1.02, 0.0], [0.0, 1.09, 0.018], [0.0, 1.14, 0.044], [0.0, 1.12, 0.064]],
                [0.018, 0.013, 0.009, 0.005], [0.015, 0.011, 0.008, 0.004], uv_iron, n_sides=10)

    tassel_spec = make_sling_tassel(
        attach_xyz=[0.0, 1.03, 0.022], l1=0.165, l2=0.205,
        uv_cord=uv_rope, uv_pouch=uv_rawhide, uv_ammo=PbrAtlas512.UV_HERO,
        ammo_rx=0.042, ammo_ry=0.038, ammo_rz=0.046, faceted=True
    )
    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_dalab_boulder_staff_sling',
        'label': 'Dalab Iron-Shod Ash Fustibalus Boulder Staff-Sling',
        'hand': 'R', 'kind': 'spear', 'glb': 'pieces/props/msh_dalab_boulder_staff_sling.glb', 'grip': 'fist',
        'people': 'dalabites', 'culture_label': 'Dalabites', 'subset': 'Dalab Arms',
        'src': 'build_arsenal_bows_projectiles.py', 'support': [0.0, 0.24, 0.0, 0.0, 0.68, 0.0], 'blade': [0.90, 1.14],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, tassel_spec


# 20. msh_glazier_obsidian_shard_sling (glaziers, spear, 1.56m, WITH Tassel_0!)
def build_glazier_obsidian_shard_sling():
    atlas = PbrAtlas512()
    # Vitreous turquoise-and-obsidian cullet glass bomb with razor conchoidal fractures!
    atlas.set_hero_base('stone.obsidian.pancake_flaked', tint=(0.34, 0.78, 0.86), contrast=1.30, metallic=0.25,
                        rough_bias=-0.42, repeat_y=1.8, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    # Swirls of molten Mara turquoise cullet & deep black obsidian glass veins
    for k in range(7):
        y0 = 36 + k * 64
        hd.polygon([(16, y0), (148, y0 - 24), (244, y0 + 18), (120, y0 + 34)],
                   fill=(42, 206, 208, 205) if k % 2 == 0 else (16, 20, 26, 230))
    atlas.overlay_hero_art(hero_im, rough_val=0.10, bump_strength=2.8)

    uv_shaft = atlas.set_slot(0, 'wood.kundal.abysslac', tint=(0.68, 0.52, 0.40), contrast=1.18)
    uv_vein = atlas.set_slot(1, 'glazier/vein-register', tint=(1.0, 1.02, 1.04), contrast=1.2)
    uv_iron = atlas.set_slot(2, 'metal.steel.hammered', tint=(0.56, 0.58, 0.62), metallic=0.88, rough_bias=-0.20)
    uv_leather = atlas.set_slot(3, 'leather.polished', tint=(0.34, 0.28, 0.26), contrast=1.15)
    uv_wire = atlas.set_slot(4, 'metal.paktong.brushed', tint=(0.88, 0.90, 0.94), metallic=0.88, rough_bias=-0.25)

    m = SculptMesh()
    # 1.56 m Mara-shore iron-ferruled cullet glass staff-sling (y = -0.54 punty butt to y = +1.02 crucible-tongs fork)
    sweep_curve(m, [[0.0, y, 0.0] for y in (-0.54, -0.47, -0.40)], [0.004, 0.020, 0.017], [0.004, 0.020, 0.017], uv_iron, n_sides=12)
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.40, 0.80, 16)], 0.0160, 0.0160, uv_shaft, n_sides=12)
    for yb0, yb1 in ((-0.10, 0.12), (0.38, 0.54)):
        sweep_curve(m, [[0.0, yb0, 0.0], [0.0, yb1, 0.0]], 0.0178, 0.0178, uv_vein, n_sides=12)
    # Iron glassblower crucible-tongs fork & release hook (y = 0.79 .. 1.02)
    sweep_curve(m, [[0.0, 0.79, 0.0], [0.0, 0.87, 0.0]], [0.018, 0.023], [0.018, 0.023], uv_iron, n_sides=12)
    for sz in (-1.0, 1.0):
        pts_tg = [[0.0, 0.86, 0.0], [0.0, 0.93, sz * 0.042], [0.0, 0.995, sz * 0.046], [0.0, 1.02, sz * 0.028]]
        sweep_curve(m, pts_tg, [0.013, 0.010, 0.009, 0.005], [0.011, 0.009, 0.008, 0.005], uv_iron, n_sides=10)

    tassel_spec = make_sling_tassel(
        attach_xyz=[0.0, 0.99, 0.020], l1=0.150, l2=0.180,
        uv_cord=uv_wire, uv_pouch=uv_leather, uv_ammo=PbrAtlas512.UV_HERO,
        ammo_rx=0.036, ammo_ry=0.034, ammo_rz=0.044, faceted=True
    )
    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_glazier_obsidian_shard_sling',
        'label': 'Laitwal Glazier Obsidian & Turquoise Cullet Staff-Sling',
        'hand': 'R', 'kind': 'spear', 'glb': 'pieces/props/msh_glazier_obsidian_shard_sling.glb', 'grip': 'fist',
        'people': 'glaziers', 'culture_label': 'Laitwal Glaziers', 'subset': 'Glazier Arms',
        'src': 'build_arsenal_bows_projectiles.py', 'support': [0.0, 0.20, 0.0, 0.0, 0.60, 0.0], 'blade': [0.79, 1.02],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, tassel_spec


# 21. msh_extraplanar_astral_chord_bow (extraplanar, bow, 1.54m)
def build_extraplanar_astral_chord_bow():
    atlas = PbrAtlas512()
    # 4D-faceted void-obsidian & astral nebula starfield inlaid with radiant molten-gold hypercube conduits!
    atlas.set_hero_base('extraplanar/nebula-rift', tint=(0.92, 0.88, 1.12), contrast=1.25, metallic=0.35,
                        rough_bias=-0.36, repeat_y=2.4, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    gold_im = Image.new('L', (256, 512), 60)
    hd = ImageDraw.Draw(hero_im)
    gd = ImageDraw.Draw(gold_im)
    # Razor obsidian facets framed by glowing molten-gold geometric circuit chords
    for yk in range(18, 494, 58):
        pts = [(24, yk + 26), (128, yk), (232, yk + 26), (128, yk + 52)]
        hd.polygon(pts, fill=(14, 12, 24, 185), outline=(252, 208, 78, 252))
        gd.polygon(pts, outline=250)
        hd.line([(128, yk), (128, yk + 58)], fill=(255, 224, 112, 250), width=4)
        gd.line([(128, yk), (128, yk + 58)], fill=255, width=4)
    atlas.overlay_hero_art(hero_im, rough_val=0.14, bump_strength=3.2, met_pil=gold_im)

    uv_gold = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.25, 1.02, 0.44), contrast=1.2, metallic=0.96, rough_bias=-0.38)
    uv_obsidian = atlas.set_slot(1, 'stone.obsidian.pancake_flaked', tint=(0.28, 0.24, 0.42), contrast=1.3, rough_bias=-0.42)
    uv_core = atlas.set_slot(2, 'stone.ammolite.opalshell', tint=(1.20, 0.92, 0.36), contrast=1.25, metallic=0.65, rough_bias=-0.44)

    m = SculptMesh()
    # 1.54m 4D-faceted obsidian & molten-gold geometric singularity bow (half_len = 0.77m, n_sides=6 sharp crystal prism!)
    string_arr, z_at = build_symmetric_bow_limbs(
        m, half_len=0.77, nock_frac=0.916,
        z_func_raw=lambda u: 0.34 * u * ((1.0 - u) ** 2) - 0.25 * (u ** 2) + 0.145 * (u ** 4),
        rz_fn=lambda u: 0.0165 * (1.0 - 0.48 * u) + 0.003,
        rx_fn=lambda u: 0.0225 * (1.0 - 0.52 * u) + 0.0035,
        uv_limb=PbrAtlas512.UV_HERO, uv_nock=uv_gold, uv_riser=uv_obsidian,
        target_z_nock=-0.105, n_sides=6, band_fracs=(0.24, 0.52, 0.78), uv_band=uv_gold, riser_half=0.090
    )
    # Open molten-gold geometric singularity cage on +Z front of riser housing a suspended octahedron singularity core!
    add_torus_ring(m, [0.0, 0.0, 0.046], major_r=0.048, minor_r=0.0048, axis='x', uv_rect=uv_gold, n_maj=8, n_min=6)
    add_octahedron_gem(m, [0.0, 0.0, 0.046], 0.022, 0.028, 0.022, uv_core, subdivide=False)
    for sy in (-1.0, 1.0):
        sweep_curve(m, [[0.0, sy * 0.068, 0.008], [0.0, sy * 0.046, 0.046]], 0.0065, 0.0065, uv_gold, n_sides=6)

    # Floating geometric polyhedral limb-tip crystals hovering at the limb crowns (+-0.705 .. +-0.770)!
    for sgn in (1.0, -1.0):
        yn = 0.77 * 0.916
        zn = z_at(0.916)
        add_octahedron_gem(m, [0.0, sgn * (yn + 0.042), zn + 0.014], 0.018, 0.032, 0.018, uv_core, subdivide=False)
        add_torus_ring(m, [0.0, sgn * yn, zn + 0.004], major_r=0.024, minor_r=0.0038, axis='x', uv_rect=uv_gold, n_maj=6, n_min=6)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_extraplanar_astral_chord_bow',
        'label': 'Extraplanar Obsidian & Molten-Gold Singularity Bow',
        'hand': 'L', 'kind': 'bow', 'glb': 'pieces/props/msh_extraplanar_astral_chord_bow.glb', 'grip': 'fist',
        'people': 'extraplanar', 'culture_label': 'Extraplanar Entities', 'subset': 'Extraplanar Relics',
        'src': 'build_arsenal_bows_projectiles.py', 'arrow_arm': 1.65, 'string': string_arr, 'arrow': 'arrow',
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# GLB Writer & 256x256 PBR Renderer + Cyan Bowstring Contact-Sheet Verifier
# ==============================================================================
def write_bespoke_prop_glb(path, pid, P, N, UV, T, tex_blobs, tassel_spec=None):
    g = glbio.GlbWriter()
    g.j['asset']['generator'] = 'core/charactermodels/tools/build_arsenal_bows_projectiles.py'
    mime = tex_blobs.get('mime', 'image/png')
    imgs, texs = [], []

    def add_tex(raw_bytes):
        imgs.append({'bufferView': g.view(raw_bytes), 'mimeType': mime})
        texs.append({'source': len(imgs) - 1, 'sampler': 0})
        return {'index': len(texs) - 1}

    mat = {
        'name': 'prop.' + pid,
        'doubleSided': True,
        'pbrMetallicRoughness': {
            'metallicFactor': tex_blobs['metallicFactor'],
            'roughnessFactor': tex_blobs['roughnessFactor'],
            'baseColorTexture': add_tex(tex_blobs['base']),
            'metallicRoughnessTexture': add_tex(tex_blobs['mr']),
        },
        'normalTexture': add_tex(tex_blobs['nrm']),
    }
    g.j['images'] = imgs
    g.j['textures'] = texs
    g.j['samplers'] = [{'magFilter': 9729, 'minFilter': 9987, 'wrapS': 10497, 'wrapT': 10497}]
    g.j['materials'] = [mat]

    def make_mesh_dict(mname, Pm, Nm, UVm, Tm):
        prim = {
            'attributes': {
                'POSITION': g.acc(Pm.astype(np.float32), 'VEC3', 34962, minmax=True),
                'NORMAL': g.acc(Nm.astype(np.float32), 'VEC3', 34962),
                'TEXCOORD_0': g.acc(UVm.astype(np.float32), 'VEC2', 34962),
            },
            'indices': g.acc(Tm.reshape(-1).astype(np.uint32), 'SCALAR', 34963),
            'material': 0,
        }
        return {'name': mname, 'primitives': [prim]}

    if tassel_spec is None:
        g.j['meshes'] = [make_mesh_dict(pid, P, N, UV, T)]
        g.j['nodes'] = [{'name': pid, 'mesh': 0}]
    else:
        P1, N1, UV1, T1 = tassel_spec['seg1']
        P2, N2, UV2, T2 = tassel_spec['seg2']
        l1 = float(tassel_spec['l1'])
        l2 = float(tassel_spec['l2'])
        tr = [float(x) for x in tassel_spec['translation']]
        g.j['meshes'] = [
            make_mesh_dict(pid, P, N, UV, T),
            make_mesh_dict('Tassel_0_mesh', P1, N1, UV1, T1),
            make_mesh_dict('Tassel_0_tip_mesh', P2, N2, UV2, T2),
        ]
        g.j['nodes'] = [
            {'name': pid, 'mesh': 0, 'children': [1]},
            {'name': 'Tassel_0', 'mesh': 1, 'translation': tr, 'children': [2], 'extras': {'l1': l1, 'l2': l2}},
            {'name': 'Tassel_0_tip', 'mesh': 2, 'translation': [0.0, 0.0, l1]},
        ]

    g.j['scenes'], g.j['scene'] = [{'nodes': [0]}], 0
    with open(path, 'wb') as f:
        f.write(g.bytes())


def render_prop_thumb_256(out_png, P, N, UV, T, tex_blobs, kind='sword', tassel_spec=None, string_arr=None):
    """Supersampled 448x448 -> 256x256 RGBA PBR software rasterizer.
    Returns (thumb_pil_256, nock_px_pair_or_None) so the contact sheet can draw exact cyan bowstring lines!
    """
    if tassel_spec is not None:
        tr = np.array(tassel_spec['translation'], dtype=float)
        P1, N1, UV1, T1 = tassel_spec['seg1']
        P2, N2, UV2, T2 = tassel_spec['seg2']
        l1 = float(tassel_spec['l1'])
        P1w = P1 + tr
        P2w = P2 + tr + np.array([0.0, 0.0, l1])
        off1 = len(P)
        off2 = off1 + len(P1w)
        P = np.vstack([P, P1w, P2w])
        N = np.vstack([N, N1, N2])
        UV = np.vstack([UV, UV1, UV2])
        T = np.vstack([T, T1 + off1, T2 + off2])

    W = H = 448
    if kind == 'shield':
        R = rot_x(10) @ rot_y(102) @ rot_x(180)
    elif kind == 'bow':
        R = rot_z(-32) @ rot_x(12) @ rot_y(-78)
    else:
        R = rot_z(-34) @ rot_x(12) @ rot_y(-72)

    P_v = P @ R.T
    N_v = N @ R.T
    lo, hi = P_v.min(0), P_v.max(0)
    mid = 0.5 * (lo + hi)
    P_v -= mid
    span = max(1e-4, max(hi[0] - lo[0], hi[1] - lo[1]))
    scale = (W * 0.86) / span
    sx = P_v[:, 0] * scale + W * 0.5
    sy = -P_v[:, 1] * scale + H * 0.5
    sz = P_v[:, 2] * scale

    nock_256 = None
    if string_arr is not None and len(string_arr) == 6:
        s_pts = np.array([[string_arr[0], string_arr[1], string_arr[2]],
                          [string_arr[3], string_arr[4], string_arr[5]]], dtype=float)
        sv = (s_pts @ R.T) - mid
        px256 = (sv[:, 0] * scale + W * 0.5) * (256.0 / W)
        py256 = (-sv[:, 1] * scale + H * 0.5) * (256.0 / H)
        nock_256 = ((float(px256[0]), float(py256[0])), (float(px256[1]), float(py256[1])))

    tex_arr = np.asarray(tex_blobs['base_pil'].convert('RGB'), dtype=np.float32)
    mr_arr = np.asarray(tex_blobs['mr_pil'].convert('RGB'), dtype=np.float32) / 255.0
    th, tw = tex_arr.shape[:2]

    l_key = np.array([0.38, 0.52, 0.76], dtype=np.float32)
    l_key /= np.linalg.norm(l_key)
    l_fill = np.array([-0.55, -0.22, 0.52], dtype=np.float32)
    l_fill /= np.linalg.norm(l_fill)
    v_dir = np.array([0.0, 0.0, 1.0], dtype=np.float32)
    h_vec = l_key + v_dir
    h_vec /= np.linalg.norm(h_vec)

    t0, t1, t2 = T[:, 0], T[:, 1], T[:, 2]
    order = np.argsort((sz[t0] + sz[t1] + sz[t2]) / 3.0)

    img_buf = np.zeros((H, W, 4), dtype=np.uint8)
    z_buf = np.full((H, W), -1e9, dtype=np.float32)

    for idx in order:
        i0, i1, i2 = t0[idx], t1[idx], t2[idx]
        x0, y0, z0 = sx[i0], sy[i0], sz[i0]
        x1, y1, z1 = sx[i1], sy[i1], sz[i1]
        x2, y2, z2 = sx[i2], sy[i2], sz[i2]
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
        if not hit.any():
            continue
        z_slice[hit] = pz[hit]

        wh0, wh1, wh2 = w0[hit], w1[hit], w2[hit]
        nx = wh0 * N_v[i0, 0] + wh1 * N_v[i1, 0] + wh2 * N_v[i2, 0]
        ny = wh0 * N_v[i0, 1] + wh1 * N_v[i1, 1] + wh2 * N_v[i2, 1]
        nz = wh0 * N_v[i0, 2] + wh1 * N_v[i1, 2] + wh2 * N_v[i2, 2]
        nlen = np.maximum(np.sqrt(nx * nx + ny * ny + nz * nz), 1e-6)
        nx, ny, nz = nx / nlen, ny / nlen, nz / nlen
        flip_m = nz < 0
        nx, ny, nz = np.where(flip_m, -nx, nx), np.where(flip_m, -ny, ny), np.where(flip_m, -nz, nz)

        pu = np.clip(wh0 * UV[i0, 0] + wh1 * UV[i1, 0] + wh2 * UV[i2, 0], 0.0, 1.0)
        pv = np.clip(wh0 * UV[i0, 1] + wh1 * UV[i1, 1] + wh2 * UV[i2, 1], 0.0, 1.0)
        tx = np.clip((pu * (tw - 1)).astype(int), 0, tw - 1)
        ty = np.clip((pv * (th - 1)).astype(int), 0, th - 1)

        base_c = tex_arr[ty, tx]
        mr_c = mr_arr[ty, tx]
        ao, rgh, met = mr_c[:, 0:1], mr_c[:, 1:2], mr_c[:, 2:3]

        ndotl1 = np.clip(nx * l_key[0] + ny * l_key[1] + nz * l_key[2], 0.0, 1.0)[:, None]
        ndotl2 = np.clip(nx * l_fill[0] + ny * l_fill[1] + nz * l_fill[2], 0.0, 1.0)[:, None]
        ndoth = np.clip(nx * h_vec[0] + ny * h_vec[1] + nz * h_vec[2], 0.0, 1.0)[:, None]

        diff = (0.36 + 0.58 * ndotl1 + 0.22 * ndotl2) * ao
        shininess = np.clip(4.0 + 48.0 * ((1.0 - rgh) ** 2), 4.0, 56.0)
        spec_str = (0.12 + 0.65 * met) * (1.0 - 0.65 * rgh)
        spec = (ndoth ** shininess) * spec_str * 255.0
        spec_col = spec * (1.0 - 0.6 * met + 0.6 * met * (base_c / 255.0))

        c_slice = img_buf[iy0:iy1 + 1, ix0:ix1 + 1]
        c_slice[hit, :3] = np.clip(base_c * diff + spec_col, 0.0, 255.0).astype(np.uint8)
        c_slice[hit, 3] = 255

    im = Image.fromarray(img_buf, 'RGBA').resize((256, 256), Image.LANCZOS)
    im.save(out_png, 'PNG', optimize=True)
    return im, nock_256


# ==============================================================================
# Main Build Entrypoint
# ==============================================================================
BUILDERS = [
    build_clan_ardent_yew_bow,
    build_hayrant_larch_bow,
    build_timpar_throwing_harpoon_dart,
    build_hueru_baleen_recurve_bow,
    build_painted_returning_kylies,
    build_dasri_jabal_reflex_bow,
    build_jimjam_chakram_bow,
    build_hykkousoi_toxotes_horn_bow,
    build_isl_stingray_longbow,
    build_khaayken_whale_harpoon,
    build_geo_quartz_sling_staff,
    build_caravan_desert_bow,
    build_kimr_aurochs_horn_bow,
    build_lizardman_jade_atlatl_dart,
    build_frog_fen_venom_blowgun,
    build_screamer_whistling_staff_sling,
    build_arena_lead_sling,
    build_beast_canopy_blowgun_bow,
    build_dalab_boulder_staff_sling,
    build_glazier_obsidian_shard_sling,
    build_extraplanar_astral_chord_bow,
]


def main():
    os.makedirs(OUT_PROPS, exist_ok=True)
    os.makedirs(OUT_THUMBS, exist_ok=True)
    os.makedirs(os.path.dirname(OUT_MANIFEST), exist_ok=True)
    sheet_path = sys.argv[sys.argv.index('--sheet') + 1] if '--sheet' in sys.argv else DEFAULT_SHEET
    os.makedirs(os.path.dirname(sheet_path), exist_ok=True)

    cols, rows = 5, 5
    sheet = Image.new('RGBA', (cols * 256, rows * 284), (32, 34, 40, 255))
    sd = ImageDraw.Draw(sheet)

    manifest_props = []
    print("=== Building 21 Bespoke Cultural PBR Ranged Weapons (Phase 2) ===")
    for idx, build_fn in enumerate(BUILDERS):
        P, N, UV, T, blobs, entry, tassel_spec = build_fn()
        pid = entry['id']
        glb_path = os.path.join(OUT_PROPS, f"{pid}.glb")
        thumb_path = os.path.join(OUT_THUMBS, f"{pid}.png")

        write_bespoke_prop_glb(glb_path, pid, P, N, UV, T, blobs, tassel_spec=tassel_spec)
        im_t, nock_256 = render_prop_thumb_256(
            thumb_path, P, N, UV, T, blobs, kind=entry['kind'],
            tassel_spec=tassel_spec, string_arr=entry.get('string')
        )
        manifest_props.append(entry)

        # Composite onto contact sheet + draw virtual cyan bowstring line for every bow!
        cx = (idx % cols) * 256
        cy = (idx // cols) * 284
        sd.rectangle([cx + 3, cy + 3, cx + 252, cy + 278], fill=(44, 47, 55, 255), outline=(72, 78, 92, 255))
        sheet.alpha_composite(im_t, (cx, cy))
        if nock_256 is not None:
            (nx0, ny0), (nx1, ny1) = nock_256
            sd.line([(cx + nx0, cy + ny0), (cx + nx1, cy + ny1)], fill=(0, 240, 255, 245), width=2)
            for px, py in ((cx + nx0, cy + ny0), (cx + nx1, cy + ny1)):
                sd.ellipse([px - 3, py - 3, px + 3, py + 3], fill=(0, 255, 255, 255))
        tag = f"{idx + 1}. {pid.replace('msh_', '')}"
        sd.text((cx + 8, cy + 260), tag[:34], fill=(234, 238, 244, 255))

        span = (P.max(0) - P.min(0)).round(3)
        extra = f" + Tassel_0({len(tassel_spec['seg1'][3])}+{len(tassel_spec['seg2'][3])} tris)" if tassel_spec else ""
        s_info = f" string={entry['string']}" if 'string' in entry else ""
        print(f"  {idx+1:2d}. {pid:36s} | {entry['hand']} | {entry['kind']:6s} | {len(T):4d} tris{extra} | span={span.tolist()}{s_info}")

    with open(OUT_MANIFEST, 'w', encoding='utf-8', newline='\n') as f:
        json.dump({'props': manifest_props}, f, indent=2)
    sheet.save(sheet_path, 'PNG', optimize=True)
    print(f"=== Wrote {len(manifest_props)} entries -> {OUT_MANIFEST} ===")
    print(f"=== Saved contact sheet -> {sheet_path} ===")


if __name__ == '__main__':
    main()
