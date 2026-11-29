#!/usr/bin/env python3
"""Build rigged 4-legged draft fauna GLB (core/charactermodels/pieces/vehicles/fauna_rigged.glb
and godot/data/vehicles/fauna_rigged.glb).

Contains 4 top-level named root Node3Ds at origin (+Z forward, +Y up, hooves on y = 0.000 m):
  - yak            (humped shoulders 1.28 m, HitchSocket y = 1.24 m)
  - mule           (withers 1.32 m, HitchSocket y = 1.24 m)
  - donkey         (withers 1.08 m, HitchSocket y = 1.02 m)
  - bactrian-camel (twin humps 1.78 m, HitchSocket y = 1.48 m)

Each species has its own 23-joint Skeleton3D skin, smooth multi-bone skinned MeshInstance3D
(2,400-3,600 tris), 512x512 PBR atlas (albedo, normal, metallic-roughness), and HitchSocket node.
Includes 2 seamless glTF animations driving all 4 species:
  - walk       (1.10 s loop tuned to 1.15 m/s 4-beat quadruped stride)
  - idle_graze (4.00 s loop with breathing sway, ear/tail flick, and neck graze dip to y = 0.12 m)
"""
import io
import json
import math
import os
import shutil
import struct
import sys
import numpy as np
from PIL import Image, ImageDraw

TOOLS_DIR = os.path.dirname(os.path.abspath(__file__))
CHAR_DIR = os.path.dirname(TOOLS_DIR)
REPO_ROOT = os.path.dirname(os.path.dirname(CHAR_DIR))

sys.path.insert(0, TOOLS_DIR)
import glbio


# ---------------------------------------------------------------------------
# Math & Rotation Helpers
# ---------------------------------------------------------------------------

def normalize(v):
    v = np.asarray(v, dtype=np.float64)
    n = np.linalg.norm(v)
    return v / n if n > 1e-12 else v


def rot_x(a):
    c, s = math.cos(a), math.sin(a)
    return np.array([[1.0, 0.0, 0.0], [0.0, c, -s], [0.0, s, c]], dtype=np.float64)


def rot_y(a):
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, 0.0, s], [0.0, 1.0, 0.0], [-s, 0.0, c]], dtype=np.float64)


def rot_z(a):
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, -s, 0.0], [s, c, 0.0], [0.0, 0.0, 1.0]], dtype=np.float64)


def smoothstep(edge0, edge1, x):
    t = np.clip((x - edge0) / max(edge1 - edge0, 1e-9), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def catmull_rom_chain(pts, n_samples):
    pts = np.asarray(pts, dtype=np.float64)
    m = len(pts) - 1
    ts = np.linspace(0.0, float(m), n_samples)
    out = np.zeros((n_samples, pts.shape[1]), dtype=np.float64)
    for idx, f in enumerate(ts):
        k = min(m - 1, max(0, int(math.floor(f))))
        u = f - k
        p0 = pts[max(0, k - 1)]
        p1 = pts[k]
        p2 = pts[k + 1]
        p3 = pts[min(m, k + 2)]
        u2, u3 = u * u, u * u * u
        out[idx] = 0.5 * (
            2.0 * p1
            + (-p0 + p2) * u
            + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * u2
            + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * u3
        )
    return out


# ---------------------------------------------------------------------------
# 512x512 Procedural PBR Texture Atlas (8 Tiles in 4x2 Grid, 128x256 each)
# ---------------------------------------------------------------------------
# Tile UV rects: (u0, v0, u1, v1) with safe inner margin so mipmaps never bleed.
TILES = {
    'yak_fur':    (0.00, 0.00, 0.25, 0.50),
    'mule_bay':   (0.25, 0.00, 0.50, 0.50),
    'donkey_dun': (0.50, 0.00, 0.75, 0.50),
    'camel_wool': (0.75, 0.00, 1.00, 0.50),
    'horn_hoof':  (0.00, 0.50, 0.25, 1.00),
    'leather':    (0.25, 0.50, 0.50, 1.00),
    'textile':    (0.50, 0.50, 0.75, 1.00),
    'brass_eye':  (0.75, 0.50, 1.00, 1.00),
}


def map_uv(tile_name, u, v, sub_v=(0.0, 1.0)):
    u0, v0, u1, v1 = TILES[tile_name]
    pad_u, pad_v = 0.014, 0.014
    au0, au1 = u0 + pad_u, u1 - pad_u
    av0, av1 = v0 + pad_v, v1 - pad_v
    sv0 = av0 + (av1 - av0) * sub_v[0]
    sv1 = av0 + (av1 - av0) * sub_v[1]
    uu = au0 + np.clip(u, 0.0, 1.0) * (au1 - au0)
    vv = sv0 + np.clip(v, 0.0, 1.0) * (sv1 - sv0)
    return np.stack([uu, vv], axis=-1)


def _fbm(h, w, freqs, seed):
    rng = np.random.default_rng(seed)
    acc = np.zeros((h, w), dtype=np.float64)
    total = 0.0
    yy = np.linspace(0.0, 1.0, h, endpoint=False)[:, None]
    xx = np.linspace(0.0, 1.0, w, endpoint=False)[None, :]
    for fy, fx, amp in freqs:
        gh, gw = max(2, int(fy)), max(2, int(fx))
        grid = rng.random((gh, gw))
        # Periodic bilinear upsample
        yi = yy * gh
        xi = xx * gw
        y0 = np.floor(yi).astype(int) % gh
        x0 = np.floor(xi).astype(int) % gw
        y1 = (y0 + 1) % gh
        x1 = (x0 + 1) % gw
        wy = smoothstep(0.0, 1.0, yi - np.floor(yi))
        wx = smoothstep(0.0, 1.0, xi - np.floor(xi))
        val = (
            grid[y0, x0] * (1 - wy) * (1 - wx)
            + grid[y0, x1] * (1 - wy) * wx
            + grid[y1, x0] * wy * (1 - wx)
            + grid[y1, x1] * wy * wx
        )
        acc += amp * val
        total += amp
    return acc / max(total, 1e-9)


def build_pbr_atlas(size=512):
    """Synthesize rich 512x512 Albedo (RGB), Normal (RGB), and MetallicRoughness (RGB: G=rough, B=metal)."""
    H = W = size
    tw, th = W // 4, H // 2
    albedo = np.zeros((H, W, 3), dtype=np.float64)
    height_map = np.zeros((H, W), dtype=np.float64)
    rough = np.full((H, W), 0.78, dtype=np.float64)
    metal = np.zeros((H, W), dtype=np.float64)

    yy = np.linspace(0.0, 1.0, th)[:, None]
    xx = np.linspace(0.0, 1.0, tw)[None, :]

    # 0. Yak Fur (dark espresso-charcoal shaggy strands, darker tips)
    f_yak = _fbm(th, tw, [(10, 42, 0.55), (22, 84, 0.35), (6, 14, 0.25)], 101)
    clump = 0.5 + 0.5 * np.sin(xx * 2.0 * math.pi * 14.0 + 2.2 * f_yak)
    shade = 0.65 + 0.55 * f_yak * (0.7 + 0.3 * clump)
    yak_base = np.array([0.165, 0.125, 0.102])[None, None, :] * shade[:, :, None]
    # Slightly warmer brown highlights along mid-coat, near-black skirt hem at bottom
    hem_dark = 1.0 - 0.28 * smoothstep(0.65, 1.0, yy)[:, :, None]
    albedo[0:th, 0:tw] = np.clip(yak_base * hem_dark, 0.03, 0.35)
    height_map[0:th, 0:tw] = 0.65 * f_yak + 0.35 * clump
    rough[0:th, 0:tw] = 0.88 - 0.06 * clump

    # 1. Mule Bay Coat (v: 0..0.68 rich bay brown, 0.68..0.86 tan muzzle/belly, 0.86..1.0 dark points/stripe)
    f_mule = _fbm(th, tw, [(16, 48, 0.6), (32, 96, 0.4), (6, 8, 0.25)], 202)
    bay = np.array([0.46, 0.285, 0.165])
    tan = np.array([0.68, 0.53, 0.38])
    dark_pt = np.array([0.125, 0.092, 0.075])
    w_tan = smoothstep(0.62, 0.74, yy) * (1.0 - smoothstep(0.83, 0.90, yy))
    w_dark = smoothstep(0.84, 0.91, yy)
    c_mule = (
        bay[None, None, :] * (1.0 - w_tan - w_dark)[:, :, None]
        + tan[None, None, :] * w_tan[:, :, None]
        + dark_pt[None, None, :] * w_dark[:, :, None]
    )
    albedo[0:th, tw:2*tw] = np.clip(c_mule * (0.84 + 0.30 * f_mule[:, :, None]), 0.03, 0.95)
    height_map[0:th, tw:2*tw] = 0.35 * f_mule
    rough[0:th, tw:2*tw] = 0.66 + 0.08 * f_mule

    # 2. Donkey Grey-Dun Coat (v: 0..0.62 slate-dun, 0.62..0.84 cream pangare belly/muzzle, 0.84..1.0 dark shoulder cross)
    f_donk = _fbm(th, tw, [(14, 44, 0.55), (28, 88, 0.35), (8, 12, 0.3)], 303)
    dun = np.array([0.53, 0.505, 0.465])
    cream = np.array([0.87, 0.84, 0.78])
    cross_c = np.array([0.19, 0.165, 0.145])
    w_crm = smoothstep(0.58, 0.68, yy) * (1.0 - smoothstep(0.80, 0.87, yy))
    w_crs = smoothstep(0.82, 0.89, yy)
    c_donk = (
        dun[None, None, :] * (1.0 - w_crm - w_crs)[:, :, None]
        + cream[None, None, :] * w_crm[:, :, None]
        + cross_c[None, None, :] * w_crs[:, :, None]
    )
    albedo[0:th, 2*tw:3*tw] = np.clip(c_donk * (0.86 + 0.26 * f_donk[:, :, None]), 0.04, 0.96)
    height_map[0:th, 2*tw:3*tw] = 0.45 * f_donk
    rough[0:th, 2*tw:3*tw] = 0.77 + 0.07 * f_donk

    # 3. Bactrian Camel Wool (v: 0..0.65 warm golden-cinnamon wool, 0.65..1.0 deep umber shaggy mane/hump wool)
    f_cam = _fbm(th, tw, [(18, 22, 0.5), (36, 44, 0.35), (8, 10, 0.35)], 404)
    curls = 0.5 + 0.5 * np.sin(xx * 20.0 + yy * 28.0 + 4.5 * f_cam)
    sandy = np.array([0.67, 0.49, 0.31])
    umber = np.array([0.35, 0.23, 0.145])
    w_umb = smoothstep(0.60, 0.76, yy)
    c_cam = sandy[None, None, :] * (1.0 - w_umb)[:, :, None] + umber[None, None, :] * w_umb[:, :, None]
    albedo[0:th, 3*tw:4*tw] = np.clip(c_cam * (0.80 + 0.34 * (0.65 * f_cam + 0.35 * curls))[:, :, None], 0.04, 0.95)
    height_map[0:th, 3*tw:4*tw] = 0.6 * f_cam + 0.4 * curls
    rough[0:th, 3*tw:4*tw] = 0.90 - 0.05 * curls

    # 4. Horn & Hoof (v: 0..0.55 pale weathered yak horn -> dark tip; v: 0.55..1.0 dark keratin hoof wall)
    f_horn = _fbm(th, tw, [(28, 12, 0.5), (8, 48, 0.5)], 505)
    rings = 0.5 + 0.5 * np.sin(yy * 2.0 * math.pi * 24.0 + 1.5 * f_horn)
    ivory = np.array([0.82, 0.78, 0.68])
    horn_tip = np.array([0.22, 0.185, 0.155])
    hoof_col = np.array([0.14, 0.12, 0.105])
    t_tip = smoothstep(0.28, 0.52, yy)
    w_hoof = smoothstep(0.54, 0.62, yy)
    c_hh = (
        (ivory * (1.0 - t_tip)[:, :, None] + horn_tip * t_tip[:, :, None]) * (1.0 - w_hoof)[:, :, None]
        + hoof_col[None, None, :] * w_hoof[:, :, None]
    )
    albedo[th:2*th, 0:tw] = np.clip(c_hh * (0.86 + 0.22 * rings[:, :, None]), 0.03, 0.95)
    height_map[th:2*th, 0:tw] = 0.55 * rings + 0.35 * f_horn
    rough[th:2*th, 0:tw] = 0.42 + 0.14 * f_horn

    # 5. Oiled Leather & Braided Hemp Rope (v: 0..0.60 dark russet leather, v: 0.60..1.0 braided natural rope)
    f_lth = _fbm(th, tw, [(24, 24, 0.6), (48, 48, 0.4)], 606)
    braid = 0.5 + 0.5 * np.sin((xx * 12.0 + yy * 26.0) * 2.0 * math.pi)
    russet = np.array([0.29, 0.155, 0.092])
    hemp = np.array([0.66, 0.55, 0.38])
    w_rope = smoothstep(0.58, 0.64, yy)
    c_lr = (
        russet[None, None, :] * (0.86 + 0.24 * f_lth[:, :, None]) * (1.0 - w_rope)[:, :, None]
        + hemp[None, None, :] * (0.78 + 0.34 * braid[:, :, None]) * w_rope[:, :, None]
    )
    albedo[th:2*th, tw:2*tw] = np.clip(c_lr, 0.03, 0.95)
    height_map[th:2*th, tw:2*tw] = (1.0 - w_rope) * (0.35 * f_lth) + w_rope * (0.75 * braid + 0.25 * f_lth)
    rough[th:2*th, tw:2*tw] = 0.48 * (1.0 - w_rope) + 0.84 * w_rope

    # 6. Woven Kullu (v: 0..0.5) & Sadu (v: 0.5..1.0) Polychrome Tapestry
    tex_im = Image.new('RGB', (tw, th), (148, 36, 32))
    dr = ImageDraw.Draw(tex_im)
    # Upper half (Kullu yak collar: indigo, saffron, cream, crimson diamonds)
    dr.rectangle([0, 0, tw, th // 2], fill=(34, 48, 82))
    dr.rectangle([0, 8, tw, 22], fill=(176, 42, 34))
    dr.rectangle([0, th // 2 - 22, tw, th // 2 - 8], fill=(176, 42, 34))
    dr.rectangle([0, 22, tw, 28], fill=(224, 164, 44))
    dr.rectangle([0, th // 2 - 28, tw, th // 2 - 22], fill=(224, 164, 44))
    cy_k = th // 4
    for dx in range(-8, tw + 16, 24):
        dr.polygon([(dx, cy_k - 22), (dx + 12, cy_k), (dx, cy_k + 22), (dx - 12, cy_k)], fill=(235, 224, 198))
        dr.polygon([(dx, cy_k - 12), (dx + 6, cy_k), (dx, cy_k + 12), (dx - 6, cy_k)], fill=(186, 44, 36))
    # Lower half (Sadu camel harness: deep madder crimson, charcoal-black, ivory chevrons & mustard stripes)
    y_s0 = th // 2
    dr.rectangle([0, y_s0, tw, th], fill=(154, 32, 28))
    dr.rectangle([0, y_s0 + 10, tw, y_s0 + 24], fill=(28, 25, 24))
    dr.rectangle([0, th - 24, tw, th - 10], fill=(28, 25, 24))
    dr.rectangle([0, y_s0 + 24, tw, y_s0 + 30], fill=(236, 226, 204))
    dr.rectangle([0, th - 30, tw, th - 24], fill=(236, 226, 204))
    cy_s = y_s0 + th // 4
    for dx in range(0, tw + 16, 16):
        dr.polygon([(dx - 8, cy_s + 14), (dx, cy_s - 14), (dx + 8, cy_s + 14)], fill=(236, 226, 204))
        dr.polygon([(dx - 4, cy_s + 14), (dx, cy_s - 2), (dx + 4, cy_s + 14)], fill=(28, 25, 24))
    weave = 0.5 + 0.25 * np.sin(xx * 2.0 * math.pi * 32.0) + 0.25 * np.sin(yy * 2.0 * math.pi * 64.0)
    tex_arr = (np.asarray(tex_im, dtype=np.float64) / 255.0) * (0.86 + 0.22 * weave[:, :, None])
    albedo[th:2*th, 2*tw:3*tw] = np.clip(tex_arr, 0.02, 0.98)
    height_map[th:2*th, 2*tw:3*tw] = 0.65 * weave
    rough[th:2*th, 2*tw:3*tw] = 0.83

    # 7. Brass Hardware (v: 0..0.55) & Glossy Dark Eye (v: 0.55..1.0)
    f_br = _fbm(th, tw, [(14, 14, 0.6), (32, 32, 0.4)], 707)
    brass = np.array([0.85, 0.66, 0.24])[None, None, :] * (0.88 + 0.20 * f_br[:, :, None])
    # Eye sub-tile: dark espresso iris with deep pupil center
    ey = (yy - 0.78) / 0.18
    ex = (xx - 0.50) / 0.36
    er = np.sqrt(ex * ex + ey * ey)
    pupil = 1.0 - smoothstep(0.28, 0.45, er)
    iris = np.array([0.20, 0.125, 0.065])[None, None, :] * (1.0 - 0.82 * pupil[:, :, None])
    w_eye = smoothstep(0.53, 0.58, yy)
    albedo[th:2*th, 3*tw:4*tw] = np.clip(brass * (1.0 - w_eye)[:, :, None] + iris * w_eye[:, :, None], 0.01, 0.98)
    height_map[th:2*th, 3*tw:4*tw] = (1.0 - w_eye) * 0.22 * f_br
    rough[th:2*th, 3*tw:4*tw] = 0.26 * (1.0 - w_eye) + 0.08 * w_eye
    metal[th:2*th, 3*tw:4*tw] = 0.92 * (1.0 - w_eye)

    # Tangent-space normal map from height_map
    dh_dx = np.roll(height_map, -1, axis=1) - np.roll(height_map, 1, axis=1)
    dh_dy = np.roll(height_map, -1, axis=0) - np.roll(height_map, 1, axis=0)
    strength = 2.4
    nx = -dh_dx * strength
    ny = -dh_dy * strength
    nz = np.ones_like(nx)
    nlen = np.sqrt(nx * nx + ny * ny + nz * nz)
    nrm_rgb = np.stack([(nx / nlen) * 0.5 + 0.5, (ny / nlen) * 0.5 + 0.5, (nz / nlen) * 0.5 + 0.5], axis=-1)

    # glTF metallicRoughness: R = occlusion (1.0), G = roughness, B = metallic
    mr_rgb = np.stack([np.ones_like(rough), np.clip(rough, 0.04, 1.0), np.clip(metal, 0.0, 1.0)], axis=-1)

    def to_png_bytes(arr):
        im = Image.fromarray(np.round(np.clip(arr, 0.0, 1.0) * 255.0).astype(np.uint8), mode='RGB')
        buf = io.BytesIO()
        im.save(buf, format='PNG', optimize=True)
        return buf.getvalue()

    return to_png_bytes(albedo), to_png_bytes(nrm_rgb), to_png_bytes(mr_rgb)


# ---------------------------------------------------------------------------
# Skinned Mesh Builder & Geometry Primitives
# ---------------------------------------------------------------------------

BONE_NAMES = [
    'Pelvis',         # 0
    'Spine',          # 1
    'Chest',          # 2
    'Neck1',          # 3
    'Neck2',          # 4
    'Head',           # 5
    'EarL',           # 6
    'EarR',           # 7
    'Tail1',          # 8
    'Tail2',          # 9
    'Tail3',          # 10
    'FrontL_Upper',   # 11
    'FrontL_Lower',   # 12
    'FrontL_Hoof',    # 13
    'FrontR_Upper',   # 14
    'FrontR_Lower',   # 15
    'FrontR_Hoof',    # 16
    'BackL_Upper',    # 17
    'BackL_Lower',    # 18
    'BackL_Hoof',     # 19
    'BackR_Upper',    # 20
    'BackR_Lower',    # 21
    'BackR_Hoof',     # 22
]

BONE_PARENTS = [
    -1,  # 0 Pelvis
    0,   # 1 Spine
    1,   # 2 Chest
    2,   # 3 Neck1
    3,   # 4 Neck2
    4,   # 5 Head
    5,   # 6 EarL
    5,   # 7 EarR
    0,   # 8 Tail1
    8,   # 9 Tail2
    9,   # 10 Tail3
    2,   # 11 FrontL_Upper
    11,  # 12 FrontL_Lower
    12,  # 13 FrontL_Hoof
    2,   # 14 FrontR_Upper
    14,  # 15 FrontR_Lower
    15,  # 16 FrontR_Hoof
    0,   # 17 BackL_Upper
    17,  # 18 BackL_Lower
    18,  # 19 BackL_Hoof
    0,   # 20 BackR_Upper
    20,  # 21 BackR_Lower
    21,  # 22 BackR_Hoof
]

BONE_IDX = {nm: i for i, nm in enumerate(BONE_NAMES)}


def pack_weights(wdict):
    """Convert {bone_name_or_idx: weight} into top-4 sorted (uint8[4] joints, uint8[4] weights summing to 255)."""
    items = []
    for k, w in wdict.items():
        if w > 1e-5:
            bi = BONE_IDX[k] if isinstance(k, str) else int(k)
            items.append((bi, float(w)))
    if not items:
        items = [(0, 1.0)]
    items.sort(key=lambda x: -x[1])
    items = items[:4]
    tot = sum(w for _, w in items)
    ws = [w / tot for _, w in items]
    while len(items) < 4:
        items.append((0, 0.0))
        ws.append(0.0)
    j4 = np.array([bi for bi, _ in items], dtype=np.uint8)
    q4 = np.round(np.array(ws) * 255.0).astype(np.int32)
    q4[0] += 255 - int(q4.sum())
    return j4, q4.astype(np.uint8)


def chain_weights(t, bones):
    """Smooth overlapping Hermite blend across a chain of bones along parameter t in [0, 1]."""
    n = len(bones)
    if n == 1:
        return {bones[0]: 1.0}
    pos = np.clip(t, 0.0, 1.0) * (n - 1)
    k = min(n - 2, int(math.floor(pos)))
    u = smoothstep(0.0, 1.0, pos - k)
    return {bones[k]: 1.0 - u, bones[k + 1]: u}


class MeshAcc:
    def __init__(self):
        self.pos = []
        self.nrm = []
        self.uv = []
        self.jt = []
        self.wt = []
        self.tri = []
        self.v_count = 0

    def add_grid(self, P, UV, weights_grid, closed_u=False, flip=False):
        """Add a ( nr, nc, 3 ) surface grid with smooth area-weighted vertex normals.
        When closed_u=True, column nc-1 wraps to column 0 (seam shares positions/normals, distinct UVs)."""
        nr, nc, _ = P.shape
        base = self.v_count
        self.v_count += nr * nc
        # Compute smooth normals on the grid
        dP_dr = np.zeros_like(P)
        dP_dc = np.zeros_like(P)
        dP_dr[1:-1] = P[2:] - P[:-2]
        dP_dr[0] = P[1] - P[0]
        dP_dr[-1] = P[-1] - P[-2]
        if closed_u:
            # Columns 0..nc-2 are unique around ring; column nc-1 duplicates column 0
            ring = P[:, :-1, :]
            d_ring = np.roll(ring, -1, axis=1) - np.roll(ring, 1, axis=1)
            dP_dc[:, :-1, :] = d_ring
            dP_dc[:, -1, :] = d_ring[:, 0, :]
            dP_dr[:, -1, :] = dP_dr[:, 0, :]
        else:
            dP_dc[:, 1:-1] = P[:, 2:] - P[:, :-2]
            dP_dc[:, 0] = P[:, 1] - P[:, 0]
            dP_dc[:, -1] = P[:, -1] - P[:, -2]

        N = np.cross(dP_dc, dP_dr)
        if flip:
            N = -N
        nlen = np.linalg.norm(N, axis=-1, keepdims=True)
        # Fallback for pole rings where radius -> 0
        pole_mask = (nlen[..., 0] < 1e-9)
        if np.any(pole_mask):
            for r in range(nr):
                if np.all(pole_mask[r]):
                    axis_dir = normalize(P[min(nr - 1, r + 1), 0] - P[max(0, r - 1), 0])
                    if r == 0:
                        axis_dir = -axis_dir
                    N[r, :] = axis_dir if not flip else -axis_dir
            nlen = np.maximum(np.linalg.norm(N, axis=-1, keepdims=True), 1e-9)
        N = N / np.maximum(nlen, 1e-9)

        self.pos.append(P.reshape(-1, 3))
        self.nrm.append(N.reshape(-1, 3))
        self.uv.append(UV.reshape(-1, 2))

        j_arr = np.zeros((nr * nc, 4), dtype=np.uint8)
        w_arr = np.zeros((nr * nc, 4), dtype=np.uint8)
        idx = 0
        for r in range(nr):
            for c in range(nc):
                wdict = weights_grid[r][c] if isinstance(weights_grid[r], list) else weights_grid[r]
                j4, w4 = pack_weights(wdict)
                j_arr[idx] = j4
                w_arr[idx] = w4
                idx += 1
        self.jt.append(j_arr)
        self.wt.append(w_arr)

        tris = []
        for r in range(nr - 1):
            # Skip degenerate pole-to-pole triangles if needed
            for c in range(nc - 1):
                i00 = base + r * nc + c
                i01 = base + r * nc + (c + 1)
                i10 = base + (r + 1) * nc + c
                i11 = base + (r + 1) * nc + (c + 1)
                p00, p01, p10, p11 = P[r, c], P[r, c + 1], P[r + 1, c], P[r + 1, c + 1]
                if np.linalg.norm(np.cross(p01 - p00, p11 - p00)) > 1e-9:
                    tris.append((i00, i11, i01) if flip else (i00, i01, i11))
                if np.linalg.norm(np.cross(p11 - p00, p10 - p00)) > 1e-9:
                    tris.append((i00, i10, i11) if flip else (i00, i11, i10))
        if tris:
            self.tri.append(np.array(tris, dtype=np.uint32))

    def add_tube(self, centers, radii_xy, weight_fn, tile, sub_v=(0.0, 1.0), n_seg=14,
                 cap_start=True, cap_end=True, profile_fn=None, v_fn=None, up_hint=(0.0, 1.0, 0.0)):
        """Parallel-transport lofted organic tube along 3D curve `centers` (M, 3) with radii (M, 2)."""
        centers = np.asarray(centers, dtype=np.float64)
        radii_xy = np.asarray(radii_xy, dtype=np.float64)
        m = len(centers)

        # Build parallel-transport frames so bent necks/horns/limbs NEVER twist or pinch!
        tangents = np.zeros_like(centers)
        tangents[1:-1] = centers[2:] - centers[:-2]
        tangents[0] = centers[1] - centers[0]
        tangents[-1] = centers[-1] - centers[-2]
        for i in range(m):
            tangents[i] = normalize(tangents[i])

        normals = np.zeros_like(centers)
        binormals = np.zeros_like(centers)
        up0 = normalize(up_hint)
        if abs(np.dot(tangents[0], up0)) > 0.94:
            up0 = np.array([0.0, 0.0, 1.0]) if abs(tangents[0][2]) < 0.8 else np.array([1.0, 0.0, 0.0])
        b0 = normalize(np.cross(up0, tangents[0]))
        n0 = normalize(np.cross(tangents[0], b0))
        normals[0], binormals[0] = n0, b0

        for i in range(1, m):
            t_prev, t_cur = tangents[i - 1], tangents[i]
            ax = np.cross(t_prev, t_cur)
            ax_len = np.linalg.norm(ax)
            if ax_len > 1e-7:
                ang = math.acos(float(np.clip(np.dot(t_prev, t_cur), -1.0, 1.0)))
                k = ax / ax_len
                c_a, s_a = math.cos(ang), math.sin(ang)
                n_prev = normals[i - 1]
                n_cur = n_prev * c_a + np.cross(k, n_prev) * s_a + k * np.dot(k, n_prev) * (1.0 - c_a)
            else:
                n_cur = normals[i - 1]
            # Gently stabilize roll toward symmetry plane if tangent lies in YZ plane
            if abs(t_cur[0]) < 1e-4 and abs(up_hint[0]) < 1e-4:
                b_sym = np.array([1.0 if b0[0] >= 0 else -1.0, 0.0, 0.0])
                n_cur = normalize(np.cross(t_cur, b_sym))
            normals[i] = normalize(n_cur)
            binormals[i] = normalize(np.cross(normals[i], t_cur))

        rows_c, rows_r, rows_t, rows_n, rows_b, rows_u = [], [], [], [], [], []
        if cap_start:
            d0 = 0.45 * float(np.mean(radii_xy[0]))
            rows_c.append(centers[0] - tangents[0] * d0)
            rows_r.append(radii_xy[0] * 0.01)
            rows_t.append(tangents[0]); rows_n.append(normals[0]); rows_b.append(binormals[0]); rows_u.append(0.0)
            rows_c.append(centers[0] - tangents[0] * (0.45 * d0))
            rows_r.append(radii_xy[0] * 0.68)
            rows_t.append(tangents[0]); rows_n.append(normals[0]); rows_b.append(binormals[0]); rows_u.append(0.0)

        for i in range(m):
            rows_c.append(centers[i])
            rows_r.append(radii_xy[i])
            rows_t.append(tangents[i]); rows_n.append(normals[i]); rows_b.append(binormals[i])
            rows_u.append(i / max(1.0, float(m - 1)))

        if cap_end:
            d1 = 0.45 * float(np.mean(radii_xy[-1]))
            rows_c.append(centers[-1] + tangents[-1] * (0.45 * d1))
            rows_r.append(radii_xy[-1] * 0.68)
            rows_t.append(tangents[-1]); rows_n.append(normals[-1]); rows_b.append(binormals[-1]); rows_u.append(1.0)
            rows_c.append(centers[-1] + tangents[-1] * d1)
            rows_r.append(radii_xy[-1] * 0.01)
            rows_t.append(tangents[-1]); rows_n.append(normals[-1]); rows_b.append(binormals[-1]); rows_u.append(1.0)

        nr = len(rows_c)
        nc = n_seg + 1
        P = np.zeros((nr, nc, 3), dtype=np.float64)
        UV = np.zeros((nr, nc, 2), dtype=np.float64)
        W_grid = []

        angs = np.linspace(0.0, 2.0 * math.pi, nc)
        angs[-1] = 0.0
        u_ring = np.linspace(0.0, 1.0, nc)

        for r in range(nr):
            s = rows_u[r]
            rx, ry = rows_r[r]
            ctr = rows_c[r]
            nn, bb = rows_n[r], rows_b[r]
            w_row = weight_fn(s)
            row_weights = []
            for c_i in range(nc):
                a = angs[c_i]
                sa, ca = math.sin(a), math.cos(a)
                dx, dy = rx * sa, ry * ca
                if profile_fn is not None:
                    dx, dy = profile_fn(s, a, dx, dy)
                pt = ctr + bb * dx + nn * dy
                P[r, c_i] = pt
                vv = v_fn(s, a, pt) if v_fn is not None else s
                UV[r, c_i] = map_uv(tile, u_ring[c_i], vv, sub_v=sub_v)
                row_weights.append(w_row(a, pt) if callable(w_row) else w_row)
            W_grid.append(row_weights)

        self.add_grid(P, UV, W_grid, closed_u=True, flip=True)

    def add_hoof_tube(self, joints_xyz, radii_xz, foot_len, cloven, weight_top, leg_bones,
                      coat_tile, coat_sub_v, hoof_sub_v=(0.58, 0.96), n_seg=10):
        """Build a continuous multi-ring vertical leg + hoof resting flush on y = 0.000 m."""
        # Sample dense vertical rings along Upper -> Lower -> Fetlock -> Coronet -> Sole (y=0.0)
        p_hip, p_mid, p_fet = [np.asarray(p, dtype=np.float64) for p in joints_xyz]
        r_hip, r_mid, r_fet, r_hoof = radii_xz
        # Limb segments: 5 rings upper, 5 rings lower, 3 rings pastern/hoof down to y=0.000 + flat sole cap
        ring_specs = []
        for k in range(5):
            u = k / 4.0
            c = p_hip * (1.0 - u) + p_mid * u
            # Subtle muscle swell in upper segment
            swell = 1.0 + 0.14 * math.sin(math.pi * u)
            rx = (r_hip[0] * (1 - u) + r_mid[0] * u) * swell
            rz = (r_hip[1] * (1 - u) + r_mid[1] * u) * swell
            if k == 4:
                rx *= 1.06; rz *= 1.06  # knee/hock joint contour
            w_top = max(0.0, 0.42 * (1.0 - u / 0.45))
            w_low = max(0.0, (u - 0.72) / 0.56)
            w_up = 1.0 - w_top - w_low
            wd = {weight_top: w_top, leg_bones[0]: w_up, leg_bones[1]: w_low}
            ring_specs.append((c, rx, rz, 0.0, wd, False))

        for k in range(1, 5):
            u = k / 4.0
            c = p_mid * (1.0 - u) + p_fet * u
            rx = r_mid[0] * (1 - u) + r_fet[0] * u
            rz = r_mid[1] * (1 - u) + r_fet[1] * u
            w_up = max(0.0, 0.28 * (1.0 - u / 0.35))
            w_hf = max(0.0, (u - 0.75) / 0.50)
            w_lo = 1.0 - w_up - w_hf
            wd = {leg_bones[0]: w_up, leg_bones[1]: w_lo, leg_bones[2]: w_hf}
            ring_specs.append((c, rx, rz, 0.0, wd, False))

        # Hoof / foot pad from fetlock down to exact y = 0.000 m
        coronet = np.array([p_fet[0], max(0.045, p_fet[1] * 0.48), p_fet[2] + foot_len * 0.22])
        sole = np.array([p_fet[0], 0.0, p_fet[2] + foot_len * 0.42])
        ring_specs.append((coronet, r_hoof[0] * 0.92, r_hoof[1] * 0.90, 0.0, {leg_bones[1]: 0.2, leg_bones[2]: 0.8}, True))
        ring_specs.append((sole + np.array([0.0, 0.012, 0.0]), r_hoof[0] * 1.04, r_hoof[1] * 1.08, foot_len * 0.12, {leg_bones[2]: 1.0}, True))
        ring_specs.append((sole, r_hoof[0] * 1.02, r_hoof[1] * 1.06, foot_len * 0.12, {leg_bones[2]: 1.0}, True))
        ring_specs.append((sole, 0.002, 0.002, foot_len * 0.10, {leg_bones[2]: 1.0}, True))

        # Split coat vs hoof at coronet so UVs never stretch across tile boundary!
        nc = n_seg + 1
        angs = np.linspace(0.0, 2.0 * math.pi, nc)
        angs[-1] = 0.0
        u_ring = np.linspace(0.0, 1.0, nc)

        for part_is_hoof, r_slice in ((False, ring_specs[:10]), (True, ring_specs[9:])):
            nr = len(r_slice)
            P = np.zeros((nr, nc, 3), dtype=np.float64)
            UV = np.zeros((nr, nc, 2), dtype=np.float64)
            Wg = []
            tile = 'horn_hoof' if part_is_hoof else coat_tile
            sub_v = hoof_sub_v if part_is_hoof else coat_sub_v
            for r_i, (ctr, rx, rz, z_toe, wd, _) in enumerate(r_slice):
                vv = r_i / max(1.0, float(nr - 1))
                row_w = []
                for c_i in range(nc):
                    a = angs[c_i]
                    sa, ca = math.sin(a), math.cos(a)  # ca=+1 is front (+Z)
                    cleft = 1.0
                    if cloven and part_is_hoof and ca > 0.35 and r_i < nr - 1:
                        # Subtle cloven cleft indentation at front center of hoof/pad
                        cleft = 1.0 - 0.24 * math.exp(-((sa / 0.28) ** 2))
                    P[r_i, c_i] = np.array([
                        ctr[0] + rx * sa,
                        ctr[1],
                        ctr[2] + (rz * ca + (z_toe if ca > 0 else 0.0)) * cleft,
                    ])
                    UV[r_i, c_i] = map_uv(tile, u_ring[c_i], vv, sub_v=sub_v)
                    row_w.append(wd)
                Wg.append(row_w)
            # With angs from 0 (+Z) -> pi/2 (+X), cross(d_col, d_row_downward) points INWARD unless flipped;
            # let's check: d_col at a=0 is (+X, 0, 0), d_row is (0, -Y, 0); (+X) x (-Y) = (0, 0, -Z), opposite (+Z)!
            # So flip=True gives outward normals (+Z at a=0)!
            self.add_grid(P, UV, Wg, closed_u=True, flip=True)

    def add_torus_ring(self, center, normal_axis, major_r, minor_r, bone_weights, tile='brass_eye',
                       sub_v=(0.05, 0.48), n_maj=14, n_min=6):
        """3D torus ring (nose-ring, harness ring, hitch ring)."""
        ctr = np.asarray(center, dtype=np.float64)
        n_ax = normalize(normal_axis)
        ref = np.array([0.0, 1.0, 0.0]) if abs(n_ax[1]) < 0.9 else np.array([1.0, 0.0, 0.0])
        u_ax = normalize(np.cross(ref, n_ax))
        v_ax = normalize(np.cross(n_ax, u_ax))
        nr, nc = n_maj + 1, n_min + 1
        P = np.zeros((nr, nc, 3), dtype=np.float64)
        UV = np.zeros((nr, nc, 2), dtype=np.float64)
        Wg = []
        a_maj = np.linspace(0.0, 2.0 * math.pi, nr); a_maj[-1] = 0.0
        a_min = np.linspace(0.0, 2.0 * math.pi, nc); a_min[-1] = 0.0
        for i in range(nr):
            th = a_maj[i]
            radial = math.cos(th) * u_ax + math.sin(th) * v_ax
            ring_c = ctr + major_r * radial
            Wg.append([bone_weights] * nc)
            for j in range(nc):
                ph = a_min[j]
                P[i, j] = ring_c + minor_r * (math.cos(ph) * radial + math.sin(ph) * n_ax)
                UV[i, j] = map_uv(tile, j / float(n_min), i / float(n_maj), sub_v=sub_v)
        self.add_grid(P, UV, Wg, closed_u=True, flip=True)

    def add_harness_band(self, ring_pts_fn, width, thick, weight_fn, tile, sub_v=(0.05, 0.48), n_u=20):
        """Closed 3D collar/strap band hugging body cross-section."""
        us = np.linspace(0.0, 2.0 * math.pi, n_u + 1)
        us[-1] = 0.0
        # 5 cross-section corners around the strap so both outer face & edges catch light cleanly
        prof = [(-0.5, -0.2), (-0.5, 1.0), (0.5, 1.0), (0.5, -0.2), (-0.5, -0.2)]
        nr, nc = n_u + 1, len(prof)
        P = np.zeros((nr, nc, 3), dtype=np.float64)
        UV = np.zeros((nr, nc, 2), dtype=np.float64)
        Wg = []
        pts = np.array([ring_pts_fn(a) for a in us], dtype=np.float64)
        tang = np.roll(pts[:-1], -1, axis=0) - np.roll(pts[:-1], 1, axis=0)
        tang = np.vstack([tang, tang[0:1]])
        for i in range(nr):
            t_vec = normalize(tang[i])
            p0 = pts[i]
            # Outward normal from strap center
            out_n = normalize(np.array([math.sin(us[i]), math.cos(us[i]) * 0.7, 0.25]))
            out_n = normalize(out_n - t_vec * np.dot(out_n, t_vec))
            side_b = normalize(np.cross(t_vec, out_n))
            wd = weight_fn(us[i], p0)
            Wg.append([wd] * nc)
            for j, (sw, st) in enumerate(prof):
                P[i, j] = p0 + side_b * (sw * width) + out_n * (st * thick)
                UV[i, j] = map_uv(tile, (i / float(n_u)) * 2.0 % 1.0, (sw + 0.5), sub_v=sub_v)
        self.add_grid(P, UV, Wg, closed_u=False, flip=False)

    def add_skirt_curtain(self, side_sign, z0, z1, y_top_fn, y_hem_fn, x_top_fn, x_flare,
                          weight_fn, tile, sub_v=(0.25, 0.98), nz=14, ny=4):
        """Double-sided sculpted shaggy skirt/mane fringe curtain with organic ragged wave hem."""
        zs = np.linspace(z0, z1, nz)
        ws = np.linspace(0.0, 1.0, ny)
        for face in (False, True):
            P = np.zeros((ny, nz, 3), dtype=np.float64)
            UV = np.zeros((ny, nz, 2), dtype=np.float64)
            Wg = []
            for r_i, w in enumerate(ws):
                row_w = []
                for c_i, z in enumerate(zs):
                    u = c_i / max(1.0, float(nz - 1))
                    yt = y_top_fn(u, z)
                    yh = y_hem_fn(u, z) + 0.032 * math.sin(u * 19.0 + side_sign * 1.3) + 0.018 * math.cos(u * 37.0)
                    xt = x_top_fn(u, z)
                    wave_x = 0.014 * w * math.sin(u * 23.0 + w * 2.5)
                    thick_off = (0.008 if face else -0.008) * (1.0 - 0.6 * w)
                    px = side_sign * (xt + x_flare * (w ** 1.15) + wave_x + thick_off)
                    py = yt + (yh - yt) * w
                    P[r_i, c_i] = np.array([px, py, z])
                    UV[r_i, c_i] = map_uv(tile, u, w, sub_v=sub_v)
                    row_w.append(weight_fn(u, w, P[r_i, c_i]))
                Wg.append(row_w)
            flip = (side_sign > 0) ^ face
            self.add_grid(P, UV, Wg, closed_u=False, flip=flip)

    def finalize(self):
        return (
            np.concatenate(self.pos, axis=0).astype(np.float32),
            np.concatenate(self.nrm, axis=0).astype(np.float32),
            np.concatenate(self.uv, axis=0).astype(np.float32),
            np.concatenate(self.jt, axis=0).astype(np.uint8),
            np.concatenate(self.wt, axis=0).astype(np.uint8),
            np.concatenate(self.tri, axis=0).astype(np.uint32),
        )


# ---------------------------------------------------------------------------
# Species Builders (Exact Metric Proportions, Silhouettes, Collars & HitchSockets)
# ---------------------------------------------------------------------------

def add_eyes_and_ears(acc, head_eye_pos, eye_r, ear_piv_L, ear_len, ear_rad, ear_tilt_z, ear_tile, ear_sub_v):
    for s, ear_bone in ((1.0, 'EarL'), (-1.0, 'EarR')):
        ex, ey, ez = s * head_eye_pos[0], head_eye_pos[1], head_eye_pos[2]
        e_pts = [
            [ex, ey, ez - eye_r * 0.9],
            [ex + s * eye_r * 0.22, ey, ez],
            [ex, ey, ez + eye_r * 0.9],
        ]
        acc.add_tube(e_pts, [[eye_r * 0.65, eye_r * 0.85], [eye_r * 0.75, eye_r * 0.95], [eye_r * 0.65, eye_r * 0.85]],
                     lambda _: {'Head': 1.0}, 'brass_eye', sub_v=(0.60, 0.96), n_seg=8)

        # Sculpted cupped ear along ear bone
        px, py, pz = s * ear_piv_L[0], ear_piv_L[1], ear_piv_L[2]
        dir_vec = normalize([s * math.sin(ear_tilt_z), math.cos(ear_tilt_z), 0.08])
        e_curve = [
            np.array([px, py, pz]),
            np.array([px, py, pz]) + dir_vec * (ear_len * 0.48),
            np.array([px, py, pz]) + dir_vec * (ear_len * 0.86) + np.array([s * 0.01, 0.0, 0.01]),
            np.array([px, py, pz]) + dir_vec * ear_len,
        ]
        e_rads = [
            [ear_rad[0] * 0.78, ear_rad[1] * 0.85],
            [ear_rad[0] * 1.05, ear_rad[1] * 1.00],
            [ear_rad[0] * 0.68, ear_rad[1] * 0.65],
            [ear_rad[0] * 0.18, ear_rad[1] * 0.18],
        ]
        acc.add_tube(
            e_curve, e_rads,
            lambda u, eb=ear_bone: {'Head': max(0.0, 1.0 - u * 3.0), eb: min(1.0, u * 3.0)},
            ear_tile, sub_v=ear_sub_v, n_seg=8,
        )


def build_yak():
    """Shaggy Cempu highland yak: shoulders 1.28 m, HitchSocket at y = 1.24 m."""
    jpos = np.zeros((len(BONE_NAMES), 3), dtype=np.float64)
    jpos[BONE_IDX['Pelvis']] = [0.0, 0.96, -0.58]
    jpos[BONE_IDX['Spine']]  = [0.0, 0.99, -0.05]
    jpos[BONE_IDX['Chest']]  = [0.0, 0.98,  0.46]
    jpos[BONE_IDX['Neck1']]  = [0.0, 0.96,  0.68]
    jpos[BONE_IDX['Neck2']]  = [0.0, 0.95,  0.90]
    jpos[BONE_IDX['Head']]   = [0.0, 0.94,  1.08]
    jpos[BONE_IDX['EarL']]   = [0.13, 0.98, 1.10]
    jpos[BONE_IDX['EarR']]   = [-0.13, 0.98, 1.10]
    jpos[BONE_IDX['Tail1']]  = [0.0, 1.05, -0.92]
    jpos[BONE_IDX['Tail2']]  = [0.0, 0.82, -1.03]
    jpos[BONE_IDX['Tail3']]  = [0.0, 0.56, -1.06]
    for s, pre in ((1.0, 'FrontL'), (-1.0, 'FrontR')):
        jpos[BONE_IDX[pre + '_Upper']] = [s * 0.21, 0.78, 0.48]
        jpos[BONE_IDX[pre + '_Lower']] = [s * 0.20, 0.40, 0.46]
        jpos[BONE_IDX[pre + '_Hoof']]  = [s * 0.20, 0.14, 0.49]
    for s, pre in ((1.0, 'BackL'), (-1.0, 'BackR')):
        jpos[BONE_IDX[pre + '_Upper']] = [s * 0.22, 0.82, -0.58]
        jpos[BONE_IDX[pre + '_Lower']] = [s * 0.21, 0.43, -0.66]
        jpos[BONE_IDX[pre + '_Hoof']]  = [s * 0.21, 0.14, -0.61]

    acc = MeshAcc()
    # Continuous trunk -> shoulder hump (peaking at y = 1.28 m!) -> thick low neck -> broad yak skull -> muzzle
    # Knot format: [x, y_center, z, rx, ry]
    knots = [
        [0.0, 0.96, -0.92, 0.16, 0.18],
        [0.0, 0.95, -0.72, 0.31, 0.30],
        [0.0, 0.93, -0.35, 0.38, 0.34],
        [0.0, 0.92,  0.08, 0.40, 0.36],
        [0.0, 0.95,  0.44, 0.36, 0.33],  # Shoulder hump adds +0.16 on dorsal side -> 0.95 + 0.33 = 1.28 m!
        [0.0, 0.94,  0.72, 0.27, 0.29],
        [0.0, 0.93,  0.96, 0.20, 0.23],
        [0.0, 0.93,  1.12, 0.17, 0.18],
        [0.0, 0.84,  1.28, 0.14, 0.14],
        [0.0, 0.74,  1.42, 0.11, 0.10],
        [0.0, 0.68,  1.50, 0.09, 0.08],
    ]
    sp = catmull_rom_chain(knots, 22)

    def yak_profile(s, a, dx, dy):
        # Sculpt unmistakable thoracic wither-hump peaking at y = 1.28 m around z = 0.42 m
        ca = math.cos(a)
        hump_env = math.exp(-(((s - 0.43) / 0.13) ** 2))
        if ca > 0.0:
            dy += 0.085 * hump_env * (ca ** 1.6)
        else:
            # Deep shaggy brisket under chest/neck
            brisket = math.exp(-(((s - 0.56) / 0.16) ** 2))
            dy -= 0.075 * brisket * ((-ca) ** 1.5)
        return dx, dy

    body_bones = ['Pelvis', 'Spine', 'Chest', 'Neck1', 'Neck2', 'Head', 'Head']
    acc.add_tube(sp[:, :3], sp[:, 3:5], lambda s: chain_weights(s, body_bones),
                 'yak_fur', sub_v=(0.05, 0.85), n_seg=16, profile_fn=yak_profile)

    # Shaggy yak skirt fringe down both flanks (tucked cleanly into lower belly curve so top seam blends organically)
    for s_sign in (-1.0, 1.0):
        acc.add_skirt_curtain(
            s_sign, -0.72, 0.62,
            y_top_fn=lambda u, z: 0.78 + 0.03 * math.sin(math.pi * u),
            y_hem_fn=lambda u, z: 0.28 + 0.08 * ((2.0 * u - 1.0) ** 2),
            x_top_fn=lambda u, z: 0.24 + 0.09 * math.sin(math.pi * np.clip(u, 0.0, 1.0)),
            x_flare=0.085,
            weight_fn=lambda u, w, pt: chain_weights(u, ['Pelvis', 'Spine', 'Chest']),
            tile='yak_fur', sub_v=(0.35, 0.98), nz=11, ny=3,
        )
    # Shaggy throat / dewlap fringe under neck (follows Neck1 -> Neck2 -> Head smoothly during graze)
    for s_sign in (-1.0, 1.0):
        acc.add_skirt_curtain(
            s_sign, 0.68, 1.18,
            y_top_fn=lambda u, z: 0.84 - 0.05 * u,
            y_hem_fn=lambda u, z: 0.48 + 0.06 * u,
            x_top_fn=lambda u, z: 0.09 * (1.0 - 0.35 * u),
            x_flare=0.04,
            weight_fn=lambda u, w, pt: chain_weights(u, ['Neck1', 'Neck2', 'Head']),
            tile='yak_fur', sub_v=(0.45, 0.98), nz=5, ny=3,
        )

    # Wide sweeping curved highland yak horns (outward, forward, upward, inward tips)
    for s in (-1.0, 1.0):
        h_pts = catmull_rom_chain([
            [s * 0.11, 1.03, 1.10],
            [s * 0.28, 1.05, 1.11],
            [s * 0.44, 1.13, 1.16],
            [s * 0.52, 1.27, 1.22],
            [s * 0.48, 1.40, 1.25],
        ], 9)
        h_rads = [[0.048 * (1.0 - 0.82 * (i / 8.0)), 0.044 * (1.0 - 0.82 * (i / 8.0))] for i in range(9)]
        acc.add_tube(h_pts, h_rads, lambda _: {'Head': 1.0}, 'horn_hoof', sub_v=(0.04, 0.52),
                     n_seg=8, cap_start=False, cap_end=True)

    # Eyes & furry yak ears
    add_eyes_and_ears(acc, (0.145, 0.93, 1.20), 0.024, (0.14, 0.98, 1.10),
                      0.14, (0.042, 0.022), 1.18, 'yak_fur', (0.15, 0.70))

    # Gleaming brass nose-ring at muzzle septum
    acc.add_torus_ring([0.0, 0.65, 1.53], [0.0, 0.25, 1.0], 0.042, 0.009, {'Head': 1.0}, n_maj=10, n_min=5)

    # Bushy broom tail
    t_pts = catmull_rom_chain([
        [0.0, 1.05, -0.92, 0.045, 0.045],
        [0.0, 0.90, -1.01, 0.075, 0.070],
        [0.0, 0.68, -1.06, 0.105, 0.095],
        [0.0, 0.45, -1.05, 0.085, 0.080],
        [0.0, 0.30, -1.02, 0.025, 0.025],
    ], 9)
    acc.add_tube(t_pts[:, :3], t_pts[:, 3:5], lambda s: chain_weights(s, ['Tail1', 'Tail2', 'Tail3']),
                 'yak_fur', sub_v=(0.30, 0.98), n_seg=8)

    # 4 sturdy cloven-hoofed legs
    for s, pre in ((1.0, 'FrontL'), (-1.0, 'FrontR')):
        acc.add_hoof_tube(
            [jpos[BONE_IDX[pre + '_Upper']], jpos[BONE_IDX[pre + '_Lower']], jpos[BONE_IDX[pre + '_Hoof']]],
            [(0.125, 0.145), (0.068, 0.074), (0.056, 0.060), (0.064, 0.070)],
            foot_len=0.06, cloven=True, weight_top='Chest',
            leg_bones=[pre + '_Upper', pre + '_Lower', pre + '_Hoof'],
            coat_tile='yak_fur', coat_sub_v=(0.20, 0.90), n_seg=8,
        )
    for s, pre in ((1.0, 'BackL'), (-1.0, 'BackR')):
        acc.add_hoof_tube(
            [jpos[BONE_IDX[pre + '_Upper']], jpos[BONE_IDX[pre + '_Lower']], jpos[BONE_IDX[pre + '_Hoof']]],
            [(0.145, 0.175), (0.072, 0.084), (0.056, 0.062), (0.064, 0.070)],
            foot_len=0.06, cloven=True, weight_top='Pelvis',
            leg_bones=[pre + '_Upper', pre + '_Lower', pre + '_Hoof'],
            coat_tile='yak_fur', coat_sub_v=(0.20, 0.90), n_seg=8,
        )

    # Woven Kullu polychrome pack-collar wrapping cleanly over shoulders/neck up to brass hitch ring at y = 1.24 m!
    acc.add_harness_band(
        lambda a: [0.33 * math.sin(a), 0.94 + 0.31 * math.cos(a), 0.56 - 0.08 * math.cos(a)],
        width=0.115, thick=0.026,
        weight_fn=lambda a, p: {'Chest': 0.65, 'Neck1': 0.35},
        tile='textile', sub_v=(0.04, 0.46), n_u=16,
    )
    acc.add_torus_ring([0.0, 1.24, 0.50], [0.0, 0.0, 1.0], 0.042, 0.010, {'Chest': 0.7, 'Neck1': 0.3}, n_maj=10, n_min=5)
    for s in (-1.0, 1.0):
        acc.add_torus_ring([s * 0.32, 0.98, 0.56], [1.0, 0.0, 0.0], 0.036, 0.009, {'Chest': 0.7, 'Neck1': 0.3}, n_maj=10, n_min=5)

    return {
        'name': 'yak',
        'jpos': jpos,
        'mesh': acc.finalize(),
        'hitch': [0.0, 1.24, 0.50],
        'graze_angles': (0.38, 0.28, 0.06),  # (Neck1, Neck2, Head) rad downward to reach y ~ 0.12 m
        'stride_half': 0.28,
        'lift_h': 0.11,
    }


def build_equid(name, withers_y, hitch_y, coat_tile, is_donkey):
    """Build sturdy Royal Pass pack-mule (withers 1.32 m, hitch 1.24 m) or Jamtokku donkey (withers 1.08 m, hitch 1.02 m)."""
    S = withers_y / 1.32  # 1.00 for mule, 0.8182 for donkey
    L_scale = 1.00 if not is_donkey else 0.83

    jpos = np.zeros((len(BONE_NAMES), 3), dtype=np.float64)
    jpos[BONE_IDX['Pelvis']] = [0.0, 1.05 * S, -0.54 * L_scale]
    jpos[BONE_IDX['Spine']]  = [0.0, 1.04 * S, -0.04 * L_scale]
    jpos[BONE_IDX['Chest']]  = [0.0, 1.02 * S,  0.40 * L_scale]
    jpos[BONE_IDX['Neck1']]  = [0.0, 0.94 * S,  0.50 * L_scale]
    jpos[BONE_IDX['Neck2']]  = [0.0, 1.24 * S,  0.68 * L_scale]
    jpos[BONE_IDX['Head']]   = [0.0, 1.48 * S,  0.84 * L_scale]
    jpos[BONE_IDX['EarL']]   = [0.068 * S, 1.58 * S, 0.83 * L_scale]
    jpos[BONE_IDX['EarR']]   = [-0.068 * S, 1.58 * S, 0.83 * L_scale]
    jpos[BONE_IDX['Tail1']]  = [0.0, 1.12 * S, -0.78 * L_scale]
    jpos[BONE_IDX['Tail2']]  = [0.0, 0.90 * S, -0.88 * L_scale]
    jpos[BONE_IDX['Tail3']]  = [0.0, 0.66 * S, -0.91 * L_scale]
    for s, pre in ((1.0, 'FrontL'), (-1.0, 'FrontR')):
        jpos[BONE_IDX[pre + '_Upper']] = [s * 0.155 * S, 0.88 * S, 0.44 * L_scale]
        jpos[BONE_IDX[pre + '_Lower']] = [s * 0.150 * S, 0.46 * S, 0.43 * L_scale]
        jpos[BONE_IDX[pre + '_Hoof']]  = [s * 0.150 * S, 0.15 * S, 0.45 * L_scale]
    for s, pre in ((1.0, 'BackL'), (-1.0, 'BackR')):
        jpos[BONE_IDX[pre + '_Upper']] = [s * 0.165 * S, 0.92 * S, -0.52 * L_scale]
        jpos[BONE_IDX[pre + '_Lower']] = [s * 0.160 * S, 0.49 * S, -0.62 * L_scale]
        jpos[BONE_IDX[pre + '_Hoof']]  = [s * 0.160 * S, 0.15 * S, -0.56 * L_scale]

    acc = MeshAcc()
    bw_mul = 1.06 if is_donkey else 1.0  # Donkey is slightly compact/stockier relative to height
    knots = [
        [0.0, 1.06 * S, -0.78 * L_scale, 0.12 * S * bw_mul, 0.14 * S],
        [0.0, 1.07 * S, -0.60 * L_scale, 0.23 * S * bw_mul, 0.23 * S],  # Croup
        [0.0, 1.03 * S, -0.22 * L_scale, 0.26 * S * bw_mul, 0.25 * S],  # Barrel
        [0.0, 1.02 * S,  0.16 * L_scale, 0.25 * S * bw_mul, 0.26 * S],  # Heart girth
        [0.0, 1.06 * S,  0.44 * L_scale, 0.21 * S * bw_mul, 0.26 * S],  # Withers: 1.06 + 0.26 = 1.32*S (exact 1.32m / 1.08m!)
        [0.0, 1.20 * S,  0.60 * L_scale, 0.14 * S * bw_mul, 0.20 * S],  # Neck base
        [0.0, 1.38 * S,  0.75 * L_scale, 0.10 * S * bw_mul, 0.14 * S],  # Upper neck
        [0.0, 1.50 * S,  0.85 * L_scale, 0.105 * S * bw_mul, 0.12 * S], # Poll / cranium
        [0.0, 1.41 * S,  0.99 * L_scale, 0.090 * S * bw_mul, 0.105 * S],# Forehead / cheek
        [0.0, 1.30 * S,  1.13 * L_scale, 0.068 * S * bw_mul, 0.078 * S],# Bridge of nose
        [0.0, 1.22 * S,  1.23 * L_scale, 0.056 * S * bw_mul, 0.062 * S],# Muzzle / nostrils
    ]
    sp = catmull_rom_chain(knots, 22)

    def equid_v(s, a, pt):
        ca = math.cos(a)
        # Smooth dorsal stripe & Jamtokku donkey shoulder cross
        dorsal = float(smoothstep(0.84, 0.96, ca)) * float(1.0 - smoothstep(0.68, 0.78, s))
        cross_w = 0.0
        if is_donkey:
            cross_w = float(smoothstep(0.05, 0.35, ca)) * math.exp(-(((s - 0.43) / 0.038) ** 2))
        dark_w = min(1.0, dorsal + cross_w)
        muz_w = float(smoothstep(0.83, 0.92, s))
        belly_w = float(smoothstep(-0.28, -0.58, ca)) * float(smoothstep(0.08, 0.16, s)) * float(1.0 - smoothstep(0.55, 0.65, s))
        pale_w = max(muz_w, belly_w) * (1.0 - dark_w)
        base_v = 0.18 + 0.32 * s
        return base_v * (1.0 - pale_w - dark_w) + 0.73 * pale_w + 0.93 * dark_w

    body_bones = ['Pelvis', 'Spine', 'Chest', 'Neck1', 'Neck2', 'Head', 'Head']
    acc.add_tube(sp[:, :3], sp[:, 3:5], lambda s: chain_weights(s, body_bones),
                 coat_tile, sub_v=(0.02, 0.98), n_seg=16, v_fn=equid_v)

    # Upright roached crest mane along neck (weighted identically to neck skin s in 0.42..0.82 so it curves together!)
    mane_pts = catmull_rom_chain([
        [0.0, 1.30 * S, 0.44 * L_scale, 0.018 * S, 0.042 * S],
        [0.0, 1.41 * S, 0.61 * L_scale, 0.020 * S, 0.052 * S],
        [0.0, 1.54 * S, 0.76 * L_scale, 0.018 * S, 0.048 * S],
        [0.0, 1.59 * S, 0.85 * L_scale, 0.014 * S, 0.030 * S],
    ], 8)
    acc.add_tube(mane_pts[:, :3], mane_pts[:, 3:5],
                 lambda s: chain_weights(0.42 + 0.42 * s, body_bones),
                 coat_tile, sub_v=(0.88, 0.98), n_seg=6)

    # Long upright mule / donkey ears (signature silhouette feature!)
    ear_len = 0.25 if is_donkey else 0.24
    add_eyes_and_ears(acc, (0.092 * S * bw_mul, 1.45 * S, 0.95 * L_scale), 0.020 * S,
                      (0.066 * S, 1.56 * S, 0.83 * L_scale), ear_len, (0.036, 0.020),
                      0.26, coat_tile, (0.12, 0.55))

    # Whip-and-switch tail (dark tassel tip)
    t_pts = catmull_rom_chain([
        [0.0, 1.12 * S, -0.78 * L_scale, 0.034 * S, 0.034 * S],
        [0.0, 0.94 * S, -0.87 * L_scale, 0.030 * S, 0.030 * S],
        [0.0, 0.72 * S, -0.91 * L_scale, 0.048 * S, 0.045 * S],
        [0.0, 0.52 * S, -0.90 * L_scale, 0.038 * S, 0.036 * S],
        [0.0, 0.40 * S, -0.88 * L_scale, 0.012 * S, 0.012 * S],
    ], 9)
    acc.add_tube(t_pts[:, :3], t_pts[:, 3:5], lambda s: chain_weights(s, ['Tail1', 'Tail2', 'Tail3']),
                 coat_tile, sub_v=(0.86, 0.98), n_seg=8)

    # 4 clean solid-hoofed equid legs (darker lower cannon points on bay mule)
    coat_leg_sub = (0.35, 0.95) if not is_donkey else (0.15, 0.55)
    for s, pre in ((1.0, 'FrontL'), (-1.0, 'FrontR')):
        acc.add_hoof_tube(
            [jpos[BONE_IDX[pre + '_Upper']], jpos[BONE_IDX[pre + '_Lower']], jpos[BONE_IDX[pre + '_Hoof']]],
            [(0.095 * S, 0.115 * S), (0.050 * S, 0.056 * S), (0.040 * S, 0.044 * S), (0.048 * S, 0.052 * S)],
            foot_len=0.048 * S, cloven=False, weight_top='Chest',
            leg_bones=[pre + '_Upper', pre + '_Lower', pre + '_Hoof'],
            coat_tile=coat_tile, coat_sub_v=coat_leg_sub, n_seg=8,
        )
    for s, pre in ((1.0, 'BackL'), (-1.0, 'BackR')):
        acc.add_hoof_tube(
            [jpos[BONE_IDX[pre + '_Upper']], jpos[BONE_IDX[pre + '_Lower']], jpos[BONE_IDX[pre + '_Hoof']]],
            [(0.115 * S, 0.145 * S), (0.054 * S, 0.064 * S), (0.040 * S, 0.045 * S), (0.048 * S, 0.052 * S)],
            foot_len=0.048 * S, cloven=False, weight_top='Pelvis',
            leg_bones=[pre + '_Upper', pre + '_Lower', pre + '_Hoof'],
            coat_tile=coat_tile, coat_sub_v=coat_leg_sub, n_seg=8,
        )

    # Draft collar wrapping from front brisket up to exact hitch_y (1.24 m mule / 1.02 m donkey), plus girth & brass rings!
    strap_sub = (0.62, 0.96) if is_donkey else (0.06, 0.54)  # Braided rope for donkey, russet leather for mule
    hitch_z = 0.44 * L_scale
    chest_low_y = 0.80 * S
    collar_mid_y = 0.5 * (hitch_y + chest_low_y)
    collar_ry = 0.5 * (hitch_y - chest_low_y)
    acc.add_harness_band(
        lambda a: [0.225 * S * bw_mul * math.sin(a), collar_mid_y + collar_ry * math.cos(a), hitch_z + 0.09 * (1.0 - math.cos(a))],
        width=0.075 * S, thick=0.022 * S,
        weight_fn=lambda a, p: {'Chest': 0.78, 'Neck1': 0.22},
        tile='leather', sub_v=strap_sub, n_u=14,
    )
    # Girth / surcingle band wrapping cleanly around barrel
    acc.add_harness_band(
        lambda a: [0.268 * S * bw_mul * math.sin(a), 1.03 * S + 0.268 * S * math.cos(a), 0.16 * L_scale],
        width=0.072 * S, thick=0.018 * S,
        weight_fn=lambda a, p: {'Chest': 0.7, 'Spine': 0.3},
        tile='leather', sub_v=(0.06, 0.54), n_u=14,
    )
    # Top hitch ring at exact hitch_y + side trace rings + bridle noseband
    acc.add_torus_ring([0.0, hitch_y, hitch_z], [0.0, 0.0, 1.0], 0.038 * S, 0.009 * S, {'Chest': 0.78, 'Neck1': 0.22}, n_maj=10, n_min=5)
    for s in (-1.0, 1.0):
        acc.add_torus_ring([s * 0.23 * S * bw_mul, collar_mid_y, hitch_z + 0.09], [1.0, 0.0, 0.0],
                           0.034 * S, 0.0085 * S, {'Chest': 0.8, 'Neck1': 0.2}, n_maj=10, n_min=5)
    acc.add_harness_band(
        lambda a: [0.064 * S * math.sin(a), 1.27 * S + 0.070 * S * math.cos(a), 1.16 * L_scale],
        width=0.024 * S, thick=0.008 * S,
        weight_fn=lambda a, p: {'Head': 1.0},
        tile='leather', sub_v=(0.06, 0.54), n_u=10,
    )

    # Graze pitch angles calibrated so muzzle descends cleanly to y ~ 0.12 m!
    graze_ang = (1.24, 0.65, -0.22) if not is_donkey else (1.17, 0.60, -0.22)
    return {
        'name': name,
        'jpos': jpos,
        'mesh': acc.finalize(),
        'hitch': [0.0, hitch_y, round(float(hitch_z), 4)],
        'graze_angles': graze_ang,
        'stride_half': 0.30 if not is_donkey else 0.26,
        'lift_h': 0.12 if not is_donkey else 0.10,
    }


def build_bactrian_camel():
    """Tall woolly twin-humped Pass caravan Bactrian camel: humps 1.78 m, HitchSocket at y = 1.48 m."""
    jpos = np.zeros((len(BONE_NAMES), 3), dtype=np.float64)
    jpos[BONE_IDX['Pelvis']] = [0.0, 1.24, -0.62]
    jpos[BONE_IDX['Spine']]  = [0.0, 1.28, -0.02]
    jpos[BONE_IDX['Chest']]  = [0.0, 1.22,  0.46]
    jpos[BONE_IDX['Neck1']]  = [0.0, 1.08,  0.56]  # Deep inside chest brisket (ball-and-socket pivot like mule/donkey!)
    jpos[BONE_IDX['Neck2']]  = [0.0, 1.26,  0.94]
    jpos[BONE_IDX['Head']]   = [0.0, 1.78,  1.18]
    jpos[BONE_IDX['EarL']]   = [0.095, 1.88, 1.15]
    jpos[BONE_IDX['EarR']]   = [-0.095, 1.88, 1.15]
    jpos[BONE_IDX['Tail1']]  = [0.0, 1.28, -0.92]
    jpos[BONE_IDX['Tail2']]  = [0.0, 1.04, -1.00]
    jpos[BONE_IDX['Tail3']]  = [0.0, 0.80, -1.02]
    for s, pre in ((1.0, 'FrontL'), (-1.0, 'FrontR')):
        jpos[BONE_IDX[pre + '_Upper']] = [s * 0.20, 1.04, 0.52]
        jpos[BONE_IDX[pre + '_Lower']] = [s * 0.19, 0.54, 0.50]
        jpos[BONE_IDX[pre + '_Hoof']]  = [s * 0.19, 0.16, 0.53]
    for s, pre in ((1.0, 'BackL'), (-1.0, 'BackR')):
        jpos[BONE_IDX[pre + '_Upper']] = [s * 0.21, 1.08, -0.60]
        jpos[BONE_IDX[pre + '_Lower']] = [s * 0.20, 0.56, -0.70]
        jpos[BONE_IDX[pre + '_Hoof']]  = [s * 0.20, 0.16, -0.64]

    acc = MeshAcc()
    # Continuous trunk + smooth chest-welded U-curved camelid neck + Roman-nosed cleft-lip head
    knots = [
        [0.0, 1.24, -0.92, 0.14, 0.16],
        [0.0, 1.26, -0.68, 0.27, 0.27],
        [0.0, 1.26, -0.34, 0.30, 0.30],  # Hind hump (+0.22 dorsal -> 1.78 m)
        [0.0, 1.22,  0.00, 0.31, 0.27],  # Inter-hump saddle valley (~1.49 m dorsal)
        [0.0, 1.25,  0.36, 0.30, 0.31],  # Fore hump (+0.22 dorsal -> 1.78 m)
        [0.0, 1.17,  0.62, 0.24, 0.27],  # Broad chest / brisket root enclosing Neck1 pivot
        [0.0, 1.13,  0.84, 0.17, 0.22],  # Smooth U-dip emerging from brisket
        [0.0, 1.34,  1.04, 0.135, 0.18], # Ascending mid-neck
        [0.0, 1.64,  1.15, 0.12, 0.14],  # Upper neck / throat latch
        [0.0, 1.80,  1.20, 0.12, 0.13],  # Cranium / brow
        [0.0, 1.76,  1.36, 0.095, 0.105],
        [0.0, 1.70,  1.50, 0.075, 0.085],# Split upper lip / muzzle
    ]
    sp = catmull_rom_chain(knots, 30)

    def camel_profile(s, a, dx, dy):
        ca = math.cos(a)
        # Twin woolly humps peaking cleanly at y = 1.78 m (s ~ 0.19 hind hump, s ~ 0.40 fore hump)
        h1 = math.exp(-(((s - 0.195) / 0.072) ** 2))
        h2 = math.exp(-(((s - 0.405) / 0.075) ** 2))
        if ca > 0.0:
            hump_add = 0.225 * (h1 + h2) * (ca ** 2.2)
            dy += hump_add
            dx *= 1.0 - 0.22 * (h1 + h2) * (ca ** 1.5)
        else:
            tuck = math.exp(-(((s - 0.22) / 0.12) ** 2))
            dy += 0.07 * tuck * ((-ca) ** 1.4)
        return dx, dy

    def camel_v(s, a, pt):
        ca = math.cos(a)
        h_zone = math.exp(-(((s - 0.195) / 0.08) ** 2)) + math.exp(-(((s - 0.405) / 0.08) ** 2))
        hump_w = float(smoothstep(0.25, 0.70, ca)) * float(smoothstep(0.20, 0.65, h_zone))
        mane_w = float(smoothstep(-0.15, -0.55, ca)) * float(smoothstep(0.48, 0.56, s)) * float(1.0 - smoothstep(0.78, 0.86, s))
        dark_w = max(hump_w, mane_w)
        return (0.14 + 0.38 * s) * (1.0 - dark_w) + 0.84 * dark_w

    def camel_spatial_weights(pt, s_hint=0.5):
        """Unified 3D spatial blend field shared by trunk, neck, and throat-mane curtain so zero seam can ever open."""
        z, y = float(pt[2]), float(pt[1])
        if z < -0.35:
            u = float(smoothstep(-0.82, -0.35, z))
            return {'Pelvis': 1.0 - u, 'Spine': u}
        if z < 0.22:
            u = float(smoothstep(-0.35, 0.22, z))
            return {'Spine': 1.0 - u, 'Chest': u}
        if z < 0.50:
            return {'Chest': 1.0}
        # Wide, organic chest -> Neck1 -> Neck2 -> Head falloff along cervical arc
        if z < 0.88 and s_hint < 0.72:
            u = float(smoothstep(0.50, 0.88, z))
            # Keep upper shoulder/fore-hump slope anchored slightly more to Chest
            if y > 1.34 and z < 0.74:
                u *= float(smoothstep(1.48, 1.28, y))
            return {'Chest': 1.0 - u, 'Neck1': u}
        # Along ascending neck & head, blend by arc-progress + height
        if y < 1.68 and z < 1.24 and s_hint < 0.84:
            u2 = float(smoothstep(0.84, 1.08, z)) * 0.6 + float(smoothstep(1.18, 1.56, y)) * 0.4
            u2 = float(np.clip(u2, 0.0, 1.0))
            return {'Neck1': 1.0 - u2, 'Neck2': u2}
        uh = float(smoothstep(1.60, 1.76, y) if z < 1.24 else 1.0)
        return {'Neck2': 1.0 - uh, 'Head': uh}

    acc.add_tube(
        sp[:, :3], sp[:, 3:5],
        lambda s: (lambda a, pt, sh=s: camel_spatial_weights(pt, sh)),
        'camel_wool', sub_v=(0.02, 0.96), n_seg=16, profile_fn=camel_profile, v_fn=camel_v,
    )

    # Thick hanging Bactrian throat & lower-neck wool mane welded deep into chest (z = 0.54..1.16)
    # and sharing the EXACT same camel_spatial_weights(pt) field so it never separates from the chest!
    for s_sign in (-1.0, 1.0):
        acc.add_skirt_curtain(
            s_sign, 0.54, 1.16,
            y_top_fn=lambda u, z: 1.04 + 0.40 * (u ** 1.65),
            y_hem_fn=lambda u, z: 0.76 + 0.08 * (1.0 - math.sin(math.pi * np.clip(u * 1.1, 0.0, 1.0))) + 0.34 * (u ** 1.8),
            x_top_fn=lambda u, z: 0.095 * (1.0 - 0.30 * u),
            x_flare=0.038,
            weight_fn=lambda u, w, pt: camel_spatial_weights([pt[0], pt[1] + 0.14 * w, pt[2]], 0.52 + 0.30 * u),
            tile='camel_wool', sub_v=(0.66, 0.96), nz=8, ny=3,
        )

    # Small rounded furry camel ears & prominent brow eyes
    add_eyes_and_ears(acc, (0.11, 1.81, 1.29), 0.024, (0.095, 1.88, 1.15),
                      0.10, (0.036, 0.024), 0.55, 'camel_wool', (0.65, 0.95))

    # Woolly brush tail
    t_pts = catmull_rom_chain([
        [0.0, 1.28, -0.92, 0.038, 0.038],
        [0.0, 1.08, -0.99, 0.045, 0.042],
        [0.0, 0.86, -1.02, 0.062, 0.055],
        [0.0, 0.70, -1.01, 0.020, 0.020],
    ], 8)
    acc.add_tube(t_pts[:, :3], t_pts[:, 3:5], lambda s: chain_weights(s, ['Tail1', 'Tail2', 'Tail3']),
                 'camel_wool', sub_v=(0.65, 0.96), n_seg=8)

    # 4 long camelid legs with broad cloven cushioned desert foot-pads flat on y = 0.000 m!
    for s, pre in ((1.0, 'FrontL'), (-1.0, 'FrontR')):
        acc.add_hoof_tube(
            [jpos[BONE_IDX[pre + '_Upper']], jpos[BONE_IDX[pre + '_Lower']], jpos[BONE_IDX[pre + '_Hoof']]],
            [(0.135, 0.155), (0.064, 0.070), (0.052, 0.056), (0.082, 0.095)],
            foot_len=0.085, cloven=True, weight_top='Chest',
            leg_bones=[pre + '_Upper', pre + '_Lower', pre + '_Hoof'],
            coat_tile='camel_wool', coat_sub_v=(0.15, 0.80), hoof_sub_v=(0.60, 0.92), n_seg=8,
        )
    for s, pre in ((1.0, 'BackL'), (-1.0, 'BackR')):
        acc.add_hoof_tube(
            [jpos[BONE_IDX[pre + '_Upper']], jpos[BONE_IDX[pre + '_Lower']], jpos[BONE_IDX[pre + '_Hoof']]],
            [(0.145, 0.175), (0.068, 0.078), (0.052, 0.058), (0.080, 0.092)],
            foot_len=0.082, cloven=True, weight_top='Pelvis',
            leg_bones=[pre + '_Upper', pre + '_Lower', pre + '_Hoof'],
            coat_tile='camel_wool', coat_sub_v=(0.15, 0.80), hoof_sub_v=(0.60, 0.92), n_seg=8,
        )

    # Sadu-woven caravan saddle blanket draping cleanly OVER the inter-hump valley (y = 1.50 m) + chest draft harness!
    acc.add_harness_band(
        lambda a: [0.33 * math.sin(a), 1.23 + 0.29 * math.cos(a), 0.00],
        width=0.23, thick=0.026,
        weight_fn=lambda a, p: {'Spine': 0.80, 'Chest': 0.20},
        tile='textile', sub_v=(0.54, 0.96), n_u=16,
    )
    acc.add_harness_band(
        lambda a: [0.265 * math.sin(a), 1.19 + 0.30 * math.cos(a), 0.56 + 0.07 * (1.0 - math.cos(a))],
        width=0.105, thick=0.024,
        weight_fn=lambda a, p: {'Chest': 0.78, 'Neck1': 0.22},
        tile='textile', sub_v=(0.54, 0.96), n_u=14,
    )
    # Brass draft hitch saddle-ring at exact y = 1.48 m!
    acc.add_torus_ring([0.0, 1.48, 0.56], [0.0, 0.2, 1.0], 0.046, 0.011, {'Chest': 0.78, 'Neck1': 0.22}, n_maj=10, n_min=5)
    acc.add_torus_ring([0.0, 1.53, 0.00], [0.0, 1.0, 0.0], 0.046, 0.011, {'Spine': 0.8, 'Chest': 0.2}, n_maj=10, n_min=5)

    return {
        'name': 'bactrian-camel',
        'jpos': jpos,
        'mesh': acc.finalize(),
        'hitch': [0.0, 1.48, 0.56],
        # Balanced 2-joint cervical graze arc from deep chest pivot -> muzzle at y ~ 0.12 m with zero crease!
        'graze_angles': (0.88, 0.66, -0.18),
        'stride_half': 0.32,
        'lift_h': 0.13,
    }


# ---------------------------------------------------------------------------
# Analytical Quadruped IK & Seamless Animation Synthesis (walk & idle_graze)
# ---------------------------------------------------------------------------

def solve_leg_sagittal(p_hip_rest, p_mid_rest, p_hoof_rest, hip_world, hoof_target, is_front, foot_pitch=0.0):
    """Exact 2-bone sagittal (YZ) quadruped IK from rest joint positions.
    Returns local 3x3 rotations (R_upper, R_lower, R_hoof) in identity bind-orientation frame."""
    v1_0 = p_mid_rest[1:] - p_hip_rest[1:]   # (dy, dz) in rest
    v2_0 = p_hoof_rest[1:] - p_mid_rest[1:]  # (dy, dz) in rest
    L1 = float(np.linalg.norm(v1_0))
    L2 = float(np.linalg.norm(v2_0))
    ang1_rest = math.atan2(v1_0[1], -v1_0[0])  # angle from -Y toward +Z
    ang2_rest = math.atan2(v2_0[1], -v2_0[0])

    d = hoof_target[1:] - hip_world[1:]        # (dy, dz)
    dist = float(np.linalg.norm(d))
    max_reach = 0.996 * (L1 + L2)
    min_reach = abs(L1 - L2) + 0.02
    dist_c = float(np.clip(dist, min_reach, max_reach))

    base_ang = math.atan2(d[1], -d[0])         # angle from -Y toward +Z
    cos_a = float(np.clip((L1 * L1 + dist_c * dist_c - L2 * L2) / (2.0 * L1 * dist_c), -1.0, 1.0))
    alpha = math.acos(cos_a)

    # Quadruped anatomy:
    # - Front leg carpus/knee bends BACKWARD (upper limb angles forward +alpha, lower limb angles back) -> mid joint forward of chord?
    #   Wait: when a horse/yak lifts its foreleg, the knee (carpus) goes FORWARD (+Z) and the cannon folds BACKWARD (-Z)!
    #   So upper segment tilts MORE toward +Z (+alpha), and lower segment tilts toward -Z!
    # - Hind leg hock bends BACKWARD (-Z): femur/tibia tilts forward or hock sits behind (-Z) and cannon comes forward!
    #   Wait: p_mid_rest for Back leg is at z = -0.66 while hip is -0.58 and hoof is -0.61 -> hock is at -Z (-alpha)!
    sign = 1.0 if is_front else -1.0
    ang1 = base_ang + sign * alpha

    mid_yz = hip_world[1:] + L1 * np.array([-math.cos(ang1), math.sin(ang1)])
    target_yz = hip_world[1:] + (d / max(dist, 1e-9)) * dist_c
    v2 = target_yz - mid_yz
    ang2 = math.atan2(v2[1], -v2[0])

    # In right-handed (+X left, +Y up, +Z forward): rot_x(theta) maps (0, -1, 0) -> (0, -cos(theta), -sin(theta))!
    # Wait: check rot_x(theta) @ [0, -1, 0]:
    #   y' = -cos(theta), z' = -sin(theta)! So z' > 0 (+Z forward) requires theta = -ang!
    th1_world = -(ang1 - ang1_rest)
    th2_world = -(ang2 - ang2_rest)
    th_local_1 = th1_world
    th_local_2 = th2_world - th1_world
    th_local_3 = foot_pitch - th2_world
    return rot_x(th_local_1), rot_x(th_local_2), rot_x(th_local_3)


def make_walk_clip(species_list):
    """1.10 s seamless 4-beat lateral walk cycle tuned to 1.15 m/s forward speed."""
    dur = 1.10
    n_frames = 34
    times = np.linspace(0.0, dur, n_frames)
    duty = 0.62  # Realistic quadruped walk stance duty factor (~62% ground contact, 2-3 legs grounded at all times)

    # 4-beat walk phases across [FrontL, FrontR, BackL, BackR]: [0.0, 0.50, 0.25, 0.75]
    leg_phases = {
        'FrontL': (0.00, True),
        'FrontR': (0.50, True),
        'BackL':  (0.25, False),
        'BackR':  (0.75, False),
    }

    tracks_by_sp = {}
    for sp in species_list:
        jpos = sp['jpos']
        sh = sp['stride_half']
        lh = sp['lift_h']
        rots = {nm: [] for nm in BONE_NAMES}
        pelvis_tr = []

        for f_idx, t in enumerate(times):
            u_cyc = (t / dur) % 1.0
            ang2 = 2.0 * math.pi * (2.0 * u_cyc)  # 2-cycle bob per stride
            ang1 = 2.0 * math.pi * u_cyc

            # Subtle root bounce & hip sway
            bob_y = 0.014 * math.cos(ang2)
            sway_x = 0.010 * math.sin(ang1)
            p_pos = jpos[0] + np.array([sway_x, bob_y, 0.0])
            pelvis_tr.append(p_pos)

            R_world = {}
            R_local = {}
            P_world = {0: p_pos}

            R_local['Pelvis'] = rot_z(0.022 * math.sin(ang1)) @ rot_x(0.014 * math.sin(ang2))
            R_local['Spine']  = rot_y(-0.020 * math.sin(ang1)) @ rot_x(-0.012 * math.sin(ang2))
            R_local['Chest']  = rot_z(-0.024 * math.sin(ang1)) @ rot_x(0.010 * math.cos(ang2))

            # Natural 2-beat counterbalance head-bob
            hbob = 0.045 * math.sin(ang2 - 0.6)
            R_local['Neck1']  = rot_x(hbob * 0.55) @ rot_y(0.018 * math.cos(ang1))
            R_local['Neck2']  = rot_x(hbob * 0.35)
            R_local['Head']   = rot_x(-hbob * 0.45)
            R_local['EarL']   = rot_z(0.05 * math.sin(ang2 + 0.4))
            R_local['EarR']   = rot_z(-0.05 * math.sin(ang2 + 0.9))

            # Travelling S-wave tail sway
            R_local['Tail1']  = rot_z(0.11 * math.sin(ang1)) @ rot_x(0.06 + 0.04 * math.cos(ang2))
            R_local['Tail2']  = rot_z(0.14 * math.sin(ang1 - 0.8))
            R_local['Tail3']  = rot_z(0.16 * math.sin(ang1 - 1.5))

            # Forward kinematics for body trunk so leg hips/shoulders know their exact moved world positions!
            for bi in range(11):
                nm = BONE_NAMES[bi]
                pa = BONE_PARENTS[bi]
                R_world[bi] = R_local[nm] if pa < 0 else (R_world[pa] @ R_local[nm])
                if bi > 0:
                    P_world[bi] = P_world[pa] + R_world[pa] @ (jpos[bi] - jpos[pa])

            # Solve all 4 legs with exact ground-planted stance & flexed swing!
            for pre, (ph0, is_front) in leg_phases.items():
                ph = (u_cyc + ph0) % 1.0
                b_up = BONE_IDX[pre + '_Upper']
                b_lo = BONE_IDX[pre + '_Lower']
                b_hf = BONE_IDX[pre + '_Hoof']
                pa = BONE_PARENTS[b_up]
                hip_w = P_world[pa] + R_world[pa] @ (jpos[b_up] - jpos[pa])
                hoof_rest = jpos[b_hf]

                if ph < duty:
                    # Stance phase: flat hoof sweeps linearly from +sh to -sh at exact y = hoof_rest[1] (sole y = 0.000 m!)
                    s_st = ph / duty
                    dz = sh * (1.0 - 2.0 * s_st)
                    dy = 0.0
                    foot_pitch = 0.0
                else:
                    # Swing phase: smooth forward return with carpal/hock lift & natural toe droop
                    s_sw = (ph - duty) / (1.0 - duty)
                    dz = -sh + 2.0 * sh * smoothstep(0.0, 1.0, s_sw)
                    dy = lh * (math.sin(math.pi * s_sw) ** 1.15)
                    # Toe droops backward/down (+rot_x) mid-swing, levels cleanly for heel-strike
                    foot_pitch = 0.34 * math.sin(math.pi * s_sw)

                target = np.array([hoof_rest[0], hoof_rest[1] + dy, hoof_rest[2] + dz])
                Ru, Rl, Rh = solve_leg_sagittal(jpos[b_up], jpos[b_lo], jpos[b_hf], hip_w, target, is_front, foot_pitch)
                # Convert Upper world rotation relative to moving Chest/Pelvis parent
                R_local[pre + '_Upper'] = R_world[pa].T @ Ru
                R_local[pre + '_Lower'] = Rl
                R_local[pre + '_Hoof']  = Rh

            for nm in BONE_NAMES:
                q = glbio.mat_quat(R_local[nm])
                if rots[nm] and np.dot(rots[nm][-1], q) < 0:
                    q = -q
                rots[nm].append(q)

        # Guarantee exact loop endpoint equality
        for nm in BONE_NAMES:
            rots[nm][-1] = rots[nm][0].copy() if np.dot(rots[nm][-1], rots[nm][0]) >= 0 else -rots[nm][0].copy()
        pelvis_tr[-1] = pelvis_tr[0].copy()
        tracks_by_sp[sp['name']] = (
            {nm: np.array(v, dtype=np.float32) for nm, v in rots.items()},
            np.array(pelvis_tr, dtype=np.float32),
        )
    return times.astype(np.float32), tracks_by_sp


def make_idle_graze_clip(species_list):
    """4.00 s seamless idle_graze loop: calm breathing, ear/tail flicks, smooth neck graze dip to y ~ 0.12 m."""
    dur = 4.00
    n_frames = 81
    times = np.linspace(0.0, dur, n_frames)

    tracks_by_sp = {}
    for sp in species_list:
        jpos = sp['jpos']
        g_n1, g_n2, g_hd = sp['graze_angles']
        rots = {nm: [] for nm in BONE_NAMES}
        pelvis_tr = []

        for t in times:
            u = (t / dur) % 1.0
            breath = math.sin(2.0 * math.pi * u)
            # Smooth graze envelope: descend 0.25..0.95s, nibble 0.95..2.75s, rise 2.75..3.55s
            down_w = float(smoothstep(0.22, 0.95, t) * (1.0 - smoothstep(2.75, 3.55, t)))
            nibble = down_w * 0.07 * math.sin(2.0 * math.pi * (t - 0.95) / 0.85)
            side_browse = down_w * 0.12 * math.sin(2.0 * math.pi * (t - 0.95) / 1.70)

            # Slight forequarter dip during deep graze (helps tall animals reach grass naturally while hooves stay planted!)
            fore_dip = -0.035 * down_w if sp['name'] == 'bactrian-camel' else -0.015 * down_w
            p_pos = jpos[0] + np.array([0.005 * math.sin(2.0 * math.pi * u), 0.006 * breath + 0.5 * fore_dip, 0.0])
            pelvis_tr.append(p_pos)

            R_world = {}
            R_local = {}
            P_world = {0: p_pos}

            R_local['Pelvis'] = rot_x(0.025 * down_w + 0.008 * breath)
            R_local['Spine']  = rot_x(0.035 * down_w - 0.010 * breath)
            R_local['Chest']  = rot_x(0.045 * down_w + 0.012 * breath)

            # In right-handed (+X left, +Y up, +Z forward), rot_x(+angle) pitches +Z DOWNWARD (-Y)!
            R_local['Neck1']  = rot_y(side_browse * 0.6) @ rot_x((g_n1 * down_w + nibble * 0.5) - 0.015 * breath)
            R_local['Neck2']  = rot_y(side_browse * 0.4) @ rot_x(g_n2 * down_w + nibble * 0.5)
            R_local['Head']   = rot_x(g_hd * down_w - nibble * 0.7)

            # Crisp ear flicks around t=0.65s and t=3.1s
            ef1 = math.exp(-(((t - 0.65) / 0.14) ** 2)) * math.sin(28.0 * (t - 0.65))
            ef2 = math.exp(-(((t - 3.15) / 0.15) ** 2)) * math.sin(26.0 * (t - 3.15))
            R_local['EarL']   = rot_z(0.28 * ef1) @ rot_y(0.18 * down_w)
            R_local['EarR']   = rot_z(-0.28 * ef2) @ rot_y(-0.18 * down_w)

            # Tail swish around t=1.95s
            tsw = math.exp(-(((t - 1.95) / 0.32) ** 2)) * math.sin(11.0 * (t - 1.95))
            R_local['Tail1']  = rot_z(0.26 * tsw + 0.04 * breath) @ rot_x(0.05)
            R_local['Tail2']  = rot_z(0.34 * tsw)
            R_local['Tail3']  = rot_z(0.38 * tsw)

            for bi in range(11):
                nm = BONE_NAMES[bi]
                pa = BONE_PARENTS[bi]
                R_world[bi] = R_local[nm] if pa < 0 else (R_world[pa] @ R_local[nm])
                if bi > 0:
                    P_world[bi] = P_world[pa] + R_world[pa] @ (jpos[bi] - jpos[pa])

            # Keep all 4 hooves locked rock-solid on y = 0.000 m despite breathing/grazing spine pitch!
            for pre, is_front in (('FrontL', True), ('FrontR', True), ('BackL', False), ('BackR', False)):
                b_up = BONE_IDX[pre + '_Upper']
                b_lo = BONE_IDX[pre + '_Lower']
                b_hf = BONE_IDX[pre + '_Hoof']
                pa = BONE_PARENTS[b_up]
                hip_w = P_world[pa] + R_world[pa] @ (jpos[b_up] - jpos[pa])
                Ru, Rl, Rh = solve_leg_sagittal(jpos[b_up], jpos[b_lo], jpos[b_hf], hip_w, jpos[b_hf], is_front, 0.0)
                R_local[pre + '_Upper'] = R_world[pa].T @ Ru
                R_local[pre + '_Lower'] = Rl
                R_local[pre + '_Hoof']  = Rh

            for nm in BONE_NAMES:
                q = glbio.mat_quat(R_local[nm])
                if rots[nm] and np.dot(rots[nm][-1], q) < 0:
                    q = -q
                rots[nm].append(q)

        for nm in BONE_NAMES:
            rots[nm][-1] = rots[nm][0].copy() if np.dot(rots[nm][-1], rots[nm][0]) >= 0 else -rots[nm][0].copy()
        pelvis_tr[-1] = pelvis_tr[0].copy()
        tracks_by_sp[sp['name']] = (
            {nm: np.array(v, dtype=np.float32) for nm, v in rots.items()},
            np.array(pelvis_tr, dtype=np.float32),
        )
    return times.astype(np.float32), tracks_by_sp


# ---------------------------------------------------------------------------
# glTF 2.0 Assembly & Telemetry Verification
# ---------------------------------------------------------------------------

def build():
    albedo_png, normal_png, mr_png = build_pbr_atlas(512)
    species_list = [
        build_yak(),
        build_equid('mule', withers_y=1.32, hitch_y=1.24, coat_tile='mule_bay', is_donkey=False),
        build_equid('donkey', withers_y=1.08, hitch_y=1.02, coat_tile='donkey_dun', is_donkey=True),
        build_bactrian_camel(),
    ]

    g = glbio.GlbWriter()
    g.j['asset']['generator'] = 'core/charactermodels/tools/build_fauna_rigged.py'

    # Shared 512x512 PBR textures & material
    g.j['images'] = [
        {'bufferView': g.view(albedo_png), 'mimeType': 'image/png', 'name': 'fauna_albedo'},
        {'bufferView': g.view(normal_png), 'mimeType': 'image/png', 'name': 'fauna_normal'},
        {'bufferView': g.view(mr_png),     'mimeType': 'image/png', 'name': 'fauna_mr'},
    ]
    g.j['samplers'] = [{'magFilter': 9729, 'minFilter': 9987, 'wrapS': 10497, 'wrapT': 10497}]
    g.j['textures'] = [
        {'sampler': 0, 'source': 0},
        {'sampler': 0, 'source': 1},
        {'sampler': 0, 'source': 2},
    ]
    g.j['materials'] = [{
        'name': 'FaunaDraftPBR',
        'pbrMetallicRoughness': {
            'baseColorTexture': {'index': 0},
            'metallicRoughnessTexture': {'index': 2},
            'metallicFactor': 1.0,
            'roughnessFactor': 1.0,
        },
        'normalTexture': {'index': 1, 'scale': 1.0},
        'doubleSided': False,
    }]

    nodes = []
    meshes = []
    skins = []
    root_indices = []
    bone_node_map = {}  # (species_name, bone_name) -> glTF node index

    print("Building 4-species rigged draft fauna GLB:")
    for sp in species_list:
        sname = sp['name']
        jpos = sp['jpos']
        P, N, UV, JT, WT, TRI = sp['mesh']
        n_tris = len(TRI)
        assert 2200 <= n_tris <= 3800, f"{sname}: triangle count {n_tris} outside [2200, 3800]!"

        # Top-level species root Node3D at exact origin [0, 0, 0]
        sp_root_idx = len(nodes)
        root_indices.append(sp_root_idx)
        nodes.append({'name': sname, 'translation': [0.0, 0.0, 0.0], 'children': []})

        # Create 23 skeleton joint nodes under sp_root_idx
        joint_node_indices = []
        for bi, bname in enumerate(BONE_NAMES):
            pa = BONE_PARENTS[bi]
            rel_t = jpos[bi] if pa < 0 else (jpos[bi] - jpos[pa])
            nd_idx = len(nodes)
            joint_node_indices.append(nd_idx)
            bone_node_map[(sname, bname)] = nd_idx
            nodes.append({
                'name': bname,
                'translation': [round(float(x), 6) for x in rel_t],
                'rotation': [0.0, 0.0, 0.0, 1.0],
            })
        for bi, pa in enumerate(BONE_PARENTS):
            if pa < 0:
                nodes[sp_root_idx]['children'].append(joint_node_indices[bi])
            else:
                nodes[joint_node_indices[pa]].setdefault('children', []).append(joint_node_indices[bi])

        # Inverse bind matrices (identity rotation, -jpos translation -> column-major MAT4 for glTF)
        ibm = np.zeros((len(BONE_NAMES), 4, 4), dtype=np.float32)
        for bi in range(len(BONE_NAMES)):
            m4 = np.eye(4, dtype=np.float32)
            m4[:3, 3] = -jpos[bi].astype(np.float32)
            ibm[bi] = m4.T  # glTF column-major storage
        skin_idx = len(skins)
        skins.append({
            'name': f"{sname}_Skeleton",
            'joints': joint_node_indices,
            'skeleton': joint_node_indices[0],
            'inverseBindMatrices': g.acc(ibm.reshape(-1, 16), 'MAT4'),
        })

        # Mesh primitive
        idx_dt = np.uint16 if len(P) < 65536 else np.uint32
        attrs = {
            'POSITION':   g.acc(P, 'VEC3', 34962, minmax=True),
            'NORMAL':     g.acc(N, 'VEC3', 34962),
            'TEXCOORD_0': g.acc(UV, 'VEC2', 34962),
            'JOINTS_0':   g.acc(JT, 'VEC4', 34962),
            'WEIGHTS_0':  g.acc(WT, 'VEC4', 34962, normalized=True),
        }
        mesh_idx = len(meshes)
        meshes.append({
            'name': f"{sname}_Mesh",
            'primitives': [{
                'attributes': attrs,
                'indices': g.acc(TRI.reshape(-1).astype(idx_dt), 'SCALAR', 34963),
                'material': 0,
            }],
        })
        mesh_node_idx = len(nodes)
        nodes.append({'name': f"{sname}_Mesh", 'mesh': mesh_idx, 'skin': skin_idx})
        nodes[sp_root_idx]['children'].append(mesh_node_idx)

        # HitchSocket child Node3D directly under species root at exact metric hitch height!
        hitch_node_idx = len(nodes)
        nodes.append({
            'name': 'HitchSocket',
            'translation': [round(float(x), 4) for x in sp['hitch']],
            'extras': {'hitch_socket': True, 'species': sname},
        })
        nodes[sp_root_idx]['children'].append(hitch_node_idx)

        bmin, bmax = P.min(axis=0), P.max(axis=0)
        print(f"  {sname:16s} | {n_tris:4d} tris ({len(P):4d} verts) | "
              f"y=[{bmin[1]:+.4f}..{bmax[1]:+.3f}]m | z=[{bmin[2]:+.2f}..{bmax[2]:+.2f}]m | "
              f"HitchSocket={sp['hitch']}")

    # Author walk & idle_graze animations across all 4 species
    walk_t, walk_tracks = make_walk_clip(species_list)
    graze_t, graze_tracks = make_idle_graze_clip(species_list)

    # Verify graze muzzle height for every species at mid-graze (t ~ 1.8 s)
    mid_f = int(np.argmin(np.abs(graze_t - 1.80)))
    for sp in species_list:
        sname = sp['name']
        rots_g, ptr_g = graze_tracks[sname]
        jpos = sp['jpos']
        P_rest = sp['mesh'][0]
        JT = sp['mesh'][3]
        WT = sp['mesh'][4].astype(np.float64) / 255.0
        Rw, Pw = {}, {}
        for bi, bname in enumerate(BONE_NAMES):
            pa = BONE_PARENTS[bi]
            rloc = glbio.quat_mat(rots_g[bname][mid_f])
            Rw[bi] = rloc if pa < 0 else (Rw[pa] @ rloc)
            Pw[bi] = ptr_g[mid_f] if pa < 0 else (Pw[pa] + Rw[pa] @ (jpos[bi] - jpos[pa]))
        # Deform head/muzzle vertices (weighted > 0.5 to Head)
        head_bi = BONE_IDX['Head']
        h_mask = np.any((JT == head_bi) & (WT > 0.35), axis=1)
        Vh = P_rest[h_mask]
        Vdef = np.zeros_like(Vh, dtype=np.float64)
        for s_i in range(4):
            ji = JT[h_mask, s_i]
            wi = WT[h_mask, s_i][:, None]
            for bi in np.unique(ji):
                sel = (ji == bi)
                if np.any(sel):
                    Vdef[sel] += wi[sel] * ((Vh[sel] - jpos[bi]) @ Rw[bi].T + Pw[bi])
        print(f"  {sname:16s} | idle_graze muzzle min_y at t=1.80s: {Vdef[:, 1].min():.3f} m")

    animations = []
    for anim_name, anim_t, anim_tracks in (('walk', walk_t, walk_tracks), ('idle_graze', graze_t, graze_tracks)):
        t_acc = g.acc(anim_t, 'SCALAR', minmax=True)
        samplers, channels = [], []
        for sp in species_list:
            sname = sp['name']
            rots_map, pelvis_tr = anim_tracks[sname]
            p_acc = g.acc(pelvis_tr, 'VEC3', minmax=True)
            samplers.append({'input': t_acc, 'output': p_acc, 'interpolation': 'LINEAR'})
            channels.append({'sampler': len(samplers) - 1, 'target': {'node': bone_node_map[(sname, 'Pelvis')], 'path': 'translation'}})
            for bname in BONE_NAMES:
                q_acc = g.acc(rots_map[bname], 'VEC4')
                samplers.append({'input': t_acc, 'output': q_acc, 'interpolation': 'LINEAR'})
                channels.append({'sampler': len(samplers) - 1, 'target': {'node': bone_node_map[(sname, bname)], 'path': 'rotation'}})
        animations.append({
            'name': anim_name,
            'channels': channels,
            'samplers': samplers,
            'extras': {'loop': True, 'speed_mps': 1.15 if anim_name == 'walk' else 0.0},
        })

    g.j['nodes'] = nodes
    g.j['meshes'] = meshes
    g.j['skins'] = skins
    g.j['animations'] = animations
    g.j['scenes'] = [{'name': 'FaunaRigged', 'nodes': root_indices}]
    g.j['scene'] = 0

    glb_bytes = g.bytes()
    out_pieces = os.path.join(CHAR_DIR, 'pieces', 'vehicles', 'fauna_rigged.glb')
    out_godot = os.path.join(REPO_ROOT, 'godot', 'data', 'vehicles', 'fauna_rigged.glb')
    for p in (out_pieces, out_godot):
        os.makedirs(os.path.dirname(p), exist_ok=True)
        with open(p, 'wb') as fh:
            fh.write(glb_bytes)
    print(f"Wrote {out_pieces} and {out_godot} ({len(glb_bytes) / 1e6:.2f} MB, {len(animations)} animations).")


if __name__ == '__main__':
    build()
