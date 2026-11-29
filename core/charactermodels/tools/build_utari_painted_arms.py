#!/usr/bin/env python3
"""Build 13 bespoke procedural PBR-textured cultural weapons & shields for:
  - Painted Men (Payntja-Mana: Arnhem Land rarrk + Kayapo/Xingu + stencilled ochre open hand)
  - Timpar-Kuran (PNW Tlingit formline + Rainforest Jomon/Ainu, fierce wide-open beast eyes)
  - Hueru-Kuran (Maritime Jomon/Ainu + PNW + Nuragic basalt/nephrite, wide-open emerald horizon eyes)
  - Hayrant (Highland Jomon/Ainu + Formline + Eternian cyber-syncretic Mirabilis porcelain & closed-eye bronze)

Outputs ONLY:
  - pieces/props/<id>.glb (13 GLBs, including Tassel_0 + Tassel_0_tip hierarchy on msh_hueru_toggle_harpoon)
  - dist/thumbs/props/<id>.png (13 crisp 256x256 RGBA shaded renders)
  - tools/garments/cultures/utari_painted_props_manifest.json ({"props": [...]})
"""
import io
import json
import math
import os
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAT_ROOT = os.path.join(os.path.dirname(HERE), 'materials')
LIB_DIR = os.path.join(MAT_ROOT, 'library')
PAT_DIR = os.path.join(MAT_ROOT, 'patterns')
OUT_PROPS = os.path.join(HERE, 'pieces', 'props')
OUT_THUMBS = os.path.join(HERE, 'dist', 'thumbs', 'props')
OUT_MANIFEST = os.path.join(HERE, 'tools', 'garments', 'cultures', 'utari_painted_props_manifest.json')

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
# Real Material Library & Pattern Texture Loader + Procedural PBR Baker
# ==============================================================================
_TEX_CACHE = {}


def load_pbr_source(folder, size=256):
    """Load real (albedo, roughness, normal) from core/materials/{library,patterns}/<folder>."""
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
        alb = Image.new('RGB', (size, size), (150, 140, 130))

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
    """Sample a loaded PBR texture into a (h, w) region with tiling, tint, metallic, and roughness control."""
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
    """Convert a [0..1] scalar height map into a tangent-space normal map [0..1] RGB."""
    gy, gx = np.gradient(height_field.astype(np.float32))
    nx = -gx * strength
    ny = -gy * strength
    nz = np.ones_like(nx)
    ln = np.maximum(np.sqrt(nx * nx + ny * ny + nz * nz), 1e-6)
    out = np.stack([(nx / ln) * 0.5 + 0.5, (ny / ln) * 0.5 + 0.5, (nz / ln) * 0.5 + 0.5], axis=-1)
    return np.clip(out, 0.0, 1.0)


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
      - Left half  x in [0..256], y in [0..512]: Hero artwork canvas (shield face, club face, blade panel, woomera dish)
      - Right half x in [256..512], y in [0..512]: 8 padded 128x128 material swatch tiles (2 cols x 4 rows)
    """
    UV_HERO = (0.015, 0.015, 0.485, 0.985)
    SLOTS = [
        # (x0, y0, w, h) in pixels -> padded UV rect (u0, v0, u1, v1)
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

    def overlay_hero_art(self, rgba_pil, met_val=0.0, rough_val=0.58, bump_strength=3.5, met_pil=None, rough_pil=None):
        """Composite a 256x512 RGBA artwork layer onto the hero panel with automatic carved/painted relief normals."""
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
        edge_ao = np.clip(1.0 - 0.18 * np.abs(np.gradient(a_2d)[0] + np.gradient(a_2d)[1]), 0.72, 1.0)
        self.ao[:, :256] *= edge_ao

    def encode_blobs(self):
        base_pil = Image.fromarray(np.clip(self.alb * 255.0, 0, 255).astype(np.uint8), 'RGB')
        # glTF 2.0 metallicRoughness packing: R = Occlusion, G = Roughness, B = Metallic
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
# Smooth Sculptural Mesh Builder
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
        # Drop degenerate triangles
        e1 = P[T[:, 1]] - P[T[:, 0]]
        e2 = P[T[:, 2]] - P[T[:, 0]]
        area2 = np.linalg.norm(np.cross(e1, e2), axis=1)
        keep = area2 > 1e-11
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

    def transform(self, R, t=(0.0, 0.0, 0.0)):
        R = np.asarray(R, dtype=float)
        t = np.asarray(t, dtype=float)
        for i in range(len(self.P_list)):
            self.P_list[i] = self.P_list[i] @ R.T + t
            self.N_list[i] = self.N_list[i] @ R.T
            self.N_list[i] /= np.maximum(np.linalg.norm(self.N_list[i], axis=1, keepdims=True), 1e-8)

    def finalize(self):
        P = np.vstack(self.P_list)
        N = np.vstack(self.N_list)
        UV = np.vstack(self.UV_list).astype(np.float32)
        T = np.vstack(self.T_list).astype(np.int64)
        N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-8)
        return P, N, UV, T


def compute_smooth_normals(P, T, seam_pairs=None):
    """Area-weighted smooth vertex normals, optionally welding normal accumulation across UV seam vertex pairs."""
    N = np.zeros_like(P)
    v0, v1, v2 = P[T[:, 0]], P[T[:, 1]], P[T[:, 2]]
    fn = np.cross(v1 - v0, v2 - v0)
    np.add.at(N, T[:, 0], fn)
    np.add.at(N, T[:, 1], fn)
    np.add.at(N, T[:, 2], fn)
    if seam_pairs is not None and len(seam_pairs) > 0:
        sp = np.asarray(seam_pairs, dtype=np.int64)
        s = N[sp[:, 0]] + N[sp[:, 1]]
        N[sp[:, 0]] = s
        N[sp[:, 1]] = s
    ln = np.linalg.norm(N, axis=1, keepdims=True)
    N = np.where(ln > 1e-9, N / np.maximum(ln, 1e-9), np.array([0.0, 1.0, 0.0]))
    return N


def add_loft(mesh, rings, uv_rect, cap0=True, cap1=True, flip=False):
    """Loft smooth sculpted rings (M, K, 3) with seamless wrapped UVs inside uv_rect = (u0, v0, u1, v1)."""
    rings = np.asarray(rings, dtype=float)
    M, K, _ = rings.shape
    u0, v0, u1, v1 = uv_rect

    # Duplicate seam column (K+1) for clean UV wrapping while welding normals across column 0 & K
    P_side = np.zeros((M, K + 1, 3), dtype=float)
    P_side[:, :K, :] = rings
    P_side[:, K, :] = rings[:, 0, :]

    # Ensure outward winding relative to ring centroids
    c0 = rings[0].mean(axis=0)
    c1 = rings[min(1, M - 1)].mean(axis=0)
    tang = c1 - c0
    if np.linalg.norm(tang) < 1e-8 and M > 2:
        tang = rings[-1].mean(axis=0) - rings[0].mean(axis=0)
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

    # Optional end caps with crisp cap normals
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
        N_cap = compute_smooth_normals(P_cap, T_cap)
        mesh.add_raw(P_cap, N_cap, UV_cap, T_cap)


def sweep_curve(mesh, centerline, radii_z, radii_x, uv_rect, n_sides=16, twist_deg=None, cap0=True, cap1=True,
                flute_amp=0.0, flute_freq=6):
    """Sweep an elliptical/fluted cross-section along a 3D curve using parallel-transport frames."""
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

    # Initial frame: align u with +Z (blade/edge plane) as closely as possible
    t0 = tangents[0]
    ref = np.array([0.0, 0.0, 1.0])
    if abs(np.dot(t0, ref)) > 0.92:
        ref = np.array([1.0, 0.0, 0.0])
    u = ref - np.dot(ref, t0) * t0
    u /= np.linalg.norm(u)
    v = np.cross(t0, u)  # Notice: if t0 = +Y and u = +Z, v = Y x Z = +X!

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
            rings[i, k] = pts[i] + ui * (rz[i] * fl[k] * math.cos(a)) + vi * (rx[i] * fl[k] * math.sin(a))

    add_loft(mesh, rings, uv_rect, cap0=cap0, cap1=cap1)


def add_blade_loft(mesh, spine_yz, edge_yz, thick_arr, uv_rect, fuller=0.22, diamond_sharp=0.18):
    """Sculpt a double-sided beveled/fullered blade between a spine curve (z_s, y_s) and cutting edge (z_e, y_e).
    Each station has a 10-vertex sculpted cross-section (sharp edge, bevels, fuller hollow, spine ridge).
    """
    sp = np.asarray(spine_yz, dtype=float)
    ed = np.asarray(edge_yz, dtype=float)
    M = len(sp)
    th = np.broadcast_to(np.asarray(thick_arr, dtype=float), (M,))

    # Profile parameter s in [0..1] from spine (0) to cutting edge (1), both +X and -X sides
    # Around loop: edge(1,0) -> +X bevel(0.76) -> +X fuller(0.45) -> +X spine_cheek(0.14) -> spine(0,0) -> -X side
    s_loop = [1.0, 0.80, 0.52, 0.22, 0.0, 0.22, 0.52, 0.80]
    x_mult = [0.0, 0.55, 1.0 - fuller, 0.95, 0.0 if diamond_sharp < 0.05 else 0.55, -0.95, -(1.0 - fuller), -0.55]
    # Wait: spine (index 4) has 0 X offset; indices 3 & 5 give crisp spine thickness!
    K = len(s_loop)
    rings = np.zeros((M, K, 3), dtype=float)
    for i in range(M):
        zs, ys = sp[i]
        ze, ye = ed[i]
        t_half = 0.5 * th[i]
        for k in range(K):
            s = s_loop[k]
            z = zs + s * (ze - zs)
            y = ys + s * (ye - ys)
            x = x_mult[k] * t_half if k != 4 else 0.0
            rings[i, k] = [x, y, z]

    # Map UVs directly from (z, y) planar coordinates into uv_rect so artwork aligns cleanly!
    u0, v0, u1, v1 = uv_rect
    P_side = np.zeros((M, K + 1, 3), dtype=float)
    P_side[:, :K, :] = rings
    P_side[:, K, :] = rings[:, 0, :]

    z_all = P_side[..., 2]
    y_all = P_side[..., 1]
    z_min, z_max = float(z_all.min()), float(z_all.max())
    y_min, y_max = float(y_all.min()), float(y_all.max())
    UV = np.zeros((M, K + 1, 2), dtype=np.float32)
    UV[..., 0] = u0 + ((z_all - z_min) / max(1e-5, z_max - z_min)) * (u1 - u0)
    UV[..., 1] = v1 - ((y_all - y_min) / max(1e-5, y_max - y_min)) * (v1 - v0)

    P_flat = P_side.reshape(-1, 3)
    UV_flat = UV.reshape(-1, 2)
    # Check outward normal at mid-station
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
    N_arr = compute_smooth_normals(P_flat, T_arr, seam_pairs=seam_pairs)
    mesh.add_raw(P_flat, N_arr, UV_flat, T_arr)


def add_sculpted_shield_board(mesh, outline_fn, height, width, thickness=0.018, camber_z=0.036, camber_y=0.014,
                              boss_fn=None, uv_front=PbrAtlas512.UV_HERO, uv_back=None, uv_rim=None,
                              n_ang=64, n_rad=7):
    """Build a multi-ring cambered/sculpted shield board in Upright Display Space:
      - Front face at -X (normal pointing -X, boss protruding further toward -X)
      - Back face at x_back = -0.042 (normal pointing +X)
      - +Y is UP (top of shield), +Z is RIGHT when viewing the front face (-X)
      Caller rotates the finished shield + handle + trims by rot_x(180) into LeftHand grip frame!
    """
    uv_back = uv_front if uv_back is None else uv_back
    uv_rim = uv_back if uv_rim is None else uv_rim
    x_back_center = -0.042

    angles = np.linspace(0.0, 2.0 * math.pi, n_ang, endpoint=False)
    radii_frac = np.linspace(0.08, 1.0, n_rad)

    # Boundary points (z, y) for each angle
    bnd = np.array([outline_fn(a, width * 0.5, height * 0.5) for a in angles], dtype=float)  # (n_ang, 2): [z, y]

    def eval_surface(z, y, is_front):
        nz = z / max(1e-5, width * 0.5)
        ny = y / max(1e-5, height * 0.5)
        dish = camber_z * (nz * nz) + camber_y * (ny * ny)
        x_b = x_back_center + dish
        if not is_front:
            return x_b
        boss = boss_fn(z, y) if boss_fn is not None else 0.0
        # Bevel slightly near outer rim
        return x_b - thickness - boss

    # 1. Front sculpted surface (center + n_rad rings)
    u0, v0, u1, v1 = uv_front
    Pf = [[eval_surface(0.0, 0.0, True), 0.0, 0.0]]
    UVf = [[0.5 * (u0 + u1), 0.5 * (v0 + v1)]]
    for rf in radii_frac:
        bevel = 0.004 * max(0.0, (rf - 0.86) / 0.14)
        for k in range(n_ang):
            z = bnd[k, 0] * rf
            y = bnd[k, 1] * rf
            x = eval_surface(z, y, True) + bevel
            Pf.append([x, y, z])
            uu = u0 + (z / width + 0.5) * (u1 - u0)
            vv = v1 - (y / height + 0.5) * (v1 - v0)
            UVf.append([uu, vv])
    Pf = np.array(Pf, dtype=float)
    UVf = np.array(UVf, dtype=np.float32)
    Tf = []
    # Viewing -X face: +Z is right, +Y is up. Counter-clockwise on (Z, Y) has normal (B-A)x(C-A):
    # (+Z) x (+Y) = -X! Since angle=0 -> +Z, angle=pi/2 -> +Y, increasing k is CCW -> normal is -X!
    for k in range(n_ang):
        kn = (k + 1) % n_ang
        Tf.append([0, 1 + k, 1 + kn])
    for ri in range(n_rad - 1):
        b0 = 1 + ri * n_ang
        b1 = 1 + (ri + 1) * n_ang
        for k in range(n_ang):
            kn = (k + 1) % n_ang
            Tf.append([b0 + k, b1 + k, b1 + kn])
            Tf.append([b0 + k, b1 + kn, b0 + kn])
    Tf = np.array(Tf, dtype=np.int64)
    Nf = compute_smooth_normals(Pf, Tf)
    mesh.add_raw(Pf, Nf, UVf, Tf)

    # 2. Back cambered surface (normal +X)
    bu0, bv0, bu1, bv1 = uv_back
    Pb = [[eval_surface(0.0, 0.0, False), 0.0, 0.0]]
    UVb = [[0.5 * (bu0 + bu1), 0.5 * (bv0 + bv1)]]
    for rf in radii_frac:
        for k in range(n_ang):
            z = bnd[k, 0] * rf
            y = bnd[k, 1] * rf
            x = eval_surface(z, y, False)
            Pb.append([x, y, z])
            uu = bu0 + (z / width + 0.5) * (bu1 - bu0)
            vv = bv1 - (y / height + 0.5) * (bv1 - bv0)
            UVb.append([uu, vv])
    Pb = np.array(Pb, dtype=float)
    UVb = np.array(UVb, dtype=np.float32)
    Tb = []
    for k in range(n_ang):
        kn = (k + 1) % n_ang
        Tb.append([0, 1 + kn, 1 + k])
    for ri in range(n_rad - 1):
        b0 = 1 + ri * n_ang
        b1 = 1 + (ri + 1) * n_ang
        for k in range(n_ang):
            kn = (k + 1) % n_ang
            Tb.append([b0 + k, b0 + kn, b1 + kn])
            Tb.append([b0 + k, b1 + kn, b1 + k])
    Tb = np.array(Tb, dtype=np.int64)
    Nb = compute_smooth_normals(Pb, Tb)
    mesh.add_raw(Pb, Nb, UVb, Tb)

    # 3. Rounded/beveled outer rim connecting front outer ring and back outer ring
    f_outer = Pf[1 + (n_rad - 1) * n_ang:]
    b_outer = Pb[1 + (n_rad - 1) * n_ang:]
    mid_outer = 0.5 * (f_outer + b_outer)
    # Push mid_outer slightly outward radially for a rounded edge
    out_dir = np.column_stack([np.zeros(n_ang), bnd[:, 1], bnd[:, 0]])
    out_dir /= np.maximum(np.linalg.norm(out_dir, axis=1, keepdims=True), 1e-6)
    mid_outer = mid_outer + out_dir * 0.0055
    add_loft(mesh, np.stack([f_outer, mid_outer, b_outer], axis=0), uv_rim, cap0=False, cap1=False)

    return bnd, eval_surface


def add_shield_rear_grip(mesh, uv_wood, uv_wrap, grip_span=0.14):
    """Sculpted ergonomic rear grip bar & forearm lashing pads in Upright Display Space:
      Board back is at x = -0.042; closed fist origin is at [0, 0, 0], handle bar sits at x = -0.010!
    """
    # Carved hardwood/bronze grip arch from y = -0.10 to +0.10 curving out from x=-0.044 to x=-0.010
    ys = np.linspace(-grip_span, grip_span, 15)
    pts = []
    rz = []
    rx = []
    for y in ys:
        t = abs(y) / grip_span
        arch = math.cos(0.5 * math.pi * min(1.0, max(0.0, (t - 0.52) / 0.48))) ** 1.2 if t > 0.52 else 1.0
        x = -0.045 + 0.035 * arch
        pts.append([x, y, 0.0])
        rz.append(0.0145 + 0.006 * (t ** 2))
        rx.append(0.0125 + 0.004 * (t ** 2))
    sweep_curve(mesh, pts, rz, rx, uv_wrap, n_sides=14, cap0=True, cap1=True)

    # Upper & lower mounting bolsters riveted to the back of the shield board
    for sy in (-1.0, 1.0):
        yc = sy * grip_span * 0.92
        bol = [[x, yc, 0.0] for x in (-0.046, -0.032)]
        sweep_curve(mesh, bol, [0.034, 0.024], [0.030, 0.020], uv_wood, n_sides=12)


# ==============================================================================
# Sculpted Ancestor / Beast Relief Helper
# ==============================================================================
def add_sculpted_visage_disc(mesh, center_xyz, radius_y, radius_z, depth_x, uv_rect, closed_eyes=True,
                             face_dir=-1.0, grid_n=22):
    """Sculpt a 3D metallic or wooden ancestor/totem face relief (brow ridge, nose bridge, cheeks, lips, eyes)."""
    cx, cy, cz = center_xyz
    ny_g = nz_g = int(grid_n)
    P = []
    UV = []
    u0, v0, u1, v1 = uv_rect
    ys = np.linspace(-1.0, 1.0, ny_g)
    zs = np.linspace(-1.0, 1.0, nz_g)
    for iy, yn in enumerate(ys):
        for iz, zn in enumerate(zs):
            r2 = yn * yn + zn * zn
            r = math.sqrt(r2)
            clamp_s = 1.0 / max(1.0, r)
            yc = yn * clamp_s
            zc = zn * clamp_s
            dome = max(0.0, 1.0 - (yc * yc + zc * zc)) ** 0.65
            # Nose bridge along zc=0, yc in [-0.25..+0.40]
            nose = 0.34 * math.exp(-((zc / 0.16) ** 2)) * math.exp(-(((yc - 0.05) / 0.34) ** 2))
            # Supraorbital brow arch
            brow_y = 0.34 - 0.12 * (zc * zc)
            brow = 0.24 * math.exp(-(((yc - brow_y) / 0.11) ** 2)) * math.exp(-((zc / 0.72) ** 2))
            # Eyes at zc = +-0.36, yc = 0.18
            e_dist = min(
                ((zc - 0.36) / 0.20) ** 2 + ((yc - 0.18) / 0.11) ** 2,
                ((zc + 0.36) / 0.20) ** 2 + ((yc - 0.18) / 0.11) ** 2,
            )
            if closed_eyes:
                # Serene closed-eye slit ridge with recessed socket
                slit = math.exp(-(((yc - 0.17) / 0.032) ** 2)) * math.exp(-(((abs(zc) - 0.36) / 0.18) ** 2))
                eye = -0.14 * math.exp(-e_dist) + 0.12 * slit
            else:
                # Fierce wide-open bulging eyeball inside carved ovoid socket!
                eye_ball = 0.28 * math.exp(-e_dist * 2.2)
                socket = -0.16 * math.exp(-e_dist * 0.85)
                eye = socket + eye_ball
            # Serene / fierce mouth at yc = -0.34
            mouth = 0.16 * math.exp(-(((yc + 0.34) / 0.08) ** 2)) * math.exp(-((zc / 0.30) ** 2))
            mouth_line = -0.12 * math.exp(-(((yc + 0.34) / 0.025) ** 2)) * math.exp(-((zc / 0.26) ** 2))

            h = (0.55 * dome + nose + brow + eye + mouth + mouth_line) * max(0.0, 1.0 - 0.85 * (yc * yc + zc * zc))
            P.append([cx + face_dir * depth_x * h, cy + yc * radius_y, cz + zc * radius_z])
            UV.append([u0 + (zc * 0.5 + 0.5) * (u1 - u0), v1 - (yc * 0.5 + 0.5) * (v1 - v0)])

    P = np.array(P, dtype=float)
    UV = np.array(UV, dtype=np.float32)
    T = []
    for iy in range(ny_g - 1):
        for iz in range(nz_g - 1):
            a = iy * nz_g + iz
            b = a + 1
            c = a + nz_g + 1
            d = a + nz_g
            # skip corner quads collapsed onto circle boundary
            if np.linalg.norm(P[b] - P[a]) < 1e-5 or np.linalg.norm(P[d] - P[a]) < 1e-5:
                continue
            if face_dir < 0:
                T.append([a, b, c])
                T.append([a, c, d])
            else:
                T.append([a, c, b])
                T.append([a, d, c])
    T = np.array(T, dtype=np.int64)
    N = compute_smooth_normals(P, T)
    mesh.add_raw(P, N, UV, T)


# ==============================================================================
# Procedural Cultural Artwork Painters (256x512 Hero Canvas)
# ==============================================================================
def paint_rarrk_crosshatch(draw, x0, y0, x1, y1, bg_col, cols, step=9):
    """Paint authentic Arnhem Land polychrome rarrk fine diagonal cross-hatching bands."""
    draw.rectangle([x0, y0, x1, y1], fill=bg_col)
    n_bands = max(2, (y1 - y0) // 46)
    bh = (y1 - y0) / n_bands
    for b in range(n_bands):
        by0 = int(y0 + b * bh)
        by1 = int(y0 + (b + 1) * bh)
        c_main = cols[b % len(cols)]
        c_alt = cols[(b + 1) % len(cols)]
        parity = 1 if (b % 2 == 0) else -1
        for k in range(-260, 320, step):
            if parity > 0:
                draw.line([(x0 + k, by0), (x0 + k + (by1 - by0), by1)], fill=c_main, width=2)
            else:
                draw.line([(x0 + k + (by1 - by0), by0), (x0 + k, by1)], fill=c_main, width=2)
            if (k // step) % 3 == 0:
                draw.line([(x0 + k, by1), (x0 + k + (by1 - by0) // 2, by0)], fill=c_alt, width=1)
        # Pipeclay & charcoal divider lines with Kayapo/Arnhem dot-meshes
        draw.line([(x0, by0), (x1, by0)], fill=(242, 234, 214, 245), width=3)
        draw.line([(x0, by0 + 3), (x1, by0 + 3)], fill=(28, 25, 24, 235), width=2)
        for dx in range(x0 + 8, x1 - 4, 10):
            draw.ellipse([dx - 2, by0 - 2, dx + 2, by0 + 2], fill=(64, 158, 142, 240))


def paint_open_hand_stencil(im, cx, cy, scale=1.0):
    """Paint the canonical Painted Men stencilled ochre & pipeclay open handprint inside concentric Dreaming rings."""
    draw = ImageDraw.Draw(im)
    # Concentric Dreaming waterhole & animal-track rings around (cx, cy)
    ring_specs = [
        (108, (238, 228, 206, 225), 4),
        (96,  (178, 56, 34, 230),   6),
        (83,  (30, 27, 25, 235),    4),
        (72,  (62, 148, 134, 220),  4),
        (61,  (214, 156, 52, 230),  4),
    ]
    for rad, col, w in ring_specs:
        rx = int(rad * 0.88 * scale)
        ry = int(rad * 1.18 * scale)
        draw.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], outline=col, width=w)
    # Dotted Dreaming track-marks along middle ring
    for k in range(28):
        a = 2.0 * math.pi * k / 28.0
        px = cx + int(89 * 0.88 * scale * math.cos(a))
        py = cy + int(89 * 1.18 * scale * math.sin(a))
        draw.ellipse([px - 3, py - 3, px + 3, py + 3], fill=(244, 238, 222, 245))

    # Sprayed pipeclay + red-ochre halo behind the stencilled hand!
    halo = Image.new('RGBA', im.size, (0, 0, 0, 0))
    hd = ImageDraw.Draw(halo)
    hd.ellipse([cx - int(58 * scale), cy - int(74 * scale), cx + int(58 * scale), cy + int(68 * scale)],
               fill=(244, 234, 210, 235))
    hd.ellipse([cx - int(46 * scale), cy - int(62 * scale), cx + int(46 * scale), cy + int(56 * scale)],
               fill=(206, 72, 38, 185))
    halo = halo.filter(ImageFilter.GaussianBlur(radius=9))
    im.alpha_composite(halo)

    # Negative-space stencilled open hand silhouette in deep charcoal-umbrian red-brown
    draw = ImageDraw.Draw(im)
    hand_col = (58, 24, 18, 252)
    # Palm
    pw, ph = int(23 * scale), int(27 * scale)
    draw.rounded_rectangle([cx - pw, cy - int(8 * scale), cx + pw, cy + ph + int(10 * scale)],
                           radius=int(12 * scale), fill=hand_col)
    # Wrist base
    draw.rectangle([cx - int(15 * scale), cy + ph, cx + int(15 * scale), cy + ph + int(22 * scale)], fill=hand_col)
    # 5 splayed fingers (thumb, index, middle, ring, pinky)
    fingers = [
        (-20, 12, -44, -8,  9),   # Thumb splayed left
        (-15, -6, -24, -52, 8),   # Index
        ( -3, -9,  -4, -60, 8.5), # Middle
        (  9, -7,  16, -54, 8),   # Ring
        ( 18, -1,  33, -38, 7),   # Pinky
    ]
    for x0, y0, x1, y1, fw in fingers:
        p0 = (cx + int(x0 * scale), cy + int(y0 * scale))
        p1 = (cx + int(x1 * scale), cy + int(y1 * scale))
        w_px = max(3, int(fw * scale))
        draw.line([p0, p1], fill=hand_col, width=w_px)
        r_tip = w_px // 2
        draw.ellipse([p1[0] - r_tip, p1[1] - r_tip, p1[0] + r_tip, p1[1] + r_tip], fill=hand_col)

    # Fine spatter dots around stencil edge for authentic blown-pigment feel
    rng = np.random.default_rng(701)
    for _ in range(180):
        ang = rng.uniform(0, 2 * math.pi)
        rr = rng.uniform(34, 68) * scale
        sx = int(cx + rr * 0.9 * math.cos(ang))
        sy = int(cy - 8 * scale + rr * 1.15 * math.sin(ang))
        if 4 <= sx < 252 and 4 <= sy < 508:
            c = (246, 238, 218, 215) if rng.random() < 0.65 else (196, 62, 34, 210)
            draw.ellipse([sx - 1, sy - 1, sx + 1, sy + 1], fill=c)


def paint_formline_stormbird(im, wide_open_eyes=True):
    """Paint bold PNW Tlingit formline Storm-Bird / Kim-un-kamuy crest with WIDE-OPEN eyes on 256x512 canvas."""
    draw = ImageDraw.Draw(im)
    blk = (22, 24, 27, 248)
    red = (188, 44, 34, 242)
    teal = (46, 138, 124, 238)
    cream = (228, 214, 186, 215)
    copper = (208, 124, 72, 255)

    # Outer primary black & cinnabar border frame
    draw.rounded_rectangle([10, 14, 246, 498], radius=34, outline=blk, width=10)
    draw.rounded_rectangle([20, 24, 236, 488], radius=26, outline=red, width=6)

    # Upper crest: Storm-Bird brow & ears
    for sgn in (-1, 1):
        cx = 128 + sgn * 56
        # Ear U-form above brow
        draw.rounded_rectangle([cx - 34, 44, cx + 34, 110], radius=18, fill=blk)
        draw.rounded_rectangle([cx - 24, 54, cx + 24, 102], radius=12, fill=red)
        draw.ellipse([cx - 12, 66, cx + 12, 92], fill=teal)

        # Primary formline eye ovoid!
        draw.rounded_rectangle([cx - 44, 122, cx + 44, 188], radius=24, fill=blk)
        draw.rounded_rectangle([cx - 35, 130, cx + 35, 180], radius=18, fill=cream)
        draw.rounded_rectangle([cx - 28, 135, cx + 28, 175], radius=15, fill=teal)
        if wide_open_eyes:
            # Fierce WIDE-OPEN copper & emerald-ringed eye deliberately mocking Eternia's closed eyes!
            draw.ellipse([cx - 20, 136, cx + 20, 174], fill=blk)
            draw.ellipse([cx - 15, 141, cx + 15, 169], fill=copper)
            draw.ellipse([cx - 8, 148, cx + 8, 162], fill=(16, 18, 20, 255))
            draw.ellipse([cx - 5, 147, cx - 1, 151], fill=(250, 246, 235, 255))

    # Central hooked Storm-Bird beak & nostril ovoid
    draw.polygon([(128, 148), (94, 236), (128, 268), (162, 236)], fill=blk)
    draw.polygon([(128, 162), (104, 232), (128, 254), (152, 232)], fill=red)
    draw.ellipse([114, 198, 142, 224], fill=teal, outline=blk, width=3)

    # Wing & claw U-forms flanking the lower torso panel + Ainu moreu spiral accents
    for sgn in (-1, 1):
        wx = 128 + sgn * 64
        draw.rounded_rectangle([wx - 36, 276, wx + 36, 412], radius=22, fill=blk)
        draw.rounded_rectangle([wx - 26, 288, wx + 26, 398], radius=16, fill=red)
        draw.rounded_rectangle([wx - 15, 304, wx + 15, 382], radius=10, fill=teal)
        # Split-U feather relief
        draw.polygon([(wx, 312), (wx - 7, 376), (wx + 7, 376)], fill=blk)

    # Central chest ovoid & tail-fan at bottom
    draw.rounded_rectangle([88, 286, 168, 378], radius=20, fill=blk)
    draw.rounded_rectangle([98, 296, 158, 368], radius=14, fill=teal)
    draw.ellipse([110, 312, 146, 352], fill=red, outline=blk, width=4)
    for k in range(-2, 3):
        tx = 128 + k * 24
        draw.rounded_rectangle([tx - 10, 418, tx + 10, 476], radius=8, fill=blk)
        draw.rounded_rectangle([tx - 6, 424, tx + 6, 468], radius=4, fill=red if k % 2 == 0 else teal)


def paint_moreu_spirals_and_whale(im):
    """Paint Hueru-Kuran Ainu moreu wave-spirals, breaching whale flukes & wide-open emerald-nephrite horizon eyes."""
    draw = ImageDraw.Draw(im)
    indigo = (24, 38, 58, 238)
    ivory = (236, 230, 214, 240)
    jade_hi = (52, 178, 126, 250)
    jade_dk = (20, 96, 68, 252)
    ochre = (186, 92, 52, 225)

    # Outer Ainu moreu border frame
    draw.rounded_rectangle([14, 18, 242, 494], radius=96, outline=indigo, width=9)
    draw.rounded_rectangle([24, 28, 232, 484], radius=88, outline=ivory, width=4)

    # Symmetrical Ainu moreu thorn-spirals top & bottom
    for cy_s in (98, 414):
        for sgn in (-1, 1):
            cx_s = 128 + sgn * 44
            pts = []
            for t in np.linspace(0.0, 3.4 * math.pi, 55):
                r = 4.0 + 3.0 * t
                pts.append((cx_s + sgn * r * math.cos(t), cy_s + r * math.sin(t)))
            draw.line(pts, fill=ivory, width=5)
            draw.line(pts, fill=indigo, width=2)
            # Ayus thornicks
            draw.polygon([(cx_s, cy_s - 22), (cx_s + sgn * 12, cy_s - 34), (cx_s + sgn * 6, cy_s - 16)], fill=ivory)

    # Central emerald-nephrite breaching whale-fluke medallion
    draw.ellipse([54, 182, 202, 330], fill=jade_dk, outline=ivory, width=5)
    draw.ellipse([66, 194, 190, 318], fill=jade_hi, outline=ochre, width=3)
    # Breaching whale tail flukes sweeping left & right
    fluke = [
        (128, 306), (114, 266), (72, 232), (62, 212), (98, 222),
        (122, 242), (128, 228), (134, 242), (158, 222), (194, 212),
        (184, 232), (142, 266),
    ]
    draw.polygon(fluke, fill=indigo, outline=ivory)
    # Twin wide-open emerald-nephrite & nacre horizon eyes watching for Ghost Tsunamis!
    for sgn in (-1, 1):
        ex = 128 + sgn * 42
        ey = 154
        draw.ellipse([ex - 24, ey - 15, ex + 24, ey + 15], fill=indigo, outline=ivory, width=3)
        draw.ellipse([ex - 14, ey - 11, ex + 14, ey + 11], fill=(68, 208, 152, 255))
        draw.ellipse([ex - 6, ey - 6, ex + 6, ey + 6], fill=(14, 22, 28, 255))
        draw.ellipse([ex - 4, ey - 4, ex - 1, ey - 1], fill=(248, 252, 250, 255))


def paint_hayrant_cyber_tate(im):
    """Paint Hayrant cyber-formline gold & cyan PCB traces + sleeping formline ovoids + bronze ancestor boss."""
    draw = ImageDraw.Draw(im)
    gold_im = Image.new('L', im.size, 0)
    gd = ImageDraw.Draw(gold_im)

    bronze_dk = (66, 52, 36, 245)
    gold = (224, 182, 78, 250)
    cyan = (68, 214, 218, 245)
    celadon = (168, 204, 186, 240)
    tar_blk = (24, 24, 28, 240)

    # Hexagonal coffin/tate frame
    hex_pts = [(64, 18), (192, 18), (242, 96), (242, 416), (192, 494), (64, 494), (14, 416), (14, 96)]
    draw.polygon(hex_pts, outline=bronze_dk)
    for k in range(len(hex_pts)):
        p0, p1 = hex_pts[k], hex_pts[(k + 1) % len(hex_pts)]
        draw.line([p0, p1], fill=gold, width=7)
        gd.line([p0, p1], fill=235, width=7)

    # Symmetrical PCB circuit traces + sleeping cyber-formline ovoids
    for sgn in (-1, 1):
        for y0, y1 in ((70, 178), (334, 442)):
            cx = 128 + sgn * 52
            draw.rounded_rectangle([cx - 34, y0, cx + 34, y1], radius=16, fill=tar_blk, outline=gold, width=4)
            gd.rounded_rectangle([cx - 34, y0, cx + 34, y1], radius=16, outline=220, width=4)
            # Sleeping closed-slit ovoid eye inside PCB frame
            ym = (y0 + y1) // 2
            draw.line([(cx - 20, ym), (cx + 20, ym)], fill=cyan, width=4)
            # 45-degree PCB traces & solder via pads leading to central ancestor boss
            trace = [(cx, y1 if y0 < 200 else y0), (cx - sgn * 22, 256 + (-46 if y0 < 200 else 46)), (128 + sgn * 18, 256)]
            draw.line(trace, fill=cyan, width=4)
            draw.line([(p[0] + 3, p[1]) for p in trace], fill=gold, width=2)
            gd.line([(p[0] + 3, p[1]) for p in trace], fill=220, width=2)
            for px, py in trace:
                draw.ellipse([px - 5, py - 5, px + 5, py + 5], fill=gold, outline=tar_blk, width=2)
                gd.ellipse([px - 5, py - 5, px + 5, py + 5], fill=240)
                draw.ellipse([px - 2, py - 2, px + 2, py + 2], fill=celadon)

    # Central serene CLOSED-EYE bronze Eternian ancestor mask medallion
    draw.ellipse([66, 186, 190, 326], fill=(164, 128, 72, 255), outline=gold, width=5)
    gd.ellipse([66, 186, 190, 326], fill=235)
    # Closed serene eyelids (downward crescent arcs — NEVER open!)
    for sgn in (-1, 1):
        ex = 128 + sgn * 26
        draw.arc([ex - 16, 232, ex + 16, 250], start=10, end=170, fill=tar_blk, width=4)
        draw.arc([ex - 18, 224, ex + 18, 244], start=195, end=345, fill=gold, width=2)
    # Nose & serene closed mouth
    draw.line([(128, 232), (128, 272)], fill=(208, 170, 98, 255), width=5)
    draw.line([(112, 288), (144, 288)], fill=tar_blk, width=3)
    return gold_im


# ==============================================================================
# 13 Bespoke Cultural Weapons & Shields Sculptors
# ==============================================================================

# 1. msh_painted_woomera_dart (painted_men, R, spear)
def build_painted_woomera_dart():
    atlas = PbrAtlas512()
    atlas.set_hero_base('painted/rarrk-bark', tint=(1.02, 0.94, 0.86), contrast=1.18, rough_bias=0.05, repeat_y=2.5, repeat_x=1.2)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    cols = [(188, 56, 32, 235), (242, 232, 208, 235), (218, 158, 48, 230), (58, 148, 134, 225)]
    paint_rarrk_crosshatch(hd, 18, 24, 238, 488, (92, 42, 26, 165), cols, step=10)
    atlas.overlay_hero_art(hero_im, met_val=0.0, rough_val=0.68, bump_strength=2.8)

    uv_mahogany = atlas.set_slot(0, 'wood.totem.adzed', tint=(0.68, 0.34, 0.22), contrast=1.15, rough_bias=-0.05)
    uv_resin = atlas.set_slot(1, 'leather.cuir_bouilli', tint=(0.24, 0.18, 0.15), contrast=1.1, rough_bias=0.08)
    uv_bone = atlas.set_slot(2, 'plaster.ganch.carved', tint=(0.95, 0.90, 0.78), contrast=0.85, rough_bias=-0.10)
    uv_willow = atlas.set_slot(3, 'wood.beam', tint=(0.92, 0.76, 0.52), contrast=1.1)
    uv_ochre_band = atlas.set_slot(4, 'rock.danxia.handstencils', tint=(1.08, 0.82, 0.68), contrast=1.2)
    uv_quartz = atlas.set_slot(5, 'stone.obsidian.pancake_flaked', tint=(0.88, 0.84, 0.78), contrast=1.25, rough_bias=-0.22)
    uv_sinew = atlas.set_slot(6, 'fibre.rope', tint=(0.82, 0.68, 0.48), contrast=1.1)

    m = SculptMesh()
    # A. Mountain-mahogany leaf-section woomera (0.72 m: y = -0.62 rear peg tip to y = +0.10 forward grip knob)
    # Sculpted concave spooned leaf body behind hand (-0.60 .. -0.05) + cylindrical handle (-0.05 .. +0.08) + spinifex resin knob
    ys_w = np.linspace(-0.62, 0.08, 28)
    n_k = 20
    ang = np.linspace(0.0, 2.0 * math.pi, n_k, endpoint=False)
    rings_w = np.zeros((len(ys_w), n_k, 3), dtype=float)
    for i, y in enumerate(ys_w):
        if y < -0.05:
            t = (y - (-0.62)) / 0.57  # 0 at rear peg tip, 1 at handle throat
            leaf_w = 0.010 + 0.044 * math.sin(math.pi * (t ** 0.82))  # Half-width along X (up to 10.8 cm total leaf width!)
            leaf_th = 0.005 + 0.004 * math.sin(math.pi * t)
            dish = 0.016 * math.sin(math.pi * t)                      # Concave trough cradling the dart toward +Z!
            z_arc = -0.014 * math.sin(math.pi * t)
            c_cant, s_cant = math.cos(math.radians(32.0)), math.sin(math.radians(32.0))
            for k, a in enumerate(ang):
                lx = leaf_w * math.cos(a)
                lz = leaf_th * math.sin(a) + dish * (lx / max(1e-4, leaf_w)) ** 2
                cx = lx * c_cant - lz * s_cant
                cz = lx * s_cant + lz * c_cant + z_arc
                rings_w[i, k] = [cx, y, cz]
        else:
            r = 0.0145 - 0.002 * ((y + 0.05) / 0.13)
            for k, a in enumerate(ang):
                rings_w[i, k] = [r * math.cos(a), y, r * math.sin(a)]
    add_loft(m, rings_w, PbrAtlas512.UV_HERO, cap0=True, cap1=True)

    # Spinifex black resin grip bulb & carved tail-stop knob (y = +0.055 .. +0.105)
    ys_res = np.linspace(0.050, 0.105, 9)
    r_res = [0.015, 0.021, 0.025, 0.026, 0.024, 0.020, 0.015, 0.009, 0.002]
    sweep_curve(m, [[0.0, y, 0.0] for y in ys_res], r_res, r_res, uv_resin, n_sides=16)
    # Sinew grip wrap around [0, -0.045..+0.048, 0]
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.045, 0.048, 8)], 0.0158, 0.0158, uv_sinew, n_sides=16, flute_amp=0.05, flute_freq=8)

    # Carved kangaroo/wallaby bone peg lashed with resin at rear of woomera (y = -0.615 .. -0.575 -> engaging dart nock at z = +0.025)
    sweep_curve(m, [[0.0, -0.605, 0.002], [0.0, -0.585, 0.008], [0.0, -0.575, 0.016]], [0.013, 0.015, 0.012], [0.014, 0.016, 0.012], uv_resin, n_sides=12)
    sweep_curve(m, [[0.0, -0.585, 0.012], [0.0, -0.596, 0.022], [0.0, -0.602, 0.026]], [0.006, 0.0045, 0.0022], [0.006, 0.0045, 0.0022], uv_bone, n_sides=10)

    # B. Poised 1.45 m ochre-banded willow dart (seated on bone peg at y = -0.60, z = +0.025 -> barbed tip at y = +0.85, z = +0.024)
    ys_d = np.linspace(-0.60, 0.71, 20)
    r_d = [0.0065 + 0.0030 * math.sin(math.pi * min(1.0, (y + 0.60) / 1.15)) for y in ys_d]
    sweep_curve(m, [[0.0, y, 0.025] for y in ys_d], r_d, r_d, uv_willow, n_sides=12)
    # Polychrome ochre & pipeclay painted bands along the willow dart shaft
    for y_b0, y_b1 in ((-0.46, -0.32), (-0.16, -0.06), (0.22, 0.36), (0.52, 0.66)):
        sweep_curve(m, [[0.0, y_b0, 0.025], [0.0, y_b1, 0.025]], 0.0098, 0.0098, uv_ochre_band, n_sides=12)
    # Resin & sinew foreshaft socket + knapped pale quartz / hardwood barbed spearhead (y = +0.69 .. +0.85)
    sweep_curve(m, [[0.0, 0.68, 0.025], [0.0, 0.725, 0.025]], [0.010, 0.012], [0.010, 0.011], uv_resin, n_sides=12)
    sp_yz = [(0.018, 0.72), (0.014, 0.76), (0.018, 0.80), (0.025, 0.85)]
    ed_yz = [(0.032, 0.72), (0.044, 0.75), (0.036, 0.80), (0.025, 0.85)]
    add_blade_loft(m, sp_yz, ed_yz, [0.011, 0.010, 0.007, 0.001], uv_quartz, fuller=0.10, diamond_sharp=0.25)
    # 3 carved bone/hardwood unilateral barbs along +Z edge
    for yb in (0.745, 0.775, 0.805):
        sweep_curve(m, [[0.0, yb + 0.016, 0.031], [0.0, yb - 0.014, 0.048]], [0.0045, 0.0012], [0.0035, 0.0012], uv_bone, n_sides=8)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_painted_woomera_dart',
        'label': 'Painted Men Rarrk Woomera & Willow Dart',
        'hand': 'R',
        'kind': 'spear',
        'glb': 'pieces/props/msh_painted_woomera_dart.glb',
        'grip': 'fist',
        'people': 'painted_men',
        'culture_label': 'Painted Men',
        'subset': 'Payntja-Mana Arms',
        'src': 'build_utari_painted_arms.py',
        'support': [0.0, 0.18, 0.025, 0.0, 0.48, 0.025],
        'blade': [0.55, 0.85],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 2. msh_painted_rarrk_club (painted_men, R, mace)
def build_painted_rarrk_club():
    atlas = PbrAtlas512()
    atlas.set_hero_base('rock.danxia.handstencils.b', tint=(1.04, 0.92, 0.84), contrast=1.18, rough_bias=0.04, repeat_y=2.0, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    cols = [(192, 54, 30, 240), (244, 236, 216, 242), (30, 28, 28, 240), (54, 156, 140, 238)]
    paint_rarrk_crosshatch(hd, 14, 18, 242, 494, (132, 42, 26, 185), cols, step=9)
    # Bold Kayapo/Arnhem concentric diamond eye & celadonite dot-meshes on the paddle strike-head
    cx, cy = 128, 175
    for r, col in ((84, (28, 26, 26, 248)), (68, (244, 236, 216, 245)), (52, (54, 156, 140, 245)), (34, (194, 54, 30, 248)), (16, (244, 236, 216, 250))):
        hd.polygon([(cx, cy - int(r * 1.25)), (cx + r, cy), (cx, cy + int(r * 1.25)), (cx - r, cy)], fill=col)
    for a_i in range(24):
        ang = 2.0 * math.pi * a_i / 24.0
        px = cx + int(76 * math.cos(ang))
        py = cy + int(96 * math.sin(ang))
        hd.ellipse([px - 3, py - 3, px + 3, py + 3], fill=(246, 240, 224, 250))
    atlas.overlay_hero_art(hero_im, met_val=0.0, rough_val=0.64, bump_strength=3.2)

    uv_oak = atlas.set_slot(0, 'wood.totem.adzed.b', tint=(0.62, 0.36, 0.22), contrast=1.15)
    uv_grip = atlas.set_slot(1, 'fibre.rope', tint=(0.76, 0.62, 0.44), contrast=1.15)
    uv_resin = atlas.set_slot(2, 'leather.cuir_bouilli', tint=(0.22, 0.16, 0.14), contrast=1.1)
    uv_feather = atlas.set_slot(3, 'plumage.feathers.raptor', tint=(0.35, 0.86, 0.78), contrast=1.25, rough_bias=0.05)
    uv_feather2 = atlas.set_slot(4, 'plumage.contour.corvid', tint=(0.95, 0.42, 0.24), contrast=1.25)

    m = SculptMesh()
    # Curved canyon-oak lil-lil / paddle war-club (0.82 m: y = -0.18 feather pommel to y = +0.64 strike-head apex)
    # Shaft from y = -0.11 to y = +0.32 curving gently, then flaring into asymmetric forward-beaked fluted paddle head (+Z)!
    ys = np.linspace(-0.11, 0.64, 32)
    spine_yz = []
    edge_yz = []
    thick = []
    for y in ys:
        if y < 0.28:
            t = (y + 0.11) / 0.39
            zc = -0.008 * math.sin(math.pi * t)
            w = 0.015 + 0.006 * (t ** 2)
            spine_yz.append((zc - w, y))
            edge_yz.append((zc + w, y))
            thick.append(0.027 - 0.003 * t)
        else:
            u = (y - 0.28) / 0.36  # 0..1 across fluted strike-head
            # Asymmetric forward-curved lil-lil strike beak toward +Z!
            z_back = -0.021 - 0.022 * math.sin(math.pi * (u ** 0.85))
            z_front = 0.021 + 0.095 * (math.sin(math.pi * (u ** 0.72)) ** 1.15)
            if u > 0.96:
                s_tip = (1.0 - u) / 0.04
                z_mid = 0.032
                z_back = z_mid + (z_back - z_mid) * s_tip
                z_front = z_mid + (z_front - z_mid) * s_tip
            spine_yz.append((z_back, y))
            edge_yz.append((z_front, y))
            thick.append(0.024 * (1.0 - 0.45 * u) + 0.004)
    add_blade_loft(m, spine_yz, edge_yz, thick, PbrAtlas512.UV_HERO, fuller=0.14, diamond_sharp=0.22)

    # Cord-wrapped grip & spinifex resin pommel collar
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.065, 0.075, 10)], 0.0175, 0.016, uv_grip, n_sides=14, flute_amp=0.05, flute_freq=8)
    sweep_curve(m, [[0.0, -0.115, 0.0], [0.0, -0.092, 0.0], [0.0, -0.068, 0.0]], [0.018, 0.025, 0.018], [0.018, 0.024, 0.017], uv_resin, n_sides=14)

    # Korona iridescent teal & ochre feather pommel tuft (y = -0.11 .. -0.18)
    for k in range(7):
        ang = 2.0 * math.pi * k / 7.0
        dx, dz = math.cos(ang), math.sin(ang)
        uv_f = uv_feather if k % 2 == 0 else uv_feather2
        pts_f = [
            [0.006 * dx, -0.112, 0.006 * dz],
            [0.018 * dx, -0.145, 0.018 * dz],
            [0.026 * dx, -0.180, 0.026 * dz],
        ]
        sweep_curve(m, pts_f, [0.005, 0.012, 0.002], [0.0025, 0.004, 0.001], uv_f, n_sides=8, twist_deg=[0, 25, 45])

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_painted_rarrk_club',
        'label': 'Painted Men Rarrk Lil-Lil War-Club',
        'hand': 'R',
        'kind': 'mace',
        'glb': 'pieces/props/msh_painted_rarrk_club.glb',
        'grip': 'fist',
        'people': 'painted_men',
        'culture_label': 'Painted Men',
        'subset': 'Payntja-Mana Arms',
        'src': 'build_utari_painted_arms.py',
        'support': [0.0, -0.1, 0.0, 0.0, 0.34, 0.0],
        'blade': [0.38, 0.64],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 3. msh_painted_bark_shield (painted_men, L, shield)
def build_painted_bark_shield():
    atlas = PbrAtlas512()
    atlas.set_hero_base('rock.danxia.handstencils', tint=(0.98, 0.88, 0.78), contrast=1.15, rough_bias=0.06, repeat_y=2.2, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    cols = [(186, 54, 30, 232), (242, 234, 212, 235), (32, 28, 26, 235), (58, 152, 136, 225)]
    # Top and bottom rarrk cross-hatched chevron fields
    paint_rarrk_crosshatch(hd, 12, 12, 244, 136, (108, 42, 24, 190), cols, step=9)
    paint_rarrk_crosshatch(hd, 12, 376, 244, 500, (108, 42, 24, 190), cols, step=9)
    # Central Dreaming concentric rings + canonical STENCILLED OPEN HAND!
    paint_open_hand_stencil(hero_im, 128, 256, scale=1.04)
    atlas.overlay_hero_art(hero_im, met_val=0.0, rough_val=0.72, bump_strength=3.0)

    uv_bark_back = atlas.set_slot(0, 'cloth.bark.cedar', tint=(0.66, 0.44, 0.28), contrast=1.2, rough_bias=0.08)
    uv_rim = atlas.set_slot(1, 'wood.totem.adzed', tint=(0.52, 0.30, 0.18), contrast=1.15)
    uv_rattan = atlas.set_slot(2, 'fibre.wicker', tint=(0.82, 0.66, 0.42), contrast=1.15)

    m = SculptMesh()

    # Elongated narrow cured-bark & hardwood parrying shield (0.92 m x 0.34 m) with tapered pointed-oval marru silhouette
    def bark_outline(ang, hw, hh):
        ca, sa = math.cos(ang), math.sin(ang)
        # Taper width smoothly toward top & bottom tips like an Arnhem/rainforest parrying shield
        taper = max(0.22, math.cos(0.41 * math.pi * abs(sa)) ** 0.72)
        z = hw * ca * taper / max(0.35, abs(ca) if abs(ca) > 0.99 else 1.0)
        z = hw * ca * (0.30 + 0.70 * (1.0 - sa * sa) ** 0.55)
        y = hh * sa
        return z, y

    def bark_boss(z, y):
        # Subtle vertical hardwood spine ridge + central raised Dreaming handprint boss
        r2 = (z / 0.11) ** 2 + (y / 0.16) ** 2
        spine = 0.008 * math.exp(-((z / 0.032) ** 2)) * (1.0 - (y / 0.46) ** 2)
        return spine + 0.012 * math.exp(-r2)

    add_sculpted_shield_board(
        m, bark_outline, height=0.92, width=0.34, thickness=0.018,
        camber_z=0.032, camber_y=0.016, boss_fn=bark_boss,
        uv_front=PbrAtlas512.UV_HERO, uv_back=uv_bark_back, uv_rim=uv_rim, n_ang=64, n_rad=7
    )
    add_shield_rear_grip(m, uv_rim, uv_rattan, grip_span=0.095)

    # Rattan cross-bindings near top & bottom tips
    for yb in (-0.31, 0.31):
        w_here = 0.34 * 0.5 * (0.30 + 0.70 * (1.0 - (yb / 0.46) ** 2) ** 0.55) * 0.98
        pts_b = [[-0.056 + 0.028 * (z / w_here) ** 2, yb, z] for z in np.linspace(-w_here, w_here, 11)]
        sweep_curve(m, pts_b, 0.006, 0.009, uv_rattan, n_sides=10)

    # Rotate 180 deg around X so Upright +Y becomes -Y in skel.hands.L.grip!
    m.transform(rot_x(180))
    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_painted_bark_shield',
        'label': 'Painted Men Stencilled-Hand Bark Shield',
        'hand': 'L',
        'kind': 'shield',
        'glb': 'pieces/props/msh_painted_bark_shield.glb',
        'grip': 'fist',
        'people': 'painted_men',
        'culture_label': 'Painted Men',
        'subset': 'Payntja-Mana Arms',
        'src': 'build_utari_painted_arms.py',
        'low_turn': 90,
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 4. msh_timpar_double_dagger (timpar_kuran, R, dagger)
def build_timpar_double_dagger():
    atlas = PbrAtlas512()
    # Hero canvas: cold-forged hammered copper fuller inlaid down looted Eternian steel blade!
    atlas.set_hero_base('metal.steel.hammered', tint=(0.86, 0.90, 0.95), contrast=1.20, metallic=0.88,
                        rough_bias=-0.28, rough_scale=0.65, repeat_y=2.0, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 230)
    rgh_im = Image.new('L', (256, 512), 78)
    hd = ImageDraw.Draw(hero_im)
    # Central cold-forged native copper fuller channel with engraved black/verdigris formline flutes!
    hd.polygon([(94, 16), (162, 16), (144, 488), (112, 488)], fill=(198, 108, 62, 245))
    hd.polygon([(110, 28), (146, 28), (134, 468), (122, 468)], fill=(54, 134, 118, 195))
    for yk in range(48, 440, 56):
        hd.rounded_rectangle([108, yk, 148, yk + 34], radius=9, outline=(24, 24, 28, 235), width=3)
    atlas.overlay_hero_art(hero_im, bump_strength=3.0, met_pil=met_im, rough_pil=rgh_im)

    uv_crest = atlas.set_slot(0, 'timpar/formline-crest', tint=(1.02, 0.98, 0.94), contrast=1.2)
    uv_spruce = atlas.set_slot(1, 'fibre.wicker', tint=(0.64, 0.48, 0.30), contrast=1.2)
    uv_copper = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.16, 0.72, 0.52), contrast=1.15, metallic=0.88, rough_bias=-0.25)
    uv_nephrite = atlas.set_slot(3, 'stone.ammolite.opalshell', tint=(0.32, 0.95, 0.66), contrast=1.15, rough_bias=-0.30)

    m = SculptMesh()
    # A. Main 0.36 m fluted cold-forged copper & Eternian steel double-edged fighting blade (y = +0.06 .. +0.42)
    ys_b = np.linspace(0.06, 0.42, 20)
    sp_main, ed_main, th_main = [], [], []
    for y in ys_b:
        t = (y - 0.06) / 0.36
        hw = 0.031 * (1.0 - 0.25 * t) * (math.cos(0.5 * math.pi * max(0.0, (t - 0.62) / 0.38)) ** 0.78)
        sp_main.append((-hw, y))
        ed_main.append((+hw, y))
        th_main.append(0.011 * (1.0 - 0.55 * t) + 0.0015)
    add_blade_loft(m, sp_main, ed_main, th_main, PbrAtlas512.UV_HERO, fuller=0.28, diamond_sharp=0.35)

    # B. Upper/pommel 0.15 m strike-blade extending from y = -0.06 down to y = -0.21!
    ys_p = np.linspace(-0.06, -0.21, 14)
    sp_pom, ed_pom, th_pom = [], [], []
    for y in ys_p:
        t = (-0.06 - y) / 0.15
        hw = 0.024 * (1.0 - 0.15 * t) * (math.cos(0.5 * math.pi * max(0.0, (t - 0.55) / 0.45)) ** 0.80)
        sp_pom.append((-hw, y))
        ed_pom.append((+hw, y))
        th_pom.append(0.0095 * (1.0 - 0.55 * t) + 0.0015)
    add_blade_loft(m, sp_pom, ed_pom, th_pom, PbrAtlas512.UV_HERO, fuller=0.25, diamond_sharp=0.35)

    # C. Braided Sitka spruce-root grip (y = -0.048 .. +0.048)
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.048, 0.048, 10)], 0.0165, 0.0125, uv_spruce,
                n_sides=14, flute_amp=0.06, flute_freq=6)

    # D. Carved WIDE-OPEN-EYED Kim-un-kamuy Bear / Raven crest guard (y = +0.044..+0.072) & pommel collar (y = -0.070..-0.044)
    for yc, wz, hy, uv_c in ((0.058, 0.052, 0.018, uv_crest), (-0.057, 0.040, 0.016, uv_crest)):
        pts_g = [[0.0, yc, z] for z in np.linspace(-wz, wz, 13)]
        rz_g = [hy * (0.55 + 0.45 * math.cos(0.5 * math.pi * abs(z) / wz)) for z in np.linspace(-wz, wz, 13)]
        rx_g = [0.017 * (0.60 + 0.40 * math.cos(0.5 * math.pi * abs(z) / wz)) for z in np.linspace(-wz, wz, 13)]
        sweep_curve(m, pts_g, rz_g, rx_g, uv_c, n_sides=12)
        # Wide-open inlaid emerald-nephrite & copper beast eyes on both +X and -X faces of the crest!
        for sx in (-1.0, 1.0):
            for sz in (-0.42, 0.42):
                add_sculpted_visage_disc(m, [sx * 0.015, yc, sz * wz * 0.5], hy * 0.72, wz * 0.34, 0.008,
                                         uv_copper, closed_eyes=False, face_dir=sx, grid_n=10)
                sweep_curve(m, [[sx * 0.016, yc, sz * wz * 0.62], [sx * 0.021, yc, sz * wz * 0.62]],
                            [0.0055, 0.0035], [0.0055, 0.0035], uv_nephrite, n_sides=10)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_timpar_double_dagger',
        'label': 'Timpar-Kuran Double-Bladed Crest Dagger',
        'hand': 'R',
        'kind': 'dagger',
        'glb': 'pieces/props/msh_timpar_double_dagger.glb',
        'grip': 'fist',
        'people': 'timpar_kuran',
        'culture_label': 'Timpar-Kuran',
        'subset': 'Timpar-Kuran Arms',
        'src': 'build_utari_painted_arms.py',
        'blade': [0.06, 0.42],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 5. msh_timpar_totem_warclub (timpar_kuran, R, mace)
def build_timpar_totem_warclub():
    atlas = PbrAtlas512()
    atlas.set_hero_base('wood.totem.adzed', tint=(0.74, 0.44, 0.28), contrast=1.18, repeat_y=2.2, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    paint_formline_stormbird(hero_im, wide_open_eyes=True)
    atlas.overlay_hero_art(hero_im, met_val=0.04, rough_val=0.56, bump_strength=3.6)

    uv_formline = atlas.set_slot(0, 'timpar/formline-crest.b', tint=(1.0, 0.98, 0.94), contrast=1.2)
    uv_nephrite = atlas.set_slot(1, 'stone.ammolite.opalshell', tint=(0.24, 0.96, 0.58), contrast=1.2, rough_bias=-0.35)
    uv_copper = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.18, 0.72, 0.50), contrast=1.15, metallic=0.88, rough_bias=-0.26)
    uv_wrap = atlas.set_slot(3, 'fibre.rope', tint=(0.68, 0.52, 0.34), contrast=1.15)
    uv_cedar = atlas.set_slot(4, 'wood.totem.adzed.b', tint=(0.66, 0.38, 0.24), contrast=1.15)

    m = SculptMesh()
    # Gunstock & avian-beak slave-killer war-club (0.86 m: y = -0.16 Bear/Raven pommel to y = +0.70 Storm-Bird crest head)
    ys = np.linspace(-0.13, 0.70, 30)
    sp_yz, ed_yz, th = [], [], []
    for y in ys:
        if y < 0.32:
            t = (y + 0.13) / 0.45
            zc = -0.012 * math.sin(math.pi * t)
            w = 0.018 + 0.012 * (t ** 1.6)
            sp_yz.append((zc - w, y))
            ed_yz.append((zc + w, y))
            th.append(0.030 + 0.008 * t)
        else:
            u = (y - 0.32) / 0.38  # Gunstock knee & avian crest head
            # Gunstock kicks forward (+Z) at knee u=0.52, tapering to carved Raven/Storm-Bird crown at u=1.0
            z_knee = 0.056 * math.sin(math.pi * (u ** 0.78))
            w = 0.030 + 0.036 * math.sin(math.pi * (u ** 0.70))
            if u > 0.92:
                k = (1.0 - u) / 0.08
                w *= (0.25 + 0.75 * k)
            sp_yz.append((z_knee - w * 0.78, y))
            ed_yz.append((z_knee + w * 1.15, y))
            th.append(0.040 * (1.0 - 0.30 * u))
    add_blade_loft(m, sp_yz, ed_yz, th, PbrAtlas512.UV_HERO, fuller=0.10, diamond_sharp=0.32)

    # Hammered copper socket collar at gunstock knee (y = 0.51..0.60) + sawn emerald-nephrite strike-pick projecting to +Z = +0.175!
    sweep_curve(m, [[0.0, 0.555, 0.045], [0.0, 0.555, 0.098]], [0.034, 0.026], [0.026, 0.020], uv_copper, n_sides=12)
    pick_pts = [[0.0, 0.558, 0.088], [0.0, 0.554, 0.132], [0.0, 0.544, 0.168], [0.0, 0.538, 0.184]]
    sweep_curve(m, pick_pts, [0.024, 0.019, 0.010, 0.0018], [0.015, 0.012, 0.006, 0.0015], uv_nephrite, n_sides=8)

    # Wide-open copper & nephrite avian eyes on both cheeks of the war-club head (y = 0.58, z = 0.045)
    for sx in (-1.0, 1.0):
        sweep_curve(m, [[sx * 0.016, 0.585, 0.042], [sx * 0.023, 0.585, 0.042]], [0.016, 0.012], [0.022, 0.017], uv_copper, n_sides=12)
        sweep_curve(m, [[sx * 0.021, 0.585, 0.042], [sx * 0.025, 0.585, 0.042]], [0.009, 0.006], [0.011, 0.007], uv_nephrite, n_sides=10)

    # Grip wrap & carved Bear-paw pommel lug (-0.16 .. -0.11)
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.065, 0.085, 10)], 0.020, 0.0175, uv_wrap, n_sides=14, flute_amp=0.05, flute_freq=7)
    sweep_curve(m, [[0.0, -0.16, 0.008], [0.0, -0.135, 0.004], [0.0, -0.11, 0.0]], [0.018, 0.030, 0.021], [0.016, 0.024, 0.018], uv_formline, n_sides=12)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_timpar_totem_warclub',
        'label': 'Timpar-Kuran Formline Nephrite War-Club',
        'hand': 'R',
        'kind': 'mace',
        'glb': 'pieces/props/msh_timpar_totem_warclub.glb',
        'grip': 'fist',
        'people': 'timpar_kuran',
        'culture_label': 'Timpar-Kuran',
        'subset': 'Timpar-Kuran Arms',
        'src': 'build_utari_painted_arms.py',
        'support': [0.0, -0.1, 0.0, 0.0, 0.38, 0.0],
        'blade': [0.44, 0.70],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 6. msh_timpar_baleen_bow (timpar_kuran, L, bow)
def build_timpar_baleen_bow():
    atlas = PbrAtlas512()
    # Hero canvas: yew belly & glossy black cross-pass baleen backing painted with white/cinnabar Ainu moreu spirals!
    atlas.set_hero_base('wood.totem.adzed', tint=(0.78, 0.48, 0.28), contrast=1.15, rough_bias=-0.08, repeat_y=3.0, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    # Glossy black whale-baleen backing stripe along half of limb wrap + white/red moreu spirals
    hd.rectangle([0, 0, 118, 512], fill=(22, 24, 28, 238))
    for yk in range(20, 492, 26):
        hd.line([(8, yk), (110, yk + 12)], fill=(52, 58, 66, 210), width=2)
    for cy_s in range(48, 480, 74):
        pts = [(182 + (3.0 + 2.2 * t) * math.cos(t), cy_s + (3.0 + 2.2 * t) * math.sin(t)) for t in np.linspace(0, 3.0 * math.pi, 40)]
        hd.line(pts, fill=(238, 230, 210, 242), width=4)
        hd.ellipse([166, cy_s - 8, 182, cy_s + 8], fill=(192, 48, 34, 235))
    atlas.overlay_hero_art(hero_im, met_val=0.05, rough_val=0.42, bump_strength=2.6)

    uv_grip = atlas.set_slot(0, 'leather.buckskin', tint=(0.68, 0.46, 0.30), contrast=1.15)
    uv_baleen = atlas.set_slot(1, 'armor.lamellar.horn', tint=(0.24, 0.25, 0.28), contrast=1.2, rough_bias=-0.25)
    uv_sinew = atlas.set_slot(2, 'fibre.rope', tint=(0.82, 0.68, 0.48), contrast=1.15)
    uv_copper = atlas.set_slot(3, 'armor.lamellar.bronze', tint=(1.15, 0.70, 0.48), metallic=0.86, rough_bias=-0.22)

    m = SculptMesh()
    # Held in LeftHand: grip at [0,0,0], limbs spanning y in [-0.725, +0.725] (1.45 m), string nocks at [0, +-0.652, -0.09]!
    # Recurve profile: swells forward (+Z) out of riser, sweeps back (-Z) through mid-limb, then recurve tips flick back to z = -0.09 at y = 0.652!
    def limb_z(ya):
        u = ya / 0.725
        # Smooth cubic-reflex-deflex-recurve passing through z(0)=0, z(0.22)=+0.026, z(0.54)=-0.112, z(0.652)=-0.090, z(0.725)=-0.058
        return (0.28 * u * (1.0 - u) ** 2) - 0.225 * (u ** 2) + 0.142 * (u ** 4) - 0.008 * (u ** 6)

    # Shift slightly so z(0)=0 and scale Z so z(0.652) == -0.090 exactly!
    z_at_nock = limb_z(0.652)
    z_scale = -0.090 / z_at_nock

    for sgn in (1.0, -1.0):
        ys = np.linspace(0.0, 0.725, 28) * sgn
        pts = []
        rz = []
        rx = []
        for y in ys:
            ya = abs(y)
            u = ya / 0.725
            pts.append([0.0, y, limb_z(ya) * z_scale])
            # Wide flat PNW paddle-recurve limbs (wider in X, thinner in Z, narrowing to stiff horn/baleen recurve siyahs)
            rz.append(0.013 * (1.0 - 0.45 * u) + 0.003)
            rx.append(0.022 * (1.0 + 0.22 * math.sin(math.pi * min(1.0, u / 0.78))) * (1.0 - 0.58 * (u ** 2.2)) + 0.004)
        sweep_curve(m, pts, rz, rx, PbrAtlas512.UV_HERO, n_sides=16, cap0=False, cap1=True)

        # Carved baleen/horn string-bridge pads & sinew cross-pass lashings + copper riser bands
        for ya_b in (0.14, 0.30, 0.46, 0.61):
            zb = limb_z(ya_b) * z_scale
            u = ya_b / 0.725
            rxb = 0.024 * (1.0 + 0.22 * math.sin(math.pi * min(1.0, u / 0.78))) * (1.0 - 0.58 * (u ** 2.2)) + 0.005
            rzb = 0.014 * (1.0 - 0.45 * u) + 0.004
            sweep_curve(m, [[0.0, sgn * (ya_b - 0.016), zb], [0.0, sgn * (ya_b + 0.016), zb]],
                        rzb, rxb, uv_sinew if ya_b > 0.2 else uv_copper, n_sides=14)
        # Nock horn collar at y = +-0.652, z = -0.090
        sweep_curve(m, [[0.0, sgn * 0.640, limb_z(0.640) * z_scale], [0.0, sgn * 0.666, limb_z(0.666) * z_scale]],
                    0.011, 0.013, uv_baleen, n_sides=12)

    # Ergonomic buckskin & shredded cedar-bark grip at [0, -0.085..+0.085, 0]
    sweep_curve(m, [[0.0, y, limb_z(abs(y)) * z_scale] for y in np.linspace(-0.085, 0.085, 11)],
                0.019, 0.023, uv_grip, n_sides=16, flute_amp=0.04, flute_freq=6)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_timpar_baleen_bow',
        'label': 'Timpar-Kuran Baleen-Backed Recurve Bow',
        'hand': 'L',
        'kind': 'bow',
        'glb': 'pieces/props/msh_timpar_baleen_bow.glb',
        'grip': 'fist',
        'people': 'timpar_kuran',
        'culture_label': 'Timpar-Kuran',
        'subset': 'Timpar-Kuran Arms',
        'src': 'build_utari_painted_arms.py',
        'arrow_arm': 1.65,
        'string': [0.0, 0.652, -0.09, 0.0, -0.652, -0.09],
        'arrow': 'arrow',
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 7. msh_timpar_formline_shield (timpar_kuran, L, shield)
def build_timpar_formline_shield():
    atlas = PbrAtlas512()
    atlas.set_hero_base('timpar/formline-crest', tint=(0.96, 0.92, 0.88), contrast=1.12, rough_bias=0.04, repeat_y=1.6, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    paint_formline_stormbird(hero_im, wide_open_eyes=True)
    atlas.overlay_hero_art(hero_im, met_val=0.06, rough_val=0.58, bump_strength=3.6)

    uv_cypress = atlas.set_slot(0, 'wood.totem.adzed', tint=(0.72, 0.38, 0.24), contrast=1.2)
    uv_copper = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.18, 0.70, 0.48), metallic=0.88, rough_bias=-0.26)
    uv_spruce = atlas.set_slot(2, 'fibre.wicker', tint=(0.68, 0.52, 0.34), contrast=1.15)
    uv_nephrite = atlas.set_slot(3, 'stone.ammolite.opalshell', tint=(0.28, 0.96, 0.64), contrast=1.2, rough_bias=-0.32)

    m = SculptMesh()

    # Adzed red-cypress plank war-shield (0.88 m x 0.52 m), PNW Tlingit copper-shield (tinnah) / crest-plank silhouette!
    def tinnah_outline(ang, hw, hh):
        ca, sa = math.cos(ang), math.sin(ang)
        # Superellipse plank with subtle tinnah waisting below mid-height and broader upper Storm-Bird shoulder!
        px = np.sign(ca) * (abs(ca) ** 0.62)
        py = np.sign(sa) * (abs(sa) ** 0.68)
        waist = 1.0 + 0.08 * py - 0.10 * math.exp(-(((py + 0.18) / 0.28) ** 2))
        return hw * px * waist, hh * py

    def stormbird_boss(z, y):
        # Tinnah vertical & horizontal T-ridge + raised Storm-Bird brow & hooked beak relief!
        t_ridge = 0.008 * math.exp(-(((y + 0.04) / 0.026) ** 2)) + (0.008 * math.exp(-((z / 0.024) ** 2)) if y < 0.0 else 0.0)
        beak = 0.028 * math.exp(-((z / 0.045) ** 2)) * math.exp(-(((y - 0.08) / 0.11) ** 2))
        eyes = 0.016 * (
            math.exp(-(((z - 0.115) / 0.055) ** 2 + ((y - 0.19) / 0.045) ** 2)) +
            math.exp(-(((z + 0.115) / 0.055) ** 2 + ((y - 0.19) / 0.045) ** 2))
        )
        return t_ridge + beak + eyes

    bnd, eval_s = add_sculpted_shield_board(
        m, tinnah_outline, height=0.88, width=0.52, thickness=0.020,
        camber_z=0.038, camber_y=0.012, boss_fn=stormbird_boss,
        uv_front=PbrAtlas512.UV_HERO, uv_back=uv_cypress, uv_rim=uv_cypress, n_ang=64, n_rad=7
    )
    add_shield_rear_grip(m, uv_cypress, uv_spruce, grip_span=0.11)

    # Riveted hammered copper rim-clamps at 6 cardinal plank-join stations!
    for k_idx in (0, 8, 24, 32, 40, 56):
        zc, yc = bnd[k_idx]
        xf = eval_s(zc * 0.94, yc * 0.94, True)
        xb = eval_s(zc * 0.94, yc * 0.94, False)
        xm = 0.5 * (xf + xb)
        ang_n = math.atan2(yc, zc)
        dz, dy = math.cos(ang_n), math.sin(ang_n)
        tz, ty = -dy, dz
        pts_cl = [
            [xm, yc * 0.95 - 0.036 * ty, zc * 0.95 - 0.036 * tz],
            [xm, yc * 0.97, zc * 0.97],
            [xm, yc * 0.95 + 0.036 * ty, zc * 0.95 + 0.036 * tz],
        ]
        sweep_curve(m, pts_cl, 0.014, 0.019, uv_copper, n_sides=10)

    # Sculpted 3D wide-open inlaid emerald-nephrite & copper Storm-Bird eyes on front face (-X)
    for sz in (-0.115, 0.115):
        xf = eval_s(sz, 0.19, True)
        sweep_curve(m, [[xf + 0.004, 0.19, sz], [xf - 0.008, 0.19, sz]], [0.022, 0.017], [0.030, 0.023], uv_copper, n_sides=14)
        sweep_curve(m, [[xf - 0.005, 0.19, sz], [xf - 0.012, 0.19, sz]], [0.012, 0.008], [0.015, 0.010], uv_nephrite, n_sides=12)

    m.transform(rot_x(180))
    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_timpar_formline_shield',
        'label': 'Timpar-Kuran Storm-Bird Formline Shield',
        'hand': 'L',
        'kind': 'shield',
        'glb': 'pieces/props/msh_timpar_formline_shield.glb',
        'grip': 'fist',
        'people': 'timpar_kuran',
        'culture_label': 'Timpar-Kuran',
        'subset': 'Timpar-Kuran Arms',
        'src': 'build_utari_painted_arms.py',
        'low_turn': 90,
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 8. msh_hueru_toggle_harpoon (hueru_kuran, R, spear, WITH Tassel_0 + Tassel_0_tip!)
def build_hueru_toggle_harpoon():
    atlas = PbrAtlas512()
    # Hero canvas: translucent veined emerald-nephrite harpoon blade & carved whalebone toggle spur!
    atlas.set_hero_base('stone.ammolite.opalshell', tint=(0.24, 0.96, 0.62), contrast=1.18, rough_bias=-0.35, repeat_y=2.0, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    # Pale nephrite mineral veins + carved whalebone socket base at bottom of hero map
    for yk in range(30, 340, 38):
        hd.line([(36, yk), (128, yk - 22), (220, yk + 14)], fill=(168, 242, 206, 115), width=3)
    hd.rectangle([0, 355, 256, 512], fill=(232, 224, 204, 248))
    for yk in range(372, 496, 28):
        hd.line([(16, yk), (240, yk)], fill=(34, 52, 74, 215), width=3)
    atlas.overlay_hero_art(hero_im, met_val=0.05, rough_val=0.26, bump_strength=2.4)

    uv_driftwood = atlas.set_slot(0, 'wood.totem.adzed.b', tint=(0.66, 0.60, 0.52), contrast=1.15)
    uv_whalebone = atlas.set_slot(1, 'plaster.ganch.carved', tint=(0.95, 0.91, 0.82), contrast=0.90, rough_bias=-0.12)
    uv_sealskin = atlas.set_slot(2, 'hueru-kuran/kamleika-baleen-seam', tint=(1.02, 0.92, 0.78), contrast=1.15, rough_bias=-0.10)
    uv_rope = atlas.set_slot(3, 'fibre.rope', tint=(0.42, 0.34, 0.28), contrast=1.2)
    uv_baleen = atlas.set_slot(4, 'armor.lamellar.horn', tint=(0.20, 0.22, 0.26), contrast=1.2, rough_bias=-0.28)
    uv_moreu = atlas.set_slot(5, 'hueru-kuran/moreu-orca-border', tint=(1.0, 1.0, 1.0), contrast=1.15)

    m = SculptMesh()
    # Pelagic 1.95 m toggle harpoon: y = -0.682 (whalebone ice/deck butt ferrule) to y = +1.268 (nephrite point)!
    # 1. Bleached whalebone butt counterweight (-0.682 .. -0.56)
    sweep_curve(m, [[0.0, y, 0.0] for y in (-0.682, -0.64, -0.56)], [0.005, 0.020, 0.017], [0.005, 0.020, 0.017], uv_whalebone, n_sides=14)
    # 2. Driftwood main shaft (-0.56 .. +0.76) + indigo moreu grip band around y = 0
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.56, 0.76, 16)], 0.0165, 0.0165, uv_driftwood, n_sides=14)
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.09, 0.12, 6)], 0.0178, 0.0178, uv_moreu, n_sides=14)
    # 3. Braided sealskin harpoon line-coil wrapped around shaft at y = +0.52 .. +0.71!
    for yc in np.linspace(0.53, 0.70, 9):
        sweep_curve(m, [[0.0, yc - 0.009, 0.0], [0.0, yc + 0.009, 0.0]], 0.0235, 0.0235, uv_rope, n_sides=16)
    # 4. Heavy whalebone socket collar (y = +0.74 .. +0.84) & bleached whalebone foreshaft (+0.84 .. +1.05)
    sweep_curve(m, [[0.0, y, 0.0] for y in (0.74, 0.79, 0.84)], [0.019, 0.026, 0.018], [0.019, 0.026, 0.018], uv_whalebone, n_sides=14)
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(0.84, 1.05, 8)], [0.014, 0.013, 0.012, 0.012, 0.011, 0.011, 0.010, 0.009],
                0.012, uv_whalebone, n_sides=12)
    # 5. Articulated-style toggle head: rear bone toggling spur curving to -Z/+Z + sawn translucent emerald-nephrite triangular blade (+1.03..+1.268)!
    sweep_curve(m, [[0.0, 1.09, 0.002], [0.0, 1.04, -0.026], [0.0, 0.995, -0.048]], [0.013, 0.009, 0.0025], [0.011, 0.008, 0.0025], uv_whalebone, n_sides=10)
    sweep_curve(m, [[0.0, 1.09, 0.002], [0.0, 1.05, 0.024], [0.0, 1.015, 0.040]], [0.012, 0.008, 0.0025], [0.010, 0.007, 0.0025], uv_whalebone, n_sides=10)
    sp_h = [(-0.016, 1.04), (-0.036, 1.08), (-0.026, 1.16), (-0.012, 1.22), (0.0, 1.268)]
    ed_h = [(0.016, 1.04), (0.040, 1.08), (0.028, 1.16), (0.013, 1.22), (0.0, 1.268)]
    add_blade_loft(m, sp_h, ed_h, [0.014, 0.012, 0.009, 0.005, 0.0012], PbrAtlas512.UV_HERO, fuller=0.12, diamond_sharp=0.35)
    # Baleen rivet pin through toggle socket
    sweep_curve(m, [[-0.011, 1.07, 0.0], [0.011, 1.07, 0.0]], 0.0045, 0.0045, uv_baleen, n_sides=8)

    # Child Tassel_0 (mesh 1, braided baleen & sealskin harpoon line segment along +Z: 0 .. l1=0.135)
    l1, l2 = 0.135, 0.210
    m_t1 = SculptMesh()
    zs_1 = np.linspace(-0.004, l1 + 0.004, 10)
    pts_t1 = [[0.002 * math.sin(5 * math.pi * z / l1), 0.0, z] for z in zs_1]
    sweep_curve(m_t1, pts_t1, 0.0075, 0.0075, uv_rope, n_sides=10)
    # Whalebone toggle bead at distal end of segment 1
    sweep_curve(m_t1, [[0.0, 0.0, l1 - 0.018], [0.0, 0.0, l1 + 0.006]], [0.012, 0.010], [0.012, 0.010], uv_whalebone, n_sides=10)

    # Child Tassel_0_tip (mesh 2, oiled amber seal-bladder float toggle + black whale-baleen fringe along +Z: 0 .. l2=0.210)
    m_t2 = SculptMesh()
    zs_bl = np.linspace(-0.003, 0.135, 14)
    r_bl = [0.008 + 0.030 * math.sin(math.pi * max(0.0, min(1.0, (z + 0.003) / 0.138))) ** 0.82 for z in zs_bl]
    sweep_curve(m_t2, [[0.0, 0.0, z] for z in zs_bl], r_bl, [r * 0.86 for r in r_bl], uv_sealskin, n_sides=14)
    # Bone stopper plug + splayed black baleen fringe strips (z = 0.130 .. 0.210)
    sweep_curve(m_t2, [[0.0, 0.0, 0.128], [0.0, 0.0, 0.146]], [0.013, 0.010], [0.013, 0.010], uv_whalebone, n_sides=10)
    for k in range(6):
        ang = 2.0 * math.pi * k / 6.0
        dx, dy = math.cos(ang), math.sin(ang)
        sweep_curve(m_t2, [[0.005 * dx, 0.005 * dy, 0.142], [0.018 * dx, 0.018 * dy, 0.180], [0.025 * dx, 0.025 * dy, l2]],
                    [0.0045, 0.0065, 0.0018], [0.0022, 0.0030, 0.0012], uv_baleen, n_sides=8)

    P, N, UV, T = m.finalize()
    tassel_spec = {
        'translation': [0.008, 0.70, 0.024],
        'l1': l1,
        'l2': l2,
        'seg1': m_t1.finalize(),
        'seg2': m_t2.finalize(),
    }
    entry = {
        'id': 'msh_hueru_toggle_harpoon',
        'label': 'Hueru-Kuran Nephrite Toggle Harpoon',
        'hand': 'R',
        'kind': 'spear',
        'glb': 'pieces/props/msh_hueru_toggle_harpoon.glb',
        'grip': 'fist',
        'people': 'hueru_kuran',
        'culture_label': 'Hueru-Kuran',
        'subset': 'Hueru-Kuran Arms',
        'src': 'build_utari_painted_arms.py',
        'support': [0.0, 0.25, 0.0, 0.0, 0.74, 0.0],
        'blade': [0.86, 1.268],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, tassel_spec


# 9. msh_hueru_whalebone_club (hueru_kuran, R, mace)
def build_hueru_whalebone_club():
    atlas = PbrAtlas512()
    atlas.set_hero_base('plaster.ganch.carved', tint=(0.95, 0.92, 0.84), contrast=0.95, rough_bias=-0.10, repeat_y=2.0, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    paint_moreu_spirals_and_whale(hero_im)
    atlas.overlay_hero_art(hero_im, met_val=0.04, rough_val=0.48, bump_strength=3.5)

    uv_bone = atlas.set_slot(0, 'plaster.ganch.carved', tint=(0.94, 0.90, 0.80), contrast=0.90, rough_bias=-0.12)
    uv_moreu = atlas.set_slot(1, 'hueru-kuran/moreu-orca-border', tint=(1.0, 1.0, 1.0), contrast=1.18)
    uv_nephrite = atlas.set_slot(2, 'stone.ammolite.opalshell', tint=(0.24, 0.96, 0.62), contrast=1.2, rough_bias=-0.35)
    uv_abalone = atlas.set_slot(3, 'stone.ammolite.opalshell', tint=(0.55, 0.88, 0.98), contrast=1.25, metallic=0.35, rough_bias=-0.38)
    uv_baleen = atlas.set_slot(4, 'armor.lamellar.horn', tint=(0.22, 0.24, 0.28), contrast=1.2, rough_bias=-0.22)

    m = SculptMesh()
    # Sculpted bleached Leviathan jawbone patu / wahaika cleaver war-club (0.78 m: y = -0.15 whale-fluke pommel to y = +0.63 cleaver crown)
    ys = np.linspace(-0.08, 0.63, 32)
    sp_yz, ed_yz, th = [], [], []
    for y in ys:
        if y < 0.14:
            t = (y + 0.08) / 0.22
            w = 0.017 + 0.008 * (t ** 2)
            sp_yz.append((-w, y))
            ed_yz.append((+w, y))
            th.append(0.026)
        else:
            u = (y - 0.14) / 0.49  # Broad sculpted patu/wahaika whalebone cleaver blade!
            # Back spine has a carved breaching-wave notch at u=0.36; front cutting edge sweeps generously toward +Z!
            notch = -0.018 * math.exp(-(((u - 0.34) / 0.10) ** 2))
            z_back = -0.024 - 0.036 * math.sin(math.pi * (u ** 0.78)) - notch
            z_front = 0.024 + 0.082 * (math.sin(math.pi * (u ** 0.72)) ** 0.95)
            if u > 0.94:
                k = (1.0 - u) / 0.06
                z_back *= (0.18 + 0.82 * k)
                z_front *= (0.18 + 0.82 * k)
            sp_yz.append((z_back, y))
            ed_yz.append((z_front, y))
            th.append(0.025 * (1.0 - 0.38 * u) + 0.004)
    add_blade_loft(m, sp_yz, ed_yz, th, PbrAtlas512.UV_HERO, fuller=0.14, diamond_sharp=0.28)

    # Wide-open emerald-nephrite & abalone horizon eyes inlaid into both faces of the Leviathan jawbone cleaver!
    for sx in (-1.0, 1.0):
        for yc, zc, r_e in ((0.44, 0.022, 0.020), (0.30, 0.016, 0.014)):
            sweep_curve(m, [[sx * 0.009, yc, zc], [sx * 0.015, yc, zc]], [r_e, r_e * 0.78], [r_e * 1.25, r_e], uv_abalone, n_sides=14)
            sweep_curve(m, [[sx * 0.013, yc, zc], [sx * 0.0175, yc, zc]], [r_e * 0.58, r_e * 0.42], [r_e * 0.68, r_e * 0.48], uv_nephrite, n_sides=12)

    # Baleen & moreu-cloth grip binding (y = -0.07 .. +0.09)
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.07, 0.09, 10)], 0.019, 0.016, uv_baleen, n_sides=14, flute_amp=0.05, flute_freq=7)

    # Carved breaching whale-fluke pommel (y = -0.08 .. -0.15, flukes sweeping out to z = +-0.062!)
    for sgn in (-1.0, 1.0):
        fluke_pts = [
            [0.0, -0.080, 0.0],
            [0.0, -0.112, sgn * 0.018],
            [0.0, -0.138, sgn * 0.044],
            [0.0, -0.150, sgn * 0.062],
        ]
        sweep_curve(m, fluke_pts, [0.018, 0.016, 0.012, 0.003], [0.015, 0.011, 0.007, 0.002], uv_bone, n_sides=10)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_hueru_whalebone_club',
        'label': 'Hueru-Kuran Leviathan Jawbone Patu Club',
        'hand': 'R',
        'kind': 'mace',
        'glb': 'pieces/props/msh_hueru_whalebone_club.glb',
        'grip': 'fist',
        'people': 'hueru_kuran',
        'culture_label': 'Hueru-Kuran',
        'subset': 'Hueru-Kuran Arms',
        'src': 'build_utari_painted_arms.py',
        'support': [0.0, -0.1, 0.0, 0.0, 0.28, 0.0],
        'blade': [0.24, 0.63],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 10. msh_hueru_nephrite_shield (hueru_kuran, L, shield)
def build_hueru_nephrite_shield():
    atlas = PbrAtlas512()
    atlas.set_hero_base('hueru-kuran/baleen-nephrite-lamellar', tint=(0.96, 1.0, 0.96), contrast=1.16, rough_bias=-0.06, repeat_y=2.2, repeat_x=1.4)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    paint_moreu_spirals_and_whale(hero_im)
    atlas.overlay_hero_art(hero_im, met_val=0.06, rough_val=0.44, bump_strength=3.4)

    uv_sealskin = atlas.set_slot(0, 'hueru-kuran/kamleika-baleen-seam', tint=(0.94, 0.84, 0.68), contrast=1.15)
    uv_driftwood = atlas.set_slot(1, 'wood.totem.adzed.b', tint=(0.58, 0.52, 0.46), contrast=1.15)
    uv_nephrite = atlas.set_slot(2, 'stone.ammolite.opalshell', tint=(0.22, 0.96, 0.60), contrast=1.22, rough_bias=-0.36)
    uv_bronze = atlas.set_slot(3, 'armor.lamellar.bronze', tint=(0.96, 0.82, 0.56), metallic=0.84, rough_bias=-0.22)
    uv_whalebone = atlas.set_slot(4, 'plaster.ganch.carved', tint=(0.95, 0.91, 0.82), contrast=0.90)

    m = SculptMesh()

    # Streamlined Prou-Torre oval buckler (0.82 m x 0.50 m)
    def oval_prow_outline(ang, hw, hh):
        ca, sa = math.cos(ang), math.sin(ang)
        # Streamlined maritime prow-oval with crisp subtle keel tips at top & bottom
        prow = 1.0 - 0.08 * (sa ** 4)
        return hw * ca * prow, hh * sa

    def nephrite_boss_fn(z, y):
        r2 = (z / 0.105) ** 2 + (y / 0.115) ** 2
        keel = 0.009 * math.exp(-((z / 0.026) ** 2)) * (1.0 - 0.65 * (y / 0.41) ** 2)
        return keel + 0.024 * math.exp(-r2)

    bnd, eval_s = add_sculpted_shield_board(
        m, oval_prow_outline, height=0.82, width=0.50, thickness=0.019,
        camber_z=0.042, camber_y=0.018, boss_fn=nephrite_boss_fn,
        uv_front=PbrAtlas512.UV_HERO, uv_back=uv_driftwood, uv_rim=uv_sealskin, n_ang=64, n_rad=7
    )
    add_shield_rear_grip(m, uv_whalebone, uv_sealskin, grip_span=0.10)

    # Sawn emerald-nephrite central medallion boss + sculpted 3D breaching whale-fluke crest on front (-X)!
    xf0 = eval_s(0.0, 0.0, True)
    sweep_curve(m, [[xf0 + 0.006, 0.0, 0.0], [xf0 - 0.012, 0.0, 0.0]], [0.095, 0.078], [0.086, 0.070], uv_bronze, n_sides=24)
    sweep_curve(m, [[xf0 - 0.008, 0.0, 0.0], [xf0 - 0.022, 0.0, 0.0]], [0.072, 0.052], [0.066, 0.048], uv_nephrite, n_sides=24)
    for sgn in (-1.0, 1.0):
        fluke_3d = [
            [xf0 - 0.022, -0.042, 0.0],
            [xf0 - 0.025, -0.008, sgn * 0.028],
            [xf0 - 0.022, 0.022, sgn * 0.062],
            [xf0 - 0.017, 0.036, sgn * 0.082],
        ]
        sweep_curve(m, fluke_3d, [0.014, 0.018, 0.014, 0.004], [0.008, 0.010, 0.008, 0.003], uv_nephrite, n_sides=10)

    # 8 whalebone & bronze rim studs around perimeter
    for k_idx in range(0, 64, 8):
        zc, yc = bnd[k_idx] * 0.88
        xf = eval_s(zc, yc, True)
        sweep_curve(m, [[xf + 0.003, yc, zc], [xf - 0.008, yc, zc]], [0.012, 0.007], [0.012, 0.007], uv_whalebone, n_sides=10)

    m.transform(rot_x(180))
    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_hueru_nephrite_shield',
        'label': 'Hueru-Kuran Baleen-Nephrite Buckler',
        'hand': 'L',
        'kind': 'shield',
        'glb': 'pieces/props/msh_hueru_nephrite_shield.glb',
        'grip': 'fist',
        'people': 'hueru_kuran',
        'culture_label': 'Hueru-Kuran',
        'subset': 'Hueru-Kuran Arms',
        'src': 'build_utari_painted_arms.py',
        'low_turn': 90,
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 11. msh_hayrant_insulator_staff (hayrant, R, spear)
def build_hayrant_insulator_staff():
    atlas = PbrAtlas512()
    # Hero canvas: glazed white & celadon Mirabilis HV porcelain with subtle vitrified ribs & kilned celadon pooling!
    atlas.set_hero_base('ceramic.mask.porcelain', tint=(0.96, 0.99, 0.95), contrast=0.85, rough_bias=-0.42, rough_scale=0.45, repeat_y=2.0, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    # Celadon glaze bands pooling in the insulator petticoat grooves + gold kiln-stamp rings
    for yk in (88, 172, 256, 340, 424):
        hd.rectangle([0, yk - 18, 256, yk + 18], fill=(162, 204, 184, 185))
        hd.line([(0, yk), (256, yk)], fill=(198, 162, 74, 195), width=3)
    atlas.overlay_hero_art(hero_im, met_val=0.04, rough_val=0.16, bump_strength=2.2)

    uv_larch = atlas.set_slot(0, 'wood.totem.adzed', tint=(0.64, 0.42, 0.24), contrast=1.18)
    uv_bronze = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.02, 0.80, 0.48), metallic=0.88, rough_bias=-0.26)
    uv_copper = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.18, 0.68, 0.44), metallic=0.92, rough_bias=-0.30)
    uv_cyber = atlas.set_slot(3, 'hayrant/cyber-formline', tint=(1.0, 1.0, 1.0), contrast=1.2, metallic=0.35)
    uv_applique = atlas.set_slot(4, 'hayrant/ainu-silver-applique', tint=(1.0, 1.0, 1.0), contrast=1.2)
    uv_celadon = atlas.set_slot(5, 'roof.tile.zsolnay.teal', tint=(0.88, 1.04, 0.94), contrast=0.95, rough_bias=-0.35)

    m = SculptMesh()
    # 1.90 m Sutar-Pira warden shock-pike / staff: y = -0.665 (moreu bronze butt ferrule) to y = +1.235 (bronze arc-fork tips)!
    # 1. Engraved bronze butt ferrule (-0.665 .. -0.52)
    sweep_curve(m, [[0.0, y, 0.0] for y in (-0.665, -0.62, -0.58, -0.52)], [0.004, 0.020, 0.022, 0.018], [0.004, 0.020, 0.022, 0.018], uv_bronze, n_sides=14)
    # 2. Octagonally adzed fur-larch shaft (-0.52 .. +0.72) + Ainu silver-applique grip wrap & cyber-formline bronze bands
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.52, 0.72, 16)], 0.0165, 0.0165, uv_larch, n_sides=8)
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.08, 0.14, 7)], 0.0180, 0.0180, uv_applique, n_sides=14)
    for yb in (-0.28, 0.34, 0.56, 0.71):
        sweep_curve(m, [[0.0, yb - 0.022, 0.0], [0.0, yb + 0.022, 0.0]], 0.0205, 0.0205, uv_bronze if yb != 0.56 else uv_cyber, n_sides=14)

    # 3. THREE stacked ribbed white & celadon Mirabilis HV porcelain pin-insulator bells (y = +0.73 .. +0.99)!
    # Each bell has a narrow neck, flared petticoat shed skirt, undercut drip-lip, and celadon glaze ring!
    for idx_b, y_base in enumerate((0.735, 0.820, 0.905)):
        prof_y = [y_base, y_base + 0.012, y_base + 0.030, y_base + 0.052, y_base + 0.068, y_base + 0.078]
        scale_b = 1.0 - 0.07 * idx_b
        prof_r = [r * scale_b for r in (0.044, 0.048, 0.042, 0.030, 0.023, 0.019)]
        uv_ins = PbrAtlas512.UV_HERO if idx_b % 2 == 0 else uv_celadon
        sweep_curve(m, [[0.0, y, 0.0] for y in prof_y], prof_r, prof_r, uv_ins, n_sides=20, flute_amp=0.025, flute_freq=10)
        # Bronze pin collar between sheds
        sweep_curve(m, [[0.0, y_base - 0.008, 0.0], [0.0, y_base + 0.005, 0.0]], 0.022, 0.022, uv_bronze, n_sides=14)

    # 4. Heavy bronze bus-bar capacitor yoke & copper induction coil (y = +0.985 .. +1.045)
    sweep_curve(m, [[0.0, 0.985, 0.0], [0.0, 1.035, 0.0]], [0.023, 0.026], [0.022, 0.022], uv_copper, n_sides=14, flute_amp=0.06, flute_freq=8)
    sweep_curve(m, [[0.0, 1.038, z] for z in np.linspace(-0.068, 0.068, 9)], 0.015, 0.015, uv_bronze, n_sides=12)

    # 5. Twin bronze lightning-arrestor arc-fork prongs (y = +1.035 .. +1.235) + inward spark-gap horns!
    for sgn in (-1.0, 1.0):
        prong_pts = [
            [0.0, 1.038, sgn * 0.052],
            [0.0, 1.085, sgn * 0.066],
            [0.0, 1.150, sgn * 0.058],
            [0.0, 1.205, sgn * 0.044],
            [0.0, 1.235, sgn * 0.038],
        ]
        sweep_curve(m, prong_pts, [0.013, 0.012, 0.010, 0.007, 0.0018], [0.009, 0.008, 0.007, 0.005, 0.0015], uv_bronze, n_sides=10)
        # Inward copper spark-gap electrode horn at y = 1.135
        sweep_curve(m, [[0.0, 1.135, sgn * 0.056], [0.0, 1.142, sgn * 0.018]], [0.0065, 0.0032], [0.0065, 0.0032], uv_copper, n_sides=8)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_hayrant_insulator_staff',
        'label': 'Hayrant Mirabilis Insulator Shock-Staff',
        'hand': 'R',
        'kind': 'spear',
        'glb': 'pieces/props/msh_hayrant_insulator_staff.glb',
        'grip': 'fist',
        'people': 'hayrant',
        'culture_label': 'Hayrant',
        'subset': 'Hayrant Arms',
        'src': 'build_utari_painted_arms.py',
        'support': [0.0, 0.25, 0.0, 0.0, 0.68, 0.0],
        'blade': [0.74, 1.235],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 12. msh_hayrant_makiri_sword (hayrant, R, sword)
def build_hayrant_makiri_sword():
    atlas = PbrAtlas512()
    # Hero canvas: laminated highland Ainu emush/makiri steel backsword blade with bright hamon edge & engraved spine fuller!
    atlas.set_hero_base('metal.steel.hammered', tint=(0.90, 0.93, 0.97), contrast=1.18, metallic=0.90,
                        rough_bias=-0.32, rough_scale=0.60, repeat_y=2.2, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 235)
    rgh_im = Image.new('L', (256, 512), 68)
    hd = ImageDraw.Draw(hero_im)
    # Darkened forge-folded spine fuller + silver/gold moreu inlay near habaki throat
    hd.rectangle([16, 40, 82, 495], fill=(64, 70, 80, 215))
    for yk in range(340, 486, 42):
        pts = [(54 + (2.5 + 1.8 * t) * math.cos(t), yk + (2.5 + 1.8 * t) * math.sin(t)) for t in np.linspace(0, 2.8 * math.pi, 32)]
        hd.line(pts, fill=(224, 192, 108, 235), width=3)
    # Bright Differential-hardened cutting edge along +Z (right side of hero map)
    hd.rectangle([188, 12, 250, 500], fill=(228, 234, 242, 155))
    atlas.overlay_hero_art(hero_im, bump_strength=2.4, met_pil=met_im, rough_pil=rgh_im)

    uv_applique = atlas.set_slot(0, 'hayrant/ainu-silver-applique', tint=(1.04, 1.04, 1.08), contrast=1.22, metallic=0.45, rough_bias=-0.12)
    uv_bronze = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.06, 0.84, 0.50), metallic=0.90, rough_bias=-0.28)
    uv_silver = atlas.set_slot(2, 'metal.paktong.brushed', tint=(0.96, 0.97, 1.00), metallic=0.92, rough_bias=-0.32)
    uv_cyber = atlas.set_slot(3, 'hayrant/cyber-formline.b', tint=(1.0, 1.0, 1.0), contrast=1.18)

    m = SculptMesh()
    # 0.88 m highland Ainu emush / makiri curved backsword (y = -0.14 closed-eye bronze ancestor pommel to y = +0.74 kissaki tip)
    # 1. Single-edged slightly curved backsword blade: +Z is sharp cutting edge, -Z is thick spine, gentle sori curve toward -Z!
    ys = np.linspace(0.072, 0.74, 28)
    sp_yz, ed_yz, th = [], [], []
    for y in ys:
        t = (y - 0.072) / 0.668
        sori = -0.036 * (t ** 2.15)  # Sori curves backward toward -Z so +Z cutting edge bellies forward cleanly!
        w = 0.038 * (1.0 - 0.14 * t)
        if t > 0.86:
            kt = (t - 0.86) / 0.14
            # Crisp Ainu makiri / emush upswept point meeting spine tip!
            z_sp = sori - 0.017 * (1.0 - 0.35 * kt)
            z_ed = z_sp + w * (1.0 - kt ** 1.45)
        else:
            z_sp = sori - 0.017
            z_ed = sori + (w - 0.017)
        sp_yz.append((z_sp, y))
        ed_yz.append((z_ed, y))
        th.append(0.0095 * (1.0 - 0.42 * t) + 0.0015)
    add_blade_loft(m, sp_yz, ed_yz, th, PbrAtlas512.UV_HERO, fuller=0.20, diamond_sharp=0.02)

    # 2. Silver habaki blade-collar (y = 0.058..0.078) & cloud-lobed Ainu tsuba guard (y = 0.048..0.060)
    sweep_curve(m, [[0.0, 0.058, 0.002], [0.0, 0.078, 0.002]], [0.022, 0.020], [0.009, 0.007], uv_silver, n_sides=12)
    sweep_curve(m, [[0.0, 0.053, z] for z in np.linspace(-0.044, 0.050, 11)], 0.0075, 0.028, uv_bronze, n_sides=14, flute_amp=0.08, flute_freq=4)

    # 3. Slightly curved indigo & Ainu silver-applique hilt (y = -0.078 .. +0.048) with silver fuchi/menuki bands
    ys_h = np.linspace(-0.078, 0.048, 12)
    pts_h = [[0.0, y, -0.008 * ((0.048 - y) / 0.126) ** 1.6] for y in ys_h]
    sweep_curve(m, pts_h, 0.0185, 0.0135, uv_applique, n_sides=14)
    for yh in (-0.068, -0.012, 0.038):
        zh = -0.008 * ((0.048 - yh) / 0.126) ** 1.6
        sweep_curve(m, [[0.0, yh - 0.007, zh], [0.0, yh + 0.007, zh]], 0.0205, 0.0150, uv_silver, n_sides=14)

    # 4. Serene CLOSED-EYE bronze Eternian ancestor head pommel (y = -0.140 .. -0.075)!
    sweep_curve(m, [[0.0, y, -0.010] for y in (-0.140, -0.122, -0.098, -0.076)],
                [0.010, 0.026, 0.027, 0.020], [0.009, 0.022, 0.023, 0.016], uv_bronze, n_sides=16)
    for sx in (-1.0, 1.0):
        add_sculpted_visage_disc(m, [sx * 0.019, -0.108, -0.010], 0.025, 0.022, 0.009, uv_bronze,
                                 closed_eyes=True, face_dir=sx, grid_n=14)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_hayrant_makiri_sword',
        'label': 'Hayrant Silver-Applique Makiri Backsword',
        'hand': 'R',
        'kind': 'sword',
        'glb': 'pieces/props/msh_hayrant_makiri_sword.glb',
        'grip': 'fist',
        'people': 'hayrant',
        'culture_label': 'Hayrant',
        'subset': 'Hayrant Arms',
        'src': 'build_utari_painted_arms.py',
        'support': [0.0, -0.1, 0.0, 0.0, -0.1, 0.0],
        'blade': [0.075, 0.74],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 13. msh_hayrant_cyber_tate (hayrant, L, shield)
def build_hayrant_cyber_tate():
    atlas = PbrAtlas512()
    atlas.set_hero_base('hayrant/cyber-formline', tint=(0.98, 0.96, 0.94), contrast=1.16, metallic=0.22, rough_bias=-0.08, repeat_y=1.8, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    gold_im = paint_hayrant_cyber_tate(hero_im)
    atlas.overlay_hero_art(hero_im, rough_val=0.38, bump_strength=3.6, met_pil=gold_im)

    uv_larch = atlas.set_slot(0, 'wood.totem.adzed', tint=(0.58, 0.40, 0.24), contrast=1.2)
    uv_bronze = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.04, 0.82, 0.48), metallic=0.88, rough_bias=-0.26)
    uv_cyber_metal = atlas.set_slot(2, 'metal.totem.cyber', tint=(1.0, 1.0, 1.0), contrast=1.15, metallic=0.82, rough_bias=-0.20)
    uv_celadon = atlas.set_slot(3, 'ceramic.mask.porcelain', tint=(0.84, 0.98, 0.90), contrast=0.9, rough_bias=-0.38)
    uv_applique = atlas.set_slot(4, 'hayrant/ainu-silver-applique', tint=(1.0, 1.0, 1.0), contrast=1.15)

    m = SculptMesh()

    # Battered hexagonal larch-and-bronze highland tate shield (0.90 m x 0.48 m)
    # 8-cornered elongated hexagonal/coffin tate polygon interpolated smoothly by angle!
    hex_poly = np.array([
        [+0.24, +0.29], [+0.13, +0.45], [-0.13, +0.45], [-0.24, +0.29],
        [-0.24, -0.29], [-0.13, -0.45], [+0.13, -0.45], [+0.24, -0.29],
    ], dtype=float)
    poly_angs = np.mod(np.arctan2(hex_poly[:, 1], hex_poly[:, 0]), 2.0 * math.pi)
    order = np.argsort(poly_angs)
    hex_poly = hex_poly[order]
    poly_angs = poly_angs[order]

    def hex_tate_outline(ang, hw, hh):
        # Ray-polygon intersection from origin along (cos(ang), sin(ang)) in (Z, Y)
        dz, dy = math.cos(ang), math.sin(ang)
        best_t = 1.0
        n_v = len(hex_poly)
        for i in range(n_v):
            p0 = hex_poly[i]
            p1 = hex_poly[(i + 1) % n_v]
            ez, ey = p1[0] - p0[0], p1[1] - p0[1]
            det = dz * (-ey) - dy * (-ez)
            if abs(det) < 1e-9:
                continue
            t = (p0[0] * (-ey) - p0[1] * (-ez)) / det
            u = (dz * p0[1] - dy * p0[0]) / det
            if t > 0 and -1e-4 <= u <= 1.0001:
                best_t = t
                break
        return dz * best_t, dy * best_t

    def cyber_boss_fn(z, y):
        r2 = (z / 0.115) ** 2 + (y / 0.135) ** 2
        plank_ribs = 0.004 * math.cos(math.pi * z / 0.08) ** 2
        return plank_ribs + 0.018 * math.exp(-r2)

    bnd, eval_s = add_sculpted_shield_board(
        m, hex_tate_outline, height=0.90, width=0.48, thickness=0.021,
        camber_z=0.028, camber_y=0.008, boss_fn=cyber_boss_fn,
        uv_front=PbrAtlas512.UV_HERO, uv_back=uv_larch, uv_rim=uv_bronze, n_ang=64, n_rad=7
    )
    add_shield_rear_grip(m, uv_bronze, uv_applique, grip_span=0.115)

    # Heavy patinated bronze hexagonal rim-frame bars around all 8 edges!
    for i in range(len(hex_poly)):
        p0 = hex_poly[i] * 0.985
        p1 = hex_poly[(i + 1) % len(hex_poly)] * 0.985
        pts_e = []
        for s in np.linspace(0.0, 1.0, 6):
            zc = p0[0] + s * (p1[0] - p0[0])
            yc = p0[1] + s * (p1[1] - p0[1])
            xf = eval_s(zc, yc, True)
            xb = eval_s(zc, yc, False)
            pts_e.append([0.5 * (xf + xb) - 0.002, yc, zc])
        sweep_curve(m, pts_e, 0.014, 0.016, uv_bronze, n_sides=10)

    # Central 3D sculpted SERENE CLOSED-EYE bronze Eternian ancestor mask boss on front (-X)!
    xf0 = eval_s(0.0, 0.0, True)
    sweep_curve(m, [[xf0 + 0.006, 0.0, 0.0], [xf0 - 0.010, 0.0, 0.0]], [0.125, 0.105], [0.105, 0.088], uv_cyber_metal, n_sides=24)
    add_sculpted_visage_disc(m, [xf0 - 0.008, 0.0, 0.0], 0.102, 0.084, 0.032, uv_bronze, closed_eyes=True, face_dir=-1.0)

    # 4 miniature Mirabilis celadon porcelain capacitor terminal studs flanking the ancestor boss!
    for sy in (-0.24, 0.24):
        for sz in (-0.11, 0.11):
            xf = eval_s(sz, sy, True)
            sweep_curve(m, [[xf + 0.003, sy, sz], [xf - 0.008, sy, sz], [xf - 0.018, sy, sz]],
                        [0.019, 0.014, 0.008], [0.019, 0.014, 0.008], uv_celadon, n_sides=12)

    m.transform(rot_x(180))
    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_hayrant_cyber_tate',
        'label': 'Hayrant Cyber-Formline Highland Tate Shield',
        'hand': 'L',
        'kind': 'shield',
        'glb': 'pieces/props/msh_hayrant_cyber_tate.glb',
        'grip': 'fist',
        'people': 'hayrant',
        'culture_label': 'Hayrant',
        'subset': 'Hayrant Arms',
        'src': 'build_utari_painted_arms.py',
        'low_turn': 90,
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# GLB Writer (including Multi-Node Tassel_0 + Tassel_0_tip) & 256x256 PBR Renderer
# ==============================================================================
def write_bespoke_prop_glb(path, pid, P, N, UV, T, tex_blobs, tassel_spec=None):
    g = glbio.GlbWriter()
    g.j['asset']['generator'] = 'core/charactermodels/tools/build_utari_painted_arms.py'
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


def render_prop_thumb_256(out_png, P, N, UV, T, tex_blobs, kind='sword', tassel_spec=None):
    """Supersampled 448x448 -> 256x256 RGBA PBR software rasterizer with UV albedo + metallicRoughness specular."""
    if tassel_spec is not None:
        tr = np.array(tassel_spec['translation'], dtype=float)
        P1, N1, UV1, T1 = tassel_spec['seg1']
        P2, N2, UV2, T2 = tassel_spec['seg2']
        l1 = float(tassel_spec['l1'])
        # Pose tassel hanging naturally diagonally in preview just like msh_lizardman_spear!
        P1w = P1 + tr
        P2w = P2 + tr + np.array([0.0, 0.0, l1])
        off1 = len(P)
        off2 = off1 + len(P1w)
        P = np.vstack([P, P1w, P2w])
        N = np.vstack([N, N1, N2])
        UV = np.vstack([UV, UV1, UV2])
        T = np.vstack([T, T1 + off1, T2 + off2])

    W = H = 448
    P_v = P.copy()
    N_v = N.copy()
    if kind == 'shield':
        R = rot_x(10) @ rot_y(102) @ rot_x(180)
    elif kind == 'bow':
        R = rot_z(-32) @ rot_x(12) @ rot_y(-78)
    else:
        R = rot_z(-34) @ rot_x(12) @ rot_y(-72)
    P_v = P_v @ R.T
    N_v = N_v @ R.T

    lo, hi = P_v.min(0), P_v.max(0)
    P_v -= 0.5 * (lo + hi)
    span = max(1e-4, max(hi[0] - lo[0], hi[1] - lo[1]))
    scale = (W * 0.86) / span
    sx = P_v[:, 0] * scale + W * 0.5
    sy = -P_v[:, 1] * scale + H * 0.5
    sz = P_v[:, 2] * scale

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
    z_avg = (sz[t0] + sz[t1] + sz[t2]) / 3.0
    order = np.argsort(z_avg)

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

        # Interpolate smooth vertex normals & UVs per pixel!
        wh0, wh1, wh2 = w0[hit], w1[hit], w2[hit]
        nx = wh0 * N_v[i0, 0] + wh1 * N_v[i1, 0] + wh2 * N_v[i2, 0]
        ny = wh0 * N_v[i0, 1] + wh1 * N_v[i1, 1] + wh2 * N_v[i2, 1]
        nz = wh0 * N_v[i0, 2] + wh1 * N_v[i1, 2] + wh2 * N_v[i2, 2]
        nlen = np.maximum(np.sqrt(nx * nx + ny * ny + nz * nz), 1e-6)
        nx, ny, nz = nx / nlen, ny / nlen, nz / nlen
        flip_m = nz < 0
        nx = np.where(flip_m, -nx, nx)
        ny = np.where(flip_m, -ny, ny)
        nz = np.where(flip_m, -nz, nz)

        pu = np.clip(wh0 * UV[i0, 0] + wh1 * UV[i1, 0] + wh2 * UV[i2, 0], 0.0, 1.0)
        pv = np.clip(wh0 * UV[i0, 1] + wh1 * UV[i1, 1] + wh2 * UV[i2, 1], 0.0, 1.0)
        tx = np.clip((pu * (tw - 1)).astype(int), 0, tw - 1)
        ty = np.clip((pv * (th - 1)).astype(int), 0, th - 1)

        base_c = tex_arr[ty, tx]
        mr_c = mr_arr[ty, tx]
        ao = mr_c[:, 0:1]
        rgh = mr_c[:, 1:2]
        met = mr_c[:, 2:3]

        ndotl1 = np.clip(nx * l_key[0] + ny * l_key[1] + nz * l_key[2], 0.0, 1.0)[:, None]
        ndotl2 = np.clip(nx * l_fill[0] + ny * l_fill[1] + nz * l_fill[2], 0.0, 1.0)[:, None]
        ndoth = np.clip(nx * h_vec[0] + ny * h_vec[1] + nz * h_vec[2], 0.0, 1.0)[:, None]

        diff = (0.36 + 0.58 * ndotl1 + 0.22 * ndotl2) * ao
        shininess = np.clip(4.0 + 48.0 * ((1.0 - rgh) ** 2), 4.0, 56.0)
        spec_str = (0.12 + 0.65 * met) * (1.0 - 0.65 * rgh)
        spec = (ndoth ** shininess) * spec_str * 255.0
        spec_col = spec * (1.0 - 0.6 * met + 0.6 * met * (base_c / 255.0))

        rgb = np.clip(base_c * diff + spec_col, 0.0, 255.0).astype(np.uint8)
        c_slice = img_buf[iy0:iy1 + 1, ix0:ix1 + 1]
        c_slice[hit, :3] = rgb
        c_slice[hit, 3] = 255

    im = Image.fromarray(img_buf, 'RGBA').resize((256, 256), Image.LANCZOS)
    im.save(out_png, 'PNG', optimize=True)


# ==============================================================================
# Main Build Entrypoint
# ==============================================================================
BUILDERS = [
    build_painted_woomera_dart,
    build_painted_rarrk_club,
    build_painted_bark_shield,
    build_timpar_double_dagger,
    build_timpar_totem_warclub,
    build_timpar_baleen_bow,
    build_timpar_formline_shield,
    build_hueru_toggle_harpoon,
    build_hueru_whalebone_club,
    build_hueru_nephrite_shield,
    build_hayrant_insulator_staff,
    build_hayrant_makiri_sword,
    build_hayrant_cyber_tate,
]


def main():
    os.makedirs(OUT_PROPS, exist_ok=True)
    os.makedirs(OUT_THUMBS, exist_ok=True)
    os.makedirs(os.path.dirname(OUT_MANIFEST), exist_ok=True)

    manifest_props = []
    print("=== Building 13 Bespoke Cultural PBR Weapons & Shields ===")
    for build_fn in BUILDERS:
        P, N, UV, T, blobs, entry, tassel_spec = build_fn()
        pid = entry['id']
        glb_path = os.path.join(OUT_PROPS, f"{pid}.glb")
        thumb_path = os.path.join(OUT_THUMBS, f"{pid}.png")

        write_bespoke_prop_glb(glb_path, pid, P, N, UV, T, blobs, tassel_spec=tassel_spec)
        render_prop_thumb_256(thumb_path, P, N, UV, T, blobs, kind=entry['kind'], tassel_spec=tassel_spec)
        manifest_props.append(entry)

        span = (P.max(0) - P.min(0)).round(3)
        extra = f" + Tassel_0({len(tassel_spec['seg1'][3])}+{len(tassel_spec['seg2'][3])} tris)" if tassel_spec else ""
        print(f"  {pid:32s} | {entry['hand']} | {entry['kind']:6s} | {len(T):4d} tris{extra} | span={span.tolist()} | {os.path.getsize(glb_path)//1024} KB")

    with open(OUT_MANIFEST, 'w', encoding='utf-8', newline='\n') as f:
        json.dump({'props': manifest_props}, f, indent=2)
    print(f"=== Wrote {len(manifest_props)} entries -> {OUT_MANIFEST} ===")


if __name__ == '__main__':
    main()
