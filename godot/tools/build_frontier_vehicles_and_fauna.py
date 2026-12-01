#!/usr/bin/env python3
"""Build Tier 3B & 3C Frontier Vehicles, Watercraft, Artillery & Rigged Endemic Fauna:
  1. godot/data/vehicles/frontier_barges_wagons_artillery.glb (<= 3.5 MiB, 8 Articulated Vehicles)
  2. godot/data/vehicles/frontier_endemic_fauna_rigged.glb    (<= 3.5 MiB, 14 Skeleton3D Species)

Strict Ownership Compliance:
  - Writes ONLY the two .glb files above.
  - Does NOT touch fauna_rigged.glb, xanadu_palanquin.glb, build_fauna_rigged.py, or catalog files.

Coordinate Convention: 1.0 unit = 1.00 m, +Y Up, +Z Forward, y = 0.000 m Ground / Keel base.
"""

from __future__ import annotations

import io
import json
import math
import os
import struct
from dataclasses import dataclass, field
from pathlib import Path
from typing import Callable, Dict, List, Optional, Tuple

import numpy as np
from PIL import Image, ImageDraw

REPO_ROOT = Path(__file__).resolve().parents[2]
MAT_LIB_DIR = REPO_ROOT / "core" / "materials" / "library"
MAT_PAT_DIR = REPO_ROOT / "core" / "materials" / "patterns"
OUT_VEHICLES_GLB = REPO_ROOT / "godot" / "data" / "vehicles" / "frontier_barges_wagons_artillery.glb"
OUT_FAUNA_GLB = REPO_ROOT / "godot" / "data" / "vehicles" / "frontier_endemic_fauna_rigged.glb"

TAU = 2.0 * math.pi


# ==============================================================================
# Shared Math & glTF 2.0 Binary Writer
# ==============================================================================

def normalize(v) -> np.ndarray:
    v = np.asarray(v, dtype=np.float64)
    n = float(np.linalg.norm(v))
    return v / n if n > 1e-12 else v


def rot_x(a: float) -> np.ndarray:
    c, s = math.cos(a), math.sin(a)
    return np.array([[1.0, 0.0, 0.0], [0.0, c, -s], [0.0, s, c]], dtype=np.float64)


def rot_y(a: float) -> np.ndarray:
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, 0.0, s], [0.0, 1.0, 0.0], [-s, 0.0, c]], dtype=np.float64)


def rot_z(a: float) -> np.ndarray:
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, -s, 0.0], [s, c, 0.0], [0.0, 0.0, 1.0]], dtype=np.float64)


def smoothstep(edge0: float, edge1: float, x):
    t = np.clip((x - edge0) / max(edge1 - edge0, 1e-9), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def mat_quat(m: np.ndarray) -> np.ndarray:
    t = float(np.trace(m))
    if t > 0.0:
        s = math.sqrt(t + 1.0) * 2.0
        q = np.array([(m[2, 1] - m[1, 2]) / s, (m[0, 2] - m[2, 0]) / s, (m[1, 0] - m[0, 1]) / s, 0.25 * s])
    else:
        i = int(np.argmax(np.diag(m)))
        if i == 0:
            s = math.sqrt(max(1e-12, 1.0 + m[0, 0] - m[1, 1] - m[2, 2])) * 2.0
            q = np.array([0.25 * s, (m[0, 1] + m[1, 0]) / s, (m[0, 2] + m[2, 0]) / s, (m[2, 1] - m[1, 2]) / s])
        elif i == 1:
            s = math.sqrt(max(1e-12, 1.0 + m[1, 1] - m[0, 0] - m[2, 2])) * 2.0
            q = np.array([(m[0, 1] + m[1, 0]) / s, 0.25 * s, (m[1, 2] + m[2, 1]) / s, (m[0, 2] - m[2, 0]) / s])
        else:
            s = math.sqrt(max(1e-12, 1.0 + m[2, 2] - m[0, 0] - m[1, 1])) * 2.0
            q = np.array([(m[0, 2] + m[2, 0]) / s, (m[1, 2] + m[2, 1]) / s, 0.25 * s, (m[1, 0] - m[0, 1]) / s])
    return q / max(1e-12, float(np.linalg.norm(q)))


def catmull_rom(pts, n_samples: int) -> np.ndarray:
    pts = np.asarray(pts, dtype=np.float64)
    m = len(pts) - 1
    ts = np.linspace(0.0, float(m), n_samples)
    out = np.zeros((n_samples, pts.shape[1]), dtype=np.float64)
    for idx, f in enumerate(ts):
        k = min(m - 1, max(0, int(math.floor(f))))
        u = f - k
        p0, p1, p2, p3 = pts[max(0, k - 1)], pts[k], pts[k + 1], pts[min(m, k + 2)]
        u2, u3 = u * u, u * u * u
        out[idx] = 0.5 * (
            2.0 * p1 + (-p0 + p2) * u
            + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * u2
            + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * u3
        )
    return out


def _fbm(h: int, w: int, freqs: List[Tuple[int, int, float]], seed: int) -> np.ndarray:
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
            grid[y0, x0] * (1.0 - wy) * (1.0 - wx)
            + grid[y0, x1] * (1.0 - wy) * wx
            + grid[y1, x0] * wy * (1.0 - wx)
            + grid[y1, x1] * wy * wx
        )
        acc += amp * val
        tot += amp
    return acc / max(tot, 1e-9)


def _encode_jpg(arr: np.ndarray, quality: int = 91) -> bytes:
    im = Image.fromarray(np.round(np.clip(arr, 0.0, 1.0) * 255.0).astype(np.uint8), mode="RGB")
    buf = io.BytesIO()
    im.save(buf, format="JPEG", quality=quality, subsampling=2, optimize=True)
    return buf.getvalue()


def _height_to_normal_and_orm(height: np.ndarray, rough: np.ndarray, metal: np.ndarray, strength: float = 2.4):
    dh_dx = np.roll(height, -1, axis=1) - np.roll(height, 1, axis=1)
    dh_dy = np.roll(height, -1, axis=0) - np.roll(height, 1, axis=0)
    nx, ny = -dh_dx * strength, -dh_dy * strength
    nz = np.ones_like(nx)
    nlen = np.sqrt(nx * nx + ny * ny + nz * nz)
    nrm_rgb = np.stack([(nx / nlen) * 0.5 + 0.5, (ny / nlen) * 0.5 + 0.5, (nz / nlen) * 0.5 + 0.5], axis=-1)
    orm_rgb = np.stack([np.ones_like(rough), np.clip(rough, 0.04, 1.0), np.clip(metal, 0.0, 1.0)], axis=-1)
    return nrm_rgb, orm_rgb


class GlbBuilder:
    def __init__(self, generator: str):
        self.blobs: List[bytes] = []
        self.size = 0
        self.j: Dict = {
            "asset": {"version": "2.0", "generator": generator},
            "bufferViews": [],
            "accessors": [],
            "buffers": [],
        }

    def view(self, data: bytes, target: Optional[int] = None) -> int:
        pad = (-self.size) % 4
        if pad:
            self.blobs.append(b"\x00" * pad)
            self.size += pad
        v = {"buffer": 0, "byteOffset": self.size, "byteLength": len(data)}
        if target is not None:
            v["target"] = target
        self.j["bufferViews"].append(v)
        self.blobs.append(data)
        self.size += len(data)
        return len(self.j["bufferViews"]) - 1

    def acc(self, arr: np.ndarray, kind: str, target: Optional[int] = None,
            normalized: bool = False, minmax: bool = False) -> int:
        arr = np.ascontiguousarray(arr)
        if np.issubdtype(arr.dtype, np.floating):
            assert np.all(np.isfinite(arr)), f"Non-finite values in {kind}!"
        ct = {
            np.dtype(np.float32): 5126,
            np.dtype(np.uint8): 5121,
            np.dtype(np.uint16): 5123,
            np.dtype(np.uint32): 5125,
        }[arr.dtype]
        a = {
            "bufferView": self.view(arr.tobytes(), target),
            "componentType": ct,
            "count": int(len(arr)),
            "type": kind,
        }
        if normalized:
            a["normalized"] = True
        if minmax and len(arr) > 0:
            flat = arr.reshape(len(arr), -1)
            a["min"] = [float(x) for x in flat.min(axis=0)]
            a["max"] = [float(x) for x in flat.max(axis=0)]
        self.j["accessors"].append(a)
        return len(self.j["accessors"]) - 1

    def to_bytes(self) -> bytes:
        bin_blob = b"".join(self.blobs)
        bin_blob += b"\x00" * ((-len(bin_blob)) % 4)
        self.j["buffers"] = [{"byteLength": len(bin_blob)}]
        js = json.dumps(self.j, separators=(",", ":"), allow_nan=False).encode("utf-8")
        js += b" " * ((-len(js)) % 4)
        total = 12 + 8 + len(js) + 8 + len(bin_blob)
        out = struct.pack("<III", 0x46546C67, 2, total)
        out += struct.pack("<II", len(js), 0x4E4F534A) + js
        out += struct.pack("<II", len(bin_blob), 0x004E4942) + bin_blob
        return out


# ==============================================================================
# PART 3B: FRONTIER BARGES, WAGONS & ARTILLERY (8 Articulated Vehicles)
# ==============================================================================

VEH_TILES: Dict[str, Tuple[float, float, float, float]] = {
    # 4x3 Atlas (1024x768)
    "monsoon_teak":   (0.00, 0.00, 0.25, 0.3333),  # Oiled dark monsoon-teak barge planking & deck
    "jj_lotus_paint": (0.25, 0.00, 0.50, 0.3333),  # Ochre, turquoise & vermilion lotus hull bands
    "sail_oilskin":   (0.50, 0.00, 0.75, 0.3333),  # Top: cream/saffron lateen sail; Bot: ochre Yuni oilskin tilt
    "gilt_silk_jj":   (0.75, 0.00, 1.00, 0.3333),  # Top: beaten imperial gold dome; Bot: saffron/crimson silk
    "ard_tin_bronze": (0.00, 0.3333, 0.25, 0.6667),  # Cast tin-bronze culverin, Urnes relief & cask hoops
    "larch_oak":      (0.25, 0.3333, 0.50, 0.6667),  # Top: highland larch carriage/raft logs; Bot: charred oak staves
    "wrought_iron":   (0.50, 0.3333, 0.75, 0.6667),  # Forged iron tyres, hub bands, brake shoes & chains
    "tiebele_chev":   (0.75, 0.3333, 1.00, 0.6667),  # Yuni Tiebele black/white/red-ochre chevron sideboards
    "hyperbamboo":    (0.00, 0.6667, 0.25, 1.00),  # Quantized green-gold Cut hyperbamboo w/ waxy node rings
    "marble_alabast": (0.25, 0.6667, 0.50, 1.00),  # White Dilihan contact-marble & translucent alabaster cargo
    "coal_tarpaulin": (0.50, 0.6667, 0.75, 1.00),  # Top: Kolkrika anthracite coal; Bot: oiled canvas tarpaulin/sacks
    "copper_rope":    (0.75, 0.6667, 1.00, 1.00),  # Top: Koppardal copper ingots; Bot: braided hemp rope & lotus
}


def map_veh_uv(tile: str, u, v, sub_v=(0.0, 1.0)) -> np.ndarray:
    u0, v0, u1, v1 = VEH_TILES[tile]
    pu, pv = 0.008, 0.010
    au0, au1 = u0 + pu, u1 - pu
    av0, av1 = v0 + pv, v1 - pv
    sv0 = av0 + (av1 - av0) * sub_v[0]
    sv1 = av0 + (av1 - av0) * sub_v[1]
    uu = au0 + np.clip(u, 0.0, 1.0) * (au1 - au0)
    vv = sv0 + np.clip(v, 0.0, 1.0) * (sv1 - sv0)
    return np.stack([uu, vv], axis=-1)


def build_vehicle_atlas() -> Tuple[bytes, bytes, bytes]:
    W, H = 1024, 768
    tw, th = 256, 256
    albedo = np.zeros((H, W, 3), dtype=np.float64)
    height = np.zeros((H, W), dtype=np.float64)
    rough = np.full((H, W), 0.60, dtype=np.float64)
    metal = np.zeros((H, W), dtype=np.float64)

    yy = np.linspace(0.0, 1.0, th)[:, None]
    xx = np.linspace(0.0, 1.0, tw)[None, :]

    def put(col: int, row: int, alb, hgt, rgh, met=None):
        y0, x0 = row * th, col * tw
        albedo[y0:y0 + th, x0:x0 + tw] = np.clip(alb, 0.01, 0.99)
        height[y0:y0 + th, x0:x0 + tw] = hgt
        rough[y0:y0 + th, x0:x0 + tw] = np.clip(rgh, 0.04, 0.99)
        if met is not None:
            metal[y0:y0 + th, x0:x0 + tw] = np.clip(met, 0.0, 1.0)

    f_wood = _fbm(th, tw, [(6, 48, 0.65), (16, 96, 0.35)], 4101)
    f_gen = _fbm(th, tw, [(16, 16, 0.55), (36, 36, 0.45)], 4102)
    weave = 0.5 + 0.25 * np.sin(xx * TAU * 36.0) + 0.25 * np.sin(yy * TAU * 36.0)

    # (0,0) monsoon_teak: Rich oiled dark teak planks w/ caulked seams
    planks = 1.0 - 0.35 * np.exp(-(((np.sin(yy * math.pi * 8.0)) / 0.05) ** 2))
    grain = 0.5 + 0.5 * np.sin(yy * TAU * 10.0 + 3.0 * f_wood)
    teak = np.array([0.34, 0.20, 0.11])[None, None, :] * (0.76 + 0.38 * grain[:, :, None]) * planks[:, :, None]
    put(0, 0, teak, 0.45 * grain * planks, 0.44 + 0.14 * (1.0 - planks))

    # (1,0) jj_lotus_paint: Ochre, turquoise & vermilion painted hull frieze w/ lotus petals
    im_lp = Image.new("RGB", (tw, th), (208, 146, 44))
    dr = ImageDraw.Draw(im_lp)
    dr.rectangle([0, 0, tw, 64], fill=(28, 128, 134))
    dr.rectangle([0, 64, tw, 84], fill=(228, 174, 52))
    dr.rectangle([0, 84, tw, 172], fill=(178, 42, 34))
    dr.rectangle([0, 172, tw, 192], fill=(228, 174, 52))
    dr.rectangle([0, 192, tw, th], fill=(28, 128, 134))
    for lx in range(24, tw, 48):
        dr.ellipse([lx - 14, 102, lx + 14, 154], fill=(238, 198, 86), outline=(248, 236, 206), width=2)
    lp_arr = (np.asarray(im_lp, dtype=np.float64) / 255.0) * (0.88 + 0.20 * f_wood[:, :, None])
    put(1, 0, lp_arr, 0.35 * f_wood, np.full((th, tw), 0.48))

    # (2,0) sail_oilskin: Top (0..0.52) sun-bleached lateen sailcloth w/ saffron seam bands; Bot (0.52..1) ochre oilskin
    sail_seam = 1.0 - 0.18 * np.exp(-(((np.sin(xx * math.pi * 10.0)) / 0.06) ** 2))
    stripe_s = ((yy > 0.18) & (yy < 0.25)).astype(np.float64)
    sail_c = (
        np.array([0.90, 0.85, 0.73])[None, None, :] * (1.0 - stripe_s[:, :, None])
        + np.array([0.86, 0.46, 0.12])[None, None, :] * stripe_s[:, :, None]
    ) * sail_seam[:, :, None] * (0.90 + 0.16 * weave[:, :, None])
    oil_c = np.array([0.74, 0.50, 0.19])[None, None, :] * (0.82 + 0.28 * f_gen[:, :, None]) * (0.92 + 0.12 * weave[:, :, None])
    w_oil = smoothstep(0.50, 0.55, yy)
    put(2, 0, sail_c * (1.0 - w_oil)[:, :, None] + oil_c * w_oil[:, :, None],
        0.55 * weave, 0.78 * (1.0 - w_oil) + 0.46 * w_oil)

    # (3,0) gilt_silk_jj: Top (0..0.48) beaten gold dome; Bot (0.48..1.0) saffron & crimson silk brocade
    gilt_c = np.array([0.90, 0.72, 0.24])[None, None, :] * (0.88 + 0.20 * f_gen[:, :, None])
    silk_band = 0.5 + 0.5 * np.sin(xx * TAU * 6.0)
    silk_c = (
        np.array([0.78, 0.14, 0.18])[None, None, :] * (1.0 - 0.45 * silk_band[:, :, None])
        + np.array([0.92, 0.62, 0.12])[None, None, :] * (0.45 * silk_band[:, :, None])
    ) * (0.88 + 0.18 * weave[:, :, None])
    w_slk = smoothstep(0.46, 0.51, yy)
    put(3, 0, gilt_c * (1.0 - w_slk)[:, :, None] + silk_c * w_slk[:, :, None],
        0.35 * f_gen * (1.0 - w_slk) + 0.50 * weave * w_slk,
        0.22 * (1.0 - w_slk) + 0.54 * w_slk, 0.94 * (1.0 - w_slk) + 0.15 * w_slk)

    # (0,1) ard_tin_bronze: Cast sulfur-free tin-bronze w/ Urnes scroll band & slight verdigris crevice
    scroll = 0.5 + 0.5 * np.sin(xx * TAU * 8.0 + 1.8 * np.sin(yy * TAU * 4.0))
    brz_base = np.array([0.74, 0.54, 0.25])[None, None, :] * (0.82 + 0.30 * f_gen[:, :, None])
    verd = smoothstep(0.76, 0.94, 1.0 - f_gen) * 0.25
    brz_alb = brz_base * (1.0 - verd[:, :, None]) + np.array([0.26, 0.52, 0.44])[None, None, :] * verd[:, :, None]
    put(0, 1, brz_alb, 0.45 * f_gen + 0.25 * scroll, 0.28 + 0.24 * verd, 0.90 * (1.0 - verd))

    # (1,1) larch_oak: Top (0..0.52) golden highland larch/fir logs; Bot (0.52..1.0) charred oak cooperage staves
    larch_c = np.array([0.56, 0.41, 0.24])[None, None, :] * (0.80 + 0.34 * grain[:, :, None])
    stave_s = 1.0 - 0.42 * np.exp(-(((np.sin(xx * math.pi * 12.0)) / 0.05) ** 2))
    oak_c = np.array([0.28, 0.18, 0.11])[None, None, :] * (0.76 + 0.36 * grain[:, :, None]) * stave_s[:, :, None]
    w_oak = smoothstep(0.50, 0.55, yy)
    put(1, 1, larch_c * (1.0 - w_oak)[:, :, None] + oak_c * w_oak[:, :, None],
        0.50 * grain, 0.58 * (1.0 - w_oak) + 0.66 * w_oak)

    # (2,1) wrought_iron: Hammered dark wrought iron w/ warm forge scale
    iron_c = np.array([0.21, 0.21, 0.23])[None, None, :] * (0.80 + 0.36 * f_gen[:, :, None])
    put(2, 1, iron_c, 0.45 * f_gen, 0.42 + 0.14 * f_gen, np.full((th, tw), 0.86))

    # (3,1) tiebele_chev: Yuni Tiebele black/chalk-white/red-ochre geometric chevron sideboards
    im_tb = Image.new("RGB", (tw, th), (168, 72, 36))
    dtb = ImageDraw.Draw(im_tb)
    dtb.rectangle([0, 0, tw, 36], fill=(28, 26, 26))
    dtb.rectangle([0, th - 36, tw, th], fill=(28, 26, 26))
    for cx in range(-32, tw + 64, 64):
        dtb.polygon([(cx, 210), (cx + 32, 52), (cx + 64, 210), (cx + 48, 210), (cx + 32, 92), (cx + 16, 210)],
                    fill=(236, 228, 212), outline=(24, 22, 22), width=3)
    tb_arr = (np.asarray(im_tb, dtype=np.float64) / 255.0) * (0.86 + 0.22 * f_wood[:, :, None])
    put(3, 1, tb_arr, 0.35 * f_wood, np.full((th, tw), 0.62))

    # (0,2) hyperbamboo: Quantized Cut giant bamboo culm (jade-olive w/ crisp dark node & white waxy band)
    node_d = np.minimum(np.abs(yy - 0.33), np.abs(yy - 0.67))
    waxy = np.exp(-(((node_d - 0.025) / 0.016) ** 2))
    dark_n = np.exp(-((node_d / 0.010) ** 2))
    bam_base = np.array([0.44, 0.56, 0.36])[None, None, :] * (0.86 + 0.22 * f_wood[:, :, None])
    bam_alb = bam_base * (1.0 - 0.45 * dark_n[:, :, None]) + np.array([0.84, 0.86, 0.78])[None, None, :] * (0.45 * waxy[:, :, None])
    put(0, 2, bam_alb, 0.30 * f_wood + 0.45 * dark_n, 0.34 + 0.14 * waxy)

    # (1,2) marble_alabast: Veined white Dilihan contact-marble & translucent alabaster
    vein = np.exp(-(((np.sin((xx * 2.1 + yy * 1.7 + 1.6 * f_gen) * math.pi)) / 0.07) ** 2))
    mrb_c = np.array([0.91, 0.89, 0.85])[None, None, :] * (1.0 - 0.24 * vein[:, :, None]) + np.array([0.58, 0.56, 0.52])[None, None, :] * (0.24 * vein[:, :, None])
    put(1, 2, mrb_c, 0.20 * f_gen, 0.26 + 0.10 * vein)

    # (2,2) coal_tarpaulin: Top (0..0.48) glossy Kolkrika anthracite coal; Bot (0.48..1.0) burlap sacks & tarpaulin
    facets = 0.5 + 0.5 * np.sin(xx * 28.0 + 4.0 * f_gen) * np.cos(yy * 28.0 - 4.0 * f_gen)
    coal_c = np.array([0.075, 0.078, 0.088])[None, None, :] * (0.70 + 0.65 * facets[:, :, None])
    tarp_c = np.array([0.42, 0.39, 0.31])[None, None, :] * (0.82 + 0.28 * weave[:, :, None])
    w_tp = smoothstep(0.46, 0.51, yy)
    put(2, 2, coal_c * (1.0 - w_tp)[:, :, None] + tarp_c * w_tp[:, :, None],
        0.75 * facets * (1.0 - w_tp) + 0.55 * weave * w_tp,
        0.22 * (1.0 - w_tp) + 0.80 * w_tp, 0.25 * (1.0 - w_tp))

    # (3,2) copper_rope: Top (0..0.45) stamped Koppardal copper ingots; Mid (0.45..0.75) hemp rope; Bot (0.75..1) pink lotus
    cop_c = np.array([0.82, 0.45, 0.24])[None, None, :] * (0.86 + 0.24 * f_gen[:, :, None])
    braid = 0.5 + 0.5 * np.sin((xx * 12.0 + yy * 28.0) * TAU)
    rope_c = np.array([0.66, 0.55, 0.37])[None, None, :] * (0.78 + 0.34 * braid[:, :, None])
    lotus_c = np.array([0.90, 0.48, 0.60])[None, None, :] * (0.85 + 0.22 * f_gen[:, :, None])
    w_mid = smoothstep(0.43, 0.47, yy) * (1.0 - smoothstep(0.73, 0.77, yy))
    w_bot = smoothstep(0.75, 0.79, yy)
    w_top = np.clip(1.0 - w_mid - w_bot, 0.0, 1.0)
    put(3, 2, cop_c * w_top[:, :, None] + rope_c * w_mid[:, :, None] + lotus_c * w_bot[:, :, None],
        0.35 * f_gen * w_top + 0.75 * braid * w_mid + 0.40 * f_gen * w_bot,
        0.26 * w_top + 0.84 * w_mid + 0.52 * w_bot, 0.90 * w_top)

    nrm_rgb, orm_rgb = _height_to_normal_and_orm(height, rough, metal, 2.4)
    return _encode_jpg(albedo, 92), _encode_jpg(nrm_rgb, 91), _encode_jpg(orm_rgb, 91)


class RigidMeshAcc:
    def __init__(self, uv_fn=map_veh_uv):
        self.uv_fn = uv_fn
        self.pos: List[np.ndarray] = []
        self.nrm: List[np.ndarray] = []
        self.uv: List[np.ndarray] = []
        self.tri: List[np.ndarray] = []
        self.v_count = 0

    def add_grid(self, P: np.ndarray, UV: np.ndarray, closed_u: bool = False, flip: bool = False):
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
        pole_mask = nlen[..., 0] < 1e-9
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

    def add_box(self, center, half_xyz, tile: str, sub_v=(0.0, 1.0), rot3: Optional[np.ndarray] = None, bevel: float = 0.06):
        ctr = np.asarray(center, dtype=np.float64)
        hx, hy, hz = half_xyz
        R = np.eye(3) if rot3 is None else np.asarray(rot3, dtype=np.float64)
        b = min(bevel, 0.40)
        c_pts = [
            (-1 + b, 1), (1 - b, 1), (1, 1 - b), (1, -1 + b),
            (1 - b, -1), (-1 + b, -1), (-1, -1 + b), (-1, 1 - b), (-1 + b, 1),
        ]
        rows_y = [(-1.0, 0.002), (-0.97, 0.93), (-1.0 + b * 0.6, 1.0), (1.0 - b * 0.6, 1.0), (0.97, 0.93), (1.0, 0.002)]
        nr, nc = len(rows_y), len(c_pts)
        P = np.zeros((nr, nc, 3), dtype=np.float64)
        UV = np.zeros((nr, nc, 2), dtype=np.float64)
        for r_i, (yf, sf) in enumerate(rows_y):
            vv = (yf + 1.0) * 0.5
            for c_i, (xf, zf) in enumerate(c_pts):
                lp = np.array([xf * hx * sf, yf * hy, zf * hz * sf])
                P[r_i, c_i] = ctr + R @ lp
                UV[r_i, c_i] = self.uv_fn(tile, c_i / float(nc - 1), vv, sub_v=sub_v)
        self.add_grid(P, UV, closed_u=True, flip=False)

    def add_tube(self, centers, radii_xy, tile: str, sub_v=(0.0, 1.0), n_seg: int = 12,
                 cap_start: bool = True, cap_end: bool = True, up_hint=(0.0, 1.0, 0.0)):
        centers = np.asarray(centers, dtype=np.float64)
        radii_xy = np.asarray(radii_xy, dtype=np.float64)
        if radii_xy.ndim == 1:
            radii_xy = np.stack([radii_xy, radii_xy], axis=-1)
        m = len(centers)
        tangents = np.zeros_like(centers)
        if m == 2:
            tangents[0] = tangents[1] = normalize(centers[1] - centers[0])
        else:
            tangents[1:-1] = centers[2:] - centers[:-2]
            tangents[0] = centers[1] - centers[0]
            tangents[-1] = centers[-1] - centers[-2]
            for i in range(m):
                tangents[i] = normalize(tangents[i])

        normals = np.zeros_like(centers)
        binormals = np.zeros_like(centers)
        up0 = normalize(np.asarray(up_hint, dtype=np.float64))
        if abs(float(np.dot(tangents[0], up0))) > 0.94:
            up0 = np.array([0.0, 0.0, 1.0]) if abs(tangents[0][2]) < 0.8 else np.array([1.0, 0.0, 0.0])
        b0 = normalize(np.cross(up0, tangents[0]))
        n0 = normalize(np.cross(tangents[0], b0))
        normals[0], binormals[0] = n0, b0
        for i in range(1, m):
            tp, tc = tangents[i - 1], tangents[i]
            ax = np.cross(tp, tc)
            al = float(np.linalg.norm(ax))
            if al > 1e-7:
                ang = math.acos(float(np.clip(np.dot(tp, tc), -1.0, 1.0)))
                k = ax / al
                ca, sa = math.cos(ang), math.sin(ang)
                np_v = normals[i - 1]
                nc_v = np_v * ca + np.cross(k, np_v) * sa + k * np.dot(k, np_v) * (1.0 - ca)
            else:
                nc_v = normals[i - 1]
            normals[i] = normalize(nc_v)
            binormals[i] = normalize(np.cross(normals[i], tc))

        rows_c, rows_r, rows_n, rows_b, rows_u = [], [], [], [], []
        if cap_start:
            d0 = 0.25 * float(np.mean(radii_xy[0]))
            rows_c.append(centers[0] - tangents[0] * d0); rows_r.append(radii_xy[0] * 0.01)
            rows_n.append(normals[0]); rows_b.append(binormals[0]); rows_u.append(0.0)
            rows_c.append(centers[0] - tangents[0] * (0.3 * d0)); rows_r.append(radii_xy[0] * 0.82)
            rows_n.append(normals[0]); rows_b.append(binormals[0]); rows_u.append(0.0)
        for i in range(m):
            rows_c.append(centers[i]); rows_r.append(radii_xy[i])
            rows_n.append(normals[i]); rows_b.append(binormals[i])
            rows_u.append(i / max(1.0, float(m - 1)))
        if cap_end:
            d1 = 0.25 * float(np.mean(radii_xy[-1]))
            rows_c.append(centers[-1] + tangents[-1] * (0.3 * d1)); rows_r.append(radii_xy[-1] * 0.82)
            rows_n.append(normals[-1]); rows_b.append(binormals[-1]); rows_u.append(1.0)
            rows_c.append(centers[-1] + tangents[-1] * d1); rows_r.append(radii_xy[-1] * 0.01)
            rows_n.append(normals[-1]); rows_b.append(binormals[-1]); rows_u.append(1.0)

        nr, nc = len(rows_c), n_seg + 1
        P = np.zeros((nr, nc, 3), dtype=np.float64)
        UV = np.zeros((nr, nc, 2), dtype=np.float64)
        angs = np.linspace(0.0, TAU, nc); angs[-1] = 0.0
        for r in range(nr):
            s = rows_u[r]
            rx, ry = rows_r[r]
            ctr, nn, bb = rows_c[r], rows_n[r], rows_b[r]
            for c_i, a in enumerate(angs):
                P[r, c_i] = ctr + bb * (rx * math.sin(a)) + nn * (ry * math.cos(a))
                UV[r, c_i] = self.uv_fn(tile, c_i / float(n_seg), s, sub_v=sub_v)
        self.add_grid(P, UV, closed_u=True, flip=True)

    def add_cyl(self, p0, p1, r0: float, r1: float, tile: str, sub_v=(0.0, 1.0), n_seg: int = 12):
        self.add_tube([p0, p1], [[r0, r0], [r1, r1]], tile, sub_v=sub_v, n_seg=n_seg)

    def add_ellipsoid(self, center, radii, tile: str, sub_v=(0.0, 1.0), n_lat: int = 10, n_lon: int = 14,
                      rot3: Optional[np.ndarray] = None):
        ctr = np.asarray(center, dtype=np.float64)
        rx, ry, rz = radii
        R = np.eye(3) if rot3 is None else np.asarray(rot3, dtype=np.float64)
        thetas = np.linspace(0.0, math.pi, n_lat + 1)
        phis = np.linspace(0.0, TAU, n_lon + 1); phis[-1] = 0.0
        P = np.zeros((n_lat + 1, n_lon + 1, 3), dtype=np.float64)
        UV = np.zeros((n_lat + 1, n_lon + 1, 2), dtype=np.float64)
        for i, th in enumerate(thetas):
            st, ct = math.sin(th), math.cos(th)
            for j, ph in enumerate(phis):
                lp = np.array([rx * st * math.sin(ph), ry * ct, rz * st * math.cos(ph)])
                P[i, j] = ctr + R @ lp
                UV[i, j] = self.uv_fn(tile, j / float(n_lon), i / float(n_lat), sub_v=sub_v)
        self.add_grid(P, UV, closed_u=True, flip=False)

    def add_spoked_wheel(self, radius: float, width: float, n_spokes: int, wood_tile: str,
                         wood_sub=(0.0, 0.48), rim_tile: str = "wrought_iron"):
        """Spoked iron-tyred wheel centered at local (0, 0, 0) with axle along X."""
        n_ring = max(20, n_spokes * 2)
        angs = np.linspace(0.0, TAU, n_ring + 1); angs[-1] = 0.0
        r_in = radius * 0.86
        # Iron tyre + wooden felloe ring (4-point cross-section swept around X)
        prof = [
            (-width * 0.50, radius),
            ( width * 0.50, radius),
            ( width * 0.44, r_in),
            (-width * 0.44, r_in),
            (-width * 0.50, radius),
        ]
        P_rim = np.zeros((n_ring + 1, len(prof), 3), dtype=np.float64)
        UV_rim = np.zeros((n_ring + 1, len(prof), 2), dtype=np.float64)
        for r_i, a in enumerate(angs):
            cy, cz = math.cos(a), math.sin(a)
            for c_i, (px, pr) in enumerate(prof):
                P_rim[r_i, c_i] = np.array([px, pr * cy, pr * cz])
                t_use = rim_tile if c_i in (0, 1, 4) else wood_tile
                UV_rim[r_i, c_i] = self.uv_fn(t_use, c_i / 4.0, r_i / float(n_ring),
                                              sub_v=(0.0, 1.0) if t_use == rim_tile else wood_sub)
        self.add_grid(P_rim, UV_rim, closed_u=True, flip=True)
        # Hub & iron hub-bands
        self.add_cyl((-width * 0.85, 0.0, 0.0), (width * 0.85, 0.0, 0.0), radius * 0.16, radius * 0.16, wood_tile, sub_v=wood_sub, n_seg=12)
        self.add_cyl((-width * 0.92, 0.0, 0.0), (-width * 0.72, 0.0, 0.0), radius * 0.175, radius * 0.175, rim_tile, n_seg=12)
        self.add_cyl(( width * 0.72, 0.0, 0.0), ( width * 0.92, 0.0, 0.0), radius * 0.175, radius * 0.175, rim_tile, n_seg=12)
        # Spokes
        for k in range(n_spokes):
            a = k * TAU / n_spokes
            p1 = (0.0, math.cos(a) * radius * 0.13, math.sin(a) * radius * 0.13)
            p2 = (0.0, math.cos(a) * (r_in + 0.015), math.sin(a) * (r_in + 0.015))
            self.add_cyl(p1, p2, radius * 0.032, radius * 0.024, wood_tile, sub_v=wood_sub, n_seg=6)

    def add_double_sided_sheet(self, P_front: np.ndarray, tile: str, sub_v=(0.0, 1.0), thickness: float = 0.014):
        nr, nc, _ = P_front.shape
        UV = np.zeros((nr, nc, 2), dtype=np.float64)
        for r in range(nr):
            for c in range(nc):
                UV[r, c] = self.uv_fn(tile, c / max(1.0, float(nc - 1)), r / max(1.0, float(nr - 1)), sub_v=sub_v)
        self.add_grid(P_front, UV, closed_u=False, flip=False)
        # Offset back face slightly along normal to eliminate single-sheet Z-fighting
        d1 = np.zeros_like(P_front); d2 = np.zeros_like(P_front)
        d1[1:-1] = P_front[2:] - P_front[:-2]; d1[0] = P_front[1] - P_front[0]; d1[-1] = P_front[-1] - P_front[-2]
        d2[:, 1:-1] = P_front[:, 2:] - P_front[:, :-2]; d2[:, 0] = P_front[:, 1] - P_front[:, 0]; d2[:, -1] = P_front[:, -1] - P_front[:, -2]
        N = np.cross(d2, d1)
        N /= np.maximum(np.linalg.norm(N, axis=-1, keepdims=True), 1e-9)
        self.add_grid(P_front - N * thickness, UV, closed_u=False, flip=True)

    def add_cask(self, center, length: float, r_end: float, r_belly: float, axis: str = "x"):
        """Bronze-hooped charred oak hogshead / firkin (`clay=0` Ardent signature!)."""
        ctr = np.asarray(center, dtype=np.float64)
        us = np.linspace(-0.5, 0.5, 7)
        pts, rads = [], []
        for u in us:
            rr = r_end + (r_belly - r_end) * math.cos(u * math.pi)
            d = u * length
            p = ctr + (np.array([d, 0, 0]) if axis == "x" else (np.array([0, d, 0]) if axis == "y" else np.array([0, 0, d])))
            pts.append(p)
            rads.append([rr, rr])
        self.add_tube(pts, rads, "larch_oak", sub_v=(0.54, 0.98), n_seg=14)
        for hu in (-0.38, -0.16, 0.16, 0.38):
            hr = r_end + (r_belly - r_end) * math.cos(hu * math.pi) + 0.008
            d0, d1 = (hu - 0.025) * length, (hu + 0.025) * length
            if axis == "x":
                p0, p1 = ctr + [d0, 0, 0], ctr + [d1, 0, 0]
            elif axis == "y":
                p0, p1 = ctr + [0, d0, 0], ctr + [0, d1, 0]
            else:
                p0, p1 = ctr + [0, 0, d0], ctr + [0, 0, d1]
            self.add_cyl(p0, p1, hr, hr, "ard_tin_bronze", n_seg=14)

    def finalize(self) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
        P = np.concatenate(self.pos, axis=0).astype(np.float32)
        N = np.concatenate(self.nrm, axis=0).astype(np.float32)
        UV = np.concatenate(self.uv, axis=0).astype(np.float32)
        TRI = np.concatenate(self.tri, axis=0).astype(np.uint32)
        return P, N, UV, TRI


def make_collider_box(half_xyz, center_xyz) -> Tuple[np.ndarray, np.ndarray, np.ndarray]:
    """Watertight 24-vertex 12-triangle convex box collider with face normals for `-convcolonly` nodes."""
    hx, hy, hz = half_xyz
    cx, cy, cz = center_xyz
    faces = [
        ([(+hx, -hy, +hz), (+hx, -hy, -hz), (+hx, +hy, -hz), (+hx, +hy, +hz)], (1.0, 0.0, 0.0)),
        ([(-hx, -hy, -hz), (-hx, -hy, +hz), (-hx, +hy, +hz), (-hx, +hy, -hz)], (-1.0, 0.0, 0.0)),
        ([(-hx, +hy, +hz), (+hx, +hy, +hz), (+hx, +hy, -hz), (-hx, +hy, -hz)], (0.0, 1.0, 0.0)),
        ([(-hx, -hy, -hz), (+hx, -hy, -hz), (+hx, -hy, +hz), (-hx, -hy, +hz)], (0.0, -1.0, 0.0)),
        ([(-hx, -hy, +hz), (+hx, -hy, +hz), (+hx, +hy, +hz), (-hx, +hy, +hz)], (0.0, 0.0, 1.0)),
        ([(+hx, -hy, -hz), (-hx, -hy, -hz), (-hx, +hy, -hz), (+hx, +hy, -hz)], (0.0, 0.0, -1.0)),
    ]
    P = np.array([v for f, _ in faces for v in f], dtype=np.float32) + np.array([cx, cy, cz], dtype=np.float32)
    N = np.array([n for _, n in faces for _ in range(4)], dtype=np.float32)
    k = np.arange(6, dtype=np.uint16) * 4
    TRI = np.column_stack([k, k + 1, k + 2, k, k + 2, k + 3]).reshape(-1)
    return P, N, TRI


@dataclass
class VNode:
    name: str
    translation: Tuple[float, float, float] = (0.0, 0.0, 0.0)
    rotation: Tuple[float, float, float, float] = (0.0, 0.0, 0.0, 1.0)
    mesh: Optional[Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]] = None
    collider: Optional[Tuple[np.ndarray, np.ndarray, np.ndarray]] = None
    children: List["VNode"] = field(default_factory=list)
    extras: Optional[Dict] = None


def _build_barge_hull_shell(acc: RigidMeshAcc, length: float, beam: float, depth: float, sheer: float, paint_band: bool = True):
    """Lofted shallow-draft hull resting flush on y = 0.000 m with recessed open hold & painted sheer strake."""
    nz = 17
    us = np.linspace(-1.0, 1.0, nz)
    # Cross-section stations from port gunwale -> port chine -> flat keel -> stbd chine -> stbd gunwale -> deck lip
    prof_u = [
        (-1.00, 1.00), (-1.04, 0.72), (-0.82, 0.14), (-0.45, 0.00),
        ( 0.45, 0.00), ( 0.82, 0.14), ( 1.04, 0.72), ( 1.00, 1.00),
        ( 0.84, 0.98), ( 0.78, 0.34), (-0.78, 0.34), (-0.84, 0.98), (-1.00, 1.00),
    ]
    P = np.zeros((nz, len(prof_u), 3), dtype=np.float64)
    UV = np.zeros((nz, len(prof_u), 2), dtype=np.float64)
    half_L, half_B = 0.5 * length, 0.5 * beam
    for r_i, u in enumerate(us):
        # Taper bow (+1) sharper than stern (-1)
        b_fac = max(0.06, float(1.0 - (abs(u) ** (2.1 if u > 0 else 2.5))))
        y_sheer = sheer * (u * u) * (1.25 if u > 0 else 0.85)
        z = u * half_L
        for c_i, (xf, yf) in enumerate(prof_u):
            # Keel lifts slightly at bow/stern rocker while midships sits flat on y = 0.000 m!
            rocker = 0.32 * depth * max(0.0, abs(u) - 0.58) / 0.42
            y = rocker + yf * (depth + y_sheer - rocker)
            P[r_i, c_i] = np.array([xf * half_B * b_fac, y, z])
            use_paint = paint_band and (c_i in (0, 1, 6, 7, 12))
            UV[r_i, c_i] = map_veh_uv("jj_lotus_paint" if use_paint else "monsoon_teak",
                                      c_i / float(len(prof_u) - 1), (u + 1.0) * 0.5)
    acc.add_grid(P, UV, closed_u=True, flip=True)


def build_8_frontier_vehicles() -> List[VNode]:
    vehicles: List[VNode] = []

    # --------------------------------------------------------------------------
    # 1. `jj_trough_lateen_barge_25t` (16.0 m L x 4.4 m beam x 9.5 m mast)
    # --------------------------------------------------------------------------
    b1 = RigidMeshAcc()
    _build_barge_hull_shell(b1, length=15.6, beam=4.22, depth=1.28, sheer=0.52, paint_band=True)
    # Foredeck, side gangways, and carved gilt-lotus stempost reaching z = +8.00 m!
    b1.add_box((0.0, 1.30, 5.80), (1.35, 0.08, 1.55), "monsoon_teak")
    b1.add_tube([(0.0, 1.15, 7.10), (0.0, 1.85, 7.72), (0.0, 2.48, 7.96)],
                [[0.18, 0.22], [0.14, 0.16], [0.10, 0.10]], "jj_lotus_paint", n_seg=10)
    b1.add_ellipsoid((0.0, 2.58, 7.96), (0.18, 0.24, 0.18), "gilt_silk_jj", sub_v=(0.02, 0.44))
    # Aft monsoon-teak & saffron deckhouse (`z = -6.6..-3.0 m`)
    b1.add_box((0.0, 1.95, -4.80), (1.42, 0.72, 1.80), "monsoon_teak", bevel=0.05)
    b1.add_box((0.0, 2.74, -4.80), (1.56, 0.10, 1.95), "jj_lotus_paint", bevel=0.08)
    for sx in (-1.43, 1.43):
        for wz in (-5.6, -4.8, -4.0):
            b1.add_box((sx, 2.04, wz), (0.04, 0.28, 0.24), "gilt_silk_jj", sub_v=(0.02, 0.44))
    # Stepped raked mainmast rising to exact y = 9.50 m + standing shrouds!
    b1.add_cyl((0.0, 0.42, 0.80), (0.0, 9.50, 0.55), 0.14, 0.075, "monsoon_teak", n_seg=14)
    for sx in (-1.92, 1.92):
        for sz in (-0.6, 1.8):
            b1.add_cyl((sx, 1.32, sz), (0.0, 7.80, 0.60), 0.018, 0.014, "copper_rope", sub_v=(0.46, 0.72), n_seg=6)

    # Cargo hold `Slot_Cargo_Alabaster`: corded Dilihan contact-marble & alabaster blocks
    c1 = RigidMeshAcc()
    for bx, bz, bh in ((-0.58, 1.9, 0.44), (0.58, 1.9, 0.40), (-0.54, 0.1, 0.46), (0.54, 0.1, 0.42), (0.0, -1.5, 0.48)):
        c1.add_box((bx, 0.44 + bh, bz), (0.46, bh, 0.66), "marble_alabast", bevel=0.05)
        c1.add_box((bx, 0.44 + bh, bz), (0.48, 0.04, 0.68), "copper_rope", sub_v=(0.46, 0.72))

    # `Pivot_Rudder` at (0.0, 0.85, -7.65) (reaches z = -8.00 m -> exact 16.0 m L!)
    rud1 = RigidMeshAcc()
    rud1.add_box((0.0, -0.22, -0.18), (0.05, 0.58, 0.17), "monsoon_teak")
    rud1.add_tube([(0.0, 0.42, -0.05), (0.0, 0.68, 0.95)], [[0.045, 0.045], [0.032, 0.032]], "jj_lotus_paint", n_seg=8)

    # `Pivot_LateenYard` at (0.0, 6.45, 0.62): 13.4 m sweeping lateen yardarm + billowing triangular sail!
    yd1 = RigidMeshAcc()
    p_tack = np.array([0.0, -3.95, 5.85])
    p_peak = np.array([0.0,  2.85, -5.25])
    yd1.add_tube([p_tack, (0.0, -0.40, 0.20), p_peak], [[0.055, 0.055], [0.095, 0.095], [0.048, 0.048]], "hyperbamboo", n_seg=10)
    # Billowing triangular lateen sail grid (u along yard, v down toward sheet clew at (-0.45, -4.45, -4.40))
    p_clew = np.array([0.38, -4.45, -4.35])
    nr_s, nc_s = 9, 11
    Psail = np.zeros((nr_s, nc_s, 3), dtype=np.float64)
    for ri in range(nr_s):
        sv = ri / float(nr_s - 1)
        for ci in range(nc_s):
            su = ci / float(nc_s - 1)
            yard_pt = p_tack * (1.0 - su) + p_peak * su
            edge_pt = p_tack * (1.0 - su) + p_clew * su
            pt = yard_pt * (1.0 - sv) + edge_pt * sv
            belly = 0.62 * math.sin(math.pi * su) * math.sin(math.pi * (0.15 + 0.85 * sv))
            pt[0] += belly
            Psail[ri, ci] = pt
    yd1.add_double_sided_sheet(Psail, "sail_oilskin", sub_v=(0.02, 0.48), thickness=0.016)

    vehicles.append(VNode(
        "jj_trough_lateen_barge_25t",
        children=[
            VNode("HullBody", mesh=b1.finalize()),
            VNode("HullCollider-convcolonly", collider=make_collider_box((2.15, 0.95, 7.80), (0.0, 0.95, 0.0))),
            VNode("Slot_Cargo_Alabaster", mesh=c1.finalize()),
            VNode("Pivot_Rudder", translation=(0.0, 0.85, -7.65), mesh=rud1.finalize()),
            VNode("Pivot_LateenYard", translation=(0.0, 6.45, 0.62), mesh=yd1.finalize()),
        ],
    ))

    # --------------------------------------------------------------------------
    # 2. `jj_kulam_lotus_punt` (4.8 m L x 1.2 m W x 1.95 m H)
    # --------------------------------------------------------------------------
    b2 = RigidMeshAcc()
    _build_barge_hull_shell(b2, length=4.80, beam=1.18, depth=0.42, sheer=0.22, paint_band=True)
    # Woven arched bamboo sun-canopy over midships (`y` up to 1.95 m)
    nr_c, nc_c = 7, 9
    Pcan = np.zeros((nr_c, nc_c, 3), dtype=np.float64)
    for ri, zc in enumerate(np.linspace(-0.95, 0.95, nr_c)):
        for ci, ang in enumerate(np.linspace(-1.25, 1.25, nc_c)):
            Pcan[ri, ci] = np.array([0.56 * math.sin(ang), 1.32 + 0.62 * math.cos(ang), zc])
    b2.add_double_sided_sheet(Pcan, "sail_oilskin", sub_v=(0.02, 0.48), thickness=0.012)
    for sx in (-0.49, 0.49):
        for sz in (-0.88, 0.88):
            b2.add_cyl((sx, 0.36, sz), (sx, 1.52, sz), 0.024, 0.020, "hyperbamboo", n_seg=8)
    # 3 Woven lotus harvest baskets w/ pink lotus buds
    for bz in (-1.25, 0.0, 1.15):
        b2.add_cyl((0.0, 0.16, bz), (0.0, 0.50, bz), 0.22, 0.27, "copper_rope", sub_v=(0.46, 0.72), n_seg=12)
        for lx, lz in ((-0.08, -0.06), (0.09, 0.05), (0.0, 0.08)):
            b2.add_ellipsoid((lx, 0.55, bz + lz), (0.09, 0.11, 0.09), "copper_rope", sub_v=(0.78, 0.98))

    pole2 = RigidMeshAcc()
    pole2.add_cyl((0.0, 0.0, -1.70), (0.0, 0.0, 1.70), 0.022, 0.018, "hyperbamboo", n_seg=8)
    pole2.add_cyl((0.0, 0.0, 1.65), (0.0, 0.0, 1.82), 0.028, 0.010, "ard_tin_bronze", n_seg=8)

    vehicles.append(VNode(
        "jj_kulam_lotus_punt",
        children=[
            VNode("HullBody", mesh=b2.finalize()),
            VNode("HullCollider-convcolonly", collider=make_collider_box((0.58, 0.35, 2.35), (0.0, 0.35, 0.0))),
            VNode("Pivot_PuntPole", translation=(0.52, 0.56, 0.10), mesh=pole2.finalize()),
        ],
    ))

    # --------------------------------------------------------------------------
    # 3. `jj_royal_state_howdah_cart` (5.4 m L x 2.6 m W x 3.8 m H)
    # --------------------------------------------------------------------------
    b3 = RigidMeshAcc()
    # Ornate stepped teak & gilt carriage bed (`z in [-2.20, +1.25]`) + rear rest-skid touching y = 0.02 m
    b3.add_box((0.0, 0.82, -0.45), (1.02, 0.12, 1.72), "monsoon_teak", bevel=0.06)
    b3.add_box((0.0, 0.96, -0.45), (1.08, 0.06, 1.78), "jj_lotus_paint", bevel=0.08)
    b3.add_cyl((-1.28, 0.78, -0.25), (1.28, 0.78, -0.25), 0.065, 0.065, "wrought_iron", n_seg=12)
    # Saffron & crimson silk throne cushions + pierced gilt jali side balustrades
    b3.add_box((0.0, 1.14, -0.55), (0.86, 0.14, 1.15), "gilt_silk_jj", sub_v=(0.52, 0.98), bevel=0.18)
    for sx in (-0.98, 0.98):
        b3.add_box((sx, 1.32, -0.45), (0.04, 0.32, 1.48), "gilt_silk_jj", sub_v=(0.02, 0.44))
    b3.add_box((0.0, 1.36, -2.08), (0.98, 0.36, 0.05), "gilt_silk_jj", sub_v=(0.02, 0.44))
    # 6 Carved jharokha columns supporting scalloped beaten-gold lotus dome + Three-Wheels finial (y = 3.80 m!)
    for sx in (-0.92, 0.92):
        for sz in (-1.85, -0.45, 0.95):
            b3.add_cyl((sx, 1.00, sz), (sx, 2.58, sz), 0.055, 0.045, "gilt_silk_jj", sub_v=(0.02, 0.44), n_seg=10)
            # Draped crimson/saffron silk curtain swags
            b3.add_cyl((sx, 2.46, sz), (sx * 0.96, 1.72, sz), 0.09, 0.05, "gilt_silk_jj", sub_v=(0.52, 0.98), n_seg=8)
    b3.add_box((0.0, 2.64, -0.45), (1.12, 0.09, 1.62), "jj_lotus_paint", bevel=0.10)
    b3.add_ellipsoid((0.0, 2.95, -0.45), (0.92, 0.56, 1.18), "gilt_silk_jj", sub_v=(0.02, 0.44), n_lat=12, n_lon=18)
    b3.add_cyl((0.0, 3.45, -0.45), (0.0, 3.80, -0.45), 0.045, 0.012, "gilt_silk_jj", sub_v=(0.02, 0.44), n_seg=10)
    b3.add_ellipsoid((0.0, 3.66, -0.45), (0.14, 0.14, 0.04), "gilt_silk_jj", sub_v=(0.02, 0.44), n_lat=8, n_lon=12)
    # Forward curved double-bullock pole & carved cross-yoke reaching z = +3.20 m (total 5.40 m L!)
    b3.add_tube([(0.0, 0.78, 1.15), (0.0, 0.88, 2.25), (0.0, 1.04, 3.12)],
                [[0.075, 0.075], [0.062, 0.062], [0.052, 0.052]], "monsoon_teak", n_seg=10)
    b3.add_cyl((-0.95, 1.06, 3.10), (0.95, 1.06, 3.10), 0.055, 0.055, "jj_lotus_paint", n_seg=10)

    w3_l, w3_r = RigidMeshAcc(), RigidMeshAcc()
    w3_l.add_spoked_wheel(radius=0.78, width=0.11, n_spokes=12, wood_tile="jj_lotus_paint", wood_sub=(0.0, 1.0), rim_tile="ard_tin_bronze")
    w3_r.add_spoked_wheel(radius=0.78, width=0.11, n_spokes=12, wood_tile="jj_lotus_paint", wood_sub=(0.0, 1.0), rim_tile="ard_tin_bronze")

    vehicles.append(VNode(
        "jj_royal_state_howdah_cart",
        children=[
            VNode("CarriageBody", mesh=b3.finalize()),
            VNode("ChassisCollider-convcolonly", collider=make_collider_box((1.12, 1.35, 1.75), (0.0, 1.45, -0.45))),
            VNode("Pivot_Wheel_L", translation=( 1.19, 0.78, -0.25), mesh=w3_l.finalize()),
            VNode("Pivot_Wheel_R", translation=(-1.19, 0.78, -0.25), mesh=w3_r.finalize()),
            VNode("DraftYokeHitch", translation=(0.0, 1.06, 3.12), extras={"hitch": "double_yoke"}),
        ],
    ))

    # --------------------------------------------------------------------------
    # 4. `ard_wheeled_bronze_mountain_gun` (1.45 m W x 2.90 m L x 1.25 m H)
    # --------------------------------------------------------------------------
    b4 = RigidMeshAcc()
    # Split highland larch trail cheeks + iron axle-tree (`x in [-0.725, +0.725]`, `z in [-1.55, +1.35]`)
    for sx in (-0.19, 0.19):
        b4.add_tube([(sx, 0.84, 0.42), (sx, 0.62, -0.25), (sx * 0.65, 0.34, -0.86)],
                    [[0.055, 0.115], [0.050, 0.095], [0.045, 0.065]], "larch_oak", sub_v=(0.02, 0.48), n_seg=8)
    b4.add_cyl((-0.71, 0.53, 0.30), (0.71, 0.53, 0.30), 0.052, 0.052, "wrought_iron", n_seg=12)
    b4.add_box((0.0, 0.64, 0.05), (0.22, 0.06, 0.24), "larch_oak", sub_v=(0.02, 0.48))
    # Bronze elevating screw under breech
    b4.add_cyl((0.0, 0.66, 0.02), (0.0, 0.84, 0.02), 0.022, 0.022, "ard_tin_bronze", n_seg=10)

    w4_l, w4_r = RigidMeshAcc(), RigidMeshAcc()
    w4_l.add_spoked_wheel(radius=0.53, width=0.075, n_spokes=10, wood_tile="larch_oak", wood_sub=(0.02, 0.48))
    w4_r.add_spoked_wheel(radius=0.53, width=0.075, n_spokes=10, wood_tile="larch_oak", wood_sub=(0.02, 0.48))

    # `Pivot_BarrelElevation` at (0.0, 0.88, 0.32): MC-06 Cast Tin-Bronze Mountain Culverin + Dolphin Handles!
    brl4 = RigidMeshAcc()
    z_prof = [-0.58, -0.50, -0.42, -0.10, 0.25, 0.68, 0.96, 1.03]
    r_prof = [ 0.042, 0.098, 0.118, 0.108, 0.094, 0.078, 0.098, 0.076]
    brl4.add_tube([(0.0, 0.0, z) for z in z_prof], [[r, r] for r in r_prof], "ard_tin_bronze", n_seg=18)
    # Recessed dark bore mouth + trunnions + twin arched bronze dolphin lifting handles on top of barrel!
    brl4.add_cyl((0.0, 0.0, 0.99), (0.0, 0.0, 1.032), 0.052, 0.052, "wrought_iron", n_seg=14)
    brl4.add_cyl((-0.24, 0.0, 0.0), (0.24, 0.0, 0.0), 0.042, 0.042, "ard_tin_bronze", n_seg=10)
    for sx in (-0.052, 0.052):
        brl4.add_tube([(sx, 0.095, -0.08), (sx, 0.185, 0.04), (sx, 0.090, 0.16)],
                      [[0.016, 0.016], [0.022, 0.022], [0.015, 0.015]], "ard_tin_bronze", n_seg=8)
    # Sight crest reaching y_world = 0.88 + 0.37 = 1.25 m (or ammunition limber banner pole / rammers)
    brl4.add_cyl((0.24, -0.12, -0.45), (0.24, -0.12, 0.92), 0.018, 0.018, "larch_oak", sub_v=(0.02, 0.48), n_seg=8)
    brl4.add_cyl((0.24, -0.12, 0.86), (0.24, -0.12, 1.00), 0.044, 0.042, "copper_rope", sub_v=(0.46, 0.72), n_seg=10)

    # `Pivot_LimberPin` at (0.0, 0.34, -0.84): Detachable bronze-bound oak/larch ammunition limber chest!
    lim4 = RigidMeshAcc()
    lim4.add_cyl((0.0, 0.0, 0.04), (0.0, 0.24, 0.04), 0.024, 0.024, "ard_tin_bronze", n_seg=8)
    lim4.add_box((0.0, 0.46, -0.34), (0.46, 0.28, 0.28), "larch_oak", sub_v=(0.54, 0.98), bevel=0.06)
    lim4.add_box((0.0, 0.76, -0.34), (0.48, 0.05, 0.30), "ard_tin_bronze", bevel=0.08)
    # Garron/mule limber shafts + bronze elevation quadrant finial reaching y_world = 1.25 m
    lim4.add_box((0.0, 0.86, -0.34), (0.38, 0.05, 0.06), "ard_tin_bronze")
    for sx in (-0.36, 0.36):
        lim4.add_cyl((sx, 0.26, -0.12), (sx, 0.34, -0.71), 0.032, 0.026, "larch_oak", sub_v=(0.02, 0.48), n_seg=8)
    lim4.add_box((0.0, -0.17, -0.38), (0.10, 0.17, 0.08), "larch_oak", sub_v=(0.02, 0.48))

    vehicles.append(VNode(
        "ard_wheeled_bronze_mountain_gun",
        children=[
            VNode("CarriageBody", mesh=b4.finalize()),
            VNode("ChassisCollider-convcolonly", collider=make_collider_box((0.68, 0.56, 1.38), (0.0, 0.56, -0.10))),
            VNode("Pivot_Wheel_L", translation=( 0.65, 0.53, 0.30), mesh=w4_l.finalize()),
            VNode("Pivot_Wheel_R", translation=(-0.65, 0.53, 0.30), mesh=w4_r.finalize()),
            VNode("Pivot_BarrelElevation", translation=(0.0, 0.88, 0.32), mesh=brl4.finalize(), children=[
                VNode("MuzzleMarker", translation=(0.0, 0.0, 1.03), extras={"muzzle": True}),
            ]),
            VNode("Pivot_LimberPin", translation=(0.0, 0.34, -0.84), mesh=lim4.finalize()),
        ],
    ))

    # --------------------------------------------------------------------------
    # 5. `fc_narrow_wynd_cask_dray` (1.48 m W x 3.20 m L x 1.55 m H)
    # --------------------------------------------------------------------------
    b5 = RigidMeshAcc()
    # Narrow-gauge 1.48 m wide Ardent cooperage ladder-dray (`x in [-0.74, +0.74]`, `z in [-1.45, +1.75]`)
    for sx in (-0.48, 0.48):
        b5.add_box((sx, 0.54, -0.15), (0.055, 0.065, 1.30), "larch_oak", sub_v=(0.02, 0.48))
        b5.add_cyl((sx, 0.56, 1.05), (sx * 0.82, 0.72, 1.74), 0.042, 0.032, "larch_oak", sub_v=(0.02, 0.48), n_seg=8)
        b5.add_cyl((sx + (0.10 if sx > 0 else -0.10), 0.92, -0.15),
                   (sx + (0.10 if sx > 0 else -0.10), 0.92, 0.95), 0.032, 0.032, "larch_oak", sub_v=(0.02, 0.48), n_seg=8)
    for rz in np.linspace(-1.32, 0.98, 6):
        b5.add_box((0.0, 0.60, float(rz)), (0.56, 0.032, 0.09), "larch_oak", sub_v=(0.02, 0.48))
    b5.add_cyl((-0.72, 0.46, -0.12), (0.72, 0.46, -0.12), 0.046, 0.046, "wrought_iron", n_seg=10)
    b5.add_box((0.0, 0.27, 0.96), (0.42, 0.27, 0.06), "wrought_iron")
    # 5 Bronze-hooped charred oak scotch hogsheads (`clay=0` cooperage!) stacked to y = 1.55 m!
    for cz in (-0.96, -0.14, 0.68):
        b5.add_cask((0.0, 0.94, cz), length=0.88, r_end=0.26, r_belly=0.32, axis="x")
    for cz in (-0.55, 0.27):
        b5.add_cask((0.0, 1.25, cz), length=0.84, r_end=0.24, r_belly=0.30, axis="x")

    w5_l, w5_r = RigidMeshAcc(), RigidMeshAcc()
    w5_l.add_spoked_wheel(radius=0.46, width=0.075, n_spokes=10, wood_tile="larch_oak", wood_sub=(0.02, 0.48))
    w5_r.add_spoked_wheel(radius=0.46, width=0.075, n_spokes=10, wood_tile="larch_oak", wood_sub=(0.02, 0.48))

    vehicles.append(VNode(
        "fc_narrow_wynd_cask_dray",
        children=[
            VNode("DrayBody", mesh=b5.finalize()),
            VNode("ChassisCollider-convcolonly", collider=make_collider_box((0.70, 0.75, 1.50), (0.0, 0.76, 0.05))),
            VNode("Pivot_Wheels", translation=(0.0, 0.46, -0.12), children=[
                VNode("Pivot_Wheel_L", translation=( 0.66, 0.0, 0.0), mesh=w5_l.finalize()),
                VNode("Pivot_Wheel_R", translation=(-0.66, 0.0, 0.0), mesh=w5_r.finalize()),
            ]),
        ],
    ))

    # --------------------------------------------------------------------------
    # 6. `fc_koppardal_timber_raft` (3.6 m W x 11.5 m L x 0.9 m H)
    # --------------------------------------------------------------------------
    b6 = RigidMeshAcc()
    # 11 full-length Koppardal fir & larch logs (`x in [-1.80, +1.80]`, `z in [-5.75, +5.75]`, resting at y=0.00 m!)
    for idx_l, lx in enumerate(np.linspace(-1.62, 1.62, 11)):
        z_len = 5.72 - 0.16 * (idx_l % 2)
        b6.add_cyl((float(lx), 0.17, -z_len), (float(lx), 0.17, z_len), 0.17, 0.155, "larch_oak", sub_v=(0.02, 0.48), n_seg=10)
    # 4 heavy cross-boom binders + hemp rope lashings
    for bz in (-4.40, -1.55, 1.55, 4.40):
        b6.add_cyl((-1.78, 0.37, bz), (1.78, 0.37, bz), 0.085, 0.085, "larch_oak", sub_v=(0.02, 0.48), n_seg=10)
        for lx in (-1.30, -0.45, 0.45, 1.30):
            b6.add_box((lx, 0.37, bz), (0.12, 0.11, 0.12), "copper_rope", sub_v=(0.46, 0.72))
    # Midships raised timber deck cradle + stacked Koppardal copper ingots & lashed tarpaulin (apex y = 0.90 m!)
    b6.add_box((0.0, 0.46, 0.0), (1.10, 0.06, 2.05), "larch_oak", sub_v=(0.54, 0.98))
    for ix in (-0.55, 0.0, 0.55):
        for iz in (-1.2, -0.4, 0.4, 1.2):
            b6.add_box((ix, 0.58, iz), (0.20, 0.07, 0.32), "copper_rope", sub_v=(0.02, 0.42), bevel=0.10)
    b6.add_box((0.0, 0.76, 0.0), (0.88, 0.14, 1.45), "coal_tarpaulin", sub_v=(0.52, 0.98), bevel=0.22)
    # Cast-bronze sweep-oar thole stanchions fore & aft
    for bz in (-4.40, 4.40):
        b6.add_cyl((0.0, 0.44, bz), (0.0, 0.78, bz), 0.065, 0.055, "ard_tin_bronze", n_seg=10)

    oar_f, oar_r = RigidMeshAcc(), RigidMeshAcc()
    for oar, sgn in ((oar_f, 1.0), (oar_r, -1.0)):
        oar.add_cyl((0.0, 0.12, -sgn * 0.95), (0.0, -0.28, sgn * 1.30), 0.038, 0.032, "larch_oak", sub_v=(0.02, 0.48), n_seg=8)
        oar.add_box((0.0, -0.32, sgn * 1.12), (0.14, 0.022, 0.42), "larch_oak", sub_v=(0.02, 0.48), rot3=rot_x(sgn * 0.18))

    vehicles.append(VNode(
        "fc_koppardal_timber_raft",
        children=[
            VNode("RaftBody", mesh=b6.finalize()),
            VNode("HullCollider-convcolonly", collider=make_collider_box((1.78, 0.36, 5.65), (0.0, 0.36, 0.0))),
            VNode("Pivot_SweepOar_F", translation=(0.0, 0.76,  4.40), mesh=oar_f.finalize()),
            VNode("Pivot_SweepOar_R", translation=(0.0, 0.76, -4.40), mesh=oar_r.finalize()),
        ],
    ))

    # --------------------------------------------------------------------------
    # 7. `yuni_high_wheel_caravan_wagon` (2.4 m W x 6.2 m L x 3.1 m H)
    # --------------------------------------------------------------------------
    b7 = RigidMeshAcc()
    # Heavy desert freight bed (`x in [-1.20, +1.20]`, `z in [-2.80, +3.40]`, y apex = 3.10 m)
    b7.add_box((0.0, 0.98, -0.20), (0.88, 0.10, 2.25), "monsoon_teak", bevel=0.05)
    # Flared Tiebele black/white/ochre chevron sideboards!
    for sx in (-0.94, 0.94):
        b7.add_box((sx, 1.48, -0.20), (0.045, 0.44, 2.28), "tiebele_chev", rot3=rot_z(-0.10 if sx > 0 else 0.10))
    b7.add_box((0.0, 1.44, -2.42), (0.94, 0.40, 0.045), "tiebele_chev")
    b7.add_box((0.0, 1.38,  2.02), (0.94, 0.34, 0.045), "tiebele_chev")
    # Axles + side-slung freeze-jacketed water cask + forward draught tongue reaching z = +3.40 m
    b7.add_cyl((-1.16, 0.69,  1.28), (1.16, 0.69,  1.28), 0.055, 0.055, "wrought_iron", n_seg=10)
    b7.add_cyl((-1.18, 0.80, -1.38), (1.18, 0.80, -1.38), 0.062, 0.062, "wrought_iron", n_seg=10)
    b7.add_cask((1.02, 1.02, 0.05), length=0.62, r_end=0.18, r_belly=0.22, axis="z")
    b7.add_tube([(0.0, 0.72, 1.35), (0.0, 0.76, 3.38)], [[0.065, 0.065], [0.048, 0.048]], "larch_oak", sub_v=(0.02, 0.48), n_seg=8)
    b7.add_cyl((-0.72, 0.76, 3.32), (0.72, 0.76, 3.32), 0.042, 0.042, "larch_oak", sub_v=(0.02, 0.48), n_seg=8)

    # Arched ochre oilskin tilt over 5 bentwood wagon bows reaching y = 3.10 m!
    nr_t, nc_t = 9, 13
    Ptilt = np.zeros((nr_t, nc_t, 3), dtype=np.float64)
    zs_t = np.linspace(-2.55, 2.15, nr_t)
    for ri, zt in enumerate(zs_t):
        end_flare = 1.0 + 0.05 * ((abs(zt + 0.2) / 2.35) ** 2)
        for ci, ang in enumerate(np.linspace(-1.42, 1.42, nc_t)):
            Ptilt[ri, ci] = np.array([1.02 * math.sin(ang), 1.88 + 1.21 * math.cos(ang) * end_flare * 0.96, zt])
    Ptilt[:, 6, 1] = np.minimum(Ptilt[:, 6, 1], 3.10)
    b7.add_double_sided_sheet(Ptilt, "sail_oilskin", sub_v=(0.54, 0.98), thickness=0.018)

    w7_fl, w7_fr, w7_rl, w7_rr = RigidMeshAcc(), RigidMeshAcc(), RigidMeshAcc(), RigidMeshAcc()
    w7_fl.add_spoked_wheel(radius=0.69, width=0.095, n_spokes=12, wood_tile="larch_oak", wood_sub=(0.02, 0.48))
    w7_fr.add_spoked_wheel(radius=0.69, width=0.095, n_spokes=12, wood_tile="larch_oak", wood_sub=(0.02, 0.48))
    w7_rl.add_spoked_wheel(radius=0.80, width=0.105, n_spokes=14, wood_tile="larch_oak", wood_sub=(0.02, 0.48))
    w7_rr.add_spoked_wheel(radius=0.80, width=0.105, n_spokes=14, wood_tile="larch_oak", wood_sub=(0.02, 0.48))

    vehicles.append(VNode(
        "yuni_high_wheel_caravan_wagon",
        children=[
            VNode("WagonBody", mesh=b7.finalize()),
            VNode("ChassisCollider-convcolonly", collider=make_collider_box((1.12, 1.45, 2.45), (0.0, 1.50, -0.15))),
            VNode("Pivot_Wheel_FL", translation=( 1.08, 0.69,  1.28), mesh=w7_fl.finalize()),
            VNode("Pivot_Wheel_FR", translation=(-1.08, 0.69,  1.28), mesh=w7_fr.finalize()),
            VNode("Pivot_Wheel_RL", translation=( 1.10, 0.80, -1.38), mesh=w7_rl.finalize()),
            VNode("Pivot_Wheel_RR", translation=(-1.10, 0.80, -1.38), mesh=w7_rr.finalize()),
            VNode("DraftHitch", translation=(0.0, 0.76, 3.38), extras={"hitch": "caravan_team"}),
        ],
    ))

    # --------------------------------------------------------------------------
    # 8. `cut_marble_coal_sledge_dray` (2.2 m W x 5.0 m L x 1.8 m H)
    # --------------------------------------------------------------------------
    b8 = RigidMeshAcc()
    # Heavy iron-shod timber sledge runners + quantized giant hyperbamboo side-rails (`x in [-1.10, +1.10]`, `z in [-2.25, +2.75]`)
    for sx in (-0.82, 0.82):
        b8.add_tube([(sx, 0.14, -2.22), (sx, 0.14, 1.55), (sx, 0.46, 2.18)],
                    [[0.08, 0.12], [0.08, 0.12], [0.07, 0.09]], "larch_oak", sub_v=(0.54, 0.98), n_seg=8)
        b8.add_box((sx, 0.035, -0.30), (0.085, 0.018, 1.85), "wrought_iron")
        # Quantized giant hyperbamboo upper side-culms!
        b8.add_cyl((sx * 1.16, 0.62, -2.15), (sx * 1.16, 0.62, 1.85), 0.11, 0.11, "hyperbamboo", n_seg=12)
    for bz in np.linspace(-1.95, 1.65, 7):
        b8.add_box((0.0, 0.36, float(bz)), (1.02, 0.06, 0.14), "larch_oak", sub_v=(0.02, 0.48))
    # Forward hyperbamboo & iron quarry drawbar reaching z = +2.75 m
    for sx in (-0.52, 0.52):
        b8.add_cyl((sx, 0.42, 1.95), (0.0, 0.52, 2.74), 0.055, 0.045, "hyperbamboo", n_seg=8)

    # 4 low solid iron-tyred quarry rollers grounded at y = 0.000 m (`r = 0.28 m`)
    rollers8 = []
    for rnm, rx, rz in (("Pivot_Wheel_FL", 0.98, 1.15), ("Pivot_Wheel_FR", -0.98, 1.15),
                        ("Pivot_Wheel_RL", 0.98, -1.25), ("Pivot_Wheel_RR", -0.98, -1.25)):
        rm = RigidMeshAcc()
        rm.add_cyl((-0.09, 0.0, 0.0), (0.09, 0.0, 0.0), 0.28, 0.28, "wrought_iron", n_seg=16)
        rm.add_cyl((-0.10, 0.0, 0.0), (0.10, 0.0, 0.0), 0.22, 0.22, "larch_oak", sub_v=(0.54, 0.98), n_seg=14)
        rollers8.append(VNode(rnm, translation=(rx, 0.28, rz), mesh=rm.finalize()))

    # `Pivot_BrakeLever` at (1.02, 0.58, 0.45): wrought-iron quarry brake lever & iron brake shoes
    brk8 = RigidMeshAcc()
    brk8.add_cyl((0.0, -0.10, 0.0), (0.04, 1.18, -0.18), 0.026, 0.020, "wrought_iron", n_seg=8)
    brk8.add_box((-0.04, -0.26, 0.52), (0.06, 0.09, 0.16), "wrought_iron")

    # `Slot_Load_Marble`: Dressed white contact-marble monolith + timber chocks & hemp ropes (reaches y = 1.80 m!)
    mrb8 = RigidMeshAcc()
    mrb8.add_box((0.0, 1.11, 0.42), (0.66, 0.69, 0.84), "marble_alabast", bevel=0.04)
    for rz in (0.05, 0.78):
        mrb8.add_box((0.0, 1.12, rz), (0.68, 0.70, 0.035), "copper_rope", sub_v=(0.46, 0.72))

    # `Slot_Load_Coal`: 6 bulging Kolkrika anthracite coal sacks on aft deck
    coal8 = RigidMeshAcc()
    for sx in (-0.42, 0.42):
        for sz in (-1.65, -1.05):
            coal8.add_ellipsoid((sx, 0.68, sz), (0.34, 0.28, 0.30), "coal_tarpaulin", sub_v=(0.52, 0.98))
            coal8.add_ellipsoid((sx, 0.92, sz), (0.18, 0.08, 0.18), "coal_tarpaulin", sub_v=(0.02, 0.44))
    for sz in (-1.55, -1.10):
        coal8.add_ellipsoid((0.0, 1.02, sz), (0.36, 0.26, 0.28), "coal_tarpaulin", sub_v=(0.52, 0.98))

    vehicles.append(VNode(
        "cut_marble_coal_sledge_dray",
        children=[
            VNode("DrayBody", mesh=b8.finalize()),
            VNode("ChassisCollider-convcolonly", collider=make_collider_box((1.06, 0.85, 2.35), (0.0, 0.85, -0.10))),
            VNode("Pivot_BrakeLever", translation=(1.02, 0.58, 0.45), mesh=brk8.finalize()),
            VNode("Slot_Load_Marble", mesh=mrb8.finalize()),
            VNode("Slot_Load_Coal", mesh=coal8.finalize()),
            *rollers8,
        ],
    ))

    return vehicles


def export_vehicles_glb() -> None:
    print("=== Building Part 3B: Frontier Barges, Wagons & Artillery (8 Articulated Vehicles) ===")
    alb_jpg, nrm_jpg, orm_jpg = build_vehicle_atlas()
    vehicles = build_8_frontier_vehicles()

    g = GlbBuilder("godot/tools/build_frontier_vehicles_and_fauna.py#vehicles")
    g.j["images"] = [
        {"bufferView": g.view(alb_jpg), "mimeType": "image/jpeg", "name": "frontier_veh_albedo"},
        {"bufferView": g.view(nrm_jpg), "mimeType": "image/jpeg", "name": "frontier_veh_normal"},
        {"bufferView": g.view(orm_jpg), "mimeType": "image/jpeg", "name": "frontier_veh_orm"},
    ]
    g.j["samplers"] = [{"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497}]
    g.j["textures"] = [{"sampler": 0, "source": i} for i in range(3)]
    g.j["materials"] = [{
        "name": "FrontierVehiclesPBR",
        "pbrMetallicRoughness": {
            "baseColorTexture": {"index": 0},
            "metallicRoughnessTexture": {"index": 2},
            "metallicFactor": 1.0,
            "roughnessFactor": 1.0,
        },
        "normalTexture": {"index": 1, "scale": 1.0},
        "occlusionTexture": {"index": 2},
        "doubleSided": False,
    }]

    nodes: List[Dict] = []
    meshes: List[Dict] = []
    root_indices: List[int] = []

    def emit_vnode(vn: VNode, vroot_name: str, world_off: np.ndarray, bounds_acc: List[np.ndarray], tri_acc: List[int]) -> int:
        cur_w = world_off + np.asarray(vn.translation, dtype=np.float64)
        nd: Dict = {"name": vn.name}
        if any(abs(c) > 1e-7 for c in vn.translation):
            nd["translation"] = [round(float(x), 5) for x in vn.translation]
        if vn.rotation != (0.0, 0.0, 0.0, 1.0):
            nd["rotation"] = [round(float(x), 6) for x in vn.rotation]
        if vn.extras:
            nd["extras"] = vn.extras

        if vn.mesh is not None:
            P, N, UV, TRI = vn.mesh
            idx_dt = np.uint16 if len(P) < 65536 else np.uint32
            midx = len(meshes)
            meshes.append({
                "name": f"{vn.name}_Mesh",
                "primitives": [{
                    "attributes": {
                        "POSITION":   g.acc(P, "VEC3", 34962, minmax=True),
                        "NORMAL":     g.acc(N, "VEC3", 34962),
                        "TEXCOORD_0": g.acc(UV, "VEC2", 34962),
                    },
                    "indices": g.acc(TRI.reshape(-1).astype(idx_dt), "SCALAR", 34963),
                    "material": 0,
                }],
            })
            nd["mesh"] = midx
            bounds_acc.append(P.astype(np.float64) + cur_w[None, :])
            tri_acc[0] += len(TRI)
        elif vn.collider is not None:
            Pc, Nc, TRIc = vn.collider
            uniq_col_name = f"{vroot_name}_{vn.name}"
            nd["name"] = uniq_col_name
            midx = len(meshes)
            meshes.append({
                "name": uniq_col_name,
                "primitives": [{
                    "attributes": {
                        "POSITION": g.acc(Pc, "VEC3", 34962, minmax=True),
                        "NORMAL":   g.acc(Nc, "VEC3", 34962),
                    },
                    "indices": g.acc(TRIc.reshape(-1), "SCALAR", 34963),
                    "mode": 4,
                }],
            })
            nd["mesh"] = midx

        my_idx = len(nodes)
        nodes.append(nd)
        if vn.children:
            ch_ids = [emit_vnode(ch, vroot_name, cur_w, bounds_acc, tri_acc) for ch in vn.children]
            nodes[my_idx]["children"] = ch_ids
        return my_idx

    for vroot in vehicles:
        b_list: List[np.ndarray] = []
        t_cnt = [0]
        # Snap visual ground contact to exact y = 0.000 m before emitting
        tmp_pts: List[np.ndarray] = []

        def _collect_pts(vn: VNode, off: np.ndarray):
            cw = off + np.asarray(vn.translation, dtype=np.float64)
            if vn.mesh is not None:
                tmp_pts.append(vn.mesh[0].astype(np.float64) + cw[None, :])
            for ch in vn.children:
                _collect_pts(ch, cw)

        _collect_pts(vroot, np.zeros(3))
        all_p = np.concatenate(tmp_pts, axis=0)
        dy_fix = -float(all_p[:, 1].min())
        if abs(dy_fix) > 1e-5:
            for ch in vroot.children:
                if ch.collider is None:
                    tx, ty, tz = ch.translation
                    if ch.mesh is not None and tx == 0.0 and ty == 0.0 and tz == 0.0:
                        ch.mesh[0][:, 1] += dy_fix
                    else:
                        ch.translation = (tx, ty + dy_fix, tz)

        r_idx = emit_vnode(vroot, vroot.name, np.zeros(3), b_list, t_cnt)
        root_indices.append(r_idx)
        P_all = np.concatenate(b_list, axis=0)
        bmin, bmax = P_all.min(axis=0), P_all.max(axis=0)
        print(
            f"  {vroot.name:<34} | {t_cnt[0]:5d} tris | "
            f"W={bmax[0]-bmin[0]:5.2f}m | L={bmax[2]-bmin[2]:5.2f}m | "
            f"y=[{bmin[1]:+.3f},{bmax[1]:5.2f}]m"
        )
        assert abs(bmin[1]) < 0.02, f"{vroot.name} not grounded (y_min={bmin[1]:.4f})!"

    g.j["nodes"] = nodes
    g.j["meshes"] = meshes
    g.j["scenes"] = [{"name": "FrontierBargesWagonsArtillery", "nodes": root_indices}]
    g.j["scene"] = 0

    glb_bytes = g.to_bytes()
    mib = len(glb_bytes) / (1024.0 * 1024.0)
    assert mib <= 3.50, f"frontier_barges_wagons_artillery.glb size {mib:.3f} MiB exceeds 3.50 MiB!"
    OUT_VEHICLES_GLB.parent.mkdir(parents=True, exist_ok=True)
    OUT_VEHICLES_GLB.write_bytes(glb_bytes)
    print(f"[OK] Wrote {OUT_VEHICLES_GLB.relative_to(REPO_ROOT).as_posix()} ({mib:.3f} MiB, {len(vehicles)} vehicles).\n")


# ==============================================================================
# PART 3C: FRONTIER ENDEMIC FAUNA & MOUNTS RIGGED (14 Skeleton3D Species)
# ==============================================================================

FAUNA_TILES: Dict[str, Tuple[float, float, float, float]] = {
    # 4x4 Atlas (1024x1024, 16 biome-authentic coats & tack tiles!)
    "garron_shaggy":   (0.00, 0.00, 0.25, 0.25),  # Järnhold shaggy roan-dun Highland garron + dark feathering
    "dromedary_sand":  (0.25, 0.00, 0.50, 0.25),  # Dasri golden-sand desert dromedary coat + woolly hump
    "basalt_mule":     (0.50, 0.00, 0.75, 0.25),  # Strongbow dark-slate blind lava-tube mule + wool fetlock wraps
    "caribou_pelage":  (0.75, 0.00, 1.00, 0.25),  # Ricochet crater-caribou silver-umber coat + cream neck mane
    "suevite_spotted": (0.00, 0.25, 0.25, 0.50),  # Spotted impact-breccia silver/black/ochre snow lynx fur
    "macaque_crimson": (0.25, 0.25, 0.50, 0.50),  # Top: thick frosted silver-buff fur; Bot: vivid crimson face!
    "cut_hex_moth":    (0.50, 0.25, 0.75, 0.50),  # Top: chamber-climber jade-bamboo bands; Bot: iridescent moth wing
    "rust_crab_shell": (0.75, 0.25, 1.00, 0.50),  # Boatmurder oxidized iron-rust & barnacle carapace
    "mud_skipper":     (0.00, 0.50, 0.25, 0.75),  # Top: wet spotted olive mudskipper skin; Bot: iridescent fin sail
    "scree_osteoderm": (0.25, 0.50, 0.50, 0.75),  # Stalker Gate dark-titanium imbricated basalt talus plates
    "glider_wader":    (0.50, 0.50, 0.75, 0.75),  # Top: slot-glider slate/rust patagium; Bot: steam-pink/white wader
    "brucite_crust":   (0.75, 0.50, 1.00, 0.75),  # White Gills calcified chalk-white & turquoise brucite scutes
    "tartan_freeclan": (0.00, 0.75, 0.25, 1.00),  # Madder-crimson & fir-green Free Clans tartan + oak firkin staves
    "halite_pink":     (0.25, 0.75, 0.50, 1.00),  # Corded Solta pink-white crystalline halite slab & Sadu weave
    "leather_qirba":   (0.50, 0.75, 0.75, 1.00),  # Oiled harness leather, goat-skin qirba waterbag & ash wood
    "horn_bronze_eye": (0.75, 0.75, 1.00, 1.00),  # Top: antler/hoof; Mid: cast bronze/brass bell; Bot: glossy eye
}


def map_fauna_uv(tile: str, u, v, sub_v=(0.0, 1.0)) -> np.ndarray:
    u0, v0, u1, v1 = FAUNA_TILES[tile]
    pu, pv = 0.008, 0.008
    au0, au1 = u0 + pu, u1 - pu
    av0, av1 = v0 + pv, v1 - pv
    sv0 = av0 + (av1 - av0) * sub_v[0]
    sv1 = av0 + (av1 - av0) * sub_v[1]
    uu = au0 + np.clip(u, 0.0, 1.0) * (au1 - au0)
    vv = sv0 + np.clip(v, 0.0, 1.0) * (sv1 - sv0)
    return np.stack([uu, vv], axis=-1)


def build_fauna_atlas() -> Tuple[bytes, bytes, bytes]:
    S = 1024
    tw = th = 256
    albedo = np.zeros((S, S, 3), dtype=np.float64)
    height = np.zeros((S, S), dtype=np.float64)
    rough = np.full((S, S), 0.75, dtype=np.float64)
    metal = np.zeros((S, S), dtype=np.float64)

    yy = np.linspace(0.0, 1.0, th)[:, None]
    xx = np.linspace(0.0, 1.0, tw)[None, :]

    def put(col: int, row: int, alb, hgt, rgh, met=None):
        y0, x0 = row * th, col * tw
        albedo[y0:y0 + th, x0:x0 + tw] = np.clip(alb, 0.01, 0.99)
        height[y0:y0 + th, x0:x0 + tw] = hgt
        rough[y0:y0 + th, x0:x0 + tw] = np.clip(rgh, 0.04, 0.99)
        if met is not None:
            metal[y0:y0 + th, x0:x0 + tw] = np.clip(met, 0.0, 1.0)

    f_fur = _fbm(th, tw, [(12, 42, 0.55), (28, 84, 0.35), (6, 10, 0.25)], 5101)
    f_pat = _fbm(th, tw, [(14, 14, 0.55), (32, 32, 0.45)], 5102)
    strands = 0.5 + 0.5 * np.sin(xx * TAU * 18.0 + 2.4 * f_fur)

    # (0,0) garron_shaggy: Shaggy smoky chestnut-dun Highland garron + dark mane/feathering at bottom
    w_dk = smoothstep(0.72, 0.84, yy)
    gar_c = (
        np.array([0.44, 0.31, 0.20])[None, None, :] * (1.0 - w_dk[:, :, None])
        + np.array([0.13, 0.10, 0.08])[None, None, :] * w_dk[:, :, None]
    ) * (0.88 + 0.20 * (0.75 * f_fur + 0.25 * strands)[:, :, None])
    put(0, 0, gar_c, 0.35 * strands + 0.45 * f_fur, np.full((th, tw), 0.80))

    # (1,0) dromedary_sand: Warm golden-fawn desert camel coat + darker woolly hump crest
    w_hmp = smoothstep(0.68, 0.82, yy)
    cam_c = (
        np.array([0.74, 0.57, 0.37])[None, None, :] * (1.0 - w_hmp[:, :, None])
        + np.array([0.48, 0.33, 0.19])[None, None, :] * w_hmp[:, :, None]
    ) * (0.88 + 0.20 * f_fur[:, :, None])
    put(1, 0, cam_c, 0.45 * f_fur + 0.15 * strands, np.full((th, tw), 0.84))

    # (2,0) basalt_mule: Dark titanium-slate blind lava-tube hybrid + pale wool fetlock pads at bottom
    w_pad = smoothstep(0.74, 0.82, yy)
    mul_c = (
        np.array([0.21, 0.22, 0.25])[None, None, :] * (1.0 - w_pad[:, :, None])
        + np.array([0.68, 0.64, 0.56])[None, None, :] * w_pad[:, :, None]
    ) * (0.88 + 0.20 * f_fur[:, :, None])
    put(2, 0, mul_c, 0.40 * f_fur + 0.25 * w_pad * strands, 0.68 * (1.0 - w_pad) + 0.88 * w_pad)

    # (3,0) caribou_pelage: Boreal umber-silver flank + bright cream winter neck cape (bottom)
    w_cape = smoothstep(0.62, 0.74, yy)
    car_c = (
        np.array([0.38, 0.31, 0.25])[None, None, :] * (1.0 - w_cape[:, :, None])
        + np.array([0.88, 0.85, 0.78])[None, None, :] * w_cape[:, :, None]
    ) * (0.88 + 0.20 * (0.80 * f_fur + 0.20 * strands)[:, :, None])
    put(3, 0, car_c, 0.30 * strands + 0.40 * f_fur, np.full((th, tw), 0.82))

    # (0,1) suevite_spotted: Silver-frost lynx coat w/ angular black tagamite & ochre suevite breccia spots!
    spots_blk = smoothstep(0.66, 0.78, np.sin(xx * 22.0 + 3.0 * f_pat) * np.cos(yy * 22.0 - 2.5 * f_pat))
    spots_och = smoothstep(0.62, 0.76, np.cos(xx * 17.0 - 2.5 * f_pat) * np.sin(yy * 19.0 + 2.0 * f_pat))
    lynx_c = (
        np.array([0.78, 0.76, 0.73])[None, None, :] * (1.0 - 0.58 * spots_blk[:, :, None])
        + np.array([0.70, 0.46, 0.24])[None, None, :] * (0.30 * spots_och[:, :, None] * (1.0 - spots_blk[:, :, None]))
    ) * (0.92 + 0.12 * f_fur[:, :, None])
    put(0, 1, lynx_c, 0.35 * f_fur, np.full((th, tw), 0.78))

    # (1,1) macaque_crimson: Top (0..0.62) thick steam-frosted silver-buff snow fur; Bot (0.62..1.0) vivid crimson bare face!
    w_face = smoothstep(0.60, 0.66, yy)
    mac_fur = np.array([0.70, 0.63, 0.54])[None, None, :] * (0.90 + 0.16 * f_fur[:, :, None])
    mac_face = np.array([0.84, 0.22, 0.24])[None, None, :] * (0.88 + 0.18 * f_pat[:, :, None])
    put(1, 1, mac_fur * (1.0 - w_face)[:, :, None] + mac_face * w_face[:, :, None],
        0.40 * f_fur * (1.0 - w_face) + 0.25 * f_pat * w_face, 0.85 * (1.0 - w_face) + 0.52 * w_face)

    # (2,1) cut_hex_moth: Top (0..0.50) quantized jade-olive bamboo-node climber hide; Bot (0.50..1.0) iridescent moth wing!
    node_ring = np.exp(-(((np.sin(yy * math.pi * 8.0)) / 0.08) ** 2))
    climber_c = np.array([0.36, 0.54, 0.34])[None, None, :] * (0.80 + 0.30 * f_pat[:, :, None]) + np.array([0.82, 0.84, 0.72])[None, None, :] * (0.42 * node_ring[:, :, None])
    # Moth wing concentric circlelichen eigen-eyespots
    rx_m, ry_m = (xx - 0.50) * 2.0, (yy - 0.75) * 4.0
    rr_m = np.sqrt(rx_m * rx_m + ry_m * ry_m)
    rings_m = 0.5 + 0.5 * np.cos(rr_m * TAU * 3.0)
    moth_c = (
        np.array([0.16, 0.46, 0.58])[None, None, :] * rings_m[:, :, None]
        + np.array([0.86, 0.64, 0.22])[None, None, :] * (1.0 - rings_m[:, :, None])
    )
    w_mth = smoothstep(0.48, 0.53, yy)
    put(2, 1, climber_c * (1.0 - w_mth)[:, :, None] + moth_c * w_mth[:, :, None],
        0.45 * node_ring * (1.0 - w_mth) + 0.40 * rings_m * w_mth, 0.52 * (1.0 - w_mth) + 0.34 * w_mth, 0.25 * w_mth)

    # (3,1) rust_crab_shell: Oxidized iron-oxide crimson-orange carapace + pale dew-channels & barnacles
    pits = 0.5 + 0.5 * np.sin(xx * 24.0 + 3.0 * f_pat) * np.sin(yy * 24.0 + 3.0 * f_pat)
    crab_c = (
        np.array([0.68, 0.23, 0.12])[None, None, :] * (0.72 + 0.46 * f_pat[:, :, None])
        + np.array([0.84, 0.52, 0.22])[None, None, :] * (0.28 * pits[:, :, None])
    )
    put(3, 1, crab_c, 0.65 * pits + 0.35 * f_pat, 0.38 + 0.18 * (1.0 - pits), np.full((th, tw), 0.18))

    # (0,2) mud_skipper: Top (0..0.55) wet olive-ochre mudskipper skin w/ turquoise speckles; Bot (0.55..1.0) dorsal fin rays
    speck = smoothstep(0.72, 0.84, f_pat)
    mud_c = np.array([0.38, 0.42, 0.24])[None, None, :] * (0.80 + 0.32 * f_pat[:, :, None]) + np.array([0.28, 0.78, 0.76])[None, None, :] * (0.55 * speck[:, :, None])
    rays = 0.5 + 0.5 * np.sin(xx * TAU * 18.0)
    fin_c = np.array([0.78, 0.38, 0.18])[None, None, :] * (0.70 + 0.40 * rays[:, :, None])
    w_fin = smoothstep(0.53, 0.58, yy)
    put(0, 2, mud_c * (1.0 - w_fin)[:, :, None] + fin_c * w_fin[:, :, None],
        0.30 * f_pat * (1.0 - w_fin) + 0.75 * rays * w_fin, 0.24 * (1.0 - w_fin) + 0.44 * w_fin)

    # (1,2) scree_osteoderm: Imbricated dark titanium-basalt hexagonal scales w/ rust edge glint
    scales = 0.5 + 0.5 * np.cos(yy * TAU * 12.0 + 0.5 * np.cos(xx * TAU * 10.0))
    scree_c = np.array([0.24, 0.25, 0.28])[None, None, :] * (0.70 + 0.52 * scales[:, :, None])
    put(1, 2, scree_c, 0.80 * scales, 0.34 + 0.18 * (1.0 - scales), np.full((th, tw), 0.32))

    # (2,2) glider_wader: Top (0..0.50) slot-glider wind-slate & rust wing membrane; Bot (0.50..1.0) Vapora steam-coral plumage
    w_wad = smoothstep(0.48, 0.53, yy)
    gld_c = np.array([0.46, 0.50, 0.55])[None, None, :] * (1.0 - 0.35 * xx[:, :, None]) + np.array([0.74, 0.34, 0.20])[None, None, :] * (0.35 * xx[:, :, None])
    wad_c = np.array([0.90, 0.76, 0.72])[None, None, :] * (0.88 + 0.18 * strands[:, :, None])
    put(2, 2, gld_c * (1.0 - w_wad)[:, :, None] + wad_c * w_wad[:, :, None],
        0.35 * f_fur * (1.0 - w_wad) + 0.50 * strands * w_wad, np.full((th, tw), 0.64))

    # (3,2) brucite_crust: White Gills pale brucite-crusted scutes w/ turquoise/ochre fumarole mineral veins
    v_brc = np.exp(-(((np.sin((xx * 3.0 + yy * 2.4 + 2.0 * f_pat) * math.pi)) / 0.09) ** 2))
    brc_c = np.array([0.88, 0.89, 0.86])[None, None, :] * (1.0 - 0.35 * v_brc[:, :, None]) + np.array([0.32, 0.68, 0.64])[None, None, :] * (0.35 * v_brc[:, :, None])
    put(3, 2, brc_c, 0.55 * f_pat + 0.35 * v_brc, 0.42 + 0.20 * f_pat)

    # (0,3) tartan_freeclan: Top (0..0.55) madder-crimson & fir-green Free Clans tartan; Bot (0.55..1.0) oak whisky firkin staves
    im_tr = Image.new("RGB", (tw, th), (146, 30, 32))
    dtr = ImageDraw.Draw(im_tr)
    for k in range(0, tw, 32):
        dtr.rectangle([k, 0, k + 14, int(th * 0.55)], fill=(30, 74, 48))
    for k in range(0, int(th * 0.55), 32):
        dtr.rectangle([0, k, tw, k + 10], fill=(30, 74, 48))
        dtr.line([(0, k + 15), (tw, k + 15)], fill=(226, 178, 54), width=2)
    tr_arr = np.asarray(im_tr, dtype=np.float64) / 255.0
    stave_f = np.array([0.32, 0.20, 0.11])[None, None, :] * (0.78 + 0.34 * strands[:, :, None])
    w_fk = smoothstep(0.53, 0.57, yy)
    put(0, 3, tr_arr * (1.0 - w_fk)[:, :, None] + stave_f * w_fk[:, :, None],
        0.45 * (1.0 - w_fk) + 0.55 * strands * w_fk, 0.80 * (1.0 - w_fk) + 0.58 * w_fk)

    # (1,3) halite_pink: Top (0..0.58) crystalline pink-white Solta halite slab; Bot (0.58..1.0) Dasri red/black/cream Sadu weave
    cryst = 0.5 + 0.5 * np.sin(xx * 30.0 + 3.5 * f_pat) * np.cos(yy * 30.0 - 3.0 * f_pat)
    hal_c = np.array([0.92, 0.78, 0.76])[None, None, :] * (0.86 + 0.20 * cryst[:, :, None])
    sadu_stripe = 0.5 + 0.5 * np.sin(yy * TAU * 14.0)
    sadu_c = np.array([0.68, 0.16, 0.16])[None, None, :] * sadu_stripe[:, :, None] + np.array([0.16, 0.15, 0.15])[None, None, :] * (1.0 - sadu_stripe[:, :, None])
    w_sd = smoothstep(0.56, 0.60, yy)
    put(1, 3, hal_c * (1.0 - w_sd)[:, :, None] + sadu_c * w_sd[:, :, None],
        0.65 * cryst * (1.0 - w_sd) + 0.45 * w_sd, 0.28 * (1.0 - w_sd) + 0.82 * w_sd)

    # (2,3) leather_qirba: Oiled harness leather, bloated dark goat-skin qirba waterbag & ash cross-trees
    lth_c = np.array([0.32, 0.18, 0.10])[None, None, :] * (0.80 + 0.32 * f_pat[:, :, None])
    put(2, 3, lth_c, 0.40 * f_pat, 0.44 + 0.14 * f_pat)

    # (3,3) horn_bronze_eye: Top (0..0.38) bone/antler/hoof; Mid (0.38..0.72) cast bronze/brass; Bot (0.72..1.0) dark glossy eye
    w_brz = smoothstep(0.36, 0.40, yy) * (1.0 - smoothstep(0.70, 0.74, yy))
    w_eye = smoothstep(0.72, 0.76, yy)
    w_hrn = np.clip(1.0 - w_brz - w_eye, 0.0, 1.0)
    hrn_c = np.array([0.76, 0.71, 0.60])[None, None, :] * (0.82 + 0.26 * f_fur[:, :, None])
    brz_c = np.array([0.80, 0.60, 0.24])[None, None, :] * (0.86 + 0.22 * f_pat[:, :, None])
    eye_c = np.array([0.08, 0.06, 0.05])[None, None, :]
    put(3, 3, hrn_c * w_hrn[:, :, None] + brz_c * w_brz[:, :, None] + eye_c * w_eye[:, :, None],
        0.45 * f_fur * w_hrn + 0.30 * f_pat * w_brz,
        0.48 * w_hrn + 0.26 * w_brz + 0.06 * w_eye, 0.90 * w_brz)

    nrm_rgb, orm_rgb = _height_to_normal_and_orm(height, rough, metal, 2.5)
    return _encode_jpg(albedo, 92), _encode_jpg(nrm_rgb, 91), _encode_jpg(orm_rgb, 91)


class FaunaSkinnedAcc:
    def __init__(self, bone_names: List[str]):
        self.bone_idx = {nm: i for i, nm in enumerate(bone_names)}
        self.pos: List[np.ndarray] = []
        self.nrm: List[np.ndarray] = []
        self.uv: List[np.ndarray] = []
        self.jt: List[np.ndarray] = []
        self.wt: List[np.ndarray] = []
        self.tri: List[np.ndarray] = []
        self.v_count = 0

    def _pack_w(self, wdict: Dict[str, float]) -> Tuple[np.ndarray, np.ndarray]:
        items = [(self.bone_idx[k], float(w)) for k, w in wdict.items() if w > 1e-5]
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

    def add_grid(self, P: np.ndarray, UV: np.ndarray, weights_grid, closed_u: bool = False, flip: bool = False):
        nr, nc, _ = P.shape
        base = self.v_count
        self.v_count += nr * nc
        dP_dr = np.zeros_like(P); dP_dc = np.zeros_like(P)
        dP_dr[1:-1] = P[2:] - P[:-2]; dP_dr[0] = P[1] - P[0]; dP_dr[-1] = P[-1] - P[-2]
        if closed_u:
            ring = P[:, :-1, :]
            d_ring = np.roll(ring, -1, axis=1) - np.roll(ring, 1, axis=1)
            dP_dc[:, :-1, :] = d_ring; dP_dc[:, -1, :] = d_ring[:, 0, :]; dP_dr[:, -1, :] = dP_dr[:, 0, :]
        else:
            dP_dc[:, 1:-1] = P[:, 2:] - P[:, :-2]; dP_dc[:, 0] = P[:, 1] - P[:, 0]; dP_dc[:, -1] = P[:, -1] - P[:, -2]

        N = np.cross(dP_dc, dP_dr)
        if flip:
            N = -N
        nlen = np.linalg.norm(N, axis=-1, keepdims=True)
        pole_mask = nlen[..., 0] < 1e-9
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
        if isinstance(weights_grid, dict):
            j4, w4 = self._pack_w(weights_grid)
            j_arr[:] = j4; w_arr[:] = w4
        else:
            idx = 0
            for r in range(nr):
                for c in range(nc):
                    wd = weights_grid[r][c] if isinstance(weights_grid[r], list) else weights_grid[r]
                    j4, w4 = self._pack_w(wd)
                    j_arr[idx] = j4; w_arr[idx] = w4
                    idx += 1
        self.jt.append(j_arr)
        self.wt.append(w_arr)

        tris = []
        for r in range(nr - 1):
            for c in range(nc - 1):
                i00, i01 = base + r * nc + c, base + r * nc + (c + 1)
                i10, i11 = base + (r + 1) * nc + c, base + (r + 1) * nc + (c + 1)
                p00, p01, p10, p11 = P[r, c], P[r, c + 1], P[r + 1, c], P[r + 1, c + 1]
                if np.linalg.norm(np.cross(p01 - p00, p11 - p00)) > 1e-9:
                    tris.append((i00, i11, i01) if flip else (i00, i01, i11))
                if np.linalg.norm(np.cross(p11 - p00, p10 - p00)) > 1e-9:
                    tris.append((i00, i10, i11) if flip else (i00, i11, i10))
        if tris:
            self.tri.append(np.array(tris, dtype=np.uint32))

    def add_tube(self, centers, radii_xy, weight_fn, tile: str, sub_v=(0.0, 1.0),
                 n_seg: int = 10, cap_start: bool = True, cap_end: bool = True, up_hint=(0.0, 1.0, 0.0)):
        centers = np.asarray(centers, dtype=np.float64)
        radii_xy = np.asarray(radii_xy, dtype=np.float64)
        if radii_xy.ndim == 1:
            radii_xy = np.stack([radii_xy, radii_xy], axis=-1)
        m = len(centers)
        tangents = np.zeros_like(centers)
        if m == 2:
            tangents[0] = tangents[1] = normalize(centers[1] - centers[0])
        else:
            tangents[1:-1] = centers[2:] - centers[:-2]
            tangents[0] = centers[1] - centers[0]; tangents[-1] = centers[-1] - centers[-2]
            for i in range(m):
                tangents[i] = normalize(tangents[i])

        normals = np.zeros_like(centers); binormals = np.zeros_like(centers)
        up0 = normalize(np.asarray(up_hint, dtype=np.float64))
        if abs(float(np.dot(tangents[0], up0))) > 0.94:
            up0 = np.array([0.0, 0.0, 1.0]) if abs(tangents[0][2]) < 0.8 else np.array([1.0, 0.0, 0.0])
        b0 = normalize(np.cross(up0, tangents[0]))
        n0 = normalize(np.cross(tangents[0], b0))
        normals[0], binormals[0] = n0, b0
        for i in range(1, m):
            tp, tc = tangents[i - 1], tangents[i]
            ax = np.cross(tp, tc)
            al = float(np.linalg.norm(ax))
            if al > 1e-7:
                ang = math.acos(float(np.clip(np.dot(tp, tc), -1.0, 1.0)))
                k = ax / al
                ca, sa = math.cos(ang), math.sin(ang)
                np_v = normals[i - 1]
                nc_v = np_v * ca + np.cross(k, np_v) * sa + k * np.dot(k, np_v) * (1.0 - ca)
            else:
                nc_v = normals[i - 1]
            normals[i] = normalize(nc_v)
            binormals[i] = normalize(np.cross(normals[i], tc))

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
        W_grid = []
        angs = np.linspace(0.0, TAU, nc); angs[-1] = 0.0
        for r in range(nr):
            s = rows_u[r]
            rx, ry = rows_r[r]
            ctr, nn, bb = rows_c[r], rows_n[r], rows_b[r]
            wd = {weight_fn: 1.0} if isinstance(weight_fn, str) else weight_fn(s)
            W_grid.append(wd)
            for c_i, a in enumerate(angs):
                P[r, c_i] = ctr + bb * (rx * math.sin(a)) + nn * (ry * math.cos(a))
                UV[r, c_i] = map_fauna_uv(tile, c_i / float(n_seg), s, sub_v=sub_v)
        self.add_grid(P, UV, W_grid, closed_u=True, flip=True)

    def add_ellipsoid(self, center, radii, bone: str, tile: str, sub_v=(0.0, 1.0),
                      n_lat: int = 8, n_lon: int = 12, rot3: Optional[np.ndarray] = None):
        ctr = np.asarray(center, dtype=np.float64)
        rx, ry, rz = radii
        R = np.eye(3) if rot3 is None else np.asarray(rot3, dtype=np.float64)
        thetas = np.linspace(0.0, math.pi, n_lat + 1)
        phis = np.linspace(0.0, TAU, n_lon + 1); phis[-1] = 0.0
        P = np.zeros((n_lat + 1, n_lon + 1, 3), dtype=np.float64)
        UV = np.zeros((n_lat + 1, n_lon + 1, 2), dtype=np.float64)
        for i, th in enumerate(thetas):
            st, ct = math.sin(th), math.cos(th)
            for j, ph in enumerate(phis):
                P[i, j] = ctr + R @ np.array([rx * st * math.sin(ph), ry * ct, rz * st * math.cos(ph)])
                UV[i, j] = map_fauna_uv(tile, j / float(n_lon), i / float(n_lat), sub_v=sub_v)
        self.add_grid(P, UV, {bone: 1.0}, closed_u=True, flip=False)

    def add_box(self, center, half_xyz, bone: str, tile: str, sub_v=(0.0, 1.0),
                rot3: Optional[np.ndarray] = None, bevel: float = 0.08):
        ctr = np.asarray(center, dtype=np.float64)
        hx, hy, hz = half_xyz
        R = np.eye(3) if rot3 is None else np.asarray(rot3, dtype=np.float64)
        b = min(bevel, 0.40)
        c_pts = [(-1 + b, 1), (1 - b, 1), (1, 1 - b), (1, -1 + b),
                 (1 - b, -1), (-1 + b, -1), (-1, -1 + b), (-1, 1 - b), (-1 + b, 1)]
        rows_y = [(-1.0, 0.002), (-0.96, 0.92), (-1.0 + b * 0.6, 1.0), (1.0 - b * 0.6, 1.0), (0.96, 0.92), (1.0, 0.002)]
        P = np.zeros((len(rows_y), len(c_pts), 3), dtype=np.float64)
        UV = np.zeros((len(rows_y), len(c_pts), 2), dtype=np.float64)
        for r_i, (yf, sf) in enumerate(rows_y):
            for c_i, (xf, zf) in enumerate(c_pts):
                P[r_i, c_i] = ctr + R @ np.array([xf * hx * sf, yf * hy, zf * hz * sf])
                UV[r_i, c_i] = map_fauna_uv(tile, c_i / float(len(c_pts) - 1), (yf + 1.0) * 0.5, sub_v=sub_v)
        self.add_grid(P, UV, {bone: 1.0}, closed_u=True, flip=False)

    def add_wing_sheet(self, P_top: np.ndarray, weights_grid, tile: str, sub_v=(0.0, 1.0), thickness: float = 0.008):
        nr, nc, _ = P_top.shape
        UV = np.zeros((nr, nc, 2), dtype=np.float64)
        for r in range(nr):
            for c in range(nc):
                UV[r, c] = map_fauna_uv(tile, c / max(1.0, float(nc - 1)), r / max(1.0, float(nr - 1)), sub_v=sub_v)
        self.add_grid(P_top, UV, weights_grid, closed_u=False, flip=False)
        P_bot = P_top.copy()
        P_bot[..., 1] -= thickness
        self.add_grid(P_bot, UV, weights_grid, closed_u=False, flip=True)

    def finalize(self, ground_snap: bool = True):
        P = np.concatenate(self.pos, axis=0).astype(np.float32)
        if ground_snap:
            P[:, 1] -= float(P[:, 1].min())
        N = np.concatenate(self.nrm, axis=0).astype(np.float32)
        UV = np.concatenate(self.uv, axis=0).astype(np.float32)
        JT = np.concatenate(self.jt, axis=0).astype(np.uint8)
        WT = np.concatenate(self.wt, axis=0).astype(np.uint8)
        TRI = np.concatenate(self.tri, axis=0).astype(np.uint32)
        return P, N, UV, JT, WT, TRI


def _chain_w(s: float, bones: List[str]) -> Dict[str, float]:
    if len(bones) == 1:
        return {bones[0]: 1.0}
    pos = np.clip(s, 0.0, 1.0) * (len(bones) - 1)
    k = min(len(bones) - 2, int(math.floor(pos)))
    u = float(smoothstep(0.0, 1.0, pos - k))
    return {bones[k]: 1.0 - u, bones[k + 1]: u}


# ------------------------------------------------------------------------------
# Bauplan Builders for all 14 Rigged Mounts & Biome-Endemic Species
# ------------------------------------------------------------------------------

QUAD_BONES = [
    ("Pelvis", None), ("Spine", "Pelvis"), ("Chest", "Spine"),
    ("Neck1", "Chest"), ("Neck2", "Neck1"), ("Head", "Neck2"), ("EarL", "Head"), ("EarR", "Head"),
    ("Tail1", "Pelvis"), ("Tail2", "Tail1"), ("Tail3", "Tail2"),
    ("FrontL_Up", "Chest"), ("FrontL_Lo", "FrontL_Up"), ("FrontL_Foot", "FrontL_Lo"),
    ("FrontR_Up", "Chest"), ("FrontR_Lo", "FrontR_Up"), ("FrontR_Foot", "FrontR_Lo"),
    ("BackL_Up", "Pelvis"), ("BackL_Lo", "BackL_Up"), ("BackL_Foot", "BackL_Lo"),
    ("BackR_Up", "Pelvis"), ("BackR_Lo", "BackR_Up"), ("BackR_Foot", "BackR_Lo"),
]


def _build_quadruped_species(
    name: str, withers_h: float, body_l: float, body_r: Tuple[float, float],
    neck_pts: List[Tuple[float, float, float]], head_len: float, ear_len: float,
    tail_len: float, leg_r: float, coat_tile: str, coat_sub=(0.02, 0.68),
    hump_spec: Optional[Tuple[float, float, float, float]] = None,
    antlers: bool = False, blind_mule: bool = False, lynx: bool = False, macaque: bool = False,
    shaggy_garron: bool = False,
) -> Dict:
    hz = 0.5 * body_l
    hip_y = withers_h * (0.68 if macaque else 0.76)
    sh_y = withers_h * (0.72 if macaque else 0.80)
    leg_x = body_r[0] * 0.68

    n0, n1, hd_p = [np.array(p, dtype=np.float64) for p in neck_pts]
    jmap = {
        "Pelvis": (0.0, hip_y, -hz * 0.72),
        "Spine":  (0.0, 0.5 * (hip_y + sh_y) + 0.04, 0.0),
        "Chest":  (0.0, sh_y, hz * 0.68),
        "Neck1":  tuple(n0),
        "Neck2":  tuple(n1),
        "Head":   tuple(hd_p),
        "EarL":   ( ear_len * 0.45 + 0.05, hd_p[1] + 0.07, hd_p[2] - 0.03),
        "EarR":   (-ear_len * 0.45 - 0.05, hd_p[1] + 0.07, hd_p[2] - 0.03),
        "Tail1":  (0.0, hip_y + 0.03, -hz * 0.96),
        "Tail2":  (0.0, hip_y - tail_len * 0.42, -hz * 0.96 - tail_len * 0.25),
        "Tail3":  (0.0, hip_y - tail_len * 0.85, -hz * 0.96 - tail_len * 0.35),
    }
    for s_sgn, ch in ((1.0, "L"), (-1.0, "R")):
        fz, bz = hz * 0.66, -hz * 0.74
        jmap[f"Front{ch}_Up"]   = (s_sgn * leg_x, sh_y - 0.06, fz)
        jmap[f"Front{ch}_Lo"]   = (s_sgn * leg_x, sh_y * 0.44, fz + 0.01)
        jmap[f"Front{ch}_Foot"] = (s_sgn * leg_x, 0.05, fz + 0.02)
        jmap[f"Back{ch}_Up"]    = (s_sgn * leg_x, hip_y - 0.05, bz)
        jmap[f"Back{ch}_Lo"]    = (s_sgn * leg_x, hip_y * 0.46, bz - 0.04)
        jmap[f"Back{ch}_Foot"]  = (s_sgn * leg_x, 0.05, bz)

    bones = [(bn, pa, jmap[bn]) for bn, pa in QUAD_BONES]
    bnames = [b[0] for b in bones]
    acc = FaunaSkinnedAcc(bnames)

    # Smooth lofted barrel torso
    t_curve = catmull_rom([
        [0.0, hip_y + 0.01, -hz * 1.00],
        [0.0, hip_y + 0.06, -hz * 0.55],
        [0.0, 0.5 * (hip_y + sh_y) + 0.05, 0.0],
        [0.0, withers_h - body_r[1] * 0.68, hz * 0.58],
        [0.0, sh_y + 0.02, hz * 0.96],
    ], 13)
    rx, ry = body_r
    t_rads = np.array([
        [rx * (0.62 + 0.38 * math.sin(math.pi * (0.12 + 0.78 * (i / 12.0)))),
         ry * (0.65 + 0.35 * math.sin(math.pi * (0.14 + 0.76 * (i / 12.0))))]
        for i in range(13)
    ])
    acc.add_tube(t_curve, t_rads, lambda s: _chain_w(s, ["Pelvis", "Spine", "Chest"]), coat_tile, sub_v=coat_sub, n_seg=14)

    # Single desert dromedary hump reaching exact y = 2.15 m!
    if hump_spec is not None:
        hx_c, hy_c, hz_c, hr = hump_spec
        acc.add_ellipsoid((hx_c, hy_c, hz_c), (hr * 0.72, hr, hr * 1.18), "Spine", coat_tile, sub_v=(0.66, 0.98), n_lat=10, n_lon=14)

    # Neck & sculpted head
    n_curve = catmull_rom([jmap["Chest"], n0, n1, hd_p], 9)
    n_rads = np.array([[rx * (0.62 - 0.24 * (i / 8.0)), ry * (0.66 - 0.28 * (i / 8.0))] for i in range(9)])
    acc.add_tube(n_curve, n_rads, lambda s: _chain_w(s, ["Chest", "Neck1", "Neck2", "Head"]),
                 coat_tile, sub_v=(0.64, 0.96) if name == "crater_caribou" else coat_sub, n_seg=12)

    if macaque:
        # Round cranium + furred cheek ruff + vivid crimson bare face!
        acc.add_ellipsoid(hd_p, (0.095, 0.098, 0.102), "Head", coat_tile, sub_v=(0.02, 0.56), n_lat=10, n_lon=12)
        acc.add_ellipsoid(hd_p + np.array([0.0, -0.012, 0.075]), (0.068, 0.072, 0.055), "Head", coat_tile, sub_v=(0.68, 0.98), n_lat=8, n_lon=12)
    else:
        muz_end = hd_p + np.array([0.0, -head_len * (0.18 if lynx else 0.42), head_len * 0.88])
        h_pts = [hd_p + np.array([0.0, 0.02, -0.05]), 0.5 * (hd_p + muz_end), muz_end]
        h_rads = [[rx * 0.42, rx * 0.44], [rx * 0.32, rx * 0.34], [rx * (0.24 if lynx else 0.20), rx * 0.22]]
        acc.add_tube(h_pts, h_rads, "Head", coat_tile, sub_v=coat_sub, n_seg=10)

    # Eyes (or scarred pale orbital brow plates + feeler whiskers on `strongbow_basalt_mule`!)
    for s_sgn, eb in ((1.0, "EarL"), (-1.0, "EarR")):
        if blind_mule:
            acc.add_ellipsoid(hd_p + np.array([s_sgn * rx * 0.36, 0.01, 0.06]), (0.016, 0.024, 0.032), "Head", "horn_bronze_eye", sub_v=(0.02, 0.34))
            # Long tactile lava-tube curb whiskers + wide feeler load-bars on chest!
            for wy in (-0.02, 0.01):
                acc.add_tube([hd_p + np.array([s_sgn * 0.06, -0.10 + wy, 0.22]),
                              hd_p + np.array([s_sgn * 0.26, -0.12 + wy, 0.28])],
                             [[0.005, 0.005], [0.002, 0.002]], "Head", "horn_bronze_eye", sub_v=(0.02, 0.34), n_seg=5)
        else:
            ex = rx * (0.28 if macaque else 0.36)
            acc.add_ellipsoid(hd_p + np.array([s_sgn * ex, 0.015, 0.06]), (0.018, 0.018, 0.020), "Head", "horn_bronze_eye", sub_v=(0.76, 0.98), n_lat=6, n_lon=8)

        # Ears (+ black ear tufts on suevite_lynx!)
        ep = np.array(jmap[eb], dtype=np.float64)
        e_tip = ep + np.array([s_sgn * ear_len * 0.35, ear_len, -0.02])
        acc.add_tube([ep, e_tip], [[0.032, 0.022], [0.008, 0.006]], eb, coat_tile, sub_v=coat_sub, n_seg=6)
        if lynx:
            acc.add_tube([e_tip, e_tip + np.array([s_sgn * 0.01, 0.055, 0.0])], [[0.007, 0.007], [0.002, 0.002]], eb, "garron_shaggy", sub_v=(0.78, 0.98), n_seg=5)
            # Lynx cheek ruff!
            acc.add_ellipsoid(hd_p + np.array([s_sgn * 0.085, -0.04, 0.02]), (0.045, 0.065, 0.045), "Head", coat_tile, sub_v=coat_sub)

    # Shaggy Highland garron mane & forelock
    if shaggy_garron:
        m_pts = [n0 + np.array([0.0, 0.11, -0.04]), n1 + np.array([0.0, 0.12, -0.02]), hd_p + np.array([0.0, 0.11, 0.04])]
        acc.add_tube(m_pts, [[0.045, 0.095], [0.048, 0.105], [0.040, 0.075]],
                     lambda s: _chain_w(s, ["Neck1", "Neck2", "Head"]), coat_tile, sub_v=(0.76, 0.98), n_seg=8)

    # Wide feeler load-bars + pack frame on `strongbow_basalt_mule`
    if blind_mule:
        acc.add_box((0.0, withers_h - 0.04, 0.04), (0.28, 0.08, 0.34), "Spine", "leather_qirba")
        # Wide flexible bamboo/ash tunnel-clearance feeler wands projecting +/-0.62 m!
        acc.add_tube([(-0.62, withers_h - 0.06, 0.28), (0.0, withers_h + 0.02, 0.24), (0.62, withers_h - 0.06, 0.28)],
                     [[0.012, 0.012], [0.024, 0.024], [0.012, 0.012]], "Chest", "horn_bronze_eye", sub_v=(0.40, 0.68), n_seg=8)

    # Sweeping palmate antlers on `crater_caribou`
    if antlers:
        for s_sgn in (-1.0, 1.0):
            b_ant = hd_p + np.array([s_sgn * 0.055, 0.08, -0.02])
            m_ant = b_ant + np.array([s_sgn * 0.22, 0.24, -0.14])
            t_ant = m_ant + np.array([s_sgn * 0.12, 0.24, 0.18])
            acc.add_tube([b_ant, m_ant, t_ant], [[0.024, 0.024], [0.020, 0.028], [0.012, 0.045]],
                         "Head", "horn_bronze_eye", sub_v=(0.02, 0.34), n_seg=8)
            # Forward shovel brow-tine + 3 crown tines
            acc.add_tube([b_ant + np.array([0.0, 0.05, 0.02]), b_ant + np.array([s_sgn * 0.04, 0.04, 0.24])],
                         [[0.016, 0.022], [0.008, 0.036]], "Head", "horn_bronze_eye", sub_v=(0.02, 0.34), n_seg=6)
            for ti_i, dz_t in enumerate((-0.08, 0.04, 0.15)):
                acc.add_tube([m_ant + np.array([0.0, 0.08 * ti_i, dz_t * 0.5]),
                              t_ant + np.array([s_sgn * 0.03, 0.09, dz_t])],
                             [[0.014, 0.014], [0.004, 0.004]], "Head", "horn_bronze_eye", sub_v=(0.02, 0.34), n_seg=6)

    # Tail
    acc.add_tube([jmap["Tail1"], jmap["Tail2"], jmap["Tail3"]],
                 [[0.038, 0.038], [0.044 if shaggy_garron else 0.028, 0.044 if shaggy_garron else 0.028], [0.016, 0.016]],
                 lambda s: _chain_w(s, ["Tail1", "Tail2", "Tail3"]),
                 coat_tile, sub_v=(0.76, 0.98) if shaggy_garron else coat_sub, n_seg=8)

    # 4 Articulated Legs grounded flush at y = 0.000 m
    for pre in ("FrontL", "FrontR", "BackL", "BackR"):
        p_up, p_lo, p_ft = [np.array(jmap[f"{pre}_{k}"], dtype=np.float64) for k in ("Up", "Lo", "Foot")]
        acc.add_tube([p_up, p_lo], [[leg_r * 1.45, leg_r * 1.55], [leg_r * 0.95, leg_r * 1.00]],
                     f"{pre}_Up", coat_tile, sub_v=coat_sub, n_seg=8)
        fet_sub = (0.76, 0.98) if (blind_mule or shaggy_garron) else coat_sub
        fet_flare = 1.35 if (blind_mule or shaggy_garron) else 0.85
        acc.add_tube([p_lo, p_ft], [[leg_r * 0.92, leg_r * 0.95], [leg_r * fet_flare, leg_r * fet_flare]],
                     f"{pre}_Lo", coat_tile, sub_v=fet_sub, n_seg=8)
        acc.add_box((p_ft[0], 0.028, p_ft[2] + 0.015), (leg_r * 1.05, 0.028, leg_r * 1.25),
                    f"{pre}_Foot", "horn_bronze_eye", sub_v=(0.02, 0.34), bevel=0.14)

    return {
        "name": name,
        "kind": "quadruped",
        "bones": bones,
        "mesh": acc.finalize(ground_snap=True),
        "tack_slots": {},
        "hitch": [0.0, round(withers_h * 0.86, 3), round(hz * 0.45, 3)] if name in (
            "fc_jarnhold_highland_garron", "dasri_train_salt_dromedary", "strongbow_basalt_mule"
        ) else None,
    }


def _add_garron_tack(sp: Dict) -> None:
    """`Slot_Tack_FreeClans`: madder/fir tartan saddlecloth, cast-bronze breast-disc & twin 50-L whisky firkins!"""
    bnames = [b[0] for b in sp["bones"]]
    tk = FaunaSkinnedAcc(bnames)
    # Madder & fir tartan wool saddlecloth draped over Spine/Chest
    P_pad = np.zeros((7, 9, 3), dtype=np.float64)
    for ri, z in enumerate(np.linspace(-0.34, 0.36, 7)):
        for ci, ang in enumerate(np.linspace(-1.32, 1.32, 9)):
            P_pad[ri, ci] = np.array([0.30 * math.sin(ang), 1.12 + 0.32 * math.cos(ang), z])
    tk.add_wing_sheet(P_pad, {"Spine": 0.7, "Chest": 0.3}, "tartan_freeclan", sub_v=(0.02, 0.50), thickness=0.016)
    # Wooden pack cross-trees
    for zt in (-0.18, 0.20):
        tk.add_tube([(-0.22, 1.32, zt), (0.0, 1.52, zt), (0.22, 1.32, zt)],
                    [[0.022, 0.022], [0.026, 0.026], [0.022, 0.022]], "Spine", "leather_qirba", n_seg=6)
    # Twin 50-L bronze-hooped charred oak whisky firkins slung port & starboard!
    for sx in (-0.36, 0.36):
        tk.add_tube([(sx, 1.18, -0.26), (sx, 1.18, 0.0), (sx, 1.18, 0.26)],
                    [[0.145, 0.145], [0.175, 0.175], [0.145, 0.145]], "Spine", "tartan_freeclan", sub_v=(0.58, 0.98), n_seg=12)
        for hz in (-0.19, 0.19):
            tk.add_tube([(sx, 1.18, hz - 0.02), (sx, 1.18, hz + 0.02)],
                        [[0.168, 0.168], [0.168, 0.168]], "Spine", "horn_bronze_eye", sub_v=(0.40, 0.68), n_seg=12)
    # Leather breastplate + reversible MC-06/BF-04 cast-bronze breast-disc!
    tk.add_tube([(-0.25, 1.16, 0.38), (0.0, 1.04, 0.69), (0.25, 1.16, 0.38)],
                [[0.018, 0.018], [0.022, 0.022], [0.018, 0.018]], "Chest", "leather_qirba", n_seg=6)
    tk.add_ellipsoid((0.0, 1.04, 0.71), (0.085, 0.085, 0.022), "Chest", "horn_bronze_eye", sub_v=(0.40, 0.68), n_lat=8, n_lon=12)
    sp["tack_slots"]["Slot_Tack_FreeClans"] = tk.finalize(ground_snap=False)


def _add_dromedary_salt_tack(sp: Dict) -> None:
    """`Slot_Tack_SaltTrain`: wooden hawiya cross-tree frame, 4x50 kg pink halite slabs, 2x30 L qirba waterbags & brass shurfat bell-collar!"""
    bnames = [b[0] for b in sp["bones"]]
    tk = FaunaSkinnedAcc(bnames)
    # Sadu woven hump blanket
    P_pad = np.zeros((7, 9, 3), dtype=np.float64)
    for ri, z in enumerate(np.linspace(-0.46, 0.44, 7)):
        for ci, ang in enumerate(np.linspace(-1.35, 1.35, 9)):
            P_pad[ri, ci] = np.array([0.38 * math.sin(ang), 1.54 + 0.48 * math.cos(ang), z])
    tk.add_wing_sheet(P_pad, {"Spine": 1.0}, "halite_pink", sub_v=(0.60, 0.98), thickness=0.018)
    # Wooden *hawiya* A-frame cross-trees front & rear of hump
    for zt in (-0.34, 0.32):
        tk.add_tube([(-0.36, 1.46, zt), (0.0, 2.22, zt), (0.36, 1.46, zt)],
                    [[0.028, 0.028], [0.032, 0.032], [0.028, 0.028]], "Spine", "leather_qirba", n_seg=6)
    # 4 x 50 kg corded pink-white Solta halite slabs (2 per flank!)
    for sx in (-0.45, 0.45):
        for sz, sy in ((-0.20, 1.58), (0.20, 1.58)):
            tk.add_box((sx, sy, sz), (0.048, 0.28, 0.17), "Spine", "halite_pink", sub_v=(0.02, 0.54),
                       rot3=rot_z(-0.18 if sx > 0 else 0.18), bevel=0.06)
            tk.add_box((sx, sy, sz), (0.054, 0.03, 0.18), "Spine", "leather_qirba",
                       rot3=rot_z(-0.18 if sx > 0 else 0.18))
        # Bloated 30 L goat-skin *qirba* waterbag slung beneath halite slabs!
        tk.add_ellipsoid((sx * 0.95, 1.24, 0.0), (0.12, 0.18, 0.22), "Spine", "leather_qirba", n_lat=8, n_lon=10)
    # Brass *shurfat* bell-collar around Neck1!
    tk.add_tube([(-0.16, 1.52, 0.86), (0.0, 1.32, 0.98), (0.16, 1.52, 0.86)],
                [[0.024, 0.024], [0.028, 0.028], [0.024, 0.024]], "Neck1", "halite_pink", sub_v=(0.60, 0.98), n_seg=8)
    for bx, by, bz in ((0.0, 1.24, 1.00), (-0.11, 1.32, 0.95), (0.11, 1.32, 0.95)):
        tk.add_ellipsoid((bx, by, bz), (0.032, 0.042, 0.032), "Neck1", "horn_bronze_eye", sub_v=(0.40, 0.68), n_lat=6, n_lon=8)
    sp["tack_slots"]["Slot_Tack_SaltTrain"] = tk.finalize(ground_snap=False)


HEX_BONES = [
    ("Body", None), ("Head", "Body"), ("Tail1", "Body"), ("Tail2", "Tail1"),
    ("ClawL", "Body"), ("ClawR", "Body"),
    ("LegFL_Up", "Body"), ("LegFL_Lo", "LegFL_Up"),
    ("LegFR_Up", "Body"), ("LegFR_Lo", "LegFR_Up"),
    ("LegML_Up", "Body"), ("LegML_Lo", "LegML_Up"),
    ("LegMR_Up", "Body"), ("LegMR_Lo", "LegMR_Up"),
    ("LegBL_Up", "Body"), ("LegBL_Lo", "LegBL_Up"),
    ("LegBR_Up", "Body"), ("LegBR_Lo", "LegBR_Up"),
]


def _build_hexapod_species(name: str, body_l: float, body_w: float, body_h: float,
                           tile: str, sub_v=(0.0, 1.0), is_crab: bool = False) -> Dict:
    by = body_h * (0.58 if is_crab else 0.52)
    hz = 0.5 * body_l
    hx = 0.5 * body_w

    jmap = {
        "Body":  (0.0, by, 0.0),
        "Head":  (0.0, by + 0.02, hz * 0.72),
        "Tail1": (0.0, by, -hz * 0.72),
        "Tail2": (0.0, by * 0.65, -hz * 1.15),
        "ClawL": ( hx * 0.62, by - 0.02, hz * 0.58),
        "ClawR": (-hx * 0.62, by - 0.02, hz * 0.58),
    }
    z_offs = (hz * 0.42, 0.0, -hz * 0.42)
    for (tag, z_o) in zip(("F", "M", "B"), z_offs):
        for s_sgn, ch in ((1.0, "L"), (-1.0, "R")):
            jmap[f"Leg{tag}{ch}_Up"] = (s_sgn * hx * 0.68, by - 0.02, z_o)
            jmap[f"Leg{tag}{ch}_Lo"] = (s_sgn * (hx + body_h * 0.42), by * 0.85, z_o + 0.02)

    bones = [(bn, pa, jmap[bn]) for bn, pa in HEX_BONES]
    bnames = [b[0] for b in bones]
    acc = FaunaSkinnedAcc(bnames)

    if is_crab:
        # Broad serrated oxidized-iron Boatmurder `rust_crab` carapace (1.00 m span!) + stalked eyes + 2 heavy chelae!
        acc.add_ellipsoid((0.0, by + 0.04, -0.02), (hx * 0.76, body_h * 0.40, hz * 0.78), "Body", tile, sub_v=sub_v, n_lat=10, n_lon=16)
        # Dorsal dew-collection ridges & marginal carapace spines
        for sx in (-1.0, 1.0):
            for k_s in range(4):
                ang_s = -0.5 + k_s * 0.34
                acc.add_box((sx * hx * 0.74 * math.cos(ang_s * 0.4), by + 0.03, math.sin(ang_s) * hz * 0.62),
                            (0.055, 0.016, 0.032), "Body", tile, sub_v=sub_v, rot3=rot_y(sx * ang_s))
            # Stalked turret eyes
            acc.add_tube([(sx * 0.08, by + 0.06, hz * 0.62), (sx * 0.11, by + 0.16, hz * 0.68)],
                         [[0.016, 0.016], [0.022, 0.022]], "Head", "horn_bronze_eye", sub_v=(0.76, 0.98), n_seg=6)
        # 2 Heavy asymmetric crusher & cutter chelae (`ClawL`, `ClawR`)!
        for s_sgn, cb, scale_c in ((1.0, "ClawL", 1.18), (-1.0, "ClawR", 0.92)):
            cp = np.array(jmap[cb], dtype=np.float64)
            el_c = cp + np.array([s_sgn * 0.15, -0.02, 0.16])
            tip_c = el_c + np.array([-s_sgn * 0.06, -0.04, 0.22])
            acc.add_tube([cp, el_c], [[0.038, 0.038], [0.048 * scale_c, 0.042 * scale_c]], cb, tile, sub_v=sub_v, n_seg=8)
            acc.add_ellipsoid(0.5 * (el_c + tip_c), (0.062 * scale_c, 0.052 * scale_c, 0.12), cb, tile, sub_v=sub_v)
            acc.add_tube([el_c + np.array([0.0, 0.03, 0.06]), tip_c + np.array([0.0, 0.01, 0.04])],
                         [[0.026 * scale_c, 0.022], [0.005, 0.005]], cb, "horn_bronze_eye", sub_v=(0.02, 0.34), n_seg=6)
    else:
        # Elongated segmented dorsal plates (`chamber_climber`, `scree_runner`, `gills_salt_licker`)
        c_pts = [
            [0.0, by * 0.55, -hz * 1.25],
            [0.0, by, -hz * 0.65],
            [0.0, by + body_h * 0.16, 0.0],
            [0.0, by + 0.04, hz * 0.65],
            [0.0, by * 0.80, hz * 1.02],
        ]
        c_rads = [
            [hx * 0.14, body_h * 0.12],
            [hx * 0.58, body_h * 0.34],
            [hx * 0.72, body_h * 0.40],
            [hx * 0.52, body_h * 0.30],
            [hx * 0.22, body_h * 0.18],
        ]
        acc.add_tube(catmull_rom(c_pts, 11), catmull_rom(c_rads, 11),
                     lambda s: _chain_w(s, ["Tail2", "Tail1", "Body", "Head"]), tile, sub_v=sub_v, n_seg=12)
        for sx in (-1.0, 1.0):
            acc.add_ellipsoid((sx * hx * 0.28, by + 0.04, hz * 0.84), (0.018, 0.018, 0.022), "Head", "horn_bronze_eye", sub_v=(0.76, 0.98), n_lat=6, n_lon=8)

    # 6 Jointed splayed walking/climbing legs touching y = 0.000 m!
    for tag, z_o in zip(("F", "M", "B"), z_offs):
        for s_sgn, ch in ((1.0, "L"), (-1.0, "R")):
            up_b, lo_b = f"Leg{tag}{ch}_Up", f"Leg{tag}{ch}_Lo"
            p_up = np.array(jmap[up_b], dtype=np.float64)
            p_lo = np.array(jmap[lo_b], dtype=np.float64)
            p_tip = np.array([s_sgn * hx, 0.005, z_o + (0.06 if tag == "F" else (-0.06 if tag == "B" else 0.0))])
            lr = 0.028 if is_crab else 0.024
            acc.add_tube([p_up, p_lo], [[lr * 1.15, lr * 1.15], [lr * 0.95, lr * 0.95]], up_b, tile, sub_v=sub_v, n_seg=7)
            acc.add_tube([p_lo, p_tip], [[lr * 0.90, lr * 0.90], [lr * 0.32, lr * 0.32]], lo_b, tile, sub_v=sub_v, n_seg=7)

    return {"name": name, "kind": "hexapod", "bones": bones, "mesh": acc.finalize(True), "tack_slots": {}, "hitch": None}


FLYER_BONES = [
    ("Body", None), ("Head", "Body"), ("Tail1", "Body"), ("Tail2", "Tail1"),
    ("WingL_In", "Body"), ("WingL_Out", "WingL_In"),
    ("WingR_In", "Body"), ("WingR_Out", "WingR_In"),
    ("LegL", "Body"), ("LegR", "Body"),
]


def _build_flyer_species(name: str, wingspan: float, body_l: float, is_moth: bool) -> Dict:
    by = 0.14 if is_moth else 0.28
    half_span = 0.5 * wingspan
    hz = 0.5 * body_l
    jmap = {
        "Body":      (0.0, by, 0.0),
        "Head":      (0.0, by + 0.02, hz * 0.75),
        "Tail1":     (0.0, by, -hz * 0.65),
        "Tail2":     (0.0, by + 0.01, -hz * 1.05),
        "WingL_In":  ( 0.04, by + 0.02, 0.04),
        "WingL_Out": ( half_span * 0.48, by + 0.04, 0.02),
        "WingR_In":  (-0.04, by + 0.02, 0.04),
        "WingR_Out": (-half_span * 0.48, by + 0.04, 0.02),
        "LegL":      ( 0.04, by - 0.03, 0.02),
        "LegR":      (-0.04, by - 0.03, 0.02),
    }
    bones = [(bn, pa, jmap[bn]) for bn, pa in FLYER_BONES]
    acc = FaunaSkinnedAcc([b[0] for b in bones])

    tile = "cut_hex_moth" if is_moth else "glider_wader"
    sub_body = (0.02, 0.46) if is_moth else (0.02, 0.46)
    sub_wing = (0.54, 0.98) if is_moth else (0.02, 0.46)

    # Fuselage / thorax-abdomen
    r_b = 0.042 if is_moth else 0.095
    acc.add_tube(
        [[0.0, by, -hz], [0.0, by + r_b * 0.2, 0.0], [0.0, by + 0.01, hz]],
        [[r_b * 0.35, r_b * 0.35], [r_b, r_b * 0.92], [r_b * 0.35, r_b * 0.35]],
        lambda s: _chain_w(s, ["Tail2", "Tail1", "Body", "Head"]), tile, sub_v=sub_body, n_seg=10
    )
    if is_moth:
        # Feathered warp-sensing antennae!
        for sx in (-1.0, 1.0):
            acc.add_tube([(sx * 0.018, by + 0.03, hz * 0.9), (sx * 0.075, by + 0.09, hz * 1.45)],
                         [[0.005, 0.005], [0.002, 0.012]], "Head", "horn_bronze_eye", sub_v=(0.40, 0.68), n_seg=6)
    else:
        # Twin forked venturi stabilizer tail vanes on `slot_glider`!
        for sx in (-1.0, 1.0):
            P_tv = np.array([
                [[0.0, by, -hz * 0.65], [sx * 0.28, by + 0.06, -hz * 1.15]],
                [[0.0, by, -hz * 0.95], [sx * 0.22, by + 0.05, -hz * 1.32]],
            ], dtype=np.float64)
            acc.add_wing_sheet(P_tv, {"Tail2": 1.0}, tile, sub_v=sub_wing, thickness=0.008)

    # Sculpted cambered wings (`wingspan` exact!)
    for sx, ch in ((1.0, "L"), (-1.0, "R")):
        nr_w, nc_w = 5, 7
        Pw = np.zeros((nr_w, nc_w, 3), dtype=np.float64)
        Wgrid = []
        chord0 = 0.22 if is_moth else 0.44
        for ri in range(nr_w):
            v_ch = ri / float(nr_w - 1)  # leading edge (0) -> trailing edge (1)
            row_w = []
            for ci in range(nc_w):
                u_sp = ci / float(nc_w - 1)  # root (0) -> wingtip (1)
                x = sx * (0.03 + (half_span - 0.03) * u_sp)
                sweep = -0.06 * u_sp if is_moth else -0.32 * (u_sp ** 1.4)
                chord = chord0 * (1.0 - 0.58 * (u_sp ** 1.3))
                if is_moth:
                    chord *= (1.15 - 0.35 * math.sin(u_sp * math.pi * 2.0))
                z = 0.10 + sweep + (0.5 - v_ch) * chord
                camber = (0.012 if is_moth else 0.035) * math.sin(math.pi * v_ch) * (1.0 - 0.5 * u_sp)
                dihedral = (0.03 if is_moth else 0.07) * u_sp
                Pw[ri, ci] = np.array([x, by + 0.02 + dihedral + camber, z])
                w_out = float(smoothstep(0.35, 0.65, u_sp))
                row_w.append({f"Wing{ch}_In": 1.0 - w_out, f"Wing{ch}_Out": w_out})
            Wgrid.append(row_w)
        if sx < 0:
            Pw = Pw[:, ::-1, :]
            Wgrid = [rw[::-1] for rw in Wgrid]
        acc.add_wing_sheet(Pw, Wgrid, tile, sub_v=sub_wing, thickness=0.006 if is_moth else 0.010)
        # Taloned perch legs reaching y = 0.000 m
        lp = np.array(jmap[f"Leg{ch}"], dtype=np.float64)
        acc.add_tube([lp, (sx * (0.05 if is_moth else 0.11), 0.004, 0.03)],
                     [[0.008 if is_moth else 0.018, 0.008 if is_moth else 0.018], [0.004, 0.004]],
                     f"Leg{ch}", "horn_bronze_eye", sub_v=(0.02, 0.34), n_seg=6)

    return {"name": name, "kind": "flyer", "bones": bones, "mesh": acc.finalize(True), "tack_slots": {}, "hitch": None}


def _build_silt_skipper() -> Dict:
    """7. `silt_skipper` (Jimjam Lake 0.65 m pectoral-walking amphibious mudskipper)."""
    bones = [
        ("Body", None, (0.0, 0.11, 0.02)),
        ("Head", "Body", (0.0, 0.13, 0.18)),
        ("DorsalSail", "Body", (0.0, 0.18, -0.02)),
        ("Tail1", "Body", (0.0, 0.09, -0.14)),
        ("Tail2", "Tail1", (0.0, 0.07, -0.32)),
        ("PecL_Arm", "Body", ( 0.075, 0.09, 0.11)),
        ("PecL_Fin", "PecL_Arm", ( 0.145, 0.02, 0.13)),
        ("PecR_Arm", "Body", (-0.075, 0.09, 0.11)),
        ("PecR_Fin", "PecR_Arm", (-0.145, 0.02, 0.13)),
    ]
    acc = FaunaSkinnedAcc([b[0] for b in bones])
    # Muscular tapered amphibious body (0.65 m L: z in [-0.36, +0.29])
    pts = [[0.0, 0.07, -0.36], [0.0, 0.08, -0.16], [0.0, 0.11, 0.02], [0.0, 0.13, 0.18], [0.0, 0.10, 0.29]]
    rads = [[0.008, 0.042], [0.038, 0.052], [0.068, 0.072], [0.082, 0.078], [0.058, 0.045]]
    acc.add_tube(catmull_rom(pts, 11), catmull_rom(rads, 11),
                 lambda s: _chain_w(s, ["Tail2", "Tail1", "Body", "Head"]), "mud_skipper", sub_v=(0.02, 0.50), n_seg=12)
    # Twin bulbous turret-mounted dorsal frog eyes!
    for sx in (-0.034, 0.034):
        acc.add_ellipsoid((sx, 0.215, 0.21), (0.026, 0.030, 0.026), "Head", "mud_skipper", sub_v=(0.02, 0.50), n_lat=8, n_lon=10)
        acc.add_ellipsoid((sx, 0.222, 0.23), (0.016, 0.016, 0.012), "Head", "horn_bronze_eye", sub_v=(0.76, 0.98), n_lat=6, n_lon=8)
    # Tall iridescent dorsal sail-fin (`DorsalSail`)
    P_sail = np.zeros((4, 7, 3), dtype=np.float64)
    for ri, yf in enumerate(np.linspace(0.0, 1.0, 4)):
        for ci, zf in enumerate(np.linspace(-0.22, 0.09, 7)):
            arch = math.sin(math.pi * (ci / 6.0))
            P_sail[ri, ci] = np.array([0.0, 0.14 + yf * (0.14 * arch + 0.02), zf])
    acc.add_wing_sheet(P_sail, {"DorsalSail": 1.0}, "mud_skipper", sub_v=(0.56, 0.98), thickness=0.006)
    # Muscular pectoral "crutch-walking" fin-limbs grounded at y = 0.000 m!
    for sx, ch in ((1.0, "L"), (-1.0, "R")):
        acc.add_tube([(sx * 0.072, 0.09, 0.11), (sx * 0.145, 0.025, 0.13)],
                     [[0.032, 0.028], [0.024, 0.018]], f"Pec{ch}_Arm", "mud_skipper", sub_v=(0.02, 0.50), n_seg=8)
        acc.add_box((sx * 0.165, 0.012, 0.14), (0.048, 0.010, 0.055), f"Pec{ch}_Fin", "mud_skipper", sub_v=(0.56, 0.98))
    return {"name": "silt_skipper", "kind": "skipper", "bones": bones, "mesh": acc.finalize(True), "tack_slots": {}, "hitch": None}


def _build_vapora_wader() -> Dict:
    """10. `vapora_wader` (Lake Vapora 1.50 m H long-legged thermal-steam wader)."""
    bones = [
        ("Pelvis", None, (0.0, 0.96, -0.04)),
        ("Chest", "Pelvis", (0.0, 1.02, 0.12)),
        ("Neck1", "Chest", (0.0, 1.18, 0.20)),
        ("Neck2", "Neck1", (0.0, 1.36, 0.16)),
        ("Head", "Neck2", (0.0, 1.46, 0.24)),
        ("Tail", "Pelvis", (0.0, 0.95, -0.24)),
        ("LegL_Up", "Pelvis", ( 0.09, 0.92, -0.02)),
        ("LegL_Lo", "LegL_Up", ( 0.095, 0.48, -0.05)),
        ("LegL_Foot", "LegL_Lo", ( 0.095, 0.02, 0.02)),
        ("LegR_Up", "Pelvis", (-0.09, 0.92, -0.02)),
        ("LegR_Lo", "LegR_Up", (-0.095, 0.48, -0.05)),
        ("LegR_Foot", "LegR_Lo", (-0.095, 0.02, 0.02)),
    ]
    acc = FaunaSkinnedAcc([b[0] for b in bones])
    # Plumed steam-coral ovoid body + tucked wings
    acc.add_tube([[0.0, 0.92, -0.32], [0.0, 0.98, -0.04], [0.0, 1.02, 0.18]],
                 [[0.03, 0.04], [0.14, 0.16], [0.11, 0.13]],
                 lambda s: _chain_w(s, ["Tail", "Pelvis", "Chest"]), "glider_wader", sub_v=(0.54, 0.98), n_seg=12)
    for sx in (-0.135, 0.135):
        acc.add_ellipsoid((sx, 0.99, -0.02), (0.035, 0.11, 0.22), "Chest", "glider_wader", sub_v=(0.02, 0.46))
    # Graceful S-curved neck reaching 1.50 m H + decurved mineral-filtering ibis/flamingo bill!
    n_pts = [[0.0, 1.04, 0.16], [0.0, 1.22, 0.22], [0.0, 1.38, 0.15], [0.0, 1.46, 0.24]]
    acc.add_tube(catmull_rom(n_pts, 10), [[0.042 - 0.016 * (i / 9.0)] * 2 for i in range(10)],
                 lambda s: _chain_w(s, ["Chest", "Neck1", "Neck2", "Head"]), "glider_wader", sub_v=(0.54, 0.98), n_seg=10)
    acc.add_ellipsoid((0.0, 1.465, 0.25), (0.042, 0.042, 0.052), "Head", "glider_wader", sub_v=(0.54, 0.98))
    # Decurved mineral-filtering bill
    acc.add_tube([[0.0, 1.46, 0.29], [0.0, 1.42, 0.41], [0.0, 1.32, 0.48]],
                 [[0.024, 0.028], [0.018, 0.022], [0.005, 0.008]], "Head", "horn_bronze_eye", sub_v=(0.02, 0.34), n_seg=8)
    # Ultra-slender heat-scaled stilt legs + splayed 3-toed wading feet on y = 0.000 m!
    for sx, ch in ((1.0, "L"), (-1.0, "R")):
        acc.add_tube([(sx * 0.09, 0.92, -0.02), (sx * 0.095, 0.48, -0.05)],
                     [[0.032, 0.035], [0.018, 0.018]], f"Leg{ch}_Up", "horn_bronze_eye", sub_v=(0.02, 0.34), n_seg=8)
        acc.add_tube([(sx * 0.095, 0.48, -0.05), (sx * 0.095, 0.02, 0.02)],
                     [[0.020, 0.020], [0.014, 0.014]], f"Leg{ch}_Lo", "horn_bronze_eye", sub_v=(0.02, 0.34), n_seg=8)
        for ti in (-1, 0, 1):
            acc.add_tube([(sx * 0.095, 0.018, 0.02), (sx * 0.095 + ti * 0.048, 0.005, 0.14)],
                         [[0.010, 0.008], [0.004, 0.004]], f"Leg{ch}_Foot", "horn_bronze_eye", sub_v=(0.02, 0.34), n_seg=6)
    return {"name": "vapora_wader", "kind": "wader", "bones": bones, "mesh": acc.finalize(True), "tack_slots": {}, "hitch": None}


def build_all_14_fauna() -> List[Dict]:
    garron = _build_quadruped_species(
        "fc_jarnhold_highland_garron", withers_h=1.46, body_l=1.52, body_r=(0.27, 0.31),
        neck_pts=[(0.0, 1.32, 0.68), (0.0, 1.52, 0.84), (0.0, 1.62, 0.96)],
        head_len=0.42, ear_len=0.14, tail_len=0.68, leg_r=0.055,
        coat_tile="garron_shaggy", shaggy_garron=True,
    )
    _add_garron_tack(garron)

    dromedary = _build_quadruped_species(
        "dasri_train_salt_dromedary", withers_h=1.82, body_l=1.78, body_r=(0.32, 0.38),
        neck_pts=[(0.0, 1.42, 0.86), (0.0, 1.68, 1.14), (0.0, 1.96, 1.28)],
        head_len=0.46, ear_len=0.09, tail_len=0.58, leg_r=0.056,
        coat_tile="dromedary_sand", hump_spec=(0.0, 1.83, -0.04, 0.32),  # hump apex = 2.15 m!
    )
    _add_dromedary_salt_tack(dromedary)

    basalt_mule = _build_quadruped_species(
        "strongbow_basalt_mule", withers_h=1.52, body_l=1.56, body_r=(0.28, 0.32),
        neck_pts=[(0.0, 1.34, 0.68), (0.0, 1.48, 0.84), (0.0, 1.56, 0.96)],
        head_len=0.44, ear_len=0.24, tail_len=0.55, leg_r=0.058,
        coat_tile="basalt_mule", blind_mule=True,
    )

    chamber_climber = _build_hexapod_species("chamber_climber", body_l=1.10, body_w=0.48, body_h=0.28, tile="cut_hex_moth", sub_v=(0.02, 0.46))
    lodestar_moth   = _build_flyer_species("lodestar_moth", wingspan=0.45, body_l=0.22, is_moth=True)
    rust_crab       = _build_hexapod_species("rust_crab", body_l=0.72, body_w=1.00, body_h=0.38, tile="rust_crab_shell", is_crab=True)
    silt_skipper    = _build_silt_skipper()
    scree_runner    = _build_hexapod_species("scree_runner", body_l=1.30, body_w=0.62, body_h=0.26, tile="scree_osteoderm")
    slot_glider     = _build_flyer_species("slot_glider", wingspan=2.60, body_l=1.05, is_moth=False)
    vapora_wader    = _build_vapora_wader()
    gills_licker    = _build_hexapod_species("gills_salt_licker", body_l=0.90, body_w=0.46, body_h=0.26, tile="brucite_crust")

    crater_caribou = _build_quadruped_species(
        "crater_caribou", withers_h=1.35, body_l=1.46, body_r=(0.24, 0.28),
        neck_pts=[(0.0, 1.24, 0.64), (0.0, 1.38, 0.80), (0.0, 1.48, 0.92)],
        head_len=0.38, ear_len=0.13, tail_len=0.18, leg_r=0.044,
        coat_tile="caribou_pelage", coat_sub=(0.02, 0.58), antlers=True,
    )

    suevite_lynx = _build_quadruped_species(
        "suevite_lynx", withers_h=0.75, body_l=0.88, body_r=(0.14, 0.16),
        neck_pts=[(0.0, 0.68, 0.38), (0.0, 0.76, 0.46), (0.0, 0.82, 0.52)],
        head_len=0.18, ear_len=0.10, tail_len=0.16, leg_r=0.036,
        coat_tile="suevite_spotted", coat_sub=(0.02, 0.98), lynx=True,
    )

    thermal_macaque = _build_quadruped_species(
        "thermal_macaque", withers_h=0.52, body_l=0.54, body_r=(0.13, 0.14),
        neck_pts=[(0.0, 0.48, 0.22), (0.0, 0.54, 0.26), (0.0, 0.58, 0.30)],
        head_len=0.14, ear_len=0.04, tail_len=0.12, leg_r=0.032,
        coat_tile="macaque_crimson", coat_sub=(0.02, 0.56), macaque=True,
    )

    return [
        garron, dromedary, basalt_mule, chamber_climber, lodestar_moth,
        rust_crab, silt_skipper, scree_runner, slot_glider, vapora_wader,
        gills_licker, crater_caribou, suevite_lynx, thermal_macaque,
    ]


def make_fauna_clip(species_list: List[Dict], mode: str, dur: float, n_frames: int):
    """Synthesize seamless locomotion (`walk`, `fly`) and `idle_graze` / `idle` clips across all 14 bauplans."""
    times = np.linspace(0.0, dur, n_frames, dtype=np.float32)
    tracks = {}

    for sp in species_list:
        sname = sp["name"]
        kind = sp["kind"]
        bnames = [b[0] for b in sp["bones"]]
        root_bn = bnames[0]
        root_rest = np.array(sp["bones"][0][2], dtype=np.float64)
        rots = {nm: [] for nm in bnames}
        root_tr = []

        for t in times:
            u = (float(t) / dur) % 1.0
            a1 = TAU * u
            a2 = TAU * 2.0 * u
            R = {nm: np.eye(3) for nm in bnames}
            d_pos = np.zeros(3)

            if mode in ("walk", "fly"):
                if kind == "quadruped":
                    d_pos[1] = 0.012 * math.cos(a2)
                    R["Pelvis"] = rot_z(0.02 * math.sin(a1))
                    R["Chest"] = rot_z(-0.02 * math.sin(a1))
                    R["Neck1"] = rot_x(0.04 * math.sin(a2))
                    R["Head"] = rot_x(-0.03 * math.sin(a2))
                    R["Tail1"] = rot_z(0.12 * math.sin(a1))
                    for pre, ph0 in (("FrontL", 0.0), ("FrontR", 0.5), ("BackL", 0.25), ("BackR", 0.75)):
                        ph = (u + ph0) % 1.0
                        sw = math.sin(TAU * ph)
                        lift = max(0.0, math.cos(TAU * ph))
                        R[f"{pre}_Up"] = rot_x(-0.32 * sw)
                        R[f"{pre}_Lo"] = rot_x(0.38 * lift)
                        R[f"{pre}_Foot"] = rot_x(0.32 * sw - 0.38 * lift)
                elif kind == "hexapod":
                    # Alternating-tripod hexapod scurry: (FL + MR + BL) vs (FR + ML + BR)!
                    d_pos[0] = 0.008 * math.sin(a1)
                    d_pos[1] = 0.006 * math.cos(a2)
                    R["Body"] = rot_y(0.045 * math.sin(a1))
                    R["Tail1"] = rot_y(-0.12 * math.sin(a1))
                    R["ClawL"] = rot_y(0.10 * math.sin(a1))
                    R["ClawR"] = rot_y(0.10 * math.sin(a1))
                    for ltag, ph0 in (("FL", 0.0), ("MR", 0.0), ("BL", 0.0), ("FR", 0.5), ("ML", 0.5), ("BR", 0.5)):
                        ph = (u + ph0) % 1.0
                        s_sgn = 1.0 if "L" in ltag else -1.0
                        R[f"Leg{ltag}_Up"] = rot_y(s_sgn * 0.28 * math.sin(TAU * ph)) @ rot_z(s_sgn * 0.22 * max(0.0, math.cos(TAU * ph)))
                        R[f"Leg{ltag}_Lo"] = rot_z(-s_sgn * 0.20 * max(0.0, math.cos(TAU * ph)))
                elif kind == "flyer":
                    is_moth = sname == "lodestar_moth"
                    amp = 0.62 if is_moth else 0.24
                    d_pos[1] = (0.04 if is_moth else 0.08) + (0.018 if is_moth else 0.032) * math.sin(a1)
                    flap = math.sin(a1)
                    lag = math.sin(a1 - 0.65)
                    R["Body"] = rot_x(-0.06 * flap)
                    R["WingL_In"]  = rot_z(amp * flap)
                    R["WingL_Out"] = rot_z(0.55 * amp * lag)
                    R["WingR_In"]  = rot_z(-amp * flap)
                    R["WingR_Out"] = rot_z(-0.55 * amp * lag)
                    R["Tail1"] = rot_x(0.08 * lag)
                elif kind == "skipper":
                    # Amphibious pectoral crutch-walk hop!
                    hop = max(0.0, math.sin(a1))
                    d_pos[1] = 0.025 * hop
                    R["Body"] = rot_x(-0.08 * hop)
                    R["DorsalSail"] = rot_z(0.08 * math.sin(a2))
                    R["Tail1"] = rot_y(0.18 * math.sin(a1))
                    R["Tail2"] = rot_y(0.24 * math.cos(a1))
                    for ch in ("L", "R"):
                        R[f"Pec{ch}_Arm"] = rot_x(-0.42 * math.cos(a1))
                        R[f"Pec{ch}_Fin"] = rot_x(0.35 * math.cos(a1))
                elif kind == "wader":
                    d_pos[1] = 0.016 * math.cos(a2)
                    R["Neck1"] = rot_x(0.06 * math.sin(a2))
                    R["Head"] = rot_x(-0.06 * math.sin(a2))
                    for ch, ph0 in (("L", 0.0), ("R", 0.5)):
                        ph = (u + ph0) % 1.0
                        sw = math.sin(TAU * ph)
                        lift = max(0.0, math.cos(TAU * ph))
                        R[f"Leg{ch}_Up"] = rot_x(-0.34 * sw - 0.25 * lift)
                        R[f"Leg{ch}_Lo"] = rot_x(0.55 * lift)
                        R[f"Leg{ch}_Foot"] = rot_x(0.34 * sw - 0.30 * lift)
            else:
                # `idle_graze` or `idle`: calm breathing + grazing browse / display!
                graze_w = float(smoothstep(0.15, 0.38, u) * (1.0 - smoothstep(0.68, 0.90, u))) if mode == "idle_graze" else 0.0
                breath = math.sin(a1)
                if kind == "quadruped":
                    d_pos[1] = 0.005 * breath
                    R["Neck1"] = rot_x(0.38 * graze_w - 0.02 * breath) @ rot_y(0.10 * math.sin(a2) * graze_w)
                    R["Neck2"] = rot_x(0.28 * graze_w)
                    R["Head"]  = rot_x(0.18 * graze_w + 0.05 * math.sin(a2)) @ rot_y(0.12 * math.sin(a1) * (1.0 - graze_w))
                    R["EarL"]  = rot_z(0.12 * math.sin(a2))
                    R["EarR"]  = rot_z(-0.12 * math.cos(a2))
                    R["Tail1"] = rot_z(0.16 * math.sin(a1))
                elif kind == "hexapod":
                    d_pos[1] = 0.004 * breath
                    R["Head"] = rot_y(0.14 * math.sin(a1)) @ rot_x(0.12 * graze_w)
                    R["ClawL"] = rot_y(0.18 * graze_w) @ rot_x(-0.14 * breath)
                    R["ClawR"] = rot_y(-0.18 * graze_w) @ rot_x(-0.14 * breath)
                    R["Tail1"] = rot_y(0.09 * math.sin(a1))
                elif kind == "flyer":
                    R["WingL_In"] = rot_z(0.14 * (0.5 + 0.5 * breath))
                    R["WingR_In"] = rot_z(-0.14 * (0.5 + 0.5 * breath))
                    R["Head"] = rot_y(0.12 * math.sin(a1))
                elif kind == "skipper":
                    # Territorial dorsal sail display + frog-eye scan!
                    R["Head"] = rot_y(0.16 * math.sin(a1))
                    R["DorsalSail"] = rot_x(-0.18 * graze_w) @ rot_z(0.06 * breath)
                    R["Tail1"] = rot_y(0.12 * math.sin(a1))
                elif kind == "wader":
                    # Mineral-water bill sweep!
                    R["Neck1"] = rot_x(0.52 * graze_w)
                    R["Neck2"] = rot_x(0.36 * graze_w)
                    R["Head"]  = rot_y(0.22 * math.sin(a2) * graze_w) @ rot_x(-0.22 * graze_w)

            root_tr.append(root_rest + d_pos)
            for nm in bnames:
                q = mat_quat(R[nm])
                if rots[nm] and np.dot(rots[nm][-1], q) < 0:
                    q = -q
                rots[nm].append(q)

        for nm in bnames:
            rots[nm][-1] = rots[nm][0].copy() if np.dot(rots[nm][-1], rots[nm][0]) >= 0 else -rots[nm][0].copy()
        root_tr[-1] = root_tr[0].copy()
        tracks[sname] = (
            root_bn,
            np.array(root_tr, dtype=np.float32),
            {nm: np.array(v, dtype=np.float32) for nm, v in rots.items()},
        )
    return times, tracks


def export_fauna_glb() -> None:
    print("=== Building Part 3C: Frontier Endemic Fauna & Mounts Rigged (14 Skeleton3D Species) ===")
    alb_jpg, nrm_jpg, orm_jpg = build_fauna_atlas()
    species_list = build_all_14_fauna()

    g = GlbBuilder("godot/tools/build_frontier_vehicles_and_fauna.py#fauna")
    g.j["images"] = [
        {"bufferView": g.view(alb_jpg), "mimeType": "image/jpeg", "name": "frontier_fauna_albedo"},
        {"bufferView": g.view(nrm_jpg), "mimeType": "image/jpeg", "name": "frontier_fauna_normal"},
        {"bufferView": g.view(orm_jpg), "mimeType": "image/jpeg", "name": "frontier_fauna_orm"},
    ]
    g.j["samplers"] = [{"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497}]
    g.j["textures"] = [{"sampler": 0, "source": i} for i in range(3)]
    g.j["materials"] = [{
        "name": "FrontierEndemicFaunaPBR",
        "pbrMetallicRoughness": {
            "baseColorTexture": {"index": 0},
            "metallicRoughnessTexture": {"index": 2},
            "metallicFactor": 1.0,
            "roughnessFactor": 1.0,
        },
        "normalTexture": {"index": 1, "scale": 1.0},
        "occlusionTexture": {"index": 2},
        "doubleSided": False,
    }]

    nodes: List[Dict] = []
    meshes: List[Dict] = []
    skins: List[Dict] = []
    root_indices: List[int] = []
    bone_node_map: Dict[Tuple[str, str], int] = {}

    def emit_skin_mesh(mname: str, mtuple) -> int:
        P, N, UV, JT, WT, TRI = mtuple
        idx_dt = np.uint16 if len(P) < 65536 else np.uint32
        midx = len(meshes)
        meshes.append({
            "name": mname,
            "primitives": [{
                "attributes": {
                    "POSITION":   g.acc(P, "VEC3", 34962, minmax=True),
                    "NORMAL":     g.acc(N, "VEC3", 34962),
                    "TEXCOORD_0": g.acc(UV, "VEC2", 34962),
                    "JOINTS_0":   g.acc(JT, "VEC4", 34962),
                    "WEIGHTS_0":  g.acc(WT, "VEC4", 34962, normalized=True),
                },
                "indices": g.acc(TRI.reshape(-1).astype(idx_dt), "SCALAR", 34963),
                "material": 0,
            }],
        })
        return midx

    for sp in species_list:
        sname = sp["name"]
        bones = sp["bones"]
        bidx = {b[0]: i for i, b in enumerate(bones)}
        jpos = [np.array(b[2], dtype=np.float64) for b in bones]

        r_idx = len(nodes)
        root_indices.append(r_idx)
        nodes.append({"name": sname, "translation": [0.0, 0.0, 0.0], "children": []})

        j_nodes: List[int] = []
        for i, (bname, pa_nm, _) in enumerate(bones):
            rel = jpos[i] if pa_nm is None else (jpos[i] - jpos[bidx[pa_nm]])
            ni = len(nodes)
            j_nodes.append(ni)
            bone_node_map[(sname, bname)] = ni
            nodes.append({
                "name": bname,
                "translation": [round(float(x), 5) for x in rel],
                "rotation": [0.0, 0.0, 0.0, 1.0],
            })
        for i, (_, pa_nm, _) in enumerate(bones):
            if pa_nm is None:
                nodes[r_idx]["children"].append(j_nodes[i])
            else:
                nodes[j_nodes[bidx[pa_nm]]].setdefault("children", []).append(j_nodes[i])

        ibm = np.zeros((len(bones), 4, 4), dtype=np.float32)
        for i in range(len(bones)):
            m4 = np.eye(4, dtype=np.float32)
            m4[:3, 3] = -jpos[i].astype(np.float32)
            ibm[i] = m4.T
        skin_i = len(skins)
        skins.append({
            "name": f"{sname}_Skeleton",
            "joints": j_nodes,
            "skeleton": j_nodes[0],
            "inverseBindMatrices": g.acc(ibm.reshape(-1, 16), "MAT4"),
        })

        midx = emit_skin_mesh(f"{sname}_Mesh", sp["mesh"])
        mnode_i = len(nodes)
        nodes.append({"name": f"{sname}_Mesh", "mesh": midx, "skin": skin_i})
        nodes[r_idx]["children"].append(mnode_i)

        tack_notes = []
        for tname, tmesh in sp["tack_slots"].items():
            tmidx = emit_skin_mesh(tname, tmesh)
            tni = len(nodes)
            nodes.append({"name": tname, "mesh": tmidx, "skin": skin_i, "extras": {"tack_slot": True}})
            nodes[r_idx]["children"].append(tni)
            tack_notes.append(f"{tname}({len(tmesh[5])}t)")

        if sp["hitch"] is not None:
            hi = len(nodes)
            nodes.append({"name": "HitchSocket", "translation": sp["hitch"], "extras": {"hitch_socket": True}})
            nodes[r_idx]["children"].append(hi)

        P = sp["mesh"][0]
        bmin, bmax = P.min(axis=0), P.max(axis=0)
        assert abs(bmin[1]) < 1e-4, f"{sname} not grounded (y_min={bmin[1]:.5f})!"
        t_str = f" | tack: {', '.join(tack_notes)}" if tack_notes else ""
        print(
            f"  {sname:<32} | {len(sp['mesh'][5]):4d} tris | "
            f"W={bmax[0]-bmin[0]:4.2f}m | H={bmax[1]:4.2f}m | L={bmax[2]-bmin[2]:4.2f}m{t_str}"
        )

    # Emit 4 animation clips (`walk`, `idle_graze`, `idle`, `fly`)
    anim_specs = [
        ("walk",       make_fauna_clip(species_list, "walk",       1.10, 23)),
        ("idle_graze", make_fauna_clip(species_list, "idle_graze", 3.20, 33)),
        ("idle",       make_fauna_clip(species_list, "idle",       2.00, 21)),
        ("fly",        make_fauna_clip(species_list, "fly",        0.85, 19)),
    ]
    animations = []
    for aname, (times, trk_map) in anim_specs:
        t_acc = g.acc(times, "SCALAR", minmax=True)
        samplers, channels = [], []
        for sp in species_list:
            sname = sp["name"]
            root_bn, r_tr, rots_d = trk_map[sname]
            p_acc = g.acc(r_tr, "VEC3", minmax=True)
            samplers.append({"input": t_acc, "output": p_acc, "interpolation": "LINEAR"})
            channels.append({
                "sampler": len(samplers) - 1,
                "target": {"node": bone_node_map[(sname, root_bn)], "path": "translation"},
            })
            for bname, q_arr in rots_d.items():
                q_acc = g.acc(q_arr, "VEC4")
                samplers.append({"input": t_acc, "output": q_acc, "interpolation": "LINEAR"})
                channels.append({
                    "sampler": len(samplers) - 1,
                    "target": {"node": bone_node_map[(sname, bname)], "path": "rotation"},
                })
        animations.append({
            "name": aname,
            "samplers": samplers,
            "channels": channels,
            "extras": {"loop": True},
        })

    g.j["nodes"] = nodes
    g.j["meshes"] = meshes
    g.j["skins"] = skins
    g.j["animations"] = animations
    g.j["scenes"] = [{"name": "FrontierEndemicFaunaRigged", "nodes": root_indices}]
    g.j["scene"] = 0

    glb_bytes = g.to_bytes()
    mib = len(glb_bytes) / (1024.0 * 1024.0)
    assert mib <= 3.50, f"frontier_endemic_fauna_rigged.glb size {mib:.3f} MiB exceeds 3.50 MiB!"
    OUT_FAUNA_GLB.parent.mkdir(parents=True, exist_ok=True)
    OUT_FAUNA_GLB.write_bytes(glb_bytes)
    print(f"[OK] Wrote {OUT_FAUNA_GLB.relative_to(REPO_ROOT).as_posix()} ({mib:.3f} MiB, {len(species_list)} species, {len(animations)} clips).")


def main() -> None:
    export_vehicles_glb()
    export_fauna_glb()


if __name__ == "__main__":
    main()
