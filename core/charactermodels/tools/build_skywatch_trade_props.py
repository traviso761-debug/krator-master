#!/usr/bin/env python3
"""Build the 13 bespoke Jamtokku / Skywatch Sim Civic, Trade & Edible Hand Props (512x512 glTF PBR).

Supports:
  1. Multi-node detachable carrier scene graphs (glTF child nodes 1..N with local translation & extras):
     - serving_tray.glb (Node 0 Tray + Slot_Cup_0, Slot_Cup_1, Slot_Food_0, Slot_Food_1)
     - baker_peel.glb   (Node 0 Peel + Slot_Food_0)
     - smith_tongs.glb  (Node 0 Tongs + Slot_Workpiece_0)
     - mortar_pestle.glb(Node 0 Mortar + Slot_Tool_0, Slot_Contents_0)
  2. Multi-stage progressive drinkable & edible props (Sip_0..Sip_2 and Bite_0..Bite_2):
     - copper_lota.glb    (Node 0 Vessel + Sip_0, Sip_1, Sip_2)
     - chai_glass.glb     (Node 0 Vessel + Sip_0, Sip_1, Sip_2)
     - tandoori_naan.glb  (Node 0 FoodRoot + Bite_0, Bite_1, Bite_2 with baked-crumb bite faces)
     - apricot_laddoo.glb (Node 0 FoodRoot + Bite_0, Bite_1 with pistachio-apricot crumb face)

Outputs ONLY:
  - pieces/props/<id>.glb (13 GLBs)
  - dist/thumbs/props/<id>.png (13 crisp 256x256 RGBA shaded catalog renders)
  - tools/garments/cultures/skywatch_trade_props_manifest.json ({"props": [...]})

Does NOT touch data/props.json directly.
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
OUT_MANIFEST = os.path.join(HERE, 'tools', 'garments', 'cultures', 'skywatch_trade_props_manifest.json')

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
# Real Material Library & Pattern Texture Loader + Git LFS Guard Fallback
# ==============================================================================
_TEX_CACHE = {}


def height_to_normal(height_field, strength=3.0):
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


def _synth_fallback_pbr(folder, size=256):
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32) / float(size)
    grain = 0.5 + 0.25 * np.sin(2.0 * math.pi * (xx * 7.0 + 0.15 * np.sin(2.0 * math.pi * yy * 3.0)))
    grain += 0.15 * np.cos(2.0 * math.pi * (yy * 13.0 - xx * 5.0))
    grain = np.clip(grain, 0.05, 0.95)
    f_low = folder.lower()
    if 'wood' in f_low:
        base = np.array([0.52, 0.34, 0.19], dtype=np.float32)
        rgh = np.clip(0.68 - 0.12 * grain, 0.2, 0.9)
    elif 'copper' in f_low:
        base = np.array([0.78, 0.44, 0.28], dtype=np.float32)
        rgh = np.clip(0.36 + 0.10 * grain, 0.12, 0.65)
    elif 'bronze' in f_low or 'zari' in f_low:
        base = np.array([0.76, 0.60, 0.28], dtype=np.float32)
        rgh = np.clip(0.34 + 0.10 * grain, 0.12, 0.65)
    elif 'steel' in f_low or 'paktong' in f_low or 'iron' in f_low:
        base = np.array([0.62, 0.64, 0.68], dtype=np.float32)
        rgh = np.clip(0.38 + 0.12 * grain, 0.12, 0.75)
    elif 'leather' in f_low:
        base = np.array([0.38, 0.18, 0.13], dtype=np.float32)
        rgh = np.clip(0.58 + 0.10 * grain, 0.25, 0.88)
    elif 'teal' in f_low:
        base = np.array([0.22, 0.48, 0.40], dtype=np.float32)
        rgh = np.clip(0.40 + 0.12 * grain, 0.15, 0.75)
    else:
        base = np.array([0.82, 0.76, 0.62], dtype=np.float32)
        rgh = np.clip(0.72 + 0.08 * grain, 0.3, 0.92)
    alb = np.clip(base.reshape(1, 1, 3) * (0.82 + 0.36 * grain[..., None]), 0.02, 0.98)
    nrm = height_to_normal(grain, strength=2.2)
    return alb.astype(np.float32), rgh.astype(np.float32), nrm.astype(np.float32)


def load_pbr_source(folder, size=256):
    """Load real hydrated (albedo, roughness, normal) with os.path.getsize > 2048 Git LFS guard."""
    key = (folder, size)
    if key in _TEX_CACHE:
        return _TEX_CACHE[key]
    d = os.path.join(PAT_DIR, folder)
    if not os.path.isdir(d):
        d = os.path.join(LIB_DIR, folder)
    alb = None
    if os.path.isdir(d):
        for fn in ('albedo.jpg', 'albedo.png', 'color.jpg', 'color.png'):
            fp = os.path.join(d, fn)
            if os.path.isfile(fp) and os.path.getsize(fp) > 2048:
                alb = Image.open(fp).convert('RGB').resize((size, size), Image.LANCZOS)
                break
    if alb is None:
        res = _synth_fallback_pbr(folder, size=size)
        _TEX_CACHE[key] = res
        return res

    rgh = None
    for fn in ('roughness.png', 'roughness.jpg'):
        fp = os.path.join(d, fn)
        if os.path.isfile(fp) and os.path.getsize(fp) > 2048:
            rgh = Image.open(fp).convert('L').resize((size, size), Image.LANCZOS)
            break
    if rgh is None:
        rgh = Image.new('L', (size, size), 170)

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


class PbrAtlas512:
    UV_HERO = (0.015, 0.015, 0.485, 0.985)
    UV_HERO_TOP = (0.016, 0.016, 0.484, 0.484)
    UV_HERO_BOT = (0.016, 0.516, 0.484, 0.984)
    SLOTS = [
        (256,   0, 128, 128),
        (384,   0, 128, 128),
        (256, 128, 128, 128),
        (384, 128, 128, 128),
        (256, 256, 128, 128),
        (384, 256, 128, 128),
        (256, 384, 128, 128),
        (384, 384, 128, 128),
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
                      rough_bias=0.0, rough_scale=1.0, repeat_y=2.0, repeat_x=1.0, half=None):
        src = load_pbr_source(folder, 256)
        if half == 'top':
            y0, y1, h = 0, 256, 256
        elif half == 'bot':
            y0, y1, h = 256, 512, 256
        else:
            y0, y1, h = 0, 512, 512
        a, r, m, n = sample_tiled(src, h, 256, repeat_y, repeat_x, tint, contrast, metallic, rough_bias, rough_scale)
        self.alb[y0:y1, :256] = a
        self.rgh[y0:y1, :256] = r
        self.met[y0:y1, :256] = m
        self.nrm[y0:y1, :256] = n

    def overlay_hero_art(self, rgba_pil, met_val=0.0, rough_val=0.58, bump_strength=3.5,
                         met_pil=None, rough_pil=None, half=None):
        if half == 'top':
            y0, y1 = 0, 256
        elif half == 'bot':
            y0, y1 = 256, 512
        else:
            y0, y1 = 0, 512
        arr = np.asarray(rgba_pil.convert('RGBA'), dtype=np.float32) / 255.0
        alpha = arr[..., 3:4]
        a_2d = arr[..., 3]
        self.alb[y0:y1, :256] = self.alb[y0:y1, :256] * (1.0 - alpha) + arr[..., :3] * alpha
        if rough_pil is not None:
            rv = np.asarray(rough_pil.convert('L'), dtype=np.float32) / 255.0
            self.rgh[y0:y1, :256] = self.rgh[y0:y1, :256] * (1.0 - a_2d) + rv * a_2d
        else:
            self.rgh[y0:y1, :256] = self.rgh[y0:y1, :256] * (1.0 - a_2d) + rough_val * a_2d
        if met_pil is not None:
            mv = np.asarray(met_pil.convert('L'), dtype=np.float32) / 255.0
            self.met[y0:y1, :256] = self.met[y0:y1, :256] * (1.0 - a_2d) + mv * a_2d
        else:
            self.met[y0:y1, :256] = self.met[y0:y1, :256] * (1.0 - a_2d) + met_val * a_2d
        lum = 0.299 * arr[..., 0] + 0.587 * arr[..., 1] + 0.114 * arr[..., 2]
        h_map = a_2d * (0.45 + 0.55 * lum)
        n_det = height_to_normal(h_map, strength=bump_strength)
        self.nrm[y0:y1, :256] = blend_normal(self.nrm[y0:y1, :256], n_det, weight=0.75)
        edge_ao = np.clip(1.0 - 0.18 * np.abs(np.gradient(a_2d)[0] + np.gradient(a_2d)[1]), 0.72, 1.0)
        self.ao[y0:y1, :256] *= edge_ao

    def encode_blobs(self, emissive_arr=None):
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

        out = {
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
        if emissive_arr is not None:
            em_pil = Image.fromarray(np.clip(emissive_arr * 255.0, 0, 255).astype(np.uint8), 'RGB')
            out['emissive'] = png_bytes(em_pil)
            out['emissive_pil'] = em_pil
        return out


# ==============================================================================
# Smooth Sculptural Mesh Builder & Geometric Primitives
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
    rings = np.asarray(rings, dtype=float)
    M, K, _ = rings.shape
    u0, v0, u1, v1 = uv_rect

    P_side = np.zeros((M, K + 1, 3), dtype=float)
    P_side[:, :K, :] = rings
    P_side[:, K, :] = rings[:, 0, :]

    mid = min(M - 2, max(0, M // 2 - 1))
    c0 = rings[mid].mean(axis=0)
    test_a = P_side[mid, 0]
    test_b = P_side[mid, 1]
    test_c = P_side[mid + 1, 1]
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
    du, dv = 0.46 * (u1 - u0), 0.46 * (v1 - v0)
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


def add_torus_ring(mesh, center_xyz, radius, tube_r_radial, tube_r_axial, uv_rect, axis='x',
                   n_seg=32, n_sides=10, tooth_amp=0.0, tooth_freq=12):
    cx, cy, cz = center_xyz
    angs = np.linspace(0.0, 2.0 * math.pi, n_seg + 1)
    side_angs = np.linspace(0.0, 2.0 * math.pi, n_sides, endpoint=False)
    rings = np.zeros((n_seg + 1, n_sides, 3), dtype=float)

    for i, th in enumerate(angs):
        ct, st = math.cos(th), math.sin(th)
        gear_mod = 1.0 + tooth_amp * max(-0.4, math.cos(tooth_freq * th))
        r_cur = radius * gear_mod
        if axis == 'x':
            rad_dir = np.array([0.0, ct, st])
            ax_dir = np.array([1.0, 0.0, 0.0])
        elif axis == 'y':
            rad_dir = np.array([ct, 0.0, st])
            ax_dir = np.array([0.0, 1.0, 0.0])
        else:
            rad_dir = np.array([ct, st, 0.0])
            ax_dir = np.array([0.0, 0.0, 1.0])
        c_pt = np.array([cx, cy, cz]) + rad_dir * r_cur
        for k, sa in enumerate(side_angs):
            rings[i, k] = c_pt + rad_dir * (tube_r_radial * math.cos(sa)) + ax_dir * (tube_r_axial * math.sin(sa))
    add_loft(mesh, rings, uv_rect, cap0=False, cap1=False)


def add_lathe(mesh, center_xyz, axis, hr_points, uv_rect, n_sides=24, cap0=False, cap1=False,
              flute_amp=0.0, flute_freq=12, flip=False):
    ctr = np.asarray(center_xyz, dtype=float)
    basis = {
        'x': (np.array([1.0, 0.0, 0.0]), np.array([0.0, 1.0, 0.0]), np.array([0.0, 0.0, 1.0])),
        'y': (np.array([0.0, 1.0, 0.0]), np.array([0.0, 0.0, 1.0]), np.array([1.0, 0.0, 0.0])),
        'z': (np.array([0.0, 0.0, 1.0]), np.array([1.0, 0.0, 0.0]), np.array([0.0, 1.0, 0.0])),
    }[axis]
    ax_v, u_v, v_v = basis
    angles = np.linspace(0.0, 2.0 * math.pi, n_sides, endpoint=False)
    rings = np.zeros((len(hr_points), n_sides, 3), dtype=float)
    for i, item in enumerate(hr_points):
        h, r = item[0], item[1]
        fl_w = item[2] if len(item) > 2 else 1.0
        c_i = ctr + ax_v * h
        for k, a in enumerate(angles):
            fl = 1.0 + (flute_amp * fl_w) * math.cos(flute_freq * a)
            rr = max(1e-4, r * fl)
            rings[i, k] = c_i + u_v * (rr * math.cos(a)) + v_v * (rr * math.sin(a))
    add_loft(mesh, rings, uv_rect, cap0=cap0, cap1=cap1, flip=flip)


def add_polar_disc(mesh, center_xyz, axis, r_outer, uv_rect, n_seg=32, n_rad=3, camber=0.0, flip_normal=False):
    ctr = np.asarray(center_xyz, dtype=float)
    basis = {
        'x': (np.array([1.0, 0.0, 0.0]), np.array([0.0, 1.0, 0.0]), np.array([0.0, 0.0, 1.0])),
        'y': (np.array([0.0, 1.0, 0.0]), np.array([1.0, 0.0, 0.0]), np.array([0.0, 0.0, 1.0])),
        'z': (np.array([0.0, 0.0, 1.0]), np.array([1.0, 0.0, 0.0]), np.array([0.0, 1.0, 0.0])),
    }[axis]
    n_dir, u_v, v_v = basis
    u0, v0, u1, v1 = uv_rect
    uc, vc = 0.5 * (u0 + u1), 0.5 * (v0 + v1)
    du, dv = 0.48 * (u1 - u0), 0.48 * (v1 - v0)

    angs = np.linspace(0.0, 2.0 * math.pi, n_seg, endpoint=False)
    r_fracs = np.linspace(1.0 / n_rad, 1.0, n_rad)

    P = [ctr + n_dir * camber]
    UV = [[uc, vc]]
    for rf in r_fracs:
        h_off = camber * (1.0 - rf * rf)
        for a in angs:
            ca, sa = math.cos(a), math.sin(a)
            P.append(ctr + n_dir * h_off + u_v * (r_outer * rf * ca) + v_v * (r_outer * rf * sa))
            UV.append([uc + du * rf * ca, vc - dv * rf * sa])
    P = np.array(P, dtype=float)
    UV = np.array(UV, dtype=np.float32)

    T = []
    for k in range(n_seg):
        kn = (k + 1) % n_seg
        T.append([0, 1 + kn, 1 + k] if flip_normal else [0, 1 + k, 1 + kn])
    for ri in range(n_rad - 1):
        b0 = 1 + ri * n_seg
        b1 = 1 + (ri + 1) * n_seg
        for k in range(n_seg):
            kn = (k + 1) % n_seg
            if flip_normal:
                T.append([b0 + k, b1 + kn, b1 + k])
                T.append([b0 + k, b0 + kn, b1 + kn])
            else:
                T.append([b0 + k, b1 + k, b1 + kn])
                T.append([b0 + k, b1 + kn, b0 + kn])
    T = np.array(T, dtype=np.int64)
    fn0 = np.cross(P[T[0, 1]] - P[T[0, 0]], P[T[0, 2]] - P[T[0, 0]])
    want = -n_dir if flip_normal else n_dir
    if np.dot(fn0, want) < 0:
        T = T[:, [0, 2, 1]]
    N = compute_smooth_normals(P, T)
    mesh.add_raw(P, N, UV, T)


def add_oriented_box(mesh, center, size_xyz, uv_faces, R=None):
    c = np.asarray(center, dtype=float)
    hx, hy, hz = 0.5 * np.asarray(size_xyz, dtype=float)
    R = np.eye(3) if R is None else np.asarray(R, dtype=float)

    def get_uv(key):
        return uv_faces.get(key, uv_faces['default']) if isinstance(uv_faces, dict) else uv_faces

    faces = [
        ('+x', [1, 0, 0], [[hx, -hy, -hz], [hx, hy, -hz], [hx, hy, hz], [hx, -hy, hz]]),
        ('-x', [-1, 0, 0], [[-hx, hy, -hz], [-hx, -hy, -hz], [-hx, -hy, hz], [-hx, hy, hz]]),
        ('+y', [0, 1, 0], [[hx, hy, -hz], [-hx, hy, -hz], [-hx, hy, hz], [hx, hy, hz]]),
        ('-y', [0, -1, 0], [[-hx, -hy, -hz], [hx, -hy, -hz], [hx, -hy, hz], [-hx, -hy, hz]]),
        ('+z', [0, 0, 1], [[-hx, -hy, hz], [hx, -hy, hz], [hx, hy, hz], [-hx, hy, hz]]),
        ('-z', [0, 0, -1], [[hx, -hy, -hz], [-hx, -hy, -hz], [-hx, hy, -hz], [hx, hy, -hz]]),
    ]
    P, N, UV, T = [], [], [], []
    for key, nrm_loc, corners in faces:
        u0, v0, u1, v1 = get_uv(key)
        base_i = len(P)
        nw = R @ np.asarray(nrm_loc, dtype=float)
        for pt in corners:
            P.append(c + R @ np.asarray(pt, dtype=float))
            N.append(nw)
        UV.extend([[u0, v1], [u1, v1], [u1, v0], [u0, v0]])
        T.append([base_i + 0, base_i + 1, base_i + 2])
        T.append([base_i + 0, base_i + 2, base_i + 3])
    mesh.add_raw(P, N, UV, T)


def add_bite_stage_patch(mesh, eval_fn, s0_fn, s1_fn, uv_top, uv_bot, uv_crumb,
                         cap_s0_crumb=True, cap_s1_crumb=True, n_u=17, n_s=7):
    """Sculpt one seamless progressive bite chunk over u in [-1..1] and s in [s0(u)..s1(u)].
       eval_fn(u, s) -> (pt_top_xyz, pt_bot_xyz, uv_norm_xy) where pt_top and pt_bot meet at u = -1 and u = +1!
       Shares exact vertices along s0(u) and s1(u) with adjacent bite stages (0 gap when whole) and caps internal
       bite boundaries with scalloped baked-crumb cross-section walls!
    """
    us = np.linspace(-1.0, 1.0, n_u)
    t_s = np.linspace(0.0, 1.0, n_s)
    tu0, tv0, tu1, tv1 = uv_top
    bu0, bv0, bu1, bv1 = uv_bot
    cu0, cv0, cu1, cv1 = uv_crumb

    for is_top, uv_r in ((True, (tu0, tv0, tu1, tv1)), (False, (bu0, bv0, bu1, bv1))):
        ru0, rv0, ru1, rv1 = uv_r
        P_grid = np.zeros((n_s, n_u, 3), dtype=float)
        UV_grid = np.zeros((n_s, n_u, 2), dtype=np.float32)
        for i, ts in enumerate(t_s):
            for j, u in enumerate(us):
                s = s0_fn(u) * (1.0 - ts) + s1_fn(u) * ts
                pt_t, pt_b, (un, vn) = eval_fn(u, s)
                P_grid[i, j] = pt_t if is_top else pt_b
                UV_grid[i, j] = [ru0 + un * (ru1 - ru0), rv1 - vn * (rv1 - rv0)]
        P_f = P_grid.reshape(-1, 3)
        UV_f = UV_grid.reshape(-1, 2)
        T_list = []
        for i in range(n_s - 1):
            for j in range(n_u - 1):
                a = i * n_u + j
                b = a + 1
                c = (i + 1) * n_u + j + 1
                d = (i + 1) * n_u + j
                if is_top:
                    T_list.append([a, b, c])
                    T_list.append([a, c, d])
                else:
                    T_list.append([a, c, b])
                    T_list.append([a, d, c])
        T_arr = np.array(T_list, dtype=np.int64)
        # Ensure outward normal (+X for top crust, -X for underside)
        mid_t = T_arr[len(T_arr) // 2]
        fn_m = np.cross(P_f[mid_t[1]] - P_f[mid_t[0]], P_f[mid_t[2]] - P_f[mid_t[0]])
        want_x = 1.0 if is_top else -1.0
        if fn_m[0] * want_x < 0:
            T_arr = T_arr[:, [0, 2, 1]]
        N_f = compute_smooth_normals(P_f, T_arr)
        mesh.add_raw(P_f, N_f, UV_f, T_arr)

    # Scalloped porous bread-crumb interior bite walls along s0(u) and/or s1(u)!
    for is_front, do_cap, s_fn in ((False, cap_s0_crumb, s0_fn), (True, cap_s1_crumb, s1_fn)):
        if not do_cap:
            continue
        Pw, UVw = [], []
        for j, u in enumerate(us):
            s = s_fn(u)
            pt_t, pt_b, _ = eval_fn(u, s)
            uu = cu0 + 0.5 * (u + 1.0) * (cu1 - cu0)
            Pw.append(pt_b)
            UVw.append([uu, cv1])
            Pw.append(0.5 * (pt_b + pt_t) + np.array([0.0, 0.0, (0.0012 if is_front else -0.0012) * (1.0 - u * u)]))
            UVw.append([uu, 0.5 * (cv0 + cv1)])
            Pw.append(pt_t)
            UVw.append([uu, cv0])
        Pw = np.array(Pw, dtype=float)
        UVw = np.array(UVw, dtype=np.float32)
        Tw = []
        for j in range(n_u - 1):
            b0, m0, t0 = 3 * j, 3 * j + 1, 3 * j + 2
            b1, m1, t1 = 3 * (j + 1), 3 * (j + 1) + 1, 3 * (j + 1) + 2
            Tw.extend([[b0, b1, m1], [b0, m1, m0], [m0, m1, t1], [m0, t1, t0]])
        Tw = np.array(Tw, dtype=np.int64)
        mid_w = Tw[len(Tw) // 2]
        fn_w = np.cross(Pw[mid_w[1]] - Pw[mid_w[0]], Pw[mid_w[2]] - Pw[mid_w[0]])
        want_z = 1.0 if is_front else -1.0
        if fn_w[2] * want_z < 0:
            Tw = Tw[:, [0, 2, 1]]
        Nw = compute_smooth_normals(Pw, Tw)
        mesh.add_raw(Pw, Nw, UVw, Tw)


# ==============================================================================
# Reusable Scene-Graph Return Contract:
#   scene_spec = {
#     'root_name': str,
#     'root_mesh': (P, N, UV, T) or None,   # None for empty FoodRoot!
#     'children': [
#        {'name': str, 'mesh': (P, N, UV, T), 'translation': [tx, ty, tz], 'extras': dict_or_None},
#        ...
#     ]
#   }
# ==============================================================================
def single_node_scene(pid, mesh_obj):
    return {
        'root_name': pid,
        'root_mesh': mesh_obj.finalize(),
        'children': [],
    }


def flatten_scene_meshes(scene_spec, hidden_names=None):
    """Combine visible nodes of scene_spec into world-space (P, N, UV, T) for stats & thumbnail rasterization."""
    hidden = set(hidden_names or ())
    Ps, Ns, UVs, Ts = [], [], [], []
    v_off = 0
    if scene_spec['root_mesh'] is not None and scene_spec['root_name'] not in hidden:
        P0, N0, UV0, T0 = scene_spec['root_mesh']
        Ps.append(P0)
        Ns.append(N0)
        UVs.append(UV0)
        Ts.append(T0 + v_off)
        v_off += len(P0)
    for ch in scene_spec['children']:
        if ch['name'] in hidden:
            continue
        Pc, Nc, UVc, Tc = ch['mesh']
        tr = np.asarray(ch.get('translation', [0.0, 0.0, 0.0]), dtype=float)
        Ps.append(Pc + tr)
        Ns.append(Nc)
        UVs.append(UVc)
        Ts.append(Tc + v_off)
        v_off += len(Pc)
    if not Ps:
        return np.zeros((0, 3)), np.zeros((0, 3)), np.zeros((0, 2), dtype=np.float32), np.zeros((0, 3), dtype=np.int64)
    return np.vstack(Ps), np.vstack(Ns), np.vstack(UVs), np.vstack(Ts)


# ==============================================================================
# Shared Artwork Helpers for Tandoori Naan & Spiced Masala Chai
# ==============================================================================
def paint_tandoori_naan_hero(atlas, half='bot', seed=4201):
    atlas.set_hero_base('paper.parchment', tint=(0.94, 0.68, 0.34), contrast=1.22, metallic=0.0,
                        rough_bias=-0.10, rough_scale=0.85, repeat_y=2.0, repeat_x=2.0, half=half)
    naan_im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    nd = ImageDraw.Draw(naan_im)
    rng = np.random.default_rng(seed)
    nd.ellipse([10, 10, 246, 246], outline=(168, 94, 28, 175), width=14)
    for _ in range(36):
        bx, by = int(rng.integers(24, 232)), int(rng.integers(24, 232))
        br = int(rng.integers(6, 18))
        nd.ellipse([bx - br, by - br, bx + br, by + br], fill=(172, 94, 28, 170))
        if br > 10:
            nd.ellipse([bx - br // 2, by - br // 2, bx + br // 2, by + br // 2], fill=(82, 36, 14, 190))
    for _ in range(54):
        sx, sy = int(rng.integers(18, 238)), int(rng.integers(18, 238))
        col = (30, 24, 20, 225) if rng.random() < 0.6 else (76, 132, 46, 210)
        nd.ellipse([sx - 2, sy - 2, sx + 2, sy + 2], fill=col)
    atlas.overlay_hero_art(naan_im, met_val=0.0, rough_val=0.50, bump_strength=2.6, half=half)


def paint_spiced_chai_hero(atlas, half='bot'):
    atlas.set_hero_base('paper.parchment', tint=(0.78, 0.50, 0.26), contrast=0.75, metallic=0.0,
                        rough_bias=-0.55, rough_scale=0.35, repeat_y=1.0, repeat_x=1.0, half=half)
    ch_im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    cd = ImageDraw.Draw(ch_im)
    # Frothy cream meniscus ring + cinnamon/cardamom spice specks + warm specular highlight
    cd.ellipse([8, 8, 248, 248], outline=(238, 208, 162, 225), width=16)
    cd.ellipse([22, 22, 234, 234], outline=(214, 168, 110, 180), width=8)
    rng = np.random.default_rng(5510)
    for _ in range(36):
        ang = float(rng.uniform(0, 2 * math.pi))
        rad = float(rng.uniform(18, 108))
        px, py = int(128 + rad * math.cos(ang)), int(128 + rad * math.sin(ang))
        col = (112, 54, 22, 210) if rng.random() < 0.7 else (86, 112, 48, 195)
        cd.ellipse([px - 2, py - 2, px + 2, py + 2], fill=col)
    cd.ellipse([72, 62, 126, 102], fill=(252, 236, 206, 145))
    atlas.overlay_hero_art(ch_im, met_val=0.04, rough_val=0.10, bump_strength=1.2, half=half)


# ==============================================================================
# 1. brass_astrolabe (grip: "flat", hand: "R", upright: [1, 0, 0])
# ==============================================================================
def build_brass_astrolabe():
    atlas = PbrAtlas512()
    atlas.set_hero_base('armor.lamellar.bronze', tint=(1.18, 0.96, 0.52), contrast=1.10, metallic=0.92,
                        rough_bias=-0.30, rough_scale=0.65, repeat_y=1.0, repeat_x=1.0, half='top')
    tym = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    tym_m = Image.new('L', (256, 256), 225)
    tym_r = Image.new('L', (256, 256), 72)
    td = ImageDraw.Draw(tym)
    niello = (36, 30, 24, 225)
    teal = (28, 146, 138, 220)
    bright_gold = (248, 214, 118, 240)
    for rad, col, w in ((118, niello, 3), (104, bright_gold, 2), (82, niello, 2), (56, teal, 2), (32, niello, 2)):
        td.ellipse([128 - rad, 128 - rad, 128 + rad, 128 + rad], outline=col, width=w)
    for k in range(1, 7):
        rr = k * 15
        cy = 128 - 32 + k * 4
        td.ellipse([128 - rr, cy - rr, 128 + rr, cy + rr], outline=niello, width=2)
    for k in range(36):
        a = 2.0 * math.pi * k / 36.0
        r_in = 104 if (k % 3 == 0) else 110
        td.line([(128 + r_in * math.cos(a), 128 + r_in * math.sin(a)),
                 (128 + 120 * math.cos(a), 128 + 120 * math.sin(a))], fill=niello, width=2)
    for k in range(12):
        a = 2.0 * math.pi * k / 12.0
        td.line([(128 + 20 * math.cos(a), 128 + 20 * math.sin(a)),
                 (128 + 102 * math.cos(a), 128 + 102 * math.sin(a))], fill=(52, 42, 28, 175), width=1)
    td.ellipse([116, 116, 140, 140], fill=teal, outline=bright_gold, width=2)
    atlas.overlay_hero_art(tym, bump_strength=3.2, met_pil=tym_m, rough_pil=tym_r, half='top')

    atlas.set_hero_base('armor.lamellar.bronze', tint=(1.12, 0.90, 0.48), contrast=1.08, metallic=0.90,
                        rough_bias=-0.26, rough_scale=0.68, repeat_y=1.0, repeat_x=1.0, half='bot')
    bkp = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    bd = ImageDraw.Draw(bkp)
    for rad in (116, 98, 80):
        bd.ellipse([128 - rad, 128 - rad, 128 + rad, 128 + rad], outline=niello, width=2)
    bd.rectangle([78, 78, 178, 178], outline=niello, width=2)
    bd.line([(20, 128), (236, 128)], fill=niello, width=2)
    bd.line([(128, 20), (128, 236)], fill=niello, width=2)
    atlas.overlay_hero_art(bkp, met_val=0.88, rough_val=0.32, bump_strength=2.6, half='bot')

    uv_brass = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.22, 1.00, 0.56), metallic=0.94, rough_bias=-0.34)
    uv_gilt = atlas.set_slot(1, 'jimjam/three-wheels-zari', tint=(1.15, 0.98, 0.62), metallic=0.90, rough_bias=-0.28)
    uv_copper = atlas.set_slot(2, 'dalab/cahokia-copper-repousse', tint=(1.10, 0.76, 0.55), metallic=0.90, rough_bias=-0.26)
    uv_teal = atlas.set_slot(3, 'roof.tile.zsolnay.teal', tint=(0.75, 1.12, 1.08), rough_bias=-0.35)
    uv_silver = atlas.set_slot(4, 'metal.paktong.brushed', tint=(0.96, 0.98, 1.02), metallic=0.92, rough_bias=-0.32)

    m = SculptMesh()
    add_polar_disc(m, [0.002, 0.0, 0.0], 'x', 0.118, PbrAtlas512.UV_HERO_BOT, n_seg=28, n_rad=1, flip_normal=True)
    add_lathe(m, [0.0, 0.0, 0.0], 'x', [
        (0.002, 0.118), (0.004, 0.121), (0.015, 0.121), (0.018, 0.119), (0.018, 0.105), (0.010, 0.104),
    ], uv_brass, n_sides=28, flute_amp=0.006, flute_freq=14)
    add_polar_disc(m, [0.0105, 0.0, 0.0], 'x', 0.105, PbrAtlas512.UV_HERO_TOP, n_seg=28, n_rad=2, camber=0.0008)

    add_torus_ring(m, [0.0152, 0.0, 0.0], 0.097, 0.0042, 0.0022, uv_gilt, axis='x', n_seg=24, n_sides=6)
    add_torus_ring(m, [0.0156, -0.012, 0.022], 0.064, 0.0048, 0.0024, uv_copper, axis='x', n_seg=22, n_sides=6)
    sweep_curve(m, [[0.0150, y, 0.0] for y in np.linspace(-0.096, 0.096, 5)], 0.0032, 0.0018, uv_brass, n_sides=6, cap0=False, cap1=False)
    sweep_curve(m, [[0.0150, 0.0, z] for z in np.linspace(-0.096, 0.096, 5)], 0.0032, 0.0018, uv_brass, n_sides=6, cap0=False, cap1=False)
    star_specs = [
        (0.35, 0.095, 0.056), (1.15, 0.095, 0.058), (2.05, 0.095, 0.054), (2.85, 0.095, 0.060),
        (3.75, 0.095, 0.055), (4.55, 0.095, 0.058), (5.35, 0.095, 0.052), (0.80, 0.062, 0.026),
    ]
    for ang, r0, r1 in star_specs:
        pts_sp = [[0.0155, (r0 + (r1 - r0) * s) * math.cos(ang + 0.14 * math.sin(math.pi * s)),
                   (r0 + (r1 - r0) * s) * math.sin(ang + 0.14 * math.sin(math.pi * s))] for s in (0.0, 0.5, 1.0)]
        sweep_curve(m, pts_sp, [0.0042, 0.0026, 0.0007], [0.0018, 0.0015, 0.0006], uv_silver, n_sides=6)

    al_ang = math.radians(36.0)
    ca, sa = math.cos(al_ang), math.sin(al_ang)
    al_pts = [[0.0198, s * ca, s * sa] for s in np.linspace(-0.114, 0.114, 9)]
    sweep_curve(m, al_pts, [0.0035, 0.0075, 0.0085, 0.010, 0.014, 0.010, 0.0085, 0.0075, 0.0035], 0.0022, uv_silver, n_sides=8)
    R_al = rot_x(36.0)
    for sgn in (-1.0, 1.0):
        s_pos = sgn * 0.084
        add_oriented_box(m, [0.0245, s_pos * ca, s_pos * sa], [0.0095, 0.0030, 0.015], uv_brass, R=R_al)
    add_lathe(m, [0.0, 0.0, 0.0], 'x', [(0.0005, 0.011), (0.022, 0.012), (0.0255, 0.008), (0.0275, 0.004)],
              uv_teal, n_sides=12, cap0=True, cap1=True)

    kursi_arch, kursi_ry = [], []
    for u in np.linspace(0.0, 1.0, 9):
        kursi_arch.append([0.0095, 0.0, 0.116 + 0.030 * u])
        kursi_ry.append(max(0.008, 0.048 * (1.0 - 0.68 * (u ** 1.35) + 0.10 * math.sin(3.0 * math.pi * u))))
    sweep_curve(m, kursi_arch, kursi_ry, 0.0062, uv_gilt, n_sides=10)
    for sy in (-1.0, 1.0):
        vol = [[0.0095, sy * 0.046, 0.115], [0.0095, sy * 0.036, 0.128], [0.0095, sy * 0.018, 0.140], [0.0095, sy * 0.007, 0.147]]
        sweep_curve(m, vol, [0.0055, 0.0050, 0.0042, 0.0032], 0.0055, uv_brass, n_sides=8)
    sweep_curve(m, [[0.0095, 0.0, 0.142], [0.0095, 0.0, 0.151]], [0.009, 0.006], [0.007, 0.005], uv_brass, n_sides=10)
    add_torus_ring(m, [0.0095, 0.0, 0.155], 0.0105, 0.0026, 0.0026, uv_brass, axis='x', n_seg=20, n_sides=8)

    entry = {
        'id': 'brass_astrolabe',
        'label': 'Jamtokku Calamine-Brass Planispheric Astrolabe',
        'hand': 'R',
        'kind': 'tool',
        'glb': 'pieces/props/brass_astrolabe.glb',
        'grip': 'flat',
        'upright': [1, 0, 0],
        'people': 'jimjam',
        'culture_label': 'Jimjam',
        'subset': 'Skywatch Civic & Trade Props',
        'src': 'procedural_pbr_skywatch_trades',
    }
    return single_node_scene('brass_astrolabe', m), atlas.encode_blobs(), entry


# ==============================================================================
# 2. brass_spyglass (grip: "fist", hand: "R")
# ==============================================================================
def build_brass_spyglass():
    atlas = PbrAtlas512()
    atlas.set_hero_base('leather.polished', tint=(0.68, 0.22, 0.24), contrast=1.15, metallic=0.02,
                        rough_bias=-0.12, rough_scale=0.80, repeat_y=2.0, repeat_x=2.0, half='top')
    lth = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    ld = ImageDraw.Draw(lth)
    gold_st = (232, 188, 78, 235)
    for y_band in (22, 34, 222, 234):
        ld.line([(0, y_band), (256, y_band)], fill=gold_st, width=3)
    for x_st in range(8, 256, 14):
        ld.line([(x_st, 14), (x_st + 7, 14)], fill=gold_st, width=2)
        ld.line([(x_st, 242), (x_st + 7, 242)], fill=gold_st, width=2)
        ld.line([(128, x_st), (128, x_st + 7)], fill=(45, 14, 16, 210), width=3)
    ld.ellipse([96, 96, 160, 160], outline=gold_st, width=3)
    ld.ellipse([112, 112, 144, 144], outline=gold_st, width=2)
    atlas.overlay_hero_art(lth, met_val=0.72, rough_val=0.36, bump_strength=2.8, half='top')

    atlas.set_hero_base('glass.moonglass.leaded', tint=(0.18, 0.78, 0.66), contrast=1.25, metallic=0.15,
                        rough_bias=-0.55, rough_scale=0.35, repeat_y=1.0, repeat_x=1.0, half='bot')
    lns = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    lnd = ImageDraw.Draw(lns)
    for r_c, col in ((120, (12, 54, 48, 230)), (96, (22, 118, 98, 215)), (68, (46, 186, 152, 200)), (38, (110, 235, 205, 180))):
        lnd.ellipse([128 - r_c, 128 - r_c, 128 + r_c, 128 + r_c], fill=col)
    lnd.ellipse([66, 54, 134, 108], fill=(220, 255, 245, 215))
    lnd.ellipse([148, 152, 178, 176], fill=(160, 245, 220, 160))
    atlas.overlay_hero_art(lns, met_val=0.25, rough_val=0.06, bump_strength=1.2, half='bot')

    uv_brass = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.24, 1.02, 0.56), metallic=0.95, rough_bias=-0.38)
    uv_knurl = atlas.set_slot(1, 'jimjam/three-wheels-zari', tint=(1.16, 0.96, 0.52), metallic=0.92, rough_bias=-0.24, repeat=2.0)
    uv_dark_b = atlas.set_slot(2, 'dalab/cahokia-copper-repousse', tint=(0.88, 0.66, 0.42), metallic=0.88, rough_bias=-0.22)

    m = SculptMesh()
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.026, 0.0218), (-0.022, 0.0222), (0.090, 0.0222), (0.094, 0.0218)
    ], PbrAtlas512.UV_HERO_TOP, n_sides=28)
    for y0, y1 in ((-0.036, -0.023), (0.091, 0.104)):
        add_lathe(m, [0.0, 0.0, 0.0], 'y', [
            (y0, 0.0205), (y0 + 0.002, 0.0236, 1.0), (y1 - 0.002, 0.0236, 1.0), (y1, 0.0205)
        ], uv_knurl, n_sides=28, flute_amp=0.022, flute_freq=24)

    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.098, 0.009), (-0.100, 0.0185), (-0.094, 0.0195), (-0.086, 0.0145), (-0.078, 0.0158), (-0.035, 0.0158),
    ], uv_brass, n_sides=24)
    add_polar_disc(m, [0.0, -0.0975, 0.0], 'y', 0.0095, PbrAtlas512.UV_HERO_BOT, n_seg=20, n_rad=2, camber=-0.0012, flip_normal=True)

    draws = [
        (0.102, 0.154, 0.0192, 0.0208),
        (0.152, 0.204, 0.0170, 0.0186),
        (0.202, 0.246, 0.0154, 0.0242),
    ]
    for d_idx, (ya, yb, r_tube, r_col) in enumerate(draws):
        if d_idx < 2:
            add_lathe(m, [0.0, 0.0, 0.0], 'y', [
                (ya, r_tube), (yb - 0.010, r_tube), (yb - 0.009, r_col, 1.0), (yb - 0.001, r_col, 1.0), (yb, r_tube * 0.90)
            ], uv_brass, n_sides=26, flute_amp=0.018, flute_freq=22)
        else:
            add_lathe(m, [0.0, 0.0, 0.0], 'y', [
                (ya, r_tube), (ya + 0.018, r_tube), (ya + 0.028, 0.0225), (yb - 0.008, r_col), (yb, r_col)
            ], uv_brass, n_sides=28)

    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (0.244, 0.0242), (0.246, 0.0262, 1.0), (0.254, 0.0265), (0.277, 0.0285),
        (0.280, 0.0278), (0.279, 0.0252), (0.258, 0.0242),
    ], uv_brass, n_sides=28, flute_amp=0.014, flute_freq=24)
    add_torus_ring(m, [0.0, 0.260, 0.0], 0.0236, 0.0016, 0.0020, uv_dark_b, axis='y', n_seg=24, n_sides=6)
    add_polar_disc(m, [0.0, 0.259, 0.0], 'y', 0.0238, PbrAtlas512.UV_HERO_BOT, n_seg=28, n_rad=3, camber=0.0042)

    entry = {
        'id': 'brass_spyglass',
        'label': 'Jamtokku Collapsible Leather-Bound Brass Spyglass',
        'hand': 'R',
        'kind': 'tool',
        'glb': 'pieces/props/brass_spyglass.glb',
        'grip': 'fist',
        'people': 'jimjam',
        'culture_label': 'Jimjam',
        'subset': 'Skywatch Civic & Trade Props',
        'src': 'procedural_pbr_skywatch_trades',
    }
    return single_node_scene('brass_spyglass', m), atlas.encode_blobs(), entry


# ==============================================================================
# 3. chai_kettle (grip: "fist", hand: "R", hang: [0, 0, 1])
# ==============================================================================
def build_chai_kettle():
    atlas = PbrAtlas512()
    atlas.set_hero_base('dalab/cahokia-copper-repousse', tint=(1.16, 0.72, 0.52), contrast=1.18, metallic=0.92,
                        rough_bias=-0.28, rough_scale=0.62, repeat_y=1.5, repeat_x=2.0, half='top')
    ktl = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    ktl_m = Image.new('L', (256, 256), 238)
    ktl_r = Image.new('L', (256, 256), 68)
    kd = ImageDraw.Draw(ktl)
    brass_c = (238, 198, 96, 240)
    patina = (58, 32, 22, 185)
    kd.rectangle([0, 28, 256, 62], fill=(224, 182, 84, 225))
    kd.line([(0, 28), (256, 28)], fill=patina, width=3)
    kd.line([(0, 62), (256, 62)], fill=patina, width=3)
    for x_p in range(16, 256, 32):
        kd.ellipse([x_p - 10, 34, x_p + 10, 56], outline=patina, width=2)
        kd.ellipse([x_p - 4, 40, x_p + 4, 50], fill=(42, 152, 142, 220))
    kd.rectangle([0, 212, 256, 246], fill=brass_c)
    atlas.overlay_hero_art(ktl, bump_strength=3.0, met_pil=ktl_m, rough_pil=ktl_r, half='top')

    uv_brass = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.22, 1.00, 0.55), metallic=0.94, rough_bias=-0.35)
    uv_copper = atlas.set_slot(1, 'dalab/cahokia-copper-repousse', tint=(1.15, 0.70, 0.50), metallic=0.92, rough_bias=-0.26)
    uv_walnut = atlas.set_slot(2, 'wood.kundal.abysslac', tint=(0.88, 0.58, 0.38), contrast=1.15, rough_bias=-0.12)
    uv_dark = atlas.set_slot(3, 'metal.steel.hammered', tint=(0.18, 0.14, 0.12), metallic=0.3, rough_bias=0.15)

    m = SculptMesh()
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.044, 0.0085), (-0.040, 0.0130, 1.0), (-0.018, 0.0142, 1.0),
        (0.0, 0.0150, 1.0), (0.018, 0.0142, 1.0), (0.040, 0.0130, 1.0), (0.044, 0.0085),
    ], uv_walnut, n_sides=12, cap0=True, cap1=True, flute_amp=0.04, flute_freq=6)
    for sy in (-1.0, 1.0):
        add_torus_ring(m, [0.0, sy * 0.043, 0.0], 0.0115, 0.0032, 0.0035, uv_brass, axis='y', n_seg=12, n_sides=6)
        bail_pts = [
            [0.0, sy * 0.042, 0.000], [0.0, sy * 0.060, 0.008], [0.0, sy * 0.070, 0.032],
            [0.0, sy * 0.072, 0.064], [0.0, sy * 0.064, 0.092],
        ]
        sweep_curve(m, bail_pts, [0.0045, 0.0052, 0.0055, 0.0055, 0.0065], 0.0038, uv_brass, n_sides=8)
        sweep_curve(m, [[0.0, sy * 0.056, 0.094], [0.0, sy * 0.068, 0.090]], [0.014, 0.009], [0.012, 0.008], uv_brass, n_sides=8)

    add_lathe(m, [0.0, 0.0, 0.0], 'z', [
        (0.220, 0.056, 0.0), (0.214, 0.062, 0.0), (0.206, 0.054, 0.2), (0.194, 0.076, 0.8),
        (0.172, 0.092, 1.0), (0.148, 0.094, 1.0), (0.122, 0.085, 0.9), (0.100, 0.068, 0.4),
        (0.088, 0.052, 0.0), (0.082, 0.058, 0.0), (0.078, 0.050, 0.0), (0.068, 0.032, 0.0),
        (0.064, 0.009, 0.0), (0.057, 0.015, 0.0), (0.052, 0.005, 0.0),
    ], PbrAtlas512.UV_HERO_TOP, n_sides=24, cap0=True, cap1=True, flute_amp=0.032, flute_freq=12)

    add_torus_ring(m, [0.0, 0.0, 0.083], 0.056, 0.0035, 0.0035, uv_brass, axis='z', n_seg=20, n_sides=6)
    add_torus_ring(m, [0.0, 0.0, 0.217], 0.059, 0.0040, 0.0035, uv_brass, axis='z', n_seg=20, n_sides=6)

    spout_pts = [
        [0.0, 0.072, 0.162], [0.0, 0.102, 0.158], [0.0, 0.132, 0.142],
        [0.0, 0.155, 0.114], [0.0, 0.172, 0.086], [0.0, 0.184, 0.073], [0.0, 0.192, 0.070],
    ]
    spout_r = [0.024, 0.019, 0.015, 0.0125, 0.0108, 0.0098, 0.0105]
    sweep_curve(m, spout_pts, spout_r, spout_r, uv_brass, n_sides=12, cap0=False, cap1=True, flute_amp=0.03, flute_freq=6)
    add_torus_ring(m, [0.0, 0.144, 0.128], 0.0145, 0.0030, 0.0030, uv_copper, axis='y', n_seg=14, n_sides=6)
    add_polar_disc(m, [0.0, 0.193, 0.070], 'y', 0.0075, uv_dark, n_seg=12, n_rad=1)

    entry = {
        'id': 'chai_kettle',
        'label': 'Jamtokku Fluted Copper-and-Brass Masala Chai Kettle',
        'hand': 'R',
        'kind': 'tool',
        'glb': 'pieces/props/chai_kettle.glb',
        'grip': 'fist',
        'hang': [0, 0, 1],
        'hang_clear': [0.095, 0.06, 0.22],
        'people': 'jimjam',
        'culture_label': 'Jimjam',
        'subset': 'Skywatch Civic & Trade Props',
        'src': 'procedural_pbr_skywatch_trades',
    }
    return single_node_scene('chai_kettle', m), atlas.encode_blobs(), entry


# ==============================================================================
# 4. serving_tray (MULTI-NODE: Tray + Slot_Cup_0, Slot_Cup_1, Slot_Food_0, Slot_Food_1)
# ==============================================================================
def build_serving_tray():
    atlas = PbrAtlas512()
    # Top Hero: Chased calamine-brass thali serving tray floor (diameter 0.36 m -> r = 0.18 m)
    atlas.set_hero_base('armor.lamellar.bronze', tint=(1.22, 1.00, 0.54), contrast=1.12, metallic=0.93,
                        rough_bias=-0.34, rough_scale=0.62, repeat_y=1.0, repeat_x=1.0, half='top')
    tr_im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    td = ImageDraw.Draw(tr_im)
    chase_dk = (92, 62, 22, 195)
    chase_hi = (252, 224, 134, 220)
    for r_c in (118, 108, 82, 54, 26):
        td.ellipse([128 - r_c, 128 - r_c, 128 + r_c, 128 + r_c], outline=chase_dk, width=2)
    for k in range(16):
        a0 = 2.0 * math.pi * k / 16.0
        a1 = 2.0 * math.pi * (k + 0.5) / 16.0
        px, py = 128 + 68 * math.cos(a1), 128 + 68 * math.sin(a1)
        td.line([(128 + 26 * math.cos(a0), 128 + 26 * math.sin(a0)), (px, py)], fill=chase_hi, width=2)
        td.line([(px, py), (128 + 26 * math.cos(a0 + 2.0 * math.pi / 16.0), 128 + 26 * math.sin(a0 + 2.0 * math.pi / 16.0))],
                fill=chase_dk, width=2)
    atlas.overlay_hero_art(tr_im, met_val=0.92, rough_val=0.26, bump_strength=3.0, half='top')

    # Bottom Hero: Blistered golden tandoori naan crust
    paint_tandoori_naan_hero(atlas, half='bot', seed=4201)

    uv_brass = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.22, 1.00, 0.55), metallic=0.94, rough_bias=-0.34)
    uv_glass = atlas.set_slot(1, 'glass.moonglass.leaded', tint=(0.86, 0.92, 0.94), metallic=0.12, rough_bias=-0.52)
    uv_chai = atlas.set_slot(2, 'paper.parchment', tint=(0.76, 0.48, 0.25), contrast=0.7, rough_bias=-0.55)
    uv_copper = atlas.set_slot(3, 'dalab/cahokia-copper-repousse', tint=(1.12, 0.72, 0.50), metallic=0.90, rough_bias=-0.28)

    # Node 0 (Tray): Permanent Ø 0.36 m (r = 0.18 m) chased brass thali tray, underside centered at [0, 0, 0], +X up!
    m_tray = SculptMesh()
    add_polar_disc(m_tray, [0.0, 0.0, 0.0], 'x', 0.146, uv_brass, n_seg=36, n_rad=1, flip_normal=True)
    add_lathe(m_tray, [0.0, 0.0, 0.0], 'x', [
        (0.000, 0.146, 0.0),
        (0.004, 0.162, 0.2),
        (0.020, 0.179, 1.0),
        (0.023, 0.180, 1.0),
        (0.022, 0.172, 0.8),
        (0.006, 0.156, 0.0),
    ], uv_brass, n_sides=36, flute_amp=0.015, flute_freq=18)
    add_polar_disc(m_tray, [0.006, 0.0, 0.0], 'x', 0.157, PbrAtlas512.UV_HERO_TOP, n_seg=36, n_rad=3, camber=0.0005)

    def make_local_chai_cup():
        """Local cutting-chai glass standing along +X from local [0, 0, 0]."""
        mc = SculptMesh()
        add_lathe(mc, [0.0, 0.0, 0.0], 'x', [
            (0.000, 0.026, 0.0), (0.004, 0.023, 0.5), (0.028, 0.0255, 1.0), (0.030, 0.0245, 0.0)
        ], uv_copper, n_sides=16, cap0=True, flute_amp=0.03, flute_freq=8)
        add_lathe(mc, [0.0, 0.0, 0.0], 'x', [
            (0.004, 0.022, 0.8), (0.042, 0.025, 1.0), (0.080, 0.030, 1.0),
            (0.084, 0.0305, 0.4), (0.083, 0.028, 0.2), (0.068, 0.0265, 0.2),
        ], uv_glass, n_sides=16, flute_amp=0.032, flute_freq=12)
        add_torus_ring(mc, [0.082, 0.0, 0.0], 0.0295, 0.0016, 0.0018, uv_brass, axis='x', n_seg=16, n_sides=6)
        add_polar_disc(mc, [0.070, 0.0, 0.0], 'x', 0.0268, uv_chai, n_seg=16, n_rad=2, camber=0.0012)
        return mc.finalize()

    def make_local_naan_wedge(rot_deg):
        """Local folded tandoori naan wedge resting at local [0, 0, 0] and rising along +X."""
        mn = SculptMesh()
        Rx = rot_x(rot_deg)
        fold_pts, r_w, r_t = [], [], []
        for u in np.linspace(-1.0, 1.0, 9):
            ang_f = u * 1.15
            lx = 0.018 + 0.014 * math.cos(ang_f) - 0.004 * (u ** 2)
            ly = 0.038 * math.sin(ang_f)
            lz = 0.011 * (1.0 - u * u)
            p_loc = Rx @ np.array([0.0, ly, lz])
            fold_pts.append([lx, p_loc[1], p_loc[2]])
            r_w.append(0.056 * (1.0 - 0.32 * (u * u)))
            r_t.append(0.0090 * (1.0 - 0.20 * (u * u)))
        sweep_curve(mn, fold_pts, r_w, r_t, PbrAtlas512.UV_HERO_BOT, n_sides=12, cap0=True, cap1=True)
        return mn.finalize()

    cup_mesh = make_local_chai_cup()
    children = [
        {
            'name': 'Slot_Cup_0',
            'mesh': cup_mesh,
            'translation': [0.006, -0.056, 0.058],
            'extras': {'slot': 'cup_0', 'prop_id': 'chai_glass'},
        },
        {
            'name': 'Slot_Cup_1',
            'mesh': cup_mesh,
            'translation': [0.006, 0.056, 0.066],
            'extras': {'slot': 'cup_1', 'prop_id': 'chai_glass'},
        },
        {
            'name': 'Slot_Food_0',
            'mesh': make_local_naan_wedge(-22.0),
            'translation': [0.006, -0.048, -0.062],
            'extras': {'slot': 'food_0', 'prop_id': 'tandoori_naan'},
        },
        {
            'name': 'Slot_Food_1',
            'mesh': make_local_naan_wedge(26.0),
            'translation': [0.011, 0.044, -0.050],
            'extras': {'slot': 'food_1', 'prop_id': 'tandoori_naan'},
        },
    ]

    scene = {
        'root_name': 'Tray',
        'root_mesh': m_tray.finalize(),
        'children': children,
    }
    entry = {
        'id': 'serving_tray',
        'label': 'Jamtokku Engraved Brass Thali Tray with Chai & Naan',
        'hand': 'L',
        'kind': 'tool',
        'glb': 'pieces/props/serving_tray.glb',
        'grip': 'flat',
        'upright': [1, 0, 0],
        'carry': [-0.14, 0.02, 0.28],
        'slots': {
            'Slot_Cup_0': 'chai_glass',
            'Slot_Cup_1': 'chai_glass',
            'Slot_Food_0': 'tandoori_naan',
            'Slot_Food_1': 'tandoori_naan',
        },
        'people': 'jimjam',
        'culture_label': 'Jimjam',
        'subset': 'Skywatch Civic & Trade Props',
        'src': 'procedural_pbr_skywatch_trades',
    }
    return scene, atlas.encode_blobs(), entry


# ==============================================================================
# 5. smith_tongs (MULTI-NODE: Tongs + Slot_Workpiece_0)
# ==============================================================================
def build_smith_tongs():
    atlas = PbrAtlas512()
    yy, xx = np.mgrid[0:256, 0:256].astype(np.float32)
    rr = np.sqrt((xx - 128.0) ** 2 + (yy - 128.0) ** 2) / 120.0
    rr_c = np.clip(rr, 0.0, 1.0)
    r_ch = np.clip(1.00 - 0.08 * (rr_c ** 2.2), 0.0, 1.0)
    g_ch = np.clip(0.95 - 0.42 * (rr_c ** 1.35) - 0.16 * (rr_c ** 3.0), 0.0, 1.0)
    b_ch = np.clip(0.68 * np.exp(-3.2 * (rr_c ** 1.6)) + 0.06, 0.0, 1.0)
    swirl = 0.04 * np.sin(6.0 * np.arctan2(yy - 128.0, xx - 128.0) + 5.0 * rr_c)
    atlas.alb[0:256, 0:256] = np.clip(np.dstack([r_ch + swirl, g_ch + 0.5 * swirl, b_ch]), 0.0, 1.0)
    atlas.rgh[0:256, 0:256] = 0.14 + 0.10 * rr_c
    atlas.met[0:256, 0:256] = 0.05
    atlas.nrm[0:256, 0:256] = height_to_normal(np.clip(1.0 - (rr_c ** 2), 0.0, 1.0), strength=2.5)

    emissive = np.zeros((512, 512, 3), dtype=np.float32)
    emissive[0:256, 0:256] = atlas.alb[0:256, 0:256] * 0.85

    uv_iron = atlas.set_slot(0, 'metal.steel.hammered', tint=(0.38, 0.37, 0.40), contrast=1.25, metallic=0.86, rough_bias=-0.08)
    uv_hot_iron = atlas.set_slot(1, 'metal.steel.hammered', tint=(0.82, 0.44, 0.22), contrast=1.15, metallic=0.72, rough_bias=-0.05)
    uv_brass = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.20, 0.98, 0.52), metallic=0.92, rough_bias=-0.30)
    sx0, sy0, sw, sh = PbrAtlas512.SLOTS[1]
    emissive[sy0:sy0 + sh, sx0:sx0 + sw] = np.array([0.24, 0.06, 0.01], dtype=np.float32)

    # Node 0 (Tongs): 0.56 m permanent forged dark-iron crucible tongs (y = -0.14 .. +0.42)
    m_tongs = SculptMesh()
    for sgn in (-1.0, 1.0):
        ys_r = np.linspace(-0.14, 0.16, 15)
        rein_pts, rz_r, rx_r = [], [], []
        for y in ys_r:
            if y < 0.08:
                z_val = sgn * (0.0125 + 0.008 * max(0.0, (-y) / 0.14) ** 1.4)
            else:
                z_val = sgn * 0.0125 * (1.0 - (y - 0.08) / 0.08)
            x_val = sgn * 0.0045 * max(0.0, (y - 0.09) / 0.07)
            rein_pts.append([x_val, y, z_val])
            rz_r.append(0.0062 + 0.0025 * max(0.0, (y - 0.10) / 0.06))
            rx_r.append(0.0072 + 0.0025 * max(0.0, (y - 0.10) / 0.06))
        sweep_curve(m_tongs, rein_pts, rz_r, rx_r, uv_iron, n_sides=10)
        add_torus_ring(m_tongs, [0.0, -0.136, sgn * 0.021], 0.0065, 0.0032, 0.0032, uv_iron, axis='x', n_seg=12, n_sides=6)

        # Curved pincer jaws clamping Ø 0.08 m (r = 0.040 m) lens blank centered at y = +0.375!
        jaw_pts = [
            [-sgn * 0.0045, 0.160, 0.000],
            [-sgn * 0.0030, 0.195, -sgn * 0.022],
            [0.0,           0.245, -sgn * 0.046],
            [0.0,           0.305, -sgn * 0.053],
            [0.0,           0.352, -sgn * 0.046],
            [0.0,           0.386, -sgn * 0.039],
        ]
        sweep_curve(m_tongs, jaw_pts[:4], [0.0095, 0.0090, 0.0085, 0.0080], [0.0080, 0.0085, 0.0080, 0.0075], uv_iron, n_sides=10)
        sweep_curve(m_tongs, jaw_pts[3:], [0.0082, 0.0078, 0.0065], [0.0078, 0.0110, 0.0125], uv_hot_iron, n_sides=10)
        for sx_c in (-1.0, 1.0):
            claw = [
                [sx_c * 0.006, 0.348, -sgn * 0.046],
                [sx_c * 0.010, 0.375, -sgn * 0.040],
                [sx_c * 0.009, 0.398, -sgn * 0.034],
            ]
            sweep_curve(m_tongs, claw, [0.0048, 0.0042, 0.0032], [0.0042, 0.0038, 0.0030], uv_hot_iron, n_sides=8)

    add_torus_ring(m_tongs, [0.0, -0.095, 0.0], 0.022, 0.0032, 0.0038, uv_iron, axis='y', n_seg=18, n_sides=8)
    add_oriented_box(m_tongs, [0.0, 0.160, 0.0], [0.022, 0.030, 0.028], uv_iron)
    add_lathe(m_tongs, [0.0, 0.160, 0.0], 'x', [
        (-0.015, 0.005), (-0.013, 0.011), (0.013, 0.011), (0.015, 0.005)
    ], uv_brass, n_sides=16, cap0=True, cap1=True)

    # Node 1 (Slot_Workpiece_0): Detachable Ø 0.08 m (r = 0.040 m) glowing incandescent amber glass lens blank!
    m_lens = SculptMesh()
    add_polar_disc(m_lens, [0.0065, 0.0, 0.0], 'x', 0.040, PbrAtlas512.UV_HERO_TOP, n_seg=32, n_rad=3, camber=0.0055)
    add_polar_disc(m_lens, [-0.0065, 0.0, 0.0], 'x', 0.040, PbrAtlas512.UV_HERO_TOP, n_seg=32, n_rad=3, camber=0.0055, flip_normal=True)
    add_lathe(m_lens, [0.0, 0.0, 0.0], 'x', [
        (-0.0065, 0.040), (-0.0025, 0.0412), (0.0025, 0.0412), (0.0065, 0.040)
    ], PbrAtlas512.UV_HERO_TOP, n_sides=32)

    scene = {
        'root_name': 'Tongs',
        'root_mesh': m_tongs.finalize(),
        'children': [
            {
                'name': 'Slot_Workpiece_0',
                'mesh': m_lens.finalize(),
                'translation': [0.0, 0.375, 0.0],
                'extras': {'slot': 'workpiece_0', 'prop_id': 'calamine_lens_blank'},
            }
        ],
    }
    entry = {
        'id': 'smith_tongs',
        'label': 'Jamtokku Crucible Tongs with Glowing Calamine Lens Blank',
        'hand': 'L',
        'kind': 'tool',
        'glb': 'pieces/props/smith_tongs.glb',
        'grip': 'fist',
        'slots': {'Slot_Workpiece_0': 'calamine_lens_blank'},
        'people': 'jimjam',
        'culture_label': 'Jimjam',
        'subset': 'Skywatch Civic & Trade Props',
        'src': 'procedural_pbr_skywatch_trades',
    }
    return scene, atlas.encode_blobs(emissive_arr=emissive), entry


# ==============================================================================
# 6. baker_peel (MULTI-NODE: Peel + Slot_Food_0)
# ==============================================================================
def build_baker_peel():
    atlas = PbrAtlas512()
    atlas.set_hero_base('wood.beam', tint=(1.12, 0.92, 0.68), contrast=1.10, metallic=0.0,
                        rough_bias=0.05, rough_scale=0.90, repeat_y=2.0, repeat_x=1.5, half='top')
    flr = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    fd = ImageDraw.Draw(flr)
    rng = np.random.default_rng(7712)
    for _ in range(55):
        fx, fy = int(rng.integers(20, 236)), int(rng.integers(18, 238))
        frx, fry = int(rng.integers(10, 36)), int(rng.integers(14, 46))
        fd.ellipse([fx - frx, fy - fry, fx + frx, fy + fry], fill=(246, 238, 220, int(rng.integers(32, 85))))
    fd.rectangle([0, 0, 256, 20], fill=(92, 54, 26, 130))
    atlas.overlay_hero_art(flr, met_val=0.0, rough_val=0.88, bump_strength=1.4, half='top')

    paint_tandoori_naan_hero(atlas, half='bot', seed=7715)

    uv_ash = atlas.set_slot(0, 'wood.beam', tint=(1.08, 0.86, 0.62), contrast=1.12, rough_bias=-0.04)
    uv_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.20, 0.98, 0.52), metallic=0.92, rough_bias=-0.30)
    uv_crust = atlas.set_slot(2, 'paper.parchment', tint=(0.86, 0.56, 0.26), contrast=1.15, rough_bias=0.05)

    # Node 0 (Peel): 1.36 m turned ash-wood shaft & flour-dusted wooden blade (y = -0.43 .. +0.93)
    m_peel = SculptMesh()
    shaft_hr = [
        (-0.406, 0.008), (-0.398, 0.021), (-0.384, 0.0145), (-0.365, 0.0175),
        (-0.345, 0.0162), (-0.020, 0.0168), (0.000, 0.0178), (0.025, 0.0168),
        (0.500, 0.0162), (0.565, 0.0175), (0.618, 0.0195),
    ]
    add_lathe(m_peel, [0.0, 0.0, 0.0], 'y', shaft_hr, uv_ash, n_sides=18, cap0=True, cap1=False)
    add_torus_ring(m_peel, [0.0, -0.415, 0.0], 0.0120, 0.0028, 0.0028, uv_brass, axis='x', n_seg=16, n_sides=6)

    add_lathe(m_peel, [0.0, 0.0, 0.0], 'y', [
        (0.578, 0.0178), (0.582, 0.0205), (0.616, 0.0215), (0.620, 0.0195)
    ], uv_brass, n_sides=18)
    add_oriented_box(m_peel, [0.0, 0.634, 0.0], [0.0155, 0.040, 0.088], uv_brass)
    for z_rv in (-0.028, 0.0, 0.028):
        add_lathe(m_peel, [0.0, 0.636, z_rv], 'x', [(-0.0095, 0.004), (0.0095, 0.004)], uv_brass, n_sides=8, cap0=True, cap1=True)

    peel_stations = [
        (0.618, 0.036, 0.0075), (0.642, 0.088, 0.0068), (0.675, 0.120, 0.0062), (0.740, 0.125, 0.0060),
        (0.835, 0.124, 0.0058), (0.895, 0.112, 0.0045), (0.922, 0.082, 0.0024), (0.930, 0.044, 0.0012),
    ]
    cs_s = np.linspace(0.0, 2.0 * math.pi, 16, endpoint=False)
    rings_p = np.zeros((len(peel_stations), 16, 3), dtype=float)
    for i, (yp, hz, hx) in enumerate(peel_stations):
        for k, a in enumerate(cs_s):
            ca, sa = math.cos(a), math.sin(a)
            rings_p[i, k] = [hx * np.sign(sa) * (abs(sa) ** 0.55), yp, hz * np.sign(ca) * (abs(ca) ** 0.72)]
    add_loft(m_peel, rings_p, PbrAtlas512.UV_HERO_TOP, cap0=True, cap1=True)

    # Node 1 (Slot_Food_0): Detachable blistered golden tandoori flatbread round resting on +X of peel blade!
    m_bread = SculptMesh()
    add_polar_disc(m_bread, [0.0, 0.0, 0.0], 'x', 0.098, uv_crust, n_seg=28, n_rad=1, flip_normal=True)
    add_lathe(m_bread, [0.0, 0.0, 0.0], 'x', [
        (0.000, 0.098, 0.4), (0.008, 0.104, 1.0), (0.018, 0.097, 1.0), (0.020, 0.082, 0.8),
    ], uv_crust, n_sides=28, flute_amp=0.028, flute_freq=9)
    add_polar_disc(m_bread, [0.014, 0.0, 0.0], 'x', 0.083, PbrAtlas512.UV_HERO_BOT, n_seg=28, n_rad=3, camber=-0.0035)

    scene = {
        'root_name': 'Peel',
        'root_mesh': m_peel.finalize(),
        'children': [
            {
                'name': 'Slot_Food_0',
                'mesh': m_bread.finalize(),
                'translation': [0.006, 0.775, 0.0],
                'extras': {'slot': 'food_0', 'prop_id': 'tandoori_naan'},
            }
        ],
    }
    entry = {
        'id': 'baker_peel',
        'label': "Jamtokku Tandoor Ash-Wood Baker's Peel & Flatbread",
        'hand': 'R',
        'kind': 'tool',
        'glb': 'pieces/props/baker_peel.glb',
        'grip': 'fist',
        'support': [0, -0.34, 0, 0, 0.54, 0],
        'slots': {'Slot_Food_0': 'tandoori_naan'},
        'people': 'jimjam',
        'culture_label': 'Jimjam',
        'subset': 'Skywatch Civic & Trade Props',
        'src': 'procedural_pbr_skywatch_trades',
    }
    return scene, atlas.encode_blobs(), entry


# ==============================================================================
# 7. mortar_pestle (MULTI-NODE: Mortar + Slot_Tool_0 + Slot_Contents_0)
# ==============================================================================
def build_mortar_pestle():
    atlas = PbrAtlas512()
    atlas.set_hero_base('roof.tile.zsolnay.teal', tint=(0.56, 0.88, 0.68), contrast=1.16, metallic=0.04,
                        rough_bias=-0.16, rough_scale=0.72, repeat_y=1.5, repeat_x=2.0, half='top')
    stn = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    sd = ImageDraw.Draw(stn)
    carve_dk = (22, 54, 40, 210)
    gold_v = (218, 182, 84, 215)
    sd.rectangle([0, 34, 256, 58], fill=(34, 78, 58, 195))
    sd.line([(0, 34), (256, 34)], fill=gold_v, width=3)
    sd.line([(0, 58), (256, 58)], fill=gold_v, width=2)
    for xp in range(16, 256, 32):
        sd.polygon([(xp - 14, 224), (xp, 156), (xp + 14, 224)], outline=carve_dk, fill=(42, 98, 72, 165))
        sd.ellipse([xp - 6, 40, xp + 6, 52], outline=gold_v, width=2)
    atlas.overlay_hero_art(stn, met_val=0.15, rough_val=0.38, bump_strength=3.4, half='top')

    atlas.set_hero_base('cloth.weave.burlap', tint=(1.22, 0.86, 0.16), contrast=1.22, metallic=0.0,
                        rough_bias=-0.12, rough_scale=0.75, repeat_y=2.0, repeat_x=2.0, half='bot')
    pst = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    pd = ImageDraw.Draw(pst)
    rng = np.random.default_rng(9104)
    for r_sw in (96, 72, 48, 24):
        pd.ellipse([128 - r_sw, 128 - r_sw, 128 + r_sw, 128 + r_sw], outline=(204, 128, 14, 155), width=4)
    for _ in range(42):
        x0, y0 = int(rng.integers(32, 224)), int(rng.integers(32, 224))
        ang_t = float(rng.uniform(0, 2 * math.pi))
        col = (196, 42, 18, 225) if rng.random() < 0.45 else (255, 218, 62, 225)
        pd.line([(x0, y0), (x0 + 10 * math.cos(ang_t), y0 + 10 * math.sin(ang_t))], fill=col, width=2)
    atlas.overlay_hero_art(pst, met_val=0.0, rough_val=0.44, bump_strength=3.2, half='bot')

    uv_brass = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.22, 1.00, 0.54), metallic=0.94, rough_bias=-0.34)
    uv_inner_stone = atlas.set_slot(1, 'roof.tile.zsolnay.teal', tint=(0.34, 0.56, 0.42), rough_bias=0.05)
    uv_paste_brass = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.25, 0.92, 0.28), metallic=0.45, rough_bias=0.05)

    # Node 0 (Mortar): Ø 0.16 m (r_rim = 0.080 m) carved greenstone lotus mortar with full concave hollow interior!
    cx, cz = 0.058, 0.0
    m_mortar = SculptMesh()
    add_lathe(m_mortar, [cx, 0.0, cz], 'y', [
        (-0.065, 0.050, 0.0),
        (-0.058, 0.056, 0.8),
        (-0.048, 0.048, 0.2),
        (-0.028, 0.066, 0.5),
        (0.002,  0.075, 0.4),
        (0.036,  0.074, 0.3),
        (0.050,  0.079, 1.0),
        (0.058,  0.078, 1.0),   # Ø ~0.16 m across 4 pouring lugs!
        (0.058,  0.061, 0.4),
    ], PbrAtlas512.UV_HERO_TOP, n_sides=28, cap0=True, cap1=False, flute_amp=0.045, flute_freq=4)
    # Full hollow concave stone interior cavity down to y = -0.030 (visible when Slot_Contents_0 hides!)
    add_lathe(m_mortar, [cx, 0.0, cz], 'y', [
        (0.058,  0.061, 0.3),
        (0.028,  0.055, 0.0),
        (-0.008, 0.044, 0.0),
        (-0.028, 0.024, 0.0),
    ], uv_inner_stone, n_sides=28, cap0=False, cap1=True, flip=True)
    add_torus_ring(m_mortar, [cx, -0.050, cz], 0.050, 0.0028, 0.0028, uv_brass, axis='y', n_seg=24, n_sides=6)

    # Node 1 (Slot_Tool_0): Detachable 0.18 m turned calamine-brass pestle!
    m_pestle = SculptMesh()
    p0 = np.array([-0.012, -0.042, -0.014])
    p1 = np.array([+0.046, +0.124, +0.040])   # length = sqrt(0.058^2 + 0.166^2 + 0.054^2) = 0.184 m (~0.18 m!)
    axis_p = p1 - p0
    pestle_stations = [
        (0.00, 0.016), (0.18, 0.020), (0.32, 0.013), (0.48, 0.011),
        (0.62, 0.015), (0.70, 0.0115), (0.84, 0.017), (0.93, 0.012), (0.98, 0.0155), (1.00, 0.006),
    ]
    pts_all = [p0 + axis_p * s for s, _ in pestle_stations]
    r_all = [r for _, r in pestle_stations]
    sweep_curve(m_pestle, pts_all[:3], r_all[:3], r_all[:3], uv_paste_brass, n_sides=14, cap0=True, cap1=False)
    sweep_curve(m_pestle, pts_all[2:], r_all[2:], r_all[2:], uv_brass, n_sides=14, cap0=False, cap1=True)

    # Node 2 (Slot_Contents_0): Detachable crushed golden Goldu-Ruttu paste bed!
    m_paste = SculptMesh()
    add_polar_disc(m_paste, [0.0, 0.0, 0.0], 'y', 0.057, PbrAtlas512.UV_HERO_BOT, n_seg=28, n_rad=3, camber=0.008)

    scene = {
        'root_name': 'Mortar',
        'root_mesh': m_mortar.finalize(),
        'children': [
            {
                'name': 'Slot_Tool_0',
                'mesh': m_pestle.finalize(),
                'translation': [cx, 0.036, cz],
                'extras': {'slot': 'tool_0', 'prop_id': 'brass_pestle'},
            },
            {
                'name': 'Slot_Contents_0',
                'mesh': m_paste.finalize(),
                'translation': [cx, 0.036, cz],
                'extras': {'slot': 'contents_0', 'prop_id': 'goldroot_paste'},
            },
        ],
    }
    entry = {
        'id': 'mortar_pestle',
        'label': 'Cempu Greenstone Apothecary Mortar & Brass Pestle',
        'hand': 'L',
        'kind': 'tool',
        'glb': 'pieces/props/mortar_pestle.glb',
        'grip': 'wide',
        'upright': [0, 1, 0],
        'slots': {
            'Slot_Tool_0': 'brass_pestle',
            'Slot_Contents_0': 'goldroot_paste',
        },
        'people': 'jimjam',
        'culture_label': 'Jimjam',
        'subset': 'Skywatch Civic & Trade Props',
        'src': 'procedural_pbr_skywatch_trades',
    }
    return scene, atlas.encode_blobs(), entry


# ==============================================================================
# 8. abacus_ledger (grip: "flat", hand: "L", upright: [1, 0, 0])
# ==============================================================================
def build_abacus_ledger():
    atlas = PbrAtlas512()
    atlas.set_hero_base('paper.parchment', tint=(1.02, 0.96, 0.84), contrast=1.08, metallic=0.0,
                        rough_bias=0.02, rough_scale=0.90, repeat_y=1.5, repeat_x=1.5, half='top')
    pg = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    pgd = ImageDraw.Draw(pg)
    ink = (38, 28, 22, 225)
    red_rule = (168, 42, 34, 200)
    vermilion = (206, 36, 28, 235)
    pgd.rectangle([16, 16, 240, 240], outline=red_rule, width=3)
    pgd.line([(16, 48), (240, 48)], fill=red_rule, width=3)
    for x_col in (84, 156, 204):
        pgd.line([(x_col, 16), (x_col, 240)], fill=red_rule, width=2)
    rng = np.random.default_rng(3308)
    for ry in range(62, 226, 18):
        pgd.line([(22, ry + 12), (234, ry + 12)], fill=(120, 102, 78, 110), width=1)
        w_word = int(rng.integers(32, 54))
        pgd.line([(24, ry), (24 + w_word, ry)], fill=ink, width=3)
        for sx in range(26, 24 + w_word, 8):
            pgd.line([(sx, ry), (sx + 2, ry + 8)], fill=ink, width=2)
        pgd.line([(94, ry + 2), (140, ry + 2)], fill=ink, width=2)
        pgd.line([(166, ry + 2), (194, ry + 2)], fill=ink, width=2)
    for scx, scy, sr in ((198, 196, 24), (62, 204, 18)):
        pgd.ellipse([scx - sr, scy - sr, scx + sr, scy + sr], outline=vermilion, width=4)
        pgd.ellipse([scx - sr + 6, scy - sr + 6, scx + sr - 6, scy + sr - 6], fill=(206, 36, 28, 95), outline=vermilion, width=2)
    atlas.overlay_hero_art(pg, met_val=0.0, rough_val=0.76, bump_strength=1.8, half='top')

    uv_walnut = atlas.set_slot(0, 'wood.kundal.abysslac', tint=(0.86, 0.56, 0.36), contrast=1.18, rough_bias=-0.12)
    uv_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.24, 1.02, 0.56), metallic=0.95, rough_bias=-0.36)
    uv_slate = atlas.set_slot(2, 'metal.steel.hammered', tint=(0.24, 0.26, 0.28), contrast=0.8, metallic=0.10, rough_bias=0.10)
    uv_leather = atlas.set_slot(3, 'leather.polished', tint=(0.64, 0.20, 0.18), rough_bias=-0.10)
    uv_edges = atlas.set_slot(4, 'jimjam/three-wheels-zari', tint=(1.15, 0.98, 0.62), metallic=0.75, rough_bias=-0.18)
    uv_crimson = atlas.set_slot(5, 'cloth.velvet', tint=(0.88, 0.16, 0.16), rough_bias=0.05)

    m = SculptMesh()
    dih = 12.0
    leaf_w = 0.128
    leaf_h = 0.220

    sweep_curve(m, [[0.007, 0.0, z] for z in np.linspace(-0.110, 0.110, 7)], 0.009, 0.005, uv_leather, n_sides=10)
    for z_h in (-0.078, 0.0, 0.078):
        add_lathe(m, [0.009, 0.0, z_h], 'z', [(-0.014, 0.0065), (0.014, 0.0065)], uv_brass, n_sides=12, cap0=True, cap1=True)

    R_ab = rot_z(+dih)
    def ab_pt(lx, ly, lz):
        return np.array([0.005, 0.0, 0.0]) + R_ab @ np.array([lx, ly, lz])

    add_oriented_box(m, ab_pt(0.005, -0.5 * leaf_w, 0.0), [0.006, leaf_w - 0.006, leaf_h - 0.006], uv_slate, R=R_ab)
    rail_t, rail_w = 0.016, 0.013
    add_oriented_box(m, ab_pt(0.008, -0.5 * leaf_w,  0.5 * leaf_h - 0.5 * rail_w), [rail_t, leaf_w, rail_w], uv_walnut, R=R_ab)
    add_oriented_box(m, ab_pt(0.008, -0.5 * leaf_w, -0.5 * leaf_h + 0.5 * rail_w), [rail_t, leaf_w, rail_w], uv_walnut, R=R_ab)
    add_oriented_box(m, ab_pt(0.008, -0.5 * rail_w, 0.0), [rail_t, rail_w, leaf_h], uv_walnut, R=R_ab)
    add_oriented_box(m, ab_pt(0.008, -leaf_w + 0.5 * rail_w, 0.0), [rail_t, rail_w, leaf_h], uv_walnut, R=R_ab)
    z_beam = 0.038
    add_oriented_box(m, ab_pt(0.009, -0.5 * leaf_w, z_beam), [0.013, leaf_w - 0.010, 0.009], uv_walnut, R=R_ab)
    for sz in (-1.0, 1.0):
        add_oriented_box(m, ab_pt(0.009, -leaf_w + 0.011, sz * (0.5 * leaf_h - 0.011)), [0.0175, 0.022, 0.022], uv_brass, R=R_ab)

    rod_ys = np.linspace(-0.022, -leaf_w + 0.022, 7)
    tally_cols = [(1, 3), (0, 4), (1, 1), (0, 2), (1, 0), (0, 3), (1, 2)]
    for col_i, ly_r in enumerate(rod_ys):
        sweep_curve(m, [ab_pt(0.010, ly_r, -0.5 * leaf_h + rail_w - 0.002),
                        ab_pt(0.010, ly_r,  0.5 * leaf_h - rail_w + 0.002)], 0.0018, 0.0018, uv_brass, n_sides=6, cap0=False, cap1=False)
        hv_down, ea_up = tally_cols[col_i]
        z_hv = [0.052, 0.086] if hv_down else [0.072, 0.088]
        z_ea = [(0.025 - bi * 0.0155) if bi < ea_up else (-0.088 + (3 - bi) * 0.0155) for bi in range(4)]
        for zb in (z_hv + z_ea):
            c_b = ab_pt(0.010, ly_r, zb)
            z_ax = R_ab @ np.array([0.0, 0.0, 1.0])
            u_ax = R_ab @ np.array([1.0, 0.0, 0.0])
            v_ax = R_ab @ np.array([0.0, 1.0, 0.0])
            angs_b = np.linspace(0.0, 2.0 * math.pi, 8, endpoint=False)
            b_rings = np.zeros((3, 8, 3), dtype=float)
            for ri, (dz, rb) in enumerate(((-0.0055, 0.0024), (0.0, 0.0068), (0.0055, 0.0024))):
                for k, a in enumerate(angs_b):
                    b_rings[ri, k] = c_b + z_ax * dz + u_ax * (rb * 0.78 * math.cos(a)) + v_ax * (rb * math.sin(a))
            add_loft(m, b_rings, uv_brass, cap0=False, cap1=False)

    R_lg = rot_z(-dih)
    def lg_pt(lx, ly, lz):
        return np.array([0.005, 0.0, 0.0]) + R_lg @ np.array([lx, ly, lz])

    add_oriented_box(m, lg_pt(0.0035, 0.5 * leaf_w, 0.0), [0.007, leaf_w, leaf_h], uv_leather, R=R_lg)
    for sz in (-1.0, 1.0):
        add_oriented_box(m, lg_pt(0.0040, leaf_w - 0.011, sz * (0.5 * leaf_h - 0.011)), [0.009, 0.022, 0.022], uv_brass, R=R_lg)
    add_oriented_box(m, lg_pt(0.0125, 0.5 * leaf_w - 0.003, 0.0), [0.011, leaf_w - 0.012, leaf_h - 0.014],
                     {'default': uv_edges, '+x': PbrAtlas512.UV_HERO_TOP}, R=R_lg)
    rib_pts = [lg_pt(0.0185, 0.036, 0.060), lg_pt(0.0188, 0.048, -0.020), lg_pt(0.0160, 0.054, -0.106), lg_pt(0.0080, 0.058, -0.128)]
    sweep_curve(m, rib_pts, [0.005, 0.006, 0.0065, 0.004], 0.0012, uv_crimson, n_sides=6)

    entry = {
        'id': 'abacus_ledger',
        'label': 'Jamtokku Walnut Abacus & Stamped Customs Tally Ledger',
        'hand': 'L',
        'kind': 'tool',
        'glb': 'pieces/props/abacus_ledger.glb',
        'grip': 'flat',
        'upright': [1, 0, 0],
        'people': 'jimjam',
        'culture_label': 'Jimjam',
        'subset': 'Skywatch Civic & Trade Props',
        'src': 'procedural_pbr_skywatch_trades',
    }
    return single_node_scene('abacus_ledger', m), atlas.encode_blobs(), entry


# ==============================================================================
# 9. copper_lota (MULTI-STAGE DRINK: Vessel + Sip_0, Sip_1, Sip_2)
# ==============================================================================
def build_copper_lota():
    atlas = PbrAtlas512()
    atlas.set_hero_base('dalab/cahokia-copper-repousse', tint=(1.18, 0.72, 0.50), contrast=1.18, metallic=0.93,
                        rough_bias=-0.30, rough_scale=0.60, repeat_y=1.5, repeat_x=2.0, half='top')
    lt_im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    lt_m = Image.new('L', (256, 256), 240)
    lt_r = Image.new('L', (256, 256), 62)
    ld = ImageDraw.Draw(lt_im)
    brass_c = (242, 204, 102, 240)
    dk_eng = (68, 36, 20, 195)
    ld.rectangle([0, 0, 256, 56], fill=brass_c)
    ld.line([(0, 56), (256, 56)], fill=dk_eng, width=3)
    for xp in range(16, 256, 32):
        ld.arc([xp - 16, 62, xp + 16, 98], 0, 180, fill=brass_c, width=3)
        ld.ellipse([xp - 5, 72, xp + 5, 82], fill=brass_c, outline=dk_eng, width=1)
    ld.rectangle([0, 224, 256, 256], fill=brass_c)
    atlas.overlay_hero_art(lt_im, bump_strength=2.8, met_pil=lt_m, rough_pil=lt_r, half='top')

    atlas.set_hero_base('glass.moonglass.leaded', tint=(0.36, 0.78, 0.86), contrast=1.10, metallic=0.10,
                        rough_bias=-0.60, rough_scale=0.30, repeat_y=1.0, repeat_x=1.0, half='bot')
    wt = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    wd = ImageDraw.Draw(wt)
    for r_w, col in ((108, (24, 88, 106, 160)), (76, (58, 156, 178, 150)), (42, (132, 218, 232, 165))):
        wd.ellipse([128 - r_w, 128 - r_w, 128 + r_w, 128 + r_w], outline=col, width=4)
    wd.ellipse([76, 62, 132, 104], fill=(228, 252, 255, 195))
    atlas.overlay_hero_art(wt, met_val=0.15, rough_val=0.05, bump_strength=1.2, half='bot')

    uv_brass = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.22, 1.00, 0.54), metallic=0.94, rough_bias=-0.36)
    uv_inner_cu = atlas.set_slot(1, 'dalab/cahokia-copper-repousse', tint=(0.56, 0.34, 0.24), metallic=0.82, rough_bias=0.02)

    # Node 0 (Vessel): Globular hammered copper lota + deep hollow dark-copper interior neck/throat/belly!
    cx, cz = 0.052, 0.0
    m_vessel = SculptMesh()
    add_lathe(m_vessel, [cx, 0.0, cz], 'y', [
        (-0.075, 0.038, 0.0), (-0.069, 0.043, 0.0), (-0.062, 0.037, 0.2), (-0.048, 0.054, 0.7),
        (-0.028, 0.063, 1.0), (-0.010, 0.066, 1.0), (0.012,  0.062, 0.9), (0.034,  0.051, 0.6),
        (0.052,  0.040, 0.0), (0.068,  0.045, 0.0), (0.079,  0.051, 0.0), (0.082,  0.050, 0.0),
    ], PbrAtlas512.UV_HERO_TOP, n_sides=28, cap0=True, cap1=False, flute_amp=0.012, flute_freq=14)
    # Full hollow interior cavity from y = +0.082 lip down to y = -0.056 floor!
    add_lathe(m_vessel, [cx, 0.0, cz], 'y', [
        (0.082,  0.047, 0.0),
        (0.052,  0.037, 0.0),
        (0.012,  0.057, 0.0),
        (-0.030, 0.056, 0.0),
        (-0.056, 0.032, 0.0),
    ], uv_inner_cu, n_sides=28, cap0=False, cap1=True, flip=True)
    add_torus_ring(m_vessel, [cx, 0.0805, cz], 0.0495, 0.0028, 0.0026, uv_brass, axis='y', n_seg=24, n_sides=6)
    add_torus_ring(m_vessel, [cx, 0.0520, cz], 0.0408, 0.0024, 0.0024, uv_brass, axis='y', n_seg=24, n_sides=6)

    # Child Nodes 1..3: Sip_0 (y = +0.052), Sip_1 (y = +0.012), Sip_2 (y = -0.030) shimmering water menisci!
    sip_specs = [
        ('Sip_0', 0.052, 0.0375, 0),
        ('Sip_1', 0.012, 0.0565, 1),
        ('Sip_2', -0.030, 0.0555, 2),
    ]
    children = []
    for s_name, y_lvl, r_lvl, stg in sip_specs:
        ms = SculptMesh()
        add_polar_disc(ms, [0.0, 0.0, 0.0], 'y', r_lvl, PbrAtlas512.UV_HERO_BOT, n_seg=24, n_rad=2, camber=0.0012)
        children.append({
            'name': s_name,
            'mesh': ms.finalize(),
            'translation': [cx, y_lvl, cz],
            'extras': {'stage': stg, 'edible': 'drink'},
        })

    scene = {
        'root_name': 'Vessel',
        'root_mesh': m_vessel.finalize(),
        'children': children,
    }
    entry = {
        'id': 'copper_lota',
        'label': 'Jamtokku Hammered Copper-and-Brass Lota Water Pot',
        'hand': 'R',
        'kind': 'tool',
        'glb': 'pieces/props/copper_lota.glb',
        'grip': 'wide',
        'upright': [0, 1, 0],
        'edible': {'kind': 'drink', 'stages': ['Sip_0', 'Sip_1', 'Sip_2']},
        'people': 'jimjam',
        'culture_label': 'Jimjam',
        'subset': 'Skywatch Civic & Trade Props',
        'src': 'procedural_pbr_skywatch_trades',
    }
    return scene, atlas.encode_blobs(), entry


# ==============================================================================
# 10. pruning_shears (grip: "trigger", hand: "R")
# ==============================================================================
def build_pruning_shears():
    atlas = PbrAtlas512()
    atlas.set_hero_base('armor.lamellar.bronze', tint=(1.22, 1.00, 0.55), contrast=1.12, metallic=0.94,
                        rough_bias=-0.34, rough_scale=0.60, repeat_y=1.0, repeat_x=1.0, half='top')
    med = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    md = ImageDraw.Draw(med)
    dk = (58, 38, 18, 220)
    teal = (34, 156, 144, 230)
    for r_m in (114, 92, 52):
        md.ellipse([128 - r_m, 128 - r_m, 128 + r_m, 128 + r_m], outline=dk, width=3)
    for k in range(8):
        a = 2.0 * math.pi * k / 8.0
        px, py = 128 + 72 * math.cos(a), 128 + 72 * math.sin(a)
        md.ellipse([px - 12, py - 12, px + 12, py + 12], outline=dk, width=2)
    md.ellipse([104, 104, 152, 152], fill=teal, outline=dk, width=3)
    md.line([(108, 128), (148, 128)], fill=dk, width=5)
    atlas.overlay_hero_art(med, met_val=0.88, rough_val=0.28, bump_strength=3.2, half='top')

    atlas.set_hero_base('metal.paktong.brushed', tint=(0.84, 0.87, 0.92), contrast=1.18, metallic=0.92,
                        rough_bias=-0.28, rough_scale=0.65, repeat_y=1.5, repeat_x=1.5, half='bot')
    bld = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    bld_d = ImageDraw.Draw(bld)
    bld_d.rectangle([0, 0, 44, 256], fill=(54, 58, 66, 195))
    bld_d.rectangle([208, 0, 256, 256], fill=(54, 58, 66, 195))
    bld_d.rectangle([68, 0, 132, 256], fill=(238, 244, 250, 195))
    bld_d.ellipse([36, 148, 84, 196], outline=(212, 172, 72, 225), width=3)
    atlas.overlay_hero_art(bld, met_val=0.94, rough_val=0.16, bump_strength=2.0, half='bot')

    uv_bronze = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.06, 0.80, 0.44), metallic=0.90, rough_bias=-0.24)
    uv_brass = atlas.set_slot(1, 'jimjam/three-wheels-zari', tint=(1.22, 1.00, 0.56), metallic=0.94, rough_bias=-0.32)
    uv_leather = atlas.set_slot(2, 'leather.polished', tint=(0.56, 0.24, 0.16), contrast=1.15, rough_bias=-0.08)

    m = SculptMesh()
    up_h = [[0.002, 0.006, 0.028], [0.001, 0.015, 0.002], [0.000, 0.021, -0.032],
            [0.000, 0.023, -0.068], [0.000, 0.018, -0.098], [0.000, 0.012, -0.110]]
    sweep_curve(m, up_h[:2], [0.009, 0.0085], [0.0065, 0.0070], uv_bronze, n_sides=10)
    sweep_curve(m, up_h[1:], [0.0095, 0.0105, 0.0102, 0.0085, 0.0065], [0.0075, 0.0082, 0.0080, 0.0070, 0.0055],
                uv_leather, n_sides=12, flute_amp=0.03, flute_freq=6)

    lo_h = [[-0.002, -0.006, 0.028], [-0.001, -0.022, 0.008], [0.000, -0.031, -0.026],
            [0.000, -0.036, -0.064], [0.000, -0.034, -0.094], [0.000, -0.025, -0.109]]
    sweep_curve(m, lo_h[:2], [0.0095, 0.0088], [0.0068, 0.0072], uv_bronze, n_sides=10)
    sweep_curve(m, lo_h[1:], [0.0092, 0.0102, 0.0100, 0.0085, 0.0065], [0.0072, 0.0080, 0.0078, 0.0068, 0.0055],
                uv_leather, n_sides=12, flute_amp=0.03, flute_freq=6)

    for yh, zh in ((0.015, 0.002), (-0.022, 0.008), (0.014, -0.106), (-0.027, -0.106)):
        add_torus_ring(m, [0.0, yh, zh], 0.0085, 0.0022, 0.0025, uv_brass, axis='z', n_seg=12, n_sides=6)
    sweep_curve(m, [[0.0, -0.025, -0.108], [0.008, -0.010, -0.112], [0.006, 0.008, -0.109]], 0.0032, 0.0022, uv_brass, n_sides=6)

    add_lathe(m, [0.0, 0.0, -0.036], 'y', [
        (-0.028, 0.0055), (-0.022, 0.0082), (-0.014, 0.0068), (-0.006, 0.0102),
        (0.002, 0.0070), (0.010, 0.0084), (0.018, 0.0055),
    ], uv_brass, n_sides=14, cap0=True, cap1=True)

    add_oriented_box(m, [0.0, 0.0, 0.032], [0.013, 0.030, 0.028], uv_bronze)
    add_lathe(m, [0.0, 0.0, 0.035], 'x', [(-0.0095, 0.0155), (-0.0070, 0.0165), (0.0070, 0.0165), (0.0095, 0.0155)], uv_brass, n_sides=20)
    add_polar_disc(m, [0.0096, 0.0, 0.035], 'x', 0.0152, PbrAtlas512.UV_HERO_TOP, n_seg=20, n_rad=2, camber=0.0015)
    add_polar_disc(m, [-0.0096, 0.0, 0.035], 'x', 0.0152, PbrAtlas512.UV_HERO_TOP, n_seg=20, n_rad=2, camber=0.0015, flip_normal=True)

    zs_bl = np.linspace(0.032, 0.155, 14)
    rings_bl = np.zeros((len(zs_bl), 8, 3), dtype=float)
    for i, z in enumerate(zs_bl):
        t = (z - 0.032) / 0.123
        y_sp = 0.016 + 0.012 * math.sin(math.pi * (t ** 0.85)) - 0.022 * (t ** 2.4)
        y_ed = -0.008 + 0.007 * t - 0.005 * (t ** 2.0)
        if t > 0.94:
            y_sp = y_ed + (y_sp - y_ed) * max(0.04, (1.0 - t) / 0.06)
        th = 0.0052 * (1.0 - 0.65 * t)
        xc = 0.0026
        rings_bl[i] = [
            [xc + 0.35 * th, y_sp, z],
            [xc + 0.95 * th, y_sp * 0.65 + y_ed * 0.35, z],
            [xc + 0.60 * th, y_sp * 0.25 + y_ed * 0.75, z],
            [0.0005,         y_ed, z],
            [0.0003,         y_sp * 0.25 + y_ed * 0.75, z],
            [0.0003,         y_sp * 0.65 + y_ed * 0.35, z],
            [0.0005,         y_sp, z],
            [xc + 0.15 * th, y_sp + 0.0006, z],
        ]
    add_loft(m, rings_bl, PbrAtlas512.UV_HERO_BOT, cap0=True, cap1=True)

    zs_an = np.linspace(0.032, 0.142, 12)
    an_pts, an_ry, an_rx = [], [], []
    for z in zs_an:
        t = (z - 0.032) / 0.110
        an_pts.append([-0.0032, -0.008 - 0.014 * math.sin(math.pi * t) + 0.012 * (t ** 2.8), z])
        an_ry.append(0.011 * (1.0 - 0.55 * (t ** 1.6)) + 0.002)
        an_rx.append(0.0034 * (1.0 - 0.35 * t))
    sweep_curve(m, an_pts, an_ry, an_rx, uv_bronze, n_sides=8)

    entry = {
        'id': 'pruning_shears',
        'label': 'Jamtokku Bronze-and-Steel Apricot Orchard Secateurs',
        'hand': 'R',
        'kind': 'tool',
        'glb': 'pieces/props/pruning_shears.glb',
        'grip': 'trigger',
        'people': 'jimjam',
        'culture_label': 'Jimjam',
        'subset': 'Skywatch Civic & Trade Props',
        'src': 'procedural_pbr_skywatch_trades',
    }
    return single_node_scene('pruning_shears', m), atlas.encode_blobs(), entry


# ==============================================================================
# 11. chai_glass (STANDALONE MULTI-STAGE DRINK: Vessel + Sip_0, Sip_1, Sip_2)
# ==============================================================================
def build_chai_glass():
    atlas = PbrAtlas512()
    # Top Hero: Faceted amber-clear cutting-chai glass with filigree calamine-brass zarf bands
    atlas.set_hero_base('glass.moonglass.leaded', tint=(0.86, 0.90, 0.92), contrast=1.18, metallic=0.14,
                        rough_bias=-0.52, rough_scale=0.35, repeat_y=1.5, repeat_x=2.0, half='top')
    gl_im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    gl_m = Image.new('L', (256, 256), 36)
    gl_r = Image.new('L', (256, 256), 28)
    gd = ImageDraw.Draw(gl_im)
    brass_c = (238, 198, 92, 240)
    # Brass rim band at top (v ~ 0) + filigree zarf base band at bottom
    gd.rectangle([0, 0, 256, 26], fill=brass_c)
    gd.rectangle([0, 178, 256, 256], fill=(214, 152, 68, 225))
    ImageDraw.Draw(gl_m).rectangle([0, 0, 256, 26], fill=240)
    ImageDraw.Draw(gl_m).rectangle([0, 178, 256, 256], fill=235)
    ImageDraw.Draw(gl_r).rectangle([0, 0, 256, 26], fill=64)
    ImageDraw.Draw(gl_r).rectangle([0, 178, 256, 256], fill=72)
    for x_f in range(16, 256, 32):
        gd.arc([x_f - 14, 152, x_f + 14, 196], 180, 360, fill=brass_c, width=3)
    atlas.overlay_hero_art(gl_im, bump_strength=2.4, met_pil=gl_m, rough_pil=gl_r, half='top')

    # Bottom Hero: Warm spiced milky masala-chai meniscus with frothy cardamom/cinnamon foam ring!
    paint_spiced_chai_hero(atlas, half='bot')

    uv_brass = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.22, 1.00, 0.55), metallic=0.94, rough_bias=-0.35)
    uv_inner_gl = atlas.set_slot(1, 'glass.moonglass.leaded', tint=(0.34, 0.36, 0.40), metallic=0.18, rough_bias=-0.45)

    # Exact cup grip frame (center = (0.036, 0, 0), y = -0.045 .. +0.058, r = 0.034 .. 0.040)!
    cx, cz = 0.036, 0.0
    m_vessel = SculptMesh()
    # Outer fluted cutting-chai glass & brass zarf base
    add_lathe(m_vessel, [cx, 0.0, cz], 'y', [
        (-0.045, 0.031, 0.0),
        (-0.041, 0.034, 0.4),
        (-0.018, 0.035, 1.0),
        (0.022,  0.038, 1.0),
        (0.054,  0.040, 0.8),
        (0.058,  0.0405, 0.2),
    ], PbrAtlas512.UV_HERO_TOP, n_sides=24, cap0=True, cap1=False, flute_amp=0.030, flute_freq=12)
    # Full hollow dark-glass interior cavity down to y = -0.036 so when empty you see straight into the empty cup!
    add_lathe(m_vessel, [cx, 0.0, cz], 'y', [
        (0.058,  0.0372, 0.2),
        (0.048,  0.0362, 0.6),
        (0.015,  0.0340, 0.6),
        (-0.022, 0.0312, 0.4),
        (-0.036, 0.0275, 0.0),
    ], uv_inner_gl, n_sides=24, cap0=False, cap1=True, flute_amp=0.020, flute_freq=12, flip=True)
    # Rolled brass lip ring & zarf waist ring
    add_torus_ring(m_vessel, [cx, 0.057, cz], 0.0392, 0.0018, 0.0020, uv_brass, axis='y', n_seg=24, n_sides=6)
    add_torus_ring(m_vessel, [cx, -0.016, cz], 0.0358, 0.0018, 0.0022, uv_brass, axis='y', n_seg=24, n_sides=6)

    # Child Nodes 1..3: Sip_0 (y = +0.048 full), Sip_1 (y = +0.015 half), Sip_2 (y = -0.022 last swallow)!
    sip_specs = [
        ('Sip_0', 0.048, 0.0360, 0),
        ('Sip_1', 0.015, 0.0338, 1),
        ('Sip_2', -0.022, 0.0310, 2),
    ]
    children = []
    for s_name, y_lvl, r_lvl, stg in sip_specs:
        ms = SculptMesh()
        add_polar_disc(ms, [0.0, 0.0, 0.0], 'y', r_lvl, PbrAtlas512.UV_HERO_BOT, n_seg=24, n_rad=2, camber=0.0014)
        # Subtle frothychai meniscus collar clinging to the inner glass wall
        add_torus_ring(ms, [0.0, 0.0008, 0.0], r_lvl - 0.0012, 0.0016, 0.0012, PbrAtlas512.UV_HERO_BOT,
                       axis='y', n_seg=24, n_sides=6)
        children.append({
            'name': s_name,
            'mesh': ms.finalize(),
            'translation': [cx, y_lvl, cz],
            'extras': {'stage': stg, 'edible': 'drink'},
        })

    scene = {
        'root_name': 'Vessel',
        'root_mesh': m_vessel.finalize(),
        'children': children,
    }
    entry = {
        'id': 'chai_glass',
        'label': 'Jamtokku Fluted Masala-Chai Cutting Glass',
        'hand': 'R',
        'kind': 'tool',
        'glb': 'pieces/props/chai_glass.glb',
        'grip': 'wide',
        'upright': [0, 1, 0],
        'edible': {'kind': 'drink', 'stages': ['Sip_0', 'Sip_1', 'Sip_2']},
        'people': 'jimjam',
        'culture_label': 'Jimjam',
        'subset': 'Skywatch Civic & Trade Props',
        'src': 'procedural_pbr_skywatch_trades',
    }
    return scene, atlas.encode_blobs(), entry


# ==============================================================================
# 12. tandoori_naan (MULTI-STAGE FOOD: FoodRoot + Bite_0, Bite_1, Bite_2)
# ==============================================================================
def build_tandoori_naan():
    atlas = PbrAtlas512()
    # Top Hero: Blistered golden tandoori naan top crust with melted ghee, nigella & coriander!
    paint_tandoori_naan_hero(atlas, half='top', seed=8201)

    # Bottom Hero: Porous airy pale-golden baked wheat crumb cross-section (exposed on Bite_1 & Bite_2 bite faces!)
    atlas.set_hero_base('plaster.ganch.carved', tint=(1.04, 0.93, 0.68), contrast=1.18, metallic=0.0,
                        rough_bias=0.14, rough_scale=0.95, repeat_y=2.5, repeat_x=2.5, half='bot')
    cr_im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    crd = ImageDraw.Draw(cr_im)
    rng = np.random.default_rng(8209)
    # Tiny airy bread-crumb alveoli holes & golden crust border
    crd.rectangle([0, 0, 256, 26], fill=(178, 108, 38, 210))
    crd.rectangle([0, 230, 256, 256], fill=(166, 98, 34, 210))
    for _ in range(95):
        cx_p, cy_p = int(rng.integers(12, 244)), int(rng.integers(28, 228))
        rx_p, ry_p = int(rng.integers(3, 9)), int(rng.integers(2, 6))
        crd.ellipse([cx_p - rx_p, cy_p - ry_p, cx_p + rx_p, cy_p + ry_p], fill=(168, 134, 82, 165))
    atlas.overlay_hero_art(cr_im, met_val=0.0, rough_val=0.86, bump_strength=3.6, half='bot')

    uv_underside = atlas.set_slot(0, 'paper.parchment', tint=(0.82, 0.56, 0.28), contrast=1.20, rough_bias=0.08)

    # Matches bread in ual_consume (mouth point [0.04, 0, 0.03]):
    # Span: x = 0.015 .. 0.052, y = -0.065 .. +0.065, z = -0.055 .. +0.075!
    z_min, z_max = -0.055, 0.075

    def eval_naan(u, s):
        # u in [-1..1] across Y, s in [0..1] from rear heel (-0.055) to front tip (+0.075)
        # Teardrop folded naan wedge width profile
        half_y = 0.065 * math.sqrt(max(0.0, 1.0 - (2.0 * s - 0.92) ** 2 * 0.88)) * (1.0 - 0.24 * (s ** 1.6))
        y = u * half_y
        z = z_min + s * (z_max - z_min)
        # Gentle folded-wedge arch along X (rising from 0.016 at edges to 0.050 along puffy crest!)
        env = math.sqrt(max(0.0, 1.0 - u * u)) * math.sin(math.pi * min(0.999, max(0.001, 0.06 + 0.88 * s)))
        fold_arch = 0.022 + 0.012 * (1.0 - u * u) + 0.004 * s
        blister = 0.0022 * math.sin(4.5 * u + 7.0 * s) * (1.0 - u * u)
        half_th = 0.0145 * env + max(0.0, blister)
        x_top = fold_arch + half_th
        x_bot = fold_arch - 0.65 * half_th
        un = 0.5 + 0.48 * (y / 0.065)
        vn = np.clip(s, 0.01, 0.99)
        return np.array([x_top, y, z]), np.array([x_bot, y, z]), (un, vn)

    # Scalloped 3-cusp tooth-mark bite boundaries around z ~ +0.030 (s ~ 0.65) and z ~ -0.013 (s ~ 0.32)!
    def s_heel(_u):
        return 0.0

    def s_cut2(u):
        return 0.32 - 0.07 * (1.0 - u * u) + 0.018 * math.cos(5.0 * math.pi * u)

    def s_cut1(u):
        return 0.65 - 0.08 * (1.0 - u * u) + 0.020 * math.cos(5.0 * math.pi * u)

    def s_tip(_u):
        return 1.0

    # Bite_0: front crescent (z ~ +0.030 .. +0.075), eaten on 1st bite!
    m_b0 = SculptMesh()
    add_bite_stage_patch(m_b0, eval_naan, s_cut1, s_tip, PbrAtlas512.UV_HERO_TOP, uv_underside, PbrAtlas512.UV_HERO_BOT,
                         cap_s0_crumb=True, cap_s1_crumb=False)

    # Bite_1: middle scalloped band (z ~ -0.013 .. +0.030) with pale baked-crumb front bite face exposed when Bite_0 hides!
    m_b1 = SculptMesh()
    add_bite_stage_patch(m_b1, eval_naan, s_cut2, s_cut1, PbrAtlas512.UV_HERO_TOP, uv_underside, PbrAtlas512.UV_HERO_BOT,
                         cap_s0_crumb=True, cap_s1_crumb=True)

    # Bite_2: held heel crust (z ~ -0.055 .. -0.013) with pale baked-crumb front bite face exposed when Bite_1 hides!
    m_b2 = SculptMesh()
    add_bite_stage_patch(m_b2, eval_naan, s_heel, s_cut2, PbrAtlas512.UV_HERO_TOP, uv_underside, PbrAtlas512.UV_HERO_BOT,
                         cap_s0_crumb=False, cap_s1_crumb=True)

    scene = {
        'root_name': 'FoodRoot',
        'root_mesh': None,
        'children': [
            {'name': 'Bite_0', 'mesh': m_b0.finalize(), 'translation': [0.0, 0.0, 0.0], 'extras': {'stage': 0, 'edible': 'food'}},
            {'name': 'Bite_1', 'mesh': m_b1.finalize(), 'translation': [0.0, 0.0, 0.0], 'extras': {'stage': 1, 'edible': 'food'}},
            {'name': 'Bite_2', 'mesh': m_b2.finalize(), 'translation': [0.0, 0.0, 0.0], 'extras': {'stage': 2, 'edible': 'food'}},
        ],
    }
    entry = {
        'id': 'tandoori_naan',
        'label': 'Jamtokku Folded Blistered Tandoori Naan Wedge',
        'hand': 'L',
        'kind': 'tool',
        'glb': 'pieces/props/tandoori_naan.glb',
        'grip': 'wide',
        'edible': {'kind': 'food', 'stages': ['Bite_0', 'Bite_1', 'Bite_2']},
        'people': 'jimjam',
        'culture_label': 'Jimjam',
        'subset': 'Skywatch Civic & Trade Props',
        'src': 'procedural_pbr_skywatch_trades',
    }
    return scene, atlas.encode_blobs(), entry


# ==============================================================================
# 13. apricot_laddoo (MULTI-STAGE FOOD: FoodRoot + Bite_0, Bite_1)
# ==============================================================================
def build_apricot_laddoo():
    atlas = PbrAtlas512()
    # Top Hero: Glossy saffron-apricot honey glaze crowned with emerald Cempu pistachios, toasted frostoat & silver vark!
    atlas.set_hero_base('paper.parchment', tint=(1.15, 0.62, 0.16), contrast=1.18, metallic=0.02,
                        rough_bias=-0.38, rough_scale=0.52, repeat_y=2.0, repeat_x=2.0, half='top')
    ld_im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    ldd = ImageDraw.Draw(ld_im)
    rng = np.random.default_rng(9412)
    # Rich amber-apricot glaze radial warmth + delicate irregular silver/gold vark leaf flecks + pistachio & frostoat garnish!
    ldd.ellipse([24, 24, 232, 232], fill=(236, 132, 24, 145))
    ldd.ellipse([78, 78, 178, 178], fill=(224, 104, 16, 120))
    for vx, vy, vr in ((118, 114, 7), (132, 108, 5), (126, 126, 6), (140, 120, 4)):
        ldd.polygon([(vx - vr, vy - 2), (vx + 2, vy - vr), (vx + vr, vy + 3), (vx - 2, vy + vr)],
                    fill=(248, 234, 176, 195))
    for _ in range(44):
        px, py = int(rng.integers(32, 224)), int(rng.integers(32, 224))
        if rng.random() < 0.55:
            # Chopped emerald-green Cempu pistachio slivers
            ldd.ellipse([px - 5, py - 3, px + 5, py + 3], fill=(92, 178, 54, 235), outline=(48, 96, 28, 200))
        else:
            # Toasted golden frostoat flakes
            ldd.ellipse([px - 4, py - 3, px + 4, py + 3], fill=(248, 216, 128, 225))
    atlas.overlay_hero_art(ld_im, met_val=0.08, rough_val=0.22, bump_strength=2.8, half='top')

    # Bottom Hero: Golden roasted-frostoat, apricot-jam & pistachio-studded inner sweet crumb!
    atlas.set_hero_base('cloth.weave.burlap', tint=(1.18, 0.74, 0.22), contrast=1.22, metallic=0.0,
                        rough_bias=0.04, rough_scale=0.85, repeat_y=2.5, repeat_x=2.5, half='bot')
    in_im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    ind = ImageDraw.Draw(in_im)
    # Swirling ruby-amber apricot jam core + pistachio & oat bits inside the bitten sweet bun!
    ind.ellipse([68, 82, 188, 174], fill=(214, 86, 18, 180))
    for _ in range(48):
        px, py = int(rng.integers(24, 232)), int(rng.integers(36, 220))
        col = (98, 184, 56, 230) if rng.random() < 0.45 else (246, 204, 102, 215)
        ind.ellipse([px - 4, py - 3, px + 4, py + 3], fill=col)
    atlas.overlay_hero_art(in_im, met_val=0.0, rough_val=0.58, bump_strength=3.4, half='bot')

    uv_base = atlas.set_slot(0, 'paper.parchment', tint=(0.96, 0.54, 0.16), contrast=1.15, rough_bias=-0.10)

    # ~9 cm sweet laddoo bun centered at [0.035, 0.0, 0.025] for ual_consume!
    # Span: y in [-0.045 .. +0.045], z in [-0.020 .. +0.070], x in [0.014 .. +0.060]
    cx, cz = 0.035, 0.025
    r_bun = 0.045

    def eval_laddoo(u, s):
        # Map (u in [-1..1], s in [0..1]) cleanly onto circular bun planform of radius 0.045 m!
        # z goes from cz - r_bun (-0.020) to cz + r_bun (+0.070)
        z_rel = (2.0 * s - 1.0) * r_bun
        max_y = math.sqrt(max(0.0, r_bun * r_bun - z_rel * z_rel))
        y = u * max_y
        z = cz + z_rel
        rr_norm = min(1.0, math.hypot(y, z_rel) / r_bun)
        # Plump rounded laddoo dome with subtle 8-lobe artisanal hand-pressed fluting!
        ang = math.atan2(y, z_rel)
        lobe = 1.0 + 0.03 * math.cos(8.0 * ang) * (rr_norm ** 2)
        dome = math.sqrt(max(0.0, 1.0 - rr_norm * rr_norm)) * lobe
        x_mid = cx - 0.004
        x_top = x_mid + 0.029 * dome
        x_bot = x_mid - 0.017 * dome
        un = 0.5 + 0.48 * (y / r_bun)
        vn = 0.5 + 0.48 * (z_rel / r_bun)
        return np.array([x_top, y, z]), np.array([x_bot, y, z]), (un, vn)

    def s_back(_u):
        return 0.0

    def s_mid_bite(u):
        return 0.52 - 0.09 * (1.0 - u * u) + 0.022 * math.cos(5.0 * math.pi * u)

    def s_front(_u):
        return 1.0

    m_b0 = SculptMesh()
    add_bite_stage_patch(m_b0, eval_laddoo, s_mid_bite, s_front, PbrAtlas512.UV_HERO_TOP, uv_base, PbrAtlas512.UV_HERO_BOT,
                         cap_s0_crumb=True, cap_s1_crumb=False, n_u=19, n_s=8)

    m_b1 = SculptMesh()
    add_bite_stage_patch(m_b1, eval_laddoo, s_back, s_mid_bite, PbrAtlas512.UV_HERO_TOP, uv_base, PbrAtlas512.UV_HERO_BOT,
                         cap_s0_crumb=False, cap_s1_crumb=True, n_u=19, n_s=8)

    scene = {
        'root_name': 'FoodRoot',
        'root_mesh': None,
        'children': [
            {'name': 'Bite_0', 'mesh': m_b0.finalize(), 'translation': [0.0, 0.0, 0.0], 'extras': {'stage': 0, 'edible': 'food'}},
            {'name': 'Bite_1', 'mesh': m_b1.finalize(), 'translation': [0.0, 0.0, 0.0], 'extras': {'stage': 1, 'edible': 'food'}},
        ],
    }
    entry = {
        'id': 'apricot_laddoo',
        'label': 'Cempu Glazed Apricot, Frostoat & Pistachio Laddoo Bun',
        'hand': 'L',
        'kind': 'tool',
        'glb': 'pieces/props/apricot_laddoo.glb',
        'grip': 'wide',
        'edible': {'kind': 'food', 'stages': ['Bite_0', 'Bite_1']},
        'people': 'jimjam',
        'culture_label': 'Jimjam',
        'subset': 'Skywatch Civic & Trade Props',
        'src': 'procedural_pbr_skywatch_trades',
    }
    return scene, atlas.encode_blobs(), entry


# ==============================================================================
# Multi-Node GLB Writer & 256x256 RGBA PBR Software Renderer
# ==============================================================================
def write_bespoke_prop_glb(path, pid, scene_spec, tex_blobs):
    """Write single-node or multi-node glTF 2.0 binary (.glb) with child translations & extras."""
    g = glbio.GlbWriter()
    g.j['asset']['generator'] = 'core/charactermodels/tools/build_skywatch_trade_props.py'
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
    if 'emissive' in tex_blobs:
        mat['emissiveTexture'] = add_tex(tex_blobs['emissive'])
        mat['emissiveFactor'] = [1.0, 1.0, 1.0]

    g.j['images'] = imgs
    g.j['textures'] = texs
    g.j['samplers'] = [{'magFilter': 9729, 'minFilter': 9987, 'wrapS': 10497, 'wrapT': 10497}]
    g.j['materials'] = [mat]

    meshes = []
    nodes = []

    def append_mesh(mname, Pm, Nm, UVm, Tm):
        prim = {
            'attributes': {
                'POSITION': g.acc(Pm.astype(np.float32), 'VEC3', 34962, minmax=True),
                'NORMAL': g.acc(Nm.astype(np.float32), 'VEC3', 34962),
                'TEXCOORD_0': g.acc(UVm.astype(np.float32), 'VEC2', 34962),
            },
            'indices': g.acc(Tm.reshape(-1).astype(np.uint32), 'SCALAR', 34963),
            'material': 0,
        }
        meshes.append({'name': mname, 'primitives': [prim]})
        return len(meshes) - 1

    root_node = {'name': scene_spec['root_name']}
    if scene_spec['root_mesh'] is not None:
        P0, N0, UV0, T0 = scene_spec['root_mesh']
        root_node['mesh'] = append_mesh(scene_spec['root_name'] + '_mesh', P0, N0, UV0, T0)
    nodes.append(root_node)

    children = scene_spec.get('children', [])
    if children:
        child_indices = []
        for ch in children:
            Pc, Nc, UVc, Tc = ch['mesh']
            m_idx = append_mesh(ch['name'] + '_mesh', Pc, Nc, UVc, Tc)
            c_node = {'name': ch['name'], 'mesh': m_idx}
            tr = ch.get('translation')
            if tr is not None and any(abs(float(x)) > 1e-7 for x in tr):
                c_node['translation'] = [round(float(x), 6) for x in tr]
            if ch.get('extras') is not None:
                c_node['extras'] = ch['extras']
            nodes.append(c_node)
            child_indices.append(len(nodes) - 1)
        root_node['children'] = child_indices

    g.j['meshes'] = meshes
    g.j['nodes'] = nodes
    g.j['scenes'], g.j['scene'] = [{'nodes': [0]}], 0
    with open(path, 'wb') as f:
        f.write(g.bytes())


def _thumb_view_matrix(entry):
    pid = entry['id']
    if pid == 'brass_astrolabe':
        return rot_x(-28) @ rot_y(18) @ np.array([[0, 1, 0], [0, 0, 1], [1, 0, 0]], dtype=float)
    if pid in ('tandoori_naan', 'apricot_laddoo'):
        # +X is top glazed/blistered crust, +Z is front bite tip! Show appetizing 3/4 top view!
        base = np.array([[0, 1, 0], [0, 0, 1], [1, 0, 0]], dtype=float)
        return rot_x(-34) @ rot_z(-22) @ base
    if entry.get('upright') == [1, 0, 0]:
        base = np.array([[0, 1, 0], [1, 0, 0], [0, 0, 1]], dtype=float)
        return rot_x(32) @ rot_y(-24) @ base
    if entry.get('hang') == [0, 0, 1]:
        base = np.array([[0, 1, 0], [0, 0, -1], [-1, 0, 0]], dtype=float)
        return rot_x(20) @ rot_y(-28) @ base
    if entry.get('upright') == [0, 1, 0]:
        return rot_x(24) @ rot_y(-32)
    if entry.get('grip') == 'trigger':
        return rot_z(34) @ rot_x(18) @ rot_y(72)
    if pid == 'baker_peel':
        return rot_z(-38) @ rot_x(24) @ rot_y(62)
    return rot_z(-36) @ rot_x(18) @ rot_y(-64)


def render_prop_thumb_256(out_png, scene_spec, tex_blobs, entry):
    P, N, UV, T = flatten_scene_meshes(scene_spec)
    W = H = 448
    R = _thumb_view_matrix(entry)
    P_v = P @ R.T
    N_v = N @ R.T

    lo, hi = P_v.min(0), P_v.max(0)
    P_v -= 0.5 * (lo + hi)
    span = max(1e-4, max(hi[0] - lo[0], hi[1] - lo[1]))
    scale = (W * 0.86) / span
    sx = P_v[:, 0] * scale + W * 0.5
    sy = -P_v[:, 1] * scale + H * 0.5
    sz = P_v[:, 2] * scale

    tex_arr = np.asarray(tex_blobs['base_pil'].convert('RGB'), dtype=np.float32)
    mr_arr = np.asarray(tex_blobs['mr_pil'].convert('RGB'), dtype=np.float32) / 255.0
    em_arr = np.asarray(tex_blobs['emissive_pil'].convert('RGB'), dtype=np.float32) if 'emissive_pil' in tex_blobs else None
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

        lit = base_c * diff + spec_col
        if em_arr is not None:
            lit = lit + em_arr[ty, tx] * 0.65
        rgb = np.clip(lit, 0.0, 255.0).astype(np.uint8)
        c_slice = img_buf[iy0:iy1 + 1, ix0:ix1 + 1]
        c_slice[hit, :3] = rgb
        c_slice[hit, 3] = 255

    im = Image.fromarray(img_buf, 'RGBA').resize((256, 256), Image.LANCZOS)
    im.save(out_png, 'PNG', optimize=True)


# ==============================================================================
# Main Build Entrypoint (13 Props)
# ==============================================================================
BUILDERS = [
    build_brass_astrolabe,
    build_brass_spyglass,
    build_chai_kettle,
    build_serving_tray,
    build_smith_tongs,
    build_baker_peel,
    build_mortar_pestle,
    build_abacus_ledger,
    build_copper_lota,
    build_pruning_shears,
    build_chai_glass,
    build_tandoori_naan,
    build_apricot_laddoo,
]


def main():
    os.makedirs(OUT_PROPS, exist_ok=True)
    os.makedirs(OUT_THUMBS, exist_ok=True)
    os.makedirs(os.path.dirname(OUT_MANIFEST), exist_ok=True)

    manifest_props = []
    print("=== Building 13 Bespoke Jamtokku / Skywatch Civic, Trade & Edible Hand Props ===")
    for build_fn in BUILDERS:
        scene_spec, blobs, entry = build_fn()
        pid = entry['id']
        P_all, _, _, T_all = flatten_scene_meshes(scene_spec)
        n_tris = len(T_all)
        assert 800 <= n_tris <= 2650, f"{pid}: triangle count {n_tris} outside [800, 2650]!"

        glb_path = os.path.join(OUT_PROPS, f"{pid}.glb")
        thumb_path = os.path.join(OUT_THUMBS, f"{pid}.png")

        write_bespoke_prop_glb(glb_path, pid, scene_spec, blobs)
        render_prop_thumb_256(thumb_path, scene_spec, blobs, entry)
        manifest_props.append(entry)

        lo = P_all.min(0).round(3).tolist()
        hi = P_all.max(0).round(3).tolist()
        c_names = [c['name'] for c in scene_spec['children']]
        nodes_info = f"nodes=[{scene_spec['root_name']}" + (f" -> {', '.join(c_names)}]" if c_names else "]")
        print(f"  {pid:18s} | {entry['hand']} | grip={entry['grip']:7s} | {n_tris:4d} tris | {nodes_info} | bbox={lo}..{hi}")

    with open(OUT_MANIFEST, 'w', encoding='utf-8', newline='\n') as f:
        json.dump({'props': manifest_props}, f, indent=2)
    print(f"=== Wrote {len(manifest_props)} entries -> {OUT_MANIFEST} ===")


if __name__ == '__main__':
    main()
