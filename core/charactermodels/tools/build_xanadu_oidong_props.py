#!/usr/bin/env python3
"""Build all 39 Wave-1 Oidong, High Rift & Xanadu Procedural 1K PBR Hand Props.

Covers Tier 1A–1D of oidong_highrift_xanadu_prop_scope.md:
  - 1A (11 props): Decree, Prismarchy & Eight-Order Ritual / Watch Props (incl. 3-node Tassel_0 -> Tassel_0_tip & Slot_Contents_0)
  - 1B (8 props):  Oidong / Longsong Scholarly, Printing, Courier & Containment Props (incl. 3-node Tassel_0 -> Tassel_0_tip)
  - 1C (13 props): Court, Musical, Mint, Glazier, Mining & Detachable Slot_* Trade Props
  - 1D (7 props):  Standalone Progressive Consumables (Sip_0..2 & Bite_0..2)

Outputs ONLY:
  1. pieces/props/<id>.glb (ONLY for the 39 new prop IDs, 1024x1024 glTF 2.0 PBR)
  2. tools/garments/cultures/xanadu_oidong_props_manifest.json ({"props": [...], "peoples_hold_updates": {...}})
  3. Optional --contact-sheet <png_path> multi-angle + slot-detach + edible-stage verification contact sheet

Strictly non-destructive: does NOT modify data/props.json, data/peoples.json, data/*/kit.json, or dist/.
"""
import argparse
import io
import json
import math
import os
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAT_ROOT = os.path.join(os.path.dirname(HERE), 'materials')
LIB_DIR = os.path.join(MAT_ROOT, 'library')
PAT_DIR = os.path.join(MAT_ROOT, 'patterns')
OUT_PROPS = os.path.join(HERE, 'pieces', 'props')
OUT_MANIFEST = os.path.join(HERE, 'tools', 'garments', 'cultures', 'xanadu_oidong_props_manifest.json')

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
# Real Material Library & Pattern Texture Loader + Git LFS Guard (> 2048 bytes)
# ==============================================================================
_TEX_CACHE = {}


def height_to_normal(height_field, strength=3.2):
    gy, gx = np.gradient(height_field.astype(np.float32))
    nx = -gx * strength
    ny = -gy * strength
    nz = np.ones_like(nx)
    ln = np.maximum(np.sqrt(nx * nx + ny * ny + nz * nz), 1e-6)
    out = np.stack([(nx / ln) * 0.5 + 0.5, (ny / ln) * 0.5 + 0.5, (nz / ln) * 0.5 + 0.5], axis=-1)
    return np.clip(out, 0.0, 1.0)


def blend_normal(nrm_base, nrm_detail, weight=0.72):
    b = nrm_base * 2.0 - 1.0
    d = nrm_detail * 2.0 - 1.0
    rx = b[..., 0] + d[..., 0] * weight
    ry = b[..., 1] + d[..., 1] * weight
    rz = b[..., 2]
    ln = np.maximum(np.sqrt(rx * rx + ry * ry + rz * rz), 1e-6)
    return np.stack([rx / ln * 0.5 + 0.5, ry / ln * 0.5 + 0.5, rz / ln * 0.5 + 0.5], axis=-1)


def _synth_fallback_pbr(folder, size=512):
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32) / float(size)
    grain = 0.5 + 0.25 * np.sin(2.0 * math.pi * (xx * 8.0 + 0.16 * np.sin(2.0 * math.pi * yy * 3.0)))
    grain += 0.15 * np.cos(2.0 * math.pi * (yy * 14.0 - xx * 5.0))
    grain = np.clip(grain, 0.05, 0.95)
    f_low = folder.lower()
    if 'opal' in f_low or 'moonglass' in f_low or 'ammolite' in f_low:
        irid_r = 0.78 + 0.18 * np.sin(2.0 * math.pi * (xx * 5.0 + yy * 3.0))
        irid_g = 0.84 + 0.14 * np.sin(2.0 * math.pi * (xx * 4.0 - yy * 6.0 + 0.33))
        irid_b = 0.92 + 0.08 * np.cos(2.0 * math.pi * (xx * 6.0 + yy * 4.0))
        alb = np.clip(np.dstack([irid_r, irid_g, irid_b]), 0.05, 0.99)
        rgh = np.clip(0.14 + 0.08 * grain, 0.05, 0.35)
        nrm = height_to_normal(grain, strength=1.6)
        return alb.astype(np.float32), rgh.astype(np.float32), nrm.astype(np.float32)
    if 'wood' in f_low:
        base = np.array([0.48, 0.30, 0.17], dtype=np.float32)
        rgh = np.clip(0.62 - 0.12 * grain, 0.20, 0.88)
    elif 'copper' in f_low:
        base = np.array([0.80, 0.45, 0.29], dtype=np.float32)
        rgh = np.clip(0.32 + 0.10 * grain, 0.12, 0.62)
    elif 'bronze' in f_low or 'gold' in f_low or 'zari' in f_low:
        base = np.array([0.80, 0.64, 0.30], dtype=np.float32)
        rgh = np.clip(0.30 + 0.10 * grain, 0.10, 0.60)
    elif 'steel' in f_low or 'iron' in f_low or 'lead' in f_low:
        base = np.array([0.56, 0.58, 0.62], dtype=np.float32)
        rgh = np.clip(0.40 + 0.12 * grain, 0.14, 0.78)
    elif 'urushi' in f_low or 'crimson' in f_low:
        base = np.array([0.62, 0.10, 0.10], dtype=np.float32)
        rgh = np.clip(0.18 + 0.06 * grain, 0.08, 0.40)
    elif 'teal' in f_low or 'celadon' in f_low or 'kashi' in f_low:
        base = np.array([0.54, 0.72, 0.62], dtype=np.float32)
        rgh = np.clip(0.22 + 0.08 * grain, 0.08, 0.48)
    else:
        base = np.array([0.84, 0.78, 0.66], dtype=np.float32)
        rgh = np.clip(0.68 + 0.08 * grain, 0.25, 0.92)
    alb = np.clip(base.reshape(1, 1, 3) * (0.82 + 0.36 * grain[..., None]), 0.02, 0.98)
    nrm = height_to_normal(grain, strength=2.2)
    return alb.astype(np.float32), rgh.astype(np.float32), nrm.astype(np.float32)


def load_pbr_source(folder, size=512):
    """Load real hydrated (albedo, roughness, normal) with os.path.getsize(fp) > 2048 Git LFS guard."""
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
        rgh = Image.new('L', (size, size), 165)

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


class PbrAtlas1024:
    """True 1024x1024 1K glTF PBR Atlas:
       - Left half (x = 0..512): 512x1024 Hero Canvas (or split top 512x512 + bottom 512x512)
       - Right half (x = 512..1024): 8 independent 256x256 material tiles with 16 px bleed-safe UV padding
    """
    SIZE = 1024
    HALF = 512
    UV_HERO = (0.015, 0.015, 0.485, 0.985)
    UV_HERO_TOP = (0.016, 0.016, 0.484, 0.484)
    UV_HERO_BOT = (0.016, 0.516, 0.484, 0.984)
    SLOTS = [
        (512,   0, 256, 256),
        (768,   0, 256, 256),
        (512, 256, 256, 256),
        (768, 256, 256, 256),
        (512, 512, 256, 256),
        (768, 512, 256, 256),
        (512, 768, 256, 256),
        (768, 768, 256, 256),
    ]

    def __init__(self):
        S = self.SIZE
        self.alb = np.full((S, S, 3), 0.35, dtype=np.float32)
        self.rgh = np.full((S, S), 0.68, dtype=np.float32)
        self.met = np.zeros((S, S), dtype=np.float32)
        self.ao = np.ones((S, S), dtype=np.float32)
        self.nrm = np.dstack([
            np.full((S, S), 0.5, dtype=np.float32),
            np.full((S, S), 0.5, dtype=np.float32),
            np.ones((S, S), dtype=np.float32),
        ])

    @classmethod
    def slot_uv(cls, idx, pad=16.0):
        x0, y0, w, h = cls.SLOTS[idx]
        S = float(cls.SIZE)
        return ((x0 + pad) / S, (y0 + pad) / S, (x0 + w - pad) / S, (y0 + h - pad) / S)

    def set_slot(self, idx, folder, tint=(1.0, 1.0, 1.0), contrast=1.0, metallic=0.0,
                 rough_bias=0.0, rough_scale=1.0, repeat=1.0):
        x0, y0, w, h = self.SLOTS[idx]
        src = load_pbr_source(folder, 512)
        a, r, m, n = sample_tiled(src, h, w, repeat, repeat, tint, contrast, metallic, rough_bias, rough_scale)
        self.alb[y0:y0 + h, x0:x0 + w] = a
        self.rgh[y0:y0 + h, x0:x0 + w] = r
        self.met[y0:y0 + h, x0:x0 + w] = m
        self.nrm[y0:y0 + h, x0:x0 + w] = n
        return self.slot_uv(idx)

    def set_hero_base(self, folder, tint=(1.0, 1.0, 1.0), contrast=1.0, metallic=0.0,
                      rough_bias=0.0, rough_scale=1.0, repeat_y=2.0, repeat_x=1.0, half=None):
        src = load_pbr_source(folder, 512)
        if half == 'top':
            y0, y1, h = 0, 512, 512
        elif half == 'bot':
            y0, y1, h = 512, 1024, 512
        else:
            y0, y1, h = 0, 1024, 1024
        a, r, m, n = sample_tiled(src, h, 512, repeat_y, repeat_x, tint, contrast, metallic, rough_bias, rough_scale)
        self.alb[y0:y1, :512] = a
        self.rgh[y0:y1, :512] = r
        self.met[y0:y1, :512] = m
        self.nrm[y0:y1, :512] = n

    def overlay_hero_art(self, rgba_pil, met_val=0.0, rough_val=0.55, bump_strength=3.5,
                         met_pil=None, rough_pil=None, half=None):
        if half == 'top':
            y0, y1, th = 0, 512, 512
        elif half == 'bot':
            y0, y1, th = 512, 1024, 512
        else:
            y0, y1, th = 0, 1024, 1024
        if rgba_pil.size != (512, th):
            rgba_pil = rgba_pil.resize((512, th), Image.LANCZOS)
        arr = np.asarray(rgba_pil.convert('RGBA'), dtype=np.float32) / 255.0
        alpha = arr[..., 3:4]
        a_2d = arr[..., 3]
        self.alb[y0:y1, :512] = self.alb[y0:y1, :512] * (1.0 - alpha) + arr[..., :3] * alpha
        if rough_pil is not None:
            if rough_pil.size != (512, th):
                rough_pil = rough_pil.resize((512, th), Image.LANCZOS)
            rv = np.asarray(rough_pil.convert('L'), dtype=np.float32) / 255.0
            self.rgh[y0:y1, :512] = self.rgh[y0:y1, :512] * (1.0 - a_2d) + rv * a_2d
        else:
            self.rgh[y0:y1, :512] = self.rgh[y0:y1, :512] * (1.0 - a_2d) + rough_val * a_2d
        if met_pil is not None:
            if met_pil.size != (512, th):
                met_pil = met_pil.resize((512, th), Image.LANCZOS)
            mv = np.asarray(met_pil.convert('L'), dtype=np.float32) / 255.0
            self.met[y0:y1, :512] = self.met[y0:y1, :512] * (1.0 - a_2d) + mv * a_2d
        else:
            self.met[y0:y1, :512] = self.met[y0:y1, :512] * (1.0 - a_2d) + met_val * a_2d
        lum = 0.299 * arr[..., 0] + 0.587 * arr[..., 1] + 0.114 * arr[..., 2]
        h_map = a_2d * (0.45 + 0.55 * lum)
        n_det = height_to_normal(h_map, strength=bump_strength)
        self.nrm[y0:y1, :512] = blend_normal(self.nrm[y0:y1, :512], n_det, weight=0.78)
        edge_ao = np.clip(1.0 - 0.20 * np.abs(np.gradient(a_2d)[0] + np.gradient(a_2d)[1]), 0.72, 1.0)
        self.ao[y0:y1, :512] *= edge_ao

    def encode_blobs(self, emissive_arr=None):
        base_pil = Image.fromarray(np.clip(self.alb * 255.0, 0, 255).astype(np.uint8), 'RGB')
        mr_arr = np.dstack([
            np.clip(self.ao * 255.0, 0, 255).astype(np.uint8),
            np.clip(self.rgh * 255.0, 0, 255).astype(np.uint8),
            np.clip(self.met * 255.0, 0, 255).astype(np.uint8),
        ])
        mr_pil = Image.fromarray(mr_arr, 'RGB')
        nrm_pil = Image.fromarray(np.clip(self.nrm * 255.0, 0, 255).astype(np.uint8), 'RGB')

        def jpg_bytes(im, q=92):
            b = io.BytesIO()
            im.save(b, 'JPEG', quality=q, subsampling=0, optimize=True)
            return b.getvalue()

        out = {
            'base': jpg_bytes(base_pil, 92),
            'mr': jpg_bytes(mr_pil, 92),
            'nrm': jpg_bytes(nrm_pil, 92),
            'mime': 'image/jpeg',
            'metallicFactor': 1.0,
            'roughnessFactor': 1.0,
            'base_pil': base_pil,
            'mr_pil': mr_pil,
            'nrm_pil': nrm_pil,
        }
        if emissive_arr is not None:
            em_pil = Image.fromarray(np.clip(emissive_arr * 255.0, 0, 255).astype(np.uint8), 'RGB')
            out['emissive'] = jpg_bytes(em_pil, 90)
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
        assert np.isfinite(P).all() and np.isfinite(N).all() and np.isfinite(UV).all(), "NaN/Inf in finalized mesh!"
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
                   n_seg=28, n_sides=8, tooth_amp=0.0, tooth_freq=12):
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
              flute_amp=0.0, flute_freq=12, flip=False, phase=0.0):
    ctr = np.asarray(center_xyz, dtype=float)
    basis = {
        'x': (np.array([1.0, 0.0, 0.0]), np.array([0.0, 1.0, 0.0]), np.array([0.0, 0.0, 1.0])),
        'y': (np.array([0.0, 1.0, 0.0]), np.array([0.0, 0.0, 1.0]), np.array([1.0, 0.0, 0.0])),
        'z': (np.array([0.0, 0.0, 1.0]), np.array([1.0, 0.0, 0.0]), np.array([0.0, 1.0, 0.0])),
    }[axis]
    ax_v, u_v, v_v = basis
    angles = np.linspace(0.0, 2.0 * math.pi, n_sides, endpoint=False) + phase
    rings = np.zeros((len(hr_points), n_sides, 3), dtype=float)
    for i, item in enumerate(hr_points):
        h, r = item[0], item[1]
        fl_w = item[2] if len(item) > 2 else 1.0
        c_i = ctr + ax_v * h
        for k, a in enumerate(angles):
            fl = 1.0 + (flute_amp * fl_w) * math.cos(flute_freq * (a - phase))
            rr = max(1e-4, r * fl)
            rings[i, k] = c_i + u_v * (rr * math.cos(a)) + v_v * (rr * math.sin(a))
    add_loft(mesh, rings, uv_rect, cap0=cap0, cap1=cap1, flip=flip)


def add_polar_disc(mesh, center_xyz, axis, r_outer, uv_rect, n_seg=28, n_rad=3, camber=0.0, flip_normal=False,
                   lobe_amp=0.0, lobe_freq=8):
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
            lb = 1.0 + lobe_amp * (rf ** 1.5) * math.cos(lobe_freq * a)
            P.append(ctr + n_dir * h_off + u_v * (r_outer * rf * lb * ca) + v_v * (r_outer * rf * lb * sa))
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


def add_sphere(mesh, center_xyz, r_xyz, uv_rect, n_lat=10, n_lon=16):
    ctr = np.asarray(center_xyz, dtype=float)
    rx, ry, rz = np.broadcast_to(np.asarray(r_xyz, dtype=float), (3,))
    lats = np.linspace(-0.485 * math.pi, 0.485 * math.pi, n_lat)
    angs = np.linspace(0.0, 2.0 * math.pi, n_lon, endpoint=False)
    rings = np.zeros((n_lat, n_lon, 3), dtype=float)
    for i, phi in enumerate(lats):
        cp, sp = math.cos(phi), math.sin(phi)
        for k, th in enumerate(angs):
            rings[i, k] = ctr + np.array([rx * cp * math.cos(th), ry * sp, rz * cp * math.sin(th)])
    add_loft(mesh, rings, uv_rect, cap0=True, cap1=True)


def add_oriented_box(mesh, center, size_xyz, uv_faces, R=None, subdiv=1):
    """Add an oriented box (optionally subdivided per face so triangle budgets & shading stay rich)."""
    c = np.asarray(center, dtype=float)
    hx, hy, hz = 0.5 * np.asarray(size_xyz, dtype=float)
    R = np.eye(3) if R is None else np.asarray(R, dtype=float)

    def get_uv(key):
        return uv_faces.get(key, uv_faces['default']) if isinstance(uv_faces, dict) else uv_faces

    faces = [
        ('+x', [1, 0, 0], [hx, -hy, -hz], [0, 2 * hy, 0], [0, 0, 2 * hz]),
        ('-x', [-1, 0, 0], [-hx, hy, -hz], [0, -2 * hy, 0], [0, 0, 2 * hz]),
        ('+y', [0, 1, 0], [hx, hy, -hz], [-2 * hx, 0, 0], [0, 0, 2 * hz]),
        ('-y', [0, -1, 0], [-hx, -hy, -hz], [2 * hx, 0, 0], [0, 0, 2 * hz]),
        ('+z', [0, 0, 1], [-hx, -hy, hz], [2 * hx, 0, 0], [0, 2 * hy, 0]),
        ('-z', [0, 0, -1], [hx, -hy, -hz], [-2 * hx, 0, 0], [0, 2 * hy, 0]),
    ]
    P, N, UV, T = [], [], [], []
    S = max(1, int(subdiv))
    for key, nrm_loc, p0, du_v, dv_v in faces:
        u0, v0, u1, v1 = get_uv(key)
        base_i = len(P)
        nw = R @ np.asarray(nrm_loc, dtype=float)
        p0 = np.asarray(p0, dtype=float)
        du_v = np.asarray(du_v, dtype=float)
        dv_v = np.asarray(dv_v, dtype=float)
        for iv in range(S + 1):
            fv = iv / float(S)
            for iu in range(S + 1):
                fu = iu / float(S)
                P.append(c + R @ (p0 + fu * du_v + fv * dv_v))
                N.append(nw)
                UV.append([u0 + fu * (u1 - u0), v1 - fv * (v1 - v0)])
        stride = S + 1
        for iv in range(S):
            for iu in range(S):
                a = base_i + iv * stride + iu
                b = a + 1
                cc = a + stride + 1
                d = a + stride
                T.append([a, b, cc])
                T.append([a, cc, d])
    mesh.add_raw(P, N, UV, T)


def add_bite_stage_patch(mesh, eval_fn, s0_fn, s1_fn, uv_top, uv_bot, uv_crumb,
                         cap_s0_crumb=True, cap_s1_crumb=True, n_u=19, n_s=8, top_axis=0):
    """Sculpt one seamless progressive bite chunk over u in [-1..1] and s in [s0(u)..s1(u)]."""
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
        mid_t = T_arr[len(T_arr) // 2]
        fn_m = np.cross(P_f[mid_t[1]] - P_f[mid_t[0]], P_f[mid_t[2]] - P_f[mid_t[0]])
        want_sgn = 1.0 if is_top else -1.0
        if fn_m[top_axis] * want_sgn < 0:
            T_arr = T_arr[:, [0, 2, 1]]
        N_f = compute_smooth_normals(P_f, T_arr)
        mesh.add_raw(P_f, N_f, UV_f, T_arr)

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
            Pw.append(0.5 * (pt_b + pt_t) + np.array([0.0, 0.0, (0.0014 if is_front else -0.0014) * (1.0 - u * u)]))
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
# Recursive Multi-Node Scene Graph & Tassel_0 -> Tassel_0_tip Builder
# ==============================================================================
def single_node_scene(pid, mesh_obj):
    return {
        'root_name': pid,
        'root_mesh': mesh_obj.finalize(),
        'children': [],
    }


def make_tassel_subtree(attach_xyz, l1, l2, mesh_seg1, mesh_seg2):
    """Build exact 3-node Verlet tassel child subtree matching 50-figure.js & kchar_figure.gd:
       - Tassel_0: translation=attach_xyz, extras={'l1': l1, 'l2': l2}, mesh along +Z [0 .. +l1]
       - Tassel_0_tip (child of Tassel_0): translation=[0, 0, l1], mesh along +Z [0 .. +l2]
    """
    return {
        'name': 'Tassel_0',
        'mesh': mesh_seg1.finalize(),
        'translation': [round(float(x), 6) for x in attach_xyz],
        'extras': {'l1': round(float(l1), 4), 'l2': round(float(l2), 4)},
        'children': [
            {
                'name': 'Tassel_0_tip',
                'mesh': mesh_seg2.finalize(),
                'translation': [0.0, 0.0, round(float(l1), 6)],
                'extras': None,
                'children': [],
            }
        ],
    }


def flatten_scene_meshes(scene_spec, hidden_names=None, pose_tassels_down=False):
    """Recursively flatten visible scene nodes into world-space (P, N, UV, T)."""
    hidden = set(hidden_names or ())
    Ps, Ns, UVs, Ts = [], [], [], []
    v_off = [0]

    def visit(name, mesh_tup, tr_parent, R_parent, children):
        if name in hidden:
            return
        R_cur = R_parent
        if pose_tassels_down and name == 'Tassel_0':
            # Rotate +Z rest tassel axis down toward -Y (+ slight outward flair) for natural static preview!
            R_cur = rot_x(78.0) @ rot_y(14.0)
        elif pose_tassels_down and name == 'Tassel_0_tip':
            R_cur = R_parent @ rot_x(8.0)
        if mesh_tup is not None:
            Pm, Nm, UVm, Tm = mesh_tup
            Pw = Pm @ R_cur.T + tr_parent
            Nw = Nm @ R_cur.T
            Nw /= np.maximum(np.linalg.norm(Nw, axis=1, keepdims=True), 1e-8)
            Ps.append(Pw)
            Ns.append(Nw)
            UVs.append(UVm)
            Ts.append(Tm + v_off[0])
            v_off[0] += len(Pm)
        for ch in (children or ()):
            c_tr = np.asarray(ch.get('translation', [0.0, 0.0, 0.0]), dtype=float)
            visit(ch['name'], ch.get('mesh'), tr_parent + (R_cur @ c_tr), R_cur, ch.get('children', []))

    visit(scene_spec['root_name'], scene_spec.get('root_mesh'),
          np.zeros(3, dtype=float), np.eye(3, dtype=float), scene_spec.get('children', []))

    if not Ps:
        return np.zeros((0, 3)), np.zeros((0, 3)), np.zeros((0, 2), dtype=np.float32), np.zeros((0, 3), dtype=np.int64)
    return np.vstack(Ps), np.vstack(Ns), np.vstack(UVs), np.vstack(Ts)


def write_bespoke_prop_glb(path, pid, scene_spec, tex_blobs):
    """Write single-node or recursive multi-node glTF 2.0 binary (.glb) with child translations & extras."""
    g = glbio.GlbWriter()
    g.j['asset']['generator'] = 'core/charactermodels/tools/build_xanadu_oidong_props.py'
    mime = tex_blobs.get('mime', 'image/jpeg')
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

    def emit_node(name, mesh_tup, tr, extras, children):
        nd = {'name': name}
        if mesh_tup is not None:
            Pm, Nm, UVm, Tm = mesh_tup
            nd['mesh'] = append_mesh(name + '_mesh', Pm, Nm, UVm, Tm)
        if tr is not None and any(abs(float(x)) > 1e-7 for x in tr):
            nd['translation'] = [round(float(x), 6) for x in tr]
        if extras is not None:
            nd['extras'] = extras
        my_idx = len(nodes)
        nodes.append(nd)
        if children:
            c_indices = [
                emit_node(ch['name'], ch.get('mesh'), ch.get('translation'), ch.get('extras'), ch.get('children', []))
                for ch in children
            ]
            nd['children'] = c_indices
        return my_idx

    emit_node(scene_spec['root_name'], scene_spec.get('root_mesh'), None, None, scene_spec.get('children', []))
    g.j['meshes'] = meshes
    g.j['nodes'] = nodes
    g.j['scenes'], g.j['scene'] = [{'nodes': [0]}], 0
    with open(path, 'wb') as f:
        f.write(g.bytes())


# ==============================================================================
# Shared Tocharian Sound-Grid & Eight-Spoke Prismarchy Hero Art Helpers
# ==============================================================================
def draw_soundgrid_rows(draw_obj, x0, y0, x1, y1, ink_col=(246, 214, 118, 235), rule_col=None, n_rows=6, seed=101):
    rng = np.random.default_rng(seed)
    rows_y = np.linspace(y0, y1, n_rows + 1)
    for r_i in range(n_rows):
        ya = int(rows_y[r_i])
        yb = int(rows_y[r_i + 1])
        ym = (ya + yb) // 2
        if rule_col is not None:
            draw_obj.line([(x0, ya), (x1, ya)], fill=rule_col, width=2)
        draw_obj.line([(x0 + 6, ym - 4), (x1 - 6, ym - 4)], fill=ink_col, width=2)
        x_cur = x0 + 10
        while x_cur < x1 - 16:
            gw = int(rng.integers(10, 20))
            kind = int(rng.integers(0, 4))
            if kind == 0:
                draw_obj.arc([x_cur, ym - 7, x_cur + gw, ym + 9], 0, 270, fill=ink_col, width=2)
            elif kind == 1:
                draw_obj.line([(x_cur + gw // 2, ym - 8), (x_cur + gw // 2, ym + 9)], fill=ink_col, width=2)
                draw_obj.line([(x_cur + 2, ym + 3), (x_cur + gw - 2, ym - 2)], fill=ink_col, width=2)
            elif kind == 2:
                draw_obj.ellipse([x_cur + 2, ym - 5, x_cur + gw - 2, ym + 7], outline=ink_col, width=2)
            else:
                draw_obj.line([(x_cur + 2, ym - 4), (x_cur + 2, ym + 8), (x_cur + gw - 2, ym + 4)], fill=ink_col, width=2)
            if rng.random() < 0.45:
                draw_obj.ellipse([x_cur + gw // 2 - 2, ym - 12, x_cur + gw // 2 + 2, ym - 8], fill=ink_col)
            x_cur += gw + int(rng.integers(4, 9))


def draw_eight_spoke_wheel(draw_obj, cx, cy, r_outer, r_hub, gold_col=(248, 214, 110, 245), accent_col=(36, 128, 196, 230)):
    draw_obj.ellipse([cx - r_outer, cy - r_outer, cx + r_outer, cy + r_outer], outline=gold_col, width=5)
    r_in = int(r_outer * 0.82)
    draw_obj.ellipse([cx - r_in, cy - r_in, cx + r_in, cy + r_in], outline=gold_col, width=3)
    for k in range(8):
        a = k * math.pi / 4.0
        x1 = cx + r_in * math.cos(a)
        y1 = cy + r_in * math.sin(a)
        draw_obj.line([(cx, cy), (x1, y1)], fill=gold_col, width=4)
        xm = cx + (r_outer + 5) * math.cos(a)
        ym = cy + (r_outer + 5) * math.sin(a)
        draw_obj.ellipse([xm - 4, ym - 4, xm + 4, ym + 4], fill=gold_col)
        a_mid = a + math.pi / 8.0
        xj = cx + 0.56 * r_in * math.cos(a_mid)
        yj = cy + 0.56 * r_in * math.sin(a_mid)
        draw_obj.ellipse([xj - 4, yj - 4, xj + 4, yj + 4], fill=accent_col)
    draw_obj.ellipse([cx - r_hub, cy - r_hub, cx + r_hub, cy + r_hub], fill=accent_col, outline=gold_col, width=3)


# ==============================================================================
# GROUP 1A — Decree, Prismarchy & Eight-Order Ritual / Watch Props (11 Props)
# ==============================================================================
def build_xan_hand_mani_wheel():
    """#1 xan_hand_mani_wheel (R, fist, upright:[0,1,0]): 0.34 m H rosewood spindle + Ø 0.09 m copper-gilt
       8-spoke Tocharian sound-grid prayer drum + 3-node Tassel_0 -> Tassel_0_tip counterweight bead on chain."""
    atlas = PbrAtlas1024()
    atlas.set_hero_base('dalab/cahokia-copper-repousse', tint=(1.18, 0.76, 0.44), contrast=1.18, metallic=0.92,
                        rough_bias=-0.28, rough_scale=0.62, repeat_y=1.5, repeat_x=2.0, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    im_m = Image.new('L', (512, 512), 235)
    im_r = Image.new('L', (512, 512), 68)
    d = ImageDraw.Draw(im)
    gilt = (250, 214, 108, 245)
    turq = (36, 178, 172, 235)
    lapis = (28, 66, 158, 235)
    d.rectangle([0, 0, 512, 54], fill=gilt)
    d.rectangle([0, 458, 512, 512], fill=gilt)
    d.rectangle([0, 58, 512, 92], fill=lapis)
    d.rectangle([0, 420, 512, 454], fill=lapis)
    ImageDraw.Draw(im_m).rectangle([0, 58, 512, 92], fill=30)
    ImageDraw.Draw(im_m).rectangle([0, 420, 512, 454], fill=30)
    for x_p in range(32, 512, 64):
        draw_eight_spoke_wheel(d, x_p, 256, 26, 8, gold_col=gilt, accent_col=turq)
        d.ellipse([x_p - 8, 67, x_p + 8, 83], fill=turq, outline=gilt, width=2)
        d.ellipse([x_p - 8, 429, x_p + 8, 445], fill=turq, outline=gilt, width=2)
    draw_soundgrid_rows(d, 12, 102, 500, 212, ink_col=gilt, n_rows=3, seed=1101)
    draw_soundgrid_rows(d, 12, 300, 500, 410, ink_col=gilt, n_rows=3, seed=1102)
    atlas.overlay_hero_art(im, bump_strength=3.6, met_pil=im_m, rough_pil=im_r, half='top')

    uv_rosewood = atlas.set_slot(0, 'wood.kundal.abysslac', tint=(0.76, 0.34, 0.26), contrast=1.20, rough_bias=-0.16)
    uv_gilt = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.28, 1.04, 0.52), metallic=0.95, rough_bias=-0.38)
    uv_copper = atlas.set_slot(2, 'dalab/cahokia-copper-repousse', tint=(1.15, 0.68, 0.45), metallic=0.92, rough_bias=-0.28)
    uv_turq = atlas.set_slot(3, 'tile.kashi.teal_relief', tint=(0.45, 1.15, 1.12), metallic=0.08, rough_bias=-0.35)

    # Total height 0.34 m: y = -0.110 .. +0.230
    m = SculptMesh()
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.110, 0.005), (-0.104, 0.0145), (-0.094, 0.0105), (-0.075, 0.0138),
        (-0.035, 0.0155), (0.000, 0.0162), (0.035, 0.0145), (0.052, 0.0115),
    ], uv_rosewood, n_sides=18, cap0=True, cap1=True)
    # Gilt brass ferrules & lotus guard saucer
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.110, 0.004), (-0.105, 0.0152), (-0.097, 0.0120)
    ], uv_gilt, n_sides=18, cap0=True)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (0.044, 0.0125), (0.050, 0.028, 1.0), (0.055, 0.032, 1.0), (0.058, 0.012)
    ], uv_gilt, n_sides=20, flute_amp=0.06, flute_freq=8)
    # Prayer cylinder Ø 0.090 m (r = 0.045 m), y = 0.058 .. 0.178
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (0.058, 0.041), (0.062, 0.0462), (0.068, 0.0450), (0.118, 0.0456),
        (0.168, 0.0450), (0.174, 0.0462), (0.178, 0.041),
    ], PbrAtlas1024.UV_HERO_TOP, n_sides=28, cap0=True, cap1=True)
    for yr in (0.063, 0.118, 0.173):
        add_torus_ring(m, [0.0, yr, 0.0], 0.0458, 0.0022, 0.0026, uv_gilt, axis='y', n_seg=28, n_sides=6)
    # Conical lotus roof & eight-order finial spire up to +0.230 m
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (0.178, 0.042, 1.0), (0.188, 0.030, 0.8), (0.198, 0.014, 0.2),
        (0.208, 0.017, 0.0), (0.218, 0.009, 0.0), (0.230, 0.002, 0.0),
    ], uv_copper, n_sides=20, cap1=True, flute_amp=0.05, flute_freq=8)
    add_sphere(m, [0.0, 0.208, 0.0], 0.0095, uv_turq, n_lat=8, n_lon=12)
    # Chain lug at [0.046, 0.118, 0.0]
    add_torus_ring(m, [0.047, 0.118, 0.0], 0.0048, 0.0016, 0.0016, uv_gilt, axis='z', n_seg=12, n_sides=6)

    # Dynamic 3-node Tassel_0 -> Tassel_0_tip along +Z (l1 = 0.048, l2 = 0.044)
    l1, l2 = 0.048, 0.044
    m_t1 = SculptMesh()
    for ci, zc in enumerate(np.linspace(0.004, l1 - 0.004, 6)):
        ax = 'x' if ci % 2 == 0 else 'y'
        add_torus_ring(m_t1, [0.0, 0.0, zc], 0.0042, 0.0013, 0.0015, uv_gilt, axis=ax, n_seg=10, n_sides=5)
    m_t2 = SculptMesh()
    sweep_curve(m_t2, [[0.0, 0.0, 0.0], [0.0, 0.0, 0.014]], 0.0022, 0.0022, uv_gilt, n_sides=8)
    add_lathe(m_t2, [0.0, 0.0, 0.0], 'z', [
        (0.012, 0.003), (0.018, 0.011, 1.0), (0.027, 0.0145, 1.0), (0.036, 0.011, 1.0), (0.044, 0.0025),
    ], uv_gilt, n_sides=12, cap0=True, cap1=True, flute_amp=0.08, flute_freq=8)
    add_torus_ring(m_t2, [0.0, 0.0, 0.027], 0.0148, 0.0018, 0.0020, uv_turq, axis='z', n_seg=14, n_sides=6)

    scene = {
        'root_name': 'ManiWheel',
        'root_mesh': m.finalize(),
        'children': [make_tassel_subtree([0.048, 0.118, 0.0], l1, l2, m_t1, m_t2)],
    }
    entry = {
        'id': 'xan_hand_mani_wheel',
        'label': 'Qiblai Copper-Gilt Sound-Grid Hand Mani Wheel',
        'hand': 'R',
        'kind': 'tool',
        'glb': 'pieces/props/xan_hand_mani_wheel.glb',
        'grip': 'fist',
        'upright': [0, 1, 0],
        'people': 'xanadu',
        'culture_label': 'Xanadu',
        'subset': 'Xanadu & Prismarchy Ritual Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return scene, atlas.encode_blobs(), entry


def build_glazier_opal_click_wheel():
    """#2 glazier_opal_click_wheel (R, fist, upright:[0,1,0]): 0.32 m H Lāitwāl Mara Glazier click-wheel
       with milky/fire-opal inlay & dynamic Tassel_0 -> Tassel_0_tip potch-opal & silica spicule chimes."""
    atlas = PbrAtlas1024()
    atlas.set_hero_base('xanadu/moonglass-opal', tint=(1.05, 1.08, 1.12), contrast=1.22, metallic=0.12,
                        rough_bias=-0.42, rough_scale=0.45, repeat_y=1.5, repeat_x=2.0, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    im_m = Image.new('L', (512, 512), 40)
    im_r = Image.new('L', (512, 512), 38)
    d = ImageDraw.Draw(im)
    bronze = (196, 148, 76, 240)
    fire_r = (255, 96, 52, 220)
    fire_g = (72, 242, 188, 220)
    potch = (232, 242, 252, 225)
    d.rectangle([0, 0, 512, 48], fill=bronze)
    d.rectangle([0, 464, 512, 512], fill=bronze)
    ImageDraw.Draw(im_m).rectangle([0, 0, 512, 48], fill=225)
    ImageDraw.Draw(im_m).rectangle([0, 464, 512, 512], fill=225)
    for k, xp in enumerate(range(32, 512, 64)):
        d.polygon([(xp, 84), (xp + 24, 256), (xp, 428), (xp - 24, 256)],
                  fill=fire_r if k % 2 == 0 else fire_g, outline=bronze, width=4)
        d.ellipse([xp - 10, 246, xp + 10, 266], fill=potch, outline=bronze, width=2)
    atlas.overlay_hero_art(im, bump_strength=3.0, met_pil=im_m, rough_pil=im_r, half='top')

    uv_timber = atlas.set_slot(0, 'wood.totem.adzed', tint=(0.62, 0.48, 0.38), contrast=1.18, rough_bias=-0.05)
    uv_bronze = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.08, 0.86, 0.50), metallic=0.90, rough_bias=-0.26)
    uv_fire_opal = atlas.set_slot(2, 'stone.ammolite.opalshell', tint=(1.15, 1.05, 1.05), metallic=0.18, rough_bias=-0.45)
    uv_silica = atlas.set_slot(3, 'glass.moonglass.leaded', tint=(0.94, 1.04, 1.12), metallic=0.15, rough_bias=-0.52)

    # 0.32 m H: y = -0.100 .. +0.220
    m = SculptMesh()
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.100, 0.006), (-0.093, 0.015), (-0.078, 0.0125), (-0.040, 0.0155, 1.0),
        (0.000, 0.0160, 1.0), (0.042, 0.0135), (0.068, 0.0110),
    ], uv_timber, n_sides=14, cap0=True, cap1=True, flute_amp=0.04, flute_freq=8)
    #Exposed Mara bronze ratchet click-gear & spring pawl!
    add_torus_ring(m, [0.0, 0.062, 0.0], 0.026, 0.0055, 0.0045, uv_bronze, axis='y',
                   n_seg=24, n_sides=6, tooth_amp=0.14, tooth_freq=12)
    sweep_curve(m, [[0.012, 0.036, 0.014], [0.018, 0.052, 0.024], [0.014, 0.063, 0.027]],
                0.0028, 0.0018, uv_bronze, n_sides=6)
    # Octagonal opal-inlaid click-drum y = 0.072 .. 0.176
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (0.072, 0.038), (0.078, 0.044), (0.124, 0.046), (0.170, 0.044), (0.176, 0.038),
    ], PbrAtlas1024.UV_HERO_TOP, n_sides=16, cap0=True, cap1=True, flute_amp=0.05, flute_freq=8)
    # Faceted potch-opal spire finial up to +0.220 m
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (0.176, 0.024), (0.184, 0.015), (0.198, 0.018), (0.220, 0.002),
    ], uv_fire_opal, n_sides=8, cap1=True)

    # Dynamic 3-node Tassel_0 -> Tassel_0_tip: potch-opal chip & 3 frost-willow silica spicule chimes!
    l1, l2 = 0.055, 0.072
    m_t1 = SculptMesh()
    sweep_curve(m_t1, [[0.0, 0.0, 0.0], [0.0, 0.0, l1]], 0.0020, 0.0020, uv_bronze, n_sides=6)
    add_oriented_box(m_t1, [0.0, 0.0, 0.030], [0.014, 0.005, 0.020], uv_fire_opal, R=rot_z(22))
    add_torus_ring(m_t1, [0.0, 0.0, l1], 0.012, 0.0018, 0.0018, uv_bronze, axis='z', n_seg=12, n_sides=5)

    m_t2 = SculptMesh()
    for k in range(3):
        ang = 2.0 * math.pi * k / 3.0
        ox, oy = 0.010 * math.cos(ang), 0.010 * math.sin(ang)
        z_end = l2 - 0.008 * (k % 2)
        sweep_curve(m_t2, [[ox * 0.7, oy * 0.7, 0.0], [ox, oy, 0.018], [ox * 1.15, oy * 1.15, z_end]],
                    [0.0016, 0.0042, 0.0012], [0.0016, 0.0032, 0.0010], uv_silica, n_sides=6)

    scene = {
        'root_name': 'ClickWheel',
        'root_mesh': m.finalize(),
        'children': [make_tassel_subtree([0.044, 0.124, 0.0], l1, l2, m_t1, m_t2)],
    }
    entry = {
        'id': 'glazier_opal_click_wheel',
        'label': 'Laitwal Mara Opal-Inlaid Ratchet Click-Wheel & Silica Chimes',
        'hand': 'R',
        'kind': 'tool',
        'glb': 'pieces/props/glazier_opal_click_wheel.glb',
        'grip': 'fist',
        'upright': [0, 1, 0],
        'people': 'glaziers',
        'culture_label': 'Laitwal Glaziers',
        'subset': 'Mara Glassguild & Ritual Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return scene, atlas.encode_blobs(), entry


def build_azure_hooded_keeper_lamp():
    """#3 azure_hooded_keeper_lamp (R, fist, upright:[0,1,0]): 0.28 m H downward-shaded pierced brass
       & glowing cobalt blue-moonglass vigil lantern (Hall of Dreaming night-watch)."""
    atlas = PbrAtlas1024()
    # Top Hero: Deep pierced brass bell hood with zero-upward-glare crescent & star louver slits
    atlas.set_hero_base('armor.lamellar.bronze', tint=(1.18, 0.96, 0.50), contrast=1.14, metallic=0.93,
                        rough_bias=-0.30, rough_scale=0.65, repeat_y=1.5, repeat_x=2.0, half='top')
    hood_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hood_im)
    cobalt_glow = (36, 134, 255, 240)
    patina = (42, 32, 20, 215)
    hd.rectangle([0, 440, 512, 512], fill=(242, 202, 98, 240))
    for xp in range(32, 512, 64):
        hd.arc([xp - 22, 290, xp + 22, 360], 180, 360, fill=patina, width=4)
        hd.ellipse([xp - 8, 330, xp + 8, 346], fill=cobalt_glow, outline=patina, width=2)
        hd.polygon([(xp, 180), (xp + 12, 224), (xp, 244), (xp - 12, 224)], outline=patina, fill=(68, 52, 28, 190))
    atlas.overlay_hero_art(hood_im, met_val=0.88, rough_val=0.28, bump_strength=3.4, half='top')

    # Bottom Hero: Glowing cobalt-azure moonglass globe!
    atlas.set_hero_base('glass.moonglass.leaded', tint=(0.18, 0.58, 1.35), contrast=1.25, metallic=0.10,
                        rough_bias=-0.55, rough_scale=0.35, repeat_y=1.0, repeat_x=1.5, half='bot')
    gl_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    gd = ImageDraw.Draw(gl_im)
    for r_c, col in ((220, (14, 48, 148, 220)), (160, (28, 108, 238, 220)), (96, (96, 192, 255, 235)), (44, (210, 244, 255, 245))):
        gd.ellipse([256 - r_c, 256 - r_c, 256 + r_c, 256 + r_c], fill=col)
    atlas.overlay_hero_art(gl_im, met_val=0.12, rough_val=0.08, bump_strength=1.4, half='bot')

    emissive = np.zeros((1024, 1024, 3), dtype=np.float32)
    emissive[512:1024, :512] = atlas.alb[512:1024, :512] * np.array([0.35, 0.72, 1.15], dtype=np.float32)

    uv_brass = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.22, 1.00, 0.54), metallic=0.94, rough_bias=-0.34)
    uv_walnut = atlas.set_slot(1, 'wood.kundal.abysslac', tint=(0.68, 0.42, 0.28), contrast=1.15, rough_bias=-0.12)
    uv_dark_b = atlas.set_slot(2, 'metal.steel.hammered', tint=(0.24, 0.22, 0.26), metallic=0.82, rough_bias=0.05)

    # Vertical turned grip post at [0, -0.055..+0.055, 0] + curved swan-neck arm holding 0.26 m hooded lantern at z = +0.095!
    # Total height y = -0.195 .. +0.085 (0.280 m H), zero hand/knuckle collision!
    m = SculptMesh()
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.056, 0.008), (-0.050, 0.015), (-0.036, 0.0135), (0.000, 0.0155),
        (0.036, 0.0135), (0.050, 0.0155), (0.056, 0.011),
    ], uv_walnut, n_sides=16, cap0=True, cap1=True)
    for yh in (-0.048, 0.048):
        add_torus_ring(m, [0.0, yh, 0.0], 0.0152, 0.0022, 0.0026, uv_brass, axis='y', n_seg=16, n_sides=6)

    # Curved brass gooseneck bracket from top/bottom of grip to hooded lantern axis (x=0, z=0.098)
    lz = 0.098
    sweep_curve(m, [[0.0, 0.052, 0.0], [0.0, 0.082, 0.028], [0.0, 0.085, 0.068], [0.0, 0.066, lz]],
                [0.0065, 0.0060, 0.0058, 0.0070], 0.0050, uv_brass, n_sides=10)
    sweep_curve(m, [[0.0, -0.046, 0.0], [0.0, -0.062, 0.042], [0.0, -0.062, lz - 0.042]],
                0.0045, 0.0038, uv_brass, n_sides=8)

    # Smoke cap & opaque downward-reflecting bell cowl (zero upward light!) y = -0.072 .. +0.072 at z = lz
    add_lathe(m, [0.0, 0.0, lz], 'y', [
        (0.074, 0.004), (0.066, 0.018), (0.056, 0.013), (0.048, 0.030),
        (0.032, 0.038), (-0.005, 0.052, 1.0), (-0.056, 0.076, 1.0), (-0.064, 0.078, 1.0), (-0.064, 0.071, 0.5),
    ], PbrAtlas1024.UV_HERO_TOP, n_sides=24, cap0=True, flute_amp=0.025, flute_freq=8)
    # Recessed glowing cobalt moonglass lens globe y = -0.148 .. -0.045
    add_lathe(m, [0.0, 0.0, lz], 'y', [
        (-0.045, 0.046), (-0.078, 0.052, 1.0), (-0.118, 0.048, 1.0), (-0.148, 0.036),
    ], PbrAtlas1024.UV_HERO_BOT, n_sides=24, flute_amp=0.03, flute_freq=12)
    # Four protective brass cage struts & weighted oil-font base down to y = -0.195
    for k in range(4):
        a = (k + 0.5) * math.pi / 2.0
        sx, sz = math.cos(a), math.sin(a)
        sweep_curve(m, [
            [0.064 * sx, -0.060, lz + 0.064 * sz],
            [0.058 * sx, -0.110, lz + 0.058 * sz],
            [0.044 * sx, -0.154, lz + 0.044 * sz],
        ], 0.0026, 0.0026, uv_brass, n_sides=6)
    add_lathe(m, [0.0, 0.0, lz], 'y', [
        (-0.146, 0.038), (-0.156, 0.046), (-0.182, 0.050), (-0.192, 0.044), (-0.195, 0.036),
    ], uv_dark_b, n_sides=24, cap1=True)
    add_torus_ring(m, [0.0, -0.156, lz], 0.0465, 0.0022, 0.0025, uv_brass, axis='y', n_seg=24, n_sides=6)

    entry = {
        'id': 'azure_hooded_keeper_lamp',
        'label': 'Order of Azure Dream Downward-Shaded Blue-Moonglass Vigil Lamp',
        'hand': 'R',
        'kind': 'tool',
        'glb': 'pieces/props/azure_hooded_keeper_lamp.glb',
        'grip': 'fist',
        'upright': [0, 1, 0],
        'people': 'xanadu',
        'culture_label': 'Xanadu',
        'subset': 'Xanadu & Prismarchy Ritual Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return single_node_scene('azure_hooded_keeper_lamp', m), atlas.encode_blobs(emissive_arr=emissive), entry


def build_azure_wax_tablet_diptych():
    """#4 azure_wax_tablet_diptych (L, flat, upright:[1,0,0]): 0.22 x 0.14 m hinged walnut diptych
       filled with deep-blue beeswax inscribed with Tocharian sound-grid rows."""
    atlas = PbrAtlas1024()
    # Top Hero: Deep ultramarine/cobalt beeswax bed scored with crisp golden-ivory Tocharian sound-grid rows!
    atlas.set_hero_base('cloth.velvet', tint=(0.16, 0.34, 0.78), contrast=0.85, metallic=0.02,
                        rough_bias=-0.28, rough_scale=0.55, repeat_y=1.5, repeat_x=1.5, half='top')
    wx_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    wd = ImageDraw.Draw(wx_im)
    rule_c = (78, 136, 224, 185)
    incise_c = (188, 222, 255, 235)
    wd.rectangle([14, 14, 498, 498], outline=(16, 36, 92, 240), width=10)
    for xc in (136, 256, 376):
        wd.line([(xc, 20), (xc, 492)], fill=rule_c, width=2)
    draw_soundgrid_rows(wd, 24, 34, 488, 478, ink_col=incise_c, rule_col=rule_c, n_rows=8, seed=1404)
    atlas.overlay_hero_art(wx_im, met_val=0.02, rough_val=0.34, bump_strength=3.8, half='top')

    uv_walnut = atlas.set_slot(0, 'wood.kundal.abysslac', tint=(0.78, 0.50, 0.32), contrast=1.18, rough_bias=-0.14)
    uv_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.24, 1.02, 0.54), metallic=0.94, rough_bias=-0.34)
    uv_cord = atlas.set_slot(2, 'xanadu/prismarchy-eight-spoke', tint=(0.55, 0.85, 1.25), rough_bias=0.05)

    # Open diptych resting on LeftHand open palm (+X up, spine along Z = 0.22 m, each leaf 0.115 m wide -> opened span ~0.22 x 0.21 m, single leaf 0.22 x 0.14 m; let's make each leaf 0.22 m along Z x 0.105 m wide at 14 deg dihedral so total span is 0.22 x 0.20 m!)
    m = SculptMesh()
    dih = 14.0
    leaf_w = 0.102
    leaf_h = 0.220
    frame_t = 0.012
    rim_w = 0.012

    # Central brass hinge barrel & leather spine along Z
    for zh in (-0.076, 0.0, 0.076):
        add_lathe(m, [0.008, 0.0, zh], 'z', [(-0.014, 0.0058), (0.014, 0.0058)], uv_brass, n_sides=12, cap0=True, cap1=True)

    for sgn in (-1.0, 1.0):
        R_lf = rot_z(-sgn * dih)
        def lpt(lx, ly, lz):
            return np.array([0.005, 0.0, 0.0]) + R_lf @ np.array([lx, ly, lz])

        cy = sgn * 0.5 * leaf_w
        # Back walnut board + recessed cobalt beeswax tablet face on +X
        add_oriented_box(m, lpt(0.0035, cy, 0.0), [0.006, leaf_w, leaf_h], uv_walnut, R=R_lf, subdiv=2)
        add_oriented_box(m, lpt(0.0075, cy, 0.0), [0.004, leaf_w - 1.6 * rim_w, leaf_h - 1.6 * rim_w],
                         {'default': uv_walnut, '+x': PbrAtlas1024.UV_HERO_TOP}, R=R_lf, subdiv=3)
        # Raised walnut mitered frame rails around the wax recess
        add_oriented_box(m, lpt(0.008, cy,  0.5 * (leaf_h - rim_w)), [frame_t, leaf_w, rim_w], uv_walnut, R=R_lf)
        add_oriented_box(m, lpt(0.008, cy, -0.5 * (leaf_h - rim_w)), [frame_t, leaf_w, rim_w], uv_walnut, R=R_lf)
        add_oriented_box(m, lpt(0.008, sgn * 0.5 * rim_w, 0.0), [frame_t, rim_w, leaf_h], uv_walnut, R=R_lf)
        add_oriented_box(m, lpt(0.008, sgn * (leaf_w - 0.5 * rim_w), 0.0), [frame_t, rim_w, leaf_h], uv_walnut, R=R_lf)
        # Brass corner mounts & clasp eye
        for sz in (-1.0, 1.0):
            add_oriented_box(m, lpt(0.0085, sgn * (leaf_w - 0.010), sz * (0.5 * leaf_h - 0.010)),
                             [frame_t + 0.0015, 0.020, 0.020], uv_brass, R=R_lf)
        add_torus_ring(m, lpt(0.0085, sgn * (leaf_w + 0.003), 0.0), 0.0055, 0.0016, 0.0016, uv_brass, axis='x', n_seg=10, n_sides=5)

    # Silk tie-cord hanging slightly off outer right clasp
    sweep_curve(m, [[0.032, 0.104, 0.0], [0.028, 0.116, -0.018], [0.018, 0.122, -0.048]], 0.0024, 0.0024, uv_cord, n_sides=6)

    entry = {
        'id': 'azure_wax_tablet_diptych',
        'label': 'Azure Dream Hinged Walnut & Blue-Beeswax Sound-Grid Diptych',
        'hand': 'L',
        'kind': 'tool',
        'glb': 'pieces/props/azure_wax_tablet_diptych.glb',
        'grip': 'flat',
        'upright': [1, 0, 0],
        'people': 'xanadu',
        'culture_label': 'Xanadu',
        'subset': 'Xanadu & Prismarchy Ritual Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return single_node_scene('azure_wax_tablet_diptych', m), atlas.encode_blobs(), entry


def build_soundgrid_stylus():
    """#5 soundgrid_stylus (R, pinch): 0.17 m turned bone-and-gilt-brass stylus with flat wax-eraser spatula end."""
    atlas = PbrAtlas1024()
    atlas.set_hero_base('historians/bone-apron-cham', tint=(1.08, 1.04, 0.94), contrast=1.10, metallic=0.0,
                        rough_bias=-0.22, rough_scale=0.68, repeat_y=2.0, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    gilt = (242, 198, 92, 240)
    niello = (36, 30, 26, 220)
    for yb in (96, 118, 392, 414):
        d.rectangle([0, yb, 512, yb + 12], fill=gilt)
        d.line([(0, yb), (512, yb)], fill=niello, width=3)
    draw_soundgrid_rows(d, 16, 160, 496, 350, ink_col=niello, n_rows=2, seed=1505)
    atlas.overlay_hero_art(im, met_val=0.65, rough_val=0.30, bump_strength=2.6, half='top')

    uv_brass = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.26, 1.04, 0.54), metallic=0.95, rough_bias=-0.38)
    uv_lapis = atlas.set_slot(1, 'tile.kashi.teal_relief', tint=(0.35, 0.62, 1.28), metallic=0.10, rough_bias=-0.35)

    # Oriented like quill: nib forward along +Y (+0.082 m), turned bone shaft & flared wax-smoothing spatula rearward (-0.090 m) -> 0.172 m!
    m = SculptMesh()
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.056, 0.0046), (-0.048, 0.0068, 1.0), (-0.036, 0.0052), (0.000, 0.0064, 1.0),
        (0.032, 0.0056), (0.044, 0.0068, 1.0), (0.050, 0.0048),
    ], PbrAtlas1024.UV_HERO_TOP, n_sides=18, flute_amp=0.04, flute_freq=8)
    # Hardened gilt-brass writing point (+0.050 .. +0.082)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (0.050, 0.0052), (0.058, 0.0062), (0.064, 0.0040), (0.078, 0.0014), (0.082, 0.0005),
    ], uv_brass, n_sides=16, cap1=True)
    add_torus_ring(m, [0.0, 0.052, 0.0], 0.0058, 0.0014, 0.0016, uv_lapis, axis='y', n_seg=16, n_sides=6)
    # Flared flat fishtail wax-eraser spatula at rear (-0.056 .. -0.090)
    spat_stations = [
        (-0.054, 0.0045, 0.0045),
        (-0.064, 0.0062, 0.0032),
        (-0.078, 0.0115, 0.0020),
        (-0.088, 0.0135, 0.0014),
        (-0.090, 0.0125, 0.0009),
    ]
    angs = np.linspace(0.0, 2.0 * math.pi, 16, endpoint=False)
    s_rings = np.zeros((len(spat_stations), 16, 3), dtype=float)
    for i, (yy, wz, tx) in enumerate(spat_stations):
        for k, a in enumerate(angs):
            s_rings[i, k] = [tx * math.sin(a), yy, wz * math.cos(a)]
    add_loft(m, s_rings, uv_brass, cap0=True, cap1=True)

    entry = {
        'id': 'soundgrid_stylus',
        'label': 'Turned Bone & Gilt-Brass Sound-Grid Wax Stylus',
        'hand': 'R',
        'kind': 'tool',
        'glb': 'pieces/props/soundgrid_stylus.glb',
        'grip': 'pinch',
        'people': 'xanadu',
        'culture_label': 'Xanadu',
        'subset': 'Xanadu & Prismarchy Ritual Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return single_node_scene('soundgrid_stylus', m), atlas.encode_blobs(), entry


def build_iridescent_opal_prism():
    """#6 iridescent_opal_prism (R, flat, upright:[0,1,0]): 0.19 m H gilt-brass fork stand holding an
       optical 0.11 m crystal-opal triangular prism refracting 8-spoke rainbow facets."""
    atlas = PbrAtlas1024()
    # Top Hero: Optical crystal-opal prism dispersing crisp 8-order spectral rainbow bands!
    atlas.set_hero_base('xanadu/moonglass-opal', tint=(1.08, 1.10, 1.15), contrast=1.20, metallic=0.14,
                        rough_bias=-0.54, rough_scale=0.32, repeat_y=1.0, repeat_x=1.0, half='top')
    pr_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    pd = ImageDraw.Draw(pr_im)
    spectrum = [
        (238, 48, 56, 175),   # Crimson
        (255, 162, 36, 175),  # Saffron / Beacon
        (252, 236, 98, 175),  # Iridescent gold
        (56, 214, 126, 175),  # Viridian
        (44, 152, 255, 185),  # Azure
        (146, 72, 242, 175),  # Violet Storm
        (244, 248, 255, 195), # White Lily
        (255, 118, 184, 165), # Opal fire
    ]
    bh = 512 // len(spectrum)
    for idx, col in enumerate(spectrum):
        pd.polygon([(0, idx * bh), (512, max(0, idx * bh - 34)),
                    (512, min(512, (idx + 1) * bh - 18)), (0, (idx + 1) * bh)], fill=col)
    pd.line([(48, 0), (112, 512)], fill=(255, 255, 255, 210), width=8)
    atlas.overlay_hero_art(pr_im, met_val=0.18, rough_val=0.06, bump_strength=1.2, half='top')

    emissive = np.zeros((1024, 1024, 3), dtype=np.float32)
    emissive[0:512, :512] = atlas.alb[0:512, :512] * 0.28

    uv_gilt = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.26, 1.04, 0.54), metallic=0.95, rough_bias=-0.38)
    uv_enamel = atlas.set_slot(1, 'xanadu/prismarchy-eight-spoke', tint=(1.05, 1.05, 1.10), metallic=0.35, rough_bias=-0.20)

    # Centered in front of RightHand palm at cx = +0.044, y = -0.062 .. +0.128 (0.190 m H!)
    cx = 0.044
    m = SculptMesh()
    # Stepped 8-lobed gilt-brass pedestal base & knurled stem
    add_lathe(m, [cx, 0.0, 0.0], 'y', [
        (-0.062, 0.036, 1.0), (-0.056, 0.038, 1.0), (-0.048, 0.026, 0.4),
        (-0.038, 0.012, 0.0), (-0.012, 0.0095, 0.0), (0.002, 0.014, 0.5), (0.008, 0.009, 0.0),
    ], uv_gilt, n_sides=24, cap0=True, cap1=True, flute_amp=0.05, flute_freq=8)
    add_polar_disc(m, [cx, -0.055, 0.0], 'y', 0.034, uv_enamel, n_seg=24, n_rad=2, camber=0.002)

    # U-shaped Vernier trunnion fork cradle spanning z = -0.064 .. +0.064 up to y = +0.068
    for sgn in (-1.0, 1.0):
        arm = [
            [cx, 0.006, 0.0],
            [cx, 0.014, sgn * 0.038],
            [cx, 0.036, sgn * 0.062],
            [cx, 0.068, sgn * 0.064],
        ]
        sweep_curve(m, arm, [0.0055, 0.0050, 0.0046, 0.0058], 0.0042, uv_gilt, n_sides=10)
        # Knurled brass trunnion thumbscrews at y = +0.068
        add_lathe(m, [cx, 0.068, 0.0], 'z', [
            (sgn * 0.055, 0.008), (sgn * 0.074, 0.008), (sgn * 0.078, 0.011), (sgn * 0.082, 0.004),
        ], uv_gilt, n_sides=14, cap0=True, cap1=True)

    # 0.110 m Equilateral Optical Crystal-Opal Triangular Prism (z = -0.055 .. +0.055, centered at y = +0.072, apex up to +0.118)
    r_prism = 0.036
    p_angs = [math.pi / 2.0, math.pi / 2.0 + 2.0 * math.pi / 3.0, math.pi / 2.0 + 4.0 * math.pi / 3.0]
    # Subdivide prism into 6 chamfered vertices (bevelled optical edges!) for dazzling specular dispersion
    bev_pts = []
    for k in range(3):
        a0 = p_angs[k]
        a1 = p_angs[(k + 1) % 3]
        v0 = np.array([r_prism * math.cos(a0), r_prism * math.sin(a0)])
        v1 = np.array([r_prism * math.cos(a1), r_prism * math.sin(a1)])
        bev_pts.append(0.92 * v0 + 0.08 * v1)
        bev_pts.append(0.08 * v0 + 0.92 * v1)
    zs = np.linspace(-0.055, 0.055, 5)
    rings_pr = np.zeros((len(zs), 6, 3), dtype=float)
    for i, zv in enumerate(zs):
        sc = 0.96 if i in (0, len(zs) - 1) else 1.0
        for k, (vx, vy) in enumerate(bev_pts):
            rings_pr[i, k] = [cx + vx * sc, 0.072 + vy * sc, zv]
    add_loft(m, rings_pr, PbrAtlas1024.UV_HERO_TOP, cap0=True, cap1=True)
    # Gilt end-caps holding the prism ends
    for sgn in (-1.0, 1.0):
        add_torus_ring(m, [cx, 0.072, sgn * 0.053], 0.024, 0.0030, 0.0035, uv_gilt, axis='z', n_seg=12, n_sides=6)

    entry = {
        'id': 'iridescent_opal_prism',
        'label': 'Iridescent Order Gilt-Fork Crystal-Opal Dispersion Prism',
        'hand': 'R',
        'kind': 'tool',
        'glb': 'pieces/props/iridescent_opal_prism.glb',
        'grip': 'flat',
        'upright': [0, 1, 0],
        'people': 'xanadu',
        'culture_label': 'Xanadu',
        'subset': 'Xanadu & Prismarchy Ritual Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return single_node_scene('iridescent_opal_prism', m), atlas.encode_blobs(emissive_arr=emissive), entry


def build_crimson_speculum_spyglass():
    """#7 crimson_speculum_spyglass (R, fist): 0.42 m crimson-lacquered 3-draw brass Rift cliff-watch
       telescope with hinged sun-flash speculum sighting mirror."""
    atlas = PbrAtlas1024()
    # Top Hero: Glossy crimson urushi lacquer barrel with gold-inlaid Flashing Eye sun-ray & azimuth scale
    atlas.set_hero_base('shumari/urushi-crimson-lamellar', tint=(1.15, 0.24, 0.22), contrast=1.18, metallic=0.08,
                        rough_bias=-0.42, rough_scale=0.45, repeat_y=1.5, repeat_x=1.5, half='top')
    ur_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    ud = ImageDraw.Draw(ur_im)
    gold = (248, 210, 102, 240)
    ud.rectangle([0, 0, 512, 36], fill=gold)
    ud.rectangle([0, 476, 512, 512], fill=gold)
    draw_eight_spoke_wheel(ud, 256, 256, 78, 22, gold_col=gold, accent_col=(214, 38, 38, 240))
    for xt in range(16, 512, 24):
        ud.line([(xt, 36), (xt, 54 if xt % 48 == 16 else 46)], fill=gold, width=2)
    atlas.overlay_hero_art(ur_im, met_val=0.82, rough_val=0.20, bump_strength=2.4, half='top')

    # Bottom Hero: Gleaming ruby-coated objective lens & mirror-polished speculum disc!
    atlas.set_hero_base('glass.moonglass.leaded', tint=(1.15, 0.45, 0.65), contrast=1.25, metallic=0.55,
                        rough_bias=-0.58, rough_scale=0.25, repeat_y=1.0, repeat_x=1.0, half='bot')
    ln_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    ld = ImageDraw.Draw(ln_im)
    for rc, col in ((220, (68, 16, 36, 225)), (160, (164, 38, 62, 215)), (96, (255, 164, 118, 210))):
        ld.ellipse([256 - rc, 256 - rc, 256 + rc, 256 + rc], fill=col)
    ld.ellipse([120, 96, 248, 188], fill=(255, 246, 232, 235))
    atlas.overlay_hero_art(ln_im, met_val=0.75, rough_val=0.05, bump_strength=1.0, half='bot')

    uv_brass = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.25, 1.02, 0.54), metallic=0.95, rough_bias=-0.38)
    uv_speculum = atlas.set_slot(1, 'metal.paktong.brushed', tint=(1.22, 1.24, 1.28), metallic=0.98, rough_bias=-0.52)

    # 0.42 m total length along +Y (matching brass_spyglass): y = -0.110 .. +0.310!
    m = SculptMesh()
    # Main crimson-lacquered barrel around grip (-0.045 .. +0.105)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.045, 0.0235), (-0.040, 0.0245), (0.100, 0.0245), (0.105, 0.0235),
    ], PbrAtlas1024.UV_HERO_TOP, n_sides=28)
    # Eyepiece draw (-0.110 .. -0.045)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.110, 0.011), (-0.108, 0.020), (-0.100, 0.021), (-0.090, 0.0155),
        (-0.052, 0.0175), (-0.044, 0.0255, 1.0),
    ], uv_brass, n_sides=24, flute_amp=0.02, flute_freq=20)
    add_polar_disc(m, [0.0, -0.109, 0.0], 'y', 0.011, PbrAtlas1024.UV_HERO_BOT, n_seg=18, n_rad=2, flip_normal=True)

    # Three stepped brass draw-tubes + flared sun-hood up to +0.310 m
    for ya, yb, rt, rc in ((0.104, 0.168, 0.0215, 0.0235),
                           (0.166, 0.230, 0.0190, 0.0210),
                           (0.228, 0.282, 0.0172, 0.0270)):
        add_lathe(m, [0.0, 0.0, 0.0], 'y', [
            (ya, rt), (yb - 0.012, rt), (yb - 0.010, rc, 1.0), (yb, rc)
        ], uv_brass, n_sides=26, flute_amp=0.018, flute_freq=22)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (0.280, 0.0270), (0.308, 0.0305), (0.310, 0.0295), (0.308, 0.0265), (0.286, 0.0258),
    ], PbrAtlas1024.UV_HERO_TOP, n_sides=28)
    add_polar_disc(m, [0.0, 0.287, 0.0], 'y', 0.0258, PbrAtlas1024.UV_HERO_BOT, n_seg=28, n_rad=3, camber=0.004)

    # Hinged sun-flash speculum heliograph sighting mirror mounted on side collar at y = +0.102!
    add_torus_ring(m, [0.0, 0.102, 0.0], 0.0255, 0.0028, 0.0040, uv_brass, axis='y', n_seg=24, n_sides=6)
    sweep_curve(m, [[0.024, 0.102, 0.0], [0.044, 0.114, 0.010], [0.056, 0.128, 0.018]], 0.0032, 0.0026, uv_brass, n_sides=8)
    R_mir = rot_y(-28) @ rot_x(35)
    m_mir = SculptMesh()
    add_lathe(m_mir, [0.0, 0.0, 0.0], 'z', [
        (-0.003, 0.022), (0.000, 0.024), (0.003, 0.023),
    ], uv_brass, n_sides=22, cap0=True)
    add_polar_disc(m_mir, [0.0, 0.0, 0.0032], 'z', 0.021, uv_speculum, n_seg=22, n_rad=2, camber=0.001)
    m_mir.transform(R_mir, [0.058, 0.132, 0.020])
    Pm, Nm, UVm, Tm = m_mir.finalize()
    m.add_raw(Pm, Nm, UVm, Tm)

    entry = {
        'id': 'crimson_speculum_spyglass',
        'label': 'Crimson Order 3-Draw Brass Spyglass & Sun-Flash Speculum Mirror',
        'hand': 'R',
        'kind': 'tool',
        'glb': 'pieces/props/crimson_speculum_spyglass.glb',
        'grip': 'fist',
        'people': 'xanadu',
        'culture_label': 'Xanadu',
        'subset': 'Xanadu & Prismarchy Ritual Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return single_node_scene('crimson_speculum_spyglass', m), atlas.encode_blobs(), entry


def build_white_lily_nushtar_lancet():
    """#8 white_lily_nushtar_lancet (R, pinch): 0.16 m 4-bladed brass sky-poppy pod-scoring lancet (nushtar)."""
    atlas = PbrAtlas1024()
    atlas.set_hero_base('wood.kundal.abysslac', tint=(0.95, 0.88, 0.80), contrast=1.12, metallic=0.04,
                        rough_bias=-0.28, rough_scale=0.60, repeat_y=2.0, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    lily_w = (248, 248, 252, 235)
    gilt = (238, 198, 96, 240)
    d.rectangle([0, 60, 512, 92], fill=gilt)
    d.rectangle([0, 420, 512, 452], fill=gilt)
    for xp in range(42, 512, 84):
        # Stylized White Lily petal inlay along handle
        d.polygon([(xp, 150), (xp + 22, 256), (xp, 362), (xp - 22, 256)], fill=lily_w, outline=gilt, width=3)
    atlas.overlay_hero_art(im, met_val=0.35, rough_val=0.26, bump_strength=2.8, half='top')

    uv_brass = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.26, 1.04, 0.56), metallic=0.95, rough_bias=-0.38)
    uv_steel = atlas.set_slot(1, 'shumari/shamshir-watered-steel', tint=(1.15, 1.18, 1.22), metallic=0.96, rough_bias=-0.42)
    uv_cord = atlas.set_slot(2, 'cloth.silk', tint=(0.96, 0.96, 0.98), rough_bias=-0.10)

    # 0.16 m total length: y = -0.082 .. +0.078!
    m = SculptMesh()
    # Waisted surgical hardwood/ivory handle with white-lily inlay (-0.082 .. +0.036)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.082, 0.004), (-0.076, 0.0115), (-0.064, 0.0085), (-0.032, 0.0110, 1.0),
        (0.000, 0.0095, 1.0), (0.024, 0.0115, 1.0), (0.036, 0.0135),
    ], PbrAtlas1024.UV_HERO_TOP, n_sides=16, cap0=True, cap1=True, flute_amp=0.05, flute_freq=6)
    # Flared rectangular brass blade-clamp block (+0.036 .. +0.054) wrapped with fine white silk lashing
    add_oriented_box(m, [0.0, 0.045, 0.0], [0.012, 0.018, 0.024], uv_brass, subdiv=2)
    for yl in (0.040, 0.045, 0.050):
        add_torus_ring(m, [0.0, yl, 0.0], 0.0135, 0.0014, 0.0016, uv_cord, axis='y', n_seg=16, n_sides=5)
    # 4 parallel micro-calibrated surgical scoring lancet claws (+0.052 .. +0.078, curving slightly toward +Z)
    for z_off in (-0.0075, -0.0025, 0.0025, 0.0075):
        claw_pts = [
            [0.0, 0.052, z_off],
            [0.0, 0.064, z_off + 0.0015],
            [0.0, 0.073, z_off + 0.0042],
            [0.0, 0.078, z_off + 0.0068],
        ]
        sweep_curve(m, claw_pts, [0.0022, 0.0020, 0.0014, 0.0004], [0.0009, 0.0008, 0.0006, 0.0002], uv_steel, n_sides=8)

    entry = {
        'id': 'white_lily_nushtar_lancet',
        'label': 'Order of the White Lily 4-Bladed Sky-Poppy Nushtar Lancet',
        'hand': 'R',
        'kind': 'tool',
        'glb': 'pieces/props/white_lily_nushtar_lancet.glb',
        'grip': 'pinch',
        'people': 'xanadu',
        'culture_label': 'Xanadu',
        'subset': 'Xanadu & Prismarchy Ritual Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return single_node_scene('white_lily_nushtar_lancet', m), atlas.encode_blobs(), entry


def build_poppy_sap_bowl():
    """#9 poppy_sap_bowl (L, flat, upright:[0,1,0], slots:{Slot_Contents_0: raw_poppy_latex}):
       Ø 0.15 m hammered copper sap-collection bowl + detachable glistening raw white poppy latex mound."""
    atlas = PbrAtlas1024()
    # Top Hero: Hammered Kirstabal copper exterior with tinned White-Lily hospital stamp band
    atlas.set_hero_base('dalab/cahokia-copper-repousse', tint=(1.16, 0.70, 0.48), contrast=1.20, metallic=0.92,
                        rough_bias=-0.26, rough_scale=0.64, repeat_y=1.5, repeat_x=2.0, half='top')
    cp_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    cd = ImageDraw.Draw(cp_im)
    tin_c = (224, 228, 234, 230)
    cd.rectangle([0, 44, 512, 86], fill=(184, 108, 68, 210))
    cd.line([(0, 44), (512, 44)], fill=tin_c, width=4)
    cd.line([(0, 86), (512, 86)], fill=tin_c, width=3)
    for xp in range(32, 512, 64):
        cd.ellipse([xp - 12, 53, xp + 12, 77], outline=tin_c, width=3)
    atlas.overlay_hero_art(cp_im, met_val=0.92, rough_val=0.28, bump_strength=3.0, half='top')

    # Bottom Hero: Glistening viscous raw milky-white & pale-amber oxidizing sky-poppy latex!
    atlas.set_hero_base('plaster.ganch.carved', tint=(1.06, 1.03, 0.96), contrast=0.72, metallic=0.02,
                        rough_bias=-0.56, rough_scale=0.30, repeat_y=1.5, repeat_x=1.5, half='bot')
    lx_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    lxd = ImageDraw.Draw(lx_im)
    for rc, col in ((220, (214, 184, 142, 190)), (172, (244, 238, 224, 225)), (116, (252, 250, 244, 240)), (56, (232, 196, 146, 180))):
        lxd.ellipse([256 - rc, 256 - rc, 256 + rc, 256 + rc], fill=col)
    lxd.arc([108, 108, 404, 404], 25, 205, fill=(196, 134, 72, 185), width=10)
    lxd.ellipse([148, 124, 236, 186], fill=(255, 255, 255, 220))
    atlas.overlay_hero_art(lx_im, met_val=0.04, rough_val=0.10, bump_strength=2.2, half='bot')

    uv_inner_cu = atlas.set_slot(0, 'dalab/cahokia-copper-repousse', tint=(0.76, 0.44, 0.30), metallic=0.88, rough_bias=-0.18)
    uv_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.22, 1.00, 0.52), metallic=0.94, rough_bias=-0.34)

    # Ø 0.15 m (r = 0.075 m) hammered copper bowl centered at cx = +0.056 in front of LeftHand open palm
    cx = 0.056
    m_bowl = SculptMesh()
    add_lathe(m_bowl, [cx, 0.0, 0.0], 'y', [
        (-0.044, 0.038), (-0.038, 0.044), (-0.022, 0.064, 1.0), (0.012, 0.075, 1.0),
        (0.034, 0.073, 0.6), (0.040, 0.076, 0.2), (0.040, 0.069, 0.0),
    ], PbrAtlas1024.UV_HERO_TOP, n_sides=28, cap0=True, flute_amp=0.018, flute_freq=14)
    # Full concave hammered-copper interior cavity (exposed when Slot_Contents_0 detaches!)
    add_lathe(m_bowl, [cx, 0.0, 0.0], 'y', [
        (0.040, 0.069), (0.014, 0.068), (-0.018, 0.056), (-0.034, 0.032),
    ], uv_inner_cu, n_sides=28, cap1=True, flip=True)
    # Curved scraping lip-notch & brass suspension ring on outer rim
    add_torus_ring(m_bowl, [cx, 0.039, 0.0], 0.0735, 0.0024, 0.0026, uv_brass, axis='y', n_seg=28, n_sides=6)
    add_torus_ring(m_bowl, [cx + 0.076, 0.022, 0.0], 0.0085, 0.0022, 0.0022, uv_brass, axis='z', n_seg=14, n_sides=6)

    # Child Node Slot_Contents_0: Glistening domed raw white sky-poppy latex mound!
    m_latex = SculptMesh()
    add_polar_disc(m_latex, [0.0, 0.0, 0.0], 'y', 0.066, PbrAtlas1024.UV_HERO_BOT, n_seg=28, n_rad=4, camber=0.018, lobe_amp=0.025, lobe_freq=5)
    add_sphere(m_latex, [0.008, 0.014, -0.006], [0.026, 0.012, 0.022], PbrAtlas1024.UV_HERO_BOT, n_lat=8, n_lon=14)

    scene = {
        'root_name': 'SapBowl',
        'root_mesh': m_bowl.finalize(),
        'children': [
            {
                'name': 'Slot_Contents_0',
                'mesh': m_latex.finalize(),
                'translation': [cx, 0.016, 0.0],
                'extras': {'slot': 'contents_0', 'prop_id': 'raw_poppy_latex'},
                'children': [],
            }
        ],
    }
    entry = {
        'id': 'poppy_sap_bowl',
        'label': 'Kirstabal Hammered Copper Sky-Poppy Sap Bowl & Raw White Latex',
        'hand': 'L',
        'kind': 'tool',
        'glb': 'pieces/props/poppy_sap_bowl.glb',
        'grip': 'flat',
        'upright': [0, 1, 0],
        'slots': {'Slot_Contents_0': 'raw_poppy_latex'},
        'people': 'xanadu',
        'culture_label': 'Xanadu',
        'subset': 'Xanadu & Prismarchy Ritual Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return scene, atlas.encode_blobs(), entry


def build_hist_cham_phurba():
    """#10 hist_cham_phurba (R, fist): 0.31 m triple-edged bronze ritual peg-dagger with gilt makara knot hilt."""
    atlas = PbrAtlas1024()
    atlas.set_hero_base('historians/procrastinator-bronze-etched', tint=(1.18, 0.96, 0.56), contrast=1.22,
                        metallic=0.92, rough_bias=-0.28, rough_scale=0.65, repeat_y=2.0, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    gilt = (250, 214, 108, 245)
    turq = (38, 178, 172, 235)
    coral = (214, 54, 42, 235)
    d.rectangle([0, 32, 512, 74], fill=gilt)
    for xp in range(42, 512, 84):
        d.ellipse([xp - 16, 41, xp + 16, 65], fill=turq if (xp // 84) % 2 == 0 else coral, outline=gilt, width=3)
        # Endless-knot & flame engraving down blade fuller
        d.polygon([(xp, 120), (xp + 24, 240), (xp, 460), (xp - 24, 240)], outline=gilt, width=4)
    atlas.overlay_hero_art(im, met_val=0.90, rough_val=0.26, bump_strength=3.6, half='top')

    uv_dark_iron = atlas.set_slot(0, 'metal.steel.hammered', tint=(0.48, 0.52, 0.58), contrast=1.25, metallic=0.92, rough_bias=-0.22)
    uv_gilt = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.28, 1.06, 0.54), metallic=0.96, rough_bias=-0.38)
    uv_coral = atlas.set_slot(2, 'shumari/urushi-crimson-lamellar', tint=(1.22, 0.34, 0.28), metallic=0.12, rough_bias=-0.32)

    # 0.31 m total length along +Y: pommel crown y = -0.085 .. triple-blade needle tip y = +0.225!
    m = SculptMesh()
    # Vajra & 8-facet endless-knot ritual grip (-0.048 .. +0.048) + three-faced Dharmapala crown pommel (-0.085 .. -0.048)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.085, 0.005), (-0.078, 0.019, 1.0), (-0.062, 0.022, 1.0), (-0.050, 0.014, 0.4),
        (-0.036, 0.017, 0.8), (-0.016, 0.013), (0.000, 0.0185, 1.0), (0.016, 0.013),
        (0.036, 0.017, 0.8), (0.052, 0.024, 1.0), (0.066, 0.019, 0.6),
    ], PbrAtlas1024.UV_HERO_TOP, n_sides=18, cap0=True, cap1=False, flute_amp=0.08, flute_freq=6)
    # Four arched vajra prongs around grip center & makara snout collar at +0.058
    for k in range(4):
        a = k * math.pi / 2.0 + math.pi / 4.0
        sx, sz = math.cos(a), math.sin(a)
        sweep_curve(m, [
            [0.012 * sx, -0.034, 0.012 * sz],
            [0.024 * sx, 0.000, 0.024 * sz],
            [0.012 * sx, 0.034, 0.012 * sz],
        ], 0.0032, 0.0028, uv_gilt, n_sides=6)
    add_torus_ring(m, [0.0, -0.064, 0.0], 0.021, 0.0024, 0.0028, uv_coral, axis='y', n_seg=18, n_sides=6)
    add_torus_ring(m, [0.0, 0.054, 0.0], 0.0245, 0.0030, 0.0038, uv_gilt, axis='y', n_seg=18, n_sides=6)
    # Three coiled makara/naga crests gripping top of the triple blade!
    for k in range(3):
        a = 2.0 * math.pi * k / 3.0
        sx, sz = math.sin(a), math.cos(a)
        sweep_curve(m, [
            [0.019 * sx, 0.056, 0.019 * sz],
            [0.025 * sx, 0.072, 0.025 * sz],
            [0.017 * sx, 0.094, 0.017 * sz],
            [0.009 * sx, 0.122, 0.009 * sz],
        ], [0.006, 0.007, 0.005, 0.0025], 0.0045, uv_gilt, n_sides=8)

    # Signature 3-edged hollow-ground meteoric iron/bronze phurba peg blade (y = 0.064 .. +0.225)!
    ys_b = np.linspace(0.064, 0.225, 11)
    b_rings = np.zeros((len(ys_b), 12, 3), dtype=float)
    for i, yv in enumerate(ys_b):
        t = (yv - 0.064) / (0.225 - 0.064)
        taper = max(0.03, (1.0 - t) ** 0.88)
        for k in range(12):
            ang = 2.0 * math.pi * k / 12.0
            # Every 4th vertex (k % 4 == 0) is a sharp 120-deg blade wing; intermediate vertices form concave blood-fuller!
            mod = k % 4
            r_k = (0.022 if mod == 0 else (0.0095 if mod in (1, 3) else 0.0068)) * taper
            b_rings[i, k] = [r_k * math.sin(ang), yv, r_k * math.cos(ang)]
    add_loft(m, b_rings, uv_dark_iron, cap0=False, cap1=True)

    entry = {
        'id': 'hist_cham_phurba',
        'label': 'Longsong Cham Triple-Edged Bronze & Gilt Makara Ritual Phurba',
        'hand': 'R',
        'kind': 'dagger',
        'glb': 'pieces/props/hist_cham_phurba.glb',
        'grip': 'fist',
        'blade': [0.07, 0.225],
        'people': 'historians',
        'culture_label': 'Order of Historians',
        'subset': 'Longsong Monastic & Cham Ritual Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return single_node_scene('hist_cham_phurba', m), atlas.encode_blobs(), entry


def build_hist_cham_damaru():
    """#11 hist_cham_damaru (L, fist): Ø 0.14 m hourglass brocade clapper-drum with dynamic
       Tassel_0 -> Tassel_0_tip crimson silk striker cord & monkey-fist clapper beads."""
    atlas = PbrAtlas1024()
    # Top Hero: Taut emerald-dyed parchment drumhead painted with golden 8-petal Longsong dharma lotus!
    atlas.set_hero_base('paper.parchment', tint=(0.82, 0.92, 0.76), contrast=1.10, metallic=0.0,
                        rough_bias=-0.12, rough_scale=0.78, repeat_y=1.0, repeat_x=1.0, half='top')
    dh_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    dd = ImageDraw.Draw(dh_im)
    gilt = (242, 196, 84, 235)
    cinn = (198, 42, 34, 225)
    dd.ellipse([18, 18, 494, 494], outline=(48, 96, 62, 230), width=18)
    draw_eight_spoke_wheel(dd, 256, 256, 178, 36, gold_col=gilt, accent_col=cinn)
    atlas.overlay_hero_art(dh_im, met_val=0.32, rough_val=0.45, bump_strength=2.4, half='top')

    uv_brocade = atlas.set_slot(0, 'historians/longsong-mandala-brocade', tint=(1.12, 0.98, 0.92), contrast=1.18)
    uv_wood = atlas.set_slot(1, 'wood.kundal.abysslac', tint=(0.68, 0.34, 0.24), contrast=1.18, rough_bias=-0.16)
    uv_gilt = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.26, 1.04, 0.52), metallic=0.95, rough_bias=-0.36)
    uv_crimson = atlas.set_slot(3, 'historians/saffron-kesa-patchwork', tint=(1.15, 0.45, 0.25), contrast=1.15)

    # LeftHand grips the silk waist-band/strap around [0, 0, 0] while the Ø 0.14 m hourglass drum sits forward along +X/+Z
    # Let's center the hourglass waist at [0.056, 0.0, 0.012], drum axis along X (drumheads facing +X and -X, Ø 0.14 m -> r = 0.070 m, width 0.124 m)!
    # Wait: if axis is along Z or Y? When shaken by twisting the forearm (pronation/supination around forearm axis), a damaru's two drumheads face left/right (along Y or Z) so forearm twist whips the striker beads onto both heads!
    # Putting drum axis along Y (`y = -0.064 .. +0.064`, centered at `cx = 0.064, cz = 0.010`) with silk waist grip strap looping back to `[0, 0, 0]` keeps the hand cleanly behind the pinched waist (`r_waist = 0.022`) and lets both `Ø 0.14 m` (`r = 0.070 m`) bowls flare cleanly above and below (`y = ±0.064`)!
    cx, cz = 0.062, 0.008
    m = SculptMesh()
    # Braided crimson-brocade hand-loop held in the LeftHand fist at [0, -0.04..+0.04, 0]
    grip_loop = [
        [0.044, -0.016, cz],
        [0.014, -0.036, 0.0],
        [-0.006, 0.000, -0.004],
        [0.014,  0.036, 0.0],
        [0.044,  0.016, cz],
    ]
    sweep_curve(m, grip_loop, 0.0095, 0.0045, uv_brocade, n_sides=10)

    # Hourglass carved acacia/sandalwood bowls (y = -0.064 .. +0.064, r_rim = 0.070 m => Ø 0.140 m!)
    add_lathe(m, [cx, 0.0, cz], 'y', [
        (-0.064, 0.068), (-0.060, 0.0705, 1.0), (-0.040, 0.064, 1.0), (-0.016, 0.032, 0.5),
        (0.000,  0.021, 0.0),
        (0.016,  0.032, 0.5), (0.040, 0.064, 1.0), (0.060, 0.0705, 1.0), (0.064, 0.068),
    ], uv_wood, n_sides=28, flute_amp=0.02, flute_freq=14)
    # Taut painted dharma drumheads on +Y and -Y
    add_polar_disc(m, [cx,  0.064, cz], 'y', 0.068, PbrAtlas1024.UV_HERO_TOP, n_seg=28, n_rad=3, camber=0.0025)
    add_polar_disc(m, [cx, -0.064, cz], 'y', 0.068, PbrAtlas1024.UV_HERO_TOP, n_seg=28, n_rad=3, camber=0.0025, flip_normal=True)
    # Gilt-turquoise waist collar & zig-zag rawhide tensioning laces
    add_lathe(m, [cx, 0.0, cz], 'y', [(-0.012, 0.024), (0.0, 0.0265), (0.012, 0.024)], uv_brocade, n_sides=24)
    for sy in (-0.058, 0.058):
        add_torus_ring(m, [cx, sy, cz], 0.0702, 0.0022, 0.0028, uv_gilt, axis='y', n_seg=28, n_sides=6)
    for k in range(12):
        a0 = 2.0 * math.pi * k / 12.0
        a1 = 2.0 * math.pi * (k + 0.5) / 12.0
        p_top = [cx + 0.069 * math.cos(a0),  0.056, cz + 0.069 * math.sin(a0)]
        p_mid = [cx + 0.026 * math.cos(a1),  0.000, cz + 0.026 * math.sin(a1)]
        p_bot = [cx + 0.069 * math.cos(a0), -0.056, cz + 0.069 * math.sin(a0)]
        sweep_curve(m, [p_top, p_mid, p_bot], 0.0014, 0.0014, uv_gilt, n_sides=5)

    # Dynamic 3-node Tassel_0 -> Tassel_0_tip: twin knotted striker cord + brocade banner tail!
    l1, l2 = 0.052, 0.054
    m_t1 = SculptMesh()
    sweep_curve(m_t1, [[0.0, 0.0, 0.0], [0.0, 0.0, l1]], [0.0045, 0.0065], [0.0025, 0.0035], uv_crimson, n_sides=8)
    add_sphere(m_t1, [0.0, 0.0, l1 * 0.85], 0.0085, uv_gilt, n_lat=7, n_lon=10)
    m_t2 = SculptMesh()
    # Twin striker bead cords + silk pennant tail along +Z
    for sx in (-0.010, 0.010):
        sweep_curve(m_t2, [[0.0, 0.0, 0.0], [sx, 0.0, 0.030]], 0.0020, 0.0020, uv_crimson, n_sides=6)
        add_sphere(m_t2, [sx, 0.0, 0.034], 0.0085, uv_gilt, n_lat=7, n_lon=10)
    sweep_curve(m_t2, [[0.0, 0.0, 0.0], [0.0, 0.0, l2]], [0.012, 0.018], [0.0022, 0.0018], uv_brocade, n_sides=8)

    scene = {
        'root_name': 'Damaru',
        'root_mesh': m.finalize(),
        'children': [make_tassel_subtree([cx + 0.025, 0.0, cz + 0.012], l1, l2, m_t1, m_t2)],
    }
    entry = {
        'id': 'hist_cham_damaru',
        'label': 'Longsong Cham Hourglass Brocade Damaru Clapper-Drum',
        'hand': 'L',
        'kind': 'tool',
        'glb': 'pieces/props/hist_cham_damaru.glb',
        'grip': 'fist',
        'people': 'historians',
        'culture_label': 'Order of Historians',
        'subset': 'Longsong Monastic & Cham Ritual Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return scene, atlas.encode_blobs(), entry


# ==============================================================================
# GROUP 1B — Oidong / Longsong Scholarly, Printing, Courier & Containment (8 Props)
# ==============================================================================
def build_hist_woodblock_matrix():
    """#12 hist_woodblock_matrix (L, flat, upright:[1,0,0]): 0.36 x 0.13 x 0.03 m carved pearwood
       pecha sutra printing block with raised black-inked syllabary relief border."""
    atlas = PbrAtlas1024()
    # Top Hero: Recessed warm carved pearwood bed with raised glistening lampblack-inked mirror-script sutra relief!
    atlas.set_hero_base('wood.beam', tint=(0.94, 0.64, 0.42), contrast=1.18, metallic=0.0,
                        rough_bias=-0.05, rough_scale=0.82, repeat_y=2.0, repeat_x=1.5, half='top')
    wb_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    wb_r = Image.new('L', (512, 512), 165)
    wd = ImageDraw.Draw(wb_im)
    rd = ImageDraw.Draw(wb_r)
    ink = (22, 20, 24, 248)
    # Double raised sutra frame border + side title cartouches + 6 dense lines of mirror-carved Oidong syllabary!
    for pad, w_ln in ((16, 10), (32, 5)):
        wd.rectangle([pad, pad, 512 - pad, 512 - pad], outline=ink, width=w_ln)
        rd.rectangle([pad, pad, 512 - pad, 512 - pad], outline=42, width=w_ln)
    wd.line([(72, 32), (72, 480)], fill=ink, width=5)
    wd.line([(440, 32), (440, 480)], fill=ink, width=5)
    draw_eight_spoke_wheel(wd, 256, 86, 36, 10, gold_col=ink, accent_col=ink)
    draw_soundgrid_rows(wd, 82, 136, 430, 468, ink_col=ink, rule_col=(38, 34, 38, 220), n_rows=6, seed=2201)
    atlas.overlay_hero_art(wb_im, met_val=0.06, rough_pil=wb_r, bump_strength=4.2, half='top')

    uv_pearwood = atlas.set_slot(0, 'wood.beam', tint=(0.96, 0.68, 0.44), contrast=1.15, rough_bias=-0.06)
    uv_ink_edge = atlas.set_slot(1, 'wood.kundal.abysslac', tint=(0.20, 0.18, 0.20), contrast=1.10, rough_bias=-0.30)
    uv_brass = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.18, 0.96, 0.52), metallic=0.92, rough_bias=-0.32)

    # Rests on open LeftHand palm (+X up): length 0.36 m along Z (-0.18..+0.18), width 0.13 m across Y (-0.065..+0.065), thickness 0.030 m along +X
    m = SculptMesh()
    # Main pearwood slab (0.31 m carved body + twin 0.025 m end-grain dovetail lifting handles = 0.36 m!)
    add_oriented_box(m, [0.013, 0.0, 0.0], [0.024, 0.130, 0.312], uv_pearwood, subdiv=3)
    # Raised inked printing matrix plateau on +X (0.025 .. 0.030)
    add_oriented_box(m, [0.027, 0.0, 0.0], [0.006, 0.116, 0.294],
                     {'default': uv_ink_edge, '+x': PbrAtlas1024.UV_HERO_TOP}, subdiv=4)
    # Bevelled end-grain dovetail handles & stamped brass catalog tag at ±0.168 m
    for sz in (-1.0, 1.0):
        add_oriented_box(m, [0.013, 0.0, sz * 0.168], [0.020, 0.092, 0.026], uv_pearwood, subdiv=2)
        for sy in (-0.062, 0.062):
            add_oriented_box(m, [0.013, sy, sz * 0.150], [0.025, 0.008, 0.018], uv_brass)
    add_torus_ring(m, [0.013, 0.0, 0.182], 0.010, 0.0022, 0.0022, uv_brass, axis='x', n_seg=14, n_sides=6)

    entry = {
        'id': 'hist_woodblock_matrix',
        'label': 'Longsong Shol Carved Pearwood Pecha Printing Matrix',
        'hand': 'L',
        'kind': 'tool',
        'glb': 'pieces/props/hist_woodblock_matrix.glb',
        'grip': 'flat',
        'upright': [1, 0, 0],
        'people': 'historians',
        'culture_label': 'Order of Historians',
        'subset': 'Longsong Scholarly & Printing Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return single_node_scene('hist_woodblock_matrix', m), atlas.encode_blobs(), entry


def build_hist_ink_brayer():
    """#13 hist_ink_brayer (R, fist): 0.18 m turned hardwood & felt/horsehair printing roller with glistening ink sheen."""
    atlas = PbrAtlas1024()
    # Top Hero: Dense horsehair/felt brayer cylinder glistening with wet pine-soot &yak-glue ink bands!
    atlas.set_hero_base('cloth.felt.boiled', tint=(0.14, 0.14, 0.17), contrast=1.20, metallic=0.05,
                        rough_bias=-0.42, rough_scale=0.42, repeat_y=2.0, repeat_x=2.0, half='top')
    ink_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    idraw = ImageDraw.Draw(ink_im)
    rng = np.random.default_rng(2302)
    for _ in range(45):
        yb = int(rng.integers(24, 488))
        idraw.line([(0, yb), (512, yb)], fill=(48, 52, 64, 150), width=int(rng.integers(2, 6)))
    idraw.rectangle([0, 0, 512, 34], fill=(142, 118, 86, 235))
    idraw.rectangle([0, 478, 512, 512], fill=(142, 118, 86, 235))
    atlas.overlay_hero_art(ink_im, met_val=0.08, rough_val=0.18, bump_strength=2.2, half='top')

    uv_walnut = atlas.set_slot(0, 'wood.kundal.abysslac', tint=(0.74, 0.44, 0.28), contrast=1.18, rough_bias=-0.16)
    uv_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.22, 1.00, 0.54), metallic=0.94, rough_bias=-0.34)

    # Total length 0.185 m along Y: turned handle y = -0.060 .. +0.052, brass fork + Ø 0.048 m x 0.124 m roller at y = +0.108!
    m = SculptMesh()
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.060, 0.006), (-0.052, 0.0165), (-0.036, 0.0135), (0.000, 0.0162),
        (0.034, 0.0130), (0.048, 0.0155), (0.054, 0.0110),
    ], uv_walnut, n_sides=18, cap0=True, cap1=True)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [(0.044, 0.0145), (0.054, 0.0160), (0.060, 0.0115)], uv_brass, n_sides=18)

    # Twin arched brass yoke arms + table-rest kickstands (preventing wet ink roller touching workbench!)
    for sgn in (-1.0, 1.0):
        fork = [
            [0.0, 0.056, sgn * 0.006],
            [0.0, 0.068, sgn * 0.054],
            [0.0, 0.086, sgn * 0.070],
            [0.0, 0.108, sgn * 0.070],
        ]
        sweep_curve(m, fork, [0.0055, 0.0050, 0.0046, 0.0055], 0.0038, uv_brass, n_sides=10)
        # Small curved rest horn on -X side
        sweep_curve(m, [[-0.004, 0.068, sgn * 0.048], [-0.022, 0.074, sgn * 0.052], [-0.026, 0.082, sgn * 0.052]],
                    0.0030, 0.0026, uv_brass, n_sides=6)
        add_lathe(m, [0.0, 0.108, 0.0], 'z', [
            (sgn * 0.062, 0.010), (sgn * 0.075, 0.010), (sgn * 0.078, 0.005),
        ], uv_brass, n_sides=14, cap0=True, cap1=True)

    # Inked felt/horsehair printing cylinder along Z (-0.062 .. +0.062, r = 0.024 m) at y = +0.108
    add_lathe(m, [0.0, 0.108, 0.0], 'z', [
        (-0.062, 0.021), (-0.058, 0.0242), (0.000, 0.0246), (0.058, 0.0242), (0.062, 0.021),
    ], PbrAtlas1024.UV_HERO_TOP, n_sides=28, cap0=True, cap1=True)

    entry = {
        'id': 'hist_ink_brayer',
        'label': 'Longsong Shol Turned Hardwood & Horsehair Ink Brayer',
        'hand': 'R',
        'kind': 'tool',
        'glb': 'pieces/props/hist_ink_brayer.glb',
        'grip': 'fist',
        'people': 'historians',
        'culture_label': 'Order of Historians',
        'subset': 'Longsong Scholarly & Printing Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return single_node_scene('hist_ink_brayer', m), atlas.encode_blobs(), entry


def build_hist_pecha_sutra_bundle():
    """#14 hist_pecha_sutra_bundle (L, flat, upright:[1,0,0]): 0.38 x 0.11 x 0.07 m Dar-ling paper pecha
       clamped between carved cinnabar-and-gilt wooden boards wrapped in saffron & Order-blue silk cords."""
    atlas = PbrAtlas1024()
    # Top Hero: Carved cinnabar-red lacquer top sutra cover board (kleg-shing) with gilt mandala & 3 jewels!
    atlas.set_hero_base('shumari/urushi-crimson-lamellar', tint=(1.18, 0.24, 0.18), contrast=1.18, metallic=0.06,
                        rough_bias=-0.32, rough_scale=0.55, repeat_y=1.5, repeat_x=1.5, half='top')
    cv_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    cd = ImageDraw.Draw(cv_im)
    gilt = (248, 210, 98, 245)
    blue = (28, 86, 186, 235)
    cd.rectangle([16, 16, 496, 496], outline=gilt, width=12)
    cd.rectangle([34, 34, 478, 478], outline=gilt, width=4)
    for cy_m in (128, 256, 384):
        draw_eight_spoke_wheel(cd, 256, cy_m, 44 if cy_m == 256 else 32, 12, gold_col=gilt, accent_col=blue)
    atlas.overlay_hero_art(cv_im, met_val=0.82, rough_val=0.24, bump_strength=3.6, half='top')

    uv_paper = atlas.set_slot(0, 'paper.parchment', tint=(1.04, 0.98, 0.84), contrast=1.10, rough_bias=0.06)
    uv_saffron = atlas.set_slot(1, 'historians/saffron-kesa-patchwork', tint=(1.22, 0.86, 0.22), contrast=1.15)
    uv_order_blue = atlas.set_slot(2, 'xanadu/prismarchy-eight-spoke', tint=(0.35, 0.68, 1.32), contrast=1.15)
    uv_gilt = atlas.set_slot(3, 'armor.lamellar.bronze', tint=(1.26, 1.04, 0.54), metallic=0.95, rough_bias=-0.36)
    uv_cinn = atlas.set_slot(4, 'shumari/urushi-crimson-lamellar', tint=(1.12, 0.22, 0.18), rough_bias=-0.25)

    # Rests on LeftHand open palm (+X up): Z = -0.19 .. +0.19 (0.38 m), Y = -0.055 .. +0.055 (0.11 m), X = 0.004 .. 0.074 (0.07 m)!
    m = SculptMesh()
    # Bottom carved cinnabar wooden board (x = 0.004 .. 0.015)
    add_oriented_box(m, [0.0095, 0.0, 0.0], [0.011, 0.110, 0.380], uv_cinn, subdiv=2)
    # Thick loose-leaf Dar-ling deckle-edged paper stack (x = 0.015 .. 0.058) + saffron silk dust-cloth flaps at ends
    add_oriented_box(m, [0.0365, 0.0, 0.0], [0.043, 0.102, 0.364], uv_paper, subdiv=3)
    for sz in (-1.0, 1.0):
        add_oriented_box(m, [0.0365, 0.0, sz * 0.183], [0.038, 0.098, 0.006], uv_saffron, subdiv=2)
    # Top bevelled cinnabar-and-gilt sutra cover board (x = 0.058 .. 0.072)
    add_oriented_box(m, [0.063, 0.0, 0.0], [0.010, 0.110, 0.380], uv_cinn, subdiv=2)
    add_oriented_box(m, [0.070, 0.0, 0.0], [0.005, 0.098, 0.364],
                     {'default': uv_gilt, '+x': PbrAtlas1024.UV_HERO_TOP}, subdiv=3)

    # Twin Order-blue & saffron woven binding straps cinching the bundle + brass lotus buckle!
    for z_st, uv_st in ((-0.105, uv_order_blue), (0.0, uv_saffron), (0.105, uv_order_blue)):
        pts_s = [
            [0.003, -0.057, z_st], [0.038, -0.058, z_st], [0.074, -0.054, z_st],
            [0.075,  0.000, z_st], [0.074,  0.054, z_st], [0.038,  0.058, z_st],
            [0.003,  0.057, z_st], [0.002,  0.000, z_st], [0.003, -0.057, z_st],
        ]
        sweep_curve(m, pts_s, 0.0095, 0.0022, uv_st, n_sides=8, cap0=False, cap1=False)
    add_oriented_box(m, [0.076, 0.0, 0.0], [0.004, 0.024, 0.028], uv_gilt)

    entry = {
        'id': 'hist_pecha_sutra_bundle',
        'label': 'Longsong Cinnabar-Board & Saffron-Wrapped Dar-ling Pecha Sutra',
        'hand': 'L',
        'kind': 'tool',
        'glb': 'pieces/props/hist_pecha_sutra_bundle.glb',
        'grip': 'flat',
        'upright': [1, 0, 0],
        'people': 'historians',
        'culture_label': 'Order of Historians',
        'subset': 'Longsong Scholarly & Printing Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return single_node_scene('hist_pecha_sutra_bundle', m), atlas.encode_blobs(), entry


def build_hist_lead_relic_caddy():
    """#15 hist_lead_relic_caddy (R, fist, upright:[0,1,0]): 0.26 m H x Ø 0.16 m octagonal dull-lead
       LS-nnn temporal containment canister with brass clasp, crimson wax seal & tiny silence-bell."""
    atlas = PbrAtlas1024()
    # Top Hero: Matte oxidized dull-lead octagonal plates with riveted seams & LS-047 containment stencil!
    atlas.set_hero_base('cloth.lead.oiled', tint=(0.62, 0.65, 0.70), contrast=1.18, metallic=0.78,
                        rough_bias=0.06, rough_scale=0.88, repeat_y=1.5, repeat_x=2.0, half='top')
    ld_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    ld = ImageDraw.Draw(ld_im)
    brass = (224, 184, 86, 235)
    warn_y = (238, 192, 54, 230)
    dark_pb = (36, 40, 46, 225)
    ld.rectangle([0, 28, 512, 64], fill=brass)
    ld.rectangle([0, 448, 512, 484], fill=brass)
    for xp in range(32, 512, 64):
        ld.line([(xp, 64), (xp, 448)], fill=dark_pb, width=4)
        for yr in range(88, 436, 56):
            ld.ellipse([xp - 6, yr - 6, xp + 6, yr + 6], fill=(154, 160, 170, 235), outline=dark_pb, width=2)
    # Containment placard stencil band (LS-nnn / Quiet Corridor seal)
    ld.rectangle([96, 188, 416, 312], fill=(28, 48, 88, 235), outline=warn_y, width=6)
    draw_eight_spoke_wheel(ld, 158, 250, 34, 10, gold_col=warn_y, accent_col=(196, 38, 34, 240))
    draw_soundgrid_rows(ld, 208, 206, 398, 294, ink_col=warn_y, n_rows=2, seed=2505)
    atlas.overlay_hero_art(ld_im, met_val=0.72, rough_val=0.46, bump_strength=3.4, half='top')

    uv_lead = atlas.set_slot(0, 'cloth.lead.oiled', tint=(0.56, 0.59, 0.64), metallic=0.80, rough_bias=0.08)
    uv_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.22, 1.00, 0.52), metallic=0.94, rough_bias=-0.34)
    uv_wax = atlas.set_slot(2, 'shumari/urushi-crimson-lamellar', tint=(1.18, 0.20, 0.18), rough_bias=-0.18)

    # RightHand grips heavy top brass bail handle at [0, 0, 0] (bail along Y = -0.045..+0.045), octagonal lead canister
    # hangs directly below from y = -0.025 down to -0.250 (total H = 0.262 m, Ø 0.16 m -> r = 0.080 m)!
    m = SculptMesh()
    # Grip bar along Y at [0, -0.045..+0.045, 0] + twin brass bail posts dropping to lid at y = -0.036
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.046, 0.008), (-0.040, 0.0135), (0.000, 0.0148), (0.040, 0.0135), (0.046, 0.008),
    ], uv_brass, n_sides=14, cap0=True, cap1=True)
    for sy in (-0.042, 0.042):
        sweep_curve(m, [[0.0, sy, 0.0], [0.0, sy * 1.15, -0.012], [0.0, sy * 1.15, 0.012]], 0.005, 0.005, uv_brass, n_sides=8)
        sweep_curve(m, [[0.0, sy * 1.10, 0.0], [0.0, -0.040, sy * 0.95]], 0.0055, 0.0045, uv_brass, n_sides=8)

    # Stepped octagonal lead lid & main canister body (n_sides=8 -> crisp octagonal silhouette, r = 0.080 m => Ø 0.160 m!)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.032, 0.032), (-0.040, 0.068), (-0.048, 0.082), (-0.066, 0.083), (-0.068, 0.078),
    ], uv_lead, n_sides=8, cap0=True, phase=math.pi / 8.0)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.068, 0.078), (-0.232, 0.078), (-0.238, 0.082), (-0.248, 0.080), (-0.250, 0.068),
    ], PbrAtlas1024.UV_HERO_TOP, n_sides=8, cap1=True, phase=math.pi / 8.0)

    # Heavy front brass hasp, padlock, crimson wax containment seal & tiny muted silence-bell on +Z face!
    add_oriented_box(m, [0.0, -0.078, 0.077], [0.022, 0.052, 0.010], uv_brass)
    add_torus_ring(m, [0.0, -0.104, 0.083], 0.009, 0.0025, 0.0025, uv_brass, axis='z', n_seg=12, n_sides=6)
    add_oriented_box(m, [0.0, -0.120, 0.084], [0.024, 0.026, 0.012], uv_brass)
    # Crimson wax seal & ribbon below padlock
    sweep_curve(m, [[0.0, -0.104, 0.082], [0.016, -0.148, 0.081], [0.022, -0.184, 0.079]], 0.006, 0.0018, uv_wax, n_sides=6)
    add_lathe(m, [0.018, -0.156, 0.082], 'z', [(0.0, 0.016), (0.004, 0.017), (0.006, 0.013)], uv_wax, n_sides=16, cap1=True)
    # Tiny silence-bell hanging from side lug at +X
    add_torus_ring(m, [0.080, -0.062, 0.0], 0.007, 0.0020, 0.0020, uv_brass, axis='z', n_seg=12, n_sides=5)
    add_lathe(m, [0.084, 0.0, 0.0], 'y', [
        (-0.068, 0.004), (-0.076, 0.011), (-0.090, 0.016), (-0.094, 0.018),
    ], uv_brass, n_sides=14, cap0=True)
    add_sphere(m, [0.084, -0.095, 0.0], 0.0045, uv_lead, n_lat=6, n_lon=8)

    entry = {
        'id': 'hist_lead_relic_caddy',
        'label': 'Longsong Quiet-Cells Octagonal Lead LS-nnn Relic Containment Caddy',
        'hand': 'R',
        'kind': 'tool',
        'glb': 'pieces/props/hist_lead_relic_caddy.glb',
        'grip': 'fist',
        'upright': [0, 1, 0],
        'people': 'historians',
        'culture_label': 'Order of Historians',
        'subset': 'Longsong Scholarly & Printing Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return single_node_scene('hist_lead_relic_caddy', m), atlas.encode_blobs(), entry


def build_hist_acoustic_ear_horn():
    """#16 hist_acoustic_ear_horn (R, fist): 0.44 m flared spun-brass & High-Rift quartz resonator
       listening trumpet for Singing Gjar harmonic scribes."""
    atlas = PbrAtlas1024()
    atlas.set_hero_base('historians/procrastinator-bronze-etched', tint=(1.24, 1.02, 0.56), contrast=1.18,
                        metallic=0.94, rough_bias=-0.34, rough_scale=0.58, repeat_y=1.5, repeat_x=2.0, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    niello = (38, 30, 22, 220)
    turq = (42, 186, 178, 235)
    d.rectangle([0, 24, 512, 58], fill=(248, 214, 108, 240))
    # Harmonic frequency graduation rings & Singing Gjar chord glyphs
    for yb in range(96, 440, 48):
        d.line([(0, yb), (512, yb)], fill=niello, width=3)
    draw_soundgrid_rows(d, 16, 110, 496, 260, ink_col=niello, n_rows=2, seed=2606)
    for xp in range(42, 512, 84):
        d.ellipse([xp - 10, 32, xp + 10, 50], fill=turq, outline=niello, width=2)
    atlas.overlay_hero_art(im, met_val=0.90, rough_val=0.24, bump_strength=2.8, half='top')

    uv_leather = atlas.set_slot(0, 'leather.polished', tint=(0.56, 0.22, 0.16), contrast=1.15, rough_bias=-0.10)
    uv_quartz = atlas.set_slot(1, 'xanadu/moonglass-opal', tint=(0.98, 0.86, 1.25), metallic=0.18, rough_bias=-0.50)
    uv_ivory = atlas.set_slot(2, 'historians/bone-apron-cham', tint=(1.08, 1.04, 0.94), rough_bias=-0.20)
    uv_dark_in = atlas.set_slot(3, 'armor.lamellar.bronze', tint=(0.34, 0.26, 0.14), metallic=0.80, rough_bias=0.05)

    # Graceful S-curved 0.44 m acoustic horn: ivory ear-tip at [0, -0.14, -0.05], leather grip at [0, 0, 0],
    # High-Rift amethyst-quartz resonance chamber at y=+0.085, exponential flared brass bell opening at [0, +0.29, +0.08] (Ø 0.155 m)!
    m = SculptMesh()
    pts_horn = [
        [0.0, -0.142, -0.054],
        [0.0, -0.105, -0.036],
        [0.0, -0.055, -0.012],
        [0.0,  0.000,  0.000],
        [0.0,  0.058,  0.008],
        [0.0,  0.118,  0.020],
        [0.0,  0.175,  0.036],
        [0.0,  0.225,  0.054],
        [0.0,  0.265,  0.072],
        [0.0,  0.292,  0.086],
    ]
    r_horn = [0.0075, 0.0085, 0.0125, 0.0155, 0.0185, 0.0235, 0.0330, 0.0480, 0.0660, 0.0780]
    # Ivory ear-cup + leather grip + etched spun-brass exponential bell
    sweep_curve(m, pts_horn[:3], r_horn[:3], r_horn[:3], uv_ivory, n_sides=16, cap0=True, cap1=False)
    sweep_curve(m, pts_horn[2:5], [0.0135, 0.0168, 0.0195], [0.0135, 0.0168, 0.0195], uv_leather, n_sides=18, cap0=False, cap1=False)
    sweep_curve(m, pts_horn[4:], r_horn[4:], r_horn[4:], PbrAtlas1024.UV_HERO_TOP, n_sides=28, cap0=False, cap1=False,
                flute_amp=0.022, flute_freq=12)
    # Rolled bell bead & dark inner acoustic throat
    bell_dir = np.array(pts_horn[-1]) - np.array(pts_horn[-2])
    bell_dir /= np.linalg.norm(bell_dir)
    R_bell = rot_x(25.0)
    m_in = SculptMesh()
    add_torus_ring(m_in, [0.0, 0.0, 0.0], 0.078, 0.0032, 0.0036, PbrAtlas1024.UV_HERO_TOP, axis='y', n_seg=28, n_sides=6)
    add_lathe(m_in, [0.0, 0.0, 0.0], 'y', [
        (0.000, 0.076), (-0.032, 0.056), (-0.074, 0.032), (-0.105, 0.018),
    ], uv_dark_in, n_sides=24, cap1=True, flip=True)
    # Suspended High-Rift quartz tuning-crystal prism inside the acoustic bell throat!
    add_lathe(m_in, [0.0, 0.0, 0.0], 'y', [
        (-0.052, 0.002), (-0.036, 0.011), (-0.014, 0.012), (-0.002, 0.002),
    ], uv_quartz, n_sides=6, cap0=True, cap1=True)
    for k in range(3):
        a = 2.0 * math.pi * k / 3.0
        sweep_curve(m_in, [[0.010 * math.cos(a), -0.025, 0.010 * math.sin(a)],
                           [0.060 * math.cos(a), -0.018, 0.060 * math.sin(a)]], 0.0018, 0.0018, PbrAtlas1024.UV_HERO_TOP, n_sides=5)
    m_in.transform(R_bell, pts_horn[-1])
    Pi, Ni, UVi, Ti = m_in.finalize()
    m.add_raw(Pi, Ni, UVi, Ti)

    # External High-Rift quartz resonator bulb collar at y = +0.092
    add_lathe(m, [0.0, 0.092, 0.015], 'y', [
        (-0.022, 0.020), (-0.012, 0.029), (0.012, 0.029), (0.022, 0.022),
    ], uv_quartz, n_sides=8)
    for dy in (-0.020, 0.020):
        add_torus_ring(m, [0.0, 0.092 + dy, 0.015], 0.024, 0.0025, 0.0030, PbrAtlas1024.UV_HERO_TOP, axis='y', n_seg=18, n_sides=6)

    entry = {
        'id': 'hist_acoustic_ear_horn',
        'label': 'Singing Gjar Spun-Brass & High-Rift Quartz Acoustic Ear-Horn',
        'hand': 'R',
        'kind': 'tool',
        'glb': 'pieces/props/hist_acoustic_ear_horn.glb',
        'grip': 'fist',
        'people': 'historians',
        'culture_label': 'Order of Historians',
        'subset': 'Longsong Scholarly & Printing Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return single_node_scene('hist_acoustic_ear_horn', m), atlas.encode_blobs(), entry


def build_hist_courier_seal_baton():
    """#17 hist_courier_seal_baton (R, fist): 0.46 m Order-blue lacquered bamboo dispatch cylinder
       with crimson wax ribbon & dynamic Tassel_0 -> Tassel_0_tip brass pass-bell."""
    atlas = PbrAtlas1024()
    atlas.set_hero_base('xanadu/prismarchy-eight-spoke', tint=(0.24, 0.56, 1.24), contrast=1.20, metallic=0.08,
                        rough_bias=-0.34, rough_scale=0.52, repeat_y=2.0, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    gilt = (248, 212, 102, 245)
    cinn = (214, 42, 34, 240)
    # Raised golden bamboo node rings + Longsong 9-Stage Relay charter cartouche
    for yn in (96, 256, 416):
        d.rectangle([0, yn - 8, 512, yn + 8], fill=gilt)
    d.rectangle([140, 128, 372, 228], fill=(16, 38, 96, 235), outline=gilt, width=5)
    draw_eight_spoke_wheel(d, 256, 178, 34, 10, gold_col=gilt, accent_col=cinn)
    draw_soundgrid_rows(d, 96, 286, 416, 388, ink_col=gilt, n_rows=2, seed=2707)
    atlas.overlay_hero_art(im, met_val=0.78, rough_val=0.22, bump_strength=3.0, half='top')

    uv_brass = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.26, 1.04, 0.54), metallic=0.95, rough_bias=-0.36)
    uv_wax = atlas.set_slot(1, 'shumari/urushi-crimson-lamellar', tint=(1.20, 0.22, 0.18), rough_bias=-0.16)
    uv_leather = atlas.set_slot(2, 'leather.polished', tint=(0.54, 0.24, 0.16), rough_bias=-0.08)

    # 0.46 m total length along Y: y = -0.200 .. +0.260!
    m = SculptMesh()
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.175, 0.0225), (-0.115, 0.0220), (-0.110, 0.0248), (-0.105, 0.0220),
        (-0.042, 0.0218), (0.042, 0.0218),
        (0.085, 0.0220), (0.090, 0.0250), (0.095, 0.0220), (0.205, 0.0225),
    ], PbrAtlas1024.UV_HERO_TOP, n_sides=24)
    # Cross-laced leather grip wrap at [-0.045 .. +0.045]
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [(-0.042, 0.0230, 1.0), (0.0, 0.0236, 1.0), (0.042, 0.0230, 1.0)],
              uv_leather, n_sides=20, flute_amp=0.025, flute_freq=10)
    # Domed gilt-brass screw-cap lid (+0.205 .. +0.260) & butt cap (-0.200 .. -0.175)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.200, 0.008), (-0.194, 0.021), (-0.182, 0.0242), (-0.174, 0.0230),
    ], uv_brass, n_sides=24, cap0=True)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (0.202, 0.0235), (0.214, 0.0255, 1.0), (0.236, 0.0245), (0.252, 0.016), (0.260, 0.005),
    ], uv_brass, n_sides=24, cap1=True, flute_amp=0.03, flute_freq=16)
    # Crimson wax dispatch seal across the cap seam at [0, +0.204, +0.024] + suspension ring at +0.214
    add_torus_ring(m, [0.0, 0.204, 0.0], 0.0248, 0.0026, 0.0035, uv_wax, axis='y', n_seg=24, n_sides=6)
    add_lathe(m, [0.0, 0.204, 0.024], 'z', [(0.0, 0.016), (0.005, 0.017), (0.007, 0.013)], uv_wax, n_sides=16, cap1=True)
    add_torus_ring(m, [0.0, 0.214, 0.027], 0.0065, 0.0018, 0.0018, uv_brass, axis='x', n_seg=12, n_sides=5)

    # Dynamic 3-node Tassel_0 -> Tassel_0_tip: crimson silk ribbon + cast bronze Oidong pass-bell!
    l1, l2 = 0.058, 0.056
    m_t1 = SculptMesh()
    sweep_curve(m_t1, [[0.0, 0.0, 0.0], [0.0, 0.0, l1]], [0.008, 0.010], [0.0022, 0.0022], uv_wax, n_sides=8)
    m_t2 = SculptMesh()
    add_torus_ring(m_t2, [0.0, 0.0, 0.005], 0.005, 0.0016, 0.0016, uv_brass, axis='x', n_seg=10, n_sides=5)
    add_lathe(m_t2, [0.0, 0.0, 0.0], 'z', [
        (0.008, 0.005), (0.016, 0.015), (0.034, 0.018), (0.044, 0.024, 1.0), (0.046, 0.021),
    ], uv_brass, n_sides=18, cap0=True, flute_amp=0.04, flute_freq=6)
    add_sphere(m_t2, [0.0, 0.0, 0.050], 0.0065, uv_brass, n_lat=7, n_lon=10)

    scene = {
        'root_name': 'CourierBaton',
        'root_mesh': m.finalize(),
        'children': [make_tassel_subtree([0.0, 0.214, 0.031], l1, l2, m_t1, m_t2)],
    }
    entry = {
        'id': 'hist_courier_seal_baton',
        'label': 'Oidong Relay Order-Blue Lacquered Dispatch Baton & Pass-Bell',
        'hand': 'R',
        'kind': 'tool',
        'glb': 'pieces/props/hist_courier_seal_baton.glb',
        'grip': 'fist',
        'people': 'historians',
        'culture_label': 'Order of Historians',
        'subset': 'Longsong Scholarly & Printing Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return scene, atlas.encode_blobs(), entry


def build_hist_gimbal_hourglass():
    """#18 hist_gimbal_hourglass (R, flat, upright:[0,1,0]): 0.22 m H twin-bulb gimballed brass
       escapement sand-chronometer (Hall of Hours & maritime_almanacker)."""
    atlas = PbrAtlas1024()
    atlas.set_hero_base('historians/procrastinator-bronze-etched', tint=(1.24, 1.02, 0.56), contrast=1.16,
                        metallic=0.94, rough_bias=-0.34, rough_scale=0.60, repeat_y=1.0, repeat_x=1.0, half='top')
    dial_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    dd = ImageDraw.Draw(dial_im)
    niello = (32, 26, 20, 230)
    gold = (250, 216, 112, 245)
    for rc in (232, 196, 142):
        dd.ellipse([256 - rc, 256 - rc, 256 + rc, 256 + rc], outline=niello, width=4)
    for k in range(24):
        a = 2.0 * math.pi * k / 24.0
        r_in = 198 if k % 3 == 0 else 212
        dd.line([(256 + r_in * math.cos(a), 256 + r_in * math.sin(a)),
                 (256 + 230 * math.cos(a), 256 + 230 * math.sin(a))], fill=niello, width=3 if k % 3 == 0 else 2)
    draw_eight_spoke_wheel(dd, 256, 256, 92, 24, gold_col=gold, accent_col=(36, 128, 196, 235))
    atlas.overlay_hero_art(dial_im, met_val=0.92, rough_val=0.24, bump_strength=3.0, half='top')

    uv_glass = atlas.set_slot(0, 'glass.moonglass.leaded', tint=(0.86, 0.96, 1.02), metallic=0.14, rough_bias=-0.54)
    uv_sand = atlas.set_slot(1, 'cloth.weave.burlap', tint=(1.28, 0.96, 0.44), contrast=1.15, rough_bias=0.05)
    uv_brass = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.26, 1.04, 0.56), metallic=0.95, rough_bias=-0.38)

    # Centered at cx = +0.054 in front of RightHand open palm, y = -0.085 .. +0.135 (0.220 m H!)
    cx = 0.054
    m = SculptMesh()
    # Base pedestal foot (-0.085 .. -0.055) + outer vertical meridian fork holding dual gimbal rings centered at y = +0.032!
    add_lathe(m, [cx, 0.0, 0.0], 'y', [
        (-0.085, 0.044), (-0.079, 0.046), (-0.070, 0.032), (-0.058, 0.015), (-0.048, 0.012),
    ], uv_brass, n_sides=24, cap0=True, cap1=True)
    add_polar_disc(m, [cx, -0.078, 0.0], 'y', 0.043, PbrAtlas1024.UV_HERO_TOP, n_seg=24, n_rad=2, camber=0.002)

    cy = 0.032
    # Outer fixed brass meridian ring (r = 0.074) + inner tilted gimbal ring (r = 0.064) + toothed escapement wheel!
    add_torus_ring(m, [cx, cy, 0.0], 0.076, 0.0038, 0.0045, uv_brass, axis='x', n_seg=32, n_sides=8)
    add_torus_ring(m, [cx, cy, 0.0], 0.065, 0.0032, 0.0040, uv_brass, axis='z', n_seg=28, n_sides=6)
    add_torus_ring(m, [cx, cy, 0.0], 0.022, 0.0028, 0.0025, uv_brass, axis='y', n_seg=20, n_sides=6, tooth_amp=0.14, tooth_freq=12)
    # Top finial ring up to +0.135 m
    add_torus_ring(m, [cx, 0.122, 0.0], 0.013, 0.0026, 0.0026, uv_brass, axis='x', n_seg=16, n_sides=6)

    # Inner hourglass cage: top & bottom hex-engraved endplates (y = cy ± 0.054) + 3 turned baluster pillars
    for sy in (-1.0, 1.0):
        add_lathe(m, [cx, cy + sy * 0.052, 0.0], 'y', [
            (-0.003, 0.036), (0.0, 0.038), (0.003, 0.036)
        ], PbrAtlas1024.UV_HERO_TOP, n_sides=18, cap0=True, cap1=True)
    for k in range(3):
        a = 2.0 * math.pi * k / 3.0
        px, pz = cx + 0.033 * math.cos(a), 0.033 * math.sin(a)
        add_lathe(m, [px, cy, pz], 'y', [
            (-0.052, 0.0032), (-0.026, 0.0048), (0.0, 0.0035), (0.026, 0.0048), (0.052, 0.0032),
        ], uv_brass, n_sides=8)

    # Twin blown moonglass bulbs + golden chronometer sand cones & falling sand thread!
    add_lathe(m, [cx, cy, 0.0], 'y', [
        (-0.050, 0.024), (-0.036, 0.029), (-0.016, 0.022), (-0.003, 0.0045),
        (0.003,  0.0045), (0.016, 0.022), (0.036, 0.029), (0.050, 0.024),
    ], uv_glass, n_sides=22)
    # Upper draining sand funnel & lower accumulating sand cone + live vertical sand stream
    add_lathe(m, [cx, cy, 0.0], 'y', [
        (0.004, 0.003), (0.015, 0.019), (0.026, 0.024), (0.028, 0.008),
    ], uv_sand, n_sides=18, cap0=True, cap1=True)
    add_lathe(m, [cx, cy, 0.0], 'y', [
        (-0.049, 0.022), (-0.038, 0.026), (-0.022, 0.002), (0.004, 0.0012),
    ], uv_sand, n_sides=18, cap0=True, cap1=True)

    entry = {
        'id': 'hist_gimbal_hourglass',
        'label': 'Hall of Hours Gimballed Brass Escapement Sand-Chronometer',
        'hand': 'R',
        'kind': 'tool',
        'glb': 'pieces/props/hist_gimbal_hourglass.glb',
        'grip': 'flat',
        'upright': [0, 1, 0],
        'people': 'historians',
        'culture_label': 'Order of Historians',
        'subset': 'Longsong Scholarly & Printing Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return single_node_scene('hist_gimbal_hourglass', m), atlas.encode_blobs(), entry


def build_hist_courtyard_broom():
    """#19 hist_courtyard_broom (R, wide, support:[0,0.2,0,0,0.58,0]): 1.58 m bound mountain-bamboo
       whisk broom (lu_tze_melon_monk & servant; pairs with sweep clip!)."""
    atlas = PbrAtlas1024()
    # Top Hero: Splayed golden highland mountain-bamboo twigs & coir-bound fan!
    atlas.set_hero_base('straw.bedding', tint=(1.04, 0.88, 0.56), contrast=1.22, metallic=0.0,
                        rough_bias=0.08, rough_scale=0.92, repeat_y=2.5, repeat_x=2.0, half='top')
    br_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    bd = ImageDraw.Draw(br_im)
    rng = np.random.default_rng(2909)
    for xt in range(6, 506, 8):
        col = (128, 92, 44, 210) if rng.random() < 0.5 else (214, 178, 102, 200)
        bd.line([(xt, 0), (xt + int(rng.integers(-10, 11)), 512)], fill=col, width=3)
    for yb, col in ((56, (34, 68, 148, 240)), (72, (196, 132, 36, 240)), (168, (96, 58, 32, 235))):
        bd.rectangle([0, yb, 512, yb + 14], fill=col)
    atlas.overlay_hero_art(br_im, met_val=0.0, rough_val=0.84, bump_strength=3.6, half='top')

    uv_bamboo = atlas.set_slot(0, 'wood.beam', tint=(1.12, 0.94, 0.56), contrast=1.15, rough_bias=-0.16)
    uv_rope = atlas.set_slot(1, 'fibre.rope', tint=(0.86, 0.68, 0.44), contrast=1.20, rough_bias=0.10)
    uv_order_cord = atlas.set_slot(2, 'xanadu/prismarchy-eight-spoke', tint=(0.35, 0.68, 1.28))
    uv_brass = atlas.set_slot(3, 'armor.lamellar.bronze', tint=(1.18, 0.96, 0.52), metallic=0.90, rough_bias=-0.28)

    # Exact sweep-clip broom frame (make_props.py: broom y = -0.96 .. +0.60 => 1.58 m: y = -0.98 .. +0.60)!
    m = SculptMesh()
    # Segmented golden mountain-bamboo pole (-0.58 .. +0.60) with raised culm nodes every 0.19 m!
    pole_hr = [(-0.58, 0.0155)]
    for yn in (-0.42, -0.23, -0.04, 0.15, 0.34, 0.52):
        pole_hr.extend([(yn - 0.010, 0.0150), (yn, 0.0182), (yn + 0.010, 0.0150)])
    pole_hr.extend([(0.592, 0.0152), (0.600, 0.008)])
    add_lathe(m, [0.0, 0.0, 0.0], 'y', pole_hr, uv_bamboo, n_sides=16, cap0=False, cap1=True)
    # Brass pommel ferrule & hanging cord loop at +0.595
    add_torus_ring(m, [0.0, 0.588, 0.0], 0.0160, 0.0022, 0.0030, uv_brass, axis='y', n_seg=16, n_sides=6)
    add_torus_ring(m, [0.0, 0.604, 0.0], 0.0110, 0.0022, 0.0022, uv_rope, axis='x', n_seg=14, n_sides=5)

    # Plaited coir & Order-blue silk neck binding (-0.64 .. -0.55)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.550, 0.017), (-0.565, 0.025, 1.0), (-0.610, 0.032, 1.0), (-0.640, 0.038, 1.0),
    ], uv_rope, n_sides=18, flute_amp=0.04, flute_freq=8)
    add_torus_ring(m, [0.0, -0.582, 0.0], 0.029, 0.0035, 0.0050, uv_order_cord, axis='y', n_seg=18, n_sides=6)

    # Multi-layered flattened mountain-bamboo twig whisk fan (-0.62 .. -0.98, splayed across Z = ±0.165 m, X = ±0.052 m)
    fan_stations = [
        (-0.620, 0.036, 0.026),
        (-0.685, 0.068, 0.034),
        (-0.765, 0.108, 0.042),
        (-0.865, 0.145, 0.048),
        (-0.945, 0.164, 0.042),
        (-0.980, 0.168, 0.018),
    ]
    angs = np.linspace(0.0, 2.0 * math.pi, 24, endpoint=False)
    f_rings = np.zeros((len(fan_stations), 24, 3), dtype=float)
    for i, (yv, rz, rx) in enumerate(fan_stations):
        for k, a in enumerate(angs):
            rib = 1.0 + 0.055 * (i / 5.0) * math.cos(12.0 * a)
            # Slight graceful sweep curve forward (+Z) like a seasoned courtyard whisk!
            z_sweep = 0.028 * ((max(0.0, -yv - 0.62) / 0.36) ** 1.6)
            f_rings[i, k] = [rx * rib * math.sin(a), yv, z_sweep + rz * rib * math.cos(a)]
    add_loft(m, f_rings, PbrAtlas1024.UV_HERO_TOP, cap0=True, cap1=True)
    # Stitched bamboo spreader clasp across mid-fan (-0.745)
    sweep_curve(m, [[0.0, -0.745, -0.098], [0.0, -0.745, 0.106]], 0.006, 0.044, uv_rope, n_sides=10)

    entry = {
        'id': 'hist_courtyard_broom',
        'label': 'Longsong Bound Mountain-Bamboo Courtyard Whisk Broom',
        'hand': 'R',
        'kind': 'tool',
        'glb': 'pieces/props/hist_courtyard_broom.glb',
        'grip': 'wide',
        'support': [0.0, 0.20, 0.0, 0.0, 0.58, 0.0],
        'people': 'historians',
        'culture_label': 'Order of Historians',
        'subset': 'Longsong Scholarly & Printing Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return single_node_scene('hist_courtyard_broom', m), atlas.encode_blobs(), entry


# ==============================================================================
# GROUP 1C — Court, Musical, Mint, Glazier, Mining & Detachable Slot_* Props (13 Props)
# ==============================================================================
def build_xan_santur_mallets():
    """#20 xan_santur_mallets (R, pinch): 0.24 m pair/fan of delicately curved walnut mezrab
       dulcimer hammers with abalone dot inlay, crimson silk finger-loops & felt tips."""
    atlas = PbrAtlas1024()
    atlas.set_hero_base('wood.kundal.abysslac', tint=(0.76, 0.44, 0.28), contrast=1.18, metallic=0.04,
                        rough_bias=-0.26, rough_scale=0.60, repeat_y=2.0, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    nacre = (218, 248, 242, 235)
    gilt = (244, 202, 96, 235)
    for yb in range(48, 464, 48):
        d.ellipse([240, yb - 8, 272, yb + 8], fill=nacre, outline=gilt, width=2)
    atlas.overlay_hero_art(im, met_val=0.35, rough_val=0.22, bump_strength=2.2, half='top')

    uv_silk = atlas.set_slot(0, 'shumari/urushi-crimson-lamellar', tint=(1.22, 0.26, 0.28), rough_bias=0.05)
    uv_felt = atlas.set_slot(1, 'cloth.felt', tint=(0.96, 0.90, 0.80), rough_bias=0.18)
    uv_gilt = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.26, 1.04, 0.54), metallic=0.94, rough_bias=-0.36)

    # Twin mezrab hammers fanned gracefully by +/- 8 deg from pinch grip at [0, 0, 0] out to y = +0.205 (total 0.24 m: -0.036..+0.205)
    m = SculptMesh()
    for sgn, yaw_deg in ((-1.0, -7.5), (1.0, +7.5)):
        sub = SculptMesh()
        # Openwork carved two-finger grip ring & decorative scroll tail (-0.036 .. +0.022)
        add_torus_ring(sub, [0.0, -0.006, -0.008], 0.0135, 0.0028, 0.0026, PbrAtlas1024.UV_HERO_TOP, axis='x', n_seg=20, n_sides=8)
        add_torus_ring(sub, [0.0, -0.025, -0.016], 0.0085, 0.0022, 0.0022, uv_gilt, axis='x', n_seg=16, n_sides=6)
        add_torus_ring(sub, [0.0, -0.006, -0.008], 0.0110, 0.0016, 0.0022, uv_silk, axis='x', n_seg=16, n_sides=6)
        # Slender flexible S-curved walnut shaft (+0.005 .. +0.195) + upturned deer-felt striking bill (+0.185 .. +0.205)
        pts_m = [
            [0.0, 0.004, -0.002],
            [0.0, 0.048,  0.004],
            [0.0, 0.102,  0.002],
            [0.0, 0.156, -0.005],
            [0.0, 0.190,  0.004],
            [0.0, 0.204,  0.016],
        ]
        rz_m = [0.0038, 0.0030, 0.0024, 0.0022, 0.0038, 0.0048]
        rx_m = [0.0032, 0.0026, 0.0022, 0.0020, 0.0028, 0.0032]
        sweep_curve(sub, pts_m[:-1], rz_m[:-1], rx_m[:-1], PbrAtlas1024.UV_HERO_TOP, n_sides=10)
        # Soft lamb's-felt striking pad cushion wrapped around the upturned hammer beak
        sweep_curve(sub, pts_m[-3:], [0.0032, 0.0048, 0.0056], [0.0030, 0.0038, 0.0042], uv_felt, n_sides=10)
        # Silk tassel knot at scroll butt
        sweep_curve(sub, [[0.0, -0.032, -0.020], [0.0, -0.044, -0.028]], [0.0025, 0.0055], [0.0025, 0.0055], uv_silk, n_sides=8)
        sub.transform(rot_z(yaw_deg) @ rot_y(sgn * 5.0), [sgn * 0.0055, 0.0, 0.0])
        Ps, Ns, UVs, Ts = sub.finalize()
        m.add_raw(Ps, Ns, UVs, Ts)

    entry = {
        'id': 'xan_santur_mallets',
        'label': 'Pleasure Dome Curved Walnut & Abalone Santur Mezrab Mallets',
        'hand': 'R',
        'kind': 'tool',
        'glb': 'pieces/props/xan_santur_mallets.glb',
        'grip': 'pinch',
        'people': 'xanadu',
        'culture_label': 'Xanadu',
        'subset': 'Xanadu Court, Mint & Trade Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return single_node_scene('xan_santur_mallets', m), atlas.encode_blobs(), entry


def build_xan_rabab_lute():
    """#21 xan_rabab_lute (L, wide): 0.78 m carved mulberry, goatskin & abalone-nacre Xanadui rabab."""
    atlas = PbrAtlas1024()
    # Top Hero: Taut translucent goatskin belly + carved mulberry upper chest inlaid with iridescent abalone rosettes!
    atlas.set_hero_base('paper.parchment', tint=(0.98, 0.93, 0.80), contrast=1.10, metallic=0.0,
                        rough_bias=-0.08, rough_scale=0.80, repeat_y=1.5, repeat_x=1.5, half='top')
    rb_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    rd = ImageDraw.Draw(rb_im)
    mulb = (116, 54, 30, 245)
    nacre = (196, 248, 238, 240)
    gilt = (244, 202, 94, 240)
    # Upper half = mulberry chest plate with pierced sound-rosettes; lower half = taut goatskin belly!
    rd.rectangle([0, 0, 512, 236], fill=mulb)
    rd.line([(0, 236), (512, 236)], fill=nacre, width=8)
    for rx_c in (156, 356):
        draw_eight_spoke_wheel(rd, rx_c, 126, 48, 14, gold_col=nacre, accent_col=(28, 20, 18, 245))
    draw_eight_spoke_wheel(rd, 256, 68, 32, 10, gold_col=gilt, accent_col=nacre)
    rd.ellipse([36, 248, 476, 496], outline=(168, 134, 88, 195), width=8)
    atlas.overlay_hero_art(rb_im, met_val=0.14, rough_val=0.38, bump_strength=3.0, half='top')

    uv_mulberry = atlas.set_slot(0, 'wood.kundal.abysslac', tint=(0.82, 0.44, 0.26), contrast=1.20, rough_bias=-0.20)
    uv_nacre = atlas.set_slot(1, 'hykkousoi/nacre-meander-inlay', tint=(1.12, 1.15, 1.18), metallic=0.35, rough_bias=-0.38)
    uv_gilt = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.24, 1.02, 0.54), metallic=0.94, rough_bias=-0.36)
    uv_strings = atlas.set_slot(3, 'metal.paktong.brushed', tint=(1.18, 1.12, 0.94), metallic=0.90, rough_bias=-0.35)

    # 0.78 m total length along Y: LeftHand grips inlaid hollow neck at [0, 0, 0], pegbox & scroll rise to +0.280 m,
    # double-chambered mulberry & goatskin body + endpin spike extend down to -0.500 m, soundboard facing +X!
    m = SculptMesh()
    # Hollow abalone-inlaid neck (y = -0.10 .. +0.14)
    neck_st = [
        (-0.110, 0.036, 0.034),
        (-0.060, 0.026, 0.026),
        (0.000,  0.022, 0.022),
        (0.085,  0.019, 0.020),
        (0.140,  0.018, 0.019),
    ]
    angs = np.linspace(0.0, 2.0 * math.pi, 16, endpoint=False)
    n_rings = np.zeros((len(neck_st), 16, 3), dtype=float)
    for i, (yv, rz, rx) in enumerate(neck_st):
        for k, a in enumerate(angs):
            # Flat front fretboard at +X, rounded D-back toward -X
            xv = 0.012 if math.sin(a) > 0.15 else rx * math.sin(a)
            n_rings[i, k] = [xv, yv, rz * math.cos(a)]
    add_loft(m, n_rings, uv_nacre, cap0=True, cap1=True)

    # Reflexed pegbox & carved peacock/simurgh scroll finial (+0.135 .. +0.280) + 5 turned tuning pegs + 7 side sympathetic pegs!
    peg_pts = [
        [0.002, 0.135, 0.0],
        [-0.014, 0.185, 0.0],
        [-0.038, 0.235, 0.0],
        [-0.022, 0.268, 0.0],
        [0.008,  0.278, 0.0],
        [0.016,  0.258, 0.0],
    ]
    sweep_curve(m, peg_pts, [0.018, 0.016, 0.014, 0.013, 0.011, 0.007], [0.015, 0.013, 0.012, 0.011, 0.009, 0.006], uv_mulberry, n_sides=10)
    for pi, yp in enumerate((0.155, 0.178, 0.200, 0.220)):
        sgn = 1.0 if pi % 2 == 0 else -1.0
        px = -0.008 - 0.18 * (yp - 0.135)
        add_lathe(m, [px, yp, 0.0], 'z', [(0.0, 0.004), (sgn * 0.032, 0.0035), (sgn * 0.042, 0.0085), (sgn * 0.045, 0.003)],
                  uv_gilt, n_sides=10, cap1=True)
    for sy_i in range(6):
        ys = -0.085 + sy_i * 0.026
        add_lathe(m, [-0.004, ys, 0.022], 'z', [(0.0, 0.0028), (0.018, 0.0025), (0.023, 0.0055)], uv_gilt, n_sides=8, cap1=True)

    # Deep boat-carved mulberry double-chamber resonator body (y = -0.445 .. -0.105, waisted shahtoot silhouette!)
    body_st = [
        (-0.105, 0.042, 0.044),
        (-0.145, 0.072, 0.068),  # Upper mulberry lobe + lateral horn spurs!
        (-0.195, 0.056, 0.062),  # Pinched rabab waist!
        (-0.255, 0.088, 0.078),  # Lower goatskin belly lobe
        (-0.335, 0.098, 0.082),
        (-0.405, 0.078, 0.066),
        (-0.445, 0.036, 0.032),
    ]
    b_rings = np.zeros((len(body_st), 24, 3), dtype=float)
    for i, (yv, wz, dx) in enumerate(body_st):
        for k, a in enumerate(np.linspace(0.0, 2.0 * math.pi, 24, endpoint=False)):
            sa, ca = math.sin(a), math.cos(a)
            # Flat soundboard at x = +0.018, deep boat-keel bowl curving back to -dx!
            xv = 0.018 + 0.003 * sa if sa >= 0.0 else 0.018 + dx * sa * (1.0 + 0.18 * (abs(sa) ** 1.5))
            b_rings[i, k] = [xv, yv, wz * ca]
    add_loft(m, b_rings, uv_mulberry, cap0=True, cap1=True)

    # Goatskin & nacre soundboard face overlay on +X (x = +0.0195)
    sb_rings = np.zeros((len(body_st), 16, 3), dtype=float)
    for i, (yv, wz, _) in enumerate(body_st):
        for k, a in enumerate(np.linspace(0.0, 2.0 * math.pi, 16, endpoint=False)):
            sb_rings[i, k] = [0.0195 + 0.0015 * math.sin(a), yv, (wz - 0.004) * math.cos(a)]
    add_loft(m, sb_rings, PbrAtlas1024.UV_HERO_TOP, cap0=True, cap1=True)

    # Arched walnut bridge at y = -0.345 + gilt tailpiece & endpin spike (-0.445 .. -0.500) + 4 taut strings!
    add_oriented_box(m, [0.025, -0.345, 0.0], [0.010, 0.008, 0.056], uv_mulberry)
    add_lathe(m, [0.002, 0.0, 0.0], 'y', [
        (-0.500, 0.003), (-0.492, 0.010), (-0.478, 0.0065), (-0.442, 0.014),
    ], uv_gilt, n_sides=14, cap0=True, cap1=True)
    for z_st in (-0.015, -0.005, 0.005, 0.015):
        sweep_curve(m, [[0.016, 0.145, z_st * 0.55], [0.030, -0.345, z_st], [0.021, -0.440, z_st * 0.4]],
                    0.0011, 0.0011, uv_strings, n_sides=5)

    entry = {
        'id': 'xan_rabab_lute',
        'label': 'Xanadui Carved Mulberry, Goatskin & Abalone-Nacre Rabab Lute',
        'hand': 'L',
        'kind': 'tool',
        'glb': 'pieces/props/xan_rabab_lute.glb',
        'grip': 'wide',
        'people': 'xanadu',
        'culture_label': 'Xanadu',
        'subset': 'Xanadu Court, Mint & Trade Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return single_node_scene('xan_rabab_lute', m), atlas.encode_blobs(), entry


def build_xan_vizier_decree_seal():
    """#22 xan_vizier_decree_seal (R, fist, upright:[0,1,0]): 0.24 m gold, lapis-lazuli & fire-opal
       8-spoked imperial state seal / mace of the Divan."""
    atlas = PbrAtlas1024()
    # Top Hero: Deep Badakhshan lapis-lazuli & beaten imperial gold shaft inlaid with 8-spoke Divan filigree!
    atlas.set_hero_base('tile.kashi.teal_relief', tint=(0.24, 0.48, 1.35), contrast=1.22, metallic=0.14,
                        rough_bias=-0.34, rough_scale=0.55, repeat_y=2.0, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    im_m = Image.new('L', (512, 512), 36)
    d = ImageDraw.Draw(im)
    md = ImageDraw.Draw(im_m)
    gold = (252, 214, 96, 248)
    opal = (255, 108, 56, 240)
    for yb in (0, 148, 340, 468):
        d.rectangle([0, yb, 512, yb + 44], fill=gold)
        md.rectangle([0, yb, 512, yb + 44], fill=245)
    for xp in range(32, 512, 64):
        draw_eight_spoke_wheel(d, xp, 244, 26, 8, gold_col=gold, accent_col=opal)
        md.ellipse([xp - 26, 218, xp + 26, 270], outline=240, width=5)
    atlas.overlay_hero_art(im, bump_strength=3.6, met_pil=im_m, rough_val=0.22, half='top')

    # Bottom Hero: Deeply intaglio-engraved golden State Seal matrix face on the underside!
    atlas.set_hero_base('armor.lamellar.bronze', tint=(1.30, 1.08, 0.52), contrast=1.15, metallic=0.96,
                        rough_bias=-0.40, rough_scale=0.50, repeat_y=1.0, repeat_x=1.0, half='bot')
    sm_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    sd = ImageDraw.Draw(sm_im)
    recess = (96, 62, 16, 235)
    draw_eight_spoke_wheel(sd, 256, 256, 218, 54, gold_col=recess, accent_col=(252, 218, 104, 245))
    draw_soundgrid_rows(sd, 118, 158, 394, 354, ink_col=recess, n_rows=3, seed=3202)
    atlas.overlay_hero_art(sm_im, met_val=0.94, rough_val=0.24, bump_strength=4.2, half='bot')

    uv_gold = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.32, 1.08, 0.52), metallic=0.96, rough_bias=-0.42)
    uv_fire_opal = atlas.set_slot(1, 'stone.ammolite.opalshell', tint=(1.25, 0.88, 0.72), metallic=0.22, rough_bias=-0.48)

    # 0.24 m H: heavy octagonal intaglio seal foot at y = -0.095 .. -0.055, lapis grip at [-0.055 .. +0.052],
    # 8-flanged gold & fire-opal imperial prism-mace crown up to +0.145 m!
    m = SculptMesh()
    # Octagonal stepped golden seal matrix block at bottom (-0.095 .. -0.052)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.095, 0.036), (-0.088, 0.038), (-0.074, 0.034), (-0.064, 0.024), (-0.052, 0.017),
    ], uv_gold, n_sides=8, cap0=False, phase=math.pi / 8.0)
    add_polar_disc(m, [0.0, -0.095, 0.0], 'y', 0.036, PbrAtlas1024.UV_HERO_BOT, n_seg=8, n_rad=2, flip_normal=True)

    # Lapis-and-gold grip column (-0.052 .. +0.056)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.052, 0.0165), (-0.025, 0.0178, 1.0), (0.000, 0.0185, 1.0), (0.028, 0.0175, 1.0), (0.056, 0.0160),
    ], PbrAtlas1024.UV_HERO_TOP, n_sides=16, flute_amp=0.03, flute_freq=8)
    for yr in (-0.052, 0.054):
        add_torus_ring(m, [0.0, yr, 0.0], 0.0195, 0.0028, 0.0032, uv_gold, axis='y', n_seg=18, n_sides=6)

    # Lapis core sphere + 8 pierced golden sun-wheel flanges + crowning cabochon fire-opal (+0.056 .. +0.145)!
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (0.056, 0.016), (0.068, 0.028), (0.092, 0.034), (0.116, 0.026), (0.126, 0.014),
    ], PbrAtlas1024.UV_HERO_TOP, n_sides=16)
    for k in range(8):
        a = k * math.pi / 4.0
        sx, sz = math.sin(a), math.cos(a)
        fl_pts = [
            [0.018 * sx, 0.062, 0.018 * sz],
            [0.044 * sx, 0.078, 0.044 * sz],
            [0.048 * sx, 0.102, 0.048 * sz],
            [0.020 * sx, 0.124, 0.020 * sz],
        ]
        sweep_curve(m, fl_pts, [0.003, 0.006, 0.006, 0.003], 0.0028, uv_gold, n_sides=6)
    # Fire-opal imperial finial cabochon (+0.124 .. +0.145)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (0.124, 0.016), (0.130, 0.018), (0.140, 0.012), (0.145, 0.003),
    ], uv_fire_opal, n_sides=16, cap1=True)

    entry = {
        'id': 'xan_vizier_decree_seal',
        'label': 'Divan of Xanadu Gold, Lapis & Fire-Opal Imperial Decree Seal',
        'hand': 'R',
        'kind': 'tool',
        'glb': 'pieces/props/xan_vizier_decree_seal.glb',
        'grip': 'fist',
        'upright': [0, 1, 0],
        'people': 'xanadu',
        'culture_label': 'Xanadu',
        'subset': 'Xanadu Court, Mint & Trade Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return single_node_scene('xan_vizier_decree_seal', m), atlas.encode_blobs(), entry


def build_xan_mint_assay_balance():
    """#23 xan_mint_assay_balance (L, fist, upright:[0,1,0], slots:{Slot_Pan_L: gold_bullion_ingot,
       Slot_Pan_R: qud_coin_stack}): 0.36 m precision brass beam-scale with detachable bullion & qud stacks."""
    atlas = PbrAtlas1024()
    # Top Hero: Chased Gihon Mint brass weighing pan & Sultan's Fifth verification stamp!
    atlas.set_hero_base('armor.lamellar.bronze', tint=(1.26, 1.04, 0.54), contrast=1.15, metallic=0.95,
                        rough_bias=-0.36, rough_scale=0.55, repeat_y=1.0, repeat_x=1.0, half='top')
    pan_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    pd = ImageDraw.Draw(pan_im)
    niello = (54, 38, 18, 210)
    draw_eight_spoke_wheel(pd, 256, 256, 188, 42, gold_col=niello, accent_col=(250, 218, 108, 240))
    atlas.overlay_hero_art(pan_im, met_val=0.94, rough_val=0.22, bump_strength=2.8, half='top')

    # Bottom Hero: Gleaming 24k stamped Gihon gold bullion & minted qud coin relief!
    atlas.set_hero_base('armor.lamellar.bronze', tint=(1.38, 1.14, 0.46), contrast=1.18, metallic=0.98,
                        rough_bias=-0.46, rough_scale=0.42, repeat_y=1.0, repeat_x=1.0, half='bot')
    au_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    ad = ImageDraw.Draw(au_im)
    stamp = (164, 112, 18, 230)
    ad.rectangle([36, 36, 476, 476], outline=stamp, width=10)
    draw_eight_spoke_wheel(ad, 256, 256, 148, 36, gold_col=stamp, accent_col=(255, 228, 112, 245))
    atlas.overlay_hero_art(au_im, met_val=0.98, rough_val=0.14, bump_strength=3.6, half='bot')

    uv_brass = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.24, 1.02, 0.54), metallic=0.94, rough_bias=-0.36)
    uv_walnut = atlas.set_slot(1, 'wood.kundal.abysslac', tint=(0.72, 0.42, 0.28), contrast=1.18, rough_bias=-0.14)
    uv_steel = atlas.set_slot(2, 'metal.paktong.brushed', tint=(1.12, 1.15, 1.20), metallic=0.95, rough_bias=-0.38)

    # Held upright (+Y up) by turned walnut-and-brass suspension handle at [0, -0.025..+0.055, 0],
    # pierced plumb-pointer shears & 0.36 mswan-neck beam hanging below at y = -0.068 (z = -0.180 .. +0.180),
    # 3 fine chains per side suspending Ø 0.096 m dished brass pans at y = -0.215!
    m_scale = SculptMesh()
    add_lathe(m_scale, [0.0, 0.0, 0.0], 'y', [
        (-0.024, 0.008), (-0.018, 0.0145), (0.015, 0.0155), (0.046, 0.0140), (0.054, 0.007),
    ], uv_walnut, n_sides=16, cap0=True, cap1=True)
    add_torus_ring(m_scale, [0.0, 0.060, 0.0], 0.011, 0.0024, 0.0024, uv_brass, axis='x', n_seg=14, n_sides=6)
    add_torus_ring(m_scale, [0.0, -0.026, 0.0], 0.009, 0.0022, 0.0022, uv_brass, axis='z', n_seg=14, n_sides=6)

    # Pierced lyre shears & vertical steel plumb-needle from y = -0.028 down to pivot at y = -0.072
    for sx in (-0.008, 0.008):
        sweep_curve(m_scale, [[sx * 0.5, -0.028, 0.0], [sx, -0.050, 0.0], [sx * 0.85, -0.074, 0.0]],
                    0.0026, 0.0022, uv_brass, n_sides=6)
    sweep_curve(m_scale, [[0.0, -0.072, 0.0], [0.0, -0.032, 0.0]], [0.0026, 0.0008], [0.0018, 0.0006], uv_steel, n_sides=6)

    # 0.36 m Swan-neck brass balance beam spanning z = -0.180 .. +0.180 (gentle 2-deg equilibrium poise!)
    beam_pts = [
        [0.0, -0.076, -0.180], [0.0, -0.062, -0.156], [0.0, -0.070, -0.085],
        [0.0, -0.072,  0.000],
        [0.0, -0.070,  0.085], [0.0, -0.062,  0.156], [0.0, -0.076,  0.180],
    ]
    beam_r = [0.0032, 0.0042, 0.0052, 0.0078, 0.0052, 0.0042, 0.0032]
    sweep_curve(m_scale, beam_pts, beam_r, [r * 0.72 for r in beam_r], uv_brass, n_sides=10)
    add_lathe(m_scale, [0.0, -0.072, 0.0], 'x', [(-0.013, 0.004), (0.0, 0.0085), (0.013, 0.004)], uv_steel, n_sides=12, cap0=True, cap1=True)

    # Two permanent Ø 0.096 m (r = 0.048 m) dished brass weighing pans suspended by 3 chains at z = -0.176 (L) & +0.176 (R)!
    pan_y = -0.214
    for sgn in (-1.0, 1.0):
        pz = sgn * 0.176
        add_torus_ring(m_scale, [0.0, -0.080, pz], 0.0060, 0.0016, 0.0016, uv_brass, axis='x', n_seg=12, n_sides=5)
        for k in range(3):
            a = 2.0 * math.pi * k / 3.0 + math.pi / 6.0
            rx_p, rz_p = 0.045 * math.cos(a), pz + 0.045 * math.sin(a)
            sweep_curve(m_scale, [[0.0, -0.084, pz], [rx_p, pan_y + 0.008, rz_p]], 0.0012, 0.0012, uv_brass, n_sides=5)
        add_lathe(m_scale, [0.0, pan_y, pz], 'y', [
            (-0.004, 0.022), (0.000, 0.044), (0.008, 0.0485), (0.009, 0.046), (0.002, 0.036),
        ], uv_brass, n_sides=24, cap0=True)
        add_polar_disc(m_scale, [0.0, pan_y + 0.002, pz], 'y', 0.043, PbrAtlas1024.UV_HERO_TOP, n_seg=24, n_rad=2, camber=-0.003)

    # Child 1: Slot_Pan_L -> gold_bullion_ingot (trapezoidal cast 250-qud Gihon gold bullion bar!)
    m_ingot = SculptMesh()
    ing_st = [
        (0.000, 0.015, 0.032),
        (0.014, 0.011, 0.027),
    ]
    i_rings = np.zeros((2, 8, 3), dtype=float)
    c_angs = [0.35, math.pi - 0.35, math.pi + 0.35, 2 * math.pi - 0.35]
    # Smooth 8-point chamfered trapezoid cross-section
    rect_pts = [(-1, -0.85), (-0.85, -1), (0.85, -1), (1, -0.85), (1, 0.85), (0.85, 1), (-0.85, 1), (-1, 0.85)]
    for i, (yv, hx, hz) in enumerate(ing_st):
        for k, (sx_i, sz_i) in enumerate(rect_pts):
            i_rings[i, k] = [hx * sx_i, yv, hz * sz_i]
    add_loft(m_ingot, i_rings, PbrAtlas1024.UV_HERO_BOT, cap0=True, cap1=True)

    # Child 2: Slot_Pan_R -> qud_coin_stack (3 gleaming stacks of stamped 1g gold qud coins!)
    m_coins = SculptMesh()
    for ox, oz, h_st in ((-0.012, -0.008, 0.022), (0.014, -0.006, 0.016), (0.002, 0.015, 0.012)):
        add_lathe(m_coins, [ox, 0.0, oz], 'y', [
            (0.0, 0.0125), (h_st, 0.0125, 1.0)
        ], PbrAtlas1024.UV_HERO_BOT, n_sides=18, cap0=True, cap1=False, flute_amp=0.03, flute_freq=18)
        add_polar_disc(m_coins, [ox, h_st, oz], 'y', 0.0125, PbrAtlas1024.UV_HERO_BOT, n_seg=18, n_rad=2, camber=0.0006)

    scene = {
        'root_name': 'AssayBalance',
        'root_mesh': m_scale.finalize(),
        'children': [
            {
                'name': 'Slot_Pan_L',
                'mesh': m_ingot.finalize(),
                'translation': [0.0, pan_y + 0.002, -0.176],
                'extras': {'slot': 'pan_l', 'prop_id': 'gold_bullion_ingot'},
                'children': [],
            },
            {
                'name': 'Slot_Pan_R',
                'mesh': m_coins.finalize(),
                'translation': [0.0, pan_y + 0.002, 0.176],
                'extras': {'slot': 'pan_r', 'prop_id': 'qud_coin_stack'},
                'children': [],
            },
        ],
    }
    entry = {
        'id': 'xan_mint_assay_balance',
        'label': 'Gihon Mint Precision Brass Assay Balance with Gold Bullion & Qud Coins',
        'hand': 'L',
        'kind': 'tool',
        'glb': 'pieces/props/xan_mint_assay_balance.glb',
        'grip': 'fist',
        'upright': [0, 1, 0],
        'slots': {
            'Slot_Pan_L': 'gold_bullion_ingot',
            'Slot_Pan_R': 'qud_coin_stack',
        },
        'people': 'xanadu',
        'culture_label': 'Xanadu',
        'subset': 'Xanadu Court, Mint & Trade Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return scene, atlas.encode_blobs(), entry


def build_xan_qud_die_hammer():
    """#24 xan_qud_die_hammer (R, fist): 0.28 m hardened octagonal steel & brass-collared coin-striking
       hammer + engraved qud die punch."""
    atlas = PbrAtlas1024()
    atlas.set_hero_base('xanadu/chahar-aina-damascened', tint=(0.88, 0.92, 0.98), contrast=1.22, metallic=0.94,
                        rough_bias=-0.28, rough_scale=0.62, repeat_y=1.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    gold = (248, 212, 98, 240)
    d.rectangle([0, 36, 512, 74], fill=gold)
    d.rectangle([0, 438, 512, 476], fill=gold)
    draw_eight_spoke_wheel(d, 256, 256, 86, 22, gold_col=gold, accent_col=(52, 58, 68, 240))
    atlas.overlay_hero_art(im, met_val=0.94, rough_val=0.22, bump_strength=3.0, half='top')

    # Bottom Hero: Mirror-hardened engraved qud coin-die stamp face!
    atlas.set_hero_base('metal.paktong.brushed', tint=(1.18, 1.20, 1.24), contrast=1.18, metallic=0.97,
                        rough_bias=-0.46, rough_scale=0.38, repeat_y=1.0, repeat_x=1.0, half='bot')
    die_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    dd = ImageDraw.Draw(die_im)
    inc = (42, 46, 54, 235)
    draw_eight_spoke_wheel(dd, 256, 256, 196, 44, gold_col=inc, accent_col=(214, 184, 92, 235))
    atlas.overlay_hero_art(die_im, met_val=0.96, rough_val=0.14, bump_strength=4.0, half='bot')

    uv_walnut = atlas.set_slot(0, 'wood.kundal.abysslac', tint=(0.76, 0.46, 0.30), contrast=1.18, rough_bias=-0.16)
    uv_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.26, 1.04, 0.54), metallic=0.95, rough_bias=-0.36)

    # 0.28 m total length along Y: y = -0.090 .. +0.190; hammer head at y = +0.156 spanning z = -0.068 .. +0.072!
    m = SculptMesh()
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.090, 0.008), (-0.082, 0.0185), (-0.068, 0.0145), (-0.025, 0.0168, 1.0),
        (0.015, 0.0160, 1.0), (0.095, 0.0138), (0.128, 0.0165), (0.186, 0.0145), (0.190, 0.0120),
    ], uv_walnut, n_sides=16, cap0=True, cap1=True, flute_amp=0.04, flute_freq=8)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [(-0.088, 0.016), (-0.076, 0.019), (-0.068, 0.015)], uv_brass, n_sides=16)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [(0.118, 0.0155), (0.132, 0.0195), (0.182, 0.0190), (0.188, 0.0165)], uv_brass, n_sides=16)

    # Octagonal damascened steel striking head along Z at y = +0.156:
    # +Z = heavy octagonal striking poll (+0.072), -Z = tapered removable brass-collared qud coin-die punch (-0.068)!
    add_lathe(m, [0.0, 0.156, 0.0], 'z', [
        (-0.036, 0.023), (-0.022, 0.027), (0.022, 0.028), (0.064, 0.026), (0.072, 0.023),
    ], PbrAtlas1024.UV_HERO_TOP, n_sides=8, cap1=True, phase=math.pi / 8.0)
    add_torus_ring(m, [0.0, 0.156, -0.034], 0.0235, 0.0030, 0.0035, uv_brass, axis='z', n_seg=18, n_sides=6)
    # Removable cylindrical qud coin-die punch (-0.068 .. -0.034) with engraved die face at -0.068!
    add_lathe(m, [0.0, 0.156, 0.0], 'z', [
        (-0.068, 0.0155), (-0.052, 0.0175), (-0.034, 0.0215),
    ], PbrAtlas1024.UV_HERO_BOT, n_sides=20)
    add_polar_disc(m, [0.0, 0.156, -0.068], 'z', 0.0155, PbrAtlas1024.UV_HERO_BOT, n_seg=20, n_rad=2, flip_normal=True)

    entry = {
        'id': 'xan_qud_die_hammer',
        'label': 'Gihon Mint Damascened Octagonal Coin-Striking Hammer & Qud Die',
        'hand': 'R',
        'kind': 'tool',
        'glb': 'pieces/props/xan_qud_die_hammer.glb',
        'grip': 'fist',
        'people': 'xanadu',
        'culture_label': 'Xanadu',
        'subset': 'Xanadu Court, Mint & Trade Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return single_node_scene('xan_qud_die_hammer', m), atlas.encode_blobs(), entry


def build_xan_batea_gold_pan():
    """#25 xan_batea_gold_pan (L, wide, upright:[0,1,0], slots:{Slot_Contents_0: placer_gold_paydirt}):
       Ø 0.44 m shallow conical hammered-copper/hardwood washing pan with wet quartz gravel & gold dust."""
    atlas = PbrAtlas1024()
    # Top Hero: Concentric hammered-copper gold-trapping riffles inside the conical batea pan!
    atlas.set_hero_base('dalab/cahokia-copper-repousse', tint=(1.15, 0.68, 0.46), contrast=1.20, metallic=0.90,
                        rough_bias=-0.26, rough_scale=0.64, repeat_y=1.5, repeat_x=1.5, half='top')
    pan_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    pd = ImageDraw.Draw(pan_im)
    patina = (68, 36, 22, 195)
    bright_cu = (242, 168, 118, 200)
    for rc in (232, 196, 158, 118, 76, 38):
        pd.ellipse([256 - rc, 256 - rc, 256 + rc, 256 + rc], outline=patina, width=4)
        pd.ellipse([256 - rc + 4, 256 - rc + 4, 256 + rc - 4, 256 + rc - 4], outline=bright_cu, width=2)
    atlas.overlay_hero_art(pan_im, met_val=0.88, rough_val=0.28, bump_strength=3.6, half='top')

    # Bottom Hero: Wet black magnetite paydirt, crushed white Kold-Lod quartz & gleaming 24k placer gold crescent!
    atlas.set_hero_base('stone.obsidian.pancake_flaked', tint=(0.48, 0.48, 0.52), contrast=1.22, metallic=0.10,
                        rough_bias=-0.38, rough_scale=0.48, repeat_y=2.0, repeat_x=2.0, half='bot')
    pay_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    pay_m = Image.new('L', (512, 512), 25)
    pay_r = Image.new('L', (512, 512), 48)
    pyd = ImageDraw.Draw(pay_im)
    pmd = ImageDraw.Draw(pay_m)
    prd = ImageDraw.Draw(pay_r)
    rng = np.random.default_rng(3505)
    # Wet water sheen & white quartz pebbles
    pyd.ellipse([24, 24, 488, 488], fill=(32, 36, 42, 185))
    for _ in range(75):
        ang = float(rng.uniform(0, 2 * math.pi))
        rad = float(rng.uniform(16, 210))
        qx, qy = int(256 + rad * math.cos(ang)), int(256 + rad * math.sin(ang))
        qr = int(rng.integers(4, 11))
        col = (232, 228, 218, 225) if rng.random() < 0.55 else (82, 76, 70, 215)
        pyd.ellipse([qx - qr, qy - qr, qx + qr, qy + qr], fill=col)
    # Gleaming 24k placer gold crescent tail & coarse nuggets!
    for k in range(58):
        ang = -0.65 * math.pi + 1.15 * math.pi * (k / 58.0) + float(rng.normal(0, 0.08))
        rad = float(rng.uniform(118, 198))
        gx, gy = int(256 + rad * math.cos(ang)), int(256 + rad * math.sin(ang))
        gr = int(rng.integers(4, 12))
        pyd.ellipse([gx - gr, gy - gr, gx + gr, gy + gr], fill=(255, 214, 58, 250), outline=(188, 134, 18, 230))
        pmd.ellipse([gx - gr, gy - gr, gx + gr, gy + gr], fill=250)
        prd.ellipse([gx - gr, gy - gr, gx + gr, gy + gr], fill=22)
    atlas.overlay_hero_art(pay_im, bump_strength=3.8, met_pil=pay_m, rough_pil=pay_r, half='bot')

    uv_hardwood = atlas.set_slot(0, 'wood.kundal.abysslac', tint=(0.64, 0.38, 0.24), contrast=1.20, rough_bias=-0.16)
    uv_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.22, 1.00, 0.52), metallic=0.94, rough_bias=-0.34)
    uv_gold = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.40, 1.16, 0.44), metallic=0.98, rough_bias=-0.48)

    # Ø 0.44 m (r = 0.220 m) shallow conical batea: LeftHand wide-grips the rolled hardwood/brass rim at [0, 0, 0],
    # pan center at cx = +0.215, y = -0.082 (conical vortex apex) .. +0.012 (rim)!
    cx = 0.215
    m_pan = SculptMesh()
    # Outer turned dark-hardwood conical hull
    add_lathe(m_pan, [cx, 0.0, 0.0], 'y', [
        (-0.084, 0.018), (-0.072, 0.056), (-0.042, 0.132), (-0.010, 0.205),
        (0.008,  0.220), (0.014, 0.218), (0.012, 0.206),
    ], uv_hardwood, n_sides=36, cap0=True)
    # Inner hammered-copper riffled conical washing bowl (exposed when Slot_Contents_0 hides!)
    add_lathe(m_pan, [cx, 0.0, 0.0], 'y', [
        (0.012,  0.206), (-0.012, 0.186), (-0.038, 0.122), (-0.064, 0.054), (-0.076, 0.012),
    ], PbrAtlas1024.UV_HERO_TOP, n_sides=36, cap1=True, flip=True)
    # Riveted brass rim reinforcement & twin side grip ears
    add_torus_ring(m_pan, [cx, 0.011, 0.0], 0.214, 0.0065, 0.0055, uv_brass, axis='y', n_seg=36, n_sides=8)
    for sx_ear in (-0.218, 0.218):
        add_torus_ring(m_pan, [cx + sx_ear, 0.008, 0.0], 0.018, 0.0040, 0.0040, uv_brass, axis='z', n_seg=14, n_sides=6)

    # Child Node Slot_Contents_0: Wet placer quartz gravel, black magnetite & 3D gleaming gold nuggets!
    m_pay = SculptMesh()
    add_polar_disc(m_pay, [0.0, 0.0, 0.0], 'y', 0.118, PbrAtlas1024.UV_HERO_BOT, n_seg=32, n_rad=4, camber=-0.016)
    for ng_x, ng_y, ng_z, ng_r in (
        (-0.068, -0.004, -0.028, 0.0085),
        (-0.074, -0.003,  0.014, 0.0070),
        (-0.052, -0.006,  0.046, 0.0065),
        (-0.028, -0.009, -0.058, 0.0060),
    ):
        add_sphere(m_pay, [ng_x, ng_y, ng_z], [ng_r * 1.2, ng_r * 0.65, ng_r], uv_gold, n_lat=6, n_lon=10)

    scene = {
        'root_name': 'BateaPan',
        'root_mesh': m_pan.finalize(),
        'children': [
            {
                'name': 'Slot_Contents_0',
                'mesh': m_pay.finalize(),
                'translation': [cx, -0.038, 0.0],
                'extras': {'slot': 'contents_0', 'prop_id': 'placer_gold_paydirt'},
                'children': [],
            }
        ],
    }
    entry = {
        'id': 'xan_batea_gold_pan',
        'label': 'Kold-Lod & Golden Tears Conical Copper-Hardwood Batea Gold Pan',
        'hand': 'L',
        'kind': 'tool',
        'glb': 'pieces/props/xan_batea_gold_pan.glb',
        'grip': 'wide',
        'upright': [0, 1, 0],
        'carry': [-0.14, 0.02, 0.28],
        'slots': {'Slot_Contents_0': 'placer_gold_paydirt'},
        'people': 'xanadu',
        'culture_label': 'Xanadu',
        'subset': 'Xanadu Court, Mint & Trade Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return scene, atlas.encode_blobs(), entry


def build_glazier_potch_wire_saw():
    """#26 glazier_potch_wire_saw (R, fist): 0.32 m wet-abrasive Mara copper & birch bow-saw."""
    atlas = PbrAtlas1024()
    atlas.set_hero_base('wood.beam', tint=(0.96, 0.72, 0.48), contrast=1.16, metallic=0.0,
                        rough_bias=-0.08, rough_scale=0.80, repeat_y=2.0, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    copper = (218, 128, 78, 240)
    teal_mark = (36, 158, 168, 235)
    d.rectangle([0, 48, 512, 86], fill=copper)
    d.rectangle([0, 426, 512, 464], fill=copper)
    for xp in range(42, 512, 84):
        d.polygon([(xp, 180), (xp + 20, 256), (xp, 332), (xp - 20, 256)], fill=teal_mark, outline=copper, width=3)
    atlas.overlay_hero_art(im, met_val=0.45, rough_val=0.35, bump_strength=2.6, half='top')

    uv_copper = atlas.set_slot(0, 'dalab/cahokia-copper-repousse', tint=(1.18, 0.72, 0.48), metallic=0.92, rough_bias=-0.28)
    uv_wire = atlas.set_slot(1, 'dalab/cahokia-copper-repousse', tint=(0.86, 0.62, 0.48), metallic=0.88, rough_bias=0.08)
    uv_rope = atlas.set_slot(2, 'fibre.rope', tint=(0.88, 0.74, 0.54), contrast=1.20, rough_bias=0.12)
    uv_leather = atlas.set_slot(3, 'leather.polished', tint=(0.48, 0.28, 0.20), rough_bias=-0.05)

    # 0.32 m total length along Y: turned handle y = -0.075 .. +0.045, bow-saw frame y = +0.025 .. +0.245!
    # Cutting wire runs along +Y on the fingers' side (+Z = +0.054), stretcher & twisted cord turnbuckle on -Z (-0.046)!
    m = SculptMesh()
    # Lower cheek & grip handle (-0.075 .. +0.035) extending into lower bow arm (z = -0.048 .. +0.056 at y = +0.035)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.075, 0.007), (-0.068, 0.0165), (-0.048, 0.0135), (-0.010, 0.0162), (0.028, 0.0145), (0.038, 0.0135),
    ], PbrAtlas1024.UV_HERO_TOP, n_sides=16, cap0=True, cap1=True)
    add_torus_ring(m, [0.0, -0.066, 0.0], 0.0162, 0.0022, 0.0028, uv_copper, axis='y', n_seg=16, n_sides=6)

    # Lower & upper carved bow cheeks at y = +0.036 and y = +0.236 spanning z = -0.052 .. +0.058
    for yc in (0.036, 0.236):
        cheek_pts = [
            [0.0, yc - 0.006, -0.054],
            [0.0, yc,         -0.022],
            [0.0, yc + 0.004,  0.022],
            [0.0, yc - 0.004,  0.058],
        ]
        sweep_curve(m, cheek_pts, [0.0075, 0.0105, 0.0105, 0.0075], [0.0065, 0.0085, 0.0085, 0.0065],
                    PbrAtlas1024.UV_HERO_TOP, n_sides=10)
        # Copper wire-clamp wingnuts at +Z tips
        add_lathe(m, [0.0, yc - 0.004, 0.058], 'z', [(-0.006, 0.008), (0.008, 0.008), (0.012, 0.004)],
                  uv_copper, n_sides=12, cap0=True, cap1=True)

    # Central wooden stretcher spine along Y at z = -0.004 (y = +0.036 .. +0.236) + copper mortise collars
    add_lathe(m, [0.0, 0.0, -0.004], 'y', [
        (0.036, 0.011), (0.085, 0.0125), (0.136, 0.0135), (0.185, 0.0125), (0.236, 0.011),
    ], PbrAtlas1024.UV_HERO_TOP, n_sides=14)
    for ym in (0.042, 0.230):
        add_torus_ring(m, [0.0, ym, -0.004], 0.0122, 0.0022, 0.0030, uv_copper, axis='y', n_seg=14, n_sides=6)

    # Twisted hemp tension cord at z = -0.050 + wooden toggle windlass stick braced against central stretcher!
    sweep_curve(m, [[0.0, 0.030, -0.050], [0.0, 0.136, -0.046], [0.0, 0.242, -0.050]],
                0.0045, 0.0045, uv_rope, n_sides=8, flute_amp=0.14, flute_freq=4, twist_deg=np.linspace(0, 540, 3))
    sweep_curve(m, [[0.0, 0.136, -0.054], [0.0, 0.126, -0.008]], [0.0055, 0.0040], [0.0040, 0.0035], uv_copper, n_sides=8)

    # Taut emery-coated twisted copper potch-cutting wire along +Z (+0.058, y = +0.032 .. +0.232) + wet-slurry drip pouch!
    sweep_curve(m, [[0.0, 0.032, 0.058], [0.0, 0.132, 0.058], [0.0, 0.232, 0.058]],
                0.0020, 0.0020, uv_wire, n_sides=8)
    # Tiny leather wet-abrasive emery drip bulb hanging near upper cheek (prevents prism-lung!)
    add_lathe(m, [0.0, 0.214, 0.034], 'y', [
        (-0.022, 0.003), (-0.012, 0.012), (0.004, 0.014), (0.014, 0.006),
    ], uv_leather, n_sides=12, cap0=True, cap1=True)

    entry = {
        'id': 'glazier_potch_wire_saw',
        'label': 'Laitwal Mara Wet-Abrasive Copper & Birch Potch-Opal Wire Saw',
        'hand': 'R',
        'kind': 'tool',
        'glb': 'pieces/props/glazier_potch_wire_saw.glb',
        'grip': 'fist',
        'people': 'glaziers',
        'culture_label': 'Laitwal Glaziers',
        'subset': 'Mara Glassguild & Ritual Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return single_node_scene('glazier_potch_wire_saw', m), atlas.encode_blobs(), entry


def build_moonglass_pane():
    """#27 moonglass_pane (L, flat, upright:[1,0,0]): 0.24 x 0.18 m milky-iridescent bevel-cut
       potch-opal lamp pane in leaded copper-brass came frame."""
    atlas = PbrAtlas1024()
    # Top Hero: Milky-opalescent bevel-cut potch-opal & moonglass geometric quarry lights with central fire-opal star!
    atlas.set_hero_base('xanadu/moonglass-opal', tint=(1.04, 1.08, 1.15), contrast=1.18, metallic=0.14,
                        rough_bias=-0.50, rough_scale=0.36, repeat_y=1.0, repeat_x=1.0, half='top')
    mg_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    mg_m = Image.new('L', (512, 512), 32)
    md = ImageDraw.Draw(mg_im)
    mm = ImageDraw.Draw(mg_m)
    came = (176, 128, 72, 245)
    opal_hi = (224, 248, 255, 195)
    fire_c = (118, 244, 218, 215)
    # Leaded copper-brass diamond lattice cames + central 8-spoke Prismarchy lantern rondel!
    for k in (-256, 0, 256):
        md.line([(0, 256 + k), (512, k)], fill=came, width=8)
        md.line([(0, 256 - k), (512, 512 - k)], fill=came, width=8)
        mm.line([(0, 256 + k), (512, k)], fill=235, width=8)
        mm.line([(0, 256 - k), (512, 512 - k)], fill=235, width=8)
    md.ellipse([136, 136, 376, 376], fill=opal_hi, outline=came, width=10)
    mm.ellipse([136, 136, 376, 376], outline=240, width=10)
    draw_eight_spoke_wheel(md, 256, 256, 98, 28, gold_col=came, accent_col=fire_c)
    atlas.overlay_hero_art(mg_im, bump_strength=3.2, met_pil=mg_m, rough_val=0.12, half='top')

    emissive = np.zeros((1024, 1024, 3), dtype=np.float32)
    emissive[0:512, :512] = atlas.alb[0:512, :512] * np.array([0.16, 0.22, 0.28], dtype=np.float32)

    uv_copper = atlas.set_slot(0, 'dalab/cahokia-copper-repousse', tint=(1.18, 0.76, 0.50), metallic=0.92, rough_bias=-0.30)
    uv_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.24, 1.02, 0.54), metallic=0.94, rough_bias=-0.36)

    # Rests on open LeftHand palm (+X up): 0.24 m along Z (-0.12..+0.12), 0.18 m across Y (-0.09..+0.09), 0.016 m thick!
    m = SculptMesh()
    # Chamfered octagonal/arched-corner copper-brass lantern sash frame
    hz, hy = 0.120, 0.090
    border = 0.011
    # Translucent bevel-cut potch-opal slab (+X and -X faces both mapped to Hero Top so both sides gleam!)
    add_oriented_box(m, [0.010, 0.0, 0.0], [0.008, 2 * (hy - border * 0.6), 2 * (hz - border * 0.6)],
                     {'default': uv_copper, '+x': PbrAtlas1024.UV_HERO_TOP, '-x': PbrAtlas1024.UV_HERO_TOP}, subdiv=4)
    # Raised domed central opal bullseye boss on +X & -X
    add_polar_disc(m, [0.0145, 0.0, 0.0], 'x', 0.042, PbrAtlas1024.UV_HERO_TOP, n_seg=24, n_rad=3, camber=0.005)
    add_polar_disc(m, [0.0055, 0.0, 0.0], 'x', 0.042, PbrAtlas1024.UV_HERO_TOP, n_seg=24, n_rad=3, camber=0.005, flip_normal=True)
    # Heavy perimeter copper-brass channel sash rails + corner brackets + hanging lugs
    add_oriented_box(m, [0.010,  hy - 0.5 * border, 0.0], [0.014, border, 2 * hz], uv_copper, subdiv=2)
    add_oriented_box(m, [0.010, -hy + 0.5 * border, 0.0], [0.014, border, 2 * hz], uv_copper, subdiv=2)
    add_oriented_box(m, [0.010, 0.0,  hz - 0.5 * border], [0.014, 2 * hy, border], uv_copper, subdiv=2)
    add_oriented_box(m, [0.010, 0.0, -hz + 0.5 * border], [0.014, 2 * hy, border], uv_copper, subdiv=2)
    for sy in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            add_oriented_box(m, [0.010, sy * (hy - 0.012), sz * (hz - 0.012)], [0.016, 0.024, 0.024], uv_brass)
    for sy in (-0.052, 0.052):
        add_torus_ring(m, [0.010, sy, hz + 0.005], 0.0075, 0.0020, 0.0020, uv_brass, axis='x', n_seg=12, n_sides=5)

    entry = {
        'id': 'moonglass_pane',
        'label': 'Laitwal Bevel-Cut Milky Potch-Opal & Copper-Came Moonglass Pane',
        'hand': 'L',
        'kind': 'tool',
        'glb': 'pieces/props/moonglass_pane.glb',
        'grip': 'flat',
        'upright': [1, 0, 0],
        'people': 'glaziers',
        'culture_label': 'Laitwal Glaziers',
        'subset': 'Mara Glassguild & Ritual Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return single_node_scene('moonglass_pane', m), atlas.encode_blobs(emissive_arr=emissive), entry


def build_twins_glyptodont_goad():
    """#28 twins_glyptodont_goad (R, wide, support:[0,0.22,0,0,0.58,0]): 1.35 m basalt-and-bronze
       carapace hook-goad (Brotherhood of Two Horns & Twins Crossing)."""
    atlas = PbrAtlas1024()
    atlas.set_hero_base('xanadu/two-horns-brocade', tint=(1.08, 0.96, 0.88), contrast=1.18, metallic=0.15,
                        rough_bias=-0.10, rough_scale=0.80, repeat_y=2.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    bronze = (218, 174, 82, 240)
    d.rectangle([0, 0, 512, 48], fill=bronze)
    d.rectangle([0, 464, 512, 512], fill=bronze)
    atlas.overlay_hero_art(im, met_val=0.80, rough_val=0.30, bump_strength=2.8, half='top')

    uv_ash = atlas.set_slot(0, 'wood.totem.adzed', tint=(0.78, 0.56, 0.38), contrast=1.18, rough_bias=-0.08)
    uv_basalt = atlas.set_slot(1, 'stone.obsidian.pancake_flaked', tint=(0.42, 0.44, 0.48), contrast=1.22, rough_bias=0.05)
    uv_bronze = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.18, 0.94, 0.48), metallic=0.93, rough_bias=-0.32)

    # 1.35 m total length along Y: y = -0.450 .. +0.900!
    m = SculptMesh()
    # Heavy mountain-ash haft (-0.420 .. +0.720) with Two-Horns brocade grip sleeve around [-0.08 .. +0.16]
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.420, 0.0155), (-0.090, 0.0168), (0.170, 0.0168), (0.580, 0.0160), (0.725, 0.0180),
    ], uv_ash, n_sides=16)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.085, 0.0172), (-0.080, 0.0185), (0.160, 0.0185), (0.165, 0.0172),
    ], PbrAtlas1024.UV_HERO_TOP, n_sides=18)

    # Faceted Twins-basalt butt ferrule (-0.450 .. -0.415) & upper basalt acoustic tapping ring (+0.665 .. +0.715)
    # (Drovers tap glyptodont osteoderm scutes with the dense basalt collar to steer left/right!)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.450, 0.008), (-0.442, 0.022), (-0.422, 0.023), (-0.414, 0.0165),
    ], uv_basalt, n_sides=8, cap0=True)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (0.660, 0.017), (0.672, 0.028), (0.702, 0.028), (0.714, 0.019),
    ], uv_basalt, n_sides=8)

    # Cast-bronze Two-Horns socket (+0.714 .. +0.815), blunt osteoderm prod (+0.900), & curved carapace-rim hook (+Z)!
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (0.712, 0.019), (0.724, 0.023, 1.0), (0.795, 0.021, 1.0), (0.835, 0.015),
        (0.885, 0.0085), (0.900, 0.005),
    ], uv_bronze, n_sides=16, cap1=True, flute_amp=0.04, flute_freq=8)
    # Primary forward carapace-scute hook curving toward +Z & secondary small twin-horn spur toward -Z!
    hook_f = [
        [0.0, 0.775, 0.014],
        [0.0, 0.808, 0.056],
        [0.0, 0.822, 0.098],
        [0.0, 0.798, 0.124],
        [0.0, 0.764, 0.114],
        [0.0, 0.748, 0.092],
    ]
    sweep_curve(m, hook_f, [0.014, 0.012, 0.010, 0.008, 0.006, 0.0035],
                [0.010, 0.009, 0.008, 0.007, 0.005, 0.0030], uv_bronze, n_sides=10)
    spur_b = [[0.0, 0.770, -0.014], [0.0, 0.796, -0.048], [0.0, 0.824, -0.062]]
    sweep_curve(m, spur_b, [0.011, 0.008, 0.0035], [0.008, 0.006, 0.0030], uv_bronze, n_sides=8)
    # Two jingling bronze Sinter-Gate pass rings on lower socket lug
    add_torus_ring(m, [0.0, 0.735, -0.024], 0.014, 0.0026, 0.0026, uv_bronze, axis='x', n_seg=14, n_sides=6)
    add_torus_ring(m, [0.0, 0.718, -0.028], 0.014, 0.0026, 0.0026, uv_bronze, axis='z', n_seg=14, n_sides=6)

    entry = {
        'id': 'twins_glyptodont_goad',
        'label': 'Brotherhood of Two Horns Basalt-and-Bronze Glyptodont Carapace Goad',
        'hand': 'R',
        'kind': 'tool',
        'glb': 'pieces/props/twins_glyptodont_goad.glb',
        'grip': 'wide',
        'support': [0.0, 0.22, 0.0, 0.0, 0.58, 0.0],
        'people': 'catch_twins_caravaneers',
        'culture_label': 'Caravaneers of the Catch & The Twins',
        'subset': 'Twins Crossing & Caravan Trade Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return single_node_scene('twins_glyptodont_goad', m), atlas.encode_blobs(), entry


def build_split_tally_stick():
    """#29 split_tally_stick (L, fist): 0.30 m notched 4%-bond wooden tally split at Sinter-Gate."""
    atlas = PbrAtlas1024()
    # Top Hero: Seasoned hazel/walnut bark-and-planed stock face inscribed with 4%-bond Sinter-Gate ink script & red stamp!
    atlas.set_hero_base('wood.beam', tint=(0.88, 0.62, 0.38), contrast=1.18, metallic=0.0,
                        rough_bias=-0.06, rough_scale=0.82, repeat_y=2.5, repeat_x=1.2, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    ink = (28, 22, 18, 235)
    verm = (204, 38, 30, 235)
    # Transverse dark V-notch shadows + Tocharian 4%-bond contract glyphs + Sinter-Gate split vermilion seal!
    for yn in (96, 134, 172, 228, 258, 312, 342, 372, 418):
        w_n = 12 if yn in (96, 228, 418) else 7
        d.rectangle([0, yn - w_n, 512, yn + w_n], fill=(54, 32, 16, 225))
    draw_soundgrid_rows(d, 48, 36, 464, 476, ink_col=ink, n_rows=4, seed=3909)
    # Half-split vermilion stamp on the right edge (matched against the Shrine of the Split Horn foil!)
    d.arc([392, 196, 560, 364], 90, 270, fill=verm, width=10)
    d.arc([416, 220, 536, 340], 90, 270, fill=verm, width=5)
    atlas.overlay_hero_art(im, met_val=0.0, rough_val=0.62, bump_strength=3.6, half='top')

    uv_pale_split = atlas.set_slot(0, 'wood.beam', tint=(1.18, 1.02, 0.76), contrast=1.22, rough_bias=0.08)
    uv_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.22, 1.00, 0.52), metallic=0.93, rough_bias=-0.32)
    uv_crimson = atlas.set_slot(2, 'shumari/urushi-crimson-lamellar', tint=(1.20, 0.22, 0.18), rough_bias=-0.10)

    # 0.30 m total length along Y: full-thickness grip stock y = -0.115 .. +0.025, stepped half-split blade y = +0.025 .. +0.185!
    m = SculptMesh()
    # Full stock handle (-0.115 .. +0.025, 0.028 x 0.034 m cross-section)
    add_oriented_box(m, [0.0, -0.045, 0.0], [0.026, 0.140, 0.034],
                     {'default': PbrAtlas1024.UV_HERO_TOP, '+x': PbrAtlas1024.UV_HERO_TOP}, subdiv=2)
    add_oriented_box(m, [0.0, -0.110, 0.0], [0.028, 0.014, 0.036], uv_brass)
    add_torus_ring(m, [0.0, -0.122, 0.0], 0.011, 0.0024, 0.0024, uv_brass, axis='x', n_seg=14, n_sides=6)
    # Braided crimson wax-sealed lanyard loop at butt
    sweep_curve(m, [[0.0, -0.128, 0.0], [0.008, -0.152, -0.012], [-0.006, -0.164, 0.008], [0.0, -0.128, 0.0]],
                0.0026, 0.0026, uv_crimson, n_sides=6)
    add_lathe(m, [0.004, -0.148, -0.004], 'x', [(-0.003, 0.010), (0.003, 0.010)], uv_crimson, n_sides=12, cap0=True, cap1=True)

    # Stepped half-split tally blade (+0.025 .. +0.185) with physical 3D V-notches carved across the +Z edge & split grain on -Z!
    ys_t = np.linspace(0.025, 0.185, 25)
    notch_ys = (0.048, 0.068, 0.088, 0.118, 0.136, 0.158, 0.172)
    angs = np.linspace(0.0, 2.0 * math.pi, 12, endpoint=False)
    t_rings = np.zeros((len(ys_t), 12, 3), dtype=float)
    for i, yv in enumerate(ys_t):
        # Compute V-notch indentation along +Z edge!
        notch = 0.0
        for ny in notch_ys:
            d_n = abs(yv - ny)
            if d_n < 0.0065:
                notch = max(notch, 0.0055 * (1.0 - d_n / 0.0065))
        # Wavy natural riven wood-split face at z_min ~ 0.001
        split_wave = 0.0018 * math.sin(38.0 * yv)
        z_lo = -0.001 + split_wave
        z_hi = 0.017 - notch
        for k, a in enumerate(angs):
            sx_t = 0.013 * np.sign(math.sin(a)) * (abs(math.sin(a)) ** 0.45)
            zc_t = 0.5 * (z_lo + z_hi) + 0.5 * (z_hi - z_lo) * np.sign(math.cos(a)) * (abs(math.cos(a)) ** 0.45)
            t_rings[i, k] = [sx_t, yv, zc_t]
    add_loft(m, t_rings, PbrAtlas1024.UV_HERO_TOP, cap0=True, cap1=True)
    # Pale riven inner wood face strip along z_lo
    add_oriented_box(m, [0.0, 0.105, 0.001], [0.023, 0.156, 0.003], uv_pale_split, subdiv=3)

    entry = {
        'id': 'split_tally_stick',
        'label': 'Sinter-Gate Notched 4%-Bond Split Wooden Tally Stick',
        'hand': 'L',
        'kind': 'tool',
        'glb': 'pieces/props/split_tally_stick.glb',
        'grip': 'fist',
        'people': 'catch_twins_caravaneers',
        'culture_label': 'Caravaneers of the Catch & The Twins',
        'subset': 'Twins Crossing & Caravan Trade Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return single_node_scene('split_tally_stick', m), atlas.encode_blobs(), entry


def build_viridian_tea_tray():
    """#30 viridian_tea_tray (L, flat, upright:[0,1,0], carry:[-0.14,0.02,0.28],
       slots:{Slot_Pot_0: celadon_teapot, Slot_Cup_0: celadon_tea_bowl, Slot_Cup_1: celadon_tea_bowl}):
       Ø 0.36 m green-and-gold lacquered 8-petal lotus tray with detachable celadon teapot & 2 tea bowls."""
    atlas = PbrAtlas1024()
    # Top Hero: Deep Viridian emerald urushi lacquer tray bed inlaid with 8-petal golden lotus & tea-leaf scrolls!
    atlas.set_hero_base('roof.tile.zsolnay.teal', tint=(0.36, 0.86, 0.54), contrast=1.18, metallic=0.08,
                        rough_bias=-0.42, rough_scale=0.45, repeat_y=1.0, repeat_x=1.0, half='top')
    tr_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    td = ImageDraw.Draw(tr_im)
    gold = (248, 212, 98, 240)
    jade_dk = (14, 58, 36, 220)
    for rc in (236, 218, 156, 68):
        td.ellipse([256 - rc, 256 - rc, 256 + rc, 256 + rc], outline=gold, width=4)
    draw_eight_spoke_wheel(td, 256, 256, 154, 34, gold_col=gold, accent_col=jade_dk)
    atlas.overlay_hero_art(tr_im, met_val=0.82, rough_val=0.18, bump_strength=2.8, half='top')

    # Bottom Hero: Misty-green crackle-glazed Viridian celadon ceramic with golden kintsugi/rim accent!
    atlas.set_hero_base('roof.tile.zsolnay.fine', tint=(0.76, 1.04, 0.86), contrast=0.92, metallic=0.04,
                        rough_bias=-0.46, rough_scale=0.38, repeat_y=1.5, repeat_x=1.5, half='bot')
    cel_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    cd = ImageDraw.Draw(cel_im)
    rng = np.random.default_rng(4010)
    # Subtle ice-crackle celadon glaze network
    for _ in range(55):
        x0, y0 = int(rng.integers(16, 496)), int(rng.integers(16, 496))
        a = float(rng.uniform(0, 2 * math.pi))
        ln = float(rng.uniform(28, 72))
        cd.line([(x0, y0), (x0 + ln * math.cos(a), y0 + ln * math.sin(a))], fill=(112, 148, 126, 135), width=2)
    cd.rectangle([0, 0, 512, 24], fill=gold)
    atlas.overlay_hero_art(cel_im, met_val=0.12, rough_val=0.14, bump_strength=1.6, half='bot')

    uv_gold = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.28, 1.06, 0.52), metallic=0.95, rough_bias=-0.38)
    uv_lacquer_dk = atlas.set_slot(1, 'wood.kundal.abysslac', tint=(0.24, 0.48, 0.32), rough_bias=-0.30)
    uv_tea_liq = atlas.set_slot(2, 'roof.tile.zsolnay.teal', tint=(0.52, 1.08, 0.56), rough_bias=-0.52)
    uv_bamboo = atlas.set_slot(3, 'wood.beam', tint=(1.08, 0.88, 0.52), rough_bias=-0.10)

    # Ø 0.36 m (r = 0.180 m) 8-lobed Viridian lotus tray horizontal in XZ (+Y up!), centered at cx = +0.165
    # so LeftHand open palm supports the left/outer underside & carved gilt rim handle cleanly!
    cx = 0.165
    m_tray = SculptMesh()
    add_polar_disc(m_tray, [cx, 0.0, 0.0], 'y', 0.152, uv_lacquer_dk, n_seg=32, n_rad=2, flip_normal=True)
    add_lathe(m_tray, [cx, 0.0, 0.0], 'y', [
        (0.000, 0.152, 0.2), (0.005, 0.168, 0.5), (0.022, 0.180, 1.0),
        (0.026, 0.178, 1.0), (0.024, 0.169, 0.8), (0.008, 0.156, 0.2),
    ], uv_lacquer_dk, n_sides=32, flute_amp=0.032, flute_freq=8)
    add_torus_ring(m_tray, [cx, 0.025, 0.0], 0.175, 0.0032, 0.0028, uv_gold, axis='y', n_seg=32, n_sides=6,
                   tooth_amp=0.030, tooth_freq=8)
    add_polar_disc(m_tray, [cx, 0.008, 0.0], 'y', 0.158, PbrAtlas1024.UV_HERO_TOP, n_seg=32, n_rad=3, camber=0.0006)

    # Slot_Pot_0: Melon-ribbed Viridian celadon teapot (standing along +Y from local [0, 0, 0])!
    m_pot = SculptMesh()
    add_lathe(m_pot, [0.0, 0.0, 0.0], 'y', [
        (0.000, 0.034, 0.0), (0.006, 0.038, 0.3), (0.028, 0.058, 1.0), (0.056, 0.060, 1.0),
        (0.078, 0.044, 0.6), (0.086, 0.032, 0.0), (0.092, 0.034, 0.0),
    ], PbrAtlas1024.UV_HERO_BOT, n_sides=24, cap0=True, flute_amp=0.045, flute_freq=8)
    # Domed celadon lid & golden lotus-bud finial
    add_lathe(m_pot, [0.0, 0.0, 0.0], 'y', [
        (0.089, 0.031), (0.098, 0.022), (0.103, 0.006),
    ], PbrAtlas1024.UV_HERO_BOT, n_sides=18)
    add_lathe(m_pot, [0.0, 0.0, 0.0], 'y', [(0.102, 0.005), (0.109, 0.009), (0.116, 0.002)], uv_gold, n_sides=12, cap1=True)
    # Graceful curved celadon spout (+Z) & overhead arched bamboo bail handle!
    sweep_curve(m_pot, [[0.0, 0.042, 0.052], [0.0, 0.058, 0.078], [0.0, 0.082, 0.092], [0.0, 0.090, 0.098]],
                [0.015, 0.011, 0.0085, 0.0075], [0.015, 0.011, 0.0085, 0.0075], PbrAtlas1024.UV_HERO_BOT, n_sides=10)
    bail = [
        [0.0, 0.078, -0.034], [0.0, 0.128, -0.036], [0.0, 0.146, 0.000],
        [0.0, 0.128,  0.036], [0.0, 0.078,  0.034],
    ]
    sweep_curve(m_pot, bail, 0.0052, 0.0042, uv_bamboo, n_sides=8)

    # Shared local celadon tea bowl mesh for Slot_Cup_0 & Slot_Cup_1
    def make_local_celadon_bowl():
        mb = SculptMesh()
        add_lathe(mb, [0.0, 0.0, 0.0], 'y', [
            (0.000, 0.022), (0.006, 0.024), (0.022, 0.038), (0.044, 0.045),
            (0.048, 0.046), (0.047, 0.042), (0.034, 0.039),
        ], PbrAtlas1024.UV_HERO_BOT, n_sides=20, cap0=True)
        add_polar_disc(mb, [0.0, 0.038, 0.0], 'y', 0.040, uv_tea_liq, n_seg=20, n_rad=2, camber=0.0012)
        return mb.finalize()

    cup_mesh = make_local_celadon_bowl()
    scene = {
        'root_name': 'TeaTray',
        'root_mesh': m_tray.finalize(),
        'children': [
            {
                'name': 'Slot_Pot_0',
                'mesh': m_pot.finalize(),
                'translation': [cx - 0.036, 0.008, -0.032],
                'extras': {'slot': 'pot_0', 'prop_id': 'celadon_teapot'},
                'children': [],
            },
            {
                'name': 'Slot_Cup_0',
                'mesh': cup_mesh,
                'translation': [cx + 0.068, 0.008, -0.056],
                'extras': {'slot': 'cup_0', 'prop_id': 'celadon_tea_bowl'},
                'children': [],
            },
            {
                'name': 'Slot_Cup_1',
                'mesh': cup_mesh,
                'translation': [cx + 0.058, 0.008, 0.064],
                'extras': {'slot': 'cup_1', 'prop_id': 'celadon_tea_bowl'},
                'children': [],
            },
        ],
    }
    entry = {
        'id': 'viridian_tea_tray',
        'label': 'Order of Viridian Thought Lotus Lacquer Tray with Celadon Teapot & Bowls',
        'hand': 'L',
        'kind': 'tool',
        'glb': 'pieces/props/viridian_tea_tray.glb',
        'grip': 'flat',
        'upright': [0, 1, 0],
        'carry': [-0.14, 0.02, 0.28],
        'slots': {
            'Slot_Pot_0': 'celadon_teapot',
            'Slot_Cup_0': 'celadon_tea_bowl',
            'Slot_Cup_1': 'celadon_tea_bowl',
        },
        'people': 'xanadu',
        'culture_label': 'Xanadu',
        'subset': 'Xanadu Court, Mint & Trade Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return scene, atlas.encode_blobs(), entry


def build_pleasure_banquet_tray():
    """#31 pleasure_banquet_tray (L, flat, upright:[0,1,0], carry:[-0.14,0.02,0.28],
       slots:{Slot_Cup_0: pleasure_sorbet_goblet, Slot_Cup_1: pher_spiced_cacao_cup, Slot_Food_0: pher_cacao_cake_wedge}):
       0.40 x 0.28 m Nero-marble & beaten-gold Pleasure Dome tray."""
    atlas = PbrAtlas1024()
    # Top Hero: Polished black-and-gold Portoro / Nero marble tray slab with geometric gold inlay border!
    atlas.set_hero_base('stone.obsidian.pancake_flaked', tint=(0.24, 0.24, 0.28), contrast=1.18, metallic=0.06,
                        rough_bias=-0.52, rough_scale=0.30, repeat_y=1.5, repeat_x=1.5, half='top')
    mb_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    md = ImageDraw.Draw(mb_im)
    rng = np.random.default_rng(4111)
    gold_v = (242, 198, 86, 215)
    ivory_v = (240, 236, 226, 165)
    # Natural Portoro marble diagonal gold & white lightning veins + geometric Pleasure Dome border!
    for _ in range(18):
        pts_v = [(int(rng.integers(0, 120)), int(rng.integers(0, 512)))]
        for stp in range(1, 5):
            pts_v.append((stp * 128 + int(rng.integers(-24, 25)),
                          np.clip(pts_v[-1][1] + int(rng.integers(-75, 76)), 12, 500)))
        md.line(pts_v, fill=gold_v if rng.random() < 0.65 else ivory_v, width=int(rng.integers(2, 5)))
    md.rectangle([18, 18, 494, 494], outline=(250, 214, 102, 245), width=8)
    draw_eight_spoke_wheel(md, 256, 256, 78, 20, gold_col=(250, 214, 102, 240), accent_col=(28, 28, 34, 240))
    atlas.overlay_hero_art(mb_im, met_val=0.45, rough_val=0.10, bump_strength=1.8, half='top')

    # Bottom Hero: Marbled saffron-gold & ruby-pomegranate Caves-of-Ice sorbet snow!
    atlas.set_hero_base('plaster.ganch.carved', tint=(1.12, 0.88, 0.62), contrast=1.10, metallic=0.0,
                        rough_bias=-0.16, rough_scale=0.72, repeat_y=2.0, repeat_x=2.0, half='bot')
    sb_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    sd = ImageDraw.Draw(sb_im)
    for rc, col in ((230, (250, 194, 68, 220)), (168, (214, 34, 68, 225)), (108, (252, 218, 112, 220)), (56, (196, 24, 54, 240))):
        sd.ellipse([256 - rc, 256 - rc, 256 + rc, 256 + rc], fill=col)
    atlas.overlay_hero_art(sb_im, met_val=0.02, rough_val=0.36, bump_strength=2.8, half='bot')

    uv_gold = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.32, 1.08, 0.52), metallic=0.96, rough_bias=-0.40)
    uv_terracotta = atlas.set_slot(1, 'shumari/urushi-crimson-lamellar', tint=(0.94, 0.42, 0.24), rough_bias=-0.12)
    uv_cacao = atlas.set_slot(2, 'wood.kundal.abysslac', tint=(0.44, 0.24, 0.15), contrast=1.15, rough_bias=-0.18)
    uv_foam = atlas.set_slot(3, 'paper.parchment', tint=(0.76, 0.52, 0.34), rough_bias=-0.35)

    # 0.40 m (along Z: -0.20..+0.20) x 0.28 m (along X: +0.01..+0.29, cx = +0.150) Nero-marble & beaten-gold gallery tray!
    cx = 0.150
    hx, hz = 0.140, 0.200
    m_tray = SculptMesh()
    add_oriented_box(m_tray, [cx, 0.007, 0.0], [2 * hx, 0.014, 2 * hz],
                     {'default': uv_gold, '+y': PbrAtlas1024.UV_HERO_TOP}, subdiv=3)
    # Pierced beaten-gold gallery balustrade rim & scrolled handles at z = ±0.208
    rim_h = 0.022
    add_oriented_box(m_tray, [cx - hx + 0.005, 0.016, 0.0], [0.010, rim_h, 2 * hz], uv_gold, subdiv=2)
    add_oriented_box(m_tray, [cx + hx - 0.005, 0.016, 0.0], [0.010, rim_h, 2 * hz], uv_gold, subdiv=2)
    add_oriented_box(m_tray, [cx, 0.016, -hz + 0.005], [2 * hx, rim_h, 0.010], uv_gold, subdiv=2)
    add_oriented_box(m_tray, [cx, 0.016,  hz - 0.005], [2 * hx, rim_h, 0.010], uv_gold, subdiv=2)
    for sz in (-1.0, 1.0):
        sweep_curve(m_tray, [
            [cx - 0.055, 0.022, sz * hz],
            [cx - 0.036, 0.034, sz * (hz + 0.024)],
            [cx + 0.036, 0.034, sz * (hz + 0.024)],
            [cx + 0.055, 0.022, sz * hz],
        ], 0.0045, 0.0038, uv_gold, n_sides=8)

    # Slot_Cup_0 -> pleasure_sorbet_goblet (tall gilt coupe + saffron/pomegranate shaved snow dome)
    m_sorbet = SculptMesh()
    add_lathe(m_sorbet, [0.0, 0.0, 0.0], 'y', [
        (0.000, 0.030), (0.005, 0.031), (0.014, 0.010), (0.052, 0.0075),
        (0.064, 0.014), (0.082, 0.042, 1.0), (0.098, 0.046, 1.0),
    ], uv_gold, n_sides=20, cap0=True, flute_amp=0.04, flute_freq=10)
    add_sphere(m_sorbet, [0.0, 0.106, 0.0], [0.041, 0.026, 0.041], PbrAtlas1024.UV_HERO_BOT, n_lat=9, n_lon=18)
    add_sphere(m_sorbet, [0.0, 0.128, 0.0], [0.022, 0.016, 0.022], PbrAtlas1024.UV_HERO_BOT, n_lat=7, n_lon=14)

    # Slot_Cup_1 -> pher_spiced_cacao_cup (waisted terracotta-and-gold goblet with frothy spiced chocolate)
    m_cacao_cup = SculptMesh()
    add_lathe(m_cacao_cup, [0.0, 0.0, 0.0], 'y', [
        (0.000, 0.028), (0.006, 0.030), (0.024, 0.024), (0.056, 0.036),
        (0.084, 0.039), (0.088, 0.040),
    ], uv_terracotta, n_sides=20, cap0=True)
    add_torus_ring(m_cacao_cup, [0.0, 0.086, 0.0], 0.0395, 0.0020, 0.0024, uv_gold, axis='y', n_seg=20, n_sides=6)
    add_polar_disc(m_cacao_cup, [0.0, 0.078, 0.0], 'y', 0.036, uv_foam, n_seg=20, n_rad=2, camber=0.002)

    # Slot_Food_0 -> pher_cacao_cake_wedge (stamped grooved dark-chocolate cacaocake slab)
    m_cake = SculptMesh()
    add_oriented_box(m_cake, [0.0, 0.011, 0.0], [0.068, 0.022, 0.092], uv_cacao, R=rot_y(16), subdiv=2)
    for gz in (-0.024, 0.0, 0.024):
        p_g = rot_y(16) @ np.array([0.0, 0.023, gz])
        add_oriented_box(m_cake, p_g, [0.058, 0.004, 0.014], uv_cacao, R=rot_y(16))

    scene = {
        'root_name': 'BanquetTray',
        'root_mesh': m_tray.finalize(),
        'children': [
            {
                'name': 'Slot_Cup_0',
                'mesh': m_sorbet.finalize(),
                'translation': [cx - 0.038, 0.014, -0.095],
                'extras': {'slot': 'cup_0', 'prop_id': 'pleasure_sorbet_goblet'},
                'children': [],
            },
            {
                'name': 'Slot_Cup_1',
                'mesh': m_cacao_cup.finalize(),
                'translation': [cx - 0.032, 0.014, 0.095],
                'extras': {'slot': 'cup_1', 'prop_id': 'pher_spiced_cacao_cup'},
                'children': [],
            },
            {
                'name': 'Slot_Food_0',
                'mesh': m_cake.finalize(),
                'translation': [cx + 0.056, 0.014, 0.005],
                'extras': {'slot': 'food_0', 'prop_id': 'pher_cacao_cake_wedge'},
                'children': [],
            },
        ],
    }
    entry = {
        'id': 'pleasure_banquet_tray',
        'label': 'Pleasure Dome Nero-Marble & Gold Tray with Sorbet, Spiced Cacao & Cake',
        'hand': 'L',
        'kind': 'tool',
        'glb': 'pieces/props/pleasure_banquet_tray.glb',
        'grip': 'flat',
        'upright': [0, 1, 0],
        'carry': [-0.14, 0.02, 0.28],
        'slots': {
            'Slot_Cup_0': 'pleasure_sorbet_goblet',
            'Slot_Cup_1': 'pher_spiced_cacao_cup',
            'Slot_Food_0': 'pher_cacao_cake_wedge',
        },
        'people': 'xanadu',
        'culture_label': 'Xanadu',
        'subset': 'Xanadu Court, Mint & Trade Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return scene, atlas.encode_blobs(), entry


def build_strongbow_porter_yoke():
    """#32 strongbow_porter_yoke (R, wide, slots:{Slot_Load_F: tea_brick_bale, Slot_Load_B: darling_paper_bale}):
       1.50 m curved ash shoulder carrying-pole with detachable tea-brick & Dar-ling paper bales."""
    atlas = PbrAtlas1024()
    # Top Hero: Woven split-bamboo Viridian compressed tea-brick bale wrapper with green/red Strongbow lift stencil!
    atlas.set_hero_base('fibre.wicker', tint=(0.94, 0.80, 0.52), contrast=1.20, metallic=0.0,
                        rough_bias=0.05, rough_scale=0.88, repeat_y=2.5, repeat_x=2.5, half='top')
    tb_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    td = ImageDraw.Draw(tb_im)
    virid = (24, 96, 58, 225)
    verm = (188, 38, 30, 220)
    td.rectangle([96, 126, 416, 386], outline=virid, width=10)
    draw_eight_spoke_wheel(td, 256, 256, 84, 24, gold_col=virid, accent_col=verm)
    atlas.overlay_hero_art(tb_im, met_val=0.0, rough_val=0.78, bump_strength=3.4, half='top')

    # Bottom Hero: Oiled Dar-ling mulberry-bark paper ream bale stamped with Order of Historians blue lotus seal!
    atlas.set_hero_base('paper.parchment', tint=(1.02, 0.96, 0.82), contrast=1.12, metallic=0.0,
                        rough_bias=0.04, rough_scale=0.88, repeat_y=2.0, repeat_x=2.0, half='bot')
    pb_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    pd = ImageDraw.Draw(pb_im)
    order_b = (28, 76, 172, 230)
    saff = (224, 152, 34, 235)
    pd.rectangle([28, 28, 484, 484], outline=saff, width=14)
    draw_eight_spoke_wheel(pd, 256, 256, 96, 26, gold_col=order_b, accent_col=saff)
    draw_soundgrid_rows(pd, 86, 376, 426, 456, ink_col=order_b, n_rows=2, seed=4212)
    atlas.overlay_hero_art(pb_im, met_val=0.0, rough_val=0.72, bump_strength=2.8, half='bot')

    uv_ash = atlas.set_slot(0, 'wood.beam', tint=(1.04, 0.80, 0.54), contrast=1.18, rough_bias=-0.10)
    uv_leather = atlas.set_slot(1, 'leather.polished', tint=(0.56, 0.28, 0.18), rough_bias=-0.05)
    uv_brass = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.20, 0.98, 0.50), metallic=0.92, rough_bias=-0.30)
    uv_rope = atlas.set_slot(3, 'fibre.rope', tint=(0.88, 0.72, 0.48), contrast=1.22, rough_bias=0.12)
    uv_tea_dk = atlas.set_slot(4, 'wood.kundal.abysslac', tint=(0.34, 0.22, 0.14), rough_bias=0.10)

    # 1.50 m curved springy ash carrying-pole along Y (y = -0.750 .. +0.750), arched slightly toward -Z (upward over shoulder),
    # with rope-slung bales hanging toward +Z (downward under gravity)!
    m_yoke = SculptMesh()
    ys_p = np.linspace(-0.750, 0.750, 19)
    pole_pts, rz_p, rx_p = [], [], []
    for yv in ys_p:
        u = yv / 0.750
        # Gentle camber arch (-Z is up when resting across shoulder, upturned notches at tips)
        zc = -0.055 * (1.0 - u * u) - 0.018 * (u ** 4)
        pole_pts.append([0.0, yv, zc])
        rz_p.append(0.0155 + 0.0085 * (1.0 - u * u))
        rx_p.append(0.0220 + 0.0110 * (1.0 - u * u))
    sweep_curve(m_yoke, pole_pts, rz_p, rx_p, uv_ash, n_sides=14)
    # Quilted leather shoulder cushion around y = -0.22 .. +0.08 + upturned brass bale-stoppers at ±0.72 m!
    pad_pts = [[0.0, yv, -0.055 * (1.0 - (yv / 0.75) ** 2)] for yv in np.linspace(-0.22, 0.08, 7)]
    sweep_curve(m_yoke, pad_pts, 0.026, 0.035, uv_leather, n_sides=14)
    for sy in (-1.0, 1.0):
        add_torus_ring(m_yoke, [0.0, sy * 0.680, -0.012], 0.022, 0.0040, 0.0050, uv_brass, axis='y', n_seg=16, n_sides=6)
        sweep_curve(m_yoke, [[0.0, sy * 0.725, -0.016], [0.0, sy * 0.748, -0.046]],
                    [0.014, 0.007], [0.014, 0.007], uv_brass, n_sides=10)

    def make_slung_bale(uv_main, uv_trim, sx_b, sy_b, sz_b):
        """Local rope-slung cargo bale hanging from [0, 0, 0] along +Z (+0.01 .. +0.36)."""
        mb = SculptMesh()
        add_torus_ring(mb, [0.0, 0.0, 0.0], 0.020, 0.0045, 0.0045, uv_rope, axis='y', n_seg=14, n_sides=6)
        z_top = 0.215
        for cx_r in (-0.5 * sx_b + 0.012, 0.5 * sx_b - 0.012):
            for cy_r in (-0.5 * sy_b + 0.012, 0.5 * sy_b - 0.012):
                sweep_curve(mb, [[0.0, 0.0, 0.005], [cx_r * 0.75, cy_r * 0.75, 0.115], [cx_r, cy_r, z_top + 0.015]],
                            0.0038, 0.0038, uv_rope, n_sides=6)
        zc_b = z_top + 0.5 * sz_b
        add_oriented_box(mb, [0.0, 0.0, zc_b], [sx_b, sy_b, sz_b], uv_main, subdiv=3)
        # Crossed binding ropes & corner bamboo/wood battens around the bale
        for off_y in (-0.30 * sy_b, 0.30 * sy_b):
            add_oriented_box(mb, [0.0, off_y, zc_b], [sx_b + 0.008, 0.014, sz_b + 0.008], uv_trim)
        add_oriented_box(mb, [0.0, 0.0, zc_b], [0.014, sy_b + 0.008, sz_b + 0.008], uv_rope)
        return mb.finalize()

    scene = {
        'root_name': 'PorterYoke',
        'root_mesh': m_yoke.finalize(),
        'children': [
            {
                'name': 'Slot_Load_F',
                'mesh': make_slung_bale(PbrAtlas1024.UV_HERO_TOP, uv_tea_dk, 0.21, 0.24, 0.17),
                'translation': [0.0, 0.665, -0.010],
                'extras': {'slot': 'load_f', 'prop_id': 'tea_brick_bale'},
                'children': [],
            },
            {
                'name': 'Slot_Load_B',
                'mesh': make_slung_bale(PbrAtlas1024.UV_HERO_BOT, uv_rope, 0.22, 0.26, 0.16),
                'translation': [0.0, -0.665, -0.010],
                'extras': {'slot': 'load_b', 'prop_id': 'darling_paper_bale'},
                'children': [],
            },
        ],
    }
    entry = {
        'id': 'strongbow_porter_yoke',
        'label': 'Strongbow Curved Ash Shoulder Porter Yoke with Tea-Brick & Paper Bales',
        'hand': 'R',
        'kind': 'tool',
        'glb': 'pieces/props/strongbow_porter_yoke.glb',
        'grip': 'wide',
        'support': [0.0, -0.32, 0.0, 0.0, 0.32, 0.0],
        'slots': {
            'Slot_Load_F': 'tea_brick_bale',
            'Slot_Load_B': 'darling_paper_bale',
        },
        'people': 'xanadu',
        'culture_label': 'Xanadu',
        'subset': 'Xanadu Court, Mint & Trade Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return scene, atlas.encode_blobs(), entry


# ==============================================================================
# GROUP 1D — Progressive Consumables (Sip_0..2 & Bite_0..2, 7 Standalone Props)
# ==============================================================================
def build_oidong_butter_tea_bowl():
    """#33 oidong_butter_tea_bowl (R, flat, upright:[0,1,0], point:[0.083,0.056,-0.015], Sip_0..2):
       Ø 0.115 m silver-lined burl-walnut pora bowl with creamy yak-butter po cha menisci."""
    atlas = PbrAtlas1024()
    # Top Hero: Figured Himalayan burl-walnut exterior with chased repoussé Oidong silver rim & lotus foot!
    atlas.set_hero_base('wood.kundal.abysslac', tint=(0.82, 0.48, 0.28), contrast=1.22, metallic=0.04,
                        rough_bias=-0.28, rough_scale=0.58, repeat_y=1.5, repeat_x=2.0, half='top')
    bw_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    bw_m = Image.new('L', (512, 512), 18)
    bd = ImageDraw.Draw(bw_im)
    bm = ImageDraw.Draw(bw_m)
    silver = (232, 236, 244, 245)
    niello = (48, 52, 60, 225)
    bd.rectangle([0, 0, 512, 68], fill=silver)
    bd.rectangle([0, 396, 512, 512], fill=silver)
    bm.rectangle([0, 0, 512, 68], fill=242)
    bm.rectangle([0, 396, 512, 512], fill=242)
    for xp in range(32, 512, 64):
        bd.arc([xp - 26, 44, xp + 26, 92], 0, 180, fill=silver, width=6)
        bm.arc([xp - 26, 44, xp + 26, 92], 0, 180, fill=240, width=6)
        bd.ellipse([xp - 14, 428, xp + 14, 480], outline=niello, width=3)
    atlas.overlay_hero_art(bw_im, bump_strength=3.0, met_pil=bw_m, rough_val=0.22, half='top')

    # Bottom Hero: Steaming creamy pink-tan yak-butter po cha tea with golden melted yak-butter droplets!
    atlas.set_hero_base('paper.parchment', tint=(0.94, 0.78, 0.60), contrast=0.68, metallic=0.0,
                        rough_bias=-0.56, rough_scale=0.28, repeat_y=1.0, repeat_x=1.0, half='bot')
    pc_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    pd = ImageDraw.Draw(pc_im)
    rng = np.random.default_rng(5101)
    pd.ellipse([16, 16, 496, 496], outline=(248, 226, 168, 230), width=22)
    # Floating golden yak-butter oil lenses on the hot po cha surface!
    for _ in range(34):
        ang = float(rng.uniform(0, 2 * math.pi))
        rad = float(rng.uniform(18, 210))
        bx, by = int(256 + rad * math.cos(ang)), int(256 + rad * math.sin(ang))
        br = int(rng.integers(6, 22))
        pd.ellipse([bx - br, by - br, bx + br, by + br], fill=(252, 208, 78, 195), outline=(228, 168, 42, 180), width=2)
    pd.ellipse([128, 108, 240, 184], fill=(255, 248, 232, 165))
    atlas.overlay_hero_art(pc_im, met_val=0.04, rough_val=0.08, bump_strength=1.2, half='bot')

    uv_silver_in = atlas.set_slot(0, 'metal.paktong.brushed', tint=(1.16, 1.18, 1.22), metallic=0.95, rough_bias=-0.38)
    uv_silver = atlas.set_slot(1, 'metal.paktong.brushed', tint=(1.22, 1.24, 1.28), metallic=0.96, rough_bias=-0.42)

    # Ø 0.115 m (r = 0.0575 m), rim at y = +0.055: point [0.083, 0.056, -0.015] is its outer edge on the face's side
    cx, cz = 0.038, 0.020
    m_vessel = SculptMesh()
    add_lathe(m_vessel, [cx, 0.0, cz], 'y', [
        (-0.040, 0.032), (-0.030, 0.034), (-0.022, 0.030), (-0.008, 0.046),
        (0.022,  0.054), (0.048, 0.0575), (0.055, 0.0580),
    ], PbrAtlas1024.UV_HERO_TOP, n_sides=28, cap0=True)
    # Full hollow beaten-silver lining down to y = -0.024
    add_lathe(m_vessel, [cx, 0.0, cz], 'y', [
        (0.055, 0.0550), (0.036, 0.0510), (0.008, 0.0435), (-0.016, 0.0310), (-0.024, 0.0180),
    ], uv_silver_in, n_sides=28, cap1=True, flip=True)
    add_torus_ring(m_vessel, [cx, 0.0545, cz], 0.0565, 0.0018, 0.0020, uv_silver, axis='y', n_seg=28, n_sides=6)

    children = []
    for s_name, y_lvl, r_lvl, stg in (('Sip_0', 0.045, 0.0528, 0),
                                      ('Sip_1', 0.016, 0.0458, 1),
                                      ('Sip_2', -0.012, 0.0342, 2)):
        ms = SculptMesh()
        add_polar_disc(ms, [0.0, 0.0, 0.0], 'y', r_lvl, PbrAtlas1024.UV_HERO_BOT, n_seg=28, n_rad=3, camber=0.0014)
        add_torus_ring(ms, [0.0, 0.0008, 0.0], r_lvl - 0.0012, 0.0016, 0.0012, PbrAtlas1024.UV_HERO_BOT,
                       axis='y', n_seg=28, n_sides=6)
        children.append({
            'name': s_name,
            'mesh': ms.finalize(),
            'translation': [cx, y_lvl, cz],
            'extras': {'stage': stg, 'edible': 'drink'},
            'children': [],
        })

    scene = {'root_name': 'Vessel', 'root_mesh': m_vessel.finalize(), 'children': children}
    entry = {
        'id': 'oidong_butter_tea_bowl',
        'label': 'Oidong Silver-Lined Burl-Walnut Pora Bowl of Yak-Butter Tea',
        'hand': 'R',
        'kind': 'tool',
        'glb': 'pieces/props/oidong_butter_tea_bowl.glb',
        'grip': 'flat',
        'upright': [0, 1, 0],
        'point': [0.083, 0.056, -0.015],
        'point_l': [0.083, -0.056, -0.055],
        'edible': {'kind': 'drink', 'mode': 'drink', 'stages': ['Sip_0', 'Sip_1', 'Sip_2']},
        'people': 'historians',
        'culture_label': 'Order of Historians',
        'subset': 'Oidong & Xanadu Edible & Drinkable Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return scene, atlas.encode_blobs(), entry


def build_celadon_tea_bowl():
    """#34 celadon_tea_bowl (R, wide, upright:[0,1,0], Sip_0..2): Ø 0.105 m misty-green crackle
       Viridian/Oidong celadon chawan with emerald spring-flush tea liquor."""
    atlas = PbrAtlas1024()
    atlas.set_hero_base('roof.tile.zsolnay.fine', tint=(0.74, 1.04, 0.84), contrast=0.95, metallic=0.04,
                        rough_bias=-0.46, rough_scale=0.38, repeat_y=1.5, repeat_x=1.5, half='top')
    ch_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    cd = ImageDraw.Draw(ch_im)
    rng = np.random.default_rng(5202)
    for _ in range(60):
        x0, y0 = int(rng.integers(12, 500)), int(rng.integers(12, 460))
        a = float(rng.uniform(0, 2 * math.pi))
        cd.line([(x0, y0), (x0 + 54 * math.cos(a), y0 + 54 * math.sin(a))], fill=(96, 134, 112, 145), width=2)
    # Unglazed toasted iron-clay koudai foot-ring at bottom + carved lotus petal ribs
    cd.rectangle([0, 456, 512, 512], fill=(124, 86, 62, 235))
    for xp in range(32, 512, 64):
        cd.arc([xp - 30, 240, xp + 30, 452], 0, 180, fill=(138, 188, 156, 180), width=4)
    atlas.overlay_hero_art(ch_im, met_val=0.05, rough_val=0.14, bump_strength=2.2, half='top')

    # Bottom Hero: Luminous translucent emerald Viridian spring-flush tea liquor!
    atlas.set_hero_base('roof.tile.zsolnay.teal', tint=(0.64, 1.18, 0.54), contrast=0.82, metallic=0.04,
                        rough_bias=-0.58, rough_scale=0.25, repeat_y=1.0, repeat_x=1.0, half='bot')
    lq_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    ld = ImageDraw.Draw(lq_im)
    ld.ellipse([16, 16, 496, 496], outline=(212, 244, 188, 210), width=18)
    ld.ellipse([116, 116, 396, 396], fill=(92, 178, 76, 145))
    # Delicate unfurled emerald tea-bud silhouette visible in clear liquor
    ld.polygon([(228, 268), (258, 224), (294, 246), (264, 290)], fill=(38, 108, 42, 215))
    ld.ellipse([136, 98, 242, 174], fill=(242, 255, 234, 180))
    atlas.overlay_hero_art(lq_im, met_val=0.05, rough_val=0.06, bump_strength=0.9, half='bot')

    uv_inner_cel = atlas.set_slot(0, 'roof.tile.zsolnay.fine', tint=(0.68, 0.96, 0.78), rough_bias=-0.44)

    # Ø 0.105 m (r = 0.0525 m), cx = +0.040, y = -0.042 .. +0.054
    cx = 0.040
    m_vessel = SculptMesh()
    add_lathe(m_vessel, [cx, 0.0, 0.0], 'y', [
        (-0.042, 0.026, 0.0), (-0.034, 0.027, 0.0), (-0.026, 0.038, 0.6),
        (0.008,  0.049, 1.0), (0.046,  0.0525, 0.8), (0.054,  0.0530, 0.4),
    ], PbrAtlas1024.UV_HERO_TOP, n_sides=28, cap0=True, flute_amp=0.022, flute_freq=8)
    add_lathe(m_vessel, [cx, 0.0, 0.0], 'y', [
        (0.054, 0.0495), (0.032, 0.0465), (0.004, 0.0410), (-0.022, 0.0290), (-0.030, 0.0160),
    ], uv_inner_cel, n_sides=28, cap1=True, flip=True)

    children = []
    for s_name, y_lvl, r_lvl, stg in (('Sip_0', 0.043, 0.0478, 0),
                                      ('Sip_1', 0.012, 0.0425, 1),
                                      ('Sip_2', -0.016, 0.0320, 2)):
        ms = SculptMesh()
        add_polar_disc(ms, [0.0, 0.0, 0.0], 'y', r_lvl, PbrAtlas1024.UV_HERO_BOT, n_seg=28, n_rad=3, camber=0.0012)
        children.append({
            'name': s_name,
            'mesh': ms.finalize(),
            'translation': [cx, y_lvl, 0.0],
            'extras': {'stage': stg, 'edible': 'drink'},
            'children': [],
        })

    scene = {'root_name': 'Vessel', 'root_mesh': m_vessel.finalize(), 'children': children}
    entry = {
        'id': 'celadon_tea_bowl',
        'label': 'Viridian Misty-Green Crackle Celadon Chawan of Spring-Flush Tea',
        'hand': 'R',
        'kind': 'tool',
        'glb': 'pieces/props/celadon_tea_bowl.glb',
        'grip': 'wide',
        'upright': [0, 1, 0],
        'point': [0.082, 0.054, -0.033],
        'edible': {'kind': 'drink', 'mode': 'drink', 'stages': ['Sip_0', 'Sip_1', 'Sip_2']},
        'people': 'xanadu',
        'culture_label': 'Xanadu',
        'subset': 'Oidong & Xanadu Edible & Drinkable Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return scene, atlas.encode_blobs(), entry


def build_azure_lotus_dream_cup():
    """#35 azure_lotus_dream_cup (R, wide, upright:[0,1,0], Sip_0..2): Ø 0.10 m deep cobalt-glazed
       Gret-Ail ritual cup with warm buffalo milk, Qiblai honey swirl & floating blue-lotus petal on Sip_0."""
    atlas = PbrAtlas1024()
    # Top Hero: Deep midnight-cobalt Gret-Ail ceramic glaze with gilt crescent-star & lotus frieze!
    atlas.set_hero_base('tile.kashi.teal_relief', tint=(0.20, 0.44, 1.38), contrast=1.22, metallic=0.10,
                        rough_bias=-0.48, rough_scale=0.35, repeat_y=1.5, repeat_x=2.0, half='top')
    az_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    ad = ImageDraw.Draw(az_im)
    gold = (250, 214, 102, 245)
    ad.rectangle([0, 0, 512, 34], fill=gold)
    ad.rectangle([0, 468, 512, 512], fill=gold)
    for xp in range(32, 512, 64):
        ad.polygon([(xp, 290), (xp + 24, 380), (xp, 464), (xp - 24, 380)], outline=gold, fill=(28, 76, 196, 210), width=3)
        ad.arc([xp - 16, 118, xp + 16, 150], 30, 310, fill=gold, width=3)
    atlas.overlay_hero_art(az_im, met_val=0.75, rough_val=0.16, bump_strength=2.6, half='top')

    # Bottom Hero: Warm ivory water-buffalo milk swirled with amber Qiblai honey!
    atlas.set_hero_base('paper.parchment', tint=(1.08, 1.03, 0.92), contrast=0.60, metallic=0.0,
                        rough_bias=-0.56, rough_scale=0.28, repeat_y=1.0, repeat_x=1.0, half='bot')
    mk_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    md = ImageDraw.Draw(mk_im)
    md.ellipse([14, 14, 498, 498], outline=(255, 248, 228, 240), width=20)
    # Golden spiral drizzle of Qiblai temple-estate honey!
    for r_sp, a0 in ((168, 15), (124, 95), (82, 185), (44, 265)):
        md.arc([256 - r_sp, 256 - r_sp, 256 + r_sp, 256 + r_sp], a0, a0 + 215, fill=(236, 162, 28, 220), width=12)
    atlas.overlay_hero_art(mk_im, met_val=0.04, rough_val=0.10, bump_strength=1.4, half='bot')

    uv_cobalt_in = atlas.set_slot(0, 'tile.kashi.teal_relief', tint=(0.16, 0.34, 1.15), rough_bias=-0.44)
    uv_petal = atlas.set_slot(1, 'xanadu/prismarchy-eight-spoke', tint=(0.38, 0.72, 1.45), rough_bias=-0.18)
    uv_gold = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.28, 1.06, 0.54), metallic=0.95, rough_bias=-0.38)

    # Ø 0.10 m (r = 0.050 m), cx = +0.038, y = -0.046 .. +0.056
    cx = 0.038
    m_vessel = SculptMesh()
    add_lathe(m_vessel, [cx, 0.0, 0.0], 'y', [
        (-0.046, 0.028), (-0.038, 0.032), (-0.026, 0.026), (-0.004, 0.044),
        (0.032,  0.0485), (0.052, 0.0500), (0.056, 0.0505),
    ], PbrAtlas1024.UV_HERO_TOP, n_sides=26, cap0=True)
    add_lathe(m_vessel, [cx, 0.0, 0.0], 'y', [
        (0.056, 0.0472), (0.032, 0.0448), (-0.002, 0.0398), (-0.026, 0.0245), (-0.032, 0.0140),
    ], uv_cobalt_in, n_sides=26, cap1=True, flip=True)
    add_torus_ring(m_vessel, [cx, 0.0555, 0.0], 0.0490, 0.0018, 0.0020, uv_gold, axis='y', n_seg=26, n_sides=6)

    children = []
    for s_name, y_lvl, r_lvl, stg in (('Sip_0', 0.045, 0.0456, 0),
                                      ('Sip_1', 0.014, 0.0418, 1),
                                      ('Sip_2', -0.016, 0.0310, 2)):
        ms = SculptMesh()
        add_polar_disc(ms, [0.0, 0.0, 0.0], 'y', r_lvl, PbrAtlas1024.UV_HERO_BOT, n_seg=26, n_rad=3, camber=0.0014)
        if stg == 0:
            # Sculpted curled azure blue-lotus sacrament petal + golden stamen floating on Sip_0!
            pet_pts = [[-0.018, 0.0015, -0.008], [0.000, 0.0020, 0.002], [0.018, 0.0055, 0.012], [0.025, 0.0095, 0.016]]
            sweep_curve(ms, pet_pts, [0.003, 0.012, 0.009, 0.002], [0.0012, 0.0018, 0.0016, 0.0008], uv_petal, n_sides=8)
            add_sphere(ms, [-0.004, 0.0035, -0.001], [0.0045, 0.0025, 0.0035], uv_gold, n_lat=6, n_lon=8)
        children.append({
            'name': s_name,
            'mesh': ms.finalize(),
            'translation': [cx, y_lvl, 0.0],
            'extras': {'stage': stg, 'edible': 'drink'},
            'children': [],
        })

    scene = {'root_name': 'Vessel', 'root_mesh': m_vessel.finalize(), 'children': children}
    entry = {
        'id': 'azure_lotus_dream_cup',
        'label': 'Gret-Ail Cobalt-Glazed Sacrament Cup of Honeyed Milk & Blue Lotus',
        'hand': 'R',
        'kind': 'tool',
        'glb': 'pieces/props/azure_lotus_dream_cup.glb',
        'grip': 'wide',
        'upright': [0, 1, 0],
        'point': [0.077, 0.057, -0.031],
        'edible': {'kind': 'drink', 'mode': 'drink', 'stages': ['Sip_0', 'Sip_1', 'Sip_2']},
        'people': 'xanadu',
        'culture_label': 'Xanadu',
        'subset': 'Oidong & Xanadu Edible & Drinkable Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return scene, atlas.encode_blobs(), entry


def build_pleasure_sorbet_goblet():
    """#36 pleasure_sorbet_goblet (R, wide, upright:[0,1,0], Bite_0..2): 0.16 m H tall gilt-filigree
       coupe mounded with 3 progressive scoops/stages of Caves-of-Ice saffron & pomegranate shaved snow."""
    atlas = PbrAtlas1024()
    # Top Hero: Crystalline Caves-of-Ice shaved snow swirled with golden saffron threads, ruby pomegranate syrup & pistachios!
    atlas.set_hero_base('plaster.ganch.carved', tint=(1.12, 0.94, 0.72), contrast=1.12, metallic=0.02,
                        rough_bias=-0.18, rough_scale=0.72, repeat_y=2.0, repeat_x=2.0, half='top')
    sn_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    sd = ImageDraw.Draw(sn_im)
    rng = np.random.default_rng(5404)
    # Ruby pomegranate syrup ribbons & saffron-gold snow marbling
    for r_sw, col in ((232, (252, 204, 82, 210)), (178, (206, 26, 62, 225)),
                      (124, (255, 226, 134, 215)), (74, (192, 18, 52, 240))):
        sd.ellipse([256 - r_sw, 256 - r_sw, 256 + r_sw, 256 + r_sw], fill=col)
    for _ in range(52):
        px, py = int(rng.integers(48, 464)), int(rng.integers(48, 464))
        if rng.random() < 0.55:
            # Ruby pomegranate aril jewels!
            sd.ellipse([px - 6, py - 5, px + 6, py + 5], fill=(224, 16, 48, 245), outline=(255, 168, 184, 210))
        else:
            # Crimson saffron stigmas & green pistachio slivers
            sd.line([(px - 8, py - 3), (px + 8, py + 4)], fill=(214, 48, 16, 240), width=3)
    atlas.overlay_hero_art(sn_im, met_val=0.04, rough_val=0.28, bump_strength=3.2, half='top')

    # Bottom Hero: Pierced beaten-gold Pleasure Dome filigree coupe exterior!
    atlas.set_hero_base('armor.lamellar.bronze', tint=(1.32, 1.08, 0.52), contrast=1.16, metallic=0.96,
                        rough_bias=-0.40, rough_scale=0.50, repeat_y=1.5, repeat_x=2.0, half='bot')
    cp_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    cd = ImageDraw.Draw(cp_im)
    ruby_gl = (178, 22, 56, 230)
    for xp in range(32, 512, 64):
        cd.polygon([(xp, 120), (xp + 24, 256), (xp, 392), (xp - 24, 256)], fill=ruby_gl, outline=(255, 224, 118, 245), width=4)
    atlas.overlay_hero_art(cp_im, met_val=0.88, rough_val=0.18, bump_strength=3.2, half='bot')

    uv_gold = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.32, 1.08, 0.54), metallic=0.96, rough_bias=-0.42)
    uv_ruby_in = atlas.set_slot(1, 'glass.moonglass.leaded', tint=(0.96, 0.18, 0.34), metallic=0.18, rough_bias=-0.48)
    uv_spoon = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.36, 1.14, 0.62), metallic=0.97, rough_bias=-0.44)

    # 0.16 m H total: foot at y = -0.068, coupe rim at y = +0.046, high shaved-snow peak up to y = +0.094 (0.162 m H!), cx = +0.038
    cx = 0.038
    m_vessel = SculptMesh()
    add_lathe(m_vessel, [cx, 0.0, 0.0], 'y', [
        (-0.068, 0.034, 0.4), (-0.062, 0.035, 0.4), (-0.052, 0.012, 0.0),
        (-0.026, 0.0085, 0.0), (-0.012, 0.015, 0.8), (0.002, 0.010, 0.0),
        (0.016,  0.036, 1.0), (0.042, 0.050, 1.0), (0.046, 0.052, 0.8),
    ], PbrAtlas1024.UV_HERO_BOT, n_sides=24, cap0=True, flute_amp=0.045, flute_freq=8)
    # Hollow ruby-moonglass coupe liner (visible when Bite_0..2 are all eaten!)
    add_lathe(m_vessel, [cx, 0.0, 0.0], 'y', [
        (0.046, 0.0485), (0.026, 0.0410), (0.010, 0.0220), (0.005, 0.0080),
    ], uv_ruby_in, n_sides=24, cap1=True, flip=True)
    add_torus_ring(m_vessel, [cx, 0.0455, 0.0], 0.0505, 0.0018, 0.0020, uv_gold, axis='y', n_seg=24, n_sides=6)

    # 3 Progressive Scoops of Shaved Snow (Bite_0 top ruby crown -> Bite_1 mid saffron dome -> Bite_2 coupe snow bed)!
    m_b0 = SculptMesh()
    add_lathe(m_b0, [0.0, 0.0, 0.0], 'y', [
        (0.066, 0.030, 1.0), (0.078, 0.024, 1.0), (0.089, 0.014, 0.6), (0.095, 0.003, 0.0),
    ], PbrAtlas1024.UV_HERO_TOP, n_sides=20, cap0=True, cap1=True, flute_amp=0.06, flute_freq=7)
    # Tiny golden sorbet tasting spoon tucked into top scoop!
    sweep_curve(m_b0, [[0.010, 0.074, 0.008], [0.028, 0.092, 0.022], [0.038, 0.102, 0.030]],
                [0.005, 0.0022, 0.0035], [0.0015, 0.0012, 0.0012], uv_spoon, n_sides=8)

    m_b1 = SculptMesh()
    add_lathe(m_b1, [0.0, 0.0, 0.0], 'y', [
        (0.042, 0.045, 1.0), (0.056, 0.041, 1.0), (0.068, 0.031, 0.8),
    ], PbrAtlas1024.UV_HERO_TOP, n_sides=22, cap0=True, cap1=False, flute_amp=0.05, flute_freq=9)
    add_polar_disc(m_b1, [0.0, 0.068, 0.0], 'y', 0.031, PbrAtlas1024.UV_HERO_TOP, n_seg=22, n_rad=2, camber=0.004)

    m_b2 = SculptMesh()
    add_lathe(m_b2, [0.0, 0.0, 0.0], 'y', [
        (0.014, 0.024), (0.028, 0.040), (0.043, 0.0465, 0.6),
    ], PbrAtlas1024.UV_HERO_TOP, n_sides=22, cap0=True, cap1=False, flute_amp=0.04, flute_freq=9)
    add_polar_disc(m_b2, [0.0, 0.043, 0.0], 'y', 0.0465, PbrAtlas1024.UV_HERO_TOP, n_seg=22, n_rad=3, camber=0.005)

    scene = {
        'root_name': 'Vessel',
        'root_mesh': m_vessel.finalize(),
        'children': [
            {'name': 'Bite_0', 'mesh': m_b0.finalize(), 'translation': [cx, 0.0, 0.0], 'extras': {'stage': 0, 'edible': 'food'}, 'children': []},
            {'name': 'Bite_1', 'mesh': m_b1.finalize(), 'translation': [cx, 0.0, 0.0], 'extras': {'stage': 1, 'edible': 'food'}, 'children': []},
            {'name': 'Bite_2', 'mesh': m_b2.finalize(), 'translation': [cx, 0.0, 0.0], 'extras': {'stage': 2, 'edible': 'food'}, 'children': []},
        ],
    }
    entry = {
        'id': 'pleasure_sorbet_goblet',
        'label': 'Pleasure Dome Gilt Coupe of Caves-of-Ice Saffron & Pomegranate Sorbet',
        'hand': 'R',
        'kind': 'tool',
        'glb': 'pieces/props/pleasure_sorbet_goblet.glb',
        'grip': 'wide',
        'upright': [0, 1, 0],
        'point': [0.055, 0.085, 0.001],
        'edible': {'kind': 'food', 'mode': 'eat', 'stages': ['Bite_0', 'Bite_1', 'Bite_2']},
        'people': 'xanadu',
        'culture_label': 'Xanadu',
        'subset': 'Oidong & Xanadu Edible & Drinkable Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return scene, atlas.encode_blobs(), entry


def build_pher_spiced_cacao_cup():
    """#37 pher_spiced_cacao_cup (R, wide, upright:[0,1,0], Sip_0..2): Burnished terracotta-and-gold
       Pher Fair cup with foaming chili-cinnamon spiced drinking chocolate menisci."""
    atlas = PbrAtlas1024()
    # Top Hero: Burnished red-slip Pher terracotta polychrome bands + beaten gold Dalab-Xanadu step-fret!
    atlas.set_hero_base('dalab/god-eye-tiwanaku', tint=(1.12, 0.56, 0.36), contrast=1.18, metallic=0.06,
                        rough_bias=-0.24, rough_scale=0.62, repeat_y=1.5, repeat_x=2.0, half='top')
    tc_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    tc_m = Image.new('L', (512, 512), 20)
    td = ImageDraw.Draw(tc_im)
    tm = ImageDraw.Draw(tc_m)
    gold = (248, 208, 92, 245)
    td.rectangle([0, 0, 512, 46], fill=gold)
    td.rectangle([0, 456, 512, 512], fill=gold)
    tm.rectangle([0, 0, 512, 46], fill=242)
    tm.rectangle([0, 456, 512, 512], fill=242)
    atlas.overlay_hero_art(tc_im, bump_strength=2.8, met_pil=tc_m, rough_val=0.28, half='top')

    # Bottom Hero: Rich velvety whipped dark cacao foam dusted with crimson chili & golden cinnamon!
    atlas.set_hero_base('wood.kundal.abysslac', tint=(0.56, 0.32, 0.20), contrast=0.82, metallic=0.0,
                        rough_bias=-0.42, rough_scale=0.45, repeat_y=1.0, repeat_x=1.0, half='bot')
    cc_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    cd = ImageDraw.Draw(cc_im)
    rng = np.random.default_rng(5505)
    cd.ellipse([12, 12, 500, 500], outline=(198, 138, 92, 235), width=26)
    cd.ellipse([44, 44, 468, 468], outline=(156, 98, 58, 205), width=14)
    for _ in range(56):
        ang = float(rng.uniform(0, 2 * math.pi))
        rad = float(rng.uniform(14, 215))
        bx, by = int(256 + rad * math.cos(ang)), int(256 + rad * math.sin(ang))
        if rng.random() < 0.45:
            # Frothy micro-bubbles around meniscus
            cd.ellipse([bx - 6, by - 6, bx + 6, by + 6], fill=(214, 158, 112, 190))
        else:
            # Red chili & cinnamon specks!
            cd.ellipse([bx - 3, by - 3, bx + 3, by + 3], fill=(196, 38, 22, 235))
    atlas.overlay_hero_art(cc_im, met_val=0.02, rough_val=0.18, bump_strength=2.0, half='bot')

    uv_clay_in = atlas.set_slot(0, 'wood.kundal.abysslac', tint=(0.44, 0.22, 0.14), rough_bias=-0.22)
    uv_gold = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.28, 1.06, 0.52), metallic=0.95, rough_bias=-0.38)

    # Waisted ceremonial Meso-Xanadui cacao goblet (cx = +0.038, y = -0.048 .. +0.058, r_rim = 0.043 m)
    cx = 0.038
    m_vessel = SculptMesh()
    add_lathe(m_vessel, [cx, 0.0, 0.0], 'y', [
        (-0.048, 0.034), (-0.040, 0.036), (-0.018, 0.029), (0.014, 0.036),
        (0.048,  0.042), (0.058, 0.0435),
    ], PbrAtlas1024.UV_HERO_TOP, n_sides=24, cap0=True)
    add_lathe(m_vessel, [cx, 0.0, 0.0], 'y', [
        (0.058, 0.0402), (0.028, 0.0355), (-0.012, 0.0265), (-0.036, 0.0280), (-0.038, 0.0180),
    ], uv_clay_in, n_sides=24, cap1=True, flip=True)
    add_torus_ring(m_vessel, [cx, 0.057, 0.0], 0.0420, 0.0018, 0.0022, uv_gold, axis='y', n_seg=24, n_sides=6)

    children = []
    for s_name, y_lvl, r_lvl, stg in (('Sip_0', 0.048, 0.0390, 0),
                                      ('Sip_1', 0.015, 0.0340, 1),
                                      ('Sip_2', -0.018, 0.0268, 2)):
        ms = SculptMesh()
        add_polar_disc(ms, [0.0, 0.0, 0.0], 'y', r_lvl, PbrAtlas1024.UV_HERO_BOT, n_seg=24, n_rad=3, camber=0.0032)
        children.append({
            'name': s_name,
            'mesh': ms.finalize(),
            'translation': [cx, y_lvl, 0.0],
            'extras': {'stage': stg, 'edible': 'drink'},
            'children': [],
        })

    scene = {'root_name': 'Vessel', 'root_mesh': m_vessel.finalize(), 'children': children}
    entry = {
        'id': 'pher_spiced_cacao_cup',
        'label': 'Pher Fair Terracotta & Gold Cup of Foaming Spiced Cacao',
        'hand': 'R',
        'kind': 'tool',
        'glb': 'pieces/props/pher_spiced_cacao_cup.glb',
        'grip': 'wide',
        'upright': [0, 1, 0],
        'point': [0.071, 0.059, -0.026],
        'edible': {'kind': 'drink', 'mode': 'drink', 'stages': ['Sip_0', 'Sip_1', 'Sip_2']},
        'people': 'xanadu',
        'culture_label': 'Xanadu',
        'subset': 'Oidong & Xanadu Edible & Drinkable Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return scene, atlas.encode_blobs(), entry


def build_pher_cacao_cake_wedge():
    """#38 pher_cacao_cake_wedge (L, wide, Bite_0..2): Stamped grooved Pher cacaocake slab
       eaten down in 3 progressive bite chunks."""
    atlas = PbrAtlas1024()
    # Top Hero: Glossy tempered dark-roast Pher cacaocake bar stamped with break-grooves & 8-spoke cacao-pod seal!
    atlas.set_hero_base('wood.kundal.abysslac', tint=(0.46, 0.25, 0.16), contrast=1.18, metallic=0.04,
                        rough_bias=-0.38, rough_scale=0.45, repeat_y=1.5, repeat_x=1.5, half='top')
    ck_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    cd = ImageDraw.Draw(ck_im)
    groove = (28, 14, 8, 240)
    hi_choc = (128, 76, 48, 195)
    gold_dust = (244, 198, 82, 200)
    cd.rectangle([18, 18, 494, 494], outline=groove, width=14)
    # 3x2 stamped portion break-grooves + embossed cacao pod / wheel stamps!
    cd.line([(256, 18), (256, 494)], fill=groove, width=12)
    for yg in (176, 336):
        cd.line([(18, yg), (494, yg)], fill=groove, width=12)
        cd.line([(18, yg + 8), (494, yg + 8)], fill=hi_choc, width=4)
    for cy_s in (96, 256, 416):
        for cx_s in (136, 376):
            draw_eight_spoke_wheel(cd, cx_s, cy_s, 42, 12, gold_col=hi_choc, accent_col=gold_dust)
    atlas.overlay_hero_art(ck_im, met_val=0.08, rough_val=0.22, bump_strength=4.0, half='top')

    # Bottom Hero: Stone-ground nib-studded spiced dark-chocolate interior crumb face!
    atlas.set_hero_base('cloth.weave.burlap', tint=(0.44, 0.24, 0.16), contrast=1.25, metallic=0.0,
                        rough_bias=0.08, rough_scale=0.88, repeat_y=2.5, repeat_x=2.5, half='bot')
    cr_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    crd = ImageDraw.Draw(cr_im)
    rng = np.random.default_rng(5606)
    for _ in range(80):
        nx, ny = int(rng.integers(16, 496)), int(rng.integers(16, 496))
        col = (28, 12, 8, 235) if rng.random() < 0.6 else (196, 142, 88, 220)
        crd.ellipse([nx - 5, ny - 4, nx + 5, ny + 4], fill=col)
    atlas.overlay_hero_art(cr_im, met_val=0.0, rough_val=0.68, bump_strength=3.6, half='bot')

    uv_underside = atlas.set_slot(0, 'wood.kundal.abysslac', tint=(0.38, 0.20, 0.13), rough_bias=-0.18)

    # Matches ual_consume food envelope on LeftHand (x = 0.018..0.044, y = -0.046..+0.046, z = -0.052..+0.074)!
    z_min, z_max = -0.052, 0.074
    half_w = 0.045

    def eval_cacao(u, s):
        # Chamfered rectangular-wedge cacao slab tapering slightly at u = ±1 so top & bottom edges seal cleanly!
        y = u * half_w * (1.0 - 0.08 * s)
        z = z_min + s * (z_max - z_min)
        edge_env = math.sqrt(max(0.0, 1.0 - (u ** 6))) * math.sin(math.pi * min(0.999, max(0.001, 0.04 + 0.92 * s))) ** 0.35
        # Molded break-ridge undulations at s = 0.33 and s = 0.67
        groove_dip = -0.0022 * (math.exp(-((s - 0.34) / 0.035) ** 2) + math.exp(-((s - 0.67) / 0.035) ** 2))
        x_mid = 0.030
        half_th = max(0.0004, (0.0115 + groove_dip) * edge_env)
        un = 0.5 + 0.48 * u
        vn = np.clip(s, 0.01, 0.99)
        return np.array([x_mid + half_th, y, z]), np.array([x_mid - 0.85 * half_th, y, z]), (un, vn)

    def s_heel(_u):
        return 0.0

    def s_cut2(u):
        return 0.34 - 0.06 * (1.0 - u * u) + 0.016 * math.cos(5.0 * math.pi * u)

    def s_cut1(u):
        return 0.67 - 0.07 * (1.0 - u * u) + 0.018 * math.cos(5.0 * math.pi * u)

    def s_tip(_u):
        return 1.0

    m_b0 = SculptMesh()
    add_bite_stage_patch(m_b0, eval_cacao, s_cut1, s_tip, PbrAtlas1024.UV_HERO_TOP, uv_underside, PbrAtlas1024.UV_HERO_BOT,
                         cap_s0_crumb=True, cap_s1_crumb=False)
    m_b1 = SculptMesh()
    add_bite_stage_patch(m_b1, eval_cacao, s_cut2, s_cut1, PbrAtlas1024.UV_HERO_TOP, uv_underside, PbrAtlas1024.UV_HERO_BOT,
                         cap_s0_crumb=True, cap_s1_crumb=True)
    m_b2 = SculptMesh()
    add_bite_stage_patch(m_b2, eval_cacao, s_heel, s_cut2, PbrAtlas1024.UV_HERO_TOP, uv_underside, PbrAtlas1024.UV_HERO_BOT,
                         cap_s0_crumb=False, cap_s1_crumb=True)

    scene = {
        'root_name': 'FoodRoot',
        'root_mesh': None,
        'children': [
            {'name': 'Bite_0', 'mesh': m_b0.finalize(), 'translation': [0.0, 0.0, 0.0], 'extras': {'stage': 0, 'edible': 'food'}, 'children': []},
            {'name': 'Bite_1', 'mesh': m_b1.finalize(), 'translation': [0.0, 0.0, 0.0], 'extras': {'stage': 1, 'edible': 'food'}, 'children': []},
            {'name': 'Bite_2', 'mesh': m_b2.finalize(), 'translation': [0.0, 0.0, 0.0], 'extras': {'stage': 2, 'edible': 'food'}, 'children': []},
        ],
    }
    entry = {
        'id': 'pher_cacao_cake_wedge',
        'label': 'Pher Stamped Grooved Spiced Cacaocake Slab',
        'hand': 'L',
        'kind': 'tool',
        'glb': 'pieces/props/pher_cacao_cake_wedge.glb',
        'grip': 'wide',
        'edible': {'kind': 'food', 'mode': 'eat', 'stages': ['Bite_0', 'Bite_1', 'Bite_2']},
        'people': 'xanadu_expats',
        'culture_label': 'Xanadu Expats & Dalab Caravan',
        'subset': 'Oidong & Xanadu Edible & Drinkable Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return scene, atlas.encode_blobs(), entry


def build_tungang_bait_tin_open():
    """#39 tungang_bait_tin_open (L, flat, upright:[1,0,0], Bite_0..2): Hinged 0.22 x 0.14 x 0.08 m
       enamel Mara/Tungang miners' bait tin holding a crimped hearth-wax & pale-fungus pasty across Bite_0..2."""
    atlas = PbrAtlas1024()
    # Top Hero: Golden egg-washed crimped miner's pasty crust with vent slits & rope-twist crimp edge!
    atlas.set_hero_base('paper.parchment', tint=(1.08, 0.72, 0.30), contrast=1.22, metallic=0.0,
                        rough_bias=-0.16, rough_scale=0.72, repeat_y=2.0, repeat_x=2.0, half='top')
    ps_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    pd = ImageDraw.Draw(ps_im)
    baked = (168, 86, 22, 210)
    pd.ellipse([20, 20, 492, 492], outline=baked, width=24)
    # 3 diagonal steam-vent slits across the golden pastry dome!
    for yv in (176, 256, 336):
        pd.line([(196, yv - 18), (316, yv + 18)], fill=(78, 34, 12, 235), width=8)
    atlas.overlay_hero_art(ps_im, met_val=0.02, rough_val=0.42, bump_strength=3.0, half='top')

    # Bottom Hero: Savory diced pale cave-fungus, root-tuber & golden herb gravy filling inside the bitten pasty!
    atlas.set_hero_base('plaster.ganch.carved', tint=(0.94, 0.84, 0.64), contrast=1.18, metallic=0.0,
                        rough_bias=0.04, rough_scale=0.82, repeat_y=2.0, repeat_x=2.0, half='bot')
    fl_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    fd = ImageDraw.Draw(fl_im)
    rng = np.random.default_rng(5707)
    fd.rectangle([0, 0, 512, 44], fill=(186, 108, 34, 235))
    fd.rectangle([0, 468, 512, 512], fill=(172, 98, 30, 235))
    for _ in range(65):
        fx, fy = int(rng.integers(24, 488)), int(rng.integers(52, 460))
        col = (238, 232, 214, 235) if rng.random() < 0.55 else ((124, 96, 54, 220) if rng.random() < 0.7 else (76, 128, 52, 220))
        fd.ellipse([fx - 9, fy - 6, fx + 9, fy + 6], fill=col)
    atlas.overlay_hero_art(fl_im, met_val=0.0, rough_val=0.52, bump_strength=3.4, half='bot')

    uv_enamel = atlas.set_slot(0, 'glazier/vein-register', tint=(0.45, 0.78, 1.25), contrast=1.18, metallic=0.18, rough_bias=-0.34)
    uv_tin_in = atlas.set_slot(1, 'metal.paktong.brushed', tint=(1.08, 1.12, 1.16), metallic=0.90, rough_bias=-0.26)
    uv_brass = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.22, 1.00, 0.52), metallic=0.92, rough_bias=-0.32)
    uv_parch = atlas.set_slot(3, 'paper.parchment', tint=(0.98, 0.90, 0.72), rough_bias=0.05)

    # Node 0 (BaitTin): Permanent 0.22 m (Z) x 0.14 m (Y) chipped Order-blue enamel miner's bait tin resting on open LeftHand palm (+X up),
    # with its hinged lid swung open at -Y so the steaming pasty sits proudly in the tin!
    m_tin = SculptMesh()
    tz, ty, wall = 0.210, 0.132, 0.005
    # Lower tin floor & 4 walls (x = 0.004 .. 0.038)
    add_oriented_box(m_tin, [0.0065, 0.0, 0.0], [0.005, ty, tz], uv_enamel, subdiv=2)
    add_oriented_box(m_tin, [0.0095, 0.0, 0.0], [0.002, ty - 0.012, tz - 0.012], uv_parch, subdiv=2)
    add_oriented_box(m_tin, [0.022,  0.5 * (ty - wall), 0.0], [0.032, wall, tz], uv_enamel, subdiv=2)
    add_oriented_box(m_tin, [0.022, -0.5 * (ty - wall), 0.0], [0.032, wall, tz], uv_enamel, subdiv=2)
    add_oriented_box(m_tin, [0.022, 0.0,  0.5 * (tz - wall)], [0.032, ty, wall], uv_enamel, subdiv=2)
    add_oriented_box(m_tin, [0.022, 0.0, -0.5 * (tz - wall)], [0.032, ty, wall], uv_enamel, subdiv=2)
    # Brass front latch clasp on +Y wall & piano hinge barrel on -Y wall
    add_oriented_box(m_tin, [0.026, 0.5 * ty + 0.003, 0.0], [0.018, 0.006, 0.028], uv_brass)
    add_lathe(m_tin, [0.038, -0.5 * ty, 0.0], 'z', [(-0.085, 0.004), (0.085, 0.004)], uv_brass, n_sides=10, cap0=True, cap1=True)

    # Hinged domed enamel lid swung open by 112 deg off the -Y hinge!
    R_lid = rot_z(68.0)
    p_hinge = np.array([0.038, -0.5 * ty, 0.0])
    add_oriented_box(m_tin, p_hinge + R_lid @ np.array([0.010, -0.5 * ty * 0.86, 0.0]),
                     [0.018, ty * 0.86, tz * 0.96],
                     {'default': uv_enamel, '-x': uv_tin_in}, R=R_lid, subdiv=2)

    # Children Bite_0..2: Plump D-shaped crimped miner's pasty nestled inside the open tin (x = 0.011 .. 0.056, z = -0.088 .. +0.088)!
    z_p0, z_p1 = -0.086, 0.086

    def eval_pasty(u, s):
        # D-shaped pasty planform: curved belly toward +Y, thick rope-crimped welt ridge along u ~ +1!
        z_rel = (2.0 * s - 1.0) * 0.086
        w_env = math.sqrt(max(0.0, 1.0 - (z_rel / 0.088) ** 2))
        y = u * 0.050 * w_env
        z = z_rel
        dome = math.sqrt(max(0.0, 1.0 - u * u)) * w_env
        crimp = 0.0045 * max(0.0, u) * (0.6 + 0.4 * math.cos(22.0 * math.pi * s)) * w_env
        x_base = 0.012
        x_top = x_base + 0.038 * dome + crimp
        x_bot = x_base + 0.002 * (1.0 - dome)
        un = 0.5 + 0.48 * u
        vn = np.clip(s, 0.01, 0.99)
        return np.array([x_top, y, z]), np.array([x_bot, y, z]), (un, vn)

    def s_pback(_u):
        return 0.0

    def s_pcut2(u):
        return 0.34 - 0.06 * (1.0 - u * u) + 0.016 * math.cos(5.0 * math.pi * u)

    def s_pcut1(u):
        return 0.67 - 0.07 * (1.0 - u * u) + 0.018 * math.cos(5.0 * math.pi * u)

    def s_pfront(_u):
        return 1.0

    m_b0 = SculptMesh()
    add_bite_stage_patch(m_b0, eval_pasty, s_pcut1, s_pfront, PbrAtlas1024.UV_HERO_TOP, uv_parch, PbrAtlas1024.UV_HERO_BOT,
                         cap_s0_crumb=True, cap_s1_crumb=False)
    m_b1 = SculptMesh()
    add_bite_stage_patch(m_b1, eval_pasty, s_pcut2, s_pcut1, PbrAtlas1024.UV_HERO_TOP, uv_parch, PbrAtlas1024.UV_HERO_BOT,
                         cap_s0_crumb=True, cap_s1_crumb=True)
    m_b2 = SculptMesh()
    add_bite_stage_patch(m_b2, eval_pasty, s_pback, s_pcut2, PbrAtlas1024.UV_HERO_TOP, uv_parch, PbrAtlas1024.UV_HERO_BOT,
                         cap_s0_crumb=False, cap_s1_crumb=True)

    scene = {
        'root_name': 'BaitTin',
        'root_mesh': m_tin.finalize(),
        'children': [
            {'name': 'Bite_0', 'mesh': m_b0.finalize(), 'translation': [0.0, 0.004, 0.0], 'extras': {'stage': 0, 'edible': 'food'}, 'children': []},
            {'name': 'Bite_1', 'mesh': m_b1.finalize(), 'translation': [0.0, 0.004, 0.0], 'extras': {'stage': 1, 'edible': 'food'}, 'children': []},
            {'name': 'Bite_2', 'mesh': m_b2.finalize(), 'translation': [0.0, 0.004, 0.0], 'extras': {'stage': 2, 'edible': 'food'}, 'children': []},
        ],
    }
    entry = {
        'id': 'tungang_bait_tin_open',
        'label': 'Tungang & Mara Hinged Enamel Miners Bait Tin & Crimped Fungus Pasty',
        'hand': 'L',
        'kind': 'tool',
        'glb': 'pieces/props/tungang_bait_tin_open.glb',
        'grip': 'flat',
        'upright': [1, 0, 0],
        'edible': {'kind': 'food', 'mode': 'eat', 'stages': ['Bite_0', 'Bite_1', 'Bite_2']},
        'people': 'glaziers',
        'culture_label': 'Laitwal Glaziers',
        'subset': 'Oidong & Xanadu Edible & Drinkable Props',
        'src': 'procedural_pbr_xanadu_oidong',
    }
    return scene, atlas.encode_blobs(), entry


# ==============================================================================
# Complete peoples_hold_updates Mapping (Curing All hold:null & Mis-Equipped Tiers)
# ==============================================================================
PEOPLES_HOLD_UPDATES = {
    'xanadu': {
        'town': {'R': 'xan_hand_mani_wheel'},
        'guild': {'R': 'strongbow_porter_yoke'},
        'rich': {'R': 'celadon_tea_bowl', 'L': 'viridian_tea_tray'},
        'magnate': {'R': 'pher_spiced_cacao_cup', 'L': 'split_tally_stick'},
        'priest': {'R': 'xan_hand_mani_wheel', 'L': 'azure_wax_tablet_diptych'},
        'pleasure': {'R': 'xan_santur_mallets', 'L': 'pleasure_banquet_tray'},
        'vizier': {'R': 'xan_vizier_decree_seal', 'L': 'azure_wax_tablet_diptych'},
        'sultan_court': {'R': 'xan_vizier_decree_seal', 'L': 'pleasure_banquet_tray'},
        'monk_crimson': {'R': 'crimson_speculum_spyglass'},
        'monk_beacon': {'R': 'crimson_speculum_spyglass', 'L': 'moonglass_pane'},
        'monk_viridian': {'R': 'celadon_tea_bowl', 'L': 'viridian_tea_tray'},
        'monk_iridescent': {'R': 'iridescent_opal_prism', 'L': 'moonglass_pane'},
        'monk_azure': {'R': 'azure_hooded_keeper_lamp', 'L': 'azure_wax_tablet_diptych'},
        'monk_violet_storm': {'R': 'azure_lotus_dream_cup', 'L': 'xan_rabab_lute'},
        'monk_white_lily': {'R': 'white_lily_nushtar_lancet', 'L': 'poppy_sap_bowl'},
        'house_golden_tears': {'R': 'xan_qud_die_hammer', 'L': 'xan_batea_gold_pan'},
        'house_rare_devisers': {'R': 'hist_lead_relic_caddy', 'L': 'azure_wax_tablet_diptych'},
        'house_two_horns': {'R': 'twins_glyptodont_goad', 'L': 'split_tally_stick'},
        'mint_assessor': {'R': 'xan_qud_die_hammer', 'L': 'xan_mint_assay_balance'},
        'glazier_mara': {'R': 'glazier_opal_click_wheel', 'L': 'moonglass_pane'},
        'lake_boatman': {'R': 'azure_hooded_keeper_lamp'},
        'koldlod_miner': {'R': 'glazier_potch_wire_saw', 'L': 'xan_batea_gold_pan'},
        'pc_floral_envoy': {'R': 'pleasure_sorbet_goblet', 'L': 'xan_rabab_lute'},
    },
    'xanadu_expats': {
        'xan_yuni_envoy': {'R': 'soundgrid_stylus', 'L': 'azure_wax_tablet_diptych'},
        'xan_geo_concession': {'R': 'glazier_potch_wire_saw', 'L': 'tungang_bait_tin_open'},
        'xan_izani_banker': {'R': 'xan_qud_die_hammer', 'L': 'xan_mint_assay_balance'},
        'xan_dalab_envoy': {'R': 'pher_spiced_cacao_cup', 'L': 'pher_cacao_cake_wedge'},
        'xan_glazier_steward': {'R': 'glazier_opal_click_wheel', 'L': 'split_tally_stick'},
        'xan_glazier_cutter': {'R': 'glazier_potch_wire_saw', 'L': 'moonglass_pane'},
        'xan_saffron_prismarch': {'R': 'xan_hand_mani_wheel', 'L': 'hist_pecha_sutra_bundle'},
        'xan_pearl_comprador': {'R': 'celadon_tea_bowl', 'L': 'xan_mint_assay_balance'},
        'xan_citadel_envoy': {'R': 'xan_vizier_decree_seal'},
    },
    'historians': {
        'cham': {'R': 'hist_cham_phurba', 'L': 'hist_cham_damaru'},
        'novice': {'R': 'oidong_butter_tea_bowl', 'L': 'hist_pecha_sutra_bundle'},
        'monk': {'R': 'xan_hand_mani_wheel', 'L': 'hist_pecha_sutra_bundle'},
        'servant': {'R': 'hist_courtyard_broom'},
        'elder': {'R': 'oidong_butter_tea_bowl', 'L': 'hist_pecha_sutra_bundle'},
        'abbot_chronicler': {'R': 'soundgrid_stylus', 'L': 'hist_pecha_sutra_bundle'},
        'printer_artisan': {'R': 'hist_ink_brayer', 'L': 'hist_woodblock_matrix'},
        'oidong_courier': {'R': 'hist_courier_seal_baton'},
        'listener': {'R': 'hist_acoustic_ear_horn', 'L': 'azure_wax_tablet_diptych'},
        'keeper': {'R': 'hist_lead_relic_caddy'},
        'maritime_almanacker': {'R': 'hist_gimbal_hourglass', 'L': 'azure_wax_tablet_diptych'},
        'astronomer_monk': {'R': 'iridescent_opal_prism', 'L': 'hist_pecha_sutra_bundle'},
        'lu_tze_melon_monk': {'R': 'hist_courtyard_broom'},
        'cartographer': {'R': 'crimson_speculum_spyglass', 'L': 'azure_wax_tablet_diptych'},
        'agent': {'R': 'hist_courier_seal_baton', 'L': 'split_tally_stick'},
        'verge_chronicler': {'R': 'soundgrid_stylus', 'L': 'hist_pecha_sutra_bundle'},
        'puna_excavator': {'R': 'hist_lead_relic_caddy', 'L': 'tungang_bait_tin_open'},
        'ria_expeditionary': {'R': 'crimson_speculum_spyglass', 'L': 'hist_pecha_sutra_bundle'},
        'lux_envoy': {'R': 'celadon_tea_bowl', 'L': 'hist_pecha_sutra_bundle'},
        'tethis_diver': {'R': 'hist_gimbal_hourglass'},
        'voth_underground': {'R': 'azure_hooded_keeper_lamp', 'L': 'hist_pecha_sutra_bundle'},
        'skywatch_visiting_scholar': {'R': 'hist_gimbal_hourglass', 'L': 'hist_pecha_sutra_bundle'},
    },
    'glaziers': {
        'xan_glazier_steward': {'R': 'glazier_opal_click_wheel', 'L': 'tungang_bait_tin_open'},
        'xan_glazier_cutter': {'R': 'glazier_potch_wire_saw', 'L': 'moonglass_pane'},
    },
    'catch_twins_caravaneers': {
        'two_horns_guide': {'R': 'twins_glyptodont_goad', 'L': 'split_tally_stick'},
        'jabal_salt_syndic': {'R': 'oidong_butter_tea_bowl', 'L': 'xan_mint_assay_balance'},
        'jabal_camel_drover': {'R': 'twins_glyptodont_goad'},
        'geo_convoy_blaster': {'R': 'azure_hooded_keeper_lamp', 'L': 'tungang_bait_tin_open'},
        'stair_oasis_bailiff': {'R': 'soundgrid_stylus', 'L': 'split_tally_stick'},
        'stair_bore_diver': {'R': 'azure_hooded_keeper_lamp'},
        'gills_salt_peddler': {'R': 'strongbow_porter_yoke', 'L': 'split_tally_stick'},
    },
}


# ==============================================================================
# PBR Software Renderer & Multi-Angle / Detach / Edible Contact Sheet
# ==============================================================================
def _view_matrix_for_prop(entry, secondary=False):
    pid = entry['id']
    if pid == 'pher_cacao_cake_wedge':
        base = np.array([[0, 1, 0], [0, 0, 1], [1, 0, 0]], dtype=float)
        return (rot_x(-52) @ rot_z(28) @ base) if secondary else (rot_x(-34) @ rot_z(-24) @ base)
    if pid == 'strongbow_porter_yoke':
        # Pole along Y, bales hanging along +Z -> map +Z to screen down (-Y) and Y across X!
        base = np.array([[0, 1, 0], [0, 0, -1], [-1, 0, 0]], dtype=float)
        return (rot_x(26) @ rot_y(32) @ base) if secondary else (rot_x(18) @ rot_y(-22) @ base)
    if entry.get('upright') == [1, 0, 0]:
        # +X is top face on open palm -> tilt toward viewer!
        base = np.array([[0, 1, 0], [0, 0, 1], [1, 0, 0]], dtype=float)
        return (rot_x(-22) @ rot_y(34) @ base) if secondary else (rot_x(-30) @ rot_z(-18) @ base)
    if entry.get('upright') == [0, 1, 0]:
        return (rot_x(34) @ rot_y(42)) if secondary else (rot_x(24) @ rot_y(-32))
    if pid in ('xan_rabab_lute', 'hist_cham_damaru'):
        base = rot_y(-72)
        return (rot_x(16) @ rot_y(38)) if secondary else (rot_x(14) @ base)
    return (rot_z(24) @ rot_x(22) @ rot_y(52)) if secondary else (rot_z(-34) @ rot_x(18) @ rot_y(-58))


def rasterize_pbr_rgba(scene_spec, tex_blobs, R_view, out_size=220, hidden_names=None, ref_bounds=None):
    """High-supersampled PBR software rasterizer with AO, roughness specular, metallic tint & emissive."""
    P, N, UV, T = flatten_scene_meshes(scene_spec, hidden_names=hidden_names, pose_tassels_down=True)
    if len(T) == 0:
        return Image.new('RGBA', (out_size, out_size), (0, 0, 0, 0))
    SS = int(out_size * 1.55)
    P_v = P @ R_view.T
    N_v = N @ R_view.T

    if ref_bounds is not None:
        lo, hi = ref_bounds
    else:
        lo, hi = P_v.min(0), P_v.max(0)
    ctr = 0.5 * (lo + hi)
    P_v = P_v - ctr
    span = max(1e-4, max(hi[0] - lo[0], hi[1] - lo[1]))
    scale = (SS * 0.86) / span
    sx = P_v[:, 0] * scale + SS * 0.5
    sy = -P_v[:, 1] * scale + SS * 0.5
    sz = P_v[:, 2] * scale

    tex_arr = np.asarray(tex_blobs['base_pil'].convert('RGB'), dtype=np.float32)
    mr_arr = np.asarray(tex_blobs['mr_pil'].convert('RGB'), dtype=np.float32) / 255.0
    nrm_arr = np.asarray(tex_blobs['nrm_pil'].convert('RGB'), dtype=np.float32) / 255.0
    em_arr = np.asarray(tex_blobs['emissive_pil'].convert('RGB'), dtype=np.float32) if 'emissive_pil' in tex_blobs else None
    th, tw = tex_arr.shape[:2]

    l_key = np.array([0.38, 0.54, 0.75], dtype=np.float32)
    l_key /= np.linalg.norm(l_key)
    l_fill = np.array([-0.56, -0.18, 0.54], dtype=np.float32)
    l_fill /= np.linalg.norm(l_fill)
    l_rim = np.array([0.0, 0.78, -0.62], dtype=np.float32)
    v_dir = np.array([0.0, 0.0, 1.0], dtype=np.float32)
    h_vec = l_key + v_dir
    h_vec /= np.linalg.norm(h_vec)

    t0, t1, t2 = T[:, 0], T[:, 1], T[:, 2]
    z_avg = (sz[t0] + sz[t1] + sz[t2]) / 3.0
    order = np.argsort(z_avg)

    img_buf = np.zeros((SS, SS, 4), dtype=np.uint8)
    z_buf = np.full((SS, SS), -1e9, dtype=np.float32)

    for idx in order:
        i0, i1, i2 = t0[idx], t1[idx], t2[idx]
        x0, y0, z0 = sx[i0], sy[i0], sz[i0]
        x1, y1, z1 = sx[i1], sy[i1], sz[i1]
        x2, y2, z2 = sx[i2], sy[i2], sz[i2]
        ix0 = max(0, int(min(x0, x1, x2)))
        ix1 = min(SS - 1, int(max(x0, x1, x2)) + 1)
        iy0 = max(0, int(min(y0, y1, y2)))
        iy1 = min(SS - 1, int(max(y0, y1, y2)) + 1)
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

        pu = np.clip(wh0 * UV[i0, 0] + wh1 * UV[i1, 0] + wh2 * UV[i2, 0], 0.0, 1.0)
        pv = np.clip(wh0 * UV[i0, 1] + wh1 * UV[i1, 1] + wh2 * UV[i2, 1], 0.0, 1.0)
        tx = np.clip((pu * (tw - 1)).astype(int), 0, tw - 1)
        ty = np.clip((pv * (th - 1)).astype(int), 0, th - 1)

        # Apply subtle normal-map perturbation in view space
        nm_s = nrm_arr[ty, tx] * 2.0 - 1.0
        nx = nx + 0.32 * nm_s[:, 0]
        ny = ny + 0.32 * nm_s[:, 1]
        nlen = np.maximum(np.sqrt(nx * nx + ny * ny + nz * nz), 1e-6)
        nx, ny, nz = nx / nlen, ny / nlen, nz / nlen
        flip_m = nz < 0
        nx = np.where(flip_m, -nx, nx)
        ny = np.where(flip_m, -ny, ny)
        nz = np.where(flip_m, -nz, nz)

        base_c = tex_arr[ty, tx]
        mr_c = mr_arr[ty, tx]
        ao = mr_c[:, 0:1]
        rgh = mr_c[:, 1:2]
        met = mr_c[:, 2:3]

        ndotl1 = np.clip(nx * l_key[0] + ny * l_key[1] + nz * l_key[2], 0.0, 1.0)[:, None]
        ndotl2 = np.clip(nx * l_fill[0] + ny * l_fill[1] + nz * l_fill[2], 0.0, 1.0)[:, None]
        ndotrim = np.clip(nx * l_rim[0] + ny * l_rim[1] + nz * l_rim[2], 0.0, 1.0)[:, None]
        ndoth = np.clip(nx * h_vec[0] + ny * h_vec[1] + nz * h_vec[2], 0.0, 1.0)[:, None]

        diff = (0.34 + 0.62 * ndotl1 + 0.24 * ndotl2 + 0.14 * ndotrim) * ao
        shininess = np.clip(5.0 + 54.0 * ((1.0 - rgh) ** 2), 5.0, 64.0)
        spec_str = (0.14 + 0.72 * met) * (1.0 - 0.65 * rgh)
        spec = (ndoth ** shininess) * spec_str * 255.0
        spec_col = spec * (1.0 - 0.65 * met + 0.65 * met * (base_c / 255.0))

        lit = base_c * diff + spec_col
        if em_arr is not None:
            lit = lit + em_arr[ty, tx] * 0.75
        rgb = np.clip(lit, 0.0, 255.0).astype(np.uint8)
        c_slice = img_buf[iy0:iy1 + 1, ix0:ix1 + 1]
        c_slice[hit, :3] = rgb
        c_slice[hit, 3] = 255

    return Image.fromarray(img_buf, 'RGBA').resize((out_size, out_size), Image.LANCZOS)


def render_verification_contact_sheet(out_png, built_records):
    """Render comprehensive multi-angle + Slot_* detach + Sip_*/Bite_* progression contact sheet."""
    COLS = 8
    ROWS = 5  # 40 cells for 39 props
    CELL_W = 340
    CELL_H = 236
    PAD = 18
    W = PAD * 2 + COLS * CELL_W
    # Top header (70) + 5 rows of all 39 props + Slot_* Detach strip (310) + Edible 4-stage strip (460)
    H = 74 + ROWS * CELL_H + 320 + 490

    sheet = Image.new('RGB', (W, H), (20, 23, 30))
    dr = ImageDraw.Draw(sheet)
    try:
        f_title = ImageFont.truetype('arialbd.ttf', 24)
        f_sub = ImageFont.truetype('arialbd.ttf', 15)
        f_sm = ImageFont.truetype('arial.ttf', 13)
    except Exception:
        f_title = f_sub = f_sm = ImageFont.load_default()

    dr.text((PAD, 18),
            "Oidong, High Rift & Xanadu Wave-1 Hand Props — All 39 Bespoke 1K PBR Props (Multi-Angle + Slot_* Detach + Sip_*/Bite_* Stages)",
            fill=(244, 224, 158), font=f_title)
    dr.text((PAD, 48),
            "1.0 unit = 1.00 m  |  1024x1024 baseColor + metallicRoughness + normal (+ emissive)  |  Verlet 3-Node Tassel_0 -> Tassel_0_tip  |  Zero NaNs",
            fill=(168, 184, 206), font=f_sm)

    # 1. Main 39-Prop Multi-Angle Catalog Grid
    y_grid0 = 74
    for idx, rec in enumerate(built_records):
        col = idx % COLS
        row = idx // COLS
        x0 = PAD + col * CELL_W
        y0 = y_grid0 + row * CELL_H
        dr.rounded_rectangle([x0 + 4, y0 + 4, x0 + CELL_W - 4, y0 + CELL_H - 4],
                             radius=8, fill=(30, 35, 45), outline=(64, 74, 94), width=2)

        entry = rec['entry']
        scene = rec['scene']
        blobs = rec['blobs']
        R1 = _view_matrix_for_prop(entry, secondary=False)
        R2 = _view_matrix_for_prop(entry, secondary=True)
        im_main = rasterize_pbr_rgba(scene, blobs, R1, out_size=178)
        im_alt = rasterize_pbr_rgba(scene, blobs, R2, out_size=122)
        sheet.paste(im_main, (x0 + 10, y0 + 28), im_main)
        sheet.paste(im_alt, (x0 + 204, y0 + 58), im_alt)

        pid = entry['id']
        dr.text((x0 + 12, y0 + 8), f"#{idx + 1:02d} {pid}", fill=(246, 232, 184), font=f_sub)
        badges = []
        if 'slots' in entry:
            badges.append(f"slots:{len(entry['slots'])}")
        if 'edible' in entry:
            badges.append(entry['edible']['stages'][0].split('_')[0] + 'x3')
        if any(c['name'] == 'Tassel_0' for c in scene['children']):
            badges.append("Tassel_0")
        tag_str = f"{entry['hand']}·{entry['grip']} | {rec['tris']}t" + (f" | {'+'.join(badges)}" if badges else "")
        dr.text((x0 + 12, y0 + CELL_H - 22), tag_str, fill=(148, 198, 236), font=f_sm)

    # 2. Detachable Slot_* Carrier Before / After Strip (All 6 Carrier Props!)
    y_slot0 = y_grid0 + ROWS * CELL_H + 14
    dr.text((PAD, y_slot0),
            "Detachable Slot_* Carrier Verification (Left: Full Loaded Carrier  ->  Right: Slot_* Detached / Empty Vessel)",
            fill=(244, 214, 128), font=f_sub)
    carriers = [r for r in built_records if 'slots' in r['entry']]
    cw_s = (W - PAD * 2) // len(carriers)
    for ci, rec in enumerate(carriers):
        x0 = PAD + ci * cw_s
        y0 = y_slot0 + 26
        dr.rounded_rectangle([x0 + 4, y0, x0 + cw_s - 4, y0 + 272],
                             radius=8, fill=(28, 36, 42), outline=(72, 118, 108), width=2)
        entry = rec['entry']
        R_v = _view_matrix_for_prop(entry, secondary=False)
        P_full, _, _, _ = flatten_scene_meshes(rec['scene'], pose_tassels_down=True)
        Pv_f = P_full @ R_v.T
        ref_b = (Pv_f.min(0), Pv_f.max(0))
        im_full = rasterize_pbr_rgba(rec['scene'], rec['blobs'], R_v, out_size=196, ref_bounds=ref_b)
        slot_keys = list(entry['slots'].keys())
        im_empty = rasterize_pbr_rgba(rec['scene'], rec['blobs'], R_v, out_size=196, hidden_names=slot_keys, ref_bounds=ref_b)
        sheet.paste(im_full, (x0 + 10, y0 + 34), im_full)
        sheet.paste(im_empty, (x0 + cw_s // 2 + 2, y0 + 34), im_empty)
        dr.text((x0 + 12, y0 + 8), entry['id'], fill=(238, 244, 218), font=f_sub)
        dr.text((x0 + 12, y0 + 244), "Slots: " + ", ".join(slot_keys), fill=(154, 216, 188), font=f_sm)

    # 3. Progressive Consumables Strip (All 7 Sip_0..2 & Bite_0..2 Props Across All 4 Stages: Step 0, 1, 2, 3 Empty!)
    y_ed0 = y_slot0 + 312
    dr.text((PAD, y_ed0),
            "Progressive Consumable Sip_0..2 & Bite_0..2 Verification (4 Stages Each: 100% Full -> 67% -> 33% -> 0% Empty)",
            fill=(244, 214, 128), font=f_sub)
    edibles = [r for r in built_records if 'edible' in r['entry']]
    cw_e = (W - PAD * 2) // len(edibles)
    for ei, rec in enumerate(edibles):
        x0 = PAD + ei * cw_e
        y0 = y_ed0 + 26
        dr.rounded_rectangle([x0 + 4, y0, x0 + cw_e - 4, y0 + 436],
                             radius=8, fill=(36, 30, 42), outline=(124, 88, 136), width=2)
        entry = rec['entry']
        ed = entry['edible']
        stages = ed['stages']
        is_drink = (ed['kind'] == 'drink')
        R_v = _view_matrix_for_prop(entry, secondary=False)
        # Compute stable reference bounds from step 0 so meniscus / bite progression stays locked in frame!
        hide0 = [s for k, s in enumerate(stages) if k != 0] if is_drink else []
        P_s0, _, _, _ = flatten_scene_meshes(rec['scene'], hidden_names=hide0, pose_tassels_down=True)
        Pv_0 = P_s0 @ R_v.T
        ref_b = (Pv_0.min(0), Pv_0.max(0))
        dr.text((x0 + 10, y0 + 8), entry['id'], fill=(248, 226, 244), font=f_sub)

        # Render 2x2 mini-grid of steps 0, 1, 2, 3 (empty) inside the card!
        for step_k in range(4):
            if is_drink:
                hidden = [s for idx_s, s in enumerate(stages) if idx_s != step_k] if step_k < len(stages) else list(stages)
            else:
                hidden = stages[:step_k]
            im_st = rasterize_pbr_rgba(rec['scene'], rec['blobs'], R_v, out_size=172, hidden_names=hidden, ref_bounds=ref_b)
            gx = x0 + 12 + (step_k % 2) * (cw_e // 2 - 6)
            gy = y0 + 34 + (step_k // 2) * 194
            sheet.paste(im_st, (gx, gy), im_st)
            lbl_st = (stages[step_k] if step_k < len(stages) else "Empty (0%)")
            dr.text((gx + 8, gy + 168), f"Step {step_k}: {lbl_st}", fill=(208, 182, 226), font=f_sm)

    os.makedirs(os.path.dirname(out_png), exist_ok=True)
    sheet.save(out_png, 'PNG', optimize=True)


# ==============================================================================
# Strict glTF 2.0 Binary Read-Back Verifier
# ==============================================================================
def verify_written_glb(glb_path, entry):
    assert os.path.isfile(glb_path), f"Missing GLB: {glb_path}"
    fsize = os.path.getsize(glb_path)
    assert fsize > 2048, f"{glb_path}: size {fsize} <= 2048 bytes!"
    j, b = glbio.read_glb(open(glb_path, 'rb').read())
    assert j['asset']['version'] == '2.0'
    node_by_name = {n['name']: n for n in j['nodes']}

    # Verify all mesh attributes are finite (0 NaNs)
    tot_tris = 0
    for m in j['meshes']:
        for p in m['primitives']:
            for attr in ('POSITION', 'NORMAL', 'TEXCOORD_0'):
                arr = glbio.accessor(j, b, p['attributes'][attr])
                assert np.isfinite(arr).all(), f"{glb_path}: NaN/Inf in {attr}!"
            idx = glbio.accessor(j, b, p['indices'])
            tot_tris += len(idx) // 3

    # Verify Slot_* nodes
    for slot_name, mapped_id in entry.get('slots', {}).items():
        assert slot_name in node_by_name, f"{glb_path}: missing Slot node {slot_name}!"
        assert node_by_name[slot_name].get('extras', {}).get('prop_id') == mapped_id

    # Verify Sip_* / Bite_* nodes
    for st_name in entry.get('edible', {}).get('stages', []):
        assert st_name in node_by_name, f"{glb_path}: missing edible stage node {st_name}!"

    # Verify Tassel_0 -> Tassel_0_tip Verlet contract
    if 'Tassel_0' in node_by_name:
        t0 = node_by_name['Tassel_0']
        assert 'Tassel_0_tip' in node_by_name, f"{glb_path}: Tassel_0 without Tassel_0_tip!"
        tip_idx = [i for i, n in enumerate(j['nodes']) if n['name'] == 'Tassel_0_tip'][0]
        assert tip_idx in t0.get('children', []), f"{glb_path}: Tassel_0_tip not child of Tassel_0!"
        l1 = t0.get('extras', {}).get('l1', 0)
        l2 = t0.get('extras', {}).get('l2', 0)
        tip_tr = node_by_name['Tassel_0_tip'].get('translation', [0, 0, 0])
        assert l1 > 0.01 and l2 > 0.01 and abs(tip_tr[2] - l1) < 1e-4, f"{glb_path}: invalid tassel l1/l2/tip.z!"

    return fsize, tot_tris


# ==============================================================================
# Main Build Entrypoint (All 39 Wave-1 Props)
# ==============================================================================
BUILDERS = [
    # 1A: Decree, Prismarchy & Eight-Order Ritual / Watch Props (11)
    build_xan_hand_mani_wheel,
    build_glazier_opal_click_wheel,
    build_azure_hooded_keeper_lamp,
    build_azure_wax_tablet_diptych,
    build_soundgrid_stylus,
    build_iridescent_opal_prism,
    build_crimson_speculum_spyglass,
    build_white_lily_nushtar_lancet,
    build_poppy_sap_bowl,
    build_hist_cham_phurba,
    build_hist_cham_damaru,
    # 1B: Oidong / Longsong Scholarly, Printing, Courier & Containment Props (8)
    build_hist_woodblock_matrix,
    build_hist_ink_brayer,
    build_hist_pecha_sutra_bundle,
    build_hist_lead_relic_caddy,
    build_hist_acoustic_ear_horn,
    build_hist_courier_seal_baton,
    build_hist_gimbal_hourglass,
    build_hist_courtyard_broom,
    # 1C: Court, Musical, Mint, Glazier, Mining & Detachable Slot_* Trade Props (13)
    build_xan_santur_mallets,
    build_xan_rabab_lute,
    build_xan_vizier_decree_seal,
    build_xan_mint_assay_balance,
    build_xan_qud_die_hammer,
    build_xan_batea_gold_pan,
    build_glazier_potch_wire_saw,
    build_moonglass_pane,
    build_twins_glyptodont_goad,
    build_split_tally_stick,
    build_viridian_tea_tray,
    build_pleasure_banquet_tray,
    build_strongbow_porter_yoke,
    # 1D: Progressive Consumables Sip_0..2 & Bite_0..2 (7)
    build_oidong_butter_tea_bowl,
    build_celadon_tea_bowl,
    build_azure_lotus_dream_cup,
    build_pleasure_sorbet_goblet,
    build_pher_spiced_cacao_cup,
    build_pher_cacao_cake_wedge,
    build_tungang_bait_tin_open,
]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--contact-sheet', default=None, help='Optional path to output multi-angle verification PNG')
    args = ap.parse_args()

    os.makedirs(OUT_PROPS, exist_ok=True)
    os.makedirs(os.path.dirname(OUT_MANIFEST), exist_ok=True)

    manifest_props = []
    built_records = []
    prop_hand_by_id = {}
    total_bytes = 0
    total_tris = 0

    print(f"=== Building {len(BUILDERS)} Wave-1 Oidong, High Rift & Xanadu 1K PBR Hand Props ===")
    for idx, build_fn in enumerate(BUILDERS, 1):
        scene_spec, blobs, entry = build_fn()
        pid = entry['id']
        assert pid not in prop_hand_by_id, f"Duplicate prop ID: {pid}"
        prop_hand_by_id[pid] = entry['hand']

        P_all, _, _, T_all = flatten_scene_meshes(scene_spec)
        n_tris = len(T_all)
        assert 400 <= n_tris <= 4500, f"{pid}: triangle count {n_tris} outside [400, 4500]!"

        glb_path = os.path.join(OUT_PROPS, f"{pid}.glb")
        write_bespoke_prop_glb(glb_path, pid, scene_spec, blobs)
        fsize, v_tris = verify_written_glb(glb_path, entry)
        assert v_tris == n_tris
        total_bytes += fsize
        total_tris += n_tris

        manifest_props.append(entry)
        built_records.append({
            'entry': entry,
            'scene': scene_spec,
            'blobs': blobs,
            'tris': n_tris,
            'bytes': fsize,
        })

        lo = P_all.min(0).round(3).tolist()
        hi = P_all.max(0).round(3).tolist()
        c_names = []
        for ch in scene_spec['children']:
            if ch.get('children'):
                c_names.append(f"{ch['name']}->{ch['children'][0]['name']}")
            else:
                c_names.append(ch['name'])
        nodes_str = scene_spec['root_name'] + (f" [{', '.join(c_names)}]" if c_names else "")
        print(f"  {idx:02d}. {pid:28s} | {entry['hand']} | {entry['grip']:5s} | {n_tris:4d} tris | {fsize // 1024:4d} KB | {nodes_str} | {lo}..{hi}")

    # Validate every peoples_hold_updates reference against built prop IDs & hand side!
    n_tier_updates = 0
    for cult, tmap in PEOPLES_HOLD_UPDATES.items():
        for tier_id, hold_spec in tmap.items():
            n_tier_updates += 1
            for h_side, ref_pid in hold_spec.items():
                assert ref_pid in prop_hand_by_id, f"{cult}:{tier_id} references unknown prop {ref_pid}!"
                assert prop_hand_by_id[ref_pid] == h_side, (
                    f"Hand mismatch on {cult}:{tier_id}: {ref_pid} has hand={prop_hand_by_id[ref_pid]} != {h_side}!"
                )

    manifest_data = {
        'props': manifest_props,
        'peoples_hold_updates': PEOPLES_HOLD_UPDATES,
    }
    with open(OUT_MANIFEST, 'w', encoding='utf-8', newline='\n') as f:
        json.dump(manifest_data, f, indent=2)

    print(f"=== Verified {len(manifest_props)} GLBs ({total_tris} total tris, {total_bytes / (1024 * 1024):.2f} MB) "
          f"& {n_tier_updates} peoples_hold_updates -> {OUT_MANIFEST} ===")

    if args.contact_sheet:
        print(f"=== Rendering multi-angle verification contact sheet -> {args.contact_sheet} ===")
        render_verification_contact_sheet(args.contact_sheet, built_records)
        print(f"=== Contact sheet complete ({os.path.getsize(args.contact_sheet) // 1024} KB) ===")


if __name__ == '__main__':
    main()
