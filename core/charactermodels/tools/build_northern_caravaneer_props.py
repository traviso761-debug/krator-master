#!/usr/bin/env python3
"""Build all 4 Regional Northern Rim & Skywatch Pass-Trade 1K PBR Hand Props.

Outputs ONLY:
  1. core/charactermodels/pieces/props/<id>.glb (1024x1024 glTF 2.0 PBR: baseColor + metallicRoughness + normal):
     - rivet_token_ring    (L, fist, 0.18 x 0.16 x 0.04 m, origin [0,0,0] at top forged split-ring +0.07 m above 7 BF-01 tallies)
     - salt_assay_scale    (L, pinch, upright [0,1,0], 0.26 x 0.22 x 0.09 m, origin at top cord ring, Slot_Sample_0 -> halite_assay_crystal)
     - ardent_bronze_horn  (L, fist, 0.42 x 0.14 x 0.18 m, origin at mid-curve leather grip, cast-bronze MC-06 horn w/ verdigris Urnes bell)
     - cairn_truce_clapper (R, fist, 0.30 x 0.08 x 0.06 m, origin 0.09 m from handle butt, carved cedar & inlaid white truce-quartz split clapper)
  2. core/charactermodels/tools/garments/cultures/northern_caravaneer_props_manifest.json

Strictly non-destructive: does NOT modify data/props.json, data/peoples.json, data/*/kit.json, or run build.py.
"""
import argparse
import io
import json
import math
import os
import sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAT_ROOT = os.path.join(os.path.dirname(HERE), 'materials')
LIB_DIR = os.path.join(MAT_ROOT, 'library')
PAT_DIR = os.path.join(MAT_ROOT, 'patterns')
OUT_PROPS = os.path.join(HERE, 'pieces', 'props')
OUT_MANIFEST = os.path.join(HERE, 'tools', 'garments', 'cultures', 'northern_caravaneer_props_manifest.json')
SRC_TAG = 'procedural_pbr_northern_caravaneer_props'

sys.path.insert(0, os.path.join(HERE, 'tools'))
import glbio
from garments import paint as gpaint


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
# Git-LFS-Resolved 1K PBR Texture Loader & 1024x1024 Atlas Builder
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


def blend_normal(nrm_base, nrm_detail, weight=0.74):
    b = nrm_base * 2.0 - 1.0
    d = nrm_detail * 2.0 - 1.0
    rx = b[..., 0] + d[..., 0] * weight
    ry = b[..., 1] + d[..., 1] * weight
    rz = b[..., 2]
    ln = np.maximum(np.sqrt(rx * rx + ry * ry + rz * rz), 1e-6)
    return np.stack([rx / ln * 0.5 + 0.5, ry / ln * 0.5 + 0.5, rz / ln * 0.5 + 0.5], axis=-1)


def _synth_fallback_pbr(folder, size=512):
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32) / float(size)
    grain = 0.5 + 0.24 * np.sin(2.0 * math.pi * (xx * 9.0 + 0.16 * np.sin(2.0 * math.pi * yy * 3.0)))
    grain += 0.14 * np.cos(2.0 * math.pi * (yy * 15.0 - xx * 6.0))
    grain = np.clip(grain, 0.05, 0.95)
    f_low = folder.lower()
    if 'quartz' in f_low or 'marble' in f_low or 'alabaster' in f_low:
        base = np.array([0.93, 0.94, 0.95], dtype=np.float32)
        rgh = np.clip(0.20 + 0.10 * grain, 0.08, 0.45)
    elif 'halite' in f_low:
        base = np.array([0.92, 0.62, 0.68], dtype=np.float32)
        rgh = np.clip(0.16 + 0.10 * grain, 0.06, 0.38)
    elif 'cedar' in f_low or 'wood' in f_low or 'larch' in f_low:
        base = np.array([0.52, 0.29, 0.16], dtype=np.float32)
        rgh = np.clip(0.56 - 0.10 * grain, 0.24, 0.82)
    elif 'verdigris' in f_low:
        base = np.array([0.28, 0.56, 0.46], dtype=np.float32)
        rgh = np.clip(0.46 + 0.14 * grain, 0.20, 0.78)
    elif 'bronze' in f_low or 'brass' in f_low:
        base = np.array([0.80, 0.62, 0.28], dtype=np.float32)
        rgh = np.clip(0.28 + 0.10 * grain, 0.10, 0.58)
    elif 'primer' in f_low:
        base = np.array([0.66, 0.20, 0.14], dtype=np.float32)
        rgh = np.clip(0.52 + 0.12 * grain, 0.26, 0.80)
    elif 'iron' in f_low or 'steel' in f_low:
        base = np.array([0.44, 0.46, 0.50], dtype=np.float32)
        rgh = np.clip(0.38 + 0.12 * grain, 0.14, 0.76)
    elif 'leather' in f_low:
        base = np.array([0.36, 0.21, 0.13], dtype=np.float32)
        rgh = np.clip(0.58 + 0.10 * grain, 0.26, 0.84)
    else:
        base = np.array([0.76, 0.68, 0.56], dtype=np.float32)
        rgh = np.clip(0.60 + 0.10 * grain, 0.25, 0.88)
    alb = np.clip(base.reshape(1, 1, 3) * (0.84 + 0.32 * grain[..., None]), 0.02, 0.99)
    nrm = height_to_normal(grain, strength=2.4)
    return alb.astype(np.float32), rgh.astype(np.float32), nrm.astype(np.float32)


def _resolve_valid_file(fp):
    p = gpaint._resolve_lfs(Path(fp))
    if p.is_file() and p.stat().st_size > 2048:
        return str(p)
    return None


def load_pbr_source(folder, size=512):
    key = (folder, size)
    if key in _TEX_CACHE:
        return _TEX_CACHE[key]
    d = os.path.join(PAT_DIR, folder)
    if not os.path.isdir(d):
        d = os.path.join(LIB_DIR, folder)
    alb = None
    if os.path.isdir(d):
        for fn in ('albedo.jpg', 'albedo.png', 'color.jpg', 'color.png'):
            rp = _resolve_valid_file(os.path.join(d, fn))
            if rp is not None:
                try:
                    alb = Image.open(rp).convert('RGB').resize((size, size), Image.LANCZOS)
                    break
                except Exception:
                    alb = None
    if alb is None:
        res = _synth_fallback_pbr(folder, size=size)
        _TEX_CACHE[key] = res
        return res

    rgh = None
    for fn in ('roughness.png', 'roughness.jpg'):
        rp = _resolve_valid_file(os.path.join(d, fn))
        if rp is not None:
            try:
                rgh = Image.open(rp).convert('L').resize((size, size), Image.LANCZOS)
                break
            except Exception:
                rgh = None
    if rgh is None:
        lum = np.asarray(alb.convert('L'), dtype=np.float32) / 255.0
        rgh_arr = np.clip(0.68 - 0.18 * (lum - 0.5), 0.18, 0.90)
    else:
        rgh_arr = np.asarray(rgh, dtype=np.float32) / 255.0

    nrm = None
    for fn in ('normal.jpg', 'normal.png'):
        rp = _resolve_valid_file(os.path.join(d, fn))
        if rp is not None:
            try:
                nrm = Image.open(rp).convert('RGB').resize((size, size), Image.LANCZOS)
                break
            except Exception:
                nrm = None
    if nrm is None:
        lum = np.asarray(alb.convert('L'), dtype=np.float32) / 255.0
        nrm_arr = height_to_normal(lum, strength=2.4)
    else:
        nrm_arr = np.asarray(nrm, dtype=np.float32) / 255.0

    res = (np.asarray(alb, dtype=np.float32) / 255.0, rgh_arr, nrm_arr)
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
    """1024x1024 1K glTF 2.0 PBR texture atlas (left 512x1024 hero panel + eight 256x256 material slots)."""
    SIZE = 1024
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
        self.rgh = np.full((S, S), 0.65, dtype=np.float32)
        self.met = np.zeros((S, S), dtype=np.float32)
        self.ao = np.ones((S, S), dtype=np.float32)
        self.nrm = np.dstack([
            np.full((S, S), 0.5, dtype=np.float32),
            np.full((S, S), 0.5, dtype=np.float32),
            np.ones((S, S), dtype=np.float32),
        ])

    @classmethod
    def slot_uv(cls, idx, pad=12.0):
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

    def overlay_hero_art(self, rgba_pil, met_val=0.0, rough_val=0.45, bump_strength=3.6,
                         met_pil=None, rough_pil=None, half=None):
        if half == 'top':
            y0, y1, target_h = 0, 512, 512
        elif half == 'bot':
            y0, y1, target_h = 512, 1024, 512
        else:
            y0, y1, target_h = 0, 1024, 1024
        if rgba_pil.size != (512, target_h):
            rgba_pil = rgba_pil.resize((512, target_h), Image.LANCZOS)
        arr = np.asarray(rgba_pil.convert('RGBA'), dtype=np.float32) / 255.0
        alpha = arr[..., 3:4]
        a_2d = arr[..., 3]
        self.alb[y0:y1, :512] = self.alb[y0:y1, :512] * (1.0 - alpha) + arr[..., :3] * alpha
        if rough_pil is not None:
            if rough_pil.size != (512, target_h):
                rough_pil = rough_pil.resize((512, target_h), Image.LANCZOS)
            rv = np.asarray(rough_pil.convert('L'), dtype=np.float32) / 255.0
            self.rgh[y0:y1, :512] = self.rgh[y0:y1, :512] * (1.0 - a_2d) + rv * a_2d
        else:
            self.rgh[y0:y1, :512] = self.rgh[y0:y1, :512] * (1.0 - a_2d) + rough_val * a_2d
        if met_pil is not None:
            if met_pil.size != (512, target_h):
                met_pil = met_pil.resize((512, target_h), Image.LANCZOS)
            mv = np.asarray(met_pil.convert('L'), dtype=np.float32) / 255.0
            self.met[y0:y1, :512] = self.met[y0:y1, :512] * (1.0 - a_2d) + mv * a_2d
        else:
            self.met[y0:y1, :512] = self.met[y0:y1, :512] * (1.0 - a_2d) + met_val * a_2d
        lum = 0.299 * arr[..., 0] + 0.587 * arr[..., 1] + 0.114 * arr[..., 2]
        h_map = a_2d * (0.45 + 0.55 * lum)
        n_det = height_to_normal(h_map, strength=bump_strength)
        self.nrm[y0:y1, :512] = blend_normal(self.nrm[y0:y1, :512], n_det, weight=0.76)
        edge_ao = np.clip(1.0 - 0.18 * np.abs(np.gradient(a_2d)[0] + np.gradient(a_2d)[1]), 0.72, 1.0)
        self.ao[y0:y1, :512] *= edge_ao

    def encode_blobs(self):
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
            im.save(b, 'JPEG', quality=91, subsampling=0, optimize=True)
            return b.getvalue()

        return {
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


# ==============================================================================
# Sculptural Mesh Primitives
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
        T = T[area2 > 1e-11]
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
    return np.where(ln > 1e-9, N / np.maximum(ln, 1e-9), np.array([0.0, 1.0, 0.0]))


def add_loft(mesh, rings, uv_rect, cap0=True, cap1=True, flip=False):
    rings = np.asarray(rings, dtype=float)
    M, K, _ = rings.shape
    u0, v0, u1, v1 = uv_rect

    P_side = np.zeros((M, K + 1, 3), dtype=float)
    P_side[:, :K, :] = rings
    P_side[:, K, :] = rings[:, 0, :]

    mid = min(M - 2, max(0, M // 2 - 1))
    c0 = rings[mid].mean(axis=0)
    test_a, test_b, test_c = P_side[mid, 0], P_side[mid, 1], P_side[mid + 1, 1]
    fn_test = np.cross(test_b - test_a, test_c - test_a)
    need_flip = (np.dot(fn_test, 0.5 * (test_a + test_b) - c0) < 0)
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
                T_list.extend([[a, c, b], [a, d, c]])
            else:
                T_list.extend([[a, b, c], [a, c, d]])
    T_side = np.array(T_list, dtype=np.int64)
    seam_pairs = [(i * stride, i * stride + K) for i in range(M)]
    mesh.add_raw(P_flat, compute_smooth_normals(P_flat, T_side, seam_pairs=seam_pairs), UV_flat, T_side)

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
            i1, i2 = 1 + k, 1 + ((k + 1) % K)
            T_cap.append([0, i1, i2] if (is_end ^ need_flip) else [0, i2, i1])
        T_cap = np.array(T_cap, dtype=np.int64)
        mesh.add_raw(P_cap, compute_smooth_normals(P_cap, T_cap), UV_cap, T_cap)


def sweep_curve(mesh, centerline, radii_u, radii_v, uv_rect, n_sides=14, cap0=True, cap1=True,
                flute_amp=0.0, flute_freq=6):
    pts = np.asarray(centerline, dtype=float)
    M = len(pts)
    ru = np.broadcast_to(np.asarray(radii_u, dtype=float), (M,))
    rv = np.broadcast_to(np.asarray(radii_v, dtype=float), (M,))
    tangents = np.zeros_like(pts)
    for i in range(M):
        d = pts[min(i + 1, M - 1)] - pts[max(i - 1, 0)]
        ln = np.linalg.norm(d)
        tangents[i] = d / ln if ln > 1e-8 else np.array([0.0, 1.0, 0.0])

    t0 = tangents[0]
    ref = np.array([1.0, 0.0, 0.0]) if abs(t0[0]) < 0.85 else np.array([0.0, 0.0, 1.0])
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
        fl = 1.0 + flute_amp * np.cos(flute_freq * angles)
        for k, a in enumerate(angles):
            rings[i, k] = pts[i] + u * (ru[i] * fl[k] * math.cos(a)) + v * (rv[i] * fl[k] * math.sin(a))
    add_loft(mesh, rings, uv_rect, cap0=cap0, cap1=cap1)


def add_torus_ring(mesh, center_xyz, radius, tube_r_radial, tube_r_axial, uv_rect, axis='x',
                   n_seg=28, n_sides=10, arc_deg=360.0, start_deg=0.0):
    cx, cy, cz = center_xyz
    closed_loop = abs(arc_deg - 360.0) < 1e-3
    angs = np.radians(np.linspace(start_deg, start_deg + arc_deg, n_seg + 1))
    side_angs = np.linspace(0.0, 2.0 * math.pi, n_sides, endpoint=False)
    rings = np.zeros((n_seg + 1, n_sides, 3), dtype=float)
    for i, th in enumerate(angs):
        ct, st = math.cos(th), math.sin(th)
        if axis == 'x':
            rad_dir = np.array([0.0, ct, st])
            ax_dir = np.array([1.0, 0.0, 0.0])
        elif axis == 'y':
            rad_dir = np.array([ct, 0.0, st])
            ax_dir = np.array([0.0, 1.0, 0.0])
        else:
            rad_dir = np.array([ct, st, 0.0])
            ax_dir = np.array([0.0, 0.0, 1.0])
        c_pt = np.array([cx, cy, cz]) + rad_dir * radius
        for k, sa in enumerate(side_angs):
            rings[i, k] = c_pt + rad_dir * (tube_r_radial * math.cos(sa)) + ax_dir * (tube_r_axial * math.sin(sa))
    add_loft(mesh, rings, uv_rect, cap0=not closed_loop, cap1=not closed_loop)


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
                T.extend([[a, b, cc], [a, cc, d]])
    mesh.add_raw(P, N, UV, T)


def add_hex_tally_plate(mesh, center, rx, ry, thick_z, uv_face, uv_rim, R=None):
    """Sculpt a beveled hexagonal stamped hull-rivet tally plate with front/back hero UV faces."""
    c = np.asarray(center, dtype=float)
    R = np.eye(3) if R is None else np.asarray(R, dtype=float)
    u0, v0, u1, v1 = uv_face
    uc, vc = 0.5 * (u0 + u1), 0.5 * (v0 + v1)
    du, dv = 0.46 * (u1 - u0), 0.46 * (v1 - v0)
    angs = np.linspace(math.pi / 6.0, 2.0 * math.pi + math.pi / 6.0, 6, endpoint=False)
    hz = 0.5 * thick_z

    # Beveled rim loft
    rings = []
    for z_off, s_xy in ((-hz, 0.90), (-hz * 0.72, 1.0), (hz * 0.72, 1.0), (hz, 0.90)):
        ring = [c + R @ np.array([rx * s_xy * math.cos(a), ry * s_xy * math.sin(a), z_off]) for a in angs]
        rings.append(ring)
    add_loft(mesh, np.array(rings), uv_rim, cap0=False, cap1=False)

    # Planar front (+z) and back (-z) faces with clean hexagonal hero UVs
    for sgn, flip_t in ((1.0, False), (-1.0, True)):
        z_f = sgn * hz
        nw = R @ np.array([0.0, 0.0, sgn])
        Pf = [c + R @ np.array([0.0, 0.0, z_f])]
        UVf = [[uc, vc]]
        for a in angs:
            ca, sa = math.cos(a), math.sin(a)
            Pf.append(c + R @ np.array([rx * 0.90 * ca, ry * 0.90 * sa, z_f]))
            UVf.append([uc + du * ca * sgn, vc - dv * sa])
        Tf = []
        for k in range(6):
            i1, i2 = 1 + k, 1 + ((k + 1) % 6)
            Tf.append([0, i2, i1] if flip_t else [0, i1, i2])
        mesh.add_raw(Pf, [nw] * 7, UVf, Tf)


# ==============================================================================
# Scene Graph Flattening & glTF 2.0 Binary Writer
# ==============================================================================
def flatten_scene_meshes(scene_spec, hidden_names=None):
    hidden = set(hidden_names or ())
    Ps, Ns, UVs, Ts = [], [], [], []
    v_off = [0]

    def visit(name, mesh_tup, tr_parent, R_parent, children):
        if name in hidden:
            return
        if mesh_tup is not None:
            Pm, Nm, UVm, Tm = mesh_tup
            Pw = Pm @ R_parent.T + tr_parent
            Nw = Nm @ R_parent.T
            Nw /= np.maximum(np.linalg.norm(Nw, axis=1, keepdims=True), 1e-8)
            Ps.append(Pw)
            Ns.append(Nw)
            UVs.append(UVm)
            Ts.append(Tm + v_off[0])
            v_off[0] += len(Pm)
        for ch in (children or ()):
            c_tr = np.asarray(ch.get('translation', [0.0, 0.0, 0.0]), dtype=float)
            visit(ch['name'], ch.get('mesh'), tr_parent + (R_parent @ c_tr), R_parent, ch.get('children', []))

    visit(scene_spec['root_name'], scene_spec.get('root_mesh'),
          np.zeros(3, dtype=float), np.eye(3, dtype=float), scene_spec.get('children', []))
    if not Ps:
        return np.zeros((0, 3)), np.zeros((0, 3)), np.zeros((0, 2), dtype=np.float32), np.zeros((0, 3), dtype=np.int64)
    return np.vstack(Ps), np.vstack(Ns), np.vstack(UVs), np.vstack(Ts)


def write_bespoke_prop_glb(path, pid, scene_spec, tex_blobs):
    g = glbio.GlbWriter()
    g.j['asset']['generator'] = 'core/charactermodels/tools/build_northern_caravaneer_props.py'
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
    g.j['images'] = imgs
    g.j['textures'] = texs
    g.j['samplers'] = [{'magFilter': 9729, 'minFilter': 9987, 'wrapS': 10497, 'wrapT': 10497}]
    g.j['materials'] = [mat]

    meshes, nodes = [], []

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
# 1. rivet_token_ring — Boatmurder BF-01 Hull-Rivet Safe-Conduct Tally Ring
#    (L, fist, 0.18 x 0.16 x 0.04 m, [0,0,0] at top forged iron split-ring +0.07m above bundle center)
# ==============================================================================
def build_01_rivet_token_ring():
    atlas = PbrAtlas1024()
    # Top Hero: BF-01 red-lead hull primer stamped with hexagonal safe-conduct border, rivet circle & stencil bars
    atlas.set_hero_base('port/primer', tint=(1.04, 0.96, 0.92), contrast=1.18,
                        metallic=0.18, rough_bias=-0.06, repeat_y=1.2, repeat_x=1.2, half='top')
    im_top = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    im_t_met = Image.new('L', (512, 512), 40)
    dt = ImageDraw.Draw(im_top)
    dtm = ImageDraw.Draw(im_t_met)
    cx, cy = 256, 256
    iron_bright = (168, 174, 184, 248)
    chalk_stamp = (242, 224, 186, 238)
    soot_ink = (28, 24, 24, 235)
    hex_outer = [(cx + 210 * math.cos(math.pi / 6 + k * math.pi / 3),
                  cy + 210 * math.sin(math.pi / 6 + k * math.pi / 3)) for k in range(6)]
    hex_inner = [(cx + 174 * math.cos(math.pi / 6 + k * math.pi / 3),
                  cy + 174 * math.sin(math.pi / 6 + k * math.pi / 3)) for k in range(6)]
    dt.polygon(hex_outer, outline=iron_bright, width=14)
    dtm.polygon(hex_outer, outline=235, width=14)
    dt.polygon(hex_inner, outline=chalk_stamp, width=6)
    # Central stamped hull-plate chevron & rivet boss ring (no Latin letters — pure geometric Krator/BF-01 hull marks)
    dt.ellipse([cx - 64, cy - 64, cx + 64, cy + 64], fill=(74, 78, 86, 250), outline=iron_bright, width=10)
    dtm.ellipse([cx - 64, cy - 64, cx + 64, cy + 64], fill=225)
    for k in range(6):
        ang = math.pi / 6 + k * math.pi / 3
        rx_p, ry_p = cx + 136 * math.cos(ang), cy + 136 * math.sin(ang)
        dt.ellipse([rx_p - 14, ry_p - 14, rx_p + 14, ry_p + 14], fill=iron_bright, outline=soot_ink, width=3)
        dtm.ellipse([rx_p - 14, ry_p - 14, rx_p + 14, ry_p + 14], fill=240)
    for notch_x in range(-90, 91, 30):
        dt.rectangle([cx + notch_x - 6, cy + 88, cx + notch_x + 6, cy + 122], fill=chalk_stamp)
    atlas.overlay_hero_art(im_top, met_pil=im_t_met, rough_val=0.36, bump_strength=4.0, half='top')

    # Bottom Hero: Oiled shipbreaker riveted iron tally variant
    atlas.set_hero_base('bandits/shipbreaker-riveted-patchwork', tint=(0.88, 0.90, 0.94), contrast=1.22,
                        metallic=0.84, rough_bias=-0.18, repeat_y=1.2, repeat_x=1.2, half='bot')
    im_bot = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    db = ImageDraw.Draw(im_bot)
    db.polygon(hex_outer, outline=(196, 202, 212, 245), width=12)
    db.ellipse([cx - 58, cy - 58, cx + 58, cy + 58], fill=(182, 52, 38, 240), outline=(212, 216, 224, 248), width=8)
    for k in range(8):
        ang = k * math.pi / 4.0
        db.line([(cx + 68 * math.cos(ang), cy + 68 * math.sin(ang)),
                 (cx + 120 * math.cos(ang), cy + 120 * math.sin(ang))], fill=(238, 198, 112, 230), width=6)
    atlas.overlay_hero_art(im_bot, met_val=0.72, rough_val=0.34, bump_strength=3.8, half='bot')

    uv_forged = atlas.set_slot(0, 'metal.steel.hammered', tint=(0.56, 0.58, 0.63), metallic=0.92, rough_bias=-0.20)
    uv_primer_rim = atlas.set_slot(1, 'port/primer', tint=(0.95, 0.85, 0.80), metallic=0.35, rough_bias=-0.05)
    uv_leather = atlas.set_slot(2, 'leather.cuir_bouilli', tint=(0.68, 0.44, 0.28), rough_bias=-0.06)
    uv_brass = atlas.set_slot(3, 'armor.lamellar.bronze', tint=(1.18, 0.96, 0.50), metallic=0.94, rough_bias=-0.32)

    m = SculptMesh()
    # Origin [0,0,0] at top of heavy forged split-ring (ring center at y = -0.036, R = 0.038 -> top grip at y = +0.004!)
    # Helical split-ring (1.35 turns so the split-key overlap is visibly authentic)
    n_sp = 34
    sp_pts = []
    for i in range(n_sp):
        u = i / float(n_sp - 1)
        th = math.radians(-30.0 + 450.0 * u)
        z_hel = -0.0038 + 0.0076 * u
        sp_pts.append([0.038 * math.cos(th), -0.034 + 0.038 * math.sin(th), z_hel])
    sweep_curve(m, sp_pts, 0.0052, 0.0046, uv_forged, n_sides=8, cap0=True, cap1=True)

    # Top rawhide grip-collar right at [0, 0, 0] where the caravaneer's fist clenches the split-ring
    for x_wr in (-0.012, 0.0, 0.012):
        add_torus_ring(m, [x_wr, 0.002, 0.0], 0.0068, 0.0022, 0.0034, uv_leather, axis='x', n_seg=12, n_sides=6)

    # 7 stamped hexagonal Boatmurder BF-01 red-primer & oiled-iron hull-rivet safe-conduct tallies
    # Bundle center sits at y = -0.070 m (+0.07 m below [0,0,0]); overall envelope: 0.16 (X) x 0.18 (Y) x 0.04 (Z) m!
    fan_specs = [
        (-40.0, -0.012, 10.0, True),
        (-27.0,  0.009, -8.0, False),
        (-13.5, -0.007,  6.0, True),
        (  0.0,  0.012, -4.0, True),
        ( 13.5, -0.008,  7.0, False),
        ( 27.0,  0.008, -9.0, True),
        ( 40.0, -0.011, 11.0, False),
    ]
    for k, (ang_deg, z_off, tw_y, is_primer) in enumerate(fan_specs):
        rad = math.radians(ang_deg)
        # Bottom arc of split-ring where jump-ring attaches
        att_x = 0.034 * math.sin(rad)
        att_y = -0.034 - 0.035 * math.cos(rad)
        # Jump ring
        R_jr = rot_z(ang_deg) @ rot_y(tw_y)
        jr_ctr = np.array([att_x * 1.10, att_y - 0.008, z_off * 0.45])
        m_jr = SculptMesh()
        add_torus_ring(m_jr, [0.0, 0.0, 0.0], 0.0105, 0.0022, 0.0022, uv_forged, axis='x', n_seg=12, n_sides=6)
        m_jr.transform(R_jr, jr_ctr)
        P_j, N_j, UV_j, T_j = m_jr.finalize()
        m.add_raw(P_j, N_j, UV_j, T_j)

        # Hexagonal hull-rivet tally suspended from jump-ring (bundle center around y ~ -0.07m, bottom ~ -0.170m)
        m_tl = SculptMesh()
        uv_f = PbrAtlas1024.UV_HERO_TOP if is_primer else PbrAtlas1024.UV_HERO_BOT
        uv_r = uv_primer_rim if is_primer else uv_forged
        add_hex_tally_plate(m_tl, [0.0, -0.048, 0.0], 0.027, 0.038, 0.0056, uv_f, uv_r)
        # Central hot-headed BF-01 hull rivet mushroom boss on both faces of the hex tally!
        add_lathe(m_tl, [0.0, -0.048, 0.0], 'z', [
            (-0.0068, 0.0040), (-0.0054, 0.0092), (-0.0028, 0.0102),
            (0.0028, 0.0102), (0.0054, 0.0092), (0.0068, 0.0040),
        ], uv_forged if is_primer else uv_brass, n_sides=10, cap0=True, cap1=True)
        # Top suspension eyelet collar
        add_torus_ring(m_tl, [0.0, -0.014, 0.0], 0.0055, 0.0018, 0.0032, uv_brass, axis='z', n_seg=10, n_sides=6)

        R_tl = rot_z(ang_deg * 0.88) @ rot_y(tw_y) @ rot_x((k % 3 - 1) * 3.5)
        m_tl.transform(R_tl, [att_x * 1.18, att_y - 0.012, z_off])
        P_t, N_t, UV_t, T_t = m_tl.finalize()
        m.add_raw(P_t, N_t, UV_t, T_t)

    scene = {'root_name': 'RivetTokenRing', 'root_mesh': m.finalize(), 'children': []}
    entry = prop_entry(
        'rivet_token_ring',
        'Boatmurder BF-01 Red-Primer & Oiled-Iron Hull-Rivet Safe-Conduct Tally Ring',
        'L', 'fist', 'northern_pass_caravaneers', 'Northern Rim Caravaneers', 'Northern Pass Trade Props',
        upright=[0, 1, 0],
    )
    return scene, atlas.encode_blobs(), entry


# ==============================================================================
# 2. salt_assay_scale — Folding Calamine-Brass Halite Assay Balance
#    (L, pinch, upright [0,1,0], 0.26 x 0.22 x 0.09 m, Slot_Sample_0 -> halite_assay_crystal)
# ==============================================================================
def build_02_salt_assay_scale():
    atlas = PbrAtlas1024()
    # Top Hero: Etched calamine-brass pan & Jamtokku Three-Wheels assay dial
    atlas.set_hero_base('historians/procrastinator-bronze-etched', tint=(1.18, 1.00, 0.56), contrast=1.16,
                        metallic=0.94, rough_bias=-0.30, repeat_y=1.0, repeat_x=1.0, half='top')
    im_pan = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    dp = ImageDraw.Draw(im_pan)
    cx, cy = 256, 256
    gold_hi = (250, 218, 118, 245)
    niello = (38, 28, 18, 230)
    dp.ellipse([36, 36, 476, 476], outline=gold_hi, width=10)
    dp.ellipse([58, 58, 454, 454], outline=niello, width=4)
    # Three interlocking Jamtokku assay standard rings in center of brass pan
    for ox, n_sp in ((-54, 8), (0, 7), (54, 13)):
        wx = cx + ox
        dp.ellipse([wx - 38, cy - 38, wx + 38, cy + 38], outline=gold_hi, width=6)
        for s_i in range(n_sp):
            a = 2.0 * math.pi * s_i / n_sp
            dp.line([(wx, cy), (wx + 34 * math.cos(a), cy + 34 * math.sin(a))], fill=gold_hi, width=2)
    atlas.overlay_hero_art(im_pan, met_val=0.95, rough_val=0.22, bump_strength=3.4, half='top')

    # Bottom Hero: Crystalline translucent rose-pink Serai/Catch halite cleavage facets
    atlas.set_hero_base('synth_halite_pink', tint=(1.04, 0.94, 0.98), contrast=1.15,
                        metallic=0.04, rough_bias=-0.22, repeat_y=1.5, repeat_x=1.5, half='bot')
    im_hal = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    dh = ImageDraw.Draw(im_hal)
    for rx0, ry0, rw, rh, col in (
        (36, 42, 190, 180, (252, 214, 224, 180)),
        (180, 140, 220, 210, (238, 146, 168, 195)),
        (90, 260, 180, 195, (255, 236, 240, 175)),
        (280, 56, 175, 165, (226, 118, 142, 185)),
    ):
        dh.rectangle([rx0, ry0, rx0 + rw, ry0 + rh], outline=(255, 245, 248, 235), fill=col, width=5)
    atlas.overlay_hero_art(im_hal, met_val=0.05, rough_val=0.14, bump_strength=3.8, half='bot')

    uv_brass = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.26, 1.04, 0.56), metallic=0.95, rough_bias=-0.36)
    uv_cord = atlas.set_slot(1, 'cloth.silk', tint=(0.86, 0.22, 0.18), contrast=1.15, rough_bias=-0.08)
    uv_stone = atlas.set_slot(2, 'metal.steel.hammered', tint=(0.30, 0.36, 0.34), metallic=0.12, rough_bias=0.06)
    uv_bronze_hinge = atlas.set_slot(3, 'metal.bronze', tint=(0.95, 0.72, 0.38), metallic=0.92, rough_bias=-0.24)

    m = SculptMesh()
    # Origin [0,0,0] at top suspension cord ring!
    # Total span: Z = [-0.130, +0.130] (0.26 m), Y = [-0.198, +0.022] (0.22 m), X = [-0.045, +0.045] (0.09 m)
    add_torus_ring(m, [0.0, 0.008, 0.0], 0.012, 0.0024, 0.0024, uv_brass, axis='x', n_seg=20, n_sides=8)
    sweep_curve(m, [[0.0, 0.0, 0.0], [0.0, -0.018, 0.0]], 0.0024, 0.0024, uv_cord, n_sides=8)

    # Central shear-fork (gallows) housing & vertical plumb-needle
    for sx in (-0.0055, 0.0055):
        add_oriented_box(m, [sx, -0.042, 0.0], [0.0024, 0.048, 0.011], uv_brass, subdiv=2)
    add_lathe(m, [0.0, -0.018, 0.0], 'y', [(0.0, 0.0065), (0.006, 0.0030)], uv_brass, n_sides=12, cap0=True, cap1=True)
    # Plumb needle & pivot axle at y = -0.062
    add_lathe(m, [0.0, -0.062, 0.0], 'y', [(0.0, 0.0026), (0.034, 0.0007)], uv_bronze_hinge, n_sides=8, cap1=True)
    add_lathe(m, [-0.009, -0.062, 0.0], 'x', [(0.0, 0.0036), (0.018, 0.0036)], uv_bronze_hinge, n_sides=10, cap0=True, cap1=True)

    # Folding calamine-brass balance beam along Z ([-0.108 .. +0.108]) with twin folding knuckle hinges at z = +-0.052!
    beam_pts = [
        [0.0, -0.066, -0.106],
        [0.0, -0.061, -0.054],
        [0.0, -0.062,  0.000],
        [0.0, -0.061,  0.054],
        [0.0, -0.066,  0.106],
    ]
    sweep_curve(m, beam_pts, [0.0030, 0.0042, 0.0056, 0.0042, 0.0030],
                [0.0036, 0.0052, 0.0072, 0.0052, 0.0036], uv_brass, n_sides=10)
    for sz in (-0.054, 0.054):
        # Folding hinge knuckles on each arm
        add_oriented_box(m, [0.0, -0.060, sz], [0.0095, 0.011, 0.013], uv_bronze_hinge, subdiv=2)
    for sz in (-0.106, 0.106):
        # Swan-neck beam-end hooks + suspension rings
        add_torus_ring(m, [0.0, -0.071, sz], 0.0055, 0.0016, 0.0016, uv_brass, axis='x', n_seg=14, n_sides=6)

    # Two Ø 0.08 m (r = 0.040 m, outer lip 0.042 m -> X span [-0.042, +0.042], Z span [-0.130, +0.130]) dished brass pans!
    # Note: center pans at z = -0.088 and z = +0.088 so outer pan edges sit at -0.088 - 0.042 = -0.130 and +0.088 + 0.042 = +0.130 (exact 0.26 m!)
    pan_zs = (-0.088, 0.088)
    y_pan = -0.184
    for p_idx, pz in enumerate(pan_zs):
        top_att = [0.0, -0.075, pz + (-0.016 if p_idx == 0 else 0.016)]
        # Re-anchor beam tips cleanly over pan centers at z = +-0.088 with decorative finials out to +-0.108
        for k_c in range(3):
            ca = math.radians(30.0 + 120.0 * k_c)
            rim_pt = [0.039 * math.cos(ca), y_pan + 0.006, pz + 0.039 * math.sin(ca)]
            sweep_curve(m, [top_att, rim_pt], 0.0013, 0.0013, uv_cord, n_sides=6)
        # Dished Ø 0.080 m brass pan (outer wall + inner bowl)
        add_lathe(m, [0.0, y_pan, pz], 'y', [
            (-0.012, 0.002),
            (-0.011, 0.022),
            (-0.004, 0.037),
            ( 0.005, 0.041),
            ( 0.007, 0.043),
            ( 0.006, 0.039),
            (-0.002, 0.034),
            (-0.009, 0.018),
            (-0.0095, 0.002),
        ], PbrAtlas1024.UV_HERO_TOP, n_sides=24, cap0=True, cap1=True)

    # Standard Jamtokku hexagonal greenstone/basalt assay weight seated in +Z pan (z = +0.088)
    add_lathe(m, [0.0, y_pan - 0.008, 0.088], 'y', [
        (0.000, 0.016),
        (0.002, 0.019),
        (0.018, 0.018),
        (0.021, 0.014),
        (0.022, 0.002),
    ], uv_stone, n_sides=8, cap0=True, cap1=True)
    # Brass stamp collar & lift knob on top of standard weight
    add_lathe(m, [0.0, y_pan + 0.014, 0.088], 'y', [
        (0.000, 0.009), (0.004, 0.004), (0.008, 0.0065), (0.011, 0.001),
    ], uv_brass, n_sides=12, cap1=True)

    # Detachable Slot_Sample_0 -> halite_assay_crystal seated in -Z pan (z = -0.088):
    # Stepped isometric cubic/rhombic pink halite crystal cluster!
    m_hal = SculptMesh()
    uv_hal = PbrAtlas1024.UV_HERO_BOT
    add_oriented_box(m_hal, [0.0, 0.013, 0.0], [0.026, 0.024, 0.026], uv_hal,
                     R=rot_y(22.0) @ rot_x(8.0) @ rot_z(-6.0), subdiv=2)
    add_oriented_box(m_hal, [0.009, 0.018, 0.006], [0.017, 0.020, 0.017], uv_hal,
                     R=rot_y(-31.0) @ rot_z(14.0), subdiv=2)
    add_oriented_box(m_hal, [-0.008, 0.010, -0.007], [0.016, 0.015, 0.016], uv_hal,
                     R=rot_y(48.0) @ rot_x(-12.0), subdiv=2)

    scene = {
        'root_name': 'SaltAssayScale',
        'root_mesh': m.finalize(),
        'children': [{
            'name': 'Slot_Sample_0',
            'mesh': m_hal.finalize(),
            'translation': [0.0, y_pan - 0.008, -0.088],
            'extras': {'slot': 'sample_0', 'prop_id': 'halite_assay_crystal'},
            'children': [],
        }],
    }
    entry = prop_entry(
        'salt_assay_scale',
        'Skywatch Folding Calamine-Brass Halite Assay Scale & Standard Jamtokku Weight',
        'L', 'pinch', 'northern_pass_caravaneers', 'Northern Rim Caravaneers', 'Northern Pass Trade Props',
        upright=[0, 1, 0],
        slots={'Slot_Sample_0': 'halite_assay_crystal'},
    )
    return scene, atlas.encode_blobs(), entry


# ==============================================================================
# 3. ardent_bronze_horn — Cast-Bronze Free-Clan MC-06 Convoy Signal & Fog Horn
#    (L, fist, 0.42 x 0.14 x 0.18 m, origin [0,0,0] at mid-curve leather-wrapped grip)
# ==============================================================================
def build_03_ardent_bronze_horn():
    atlas = PbrAtlas1024()
    # Hero: Cast tin-bronze embossed with verdigris Urnes clan-knotwork & alpine fir-chevron frieze!
    atlas.set_hero_base('highlands/frieze-teal-gold', tint=(1.04, 0.98, 0.84), contrast=1.20,
                        metallic=0.86, rough_bias=-0.22, repeat_y=2.0, repeat_x=1.5)
    im_horn = Image.new('RGBA', (512, 1024), (0, 0, 0, 0))
    im_h_met = Image.new('L', (512, 1024), 190)
    dh = ImageDraw.Draw(im_horn)
    dhm = ImageDraw.Draw(im_h_met)
    verdigris = (66, 152, 126, 228)
    tin_bronze = (232, 186, 96, 246)
    dark_patina = (38, 48, 42, 225)
    # Verdigris recess bands & raised Urnes serpentine figure-8 interlace near the flared bell (top of UV = bell end)
    dh.rectangle([0, 36, 512, 320], fill=verdigris)
    dhm.rectangle([0, 36, 512, 320], fill=75)
    for b_y in (36, 84, 276, 320, 680, 728):
        dh.line([(0, b_y), (512, b_y)], fill=tin_bronze, width=10)
        dhm.line([(0, b_y), (512, b_y)], fill=245, width=10)
    # Interlaced Urnes clan-knotwork loops along [96..264]
    pts_w1, pts_w2 = [], []
    for x in range(0, 516, 8):
        th = 2.0 * math.pi * (x / 128.0)
        pts_w1.append((x, 180 + 58 * math.sin(th)))
        pts_w2.append((x, 180 - 58 * math.sin(th + 0.55)))
    dh.line(pts_w1, fill=dark_patina, width=20)
    dh.line(pts_w1, fill=tin_bronze, width=12)
    dhm.line(pts_w1, fill=248, width=12)
    dh.line(pts_w2, fill=dark_patina, width=18)
    dh.line(pts_w2, fill=tin_bronze, width=10)
    dhm.line(pts_w2, fill=248, width=10)
    # Alpine fir-chevron runes along lower bronze ferrule
    for xc in range(32, 500, 64):
        dh.polygon([(xc, 688), (xc + 22, 704), (xc, 720), (xc - 22, 704)], fill=tin_bronze, outline=dark_patina)
        dhm.polygon([(xc, 688), (xc + 22, 704), (xc, 720), (xc - 22, 704)], fill=245)
    atlas.overlay_hero_art(im_horn, met_pil=im_h_met, rough_val=0.30, bump_strength=4.2)

    uv_leather = atlas.set_slot(0, 'leather.cuir_bouilli', tint=(0.62, 0.36, 0.22), contrast=1.18, rough_bias=-0.06)
    uv_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.24, 1.00, 0.52), metallic=0.95, rough_bias=-0.34)
    uv_verdigris = atlas.set_slot(2, 'metal.bronze.verdigris', tint=(0.95, 1.06, 0.96), metallic=0.52, rough_bias=-0.04)
    uv_bore = atlas.set_slot(3, 'metal.steel.hammered', tint=(0.22, 0.18, 0.14), metallic=0.55, rough_bias=0.12)
    uv_falu = atlas.set_slot(4, 'free-clans/falu-fir-check', tint=(1.04, 0.92, 0.86), contrast=1.15)

    m = SculptMesh()
    # Curved 0.42 m horn centerline:
    # - Mouthpiece at y = -0.194, z = +0.062
    # - Mid-curve leather-wrapped grip centered right at [0, 0, 0]!
    # - Flared Ø 0.132 m Urnes bell at y = +0.168, z = +0.068 (outer rim reaches y = +0.218, z = +0.118, x = +-0.068 -> 0.42 x 0.14 x 0.18 m!)
    M_st = 32
    us = np.linspace(0.0, 1.0, M_st)
    cl = []
    r_out = []
    for u in us:
        yy = -0.194 + 0.362 * u
        zz = 0.074 * ((2.0 * u - 1.0) ** 2) - 0.004
        cl.append([0.0, yy, zz])
        # Exponential acoustic horn flare from 9 mm mouthpiece to 65 mm (Ø 0.130 m) bell
        rr = 0.0088 + 0.011 * u + 0.045 * (u ** 3.6)
        r_out.append(rr)
    cl = np.array(cl)
    r_out = np.array(r_out)

    # Outer bronze horn body (capped at mouthpiece, open at bell so recessed dark bore shows!)
    sweep_curve(m, cl, r_out, r_out * 0.96, PbrAtlas1024.UV_HERO, n_sides=22, cap0=True, cap1=False,
                flute_amp=0.035, flute_freq=8)

    # Sculpted rolled verdigris-and-bronze bell lip + recessed inner acoustic throat
    bell_c = cl[-1]
    bell_tan = cl[-1] - cl[-2]
    bell_tan /= np.linalg.norm(bell_tan)
    yaw_b = math.degrees(math.atan2(bell_tan[2], bell_tan[1]))
    m_bell = SculptMesh()
    add_lathe(m_bell, [0.0, 0.0, 0.0], 'y', [
        (-0.004, 0.063),
        ( 0.004, 0.068),
        ( 0.010, 0.067),
        ( 0.009, 0.059),
        (-0.048, 0.026),
        (-0.052, 0.002),
    ], uv_bore, n_sides=22, cap1=True)
    add_torus_ring(m_bell, [0.0, 0.006, 0.0], 0.065, 0.0048, 0.0055, uv_brass, axis='y', n_seg=24, n_sides=8)
    m_bell.transform(rot_x(yaw_b), bell_c)
    Pb, Nb, UVb, Tb = m_bell.finalize()
    m.add_raw(Pb, Nb, UVb, Tb)

    # Turned bronze mouthpiece cup at u = 0
    mp_tan = cl[1] - cl[0]
    mp_tan /= np.linalg.norm(mp_tan)
    mp_ang = math.degrees(math.atan2(mp_tan[2], mp_tan[1]))
    m_mp = SculptMesh()
    add_lathe(m_mp, [0.0, 0.0, 0.0], 'y', [
        (-0.010, 0.0125), (-0.006, 0.0135), (0.002, 0.0095), (0.014, 0.0105),
    ], uv_brass, n_sides=16, cap0=True, cap1=True)
    m_mp.transform(rot_x(mp_ang), cl[0])
    Pm, Nm, UVm, Tm = m_mp.finalize()
    m.add_raw(Pm, Nm, UVm, Tm)

    # Mid-curve stitched dark leather grip sleeve centered at [0, 0, 0] (u = 0.36 .. 0.64) + twin cast-brass sling rings!
    i0, i1 = int(0.35 * (M_st - 1)), int(0.65 * (M_st - 1))
    sweep_curve(m, cl[i0:i1 + 1], r_out[i0:i1 + 1] + 0.0028, r_out[i0:i1 + 1] * 0.96 + 0.0028,
                uv_leather, n_sides=18, cap0=True, cap1=True, flute_amp=0.02, flute_freq=6)

    for idx_fer in (i0, (i0 + i1) // 2, i1):
        pt_f = cl[idx_fer]
        rf = float(r_out[idx_fer]) + 0.0044
        add_torus_ring(m, pt_f, rf, 0.0028, 0.0042, uv_brass, axis='y', n_seg=18, n_sides=8)

    # Twin brass baldric sling rings on the concave (-Z) spine & woven Falu-check wool pennant cord loop
    for idx_sr in (i0 + 1, i1 - 1):
        pt_s = cl[idx_sr] + np.array([0.0, 0.0, -(float(r_out[idx_sr]) + 0.009)])
        add_torus_ring(m, pt_s, 0.0105, 0.0024, 0.0024, uv_brass, axis='x', n_seg=16, n_sides=7)
    s_a = cl[i0 + 1] + np.array([0.0, 0.0, -(float(r_out[i0 + 1]) + 0.017)])
    s_b = cl[i1 - 1] + np.array([0.0, 0.0, -(float(r_out[i1 - 1]) + 0.017)])
    s_mid = 0.5 * (s_a + s_b) + np.array([0.0, -0.006, -0.032])
    sweep_curve(m, [s_a, 0.5 * (s_a + s_mid) + [0, 0, -0.008], s_mid, 0.5 * (s_b + s_mid) + [0, 0, -0.008], s_b],
                0.0042, 0.0026, uv_falu, n_sides=8, cap0=True, cap1=True)
    # Verdigris raised collar band halfway up the bell
    idx_v = int(0.80 * (M_st - 1))
    add_torus_ring(m, cl[idx_v], float(r_out[idx_v]) + 0.0036, 0.0032, 0.0055, uv_verdigris, axis='y', n_seg=20, n_sides=8)

    scene = {'root_name': 'ArdentBronzeHorn', 'root_mesh': m.finalize(), 'children': []}
    entry = prop_entry(
        'ardent_bronze_horn',
        'Ardent Free-Clan Cast-Bronze Convoy Signal & Fog Horn (Verdigris Urnes Bell)',
        'L', 'fist', 'northern_pass_caravaneers', 'Northern Rim Caravaneers', 'Northern Pass Trade Props',
    )
    return scene, atlas.encode_blobs(), entry


# ==============================================================================
# 4. cairn_truce_clapper — Carved Cedar & Inlaid White Truce-Quartz Split Clapper
#    (R, fist, 0.30 x 0.08 x 0.06 m, origin [0,0,0] at 0.09 m from handle butt)
# ==============================================================================
def build_04_cairn_truce_clapper():
    atlas = PbrAtlas1024()
    # Hero: Carved aromatic red-cedar clapper face inlaid with milk-white truce-quartz lozenges & shaft-tracery border!
    atlas.set_hero_base('wood.kundal.abysslac', tint=(1.08, 0.68, 0.44), contrast=1.18,
                        rough_bias=-0.06, repeat_y=2.2, repeat_x=1.2)
    im_cl = Image.new('RGBA', (512, 1024), (0, 0, 0, 0))
    im_c_rgh = Image.new('L', (512, 1024), 135)
    im_c_met = Image.new('L', (512, 1024), 8)
    dc = ImageDraw.Draw(im_cl)
    dcr = ImageDraw.Draw(im_c_rgh)
    dcm = ImageDraw.Draw(im_c_met)

    # Blend subtle jimjam/shaft-tracery carved lattice along outer borders
    tr_alb, _, _ = load_pbr_source('jimjam/shaft-tracery', 256)
    tr_lum = tr_alb.mean(axis=2)
    quartz_w = (246, 248, 252, 250)
    quartz_vein = (212, 224, 234, 245)
    brass_inlay = (232, 192, 98, 245)
    carve_dark = (58, 30, 16, 220)

    dc.rectangle([24, 28, 488, 996], outline=brass_inlay, width=10)
    dcm.rectangle([24, 28, 488, 996], outline=235, width=10)
    dc.rectangle([42, 46, 470, 978], outline=carve_dark, width=6)

    # Three stepped Silent-Moot truce-cairn quartz inlays down the resonant cedar paddle face
    for cy_q, r_q in ((230, 118), (512, 138), (794, 118)):
        loz = [(256, cy_q - r_q), (256 + int(r_q * 0.78), cy_q), (256, cy_q + r_q), (256 - int(r_q * 0.78), cy_q)]
        loz_in = [(256, cy_q - int(r_q * 0.68)), (256 + int(r_q * 0.52), cy_q),
                  (256, cy_q + int(r_q * 0.68)), (256 - int(r_q * 0.52), cy_q)]
        dc.polygon(loz, fill=quartz_w, outline=brass_inlay, width=7)
        dc.polygon(loz_in, fill=quartz_vein, outline=quartz_w, width=4)
        dcr.polygon(loz, fill=48)
        dcm.polygon(loz, outline=230, width=7)
        # Central stacked 3-stone cairn truce emblem inside middle quartz lozenge
        if cy_q == 512:
            for sy_off, hw_c, hh_c in ((34, 42, 16), (4, 30, 14), (-22, 18, 12)):
                dc.rounded_rectangle([256 - hw_c, cy_q + sy_off - hh_c, 256 + hw_c, cy_q + sy_off + hh_c],
                                     radius=8, fill=(76, 86, 94, 235), outline=brass_inlay, width=3)
    # Stamp carved shaft-tracery notches along left/right cedar rails
    for y_t in range(72, 952, 48):
        v_s = float(tr_lum[(y_t // 2) % 256, 64])
        col_n = quartz_w if v_s > 0.52 else brass_inlay
        dc.rectangle([58, y_t, 88, y_t + 22], fill=col_n, outline=carve_dark, width=2)
        dc.rectangle([424, y_t, 454, y_t + 22], fill=col_n, outline=carve_dark, width=2)
    atlas.overlay_hero_art(im_cl, met_pil=im_c_met, rough_pil=im_c_rgh, bump_strength=3.8)

    uv_cedar = atlas.set_slot(0, 'wood.kundal.abysslac', tint=(1.12, 0.70, 0.46), contrast=1.18, rough_bias=-0.06)
    uv_quartz = atlas.set_slot(1, 'synth_quartz_white', tint=(1.02, 1.02, 1.04), metallic=0.04, rough_bias=-0.20)
    uv_brass = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.22, 1.00, 0.54), metallic=0.94, rough_bias=-0.34)
    uv_rawhide = atlas.set_slot(3, 'leather.buckskin', tint=(0.78, 0.56, 0.36), rough_bias=0.02)
    uv_tracery = atlas.set_slot(4, 'jimjam/shaft-tracery', tint=(0.94, 0.78, 0.58), contrast=1.24)

    m = SculptMesh()
    # RightHand fist: Y = [-0.090 .. +0.210] (0.30 m total, [0,0,0] is 0.09 m from handle butt!),
    # X = [-0.039 .. +0.039] (0.08 m paddle width), Z = [-0.029 .. +0.029] (0.06 m split-clapper depth)!
    # 1. Turned cedar handle & quartz-inlaid butt pommel (y = -0.090 .. +0.038)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.090, 0.003),
        (-0.087, 0.020),
        (-0.076, 0.022),
        (-0.066, 0.0155),
        (-0.025, 0.0145, 1.0),
        ( 0.018, 0.0155, 1.0),
        ( 0.034, 0.0195),
        ( 0.044, 0.0220),
    ], uv_cedar, n_sides=18, cap0=True, cap1=True, flute_amp=0.03, flute_freq=8)

    # Inlaid white truce-quartz butt-cap cabochon & rawhide whipping collar above fist
    add_lathe(m, [0.0, -0.090, 0.0], 'y', [
        (-0.002, 0.002), (0.000, 0.013), (0.004, 0.014),
    ], uv_quartz, n_sides=14, cap0=True)
    for y_bd in (0.028, 0.035, 0.042):
        add_torus_ring(m, [0.0, y_bd, 0.0], 0.0205, 0.0024, 0.0030, uv_rawhide, axis='y', n_seg=18, n_sides=7)
    add_torus_ring(m, [0.0, 0.048, 0.0], 0.0225, 0.0026, 0.0036, uv_brass, axis='y', n_seg=18, n_sides=8)

    # Carved fork yoke splitting into twin resonant cedar-and-quartz clapper tongues (y = +0.044 .. +0.210)
    add_oriented_box(m, [0.0, 0.054, 0.0], [0.056, 0.020, 0.038], uv_tracery, subdiv=2)

    for sgn in (-1.0, 1.0):
        # Each resonant split tongue splays gently along +-Z so a crisp acoustic air-slot runs right down the middle!
        M_t = 12
        ys_t = np.linspace(0.056, 0.210, M_t)
        rings_t = []
        for i, yy in enumerate(ys_t):
            u = i / float(M_t - 1)
            # Rounded paddle profile: widens to +-0.0385 m (0.077 m wide), tapers cleanly at tip
            wx = 0.028 + 0.0105 * math.sin(math.pi * (u ** 0.78))
            if u > 0.86:
                wx *= max(0.32, math.cos(0.5 * math.pi * (u - 0.86) / 0.14))
            tz = 0.0058 * (1.0 - 0.22 * u)
            zc = sgn * (0.0115 + 0.0095 * (u ** 0.85))
            # 12-point rounded-bevel cross section around X-Z
            prof = [
                (-wx, zc - tz * 0.55), (-wx * 0.86, zc - tz), (0.0, zc - tz * 1.04),
                (wx * 0.86, zc - tz), (wx, zc - tz * 0.55), (wx, zc + tz * 0.55),
                (wx * 0.86, zc + tz), (0.0, zc + tz * 1.04), (-wx * 0.86, zc + tz),
                (-wx, zc + tz * 0.55),
            ]
            rings_t.append([[px, yy, pz] for (px, pz) in prof])
        add_loft(m, np.array(rings_t), PbrAtlas1024.UV_HERO, cap0=True, cap1=True)

        # Raised white truce-quartz geometric lozenge inlays & brass rivet bosses on outer (+-Z) face of each tongue!
        for y_q, sx_q, sy_q in ((0.096, 0.018, 0.020), (0.140, 0.023, 0.025), (0.180, 0.017, 0.019)):
            u_q = (y_q - 0.056) / (0.210 - 0.056)
            z_outer = sgn * (0.0115 + 0.0095 * (u_q ** 0.85) + 0.0062)
            add_oriented_box(m, [0.0, y_q, z_outer], [sx_q, sy_q, 0.0038], uv_quartz,
                             R=rot_z(45.0) @ rot_x(sgn * 3.5), subdiv=2)
            add_lathe(m, [0.0, y_q, z_outer + sgn * 0.0018], 'z', [
                (-0.0015, 0.0038), (0.0015, 0.0038),
            ], uv_brass, n_sides=10, cap0=True, cap1=True)

    scene = {'root_name': 'CairnTruceClapper', 'root_mesh': m.finalize(), 'children': []}
    entry = prop_entry(
        'cairn_truce_clapper',
        'NW Silent-Moot Carved Cedar & Inlaid White Truce-Quartz Split Clapper',
        'R', 'fist', 'northern_pass_caravaneers', 'Northern Rim Caravaneers', 'Northern Pass Trade Props',
    )
    return scene, atlas.encode_blobs(), entry


# ==============================================================================
# Read-Back Verifier & PBR Preview Rasterizer (Reusable by Verification Sheet)
# ==============================================================================
def verify_written_glb(glb_path, entry):
    assert os.path.isfile(glb_path), f"Missing GLB: {glb_path}"
    fsize = os.path.getsize(glb_path)
    assert fsize > 4096, f"{glb_path}: size {fsize} <= 4096 bytes!"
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

    return fsize, tot_tris


def view_matrix_for_prop(entry, secondary=False):
    pid = entry['id']
    if pid == 'rivet_token_ring':
        return (rot_x(18) @ rot_y(36)) if secondary else (rot_x(12) @ rot_y(-22))
    if pid == 'salt_assay_scale':
        # Beam along Z -> rotate Y ~90 deg so full 2-pan beam faces camera!
        return (rot_x(24) @ rot_y(118)) if secondary else (rot_x(16) @ rot_y(68))
    if pid == 'ardent_bronze_horn':
        return (rot_z(18) @ rot_x(18) @ rot_y(115)) if secondary else (rot_z(-16) @ rot_x(16) @ rot_y(-68))
    return (rot_z(-24) @ rot_x(24) @ rot_y(42)) if secondary else (rot_z(-28) @ rot_x(22) @ rot_y(-28))


def rasterize_pbr_rgba(scene_spec, tex_blobs, R_view, out_size=240, hidden_names=None, ref_bounds=None):
    P, N, UV, T = flatten_scene_meshes(scene_spec, hidden_names=hidden_names)
    if len(T) == 0:
        return Image.new('RGBA', (out_size, out_size), (0, 0, 0, 0))
    SS = int(out_size * 1.6)
    P_v = P @ R_view.T
    N_v = N @ R_view.T

    lo, hi = ref_bounds if ref_bounds is not None else (P_v.min(0), P_v.max(0))
    P_v = P_v - 0.5 * (lo + hi)
    span = max(1e-4, max(hi[0] - lo[0], hi[1] - lo[1]))
    scale = (SS * 0.84) / span
    sx = P_v[:, 0] * scale + SS * 0.5
    sy = -P_v[:, 1] * scale + SS * 0.5
    sz = P_v[:, 2] * scale

    tex_arr = np.asarray(tex_blobs['base_pil'].convert('RGB'), dtype=np.float32)
    mr_arr = np.asarray(tex_blobs['mr_pil'].convert('RGB'), dtype=np.float32) / 255.0
    nrm_arr = np.asarray(tex_blobs['nrm_pil'].convert('RGB'), dtype=np.float32) / 255.0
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
        ix0, ix1 = max(0, int(min(x0, x1, x2))), min(SS - 1, int(max(x0, x1, x2)) + 1)
        iy0, iy1 = max(0, int(min(y0, y1, y2))), min(SS - 1, int(max(y0, y1, y2)) + 1)
        if ix0 > ix1 or iy0 > iy1:
            continue
        denom = (y1 - y2) * (x0 - x2) + (x2 - x1) * (y0 - y2)
        if abs(denom) < 1e-5:
            continue
        inv_d = 1.0 / denom
        py, px = np.mgrid[iy0:iy1 + 1, ix0:ix1 + 1]
        px, py = px + 0.5, py + 0.5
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
        nx, ny = nx + 0.30 * nm_s[:, 0], ny + 0.30 * nm_s[:, 1]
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
        c_slice = img_buf[iy0:iy1 + 1, ix0:ix1 + 1]
        c_slice[hit, :3] = np.clip(lit, 0.0, 255.0).astype(np.uint8)
        c_slice[hit, 3] = 255

    return Image.fromarray(img_buf, 'RGBA').resize((out_size, out_size), Image.LANCZOS)


BUILDERS = [
    build_01_rivet_token_ring,
    build_02_salt_assay_scale,
    build_03_ardent_bronze_horn,
    build_04_cairn_truce_clapper,
]


def build_all_props():
    os.makedirs(OUT_PROPS, exist_ok=True)
    os.makedirs(os.path.dirname(OUT_MANIFEST), exist_ok=True)

    known_existing = set()
    props_json_path = os.path.join(HERE, 'data', 'props.json')
    if os.path.isfile(props_json_path):
        for p in json.load(open(props_json_path, encoding='utf-8')).get('props', []):
            known_existing.add(p['id'])

    manifest_props = []
    built_records = []
    for idx, build_fn in enumerate(BUILDERS, 1):
        scene_spec, blobs, entry = build_fn()
        pid = entry['id']
        assert pid not in known_existing, f"COLLISION with existing prop ID in data/props.json: {pid}"

        P_all, _, _, T_all = flatten_scene_meshes(scene_spec)
        n_tris = len(T_all)
        assert 400 <= n_tris <= 6000, f"{pid}: triangle count {n_tris} outside [400, 6000]!"

        glb_path = os.path.join(OUT_PROPS, f"{pid}.glb")
        write_bespoke_prop_glb(glb_path, pid, scene_spec, blobs)
        fsize, v_tris = verify_written_glb(glb_path, entry)
        assert v_tris == n_tris

        lo = P_all.min(0).round(3).tolist()
        hi = P_all.max(0).round(3).tolist()
        dims = (P_all.max(0) - P_all.min(0)).round(3).tolist()
        print(f"  {idx:02d}. {pid:24s} | {entry['hand']} | {entry['grip']:5s} | {n_tris:4d} tris | {fsize // 1024:3d} KB | dims={dims} | {lo}..{hi}")

        manifest_props.append(entry)
        built_records.append({
            'entry': entry,
            'scene': scene_spec,
            'blobs': blobs,
            'tris': n_tris,
            'bytes': fsize,
        })

    manifest_data = {
        'culture': 'northern_pass_caravaneers',
        'props': manifest_props,
    }
    with open(OUT_MANIFEST, 'w', encoding='utf-8', newline='\n') as f:
        json.dump(manifest_data, f, indent=2)
    print(f"[northern_caravaneer_props] Wrote {OUT_MANIFEST} ({len(manifest_props)} 1K PBR props)")
    return built_records


def main():
    ap = argparse.ArgumentParser()
    ap.parse_args()
    build_all_props()


if __name__ == '__main__':
    main()
