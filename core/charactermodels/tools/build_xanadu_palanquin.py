#!/usr/bin/env python3
"""Build Sultan's 4-Bearer Ceremonial Palanquin GLB:
  - core/charactermodels/pieces/vehicles/xanadu_palanquin.glb
  - godot/data/vehicles/xanadu_palanquin.glb

Architectural & Metric Specification (1.0 unit = 1.00 m, +Y up, +Z forward):
  - Root `PalanquinRoot` at [0, 0, 0] resting flush on y = 0.000 m via 4 cast-bronze lion-paw feet.
  - Total carrying-pole length: 3.80 m (z in [-1.90, +1.90]).
  - Cab & eaves width: 1.32 m (x in [-0.66, +0.66], clearing the 4.40 m Golden Way iwan).
  - Cab base at y = 0.62 m; Nero-black & Calacatta-white Pleasure-Dome banded marble/lacquer base rail,
    true 3D pierced gilt-brass jali privacy screens (`harem_lattice`), tied-back crimson/saffron brocade
    curtains, plush silk interior throne cushions, scalloped beaten-gold lotus dome, crowning 8-spoked
    Broken-Wheel finial, and twin curved ash-and-gilt-bronze dragon-tipped carrying poles.
  - 4 dynamic 3-node corner silk-and-gold fringe tassels (`Tassel_0..3 -> Tassel_0..3_tip`).
  - Marker anchors: `SeatCenterMarker`, `BearerGrip_FL`, `BearerGrip_FR`, `BearerGrip_RL`, `BearerGrip_RR`.
"""
import io
import json
import math
import os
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
# Math Helpers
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
# 1024x512 4x2 Pleasure-Dome & Citadel PBR Atlas (8 Tiles, 256x256 each)
# ---------------------------------------------------------------------------
TILES = {
    'nero_marble':     (0.00, 0.00, 0.25, 0.50),  # Nero Marquina black marble/lacquer w/ fine white/gold veins
    'calacatta_white': (0.25, 0.00, 0.50, 0.50),  # Calacatta white marble w/ warm grey-gold veins
    'beaten_gold':     (0.50, 0.00, 0.75, 0.50),  # Repousse beaten imperial gold dome & Greek-key trim
    'cast_bronze':     (0.75, 0.00, 1.00, 0.50),  # Antique cast gilt-bronze lion paws, jali & dragon heads
    'crimson_brocade': (0.00, 0.50, 0.25, 1.00),  # Xanadu wheel-and-lotus crimson/gold royal silk brocade
    'saffron_silk':    (0.25, 0.50, 0.50, 1.00),  # Plush saffron-gold silk bolsters & tassel fringe
    'ash_timber':      (0.50, 0.50, 0.75, 1.00),  # Oiled highland ash carrying poles & crimson grip cord
    'opal_checker':    (0.75, 0.50, 1.00, 1.00),  # Top: Pleasure-Dome black/white/gold checker; Bot: fire-opal gem
}


def map_uv(tile_name, u, v, sub_v=(0.0, 1.0)):
    u0, v0, u1, v1 = TILES[tile_name]
    pu, pv = 0.010, 0.014
    au0, au1 = u0 + pu, u1 - pu
    av0, av1 = v0 + pv, v1 - pv
    sv0 = av0 + (av1 - av0) * sub_v[0]
    sv1 = av0 + (av1 - av0) * sub_v[1]
    uu = au0 + np.clip(u, 0.0, 1.0) * (au1 - au0)
    vv = sv0 + np.clip(v, 0.0, 1.0) * (sv1 - sv0)
    return np.stack([uu, vv], axis=-1)


def _fbm(h, w, freqs, seed):
    rng = np.random.default_rng(seed)
    acc = np.zeros((h, w), dtype=np.float64)
    tot = 0.0
    yy = np.linspace(0.0, 1.0, h, endpoint=False)[:, None]
    xx = np.linspace(0.0, 1.0, w, endpoint=False)[None, :]
    for fy, fx, amp in freqs:
        gh, gw = max(2, int(fy)), max(2, int(fx))
        grid = rng.random((gh, gw))
        yi, xi = yy * gh, xx * gw
        y0, x0 = np.floor(yi).astype(int) % gh, np.floor(xi).astype(int) % gw
        y1, x1 = (y0 + 1) % gh, (x0 + 1) % gw
        wy, wx = smoothstep(0.0, 1.0, yi - np.floor(yi)), smoothstep(0.0, 1.0, xi - np.floor(xi))
        val = (
            grid[y0, x0] * (1 - wy) * (1 - wx)
            + grid[y0, x1] * (1 - wy) * wx
            + grid[y1, x0] * wy * (1 - wx)
            + grid[y1, x1] * wy * wx
        )
        acc += amp * val
        tot += amp
    return acc / max(tot, 1e-9)


def _load_verified_rgb(rel_dir, tw, th):
    for root in (MAT_PAT_DIR, MAT_LIB_DIR):
        d = os.path.join(root, rel_dir)
        if os.path.isdir(d):
            for fn in ('albedo.jpg', 'albedo.png', 'color.jpg', 'color.png'):
                fp = os.path.join(d, fn)
                if os.path.isfile(fp) and os.path.getsize(fp) > 2048:
                    with Image.open(fp) as im:
                        return np.asarray(im.convert('RGB').resize((tw, th), Image.Resampling.LANCZOS), dtype=np.float64) / 255.0
    return None


def build_palanquin_atlas():
    W, H = 1024, 512
    tw, th = 256, 256
    albedo = np.zeros((H, W, 3), dtype=np.float64)
    height_map = np.zeros((H, W), dtype=np.float64)
    rough = np.full((H, W), 0.5, dtype=np.float64)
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

    # 0. Nero Marquina Black Lacquer/Marble w/ fine gold-and-ivory veins (glossy polished rough ~ 0.16!)
    f_m1 = _fbm(th, tw, [(6, 6, 0.6), (14, 14, 0.3), (28, 28, 0.15)], 1101)
    vein1 = np.exp(-(((np.sin((xx * 2.2 + yy * 1.4 + 1.6 * f_m1) * math.pi)) / 0.055) ** 2))
    vein2 = np.exp(-(((np.sin((xx * -1.5 + yy * 2.6 + 1.9 * f_m1) * math.pi)) / 0.035) ** 2))
    nero_base = np.array([0.045, 0.046, 0.052])[None, None, :] * (0.85 + 0.35 * f_m1[:, :, None])
    nero_alb = nero_base + np.array([0.82, 0.68, 0.32])[None, None, :] * (0.55 * vein1[:, :, None]) + np.array([0.78, 0.78, 0.76])[None, None, :] * (0.45 * vein2[:, :, None])
    put_tile(0, 0, nero_alb, 0.18 * f_m1 + 0.15 * vein1, 0.16 + 0.08 * f_m1, 0.35 * vein1)

    # 1. Calacatta White Marble w/ warm grey & gold veins
    f_m2 = _fbm(th, tw, [(5, 5, 0.6), (12, 12, 0.3), (24, 24, 0.15)], 1202)
    cv1 = np.exp(-(((np.sin((xx * 1.8 + yy * 2.1 + 1.8 * f_m2) * math.pi)) / 0.08) ** 2))
    cal_base = np.array([0.92, 0.90, 0.86])[None, None, :] * (0.94 + 0.08 * f_m2[:, :, None])
    cal_alb = cal_base * (1.0 - 0.32 * cv1[:, :, None]) + np.array([0.62, 0.56, 0.44])[None, None, :] * (0.32 * cv1[:, :, None])
    put_tile(1, 0, cal_alb, 0.16 * f_m2, 0.20 + 0.08 * cv1)

    # 2. Beaten Imperial Gold (repousse lotus/scroll shimmer + Greek-key border in bottom sub-band!)
    f_gld = _fbm(th, tw, [(18, 18, 0.55), (42, 42, 0.45)], 1303)
    hammer = 0.5 + 0.5 * np.sin(xx * 2.0 * math.pi * 16.0 + 2.0 * f_gld) * np.sin(yy * 2.0 * math.pi * 16.0 + 2.0 * f_gld)
    gold_im = Image.new('RGB', (tw, th), (232, 184, 62))
    gdr = ImageDraw.Draw(gold_im)
    # Bottom band (v: 0.72..1.0): Nero-and-Gold Greek-key runner border!
    yk0 = int(th * 0.72)
    gdr.rectangle([0, yk0, tw, th], fill=(24, 22, 26))
    gdr.rectangle([0, yk0 + 4, tw, yk0 + 10], fill=(236, 190, 68))
    gdr.rectangle([0, th - 10, tw, th - 4], fill=(236, 190, 68))
    for kx in range(8, tw, 32):
        gdr.rectangle([kx, yk0 + 16, kx + 22, th - 16], outline=(236, 190, 68), width=3)
        gdr.line([(kx + 8, th - 16), (kx + 8, yk0 + 24), (kx + 15, yk0 + 24)], fill=(236, 190, 68), width=3)
    gold_arr = np.asarray(gold_im, dtype=np.float64) / 255.0
    is_gold_px = (gold_arr[..., 0] > 0.4).astype(np.float64)
    gold_alb = gold_arr * (0.88 + 0.20 * (0.6 * f_gld + 0.4 * hammer))[:, :, None]
    put_tile(2, 0, gold_alb, 0.45 * hammer + 0.35 * is_gold_px,
             0.22 * is_gold_px + 0.18 * (1.0 - is_gold_px), 0.95 * is_gold_px)

    # 3. Antique Cast Gilt-Bronze (rich warm bronze w/ subtle patina in crevices for lion paws, jali & dragons)
    f_brz = _fbm(th, tw, [(16, 16, 0.6), (36, 36, 0.4)], 1404)
    brz_col = np.array([0.76, 0.56, 0.23])[None, None, :] * (0.80 + 0.34 * f_brz[:, :, None])
    put_tile(3, 0, brz_col, 0.50 * f_brz, 0.28 + 0.14 * (1.0 - f_brz), np.full((th, tw), 0.90))

    # 4. Crimson & Gold Wheel-Brocade Silk (hydrates khalat-wheel-brocade tinted royal crimson/gold, or procedural)
    lib_khalat = _load_verified_rgb('xanadu/khalat-wheel-brocade', tw, th)
    weave = 0.5 + 0.25 * np.sin(xx * 2.0 * math.pi * 40.0) + 0.25 * np.sin(yy * 2.0 * math.pi * 40.0)
    if lib_khalat is not None:
        # Shift purple/teal background toward imperial crimson while keeping golden lotus/wheels gleaming!
        gold_w = smoothstep(0.45, 0.72, lib_khalat[..., 0] - 0.35 * lib_khalat[..., 2])
        crim_bg = np.array([0.52, 0.08, 0.12])[None, None, :] * (0.75 + 0.5 * lib_khalat[..., 0:1])
        broc_alb = crim_bg * (1.0 - gold_w[:, :, None]) + lib_khalat * np.array([1.08, 0.98, 0.78])[None, None, :] * gold_w[:, :, None]
    else:
        br_im = Image.new('RGB', (tw, th), (136, 20, 30))
        bdr = ImageDraw.Draw(br_im)
        for ry_c in range(32, th, 64):
            for rx_c in range(32, tw, 64):
                bdr.ellipse([rx_c - 22, ry_c - 22, rx_c + 22, ry_c + 22], outline=(232, 184, 62), width=3)
                for sp_i in range(8):
                    a = sp_i * math.pi / 4.0
                    bdr.line([(rx_c, ry_c), (rx_c + int(22 * math.cos(a)), ry_c + int(22 * math.sin(a)))], fill=(232, 184, 62), width=2)
        broc_alb = np.asarray(br_im, dtype=np.float64) / 255.0
        gold_w = (broc_alb[..., 0] > 0.7).astype(np.float64)
    put_tile(0, 1, broc_alb * (0.90 + 0.16 * weave[:, :, None]),
             0.50 * weave + 0.40 * gold_w, 0.58 * (1.0 - gold_w) + 0.28 * gold_w, 0.80 * gold_w)

    # 5. Saffron Silk Bolster & Fringe (v: 0..0.60 plush saffron damask; v: 0.60..1.0 vertical silk tassel threads!)
    f_saf = _fbm(th, tw, [(12, 12, 0.6), (28, 28, 0.4)], 1505)
    threads = 0.5 + 0.5 * np.sin(xx * 2.0 * math.pi * 36.0)
    saffron = np.array([0.90, 0.58, 0.10])[None, None, :] * (0.86 + 0.24 * (0.6 * f_saf + 0.4 * weave))[:, :, None]
    fringe_c = (np.array([0.78, 0.14, 0.16]) * (1.0 - 0.35 * smoothstep(0.84, 0.96, yy))[:, :, None]
                + np.array([0.92, 0.72, 0.22]) * (0.35 * smoothstep(0.84, 0.96, yy))[:, :, None]) * (0.76 + 0.38 * threads[:, :, None])
    w_frg = smoothstep(0.58, 0.64, yy)
    put_tile(1, 1, saffron * (1.0 - w_frg)[:, :, None] + fringe_c * w_frg[:, :, None],
             (1.0 - w_frg) * 0.45 * weave + w_frg * 0.80 * threads,
             0.46 * (1.0 - w_frg) + 0.64 * w_frg)

    # 6. Oiled Mountain-Ash Carrying Poles (v: 0..0.65) & Crimson Cord Shoulder Grip Wrap (v: 0.65..1.0)
    f_ash = _fbm(th, tw, [(8, 44, 0.65), (18, 88, 0.35)], 1606)
    ash_grain = 0.5 + 0.5 * np.sin(xx * 2.0 * math.pi * 10.0 + 2.8 * f_ash)
    ash_col = np.array([0.56, 0.41, 0.23])[None, None, :] * (0.82 + 0.30 * ash_grain[:, :, None])
    cord_wrap = 0.5 + 0.5 * np.sin(yy * 2.0 * math.pi * 32.0)
    cord_col = np.array([0.58, 0.11, 0.13])[None, None, :] * (0.76 + 0.38 * cord_wrap[:, :, None])
    w_crd = smoothstep(0.63, 0.68, yy)
    put_tile(2, 1, ash_col * (1.0 - w_crd)[:, :, None] + cord_col * w_crd[:, :, None],
             (1.0 - w_crd) * 0.40 * ash_grain + w_crd * 0.75 * cord_wrap,
             0.36 * (1.0 - w_crd) + 0.72 * w_crd)

    # 7. Pleasure-Dome Checker/Chevron Inlay (v: 0..0.62) & Iridescent Fire-Opal Cabochon (v: 0.62..1.0)
    chk_im = Image.new('RGB', (tw, th), (22, 22, 26))
    cdr = ImageDraw.Draw(chk_im)
    sq = 32
    for ry_i in range(0, int(th * 0.64), sq):
        for rx_i in range(0, tw, sq):
            is_white = ((ry_i // sq + rx_i // sq) % 3 == 0)  # 2:1 black-over-white Citadel Pleasure-Dome ratio!
            col = (234, 228, 216) if is_white else (20, 20, 24)
            cdr.rectangle([rx_i, ry_i, rx_i + sq, ry_i + sq], fill=col, outline=(218, 174, 58), width=1)
    chk_arr = np.asarray(chk_im, dtype=np.float64) / 255.0
    f_op = _fbm(th, tw, [(10, 10, 0.5), (24, 24, 0.5)], 1707)
    opal_fire = (
        np.array([0.96, 0.36, 0.12])[None, None, :] * (0.5 + 0.5 * np.sin(f_op * 14.0))[:, :, None]
        + np.array([0.14, 0.78, 0.72])[None, None, :] * (0.5 + 0.5 * np.cos(f_op * 17.0))[:, :, None]
    ) * 0.72
    w_op = smoothstep(0.60, 0.66, yy)
    put_tile(3, 1, chk_arr * (1.0 - w_op)[:, :, None] + opal_fire * w_op[:, :, None],
             0.25 * (1.0 - w_op) + 0.15 * f_op * w_op,
             0.18 * (1.0 - w_op) + 0.08 * w_op)

    dh_dx = np.roll(height_map, -1, axis=1) - np.roll(height_map, 1, axis=1)
    dh_dy = np.roll(height_map, -1, axis=0) - np.roll(height_map, 1, axis=0)
    nx, ny = -dh_dx * 2.5, -dh_dy * 2.5
    nz = np.ones_like(nx)
    nlen = np.sqrt(nx * nx + ny * ny + nz * nz)
    nrm_rgb = np.stack([(nx / nlen) * 0.5 + 0.5, (ny / nlen) * 0.5 + 0.5, (nz / nlen) * 0.5 + 0.5], axis=-1)
    mr_rgb = np.stack([np.ones_like(rough), np.clip(rough, 0.04, 1.0), np.clip(metal, 0.0, 1.0)], axis=-1)

    def to_png_bytes(arr):
        im = Image.fromarray(np.round(np.clip(arr, 0.0, 1.0) * 255.0).astype(np.uint8), mode='RGB')
        buf = io.BytesIO()
        im.save(buf, format='PNG', optimize=True)
        return buf.getvalue()

    return to_png_bytes(albedo), to_png_bytes(nrm_rgb), to_png_bytes(mr_rgb)


# ---------------------------------------------------------------------------
# Rigid Sculptural Mesh Builder
# ---------------------------------------------------------------------------

class StaticMeshAcc:
    def __init__(self):
        self.pos = []
        self.nrm = []
        self.uv = []
        self.tri = []
        self.v_count = 0

    def add_grid(self, P, UV, closed_u=False, flip=False):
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

    def add_tube(self, centers, radii_xy, tile, sub_v=(0.0, 1.0), n_seg=12,
                 cap_start=True, cap_end=True, profile_fn=None, v_fn=None, up_hint=(0.0, 1.0, 0.0)):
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
            normals[i] = normalize(n_cur)
            binormals[i] = normalize(np.cross(normals[i], t_cur))

        rows_c, rows_r, rows_n, rows_b, rows_u = [], [], [], [], []
        if cap_start:
            d0 = 0.35 * float(np.mean(radii_xy[0]))
            rows_c.append(centers[0] - tangents[0] * d0); rows_r.append(radii_xy[0] * 0.01)
            rows_n.append(normals[0]); rows_b.append(binormals[0]); rows_u.append(0.0)
            rows_c.append(centers[0] - tangents[0] * (0.4 * d0)); rows_r.append(radii_xy[0] * 0.72)
            rows_n.append(normals[0]); rows_b.append(binormals[0]); rows_u.append(0.0)
        for i in range(m):
            rows_c.append(centers[i]); rows_r.append(radii_xy[i])
            rows_n.append(normals[i]); rows_b.append(binormals[i])
            rows_u.append(i / max(1.0, float(m - 1)))
        if cap_end:
            d1 = 0.35 * float(np.mean(radii_xy[-1]))
            rows_c.append(centers[-1] + tangents[-1] * (0.4 * d1)); rows_r.append(radii_xy[-1] * 0.72)
            rows_n.append(normals[-1]); rows_b.append(binormals[-1]); rows_u.append(1.0)
            rows_c.append(centers[-1] + tangents[-1] * d1); rows_r.append(radii_xy[-1] * 0.01)
            rows_n.append(normals[-1]); rows_b.append(binormals[-1]); rows_u.append(1.0)

        nr, nc = len(rows_c), n_seg + 1
        P = np.zeros((nr, nc, 3), dtype=np.float64)
        UV = np.zeros((nr, nc, 2), dtype=np.float64)
        angs = np.linspace(0.0, 2.0 * math.pi, nc); angs[-1] = 0.0
        u_ring = np.linspace(0.0, 1.0, nc)
        for r in range(nr):
            s = rows_u[r]
            rx, ry = rows_r[r]
            ctr, nn, bb = rows_c[r], rows_n[r], rows_b[r]
            for c_i in range(nc):
                a = angs[c_i]
                dx, dy = rx * math.sin(a), ry * math.cos(a)
                if profile_fn is not None:
                    dx, dy = profile_fn(s, a, dx, dy)
                pt = ctr + bb * dx + nn * dy
                P[r, c_i] = pt
                vv = v_fn(s, a, pt) if v_fn is not None else s
                UV[r, c_i] = map_uv(tile, u_ring[c_i], vv, sub_v=sub_v)
        self.add_grid(P, UV, closed_u=True, flip=True)

    def add_box(self, center, half_xyz, tile, sub_v=(0.02, 0.98), rot3=None, bevel=0.06):
        ctr = np.asarray(center, dtype=np.float64)
        hx, hy, hz = half_xyz
        R = np.eye(3) if rot3 is None else np.asarray(rot3, dtype=np.float64)
        b = min(bevel, 0.42)
        c_pts = [
            (-1 + b, 1), (1 - b, 1), (1, 1 - b), (1, -1 + b),
            (1 - b, -1), (-1 + b, -1), (-1, -1 + b), (-1, 1 - b), (-1 + b, 1),
        ]
        rows_y = [(-1.0, 0.002), (-0.98, 0.92), (-1.0 + b * 0.6, 1.0), (1.0 - b * 0.6, 1.0), (0.98, 0.92), (1.0, 0.002)]
        nr, nc = len(rows_y), len(c_pts)
        P = np.zeros((nr, nc, 3), dtype=np.float64)
        UV = np.zeros((nr, nc, 2), dtype=np.float64)
        for r_i, (yf, sf) in enumerate(rows_y):
            vv = (yf + 1.0) * 0.5
            for c_i, (xf, zf) in enumerate(c_pts):
                lp = np.array([xf * hx * sf, yf * hy, zf * hz * sf])
                P[r_i, c_i] = ctr + R @ lp
                UV[r_i, c_i] = map_uv(tile, c_i / float(nc - 1), vv, sub_v=sub_v)
        self.add_grid(P, UV, closed_u=True, flip=False)

    def add_hollow_frame_ring(self, y0, y1, rx_out, rz_out, wall_t, tile, sub_v=(0.02, 0.98)):
        """Rectangular architectural plinth/cornice/frieze collar around cab perimeter (open inside!)."""
        for sx in (-1.0, 1.0):
            self.add_box([sx * (rx_out - 0.5 * wall_t), 0.5 * (y0 + y1), 0.0],
                         [0.5 * wall_t, 0.5 * (y1 - y0), rz_out], tile, sub_v=sub_v, bevel=0.04)
        for sz in (-1.0, 1.0):
            self.add_box([0.0, 0.5 * (y0 + y1), sz * (rz_out - 0.5 * wall_t)],
                         [rx_out - wall_t, 0.5 * (y1 - y0), 0.5 * wall_t], tile, sub_v=sub_v, bevel=0.04)

    def add_torus_arc(self, center, normal_axis, up_axis, major_r, minor_r, ang0, ang1, tile, sub_v=(0.05, 0.95), n_maj=16, n_min=7):
        ctr = np.asarray(center, dtype=np.float64)
        n_ax = normalize(normal_axis)
        v_ax = normalize(up_axis - n_ax * np.dot(up_axis, n_ax))
        u_ax = normalize(np.cross(v_ax, n_ax))
        nr, nc = n_maj + 1, n_min + 1
        P = np.zeros((nr, nc, 3), dtype=np.float64)
        UV = np.zeros((nr, nc, 2), dtype=np.float64)
        a_maj = np.linspace(ang0, ang1, nr)
        a_min = np.linspace(0.0, 2.0 * math.pi, nc); a_min[-1] = 0.0
        closed_m = abs((ang1 - ang0) - 2.0 * math.pi) < 1e-4
        if closed_m:
            a_maj[-1] = a_maj[0]
        for i in range(nr):
            th = a_maj[i]
            radial = math.cos(th) * u_ax + math.sin(th) * v_ax
            ring_c = ctr + major_r * radial
            for j in range(nc):
                ph = a_min[j]
                P[i, j] = ring_c + minor_r * (math.cos(ph) * radial + math.sin(ph) * n_ax)
                UV[i, j] = map_uv(tile, j / float(n_min), i / float(n_maj), sub_v=sub_v)
        self.add_grid(P, UV, closed_u=False, flip=True)

    def finalize(self):
        return (
            np.concatenate(self.pos, axis=0).astype(np.float32),
            np.concatenate(self.nrm, axis=0).astype(np.float32),
            np.concatenate(self.uv, axis=0).astype(np.float32),
            np.concatenate(self.tri, axis=0).astype(np.uint32),
        )


# ---------------------------------------------------------------------------
# Architectural Sub-Builders for the Sultan's Palanquin
# ---------------------------------------------------------------------------

def _add_lion_paw_feet_and_undercarriage(m):
    """4 carved cast-bronze cabriole legs + 4-clawed lion-paw pads resting flush on y = 0.000 m,
    supporting the cab base at y = 0.62 m!"""
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            px, pz = sx * 0.52, sz * 0.75
            # Flat-bottomed bronze lion-paw pad resting strictly on y = 0.000 m!
            paw_c = np.array([px + sx * 0.02, 0.0, pz + sz * 0.03])
            # Loft paw from exact y = 0.000 sole cap up to y = 0.075 ankle!
            rows = [
                (0.000, 0.002, 0.002),
                (0.000, 0.078, 0.092),
                (0.018, 0.084, 0.098),
                (0.052, 0.068, 0.076),
                (0.085, 0.052, 0.056),
            ]
            nc = 13
            angs = np.linspace(0.0, 2.0 * math.pi, nc); angs[-1] = 0.0
            P = np.zeros((len(rows), nc, 3), dtype=np.float64)
            UV = np.zeros((len(rows), nc, 2), dtype=np.float64)
            for r_i, (yy, rx, rz) in enumerate(rows):
                for c_i, a in enumerate(angs):
                    P[r_i, c_i] = [paw_c[0] + rx * math.sin(a), yy, paw_c[2] + rz * math.cos(a)]
                    UV[r_i, c_i] = map_uv('cast_bronze', c_i / 12.0, r_i / 4.0)
            m.add_grid(P, UV, closed_u=True, flip=False)

            # 4 sculpted bronze lion toes/claws radiating outward (y >= 0.004 so sole stays exact 0.000!)
            out_dir = normalize([sx * 0.65, 0.0, sz * 0.75])
            side_dir = np.array([-out_dir[2], 0.0, out_dir[0]])
            for tc in (-0.42, -0.14, 0.14, 0.42):
                d_toe = normalize(out_dir + side_dir * tc)
                t0 = np.array([paw_c[0], 0.042, paw_c[2]]) + d_toe * 0.055
                t1 = np.array([paw_c[0], 0.014, paw_c[2]]) + d_toe * 0.105
                m.add_tube([t0, t1], [[0.020, 0.018], [0.008, 0.008]], 'cast_bronze', n_seg=6)

            # S-curved cabriole bronze leg rising from paw ankle (y=0.07) to cab base corner (y=0.63)
            leg_pts = catmull_rom_chain([
                [paw_c[0], 0.065, paw_c[2]],
                [px + sx * 0.01, 0.24, pz + sz * 0.01],
                [px - sx * 0.02, 0.44, pz - sz * 0.01],
                [px + sx * 0.02, 0.57, pz + sz * 0.02],
                [px,             0.64, pz],
            ], 9)
            leg_rads = [[0.048, 0.048], [0.038, 0.038], [0.042, 0.042], [0.055, 0.055], [0.068, 0.068],
                        [0.076, 0.076], [0.082, 0.082], [0.088, 0.088], [0.072, 0.072]]
            m.add_tube(leg_pts, leg_rads, 'cast_bronze', n_seg=10, cap_start=False, cap_end=True)

    # Carved bronze undercarriage stretcher rails bracing all 4 legs at y = 0.44 m!
    for sx in (-1.0, 1.0):
        m.add_tube([[sx * 0.51, 0.44, -0.74], [sx * 0.51, 0.44, 0.74]], [[0.026, 0.030]] * 2, 'cast_bronze', n_seg=8)
    for sz in (-1.0, 1.0):
        m.add_tube([[-0.51, 0.44, sz * 0.74], [0.51, 0.44, sz * 0.74]], [[0.026, 0.030]] * 2, 'cast_bronze', n_seg=8)


def _add_jali_panel(m, center, normal_axis, horiz_axis, width, height, tile='cast_bronze'):
    """True 3D pierced gilt-brass harem_lattice (jali) grille: perimeter frame + diagonal diamond lattice
    bars + interlocking octagonal brass rings!"""
    ctr = np.asarray(center, dtype=np.float64)
    n_ax = normalize(normal_axis)
    u_ax = normalize(horiz_axis)
    v_ax = np.array([0.0, 1.0, 0.0])
    hw, hh = 0.5 * width, 0.5 * height

    # Outer gilt-brass frame molding
    bar_r = 0.011
    for sv in (-1.0, 1.0):
        m.add_tube([ctr - u_ax * hw + v_ax * (sv * hh), ctr + u_ax * hw + v_ax * (sv * hh)],
                   [[bar_r * 1.3, bar_r * 1.3]] * 2, tile, n_seg=6)
    for su in (-1.0, 1.0):
        m.add_tube([ctr + u_ax * (su * hw) - v_ax * hh, ctr + u_ax * (su * hw) + v_ax * hh],
                   [[bar_r * 1.3, bar_r * 1.3]] * 2, tile, n_seg=6)

    # Diagonal 45-degree brass lattice bars clipped cleanly inside [-hw, +hw] x [-hh, +hh]
    pitch = 0.125
    for slope in (1.0, -1.0):
        for c_off in np.arange(-width - height, width + height + 1e-4, pitch):
            # Line: v = slope * u + c_off
            pts_uv = []
            for u_cand in (-hw, hw):
                v_c = slope * u_cand + c_off
                if -hh - 1e-5 <= v_c <= hh + 1e-5:
                    pts_uv.append((u_cand, float(np.clip(v_c, -hh, hh))))
            for v_cand in (-hh, hh):
                u_c = (v_cand - c_off) / slope
                if -hw - 1e-5 <= u_c <= hw + 1e-5:
                    pts_uv.append((float(np.clip(u_c, -hw, hw)), v_cand))
            # Deduplicate endpoints
            uniq = []
            for p in pts_uv:
                if not any(math.hypot(p[0] - q[0], p[1] - q[1]) < 1e-3 for q in uniq):
                    uniq.append(p)
            if len(uniq) >= 2:
                p0 = ctr + u_ax * uniq[0][0] + v_ax * uniq[0][1]
                p1 = ctr + u_ax * uniq[1][0] + v_ax * uniq[1][1]
                if np.linalg.norm(p1 - p0) > 0.03:
                    m.add_tube([p0, p1], [[0.0065, 0.0085]] * 2, tile, n_seg=5, cap_start=False, cap_end=False)

    # Central ornamental 8-spoked brass rosette medallion in each jali screen!
    m.add_torus_arc(ctr, n_ax, v_ax, min(hw, hh) * 0.42, 0.009, 0.0, 2.0 * math.pi, 'beaten_gold', sub_v=(0.04, 0.65), n_maj=12, n_min=5)


def _add_cab_body_and_interior(m):
    """Pleasure-Dome Nero-black & Calacatta-white banded cab (x in [-0.66, +0.66], z in [-0.90, +0.90],
    base at y = 0.62 m), pierced jali screens, silk curtains, and interior throne bolsters!"""
    # 1. Structural Cab Floor Slab (y = 0.62..0.67 m, Calacatta white marble interior floor over Nero base!)
    m.add_box([0.0, 0.635, 0.0], [0.64, 0.020, 0.88], 'nero_marble', bevel=0.04)
    m.add_box([0.0, 0.660, 0.0], [0.59, 0.012, 0.83], 'calacatta_white', bevel=0.04)
    # Beaten-gold Greek-key perimeter base molding (exact cab max width x = +/-0.660 m at plinth!)
    m.add_hollow_frame_ring(0.615, 0.675, 0.660, 0.900, 0.035, 'beaten_gold', sub_v=(0.74, 0.98))

    # 2. Banded Dado Rail Walls (y = 0.67..1.05 m) on Left (+X), Right (-X), and Rear (-Z);
    #    Front (+Z) has a low carved threshold rail (y = 0.67..0.76 m) so the Sultan steps in gracefully!
    for sx in (-1.0, 1.0):
        # 2:1 Pleasure-Dome banded courses: Nero lower band + Calacatta white stripe + Checker inlay panel + Gold cap rail!
        m.add_box([sx * 0.605, 0.75, 0.0], [0.028, 0.08, 0.85], 'nero_marble', bevel=0.05)
        m.add_box([sx * 0.608, 0.86, 0.0], [0.030, 0.03, 0.85], 'calacatta_white', bevel=0.05)
        m.add_box([sx * 0.605, 0.95, 0.0], [0.028, 0.06, 0.85], 'opal_checker', sub_v=(0.04, 0.58), bevel=0.05)
        m.add_box([sx * 0.615, 1.03, 0.0], [0.036, 0.022, 0.87], 'beaten_gold', sub_v=(0.05, 0.65), bevel=0.08)

    # Rear (-Z) solid banded dado wall
    m.add_box([0.0, 0.75, -0.845], [0.58, 0.08, 0.028], 'nero_marble', bevel=0.05)
    m.add_box([0.0, 0.86, -0.848], [0.58, 0.03, 0.030], 'calacatta_white', bevel=0.05)
    m.add_box([0.0, 0.95, -0.845], [0.58, 0.06, 0.028], 'opal_checker', sub_v=(0.04, 0.58), bevel=0.05)
    m.add_box([0.0, 1.03, -0.855], [0.62, 0.022, 0.036], 'beaten_gold', sub_v=(0.05, 0.65), bevel=0.08)

    # Front (+Z) ceremonial threshold rail with white marble step inlay
    m.add_box([0.0, 0.705, 0.845], [0.58, 0.035, 0.032], 'calacatta_white', bevel=0.08)

    # 3. Plush Crimson & Saffron Silk Interior Throne & Bolsters (around SeatCenterMarker [0, 0.78, -0.06])
    # Royal crimson wheel-brocade throne cushion platform (z = -0.80 .. +0.16)
    m.add_box([0.0, 0.735, -0.32], [0.54, 0.068, 0.48], 'crimson_brocade', bevel=0.28)
    # Tufted saffron-silk upper seat pad right under SeatCenterMarker!
    m.add_box([0.0, 0.805, -0.26], [0.46, 0.028, 0.38], 'saffron_silk', sub_v=(0.04, 0.55), bevel=0.35)
    # Scalloped crimson-and-gold backrest cushion against rear wall
    m.add_box([0.0, 1.04, -0.74], [0.50, 0.24, 0.075], 'crimson_brocade', rot3=rot_x(0.10), bevel=0.32)
    # Twin cylindrical saffron-silk side arm-bolsters w/ gold end-buttons!
    for sx in (-1.0, 1.0):
        m.add_tube([[sx * 0.45, 0.86, -0.62], [sx * 0.45, 0.86, 0.08]],
                   [[0.072, 0.072]] * 2, 'saffron_silk', sub_v=(0.04, 0.55), n_seg=12)
        for z_b in (-0.64, 0.10):
            m.add_box([sx * 0.45, 0.86, z_b], [0.028, 0.028, 0.012], 'beaten_gold', sub_v=(0.05, 0.65), bevel=0.35)

    # 4. 8 Pleasure-Dome Banded Columns (4 corners + 4 mid-flank posts, y = 0.67..1.92 m) w/ gold capitals!
    col_positions = [
        (-0.59, -0.83), (0.59, -0.83), (-0.59, 0.83), (0.59, 0.83),
        (-0.59,  0.02), (0.59,  0.02),
    ]
    for cx, cz in col_positions:
        y_bot = 0.67 if cz > 0.5 else 1.04
        # Base lotus torus
        m.add_tube([[cx, y_bot, cz], [cx, y_bot + 0.07, cz]], [[0.048, 0.048], [0.036, 0.036]], 'beaten_gold', sub_v=(0.05, 0.65), n_seg=10)
        # Nero-black column shaft w/ Calacatta white mid-band ring
        y_mid = 0.5 * (y_bot + 0.07 + 1.84)
        m.add_tube([[cx, y_bot + 0.06, cz], [cx, y_mid - 0.04, cz]], [[0.032, 0.032], [0.030, 0.030]], 'nero_marble', n_seg=10)
        m.add_tube([[cx, y_mid - 0.04, cz], [cx, y_mid + 0.04, cz]], [[0.035, 0.035], [0.035, 0.035]], 'calacatta_white', n_seg=10)
        m.add_tube([[cx, y_mid + 0.04, cz], [cx, 1.84, cz]], [[0.030, 0.030], [0.028, 0.028]], 'nero_marble', n_seg=10)
        # Gilt lotus capital at y = 1.84..1.92 m
        m.add_tube([[cx, 1.84, cz], [cx, 1.89, cz], [cx, 1.93, cz]],
                   [[0.030, 0.030], [0.048, 0.048], [0.054, 0.054]], 'beaten_gold', sub_v=(0.05, 0.65), n_seg=10)

    # 5. Pierced Gilt-Brass Jali Privacy Screens (`harem_lattice`) in Rear Window & Rear Side Bays!
    # Rear window bay (z = -0.835, x in [-0.54..+0.54], y in [1.06..1.78])
    _add_jali_panel(m, [0.0, 1.41, -0.835], [0.0, 0.0, -1.0], [1.0, 0.0, 0.0], 1.08, 0.68)
    # Left & Right rear privacy bays (z in [-0.80..0.00], y in [1.06..1.78])
    for sx in (-1.0, 1.0):
        _add_jali_panel(m, [sx * 0.595, 1.41, -0.405], [sx, 0.0, 0.0], [0.0, 0.0, 1.0], 0.76, 0.68)
        # Upper front transom jali fanlight strip (y in [1.66..1.84], z in [0.04..0.80])
        _add_jali_panel(m, [sx * 0.595, 1.75, 0.415], [sx, 0.0, 0.0], [0.0, 0.0, 1.0], 0.74, 0.17)

    # 6. Cusped Pleasure-Dome Arches & Tied-Back Crimson Silk Curtains on Front (+Z) & Forward Side Bays!
    # Front arched portal header (z = +0.83, y = 1.62..1.90) w/ alternating checker spandrel & visible golden arch!
    m.add_box([0.0, 1.84, 0.83], [0.58, 0.065, 0.026], 'opal_checker', sub_v=(0.04, 0.58), bevel=0.06)
    m.add_torus_arc([0.0, 1.35, 0.845], [0.0, 0.0, 1.0], [0.0, 1.0, 0.0], 0.44, 0.024,
                    0.08 * math.pi, 0.92 * math.pi, 'beaten_gold', sub_v=(0.05, 0.65), n_maj=16, n_min=6)
    # Draped tied-back crimson brocade silk curtains framing the front portal & side viewing bays!
    for sx in (-1.0, 1.0):
        curt_pts = catmull_rom_chain([
            [sx * 0.44, 1.84, 0.82],
            [sx * 0.52, 1.54, 0.82],
            [sx * 0.56, 1.24, 0.81],  # Gathered into gold tie-back cord!
            [sx * 0.54, 0.94, 0.81],
            [sx * 0.52, 0.74, 0.81],
        ], 9)
        curt_rads = [[0.085, 0.028], [0.072, 0.032], [0.042, 0.036], [0.062, 0.032], [0.068, 0.030],
                     [0.045, 0.035], [0.058, 0.030], [0.065, 0.028], [0.052, 0.024]]
        m.add_tube(curt_pts, curt_rads, 'crimson_brocade', n_seg=8)
        m.add_torus_arc([sx * 0.56, 1.24, 0.81], [0.0, 1.0, 0.0], [0.0, 0.0, 1.0], 0.048, 0.010,
                        0.0, 2.0 * math.pi, 'beaten_gold', sub_v=(0.05, 0.65), n_maj=10, n_min=5)


def _add_canopy_dome_and_broken_wheel(m):
    """Scalloped beaten-gold Pleasure-Dome canopy (x in [-0.66, +0.66], z in [-0.90, +0.90]),
    32-gore bulbous lotus dome, and crowning 8-spoked Broken-Wheel imperial finial!"""
    # 1. Banded Architrave & Upturned Scalloped Lotus Eaves Cornice (exact max width x = +/-0.660 m, z = +/-0.900 m!)
    m.add_hollow_frame_ring(1.90, 1.96, 0.625, 0.865, 0.045, 'nero_marble')
    m.add_hollow_frame_ring(1.96, 2.00, 0.645, 0.885, 0.050, 'calacatta_white')
    # Solid vaulted ceiling deck closing top of cab cleanly at y = 2.00..2.05 m (max overhang +/-0.660 x +/-0.900!)
    m.add_box([0.0, 2.025, 0.0], [0.660, 0.026, 0.900], 'beaten_gold', sub_v=(0.05, 0.65), bevel=0.06)

    # Scalloped crimson-and-gold lambrequin valance fringe hanging just under the eaves (y = 1.85..1.92 m)
    for sx in (-1.0, 1.0):
        zs = np.linspace(-0.84, 0.84, 25)
        for k in range(len(zs) - 1):
            zc = 0.5 * (zs[k] + zs[k + 1])
            drop = 0.035 + 0.020 * abs(math.sin(k * 0.8))
            m.add_box([sx * 0.635, 1.90 - 0.5 * drop, zc], [0.010, 0.5 * drop, 0.034], 'saffron_silk', sub_v=(0.64, 0.96), bevel=0.25)
    for sz in (-1.0, 1.0):
        xs = np.linspace(-0.60, 0.60, 17)
        for k in range(len(xs) - 1):
            xc = 0.5 * (xs[k] + xs[k + 1])
            drop = 0.035 + 0.020 * abs(math.sin(k * 0.8))
            m.add_box([xc, 1.90 - 0.5 * drop, sz * 0.875], [0.036, 0.5 * drop, 0.010], 'saffron_silk', sub_v=(0.64, 0.96), bevel=0.25)

    # 2. Carved Lotus-Petal Tambour Drum + 24-Rib Bulbous Beaten-Gold Lotus Dome (y = 2.04..2.66 m)!
    m.add_hollow_frame_ring(2.04, 2.13, 0.46, 0.58, 0.06, 'nero_marble')
    nr, nc = 17, 25
    P = np.zeros((nr, nc, 3), dtype=np.float64)
    UV = np.zeros((nr, nc, 2), dtype=np.float64)
    angs = np.linspace(0.0, 2.0 * math.pi, nc); angs[-1] = 0.0
    for r_i in range(nr):
        u = r_i / float(nr - 1)
        yy = 2.12 + 0.54 * (u ** 0.86)
        bulb = math.sin(math.pi * (0.14 + 0.86 * u)) ** 0.76
        swell = 1.0 + 0.14 * math.exp(-(((u - 0.24) / 0.16) ** 2))
        rx_b = 0.48 * bulb * swell
        rz_b = 0.60 * bulb * swell
        if r_i == nr - 1:
            rx_b, rz_b = 0.002, 0.002
        for c_i, a in enumerate(angs):
            flute = 1.0 + 0.032 * abs(math.cos(12.0 * a)) * math.sin(math.pi * u)
            P[r_i, c_i] = [rx_b * flute * math.sin(a), yy, rz_b * flute * math.cos(a)]
            UV[r_i, c_i] = map_uv('beaten_gold', c_i / 24.0, u, sub_v=(0.04, 0.66))
    m.add_grid(P, UV, closed_u=True, flip=False)

    # 3. Crowning 8-Spoked Broken-Wheel Imperial Finial (y = 2.65..2.94 m)!
    m.add_tube([[0.0, 2.64, 0.0], [0.0, 2.70, 0.0], [0.0, 2.75, 0.0]],
               [[0.09, 0.09], [0.055, 0.055], [0.032, 0.032]], 'cast_bronze', n_seg=12)
    m.add_torus_arc([0.0, 2.77, 0.0], [0.0, 0.0, 1.0], [0.0, 1.0, 0.0], 0.072, 0.012,
                    1.15 * math.pi, 1.85 * math.pi, 'beaten_gold', sub_v=(0.05, 0.65), n_maj=10, n_min=5)
    wc = np.array([0.0, 2.83, 0.0])
    m.add_torus_arc(wc, [0.0, 0.0, 1.0], [0.0, 1.0, 0.0], 0.115, 0.015,
                    0.38 * math.pi, 2.12 * math.pi, 'beaten_gold', sub_v=(0.05, 0.65), n_maj=18, n_min=6)
    m.add_tube([wc - np.array([0, 0, 0.020]), wc + np.array([0, 0, 0.020])],
               [[0.030, 0.030], [0.030, 0.030]], 'opal_checker', sub_v=(0.66, 0.96), n_seg=10)
    for k in range(8):
        ang = k * math.pi / 4.0
        r_len = 0.062 if k == 1 else 0.112
        p_end = wc + np.array([r_len * math.cos(ang), r_len * math.sin(ang), 0.0])
        m.add_tube([wc, p_end], [[0.009, 0.009], [0.008, 0.008]], 'beaten_gold', sub_v=(0.05, 0.65), n_seg=5)


def _add_carrying_poles_and_dragons(m):
    """Twin curved oiled-ash & gilt-bronze dragon-tipped carrying poles:
    Total length exact 3.800 m (z in [-1.900, +1.900]), passing through (x = +/-0.52, y = 1.08, z = +/-1.68)
    at the 4 BearerGrip_FL/FR/RL/RR shoulder sockets!"""
    for sx in (-1.0, 1.0):
        # Cast gilt-bronze lion-bracket sleeves bolted to cab side walls at z = +/-0.64, y = 0.98
        for sz in (-1.0, 1.0):
            m.add_box([sx * 0.56, 0.98, sz * 0.64], [0.048, 0.058, 0.068], 'cast_bronze', bevel=0.20)
            m.add_torus_arc([sx * 0.52, 0.98, sz * 0.72], [0.0, 0.0, 1.0], [0.0, 1.0, 0.0],
                            0.040, 0.010, 0.0, 2.0 * math.pi, 'beaten_gold', sub_v=(0.05, 0.65), n_maj=10, n_min=5)

        # Continuous gracefully cambered ash carrying pole from z = -1.78 to +1.78
        # Passes cleanly through [sx * 0.52, 1.08, +/-1.68] (exact BearerGrip markers)!
        pole_pts = catmull_rom_chain([
            [sx * 0.52, 1.10, -1.78],
            [sx * 0.52, 1.08, -1.68],  # Exact BearerGrip_RL / RR!
            [sx * 0.52, 1.01, -1.18],
            [sx * 0.52, 0.98, -0.64],
            [sx * 0.52, 0.98,  0.00],
            [sx * 0.52, 0.98,  0.64],
            [sx * 0.52, 1.01,  1.18],
            [sx * 0.52, 1.08,  1.68],  # Exact BearerGrip_FL / FR!
            [sx * 0.52, 1.10,  1.78],
        ], 25)
        pole_rads = [[0.032, 0.034] if 3 < i < 21 else [0.029, 0.031] for i in range(25)]
        def pole_v(s, a, pt):
            az = abs(float(pt[2]))
            is_grip = float(smoothstep(1.48, 1.53, az) * (1.0 - smoothstep(1.76, 1.79, az)))
            return 0.30 * (1.0 - is_grip) + 0.82 * is_grip
        m.add_tube(pole_pts, pole_rads, 'ash_timber', sub_v=(0.02, 0.98), n_seg=10,
                   cap_start=False, cap_end=False, v_fn=pole_v)

        # Sculpted Cast Gilt-Bronze Makara / Dragon-Head Pole Finials at all 4 ends (reaching exact z = +/-1.900 m!)
        for sz in (-1.0, 1.0):
            dr_pts = catmull_rom_chain([
                [sx * 0.52, 1.095, sz * 1.76],
                [sx * 0.52, 1.125, sz * 1.82],
                [sx * 0.52, 1.165, sz * 1.87],
                [sx * 0.52, 1.185, sz * 1.890],  # +0.010 cap -> exact z = +/-1.900 m!
            ], 7)
            dr_rads = [[0.036, 0.038], [0.044, 0.048], [0.042, 0.046], [0.036, 0.040],
                       [0.030, 0.032], [0.022, 0.024], [0.014, 0.015]]
            m.add_tube(dr_pts, dr_rads, 'cast_bronze', n_seg=8, cap_start=True, cap_end=True)
            # Swept dragon horns + under-jaw brass ring!
            for hs in (-1.0, 1.0):
                m.add_tube([[sx * 0.52 + hs * 0.022, 1.15, sz * 1.83],
                            [sx * 0.52 + hs * 0.038, 1.21, sz * 1.78]],
                           [[0.010, 0.010], [0.004, 0.004]], 'beaten_gold', sub_v=(0.05, 0.65), n_seg=5)
            m.add_torus_arc([sx * 0.52, 1.09, sz * 1.85], [1.0, 0.0, 0.0], [0.0, 1.0, 0.0],
                            0.026, 0.006, 0.0, 2.0 * math.pi, 'beaten_gold', sub_v=(0.05, 0.65), n_maj=8, n_min=5)


def _build_corner_tassel_meshes(l1=0.14, l2=0.20):
    """Build articulated 2-segment corner silk-and-gold fringe tassel meshes along local +Z:
    - seg1 (Tassel_i): gold suspension cord + Nero/opal bead + gilt lotus bell-cap (z = 0 .. l1)
    - seg2 (Tassel_i_tip): flared crimson & saffron silk fringe skirt bound w/ gold wire (z = 0 .. l2)
    In rest pose, Tassel_i has rotation = rot_x(+pi/2), mapping local +Z straight down -Y!"""
    m1 = StaticMeshAcc()
    m1.add_tube([[0.0, 0.0, 0.0], [0.0, 0.0, l1 * 0.55], [0.0, 0.0, l1]],
                [[0.007, 0.007], [0.022, 0.022], [0.028, 0.028]], 'beaten_gold', sub_v=(0.05, 0.65), n_seg=8)
    m1.add_tube([[0.0, 0.0, l1 * 0.35], [0.0, 0.0, l1 * 0.62]],
                [[0.024, 0.024], [0.024, 0.024]], 'nero_marble', n_seg=8)

    m2 = StaticMeshAcc()
    zs = np.linspace(0.0, l2, 7)
    rads = [[0.026 + 0.024 * (z / l2), 0.026 + 0.024 * (z / l2)] for z in zs]
    rads[-1] = [0.044, 0.044]
    m2.add_tube([[0.0, 0.0, z] for z in zs], rads, 'saffron_silk', sub_v=(0.62, 0.98), n_seg=10)
    m2.add_torus_arc([0.0, 0.0, 0.018], [0.0, 0.0, 1.0], [0.0, 1.0, 0.0],
                     0.029, 0.006, 0.0, 2.0 * math.pi, 'beaten_gold', sub_v=(0.05, 0.65), n_maj=10, n_min=5)
    return m1.finalize(), m2.finalize()


def build():
    albedo_png, normal_png, mr_png = build_palanquin_atlas()

    cab = StaticMeshAcc()
    _add_lion_paw_feet_and_undercarriage(cab)
    _add_cab_body_and_interior(cab)
    _add_canopy_dome_and_broken_wheel(cab)
    _add_carrying_poles_and_dragons(cab)
    P, N, UV, TRI = cab.finalize()

    bmin, bmax = P.min(axis=0), P.max(axis=0)
    assert abs(bmin[1]) < 1e-4, f"Palanquin lion-paw feet not flush on y=0.000 (bmin.y={bmin[1]:.5f})!"
    assert abs((bmax[2] - bmin[2]) - 3.80) < 0.02, f"Pole span {bmax[2]-bmin[2]:.3f} m != 3.80 m!"
    assert abs((bmax[0] - bmin[0]) - 1.32) < 0.02, f"Cab width {bmax[0]-bmin[0]:.3f} m != 1.32 m!"

    seg1_mesh, seg2_mesh = _build_corner_tassel_meshes(l1=0.14, l2=0.20)

    g = glbio.GlbWriter()
    g.j['asset']['generator'] = 'core/charactermodels/tools/build_xanadu_palanquin.py'
    g.j['images'] = [
        {'bufferView': g.view(albedo_png), 'mimeType': 'image/png', 'name': 'palanquin_albedo'},
        {'bufferView': g.view(normal_png), 'mimeType': 'image/png', 'name': 'palanquin_normal'},
        {'bufferView': g.view(mr_png),     'mimeType': 'image/png', 'name': 'palanquin_mr'},
    ]
    g.j['samplers'] = [{'magFilter': 9729, 'minFilter': 9987, 'wrapS': 10497, 'wrapT': 10497}]
    g.j['textures'] = [
        {'sampler': 0, 'source': 0},
        {'sampler': 0, 'source': 1},
        {'sampler': 0, 'source': 2},
    ]
    g.j['materials'] = [{
        'name': 'XanaduPalanquinPBR',
        'pbrMetallicRoughness': {
            'baseColorTexture': {'index': 0},
            'metallicRoughnessTexture': {'index': 2},
            'metallicFactor': 1.0,
            'roughnessFactor': 1.0,
        },
        'normalTexture': {'index': 1, 'scale': 1.0},
        'doubleSided': False,
    }]

    def emit_mesh(mname, mtuple):
        Pm, Nm, UVm, TRIm = mtuple
        idx_dt = np.uint16 if len(Pm) < 65536 else np.uint32
        return {
            'name': mname,
            'primitives': [{
                'attributes': {
                    'POSITION':   g.acc(Pm, 'VEC3', 34962, minmax=True),
                    'NORMAL':     g.acc(Nm, 'VEC3', 34962),
                    'TEXCOORD_0': g.acc(UVm, 'VEC2', 34962),
                },
                'indices': g.acc(TRIm.reshape(-1).astype(idx_dt), 'SCALAR', 34963),
                'material': 0,
            }],
        }

    meshes = [
        emit_mesh('PalanquinBody_Mesh', (P, N, UV, TRI)),
        emit_mesh('TasselUpper_Mesh', seg1_mesh),
        emit_mesh('TasselTip_Mesh', seg2_mesh),
    ]

    # Scene Hierarchy under PalanquinRoot [0, 0, 0]
    nodes = [
        {'name': 'PalanquinRoot', 'translation': [0.0, 0.0, 0.0], 'children': []},
        {'name': 'PalanquinBody', 'mesh': 0},
        {'name': 'SeatCenterMarker', 'translation': [0.0, 0.78, -0.06], 'extras': {'marker': 'seat_center'}},
        {'name': 'BearerGrip_FL',    'translation': [ 0.52, 1.08,  1.68], 'extras': {'marker': 'bearer_grip', 'corner': 'FL'}},
        {'name': 'BearerGrip_FR',    'translation': [-0.52, 1.08,  1.68], 'extras': {'marker': 'bearer_grip', 'corner': 'FR'}},
        {'name': 'BearerGrip_RL',    'translation': [ 0.52, 1.08, -1.68], 'extras': {'marker': 'bearer_grip', 'corner': 'RL'}},
        {'name': 'BearerGrip_RR',    'translation': [-0.52, 1.08, -1.68], 'extras': {'marker': 'bearer_grip', 'corner': 'RR'}},
    ]
    nodes[0]['children'].extend([1, 2, 3, 4, 5, 6])

    # 4 Dynamic 3-node Corner Silk-and-Gold Fringe Tassels (Tassel_0..3 -> Tassel_0..3_tip)
    # Rest rotation rot_x(+pi/2) maps local +Z (0..l1..l1+l2) straight down world -Y!
    q_down = [round(float(x), 7) for x in glbio.mat_quat(rot_x(0.5 * math.pi))]
    tassel_corners = [
        (0, [ 0.62, 1.92,  0.86]),  # Front-Left eave
        (1, [-0.62, 1.92,  0.86]),  # Front-Right eave
        (2, [ 0.62, 1.92, -0.86]),  # Rear-Left eave
        (3, [-0.62, 1.92, -0.86]),  # Rear-Right eave
    ]
    tassel_root_indices = []
    tassel_tip_indices = []
    for idx, pos_xyz in tassel_corners:
        root_i = len(nodes)
        tip_i = root_i + 1
        tassel_root_indices.append(root_i)
        tassel_tip_indices.append(tip_i)
        nodes.append({
            'name': f"Tassel_{idx}",
            'mesh': 1,
            'translation': pos_xyz,
            'rotation': q_down,
            'children': [tip_i],
            'extras': {'l1': 0.14, 'l2': 0.20},
        })
        nodes.append({
            'name': f"Tassel_{idx}_tip",
            'mesh': 2,
            'translation': [0.0, 0.0, 0.14],
        })
        nodes[0]['children'].append(root_i)

    # Seamless 2.20 s ceremonial bearer-stride tassel sway animation (`carry_sway`)
    dur = 2.20
    times = np.linspace(0.0, dur, 45, dtype=np.float32)
    t_acc = g.acc(times, 'SCALAR', minmax=True)
    samplers, channels = [], []
    for k in range(4):
        q_r_list, q_t_list = [], []
        ph_off = k * 0.45
        for t in times:
            ang = 2.0 * math.pi * (t / dur) + ph_off
            R_r = rot_x(0.5 * math.pi + 0.11 * math.sin(ang)) @ rot_y(0.07 * math.cos(ang))
            R_t = rot_x(0.14 * math.sin(ang - 0.65)) @ rot_y(0.09 * math.cos(ang - 0.65))
            qr = glbio.mat_quat(R_r)
            qt = glbio.mat_quat(R_t)
            if q_r_list and np.dot(q_r_list[-1], qr) < 0:
                qr = -qr
            if q_t_list and np.dot(q_t_list[-1], qt) < 0:
                qt = -qt
            q_r_list.append(qr)
            q_t_list.append(qt)
        q_r_list[-1] = q_r_list[0].copy() if np.dot(q_r_list[-1], q_r_list[0]) >= 0 else -q_r_list[0].copy()
        q_t_list[-1] = q_t_list[0].copy() if np.dot(q_t_list[-1], q_t_list[0]) >= 0 else -q_t_list[0].copy()
        samplers.append({'input': t_acc, 'output': g.acc(np.array(q_r_list, dtype=np.float32), 'VEC4'), 'interpolation': 'LINEAR'})
        channels.append({'sampler': len(samplers) - 1, 'target': {'node': tassel_root_indices[k], 'path': 'rotation'}})
        samplers.append({'input': t_acc, 'output': g.acc(np.array(q_t_list, dtype=np.float32), 'VEC4'), 'interpolation': 'LINEAR'})
        channels.append({'sampler': len(samplers) - 1, 'target': {'node': tassel_tip_indices[k], 'path': 'rotation'}})

    g.j['nodes'] = nodes
    g.j['meshes'] = meshes
    g.j['animations'] = [{'name': 'carry_sway', 'samplers': samplers, 'channels': channels, 'extras': {'loop': True}}]
    g.j['scenes'] = [{'name': 'XanaduPalanquin', 'nodes': [0]}]
    g.j['scene'] = 0

    glb_bytes = g.bytes()
    out_pieces = os.path.join(CHAR_DIR, 'pieces', 'vehicles', 'xanadu_palanquin.glb')
    out_godot = os.path.join(REPO_ROOT, 'godot', 'data', 'vehicles', 'xanadu_palanquin.glb')
    for p in (out_pieces, out_godot):
        os.makedirs(os.path.dirname(p), exist_ok=True)
        with open(p, 'wb') as fh:
            fh.write(glb_bytes)

    tot_tris = len(TRI) + 4 * (len(seg1_mesh[3]) + len(seg2_mesh[3]))
    print(f"Built xanadu_palanquin.glb: {tot_tris} tris | "
          f"x=[{bmin[0]:+.3f}..{bmax[0]:+.3f}]m ({bmax[0]-bmin[0]:.3f}m W) | "
          f"y=[{bmin[1]:+.4f}..{bmax[1]:+.3f}]m | "
          f"z=[{bmin[2]:+.3f}..{bmax[2]:+.3f}]m ({bmax[2]-bmin[2]:.3f}m L) | "
          f"{len(glb_bytes) / (1024*1024):.2f} MiB")


if __name__ == '__main__':
    build()
