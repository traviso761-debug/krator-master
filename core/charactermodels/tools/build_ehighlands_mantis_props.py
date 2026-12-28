#!/usr/bin/env python3
"""Build all 18 Eastern Highlands (Guari of Tiguantin & Hill Talei) + Mantis / Catch-Bowl Stage B3
1K PBR Hand Props.

Outputs & syncs:
  1. core/charactermodels/pieces/props/<id>.glb  (18 x 1K glTF 2.0 PBR: baseColor + metallicRoughness + normal)
  2. godot/data/characters/pieces/props/<id>.glb (exact copy for KCharFigure in Godot)
  3. godot/data/characters/props.json AND core/charactermodels/data/props.json (additive/idempotent upsert)
  4. core/charactermodels/tools/garments/cultures/ehighlands_mantis_props_manifest.json

Props (18):
  Guari of Tiguantin (8):
    01. guari_mace_club          (R, mace)
    02. guari_round_shield       (L, shield, low_turn: 90)
    03. guari_double_dark_goblet (R, cup, upright: [0,1,0], Sip_0..Sip_2)
    04. guari_wormwick_flask     (L, cup, upright: [0,1,0])
    05. guari_khipu              (L, tool, upright: [0,1,0])
    06. guari_foot_plough        (R, hoe, two-hand support)
    07. guari_drop_spindle       (R, tool, upright: [0,1,0])
    08. guari_smelting_blowpipe  (R, tool, two-hand support)
  Hill Talei / Ausari (7):
    09. htalei_seer_lituus       (R, mace)
    10. htalei_bronze_liver      (L, tool, flat, upright: [1,0,0])
    11. htalei_txalaparta_baton  (R, mace)
    12. htalei_shepherd_crook    (R, spear, two-hand support)
    13. htalei_sling             (R, tool, hang: [0,0,1])
    14. htalei_shears            (R, tool)
    15. htalei_pelota_ball       (R, tool, wide)
  Mantis, Resinmonger Estates & Stage B3 (3):
    16. mn_mingaf_scoring_knife  (R, dagger)
    17. mn_resin_tapper_basket   (L, bucket, hang: [0,0,1])
    18. ds_dung_fuel_basket      (L, bucket, hang: [0,0,1])
"""
import argparse
import io
import json
import math
import os
import shutil
import sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
REPO_ROOT = os.path.dirname(os.path.dirname(HERE))
MAT_ROOT = os.path.join(os.path.dirname(HERE), 'materials')
LIB_DIR = os.path.join(MAT_ROOT, 'library')
PAT_DIR = os.path.join(MAT_ROOT, 'patterns')
OUT_PROPS = os.path.join(HERE, 'pieces', 'props')
GODOT_PROPS = os.path.join(REPO_ROOT, 'godot', 'data', 'characters', 'pieces', 'props')
CORE_PROPS_JSON = os.path.join(HERE, 'data', 'props.json')
GODOT_PROPS_JSON = os.path.join(REPO_ROOT, 'godot', 'data', 'characters', 'props.json')
SRC_TAG = 'procedural_pbr_ehighlands_mantis_props'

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
    if 'kaolin' in f_low or 'alabaster' in f_low or 'marble' in f_low:
        base = np.array([0.93, 0.91, 0.87], dtype=np.float32)
        rgh = np.clip(0.28 + 0.10 * grain, 0.10, 0.55)
    elif 'turquoise' in f_low or 'amazonite' in f_low:
        base = np.array([0.18, 0.66, 0.62], dtype=np.float32)
        rgh = np.clip(0.22 + 0.08 * grain, 0.08, 0.44)
    elif 'copper' in f_low:
        base = np.array([0.82, 0.44, 0.27], dtype=np.float32)
        rgh = np.clip(0.28 + 0.10 * grain, 0.10, 0.56)
    elif 'bronze' in f_low or 'brass' in f_low or 'gold' in f_low:
        base = np.array([0.82, 0.64, 0.28], dtype=np.float32)
        rgh = np.clip(0.26 + 0.10 * grain, 0.10, 0.54)
    elif 'iron' in f_low or 'steel' in f_low or 'basalt' in f_low:
        base = np.array([0.42, 0.44, 0.47], dtype=np.float32)
        rgh = np.clip(0.40 + 0.12 * grain, 0.14, 0.78)
    elif 'wood' in f_low or 'cane' in f_low or 'bamboo' in f_low or 'ash' in f_low:
        base = np.array([0.48, 0.30, 0.17], dtype=np.float32)
        rgh = np.clip(0.58 - 0.10 * grain, 0.24, 0.84)
    elif 'leather' in f_low or 'buckskin' in f_low or 'gourd' in f_low:
        base = np.array([0.44, 0.25, 0.14], dtype=np.float32)
        rgh = np.clip(0.54 + 0.10 * grain, 0.22, 0.82)
    elif 'wool' in f_low or 'fleece' in f_low or 'cotton' in f_low:
        base = np.array([0.88, 0.84, 0.76], dtype=np.float32)
        rgh = np.clip(0.82 + 0.08 * grain, 0.62, 0.95)
    else:
        base = np.array([0.74, 0.62, 0.42], dtype=np.float32)
        rgh = np.clip(0.68 + 0.10 * grain, 0.35, 0.92)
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
    """1024x1024 Albedo/Normal + 512x512 ORM glTF 2.0 PBR texture atlas."""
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
        mr_pil = Image.fromarray(mr_arr, 'RGB').resize((512, 512), Image.LANCZOS)
        nrm_pil = Image.fromarray(np.clip(self.nrm * 255.0, 0, 255).astype(np.uint8), 'RGB')

        def jpg_bytes(im, q=93):
            b = io.BytesIO()
            im.save(b, 'JPEG', quality=q, subsampling=0, optimize=True)
            return b.getvalue()

        return {
            'base': jpg_bytes(base_pil, 94),
            'mr': jpg_bytes(mr_pil, 92),
            'nrm': jpg_bytes(nrm_pil, 93),
            'mime': 'image/jpeg',
            'metallicFactor': 1.0,
            'roughnessFactor': 1.0,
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
                   n_seg=24, n_sides=8, arc_deg=360.0, start_deg=0.0):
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
              flute_amp=0.0, flute_freq=12, flip=False, phase=0.0, rx_scale=1.0):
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
            rings[i, k] = c_i + u_v * (rr * math.cos(a)) + v_v * (rr * rx_scale * math.sin(a))
    add_loft(mesh, rings, uv_rect, cap0=cap0, cap1=cap1, flip=flip)


def add_polar_disc(mesh, center_xyz, axis, r_outer, uv_rect, n_seg=32, n_rad=4, camber=0.0, flip_normal=False,
                   u_sign=1.0, v_sign=1.0):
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
            UV.append([uc + du * rf * ca * u_sign, vc + dv * rf * sa * v_sign])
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
                T.extend([[b0 + k, b1 + kn, b1 + k], [b0 + k, b0 + kn, b1 + kn]])
            else:
                T.extend([[b0 + k, b1 + k, b1 + kn], [b0 + k, b1 + kn, b0 + kn]])
    T = np.array(T, dtype=np.int64)
    fn0 = np.cross(P[T[0, 1]] - P[T[0, 0]], P[T[0, 2]] - P[T[0, 0]])
    want = -n_dir if flip_normal else n_dir
    if np.dot(fn0, want) < 0:
        T = T[:, [0, 2, 1]]
    mesh.add_raw(P, compute_smooth_normals(P, T), UV, T)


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
        p0, du_v, dv_v = np.asarray(p0, float), np.asarray(du_v, float), np.asarray(dv_v, float)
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
                b, cc, d = a + 1, a + stride + 1, a + stride
                T.extend([[a, b, cc], [a, cc, d]])
    mesh.add_raw(P, N, UV, T)


def add_blade_loft(mesh, spine_yz, edge_yz, thick_x, uv_rect, fuller=0.18, diamond_sharp=0.06):
    sp = np.asarray(spine_yz, dtype=float)
    ed = np.asarray(edge_yz, dtype=float)
    M = len(sp)
    th = np.broadcast_to(np.asarray(thick_x, dtype=float), (M,))
    rings = np.zeros((M, 10, 3), dtype=float)
    for i in range(M):
        zs, ys = sp[i]
        ze, ye = ed[i]
        dz, dy = ze - zs, ye - ys
        hx = 0.5 * th[i]
        prof = [
            (1.00, 0.00),
            (0.76, 0.72),
            (0.54, 1.00 - fuller),
            (0.32, 0.96),
            (0.08, 0.85 * (1.0 - diamond_sharp)),
            (0.00, 0.65 * (1.0 - 2.0 * diamond_sharp) if diamond_sharp < 0.3 else 0.0),
            (0.08, -0.85 * (1.0 - diamond_sharp)),
            (0.32, -0.96),
            (0.54, -(1.00 - fuller)),
            (0.76, -0.72),
        ]
        for k, (tf, xf) in enumerate(prof):
            rings[i, k] = [hx * xf, ys + tf * dy, zs + tf * dz]
    add_loft(mesh, rings, uv_rect, cap0=True, cap1=True)


def single_node_scene(pid, mesh_obj):
    return {'root_name': pid, 'root_mesh': mesh_obj.finalize(), 'children': []}


def flatten_scene_meshes(scene_spec):
    Ps, Ns, UVs, Ts = [], [], [], []
    v_off = [0]

    def visit(mesh_tup, tr_parent, children):
        if mesh_tup is not None:
            Pm, Nm, UVm, Tm = mesh_tup
            Ps.append(Pm + tr_parent)
            Ns.append(Nm)
            UVs.append(UVm)
            Ts.append(Tm + v_off[0])
            v_off[0] += len(Pm)
        for ch in (children or ()):
            c_tr = np.asarray(ch.get('translation', [0.0, 0.0, 0.0]), dtype=float)
            visit(ch.get('mesh'), tr_parent + c_tr, ch.get('children', []))

    visit(scene_spec.get('root_mesh'), np.zeros(3, dtype=float), scene_spec.get('children', []))
    return np.vstack(Ps), np.vstack(Ns), np.vstack(UVs), np.vstack(Ts)


def write_bespoke_prop_glb(path, pid, scene_spec, tex_blobs):
    g = glbio.GlbWriter()
    g.j['asset']['generator'] = 'core/charactermodels/tools/build_ehighlands_mantis_props.py'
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
        'name': label,
    }
    e.update(kw)
    return e


def _draw_moche_owl_face(draw, cx, cy, rad, gold_col=(244, 198, 86, 250), crim_col=(178, 34, 34, 245),
                         turq_col=(42, 186, 174, 245), dark_col=(26, 20, 18, 245)):
    """Fine-line Moche fanged owl-warrior face (crescent brow, round owl eyes, hooked beak, crossed fangs)."""
    # Radiating owl-feather disc
    for k in range(16):
        ang = 2.0 * math.pi * k / 16.0
        x1, y1 = cx + rad * 0.58 * math.cos(ang), cy + rad * 0.58 * math.sin(ang)
        x2, y2 = cx + rad * 0.96 * math.cos(ang), cy + rad * 0.96 * math.sin(ang)
        draw.line([(x1, y1), (x2, y2)], fill=crim_col if k % 2 == 0 else gold_col, width=max(3, int(rad * 0.07)))
    draw.ellipse([cx - rad * 0.62, cy - rad * 0.58, cx + rad * 0.62, cy + rad * 0.62], fill=gold_col, outline=dark_col, width=4)
    # Owl ear-tuft crescents at top (-y in image)
    draw.polygon([(cx - rad * 0.55, cy - rad * 0.35), (cx - rad * 0.78, cy - rad * 0.78), (cx - rad * 0.18, cy - rad * 0.52)],
                 fill=gold_col, outline=dark_col)
    draw.polygon([(cx + rad * 0.55, cy - rad * 0.35), (cx + rad * 0.78, cy - rad * 0.78), (cx + rad * 0.18, cy - rad * 0.52)],
                 fill=gold_col, outline=dark_col)
    # Huge concentric turquoise-inlaid owl eyes
    for sx in (-1, 1):
        ex, ey = cx + sx * rad * 0.26, cy - rad * 0.10
        er = rad * 0.20
        draw.ellipse([ex - er, ey - er, ex + er, ey + er], fill=turq_col, outline=dark_col, width=4)
        draw.ellipse([ex - er * 0.45, ey - er * 0.45, ex + er * 0.45, ey + er * 0.45], fill=dark_col)
    # Hooked owl beak
    draw.polygon([(cx - rad * 0.11, cy - rad * 0.04), (cx + rad * 0.11, cy - rad * 0.04), (cx, cy + rad * 0.22)],
                 fill=crim_col, outline=dark_col)
    # Moche fanged mouth (snarling grimace + interlocking white fangs)
    mw, mh, my = rad * 0.36, rad * 0.15, cy + rad * 0.34
    draw.rectangle([cx - mw, my - mh, cx + mw, my + mh], fill=dark_col, outline=crim_col, width=3)
    for fx in (-0.22, 0.22):
        px = cx + fx * rad
        draw.polygon([(px - rad * 0.06, my - mh), (px + rad * 0.06, my - mh), (px, my + mh * 0.85)], fill=(246, 242, 232, 250))


# ==============================================================================
# GUARI OF TIGUANTIN (1..8)
# ==============================================================================
def build_01_guari_mace_club():
    atlas = PbrAtlas1024()
    uv_wood = atlas.set_slot(0, 'wood.mahogany', tint=(0.76, 0.52, 0.36), contrast=1.15, rough_bias=-0.06)
    uv_copper = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.12, 0.72, 0.46), metallic=0.92, rough_bias=-0.26)
    uv_gilt = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.22, 0.98, 0.48), metallic=0.95, rough_bias=-0.32)
    uv_stone = atlas.set_slot(3, 'stone.basalt.polished', tint=(0.62, 0.64, 0.68), contrast=1.20, rough_bias=-0.18)
    uv_crimson = atlas.set_slot(4, 'wool.fleece', tint=(0.74, 0.14, 0.14), contrast=1.12, rough_bias=0.06)
    uv_turq = atlas.set_slot(5, 'stone.amazonite', tint=(0.35, 0.92, 0.88), contrast=1.15, rough_bias=-0.24)

    m = SculptMesh()
    # Hardwood Moche warrior shaft (-0.18 .. +0.62 m)
    add_lathe(m, [0, 0, 0], 'y', [(-0.18, 0.016), (-0.06, 0.018), (0.08, 0.018), (0.44, 0.020), (0.63, 0.017)],
              uv_wood, n_sides=18, cap0=True, cap1=True)
    # Cochineal-crimson grip wrapping around [0, 0, 0]
    for y_w in np.linspace(-0.065, 0.065, 9):
        add_torus_ring(m, [0, y_w, 0], 0.0185, 0.0028, 0.0042, uv_crimson, axis='y', n_seg=18, n_sides=6)
    # Conical hammered-copper butt-spike (-0.17 .. -0.275 m)
    add_lathe(m, [0, 0, 0], 'y', [(-0.275, 0.002), (-0.21, 0.015), (-0.17, 0.021), (-0.155, 0.019)],
              uv_copper, n_sides=16, cap0=True, cap1=True)
    # Turquoise-inlaid gilded-copper neck socket (+0.44 .. +0.505 m)
    add_lathe(m, [0, 0, 0], 'y', [(0.44, 0.021), (0.455, 0.026), (0.49, 0.027), (0.505, 0.024)],
              uv_gilt, n_sides=18, cap0=True, cap1=True)
    for k in range(6):
        ang = 2.0 * math.pi * k / 6.0
        add_sphere(m, [0.026 * math.cos(ang), 0.472, 0.026 * math.sin(ang)], [0.005, 0.007, 0.005], uv_turq, 6, 8)
    # Biconical stone core (+0.50 .. +0.64 m) + 6 copper-and-stone star flanges
    add_lathe(m, [0, 0, 0], 'y', [(0.50, 0.025), (0.535, 0.048), (0.57, 0.056), (0.605, 0.046), (0.64, 0.024)],
              uv_stone, n_sides=18, cap0=True, cap1=True)
    for k in range(6):
        ang = 2.0 * math.pi * k / 6.0
        R_fl = rot_y(math.degrees(ang))
        # Sculpted star flange jutting radially to r = 0.088 m
        pts_sp = [(0.020, 0.505), (0.024, 0.54), (0.024, 0.60), (0.018, 0.635)]
        pts_ed = [(0.032, 0.505), (0.088, 0.555), (0.086, 0.585), (0.030, 0.635)]
        sub = SculptMesh()
        add_blade_loft(sub, pts_sp, pts_ed, [0.014, 0.020, 0.020, 0.014], uv_copper if k % 2 == 0 else uv_stone, fuller=0.10)
        sub.transform(R_fl)
        P_s, N_s, UV_s, T_s = sub.finalize()
        m.add_raw(P_s, N_s, UV_s, T_s)
    # Conical copper finial spike (+0.635 .. +0.70 m)
    add_lathe(m, [0, 0, 0], 'y', [(0.635, 0.025), (0.655, 0.020), (0.70, 0.0025)],
              uv_gilt, n_sides=16, cap0=True, cap1=True)

    entry = prop_entry(
        'guari_mace_club',
        'Guari Moche 6-Flanged Star Copper & Andesite Mace-Club',
        'R', 'fist', 'tiguantin', 'Tiguantin (Guari Highlanders)', 'Guari Panoply & Crafts',
        kind='mace',
        blade=[0.44, 0.70],
        support=[0.0, -0.14, 0.0, 0.0, 0.36, 0.0],
    )
    return single_node_scene('guari_mace_club', m), atlas.encode_blobs(), entry


def build_02_guari_round_shield():
    atlas = PbrAtlas1024()
    # Top hero: circular Moche warrior buckler face (cochineal-crimson & white kaolin quarters + gilded owl-warrior boss!)
    atlas.set_hero_base('leather.cuir_bouilli', tint=(0.96, 0.92, 0.86), contrast=1.12, rough_bias=-0.06, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    im_m = Image.new('L', (512, 512), 12)
    d = ImageDraw.Draw(im)
    dm = ImageDraw.Draw(im_m)
    cx, cy = 256, 256
    crim = (176, 28, 28, 245)
    kaolin = (242, 236, 224, 245)
    gilt = (242, 196, 82, 252)
    dark = (28, 22, 20, 248)
    # 4 alternating Moche painted segments + frost-scroll border
    d.pieslice([20, 20, 492, 492], 0, 90, fill=crim)
    d.pieslice([20, 20, 492, 492], 90, 180, fill=kaolin)
    d.pieslice([20, 20, 492, 492], 180, 270, fill=crim)
    d.pieslice([20, 20, 492, 492], 270, 360, fill=kaolin)
    d.ellipse([24, 24, 488, 488], outline=gilt, width=18)
    dm.ellipse([24, 24, 488, 488], outline=235, width=18)
    d.ellipse([48, 48, 464, 464], outline=dark, width=6)
    # Central hammered gilded-copper fanged owl-warrior boss
    _draw_moche_owl_face(d, cx, cy, 118, gold_col=gilt, crim_col=crim, dark_col=dark)
    dm.ellipse([cx - 115, cy - 115, cx + 115, cy + 115], fill=235)
    atlas.overlay_hero_art(im, met_pil=im_m, rough_val=0.34, bump_strength=4.2, half='top')

    uv_back = atlas.set_slot(0, 'wood.carved', tint=(0.68, 0.46, 0.28), rough_bias=0.04)
    uv_gilt = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.22, 0.96, 0.48), metallic=0.94, rough_bias=-0.30)
    uv_leather = atlas.set_slot(2, 'leather.polished', tint=(0.54, 0.30, 0.18), rough_bias=-0.04)
    uv_crimson = atlas.set_slot(3, 'wool.fleece', tint=(0.76, 0.14, 0.14), rough_bias=0.08)
    uv_cream = atlas.set_slot(4, 'wool.fleece', tint=(0.94, 0.90, 0.82), rough_bias=0.08)

    m = SculptMesh()
    # LeftHand shield convention:
    # - Grip bar along Y at x = -0.012 m ([0,0,0] in palm)
    # - Buckler disc (r = 0.24 m) sits on -X (x = -0.046 .. -0.082 m), front facing -X!
    # - On LeftHand: -Y is THUMB-SIDE (UP) and +Y is PINKY-SIDE (DOWN)!
    #   In add_polar_disc(axis='x'), u_v = +Y: setting u_sign=-1 maps -Y (thumb/top) to v_img_top so owl crown is UP!
    sweep_curve(m, [[-0.042, -0.072, 0.0], [-0.010, -0.058, 0.0], [-0.010, 0.058, 0.0], [-0.042, 0.072, 0.0]],
                0.012, 0.014, uv_leather, n_sides=12)
    # Forearm rawhide pad & side brace
    add_oriented_box(m, [-0.038, 0.0, 0.0], [0.008, 0.16, 0.12], uv_leather)
    # Back wooden board (facing +X) + Rim torus + Front domed Moche face (facing -X)
    add_polar_disc(m, [-0.044, 0.0, 0.0], 'x', 0.238, uv_back, n_seg=36, n_rad=3, camber=0.004, flip_normal=False)
    add_polar_disc(m, [-0.056, 0.0, 0.0], 'x', 0.240, PbrAtlas1024.UV_HERO_TOP, n_seg=36, n_rad=5,
                   camber=-0.018, flip_normal=True, u_sign=-1.0, v_sign=1.0)
    add_torus_ring(m, [-0.050, 0.0, 0.0], 0.240, 0.009, 0.011, uv_gilt, axis='x', n_seg=36, n_sides=10)
    # Raised hammered gilded-copper central owl boss on -X
    add_lathe(m, [0, 0, 0], 'x', [(-0.086, 0.004), (-0.080, 0.042), (-0.068, 0.078), (-0.058, 0.092)],
              uv_gilt, n_sides=24, cap0=True, cap1=False)
    # Hanging cochineal-red & cream wool/feather fringe along the bottom (+Y = pinky side on LeftHand!)
    for k, ang_deg in enumerate(np.linspace(-52.0, 52.0, 7)):
        rad_a = math.radians(ang_deg)
        y0 = 0.232 * math.cos(rad_a)
        z0 = 0.232 * math.sin(rad_a)
        uv_f = uv_crimson if k % 2 == 0 else uv_cream
        pts_f = [[-0.050, y0, z0], [-0.053, y0 + 0.045, z0 * 1.02], [-0.051, y0 + 0.095, z0 * 1.03]]
        sweep_curve(m, pts_f, [0.008, 0.013, 0.004], [0.004, 0.005, 0.002], uv_f, n_sides=8)

    entry = prop_entry(
        'guari_round_shield',
        'Guari Moche Owl-Warrior Gilded-Copper & Painted Buckler',
        'L', 'fist', 'tiguantin', 'Tiguantin (Guari Highlanders)', 'Guari Panoply & Crafts',
        kind='shield',
        low_turn=90,
    )
    return single_node_scene('guari_round_shield', m), atlas.encode_blobs(), entry


def build_03_guari_double_dark_goblet():
    atlas = PbrAtlas1024()
    # Top hero: sacred Apu white-kaolin slip painted with fine-line crimson & black owl-warrior frieze
    atlas.set_hero_base('stone.alabaster', tint=(0.98, 0.95, 0.90), contrast=1.08, rough_bias=-0.12, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    crim = (162, 24, 24, 242)
    black = (24, 18, 18, 242)
    ochre = (204, 138, 44, 235)
    # Upper & lower frost-scroll geometric bands
    d.rectangle([0, 36, 512, 54], fill=crim)
    d.rectangle([0, 62, 512, 70], fill=black)
    d.rectangle([0, 410, 512, 428], fill=crim)
    d.rectangle([0, 394, 512, 402], fill=black)
    for sx in range(0, 512, 64):
        d.arc([sx + 6, 434, sx + 58, 482], 0, 270, fill=crim, width=6)
    # Fine-line Moche owl-warrior & goblet-bearer medallions around the cup wall
    _draw_moche_owl_face(d, 136, 232, 92, gold_col=ochre, crim_col=crim, dark_col=black)
    _draw_moche_owl_face(d, 384, 232, 92, gold_col=ochre, crim_col=crim, dark_col=black)
    atlas.overlay_hero_art(im, met_val=0.04, rough_val=0.28, bump_strength=2.6, half='top')

    # Bottom hero: dark glossy wormwick caterpillar-fungus sacred tonic (0% alcohol!)
    atlas.set_hero_base('wood.lacquer', tint=(0.24, 0.11, 0.08), contrast=0.85, rough_bias=-0.45, rough_scale=0.35, half='bot')
    im_t = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    dt = ImageDraw.Draw(im_t)
    dt.ellipse([24, 24, 488, 488], outline=(112, 48, 30, 210), width=18)
    dt.ellipse([140, 110, 240, 180], fill=(186, 112, 78, 120))
    atlas.overlay_hero_art(im_t, met_val=0.05, rough_val=0.08, bump_strength=1.0, half='bot')

    uv_kaolin = atlas.set_slot(0, 'stone.alabaster', tint=(0.96, 0.93, 0.88), rough_bias=-0.10)
    uv_gilt = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.22, 0.96, 0.48), metallic=0.92, rough_bias=-0.28)

    cx, cz = 0.038, 0.006
    m = SculptMesh()
    # Pedestal rattle-base (-0.105 .. -0.025 m) + ringed waist + tall flared Moche goblet cup (-0.025 .. +0.145 m)
    prof_ext = [
        (-0.105, 0.040), (-0.092, 0.042), (-0.062, 0.026), (-0.032, 0.022),
        (-0.015, 0.028), (0.035, 0.038), (0.095, 0.048), (0.142, 0.058), (0.148, 0.059),
    ]
    add_lathe(m, [cx, 0.0, cz], 'y', prof_ext, PbrAtlas1024.UV_HERO_TOP, n_sides=28, cap0=True, cap1=False)
    # Inner kaolin cavity
    prof_int = [(0.148, 0.054), (0.095, 0.043), (0.035, 0.033), (-0.010, 0.018), (-0.018, 0.002)]
    add_lathe(m, [cx, 0.0, cz], 'y', prof_int, uv_kaolin, n_sides=28, cap0=False, cap1=True)
    # Rim & waist bands
    add_torus_ring(m, [cx, 0.146, cz], 0.0565, 0.0032, 0.0032, uv_kaolin, axis='y', n_seg=28, n_sides=8)
    add_torus_ring(m, [cx, -0.024, cz], 0.0245, 0.0040, 0.0055, uv_gilt, axis='y', n_seg=24, n_sides=8)

    # 3 progressive wormwick-tonic drink meniscus stages (Sip_0, Sip_1, Sip_2)
    children = []
    for si, (sy, sr) in enumerate(((0.124, 0.049), (0.082, 0.040), (0.036, 0.032))):
        sm = SculptMesh()
        add_polar_disc(sm, [cx, sy, cz], 'y', sr, PbrAtlas1024.UV_HERO_BOT, n_seg=24, n_rad=3, camber=0.0015)
        children.append({'name': f'Sip_{si}', 'mesh': sm.finalize(), 'translation': [0.0, 0.0, 0.0], 'extras': None, 'children': []})

    scene = {'root_name': 'guari_double_dark_goblet', 'root_mesh': m.finalize(), 'children': children}
    entry = prop_entry(
        'guari_double_dark_goblet',
        'Guari Royal White-Kaolin Double Dark Wormwick Goblet',
        'R', 'wide', 'tiguantin', 'Tiguantin (Guari Highlanders)', 'Guari Panoply & Crafts',
        kind='cup',
        upright=[0, 1, 0],
        point=[0.084, 0.148, -0.030],
        point_l=[0.084, -0.148, -0.042],
        edible={'kind': 'drink', 'mode': 'drink', 'stages': ['Sip_0', 'Sip_1', 'Sip_2']},
    )
    return scene, atlas.encode_blobs(), entry


def build_04_guari_wormwick_flask():
    atlas = PbrAtlas1024()
    # Top hero: golden-amber dried highland gourd with dark pyrographed (burned-line) frost-scrolls & khipu cords
    atlas.set_hero_base('wood.carved.reddish', tint=(1.08, 0.78, 0.42), contrast=1.16, rough_bias=-0.16, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    burn = (36, 18, 10, 238)
    ochre = (156, 76, 22, 200)
    for y_b in (90, 128, 368, 404):
        d.line([(0, y_b), (512, y_b)], fill=burn, width=7)
    # Pyrographed khipu pendant lines + highland condor/frost-scroll motifs
    for kx in range(24, 500, 36):
        d.line([(kx, 128), (kx, 290 + (kx % 3) * 22)], fill=burn, width=4)
        for ky in (176, 224, 268):
            d.ellipse([kx - 7, ky - 5, kx + 7, ky + 5], fill=burn, outline=ochre, width=2)
    for sx in range(0, 512, 85):
        d.arc([sx + 8, 312, sx + 72, 362], 0, 260, fill=burn, width=6)
    atlas.overlay_hero_art(im, met_val=0.0, rough_val=0.36, bump_strength=3.6, half='top')

    uv_crimson = atlas.set_slot(0, 'wool.fleece', tint=(0.76, 0.14, 0.14), rough_bias=0.06)
    uv_stopper = atlas.set_slot(1, 'wood.mahogany', tint=(0.64, 0.42, 0.26), rough_bias=0.04)
    uv_cord = atlas.set_slot(2, 'fibre.rope', tint=(0.92, 0.86, 0.74), rough_bias=0.06)

    # NOTE: Held in LeftHand with upright=[0, 1, 0]: KCharFigure applies rotation.x = PI at load time!
    # Therefore model with +Y = stopper/neck (UP) and -Y = bulbous gourd bottom (DOWN), +X out of palm!
    cx = 0.046
    m = SculptMesh()
    gourd_prof = [
        (-0.105, 0.016), (-0.092, 0.048), (-0.055, 0.072), (-0.015, 0.064),
        (0.018, 0.036), (0.048, 0.046), (0.082, 0.034), (0.105, 0.022), (0.122, 0.025),
    ]
    add_lathe(m, [cx, 0.0, 0.0], 'y', gourd_prof, PbrAtlas1024.UV_HERO_TOP, n_sides=26, cap0=True, cap1=True)
    # Carved hardwood stopper at +Y (+0.120 .. +0.156 m)
    add_lathe(m, [cx, 0.0, 0.0], 'y', [(0.118, 0.018), (0.142, 0.022), (0.156, 0.014)],
              uv_stopper, n_sides=18, cap0=False, cap1=True)
    # Braided cochineal-crimson wool sling net & shoulder loop
    add_torus_ring(m, [cx, 0.018, 0.0], 0.038, 0.0055, 0.0065, uv_crimson, axis='y', n_seg=24, n_sides=8)
    for k in range(4):
        ang = 0.25 * math.pi + 0.5 * math.pi * k
        pts_s = [
            [cx + 0.038 * math.cos(ang), 0.018, 0.038 * math.sin(ang)],
            [cx + 0.074 * math.cos(ang), -0.052, 0.074 * math.sin(ang)],
            [cx + 0.020 * math.cos(ang), -0.104, 0.020 * math.sin(ang)],
        ]
        sweep_curve(m, pts_s, 0.0042, 0.0042, uv_crimson if k % 2 == 0 else uv_cord, n_sides=8)
    # Side carry loop passing near [0, 0, 0]
    sweep_curve(m, [[cx, 0.020, 0.038], [0.006, 0.035, 0.028], [0.004, -0.020, 0.0], [cx, -0.045, -0.068]],
                0.0052, 0.0052, uv_crimson, n_sides=8)

    entry = prop_entry(
        'guari_wormwick_flask',
        'Guari Pyrographed Highland Gourd Wormwick Tonic Flask',
        'L', 'wide', 'tiguantin', 'Tiguantin (Guari Highlanders)', 'Guari Panoply & Crafts',
        kind='cup',
        upright=[0, 1, 0],
        point=[0.057, 0.156, -0.009],
    )
    return single_node_scene('guari_wormwick_flask', m), atlas.encode_blobs(), entry


def build_05_guari_khipu():
    atlas = PbrAtlas1024()
    uv_cream = atlas.set_slot(0, 'fibre.rope', tint=(0.95, 0.91, 0.82), rough_bias=0.04)
    uv_crim = atlas.set_slot(1, 'wool.fleece', tint=(0.78, 0.14, 0.15), rough_bias=0.06)
    uv_ochre = atlas.set_slot(2, 'wool.fleece', tint=(0.86, 0.58, 0.18), rough_bias=0.06)
    uv_turq = atlas.set_slot(3, 'wool.fleece', tint=(0.18, 0.68, 0.64), rough_bias=0.06)
    uv_sulf = atlas.set_slot(4, 'wool.fleece', tint=(0.92, 0.82, 0.18), rough_bias=0.06)
    uv_black = atlas.set_slot(5, 'wool.fleece', tint=(0.14, 0.12, 0.12), rough_bias=0.08)
    uv_wood = atlas.set_slot(6, 'wood.mahogany', tint=(0.62, 0.38, 0.22), rough_bias=0.02)

    # NOTE: Held in LeftHand with upright=[0, 1, 0] -> KCharFigure applies rotation.x = PI at load time!
    # So +Y in model space maps to UP in LeftHand, and -Y in model space hangs cleanly DOWN (-world Y)!
    m = SculptMesh()
    # Thick twisted cream cotton primary cord held across the hand (z = -0.13 .. +0.21 m)
    main_pts = [
        [0.010, -0.012, -0.13], [0.008, 0.002, -0.06], [0.006, 0.004, 0.00],
        [0.012, 0.002, 0.07], [0.018, -0.008, 0.14], [0.022, -0.026, 0.21],
    ]
    sweep_curve(m, main_pts, 0.0075, 0.0075, uv_cream, n_sides=10, flute_amp=0.14, flute_freq=4)
    # Wooden toggle button & cochineal rank tuft at the head of the primary cord (z = -0.135 m)
    add_lathe(m, [0.010, -0.012, -0.135], 'z', [(-0.014, 0.012), (0.014, 0.012)], uv_wood, n_sides=12, cap0=True, cap1=True)
    sweep_curve(m, [[0.010, -0.012, -0.148], [0.012, -0.048, -0.165], [0.014, -0.092, -0.172]],
                [0.010, 0.018, 0.005], [0.010, 0.018, 0.005], uv_crim, n_sides=10)

    # 14 dyed knotted Qori syllable pendant cords hanging cleanly down -Y!
    dye_uvs = [uv_crim, uv_ochre, uv_turq, uv_sulf, uv_black, uv_crim, uv_turq,
               uv_ochre, uv_sulf, uv_crim, uv_black, uv_turq, uv_ochre, uv_crim]
    rng = np.random.default_rng(20261201)
    for i in range(14):
        f = i / 13.0
        zc = -0.095 + 0.285 * f
        xc = 0.008 + 0.014 * f + 0.004 * math.sin(i * 1.7)
        yc0 = 0.003 - 0.022 * (f ** 1.6)
        length = 0.30 + 0.13 * math.sin(i * 0.9 + 0.4) ** 2
        uv_c = dye_uvs[i]
        # Top hitch loop around primary cord
        add_torus_ring(m, [xc, yc0, zc], 0.0082, 0.0028, 0.0032, uv_c, axis='z', n_seg=12, n_sides=6)
        # Hanging pendant cord down -Y
        sway_x = 0.008 * float(rng.uniform(-1.0, 1.0))
        sway_z = 0.006 * float(rng.uniform(-1.0, 1.0))
        c_pts = [
            [xc, yc0 - 0.006, zc],
            [xc + sway_x * 0.4, yc0 - length * 0.35, zc + sway_z * 0.4],
            [xc + sway_x * 0.8, yc0 - length * 0.72, zc + sway_z * 0.8],
            [xc + sway_x, yc0 - length, zc + sway_z],
        ]
        sweep_curve(m, c_pts, 0.0030, 0.0030, uv_c, n_sides=7)
        # 2 to 4 consonant syllable knots per pendant cord (single, figure-8, and long barrel knots)
        n_knots = 2 + (i % 3)
        for ki in range(n_knots):
            kf = 0.24 + 0.22 * ki
            kx = xc + sway_x * kf
            ky = yc0 - length * kf
            kz = zc + sway_z * kf
            ry_k = 0.0085 if (i + ki) % 3 == 0 else 0.0052
            add_sphere(m, [kx, ky, kz], [0.0056, ry_k, 0.0056], uv_c, n_lat=6, n_lon=8)

    entry = prop_entry(
        'guari_khipu',
        'Guari Nutarana Knot-Runner 14-Cord Dyed Qori Message Khipu',
        'L', 'fist', 'tiguantin', 'Tiguantin (Guari Highlanders)', 'Guari Panoply & Crafts',
        kind='tool',
        upright=[0, 1, 0],
    )
    return single_node_scene('guari_khipu', m), atlas.encode_blobs(), entry


def build_06_guari_foot_plough():
    atlas = PbrAtlas1024()
    uv_wood = atlas.set_slot(0, 'wood.timber', tint=(0.74, 0.50, 0.30), contrast=1.16, rough_bias=-0.04)
    uv_lash = atlas.set_slot(1, 'leather.cuir_bouilli', tint=(0.56, 0.32, 0.18), rough_bias=0.04)
    uv_share = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(0.94, 0.68, 0.38), metallic=0.88, rough_bias=-0.18)
    uv_crimson = atlas.set_slot(3, 'wool.fleece', tint=(0.76, 0.14, 0.14), rough_bias=0.06)

    m = SculptMesh()
    # Andean chakitaqlla (~1.65 m: y = -1.04 .. +0.61 m)
    # Gently S-curved highland hardwood main pole (ullu)
    shaft_pts = [
        [0.0, -0.84, 0.015], [0.0, -0.58, 0.005], [0.0, -0.25, 0.0],
        [0.0, 0.0, 0.0], [0.0, 0.28, -0.015], [0.0, 0.50, -0.045], [0.0, 0.61, -0.085],
    ]
    sweep_curve(m, shaft_pts, [0.022, 0.021, 0.019, 0.018, 0.017, 0.016, 0.018],
                [0.019, 0.019, 0.018, 0.018, 0.017, 0.016, 0.018], uv_wood, n_sides=14)
    # Top crossbar / crook grip at y = +0.60 m
    sweep_curve(m, [[-0.065, 0.61, -0.085], [0.065, 0.61, -0.085]], 0.015, 0.015, uv_wood, n_sides=10)
    # Lashed curved side hand-grip (chapana) near mid-shaft (y = -0.10 .. +0.06 m, projecting forward +Z)
    chapana_pts = [[0.0, -0.12, 0.005], [0.0, -0.10, 0.11], [0.0, -0.01, 0.135], [0.0, 0.05, 0.095]]
    sweep_curve(m, chapana_pts, 0.014, 0.014, uv_wood, n_sides=10)
    add_torus_ring(m, [0.0, -0.11, 0.01], 0.023, 0.006, 0.012, uv_lash, axis='y', n_seg=16, n_sides=8)
    # Projecting left foot-peg stirrup (takillpu) lashed at lower shaft (y = -0.68 m, projecting +X figure-left!)
    stirrup_pts = [[-0.02, -0.69, 0.008], [0.08, -0.68, 0.016], [0.19, -0.665, 0.022], [0.22, -0.645, 0.024]]
    sweep_curve(m, stirrup_pts, [0.018, 0.019, 0.017, 0.015], [0.016, 0.016, 0.015, 0.014], uv_wood, n_sides=12)
    # Diagonal brace & heavy rawhide cross-lashing on foot-peg
    sweep_curve(m, [[0.0, -0.77, 0.012], [0.14, -0.675, 0.018]], 0.011, 0.011, uv_wood, n_sides=8)
    for y_l in (-0.71, -0.68, -0.65):
        add_torus_ring(m, [0.01, y_l, 0.01], 0.026, 0.006, 0.009, uv_lash, axis='y', n_seg=18, n_sides=7)
    # Narrow socketed bronze/smuggled-iron delving share (qorana, y = -0.82 .. -1.05 m)
    add_lathe(m, [0.0, 0.0, 0.015], 'y', [(-0.85, 0.025), (-0.80, 0.024)], uv_lash, n_sides=14, cap0=True, cap1=True)
    share_sp = [(0.005, -0.83), (0.010, -0.92), (0.016, -1.01), (0.020, -1.05)]
    share_ed = [(0.036, -0.83), (0.044, -0.93), (0.034, -1.02), (0.022, -1.05)]
    # Broad flat share across X: build in Y-Z then rotate 90 deg around Y so width spans X!
    sub = SculptMesh()
    add_blade_loft(sub, [(-0.040, -0.83), (-0.048, -0.94), (-0.036, -1.02), (-0.008, -1.05)],
                   [(0.040, -0.83), (0.048, -0.94), (0.036, -1.02), (0.008, -1.05)],
                   [0.018, 0.014, 0.009, 0.004], uv_share, fuller=0.08, diamond_sharp=0.25)
    sub.transform(rot_y(90), t=(0.0, 0.0, 0.020))
    Ps, Ns, UVs, Ts = sub.finalize()
    m.add_raw(Ps, Ns, UVs, Ts)
    # Festive cochineal mit'a tassel band near upper handle
    add_torus_ring(m, [0.0, 0.36, -0.022], 0.019, 0.004, 0.008, uv_crimson, axis='y', n_seg=16, n_sides=6)

    entry = prop_entry(
        'guari_foot_plough',
        'Guari Andean Chakitaqlla Foot-Plough with Foot-Peg & Bronze Share',
        'R', 'fist', 'tiguantin', 'Tiguantin (Guari Highlanders)', 'Guari Panoply & Crafts',
        kind='hoe',
        support=[0.0, 0.22, -0.01, 0.0, 0.56, -0.06],
    )
    return single_node_scene('guari_foot_plough', m), atlas.encode_blobs(), entry


def build_07_guari_drop_spindle():
    atlas = PbrAtlas1024()
    # Top hero: painted ceramic/stone pushka whorl disc (crimson & cream Moche step-scroll)
    atlas.set_hero_base('stone.alabaster', tint=(0.95, 0.91, 0.84), contrast=1.10, rough_bias=-0.08, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    crim = (172, 26, 26, 245)
    dark = (28, 20, 18, 245)
    d.ellipse([24, 24, 488, 488], outline=crim, width=26)
    d.ellipse([76, 76, 436, 436], outline=dark, width=10)
    for k in range(8):
        a0 = 45 * k
        d.pieslice([96, 96, 416, 416], a0, a0 + 22, fill=crim)
    atlas.overlay_hero_art(im, met_val=0.0, rough_val=0.34, bump_strength=3.0, half='top')

    uv_wood = atlas.set_slot(0, 'wood.mahogany', tint=(0.68, 0.42, 0.24), rough_bias=-0.06)
    uv_wool = atlas.set_slot(1, 'wool.fleece', tint=(0.96, 0.93, 0.86), contrast=1.18, rough_bias=0.10)
    uv_crim = atlas.set_slot(2, 'wool.fleece', tint=(0.78, 0.14, 0.14), rough_bias=0.08)

    m = SculptMesh()
    # Pinched near upper notch [0, 0, 0]: turned hardwood spindle shaft (y = -0.25 .. +0.075 m)
    add_lathe(m, [0, 0, 0], 'y', [(-0.25, 0.0018), (-0.21, 0.0055), (-0.02, 0.0060), (0.055, 0.0050), (0.075, 0.0020)],
              uv_wood, n_sides=16, cap0=True, cap1=True)
    # Upper yarn-hitch hook/groove + drafted silver-cream wool strand above fingers
    add_torus_ring(m, [0, 0.062, 0], 0.0058, 0.0018, 0.0020, uv_wood, axis='y', n_seg=14, n_sides=6)
    sweep_curve(m, [[0, 0.064, 0], [0.004, 0.125, 0.008], [-0.003, 0.185, 0.015]], 0.0022, 0.0022, uv_wool, n_sides=6)
    # Plump biconical cop/cone of spun silver-cream cushion-wool (-0.165 .. -0.035 m)
    wool_prof = [
        (-0.165, 0.008), (-0.148, 0.032), (-0.115, 0.044), (-0.078, 0.034), (-0.048, 0.018), (-0.032, 0.007),
    ]
    add_lathe(m, [0, 0, 0], 'y', wool_prof, uv_wool, n_sides=22, cap0=True, cap1=True, flute_amp=0.04, flute_freq=10)
    # Painted stone/kaolin whorl (piruru) seated below the wool cone (-0.192 .. -0.165 m)
    whorl_prof = [(-0.192, 0.010), (-0.184, 0.036), (-0.176, 0.040), (-0.168, 0.034), (-0.164, 0.010)]
    add_lathe(m, [0, 0, 0], 'y', whorl_prof, PbrAtlas1024.UV_HERO_TOP, n_sides=24, cap0=True, cap1=True)
    add_torus_ring(m, [0, -0.194, 0], 0.008, 0.0025, 0.0030, uv_crim, axis='y', n_seg=14, n_sides=6)

    entry = prop_entry(
        'guari_drop_spindle',
        'Guari Turned Hardwood Pushka Drop-Spindle & Cushion-Wool Cop',
        'R', 'pinch', 'tiguantin', 'Tiguantin (Guari Highlanders)', 'Guari Panoply & Crafts',
        kind='tool',
        upright=[0, 1, 0],
    )
    return single_node_scene('guari_drop_spindle', m), atlas.encode_blobs(), entry


def build_08_guari_smelting_blowpipe():
    atlas = PbrAtlas1024()
    uv_cane = atlas.set_slot(0, 'wood.bamboo001c', tint=(0.92, 0.78, 0.48), contrast=1.15, rough_bias=-0.12)
    uv_copper = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.08, 0.58, 0.36), metallic=0.92, rough_bias=-0.22)
    uv_clay = atlas.set_slot(2, 'stone.alabaster', tint=(0.88, 0.82, 0.74), contrast=1.15, rough_bias=0.12)
    uv_soot = atlas.set_slot(3, 'bark.char', tint=(0.32, 0.28, 0.26), contrast=1.20, rough_bias=0.18)
    uv_cord = atlas.set_slot(4, 'wool.fleece', tint=(0.74, 0.16, 0.14), rough_bias=0.06)

    m = SculptMesh()
    # 1.15 m hollow highland cane silver-smelting blowpipe (y = -0.18 .. +0.97 m)
    # Mouthpiece at y = -0.18 m (hammered copper lip-collar), RightHand at [0,0,0], LeftHand support at +0.24..+0.58 m
    add_lathe(m, [0, 0, 0], 'y', [(-0.18, 0.012), (-0.14, 0.015), (0.75, 0.016)], uv_cane, n_sides=18, cap0=True, cap1=False)
    # Mouthpiece copper ferrule (-0.18 .. -0.13 m)
    add_lathe(m, [0, 0, 0], 'y', [(-0.182, 0.0135), (-0.165, 0.0165), (-0.135, 0.0155)], uv_copper, n_sides=18, cap0=True, cap1=True)
    # Natural bamboo/cane nodes + wool/sinew bindings along the 1.15 m tube
    for yn in (-0.02, 0.18, 0.38, 0.58):
        add_torus_ring(m, [0, yn, 0], 0.0168, 0.0026, 0.0040, uv_cane, axis='y', n_seg=18, n_sides=7)
    for yw in (0.04, 0.44, 0.73):
        add_torus_ring(m, [0, yw, 0], 0.0172, 0.0032, 0.0055, uv_cord, axis='y', n_seg=18, n_sides=7)
    # Refractory white-kaolin clay & copper huayra tuyere nozzle (+0.74 .. +0.97 m), fire-scorched at tip!
    add_lathe(m, [0, 0, 0], 'y', [(0.74, 0.018), (0.78, 0.030), (0.85, 0.028), (0.91, 0.021)],
              uv_clay, n_sides=20, cap0=True, cap1=False)
    add_lathe(m, [0, 0, 0], 'y', [(0.89, 0.0215), (0.945, 0.016), (0.970, 0.0125), (0.970, 0.0065)],
              uv_copper, n_sides=20, cap0=False, cap1=True)
    add_torus_ring(m, [0, 0.955, 0], 0.015, 0.0025, 0.006, uv_soot, axis='y', n_seg=18, n_sides=6)

    entry = prop_entry(
        'guari_smelting_blowpipe',
        'Guari Qoripata Cane & Kaolin-Copper Huayra Silver-Smelting Blowpipe',
        'R', 'fist', 'tiguantin', 'Tiguantin (Guari Highlanders)', 'Guari Panoply & Crafts',
        kind='tool',
        support=[0.0, 0.24, 0.0, 0.0, 0.58, 0.0],
        point=[0.0, -0.18, 0.0],
    )
    return single_node_scene('guari_smelting_blowpipe', m), atlas.encode_blobs(), entry


# ==============================================================================
# HILL TALEI / AUSARI (9..15)
# ==============================================================================
def build_09_htalei_seer_lituus():
    atlas = PbrAtlas1024()
    uv_bronze = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.16, 0.90, 0.46), metallic=0.94, rough_bias=-0.28)
    uv_patina = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(0.62, 0.78, 0.64), metallic=0.72, rough_bias=-0.08)
    uv_leather = atlas.set_slot(2, 'leather.cuir_bouilli', tint=(0.58, 0.24, 0.18), rough_bias=-0.04)
    uv_gold = atlas.set_slot(3, 'armor.lamellar.bronze', tint=(1.28, 1.04, 0.52), metallic=0.96, rough_bias=-0.34)

    m = SculptMesh()
    # Burnished bronze Etruscan-Talei Siarak augury staff (~1.05 m: y = -0.18 .. +0.87 m)
    # Conical bronze butt-pommel + iron-red leather grip + octagonal fluted bronze shaft up to y = +0.64 m
    add_lathe(m, [0, 0, 0], 'y', [(-0.185, 0.008), (-0.165, 0.022), (-0.145, 0.017)], uv_gold, n_sides=16, cap0=True, cap1=True)
    add_lathe(m, [0, 0, 0], 'y', [(-0.145, 0.0175), (0.085, 0.0175)], uv_leather, n_sides=16, cap0=False, cap1=False)
    for y_r in (-0.14, 0.085, 0.36, 0.62):
        add_torus_ring(m, [0, y_r, 0], 0.0195, 0.0038, 0.0055, uv_gold, axis='y', n_seg=20, n_sides=8)
    add_lathe(m, [0, 0, 0], 'y', [(0.085, 0.0165), (0.36, 0.0155), (0.63, 0.0145)],
              uv_bronze, n_sides=16, flute_amp=0.06, flute_freq=8)

    # Iconic tight 2.35-turn involute spiral crook in the Y-Z plane (+0.63 .. +0.87 m, curling forward +Z!)
    sp_pts, sp_r = [], []
    n_pts = 56
    # Start tangent along +Y at (0, 0.63, 0) -> arch over top (y=0.87, z=0.095) -> spiral inward to eye (y=0.755, z=0.095)
    cy_s, cz_s = 0.755, 0.095
    for i in range(n_pts):
        u = i / float(n_pts - 1)
        th = math.pi + u * (2.35 * 2.0 * math.pi)  # starts at th=pi -> z = cz_s - R0 = 0, dy/dth > 0 (+Y!)
        rad = 0.095 * ((1.0 - 0.82 * u) ** 1.15)
        zz = cz_s + rad * math.cos(th)
        yy = cy_s - rad * math.sin(th)
        # Smooth blend at start from [0, 0.63, 0]
        w_b = min(1.0, u / 0.12)
        yy = (1.0 - w_b) * (0.63 + 0.65 * u) + w_b * yy
        zz = (1.0 - w_b) * (0.08 * u) + w_b * zz
        sp_pts.append([0.0, yy, zz])
        sp_r.append(0.0145 * (1.0 - 0.52 * u))
    sweep_curve(m, sp_pts, sp_r, sp_r, uv_bronze, n_sides=14, cap0=False, cap1=True)
    # Central bronze sun-boss bead at the eye of the involute
    add_sphere(m, [0.0, cy_s, cz_s], [0.009, 0.011, 0.011], uv_patina, 8, 12)

    entry = prop_entry(
        'htalei_seer_lituus',
        'Hill Talei Siarak Seer Burnished-Bronze Involute Lituus Staff',
        'R', 'fist', 'talovolci', 'Hill Talei (Ausari)', 'Hill Talei Panoply & Rural Sports',
        kind='mace',
        blade=[0.45, 0.87],
    )
    return single_node_scene('htalei_seer_lituus', m), atlas.encode_blobs(), entry


def build_10_htalei_bronze_liver():
    atlas = PbrAtlas1024()
    # Top hero: Piacenza-style cast bronze divination table with 16 incised sky-house compartments & Talei glyphs
    atlas.set_hero_base('armor.lamellar.bronze', tint=(1.10, 0.86, 0.44), contrast=1.14, metallic=0.92,
                        rough_bias=-0.24, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    im_m = Image.new('L', (512, 512), 210)
    d = ImageDraw.Draw(im)
    dm = ImageDraw.Draw(im_m)
    cx, cy = 256, 256
    incised = (32, 42, 34, 240)  # dark verdigris-niello incised grooves
    gold_hi = (248, 214, 114, 235)
    d.ellipse([22, 34, 490, 478], outline=incised, width=10)
    d.ellipse([68, 80, 444, 432], outline=incised, width=7)
    # 16 radial sky-house divisions around the perimeter ring (Etruscan/Siarak 16 houses of lightning!)
    for k in range(16):
        ang = 2.0 * math.pi * k / 16.0
        x1, y1 = cx + 178 * math.cos(ang), cy + 166 * math.sin(ang)
        x2, y2 = cx + 232 * math.cos(ang), cy + 220 * math.sin(ang)
        d.line([(x1, y1), (x2, y2)], fill=incised, width=6)
        dm.line([(x1, y1), (x2, y2)], fill=60, width=6)
        # Geometric Talei omen glyph ticks inside each house
        am = ang + math.pi / 16.0
        gx, gy = cx + 204 * math.cos(am), cy + 192 * math.sin(am)
        d.line([(gx - 8, gy - 6), (gx + 8, gy + 6)], fill=gold_hi, width=4)
        if k % 2 == 0:
            d.line([(gx + 6, gy - 8), (gx - 6, gy + 8)], fill=incised, width=4)
    # Central cross-axis dividing pars familiaris & pars hostilis
    d.line([(cx - 165, cy), (cx + 165, cy)], fill=incised, width=6)
    d.line([(cx, cy - 155), (cx, cy + 155)], fill=incised, width=6)
    atlas.overlay_hero_art(im, met_pil=im_m, rough_val=0.34, bump_strength=4.0, half='top')

    uv_cast = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(0.94, 0.74, 0.38), metallic=0.90, rough_bias=-0.16)
    uv_lobe = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.20, 0.95, 0.48), metallic=0.95, rough_bias=-0.30)

    # Open-palm LeftHand (`grip: "flat"`, `upright: [1, 0, 0]` -> +X points straight UP out of open left palm!)
    # Asymmetrical kidney/sheep-liver contour (~0.16 m long across Z, ~0.105 m wide across Y, 0.036 m thick on +X)
    m = SculptMesh()
    n_seg = 36
    angs = np.linspace(0.0, 2.0 * math.pi, n_seg, endpoint=False)

    def liver_yz(a):
        # Organic bilobed sheep liver silhouette in (y, z)
        ry = 0.052 * (1.0 + 0.16 * math.cos(2 * a) - 0.12 * math.sin(a))
        rz = 0.080 * (1.0 + 0.10 * math.cos(a + 0.5))
        dent = -0.010 * math.exp(-((a - math.pi * 0.5) / 0.45) ** 2)
        return (ry + dent) * math.cos(a), rz * math.sin(a)

    # Loft rounded visceral underside (x = 0.002 .. 0.026 m) up to flat divination table rim (x = 0.028 m)
    rings = []
    for x_h, s_f in ((0.002, 0.35), (0.008, 0.78), (0.018, 0.98), (0.027, 1.00), (0.029, 0.96)):
        ring = []
        for a in angs:
            yy, zz = liver_yz(a)
            ring.append([x_h, yy * s_f, zz * s_f + 0.012])
        rings.append(ring)
    add_loft(m, np.array(rings), uv_cast, cap0=True, cap1=False)

    # Top incised 16-house bronze table facing +X (x = 0.029 m)
    u0, v0, u1, v1 = PbrAtlas1024.UV_HERO_TOP
    uc, vc, du, dv = 0.5 * (u0 + u1), 0.5 * (v0 + v1), 0.46 * (u1 - u0), 0.46 * (v1 - v0)
    Pt = [[0.0285, 0.0, 0.012]]
    UVt = [[uc, vc]]
    for a in angs:
        yy, zz = liver_yz(a)
        Pt.append([0.029, yy * 0.96, zz * 0.96 + 0.012])
        UVt.append([uc + du * math.cos(a), vc + dv * math.sin(a)])
    Tt = [[0, 1 + k, 1 + ((k + 1) % n_seg)] for k in range(n_seg)]
    Tt = np.array(Tt, dtype=np.int64)
    fn = np.cross(np.array(Pt[Tt[0, 1]]) - np.array(Pt[Tt[0, 0]]), np.array(Pt[Tt[0, 2]]) - np.array(Pt[Tt[0, 0]]))
    if fn[0] < 0:
        Tt = Tt[:, [0, 2, 1]]
    m.add_raw(Pt, compute_smooth_normals(np.array(Pt), Tt), UVt, Tt)

    # Prominent anatomical landmarks on the +X table:
    # 1) Pear-shaped gall-bladder lobe (vesica fellea) on right lobe
    gall_pts = [[0.028, 0.018, -0.010], [0.036, 0.022, 0.008], [0.038, 0.025, 0.028], [0.032, 0.026, 0.042]]
    sweep_curve(m, gall_pts, [0.006, 0.011, 0.014, 0.007], [0.005, 0.009, 0.011, 0.006], uv_lobe, n_sides=12)
    # 2) Three-sided pyramidal caudate process (processus pyramidalis) jutting up to x = 0.052 m!
    add_lathe(m, [0.028, -0.018, 0.018], 'x', [(0.0, 0.018), (0.014, 0.013), (0.025, 0.003)],
              uv_lobe, n_sides=4, cap0=False, cap1=True, phase=0.4)
    # 3) Papillary ridge (processus papillaris)
    add_sphere(m, [0.034, -0.004, -0.022], [0.008, 0.010, 0.015], uv_lobe, 8, 12)

    entry = prop_entry(
        'htalei_bronze_liver',
        'Hill Talei Cast-Bronze 16-House Sheep-Liver Divination Model',
        'L', 'flat', 'talovolci', 'Hill Talei (Ausari)', 'Hill Talei Panoply & Rural Sports',
        kind='tool',
        upright=[1, 0, 0],
    )
    return single_node_scene('htalei_bronze_liver', m), atlas.encode_blobs(), entry


def build_11_htalei_txalaparta_baton():
    atlas = PbrAtlas1024()
    uv_ash = atlas.set_slot(0, 'wood.beam', tint=(0.88, 0.72, 0.50), contrast=1.15, rough_bias=-0.08)
    uv_dark = atlas.set_slot(1, 'wood.mahogany', tint=(0.56, 0.34, 0.20), rough_bias=-0.04)
    uv_iron = atlas.set_slot(2, 'metal.steel.hammered', tint=(0.52, 0.54, 0.58), metallic=0.88, rough_bias=-0.16)
    uv_red = atlas.set_slot(3, 'wool.fleece', tint=(0.72, 0.20, 0.16), rough_bias=0.06)

    m = SculptMesh()
    # Tapered cylindrical hardwood makila percussion striker (0.52 m):
    # Held near the top end [0,0,0] (r ~ 0.017 m), shaft runs along +Z/+Y? Wait:
    # By orienting the 0.52 m striker along +Z (from butt z = -0.09 m through fist [0,0,0] to heavy rounded striking tip z = +0.43 m),
    # BOTH RightHand and LeftHand have +Z along curled knuckles, so usable identically in R AND L with zero thumb/pinky inversion!
    # Wait: let's check: in melee/mace clips +Y is shaft, whereas in txalaparta_play we orient both R & L explicitly!
    # Let's orient along +Y (y = -0.09 m knob .. [0,0,0] upper grip .. y = +0.43 m weighted bottom striker face, angled +8 deg toward +Z)
    # so it ALSO works naturally in any standard 'mace' clip AND in txalaparta_play (where Right uses -Y down or +Y down and Left uses opposing Y)!
    pts = [[0.0, -0.09, -0.010], [0.0, 0.0, 0.0], [0.0, 0.18, 0.022], [0.0, 0.36, 0.046], [0.0, 0.43, 0.056]]
    rads = [0.020, 0.017, 0.021, 0.026, 0.024]
    sweep_curve(m, pts, rads, rads, uv_ash, n_sides=20, cap0=True, cap1=True)
    # Turned decorative rings & iron-red grip band
    add_torus_ring(m, [0.0, -0.075, -0.008], 0.0195, 0.0028, 0.0035, uv_iron, axis='y', n_seg=20, n_sides=7)
    add_torus_ring(m, [0.0, 0.055, 0.006], 0.0185, 0.0030, 0.0050, uv_red, axis='y', n_seg=20, n_sides=7)
    for y_g, z_g, r_g in ((0.24, 0.030, 0.0228), (0.38, 0.049, 0.0265)):
        add_torus_ring(m, [0.0, y_g, z_g], r_g, 0.0022, 0.0032, uv_dark, axis='y', n_seg=20, n_sides=7)

    entry = prop_entry(
        'htalei_txalaparta_baton',
        'Hill Talei Tapered Ashwood Txalaparta Percussion Baton',
        'R', 'fist', 'talovolci', 'Hill Talei (Ausari)', 'Hill Talei Panoply & Rural Sports',
        kind='mace',
        blade=[0.12, 0.43],
    )
    return single_node_scene('htalei_txalaparta_baton', m), atlas.encode_blobs(), entry


def build_12_htalei_shepherd_crook():
    atlas = PbrAtlas1024()
    uv_ash = atlas.set_slot(0, 'wood.beam', tint=(0.84, 0.68, 0.46), contrast=1.14, rough_bias=-0.06)
    uv_iron = atlas.set_slot(1, 'metal.steel.hammered', tint=(0.46, 0.48, 0.52), metallic=0.90, rough_bias=-0.16)
    uv_leather = atlas.set_slot(2, 'leather.cuir_bouilli', tint=(0.52, 0.28, 0.16), rough_bias=0.02)

    m = SculptMesh()
    # Tall ashwood shepherd's staff (1.72 m: y = -0.82 .. +0.90 m)
    add_lathe(m, [0, 0, 0], 'y', [(-0.76, 0.014), (-0.10, 0.017), (0.10, 0.017), (0.68, 0.0155)],
              uv_ash, n_sides=16, cap0=True, cap1=True)
    # Forged iron butt-shoe (-0.82 .. -0.75 m)
    add_lathe(m, [0, 0, 0], 'y', [(-0.82, 0.005), (-0.79, 0.013), (-0.75, 0.015)], uv_iron, n_sides=14, cap0=True, cap1=True)
    # Leather hand grip at [0,0,0]
    add_lathe(m, [0, 0, 0], 'y', [(-0.08, 0.0185), (0.08, 0.0185)], uv_leather, n_sides=16)
    # Socketed forged-iron leg-catching shepherd's hook (+0.67 .. +0.90 m): narrow entry throat + flared tip
    add_lathe(m, [0, 0, 0], 'y', [(0.66, 0.017), (0.72, 0.018)], uv_iron, n_sides=16, cap0=True, cap1=True)
    hook_pts = [
        [0.0, 0.71, 0.0], [0.0, 0.77, -0.018], [0.0, 0.84, -0.008],
        [0.0, 0.895, 0.032], [0.0, 0.885, 0.078], [0.0, 0.835, 0.095],
        [0.0, 0.785, 0.072], [0.0, 0.770, 0.092],  # outward-flared smooth knob so it catches sheep hock cleanly
    ]
    hook_r = [0.015, 0.013, 0.011, 0.010, 0.009, 0.008, 0.007, 0.0095]
    sweep_curve(m, hook_pts, hook_r, hook_r, uv_iron, n_sides=12)

    entry = prop_entry(
        'htalei_shepherd_crook',
        'Hill Talei Tall Ashwood & Forged-Iron Shepherd Crook',
        'R', 'fist', 'talovolci', 'Hill Talei (Ausari)', 'Hill Talei Panoply & Rural Sports',
        kind='spear',
        support=[0.0, -0.35, 0.0, 0.0, 0.45, 0.0],
    )
    return single_node_scene('htalei_shepherd_crook', m), atlas.encode_blobs(), entry


def build_13_htalei_sling():
    atlas = PbrAtlas1024()
    uv_cream = atlas.set_slot(0, 'wool.fleece', tint=(0.94, 0.89, 0.78), contrast=1.18, rough_bias=0.06)
    uv_red = atlas.set_slot(1, 'wool.fleece', tint=(0.74, 0.20, 0.15), contrast=1.18, rough_bias=0.06)
    uv_leather = atlas.set_slot(2, 'leather.buckskin', tint=(0.58, 0.36, 0.22), rough_bias=0.02)
    uv_stone = atlas.set_slot(3, 'paving.rock064', tint=(0.72, 0.70, 0.66), contrast=1.16, rough_bias=-0.08)

    m = SculptMesh()
    # Braided cream-and-iron-red wool habaila shepherd's sling hanging plumb down +Z (`hang: [0, 0, 1]`)!
    # Finger retention loop + release knot + cracker tassel at fist [0, 0, 0]
    add_torus_ring(m, [0.0, 0.015, 0.0], 0.018, 0.005, 0.006, uv_red, axis='x', n_seg=18, n_sides=7)
    add_sphere(m, [0.0, -0.022, 0.005], [0.011, 0.011, 0.011], uv_cream, 7, 10)
    sweep_curve(m, [[0.0, -0.030, 0.005], [0.005, -0.065, 0.032], [0.008, -0.095, 0.058]],
                [0.006, 0.010, 0.003], [0.006, 0.010, 0.003], uv_red, n_sides=8)
    # Twin braided wool sling cords hanging down +Z (z = 0.0 .. +0.42 m)
    for sy, uv_c in ((1.0, uv_cream), (-1.0, uv_red)):
        c_pts = [
            [0.0, sy * 0.018, 0.008],
            [sy * 0.008, sy * 0.032, 0.14],
            [sy * 0.010, sy * 0.044, 0.28],
            [0.0, sy * 0.052, 0.40],
        ]
        sweep_curve(m, c_pts, 0.0055, 0.0055, uv_c, n_sides=8, flute_amp=0.16, flute_freq=4)
    # Cupped diamond leather stone-pouch at bottom (z = 0.39 .. 0.46 m) + river sling-stone nestled inside!
    pouch_pts = [[0.0, -0.056, 0.40], [0.0, -0.028, 0.445], [0.0, 0.0, 0.458], [0.0, 0.028, 0.445], [0.0, 0.056, 0.40]]
    sweep_curve(m, pouch_pts, [0.008, 0.024, 0.030, 0.024, 0.008], [0.005, 0.008, 0.009, 0.008, 0.005], uv_leather, n_sides=12)
    add_sphere(m, [0.0, 0.0, 0.428], [0.024, 0.028, 0.022], uv_stone, 9, 14)

    entry = prop_entry(
        'htalei_sling',
        'Hill Talei Braided Cream & Iron-Red Wool Habaila Shepherd Sling',
        'R', 'fist', 'talovolci', 'Hill Talei (Ausari)', 'Hill Talei Panoply & Rural Sports',
        kind='tool',
        hang=[0, 0, 1],
    )
    return single_node_scene('htalei_sling', m), atlas.encode_blobs(), entry


def build_14_htalei_shears():
    atlas = PbrAtlas1024()
    uv_spring = atlas.set_slot(0, 'metal.steel.hammered', tint=(0.48, 0.50, 0.54), metallic=0.90, rough_bias=-0.12)
    uv_blade = atlas.set_slot(1, 'metal.steel.hammered', tint=(0.76, 0.79, 0.84), metallic=0.95, rough_bias=-0.30)
    uv_wrap = atlas.set_slot(2, 'leather.cuir_bouilli', tint=(0.54, 0.30, 0.18), rough_bias=0.04)

    m = SculptMesh()
    # Forged U-bow spring iron sheep-shearing blades (0.32 m: y = -0.095 .. +0.225 m)
    # Circular flat forged U-bow spring behind the fist (-0.095 .. -0.030 m)
    bow_pts = []
    for a in np.linspace(-0.15 * math.pi, 1.15 * math.pi, 22):
        bow_pts.append([0.0, -0.062 - 0.034 * math.sin(a), 0.028 * math.cos(a)])
    sweep_curve(m, bow_pts, 0.011, 0.0038, uv_spring, n_sides=10)
    # Twin shanks through the fist (-0.032 .. +0.068 m)
    for sz, sx in ((1.0, 0.004), (-1.0, -0.004)):
        shank = [[sx, -0.032, sz * 0.024], [sx, 0.015, sz * 0.020], [sx, 0.068, sz * 0.016]]
        sweep_curve(m, shank, 0.0085, 0.0065, uv_wrap if sz > 0 else uv_spring, n_sides=10)
        # Triangular bevelled shearing blade (+0.068 .. +0.225 m), scissoring slightly open in Z
        sp_yz = [(sz * 0.026, 0.068), (sz * 0.034, 0.145), (sz * 0.022, 0.225)]
        ed_yz = [(sz * -0.004, 0.068), (sz * 0.008, 0.145), (sz * 0.019, 0.225)]
        sub = SculptMesh()
        add_blade_loft(sub, sp_yz, ed_yz, [0.0045, 0.0038, 0.0018], uv_blade, fuller=0.05, diamond_sharp=0.10)
        sub.transform(np.eye(3), t=(sx * 1.3, 0.0, 0.0))
        Ps, Ns, UVs, Ts = sub.finalize()
        m.add_raw(Ps, Ns, UVs, Ts)

    entry = prop_entry(
        'htalei_shears',
        'Hill Talei Forged U-Bow Spring Iron Sheep-Shearing Blades',
        'R', 'fist', 'talovolci', 'Hill Talei (Ausari)', 'Hill Talei Panoply & Rural Sports',
        kind='tool',
        blade=[0.07, 0.23],
    )
    return single_node_scene('htalei_shears', m), atlas.encode_blobs(), entry


def build_15_htalei_pelota_ball():
    atlas = PbrAtlas1024()
    # Top hero: stitched figure-8 buckskin leather cover over tightly wound wool pelota handball
    atlas.set_hero_base('leather.buckskin', tint=(0.94, 0.78, 0.56), contrast=1.14, rough_bias=-0.08, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    seam = (132, 34, 24, 240)
    thread = (242, 228, 198, 245)
    for y_s in (168, 344):
        d.line([(0, y_s), (512, y_s)], fill=seam, width=8)
        for sx in range(8, 508, 22):
            d.line([(sx, y_s - 12), (sx + 10, y_s + 12)], fill=thread, width=4)
    atlas.overlay_hero_art(im, met_val=0.0, rough_val=0.46, bump_strength=3.2, half='top')

    m = SculptMesh()
    # r = 0.042 m nestled cleanly in cupped palm (+X out of palm, +Z toward fingers)
    add_sphere(m, [0.040, 0.0, 0.014], [0.042, 0.042, 0.042], PbrAtlas1024.UV_HERO_TOP, n_lat=14, n_lon=22)

    entry = prop_entry(
        'htalei_pelota_ball',
        'Hill Talei Stitched Leather-Wrapped Wool Gable-Wall Pelota Ball',
        'R', 'wide', 'talovolci', 'Hill Talei (Ausari)', 'Hill Talei Panoply & Rural Sports',
        kind='tool',
    )
    return single_node_scene('htalei_pelota_ball', m), atlas.encode_blobs(), entry


# ==============================================================================
# MANTIS, RESINMONGER ESTATES & STAGE B3 (16..18)
# ==============================================================================
def build_16_mn_mingaf_scoring_knife():
    atlas = PbrAtlas1024()
    uv_wood = atlas.set_slot(0, 'wood.mahogany', tint=(0.66, 0.40, 0.22), contrast=1.16, rough_bias=-0.08)
    uv_iron = atlas.set_slot(1, 'metal.steel.hammered', tint=(0.68, 0.71, 0.76), metallic=0.93, rough_bias=-0.24)
    uv_brass = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.18, 0.94, 0.46), metallic=0.92, rough_bias=-0.28)
    uv_resin = atlas.set_slot(3, 'bark.amber', tint=(1.14, 0.84, 0.36), contrast=1.20, rough_bias=-0.28)

    m = SculptMesh()
    # Double-ended Izani/Dasri mingaf frankincense bark-scoring chisel & resin-scraping blade (0.28 m: -0.14 .. +0.14 m)
    # Turned hardwood central grip (-0.062 .. +0.062 m) + twin brass ferrules
    add_lathe(m, [0, 0, 0], 'y', [(-0.062, 0.015), (-0.025, 0.0175), (0.025, 0.0175), (0.062, 0.015)],
              uv_wood, n_sides=18, cap0=True, cap1=True)
    for yf in (-0.066, 0.066):
        add_lathe(m, [0, yf, 0], 'y', [(-0.008, 0.0155), (0.008, 0.0155)], uv_brass, n_sides=18, cap0=True, cap1=True)
    # Top (+Y: +0.072 .. +0.142 m): curved hooked bark-scoring chisel blade (sharp cutting bevel toward +Z!)
    top_sp = [(-0.010, 0.070), (-0.012, 0.105), (-0.006, 0.132), (0.016, 0.142)]
    top_ed = [(0.014, 0.070), (0.024, 0.105), (0.034, 0.130), (0.036, 0.142)]
    add_blade_loft(m, top_sp, top_ed, [0.006, 0.005, 0.004, 0.002], uv_iron, fuller=0.08, diamond_sharp=0.10)
    # Bottom (-Y: -0.072 .. -0.140 m): flared flat spatula scraper blade (for lifting hardened frankincense tears)
    bot_sp = [(-0.010, -0.070), (-0.018, -0.108), (-0.026, -0.138), (-0.024, -0.142)]
    bot_ed = [(0.010, -0.070), (0.018, -0.108), (0.026, -0.138), (0.024, -0.142)]
    add_blade_loft(m, bot_sp, bot_ed, [0.006, 0.0045, 0.0025, 0.0012], uv_iron, fuller=0.04, diamond_sharp=0.25)
    # Tiny golden resin bead adhered near chisel shoulder for unmistakable craft storytelling
    add_sphere(m, [0.004, 0.095, 0.018], [0.004, 0.005, 0.004], uv_resin, 6, 8)

    entry = prop_entry(
        'mn_mingaf_scoring_knife',
        'Mantis Double-Ended Iron Mingaf Frankincense Scoring & Scraping Knife',
        'R', 'fist', 'dasri', 'Mantis & Resinmonger Estates', 'Mantis Frankincense Trade',
        kind='dagger',
        blade=[0.07, 0.145],
    )
    return single_node_scene('mn_mingaf_scoring_knife', m), atlas.encode_blobs(), entry


def build_17_mn_resin_tapper_basket():
    atlas = PbrAtlas1024()
    uv_palm = atlas.set_slot(0, 'straw.reed.plaited', tint=(0.94, 0.84, 0.58), contrast=1.18, rough_bias=0.04, repeat=2.0)
    uv_rope = atlas.set_slot(1, 'fibre.rope', tint=(0.86, 0.74, 0.52), rough_bias=0.06)
    uv_amber = atlas.set_slot(2, 'bark.amber', tint=(1.18, 0.86, 0.36), contrast=1.22, rough_bias=-0.30)
    uv_white_tear = atlas.set_slot(3, 'stone.alabaster', tint=(0.98, 0.94, 0.82), contrast=1.10, rough_bias=-0.18)

    m = SculptMesh()
    # Wide-mouthed plaited palm-leaf resin-collecting basket (`hang: [0, 0, 1]` -> hangs plumb down +Z!)
    # Braided palm-fibre bail arch from fist [0, 0, 0] down to basket rim at z = +0.15 m
    bail_pts = [
        [0.0, -0.145, 0.155], [0.0, -0.125, 0.055], [0.0, -0.055, 0.008],
        [0.0, 0.0, 0.0],
        [0.0, 0.055, 0.008], [0.0, 0.125, 0.055], [0.0, 0.145, 0.155],
    ]
    sweep_curve(m, bail_pts, 0.0085, 0.0065, uv_rope, n_sides=10)
    # Wide flared plaited khus basket body (z = +0.15 m rim r=0.152 m down to z = +0.32 m flat base r=0.095 m)
    b_prof = [(0.150, 0.152), (0.195, 0.144), (0.265, 0.124), (0.315, 0.096), (0.322, 0.088)]
    add_lathe(m, [0, 0, 0], 'z', b_prof, uv_palm, n_sides=24, cap0=False, cap1=True)
    # Inner basket wall + braided collar rim
    add_lathe(m, [0, 0, 0], 'z', [(0.150, 0.144), (0.215, 0.132)], uv_palm, n_sides=24, cap0=False, cap1=False, flip=True)
    add_torus_ring(m, [0, 0, 0.150], 0.149, 0.008, 0.009, uv_rope, axis='z', n_seg=26, n_sides=8)
    # Bed of golden-amber & milky-white royal Hojari frankincense resin tears filling the basket (z ~ +0.185..+0.22 m)
    add_polar_disc(m, [0, 0, 0.205], 'z', 0.134, uv_amber, n_seg=22, n_rad=3, camber=-0.022, flip_normal=True)
    rng = np.random.default_rng(4317)
    for k in range(18):
        ang = 2.0 * math.pi * k / 18.0 + float(rng.uniform(-0.12, 0.12))
        rr = float(rng.uniform(0.015, 0.112))
        tx, ty = rr * math.cos(ang), rr * math.sin(ang)
        tz = 0.182 + 0.016 * (rr / 0.12) ** 2
        s_r = float(rng.uniform(0.014, 0.024))
        add_sphere(m, [tx, ty, tz], [s_r, s_r * 1.15, s_r * 0.85], uv_white_tear if k % 3 == 0 else uv_amber, 6, 9)

    entry = prop_entry(
        'mn_resin_tapper_basket',
        'Mantis Plaited Palm-Leaf Tapper Basket of Amber & White Frankincense Tears',
        'L', 'fist', 'dasri', 'Mantis & Resinmonger Estates', 'Mantis Frankincense Trade',
        kind='bucket',
        hang=[0, 0, 1],
        hang_clear=[0.15, 0.14, 0.33],
    )
    return single_node_scene('mn_resin_tapper_basket', m), atlas.encode_blobs(), entry


def build_18_ds_dung_fuel_basket():
    atlas = PbrAtlas1024()
    uv_wicker = atlas.set_slot(0, 'fibre.wicker', tint=(0.86, 0.72, 0.48), contrast=1.20, rough_bias=0.06, repeat=2.0)
    uv_rope = atlas.set_slot(1, 'fibre.rope', tint=(0.68, 0.56, 0.40), rough_bias=0.08)
    uv_dung = atlas.set_slot(2, 'bark.cork', tint=(0.56, 0.44, 0.28), contrast=1.22, rough_bias=0.14)
    uv_brush = atlas.set_slot(3, 'bark.saxaul', tint=(0.62, 0.48, 0.34), contrast=1.18, rough_bias=0.08)

    m = SculptMesh()
    # Conical woven palm-rib fuel basket heaped with dry brushwood & sun-dried dung cakes (`PROPS-NEEDED.md` #37)
    # Heavy goat-hair rope bail along Y, hanging plumb down +Z (`hang: [0, 0, 1]`)
    bail_pts = [
        [0.0, -0.165, 0.165], [0.0, -0.135, 0.055], [0.0, -0.055, 0.008],
        [0.0, 0.0, 0.0],
        [0.0, 0.055, 0.008], [0.0, 0.135, 0.055], [0.0, 0.165, 0.165],
    ]
    sweep_curve(m, bail_pts, 0.0095, 0.0080, uv_rope, n_sides=10)
    # Conical palm-rib basket body (z = +0.16 m wide rim r=0.172 m tapering to conical bottom z = +0.41 m r=0.058 m)
    c_prof = [(0.160, 0.172), (0.225, 0.148), (0.310, 0.108), (0.385, 0.070), (0.412, 0.052)]
    add_lathe(m, [0, 0, 0], 'z', c_prof, uv_wicker, n_sides=22, cap0=False, cap1=True, flute_amp=0.035, flute_freq=11)
    add_torus_ring(m, [0, 0, 0.160], 0.172, 0.009, 0.011, uv_rope, axis='z', n_seg=24, n_sides=8)
    add_torus_ring(m, [0, 0, 0.275], 0.126, 0.006, 0.008, uv_rope, axis='z', n_seg=22, n_sides=7)

    # Mound of moulded round sun-dried dung fuel cakes + jutting dry thorn-brushwood sticks heaped above rim!
    add_polar_disc(m, [0, 0, 0.178], 'z', 0.162, uv_dung, n_seg=20, n_rad=3, camber=-0.045, flip_normal=True)
    cake_specs = [
        (0.055, -0.040, 0.148, 22, 15), (-0.058, 0.038, 0.145, -18, 20),
        (0.012, 0.068, 0.152, 12, -24), (-0.035, -0.062, 0.154, -25, -14),
        (0.005, -0.005, 0.122, 8, 10),
    ]
    for cx_k, cy_k, cz_k, rx_d, ry_d in cake_specs:
        sub = SculptMesh()
        add_lathe(sub, [0, 0, 0], 'z', [(-0.014, 0.048), (-0.006, 0.058), (0.006, 0.058), (0.014, 0.046)],
                  uv_dung, n_sides=14, cap0=True, cap1=True, flute_amp=0.06, flute_freq=5)
        sub.transform(rot_x(rx_d) @ rot_y(ry_d), t=(cx_k, cy_k, cz_k))
        Ps, Ns, UVs, Ts = sub.finalize()
        m.add_raw(Ps, Ns, UVs, Ts)
    # Dry saxaul/thorn brushwood twigs protruding across the heap
    twig_lines = [
        [[-0.18, -0.06, 0.155], [0.0, -0.01, 0.118], [0.19, 0.05, 0.135]],
        [[-0.14, 0.10, 0.150], [0.02, 0.02, 0.112], [0.17, -0.08, 0.142]],
        [[-0.08, -0.15, 0.158], [0.03, 0.01, 0.125], [0.11, 0.16, 0.145]],
        [[0.02, 0.02, 0.112], [0.12, 0.09, 0.092]],
        [[0.0, -0.01, 0.118], [-0.11, -0.11, 0.098]],
    ]
    for tw in twig_lines:
        sweep_curve(m, tw, 0.0065, 0.0065, uv_brush, n_sides=7)

    entry = prop_entry(
        'ds_dung_fuel_basket',
        'Dasri Conical Woven Palm-Rib Fuel Basket of Dry Brushwood & Dung Cakes',
        'L', 'fist', 'dasri', 'Dasri', 'Catch-Bowl Stage B3 Living Off the Land',
        kind='bucket',
        hang=[0, 0, 1],
        hang_clear=[0.17, 0.15, 0.41],
    )
    return single_node_scene('ds_dung_fuel_basket', m), atlas.encode_blobs(), entry


BUILDERS = [
    build_01_guari_mace_club,
    build_02_guari_round_shield,
    build_03_guari_double_dark_goblet,
    build_04_guari_wormwick_flask,
    build_05_guari_khipu,
    build_06_guari_foot_plough,
    build_07_guari_drop_spindle,
    build_08_guari_smelting_blowpipe,
    build_09_htalei_seer_lituus,
    build_10_htalei_bronze_liver,
    build_11_htalei_txalaparta_baton,
    build_12_htalei_shepherd_crook,
    build_13_htalei_sling,
    build_14_htalei_shears,
    build_15_htalei_pelota_ball,
    build_16_mn_mingaf_scoring_knife,
    build_17_mn_resin_tapper_basket,
    build_18_ds_dung_fuel_basket,
]


def verify_written_glb(glb_path):
    assert os.path.isfile(glb_path), f"Missing GLB: {glb_path}"
    fsize = os.path.getsize(glb_path)
    assert fsize > 4096, f"{glb_path}: size {fsize} <= 4096 bytes!"
    j, b = glbio.read_glb(open(glb_path, 'rb').read())
    assert j['asset']['version'] == '2.0'
    assert len(j.get('textures', [])) >= 3, f"{glb_path}: missing PBR textures!"
    tot_tris = 0
    for m in j['meshes']:
        for p in m['primitives']:
            for attr in ('POSITION', 'NORMAL', 'TEXCOORD_0'):
                arr = glbio.accessor(j, b, p['attributes'][attr])
                assert np.isfinite(arr).all(), f"{glb_path}: NaN/Inf in {attr}!"
            idx = glbio.accessor(j, b, p['indices'])
            tot_tris += len(idx) // 3
    return fsize, tot_tris


def upsert_props_json(json_path, new_entries):
    data = json.load(open(json_path, encoding='utf-8'))
    by_new = {e['id']: e for e in new_entries}
    out_list = []
    seen = set()
    for p in data.get('props', []):
        pid = p['id']
        if pid in by_new:
            out_list.append(by_new[pid])
            seen.add(pid)
        else:
            out_list.append(p)
    for e in new_entries:
        if e['id'] not in seen:
            out_list.append(e)
    data['props'] = out_list
    with open(json_path, 'w', encoding='utf-8', newline='\n') as f:
        json.dump(data, f, indent=2, ensure_ascii=False)
        f.write('\n')


def build_all_props():
    os.makedirs(OUT_PROPS, exist_ok=True)
    os.makedirs(GODOT_PROPS, exist_ok=True)

    manifest_props = []
    for idx, build_fn in enumerate(BUILDERS, 1):
        scene_spec, blobs, entry = build_fn()
        pid = entry['id']
        P_all, _, _, T_all = flatten_scene_meshes(scene_spec)
        n_tris = len(T_all)
        assert 250 <= n_tris <= 8000, f"{pid}: triangle count {n_tris} outside [250, 8000]!"

        glb_path = os.path.join(OUT_PROPS, f"{pid}.glb")
        write_bespoke_prop_glb(glb_path, pid, scene_spec, blobs)
        fsize, v_tris = verify_written_glb(glb_path)
        assert v_tris == n_tris

        godot_glb = os.path.join(GODOT_PROPS, f"{pid}.glb")
        shutil.copyfile(glb_path, godot_glb)

        dims = (P_all.max(0) - P_all.min(0)).round(3).tolist()
        lo = P_all.min(0).round(3).tolist()
        hi = P_all.max(0).round(3).tolist()
        print(f"  {idx:02d}. {pid:26s} | {entry['hand']} | {entry['kind']:6s} | {n_tris:4d} tris | {fsize // 1024:3d} KB | dims={dims} | {lo}..{hi}")
        manifest_props.append(entry)

    # Sync both canonical godot/data/characters/props.json and core/charactermodels/data/props.json identically!
    upsert_props_json(GODOT_PROPS_JSON, manifest_props)
    shutil.copyfile(GODOT_PROPS_JSON, CORE_PROPS_JSON)
    print(f"[ehighlands_mantis_props] Built & synced {len(manifest_props)} 1K PBR props to core + godot/data/characters!")


def main():
    ap = argparse.ArgumentParser()
    ap.parse_args()
    build_all_props()


if __name__ == '__main__':
    main()
