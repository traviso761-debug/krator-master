#!/usr/bin/env python3
"""Build 15 bespoke procedural PBR-textured cultural weapons & shields (Wave A) for:
  1. Ring Sea Islanders (`islanders` / "Ring Sea Islanders" / "Islander Arms"):
     - msh_isl_tebutebu_sword (R, sword, 1.02 m)
     - msh_isl_valapo_war_paddle (R, spear, 1.88 m, with Tassel_0 -> Tassel_0_tip)
     - msh_isl_kapkap_shield (L, shield, 0.90 m x 0.44 m)
  2. Dasri Confederacy (`dasri` / "Dasri Confederacy" / "Dasri Arms"):
     - msh_dasri_nimcha_sabre (R, scimitar, 0.96 m, curved inward toward +Z matching msh_xanadu_shamshir)
     - msh_dasri_jezail_musket (R, rifle, 1.22 m, barrel +Z / stock -Z matching msh_coyoteman_trade_rifle)
     - msh_dasri_oryx_buckler (L, shield, 0.76 m x 0.76 m)
  3. Order of Historians (`historians` / "Order of Historians" / "Longsong Monastic Arms"):
     - msh_hist_procrastinator_staff (R, spear, 1.92 m, 3-ring gear astrolabe + Tassel_0 -> Tassel_0_tip)
     - msh_hist_ink_hook_sword (R, sword, 0.92 m)
     - msh_hist_mandala_buckler (L, shield, 0.78 m x 0.78 m)
  4. Jimjam (`jimjam` / "Jimjam" / "Jimjam Concordance Arms"):
     - msh_jimjam_katar_dagger (R, dagger, 0.54 m)
     - msh_jimjam_talwar_sabre (R, scimitar, 0.94 m, curved inward toward +Z)
     - msh_jimjam_dhal_shield (L, shield, 0.78 m x 0.78 m)
  5. Geomancers (`geomancers` / "Geomancers" / "Lithomancer Guild Arms"):
     - msh_geo_tuning_fork_staff (R, spear, 1.94 m, twin tuning fork + crystal geode + Tassel_0 -> Tassel_0_tip)
     - msh_geo_strata_pick_hammer (R, axe, 0.88 m)
     - msh_geo_astrolabe_shield (L, shield, 0.86 m x 0.62 m)

Outputs ONLY:
  - pieces/props/<id>.glb (15 GLBs)
  - dist/thumbs/props/<id>.png (15 crisp 256x256 RGBA shaded renders)
  - tools/garments/cultures/cultural_arms_wave_a_manifest.json ({"props": [...]})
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
OUT_MANIFEST = os.path.join(HERE, 'tools', 'garments', 'cultures', 'cultural_arms_wave_a_manifest.json')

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
      - Left half  x in [0..256], y in [0..512]: Hero artwork canvas (shield face, blade panel, stock inlay)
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

    P_side = np.zeros((M, K + 1, 3), dtype=float)
    P_side[:, :K, :] = rings
    P_side[:, K, :] = rings[:, 0, :]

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

    t0 = tangents[0]
    ref = np.array([0.0, 0.0, 1.0])
    if abs(np.dot(t0, ref)) > 0.92:
        ref = np.array([0.0, 1.0, 0.0])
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
            rings[i, k] = pts[i] + ui * (rz[i] * fl[k] * math.cos(a)) + vi * (rx[i] * fl[k] * math.sin(a))

    add_loft(mesh, rings, uv_rect, cap0=cap0, cap1=cap1)


def add_blade_loft(mesh, spine_yz, edge_yz, thick_arr, uv_rect, fuller=0.22, diamond_sharp=0.18,
                   uv_follow_station=False):
    """Sculpt a double-sided beveled/fullered blade between a spine curve (z_s, y_s) and cutting edge (z_e, y_e)."""
    sp = np.asarray(spine_yz, dtype=float)
    ed = np.asarray(edge_yz, dtype=float)
    M = len(sp)
    th = np.broadcast_to(np.asarray(thick_arr, dtype=float), (M,))

    s_loop = [1.0, 0.80, 0.52, 0.22, 0.0, 0.22, 0.52, 0.80]
    x_mult = [0.0, 0.55, 1.0 - fuller, 0.95, 0.0 if diamond_sharp < 0.05 else 0.55, -0.95, -(1.0 - fuller), -0.55]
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

    u0, v0, u1, v1 = uv_rect
    P_side = np.zeros((M, K + 1, 3), dtype=float)
    P_side[:, :K, :] = rings
    P_side[:, K, :] = rings[:, 0, :]

    UV = np.zeros((M, K + 1, 2), dtype=np.float32)
    if uv_follow_station:
        # Map spine (s=0) -> u0, cutting edge (s=1) -> u1, and station index i -> v1..v0 cleanly around curves/hooks!
        s_ext = s_loop + [s_loop[0]]
        vs = np.linspace(v1, v0, M)
        for i in range(M):
            for k in range(K + 1):
                UV[i, k, 0] = u0 + s_ext[k] * (u1 - u0)
                UV[i, k, 1] = vs[i]
    else:
        z_all = P_side[..., 2]
        y_all = P_side[..., 1]
        z_min, z_max = float(z_all.min()), float(z_all.max())
        y_min, y_max = float(y_all.min()), float(y_all.max())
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
    N_arr = compute_smooth_normals(P_flat, T_arr, seam_pairs=seam_pairs)
    mesh.add_raw(P_flat, N_arr, UV_flat, T_arr)


def add_torus_ring(mesh, center_xyz, radius, tube_r_radial, tube_r_axial, uv_rect, axis='x',
                   n_seg=32, n_sides=10, tooth_amp=0.0, tooth_freq=12, tilt_y_deg=0.0):
    """Sculpt a 3D ring / astrolabe meridian / toothed escapement gear wheel."""
    cx, cy, cz = center_xyz
    angs = np.linspace(0.0, 2.0 * math.pi, n_seg + 1)
    side_angs = np.linspace(0.0, 2.0 * math.pi, n_sides, endpoint=False)
    rings = np.zeros((n_seg + 1, n_sides, 3), dtype=float)
    Ry = rot_y(tilt_y_deg) if abs(tilt_y_deg) > 1e-4 else np.eye(3)

    for i, th in enumerate(angs):
        ct, st = math.cos(th), math.sin(th)
        gear_mod = 1.0 + tooth_amp * max(-0.4, math.cos(tooth_freq * th))
        r_cur = radius * gear_mod
        if axis == 'x':
            # Ring lies in (Z, Y) plane, normal along X
            rad_dir = np.array([0.0, st, ct])
            ax_dir = np.array([1.0, 0.0, 0.0])
        elif axis == 'y':
            rad_dir = np.array([st, 0.0, ct])
            ax_dir = np.array([0.0, 1.0, 0.0])
        else:
            rad_dir = np.array([ct, st, 0.0])
            ax_dir = np.array([0.0, 0.0, 1.0])
        rad_dir = Ry @ rad_dir
        ax_dir = Ry @ ax_dir
        c_pt = np.array([cx, cy, cz]) + rad_dir * r_cur
        for k, sa in enumerate(side_angs):
            rings[i, k] = c_pt + rad_dir * (tube_r_radial * math.cos(sa)) + ax_dir * (tube_r_axial * math.sin(sa))
    add_loft(mesh, rings, uv_rect, cap0=False, cap1=False)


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
    bnd = np.array([outline_fn(a, width * 0.5, height * 0.5) for a in angles], dtype=float)

    def eval_surface(z, y, is_front):
        nz = z / max(1e-5, width * 0.5)
        ny = y / max(1e-5, height * 0.5)
        dish = camber_z * (nz * nz) + camber_y * (ny * ny)
        x_b = x_back_center + dish
        if not is_front:
            return x_b
        boss = boss_fn(z, y) if boss_fn is not None else 0.0
        return x_b - thickness - boss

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

    f_outer = Pf[1 + (n_rad - 1) * n_ang:]
    b_outer = Pb[1 + (n_rad - 1) * n_ang:]
    mid_outer = 0.5 * (f_outer + b_outer)
    out_dir = np.column_stack([np.zeros(n_ang), bnd[:, 1], bnd[:, 0]])
    out_dir /= np.maximum(np.linalg.norm(out_dir, axis=1, keepdims=True), 1e-6)
    mid_outer = mid_outer + out_dir * 0.0055
    add_loft(mesh, np.stack([f_outer, mid_outer, b_outer], axis=0), uv_rim, cap0=False, cap1=False)

    return bnd, eval_surface


def add_shield_rear_grip(mesh, uv_wood, uv_wrap, grip_span=0.14):
    """Sculpted ergonomic rear grip bar & forearm lashing bolsters in Upright Display Space."""
    ys = np.linspace(-grip_span, grip_span, 15)
    pts, rz, rx = [], [], []
    for y in ys:
        t = abs(y) / grip_span
        arch = math.cos(0.5 * math.pi * min(1.0, max(0.0, (t - 0.52) / 0.48))) ** 1.2 if t > 0.52 else 1.0
        x = -0.045 + 0.035 * arch
        pts.append([x, y, 0.0])
        rz.append(0.0145 + 0.006 * (t ** 2))
        rx.append(0.0125 + 0.004 * (t ** 2))
    sweep_curve(mesh, pts, rz, rx, uv_wrap, n_sides=14, cap0=True, cap1=True)

    for sy in (-1.0, 1.0):
        yc = sy * grip_span * 0.92
        bol = [[x, yc, 0.0] for x in (-0.046, -0.032)]
        sweep_curve(mesh, bol, [0.034, 0.024], [0.030, 0.020], uv_wood, n_sides=12)


def make_polygon_outline_fn(poly_zy):
    """Return an angular ray-intersection outline function for an exact convex polygon in (Z, Y)."""
    poly = np.asarray(poly_zy, dtype=float)
    angs = np.mod(np.arctan2(poly[:, 1], poly[:, 0]), 2.0 * math.pi)
    poly = poly[np.argsort(angs)]
    n_v = len(poly)

    def outline_fn(ang, hw, hh):
        dz, dy = math.cos(ang), math.sin(ang)
        best_t = 1.0
        for i in range(n_v):
            p0 = poly[i]
            p1 = poly[(i + 1) % n_v]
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

    return outline_fn


# ==============================================================================
# 1. RING SEA ISLANDERS (`islanders` / "Ring Sea Islanders" / "Islander Arms")
# ==============================================================================

# 1A. msh_isl_tebutebu_sword (islanders, R, sword, 1.02 m)
def build_isl_tebutebu_sword():
    atlas = PbrAtlas512()
    # Dark dense coconut-palm hardwood hero panel with inlaid nacre triangles & braided coir stitching channels
    atlas.set_hero_base('wood.totem.adzed.b', tint=(0.38, 0.24, 0.16), contrast=1.25, rough_bias=-0.08, repeat_y=2.8, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 10)
    rgh_im = Image.new('L', (256, 512), 135)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    rd = ImageDraw.Draw(rgh_im)

    # Central coconut-palm mid-rib inlaid with alternating gleaming white/iridescent nacre triangles!
    hd.rectangle([104, 18, 152, 496], fill=(42, 24, 15, 220))
    for i, yk in enumerate(range(34, 476, 32)):
        sgn = 1 if i % 2 == 0 else -1
        tri = [(128 + sgn * 18, yk), (128 - sgn * 16, yk + 13), (128 + sgn * 18, yk + 26)]
        hd.polygon(tri, fill=(238, 244, 242, 252), outline=(146, 212, 204, 240))
        md.polygon(tri, fill=85)
        rd.polygon(tri, fill=42)
    # Coir cord lashing holes & diagonal fiber stitches along both outer edges (x ~ 22 and x ~ 234)
    for ex in (26, 230):
        hd.line([(ex, 22), (ex, 492)], fill=(158, 118, 68, 235), width=5)
        for yk in range(28, 488, 28):
            hd.ellipse([ex - 5, yk - 4, ex + 5, yk + 4], fill=(28, 18, 12, 245))
            hd.line([(ex - 8, yk), (ex + 8, yk + 8)], fill=(196, 152, 92, 250), width=3)
    atlas.overlay_hero_art(hero_im, bump_strength=3.2, met_pil=met_im, rough_pil=rgh_im)

    uv_palm = atlas.set_slot(0, 'wood.totem.adzed', tint=(0.34, 0.21, 0.14), contrast=1.22, rough_bias=-0.06)
    uv_tooth = atlas.set_slot(1, 'plaster.ganch.carved', tint=(0.98, 0.96, 0.90), contrast=0.75, rough_bias=-0.32)
    uv_coir = atlas.set_slot(2, 'fibre.rope', tint=(0.76, 0.56, 0.34), contrast=1.22, rough_bias=0.06)
    uv_nacre = atlas.set_slot(3, 'stone.ammolite.opalshell', tint=(0.86, 0.98, 0.96), contrast=0.95, metallic=0.28, rough_bias=-0.38)
    uv_ikat = atlas.set_slot(4, 'islander/kautoa-hinggi-ikat', tint=(1.04, 0.96, 0.90), contrast=1.18)

    m = SculptMesh()
    # 1.02 m Kiribati/Sumba tebutebu shark-tooth greatsword: y = -0.18 (frigate-tail pommel) to y = +0.84 (tapered palm point)
    # 1. Broad lenticular dark coconut-palm greatsword core blade (y = +0.075 .. +0.84)
    ys_b = np.linspace(0.075, 0.84, 30)
    sp_yz, ed_yz, th_b = [], [], []
    for y in ys_b:
        t = (y - 0.075) / 0.765
        hw = 0.036 * (0.88 + 0.16 * math.sin(math.pi * min(1.0, t / 0.82)))
        if t > 0.84:
            kt = (t - 0.84) / 0.16
            hw *= max(0.04, max(0.0, math.cos(0.5 * math.pi * kt)) ** 0.85)
        sp_yz.append((-hw, y))
        ed_yz.append((+hw, y))
        th_b.append(0.017 * (1.0 - 0.38 * t) + 0.003)
    add_blade_loft(m, sp_yz, ed_yz, th_b, PbrAtlas512.UV_HERO, fuller=0.08, diamond_sharp=0.36)

    # 2. Serrated individual white TIGER-SHARK TEETH lashed down BOTH +Z and -Z edges with braided coir!
    n_teeth = 13
    y_teeth = np.linspace(0.115, 0.775, n_teeth)
    for idx_t, yt in enumerate(y_teeth):
        t_norm = (yt - 0.075) / 0.765
        hw = 0.036 * (0.88 + 0.16 * math.sin(math.pi * min(1.0, t_norm / 0.82)))
        tooth_out = 0.022 * (1.0 - 0.22 * t_norm)
        for sgn in (-1.0, 1.0):
            z_root = sgn * (hw - 0.003)
            # Tiger-shark tooth has an asymmetric notched/hooked apex tilted slightly toward +Y!
            pts_tooth = [
                [0.0, yt, z_root],
                [0.0, yt + 0.003, z_root + sgn * (tooth_out * 0.52)],
                [0.0, yt + 0.007, z_root + sgn * tooth_out],
            ]
            sweep_curve(m, pts_tooth, [0.013, 0.0085, 0.0012], [0.0042, 0.0028, 0.0009], uv_tooth, n_sides=8)
            # Braided coir lashing cord figure-8 stitch securing each shark tooth to the palm rib
            sweep_curve(m, [[-0.0065, yt - 0.004, z_root - sgn * 0.005], [0.0065, yt + 0.004, z_root - sgn * 0.005]],
                        0.0036, 0.0036, uv_coir, n_sides=8)

    # 3. Raised 3D inlaid nacre diamond/triangle bosses along mid-rib on +X and -X faces
    for yn in (0.18, 0.34, 0.50, 0.66):
        for sx in (-1.0, 1.0):
            sweep_curve(m, [[sx * 0.005, yn - 0.014, 0.0], [sx * 0.009, yn, 0.0], [sx * 0.005, yn + 0.014, 0.0]],
                        [0.002, 0.009, 0.002], [0.002, 0.004, 0.002], uv_nacre, n_sides=8)

    # 4. Branching Kiribati shark-tooth cross-guard (y = 0.048 .. 0.088, flaring out to z = +-0.092 with 2 guard teeth per wing!)
    for sgn in (-1.0, 1.0):
        g_pts = [
            [0.0, 0.056, 0.0],
            [0.0, 0.066, sgn * 0.048],
            [0.0, 0.084, sgn * 0.092],
        ]
        sweep_curve(m, g_pts, [0.016, 0.013, 0.008], [0.014, 0.011, 0.007], uv_palm, n_sides=10)
        for g_frac, yg_off in ((0.62, 0.072), (0.90, 0.082)):
            zg = sgn * 0.092 * g_frac
            sweep_curve(m, [[0.0, yg_off, zg], [0.0, yg_off + 0.016, zg + sgn * 0.012]],
                        [0.008, 0.0012], [0.0032, 0.0009], uv_tooth, n_sides=8)
    # Coir cross-lashing knot over guard throat
    sweep_curve(m, [[0.0, 0.044, 0.0], [0.0, 0.076, 0.0]], 0.022, 0.017, uv_coir, n_sides=14, flute_amp=0.06, flute_freq=8)

    # 5. Braided coir & Sumba Hinggi-ikat grip (-0.105 .. +0.046) + forked frigate-bird coconut-wood pommel (-0.180 .. -0.105)
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.105, 0.046, 12)], 0.0175, 0.0145, uv_coir,
                n_sides=14, flute_amp=0.05, flute_freq=9)
    sweep_curve(m, [[0.0, -0.035, 0.0], [0.0, 0.015, 0.0]], 0.0185, 0.0155, uv_ikat, n_sides=14)
    for sgn in (-1.0, 1.0):
        pom_pts = [[0.0, -0.102, 0.0], [0.0, -0.145, sgn * 0.020], [0.0, -0.180, sgn * 0.036]]
        sweep_curve(m, pom_pts, [0.016, 0.013, 0.004], [0.014, 0.010, 0.003], uv_palm, n_sides=10)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_isl_tebutebu_sword',
        'label': 'Islander Tebutebu Shark-Tooth Greatsword',
        'hand': 'R',
        'kind': 'sword',
        'glb': 'pieces/props/msh_isl_tebutebu_sword.glb',
        'grip': 'fist',
        'people': 'islanders',
        'culture_label': 'Ring Sea Islanders',
        'subset': 'Islander Arms',
        'src': 'build_cultural_arms_wave_a.py',
        'support': [0.0, -0.10, 0.0, 0.0, -0.10, 0.0],
        'blade': [0.08, 0.84],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 1B. msh_isl_valapo_war_paddle (islanders, R, spear, 1.88 m, WITH Tassel_0 -> Tassel_0_tip!)
def build_isl_valapo_war_paddle():
    atlas = PbrAtlas512()
    # Ceremonial ironwood & Sumba Hinggi-ikat carved paddle leaf hero canvas
    atlas.set_hero_base('wood.totem.adzed', tint=(0.46, 0.25, 0.16), contrast=1.22, rough_bias=-0.06, repeat_y=2.2, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)

    rust_red = (184, 58, 36, 238)
    indigo = (26, 42, 74, 240)
    cream = (242, 234, 212, 246)
    ochre = (214, 152, 56, 235)
    # Sumba Hinggi ikat diamond registers, mamuli ancestral omega-pendant, and kowhaiwhai ocean-wave spirals!
    hd.rounded_rectangle([18, 28, 238, 484], radius=78, outline=cream, width=5)
    hd.rounded_rectangle([28, 40, 228, 472], radius=68, outline=rust_red, width=8)
    # Central Sumba mamuli gold/ivory ancestral emblem + 8-rayed sea-star
    cx, cy = 128, 256
    hd.polygon([(cx, cy - 86), (cx + 68, cy), (cx, cy + 86), (cx - 68, cy)], fill=indigo, outline=cream, width=4)
    hd.polygon([(cx, cy - 58), (cx + 46, cy), (cx, cy + 58), (cx - 46, cy)], fill=rust_red, outline=ochre, width=3)
    hd.ellipse([cx - 22, cy - 22, cx + 22, cy + 22], fill=cream, outline=indigo, width=4)
    # Symmetrical wave-scroll chevrons top & bottom of paddle leaf
    for yc_b in (118, 394):
        hd.polygon([(cx, yc_b - 36), (cx + 54, yc_b), (cx, yc_b + 36), (cx - 54, yc_b)], fill=ochre, outline=indigo, width=3)
        for sgn in (-1, 1):
            pts = [(cx + sgn * (18 + (2.4 + 1.8 * t) * math.cos(t)), yc_b + (2.4 + 1.8 * t) * math.sin(t))
                   for t in np.linspace(0, 2.8 * math.pi, 32)]
            hd.line(pts, fill=cream, width=4)
    atlas.overlay_hero_art(hero_im, met_val=0.04, rough_val=0.46, bump_strength=3.4)

    uv_ironwood = atlas.set_slot(0, 'wood.totem.adzed.b', tint=(0.40, 0.22, 0.14), contrast=1.2)
    uv_ikat = atlas.set_slot(1, 'islander/kautoa-hinggi-ikat', tint=(1.05, 0.98, 0.92), contrast=1.22)
    uv_steel = atlas.set_slot(2, 'metal.steel.hammered', tint=(0.92, 0.94, 0.98), contrast=1.2, metallic=0.90, rough_bias=-0.30)
    uv_coir = atlas.set_slot(3, 'fibre.rope', tint=(0.78, 0.58, 0.36), contrast=1.2)
    uv_cowrie = atlas.set_slot(4, 'plaster.ganch.carved', tint=(0.98, 0.95, 0.88), contrast=0.80, rough_bias=-0.28)
    uv_bronze = atlas.set_slot(5, 'armor.lamellar.bronze', tint=(1.06, 0.82, 0.48), metallic=0.86, rough_bias=-0.24)
    uv_fringe = atlas.set_slot(6, 'cloth.silk', tint=(0.82, 0.20, 0.16), contrast=1.15)

    m = SculptMesh()
    # 1.88 m Sumba Hinggi-ikat & ironwood ceremonial war-paddle spear: y = -0.66 (butt spike) to y = +1.22 (valapo steel point)
    # 1. Carved bronze & cowrie butt ferrule (-0.66 .. -0.53) + polished dark ironwood shaft (-0.53 .. +0.47)
    sweep_curve(m, [[0.0, y, 0.0] for y in (-0.66, -0.61, -0.56, -0.52)],
                [0.004, 0.019, 0.022, 0.017], [0.004, 0.019, 0.022, 0.017], uv_bronze, n_sides=14)
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.52, 0.47, 16)], 0.0162, 0.0162, uv_ironwood, n_sides=14)
    # Sumba Hinggi-ikat cloth wraps at fist grip (-0.08..+0.13) & support grip (+0.26..+0.44)
    for y0, y1 in ((-0.08, 0.13), (0.26, 0.44)):
        sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(y0, y1, 7)], 0.0180, 0.0180, uv_ikat, n_sides=14)
        for yc in (y0, y1):
            sweep_curve(m, [[0.0, yc - 0.010, 0.0], [0.0, yc + 0.010, 0.0]], 0.0205, 0.0205, uv_coir, n_sides=14)

    # 2. Broad sculpted leaf-bladed ceremonial ironwood war-paddle (y = +0.46 .. +0.97, flaring up to 0.156 m wide!)
    ys_p = np.linspace(0.46, 0.97, 26)
    sp_p, ed_p, th_p = [], [], []
    for y in ys_p:
        u = (y - 0.46) / 0.51
        hw = 0.016 + 0.064 * (max(0.0, math.sin(math.pi * (u ** 0.78))) ** 0.92)
        sp_p.append((-hw, y))
        ed_p.append((+hw, y))
        th_p.append(0.022 * (1.0 - 0.35 * u) + 0.006)
    add_blade_loft(m, sp_p, ed_p, th_p, PbrAtlas512.UV_HERO, fuller=0.10, diamond_sharp=0.40)
    # Raised central ironwood keel-rib running up both faces of the paddle leaf
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(0.46, 0.98, 12)],
                [0.018 * (1.0 - 0.35 * i / 11.0) for i in range(12)],
                [0.015 * (1.0 - 0.25 * i / 11.0) for i in range(12)], uv_ironwood, n_sides=10)

    # 3. Forged Sumba *valapo* socketed steel spearhead tip crowning the paddle apex (y = +0.96 .. +1.22)!
    sweep_curve(m, [[0.0, 0.955, 0.0], [0.0, 0.995, 0.0]], [0.020, 0.017], [0.016, 0.014], uv_bronze, n_sides=12)
    ys_v = np.linspace(0.99, 1.22, 14)
    sp_v, ed_v, th_v = [], [], []
    for y in ys_v:
        u = min(1.0, max(0.0, (y - 0.99) / 0.23))
        hw = 0.028 * math.sin(math.pi * min(1.0, 0.18 + 0.82 * u)) if u < 0.35 else 0.028 * (max(0.0, 1.0 - (u - 0.35) / 0.65) ** 0.82)
        hw = max(0.001, hw)
        sp_v.append((-hw, y))
        ed_v.append((+hw, y))
        th_v.append(0.012 * (1.0 - 0.78 * u) + 0.0012)
    add_blade_loft(m, sp_v, ed_v, th_v, uv_steel, fuller=0.22, diamond_sharp=0.35)

    # 4. Dynamic 3-node Tassel_0 -> Tassel_0_tip: braided coir & cowrie-shell cluster hung at paddle throat (y = 0.465)!
    l1, l2 = 0.130, 0.195
    m_t1 = SculptMesh()
    zs_1 = np.linspace(-0.004, l1 + 0.004, 10)
    sweep_curve(m_t1, [[0.002 * math.sin(4 * math.pi * z / l1), 0.0, z] for z in zs_1], 0.0075, 0.0075, uv_coir, n_sides=10)
    for zc in (0.042, 0.086, l1 - 0.012):
        sweep_curve(m_t1, [[0.0, 0.0, zc - 0.011], [0.0, 0.0, zc + 0.011]], [0.013, 0.011], [0.010, 0.009], uv_cowrie, n_sides=10)

    m_t2 = SculptMesh()
    # Cowrie rosette bell + crimson ikat-dyed pandanus & braided-coir fringe strands along +Z (0 .. l2=0.195)
    sweep_curve(m_t2, [[0.0, 0.0, -0.003], [0.0, 0.0, 0.026], [0.0, 0.0, 0.052]], [0.012, 0.024, 0.020], [0.012, 0.024, 0.020], uv_coir, n_sides=12)
    for k in range(6):
        ang = 2.0 * math.pi * k / 6.0
        dx, dy = math.cos(ang), math.sin(ang)
        # Sculpted white cowrie shells ringing the bell skirt
        sweep_curve(m_t2, [[0.018 * dx, 0.018 * dy, 0.022], [0.022 * dx, 0.022 * dy, 0.050]],
                    [0.009, 0.007], [0.006, 0.005], uv_cowrie, n_sides=8)
        # Splayed crimson & coir tassel tails
        uv_st = uv_fringe if k % 2 == 0 else uv_coir
        sweep_curve(m_t2, [[0.008 * dx, 0.008 * dy, 0.048], [0.022 * dx, 0.022 * dy, 0.125], [0.028 * dx, 0.028 * dy, l2]],
                    [0.0065, 0.0085, 0.0022], [0.0055, 0.0070, 0.0018], uv_st, n_sides=8)

    P, N, UV, T = m.finalize()
    tassel_spec = {
        'translation': [0.008, 0.465, 0.024],
        'l1': l1,
        'l2': l2,
        'seg1': m_t1.finalize(),
        'seg2': m_t2.finalize(),
    }
    entry = {
        'id': 'msh_isl_valapo_war_paddle',
        'label': 'Islander Hinggi-Ikat Valapo War-Paddle Spear',
        'hand': 'R',
        'kind': 'spear',
        'glb': 'pieces/props/msh_isl_valapo_war_paddle.glb',
        'grip': 'fist',
        'people': 'islanders',
        'culture_label': 'Ring Sea Islanders',
        'subset': 'Islander Arms',
        'src': 'build_cultural_arms_wave_a.py',
        'support': [0.0, 0.25, 0.0, 0.0, 0.45, 0.0],
        'blade': [0.48, 1.22],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, tassel_spec


# 1C. msh_isl_kapkap_shield (islanders, L, shield, 0.90 m x 0.44 m)
def build_isl_kapkap_shield():
    atlas = PbrAtlas512()
    # Woven rattan & tapa-bark shield face with giant-clam kapkap sunburst disc & carved dark turtle-shell filigree!
    atlas.set_hero_base('fibre.wicker', tint=(0.76, 0.56, 0.36), contrast=1.24, rough_bias=0.04, repeat_y=4.0, repeat_x=2.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    rgh_im = Image.new('L', (256, 512), 165)
    hd = ImageDraw.Draw(hero_im)
    rd = ImageDraw.Draw(rgh_im)

    indigo = (22, 34, 58, 240)
    terracotta = (182, 56, 32, 236)
    lime = (244, 240, 226, 252)
    tortoise = (32, 20, 14, 252)

    # Dyed woven-rattan hourglass chevrons at top & bottom registers
    for yc_dir, y_base in ((1, 42), (-1, 470)):
        for k in range(4):
            yy = y_base + yc_dir * k * 26
            col = indigo if k % 2 == 0 else terracotta
            hd.line([(26, yy + yc_dir * 34), (128, yy), (230, yy + yc_dir * 34)], fill=col, width=12)
            hd.line([(26, yy + yc_dir * 42), (128, yy + yc_dir * 8), (230, yy + yc_dir * 42)], fill=lime, width=3)

    # Gleaming white Tridacna giant-clam KAPKAP disc at center (cx=128, cy=256)
    cx, cy = 128, 256
    hd.ellipse([cx - 94, cy - 102, cx + 94, cy + 102], fill=(246, 244, 236, 255), outline=tortoise, width=5)
    rd.ellipse([cx - 94, cy - 102, cx + 94, cy + 102], fill=52)
    # Intricate pierced dark hawksbill TURTLE-SHELL FILIGREE sunburst over the white clam shell!
    for r_ring, w_r in ((82, 5), (62, 4), (38, 4)):
        hd.ellipse([cx - r_ring, cy - int(r_ring * 1.08), cx + r_ring, cy + int(r_ring * 1.08)], outline=tortoise, width=w_r)
    for k in range(16):
        ang = 2.0 * math.pi * k / 16.0
        ca, sa = math.cos(ang), math.sin(ang)
        # Sunburst ray triangles & frigate-bird wing cutouts
        p_in = (cx + int(22 * ca), cy + int(24 * sa))
        p_out = (cx + int(82 * ca), cy + int(88 * sa))
        hd.line([p_in, p_out], fill=tortoise, width=4 if k % 2 == 0 else 2)
        ang_l, ang_r = ang - 0.11, ang + 0.11
        tri = [
            (cx + int(82 * ca), cy + int(88 * sa)),
            (cx + int(64 * math.cos(ang_l)), cy + int(69 * math.sin(ang_l))),
            (cx + int(64 * math.cos(ang_r)), cy + int(69 * math.sin(ang_r))),
        ]
        hd.polygon(tri, fill=tortoise)
    # Central crimson Spondylus/coral & coir lashing rosette
    hd.ellipse([cx - 16, cy - 16, cx + 16, cy + 16], fill=terracotta, outline=tortoise, width=3)
    atlas.overlay_hero_art(hero_im, met_val=0.04, bump_strength=3.6, rough_pil=rgh_im)

    uv_ironwood = atlas.set_slot(0, 'wood.totem.adzed.b', tint=(0.38, 0.22, 0.14), contrast=1.2)
    uv_rattan = atlas.set_slot(1, 'straw.reed.plaited', tint=(0.82, 0.62, 0.38), contrast=1.2)
    uv_clam = atlas.set_slot(2, 'plaster.ganch.carved', tint=(0.99, 0.98, 0.94), contrast=0.70, rough_bias=-0.36)
    uv_tortoise = atlas.set_slot(3, 'armor.lamellar.horn', tint=(0.30, 0.18, 0.12), contrast=1.25, rough_bias=-0.30)
    uv_coral = atlas.set_slot(4, 'shumari/urushi-crimson-lamellar', tint=(1.08, 0.42, 0.30), contrast=1.1, rough_bias=-0.25)

    m = SculptMesh()

    # Waisted Solomon/Sumba woven-rattan & ironwood shield (0.90 m x 0.44 m)
    def waisted_islander_outline(ang, hw, hh):
        ca, sa = math.cos(ang), math.sin(ang)
        # Hourglass waisting at y ~ 0 (sa ~ 0), flaring into graceful lobes at |sa| ~ 0.62, pointed prow finials at |sa| -> 1!
        waist = 0.78 + 0.30 * math.sin(math.pi * abs(sa)) - 0.36 * (abs(sa) ** 4.5)
        z = hw * np.sign(ca) * (abs(ca) ** 0.78) * waist
        y = hh * sa
        return z, y

    def kapkap_boss_fn(z, y):
        keel = 0.010 * math.exp(-((z / 0.024) ** 2)) * (1.0 - 0.5 * (y / 0.45) ** 2)
        disc = 0.016 * math.exp(-(((z / 0.13) ** 2 + (y / 0.14) ** 2) ** 1.6))
        return keel + disc

    bnd, eval_s = add_sculpted_shield_board(
        m, waisted_islander_outline, height=0.90, width=0.44, thickness=0.018,
        camber_z=0.036, camber_y=0.014, boss_fn=kapkap_boss_fn,
        uv_front=PbrAtlas512.UV_HERO, uv_back=uv_ironwood, uv_rim=uv_rattan, n_ang=64, n_rad=7
    )
    add_shield_rear_grip(m, uv_ironwood, uv_rattan, grip_span=0.105)

    # 3D sculpted white giant-clam Kapkap disc + dark carved turtle-shell filigree sunburst on front (-X)!
    xf0 = eval_s(0.0, 0.0, True)
    sweep_curve(m, [[xf0 + 0.005, 0.0, 0.0], [xf0 - 0.011, 0.0, 0.0]], [0.128, 0.120], [0.118, 0.110], uv_clam, n_sides=28)
    # Concentric pierced turtle-shell filigree rings & 12 sunburst rays proud of the white clam disc
    add_torus_ring(m, [xf0 - 0.013, 0.0, 0.0], 0.092, 0.007, 0.004, uv_tortoise, axis='x', n_seg=28, tooth_amp=0.06, tooth_freq=12)
    add_torus_ring(m, [xf0 - 0.014, 0.0, 0.0], 0.052, 0.006, 0.004, uv_tortoise, axis='x', n_seg=24, tooth_amp=0.08, tooth_freq=8)
    for k in range(12):
        ang = 2.0 * math.pi * k / 12.0
        dy, dz = math.sin(ang), math.cos(ang)
        sweep_curve(m, [[xf0 - 0.012, 0.022 * dy, 0.020 * dz], [xf0 - 0.014, 0.095 * dy, 0.088 * dz]],
                    [0.0055, 0.0025], [0.0035, 0.0020], uv_tortoise, n_sides=6)
    # Central red-coral & coir rosette pin
    sweep_curve(m, [[xf0 - 0.010, 0.0, 0.0], [xf0 - 0.022, 0.0, 0.0]], [0.022, 0.014], [0.022, 0.014], uv_coral, n_sides=14)

    # Rattan cross-binding straps above & below the kapkap boss
    for yb in (-0.27, 0.27):
        zb_max, _ = waisted_islander_outline(math.asin(yb / 0.45), 0.22, 0.45)
        zb_max = abs(zb_max) * 0.96
        pts_b = [[eval_s(z, yb, True) - 0.003, yb, z] for z in np.linspace(-zb_max, zb_max, 11)]
        sweep_curve(m, pts_b, 0.006, 0.008, uv_rattan, n_sides=8)

    m.transform(rot_x(180))
    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_isl_kapkap_shield',
        'label': 'Islander Kapkap Sunburst Rattan Shield',
        'hand': 'L',
        'kind': 'shield',
        'glb': 'pieces/props/msh_isl_kapkap_shield.glb',
        'grip': 'fist',
        'people': 'islanders',
        'culture_label': 'Ring Sea Islanders',
        'subset': 'Islander Arms',
        'src': 'build_cultural_arms_wave_a.py',
        'low_turn': 90,
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# 2. DASRI CONFEDERACY (`dasri` / "Dasri Confederacy" / "Dasri Arms")
# ==============================================================================

# 2A. msh_dasri_nimcha_sabre (dasri, R, scimitar, 0.96 m — curved INWARD toward +Z matching msh_xanadu_shamshir!)
def build_dasri_nimcha_sabre():
    atlas = PbrAtlas512()
    # Watered Damascus steel blade with etched dark fuller & gold koftgari cartouche near forte!
    atlas.set_hero_base('shumari/shamshir-watered-steel', tint=(0.94, 0.96, 1.00), contrast=1.22, metallic=0.90,
                        rough_bias=-0.30, rough_scale=0.60, repeat_y=2.4, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 235)
    rgh_im = Image.new('L', (256, 512), 68)
    hd = ImageDraw.Draw(hero_im)
    rd = ImageDraw.Draw(rgh_im)

    # Deep watered-Damascus spine fuller (left side of hero UV = spine s=0) + bright keen +Z cutting edge (right side s=1)
    hd.rectangle([28, 36, 96, 496], fill=(44, 50, 58, 210))
    rd.rectangle([28, 36, 96, 496], fill=105)
    hd.rectangle([188, 14, 248, 500], fill=(230, 236, 244, 150))
    # Gold damascened Maghrebi/Omani cartouche & arabesque tendrils at the blade forte (bottom of hero UV)
    gold = (232, 192, 86, 248)
    hd.rounded_rectangle([38, 382, 168, 488], radius=22, outline=gold, width=4)
    hd.polygon([(103, 396), (148, 435), (103, 474), (58, 435)], outline=gold, width=3)
    for yk in range(310, 480, 34):
        hd.arc([44, yk, 88, yk + 28], start=0, end=270, fill=gold, width=3)
    atlas.overlay_hero_art(hero_im, bump_strength=2.6, met_pil=met_im, rough_pil=rgh_im)

    uv_niello = atlas.set_slot(0, 'talia/damascene-niello', tint=(1.04, 1.04, 1.08), contrast=1.22, metallic=0.86, rough_bias=-0.24)
    uv_silver = atlas.set_slot(1, 'metal.paktong.brushed', tint=(0.96, 0.98, 1.02), metallic=0.92, rough_bias=-0.34)
    uv_brass = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.14, 0.92, 0.50), metallic=0.90, rough_bias=-0.28)
    uv_turq = atlas.set_slot(3, 'tile.kashi.teal_relief', tint=(0.55, 1.12, 1.08), contrast=1.15, rough_bias=-0.32)
    uv_horn = atlas.set_slot(4, 'dasri/sadu-desert-horn', tint=(0.88, 0.78, 0.68), contrast=1.18)

    m = SculptMesh()
    # 0.96 m Moroccan/Omani nimcha sabre: y = -0.13 (hooked eared pommel) to y = +0.83 (clip-point sabre tip)
    # 1. Curved watered Damascus blade: arches into +Z (convex cutting edge at +Z, peaking z_mid ~ +0.084 at mid-blade,
    #    sweeping cleanly to tip at y=+0.83, z ~ +0.006 — matching msh_xanadu_shamshir!)
    ys_b = np.linspace(0.068, 0.830, 32)
    sp_yz, ed_yz, th_b = [], [], []
    for y in ys_b:
        t = (y - 0.068) / 0.762
        # Smooth shamshir/nimcha arch into +Z matching msh_xanadu_shamshir!
        z_ctr = 0.315 * t - 0.308 * (t ** 1.82)
        w = 0.036 * (1.0 - 0.12 * t + 0.08 * math.exp(-(((t - 0.80) / 0.12) ** 2)))
        if t > 0.86:
            kt = (t - 0.86) / 0.14
            # Crisp Moroccan nimcha clip-point meeting tip
            w *= max(0.04, (1.0 - kt ** 1.35))
        sp_yz.append((z_ctr - 0.46 * w, y))
        ed_yz.append((z_ctr + 0.54 * w, y))
        th_b.append(0.0088 * (1.0 - 0.48 * t) + 0.0014)
    add_blade_loft(m, sp_yz, ed_yz, th_b, PbrAtlas512.UV_HERO, fuller=0.28, diamond_sharp=0.04, uv_follow_station=True)

    # 2. Iconic Moroccan/Omani NIMCHA guard: central silver-niello crossblock + rectangular D-knuckle-bow (+Z) + THREE drooping quillons!
    sweep_curve(m, [[0.0, 0.048, -0.022], [0.0, 0.072, +0.024]], [0.020, 0.017], [0.014, 0.012], uv_niello, n_sides=12)
    # Angular Moroccan D-shaped knuckle-bow guarding the fingers on +Z (from guard y=0.062 out to z=+0.058 and back to pommel throat y=-0.076)
    knuckle_pts = [
        [0.0, 0.060, 0.018],
        [0.0, 0.064, 0.052],
        [0.0, 0.032, 0.058],
        [0.0, -0.025, 0.055],
        [0.0, -0.072, 0.044],
        [0.0, -0.082, 0.020],
    ]
    sweep_curve(m, knuckle_pts, [0.0075, 0.0065, 0.0065, 0.0062, 0.0058, 0.0050],
                [0.0055, 0.0050, 0.0048, 0.0046, 0.0044, 0.0040], uv_brass, n_sides=10)

    # THREE distinctive drooping Nimcha quillons (two forward-drooping side/edge quillons curving along the blade forte + one rear drooping quillon!)
    quillons = [
        [[0.0, 0.060, -0.014], [0.0, 0.078, -0.044], [0.0, 0.112, -0.052]],   # Rear upper blade-catching drooping quillon (-Z -> +Y)
        [[0.007, 0.060, -0.008], [0.012, 0.046, -0.038], [0.010, 0.022, -0.052]],  # Second rear drooping quillon (+X/-Z -> -Y)
        [[-0.007, 0.062, 0.016], [-0.010, 0.086, 0.046], [-0.006, 0.116, 0.052]],  # Third forward-drooping quillon (+Z -> +Y)
    ]
    for q_pts in quillons:
        sweep_curve(m, q_pts, [0.0068, 0.0055, 0.0042], [0.0052, 0.0045, 0.0038], uv_silver, n_sides=10)

    # 3. Silver-niello & turquoise-cabochon inlaid octagonal hilt (y = -0.082 .. +0.050) + squared hooked Nimcha pommel (-0.130 .. -0.080, hooked +Z!)
    ys_h = np.linspace(-0.082, 0.050, 10)
    sweep_curve(m, [[0.0, y, 0.005 * ((0.050 - y) / 0.132)] for y in ys_h], 0.0175, 0.0130, uv_niello, n_sides=8)
    # Hooked camel-head / squared Moroccan nimcha pommel canted toward +Z
    pom_pts = [[0.0, -0.080, 0.006], [0.0, -0.106, 0.018], [0.0, -0.130, 0.040]]
    sweep_curve(m, pom_pts, [0.019, 0.021, 0.012], [0.014, 0.015, 0.010], uv_horn, n_sides=8)
    # Cabochon turquoise & gilt-brass bosses on crossblock and pommel cheeks!
    for sx in (-1.0, 1.0):
        for yc, zc, r_t in ((0.058, 0.004, 0.009), (-0.015, 0.002, 0.007), (-0.104, 0.018, 0.008)):
            sweep_curve(m, [[sx * 0.012, yc, zc], [sx * 0.017, yc, zc]], [r_t, r_t * 0.68], [r_t, r_t * 0.68], uv_turq, n_sides=10)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_dasri_nimcha_sabre',
        'label': 'Dasri Silver-Niello Nimcha Sabre',
        'hand': 'R',
        'kind': 'scimitar',
        'glb': 'pieces/props/msh_dasri_nimcha_sabre.glb',
        'grip': 'fist',
        'people': 'dasri',
        'culture_label': 'Dasri Confederacy',
        'subset': 'Dasri Arms',
        'src': 'build_cultural_arms_wave_a.py',
        'support': [0.0, -0.10, 0.0, 0.0, -0.10, 0.0],
        'blade': [0.068, 0.83],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 2B. msh_dasri_jezail_musket (dasri, R, rifle, 1.22 m — barrel +Z, curved fishtail stock -Z, matching msh_coyoteman_trade_rifle!)
def build_dasri_jezail_musket():
    atlas = PbrAtlas512()
    # Dark desert-walnut & camel-bone stock inlaid with geometric mother-of-pearl 8-pointed stars & brass arabesques!
    atlas.set_hero_base('wood.totem.adzed', tint=(0.44, 0.24, 0.14), contrast=1.20, rough_bias=-0.12, repeat_y=2.5, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 18)
    rgh_im = Image.new('L', (256, 512), 110)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    rd = ImageDraw.Draw(rgh_im)

    pearl = (242, 246, 244, 252)
    turq = (52, 188, 182, 248)
    brass = (224, 182, 78, 248)
    ivory = (238, 228, 204, 248)
    # Ivory camel-bone buttplate trim & geometric mother-of-pearl star rosettes along the curved jezail stock!
    hd.rectangle([0, 420, 256, 512], fill=ivory)
    hd.line([(0, 420), (256, 420)], fill=brass, width=6)
    md.line([(0, 420), (256, 420)], fill=235, width=6)
    for cy_s, rad in ((110, 34), (215, 42), (325, 46), (465, 28)):
        cx_s = 128
        # 8-pointed mother-of-pearl khatam star inlay
        for rot0 in (0.0, math.pi / 4.0):
            pts = [(cx_s + rad * math.cos(rot0 + k * math.pi / 2.0), cy_s + rad * math.sin(rot0 + k * math.pi / 2.0)) for k in range(4)]
            hd.polygon(pts, fill=pearl, outline=brass)
            md.polygon(pts, outline=230)
            rd.polygon(pts, fill=38)
        hd.ellipse([cx_s - 11, cy_s - 11, cx_s + 11, cy_s + 11], fill=turq, outline=brass, width=2)
    # Brass wire border lines
    for x_b in (22, 234):
        hd.line([(x_b, 18), (x_b, 496)], fill=brass, width=4)
        md.line([(x_b, 18), (x_b, 496)], fill=230, width=4)
    atlas.overlay_hero_art(hero_im, bump_strength=3.0, met_pil=met_im, rough_pil=rgh_im)

    uv_damascus = atlas.set_slot(0, 'shumari/shamshir-watered-steel', tint=(0.86, 0.90, 0.95), contrast=1.22, metallic=0.90, rough_bias=-0.28)
    uv_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.16, 0.92, 0.48), metallic=0.92, rough_bias=-0.30)
    uv_bone = atlas.set_slot(2, 'plaster.ganch.carved', tint=(0.96, 0.92, 0.80), contrast=0.85, rough_bias=-0.18)
    uv_walnut = atlas.set_slot(3, 'wood.totem.adzed.b', tint=(0.42, 0.23, 0.14), contrast=1.18, rough_bias=-0.10)
    uv_niello = atlas.set_slot(4, 'talia/damascene-niello', tint=(1.02, 1.04, 1.08), metallic=0.88, rough_bias=-0.26)
    uv_pearl = atlas.set_slot(5, 'stone.ammolite.opalshell', tint=(0.88, 0.98, 0.96), metallic=0.25, rough_bias=-0.38)

    m = SculptMesh()
    # 1.22 m Dasri Jezail flintlock rifle in canonical `rifle` grip frame:
    #   - Trigger/wrist at [0, 0, 0]
    #   - Curved camel-bone fishtail buttstock along -Z: z = 0.0 -> -0.370, curving down to y = -0.086!
    #   - Long octagonal watered-Damascus barrel & brass-banded forestock along +Z: z = 0.0 -> +0.850 at y = +0.066!

    # 1. Iconic curved Jezail fishtail buttstock & wrist (z = -0.370 .. +0.060)
    # Build custom sculpted rings along Z so Hero UV maps cleanly across the broad side cheeks (+/-X) of the curved stock!
    zs_st = np.linspace(-0.370, 0.060, 22)
    n_ks = 16
    angs_s = np.linspace(0.0, 2.0 * math.pi, n_ks, endpoint=False)
    rings_st = np.zeros((len(zs_st), n_ks, 3), dtype=float)
    for i, z in enumerate(zs_st):
        u = min(1.0, max(0.0, (z - (-0.370)) / 0.430))  # 0 at fishtail buttplate (-0.37), 1 at lock receiver (+0.06)
        # Signature deep Afghan/Omani jezail downward curve with flared fishtail heel & toe at u=0!
        y_c = -0.048 * (1.0 - u) ** 1.35 + 0.036 * (u ** 2.2) + 0.016 * math.sin(math.pi * u)
        hy = 0.056 * ((1.0 - u) ** 1.65) + 0.021 + 0.008 * math.sin(math.pi * u)
        hx = 0.017 * (1.0 - 0.18 * u) + 0.005 * ((1.0 - u) ** 2)
        for k, a in enumerate(angs_s):
            dy = hy * math.cos(a)
            # Concave fishtail crescent notch at rear buttplate & scooped underside belly!
            if dy < 0:
                dy *= (1.18 if u < 0.25 else 0.92)
            dx = hx * math.sin(a)
            rings_st[i, k] = [dx, y_c + dy, z]
    add_loft(m, rings_st, PbrAtlas512.UV_HERO, cap0=True, cap1=True)

    # Carved camel-bone fishtail buttplate cap & mother-of-pearl cheek rosettes
    sweep_curve(m, [[0.0, -0.105, -0.366], [0.0, -0.045, -0.356], [0.0, +0.012, -0.366]],
                [0.014, 0.013, 0.014], [0.022, 0.020, 0.021], uv_bone, n_sides=12)
    for sx in (-1.0, 1.0):
        for z_in, y_in, r_in in ((-0.28, -0.032, 0.018), (-0.19, -0.012, 0.016), (-0.10, 0.008, 0.013)):
            sweep_curve(m, [[sx * 0.015, y_in, z_in], [sx * 0.021, y_in, z_in]], [r_in, r_in * 0.72], [r_in, r_in * 0.72], uv_pearl, n_sides=8)

    # 2. Full-length carved walnut forestock cradling the barrel (z = +0.050 .. +0.755, y = +0.052)
    sweep_curve(m, [[0.0, 0.052, z] for z in np.linspace(0.050, 0.755, 16)],
                [0.020 * (1.0 - 0.35 * i / 15.0) for i in range(16)],
                [0.017 * (1.0 - 0.35 * i / 15.0) for i in range(16)], uv_walnut, n_sides=12)

    # 3. Long octagonal watered-Damascus steel barrel (z = +0.020 .. +0.850 at y = +0.067) with flared blunderbuss/jezail tulip muzzle!
    zs_b = np.linspace(0.020, 0.850, 22)
    r_bar = []
    for z in zs_b:
        u = (z - 0.020) / 0.830
        flare = 0.0075 * max(0.0, (u - 0.90) / 0.10) ** 1.4
        r_bar.append(0.0155 * (1.0 - 0.24 * u) + flare)
    sweep_curve(m, [[0.0, 0.068, z] for z in zs_b], r_bar, r_bar, uv_damascus, n_sides=8)
    # Iron under-barrel ramrod (z = +0.08 .. +0.835 at y = +0.041)
    sweep_curve(m, [[0.0, 0.041, z] for z in (0.08, 0.81, 0.838)], [0.004, 0.004, 0.0065], [0.004, 0.004, 0.0065], uv_niello, n_sides=8)

    # 4. SEVEN embossed gilt-brass barrel bands clamping barrel + forestock!
    for zb in (0.11, 0.22, 0.33, 0.44, 0.55, 0.65, 0.745):
        u = (zb - 0.02) / 0.83
        ry_b = 0.024 * (1.0 - 0.24 * u)
        rx_b = 0.0185 * (1.0 - 0.24 * u)
        sweep_curve(m, [[0.0, 0.059, zb - 0.011], [0.0, 0.059, zb + 0.011]], ry_b, rx_b, uv_brass, n_sides=14)

    # 5. Miquelet/flintlock lockplate, frizzen, flash-pan & swan-neck cock on +X side + brass trigger guard around [0, 0, 0]!
    sweep_curve(m, [[0.018, 0.054, -0.025], [0.019, 0.056, 0.065]], [0.016, 0.013], [0.005, 0.005], uv_niello, n_sides=10)
    # Swan-neck flintlock hammer rising to y = +0.114
    cock_pts = [[0.022, 0.056, 0.005], [0.024, 0.082, -0.008], [0.024, 0.108, 0.012], [0.022, 0.102, 0.032]]
    sweep_curve(m, cock_pts, [0.008, 0.006, 0.007, 0.009], [0.005, 0.004, 0.004, 0.006], uv_brass, n_sides=8)
    # Frizzen & pan forward of hammer
    sweep_curve(m, [[0.023, 0.058, 0.036], [0.023, 0.098, 0.048]], [0.008, 0.006], [0.005, 0.004], uv_damascus, n_sides=8)
    # Rear peep sight & front blade sight
    sweep_curve(m, [[0.0, 0.084, 0.055], [0.0, 0.084, 0.082]], 0.007, 0.006, uv_brass, n_sides=8)
    sweep_curve(m, [[0.0, 0.082, 0.815], [0.0, 0.092, 0.830]], [0.005, 0.002], [0.003, 0.0015], uv_brass, n_sides=6)
    # Ornate gilt-brass trigger guard & curved trigger at [0, 0, 0]
    tg_pts = [[0.0, 0.022, -0.048], [0.0, -0.028, -0.022], [0.0, -0.032, 0.018], [0.0, 0.026, 0.042]]
    sweep_curve(m, tg_pts, 0.0055, 0.0065, uv_brass, n_sides=8)
    sweep_curve(m, [[0.0, 0.020, 0.006], [0.0, -0.014, -0.004]], [0.0045, 0.0025], [0.003, 0.002], uv_silver if 'uv_silver' in locals() else uv_niello, n_sides=6)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_dasri_jezail_musket',
        'label': 'Dasri Pearl-Inlaid Jezail Flintlock Musket',
        'hand': 'R',
        'kind': 'rifle',
        'glb': 'pieces/props/msh_dasri_jezail_musket.glb',
        'grip': 'trigger',
        'people': 'dasri',
        'culture_label': 'Dasri Confederacy',
        'subset': 'Dasri Arms',
        'src': 'build_cultural_arms_wave_a.py',
        'support': [0.0, 0.06, 0.16, 0.0, 0.06, 0.44],
        'stock': [0.0, 0.0, -0.08, 0.0, 0.0, -0.37, 0.045, 0.02, 0.06],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 2C. msh_dasri_oryx_buckler (dasri, L, shield, 0.76 m x 0.76 m)
def build_dasri_oryx_buckler():
    atlas = PbrAtlas512()
    # Domed boiled-oryx-hide daraq round buckler with crimson/indigo sadu geometric border & repousse brass stars!
    atlas.set_hero_base('leather.cuir_bouilli', tint=(0.86, 0.56, 0.34), contrast=1.22, rough_bias=-0.10, repeat_y=2.0, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 8)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)

    crimson = (182, 34, 42, 244)
    indigo = (24, 38, 82, 244)
    ivory = (242, 234, 212, 248)
    copper = (208, 118, 66, 252)
    brass = (232, 192, 78, 252)
    cx, cy = 128, 256
    # Note: UV_HERO maps z in [-W/2..+W/2] to x in [0..256] (radius 118 px) and y in [-H/2..+H/2] to y in [0..512] (radius 236 px)!
    # Draw circular rings in UV space using rx=R, ry=2*R so they map to true circles on the 1:1 round buckler!
    def uv_elli(r_px):
        return [cx - r_px, cy - 2 * r_px, cx + r_px, cy + 2 * r_px]

    # Scalloped copper outer rim + crimson/indigo/ivory Sadu geometric woven border!
    hd.ellipse(uv_elli(120), outline=copper, width=10)
    md.ellipse(uv_elli(120), outline=235, width=10)
    hd.ellipse(uv_elli(109), outline=crimson, width=12)
    hd.ellipse(uv_elli(98), outline=indigo, width=9)
    # Sadu sawtooth triangles around border ring
    for k in range(28):
        a0 = 2.0 * math.pi * k / 28.0
        a1 = 2.0 * math.pi * (k + 0.5) / 28.0
        a2 = 2.0 * math.pi * (k + 1.0) / 28.0
        tri = [
            (cx + 112 * math.cos(a0), cy + 224 * math.sin(a0)),
            (cx + 94 * math.cos(a1), cy + 188 * math.sin(a1)),
            (cx + 112 * math.cos(a2), cy + 224 * math.sin(a2)),
        ]
        hd.polygon(tri, fill=ivory if k % 2 == 0 else crimson)
    # Embossed tooled-leather concentric rosette & 8-pointed star grooves in center
    hd.ellipse(uv_elli(78), outline=(92, 44, 22, 215), width=4)
    hd.ellipse(uv_elli(42), fill=brass, outline=copper, width=5)
    md.ellipse(uv_elli(42), fill=235)
    atlas.overlay_hero_art(hero_im, rough_val=0.42, bump_strength=3.5, met_pil=met_im)

    uv_hide_back = atlas.set_slot(0, 'dasri/sadu-desert-horn', tint=(0.95, 0.86, 0.76), contrast=1.18)
    uv_copper = atlas.set_slot(1, 'dalab/cahokia-copper-repousse', tint=(1.12, 0.78, 0.56), metallic=0.90, rough_bias=-0.26)
    uv_brass = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.16, 0.94, 0.50), metallic=0.92, rough_bias=-0.30)
    uv_turq = atlas.set_slot(3, 'tile.kashi.teal_relief', tint=(0.52, 1.14, 1.10), contrast=1.15, rough_bias=-0.32)
    uv_sadu = atlas.set_slot(4, 'coyote/turquoise-runner-weave', tint=(1.08, 0.72, 0.68), contrast=1.2)

    m = SculptMesh()

    def scalloped_round_outline(ang, hw, hh):
        # Round daraq buckler with 16 subtle scalloped copper rim lobes!
        scallop = 1.0 + 0.018 * math.cos(16.0 * ang)
        return hw * math.cos(ang) * scallop, hh * math.sin(ang) * scallop

    def daraq_boss_fn(z, y):
        r = math.sqrt(z * z + y * y) / 0.38
        # Deep domed boiled-hide profile + central raised umbo + concentric embossed leather ring!
        dome = 0.032 * max(0.0, 1.0 - r * r) ** 0.85
        ring_rib = 0.005 * math.exp(-(((r - 0.64) / 0.05) ** 2))
        umbo = 0.020 * math.exp(-((r / 0.24) ** 2))
        return dome + ring_rib + umbo

    bnd, eval_s = add_sculpted_shield_board(
        m, scalloped_round_outline, height=0.76, width=0.76, thickness=0.016,
        camber_z=0.034, camber_y=0.034, boss_fn=daraq_boss_fn,
        uv_front=PbrAtlas512.UV_HERO, uv_back=uv_hide_back, uv_rim=uv_copper, n_ang=64, n_rad=7
    )
    add_shield_rear_grip(m, uv_copper, uv_sadu, grip_span=0.105)

    # Scalloped hammered copper outer bezel torus + 16 copper rim rivets!
    add_torus_ring(m, [-0.022, 0.0, 0.0], 0.376, 0.011, 0.012, uv_copper, axis='x', n_seg=48, tooth_amp=0.02, tooth_freq=16)
    for k_idx in range(0, 64, 4):
        zc, yc = bnd[k_idx] * 0.92
        xf = eval_s(zc, yc, True)
        sweep_curve(m, [[xf + 0.003, yc, zc], [xf - 0.008, yc, zc]], [0.010, 0.006], [0.010, 0.006], uv_copper, n_sides=8)

    # Central domed gilt-brass star umbo + FOUR repousse brass 8-pointed star bosses with turquoise centers!
    xf0 = eval_s(0.0, 0.0, True)
    sweep_curve(m, [[xf0 + 0.008, 0.0, 0.0], [xf0 - 0.014, 0.0, 0.0], [xf0 - 0.026, 0.0, 0.0]],
                [0.088, 0.056, 0.010], [0.088, 0.056, 0.010], uv_brass, n_sides=16, flute_amp=0.08, flute_freq=8)
    for sy in (-0.142, 0.142):
        for sz in (-0.142, 0.142):
            xf = eval_s(sz, sy, True)
            # 8-pointed repousse brass star boss!
            sweep_curve(m, [[xf + 0.006, sy, sz], [xf - 0.012, sy, sz]],
                        [0.048, 0.032], [0.048, 0.032], uv_brass, n_sides=16, flute_amp=0.18, flute_freq=8)
            sweep_curve(m, [[xf - 0.009, sy, sz], [xf - 0.019, sy, sz]],
                        [0.018, 0.011], [0.018, 0.011], uv_turq, n_sides=12)

    m.transform(rot_x(180))
    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_dasri_oryx_buckler',
        'label': 'Dasri Boiled-Oryx & Sadu Round Buckler',
        'hand': 'L',
        'kind': 'shield',
        'glb': 'pieces/props/msh_dasri_oryx_buckler.glb',
        'grip': 'fist',
        'people': 'dasri',
        'culture_label': 'Dasri Confederacy',
        'subset': 'Dasri Arms',
        'src': 'build_cultural_arms_wave_a.py',
        'low_turn': 90,
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# 3. ORDER OF HISTORIANS (`historians` / "Order of Historians" / "Longsong Monastic Arms")
# ==============================================================================

# 3A. msh_hist_procrastinator_staff (historians, R, spear, 1.92 m, WITH Tassel_0 -> Tassel_0_tip!)
def build_hist_procrastinator_staff():
    atlas = PbrAtlas512()
    # Etched gilt-brass Procrastinator chronometer vernier scale & Longsong lotus-brocade shaft canvas!
    atlas.set_hero_base('historians/procrastinator-bronze-etched', tint=(1.12, 0.96, 0.64), contrast=1.20,
                        metallic=0.88, rough_bias=-0.26, repeat_y=2.5, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    maroon = (118, 22, 28, 235)
    gold = (242, 206, 98, 250)
    # Degree graduation ticks & maroon enamel inlaid chronometer bands
    for yk in range(36, 480, 64):
        hd.rectangle([0, yk, 256, yk + 22], fill=maroon)
        hd.line([(0, yk), (256, yk)], fill=gold, width=3)
        hd.line([(0, yk + 22), (256, yk + 22)], fill=gold, width=3)
        for xk in range(12, 250, 16):
            hd.line([(xk, yk + 4), (xk, yk + 18)], fill=gold, width=2)
    atlas.overlay_hero_art(hero_im, met_val=0.82, rough_val=0.28, bump_strength=2.8)

    uv_walnut = atlas.set_slot(0, 'wood.totem.adzed.b', tint=(0.42, 0.24, 0.15), contrast=1.18, rough_bias=-0.16)
    uv_gilt = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.18, 0.96, 0.52), metallic=0.92, rough_bias=-0.32)
    uv_brocade = atlas.set_slot(2, 'historians/longsong-mandala-brocade', tint=(1.06, 0.98, 0.90), contrast=1.2)
    uv_saffron = atlas.set_slot(3, 'historians/saffron-kesa-patchwork', tint=(1.12, 0.94, 0.42), contrast=1.18)
    uv_maroon = atlas.set_slot(4, 'shumari/urushi-crimson-lamellar', tint=(0.88, 0.24, 0.24), contrast=1.15, rough_bias=-0.28)
    uv_amber = atlas.set_slot(5, 'stone.ammolite.opalshell', tint=(1.15, 0.82, 0.30), contrast=1.15, rough_bias=-0.36)

    m = SculptMesh()
    # 1.92 m Longsong Monastic Procrastinator Chronometer Staff: y = -0.67 (pendulum butt ferrule) to y = +1.25 (lotus spire)!
    # 1. Weighted octagonal gilt-brass butt ferrule (-0.67 .. -0.52) + polished dark walnut shaft (-0.52 .. +0.76)
    sweep_curve(m, [[0.0, y, 0.0] for y in (-0.67, -0.62, -0.57, -0.52)],
                [0.004, 0.022, 0.024, 0.017], [0.004, 0.022, 0.024, 0.017], uv_gilt, n_sides=8)
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.52, 0.76, 18)], 0.0160, 0.0160, uv_walnut, n_sides=14)
    # Mandala-brocade silk grip wrap (-0.08..+0.14) & etched Procrastinator vernier brass sleeves
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.08, 0.14, 7)], 0.0178, 0.0178, uv_brocade, n_sides=14)
    for yb in (-0.28, 0.36, 0.58):
        sweep_curve(m, [[0.0, yb - 0.028, 0.0], [0.0, yb + 0.028, 0.0]], 0.0195, 0.0195, PbrAtlas512.UV_HERO, n_sides=14)

    # 2. Sculpted gilt-brass lotus-calyx capital & outrigger scroll bracket (y = +0.75 .. +0.865)
    sweep_curve(m, [[0.0, y, 0.0] for y in (0.75, 0.785, 0.825, 0.865)],
                [0.018, 0.036, 0.044, 0.024], [0.018, 0.036, 0.044, 0.024], uv_gilt, n_sides=16, flute_amp=0.10, flute_freq=8)
    # Tassel suspension scroll arm projecting to +Z = +0.052 at y = 0.805
    sweep_curve(m, [[0.0, 0.805, 0.028], [0.0, 0.812, 0.054], [0.0, 0.796, 0.056]], [0.009, 0.007, 0.006], [0.007, 0.006, 0.005], uv_gilt, n_sides=8)

    # 3. THREE-RING CONCENTRIC PROCRASTINATOR ASTROLABE / ESCAPEMENT GEAR WHEEL (centered at y = +1.025, r_outer = 0.132)!
    cy_w = 1.025
    # Ring 1 (Outer): Graduated gilt-brass meridian ring in (Z, Y) with 12 external gear/lotus lugs
    add_torus_ring(m, [0.0, cy_w, 0.0], 0.132, 0.011, 0.009, PbrAtlas512.UV_HERO, axis='x', n_seg=36, tooth_amp=0.08, tooth_freq=12)
    # Ring 2 (Middle): Toothed bronze horological ESCAPEMENT GEAR WHEEL tilted 24 deg in 3D!
    add_torus_ring(m, [0.0, cy_w, 0.0], 0.094, 0.010, 0.008, uv_gilt, axis='x', n_seg=36, tooth_amp=0.14, tooth_freq=16, tilt_y_deg=24.0)
    # Ring 3 (Inner): Counter-tilted maroon-enamel & brass balance-wheel gimbal (-24 deg) + 6 radial chronometer spokes!
    add_torus_ring(m, [0.0, cy_w, 0.0], 0.056, 0.008, 0.007, uv_maroon, axis='x', n_seg=28, tooth_amp=0.06, tooth_freq=8, tilt_y_deg=-24.0)
    for k in range(6):
        ang = 2.0 * math.pi * k / 6.0
        dy, dz = math.sin(ang), math.cos(ang)
        sweep_curve(m, [[0.0, cy_w + 0.018 * dy, 0.018 * dz], [0.0, cy_w + 0.128 * dy, 0.128 * dz]],
                    0.0048, 0.0048, uv_gilt, n_sides=8)
    # Central glowing amber-chronometer jewel hub + lotus finial spire (y = +1.155 .. +1.250)
    sweep_curve(m, [[-0.022, cy_w, 0.0], [0.0, cy_w, 0.0], [0.022, cy_w, 0.0]], [0.012, 0.026, 0.012], [0.012, 0.026, 0.012], uv_amber, n_sides=14)
    sweep_curve(m, [[0.0, y, 0.0] for y in (1.155, 1.185, 1.218, 1.250)],
                [0.020, 0.024, 0.011, 0.002], [0.020, 0.024, 0.011, 0.002], uv_gilt, n_sides=12)

    # 4. Dynamic 3-node Tassel_0 -> Tassel_0_tip: saffron-and-maroon silk endless prayer-knot tassel!
    l1, l2 = 0.135, 0.205
    m_t1 = SculptMesh()
    sweep_curve(m_t1, [[0.0, 0.0, z] for z in np.linspace(-0.004, l1 + 0.004, 8)], 0.0065, 0.0065, uv_maroon, n_sides=10)
    # Openwork saffron-and-gold Buddhist/Longsong endless prayer-knot (shrivatsa) diamond plaque at z = 0.035..0.115!
    add_torus_ring(m_t1, [0.0, 0.0, 0.075], 0.028, 0.0065, 0.0055, uv_saffron, axis='x', n_seg=16, tooth_amp=0.14, tooth_freq=4)
    sweep_curve(m_t1, [[0.0, 0.0, l1 - 0.016], [0.0, 0.0, l1 + 0.005]], [0.012, 0.010], [0.012, 0.010], uv_gilt, n_sides=10)

    m_t2 = SculptMesh()
    # Gilt-bronze lotus bell cap + rich full saffron & maroon silk tassel skirt (z = 0 .. l2=0.205)
    sweep_curve(m_t2, [[0.0, 0.0, -0.003], [0.0, 0.0, 0.028], [0.0, 0.0, 0.048]], [0.011, 0.024, 0.022], [0.011, 0.024, 0.022], uv_gilt, n_sides=14)
    # Full layered saffron & maroon silk cord skirt
    zs_sk = np.linspace(0.042, l2, 12)
    r_sk = [0.020 + 0.010 * math.sin(math.pi * (z - 0.042) / (l2 - 0.042)) for z in zs_sk]
    sweep_curve(m_t2, [[0.0, 0.0, z] for z in zs_sk], r_sk, r_sk, uv_saffron, n_sides=16, flute_amp=0.12, flute_freq=10)
    for k in range(6):
        ang = 2.0 * math.pi * k / 6.0
        dx, dy = math.cos(ang), math.sin(ang)
        sweep_curve(m_t2, [[0.014 * dx, 0.014 * dy, 0.048], [0.024 * dx, 0.024 * dy, l2 * 0.96]],
                    [0.0055, 0.0025], [0.0055, 0.0025], uv_maroon, n_sides=8)

    P, N, UV, T = m.finalize()
    tassel_spec = {
        'translation': [0.006, 0.796, 0.054],
        'l1': l1,
        'l2': l2,
        'seg1': m_t1.finalize(),
        'seg2': m_t2.finalize(),
    }
    entry = {
        'id': 'msh_hist_procrastinator_staff',
        'label': 'Historian Procrastinator Chronometer Staff',
        'hand': 'R',
        'kind': 'spear',
        'glb': 'pieces/props/msh_hist_procrastinator_staff.glb',
        'grip': 'fist',
        'people': 'historians',
        'culture_label': 'Order of Historians',
        'subset': 'Longsong Monastic Arms',
        'src': 'build_cultural_arms_wave_a.py',
        'support': [0.0, 0.25, 0.0, 0.0, 0.70, 0.0],
        'blade': [0.80, 1.25],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, tassel_spec


# 3B. msh_hist_ink_hook_sword (historians, R, sword, 0.92 m)
def build_hist_ink_hook_sword():
    atlas = PbrAtlas512()
    # Blued spring-steel blade hero canvas with bright honed silver bevels & gilt-bronze Longsong lotus scrollwork!
    atlas.set_hero_base('metal.steel.hammered', tint=(0.24, 0.34, 0.54), contrast=1.22, metallic=0.90,
                        rough_bias=-0.30, rough_scale=0.58, repeat_y=2.2, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 238)
    rgh_im = Image.new('L', (256, 512), 62)
    hd = ImageDraw.Draw(hero_im)

    silver = (224, 232, 244, 225)
    gold = (232, 194, 88, 248)
    # Bright ground silver edges along spine/outer-hook (s=0 -> left) and front cutting edge (s=1 -> right)
    hd.rectangle([0, 0, 44, 512], fill=silver)
    hd.rectangle([212, 0, 256, 512], fill=silver)
    # Gold damascened Longsong monastic lotus & chronicle-scroll vine down the deep ink-blued central flat!
    hd.line([(128, 28), (128, 488)], fill=gold, width=4)
    for yk in range(52, 468, 48):
        hd.arc([94, yk, 162, yk + 38], start=20, end=230, fill=gold, width=3)
        hd.arc([94, yk + 12, 162, yk + 46], start=200, end=50, fill=gold, width=3)
        hd.ellipse([118, yk + 16, 138, yk + 32], outline=gold, width=2)
    atlas.overlay_hero_art(hero_im, bump_strength=2.6, met_pil=met_im, rough_pil=rgh_im)

    uv_gilt = atlas.set_slot(0, 'historians/procrastinator-bronze-etched', tint=(1.15, 0.95, 0.56), metallic=0.90, rough_bias=-0.28)
    uv_maroon = atlas.set_slot(1, 'historians/longsong-mandala-brocade', tint=(1.05, 0.90, 0.85), contrast=1.2)
    uv_blued = atlas.set_slot(2, 'metal.steel.hammered', tint=(0.26, 0.36, 0.58), metallic=0.90, rough_bias=-0.28)
    uv_silver = atlas.set_slot(3, 'metal.paktong.brushed', tint=(0.95, 0.97, 1.02), metallic=0.94, rough_bias=-0.35)

    m = SculptMesh()
    # 0.92 m Monastic Ink-Blued Hook Sword (Shuang Gou): y = -0.17 (dagger pommel-spike) to y = +0.75 (hooked gou crest)!
    # 1. Straight shaft blade (+0.075 .. +0.575) seamlessly curving into the classic shepherd's-crook HOOKED TIP (+0.575 .. +0.750 -> curling to +Z = +0.112)!
    n_sh = 18
    n_hk = 22
    sp_yz, ed_yz, th_g = [], [], []
    # Straight section: y from 0.075 to 0.585, centered at z = 0, width = 0.036
    for y in np.linspace(0.075, 0.585, n_sh, endpoint=False):
        sp_yz.append((-0.018, y))
        ed_yz.append((+0.018, y))
        th_g.append(0.0085)
    # Shepherd's-crook hook section: center of curvature at (z_c = +0.050, y_c = +0.680), radius R = 0.050!
    # Angle phi sweeps from pi (z=0, y=0.68, tangent +Y) -> pi/2 (z=+0.050, y=0.730, apex y_outer=0.750!) -> -0.35 rad (curling inward to z=+0.097, y=0.663!)
    phis = np.linspace(math.pi, -0.42, n_hk)
    zc_h, yc_h, r_h = 0.052, 0.682, 0.052
    # Blend smoothly from y=0.585 to hook entry at y=0.682
    for idx_h, phi in enumerate(phis):
        u_h = idx_h / (n_hk - 1)
        hw = 0.018 * (1.0 - 0.68 * (u_h ** 1.6)) + 0.0015
        # Radial vector points OUTWARD from hook center: at phi=pi it points -Z (matching spine!), at phi=pi/2 it points +Y!
        rz_d = -math.cos(phi)  # Wait: cos(pi)=-1 -> we want center + r_h*cos(phi): at phi=pi, z = 0.052 - 0.052 = 0.0!
        cz = zc_h + r_h * math.cos(phi)
        cy = yc_h + r_h * math.sin(phi)
        if idx_h < 4:
            # Smooth transition from y=0.585..0.682
            cy = 0.585 + (cy - 0.585) * ((idx_h + 1) / 4.0)
        # Outward normal of the hook circle is (cos(phi), sin(phi)): at phi=pi that's (-1, 0) = -Z (spine)!
        oz, oy = math.cos(phi), math.sin(phi)
        sp_yz.append((cz + hw * oz, cy + hw * oy))
        ed_yz.append((cz - hw * oz, cy - hw * oy))
        th_g.append(0.0082 * (1.0 - 0.55 * u_h) + 0.0014)
    add_blade_loft(m, sp_yz, ed_yz, th_g, PbrAtlas512.UV_HERO, fuller=0.20, diamond_sharp=0.35, uv_follow_station=True)

    # 2. Sharpened CRESCENT-MOON KNUCKLE-GUARD (*yue*) on +Z side (y = -0.090 .. +0.115, arching out to z = +0.096)!
    cres_angs = np.linspace(-0.46 * math.pi, 0.46 * math.pi, 22)
    sp_c, ed_c, th_c = [], [], []
    for a in cres_angs:
        u = abs(a) / (0.46 * math.pi)
        yc = 0.012 + 0.112 * math.sin(a)
        zc = 0.022 + 0.068 * math.cos(a)
        hw_c = 0.017 * (1.0 - 0.72 * (u ** 1.5)) + 0.002
        sp_c.append((zc - hw_c * 0.55, yc))
        ed_c.append((zc + hw_c * 0.95, yc))  # Outer +Z edge of crescent is razor-sharp silver!
        th_c.append(0.0075 * (1.0 - 0.45 * u) + 0.0015)
    add_blade_loft(m, sp_c, ed_c, th_c, PbrAtlas512.UV_HERO, fuller=0.14, diamond_sharp=0.30, uv_follow_station=True)

    # Gilt-bronze lotus struts connecting the crescent guard cleanly to upper & lower hilt collars!
    for yc_s, zc_s in ((0.068, 0.062), (-0.052, 0.058)):
        sweep_curve(m, [[0.0, yc_s, 0.0], [0.0, yc_s, zc_s]], [0.013, 0.010], [0.011, 0.008], uv_gilt, n_sides=10)
    # Rear -Z lotus quillon bud at y = 0.072 for deflecting enemy blades
    sweep_curve(m, [[0.0, 0.068, -0.008], [0.0, 0.082, -0.044], [0.0, 0.102, -0.052]], [0.011, 0.008, 0.005], [0.009, 0.007, 0.005], uv_gilt, n_sides=10)

    # 3. Maroon mandala-silk grip (y = -0.062 .. +0.066) + gilt-bronze lotus collars
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.062, 0.066, 10)], 0.0165, 0.0135, uv_maroon, n_sides=14, flute_amp=0.05, flute_freq=8)
    for yc_col in (-0.064, 0.068):
        sweep_curve(m, [[0.0, yc_col - 0.010, 0.0], [0.0, yc_col + 0.010, 0.0]], 0.020, 0.016, uv_gilt, n_sides=14, flute_amp=0.08, flute_freq=8)

    # 4. Blued-steel DAGGER POMMEL-SPIKE (*zuan*) extending along -Y from y = -0.072 down to y = -0.170!
    ys_ps = np.linspace(-0.072, -0.170, 12)
    sp_p, ed_p, th_p = [], [], []
    for y in ys_ps:
        u = min(1.0, max(0.0, (-0.072 - y) / 0.098))
        hw = 0.022 * ((1.0 - u) ** 0.78) + 0.001
        sp_p.append((-hw, y))
        ed_p.append((+hw, y))
        th_p.append(0.010 * (1.0 - 0.80 * u) + 0.0012)
    add_blade_loft(m, sp_p, ed_p, th_p, uv_silver, fuller=0.10, diamond_sharp=0.45, uv_follow_station=True)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_hist_ink_hook_sword',
        'label': 'Historian Blued-Steel Monastic Hook-Sword',
        'hand': 'R',
        'kind': 'sword',
        'glb': 'pieces/props/msh_hist_ink_hook_sword.glb',
        'grip': 'fist',
        'people': 'historians',
        'culture_label': 'Order of Historians',
        'subset': 'Longsong Monastic Arms',
        'src': 'build_cultural_arms_wave_a.py',
        'support': [0.0, -0.10, 0.0, 0.0, -0.10, 0.0],
        'blade': [0.08, 0.75],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 3C. msh_hist_mandala_buckler (historians, L, shield, 0.78 m x 0.78 m)
def build_hist_mandala_buckler():
    atlas = PbrAtlas512()
    # Deep maroon monastic lacquer ground with hammered gilt-bronze 12-spoke Dharma & horological gear-wheel mandala!
    atlas.set_hero_base('shumari/urushi-crimson-lamellar', tint=(0.82, 0.24, 0.24), contrast=1.16, rough_bias=-0.26, repeat_y=2.0, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 12)
    rgh_im = Image.new('L', (256, 512), 75)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    rd = ImageDraw.Draw(rgh_im)

    gold = (234, 194, 82, 252)
    bronze = (182, 134, 56, 248)
    saffron = (238, 152, 38, 242)
    ink = (22, 26, 40, 245)
    cx, cy = 128, 256

    def uv_elli(r_px):
        return [cx - r_px, cy - 2 * r_px, cx + r_px, cy + 2 * r_px]

    # Outer gilt-bronze horological degree ring & 16 lotus petals!
    hd.ellipse(uv_elli(120), outline=gold, width=10)
    md.ellipse(uv_elli(120), outline=240, width=10)
    for k in range(16):
        a0 = 2.0 * math.pi * k / 16.0
        a1 = 2.0 * math.pi * (k + 0.5) / 16.0
        a2 = 2.0 * math.pi * (k + 1.0) / 16.0
        petal = [
            (cx + 82 * math.cos(a0), cy + 164 * math.sin(a0)),
            (cx + 108 * math.cos(a1), cy + 216 * math.sin(a1)),
            (cx + 82 * math.cos(a2), cy + 164 * math.sin(a2)),
        ]
        hd.polygon(petal, fill=saffron if k % 2 == 0 else bronze, outline=gold)
        md.polygon(petal, fill=160 if k % 2 == 0 else 225)
    # 12-spoke Dharma / escapement gear-wheel ring & spokes
    hd.ellipse(uv_elli(82), outline=gold, width=7)
    md.ellipse(uv_elli(82), outline=240, width=7)
    hd.ellipse(uv_elli(52), outline=gold, width=6)
    md.ellipse(uv_elli(52), outline=240, width=6)
    for k in range(12):
        a = 2.0 * math.pi * k / 12.0
        p0 = (cx + 28 * math.cos(a), cy + 56 * math.sin(a))
        p1 = (cx + 82 * math.cos(a), cy + 164 * math.sin(a))
        hd.line([p0, p1], fill=gold, width=5)
        md.line([p0, p1], fill=240, width=5)
        rd.line([p0, p1], fill=55, width=5)
    hd.ellipse(uv_elli(32), fill=gold, outline=ink, width=4)
    md.ellipse(uv_elli(32), fill=245)
    atlas.overlay_hero_art(hero_im, bump_strength=3.6, met_pil=met_im, rough_pil=rgh_im)

    uv_lacquer_back = atlas.set_slot(0, 'armor.lamellar.urushi', tint=(0.76, 0.22, 0.20), contrast=1.18, rough_bias=-0.22)
    uv_gilt = atlas.set_slot(1, 'historians/procrastinator-bronze-etched', tint=(1.18, 0.98, 0.56), metallic=0.92, rough_bias=-0.30)
    uv_bronze = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.08, 0.84, 0.46), metallic=0.90, rough_bias=-0.26)
    uv_brocade = atlas.set_slot(3, 'historians/longsong-mandala-brocade', tint=(1.04, 0.96, 0.88), contrast=1.2)

    m = SculptMesh()

    def round_mandala_outline(ang, hw, hh):
        return hw * math.cos(ang), hh * math.sin(ang)

    def mandala_boss_fn(z, y):
        r = math.sqrt(z * z + y * y) / 0.39
        dome = 0.024 * max(0.0, 1.0 - r * r) ** 0.85
        r1 = 0.007 * math.exp(-(((r - 0.66) / 0.045) ** 2))
        r2 = 0.007 * math.exp(-(((r - 0.42) / 0.045) ** 2))
        umbo = 0.022 * math.exp(-((r / 0.22) ** 2))
        return dome + r1 + r2 + umbo

    bnd, eval_s = add_sculpted_shield_board(
        m, round_mandala_outline, height=0.78, width=0.78, thickness=0.017,
        camber_z=0.030, camber_y=0.030, boss_fn=mandala_boss_fn,
        uv_front=PbrAtlas512.UV_HERO, uv_back=uv_lacquer_back, uv_rim=uv_gilt, n_ang=64, n_rad=7
    )
    add_shield_rear_grip(m, uv_bronze, uv_brocade, grip_span=0.11)

    # 3D sculpted 12-spoke Dharma & horological gear-wheel mandala relief on front (-X)!
    add_torus_ring(m, [-0.028, 0.0, 0.0], 0.384, 0.012, 0.013, uv_gilt, axis='x', n_seg=48, tooth_amp=0.025, tooth_freq=24)
    xf_mid = eval_s(0.24, 0.0, True)
    add_torus_ring(m, [xf_mid - 0.005, 0.0, 0.0], 0.245, 0.010, 0.008, uv_gilt, axis='x', n_seg=48, tooth_amp=0.07, tooth_freq=24)
    for k in range(12):
        ang = 2.0 * math.pi * k / 12.0
        dy, dz = math.sin(ang), math.cos(ang)
        pts_sp = []
        for rad in (0.065, 0.155, 0.245):
            zc, yc = rad * dz, rad * dy
            pts_sp.append([eval_s(zc, yc, True) - 0.006, yc, zc])
        sweep_curve(m, pts_sp, [0.009, 0.011, 0.008], [0.007, 0.008, 0.006], uv_gilt, n_sides=8)
        # Outer Dharma-wheel finial knob beyond gear ring
        z_f, y_f = 0.285 * dz, 0.285 * dy
        xf_f = eval_s(z_f, y_f, True)
        sweep_curve(m, [[xf_f + 0.003, y_f, z_f], [xf_f - 0.010, y_f, z_f]], [0.011, 0.006], [0.011, 0.006], uv_bronze, n_sides=8)

    # Central multi-tiered gilt-bronze lotus & chronometer boss
    xf0 = eval_s(0.0, 0.0, True)
    sweep_curve(m, [[xf0 + 0.008, 0.0, 0.0], [xf0 - 0.012, 0.0, 0.0], [xf0 - 0.026, 0.0, 0.0], [xf0 - 0.036, 0.0, 0.0]],
                [0.082, 0.062, 0.032, 0.008], [0.082, 0.062, 0.032, 0.008], uv_gilt, n_sides=20, flute_amp=0.08, flute_freq=12)

    m.transform(rot_x(180))
    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_hist_mandala_buckler',
        'label': 'Historian Dharma-Gear Mandala Buckler',
        'hand': 'L',
        'kind': 'shield',
        'glb': 'pieces/props/msh_hist_mandala_buckler.glb',
        'grip': 'fist',
        'people': 'historians',
        'culture_label': 'Order of Historians',
        'subset': 'Longsong Monastic Arms',
        'src': 'build_cultural_arms_wave_a.py',
        'low_turn': 90,
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# 4. JIMJAM (`jimjam` / "Jimjam" / "Jimjam Concordance Arms")
# ==============================================================================

# 4A. msh_jimjam_katar_dagger (jimjam, R, dagger, 0.54 m)
def build_jimjam_katar_dagger():
    atlas = PbrAtlas512()
    # Broad watered-wootz katar blade with converging triple fullers & gold koftgari horological peacock vines!
    atlas.set_hero_base('shumari/shamshir-watered-steel', tint=(0.86, 0.90, 0.96), contrast=1.24, metallic=0.90,
                        rough_bias=-0.28, rough_scale=0.62, repeat_y=2.0, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 236)
    rgh_im = Image.new('L', (256, 512), 68)
    hd = ImageDraw.Draw(hero_im)
    rd = ImageDraw.Draw(rgh_im)

    gold = (238, 198, 84, 252)
    teal = (36, 168, 162, 245)
    dark_fuller = (38, 44, 52, 225)
    # Converging dark watered-wootz blood fullers + central reinforced armor-piercing rib!
    hd.polygon([(66, 420), (108, 420), (124, 96)], fill=dark_fuller)
    hd.polygon([(148, 420), (190, 420), (132, 96)], fill=dark_fuller)
    rd.polygon([(66, 420), (108, 420), (124, 96)], fill=115)
    rd.polygon([(148, 420), (190, 420), (132, 96)], fill=115)
    # Gold koftgari peacock-and-gear arch at the blade ricasso base (y ~ 360..505)
    hd.polygon([(24, 504), (128, 352), (232, 504)], fill=(46, 52, 62, 240), outline=gold, width=5)
    hd.ellipse([96, 418, 160, 482], outline=gold, width=4)
    hd.ellipse([112, 434, 144, 466], fill=teal, outline=gold, width=3)
    for k in range(8):
        a = 2.0 * math.pi * k / 8.0
        hd.line([(128 + 18 * math.cos(a), 450 + 18 * math.sin(a)), (128 + 36 * math.cos(a), 450 + 36 * math.sin(a))], fill=gold, width=3)
    atlas.overlay_hero_art(hero_im, bump_strength=3.0, met_pil=met_im, rough_pil=rgh_im)

    uv_koftgari = atlas.set_slot(0, 'xanadu/chahar-aina-damascened', tint=(1.08, 1.02, 0.88), contrast=1.22, metallic=0.88, rough_bias=-0.26)
    uv_gold = atlas.set_slot(1, 'jimjam/three-wheels-zari', tint=(1.12, 0.98, 0.62), contrast=1.2, metallic=0.88, rough_bias=-0.28)
    uv_teal = atlas.set_slot(2, 'roof.tile.zsolnay.teal', tint=(0.75, 1.08, 1.05), contrast=1.15, rough_bias=-0.35)
    uv_steel = atlas.set_slot(3, 'metal.paktong.brushed', tint=(0.92, 0.95, 1.00), metallic=0.92, rough_bias=-0.34)

    m = SculptMesh()
    # 0.54 m Rajput/Mughal transverse H-frame Katar punch-dagger:
    #   - Parallel side-guard bars straddling forearm along -Y (y = -0.180 .. +0.068 at z = +-0.046)
    #   - Twin baluster/horological-gear cross-grips at [0, 0, 0] (y = -0.017 and y = +0.017 spanning z = -0.045 .. +0.045)
    #   - Broad fullered wootz triangular armor-piercing blade along +Y (y = +0.058 .. +0.360 -> total span = 0.540 m!)

    # 1. Broad fullered wootz triangular blade with swollen armor-piercing tip (y = +0.058 .. +0.360)
    ys_b = np.linspace(0.058, 0.360, 22)
    sp_k, ed_k, th_k = [], [], []
    for y in ys_b:
        u = min(1.0, max(0.0, (y - 0.058) / 0.302))
        hw = 0.045 * ((1.0 - u) ** 0.86) + 0.0012
        sp_k.append((-hw, y))
        ed_k.append((+hw, y))
        # Classic Mughal katar thickened armor-piercing diamond point near u = 0.82..0.95!
        sw_tip = 0.0045 * math.exp(-(((u - 0.84) / 0.11) ** 2))
        th_k.append(0.0125 * (1.0 - 0.52 * u) + sw_tip + 0.0015)
    add_blade_loft(m, sp_k, ed_k, th_k, PbrAtlas512.UV_HERO, fuller=0.28, diamond_sharp=0.42)

    # Ornate gilt-brass & teal-enamel peacock arch bolster uniting blade base with side-guards (y = 0.048 .. 0.088)
    sweep_curve(m, [[0.0, 0.058, z] for z in np.linspace(-0.050, 0.050, 11)], 0.014, 0.011, uv_gold, n_sides=12)
    sweep_curve(m, [[0.0, 0.056, 0.0], [0.0, 0.108, 0.0]], [0.022, 0.006], [0.012, 0.008], uv_teal, n_sides=10)

    # 2. Parallel koftgari-inlaid side-guard bars along -Y (y = -0.180 .. +0.068 at z = -0.047 and +0.047)!
    for sgn in (-1.0, 1.0):
        ys_sb = np.linspace(-0.180, 0.068, 16)
        pts_sb, rz_sb, rx_sb = [], [], []
        for y in ys_sb:
            u = min(1.0, max(0.0, (y - (-0.180)) / 0.248))  # 0 at rear finial, 1 at blade bolster
            # Subtle graceful flare at rear peacock-bud finial
            z_off = sgn * (0.046 + 0.006 * ((1.0 - u) ** 2.2))
            pts_sb.append([0.0, y, z_off])
            w_bar = 0.0065 + 0.0045 * math.sin(math.pi * u) + (0.004 if u < 0.12 else 0.0)
            rz_sb.append(w_bar * 0.72)
            rx_sb.append(0.0115 * (0.75 + 0.25 * math.sin(math.pi * u)))
        sweep_curve(m, pts_sb, rz_sb, rx_sb, uv_koftgari, n_sides=10)
        # Gilt-brass Concordance gear-medallions mounted at mid-bar (y = -0.085) & finial bud (y = -0.175)
        sweep_curve(m, [[-0.013, -0.085, sgn * 0.048], [0.013, -0.085, sgn * 0.048]], 0.014, 0.014, uv_gold, n_sides=12, flute_amp=0.12, flute_freq=8)
        sweep_curve(m, [[0.0, -0.180, sgn * 0.052], [0.0, -0.162, sgn * 0.050]], [0.004, 0.011], [0.004, 0.013], uv_gold, n_sides=10)

    # 3. TWIN TRANSVERSE CROSS-GRIPS spanning z = -0.046 .. +0.046 at y = -0.017 and y = +0.017 (framing [0, 0, 0]!)
    for yg in (-0.017, 0.017):
        zs_g = np.linspace(-0.046, 0.046, 13)
        r_bal = [0.0075 + 0.0055 * math.cos(math.pi * z / 0.046) ** 2 for z in zs_g]
        sweep_curve(m, [[0.0, yg, z] for z in zs_g], r_bal, r_bal, uv_gold, n_sides=12, flute_amp=0.08, flute_freq=8)
        # Central teal-enamel baluster bead on each cross-grip
        sweep_curve(m, [[0.0, yg, -0.010], [0.0, yg, +0.010]], 0.0145, 0.0145, uv_teal, n_sides=12)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_jimjam_katar_dagger',
        'label': 'Jimjam Koftgari Horological Katar Dagger',
        'hand': 'R',
        'kind': 'dagger',
        'glb': 'pieces/props/msh_jimjam_katar_dagger.glb',
        'grip': 'fist',
        'people': 'jimjam',
        'culture_label': 'Jimjam',
        'subset': 'Jimjam Concordance Arms',
        'src': 'build_cultural_arms_wave_a.py',
        'blade': [0.06, 0.36],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 4B. msh_jimjam_talwar_sabre (jimjam, R, scimitar, 0.94 m — curved INWARD toward +Z matching msh_xanadu_shamshir!)
def build_jimjam_talwar_sabre():
    atlas = PbrAtlas512()
    # Watered wootz Damascus blade with gold koftgari Three-Wheels Concordance vine & bright yelman tip!
    atlas.set_hero_base('shumari/shamshir-watered-steel', tint=(0.88, 0.91, 0.96), contrast=1.25, metallic=0.90,
                        rough_bias=-0.28, rough_scale=0.60, repeat_y=2.4, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 236)
    rgh_im = Image.new('L', (256, 512), 66)
    hd = ImageDraw.Draw(hero_im)

    gold = (238, 198, 82, 250)
    teal = (38, 174, 166, 242)
    # Dark watered fuller + gold koftgari Three-Wheels gear roundels & peacock scrollwork at forte!
    hd.rectangle([30, 64, 94, 496], fill=(42, 48, 58, 210))
    hd.rectangle([186, 12, 248, 500], fill=(232, 238, 246, 150))
    for cy_g in (375, 425, 472):
        hd.ellipse([48, cy_g - 18, 84, cy_g + 18], outline=gold, width=3)
        hd.ellipse([59, cy_g - 7, 73, cy_g + 7], fill=teal)
    hd.line([(114, 340), (114, 496)], fill=gold, width=3)
    atlas.overlay_hero_art(hero_im, bump_strength=2.6, met_pil=met_im, rough_pil=rgh_im)

    uv_teal = atlas.set_slot(0, 'roof.tile.zsolnay.teal', tint=(0.72, 1.10, 1.06), contrast=1.18, rough_bias=-0.36)
    uv_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.18, 0.96, 0.50), metallic=0.92, rough_bias=-0.30)
    uv_zari = atlas.set_slot(2, 'jimjam/three-wheels-zari', tint=(1.10, 0.98, 0.66), contrast=1.2, metallic=0.86, rough_bias=-0.26)
    uv_damasc = atlas.set_slot(3, 'xanadu/chahar-aina-damascened', tint=(1.06, 1.00, 0.88), metallic=0.88, rough_bias=-0.26)

    m = SculptMesh()
    # 0.94 m Jimjam Mughal/Concordance Talwar Sabre: y = -0.12 (tilted sun-disc pommel + spike) to y = +0.82 (yelman point)!
    # 1. Curved watered wootz blade arching into +Z (convex cutting edge at +Z, matching msh_xanadu_shamshir!)
    ys_b = np.linspace(0.065, 0.820, 32)
    sp_yz, ed_yz, th_b = [], [], []
    for y in ys_b:
        t = (y - 0.065) / 0.755
        z_ctr = 0.295 * t - 0.288 * (t ** 1.80)
        # Subtle Mughal yelman widening at t ~ 0.76 before sweeping to keen sabre point
        yelman = 0.006 * math.exp(-(((t - 0.76) / 0.11) ** 2))
        w = 0.035 * (1.0 - 0.10 * t) + yelman
        if t > 0.86:
            kt = (t - 0.86) / 0.14
            w *= max(0.04, (1.0 - kt ** 1.35))
        sp_yz.append((z_ctr - 0.45 * w, y))
        ed_yz.append((z_ctr + 0.55 * w, y))
        th_b.append(0.0086 * (1.0 - 0.46 * t) + 0.0014)
    add_blade_loft(m, sp_yz, ed_yz, th_b, PbrAtlas512.UV_HERO, fuller=0.26, diamond_sharp=0.05, uv_follow_station=True)

    # 2. Indo-Muslim TALWAR hilt: baluster teal-enamel grip + brass Concordance waist gear + flared quillons + langets!
    ys_h = np.linspace(-0.078, 0.052, 13)
    r_zh = [0.0155 + 0.0055 * math.cos(math.pi * (y + 0.013) / 0.065) ** 2 for y in ys_h]
    r_xh = [0.0125 + 0.0040 * math.cos(math.pi * (y + 0.013) / 0.065) ** 2 for y in ys_h]
    sweep_curve(m, [[0.0, y, 0.0] for y in ys_h], r_zh, r_xh, uv_teal, n_sides=14)
    # Toothed brass Concordance gear ring around center of baluster grip (y = -0.012)
    add_torus_ring(m, [0.0, -0.012, 0.0], 0.019, 0.0055, 0.0065, uv_brass, axis='y', n_seg=20, tooth_amp=0.14, tooth_freq=10)

    # Short flared lotus-bud quillons across z = -0.054 .. +0.054 at y = +0.056 + blade langets up to y = +0.125!
    zs_q = np.linspace(-0.054, 0.054, 13)
    rq = [0.009 + 0.005 * (abs(z) / 0.054) ** 2 for z in zs_q]
    sweep_curve(m, [[0.0, 0.056, z] for z in zs_q], rq, rq, uv_brass, n_sides=12)
    sweep_curve(m, [[0.0, 0.052, 0.002], [0.0, 0.124, 0.018]], [0.016, 0.005], [0.012, 0.006], uv_zari, n_sides=10)

    # Graceful S-CURVED KNUCKLE-BOW on +Z side (from +Z quillon tip down to makara scroll near sun-disc pommel!)
    s_bow = [
        [0.0, 0.056, 0.048],
        [0.0, 0.036, 0.060],
        [0.0, 0.002, 0.052],
        [0.0, -0.038, 0.042],
        [0.0, -0.068, 0.048],
        [0.0, -0.074, 0.036],
    ]
    sweep_curve(m, s_bow, [0.0068, 0.0060, 0.0058, 0.0055, 0.0062, 0.0045],
                [0.0052, 0.0048, 0.0046, 0.0044, 0.0050, 0.0040], uv_brass, n_sides=10)

    # 3. Iconic tilted Mughal SUN-DISC POMMEL (*katori*, radius 0.036 m, canted slightly toward +Z) + domed lotus/gear finial spike (-0.120)!
    # Sweep along tilted pommel axis from [-0.076, 0.0] to [-0.120, +0.010]
    pom_ax = [
        [0.0, -0.076, 0.001],
        [0.0, -0.084, 0.003],
        [0.0, -0.091, 0.005],
        [0.0, -0.099, 0.007],
        [0.0, -0.120, 0.012],
    ]
    sweep_curve(m, pom_ax, [0.016, 0.037, 0.036, 0.016, 0.0025], [0.014, 0.037, 0.036, 0.016, 0.0025],
                uv_brass, n_sides=20, flute_amp=0.07, flute_freq=16)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_jimjam_talwar_sabre',
        'label': 'Jimjam Teal-Enamel Gear Talwar Sabre',
        'hand': 'R',
        'kind': 'scimitar',
        'glb': 'pieces/props/msh_jimjam_talwar_sabre.glb',
        'grip': 'fist',
        'people': 'jimjam',
        'culture_label': 'Jimjam',
        'subset': 'Jimjam Concordance Arms',
        'src': 'build_cultural_arms_wave_a.py',
        'support': [0.0, -0.10, 0.0, 0.0, -0.10, 0.0],
        'blade': [0.065, 0.82],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 4C. msh_jimjam_dhal_shield (jimjam, L, shield, 0.78 m x 0.78 m)
def build_jimjam_dhal_shield():
    atlas = PbrAtlas512()
    # Mirror-gloss black-lacquered dhal round buckler with gold koftgari peacock/horological border & 4 optical quartz lens bosses!
    atlas.set_hero_base('wood.kundal.abysslac', tint=(0.20, 0.21, 0.25), contrast=1.15, rough_bias=-0.52, rough_scale=0.30, repeat_y=2.0, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 14)
    rgh_im = Image.new('L', (256, 512), 34)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    rd = ImageDraw.Draw(rgh_im)

    gold = (242, 204, 88, 252)
    teal = (42, 184, 178, 245)
    cx, cy = 128, 256

    def uv_elli(r_px):
        return [cx - r_px, cy - 2 * r_px, cx + r_px, cy + 2 * r_px]

    # Gold koftgari outer vine border, scalloped cusped arches, and central Concordance sunburst medallion!
    hd.ellipse(uv_elli(120), outline=gold, width=9)
    md.ellipse(uv_elli(120), outline=242, width=9)
    hd.ellipse(uv_elli(106), outline=teal, width=4)
    hd.ellipse(uv_elli(98), outline=gold, width=4)
    md.ellipse(uv_elli(98), outline=235, width=4)
    for k in range(24):
        a = 2.0 * math.pi * k / 24.0
        px, py = cx + 109 * math.cos(a), cy + 218 * math.sin(a)
        hd.ellipse([px - 5, py - 9, px + 5, py + 9], fill=gold if k % 2 == 0 else teal)
        if k % 2 == 0:
            md.ellipse([px - 5, py - 9, px + 5, py + 9], fill=240)
    # Central 16-ray gold koftgari Concordance star & interlocking Three-Wheels filigree
    for k in range(16):
        a = 2.0 * math.pi * k / 16.0
        r_out = 54 if k % 2 == 0 else 40
        hd.line([(cx, cy), (cx + r_out * math.cos(a), cy + 2 * r_out * math.sin(a))], fill=gold, width=3)
        md.line([(cx, cy), (cx + r_out * math.cos(a), cy + 2 * r_out * math.sin(a))], fill=240, width=3)
        rd.line([(cx, cy), (cx + r_out * math.cos(a), cy + 2 * r_out * math.sin(a))], fill=52, width=3)
    hd.ellipse(uv_elli(28), fill=gold, outline=teal, width=3)
    md.ellipse(uv_elli(28), fill=245)
    atlas.overlay_hero_art(hero_im, bump_strength=3.2, met_pil=met_im, rough_pil=rgh_im)

    uv_velvet_back = atlas.set_slot(0, 'jimjam/jamtokku-palm-stole', tint=(0.95, 0.85, 0.90), contrast=1.2)
    uv_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.20, 0.98, 0.52), metallic=0.94, rough_bias=-0.34)
    uv_quartz = atlas.set_slot(2, 'glass.moonglass.leaded', tint=(0.82, 0.98, 1.06), contrast=1.15, metallic=0.18, rough_bias=-0.46)
    uv_zari = atlas.set_slot(3, 'jimjam/three-wheels-zari', tint=(1.08, 0.98, 0.68), metallic=0.84, rough_bias=-0.26)

    m = SculptMesh()

    def round_dhal_outline(ang, hw, hh):
        return hw * math.cos(ang), hh * math.sin(ang)

    def dhal_boss_fn(z, y):
        r = math.sqrt(z * z + y * y) / 0.39
        # Classic Indo-Persian dhal convex dome with slightly upturned reflexed outer rim!
        dome = 0.028 * max(0.0, 1.0 - r * r) ** 0.85
        upturn = 0.008 * max(0.0, (r - 0.84) / 0.16) ** 2
        return dome + upturn

    bnd, eval_s = add_sculpted_shield_board(
        m, round_dhal_outline, height=0.78, width=0.78, thickness=0.015,
        camber_z=0.032, camber_y=0.032, boss_fn=dhal_boss_fn,
        uv_front=PbrAtlas512.UV_HERO, uv_back=uv_velvet_back, uv_rim=uv_brass, n_ang=64, n_rad=7
    )
    add_shield_rear_grip(m, uv_brass, uv_zari, grip_span=0.105)

    # Rolled gilt-brass upturned rim torus
    add_torus_ring(m, [-0.024, 0.0, 0.0], 0.386, 0.010, 0.011, uv_brass, axis='x', n_seg=48)

    # Central gilt-brass sunburst medallion + FOUR CONVEX GILT-BRASS & POLISHED-QUARTZ OPTICAL-LENS BOSSES!
    xf0 = eval_s(0.0, 0.0, True)
    sweep_curve(m, [[xf0 + 0.006, 0.0, 0.0], [xf0 - 0.012, 0.0, 0.0]], [0.062, 0.042], [0.062, 0.042],
                uv_brass, n_sides=16, flute_amp=0.12, flute_freq=12)
    sweep_curve(m, [[xf0 - 0.009, 0.0, 0.0], [xf0 - 0.020, 0.0, 0.0]], [0.028, 0.014], [0.028, 0.014], uv_quartz, n_sides=16)

    for sy in (-0.138, 0.138):
        for sz in (-0.138, 0.138):
            xf = eval_s(sz, sy, True)
            # Scalloped gilt-brass gear-bezel collar
            sweep_curve(m, [[xf + 0.006, sy, sz], [xf - 0.010, sy, sz]],
                        [0.054, 0.046], [0.054, 0.046], uv_brass, n_sides=20, flute_amp=0.10, flute_freq=12)
            # Smooth convex polished-quartz optical lens dome protruding forward (-X)!
            sweep_curve(m, [[xf - 0.007, sy, sz], [xf - 0.018, sy, sz], [xf - 0.025, sy, sz], [xf - 0.028, sy, sz]],
                        [0.040, 0.034, 0.021, 0.005], [0.040, 0.034, 0.021, 0.005], uv_quartz, n_sides=20)

    m.transform(rot_x(180))
    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_jimjam_dhal_shield',
        'label': 'Jimjam Black-Lacquer Optical-Lens Dhal Shield',
        'hand': 'L',
        'kind': 'shield',
        'glb': 'pieces/props/msh_jimjam_dhal_shield.glb',
        'grip': 'fist',
        'people': 'jimjam',
        'culture_label': 'Jimjam',
        'subset': 'Jimjam Concordance Arms',
        'src': 'build_cultural_arms_wave_a.py',
        'low_turn': 90,
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# 5. GEOMANCERS (`geomancers` / "Geomancers" / "Lithomancer Guild Arms")
# ==============================================================================

def paint_topographic_contours(draw, met_draw, w, h, cx, cy, n_rings=9, gold=(238, 198, 82, 248), cyan=(62, 228, 224, 240)):
    """Paint luminous golden topographic elevation contour isolines & azimuth ticks onto dark basalt."""
    for idx in range(1, n_rings + 1):
        r_base = idx * (min(w * 0.48, h * 0.24) / n_rings)
        pts = []
        for k in range(65):
            a = 2.0 * math.pi * k / 64.0
            wobble = 1.0 + 0.10 * math.sin(3.0 * a + 0.5 * idx) + 0.06 * math.cos(5.0 * a - 0.4 * idx)
            rx = r_base * wobble
            ry = r_base * (h / float(w)) * wobble
            pts.append((cx + rx * math.cos(a), cy + ry * math.sin(a)))
        is_index = (idx % 3 == 0)
        col = cyan if idx == 2 else gold
        lw = 4 if is_index else 2
        draw.line(pts, fill=col, width=lw)
        if idx != 2:
            met_draw.line(pts, fill=235 if is_index else 195, width=lw)


# 5A. msh_geo_tuning_fork_staff (geomancers, R, spear, 1.94 m, WITH Tassel_0 -> Tassel_0_tip!)
def build_geo_tuning_fork_staff():
    atlas = PbrAtlas512()
    # Hero canvas: faceted glowing cyan/opal crystal geode heart with prismatic mineral veins!
    atlas.set_hero_base('stone.ammolite.opalshell', tint=(0.38, 1.08, 1.12), contrast=1.18, metallic=0.15,
                        rough_bias=-0.42, rough_scale=0.45, repeat_y=2.0, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    # Bright glowing cyan/aquamarine internal crystal facets + white specular cleavage planes
    hd.polygon([(128, 24), (224, 180), (196, 360), (128, 488), (60, 360), (32, 180)], fill=(58, 236, 232, 165), outline=(220, 255, 252, 235), width=4)
    hd.polygon([(128, 86), (176, 220), (128, 412), (80, 220)], fill=(178, 255, 248, 185))
    atlas.overlay_hero_art(hero_im, met_val=0.12, rough_val=0.14, bump_strength=2.6)

    uv_basalt = atlas.set_slot(0, 'andaru/obsidian-tachylite-scale', tint=(0.56, 0.60, 0.66), contrast=1.18, rough_bias=-0.16)
    uv_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.18, 0.96, 0.50), metallic=0.92, rough_bias=-0.30)
    uv_strata = atlas.set_slot(2, 'geomancers/circuit-strata-trim', tint=(1.08, 1.02, 0.92), contrast=1.2, metallic=0.55)
    uv_jade = atlas.set_slot(3, 'stone.ammolite.opalshell', tint=(0.28, 0.96, 0.58), contrast=1.15, rough_bias=-0.34)
    uv_leather = atlas.set_slot(4, 'leather.polished', tint=(0.38, 0.26, 0.18), contrast=1.15)
    uv_druze = atlas.set_slot(5, 'xanadu/moonglass-opal', tint=(0.65, 1.06, 1.12), contrast=1.2, rough_bias=-0.36)

    m = SculptMesh()
    # 1.94 m Lithomancer Seismic Tuning-Fork Staff: y = -0.68 (brass bedrock spike) to y = +1.26 (twin brass tuning-fork tips)!
    # 1. Heavy conical brass seismic ground-spike ferrule (-0.68 .. -0.50) + hexagonal columnar basalt shaft (-0.50 .. +0.77)
    sweep_curve(m, [[0.0, y, 0.0] for y in (-0.68, -0.60, -0.54, -0.50)],
                [0.003, 0.016, 0.023, 0.018], [0.003, 0.016, 0.023, 0.018], uv_brass, n_sides=12)
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.50, 0.77, 18)], 0.0168, 0.0168, uv_basalt, n_sides=6)
    # Corded leather grip (-0.08..+0.14) & golden strata-contour brass vernier sleeves
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.08, 0.14, 8)], 0.0182, 0.0182, uv_leather, n_sides=14, flute_amp=0.04, flute_freq=8)
    for yb in (-0.28, 0.34, 0.58, 0.75):
        sweep_curve(m, [[0.0, yb - 0.024, 0.0], [0.0, yb + 0.024, 0.0]], 0.0205, 0.0205, uv_strata, n_sides=12)

    # 2. Acoustic resonator collar & surveyor plumb-bob arm (y = +0.76 .. +0.86)
    sweep_curve(m, [[0.0, 0.76, 0.0], [0.0, 0.81, 0.0], [0.0, 0.86, 0.0]], [0.021, 0.032, 0.025], [0.021, 0.032, 0.025], uv_brass, n_sides=12)
    sweep_curve(m, [[0.0, 0.805, 0.024], [0.0, 0.805, 0.054]], [0.010, 0.008], [0.008, 0.007], uv_brass, n_sides=8)

    # 3. HEAVY TWIN-PRONGED BRASS SEISMIC TUNING FORK (y = +0.85 .. +1.26, prongs spaced at z = +-0.070)!
    for sgn in (-1.0, 1.0):
        fork_pts = [
            [0.0, 0.850, sgn * 0.010],
            [0.0, 0.885, sgn * 0.056],
            [0.0, 0.940, sgn * 0.072],
            [0.0, 1.180, sgn * 0.072],
            [0.0, 1.260, sgn * 0.068],
        ]
        # Rectangular/octagonal heavy tuning-fork tines!
        sweep_curve(m, fork_pts, [0.016, 0.015, 0.014, 0.013, 0.011], [0.014, 0.014, 0.013, 0.012, 0.010], uv_brass, n_sides=8)
        # Inward brass tension-caliper pins at y = 1.075 holding the suspended crystal geode!
        sweep_curve(m, [[0.0, 1.075, sgn * 0.064], [0.0, 1.075, sgn * 0.036]], [0.007, 0.004], [0.007, 0.004], uv_brass, n_sides=8)

    # 4. FACETED GLOWING CYAN/OPAL CRYSTAL GEODE suspended between the tuning-fork prongs (y = +0.955 .. +1.195)!
    ys_cr = [0.955, 0.995, 1.075, 1.155, 1.195]
    rz_cr = [0.003, 0.028, 0.042, 0.026, 0.003]
    rx_cr = [0.003, 0.024, 0.036, 0.022, 0.003]
    sweep_curve(m, [[0.0, y, 0.0] for y in ys_cr], rz_cr, rx_cr, PbrAtlas512.UV_HERO, n_sides=6, twist_deg=[0, 12, 24, 36, 48])
    # Secondary flanking mini crystal points sprouting from the geode cluster!
    for sgn_x, sgn_z, y_top in ((1.0, 1.0, 1.14), (-1.0, -1.0, 1.13), (1.0, -1.0, 1.02), (-1.0, 1.0, 1.03)):
        sweep_curve(m, [[0.0, 1.075, 0.0], [sgn_x * 0.028, y_top, sgn_z * 0.028]], [0.014, 0.002], [0.012, 0.002], uv_druze, n_sides=6)

    # 5. Dynamic 3-node Tassel_0 -> Tassel_0_tip: brass surveyor chain, green jade beads & precision brass plumb-bob!
    l1, l2 = 0.135, 0.195
    m_t1 = SculptMesh()
    sweep_curve(m_t1, [[0.0, 0.0, z] for z in np.linspace(-0.004, l1 + 0.004, 8)], 0.0055, 0.0055, uv_brass, n_sides=8)
    for zj in (0.038, 0.082, l1 - 0.012):
        sweep_curve(m_t1, [[0.0, 0.0, zj - 0.012], [0.0, 0.0, zj], [0.0, 0.0, zj + 0.012]],
                    [0.006, 0.014, 0.006], [0.006, 0.014, 0.006], uv_jade, n_sides=10)

    m_t2 = SculptMesh()
    # Precision-turned conical gilt-brass surveyor's plumb-bob with glowing cyan opal equatorial band (z = 0 .. l2=0.195)!
    zs_pb = [-0.003, 0.018, 0.048, 0.078, 0.135, l2]
    r_pb = [0.008, 0.014, 0.030, 0.028, 0.012, 0.002]
    sweep_curve(m_t2, [[0.0, 0.0, z] for z in zs_pb], r_pb, r_pb, uv_brass, n_sides=14)
    sweep_curve(m_t2, [[0.0, 0.0, 0.046], [0.0, 0.0, 0.072]], 0.0315, 0.0315, PbrAtlas512.UV_HERO, n_sides=12)

    P, N, UV, T = m.finalize()
    tassel_spec = {
        'translation': [0.006, 0.805, 0.052],
        'l1': l1,
        'l2': l2,
        'seg1': m_t1.finalize(),
        'seg2': m_t2.finalize(),
    }
    entry = {
        'id': 'msh_geo_tuning_fork_staff',
        'label': 'Geomancer Opal-Geode Tuning-Fork Staff',
        'hand': 'R',
        'kind': 'spear',
        'glb': 'pieces/props/msh_geo_tuning_fork_staff.glb',
        'grip': 'fist',
        'people': 'geomancers',
        'culture_label': 'Geomancers',
        'subset': 'Lithomancer Guild Arms',
        'src': 'build_cultural_arms_wave_a.py',
        'support': [0.0, 0.25, 0.0, 0.0, 0.70, 0.0],
        'blade': [0.82, 1.26],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, tassel_spec


# 5B. msh_geo_strata_pick_hammer (geomancers, R, axe, 0.88 m)
def build_geo_strata_pick_hammer():
    atlas = PbrAtlas512()
    # Dark polished basalt hammer-head panel inlaid with golden topographic elevation contour isolines!
    atlas.set_hero_base('andaru/obsidian-tachylite-scale', tint=(0.52, 0.56, 0.62), contrast=1.18, rough_bias=-0.20, repeat_y=2.0, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 16)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    paint_topographic_contours(hd, md, 256, 512, 128, 256, n_rings=8)
    hd.rectangle([10, 14, 246, 498], outline=(236, 196, 82, 248), width=6)
    md.rectangle([10, 14, 246, 498], outline=238, width=6)
    atlas.overlay_hero_art(hero_im, rough_val=0.34, bump_strength=3.2, met_pil=met_im)

    uv_bronze = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.15, 0.86, 0.46), metallic=0.92, rough_bias=-0.28)
    uv_strata = atlas.set_slot(1, 'geomancers/circuit-strata-trim', tint=(1.08, 1.02, 0.90), contrast=1.2, metallic=0.55)
    uv_haft = atlas.set_slot(2, 'wood.beam', tint=(0.48, 0.34, 0.22), contrast=1.18)
    uv_leather = atlas.set_slot(3, 'leather.polished', tint=(0.34, 0.22, 0.16), contrast=1.15)
    uv_amber = atlas.set_slot(4, 'stone.ammolite.opalshell', tint=(1.22, 0.78, 0.24), contrast=1.22, rough_bias=-0.40)
    uv_steel = atlas.set_slot(5, 'metal.steel.hammered', tint=(0.86, 0.90, 0.95), metallic=0.90, rough_bias=-0.28)

    m = SculptMesh()
    # 0.88 m Geodesist's War-Hammer & Strata-Cleaver Pick: y = -0.15 (faceted amber-opal pommel) to y = +0.73 (top strata-spike)!
    # 1. Brass-strapped ash haft (-0.10 .. +0.62) + leather grip (-0.06..+0.08) + faceted glowing amber-opal pommel (-0.15 .. -0.095)!
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.10, 0.62, 16)], 0.0175, 0.0155, uv_haft, n_sides=8)
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.06, 0.08, 9)], 0.0192, 0.0172, uv_leather, n_sides=14, flute_amp=0.05, flute_freq=8)
    for yb in (0.24, 0.42):
        sweep_curve(m, [[0.0, yb - 0.018, 0.0], [0.0, yb + 0.018, 0.0]], 0.020, 0.018, uv_strata, n_sides=10)
    # Brass langet straps reinforcing upper neck (y = 0.44 .. 0.56)
    sweep_curve(m, [[0.0, 0.44, 0.0], [0.0, 0.56, 0.0]], 0.021, 0.019, uv_bronze, n_sides=8)
    # Faceted glowing amber-opal geode pommel (-0.150 .. -0.095) in brass claw-bezel
    sweep_curve(m, [[0.0, -0.106, 0.0], [0.0, -0.092, 0.0]], [0.025, 0.020], [0.023, 0.018], uv_bronze, n_sides=8)
    sweep_curve(m, [[0.0, y, 0.0] for y in (-0.150, -0.130, -0.105)], [0.004, 0.027, 0.022], [0.004, 0.024, 0.020], uv_amber, n_sides=6, twist_deg=[0, 18, 30])

    # 2. Heavy bronze socket block at y = +0.53 .. +0.64 + top octagonal seismic spike (+0.63 .. +0.73)
    sweep_curve(m, [[0.0, 0.525, 0.0], [0.0, 0.640, 0.0]], 0.032, 0.028, uv_bronze, n_sides=8)
    sweep_curve(m, [[0.0, y, 0.0] for y in (0.635, 0.675, 0.730)], [0.022, 0.013, 0.002], [0.020, 0.012, 0.002], uv_steel, n_sides=6)

    # 3. Forward (+Z) CURVED BRONZE & STEEL STRATA-CLEAVER ROCK-PICK FLUKE (sweeping to +Z = +0.172, curving slightly downward like a raven's beak)!
    pick_zs = np.linspace(0.018, 0.172, 16)
    sp_pk, ed_pk, th_pk = [], [], []
    for z in pick_zs:
        u = min(1.0, max(0.0, (z - 0.018) / 0.154))
        yc = 0.592 - 0.048 * (u ** 1.75)
        hy = 0.036 * ((1.0 - u) ** 0.72) + 0.002
        sp_pk.append((z, yc + hy))
        ed_pk.append((z, yc - hy))
        th_pk.append(0.028 * (1.0 - 0.78 * u) + 0.002)
    add_blade_loft(m, sp_pk, ed_pk, th_pk, uv_bronze, fuller=0.12, diamond_sharp=0.45)

    # 4. Rear (-Z) GOLD-CONTOUR-INLAID OCTAGONAL DARK BASALT WAR-HAMMER HEAD (z = -0.018 .. -0.128) with crenellated brass strike-crown!
    # Loft along Z so the broad octagonal hammer cheeks map cleanly onto the golden contour Hero UV!
    zs_hm = [-0.018, -0.045, -0.098, -0.118]
    ry_hm = [0.034, 0.046, 0.048, 0.042]
    rx_hm = [0.028, 0.038, 0.040, 0.035]
    sweep_curve(m, [[0.0, 0.586, z] for z in zs_hm], ry_hm, rx_hm, PbrAtlas512.UV_HERO, n_sides=8)
    # Crenellated bronze/steel meat-tenderizer rock-crusher face at z = -0.116 .. -0.132!
    sweep_curve(m, [[0.0, 0.586, -0.115], [0.0, 0.586, -0.132]], [0.044, 0.038], [0.037, 0.032], uv_bronze, n_sides=8, flute_amp=0.10, flute_freq=8)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_geo_strata_pick_hammer',
        'label': 'Geomancer Contour-Basalt Strata Pick-Hammer',
        'hand': 'R',
        'kind': 'axe',
        'glb': 'pieces/props/msh_geo_strata_pick_hammer.glb',
        'grip': 'fist',
        'people': 'geomancers',
        'culture_label': 'Geomancers',
        'subset': 'Lithomancer Guild Arms',
        'src': 'build_cultural_arms_wave_a.py',
        'support': [0.0, -0.10, 0.0, 0.0, 0.42, 0.0],
        'blade': [0.50, 0.73],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 5C. msh_geo_astrolabe_shield (geomancers, L, shield, 0.86 m x 0.62 m)
def build_geo_astrolabe_shield():
    atlas = PbrAtlas512()
    # Faceted octagonal dark-basalt & brass shield engraved with golden topographic elevation contour isolines + cyan opal boss!
    atlas.set_hero_base('andaru/obsidian-tachylite-scale', tint=(0.48, 0.52, 0.58), contrast=1.18, rough_bias=-0.22, repeat_y=2.2, repeat_x=1.2)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 14)
    rgh_im = Image.new('L', (256, 512), 82)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    rd = ImageDraw.Draw(rgh_im)

    gold = (238, 198, 82, 252)
    cyan = (62, 232, 226, 246)
    cx, cy = 128, 256
    paint_topographic_contours(hd, md, 256, 512, cx, cy, n_rings=10, gold=gold, cyan=cyan)

    # Octagonal brass survey border + cardinal azimuth crosshair lines & degree ticks
    oct_pts = [(74, 18), (182, 18), (242, 122), (242, 390), (182, 494), (74, 494), (14, 390), (14, 122)]
    for k in range(len(oct_pts)):
        p0, p1 = oct_pts[k], oct_pts[(k + 1) % len(oct_pts)]
        hd.line([p0, p1], fill=gold, width=8)
        md.line([p0, p1], fill=242, width=8)
        rd.line([p0, p1], fill=54, width=8)
    hd.line([(cx, 26), (cx, 486)], fill=gold, width=3)
    hd.line([(20, cy), (236, cy)], fill=gold, width=3)
    md.line([(cx, 26), (cx, 486)], fill=230, width=3)
    md.line([(20, cy), (236, cy)], fill=230, width=3)
    atlas.overlay_hero_art(hero_im, bump_strength=3.5, met_pil=met_im, rough_pil=rgh_im)

    uv_basalt_back = atlas.set_slot(0, 'stone.obsidian.pancake_flaked', tint=(0.56, 0.60, 0.66), contrast=1.18, rough_bias=-0.16)
    uv_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.18, 0.96, 0.50), metallic=0.92, rough_bias=-0.30)
    uv_opal = atlas.set_slot(2, 'stone.ammolite.opalshell', tint=(0.58, 1.18, 1.24), contrast=1.25, metallic=0.20, rough_bias=-0.46)
    uv_strata = atlas.set_slot(3, 'geomancers/circuit-strata-trim', tint=(1.06, 1.00, 0.90), contrast=1.2, metallic=0.55)

    m = SculptMesh()
    # Faceted octagonal dark-basalt & brass shield (0.86 m x 0.62 m -> half-width 0.31, half-height 0.43)
    oct_poly = np.array([
        [+0.31, +0.18], [+0.13, +0.43], [-0.13, +0.43], [-0.31, +0.18],
        [-0.31, -0.18], [-0.13, -0.43], [+0.13, -0.43], [+0.31, -0.18],
    ], dtype=float)
    oct_outline = make_polygon_outline_fn(oct_poly)

    def astrolabe_boss_fn(z, y):
        r = math.sqrt((z / 0.24) ** 2 + (y / 0.30) ** 2)
        # Stepped basalt elevation-terrace relief + central crystal setting!
        terrace = 0.006 * (1.0 if r < 0.72 else 0.0) + 0.006 * (1.0 if r < 0.46 else 0.0)
        smooth_dome = 0.018 * max(0.0, 1.0 - r * r) ** 0.85
        return smooth_dome + 0.35 * terrace

    bnd, eval_s = add_sculpted_shield_board(
        m, oct_outline, height=0.86, width=0.62, thickness=0.020,
        camber_z=0.030, camber_y=0.012, boss_fn=astrolabe_boss_fn,
        uv_front=PbrAtlas512.UV_HERO, uv_back=uv_basalt_back, uv_rim=uv_brass, n_ang=64, n_rad=7
    )
    add_shield_rear_grip(m, uv_brass, uv_strata, grip_span=0.115)

    # Heavy beveled brushed-brass octagonal perimeter bars + 8 corner gusset rivets!
    n_v = len(oct_poly)
    for i in range(n_v):
        p0 = oct_poly[i] * 0.985
        p1 = oct_poly[(i + 1) % n_v] * 0.985
        pts_e = []
        for s in np.linspace(0.0, 1.0, 6):
            zc = p0[0] + s * (p1[0] - p0[0])
            yc = p0[1] + s * (p1[1] - p0[1])
            xf = eval_s(zc, yc, True)
            xb = eval_s(zc, yc, False)
            pts_e.append([0.5 * (xf + xb) - 0.002, yc, zc])
        sweep_curve(m, pts_e, 0.014, 0.016, uv_brass, n_sides=8)
        # Corner gusset boss
        zc_c, yc_c = p0 * 0.92
        xf_c = eval_s(zc_c, yc_c, True)
        sweep_curve(m, [[xf_c + 0.004, yc_c, zc_c], [xf_c - 0.010, yc_c, zc_c]], [0.016, 0.010], [0.016, 0.010], uv_brass, n_sides=8)

    # Raised 3D brass astrolabe degree ring + 4 cardinal vernier pointers + central FACETED IRIDESCENT OPAL CRYSTAL BOSS!
    xf0 = eval_s(0.0, 0.0, True)
    add_torus_ring(m, [xf0 - 0.002, 0.0, 0.0], 0.185, 0.010, 0.008, uv_brass, axis='x', n_seg=36, tooth_amp=0.06, tooth_freq=12)
    for ang_c in (0.0, 0.5 * math.pi, math.pi, 1.5 * math.pi):
        dy, dz = math.sin(ang_c), math.cos(ang_c)
        sweep_curve(m, [[xf0 - 0.008, 0.088 * dy, 0.088 * dz], [xf0 - 0.004, 0.205 * dy, 0.205 * dz]],
                    [0.011, 0.005], [0.007, 0.005], uv_brass, n_sides=8)
    # Octagonal brass claw bezel + multi-faceted cyan/fire opal crystal cluster dome
    sweep_curve(m, [[xf0 + 0.006, 0.0, 0.0], [xf0 - 0.014, 0.0, 0.0]], [0.096, 0.082], [0.096, 0.082], uv_brass, n_sides=8)
    sweep_curve(m, [[xf0 - 0.010, 0.0, 0.0], [xf0 - 0.026, 0.0, 0.0], [xf0 - 0.042, 0.0, 0.0]],
                [0.074, 0.048, 0.008], [0.074, 0.048, 0.008], uv_opal, n_sides=8, twist_deg=[0, 15, 22])

    m.transform(rot_x(180))
    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_geo_astrolabe_shield',
        'label': 'Geomancer Contour-Basalt Astrolabe Shield',
        'hand': 'L',
        'kind': 'shield',
        'glb': 'pieces/props/msh_geo_astrolabe_shield.glb',
        'grip': 'fist',
        'people': 'geomancers',
        'culture_label': 'Geomancers',
        'subset': 'Lithomancer Guild Arms',
        'src': 'build_cultural_arms_wave_a.py',
        'low_turn': 90,
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# GLB Writer (including Multi-Node Tassel_0 + Tassel_0_tip) & 256x256 PBR Renderer
# ==============================================================================
def write_bespoke_prop_glb(path, pid, P, N, UV, T, tex_blobs, tassel_spec=None):
    g = glbio.GlbWriter()
    g.j['asset']['generator'] = 'core/charactermodels/tools/build_cultural_arms_wave_a.py'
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
    elif kind in ('rifle', 'pistol', 'crossbow', 'arrow'):
        R = rot_z(28) @ rot_x(14) @ rot_y(-75)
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
    build_isl_tebutebu_sword,
    build_isl_valapo_war_paddle,
    build_isl_kapkap_shield,
    build_dasri_nimcha_sabre,
    build_dasri_jezail_musket,
    build_dasri_oryx_buckler,
    build_hist_procrastinator_staff,
    build_hist_ink_hook_sword,
    build_hist_mandala_buckler,
    build_jimjam_katar_dagger,
    build_jimjam_talwar_sabre,
    build_jimjam_dhal_shield,
    build_geo_tuning_fork_staff,
    build_geo_strata_pick_hammer,
    build_geo_astrolabe_shield,
]


def main():
    os.makedirs(OUT_PROPS, exist_ok=True)
    os.makedirs(OUT_THUMBS, exist_ok=True)
    os.makedirs(os.path.dirname(OUT_MANIFEST), exist_ok=True)

    manifest_props = []
    print("=== Building 15 Bespoke Cultural PBR Weapons & Shields (Wave A) ===")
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
        print(f"  {pid:32s} | {entry['hand']} | {entry['kind']:8s} | {len(T):4d} tris{extra} | span={span.tolist()} | {os.path.getsize(glb_path)//1024} KB")

    with open(OUT_MANIFEST, 'w', encoding='utf-8', newline='\n') as f:
        json.dump({'props': manifest_props}, f, indent=2)
    print(f"=== Wrote {len(manifest_props)} entries -> {OUT_MANIFEST} ===")


if __name__ == '__main__':
    main()
