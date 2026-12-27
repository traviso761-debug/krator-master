#!/usr/bin/env python3
"""Build all 56 Tier-1 Broad Jimjam, Ardent/Free Clans, The Cut/Dilihan/Scyvoi, and Catch/Bowl/Stalker
Procedural PBR Civic, Trade, Martial, Detachable Slot_* Carrier & Consumable Sip_*/Bite_* Hand Props.

Covers jimjam_ardent_cut_catch_bowl_stalker_prop_scope.md (Tier 1A–1D, 56 net-new distinct prop IDs):
  - Group A (12 props): Broad Jimjam (JJ1–JJ4, Lowland Lake Country, Kauntavan Schools, Kilns & Cuisine)
  - Group B (13 props): Ardent & The Free Clans (FC1–FC4, Cast Tin-Bronze, 460 t Scotch & Tolbooth Duels; clay=0!)
  - Group C ( 8 props): The Cut, Dilihan & Scyvoi Border (D1–D4, Aidol Gunsmiths, Measure-Melons & Baer-San)
  - Group D (23 props): The Catch, The Bowl, Twins & Stalker Range (catch-bowl + stalker-tune.js, White-Blade Watch)

Outputs ONLY:
  1. pieces/props/<id>.glb (ONLY for the 56 new prop IDs, 512x512 glTF 2.0 PBR w/ baseColor + metallicRoughness + normal + emissive)
  2. tools/garments/cultures/frontier_ardent_jimjam_props_manifest.json ({"props": [...], "peoples_hold_updates": {...}})
  3. Optional --contact-sheet <png_path> grouped high-res multi-angle + Slot_* detach + Sip_*/Bite_* verification contact sheet

Strictly non-destructive: does NOT modify data/props.json, data/peoples.json, data/*/kit.json, or run build.py.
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
OUT_MANIFEST = os.path.join(HERE, 'tools', 'garments', 'cultures', 'frontier_ardent_jimjam_props_manifest.json')
SRC_TAG = 'procedural_pbr_frontier_ardent_jimjam'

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


def _synth_fallback_pbr(folder, size=256):
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32) / float(size)
    grain = 0.5 + 0.24 * np.sin(2.0 * math.pi * (xx * 7.0 + 0.16 * np.sin(2.0 * math.pi * yy * 3.0)))
    grain += 0.15 * np.cos(2.0 * math.pi * (yy * 13.0 - xx * 5.0))
    grain = np.clip(grain, 0.05, 0.95)
    f_low = folder.lower()
    if 'emerald' in f_low or 'jade' in f_low or 'bamboo' in f_low:
        base = np.array([0.20, 0.62, 0.34], dtype=np.float32)
        rgh = np.clip(0.24 + 0.10 * grain, 0.08, 0.55)
    elif 'amethyst' in f_low or 'purple' in f_low:
        base = np.array([0.52, 0.22, 0.72], dtype=np.float32)
        rgh = np.clip(0.18 + 0.08 * grain, 0.06, 0.45)
    elif 'alabaster' in f_low or 'marble' in f_low or 'ganch' in f_low or 'salt' in f_low or 'enamel' in f_low:
        base = np.array([0.92, 0.90, 0.86], dtype=np.float32)
        rgh = np.clip(0.30 + 0.12 * grain, 0.10, 0.65)
    elif 'wood' in f_low or 'oak' in f_low or 'teak' in f_low:
        base = np.array([0.48, 0.30, 0.17], dtype=np.float32)
        rgh = np.clip(0.62 - 0.12 * grain, 0.20, 0.88)
    elif 'copper' in f_low:
        base = np.array([0.82, 0.44, 0.28], dtype=np.float32)
        rgh = np.clip(0.30 + 0.10 * grain, 0.10, 0.62)
    elif 'bronze' in f_low or 'brass' in f_low or 'gold' in f_low:
        base = np.array([0.80, 0.63, 0.30], dtype=np.float32)
        rgh = np.clip(0.30 + 0.10 * grain, 0.10, 0.60)
    elif 'steel' in f_low or 'iron' in f_low or 'paktong' in f_low or 'zinc' in f_low:
        base = np.array([0.58, 0.61, 0.66], dtype=np.float32)
        rgh = np.clip(0.38 + 0.12 * grain, 0.12, 0.76)
    elif 'leather' in f_low or 'buckskin' in f_low or 'horn' in f_low:
        base = np.array([0.42, 0.24, 0.15], dtype=np.float32)
        rgh = np.clip(0.56 + 0.10 * grain, 0.24, 0.86)
    elif 'wicker' in f_low or 'rope' in f_low or 'burlap' in f_low:
        base = np.array([0.74, 0.58, 0.36], dtype=np.float32)
        rgh = np.clip(0.76 + 0.08 * grain, 0.42, 0.94)
    else:
        base = np.array([0.82, 0.76, 0.64], dtype=np.float32)
        rgh = np.clip(0.66 + 0.08 * grain, 0.25, 0.92)
    alb = np.clip(base.reshape(1, 1, 3) * (0.82 + 0.36 * grain[..., None]), 0.02, 0.98)
    nrm = height_to_normal(grain, strength=2.2)
    return alb.astype(np.float32), rgh.astype(np.float32), nrm.astype(np.float32)


def load_pbr_source(folder, size=256):
    """Load hydrated (albedo, roughness, normal) with strict os.path.getsize(fp) > 2048 Git LFS stub guard."""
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
                try:
                    alb = Image.open(fp).convert('RGB').resize((size, size), Image.LANCZOS)
                    break
                except Exception:
                    alb = None
    if alb is None:
        res = _synth_fallback_pbr(folder, size=size)
        _TEX_CACHE[key] = res
        return res

    rgh = None
    for fn in ('roughness.png', 'roughness.jpg'):
        fp = os.path.join(d, fn)
        if os.path.isfile(fp) and os.path.getsize(fp) > 2048:
            try:
                rgh = Image.open(fp).convert('L').resize((size, size), Image.LANCZOS)
                break
            except Exception:
                rgh = None
    if rgh is None:
        rgh = Image.new('L', (size, size), 165)

    nrm = None
    for fn in ('normal.jpg', 'normal.png'):
        fp = os.path.join(d, fn)
        if os.path.isfile(fp) and os.path.getsize(fp) > 2048:
            try:
                nrm = Image.open(fp).convert('RGB').resize((size, size), Image.LANCZOS)
                break
            except Exception:
                nrm = None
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
        self.rgh = np.full((512, 512), 0.68, dtype=np.float32)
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

    def overlay_hero_art(self, rgba_pil, met_val=0.0, rough_val=0.52, bump_strength=3.4,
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

        def jpg_bytes(im):
            b = io.BytesIO()
            im.save(b, 'JPEG', quality=92, subsampling=0, optimize=True)
            return b.getvalue()

        out = {
            'base': jpg_bytes(base_pil),
            'mr': jpg_bytes(mr_pil),
            'nrm': jpg_bytes(nrm_pil),
            'mime': 'image/jpeg',
            'metallicFactor': 1.0,
            'roughnessFactor': 1.0,
            'base_pil': base_pil,
            'mr_pil': mr_pil,
            'nrm_pil': nrm_pil,
        }
        if emissive_arr is not None:
            em_pil = Image.fromarray(np.clip(emissive_arr * 255.0, 0, 255).astype(np.uint8), 'RGB')
            out['emissive'] = jpg_bytes(em_pil)
            out['emissive_pil'] = em_pil
        return out


# ==============================================================================
# Sculptural Mesh Primitives & Blade / Lathe / Bite / Tassel Builders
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


def sweep_curve(mesh, centerline, radii_z, radii_x, uv_rect, n_sides=14, twist_deg=None, cap0=True, cap1=True,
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


def add_polar_disc(mesh, center_xyz, axis, r_outer, uv_rect, n_seg=26, n_rad=3, camber=0.0, flip_normal=False,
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


def add_sphere(mesh, center_xyz, r_xyz, uv_rect, n_lat=9, n_lon=14):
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


def add_oriented_box(mesh, center, size_xyz, uv_faces, R=None, subdiv=2):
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


def add_blade_loft(mesh, spine_yz, edge_yz, thick_x, uv_rect, fuller=0.22, diamond_sharp=0.06):
    """Sculpt a beveled single- or double-edged blade in the Y-Z plane (spine_yz -> -Z/rear, edge_yz -> +Z/front)."""
    sp = np.asarray(spine_yz, dtype=float)
    ed = np.asarray(edge_yz, dtype=float)
    M = len(sp)
    th = np.broadcast_to(np.asarray(thick_x, dtype=float), (M,))
    # 10-point cross section around X-Z per station: sharp +Z edge (0), +X bevel/fuller (1..4), -Z spine/edge (5), -X bevel/fuller (6..9)
    K = 10
    rings = np.zeros((M, K, 3), dtype=float)
    for i in range(M):
        zs, ys = sp[i]
        ze, ye = ed[i]
        dz, dy = ze - zs, ye - ys
        hx = 0.5 * th[i]
        # Profile fractions t along chord from spine (0.0) to +Z edge (1.0), and x thickness multiplier
        prof = [
            (1.00, 0.00),                          # +Z razor edge
            (0.76, 0.72),                          # +X bevel shoulder
            (0.54, 1.00 - fuller),                 # +X fuller trough
            (0.32, 0.96),                          # +X spine ridge
            (0.08, 0.85 * (1.0 - diamond_sharp)),
            (0.00, 0.65 * (1.0 - 2.0 * diamond_sharp) if diamond_sharp < 0.3 else 0.0),  # -Z spine or back edge
            (0.08, -0.85 * (1.0 - diamond_sharp)),
            (0.32, -0.96),
            (0.54, -(1.00 - fuller)),
            (0.76, -0.72),
        ]
        for k, (tf, xf) in enumerate(prof):
            rings[i, k] = [hx * xf, ys + tf * dy, zs + tf * dz]
    add_loft(mesh, rings, uv_rect, cap0=True, cap1=True)


def add_bite_stage_patch(mesh, eval_fn, s0_fn, s1_fn, uv_top, uv_bot, uv_crumb,
                         cap_s0_crumb=True, cap_s1_crumb=True, n_u=17, n_s=7, top_axis=0):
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
    """Exact 3-node Verlet tassel child subtree matching 50-figure.js & kchar_figure.gd:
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
    hidden = set(hidden_names or ())
    Ps, Ns, UVs, Ts = [], [], [], []
    v_off = [0]

    def visit(name, mesh_tup, tr_parent, R_parent, children):
        if name in hidden:
            return
        R_cur = R_parent
        if pose_tassels_down and name == 'Tassel_0':
            R_cur = rot_x(82.0) @ rot_y(10.0)
        elif pose_tassels_down and name == 'Tassel_0_tip':
            R_cur = R_parent @ rot_x(6.0)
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
    g.j['asset']['generator'] = 'core/charactermodels/tools/build_frontier_ardent_jimjam_props.py'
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
            nd['children'] = [
                emit_node(ch['name'], ch.get('mesh'), ch.get('translation'), ch.get('extras'), ch.get('children', []))
                for ch in children
            ]
        return my_idx

    emit_node(scene_spec['root_name'], scene_spec.get('root_mesh'), None, None, scene_spec.get('children', []))
    g.j['meshes'] = meshes
    g.j['nodes'] = nodes
    g.j['scenes'], g.j['scene'] = [{'nodes': [0]}], 0
    with open(path, 'wb') as f:
        f.write(g.bytes())


# ==============================================================================
# Cultural Graphic Motifs & Reusable Drink-Sip Helper
# ==============================================================================
def draw_three_wheels_colophon(d, cx, cy, r_each=22, gold=(248, 212, 92, 245), accent=(204, 48, 36, 235)):
    """Draw Jimjam's canonical `ooo` Three Interlocking Gold Wheels (Sun, Week, Companion)."""
    offsets = (-int(r_each * 1.42), 0, int(r_each * 1.42))
    spokes = (8, 7, 13)
    for ox, n_sp in zip(offsets, spokes):
        wx = cx + ox
        d.ellipse([wx - r_each, cy - r_each, wx + r_each, cy + r_each], outline=gold, width=4)
        for k in range(n_sp):
            a = 2.0 * math.pi * k / float(n_sp)
            d.line([(wx, cy), (wx + (r_each - 2) * math.cos(a), cy + (r_each - 2) * math.sin(a))], fill=gold, width=2)
        d.ellipse([wx - 5, cy - 5, wx + 5, cy + 5], fill=accent, outline=gold, width=1)


def draw_clan_runes_and_fir(d, x0, y0, x1, y1, col=(236, 194, 96, 235), niello=(34, 28, 22, 225)):
    """Draw Ardent Free-Clan stave runes & alpine fir-bough chevron band."""
    ym = (y0 + y1) // 2
    d.line([(x0, y0), (x1, y0)], fill=col, width=3)
    d.line([(x0, y1), (x1, y1)], fill=col, width=3)
    step = max(18, (x1 - x0) // 9)
    for idx, xc in enumerate(range(x0 + step // 2, x1 - 6, step)):
        d.line([(xc, y0 + 5), (xc, y1 - 5)], fill=col, width=3)
        if idx % 2 == 0:
            d.line([(xc, ym - 6), (xc + 8, y0 + 7)], fill=col, width=2)
            d.line([(xc, ym + 2), (xc - 8, y1 - 7)], fill=col, width=2)
        else:
            d.polygon([(xc, y0 + 6), (xc + 7, ym), (xc, y1 - 6), (xc - 7, ym)], outline=niello, fill=col)


def build_sip_children(cx, cz, levels_yr, uv_liq, froth_ring=True, garnish_fn=None):
    children = []
    for s_name, y_lvl, r_lvl, stg in levels_yr:
        ms = SculptMesh()
        add_polar_disc(ms, [0.0, 0.0, 0.0], 'y', r_lvl, uv_liq, n_seg=24, n_rad=3, camber=0.0014)
        if froth_ring:
            add_torus_ring(ms, [0.0, 0.0007, 0.0], max(0.004, r_lvl - 0.0012), 0.0014, 0.0011, uv_liq,
                           axis='y', n_seg=24, n_sides=6)
        if garnish_fn is not None and stg == 0:
            garnish_fn(ms, r_lvl)
        children.append({
            'name': s_name,
            'mesh': ms.finalize(),
            'translation': [cx, y_lvl, cz],
            'extras': {'stage': stg, 'edible': 'drink'},
            'children': [],
        })
    return children


def prop_entry(pid, label, hand, grip, people, culture_label, subset, kind='tool', **kw):
    e = {
        'id': pid,
        'label': label,
        'hand': hand,
        'kind': kind,
        'glb': f'pieces/props/{pid}.glb',
        'grip': grip,
        'people': people,
        'culture_label': culture_label,
        'subset': subset,
        'src': SRC_TAG,
    }
    e.update(kw)
    return e


# ==============================================================================
# GROUP A — Broad Jimjam (JJ1–JJ4, Lowland Lake Country, Schools, Kilns & Cuisine — 12 Props)
# ==============================================================================
def build_01_jj_palm_pothi_bundle():
    atlas = PbrAtlas512()
    # Top Hero: Dark carved rosewood pothi cover incised with `ooo` Three-Wheels colophon & lotus vine border!
    atlas.set_hero_base('wood.kundal.abysslac', tint=(0.64, 0.30, 0.20), contrast=1.22,
                        rough_bias=-0.20, rough_scale=0.68, repeat_y=1.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    im_m = Image.new('L', (256, 256), 18)
    d = ImageDraw.Draw(im)
    dm = ImageDraw.Draw(im_m)
    gold = (248, 212, 92, 248)
    verm = (206, 46, 34, 238)
    d.rectangle([12, 12, 244, 244], outline=gold, width=6)
    d.rectangle([22, 22, 234, 234], outline=verm, width=3)
    draw_three_wheels_colophon(d, 128, 128, r_each=28, gold=gold, accent=verm)
    dm.ellipse([48, 92, 208, 164], fill=235)
    for sx in (56, 200):
        d.ellipse([sx - 9, 128 - 9, sx + 9, 128 + 9], fill=(28, 16, 12, 255), outline=gold, width=3)
    atlas.overlay_hero_art(im, bump_strength=3.6, met_pil=im_m, rough_val=0.28, half='top')

    # Bottom Hero: Cured golden talipot palm-leaf folio stack scored with soot-inked Jamtokku script!
    atlas.set_hero_base('paper.parchment', tint=(1.02, 0.86, 0.56), contrast=1.18,
                        rough_bias=0.04, repeat_y=3.0, repeat_x=1.5, half='bot')
    lf = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    ld = ImageDraw.Draw(lf)
    for y_ln in range(12, 248, 10):
        ld.line([(0, y_ln), (256, y_ln)], fill=(128, 92, 42, 185), width=2)
    atlas.overlay_hero_art(lf, met_val=0.0, rough_val=0.68, bump_strength=3.2, half='bot')

    uv_brass = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.24, 1.02, 0.54), metallic=0.94, rough_bias=-0.36)
    uv_cord = atlas.set_slot(1, 'cloth.silk', tint=(1.15, 0.20, 0.18), contrast=1.18, rough_bias=-0.10)
    uv_iron = atlas.set_slot(2, 'metal.steel.hammered', tint=(0.64, 0.66, 0.72), metallic=0.90, rough_bias=-0.22)
    uv_rose = atlas.set_slot(3, 'wood.kundal.abysslac', tint=(0.58, 0.26, 0.18), rough_bias=-0.18)

    # Rests on LeftHand open palm (+X up): 0.32 m long along Y ([-0.16..+0.16]), 0.068 m wide along Z, x = +0.005..+0.056
    m = SculptMesh()
    add_oriented_box(m, [0.010, 0.0, 0.0], [0.009, 0.320, 0.068], uv_rose, subdiv=3)
    add_oriented_box(m, [0.030, 0.0, 0.0], [0.030, 0.308, 0.062], PbrAtlas512.UV_HERO_BOT, subdiv=3)
    add_oriented_box(m, [0.049, 0.0, 0.0], [0.009, 0.320, 0.068],
                     {'default': uv_rose, '+x': PbrAtlas512.UV_HERO_TOP}, subdiv=3)
    # Corner brass lotus bosses & braided crimson silk binding cord through twin string-holes at y = +-0.088
    for sy in (-0.088, 0.088):
        add_lathe(m, [0.054, sy, 0.0], 'x', [(0.0, 0.0085), (0.003, 0.0045)], uv_brass, n_sides=14, cap1=True)
        add_oriented_box(m, [0.030, sy, 0.0], [0.053, 0.006, 0.072], uv_cord, subdiv=2)
    sweep_curve(m, [[0.055, -0.088, 0.0], [0.057, 0.0, 0.0], [0.055, 0.088, 0.0]], 0.0030, 0.0030, uv_cord, n_sides=8)
    add_sphere(m, [0.058, 0.0, 0.016], [0.006, 0.008, 0.006], uv_brass, n_lat=7, n_lon=10)

    # Detachable Slot_Stylus_0 -> jj_iron_stylus tucked atop the cover board!
    m_st = SculptMesh()
    add_lathe(m_st, [0.0, 0.0, 0.0], 'y', [
        (-0.105, 0.0006), (-0.070, 0.0036), (0.045, 0.0046, 1.0), (0.075, 0.0036),
    ], uv_iron, n_sides=14, cap0=True, cap1=True, flute_amp=0.05, flute_freq=8)
    for yr in (-0.062, 0.048):
        add_torus_ring(m_st, [0.0, yr, 0.0], 0.0050, 0.0014, 0.0018, uv_brass, axis='y', n_seg=14, n_sides=6)
    add_torus_ring(m_st, [0.0, 0.092, 0.0], 0.0135, 0.0024, 0.0024, uv_brass, axis='x', n_seg=18, n_sides=6,
                   tooth_amp=0.10, tooth_freq=8)

    scene = {
        'root_name': 'PothiBundle',
        'root_mesh': m.finalize(),
        'children': [{
            'name': 'Slot_Stylus_0',
            'mesh': m_st.finalize(),
            'translation': [0.058, 0.0, -0.016],
            'extras': {'slot': 'stylus_0', 'prop_id': 'jj_iron_stylus'},
            'children': [],
        }],
    }
    entry = prop_entry(
        'jj_palm_pothi_bundle',
        'Jamtokku Rosewood-Clamped Palm-Leaf Pothi Manuscript & Iron Stylus',
        'L', 'flat', 'jimjam', 'Jimjam', 'Jimjam Schools & Lowland Props',
        upright=[1, 0, 0],
        slots={'Slot_Stylus_0': 'jj_iron_stylus'},
    )
    return scene, atlas.encode_blobs(), entry


def build_02_jj_iron_stylus():
    atlas = PbrAtlas512()
    atlas.set_hero_base('metal.steel.hammered', tint=(0.68, 0.72, 0.78), contrast=1.22, metallic=0.90,
                        rough_bias=-0.24, repeat_y=2.2, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    gold = (246, 206, 88, 245)
    for yb in (42, 64, 186, 208):
        d.rectangle([0, yb, 256, yb + 10], fill=gold)
    atlas.overlay_hero_art(im, met_val=0.94, rough_val=0.22, bump_strength=2.8, half='top')

    uv_brass = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.26, 1.04, 0.52), metallic=0.95, rough_bias=-0.38)
    uv_em = atlas.set_slot(1, 'roof.tile.zsolnay.teal', tint=(0.30, 1.18, 0.56), metallic=0.12, rough_bias=-0.48)

    # Pinch grip at [0,0,0]: hardened palm-leaf incising point forward along +Y (+0.095 m),
    # octangular damascened shaft & 3-wheel brass finial rearward along -Y (-0.125 m) -> 0.220 m total!
    m = SculptMesh()
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.078, 0.0052), (-0.045, 0.0068, 1.0), (0.000, 0.0062, 1.0),
        (0.042, 0.0058, 1.0), (0.062, 0.0042), (0.092, 0.0012), (0.096, 0.0004),
    ], PbrAtlas512.UV_HERO_TOP, n_sides=16, cap0=True, cap1=True, flute_amp=0.05, flute_freq=8)
    for yr in (-0.068, -0.042, 0.046):
        add_torus_ring(m, [0.0, yr, 0.0], 0.0068, 0.0016, 0.0020, uv_brass, axis='y', n_seg=16, n_sides=6)
    # Leaf-burnishing neck lotus & Three-Wheels brass finial at rear (-0.078 .. -0.126)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [(-0.092, 0.0045), (-0.084, 0.0095), (-0.076, 0.0055)], uv_brass, n_sides=16)
    for oy, oz, rw in ((-0.106, -0.011, 0.010), (-0.116, 0.0, 0.012), (-0.106, 0.011, 0.010)):
        add_torus_ring(m, [0.0, oy, oz], rw, 0.0022, 0.0022, uv_brass, axis='x', n_seg=18, n_sides=6,
                       tooth_amp=0.10, tooth_freq=8)
    add_sphere(m, [0.0, -0.116, 0.0], [0.0035, 0.0045, 0.0045], uv_em, n_lat=6, n_lon=10)

    entry = prop_entry(
        'jj_iron_stylus',
        'Jamtokku Forged Steel & Three-Wheel Brass Palm-Leaf Stylus',
        'R', 'pinch', 'jimjam', 'Jimjam', 'Jimjam Schools & Lowland Props',
    )
    return single_node_scene('jj_iron_stylus', m), atlas.encode_blobs(), entry


def build_03_jj_three_wheel_escapement():
    atlas = PbrAtlas512()
    atlas.set_hero_base('armor.lamellar.bronze', tint=(1.24, 1.02, 0.52), contrast=1.16, metallic=0.94,
                        rough_bias=-0.34, repeat_y=1.0, repeat_x=1.0, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    niello = (38, 30, 22, 230)
    ruby = (216, 28, 56, 245)
    for r_c in (112, 86, 54):
        d.ellipse([128 - r_c, 128 - r_c, 128 + r_c, 128 + r_c], outline=niello, width=3)
    for k in range(13):
        a = 2.0 * math.pi * k / 13.0
        d.line([(128, 128), (128 + 108 * math.cos(a), 128 + 108 * math.sin(a))], fill=niello, width=2)
    d.ellipse([114, 114, 142, 142], fill=ruby, outline=(252, 220, 112, 250), width=3)
    atlas.overlay_hero_art(im, met_val=0.88, rough_val=0.20, bump_strength=3.2, half='top')

    uv_brass = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.26, 1.04, 0.54), metallic=0.95, rough_bias=-0.38)
    uv_rose = atlas.set_slot(1, 'wood.kundal.abysslac', tint=(0.62, 0.28, 0.18), rough_bias=-0.16)
    uv_steel = atlas.set_slot(2, 'metal.paktong.brushed', tint=(1.08, 1.12, 1.18), metallic=0.94, rough_bias=-0.34)
    uv_ruby = atlas.set_slot(3, 'cloth.silk', tint=(1.25, 0.16, 0.28), metallic=0.18, rough_bias=-0.46)

    # 0.28 m horological 3-wheel gear-caliper & escapement pendulum (y = -0.115 .. +0.168, upright:[0,1,0])
    m = SculptMesh()
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.056, 0.011), (-0.048, 0.016), (0.000, 0.017, 1.0), (0.048, 0.015), (0.058, 0.018),
    ], uv_rose, n_sides=16, cap0=True, cap1=True, flute_amp=0.04, flute_freq=8)
    for yh in (-0.048, 0.052):
        add_torus_ring(m, [0.0, yh, 0.0], 0.0175, 0.0025, 0.0030, uv_brass, axis='y', n_seg=18, n_sides=6)

    # Open lyre-shaped brass caliper bridge rising to y = +0.165 (offset slightly to +Z so knuckles clear!)
    for sgn in (-1.0, 1.0):
        sweep_curve(m, [
            [0.0, 0.056, 0.0],
            [0.0, 0.078, sgn * 0.054 + 0.022],
            [0.0, 0.128, sgn * 0.062 + 0.022],
            [0.0, 0.162, 0.022],
        ], [0.006, 0.0065, 0.006, 0.005], 0.0045, uv_brass, n_sides=8)
    add_torus_ring(m, [0.0, 0.166, 0.022], 0.014, 0.0028, 0.0028, uv_brass, axis='x', n_seg=16, n_sides=6)

    # Three Interlocking Escapement Gear-Wheels (Sun 12-tooth, Week 7-tooth, Companion 13-tooth) + ruby jewel pivots!
    wheels = [
        (0.007, 0.128, 0.004, 0.038, 12),
        (-0.007, 0.104, 0.042, 0.032, 7),
        (0.007, 0.088, -0.016, 0.044, 13),
    ]
    for wx, wy, wz, wr, n_t in wheels:
        add_torus_ring(m, [wx, wy, wz], wr, 0.0042, 0.0028, uv_brass, axis='x', n_seg=32, n_sides=6,
                       tooth_amp=0.14, tooth_freq=n_t)
        add_polar_disc(m, [wx, wy, wz], 'x', wr * 0.88, PbrAtlas512.UV_HERO_TOP, n_seg=20, n_rad=2)
        add_lathe(m, [0.0, wy, wz], 'x', [(-0.015, 0.0032), (0.015, 0.0032)], uv_steel, n_sides=10, cap0=True, cap1=True)
        add_sphere(m, [wx + (0.005 if wx > 0 else -0.005), wy, wz], [0.003, 0.005, 0.005], uv_ruby, n_lat=6, n_lon=8)

    # Verge anchor pallet & lenticular brass pendulum bob hanging to y = -0.114 at z = +0.042!
    sweep_curve(m, [[0.0, 0.104, 0.042], [0.0, -0.088, 0.048]], 0.0022, 0.0022, uv_steel, n_sides=6)
    add_sphere(m, [0.0, -0.096, 0.048], [0.007, 0.020, 0.020], uv_brass, n_lat=8, n_lon=14)

    entry = prop_entry(
        'jj_three_wheel_escapement',
        'School of the Thirteen-Wheel Interlocking Brass Escapement & Caliper',
        'R', 'fist', 'jimjam', 'Jimjam', 'Jimjam Schools & Lowland Props',
        upright=[0, 1, 0],
    )
    return single_node_scene('jj_three_wheel_escapement', m), atlas.encode_blobs(), entry


def build_04_jj_emerald_collimator_loupe():
    atlas = PbrAtlas512()
    atlas.set_hero_base('armor.lamellar.bronze', tint=(1.22, 1.00, 0.50), contrast=1.18, metallic=0.93,
                        rough_bias=-0.30, repeat_y=1.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    niello = (32, 26, 20, 230)
    # Vernier micrometer degree hash marks around collimator barrel
    for y_r in (46, 128, 210):
        d.line([(0, y_r), (256, y_r)], fill=niello, width=3)
        for xt in range(8, 256, 12):
            th = 14 if xt % 36 == 8 else 7
            d.line([(xt, y_r - th), (xt, y_r + th)], fill=niello, width=2)
    atlas.overlay_hero_art(im, met_val=0.88, rough_val=0.24, bump_strength=3.2, half='top')

    # Bottom Hero: Faceted glowing Cempu-emerald binary-star splitting lens!
    atlas.set_hero_base('glass.moonglass.leaded', tint=(0.20, 1.28, 0.58), contrast=1.24, metallic=0.14,
                        rough_bias=-0.54, rough_scale=0.32, repeat_y=1.0, repeat_x=1.0, half='bot')
    em_im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    ed = ImageDraw.Draw(em_im)
    ed.ellipse([18, 18, 238, 238], outline=(186, 255, 210, 235), width=8)
    ed.line([(36, 128), (220, 128)], fill=(210, 255, 224, 210), width=2)
    ed.line([(128, 36), (128, 220)], fill=(210, 255, 224, 210), width=2)
    ed.ellipse([78, 68, 122, 104], fill=(235, 255, 242, 190))
    atlas.overlay_hero_art(em_im, met_val=0.15, rough_val=0.06, bump_strength=1.6, half='bot')

    uv_brass = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.26, 1.04, 0.54), metallic=0.95, rough_bias=-0.38)
    uv_shagreen = atlas.set_slot(1, 'leather.polished', tint=(0.20, 0.46, 0.34), contrast=1.22, rough_bias=-0.06)

    # 0.22 m barrel along Y (-0.082 .. +0.138), wide grip around shagreen-wrapped barrel [0,0,0]
    m = SculptMesh()
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.082, 0.024), (-0.072, 0.019), (-0.052, 0.025), (0.026, 0.026),
    ], uv_shagreen, n_sides=24, cap0=True)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (0.024, 0.028, 1.0), (0.072, 0.031, 1.0), (0.118, 0.036, 1.0), (0.136, 0.038),
    ], PbrAtlas512.UV_HERO_TOP, n_sides=24, flute_amp=0.025, flute_freq=12)
    for yr, rr in ((-0.078, 0.024), (-0.050, 0.027), (0.025, 0.029), (0.074, 0.033), (0.135, 0.039)):
        add_torus_ring(m, [0.0, yr, 0.0], rr, 0.0025, 0.0030, uv_brass, axis='y', n_seg=24, n_sides=6)
    # Front Cempu-emerald objective lens (+0.134) & rear eyepiece (-0.082)
    add_polar_disc(m, [0.0, 0.134, 0.0], 'y', 0.035, PbrAtlas512.UV_HERO_BOT, n_seg=24, n_rad=3, camber=0.006)
    add_polar_disc(m, [0.0, -0.081, 0.0], 'y', 0.018, PbrAtlas512.UV_HERO_BOT, n_seg=18, n_rad=2, camber=-0.003, flip_normal=True)

    # Hinged side swing-arm carrying secondary Cempu-emerald binary-star splitting filter monocle!
    sweep_curve(m, [[0.0, 0.074, 0.032], [0.0, 0.105, 0.056], [0.0, 0.140, 0.054]], 0.0038, 0.0038, uv_brass, n_sides=8)
    add_torus_ring(m, [0.0, 0.142, 0.052], 0.021, 0.0030, 0.0032, uv_brass, axis='y', n_seg=20, n_sides=6)
    add_polar_disc(m, [0.0, 0.143, 0.052], 'y', 0.019, PbrAtlas512.UV_HERO_BOT, n_seg=20, n_rad=2, camber=0.003)
    add_polar_disc(m, [0.0, 0.141, 0.052], 'y', 0.019, PbrAtlas512.UV_HERO_BOT, n_seg=20, n_rad=2, camber=-0.003, flip_normal=True)

    entry = prop_entry(
        'jj_emerald_collimator_loupe',
        'School of the Eye Brass & Cempu-Emerald Binary-Star Collimator Loupe',
        'R', 'wide', 'jimjam', 'Jimjam', 'Jimjam Schools & Lowland Props',
    )
    return single_node_scene('jj_emerald_collimator_loupe', m), atlas.encode_blobs(), entry


def build_05_jj_new_fire_lotus_torch():
    atlas = PbrAtlas512()
    # Top Hero: Fluted calamine-brass whorl-olive ceremonial shaft & lotus petal hood!
    atlas.set_hero_base('armor.lamellar.bronze', tint=(1.22, 0.98, 0.48), contrast=1.20, metallic=0.92,
                        rough_bias=-0.28, repeat_y=2.0, repeat_x=1.5, half='top')
    # Bottom Hero: Incandescent Double-Dark sacred glowing coal & ember core!
    atlas.set_hero_base('paper.parchment', tint=(1.35, 0.52, 0.12), contrast=1.25,
                        rough_bias=-0.35, repeat_y=1.5, repeat_x=1.5, half='bot')
    em_im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    ed = ImageDraw.Draw(em_im)
    rng = np.random.default_rng(105)
    for r_g, col in ((118, (186, 38, 12, 230)), (84, (248, 118, 18, 240)), (48, (255, 224, 96, 250))):
        ed.ellipse([128 - r_g, 128 - r_g, 128 + r_g, 128 + r_g], fill=col)
    for _ in range(28):
        cx_c, cy_c = int(rng.integers(24, 232)), int(rng.integers(24, 232))
        ed.polygon([(cx_c - 8, cy_c), (cx_c, cy_c - 7), (cx_c + 9, cy_c + 2), (cx_c + 1, cy_c + 8)],
                   outline=(42, 18, 12, 210), width=2)
    atlas.overlay_hero_art(em_im, met_val=0.0, rough_val=0.35, bump_strength=3.0, half='bot')

    emissive = np.zeros((512, 512, 3), dtype=np.float32)
    emissive[256:512, :256] = atlas.alb[256:512, :256] * np.array([1.25, 0.68, 0.18], dtype=np.float32)

    uv_alab = atlas.set_slot(0, 'plaster.ganch.carved', tint=(1.04, 1.00, 0.94), rough_bias=-0.26)
    uv_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.26, 1.04, 0.54), metallic=0.95, rough_bias=-0.36)
    uv_grip = atlas.set_slot(2, 'cloth.silk', tint=(0.96, 0.24, 0.20), contrast=1.18)

    # 0.68 m ceremonial torch (y = -0.24 .. +0.44, upright:[0,1,0])
    m = SculptMesh()
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.240, 0.006), (-0.222, 0.020, 1.0), (-0.195, 0.015), (-0.120, 0.016, 1.0),
        (0.110, 0.017, 1.0), (0.215, 0.020, 1.0),
    ], PbrAtlas512.UV_HERO_TOP, n_sides=18, cap0=True, flute_amp=0.08, flute_freq=10)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [(-0.085, 0.0185), (0.085, 0.0185)], uv_grip, n_sides=16)
    for yn in (-0.090, 0.090, 0.185):
        add_sphere(m, [0.0, yn, 0.0], [0.024, 0.016, 0.024], uv_alab, n_lat=7, n_lon=14)

    # Blooming 8-petal brass whorl-olive lotus drip cup (+0.215 .. +0.268)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (0.215, 0.020, 0.4), (0.242, 0.054, 1.0), (0.266, 0.068, 1.0), (0.270, 0.056, 0.5),
    ], PbrAtlas512.UV_HERO_TOP, n_sides=24, flute_amp=0.09, flute_freq=8)
    # Glowing Double-Dark ember core (+0.268 .. +0.375) inside 8-ribbed hooded brass cage (+0.265 .. +0.440)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (0.265, 0.036, 0.8), (0.318, 0.044, 1.0), (0.368, 0.028, 0.8), (0.382, 0.006, 0.0),
    ], PbrAtlas512.UV_HERO_BOT, n_sides=18, cap1=True, flute_amp=0.07, flute_freq=7)
    for k in range(8):
        a = 2.0 * math.pi * k / 8.0
        sx, sz = math.cos(a), math.sin(a)
        sweep_curve(m, [
            [0.056 * sx, 0.266, 0.056 * sz],
            [0.062 * sx, 0.328, 0.062 * sz],
            [0.036 * sx, 0.388, 0.036 * sz],
            [0.010 * sx, 0.412, 0.010 * sz],
        ], 0.0040, 0.0035, uv_brass, n_sides=6)
    # Hooded smoke dome & Three-Wheels spire finial (+0.398 .. +0.440)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (0.396, 0.042), (0.412, 0.028), (0.425, 0.008), (0.440, 0.002),
    ], uv_brass, n_sides=18, cap0=True, cap1=True)

    entry = prop_entry(
        'jj_new_fire_lotus_torch',
        'Jamtokku Fluted Brass Whorl-Olive & Double-Dark Ember Cage Torch',
        'R', 'fist', 'jimjam', 'Jimjam', 'Jimjam Schools & Lowland Props',
        upright=[0, 1, 0],
    )
    return single_node_scene('jj_new_fire_lotus_torch', m), atlas.encode_blobs(emissive_arr=emissive), entry


def build_06_jj_sibyl_alabaster_censer():
    atlas = PbrAtlas512()
    # Top Hero: Pierced translucent Vellai-kal white alabaster jali dream-censer shell with ruby-gold lattice!
    atlas.set_hero_base('plaster.ganch.carved', tint=(1.06, 1.01, 0.95), contrast=0.88,
                        rough_bias=-0.30, rough_scale=0.58, repeat_y=1.5, repeat_x=2.0, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    gold = (246, 206, 92, 240)
    ember_red = (252, 92, 46, 240)
    d.rectangle([0, 108, 256, 148], fill=gold)
    for xp in range(20, 256, 32):
        for yp in (62, 194):
            d.polygon([(xp, yp - 18), (xp + 12, yp), (xp, yp + 18), (xp - 12, yp)],
                      fill=ember_red, outline=gold, width=2)
    atlas.overlay_hero_art(im, met_val=0.35, rough_val=0.22, bump_strength=3.4, half='top')

    emissive = np.zeros((512, 512, 3), dtype=np.float32)
    # Warm dream-incense glow through pierced jali lattice!
    red_mask = (atlas.alb[:256, :256, 0] > 0.85) & (atlas.alb[:256, :256, 1] < 0.55)
    emissive[:256, :256][red_mask] = np.array([1.0, 0.36, 0.16], dtype=np.float32)

    uv_brass = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.28, 1.06, 0.54), metallic=0.95, rough_bias=-0.38)
    uv_ruby = atlas.set_slot(1, 'cloth.silk', tint=(1.18, 0.16, 0.28), contrast=1.18, rough_bias=-0.20)

    # Root Node: Gilt-brass Zenana lotus wand grip at [0, -0.08..+0.09, 0] curving forward to suspension ring at [0, +0.105, +0.095]
    m_root = SculptMesh()
    add_lathe(m_root, [0.0, 0.0, 0.0], 'y', [
        (-0.085, 0.008), (-0.072, 0.017), (-0.055, 0.014), (0.045, 0.015), (0.068, 0.019),
    ], uv_ruby, n_sides=16, cap0=True, cap1=True)
    for yr in (-0.068, 0.058):
        add_torus_ring(m_root, [0.0, yr, 0.0], 0.017, 0.0025, 0.0030, uv_brass, axis='y', n_seg=16, n_sides=6)
    sweep_curve(m_root, [
        [0.0, 0.068, 0.0], [0.0, 0.118, 0.022], [0.0, 0.132, 0.068], [0.0, 0.108, 0.098],
    ], [0.010, 0.0085, 0.0075, 0.0065], 0.0070, uv_brass, n_sides=10)
    add_torus_ring(m_root, [0.0, 0.102, 0.098], 0.013, 0.0028, 0.0028, uv_brass, axis='x', n_seg=16, n_sides=6)

    # 3-Node Dynamic Tassel_0 (l1 = 0.115: triple brass chains) -> Tassel_0_tip (l2 = 0.155: pierced alabaster orb + pendant)!
    l1, l2 = 0.115, 0.155
    m_t1 = SculptMesh()
    add_sphere(m_t1, [0.0, 0.0, 0.010], [0.012, 0.012, 0.008], uv_brass, n_lat=6, n_lon=10)
    for k in range(3):
        a = 2.0 * math.pi * k / 3.0
        dx, dy = math.cos(a), math.sin(a)
        sweep_curve(m_t1, [[0.008 * dx, 0.008 * dy, 0.010], [0.036 * dx, 0.036 * dy, l1]],
                    0.0024, 0.0024, uv_brass, n_sides=6, flute_amp=0.18, flute_freq=6)

    m_t2 = SculptMesh()
    for k in range(3):
        a = 2.0 * math.pi * k / 3.0
        dx, dy = math.cos(a), math.sin(a)
        sweep_curve(m_t2, [[0.036 * dx, 0.036 * dy, 0.0], [0.052 * dx, 0.052 * dy, 0.048]],
                    0.0024, 0.0024, uv_brass, n_sides=6)
    # Pierced Vellai-kal alabaster Two-Day dream-censer sphere along +Z (z = 0.018 .. 0.116)
    add_lathe(m_t2, [0.0, 0.0, 0.0], 'z', [
        (0.016, 0.010), (0.028, 0.036, 0.8), (0.056, 0.056, 1.0),
        (0.086, 0.048, 1.0), (0.108, 0.024, 0.6), (0.118, 0.010),
    ], PbrAtlas512.UV_HERO_TOP, n_sides=22, cap0=True, cap1=True, flute_amp=0.05, flute_freq=8)
    add_torus_ring(m_t2, [0.0, 0.0, 0.064], 0.057, 0.0035, 0.0040, uv_brass, axis='z', n_seg=22, n_sides=6)
    # Ruby-silk & brass coin-veil pendant hanging to z = l2 (0.155)
    sweep_curve(m_t2, [[0.0, 0.0, 0.116], [0.0, 0.0, l2]], [0.009, 0.016], [0.009, 0.004], uv_ruby, n_sides=10)

    scene = {
        'root_name': 'SibylCenser',
        'root_mesh': m_root.finalize(),
        'children': [make_tassel_subtree([0.0, 0.098, 0.098], l1, l2, m_t1, m_t2)],
    }
    entry = prop_entry(
        'jj_sibyl_alabaster_censer',
        'Ruby Zenana Pierced Vellai-Kal Alabaster Dream-Censer',
        'R', 'fist', 'jimjam', 'Jimjam', 'Jimjam Schools & Lowland Props',
        upright=[0, 1, 0],
    )
    return scene, atlas.encode_blobs(emissive_arr=emissive), entry


def build_07_jj_raja_concordance_sceptre():
    atlas = PbrAtlas512()
    # Top Hero: Imported white Dilihan contact-marble column veined with gold & emerald koftgari!
    atlas.set_hero_base('plaster.ganch.carved', tint=(1.06, 1.04, 1.00), contrast=0.82,
                        rough_bias=-0.38, rough_scale=0.45, repeat_y=2.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    im_m = Image.new('L', (256, 256), 15)
    d = ImageDraw.Draw(im)
    dm = ImageDraw.Draw(im_m)
    gold = (250, 214, 92, 248)
    em_c = (28, 168, 92, 240)
    for yb in (0, 82, 164, 232):
        d.rectangle([0, yb, 256, yb + 22], fill=gold)
        dm.rectangle([0, yb, 256, yb + 22], fill=245)
    for xp in range(32, 256, 64):
        d.polygon([(xp, 110), (xp + 14, 124), (xp, 138), (xp - 14, 124)], fill=em_c, outline=gold, width=2)
    atlas.overlay_hero_art(im, bump_strength=3.0, met_pil=im_m, rough_val=0.18, half='top')

    uv_gold = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.34, 1.12, 0.50), metallic=0.97, rough_bias=-0.42)
    uv_em = atlas.set_slot(1, 'roof.tile.zsolnay.teal', tint=(0.24, 1.24, 0.56), metallic=0.14, rough_bias=-0.48)
    uv_silk = atlas.set_slot(2, 'cloth.silk', tint=(1.10, 0.20, 0.24), contrast=1.18)

    # 0.85 m sovereign state gnomon sceptre (y = -0.20 .. +0.65)
    m = SculptMesh()
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.200, 0.005), (-0.182, 0.022), (-0.160, 0.015), (0.435, 0.017, 1.0), (0.465, 0.028),
    ], PbrAtlas512.UV_HERO_TOP, n_sides=18, cap0=True, cap1=True, flute_amp=0.05, flute_freq=12)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [(-0.085, 0.0185), (0.085, 0.0185)], uv_silk, n_sides=16)
    for yr in (-0.090, 0.090, 0.265, 0.440):
        add_torus_ring(m, [0.0, yr, 0.0], 0.021, 0.0032, 0.0038, uv_gold, axis='y', n_seg=20, n_sides=6)

    # Cut-marble gnomon sundial needle & equatorial gold ring (+0.465 .. +0.520)
    add_torus_ring(m, [0.0, 0.545, 0.0], 0.072, 0.0045, 0.0045, uv_gold, axis='x', n_seg=32, n_sides=8)
    # Three Interlocking Sovereign Gold Wheels Halo (+0.510 .. +0.650)!
    for oy, oz, rw, spk in ((0.535, -0.032, 0.034, 8), (0.575, 0.0, 0.042, 13), (0.535, 0.032, 0.034, 7)):
        add_torus_ring(m, [0.0, oy, oz], rw, 0.0042, 0.0035, uv_gold, axis='x', n_seg=24, n_sides=6,
                       tooth_amp=0.10, tooth_freq=spk)
        add_sphere(m, [0.0, oy, oz], [0.006, 0.009, 0.009], uv_em, n_lat=6, n_lon=10)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [(0.615, 0.012), (0.650, 0.002)], uv_gold, n_sides=12, cap0=True, cap1=True)

    entry = prop_entry(
        'jj_raja_concordance_sceptre',
        'Raja of Concordance Gold & Cut-Marble Three-Wheel Gnomon Sceptre',
        'R', 'fist', 'jimjam', 'Jimjam', 'Jimjam Schools & Lowland Props',
        upright=[0, 1, 0],
    )
    return single_node_scene('jj_raja_concordance_sceptre', m), atlas.encode_blobs(), entry


def build_08_jj_kulam_lotus_hook():
    atlas = PbrAtlas512()
    # Top Hero: Cast lagoon-bronze crescent stem-hook with verdigris water-line patina!
    atlas.set_hero_base('armor.lamellar.bronze', tint=(1.10, 0.92, 0.48), contrast=1.22, metallic=0.88,
                        rough_bias=-0.22, repeat_y=1.5, repeat_x=1.5, half='top')
    # Bottom Hero: Sacred pink-magenta Kulam lotus petals & pale segmented lotus rhizome!
    atlas.set_hero_base('cloth.silk', tint=(1.28, 0.46, 0.68), contrast=1.16,
                        rough_bias=-0.12, repeat_y=1.5, repeat_x=1.5, half='bot')
    lt_im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    ld = ImageDraw.Draw(lt_im)
    for x_v in range(16, 256, 28):
        ld.line([(x_v, 0), (x_v, 256)], fill=(252, 212, 228, 175), width=3)
    ld.rectangle([0, 200, 256, 256], fill=(246, 208, 76, 225))
    atlas.overlay_hero_art(lt_im, met_val=0.0, rough_val=0.45, bump_strength=2.6, half='bot')

    uv_bamboo = atlas.set_slot(0, 'bark.bamboo.jade', tint=(0.96, 0.84, 0.48), contrast=1.20, rough_bias=-0.10)
    uv_cord = atlas.set_slot(1, 'fibre.rope', tint=(0.86, 0.68, 0.42), contrast=1.20)
    uv_rhizome = atlas.set_slot(2, 'paper.parchment', tint=(0.96, 0.88, 0.72), contrast=1.16)
    uv_stem = atlas.set_slot(3, 'bark.bamboo.jade', tint=(0.56, 0.88, 0.42), rough_bias=-0.12)

    # 1.35 m step-tank lotus harvesting pole (y = -0.48 .. +0.87)
    m = SculptMesh()
    ys = np.linspace(-0.48, 0.71, 25)
    rz = [0.0155 - 0.0020 * ((y + 0.48) / 1.19) + 0.0024 * math.exp(-((((y + 0.48) / 0.22) % 1.0 - 0.5) / 0.09) ** 2) for y in ys]
    sweep_curve(m, [[0.0, y, 0.0] for y in ys], rz, rz, uv_bamboo, n_sides=12)
    sweep_curve(m, [[0.0, -0.11, 0.0], [0.0, 0.13, 0.0]], 0.0175, 0.0175, uv_cord, n_sides=12)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [(0.68, 0.016), (0.73, 0.019), (0.75, 0.015)], PbrAtlas512.UV_HERO_TOP, n_sides=14)

    # Curved bronze sickle-hook (+0.73 .. +0.87, concave mouth facing +Z per Runbook 4.4!)
    sp_h, ed_h, th_h = [], [], []
    for i in range(18):
        u = i / 17.0
        ang = -0.25 * math.pi + 1.15 * math.pi * u
        zc = 0.068 - 0.068 * math.cos(ang)
        yc = 0.790 + 0.078 * math.sin(ang)
        w = 0.024 * (1.0 - 0.55 * u) + 0.002
        dz, dy = (0.082 - zc), (0.775 - yc)
        ln = max(1e-5, math.hypot(dz, dy))
        dz, dy = dz / ln, dy / ln
        sp_h.append((zc - dz * w * 0.45, yc - dy * w * 0.45))
        ed_h.append((zc + dz * w * 0.55, yc + dy * w * 0.55))
        th_h.append(0.008 * (1.0 - 0.55 * u) + 0.0015)
    add_blade_loft(m, sp_h, ed_h, th_h, PbrAtlas512.UV_HERO_TOP, fuller=0.14, diamond_sharp=0.05)

    # Child Slot_Harvest_0 -> jj_lotus_rhizome (sacred pink lotus blossom + segmented ivory rhizome hanging at hook [0, 0.79, 0.085])!
    m_harv = SculptMesh()
    sweep_curve(m_harv, [[0.0, -0.14, 0.01], [0.0, 0.0, 0.0], [0.0, 0.11, 0.025]], 0.0065, 0.0065, uv_stem, n_sides=8)
    # Blooming 8-petal pink lotus blossom at top (+0.11 .. +0.19)
    add_lathe(m_harv, [0.0, 0.11, 0.025], 'y', [
        (0.0, 0.012), (0.026, 0.046, 1.0), (0.062, 0.054, 1.0), (0.078, 0.022, 0.6),
    ], PbrAtlas512.UV_HERO_BOT, n_sides=16, cap0=True, cap1=True, flute_amp=0.16, flute_freq=8)
    # 3-link segmented ivory lotus rhizome tuber hanging below (-0.14 .. -0.32)!
    rh_pts = [[0.0, -0.13, 0.01], [0.010, -0.18, 0.02], [-0.008, -0.23, 0.015], [0.006, -0.28, 0.02], [0.0, -0.32, 0.01]]
    sweep_curve(m_harv, rh_pts, [0.012, 0.022, 0.009, 0.020, 0.008], [0.012, 0.020, 0.009, 0.019, 0.008], uv_rhizome, n_sides=12)

    scene = {
        'root_name': 'LotusHook',
        'root_mesh': m.finalize(),
        'children': [{
            'name': 'Slot_Harvest_0',
            'mesh': m_harv.finalize(),
            'translation': [0.0, 0.790, 0.082],
            'extras': {'slot': 'harvest_0', 'prop_id': 'jj_lotus_rhizome'},
            'children': [],
        }],
    }
    entry = prop_entry(
        'jj_kulam_lotus_hook',
        'Kulam Step-Tank Bronze Lotus-Harvesting Pole & Rhizome',
        'R', 'wide', 'jimjam', 'Jimjam', 'Jimjam Schools & Lowland Props',
        support=[0.0, -0.32, 0.0, 0.0, 0.42, 0.0],
        slots={'Slot_Harvest_0': 'jj_lotus_rhizome'},
    )
    return scene, atlas.encode_blobs(), entry


def build_09_jj_kalamkari_dye_tray():
    atlas = PbrAtlas512()
    # Top Hero: Madder-red & indigo-dyed kalamkari lotus block-printed sunboll muslin swatch!
    atlas.set_hero_base('cloth.weave.burlap', tint=(1.02, 0.94, 0.80), contrast=1.12,
                        rough_bias=0.05, repeat_y=2.0, repeat_x=2.0, half='top')
    sw_im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    sd = ImageDraw.Draw(sw_im)
    indigo = (26, 48, 122, 235)
    madder = (178, 38, 34, 235)
    myrob = (218, 162, 54, 215)
    sd.rectangle([10, 10, 246, 246], outline=indigo, width=10)
    sd.rectangle([26, 26, 230, 230], outline=madder, width=5)
    for cx_l in (82, 174):
        for cy_l in (82, 174):
            sd.ellipse([cx_l - 30, cy_l - 30, cx_l + 30, cy_l + 30], fill=myrob, outline=indigo, width=3)
            for k in range(8):
                a = k * math.pi / 4.0
                sd.ellipse([cx_l + int(18 * math.cos(a)) - 7, cy_l + int(18 * math.sin(a)) - 7,
                            cx_l + int(18 * math.cos(a)) + 7, cy_l + int(18 * math.sin(a)) + 7], fill=madder)
    atlas.overlay_hero_art(sw_im, met_val=0.0, rough_val=0.72, bump_strength=2.8, half='top')

    # Bottom Hero: Deeply carved teak lotus relief woodblock face stained with madder/indigo mordant!
    atlas.set_hero_base('wood.kundal.abysslac', tint=(0.64, 0.24, 0.22), contrast=1.25,
                        rough_bias=-0.05, repeat_y=1.5, repeat_x=1.5, half='bot')
    bk_im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    bd = ImageDraw.Draw(bk_im)
    bd.ellipse([36, 36, 220, 220], outline=(232, 168, 124, 235), width=8)
    draw_three_wheels_colophon(bd, 128, 128, r_each=24, gold=(232, 168, 124, 240), accent=(182, 42, 40, 240))
    atlas.overlay_hero_art(bk_im, met_val=0.0, rough_val=0.58, bump_strength=4.0, half='bot')

    uv_teak = atlas.set_slot(0, 'wood.beam', tint=(0.68, 0.42, 0.24), contrast=1.20, rough_bias=-0.10)
    uv_pad = atlas.set_slot(1, 'cloth.velvet', tint=(0.56, 0.14, 0.18), rough_bias=0.12)
    uv_brass = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.22, 1.00, 0.52), metallic=0.92, rough_bias=-0.30)

    # 0.36 m (Z) x 0.26 m (X) dovetailed teak mordant tray held level on LeftHand (upright:[0,1,0]), cx = +0.125
    cx = 0.125
    tx, tz, wall = 0.255, 0.355, 0.012
    m_tray = SculptMesh()
    add_oriented_box(m_tray, [cx, 0.004, 0.0], [tx, 0.008, tz], uv_teak, subdiv=2)
    add_oriented_box(m_tray, [cx, 0.011, -0.075], [tx - 0.032, 0.008, 0.165], uv_pad, subdiv=2)
    add_oriented_box(m_tray, [cx + 0.5 * (tx - wall), 0.016, 0.0], [wall, 0.028, tz], uv_teak, subdiv=2)
    add_oriented_box(m_tray, [cx - 0.5 * (tx - wall), 0.016, 0.0], [wall, 0.028, tz], uv_teak, subdiv=2)
    add_oriented_box(m_tray, [cx, 0.016,  0.5 * (tz - wall)], [tx, 0.028, wall], uv_teak, subdiv=2)
    add_oriented_box(m_tray, [cx, 0.016, -0.5 * (tz - wall)], [tx, 0.028, wall], uv_teak, subdiv=2)
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            add_oriented_box(m_tray, [cx + sx * (0.5 * tx - 0.012), 0.017, sz * (0.5 * tz - 0.012)],
                             [0.026, 0.030, 0.026], uv_brass)

    # Child 1: Slot_Block_0 -> carved_lotus_stamp (carved teak printing woodblock resting on mordant pad at z = -0.075)
    m_blk = SculptMesh()
    add_oriented_box(m_blk, [0.0, 0.014, 0.0], [0.095, 0.028, 0.095],
                     {'default': uv_teak, '-y': PbrAtlas512.UV_HERO_BOT, '+y': PbrAtlas512.UV_HERO_BOT}, subdiv=2)
    sweep_curve(m_blk, [[-0.032, 0.028, 0.0], [0.0, 0.056, 0.0], [0.032, 0.028, 0.0]], 0.009, 0.008, uv_teak, n_sides=10)

    # Child 2: Slot_Cloth_0 -> sunboll_swatch (draped folded kalamkari sunboll muslin swatch at z = +0.088, draped over +Z rim!)
    m_cl = SculptMesh()
    ys_d = [0.010, 0.016, 0.018, 0.032, 0.026, -0.028]
    zs_d = [-0.068, -0.020, 0.032, 0.082, 0.096, 0.102]
    c_rings = np.zeros((len(zs_d), 14, 3), dtype=float)
    for i, (yv, zv) in enumerate(zip(ys_d, zs_d)):
        for k, a in enumerate(np.linspace(0.0, 2.0 * math.pi, 14, endpoint=False)):
            c_rings[i, k] = [0.085 * math.cos(a), yv + 0.0035 * math.sin(a) + 0.002 * math.cos(3 * a), zv]
    add_loft(m_cl, c_rings, PbrAtlas512.UV_HERO_TOP, cap0=True, cap1=True)

    scene = {
        'root_name': 'KalamkariTray',
        'root_mesh': m_tray.finalize(),
        'children': [
            {
                'name': 'Slot_Block_0',
                'mesh': m_blk.finalize(),
                'translation': [cx, 0.015, -0.075],
                'extras': {'slot': 'block_0', 'prop_id': 'carved_lotus_stamp'},
                'children': [],
            },
            {
                'name': 'Slot_Cloth_0',
                'mesh': m_cl.finalize(),
                'translation': [cx, 0.0, 0.088],
                'extras': {'slot': 'cloth_0', 'prop_id': 'sunboll_swatch'},
                'children': [],
            },
        ],
    }
    entry = prop_entry(
        'jj_kalamkari_dye_tray',
        'Jamtokku Teak Mordant Tray with Lotus Woodblock & Sunboll Swatch',
        'L', 'flat', 'jimjam', 'Jimjam', 'Jimjam Schools & Lowland Props',
        upright=[0, 1, 0],
        carry=[-0.14, 0.02, 0.28],
        slots={'Slot_Block_0': 'carved_lotus_stamp', 'Slot_Cloth_0': 'sunboll_swatch'},
    )
    return scene, atlas.encode_blobs(), entry


def build_10_jj_clinker_brick_mould():
    atlas = PbrAtlas512()
    # Top Hero: Stamped Rust-red wet rhythmite silt brick with sunken Three-Wheels kiln-frog mark!
    atlas.set_hero_base('plaster.ganch.carved', tint=(0.92, 0.34, 0.22), contrast=1.22,
                        rough_bias=0.08, repeat_y=2.0, repeat_x=2.0, half='top')
    br_im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    bd = ImageDraw.Draw(br_im)
    bd.rectangle([38, 58, 218, 198], fill=(128, 42, 26, 220), outline=(218, 98, 66, 210), width=4)
    draw_three_wheels_colophon(bd, 128, 128, r_each=20, gold=(188, 72, 46, 235), accent=(96, 28, 18, 240))
    atlas.overlay_hero_art(br_im, met_val=0.0, rough_val=0.76, bump_strength=3.8, half='top')

    uv_wood = atlas.set_slot(0, 'wood.beam', tint=(0.62, 0.42, 0.26), contrast=1.22, rough_bias=0.04)
    uv_iron = atlas.set_slot(1, 'armor.uruk.slab_iron', tint=(0.48, 0.50, 0.54), metallic=0.88, rough_bias=-0.12)
    uv_silt = atlas.set_slot(2, 'plaster.ganch.carved', tint=(0.86, 0.32, 0.20), rough_bias=0.14)

    # 0.34 x 0.16 x 0.085 m double silt-brick wooden slop-mould (upright:[0,1,0]), gripped at [0,0,0] on -X horn lug!
    cx = 0.095
    m_mld = SculptMesh()
    # Twin extended side rails along X (forming 4 projecting carrying horns) + end & center partitions
    for sz in (-0.162, 0.162):
        add_oriented_box(m_mld, [cx, 0.0, sz], [0.220, 0.082, 0.016], uv_wood, subdiv=2)
    for sx_w in (cx - 0.076, cx + 0.076):
        add_oriented_box(m_mld, [sx_w, 0.0, 0.0], [0.016, 0.082, 0.340], uv_wood, subdiv=2)
    # Central divider & sanded bottom frog-board
    add_oriented_box(m_mld, [cx, 0.0, 0.0], [0.148, 0.080, 0.014], uv_wood, subdiv=2)
    add_oriented_box(m_mld, [cx, -0.038, 0.0], [0.160, 0.008, 0.336], uv_wood, subdiv=2)
    # Riveted wrought-iron corner straps
    for sz in (-0.164, 0.164):
        for sx_i in (cx - 0.078, cx + 0.078):
            add_oriented_box(m_mld, [sx_i, 0.0, sz], [0.022, 0.086, 0.022], uv_iron)

    # Child Slot_Brick_0 -> red_silt_brick nestled in the +Z mould bay (slightly proud for striking)!
    m_brk = SculptMesh()
    add_oriented_box(m_brk, [0.0, 0.006, 0.0], [0.132, 0.078, 0.142],
                     {'default': uv_silt, '+y': PbrAtlas512.UV_HERO_TOP}, subdiv=2)

    scene = {
        'root_name': 'BrickMould',
        'root_mesh': m_mld.finalize(),
        'children': [{
            'name': 'Slot_Brick_0',
            'mesh': m_brk.finalize(),
            'translation': [cx, 0.0, 0.080],
            'extras': {'slot': 'brick_0', 'prop_id': 'red_silt_brick'},
            'children': [],
        }],
    }
    entry = prop_entry(
        'jj_clinker_brick_mould',
        'Jamtokku Iron-Strapped Double Silt-Brick Mould & Stamped Brick',
        'L', 'wide', 'jimjam', 'Jimjam', 'Jimjam Schools & Lowland Props',
        upright=[0, 1, 0],
        slots={'Slot_Brick_0': 'red_silt_brick'},
    )
    return scene, atlas.encode_blobs(), entry


def build_11_jj_banana_leaf_rice_thali():
    atlas = PbrAtlas512()
    # Top Hero: Glossy emerald lowland banana-leaf with parallel lateral leaf-veins!
    atlas.set_hero_base('bark.bamboo.jade', tint=(0.38, 1.12, 0.34), contrast=1.12,
                        rough_bias=-0.32, rough_scale=0.55, repeat_y=1.0, repeat_x=1.0, half='top')
    lf_im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    ld = ImageDraw.Draw(lf_im)
    ld.line([(0, 128), (256, 128)], fill=(156, 224, 92, 235), width=6)
    for xv in range(12, 252, 14):
        ld.line([(xv, 128), (xv + 10, 8)], fill=(96, 178, 58, 195), width=2)
        ld.line([(xv, 128), (xv + 10, 248)], fill=(96, 178, 58, 195), width=2)
    atlas.overlay_hero_art(lf_im, met_val=0.0, rough_val=0.26, bump_strength=2.8, half='top')

    # Bottom Hero: Spiced golden lotus-root wheel curry (iconic porous lotus-root holes!)
    atlas.set_hero_base('paper.parchment', tint=(1.14, 0.68, 0.18), contrast=1.20,
                        rough_bias=-0.16, repeat_y=1.5, repeat_x=1.5, half='bot')
    lr_im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    lrd = ImageDraw.Draw(lr_im)
    lrd.ellipse([24, 24, 232, 232], fill=(238, 176, 68, 235), outline=(176, 84, 22, 240), width=10)
    for k in range(7):
        a = 2.0 * math.pi * k / 7.0
        hx, hy = int(128 + 58 * math.cos(a)), int(128 + 58 * math.sin(a))
        lrd.ellipse([hx - 14, hy - 14, hx + 14, hy + 14], fill=(128, 52, 16, 235))
    lrd.ellipse([114, 114, 142, 142], fill=(128, 52, 16, 235))
    atlas.overlay_hero_art(lr_im, met_val=0.0, rough_val=0.38, bump_strength=3.2, half='bot')

    uv_wicker = atlas.set_slot(0, 'fibre.wicker', tint=(0.94, 0.76, 0.48), contrast=1.22)
    uv_rice = atlas.set_slot(1, 'plaster.ganch.carved', tint=(1.08, 1.06, 0.98), contrast=1.15, rough_bias=0.10)
    uv_fish = atlas.set_slot(2, 'wood.kundal.abysslac', tint=(1.08, 0.44, 0.22), contrast=1.22, rough_bias=-0.14)
    uv_plum = atlas.set_slot(3, 'cloth.silk', tint=(0.78, 0.16, 0.42), contrast=1.18, rough_bias=-0.34)
    uv_ghee = atlas.set_slot(4, 'armor.lamellar.bronze', tint=(1.32, 1.05, 0.30), metallic=0.10, rough_bias=-0.46)

    # Woven palm-rib platter + curled green banana-leaf on open LeftHand (upright:[0,1,0]), cx = +0.115
    cx = 0.115
    m_base = SculptMesh()
    add_lathe(m_base, [cx, 0.0, 0.0], 'y', [
        (-0.004, 0.085), (0.002, 0.132), (0.014, 0.146), (0.016, 0.140), (0.006, 0.124),
    ], uv_wicker, n_sides=28, cap0=True, cap1=True)
    # Oval emerald banana leaf sheet draped across platter (z = -0.155 .. +0.155, x = cx +- 0.115)
    zs = np.linspace(-0.155, 0.155, 15)
    lf_rings = np.zeros((15, 16, 3), dtype=float)
    for i, zv in enumerate(zs):
        uz = zv / 0.155
        wx = 0.114 * math.sqrt(max(0.04, 1.0 - 0.78 * uz * uz))
        for k, a in enumerate(np.linspace(0.0, 2.0 * math.pi, 16, endpoint=False)):
            ca, sa = math.cos(a), math.sin(a)
            yv = 0.009 + 0.008 * (ca * ca) + 0.004 * (uz * uz) + 0.0018 * sa
            lf_rings[i, k] = [cx + wx * ca, yv, zv]
    add_loft(m_base, lf_rings, PbrAtlas512.UV_HERO_TOP, cap0=True, cap1=True)

    # Bite_0: Steaming dome of white bamboo-rice w/ ghee crater + crispy seared lagoon fish fillet!
    m_b0 = SculptMesh()
    add_lathe(m_b0, [0.012, 0.010, 0.015], 'y', [
        (0.0, 0.056), (0.020, 0.050, 1.0), (0.038, 0.032, 1.0), (0.044, 0.014),
    ], uv_rice, n_sides=20, cap0=True, cap1=True, flute_amp=0.05, flute_freq=9)
    add_polar_disc(m_b0, [0.012, 0.0545, 0.015], 'y', 0.015, uv_ghee, n_seg=14, n_rad=2, camber=-0.002)
    # Seared red-masala lagoon fish steak beside rice
    sweep_curve(m_b0, [[-0.048, 0.018, -0.035], [-0.052, 0.022, 0.015], [-0.042, 0.017, 0.068]],
                [0.014, 0.024, 0.008], [0.007, 0.011, 0.005], uv_fish, n_sides=10)

    # Bite_1: 3 golden-curried sliced lotus-root wheels!
    m_b1 = SculptMesh()
    for ox, oy, oz, tilt in ((0.032, 0.018, -0.078, 12.0), (0.054, 0.022, -0.058, -16.0), (0.016, 0.021, -0.056, 8.0)):
        mw = SculptMesh()
        add_lathe(mw, [0.0, 0.0, 0.0], 'y', [(-0.004, 0.024), (0.004, 0.024)], uv_ghee, n_sides=18)
        add_polar_disc(mw, [0.0, 0.004, 0.0], 'y', 0.024, PbrAtlas512.UV_HERO_BOT, n_seg=18, n_rad=2, camber=0.001)
        add_polar_disc(mw, [0.0, -0.004, 0.0], 'y', 0.024, PbrAtlas512.UV_HERO_BOT, n_seg=18, n_rad=2, flip_normal=True)
        mw.transform(rot_z(tilt), [ox, oy, oz])
        P_w, N_w, UV_w, T_w = mw.finalize()
        m_b1.add_raw(P_w, N_w, UV_w, T_w)

    # Bite_2: Ruby-purple ironplum chutney mound & golden citron-lime pickle wedge!
    m_b2 = SculptMesh()
    add_lathe(m_b2, [0.028, 0.011, 0.092], 'y', [
        (0.0, 0.028, 0.8), (0.014, 0.022, 1.0), (0.024, 0.009, 0.6), (0.027, 0.002),
    ], uv_plum, n_sides=16, cap0=True, cap1=True, flute_amp=0.08, flute_freq=6)
    add_sphere(m_b2, [-0.018, 0.018, 0.096], [0.016, 0.011, 0.018], uv_ghee, n_lat=7, n_lon=10)

    scene = {
        'root_name': 'BananaLeafPlatter',
        'root_mesh': m_base.finalize(),
        'children': [
            {'name': 'Bite_0', 'mesh': m_b0.finalize(), 'translation': [cx, 0.0, 0.0], 'extras': {'stage': 0, 'edible': 'food'}, 'children': []},
            {'name': 'Bite_1', 'mesh': m_b1.finalize(), 'translation': [cx, 0.0, 0.0], 'extras': {'stage': 1, 'edible': 'food'}, 'children': []},
            {'name': 'Bite_2', 'mesh': m_b2.finalize(), 'translation': [cx, 0.0, 0.0], 'extras': {'stage': 2, 'edible': 'food'}, 'children': []},
        ],
    }
    entry = prop_entry(
        'jj_banana_leaf_rice_thali',
        'Lowland Jamtokku Banana-Leaf Meal of Bamboo-Rice, Lotus Curry & Ironplum',
        'L', 'flat', 'jimjam', 'Jimjam', 'Jimjam Schools & Lowland Props',
        upright=[0, 1, 0],
        carry=[-0.14, 0.02, 0.26],
        edible={'kind': 'food', 'mode': 'eat', 'stages': ['Bite_0', 'Bite_1', 'Bite_2']},
    )
    return scene, atlas.encode_blobs(), entry


def build_12_jj_palm_arrack_gourd():
    atlas = PbrAtlas512()
    # Top Hero: Emerald-and-terracotta glazed lowland arrack vessel with Three-Wheels stamp & coir waist sling!
    atlas.set_hero_base('roof.tile.zsolnay.teal', tint=(0.48, 1.06, 0.72), contrast=1.16,
                        rough_bias=-0.42, rough_scale=0.42, repeat_y=1.5, repeat_x=2.0, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    terra = (178, 76, 42, 240)
    gold = (246, 206, 88, 240)
    d.rectangle([0, 172, 256, 256], fill=terra)
    d.rectangle([0, 0, 256, 30], fill=gold)
    draw_three_wheels_colophon(d, 128, 112, r_each=20, gold=gold, accent=terra)
    atlas.overlay_hero_art(im, met_val=0.18, rough_val=0.22, bump_strength=2.8, half='top')

    # Bottom Hero: Golden spiced citron & palm-grain arrack meniscus with floating citron wheel!
    atlas.set_hero_base('paper.parchment', tint=(1.15, 0.84, 0.26), contrast=0.75,
                        rough_bias=-0.56, rough_scale=0.28, repeat_y=1.0, repeat_x=1.0, half='bot')
    lq = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    ld = ImageDraw.Draw(lq)
    ld.ellipse([12, 12, 244, 244], outline=(255, 238, 176, 230), width=14)
    ld.ellipse([136, 98, 204, 166], fill=(246, 218, 62, 225), outline=(92, 162, 42, 235), width=5)
    atlas.overlay_hero_art(lq, met_val=0.04, rough_val=0.08, bump_strength=1.2, half='bot')

    uv_brass = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.24, 1.02, 0.52), metallic=0.94, rough_bias=-0.36)
    uv_coir = atlas.set_slot(1, 'fibre.rope', tint=(0.86, 0.66, 0.38), contrast=1.22)
    uv_in = atlas.set_slot(2, 'wood.kundal.abysslac', tint=(0.48, 0.24, 0.14), rough_bias=-0.30)

    cx, cz = 0.036, 0.0
    m_v = SculptMesh()
    add_lathe(m_v, [cx, 0.0, cz], 'y', [
        (-0.076, 0.034), (-0.064, 0.056), (-0.024, 0.068, 1.0), (0.018, 0.046),
        (0.048, 0.042), (0.076, 0.048), (0.082, 0.049),
    ], PbrAtlas512.UV_HERO_TOP, n_sides=26, cap0=True, flute_amp=0.025, flute_freq=10)
    add_lathe(m_v, [cx, 0.0, cz], 'y', [
        (0.082, 0.0455), (0.050, 0.0390), (0.016, 0.0425), (-0.024, 0.0580), (-0.058, 0.0280),
    ], uv_in, n_sides=26, cap1=True, flip=True)
    add_torus_ring(m_v, [cx, 0.081, cz], 0.0475, 0.0020, 0.0024, uv_brass, axis='y', n_seg=26, n_sides=6)
    add_torus_ring(m_v, [cx, 0.024, cz], 0.0475, 0.0040, 0.0050, uv_coir, axis='y', n_seg=24, n_sides=6)

    children = build_sip_children(cx, cz, [
        ('Sip_0', 0.068, 0.0432, 0),
        ('Sip_1', 0.028, 0.0395, 1),
        ('Sip_2', -0.022, 0.0540, 2),
    ], PbrAtlas512.UV_HERO_BOT)

    scene = {'root_name': 'Vessel', 'root_mesh': m_v.finalize(), 'children': children}
    entry = prop_entry(
        'jj_palm_arrack_gourd',
        'Lowland Jamtokku Glazed Terracotta & Brass Spiced Arrack Vessel',
        'R', 'wide', 'jimjam', 'Jimjam', 'Jimjam Schools & Lowland Props',
        upright=[0, 1, 0],
        point=[0.074, 0.083, -0.030],
        edible={'kind': 'drink', 'mode': 'drink', 'stages': ['Sip_0', 'Sip_1', 'Sip_2']},
    )
    return scene, atlas.encode_blobs(), entry


# ==============================================================================
# GROUP B — Ardent & The Free Clans (FC1–FC4, Cast Tin-Bronze, Scotch & Duels — 13 Props, clay=0!)
# ==============================================================================
def build_13_msh_clan_cindzal_dagger():
    atlas = PbrAtlas512()
    # Top Hero: Wide double-edged Caucasian cindzal steel blade w/ twin offset nielloed fullers!
    atlas.set_hero_base('metal.steel.hammered', tint=(0.94, 0.96, 1.02), contrast=1.22, metallic=0.93,
                        rough_bias=-0.30, repeat_y=2.2, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    niello = (28, 26, 30, 235)
    gilt = (238, 194, 86, 240)
    # Characteristic twin offset Caucasian kindzhal fullers + gilt koftgari rune cartouche at forte!
    d.rectangle([96, 18, 114, 242], fill=niello)
    d.rectangle([140, 42, 156, 242], fill=niello)
    draw_clan_runes_and_fir(d, 78, 206, 178, 244, col=gilt, niello=niello)
    atlas.overlay_hero_art(im, met_val=0.90, rough_val=0.22, bump_strength=3.4, half='top')

    uv_antler = atlas.set_slot(0, 'plaster.ganch.carved', tint=(0.96, 0.91, 0.80), contrast=1.10, rough_bias=-0.18)
    uv_bronze = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.22, 0.98, 0.48), metallic=0.94, rough_bias=-0.34)
    uv_niello = atlas.set_slot(2, 'armor.lamellar.iron', tint=(0.34, 0.32, 0.36), metallic=0.86, rough_bias=-0.16)

    # 0.52 m Tolbooth first-blood cindzal (y = -0.13 .. +0.39): waisted stag-antler I-hilt + 52 mm wide double-edged blade!
    m = SculptMesh()
    hilt_st = [
        (-0.130, 0.008, 0.006),
        (-0.116, 0.032, 0.015),  # Flared Caucasian mushroom/anchor pommel!
        (-0.088, 0.026, 0.014),
        (-0.035, 0.015, 0.012),  # Narrow waisted fist grip
        (0.025,  0.016, 0.012),
        (0.056,  0.032, 0.015),  # Broad guardless shoulder block
        (0.068,  0.028, 0.012),
    ]
    h_rings = np.zeros((len(hilt_st), 16, 3), dtype=float)
    for i, (yv, wz, tx) in enumerate(hilt_st):
        for k, a in enumerate(np.linspace(0.0, 2.0 * math.pi, 16, endpoint=False)):
            h_rings[i, k] = [tx * math.sin(a), yv, wz * math.cos(a)]
    add_loft(m, h_rings, uv_antler, cap0=True, cap1=True)
    # Nielloed gilt-bronze pommel cap, forte collar & 2 iconic high-domed Caucasian grip rivets on +-X!
    add_oriented_box(m, [0.0, 0.060, 0.0], [0.031, 0.016, 0.065], uv_bronze, subdiv=2)
    for yr in (-0.095, 0.022):
        add_lathe(m, [0.0, yr, 0.0], 'x', [(-0.021, 0.002), (-0.014, 0.0085), (0.014, 0.0085), (0.021, 0.002)],
                  uv_bronze, n_sides=14, cap0=True, cap1=True)

    # Wide 52 mm symmetrical double-edged kindzhal blade (+0.066 .. +0.390, sharp needle taper in upper third!)
    ys_b = np.linspace(0.066, 0.390, 26)
    sp_b, ed_b, th_b = [], [], []
    for y in ys_b:
        u = (y - 0.066) / 0.324
        hw = 0.026 * (1.0 - 0.08 * u) if u < 0.62 else 0.0245 * max(0.03, math.cos(0.5 * math.pi * ((u - 0.62) / 0.38)) ** 0.85)
        sp_b.append((-hw, y))
        ed_b.append((+hw, y))
        th_b.append(0.0075 * (1.0 - 0.55 * u) + 0.0012)
    add_blade_loft(m, sp_b, ed_b, th_b, PbrAtlas512.UV_HERO_TOP, fuller=0.30, diamond_sharp=0.50)

    entry = prop_entry(
        'msh_clan_cindzal_dagger',
        'Ardent Tolbooth First-Blood Stag-Antler & Bronze Cindzal Dagger',
        'R', 'fist', 'rustic_clansmen', 'Free Clans & Ardent', 'Ardent Cast-Bronze Panoply',
        kind='dagger',
        blade=[0.07, 0.39],
    )
    return single_node_scene('msh_clan_cindzal_dagger', m), atlas.encode_blobs(), entry


def build_14_msh_clan_bronze_buckler():
    atlas = PbrAtlas512()
    # Top Hero: Cast sulfur-free bell-bronze Clan target-buckler with radial Urnes serpent & fir-bough relief!
    atlas.set_hero_base('armor.lamellar.bronze', tint=(1.18, 0.94, 0.46), contrast=1.22, metallic=0.92,
                        rough_bias=-0.26, repeat_y=1.0, repeat_x=1.0, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    verd = (48, 92, 74, 195)
    bright_bz = (248, 208, 102, 245)
    niello = (36, 28, 18, 235)
    for rc, w in ((120, 6), (94, 4), (52, 5)):
        d.ellipse([128 - rc, 128 - rc, 128 + rc, 128 + rc], outline=bright_bz, width=w)
    # 9 radial Nine-Clan fir-bough & Urnes knot spokes + 9 rim rivets!
    for k in range(9):
        a = 2.0 * math.pi * k / 9.0
        ca, sa = math.cos(a), math.sin(a)
        d.line([(128 + 52 * ca, 128 + 52 * sa), (128 + 114 * ca, 128 + 114 * sa)], fill=bright_bz, width=4)
        for rf in (68, 84):
            px, py = 128 + rf * ca, 128 + rf * sa
            d.line([(px, py), (px + 12 * math.cos(a + 0.7), py + 12 * math.sin(a + 0.7))], fill=verd, width=3)
            d.line([(px, py), (px + 12 * math.cos(a - 0.7), py + 12 * math.sin(a - 0.7))], fill=verd, width=3)
        rx_p, ry_p = int(128 + 107 * ca), int(128 + 107 * sa)
        d.ellipse([rx_p - 5, ry_p - 5, rx_p + 5, ry_p + 5], fill=bright_bz, outline=niello, width=2)
    atlas.overlay_hero_art(im, met_val=0.92, rough_val=0.24, bump_strength=3.8, half='top')

    uv_oak = atlas.set_slot(0, 'wood.beam', tint=(0.56, 0.36, 0.22), contrast=1.20)
    uv_bronze = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.24, 1.00, 0.50), metallic=0.95, rough_bias=-0.36)
    uv_leather = atlas.set_slot(2, 'leather.buckskin', tint=(0.48, 0.26, 0.16), contrast=1.18)

    # Runbook 4.3 LeftHand Shield Frame:
    # Front artwork & boss face -X (x = -0.105 .. -0.022), rear grip bar at [0, 0, 0] (+X inside),
    # Ø 0.38 m (r = 0.190 m) in Y-Z plane, world UP mapped to -Y (low_turn: 90)!
    m = SculptMesh()
    # Front cast bell-bronze shield plate & conical/hemispherical umbo boss facing -X
    add_polar_disc(m, [-0.028, 0.0, 0.0], 'x', 0.190, PbrAtlas512.UV_HERO_TOP, n_seg=36, n_rad=4, camber=0.018, flip_normal=True)
    # Laminated larch/oak backing board facing +X
    add_polar_disc(m, [-0.020, 0.0, 0.0], 'x', 0.186, uv_oak, n_seg=36, n_rad=3, camber=0.004, flip_normal=False)
    # Rolled cast-bronze rim torus & central umbo spike-boss (-0.040 .. -0.102)
    add_torus_ring(m, [-0.024, 0.0, 0.0], 0.188, 0.0065, 0.0065, uv_bronze, axis='x', n_seg=36, n_sides=8)
    add_lathe(m, [0.0, 0.0, 0.0], 'x', [
        (-0.104, 0.004), (-0.092, 0.016), (-0.076, 0.048), (-0.044, 0.068), (-0.036, 0.072),
    ], uv_bronze, n_sides=24, cap0=True)
    # Rear forged bronze & leather fist grip bar along Y through [0, 0, 0]!
    sweep_curve(m, [
        [-0.020, -0.095, 0.0], [0.000, -0.058, 0.0], [0.002, 0.000, 0.0],
        [0.000,  0.058, 0.0], [-0.020,  0.095, 0.0],
    ], [0.012, 0.014, 0.015, 0.014, 0.012], [0.010, 0.013, 0.014, 0.013, 0.010], uv_leather, n_sides=12)
    for sy in (-0.088, 0.088):
        add_oriented_box(m, [-0.016, sy, 0.0], [0.012, 0.026, 0.042], uv_bronze)

    entry = prop_entry(
        'msh_clan_bronze_buckler',
        'Nine-Clan Bossed Cast Bell-Bronze Urnes Target-Buckler',
        'L', 'fist', 'rustic_clansmen', 'Free Clans & Ardent', 'Ardent Cast-Bronze Panoply',
        kind='shield',
        low_turn=90,
    )
    return single_node_scene('msh_clan_bronze_buckler', m), atlas.encode_blobs(), entry


def build_15_msh_clan_jarl_broadsword():
    atlas = PbrAtlas512()
    # Top Hero: Triple-fullered Highland broadsword blade forged on D4 Visas coal!
    atlas.set_hero_base('armor.republic.cuirass_steel', tint=(0.94, 0.97, 1.03), contrast=1.24, metallic=0.94,
                        rough_bias=-0.32, repeat_y=2.6, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    for xf in (102, 128, 154):
        d.rectangle([xf - 5, 48, xf + 5, 256], fill=(38, 42, 52, 225))
    draw_clan_runes_and_fir(d, 86, 198, 170, 246, col=(244, 202, 92, 240))
    atlas.overlay_hero_art(im, met_val=0.92, rough_val=0.20, bump_strength=3.2, half='top')

    uv_bronze = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.26, 1.02, 0.50), metallic=0.95, rough_bias=-0.36)
    uv_antler = atlas.set_slot(1, 'plaster.ganch.carved', tint=(0.95, 0.90, 0.78), rough_bias=-0.16)
    uv_tartan = atlas.set_slot(2, 'cloth.velvet', tint=(0.88, 0.14, 0.16), contrast=1.22, rough_bias=0.08)

    # 1.08 m Highland basket-hilted broadsword (y = -0.18 .. +0.90)
    m = SculptMesh()
    # Stag-antler wire-wrapped grip (-0.11 .. +0.065) & fluted bronze cone pommel (-0.18 .. -0.11)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.180, 0.008), (-0.165, 0.026, 1.0), (-0.128, 0.030, 1.0), (-0.110, 0.016),
    ], uv_bronze, n_sides=16, cap0=True, flute_amp=0.06, flute_freq=10)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.110, 0.014), (-0.025, 0.017, 1.0), (0.065, 0.015),
    ], uv_antler, n_sides=14, flute_amp=0.05, flute_freq=8)

    # Ornate cast gilt-bronze Highland basket hilt (+Z knuckle bow & +-X pierced cage bars + crimson wool liner!)
    add_oriented_box(m, [0.0, 0.072, 0.0], [0.042, 0.016, 0.128], uv_bronze, subdiv=2)
    # Inner crimson tartan wool hand-liner cup inside basket
    sweep_curve(m, [[0.0, 0.064, 0.038], [0.0, -0.015, 0.056], [0.0, -0.095, 0.028]],
                [0.036, 0.044, 0.024], [0.004, 0.005, 0.004], uv_tartan, n_sides=10)
    # 5 cast-bronze basket ribs arching from crossguard (+0.072) to pommel collar (-0.115) across +Z and +-X!
    for ang_deg in (-68.0, -34.0, 0.0, 34.0, 68.0):
        ar = math.radians(ang_deg)
        sx, sz = math.sin(ar), math.cos(ar)
        sweep_curve(m, [
            [0.044 * sx, 0.070, 0.056 * sz],
            [0.062 * sx, -0.015, 0.072 * sz],
            [0.022 * sx, -0.115, 0.024 * sz],
        ], 0.0052, 0.0042, uv_bronze, n_sides=8)
    for yc_ring in (-0.055, 0.018):
        pts_r = [[0.062 * math.sin(a), yc_ring, 0.072 * math.cos(a)] for a in np.linspace(-1.2, 1.2, 11)]
        sweep_curve(m, pts_r, 0.0042, 0.0038, uv_bronze, n_sides=6)

    # 0.82 m Double-edged Highland broadsword blade (+0.080 .. +0.900)
    ys_b = np.linspace(0.080, 0.900, 30)
    sp_b, ed_b, th_b = [], [], []
    for y in ys_b:
        u = (y - 0.080) / 0.820
        hw = 0.025 * (1.0 - 0.28 * u) if u < 0.84 else 0.018 * max(0.04, math.cos(0.5 * math.pi * ((u - 0.84) / 0.16)))
        sp_b.append((-hw, y))
        ed_b.append((+hw, y))
        th_b.append(0.0080 * (1.0 - 0.55 * u) + 0.0014)
    add_blade_loft(m, sp_b, ed_b, th_b, PbrAtlas512.UV_HERO_TOP, fuller=0.28, diamond_sharp=0.45)

    entry = prop_entry(
        'msh_clan_jarl_broadsword',
        'Nine-Clan Jarl Cast-Bronze Basket-Hilted Highland Broadsword',
        'R', 'fist', 'rustic_clansmen', 'Free Clans & Ardent', 'Ardent Cast-Bronze Panoply',
        kind='sword',
        blade=[0.09, 0.90],
        support=[0.0, -0.09, 0.0, 0.0, -0.09, 0.0],
    )
    return single_node_scene('msh_clan_jarl_broadsword', m), atlas.encode_blobs(), entry


def build_16_ard_lawspeaker_oath_gavel():
    atlas = PbrAtlas512()
    # Top Hero: Cast sulfur-free bell-bronze Oath-Anvil head chased with Nine-Clan runes!
    atlas.set_hero_base('armor.lamellar.bronze', tint=(1.22, 0.98, 0.48), contrast=1.20, metallic=0.93,
                        rough_bias=-0.30, repeat_y=1.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    draw_clan_runes_and_fir(d, 16, 86, 240, 170, col=(250, 214, 108, 248), niello=(32, 24, 16, 235))
    atlas.overlay_hero_art(im, met_val=0.92, rough_val=0.22, bump_strength=3.6, half='top')

    uv_antler = atlas.set_slot(0, 'plaster.ganch.carved', tint=(0.97, 0.92, 0.82), contrast=1.12, rough_bias=-0.18)
    uv_bronze = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.24, 1.00, 0.50), metallic=0.94, rough_bias=-0.34)
    uv_leather = atlas.set_slot(2, 'leather.buckskin', tint=(0.48, 0.26, 0.16), contrast=1.20)

    # 0.62 m Lawspeaker Oath-Anvil moot hammer & stag-antler rune-wand (y = -0.14 .. +0.48)
    m = SculptMesh()
    pts_s = [[0.0, y, 0.008 * math.sin(math.pi * (y + 0.14) / 0.58)] for y in np.linspace(-0.12, 0.39, 19)]
    sweep_curve(m, pts_s, [0.017 - 0.002 * i / 18.0 for i in range(19)], 0.015, uv_antler, n_sides=14)
    sweep_curve(m, [[0.0, -0.075, 0.002], [0.0, 0.075, 0.006]], 0.0185, 0.0170, uv_leather, n_sides=14)
    add_torus_ring(m, [0.0, -0.132, 0.0], 0.022, 0.0045, 0.0045, uv_bronze, axis='x', n_seg=18, n_sides=6)
    for yb in (-0.080, 0.080, 0.240, 0.365):
        add_torus_ring(m, [0.0, yb, 0.005], 0.0185, 0.0030, 0.0035, uv_bronze, axis='y', n_seg=16, n_sides=6)

    # Miniature Horned Cast Bell-Bronze Oath-Anvil head at y = +0.425 (bick horn toward +Z, flat striking poll toward -Z!)
    add_oriented_box(m, [0.0, 0.420, -0.018], [0.048, 0.056, 0.088], PbrAtlas512.UV_HERO_TOP, subdiv=2)
    add_oriented_box(m, [0.0, 0.452, -0.015], [0.054, 0.016, 0.098], uv_bronze, subdiv=2)
    # Conical bronze anvil bick horn projecting along +Z (+0.025 .. +0.108)
    add_lathe(m, [0.0, 0.432, 0.0], 'z', [
        (0.024, 0.026), (0.068, 0.018), (0.108, 0.004),
    ], PbrAtlas512.UV_HERO_TOP, n_sides=16, cap1=True)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [(0.458, 0.016), (0.480, 0.005)], uv_bronze, n_sides=12, cap1=True)

    entry = prop_entry(
        'ard_lawspeaker_oath_gavel',
        'Clanthing Lawspeaker Bell-Bronze Oath-Anvil Gavel & Antler Rune-Wand',
        'R', 'fist', 'rustic_clansmen', 'Free Clans & Ardent', 'Ardent Cast-Bronze Panoply',
    )
    return single_node_scene('ard_lawspeaker_oath_gavel', m), atlas.encode_blobs(), entry


def build_17_ard_skald_clarsach_harp():
    atlas = PbrAtlas512()
    # Top Hero: Golden alpine pinewood clarsach soundbox carved with Urnes knotwork & twin soundholes!
    atlas.set_hero_base('wood.beam', tint=(1.12, 0.80, 0.46), contrast=1.20,
                        rough_bias=-0.16, repeat_y=2.0, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    bz = (242, 198, 86, 240)
    hole = (24, 16, 12, 250)
    d.rectangle([108, 12, 148, 244], fill=bz)
    for sx in (66, 190):
        for sy in (84, 178):
            d.ellipse([sx - 18, sy - 18, sx + 18, sy + 18], fill=hole, outline=bz, width=4)
    draw_clan_runes_and_fir(d, 24, 214, 232, 246, col=bz)
    atlas.overlay_hero_art(im, met_val=0.30, rough_val=0.38, bump_strength=3.2, half='top')

    uv_pine = atlas.set_slot(0, 'wood.beam', tint=(1.06, 0.76, 0.44), contrast=1.18, rough_bias=-0.12)
    uv_bronze = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.26, 1.02, 0.50), metallic=0.95, rough_bias=-0.36)
    uv_wire = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.36, 1.16, 0.64), metallic=0.97, rough_bias=-0.42)

    # 0.68 m Highland wire-strung clarsach harp (upright:[0,1,0], y = -0.28 .. +0.40, z = -0.02 .. +0.28)
    # LeftHand wide-grips the curved forepillar at [0, 0, 0]!
    m = SculptMesh()
    # Bowed Highland forepillar passing right through [0, 0, 0] (+Z side of triangle, arching forward!)
    fp_pts = [
        [0.0, -0.265, 0.145], [0.0, -0.140, 0.032], [0.0, 0.000, 0.000],
        [0.0,  0.165, 0.012], [0.0,  0.355, 0.068],
    ]
    sweep_curve(m, fp_pts, [0.018, 0.022, 0.023, 0.022, 0.020], [0.014, 0.016, 0.016, 0.016, 0.015], uv_pine, n_sides=12)
    # Cast bell-bronze Urnes beast-head prow mount at top of forepillar (+0.355, +0.068)
    add_sphere(m, [0.0, 0.365, 0.056], [0.020, 0.028, 0.030], uv_bronze, n_lat=8, n_lon=12)

    # Hollowed pinewood soundbox climbing rearward from (-0.275, +0.165) up to (+0.295, +0.285)
    sb_st = [
        (-0.275, 0.165, 0.052, 0.036),
        (-0.120, 0.198, 0.048, 0.034),
        (0.060,  0.236, 0.040, 0.028),
        (0.295,  0.282, 0.028, 0.022),
    ]
    sb_rings = np.zeros((len(sb_st), 16, 3), dtype=float)
    for i, (yv, zv, wx, dz) in enumerate(sb_st):
        for k, a in enumerate(np.linspace(0.0, 2.0 * math.pi, 16, endpoint=False)):
            sb_rings[i, k] = [wx * math.cos(a), yv, zv + dz * math.sin(a)]
    add_loft(m, sb_rings, PbrAtlas512.UV_HERO_TOP, cap0=True, cap1=True)

    # S-curved bronze-cheeked harmonic neck joining forepillar top (+0.365, +0.068) to soundbox top (+0.295, +0.282)
    nk_pts = [
        [0.0, 0.365, 0.068], [0.0, 0.388, 0.128], [0.0, 0.342, 0.212], [0.0, 0.295, 0.282],
    ]
    sweep_curve(m, nk_pts, [0.022, 0.024, 0.022, 0.020], 0.017, uv_bronze, n_sides=10)
    # 10 gleaming brass wire strings + tuning pins!
    for k in range(10):
        f = (k + 0.8) / 11.2
        yn = 0.375 - 0.075 * f
        zn = 0.082 + 0.188 * f
        ys = -0.245 + 0.510 * f
        zs = 0.162 + 0.105 * f
        sweep_curve(m, [[0.0, yn, zn], [0.0, ys, zs]], 0.0011, 0.0011, uv_wire, n_sides=5)
        add_lathe(m, [0.0, yn, zn], 'x', [(-0.024, 0.0028), (0.024, 0.0028)], uv_bronze, n_sides=8, cap0=True, cap1=True)

    # Dynamic 3-Node Tassel_0 -> Tassel_0_tip: 3 linked cast bell-bronze Clan oath-rings hanging from beast-prow [0, 0.355, 0.036]!
    l1, l2 = 0.068, 0.098
    m_t1 = SculptMesh()
    add_torus_ring(m_t1, [0.0, 0.0, 0.034], 0.030, 0.0048, 0.0048, uv_bronze, axis='x', n_seg=20, n_sides=7)
    m_t2 = SculptMesh()
    add_torus_ring(m_t2, [0.0, 0.0, 0.026], 0.032, 0.0050, 0.0050, uv_bronze, axis='y', n_seg=20, n_sides=7)
    add_torus_ring(m_t2, [0.0, 0.0, 0.068], 0.030, 0.0048, 0.0048, uv_bronze, axis='x', n_seg=20, n_sides=7)

    scene = {
        'root_name': 'ClarsachHarp',
        'root_mesh': m.finalize(),
        'children': [make_tassel_subtree([0.0, 0.352, 0.036], l1, l2, m_t1, m_t2)],
    }
    entry = prop_entry(
        'ard_skald_clarsach_harp',
        'Free-Clan Wire-Strung Pinewood & Bell-Bronze Skald Clarsach Harp',
        'L', 'wide', 'rustic_clansmen', 'Free Clans & Ardent', 'Ardent Cast-Bronze Panoply',
        upright=[0, 1, 0],
    )
    return scene, atlas.encode_blobs(), entry


def build_18_ard_bellfounder_crucible():
    atlas = PbrAtlas512()
    # Top Hero: Scorched dark graphite-plumbago refractory foundry crucible!
    atlas.set_hero_base('armor.uruk.slab_iron', tint=(0.38, 0.36, 0.40), contrast=1.26, metallic=0.25,
                        rough_bias=0.14, repeat_y=1.5, repeat_x=1.5, half='top')
    # Bottom Hero: White-gold incandescent molten sulfur-free tin-bronze bath!
    atlas.set_hero_base('paper.parchment', tint=(1.40, 0.82, 0.18), contrast=1.20,
                        rough_bias=-0.45, repeat_y=1.0, repeat_x=1.0, half='bot')
    ml_im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    md = ImageDraw.Draw(ml_im)
    for r_m, col in ((118, (224, 96, 18, 240)), (86, (255, 178, 42, 245)), (48, (255, 244, 158, 252))):
        md.ellipse([128 - r_m, 128 - r_m, 128 + r_m, 128 + r_m], fill=col)
    atlas.overlay_hero_art(ml_im, met_val=0.35, rough_val=0.14, bump_strength=1.8, half='bot')

    emissive = np.zeros((512, 512, 3), dtype=np.float32)
    emissive[256:512, :256] = atlas.alb[256:512, :256] * np.array([1.25, 0.78, 0.22], dtype=np.float32)

    uv_iron = atlas.set_slot(0, 'armor.uruk.slab_iron', tint=(0.46, 0.48, 0.52), metallic=0.88, rough_bias=-0.10)
    uv_oak = atlas.set_slot(1, 'wood.beam', tint=(0.58, 0.38, 0.22), contrast=1.20)
    uv_bronze = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.28, 1.02, 0.48), metallic=0.96, rough_bias=-0.38)

    # Upright (+Y up): gripped on insulated oak pouring-shank handle at [0,0,0], crucible pot at z = +0.22, rear T-bar at z = -0.22 -> 0.68 m span!
    pz = 0.22
    m = SculptMesh()
    # Insulated oak grip at [0,0,0] along Z + wrought-iron ring-shank encircling crucible waist
    add_lathe(m, [0.0, 0.0, 0.0], 'z', [(-0.22, 0.015), (-0.11, 0.019), (0.07, 0.019), (0.11, 0.013)], uv_oak, n_sides=14, cap0=True)
    add_lathe(m, [-0.085, 0.0, -0.22], 'x', [(0.0, 0.013), (0.170, 0.013)], uv_iron, n_sides=10, cap0=True, cap1=True)
    add_torus_ring(m, [0.0, 0.010, pz], 0.098, 0.009, 0.012, uv_iron, axis='y', n_seg=26, n_sides=8)
    sweep_curve(m, [[0.0, 0.010, pz + 0.098], [0.0, 0.010, pz + 0.220]], 0.012, 0.012, uv_iron, n_sides=10)

    # Plumbago crucible pot standing upright along Y at [0, -0.10..+0.13, pz] + glowing molten tin-bronze bath!
    add_lathe(m, [0.0, 0.0, pz], 'y', [
        (-0.105, 0.058), (-0.065, 0.082), (0.025, 0.094), (0.118, 0.098, 1.0), (0.128, 0.096),
    ], PbrAtlas512.UV_HERO_TOP, n_sides=24, cap0=True, flute_amp=0.04, flute_freq=4)
    add_lathe(m, [0.0, 0.0, pz], 'y', [(0.128, 0.084), (0.075, 0.080)], PbrAtlas512.UV_HERO_TOP, n_sides=24, flip=True)
    add_polar_disc(m, [0.0, 0.088, pz], 'y', 0.081, PbrAtlas512.UV_HERO_BOT, n_seg=24, n_rad=3, camber=0.004)

    # Detachable Slot_Ingot_0 -> bronze_bell_slug (stamped cast bell-bronze feeder ingot slug protruding at angle from bath!)
    m_ing = SculptMesh()
    R_in = rot_x(-26.0) @ rot_z(14.0)
    add_oriented_box(m_ing, [0.0, 0.032, 0.0], [0.044, 0.096, 0.032], uv_bronze, R=R_in, subdiv=2)
    add_torus_ring(m_ing, [0.0, 0.074, -0.018], 0.016, 0.004, 0.004, uv_bronze, axis='x', n_seg=14, n_sides=6)

    scene = {
        'root_name': 'BellfounderCrucible',
        'root_mesh': m.finalize(),
        'children': [{
            'name': 'Slot_Ingot_0',
            'mesh': m_ing.finalize(),
            'translation': [0.0, 0.086, pz],
            'extras': {'slot': 'ingot_0', 'prop_id': 'bronze_bell_slug'},
            'children': [],
        }],
    }
    entry = prop_entry(
        'ard_bellfounder_crucible',
        'Kopparberg Iron-Shanked Molten Tin-Bronze Crucible & Bell-Slug',
        'R', 'wide', 'rustic_clansmen', 'Free Clans & Ardent', 'Ardent Cast-Bronze Panoply',
        upright=[0, 1, 0],
        slots={'Slot_Ingot_0': 'bronze_bell_slug'},
    )
    return scene, atlas.encode_blobs(emissive_arr=emissive), entry


def build_19_ard_peat_flachter_spade():
    atlas = PbrAtlas512()
    # Top Hero: Fibrous dark-chocolate Highland moorland peat brick crowned with purple heather roots!
    atlas.set_hero_base('cloth.weave.burlap', tint=(0.34, 0.22, 0.15), contrast=1.28,
                        rough_bias=0.16, repeat_y=2.5, repeat_x=2.5, half='top')
    pt_im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    pd = ImageDraw.Draw(pt_im)
    rng = np.random.default_rng(119)
    pd.rectangle([0, 0, 256, 56], fill=(72, 88, 38, 225))
    for _ in range(42):
        hx, hy = int(rng.integers(8, 248)), int(rng.integers(4, 52))
        pd.ellipse([hx - 5, hy - 4, hx + 5, hy + 4], fill=(168, 68, 152, 235))
    atlas.overlay_hero_art(pt_im, met_val=0.0, rough_val=0.88, bump_strength=3.8, half='top')

    uv_larch = atlas.set_slot(0, 'wood.beam', tint=(0.82, 0.58, 0.36), contrast=1.20)
    uv_steel = atlas.set_slot(1, 'metal.steel.hammered', tint=(0.72, 0.75, 0.80), metallic=0.90, rough_bias=-0.20)
    uv_bronze = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.18, 0.94, 0.46), metallic=0.92, rough_bias=-0.28)
    uv_antler = atlas.set_slot(3, 'plaster.ganch.carved', tint=(0.94, 0.88, 0.76), rough_bias=-0.12)

    # 1.32 m Highland winged peat-cutting flachter spade (y = -0.52 .. +0.80)
    m = SculptMesh()
    pts_s = [[0.0, y, -0.022 * math.sin(math.pi * (y + 0.50) / 1.02)] for y in np.linspace(-0.50, 0.52, 19)]
    sweep_curve(m, pts_s, 0.0175, 0.0165, uv_larch, n_sides=12)
    # Stag-antler T-crutch handle at -0.51 & bronze foot-step spur at +0.48
    add_lathe(m, [0.0, -0.51, 0.0], 'z', [(-0.072, 0.014), (0.0, 0.017), (0.072, 0.014)], uv_antler, n_sides=12, cap0=True, cap1=True)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [(0.45, 0.019), (0.53, 0.021)], uv_bronze, n_sides=14)
    add_oriented_box(m, [0.0, 0.49, 0.052], [0.022, 0.016, 0.088], uv_bronze)

    # Asymmetric winged steel flachter blade (+0.52 .. +0.80, flat back at x = -0.012, right-angle side cutting wing on +Z!)
    add_oriented_box(m, [-0.010, 0.660, 0.0], [0.006, 0.280, 0.136], uv_steel, subdiv=2)
    # Right-angle side slicing feather wing along +Z edge (+0.066, projecting +X to cut two faces of peat at once!)
    add_oriented_box(m, [0.024, 0.665, 0.066], [0.068, 0.270, 0.006], uv_steel, subdiv=2)

    # Child Slot_Peat_0 -> heather_peat_brick resting squarely on the winged spade blade!
    m_pt = SculptMesh()
    add_oriented_box(m_pt, [0.0, 0.0, 0.0], [0.072, 0.225, 0.112],
                     {'default': PbrAtlas512.UV_HERO_TOP}, subdiv=2)

    scene = {
        'root_name': 'PeatFlachter',
        'root_mesh': m.finalize(),
        'children': [{
            'name': 'Slot_Peat_0',
            'mesh': m_pt.finalize(),
            'translation': [0.029, 0.655, 0.004],
            'extras': {'slot': 'peat_0', 'prop_id': 'heather_peat_brick'},
            'children': [],
        }],
    }
    entry = prop_entry(
        'ard_peat_flachter_spade',
        'Ardent Crofter Winged Turf-Cutting Flachter Spade & Heather Peat Brick',
        'R', 'wide', 'rustic_clansmen', 'Free Clans & Ardent', 'Ardent Cast-Bronze Panoply',
        support=[0.0, -0.36, 0.0, 0.0, 0.36, 0.0],
        slots={'Slot_Peat_0': 'heather_peat_brick'},
    )
    return scene, atlas.encode_blobs(), entry


def build_20_ard_drover_pike_goad():
    atlas = PbrAtlas512()
    atlas.set_hero_base('armor.lamellar.bronze', tint=(1.18, 0.94, 0.46), contrast=1.22, metallic=0.92,
                        rough_bias=-0.28, repeat_y=2.0, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    draw_clan_runes_and_fir(ImageDraw.Draw(im), 16, 92, 240, 164)
    atlas.overlay_hero_art(im, met_val=0.90, rough_val=0.24, bump_strength=3.2, half='top')

    uv_fir = atlas.set_slot(0, 'wood.beam', tint=(0.76, 0.52, 0.32), contrast=1.20)
    uv_leather = atlas.set_slot(1, 'leather.buckskin', tint=(0.56, 0.32, 0.18), contrast=1.22)
    uv_bronze = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.22, 0.98, 0.48), metallic=0.93, rough_bias=-0.32)

    # 1.65 m Koppardal timber-rafter bronze pike-hook & Jarnhold horse-drover lash (y = -0.62 .. +1.03)
    m = SculptMesh()
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.58, 0.78, 20)], 0.0175, 0.0175, uv_fir, n_sides=12)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [(-0.62, 0.005), (-0.57, 0.020)], uv_bronze, n_sides=12, cap0=True)
    sweep_curve(m, [[0.0, -0.14, 0.0], [0.0, 0.16, 0.0]], 0.0195, 0.0195, uv_leather, n_sides=12, flute_amp=0.06, flute_freq=8)
    # Coiled braided Jarnhold horse-drover lash looped below upper collar (+0.28 .. +0.46)
    for yc_l, rl in ((0.38, 0.048), (0.36, 0.052), (0.34, 0.046)):
        add_torus_ring(m, [0.0, yc_l, -0.042], rl, 0.0055, 0.0055, uv_leather, axis='x', n_seg=18, n_sides=6)

    # Socketed cast tin-bronze timber-rafter pike point (+0.76 .. +1.03) + curved cant-hook (+Z)!
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (0.75, 0.020), (0.84, 0.022), (0.94, 0.012), (1.03, 0.003),
    ], PbrAtlas512.UV_HERO_TOP, n_sides=12, cap1=True)
    sweep_curve(m, [
        [0.0, 0.85, 0.014], [0.0, 0.88, 0.088], [0.0, 0.82, 0.132], [0.0, 0.76, 0.108],
    ], [0.016, 0.013, 0.009, 0.003], [0.011, 0.009, 0.007, 0.003], PbrAtlas512.UV_HERO_TOP, n_sides=10)

    entry = prop_entry(
        'ard_drover_pike_goad',
        'Koppardal & Jarnhold Cast-Bronze Timber-Pike & Drover Lash',
        'R', 'wide', 'rustic_clansmen', 'Free Clans & Ardent', 'Ardent Cast-Bronze Panoply',
        support=[0.0, -0.35, 0.0, 0.0, 0.55, 0.0],
    )
    return single_node_scene('ard_drover_pike_goad', m), atlas.encode_blobs(), entry


def build_21_ard_excise_valinch_thief():
    atlas = PbrAtlas512()
    # Top Hero: Hammered red-copper Highland distillery spirit-thief ("valinch") w/ Excise proof graduations!
    atlas.set_hero_base('dalab/cahokia-copper-repousse', tint=(1.18, 0.68, 0.44), contrast=1.22, metallic=0.92,
                        rough_bias=-0.28, repeat_y=2.0, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    bz = (246, 206, 92, 245)
    amber_gl = (238, 148, 24, 245)
    # Sight-glass window showing golden Hearth-Peat cask-strength whisky & brass Excise ticks!
    d.rounded_rectangle([96, 56, 160, 200], radius=14, fill=amber_gl, outline=bz, width=5)
    for yt in range(72, 192, 16):
        d.line([(82, yt), (104, yt)], fill=bz, width=2)
    atlas.overlay_hero_art(im, met_val=0.75, rough_val=0.20, bump_strength=3.0, half='top')

    uv_brass = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.26, 1.04, 0.54), metallic=0.95, rough_bias=-0.38)
    uv_glass = atlas.set_slot(1, 'glass.moonglass.leaded', tint=(1.18, 0.88, 0.36), metallic=0.14, rough_bias=-0.50)

    # 0.54 m copper valinch held by thumb/pinch at [0,0,0] (upright:[0,1,0], y = -0.44 .. +0.10) + side brass proof-hydrometer!
    m = SculptMesh()
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.440, 0.0045), (-0.415, 0.0085), (-0.280, 0.014), (-0.195, 0.032, 1.0),
        (-0.115, 0.034, 1.0), (-0.045, 0.016), (0.078, 0.011), (0.098, 0.014),
    ], PbrAtlas512.UV_HERO_TOP, n_sides=22, cap0=True, cap1=True, flute_amp=0.02, flute_freq=12)
    for yr, rr in ((-0.205, 0.031), (-0.105, 0.032), (-0.005, 0.015), (0.095, 0.014)):
        add_torus_ring(m, [0.0, yr, 0.0], rr, 0.0024, 0.0028, uv_brass, axis='y', n_seg=20, n_sides=6)
    # Finger suspension ring at [0, +0.025, -0.024] + clipped brass & glass Excise proof-hydrometer at z = +0.038!
    add_torus_ring(m, [0.0, 0.025, -0.024], 0.016, 0.0028, 0.0028, uv_brass, axis='x', n_seg=16, n_sides=6)
    for yc_c in (-0.085, -0.225):
        add_oriented_box(m, [0.0, yc_c, 0.024], [0.012, 0.008, 0.032], uv_brass)
    add_lathe(m, [0.0, 0.0, 0.040], 'y', [
        (-0.295, 0.009), (-0.275, 0.012), (-0.245, 0.005), (-0.165, 0.014), (-0.115, 0.0045), (-0.035, 0.0040),
    ], uv_glass, n_sides=16, cap0=True, cap1=True)
    add_sphere(m, [0.0, -0.282, 0.040], [0.010, 0.012, 0.010], uv_brass, n_lat=7, n_lon=12)

    entry = prop_entry(
        'ard_excise_valinch_thief',
        'Ardent Hammered-Copper Whisky Cask Valinch & Brass Proof-Hydrometer',
        'R', 'pinch', 'rustic_clansmen', 'Free Clans & Ardent', 'Ardent Cast-Bronze Panoply',
        upright=[0, 1, 0],
    )
    return single_node_scene('ard_excise_valinch_thief', m), atlas.encode_blobs(), entry


def build_22_ard_cooper_croze_and_hoop():
    atlas = PbrAtlas512()
    # Top Hero: Gleaming riveted tin-bronze hogshead cask hoop (clay=0 Ardent cooperage signature!)
    atlas.set_hero_base('armor.lamellar.bronze', tint=(1.22, 0.98, 0.48), contrast=1.18, metallic=0.94,
                        rough_bias=-0.32, repeat_y=1.0, repeat_x=3.0, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    for xr in range(20, 256, 36):
        d.ellipse([xr - 8, 92, xr + 8, 108], fill=(252, 220, 118, 250), outline=(48, 34, 16, 235), width=2)
        d.ellipse([xr - 8, 148, xr + 8, 164], fill=(252, 220, 118, 250), outline=(48, 34, 16, 235), width=2)
    atlas.overlay_hero_art(im, met_val=0.95, rough_val=0.20, bump_strength=3.2, half='top')

    uv_oak = atlas.set_slot(0, 'wood.beam', tint=(0.74, 0.48, 0.28), contrast=1.22, rough_bias=-0.10)
    uv_bronze = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.26, 1.02, 0.52), metallic=0.95, rough_bias=-0.36)

    # Ø 0.46 m riveted tin-bronze hogshead hoop + curved oak stave-grooving croze plane gripped at [0, 0, 0] in LeftHand!
    m = SculptMesh()
    # Curved crescent oak croze fence & twin turned handles around [0, 0, 0]
    cr_pts = [[-0.015, yv, 0.042 * (yv / 0.18) ** 2] for yv in np.linspace(-0.18, 0.18, 15)]
    sweep_curve(m, cr_pts, 0.024, 0.018, uv_oak, n_sides=12)
    add_oriented_box(m, [0.018, 0.0, 0.012], [0.068, 0.110, 0.028], uv_oak, subdiv=2)
    # Bronze cutter tooth & oak wedge in croze stock
    add_oriented_box(m, [0.036, 0.0, 0.030], [0.026, 0.024, 0.018], uv_bronze)
    # Ø 0.46 m (r = 0.23 m) flat-band riveted tin-bronze hogshead hoop hanging from [0, 0, +0.02] to [0, 0, +0.48]!
    angs = np.linspace(0.0, 2.0 * math.pi, 36, endpoint=False)
    hp_rings = np.zeros((2, 36, 3), dtype=float)
    for k, a in enumerate(angs):
        cy_h = 0.230 * math.sin(a)
        cz_h = 0.245 - 0.230 * math.cos(a)
        hp_rings[0, k] = [-0.020, cy_h, cz_h]
        hp_rings[1, k] = [0.020, cy_h, cz_h]
    add_loft(m, hp_rings, PbrAtlas512.UV_HERO_TOP, cap0=False, cap1=False)
    # Inner face of bronze hoop band so double-sided thickness reads solid
    hp_in = np.zeros((2, 36, 3), dtype=float)
    for k, a in enumerate(angs):
        cy_h = 0.223 * math.sin(a)
        cz_h = 0.245 - 0.223 * math.cos(a)
        hp_in[0, k] = [0.020, cy_h, cz_h]
        hp_in[1, k] = [-0.020, cy_h, cz_h]
    add_loft(m, hp_in, uv_bronze, cap0=False, cap1=False)

    entry = prop_entry(
        'ard_cooper_croze_and_hoop',
        'Ardent Oak Stave-Plane Croze & Riveted Tin-Bronze Hogshead Hoop',
        'L', 'fist', 'rustic_clansmen', 'Free Clans & Ardent', 'Ardent Cast-Bronze Panoply',
    )
    return single_node_scene('ard_cooper_croze_and_hoop', m), atlas.encode_blobs(), entry


def build_23_ard_bronze_whisky_quaich():
    atlas = PbrAtlas512()
    # Top Hero: Cast tin-bronze Highland friendship quaich bowl w/ Celtic interlace & radial stave ribs!
    atlas.set_hero_base('armor.lamellar.bronze', tint=(1.24, 1.00, 0.48), contrast=1.18, metallic=0.95,
                        rough_bias=-0.36, repeat_y=1.5, repeat_x=2.0, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    draw_clan_runes_and_fir(ImageDraw.Draw(im), 8, 18, 248, 68)
    atlas.overlay_hero_art(im, met_val=0.94, rough_val=0.20, bump_strength=3.0, half='top')

    # Bottom Hero: Rich burnished-gold Hearth-Peat Scotch whisky meniscus!
    atlas.set_hero_base('paper.parchment', tint=(1.22, 0.72, 0.16), contrast=0.72,
                        rough_bias=-0.58, rough_scale=0.25, repeat_y=1.0, repeat_x=1.0, half='bot')
    wq = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    wd = ImageDraw.Draw(wq)
    wd.ellipse([12, 12, 244, 244], outline=(255, 224, 128, 235), width=12)
    wd.ellipse([76, 62, 146, 108], fill=(255, 242, 188, 180))
    atlas.overlay_hero_art(wq, met_val=0.06, rough_val=0.06, bump_strength=1.0, half='bot')

    uv_bronze_in = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.30, 1.06, 0.54), metallic=0.96, rough_bias=-0.40)

    # Ø 0.13 m shallow two-lugged bronze quaich (cx = 0.032, cz = 0.0, y = -0.024 .. +0.040, point:[0.084,0.04,-0.04])
    cx, cz = 0.032, 0.0
    m_v = SculptMesh()
    add_lathe(m_v, [cx, 0.0, cz], 'y', [
        (-0.024, 0.036, 0.0), (-0.018, 0.038, 0.3), (-0.008, 0.052, 1.0),
        (0.022,  0.064, 1.0), (0.040,  0.066, 0.6),
    ], PbrAtlas512.UV_HERO_TOP, n_sides=24, cap0=True, flute_amp=0.025, flute_freq=12)
    add_lathe(m_v, [cx, 0.0, cz], 'y', [
        (0.040, 0.0625), (0.018, 0.0575), (-0.004, 0.0445), (-0.014, 0.0240),
    ], uv_bronze_in, n_sides=24, cap1=True, flip=True)
    # Twin flat Celtic-engraved quaich friendship lugs along +-Z!
    for sgn in (-1.0, 1.0):
        add_oriented_box(m_v, [cx, 0.035, sgn * 0.082], [0.034, 0.007, 0.042], PbrAtlas512.UV_HERO_TOP, subdiv=2)

    children = build_sip_children(cx, cz, [
        ('Sip_0', 0.032, 0.0595, 0),
        ('Sip_1', 0.014, 0.0535, 1),
        ('Sip_2', -0.004, 0.0410, 2),
    ], PbrAtlas512.UV_HERO_BOT)

    scene = {'root_name': 'Vessel', 'root_mesh': m_v.finalize(), 'children': children}
    entry = prop_entry(
        'ard_bronze_whisky_quaich',
        'Ardent Two-Lugged Cast Tin-Bronze Hearth-Peat Whisky Quaich',
        'R', 'flat', 'rustic_clansmen', 'Free Clans & Ardent', 'Ardent Cast-Bronze Panoply',
        upright=[0, 1, 0],
        point=[0.084, 0.040, -0.040],
        edible={'kind': 'drink', 'mode': 'drink', 'stages': ['Sip_0', 'Sip_1', 'Sip_2']},
    )
    return scene, atlas.encode_blobs(), entry


def build_24_ard_kantsi_feast_horn():
    atlas = PbrAtlas512()
    # Top Hero: Dark ribbed Caucasian ram/yak horn collar-mounted in nielloed bell-bronze!
    atlas.set_hero_base('wood.kundal.abysslac', tint=(0.38, 0.30, 0.26), contrast=1.24,
                        rough_bias=-0.22, repeat_y=2.0, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    im_m = Image.new('L', (256, 256), 15)
    d = ImageDraw.Draw(im)
    dm = ImageDraw.Draw(im_m)
    bz = (244, 202, 92, 248)
    d.rectangle([0, 0, 256, 52], fill=bz)
    d.rectangle([0, 118, 256, 152], fill=bz)
    dm.rectangle([0, 0, 256, 52], fill=242)
    dm.rectangle([0, 118, 256, 152], fill=242)
    draw_clan_runes_and_fir(d, 8, 8, 248, 44)
    atlas.overlay_hero_art(im, bump_strength=3.4, met_pil=im_m, rough_val=0.22, half='top')

    # Bottom Hero: Deep ruby Cut-cask supra wine / amber malt meniscus!
    atlas.set_hero_base('cloth.silk', tint=(0.92, 0.14, 0.22), contrast=0.80,
                        rough_bias=-0.58, rough_scale=0.25, repeat_y=1.0, repeat_x=1.0, half='bot')
    wn = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    wd = ImageDraw.Draw(wn)
    wd.ellipse([12, 12, 244, 244], outline=(244, 148, 162, 225), width=12)
    wd.ellipse([76, 62, 138, 104], fill=(255, 210, 218, 175))
    atlas.overlay_hero_art(wn, met_val=0.05, rough_val=0.06, bump_strength=1.0, half='bot')

    uv_bronze = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.26, 1.02, 0.50), metallic=0.95, rough_bias=-0.36)
    uv_in = atlas.set_slot(1, 'wood.kundal.abysslac', tint=(0.24, 0.16, 0.14), rough_bias=-0.20)

    # Sweeping Caucasian kantsi horn (upright:[0,1,0], gripped at [0,0,0], wide vertical rim round [0.028, +0.115, +0.048], its edge at point:[0.064,0.117,0.02], point_l:[0.064,-0.117,-0.076])
    mx, mz = 0.028, 0.048
    m_v = SculptMesh()
    # Lower curved horn tip sweeping from [mx, 0.03, mz-0.015] through [0, 0, 0] down to curled ram-finial tip!
    tip_pts = [
        [mx, 0.032, mz - 0.012],
        [0.010, -0.012, 0.005],
        [-0.005, -0.088, -0.032],
        [0.008, -0.145, 0.028],
        [0.022, -0.155, 0.115],
        [0.026, -0.118, 0.162],
    ]
    tip_r = [0.034, 0.026, 0.020, 0.014, 0.009, 0.005]
    sweep_curve(m_v, tip_pts, tip_r, tip_r, PbrAtlas512.UV_HERO_TOP, n_sides=18, flute_amp=0.04, flute_freq=10)
    add_sphere(m_v, [0.026, -0.114, 0.166], [0.011, 0.013, 0.014], uv_bronze, n_lat=7, n_lon=10)
    # Upper vertical horn throat & chased bronze lip at [mx, 0.025..0.116, mz] so Sip_0..2 sit cleanly inside!
    add_lathe(m_v, [mx, 0.0, mz], 'y', [
        (0.025, 0.033), (0.065, 0.041), (0.108, 0.046), (0.116, 0.047),
    ], PbrAtlas512.UV_HERO_TOP, n_sides=24)
    add_lathe(m_v, [mx, 0.0, mz], 'y', [
        (0.116, 0.0435), (0.072, 0.0380), (0.030, 0.0295), (0.022, 0.0180),
    ], uv_in, n_sides=24, cap1=True, flip=True)
    add_torus_ring(m_v, [mx, 0.115, mz], 0.0455, 0.0022, 0.0028, uv_bronze, axis='y', n_seg=24, n_sides=6)

    children = build_sip_children(mx, mz, [
        ('Sip_0', 0.102, 0.0418, 0),
        ('Sip_1', 0.068, 0.0372, 1),
        ('Sip_2', 0.036, 0.0302, 2),
    ], PbrAtlas512.UV_HERO_BOT)

    scene = {'root_name': 'Vessel', 'root_mesh': m_v.finalize(), 'children': children}
    entry = prop_entry(
        'ard_kantsi_feast_horn',
        'Ardent Marani Nielloed Bell-Bronze & Ram-Horn Supra Kantsi',
        'R', 'fist', 'rustic_clansmen', 'Free Clans & Ardent', 'Ardent Cast-Bronze Panoply',
        upright=[0, 1, 0],
        point=[0.064, 0.117, 0.020],
        point_l=[0.064, -0.117, -0.076],
        edible={'kind': 'drink', 'mode': 'drink', 'stages': ['Sip_0', 'Sip_1', 'Sip_2']},
    )
    return scene, atlas.encode_blobs(), entry


def build_25_ard_frostoat_bannock_cheese():
    atlas = PbrAtlas512()
    # Top Hero: Griddle-toasted frostoat quarter-bannock topped with smoked golden koliba sheep-cheese & thyme!
    atlas.set_hero_base('paper.parchment', tint=(1.02, 0.78, 0.44), contrast=1.22,
                        rough_bias=0.04, repeat_y=2.0, repeat_x=2.0, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    rng = np.random.default_rng(125)
    # Melted golden-smoked braided koliba sheep-cheese slices across top center + toasted oat speckles!
    d.rounded_rectangle([38, 42, 218, 214], radius=28, fill=(246, 208, 116, 235), outline=(178, 112, 34, 225), width=6)
    for yb in range(68, 198, 26):
        d.arc([52, yb - 10, 204, yb + 18], 0, 180, fill=(208, 146, 54, 205), width=4)
    for _ in range(36):
        tx, ty = int(rng.integers(24, 232)), int(rng.integers(24, 232))
        d.ellipse([tx - 3, ty - 2, tx + 3, ty + 2], fill=(64, 114, 42, 225))
    atlas.overlay_hero_art(im, met_val=0.0, rough_val=0.46, bump_strength=3.0, half='top')

    # Bottom Hero: Coarse stone-ground frostoat & golden cheese bite cross-section!
    atlas.set_hero_base('cloth.weave.burlap', tint=(0.98, 0.80, 0.48), contrast=1.22,
                        rough_bias=0.10, repeat_y=2.5, repeat_x=2.5, half='bot')
    uv_bot = atlas.set_slot(0, 'paper.parchment', tint=(0.82, 0.56, 0.28), contrast=1.22, rough_bias=0.08)

    z_min, z_max = -0.055, 0.075

    def eval_bannock(u, s):
        # Triangular quarter-round griddle bannock wedge tapering cleanly toward +Z tip!
        half_y = 0.064 * (1.0 - 0.62 * (s ** 1.25)) * math.sqrt(max(0.0, 1.0 - 0.06 * u * u))
        y = u * half_y
        z = z_min + s * (z_max - z_min)
        env = math.sqrt(max(0.0, 1.0 - (u ** 4))) * math.sin(math.pi * min(0.999, max(0.001, 0.05 + 0.90 * s))) ** 0.4
        cheese_bump = 0.0055 * max(0.0, 1.0 - 1.6 * u * u) * math.sin(math.pi * min(0.99, max(0.01, s)))
        x_mid = 0.028
        half_th = 0.0125 * env
        return (
            np.array([x_mid + half_th + cheese_bump, y, z]),
            np.array([x_mid - 0.85 * half_th, y, z]),
            (0.5 + 0.48 * u, np.clip(s, 0.01, 0.99)),
        )

    s0 = lambda _u: 0.0
    sc2 = lambda u: 0.33 - 0.06 * (1.0 - u * u) + 0.018 * math.cos(5.0 * math.pi * u)
    sc1 = lambda u: 0.66 - 0.07 * (1.0 - u * u) + 0.018 * math.cos(5.0 * math.pi * u)
    s1 = lambda _u: 1.0

    m_b0, m_b1, m_b2 = SculptMesh(), SculptMesh(), SculptMesh()
    add_bite_stage_patch(m_b0, eval_bannock, sc1, s1, PbrAtlas512.UV_HERO_TOP, uv_bot, PbrAtlas512.UV_HERO_BOT, True, False)
    add_bite_stage_patch(m_b1, eval_bannock, sc2, sc1, PbrAtlas512.UV_HERO_TOP, uv_bot, PbrAtlas512.UV_HERO_BOT, True, True)
    add_bite_stage_patch(m_b2, eval_bannock, s0, sc2, PbrAtlas512.UV_HERO_TOP, uv_bot, PbrAtlas512.UV_HERO_BOT, False, True)

    scene = {
        'root_name': 'FoodRoot',
        'root_mesh': None,
        'children': [
            {'name': 'Bite_0', 'mesh': m_b0.finalize(), 'translation': [0.0, 0.0, 0.0], 'extras': {'stage': 0, 'edible': 'food'}, 'children': []},
            {'name': 'Bite_1', 'mesh': m_b1.finalize(), 'translation': [0.0, 0.0, 0.0], 'extras': {'stage': 1, 'edible': 'food'}, 'children': []},
            {'name': 'Bite_2', 'mesh': m_b2.finalize(), 'translation': [0.0, 0.0, 0.0], 'extras': {'stage': 2, 'edible': 'food'}, 'children': []},
        ],
    }
    entry = prop_entry(
        'ard_frostoat_bannock_cheese',
        'Ardent Griddle-Toasted Frostoat Quarter-Bannock & Smoked Koliba Cheese',
        'L', 'flat', 'rustic_clansmen', 'Free Clans & Ardent', 'Ardent Cast-Bronze Panoply',
        edible={'kind': 'food', 'mode': 'eat', 'stages': ['Bite_0', 'Bite_1', 'Bite_2']},
    )
    return scene, atlas.encode_blobs(), entry


# ==============================================================================
# GROUP C — The Cut, Dilihan & Scyvoi Border (D1–D4 — 8 Props, #26..#33)
# ==============================================================================
def build_26_dil_aidol_caliper_lockplate():
    atlas = PbrAtlas512()
    # Top Hero: Oiled walnut gunsmith inspection board w/ engraved Aidol Quiet-Copy blueprint grid!
    atlas.set_hero_base('wood.kundal.abysslac', tint=(0.72, 0.44, 0.28), contrast=1.18,
                        rough_bias=-0.16, repeat_y=1.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    chalk = (224, 232, 240, 175)
    for g in range(32, 256, 32):
        d.line([(g, 16), (g, 240)], fill=chalk, width=1)
        d.line([(16, g), (240, g)], fill=chalk, width=1)
    d.arc([48, 56, 208, 200], 0, 270, fill=(246, 208, 96, 220), width=3)
    atlas.overlay_hero_art(im, met_val=0.05, rough_val=0.45, bump_strength=2.2, half='top')

    uv_steel = atlas.set_slot(0, 'armor.republic.cuirass_steel', tint=(0.86, 0.90, 0.96), metallic=0.94, rough_bias=-0.30)
    uv_blued = atlas.set_slot(1, 'armor.lamellar.iron', tint=(0.32, 0.40, 0.56), metallic=0.90, rough_bias=-0.26)
    uv_brass = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.26, 1.04, 0.52), metallic=0.95, rough_bias=-0.38)

    # Rests on LeftHand open palm (+X up): 0.26 x 0.14 m gunsmith inspection board + Republican lockplate + brass vernier gauge!
    m = SculptMesh()
    add_oriented_box(m, [0.008, 0.0, 0.0], [0.010, 0.255, 0.140],
                     {'default': PbrAtlas512.UV_HERO_TOP}, subdiv=2)
    # Disassembled banana-curved Republican steel rifle lockplate mounted at z = -0.024
    lp_pts = [[0.016, yv, -0.024 + 0.012 * (1.0 - (yv / 0.095) ** 2)] for yv in np.linspace(-0.095, 0.095, 13)]
    sweep_curve(m, lp_pts, [0.016, 0.022, 0.026, 0.028, 0.028, 0.026, 0.025, 0.026, 0.025, 0.022, 0.018, 0.014, 0.008],
                0.0045, uv_steel, n_sides=10)
    # Sliding graduated brass vernier reverse-engineering caliper gauge along z = +0.036!
    add_oriented_box(m, [0.016, 0.0, 0.038], [0.005, 0.215, 0.014], uv_brass, subdiv=2)
    for y_jaw in (-0.072, 0.046):
        add_oriented_box(m, [0.018, y_jaw, 0.018], [0.007, 0.014, 0.052], uv_brass)

    # Detachable Slot_Part_0 -> aidol_lock_sear (blued-steel S-cocking hammer, V-mainspring & tumbler sear!)
    m_pt = SculptMesh()
    sweep_curve(m_pt, [[0.0, -0.042, 0.012], [0.004, -0.010, -0.018], [0.004, 0.024, 0.008], [0.004, 0.036, 0.026]],
                [0.009, 0.008, 0.007, 0.011], 0.005, uv_blued, n_sides=8)
    sweep_curve(m_pt, [[0.002, -0.058, -0.018], [0.002, 0.018, -0.024], [0.002, -0.042, -0.004]],
                0.0035, 0.0040, uv_blued, n_sides=6)
    add_lathe(m_pt, [0.0, -0.012, -0.008], 'x', [(0.0, 0.014), (0.009, 0.014)], uv_brass, n_sides=12, cap1=True)

    scene = {
        'root_name': 'AidolLockplate',
        'root_mesh': m.finalize(),
        'children': [{
            'name': 'Slot_Part_0',
            'mesh': m_pt.finalize(),
            'translation': [0.018, 0.012, -0.018],
            'extras': {'slot': 'part_0', 'prop_id': 'aidol_lock_sear'},
            'children': [],
        }],
    }
    entry = prop_entry(
        'dil_aidol_caliper_lockplate',
        'Aidol Gunsmith Republican Lockplate & Brass Vernier Gauge',
        'L', 'flat', 'izani', 'Iziz & Regional Marches', 'Dilihan & Cut Border Props',
        upright=[1, 0, 0],
        slots={'Slot_Part_0': 'aidol_lock_sear'},
    )
    return scene, atlas.encode_blobs(), entry


def build_27_dil_zeer_porous_cooler_jar():
    atlas = PbrAtlas512()
    # Top Hero: Sweat-beaded unglazed buff-pink evaporative terracotta zeer jar w/ damp linen wrap!
    atlas.set_hero_base('plaster.ganch.carved', tint=(1.04, 0.78, 0.62), contrast=1.16,
                        rough_bias=0.06, repeat_y=1.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    rng = np.random.default_rng(127)
    # Damp dark evaporative cooling band + glistening water sweat beads!
    d.rectangle([0, 72, 256, 176], fill=(156, 98, 72, 135))
    for _ in range(55):
        bx, by = int(rng.integers(12, 244)), int(rng.integers(48, 212))
        d.ellipse([bx - 3, by - 4, bx + 3, by + 4], fill=(235, 248, 255, 210))
    atlas.overlay_hero_art(im, met_val=0.04, rough_val=0.36, bump_strength=2.8, half='top')

    # Bottom Hero: Crystal-clear chilled Cut spring water meniscus!
    atlas.set_hero_base('glass.moonglass.leaded', tint=(0.68, 0.98, 1.12), contrast=0.75,
                        rough_bias=-0.58, rough_scale=0.25, repeat_y=1.0, repeat_x=1.0, half='bot')
    wt = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    wd = ImageDraw.Draw(wt)
    wd.ellipse([12, 12, 244, 244], outline=(228, 250, 255, 235), width=12)
    wd.ellipse([78, 64, 148, 112], fill=(246, 254, 255, 190))
    atlas.overlay_hero_art(wt, met_val=0.08, rough_val=0.05, bump_strength=0.8, half='bot')

    uv_linen = atlas.set_slot(0, 'cloth.weave.burlap', tint=(0.84, 0.88, 0.96), contrast=1.18, rough_bias=0.08)
    uv_in = atlas.set_slot(1, 'plaster.ganch.carved', tint=(0.68, 0.46, 0.36), rough_bias=-0.12)

    cx, cz = 0.046, 0.0
    m_v = SculptMesh()
    add_lathe(m_v, [cx, 0.0, cz], 'y', [
        (-0.135, 0.022), (-0.115, 0.054), (-0.045, 0.078), (0.025, 0.064),
        (0.068, 0.042), (0.118, 0.048), (0.126, 0.050),
    ], PbrAtlas512.UV_HERO_TOP, n_sides=26, cap0=True)
    add_lathe(m_v, [cx, 0.0, cz], 'y', [
        (0.126, 0.0455), (0.070, 0.0385), (0.020, 0.0560), (-0.055, 0.0640), (-0.105, 0.0240),
    ], uv_in, n_sides=26, cap1=True, flip=True)
    # Wet rag-linen neck wrap (+0.048 .. +0.098) & twin amphora ear handles (LeftHand grips -X ear at [0,0,0]!)
    add_lathe(m_v, [cx, 0.0, cz], 'y', [(0.048, 0.052), (0.072, 0.046, 1.0), (0.098, 0.048)],
              uv_linen, n_sides=22, flute_amp=0.04, flute_freq=6)
    for sgn_x in (-1.0, 1.0):
        sweep_curve(m_v, [
            [cx + sgn_x * 0.043, 0.088, 0.0],
            [cx + sgn_x * 0.076, 0.055, 0.0],
            [cx + sgn_x * 0.078, 0.005, 0.0],
            [cx + sgn_x * 0.062, -0.032, 0.0],
        ], 0.0085, 0.0070, PbrAtlas512.UV_HERO_TOP, n_sides=8)

    children = build_sip_children(cx, cz, [
        ('Sip_0', 0.112, 0.0435, 0),
        ('Sip_1', 0.068, 0.0378, 1),
        ('Sip_2', -0.025, 0.0580, 2),
    ], PbrAtlas512.UV_HERO_BOT, froth_ring=False)

    scene = {'root_name': 'Vessel', 'root_mesh': m_v.finalize(), 'children': children}
    entry = prop_entry(
        'dil_zeer_porous_cooler_jar',
        'Dilihan Wet-Linen Wrapped Evaporative Zeer Water Jar',
        'L', 'wide', 'izani', 'Iziz & Regional Marches', 'Dilihan & Cut Border Props',
        upright=[0, 1, 0],
        point=[0.085, 0.126, -0.031],
        edible={'kind': 'drink', 'mode': 'drink', 'stages': ['Sip_0', 'Sip_1', 'Sip_2']},
    )
    return scene, atlas.encode_blobs(), entry


def build_28_cut_measure_melon_half():
    atlas = PbrAtlas512()
    # Top Hero: Juicy glowing amber-orange Cut measure-melon flesh & central seed pocket!
    atlas.set_hero_base('paper.parchment', tint=(1.28, 0.64, 0.16), contrast=1.18,
                        rough_bias=-0.34, rough_scale=0.52, repeat_y=1.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    rng = np.random.default_rng(128)
    # Pale-green sub-rind halo + deep orange sweet flesh + seed hollow!
    d.ellipse([6, 6, 250, 250], outline=(148, 206, 86, 235), width=14)
    d.ellipse([78, 56, 178, 200], fill=(214, 88, 18, 215))
    for _ in range(28):
        sx, sy = int(rng.integers(92, 164)), int(rng.integers(70, 186))
        d.ellipse([sx - 5, sy - 3, sx + 5, sy + 3], fill=(248, 234, 176, 245), outline=(142, 76, 22, 210))
    atlas.overlay_hero_art(im, met_val=0.0, rough_val=0.22, bump_strength=2.6, half='top')

    # Bottom Hero: Ribbed dark-jade measure-melon rind stamped with brass/wax Dilihan market weight-seal!
    atlas.set_hero_base('bark.bamboo.jade', tint=(0.34, 0.78, 0.36), contrast=1.24,
                        rough_bias=-0.12, repeat_y=2.0, repeat_x=2.0, half='bot')
    rn_im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    rd = ImageDraw.Draw(rn_im)
    for xr in range(16, 256, 28):
        rd.line([(xr, 0), (xr, 256)], fill=(22, 58, 26, 215), width=5)
    # Stamped crimson-and-gold Dilihan quantized 0.24 m market weight-seal!
    rd.ellipse([86, 86, 170, 170], fill=(188, 36, 30, 245), outline=(248, 212, 92, 250), width=5)
    rd.ellipse([102, 102, 154, 154], outline=(248, 212, 92, 240), width=3)
    atlas.overlay_hero_art(rn_im, met_val=0.18, rough_val=0.38, bump_strength=3.4, half='bot')

    # Squat Ø 0.22 m measure-melon half-wedge held in LeftHand (x = +0.008..+0.072, y = -0.078..+0.078, z = -0.075..+0.095)
    z_min, z_max = -0.075, 0.095

    def eval_melon(u, s):
        z_rel = 2.0 * s - 1.0
        w_env = math.sqrt(max(0.0, 1.0 - 0.88 * z_rel * z_rel))
        y = u * 0.078 * w_env
        z = z_min + s * (z_max - z_min)
        # Concave juicy orange cut face on +X, deep ribbed squat-spherical green rind curving to +0.006 on -X!
        rib = 1.0 + 0.05 * math.cos(9.0 * u)
        dome = math.sqrt(max(0.0, 1.0 - u * u)) * w_env * rib
        x_top = 0.054 - 0.008 * dome  # slight seed-cavity scoop on +X cut face!
        x_bot = 0.054 - 0.048 * dome
        return (
            np.array([x_top, y, z]),
            np.array([x_bot, y, z]),
            (0.5 + 0.48 * u, np.clip(s, 0.01, 0.99)),
        )

    s0 = lambda _u: 0.0
    sc2 = lambda u: 0.34 - 0.06 * (1.0 - u * u) + 0.016 * math.cos(5.0 * math.pi * u)
    sc1 = lambda u: 0.67 - 0.07 * (1.0 - u * u) + 0.018 * math.cos(5.0 * math.pi * u)
    s1 = lambda _u: 1.0

    m_b0, m_b1, m_b2 = SculptMesh(), SculptMesh(), SculptMesh()
    add_bite_stage_patch(m_b0, eval_melon, sc1, s1, PbrAtlas512.UV_HERO_TOP, PbrAtlas512.UV_HERO_BOT, PbrAtlas512.UV_HERO_TOP, True, False)
    add_bite_stage_patch(m_b1, eval_melon, sc2, sc1, PbrAtlas512.UV_HERO_TOP, PbrAtlas512.UV_HERO_BOT, PbrAtlas512.UV_HERO_TOP, True, True)
    add_bite_stage_patch(m_b2, eval_melon, s0, sc2, PbrAtlas512.UV_HERO_TOP, PbrAtlas512.UV_HERO_BOT, PbrAtlas512.UV_HERO_TOP, False, True)

    scene = {
        'root_name': 'FoodRoot',
        'root_mesh': None,
        'children': [
            {'name': 'Bite_0', 'mesh': m_b0.finalize(), 'translation': [0.0, 0.0, 0.0], 'extras': {'stage': 0, 'edible': 'food'}, 'children': []},
            {'name': 'Bite_1', 'mesh': m_b1.finalize(), 'translation': [0.0, 0.0, 0.0], 'extras': {'stage': 1, 'edible': 'food'}, 'children': []},
            {'name': 'Bite_2', 'mesh': m_b2.finalize(), 'translation': [0.0, 0.0, 0.0], 'extras': {'stage': 2, 'edible': 'food'}, 'children': []},
        ],
    }
    entry = prop_entry(
        'cut_measure_melon_half',
        'The Cut Seal-Stamped Quantized Measure-Melon Half',
        'L', 'wide', 'izani', 'Iziz & Regional Marches', 'Dilihan & Cut Border Props',
        edible={'kind': 'food', 'mode': 'eat', 'stages': ['Bite_0', 'Bite_1', 'Bite_2']},
    )
    return scene, atlas.encode_blobs(), entry


def build_29_cut_circle_lichen_scraper():
    atlas = PbrAtlas512()
    # Top Hero: Non-magnetic cast tin-bronze mirror-rock cortex scraper blade!
    atlas.set_hero_base('armor.lamellar.bronze', tint=(1.20, 0.96, 0.48), contrast=1.20, metallic=0.93,
                        rough_bias=-0.30, repeat_y=1.5, repeat_x=1.5, half='top')
    # Bottom Hero: Concentric teal-and-ochre Cut antiseptic circlelichen rosettes overflowing pouch!
    atlas.set_hero_base('fibre.wicker', tint=(0.76, 0.68, 0.46), contrast=1.20,
                        rough_bias=0.08, repeat_y=2.0, repeat_x=2.0, half='bot')
    lc_im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    ld = ImageDraw.Draw(lc_im)
    for cx_l, cy_l, rl in ((82, 88, 46), (172, 102, 42), (124, 174, 48)):
        for rr, col in ((rl, (64, 178, 148, 240)), (int(rl * 0.68), (224, 186, 68, 235)), (int(rl * 0.36), (38, 118, 96, 245))):
            ld.ellipse([cx_l - rr, cy_l - rr, cx_l + rr, cy_l + rr], fill=col)
    atlas.overlay_hero_art(lc_im, met_val=0.0, rough_val=0.68, bump_strength=3.6, half='bot')

    uv_bamboo = atlas.set_slot(0, 'bark.bamboo.jade', tint=(0.88, 0.78, 0.46), contrast=1.22)
    uv_cord = atlas.set_slot(1, 'fibre.rope', tint=(0.78, 0.34, 0.24), contrast=1.20)

    # 0.38 m bronze mirror-rock scraper chisel (y = -0.11 .. +0.27) + slung woven circlelichen pouch!
    m = SculptMesh()
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.110, 0.015), (-0.055, 0.018, 1.0), (0.055, 0.017, 1.0), (0.095, 0.021),
    ], uv_bamboo, n_sides=14, cap0=True, flute_amp=0.05, flute_freq=8)
    add_torus_ring(m, [0.0, 0.092, 0.0], 0.021, 0.0035, 0.0045, PbrAtlas512.UV_HERO_TOP, axis='y', n_seg=16, n_sides=6)
    # Curved flared tin-bronze mirror-rock chisel spoon/blade (+0.092 .. +0.270, curving gently +Z)
    sp_c, ed_c, th_c = [], [], []
    for i in range(16):
        u = i / 15.0
        yv = 0.092 + 0.178 * u
        zc = 0.026 * (u ** 1.8)
        hw = 0.014 + 0.024 * (u ** 0.85)
        sp_c.append((zc - hw, yv))
        ed_c.append((zc + hw, yv))
        th_c.append(0.009 * (1.0 - 0.65 * u) + 0.0016)
    add_blade_loft(m, sp_c, ed_c, th_c, PbrAtlas512.UV_HERO_TOP, fuller=0.20, diamond_sharp=0.45)

    # Slung woven collector's pouch of concentric circlelichen hanging from pommel collar [-0.10, +0.045]!
    sweep_curve(m, [[0.0, -0.095, 0.0], [0.0, -0.115, 0.048]], 0.0045, 0.0045, uv_cord, n_sides=6)
    add_sphere(m, [0.0, -0.155, 0.056], [0.038, 0.046, 0.042], PbrAtlas512.UV_HERO_BOT, n_lat=9, n_lon=14)
    add_torus_ring(m, [0.0, -0.118, 0.054], 0.022, 0.0040, 0.0040, uv_cord, axis='y', n_seg=14, n_sides=6)

    entry = prop_entry(
        'cut_circle_lichen_scraper',
        'Cut Tin-Bronze Mirror-Rock Chisel & Circlelichen Harvester Pouch',
        'R', 'fist', 'geomancers', 'Geomancers', 'Dilihan & Cut Border Props',
    )
    return single_node_scene('cut_circle_lichen_scraper', m), atlas.encode_blobs(), entry


def build_30_cut_hyperbamboo_billhook():
    atlas = PbrAtlas512()
    # Top Hero: Dark Kolkrika shear-steel & cast-bronze socketed hyperbamboo culm cleaver!
    atlas.set_hero_base('armor.lamellar.iron', tint=(0.56, 0.60, 0.66), contrast=1.26, metallic=0.90,
                        rough_bias=-0.18, repeat_y=2.0, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # Bright ground +Z cutting bevel!
    d.rectangle([172, 0, 256, 256], fill=(216, 224, 236, 240))
    atlas.overlay_hero_art(im, met_val=0.95, rough_val=0.18, bump_strength=3.0, half='top')

    uv_bamboo = atlas.set_slot(0, 'bark.bamboo.jade', tint=(0.78, 0.68, 0.40), contrast=1.24)
    uv_bronze = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.20, 0.96, 0.48), metallic=0.92, rough_bias=-0.30)
    uv_leather = atlas.set_slot(2, 'leather.buckskin', tint=(0.48, 0.28, 0.16), contrast=1.20)

    # 0.72 m heavy hyperbamboo billhook cleaver (y = -0.14 .. +0.58; forward-hooked inner belly facing +Z per Runbook 4.4!)
    m = SculptMesh()
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.140, 0.024), (-0.115, 0.018), (0.000, 0.019, 1.0), (0.145, 0.018), (0.205, 0.023),
    ], uv_bamboo, n_sides=14, cap0=True, flute_amp=0.05, flute_freq=6)
    sweep_curve(m, [[0.0, -0.09, 0.0], [0.0, 0.09, 0.0]], 0.0205, 0.0190, uv_leather, n_sides=12)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [(0.145, 0.020), (0.215, 0.025)], uv_bronze, n_sides=14)

    # Heavy forward-hooked Kolkrika billhook blade (+0.20 .. +0.58, beak hooking forward to z = +0.135!)
    sp_b, ed_b, th_b = [], [], []
    for i in range(24):
        u = i / 23.0
        yv = 0.205 + 0.375 * (u if u < 0.85 else 0.85 + 0.15 * math.sin(0.5 * math.pi * (u - 0.85) / 0.15))
        z_sp = -0.022 + (0.058 * ((u - 0.65) / 0.35) ** 2 if u > 0.65 else 0.0)
        z_ed = 0.036 + 0.022 * u + (0.078 * ((u - 0.62) / 0.38) ** 1.8 if u > 0.62 else 0.0)
        if u > 0.92:
            yv -= 0.038 * ((u - 0.92) / 0.08)
        sp_b.append((z_sp, yv))
        ed_b.append((z_ed, yv))
        th_b.append(0.012 * (1.0 - 0.45 * u) + 0.002)
    add_blade_loft(m, sp_b, ed_b, th_b, PbrAtlas512.UV_HERO_TOP, fuller=0.18, diamond_sharp=0.05)

    entry = prop_entry(
        'cut_hyperbamboo_billhook',
        'The Cut Bronze-Socketed Kolkrika-Steel Hyperbamboo Billhook',
        'R', 'fist', 'rustic_clansmen', 'Free Clans & Ardent', 'Dilihan & Cut Border Props',
        kind='axe',
        blade=[0.20, 0.58],
        support=[0.0, -0.12, 0.0, 0.0, 0.14, 0.0],
    )
    return single_node_scene('cut_hyperbamboo_billhook', m), atlas.encode_blobs(), entry


def build_31_clan_turned_bronze_disc():
    atlas = PbrAtlas512()
    # Top Hero (Obverse): Official MC-06 Ardent Bronze-Gunners Free-Company Charter Disc (Nine-Clan runes & culverin)!
    atlas.set_hero_base('armor.lamellar.bronze', tint=(1.24, 1.00, 0.48), contrast=1.20, metallic=0.94,
                        rough_bias=-0.32, repeat_y=1.0, repeat_x=1.0, half='top')
    ob_im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    od = ImageDraw.Draw(ob_im)
    bz_hi = (252, 218, 112, 248)
    niello = (32, 24, 16, 235)
    od.ellipse([14, 14, 242, 242], outline=bz_hi, width=8)
    od.ellipse([34, 34, 222, 222], outline=niello, width=3)
    # Embossed MC-06 crossed bronze culverins & Nine-Clan star!
    od.line([(68, 178), (188, 78)], fill=bz_hi, width=12)
    od.line([(68, 78), (188, 178)], fill=bz_hi, width=12)
    draw_clan_runes_and_fir(od, 56, 192, 200, 224, col=bz_hi, niello=niello)
    atlas.overlay_hero_art(ob_im, met_val=0.94, rough_val=0.22, bump_strength=3.6, half='top')

    # Bottom Hero (Reverse — discTurned: true!): BF-04 Brokn-Cin Reiver Reverse w/ chisel-gouge & crimson red-chalk slash!
    atlas.set_hero_base('armor.lamellar.bronze', tint=(0.96, 0.78, 0.40), contrast=1.24, metallic=0.88,
                        rough_bias=-0.16, repeat_y=1.0, repeat_x=1.0, half='bot')
    rv_im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    rd = ImageDraw.Draw(rv_im)
    rd.ellipse([14, 14, 242, 242], outline=(198, 162, 74, 240), width=7)
    # Violent diagonal cold-chisel defacement & thick rough BF-04 crimson red-chalk slash!
    rd.line([(36, 216), (220, 40)], fill=(208, 32, 26, 248), width=28)
    rd.line([(44, 48), (212, 208)], fill=(38, 22, 18, 245), width=10)
    atlas.overlay_hero_art(rv_im, met_val=0.15, rough_val=0.78, bump_strength=4.0, half='bot')

    uv_bronze = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.22, 0.98, 0.48), metallic=0.94, rough_bias=-0.34)
    uv_leather = atlas.set_slot(1, 'leather.buckskin', tint=(0.48, 0.24, 0.14), contrast=1.20)

    # Ø 0.19 m reversible cast-bronze company medallion held by heavy leather/bronze suspension bail at [0,0,0] in LeftHand!
    m = SculptMesh()
    # Leather wrist/fist strap loop around [0, 0, 0] + bronze suspension shackle at z = +0.025
    add_torus_ring(m, [0.0, 0.0, -0.012], 0.032, 0.0085, 0.014, uv_leather, axis='y', n_seg=18, n_sides=8)
    add_torus_ring(m, [0.0, 0.0, 0.026], 0.018, 0.0045, 0.0045, uv_bronze, axis='x', n_seg=16, n_sides=6)
    # Heavy Ø 0.19 m (r = 0.095 m) cast bronze disc centered at [0, 0, +0.125]:
    # -X face = MC-06 Charter Obverse, +X face = BF-04 Red-Chalk Slashed Reiver Reverse!
    cz_d = 0.125
    add_polar_disc(m, [-0.008, 0.0, cz_d], 'x', 0.095, PbrAtlas512.UV_HERO_TOP, n_seg=32, n_rad=3, camber=0.004, flip_normal=True)
    add_polar_disc(m, [0.008, 0.0, cz_d], 'x', 0.095, PbrAtlas512.UV_HERO_BOT, n_seg=32, n_rad=3, camber=0.004, flip_normal=False)
    add_torus_ring(m, [0.0, 0.0, cz_d], 0.094, 0.0055, 0.0085, uv_bronze, axis='x', n_seg=32, n_sides=8)

    entry = prop_entry(
        'clan_turned_bronze_disc',
        'MC-06 / BF-04 Reversible Cast-Bronze Company & Turned-Disc Medallion',
        'L', 'wide', 'bandits', 'Outlaws & Bandits', 'Dilihan & Cut Border Props',
    )
    return single_node_scene('clan_turned_bronze_disc', m), atlas.encode_blobs(), entry


def build_32_msh_scyvoi_fire_lance_hook():
    atlas = PbrAtlas512()
    # Top Hero: Forged steppe-iron salamander goad-lance blade inlaid with brass Scyvoi tamga!
    atlas.set_hero_base('armor.lamellar.iron', tint=(0.62, 0.64, 0.70), contrast=1.24, metallic=0.90,
                        rough_bias=-0.20, repeat_y=2.0, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    bz = (238, 192, 78, 245)
    # Steppe Scyvoi forked tamga glyph
    d.line([(128, 56), (128, 204)], fill=bz, width=6)
    d.arc([88, 68, 168, 148], 0, 180, fill=bz, width=6)
    atlas.overlay_hero_art(im, met_val=0.92, rough_val=0.22, bump_strength=3.2, half='top')

    # Bottom Hero: Glowing crimson-orange Baer-San fire-fruit resin pods inside cresset cage!
    atlas.set_hero_base('paper.parchment', tint=(1.38, 0.44, 0.10), contrast=1.25,
                        rough_bias=-0.35, repeat_y=1.5, repeat_x=1.5, half='bot')
    ff = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    fd = ImageDraw.Draw(ff)
    for r_f, col in ((112, (196, 32, 12, 235)), (76, (252, 118, 20, 245)), (40, (255, 228, 92, 252))):
        fd.ellipse([128 - r_f, 128 - r_f, 128 + r_f, 128 + r_f], fill=col)
    atlas.overlay_hero_art(ff, met_val=0.0, rough_val=0.30, bump_strength=2.6, half='bot')

    emissive = np.zeros((512, 512, 3), dtype=np.float32)
    emissive[256:512, :256] = atlas.alb[256:512, :256] * np.array([1.28, 0.62, 0.16], dtype=np.float32)

    uv_bone = atlas.set_slot(0, 'plaster.ganch.carved', tint=(0.94, 0.88, 0.74), contrast=1.18, rough_bias=-0.12)
    uv_sinew = atlas.set_slot(1, 'leather.buckskin', tint=(0.56, 0.24, 0.16), contrast=1.22)
    uv_iron = atlas.set_slot(2, 'armor.uruk.slab_iron', tint=(0.48, 0.50, 0.56), metallic=0.88, rough_bias=-0.12)

    # 2.05 m Scyvoi bone-and-iron salamander-rider's goad-lance (y = -0.57 .. +1.48)
    m = SculptMesh()
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.54, 0.96, 22)], 0.0170, 0.0165, uv_bone, n_sides=12)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [(-0.57, 0.005), (-0.53, 0.020)], uv_iron, n_sides=12, cap0=True)
    for yb in (-0.32, -0.12, 0.14, 0.48, 0.78):
        sweep_curve(m, [[0.0, yb - 0.022, 0.0], [0.0, yb + 0.022, 0.0]], 0.0190, 0.0185, uv_sinew, n_sides=12)

    # Wrought-iron fire-fruit resin cresset cage (+0.95 .. +1.14) w/ glowing fire-fruit core!
    add_sphere(m, [0.0, 1.045, 0.0], [0.036, 0.052, 0.036], PbrAtlas512.UV_HERO_BOT, n_lat=8, n_lon=12)
    for k in range(6):
        a = 2.0 * math.pi * k / 6.0
        sx, sz = math.cos(a), math.sin(a)
        sweep_curve(m, [
            [0.020 * sx, 0.945, 0.020 * sz],
            [0.048 * sx, 1.045, 0.048 * sz],
            [0.022 * sx, 1.145, 0.022 * sz],
        ], 0.0042, 0.0042, uv_iron, n_sides=6)

    # Curved iron salamander-jaw goad hook on +Z (+1.12 .. +1.22) + leaf spearhead (+1.14 .. +1.48)!
    sweep_curve(m, [[0.0, 1.15, 0.015], [0.0, 1.18, 0.095], [0.0, 1.11, 0.132]],
                [0.015, 0.011, 0.003], [0.010, 0.008, 0.003], uv_iron, n_sides=8)
    ys_s = np.linspace(1.14, 1.48, 18)
    sp_s, ed_s, th_s = [], [], []
    for y in ys_s:
        u = (y - 1.14) / 0.34
        hw = max(0.0012, 0.032 * math.sin(math.pi * min(0.99, 0.12 + 0.88 * u)))
        sp_s.append((-hw, y))
        ed_s.append((+hw, y))
        th_s.append(0.013 * (1.0 - 0.70 * u) + 0.0016)
    add_blade_loft(m, sp_s, ed_s, th_s, PbrAtlas512.UV_HERO_TOP, fuller=0.18, diamond_sharp=0.48)

    entry = prop_entry(
        'msh_scyvoi_fire_lance_hook',
        'Scyvoi Bone-and-Iron Salamander-Rider Fire-Fruit Goad-Lance',
        'R', 'fist', 'voth_arcologies', 'Voth & Scyvoi Border', 'Dilihan & Cut Border Props',
        kind='spear',
        blade=[1.14, 1.48],
        support=[0.0, 0.26, 0.0, 0.0, 0.68, 0.0],
    )
    return single_node_scene('msh_scyvoi_fire_lance_hook', m), atlas.encode_blobs(emissive_arr=emissive), entry


def build_33_scyvoi_kumis_horn_flask():
    atlas = PbrAtlas512()
    # Top Hero: Stitched steppe horsehide & pale horn flask pyro-branded with Scyvoi tamga!
    atlas.set_hero_base('leather.buckskin', tint=(0.68, 0.38, 0.22), contrast=1.22,
                        rough_bias=-0.06, repeat_y=1.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    brand = (34, 16, 10, 235)
    bz = (238, 194, 84, 240)
    d.rectangle([0, 0, 256, 36], fill=bz)
    d.ellipse([68, 72, 188, 192], outline=brand, width=6)
    d.line([(128, 86), (128, 178)], fill=brand, width=7)
    d.arc([94, 92, 162, 152], 0, 180, fill=brand, width=7)
    atlas.overlay_hero_art(im, met_val=0.18, rough_val=0.45, bump_strength=3.4, half='top')

    # Bottom Hero: Frothy fermented ivory mare's-milk kumis meniscus!
    atlas.set_hero_base('paper.parchment', tint=(1.08, 1.05, 0.98), contrast=0.60,
                        rough_bias=-0.52, rough_scale=0.32, repeat_y=1.0, repeat_x=1.0, half='bot')
    km = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    kd = ImageDraw.Draw(km)
    rng = np.random.default_rng(133)
    kd.ellipse([10, 10, 246, 246], outline=(255, 252, 240, 245), width=16)
    for _ in range(30):
        bx, by = int(rng.integers(28, 228)), int(rng.integers(28, 228))
        kd.ellipse([bx - 5, by - 5, bx + 5, by + 5], outline=(228, 218, 196, 195), width=2)
    atlas.overlay_hero_art(km, met_val=0.02, rough_val=0.14, bump_strength=1.4, half='bot')

    uv_brass = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.22, 0.98, 0.48), metallic=0.93, rough_bias=-0.34)
    uv_horn = atlas.set_slot(1, 'plaster.ganch.carved', tint=(0.94, 0.88, 0.72), rough_bias=-0.22)
    uv_in = atlas.set_slot(2, 'wood.kundal.abysslac', tint=(0.36, 0.22, 0.16), rough_bias=-0.20)

    cx, cz = 0.036, 0.012
    m_v = SculptMesh()
    # Curved horn base tail sweeping rearward + upright stitched horsehide/brass flask throat!
    sweep_curve(m_v, [
        [cx, -0.045, cz], [cx, -0.088, cz - 0.028], [cx, -0.105, cz - 0.085], [cx, -0.082, cz - 0.125],
    ], [0.042, 0.028, 0.016, 0.006], [0.036, 0.024, 0.014, 0.006], uv_horn, n_sides=16)
    add_lathe(m_v, [cx, 0.0, cz], 'y', [
        (-0.055, 0.038), (-0.015, 0.056), (0.035, 0.052), (0.068, 0.034), (0.100, 0.036), (0.105, 0.038),
    ], PbrAtlas512.UV_HERO_TOP, n_sides=24, cap0=True)
    add_lathe(m_v, [cx, 0.0, cz], 'y', [
        (0.105, 0.0345), (0.068, 0.0310), (0.025, 0.0450), (-0.035, 0.0320),
    ], uv_in, n_sides=24, cap1=True, flip=True)
    add_torus_ring(m_v, [cx, 0.104, cz], 0.0365, 0.0020, 0.0025, uv_brass, axis='y', n_seg=24, n_sides=6)
    # Dangling brass stopper on chain at side
    sweep_curve(m_v, [[cx, 0.085, cz + 0.036], [cx, 0.048, cz + 0.062]], 0.0025, 0.0025, uv_brass, n_sides=6)
    add_lathe(m_v, [cx, 0.032, cz + 0.062], 'y', [(0.0, 0.012), (0.020, 0.016)], uv_brass, n_sides=12, cap0=True, cap1=True)

    children = build_sip_children(cx, cz, [
        ('Sip_0', 0.092, 0.0328, 0),
        ('Sip_1', 0.055, 0.0325, 1),
        ('Sip_2', 0.012, 0.0410, 2),
    ], PbrAtlas512.UV_HERO_BOT)

    scene = {'root_name': 'Vessel', 'root_mesh': m_v.finalize(), 'children': children}
    entry = prop_entry(
        'scyvoi_kumis_horn_flask',
        'Scyvoi Brass-Mounted Tamga-Branded Kumis Horn Flask',
        'R', 'wide', 'voth_arcologies', 'Voth & Scyvoi Border', 'Dilihan & Cut Border Props',
        upright=[0, 1, 0],
        point=[0.065, 0.106, -0.011],
        point_l=[0.065, -0.106, -0.035],
        edible={'kind': 'drink', 'mode': 'drink', 'stages': ['Sip_0', 'Sip_1', 'Sip_2']},
    )
    return scene, atlas.encode_blobs(), entry


# ==============================================================================
# GROUP D — The Catch, The Bowl, Twins & Stalker Range (23 Props, #34..#56)
# ==============================================================================
def build_34_car_two_horns_split_tally():
    atlas = PbrAtlas512()
    # Top Hero: Notched red-heart juniper Split-Tally contract stick w/ V-cut salt/debt notches & red wax seal!
    atlas.set_hero_base('wood.beam', tint=(0.96, 0.56, 0.34), contrast=1.22,
                        rough_bias=-0.08, repeat_y=2.0, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    notch = (42, 20, 10, 240)
    for yn in range(28, 228, 18):
        w_n = 210 if yn % 54 == 28 else 120
        d.rectangle([24, yn, 24 + w_n, yn + 7], fill=notch)
    # Red Brotherhood of the Two Horns wax seal!
    d.ellipse([92, 188, 164, 246], fill=(188, 30, 26, 248), outline=(244, 198, 86, 240), width=3)
    atlas.overlay_hero_art(im, met_val=0.0, rough_val=0.52, bump_strength=3.8, half='top')

    uv_horn = atlas.set_slot(0, 'wood.kundal.abysslac', tint=(0.42, 0.36, 0.30), contrast=1.24, rough_bias=-0.12)
    uv_cord = atlas.set_slot(1, 'fibre.rope', tint=(0.86, 0.32, 0.22), contrast=1.20)
    uv_brass = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.24, 1.00, 0.50), metallic=0.94, rough_bias=-0.34)

    # Rests on LeftHand open palm (+X up): 0.30 m master stock stick + curved ibex-horn pass whistle + Slot_Half_0 counterfoil!
    m = SculptMesh()
    # Master tally stock stick (z = -0.022 .. +0.002, y = -0.150 .. +0.150) with stepped foil rebate!
    add_oriented_box(m, [0.016, 0.0, -0.012], [0.022, 0.300, 0.026], PbrAtlas512.UV_HERO_TOP, subdiv=3)
    add_oriented_box(m, [0.011, -0.115, 0.014], [0.012, 0.070, 0.026], PbrAtlas512.UV_HERO_TOP, subdiv=2)
    # Curved annulated ibex-horn Two-Horns pass whistle tied on crimson cord at z = -0.048!
    wh_pts = [[0.018, -0.065, -0.042], [0.022, 0.005, -0.058], [0.018, 0.075, -0.044]]
    sweep_curve(m, wh_pts, [0.008, 0.015, 0.018], [0.008, 0.014, 0.016], uv_horn, n_sides=12, flute_amp=0.08, flute_freq=10)
    add_torus_ring(m, [0.018, 0.074, -0.044], 0.016, 0.0028, 0.0030, uv_brass, axis='y', n_seg=16, n_sides=6)
    sweep_curve(m, [[0.016, -0.095, -0.012], [0.018, -0.065, -0.042]], 0.0035, 0.0035, uv_cord, n_sides=6)

    # Child Slot_Half_0 -> tally_counterfoil (matching notched juniper counterfoil half-stick seated in rebate!)
    m_foil = SculptMesh()
    add_oriented_box(m_foil, [0.0, 0.0, 0.0], [0.020, 0.226, 0.024], PbrAtlas512.UV_HERO_TOP, subdiv=3)

    scene = {
        'root_name': 'SplitTally',
        'root_mesh': m.finalize(),
        'children': [{
            'name': 'Slot_Half_0',
            'mesh': m_foil.finalize(),
            'translation': [0.017, 0.036, 0.014],
            'extras': {'slot': 'half_0', 'prop_id': 'tally_counterfoil'},
            'children': [],
        }],
    }
    entry = prop_entry(
        'car_two_horns_split_tally',
        'Brotherhood of the Two Horns Notched Juniper Split-Tally & Ibex Whistle',
        'L', 'flat', 'catch_twins_caravaneers', 'Catch & Twins Caravaneers', 'Catch, Bowl & Stalker Frontier Props',
        upright=[1, 0, 0],
        slots={'Slot_Half_0': 'tally_counterfoil'},
    )
    return scene, atlas.encode_blobs(), entry


def build_35_car_lung_salt_chunk():
    atlas = PbrAtlas512()
    # Top Hero: Translucent icy milky-white & pale-cyan White Gills brucite Lag Solt ("lung-salt") crystal facets!
    atlas.set_hero_base('glass.moonglass.leaded', tint=(0.94, 1.04, 1.12), contrast=1.18, metallic=0.08,
                        rough_bias=-0.46, rough_scale=0.38, repeat_y=1.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    for k in range(14):
        x0 = k * 18
        d.line([(x0, 0), (min(255, x0 + 36), 256)], fill=(235, 250, 255, 195), width=3)
    d.polygon([(48, 80), (128, 22), (208, 92), (176, 214), (72, 204)], outline=(168, 226, 244, 220), width=4)
    atlas.overlay_hero_art(im, met_val=0.10, rough_val=0.14, bump_strength=3.4, half='top')

    # Bottom Hero: Oiled goatskin parchment base wrapper around heel of crystal!
    atlas.set_hero_base('leather.buckskin', tint=(0.82, 0.62, 0.42), contrast=1.18,
                        rough_bias=0.04, repeat_y=2.0, repeat_x=2.0, half='bot')

    # Faceted crystalline brucite hypoxia chunk in LeftHand (z = -0.055 .. +0.082, chewed across Bite_0..2!)
    z_min, z_max = -0.055, 0.082

    def eval_salt(u, s):
        y = u * 0.044 * (1.0 - 0.38 * (s ** 1.4)) * math.sqrt(max(0.0, 1.0 - 0.10 * u * u))
        z = z_min + s * (z_max - z_min)
        # Sharp hexagonal brucite crystal cleavage ridges!
        facet = 1.0 - 0.22 * abs(u) + 0.08 * math.cos(6.0 * u)
        taper = math.sin(math.pi * min(0.998, max(0.002, 0.06 + 0.90 * s))) ** 0.45
        edge = math.sqrt(max(0.0, 1.0 - (u ** 6)))
        half_th = 0.022 * facet * taper * edge
        x_mid = 0.032
        return (
            np.array([x_mid + half_th, y, z]),
            np.array([x_mid - 0.85 * half_th, y, z]),
            (0.5 + 0.48 * u, np.clip(s, 0.01, 0.99)),
        )

    s0 = lambda _u: 0.0
    sc2 = lambda u: 0.35 - 0.05 * (1.0 - u * u) + 0.022 * math.cos(4.0 * math.pi * u)
    sc1 = lambda u: 0.68 - 0.06 * (1.0 - u * u) + 0.022 * math.cos(4.0 * math.pi * u)
    s1 = lambda _u: 1.0

    m_b0, m_b1, m_b2 = SculptMesh(), SculptMesh(), SculptMesh()
    add_bite_stage_patch(m_b0, eval_salt, sc1, s1, PbrAtlas512.UV_HERO_TOP, PbrAtlas512.UV_HERO_TOP, PbrAtlas512.UV_HERO_TOP, True, False)
    add_bite_stage_patch(m_b1, eval_salt, sc2, sc1, PbrAtlas512.UV_HERO_TOP, PbrAtlas512.UV_HERO_TOP, PbrAtlas512.UV_HERO_TOP, True, True)
    # Heel Bite_2 wrapped in oiled goatskin parchment collar!
    add_bite_stage_patch(m_b2, eval_salt, s0, sc2, PbrAtlas512.UV_HERO_BOT, PbrAtlas512.UV_HERO_BOT, PbrAtlas512.UV_HERO_TOP, False, True)

    scene = {
        'root_name': 'FoodRoot',
        'root_mesh': None,
        'children': [
            {'name': 'Bite_0', 'mesh': m_b0.finalize(), 'translation': [0.0, 0.0, 0.0], 'extras': {'stage': 0, 'edible': 'food'}, 'children': []},
            {'name': 'Bite_1', 'mesh': m_b1.finalize(), 'translation': [0.0, 0.0, 0.0], 'extras': {'stage': 1, 'edible': 'food'}, 'children': []},
            {'name': 'Bite_2', 'mesh': m_b2.finalize(), 'translation': [0.0, 0.0, 0.0], 'extras': {'stage': 2, 'edible': 'food'}, 'children': []},
        ],
    }
    entry = prop_entry(
        'car_lung_salt_chunk',
        'White Gills Translucent Brucite Lag-Solt (Lung-Salt) Hypoxia Crystal',
        'L', 'wide', 'catch_twins_caravaneers', 'Catch & Twins Caravaneers', 'Catch, Bowl & Stalker Frontier Props',
        edible={'kind': 'food', 'mode': 'eat', 'stages': ['Bite_0', 'Bite_1', 'Bite_2']},
    )
    return scene, atlas.encode_blobs(), entry


def build_36_hist_gills_brucite_corer():
    atlas = PbrAtlas512()
    # Top Hero: Laminated pale-ivory White Gills brucite core sample bisected by the jet-black Cataclysm Thin-Yir band!
    atlas.set_hero_base('plaster.ganch.carved', tint=(1.04, 1.02, 0.96), contrast=1.10,
                        rough_bias=-0.16, repeat_y=2.0, repeat_x=1.0, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    for yl in range(12, 248, 12):
        d.line([(0, yl), (256, yl)], fill=(208, 198, 178, 185), width=2)
    # Iconic razor-sharp dark iridium-soot Cataclysm "Thin Yir" lamina right across the core!
    d.rectangle([0, 114, 256, 138], fill=(20, 22, 28, 252))
    d.line([(0, 113), (256, 113)], fill=(196, 142, 48, 235), width=3)
    atlas.overlay_hero_art(im, met_val=0.05, rough_val=0.34, bump_strength=3.6, half='top')

    uv_brass = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.24, 1.02, 0.52), metallic=0.94, rough_bias=-0.36)
    uv_walnut = atlas.set_slot(1, 'wood.kundal.abysslac', tint=(0.68, 0.42, 0.26), contrast=1.18, rough_bias=-0.14)
    uv_steel = atlas.set_slot(2, 'metal.steel.hammered', tint=(0.82, 0.85, 0.92), metallic=0.93, rough_bias=-0.28)

    # 0.64 m HM-02/05 Historians tubular brass brucite core-drill (y = -0.16 .. +0.48)
    m = SculptMesh()
    # Turned walnut brace pommel & fist grip (-0.16 .. +0.08) + bevel-gear hand crank on +Z!
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.160, 0.036), (-0.142, 0.038), (-0.125, 0.016), (-0.065, 0.018), (0.065, 0.018), (0.095, 0.028),
    ], uv_walnut, n_sides=18, cap0=True)
    add_torus_ring(m, [0.0, 0.115, 0.0], 0.030, 0.006, 0.006, uv_brass, axis='y', n_seg=22, tooth_amp=0.14, tooth_freq=14)
    sweep_curve(m, [[0.0, 0.115, 0.028], [0.0, 0.115, 0.095], [0.0, 0.055, 0.105]], 0.0085, 0.0085, uv_brass, n_sides=10)
    add_lathe(m, [0.0, 0.035, 0.105], 'y', [(-0.025, 0.013), (0.025, 0.013)], uv_walnut, n_sides=12, cap0=True, cap1=True)

    # Open-windowed brass coring barrel (+0.125 .. +0.445: 3 brass longitudinal ribs so inner core is 100% visible!)
    add_torus_ring(m, [0.0, 0.130, 0.0], 0.027, 0.004, 0.005, uv_brass, axis='y', n_seg=20, n_sides=6)
    add_torus_ring(m, [0.0, 0.435, 0.0], 0.027, 0.004, 0.005, uv_brass, axis='y', n_seg=20, n_sides=6)
    for k in range(3):
        a = 2.0 * math.pi * k / 3.0 + 0.5
        sweep_curve(m, [[0.026 * math.cos(a), 0.130, 0.026 * math.sin(a)],
                        [0.026 * math.cos(a), 0.438, 0.026 * math.sin(a)]], 0.0055, 0.0045, uv_brass, n_sides=6)
    # Serrated diamond-set steel coring crown bit at tip (+0.438 .. +0.480)
    add_torus_ring(m, [0.0, 0.468, 0.0], 0.026, 0.0045, 0.012, uv_steel, axis='y', n_seg=24, n_sides=6,
                   tooth_amp=0.14, tooth_freq=12)

    # Child Slot_Core_0 -> brucite_thin_year_core (laminated brucite cylinder w/ dark Thin-Yir Cataclysm band!)
    m_core = SculptMesh()
    add_lathe(m_core, [0.0, 0.0, 0.0], 'y', [(-0.135, 0.0215), (0.145, 0.0215)],
              PbrAtlas512.UV_HERO_TOP, n_sides=22, cap0=True, cap1=True)

    scene = {
        'root_name': 'BruciteCorer',
        'root_mesh': m.finalize(),
        'children': [{
            'name': 'Slot_Core_0',
            'mesh': m_core.finalize(),
            'translation': [0.0, 0.285, 0.0],
            'extras': {'slot': 'core_0', 'prop_id': 'brucite_thin_year_core'},
            'children': [],
        }],
    }
    entry = prop_entry(
        'hist_gills_brucite_corer',
        'Order of Historians Tubular Brass Brucite Corer & Thin-Yir Core',
        'R', 'fist', 'historians', 'Order of Historians', 'Catch, Bowl & Stalker Frontier Props',
        support=[0.0, 0.14, 0.0, 0.0, 0.34, 0.0],
        slots={'Slot_Core_0': 'brucite_thin_year_core'},
    )
    return scene, atlas.encode_blobs(), entry


def build_37_car_bore_diver_lamp_hook():
    atlas = PbrAtlas512()
    # Top Hero: Ribbed Ancient titanium-brass salvage housing!
    atlas.set_hero_base('metal.paktong.brushed', tint=(0.82, 0.88, 0.94), contrast=1.22, metallic=0.90,
                        rough_bias=-0.26, repeat_y=2.0, half='top')
    # Bottom Hero: Luminous cyan-teal Ancient cold-cell battery glow core!
    atlas.set_hero_base('glass.moonglass.leaded', tint=(0.18, 1.28, 1.35), contrast=1.20,
                        rough_bias=-0.55, repeat_y=1.0, repeat_x=1.5, half='bot')
    gl = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    gd = ImageDraw.Draw(gl)
    for yl in range(32, 224, 32):
        gd.rectangle([0, yl, 256, yl + 14], fill=(196, 255, 252, 245))
    atlas.overlay_hero_art(gl, met_val=0.10, rough_val=0.06, bump_strength=1.4, half='bot')

    emissive = np.zeros((512, 512, 3), dtype=np.float32)
    emissive[256:512, :256] = atlas.alb[256:512, :256] * np.array([0.22, 1.15, 1.25], dtype=np.float32)

    uv_elast = atlas.set_slot(0, 'cloth.cryo.elastomer', tint=(0.24, 0.24, 0.28), contrast=1.22, rough_bias=0.08)
    uv_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.22, 0.98, 0.48), metallic=0.92, rough_bias=-0.32)
    uv_cer = atlas.set_slot(2, 'ceramic.mask.porcelain', tint=(0.98, 0.98, 1.00), rough_bias=-0.34)

    # 0.66 m Stair Dead-Bore salvage pry-hook & Ancient cold-cell glow-cage (y = -0.16 .. +0.50)
    m = SculptMesh()
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.160, 0.024), (-0.135, 0.018), (0.095, 0.019, 1.0), (0.125, 0.028),
    ], uv_elast, n_sides=14, cap0=True, flute_amp=0.06, flute_freq=8)
    # Ceramic HV insulator sheds at +0.11 & +0.33 + glowing cyan Ancient battery cell (+0.13 .. +0.32) inside 4 brass cage bars!
    for yi in (0.115, 0.325):
        add_torus_ring(m, [0.0, yi, 0.0], 0.032, 0.006, 0.006, uv_cer, axis='y', n_seg=20, n_sides=6)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [(0.125, 0.024), (0.318, 0.024)], PbrAtlas512.UV_HERO_BOT, n_sides=18)
    for k in range(4):
        a = (k + 0.5) * math.pi / 2.0
        sweep_curve(m, [[0.034 * math.cos(a), 0.120, 0.034 * math.sin(a)],
                        [0.034 * math.cos(a), 0.322, 0.034 * math.sin(a)]], 0.0045, 0.0045, uv_brass, n_sides=6)

    # Forged titanium-steel vault-hatch pry-chisel & +Z salvage hook (+0.33 .. +0.50)!
    add_blade_loft(m, [(-0.016, 0.33), (-0.018, 0.46), (-0.014, 0.50)],
                   [(0.016, 0.33), (0.018, 0.46), (0.014, 0.50)],
                   [0.014, 0.009, 0.002], PbrAtlas512.UV_HERO_TOP, fuller=0.10, diamond_sharp=0.45)
    sweep_curve(m, [[0.0, 0.37, 0.012], [0.0, 0.41, 0.088], [0.0, 0.35, 0.112]],
                [0.014, 0.011, 0.004], [0.010, 0.008, 0.004], PbrAtlas512.UV_HERO_TOP, n_sides=8)

    entry = prop_entry(
        'car_bore_diver_lamp_hook',
        'Stair Bore-Diver Ancient Cold-Cell Glow-Cage & Insulated Pry-Hook',
        'R', 'fist', 'catch_twins_caravaneers', 'Catch & Twins Caravaneers', 'Catch, Bowl & Stalker Frontier Props',
    )
    return single_node_scene('car_bore_diver_lamp_hook', m), atlas.encode_blobs(emissive_arr=emissive), entry


def build_38_dasri_halite_adze():
    atlas = PbrAtlas512()
    # Top Hero: Bronze-and-steel Solta salt-pan adze blade frosted at bevel with white halite crust!
    atlas.set_hero_base('armor.lamellar.bronze', tint=(1.16, 0.90, 0.48), contrast=1.22, metallic=0.88,
                        rough_bias=-0.22, repeat_y=1.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rectangle([0, 188, 256, 256], fill=(242, 236, 232, 235))
    atlas.overlay_hero_art(im, met_val=0.10, rough_val=0.58, bump_strength=3.2, half='top')

    uv_wood = atlas.set_slot(0, 'wood.beam', tint=(0.68, 0.44, 0.26), contrast=1.20)
    uv_rawhide = atlas.set_slot(1, 'leather.buckskin', tint=(0.78, 0.56, 0.34), contrast=1.22)

    # 0.56 m Solta salt-crust cutting adze (y = -0.12 .. +0.44; transverse downward-angled adze blade on +Z!)
    m = SculptMesh()
    pts_h = [[0.0, y, 0.018 * ((y + 0.12) / 0.54) ** 2] for y in np.linspace(-0.12, 0.42, 17)]
    sweep_curve(m, pts_h, 0.0165, 0.0155, uv_wood, n_sides=12)
    sweep_curve(m, [[0.0, -0.075, 0.0], [0.0, 0.075, 0.002]], 0.0180, 0.0170, uv_rawhide, n_sides=12)
    # Cross-lashed camel rawhide socket knot at y = +0.385
    add_sphere(m, [0.0, 0.388, 0.016], [0.026, 0.032, 0.028], uv_rawhide, n_lat=8, n_lon=12)
    # Transverse flared salt-quarrying adze blade sweeping out & slightly down along +Z (+0.02 .. +0.165)!
    R_az = rot_x(24.0)
    add_oriented_box(m, [0.0, 0.375, 0.092], [0.076, 0.012, 0.145], PbrAtlas512.UV_HERO_TOP, R=R_az, subdiv=2)
    # Counter-poll spike on -Z
    add_lathe(m, [0.0, 0.392, 0.0], 'z', [(-0.056, 0.008), (-0.012, 0.018)], PbrAtlas512.UV_HERO_TOP, n_sides=10, cap0=True)

    entry = prop_entry(
        'dasri_halite_adze',
        'Solta & Jabal Rawhide-Lashed Salt-Crust Quarrying Adze',
        'R', 'fist', 'dasri', 'Dasri', 'Catch, Bowl & Stalker Frontier Props',
        blade=[0.32, 0.44],
    )
    return single_node_scene('dasri_halite_adze', m), atlas.encode_blobs(), entry


def build_39_dasri_halite_slab():
    atlas = PbrAtlas512()
    # Top Hero: Quarried crystalline pink-and-white Solta halite caravan block w/ red-ochre Jabal tally marks!
    atlas.set_hero_base('plaster.ganch.carved', tint=(1.06, 0.90, 0.88), contrast=1.18,
                        rough_bias=-0.26, rough_scale=0.55, repeat_y=2.0, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # Pink Himalayan/Solta evaporative mineral strata bands + red-ochre camel-train tally chevrons!
    for ys_b, col in ((42, (238, 178, 174, 170)), (118, (252, 244, 240, 185)), (184, (228, 152, 148, 180))):
        d.rectangle([0, ys_b, 256, ys_b + 36], fill=col)
    ochre = (178, 52, 28, 225)
    d.polygon([(88, 96), (128, 62), (168, 96), (128, 130)], outline=ochre, width=5)
    atlas.overlay_hero_art(im, met_val=0.04, rough_val=0.28, bump_strength=3.4, half='top')

    uv_bast = atlas.set_slot(0, 'fibre.rope', tint=(0.88, 0.70, 0.44), contrast=1.24)
    uv_red = atlas.set_slot(1, 'cloth.rug.wool', tint=(0.94, 0.28, 0.20), contrast=1.22)

    # 0.34 x 0.17 x 0.065 m corded pink-white Solta halite slab held by side bast cord-handle at [0,0,0] in LeftHand!
    m = SculptMesh()
    cz_s = 0.105
    add_oriented_box(m, [0.015, 0.0, cz_s], [0.064, 0.340, 0.168], PbrAtlas512.UV_HERO_TOP, subdiv=3)
    # Palm-bast edge protector bumpers & 3 cross-binding camel-train ropes + carrying handle loop at [0, 0, 0]!
    for yb in (-0.115, 0.0, 0.115):
        add_oriented_box(m, [0.015, yb, cz_s], [0.070, 0.016, 0.174], uv_bast if yb != 0.0 else uv_red)
    add_oriented_box(m, [0.015, 0.0, cz_s], [0.070, 0.346, 0.016], uv_bast)
    sweep_curve(m, [
        [0.015, -0.058, 0.022], [0.002, -0.036, -0.002], [0.000, 0.000, -0.004],
        [0.002,  0.036, -0.002], [0.015,  0.058, 0.022],
    ], 0.0095, 0.0095, uv_bast, n_sides=10)

    entry = prop_entry(
        'dasri_halite_slab',
        'Train of Jabal Corded Pink-White Crystalline Solta Halite Slab',
        'L', 'wide', 'dasri', 'Dasri', 'Catch, Bowl & Stalker Frontier Props',
    )
    return single_node_scene('dasri_halite_slab', m), atlas.encode_blobs(), entry


def build_40_dasri_mantis_resin_knife():
    atlas = PbrAtlas512()
    # Top Hero: Socotran/Mantis minqab bark-scraper blade stained at tip with crimson dragon's-blood resin!
    atlas.set_hero_base('metal.steel.hammered', tint=(0.82, 0.85, 0.90), contrast=1.22, metallic=0.90,
                        rough_bias=-0.24, repeat_y=2.0, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rectangle([0, 0, 256, 76], fill=(178, 18, 28, 235))
    atlas.overlay_hero_art(im, met_val=0.10, rough_val=0.18, bump_strength=2.8, half='top')

    uv_horn = atlas.set_slot(0, 'wood.kundal.abysslac', tint=(0.38, 0.28, 0.22), contrast=1.22)
    uv_silver = atlas.set_slot(1, 'metal.paktong.brushed', tint=(1.14, 1.16, 1.20), metallic=0.95, rough_bias=-0.36)

    # 0.34 m Socotran minqab incense bark-tapping scraper knife (y = -0.10 .. +0.24)
    m = SculptMesh()
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.100, 0.018), (-0.082, 0.014), (0.000, 0.016, 1.0), (0.056, 0.014), (0.068, 0.018),
    ], uv_horn, n_sides=14, cap0=True, flute_amp=0.05, flute_freq=8)
    for yr in (-0.088, 0.000, 0.062):
        add_torus_ring(m, [0.0, yr, 0.0], 0.017, 0.0022, 0.0028, uv_silver, axis='y', n_seg=16, n_sides=6)
    # Double-edged/chisel-tipped minqab resin-scraping blade (+0.068 .. +0.240, slight forward +Z bark-scoring hook!)
    sp_m, ed_m, th_m = [], [], []
    for i in range(16):
        u = i / 15.0
        yv = 0.068 + 0.172 * u
        z_sp = -0.014 + 0.010 * (u ** 2)
        z_ed = 0.018 + 0.018 * math.sin(0.85 * math.pi * u)
        sp_m.append((z_sp, yv))
        ed_m.append((z_ed, yv))
        th_m.append(0.0065 * (1.0 - 0.50 * u) + 0.0014)
    add_blade_loft(m, sp_m, ed_m, th_m, PbrAtlas512.UV_HERO_TOP, fuller=0.14, diamond_sharp=0.10)

    entry = prop_entry(
        'dasri_mantis_resin_knife',
        'Mantis Minqab Horn-Hilted Dragon-Blood & Frankincense Bark-Scraper',
        'R', 'fist', 'dasri', 'Dasri', 'Catch, Bowl & Stalker Frontier Props',
        blade=[0.07, 0.24],
    )
    return single_node_scene('dasri_mantis_resin_knife', m), atlas.encode_blobs(), entry


def build_41_dasri_resin_tear_basket():
    atlas = PbrAtlas512()
    # Top Hero: Spiral-coiled Socotran/Dasri date-palm & red-leather woven tear-basket!
    atlas.set_hero_base('fibre.wicker', tint=(0.98, 0.78, 0.48), contrast=1.22,
                        rough_bias=0.06, repeat_y=2.0, repeat_x=2.0, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    for rc in (116, 84, 52):
        d.ellipse([128 - rc, 128 - rc, 128 + rc, 128 + rc], outline=(176, 36, 30, 225), width=7)
    atlas.overlay_hero_art(im, met_val=0.0, rough_val=0.72, bump_strength=3.4, half='top')

    uv_crimson = atlas.set_slot(0, 'glass.moonglass.leaded', tint=(1.28, 0.14, 0.20), metallic=0.12, rough_bias=-0.48)
    uv_frank = atlas.set_slot(1, 'glass.moonglass.leaded', tint=(1.25, 0.96, 0.42), metallic=0.08, rough_bias=-0.42)
    uv_leather = atlas.set_slot(2, 'leather.buckskin', tint=(0.68, 0.22, 0.18), contrast=1.20)

    # Ø 0.28 m coiled winnowing basket held level in LeftHand (upright:[0,1,0]), cx = +0.135
    cx = 0.135
    m_bsk = SculptMesh()
    add_lathe(m_bsk, [cx, 0.0, 0.0], 'y', [
        (-0.048, 0.058), (-0.036, 0.098), (-0.008, 0.134), (0.018, 0.142), (0.022, 0.136),
    ], PbrAtlas512.UV_HERO_TOP, n_sides=28, cap0=True)
    add_lathe(m_bsk, [cx, 0.0, 0.0], 'y', [
        (0.020, 0.134), (-0.006, 0.122), (-0.032, 0.088), (-0.040, 0.048),
    ], PbrAtlas512.UV_HERO_TOP, n_sides=28, cap1=True, flip=True)
    add_torus_ring(m_bsk, [cx, 0.020, 0.0], 0.139, 0.0065, 0.0065, uv_leather, axis='y', n_seg=28, n_sides=8)

    # Child Slot_Resin_0 -> dragons_blood_tears (mound of ruby dragon's-blood & golden frankincense resin tears!)
    m_res = SculptMesh()
    add_polar_disc(m_res, [0.0, -0.018, 0.0], 'y', 0.096, uv_frank, n_seg=22, n_rad=3, camber=0.022)
    tears = [
        (-0.035, 0.004, -0.025, 0.022, uv_crimson),
        (0.028,  0.006, -0.032, 0.020, uv_frank),
        (0.004,  0.014,  0.008, 0.024, uv_crimson),
        (-0.028, 0.002,  0.038, 0.019, uv_frank),
        (0.038,  0.003,  0.030, 0.021, uv_crimson),
        (0.000,  0.005, -0.052, 0.018, uv_crimson),
        (-0.052, -0.002, 0.006, 0.018, uv_frank),
    ]
    for tx, ty, tz, tr, uvt in tears:
        add_sphere(m_res, [tx, ty, tz], [tr, tr * 0.85, tr * 1.1], uvt, n_lat=7, n_lon=10)

    scene = {
        'root_name': 'ResinTearBasket',
        'root_mesh': m_bsk.finalize(),
        'children': [{
            'name': 'Slot_Resin_0',
            'mesh': m_res.finalize(),
            'translation': [cx, 0.0, 0.0],
            'extras': {'slot': 'resin_0', 'prop_id': 'dragons_blood_tears'},
            'children': [],
        }],
    }
    entry = prop_entry(
        'dasri_resin_tear_basket',
        'Mantis Coiled Palm Basket of Crimson Dragon-Blood & Frankincense Tears',
        'L', 'wide', 'dasri', 'Dasri', 'Catch, Bowl & Stalker Frontier Props',
        upright=[0, 1, 0],
        slots={'Slot_Resin_0': 'dragons_blood_tears'},
    )
    return scene, atlas.encode_blobs(), entry


def build_42_dasri_qishr_jebena_pot():
    atlas = PbrAtlas512()
    # Top Hero: Hammered tinned-copper & brass Jabal qishr coffee ewer w/ Yemeni/Dasri chevron frieze!
    atlas.set_hero_base('dalab/cahokia-copper-repousse', tint=(1.18, 0.72, 0.46), contrast=1.20, metallic=0.92,
                        rough_bias=-0.28, repeat_y=1.5, repeat_x=2.0, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    im_m = Image.new('L', (256, 256), 235)
    d = ImageDraw.Draw(im)
    tin_s = (224, 228, 234, 240)
    brass = (248, 208, 92, 245)
    d.rectangle([0, 78, 256, 128], fill=tin_s)
    for xc in range(16, 256, 32):
        d.polygon([(xc, 82), (xc + 16, 124), (xc - 16, 124)], fill=brass)
    atlas.overlay_hero_art(im, bump_strength=3.0, met_pil=im_m, rough_val=0.22, half='top')

    uv_brass = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.26, 1.04, 0.52), metallic=0.95, rough_bias=-0.38)
    uv_soot = atlas.set_slot(1, 'armor.lamellar.iron', tint=(0.36, 0.30, 0.28), metallic=0.75, rough_bias=0.05)

    # 0.30 m Jabal copper qishr dallah/jebena ewer (upright:[0,1,0], gripped on rear handle at [0,0,0], body at z = +0.072!)
    pz = 0.072
    m = SculptMesh()
    add_lathe(m, [0.0, 0.0, pz], 'y', [
        (-0.130, 0.040), (-0.115, 0.044), (-0.075, 0.066, 1.0), (-0.025, 0.056, 1.0),
        (0.020, 0.028), (0.068, 0.038), (0.088, 0.036),
    ], PbrAtlas512.UV_HERO_TOP, n_sides=24, cap0=True, flute_amp=0.03, flute_freq=14)
    # Hinged tall brass crescent-spire lid (+0.088 .. +0.168)
    add_lathe(m, [0.0, 0.0, pz], 'y', [
        (0.088, 0.038), (0.112, 0.026), (0.138, 0.012), (0.155, 0.015), (0.170, 0.004),
    ], uv_brass, n_sides=18, cap1=True)
    # Sweeping curved beak spout projecting along +Z (z = pz + 0.032 .. pz + 0.125)
    sweep_curve(m, [
        [0.0, -0.015, pz + 0.042], [0.0, 0.028, pz + 0.098], [0.0, 0.095, pz + 0.122], [0.0, 0.112, pz + 0.135],
    ], [0.018, 0.012, 0.008, 0.005], [0.014, 0.010, 0.007, 0.004], uv_brass, n_sides=10)
    # Rear S-scroll brass handle passing cleanly through [0, -0.045..+0.045, 0] for RightHand fist!
    sweep_curve(m, [
        [0.0, 0.072, pz - 0.034], [0.0, 0.058, 0.002], [0.0, 0.000, -0.002],
        [0.0, -0.055, 0.004], [0.0, -0.078, pz - 0.056],
    ], 0.0095, 0.0075, uv_brass, n_sides=10)

    entry = prop_entry(
        'dasri_qishr_jebena_pot',
        'Jabal Hammered Tinned-Copper & Brass Spiced Qishr Coffee Ewer',
        'R', 'fist', 'dasri', 'Dasri', 'Catch, Bowl & Stalker Frontier Props',
        upright=[0, 1, 0],
    )
    return single_node_scene('dasri_qishr_jebena_pot', m), atlas.encode_blobs(), entry


def build_43_dasri_qishr_cup():
    atlas = PbrAtlas512()
    # Top Hero: Carved white Jabal qamariya gypsum-alabaster finjan cup w/ red-ochre chevron band!
    atlas.set_hero_base('plaster.ganch.carved', tint=(1.06, 1.03, 0.96), contrast=0.88,
                        rough_bias=-0.30, rough_scale=0.55, repeat_y=1.5, repeat_x=2.0, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    ochre = (188, 56, 30, 235)
    gold = (238, 186, 68, 240)
    d.rectangle([0, 32, 256, 82], fill=gold)
    for xc in range(16, 256, 32):
        d.polygon([(xc, 36), (xc + 14, 78), (xc - 14, 78)], fill=ochre)
    atlas.overlay_hero_art(im, met_val=0.12, rough_val=0.26, bump_strength=2.8, half='top')

    # Bottom Hero: Golden-amber ginger, cardamom & coffee-husk qishr liquor!
    atlas.set_hero_base('paper.parchment', tint=(1.12, 0.68, 0.22), contrast=0.75,
                        rough_bias=-0.56, rough_scale=0.28, repeat_y=1.0, repeat_x=1.0, half='bot')
    qs = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    qd = ImageDraw.Draw(qs)
    qd.ellipse([10, 10, 246, 246], outline=(248, 218, 152, 230), width=14)
    qd.ellipse([78, 66, 138, 108], fill=(255, 244, 210, 175))
    atlas.overlay_hero_art(qs, met_val=0.04, rough_val=0.08, bump_strength=1.0, half='bot')

    uv_in = atlas.set_slot(0, 'plaster.ganch.carved', tint=(0.94, 0.90, 0.82), rough_bias=-0.28)

    cx, cz = 0.036, 0.0
    m_v = SculptMesh()
    add_lathe(m_v, [cx, 0.0, cz], 'y', [
        (-0.036, 0.024), (-0.028, 0.026), (-0.014, 0.036), (0.024, 0.043), (0.050, 0.045),
    ], PbrAtlas512.UV_HERO_TOP, n_sides=24, cap0=True)
    add_lathe(m_v, [cx, 0.0, cz], 'y', [
        (0.050, 0.0415), (0.022, 0.0385), (-0.012, 0.0305), (-0.024, 0.0180),
    ], uv_in, n_sides=24, cap1=True, flip=True)

    children = build_sip_children(cx, cz, [
        ('Sip_0', 0.041, 0.0398, 0),
        ('Sip_1', 0.015, 0.0365, 1),
        ('Sip_2', -0.012, 0.0295, 2),
    ], PbrAtlas512.UV_HERO_BOT)

    scene = {'root_name': 'Vessel', 'root_mesh': m_v.finalize(), 'children': children}
    entry = prop_entry(
        'dasri_qishr_cup',
        'Jabal Carved Gypsum-Alabaster Cup of Spiced Ginger Qishr',
        'L', 'flat', 'dasri', 'Dasri', 'Catch, Bowl & Stalker Frontier Props',
        upright=[0, 1, 0],
        point=[0.071, 0.050, -0.028],
        edible={'kind': 'drink', 'mode': 'drink', 'stages': ['Sip_0', 'Sip_1', 'Sip_2']},
    )
    return scene, atlas.encode_blobs(), entry


def build_44_dasri_agave_mezcal_flask():
    atlas = PbrAtlas512()
    # Top Hero: Burnished red-clay & hammered-copper mezcal flask cross-laced in Desert buckskin!
    atlas.set_hero_base('dalab/cahokia-copper-repousse', tint=(1.12, 0.56, 0.36), contrast=1.22, metallic=0.45,
                        rough_bias=-0.18, repeat_y=1.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    lace = (86, 46, 22, 240)
    for k in range(-256, 256, 48):
        d.line([(k, 0), (k + 256, 256)], fill=lace, width=7)
        d.line([(k + 256, 0), (k, 256)], fill=lace, width=7)
    # Embossed green/gold roasted agave pina emblem at center!
    for a_sp in (-40, -20, 0, 20, 40):
        ar = math.radians(a_sp - 90)
        d.line([(128, 152), (128 + int(48 * math.cos(ar)), 152 + int(48 * math.sin(ar)))],
               fill=(242, 198, 86, 245), width=6)
    atlas.overlay_hero_art(im, met_val=0.35, rough_val=0.38, bump_strength=3.6, half='top')

    # Bottom Hero: Smoky pale-gold roasted-agave mezcal meniscus w/ tiny perlas bubbles!
    atlas.set_hero_base('paper.parchment', tint=(1.12, 0.98, 0.58), contrast=0.70,
                        rough_bias=-0.58, rough_scale=0.25, repeat_y=1.0, repeat_x=1.0, half='bot')
    mz = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    md = ImageDraw.Draw(mz)
    for ang in range(0, 360, 30):
        ar = math.radians(ang)
        px, py = int(128 + 96 * math.cos(ar)), int(128 + 96 * math.sin(ar))
        md.ellipse([px - 6, py - 6, px + 6, py + 6], outline=(255, 252, 228, 225), width=2)
    atlas.overlay_hero_art(mz, met_val=0.06, rough_val=0.05, bump_strength=0.9, half='bot')

    uv_copper = atlas.set_slot(0, 'dalab/cahokia-copper-repousse', tint=(1.22, 0.72, 0.46), metallic=0.94, rough_bias=-0.34)
    uv_in = atlas.set_slot(1, 'wood.kundal.abysslac', tint=(0.42, 0.22, 0.14), rough_bias=-0.25)

    cx, cz = 0.038, 0.0
    m_v = SculptMesh()
    # Pilgrim-flask flattened lenticular clay/copper body + wide hammered-copper neck so Sip_0..2 show clearly!
    st = [
        (-0.094, 0.028, 0.024), (-0.072, 0.062, 0.042), (-0.018, 0.078, 0.048),
        (0.032,  0.062, 0.040), (0.056,  0.034, 0.034), (0.090,  0.036, 0.036), (0.095, 0.038, 0.038),
    ]
    rings = np.zeros((len(st), 24, 3), dtype=float)
    for i, (yv, rz, rx) in enumerate(st):
        for k, a in enumerate(np.linspace(0.0, 2.0 * math.pi, 24, endpoint=False)):
            rings[i, k] = [cx + rx * math.sin(a), yv, cz + rz * math.cos(a)]
    add_loft(m_v, rings, PbrAtlas512.UV_HERO_TOP, cap0=True, cap1=False)
    add_lathe(m_v, [cx, 0.0, cz], 'y', [
        (0.095, 0.0345), (0.056, 0.0310), (0.015, 0.0380), (-0.045, 0.0280),
    ], uv_in, n_sides=24, cap1=True, flip=True)
    add_torus_ring(m_v, [cx, 0.094, cz], 0.0365, 0.0022, 0.0026, uv_copper, axis='y', n_seg=24, n_sides=6)

    children = build_sip_children(cx, cz, [
        ('Sip_0', 0.082, 0.0330, 0),
        ('Sip_1', 0.048, 0.0315, 1),
        ('Sip_2', 0.005, 0.0355, 2),
    ], PbrAtlas512.UV_HERO_BOT)

    scene = {'root_name': 'Vessel', 'root_mesh': m_v.finalize(), 'children': children}
    entry = prop_entry(
        'dasri_agave_mezcal_flask',
        'Jabal & Arfwai Rawhide-Laced Copper & Clay Agave Mezcal Flask',
        'R', 'wide', 'dasri', 'Dasri', 'Catch, Bowl & Stalker Frontier Props',
        upright=[0, 1, 0],
        point=[0.067, 0.096, -0.023],
        edible={'kind': 'drink', 'mode': 'drink', 'stages': ['Sip_0', 'Sip_1', 'Sip_2']},
    )
    return scene, atlas.encode_blobs(), entry


def build_45_bowl_brinelamp_gourd():
    atlas = PbrAtlas512()
    # Top Hero: Double-bulbous Bowl calabash gourd encrusted around lower half in white evaporative salt-pan crystals!
    atlas.set_hero_base('wood.beam', tint=(0.94, 0.64, 0.28), contrast=1.20,
                        rough_bias=-0.12, repeat_y=1.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    rng = np.random.default_rng(145)
    # White salt-crystal crust around lower belly + braided green brinelamp leaf waist band!
    d.rectangle([0, 152, 256, 256], fill=(240, 244, 246, 225))
    d.rectangle([0, 88, 256, 114], fill=(82, 156, 58, 235))
    for _ in range(48):
        sx, sy = int(rng.integers(4, 252)), int(rng.integers(138, 252))
        d.rectangle([sx - 4, sy - 4, sx + 4, sy + 4], fill=(255, 255, 255, 240))
    atlas.overlay_hero_art(im, met_val=0.04, rough_val=0.62, bump_strength=3.6, half='top')

    # Bottom Hero: Luminous chartreuse-emerald Bowl brinelamp leaf electrolyte bitters!
    atlas.set_hero_base('roof.tile.zsolnay.teal', tint=(0.76, 1.32, 0.34), contrast=0.82,
                        rough_bias=-0.56, rough_scale=0.26, repeat_y=1.0, repeat_x=1.0, half='bot')

    uv_brass = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.22, 0.98, 0.48), metallic=0.92, rough_bias=-0.32)
    uv_in = atlas.set_slot(1, 'wood.kundal.abysslac', tint=(0.38, 0.24, 0.14), rough_bias=-0.20)

    cx, cz = 0.040, 0.0
    m_v = SculptMesh()
    add_lathe(m_v, [cx, 0.0, cz], 'y', [
        (-0.105, 0.032), (-0.082, 0.068), (-0.036, 0.072), (0.004, 0.038),
        (0.046,  0.056), (0.082, 0.038), (0.098, 0.040),
    ], PbrAtlas512.UV_HERO_TOP, n_sides=24, cap0=True)
    add_lathe(m_v, [cx, 0.0, cz], 'y', [
        (0.098, 0.0365), (0.075, 0.0345), (0.042, 0.0480), (0.004, 0.0335), (-0.052, 0.0520),
    ], uv_in, n_sides=24, cap1=True, flip=True)
    add_torus_ring(m_v, [cx, 0.097, cz], 0.0385, 0.0020, 0.0024, uv_brass, axis='y', n_seg=24, n_sides=6)

    children = build_sip_children(cx, cz, [
        ('Sip_0', 0.086, 0.0350, 0),
        ('Sip_1', 0.044, 0.0465, 1),
        ('Sip_2', 0.004, 0.0328, 2),
    ], PbrAtlas512.UV_HERO_BOT)

    scene = {'root_name': 'Vessel', 'root_mesh': m_v.finalize(), 'children': children}
    entry = prop_entry(
        'bowl_brinelamp_gourd',
        'Bowl Salt-Crusted Calabash Canteen of Brinelamp Leaf Bitters',
        'R', 'wide', 'izani', 'Iziz & Regional Marches', 'Catch, Bowl & Stalker Frontier Props',
        upright=[0, 1, 0],
        point=[0.071, 0.099, -0.024],
        edible={'kind': 'drink', 'mode': 'drink', 'stages': ['Sip_0', 'Sip_1', 'Sip_2']},
    )
    return scene, atlas.encode_blobs(), entry


def build_46_geo_seismic_blasting_charge():
    atlas = PbrAtlas512()
    # Top Hero: Vitrified ochre-red Geomancer fireclay & bright-yellow sulfur anti-Stalker petard cylinders w/ hazard chevrons!
    atlas.set_hero_base('plaster.ganch.carved', tint=(0.94, 0.42, 0.24), contrast=1.22,
                        rough_bias=0.06, repeat_y=2.0, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    sulf = (248, 214, 38, 248)
    blk = (26, 24, 28, 245)
    d.rectangle([0, 72, 256, 178], fill=sulf)
    for xk in range(-128, 256, 44):
        d.polygon([(xk, 76), (xk + 22, 76), (xk + 76, 174), (xk + 54, 174)], fill=blk)
    atlas.overlay_hero_art(im, met_val=0.05, rough_val=0.48, bump_strength=3.2, half='top')

    uv_brass = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.26, 1.04, 0.52), metallic=0.95, rough_bias=-0.36)
    uv_copper = atlas.set_slot(1, 'dalab/cahokia-copper-repousse', tint=(1.24, 0.68, 0.40), metallic=0.94, rough_bias=-0.32)
    uv_strap = atlas.set_slot(2, 'leather.buckskin', tint=(0.36, 0.24, 0.16), contrast=1.20)
    uv_sulfur = atlas.set_slot(3, 'paper.parchment', tint=(1.32, 1.18, 0.22), contrast=1.20, rough_bias=0.10)

    # 3 bundled octagonal fireclay/sulfur charges along Y (-0.14 .. +0.16) + brass T-handle blasting plunger & coiled copper firing wire!
    m = SculptMesh()
    for ox, oz in ((0.036, -0.026), (0.036, 0.026), (0.078, 0.0)):
        add_lathe(m, [ox, 0.0, oz], 'y', [(-0.140, 0.026), (0.145, 0.026)],
                  PbrAtlas512.UV_HERO_TOP, n_sides=8, cap0=True, cap1=False, phase=math.pi / 8.0)
        add_polar_disc(m, [ox, 0.145, oz], 'y', 0.026, uv_sulfur, n_seg=8, n_rad=2, camber=0.004)
        add_lathe(m, [ox, 0.145, oz], 'y', [(0.0, 0.006), (0.028, 0.005)], uv_brass, n_sides=10, cap1=True)
    # Leather/brass binding straps & side grip handle at [0, 0, 0]
    for yb in (-0.085, 0.085):
        add_torus_ring(m, [0.050, yb, 0.0], 0.056, 0.006, 0.012, uv_strap, axis='y', n_seg=22, n_sides=6)
    sweep_curve(m, [[0.032, -0.075, 0.0], [0.000, -0.045, 0.0], [0.000, 0.045, 0.0], [0.032, 0.075, 0.0]],
                0.0095, 0.0085, uv_brass, n_sides=10)
    # Brass dynamo T-plunger & coiled copper detonator lead!
    add_lathe(m, [0.056, 0.0, 0.0], 'y', [(0.155, 0.012), (0.215, 0.006)], uv_brass, n_sides=12)
    add_lathe(m, [0.056, 0.218, 0.0], 'z', [(-0.042, 0.008), (0.042, 0.008)], uv_brass, n_sides=10, cap0=True, cap1=True)
    for yc_w in (0.162, 0.172, 0.182):
        add_torus_ring(m, [0.056, yc_w, 0.0], 0.024, 0.0028, 0.0028, uv_copper, axis='y', n_seg=18, n_sides=6)

    entry = prop_entry(
        'geo_seismic_blasting_charge',
        'Geomancer Bundled Fireclay-Sulfur Anti-Stalker Petard & Brass Plunger',
        'R', 'wide', 'catch_twins_caravaneers', 'Catch & Twins Caravaneers', 'Catch, Bowl & Stalker Frontier Props',
    )
    return single_node_scene('geo_seismic_blasting_charge', m), atlas.encode_blobs(), entry


def build_47_bdt_tin_skull_wax_pot():
    atlas = PbrAtlas512()
    # Top Hero: Sand-scoured white-enamel Stalker face-plate trophy w/ crimson BF-07 war-stripe & red optical lens!
    atlas.set_hero_base('ceramic.mask.porcelain', tint=(0.94, 0.92, 0.88), contrast=1.18,
                        rough_bias=-0.16, repeat_y=1.0, repeat_x=1.0, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # Red Stalker unit chevron stripe + dead dark-crimson cyclops optical sensor + battle scuffs!
    d.polygon([(24, 62), (128, 108), (232, 62), (232, 86), (128, 132), (24, 86)], fill=(198, 32, 28, 240))
    d.ellipse([88, 114, 168, 194], fill=(28, 24, 30, 252), outline=(140, 146, 156, 245), width=6)
    d.ellipse([108, 134, 148, 174], fill=(224, 28, 36, 248))
    for rx, ry in ((36, 36), (220, 36), (36, 220), (220, 220)):
        d.ellipse([rx - 7, ry - 7, rx + 7, ry + 7], fill=(96, 102, 112, 245))
    atlas.overlay_hero_art(im, met_val=0.35, rough_val=0.28, bump_strength=3.6, half='top')

    uv_tin = atlas.set_slot(0, 'armor.salvage.tread_plate', tint=(0.68, 0.70, 0.74), metallic=0.88, rough_bias=-0.12)
    uv_wax = atlas.set_slot(1, 'glass.moonglass.leaded', tint=(1.32, 0.84, 0.16), metallic=0.06, rough_bias=-0.38)
    uv_copper = atlas.set_slot(2, 'dalab/cahokia-copper-repousse', tint=(1.15, 0.65, 0.40), metallic=0.90, rough_bias=-0.24)

    # Riveted tin bucket (upright:[0,1,0], cx = +0.062, y = -0.105 .. +0.105) brimming w/ amber Siphon machine-wax + Stalker face-plate trophy!
    cx = 0.062
    m = SculptMesh()
    add_lathe(m, [cx, 0.0, 0.0], 'y', [
        (-0.105, 0.068), (-0.045, 0.074), (0.055, 0.082), (0.102, 0.086),
    ], uv_tin, n_sides=22, cap0=True)
    for yr, rr in ((-0.088, 0.070), (0.005, 0.078), (0.098, 0.086)):
        add_torus_ring(m, [cx, yr, 0.0], rr, 0.0035, 0.0045, uv_copper, axis='y', n_seg=22, n_sides=6)
    # Brimming glossy translucent amber Siphon machine-wax dome & side wax drips!
    add_polar_disc(m, [cx, 0.096, 0.0], 'y', 0.082, uv_wax, n_seg=22, n_rad=3, camber=0.016)
    # Side grip handle at [0, 0, 0] + riveted Stalker white-enamel face-plate trophy on +Z/+X front!
    sweep_curve(m, [[cx - 0.074, -0.055, 0.0], [0.0, -0.036, 0.0], [0.0, 0.036, 0.0], [cx - 0.080, 0.055, 0.0]],
                0.009, 0.008, uv_copper, n_sides=8)
    # Curved hexagonal salvaged Stalker ocular face-plate riveted across +Z face of tin!
    fp_st = [(-0.072, 0.048), (-0.025, 0.068), (0.035, 0.066), (0.076, 0.042)]
    fp_rings = np.zeros((4, 12, 3), dtype=float)
    for i, (yv, hw) in enumerate(fp_st):
        for k, a in enumerate(np.linspace(0.0, 2.0 * math.pi, 12, endpoint=False)):
            ca, sa = math.cos(a), math.sin(a)
            fp_rings[i, k] = [cx + hw * ca, yv, 0.083 + 0.014 * max(-0.2, sa) + 0.008 * (1.0 - ca * ca)]
    add_loft(m, fp_rings, PbrAtlas512.UV_HERO_TOP, cap0=True, cap1=True)

    entry = prop_entry(
        'bdt_tin_skull_wax_pot',
        'BF-07 Tin-Skulls Machine-Wax Tin & Riveted Stalker Faceplate Trophy',
        'L', 'wide', 'bandits', 'Outlaws & Bandits', 'Catch, Bowl & Stalker Frontier Props',
        upright=[0, 1, 0],
    )
    return single_node_scene('bdt_tin_skull_wax_pot', m), atlas.encode_blobs(), entry


def build_48_msh_stalker_salvaged_hook_blade():
    atlas = PbrAtlas512()
    # Top Hero: Sand-scoured matte white Stalker ceramic-enamel blade w/ red unit stripe & glowing cyan conduit!
    atlas.set_hero_base('ceramic.mask.porcelain', tint=(0.95, 0.94, 0.90), contrast=1.18,
                        rough_bias=-0.14, repeat_y=2.2, repeat_x=1.0, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    im_m = Image.new('L', (256, 256), 35)
    im_r = Image.new('L', (256, 256), 88)
    d = ImageDraw.Draw(im)
    dm = ImageDraw.Draw(im_m)
    dr_i = ImageDraw.Draw(im_r)
    # Bare tungsten-carbide razor +Z edge (x = 188..255), glowing cyan running-light fuller (x = 84..108), & red unit stripe!
    d.rectangle([188, 0, 256, 256], fill=(168, 178, 192, 248))
    dm.rectangle([188, 0, 256, 256], fill=242)
    dr_i.rectangle([188, 0, 256, 256], fill=34)
    d.rectangle([0, 196, 188, 224], fill=(208, 34, 30, 245))
    d.rectangle([82, 16, 108, 248], fill=(38, 238, 255, 252))
    dr_i.rectangle([82, 16, 108, 248], fill=18)
    atlas.overlay_hero_art(im, bump_strength=3.2, met_pil=im_m, rough_pil=im_r, half='top')

    emissive = np.zeros((512, 512, 3), dtype=np.float32)
    cyan_mask = (atlas.alb[:256, :256, 2] > 0.88) & (atlas.alb[:256, :256, 1] > 0.80) & (atlas.alb[:256, :256, 0] < 0.45)
    emissive[:256, :256][cyan_mask] = np.array([0.12, 0.95, 1.15], dtype=np.float32)

    uv_brass = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.22, 0.98, 0.48), metallic=0.93, rough_bias=-0.32)
    uv_leather = atlas.set_slot(1, 'leather.buckskin', tint=(0.54, 0.28, 0.16), contrast=1.22)
    uv_servo = atlas.set_slot(2, 'metal.paktong.brushed', tint=(0.58, 0.62, 0.68), metallic=0.92, rough_bias=-0.24)
    uv_cyan = atlas.set_slot(3, 'glass.moonglass.leaded', tint=(0.15, 1.25, 1.38), rough_bias=-0.52)

    # 0.92 m White-Blade Watch severed st_blade Stalker forearm scythe-blade (y = -0.14 .. +0.78)
    # CRITICAL RUNBOOK 4.4: Forward-hooked blade edge MUST face +Z!
    m = SculptMesh()
    # Field-hafted Yuni kangaroo-leather grip & knurled brass adapter collars (-0.14 .. +0.08) + severed Stalker wrist servo drum!
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.140, 0.018), (-0.120, 0.024), (-0.105, 0.016), (0.060, 0.017, 1.0), (0.082, 0.026),
    ], uv_leather, n_sides=14, cap0=True, flute_amp=0.06, flute_freq=8)
    for yr in (-0.118, 0.068):
        add_torus_ring(m, [0.0, yr, 0.0], 0.023, 0.004, 0.006, uv_brass, axis='y', n_seg=18, n_sides=6)
    # Severed mechanical Stalker forearm actuator knuckle at y = +0.095 (+Z finger-guard strut)
    add_lathe(m, [0.0, 0.095, -0.008], 'x', [(-0.024, 0.028), (0.024, 0.028)], uv_servo, n_sides=16, cap0=True, cap1=True)
    sweep_curve(m, [[0.0, 0.080, 0.022], [0.0, 0.010, 0.048], [0.0, -0.108, 0.022]], 0.0055, 0.0045, uv_brass, n_sides=8)

    # Scoured white-enamel & cyan-conduit Stalker forearm hook-blade (+0.095 .. +0.780):
    # Sweeps forward at tip so the sharpened inner/hook belly faces +Z!
    sp_s, ed_s, th_s = [], [], []
    for i in range(30):
        u = i / 29.0
        yv = 0.095 + 0.685 * (u if u < 0.88 else 0.88 + 0.12 * math.sin(0.5 * math.pi * (u - 0.88) / 0.12))
        hook = ((u - 0.58) / 0.42) ** 2.1 if u > 0.58 else 0.0
        z_sp = -0.026 + 0.092 * hook
        w = 0.052 * (1.0 - 0.35 * u) if u < 0.82 else 0.034 * max(0.06, 1.0 - (u - 0.82) / 0.18)
        z_ed = z_sp + w + 0.042 * hook
        if u > 0.93:
            yv -= 0.028 * ((u - 0.93) / 0.07)
        sp_s.append((z_sp, yv))
        ed_s.append((z_ed, yv))
        th_s.append(0.0125 * (1.0 - 0.48 * u) + 0.0016)
    add_blade_loft(m, sp_s, ed_s, th_s, PbrAtlas512.UV_HERO_TOP, fuller=0.28, diamond_sharp=0.04)
    # Recessed glowing cyan plasma conduit rib along spine
    pts_c = [[0.0, 0.12 + 0.52 * f, -0.012 + (0.032 * ((f - 0.68) / 0.32) ** 2 if f > 0.68 else 0.0)]
             for f in np.linspace(0.0, 1.0, 14)]
    sweep_curve(m, pts_c, 0.0038, 0.0072, uv_cyan, n_sides=8)

    entry = prop_entry(
        'msh_stalker_salvaged_hook_blade',
        'White-Blade Watch Hafted Stalker White-Enamel & Cyan Hook-Blade',
        'R', 'fist', 'yuni', 'Yuni & Relics', 'Catch, Bowl & Stalker Frontier Props',
        kind='scimitar',
        blade=[0.09, 0.78],
    )
    return single_node_scene('msh_stalker_salvaged_hook_blade', m), atlas.encode_blobs(emissive_arr=emissive), entry


def build_49_yuni_ranger_stencil_tally():
    atlas = PbrAtlas512()
    # Top Hero: Pierced zinc Kept-Wayhouse stencil plate smudged at cutouts with red-ochre Ranger pigment!
    atlas.set_hero_base('metal.paktong.brushed', tint=(0.86, 0.90, 0.94), contrast=1.18, metallic=0.88,
                        rough_bias=-0.16, repeat_y=1.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    ochre = (196, 62, 28, 225)
    cut = (42, 26, 18, 248)
    d.rectangle([28, 24, 228, 232], outline=ochre, width=10)
    # Pierced Yuni Tiebele/Ranger water-wayhouse chevron & tank-liter bars!
    d.polygon([(128, 44), (196, 118), (168, 118), (128, 74), (88, 118), (60, 118)], fill=cut, outline=ochre, width=4)
    for yb in (142, 168, 194):
        d.rectangle([56, yb, 200, yb + 12], fill=cut, outline=ochre, width=2)
    atlas.overlay_hero_art(im, met_val=0.35, rough_val=0.46, bump_strength=3.6, half='top')

    uv_wood = atlas.set_slot(0, 'wood.beam', tint=(0.68, 0.44, 0.26), contrast=1.20)
    uv_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.24, 1.02, 0.52), metallic=0.94, rough_bias=-0.34)
    uv_ochre = atlas.set_slot(2, 'cloth.weave.burlap', tint=(1.12, 0.34, 0.18), contrast=1.22, rough_bias=0.12)

    # Rests on LeftHand open palm (+X up): 0.30 x 0.18 m clipboard + zinc stencil plate + red-ochre brush + brass water dip-gauge!
    m = SculptMesh()
    add_oriented_box(m, [0.008, 0.0, 0.0], [0.009, 0.295, 0.175], uv_wood, subdiv=2)
    add_oriented_box(m, [0.0145, 0.010, -0.012], [0.004, 0.235, 0.135], PbrAtlas512.UV_HERO_TOP, subdiv=2)
    add_oriented_box(m, [0.018, 0.135, -0.012], [0.012, 0.024, 0.072], uv_brass)
    # Clipped graduated brass 2,500-L wayhouse water-tank dip-gauge rod along +Z edge (z = +0.072)
    add_lathe(m, [0.018, 0.0, 0.072], 'y', [(-0.155, 0.0055), (0.155, 0.0055)], uv_brass, n_sides=10, cap0=True, cap1=True)
    add_torus_ring(m, [0.018, 0.162, 0.072], 0.011, 0.0025, 0.0025, uv_brass, axis='x', n_seg=14, n_sides=6)
    # Stubby red-ochre stencil brush strapped at -Z!
    add_lathe(m, [0.020, 0.0, -0.070], 'y', [(-0.068, 0.009), (0.018, 0.012), (0.032, 0.015)], uv_wood, n_sides=12, cap0=True)
    add_lathe(m, [0.020, 0.0, -0.070], 'y', [(0.032, 0.015), (0.065, 0.017)], uv_ochre, n_sides=12, cap1=True)

    entry = prop_entry(
        'yuni_ranger_stencil_tally',
        'Yuni Kept-Wayhouse Zinc Stencil-Plate, Ochre Brush & Tank Dip-Gauge',
        'L', 'flat', 'yuni', 'Yuni & Relics', 'Catch, Bowl & Stalker Frontier Props',
        upright=[1, 0, 0],
    )
    return single_node_scene('yuni_ranger_stencil_tally', m), atlas.encode_blobs(), entry


def build_50_bdt_naphtha_fire_pot():
    atlas = PbrAtlas512()
    # Top Hero: Cracked stolen Geomancer salt-glazed fireclay alembic retort bound in tarred hemp & pitch!
    atlas.set_hero_base('roof.tile.zsolnay.fine', tint=(0.62, 0.56, 0.44), contrast=1.25,
                        rough_bias=-0.12, repeat_y=1.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    tar = (22, 18, 16, 240)
    for k in range(0, 256, 48):
        d.line([(k, 0), (k + 42, 256)], fill=tar, width=8)
        d.line([(0, k), (256, k + 28)], fill=tar, width=6)
    # Glowing orange crack-line & naphtha seep!
    d.line([(72, 48), (116, 128), (94, 206)], fill=(252, 118, 22, 245), width=5)
    atlas.overlay_hero_art(im, met_val=0.05, rough_val=0.45, bump_strength=3.8, half='top')

    # Bottom Hero: Blazing orange-gold lit oilskin wick flame!
    atlas.set_hero_base('paper.parchment', tint=(1.40, 0.72, 0.14), contrast=1.18,
                        rough_bias=-0.45, repeat_y=1.0, repeat_x=1.0, half='bot')
    fl = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    fd = ImageDraw.Draw(fl)
    fd.ellipse([24, 24, 232, 232], fill=(255, 168, 28, 245))
    fd.ellipse([64, 64, 192, 192], fill=(255, 244, 152, 252))
    atlas.overlay_hero_art(fl, met_val=0.0, rough_val=0.20, bump_strength=1.2, half='bot')

    emissive = np.zeros((512, 512, 3), dtype=np.float32)
    emissive[256:512, :256] = atlas.alb[256:512, :256] * np.array([1.30, 0.85, 0.25], dtype=np.float32)

    uv_rope = atlas.set_slot(0, 'fibre.rope', tint=(0.46, 0.36, 0.26), contrast=1.24)
    uv_rag = atlas.set_slot(1, 'cloth.weave.burlap', tint=(0.68, 0.48, 0.28), contrast=1.22)

    cx = 0.044
    m = SculptMesh()
    add_lathe(m, [cx, 0.0, 0.0], 'y', [
        (-0.092, 0.036), (-0.068, 0.068), (-0.012, 0.076), (0.038, 0.052), (0.066, 0.028), (0.082, 0.032),
    ], PbrAtlas512.UV_HERO_TOP, n_sides=22, cap0=True, cap1=True)
    # Snapped crooked alembic side-spout stub plugged with pitch on +Z + tarred hemp sling rings
    sweep_curve(m, [[cx, 0.032, 0.042], [cx, 0.052, 0.082]], [0.018, 0.014], [0.018, 0.014], PbrAtlas512.UV_HERO_TOP, n_sides=10)
    for yr, rr in ((-0.036, 0.074), (0.028, 0.060)):
        add_torus_ring(m, [cx, yr, 0.0], rr, 0.005, 0.006, uv_rope, axis='y', n_seg=20, n_sides=6)
    # Twisted oilskin rag fuse (+0.078 .. +0.105) + sculpted flickering emissive naphtha flame (+0.098 .. +0.148)!
    sweep_curve(m, [[cx, 0.078, 0.0], [cx + 0.008, 0.096, 0.012], [cx + 0.014, 0.108, 0.020]],
                [0.014, 0.011, 0.008], 0.010, uv_rag, n_sides=8)
    sweep_curve(m, [[cx + 0.012, 0.102, 0.018], [cx + 0.018, 0.126, 0.024], [cx + 0.010, 0.148, 0.018]],
                [0.014, 0.020, 0.003], [0.012, 0.016, 0.003], PbrAtlas512.UV_HERO_BOT, n_sides=10)

    entry = prop_entry(
        'bdt_naphtha_fire_pot',
        'BF-06 Glass-Eaters Cracked Fireclay Alembic Naphtha Grenade',
        'R', 'wide', 'bandits', 'Outlaws & Bandits', 'Catch, Bowl & Stalker Frontier Props',
        upright=[0, 1, 0],
    )
    return single_node_scene('bdt_naphtha_fire_pot', m), atlas.encode_blobs(emissive_arr=emissive), entry


def build_51_siphon_machine_wax_ingot():
    atlas = PbrAtlas512()
    # Top Hero: Translucent golden-amber 4-kg Siphon machine-wax block stamped w/ PIT-04 windlass seal!
    atlas.set_hero_base('glass.moonglass.leaded', tint=(1.32, 0.82, 0.16), contrast=1.18, metallic=0.06,
                        rough_bias=-0.36, rough_scale=0.50, repeat_y=1.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    stamp = (142, 68, 12, 235)
    hi = (255, 224, 118, 210)
    d.rectangle([22, 22, 234, 234], outline=stamp, width=8)
    d.ellipse([68, 68, 188, 188], outline=stamp, width=6)
    for k in range(6):
        a = k * math.pi / 3.0
        d.line([(128, 128), (128 + int(54 * math.cos(a)), 128 + int(54 * math.sin(a)))], fill=stamp, width=5)
    d.ellipse([96, 84, 148, 122], fill=hi)
    atlas.overlay_hero_art(im, met_val=0.06, rough_val=0.22, bump_strength=3.8, half='top')

    uv_rope = atlas.set_slot(0, 'fibre.rope', tint=(0.48, 0.38, 0.26), contrast=1.24)
    uv_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.20, 0.96, 0.48), metallic=0.92, rough_bias=-0.30)

    # 0.28 x 0.14 x 0.095 m chamfered trapezoidal 4-kg amber machine-wax ingot held by tarred hemp sling at [0,0,0] in LeftHand!
    m = SculptMesh()
    cz_i = 0.088
    ing_st = [
        (cz_i - 0.048, 0.064, 0.132),
        (cz_i - 0.036, 0.070, 0.140),
        (cz_i + 0.032, 0.062, 0.132),
        (cz_i + 0.046, 0.054, 0.122),
    ]
    angs = np.linspace(0.0, 2.0 * math.pi, 16, endpoint=False)
    rings = np.zeros((len(ing_st), 16, 3), dtype=float)
    for i, (zv, hx, hy) in enumerate(ing_st):
        for k, a in enumerate(angs):
            ca, sa = math.cos(a), math.sin(a)
            sx = math.copysign(abs(ca) ** 0.55, ca)
            sy = math.copysign(abs(sa) ** 0.55, sa)
            rings[i, k] = [0.018 + hx * sx, hy * sy, zv]
    add_loft(m, rings, PbrAtlas512.UV_HERO_TOP, cap0=True, cap1=True)
    # Embossed 3D Siphon PIT-04 windlass wax-seal medallion on top +Z face
    add_polar_disc(m, [0.018, 0.0, cz_i + 0.0475], 'z', 0.038, PbrAtlas512.UV_HERO_TOP, n_seg=20, n_rad=2, camber=0.0025)
    add_torus_ring(m, [0.018, 0.0, cz_i + 0.047], 0.038, 0.0028, 0.0025, PbrAtlas512.UV_HERO_TOP, axis='z', n_seg=20, n_sides=6)
    # Tarred hemp binding straps, lashing knots & brass assay tally tag + grip loop at [0, 0, 0]
    for yb in (-0.078, 0.078):
        add_oriented_box(m, [0.018, yb, cz_i], [0.142, 0.014, 0.098], uv_rope, subdiv=2)
        add_sphere(m, [-0.048, yb, cz_i - 0.012], [0.014, 0.014, 0.014], uv_rope, n_lat=6, n_lon=8)
    add_oriented_box(m, [0.018, 0.0, cz_i], [0.142, 0.284, 0.014], uv_rope, subdiv=2)
    sweep_curve(m, [[0.018, -0.062, 0.040], [0.000, -0.034, -0.002], [0.000, 0.034, -0.002], [0.018, 0.062, 0.040]],
                0.0095, 0.0095, uv_rope, n_sides=10)
    add_oriented_box(m, [0.088, 0.0, cz_i], [0.006, 0.048, 0.036], uv_brass, subdiv=2)
    add_torus_ring(m, [0.088, 0.026, cz_i], 0.008, 0.002, 0.002, uv_brass, axis='z', n_seg=12, n_sides=6)

    entry = prop_entry(
        'siphon_machine_wax_ingot',
        'Siphon Pits Stamped 4-kg Amber Machine-Wax Ingot Block',
        'L', 'wide', 'geomancers', 'Geomancers', 'Catch, Bowl & Stalker Frontier Props',
    )
    return single_node_scene('siphon_machine_wax_ingot', m), atlas.encode_blobs(), entry


def build_52_siphon_flensing_spade():
    atlas = PbrAtlas512()
    # Top Hero: High-carbon steel woolly_siphon blubber/wax flensing spade smeared at crescent bevel w/ golden machine-wax!
    atlas.set_hero_base('metal.steel.hammered', tint=(0.76, 0.80, 0.86), contrast=1.24, metallic=0.92,
                        rough_bias=-0.26, repeat_y=1.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rectangle([0, 0, 256, 74], fill=(238, 168, 32, 225))
    d.arc([-32, -48, 288, 112], 0, 180, fill=(224, 232, 244, 245), width=14)
    atlas.overlay_hero_art(im, met_val=0.45, rough_val=0.20, bump_strength=3.0, half='top')

    uv_ash = atlas.set_slot(0, 'wood.beam', tint=(0.74, 0.50, 0.30), contrast=1.20)
    uv_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.22, 0.98, 0.48), metallic=0.92, rough_bias=-0.30)
    uv_grip = atlas.set_slot(2, 'leather.buckskin', tint=(0.42, 0.24, 0.16), contrast=1.22)

    # 0.85 m Pit-Head 04 woolly_siphon pelt & wax flensing spade (y = -0.29 .. +0.56)
    m = SculptMesh()
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.22, 0.34, 15)], 0.0170, 0.0165, uv_ash, n_sides=12)
    sweep_curve(m, [[0.0, -0.09, 0.0], [0.0, 0.10, 0.0]], 0.0185, 0.0180, uv_grip, n_sides=12)
    # Ash & brass stirrup D-handle at butt (-0.29 .. -0.21)
    for sz in (-0.048, 0.048):
        sweep_curve(m, [[0.0, -0.21, 0.0], [0.0, -0.28, sz]], 0.011, 0.010, uv_brass, n_sides=8)
    add_lathe(m, [0.0, -0.282, 0.0], 'z', [(-0.052, 0.013), (0.052, 0.013)], uv_ash, n_sides=12, cap0=True, cap1=True)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [(0.30, 0.019), (0.36, 0.022)], uv_brass, n_sides=14)

    # Broad flared razor crescent flensing spade blade (+0.34 .. +0.56, spanning z = -0.095 .. +0.095)!
    ys_f = np.linspace(0.34, 0.56, 16)
    sp_f, ed_f, th_f = [], [], []
    for y in ys_f:
        u = (y - 0.34) / 0.22
        hw = 0.026 + 0.070 * (u ** 0.72)
        sp_f.append((-hw, y))
        ed_f.append((+hw, y))
        th_f.append(0.0095 * (1.0 - 0.75 * u) + 0.0012)
    add_blade_loft(m, sp_f, ed_f, th_f, PbrAtlas512.UV_HERO_TOP, fuller=0.12, diamond_sharp=0.45)

    entry = prop_entry(
        'siphon_flensing_spade',
        'Pit-Head 04 Steel & Brass Woolly-Siphon Pelt Flensing Spade',
        'R', 'wide', 'hazmat_and_trades', 'Hazmat & Civic Trades', 'Catch, Bowl & Stalker Frontier Props',
        blade=[0.34, 0.56],
        support=[0.0, -0.22, 0.0, 0.0, 0.26, 0.0],
    )
    return single_node_scene('siphon_flensing_spade', m), atlas.encode_blobs(), entry


def build_53_siphon_roasted_maar_yam():
    atlas = PbrAtlas512()
    # Top Hero: Steaming violet-purple roasted Ostrukh/Slabfields maar-yam flesh flecked w/ coarse salt & char!
    atlas.set_hero_base('plaster.ganch.carved', tint=(0.68, 0.26, 0.82), contrast=1.22,
                        rough_bias=0.04, repeat_y=2.0, repeat_x=2.0, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    rng = np.random.default_rng(153)
    d.ellipse([10, 10, 246, 246], outline=(42, 22, 32, 240), width=16)
    for _ in range(44):
        sx, sy = int(rng.integers(28, 228)), int(rng.integers(28, 228))
        col = (242, 236, 248, 230) if rng.random() < 0.55 else (196, 118, 224, 215)
        d.ellipse([sx - 4, sy - 3, sx + 4, sy + 3], fill=col)
    atlas.overlay_hero_art(im, met_val=0.0, rough_val=0.52, bump_strength=3.2, half='top')

    # Bottom Hero: Veined dark-green Slabfields fumewort leaf wrapper & fire-charred yam skin!
    atlas.set_hero_base('bark.bamboo.jade', tint=(0.34, 0.78, 0.38), contrast=1.22,
                        rough_bias=-0.08, repeat_y=1.5, repeat_x=1.5, half='bot')
    fw = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    fd = ImageDraw.Draw(fw)
    fd.rectangle([0, 0, 256, 78], fill=(38, 26, 24, 235))
    for xv in range(16, 256, 24):
        fd.line([(128, 256), (xv, 72)], fill=(128, 198, 92, 200), width=3)
    atlas.overlay_hero_art(fw, met_val=0.0, rough_val=0.46, bump_strength=3.0, half='bot')

    z_min, z_max = -0.068, 0.092

    def eval_yam(u, s):
        z_rel = 2.0 * s - 1.0
        w_env = math.sqrt(max(0.0, 1.0 - 0.86 * z_rel * z_rel)) * (1.0 + 0.08 * math.sin(5.0 * s))
        y = u * 0.044 * w_env
        z = z_min + s * (z_max - z_min)
        dome = math.sqrt(max(0.0, 1.0 - u * u)) * w_env
        x_mid = 0.032
        return (
            np.array([x_mid + 0.024 * dome, y, z]),
            np.array([x_mid - 0.022 * dome, y, z]),
            (0.5 + 0.48 * u, np.clip(s, 0.01, 0.99)),
        )

    s0 = lambda _u: 0.0
    sc2 = lambda u: 0.35 - 0.06 * (1.0 - u * u) + 0.018 * math.cos(5.0 * math.pi * u)
    sc1 = lambda u: 0.68 - 0.07 * (1.0 - u * u) + 0.018 * math.cos(5.0 * math.pi * u)
    s1 = lambda _u: 1.0

    m_b0, m_b1, m_b2 = SculptMesh(), SculptMesh(), SculptMesh()
    # Split roasted tuber: top (+X) shows purple maar-yam flesh on Bite_0/1, underside & Bite_2 wrapped in green fumewort leaf!
    add_bite_stage_patch(m_b0, eval_yam, sc1, s1, PbrAtlas512.UV_HERO_TOP, PbrAtlas512.UV_HERO_BOT, PbrAtlas512.UV_HERO_TOP, True, False)
    add_bite_stage_patch(m_b1, eval_yam, sc2, sc1, PbrAtlas512.UV_HERO_TOP, PbrAtlas512.UV_HERO_BOT, PbrAtlas512.UV_HERO_TOP, True, True)
    add_bite_stage_patch(m_b2, eval_yam, s0, sc2, PbrAtlas512.UV_HERO_BOT, PbrAtlas512.UV_HERO_BOT, PbrAtlas512.UV_HERO_TOP, False, True)

    scene = {
        'root_name': 'FoodRoot',
        'root_mesh': None,
        'children': [
            {'name': 'Bite_0', 'mesh': m_b0.finalize(), 'translation': [0.0, 0.0, 0.0], 'extras': {'stage': 0, 'edible': 'food'}, 'children': []},
            {'name': 'Bite_1', 'mesh': m_b1.finalize(), 'translation': [0.0, 0.0, 0.0], 'extras': {'stage': 1, 'edible': 'food'}, 'children': []},
            {'name': 'Bite_2', 'mesh': m_b2.finalize(), 'translation': [0.0, 0.0, 0.0], 'extras': {'stage': 2, 'edible': 'food'}, 'children': []},
        ],
    }
    entry = prop_entry(
        'siphon_roasted_maar_yam',
        'Slabfields & Ostrukh Fumewort-Wrapped Charred Purple Maar Yam',
        'L', 'wide', 'geomancers', 'Geomancers', 'Catch, Bowl & Stalker Frontier Props',
        edible={'kind': 'food', 'mode': 'eat', 'stages': ['Bite_0', 'Bite_1', 'Bite_2']},
    )
    return scene, atlas.encode_blobs(), entry


def build_54_coy_turquoise_contour_tablet():
    atlas = PbrAtlas512()
    # Top Hero: Carved red-canyon sandstone Great Chasm Hum-Contour way-tablet inlaid w/ concentric turquoise rings!
    atlas.set_hero_base('plaster.ganch.carved', tint=(0.92, 0.48, 0.32), contrast=1.22,
                        rough_bias=0.04, repeat_y=1.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    im_r = Image.new('L', (256, 256), 175)
    d = ImageDraw.Draw(im)
    dr_i = ImageDraw.Draw(im_r)
    turq = (42, 212, 202, 250)
    em_c = (32, 186, 88, 248)
    silver = (224, 230, 238, 240)
    # Topographic Great Chasm Hum acoustic contour ellipses inlaid in bright turquoise!
    for rx, ry in ((108, 92), (82, 68), (56, 46), (28, 24)):
        d.ellipse([128 - rx, 128 - ry, 128 + rx, 128 + ry], outline=turq, width=5)
        dr_i.ellipse([128 - rx, 128 - ry, 128 + rx, 128 + ry], outline=30, width=5)
    d.ellipse([116, 116, 140, 140], fill=em_c, outline=silver, width=3)
    atlas.overlay_hero_art(im, met_val=0.10, rough_pil=im_r, bump_strength=3.8, half='top')

    uv_sand = atlas.set_slot(0, 'plaster.ganch.carved', tint=(0.86, 0.44, 0.28), contrast=1.22, rough_bias=0.08)
    uv_buck = atlas.set_slot(1, 'leather.buckskin', tint=(0.82, 0.62, 0.38), contrast=1.20)
    uv_turq = atlas.set_slot(2, 'roof.tile.zsolnay.teal', tint=(0.28, 1.25, 1.18), rough_bias=-0.42)

    # Rests on LeftHand open palm (+X up): 0.25 x 0.16 m contour-carved stone way-tablet + beaded buckskin turquoise/emerald pouch!
    m = SculptMesh()
    # Chamfered canyon-stone contour tablet
    st = [(0.005, 0.118, 0.076), (0.014, 0.125, 0.082), (0.023, 0.118, 0.076)]
    oct_pts = [(-1, -0.78), (-0.78, -1), (0.78, -1), (1, -0.78), (1, 0.78), (0.78, 1), (-0.78, 1), (-1, 0.78)]
    rings = np.zeros((3, 8, 3), dtype=float)
    for i, (xv, hy, hz) in enumerate(st):
        for k, (sy, sz) in enumerate(oct_pts):
            rings[i, k] = [xv, hy * sy, hz * sz]
    add_loft(m, rings, uv_sand, cap0=True, cap1=False)
    add_oriented_box(m, [0.0235, 0.0, 0.0], [0.003, 0.215, 0.135], PbrAtlas512.UV_HERO_TOP, subdiv=2)
    # Beaded buckskin Peak-tribe pouch of raw turquoise & emerald tied at corner (-0.11, +0.068)!
    sweep_curve(m, [[0.015, -0.105, 0.065], [0.008, -0.138, 0.088]], 0.004, 0.004, uv_buck, n_sides=6)
    add_sphere(m, [0.006, -0.162, 0.096], [0.026, 0.032, 0.028], uv_buck, n_lat=8, n_lon=12)
    for ox, oy, oz in ((0.026, -0.155, 0.108), (0.024, -0.172, 0.092)):
        add_sphere(m, [ox, oy, oz], [0.008, 0.010, 0.009], uv_turq, n_lat=6, n_lon=8)

    entry = prop_entry(
        'coy_turquoise_contour_tablet',
        'Coyote-Man Great Chasm Hum-Contour Stone Tablet & Turquoise Pouch',
        'L', 'flat', 'coyote_men', 'Coyote Men', 'Catch, Bowl & Stalker Frontier Props',
        upright=[1, 0, 0],
    )
    return single_node_scene('coy_turquoise_contour_tablet', m), atlas.encode_blobs(), entry


def build_55_geo_amethyst_geode_hammer():
    atlas = PbrAtlas512()
    # Top Hero: Crystalline royal-violet Loom-Chasms amethyst geode druse w/ white agate rind!
    atlas.set_hero_base('glass.moonglass.leaded', tint=(0.76, 0.26, 1.28), contrast=1.24, metallic=0.14,
                        rough_bias=-0.46, rough_scale=0.38, repeat_y=1.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    rng = np.random.default_rng(155)
    d.ellipse([10, 10, 246, 246], outline=(228, 224, 236, 235), width=14)
    for _ in range(32):
        px, py = int(rng.integers(36, 220)), int(rng.integers(36, 220))
        d.polygon([(px, py - 14), (px + 10, py + 4), (px, py + 12), (px - 10, py + 4)],
                  fill=(168, 64, 244, 235), outline=(238, 196, 255, 220))
    atlas.overlay_hero_art(im, met_val=0.16, rough_val=0.14, bump_strength=3.8, half='top')

    uv_hick = atlas.set_slot(0, 'wood.beam', tint=(0.68, 0.44, 0.24), contrast=1.20)
    uv_steel = atlas.set_slot(1, 'metal.steel.hammered', tint=(0.78, 0.82, 0.88), metallic=0.92, rough_bias=-0.26)
    uv_brass = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.24, 1.00, 0.50), metallic=0.94, rough_bias=-0.34)
    uv_basalt = atlas.set_slot(3, 'armor.uruk.slab_iron', tint=(0.38, 0.38, 0.42), contrast=1.25, rough_bias=0.12)

    # 0.42 m Loom-Chasms Geomancer geode-delver's pick-hammer (y = -0.12 .. +0.30) + split amethyst geode specimen cage!
    m = SculptMesh()
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.120, 0.018), (-0.095, 0.015), (0.045, 0.016, 1.0), (0.215, 0.015), (0.268, 0.018),
    ], uv_hick, n_sides=14, cap0=True, cap1=True, flute_amp=0.05, flute_freq=8)
    for yr in (-0.092, 0.095, 0.215):
        add_torus_ring(m, [0.0, yr, 0.0], 0.0175, 0.0028, 0.0035, uv_brass, axis='y', n_seg=16, n_sides=6)

    # Forged steel geologist square striking poll (-Z: -0.072) & tapered chisel-pick (+Z: +0.115) at y = +0.248!
    add_oriented_box(m, [0.0, 0.248, -0.036], [0.032, 0.032, 0.072], uv_steel, subdiv=2)
    sweep_curve(m, [[0.0, 0.248, 0.000], [0.0, 0.246, 0.068], [0.0, 0.232, 0.118]],
                [0.018, 0.012, 0.003], [0.016, 0.010, 0.003], uv_steel, n_sides=8)

    # Brass claw-collar at y = +0.155 cradling a split basalt nodule w/ gleaming faceted purple amethyst crystal points!
    add_sphere(m, [0.0, 0.155, 0.044], [0.032, 0.036, 0.026], uv_basalt, n_lat=8, n_lon=12)
    add_polar_disc(m, [0.0, 0.155, 0.064], 'z', 0.030, PbrAtlas512.UV_HERO_TOP, n_seg=18, n_rad=2, camber=0.006)
    for ox, oy, ang_x in ((-0.010, 0.162, -14.0), (0.012, 0.158, 12.0), (0.000, 0.145, 6.0)):
        mc = SculptMesh()
        add_lathe(mc, [0.0, 0.0, 0.0], 'z', [(0.0, 0.009), (0.016, 0.008), (0.026, 0.001)],
                  PbrAtlas512.UV_HERO_TOP, n_sides=6, cap1=True)
        mc.transform(rot_y(ang_x), [ox, oy, 0.060])
        Pc, Nc, UVc, Tc = mc.finalize()
        m.add_raw(Pc, Nc, UVc, Tc)
    add_torus_ring(m, [0.0, 0.155, 0.044], 0.034, 0.0035, 0.0045, uv_brass, axis='z', n_seg=18, n_sides=6)

    entry = prop_entry(
        'geo_amethyst_geode_hammer',
        'Loom-Chasms Geomancer Steel Pick-Hammer & Split Amethyst Geode',
        'R', 'fist', 'geomancers', 'Geomancers', 'Catch, Bowl & Stalker Frontier Props',
        blade=[0.22, 0.30],
    )
    return single_node_scene('geo_amethyst_geode_hammer', m), atlas.encode_blobs(), entry


def build_56_yuni_billy_tea_tin():
    atlas = PbrAtlas512()
    # Top Hero: Campfire-sooted Yuni Range sheet-tin billycan w/ Tiebele ochre-and-white Ranger rim chevron!
    atlas.set_hero_base('metal.paktong.brushed', tint=(0.76, 0.78, 0.82), contrast=1.22, metallic=0.88,
                        rough_bias=-0.16, repeat_y=1.5, repeat_x=2.0, half='top')
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    im_m = Image.new('L', (256, 256), 215)
    im_r = Image.new('L', (256, 256), 78)
    d = ImageDraw.Draw(im)
    dm = ImageDraw.Draw(im_m)
    dr_i = ImageDraw.Draw(im_r)
    # Campfire woodsmoke soot darkening lower half of billycan + Yuni Ranger stencil band near top!
    d.rectangle([0, 148, 256, 256], fill=(28, 24, 22, 215))
    dm.rectangle([0, 148, 256, 256], fill=45)
    dr_i.rectangle([0, 148, 256, 256], fill=215)
    for xc in range(16, 256, 32):
        d.polygon([(xc, 26), (xc + 14, 52), (xc - 14, 52)], fill=(198, 72, 32, 235))
    atlas.overlay_hero_art(im, bump_strength=2.8, met_pil=im_m, rough_pil=im_r, half='top')

    # Bottom Hero: Steaming dark-amber Range bush-spiced billy tea w/ floating green eucalyptus leaf!
    atlas.set_hero_base('paper.parchment', tint=(0.86, 0.42, 0.14), contrast=0.78,
                        rough_bias=-0.56, rough_scale=0.28, repeat_y=1.0, repeat_x=1.0, half='bot')
    bt = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    bd = ImageDraw.Draw(bt)
    bd.ellipse([10, 10, 246, 246], outline=(238, 186, 118, 225), width=12)
    bd.polygon([(92, 142), (146, 98), (186, 112), (132, 156)], fill=(74, 136, 56, 235))
    atlas.overlay_hero_art(bt, met_val=0.04, rough_val=0.08, bump_strength=1.0, half='bot')

    uv_tin_in = atlas.set_slot(0, 'metal.paktong.brushed', tint=(0.62, 0.64, 0.68), metallic=0.90, rough_bias=-0.28)
    uv_wire = atlas.set_slot(1, 'metal.steel.hammered', tint=(0.72, 0.75, 0.80), metallic=0.92, rough_bias=-0.24)

    # 0.15 m smoke-blackened Range billycan (upright:[0,1,0], gripped on side D-cup handle at [0,0,0], can center at cx = +0.056!)
    cx, cz = 0.056, 0.0
    m_v = SculptMesh()
    add_lathe(m_v, [cx, 0.0, cz], 'y', [
        (-0.072, 0.048), (-0.025, 0.050), (0.025, 0.050), (0.072, 0.051), (0.076, 0.052),
    ], PbrAtlas512.UV_HERO_TOP, n_sides=26, cap0=True)
    add_lathe(m_v, [cx, 0.0, cz], 'y', [
        (0.076, 0.0490), (0.020, 0.0480), (-0.064, 0.0465),
    ], uv_tin_in, n_sides=26, cap1=True, flip=True)
    add_torus_ring(m_v, [cx, 0.075, cz], 0.0508, 0.0020, 0.0022, uv_wire, axis='y', n_seg=26, n_sides=6)
    add_torus_ring(m_v, [cx, 0.008, cz], 0.0505, 0.0018, 0.0020, uv_wire, axis='y', n_seg=26, n_sides=6)
    # Riveted sheet-tin D-handle at [0, -0.045..+0.045, 0] for RightHand fist + wire campfire bail resting against +X side!
    sweep_curve(m_v, [
        [cx - 0.048, 0.048, 0.0], [0.000, 0.042, 0.0], [-0.002, 0.000, 0.0],
        [0.000, -0.042, 0.0], [cx - 0.048, -0.048, 0.0],
    ], 0.0045, 0.0110, uv_wire, n_sides=8)
    bail_pts = [[cx, 0.066, -0.052], [cx + 0.048, 0.036, -0.038], [cx + 0.064, 0.018, 0.0],
                [cx + 0.048, 0.036, 0.038], [cx, 0.066, 0.052]]
    sweep_curve(m_v, bail_pts, 0.0026, 0.0026, uv_wire, n_sides=6)

    children = build_sip_children(cx, cz, [
        ('Sip_0', 0.062, 0.0478, 0),
        ('Sip_1', 0.018, 0.0472, 1),
        ('Sip_2', -0.032, 0.0462, 2),
    ], PbrAtlas512.UV_HERO_BOT)

    scene = {'root_name': 'Vessel', 'root_mesh': m_v.finalize(), 'children': children}
    entry = prop_entry(
        'yuni_billy_tea_tin',
        'Yuni Range Smoke-Blackened Campfire Billycan of Spiced Bush Tea',
        'R', 'fist', 'yuni', 'Yuni & Relics', 'Catch, Bowl & Stalker Frontier Props',
        upright=[0, 1, 0],
        point=[0.097, 0.077, -0.032],
        edible={'kind': 'drink', 'mode': 'drink', 'stages': ['Sip_0', 'Sip_1', 'Sip_2']},
    )
    return scene, atlas.encode_blobs(), entry


# ==============================================================================
# Complete peoples_hold_updates Mapping Across All 13 Regional Peoples
# ==============================================================================
PEOPLES_HOLD_UPDATES = {
    'jimjam': {
        # Cross-wired existing Skywatch props + 12 new Broad Jimjam props (0 hold:null left in jimjam!)
        'peasant_lagoon': {'R': 'jj_kulam_lotus_hook', 'L': 'jj_banana_leaf_rice_thali'},
        'lotus_gardener': {'R': 'jj_kulam_lotus_hook'},
        'lotus_weaver': {'L': 'jj_kalamkari_dye_tray'},
        'artisan_mason': {'L': 'jj_clinker_brick_mould'},
        'cempu_townsfolk': {'R': 'jj_palm_arrack_gourd', 'L': 'jj_banana_leaf_rice_thali'},
        'spice_merchant': {'R': 'jj_palm_arrack_gourd', 'L': 'abacus_ledger'},
        'almanac_factor': {'R': 'jj_iron_stylus', 'L': 'abacus_ledger'},
        'court_trendsetter': {'R': 'jj_raja_concordance_sceptre'},
        'school_eye_optician': {'R': 'jj_emerald_collimator_loupe'},
        'school_wheel_horologer': {'R': 'jj_three_wheel_escapement', 'L': 'jj_palm_pothi_bundle'},
        'oracle_attendant': {'R': 'jj_new_fire_lotus_torch'},
        'sibyl': {'R': 'jj_sibyl_alabaster_censer'},
        'skywatch_royal_eye': {'R': 'brass_spyglass'},
        'skywatch_ephemerist': {'R': 'brass_astrolabe', 'L': 'jj_palm_pothi_bundle'},
        'skywatch_heliographer': {'R': 'jj_emerald_collimator_loupe', 'L': 'abacus_ledger'},
        'astronomer_priest': {'R': 'jj_new_fire_lotus_torch', 'L': 'jj_palm_pothi_bundle'},
        'visiting_monk_scholar': {'R': 'jj_iron_stylus', 'L': 'jj_palm_pothi_bundle'},
        'grand_dream_sibyl': {'R': 'jj_sibyl_alabaster_censer', 'L': 'jj_palm_pothi_bundle'},
        'raja_concordance': {'R': 'jj_raja_concordance_sceptre', 'L': 'msh_jimjam_dhal_shield'},
        'cempu_villager': {'L': 'jj_banana_leaf_rice_thali'},
    },
    'rustic_clansmen': {
        # Resolves all 6 hold:null Free-Clan crowd tiers + replaces duplicate lochaber_claymore on nine_clan_jarl!
        'ardent_crofter': {'R': 'ard_peat_flachter_spade', 'L': 'ard_frostoat_bannock_cheese'},
        'high_pass_drover': {'R': 'ard_drover_pike_goad'},
        'clan_bronzesmith': {'R': 'ard_bellfounder_crucible', 'L': 'ard_cooper_croze_and_hoop'},
        'stave_skald_envoy': {'R': 'ard_kantsi_feast_horn', 'L': 'ard_skald_clarsach_harp'},
        'clanthing_lawspeaker': {'R': 'ard_lawspeaker_oath_gavel', 'L': 'clan_turned_bronze_disc'},
        'nine_clan_jarl': {'R': 'msh_clan_jarl_broadsword', 'L': 'msh_clan_bronze_buckler'},
        'pc_torgo_couture': {'R': 'ard_excise_valinch_thief', 'L': 'ard_cooper_croze_and_hoop'},
    },
    'izani': {
        # Dilihan & Pylon Frontier / Cut tiers
        'pyl_salvager': {'R': 'car_bore_diver_lamp_hook'},
        'pyl_conduit_warden': {'R': 'bowl_brinelamp_gourd', 'L': 'dil_zeer_porous_cooler_jar'},
        'dil_almanac_factor': {'R': 'jj_iron_stylus', 'L': 'jj_palm_pothi_bundle'},
        'dil_hykk_envoy': {'L': 'dil_zeer_porous_cooler_jar'},
    },
    'dasri': {
        # Resolves all 9 hold:null Dasri tiers!
        'peasant': {'R': 'dasri_agave_mezcal_flask'},
        'town': {'R': 'dasri_qishr_jebena_pot', 'L': 'dasri_qishr_cup'},
        'mezcal_distiller': {'R': 'dasri_agave_mezcal_flask'},
        'train_drover': {'R': 'dasri_halite_adze', 'L': 'dasri_halite_slab'},
        'mantis_incense': {'R': 'dasri_mantis_resin_knife', 'L': 'dasri_resin_tear_basket'},
        'walker': {'R': 'dasri_halite_adze', 'L': 'dasri_halite_slab'},
        'oracle': {'L': 'dasri_resin_tear_basket'},
        'jabal_syndic': {'R': 'dasri_qishr_jebena_pot', 'L': 'dasri_qishr_cup'},
        'patriarch': {'R': 'dasri_qishr_jebena_pot', 'L': 'dasri_qishr_cup'},
    },
    'catch_twins_caravaneers': {
        # Resolves all 7 hold:null Catch-Bowl-Twins caravan tiers!
        'two_horns_guide': {'L': 'car_two_horns_split_tally'},
        'jabal_salt_syndic': {'R': 'dasri_qishr_jebena_pot', 'L': 'dasri_halite_slab'},
        'jabal_camel_drover': {'R': 'dasri_halite_adze', 'L': 'dasri_halite_slab'},
        'geo_convoy_blaster': {'R': 'geo_seismic_blasting_charge'},
        'stair_oasis_bailiff': {'R': 'dasri_qishr_jebena_pot', 'L': 'dasri_qishr_cup'},
        'stair_bore_diver': {'R': 'car_bore_diver_lamp_hook'},
        'gills_salt_peddler': {'L': 'car_lung_salt_chunk'},
    },
    'yuni': {
        # Resolves all 7 hold:null Yuni tiers & arms the White-Blade Watch w/ salvaged Stalker hook-blades!
        'peasant': {'R': 'yuni_billy_tea_tin'},
        'trade': {'L': 'yuni_ranger_stencil_tally'},
        'geomancer': {'R': 'geo_amethyst_geode_hammer'},
        'noble': {'L': 'dil_aidol_caliper_lockplate'},
        'emmo': {'R': 'jj_emerald_collimator_loupe'},
        'yuni_field_medic': {'R': 'msh_stalker_salvaged_hook_blade', 'L': 'car_lung_salt_chunk'},
        'yuni_desert_elder': {'R': 'msh_stalker_salvaged_hook_blade', 'L': 'yuni_ranger_stencil_tally'},
    },
    'bandits': {
        # Resolves BF-04 Brokn-Cin, BF-06 Glass-Eaters, BF-07 Tin-Skulls, BF-09 Fume-Gang & Godsgate/Cut bandits!
        'db_matok_wrecker_boss': {'R': 'msh_stalker_salvaged_hook_blade', 'L': 'bdt_tin_skull_wax_pot'},
        'ac_oasis_emir_renegade': {'R': 'bowl_brinelamp_gourd', 'L': 'cut_measure_melon_half'},
        'ih_broken_stair_footpad': {'R': 'msh_clan_cindzal_dagger', 'L': 'clan_turned_bronze_disc'},
        'ih_boiling_bay_wrecker': {'R': 'car_bore_diver_lamp_hook'},
        'hp_godsgate_toll_taker': {'R': 'msh_clan_cindzal_dagger', 'L': 'car_lung_salt_chunk'},
        'bf_nazar_chainbreaker': {'R': 'cut_hyperbamboo_billhook'},
        'bf_retort_raider': {'R': 'bdt_naphtha_fire_pot'},
        'bf_fume_gang': {'R': 'siphon_flensing_spade', 'L': 'bdt_tin_skull_wax_pot'},
    },
    'geomancers': {
        # Resolves all 13 hold:null Geomancer tiers!
        'geo_01_sultan_strider': {'R': 'bowl_brinelamp_gourd'},
        'geo_02_obelisk_acolyte': {'R': 'cut_circle_lichen_scraper'},
        'geo_03_ochre_lithomancer': {'R': 'geo_amethyst_geode_hammer'},
        'geo_06_chime_oracle': {'R': 'jj_sibyl_alabaster_censer'},
        'geo_07_exo_rig_engineer': {'R': 'geo_seismic_blasting_charge'},
        'geo_08_calcified_nomad': {'R': 'bowl_brinelamp_gourd', 'L': 'car_lung_salt_chunk'},
        'geo_09_amber_alchemist': {'R': 'bdt_naphtha_fire_pot', 'L': 'siphon_machine_wax_ingot'},
        'geo_13_bamboo_surveyor': {'R': 'cut_circle_lichen_scraper', 'L': 'cut_measure_melon_half'},
        'geo_14_lantern_mason': {'R': 'car_bore_diver_lamp_hook', 'L': 'jj_clinker_brick_mould'},
        'geo_15_crescent_sage': {'R': 'hist_gills_brucite_corer'},
        'geo_19_field_cartographer': {'R': 'jj_emerald_collimator_loupe', 'L': 'coy_turquoise_contour_tablet'},
        'geo_20_geode_delver': {'R': 'geo_amethyst_geode_hammer', 'L': 'siphon_roasted_maar_yam'},
        'geo_25_sphere_atlas': {'R': 'brass_astrolabe'},
    },
    'historians': {
        # Scoped strictly to puna_excavator per non-collision contract!
        'puna_excavator': {'R': 'hist_gills_brucite_corer', 'L': 'car_lung_salt_chunk'},
    },
    'coyote_men': {
        # Resolves all 11 hold:null Coyote-Men tiers!
        'ham_valley_kilim_weaver': {'L': 'coy_turquoise_contour_tablet'},
        'tong_sunrise_antelope_runner': {'R': 'bowl_brinelamp_gourd'},
        'si_sunset_canyon_tracker': {'L': 'msh_coyoteman_dine_bow_arrows'},
        'kam_peak_bronze_delver': {'R': 'geo_amethyst_geode_hammer', 'L': 'coy_turquoise_contour_tablet'},
        'turquoise_mosaic_trader': {'L': 'coy_turquoise_contour_tablet'},
        'mesa_potter_mason': {'R': 'cut_circle_lichen_scraper', 'L': 'coy_turquoise_contour_tablet'},
        'prairie_lance_skirmisher': {'R': 'msh_coyoteman_lance', 'L': 'msh_coyoteman_painted_rawhide_shield'},
        'lok_tierhound_gate_warden': {'R': 'ard_drover_pike_goad'},
        'outlands_rifle_scout': {'R': 'msh_coyoteman_trade_rifle'},
        'hum_contour_singer_priest': {'L': 'coy_turquoise_contour_tablet'},
        'five_fires_council_warleader': {'R': 'msh_coyoteman_impactite_macana', 'L': 'coyote_ornate_shield'},
    },
    'hazmat_and_trades': {
        'valley_rad_delver': {'R': 'car_bore_diver_lamp_hook'},
        'fumarole_acid_suit': {'R': 'siphon_flensing_spade', 'L': 'siphon_machine_wax_ingot'},
        'copper_hardhat_diver': {'R': 'car_bore_diver_lamp_hook'},
        'town_blacksmith': {'R': 'ard_bellfounder_crucible'},
        'butcher_tanner': {'R': 'siphon_flensing_spade'},
        'guild_baker_brewer': {'R': 'ard_excise_valinch_thief', 'L': 'ard_frostoat_bannock_cheese'},
        'tavern_innkeeper': {'R': 'ard_bronze_whisky_quaich', 'L': 'ard_cooper_croze_and_hoop'},
        'harbour_stevedore': {'R': 'ard_drover_pike_goad', 'L': 'dasri_halite_slab'},
        'town_chirurgeon': {'R': 'jj_emerald_collimator_loupe', 'L': 'car_lung_salt_chunk'},
        'ossuary_undertaker': {'R': 'ard_peat_flachter_spade'},
    },
    'iron_republic': {
        'optician_clockmaker': {'R': 'jj_emerald_collimator_loupe', 'L': 'dil_aidol_caliper_lockplate'},
        'tunnel_sapper': {'R': 'geo_seismic_blasting_charge'},
    },
    'voth_arcologies': {
        # Replaces forced Xanadu shamshir placeholder on Scyvoi border outrider!
        'aux_scyvoi_outrider': {'R': 'msh_scyvoi_fire_lance_hook', 'L': 'msh_scyvoi_round_shield'},
    },
}


# ==============================================================================
# Strict glTF 2.0 Binary Read-Back Verifier & Grouped High-Res Contact Sheet
# ==============================================================================
def verify_written_glb(glb_path, entry):
    assert os.path.isfile(glb_path), f"Missing GLB: {glb_path}"
    fsize = os.path.getsize(glb_path)
    assert fsize > 2048, f"{glb_path}: size {fsize} <= 2048 bytes!"
    j, b = glbio.read_glb(open(glb_path, 'rb').read())
    assert j['asset']['version'] == '2.0'
    node_by_name = {n['name']: n for n in j['nodes']}

    tot_tris = 0
    for m in j['meshes']:
        for p in m['primitives']:
            for attr in ('POSITION', 'NORMAL', 'TEXCOORD_0'):
                arr = glbio.accessor(j, b, p['attributes'][attr])
                assert np.isfinite(arr).all(), f"{glb_path}: NaN/Inf in {attr}!"
            idx = glbio.accessor(j, b, p['indices'])
            tot_tris += len(idx) // 3

    for slot_name, mapped_id in entry.get('slots', {}).items():
        assert slot_name in node_by_name, f"{glb_path}: missing Slot node {slot_name}!"
        assert node_by_name[slot_name].get('extras', {}).get('prop_id') == mapped_id

    for st_name in entry.get('edible', {}).get('stages', []):
        assert st_name in node_by_name, f"{glb_path}: missing edible stage node {st_name}!"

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


def _view_matrix_for_prop(entry, secondary=False):
    pid = entry['id']
    if entry.get('kind') == 'shield':
        # Front artwork faces -X, world UP is -Y -> map -X to +Z (viewer) and -Y to +Y (up)!
        base = np.array([[0, 0, 1], [0, -1, 0], [-1, 0, 0]], dtype=float)
        return (rot_y(148) @ rot_x(18) @ base) if secondary else (rot_y(-22) @ rot_x(16) @ base)
    if pid == 'clan_turned_bronze_disc':
        # Obverse on -X (primary), BF-04 red-chalk slashed reverse on +X (secondary)!
        base = np.array([[0, 0, 1], [0, 1, 0], [-1, 0, 0]], dtype=float)
        return (rot_y(180 + 22) @ rot_x(16) @ base) if secondary else (rot_y(-22) @ rot_x(16) @ base)
    if pid in ('ard_frostoat_bannock_cheese', 'cut_measure_melon_half', 'car_lung_salt_chunk', 'siphon_roasted_maar_yam'):
        base = np.array([[0, 1, 0], [0, 0, 1], [1, 0, 0]], dtype=float)
        return (rot_x(-50) @ rot_z(30) @ base) if secondary else (rot_x(-34) @ rot_z(-24) @ base)
    if entry.get('upright') == [1, 0, 0]:
        base = np.array([[0, 1, 0], [0, 0, 1], [1, 0, 0]], dtype=float)
        return (rot_x(-24) @ rot_y(34) @ base) if secondary else (rot_x(-32) @ rot_z(-18) @ base)
    if entry.get('upright') == [0, 1, 0]:
        return (rot_x(32) @ rot_y(44)) if secondary else (rot_x(24) @ rot_y(-32))
    return (rot_z(24) @ rot_x(22) @ rot_y(54)) if secondary else (rot_z(-34) @ rot_x(18) @ rot_y(-60))


def rasterize_pbr_rgba(scene_spec, tex_blobs, R_view, out_size=180, hidden_names=None, ref_bounds=None):
    P, N, UV, T = flatten_scene_meshes(scene_spec, hidden_names=hidden_names, pose_tassels_down=True)
    if len(T) == 0:
        return Image.new('RGBA', (out_size, out_size), (0, 0, 0, 0))
    SS = int(out_size * 1.55)
    P_v = P @ R_view.T
    N_v = N @ R_view.T

    lo, hi = ref_bounds if ref_bounds is not None else (P_v.min(0), P_v.max(0))
    P_v = P_v - 0.5 * (lo + hi)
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
    h_vec = l_key + np.array([0.0, 0.0, 1.0], dtype=np.float32)
    h_vec /= np.linalg.norm(h_vec)

    t0, t1, t2 = T[:, 0], T[:, 1], T[:, 2]
    order = np.argsort((sz[t0] + sz[t1] + sz[t2]) / 3.0)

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

        nm_s = nrm_arr[ty, tx] * 2.0 - 1.0
        nx = nx + 0.30 * nm_s[:, 0]
        ny = ny + 0.30 * nm_s[:, 1]
        nlen = np.maximum(np.sqrt(nx * nx + ny * ny + nz * nz), 1e-6)
        nx, ny, nz = nx / nlen, ny / nlen, nz / nlen
        flip_m = nz < 0
        nx, ny, nz = np.where(flip_m, -nx, nx), np.where(flip_m, -ny, ny), np.where(flip_m, -nz, nz)

        base_c = tex_arr[ty, tx]
        mr_c = mr_arr[ty, tx]
        ao, rgh, met = mr_c[:, 0:1], mr_c[:, 1:2], mr_c[:, 2:3]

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
            lit = lit + em_arr[ty, tx] * 0.78
        c_slice = img_buf[iy0:iy1 + 1, ix0:ix1 + 1]
        c_slice[hit, :3] = np.clip(lit, 0.0, 255.0).astype(np.uint8)
        c_slice[hit, 3] = 255

    return Image.fromarray(img_buf, 'RGBA').resize((out_size, out_size), Image.LANCZOS)


def render_verification_contact_sheet(out_png, built_records):
    """Render high-res grouped 56-prop verification sheet + 10 Slot_* Detach previews + 14 Sip_*/Bite_* progressions."""
    COLS = 8
    CELL_W = 336
    CELL_H = 224
    PAD = 18
    W = PAD * 2 + COLS * CELL_W

    groups = [
        ("GROUP A — Broad Jimjam (JJ1–JJ4: Lowland Lake Country, Kauntavan Schools, Kilns & Cuisine — 12 Props)", built_records[0:12], (52, 92, 78)),
        ("GROUP B — Ardent & The Free Clans (FC1–FC4: Cast Tin-Bronze, 460 t Scotch & Tolbooth Duels — 13 Props, clay=0!)", built_records[12:25], (96, 76, 44)),
        ("GROUP C — The Cut, Dilihan & Scyvoi Border (D1–D4: Aidol Gunsmiths, Measure-Melons & Baer-San — 8 Props)", built_records[25:33], (64, 72, 104)),
        ("GROUP D — The Catch, The Bowl, Twins & Stalker Range (catch-bowl + White-Blade Watch — 23 Props)", built_records[33:56], (98, 56, 62)),
    ]
    grp_rows = sum(math.ceil(len(g[1]) / COLS) for g in groups)
    H = 82 + len(groups) * 34 + grp_rows * CELL_H + 540 + 780

    sheet = Image.new('RGB', (W, H), (18, 21, 28))
    dr = ImageDraw.Draw(sheet)
    try:
        f_title = ImageFont.truetype('arialbd.ttf', 24)
        f_grp = ImageFont.truetype('arialbd.ttf', 17)
        f_sub = ImageFont.truetype('arialbd.ttf', 14)
        f_sm = ImageFont.truetype('arial.ttf', 12)
    except Exception:
        f_title = f_grp = f_sub = f_sm = ImageFont.load_default()

    dr.text((PAD, 16),
            "Frontier, Ardent, Broad Jimjam, Cut/Scyvoi & Catch/Bowl/Stalker — All 56 Bespoke Procedural PBR Hand Props",
            fill=(248, 226, 162), font=f_title)
    dr.text((PAD, 48),
            "512x512 glTF 2.0 PBR (baseColor + metallicRoughness + normal + emissive)  |  10 Slot_* Carriers  |  14 Sip_*/Bite_* Edibles  |  2 Verlet Tassel_0 Chains  |  Zero NaNs",
            fill=(168, 188, 212), font=f_sm)

    y_cur = 78
    base_idx = 0
    for g_title, recs, border_c in groups:
        dr.rounded_rectangle([PAD, y_cur, W - PAD, y_cur + 28], radius=5, fill=border_c)
        dr.text((PAD + 10, y_cur + 5), g_title, fill=(252, 244, 224), font=f_grp)
        y_cur += 32
        n_rows = math.ceil(len(recs) / COLS)
        for ri, rec in enumerate(recs):
            col = ri % COLS
            row = ri // COLS
            x0 = PAD + col * CELL_W
            y0 = y_cur + row * CELL_H
            dr.rounded_rectangle([x0 + 3, y0 + 3, x0 + CELL_W - 3, y0 + CELL_H - 3],
                                 radius=7, fill=(28, 33, 44), outline=border_c, width=2)
            entry = rec['entry']
            R1 = _view_matrix_for_prop(entry, secondary=False)
            R2 = _view_matrix_for_prop(entry, secondary=True)
            im_main = rasterize_pbr_rgba(rec['scene'], rec['blobs'], R1, out_size=168)
            im_alt = rasterize_pbr_rgba(rec['scene'], rec['blobs'], R2, out_size=116)
            sheet.paste(im_main, (x0 + 8, y0 + 28), im_main)
            sheet.paste(im_alt, (x0 + 206, y0 + 56), im_alt)

            dr.text((x0 + 10, y0 + 7), f"#{base_idx + ri + 1:02d} {entry['id']}", fill=(248, 232, 184), font=f_sub)
            badges = []
            if 'slots' in entry:
                badges.append(f"Slotx{len(entry['slots'])}")
            if 'edible' in entry:
                badges.append(entry['edible']['stages'][0].split('_')[0] + "x3")
            if any(c['name'] == 'Tassel_0' for c in rec['scene']['children']):
                badges.append("Tassel_0")
            tag = f"{entry['hand']}·{entry['grip']} | {rec['tris']}t" + (f" | {'+'.join(badges)}" if badges else "")
            dr.text((x0 + 10, y0 + CELL_H - 20), tag, fill=(152, 204, 238), font=f_sm)
        base_idx += len(recs)
        y_cur += n_rows * CELL_H + 6

    # Section 2: All 10 Detachable Slot_* Carriers (2 rows of 5: Loaded vs Detached!)
    dr.text((PAD, y_cur + 6),
            "Detachable Slot_* Carrier Verification — All 10 Multi-Node Carrier Props (Left: Loaded  ->  Right: Slot_* Detached)",
            fill=(248, 218, 132), font=f_grp)
    y_cur += 32
    carriers = [r for r in built_records if 'slots' in r['entry']]
    cw_s = (W - PAD * 2) // 5
    for ci, rec in enumerate(carriers):
        x0 = PAD + (ci % 5) * cw_s
        y0 = y_cur + (ci // 5) * 244
        dr.rounded_rectangle([x0 + 4, y0, x0 + cw_s - 4, y0 + 236],
                             radius=7, fill=(26, 36, 42), outline=(74, 128, 114), width=2)
        entry = rec['entry']
        R_v = _view_matrix_for_prop(entry, secondary=False)
        Pf, _, _, _ = flatten_scene_meshes(rec['scene'], pose_tassels_down=True)
        Pv = Pf @ R_v.T
        ref_b = (Pv.min(0), Pv.max(0))
        s_keys = list(entry['slots'].keys())
        im_full = rasterize_pbr_rgba(rec['scene'], rec['blobs'], R_v, out_size=178, ref_bounds=ref_b)
        im_emp = rasterize_pbr_rgba(rec['scene'], rec['blobs'], R_v, out_size=178, hidden_names=s_keys, ref_bounds=ref_b)
        sheet.paste(im_full, (x0 + 22, y0 + 28), im_full)
        sheet.paste(im_emp, (x0 + cw_s // 2 + 12, y0 + 28), im_emp)
        dr.text((x0 + 12, y0 + 7), entry['id'], fill=(238, 246, 216), font=f_sub)
        dr.text((x0 + 12, y0 + 212), "Detaches: " + ", ".join(s_keys), fill=(154, 220, 192), font=f_sm)
    y_cur += 2 * 244 + 12

    # Section 3: All 14 Progressive Sip_0..2 & Bite_0..2 Consumables (2 rows of 7: 4 stages 100% -> 67% -> 33% -> Empty!)
    dr.text((PAD, y_cur + 4),
            "Progressive Sip_0..2 & Bite_0..2 Consumable Verification — All 14 Edible/Drinkable Props (4 Stages: 100% -> 67% -> 33% -> Empty)",
            fill=(248, 218, 132), font=f_grp)
    y_cur += 30
    edibles = [r for r in built_records if 'edible' in r['entry']]
    cw_e = (W - PAD * 2) // 7
    for ei, rec in enumerate(edibles):
        x0 = PAD + (ei % 7) * cw_e
        y0 = y_cur + (ei // 7) * 365
        dr.rounded_rectangle([x0 + 3, y0, x0 + cw_e - 3, y0 + 356],
                             radius=7, fill=(36, 28, 42), outline=(132, 92, 146), width=2)
        entry = rec['entry']
        ed = entry['edible']
        stages = ed['stages']
        is_drink = (ed['kind'] == 'drink')
        R_v = _view_matrix_for_prop(entry, secondary=False)
        hide0 = [s for k, s in enumerate(stages) if k != 0] if is_drink else []
        Ps0, _, _, _ = flatten_scene_meshes(rec['scene'], hidden_names=hide0, pose_tassels_down=True)
        Pv0 = Ps0 @ R_v.T
        ref_b = (Pv0.min(0), Pv0.max(0))
        dr.text((x0 + 8, y0 + 6), entry['id'], fill=(248, 224, 244), font=f_sub)
        for sk in range(4):
            hidden = ([s for idx_s, s in enumerate(stages) if idx_s != sk] if sk < len(stages) else list(stages)) if is_drink else stages[:sk]
            im_s = rasterize_pbr_rgba(rec['scene'], rec['blobs'], R_v, out_size=142, hidden_names=hidden, ref_bounds=ref_b)
            gx = x0 + 14 + (sk % 2) * (cw_e // 2 - 8)
            gy = y0 + 28 + (sk // 2) * 160
            sheet.paste(im_s, (gx, gy), im_s)
            lbl = stages[sk] if sk < len(stages) else "Empty"
            dr.text((gx + 10, gy + 140), f"S{sk}:{lbl}", fill=(210, 184, 232), font=f_sm)

    os.makedirs(os.path.dirname(out_png), exist_ok=True)
    sheet.save(out_png, 'PNG', optimize=True)


# ==============================================================================
# Ordered Registry of All 56 Builders (#1 .. #56)
# ==============================================================================
BUILDERS = [
    # Group A — Broad Jimjam (12)
    build_01_jj_palm_pothi_bundle,
    build_02_jj_iron_stylus,
    build_03_jj_three_wheel_escapement,
    build_04_jj_emerald_collimator_loupe,
    build_05_jj_new_fire_lotus_torch,
    build_06_jj_sibyl_alabaster_censer,
    build_07_jj_raja_concordance_sceptre,
    build_08_jj_kulam_lotus_hook,
    build_09_jj_kalamkari_dye_tray,
    build_10_jj_clinker_brick_mould,
    build_11_jj_banana_leaf_rice_thali,
    build_12_jj_palm_arrack_gourd,
    # Group B — Ardent & The Free Clans (13, clay=0!)
    build_13_msh_clan_cindzal_dagger,
    build_14_msh_clan_bronze_buckler,
    build_15_msh_clan_jarl_broadsword,
    build_16_ard_lawspeaker_oath_gavel,
    build_17_ard_skald_clarsach_harp,
    build_18_ard_bellfounder_crucible,
    build_19_ard_peat_flachter_spade,
    build_20_ard_drover_pike_goad,
    build_21_ard_excise_valinch_thief,
    build_22_ard_cooper_croze_and_hoop,
    build_23_ard_bronze_whisky_quaich,
    build_24_ard_kantsi_feast_horn,
    build_25_ard_frostoat_bannock_cheese,
    # Group C — The Cut, Dilihan & Scyvoi Border (8)
    build_26_dil_aidol_caliper_lockplate,
    build_27_dil_zeer_porous_cooler_jar,
    build_28_cut_measure_melon_half,
    build_29_cut_circle_lichen_scraper,
    build_30_cut_hyperbamboo_billhook,
    build_31_clan_turned_bronze_disc,
    build_32_msh_scyvoi_fire_lance_hook,
    build_33_scyvoi_kumis_horn_flask,
    # Group D — The Catch, The Bowl, Twins & Stalker Range (23)
    build_34_car_two_horns_split_tally,
    build_35_car_lung_salt_chunk,
    build_36_hist_gills_brucite_corer,
    build_37_car_bore_diver_lamp_hook,
    build_38_dasri_halite_adze,
    build_39_dasri_halite_slab,
    build_40_dasri_mantis_resin_knife,
    build_41_dasri_resin_tear_basket,
    build_42_dasri_qishr_jebena_pot,
    build_43_dasri_qishr_cup,
    build_44_dasri_agave_mezcal_flask,
    build_45_bowl_brinelamp_gourd,
    build_46_geo_seismic_blasting_charge,
    build_47_bdt_tin_skull_wax_pot,
    build_48_msh_stalker_salvaged_hook_blade,
    build_49_yuni_ranger_stencil_tally,
    build_50_bdt_naphtha_fire_pot,
    build_51_siphon_machine_wax_ingot,
    build_52_siphon_flensing_spade,
    build_53_siphon_roasted_maar_yam,
    build_54_coy_turquoise_contour_tablet,
    build_55_geo_amethyst_geode_hammer,
    build_56_yuni_billy_tea_tin,
]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--contact-sheet', default=None, help='Optional path to write multi-angle verification PNG')
    args = ap.parse_args()

    os.makedirs(OUT_PROPS, exist_ok=True)
    os.makedirs(os.path.dirname(OUT_MANIFEST), exist_ok=True)

    # Read-only reference lookup of existing props for cross-wired hand-side validation
    known_prop_hand = {}
    known_prop_kind = {}
    props_json_path = os.path.join(HERE, 'data', 'props.json')
    if os.path.isfile(props_json_path):
        for p in json.load(open(props_json_path, encoding='utf-8')).get('props', []):
            known_prop_hand[p['id']] = p.get('hand')
            known_prop_kind[p['id']] = p.get('kind', 'tool')
    skywatch_mf = os.path.join(HERE, 'tools', 'garments', 'cultures', 'skywatch_trade_props_manifest.json')
    if os.path.isfile(skywatch_mf):
        for p in json.load(open(skywatch_mf, encoding='utf-8')).get('props', []):
            known_prop_hand[p['id']] = p.get('hand')
            known_prop_kind[p['id']] = p.get('kind', 'tool')

    manifest_props = []
    built_records = []
    new_ids = set()
    total_tris = 0
    total_bytes = 0

    print(f"=== Building {len(BUILDERS)} Frontier, Ardent, Broad Jimjam, Cut & Catch/Bowl/Stalker PBR Hand Props ===")
    assert len(BUILDERS) == 56, f"Expected 56 builders, got {len(BUILDERS)}!"

    for idx, build_fn in enumerate(BUILDERS, 1):
        scene_spec, blobs, entry = build_fn()
        pid = entry['id']
        assert pid not in new_ids, f"Duplicate new prop ID: {pid}"
        assert pid not in known_prop_hand, f"COLLISION with existing prop ID: {pid}!"
        new_ids.add(pid)
        known_prop_hand[pid] = entry['hand']
        known_prop_kind[pid] = entry.get('kind', 'tool')

        P_all, _, _, T_all = flatten_scene_meshes(scene_spec)
        n_tris = len(T_all)
        assert 400 <= n_tris <= 4500, f"{pid}: triangle count {n_tris} outside [400, 4500]!"

        glb_path = os.path.join(OUT_PROPS, f"{pid}.glb")
        write_bespoke_prop_glb(glb_path, pid, scene_spec, blobs)
        fsize, v_tris = verify_written_glb(glb_path, entry)
        assert v_tris == n_tris
        total_tris += n_tris
        total_bytes += fsize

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
        c_names = [
            f"{c['name']}->{c['children'][0]['name']}" if c.get('children') else c['name']
            for c in scene_spec['children']
        ]
        nodes_s = scene_spec['root_name'] + (f" [{', '.join(c_names)}]" if c_names else "")
        print(f"  {idx:02d}. {pid:32s} | {entry['hand']} | {entry['grip']:5s} | {n_tris:4d} tris | {fsize // 1024:3d} KB | {nodes_s} | {lo}..{hi}")

    # Validate peoples_hold_updates against peoples.json & prop hand sides / bow conflicts!
    pp_path = os.path.join(HERE, 'data', 'peoples.json')
    pp_by_id = {x['id']: x for x in json.load(open(pp_path, encoding='utf-8'))['peoples']}
    n_tier_updates = 0
    for cult, tmap in PEOPLES_HOLD_UPDATES.items():
        assert cult in pp_by_id, f"Unknown people in peoples_hold_updates: {cult}"
        valid_tiers = {t[0] for t in pp_by_id[cult]['tiers']}
        for tier_id, hold_spec in tmap.items():
            assert tier_id in valid_tiers, f"Unknown tier {cult}:{tier_id}!"
            n_tier_updates += 1
            for h_side, ref_pid in hold_spec.items():
                assert ref_pid in known_prop_hand, f"{cult}:{tier_id} references unknown prop {ref_pid}!"
                assert known_prop_hand[ref_pid] == h_side, (
                    f"Hand mismatch on {cult}:{tier_id}: {ref_pid} has hand={known_prop_hand[ref_pid]} != {h_side}!"
                )
            if 'L' in hold_spec and known_prop_kind.get(hold_spec['L']) == 'bow':
                assert 'R' not in hold_spec, f"Bow + R conflict on {cult}:{tier_id}!"

    manifest_data = {
        'props': manifest_props,
        'peoples_hold_updates': PEOPLES_HOLD_UPDATES,
    }
    with open(OUT_MANIFEST, 'w', encoding='utf-8', newline='\n') as f:
        json.dump(manifest_data, f, indent=2)

    print(f"=== Verified all {len(manifest_props)} GLBs ({total_tris} total tris, {total_bytes / (1024 * 1024):.2f} MB) "
          f"& {n_tier_updates} peoples_hold_updates across {len(PEOPLES_HOLD_UPDATES)} peoples -> {OUT_MANIFEST} ===")

    if args.contact_sheet:
        print(f"=== Rendering high-res verification contact sheet -> {args.contact_sheet} ===")
        render_verification_contact_sheet(args.contact_sheet, built_records)
        print(f"=== Contact sheet complete ({os.path.getsize(args.contact_sheet) // 1024} KB) ===")


if __name__ == '__main__':
    main()
