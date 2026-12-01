#!/usr/bin/env python3
"""Build Tier 3 Rift, Dalab, Fellgangs & Kimr Rigged Fauna, Watercraft & Land Vehicles:
  1. godot/data/vehicles/rift_labyrinth_fauna_rigged.glb    (<= 3.5 MiB, 4 Skeleton3D Species)
     - dalab-lizard       (2.60m L x 0.95m W x 1.35m shoulder | 25 joints | walk, idle_graze, frill_flare)
     - rift-pack-hexapod  (2.90m L x 1.35m W x 1.55m carapace | 29 joints | walk, idle_graze)
     - great-aurochs      (7.20m L x 1.75m horns x 3.50m shoulder | 23 joints | 0 metal | walk, idle_graze, rite_charge)
     - two-snout-mammoth  (6.80m L x 4.60m shoulder | 31 joints w/ TrunkL_1..4 & TrunkR_1..4 | 0 metal | walk, idle_trunk_weave, boulder_hurl)
  2. godot/data/vehicles/rift_and_labyrinth_watercraft.glb  (<= 3.5 MiB, 4 Cultural Watercraft)
     - liz_eleven_rib_reed_barge  (2.60 x 9.80 x 2.10 m | 11 odd-count bone/cane ribs, pointed twin prows, zero iron/cloth)
     - liz_fen_harpoon_skiff      (1.15 x 4.80 x 0.95 m | dugout + chitin outrigger, bronze harpoon-rest, zero iron/cloth)
     - dalab_ledge_sail_barge     (3.60 x 12.80 x 9.40 m | Tiwanaku fret hull, Eye of Dalab deckhouse, Pivot_YardSail + 6 oars)
     - kimr_tusker_hide_bull_boat (2.35 x 2.55 x 0.88 m | STRICT 0.00 metalness willow/mammoth-rib & Twsgr rawhide coracle)
  3. godot/data/vehicles/fellgang_sledges_and_vardos.glb    (<= 2.5 MiB, 2 Fellgang Land Vehicles)
     - fg_traveller_bowtop_vardo  (2.15 x 4.65 x 3.05 m | harlequin bow-top vardo, Pivot_Axle_F, 4 spoked wheels, Slot_WinterTyreRunners, Slot_Variant_Kradz)
     - fg_tyre_runner_ice_sledge  (1.35 x 3.20 x 1.15 m | vulcanized truck-tyre & steel runners, NO SKABS roadsign sideboards)

Coordinate Convention: 1.0 unit = 1.00 m, +Y Up, +Z Forward, strictly grounded at y_min = 0.000 m, Lengyel VEC4 tangents, allow_nan=False.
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
from PIL import Image, ImageDraw, ImageFont

REPO_ROOT = Path(__file__).resolve().parents[2]
MAT_LIB_DIR = REPO_ROOT / "core" / "materials" / "library"
OUT_FAUNA_GLB = REPO_ROOT / "godot" / "data" / "vehicles" / "rift_labyrinth_fauna_rigged.glb"
OUT_WATERCRAFT_GLB = REPO_ROOT / "godot" / "data" / "vehicles" / "rift_and_labyrinth_watercraft.glb"
OUT_FELLGANG_GLB = REPO_ROOT / "godot" / "data" / "vehicles" / "fellgang_sledges_and_vardos.glb"

TAU = 2.0 * math.pi


# ==============================================================================
# 1. SHARED MATH, LENGYEL TANGENTS, PBR ENCODING & GLB 2.0 WRITER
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


def compute_lengyel_tangents(P: np.ndarray, N: np.ndarray, UV: np.ndarray, TRI: np.ndarray) -> np.ndarray:
    """Compute finite Lengyel VEC4 tangents (tx, ty, tz, handedness) with safe pole fallback."""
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
    t_ortho = tan1 - n64 * np.einsum("ij,ij->i", n64, tan1)[:, None]
    t_len = np.linalg.norm(t_ortho, axis=-1)
    fb_ref = np.where(np.abs(n64[:, 1:2]) < 0.9, [0.0, 1.0, 0.0], [1.0, 0.0, 0.0])
    fallback = np.cross(n64, fb_ref)
    fallback /= np.maximum(np.linalg.norm(fallback, axis=-1, keepdims=True), 1e-8)
    t_unit = np.where((t_len > 1e-5)[:, None], t_ortho / np.maximum(t_len, 1e-5)[:, None], fallback)
    handed = np.where(np.einsum("ij,ij->i", np.cross(n64, t_unit), tan2) < 0.0, -1.0, 1.0)
    T = np.column_stack([t_unit, handed]).astype(np.float32)
    assert np.all(np.isfinite(T)), "Non-finite Lengyel tangent!"
    return T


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


def _load_lib_rgb(rel_dir: str, tw: int, th: int) -> Optional[np.ndarray]:
    d = MAT_LIB_DIR / rel_dir
    if d.is_dir():
        for fn in ("albedo.jpg", "albedo.png", "color.jpg", "color.png"):
            fp = d / fn
            if fp.is_file() and fp.stat().st_size > 2048:
                with Image.open(fp) as im:
                    return np.asarray(im.convert("RGB").resize((tw, th), Image.Resampling.LANCZOS), dtype=np.float64) / 255.0
    return None


def _get_mono_font(size: int) -> ImageFont.FreeTypeFont | ImageFont.ImageFont:
    for p in ("C:/Windows/Fonts/consolab.ttf", "C:/Windows/Fonts/courbd.ttf", "C:/Windows/Fonts/arialbd.ttf"):
        if os.path.isfile(p):
            try:
                return ImageFont.truetype(p, size=size)
            except Exception:
                pass
    return ImageFont.load_default()


def _draw_leiwen_spiral(draw: ImageDraw.ImageDraw, cx: float, cy: float, half_s: float,
                        ccw: bool = False, fracture: bool = False, col=(210, 185, 110), w: int = 3):
    """Canonical Lizardmen squared thunder-spiral (with optional deliberate fracture 'the Lie')."""
    sgn = -1.0 if ccw else 1.0
    pts = [
        (cx - sgn * half_s, cy - half_s),
        (cx + sgn * half_s, cy - half_s),
        (cx + sgn * half_s, cy + half_s),
        (cx - sgn * 0.72 * half_s, cy + half_s),
        (cx - sgn * 0.72 * half_s, cy - 0.56 * half_s),
        (cx + sgn * 0.48 * half_s, cy - 0.56 * half_s),
        (cx + sgn * 0.48 * half_s, cy + 0.44 * half_s),
        (cx - sgn * 0.22 * half_s, cy + 0.44 * half_s),
        (cx - sgn * 0.22 * half_s, cy - 0.08 * half_s),
        (cx + sgn * 0.08 * half_s, cy - 0.08 * half_s),
    ]
    for i in range(len(pts) - 1):
        if fracture and i == 3:
            continue  # Deliberate break in the band ("the Lie")!
        draw.line([pts[i], pts[i + 1]], fill=col, width=w)


def _encode_jpg(arr: np.ndarray, quality: int = 92) -> bytes:
    im = Image.fromarray(np.round(np.clip(arr, 0.0, 1.0) * 255.0).astype(np.uint8), mode="RGB")
    buf = io.BytesIO()
    im.save(buf, format="JPEG", quality=quality, subsampling=1, optimize=True)
    return buf.getvalue()


def _height_to_normal_and_orm(height: np.ndarray, rough: np.ndarray, metal: np.ndarray,
                              ao: Optional[np.ndarray] = None, strength: float = 2.5):
    dh_dx = np.roll(height, -1, axis=1) - np.roll(height, 1, axis=1)
    dh_dy = np.roll(height, -1, axis=0) - np.roll(height, 1, axis=0)
    nx, ny = -dh_dx * strength, -dh_dy * strength
    nz = np.ones_like(nx)
    nlen = np.sqrt(nx * nx + ny * ny + nz * nz)
    nrm_rgb = np.stack([(nx / nlen) * 0.5 + 0.5, (ny / nlen) * 0.5 + 0.5, (nz / nlen) * 0.5 + 0.5], axis=-1)
    ao_ch = np.ones_like(rough) if ao is None else np.clip(ao, 0.2, 1.0)
    orm_rgb = np.stack([ao_ch, np.clip(rough, 0.04, 1.0), np.clip(metal, 0.0, 1.0)], axis=-1)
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
# 2. PART 3A: 4 RIGGED SKELETON3D FAUNA SPECIES (rift_labyrinth_fauna_rigged.glb)
# ==============================================================================

FAUNA_TILES: Dict[str, Tuple[float, float, float, float]] = {
    # Row 0: Saurian & Hexapod hides
    "dalab_lizard_hide":  (0.00, 0.00, 0.25, 0.25),  # Striped olive-sage/ochre Daranch varanid scales + cream belly
    "dalab_frill_membr":  (0.25, 0.00, 0.50, 0.25),  # Crimson-coral & turquoise ocellated throat frill membrane
    "hexapod_carapace":   (0.50, 0.00, 0.75, 0.25),  # Plated basalt-olive & amber Rift burden-beast osteoderm scutes
    "hexapod_limb_skin":  (0.75, 0.00, 1.00, 0.25),  # Leathery Rift joint-hide & dark horn claws (0 metal)
    # Row 1: Labyrinth Ice-Age Megafauna Pelage & Keratin (STRICT 0.00 METALNESS!)
    "aurochs_coat":       (0.00, 0.25, 0.25, 0.50),  # Shaggy black-brown Bos primigenius coat + pale dorsal eel-stripe
    "aurochs_horn_hoof":  (0.25, 0.25, 0.50, 0.50),  # Pale-base black-tipped lyre horn & cloven hoof (0.00 metal)
    "mammoth_russet":     (0.50, 0.25, 0.75, 0.50),  # Shaggy russet-umber woolly mammoth coat + coarse guard hair
    "mammoth_tusk_trunk": (0.75, 0.25, 1.00, 0.50),  # Top: banded mammoth tusk ivory; Bot: wrinkled twin-trunk skin (0.00 metal)
    # Row 2: Cultural Tack & Paint — Dalab & Lizardmen
    "dalab_fret_cloth":   (0.00, 0.50, 0.25, 0.75),  # Sacred terracotta, cream & turquoise Tiwanaku stepped-fret cloth
    "dalab_wicker_oak":   (0.25, 0.50, 0.50, 0.75),  # Top: plaited wicker pannier; Bot: Sprawl-oak draft yoke
    "liz_gila_lacquer":   (0.50, 0.50, 0.75, 0.75),  # Top: aposematic amber/oxblood Gila lacquer; Bot: bleached bone rib
    "liz_shang_bronze":   (0.75, 0.50, 1.00, 0.75),  # Verdigris Shang leiwen bronze pannier & clapperless bell
    # Row 3: Kimr Zero-Metal Rite/Funeral Warpaint + Shared Copper/Halite/Eye
    "kimr_ochre_paint":   (0.00, 0.75, 0.25, 1.00),  # STRICT 0.00 METAL: blood-ochre & kaolin handprints / tapu'at / mud smears
    "kimr_eye_nonmetal":  (0.25, 0.75, 0.50, 1.00),  # STRICT 0.00 METAL: glossy dark amber-brown megafauna eye
    "copper_leather":     (0.50, 0.75, 0.75, 1.00),  # Top: hammered Dalab copper rings; Bot: cured hide straps
    "halite_eye_saurian": (0.75, 0.75, 1.00, 1.00),  # Top: Skink halite/copper ingots; Bot: golden-slit saurian eye
}


def map_fauna_uv(tile: str, u, v, sub_v=(0.0, 1.0)) -> np.ndarray:
    u0, v0, u1, v1 = FAUNA_TILES[tile]
    pu, pv = 0.009, 0.009
    au0, au1 = u0 + pu, u1 - pu
    av0, av1 = v0 + pv, v1 - pv
    sv0 = av0 + (av1 - av0) * sub_v[0]
    sv1 = av0 + (av1 - av0) * sub_v[1]
    uu = au0 + np.clip(u, 0.0, 1.0) * (au1 - au0)
    vv = sv0 + np.clip(v, 0.0, 1.0) * (sv1 - sv0)
    return np.stack([uu, vv], axis=-1)


def build_fauna_pbr_atlas() -> Tuple[bytes, bytes, bytes, np.ndarray]:
    S = 1024
    tw = th = 256
    albedo = np.zeros((S, S, 3), dtype=np.float64)
    height = np.zeros((S, S), dtype=np.float64)
    rough = np.full((S, S), 0.72, dtype=np.float64)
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

    f_fur = _fbm(th, tw, [(10, 42, 0.55), (24, 84, 0.35), (6, 12, 0.25)], 6101)
    f_gen = _fbm(th, tw, [(14, 14, 0.55), (32, 32, 0.45)], 6102)
    strands = 0.5 + 0.5 * np.sin(xx * TAU * 18.0 + 2.4 * f_fur)
    scales = 0.5 + 0.5 * np.cos(xx * TAU * 20.0) * np.cos(yy * TAU * 20.0)

    lib_scute = _load_lib_rgb("leather.reptile.scute", tw, th)
    lib_chit = _load_lib_rgb("armor.osteoderm.scute", tw, th)
    lib_horn = _load_lib_rgb("keratin.beak.hornbill", tw, th)
    lib_wood = _load_lib_rgb("wood.beam", tw, th)

    # (0,0) dalab_lizard_hide: Striped olive-green & ochre-gold Daranch varanid livestock hide + cream belly
    stripes = 0.5 + 0.5 * np.cos(yy * TAU * 7.0 + 1.2 * f_gen)
    w_belly = smoothstep(0.74, 0.86, xx)
    liz_base = (
        np.array([0.24, 0.38, 0.21])[None, None, :] * (1.0 - 0.55 * stripes[:, :, None])
        + np.array([0.66, 0.54, 0.24])[None, None, :] * (0.55 * stripes[:, :, None])
    )
    if lib_scute is not None:
        liz_base = 0.65 * liz_base + 0.35 * lib_scute
    liz_alb = liz_base * (1.0 - w_belly[:, :, None]) + np.array([0.78, 0.75, 0.60])[None, None, :] * w_belly[:, :, None]
    put(0, 0, liz_alb * (0.86 + 0.24 * scales[:, :, None]), 0.65 * scales + 0.35 * f_gen, 0.44 + 0.16 * w_belly)

    # (1,0) dalab_frill_membr: Vivid terracotta-coral throat frill w/ turquoise sun-eye ocelli & pleated rays!
    rays = 0.5 + 0.5 * np.cos(xx * TAU * 9.0)
    oc_d = np.sqrt(((xx - 0.50) * 1.8) ** 2 + ((yy - 0.48) * 1.8) ** 2)
    oc_ring = np.exp(-(((oc_d - 0.34) / 0.08) ** 2))
    oc_core = (oc_d < 0.24).astype(np.float64)
    fr_alb = (
        np.array([0.82, 0.28, 0.18])[None, None, :] * (0.82 + 0.26 * rays[:, :, None])
        * (1.0 - oc_core[:, :, None])
        + np.array([0.16, 0.72, 0.70])[None, None, :] * oc_core[:, :, None]
        + np.array([0.94, 0.84, 0.46])[None, None, :] * (0.65 * oc_ring[:, :, None])
    )
    put(1, 0, fr_alb, 0.60 * rays, np.full((th, tw), 0.38))

    # (2,0) hexapod_carapace: Plated dark olive-basalt & aposematic amber Rift burden-beast scutes (0 metal)
    seg_groove = 1.0 - 0.48 * np.exp(-(((np.sin(yy * math.pi * 6.0)) / 0.07) ** 2))
    amber_band = smoothstep(0.62, 0.78, np.sin(yy * math.pi * 6.0))
    hx_base = (
        np.array([0.19, 0.25, 0.20])[None, None, :] * (1.0 - 0.45 * amber_band[:, :, None])
        + np.array([0.68, 0.44, 0.14])[None, None, :] * (0.45 * amber_band[:, :, None])
    )
    if lib_chit is not None:
        hx_base = 0.65 * hx_base + 0.35 * lib_chit * np.array([0.85, 0.92, 0.75])
    put(2, 0, hx_base * seg_groove[:, :, None] * (0.84 + 0.28 * f_gen[:, :, None]),
        0.70 * seg_groove + 0.30 * f_gen, 0.32 + 0.20 * (1.0 - seg_groove))

    # (3,0) hexapod_limb_skin: Pebbled dark Rift joint-hide (top) & keratin foot-claws (bottom) — 0 metal
    w_clw = smoothstep(0.64, 0.72, yy)
    hskin = np.array([0.26, 0.24, 0.20])[None, None, :] * (0.80 + 0.34 * scales[:, :, None])
    hclaw = np.array([0.15, 0.13, 0.11])[None, None, :] * (0.85 + 0.22 * f_fur[:, :, None])
    put(3, 0, hskin * (1.0 - w_clw)[:, :, None] + hclaw * w_clw[:, :, None],
        0.55 * scales * (1.0 - w_clw) + 0.40 * f_fur * w_clw, 0.62 * (1.0 - w_clw) + 0.36 * w_clw)

    # (0,1) aurochs_coat: Shaggy black-umber Ice Age Awrog bull coat + pale cream dorsal eel-stripe & muzzle ring (0.00 metal!)
    w_eel = smoothstep(0.84, 0.92, yy)
    aur_dark = np.array([0.11, 0.085, 0.070])[None, None, :] * (0.76 + 0.42 * (0.65 * f_fur + 0.35 * strands)[:, :, None])
    aur_eel = np.array([0.68, 0.60, 0.46])[None, None, :] * (0.84 + 0.24 * f_fur[:, :, None])
    put(0, 1, aur_dark * (1.0 - w_eel)[:, :, None] + aur_eel * w_eel[:, :, None],
        0.60 * f_fur + 0.40 * strands, np.full((th, tw), 0.85), np.zeros((th, tw)))

    # (1,1) aurochs_horn_hoof: Pale ivory-buff horn base grading to jet-black horn tips & cloven hooves (0.00 metal!)
    rings_h = 0.5 + 0.5 * np.sin(yy * TAU * 22.0 + 1.4 * f_gen)
    t_blk = smoothstep(0.38, 0.68, yy)
    h_ivory = np.array([0.82, 0.77, 0.64])
    h_black = np.array([0.11, 0.10, 0.10])
    h_col = (h_ivory[None, None, :] * (1.0 - t_blk)[:, :, None] + h_black[None, None, :] * t_blk[:, :, None])
    if lib_horn is not None:
        h_col = 0.75 * h_col + 0.25 * lib_horn
    put(1, 1, h_col * (0.86 + 0.20 * rings_h[:, :, None]),
        0.55 * rings_h + 0.35 * f_gen, 0.38 + 0.14 * t_blk, np.zeros((th, tw)))

    # (2,1) mammoth_russet: Shaggy russet-chestnut Twsnawd woolly mammoth coat + dark guard-hair skirt (0.00 metal!)
    w_skt = smoothstep(0.68, 0.82, yy)
    mam_top = np.array([0.44, 0.24, 0.14])[None, None, :]
    mam_skt = np.array([0.24, 0.13, 0.08])[None, None, :]
    mam_c = (mam_top * (1.0 - w_skt)[:, :, None] + mam_skt * w_skt[:, :, None]) * (0.76 + 0.42 * (0.60 * f_fur + 0.40 * strands)[:, :, None])
    put(2, 1, mam_c, 0.55 * f_fur + 0.45 * strands, np.full((th, tw), 0.88), np.zeros((th, tw)))

    # (3,1) mammoth_tusk_trunk: Top (0..0.52) Schreger-banded mammoth ivory tusk; Bot (0.52..1.0) wrinkled twin-trunk hide (0.00 metal!)
    w_trk = smoothstep(0.50, 0.55, yy)
    ivory_c = np.array([0.89, 0.85, 0.74])[None, None, :] * (0.90 + 0.14 * f_gen[:, :, None])
    wrink = 0.5 + 0.5 * np.sin(yy * TAU * 28.0 + 1.8 * f_gen)
    trunk_c = np.array([0.34, 0.22, 0.16])[None, None, :] * (0.78 + 0.32 * wrink[:, :, None])
    put(3, 1, ivory_c * (1.0 - w_trk)[:, :, None] + trunk_c * w_trk[:, :, None],
        0.25 * f_gen * (1.0 - w_trk) + 0.70 * wrink * w_trk,
        0.32 * (1.0 - w_trk) + 0.74 * w_trk, np.zeros((th, tw)))

    # (0,2) dalab_fret_cloth: Terracotta, cream & turquoise Tiwanaku stepped-fret saddle-cloth
    im_df = Image.new("RGB", (tw, th), (178, 58, 38))
    ddf = ImageDraw.Draw(im_df)
    ddf.rectangle([0, 0, tw, 36], fill=(28, 142, 140))
    ddf.rectangle([0, th - 36, tw, th], fill=(28, 142, 140))
    ddf.rectangle([0, 36, tw, 52], fill=(238, 228, 204))
    ddf.rectangle([0, th - 52, tw, th - 36], fill=(238, 228, 204))
    for fx in range(8, tw, 64):
        ddf.polygon([(fx, 168), (fx, 128), (fx + 16, 128), (fx + 16, 96), (fx + 48, 96),
                     (fx + 48, 128), (fx + 32, 128), (fx + 32, 168)],
                    fill=(238, 228, 204), outline=(28, 142, 140), width=2)
    weave = 0.5 + 0.25 * np.sin(xx * TAU * 36.0) + 0.25 * np.sin(yy * TAU * 36.0)
    df_arr = (np.asarray(im_df, dtype=np.float64) / 255.0) * (0.88 + 0.18 * weave[:, :, None])
    put(0, 2, df_arr, 0.55 * weave, np.full((th, tw), 0.78))

    # (1,2) dalab_wicker_oak: Top (0..0.52) plaited reed/wicker panniers; Bot (0.52..1.0) Sprawl-oak draft yoke
    w_oak = smoothstep(0.50, 0.55, yy)
    plait = 0.5 + 0.5 * np.sin(xx * TAU * 14.0 + 0.6 * np.sin(yy * TAU * 20.0))
    wick_c = np.array([0.66, 0.52, 0.30])[None, None, :] * (0.76 + 0.38 * plait[:, :, None])
    oak_c = (lib_wood if lib_wood is not None else np.array([0.44, 0.30, 0.17])[None, None, :] * (0.80 + 0.32 * strands[:, :, None]))
    put(1, 2, wick_c * (1.0 - w_oak)[:, :, None] + oak_c * w_oak[:, :, None],
        0.75 * plait * (1.0 - w_oak) + 0.45 * strands * w_oak, 0.68 * (1.0 - w_oak) + 0.54 * w_oak)

    # (2,2) liz_gila_lacquer: Top (0..0.54) Gila aposematic amber & oxblood urushi lacquer; Bot (0.54..1.0) carved hexapod bone
    w_bn = smoothstep(0.52, 0.56, yy)
    gila_band = ((np.floor(xx * 6.0) % 2.0) == 0.0).astype(np.float64)
    lac_c = (
        np.array([0.52, 0.08, 0.06])[None, None, :] * (1.0 - gila_band[:, :, None])
        + np.array([0.84, 0.54, 0.12])[None, None, :] * gila_band[:, :, None]
    ) * (0.88 + 0.18 * f_gen[:, :, None])
    bone_c = np.array([0.82, 0.78, 0.66])[None, None, :] * (0.88 + 0.18 * f_fur[:, :, None])
    put(2, 2, lac_c * (1.0 - w_bn)[:, :, None] + bone_c * w_bn[:, :, None],
        0.20 * f_gen * (1.0 - w_bn) + 0.40 * f_fur * w_bn,
        0.16 * (1.0 - w_bn) + 0.46 * w_bn)

    # (3,2) liz_shang_bronze: Patinated verdigris Shang leiwen bronze pannier & clapperless bianzhong bell
    im_bz = Image.new("RGB", (tw, th), (54, 134, 112))
    dbz = ImageDraw.Draw(im_bz)
    for ry_i in range(4):
        yb = ry_i * 64
        dbz.line([(0, yb + 4), (tw, yb + 4)], fill=(184, 146, 72), width=3)
        for cx_i in range(4):
            _draw_leiwen_spiral(dbz, cx_i * 64 + 32, yb + 34, 22.0,
                                ccw=((cx_i % 2) == 1), fracture=(ry_i == 1 and cx_i == 2),
                                col=(192, 152, 76), w=3)
    bz_arr = np.asarray(im_bz, dtype=np.float64) / 255.0
    rel_m = (bz_arr[..., 0] > 0.55).astype(np.float64)
    put(3, 2, bz_arr * (0.84 + 0.24 * f_gen[:, :, None]),
        0.65 * rel_m + 0.25 * f_gen, 0.48 - 0.20 * rel_m, 0.42 + 0.48 * rel_m)

    # (0,3) kimr_ochre_paint: STRICT 0.00 METALNESS — Red-ochre, dried mud & kaolin mourner handprints & Rite-Hunt stripes!
    im_kp = Image.new("RGB", (tw, th), (154, 48, 30))
    dkp = ImageDraw.Draw(im_kp)
    dkp.rectangle([0, 0, tw, 56], fill=(224, 214, 192))
    for st_x in range(16, tw, 36):
        dkp.line([(st_x, 8), (st_x - 6, 48)], fill=(154, 48, 30), width=8)
    # Mourner spread-finger handprints + dried river-mud bands
    dkp.rectangle([0, 172, tw, th], fill=(96, 78, 58))
    for hx_p, hy_p in ((56, 118), (132, 112), (204, 122)):
        dkp.ellipse([hx_p - 14, hy_p - 10, hx_p + 14, hy_p + 16], fill=(228, 218, 196))
        for fx_d, fy_d in ((-16, -24), (-7, -32), (2, -34), (11, -28), (19, -15)):
            dkp.line([(hx_p + fx_d // 2, hy_p - 4), (hx_p + fx_d, hy_p + fy_d)], fill=(228, 218, 196), width=4)
    kp_arr = (np.asarray(im_kp, dtype=np.float64) / 255.0) * (0.86 + 0.22 * f_fur[:, :, None])
    put(0, 3, kp_arr, 0.45 * f_fur, np.full((th, tw), 0.82), np.zeros((th, tw)))

    # (1,3) kimr_eye_nonmetal: STRICT 0.00 METALNESS — Glossy deep amber-umber megafauna eye!
    er_k = np.sqrt(((xx - 0.5) * 2.2) ** 2 + ((yy - 0.5) * 2.2) ** 2)
    pup_k = 1.0 - smoothstep(0.28, 0.46, er_k)
    eye_k = np.array([0.28, 0.16, 0.08])[None, None, :] * (1.0 - 0.84 * pup_k[:, :, None])
    put(1, 3, eye_k, np.zeros((th, tw)), np.full((th, tw), 0.10), np.zeros((th, tw)))

    # (2,3) copper_leather: Top (0..0.48) Dalab hammered copper nose/trace rings; Bot (0.48..1.0) cured hide straps (0 metal)
    w_hide = smoothstep(0.46, 0.52, yy)
    cop_c = np.array([0.82, 0.45, 0.25])[None, None, :] * (0.86 + 0.22 * f_gen[:, :, None])
    hid_c = np.array([0.32, 0.19, 0.11])[None, None, :] * (0.82 + 0.28 * f_gen[:, :, None])
    put(2, 3, cop_c * (1.0 - w_hide)[:, :, None] + hid_c * w_hide[:, :, None],
        0.35 * f_gen, 0.26 * (1.0 - w_hide) + 0.56 * w_hide, 0.90 * (1.0 - w_hide))

    # (3,3) halite_eye_saurian: Top (0..0.52) crystalline Skink halite blocks; Bot (0.52..1.0) golden vertical-slit saurian eye
    w_seye = smoothstep(0.50, 0.55, yy)
    hal_c = np.array([0.91, 0.88, 0.84])[None, None, :] * (0.88 + 0.18 * scales[:, :, None])
    slit = np.exp(-(((xx - 0.50) / 0.08) ** 2)) * (np.abs(yy - 0.77) < 0.18).astype(np.float64)
    seye_c = np.array([0.88, 0.68, 0.16])[None, None, :] * (1.0 - 0.92 * slit[:, :, None])
    put(3, 3, hal_c * (1.0 - w_seye)[:, :, None] + seye_c * w_seye[:, :, None],
        0.55 * scales * (1.0 - w_seye), 0.30 * (1.0 - w_seye) + 0.08 * w_seye, np.zeros((th, tw)))

    nrm_rgb, orm_rgb = _height_to_normal_and_orm(height, rough, metal, strength=2.5)
    return _encode_jpg(albedo, 92), _encode_jpg(nrm_rgb, 91), _encode_jpg(orm_rgb, 91), orm_rgb


class SkinnedAcc:
    """Multi-bone Hermite skinned mesh builder with automatic outward normals & Lengyel tangents."""
    def __init__(self, bone_names: List[str]):
        self.bidx = {nm: i for i, nm in enumerate(bone_names)}
        self.pos: List[np.ndarray] = []
        self.nrm: List[np.ndarray] = []
        self.uv: List[np.ndarray] = []
        self.jt: List[np.ndarray] = []
        self.wt: List[np.ndarray] = []
        self.tri: List[np.ndarray] = []
        self.v_count = 0

    def _pack_w(self, wspec) -> Tuple[np.ndarray, np.ndarray]:
        if isinstance(wspec, str):
            wdict = {wspec: 1.0}
        else:
            wdict = wspec
        items = [(self.bidx[k], float(v)) for k, v in wdict.items() if v > 1e-5]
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
            dP_dc[:, -1] = P[:, -1] - P[-1, -2] if False else (P[:, -1] - P[:, -2])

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
        if isinstance(weights_grid, (str, dict)):
            j4, w4 = self._pack_w(weights_grid)
            j_arr[:] = j4
            w_arr[:] = w4
        else:
            idx = 0
            for r in range(nr):
                for c in range(nc):
                    wspec = weights_grid[r][c] if isinstance(weights_grid[r], list) else weights_grid[r]
                    j_arr[idx], w_arr[idx] = self._pack_w(wspec)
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

    def add_tube(self, centers, radii_xy, weight_fn, tile: str, sub_v=(0.0, 1.0), n_seg: int = 14,
                 cap_start: bool = True, cap_end: bool = True, profile_fn=None, v_fn=None, up_hint=(0.0, 1.0, 0.0)):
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
        up0 = normalize(up_hint)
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
            if abs(tc[0]) < 1e-4 and abs(up_hint[0]) < 1e-4:
                b_sym = np.array([1.0 if b0[0] >= 0 else -1.0, 0.0, 0.0])
                nc_v = normalize(np.cross(tc, b_sym))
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
            w_row = weight_fn(s) if callable(weight_fn) else weight_fn
            row_w = []
            for c_i, a in enumerate(angs):
                dx, dy = rx * math.sin(a), ry * math.cos(a)
                if profile_fn is not None:
                    dx, dy = profile_fn(s, a, dx, dy)
                pt = ctr + bb * dx + nn * dy
                P[r, c_i] = pt
                vv = v_fn(s, a, pt) if v_fn is not None else s
                UV[r, c_i] = map_fauna_uv(tile, c_i / float(n_seg), vv, sub_v=sub_v)
                row_w.append(w_row(a, pt) if callable(w_row) else w_row)
            W_grid.append(row_w)
        self.add_grid(P, UV, W_grid, closed_u=True, flip=True)

    def add_box(self, center, half_xyz, bone_weights, tile: str, sub_v=(0.0, 1.0), rot3: Optional[np.ndarray] = None, bevel: float = 0.08):
        ctr = np.asarray(center, dtype=np.float64)
        hx, hy, hz = half_xyz
        R = np.eye(3) if rot3 is None else np.asarray(rot3, dtype=np.float64)
        b = min(bevel, 0.42)
        c_pts = [
            (-1 + b, 1), (1 - b, 1), (1, 1 - b), (1, -1 + b),
            (1 - b, -1), (-1 + b, -1), (-1, -1 + b), (-1, 1 - b), (-1 + b, 1),
        ]
        rows_y = [(-1.0, 0.002), (-0.98, 0.90), (-1.0 + b * 0.7, 1.0), (1.0 - b * 0.7, 1.0), (0.98, 0.90), (1.0, 0.002)]
        nr, nc = len(rows_y), len(c_pts)
        P = np.zeros((nr, nc, 3), dtype=np.float64)
        UV = np.zeros((nr, nc, 2), dtype=np.float64)
        Wg = []
        for r_i, (yf, sf) in enumerate(rows_y):
            vv = (yf + 1.0) * 0.5
            row_w = []
            for c_i, (xf, zf) in enumerate(c_pts):
                wp = ctr + R @ np.array([xf * hx * sf, yf * hy, zf * hz * sf])
                P[r_i, c_i] = wp
                UV[r_i, c_i] = map_fauna_uv(tile, c_i / float(nc - 1), vv, sub_v=sub_v)
                row_w.append(bone_weights(wp) if callable(bone_weights) else bone_weights)
            Wg.append(row_w)
        self.add_grid(P, UV, Wg, closed_u=True, flip=False)

    def add_torus_ring(self, center, normal_axis, major_r: float, minor_r: float, bone_weights,
                       tile: str, sub_v=(0.0, 1.0), n_maj: int = 12, n_min: int = 5):
        ctr = np.asarray(center, dtype=np.float64)
        n_ax = normalize(normal_axis)
        ref = np.array([0.0, 1.0, 0.0]) if abs(n_ax[1]) < 0.9 else np.array([1.0, 0.0, 0.0])
        u_ax = normalize(np.cross(ref, n_ax))
        v_ax = normalize(np.cross(n_ax, u_ax))
        nr, nc = n_maj + 1, n_min + 1
        P = np.zeros((nr, nc, 3), dtype=np.float64)
        UV = np.zeros((nr, nc, 2), dtype=np.float64)
        a_maj = np.linspace(0.0, TAU, nr); a_maj[-1] = 0.0
        a_min = np.linspace(0.0, TAU, nc); a_min[-1] = 0.0
        for i, th in enumerate(a_maj):
            radial = math.cos(th) * u_ax + math.sin(th) * v_ax
            rc = ctr + major_r * radial
            for j, ph in enumerate(a_min):
                P[i, j] = rc + minor_r * (math.cos(ph) * radial + math.sin(ph) * n_ax)
                UV[i, j] = map_fauna_uv(tile, j / float(n_min), i / float(n_maj), sub_v=sub_v)
        self.add_grid(P, UV, bone_weights, closed_u=True, flip=True)

    def add_double_sheet(self, P_front: np.ndarray, weights_grid, tile: str, sub_v=(0.0, 1.0), thick: float = 0.014):
        nr, nc, _ = P_front.shape
        UV = np.zeros((nr, nc, 2), dtype=np.float64)
        for r in range(nr):
            for c in range(nc):
                UV[r, c] = map_fauna_uv(tile, c / max(1.0, float(nc - 1)), r / max(1.0, float(nr - 1)), sub_v=sub_v)
        self.add_grid(P_front, UV, weights_grid, closed_u=False, flip=False)
        d1 = np.zeros_like(P_front); d2 = np.zeros_like(P_front)
        d1[1:-1] = P_front[2:] - P_front[:-2]; d1[0] = P_front[1] - P_front[0]; d1[-1] = P_front[-1] - P_front[-2]
        d2[:, 1:-1] = P_front[:, 2:] - P_front[:, :-2]; d2[:, 0] = P_front[:, 1] - P_front[:, 0]; d2[:, -1] = P_front[:, -1] - P_front[:, -2]
        N = np.cross(d2, d1)
        N /= np.maximum(np.linalg.norm(N, axis=-1, keepdims=True), 1e-9)
        self.add_grid(P_front - N * thick, UV, weights_grid, closed_u=False, flip=True)

    def add_hoof_leg(self, joints_xyz, radii_xz, foot_len: float, cloven: bool, weight_top: str,
                     leg_bones: List[str], coat_tile: str, coat_sub=(0.0, 1.0), hoof_tile: str = "aurochs_horn_hoof",
                     hoof_sub=(0.45, 0.96), n_seg: int = 10):
        """Continuous multi-ring vertical quadruped/megafauna leg grounded flush on y = 0.000 m."""
        p_hip, p_mid, p_fet = [np.asarray(p, dtype=np.float64) for p in joints_xyz]
        r_hip, r_mid, r_fet, r_hoof = radii_xz
        ring_specs = []
        for k in range(5):
            u = k / 4.0
            c = p_hip * (1.0 - u) + p_mid * u
            swell = 1.0 + 0.14 * math.sin(math.pi * u)
            rx = (r_hip[0] * (1 - u) + r_mid[0] * u) * swell
            rz = (r_hip[1] * (1 - u) + r_mid[1] * u) * swell
            w_top = max(0.0, 0.42 * (1.0 - u / 0.45))
            w_low = max(0.0, (u - 0.72) / 0.56)
            wd = {weight_top: w_top, leg_bones[0]: 1.0 - w_top - w_low, leg_bones[1]: w_low}
            ring_specs.append((c, rx, rz, 0.0, wd))
        for k in range(1, 5):
            u = k / 4.0
            c = p_mid * (1.0 - u) + p_fet * u
            rx = r_mid[0] * (1 - u) + r_fet[0] * u
            rz = r_mid[1] * (1 - u) + r_fet[1] * u
            w_up = max(0.0, 0.28 * (1.0 - u / 0.35))
            w_hf = max(0.0, (u - 0.75) / 0.50)
            wd = {leg_bones[0]: w_up, leg_bones[1]: 1.0 - w_up - w_hf, leg_bones[2]: w_hf}
            ring_specs.append((c, rx, rz, 0.0, wd))

        coronet = np.array([p_fet[0], max(0.06, p_fet[1] * 0.48), p_fet[2] + foot_len * 0.22])
        sole = np.array([p_fet[0], 0.0, p_fet[2] + foot_len * 0.40])
        ring_specs.append((coronet, r_hoof[0] * 0.94, r_hoof[1] * 0.92, 0.0, {leg_bones[1]: 0.2, leg_bones[2]: 0.8}))
        ring_specs.append((sole + np.array([0.0, 0.018, 0.0]), r_hoof[0] * 1.04, r_hoof[1] * 1.08, foot_len * 0.12, {leg_bones[2]: 1.0}))
        ring_specs.append((sole, r_hoof[0] * 1.02, r_hoof[1] * 1.06, foot_len * 0.12, {leg_bones[2]: 1.0}))
        ring_specs.append((sole, 0.003, 0.003, foot_len * 0.10, {leg_bones[2]: 1.0}))

        nc = n_seg + 1
        angs = np.linspace(0.0, TAU, nc); angs[-1] = 0.0
        for is_hoof, r_slice in ((False, ring_specs[:10]), (True, ring_specs[9:])):
            nr = len(r_slice)
            P = np.zeros((nr, nc, 3), dtype=np.float64)
            UV = np.zeros((nr, nc, 2), dtype=np.float64)
            Wg = []
            tl = hoof_tile if is_hoof else coat_tile
            sv = hoof_sub if is_hoof else coat_sub
            for r_i, (ctr, rx, rz, z_toe, wd) in enumerate(r_slice):
                vv = r_i / max(1.0, float(nr - 1))
                row_w = []
                for c_i, a in enumerate(angs):
                    sa, ca = math.sin(a), math.cos(a)
                    cleft = 1.0
                    if cloven and is_hoof and ca > 0.35 and r_i < nr - 1:
                        cleft = 1.0 - 0.24 * math.exp(-((sa / 0.28) ** 2))
                    P[r_i, c_i] = np.array([ctr[0] + rx * sa, ctr[1], ctr[2] + (rz * ca + (z_toe if ca > 0 else 0.0)) * cleft])
                    UV[r_i, c_i] = map_fauna_uv(tl, c_i / float(n_seg), vv, sub_v=sv)
                    row_w.append(wd)
                Wg.append(row_w)
            self.add_grid(P, UV, Wg, closed_u=True, flip=True)

    def finalize(self, ground_snap: bool = False):
        P = np.concatenate(self.pos, axis=0).astype(np.float32)
        if ground_snap:
            P[:, 1] -= float(P[:, 1].min())
        N = np.concatenate(self.nrm, axis=0).astype(np.float32)
        UV = np.concatenate(self.uv, axis=0).astype(np.float32)
        JT = np.concatenate(self.jt, axis=0).astype(np.uint8)
        WT = np.concatenate(self.wt, axis=0).astype(np.uint8)
        TRI = np.concatenate(self.tri, axis=0).astype(np.uint32)
        TAN = compute_lengyel_tangents(P, N, UV, TRI)
        return P, N, TAN, UV, JT, WT, TRI


def chain_w(t: float, bones: List[str]) -> Dict[str, float]:
    n = len(bones)
    if n == 1:
        return {bones[0]: 1.0}
    pos = float(np.clip(t, 0.0, 1.0)) * (n - 1)
    k = min(n - 2, int(math.floor(pos)))
    u = float(smoothstep(0.0, 1.0, pos - k))
    return {bones[k]: 1.0 - u, bones[k + 1]: u}


# ------------------------------------------------------------------------------
# Species 1: `dalab-lizard` (2.60 m L x 0.95 m W x 1.35 m shoulder, 25 joints)
# ------------------------------------------------------------------------------

def build_dalab_lizard() -> Dict:
    """Striped semi-erect Daranch varanid/archosaur livestock w/ expandable throat/neck frill
    (`Frill_L`, `Frill_R`) + `Tail1..4` + `Slot_Tack_DalabPack` & `Slot_Tack_DalabDraft`."""
    bones = [
        ("Pelvis",       None,           ( 0.00, 0.92, -0.34)),
        ("Spine",        "Pelvis",       ( 0.00, 1.02,  0.05)),
        ("Chest",        "Spine",        ( 0.00, 1.04,  0.44)),
        ("Neck1",        "Chest",        ( 0.00, 1.12,  0.66)),
        ("Neck2",        "Neck1",        ( 0.00, 1.24,  0.84)),
        ("Head",         "Neck2",        ( 0.00, 1.30,  0.98)),
        ("Jaw",          "Head",         ( 0.00, 1.24,  1.04)),
        ("Frill_L",      "Neck2",        ( 0.08, 1.26,  0.92)),
        ("Frill_R",      "Neck2",        (-0.08, 1.26,  0.92)),
        ("Tail1",        "Pelvis",       ( 0.00, 0.88, -0.58)),
        ("Tail2",        "Tail1",        ( 0.00, 0.76, -0.86)),
        ("Tail3",        "Tail2",        ( 0.00, 0.62, -1.10)),
        ("Tail4",        "Tail3",        ( 0.00, 0.48, -1.28)),
        ("FrontL_Upper", "Chest",        ( 0.24, 0.88,  0.44)),
        ("FrontL_Lower", "FrontL_Upper", ( 0.36, 0.46,  0.48)),
        ("FrontL_Foot",  "FrontL_Lower", ( 0.35, 0.12,  0.54)),
        ("FrontR_Upper", "Chest",        (-0.24, 0.88,  0.44)),
        ("FrontR_Lower", "FrontR_Upper", (-0.36, 0.46,  0.48)),
        ("FrontR_Foot",  "FrontR_Lower", (-0.35, 0.12,  0.54)),
        ("BackL_Upper",  "Pelvis",       ( 0.25, 0.86, -0.34)),
        ("BackL_Lower",  "BackL_Upper",  ( 0.38, 0.44, -0.44)),
        ("BackL_Foot",   "BackL_Lower",  ( 0.36, 0.12, -0.36)),
        ("BackR_Upper",  "Pelvis",       (-0.25, 0.86, -0.34)),
        ("BackR_Lower",  "BackR_Upper",  (-0.38, 0.44, -0.44)),
        ("BackR_Foot",   "BackR_Lower",  (-0.36, 0.12, -0.36)),
    ]
    assert len(bones) == 25
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2], dtype=np.float64) for b in bones}
    acc = SkinnedAcc(bnames)

    # Continuous muscular varanid/archosaur tail -> torso -> shoulder (apex 1.35 m!) -> snout (2.60 m total L: z in [-1.32, +1.28])
    knots = [
        [0.0, 0.44, -1.30, 0.025, 0.032],
        [0.0, 0.60, -1.12, 0.065, 0.085],
        [0.0, 0.76, -0.86, 0.120, 0.145],
        [0.0, 0.90, -0.56, 0.195, 0.215],
        [0.0, 0.98, -0.22, 0.265, 0.265],
        [0.0, 1.04,  0.16, 0.280, 0.285],
        [0.0, 1.07,  0.44, 0.245, 0.280],  # Shoulder dorsal ridge: 1.07 + 0.28 = 1.350 m!
        [0.0, 1.15,  0.68, 0.165, 0.185],
        [0.0, 1.25,  0.88, 0.135, 0.145],
        [0.0, 1.29,  1.04, 0.125, 0.115],
        [0.0, 1.25,  1.18, 0.088, 0.082],
        [0.0, 1.21,  1.265, 0.055, 0.052], # Snout tip (+cap -> +1.285 m; -1.315..+1.285 = 2.60 m L!)
    ]
    sp = catmull_rom(knots, 28)
    spine_chain = ["Tail4", "Tail3", "Tail2", "Tail1", "Pelvis", "Spine", "Chest", "Neck1", "Neck2", "Head", "Head"]
    acc.add_tube(sp[:, :3], sp[:, 3:5], lambda s: chain_w(s, spine_chain), "dalab_lizard_hide", n_seg=16)

    # Articulated lower jaw + dorsal serrated saurian spine scutes
    acc.add_tube([[0.0, 1.22, 0.99], [0.0, 1.18, 1.13], [0.0, 1.17, 1.24]],
                 [[0.095, 0.048], [0.072, 0.038], [0.042, 0.024]], "Jaw", "dalab_lizard_hide", sub_v=(0.10, 0.90), n_seg=10)
    for sc_z in np.linspace(-0.92, 0.78, 13):
        y_est = 0.78 + 0.56 * float(smoothstep(-0.95, 0.35, sc_z)) * (1.0 - 0.18 * float(smoothstep(0.45, 0.80, sc_z)))
        w_sc = chain_w((sc_z + 1.15) / 2.25, ["Tail3", "Tail2", "Tail1", "Pelvis", "Spine", "Chest", "Neck1", "Neck2"])
        acc.add_box((0.0, y_est, float(sc_z)), (0.014, 0.036, 0.042), w_sc, "dalab_frill_membr", rot3=rot_x(-0.22), bevel=0.25)

    # Golden vertical-slit saurian eyes
    for s in (-1.0, 1.0):
        acc.add_box((s * 0.112, 1.30, 1.07), (0.018, 0.024, 0.028), "Head", "halite_eye_saurian", sub_v=(0.56, 0.96), bevel=0.38)

    # Expandable pleated throat/neck frill fans (`Frill_L`, `Frill_R` — tucked neatly along neck at rest, flaring wide in `frill_flare`!)
    for s, fb in ((1.0, "Frill_L"), (-1.0, "Frill_R")):
        piv = jmap[fb]
        nr_f, nc_f = 6, 7
        Pf = np.zeros((nr_f, nc_f, 3), dtype=np.float64)
        Wf = []
        for ri in range(nr_f):
            ur = ri / float(nr_f - 1)  # root (0) -> outer scalloped frill margin (1)
            rw = []
            for ci in range(nc_f):
                va = -0.85 + 1.75 * (ci / float(nc_f - 1))  # upper ear-horn -> throat dewlap
                pleat = 0.018 * math.sin(ci * math.pi * 2.0) * ur
                rad = 0.30 * ur
                # At rest, swept mostly backward (-Z) and slightly outward (X) within 0.95 m total width!
                dx = s * (0.05 + rad * (0.55 + 0.25 * math.cos(va)) + pleat)
                dy = rad * math.sin(va) * 0.82
                dz = -rad * 0.74
                Pf[ri, ci] = piv + np.array([dx, dy, dz])
                w_fr = float(smoothstep(0.05, 0.35, ur))
                rw.append({"Neck2": 1.0 - w_fr, fb: w_fr})
            Wf.append(rw)
        if s < 0:
            Pf = Pf[:, ::-1, :]
            Wf = [rw[::-1] for rw in Wf]
        acc.add_double_sheet(Pf, Wf, "dalab_frill_membr", thick=0.010)

    # 4 Semi-erect clawed Daranch saurian limbs spanning exact 0.95 m W (x in [-0.475, +0.475]), feet flush on y = 0.000 m!
    for s, pre, wtop in ((1.0, "FrontL", "Chest"), (-1.0, "FrontR", "Chest"),
                         (1.0, "BackL", "Pelvis"), (-1.0, "BackR", "Pelvis")):
        p_up, p_lo, p_ft = jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Foot"]
        acc.add_tube([p_up, p_lo], [[0.115, 0.125], [0.078, 0.082]],
                     lambda u, wt=wtop, b0=f"{pre}_Upper", b1=f"{pre}_Lower": {wt: max(0.0, 0.35 * (1 - 2 * u)), b0: 1.0 - max(0.0, 0.35 * (1 - 2 * u)) - max(0.0, (u - 0.75) * 2), b1: max(0.0, (u - 0.75) * 2)},
                     "dalab_lizard_hide", n_seg=10)
        acc.add_tube([p_lo, p_ft], [[0.076, 0.080], [0.062, 0.065]],
                     lambda u, b1=f"{pre}_Lower", b2=f"{pre}_Foot": {b1: 1.0 - max(0.0, (u - 0.65) * 2.2), b2: max(0.0, (u - 0.65) * 2.2)},
                     "dalab_lizard_hide", n_seg=9)
        # Plantigrade/semi-digitigrade 4-clawed saurian footpad resting flush on y = 0.000 m!
        acc.add_box((p_ft[0], 0.032, p_ft[2] + 0.04), (0.075, 0.032, 0.095), f"{pre}_Foot", "dalab_lizard_hide", bevel=0.22)
        for ti, ta in enumerate((-0.42, -0.14, 0.14, 0.42)):
            tx0 = p_ft[0] + 0.058 * math.sin(ta)
            tz0 = p_ft[2] + 0.11 + 0.03 * math.cos(ta)
            acc.add_tube([[tx0, 0.028, tz0], [tx0 + 0.025 * math.sin(ta), 0.010, tz0 + 0.085]],
                         [[0.018, 0.016], [0.005, 0.005]], f"{pre}_Foot", "hexapod_limb_skin", sub_v=(0.68, 0.98), n_seg=6)

    # Detachable `Slot_Tack_DalabPack`: Tiwanaku stepped-fret saddle-cloth + twin wicker panniers + copper nose-ring
    tp = SkinnedAcc(bnames)
    P_pad = np.zeros((8, 11, 3), dtype=np.float64)
    for ri, z in enumerate(np.linspace(-0.28, 0.38, 8)):
        for ci, ang in enumerate(np.linspace(-1.28, 1.28, 11)):
            P_pad[ri, ci] = np.array([0.295 * math.sin(ang), 1.01 + 0.305 * math.cos(ang), z])
    tp.add_double_sheet(P_pad, {"Spine": 0.65, "Chest": 0.35}, "dalab_fret_cloth", thick=0.018)
    for s in (-1.0, 1.0):
        tp.add_box((s * 0.34, 0.98, 0.02), (0.105, 0.165, 0.24), {"Spine": 0.70, "Chest": 0.30},
                   "dalab_wicker_oak", sub_v=(0.02, 0.48), rot3=rot_z(-s * 0.12), bevel=0.18)
        tp.add_box((s * 0.35, 1.15, 0.02), (0.112, 0.028, 0.25), {"Spine": 0.70, "Chest": 0.30},
                   "dalab_fret_cloth", rot3=rot_z(-s * 0.12), bevel=0.20)
    tp.add_torus_ring((0.0, 1.18, 1.27), (0.0, 0.25, 1.0), 0.036, 0.008, "Head", "copper_leather", sub_v=(0.04, 0.44))

    # Detachable `Slot_Tack_DalabDraft`: Sprawl-oak breast-yoke & hammered copper trace-rings at HitchSocket y = 1.05 m!
    td = SkinnedAcc(bnames)
    yk_pts = catmull_rom([
        [-0.34, 0.98, 0.44], [-0.26, 1.05, 0.64], [0.0, 1.05, 0.74], [0.26, 1.05, 0.64], [0.34, 0.98, 0.44],
    ], 11)
    td.add_tube(yk_pts, [[0.028, 0.038]] * 11, {"Chest": 0.78, "Neck1": 0.22}, "dalab_wicker_oak", sub_v=(0.54, 0.98), n_seg=8)
    td.add_tube([[-0.22, 1.32, 0.46], [0.0, 1.37, 0.48], [0.22, 1.32, 0.46]],
                [[0.022, 0.016]] * 3, {"Chest": 0.85, "Spine": 0.15}, "copper_leather", sub_v=(0.54, 0.96), n_seg=6)
    for s in (-1.0, 1.0):
        td.add_torus_ring((s * 0.34, 1.05, 0.48), (1.0, 0.0, 0.0), 0.040, 0.010, {"Chest": 0.85, "Neck1": 0.15},
                          "copper_leather", sub_v=(0.04, 0.44))
    td.add_torus_ring((0.0, 1.05, 0.76), (0.0, 0.0, 1.0), 0.042, 0.010, {"Chest": 0.75, "Neck1": 0.25},
                      "copper_leather", sub_v=(0.04, 0.44))

    P_dlz, N_dlz, T_dlz, UV_dlz, JT_dlz, WT_dlz, TRI_dlz = acc.finalize(ground_snap=True)
    # Exact envelope calibration: 0.95 m W, 2.60 m L, 1.35 m shoulder (1.38 m brow)
    P_dlz[:, 0] *= 0.950 / float(P_dlz[:, 0].max() - P_dlz[:, 0].min())
    P_dlz[:, 2] *= 2.600 / float(P_dlz[:, 2].max() - P_dlz[:, 2].min())
    P_dlz[:, 1] *= 1.380 / float(P_dlz[:, 1].max())
    T_dlz = compute_lengyel_tangents(P_dlz, N_dlz, UV_dlz, TRI_dlz)

    return {
        "name": "dalab-lizard",
        "kind": "saurian",
        "bones": bones,
        "mesh": (P_dlz, N_dlz, T_dlz, UV_dlz, JT_dlz, WT_dlz, TRI_dlz),
        "tack_slots": {
            "Slot_Tack_DalabPack":  tp.finalize(ground_snap=False),
            "Slot_Tack_DalabDraft": td.finalize(ground_snap=False),
        },
        "hitch": [0.0, 1.05, 0.76],
    }


# ------------------------------------------------------------------------------
# Species 2: `rift-pack-hexapod` (2.90 m L x 1.35 m W x 1.55 m carapace, 29 joints)
# ------------------------------------------------------------------------------

def build_rift_pack_hexapod() -> Dict:
    """Non-insectoid plated 6-limbed Rift burden beast w/ clubbed tail-spine & 29-joint Skeleton3D
    driving 6-beat tripod hexapod walk & idle_graze + Slot_Tack_LizBronzeCradle (Zero iron, zero cloth!)."""
    bones = [
        ("Pelvis",      None,          ( 0.00, 0.94, -0.58)),
        ("Spine",       "Pelvis",      ( 0.00, 1.02, -0.18)),
        ("MidThorax",   "Spine",       ( 0.00, 1.04,  0.18)),
        ("Chest",       "MidThorax",   ( 0.00, 0.98,  0.56)),
        ("Neck1",       "Chest",       ( 0.00, 0.90,  0.86)),
        ("Head",        "Neck1",       ( 0.00, 0.84,  1.08)),
        ("Jaw",         "Head",        ( 0.00, 0.75,  1.12)),
        ("Tail1",       "Pelvis",      ( 0.00, 0.86, -0.88)),
        ("Tail2",       "Tail1",       ( 0.00, 0.76, -1.14)),
        ("Tail3",       "Tail2",       ( 0.00, 0.68, -1.32)),
        ("TailClub",    "Tail3",       ( 0.00, 0.64, -1.44)),
    ]
    leg_specs = [
        ("FL", "Chest",      0.56,  0.08),
        ("FR", "Chest",      0.56,  0.08),
        ("ML", "MidThorax",  0.04,  0.00),
        ("MR", "MidThorax",  0.04,  0.00),
        ("BL", "Pelvis",    -0.52, -0.08),
        ("BR", "Pelvis",    -0.52, -0.08),
    ]
    for tag, parent_b, lz, dz_ft in leg_specs:
        s = 1.0 if "L" in tag else -1.0
        bones.append((f"Leg{tag}_Upper", parent_b,        (s * 0.36, 0.88, lz)))
        bones.append((f"Leg{tag}_Lower", f"Leg{tag}_Upper", (s * 0.57, 0.50, lz + dz_ft * 0.5)))
        bones.append((f"Leg{tag}_Foot",  f"Leg{tag}_Lower", (s * 0.54, 0.12, lz + dz_ft)))
    assert len(bones) == 29, f"Expected 29 joints on rift-pack-hexapod, got {len(bones)}"

    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2], dtype=np.float64) for b in bones}
    acc = SkinnedAcc(bnames)

    # 1. Underbody & armored beaked synapsid/reptilian head + spiked tail-club (z in [-1.52, +1.38] = 2.90 m L!)
    body_knots = [
        [0.0, 0.64, -1.49, 0.045, 0.045],
        [0.0, 0.65, -1.38, 0.145, 0.115],  # Heavy osteoderm tail-club!
        [0.0, 0.72, -1.16, 0.105, 0.105],
        [0.0, 0.84, -0.88, 0.185, 0.185],
        [0.0, 0.94, -0.48, 0.360, 0.300],
        [0.0, 0.98,  0.04, 0.410, 0.340],
        [0.0, 0.94,  0.56, 0.350, 0.290],
        [0.0, 0.88,  0.88, 0.230, 0.220],
        [0.0, 0.83,  1.14, 0.185, 0.175],
        [0.0, 0.74,  1.34, 0.110, 0.105],  # Blunt keratinous beak snout (+cap -> +1.38 m!)
    ]
    sp_b = catmull_rom(body_knots, 26)
    ax_chain = ["TailClub", "Tail3", "Tail2", "Tail1", "Pelvis", "Spine", "MidThorax", "Chest", "Neck1", "Head"]
    acc.add_tube(sp_b[:, :3], sp_b[:, 3:5], lambda s: chain_w(s, ax_chain), "hexapod_limb_skin", sub_v=(0.04, 0.58), n_seg=14)

    # Lateral tail-club spikes + articulated lower beak-jaw + turret eyes
    for s in (-1.0, 1.0):
        for dz_c, r_c in ((-1.44, 0.042), (-1.34, 0.048)):
            acc.add_tube([[s * 0.11, 0.65, dz_c], [s * 0.25, 0.67, dz_c - 0.03]],
                         [[r_c, r_c * 0.8], [0.008, 0.008]], "TailClub", "liz_gila_lacquer", sub_v=(0.58, 0.98), n_seg=6)
        acc.add_box((s * 0.165, 0.86, 1.15), (0.022, 0.026, 0.032), "Head", "halite_eye_saurian", sub_v=(0.56, 0.96), bevel=0.38)
    acc.add_tube([[0.0, 0.74, 1.08], [0.0, 0.68, 1.29]], [[0.12, 0.055], [0.07, 0.032]],
                 "Jaw", "hexapod_carapace", n_seg=8)

    # 2. Great Imbricated 5-Plate Dorsal Rift Carapace Dome peaking at exact y = 1.550 m!
    nr_c, nc_c = 17, 19
    P_car = np.zeros((nr_c, nc_c, 3), dtype=np.float64)
    W_car = []
    zs_c = np.linspace(-0.88, 0.82, nr_c)
    for ri, zc in enumerate(zs_c):
        sz = ri / float(nr_c - 1)
        long_env = math.sin(math.pi * (0.08 + 0.84 * sz))
        seg_step = 0.024 * math.cos(sz * 5.0 * TAU)
        w_row = chain_w(sz, ["Pelvis", "Spine", "MidThorax", "Chest"])
        rw = []
        for ci, u_lat in enumerate(np.linspace(-1.0, 1.0, nc_c)):
            ang = u_lat * 1.32
            w_car = 0.56 * (long_env ** 0.68)
            x = w_car * math.sin(ang)
            y = 0.88 + (0.646 * (long_env ** 0.74) + seg_step) * (math.cos(ang * 0.88) ** 0.82)
            P_car[ri, ci] = np.array([x, y, zc])
            rw.append(w_row)
        W_car.append(rw)
    # Normalize dorsal apex to exact y = 1.550 m
    cur_apex = float(P_car[:, :, 1].max())
    P_car[:, :, 1] = 0.88 + (P_car[:, :, 1] - 0.88) * ((1.550 - 0.88) / (cur_apex - 0.88))
    acc.add_double_sheet(P_car, W_car, "hexapod_carapace", thick=0.042)
    # Armored cephalic brow-plate
    P_hd = np.zeros((5, 9, 3), dtype=np.float64)
    for ri, zh in enumerate(np.linspace(0.88, 1.30, 5)):
        sh = ri / 4.0
        for ci, ul in enumerate(np.linspace(-1.0, 1.0, 9)):
            P_hd[ri, ci] = np.array([0.21 * (1.0 - 0.45 * sh) * math.sin(ul * 1.1), 0.94 - 0.14 * sh + 0.06 * math.cos(ul * 1.1), zh])
    acc.add_double_sheet(P_hd, "Head", "hexapod_carapace", thick=0.024)

    # 3. Six Heavy Plated Semi-Columnar Burden Limbs spanning exact 1.35 m W (x in [-0.675, +0.675]), grounded at y = 0.000 m!
    for tag, parent_b, _, _ in leg_specs:
        s = 1.0 if "L" in tag else -1.0
        p_up, p_lo, p_ft = jmap[f"Leg{tag}_Upper"], jmap[f"Leg{tag}_Lower"], jmap[f"Leg{tag}_Foot"]
        # Knee armor boss reaches exact +/-0.675 m on middle pair -> 1.35 m W!
        knee_flare = 1.06 if tag in ("ML", "MR") else 0.98
        acc.add_tube([p_up, p_lo], [[0.115, 0.125], [0.102 * knee_flare, 0.105]],
                     f"Leg{tag}_Upper", "hexapod_carapace", n_seg=9)
        acc.add_tube([p_lo, p_ft], [[0.095, 0.098], [0.082, 0.085]],
                     f"Leg{tag}_Lower", "hexapod_limb_skin", sub_v=(0.04, 0.58), n_seg=9)
        # Broad 3-clawed elephantine-chitin footpad on y = 0.000 m
        acc.add_box((p_ft[0], 0.042, p_ft[2]), (0.092, 0.042, 0.102), f"Leg{tag}_Foot", "hexapod_limb_skin", sub_v=(0.68, 0.98), bevel=0.24)
        for ta in (-0.45, 0.0, 0.45):
            acc.add_tube([[p_ft[0] + 0.065 * math.sin(ta), 0.032, p_ft[2] + 0.075],
                          [p_ft[0] + 0.085 * math.sin(ta), 0.012, p_ft[2] + 0.145]],
                         [[0.022, 0.020], [0.007, 0.007]], f"Leg{tag}_Foot", "hexapod_limb_skin", sub_v=(0.68, 0.98), n_seg=6)

    # 4. Detachable `Slot_Tack_LizBronzeCradle`: Gila amber/oxblood-lacquered bone rib-frame + Shang leiwen bronze panniers + clapperless bell!
    #    STRICT ZERO IRON/STEEL, ZERO WOVEN CLOTH!
    tk = SkinnedAcc(bnames)
    w_cr = {"Spine": 0.45, "MidThorax": 0.45, "Chest": 0.10}
    # 5 Odd-count arched Gila-lacquered hexapod-bone cradle ribs over the dorsal carapace + cured-hide cinch bands
    for zr in np.linspace(-0.48, 0.44, 5):
        rib_pts = catmull_rom([
            [-0.58, 1.06, zr], [-0.46, 1.44, zr], [0.0, 1.60, zr], [0.46, 1.44, zr], [0.58, 1.06, zr],
        ], 11)
        tk.add_tube(rib_pts, [[0.024, 0.028]] * 11, w_cr, "liz_gila_lacquer", sub_v=(0.02, 0.50), n_seg=8)
    for sx in (-0.48, 0.48):
        tk.add_tube([[sx, 1.38, -0.54], [sx, 1.38, 0.50]], [[0.022, 0.022]] * 2, w_cr, "liz_gila_lacquer", sub_v=(0.58, 0.98), n_seg=6)
    # Twin verdigris Shang *leiwen* cast-bronze ingot/halite pannier chests slung port & starboard!
    for s in (-1.0, 1.0):
        tk.add_box((s * 0.60, 1.14, -0.02), (0.125, 0.175, 0.36), w_cr, "liz_shang_bronze",
                   rot3=rot_z(-s * 0.10), bevel=0.10)
        # Stacked white Skink halite blocks & verdigris 9:1 cupro-tin oxhide ingots inside open bronze pannier top!
        for dz_i, tl_i, sv_i in ((-0.16, "halite_eye_saurian", (0.04, 0.46)), (0.14, "liz_shang_bronze", (0.04, 0.96))):
            tk.add_box((s * 0.61, 1.34, dz_i), (0.092, 0.065, 0.115), w_cr, tl_i, sub_v=sv_i, rot3=rot_z(-s * 0.10), bevel=0.14)
    # Forward Gila bone arch suspending a silent clapperless *bianzhong* two-tone bronze tally-bell + HitchSocket ring at y = 1.18 m!
    tk.add_tube([[-0.22, 1.28, 0.62], [0.0, 1.44, 0.78], [0.22, 1.28, 0.62]],
                [[0.022, 0.022]] * 3, "Chest", "liz_gila_lacquer", sub_v=(0.58, 0.98), n_seg=7)
    tk.add_tube([[0.0, 1.41, 0.78], [0.0, 1.22, 0.78]], [[0.042, 0.026], [0.068, 0.044]],
                "Chest", "liz_shang_bronze", n_seg=8)  # Almond-section clapperless bianzhong bell!
    tk.add_torus_ring((0.0, 1.18, 0.80), (0.0, 0.0, 1.0), 0.048, 0.012, "Chest", "liz_shang_bronze")

    P_hex, N_hex, T_hex, UV_hex, JT_hex, WT_hex, TRI_hex = acc.finalize(ground_snap=True)
    P_hex[:, 0] *= 1.350 / float(P_hex[:, 0].max() - P_hex[:, 0].min())
    P_hex[:, 2] *= 2.900 / float(P_hex[:, 2].max() - P_hex[:, 2].min())
    P_hex[:, 1] *= 1.550 / float(P_hex[:, 1].max())
    T_hex = compute_lengyel_tangents(P_hex, N_hex, UV_hex, TRI_hex)

    return {
        "name": "rift-pack-hexapod",
        "kind": "hexapod29",
        "bones": bones,
        "mesh": (P_hex, N_hex, T_hex, UV_hex, JT_hex, WT_hex, TRI_hex),
        "tack_slots": {
            "Slot_Tack_LizBronzeCradle": tk.finalize(ground_snap=False),
        },
        "hitch": [0.0, 1.18, 0.80],
    }


# ------------------------------------------------------------------------------
# Species 3: `great-aurochs` (3.50 m shoulder, 7.20 m L, 1.75 m horns, 0 metal!)
# ------------------------------------------------------------------------------

def build_great_aurochs() -> Dict:
    """Massive shaggy dark-brown/black Ice Age Awrog boss-bull ('a small bus': 3.50 m humped shoulder,
    7.20 m L, 1.75 m lyre-horn span). Strict 0.00 metalness + Slot_Paint_RiteHunt!"""
    bones = [
        ("Pelvis",       None,           ( 0.00, 2.52, -1.68)),
        ("Spine",        "Pelvis",       ( 0.00, 2.66, -0.22)),
        ("Chest",        "Spine",        ( 0.00, 2.68,  1.22)),
        ("Neck1",        "Chest",        ( 0.00, 2.58,  1.86)),
        ("Neck2",        "Neck1",        ( 0.00, 2.52,  2.42)),
        ("Head",         "Neck2",        ( 0.00, 2.48,  2.88)),
        ("EarL",         "Head",         ( 0.34, 2.56,  2.82)),
        ("EarR",         "Head",         (-0.34, 2.56,  2.82)),
        ("Tail1",        "Pelvis",       ( 0.00, 2.58, -2.58)),
        ("Tail2",        "Tail1",        ( 0.00, 1.96, -3.12)),
        ("Tail3",        "Tail2",        ( 0.00, 1.28, -3.44)),
        ("FrontL_Upper", "Chest",        ( 0.52, 2.12,  1.26)),
        ("FrontL_Lower", "FrontL_Upper", ( 0.50, 1.08,  1.22)),
        ("FrontL_Hoof",  "FrontL_Lower", ( 0.50, 0.32,  1.28)),
        ("FrontR_Upper", "Chest",        (-0.52, 2.12,  1.26)),
        ("FrontR_Lower", "FrontR_Upper", (-0.50, 1.08,  1.22)),
        ("FrontR_Hoof",  "FrontR_Lower", (-0.50, 0.32,  1.28)),
        ("BackL_Upper",  "Pelvis",       ( 0.55, 2.18, -1.62)),
        ("BackL_Lower",  "BackL_Upper",  ( 0.53, 1.12, -1.88)),
        ("BackL_Hoof",   "BackL_Lower",  ( 0.53, 0.32, -1.72)),
        ("BackR_Upper",  "Pelvis",       (-0.55, 2.18, -1.62)),
        ("BackR_Lower",  "BackR_Upper",  (-0.53, 1.12, -1.88)),
        ("BackR_Hoof",   "BackR_Lower",  (-0.53, 0.32, -1.72)),
    ]
    assert len(bones) == 23
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2], dtype=np.float64) for b in bones}
    acc = SkinnedAcc(bnames)

    # Colossal barrel-chested Bos primigenius bull: humped shoulders peaking at exact 3.50 m, z in [-3.58, +3.62] = 7.20 m L!
    knots = [
        [0.0, 2.52, -2.62, 0.36, 0.46],
        [0.0, 2.62, -1.88, 0.66, 0.76],
        [0.0, 2.58, -0.82, 0.76, 0.86],
        [0.0, 2.62,  0.34, 0.78, 0.90],
        [0.0, 2.68,  1.24, 0.72, 0.82],  # + dorsal shoulder hump -> exact 3.50 m shoulder!
        [0.0, 2.58,  1.98, 0.56, 0.70],
        [0.0, 2.52,  2.54, 0.44, 0.54],
        [0.0, 2.50,  2.94, 0.38, 0.44],  # Massive curly-browed bull skull
        [0.0, 2.24,  3.32, 0.30, 0.32],
        [0.0, 2.04,  3.52, 0.24, 0.23],  # Broad pale-ringed muzzle (+cap -> +3.60 m!)
    ]
    sp = catmull_rom(knots, 26)

    def aur_prof(s, a, dx, dy):
        ca = math.cos(a)
        hump = math.exp(-(((s - 0.45) / 0.13) ** 2))
        if ca > 0.0:
            dy += 0.20 * hump * (ca ** 1.6)
        else:
            brisk = math.exp(-(((s - 0.58) / 0.18) ** 2))
            dy -= 0.22 * brisk * ((-ca) ** 1.5)
        return dx, dy

    def aur_v(s, a, pt):
        ca = math.cos(a)
        eel = float(smoothstep(0.86, 0.96, ca)) * float(1.0 - smoothstep(0.68, 0.78, s))
        muz = float(smoothstep(0.86, 0.94, s))
        pale = max(eel, muz)
        return (0.12 + 0.52 * s) * (1.0 - pale) + 0.90 * pale

    body_b = ["Pelvis", "Spine", "Chest", "Neck1", "Neck2", "Head", "Head"]
    acc.add_tube(sp[:, :3], sp[:, 3:5], lambda s: chain_w(s, body_b),
                 "aurochs_coat", sub_v=(0.02, 0.96), n_seg=18, profile_fn=aur_prof, v_fn=aur_v)

    # Shaggy Ice-Age brisket & shoulder dewlap curtain
    for s_sgn in (-1.0, 1.0):
        P_sk = np.zeros((4, 11, 3), dtype=np.float64)
        W_sk = []
        for ri, wf in enumerate(np.linspace(0.0, 1.0, 4)):
            rw = []
            for ci, zc in enumerate(np.linspace(0.45, 2.75, 11)):
                uz = ci / 10.0
                yt = 2.15 - 0.10 * uz
                yh = 1.24 + 0.22 * ((2.0 * uz - 0.9) ** 2) + 0.06 * math.sin(uz * 19.0)
                P_sk[ri, ci] = np.array([s_sgn * (0.42 * (1.0 - 0.4 * uz) + 0.08 * wf), yt + (yh - yt) * wf, zc])
                rw.append(chain_w(uz, ["Chest", "Neck1", "Neck2", "Head"]))
            W_sk.append(rw)
        if s_sgn < 0:
            P_sk = P_sk[:, ::-1, :]
            W_sk = [rw[::-1] for rw in W_sk]
        acc.add_double_sheet(P_sk, W_sk, "aurochs_coat", sub_v=(0.05, 0.70), thick=0.022)

    # Iconic 1.75 m Span Forward-Sweeping Ice Age Lyre Horns (exact x reach = +/-0.875 m = 1.750 m span!)
    for s in (-1.0, 1.0):
        h_pts = catmull_rom([
            [s * 0.28, 2.72, 2.86],
            [s * 0.64, 2.78, 2.92],
            [s * 0.855, 2.96, 3.12],  # + radius 0.02 -> exact +/-0.875 m (1.75 m lyre-horn span!)
            [s * 0.78, 3.24, 3.38],
            [s * 0.56, 3.46, 3.52],   # Forward-upturned deadly horn points below/at 3.50 m shoulder envelope!
        ], 13)
        h_rads = [[0.135 * (1.0 - 0.86 * (i / 12.0)), 0.125 * (1.0 - 0.86 * (i / 12.0))] for i in range(13)]
        acc.add_tube(h_pts, h_rads, "Head", "aurochs_horn_hoof", sub_v=(0.04, 0.82), n_seg=10, cap_start=False, cap_end=True)

    # Non-metal eyes & shaggy ears
    for s, eb in ((1.0, "EarL"), (-1.0, "EarR")):
        acc.add_box((s * 0.34, 2.46, 3.08), (0.032, 0.038, 0.045), "Head", "kimr_eye_nonmetal", bevel=0.40)
        ep = jmap[eb]
        acc.add_tube([ep, ep + np.array([s * 0.28, -0.04, -0.06])], [[0.085, 0.045], [0.024, 0.016]],
                     eb, "aurochs_coat", sub_v=(0.10, 0.68), n_seg=8)

    # Long tufted switch tail extending to z = -3.58 m (exact 7.20 m nose-to-tail length!)
    t_pts = catmull_rom([
        [0.0, 2.58, -2.58, 0.095, 0.095],
        [0.0, 2.08, -3.12, 0.072, 0.072],
        [0.0, 1.52, -3.44, 0.125, 0.115],
        [0.0, 1.06, -3.55, 0.042, 0.042],
    ], 10)
    acc.add_tube(t_pts[:, :3], t_pts[:, 3:5], lambda s: chain_w(s, ["Tail1", "Tail2", "Tail3"]),
                 "aurochs_coat", sub_v=(0.05, 0.72), n_seg=8)

    # 4 Colossal Cloven Hooves flush on y = 0.000 m
    for pre, wtop in (("FrontL", "Chest"), ("FrontR", "Chest")):
        acc.add_hoof_leg(
            [jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Hoof"]],
            [(0.31, 0.36), (0.16, 0.18), (0.135, 0.145), (0.175, 0.195)],
            foot_len=0.16, cloven=True, weight_top=wtop,
            leg_bones=[f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Hoof"],
            coat_tile="aurochs_coat", coat_sub=(0.06, 0.72), n_seg=10,
        )
    for pre, wtop in (("BackL", "Pelvis"), ("BackR", "Pelvis")):
        acc.add_hoof_leg(
            [jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Hoof"]],
            [(0.35, 0.42), (0.17, 0.20), (0.135, 0.150), (0.175, 0.195)],
            foot_len=0.16, cloven=True, weight_top=wtop,
            leg_bones=[f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Hoof"],
            coat_tile="aurochs_coat", coat_sub=(0.06, 0.72), n_seg=10,
        )

    # Normalize exact 1.75 m lyre-horn span, 7.20 m L, and 3.50 m shoulder height!
    P0, N0, T0, UV0, JT0, WT0, TRI0 = acc.finalize(ground_snap=True)
    P0[:, 0] *= 1.750 / float(P0[:, 0].max() - P0[:, 0].min())
    P0[:, 2] *= 7.200 / float(P0[:, 2].max() - P0[:, 2].min())
    P0[:, 1] *= 3.500 / float(P0[:, 1].max())
    T0 = compute_lengyel_tangents(P0, N0, UV0, TRI0)

    # Optional `Slot_Paint_RiteHunt`: Red-ochre & kaolin Kimr Rite-Hunt flank handprints & target bands (0.00 metal!)
    pnt = SkinnedAcc(bnames)
    for s in (-1.0, 1.0):
        P_fl = np.zeros((7, 9, 3), dtype=np.float64)
        W_fl = []
        for ri, yf in enumerate(np.linspace(-0.42, 0.42, 7)):
            rw = []
            for ci, zc in enumerate(np.linspace(-0.95, 1.35, 9)):
                uz = ci / 8.0
                rx_f = (0.76 - 0.08 * ((2.0 * uz - 0.9) ** 2)) * math.cos(yf * 0.65) + 0.018
                P_fl[ri, ci] = np.array([s * rx_f, 2.58 + yf * 0.65, zc])
                rw.append(chain_w(uz, ["Pelvis", "Spine", "Chest"]))
            W_fl.append(rw)
        if s < 0:
            P_fl = P_fl[:, ::-1, :]
            W_fl = [rw[::-1] for rw in W_fl]
        pnt.add_double_sheet(P_fl, W_fl, "kimr_ochre_paint", sub_v=(0.02, 0.72), thick=0.010)

    return {
        "name": "great-aurochs",
        "kind": "aurochs",
        "bones": bones,
        "mesh": (P0, N0, T0, UV0, JT0, WT0, TRI0),
        "tack_slots": {
            "Slot_Paint_RiteHunt": pnt.finalize(ground_snap=False),
        },
        "hitch": None,
    }


# ------------------------------------------------------------------------------
# Species 4: `two-snout-mammoth` (4.60 m shoulder, 6.80 m L, 31 joints, 0 metal!)
# ------------------------------------------------------------------------------

def build_two_snout_mammoth() -> Dict:
    """Sapient bifurcated-cranium Twsnawd mammoth with TWO independently articulated prehensile trunks
    (`TrunkL_1..4`, `TrunkR_1..4` on a 31-joint Skeleton3D) + curved ivory tusks + Slot_Ochre_FuneralPaint!"""
    bones = [
        ("Pelvis",       None,           ( 0.00, 3.05, -1.55)),
        ("Spine",        "Pelvis",       ( 0.00, 3.42, -0.25)),
        ("Chest",        "Spine",        ( 0.00, 3.68,  1.05)),
        ("Neck1",        "Chest",        ( 0.00, 3.74,  1.62)),
        ("Neck2",        "Neck1",        ( 0.00, 3.82,  2.02)),
        ("Head",         "Neck2",        ( 0.00, 3.92,  2.36)),
        ("EarL",         "Head",         ( 0.56, 3.96,  2.22)),
        ("EarR",         "Head",         (-0.56, 3.96,  2.22)),
        ("Tail1",        "Pelvis",       ( 0.00, 2.98, -2.42)),
        ("Tail2",        "Tail1",        ( 0.00, 2.32, -2.68)),
        ("Tail3",        "Tail2",        ( 0.00, 1.72, -2.74)),
        ("FrontL_Upper", "Chest",        ( 0.64, 2.74,  1.12)),
        ("FrontL_Lower", "FrontL_Upper", ( 0.62, 1.42,  1.10)),
        ("FrontL_Foot",  "FrontL_Lower", ( 0.62, 0.36,  1.14)),
        ("FrontR_Upper", "Chest",        (-0.64, 2.74,  1.12)),
        ("FrontR_Lower", "FrontR_Upper", (-0.62, 1.42,  1.10)),
        ("FrontR_Foot",  "FrontR_Lower", (-0.62, 0.36,  1.14)),
        ("BackL_Upper",  "Pelvis",       ( 0.62, 2.56, -1.48)),
        ("BackL_Lower",  "BackL_Upper",  ( 0.60, 1.32, -1.62)),
        ("BackL_Foot",   "BackL_Lower",  ( 0.60, 0.36, -1.52)),
        ("BackR_Upper",  "Pelvis",       (-0.62, 2.56, -1.48)),
        ("BackR_Lower",  "BackR_Upper",  (-0.60, 1.32, -1.62)),
        ("BackR_Foot",   "BackR_Lower",  (-0.60, 0.36, -1.52)),
        # Twin independently articulated prehensile trunks (`TrunkL_1..4` & `TrunkR_1..4`) -> 31 joints total!
        ("TrunkL_1",     "Head",         ( 0.24, 3.48,  2.78)),
        ("TrunkL_2",     "TrunkL_1",     ( 0.27, 2.68,  3.04)),
        ("TrunkL_3",     "TrunkL_2",     ( 0.28, 1.84,  3.12)),
        ("TrunkL_4",     "TrunkL_3",     ( 0.26, 1.08,  2.96)),
        ("TrunkR_1",     "Head",         (-0.24, 3.48,  2.78)),
        ("TrunkR_2",     "TrunkR_1",     (-0.27, 2.68,  3.04)),
        ("TrunkR_3",     "TrunkR_2",     (-0.28, 1.84,  3.12)),
        ("TrunkR_4",     "TrunkR_3",     (-0.26, 1.08,  2.96)),
    ]
    assert len(bones) == 31, f"Expected 31 joints on two-snout-mammoth, got {len(bones)}"
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2], dtype=np.float64) for b in bones}
    acc = SkinnedAcc(bnames)

    # 1. Sloping Ice-Age Mammoth Torso (steep high 4.60 m shoulder hump -> sloping croup) + Bifurcated Sapient Cranium!
    knots = [
        [0.0, 2.88, -2.44, 0.46, 0.48],
        [0.0, 3.12, -1.68, 0.94, 0.88],
        [0.0, 3.38, -0.52, 1.12, 1.04],
        [0.0, 3.62,  0.65, 1.14, 1.06],
        [0.0, 3.74,  1.22, 1.00, 0.86],  # Towering 4.60 m woolly shoulder hump!
        [0.0, 3.76,  1.82, 0.78, 0.74],
        [0.0, 3.92,  2.38, 0.72, 0.68],  # Broad sapient cranium
        [0.0, 3.64,  2.74, 0.56, 0.48],  # Bifurcated twin-trunk maxillar bridge
    ]
    sp = catmull_rom(knots, 24)
    body_b = ["Pelvis", "Spine", "Chest", "Neck1", "Neck2", "Head", "Head"]
    acc.add_tube(sp[:, :3], sp[:, 3:5], lambda s: chain_w(s, body_b), "mammoth_russet", n_seg=18)

    # Twin bifurcated cranial domes on `Head` (giving `Twsnawd` its unmistakable sapient double-brow silhouette!)
    for s in (-1.0, 1.0):
        acc.add_tube([[s * 0.25, 4.02, 2.18], [s * 0.26, 4.54, 2.34], [s * 0.24, 4.28, 2.58]],
                     [[0.30, 0.28], [0.34, 0.32], [0.24, 0.22]], "Head", "mammoth_russet", n_seg=12)
        # Deep expressive sapient eyes & small woolly Ice-Age mammoth ears
        acc.add_box((s * 0.54, 3.88, 2.52), (0.036, 0.042, 0.048), "Head", "kimr_eye_nonmetal", bevel=0.40)
        ep = jmap["EarL" if s > 0 else "EarR"]
        acc.add_box(ep + np.array([s * 0.08, -0.14, -0.06]), (0.045, 0.22, 0.16),
                    "EarL" if s > 0 else "EarR", "mammoth_russet", rot3=rot_y(-s * 0.28), bevel=0.35)

    # Long shaggy russet-umber woolly belly/flank skirt fringe
    for s_sgn in (-1.0, 1.0):
        P_sk = np.zeros((4, 13, 3), dtype=np.float64)
        W_sk = []
        for ri, wf in enumerate(np.linspace(0.0, 1.0, 4)):
            rw = []
            for ci, zc in enumerate(np.linspace(-1.85, 1.65, 13)):
                uz = ci / 12.0
                yt = 2.68 + 0.25 * uz
                yh = 1.05 + 0.18 * math.sin(uz * 17.0 + s_sgn) + 0.12 * ((2.0 * uz - 1.0) ** 2)
                P_sk[ri, ci] = np.array([s_sgn * (0.88 + 0.14 * math.sin(math.pi * uz) + 0.12 * wf), yt + (yh - yt) * wf, zc])
                rw.append(chain_w(uz, ["Pelvis", "Spine", "Chest"]))
            W_sk.append(rw)
        if s_sgn < 0:
            P_sk = P_sk[:, ::-1, :]
            W_sk = [rw[::-1] for rw in W_sk]
        acc.add_double_sheet(P_sk, W_sk, "mammoth_russet", sub_v=(0.55, 0.98), thick=0.030)

    # 2. TWO Independently Articulated Prehensile Trunks (`TrunkL_1..4` & `TrunkR_1..4`)!
    for s, tag in ((1.0, "TrunkL"), (-1.0, "TrunkR")):
        t_chain = ["Head", f"{tag}_1", f"{tag}_2", f"{tag}_3", f"{tag}_4"]
        trk_pts = catmull_rom([
            [s * 0.23, 3.68, 2.68, 0.21, 0.22],
            [s * 0.26, 3.12, 2.94, 0.17, 0.18],
            [s * 0.28, 2.32, 3.11, 0.135, 0.14],
            [s * 0.28, 1.52, 3.06, 0.105, 0.11],
            [s * 0.25, 0.86, 2.86, 0.082, 0.088],
        ], 18)
        acc.add_tube(trk_pts[:, :3], trk_pts[:, 3:5], lambda u, tc=t_chain: chain_w(u, tc),
                     "mammoth_tusk_trunk", sub_v=(0.55, 0.98), n_seg=12)
        # Opposable dorsal & ventral prehensile trunk-tip fingers (`Twsnawd` tool-grasping hands!)
        for fy, fz in ((0.05, 0.05), (-0.04, -0.05)):
            acc.add_tube([[s * 0.25, 0.86, 2.86 + fz * 0.5], [s * 0.25, 0.72 + fy * 0.4, 2.86 + fz * 1.4]],
                         [[0.036, 0.036], [0.012, 0.012]], f"{tag}_4", "mammoth_tusk_trunk", sub_v=(0.55, 0.98), n_seg=6)

    # 3. Great Sweeping Curved Mammoth Ivory Tusks flanking the twin trunks (reaching z = +3.96 m -> total L = 6.80 m!)
    for s in (-1.0, 1.0):
        tsk_pts = catmull_rom([
            [s * 0.50, 3.38, 2.66],
            [s * 0.66, 2.62, 3.22],
            [s * 0.74, 2.18, 3.74],
            [s * 0.62, 2.44, 3.94],
            [s * 0.42, 2.98, 3.82],
        ], 15)
        tsk_rads = [[0.145 * (1.0 - 0.84 * (i / 14.0)), 0.145 * (1.0 - 0.84 * (i / 14.0))] for i in range(15)]
        acc.add_tube(tsk_pts, tsk_rads, "Head", "mammoth_tusk_trunk", sub_v=(0.04, 0.46), n_seg=10, cap_start=False, cap_end=True)

    # Woolly tail extending to z = -2.84 m (z in [-2.84, +3.96] = exact 6.80 m L!)
    tail_pts = catmull_rom([
        [0.0, 2.98, -2.42, 0.12, 0.12],
        [0.0, 2.36, -2.72, 0.10, 0.10],
        [0.0, 1.72, -2.80, 0.14, 0.13],
        [0.0, 1.32, -2.76, 0.05, 0.05],
    ], 9)
    acc.add_tube(tail_pts[:, :3], tail_pts[:, 3:5], lambda s: chain_w(s, ["Tail1", "Tail2", "Tail3"]),
                 "mammoth_russet", sub_v=(0.55, 0.98), n_seg=8)

    # 4 Pillar-like Woolly Elephantine Legs flush on y = 0.000 m
    for pre, wtop in (("FrontL", "Chest"), ("FrontR", "Chest"), ("BackL", "Pelvis"), ("BackR", "Pelvis")):
        acc.add_hoof_leg(
            [jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Foot"]],
            [(0.42, 0.44), (0.31, 0.32), (0.28, 0.29), (0.33, 0.35)],
            foot_len=0.14, cloven=False, weight_top=wtop,
            leg_bones=[f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Foot"],
            coat_tile="mammoth_russet", coat_sub=(0.10, 0.88),
            hoof_tile="aurochs_horn_hoof", hoof_sub=(0.05, 0.42), n_seg=10,
        )

    # Normalize exact 6.80 m L and 4.60 m shoulder/brow envelope!
    P0, N0, T0, UV0, JT0, WT0, TRI0 = acc.finalize(ground_snap=True)
    P0[:, 2] *= 6.800 / float(P0[:, 2].max() - P0[:, 2].min())
    P0[:, 1] *= 4.600 / float(P0[:, 1].max())
    T0 = compute_lengyel_tangents(P0, N0, UV0, TRI0)

    # Detachable `Slot_Ochre_FuneralPaint`: Dried river-mud & blood-red ochre mourner hand/stripe marks (0.00 metal!)
    fp = SkinnedAcc(bnames)
    for s in (-1.0, 1.0):
        P_mp = np.zeros((7, 9, 3), dtype=np.float64)
        W_mp = []
        for ri, yf in enumerate(np.linspace(-0.48, 0.48, 7)):
            rw = []
            for ci, zc in enumerate(np.linspace(-1.15, 1.25, 9)):
                uz = ci / 8.0
                rx_m = (1.13 - 0.08 * ((2.0 * uz - 1.0) ** 2)) * math.cos(yf * 0.55) + 0.022
                P_mp[ri, ci] = np.array([s * rx_m, 3.38 + 0.16 * uz + yf * 0.78, zc])
                rw.append(chain_w(uz, ["Pelvis", "Spine", "Chest"]))
            W_mp.append(rw)
        if s < 0:
            P_mp = P_mp[:, ::-1, :]
            W_mp = [rw[::-1] for rw in W_mp]
        fp.add_double_sheet(P_mp, W_mp, "kimr_ochre_paint", thick=0.012)
        # Brow mourning smears across both bifurcated cranial domes
        P_br = np.zeros((4, 5, 3), dtype=np.float64)
        for ri, yh in enumerate(np.linspace(3.92, 4.38, 4)):
            for ci, xh in enumerate(np.linspace(0.06, 0.44, 5)):
                P_br[ri, ci] = np.array([s * xh, yh, 2.66 - 0.18 * ((xh - 0.25) ** 2) - 0.10 * ((yh - 4.10) ** 2)])
        if s < 0:
            P_br = P_br[:, ::-1, :]
        fp.add_double_sheet(P_br, "Head", "kimr_ochre_paint", sub_v=(0.02, 0.65), thick=0.010)

    return {
        "name": "two-snout-mammoth",
        "kind": "mammoth",
        "bones": bones,
        "mesh": (P0, N0, T0, UV0, JT0, WT0, TRI0),
        "tack_slots": {
            "Slot_Ochre_FuneralPaint": fp.finalize(ground_snap=False),
        },
        "hitch": None,
    }


def make_tier3_fauna_clip(species_list: List[Dict], clip_name: str, dur: float, n_frames: int):
    """Synthesize seamless glTF animation clips (`walk`, `idle_graze`, `frill_flare`,
    `rite_charge`, `idle_trunk_weave`, `boulder_hurl`) across all 4 rigged species."""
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
            pulse = float(smoothstep(0.12, 0.36, u) * (1.0 - smoothstep(0.68, 0.92, u)))

            if clip_name == "walk":
                if kind == "hexapod29":
                    # 6-beat alternating tripod hexapod gait: (FL + MR + BL) @ 0.00 vs (FR + ML + BR) @ 0.50!
                    d_pos[0] = 0.016 * math.sin(a1)
                    d_pos[1] = 0.014 * math.cos(a2)
                    R["Pelvis"] = rot_y(0.035 * math.sin(a1))
                    R["MidThorax"] = rot_y(-0.030 * math.sin(a1))
                    R["Chest"] = rot_y(0.030 * math.sin(a1))
                    R["Neck1"] = rot_x(0.035 * math.sin(a2))
                    R["Head"] = rot_y(-0.04 * math.sin(a1))
                    for ti_i, tb in enumerate(("Tail1", "Tail2", "Tail3", "TailClub")):
                        R[tb] = rot_y(0.09 * math.sin(a1 - 0.45 * ti_i))
                    for ltag, ph0 in (("FL", 0.0), ("MR", 0.0), ("BL", 0.0), ("FR", 0.5), ("ML", 0.5), ("BR", 0.5)):
                        ph = (u + ph0) % 1.0
                        sw = math.sin(TAU * ph)
                        lift = max(0.0, math.cos(TAU * ph))
                        s_sgn = 1.0 if "L" in ltag else -1.0
                        R[f"Leg{ltag}_Upper"] = rot_x(-0.24 * sw) @ rot_z(s_sgn * 0.16 * lift)
                        R[f"Leg{ltag}_Lower"] = rot_x(0.18 * lift) @ rot_z(-s_sgn * 0.14 * lift)
                        R[f"Leg{ltag}_Foot"]  = rot_x(0.24 * sw - 0.18 * lift)
                else:
                    # 4-beat quadruped / saurian stride
                    bob = 0.022 if kind == "saurian" else 0.038
                    d_pos[1] = bob * math.cos(a2)
                    if kind == "saurian":
                        R["Pelvis"] = rot_y(0.07 * math.sin(a1))
                        R["Spine"]  = rot_y(-0.06 * math.sin(a1))
                        R["Chest"]  = rot_y(0.06 * math.sin(a1))
                        for ti_i, tb in enumerate(("Tail1", "Tail2", "Tail3", "Tail4")):
                            R[tb] = rot_y(0.14 * math.sin(a1 - 0.55 * ti_i))
                    else:
                        R["Pelvis"] = rot_z(0.024 * math.sin(a1))
                        R["Chest"]  = rot_z(-0.024 * math.sin(a1))
                        R["Neck1"]  = rot_x(0.04 * math.sin(a2))
                        R["Head"]   = rot_x(-0.03 * math.sin(a2))
                        for ti_i, tb in enumerate(("Tail1", "Tail2", "Tail3")):
                            R[tb] = rot_z(0.10 * math.sin(a1 - 0.6 * ti_i))
                        if kind == "mammoth":
                            for ti_i in range(1, 5):
                                R[f"TrunkL_{ti_i}"] = rot_x(0.06 * math.sin(a1 - 0.4 * ti_i)) @ rot_z(0.04 * math.cos(a1))
                                R[f"TrunkR_{ti_i}"] = rot_x(0.06 * math.sin(a1 + math.pi - 0.4 * ti_i)) @ rot_z(-0.04 * math.cos(a1))
                    foot_suf = "Hoof" if kind == "aurochs" else "Foot"
                    amp_u = 0.28 if kind != "mammoth" else 0.21
                    for pre, ph0 in (("FrontL", 0.0), ("FrontR", 0.5), ("BackL", 0.25), ("BackR", 0.75)):
                        ph = (u + ph0) % 1.0
                        sw = math.sin(TAU * ph)
                        lift = max(0.0, math.cos(TAU * ph))
                        R[f"{pre}_Upper"] = rot_x(-amp_u * sw)
                        R[f"{pre}_Lower"] = rot_x(amp_u * 1.15 * lift)
                        R[f"{pre}_{foot_suf}"] = rot_x(amp_u * sw - amp_u * 1.15 * lift)

            elif clip_name == "frill_flare" and kind == "saurian":
                # Dramatic Daranch bull-lizard territorial throat-frill display + open hiss jaw + tail whip!
                d_pos[1] = 0.025 * pulse
                R["Chest"]   = rot_x(-0.10 * pulse)
                R["Neck1"]   = rot_x(-0.14 * pulse)
                R["Neck2"]   = rot_x(0.08 * pulse) @ rot_y(0.14 * math.sin(a2) * pulse)
                R["Head"]    = rot_x(0.10 * pulse)
                R["Jaw"]     = rot_x(0.38 * pulse + 0.06 * math.sin(TAU * 4.0 * u) * pulse)
                R["Frill_L"] = rot_y(-0.88 * pulse) @ rot_z(0.18 * pulse + 0.06 * math.sin(TAU * 5.0 * u) * pulse)
                R["Frill_R"] = rot_y( 0.88 * pulse) @ rot_z(-0.18 * pulse - 0.06 * math.sin(TAU * 5.0 * u) * pulse)
                for ti_i, tb in enumerate(("Tail1", "Tail2", "Tail3", "Tail4")):
                    R[tb] = rot_y(0.24 * math.sin(a2 - 0.5 * ti_i))

            elif clip_name == "rite_charge" and kind == "aurochs":
                # Ferocious head-down Awrog boss-bull charge + sweeping lyre-horn hook!
                lunge = math.sin(a1)
                d_pos[1] = 0.09 * abs(math.sin(a1))
                d_pos[2] = 0.24 * pulse
                R["Pelvis"] = rot_x(0.08 * pulse)
                R["Spine"]  = rot_x(0.12 * pulse)
                R["Chest"]  = rot_x(0.16 * pulse)
                R["Neck1"]  = rot_x(0.42 * pulse)
                R["Neck2"]  = rot_x(0.32 * pulse) @ rot_y(0.34 * math.sin(a2) * pulse)
                R["Head"]   = rot_x(0.22 * pulse - 0.35 * max(0.0, -lunge) * pulse) @ rot_z(0.26 * math.sin(a2) * pulse)
                R["Tail1"]  = rot_x(-0.45 * pulse) @ rot_z(0.20 * math.sin(a2))
                for pre, ph0 in (("FrontL", 0.0), ("FrontR", 0.35), ("BackL", 0.55), ("BackR", 0.85)):
                    ph = (u + ph0) % 1.0
                    sw = math.sin(TAU * ph)
                    lift = max(0.0, math.cos(TAU * ph))
                    R[f"{pre}_Upper"] = rot_x(-0.38 * sw)
                    R[f"{pre}_Lower"] = rot_x(0.46 * lift)
                    R[f"{pre}_Hoof"]  = rot_x(0.38 * sw - 0.46 * lift)

            elif clip_name == "idle_trunk_weave" and kind == "mammoth":
                # Sapient Twsnawd twin-trunk counter-phase tactile weaving & communion!
                d_pos[1] = 0.014 * math.sin(a1)
                R["Head"] = rot_y(0.09 * math.sin(a1)) @ rot_x(0.04 * math.cos(a1))
                R["EarL"] = rot_y(-0.18 * (0.5 + 0.5 * math.sin(a2)))
                R["EarR"] = rot_y( 0.18 * (0.5 + 0.5 * math.cos(a2)))
                for k_t in range(1, 5):
                    ph_l = a1 - 0.48 * k_t
                    ph_r = a1 + 0.85 - 0.48 * k_t
                    R[f"TrunkL_{k_t}"] = rot_x(-0.22 * (0.4 + 0.6 * math.sin(ph_l))) @ rot_z(-0.16 * math.cos(ph_l))
                    R[f"TrunkR_{k_t}"] = rot_x(-0.22 * (0.4 + 0.6 * math.cos(ph_r))) @ rot_z( 0.16 * math.sin(ph_r))

            elif clip_name == "boulder_hurl" and kind == "mammoth":
                # Coil both trunks low (u: 0.1..0.45) -> rear shoulders & whip both trunks up-forward to hurl boulder (u: 0.55..0.82)!
                windup = float(smoothstep(0.06, 0.30, u) * (1.0 - smoothstep(0.46, 0.60, u)))
                hurl = float(smoothstep(0.46, 0.64, u) * (1.0 - smoothstep(0.80, 0.96, u)))
                d_pos[1] = -0.08 * windup + 0.14 * hurl
                R["Spine"] = rot_x(0.08 * windup - 0.14 * hurl)
                R["Chest"] = rot_x(0.12 * windup - 0.18 * hurl)
                R["Neck1"] = rot_x(0.18 * windup - 0.24 * hurl)
                R["Head"]  = rot_x(0.16 * windup - 0.28 * hurl)
                R["EarL"]  = rot_y(-0.32 * hurl)
                R["EarR"]  = rot_y( 0.32 * hurl)
                for k_t in range(1, 5):
                    # Windup curls inward/downward together; hurl snaps high forward!
                    R[f"TrunkL_{k_t}"] = rot_x(0.24 * windup - 0.46 * hurl) @ rot_z(-0.08 * windup + 0.06 * hurl)
                    R[f"TrunkR_{k_t}"] = rot_x(0.24 * windup - 0.46 * hurl) @ rot_z( 0.08 * windup - 0.06 * hurl)

            else:
                # Default `idle_graze` (and calm breathing fallback for non-hero species in specialty clips)
                graze = pulse if clip_name == "idle_graze" else 0.15 * (0.5 + 0.5 * math.sin(a1))
                breath = math.sin(a1)
                d_pos[1] = 0.008 * breath
                if kind == "hexapod29":
                    R["Neck1"] = rot_x(0.28 * graze)
                    R["Head"]  = rot_x(0.18 * graze) @ rot_y(0.12 * math.sin(a2) * graze)
                    R["Jaw"]   = rot_x(0.12 * abs(math.sin(TAU * 3.0 * u)) * graze)
                    R["Tail1"] = rot_y(0.10 * math.sin(a1))
                    R["Tail2"] = rot_y(0.12 * math.sin(a1 - 0.6))
                elif kind == "saurian":
                    R["Neck1"]   = rot_x(0.26 * graze)
                    R["Neck2"]   = rot_x(0.20 * graze) @ rot_y(0.12 * math.sin(a2))
                    R["Head"]    = rot_x(-0.10 * graze)
                    R["Frill_L"] = rot_y(-0.10 * (0.5 + 0.5 * breath))
                    R["Frill_R"] = rot_y( 0.10 * (0.5 + 0.5 * breath))
                    R["Tail1"]   = rot_y(0.12 * math.sin(a1))
                    R["Tail2"]   = rot_y(0.15 * math.sin(a1 - 0.7))
                elif kind == "aurochs":
                    R["Neck1"] = rot_x(0.36 * graze)
                    R["Neck2"] = rot_x(0.28 * graze) @ rot_y(0.10 * math.sin(a2) * graze)
                    R["Head"]  = rot_x(0.14 * graze)
                    R["EarL"]  = rot_z(0.14 * math.sin(a2))
                    R["EarR"]  = rot_z(-0.14 * math.cos(a2))
                    R["Tail1"] = rot_z(0.16 * math.sin(a1))
                elif kind == "mammoth":
                    R["Head"] = rot_y(0.06 * math.sin(a1))
                    for k_t in range(1, 5):
                        R[f"TrunkL_{k_t}"] = rot_x(-0.14 * graze * math.sin(a1 + 0.4 * k_t))
                        R[f"TrunkR_{k_t}"] = rot_x(-0.14 * graze * math.cos(a1 + 0.4 * k_t))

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


def export_rift_labyrinth_fauna_glb() -> None:
    print("=== Building Part 3A: Rift & Labyrinth Rigged Megafauna/Saurians (4 Skeleton3D Species) ===")
    alb_jpg, nrm_jpg, orm_jpg, orm_arr = build_fauna_pbr_atlas()
    species_list = [
        build_dalab_lizard(),
        build_rift_pack_hexapod(),
        build_great_aurochs(),
        build_two_snout_mammoth(),
    ]

    # Strict zero-metal verification on Kimr megafauna (`great-aurochs` & `two-snout-mammoth` + their slots!)
    H_at, W_at, _ = orm_arr.shape
    for sp in species_list:
        if sp["name"] in ("great-aurochs", "two-snout-mammoth"):
            for m_label, m_tup in [(sp["name"], sp["mesh"]), *sp["tack_slots"].items()]:
                uv = m_tup[3]
                px = np.clip((uv[:, 0] * (W_at - 1)).astype(int), 0, W_at - 1)
                py = np.clip((uv[:, 1] * (H_at - 1)).astype(int), 0, H_at - 1)
                max_met = float(orm_arr[py, px, 2].max())
                assert max_met == 0.0, f"Zero-metal violation on {m_label}: max metallic = {max_met}!"

    g = GlbBuilder("godot/tools/build_rift_labyrinth_fauna_and_vehicles.py#fauna")
    g.j["images"] = [
        {"bufferView": g.view(alb_jpg), "mimeType": "image/jpeg", "name": "rl_fauna_albedo"},
        {"bufferView": g.view(nrm_jpg), "mimeType": "image/jpeg", "name": "rl_fauna_normal"},
        {"bufferView": g.view(orm_jpg), "mimeType": "image/jpeg", "name": "rl_fauna_orm"},
    ]
    g.j["samplers"] = [{"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497}]
    g.j["textures"] = [{"sampler": 0, "source": i} for i in range(3)]
    g.j["materials"] = [{
        "name": "RiftLabyrinthFaunaPBR",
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
        P, N, TAN, UV, JT, WT, TRI = mtuple
        idx_dt = np.uint16 if len(P) < 65536 else np.uint32
        midx = len(meshes)
        meshes.append({
            "name": mname,
            "primitives": [{
                "attributes": {
                    "POSITION":   g.acc(P, "VEC3", 34962, minmax=True),
                    "NORMAL":     g.acc(N, "VEC3", 34962),
                    "TANGENT":    g.acc(TAN, "VEC4", 34962),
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
            nodes.append({"name": tname, "mesh": tmidx, "skin": skin_i, "extras": {"tack_slot": True, "species": sname}})
            nodes[r_idx]["children"].append(tni)
            tack_notes.append(f"{tname}({len(tmesh[6])}t)")

        if sp["hitch"] is not None:
            hi = len(nodes)
            nodes.append({"name": "HitchSocket", "translation": sp["hitch"], "extras": {"hitch_socket": True, "species": sname}})
            nodes[r_idx]["children"].append(hi)

        P = sp["mesh"][0]
        bmin, bmax = P.min(axis=0), P.max(axis=0)
        assert abs(bmin[1]) < 1e-4, f"{sname} not grounded (y_min={bmin[1]:.5f})!"
        t_str = f" | slots: {', '.join(tack_notes)}" if tack_notes else ""
        print(
            f"  {sname:<22} | {len(bones):2d} joints | {len(sp['mesh'][6]):4d} tris | "
            f"W={bmax[0]-bmin[0]:4.2f}m | H={bmax[1]:4.2f}m | L={bmax[2]-bmin[2]:4.2f}m{t_str}"
        )

    anim_specs = [
        ("walk",             make_tier3_fauna_clip(species_list, "walk",             1.20, 29)),
        ("idle_graze",       make_tier3_fauna_clip(species_list, "idle_graze",       3.60, 49)),
        ("frill_flare",      make_tier3_fauna_clip(species_list, "frill_flare",      2.40, 37)),
        ("rite_charge",      make_tier3_fauna_clip(species_list, "rite_charge",      1.40, 29)),
        ("idle_trunk_weave", make_tier3_fauna_clip(species_list, "idle_trunk_weave", 4.00, 49)),
        ("boulder_hurl",     make_tier3_fauna_clip(species_list, "boulder_hurl",     2.60, 39)),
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
            channels.append({"sampler": len(samplers) - 1, "target": {"node": bone_node_map[(sname, root_bn)], "path": "translation"}})
            for bname, q_arr in rots_d.items():
                q_acc = g.acc(q_arr, "VEC4")
                samplers.append({"input": t_acc, "output": q_acc, "interpolation": "LINEAR"})
                channels.append({"sampler": len(samplers) - 1, "target": {"node": bone_node_map[(sname, bname)], "path": "rotation"}})
        animations.append({"name": aname, "channels": channels, "samplers": samplers, "extras": {"loop": True}})

    g.j["nodes"] = nodes
    g.j["meshes"] = meshes
    g.j["skins"] = skins
    g.j["animations"] = animations
    g.j["scenes"] = [{"name": "RiftLabyrinthFaunaRigged", "nodes": root_indices}]
    g.j["scene"] = 0

    glb_bytes = g.to_bytes()
    mib = len(glb_bytes) / (1024.0 * 1024.0)
    assert mib <= 3.50, f"rift_labyrinth_fauna_rigged.glb size {mib:.3f} MiB exceeds 3.50 MiB!"
    OUT_FAUNA_GLB.parent.mkdir(parents=True, exist_ok=True)
    OUT_FAUNA_GLB.write_bytes(glb_bytes)
    print(f"[OK] Wrote {OUT_FAUNA_GLB.relative_to(REPO_ROOT).as_posix()} ({mib:.3f} MiB, {len(species_list)} species, {len(animations)} clips).\n")


# ==============================================================================
# 3. RIGID ARTICULATED VEHICLE BUILDER INFRASTRUCTURE (PART 3B)
# ==============================================================================

class RigidAcc:
    """Rigid PBR mesh accumulator with automatic outward normals & Lengyel VEC4 tangents."""
    def __init__(self, uv_fn: Callable):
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
                i00, i01 = base + r * nc + c, base + r * nc + (c + 1)
                i10, i11 = base + (r + 1) * nc + c, base + (r + 1) * nc + (c + 1)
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
                P[r_i, c_i] = ctr + R @ np.array([xf * hx * sf, yf * hy, zf * hz * sf])
                UV[r_i, c_i] = self.uv_fn(tile, c_i / float(nc - 1), vv, sub_v=sub_v)
        self.add_grid(P, UV, closed_u=True, flip=False)

    def add_sign_panel(self, center, w: float, h: float, thick: float, tile: str, sub_v=(0.0, 1.0), rot3: Optional[np.ndarray] = None):
        """Readable upright sign/emblem plaque (+Z front, -Z back) with crisp non-mirrored face UVs."""
        ctr = np.asarray(center, dtype=np.float64)
        R = np.eye(3) if rot3 is None else np.asarray(rot3, dtype=np.float64)
        hx, hy, hz = 0.5 * w, 0.5 * h, 0.5 * thick
        # Rim box behind plaque
        self.add_box(ctr, (hx, hy, hz * 0.85), tile, sub_v=sub_v, rot3=rot3, bevel=0.05)
        for z_s, flp in ((hz, False), (-hz, True)):
            P = np.zeros((2, 2, 3), dtype=np.float64)
            UV = np.zeros((2, 2, 2), dtype=np.float64)
            for ri, yf in enumerate((1.0, -1.0)):
                for ci, xf in enumerate((-1.0 if not flp else 1.0, 1.0 if not flp else -1.0)):
                    P[ri, ci] = ctr + R @ np.array([xf * hx * 0.96, yf * hy * 0.96, z_s])
                    UV[ri, ci] = self.uv_fn(tile, float(ci), float(ri), sub_v=sub_v)
            self.add_grid(P, UV, closed_u=False, flip=True)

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
        up0 = normalize(up_hint)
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
                P[i, j] = ctr + R @ np.array([rx * st * math.sin(ph), ry * ct, rz * st * math.cos(ph)])
                UV[i, j] = self.uv_fn(tile, j / float(n_lon), i / float(n_lat), sub_v=sub_v)
        self.add_grid(P, UV, closed_u=True, flip=False)

    def add_double_sided_sheet(self, P_front: np.ndarray, tile: str, sub_v=(0.0, 1.0), thickness: float = 0.016):
        nr, nc, _ = P_front.shape
        UV = np.zeros((nr, nc, 2), dtype=np.float64)
        for r in range(nr):
            for c in range(nc):
                UV[r, c] = self.uv_fn(tile, c / max(1.0, float(nc - 1)), r / max(1.0, float(nr - 1)), sub_v=sub_v)
        self.add_grid(P_front, UV, closed_u=False, flip=False)
        d1 = np.zeros_like(P_front); d2 = np.zeros_like(P_front)
        d1[1:-1] = P_front[2:] - P_front[:-2]; d1[0] = P_front[1] - P_front[0]; d1[-1] = P_front[-1] - P_front[-2]
        d2[:, 1:-1] = P_front[:, 2:] - P_front[:, :-2]; d2[:, 0] = P_front[:, 1] - P_front[:, 0]; d2[:, -1] = P_front[:, -1] - P_front[:, -2]
        N = np.cross(d2, d1)
        N /= np.maximum(np.linalg.norm(N, axis=-1, keepdims=True), 1e-9)
        self.add_grid(P_front - N * thickness, UV, closed_u=False, flip=True)

    def add_spoked_wheel(self, radius: float, width: float, n_spokes: int, wood_tile: str,
                         wood_sub=(0.0, 1.0), rim_tile: str = "fg_peat_iron", hub_band_tile: Optional[str] = None):
        n_ring = max(20, n_spokes * 2)
        angs = np.linspace(0.0, TAU, n_ring + 1); angs[-1] = 0.0
        r_in = radius * 0.85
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
        hb_t = rim_tile if hub_band_tile is None else hub_band_tile
        self.add_cyl((-width * 0.86, 0.0, 0.0), (width * 0.86, 0.0, 0.0), radius * 0.16, radius * 0.16, wood_tile, sub_v=wood_sub, n_seg=12)
        self.add_cyl((-width * 0.94, 0.0, 0.0), (-width * 0.72, 0.0, 0.0), radius * 0.178, radius * 0.178, hb_t, n_seg=12)
        self.add_cyl(( width * 0.72, 0.0, 0.0), ( width * 0.94, 0.0, 0.0), radius * 0.178, radius * 0.178, hb_t, n_seg=12)
        for k in range(n_spokes):
            a = k * TAU / n_spokes
            p1 = (0.0, math.cos(a) * radius * 0.13, math.sin(a) * radius * 0.13)
            p2 = (0.0, math.cos(a) * (r_in + 0.015), math.sin(a) * (r_in + 0.015))
            self.add_cyl(p1, p2, radius * 0.032, radius * 0.024, wood_tile, sub_v=wood_sub, n_seg=6)

    def finalize(self) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
        P = np.concatenate(self.pos, axis=0).astype(np.float32)
        N = np.concatenate(self.nrm, axis=0).astype(np.float32)
        UV = np.concatenate(self.uv, axis=0).astype(np.float32)
        TRI = np.concatenate(self.tri, axis=0).astype(np.uint32)
        TAN = compute_lengyel_tangents(P, N, UV, TRI)
        return P, N, TAN, UV, TRI


def make_collider_box(half_xyz, center_xyz) -> Tuple[np.ndarray, np.ndarray, np.ndarray]:
    """Watertight 24-vertex 12-triangle convex box collider for stationary `-convcolonly` nodes."""
    hx, hy, hz = half_xyz
    cx, cy, cz = center_xyz
    faces = [
        ([(+hx, -hy, +hz), (+hx, -hy, -hz), (+hx, +hy, -hz), (+hx, +hy, +hz)], ( 1.0,  0.0,  0.0)),
        ([(-hx, -hy, -hz), (-hx, -hy, +hz), (-hx, +hy, +hz), (-hx, +hy, -hz)], (-1.0,  0.0,  0.0)),
        ([(-hx, +hy, +hz), (+hx, +hy, +hz), (+hx, +hy, -hz), (-hx, +hy, -hz)], ( 0.0,  1.0,  0.0)),
        ([(-hx, -hy, -hz), (+hx, -hy, -hz), (+hx, -hy, +hz), (-hx, -hy, +hz)], ( 0.0, -1.0,  0.0)),
        ([(-hx, -hy, +hz), (+hx, -hy, +hz), (+hx, +hy, +hz), (-hx, +hy, +hz)], ( 0.0,  0.0,  1.0)),
        ([(+hx, -hy, -hz), (-hx, -hy, -hz), (-hx, +hy, -hz), (+hx, +hy, -hz)], ( 0.0,  0.0, -1.0)),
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
    mesh: Optional[Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray]] = None
    collider: Optional[Tuple[np.ndarray, np.ndarray, np.ndarray]] = None
    children: List["VNode"] = field(default_factory=list)
    extras: Optional[Dict] = None


def pivot_node(name: str, translation: Tuple[float, float, float],
               mesh: Optional[Tuple] = None, children: Optional[List[VNode]] = None) -> VNode:
    """Create a pure empty `Pivot_*` Node3D with its geometry placed on `<short>_Mesh` child!"""
    ch = list(children) if children else []
    if mesh is not None:
        short_nm = name[6:] if name.startswith("Pivot_") else name
        ch.insert(0, VNode(f"{short_nm}_Mesh", mesh=mesh))
    return VNode(name, translation=translation, children=ch)


def _export_rigid_glb(out_path: Path, generator: str, scene_name: str, mat_name: str,
                      alb_jpg: bytes, nrm_jpg: bytes, orm_jpg: bytes, emi_jpg: Optional[bytes],
                      vehicles: List[VNode], anim_defs: List[Tuple[str, float, int, Callable]],
                      max_mib: float, orm_arr: Optional[np.ndarray] = None,
                      zero_metal_roots: Tuple[str, ...] = ()) -> None:
    g = GlbBuilder(generator)
    imgs = [
        {"bufferView": g.view(alb_jpg), "mimeType": "image/jpeg", "name": f"{mat_name}_albedo"},
        {"bufferView": g.view(nrm_jpg), "mimeType": "image/jpeg", "name": f"{mat_name}_normal"},
        {"bufferView": g.view(orm_jpg), "mimeType": "image/jpeg", "name": f"{mat_name}_orm"},
    ]
    if emi_jpg is not None:
        imgs.append({"bufferView": g.view(emi_jpg), "mimeType": "image/jpeg", "name": f"{mat_name}_emissive"})
    g.j["images"] = imgs
    g.j["samplers"] = [{"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497}]
    g.j["textures"] = [{"sampler": 0, "source": i} for i in range(len(imgs))]
    mat_dict: Dict = {
        "name": mat_name,
        "pbrMetallicRoughness": {
            "baseColorTexture": {"index": 0},
            "metallicRoughnessTexture": {"index": 2},
            "metallicFactor": 1.0,
            "roughnessFactor": 1.0,
        },
        "normalTexture": {"index": 1, "scale": 1.0},
        "occlusionTexture": {"index": 2},
        "doubleSided": False,
    }
    if emi_jpg is not None:
        mat_dict["emissiveTexture"] = {"index": 3}
        mat_dict["emissiveFactor"] = [1.0, 1.0, 1.0]
    g.j["materials"] = [mat_dict]

    nodes: List[Dict] = []
    meshes: List[Dict] = []
    root_indices: List[int] = []
    pivot_map: Dict[Tuple[str, str], int] = {}

    def emit_vn(vn: VNode, vroot_nm: str, w_off: np.ndarray, b_acc: List[np.ndarray], t_acc: List[int], inside_pivot: bool) -> int:
        is_piv = vn.name.startswith("Pivot_")
        if is_piv:
            assert vn.mesh is None and vn.collider is None, f"{vroot_nm}/{vn.name} must be a pure empty Pivot_* Node3D!"
        if vn.collider is not None:
            assert not inside_pivot and not is_piv, f"Collider {vn.name} forbidden inside Pivot_*!"

        cur_w = w_off + np.asarray(vn.translation, dtype=np.float64)
        nd: Dict = {"name": vn.name}
        if any(abs(c) > 1e-7 for c in vn.translation):
            nd["translation"] = [round(float(x), 5) for x in vn.translation]
        nd["rotation"] = [round(float(x), 6) for x in vn.rotation] if is_piv or vn.rotation != (0.0, 0.0, 0.0, 1.0) else None
        if nd["rotation"] is None:
            del nd["rotation"]
        if vn.extras:
            nd["extras"] = vn.extras

        if vn.mesh is not None:
            P, N, TAN, UV, TRI = vn.mesh
            if orm_arr is not None and vroot_nm in zero_metal_roots:
                Ha, Wa, _ = orm_arr.shape
                px = np.clip((UV[:, 0] * (Wa - 1)).astype(int), 0, Wa - 1)
                py = np.clip((UV[:, 1] * (Ha - 1)).astype(int), 0, Ha - 1)
                mmax = float(orm_arr[py, px, 2].max())
                assert mmax == 0.0, f"STRICT ZERO-METAL violation on {vroot_nm}/{vn.name}: max metallic = {mmax}!"
            idx_dt = np.uint16 if len(P) < 65536 else np.uint32
            midx = len(meshes)
            meshes.append({
                "name": f"{vroot_nm}_{vn.name}",
                "primitives": [{
                    "attributes": {
                        "POSITION":   g.acc(P, "VEC3", 34962, minmax=True),
                        "NORMAL":     g.acc(N, "VEC3", 34962),
                        "TANGENT":    g.acc(TAN, "VEC4", 34962),
                        "TEXCOORD_0": g.acc(UV, "VEC2", 34962),
                    },
                    "indices": g.acc(TRI.reshape(-1).astype(idx_dt), "SCALAR", 34963),
                    "material": 0,
                }],
            })
            nd["mesh"] = midx
            b_acc.append(P.astype(np.float64) + cur_w[None, :])
            t_acc[0] += len(TRI)
        elif vn.collider is not None:
            Pc, Nc, TRIc = vn.collider
            cname = f"{vroot_nm}_{vn.name}"
            nd["name"] = cname
            midx = len(meshes)
            meshes.append({
                "name": cname,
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
        if is_piv:
            pivot_map[(vroot_nm, vn.name)] = my_idx
        if vn.children:
            nodes[my_idx]["children"] = [
                emit_vn(ch, vroot_nm, cur_w, b_acc, t_acc, inside_pivot or is_piv) for ch in vn.children
            ]
        return my_idx

    for vroot in vehicles:
        # Snap visual ground/keel strictly to y_min = 0.000 m before emitting
        pts_tmp: List[np.ndarray] = []

        def _collect(vn: VNode, off: np.ndarray):
            cw = off + np.asarray(vn.translation, dtype=np.float64)
            if vn.mesh is not None:
                pts_tmp.append(vn.mesh[0].astype(np.float64) + cw[None, :])
            for ch in vn.children:
                _collect(ch, cw)

        _collect(vroot, np.zeros(3))
        dy_fix = -float(np.concatenate(pts_tmp, axis=0)[:, 1].min())
        if abs(dy_fix) > 1e-6:
            for ch in vroot.children:
                if ch.collider is None:
                    tx, ty, tz = ch.translation
                    if ch.mesh is not None and tx == 0.0 and ty == 0.0 and tz == 0.0:
                        ch.mesh[0][:, 1] += dy_fix
                    else:
                        ch.translation = (tx, ty + dy_fix, tz)

        b_list: List[np.ndarray] = []
        t_cnt = [0]
        r_idx = emit_vn(vroot, vroot.name, np.zeros(3), b_list, t_cnt, False)
        root_indices.append(r_idx)
        P_all = np.concatenate(b_list, axis=0)
        bmin, bmax = P_all.min(axis=0), P_all.max(axis=0)
        print(
            f"  {vroot.name:<32} | {t_cnt[0]:5d} tris | "
            f"W={bmax[0]-bmin[0]:5.2f}m | L={bmax[2]-bmin[2]:5.2f}m | "
            f"y=[{bmin[1]:+.4f},{bmax[1]:5.2f}]m"
        )
        assert abs(bmin[1]) < 1e-4, f"{vroot.name} not grounded at y=0.000 (y_min={bmin[1]:.5f})!"

    animations = []
    for aname, dur, n_frames, track_fn in anim_defs:
        times = np.linspace(0.0, dur, n_frames, dtype=np.float32)
        t_acc = g.acc(times, "SCALAR", minmax=True)
        samplers, channels = [], []
        rot_dict = track_fn(times, dur)
        for (vnm, pnm), R_list in rot_dict.items():
            if (vnm, pnm) not in pivot_map:
                continue
            qs = []
            for Rm in R_list:
                q = mat_quat(Rm)
                if qs and np.dot(qs[-1], q) < 0:
                    q = -q
                qs.append(q)
            qs[-1] = qs[0].copy() if np.dot(qs[-1], qs[0]) >= 0 else -qs[0].copy()
            q_acc = g.acc(np.array(qs, dtype=np.float32), "VEC4")
            samplers.append({"input": t_acc, "output": q_acc, "interpolation": "LINEAR"})
            channels.append({"sampler": len(samplers) - 1, "target": {"node": pivot_map[(vnm, pnm)], "path": "rotation"}})
        if channels:
            animations.append({"name": aname, "channels": channels, "samplers": samplers, "extras": {"loop": True}})

    g.j["nodes"] = nodes
    g.j["meshes"] = meshes
    if animations:
        g.j["animations"] = animations
    g.j["scenes"] = [{"name": scene_name, "nodes": root_indices}]
    g.j["scene"] = 0

    glb_bytes = g.to_bytes()
    mib = len(glb_bytes) / (1024.0 * 1024.0)
    assert mib <= max_mib, f"{out_path.name} size {mib:.3f} MiB exceeds {max_mib:.2f} MiB!"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_bytes(glb_bytes)
    print(f"[OK] Wrote {out_path.relative_to(REPO_ROOT).as_posix()} ({mib:.3f} MiB, {len(vehicles)} roots, {len(animations)} clips).\n")


# ==============================================================================
# 4. PART 3B-1: 4 CULTURAL WATERCRAFT (rift_and_labyrinth_watercraft.glb)
# ==============================================================================

WATER_TILES: Dict[str, Tuple[float, float, float, float]] = {
    # Row 0: Lizardmen Reed/Bone/Lacquer/Bronze (Zero iron, zero cloth!)
    "liz_reed_pontoon":   (0.00, 0.00, 0.25, 0.25),  # Bundled Rift marsh-reed pontoons w/ oxblood cane lashings
    "liz_bone_lacquer":   (0.25, 0.00, 0.50, 0.25),  # Top: bleached hexapod-bone rib; Bot: mirror oxblood/ebony lacquer
    "liz_taotie_bronze":  (0.50, 0.00, 0.75, 0.25),  # Cast Shang verdigris bronze taotie mask & leiwen frieze
    "liz_chitin_dugout":  (0.75, 0.00, 1.00, 0.25),  # Top: dark fen swamp-timber dugout; Bot: iridescent hexapod chitin
    # Row 1: Dalab West-Rift Lake Coaster
    "dal_oak_planking":   (0.00, 0.25, 0.25, 0.50),  # Carvel Sprawl-oak hull planking & caulked deck seams
    "dal_fret_frieze":    (0.25, 0.25, 0.50, 0.50),  # Terracotta, cream & turquoise Tiwanaku stepped-fret sheer frieze
    "dal_eye_emblem":     (0.50, 0.25, 0.75, 0.50),  # Painted golden-rayed turquoise Eye of Dalab deckhouse bulkhead!
    "dal_sail_canvas":    (0.75, 0.25, 1.00, 0.50),  # Sun-cream & sacred-terracotta banded lake sail + hemp cordage
    # Row 2: Kimr Zero-Metal Tusker-Hide Bull-Boat (STRICT 0.00 METALNESS!)
    "kimr_twsgr_rawhide": (0.00, 0.50, 0.25, 0.75),  # Stitched wrinkled Twsgr pachyderm rawhide hull (0.00 metal!)
    "kimr_terrace_band":  (0.25, 0.50, 0.50, 0.75),  # Kaolin, charcoal & red-ochre stepped water-terrace rim (0.00 metal!)
    "kimr_willow_rib":    (0.50, 0.50, 0.75, 0.75),  # Top: peeled willow/larch frame; Bot: bleached mammoth rib (0.00 metal!)
    "kimr_horn_bundle":   (0.75, 0.50, 1.00, 0.75),  # Top: Aurochs horn blade; Bot: buckskin Hirw bundle & Mimbres bowl (0.00 metal!)
    # Row 3: Cargo & Shared Non-Iron Accents
    "liz_reed_mat_hal":   (0.00, 0.75, 0.25, 1.00),  # Top: 105-deg woven reed mat; Bot: crystalline Skink salt ingots (0 metal)
    "dal_bronze_fitting": (0.25, 0.75, 0.50, 1.00),  # Dalab gilt/tin-bronze thole-locks & rudder pintles
    "dal_toll_amphora":   (0.50, 0.75, 0.75, 1.00),  # Top: terracotta amphora & turquoise glaze; Bot: braided hemp rope (0 metal)
    "kimr_sinew_lashing": (0.75, 0.75, 1.00, 1.00),  # Yucca cordage & red-ochre rawhide stitching (0.00 metal!)
}


def map_water_uv(tile: str, u, v, sub_v=(0.0, 1.0)) -> np.ndarray:
    u0, v0, u1, v1 = WATER_TILES[tile]
    pu, pv = 0.009, 0.009
    au0, au1 = u0 + pu, u1 - pu
    av0, av1 = v0 + pv, v1 - pv
    sv0 = av0 + (av1 - av0) * sub_v[0]
    sv1 = av0 + (av1 - av0) * sub_v[1]
    uu = au0 + np.clip(u, 0.0, 1.0) * (au1 - au0)
    vv = sv0 + np.clip(v, 0.0, 1.0) * (sv1 - sv0)
    return np.stack([uu, vv], axis=-1)


def build_watercraft_atlas() -> Tuple[bytes, bytes, bytes, np.ndarray]:
    S = 1024
    tw = th = 256
    albedo = np.zeros((S, S, 3), dtype=np.float64)
    height = np.zeros((S, S), dtype=np.float64)
    rough = np.full((S, S), 0.65, dtype=np.float64)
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

    f_wd = _fbm(th, tw, [(6, 48, 0.65), (16, 96, 0.35)], 7101)
    f_gn = _fbm(th, tw, [(14, 14, 0.55), (32, 32, 0.45)], 7102)
    grain = 0.5 + 0.5 * np.sin(yy * TAU * 10.0 + 2.8 * f_wd)
    weave = 0.5 + 0.25 * np.sin(xx * TAU * 32.0) + 0.25 * np.sin(yy * TAU * 32.0)

    # (0,0) liz_reed_pontoon: Bundled golden-olive Rift marsh-reeds w/ oxblood-lacquered cane lashings (0 metal)
    stalks = 0.5 + 0.5 * np.cos(xx * TAU * 18.0)
    lash = np.exp(-((((yy * 5.0) % 1.0 - 0.5) / 0.07) ** 2))
    reed_c = np.array([0.62, 0.53, 0.30])[None, None, :] * (0.78 + 0.32 * stalks[:, :, None]) * (0.86 + 0.22 * f_wd[:, :, None])
    reed_c = reed_c * (1.0 - 0.65 * lash[:, :, None]) + np.array([0.44, 0.08, 0.06])[None, None, :] * (0.65 * lash[:, :, None])
    put(0, 0, reed_c, 0.65 * stalks + 0.45 * lash, 0.62 - 0.28 * lash)

    # (1,0) liz_bone_lacquer: Top (0..0.52) bleached hexapod-bone rib; Bot (0.52..1.0) mirror-gloss oxblood lacquer (0 metal)
    w_lac = smoothstep(0.50, 0.55, yy)
    bone_c = np.array([0.84, 0.80, 0.68])[None, None, :] * (0.88 + 0.18 * f_wd[:, :, None])
    ox_c = np.array([0.48, 0.075, 0.060])[None, None, :] * (0.85 + 0.24 * f_gn[:, :, None])
    put(1, 0, bone_c * (1.0 - w_lac)[:, :, None] + ox_c * w_lac[:, :, None],
        0.35 * f_wd * (1.0 - w_lac) + 0.15 * f_gn * w_lac, 0.44 * (1.0 - w_lac) + 0.14 * w_lac)

    # (2,0) liz_taotie_bronze: Bilateral Shang verdigris bronze taotie mask & leiwen spiral band
    im_tt = Image.new("RGB", (tw, th), (48, 128, 106))
    dtt = ImageDraw.Draw(im_tt)
    dtt.rectangle([8, 8, tw - 9, th - 9], outline=(190, 152, 76), width=4)
    for sgn in (-1, 1):
        ex = int(tw * 0.5 + sgn * 56)
        dtt.ellipse([ex - 26, 86, ex + 26, 128], outline=(212, 172, 88), width=4)
        _draw_leiwen_spiral(dtt, ex, 107, 13.0, ccw=(sgn < 0), col=(218, 178, 92), w=3)
        dtt.line([(int(tw * 0.5 + sgn * 16), 72), (int(tw * 0.5 + sgn * 56), 34), (int(tw * 0.5 + sgn * 96), 44)],
                 fill=(206, 166, 84), width=6)
        _draw_leiwen_spiral(dtt, tw * 0.5 + sgn * 62, 188, 24.0, ccw=(sgn > 0), fracture=(sgn > 0), col=(196, 156, 78), w=3)
    dtt.line([(tw // 2, 18), (tw // 2, th - 18)], fill=(212, 172, 88), width=5)
    tt_arr = np.asarray(im_tt, dtype=np.float64) / 255.0
    rel_t = (tt_arr[..., 0] > 0.52).astype(np.float64)
    put(2, 0, tt_arr * (0.86 + 0.22 * f_gn[:, :, None]), 0.75 * rel_t + 0.20 * f_gn, 0.46 - 0.20 * rel_t, 0.45 + 0.46 * rel_t)

    # (3,0) liz_chitin_dugout: Top (0..0.52) charred/oiled fen dugout wood; Bot (0.52..1.0) iridescent green-bronze chitin (0 metal)
    w_ch = smoothstep(0.50, 0.55, yy)
    dug_c = np.array([0.24, 0.19, 0.14])[None, None, :] * (0.78 + 0.34 * grain[:, :, None])
    chit_c = np.array([0.16, 0.28, 0.22])[None, None, :] * (0.76 + 0.38 * f_gn[:, :, None])
    put(3, 0, dug_c * (1.0 - w_ch)[:, :, None] + chit_c * w_ch[:, :, None],
        0.45 * grain * (1.0 - w_ch) + 0.40 * f_gn * w_ch, 0.54 * (1.0 - w_ch) + 0.24 * w_ch)

    # (0,1) dal_oak_planking: Sculpted Sprawl-oak carvel hull planks w/ caulked seams
    pseam = 1.0 - 0.36 * np.exp(-(((np.sin(yy * math.pi * 8.0)) / 0.05) ** 2))
    oak_c = np.array([0.42, 0.28, 0.16])[None, None, :] * (0.78 + 0.36 * grain[:, :, None]) * pseam[:, :, None]
    put(0, 1, oak_c, 0.48 * grain * pseam, 0.50 + 0.14 * (1.0 - pseam))

    # (1,1) dal_fret_frieze: Tiwanaku stepped-fret carved sheer frieze in sacred terracotta, cream & turquoise
    im_fr = Image.new("RGB", (tw, th), (174, 56, 36))
    dfr = ImageDraw.Draw(im_fr)
    dfr.rectangle([0, 0, tw, 38], fill=(28, 140, 138))
    dfr.rectangle([0, th - 38, tw, th], fill=(28, 140, 138))
    for fx in range(8, tw, 64):
        dfr.polygon([(fx, 196), (fx, 140), (fx + 18, 140), (fx + 18, 86), (fx + 48, 86),
                     (fx + 48, 140), (fx + 30, 140), (fx + 30, 196)],
                    fill=(238, 228, 204), outline=(32, 28, 26), width=2)
    fr_arr = (np.asarray(im_fr, dtype=np.float64) / 255.0) * (0.88 + 0.18 * f_wd[:, :, None])
    put(1, 1, fr_arr, 0.45 * f_wd, np.full((th, tw), 0.48))

    # (2,1) dal_eye_emblem: Painted golden-rayed turquoise Eye of Dalab deckhouse mural!
    im_ey = Image.new("RGB", (tw, th), (168, 52, 34))
    dey = ImageDraw.Draw(im_ey)
    dey.rectangle([8, 8, tw - 9, th - 9], outline=(236, 226, 202), width=5)
    dey.rectangle([16, 16, tw - 17, th - 17], outline=(28, 142, 140), width=4)
    cx_e, cy_e = tw // 2, th // 2
    for ray_i in range(16):
        ang = ray_i * TAU / 16.0
        r_len = 96 if (ray_i % 2 == 0) else 74
        dey.line([(cx_e + int(34 * math.cos(ang)), cy_e + int(24 * math.sin(ang))),
                  (cx_e + int(r_len * math.cos(ang)), cy_e + int(r_len * math.sin(ang)))],
                 fill=(232, 186, 62), width=5 if (ray_i % 2 == 0) else 3)
    dey.polygon([(cx_e - 68, cy_e), (cx_e, cy_e - 42), (cx_e + 68, cy_e), (cx_e, cy_e + 42)],
                fill=(242, 236, 218), outline=(30, 26, 24), width=4)
    dey.ellipse([cx_e - 30, cy_e - 30, cx_e + 30, cy_e + 30], fill=(26, 152, 150), outline=(232, 186, 62), width=3)
    dey.ellipse([cx_e - 12, cy_e - 12, cx_e + 12, cy_e + 12], fill=(18, 28, 32))
    ey_arr = (np.asarray(im_ey, dtype=np.float64) / 255.0) * (0.90 + 0.16 * f_wd[:, :, None])
    put(2, 1, ey_arr, 0.35 * f_wd, np.full((th, tw), 0.42))

    # (3,1) dal_sail_canvas: Cream West-Rift lake sailcloth w/ sacred terracotta & turquoise bands
    seam_s = 1.0 - 0.18 * np.exp(-(((np.sin(xx * math.pi * 8.0)) / 0.06) ** 2))
    b_red = ((yy > 0.16) & (yy < 0.26)) | ((yy > 0.74) & (yy < 0.84))
    b_trq = (yy > 0.46) & (yy < 0.54)
    sc_col = np.array([0.90, 0.86, 0.75])[None, None, :]
    sc_col = np.where(b_red[:, :, None], np.array([0.74, 0.24, 0.16])[None, None, :], sc_col)
    sc_col = np.where(b_trq[:, :, None], np.array([0.14, 0.54, 0.54])[None, None, :], sc_col)
    put(3, 1, sc_col * seam_s[:, :, None] * (0.90 + 0.16 * weave[:, :, None]), 0.55 * weave, np.full((th, tw), 0.78))

    # (0,2) kimr_twsgr_rawhide: STRICT 0.00 METAL — Stitched thick wrinkled Twsgr pachyderm rawhide!
    wrink_t = 0.5 + 0.5 * np.sin(xx * 24.0 + 3.2 * f_gn) * np.cos(yy * 24.0 - 2.8 * f_gn)
    stitch = np.exp(-((((xx * 3.0) % 1.0 - 0.5) / 0.03) ** 2)) * (0.5 + 0.5 * np.cos(yy * TAU * 32.0))
    tws_c = np.array([0.44, 0.33, 0.22])[None, None, :] * (0.76 + 0.36 * (0.6 * f_gn + 0.4 * wrink_t)[:, :, None])
    tws_c = tws_c * (1.0 - 0.55 * stitch[:, :, None]) + np.array([0.78, 0.70, 0.52])[None, None, :] * (0.55 * stitch[:, :, None])
    put(0, 2, tws_c, 0.65 * wrink_t + 0.45 * stitch, np.full((th, tw), 0.72), np.zeros((th, tw)))

    # (1,2) kimr_terrace_band: STRICT 0.00 METAL — Kaolin, charcoal & red-ochre Pueblo water-terrace rim (zero script, zero spirals!)
    im_kt = Image.new("RGB", (tw, th), (124, 92, 62))
    dkt = ImageDraw.Draw(im_kt)
    dkt.rectangle([0, 24, tw, th - 24], fill=(228, 220, 200))
    dkt.line([(0, 28), (tw, 28)], fill=(34, 30, 26), width=5)
    dkt.line([(0, th - 28), (tw, th - 28)], fill=(34, 30, 26), width=5)
    for tx in range(4, tw, 64):
        dkt.polygon([(tx, 196), (tx + 56, 196), (tx + 56, 162), (tx + 42, 162),
                     (tx + 42, 128), (tx + 28, 96), (tx + 14, 128), (tx + 14, 162), (tx, 162)],
                    fill=(158, 48, 30), outline=(34, 30, 26), width=3)
    kt_arr = (np.asarray(im_kt, dtype=np.float64) / 255.0) * (0.86 + 0.22 * f_gn[:, :, None])
    put(1, 2, kt_arr, 0.45 * f_gn, np.full((th, tw), 0.74), np.zeros((th, tw)))

    # (2,2) kimr_willow_rib: STRICT 0.00 METAL — Top (0..0.52) peeled willow/larch; Bot (0.52..1.0) mammoth rib bone
    w_mrb = smoothstep(0.50, 0.55, yy)
    wil_c = np.array([0.62, 0.48, 0.30])[None, None, :] * (0.80 + 0.32 * grain[:, :, None])
    mrb_c = np.array([0.85, 0.81, 0.70])[None, None, :] * (0.88 + 0.18 * f_wd[:, :, None])
    put(2, 2, wil_c * (1.0 - w_mrb)[:, :, None] + mrb_c * w_mrb[:, :, None],
        0.45 * grain * (1.0 - w_mrb) + 0.30 * f_wd * w_mrb, 0.58 * (1.0 - w_mrb) + 0.46 * w_mrb, np.zeros((th, tw)))

    # (3,2) kimr_horn_bundle: STRICT 0.00 METAL — Top (0..0.48) Aurochs horn paddle blade; Bot (0.48..1.0) buckskin Hirw bundle
    w_hb = smoothstep(0.46, 0.52, yy)
    hrn_b = np.array([0.24, 0.20, 0.16])[None, None, :] * (0.80 + 0.32 * grain[:, :, None])
    bck_b = np.array([0.68, 0.52, 0.34])[None, None, :] * (0.82 + 0.26 * f_gn[:, :, None])
    put(3, 2, hrn_b * (1.0 - w_hb)[:, :, None] + bck_b * w_hb[:, :, None],
        0.45 * grain * (1.0 - w_hb) + 0.45 * f_gn * w_hb, 0.40 * (1.0 - w_hb) + 0.78 * w_hb, np.zeros((th, tw)))

    # (0,3) liz_reed_mat_hal: Top (0..0.52) 105-deg rhombic reed deck mat; Bot (0.52..1.0) Skink halite ingots (0 metal)
    w_hl = smoothstep(0.50, 0.55, yy)
    rmat_c = np.array([0.68, 0.58, 0.35])[None, None, :] * (0.80 + 0.28 * weave[:, :, None])
    hal_w = np.array([0.90, 0.88, 0.84])[None, None, :] * (0.88 + 0.18 * f_gn[:, :, None])
    put(0, 3, rmat_c * (1.0 - w_hl)[:, :, None] + hal_w * w_hl[:, :, None],
        0.65 * weave * (1.0 - w_hl) + 0.50 * f_gn * w_hl, 0.66 * (1.0 - w_hl) + 0.30 * w_hl, np.zeros((th, tw)))

    # (1,3) dal_bronze_fitting: Dalab cast gilt/tin-bronze thole-locks & pintles
    brz_d = np.array([0.78, 0.58, 0.24])[None, None, :] * (0.86 + 0.22 * f_gn[:, :, None])
    put(1, 3, brz_d, 0.35 * f_gn, np.full((th, tw), 0.26), np.full((th, tw), 0.90))

    # (2,3) dal_toll_amphora: Top (0..0.52) terracotta & turquoise-necked toll jar; Bot (0.52..1.0) braided hemp rope (0 metal)
    w_rp = smoothstep(0.50, 0.55, yy)
    amp_c = np.where((yy < 0.18)[:, :, None], np.array([0.16, 0.64, 0.62])[None, None, :], np.array([0.72, 0.34, 0.22])[None, None, :])
    braid = 0.5 + 0.5 * np.sin((xx * 12.0 + yy * 26.0) * TAU)
    rope_c = np.array([0.66, 0.55, 0.37])[None, None, :] * (0.78 + 0.34 * braid[:, :, None])
    put(2, 3, amp_c * (0.86 + 0.20 * f_gn[:, :, None]) * (1.0 - w_rp)[:, :, None] + rope_c * w_rp[:, :, None],
        0.35 * f_gn * (1.0 - w_rp) + 0.75 * braid * w_rp, 0.42 * (1.0 - w_rp) + 0.84 * w_rp, np.zeros((th, tw)))

    # (3,3) kimr_sinew_lashing: STRICT 0.00 METAL — Yucca fibre cordage & red-ochre sinew wraps!
    sin_c = np.array([0.68, 0.50, 0.32])[None, None, :] * (0.78 + 0.34 * braid[:, :, None])
    put(3, 3, sin_c, 0.75 * braid, np.full((th, tw), 0.80), np.zeros((th, tw)))

    nrm_rgb, orm_rgb = _height_to_normal_and_orm(height, rough, metal, strength=2.4)
    return _encode_jpg(albedo, 92), _encode_jpg(nrm_rgb, 91), _encode_jpg(orm_rgb, 91), orm_rgb


def build_4_watercraft() -> Tuple[List[VNode], List[Tuple[str, float, int, Callable]]]:
    vessels: List[VNode] = []

    # --------------------------------------------------------------------------
    # 1. `liz_eleven_rib_reed_barge` (2.60 m W x 9.80 m L x 2.10 m H)
    #    11 odd-count arched hexapod-bone & lacquered-cane exterior ribs,
    #    pointed twin prows (never round arches!), bronze taotie stempost, zero iron/cloth!
    # --------------------------------------------------------------------------
    b1 = RigidAcc(map_water_uv)
    # Twin bundled marsh-reed lateral pontoons + central reed keel-bundle tapering to SHARP POINTED TWIN PROWS fore & aft!
    nz_p = 21
    us_p = np.linspace(-1.0, 1.0, nz_p)
    for s_lat in (-1.0, 1.0):
        pts_p, rads_p = [], []
        for u in us_p:
            au = abs(u)
            taper = max(0.05, 1.0 - (au ** 1.85))
            # Sharp angular pointed twin prows rising linearly/sharply at ends (never round arches!)
            sheer_y = 0.32 + 1.32 * (max(0.0, au - 0.52) / 0.48) ** 1.35
            x_p = s_lat * (0.86 * taper + 0.20 * (au ** 2.0))  # twin pointed horn-prows separated +/-0.20 m!
            z_p = u * 4.82
            pts_p.append([x_p, sheer_y, z_p])
            rads_p.append([0.34 * taper + 0.02, 0.32 * taper + 0.02])
        b1.add_tube(pts_p, rads_p, "liz_reed_pontoon", n_seg=12)
    # Central reed floor mattress resting flat at y = 0.000 m midships
    ctr_pts, ctr_rads = [], []
    for u in np.linspace(-0.84, 0.84, 15):
        tap = max(0.08, 1.0 - (abs(u / 0.84) ** 2.0))
        ctr_pts.append([0.0, 0.24 + 0.38 * (abs(u / 0.84) ** 2.2), u * 4.70])
        ctr_rads.append([0.62 * tap, 0.24 * tap])
    b1.add_tube(ctr_pts, ctr_rads, "liz_reed_pontoon", n_seg=12)
    # Woven 105-deg marsh-reed flat cargo deck (`y = 0.50 m`)
    b1.add_box((0.0, 0.50, 0.0), (0.84, 0.045, 3.15), "liz_reed_mat_hal", sub_v=(0.02, 0.48), bevel=0.05)

    # EXACT 11 ODD-COUNT Exterior Structural Hexapod-Bone & Oxblood-Lacquered-Cane Ribs (`i = 0..10`)!
    # Pointed two-chord gothic/gable apex (never round Marsh-Arab arches per DESIGN.md:112!), reaching x = +/-1.30 m (2.60 m W)!
    rib_zs = np.linspace(-3.35, 3.35, 11)
    assert len(rib_zs) == 11
    for idx_r, rz in enumerate(rib_zs):
        end_t = 1.0 - 0.26 * ((abs(rz) / 3.35) ** 1.8)
        w_rib = 1.255 * end_t  # +0.045 tube radius at midships -> exact +/-1.300 m = 2.60 m W!
        h_apex = 1.58 + 0.14 * (1.0 - abs(rz) / 3.35)
        for s_side in (-1.0, 1.0):
            # Crisp pointed two-segment rib half meeting at a sharp dorsal ridge-keel!
            half_pts = [
                [s_side * (w_rib * 0.88), 0.18, rz],
                [s_side * w_rib,          0.74, rz],
                [s_side * (w_rib * 0.54), 1.24, rz],
                [0.0,                     h_apex, rz],
            ]
            b1.add_tube(half_pts, [[0.038, 0.038], [0.045, 0.045], [0.040, 0.040], [0.036, 0.036]],
                        "liz_bone_lacquer", sub_v=(0.02, 0.48) if (idx_r % 2 == 0) else (0.54, 0.98), n_seg=8)
        # Bronze *leiwen* ridge-collar clasping each pointed rib apex!
        b1.add_box((0.0, h_apex, float(rz)), (0.065, 0.055, 0.055), "liz_taotie_bronze", rot3=rot_z(math.pi * 0.25))
    # Longitudinal oxblood-lacquered cane ridge-pole & twin gunwale stringers tying all 11 ribs together
    b1.add_cyl((0.0, 1.66, -3.50), (0.0, 1.66, 3.50), 0.036, 0.036, "liz_bone_lacquer", sub_v=(0.54, 0.98), n_seg=8)
    for sx in (-1.12, 1.12):
        b1.add_cyl((sx, 0.74, -3.20), (sx, 0.74, 3.20), 0.032, 0.032, "liz_bone_lacquer", sub_v=(0.54, 0.98), n_seg=8)

    # Cast-bronze bilateral *taotie* stempost rising between the pointed twin bow-prows to exact y = 2.10 m!
    b1.add_tube([[0.0, 0.85, 4.15], [0.0, 1.62, 4.58], [0.0, 2.04, 4.72]],
                [[0.085, 0.11], [0.075, 0.095], [0.055, 0.070]], "liz_taotie_bronze", n_seg=8)
    b1.add_sign_panel((0.0, 1.88, 4.76), 0.44, 0.44, 0.06, "liz_taotie_bronze")

    # `Pivot_SteeringSweep` at (0.42, 0.88, -4.15): Bone & oxblood-lacquered stern steering sweep oar
    sw1 = RigidAcc(map_water_uv)
    sw1.add_cyl((0.0, 0.36, 1.15), (0.0, -0.44, -0.70), 0.036, 0.028, "liz_bone_lacquer", sub_v=(0.54, 0.98), n_seg=8)
    sw1.add_box((0.0, -0.48, -0.58), (0.022, 0.16, 0.36), "liz_taotie_bronze", rot3=rot_x(-0.38))

    # `Slot_Cargo_SaltIngots`: Corded Skink halite blocks & verdigris Shang oxhide bronze ingots forward
    cs1 = RigidAcc(map_water_uv)
    for bx in (-0.36, 0.36):
        for bz in (0.75, 1.55):
            cs1.add_box((bx, 0.68, bz), (0.24, 0.14, 0.30), "liz_reed_mat_hal", sub_v=(0.54, 0.98), bevel=0.08)
            cs1.add_box((bx, 0.86, bz), (0.18, 0.045, 0.24), "liz_taotie_bronze", bevel=0.12)

    # `Slot_Cargo_RelicCrate`: 105-deg rhombic oxblood-lacquered & bronze *leiwen* Coil Round reliquary coffer aft
    cr1 = RigidAcc(map_water_uv)
    cr1.add_box((0.0, 0.84, -1.15), (0.48, 0.30, 0.64), "liz_bone_lacquer", sub_v=(0.54, 0.98), rot3=rot_y(0.26), bevel=0.06)
    cr1.add_box((0.0, 1.16, -1.15), (0.52, 0.05, 0.68), "liz_taotie_bronze", rot3=rot_y(0.26), bevel=0.08)

    vessels.append(VNode(
        "liz_eleven_rib_reed_barge",
        children=[
            VNode("HullBody", mesh=b1.finalize()),
            VNode("HullCollider-convcolonly", collider=make_collider_box((1.25, 0.85, 4.75), (0.0, 0.85, 0.0))),
            pivot_node("Pivot_SteeringSweep", (0.42, 0.88, -4.15), mesh=sw1.finalize()),
            VNode("Slot_Cargo_SaltIngots", mesh=cs1.finalize()),
            VNode("Slot_Cargo_RelicCrate", mesh=cr1.finalize()),
        ],
    ))

    # --------------------------------------------------------------------------
    # 2. `liz_fen_harpoon_skiff` (1.15 m W x 4.80 m L x 0.95 m H)
    #    Iguana dugout-and-chitin outrigger lagoon skiff, verdigris bronze harpoon-rest, zero iron/cloth!
    # --------------------------------------------------------------------------
    b2 = RigidAcc(map_water_uv)
    # Narrow shallow-draft dugout hull shifted slightly to x = -0.22 m so port chitin outrigger at x = +0.49 m gives exact 1.15 m W!
    nz_s = 17
    us_s = np.linspace(-1.0, 1.0, nz_s)
    prof_sk = [
        (-1.00, 1.00), (-1.05, 0.55), (-0.55, 0.00), (0.55, 0.00), (1.05, 0.55), (1.00, 1.00),
        (0.78, 0.96), (0.68, 0.26), (-0.68, 0.26), (-0.78, 0.96), (-1.00, 1.00),
    ]
    P_sk = np.zeros((nz_s, len(prof_sk), 3), dtype=np.float64)
    UV_sk = np.zeros((nz_s, len(prof_sk), 2), dtype=np.float64)
    for ri, u in enumerate(us_s):
        tap = max(0.05, 1.0 - (abs(u) ** 1.9))
        rocker = 0.14 * max(0.0, abs(u) - 0.58) / 0.42
        sheer = 0.22 * (u * u)
        for ci, (xf, yf) in enumerate(prof_sk):
            P_sk[ri, ci] = np.array([-0.24 + xf * 0.32 * tap, rocker + yf * (0.40 + sheer - rocker), u * 2.40])
            UV_sk[ri, ci] = map_water_uv("liz_chitin_dugout", ci / float(len(prof_sk) - 1), (u + 1.0) * 0.5, sub_v=(0.02, 0.48))
    b2.add_grid(P_sk, UV_sk, closed_u=True, flip=True)

    # Starboard/port (+X) butchered Rift hexapod-chitin outrigger pontoon (`x = +0.495 m`, radius 0.08 -> +0.575 m; -0.575..+0.575 = 1.15 m W!)
    out_pts = [[0.495, 0.24, -1.55], [0.495, 0.09, -0.75], [0.495, 0.09, 0.75], [0.495, 0.26, 1.62]]
    out_rads = [[0.02, 0.03], [0.08, 0.09], [0.08, 0.09], [0.02, 0.03]]
    b2.add_tube(out_pts, out_rads, "liz_chitin_dugout", sub_v=(0.54, 0.98), n_seg=10)
    for az in (-0.82, 0.82):
        aka_pts = [[-0.50, 0.40, az], [0.05, 0.48, az], [0.495, 0.14, az]]
        b2.add_tube(aka_pts, [[0.024, 0.024], [0.028, 0.028], [0.022, 0.022]], "liz_bone_lacquer", sub_v=(0.02, 0.48), n_seg=8)

    # Midships woven marsh-reed live fish-well + lattice lid
    b2.add_box((-0.24, 0.28, -0.10), (0.20, 0.14, 0.44), "liz_reed_pontoon", bevel=0.12)
    b2.add_box((-0.24, 0.43, -0.10), (0.21, 0.02, 0.45), "liz_reed_mat_hal", sub_v=(0.02, 0.48), bevel=0.10)

    # Verdigris Shang bronze forked harpoon-rest at bow reaching exact y = 0.95 m + racked barbed bronze harpoon!
    b2.add_cyl((-0.24, 0.48, 2.02), (-0.24, 0.82, 2.12), 0.030, 0.024, "liz_taotie_bronze", n_seg=8)
    for sx in (-1.0, 1.0):
        b2.add_tube([[-0.24, 0.80, 2.12], [-0.24 + sx * 0.09, 0.94, 2.15]],
                    [[0.020, 0.020], [0.012, 0.012]], "liz_taotie_bronze", n_seg=6)
    # Spare lacquered-cane barbed bronze harpoon resting in bow fork
    b2.add_cyl((-0.24, 0.56, 0.45), (-0.24, 0.89, 2.36), 0.016, 0.013, "liz_bone_lacquer", sub_v=(0.54, 0.98), n_seg=6)

    # `Pivot_PolePaddle` at (-0.48, 0.52, -0.65): Dual-purpose Iguana fen push-pole & leaf paddle
    pp2 = RigidAcc(map_water_uv)
    pp2.add_cyl((0.0, 0.28, -1.10), (0.0, -0.22, 1.20), 0.020, 0.018, "liz_bone_lacquer", sub_v=(0.54, 0.98), n_seg=8)
    pp2.add_box((0.0, -0.20, 1.05), (0.014, 0.085, 0.28), "liz_chitin_dugout", sub_v=(0.54, 0.98), rot3=rot_x(0.20))

    vessels.append(VNode(
        "liz_fen_harpoon_skiff",
        children=[
            VNode("HullBody", mesh=b2.finalize()),
            VNode("HullCollider-convcolonly", collider=make_collider_box((0.55, 0.35, 2.35), (0.0, 0.35, 0.0))),
            pivot_node("Pivot_PolePaddle", (-0.48, 0.52, -0.65), mesh=pp2.finalize()),
        ],
    ))

    # --------------------------------------------------------------------------
    # 3. `dalab_ledge_sail_barge` (3.60 m W x 12.80 m L x 9.40 m H)
    #    Oak-plank & Tiwanaku fret-carved West-Rift lake coaster, aft deckhouse
    #    with painted Eye of Dalab, Pivot_YardSail + 6 Pivot_Oar_0..5 sweeps + Slot_Cargo_TollCrates!
    # --------------------------------------------------------------------------
    b3 = RigidAcc(map_water_uv)
    nz_d = 19
    us_d = np.linspace(-1.0, 1.0, nz_d)
    prof_d = [
        (-1.00, 1.00), (-1.04, 0.72), (-0.82, 0.14), (-0.46, 0.00),
        ( 0.46, 0.00), ( 0.82, 0.14), ( 1.04, 0.72), ( 1.00, 1.00),
        ( 0.85, 0.98), ( 0.78, 0.34), (-0.78, 0.34), (-0.85, 0.98), (-1.00, 1.00),
    ]
    P_dl = np.zeros((nz_d, len(prof_d), 3), dtype=np.float64)
    UV_dl = np.zeros((nz_d, len(prof_d), 2), dtype=np.float64)
    for ri, u in enumerate(us_d):
        bfac = max(0.06, float(1.0 - (abs(u) ** (2.1 if u > 0 else 2.5))))
        sheer = 0.48 * (u * u) * (1.25 if u > 0 else 0.90)
        rocker = 0.32 * max(0.0, abs(u) - 0.58) / 0.42
        for ci, (xf, yf) in enumerate(prof_d):
            P_dl[ri, ci] = np.array([xf * 1.72 * bfac, rocker + yf * (1.22 + sheer - rocker), u * 6.22])
            frieze = ci in (0, 1, 6, 7, 12)
            UV_dl[ri, ci] = map_water_uv("dal_fret_frieze" if frieze else "dal_oak_planking",
                                         ci / float(len(prof_d) - 1), (u + 1.0) * 0.5)
    b3.add_grid(P_dl, UV_dl, closed_u=True, flip=True)

    # Stepped Tiwanaku carved bow stempost reaching z = +6.40 m & stern rudder/post reaching z = -6.40 m (exact 12.80 m L!)
    b3.add_box((0.0, 1.24, 4.75), (1.15, 0.07, 1.15), "dal_oak_planking")
    b3.add_tube([[0.0, 1.15, 5.75], [0.0, 1.92, 6.24], [0.0, 2.48, 6.36]],
                [[0.16, 0.20], [0.14, 0.18], [0.12, 0.14]], "dal_fret_frieze", n_seg=8)
    b3.add_box((0.0, 0.85, -6.24), (0.055, 0.58, 0.16), "dal_oak_planking")

    # Aft Cahokian/Tiwanaku Deckhouse (`z in [-5.30, -2.35]`) with prominent painted EYE OF DALAB forward & aft murals!
    b3.add_box((0.0, 1.88, -3.82), (1.22, 0.68, 1.46), "dal_oak_planking", bevel=0.05)
    b3.add_box((0.0, 2.62, -3.82), (1.34, 0.10, 1.58), "dal_fret_frieze", bevel=0.07)
    b3.add_sign_panel((0.0, 1.96, -2.33), 1.56, 0.96, 0.05, "dal_eye_emblem")
    b3.add_sign_panel((0.0, 1.96, -5.31), 1.32, 0.84, 0.05, "dal_eye_emblem", rot3=rot_y(math.pi))
    for sx in (-1.24, 1.24):
        b3.add_sign_panel((sx, 1.96, -3.82), 1.80, 0.68, 0.04, "dal_fret_frieze", rot3=rot_y((1.0 if sx > 0 else -1.0) * 0.5 * math.pi))

    # Rowing thwarts & 6 cast-bronze thole-locks + Heavy Sprawl-oak mast rising to exact y = 9.40 m!
    for oz in (-1.10, 0.35, 1.80):
        b3.add_box((0.0, 0.96, oz), (1.42, 0.045, 0.18), "dal_oak_planking")
        for sx in (-1.62, 1.62):
            b3.add_cyl((sx, 1.22, oz), (sx, 1.40, oz), 0.036, 0.030, "dal_bronze_fitting", n_seg=8)
    b3.add_cyl((0.0, 0.38, 1.15), (0.0, 9.40, 1.05), 0.145, 0.078, "dal_oak_planking", n_seg=14)
    for sx in (-1.64, 1.64):
        for sz in (-0.10, 2.25):
            b3.add_cyl((sx, 1.26, sz), (0.0, 8.15, 1.06), 0.018, 0.014, "dal_toll_amphora", sub_v=(0.54, 0.98), n_seg=6)

    # `Pivot_YardSail` at (0.0, 7.35, 1.12): 6.4 m Sprawl-oak cross-yard & billowing square-lug West-Rift sail!
    ys3 = RigidAcc(map_water_uv)
    ys3.add_cyl((-1.76, 0.0, 0.0), (1.76, 0.0, 0.0), 0.072, 0.072, "dal_oak_planking", n_seg=10)
    ys3.add_cyl((-1.72, -4.45, 0.18), (1.72, -4.45, 0.18), 0.055, 0.055, "dal_oak_planking", n_seg=10)
    nr_sl, nc_sl = 9, 11
    P_sl = np.zeros((nr_sl, nc_sl, 3), dtype=np.float64)
    for ri in range(nr_sl):
        sv = ri / float(nr_sl - 1)
        for ci in range(nc_sl):
            su = ci / float(nc_sl - 1)
            xw = -1.68 + 3.36 * su
            yw = -4.45 * sv
            zw = 0.18 * sv + 0.56 * math.sin(math.pi * sv) * math.sin(math.pi * (0.12 + 0.76 * su))
            P_sl[ri, ci] = np.array([xw, yw, zw])
    ys3.add_double_sided_sheet(P_sl, "dal_sail_canvas", thickness=0.016)

    # 6 `Pivot_Oar_0..5` sweeps keeping stowed beam neatly inside 3.60 m W (`x in [-1.80, +1.80]`) or angled fore-aft!
    oar_nodes: List[VNode] = []
    oar_coords = [
        ( 1.54, 1.36,  1.80), (-1.54, 1.36,  1.80),
        ( 1.58, 1.34,  0.35), (-1.58, 1.34,  0.35),
        ( 1.54, 1.35, -1.10), (-1.54, 1.35, -1.10),
    ]
    for oi, (ox, oy, oz) in enumerate(oar_coords):
        sgn = 1.0 if ox > 0 else -1.0
        om = RigidAcc(map_water_uv)
        # Steeply shipped/dipped lake-sweep geometry within 3.60 m total beam (`|x| <= 1.80 m`)!
        om.add_cyl((-sgn * 0.75, 0.28, 0.18), (sgn * 0.18, -0.92, -0.85), 0.032, 0.026, "dal_oak_planking", n_seg=8)
        om.add_box((sgn * 0.17, -0.86, -0.78), (0.018, 0.095, 0.34), "dal_fret_frieze", rot3=rot_x(0.75))
        oar_nodes.append(pivot_node(f"Pivot_Oar_{oi}", (ox, oy, oz), mesh=om.finalize()))

    # `Slot_Cargo_TollCrates`: Fret-banded oak toll crates + turquoise-necked terracotta amphora jars!
    tc3 = RigidAcc(map_water_uv)
    for cx, cz in ((-0.52, -0.35), (0.52, -0.35), (-0.48, 2.65), (0.48, 2.65)):
        tc3.add_box((cx, 0.66, cz), (0.34, 0.24, 0.42), "dal_oak_planking", bevel=0.06)
        tc3.add_box((cx, 0.66, cz), (0.35, 0.06, 0.43), "dal_fret_frieze", bevel=0.06)
    for ax, az in ((-0.38, -1.65), (0.0, -1.65), (0.38, -1.65)):
        tc3.add_tube([[ax, 0.42, az], [ax, 0.66, az], [ax, 0.88, az], [ax, 0.98, az]],
                     [[0.10, 0.10], [0.17, 0.17], [0.08, 0.08], [0.10, 0.10]], "dal_toll_amphora", sub_v=(0.02, 0.48), n_seg=10)

    vessels.append(VNode(
        "dalab_ledge_sail_barge",
        children=[
            VNode("HullBody", mesh=b3.finalize()),
            VNode("HullCollider-convcolonly", collider=make_collider_box((1.72, 0.95, 6.20), (0.0, 0.95, 0.0))),
            pivot_node("Pivot_YardSail", (0.0, 7.35, 1.12), mesh=ys3.finalize()),
            *oar_nodes,
            VNode("Slot_Cargo_TollCrates", mesh=tc3.finalize()),
        ],
    ))

    # --------------------------------------------------------------------------
    # 4. `kimr_tusker_hide_bull_boat` (2.35 m W x 2.55 m L x 0.88 m H)
    #    STRICT ZERO-METAL (`0.00` metalness) circular/sub-oval willow & mammoth-rib
    #    coracle stretched in stitched Twsgr pachyderm rawhide w/ kaolin/ochre terrace band!
    # --------------------------------------------------------------------------
    b4 = RigidAcc(map_water_uv)
    rx_b, rz_b, h_rim = 1.175, 1.275, 0.80  # 2*1.175 = 2.35 m W, 2*1.275 = 2.55 m L!
    n_lat_b, n_lon_b = 11, 28
    P_bo = np.zeros((n_lat_b, n_lon_b + 1, 3), dtype=np.float64)
    P_bi = np.zeros((n_lat_b, n_lon_b + 1, 3), dtype=np.float64)
    UV_bo = np.zeros((n_lat_b, n_lon_b + 1, 2), dtype=np.float64)
    UV_bi = np.zeros((n_lat_b, n_lon_b + 1, 2), dtype=np.float64)
    phis_b = np.linspace(0.0, TAU, n_lon_b + 1); phis_b[-1] = 0.0
    for ri in range(n_lat_b):
        u_r = ri / float(n_lat_b - 1)  # 0 (flat bottom center) -> 1 (gunwale rim)
        # Flat-bottomed bowl profile resting flush on y = 0.000 m!
        rad_f = math.sin(u_r * math.pi * 0.5) ** 0.78
        y_f = h_rim * (max(0.0, (u_r - 0.34) / 0.66) ** 1.45)
        is_band = u_r >= 0.62
        for ci, ph in enumerate(phis_b):
            sp, cp = math.sin(ph), math.cos(ph)
            P_bo[ri, ci] = np.array([rx_b * rad_f * sp, y_f, rz_b * rad_f * cp])
            P_bi[ri, ci] = np.array([(rx_b - 0.038) * rad_f * sp, y_f + 0.028 * (1.0 - u_r * 0.5), (rz_b - 0.038) * rad_f * cp])
            tl = "kimr_terrace_band" if is_band else "kimr_twsgr_rawhide"
            vv = (u_r - 0.62) / 0.38 if is_band else (u_r / 0.62)
            UV_bo[ri, ci] = map_water_uv(tl, (ci / float(n_lon_b) * 4.0) % 1.0, vv)
            UV_bi[ri, ci] = map_water_uv("kimr_twsgr_rawhide", (ci / float(n_lon_b) * 3.0) % 1.0, u_r)
    b4.add_grid(P_bo, UV_bo, closed_u=True, flip=False)
    b4.add_grid(P_bi, UV_bi, closed_u=True, flip=True)

    # Heavy sinew-lashed willow & rawhide gunwale hoop (`y = 0.80..0.88 m` -> exact 2.35 x 2.55 x 0.88 m!)
    hoop_pts = [[(rx_b - 0.052) * math.sin(a), 0.825, (rz_b - 0.052) * math.cos(a)] for a in phis_b]
    b4.add_tube(hoop_pts, [[0.052, 0.055]] * len(phis_b), "kimr_sinew_lashing", n_seg=8, cap_start=False, cap_end=False)

    # Interior exposed basket-grid of curved bleached mammoth ribs & peeled willow stringers + larch thwart!
    for rib_off in (-0.54, 0.0, 0.54):
        pts_x = [[-0.98, 0.78, rib_off], [-0.72, 0.14, rib_off], [0.0, 0.05, rib_off], [0.72, 0.14, rib_off], [0.98, 0.78, rib_off]]
        b4.add_tube(catmull_rom(pts_x, 11), [[0.028, 0.032]] * 11, "kimr_willow_rib", sub_v=(0.54, 0.98), n_seg=7)
        pts_z = [[rib_off, 0.78, -1.06], [rib_off, 0.14, -0.78], [rib_off, 0.05, 0.0], [rib_off, 0.14, 0.78], [rib_off, 0.78, 1.06]]
        b4.add_tube(catmull_rom(pts_z, 11), [[0.022, 0.024]] * 11, "kimr_willow_rib", sub_v=(0.02, 0.48), n_seg=7)
    b4.add_box((0.0, 0.62, -0.18), (0.96, 0.032, 0.15), "kimr_willow_rib", sub_v=(0.02, 0.48))

    # `Pivot_Paddle` at (0.72, 0.84, 0.38): Peeled larch & broad Aurochs-horn-bladed coracle paddle (0.00 metal!)
    pd4 = RigidAcc(map_water_uv)
    pd4.add_cyl((-0.42, 0.02, -0.58), (0.28, -0.36, 0.68), 0.024, 0.020, "kimr_willow_rib", sub_v=(0.02, 0.48), n_seg=8)
    pd4.add_box((0.22, -0.31, 0.56), (0.12, 0.016, 0.26), "kimr_horn_bundle", sub_v=(0.02, 0.44), rot3=rot_y(0.46) @ rot_x(0.42), bevel=0.22)

    # `Slot_Load_HirwBundle`: Sacred buckskin-wrapped *Hirw* hero-mask bundle (with miniature Aurochs horns!) + Mimbres bowl
    hb4 = RigidAcc(map_water_uv)
    hb4.add_ellipsoid((-0.22, 0.24, 0.28), (0.28, 0.19, 0.36), "kimr_horn_bundle", sub_v=(0.52, 0.98))
    hb4.add_box((-0.22, 0.25, 0.28), (0.29, 0.195, 0.045), "kimr_sinew_lashing")
    # Miniature Aurochs horns peeking out of the woman's sacred mask bundle!
    for s_h in (-1.0, 1.0):
        hb4.add_tube([[-0.22 + s_h * 0.10, 0.36, 0.54], [-0.22 + s_h * 0.22, 0.48, 0.62], [-0.22 + s_h * 0.16, 0.58, 0.66]],
                     [[0.028, 0.028], [0.020, 0.020], [0.008, 0.008]], "kimr_horn_bundle", sub_v=(0.02, 0.44), n_seg=7)
    # Coiled reed basket & Mimbres kaolin/ochre offering bowl
    hb4.add_cyl((0.32, 0.06, 0.22), (0.32, 0.36, 0.22), 0.19, 0.23, "kimr_terrace_band", n_seg=12)

    vessels.append(VNode(
        "kimr_tusker_hide_bull_boat",
        children=[
            VNode("HullBody", mesh=b4.finalize()),
            VNode("HullCollider-convcolonly", collider=make_collider_box((1.12, 0.42, 1.22), (0.0, 0.42, 0.0))),
            pivot_node("Pivot_Paddle", (0.72, 0.84, 0.38), mesh=pd4.finalize()),
            VNode("Slot_Load_HirwBundle", mesh=hb4.finalize()),
        ],
    ))

    def _water_row_anim(times: np.ndarray, dur: float):
        out: Dict[Tuple[str, str], List[np.ndarray]] = {
            ("liz_eleven_rib_reed_barge", "Pivot_SteeringSweep"): [],
            ("liz_fen_harpoon_skiff", "Pivot_PolePaddle"): [],
            ("dalab_ledge_sail_barge", "Pivot_YardSail"): [],
            ("kimr_tusker_hide_bull_boat", "Pivot_Paddle"): [],
        }
        for oi in range(6):
            out[("dalab_ledge_sail_barge", f"Pivot_Oar_{oi}")] = []
        for t in times:
            a = TAU * ((float(t) / dur) % 1.0)
            out[("liz_eleven_rib_reed_barge", "Pivot_SteeringSweep")].append(rot_y(0.24 * math.sin(a)) @ rot_x(0.10 * math.cos(a)))
            out[("liz_fen_harpoon_skiff", "Pivot_PolePaddle")].append(rot_x(0.32 * math.sin(a)) @ rot_y(0.16 * math.cos(a)))
            out[("dalab_ledge_sail_barge", "Pivot_YardSail")].append(rot_y(0.16 * math.sin(a)))
            out[("kimr_tusker_hide_bull_boat", "Pivot_Paddle")].append(rot_x(0.28 * math.sin(a)) @ rot_z(-0.18 * math.cos(a)))
            for oi in range(6):
                sgn = 1.0 if (oi % 2 == 0) else -1.0
                out[("dalab_ledge_sail_barge", f"Pivot_Oar_{oi}")].append(
                    rot_y(sgn * 0.32 * math.sin(a)) @ rot_z(sgn * 0.16 * math.cos(a))
                )
        return out

    def _water_idle_anim(times: np.ndarray, dur: float):
        out: Dict[Tuple[str, str], List[np.ndarray]] = {
            ("liz_eleven_rib_reed_barge", "Pivot_SteeringSweep"): [],
            ("liz_fen_harpoon_skiff", "Pivot_PolePaddle"): [],
            ("dalab_ledge_sail_barge", "Pivot_YardSail"): [],
            ("kimr_tusker_hide_bull_boat", "Pivot_Paddle"): [],
        }
        for oi in range(6):
            out[("dalab_ledge_sail_barge", f"Pivot_Oar_{oi}")] = []
        for t in times:
            a = TAU * ((float(t) / dur) % 1.0)
            out[("liz_eleven_rib_reed_barge", "Pivot_SteeringSweep")].append(rot_y(0.06 * math.sin(a)))
            out[("liz_fen_harpoon_skiff", "Pivot_PolePaddle")].append(rot_x(0.05 * math.sin(a)))
            out[("dalab_ledge_sail_barge", "Pivot_YardSail")].append(rot_y(0.07 * math.sin(a)))
            out[("kimr_tusker_hide_bull_boat", "Pivot_Paddle")].append(rot_z(0.05 * math.sin(a)))
            for oi in range(6):
                out[("dalab_ledge_sail_barge", f"Pivot_Oar_{oi}")].append(rot_z(0.04 * math.sin(a + oi * 0.4)))
        return out

    anims = [
        ("row_and_sail_loop", 3.20, 33, _water_row_anim),
        ("idle_swell_loop",   4.00, 33, _water_idle_anim),
    ]
    return vessels, anims


def export_watercraft_glb() -> None:
    print("=== Building Part 3B-1: Rift & Labyrinth Cultural Watercraft (4 Multi-Root Vessels) ===")
    alb_jpg, nrm_jpg, orm_jpg, orm_arr = build_watercraft_atlas()
    vessels, anims = build_4_watercraft()
    _export_rigid_glb(
        out_path=OUT_WATERCRAFT_GLB,
        generator="godot/tools/build_rift_labyrinth_fauna_and_vehicles.py#watercraft",
        scene_name="RiftAndLabyrinthWatercraft",
        mat_name="RiftLabyrinthWatercraftPBR",
        alb_jpg=alb_jpg, nrm_jpg=nrm_jpg, orm_jpg=orm_jpg, emi_jpg=None,
        vehicles=vessels, anim_defs=anims, max_mib=3.50,
        orm_arr=orm_arr, zero_metal_roots=("kimr_tusker_hide_bull_boat",),
    )


# ==============================================================================
# 5. PART 3B-2: 2 FELLGANG LAND VEHICLES (fellgang_sledges_and_vardos.glb)
# ==============================================================================

FELL_TILES: Dict[str, Tuple[float, float, float, float]] = {
    "vardo_harlequin":  (0.00, 0.00, 0.25, 0.3333),  # Crimson, teal & repochre diamond/scroll Traveller panels
    "vardo_oilcloth":   (0.25, 0.00, 0.50, 0.3333),  # Tarred slate-olive bow-top canvas tilt & stitched seams
    "vardo_wheel_gilt": (0.50, 0.00, 0.75, 0.3333),  # Top: crimson-and-gold spoked wood; Bot: brass window/trim
    "fg_ash_bellfir":   (0.75, 0.00, 1.00, 0.3333),  # Seasoned highland bell-fir & ash undercarriage timber
    "fg_tyre_tread":    (0.00, 0.3333, 0.25, 0.6667),  # Vulcanized truck-tyre chevron runner rubber
    "fg_sign_noskabs":  (0.25, 0.3333, 0.50, 0.6667),  # Sheared yellow/red highway sign daubed NO SKABS / HOLD FAST!
    "fg_peat_iron":     (0.50, 0.3333, 0.75, 0.6667),  # Forged bog-iron tyres, runner plates, stove-pipe & chains
    "fg_hemp_burlap":   (0.75, 0.3333, 1.00, 0.6667),  # Top: tarred Blakhed hemp rope; Bot: salt-sack burlap & peat moss
    "fg_glacier_ice":   (0.00, 0.6667, 0.25, 1.00),  # Translucent blue-white Chimes-Gorge cut glacier ice blocks
    "fg_kradz_enamel":  (0.25, 0.6667, 0.50, 1.00),  # Scratched white-enamel Kradz cavern waymap & turn-tallies
    "fg_kradz_cyan":    (0.50, 0.6667, 0.75, 1.00),  # Bioluminescent cybercyan Kradz glow-fungus lamp core!
    "fg_copper_tin":    (0.75, 0.6667, 1.00, 1.00),  # Pierced tin chimney cap & cold-planished Copper-Glacier kettle
}


def map_fell_uv(tile: str, u, v, sub_v=(0.0, 1.0)) -> np.ndarray:
    u0, v0, u1, v1 = FELL_TILES[tile]
    pu, pv = 0.009, 0.011
    au0, au1 = u0 + pu, u1 - pu
    av0, av1 = v0 + pv, v1 - pv
    sv0 = av0 + (av1 - av0) * sub_v[0]
    sv1 = av0 + (av1 - av0) * sub_v[1]
    uu = au0 + np.clip(u, 0.0, 1.0) * (au1 - au0)
    vv = sv0 + np.clip(v, 0.0, 1.0) * (sv1 - sv0)
    return np.stack([uu, vv], axis=-1)


def build_fellgang_vehicle_atlas() -> Tuple[bytes, bytes, bytes, bytes]:
    W, H = 1024, 768
    tw, th = 256, 256
    albedo = np.zeros((H, W, 3), dtype=np.float64)
    height = np.zeros((H, W), dtype=np.float64)
    rough = np.full((H, W), 0.60, dtype=np.float64)
    metal = np.zeros((H, W), dtype=np.float64)
    emiss = np.zeros((H, W, 3), dtype=np.float64)

    yy = np.linspace(0.0, 1.0, th)[:, None]
    xx = np.linspace(0.0, 1.0, tw)[None, :]

    def put(col: int, row: int, alb, hgt, rgh, met=None, emi=None):
        y0, x0 = row * th, col * tw
        albedo[y0:y0 + th, x0:x0 + tw] = np.clip(alb, 0.01, 0.99)
        height[y0:y0 + th, x0:x0 + tw] = hgt
        rough[y0:y0 + th, x0:x0 + tw] = np.clip(rgh, 0.04, 0.99)
        if met is not None:
            metal[y0:y0 + th, x0:x0 + tw] = np.clip(met, 0.0, 1.0)
        if emi is not None:
            emiss[y0:y0 + th, x0:x0 + tw] = np.clip(emi, 0.0, 1.0)

    f_wd = _fbm(th, tw, [(6, 48, 0.65), (16, 96, 0.35)], 8101)
    f_gn = _fbm(th, tw, [(14, 14, 0.55), (32, 32, 0.45)], 8102)
    grain = 0.5 + 0.5 * np.sin(yy * TAU * 10.0 + 2.8 * f_wd)
    weave = 0.5 + 0.25 * np.sin(xx * TAU * 34.0) + 0.25 * np.sin(yy * TAU * 34.0)

    # (0,0) vardo_harlequin: Painted Traveller bow-top crimson, teal & repochre harlequin diamond/scroll panels!
    im_vh = Image.new("RGB", (tw, th), (156, 28, 30))
    dvh = ImageDraw.Draw(im_vh)
    dvh.rectangle([8, 8, tw - 9, th - 9], outline=(222, 166, 38), width=5)
    dvh.rectangle([20, 20, tw - 21, th - 21], fill=(24, 108, 110), outline=(242, 232, 204), width=3)
    for rx_i in range(2):
        for ry_i in range(2):
            cx_d, cy_d = 78 + rx_i * 100, 78 + ry_i * 100
            dvh.polygon([(cx_d, cy_d - 42), (cx_d + 42, cy_d), (cx_d, cy_d + 42), (cx_d - 42, cy_d)],
                        fill=(216, 152, 32), outline=(244, 236, 210), width=3)
            dvh.polygon([(cx_d, cy_d - 24), (cx_d + 24, cy_d), (cx_d, cy_d + 24), (cx_d - 24, cy_d)],
                        fill=(156, 28, 30))
    vh_arr = (np.asarray(im_vh, dtype=np.float64) / 255.0) * (0.88 + 0.18 * f_wd[:, :, None])
    put(0, 0, vh_arr, 0.35 * f_wd, np.full((th, tw), 0.34))

    # (1,0) vardo_oilcloth: Tarred highland slate-olive bow-top canvas w/ stitched bow seams
    bseam = 1.0 - 0.26 * np.exp(-(((np.sin(xx * math.pi * 6.0)) / 0.05) ** 2))
    oil_c = np.array([0.24, 0.28, 0.26])[None, None, :] * (0.82 + 0.26 * f_gn[:, :, None]) * bseam[:, :, None]
    put(1, 0, oil_c, 0.50 * weave + 0.35 * (1.0 - bseam), 0.42 + 0.18 * f_gn)

    # (2,0) vardo_wheel_gilt: Top (0..0.54) painted crimson-and-repochre wheel timber; Bot (0.54..1.0) brass window/lamp trim
    w_brs = smoothstep(0.52, 0.56, yy)
    wh_wood = np.where(((xx * 6.0 % 1.0) < 0.22)[:, :, None], np.array([0.88, 0.66, 0.18])[None, None, :], np.array([0.62, 0.12, 0.13])[None, None, :])
    brs_c = np.array([0.86, 0.68, 0.24])[None, None, :] * (0.88 + 0.18 * f_gn[:, :, None])
    put(2, 0, wh_wood * (0.86 + 0.20 * grain[:, :, None]) * (1.0 - w_brs)[:, :, None] + brs_c * w_brs[:, :, None],
        0.35 * grain * (1.0 - w_brs) + 0.25 * f_gn * w_brs, 0.36 * (1.0 - w_brs) + 0.22 * w_brs, 0.90 * w_brs)

    # (3,0) fg_ash_bellfir: Tarred bell-fir & seasoned pale ash timber
    ash_c = np.array([0.48, 0.36, 0.22])[None, None, :] * (0.78 + 0.36 * grain[:, :, None])
    put(3, 0, ash_c, 0.50 * grain, np.full((th, tw), 0.56))

    # (0,1) fg_tyre_tread: Vulcanized truck-tyre heavy chevron tread rubber
    chev = 0.5 + 0.5 * np.cos(TAU * (yy * 12.0 + np.abs(xx - 0.5) * 6.0))
    tyr_c = np.array([0.11, 0.11, 0.12])[None, None, :] * (0.76 + 0.38 * chev[:, :, None])
    put(0, 1, tyr_c, 0.80 * chev + 0.20 * f_gn, np.full((th, tw), 0.84), np.full((th, tw), 0.02))

    # (1,1) fg_sign_noskabs: Bolted yellow/red Ancient highway sign daubed `NO SKABS` + Wildcat boast squares!
    im_ns = Image.new("RGB", (tw, th), (218, 160, 26))
    dns = ImageDraw.Draw(im_ns)
    for k_s in range(-4, 10):
        x0 = k_s * 36
        dns.polygon([(x0, 0), (x0 + 18, 0), (x0 - 10, 34), (x0 - 28, 34)], fill=(26, 24, 22))
    dns.rectangle([8, 42, tw - 9, 124], fill=(178, 34, 26), outline=(26, 24, 22), width=4)
    dns.text((18, 62), "NO SKABS", fill=(246, 240, 226), font=_get_mono_font(38))
    dns.text((22, 138), "HOLD FAST", fill=(26, 24, 22), font=_get_mono_font(32))
    for bi in range(5):
        bx = 20 + bi * 46
        if bi < 4:
            dns.rectangle([bx, 192, bx + 30, 222], fill=(244, 242, 234), outline=(26, 24, 22), width=3)
        else:
            dns.line([(bx, 192), (bx + 30, 222)], fill=(182, 32, 24), width=5)
            dns.line([(bx, 222), (bx + 30, 192)], fill=(182, 32, 24), width=5)
    ns_arr = np.asarray(im_ns, dtype=np.float64) / 255.0
    chip = (f_gn > 0.78).astype(np.float64) * 0.55
    ns_rgb = ns_arr * (1.0 - chip[:, :, None]) + np.array([0.34, 0.33, 0.32])[None, None, :] * chip[:, :, None]
    put(1, 1, ns_rgb, 0.35 * chip, 0.34 + 0.30 * chip, 0.16 + 0.68 * chip)

    # (2,1) fg_peat_iron: Forged dark bog-iron & rusted Guideway salvage steel plate
    rust = np.clip(0.25 + 0.45 * f_gn, 0.0, 0.85)
    irn_c = np.array([0.24, 0.25, 0.27])[None, None, :] * (1.0 - 0.45 * rust[:, :, None]) + np.array([0.44, 0.22, 0.12])[None, None, :] * (0.45 * rust[:, :, None])
    put(2, 1, irn_c, 0.45 * f_gn, 0.42 + 0.22 * rust, 0.86 - 0.30 * rust)

    # (3,1) fg_hemp_burlap: Top (0..0.48) tarred Blakhed hemp vote-rope; Bot (0.48..1.0) salt-sack burlap & dark peat-moss
    w_brl = smoothstep(0.46, 0.52, yy)
    braid = 0.5 + 0.5 * np.sin((xx * 10.0 + yy * 24.0) * TAU)
    hmp_c = np.array([0.56, 0.44, 0.28])[None, None, :] * (0.76 + 0.34 * braid[:, :, None])
    brl_c = np.array([0.48, 0.43, 0.33])[None, None, :] * (0.80 + 0.28 * weave[:, :, None])
    put(3, 1, hmp_c * (1.0 - w_brl)[:, :, None] + brl_c * w_brl[:, :, None],
        0.75 * braid * (1.0 - w_brl) + 0.55 * weave * w_brl, np.full((th, tw), 0.82))

    # (0,2) fg_glacier_ice: Cut translucent blue-white Chimes-Gorge glacier-ice blocks!
    ic_f = 0.5 + 0.5 * np.sin(xx * 20.0 + 3.0 * f_gn) * np.cos(yy * 20.0 - 2.5 * f_gn)
    ice_c = np.array([0.74, 0.90, 0.98])[None, None, :] * (0.84 + 0.20 * ic_f[:, :, None])
    put(0, 2, ice_c, 0.35 * ic_f, np.full((th, tw), 0.12), np.full((th, tw), 0.04))

    # (1,2) fg_kradz_enamel: Scratched white-enamel Kradz cavern waymap & shaft turn-tallies
    im_ke = Image.new("RGB", (tw, th), (228, 232, 230))
    dke = ImageDraw.Draw(im_ke)
    dke.rectangle([8, 8, tw - 9, th - 9], outline=(42, 46, 50), width=5)
    dke.line([(36, 196), (96, 128), (156, 142), (212, 64)], fill=(28, 34, 38), width=5)
    for ti in range(6):
        tx = 28 + ti * 24
        dke.line([(tx, 34), (tx - 4, 76)], fill=(28, 34, 38), width=4)
    dke.ellipse([186, 44, 226, 84], outline=(24, 148, 158), width=4)
    ke_arr = np.asarray(im_ke, dtype=np.float64) / 255.0
    put(1, 2, ke_arr * (0.90 + 0.12 * f_gn[:, :, None]), 0.25 * f_gn, np.full((th, tw), 0.28), np.full((th, tw), 0.15))

    # (2,2) fg_kradz_cyan: Cybercyan Kradz bioluminescent cave glow-fungus lamp core (emissive!)
    cy_p = 0.68 + 0.32 * f_gn
    cy_rgb = np.stack([0.20 * cy_p, 0.92 * cy_p, 0.98 * cy_p], axis=-1)
    put(2, 2, cy_rgb, 0.35 * f_gn, np.full((th, tw), 0.22), np.zeros((th, tw)), emi=cy_rgb * 0.65)

    # (3,2) fg_copper_tin: Top (0..0.52) galvanized tin stove-pipe; Bot (0.52..1.0) Copper-Glacier malachite kettle
    w_cp = smoothstep(0.50, 0.55, yy)
    tin_c = np.array([0.62, 0.64, 0.66])[None, None, :] * (0.84 + 0.24 * f_gn[:, :, None])
    cop_m = np.array([0.78, 0.44, 0.26])[None, None, :] * (0.86 + 0.22 * f_gn[:, :, None])
    put(3, 2, tin_c * (1.0 - w_cp)[:, :, None] + cop_m * w_cp[:, :, None],
        0.30 * f_gn, 0.34 * (1.0 - w_cp) + 0.28 * w_cp, np.full((th, tw), 0.88))

    nrm_rgb, orm_rgb = _height_to_normal_and_orm(height, rough, metal, strength=2.4)
    return _encode_jpg(albedo, 92), _encode_jpg(nrm_rgb, 91), _encode_jpg(orm_rgb, 91), _encode_jpg(emiss, 90)


def build_2_fellgang_vehicles() -> Tuple[List[VNode], List[Tuple[str, float, int, Callable]]]:
    vehicles: List[VNode] = []

    # --------------------------------------------------------------------------
    # 1. `fg_traveller_bowtop_vardo` (2.15 m W x 4.65 m L x 3.05 m H)
    #    Harlequin crimson/teal/repochre bow-top vardo, spoked Pivot_Wheel_FL/FR/RL/RR
    #    + Pivot_Axle_F + Slot_WinterTyreRunners + tin stove-pipe + HitchSocket + Slot_Variant_Kradz!
    # --------------------------------------------------------------------------
    b1 = RigidAcc(map_fell_uv)
    # Undercarriage bed, underslung pan-box locker & front driver's porch footboard (`z in [-2.12, +1.52]`, shafts to +2.53 -> 4.65 m L!)
    b1.add_box((0.0, 0.94, -0.35), (0.76, 0.08, 1.72), "fg_ash_bellfir", bevel=0.05)
    b1.add_box((0.0, 0.64, -1.55), (0.58, 0.22, 0.42), "vardo_harlequin", bevel=0.06)  # Rear underslung pan-box!
    b1.add_box((0.0, 0.88,  1.45), (0.68, 0.05, 0.24), "fg_ash_bellfir", bevel=0.05)   # Front driver's footboard!
    # Rear fixed iron axle-tree (`y = 0.68, z = -1.18`)
    b1.add_cyl((-0.98, 0.68, -1.18), (0.98, 0.68, -1.18), 0.048, 0.048, "fg_peat_iron", n_seg=10)

    # Ledge-flared harlequin-painted lower side-walls, carved porch brackets, Dutch front door & round rear window!
    for sx in (-0.82, 0.82):
        b1.add_sign_panel((sx, 1.32, -0.35), 3.32, 0.68, 0.06, "vardo_harlequin", rot3=rot_y((1.0 if sx > 0 else -1.0) * 0.5 * math.pi))
        # Carved front porch brackets under bow-top eave
        b1.add_tube([[sx * 0.92, 1.02, 1.38], [sx * 1.04, 1.72, 1.56], [sx * 0.96, 2.28, 1.52]],
                    [[0.032, 0.032], [0.042, 0.042], [0.032, 0.032]], "vardo_wheel_gilt", sub_v=(0.02, 0.50), n_seg=7)
    # Front bulkhead + harlequin Dutch door (`z = +1.34 m`) & rear bulkhead + round brass-framed window (`z = -2.04 m`)
    b1.add_sign_panel((0.0, 1.82, 1.34), 1.62, 1.62, 0.06, "vardo_harlequin")
    b1.add_box((0.0, 1.68, 1.38), (0.38, 0.72, 0.04), "vardo_wheel_gilt", sub_v=(0.56, 0.98), bevel=0.06)
    b1.add_sign_panel((0.0, 1.82, -2.04), 1.62, 1.62, 0.06, "vardo_harlequin", rot3=rot_y(math.pi))
    b1.add_cyl((0.0, 2.02, -2.08), (0.0, 2.02, -2.00), 0.28, 0.28, "vardo_wheel_gilt", sub_v=(0.56, 0.98), n_seg=16)

    # Iconic Arched Bow-Top Barrel Tilt (`y` crown = 2.84 m) + exterior ash bow-ribs!
    nr_bt, nc_bt = 11, 15
    P_bt = np.zeros((nr_bt, nc_bt, 3), dtype=np.float64)
    zs_bt = np.linspace(-2.12, 1.56, nr_bt)
    for ri, zb in enumerate(zs_bt):
        for ci, ang in enumerate(np.linspace(-1.46, 1.46, nc_bt)):
            P_bt[ri, ci] = np.array([0.96 * math.sin(ang), 1.86 + 0.98 * math.cos(ang), zb])
    b1.add_double_sided_sheet(P_bt, "vardo_oilcloth", thickness=0.020)
    for zb_r in np.linspace(-2.06, 1.50, 6):
        bow_pts = [[0.98 * math.sin(a), 1.87 + 0.99 * math.cos(a), zb_r] for a in np.linspace(-1.42, 1.42, 11)]
        b1.add_tube(bow_pts, [[0.022, 0.022]] * 11, "vardo_wheel_gilt", sub_v=(0.02, 0.50), n_seg=6)

    # Tin stove-pipe chimney & conical spark-cap rising to exact y = 3.05 m!
    b1.add_cyl((-0.52, 2.48, 0.62), (-0.52, 2.98, 0.62), 0.065, 0.062, "fg_copper_tin", sub_v=(0.02, 0.48), n_seg=12)
    b1.add_cyl((-0.52, 2.96, 0.62), (-0.52, 3.05, 0.62), 0.135, 0.015, "fg_copper_tin", sub_v=(0.02, 0.48), n_seg=12)

    # Front turntable `Pivot_Axle_F` at (0.0, 0.54, 0.96) carrying front axle, draught shafts, `HitchSocket`, and `Pivot_Wheel_FL/FR`!
    axf = RigidAcc(map_fell_uv)
    axf.add_cyl((-0.96, 0.0, 0.0), (0.96, 0.0, 0.0), 0.045, 0.045, "fg_peat_iron", n_seg=10)
    axf.add_cyl((0.0, 0.04, 0.0), (0.0, 0.34, 0.0), 0.14, 0.18, "fg_ash_bellfir", n_seg=10)
    # Twin curved vardo horse/mule shafts reaching z_world = 0.96 + 1.48 = +2.44 m (-2.21..+2.44 = exact 4.65 m L!)
    for sx in (-0.44, 0.44):
        axf.add_tube([[sx, 0.08, 0.08], [sx * 0.94, 0.30, 0.84], [sx * 0.80, 0.56, 1.48]],
                     [[0.048, 0.054], [0.042, 0.046], [0.034, 0.036]], "fg_ash_bellfir", n_seg=8)
        axf.add_cyl((sx * 0.80, 0.56, 1.40), (sx * 0.80, 0.56, 1.49), 0.038, 0.034, "vardo_wheel_gilt", sub_v=(0.56, 0.98), n_seg=8)

    w_fl, w_fr, w_rl, w_rr = RigidAcc(map_fell_uv), RigidAcc(map_fell_uv), RigidAcc(map_fell_uv), RigidAcc(map_fell_uv)
    w_fl.add_spoked_wheel(0.54, 0.085, 10, "vardo_wheel_gilt", wood_sub=(0.02, 0.50), rim_tile="fg_peat_iron")
    w_fr.add_spoked_wheel(0.54, 0.085, 10, "vardo_wheel_gilt", wood_sub=(0.02, 0.50), rim_tile="fg_peat_iron")
    # Rear wheels at x = +/-0.985 + half-hub 0.09 -> exact +/-1.075 m = 2.15 m W!
    w_rl.add_spoked_wheel(0.68, 0.095, 12, "vardo_wheel_gilt", wood_sub=(0.02, 0.50), rim_tile="fg_peat_iron")
    w_rr.add_spoked_wheel(0.68, 0.095, 12, "vardo_wheel_gilt", wood_sub=(0.02, 0.50), rim_tile="fg_peat_iron")

    # Detachable `Slot_WinterTyreRunners`: Upturned vulcanized truck-tyre & steel winter chock-runners flush on y = 0.000 m!
    wr1 = RigidAcc(map_fell_uv)
    for wx, wz, wrad in ((0.94, 0.96, 0.54), (-0.94, 0.96, 0.54), (0.985, -1.18, 0.68), (-0.985, -1.18, 0.68)):
        sk_pts = [[wx, 0.16, wz - 0.46], [wx, 0.024, wz - 0.24], [wx, 0.024, wz + 0.24], [wx, 0.19, wz + 0.48]]
        wr1.add_tube(sk_pts, [[0.068, 0.024]] * 4, "fg_tyre_tread", n_seg=8)
        wr1.add_box((wx, 0.055, wz), (0.074, 0.032, 0.26), "fg_peat_iron", bevel=0.08)

    # Detachable `Slot_Variant_Kradz`: Rope drums, lashed 3-pole shaft-tripod, enamel cavern waymap & cybercyan glow-lamp rack!
    kr1 = RigidAcc(map_fell_uv)
    # 2 Coiled tarred hemp shaft-abseil rope drums mounted on port side-rack
    for dz_d in (-0.95, -0.25):
        kr1.add_cyl((0.88, 1.02, dz_d - 0.18), (0.88, 1.02, dz_d + 0.18), 0.20, 0.20, "fg_hemp_burlap", sub_v=(0.02, 0.44), n_seg=12)
        kr1.add_cyl((0.88, 1.02, dz_d - 0.21), (0.88, 1.02, dz_d + 0.21), 0.08, 0.08, "fg_peat_iron", n_seg=8)
    # Lashed 3-pole Kradz vent-shaft tripod along starboard roof-eave + scratched white-enamel cavern waymap!
    for dy_p, dz_p in ((2.32, 0.0), (2.42, 0.04), (2.36, -0.04)):
        kr1.add_cyl((-0.86, dy_p, -1.85), (-0.86, dy_p, 1.35), 0.032, 0.028, "fg_ash_bellfir", n_seg=8)
    kr1.add_sign_panel((-0.86, 1.36, -0.35), 0.72, 0.54, 0.03, "fg_kradz_enamel", rot3=rot_y(-0.5 * math.pi))
    # Iron bracket + 3 pierced-tin cybercyan glow-fungus cage-lanterns!
    for lx, lz in ((0.72, 1.44), (-0.72, 1.44), (0.0, -2.14)):
        kr1.add_cyl((lx, 1.88, lz), (lx, 2.14, lz), 0.068, 0.068, "fg_kradz_cyan", n_seg=10)
        kr1.add_cyl((lx, 2.13, lz), (lx, 2.21, lz), 0.095, 0.025, "fg_copper_tin", sub_v=(0.02, 0.48), n_seg=10)

    vehicles.append(VNode(
        "fg_traveller_bowtop_vardo",
        children=[
            VNode("VardoBody", mesh=b1.finalize()),
            VNode("ChassisCollider-convcolonly", collider=make_collider_box((0.98, 1.42, 1.95), (0.0, 1.42, -0.30))),
            pivot_node("Pivot_Axle_F", (0.0, 0.54, 0.96), mesh=axf.finalize(), children=[
                pivot_node("Pivot_Wheel_FL", ( 0.94, 0.0, 0.0), mesh=w_fl.finalize()),
                pivot_node("Pivot_Wheel_FR", (-0.94, 0.0, 0.0), mesh=w_fr.finalize()),
                VNode("HitchSocket", translation=(0.0, 0.56, 1.57), extras={"hitch_socket": True, "vehicle": "fg_traveller_bowtop_vardo"}),
            ]),
            pivot_node("Pivot_Wheel_RL", ( 0.985, 0.68, -1.18), mesh=w_rl.finalize()),
            pivot_node("Pivot_Wheel_RR", (-0.985, 0.68, -1.18), mesh=w_rr.finalize()),
            VNode("Slot_WinterTyreRunners", mesh=wr1.finalize()),
            VNode("Slot_Variant_Kradz", mesh=kr1.finalize()),
        ],
    ))

    # --------------------------------------------------------------------------
    # 2. `fg_tyre_runner_ice_sledge` (1.35 m W x 3.20 m L x 1.15 m H)
    #    Chimes-Gorge glacier-ice cargo sledge on upturned vulcanized truck-tyre
    #    & steel-plate runners, bolted yellow/red highway-sign sideboards (`NO SKABS`),
    #    HitchSocket, Slot_Cargo_IceBlocks, Slot_Cargo_SaltSacks!
    # --------------------------------------------------------------------------
    b2 = RigidAcc(map_fell_uv)
    # Twin upturned vulcanized truck-tyre & steel-plate runners (`x = +/-0.54 m`, sole flush at y = 0.000 m, `z in [-1.52, +1.68]` = 3.20 m L!)
    for sx in (-0.54, 0.54):
        run_pts = [
            [sx, 0.24, -1.50], [sx, 0.045, -1.18], [sx, 0.045, 0.98], [sx, 0.34, 1.44], [sx, 0.52, 1.56],
        ]
        b2.add_tube(catmull_rom(run_pts, 13), [[0.095, 0.045]] * 13, "fg_tyre_tread", n_seg=8)
        # Riveted salvage-steel inner runner cheek-plates & forged bog-iron stanchions
        b2.add_box((sx, 0.14, -0.10), (0.032, 0.075, 1.12), "fg_peat_iron")
        for sz_st in (-0.98, -0.10, 0.78):
            b2.add_cyl((sx, 0.08, sz_st), (sx, 0.42, sz_st), 0.036, 0.032, "fg_peat_iron", n_seg=8)

    # Heavy tarred bell-fir cross-bunks & slatted sledge bed (`x in [-0.675, +0.675]` = exact 1.35 m W!)
    for bz in (-1.02, -0.38, 0.26, 0.88):
        b2.add_box((0.0, 0.40, bz), (0.675, 0.042, 0.095), "fg_ash_bellfir", bevel=0.06)
    for lx in np.linspace(-0.52, 0.52, 5):
        b2.add_box((float(lx), 0.46, -0.10), (0.065, 0.022, 1.24), "fg_ash_bellfir")

    # Bolted yellow/red highway-sign sideboards stencilled `NO SKABS` / `HOLD FAST` (stanchions flanking sign cleanly!)
    for sx in (-0.635, 0.635):
        b2.add_sign_panel((sx, 0.74, -0.10), 2.38, 0.52, 0.032, "fg_sign_noskabs", rot3=rot_y((1.0 if sx > 0 else -1.0) * 0.5 * math.pi))
        for pz in (-1.22, 1.02):
            b2.add_cyl((sx * 1.02, 0.44, pz), (sx * 1.02, 1.02, pz), 0.026, 0.024, "fg_peat_iron", n_seg=6)
    b2.add_sign_panel((0.0, 0.72, -1.28), 1.24, 0.48, 0.032, "fg_sign_noskabs", rot3=rot_y(math.pi))

    # Forward forged bog-iron & ash A-frame haul yoke reaching z = +1.64 m (`HitchSocket`!)
    for sx in (-0.52, 0.52):
        b2.add_cyl((sx, 0.48, 1.46), (0.0, 0.56, 1.62), 0.028, 0.024, "fg_peat_iron", n_seg=8)
    b2.add_cyl((0.0, 0.56, 1.58), (0.0, 0.56, 1.64), 0.052, 0.052, "fg_peat_iron", n_seg=10)

    # `Pivot_BrakeClaw` at (0.0, 0.42, -1.32): Rear Stairman's forged iron glacier-brake drag-claw & lever reaching y = 1.15 m!
    brk2 = RigidAcc(map_fell_uv)
    brk2.add_cyl((0.46, 0.0, 0.0), (0.48, 0.69, 0.14), 0.022, 0.018, "fg_peat_iron", n_seg=8)
    for cx_b in (-0.36, 0.36):
        brk2.add_tube([[cx_b, 0.0, 0.0], [cx_b, -0.26, -0.16]], [[0.028, 0.028], [0.012, 0.012]], "fg_peat_iron", n_seg=6)

    # `Slot_Cargo_IceBlocks`: Translucent blue-white Chimes-Gorge glacier-ice blocks bedded in peat-moss & tarred vote-rope!
    ic2 = RigidAcc(map_fell_uv)
    ic2.add_box((0.0, 0.54, 0.38), (0.54, 0.06, 0.62), "fg_hemp_burlap", sub_v=(0.52, 0.98), bevel=0.14)
    for ix, iz, ih in ((-0.26, 0.62, 0.22), (0.26, 0.62, 0.24), (-0.25, 0.12, 0.23), (0.25, 0.12, 0.21), (0.0, 0.38, 0.30)):
        ic2.add_box((ix, 0.58 + ih, iz), (0.22, ih, 0.22), "fg_glacier_ice", bevel=0.06)
    for rz_i in (0.14, 0.60):
        ic2.add_box((0.0, 0.80, rz_i), (0.56, 0.30, 0.028), "fg_hemp_burlap", sub_v=(0.02, 0.44))

    # `Slot_Cargo_SaltSacks`: Bulging corded highland salt sacks strapped aft
    ss2 = RigidAcc(map_fell_uv)
    for sx in (-0.28, 0.28):
        ss2.add_ellipsoid((sx, 0.70, -0.78), (0.26, 0.22, 0.32), "fg_hemp_burlap", sub_v=(0.52, 0.98))
    ss2.add_ellipsoid((0.0, 0.94, -0.78), (0.28, 0.19, 0.30), "fg_hemp_burlap", sub_v=(0.52, 0.98))
    ss2.add_box((0.0, 0.82, -0.78), (0.54, 0.28, 0.028), "fg_hemp_burlap", sub_v=(0.02, 0.44))

    vehicles.append(VNode(
        "fg_tyre_runner_ice_sledge",
        children=[
            VNode("SledgeBody", mesh=b2.finalize()),
            VNode("ChassisCollider-convcolonly", collider=make_collider_box((0.65, 0.52, 1.50), (0.0, 0.52, 0.0))),
            pivot_node("Pivot_BrakeClaw", (0.0, 0.42, -1.32), mesh=brk2.finalize()),
            VNode("HitchSocket", translation=(0.0, 0.56, 1.68), extras={"hitch_socket": True, "vehicle": "fg_tyre_runner_ice_sledge"}),
            VNode("Slot_Cargo_IceBlocks", mesh=ic2.finalize()),
            VNode("Slot_Cargo_SaltSacks", mesh=ss2.finalize()),
        ],
    ))

    def _fell_roll_anim(times: np.ndarray, dur: float):
        out: Dict[Tuple[str, str], List[np.ndarray]] = {
            ("fg_traveller_bowtop_vardo", "Pivot_Axle_F"): [],
            ("fg_traveller_bowtop_vardo", "Pivot_Wheel_FL"): [],
            ("fg_traveller_bowtop_vardo", "Pivot_Wheel_FR"): [],
            ("fg_traveller_bowtop_vardo", "Pivot_Wheel_RL"): [],
            ("fg_traveller_bowtop_vardo", "Pivot_Wheel_RR"): [],
            ("fg_tyre_runner_ice_sledge", "Pivot_BrakeClaw"): [],
        }
        for t in times:
            u = float(t) / dur
            ang_spin = TAU * u
            out[("fg_traveller_bowtop_vardo", "Pivot_Axle_F")].append(rot_y(0.08 * math.sin(ang_spin)))
            for wnm in ("Pivot_Wheel_FL", "Pivot_Wheel_FR", "Pivot_Wheel_RL", "Pivot_Wheel_RR"):
                out[("fg_traveller_bowtop_vardo", wnm)].append(rot_x(ang_spin))
            out[("fg_tyre_runner_ice_sledge", "Pivot_BrakeClaw")].append(rot_x(0.18 * (0.5 + 0.5 * math.sin(ang_spin))))
        return out

    def _fell_steer_anim(times: np.ndarray, dur: float):
        out: Dict[Tuple[str, str], List[np.ndarray]] = {
            ("fg_traveller_bowtop_vardo", "Pivot_Axle_F"): [],
            ("fg_tyre_runner_ice_sledge", "Pivot_BrakeClaw"): [],
        }
        for t in times:
            a = TAU * ((float(t) / dur) % 1.0)
            out[("fg_traveller_bowtop_vardo", "Pivot_Axle_F")].append(rot_y(0.32 * math.sin(a)))
            out[("fg_tyre_runner_ice_sledge", "Pivot_BrakeClaw")].append(rot_x(0.34 * max(0.0, math.sin(a))))
        return out

    anims = [
        ("roll_road_loop",   2.40, 25, _fell_roll_anim),
        ("steer_turn_cycle", 3.20, 29, _fell_steer_anim),
    ]
    return vehicles, anims


def export_fellgang_vehicles_glb() -> None:
    print("=== Building Part 3B-2: Fellgang Sledges & Traveller Vardos (2 Multi-Root Vehicles) ===")
    alb_jpg, nrm_jpg, orm_jpg, emi_jpg = build_fellgang_vehicle_atlas()
    vehicles, anims = build_2_fellgang_vehicles()
    _export_rigid_glb(
        out_path=OUT_FELLGANG_GLB,
        generator="godot/tools/build_rift_labyrinth_fauna_and_vehicles.py#fellgang",
        scene_name="FellgangSledgesAndVardos",
        mat_name="FellgangVehiclesPBR",
        alb_jpg=alb_jpg, nrm_jpg=nrm_jpg, orm_jpg=orm_jpg, emi_jpg=emi_jpg,
        vehicles=vehicles, anim_defs=anims, max_mib=2.50,
    )


def main() -> None:
    export_rift_labyrinth_fauna_glb()
    export_watercraft_glb()
    export_fellgang_vehicles_glb()
    print("=== ALL TIER 3 FAUNA & VEHICLE GLBS GENERATED SUCCESSFULLY ===")


if __name__ == "__main__":
    main()
