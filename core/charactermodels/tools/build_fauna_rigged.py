#!/usr/bin/env python3
"""Build rigged 4-legged draft & mount fauna GLB (core/charactermodels/pieces/vehicles/fauna_rigged.glb
and godot/data/vehicles/fauna_rigged.glb).

Contains 7 top-level named root Node3Ds at origin (+Z forward, +Y up, hooves/feet on y = 0.000 m):
  - yak              (humped shoulders 1.28 m, HitchSocket y = 1.24 m + Slot_Tack_Oidong)
  - mule             (withers 1.32 m, HitchSocket y = 1.24 m)
  - donkey           (withers 1.08 m, HitchSocket y = 1.02 m + Slot_Tack_OreTrain)
  - bactrian-camel   (twin humps 1.78 m, HitchSocket y = 1.48 m)
  - pack-glyptodont  (3.20 m L, 1.52 m W, 1.65 m carapace apex + Slot_Tack_TwoHorns, Slot_Tack_Howdah)
  - water-buffalo    (2.65 m L, 1.42 m shoulder, 1.15 m horn span + Slot_Tack_Dairy, Slot_Tack_Plough)
  - horse            (2.45 m L, 1.58 m withers charger + Slot_Tack_Tempest)

Each species has its own 23-joint Skeleton3D skin, smooth Hermite multi-bone skinned MeshInstance3D,
optional detachable skinned Slot_Tack_* child MeshInstance3Ds, shared 4x4 PBR atlas (albedo, normal,
metallic-roughness), and HitchSocket node.
Includes 3 seamless glTF animations driving all 7 species:
  - walk       (1.10 s loop tuned to 4-beat quadruped stride)
  - idle_graze (4.00 s loop with breathing sway, ear/tail flick, and smooth neck graze dip)
  - trot       (0.72 s crisp diagonal 2-beat trot tuned to 2.80 m/s Tempest cavalry warhorse)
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
MAT_LIB_DIR = os.path.join(REPO_ROOT, 'core', 'materials', 'library')
MAT_PAT_DIR = os.path.join(REPO_ROOT, 'core', 'materials', 'patterns')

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
# 4x5 Procedural + Library PBR Texture Atlas (20 Tiles, Safe Gutter)
# ---------------------------------------------------------------------------
TILES = {
    # Row 0: Original 4 draft coats
    'yak_fur':          (0.00, 0.00, 0.25, 0.20),
    'mule_bay':         (0.25, 0.00, 0.50, 0.20),
    'donkey_dun':       (0.50, 0.00, 0.75, 0.20),
    'camel_wool':       (0.75, 0.00, 1.00, 0.20),
    # Row 1: Original 4 shared horn/leather/textile/brass+eye tiles
    'horn_hoof':        (0.00, 0.20, 0.25, 0.40),
    'leather':          (0.25, 0.20, 0.50, 0.40),
    'textile':          (0.50, 0.20, 0.75, 0.40),
    'brass_eye':        (0.75, 0.20, 1.00, 0.40),
    # Row 2: Wave-2 fauna coats & osteoderm carapace
    'glypt_shell':      (0.00, 0.40, 0.25, 0.60),
    'glypt_wool_skin':  (0.25, 0.40, 0.50, 0.60),
    'buffalo_hide':     (0.50, 0.40, 0.75, 0.60),
    'horse_coat':       (0.75, 0.40, 1.00, 0.60),
    # Row 3: Regional Xanadu / Oidong / Tempest / Dairy / Strongwall tack materials
    'brocade_tempest':  (0.00, 0.60, 0.25, 0.80),
    'wood_bamboo':      (0.25, 0.60, 0.50, 0.80),
    'metal_lead_cop':   (0.50, 0.60, 0.75, 0.80),
    'cargo_garland':    (0.75, 0.60, 1.00, 0.80),
    # Row 4: Tier-3 Fellgang / Traveller / Wildcat zero-duplication tack materials
    'traveller_vardo':  (0.00, 0.80, 0.25, 1.00),
    'fell_maud_plaid':  (0.25, 0.80, 0.50, 1.00),
    'wildcat_roadsign': (0.50, 0.80, 0.75, 1.00),
    'halite_javelin':   (0.75, 0.80, 1.00, 1.00),
}


def map_uv(tile_name, u, v, sub_v=(0.0, 1.0)):
    u0, v0, u1, v1 = TILES[tile_name]
    pad_u, pad_v = 0.009, 0.0072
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


def _load_verified_rgb(rel_dir, tw, th):
    """Load real library/pattern texture with strict >2048 byte Git-LFS guard; returns float64 [0..1] or None."""
    for root in (MAT_LIB_DIR, MAT_PAT_DIR):
        d = os.path.join(root, rel_dir)
        if os.path.isdir(d):
            for fn in ('albedo.jpg', 'albedo.png', 'color.jpg', 'color.png'):
                fp = os.path.join(d, fn)
                if os.path.isfile(fp) and os.path.getsize(fp) > 2048:
                    with Image.open(fp) as im:
                        arr = np.asarray(im.convert('RGB').resize((tw, th), Image.Resampling.LANCZOS), dtype=np.float64)
                        return arr / 255.0
    return None


def _voronoi_rosette(th, tw, n_cells=28, seed=808):
    """Procedural glyptodont polygonal rosette-osteoderm mosaic (fallback & height enhancer)."""
    rng = np.random.default_rng(seed)
    pts = rng.random((n_cells, 2))
    yy = np.linspace(0.0, 1.0, th, endpoint=False)[:, None]
    xx = np.linspace(0.0, 1.0, tw, endpoint=False)[None, :]
    d1 = np.full((th, tw), 1e9, dtype=np.float64)
    d2 = np.full((th, tw), 1e9, dtype=np.float64)
    ang_nearest = np.zeros((th, tw), dtype=np.float64)
    cell_id = np.zeros((th, tw), dtype=np.int32)
    for idx, (cy, cx) in enumerate(pts):
        dy = yy - cy
        dy -= np.round(dy)
        dx = xx - cx
        dx -= np.round(dx)
        dist = np.sqrt(dx * dx + dy * dy)
        m1 = dist < d1
        d2 = np.where(m1, d1, np.minimum(d2, dist))
        d1 = np.where(m1, dist, d1)
        ang_nearest = np.where(m1, np.arctan2(dy, dx), ang_nearest)
        cell_id = np.where(m1, idx, cell_id)
    edge = d2 - d1  # 0 at polygonal suture boundary
    suture = smoothstep(0.004, 0.026, edge)
    # Central boss + radial 9-petal rosette grooves inside each osteoderm polygon!
    r_norm = d1 / np.maximum(d1 + edge, 1e-6)
    central_boss = 1.0 - smoothstep(0.28, 0.44, r_norm)
    ring_groove = 1.0 - 0.55 * np.exp(-(((r_norm - 0.40) / 0.07) ** 2))
    petals = 0.5 + 0.5 * np.cos(9.0 * ang_nearest + (cell_id % 7) * 0.9)
    radial_grooves = 1.0 - 0.35 * (1.0 - petals) * smoothstep(0.36, 0.48, r_norm) * suture
    rosette_h = suture * ring_groove * radial_grooves * (0.76 + 0.24 * central_boss)
    cell_tint = ((cell_id * 37) % 19) / 19.0
    return rosette_h, suture, central_boss, cell_tint


def build_pbr_atlas(size=800):
    """Synthesize crisp 800x1000 (20 x 200x200 tiles) Albedo, Normal, and MetallicRoughness maps."""
    W = size
    tw = th = W // 4
    H = th * 5
    albedo = np.zeros((H, W, 3), dtype=np.float64)
    height_map = np.zeros((H, W), dtype=np.float64)
    rough = np.full((H, W), 0.78, dtype=np.float64)
    metal = np.zeros((H, W), dtype=np.float64)

    yy = np.linspace(0.0, 1.0, th)[:, None]
    xx = np.linspace(0.0, 1.0, tw)[None, :]

    def put_tile(col, row, alb_t, h_t, r_t, m_t=None):
        y0, x0 = row * th, col * tw
        albedo[y0:y0 + th, x0:x0 + tw] = np.clip(alb_t, 0.01, 0.99)
        height_map[y0:y0 + th, x0:x0 + tw] = h_t
        rough[y0:y0 + th, x0:x0 + tw] = np.clip(r_t, 0.04, 0.99)
        if m_t is not None:
            metal[y0:y0 + th, x0:x0 + tw] = np.clip(m_t, 0.0, 1.0)

    # --- ROW 0: Original 4 Species Coats ---
    # (0,0) Yak Fur
    f_yak = _fbm(th, tw, [(10, 42, 0.55), (22, 84, 0.35), (6, 14, 0.25)], 101)
    clump = 0.5 + 0.5 * np.sin(xx * 2.0 * math.pi * 14.0 + 2.2 * f_yak)
    shade = 0.65 + 0.55 * f_yak * (0.7 + 0.3 * clump)
    yak_base = np.array([0.165, 0.125, 0.102])[None, None, :] * shade[:, :, None]
    hem_dark = 1.0 - 0.28 * smoothstep(0.65, 1.0, yy)[:, :, None]
    put_tile(0, 0, np.clip(yak_base * hem_dark, 0.03, 0.35), 0.65 * f_yak + 0.35 * clump, 0.88 - 0.06 * clump)

    # (1,0) Mule Bay Coat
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
    put_tile(1, 0, c_mule * (0.84 + 0.30 * f_mule[:, :, None]), 0.35 * f_mule, 0.66 + 0.08 * f_mule)

    # (2,0) Donkey Grey-Dun Coat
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
    put_tile(2, 0, c_donk * (0.86 + 0.26 * f_donk[:, :, None]), 0.45 * f_donk, 0.77 + 0.07 * f_donk)

    # (3,0) Bactrian Camel Wool
    f_cam = _fbm(th, tw, [(18, 22, 0.5), (36, 44, 0.35), (8, 10, 0.35)], 404)
    curls = 0.5 + 0.5 * np.sin(xx * 20.0 + yy * 28.0 + 4.5 * f_cam)
    sandy = np.array([0.67, 0.49, 0.31])
    umber = np.array([0.35, 0.23, 0.145])
    w_umb = smoothstep(0.60, 0.76, yy)
    c_cam = sandy[None, None, :] * (1.0 - w_umb)[:, :, None] + umber[None, None, :] * w_umb[:, :, None]
    put_tile(3, 0, c_cam * (0.80 + 0.34 * (0.65 * f_cam + 0.35 * curls))[:, :, None],
             0.6 * f_cam + 0.4 * curls, 0.90 - 0.05 * curls)

    # --- ROW 1: Original 4 Shared Tiles ---
    # (0,1) Horn & Hoof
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
    put_tile(0, 1, c_hh * (0.86 + 0.22 * rings[:, :, None]), 0.55 * rings + 0.35 * f_horn, 0.42 + 0.14 * f_horn)

    # (1,1) Oiled Leather & Braided Hemp Rope
    f_lth = _fbm(th, tw, [(24, 24, 0.6), (48, 48, 0.4)], 606)
    braid = 0.5 + 0.5 * np.sin((xx * 12.0 + yy * 26.0) * 2.0 * math.pi)
    russet = np.array([0.29, 0.155, 0.092])
    hemp = np.array([0.66, 0.55, 0.38])
    w_rope = smoothstep(0.58, 0.64, yy)
    c_lr = (
        russet[None, None, :] * (0.86 + 0.24 * f_lth[:, :, None]) * (1.0 - w_rope)[:, :, None]
        + hemp[None, None, :] * (0.78 + 0.34 * braid[:, :, None]) * w_rope[:, :, None]
    )
    put_tile(1, 1, c_lr,
             (1.0 - w_rope) * (0.35 * f_lth) + w_rope * (0.75 * braid + 0.25 * f_lth),
             0.48 * (1.0 - w_rope) + 0.84 * w_rope)

    # (2,1) Woven Kullu & Sadu Tapestry
    tex_im = Image.new('RGB', (tw, th), (148, 36, 32))
    dr = ImageDraw.Draw(tex_im)
    dr.rectangle([0, 0, tw, th // 2], fill=(34, 48, 82))
    dr.rectangle([0, int(th * 0.03), tw, int(th * 0.09)], fill=(176, 42, 34))
    dr.rectangle([0, th // 2 - int(th * 0.09), tw, th // 2 - int(th * 0.03)], fill=(176, 42, 34))
    dr.rectangle([0, int(th * 0.09), tw, int(th * 0.12)], fill=(224, 164, 44))
    dr.rectangle([0, th // 2 - int(th * 0.12), tw, th // 2 - int(th * 0.09)], fill=(224, 164, 44))
    cy_k = th // 4
    step_k = max(16, tw // 6)
    for dx in range(-8, tw + step_k, step_k):
        r_out, r_in = int(th * 0.085), int(th * 0.045)
        dr.polygon([(dx, cy_k - r_out), (dx + step_k // 2, cy_k), (dx, cy_k + r_out), (dx - step_k // 2, cy_k)], fill=(235, 224, 198))
        dr.polygon([(dx, cy_k - r_in), (dx + step_k // 4, cy_k), (dx, cy_k + r_in), (dx - step_k // 4, cy_k)], fill=(186, 44, 36))
    y_s0 = th // 2
    dr.rectangle([0, y_s0, tw, th], fill=(154, 32, 28))
    dr.rectangle([0, y_s0 + int(th * 0.04), tw, y_s0 + int(th * 0.095)], fill=(28, 25, 24))
    dr.rectangle([0, th - int(th * 0.095), tw, th - int(th * 0.04)], fill=(28, 25, 24))
    dr.rectangle([0, y_s0 + int(th * 0.095), tw, y_s0 + int(th * 0.12)], fill=(236, 226, 204))
    dr.rectangle([0, th - int(th * 0.12), tw, th - int(th * 0.095)], fill=(236, 226, 204))
    cy_s = y_s0 + th // 4
    step_s = max(14, tw // 8)
    for dx in range(0, tw + step_s, step_s):
        dr.polygon([(dx - step_s // 2, cy_s + int(th * 0.055)), (dx, cy_s - int(th * 0.055)), (dx + step_s // 2, cy_s + int(th * 0.055))], fill=(236, 226, 204))
        dr.polygon([(dx - step_s // 4, cy_s + int(th * 0.055)), (dx, cy_s - int(th * 0.01)), (dx + step_s // 4, cy_s + int(th * 0.055))], fill=(28, 25, 24))
    weave = 0.5 + 0.25 * np.sin(xx * 2.0 * math.pi * 32.0) + 0.25 * np.sin(yy * 2.0 * math.pi * 64.0)
    tex_arr = (np.asarray(tex_im, dtype=np.float64) / 255.0) * (0.86 + 0.22 * weave[:, :, None])
    put_tile(2, 1, tex_arr, 0.65 * weave, np.full((th, tw), 0.83))

    # (3,1) Brass Hardware & Glossy Dark Eye
    f_br = _fbm(th, tw, [(14, 14, 0.6), (32, 32, 0.4)], 707)
    brass = np.array([0.85, 0.66, 0.24])[None, None, :] * (0.88 + 0.20 * f_br[:, :, None])
    ey = (yy - 0.78) / 0.18
    ex = (xx - 0.50) / 0.36
    er = np.sqrt(ex * ex + ey * ey)
    pupil = 1.0 - smoothstep(0.28, 0.45, er)
    iris = np.array([0.20, 0.125, 0.065])[None, None, :] * (1.0 - 0.82 * pupil[:, :, None])
    w_eye = smoothstep(0.53, 0.58, yy)
    put_tile(3, 1,
             brass * (1.0 - w_eye)[:, :, None] + iris * w_eye[:, :, None],
             (1.0 - w_eye) * 0.22 * f_br,
             0.26 * (1.0 - w_eye) + 0.08 * w_eye,
             0.92 * (1.0 - w_eye))

    # --- ROW 2: New Fauna Coats & Osteoderm Mosaic ---
    # (0,2) Pack-Glyptodont Polygonal Rosette-Osteoderm Mosaic Carapace (fine ~10 cm fossil rosette scale!)
    ros_h, suture, boss, cell_t = _voronoi_rosette(th, tw, n_cells=78, seed=808)
    lib_scute_half = _load_verified_rgb('armor.osteoderm.scute', tw // 2, th // 2)
    if lib_scute_half is not None:
        lib_scute = np.tile(lib_scute_half, (2, 2, 1))[:th, :tw, :]
        lum_s = 0.299 * lib_scute[..., 0] + 0.587 * lib_scute[..., 1] + 0.114 * lib_scute[..., 2]
        lum_s = np.clip((lum_s - lum_s.mean()) * 1.85 + 0.54, 0.06, 0.98)
        scute_h = 0.58 * lum_s + 0.42 * ros_h
        suture_mask = smoothstep(0.24, 0.44, lum_s) * (0.45 + 0.55 * suture)
    else:
        scute_h = ros_h
        suture_mask = suture
    ochre_amber = np.array([0.66, 0.45, 0.22])
    horn_brown = np.array([0.38, 0.24, 0.13])
    suture_dark = np.array([0.11, 0.075, 0.05])
    scute_col = ochre_amber[None, None, :] * (0.45 + 0.55 * cell_t[:, :, None]) + horn_brown[None, None, :] * (0.55 - 0.55 * cell_t[:, :, None])
    scute_col = scute_col * (0.72 + 0.48 * scute_h[:, :, None])
    glypt_alb = suture_dark[None, None, :] * (1.0 - suture_mask[:, :, None]) + scute_col * suture_mask[:, :, None]
    glypt_rgh = 0.88 * (1.0 - suture_mask) + (0.46 + 0.18 * (1.0 - scute_h)) * suture_mask
    put_tile(0, 2, glypt_alb, scute_h * 1.25, glypt_rgh)

    # (1,2) Glyptodont Pebbled Skin/Tail-Rings (v: 0..0.52) & Frost-Hardy Woolly Belly Fringe (v: 0.52..1.0)
    f_gskin = _fbm(th, tw, [(26, 26, 0.6), (52, 52, 0.4)], 818)
    pebbles = 0.5 + 0.5 * np.sin(xx * 2.0 * math.pi * 18.0 + f_gskin * 3.0) * np.sin(yy * 2.0 * math.pi * 18.0)
    skin_col = np.array([0.33, 0.26, 0.20])[None, None, :] * (0.75 + 0.42 * (0.6 * f_gskin + 0.4 * pebbles))[:, :, None]
    wool_strands = 0.5 + 0.5 * np.sin(xx * 2.0 * math.pi * 16.0 + 2.6 * f_gskin)
    wool_col = np.array([0.62, 0.51, 0.36])[None, None, :] * (0.76 + 0.36 * (0.55 * f_gskin + 0.45 * wool_strands))[:, :, None]
    w_wool = smoothstep(0.50, 0.57, yy)
    put_tile(1, 2,
             skin_col * (1.0 - w_wool)[:, :, None] + wool_col * w_wool[:, :, None],
             (1.0 - w_wool) * (0.55 * pebbles + 0.45 * f_gskin) + w_wool * (0.55 * wool_strands + 0.45 * f_gskin),
             0.62 * (1.0 - w_wool) + 0.90 * w_wool)

    # (2,2) Water-Buffalo Dark Slate-Grey Wet-Hide Sheen
    f_buf = _fbm(th, tw, [(16, 36, 0.55), (36, 72, 0.30), (6, 10, 0.25)], 829)
    wrinkles = 0.5 + 0.5 * np.sin(xx * 2.0 * math.pi * 10.0 + 2.0 * f_buf)
    slate_wet = np.array([0.165, 0.175, 0.195])
    dewlap_slate = np.array([0.25, 0.23, 0.24])
    tuft_black = np.array([0.07, 0.07, 0.08])
    w_dew = smoothstep(0.64, 0.72, yy) * (1.0 - smoothstep(0.84, 0.90, yy))
    w_tft = smoothstep(0.85, 0.91, yy)
    c_buf = (
        slate_wet[None, None, :] * (1.0 - w_dew - w_tft)[:, :, None]
        + dewlap_slate[None, None, :] * w_dew[:, :, None]
        + tuft_black[None, None, :] * w_tft[:, :, None]
    )
    # Wet paddy sheen: lower roughness (~0.36) on upper hide!
    put_tile(2, 2, c_buf * (0.82 + 0.34 * f_buf[:, :, None]),
             0.35 * f_buf + 0.20 * wrinkles,
             (0.36 + 0.12 * f_buf) * (1.0 - w_tft) + 0.84 * w_tft)

    # (3,2) Tempest Highland Warhorse Coat (glossy dappled dark-bay/mahogany + pale star + black silk mane/tail)
    f_hrs = _fbm(th, tw, [(14, 28, 0.55), (28, 56, 0.30), (7, 9, 0.35)], 839)
    dapples = 0.5 + 0.5 * np.sin(xx * 22.0 + 3.5 * f_hrs) * np.cos(yy * 22.0 - 3.0 * f_hrs)
    charger_bay = np.array([0.34, 0.175, 0.105])
    muzzle_velvet = np.array([0.22, 0.16, 0.14])
    black_mane = np.array([0.055, 0.050, 0.058])
    w_muz = smoothstep(0.62, 0.70, yy) * (1.0 - smoothstep(0.79, 0.85, yy))
    w_mane = smoothstep(0.81, 0.87, yy)
    silk_hair = 0.5 + 0.5 * np.sin(xx * 2.0 * math.pi * 24.0 + 1.4 * f_hrs)
    c_hrs = (
        charger_bay[None, None, :] * (0.84 + 0.28 * (0.7 * f_hrs + 0.3 * dapples))[:, :, None] * (1.0 - w_muz - w_mane)[:, :, None]
        + muzzle_velvet[None, None, :] * (0.88 + 0.20 * f_hrs[:, :, None]) * w_muz[:, :, None]
        + black_mane[None, None, :] * (0.75 + 0.45 * silk_hair[:, :, None]) * w_mane[:, :, None]
    )
    put_tile(3, 2, c_hrs,
             (1.0 - w_mane) * 0.28 * f_hrs + w_mane * 0.65 * silk_hair,
             (0.42 + 0.08 * f_hrs) * (1.0 - w_mane) + 0.52 * w_mane)

    # --- ROW 3: Regional Tack & Cargo Tiles ---
    # (0,3) Brocade Tempest (v: 0..0.50 Violet Storm quilted gold silk; v: 0.50..1.0 Golden Tears maroon & Two-Horns brocade)
    br_im = Image.new('RGB', (tw, th), (62, 26, 98))
    bdr = ImageDraw.Draw(br_im)
    # Top half: Royal Violet Storm shabrack with gold diamond quilting & gold border stripe
    bdr.rectangle([0, 0, tw, th // 2], fill=(66, 28, 108))
    step_q = max(14, tw // 8)
    for d in range(-th, tw + th, step_q):
        bdr.line([(d, 0), (d + th // 2, th // 2)], fill=(216, 174, 58), width=2)
        bdr.line([(d, th // 2), (d + th // 2, 0)], fill=(216, 174, 58), width=2)
    bdr.rectangle([0, th // 2 - int(th * 0.075), tw, th // 2 - int(th * 0.025)], fill=(224, 180, 56))
    # Bottom half: Sultanate / Golden Tears deep maroon-crimson & gold brocade
    ym0 = th // 2
    bdr.rectangle([0, ym0, tw, th], fill=(124, 22, 32))
    bdr.rectangle([0, ym0 + int(th * 0.03), tw, ym0 + int(th * 0.07)], fill=(224, 178, 54))
    bdr.rectangle([0, th - int(th * 0.07), tw, th - int(th * 0.03)], fill=(224, 178, 54))
    ym_c = ym0 + th // 4
    for dx in range(step_q // 2, tw, step_q * 2):
        r_w = int(th * 0.08)
        bdr.ellipse([dx - r_w, ym_c - r_w, dx + r_w, ym_c + r_w], outline=(230, 186, 62), width=2)
        for sp_i in range(8):
            ang_s = sp_i * math.pi / 4.0
            bdr.line([(dx, ym_c), (dx + int(r_w * math.cos(ang_s)), ym_c + int(r_w * math.sin(ang_s)))], fill=(230, 186, 62), width=1)
    br_arr = np.asarray(br_im, dtype=np.float64) / 255.0
    gold_mask = ((br_arr[..., 0] > 0.72) & (br_arr[..., 1] > 0.55)).astype(np.float64)
    put_tile(0, 3, br_arr * (0.90 + 0.16 * weave[:, :, None]),
             0.55 * weave + 0.35 * gold_mask,
             0.62 * (1.0 - gold_mask) + 0.30 * gold_mask,
             0.78 * gold_mask)

    # (1,3) Highland Wood & Jade-Bamboo (v: 0..0.52 carved walnut/ash timber; v: 0.52..1.0 bamboo & cask staves)
    f_wd = _fbm(th, tw, [(8, 42, 0.65), (18, 84, 0.35)], 851)
    grain_w = 0.5 + 0.5 * np.sin(xx * 2.0 * math.pi * 9.0 + 3.0 * f_wd)
    walnut = np.array([0.38, 0.23, 0.12])[None, None, :] * (0.78 + 0.38 * grain_w[:, :, None])
    staves = 0.5 + 0.5 * np.cos(xx * 2.0 * math.pi * 12.0)
    bamboo = np.array([0.58, 0.46, 0.25])[None, None, :] * (0.78 + 0.32 * (0.65 * staves + 0.35 * f_wd))[:, :, None]
    w_bam = smoothstep(0.50, 0.55, yy)
    put_tile(1, 3,
             walnut * (1.0 - w_bam)[:, :, None] + bamboo * w_bam[:, :, None],
             (1.0 - w_bam) * 0.5 * grain_w + w_bam * 0.65 * staves,
             0.56 * (1.0 - w_bam) + 0.50 * w_bam)

    # (2,3) Dull Lead/Iron (v: 0..0.48 LS-nnn lead crate & pickhead) & Hammered Qiblai Copper (v: 0.48..1.0)
    f_mt = _fbm(th, tw, [(20, 20, 0.6), (44, 44, 0.4)], 863)
    lead_c = np.array([0.30, 0.32, 0.35])[None, None, :] * (0.84 + 0.28 * f_mt[:, :, None])
    copper_c = np.array([0.82, 0.44, 0.25])[None, None, :] * (0.86 + 0.24 * f_mt[:, :, None])
    w_cop = smoothstep(0.46, 0.52, yy)
    put_tile(2, 3,
             lead_c * (1.0 - w_cop)[:, :, None] + copper_c * w_cop[:, :, None],
             0.45 * f_mt,
             0.56 * (1.0 - w_cop) + 0.28 * w_cop,
             0.76 * (1.0 - w_cop) + 0.90 * w_cop)

    # (3,3) Marigold Garland (0..0.34), Silk & Dar-ling Paper Bales (0.34..0.68), Gold-Ore Canvas & Fletching (0.68..1.0)
    f_cg = _fbm(th, tw, [(24, 24, 0.6), (48, 48, 0.4)], 877)
    petals_m = 0.5 + 0.5 * np.sin(xx * 2.0 * math.pi * 14.0) * np.sin(yy * 2.0 * math.pi * 18.0)
    marigold = (np.array([0.96, 0.60, 0.07]) * petals_m[:, :, None] + np.array([0.88, 0.24, 0.06]) * (1.0 - petals_m[:, :, None]))
    # Mid band: left/top cream Dar-ling paper + turquoise/crimson silk bales
    w_silk_stripe = 0.5 + 0.5 * np.sin(yy * 2.0 * math.pi * 16.0)
    paper_silk = np.array([0.88, 0.83, 0.71])[None, None, :] * (1.0 - 0.55 * w_silk_stripe[:, :, None]) + np.array([0.14, 0.54, 0.56])[None, None, :] * (0.55 * w_silk_stripe[:, :, None])
    # Bottom band: dusty canvas + glinting gold-quartz ore specks!
    gold_speck = smoothstep(0.74, 0.86, f_cg) * smoothstep(0.80, 0.88, yy)
    canvas_ore = np.array([0.64, 0.58, 0.46])[None, None, :] * (0.82 + 0.30 * f_cg[:, :, None]) * (1.0 - gold_speck[:, :, None]) + np.array([0.95, 0.78, 0.22])[None, None, :] * gold_speck[:, :, None]
    w_mid = smoothstep(0.32, 0.37, yy) * (1.0 - smoothstep(0.66, 0.71, yy))
    w_bot = smoothstep(0.68, 0.73, yy)
    w_top = np.clip(1.0 - w_mid - w_bot, 0.0, 1.0)
    put_tile(3, 3,
             marigold * w_top[:, :, None] + paper_silk * w_mid[:, :, None] + canvas_ore * w_bot[:, :, None],
             0.7 * petals_m * w_top + 0.4 * weave * w_mid + 0.6 * f_cg * w_bot,
             0.82 * w_top + 0.74 * w_mid + (0.84 * (1.0 - gold_speck) + 0.22 * gold_speck) * w_bot,
             0.88 * gold_speck * w_bot)

    # --- ROW 4: Tier-3 Fellgang / Traveller / Wildcat Tack Tiles ---
    # (0,4) traveller_vardo: Top (0..0.54) Harlequin crimson/teal/repochre painted scroll harness; Bot (0.54..1.0) brass terret hardware
    tv_im = Image.new('RGB', (tw, th), (158, 28, 30))
    tvd = ImageDraw.Draw(tv_im)
    ym_tv = int(th * 0.54)
    tvd.rectangle([0, 0, tw, ym_tv], fill=(158, 28, 30))
    tvd.rectangle([0, int(th * 0.14), tw, int(th * 0.40)], fill=(26, 112, 114))
    tvd.rectangle([0, int(th * 0.10), tw, int(th * 0.14)], fill=(218, 162, 38))
    tvd.rectangle([0, int(th * 0.40), tw, int(th * 0.44)], fill=(218, 162, 38))
    step_tv = max(20, tw // 5)
    for dx in range(0, tw + step_tv, step_tv):
        cx_t, cy_t = dx + step_tv // 2, int(th * 0.27)
        tvd.polygon([(cx_t, cy_t - 16), (cx_t + 16, cy_t), (cx_t, cy_t + 16), (cx_t - 16, cy_t)],
                    fill=(218, 162, 38), outline=(244, 236, 210))
        tvd.polygon([(cx_t, cy_t - 9), (cx_t + 9, cy_t), (cx_t, cy_t + 9), (cx_t - 9, cy_t)],
                    fill=(158, 28, 30))
    tvd.rectangle([0, ym_tv, tw, th], fill=(218, 174, 58))
    for dx in range(16, tw, 32):
        tvd.ellipse([dx - 8, int(th * 0.72), dx + 8, int(th * 0.88)], fill=(242, 206, 98), outline=(140, 98, 22), width=2)
    tv_arr = np.asarray(tv_im, dtype=np.float64) / 255.0
    w_tv_br = smoothstep(0.52, 0.56, yy)
    tv_gilt = ((tv_arr[..., 0] > 0.78) & (tv_arr[..., 1] > 0.58)).astype(np.float64)
    put_tile(0, 4,
             tv_arr * (0.88 + 0.18 * f_lth[:, :, None]),
             0.38 * f_lth * (1.0 - w_tv_br) + 0.30 * tv_gilt,
             0.34 * (1.0 - w_tv_br) + 0.20 * w_tv_br,
             0.88 * np.maximum(w_tv_br, 0.65 * tv_gilt))

    # (1,4) fell_maud_plaid: Top (0..0.55) Greased slate-wool maud plaid check; Bot (0.55..1.0) plaited willow/ash creel basketry
    md_im = Image.new('RGB', (tw, th), (62, 68, 74))
    mdd = ImageDraw.Draw(md_im)
    ym_md = int(th * 0.55)
    for px in range(0, tw, 24):
        mdd.rectangle([px, 0, px + 10, ym_md], fill=(38, 42, 48))
        mdd.line([(px + 17, 0), (px + 17, ym_md)], fill=(216, 208, 188), width=2)
    for py in range(0, ym_md, 20):
        mdd.rectangle([0, py, tw, py + 8], fill=(42, 46, 52))
        mdd.line([(0, py + 14), (tw, py + 14)], fill=(154, 48, 38), width=2)
    md_arr = (np.asarray(md_im, dtype=np.float64) / 255.0) * (0.86 + 0.22 * weave[:, :, None])
    plait = 0.5 + 0.5 * np.sin(xx * 2.0 * math.pi * 12.0 + 0.6 * np.sin(yy * 2.0 * math.pi * 18.0))
    creel_c = np.array([0.55, 0.43, 0.26])[None, None, :] * (0.74 + 0.42 * (0.65 * plait + 0.35 * f_wd))[:, :, None]
    w_crl = smoothstep(0.53, 0.57, yy)
    put_tile(1, 4,
             md_arr * (1.0 - w_crl)[:, :, None] + creel_c * w_crl[:, :, None],
             0.55 * weave * (1.0 - w_crl) + 0.80 * plait * w_crl,
             0.82 * (1.0 - w_crl) + 0.68 * w_crl)

    # (2,4) wildcat_roadsign: Top (0..0.54) Sheared yellow/red highway sign + Wildcat white boast squares; Bot (0.54..1.0) truck tyre rubber
    wc_im = Image.new('RGB', (tw, th), (216, 160, 28))
    wcd = ImageDraw.Draw(wc_im)
    ym_wc = int(th * 0.54)
    for k_c in range(-4, 10):
        x0 = k_c * 28
        wcd.polygon([(x0, 0), (x0 + 14, 0), (x0 - 8, 22), (x0 - 22, 22)], fill=(28, 26, 24))
    wcd.rectangle([0, 24, tw, 58], fill=(178, 36, 28))
    for bx in range(14, tw - 18, 34):
        wcd.rectangle([bx, 66, bx + 20, 86], fill=(242, 240, 232), outline=(28, 26, 24), width=2)
    wc_arr = np.asarray(wc_im, dtype=np.float64) / 255.0
    chip_w = (f_mt > 0.76).astype(np.float64) * 0.55
    wc_sign = wc_arr * (1.0 - chip_w[:, :, None]) + np.array([0.34, 0.33, 0.32])[None, None, :] * chip_w[:, :, None]
    tread = 0.5 + 0.5 * np.cos(2.0 * math.pi * (yy * 14.0 + np.abs(xx - 0.5) * 6.0))
    tyre_c = np.array([0.12, 0.12, 0.13])[None, None, :] * (0.78 + 0.34 * tread[:, :, None])
    w_tyr = smoothstep(0.52, 0.56, yy)
    put_tile(2, 4,
             wc_sign * (1.0 - w_tyr)[:, :, None] + tyre_c * w_tyr[:, :, None],
             0.35 * chip_w * (1.0 - w_tyr) + 0.75 * tread * w_tyr,
             (0.36 + 0.28 * chip_w) * (1.0 - w_tyr) + 0.84 * w_tyr,
             (0.22 + 0.65 * chip_w) * (1.0 - w_tyr) + 0.03 * w_tyr)

    # (3,4) halite_javelin: Top (0..0.52) Crystalline white/rose Fellgang salt blocks; Bot (0.52..1.0) peeled ash javelin shafts & fletching
    cryst_s = 0.5 + 0.5 * np.sin(xx * 28.0 + 3.2 * f_cg) * np.cos(yy * 28.0 - 2.8 * f_cg)
    salt_c = np.array([0.90, 0.87, 0.85])[None, None, :] * (0.86 + 0.18 * cryst_s[:, :, None])
    ash_c = np.array([0.74, 0.64, 0.45])[None, None, :] * (0.82 + 0.28 * grain_w[:, :, None])
    w_jav = smoothstep(0.50, 0.55, yy)
    put_tile(3, 4,
             salt_c * (1.0 - w_jav)[:, :, None] + ash_c * w_jav[:, :, None],
             0.65 * cryst_s * (1.0 - w_jav) + 0.45 * grain_w * w_jav,
             0.30 * (1.0 - w_jav) + 0.52 * w_jav)

    # Tangent-space normal map from height_map
    dh_dx = np.roll(height_map, -1, axis=1) - np.roll(height_map, 1, axis=1)
    dh_dy = np.roll(height_map, -1, axis=0) - np.roll(height_map, 1, axis=0)
    strength = 2.6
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
        """Add a ( nr, nc, 3 ) surface grid with smooth area-weighted vertex normals."""
        nr, nc, _ = P.shape
        base = self.v_count
        self.v_count += nr * nc
        dP_dr = np.zeros_like(P)
        dP_dc = np.zeros_like(P)
        dP_dr[1:-1] = P[2:] - P[:-2]
        dP_dr[0] = P[1] - P[0]
        dP_dr[-1] = P[-1] - P[-2]
        if closed_u:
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
        p_hip, p_mid, p_fet = [np.asarray(p, dtype=np.float64) for p in joints_xyz]
        r_hip, r_mid, r_fet, r_hoof = radii_xz
        ring_specs = []
        for k in range(5):
            u = k / 4.0
            c = p_hip * (1.0 - u) + p_mid * u
            swell = 1.0 + 0.14 * math.sin(math.pi * u)
            rx = (r_hip[0] * (1 - u) + r_mid[0] * u) * swell
            rz = (r_hip[1] * (1 - u) + r_mid[1] * u) * swell
            if k == 4:
                rx *= 1.06; rz *= 1.06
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

        coronet = np.array([p_fet[0], max(0.045, p_fet[1] * 0.48), p_fet[2] + foot_len * 0.22])
        sole = np.array([p_fet[0], 0.0, p_fet[2] + foot_len * 0.42])
        ring_specs.append((coronet, r_hoof[0] * 0.92, r_hoof[1] * 0.90, 0.0, {leg_bones[1]: 0.2, leg_bones[2]: 0.8}, True))
        ring_specs.append((sole + np.array([0.0, 0.012, 0.0]), r_hoof[0] * 1.04, r_hoof[1] * 1.08, foot_len * 0.12, {leg_bones[2]: 1.0}, True))
        ring_specs.append((sole, r_hoof[0] * 1.02, r_hoof[1] * 1.06, foot_len * 0.12, {leg_bones[2]: 1.0}, True))
        ring_specs.append((sole, 0.002, 0.002, foot_len * 0.10, {leg_bones[2]: 1.0}, True))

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
                    sa, ca = math.sin(a), math.cos(a)
                    cleft = 1.0
                    if cloven and part_is_hoof and ca > 0.35 and r_i < nr - 1:
                        cleft = 1.0 - 0.24 * math.exp(-((sa / 0.28) ** 2))
                    P[r_i, c_i] = np.array([
                        ctr[0] + rx * sa,
                        ctr[1],
                        ctr[2] + (rz * ca + (z_toe if ca > 0 else 0.0)) * cleft,
                    ])
                    UV[r_i, c_i] = map_uv(tile, u_ring[c_i], vv, sub_v=sub_v)
                    row_w.append(wd)
                Wg.append(row_w)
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

    def add_box(self, center, half_xyz, rot3, bone_weights, tile, sub_v=(0.05, 0.95), bevel=0.08):
        """Beveled 3D box (crates, paper bales, timbers, saddle cantles) with clean outward normals."""
        ctr = np.asarray(center, dtype=np.float64)
        hx, hy, hz = half_xyz
        R = np.asarray(rot3, dtype=np.float64)
        # Loft 4 vertical levels x 8 rounded-rectangle perimeter corners so edges catch crisp specular highlights!
        b = min(bevel, 0.42)
        c_pts = [
            (-1 + b, 1), (1 - b, 1), (1, 1 - b), (1, -1 + b),
            (1 - b, -1), (-1 + b, -1), (-1, -1 + b), (-1, 1 - b), (-1 + b, 1),
        ]
        y_levels = [(-1.0, 0.02), (-1.0 + b, 1.0), (1.0 - b, 1.0), (1.0, 0.02)]
        # Add cap poles + body
        rows_y = [(-1.0, 0.002), (-0.98, 0.90), (-1.0 + b * 0.7, 1.0), (1.0 - b * 0.7, 1.0), (0.98, 0.90), (1.0, 0.002)]
        nr, nc = len(rows_y), len(c_pts)
        P = np.zeros((nr, nc, 3), dtype=np.float64)
        UV = np.zeros((nr, nc, 2), dtype=np.float64)
        Wg = []
        for r_i, (yf, sf) in enumerate(rows_y):
            vv = (yf + 1.0) * 0.5
            row_w = []
            for c_i, (xf, zf) in enumerate(c_pts):
                lp = np.array([xf * hx * sf, yf * hy, zf * hz * sf])
                wp = ctr + R @ lp
                P[r_i, c_i] = wp
                UV[r_i, c_i] = map_uv(tile, c_i / float(nc - 1), vv, sub_v=sub_v)
                row_w.append(bone_weights(wp) if callable(bone_weights) else bone_weights)
            Wg.append(row_w)
        self.add_grid(P, UV, Wg, closed_u=True, flip=False)

    def add_lathe(self, base_pos, axis_dir, hs, rs, bone_weights, tile, sub_v=(0.05, 0.95), n_seg=12, rx_scale=1.0):
        """Turned 3D vessel/canister/finial along axis_dir with profile heights `hs` and radii `rs`."""
        p0 = np.asarray(base_pos, dtype=np.float64)
        ax = normalize(axis_dir)
        centers = [p0 + ax * h for h in hs]
        rads = [[max(0.002, r * rx_scale), max(0.002, r)] for r in rs]
        self.add_tube(
            centers, rads,
            lambda s: (lambda a, pt: bone_weights(pt) if callable(bone_weights) else bone_weights),
            tile, sub_v=sub_v, n_seg=n_seg, cap_start=True, cap_end=True,
        )

    def add_drape_sheet(self, z_vals, u_vals, surf_fn, thick, weight_fn, tile, sub_v=(0.04, 0.48)):
        """Thickened 3D saddlecloth / shabrack / pad draping over both flanks from spine (-1..+1 across arch)."""
        nz, nu = len(z_vals), len(u_vals)
        # Top surface + bottom surface so cloth has real thickness and zero backface culling gaps!
        for is_bot in (False, True):
            P = np.zeros((nz, nu, 3), dtype=np.float64)
            UV = np.zeros((nz, nu, 2), dtype=np.float64)
            Wg = []
            for i, z in enumerate(z_vals):
                sz = i / max(1.0, float(nz - 1))
                row_w = []
                for j, u in enumerate(u_vals):
                    pt, out_n = surf_fn(z, u, sz)
                    off = -thick if is_bot else 0.0
                    p_fin = pt + out_n * off
                    P[i, j] = p_fin
                    UV[i, j] = map_uv(tile, abs(u), sz, sub_v=sub_v)
                    row_w.append(weight_fn(p_fin))
                Wg.append(row_w)
            # Check orientation: d_col goes from u=-1 (-X) to u=+1 (+X), d_row goes from z0 (-Z) to z1 (+Z)
            # (+X) x (+Z) = (0, -1, 0) downward! So flip=True gives (+0, +1, 0) upward on top face!
            self.add_grid(P, UV, Wg, closed_u=False, flip=(not is_bot))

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
# Species Builders (Exact Metric Proportions, Silhouettes, Collars & Tack Slots)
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


def _build_yak_oidong_tack():
    """Slot_Tack_Oidong: Longsong / Singing Gjar timber cross-tree pack-saddle, LS-nnn lead crystal crate,
    Dar-ling handmade paper bales, and crimson yak-tail bell-tassels."""
    t = MeshAcc()
    w_sad = {'Spine': 0.72, 'Chest': 0.28}
    # Felt/woven saddle blanket over yak back (z = -0.46 .. +0.26)
    zs = np.linspace(-0.46, 0.26, 9)
    us = np.linspace(-1.0, 1.0, 11)
    def yak_pad_surf(z, u, sz):
        ang = u * 1.25
        pt = np.array([0.41 * math.sin(ang), 0.93 + 0.36 * math.cos(ang), z])
        n = normalize([math.sin(ang), math.cos(ang), 0.0])
        return pt, n
    t.add_drape_sheet(zs, us, yak_pad_surf, 0.022, lambda p: w_sad, 'textile', sub_v=(0.04, 0.46))

    # Timber X-frame cross-tree arches (front z=+0.18, rear z=-0.38) + longitudinal side bars
    for zc in (-0.38, 0.18):
        for s in (-1.0, 1.0):
            p_bot = [s * 0.36, 1.04, zc]
            p_top = [-s * 0.08, 1.42, zc]
            t.add_tube([p_bot, p_top], [[0.026, 0.022], [0.024, 0.020]], lambda _: w_sad, 'wood_bamboo', sub_v=(0.04, 0.48), n_seg=6)
    for s in (-1.0, 1.0):
        t.add_tube([[s * 0.32, 1.18, -0.44], [s * 0.32, 1.18, 0.24]], [[0.024, 0.024], [0.024, 0.024]],
                   lambda _: w_sad, 'wood_bamboo', sub_v=(0.04, 0.48), n_seg=6)
    # Leather belly girth strap
    t.add_harness_band(
        lambda a: [0.405 * math.sin(a), 0.92 + 0.365 * math.cos(a), -0.10],
        width=0.075, thick=0.018, weight_fn=lambda a, p: w_sad, tile='leather', sub_v=(0.06, 0.54), n_u=14,
    )

    # Left (+X) load: Octagonal dull-lead LS-nnn temporal crystal containment crate + wax/brass seal!
    t.add_lathe([0.48, 0.90, -0.10], [0.0, 1.0, 0.0], [0.0, 0.04, 0.36, 0.40], [0.15, 0.17, 0.17, 0.14],
                w_sad, 'metal_lead_cop', sub_v=(0.05, 0.44), n_seg=8, rx_scale=0.88)
    t.add_torus_ring([0.62, 1.12, -0.10], [1.0, 0.0, 0.0], 0.042, 0.010, w_sad, tile='brass_eye', sub_v=(0.05, 0.48), n_maj=8, n_min=5)

    # Right (-X) load: Twin corded Dar-ling handmade pecha paper bales + top rolled map case!
    for dy, dz in ((0.98, -0.10), (1.20, -0.10)):
        t.add_box([-0.48, dy, dz], [0.12, 0.10, 0.24], rot_z(0.18), w_sad, 'cargo_garland', sub_v=(0.38, 0.66))
        for z_r in (-0.24, 0.04):
            t.add_torus_ring([-0.48, dy, z_r], [0.0, 0.0, 1.0], 0.13, 0.009, w_sad, tile='leather', sub_v=(0.64, 0.95), n_maj=10, n_min=5)
    t.add_tube([[0.0, 1.35, -0.36], [0.0, 1.35, 0.18]], [[0.065, 0.065], [0.065, 0.065]],
               lambda _: w_sad, 'leather', sub_v=(0.06, 0.54), n_seg=8)

    # Crimson yak-tail bell-tassels & brass kora bell at chest collar!
    w_col = {'Chest': 0.55, 'Neck1': 0.45}
    t.add_lathe([0.0, 0.50, 0.66], [0.0, 1.0, 0.0], [0.0, 0.06, 0.11], [0.052, 0.040, 0.018],
                w_col, 'brass_eye', sub_v=(0.05, 0.48), n_seg=10)
    for s in (-1.0, 1.0):
        t.add_lathe([s * 0.26, 0.68, 0.62], [0.0, 1.0, 0.0], [0.0, 0.10, 0.18, 0.22], [0.018, 0.050, 0.036, 0.015],
                    w_col, 'brocade_tempest', sub_v=(0.55, 0.92), n_seg=8)
    return t.finalize()


def _build_donkey_ore_tack(S, L_scale, bw_mul):
    """Slot_Tack_OreTrain: Strongwall / Kold-Lod heavy canvas-and-rawhide gold-ore saddlebags + miner's pickaxe."""
    t = MeshAcc()
    w_sad = {'Spine': 0.68, 'Chest': 0.32}
    # Rawhide saddle pad & twin cinch straps
    zs = np.linspace(-0.36 * L_scale, 0.18 * L_scale, 8)
    us = np.linspace(-1.0, 1.0, 11)
    def donk_pad(z, u, sz):
        ang = u * 1.30
        pt = np.array([0.275 * S * bw_mul * math.sin(ang), 1.03 * S + 0.265 * S * math.cos(ang), z])
        return pt, normalize([math.sin(ang), math.cos(ang), 0.0])
    t.add_drape_sheet(zs, us, donk_pad, 0.018, lambda p: w_sad, 'leather', sub_v=(0.06, 0.54))

    # Bulging canvas-and-rawhide gold-ore pannier sacks on both flanks (+X and -X)
    for s in (-1.0, 1.0):
        bx = s * 0.29 * S * bw_mul
        by = 0.93 * S
        bz = -0.09 * L_scale
        t.add_box([bx, by, bz], [0.105, 0.165, 0.21], rot_z(-s * 0.14), w_sad, 'cargo_garland', sub_v=(0.72, 0.96), bevel=0.26)
        # Rawhide rim collar + glinting gold-quartz ore mound at sack mouth!
        t.add_torus_ring([bx + s * 0.01, by + 0.15, bz], [s * 0.14, 1.0, 0.0], 0.115, 0.016, w_sad,
                         tile='leather', sub_v=(0.06, 0.54), n_maj=12, n_min=5)
        t.add_lathe([bx + s * 0.01, by + 0.13, bz], [0.0, 1.0, 0.0], [0.0, 0.055, 0.09], [0.095, 0.075, 0.02],
                    w_sad, 'cargo_garland', sub_v=(0.78, 0.98), n_seg=8, rx_scale=0.72)

    # Strapped Strongwall miner's pickaxe lengthwise across top ridge!
    helve_y = 1.16 * S
    t.add_tube([[0.0, helve_y, -0.38 * L_scale], [0.0, helve_y + 0.02, 0.24 * L_scale]],
               [[0.018, 0.018], [0.020, 0.020]], lambda _: w_sad, 'wood_bamboo', sub_v=(0.05, 0.46), n_seg=8)
    # Curved forged iron double-pointed pickhead at z = +0.16 * L_scale
    pk_pts = catmull_rom_chain([
        [-0.21, helve_y - 0.035, 0.14 * L_scale],
        [-0.08, helve_y + 0.015, 0.16 * L_scale],
        [ 0.00, helve_y + 0.022, 0.16 * L_scale],
        [ 0.08, helve_y + 0.015, 0.16 * L_scale],
        [ 0.21, helve_y - 0.035, 0.14 * L_scale],
    ], 9)
    pk_rads = [[0.006, 0.006], [0.016, 0.018], [0.024, 0.026], [0.028, 0.028], [0.030, 0.030],
               [0.028, 0.028], [0.024, 0.026], [0.016, 0.018], [0.006, 0.006]]
    t.add_tube(pk_pts, pk_rads, lambda _: w_sad, 'metal_lead_cop', sub_v=(0.05, 0.44), n_seg=8)
    return t.finalize()


def build_yak():
    """Shaggy Cempu / Oidong highland yak: shoulders 1.28 m, HitchSocket at y = 1.24 m + Slot_Tack_Oidong."""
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
    knots = [
        [0.0, 0.96, -0.92, 0.16, 0.18],
        [0.0, 0.95, -0.72, 0.31, 0.30],
        [0.0, 0.93, -0.35, 0.38, 0.34],
        [0.0, 0.92,  0.08, 0.40, 0.36],
        [0.0, 0.95,  0.44, 0.36, 0.33],
        [0.0, 0.94,  0.72, 0.27, 0.29],
        [0.0, 0.93,  0.96, 0.20, 0.23],
        [0.0, 0.93,  1.12, 0.17, 0.18],
        [0.0, 0.84,  1.28, 0.14, 0.14],
        [0.0, 0.74,  1.42, 0.11, 0.10],
        [0.0, 0.68,  1.50, 0.09, 0.08],
    ]
    sp = catmull_rom_chain(knots, 22)

    def yak_profile(s, a, dx, dy):
        ca = math.cos(a)
        hump_env = math.exp(-(((s - 0.43) / 0.13) ** 2))
        if ca > 0.0:
            dy += 0.085 * hump_env * (ca ** 1.6)
        else:
            brisket = math.exp(-(((s - 0.56) / 0.16) ** 2))
            dy -= 0.075 * brisket * ((-ca) ** 1.5)
        return dx, dy

    body_bones = ['Pelvis', 'Spine', 'Chest', 'Neck1', 'Neck2', 'Head', 'Head']
    acc.add_tube(sp[:, :3], sp[:, 3:5], lambda s: chain_weights(s, body_bones),
                 'yak_fur', sub_v=(0.05, 0.85), n_seg=16, profile_fn=yak_profile)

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

    add_eyes_and_ears(acc, (0.145, 0.93, 1.20), 0.024, (0.14, 0.98, 1.10),
                      0.14, (0.042, 0.022), 1.18, 'yak_fur', (0.15, 0.70))

    acc.add_torus_ring([0.0, 0.65, 1.53], [0.0, 0.25, 1.0], 0.042, 0.009, {'Head': 1.0}, n_maj=10, n_min=5)

    t_pts = catmull_rom_chain([
        [0.0, 1.05, -0.92, 0.045, 0.045],
        [0.0, 0.90, -1.01, 0.075, 0.070],
        [0.0, 0.68, -1.06, 0.105, 0.095],
        [0.0, 0.45, -1.05, 0.085, 0.080],
        [0.0, 0.30, -1.02, 0.025, 0.025],
    ], 9)
    acc.add_tube(t_pts[:, :3], t_pts[:, 3:5], lambda s: chain_weights(s, ['Tail1', 'Tail2', 'Tail3']),
                 'yak_fur', sub_v=(0.30, 0.98), n_seg=8)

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
        'tack_slots': {'Slot_Tack_Oidong': _build_yak_oidong_tack()},
        'hitch': [0.0, 1.24, 0.50],
        'graze_angles': (0.38, 0.28, 0.06),
        'stride_half': 0.28,
        'lift_h': 0.11,
        'walk_speed': 1.15,
    }


def build_equid(name, withers_y, hitch_y, coat_tile, is_donkey):
    """Build sturdy Royal Pass pack-mule (withers 1.32 m) or Strongwall donkey (withers 1.08 m + Slot_Tack_OreTrain)."""
    S = withers_y / 1.32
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
    bw_mul = 1.06 if is_donkey else 1.0
    knots = [
        [0.0, 1.06 * S, -0.78 * L_scale, 0.12 * S * bw_mul, 0.14 * S],
        [0.0, 1.07 * S, -0.60 * L_scale, 0.23 * S * bw_mul, 0.23 * S],
        [0.0, 1.03 * S, -0.22 * L_scale, 0.26 * S * bw_mul, 0.25 * S],
        [0.0, 1.02 * S,  0.16 * L_scale, 0.25 * S * bw_mul, 0.26 * S],
        [0.0, 1.06 * S,  0.44 * L_scale, 0.21 * S * bw_mul, 0.26 * S],
        [0.0, 1.20 * S,  0.60 * L_scale, 0.14 * S * bw_mul, 0.20 * S],
        [0.0, 1.38 * S,  0.75 * L_scale, 0.10 * S * bw_mul, 0.14 * S],
        [0.0, 1.50 * S,  0.85 * L_scale, 0.105 * S * bw_mul, 0.12 * S],
        [0.0, 1.41 * S,  0.99 * L_scale, 0.090 * S * bw_mul, 0.105 * S],
        [0.0, 1.30 * S,  1.13 * L_scale, 0.068 * S * bw_mul, 0.078 * S],
        [0.0, 1.22 * S,  1.23 * L_scale, 0.056 * S * bw_mul, 0.062 * S],
    ]
    sp = catmull_rom_chain(knots, 22)

    def equid_v(s, a, pt):
        ca = math.cos(a)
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

    mane_pts = catmull_rom_chain([
        [0.0, 1.30 * S, 0.44 * L_scale, 0.018 * S, 0.042 * S],
        [0.0, 1.41 * S, 0.61 * L_scale, 0.020 * S, 0.052 * S],
        [0.0, 1.54 * S, 0.76 * L_scale, 0.018 * S, 0.048 * S],
        [0.0, 1.59 * S, 0.85 * L_scale, 0.014 * S, 0.030 * S],
    ], 8)
    acc.add_tube(mane_pts[:, :3], mane_pts[:, 3:5],
                 lambda s: chain_weights(0.42 + 0.42 * s, body_bones),
                 coat_tile, sub_v=(0.88, 0.98), n_seg=6)

    ear_len = 0.25 if is_donkey else 0.24
    add_eyes_and_ears(acc, (0.092 * S * bw_mul, 1.45 * S, 0.95 * L_scale), 0.020 * S,
                      (0.066 * S, 1.56 * S, 0.83 * L_scale), ear_len, (0.036, 0.020),
                      0.26, coat_tile, (0.12, 0.55))

    t_pts = catmull_rom_chain([
        [0.0, 1.12 * S, -0.78 * L_scale, 0.034 * S, 0.034 * S],
        [0.0, 0.94 * S, -0.87 * L_scale, 0.030 * S, 0.030 * S],
        [0.0, 0.72 * S, -0.91 * L_scale, 0.048 * S, 0.045 * S],
        [0.0, 0.52 * S, -0.90 * L_scale, 0.038 * S, 0.036 * S],
        [0.0, 0.40 * S, -0.88 * L_scale, 0.012 * S, 0.012 * S],
    ], 9)
    acc.add_tube(t_pts[:, :3], t_pts[:, 3:5], lambda s: chain_weights(s, ['Tail1', 'Tail2', 'Tail3']),
                 coat_tile, sub_v=(0.86, 0.98), n_seg=8)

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

    strap_sub = (0.62, 0.96) if is_donkey else (0.06, 0.54)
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
    acc.add_harness_band(
        lambda a: [0.268 * S * bw_mul * math.sin(a), 1.03 * S + 0.268 * S * math.cos(a), 0.16 * L_scale],
        width=0.072 * S, thick=0.018 * S,
        weight_fn=lambda a, p: {'Chest': 0.7, 'Spine': 0.3},
        tile='leather', sub_v=(0.06, 0.54), n_u=14,
    )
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

    graze_ang = (1.24, 0.65, -0.22) if not is_donkey else (1.17, 0.60, -0.22)
    if is_donkey:
        tack = {'Slot_Tack_OreTrain': _build_donkey_ore_tack(S, L_scale, bw_mul)}
    else:
        tack = {
            'Slot_Tack_TravellerVardo': _build_equid_tack_traveller_vardo(is_horse=False),
            'Slot_Tack_FellDrover':     _build_equid_tack_fell_drover(is_horse=False),
        }
    return {
        'name': name,
        'jpos': jpos,
        'mesh': acc.finalize(),
        'tack_slots': tack,
        'hitch': [0.0, hitch_y, round(float(hitch_z), 4)],
        'graze_angles': graze_ang,
        'stride_half': 0.30 if not is_donkey else 0.26,
        'lift_h': 0.12 if not is_donkey else 0.10,
        'walk_speed': 1.15,
    }


def _build_equid_tack_traveller_vardo(is_horse=False):
    """Slot_Tack_TravellerVardo: Blakhed Winterings Traveller painted crimson/teal/repochre vardo harness,
    peaked wooden hames shaft-collar, 3 polished brass terrets, studded blinkers, and breeching straps."""
    t = MeshAcc()
    if is_horse:
        y_sp, rx_sp, ry_sp = 1.23, 0.295, 0.312
        y_col, rx_col, ry_col, z_col = 1.28, 0.240, 0.295, 0.50
        y_rump, rx_rump, z_rump = 1.38, 0.275, -0.66
        y_brow, z_brow, rx_brow = 1.77, 1.03, 0.090
        y_eye, z_eye, x_eye = 1.73, 1.02, 0.104
        y_bit, z_bit, x_bit = 1.56, 1.25, 0.074
        w_body = lambda p: _horse_spatial_weights(p, 0.35)
        w_rein = lambda u: (lambda a, pt: _horse_spatial_weights(pt, 0.90 - 0.52 * u))
    else:
        y_sp, rx_sp, ry_sp = 1.03, 0.265, 0.265
        y_col, rx_col, ry_col, z_col = 1.04, 0.228, 0.255, 0.44
        y_rump, rx_rump, z_rump = 1.18, 0.238, -0.60
        y_brow, z_brow, rx_brow = 1.47, 0.90, 0.078
        y_eye, z_eye, x_eye = 1.44, 0.96, 0.098
        y_bit, z_bit, x_bit = 1.27, 1.16, 0.068
        body_b = ['Pelvis', 'Spine', 'Chest', 'Neck1', 'Neck2', 'Head', 'Head']
        w_body = lambda p: {'Spine': 0.72, 'Chest': 0.28}
        w_rein = lambda u: chain_weights(0.88 - 0.46 * u, body_b)

    w_col = {'Chest': 0.74, 'Neck1': 0.26}
    w_sad = {'Spine': 0.70, 'Chest': 0.30}
    w_cru = {'Pelvis': 0.80, 'Spine': 0.20}

    # 1. Painted crimson/teal/repochre harness saddle-pad & shaft back-band
    zs = np.linspace(-0.22, 0.18, 7)
    us = np.linspace(-1.0, 1.0, 11)
    def vardo_pad(z, u, sz):
        ang = u * 1.18
        pt = np.array([rx_sp * math.sin(ang), y_sp + ry_sp * math.cos(ang), z])
        return pt, normalize([math.sin(ang), math.cos(ang), 0.0])
    t.add_drape_sheet(zs, us, vardo_pad, 0.020, w_body, 'traveller_vardo', sub_v=(0.02, 0.50))
    t.add_harness_band(
        lambda a: [(rx_sp + 0.012) * math.sin(a), y_sp + (ry_sp + 0.012) * math.cos(a), -0.02],
        width=0.078, thick=0.018, weight_fn=lambda a, p: w_sad, tile='leather', sub_v=(0.06, 0.54), n_u=14,
    )

    # 3 Polished brass terret rings on harness saddle + 2 heavy iron/brass vardo shaft tug-loops!
    y_top_sad = y_sp + ry_sp + 0.048
    t.add_torus_ring([0.0, y_top_sad + 0.015, -0.02], [0.0, 0.0, 1.0], 0.036, 0.008, w_sad,
                     tile='traveller_vardo', sub_v=(0.56, 0.96), n_maj=10, n_min=5)
    for s in (-1.0, 1.0):
        t.add_torus_ring([s * rx_sp * 0.62, y_sp + ry_sp * 0.82, 0.00], [0.0, 0.0, 1.0], 0.030, 0.007, w_sad,
                         tile='traveller_vardo', sub_v=(0.56, 0.96), n_maj=10, n_min=5)
        t.add_torus_ring([s * (rx_sp + 0.028), y_sp + 0.02, -0.02], [0.0, 0.0, 1.0], 0.046, 0.011, w_sad,
                         tile='traveller_vardo', sub_v=(0.56, 0.96), n_maj=10, n_min=5)

    # 2. Padded draught shaft-collar + peaked harlequin-painted wooden hames & brass hame finials!
    us_c = np.linspace(0.0, 2.0 * math.pi, 17); us_c[-1] = 0.0
    col_pts = [[rx_col * math.sin(a), y_col + ry_col * math.cos(a), z_col + 0.08 * (1.0 - math.cos(a))] for a in us_c]
    t.add_tube(col_pts, [[0.044, 0.052]] * len(us_c), lambda _: w_col, 'leather', sub_v=(0.06, 0.54),
               n_seg=8, cap_start=False, cap_end=False)
    for s in (-1.0, 1.0):
        hame_pts = catmull_rom_chain([
            [s * 0.05, y_col - ry_col - 0.02, z_col + 0.16],
            [s * (rx_col + 0.025), y_col - 0.02, z_col + 0.09],
            [s * (rx_col * 0.78), y_col + ry_col * 0.72, z_col + 0.02],
            [s * 0.065, y_col + ry_col + 0.09, z_col - 0.01],
        ], 9)
        t.add_tube(hame_pts, [[0.020, 0.026]] * 9, lambda _: w_col, 'traveller_vardo', sub_v=(0.02, 0.50), n_seg=6)
        t.add_lathe([s * 0.065, y_col + ry_col + 0.08, z_col - 0.01], [s * 0.18, 1.0, 0.0],
                    [0.0, 0.04, 0.08], [0.016, 0.030, 0.010], w_col, 'traveller_vardo', sub_v=(0.56, 0.96), n_seg=8)
        t.add_torus_ring([s * (rx_col + 0.032), y_col + 0.02, z_col + 0.08], [1.0, 0.0, 0.0], 0.034, 0.0085, w_col,
                         tile='traveller_vardo', sub_v=(0.56, 0.96), n_maj=10, n_min=5)

    # 3. Painted harlequin breeching band & crupper over hindquarters with brass medallions
    br_pts = catmull_rom_chain([
        [-rx_sp * 0.92, y_sp + 0.02, -0.06],
        [-rx_rump * 1.02, y_rump - 0.12, z_rump * 0.72],
        [0.0, y_rump - 0.14, z_rump - 0.14],
        [rx_rump * 1.02, y_rump - 0.12, z_rump * 0.72],
        [rx_sp * 0.92, y_sp + 0.02, -0.06],
    ], 11)
    t.add_tube(br_pts, [[0.014, 0.028]] * 11, lambda u: w_cru if 0.2 < u < 0.8 else w_sad,
               'traveller_vardo', sub_v=(0.02, 0.50), n_seg=6)
    t.add_tube([[0.0, y_sp + ry_sp + 0.01, -0.18], [0.0, y_rump + 0.14, z_rump - 0.08]],
               [[0.016, 0.012], [0.016, 0.012]], lambda _: w_cru, 'traveller_vardo', sub_v=(0.02, 0.50), n_seg=6)

    # 4. Bridle browband, brass-bossed leather blinkers & reins running through collar terrets
    t.add_harness_band(
        lambda a: [rx_brow * math.sin(a), y_brow + (rx_brow * 1.06) * math.cos(a), z_brow],
        width=0.026, thick=0.009, weight_fn=lambda a, p: {'Head': 1.0}, tile='traveller_vardo', sub_v=(0.02, 0.50), n_u=10,
    )
    for s in (-1.0, 1.0):
        t.add_box([s * x_eye, y_eye, z_eye - 0.02], [0.008, 0.046, 0.048], rot_y(s * 0.22),
                  {'Head': 1.0}, 'leather', sub_v=(0.06, 0.54), bevel=0.18)
        t.add_torus_ring([s * x_bit, y_bit, z_bit], [1.0, 0.0, 0.0], 0.026, 0.007, {'Head': 1.0},
                         tile='traveller_vardo', sub_v=(0.56, 0.96), n_maj=8, n_min=5)
        r_pts = catmull_rom_chain([
            [s * x_bit, y_bit, z_bit],
            [s * (rx_col * 0.82), y_col + ry_col * 0.65, z_col + 0.04],
            [s * (rx_sp * 0.62), y_sp + ry_sp * 0.82, 0.00],
            [s * 0.10, y_top_sad + 0.04, -0.26],
        ], 11)
        t.add_tube(r_pts, [[0.009, 0.009]] * 11, w_rein, 'leather', sub_v=(0.06, 0.54), n_seg=5)
    return t.finalize()


def _build_equid_tack_fell_drover(is_horse=False):
    """Slot_Tack_FellDrover: Greased West-Highland slate-plaid maud saddle-pad, ash cross-tree frame,
    twin plaited willow salt-block creels, rolled oilcloth cape, and Copper-Glacier drover bell."""
    t = MeshAcc()
    if is_horse:
        y_sp, rx_sp, ry_sp = 1.23, 0.295, 0.312
        y_bell, z_bell = 1.12, 0.64
        w_body = lambda p: _horse_spatial_weights(p, 0.35)
    else:
        y_sp, rx_sp, ry_sp = 1.03, 0.265, 0.265
        y_bell, z_bell = 0.88, 0.56
        w_body = lambda p: {'Spine': 0.72, 'Chest': 0.28}
    w_sad = {'Spine': 0.72, 'Chest': 0.28}
    w_col = {'Chest': 0.65, 'Neck1': 0.35}

    # 1. Folded greased slate-wool maud plaid blanket draped generously over Spine/Chest
    zs = np.linspace(-0.44, 0.28, 9)
    us = np.linspace(-1.0, 1.0, 13)
    def maud_surf(z, u, sz):
        ang = u * 1.28
        pt = np.array([(rx_sp + 0.015) * math.sin(ang), y_sp + (ry_sp + 0.015) * math.cos(ang), z])
        return pt, normalize([math.sin(ang), math.cos(ang), 0.0])
    t.add_drape_sheet(zs, us, maud_surf, 0.024, w_body, 'fell_maud_plaid', sub_v=(0.02, 0.52))

    # 2. Seasoned ash-wood cross-tree pack-frame + tarred hemp belly girth
    for zc in (-0.30, 0.16):
        for s in (-1.0, 1.0):
            t.add_tube([[s * rx_sp * 0.88, y_sp + ry_sp * 0.35, zc], [-s * 0.06, y_sp + ry_sp + 0.16, zc]],
                       [[0.022, 0.020], [0.020, 0.018]], lambda _: w_sad, 'wood_bamboo', sub_v=(0.05, 0.46), n_seg=6)
    t.add_harness_band(
        lambda a: [(rx_sp + 0.018) * math.sin(a), y_sp + (ry_sp + 0.018) * math.cos(a), -0.07],
        width=0.068, thick=0.016, weight_fn=lambda a, p: w_sad, tile='leather', sub_v=(0.64, 0.96), n_u=14,
    )

    # 3. Twin plaited willow/ash Fellgang kreel panniers packed with crystalline salt-blocks!
    for s in (-1.0, 1.0):
        cx = s * (rx_sp + 0.13)
        cy = y_sp - 0.02
        cz = -0.08
        t.add_box([cx, cy, cz], [0.115, 0.175, 0.24], rot_z(-s * 0.12), w_sad,
                  'fell_maud_plaid', sub_v=(0.58, 0.98), bevel=0.22)
        t.add_torus_ring([cx + s * 0.02, cy + 0.165, cz], [s * 0.12, 1.0, 0.0], 0.135, 0.016, w_sad,
                         tile='leather', sub_v=(0.64, 0.96), n_maj=12, n_min=5)
        # 2 Corded crystalline Fellgang salt-blocks protruding cleanly above creel rim
        for dz_s, tilt_x in ((-0.09, -0.06), (0.09, 0.06)):
            t.add_box([cx + s * 0.01, cy + 0.20, cz + dz_s], [0.078, 0.085, 0.075],
                      rot_z(-s * 0.12) @ rot_x(tilt_x), w_sad, 'halite_javelin', sub_v=(0.02, 0.48), bevel=0.10)

    # 4. Rolled slate-plaid/oilcloth drover cape across top ridge + cold-planished copper throat bell
    t.add_tube([[-0.22, y_sp + ry_sp + 0.10, -0.07], [0.22, y_sp + ry_sp + 0.10, -0.07]],
               [[0.065, 0.065], [0.065, 0.065]], lambda _: w_sad, 'fell_maud_plaid', sub_v=(0.02, 0.52), n_seg=8)
    t.add_lathe([0.0, y_bell, z_bell], [0.0, 1.0, 0.0], [0.0, 0.055, 0.095], [0.044, 0.034, 0.014],
                w_col, 'metal_lead_cop', sub_v=(0.52, 0.96), n_seg=8)
    return t.finalize()


def build_bactrian_camel():
    """Tall woolly twin-humped Pass caravan Bactrian camel: humps 1.78 m, HitchSocket at y = 1.48 m."""
    jpos = np.zeros((len(BONE_NAMES), 3), dtype=np.float64)
    jpos[BONE_IDX['Pelvis']] = [0.0, 1.24, -0.62]
    jpos[BONE_IDX['Spine']]  = [0.0, 1.28, -0.02]
    jpos[BONE_IDX['Chest']]  = [0.0, 1.22,  0.46]
    jpos[BONE_IDX['Neck1']]  = [0.0, 1.08,  0.56]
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
    knots = [
        [0.0, 1.24, -0.92, 0.14, 0.16],
        [0.0, 1.26, -0.68, 0.27, 0.27],
        [0.0, 1.26, -0.34, 0.30, 0.30],
        [0.0, 1.22,  0.00, 0.31, 0.27],
        [0.0, 1.25,  0.36, 0.30, 0.31],
        [0.0, 1.17,  0.62, 0.24, 0.27],
        [0.0, 1.13,  0.84, 0.17, 0.22],
        [0.0, 1.34,  1.04, 0.135, 0.18],
        [0.0, 1.64,  1.15, 0.12, 0.14],
        [0.0, 1.80,  1.20, 0.12, 0.13],
        [0.0, 1.76,  1.36, 0.095, 0.105],
        [0.0, 1.70,  1.50, 0.075, 0.085],
    ]
    sp = catmull_rom_chain(knots, 30)

    def camel_profile(s, a, dx, dy):
        ca = math.cos(a)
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
        z, y = float(pt[2]), float(pt[1])
        if z < -0.35:
            u = float(smoothstep(-0.82, -0.35, z))
            return {'Pelvis': 1.0 - u, 'Spine': u}
        if z < 0.22:
            u = float(smoothstep(-0.35, 0.22, z))
            return {'Spine': 1.0 - u, 'Chest': u}
        if z < 0.50:
            return {'Chest': 1.0}
        if z < 0.88 and s_hint < 0.72:
            u = float(smoothstep(0.50, 0.88, z))
            if y > 1.34 and z < 0.74:
                u *= float(smoothstep(1.48, 1.28, y))
            return {'Chest': 1.0 - u, 'Neck1': u}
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

    add_eyes_and_ears(acc, (0.11, 1.81, 1.29), 0.024, (0.095, 1.88, 1.15),
                      0.10, (0.036, 0.024), 0.55, 'camel_wool', (0.65, 0.95))

    t_pts = catmull_rom_chain([
        [0.0, 1.28, -0.92, 0.038, 0.038],
        [0.0, 1.08, -0.99, 0.045, 0.042],
        [0.0, 0.86, -1.02, 0.062, 0.055],
        [0.0, 0.70, -1.01, 0.020, 0.020],
    ], 8)
    acc.add_tube(t_pts[:, :3], t_pts[:, 3:5], lambda s: chain_weights(s, ['Tail1', 'Tail2', 'Tail3']),
                 'camel_wool', sub_v=(0.65, 0.96), n_seg=8)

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
    acc.add_torus_ring([0.0, 1.48, 0.56], [0.0, 0.2, 1.0], 0.046, 0.011, {'Chest': 0.78, 'Neck1': 0.22}, n_maj=10, n_min=5)
    acc.add_torus_ring([0.0, 1.53, 0.00], [0.0, 1.0, 0.0], 0.046, 0.011, {'Spine': 0.8, 'Chest': 0.2}, n_maj=10, n_min=5)

    return {
        'name': 'bactrian-camel',
        'jpos': jpos,
        'mesh': acc.finalize(),
        'tack_slots': {},
        'hitch': [0.0, 1.48, 0.56],
        'graze_angles': (0.88, 0.66, -0.18),
        'stride_half': 0.32,
        'lift_h': 0.13,
        'walk_speed': 1.15,
    }


# ---------------------------------------------------------------------------
# New Wave 2 Species #5: Domesticated Xanadui Pack-Glyptodont
# ---------------------------------------------------------------------------

def _glypt_carapace_point(theta, phi):
    """Parametric great domed glyptodont carapace:
    theta in [0.04*pi .. 0.96*pi] (front +Z nuchal arch -> rear -Z caudal arch),
    phi in [-0.54*pi .. +0.54*pi] (right skirt -> dorsal crown -> left skirt).
    Exact envelope: z in [-1.04, +0.86], x in [-0.76, +0.76] (1.52 m W!), y apex = 1.650 m!"""
    st = math.sin(theta)
    ct = math.cos(theta)
    z = -0.09 + 0.96 * ct
    # Width swells across mid-shell to exact +/-0.760 m (1.52 m W!)
    w_x = 0.760 * (st ** 0.76)
    x = w_x * math.sin(phi / 1.08 * (math.pi * 0.5) / (math.pi * 0.54))
    # Wait: normalize phi_u in [-1, 1] cleanly
    u_lat = phi / (0.54 * math.pi)  # -1 .. +1
    x = w_x * math.sin(u_lat * math.pi * 0.5)
    # Skirt hem rises at front nuchal arch (for neck) and rear caudal arch (for tail)!
    arch_front = 0.26 * (max(0.0, ct) ** 2.4) * (1.0 - 0.55 * (u_lat ** 2))
    arch_rear = 0.20 * (max(0.0, -ct) ** 2.6) * (1.0 - 0.60 * (u_lat ** 2))
    y_skirt = 0.54 + arch_front + arch_rear
    # Scalloped marginal osteoderm lobes along lower skirt rim!
    scallop = 0.022 * math.cos(theta * 14.0) * (abs(u_lat) ** 3.0)
    # Transverse osteoderm band flutes
    band_flute = 0.008 * math.cos(theta * 18.0) * (1.0 - 0.4 * abs(u_lat))
    # Crown height peaks at 1.650 m near theta = pi/2, u_lat = 0:
    dome_rise = 1.112 * (st ** 0.82) * (math.cos(u_lat * math.pi * 0.5) ** 0.86)
    y = y_skirt + dome_rise + scallop + band_flute
    return np.array([x, y, z], dtype=np.float64)


def _glypt_shell_weights(pt):
    z = float(pt[2])
    w_fr = float(smoothstep(0.32, 0.84, z)) * 0.22
    w_rr = float(smoothstep(-0.35, -0.98, z)) * 0.22
    return {'Spine': 1.0 - w_fr - w_rr, 'Chest': w_fr, 'Pelvis': w_rr}


def _build_glyptodont_tack_twohorns():
    """Slot_Tack_TwoHorns: Brotherhood of the Two Horns heavy leather girth-straps + twin timber/bamboo
    cargo panniers loaded with Xanadui silk bales, corded Lag-Solt casks, and a brass frost-lantern!"""
    t = MeshAcc()
    # 3 heavy oiled-leather carapace straps arching over the 1.65 m dome + chest/rump breast-bands
    for z_st in (-0.42, -0.06, 0.30):
        th_est = math.acos(float(np.clip((z_st + 0.09) / 0.96, -0.95, 0.95)))
        us = np.linspace(-0.98, 0.98, 17)
        prof = [(-0.5, -0.1), (-0.5, 1.0), (0.5, 1.0), (0.5, -0.1), (-0.5, -0.1)]
        P = np.zeros((len(us), len(prof), 3), dtype=np.float64)
        UV = np.zeros((len(us), len(prof), 2), dtype=np.float64)
        Wg = []
        for i, u_lat in enumerate(us):
            p_surf = _glypt_carapace_point(th_est, u_lat * 0.54 * math.pi)
            out_n = normalize([p_surf[0], max(0.25, p_surf[1] - 0.60), (p_surf[2] + 0.09) * 0.25])
            Wg.append([_glypt_shell_weights(p_surf)] * len(prof))
            for j, (sw, st) in enumerate(prof):
                P[i, j] = p_surf + np.array([0.0, 0.0, sw * 0.095]) + out_n * (st * 0.024)
                UV[i, j] = map_uv('leather', abs(u_lat), sw + 0.5, sub_v=(0.06, 0.54))
        t.add_grid(P, UV, Wg, closed_u=False, flip=True)

    # Twin timber & jade-bamboo cargo pannier cradles slung on left (+X) & right (-X) carapace flanks!
    for s in (-1.0, 1.0):
        w_p = {'Spine': 0.88, 'Chest': 0.06, 'Pelvis': 0.06}
        # Curved bamboo/timber cradle rails
        for y_r, rx_r in ((0.88, 0.78), (1.16, 0.73)):
            t.add_tube([[s * rx_r, y_r, -0.52], [s * (rx_r + 0.16), y_r, -0.52],
                        [s * (rx_r + 0.18), y_r, 0.36], [s * rx_r, y_r, 0.36]],
                       [[0.024, 0.024]] * 4, lambda _: w_p, 'wood_bamboo', sub_v=(0.54, 0.96), n_seg=6)
        for z_post in (-0.48, -0.08, 0.32):
            t.add_tube([[s * 0.76, 0.84, z_post], [s * 0.93, 0.86, z_post], [s * 0.89, 1.24, z_post]],
                       [[0.022, 0.022]] * 3, lambda _: w_p, 'wood_bamboo', sub_v=(0.05, 0.46), n_seg=6)

        # Bound Xanadui silk bales (Two-Horns brocade + turquoise/cream silk) seated inside pannier!
        t.add_box([s * 0.82, 1.06, 0.12], [0.11, 0.14, 0.20], rot_z(-s * 0.18), w_p,
                  'brocade_tempest', sub_v=(0.54, 0.96), bevel=0.22)
        t.add_box([s * 0.79, 1.26, 0.10], [0.095, 0.095, 0.18], rot_z(-s * 0.22), w_p,
                  'cargo_garland', sub_v=(0.38, 0.66), bevel=0.24)

        # Corded wooden Lag-Solt cask strapped aft in each pannier!
        cask_base = [s * 0.82, 1.04, -0.46]
        t.add_lathe(cask_base, [0.0, 0.12, 1.0], [0.0, 0.08, 0.20, 0.32, 0.40],
                    [0.105, 0.132, 0.142, 0.132, 0.105], w_p, 'wood_bamboo', sub_v=(0.55, 0.96), n_seg=10)
        for hz in (0.07, 0.33):
            t.add_torus_ring([s * 0.82, 1.04 + 0.12 * hz, -0.46 + hz], [0.0, 0.12, 1.0],
                             0.134, 0.011, w_p, tile='leather', sub_v=(0.64, 0.95), n_maj=10, n_min=5)

    # Dorsal ridge Two-Horns brocade roll + overhanging brass frost-lantern on front-right (-X) bracket!
    t.add_tube([[-0.28, 1.66, -0.10], [0.0, 1.71, -0.10], [0.28, 1.66, -0.10]],
               [[0.085, 0.085], [0.095, 0.095], [0.085, 0.085]],
               lambda _: {'Spine': 1.0}, 'brocade_tempest', sub_v=(0.54, 0.96), n_seg=8)
    w_lan = {'Spine': 0.65, 'Chest': 0.35}
    t.add_tube([[-0.56, 1.24, 0.44], [-0.78, 1.38, 0.64], [-0.84, 1.34, 0.72]],
               [[0.020, 0.020], [0.018, 0.018], [0.014, 0.014]], lambda _: w_lan, 'brass_eye', sub_v=(0.05, 0.48), n_seg=6)
    # Brass frost-lantern hanging from [-0.84, 1.32, 0.72] down to y = 1.02 m
    t.add_torus_ring([-0.84, 1.31, 0.72], [1.0, 0.0, 0.0], 0.032, 0.007, w_lan, tile='brass_eye', sub_v=(0.05, 0.48), n_maj=8, n_min=5)
    t.add_lathe([-0.84, 1.02, 0.72], [0.0, 1.0, 0.0],
                [0.0, 0.04, 0.05, 0.19, 0.21, 0.26, 0.29],
                [0.055, 0.072, 0.062, 0.068, 0.092, 0.038, 0.012],
                w_lan, 'metal_lead_cop', sub_v=(0.54, 0.96), n_seg=6)
    return t.finalize()


def _build_glyptodont_tack_howdah():
    """Slot_Tack_Howdah: Sultanate / House of the Golden Tears gilt-bronze & maroon-brocade expedition
    shell-howdah frame with 8-spoke wheel crest!"""
    t = MeshAcc()
    w_h = {'Spine': 0.92, 'Chest': 0.04, 'Pelvis': 0.04}
    # Wide maroon-and-gold brocade girth bands anchoring the howdah cradle to the carapace
    for z_st in (-0.34, 0.22):
        th_est = math.acos(float(np.clip((z_st + 0.09) / 0.96, -0.95, 0.95)))
        us = np.linspace(-0.96, 0.96, 17)
        prof = [(-0.5, -0.1), (-0.5, 1.0), (0.5, 1.0), (0.5, -0.1), (-0.5, -0.1)]
        P = np.zeros((len(us), len(prof), 3), dtype=np.float64)
        UV = np.zeros((len(us), len(prof), 2), dtype=np.float64)
        Wg = []
        for i, u_lat in enumerate(us):
            p_surf = _glypt_carapace_point(th_est, u_lat * 0.54 * math.pi)
            out_n = normalize([p_surf[0], max(0.25, p_surf[1] - 0.60), 0.0])
            Wg.append([w_h] * len(prof))
            for j, (sw, st) in enumerate(prof):
                P[i, j] = p_surf + np.array([0.0, 0.0, sw * 0.13]) + out_n * (st * 0.022)
                UV[i, j] = map_uv('brocade_tempest', abs(u_lat), sw + 0.5, sub_v=(0.54, 0.96))
        t.add_grid(P, UV, Wg, closed_u=False, flip=True)

    # Contoured carved hardwood & gilt-bronze howdah deck atop the carapace crown (y = 1.56..1.68 m)
    t.add_box([0.0, 1.61, -0.06], [0.42, 0.065, 0.48], np.eye(3), w_h, 'wood_bamboo', sub_v=(0.05, 0.46), bevel=0.14)
    t.add_box([0.0, 1.68, -0.06], [0.44, 0.025, 0.50], np.eye(3), w_h, 'brass_eye', sub_v=(0.05, 0.48), bevel=0.15)
    # Plush maroon-silk expedition seat bolster cushions inside howdah!
    t.add_box([0.0, 1.74, -0.14], [0.34, 0.055, 0.34], np.eye(3), w_h, 'brocade_tempest', sub_v=(0.54, 0.96), bevel=0.35)
    t.add_box([0.0, 1.84, -0.44], [0.34, 0.10, 0.07], np.eye(3), w_h, 'brocade_tempest', sub_v=(0.54, 0.96), bevel=0.35)

    # Low gilt-bronze balustrade rails around left, right, and back of howdah box
    for sx in (-1.0, 1.0):
        t.add_tube([[sx * 0.40, 1.88, -0.50], [sx * 0.40, 1.88, 0.38]], [[0.020, 0.020]] * 2,
                   lambda _: w_h, 'brass_eye', sub_v=(0.05, 0.48), n_seg=6)
    t.add_tube([[-0.40, 1.88, -0.50], [0.40, 1.88, -0.50]], [[0.020, 0.020]] * 2,
               lambda _: w_h, 'brass_eye', sub_v=(0.05, 0.48), n_seg=6)

    # 4 slender turned gilt-bronze canopy posts + domed maroon-and-gold baldachin shell roof!
    for sx in (-1.0, 1.0):
        for sz in (-0.48, 0.38):
            t.add_lathe([sx * 0.39, 1.69, sz], [0.0, 1.0, 0.0],
                        [0.0, 0.18, 0.36, 0.54], [0.026, 0.018, 0.022, 0.026],
                        w_h, 'brass_eye', sub_v=(0.05, 0.48), n_seg=8)
    # Domed canopy roof + spire finial (y = 2.22..2.46 m)
    t.add_box([0.0, 2.25, -0.05], [0.46, 0.045, 0.52], np.eye(3), w_h, 'brocade_tempest', sub_v=(0.54, 0.96), bevel=0.28)
    t.add_lathe([0.0, 2.28, -0.05], [0.0, 1.0, 0.0], [0.0, 0.08, 0.15, 0.22], [0.36, 0.22, 0.06, 0.015],
                w_h, 'brass_eye', sub_v=(0.05, 0.48), n_seg=12, rx_scale=0.88)

    # Front gilt 8-spoked Wheel crest proudly mounted on the howdah brow (z = +0.49 m)!
    wheel_c = np.array([0.0, 1.88, 0.48])
    t.add_torus_ring(wheel_c, [0.0, 0.0, 1.0], 0.145, 0.018, w_h, tile='brass_eye', sub_v=(0.05, 0.48), n_maj=16, n_min=6)
    t.add_torus_ring(wheel_c, [0.0, 0.0, 1.0], 0.036, 0.016, w_h, tile='brass_eye', sub_v=(0.05, 0.48), n_maj=10, n_min=5)
    for k in range(8):
        ang = k * math.pi / 4.0
        p_out = wheel_c + np.array([0.145 * math.cos(ang), 0.145 * math.sin(ang), 0.0])
        t.add_tube([wheel_c, p_out], [[0.011, 0.011], [0.011, 0.011]], lambda _: w_h, 'brass_eye', sub_v=(0.05, 0.48), n_seg=5)
    return t.finalize()


def _build_glyptodont_tack_wildcat_salvage():
    """Slot_Tack_WildcatSalvage: Wildcat Fellgang war-band vulcanized truck-tyre carapace straps,
    riveted highway-sign dorsal water cistern with brass spigot, and twin 7-javelin flank pannier racks!"""
    t = MeshAcc()
    w_sh = {'Spine': 0.88, 'Chest': 0.06, 'Pelvis': 0.06}

    # 1. Three heavy vulcanized truck-tyre tread straps hugging the 1.65 m carapace dome
    for z_st in (-0.38, -0.04, 0.30):
        th_est = math.acos(float(np.clip((z_st + 0.09) / 0.96, -0.95, 0.95)))
        us = np.linspace(-0.98, 0.98, 17)
        prof = [(-0.5, -0.1), (-0.5, 1.0), (0.5, 1.0), (0.5, -0.1), (-0.5, -0.1)]
        P = np.zeros((len(us), len(prof), 3), dtype=np.float64)
        UV = np.zeros((len(us), len(prof), 2), dtype=np.float64)
        Wg = []
        for i, u_lat in enumerate(us):
            p_surf = _glypt_carapace_point(th_est, u_lat * 0.54 * math.pi)
            out_n = normalize([p_surf[0], max(0.25, p_surf[1] - 0.60), (p_surf[2] + 0.09) * 0.25])
            Wg.append([_glypt_shell_weights(p_surf)] * len(prof))
            for j, (sw, st) in enumerate(prof):
                P[i, j] = p_surf + np.array([0.0, 0.0, sw * 0.11]) + out_n * (st * 0.026)
                UV[i, j] = map_uv('wildcat_roadsign', abs(u_lat), sw + 0.5, sub_v=(0.56, 0.98))
        t.add_grid(P, UV, Wg, closed_u=False, flip=True)

    # 2. Dorsal crown riveted yellow/red highway-sign expedition water cistern + iron cradle & rear spigot!
    t.add_box([0.0, 1.63, -0.05], [0.38, 0.045, 0.46], np.eye(3), w_sh, 'metal_lead_cop', sub_v=(0.05, 0.44), bevel=0.12)
    t.add_lathe([0.0, 1.88, -0.44], [0.0, 0.0, 1.0],
                [0.0, 0.06, 0.40, 0.74, 0.80],
                [0.24, 0.28, 0.29, 0.28, 0.24],
                w_sh, 'wildcat_roadsign', sub_v=(0.02, 0.50), n_seg=8, rx_scale=1.14)
    for hz in (-0.30, -0.04, 0.22):
        t.add_torus_ring([0.0, 1.88, hz], [0.0, 0.0, 1.0], 0.305, 0.016, w_sh,
                         tile='wildcat_roadsign', sub_v=(0.56, 0.98), n_maj=12, n_min=5)
    # Top filler screw-cap & rear brass draw-spigot + tin ration mug
    t.add_lathe([0.0, 2.15, -0.04], [0.0, 1.0, 0.0], [0.0, 0.05, 0.08], [0.095, 0.095, 0.070],
                w_sh, 'brass_eye', sub_v=(0.05, 0.48), n_seg=8)
    t.add_tube([[0.0, 1.78, -0.44], [0.0, 1.76, -0.56], [0.0, 1.69, -0.58]],
               [[0.024, 0.024], [0.020, 0.020], [0.016, 0.016]], lambda _: w_sh, 'brass_eye', sub_v=(0.05, 0.48), n_seg=6)

    # 3. Twin flank Wildcat javelin pannier racks + octagonal roadsign shield-plates + 7 heavy war-javelins per side!
    for s in (-1.0, 1.0):
        # Welded salvage-iron & tyre-rubber javelin quiver-trough angled forward-upward along carapace flank
        p_rack = np.array([s * 0.81, 1.08, -0.08])
        r_jav = rot_z(-s * 0.16) @ rot_x(0.38)
        t.add_box(p_rack, [0.10, 0.16, 0.36], r_jav, w_sh, 'wildcat_roadsign', sub_v=(0.56, 0.98), bevel=0.14)
        # Bolted octagonal yellow/red roadsign buckler plate protecting outer pannier flank
        t.add_lathe([s * 0.92, 1.08, -0.08], [s, 0.16, 0.0], [0.0, 0.024], [0.22, 0.20],
                    w_sh, 'wildcat_roadsign', sub_v=(0.02, 0.50), n_seg=8)
        # 7 Racked heavy Fellgang war-javelins (ash shafts + forged bog-iron leaf heads)
        j_dir = normalize([0.0, 0.44, 0.90])
        for k_j in range(7):
            dz_off = (k_j - 3.0) * 0.085
            dx_off = s * (0.025 if (k_j % 2 == 0) else -0.020)
            jb0 = np.array([s * 0.81 + dx_off, 0.94 - 0.18 * dz_off, -0.26 + dz_off * 0.75])
            jb1 = jb0 + j_dir * 1.18
            jb_tip = jb0 + j_dir * 1.40
            t.add_tube([jb0, jb1], [[0.013, 0.013], [0.011, 0.011]], lambda _: w_sh,
                       'halite_javelin', sub_v=(0.55, 0.96), n_seg=6)
            t.add_tube([jb1, jb1 + j_dir * 0.08, jb_tip],
                       [[0.014, 0.014], [0.028, 0.010], [0.004, 0.004]], lambda _: w_sh,
                       'metal_lead_cop', sub_v=(0.05, 0.44), n_seg=6)
    return t.finalize()


def build_pack_glyptodont():
    """Domesticated Xanadui & Twins-Pass Pack-Glyptodont (LORE.md §6.13):
    3.20 m L (z in [-1.65, +1.55]), 1.52 m W, 1.65 m carapace apex, y = 0.000 m clawed feet."""
    jpos = np.zeros((len(BONE_NAMES), 3), dtype=np.float64)
    jpos[BONE_IDX['Pelvis']] = [0.0, 0.74, -0.58]
    jpos[BONE_IDX['Spine']]  = [0.0, 0.90, -0.04]
    jpos[BONE_IDX['Chest']]  = [0.0, 0.74,  0.58]
    jpos[BONE_IDX['Neck1']]  = [0.0, 0.68,  0.80]
    jpos[BONE_IDX['Neck2']]  = [0.0, 0.64,  1.00]
    jpos[BONE_IDX['Head']]   = [0.0, 0.60,  1.18]
    jpos[BONE_IDX['EarL']]   = [0.14, 0.73, 1.15]
    jpos[BONE_IDX['EarR']]   = [-0.14, 0.73, 1.15]
    jpos[BONE_IDX['Tail1']]  = [0.0, 0.62, -0.96]
    jpos[BONE_IDX['Tail2']]  = [0.0, 0.48, -1.28]
    jpos[BONE_IDX['Tail3']]  = [0.0, 0.38, -1.50]
    for s, pre in ((1.0, 'FrontL'), (-1.0, 'FrontR')):
        jpos[BONE_IDX[pre + '_Upper']] = [s * 0.38, 0.56, 0.52]
        jpos[BONE_IDX[pre + '_Lower']] = [s * 0.40, 0.28, 0.54]
        jpos[BONE_IDX[pre + '_Hoof']]  = [s * 0.40, 0.11, 0.57]
    for s, pre in ((1.0, 'BackL'), (-1.0, 'BackR')):
        jpos[BONE_IDX[pre + '_Upper']] = [s * 0.42, 0.60, -0.50]
        jpos[BONE_IDX[pre + '_Lower']] = [s * 0.43, 0.30, -0.55]
        jpos[BONE_IDX[pre + '_Hoof']]  = [s * 0.43, 0.11, -0.51]

    acc = MeshAcc()

    # 1. Great Domed Polygonal Rosette-Osteoderm Mosaic Carapace (thick 5.5 cm double-walled rimmed shell!)
    thetas = np.linspace(0.05 * math.pi, 0.95 * math.pi, 17)
    phis = np.linspace(-0.54 * math.pi, 0.54 * math.pi, 21)
    # Build outer dome + rim turn + inner underside dome so shell has true bony thickness from every view!
    P_out = np.zeros((len(thetas), len(phis), 3), dtype=np.float64)
    P_in = np.zeros((len(thetas), len(phis), 3), dtype=np.float64)
    UV_sh = np.zeros((len(thetas), len(phis), 2), dtype=np.float64)
    Wg_sh = []
    for i, th in enumerate(thetas):
        vv = i / float(len(thetas) - 1)
        row_w = []
        for j, ph in enumerate(phis):
            uu = j / float(len(phis) - 1)
            pt = _glypt_carapace_point(th, ph)
            inw = normalize([pt[0], max(0.25, pt[1] - 0.50), (pt[2] + 0.09) * 0.35])
            P_out[i, j] = pt
            P_in[i, j] = pt - inw * 0.055
            UV_sh[i, j] = map_uv('glypt_shell', uu, vv, sub_v=(0.02, 0.98))
            row_w.append(_glypt_shell_weights(pt))
        Wg_sh.append(row_w)
    # Verify outer normal direction: d_col (-X -> +X), d_row (+Z -> -Z): (+X) x (-Z) = (0, +1, 0)! So flip=False is outward!
    acc.add_grid(P_out, UV_sh, Wg_sh, closed_u=False, flip=False)
    acc.add_grid(P_in, UV_sh, Wg_sh, closed_u=False, flip=True)
    # Stitch all 4 perimeter edges (left skirt, right skirt, front nuchal arch, rear caudal arch) so shell is 100% watertight!
    for edge_out, edge_in, flp in (
        (P_out[:, -1, :], P_in[:, -1, :], False),
        (P_out[:, 0, :],  P_in[:, 0, :],  True),
        (P_out[0, :, :],  P_in[0, :, :],  True),
        (P_out[-1, :, :], P_in[-1, :, :], False),
    ):
        Pe = np.stack([edge_out, edge_in], axis=0)
        UVe = np.zeros((2, len(edge_out), 2), dtype=np.float64)
        Wge = [[_glypt_shell_weights(p) for p in edge_out], [_glypt_shell_weights(p) for p in edge_in]]
        for k in range(len(edge_out)):
            UVe[0, k] = map_uv('glypt_shell', k / max(1.0, float(len(edge_out) - 1)), 0.15)
            UVe[1, k] = map_uv('glypt_shell', k / max(1.0, float(len(edge_out) - 1)), 0.05)
        acc.add_grid(Pe, UVe, Wge, closed_u=False, flip=flp)

    # 2. Continuous Inner Trunk + Smooth Hermite Neck + Blunt Armored Snout reaching exact z = +1.55 m!
    body_knots = [
        [0.0, 0.66, -0.98, 0.24, 0.22],
        [0.0, 0.72, -0.58, 0.50, 0.34],
        [0.0, 0.74,  0.00, 0.56, 0.38],
        [0.0, 0.70,  0.56, 0.46, 0.32],
        [0.0, 0.67,  0.84, 0.28, 0.25],  # Deep inside front nuchal arch -> zero neck gap!
        [0.0, 0.63,  1.06, 0.23, 0.22],
        [0.0, 0.60,  1.24, 0.21, 0.21],  # Broad cranium
        [0.0, 0.52,  1.40, 0.16, 0.16],  # Blunt armored muzzle
        [0.0, 0.46,  1.495, 0.11, 0.11], # Snout tip -> exact z = +1.55 m!
    ]
    sp_b = catmull_rom_chain(body_knots, 20)

    def glypt_body_weights(pt):
        z = float(pt[2])
        if z < -0.30:
            u = float(smoothstep(-0.90, -0.30, z))
            return {'Pelvis': 1.0 - u, 'Spine': u}
        if z < 0.35:
            u = float(smoothstep(-0.30, 0.35, z))
            return {'Spine': 1.0 - u, 'Chest': u}
        if z < 0.68:
            return {'Chest': 1.0}
        if z < 0.92:
            u = float(smoothstep(0.68, 0.92, z))
            return {'Chest': 1.0 - u, 'Neck1': u}
        if z < 1.12:
            u = float(smoothstep(0.92, 1.12, z))
            return {'Neck1': 1.0 - u, 'Neck2': u}
        u = float(smoothstep(1.12, 1.24, z))
        return {'Neck2': 1.0 - u, 'Head': u}

    acc.add_tube(sp_b[:, :3], sp_b[:, 3:5], lambda s: (lambda a, pt: glypt_body_weights(pt)),
                 'glypt_wool_skin', sub_v=(0.04, 0.48), n_seg=14)

    # Armored polygonal cephalic head-shield crowning skull & brow!
    sh_z = np.linspace(1.12, 1.47, 7)
    sh_u = np.linspace(-1.0, 1.0, 9)
    def head_shield_surf(z, u, sz):
        w_h = 0.19 * (1.0 - 0.48 * sz)
        y_b = 0.79 - 0.21 * (sz ** 1.15)
        ang = u * 1.05
        pt = np.array([w_h * math.sin(ang), y_b + 0.045 * math.cos(ang), z])
        return pt, normalize([0.4 * math.sin(ang), 1.0, 0.25])
    acc.add_drape_sheet(sh_z, sh_u, head_shield_surf, 0.025, lambda p: {'Head': 1.0}, 'glypt_shell', sub_v=(0.20, 0.80))

    # Eyes, short armoured ears, and brass halter cheek-rings + draft noseband
    add_eyes_and_ears(acc, (0.175, 0.60, 1.28), 0.024, (0.15, 0.73, 1.15),
                      0.11, (0.038, 0.022), 0.88, 'glypt_wool_skin', (0.08, 0.46))
    acc.add_harness_band(
        lambda a: [0.15 * math.sin(a), 0.51 + 0.15 * math.cos(a), 1.42],
        width=0.032, thick=0.012, weight_fn=lambda a, p: {'Head': 1.0}, tile='leather', sub_v=(0.06, 0.54), n_u=10,
    )
    for s in (-1.0, 1.0):
        acc.add_torus_ring([s * 0.16, 0.52, 1.40], [1.0, 0.0, 0.0], 0.032, 0.008, {'Head': 1.0}, n_maj=8, n_min=5)
    acc.add_torus_ring([0.0, 1.18, 0.78], [0.0, 0.35, 1.0], 0.048, 0.012, {'Spine': 0.75, 'Chest': 0.25}, n_maj=10, n_min=5)

    # 3. Frost-Hardy Woolly Belly Fringe along both flanks for the +4,680 m Twins Col!
    for s_sign in (-1.0, 1.0):
        acc.add_skirt_curtain(
            s_sign, -0.78, 0.68,
            y_top_fn=lambda u, z: 0.56 + 0.04 * math.sin(math.pi * u),
            y_hem_fn=lambda u, z: 0.22 + 0.06 * ((2.0 * u - 1.0) ** 2),
            x_top_fn=lambda u, z: 0.54 + 0.14 * math.sin(math.pi * np.clip(u, 0.0, 1.0)),
            x_flare=0.065,
            weight_fn=lambda u, w, pt: chain_weights(u, ['Pelvis', 'Spine', 'Chest']),
            tile='glypt_wool_skin', sub_v=(0.56, 0.96), nz=11, ny=3,
        )

    # 4. Heavy Concentric Ringed Tail + Osteoderm Tail-Club extending to exact z = -1.65 m!
    t_knots = [
        [0.0, 0.64, -0.92, 0.17, 0.15],
        [0.0, 0.55, -1.12, 0.14, 0.13],
        [0.0, 0.46, -1.32, 0.11, 0.10],
        [0.0, 0.40, -1.48, 0.14, 0.12],  # Heavy osteoderm tail-club!
        [0.0, 0.38, -1.61, 0.09, 0.08],  # Club tip + cap_end -> z = -1.65 m!
    ]
    sp_t = catmull_rom_chain(t_knots, 13)
    def tail_ring_profile(s, a, dx, dy):
        # Stepped armored caudal rings + knobbed tail-club bosses
        ring_wave = 1.0 + 0.13 * math.cos(s * 5.0 * 2.0 * math.pi) * (1.0 - smoothstep(0.68, 0.80, s))
        club_knobs = 1.0 + 0.18 * smoothstep(0.68, 0.80, s) * max(0.0, math.cos(a * 4.0))
        return dx * ring_wave * club_knobs, dy * ring_wave * club_knobs
    acc.add_tube(sp_t[:, :3], sp_t[:, 3:5], lambda s: chain_weights(s, ['Tail1', 'Tail2', 'Tail3']),
                 'glypt_shell', sub_v=(0.15, 0.88), n_seg=10, profile_fn=tail_ring_profile)

    # 5. Four Broad Clawed Elephantine Feet flush on y = 0.000 m!
    for s, pre in ((1.0, 'FrontL'), (-1.0, 'FrontR')):
        acc.add_hoof_tube(
            [jpos[BONE_IDX[pre + '_Upper']], jpos[BONE_IDX[pre + '_Lower']], jpos[BONE_IDX[pre + '_Hoof']]],
            [(0.165, 0.175), (0.125, 0.130), (0.110, 0.115), (0.128, 0.135)],
            foot_len=0.075, cloven=False, weight_top='Chest',
            leg_bones=[pre + '_Upper', pre + '_Lower', pre + '_Hoof'],
            coat_tile='glypt_wool_skin', coat_sub_v=(0.06, 0.48), n_seg=10,
        )
        # 4 heavy blunt digging claws per fore-foot resting at y >= 0.004 m!
        hf_p = jpos[BONE_IDX[pre + '_Hoof']]
        for cl_a in (-0.52, -0.18, 0.18, 0.52):
            cx = hf_p[0] + 0.115 * math.sin(cl_a)
            cz = hf_p[2] + 0.03 + 0.125 * math.cos(cl_a)
            acc.add_tube([[cx, 0.055, cz - 0.02], [cx + 0.01 * math.sin(cl_a), 0.018, cz + 0.065]],
                         [[0.024, 0.022], [0.008, 0.008]], lambda _, b=pre + '_Hoof': {b: 1.0},
                         'horn_hoof', sub_v=(0.08, 0.50), n_seg=6)
    for s, pre in ((1.0, 'BackL'), (-1.0, 'BackR')):
        acc.add_hoof_tube(
            [jpos[BONE_IDX[pre + '_Upper']], jpos[BONE_IDX[pre + '_Lower']], jpos[BONE_IDX[pre + '_Hoof']]],
            [(0.185, 0.195), (0.135, 0.140), (0.118, 0.122), (0.135, 0.142)],
            foot_len=0.075, cloven=False, weight_top='Pelvis',
            leg_bones=[pre + '_Upper', pre + '_Lower', pre + '_Hoof'],
            coat_tile='glypt_wool_skin', coat_sub_v=(0.06, 0.48), n_seg=10,
        )
        hf_p = jpos[BONE_IDX[pre + '_Hoof']]
        for cl_a in (-0.50, -0.17, 0.17, 0.50):
            cx = hf_p[0] + 0.122 * math.sin(cl_a)
            cz = hf_p[2] + 0.03 + 0.130 * math.cos(cl_a)
            acc.add_tube([[cx, 0.055, cz - 0.02], [cx + 0.01 * math.sin(cl_a), 0.018, cz + 0.065]],
                         [[0.025, 0.022], [0.008, 0.008]], lambda _, b=pre + '_Hoof': {b: 1.0},
                         'horn_hoof', sub_v=(0.08, 0.50), n_seg=6)

    return {
        'name': 'pack-glyptodont',
        'jpos': jpos,
        'mesh': acc.finalize(),
        'tack_slots': {
            'Slot_Tack_TwoHorns':       _build_glyptodont_tack_twohorns(),
            'Slot_Tack_Howdah':         _build_glyptodont_tack_howdah(),
            'Slot_Tack_WildcatSalvage': _build_glyptodont_tack_wildcat_salvage(),
        },
        'hitch': [0.0, 1.18, 0.78],
        'graze_angles': (0.24, 0.19, 0.09),
        'stride_half': 0.22,
        'lift_h': 0.085,
        'walk_speed': 0.75,
    }


# ---------------------------------------------------------------------------
# New Wave 2 Species #6: Qiblai Dairy & Erehwon Paddy Water-Buffalo
# ---------------------------------------------------------------------------

def _build_buffalo_tack_dairy(horn_tips):
    """Slot_Tack_Dairy: Gilt-brass horn-tips, saffron/marigold sacred kora neck-garland,
    and twin slung copper sacrament milk-cans (24 Qiblai dairy estates!)."""
    t = MeshAcc()
    # 1. Conical gilt-brass horn-tip finials locked to Head bone!
    for tip_p, tip_dir in horn_tips:
        t.add_lathe(tip_p - tip_dir * 0.11, tip_dir, [0.0, 0.08, 0.14, 0.18],
                    [0.030, 0.022, 0.026, 0.008], {'Head': 1.0}, 'brass_eye', sub_v=(0.05, 0.48), n_seg=8)

    # 2. Lush saffron/marigold sacred kora neck-garland + brass temple bell!
    w_gar = lambda a, p: {'Chest': 0.45, 'Neck1': 0.40, 'Neck2': 0.15}
    us = np.linspace(0.0, 2.0 * math.pi, 19); us[-1] = 0.0
    g_pts = [[0.26 * math.sin(a), 1.02 + 0.30 * math.cos(a), 0.68 - 0.10 * math.cos(a)] for a in us]
    g_rads = [[0.048 * (0.85 + 0.30 * abs(math.sin(a * 6.0))), 0.048 * (0.85 + 0.30 * abs(math.sin(a * 6.0)))] for a in us]
    t.add_tube(g_pts, g_rads, lambda s: (lambda a, pt: w_gar(0.0, pt)),
               'cargo_garland', sub_v=(0.02, 0.32), n_seg=8, cap_start=False, cap_end=False)
    t.add_lathe([0.0, 0.58, 0.78], [0.0, 1.0, 0.0], [0.0, 0.06, 0.11], [0.048, 0.036, 0.016],
                {'Chest': 0.45, 'Neck1': 0.55}, 'brass_eye', sub_v=(0.05, 0.48), n_seg=10)

    # 3. Woven Kullu/Qiblai saddle-strap + twin slung hammered-copper sacrament milk-cans!
    w_can = {'Spine': 0.65, 'Chest': 0.35}
    zs = np.linspace(-0.26, 0.20, 7)
    u_sh = np.linspace(-1.0, 1.0, 11)
    def buf_pad(z, u, sz):
        ang = u * 1.25
        pt = np.array([0.41 * math.sin(ang), 1.02 + 0.35 * math.cos(ang), z])
        return pt, normalize([math.sin(ang), math.cos(ang), 0.0])
    t.add_drape_sheet(zs, u_sh, buf_pad, 0.020, lambda p: w_can, 'textile', sub_v=(0.04, 0.46))
    for s in (-1.0, 1.0):
        cx = s * 0.46
        t.add_lathe([cx, 0.76, -0.03], [s * 0.14, 1.0, 0.0],
                    [0.0, 0.03, 0.24, 0.33, 0.40, 0.44, 0.48],
                    [0.125, 0.145, 0.150, 0.105, 0.115, 0.120, 0.045],
                    w_can, 'metal_lead_cop', sub_v=(0.52, 0.96), n_seg=12)
        t.add_torus_ring([cx + s * 0.06, 1.15, -0.03], [0.0, 0.0, 1.0], 0.118, 0.012, w_can,
                         tile='brass_eye', sub_v=(0.05, 0.48), n_maj=10, n_min=5)
    return t.finalize()


def _build_buffalo_tack_plough():
    """Slot_Tack_Plough: Carved hardwood paddy shoulder-yoke with throat-bow & braided rope traces."""
    t = MeshAcc()
    w_yk = {'Chest': 0.72, 'Neck1': 0.28}
    # Curved carved hardwood cross-yoke beam resting ahead of the 1.42 m shoulder hump (z = +0.58 m)
    yk_pts = catmull_rom_chain([
        [-0.48, 1.32, 0.56],
        [-0.24, 1.43, 0.58],
        [ 0.00, 1.40, 0.59],
        [ 0.24, 1.43, 0.58],
        [ 0.48, 1.32, 0.56],
    ], 11)
    yk_rads = [[0.032, 0.036] if 1 < i < 9 else [0.026, 0.028] for i in range(11)]
    t.add_tube(yk_pts, yk_rads, lambda _: w_yk, 'wood_bamboo', sub_v=(0.05, 0.46), n_seg=8)
    # Curved wooden under-throat bow pins + rope lashing
    bow_pts = catmull_rom_chain([
        [-0.25, 1.44, 0.58],
        [-0.27, 1.02, 0.62],
        [ 0.00, 0.78, 0.65],
        [ 0.27, 1.02, 0.62],
        [ 0.25, 1.44, 0.58],
    ], 11)
    t.add_tube(bow_pts, [[0.018, 0.018]] * 11, lambda _: w_yk, 'wood_bamboo', sub_v=(0.54, 0.96), n_seg=6)
    # Twin braided hemp rope traces sweeping cleanly down both flanks to rear hitch rings!
    for s in (-1.0, 1.0):
        tr_pts = catmull_rom_chain([
            [s * 0.44, 1.32,  0.56],
            [s * 0.43, 1.08,  0.08],
            [s * 0.41, 0.88, -0.45],
            [s * 0.36, 0.74, -0.92],
        ], 9)
        t.add_tube(tr_pts, [[0.016, 0.016]] * 9,
                   lambda u: chain_weights(1.0 - u, ['Pelvis', 'Spine', 'Chest']),
                   'leather', sub_v=(0.64, 0.96), n_seg=6)
        t.add_torus_ring([s * 0.44, 1.32, 0.56], [0.0, 0.0, 1.0], 0.038, 0.010, w_yk, tile='brass_eye', sub_v=(0.05, 0.48), n_maj=8, n_min=5)
    return t.finalize()


def build_water_buffalo():
    """Qiblai Temple-Estate Dairy & Erehwon Paddy Water-Buffalo:
    2.65 m L (z in [-1.25, +1.40]), 1.42 m shoulder height, 1.15 m crescent ribbed horn span."""
    jpos = np.zeros((len(BONE_NAMES), 3), dtype=np.float64)
    jpos[BONE_IDX['Pelvis']] = [0.0, 1.02, -0.66]
    jpos[BONE_IDX['Spine']]  = [0.0, 1.05, -0.08]
    jpos[BONE_IDX['Chest']]  = [0.0, 1.04,  0.46]
    jpos[BONE_IDX['Neck1']]  = [0.0, 0.98,  0.64]
    jpos[BONE_IDX['Neck2']]  = [0.0, 0.98,  0.86]
    jpos[BONE_IDX['Head']]   = [0.0, 0.98,  1.04]
    jpos[BONE_IDX['EarL']]   = [0.15, 0.99, 1.02]
    jpos[BONE_IDX['EarR']]   = [-0.15, 0.99, 1.02]
    jpos[BONE_IDX['Tail1']]  = [0.0, 1.06, -1.04]
    jpos[BONE_IDX['Tail2']]  = [0.0, 0.80, -1.16]
    jpos[BONE_IDX['Tail3']]  = [0.0, 0.52, -1.19]
    for s, pre in ((1.0, 'FrontL'), (-1.0, 'FrontR')):
        jpos[BONE_IDX[pre + '_Upper']] = [s * 0.22, 0.84, 0.48]
        jpos[BONE_IDX[pre + '_Lower']] = [s * 0.21, 0.43, 0.46]
        jpos[BONE_IDX[pre + '_Hoof']]  = [s * 0.21, 0.14, 0.49]
    for s, pre in ((1.0, 'BackL'), (-1.0, 'BackR')):
        jpos[BONE_IDX[pre + '_Upper']] = [s * 0.23, 0.88, -0.64]
        jpos[BONE_IDX[pre + '_Lower']] = [s * 0.22, 0.45, -0.74]
        jpos[BONE_IDX[pre + '_Hoof']]  = [s * 0.22, 0.14, -0.68]

    acc = MeshAcc()
    # Heavy barrel-chested river buffalo silhouette: shoulders peaking at exact y = 1.42 m, total L = 2.65 m (-1.24 .. +1.41)
    knots = [
        [0.0, 1.02, -1.06, 0.17, 0.18],
        [0.0, 1.04, -0.78, 0.34, 0.31],  # Broad sloping croup
        [0.0, 1.02, -0.34, 0.41, 0.36],  # Deep paddy-barrel belly
        [0.0, 1.03,  0.14, 0.40, 0.36],
        [0.0, 1.06,  0.46, 0.35, 0.31],  # +0.05 dorsal shoulder ridge -> 1.06 + 0.31 + 0.05 = 1.420 m!
        [0.0, 1.01,  0.70, 0.26, 0.27],
        [0.0, 0.99,  0.90, 0.20, 0.22],
        [0.0, 1.00,  1.06, 0.18, 0.18],  # Broad flat buffalo forehead
        [0.0, 0.90,  1.22, 0.14, 0.14],
        [0.0, 0.82,  1.36, 0.115, 0.10], # Wide wet slate muzzle (cap_end -> z = +1.405 m!)
    ]
    sp = catmull_rom_chain(knots, 22)

    def buf_profile(s, a, dx, dy):
        ca = math.cos(a)
        sh_env = math.exp(-(((s - 0.44) / 0.12) ** 2))
        if ca > 0.0:
            dy += 0.052 * sh_env * (ca ** 1.6)
        return dx, dy

    body_bones = ['Pelvis', 'Spine', 'Chest', 'Neck1', 'Neck2', 'Head', 'Head']
    acc.add_tube(sp[:, :3], sp[:, 3:5], lambda s: chain_weights(s, body_bones),
                 'buffalo_hide', sub_v=(0.04, 0.68), n_seg=16, profile_fn=buf_profile)

    # Pendulous throat & brisket dewlap fold under neck
    for s_sign in (-1.0, 1.0):
        acc.add_skirt_curtain(
            s_sign, 0.50, 1.14,
            y_top_fn=lambda u, z: 0.86 - 0.02 * u,
            y_hem_fn=lambda u, z: 0.58 + 0.12 * ((2.0 * u - 0.9) ** 2),
            x_top_fn=lambda u, z: 0.065 * (1.0 - 0.3 * u),
            x_flare=0.018,
            weight_fn=lambda u, w, pt: chain_weights(u, ['Chest', 'Neck1', 'Neck2', 'Head']),
            tile='buffalo_hide', sub_v=(0.66, 0.84), nz=7, ny=3,
        )

    # Signature wide sweeping crescent ribbed horns (exact 1.15 m span: x reaches +/-0.575 m!)
    horn_tips = []
    for s in (-1.0, 1.0):
        h_pts = catmull_rom_chain([
            [s * 0.12, 1.07, 1.04],
            [s * 0.34, 1.05, 0.96],
            [s * 0.530, 1.09, 0.82],
            [s * 0.515, 1.21, 0.68],
            [s * 0.40, 1.34, 0.62],
        ], 11)
        h_rads = [[0.062 * (1.0 - 0.78 * (i / 10.0)), 0.046 * (1.0 - 0.78 * (i / 10.0))] for i in range(11)]
        def horn_ribs(u_s, a, dx, dy):
            rib = 1.0 + 0.09 * math.sin(u_s * 14.0 * 2.0 * math.pi) * (1.0 - u_s * 0.7)
            return dx * rib, dy * rib
        acc.add_tube(h_pts, h_rads, lambda _: {'Head': 1.0}, 'horn_hoof', sub_v=(0.18, 0.54),
                     n_seg=8, cap_start=False, cap_end=True, profile_fn=horn_ribs)
        horn_tips.append((h_pts[-1], normalize(h_pts[-1] - h_pts[-2])))

    # Horizontal cupped ears below horns + dark glossy eyes + brass septum nose-ring
    add_eyes_and_ears(acc, (0.145, 0.98, 1.14), 0.023, (0.15, 0.98, 1.01),
                      0.17, (0.044, 0.022), 1.38, 'buffalo_hide', (0.12, 0.62))
    acc.add_torus_ring([0.0, 0.79, 1.40], [0.0, 0.25, 1.0], 0.040, 0.0085, {'Head': 1.0}, n_maj=10, n_min=5)

    # Tufted switch tail extending to z = -1.24 m (giving exact 2.65 m total nose-to-tail length!)
    t_pts = catmull_rom_chain([
        [0.0, 1.06, -1.04, 0.036, 0.036],
        [0.0, 0.88, -1.16, 0.028, 0.028],
        [0.0, 0.66, -1.21, 0.025, 0.025],
        [0.0, 0.48, -1.20, 0.056, 0.052],
        [0.0, 0.35, -1.18, 0.016, 0.016],
    ], 9)
    acc.add_tube(t_pts[:, :3], t_pts[:, 3:5], lambda s: chain_weights(s, ['Tail1', 'Tail2', 'Tail3']),
                 'buffalo_hide', sub_v=(0.84, 0.98), n_seg=8)

    # 4 sturdy splayed cloven paddy hooves flat on y = 0.000 m
    for s, pre in ((1.0, 'FrontL'), (-1.0, 'FrontR')):
        acc.add_hoof_tube(
            [jpos[BONE_IDX[pre + '_Upper']], jpos[BONE_IDX[pre + '_Lower']], jpos[BONE_IDX[pre + '_Hoof']]],
            [(0.130, 0.150), (0.070, 0.076), (0.058, 0.062), (0.074, 0.082)],
            foot_len=0.065, cloven=True, weight_top='Chest',
            leg_bones=[pre + '_Upper', pre + '_Lower', pre + '_Hoof'],
            coat_tile='buffalo_hide', coat_sub_v=(0.10, 0.62), n_seg=8,
        )
    for s, pre in ((1.0, 'BackL'), (-1.0, 'BackR')):
        acc.add_hoof_tube(
            [jpos[BONE_IDX[pre + '_Upper']], jpos[BONE_IDX[pre + '_Lower']], jpos[BONE_IDX[pre + '_Hoof']]],
            [(0.150, 0.180), (0.074, 0.086), (0.058, 0.064), (0.074, 0.082)],
            foot_len=0.065, cloven=True, weight_top='Pelvis',
            leg_bones=[pre + '_Upper', pre + '_Lower', pre + '_Hoof'],
            coat_tile='buffalo_hide', coat_sub_v=(0.10, 0.62), n_seg=8,
        )

    # Simple braided hemp halter collar + HitchSocket ring at y = 1.36 m
    acc.add_harness_band(
        lambda a: [0.34 * math.sin(a), 1.02 + 0.32 * math.cos(a), 0.50],
        width=0.070, thick=0.020, weight_fn=lambda a, p: {'Chest': 0.75, 'Neck1': 0.25},
        tile='leather', sub_v=(0.64, 0.96), n_u=14,
    )
    acc.add_torus_ring([0.0, 1.36, 0.48], [0.0, 0.0, 1.0], 0.040, 0.009, {'Chest': 0.75, 'Neck1': 0.25}, n_maj=10, n_min=5)

    return {
        'name': 'water-buffalo',
        'jpos': jpos,
        'mesh': acc.finalize(),
        'tack_slots': {
            'Slot_Tack_Dairy':  _build_buffalo_tack_dairy(horn_tips),
            'Slot_Tack_Plough': _build_buffalo_tack_plough(),
        },
        'hitch': [0.0, 1.36, 0.48],
        'graze_angles': (0.58, 0.42, 0.10),
        'stride_half': 0.29,
        'lift_h': 0.11,
        'walk_speed': 1.05,
    }


# ---------------------------------------------------------------------------
# New Wave 2 Species #7: Order of the Violet Storm / Tempest Cavalry Warhorse
# ---------------------------------------------------------------------------

def _horse_spatial_weights(pt, s_hint=0.5):
    """Smooth Hermite 3D spatial blend field across Pelvis -> Spine -> Chest -> Neck1 -> Neck2 -> Head
    so idle_graze AND trot have zero neck gap or crease!"""
    z, y = float(pt[2]), float(pt[1])
    if z < -0.32:
        u = float(smoothstep(-0.88, -0.32, z))
        return {'Pelvis': 1.0 - u, 'Spine': u}
    if z < 0.20:
        u = float(smoothstep(-0.32, 0.20, z))
        return {'Spine': 1.0 - u, 'Chest': u}
    if z < 0.46:
        return {'Chest': 1.0}
    if z < 0.72 and s_hint < 0.70:
        u = float(smoothstep(0.46, 0.72, z))
        if y > 1.44 and z < 0.62:
            u *= float(smoothstep(1.58, 1.36, y))
        return {'Chest': 1.0 - u, 'Neck1': u}
    if y < 1.72 and z < 0.96 and s_hint < 0.82:
        u2 = float(smoothstep(0.68, 0.88, z)) * 0.5 + float(smoothstep(1.32, 1.68, y)) * 0.5
        return {'Neck1': 1.0 - float(np.clip(u2, 0.0, 1.0)), 'Neck2': float(np.clip(u2, 0.0, 1.0))}
    uh = float(smoothstep(1.68, 1.80, y) if z < 0.98 else 1.0)
    return {'Neck2': 1.0 - uh, 'Head': uh}


def _build_horse_tack_tempest():
    """Slot_Tack_Tempest: Order of the Violet Storm quilted violet-and-gold silk shabrack saddlecloth,
    high-cantled Tibetan/Persian cavalry saddle, tooled leather composite bow-case (gorytos) on left (+X) flank,
    and feathered arrow quiver on right (-X) flank!"""
    t = MeshAcc()
    w_sad = lambda p: _horse_spatial_weights(p, 0.35)

    # 1. Quilted Violet-and-Gold Silk Shabrack Saddlecloth (z = -0.52 .. +0.34)
    zs = np.linspace(-0.52, 0.34, 11)
    us = np.linspace(-1.0, 1.0, 13)
    def shabrack_surf(z, u, sz):
        # Swept back pointed cavalry shabrack corners!
        sweep_z = z - 0.10 * (abs(u) ** 1.8) * (1.0 - sz)
        ang = u * 1.42
        rx = 0.295 + 0.025 * math.sin(math.pi * sz)
        ry = 0.315
        pt = np.array([rx * math.sin(ang), 1.24 + ry * math.cos(ang), sweep_z])
        return pt, normalize([math.sin(ang), math.cos(ang), 0.0])
    t.add_drape_sheet(zs, us, shabrack_surf, 0.018, w_sad, 'brocade_tempest', sub_v=(0.02, 0.48))

    # 2. High-Cantled Tibetan/Persian Cavalry Saddle (tooled leather seat + gilt-trimmed pommel & cantle arches!)
    w_seat = {'Spine': 0.72, 'Chest': 0.28}
    t.add_box([0.0, 1.56, -0.06], [0.17, 0.038, 0.23], np.eye(3), w_seat, 'leather', sub_v=(0.06, 0.54), bevel=0.30)
    # High forward pommel arch (z = +0.16) & swept rear cantle arch (z = -0.27) with gilt-bronze binding
    for z_a, tilt_x, h_a in ((0.16, -0.22, 0.13), (-0.27, 0.34, 0.14)):
        arch_pts = catmull_rom_chain([
            [-0.16, 1.53, z_a],
            [-0.10, 1.56 + h_a * 0.85, z_a - tilt_x * 0.12],
            [ 0.00, 1.56 + h_a,        z_a - tilt_x * 0.16],
            [ 0.10, 1.56 + h_a * 0.85, z_a - tilt_x * 0.12],
            [ 0.16, 1.53, z_a],
        ], 9)
        t.add_tube(arch_pts, [[0.028, 0.034]] * 9, lambda _: w_seat, 'wood_bamboo', sub_v=(0.05, 0.46), n_seg=8)
        t.add_tube(arch_pts + np.array([0.0, 0.016, 0.0]), [[0.014, 0.016]] * 9,
                   lambda _: w_seat, 'brass_eye', sub_v=(0.05, 0.48), n_seg=6)

    # Stirrup leathers + cast brass cavalry stirrup irons on both flanks!
    for s in (-1.0, 1.0):
        t.add_tube([[s * 0.26, 1.48, -0.02], [s * 0.31, 1.00, -0.02]],
                   [[0.016, 0.008], [0.014, 0.007]], lambda _: w_seat, 'leather', sub_v=(0.06, 0.54), n_seg=6)
        t.add_torus_ring([s * 0.31, 0.95, -0.02], [0.0, 0.0, 1.0], 0.052, 0.010, w_seat,
                         tile='brass_eye', sub_v=(0.05, 0.48), n_maj=10, n_min=5)

    # Cavalry breastplate & crupper straps with gilt Tempest medallions + bridle browband & reins!
    bp_pts = catmull_rom_chain([
        [-0.24, 1.42, 0.18], [-0.24, 1.24, 0.54], [0.0, 1.18, 0.64], [0.24, 1.24, 0.54], [0.24, 1.42, 0.18],
    ], 9)
    t.add_tube(bp_pts, [[0.022, 0.012]] * 9, lambda _: {'Chest': 0.85, 'Spine': 0.15}, 'leather', sub_v=(0.06, 0.54), n_seg=6)
    t.add_lathe([0.0, 1.18, 0.64], [0.0, 0.0, 1.0], [0.0, 0.018], [0.048, 0.020],
                {'Chest': 0.9, 'Neck1': 0.1}, 'brass_eye', sub_v=(0.05, 0.48), n_seg=8)

    # Violet-and-gold bridle browband, noseband, cheek-bits & looped reins
    t.add_harness_band(
        lambda a: [0.088 * math.sin(a), 1.78 + 0.095 * math.cos(a), 1.04],
        width=0.026, thick=0.009, weight_fn=lambda a, p: {'Head': 1.0}, tile='brocade_tempest', sub_v=(0.04, 0.46), n_u=10,
    )
    for s in (-1.0, 1.0):
        t.add_torus_ring([s * 0.072, 1.56, 1.26], [1.0, 0.0, 0.0], 0.028, 0.007, {'Head': 1.0}, n_maj=8, n_min=5)
        rein_pts = catmull_rom_chain([
            [s * 0.078, 1.55, 1.25],
            [s * 0.165, 1.48, 0.86],
            [s * 0.145, 1.55, 0.48],
            [0.0,       1.64, 0.18],
        ], 11)
        t.add_tube(rein_pts, [[0.009, 0.009]] * 11,
                   lambda u: (lambda a, pt: _horse_spatial_weights(pt, 0.92 - 0.54 * u)),
                   'leather', sub_v=(0.06, 0.54), n_seg=5)

    # 3. Left Flank (+X): Tooled Leather Composite Bow-Case (gorytos) + Recurve Horn Bow Tip!
    w_gor = {'Spine': 0.68, 'Pelvis': 0.32}
    gor_pts = catmull_rom_chain([
        [0.31, 1.08,  0.04],
        [0.33, 1.20, -0.14],
        [0.32, 1.34, -0.34],
        [0.30, 1.46, -0.48],
    ], 9)
    gor_rads = [[0.025, 0.055], [0.032, 0.095], [0.035, 0.115], [0.036, 0.120], [0.036, 0.115],
                [0.034, 0.105], [0.032, 0.095], [0.030, 0.085], [0.028, 0.075]]
    t.add_tube(gor_pts, gor_rads, lambda _: w_gor, 'leather', sub_v=(0.06, 0.54), n_seg=8)
    # Gilt throat trim on gorytos + curved composite horn-bow siyah peeking out!
    t.add_torus_ring([0.30, 1.45, -0.47], [0.1, 0.65, -0.75], 0.068, 0.010, w_gor, tile='brass_eye', sub_v=(0.05, 0.48), n_maj=10, n_min=5)
    bow_tip = catmull_rom_chain([
        [0.31, 1.38, -0.38], [0.31, 1.52, -0.54], [0.30, 1.64, -0.60], [0.29, 1.71, -0.55],
    ], 7)
    t.add_tube(bow_tip, [[0.016, 0.022], [0.015, 0.020], [0.014, 0.018], [0.012, 0.016],
                         [0.011, 0.014], [0.009, 0.011], [0.006, 0.007]],
               lambda _: w_gor, 'horn_hoof', sub_v=(0.06, 0.50), n_seg=6)

    # 4. Right Flank (-X): Tooled Leather & Brass Arrow Quiver + 6 Feathered Arrows!
    qv_base = np.array([-0.31, 1.06, 0.02])
    qv_dir = normalize([-0.04, 0.58, -0.81])
    t.add_lathe(qv_base, qv_dir, [0.0, 0.22, 0.44, 0.48], [0.052, 0.058, 0.070, 0.074],
                w_gor, 'leather', sub_v=(0.06, 0.54), n_seg=10, rx_scale=0.68)
    t.add_torus_ring(qv_base + qv_dir * 0.47, qv_dir, 0.064, 0.009, w_gor, tile='brass_eye', sub_v=(0.05, 0.48), n_maj=10, n_min=5)
    # 6 arrows protruding from quiver mouth with crisp pale fletching vanes!
    u_ax = np.array([1.0, 0.0, 0.0])
    v_ax = normalize(np.cross(qv_dir, u_ax))
    for k in range(6):
        ang = k * 2.0 * math.pi / 6.0
        off = 0.028 * (0.7 * math.cos(ang) * u_ax + math.sin(ang) * v_ax)
        p_a0 = qv_base + qv_dir * 0.40 + off
        p_a1 = qv_base + qv_dir * 0.66 + off * 1.18
        t.add_tube([p_a0, p_a1], [[0.005, 0.005], [0.005, 0.005]], lambda _: w_gor, 'wood_bamboo', sub_v=(0.54, 0.94), n_seg=5)
        p_f0 = qv_base + qv_dir * 0.55 + off * 1.12
        t.add_tube([p_f0, p_a1], [[0.015, 0.006], [0.012, 0.005]], lambda _: w_gor, 'cargo_garland', sub_v=(0.38, 0.52), n_seg=5)
    return t.finalize()


def build_horse():
    """Order of the Violet Storm / Tempest Cavalry & Pher Fair Warhorse:
    2.45 m L (z in [-1.12, +1.33]), 1.58 m withers height, smooth Hermite neck + Slot_Tack_Tempest."""
    jpos = np.zeros((len(BONE_NAMES), 3), dtype=np.float64)
    jpos[BONE_IDX['Pelvis']] = [0.0, 1.24, -0.58]
    jpos[BONE_IDX['Spine']]  = [0.0, 1.23, -0.04]
    jpos[BONE_IDX['Chest']]  = [0.0, 1.21,  0.42]
    jpos[BONE_IDX['Neck1']]  = [0.0, 1.14,  0.52]  # Deep brisket ball-pivot -> zero neck crease!
    jpos[BONE_IDX['Neck2']]  = [0.0, 1.48,  0.72]
    jpos[BONE_IDX['Head']]   = [0.0, 1.78,  0.90]
    jpos[BONE_IDX['EarL']]   = [0.072, 1.90, 0.89]
    jpos[BONE_IDX['EarR']]   = [-0.072, 1.90, 0.89]
    jpos[BONE_IDX['Tail1']]  = [0.0, 1.32, -0.86]
    jpos[BONE_IDX['Tail2']]  = [0.0, 1.04, -1.00]
    jpos[BONE_IDX['Tail3']]  = [0.0, 0.68, -1.04]
    for s, pre in ((1.0, 'FrontL'), (-1.0, 'FrontR')):
        jpos[BONE_IDX[pre + '_Upper']] = [s * 0.175, 1.04, 0.46]
        jpos[BONE_IDX[pre + '_Lower']] = [s * 0.165, 0.54, 0.45]
        jpos[BONE_IDX[pre + '_Hoof']]  = [s * 0.165, 0.16, 0.47]
    for s, pre in ((1.0, 'BackL'), (-1.0, 'BackR')):
        jpos[BONE_IDX[pre + '_Upper']] = [s * 0.185, 1.08, -0.56]
        jpos[BONE_IDX[pre + '_Lower']] = [s * 0.175, 0.56, -0.68]
        jpos[BONE_IDX[pre + '_Hoof']]  = [s * 0.175, 0.16, -0.61]

    acc = MeshAcc()
    # Athletic highland charger silhouette: withers at exact y = 1.58 m (z = +0.44), muzzle to +1.33 m!
    knots = [
        [0.0, 1.25, -0.88, 0.14, 0.16],
        [0.0, 1.27, -0.66, 0.27, 0.28],  # Powerful muscular croup (1.55 m)
        [0.0, 1.23, -0.24, 0.29, 0.29],  # Athletic ribcage barrel
        [0.0, 1.22,  0.18, 0.28, 0.31],  # Deep heart girth
        [0.0, 1.27,  0.44, 0.23, 0.31],  # Withers: 1.27 + 0.31 = 1.580 m!
        [0.0, 1.42,  0.62, 0.16, 0.24],  # Arched muscular charger neck base
        [0.0, 1.66,  0.79, 0.12, 0.17],  # Cresty mid/upper neck
        [0.0, 1.81,  0.90, 0.115, 0.135],# Poll / brow
        [0.0, 1.70,  1.06, 0.098, 0.115],# Chiseled cheek / dish
        [0.0, 1.58,  1.20, 0.072, 0.082],# Bridge of nose
        [0.0, 1.50,  1.30, 0.062, 0.068],# Flared nostrils / muzzle (+0.03 cap -> +1.33 m!)
    ]
    sp = catmull_rom_chain(knots, 24)

    def horse_v(s, a, pt):
        muz = float(smoothstep(0.84, 0.93, s))
        return (0.12 + 0.44 * s) * (1.0 - muz) + 0.72 * muz

    acc.add_tube(
        sp[:, :3], sp[:, 3:5],
        lambda s: (lambda a, pt, sh=s: _horse_spatial_weights(pt, sh)),
        'horse_coat', sub_v=(0.02, 0.96), n_seg=16, v_fn=horse_v,
    )

    # Proud sculpted Tang/Tibetan warhorse silk mane crest + forelock sharing exact spatial neck weights!
    mane_pts = catmull_rom_chain([
        [0.010, 1.54, 0.40, 0.030, 0.065],
        [0.016, 1.68, 0.59, 0.038, 0.088],
        [0.016, 1.85, 0.77, 0.035, 0.082],
        [0.010, 1.93, 0.89, 0.026, 0.055],
        [0.000, 1.86, 1.00, 0.020, 0.032],
    ], 16)
    acc.add_tube(
        mane_pts[:, :3], mane_pts[:, 3:5],
        lambda s: (lambda a, pt, sh=0.42 + 0.42 * s: _horse_spatial_weights(pt, sh)),
        'horse_coat', sub_v=(0.86, 0.98), n_seg=8,
    )

    # Alert pricked horse ears (0.15 m — distinctly shorter & trimmer than mule/donkey!) + expressive dark eyes
    add_eyes_and_ears(acc, (0.098, 1.74, 1.01), 0.022, (0.072, 1.89, 0.89),
                      0.15, (0.030, 0.018), 0.20, 'horse_coat', (0.12, 0.55))

    # Full flowing cascading silk warhorse tail extending to z = -1.12 m (exact 2.45 m total length!)
    t_pts = catmull_rom_chain([
        [0.0, 1.32, -0.86, 0.045, 0.045],
        [0.0, 1.16, -0.96, 0.078, 0.072],
        [0.0, 0.88, -1.03, 0.090, 0.082],
        [0.0, 0.60, -1.04, 0.076, 0.068],
        [0.0, 0.38, -1.02, 0.024, 0.024],
    ], 10)
    acc.add_tube(t_pts[:, :3], t_pts[:, 3:5], lambda s: chain_weights(s, ['Tail1', 'Tail2', 'Tail3']),
                 'horse_coat', sub_v=(0.84, 0.98), n_seg=8)

    # 4 long clean-sculpted warhorse limbs with dark stockings & solid hooves flat on y = 0.000 m!
    for s, pre in ((1.0, 'FrontL'), (-1.0, 'FrontR')):
        acc.add_hoof_tube(
            [jpos[BONE_IDX[pre + '_Upper']], jpos[BONE_IDX[pre + '_Lower']], jpos[BONE_IDX[pre + '_Hoof']]],
            [(0.110, 0.135), (0.054, 0.062), (0.044, 0.048), (0.054, 0.060)],
            foot_len=0.056, cloven=False, weight_top='Chest',
            leg_bones=[pre + '_Upper', pre + '_Lower', pre + '_Hoof'],
            coat_tile='horse_coat', coat_sub_v=(0.25, 0.92), n_seg=8,
        )
    for s, pre in ((1.0, 'BackL'), (-1.0, 'BackR')):
        acc.add_hoof_tube(
            [jpos[BONE_IDX[pre + '_Upper']], jpos[BONE_IDX[pre + '_Lower']], jpos[BONE_IDX[pre + '_Hoof']]],
            [(0.135, 0.168), (0.058, 0.070), (0.044, 0.050), (0.054, 0.060)],
            foot_len=0.056, cloven=False, weight_top='Pelvis',
            leg_bones=[pre + '_Upper', pre + '_Lower', pre + '_Hoof'],
            coat_tile='horse_coat', coat_sub_v=(0.25, 0.92), n_seg=8,
        )

    # Base leather halter noseband + withers HitchSocket ring at y = 1.48 m
    acc.add_harness_band(
        lambda a: [0.068 * math.sin(a), 1.56 + 0.074 * math.cos(a), 1.22],
        width=0.024, thick=0.008, weight_fn=lambda a, p: {'Head': 1.0}, tile='leather', sub_v=(0.06, 0.54), n_u=10,
    )
    acc.add_torus_ring([0.0, 1.48, 0.48], [0.0, 0.25, 1.0], 0.036, 0.008, {'Chest': 0.8, 'Neck1': 0.2}, n_maj=10, n_min=5)

    return {
        'name': 'horse',
        'jpos': jpos,
        'mesh': acc.finalize(),
        'tack_slots': {
            'Slot_Tack_Tempest':        _build_horse_tack_tempest(),
            'Slot_Tack_TravellerVardo': _build_equid_tack_traveller_vardo(is_horse=True),
            'Slot_Tack_FellDrover':     _build_equid_tack_fell_drover(is_horse=True),
        },
        'hitch': [0.0, 1.48, 0.48],
        'graze_angles': (1.36, 0.76, -0.22),
        'stride_half': 0.34,
        'lift_h': 0.14,
        'walk_speed': 1.35,
    }


# ---------------------------------------------------------------------------
# Analytical Quadruped IK & Seamless Animation Synthesis (walk, idle_graze, trot)
# ---------------------------------------------------------------------------

def solve_leg_sagittal(p_hip_rest, p_mid_rest, p_hoof_rest, hip_world, hoof_target, is_front, foot_pitch=0.0):
    """Exact 2-bone sagittal (YZ) quadruped IK from rest joint positions."""
    v1_0 = p_mid_rest[1:] - p_hip_rest[1:]
    v2_0 = p_hoof_rest[1:] - p_mid_rest[1:]
    L1 = float(np.linalg.norm(v1_0))
    L2 = float(np.linalg.norm(v2_0))
    ang1_rest = math.atan2(v1_0[1], -v1_0[0])
    ang2_rest = math.atan2(v2_0[1], -v2_0[0])

    d = hoof_target[1:] - hip_world[1:]
    dist = float(np.linalg.norm(d))
    max_reach = 0.996 * (L1 + L2)
    min_reach = abs(L1 - L2) + 0.02
    dist_c = float(np.clip(dist, min_reach, max_reach))

    base_ang = math.atan2(d[1], -d[0])
    cos_a = float(np.clip((L1 * L1 + dist_c * dist_c - L2 * L2) / (2.0 * L1 * dist_c), -1.0, 1.0))
    alpha = math.acos(cos_a)

    sign = 1.0 if is_front else -1.0
    ang1 = base_ang + sign * alpha

    mid_yz = hip_world[1:] + L1 * np.array([-math.cos(ang1), math.sin(ang1)])
    target_yz = hip_world[1:] + (d / max(dist, 1e-9)) * dist_c
    v2 = target_yz - mid_yz
    ang2 = math.atan2(v2[1], -v2[0])

    th1_world = -(ang1 - ang1_rest)
    th2_world = -(ang2 - ang2_rest)
    th_local_1 = th1_world
    th_local_2 = th2_world - th1_world
    th_local_3 = foot_pitch - th2_world
    return rot_x(th_local_1), rot_x(th_local_2), rot_x(th_local_3)


def make_walk_clip(species_list):
    """1.10 s seamless 4-beat lateral walk cycle."""
    dur = 1.10
    n_frames = 34
    times = np.linspace(0.0, dur, n_frames)
    duty = 0.62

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
        is_glypt = (sp['name'] == 'pack-glyptodont')
        rots = {nm: [] for nm in BONE_NAMES}
        pelvis_tr = []

        for t in times:
            u_cyc = (t / dur) % 1.0
            ang2 = 2.0 * math.pi * (2.0 * u_cyc)
            ang1 = 2.0 * math.pi * u_cyc

            bob_y = (0.010 if is_glypt else 0.014) * math.cos(ang2)
            sway_x = (0.016 if is_glypt else 0.010) * math.sin(ang1)
            p_pos = jpos[0] + np.array([sway_x, bob_y, 0.0])
            pelvis_tr.append(p_pos)

            R_world = {}
            R_local = {}
            P_world = {0: p_pos}

            R_local['Pelvis'] = rot_z(0.022 * math.sin(ang1)) @ rot_x(0.014 * math.sin(ang2))
            R_local['Spine']  = rot_y((-0.010 if is_glypt else -0.020) * math.sin(ang1)) @ rot_x(-0.010 * math.sin(ang2))
            R_local['Chest']  = rot_z(-0.022 * math.sin(ang1)) @ rot_x(0.010 * math.cos(ang2))

            hbob = (0.028 if is_glypt else 0.045) * math.sin(ang2 - 0.6)
            R_local['Neck1']  = rot_x(hbob * 0.55) @ rot_y(0.018 * math.cos(ang1))
            R_local['Neck2']  = rot_x(hbob * 0.35)
            R_local['Head']   = rot_x(-hbob * 0.45)
            R_local['EarL']   = rot_z(0.05 * math.sin(ang2 + 0.4))
            R_local['EarR']   = rot_z(-0.05 * math.sin(ang2 + 0.9))

            # Heavy pendulum sway for glyptodont tail-club around Y & Z; S-wave for hair tails
            if is_glypt:
                R_local['Tail1'] = rot_y(0.12 * math.sin(ang1)) @ rot_x(0.03 * math.cos(ang2))
                R_local['Tail2'] = rot_y(0.15 * math.sin(ang1 - 0.7))
                R_local['Tail3'] = rot_y(0.10 * math.sin(ang1 - 1.2))
            else:
                R_local['Tail1'] = rot_z(0.11 * math.sin(ang1)) @ rot_x(0.06 + 0.04 * math.cos(ang2))
                R_local['Tail2'] = rot_z(0.14 * math.sin(ang1 - 0.8))
                R_local['Tail3'] = rot_z(0.16 * math.sin(ang1 - 1.5))

            for bi in range(11):
                nm = BONE_NAMES[bi]
                pa = BONE_PARENTS[bi]
                R_world[bi] = R_local[nm] if pa < 0 else (R_world[pa] @ R_local[nm])
                if bi > 0:
                    P_world[bi] = P_world[pa] + R_world[pa] @ (jpos[bi] - jpos[pa])

            for pre, (ph0, is_front) in leg_phases.items():
                ph = (u_cyc + ph0) % 1.0
                b_up = BONE_IDX[pre + '_Upper']
                b_lo = BONE_IDX[pre + '_Lower']
                b_hf = BONE_IDX[pre + '_Hoof']
                pa = BONE_PARENTS[b_up]
                hip_w = P_world[pa] + R_world[pa] @ (jpos[b_up] - jpos[pa])
                hoof_rest = jpos[b_hf]

                if ph < duty:
                    s_st = ph / duty
                    dz = sh * (1.0 - 2.0 * s_st)
                    dy = 0.0
                    foot_pitch = 0.0
                else:
                    s_sw = (ph - duty) / (1.0 - duty)
                    dz = -sh + 2.0 * sh * smoothstep(0.0, 1.0, s_sw)
                    dy = lh * (math.sin(math.pi * s_sw) ** 1.15)
                    foot_pitch = (0.18 if is_glypt else 0.34) * math.sin(math.pi * s_sw)

                target = np.array([hoof_rest[0], hoof_rest[1] + dy, hoof_rest[2] + dz])
                Ru, Rl, Rh = solve_leg_sagittal(jpos[b_up], jpos[b_lo], jpos[b_hf], hip_w, target, is_front, foot_pitch)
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


def make_trot_clip(species_list):
    """0.72 s crisp diagonal 2-beat cavalry trot cycle (2.80 m/s warhorse reference speed!).
    Diagonal pairs: (FrontL + BackR) @ phase 0.00, (FrontR + BackL) @ phase 0.50, duty = 0.44."""
    dur = 0.72
    n_frames = 25
    times = np.linspace(0.0, dur, n_frames)
    duty = 0.44  # Crisp athletic suspension moment between diagonal 2-beat footfalls!

    diag_phases = {
        'FrontL': (0.00, True),
        'BackR':  (0.00, False),
        'FrontR': (0.50, True),
        'BackL':  (0.50, False),
    }

    tracks_by_sp = {}
    for sp in species_list:
        jpos = sp['jpos']
        is_glypt = (sp['name'] == 'pack-glyptodont')
        is_horse = (sp['name'] == 'horse')
        sh = sp['stride_half'] * (1.32 if is_horse else (0.95 if is_glypt else 1.18))
        lh = sp['lift_h'] * (1.45 if is_horse else (1.05 if is_glypt else 1.25))
        rots = {nm: [] for nm in BONE_NAMES}
        pelvis_tr = []

        for t in times:
            u_cyc = (t / dur) % 1.0
            ang2 = 2.0 * math.pi * (2.0 * u_cyc)  # 2 vertical suspension impulses per cycle!
            ang1 = 2.0 * math.pi * u_cyc

            # Energetic 2-beat suspension bounce
            bob_y = (0.032 if is_horse else (0.012 if is_glypt else 0.022)) * math.sin(ang2 - 0.35)
            p_pos = jpos[0] + np.array([0.006 * math.sin(ang1), bob_y, 0.0])
            pelvis_tr.append(p_pos)

            R_world = {}
            R_local = {}
            P_world = {0: p_pos}

            R_local['Pelvis'] = rot_x(0.026 * math.cos(ang2)) @ rot_z(0.016 * math.sin(ang1))
            R_local['Spine']  = rot_x(-0.022 * math.cos(ang2))
            R_local['Chest']  = rot_x(0.024 * math.cos(ang2)) @ rot_z(-0.016 * math.sin(ang1))

            # Collected proud arched neck carriage on Tempest warhorse!
            collect = -0.06 if is_horse else 0.0
            hbob = 0.038 * math.sin(ang2 + 0.5)
            R_local['Neck1']  = rot_x(collect + hbob * 0.50)
            R_local['Neck2']  = rot_x(-collect * 0.5 + hbob * 0.35)
            R_local['Head']   = rot_x(0.08 * (1.0 if is_horse else 0.0) - hbob * 0.45)
            R_local['EarL']   = rot_z(0.07 * math.sin(ang2 + 0.3))
            R_local['EarR']   = rot_z(-0.07 * math.sin(ang2 + 0.3))

            if is_glypt:
                R_local['Tail1'] = rot_y(0.14 * math.sin(ang1))
                R_local['Tail2'] = rot_y(0.16 * math.sin(ang1 - 0.6))
                R_local['Tail3'] = rot_y(0.12 * math.sin(ang1 - 1.1))
            else:
                # Proudly elevated streaming tail during trot!
                lift_tail = -0.26 if is_horse else -0.14
                R_local['Tail1'] = rot_x(lift_tail + 0.08 * math.sin(ang2 - 0.4)) @ rot_z(0.08 * math.sin(ang1))
                R_local['Tail2'] = rot_x(0.12 + 0.10 * math.sin(ang2 - 1.1)) @ rot_z(0.10 * math.sin(ang1 - 0.7))
                R_local['Tail3'] = rot_x(0.10 * math.sin(ang2 - 1.8)) @ rot_z(0.12 * math.sin(ang1 - 1.3))

            for bi in range(11):
                nm = BONE_NAMES[bi]
                pa = BONE_PARENTS[bi]
                R_world[bi] = R_local[nm] if pa < 0 else (R_world[pa] @ R_local[nm])
                if bi > 0:
                    P_world[bi] = P_world[pa] + R_world[pa] @ (jpos[bi] - jpos[pa])

            for pre, (ph0, is_front) in diag_phases.items():
                ph = (u_cyc + ph0) % 1.0
                b_up = BONE_IDX[pre + '_Upper']
                b_lo = BONE_IDX[pre + '_Lower']
                b_hf = BONE_IDX[pre + '_Hoof']
                pa = BONE_PARENTS[b_up]
                hip_w = P_world[pa] + R_world[pa] @ (jpos[b_up] - jpos[pa])
                hoof_rest = jpos[b_hf]

                if ph < duty:
                    s_st = ph / duty
                    dz = sh * (1.0 - 2.0 * s_st)
                    dy = 0.0
                    foot_pitch = 0.0
                else:
                    s_sw = (ph - duty) / (1.0 - duty)
                    dz = -sh + 2.0 * sh * smoothstep(0.0, 1.0, s_sw)
                    dy = lh * (math.sin(math.pi * s_sw) ** 1.05)
                    foot_pitch = (0.20 if is_glypt else 0.44) * math.sin(math.pi * s_sw)

                target = np.array([hoof_rest[0], hoof_rest[1] + dy, hoof_rest[2] + dz])
                Ru, Rl, Rh = solve_leg_sagittal(jpos[b_up], jpos[b_lo], jpos[b_hf], hip_w, target, is_front, foot_pitch)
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


def make_idle_graze_clip(species_list):
    """4.00 s seamless idle_graze loop: calm breathing, ear/tail flicks, smooth neck graze dip to y ~ 0.10 m."""
    dur = 4.00
    n_frames = 81
    times = np.linspace(0.0, dur, n_frames)

    tracks_by_sp = {}
    for sp in species_list:
        jpos = sp['jpos']
        g_n1, g_n2, g_hd = sp['graze_angles']
        is_glypt = (sp['name'] == 'pack-glyptodont')
        rots = {nm: [] for nm in BONE_NAMES}
        pelvis_tr = []

        for t in times:
            u = (t / dur) % 1.0
            breath = math.sin(2.0 * math.pi * u)
            down_w = float(smoothstep(0.22, 0.95, t) * (1.0 - smoothstep(2.75, 3.55, t)))
            nibble = down_w * 0.07 * math.sin(2.0 * math.pi * (t - 0.95) / 0.85)
            side_browse = down_w * 0.12 * math.sin(2.0 * math.pi * (t - 0.95) / 1.70)

            fore_dip = -0.035 * down_w if sp['name'] in ('bactrian-camel', 'horse') else -0.015 * down_w
            p_pos = jpos[0] + np.array([0.005 * math.sin(2.0 * math.pi * u), 0.006 * breath + 0.5 * fore_dip, 0.0])
            pelvis_tr.append(p_pos)

            R_world = {}
            R_local = {}
            P_world = {0: p_pos}

            R_local['Pelvis'] = rot_x(0.025 * down_w + 0.008 * breath)
            R_local['Spine']  = rot_x((0.018 if is_glypt else 0.035) * down_w - 0.010 * breath)
            R_local['Chest']  = rot_x((0.025 if is_glypt else 0.045) * down_w + 0.012 * breath)

            R_local['Neck1']  = rot_y(side_browse * 0.6) @ rot_x((g_n1 * down_w + nibble * 0.5) - 0.015 * breath)
            R_local['Neck2']  = rot_y(side_browse * 0.4) @ rot_x(g_n2 * down_w + nibble * 0.5)
            R_local['Head']   = rot_x(g_hd * down_w - nibble * 0.7)

            ef1 = math.exp(-(((t - 0.65) / 0.14) ** 2)) * math.sin(28.0 * (t - 0.65))
            ef2 = math.exp(-(((t - 3.15) / 0.15) ** 2)) * math.sin(26.0 * (t - 3.15))
            R_local['EarL']   = rot_z(0.28 * ef1) @ rot_y(0.18 * down_w)
            R_local['EarR']   = rot_z(-0.28 * ef2) @ rot_y(-0.18 * down_w)

            tsw = math.exp(-(((t - 1.95) / 0.32) ** 2)) * math.sin(11.0 * (t - 1.95))
            if is_glypt:
                gsw = 0.14 * math.sin(2.0 * math.pi * u * 2.0)
                R_local['Tail1'] = rot_y(gsw + 0.10 * tsw)
                R_local['Tail2'] = rot_y(gsw * 1.2 + 0.14 * tsw)
                R_local['Tail3'] = rot_y(gsw * 0.8 + 0.12 * tsw)
            else:
                R_local['Tail1'] = rot_z(0.26 * tsw + 0.04 * breath) @ rot_x(0.05)
                R_local['Tail2'] = rot_z(0.34 * tsw)
                R_local['Tail3'] = rot_z(0.38 * tsw)

            for bi in range(11):
                nm = BONE_NAMES[bi]
                pa = BONE_PARENTS[bi]
                R_world[bi] = R_local[nm] if pa < 0 else (R_world[pa] @ R_local[nm])
                if bi > 0:
                    P_world[bi] = P_world[pa] + R_world[pa] @ (jpos[bi] - jpos[pa])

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

def _compute_lengyel_tangents(P, N, UV, TRI):
    tan1 = np.zeros_like(P, dtype=np.float64)
    tan2 = np.zeros_like(P, dtype=np.float64)
    tris = TRI.reshape(-1, 3)
    i0, i1, i2 = tris[:, 0], tris[:, 1], tris[:, 2]
    e1 = P[i1].astype(np.float64) - P[i0].astype(np.float64)
    e2 = P[i2].astype(np.float64) - P[i0].astype(np.float64)
    duv1 = UV[i1].astype(np.float64) - UV[i0].astype(np.float64)
    duv2 = UV[i2].astype(np.float64) - UV[i0].astype(np.float64)
    denom = duv1[:, 0] * duv2[:, 1] - duv2[:, 0] * duv1[:, 1]
    valid = np.abs(denom) > 1e-8
    r = np.where(valid, 1.0 / np.where(valid, denom, 1.0), 0.0)[:, None]
    sdir = (duv2[:, 1:2] * e1 - duv1[:, 1:2] * e2) * r
    tdir = (duv1[:, 0:1] * e2 - duv2[:, 0:1] * e1) * r
    np.add.at(tan1, i0, sdir); np.add.at(tan1, i1, sdir); np.add.at(tan1, i2, sdir)
    np.add.at(tan2, i0, tdir); np.add.at(tan2, i1, tdir); np.add.at(tan2, i2, tdir)
    n64 = N.astype(np.float64)
    t_ortho = tan1 - n64 * np.einsum('ij,ij->i', n64, tan1)[:, None]
    t_len = np.linalg.norm(t_ortho, axis=-1)
    fb_ref = np.where(np.abs(n64[:, 1:2]) < 0.9, [0.0, 1.0, 0.0], [1.0, 0.0, 0.0])
    fallback = np.cross(n64, fb_ref)
    fallback /= np.maximum(np.linalg.norm(fallback, axis=-1, keepdims=True), 1e-8)
    t_unit = np.where((t_len > 1e-5)[:, None], t_ortho / np.maximum(t_len, 1e-5)[:, None], fallback)
    handed = np.where(np.einsum('ij,ij->i', np.cross(n64, t_unit), tan2) < 0.0, -1.0, 1.0)
    T = np.column_stack([t_unit, handed]).astype(np.float32)
    assert np.all(np.isfinite(T)), "Non-finite Lengyel tangent!"
    return T


def _emit_skinned_mesh(g, meshes, mname, mesh_tuple):
    P, N, UV, JT, WT, TRI = mesh_tuple
    T = _compute_lengyel_tangents(P, N, UV, TRI)
    idx_dt = np.uint16 if len(P) < 65536 else np.uint32
    attrs = {
        'POSITION':   g.acc(P, 'VEC3', 34962, minmax=True),
        'NORMAL':     g.acc(N, 'VEC3', 34962),
        'TANGENT':    g.acc(T, 'VEC4', 34962),
        'TEXCOORD_0': g.acc(UV, 'VEC2', 34962),
        'JOINTS_0':   g.acc(JT, 'VEC4', 34962),
        'WEIGHTS_0':  g.acc(WT, 'VEC4', 34962, normalized=True),
    }
    mesh_idx = len(meshes)
    meshes.append({
        'name': mname,
        'primitives': [{
            'attributes': attrs,
            'indices': g.acc(TRI.reshape(-1).astype(idx_dt), 'SCALAR', 34963),
            'material': 0,
        }],
    })
    return mesh_idx


def build():
    albedo_png, normal_png, mr_png = build_pbr_atlas(800)
    species_list = [
        build_yak(),
        build_equid('mule', withers_y=1.32, hitch_y=1.24, coat_tile='mule_bay', is_donkey=False),
        build_equid('donkey', withers_y=1.08, hitch_y=1.02, coat_tile='donkey_dun', is_donkey=True),
        build_bactrian_camel(),
        build_pack_glyptodont(),
        build_water_buffalo(),
        build_horse(),
    ]

    g = glbio.GlbWriter()
    g.j['asset']['generator'] = 'core/charactermodels/tools/build_fauna_rigged.py'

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
    bone_node_map = {}

    print("Building 7-species rigged draft & mount fauna GLB:")
    for sp in species_list:
        sname = sp['name']
        jpos = sp['jpos']
        P, N, UV, JT, WT, TRI = sp['mesh']
        n_tris = len(TRI)
        assert 2200 <= n_tris <= 5500, f"{sname}: triangle count {n_tris} outside [2200, 5500]!"
        bmin, bmax = P.min(axis=0), P.max(axis=0)
        assert abs(bmin[1]) < 1e-4, f"{sname}: hooves/feet not flush on y=0.000 (bmin.y={bmin[1]:.5f})!"

        sp_root_idx = len(nodes)
        root_indices.append(sp_root_idx)
        nodes.append({'name': sname, 'translation': [0.0, 0.0, 0.0], 'children': []})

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

        ibm = np.zeros((len(BONE_NAMES), 4, 4), dtype=np.float32)
        for bi in range(len(BONE_NAMES)):
            m4 = np.eye(4, dtype=np.float32)
            m4[:3, 3] = -jpos[bi].astype(np.float32)
            ibm[bi] = m4.T
        skin_idx = len(skins)
        skins.append({
            'name': f"{sname}_Skeleton",
            'joints': joint_node_indices,
            'skeleton': joint_node_indices[0],
            'inverseBindMatrices': g.acc(ibm.reshape(-1, 16), 'MAT4'),
        })

        mesh_idx = _emit_skinned_mesh(g, meshes, f"{sname}_Mesh", sp['mesh'])
        mesh_node_idx = len(nodes)
        nodes.append({'name': f"{sname}_Mesh", 'mesh': mesh_idx, 'skin': skin_idx})
        nodes[sp_root_idx]['children'].append(mesh_node_idx)

        # Emit detachable regional Slot_Tack_* skinned child meshes sharing exact same Skeleton3D!
        tack_info = []
        for tack_name, tack_tuple in sp.get('tack_slots', {}).items():
            t_mesh_idx = _emit_skinned_mesh(g, meshes, tack_name, tack_tuple)
            t_node_idx = len(nodes)
            nodes.append({
                'name': tack_name,
                'mesh': t_mesh_idx,
                'skin': skin_idx,
                'extras': {'tack_slot': True, 'species': sname},
            })
            nodes[sp_root_idx]['children'].append(t_node_idx)
            tack_info.append(f"{tack_name}({len(tack_tuple[5])}t)")

        hitch_node_idx = len(nodes)
        nodes.append({
            'name': 'HitchSocket',
            'translation': [round(float(x), 4) for x in sp['hitch']],
            'extras': {'hitch_socket': True, 'species': sname},
        })
        nodes[sp_root_idx]['children'].append(hitch_node_idx)

        t_str = (" | tack: " + ", ".join(tack_info)) if tack_info else ""
        print(f"  {sname:16s} | {n_tris:4d} tris ({len(P):4d} verts) | "
              f"x=[{bmin[0]:+.2f}..{bmax[0]:+.2f}]m | y=[{bmin[1]:+.4f}..{bmax[1]:+.3f}]m | "
              f"z=[{bmin[2]:+.2f}..{bmax[2]:+.2f}]m ({bmax[2]-bmin[2]:.2f}m L){t_str}")

    # Author walk, idle_graze, and trot animations across all 7 species
    walk_t, walk_tracks = make_walk_clip(species_list)
    graze_t, graze_tracks = make_idle_graze_clip(species_list)
    trot_t, trot_tracks = make_trot_clip(species_list)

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
    anim_specs = [
        ('walk',       walk_t,  walk_tracks,  1.15),
        ('idle_graze', graze_t, graze_tracks, 0.0),
        ('trot',       trot_t,  trot_tracks,  2.80),
    ]
    for anim_name, anim_t, anim_tracks, spd in anim_specs:
        t_acc = g.acc(anim_t, 'SCALAR', minmax=True)
        samplers, channels = [], []
        sp_speeds = {}
        for sp in species_list:
            sname = sp['name']
            if anim_name == 'walk':
                sp_speeds[sname] = sp.get('walk_speed', 1.15)
            rots_map, pelvis_tr = anim_tracks[sname]
            p_acc = g.acc(pelvis_tr, 'VEC3', minmax=True)
            samplers.append({'input': t_acc, 'output': p_acc, 'interpolation': 'LINEAR'})
            channels.append({'sampler': len(samplers) - 1, 'target': {'node': bone_node_map[(sname, 'Pelvis')], 'path': 'translation'}})
            for bname in BONE_NAMES:
                q_acc = g.acc(rots_map[bname], 'VEC4')
                samplers.append({'input': t_acc, 'output': q_acc, 'interpolation': 'LINEAR'})
                channels.append({'sampler': len(samplers) - 1, 'target': {'node': bone_node_map[(sname, bname)], 'path': 'rotation'}})
        ext = {'loop': True, 'speed_mps': spd}
        if sp_speeds:
            ext['species_speed_mps'] = sp_speeds
        animations.append({
            'name': anim_name,
            'channels': channels,
            'samplers': samplers,
            'extras': ext,
        })

    g.j['nodes'] = nodes
    g.j['meshes'] = meshes
    g.j['skins'] = skins
    g.j['animations'] = animations
    g.j['scenes'] = [{'name': 'FaunaRigged', 'nodes': root_indices}]
    g.j['scene'] = 0

    glb_bytes = g.bytes()
    assert len(glb_bytes) <= 5 * 1024 * 1024, f"fauna_rigged.glb size {len(glb_bytes)} exceeds 5.0 MiB!"
    out_pieces = os.path.join(CHAR_DIR, 'pieces', 'vehicles', 'fauna_rigged.glb')
    out_godot = os.path.join(REPO_ROOT, 'godot', 'data', 'vehicles', 'fauna_rigged.glb')
    for p in (out_pieces, out_godot):
        os.makedirs(os.path.dirname(p), exist_ok=True)
        with open(p, 'wb') as fh:
            fh.write(glb_bytes)
    print(f"Wrote {out_pieces} and {out_godot} ({len(glb_bytes) / (1024*1024):.2f} MiB, {len(animations)} animations).")


if __name__ == '__main__':
    build()
