#!/usr/bin/env python3
"""Cluster 3 Rigged War-Mounts & Regional Fauna Builder (`godot/tools/build_cluster3_beast_rider_mounts.py`).

Generates:
  1. `godot/data/vehicles/beast_riders_mounts_rigged.glb` — ALL 13 Canon Beast Rider Clan War-Mounts & Pack Beasts:
       1. `br_quetzalcoatlus`         (7.50 x 5.60 m azhdarchid sky-crest war-mount)
       2. `br_wingclaw_archaeopteryx` (7.50 x 3.70 m feathered wing-claw flyer)
       3. `br_nightwing_bat`          (2.60 x 2.20 m giant echolocating cave-bat)
       4. `br_giant_dragonfly`        (6.90 x 1.90 m iridescent 4-wing skimmer w/ articulated wing-root pivots)
       5. `br_giant_spider`           (6.60 x 3.70 m 8-legged canopy silk-spinner)
       6. `br_ridge_raptor`           (4.10 x 2.00 m sickle-clawed dromaeosaur)
       7. `br_arena_tiger`            (4.80 x 1.70 m hyperjungle sabercat)
       8. `br_threehorn_tricorn`      (4.50 x 2.40 m ceratopsian shield-charger)
       9. `br_hardshell_glyptodont`   (3.50 x 1.60 m spiked-tail Doedicurus war glyptodont)
      10. `br_jungle_mammoth`         (6.00 x 4.00 m 1-trunk Columbian forest mammoth)
      11. `br_staghorn_beetle`        (2.60 x 1.50 m mandibled carapace beetle w/ articulated elytra + hindwings)
      12. `br_draught_millipede`      (7.30 x 1.10 m 13-ring undulating Longcrawler caravan & capstan beast)
      13. `br_loyalist_land_crab`     (2.80 x 1.60 m 13th Loyalist Tribe armored war-crab)

  2. `godot/data/vehicles/korona_painted_fauna_rigged.glb` — 3 Korona & Painted Highlands Rigged Fauna (STRICT 0.00 metal):
       1. `kor_silk_colony_spider`    (1.40 m Arachneapolita social gossamer weaver)
       2. `kor_tepui_toad_steed`      (2.20 m inner-lake Toad-Men amphibian mount w/ Socket_Rider & Slot_Tack_ReedGuideSaddle)
       3. `pm_cliff_pronghorn`        (1.90 m Painted Highlands canyon antelope)

  3. `godot/data/vehicles/cluster3_fauna_spawner_specs.json` — Ready-to-merge `FAUNA_SPECS` & `CORRIDOR_PRESETS`
     dictionaries for `godot/krator/caravan_spawner.gd`.

Hard Invariants Enforced:
  - 1.0 unit = 1.00 m, +Y Up, +Z Forward, exact grounded `min_y = 0.0000 m` across all 16 species.
  - 8,000 - 14,000 triangles on every Beast Rider war-mount; continuous multi-bone `Skeleton3D` skinning
    (`WEIGHTS_0` sum = 1.0, finite invertible `inverseBindMatrices`) + alpha-veined `MASK` membrane/insect wings.
  - 100% 1K PBR (`baseColorTexture` + OpenGL `normalTexture` + `metallicRoughnessTexture`), `TEXCOORD_0` + Lengyel `TANGENT`.
  - `Socket_Rider` and `HitchSocket` exported as `BoneAttachment3D` (`Node3D`) via child anchor markers so names never
    collide or gain numeric suffixes in multi-species `.glb` packs.
"""

from __future__ import annotations

import io
import json
import math
import os
import struct
from pathlib import Path
from typing import Callable, Dict, List, Optional, Tuple

import numpy as np
from PIL import Image, ImageDraw

REPO_ROOT = Path(__file__).resolve().parents[2]
MAT_LIB_DIR = REPO_ROOT / "core" / "materials" / "library"
MAT_PAT_DIR = REPO_ROOT / "core" / "materials" / "patterns"

OUT_BR_GLB = REPO_ROOT / "godot" / "data" / "vehicles" / "beast_riders_mounts_rigged.glb"
OUT_KP_GLB = REPO_ROOT / "godot" / "data" / "vehicles" / "korona_painted_fauna_rigged.glb"
OUT_SPECS_JSON = REPO_ROOT / "godot" / "data" / "vehicles" / "cluster3_fauna_spawner_specs.json"

TAU = 2.0 * math.pi


# ==============================================================================
# 1. Math, Quaternions, Lengyel Tangents & Binary glTF 2.0 Writer
# ==============================================================================

def normalize(v) -> np.ndarray:
    arr = np.asarray(v, dtype=np.float64)
    n = float(np.linalg.norm(arr))
    return arr / n if n > 1e-12 else arr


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
    if m == 0:
        return np.repeat(pts[:1], n_samples, axis=0)
    if m == 1:
        ts = np.linspace(0.0, 1.0, n_samples)[:, None]
        return pts[0:1] * (1.0 - ts) + pts[1:2] * ts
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


def compute_vertex_normals(P: np.ndarray, TRI: np.ndarray) -> np.ndarray:
    tris = TRI.reshape(-1, 3)
    p64 = P.astype(np.float64)
    i0, i1, i2 = tris[:, 0], tris[:, 1], tris[:, 2]
    fn = np.cross(p64[i1] - p64[i0], p64[i2] - p64[i0])
    vn = np.zeros_like(p64)
    np.add.at(vn, i0, fn)
    np.add.at(vn, i1, fn)
    np.add.at(vn, i2, fn)
    nlen = np.linalg.norm(vn, axis=-1, keepdims=True)
    vn = np.where(nlen > 1e-10, vn / np.maximum(nlen, 1e-10), np.array([0.0, 1.0, 0.0]))
    return vn.astype(np.float32)


def compute_lengyel_tangents(P: np.ndarray, N: np.ndarray, UV: np.ndarray, TRI: np.ndarray) -> np.ndarray:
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
        v: Dict = {"buffer": 0, "byteOffset": self.size, "byteLength": len(data)}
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
        a: Dict = {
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
# 2. 1K PBR Texture Synthesis & Verified Library Sampling
# ==============================================================================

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
    for root in (MAT_LIB_DIR, MAT_PAT_DIR):
        d = root / rel_dir
        if d.is_dir():
            for fn in ("albedo.jpg", "albedo.png", "color.jpg", "color.png", "basecolor.jpg", "basecolor.png"):
                fp = d / fn
                if fp.is_file() and fp.stat().st_size > 1024:
                    with Image.open(fp) as im:
                        return np.asarray(im.convert("RGB").resize((tw, th), Image.Resampling.LANCZOS), dtype=np.float64) / 255.0
    return None


def _load_lib_rgba(rel_dir: str, tw: int, th: int) -> Optional[np.ndarray]:
    d = MAT_LIB_DIR / rel_dir
    if d.is_dir():
        for fn in ("albedo.png", "color.png", "basecolor.png"):
            fp = d / fn
            if fp.is_file() and fp.stat().st_size > 1024:
                with Image.open(fp) as im:
                    return np.asarray(im.convert("RGBA").resize((tw, th), Image.Resampling.LANCZOS), dtype=np.float64) / 255.0
    return None


def _encode_jpg(arr: np.ndarray, quality: int = 92) -> bytes:
    im = Image.fromarray(np.round(np.clip(arr, 0.0, 1.0) * 255.0).astype(np.uint8), mode="RGB")
    buf = io.BytesIO()
    im.save(buf, format="JPEG", quality=quality, subsampling=1, optimize=True)
    return buf.getvalue()


def _encode_png_rgba(arr_rgba: np.ndarray) -> bytes:
    im = Image.fromarray(np.round(np.clip(arr_rgba, 0.0, 1.0) * 255.0).astype(np.uint8), mode="RGBA")
    buf = io.BytesIO()
    im.save(buf, format="PNG", optimize=True)
    return buf.getvalue()


def _height_to_normal_and_orm(height: np.ndarray, rough: np.ndarray, metal: np.ndarray,
                              ao: Optional[np.ndarray] = None, strength: float = 2.6):
    dh_dx = np.roll(height, -1, axis=1) - np.roll(height, 1, axis=1)
    dh_dy = np.roll(height, -1, axis=0) - np.roll(height, 1, axis=0)
    nx, ny = -dh_dx * strength, -dh_dy * strength
    nz = np.ones_like(nx)
    nlen = np.sqrt(nx * nx + ny * ny + nz * nz)
    nrm_rgb = np.stack([(nx / nlen) * 0.5 + 0.5, (ny / nlen) * 0.5 + 0.5, (nz / nlen) * 0.5 + 0.5], axis=-1)
    ao_ch = np.ones_like(rough) if ao is None else np.clip(ao, 0.25, 1.0)
    orm_rgb = np.stack([ao_ch, np.clip(rough, 0.04, 1.0), np.clip(metal, 0.0, 1.0)], axis=-1)
    return nrm_rgb, orm_rgb


# --- Pack 1A: Beast Riders Opaque 4x4 1K PBR Atlas ---
BR_TILES: Dict[str, Tuple[float, float, float, float]] = {
    # Row 0: Flyers & Insects
    "quetzal_fuzz_crest": (0.00, 0.00, 0.25, 0.25),  # Top: sandy-ochre pycnofiber & cream belly; Bot: vermilion crest & horn beak
    "archae_plumage":     (0.25, 0.00, 0.50, 0.25),  # Top: deep cobalt-indigo plumage; Bot: fiery rust-terracotta feathers & scales
    "bat_pelage":         (0.50, 0.00, 0.75, 0.25),  # Top: charcoal-umber megabat velvet fur; Bot: sepia nose-leaf & ear skin
    "dragonfly_chitin":   (0.75, 0.00, 1.00, 0.25),  # Top: iridescent teal/sapphire chitin rings; Bot: faceted compound eye & legs
    # Row 1: Arachnid, Raptor, Sabercat & Ceratopsian
    "spider_chitin":      (0.00, 0.25, 0.25, 0.50),  # Top: obsidian chitin + crimson dorsal stripe; Bot: gold chevrons & red knee
    "raptor_feathers":    (0.25, 0.25, 0.50, 0.50),  # Top: barred moss-green plumage + buff belly; Bot: amber crest & scaled shank
    "tiger_stripes":      (0.50, 0.25, 0.75, 0.50),  # Top: burnt-orange hyperjungle tiger pelt w/ black stripes; Bot: white ruff
    "threehorn_hide":     (0.75, 0.25, 1.00, 0.50),  # Top: olive-slate ceratopsian scutes; Bot: crimson-ochre eye-spot frill
    # Row 2: Glyptodont, Jungle Mammoth, Staghorn, Millipede & Land Crab
    "glypto_rosettes":    (0.00, 0.50, 0.25, 0.75),  # Top: ochre/umber hexagonal rosette carapace; Bot: grey belly & tail club
    "mammoth_jungle":     (0.25, 0.50, 0.50, 0.75),  # Top: creased grey-brown pachyderm hide; Bot: russet hair locks & Schreger ivory
    "staghorn_crab":      (0.50, 0.50, 0.75, 0.75),  # Top: moss-emerald/gold staghorn shell; Bot: terracotta-bronze land-crab shell
    "millipede_rings":    (0.75, 0.50, 1.00, 0.75),  # Top: mahogany tergite + ochre collar; Bot: rust-crimson mandible & legs
    # Row 3: Beast Rider Cultural Tack, Silk, Ironwood, Glow-Fungus & Eyes
    "br_ironwood_cane":   (0.00, 0.75, 0.25, 1.00),  # Top: carved dark ironwood saddle/cage bars; Bot: plaited rattan/cane howdah
    "br_leather_claw":    (0.25, 0.75, 0.50, 1.00),  # Top: oiled rawhide w/ Green Three-Claw slash; Bot: Loyalist crimson lacquer
    "br_gossamer_glow":   (0.50, 0.75, 0.75, 1.00),  # Top: Golden-Cable woven spider-silk cloth; Bot: bioluminescent glow-fungus & horn
    "br_hdw_eyes":        (0.75, 0.75, 1.00, 1.00),  # Top: cold-forged Girder bronze/scrap rings; Bot: glossy amber/gold predator eye
}

# --- Pack 1B: Beast Riders Alpha-Veined Wing Membrane 2x2 1K RGBA PBR Atlas ---
BR_WING_TILES: Dict[str, Tuple[float, float, float, float]] = {
    "quetzal_patagium":   (0.00, 0.00, 0.50, 0.50),  # Warm tan/russet vascularized pterosaur patagium w/ scalloped trailing edge
    "bat_patagium":       (0.50, 0.00, 1.00, 0.50),  # Dark smoky-sepia elastic bat membrane w/ branching elastin & blood vessels
    "archae_flight_vane": (0.00, 0.50, 0.50, 1.00),  # Layered cobalt & rust barbed flight-feather vanes w/ crisp feathered alpha edge
    "insect_vein_wing":   (0.50, 0.50, 1.00, 1.00),  # Hyaline iridescent dragonfly/beetle wing w/ polygonal chitin veins & pterostigma
}

# --- Pack 2: Korona & Painted Highlands Zero-Metal 2x4 -> 4x4 1K PBR Atlas ---
KP_TILES: Dict[str, Tuple[float, float, float, float]] = {
    "kor_spider_amber":   (0.00, 0.00, 0.50, 0.25),  # Honey-amber prosoma + gilded Arachneapolita Hām-banded abdomen (0 metal)
    "kor_spider_legs":    (0.50, 0.00, 1.00, 0.25),  # Translucent amber-and-sepia banded spider legs + white gossamer silk (0 metal)
    "kor_toad_warty":     (0.00, 0.25, 0.50, 0.50),  # Glistening mossy-jade & ochre warty amphibian skin + parotoid mottle (0 metal)
    "kor_toad_belly_sac": (0.50, 0.25, 1.00, 0.50),  # Cream-spotted batrachian belly, vocal throat-sac & webbed toes (0 metal)
    "kor_reed_tack":      (0.00, 0.50, 0.50, 0.75),  # Plaited reed-mat saddle, cointree wood & wild-silk cordage (STRICT 0.00 metal)
    "kor_chitin_glow":    (0.50, 0.50, 1.00, 0.75),  # Obsidian/pitcher-chitin toggles + bioluminescent lacefan gourd (0.00 metal)
    "pm_pronghorn_coat":  (0.00, 0.75, 0.50, 1.00),  # Rich canyon tan-ochre coat + crisp white throat bars & white rump flash (0 metal)
    "pm_horn_eye":        (0.50, 0.75, 1.00, 1.00),  # Left: black keratin pronghorn & hooves; Right: golden horizontal toad/antelope eye
}


def make_uv_mapper(tile_dict: Dict[str, Tuple[float, float, float, float]], pad: float = 0.008) -> Callable:
    def _map(tile: str, u, v, sub_v=(0.0, 1.0)) -> np.ndarray:
        u0, v0, u1, v1 = tile_dict[tile]
        au0, au1 = u0 + pad, u1 - pad
        av0, av1 = v0 + pad, v1 - pad
        sv0 = av0 + (av1 - av0) * sub_v[0]
        sv1 = av0 + (av1 - av0) * sub_v[1]
        uu = au0 + np.clip(u, 0.0, 1.0) * (au1 - au0)
        vv = sv0 + np.clip(v, 0.0, 1.0) * (sv1 - sv0)
        return np.stack([uu, vv], axis=-1)
    return _map


map_br_uv = make_uv_mapper(BR_TILES, pad=0.008)
map_br_wing_uv = make_uv_mapper(BR_WING_TILES, pad=0.006)
map_kp_uv = make_uv_mapper(KP_TILES, pad=0.008)


def build_br_opaque_atlas() -> Tuple[bytes, bytes, bytes]:
    S = 1024
    tw = th = 256
    albedo = np.zeros((S, S, 3), dtype=np.float64)
    height = np.zeros((S, S), dtype=np.float64)
    rough = np.full((S, S), 0.72, dtype=np.float64)
    metal = np.zeros((S, S), dtype=np.float64)
    ao = np.ones((S, S), dtype=np.float64)

    yy = np.broadcast_to(np.linspace(0.0, 1.0, th)[:, None], (th, tw))
    xx = np.broadcast_to(np.linspace(0.0, 1.0, tw)[None, :], (th, tw))

    def put(col: int, row: int, alb, hgt, rgh, met=None, occ=None):
        y0, x0 = row * th, col * tw
        albedo[y0:y0 + th, x0:x0 + tw] = np.clip(alb, 0.01, 0.99)
        height[y0:y0 + th, x0:x0 + tw] = hgt
        rough[y0:y0 + th, x0:x0 + tw] = np.clip(rgh, 0.04, 0.99)
        if met is not None:
            metal[y0:y0 + th, x0:x0 + tw] = np.clip(met, 0.0, 1.0)
        if occ is not None:
            ao[y0:y0 + th, x0:x0 + tw] = np.clip(occ, 0.25, 1.0)

    f_fur = _fbm(th, tw, [(12, 44, 0.55), (28, 88, 0.35), (6, 12, 0.25)], 8101)
    f_gen = _fbm(th, tw, [(14, 14, 0.55), (34, 34, 0.45)], 8102)
    strands = 0.5 + 0.5 * np.sin(xx * TAU * 22.0 + 2.4 * f_fur)
    barbs = 0.5 + 0.5 * np.sin((xx * 26.0 + np.abs(yy - 0.5) * 18.0) * math.pi + 1.4 * f_gen)
    scales = 0.5 + 0.5 * np.cos(xx * TAU * 22.0) * np.cos(yy * TAU * 22.0)
    weave = 0.5 + 0.25 * np.sin(xx * TAU * 38.0) + 0.25 * np.sin(yy * TAU * 38.0)

    lib_ptero = _load_lib_rgb("hide.fuzz.pterosaur", tw, th)
    lib_arch = _load_lib_rgb("feather.plumage", tw, th)
    lib_bat = _load_lib_rgb("fur.bat", tw, th)
    lib_spid = _load_lib_rgb("chitin.spider", tw, th)
    lib_cat = _load_lib_rgb("hide.pelt.cat", tw, th)
    lib_rept = _load_lib_rgb("skin.reptile.plates", tw, th)
    lib_osteo = _load_lib_rgb("armor.osteoderm.scute", tw, th)
    lib_pachy = _load_lib_rgb("hide.pachyderm", tw, th)
    lib_ivory = _load_lib_rgb("bone.ivory", tw, th)
    lib_beetle = _load_lib_rgb("chitin.shroudant.bronze", tw, th)
    lib_milli = _load_lib_rgb("chitin.millipede", tw, th)
    lib_wood = _load_lib_rgb("wood.beam", tw, th)
    lib_rattan = _load_lib_rgb("fibre.rattan", tw, th)
    lib_lth = _load_lib_rgb("hide.leather008", tw, th)
    lib_horn = _load_lib_rgb("bone.horn", tw, th)

    # (0,0) quetzal_fuzz_crest: Sandy-ochre pycnofiber + cream belly (0..0.54) | vermilion crest & ivory-horn beak (0.54..1.0)
    w_bot = smoothstep(0.52, 0.58, yy)
    w_bel = smoothstep(0.34, 0.48, yy) * (1.0 - w_bot)
    q_fuzz = np.array([0.74, 0.63, 0.46])[None, None, :] * (0.84 + 0.28 * (0.65 * f_fur + 0.35 * strands)[:, :, None])
    if lib_ptero is not None:
        q_fuzz = 0.65 * q_fuzz + 0.35 * lib_ptero
    q_belly = np.array([0.88, 0.82, 0.68])[None, None, :] * (0.88 + 0.18 * f_fur[:, :, None])
    w_beak = smoothstep(0.76, 0.82, yy)
    q_crest = np.array([0.82, 0.26, 0.16])[None, None, :] * (0.82 + 0.30 * strands[:, :, None])
    q_beak = np.array([0.85, 0.78, 0.60])[None, None, :] * (0.86 + 0.22 * f_gen[:, :, None])
    q_alb = q_fuzz * (1.0 - w_bot - w_bel)[:, :, None] + q_belly * w_bel[:, :, None] + (
        q_crest * (1.0 - w_beak)[:, :, None] + q_beak * w_beak[:, :, None]
    ) * w_bot[:, :, None]
    put(0, 0, q_alb, 0.45 * strands * (1.0 - w_bot) + 0.35 * f_gen * w_bot, 0.76 * (1.0 - w_bot) + 0.38 * w_bot)

    # (1,0) archae_plumage: Deep cobalt-indigo plumage (0..0.52) | fiery rust-terracotta feathers & scaled feet (0.52..1.0)
    w_rust = smoothstep(0.50, 0.56, yy)
    w_scl = smoothstep(0.80, 0.85, yy)
    ar_blu = np.array([0.16, 0.29, 0.49])[None, None, :] * (0.80 + 0.36 * barbs[:, :, None])
    if lib_arch is not None:
        ar_blu = 0.68 * ar_blu + 0.32 * (lib_arch * np.array([0.55, 0.75, 1.25])[None, None, :])
    ar_rst = np.array([0.72, 0.36, 0.19])[None, None, :] * (0.82 + 0.32 * barbs[:, :, None])
    ar_scl = np.array([0.56, 0.50, 0.38])[None, None, :] * (0.82 + 0.28 * scales[:, :, None])
    ar_alb = ar_blu * (1.0 - w_rust)[:, :, None] + (ar_rst * (1.0 - w_scl)[:, :, None] + ar_scl * w_scl[:, :, None]) * w_rust[:, :, None]
    put(1, 0, ar_alb, 0.65 * barbs * (1.0 - w_scl) + 0.60 * scales * w_scl, 0.58 - 0.10 * barbs)

    # (2,0) bat_pelage: Charcoal-umber megabat velvet fur (0..0.58) | ribbed sepia radar-ear & nose-leaf skin (0.58..1.0)
    w_bsk = smoothstep(0.56, 0.62, yy)
    b_fur = np.array([0.21, 0.16, 0.14])[None, None, :] * (0.78 + 0.38 * (0.6 * f_fur + 0.4 * strands)[:, :, None])
    if lib_bat is not None:
        b_fur = 0.65 * b_fur + 0.35 * lib_bat
    ribs = 0.5 + 0.5 * np.sin(yy * TAU * 20.0)
    b_ear = np.array([0.46, 0.33, 0.28])[None, None, :] * (0.82 + 0.28 * ribs[:, :, None])
    put(2, 0, b_fur * (1.0 - w_bsk)[:, :, None] + b_ear * w_bsk[:, :, None],
        0.50 * f_fur * (1.0 - w_bsk) + 0.55 * ribs * w_bsk, 0.84 * (1.0 - w_bsk) + 0.52 * w_bsk)

    # (3,0) dragonfly_chitin: Iridescent emerald-teal & sapphire-blue chitin (0..0.60) | faceted compound eye & dark legs (0.60..1.0)
    w_deye = smoothstep(0.58, 0.64, yy)
    w_dleg = smoothstep(0.82, 0.86, yy)
    d_band = 0.5 + 0.5 * np.sin(yy * TAU * 8.0 + 1.2 * f_gen)
    df_chit = (
        np.array([0.14, 0.54, 0.48])[None, None, :] * (1.0 - 0.48 * d_band[:, :, None])
        + np.array([0.18, 0.32, 0.64])[None, None, :] * (0.48 * d_band[:, :, None])
    ) * (0.86 + 0.24 * f_gen[:, :, None])
    hex_f = 0.5 + 0.5 * np.cos(xx * TAU * 42.0) * np.cos(yy * TAU * 42.0)
    df_eye = np.array([0.22, 0.58, 0.76])[None, None, :] * (0.82 + 0.30 * hex_f[:, :, None])
    df_leg = np.array([0.12, 0.11, 0.10])[None, None, :] * (0.84 + 0.24 * strands[:, :, None])
    df_alb = df_chit * (1.0 - w_deye)[:, :, None] + (df_eye * (1.0 - w_dleg)[:, :, None] + df_leg * w_dleg[:, :, None]) * w_deye[:, :, None]
    put(3, 0, df_alb, 0.35 * f_gen * (1.0 - w_deye) + 0.65 * hex_f * w_deye,
        0.24 * (1.0 - w_dleg) + 0.44 * w_dleg, met=0.22 * (1.0 - w_dleg))

    # (0,1) spider_chitin: Obsidian carapace + crimson dorsal stripe (0..0.54) | gold chevrons & crimson knee band (0.54..1.0)
    im_sp = Image.new("RGB", (tw, th), (36, 32, 29))
    dsp = ImageDraw.Draw(im_sp)
    dsp.rectangle([104, 0, 152, 136], fill=(138, 30, 38))
    for cy_i in range(144, 212, 22):
        dsp.polygon([(40, cy_i + 12), (128, cy_i - 6), (216, cy_i + 12), (216, cy_i + 20), (128, cy_i + 4), (40, cy_i + 20)], fill=(196, 160, 72))
    dsp.rectangle([0, 216, tw, th], fill=(144, 32, 40))
    sp_arr = (np.asarray(im_sp, dtype=np.float64) / 255.0) * (0.84 + 0.28 * f_fur[:, :, None])
    if lib_spid is not None:
        sp_arr = 0.72 * sp_arr + 0.28 * lib_spid
    put(0, 1, sp_arr, 0.48 * f_fur + 0.25 * strands, np.full((th, tw), 0.46))

    # (1,1) raptor_feathers: Barred jungle-green plumage + pale belly (0..0.56) | amber crest & olive-slate scaled foot (0.56..1.0)
    w_rbot = smoothstep(0.54, 0.60, yy)
    w_rscl = smoothstep(0.78, 0.83, yy)
    r_bars = (np.sin(yy * TAU * 12.0 + 1.5 * f_gen) > 0.35).astype(np.float64)
    rp_grn = (
        np.array([0.28, 0.42, 0.20])[None, None, :] * (1.0 - 0.55 * r_bars[:, :, None])
        + np.array([0.13, 0.20, 0.09])[None, None, :] * (0.55 * r_bars[:, :, None])
    ) * (0.84 + 0.28 * barbs[:, :, None])
    rp_amb = np.array([0.82, 0.60, 0.16])[None, None, :] * (0.84 + 0.26 * barbs[:, :, None])
    rp_scl = np.array([0.34, 0.35, 0.24])[None, None, :] * (0.82 + 0.28 * scales[:, :, None])
    put(1, 1, rp_grn * (1.0 - w_rbot)[:, :, None] + (rp_amb * (1.0 - w_rscl)[:, :, None] + rp_scl * w_rscl[:, :, None]) * w_rbot[:, :, None],
        0.60 * barbs * (1.0 - w_rscl) + 0.65 * scales * w_rscl, 0.64 * (1.0 - w_rscl) + 0.48 * w_rscl)

    # (2,1) tiger_stripes: Burnt-orange sabercat coat w/ jagged charcoal stripes (0..0.68) | snowy cream belly & ruff (0.68..1.0)
    w_tbel = smoothstep(0.66, 0.73, yy)
    t_str = (np.sin(xx * TAU * 7.0 + 3.2 * f_gen) > 0.58).astype(np.float64)
    tg_top = (
        np.array([0.80, 0.42, 0.15])[None, None, :] * (1.0 - 0.86 * t_str[:, :, None])
        + np.array([0.11, 0.08, 0.06])[None, None, :] * (0.86 * t_str[:, :, None])
    ) * (0.84 + 0.26 * strands[:, :, None])
    if lib_cat is not None:
        tg_top = 0.74 * tg_top + 0.26 * lib_cat
    tg_bel = np.array([0.92, 0.88, 0.80])[None, None, :] * (0.88 + 0.18 * strands[:, :, None])
    put(2, 1, tg_top * (1.0 - w_tbel)[:, :, None] + tg_bel * w_tbel[:, :, None],
        0.52 * strands + 0.35 * f_fur, np.full((th, tw), 0.74))

    # (3,1) threehorn_hide: Olive-slate ceratopsian pebbled hide (0..0.52) | crimson-ochre eye-spot frill shield (0.52..1.0)
    w_frl = smoothstep(0.50, 0.55, yy)
    th_hid = np.array([0.40, 0.42, 0.26])[None, None, :] * (0.80 + 0.34 * scales[:, :, None])
    if lib_rept is not None:
        th_hid = 0.65 * th_hid + 0.35 * lib_rept
    oc1 = np.sqrt(((xx - 0.28) * 2.8) ** 2 + ((yy - 0.76) * 5.2) ** 2)
    oc2 = np.sqrt(((xx - 0.72) * 2.8) ** 2 + ((yy - 0.76) * 5.2) ** 2)
    oc_m = np.maximum(np.exp(-((oc1 - 0.42) / 0.12) ** 2), np.exp(-((oc2 - 0.42) / 0.12) ** 2))
    oc_c = ((oc1 < 0.28) | (oc2 < 0.28)).astype(np.float64)
    th_frl = (
        np.array([0.70, 0.24, 0.16])[None, None, :] * (1.0 - oc_c[:, :, None])
        + np.array([0.14, 0.12, 0.10])[None, None, :] * oc_c[:, :, None]
        + np.array([0.90, 0.76, 0.44])[None, None, :] * (0.72 * oc_m[:, :, None])
    ) * (0.86 + 0.22 * scales[:, :, None])
    put(3, 1, th_hid * (1.0 - w_frl)[:, :, None] + th_frl * w_frl[:, :, None], 0.70 * scales + 0.25 * f_gen, np.full((th, tw), 0.56))

    # (0,2) glypto_rosettes: Ochre/umber hexagonal osteoderm rosettes (0..0.64) | grey belly & horn tail-club spikes (0.64..1.0)
    w_gbot = smoothstep(0.62, 0.68, yy)
    gx = (xx * 8.0 + 0.5 * (np.floor(yy * 8.0) % 2.0)) % 1.0 - 0.5
    gy = (yy * 8.0) % 1.0 - 0.5
    gd = np.sqrt(gx * gx + gy * gy)
    ros_groov = smoothstep(0.38, 0.48, gd)
    ros_ctr = 1.0 - smoothstep(0.14, 0.22, gd)
    gl_top = (
        np.array([0.66, 0.53, 0.35])[None, None, :] * (1.0 - 0.55 * ros_groov[:, :, None])
        + np.array([0.82, 0.70, 0.48])[None, None, :] * (0.30 * ros_ctr[:, :, None])
    )
    if lib_osteo is not None:
        gl_top = 0.68 * gl_top + 0.32 * lib_osteo
    gl_bot = np.array([0.42, 0.39, 0.34])[None, None, :] * (0.82 + 0.28 * f_gen[:, :, None])
    put(0, 2, gl_top * (1.0 - w_gbot)[:, :, None] + gl_bot * w_gbot[:, :, None],
        (1.0 - 0.75 * ros_groov) * (1.0 - w_gbot) + 0.45 * f_gen * w_gbot, 0.60)

    # (1,2) mammoth_jungle: Creased grey-brown lowland mammoth skin (0..0.46) | russet hair (0.46..0.74) | Schreger tusk ivory (0.74..1.0)
    w_mhr = smoothstep(0.44, 0.50, yy) * (1.0 - smoothstep(0.72, 0.77, yy))
    w_miv = smoothstep(0.73, 0.78, yy)
    w_msk = np.clip(1.0 - w_mhr - w_miv, 0.0, 1.0)
    wrink = 0.5 + 0.25 * np.sin(yy * TAU * 96.0 + 4.8 * f_gen) + 0.25 * np.sin(xx * TAU * 84.0 + 4.2 * f_fur)
    mm_sk = np.array([0.38, 0.34, 0.31])[None, None, :] * (0.92 + 0.14 * (0.65 * f_gen + 0.35 * wrink)[:, :, None])
    if lib_pachy is not None:
        mm_sk = 0.58 * mm_sk + 0.42 * lib_pachy
    mm_hr = np.array([0.48, 0.26, 0.14])[None, None, :] * (0.78 + 0.38 * strands[:, :, None])
    mm_iv = np.array([0.90, 0.85, 0.73])[None, None, :] * (0.90 + 0.14 * f_gen[:, :, None])
    if lib_ivory is not None:
        mm_iv = 0.70 * mm_iv + 0.30 * lib_ivory
    put(1, 2, mm_sk * w_msk[:, :, None] + mm_hr * w_mhr[:, :, None] + mm_iv * w_miv[:, :, None],
        0.22 * wrink * w_msk + 0.42 * strands * w_mhr + 0.18 * f_gen * w_miv,
        0.82 * w_msk + 0.88 * w_mhr + 0.30 * w_miv)

    # (2,2) staghorn_crab: Glossy moss-emerald/gold staghorn shell (0..0.52) | calcified terracotta-crimson land-crab shell (0.52..1.0)
    w_crb = smoothstep(0.50, 0.55, yy)
    st_sh = (
        np.array([0.16, 0.34, 0.18])[None, None, :] * (0.75 + 0.35 * f_gen[:, :, None])
        + np.array([0.52, 0.42, 0.12])[None, None, :] * (0.35 * (1.0 - np.abs(xx - 0.5) * 2.0)[:, :, None])
    )
    if lib_beetle is not None:
        st_sh = 0.68 * st_sh + 0.32 * lib_beetle
    tuberc = 0.5 + 0.5 * np.cos(xx * TAU * 16.0 + f_gen) * np.cos(yy * TAU * 16.0 - f_gen)
    cr_sh = (
        np.array([0.68, 0.21, 0.12])[None, None, :] * (0.75 + 0.35 * tuberc[:, :, None])
        + np.array([0.28, 0.18, 0.13])[None, None, :] * (0.28 * (1.0 - tuberc)[:, :, None])
    )
    put(2, 2, st_sh * (1.0 - w_crb)[:, :, None] + cr_sh * w_crb[:, :, None],
        0.30 * f_gen * (1.0 - w_crb) + 0.68 * tuberc * w_crb,
        0.18 * (1.0 - w_crb) + 0.34 * w_crb, met=0.26 * (1.0 - w_crb) + 0.10 * w_crb)

    # (3,2) millipede_rings: Mahogany tergite + ochre collar (0..0.56) | rust-red staghorn mandible & ochre diplopod legs (0.56..1.0)
    w_mlg = smoothstep(0.54, 0.60, yy)
    w_col = smoothstep(0.38, 0.44, yy) * (1.0 - w_mlg)
    ml_trg = np.array([0.29, 0.18, 0.13])[None, None, :] * (0.84 + 0.26 * f_gen[:, :, None])
    if lib_milli is not None:
        ml_trg = 0.65 * ml_trg + 0.35 * lib_milli
    ml_col = np.array([0.74, 0.42, 0.22])[None, None, :] * (0.86 + 0.22 * f_gen[:, :, None])
    ml_mnd = np.array([0.58, 0.20, 0.13])[None, None, :] * (0.84 + 0.24 * strands[:, :, None])
    put(3, 2, ml_trg * (1.0 - w_mlg - w_col)[:, :, None] + ml_col * w_col[:, :, None] + ml_mnd * w_mlg[:, :, None],
        0.40 * f_gen + 0.30 * strands, np.full((th, tw), 0.30))

    # (0,3) br_ironwood_cane: Dark carved ironwood timber/cage bars (0..0.52) | plaited golden rattan/cane howdah & baskets (0.52..1.0)
    w_rat = smoothstep(0.50, 0.55, yy)
    iw_c = np.array([0.26, 0.17, 0.11])[None, None, :] * (0.80 + 0.34 * strands[:, :, None])
    if lib_wood is not None:
        iw_c = 0.62 * iw_c + 0.38 * (lib_wood * 0.65)
    plait = 0.5 + 0.5 * np.sin(xx * TAU * 18.0 + 0.7 * np.sin(yy * TAU * 22.0))
    rt_c = np.array([0.68, 0.53, 0.30])[None, None, :] * (0.78 + 0.36 * plait[:, :, None])
    if lib_rattan is not None:
        rt_c = 0.60 * rt_c + 0.40 * lib_rattan
    put(0, 3, iw_c * (1.0 - w_rat)[:, :, None] + rt_c * w_rat[:, :, None],
        0.48 * strands * (1.0 - w_rat) + 0.72 * plait * w_rat, 0.56 * (1.0 - w_rat) + 0.68 * w_rat)

    # (1,3) br_leather_claw: Oiled saddle rawhide w/ canonical Green Three-Talon Claw Slash (0..0.56) | Loyalist crimson lacquer (0.56..1.0)
    im_lc = Image.new("RGB", (tw, th), (78, 48, 30))
    dlc = ImageDraw.Draw(im_lc)
    # Canonical Beast Riders sign: Green Three-Talon Claw Slash!
    for dx_s in (-38, 0, 38):
        dlc.polygon([
            (116 + dx_s - 9, 26), (116 + dx_s + 9, 22),
            (138 + dx_s + 4, 118), (134 + dx_s - 4, 122),
        ], fill=(54, 158, 62))
    dlc.rectangle([0, 144, tw, th], fill=(138, 28, 24))
    dlc.rectangle([0, 148, tw, 160], fill=(196, 156, 68))
    lc_arr = (np.asarray(im_lc, dtype=np.float64) / 255.0) * (0.86 + 0.22 * f_gen[:, :, None])
    if lib_lth is not None:
        w_lac = smoothstep(0.54, 0.59, yy)
        lc_arr = (0.78 * lc_arr + 0.22 * lib_lth) * (1.0 - w_lac)[:, :, None] + lc_arr * w_lac[:, :, None]
    w_lac2 = smoothstep(0.54, 0.59, yy)
    put(1, 3, lc_arr, 0.38 * f_gen, 0.54 * (1.0 - w_lac2) + 0.22 * w_lac2)

    # (2,3) br_gossamer_glow: Golden-Cable spider-silk weave (0..0.48) | bioluminescent cyan-lime glow-fungus (0.48..0.74) | horn/bone (0.74..1.0)
    w_glw = smoothstep(0.46, 0.51, yy) * (1.0 - smoothstep(0.72, 0.77, yy))
    w_hrn = smoothstep(0.73, 0.78, yy)
    w_slk = np.clip(1.0 - w_glw - w_hrn, 0.0, 1.0)
    slk_c = np.array([0.88, 0.76, 0.42])[None, None, :] * (0.86 + 0.22 * weave[:, :, None])
    glw_c = np.array([0.34, 0.92, 0.66])[None, None, :] * (0.82 + 0.24 * f_gen[:, :, None])
    hrn_c = np.array([0.84, 0.79, 0.66])[None, None, :] * (0.86 + 0.20 * strands[:, :, None])
    if lib_horn is not None:
        hrn_c = 0.68 * hrn_c + 0.32 * lib_horn
    put(2, 3, slk_c * w_slk[:, :, None] + glw_c * w_glw[:, :, None] + hrn_c * w_hrn[:, :, None],
        0.50 * weave * w_slk + 0.35 * f_gen * w_glw + 0.45 * strands * w_hrn,
        0.34 * w_slk + 0.28 * w_glw + 0.42 * w_hrn)

    # (3,3) br_hdw_eyes: Cold-forged Girder bronze/scrap hardware (0..0.48) | glossy predator golden-slit & amber eye (0.48..1.0)
    w_eye = smoothstep(0.46, 0.52, yy)
    hdw_c = np.array([0.62, 0.48, 0.28])[None, None, :] * (0.84 + 0.26 * f_gen[:, :, None])
    er = np.sqrt(((xx - 0.50) * 2.3) ** 2 + ((yy - 0.75) * 4.4) ** 2)
    slit = np.exp(-(((xx - 0.50) / 0.09) ** 2)) * (er < 0.58).astype(np.float64)
    rim = smoothstep(0.54, 0.72, er)
    eye_c = (
        np.array([0.90, 0.66, 0.14])[None, None, :] * (1.0 - slit[:, :, None]) * (1.0 - rim[:, :, None])
        + np.array([0.07, 0.06, 0.05])[None, None, :] * np.clip(slit + rim, 0.0, 1.0)[:, :, None]
    )
    put(3, 3, hdw_c * (1.0 - w_eye)[:, :, None] + eye_c * w_eye[:, :, None],
        0.35 * f_gen * (1.0 - w_eye), 0.32 * (1.0 - w_eye) + 0.07 * w_eye, met=0.82 * (1.0 - w_eye))

    nrm_rgb, orm_rgb = _height_to_normal_and_orm(height, rough, metal, ao=ao, strength=2.6)
    return _encode_jpg(albedo, 92), _encode_jpg(nrm_rgb, 91), _encode_jpg(orm_rgb, 91)


def build_br_wing_membrane_atlas() -> Tuple[bytes, bytes, bytes]:
    """1024x1024 2x2 RGBA alpha-masked veined patagium, flight-vane & insect wing atlas."""
    S = 1024
    tw = th = 512
    rgba = np.zeros((S, S, 4), dtype=np.float64)
    height = np.zeros((S, S), dtype=np.float64)
    rough = np.full((S, S), 0.48, dtype=np.float64)
    metal = np.zeros((S, S), dtype=np.float64)

    yy = np.broadcast_to(np.linspace(0.0, 1.0, th)[:, None], (th, tw))
    xx = np.broadcast_to(np.linspace(0.0, 1.0, tw)[None, :], (th, tw))
    f_mem = _fbm(th, tw, [(10, 16, 0.55), (24, 36, 0.45)], 8201)

    def put_w(col: int, row: int, rgb_t, alp_t, hgt_t, rgh_t, met_t=None):
        y0, x0 = row * th, col * tw
        rgba[y0:y0 + th, x0:x0 + tw, :3] = np.clip(rgb_t, 0.01, 0.99)
        rgba[y0:y0 + th, x0:x0 + tw, 3] = np.clip(alp_t, 0.0, 1.0)
        height[y0:y0 + th, x0:x0 + tw] = hgt_t
        rough[y0:y0 + th, x0:x0 + tw] = np.clip(rgh_t, 0.05, 0.98)
        if met_t is not None:
            metal[y0:y0 + th, x0:x0 + tw] = np.clip(met_t, 0.0, 1.0)

    # (0,0) quetzal_patagium: Warm russet-tan vascularized pterosaur patagium w/ actinofibril striations & scalloped trailing edge
    actino = 0.5 + 0.5 * np.sin((xx * 42.0 - yy * 8.0) * math.pi + 0.8 * f_mem)
    vein_q = np.exp(-(((np.sin(xx * math.pi * 7.0 + 1.4 * f_mem)) / 0.10) ** 2)) * (1.0 - 0.5 * yy)
    scallop_q = 0.92 + 0.06 * np.cos(xx * TAU * 5.0)
    alp_q = (yy <= scallop_q).astype(np.float64)
    rgb_q = (
        np.array([0.58, 0.37, 0.24])[None, None, :] * (0.84 + 0.22 * actino[:, :, None])
        + np.array([0.36, 0.14, 0.10])[None, None, :] * (0.45 * vein_q[:, :, None])
    )
    put_w(0, 0, rgb_q, alp_q, 0.55 * vein_q + 0.30 * actino, 0.54 - 0.12 * vein_q)

    # (1,0) bat_patagium: Dark smoky-sepia elastic megabat wing membrane w/ finger-bay scallops & elastin net
    vein_b = np.exp(-(((np.sin((xx * 6.0 + yy * 3.0) * math.pi + 2.2 * f_mem)) / 0.09) ** 2))
    scallop_b = 0.86 + 0.11 * np.abs(np.cos(xx * math.pi * 3.0))
    alp_b = (yy <= scallop_b).astype(np.float64)
    rgb_b = (
        np.array([0.28, 0.19, 0.16])[None, None, :] * (0.80 + 0.28 * f_mem[:, :, None])
        + np.array([0.46, 0.22, 0.18])[None, None, :] * (0.42 * vein_b[:, :, None])
    )
    put_w(1, 0, rgb_b, alp_b, 0.65 * vein_b + 0.25 * f_mem, 0.48 - 0.10 * vein_b)

    # (0,1) archae_flight_vane: Layered cobalt coverts (top) + fiery rust primary feather tips w/ crisp serrated feather tips!
    f_idx = xx * 9.0
    f_loc = f_idx - np.floor(f_idx) - 0.5
    tip_y = 0.94 - 0.55 * (f_loc * 2.0) ** 2
    alp_a = (yy <= tip_y).astype(np.float64)
    rachis = np.exp(-((f_loc / 0.045) ** 2))
    barb_a = 0.5 + 0.5 * np.sin((np.abs(f_loc) * 40.0 - yy * 28.0) * math.pi)
    w_cov = 1.0 - smoothstep(0.32, 0.44, yy)
    rgb_a = (
        np.array([0.16, 0.30, 0.52])[None, None, :] * w_cov[:, :, None]
        + np.array([0.74, 0.36, 0.18])[None, None, :] * (1.0 - w_cov)[:, :, None]
    ) * (0.80 + 0.32 * barb_a[:, :, None]) + np.array([0.88, 0.80, 0.62])[None, None, :] * (0.38 * rachis[:, :, None])
    put_w(0, 1, rgb_a, alp_a, 0.75 * rachis + 0.45 * barb_a, 0.52 - 0.12 * rachis)

    # (1,1) insect_vein_wing: Hyaline iridescent dragonfly/beetle wing (`wing.dragonfly` + polygonal chitin venation + pterostigma)
    lib_dw = _load_lib_rgba("wing.dragonfly", tw, th)
    # Tapered elliptic-lanceolate insect wing silhouette inside [0..1]^2
    u_w = xx
    half_chord = 0.44 * np.sin(math.pi * np.clip(u_w, 0.02, 0.99) ** 0.72)
    yc = 0.48 - 0.05 * u_w
    in_wing = np.abs(yy - yc) <= half_chord
    costa = (np.abs(yy - (yc - half_chord)) < 0.028) & in_wing
    # Longitudinal & polygonal cross-veins
    v_long = np.exp(-(((np.sin((yy - yc) * 26.0 + 0.5 * u_w)) / 0.11) ** 2))
    v_cross = np.exp(-(((np.sin(u_w * 52.0 + 1.6 * f_mem)) / 0.12) ** 2))
    veins_i = np.clip(np.maximum(v_long, 0.75 * v_cross) + costa.astype(np.float64), 0.0, 1.0)
    stigma = ((u_w > 0.74) & (u_w < 0.88) & (np.abs(yy - (yc - half_chord + 0.045)) < 0.045) & in_wing).astype(np.float64)
    irid = np.stack([
        0.58 + 0.24 * np.sin(u_w * 9.0 + yy * 6.0),
        0.78 + 0.16 * np.cos(u_w * 7.0 - yy * 5.0),
        0.86 + 0.12 * np.sin(u_w * 11.0),
    ], axis=-1)
    rgb_i = (
        irid * (1.0 - 0.72 * veins_i[:, :, None])
        + np.array([0.11, 0.16, 0.18])[None, None, :] * (0.82 * veins_i[:, :, None])
    ) * (1.0 - stigma[:, :, None]) + np.array([0.18, 0.12, 0.09])[None, None, :] * stigma[:, :, None]
    if lib_dw is not None:
        rgb_i = 0.65 * rgb_i + 0.35 * lib_dw[..., :3]
    # Note: in MASK mode (alphaCutoff=0.32), keep cell membrane solid translucent-iridescent (>0.32) with micro-fenestrations or full wing silhouette so zero jagged swiss-cheese holes occur, while outer silhouette clips cleanly!
    alp_i = in_wing.astype(np.float64)
    put_w(1, 1, rgb_i, alp_i, 0.80 * veins_i + 0.40 * stigma, 0.16 + 0.22 * veins_i, met_t=0.28 * (1.0 - veins_i))

    nrm_rgb, orm_rgb = _height_to_normal_and_orm(height, rough, metal, strength=2.4)
    return _encode_png_rgba(rgba), _encode_jpg(nrm_rgb, 91), _encode_jpg(orm_rgb, 91)


def build_korona_painted_atlas() -> Tuple[bytes, bytes, bytes, np.ndarray]:
    """1024x1024 STRICT 0.00 METALNESS PBR Atlas for Korona & Painted Highlands Fauna."""
    S = 1024
    tw, th = 512, 256
    albedo = np.zeros((S, S, 3), dtype=np.float64)
    height = np.zeros((S, S), dtype=np.float64)
    rough = np.full((S, S), 0.68, dtype=np.float64)
    metal = np.zeros((S, S), dtype=np.float64)  # STRICT 0.00 METALNESS EVERYWHERE!

    yy = np.broadcast_to(np.linspace(0.0, 1.0, th)[:, None], (th, tw))
    xx = np.broadcast_to(np.linspace(0.0, 1.0, tw)[None, :], (th, tw))
    f_gen = _fbm(th, tw, [(12, 24, 0.55), (28, 56, 0.45)], 8301)
    f_fur = _fbm(th, tw, [(14, 48, 0.60), (30, 96, 0.40)], 8302)
    strands = 0.5 + 0.5 * np.sin(xx * TAU * 28.0 + 2.2 * f_fur)

    lib_toad = _load_lib_rgb("skin.amphibian.warty_toad", tw, th)
    lib_reed = _load_lib_rgb("straw.reed.plaited", tw, th)
    lib_fur = _load_lib_rgb("fur.caribou", tw, th)

    def put_k(col: int, row: int, alb, hgt, rgh):
        y0, x0 = row * th, col * tw
        albedo[y0:y0 + th, x0:x0 + tw] = np.clip(alb, 0.01, 0.99)
        height[y0:y0 + th, x0:x0 + tw] = hgt
        rough[y0:y0 + th, x0:x0 + tw] = np.clip(rgh, 0.05, 0.99)

    # (0,0) kor_spider_amber: Honey-amber prosoma + gilded Arachneapolita ivory/amber banded abdomen
    bands = 0.5 + 0.5 * np.sin(yy * TAU * 6.0 + 0.9 * np.sin(xx * TAU * 3.0))
    sp_a = (
        np.array([0.78, 0.48, 0.14])[None, None, :] * (1.0 - 0.45 * bands[:, :, None])
        + np.array([0.92, 0.82, 0.52])[None, None, :] * (0.45 * bands[:, :, None])
    ) * (0.86 + 0.22 * f_gen[:, :, None])
    put_k(0, 0, sp_a, 0.35 * bands + 0.30 * f_gen, 0.28 + 0.12 * bands)

    # (1,0) kor_spider_legs: Banded amber/sepia slender spider legs (0..0.68) + glistening white gossamer silk (0.68..1.0)
    w_slk = smoothstep(0.66, 0.72, yy)
    l_ring = (np.sin(yy * TAU * 10.0) > 0.35).astype(np.float64)
    lg_c = (
        np.array([0.68, 0.40, 0.14])[None, None, :] * (1.0 - 0.55 * l_ring[:, :, None])
        + np.array([0.24, 0.15, 0.10])[None, None, :] * (0.55 * l_ring[:, :, None])
    ) * (0.86 + 0.20 * strands[:, :, None])
    gos_c = np.array([0.95, 0.93, 0.86])[None, None, :] * (0.90 + 0.14 * strands[:, :, None])
    put_k(1, 0, lg_c * (1.0 - w_slk)[:, :, None] + gos_c * w_slk[:, :, None], 0.40 * strands, 0.32)

    # (0,1) kor_toad_warty: Glistening mossy-jade, lichen-ochre & dark parotoid warty amphibian skin!
    warts = np.maximum(0.0, np.cos(xx * TAU * 18.0 + 1.8 * f_gen) * np.cos(yy * TAU * 10.0 - 1.8 * f_gen)) ** 2
    mottle = smoothstep(0.45, 0.68, f_gen)
    td_c = (
        np.array([0.20, 0.39, 0.22])[None, None, :] * (1.0 - 0.48 * mottle[:, :, None])
        + np.array([0.52, 0.46, 0.20])[None, None, :] * (0.48 * mottle[:, :, None])
        + np.array([0.12, 0.20, 0.12])[None, None, :] * (0.35 * warts[:, :, None])
    )
    if lib_toad is not None:
        td_c = 0.62 * td_c + 0.38 * lib_toad
    put_k(0, 1, td_c, 0.78 * warts + 0.22 * f_gen, 0.22 + 0.18 * (1.0 - warts))  # Moist glossy amphibian sheen (0 metal!)

    # (1,1) kor_toad_belly_sac: Cream-and-olive spotted amphibian belly, inflatable pink-ochre vocal throat sac & webbed feet
    w_sac = smoothstep(0.50, 0.58, yy)
    spots = (f_gen > 0.66).astype(np.float64)
    tb_c = np.array([0.82, 0.79, 0.64])[None, None, :] * (1.0 - 0.32 * spots[:, :, None])
    ts_c = np.array([0.84, 0.68, 0.48])[None, None, :] * (0.88 + 0.18 * np.sin(xx * TAU * 20.0)[:, :, None])
    put_k(1, 1, tb_c * (1.0 - w_sac)[:, :, None] + ts_c * w_sac[:, :, None], 0.30 * f_gen, 0.26)

    # (0,2) kor_reed_tack: Plaited lake-reed saddle mat (0..0.54) | cointree hardwood & wild-silk cordage (0.54..1.0)
    w_wd = smoothstep(0.52, 0.58, yy)
    plait = 0.5 + 0.5 * np.sin(xx * TAU * 24.0 + 0.6 * np.sin(yy * TAU * 18.0))
    rd_c = np.array([0.64, 0.56, 0.34])[None, None, :] * (0.78 + 0.34 * plait[:, :, None])
    if lib_reed is not None:
        rd_c = 0.58 * rd_c + 0.42 * lib_reed
    ct_c = np.array([0.42, 0.29, 0.18])[None, None, :] * (0.82 + 0.28 * strands[:, :, None])
    put_k(0, 2, rd_c * (1.0 - w_wd)[:, :, None] + ct_c * w_wd[:, :, None],
        0.72 * plait * (1.0 - w_wd) + 0.45 * strands * w_wd, 0.68 * (1.0 - w_wd) + 0.54 * w_wd)

    # (1,2) kor_chitin_glow: Glossy dark obsidian & pitcher-chitin toggles (0..0.54) | bioluminescent lacefan glow-gourd (0.54..1.0)
    w_lg = smoothstep(0.52, 0.58, yy)
    ob_c = np.array([0.14, 0.12, 0.15])[None, None, :] * (0.82 + 0.28 * f_gen[:, :, None])
    lf_c = np.array([0.36, 0.90, 0.72])[None, None, :] * (0.84 + 0.22 * f_gen[:, :, None])
    put_k(1, 2, ob_c * (1.0 - w_lg)[:, :, None] + lf_c * w_lg[:, :, None], 0.25 * f_gen, 0.16 * (1.0 - w_lg) + 0.28 * w_lg)

    # (0,3) pm_pronghorn_coat: Canyon tan-ochre coat (0..0.58) | crisp white throat bars, belly & rump-rosette flash (0.58..1.0)
    w_wht = smoothstep(0.56, 0.62, yy)
    pr_tan = np.array([0.74, 0.47, 0.24])[None, None, :] * (0.84 + 0.26 * (0.6 * f_fur + 0.4 * strands)[:, :, None])
    if lib_fur is not None:
        pr_tan = 0.68 * pr_tan + 0.32 * (lib_fur * np.array([1.2, 0.9, 0.65])[None, None, :])
    pr_wht = np.array([0.93, 0.91, 0.86])[None, None, :] * (0.88 + 0.16 * strands[:, :, None])
    put_k(0, 3, pr_tan * (1.0 - w_wht)[:, :, None] + pr_wht * w_wht[:, :, None], 0.48 * strands + 0.30 * f_fur, 0.72)

    # (1,3) pm_horn_eye: Black ridged pronghorn & cloven hooves (0..0.50) | golden horizontal-pupil toad/antelope eye (0.50..1.0)
    w_ey = smoothstep(0.48, 0.54, yy)
    hr_c = np.array([0.15, 0.14, 0.13])[None, None, :] * (0.82 + 0.28 * strands[:, :, None])
    er = np.sqrt(((xx - 0.50) * 2.4) ** 2 + ((yy - 0.76) * 4.4) ** 2)
    hpup = ((np.abs(xx - 0.50) < 0.22) & (np.abs(yy - 0.76) < 0.055)).astype(np.float64)
    rim = smoothstep(0.54, 0.72, er)
    ey_c = (
        np.array([0.86, 0.68, 0.20])[None, None, :] * (1.0 - hpup[:, :, None]) * (1.0 - rim[:, :, None])
        + np.array([0.07, 0.06, 0.06])[None, None, :] * np.clip(hpup + rim, 0.0, 1.0)[:, :, None]
    )
    put_k(1, 3, hr_c * (1.0 - w_ey)[:, :, None] + ey_c * w_ey[:, :, None],
          0.45 * strands * (1.0 - w_ey), 0.40 * (1.0 - w_ey) + 0.07 * w_ey)

    nrm_rgb, orm_rgb = _height_to_normal_and_orm(height, rough, metal, strength=2.5)
    assert float(orm_rgb[..., 2].max()) == 0.0, "Zero-metal violation in Korona/Painted atlas!"
    return _encode_jpg(albedo, 92), _encode_jpg(nrm_rgb, 91), _encode_jpg(orm_rgb, 91), orm_rgb


# ==============================================================================
# 3. Fast Vectorized Multi-Bone Skinned Mesh Sculptor (`SkinnedBuilder`)
# ==============================================================================

def chain_w(t: float, bones: List[str]) -> Dict[str, float]:
    n = len(bones)
    if n == 1:
        return {bones[0]: 1.0}
    pos = float(np.clip(t, 0.0, 1.0)) * (n - 1)
    k = min(n - 2, int(math.floor(pos)))
    u = float(smoothstep(0.0, 1.0, pos - k))
    return {bones[k]: 1.0 - u, bones[k + 1]: u}


def blend_w(w1: Dict[str, float], w2: Dict[str, float], alpha: float) -> Dict[str, float]:
    a = float(np.clip(alpha, 0.0, 1.0))
    out: Dict[str, float] = {}
    for k, v in w1.items():
        out[k] = out.get(k, 0.0) + v * (1.0 - a)
    for k, v in w2.items():
        out[k] = out.get(k, 0.0) + v * a
    return out


class SkinnedBuilder:
    def __init__(self, bone_names: List[str], uv_fn: Callable):
        self.bidx = {nm: i for i, nm in enumerate(bone_names)}
        self.uv_fn = uv_fn
        self.pos: List[np.ndarray] = []
        self.nrm: List[np.ndarray] = []
        self.uv: List[np.ndarray] = []
        self.jt: List[np.ndarray] = []
        self.wt: List[np.ndarray] = []
        self.tri: List[np.ndarray] = []
        self.v_count = 0

    def tri_count(self) -> int:
        return sum(len(t) for t in self.tri)

    def _pack_w(self, wspec) -> Tuple[np.ndarray, np.ndarray]:
        wdict = {wspec: 1.0} if isinstance(wspec, str) else wspec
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

    def add_grid(self, P: np.ndarray, UV: np.ndarray, weights_spec, closed_u: bool = False, flip: bool = False):
        """Vectorized grid emission. `weights_spec` can be:
          - `str` or `dict`: uniform weight for all vertices
          - `list` of length `nr` (each `str` or `dict`): per-row weight broadcast across `nc`
          - `list` of `nr` lists of length `nc`: per-vertex weight dict/str
        """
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

        j_arr = np.zeros((nr, nc, 4), dtype=np.uint8)
        w_arr = np.zeros((nr, nc, 4), dtype=np.uint8)
        if isinstance(weights_spec, (str, dict)):
            j4, w4 = self._pack_w(weights_spec)
            j_arr[:, :] = j4
            w_arr[:, :] = w4
        elif callable(weights_spec):
            for r in range(nr):
                j4, w4 = self._pack_w(weights_spec(r / max(1.0, float(nr - 1))))
                j_arr[r, :] = j4
                w_arr[r, :] = w4
        elif isinstance(weights_spec, list) and len(weights_spec) == nr and not isinstance(weights_spec[0], list):
            for r in range(nr):
                j4, w4 = self._pack_w(weights_spec[r])
                j_arr[r, :] = j4
                w_arr[r, :] = w4
        else:
            for r in range(nr):
                for c in range(nc):
                    j4, w4 = self._pack_w(weights_spec[r][c])
                    j_arr[r, c] = j4
                    w_arr[r, c] = w4
        self.jt.append(j_arr.reshape(-1, 4))
        self.wt.append(w_arr.reshape(-1, 4))

        # Vectorized quad triangulation with degenerate-triangle culling
        rr = np.arange(nr - 1, dtype=np.uint32)[:, None]
        cc = np.arange(nc - 1, dtype=np.uint32)[None, :]
        i00 = (base + rr * nc + cc).reshape(-1)
        i01 = (base + rr * nc + (cc + 1)).reshape(-1)
        i10 = (base + (rr + 1) * nc + cc).reshape(-1)
        i11 = (base + (rr + 1) * nc + (cc + 1)).reshape(-1)

        p00 = P[:-1, :-1].reshape(-1, 3)
        p01 = P[:-1, 1:].reshape(-1, 3)
        p10 = P[1:, :-1].reshape(-1, 3)
        p11 = P[1:, 1:].reshape(-1, 3)

        a1 = np.linalg.norm(np.cross(p01 - p00, p11 - p00), axis=-1) > 1e-10
        a2 = np.linalg.norm(np.cross(p11 - p00, p10 - p00), axis=-1) > 1e-10

        t_list = []
        if np.any(a1):
            t1 = np.column_stack([i00[a1], i11[a1], i01[a1]]) if flip else np.column_stack([i00[a1], i01[a1], i11[a1]])
            t_list.append(t1)
        if np.any(a2):
            t2 = np.column_stack([i00[a2], i10[a2], i11[a2]]) if flip else np.column_stack([i00[a2], i11[a2], i10[a2]])
            t_list.append(t2)
        if t_list:
            self.tri.append(np.vstack(t_list).astype(np.uint32))

    def add_tube(self, centers, radii_xy, weight_fn, tile: str, sub_v=(0.0, 1.0), n_seg: int = 16,
                 cap_start: bool = True, cap_end: bool = True, profile_fn=None, up_hint=(0.0, 1.0, 0.0)):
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
            d0 = 0.38 * float(np.mean(radii_xy[0]))
            rows_c.append(centers[0] - tangents[0] * d0); rows_r.append(radii_xy[0] * 0.015)
            rows_n.append(normals[0]); rows_b.append(binormals[0]); rows_u.append(0.0)
            rows_c.append(centers[0] - tangents[0] * (0.45 * d0)); rows_r.append(radii_xy[0] * 0.72)
            rows_n.append(normals[0]); rows_b.append(binormals[0]); rows_u.append(0.0)
        for i in range(m):
            rows_c.append(centers[i]); rows_r.append(radii_xy[i])
            rows_n.append(normals[i]); rows_b.append(binormals[i])
            rows_u.append(i / max(1.0, float(m - 1)))
        if cap_end:
            d1 = 0.38 * float(np.mean(radii_xy[-1]))
            rows_c.append(centers[-1] + tangents[-1] * (0.45 * d1)); rows_r.append(radii_xy[-1] * 0.72)
            rows_n.append(normals[-1]); rows_b.append(binormals[-1]); rows_u.append(1.0)
            rows_c.append(centers[-1] + tangents[-1] * d1); rows_r.append(radii_xy[-1] * 0.015)
            rows_n.append(normals[-1]); rows_b.append(binormals[-1]); rows_u.append(1.0)

        nr, nc = len(rows_c), n_seg + 1
        angs = np.linspace(0.0, TAU, nc)
        angs[-1] = 0.0
        sa_v = np.sin(angs)
        ca_v = np.cos(angs)

        P = np.zeros((nr, nc, 3), dtype=np.float64)
        u_row = np.linspace(0.0, 1.0, nc)
        v_col = np.array(rows_u, dtype=np.float64)
        UV = self.uv_fn(tile, np.broadcast_to(u_row[None, :], (nr, nc)),
                        np.broadcast_to(v_col[:, None], (nr, nc)), sub_v=sub_v)

        row_weights = []
        for r in range(nr):
            s = rows_u[r]
            rx, ry = rows_r[r]
            dx = rx * sa_v
            dy = ry * ca_v
            if profile_fn is not None:
                dx, dy = profile_fn(s, angs, dx, dy)
            P[r] = rows_c[r][None, :] + rows_b[r][None, :] * dx[:, None] + rows_n[r][None, :] * dy[:, None]
            if isinstance(weight_fn, (str, dict)):
                row_weights.append(weight_fn)
            else:
                row_weights.append(weight_fn(s))
        self.add_grid(P, UV, row_weights, closed_u=True, flip=True)

    def add_ellipsoid(self, center, radii, bone_w, tile: str, sub_v=(0.0, 1.0),
                      n_lat: int = 12, n_lon: int = 18, rot3: Optional[np.ndarray] = None):
        ctr = np.asarray(center, dtype=np.float64)
        rx, ry, rz = radii
        R = np.eye(3) if rot3 is None else np.asarray(rot3, dtype=np.float64)
        thetas = np.linspace(0.0, math.pi, n_lat + 1)[:, None]
        phis = np.linspace(0.0, TAU, n_lon + 1)[None, :]
        phis[0, -1] = 0.0
        st, ct = np.sin(thetas), np.cos(thetas)
        sp, cp = np.sin(phis), np.cos(phis)
        local = np.stack([rx * st * sp, np.broadcast_to(ry * ct, (n_lat + 1, n_lon + 1)), rz * st * cp], axis=-1)
        P = ctr[None, None, :] + local @ R.T
        uu = np.broadcast_to(np.linspace(0.0, 1.0, n_lon + 1)[None, :], (n_lat + 1, n_lon + 1))
        vv = np.broadcast_to(np.linspace(0.0, 1.0, n_lat + 1)[:, None], (n_lat + 1, n_lon + 1))
        UV = self.uv_fn(tile, uu, vv, sub_v=sub_v)
        if callable(bone_w):
            Wg = [[bone_w(P[i, j]) for j in range(n_lon + 1)] for i in range(n_lat + 1)]
        else:
            Wg = bone_w
        self.add_grid(P, UV, Wg, closed_u=True, flip=False)

    def add_box(self, center, half_xyz, bone_w, tile: str, sub_v=(0.0, 1.0),
                rot3: Optional[np.ndarray] = None, bevel: float = 0.14):
        ctr = np.asarray(center, dtype=np.float64)
        hx, hy, hz = half_xyz
        R = np.eye(3) if rot3 is None else np.asarray(rot3, dtype=np.float64)
        b = min(bevel, 0.42)
        c_pts = np.array([
            (-1 + b, 1), (1 - b, 1), (1, 1 - b), (1, -1 + b),
            (1 - b, -1), (-1 + b, -1), (-1, -1 + b), (-1, 1 - b), (-1 + b, 1),
        ], dtype=np.float64)
        rows_y = [(-1.0, 0.002), (-0.95, 0.90), (-1.0 + b * 0.7, 1.0), (1.0 - b * 0.7, 1.0), (0.95, 0.90), (1.0, 0.002)]
        nr, nc = len(rows_y), len(c_pts)
        P = np.zeros((nr, nc, 3), dtype=np.float64)
        for r_i, (yf, sf) in enumerate(rows_y):
            loc = np.column_stack([c_pts[:, 0] * hx * sf, np.full(nc, yf * hy), c_pts[:, 1] * hz * sf])
            P[r_i] = ctr[None, :] + loc @ R.T
        uu = np.broadcast_to(np.linspace(0.0, 1.0, nc)[None, :], (nr, nc))
        vv = np.broadcast_to(np.array([(yf + 1.0) * 0.5 for yf, _ in rows_y])[:, None], (nr, nc))
        UV = self.uv_fn(tile, uu, vv, sub_v=sub_v)
        self.add_grid(P, UV, bone_w, closed_u=True, flip=False)

    def add_torus(self, center, normal_axis, major_r: float, minor_r: float, bone_w,
                  tile: str, sub_v=(0.04, 0.46), n_maj: int = 12, n_min: int = 6):
        ctr = np.asarray(center, dtype=np.float64)
        n_ax = normalize(normal_axis)
        ref = np.array([0.0, 1.0, 0.0]) if abs(n_ax[1]) < 0.9 else np.array([1.0, 0.0, 0.0])
        u_ax = normalize(np.cross(ref, n_ax))
        v_ax = normalize(np.cross(n_ax, u_ax))
        nr, nc = n_maj + 1, n_min + 1
        a_maj = np.linspace(0.0, TAU, nr); a_maj[-1] = 0.0
        a_min = np.linspace(0.0, TAU, nc); a_min[-1] = 0.0
        P = np.zeros((nr, nc, 3), dtype=np.float64)
        for i, th in enumerate(a_maj):
            radial = math.cos(th) * u_ax + math.sin(th) * v_ax
            rc = ctr + major_r * radial
            for j, ph in enumerate(a_min):
                P[i, j] = rc + minor_r * (math.cos(ph) * radial + math.sin(ph) * n_ax)
        uu = np.broadcast_to(np.linspace(0.0, 1.0, nc)[None, :], (nr, nc))
        vv = np.broadcast_to(np.linspace(0.0, 1.0, nr)[:, None], (nr, nc))
        UV = self.uv_fn(tile, uu, vv, sub_v=sub_v)
        self.add_grid(P, UV, bone_w, closed_u=True, flip=True)

    def add_single_sheet(self, P: np.ndarray, weights_spec, tile: str, sub_v=(0.0, 1.0), flip: bool = False):
        """Single-sided alpha-masked membrane/vane sheet (`doubleSided=True` material)."""
        nr, nc, _ = P.shape
        uu = np.broadcast_to(np.linspace(0.0, 1.0, nc)[None, :], (nr, nc))
        vv = np.broadcast_to(np.linspace(0.0, 1.0, nr)[:, None], (nr, nc))
        UV = self.uv_fn(tile, uu, vv, sub_v=sub_v)
        self.add_grid(P, UV, weights_spec, closed_u=False, flip=flip)

    def add_double_sheet(self, P: np.ndarray, weights_spec, tile: str, sub_v=(0.0, 1.0), thick: float = 0.012):
        """Double-sided opaque cloth/frill/saddle-skirt sheet with finite thickness."""
        nr, nc, _ = P.shape
        dP_dr = np.zeros_like(P); dP_dc = np.zeros_like(P)
        dP_dr[1:-1] = P[2:] - P[:-2]; dP_dr[0] = P[1] - P[0]; dP_dr[-1] = P[-1] - P[-2]
        dP_dc[:, 1:-1] = P[:, 2:] - P[:, :-2]; dP_dc[:, 0] = P[:, 1] - P[:, 0]; dP_dc[:, -1] = P[:, -1] - P[:, -2]
        n = np.cross(dP_dc, dP_dr)
        n /= np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-8)
        uu = np.broadcast_to(np.linspace(0.0, 1.0, nc)[None, :], (nr, nc))
        vv = np.broadcast_to(np.linspace(0.0, 1.0, nr)[:, None], (nr, nc))
        UV = self.uv_fn(tile, uu, vv, sub_v=sub_v)
        self.add_grid(P + n * (0.5 * thick), UV, weights_spec, closed_u=False, flip=False)
        self.add_grid(P - n * (0.5 * thick), UV, weights_spec, closed_u=False, flip=True)

    def add_jointed_limb(self, joints_xyz: List, radii_xy: List, leg_bones: List[str], top_bone: str,
                         tile: str, sub_v=(0.0, 1.0), n_seg: int = 16, sub_per_seg: int = 7,
                         foot_r: Optional[Tuple[float, float, float]] = None, n_claws: int = 0,
                         claw_len: float = 0.16, claw_tile: str = "br_gossamer_glow", claw_sub=(0.76, 0.98)):
        """Continuous multi-joint organic/chitin limb with muscular joint-bulge relief, foot pad & claws."""
        pts = np.asarray(joints_xyz, dtype=np.float64)
        rads = np.asarray(radii_xy, dtype=np.float64)
        if rads.ndim == 1:
            rads = np.stack([rads, rads], axis=-1)
        m_j = len(pts)
        tot_samples = (m_j - 1) * sub_per_seg + 1
        curve_p = catmull_rom(pts, tot_samples)
        curve_r = catmull_rom(rads, tot_samples)
        # Subtle anatomical joint condyle relief at interior joints
        for idx in range(tot_samples):
            u = idx / float(tot_samples - 1)
            seg_f = u * (m_j - 1)
            near_joint = math.exp(-(((seg_f - round(seg_f)) / 0.14) ** 2)) if 0.2 < seg_f < (m_j - 1.2) else 0.0
            curve_r[idx] *= (1.0 + 0.08 * near_joint)

        w_chain = [top_bone] + list(leg_bones)
        self.add_tube(curve_p, np.maximum(curve_r, 0.008), lambda s: chain_w(0.18 + 0.82 * s, w_chain),
                      tile, sub_v=sub_v, n_seg=n_seg)

        foot_b = leg_bones[-1]
        fp = pts[-1]
        if foot_r is not None:
            rx, ry, rz = foot_r
            self.add_ellipsoid((fp[0], max(ry * 0.85, fp[1] * 0.6), fp[2] + rz * 0.25), (rx, ry, rz),
                               foot_b, tile, sub_v=sub_v, n_lat=8, n_lon=12)
            for k in range(n_claws):
                ang = (k - 0.5 * (n_claws - 1)) * (0.42 if n_claws <= 3 else 0.32)
                c0 = np.array([fp[0] + math.sin(ang) * rx * 0.72, ry * 0.62, fp[2] + rz * 0.25 + math.cos(ang) * rz * 0.78])
                c1 = c0 + np.array([math.sin(ang) * claw_len * 0.45, -ry * 0.45, math.cos(ang) * claw_len])
                c1[1] = max(0.015, c1[1])
                self.add_tube([c0, 0.5 * (c0 + c1) + np.array([0.0, 0.015, 0.0]), c1],
                              [[rx * 0.22, ry * 0.30], [rx * 0.14, ry * 0.18], [0.006, 0.006]],
                              foot_b, claw_tile, sub_v=claw_sub, n_seg=7)

    def finalize_raw(self) -> Optional[Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray]]:
        if not self.tri:
            return None
        P = np.vstack(self.pos).astype(np.float32)
        N = np.vstack(self.nrm).astype(np.float32)
        UV = np.vstack(self.uv).astype(np.float32)
        JT = np.vstack(self.jt).astype(np.uint8)
        WT = np.vstack(self.wt).astype(np.uint8)
        TRI = np.vstack(self.tri).astype(np.uint32)
        return P, N, UV, JT, WT, TRI


def finalize_species_package(
    name: str,
    kind: str,
    bones: List[Tuple[str, Optional[str], Tuple[float, float, float]]],
    body_acc: SkinnedBuilder,
    wing_acc: Optional[SkinnedBuilder],
    tack_builders: Dict[str, SkinnedBuilder],
    sockets: List[str],
    target_L: float,
    target_H: float,
    clips: List[str],
    flying: bool,
    stride_mps: float,
    min_tris: int = 8000,
    max_tris: int = 14000,
) -> Dict:
    """Uniformly ground (`min_y = 0.0000`) and fit `(target_L, target_H)` across body, wing membrane,
    bones (`Socket_Rider` / `HitchSocket` included!), and all `Slot_Tack_*` meshes so skinning & sockets align 1:1."""
    b_raw = body_acc.finalize_raw()
    assert b_raw is not None, f"Empty body mesh on {name}"
    w_raw = wing_acc.finalize_raw() if wing_acc is not None else None

    all_P = b_raw[0] if w_raw is None else np.vstack([b_raw[0], w_raw[0]])
    y_min = float(all_P[:, 1].min())
    y_max = float(all_P[:, 1].max())
    z_min = float(all_P[:, 2].min())
    z_max = float(all_P[:, 2].max())
    z_mid = 0.5 * (z_min + z_max)

    sy = target_H / max(1e-6, y_max - y_min)
    sz = target_L / max(1e-6, z_max - z_min)
    sx = 0.5 * (sy + sz)  # Proportional width preservation

    def xform_pts(arr: np.ndarray) -> np.ndarray:
        out = arr.astype(np.float64).copy()
        out[:, 0] *= sx
        out[:, 1] = (out[:, 1] - y_min) * sy
        out[:, 2] = (out[:, 2] - z_mid) * sz
        return out.astype(np.float32)

    def finish_tuple(raw_tup):
        P, _, UV, JT, WT, TRI = raw_tup
        P2 = xform_pts(P)
        N2 = compute_vertex_normals(P2, TRI)
        T2 = compute_lengyel_tangents(P2, N2, UV, TRI)
        return (P2, N2, T2, UV, JT, WT, TRI)

    prims = [(0, finish_tuple(b_raw))]
    if w_raw is not None:
        prims.append((1, finish_tuple(w_raw)))

    # Exact ground-plane snap (`min_y == 0.0000`)
    fin_min_y = min(float(pt[1][0][:, 1].min()) for pt in prims)
    if abs(fin_min_y) > 1e-7:
        for _, pt in prims:
            pt[0][:, 1] -= fin_min_y

    scaled_bones = []
    for bnm, pnm, jxyz in bones:
        jp = xform_pts(np.array([jxyz], dtype=np.float32))[0]
        jp[1] -= fin_min_y
        scaled_bones.append((bnm, pnm, (float(jp[0]), float(jp[1]), float(jp[2]))))

    tack_prims: Dict[str, Tuple] = {}
    for tnm, tb in tack_builders.items():
        traw = tb.finalize_raw()
        assert traw is not None, f"Empty tack slot {tnm} on {name}"
        ttup = finish_tuple(traw)
        ttup[0][:, 1] -= fin_min_y
        tack_prims[tnm] = ttup

    tot_tris = sum(len(pt[1][6]) for pt in prims)
    assert min_tris <= tot_tris <= max_tris, f"{name} tri count {tot_tris} outside [{min_tris}, {max_tris}]!"

    all_fin_P = np.vstack([pt[1][0] for pt in prims])
    assert abs(float(all_fin_P[:, 1].min())) < 1e-4, f"{name} not grounded!"

    return {
        "name": name,
        "kind": kind,
        "bones": scaled_bones,
        "primitives": prims,  # List of (mat_idx, (P, N, TAN, UV, JT, WT, TRI))
        "tack_slots": tack_prims,
        "sockets": sockets,
        "clips": clips,
        "flying": flying,
        "stride_mps": stride_mps,
        "total_tris": tot_tris,
    }


# ==============================================================================
# 4. Shared Cultural Tack Helpers (Beast Riders & Korona)
# ==============================================================================

def add_saddle_frame_and_pads(tb: SkinnedBuilder, seat_pos, body_rx: float, body_ry: float, saddle_len: float,
                              bone_w, cloth_tile: str, cloth_sub=(0.02, 0.50), wood_tile: str = "br_ironwood_cane",
                              wood_sub=(0.02, 0.48), trim_tile: str = "br_gossamer_glow", trim_sub=(0.02, 0.44)):
    """Sculpted Beast Rider / Korona saddle pad, bentwood pommel & cantle arches, girth cinch & stirrups."""
    sx, sy, sz = seat_pos
    # Conforming quilted/woven saddle blanket draped over flanks
    nz, nu = 9, 13
    P_pad = np.zeros((nz, nu, 3), dtype=np.float64)
    for i, zf in enumerate(np.linspace(-0.5 * saddle_len, 0.5 * saddle_len, nz)):
        for j, uf in enumerate(np.linspace(-1.0, 1.0, nu)):
            ang = uf * 1.18
            P_pad[i, j] = np.array([
                sx + (body_rx + 0.022) * math.sin(ang),
                sy - body_ry * (1.0 - math.cos(ang)) + 0.015,
                sz + zf,
            ])
    tb.add_double_sheet(P_pad, bone_w, cloth_tile, sub_v=cloth_sub, thick=0.018)

    # Carved pommel (+Z) and cantle (-Z) arches + side bars
    for z_off, h_arch in ((0.38 * saddle_len, 0.20), (-0.38 * saddle_len, 0.24)):
        arch_pts = catmull_rom([
            [sx - body_rx * 0.62, sy - 0.08, sz + z_off],
            [sx - body_rx * 0.34, sy + h_arch * 0.78, sz + z_off],
            [sx,                  sy + h_arch,        sz + z_off - 0.03 * np.sign(z_off)],
            [sx + body_rx * 0.34, sy + h_arch * 0.78, sz + z_off],
            [sx + body_rx * 0.62, sy - 0.08, sz + z_off],
        ], 11)
        tb.add_tube(arch_pts, [[0.030, 0.026]] * 11, bone_w, wood_tile, sub_v=wood_sub, n_seg=8)
    for s in (-1.0, 1.0):
        tb.add_tube(
            [[sx + s * body_rx * 0.48, sy - 0.03, sz - 0.42 * saddle_len],
             [sx + s * body_rx * 0.48, sy - 0.03, sz + 0.42 * saddle_len]],
            [[0.026, 0.022], [0.026, 0.022]], bone_w, wood_tile, sub_v=wood_sub, n_seg=7
        )
        # Hanging braided spider-silk / reed stirrup strap + carved horn/wood stirrup loop
        st_top = np.array([sx + s * (body_rx * 0.86), sy - body_ry * 0.32, sz + 0.04])
        st_bot = st_top + np.array([s * 0.04, -min(0.56, body_ry * 0.95), 0.0])
        tb.add_tube([st_top, st_bot], [[0.018, 0.008], [0.018, 0.008]], bone_w, trim_tile, sub_v=trim_sub, n_seg=6)
        tb.add_torus(st_bot + np.array([0.0, -0.055, 0.0]), (0.0, 0.0, 1.0), 0.062, 0.013,
                     bone_w, wood_tile, sub_v=wood_sub, n_maj=10, n_min=6)

    # Full belly girth cinch band
    angs = np.linspace(0.0, TAU, 21); angs[-1] = 0.0
    g_pts = np.column_stack([
        sx + (body_rx + 0.016) * np.sin(angs),
        (sy - body_ry) + (body_ry + 0.016) * np.cos(angs),
        np.full_like(angs, sz + 0.08 * saddle_len),
    ])
    tb.add_tube(g_pts, [[0.034, 0.012]] * 21, bone_w, trim_tile, sub_v=trim_sub, n_seg=6, cap_start=False, cap_end=False)


def add_cauldron_wild_cage(tb: SkinnedBuilder, z0: float, z1: float, y_bot: float, y_top: float, half_w: float):
    """Slatted *Drum* 'Cauldron' ironwood & rawhide live-arena capture cage (`Slot_Cage_CauldronWild`)."""
    # 4 corner posts + top/bottom rectangular ironwood beams + vertical slats + rawhide corner lashings
    posts = [(-half_w, z0), (half_w, z0), (half_w, z1), (-half_w, z1)]
    for px, pz in posts:
        tb.add_tube([[px, y_bot, pz], [px, y_top, pz]], [[0.042, 0.042], [0.042, 0.042]],
                    "Pelvis", "br_ironwood_cane", sub_v=(0.02, 0.48), n_seg=6)
    for yy in (y_bot + 0.05, 0.5 * (y_bot + y_top), y_top - 0.04):
        for z_e in (z0, z1):
            tb.add_tube([[-half_w, yy, z_e], [half_w, yy, z_e]], [[0.030, 0.030], [0.030, 0.030]],
                        "Pelvis", "br_ironwood_cane", sub_v=(0.02, 0.48), n_seg=6)
        for x_e in (-half_w, half_w):
            tb.add_tube([[x_e, yy, z0], [x_e, yy, z1]], [[0.030, 0.030], [0.030, 0.030]],
                        "Pelvis", "br_ironwood_cane", sub_v=(0.02, 0.48), n_seg=6)
    for z_b in np.linspace(z0 + 0.28, z1 - 0.28, 6):
        for s in (-1.0, 1.0):
            tb.add_tube([[s * half_w, y_bot + 0.05, z_b], [s * half_w, y_top - 0.04, z_b]],
                        [[0.020, 0.020], [0.020, 0.020]], "Pelvis", "br_ironwood_cane", sub_v=(0.02, 0.48), n_seg=5)
        tb.add_tube([[-half_w, y_top - 0.04, z_b], [half_w, y_top - 0.04, z_b]],
                    [[0.020, 0.020], [0.020, 0.020]], "Pelvis", "br_ironwood_cane", sub_v=(0.02, 0.48), n_seg=5)
    # Heavy rawhide restraint neck-collar on Neck1
    tb.add_torus((0.0, 0.65 * y_top, 0.55 * z1), (0.0, 0.3, 1.0), 0.28, 0.042,
                 "Neck1", "br_leather_claw", sub_v=(0.02, 0.50), n_maj=12, n_min=6)


# ==============================================================================
# 5. Pack 1 Builders: All 13 Canon Beast Rider War-Mounts (`8k-14k` tris each)
# ==============================================================================

FLYER_CLIPS = ["idle_perch", "fly_soar", "fly_flap", "attack_strike", "call"]
GROUND_CLIPS = ["idle_graze", "walk", "run", "attack_strike", "rear_roar"]


def build_br_quetzalcoatlus() -> Dict:
    """1. `br_quetzalcoatlus` (7.50 x 5.60 m azhdarchid sky-crest war-mount)."""
    bones = [
        ("Pelvis",        None,             ( 0.00, 1.85, -1.05)),
        ("Spine",         "Pelvis",         ( 0.00, 2.22, -0.35)),
        ("Chest",         "Spine",          ( 0.00, 2.58,  0.38)),
        ("Socket_Rider",  "Spine",          ( 0.00, 2.86,  0.02)),
        ("Neck1",         "Chest",          ( 0.00, 2.95,  0.65)),
        ("Neck2",         "Neck1",          ( 0.00, 3.72,  0.88)),
        ("Neck3",         "Neck2",          ( 0.00, 4.48,  1.05)),
        ("Head",          "Neck3",          ( 0.00, 4.92,  1.22)),
        ("Jaw",           "Head",           ( 0.00, 4.74,  1.42)),
        ("Tail1",         "Pelvis",         ( 0.00, 1.72, -1.52)),
        # Continuous skinned wings (folded-ready quadrupedal launch stance; opens wide in fly_soar/fly_flap!)
        ("WingL_Shoulder", "Chest",         ( 0.42, 2.56,  0.42)),
        ("WingL_Elbow",    "WingL_Shoulder",( 1.12, 1.82,  0.18)),
        ("WingL_Wrist",    "WingL_Elbow",   ( 1.28, 0.14,  0.92)),
        ("WingL_Finger1",  "WingL_Wrist",   ( 1.52, 2.15, -0.45)),
        ("WingL_Finger2",  "WingL_Finger1", ( 1.68, 3.85, -1.85)),
        ("WingR_Shoulder", "Chest",         (-0.42, 2.56,  0.42)),
        ("WingR_Elbow",    "WingR_Shoulder",(-1.12, 1.82,  0.18)),
        ("WingR_Wrist",    "WingR_Elbow",   (-1.28, 0.14,  0.92)),
        ("WingR_Finger1",  "WingR_Wrist",   (-1.52, 2.15, -0.45)),
        ("WingR_Finger2",  "WingR_Finger1", (-1.68, 3.85, -1.85)),
        # Hindlegs
        ("BackL_Upper",   "Pelvis",         ( 0.28, 1.76, -1.08)),
        ("BackL_Lower",   "BackL_Upper",    ( 0.32, 0.92, -1.32)),
        ("BackL_Foot",    "BackL_Lower",    ( 0.32, 0.08, -1.18)),
        ("BackR_Upper",   "Pelvis",         (-0.28, 1.76, -1.08)),
        ("BackR_Lower",   "BackR_Upper",    (-0.32, 0.92, -1.32)),
        ("BackR_Foot",    "BackR_Lower",    (-0.32, 0.08, -1.18)),
    ]
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2]) for b in bones}
    acc = SkinnedBuilder(bnames, map_br_uv)
    wacc = SkinnedBuilder(bnames, map_br_wing_uv)

    # Torso + towering azhdarchid neck + skull
    torso_c = catmull_rom([
        [0.0, 1.68, -1.82, 0.05, 0.05],
        [0.0, 1.86, -1.15, 0.30, 0.32],
        [0.0, 2.24, -0.35, 0.44, 0.46],
        [0.0, 2.58,  0.40, 0.50, 0.52],
        [0.0, 2.95,  0.66, 0.28, 0.30],
        [0.0, 3.75,  0.88, 0.21, 0.23],
        [0.0, 4.52,  1.06, 0.18, 0.20],
        [0.0, 4.94,  1.24, 0.20, 0.24],
    ], 42)
    t_bones = ["Tail1", "Pelvis", "Spine", "Chest", "Neck1", "Neck2", "Neck3", "Head"]
    acc.add_tube(torso_c[:, :3], torso_c[:, 3:5], lambda s: chain_w(s, t_bones),
                 "quetzal_fuzz_crest", sub_v=(0.02, 0.50), n_seg=26)

    # Spear-dagger upper beak + articulated lower jaw + sweeping vermilion cranial crest reaching H=5.60m!
    beak_u = catmull_rom([
        [0.0, 4.96, 1.32, 0.17, 0.20],
        [0.0, 4.86, 2.35, 0.11, 0.14],
        [0.0, 4.74, 3.45, 0.055, 0.075],
        [0.0, 4.64, 4.38, 0.010, 0.014],
    ], 22)
    acc.add_tube(beak_u[:, :3], beak_u[:, 3:5], "Head", "quetzal_fuzz_crest", sub_v=(0.78, 0.98), n_seg=18)
    beak_l = catmull_rom([
        [0.0, 4.74, 1.38, 0.12, 0.10],
        [0.0, 4.68, 2.40, 0.075, 0.065],
        [0.0, 4.62, 3.95, 0.008, 0.010],
    ], 16)
    acc.add_tube(beak_l[:, :3], beak_l[:, 3:5], "Jaw", "quetzal_fuzz_crest", sub_v=(0.78, 0.98), n_seg=14)

    # Swept crimson-vermilion hatchet/sword crest
    P_cr = np.zeros((9, 13, 3), dtype=np.float64)
    for r, vf in enumerate(np.linspace(0.0, 1.0, 9)):
        for c, uf in enumerate(np.linspace(0.0, 1.0, 13)):
            z_base = 1.05 + 1.55 * uf
            z_top = 0.55 + 1.45 * uf
            y_base = 4.98 - 0.06 * uf
            y_top = 5.60 - 0.38 * ((uf - 0.35) ** 2) - 0.28 * uf
            P_cr[r, c] = np.array([0.0, y_base + (y_top - y_base) * vf, z_base + (z_top - z_base) * vf])
    acc.add_double_sheet(P_cr, "Head", "quetzal_fuzz_crest", sub_v=(0.54, 0.75), thick=0.024)
    for s in (-1.0, 1.0):
        acc.add_ellipsoid((s * 0.16, 4.98, 1.48), (0.040, 0.042, 0.052), "Head", "br_hdw_eyes", sub_v=(0.52, 0.98), n_lat=8, n_lon=12)

    # Wings: humerus -> forearm -> grounded wrist knuckle (3 small claws at y=0) -> giant swept wing-finger + continuous patagium!
    for s, tag in ((1.0, "WingL"), (-1.0, "WingR")):
        sh = jmap[f"{tag}_Shoulder"]
        el = jmap[f"{tag}_Elbow"]
        wr = jmap[f"{tag}_Wrist"]
        f1 = jmap[f"{tag}_Finger1"]
        f2 = jmap[f"{tag}_Finger2"]
        f_tip = np.array([s * 1.78, 5.12, -3.12])
        spar_pts = catmull_rom([sh, el, wr, f1, f2, f_tip], 34)
        spar_r = catmull_rom([[0.15, 0.16], [0.11, 0.11], [0.085, 0.085], [0.062, 0.062], [0.038, 0.038], [0.012, 0.012]], 34)
        w_chain = ["Chest", f"{tag}_Shoulder", f"{tag}_Elbow", f"{tag}_Wrist", f"{tag}_Finger1", f"{tag}_Finger2"]
        acc.add_tube(spar_pts, spar_r, lambda u, wc=w_chain: chain_w(u, wc), "quetzal_fuzz_crest", sub_v=(0.04, 0.48), n_seg=16)

        # 3 small manus claws planted at y=0.00
        for k_c, (ox, oz) in enumerate(((-0.07, 0.28), (0.02, 0.32), (0.11, 0.24))):
            c_end = np.array([wr[0] + s * ox, 0.018, wr[2] + oz])
            acc.add_tube([wr, 0.5 * (wr + c_end) + np.array([0, 0.03, 0]), c_end],
                         [[0.036, 0.036], [0.022, 0.022], [0.006, 0.006]],
                         f"{tag}_Wrist", "br_gossamer_glow", sub_v=(0.76, 0.98), n_seg=7)

        # Continuous multi-bone patagium sheet from lateral torso/hip out to wing spar (`0` tears in any pose!)
        nr_m, nc_m = 16, 26
        P_mem = np.zeros((nr_m, nc_m, 3), dtype=np.float64)
        W_mem = []
        body_edge = catmull_rom([
            [s * 0.38, 2.52,  0.38],
            [s * 0.40, 2.20, -0.35],
            [s * 0.30, 1.82, -1.08],
            [s * 0.32, 1.25, -1.24],
        ], nc_m)
        outer_edge = catmull_rom([sh, el, wr, f1, f2, f_tip], nc_m)
        for r in range(nr_m):
            vf = r / float(nr_m - 1)  # 0 at wing-spar leading edge -> 1 at trailing/body edge
            rw = []
            for c in range(nc_m):
                uf = c / float(nc_m - 1)
                sag = 0.10 * math.sin(math.pi * vf) * (1.0 - 0.4 * uf)
                P_mem[r, c] = outer_edge[c] * (1.0 - vf) + body_edge[c] * vf - np.array([0.0, sag, 0.0])
                w_out = chain_w(uf, [f"{tag}_Shoulder", f"{tag}_Elbow", f"{tag}_Wrist", f"{tag}_Finger1", f"{tag}_Finger2"])
                w_in = chain_w(uf, ["Chest", "Spine", "Pelvis", f"Back{'L' if s > 0 else 'R'}_Upper"])
                rw.append(blend_w(w_out, w_in, vf ** 1.35))
            W_mem.append(rw)
        wacc.add_single_sheet(P_mem, W_mem, "quetzal_patagium", flip=(s < 0))

    # Hindlegs
    for s, pre in ((1.0, "BackL"), (-1.0, "BackR")):
        acc.add_jointed_limb(
            [jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Foot"]],
            [(0.15, 0.17), (0.095, 0.10), (0.065, 0.065)],
            [f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Foot"], "Pelvis",
            "quetzal_fuzz_crest", sub_v=(0.05, 0.46), n_seg=16, sub_per_seg=8,
            foot_r=(0.10, 0.05, 0.22), n_claws=4, claw_len=0.14
        )

    # Cultural Tack Slots
    t_mav = SkinnedBuilder(bnames, map_br_uv)
    add_saddle_frame_and_pads(t_mav, (0.0, 2.74, 0.02), 0.47, 0.48, 0.92,
                              lambda s: chain_w(0.5, ["Spine", "Chest"]), "br_leather_claw", (0.02, 0.50))
    for s in (-1.0, 1.0):
        # Twin javelin quivers + Paramount feathered pennant poles
        t_mav.add_tube([[s * 0.48, 2.52, -0.25], [s * 0.52, 2.96, -0.58]], [[0.065, 0.065], [0.075, 0.075]],
                       "Spine", "br_ironwood_cane", (0.54, 0.96), n_seg=8)
        for j_i in range(3):
            t_mav.add_tube([[s * 0.52, 2.94, -0.56 + 0.03 * j_i], [s * 0.56, 3.45, -0.82 + 0.04 * j_i]],
                           [[0.012, 0.012], [0.005, 0.005]], "Spine", "br_ironwood_cane", (0.04, 0.46), n_seg=5)
    t_mav.add_torus((0.0, 2.66, 0.56), (0.0, 0.4, 1.0), 0.36, 0.028, "Chest", "br_gossamer_glow", (0.02, 0.44), n_maj=12)

    t_sct = SkinnedBuilder(bnames, map_br_uv)
    add_saddle_frame_and_pads(t_sct, (0.0, 2.74, 0.02), 0.46, 0.47, 0.74,
                              "Spine", "br_gossamer_glow", (0.02, 0.44))
    for s in (-1.0, 1.0):
        t_sct.add_box((s * 0.48, 2.50, -0.14), (0.07, 0.14, 0.18), "Spine", "br_leather_claw", (0.02, 0.50))
        t_sct.add_torus((s * 0.46, 2.48, 0.24), (1.0, 0.0, 0.0), 0.11, 0.028, "Chest", "br_gossamer_glow", (0.02, 0.44))

    return finalize_species_package(
        "br_quetzalcoatlus", "flyer_pterosaur", bones, acc, wacc,
        {"Slot_Tack_MavParamount": t_mav, "Slot_Tack_SkyScout": t_sct},
        ["Socket_Rider"], target_L=7.50, target_H=5.60,
        clips=FLYER_CLIPS, flying=True, stride_mps=5.20
    )


def build_br_wingclaw_archaeopteryx() -> Dict:
    """2. `br_wingclaw_archaeopteryx` (7.50 x 3.70 m feathered wing-claw flyer)."""
    bones = [
        ("Pelvis",        None,             ( 0.00, 1.72, -0.45)),
        ("Spine",         "Pelvis",         ( 0.00, 1.98,  0.15)),
        ("Chest",         "Spine",          ( 0.00, 2.22,  0.72)),
        ("Socket_Rider",  "Spine",          ( 0.00, 2.46,  0.22)),
        ("Neck1",         "Chest",          ( 0.00, 2.56,  1.05)),
        ("Neck2",         "Neck1",          ( 0.00, 3.02,  1.34)),
        ("Head",          "Neck2",          ( 0.00, 3.32,  1.62)),
        ("Jaw",           "Head",           ( 0.00, 3.18,  1.76)),
        ("Tail1",         "Pelvis",         ( 0.00, 1.68, -1.15)),
        ("Tail2",         "Tail1",          ( 0.00, 1.64, -2.15)),
        ("Tail3",         "Tail2",          ( 0.00, 1.60, -3.20)),
        ("Tail4",         "Tail3",          ( 0.00, 1.56, -4.35)),
        ("WingL_Shoulder","Chest",          ( 0.38, 2.20,  0.68)),
        ("WingL_Elbow",   "WingL_Shoulder", ( 1.05, 1.98,  0.22)),
        ("WingL_Wrist",   "WingL_Elbow",    ( 1.52, 2.10,  0.62)),
        ("WingL_Finger1", "WingL_Wrist",    ( 2.15, 1.92, -0.35)),
        ("WingR_Shoulder","Chest",          (-0.38, 2.20,  0.68)),
        ("WingR_Elbow",   "WingR_Shoulder", (-1.05, 1.98,  0.22)),
        ("WingR_Wrist",   "WingR_Elbow",    (-1.52, 2.10,  0.62)),
        ("WingR_Finger1", "WingR_Wrist",    (-2.15, 1.92, -0.35)),
        ("BackL_Upper",   "Pelvis",         ( 0.32, 1.66, -0.45)),
        ("BackL_Lower",   "BackL_Upper",    ( 0.34, 0.92, -0.72)),
        ("BackL_Foot",    "BackL_Lower",    ( 0.34, 0.08, -0.52)),
        ("BackR_Upper",   "Pelvis",         (-0.32, 1.66, -0.45)),
        ("BackR_Lower",   "BackR_Upper",    (-0.34, 0.92, -0.72)),
        ("BackR_Foot",    "BackR_Lower",    (-0.34, 0.08, -0.52)),
    ]
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2]) for b in bones}
    acc = SkinnedBuilder(bnames, map_br_uv)
    wacc = SkinnedBuilder(bnames, map_br_wing_uv)

    # Feathered body + S-curved neck + long bony tail shaft
    body_c = catmull_rom([
        [0.0, 1.54, -4.85, 0.03, 0.03],
        [0.0, 1.58, -3.50, 0.08, 0.08],
        [0.0, 1.64, -2.10, 0.14, 0.15],
        [0.0, 1.72, -0.95, 0.28, 0.30],
        [0.0, 1.96, -0.05, 0.42, 0.46],
        [0.0, 2.22,  0.72, 0.40, 0.44],
        [0.0, 2.62,  1.10, 0.24, 0.26],
        [0.0, 3.08,  1.40, 0.19, 0.20],
        [0.0, 3.34,  1.68, 0.20, 0.21],
        [0.0, 3.26,  2.38, 0.065, 0.075],
    ], 48)
    b_chain = ["Tail4", "Tail3", "Tail2", "Tail1", "Pelvis", "Spine", "Chest", "Neck1", "Neck2", "Head"]
    acc.add_tube(body_c[:, :3], body_c[:, 3:5], lambda s: chain_w(s, b_chain), "archae_plumage", sub_v=(0.02, 0.48), n_seg=26)

    # Toothed lower jaw + rust head crest + eyes
    acc.add_tube([[0.0, 3.18, 1.72], [0.0, 3.15, 2.30]], [[0.09, 0.06], [0.04, 0.03]], "Jaw", "archae_plumage", (0.80, 0.98), n_seg=12)
    for s in (-1.0, 1.0):
        acc.add_ellipsoid((s * 0.15, 3.38, 1.82), (0.038, 0.038, 0.046), "Head", "br_hdw_eyes", (0.52, 0.98), n_lat=8, n_lon=10)
        for k_t in range(4):
            tz = 1.92 + k_t * 0.10
            acc.add_tube([[s * 0.06, 3.23, tz], [s * 0.055, 3.17, tz]], [[0.012, 0.012], [0.002, 0.002]],
                         "Head", "br_gossamer_glow", (0.76, 0.98), n_seg=5)
    P_crest = np.zeros((6, 9, 3), dtype=np.float64)
    for r, vf in enumerate(np.linspace(0.0, 1.0, 6)):
        for c, uf in enumerate(np.linspace(0.0, 1.0, 9)):
            P_crest[r, c] = np.array([0.0, 3.44 + (0.28 - 0.16 * uf) * vf, 1.82 - 0.65 * uf - 0.25 * vf])
    acc.add_double_sheet(P_crest, "Head", "archae_plumage", (0.54, 0.78), thick=0.018)

    # Frond-feathered archaeopteryx tail vane (`wacc` alpha-feathered!)
    for s in (-1.0, 1.0):
        P_tv = np.zeros((8, 18, 3), dtype=np.float64)
        W_tv = []
        for r, vf in enumerate(np.linspace(0.0, 1.0, 8)):
            rw = []
            for c, uf in enumerate(np.linspace(0.0, 1.0, 18)):
                z_p = -1.05 - 3.95 * uf
                w_span = (0.14 + 0.56 * math.sin(math.pi * min(1.0, uf * 1.12))) * vf
                P_tv[r, c] = np.array([s * (0.05 + w_span), 1.66 - 0.10 * uf - 0.03 * vf, z_p - 0.28 * vf])
                rw.append(chain_w(uf, ["Tail1", "Tail2", "Tail3", "Tail4"]))
            W_tv.append(rw)
        wacc.add_single_sheet(P_tv, W_tv, "archae_flight_vane", flip=(s < 0))

    # Wings + 3 raptorial wing-claws per wrist + layered primary/secondary flight vanes
    for s, tag in ((1.0, "WingL"), (-1.0, "WingR")):
        sh, el, wr, fg = jmap[f"{tag}_Shoulder"], jmap[f"{tag}_Elbow"], jmap[f"{tag}_Wrist"], jmap[f"{tag}_Finger1"]
        tip = np.array([s * 2.55, 1.78, -1.15])
        w_sp = catmull_rom([sh, el, wr, fg, tip], 28)
        w_rd = catmull_rom([[0.13, 0.14], [0.095, 0.10], [0.072, 0.075], [0.048, 0.05], [0.016, 0.016]], 28)
        wc = ["Chest", f"{tag}_Shoulder", f"{tag}_Elbow", f"{tag}_Wrist", f"{tag}_Finger1"]
        acc.add_tube(w_sp, w_rd, lambda u, c_l=wc: chain_w(u, c_l), "archae_plumage", (0.04, 0.48), n_seg=14)
        # 3 grasping wing-claws on Wrist!
        for k_c in range(3):
            c0 = wr + np.array([s * 0.06 * k_c, 0.02, 0.06 - 0.04 * k_c])
            c1 = c0 + np.array([s * 0.10, -0.06, 0.30 - 0.03 * k_c])
            acc.add_tube([c0, 0.5 * (c0 + c1) + np.array([0, 0.03, 0]), c1],
                         [[0.028, 0.028], [0.018, 0.018], [0.005, 0.005]],
                         f"{tag}_Wrist", "br_gossamer_glow", (0.76, 0.98), n_seg=7)
        # Primary/secondary flight feather sheet (continuous across Shoulder..Finger1 + flank!)
        nr_w, nc_w = 14, 24
        P_wv = np.zeros((nr_w, nc_w, 3), dtype=np.float64)
        W_wv = []
        lead = catmull_rom([sh, el, wr, fg, tip], nc_w)
        trail = catmull_rom([
            [s * 0.38, 1.98, -0.25],
            [s * 1.12, 1.62, -0.95],
            [s * 1.75, 1.64, -1.18],
            [s * 2.32, 1.62, -1.68],
            [s * 2.58, 1.70, -1.55],
        ], nc_w)
        for r in range(nr_w):
            vf = r / float(nr_w - 1)
            rw = []
            for c in range(nc_w):
                uf = c / float(nc_w - 1)
                P_wv[r, c] = lead[c] * (1.0 - vf) + trail[c] * vf
                w_o = chain_w(uf, [f"{tag}_Shoulder", f"{tag}_Elbow", f"{tag}_Wrist", f"{tag}_Finger1"])
                w_i = chain_w(min(1.0, uf * 1.5), ["Chest", "Spine", f"{tag}_Elbow", f"{tag}_Wrist"])
                rw.append(blend_w(w_o, w_i, vf * (1.0 - 0.7 * uf)))
            W_wv.append(rw)
        wacc.add_single_sheet(P_wv, W_wv, "archae_flight_vane", flip=(s < 0))

    # Feathered thighs + scaled shanks + raptorial feet
    for pre in ("BackL", "BackR"):
        acc.add_jointed_limb(
            [jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Foot"]],
            [(0.20, 0.24), (0.10, 0.11), (0.065, 0.065)],
            [f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Foot"], "Pelvis",
            "archae_plumage", (0.52, 0.96), n_seg=16, sub_per_seg=8,
            foot_r=(0.11, 0.055, 0.24), n_claws=4, claw_len=0.16
        )

    # `Slot_Tack_PinnacleLance`
    t_pin = SkinnedBuilder(bnames, map_br_uv)
    add_saddle_frame_and_pads(t_pin, (0.0, 2.36, 0.22), 0.42, 0.45, 0.86, "Spine", "br_leather_claw", (0.02, 0.50))
    # Couched sky-lance rest socket + moulted rust feather pennons
    t_pin.add_tube([[0.44, 2.18, 0.10], [0.48, 2.28, 0.68]], [[0.055, 0.055], [0.068, 0.068]],
                   "Chest", "br_ironwood_cane", (0.02, 0.48), n_seg=8)
    t_pin.add_torus((0.0, 2.18, 0.82), (0.0, 0.3, 1.0), 0.38, 0.026, "Chest", "br_leather_claw", (0.02, 0.50), n_maj=12)

    return finalize_species_package(
        "br_wingclaw_archaeopteryx", "flyer_archae", bones, acc, wacc,
        {"Slot_Tack_PinnacleLance": t_pin}, ["Socket_Rider"],
        target_L=7.50, target_H=3.70, clips=FLYER_CLIPS, flying=True, stride_mps=4.60
    )


def build_br_nightwing_bat() -> Dict:
    """3. `br_nightwing_bat` (2.60 x 2.20 m giant echolocating cave-bat)."""
    bones = [
        ("Pelvis",        None,             ( 0.00, 0.72, -0.68)),
        ("Spine",         "Pelvis",         ( 0.00, 0.96, -0.12)),
        ("Chest",         "Spine",          ( 0.00, 1.18,  0.38)),
        ("Socket_Rider",  "Spine",          ( 0.00, 1.42,  0.04)),
        ("Neck1",         "Chest",          ( 0.00, 1.32,  0.64)),
        ("Head",          "Neck1",          ( 0.00, 1.48,  0.88)),
        ("Jaw",           "Head",           ( 0.00, 1.34,  1.00)),
        ("EarL",          "Head",           ( 0.18, 1.66,  0.84)),
        ("EarR",          "Head",           (-0.18, 1.66,  0.84)),
        ("WingL_Shoulder","Chest",          ( 0.42, 1.18,  0.34)),
        ("WingL_Elbow",   "WingL_Shoulder", ( 0.96, 1.56, -0.24)),
        ("WingL_Wrist",   "WingL_Elbow",    ( 1.04, 0.14,  0.48)),
        ("WingL_Finger1", "WingL_Wrist",    ( 1.42, 1.38, -0.45)),
        ("WingL_Finger2", "WingL_Wrist",    ( 1.28, 1.18, -0.82)),
        ("WingR_Shoulder","Chest",          (-0.42, 1.18,  0.34)),
        ("WingR_Elbow",   "WingR_Shoulder", (-0.96, 1.56, -0.24)),
        ("WingR_Wrist",   "WingR_Elbow",    (-1.04, 0.14,  0.48)),
        ("WingR_Finger1", "WingR_Wrist",    (-1.42, 1.38, -0.45)),
        ("WingR_Finger2", "WingR_Wrist",    (-1.28, 1.18, -0.82)),
        ("BackL_Upper",   "Pelvis",         ( 0.24, 0.68, -0.72)),
        ("BackL_Lower",   "BackL_Upper",    ( 0.48, 0.62, -0.96)),
        ("BackL_Foot",    "BackL_Lower",    ( 0.50, 0.06, -1.16)),
        ("BackR_Upper",   "Pelvis",         (-0.24, 0.68, -0.72)),
        ("BackR_Lower",   "BackR_Upper",    (-0.48, 0.62, -0.96)),
        ("BackR_Foot",    "BackR_Lower",    (-0.50, 0.06, -1.16)),
    ]
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2]) for b in bones}
    acc = SkinnedBuilder(bnames, map_br_uv)
    wacc = SkinnedBuilder(bnames, map_br_wing_uv)

    # Deep barrel chest + furry bat torso + lupine echolocating head + horseshoe nose-leaf
    b_pts = catmull_rom([
        [0.0, 0.60, -1.12, 0.14, 0.14],
        [0.0, 0.76, -0.68, 0.36, 0.34],
        [0.0, 1.00, -0.10, 0.46, 0.44],
        [0.0, 1.22,  0.38, 0.52, 0.48],
        [0.0, 1.36,  0.66, 0.30, 0.29],
        [0.0, 1.48,  0.94, 0.27, 0.26],
        [0.0, 1.42,  1.26, 0.13, 0.12],
    ], 40)
    acc.add_tube(b_pts[:, :3], b_pts[:, 3:5],
                 lambda s: chain_w(s, ["Pelvis", "Pelvis", "Spine", "Chest", "Neck1", "Head", "Head"]),
                 "bat_pelage", (0.02, 0.54), n_seg=26)
    acc.add_tube([[0.0, 1.34, 0.96], [0.0, 1.30, 1.22]], [[0.11, 0.07], [0.06, 0.04]], "Jaw", "bat_pelage", (0.02, 0.54), n_seg=12)
    # Sculpted horseshoe nose-leaf
    acc.add_ellipsoid((0.0, 1.50, 1.29), (0.065, 0.11, 0.025), "Head", "bat_pelage", (0.60, 0.96), n_lat=8, n_lon=12, rot3=rot_x(-0.25))
    for s in (-1.0, 1.0):
        acc.add_ellipsoid((s * 0.16, 1.52, 1.06), (0.036, 0.036, 0.036), "Head", "br_hdw_eyes", (0.52, 0.98), n_lat=8, n_lon=10)
        # Tall ribbed radar ears (`EarL`/`EarR` reaching H=2.20m!)
        eb = "EarL" if s > 0 else "EarR"
        P_ear = np.zeros((10, 9, 3), dtype=np.float64)
        for r, vf in enumerate(np.linspace(0.0, 1.0, 10)):
            for c, uf in enumerate(np.linspace(-1.0, 1.0, 9)):
                w_e = 0.18 * math.sin(math.pi * (0.12 + 0.82 * vf))
                cup = 0.06 * (1.0 - uf * uf) * math.sin(math.pi * vf)
                P_ear[r, c] = np.array([
                    s * (0.18 + 0.16 * vf + uf * w_e * 0.65),
                    1.60 + 0.60 * vf,
                    0.84 - 0.06 * vf + cup + s * uf * w_e * 0.25,
                ])
        acc.add_double_sheet(P_ear, eb, "bat_pelage", (0.60, 0.98), thick=0.014)

    # Bat forelimbs, thumb claw at y=0, 3 wing digits & continuous patagium + uropatagium!
    for s, tag in ((1.0, "WingL"), (-1.0, "WingR")):
        sh, el, wr = jmap[f"{tag}_Shoulder"], jmap[f"{tag}_Elbow"], jmap[f"{tag}_Wrist"]
        fg1, fg2 = jmap[f"{tag}_Finger1"], jmap[f"{tag}_Finger2"]
        arm_c = catmull_rom([sh, el, wr], 20)
        arm_r = catmull_rom([[0.12, 0.12], [0.085, 0.085], [0.062, 0.062]], 20)
        acc.add_tube(arm_c, arm_r, lambda u, t=tag: chain_w(u, ["Chest", f"{t}_Shoulder", f"{t}_Elbow", f"{t}_Wrist"]),
                     "bat_pelage", (0.04, 0.52), n_seg=14)
        # Hooked thumb claw planted at y=0
        acc.add_tube([wr, wr + np.array([s * 0.04, -0.06, 0.14]), np.array([wr[0] + s * 0.06, 0.015, wr[2] + 0.26])],
                     [[0.040, 0.040], [0.024, 0.024], [0.006, 0.006]], f"{tag}_Wrist", "br_gossamer_glow", (0.76, 0.98), n_seg=8)
        # Elongated metacarpal/phalangeal finger spars
        for fb_nm, f_end in ((f"{tag}_Finger1", fg1), (f"{tag}_Finger2", fg2)):
            acc.add_tube([wr, 0.5 * (wr + f_end), f_end], [[0.036, 0.036], [0.024, 0.024], [0.010, 0.010]],
                         lambda u, tw_b=tag, fn_b=fb_nm: chain_w(u, [f"{tw_b}_Wrist", fn_b]),
                         "bat_pelage", (0.60, 0.96), n_seg=10)
        # Continuous bat patagium grid spanning Chest/Spine/Pelvis/Ankle -> Shoulder/Elbow/Wrist/Finger1/Finger2
        nr_m, nc_m = 16, 26
        P_bm = np.zeros((nr_m, nc_m, 3), dtype=np.float64)
        W_bm = []
        outer = catmull_rom([sh, el, wr, fg1, fg2, jmap[f"Back{'L' if s > 0 else 'R'}_Foot"]], nc_m)
        inner = catmull_rom([
            [s * 0.40, 1.16,  0.32],
            [s * 0.42, 0.96, -0.12],
            [s * 0.34, 0.72, -0.68],
            [s * 0.46, 0.62, -0.96],
            [0.0,      0.48, -1.18],
        ], nc_m)
        for r in range(nr_m):
            vf = r / float(nr_m - 1)
            rw = []
            for c in range(nc_m):
                uf = c / float(nc_m - 1)
                P_bm[r, c] = outer[c] * (1.0 - vf) + inner[c] * vf
                wo = chain_w(uf, [f"{tag}_Shoulder", f"{tag}_Elbow", f"{tag}_Wrist", f"{tag}_Finger1", f"{tag}_Finger2", f"Back{'L' if s > 0 else 'R'}_Foot"])
                wi = chain_w(uf, ["Chest", "Spine", "Pelvis", f"Back{'L' if s > 0 else 'R'}_Lower", "Pelvis"])
                rw.append(blend_w(wo, wi, vf ** 1.25))
            W_bm.append(rw)
        wacc.add_single_sheet(P_bm, W_bm, "bat_patagium", flip=(s < 0))

    # Hindlegs
    for pre in ("BackL", "BackR"):
        acc.add_jointed_limb(
            [jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Foot"]],
            [(0.11, 0.12), (0.075, 0.08), (0.05, 0.05)],
            [f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Foot"], "Pelvis",
            "bat_pelage", (0.04, 0.52), n_seg=14, sub_per_seg=8,
            foot_r=(0.08, 0.04, 0.16), n_claws=4, claw_len=0.11
        )

    # `Slot_Tack_CaveHarness` (with zero-electric bioluminescent glow-fungus cresset pods!)
    t_cav = SkinnedBuilder(bnames, map_br_uv)
    add_saddle_frame_and_pads(t_cav, (0.0, 1.32, 0.04), 0.45, 0.42, 0.62, "Spine", "br_leather_claw", (0.02, 0.50))
    for s in (-1.0, 1.0):
        # Twin caged bioluminescent glow-fungus cresset pods on chest harness
        t_cav.add_ellipsoid((s * 0.46, 1.18, 0.44), (0.065, 0.085, 0.065), "Chest", "br_gossamer_glow", (0.50, 0.72), n_lat=8, n_lon=10)
        t_cav.add_torus((s * 0.46, 1.18, 0.44), (0.0, 1.0, 0.0), 0.072, 0.014, "Chest", "br_ironwood_cane", (0.02, 0.48), n_maj=10)

    return finalize_species_package(
        "br_nightwing_bat", "flyer_bat", bones, acc, wacc,
        {"Slot_Tack_CaveHarness": t_cav}, ["Socket_Rider"],
        target_L=2.60, target_H=2.20, clips=FLYER_CLIPS, flying=True, stride_mps=4.20
    )


def build_br_giant_dragonfly() -> Dict:
    """4. `br_giant_dragonfly` (6.90 x 1.90 m iridescent 4-wing skimmer w/ articulated wing-root pivots)."""
    bones = [
        ("Thorax",      None,          ( 0.00, 1.12,  0.85)),
        ("Socket_Rider","Thorax",      ( 0.00, 1.66,  0.78)),
        ("Head",        "Thorax",      ( 0.00, 1.18,  1.88)),
        ("Jaw",         "Head",        ( 0.00, 0.96,  2.14)),
        ("Abd1",        "Thorax",      ( 0.00, 1.08,  0.02)),
        ("Abd2",        "Abd1",        ( 0.00, 1.04, -1.05)),
        ("Abd3",        "Abd2",        ( 0.00, 1.00, -2.18)),
        ("Abd4",        "Abd3",        ( 0.00, 0.96, -3.32)),
        ("Abd5",        "Abd4",        ( 0.00, 0.94, -4.48)),
        # 4 independent articulated wing-root pivots + mid-span flex bones!
        ("WingFL_Root", "Thorax",      ( 0.36, 1.54,  1.24)),
        ("WingFL_Tip",  "WingFL_Root", ( 1.95, 1.62,  1.52)),
        ("WingFR_Root", "Thorax",      (-0.36, 1.54,  1.24)),
        ("WingFR_Tip",  "WingFR_Root", (-1.95, 1.62,  1.52)),
        ("WingHL_Root", "Thorax",      ( 0.36, 1.50,  0.52)),
        ("WingHL_Tip",  "WingHL_Root", ( 1.85, 1.56,  0.22)),
        ("WingHR_Root", "Thorax",      (-0.36, 1.50,  0.52)),
        ("WingHR_Tip",  "WingHR_Root", (-1.85, 1.56,  0.22)),
        # 6 spiny raptorial/perching legs
        ("LegFL_Upper", "Thorax",      ( 0.34, 0.82,  1.42)),
        ("LegFL_Foot",  "LegFL_Upper", ( 0.78, 0.04,  1.58)),
        ("LegFR_Upper", "Thorax",      (-0.34, 0.82,  1.42)),
        ("LegFR_Foot",  "LegFR_Upper", (-0.78, 0.04,  1.58)),
        ("LegML_Upper", "Thorax",      ( 0.38, 0.80,  0.96)),
        ("LegML_Foot",  "LegML_Upper", ( 0.92, 0.04,  0.92)),
        ("LegMR_Upper", "Thorax",      (-0.38, 0.80,  0.96)),
        ("LegMR_Foot",  "LegMR_Upper", (-0.92, 0.04,  0.92)),
        ("LegBL_Upper", "Thorax",      ( 0.36, 0.78,  0.48)),
        ("LegBL_Foot",  "LegBL_Upper", ( 0.88, 0.04,  0.18)),
        ("LegBR_Upper", "Thorax",      (-0.36, 0.78,  0.48)),
        ("LegBR_Foot",  "LegBR_Upper", (-0.88, 0.04,  0.18)),
    ]
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2]) for b in bones}
    acc = SkinnedBuilder(bnames, map_br_uv)
    wacc = SkinnedBuilder(bnames, map_br_wing_uv)

    # Armored synthorax + prothorax + head + wrap-around compound eyes + 8-ring segmented abdomen + claspers
    acc.add_ellipsoid((0.0, 1.16, 0.88), (0.52, 0.56, 0.88), "Thorax", "dragonfly_chitin", (0.02, 0.56), n_lat=18, n_lon=24, rot3=rot_x(0.14))
    acc.add_ellipsoid((0.0, 1.18, 1.94), (0.36, 0.32, 0.30), "Head", "dragonfly_chitin", (0.02, 0.56), n_lat=12, n_lon=16)
    for s in (-1.0, 1.0):
        acc.add_ellipsoid((s * 0.28, 1.26, 2.04), (0.29, 0.28, 0.29), "Head", "dragonfly_chitin", (0.60, 0.80), n_lat=14, n_lon=18)
        acc.add_tube([[s * 0.16, 0.98, 2.12], [s * 0.05, 0.88, 2.34]], [[0.07, 0.05], [0.02, 0.015]], "Jaw", "dragonfly_chitin", (0.84, 0.98), n_seg=8)

    # Segmented pinched chitin abdomen rings (`Abd1..Abd5`)
    abd_pts = []
    abd_rads = []
    for k in range(36):
        u = k / 35.0
        z = 0.12 - 4.88 * u
        y = 1.08 - 0.16 * u + 0.03 * math.sin(u * math.pi)
        pinch = 1.0 - 0.18 * (math.sin(u * 7.0 * math.pi) ** 8)
        r_base = (0.29 - 0.17 * u) * pinch
        abd_pts.append([0.0, y, z])
        abd_rads.append([r_base, r_base * 0.95])
    acc.add_tube(abd_pts, abd_rads, lambda s: chain_w(s, ["Thorax", "Abd1", "Abd2", "Abd3", "Abd4", "Abd5"]),
                 "dragonfly_chitin", (0.02, 0.56), n_seg=20)
    for s in (-1.0, 1.0):
        acc.add_tube([[s * 0.06, 0.92, -4.72], [s * 0.14, 0.90, -5.08]], [[0.042, 0.036], [0.008, 0.008]],
                     "Abd5", "dragonfly_chitin", (0.84, 0.98), n_seg=7)

    # 6 Spiny Dragonfly Legs
    for ltag in ("FL", "FR", "ML", "MR", "BL", "BR"):
        s = 1.0 if "L" in ltag else -1.0
        up_p = jmap[f"Leg{ltag}_Upper"]
        ft_p = jmap[f"Leg{ltag}_Foot"]
        knee_p = np.array([s * (abs(ft_p[0]) * 1.06), 0.58, 0.5 * (up_p[2] + ft_p[2]) - 0.08])
        acc.add_jointed_limb(
            [up_p, knee_p, ft_p],
            [(0.062, 0.062), (0.046, 0.046), (0.022, 0.022)],
            [f"Leg{ltag}_Upper", f"Leg{ltag}_Foot"], "Thorax",
            "dragonfly_chitin", (0.84, 0.98), n_seg=10, sub_per_seg=6,
            foot_r=(0.035, 0.022, 0.065), n_claws=2, claw_len=0.06
        )

    # 4 Articulated Iridescent Veined Wings (`WingFL`, `WingFR`, `WingHL`, `WingHR`)
    for wtag, s, sweep, chord, span in (
        ("WingFL",  1.0,  0.38, 0.62, 3.45),
        ("WingFR", -1.0,  0.38, 0.62, 3.45),
        ("WingHL",  1.0, -0.42, 0.74, 3.25),
        ("WingHR", -1.0, -0.42, 0.74, 3.25),
    ):
        r_pos = jmap[f"{wtag}_Root"]
        # Chitin costa leading-edge spar tube
        c_end = np.array([r_pos[0] + s * span, r_pos[1] + 0.10, r_pos[2] + sweep])
        acc.add_tube(catmull_rom([r_pos, 0.5 * (r_pos + c_end) + np.array([0, 0.02, 0.10]), c_end], 14),
                     catmull_rom([[0.042, 0.032], [0.024, 0.020], [0.006, 0.006]], 14),
                     lambda u, wt=wtag: chain_w(u, [f"{wt}_Root", f"{wt}_Tip"]),
                     "dragonfly_chitin", (0.02, 0.56), n_seg=8)
        # Rectangular UV grid warped slightly to wing planform so `insect_vein_wing` alpha silhouette clips cleanly!
        nr_w, nc_w = 12, 22
        P_w = np.zeros((nr_w, nc_w, 3), dtype=np.float64)
        W_w = []
        for r in range(nr_w):
            vf = r / float(nr_w - 1)  # 0 = leading edge, 1 = trailing edge
            rw = []
            for c in range(nc_w):
                uf = c / float(nc_w - 1)  # 0 = wing root, 1 = wing tip
                camber = 0.035 * math.sin(math.pi * vf) * math.sin(math.pi * uf)
                P_w[r, c] = np.array([
                    r_pos[0] + s * span * uf,
                    r_pos[1] + 0.10 * uf + camber,
                    r_pos[2] + sweep * uf + (0.48 - vf) * chord,
                ])
                rw.append(chain_w(uf, [f"{wtag}_Root", f"{wtag}_Tip"]))
            W_w.append(rw)
        wacc.add_single_sheet(P_w, W_w, "insect_vein_wing", flip=(s < 0))

    # `Slot_Tack_ReedSkimmer`
    t_skm = SkinnedBuilder(bnames, map_br_uv)
    add_saddle_frame_and_pads(t_skm, (0.0, 1.58, 0.78), 0.44, 0.46, 0.62, "Thorax", "br_ironwood_cane", (0.54, 0.96))
    t_skm.add_box((0.0, 1.76, 1.08), (0.18, 0.11, 0.06), "Thorax", "br_gossamer_glow", (0.76, 0.98), rot3=rot_x(-0.4))
    for s in (-1.0, 1.0):
        t_skm.add_tube([[s * 0.44, 1.32, 0.58], [s * 0.48, 1.56, 0.12]], [[0.055, 0.055], [0.062, 0.062]],
                       "Thorax", "br_ironwood_cane", (0.54, 0.96), n_seg=8)

    return finalize_species_package(
        "br_giant_dragonfly", "flyer_dragonfly", bones, acc, wacc,
        {"Slot_Tack_ReedSkimmer": t_skm}, ["Socket_Rider"],
        target_L=6.90, target_H=1.90, clips=FLYER_CLIPS, flying=True, stride_mps=6.40
    )


def build_br_giant_spider() -> Dict:
    """5. `br_giant_spider` (6.60 x 3.70 m 8-legged canopy silk-spinner)."""
    bones = [
        ("Cephalothorax", None,             ( 0.00, 1.48,  1.15)),
        ("Socket_Rider",  "Cephalothorax",  ( 0.00, 2.16,  0.92)),
        ("Head",          "Cephalothorax",  ( 0.00, 1.42,  2.12)),
        ("CheliceraL",    "Head",           ( 0.24, 1.24,  2.42)),
        ("CheliceraR",    "Head",           (-0.24, 1.24,  2.42)),
        ("PedipalpL",     "Head",           ( 0.42, 1.32,  2.26)),
        ("PedipalpR",     "Head",           (-0.42, 1.32,  2.26)),
        ("Abdomen1",      "Cephalothorax",  ( 0.00, 1.62, -0.25)),
        ("Abdomen2",      "Abdomen1",       ( 0.00, 1.84, -1.65)),
        ("Spinnerets",    "Abdomen2",       ( 0.00, 1.44, -3.05)),
    ]
    # 8 3-jointed arachnid legs with high knees reaching H=3.70 m!
    leg_cfg = [
        ("Leg1", 0.78,  1.78, 2.25, 3.58,  2.45, 3.05,  2.95),
        ("Leg2", 0.92,  1.32, 2.55, 3.70,  1.38, 3.35,  1.22),
        ("Leg3", 0.90,  0.86, 2.52, 3.56,  0.28, 3.30, -0.35),
        ("Leg4", 0.76,  0.42, 2.22, 3.45, -1.15, 2.95, -2.35),
    ]
    for lpre, hx, hz, kx, ky, kz, fx, fz in leg_cfg:
        for s, sd in ((1.0, "L"), (-1.0, "R")):
            bones.append((f"{lpre}{sd}_Hip",  "Cephalothorax", (s * hx, 1.46, hz)))
            bones.append((f"{lpre}{sd}_Knee", f"{lpre}{sd}_Hip", (s * kx, ky, kz)))
            bones.append((f"{lpre}{sd}_Foot", f"{lpre}{sd}_Knee", (s * fx, 0.05, fz)))

    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2]) for b in bones}
    acc = SkinnedBuilder(bnames, map_br_uv)

    # Sculpted prosoma + narrow pedicel waist + high chevron-marked opisthosoma + spinnerets
    body_pts = catmull_rom([
        [0.0, 1.38, -3.35, 0.08, 0.08],
        [0.0, 1.54, -2.85, 0.58, 0.52],
        [0.0, 1.88, -1.65, 1.18, 1.02],
        [0.0, 1.72, -0.52, 0.86, 0.74],
        [0.0, 1.46,  0.08, 0.32, 0.28],  # Pedicel waist!
        [0.0, 1.52,  0.68, 0.88, 0.54],
        [0.0, 1.54,  1.38, 0.96, 0.56],
        [0.0, 1.44,  2.18, 0.62, 0.42],
    ], 44)
    acc.add_tube(body_pts[:, :3], body_pts[:, 3:5],
                 lambda s: chain_w(s, ["Spinnerets", "Abdomen2", "Abdomen1", "Cephalothorax", "Cephalothorax", "Head"]),
                 "spider_chitin", (0.02, 0.86), n_seg=28)

    # 8 glossy ocelli eyes + chelicerae + golden venom fangs + segmented pedipalps
    eye_layout = [(0.14, 1.66, 2.34, 0.085), (0.32, 1.68, 2.24, 0.065), (0.24, 1.76, 2.12, 0.055), (0.42, 1.66, 2.08, 0.055)]
    for ex, ey, ez, er in eye_layout:
        for s in (-1.0, 1.0):
            acc.add_ellipsoid((s * ex, ey, ez), (er, er, er), "Head", "br_hdw_eyes", (0.52, 0.98), n_lat=7, n_lon=10)
    for s, sd in ((1.0, "L"), (-1.0, "R")):
        cb = f"Chelicera{sd}"
        acc.add_tube([[s * 0.24, 1.42, 2.32], [s * 0.24, 0.96, 2.48]], [[0.18, 0.16], [0.11, 0.10]], cb, "spider_chitin", (0.82, 0.98), n_seg=12)
        acc.add_tube([[s * 0.23, 0.96, 2.48], [s * 0.12, 0.62, 2.54]], [[0.065, 0.065], [0.010, 0.010]], cb, "br_gossamer_glow", (0.04, 0.44), n_seg=8)
        pb = f"Pedipalp{sd}"
        acc.add_jointed_limb(
            [[s * 0.42, 1.36, 2.22], [s * 0.64, 1.58, 2.72], [s * 0.52, 0.82, 3.05]],
            [(0.10, 0.10), (0.08, 0.08), (0.045, 0.045)], [pb, pb], "Head",
            "spider_chitin", (0.04, 0.96), n_seg=10, sub_per_seg=5
        )
        acc.add_tube([[s * 0.10, 1.38, -3.15], [s * 0.14, 1.32, -3.52]], [[0.08, 0.08], [0.02, 0.02]],
                     "Spinnerets", "spider_chitin", (0.04, 0.50), n_seg=8)

    # 8 High-Arched Spider Legs
    for lpre, *_ in leg_cfg:
        for sd in ("L", "R"):
            hp, kp, fp = jmap[f"{lpre}{sd}_Hip"], jmap[f"{lpre}{sd}_Knee"], jmap[f"{lpre}{sd}_Foot"]
            ank = 0.34 * kp + 0.66 * fp + np.array([0.0, 0.26, 0.0])
            acc.add_jointed_limb(
                [hp, kp, ank, fp],
                [(0.18, 0.18), (0.145, 0.145), (0.095, 0.095), (0.045, 0.045)],
                [f"{lpre}{sd}_Hip", f"{lpre}{sd}_Knee", f"{lpre}{sd}_Foot"], "Cephalothorax",
                "spider_chitin", (0.04, 0.98), n_seg=12, sub_per_seg=5,
                foot_r=(0.06, 0.035, 0.08), n_claws=2, claw_len=0.08
            )

    # Tack 1: `Slot_Tack_SilkWeaver`
    t_slk = SkinnedBuilder(bnames, map_br_uv)
    add_saddle_frame_and_pads(t_slk, (0.0, 2.04, 0.92), 0.86, 0.52, 0.92, "Cephalothorax", "br_gossamer_glow", (0.02, 0.44))
    for s in (-1.0, 1.0):
        # Twin Golden-Cable silk reeling drums flanked behind the pedicel!
        t_slk.add_tube([[s * 0.92, 1.98, -0.95], [s * 0.92, 1.98, -1.55]], [[0.22, 0.22], [0.22, 0.22]],
                       "Abdomen1", "br_gossamer_glow", (0.02, 0.44), n_seg=12)
        t_slk.add_torus((s * 0.92, 1.98, -0.95), (0.0, 0.0, 1.0), 0.24, 0.028, "Abdomen1", "br_ironwood_cane", (0.02, 0.48), n_maj=12)
        t_slk.add_torus((s * 0.92, 1.98, -1.55), (0.0, 0.0, 1.0), 0.24, 0.028, "Abdomen1", "br_ironwood_cane", (0.02, 0.48), n_maj=12)

    # Tack 2: `Slot_Tack_VenomPack`
    t_ven = SkinnedBuilder(bnames, map_br_uv)
    add_saddle_frame_and_pads(t_ven, (0.0, 2.04, 0.92), 0.86, 0.52, 0.88, "Cephalothorax", "br_leather_claw", (0.02, 0.50))
    for s in (-1.0, 1.0):
        for k_g in range(3):
            t_ven.add_ellipsoid((s * 0.96, 1.72, 0.62 + 0.34 * k_g), (0.14, 0.20, 0.14),
                                "Cephalothorax", "br_ironwood_cane", (0.54, 0.96), n_lat=8, n_lon=10)

    return finalize_species_package(
        "br_giant_spider", "arachnid8", bones, acc, None,
        {"Slot_Tack_SilkWeaver": t_slk, "Slot_Tack_VenomPack": t_ven}, ["Socket_Rider"],
        target_L=6.60, target_H=3.70, clips=GROUND_CLIPS, flying=False, stride_mps=2.85
    )


def build_br_ridge_raptor() -> Dict:
    """6. `br_ridge_raptor` (4.10 x 2.00 m sickle-clawed dromaeosaur)."""
    bones = [
        ("Pelvis",       None,          ( 0.00, 1.24, -0.18)),
        ("Spine",        "Pelvis",      ( 0.00, 1.28,  0.22)),
        ("Socket_Rider", "Spine",       ( 0.00, 1.56,  0.08)),
        ("Chest",        "Spine",       ( 0.00, 1.32,  0.58)),
        ("Neck1",        "Chest",       ( 0.00, 1.52,  0.84)),
        ("Neck2",        "Neck1",       ( 0.00, 1.74,  1.02)),
        ("Head",         "Neck2",       ( 0.00, 1.82,  1.24)),
        ("Jaw",          "Head",        ( 0.00, 1.70,  1.34)),
        ("ArmL",         "Chest",       ( 0.22, 1.24,  0.56)),
        ("ArmR",         "Chest",       (-0.22, 1.24,  0.56)),
        ("Tail1",        "Pelvis",      ( 0.00, 1.26, -0.68)),
        ("Tail2",        "Tail1",       ( 0.00, 1.28, -1.28)),
        ("Tail3",        "Tail2",       ( 0.00, 1.26, -1.88)),
        ("Tail4",        "Tail3",       ( 0.00, 1.22, -2.42)),
        ("BackL_Upper",  "Pelvis",      ( 0.22, 1.20, -0.18)),
        ("BackL_Lower",  "BackL_Upper", ( 0.24, 0.72,  0.04)),
        ("BackL_Tarsus", "BackL_Lower", ( 0.24, 0.36, -0.16)),
        ("BackL_Foot",   "BackL_Tarsus",( 0.24, 0.06, -0.02)),
        ("BackR_Upper",  "Pelvis",      (-0.22, 1.20, -0.18)),
        ("BackR_Lower",  "BackR_Upper", (-0.24, 0.72,  0.04)),
        ("BackR_Tarsus", "BackR_Lower", (-0.24, 0.36, -0.16)),
        ("BackR_Foot",   "BackR_Tarsus",(-0.24, 0.06, -0.02)),
    ]
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2]) for b in bones}
    acc = SkinnedBuilder(bnames, map_br_uv)

    body_c = catmull_rom([
        [0.0, 1.20, -2.52, 0.025, 0.025],
        [0.0, 1.26, -1.85, 0.075, 0.080],
        [0.0, 1.28, -1.15, 0.14, 0.16],
        [0.0, 1.26, -0.52, 0.22, 0.26],
        [0.0, 1.26, -0.05, 0.28, 0.34],
        [0.0, 1.30,  0.42, 0.25, 0.30],
        [0.0, 1.44,  0.76, 0.17, 0.20],
        [0.0, 1.72,  1.02, 0.13, 0.14],
        [0.0, 1.82,  1.28, 0.13, 0.14],
        [0.0, 1.74,  1.66, 0.055, 0.065],
    ], 52)
    b_ch = ["Tail4", "Tail3", "Tail2", "Tail1", "Pelvis", "Spine", "Chest", "Neck1", "Neck2", "Head"]
    acc.add_tube(body_c[:, :3], body_c[:, 3:5], lambda s: chain_w(s, b_ch), "raptor_feathers", (0.02, 0.52), n_seg=28)

    # Jaw + teeth + amber quill crest + tail fan + feathered forelimb wings
    acc.add_tube([[0.0, 1.69, 1.30], [0.0, 1.65, 1.63]], [[0.085, 0.05], [0.038, 0.03]], "Jaw", "raptor_feathers", (0.80, 0.98), n_seg=14)
    for s in (-1.0, 1.0):
        acc.add_ellipsoid((s * 0.10, 1.84, 1.38), (0.030, 0.030, 0.034), "Head", "br_hdw_eyes", (0.52, 0.98), n_lat=8, n_lon=10)
        for k_t in range(5):
            tz = 1.38 + k_t * 0.052
            acc.add_tube([[s * 0.055, 1.73, tz], [s * 0.052, 1.68, tz]], [[0.010, 0.010], [0.002, 0.002]],
                         "Head", "br_gossamer_glow", (0.76, 0.98), n_seg=5)
        # Folded feathered forelimbs (`ArmL`/`ArmR`) + quill fan + 3 claws
        ab = f"Arm{'L' if s > 0 else 'R'}"
        acc.add_jointed_limb(
            [[s * 0.22, 1.24, 0.56], [s * 0.28, 1.02, 0.42], [s * 0.26, 0.96, 0.72]],
            [(0.085, 0.10), (0.062, 0.065), (0.040, 0.042)], [ab, ab], "Chest",
            "raptor_feathers", (0.02, 0.52), n_seg=12, sub_per_seg=6,
            foot_r=(0.045, 0.035, 0.06), n_claws=3, claw_len=0.11
        )
        P_aw = np.zeros((5, 8, 3), dtype=np.float64)
        for r, vf in enumerate(np.linspace(0.0, 1.0, 5)):
            for c, uf in enumerate(np.linspace(0.0, 1.0, 8)):
                P_aw[r, c] = np.array([s * (0.27 + 0.03 * vf), 1.02 - 0.06 * uf - 0.26 * vf, 0.42 + 0.30 * uf - 0.20 * vf])
        acc.add_double_sheet(P_aw, ab, "raptor_feathers", (0.56, 0.76), thick=0.010)

    # Skull/nape quill crest + distal tail feather fan
    P_rc = np.zeros((6, 10, 3), dtype=np.float64)
    for r, vf in enumerate(np.linspace(0.0, 1.0, 6)):
        for c, uf in enumerate(np.linspace(0.0, 1.0, 10)):
            P_rc[r, c] = np.array([0.0, 1.88 - 0.22 * uf + (0.18 - 0.06 * uf) * vf, 1.32 - 0.48 * uf - 0.16 * vf])
    acc.add_double_sheet(P_rc, "Head", "raptor_feathers", (0.56, 0.76), thick=0.014)

    P_tf = np.zeros((7, 13, 3), dtype=np.float64)
    W_tf = []
    for r, zf in enumerate(np.linspace(-1.35, -2.54, 7)):
        uz = r / 6.0
        w_f = 0.08 + 0.24 * math.sin(math.pi * min(1.0, uz * 1.15))
        for c, xf in enumerate(np.linspace(-1.0, 1.0, 13)):
            P_tf[r, c] = np.array([xf * w_f, 1.26 - 0.05 * uz, zf])
        W_tf.append(chain_w(uz, ["Tail2", "Tail3", "Tail4"]))
    acc.add_double_sheet(P_tf, W_tf, "raptor_feathers", (0.56, 0.76), thick=0.012)

    # Bipedal legs + iconic raised Digit II sickle claw!
    for s, pre in ((1.0, "BackL"), (-1.0, "BackR")):
        acc.add_jointed_limb(
            [jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Tarsus"], jmap[f"{pre}_Foot"]],
            [(0.18, 0.24), (0.12, 0.13), (0.070, 0.075), (0.055, 0.055)],
            [f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Tarsus", f"{pre}_Foot"], "Pelvis",
            "raptor_feathers", (0.80, 0.98), n_seg=16, sub_per_seg=6,
            foot_r=(0.08, 0.045, 0.14), n_claws=2, claw_len=0.14
        )
        # Raised curved Digit II sickle claw!
        fp = jmap[f"{pre}_Foot"]
        sk_pts = catmull_rom([
            [fp[0] - s * 0.06, 0.08, fp[2] + 0.05],
            [fp[0] - s * 0.07, 0.24, fp[2] + 0.15],
            [fp[0] - s * 0.07, 0.20, fp[2] + 0.26],
            [fp[0] - s * 0.06, 0.09, fp[2] + 0.24],
        ], 10)
        sk_r = catmull_rom([[0.032, 0.032], [0.024, 0.024], [0.016, 0.016], [0.004, 0.004]], 10)
        acc.add_tube(sk_pts, sk_r, f"{pre}_Foot", "br_gossamer_glow", (0.76, 0.98), n_seg=8)

    # Tack 1: `Slot_Tack_ThreeClawWar`
    t_war = SkinnedBuilder(bnames, map_br_uv)
    add_saddle_frame_and_pads(t_war, (0.0, 1.50, 0.08), 0.29, 0.34, 0.72, "Spine", "br_leather_claw", (0.02, 0.50))
    t_war.add_tube([[0.30, 1.36, -0.18], [0.34, 1.98, -0.46]], [[0.018, 0.018], [0.010, 0.010]], "Spine", "br_ironwood_cane", (0.02, 0.48), n_seg=6)

    # Tack 2: `Slot_Cage_CauldronWild`
    t_cag = SkinnedBuilder(bnames, map_br_uv)
    add_cauldron_wild_cage(t_cag, -1.65, 1.45, 0.02, 1.96, 0.54)

    return finalize_species_package(
        "br_ridge_raptor", "biped_raptor", bones, acc, None,
        {"Slot_Tack_ThreeClawWar": t_war, "Slot_Cage_CauldronWild": t_cag}, ["Socket_Rider"],
        target_L=4.10, target_H=2.00, clips=GROUND_CLIPS, flying=False, stride_mps=2.60
    )


def build_br_arena_tiger() -> Dict:
    """7. `br_arena_tiger` (4.80 x 1.70 m hyperjungle sabercat)."""
    bones = [
        ("Pelvis",       None,          ( 0.00, 1.18, -0.98)),
        ("Spine",        "Pelvis",      ( 0.00, 1.24, -0.18)),
        ("Socket_Rider", "Spine",       ( 0.00, 1.54,  0.05)),
        ("Chest",        "Spine",       ( 0.00, 1.30,  0.65)),
        ("Neck1",        "Chest",       ( 0.00, 1.38,  1.12)),
        ("Head",         "Neck1",       ( 0.00, 1.46,  1.56)),
        ("Jaw",          "Head",        ( 0.00, 1.28,  1.68)),
        ("EarL",         "Head",        ( 0.16, 1.64,  1.46)),
        ("EarR",         "Head",        (-0.16, 1.64,  1.46)),
        ("Tail1",        "Pelvis",      ( 0.00, 1.22, -1.42)),
        ("Tail2",        "Tail1",       ( 0.00, 0.98, -1.96)),
        ("Tail3",        "Tail2",       ( 0.00, 0.72, -2.42)),
        ("FrontL_Upper", "Chest",       ( 0.25, 1.18,  0.68)),
        ("FrontL_Lower", "FrontL_Upper",( 0.26, 0.62,  0.58)),
        ("FrontL_Foot",  "FrontL_Lower",( 0.25, 0.08,  0.72)),
        ("FrontR_Upper", "Chest",       (-0.25, 1.18,  0.68)),
        ("FrontR_Lower", "FrontR_Upper",(-0.26, 0.62,  0.58)),
        ("FrontR_Foot",  "FrontR_Lower",(-0.25, 0.08,  0.72)),
        ("BackL_Upper",  "Pelvis",      ( 0.25, 1.16, -0.96)),
        ("BackL_Lower",  "BackL_Upper", ( 0.27, 0.58, -1.16)),
        ("BackL_Foot",   "BackL_Lower", ( 0.25, 0.08, -0.98)),
        ("BackR_Upper",  "Pelvis",      (-0.25, 1.16, -0.96)),
        ("BackR_Lower",  "BackR_Upper", (-0.27, 0.58, -1.16)),
        ("BackR_Foot",   "BackR_Lower", (-0.25, 0.08, -0.98)),
    ]
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2]) for b in bones}
    acc = SkinnedBuilder(bnames, map_br_uv)

    body_c = catmull_rom([
        [0.0, 0.74, -2.68, 0.045, 0.045],
        [0.0, 0.88, -2.18, 0.068, 0.068],
        [0.0, 1.22, -1.45, 0.16, 0.17],
        [0.0, 1.20, -0.95, 0.34, 0.34],
        [0.0, 1.22, -0.20, 0.35, 0.34],
        [0.0, 1.32,  0.62, 0.40, 0.42],  # Powerful machairodont shoulder hump!
        [0.0, 1.38,  1.15, 0.30, 0.32],
        [0.0, 1.46,  1.58, 0.28, 0.27],
        [0.0, 1.38,  1.98, 0.16, 0.15],
    ], 50)
    b_ch = ["Tail3", "Tail2", "Tail1", "Pelvis", "Spine", "Chest", "Neck1", "Head", "Head"]
    acc.add_tube(body_c[:, :3], body_c[:, 3:5], lambda s: chain_w(s, b_ch), "tiger_stripes", (0.02, 0.65), n_seg=28)

    # Lower jaw + cheek ruffs + ears + twin 32cm curved sabre-canines!
    acc.add_tube([[0.0, 1.27, 1.62], [0.0, 1.22, 1.94]], [[0.14, 0.08], [0.10, 0.06]], "Jaw", "tiger_stripes", (0.72, 0.98), n_seg=12)
    for s in (-1.0, 1.0):
        acc.add_ellipsoid((s * 0.24, 1.38, 1.62), (0.11, 0.12, 0.12), "Head", "tiger_stripes", (0.72, 0.98), n_lat=8, n_lon=10)
        acc.add_ellipsoid((s * 0.16, 1.50, 1.76), (0.036, 0.034, 0.034), "Head", "br_hdw_eyes", (0.52, 0.98), n_lat=8, n_lon=10)
        eb = "EarL" if s > 0 else "EarR"
        acc.add_ellipsoid((s * 0.18, 1.67, 1.46), (0.075, 0.085, 0.035), eb, "tiger_stripes", (0.02, 0.64), n_lat=8, n_lon=10)
        # Iconic curved machairodont sabre-fangs!
        fang_pts = catmull_rom([
            [s * 0.11, 1.32, 1.90],
            [s * 0.115, 1.12, 1.93],
            [s * 0.105, 0.96, 1.88],
        ], 10)
        acc.add_tube(fang_pts, catmull_rom([[0.034, 0.046], [0.024, 0.034], [0.005, 0.006]], 10),
                     "Head", "mammoth_jungle", (0.76, 0.98), n_seg=9)

    # 4 Muscular Digitigrade Sabercat Limbs
    for pre, top_b, r0 in (
        ("FrontL", "Chest",  (0.22, 0.26)),
        ("FrontR", "Chest",  (0.22, 0.26)),
        ("BackL",  "Pelvis", (0.24, 0.30)),
        ("BackR",  "Pelvis", (0.24, 0.30)),
    ):
        acc.add_jointed_limb(
            [jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Foot"]],
            [r0, (0.14, 0.15), (0.10, 0.10)],
            [f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Foot"], top_b,
            "tiger_stripes", (0.02, 0.65), n_seg=18, sub_per_seg=8,
            foot_r=(0.14, 0.07, 0.18), n_claws=4, claw_len=0.10
        )

    # Tack 1: `Slot_Tack_SabreProwler`
    t_sab = SkinnedBuilder(bnames, map_br_uv)
    add_saddle_frame_and_pads(t_sab, (0.0, 1.50, 0.05), 0.36, 0.36, 0.84, "Spine", "br_leather_claw", (0.02, 0.50))
    t_sab.add_torus((0.0, 1.32, 0.96), (0.0, 0.3, 1.0), 0.34, 0.032, "Chest", "br_leather_claw", (0.02, 0.50), n_maj=14)

    # Tack 2: `Slot_Cage_CauldronWild`
    t_cag = SkinnedBuilder(bnames, map_br_uv)
    add_cauldron_wild_cage(t_cag, -1.55, 1.75, 0.02, 1.68, 0.58)

    return finalize_species_package(
        "br_arena_tiger", "quad_feline", bones, acc, None,
        {"Slot_Tack_SabreProwler": t_sab, "Slot_Cage_CauldronWild": t_cag}, ["Socket_Rider"],
        target_L=4.80, target_H=1.70, clips=GROUND_CLIPS, flying=False, stride_mps=2.45
    )


def build_br_threehorn_tricorn() -> Dict:
    """8. `br_threehorn_tricorn` (4.50 x 2.40 m ceratopsian shield-charger)."""
    bones = [
        ("Pelvis",       None,          ( 0.00, 1.48, -0.88)),
        ("HitchSocket",  "Pelvis",      ( 0.00, 1.18, -1.62)),
        ("Spine",        "Pelvis",      ( 0.00, 1.52, -0.10)),
        ("Socket_Rider", "Spine",       ( 0.00, 2.02,  0.18)),
        ("Chest",        "Spine",       ( 0.00, 1.42,  0.72)),
        ("Neck1",        "Chest",       ( 0.00, 1.34,  1.15)),
        ("Head",         "Neck1",       ( 0.00, 1.36,  1.52)),
        ("Jaw",          "Head",        ( 0.00, 0.98,  1.88)),
        ("Tail1",        "Pelvis",      ( 0.00, 1.38, -1.42)),
        ("Tail2",        "Tail1",       ( 0.00, 1.14, -1.92)),
        ("Tail3",        "Tail2",       ( 0.00, 0.88, -2.35)),
        ("FrontL_Upper", "Chest",       ( 0.48, 1.22,  0.76)),
        ("FrontL_Lower", "FrontL_Upper",( 0.56, 0.64,  0.66)),
        ("FrontL_Foot",  "FrontL_Lower",( 0.54, 0.12,  0.78)),
        ("FrontR_Upper", "Chest",       (-0.48, 1.22,  0.76)),
        ("FrontR_Lower", "FrontR_Upper",(-0.56, 0.64,  0.66)),
        ("FrontR_Foot",  "FrontR_Lower",(-0.54, 0.12,  0.78)),
        ("BackL_Upper",  "Pelvis",      ( 0.46, 1.38, -0.88)),
        ("BackL_Lower",  "BackL_Upper", ( 0.50, 0.72, -1.04)),
        ("BackL_Foot",   "BackL_Lower", ( 0.50, 0.12, -0.92)),
        ("BackR_Upper",  "Pelvis",      (-0.46, 1.38, -0.88)),
        ("BackR_Lower",  "BackR_Upper", (-0.50, 0.72, -1.04)),
        ("BackR_Foot",   "BackR_Lower", (-0.50, 0.12, -0.92)),
    ]
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2]) for b in bones}
    acc = SkinnedBuilder(bnames, map_br_uv)

    body_c = catmull_rom([
        [0.0, 0.84, -2.42, 0.05, 0.05],
        [0.0, 1.14, -1.90, 0.18, 0.18],
        [0.0, 1.44, -1.30, 0.46, 0.48],
        [0.0, 1.56, -0.65, 0.68, 0.68],
        [0.0, 1.54,  0.08, 0.72, 0.68],
        [0.0, 1.42,  0.78, 0.60, 0.56],
        [0.0, 1.36,  1.28, 0.42, 0.44],
        [0.0, 1.24,  1.86, 0.28, 0.34],
        [0.0, 0.98,  2.26, 0.10, 0.15],
    ], 46)
    b_ch = ["Tail3", "Tail2", "Tail1", "Pelvis", "Spine", "Chest", "Neck1", "Head", "Head"]
    acc.add_tube(body_c[:, :3], body_c[:, 3:5], lambda s: chain_w(s, b_ch), "threehorn_hide", (0.02, 0.48), n_seg=26)

    # Parrot beak + nasal horn + twin long brow horns + great scalloped ocellated shield frill!
    acc.add_tube([[0.0, 0.96, 1.88], [0.0, 0.82, 2.24]], [[0.12, 0.10], [0.03, 0.04]], "Jaw", "br_gossamer_glow", (0.76, 0.98), n_seg=10)
    acc.add_tube([[0.0, 1.18, 2.02], [0.0, 1.48, 2.22]], [[0.08, 0.08], [0.015, 0.015]], "Head", "br_gossamer_glow", (0.76, 0.98), n_seg=9)
    for s in (-1.0, 1.0):
        bh = catmull_rom([[s * 0.22, 1.52, 1.62], [s * 0.30, 1.78, 2.08], [s * 0.28, 2.02, 2.48]], 14)
        acc.add_tube(bh, catmull_rom([[0.10, 0.10], [0.065, 0.065], [0.012, 0.012]], 14), "Head", "br_gossamer_glow", (0.76, 0.98), n_seg=10)
        acc.add_ellipsoid((s * 0.28, 1.40, 1.72), (0.040, 0.040, 0.044), "Head", "br_hdw_eyes", (0.52, 0.98), n_lat=8, n_lon=10)

    # Great arched ceratopsian neck-frill reaching H=2.40m + 11 epoccipital rim hornlets
    nr_f, nc_f = 10, 17
    P_fr = np.zeros((nr_f, nc_f, 3), dtype=np.float64)
    for r, rf in enumerate(np.linspace(0.12, 1.0, nr_f)):
        for c, ang in enumerate(np.linspace(-0.35, math.pi + 0.35, nc_f)):
            lx = 0.88 * rf * math.cos(ang)
            ly = 0.76 * rf * math.sin(ang)
            dish = -0.10 * (rf ** 2)
            pt = np.array([0.0, 1.66, 1.42]) + rot_x(-0.62) @ np.array([lx, ly, dish])
            P_fr[r, c] = pt
    acc.add_double_sheet(P_fr, "Head", "threehorn_hide", (0.54, 0.98), thick=0.048)
    for k_ep in range(11):
        ang = -0.25 + (math.pi + 0.50) * (k_ep / 10.0)
        p0 = np.array([0.0, 1.66, 1.42]) + rot_x(-0.62) @ np.array([0.88 * math.cos(ang), 0.76 * math.sin(ang), -0.10])
        p1 = np.array([0.0, 1.66, 1.42]) + rot_x(-0.62) @ np.array([1.01 * math.cos(ang), 0.88 * math.sin(ang), -0.11])
        acc.add_tube([p0, p1], [[0.055, 0.045], [0.010, 0.010]], "Head", "br_gossamer_glow", (0.76, 0.98), n_seg=6)

    # 4 Heavy Columnar Legs
    for pre, top_b, r0 in (
        ("FrontL", "Chest",  (0.24, 0.28)),
        ("FrontR", "Chest",  (0.24, 0.28)),
        ("BackL",  "Pelvis", (0.30, 0.36)),
        ("BackR",  "Pelvis", (0.30, 0.36)),
    ):
        acc.add_jointed_limb(
            [jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Foot"]],
            [r0, (0.18, 0.19), (0.15, 0.15)],
            [f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Foot"], top_b,
            "threehorn_hide", (0.02, 0.48), n_seg=16, sub_per_seg=7,
            foot_r=(0.20, 0.08, 0.22), n_claws=4, claw_len=0.08
        )

    # `Slot_Tack_BatteringProw`
    t_prw = SkinnedBuilder(bnames, map_br_uv)
    add_saddle_frame_and_pads(t_prw, (0.0, 2.02, 0.10), 0.70, 0.65, 1.05, "Spine", "br_leather_claw", (0.02, 0.50))
    for s in (-1.0, 1.0):
        # Armored brow-horn battering tip-caps & chest prow harness
        t_prw.add_tube([[s * 0.29, 1.86, 2.22], [s * 0.28, 2.04, 2.52]], [[0.050, 0.050], [0.016, 0.016]],
                       "Head", "br_hdw_eyes", (0.04, 0.44), n_seg=8)
    t_prw.add_torus((0.0, 1.24, 1.08), (0.0, 0.2, 1.0), 0.56, 0.045, "Chest", "br_ironwood_cane", (0.02, 0.48), n_maj=14)

    return finalize_species_package(
        "br_threehorn_tricorn", "quad_ceratops", bones, acc, None,
        {"Slot_Tack_BatteringProw": t_prw}, ["Socket_Rider", "HitchSocket"],
        target_L=4.50, target_H=2.40, clips=GROUND_CLIPS, flying=False, stride_mps=1.55
    )


def build_br_hardshell_glyptodont() -> Dict:
    """9. `br_hardshell_glyptodont` (3.50 x 1.60 m spiked-tail Doedicurus war glyptodont)."""
    bones = [
        ("Pelvis",       None,          ( 0.00, 0.82, -0.52)),
        ("Spine",        "Pelvis",      ( 0.00, 0.92,  0.02)),
        ("Socket_Rider", "Spine",       ( 0.00, 1.58,  0.04)),
        ("Chest",        "Spine",       ( 0.00, 0.84,  0.62)),
        ("Head",         "Chest",       ( 0.00, 0.68,  1.18)),
        ("Jaw",          "Head",        ( 0.00, 0.50,  1.38)),
        ("Tail1",        "Pelvis",      ( 0.00, 0.68, -1.16)),
        ("Tail2",        "Tail1",       ( 0.00, 0.58, -1.62)),
        ("TailClub",     "Tail2",       ( 0.00, 0.54, -2.06)),
        ("FrontL_Upper", "Chest",       ( 0.48, 0.72,  0.68)),
        ("FrontL_Lower", "FrontL_Upper",( 0.52, 0.36,  0.72)),
        ("FrontL_Foot",  "FrontL_Lower",( 0.54, 0.08,  0.76)),
        ("FrontR_Upper", "Chest",       (-0.48, 0.72,  0.68)),
        ("FrontR_Lower", "FrontR_Upper",(-0.52, 0.36,  0.72)),
        ("FrontR_Foot",  "FrontR_Lower",(-0.54, 0.08,  0.76)),
        ("BackL_Upper",  "Pelvis",      ( 0.48, 0.74, -0.66)),
        ("BackL_Lower",  "BackL_Upper", ( 0.54, 0.38, -0.62)),
        ("BackL_Foot",   "BackL_Lower", ( 0.54, 0.08, -0.66)),
        ("BackR_Upper",  "Pelvis",      (-0.48, 0.74, -0.66)),
        ("BackR_Lower",  "BackR_Upper", (-0.54, 0.38, -0.62)),
        ("BackR_Foot",   "BackR_Lower", (-0.54, 0.08, -0.66)),
    ]
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2]) for b in bones}
    acc = SkinnedBuilder(bnames, map_br_uv)

    # High fused rosette osteoderm dome (`nr=20, nc=44`) + rolled scalloped rim + belly!
    nr_d, nc_d = 20, 45
    P_dm = np.zeros((nr_d, nc_d, 3), dtype=np.float64)
    W_dm = []
    angs = np.linspace(0.0, TAU, nc_d); angs[-1] = 0.0
    for r, vf in enumerate(np.linspace(0.0, 1.0, nr_d)):
        hr = (math.sin(vf * 0.5 * math.pi) ** 0.74)
        rw = []
        for c, th in enumerate(angs):
            dx, dz = math.sin(th), math.cos(th)
            rim_y = 0.42 + 0.28 * (max(0.0, dz) ** 2) + 0.10 * (max(0.0, -dz) ** 2)
            py = rim_y + (1.58 - rim_y) * (math.cos(vf * 0.5 * math.pi) ** 0.88)
            px = 0.88 * hr * dx
            pz = 0.02 + 1.18 * hr * dz
            P_dm[r, c] = np.array([px, py, pz])
            uz = float(np.clip((pz + 1.16) / 2.36, 0.0, 1.0))
            rw.append(chain_w(uz, ["Pelvis", "Spine", "Chest"]))
        W_dm.append(rw)
    UV_dm = map_br_uv("glypto_rosettes",
                      np.broadcast_to(np.linspace(0.0, 1.0, nc_d)[None, :], (nr_d, nc_d)),
                      np.broadcast_to(np.linspace(0.0, 1.0, nr_d)[:, None], (nr_d, nc_d)), (0.02, 0.60))
    acc.add_grid(P_dm, UV_dm, W_dm, closed_u=True, flip=False)
    # Rolled marginal carapace rim tube + soft belly
    acc.add_tube(P_dm[-1], [[0.055, 0.048]] * nc_d, "Spine", "glypto_rosettes", (0.02, 0.60), n_seg=8, cap_start=False, cap_end=False)
    acc.add_ellipsoid((0.0, 0.68, 0.02), (0.78, 0.36, 1.08), "Spine", "glypto_rosettes", (0.66, 0.98), n_lat=12, n_lon=20)

    # Casqued head + jaw + ringed bony tail + spiked Doedicurus mace-club!
    acc.add_tube([[0.0, 0.72, 1.06], [0.0, 0.66, 1.38], [0.0, 0.52, 1.62]],
                 [[0.26, 0.26], [0.21, 0.22], [0.10, 0.12]], "Head", "glypto_rosettes", (0.66, 0.98), n_seg=16)
    acc.add_ellipsoid((0.0, 0.78, 1.36), (0.20, 0.08, 0.20), "Head", "glypto_rosettes", (0.02, 0.60), n_lat=8, n_lon=12)
    acc.add_tube([[0.0, 0.50, 1.32], [0.0, 0.45, 1.56]], [[0.12, 0.06], [0.07, 0.04]], "Jaw", "glypto_rosettes", (0.66, 0.98), n_seg=10)
    for s in (-1.0, 1.0):
        acc.add_ellipsoid((s * 0.19, 0.68, 1.42), (0.028, 0.028, 0.030), "Head", "br_hdw_eyes", (0.52, 0.98), n_lat=7, n_lon=10)

    tail_c = catmull_rom([
        [0.0, 0.68, -1.08, 0.24, 0.22],
        [0.0, 0.60, -1.52, 0.17, 0.17],
        [0.0, 0.55, -1.88, 0.15, 0.15],
        [0.0, 0.54, -2.18, 0.26, 0.24],
        [0.0, 0.54, -2.42, 0.10, 0.10],
    ], 24)
    acc.add_tube(tail_c[:, :3], tail_c[:, 3:5], lambda s: chain_w(s, ["Tail1", "Tail2", "TailClub", "TailClub"]),
                 "glypto_rosettes", (0.02, 0.60), n_seg=18)
    for k_sp in range(8):
        a = k_sp * TAU / 8.0
        b0 = np.array([0.23 * math.cos(a), 0.54 + 0.21 * math.sin(a), -2.16])
        b1 = np.array([0.42 * math.cos(a), 0.54 + 0.38 * math.sin(a), -2.24])
        acc.add_tube([b0, b1], [[0.055, 0.055], [0.008, 0.008]], "TailClub", "br_gossamer_glow", (0.76, 0.98), n_seg=7)

    # 4 Stout Digging Pillar Legs
    for pre, top_b in (("FrontL", "Chest"), ("FrontR", "Chest"), ("BackL", "Pelvis"), ("BackR", "Pelvis")):
        acc.add_jointed_limb(
            [jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Foot"]],
            [(0.20, 0.22), (0.18, 0.18), (0.16, 0.16)],
            [f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Foot"], top_b,
            "glypto_rosettes", (0.66, 0.98), n_seg=14, sub_per_seg=6,
            foot_r=(0.19, 0.07, 0.21), n_claws=3, claw_len=0.10
        )

    # `Slot_Tack_BreakerBarding`
    t_brk = SkinnedBuilder(bnames, map_br_uv)
    add_saddle_frame_and_pads(t_brk, (0.0, 1.60, 0.04), 0.72, 0.52, 0.96, "Spine", "br_leather_claw", (0.02, 0.50))
    for s in (-1.0, 1.0):
        # Strapped ironwood parapet rails & carapace war-shields
        t_brk.add_box((s * 0.56, 1.68, 0.02), (0.04, 0.18, 0.46), "Spine", "br_ironwood_cane", (0.54, 0.96))

    return finalize_species_package(
        "br_hardshell_glyptodont", "quad_glypto", bones, acc, None,
        {"Slot_Tack_BreakerBarding": t_brk}, ["Socket_Rider"],
        target_L=3.50, target_H=1.60, clips=GROUND_CLIPS, flying=False, stride_mps=1.10
    )


def build_br_jungle_mammoth() -> Dict:
    """10. `br_jungle_mammoth` (6.00 x 4.00 m 1-trunk Columbian forest mammoth)."""
    bones = [
        ("Pelvis",       None,          ( 0.00, 2.65, -1.55)),
        ("HitchSocket",  "Pelvis",      ( 0.00, 2.05, -2.18)),
        ("Spine",        "Pelvis",      ( 0.00, 2.95, -0.45)),
        ("Socket_Rider", "Spine",       ( 0.00, 3.68,  0.35)),
        ("Chest",        "Spine",       ( 0.00, 3.22,  0.75)),
        ("Neck1",        "Chest",       ( 0.00, 3.28,  1.42)),
        ("Head",         "Neck1",       ( 0.00, 3.38,  1.88)),
        ("EarL",         "Head",        ( 0.64, 3.40,  1.68)),
        ("EarR",         "Head",        (-0.64, 3.40,  1.68)),
        # STRICTLY ONE SINGLE PREHENSILE TRUNK (`Trunk1..4`)!
        ("Trunk1",       "Head",        ( 0.00, 2.78,  2.36)),
        ("Trunk2",       "Trunk1",      ( 0.00, 2.05,  2.58)),
        ("Trunk3",       "Trunk2",      ( 0.00, 1.32,  2.56)),
        ("Trunk4",       "Trunk3",      ( 0.00, 0.68,  2.44)),
        ("Tail1",        "Pelvis",      ( 0.00, 2.52, -2.06)),
        ("Tail2",        "Tail1",       ( 0.00, 1.72, -2.28)),
        ("FrontL_Upper", "Chest",       ( 0.62, 2.38,  0.88)),
        ("FrontL_Lower", "FrontL_Upper",( 0.66, 1.28,  0.82)),
        ("FrontL_Foot",  "FrontL_Lower",( 0.66, 0.16,  0.90)),
        ("FrontR_Upper", "Chest",       (-0.62, 2.38,  0.88)),
        ("FrontR_Lower", "FrontR_Upper",(-0.66, 1.28,  0.82)),
        ("FrontR_Foot",  "FrontR_Lower",(-0.66, 0.16,  0.90)),
        ("BackL_Upper",  "Pelvis",      ( 0.64, 2.24, -1.42)),
        ("BackL_Lower",  "BackL_Upper", ( 0.68, 1.22, -1.32)),
        ("BackL_Foot",   "BackL_Lower", ( 0.68, 0.16, -1.36)),
        ("BackR_Upper",  "Pelvis",      (-0.64, 2.24, -1.42)),
        ("BackR_Lower",  "BackR_Upper", (-0.68, 1.22, -1.32)),
        ("BackR_Foot",   "BackR_Lower", (-0.68, 0.16, -1.36)),
    ]
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2]) for b in bones}
    acc = SkinnedBuilder(bnames, map_br_uv)

    # Sloping Columbian mammoth back + high single cranial dome (H=4.00m) + tufted tail
    body_c = catmull_rom([
        [0.0, 1.48, -2.32, 0.05, 0.05],
        [0.0, 2.48, -2.05, 0.36, 0.38],
        [0.0, 2.68, -1.48, 0.88, 0.84],
        [0.0, 2.98, -0.45, 1.06, 1.04],
        [0.0, 3.28,  0.68, 1.04, 1.12],
        [0.0, 3.24,  1.40, 0.82, 0.92],
        [0.0, 3.48,  1.92, 0.72, 0.96],  # High single cranial dome!
        [0.0, 2.92,  2.32, 0.42, 0.48],
    ], 42)
    acc.add_tube(body_c[:, :3], body_c[:, 3:5],
                 lambda s: chain_w(s, ["Tail2", "Tail1", "Pelvis", "Spine", "Chest", "Neck1", "Head", "Head"]),
                 "mammoth_jungle", (0.02, 0.44), n_seg=26)
    # Russet crown hair topknot & shoulder hump lock-mantle
    acc.add_ellipsoid((0.0, 3.96, 1.88), (0.44, 0.22, 0.42), "Head", "mammoth_jungle", (0.48, 0.72), n_lat=8, n_lon=14)
    acc.add_ellipsoid((0.0, 3.62, 0.68), (0.62, 0.24, 0.56), "Chest", "mammoth_jungle", (0.48, 0.72), n_lat=8, n_lon=14)

    # SINGLE Prehensile Trunk (`Trunk1..4`)!
    trk_c = catmull_rom([
        [0.0, 2.86, 2.34, 0.32, 0.34],
        [0.0, 2.12, 2.58, 0.24, 0.25],
        [0.0, 1.38, 2.58, 0.18, 0.18],
        [0.0, 0.72, 2.46, 0.13, 0.13],
        [0.0, 0.46, 2.58, 0.09, 0.09],
    ], 24)
    acc.add_tube(trk_c[:, :3], trk_c[:, 3:5],
                 lambda s: chain_w(s, ["Head", "Trunk1", "Trunk2", "Trunk3", "Trunk4"]),
                 "mammoth_jungle", (0.02, 0.44), n_seg=16)

    # Grand spiralled Columbian mammoth ivory tusks + cooling ears + eyes
    for s in (-1.0, 1.0):
        tsk = catmull_rom([
            [s * 0.36, 2.74, 2.28],
            [s * 0.54, 2.08, 2.86],
            [s * 0.78, 1.78, 3.42],
            [s * 0.82, 2.14, 3.78],
            [s * 0.62, 2.62, 3.68],
        ], 18)
        tsk_r = [[0.145 * (1.0 - 0.82 * (i / 17.0))] * 2 for i in range(18)]
        acc.add_tube(tsk, tsk_r, "Head", "mammoth_jungle", (0.76, 0.98), n_seg=12)
        eb = "EarL" if s > 0 else "EarR"
        acc.add_ellipsoid((s * 0.74, 3.24, 1.64), (0.07, 0.40, 0.32), eb, "mammoth_jungle", (0.02, 0.44),
                          n_lat=8, n_lon=12, rot3=rot_y(-s * 0.26))
        acc.add_ellipsoid((s * 0.56, 3.32, 2.16), (0.045, 0.045, 0.048), "Head", "br_hdw_eyes", (0.52, 0.98), n_lat=7, n_lon=10)

    # 4 Massive Pillar Legs
    for pre, top_b in (("FrontL", "Chest"), ("FrontR", "Chest"), ("BackL", "Pelvis"), ("BackR", "Pelvis")):
        acc.add_jointed_limb(
            [jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Foot"]],
            [(0.46, 0.50), (0.36, 0.36), (0.34, 0.34)],
            [f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Foot"], top_b,
            "mammoth_jungle", (0.02, 0.44), n_seg=16, sub_per_seg=7,
            foot_r=(0.38, 0.11, 0.40), n_claws=4, claw_len=0.07
        )

    # Tack 1: `Slot_Tack_WarHowdah` (lashed ironwood & rattan fighting tower + clan shields)
    t_how = SkinnedBuilder(bnames, map_br_uv)
    add_saddle_frame_and_pads(t_how, (0.0, 3.62, 0.15), 1.06, 0.96, 1.55, "Spine", "br_leather_claw", (0.02, 0.50))
    # Fighting howdah basket box + 4 corner canopy posts
    for s in (-1.0, 1.0):
        t_how.add_box((s * 0.68, 3.92, 0.05), (0.05, 0.34, 0.72), "Spine", "br_ironwood_cane", (0.54, 0.96))
        for z_p in (-0.64, 0.74):
            t_how.add_tube([[s * 0.66, 3.62, z_p], [s * 0.66, 4.46, z_p]], [[0.036, 0.036], [0.030, 0.030]],
                           "Spine", "br_ironwood_cane", (0.02, 0.48), n_seg=6)
    for z_w in (-0.66, 0.76):
        t_how.add_box((0.0, 3.88, z_w), (0.68, 0.30, 0.05), "Spine", "br_ironwood_cane", (0.54, 0.96))

    # Tack 2: `Slot_Tack_TimberHaul` (heavy ironwood draft yoke, spider-silk hawser traces & slung timber hooks)
    t_tmb = SkinnedBuilder(bnames, map_br_uv)
    add_saddle_frame_and_pads(t_tmb, (0.0, 3.58, 1.15), 0.86, 0.88, 0.82, "Chest", "br_gossamer_glow", (0.02, 0.44))
    t_tmb.add_tube([[-0.98, 3.42, 0.92], [0.98, 3.42, 0.92]], [[0.085, 0.085], [0.085, 0.085]],
                   "Chest", "br_ironwood_cane", (0.02, 0.48), n_seg=10)
    for s in (-1.0, 1.0):
        tr_pts = catmull_rom([[s * 0.96, 3.36, 0.90], [s * 1.10, 2.75, -0.45], [s * 0.78, 2.08, -2.12]], 12)
        t_tmb.add_tube(tr_pts, [[0.038, 0.038]] * 12,
                       lambda u: chain_w(u, ["Chest", "Spine", "Pelvis"]), "br_gossamer_glow", (0.02, 0.44), n_seg=8)

    return finalize_species_package(
        "br_jungle_mammoth", "quad_mammoth1", bones, acc, None,
        {"Slot_Tack_WarHowdah": t_how, "Slot_Tack_TimberHaul": t_tmb}, ["Socket_Rider", "HitchSocket"],
        target_L=6.00, target_H=4.00, clips=GROUND_CLIPS, flying=False, stride_mps=1.45
    )


def build_br_staghorn_beetle() -> Dict:
    """11. `br_staghorn_beetle` (2.60 x 1.50 m mandibled carapace beetle w/ articulated elytra + hindwings)."""
    bones = [
        ("Thorax",       None,          ( 0.00, 0.92,  0.28)),
        ("Socket_Rider", "Thorax",      ( 0.00, 1.34,  0.26)),
        ("Head",         "Thorax",      ( 0.00, 0.88,  0.86)),
        ("MandibleL",    "Head",        ( 0.20, 0.86,  1.08)),
        ("MandibleR",    "Head",        (-0.20, 0.86,  1.08)),
        ("Abdomen",      "Thorax",      ( 0.00, 0.88, -0.52)),
        # Articulated split wing-cases (`Elytra_L/R`) + unfurling membranous `Hindwing_L/R`!
        ("Elytra_L",     "Thorax",      ( 0.08, 1.20, -0.02)),
        ("Elytra_R",     "Thorax",      (-0.08, 1.20, -0.02)),
        ("Hindwing_L",   "Thorax",      ( 0.14, 1.12, -0.06)),
        ("Hindwing_R",   "Thorax",      (-0.14, 1.12, -0.06)),
        # 6 Hexapod Legs
        ("LegFL_Upper",  "Thorax",      ( 0.48, 0.76,  0.58)),
        ("LegFL_Foot",   "LegFL_Upper", ( 1.02, 0.04,  0.82)),
        ("LegFR_Upper",  "Thorax",      (-0.48, 0.76,  0.58)),
        ("LegFR_Foot",   "LegFR_Upper", (-1.02, 0.04,  0.82)),
        ("LegML_Upper",  "Thorax",      ( 0.54, 0.74,  0.02)),
        ("LegML_Foot",   "LegML_Upper", ( 1.14, 0.04, -0.04)),
        ("LegMR_Upper",  "Thorax",      (-0.54, 0.74,  0.02)),
        ("LegMR_Foot",   "LegMR_Upper", (-1.14, 0.04, -0.04)),
        ("LegBL_Upper",  "Abdomen",     ( 0.50, 0.74, -0.58)),
        ("LegBL_Foot",   "LegBL_Upper", ( 1.06, 0.04, -0.92)),
        ("LegBR_Upper",  "Abdomen",     (-0.50, 0.74, -0.58)),
        ("LegBR_Foot",   "LegBR_Upper", (-1.06, 0.04, -0.92)),
    ]
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2]) for b in bones}
    acc = SkinnedBuilder(bnames, map_br_uv)
    wacc = SkinnedBuilder(bnames, map_br_wing_uv)

    # Flared pronotum shield + ventral abdomen + head capsule + antennae
    acc.add_ellipsoid((0.0, 0.98, 0.36), (0.64, 0.34, 0.42), "Thorax", "staghorn_crab", (0.02, 0.48), n_lat=18, n_lon=24)
    acc.add_ellipsoid((0.0, 0.80, -0.46), (0.62, 0.28, 0.76), "Abdomen", "staghorn_crab", (0.02, 0.48), n_lat=16, n_lon=22)
    acc.add_ellipsoid((0.0, 0.88, 0.92), (0.38, 0.22, 0.26), "Head", "staghorn_crab", (0.02, 0.48), n_lat=14, n_lon=18)

    # Twin giant branched rust-red lucanid stag-mandibles (`MandibleL`/`MandibleR`)!
    for s, sd in ((1.0, "L"), (-1.0, "R")):
        mb = f"Mandible{sd}"
        m_main = catmull_rom([
            [s * 0.22, 0.86, 1.06],
            [s * 0.42, 0.98, 1.44],
            [s * 0.38, 1.24, 1.80],
            [s * 0.16, 1.46, 1.98],
        ], 20)
        m_rad = catmull_rom([[0.095, 0.075], [0.075, 0.060], [0.052, 0.045], [0.014, 0.014]], 20)
        acc.add_tube(m_main, m_rad, mb, "millipede_rings", (0.58, 0.98), n_seg=14)
        # Inner stag-antler tines!
        for t_p, t_q in (
            ([s * 0.39, 1.04, 1.52], [s * 0.18, 1.12, 1.62]),
            ([s * 0.32, 1.28, 1.82], [s * 0.10, 1.34, 1.88]),
        ):
            acc.add_tube([t_p, t_q], [[0.036, 0.032], [0.008, 0.008]], mb, "millipede_rings", (0.58, 0.98), n_seg=8)
        acc.add_ellipsoid((s * 0.34, 0.92, 1.00), (0.048, 0.048, 0.048), "Head", "br_hdw_eyes", (0.52, 0.98), n_lat=8, n_lon=10)
        acc.add_tube([[s * 0.30, 0.86, 1.06], [s * 0.56, 0.92, 1.28], [s * 0.62, 0.96, 1.42]],
                     [[0.022, 0.022], [0.016, 0.016], [0.032, 0.018]], "Head", "millipede_rings", (0.58, 0.98), n_seg=8)

    # Split domed armored `Elytra_L` and `Elytra_R` + alpha-veined `Hindwing_L` and `Hindwing_R` underneath!
    for s, sd in ((1.0, "L"), (-1.0, "R")):
        eb = f"Elytra_{sd}"
        nr_e, nc_e = 14, 16
        P_el = np.zeros((nr_e, nc_e, 3), dtype=np.float64)
        for r, zf in enumerate(np.linspace(-0.02, -1.32, nr_e)):
            uz = r / float(nr_e - 1)
            w_max = 0.68 * math.sin(math.pi * (0.12 + 0.84 * (1.0 - uz * 0.72)))
            h_arch = 0.38 * math.sin(math.pi * (0.15 + 0.80 * (1.0 - uz * 0.68)))
            for c, uf in enumerate(np.linspace(0.0, 1.0, nc_e)):
                ang = uf * 0.5 * math.pi
                P_el[r, c] = np.array([
                    s * (0.012 + w_max * math.sin(ang)),
                    0.88 + h_arch * math.cos(ang),
                    zf,
                ])
        acc.add_double_sheet(P_el, eb, "staghorn_crab", (0.02, 0.48), thick=0.026)

        # Membranous veined hindwing tucked neatly beneath elytra at rest, fanning out in run/attack/rear_roar!
        hb = f"Hindwing_{sd}"
        nr_h, nc_h = 10, 16
        P_hw = np.zeros((nr_h, nc_h, 3), dtype=np.float64)
        for r, vf in enumerate(np.linspace(0.0, 1.0, nr_h)):
            for c, uf in enumerate(np.linspace(0.0, 1.0, nc_h)):
                P_hw[r, c] = np.array([
                    s * (0.10 + (0.42 - 0.24 * vf) * uf),
                    1.08 - 0.06 * uf - 0.04 * vf,
                    -0.06 - 1.12 * uf - 0.14 * vf,
                ])
        wacc.add_single_sheet(P_hw, hb, "insect_vein_wing", flip=(s < 0))

    # 6 Serrated Chitin Legs
    for ltag, top_b in (("FL", "Thorax"), ("FR", "Thorax"), ("ML", "Thorax"), ("MR", "Thorax"), ("BL", "Abdomen"), ("BR", "Abdomen")):
        s = 1.0 if "L" in ltag else -1.0
        up_p, ft_p = jmap[f"Leg{ltag}_Upper"], jmap[f"Leg{ltag}_Foot"]
        knee_p = np.array([s * (abs(ft_p[0]) * 0.88), 0.66, 0.5 * (up_p[2] + ft_p[2])])
        acc.add_jointed_limb(
            [up_p, knee_p, ft_p],
            [(0.085, 0.085), (0.068, 0.068), (0.032, 0.032)],
            [f"Leg{ltag}_Upper", f"Leg{ltag}_Foot"], top_b,
            "millipede_rings", (0.58, 0.98), n_seg=12, sub_per_seg=7,
            foot_r=(0.048, 0.028, 0.075), n_claws=2, claw_len=0.07
        )

    # `Slot_Tack_ChitinSaddle` (mounted over pronotum `Thorax` so `Elytra_L/R` lift cleanly behind it!)
    t_ch = SkinnedBuilder(bnames, map_br_uv)
    add_saddle_frame_and_pads(t_ch, (0.0, 1.30, 0.34), 0.62, 0.34, 0.58, "Thorax", "br_leather_claw", (0.02, 0.50))

    return finalize_species_package(
        "br_staghorn_beetle", "hexapod_beetle", bones, acc, wacc,
        {"Slot_Tack_ChitinSaddle": t_ch}, ["Socket_Rider"],
        target_L=2.60, target_H=1.50, clips=GROUND_CLIPS, flying=False, stride_mps=1.50
    )


def build_br_draught_millipede() -> Dict:
    """12. `br_draught_millipede` (7.30 x 1.10 m 13-ring undulating Longcrawler caravan beast)."""
    # 9 axial spine bones + 8 metachronal leg-wave phase bones (`LegWaveL_0..3`, `LegWaveR_0..3`)!
    bones = [
        ("Seg3",         None,      ( 0.00, 0.58,  0.28)),
        ("Socket_Rider", "Seg2",    ( 0.00, 1.00,  1.12)),
    ]
    # Reorder cleanly so parents always precede children!
    bones = [
        ("Seg3",         None,      ( 0.00, 0.58,  0.28)),
        ("Seg2",         "Seg3",    ( 0.00, 0.58,  1.12)),
        ("Socket_Rider", "Seg2",    ( 0.00, 1.00,  1.12)),
        ("Seg1",         "Seg2",    ( 0.00, 0.58,  1.96)),
        ("HeadSeg",      "Seg1",    ( 0.00, 0.56,  2.86)),
        ("Mandibles",    "HeadSeg", ( 0.00, 0.42,  3.28)),
        ("Seg4",         "Seg3",    ( 0.00, 0.58, -0.56)),
        ("Seg5",         "Seg4",    ( 0.00, 0.58, -1.40)),
        ("Seg6",         "Seg5",    ( 0.00, 0.58, -2.24)),
        ("TailSeg",      "Seg6",    ( 0.00, 0.54, -3.12)),
        ("HitchSocket",  "TailSeg", ( 0.00, 0.56, -3.52)),
        # 4-phase metachronal leg-wave joints per side (driving all 26 legs in a smooth travelling wave!)
        ("LegWaveL_0",   "Seg2",    ( 0.52, 0.50,  1.40)),
        ("LegWaveR_0",   "Seg2",    (-0.52, 0.50,  1.40)),
        ("LegWaveL_1",   "Seg3",    ( 0.52, 0.50,  0.28)),
        ("LegWaveR_1",   "Seg3",    (-0.52, 0.50,  0.28)),
        ("LegWaveL_2",   "Seg4",    ( 0.52, 0.50, -0.56)),
        ("LegWaveR_2",   "Seg4",    (-0.52, 0.50, -0.56)),
        ("LegWaveL_3",   "Seg5",    ( 0.52, 0.50, -1.40)),
        ("LegWaveR_3",   "Seg5",    (-0.52, 0.50, -1.40)),
    ]
    bnames = [b[0] for b in bones]
    acc = SkinnedBuilder(bnames, map_br_uv)
    spine_order = ["TailSeg", "Seg6", "Seg5", "Seg4", "Seg3", "Seg2", "Seg1", "HeadSeg"]

    # 13 overlapping Girder-style chitin barrels + ochre front collars + overhanging paranota tergite shields!
    n_rings = 13
    for k in range(n_rings):
        u_ring = k / float(n_rings - 1)  # 0 = rear (-Z), 1 = head (+Z)
        zk = -3.24 + 6.48 * u_ring
        taper = 1.0 - 0.24 * (abs(2.0 * u_ring - 1.0) ** 3)
        w_sp = chain_w(u_ring, spine_order)
        # Barrel + ochre collar
        acc.add_tube([[0.0, 0.58, zk - 0.29], [0.0, 0.58, zk], [0.0, 0.58, zk + 0.29]],
                     [[0.52 * taper, 0.28 * taper], [0.58 * taper, 0.31 * taper], [0.54 * taper, 0.29 * taper]],
                     w_sp, "millipede_rings", (0.02, 0.50), n_seg=18)
        # Overhanging dorsal tergite shield
        acc.add_ellipsoid((0.0, 0.88 * taper + 0.08, zk), (0.68 * taper, 0.085, 0.31),
                          w_sp, "millipede_rings", (0.02, 0.44), n_lat=8, n_lon=16)

        # Paired segmented diplopod legs (26 legs total!) weighted to metachronal wave bone + host spine segment
        phase_idx = k % 4
        for s, sd in ((1.0, "L"), (-1.0, "R")):
            wave_b = f"LegWave{sd}_{phase_idx}"
            w_leg_tip = blend_w(w_sp, {wave_b: 1.0}, 0.65)
            hip = np.array([s * 0.52 * taper, 0.50, zk])
            knee = np.array([s * 0.98 * taper, 0.36, zk + 0.04])
            foot = np.array([s * 1.04 * taper, 0.02, zk + 0.07])
            acc.add_tube([hip, knee, foot], [[0.056, 0.056], [0.045, 0.045], [0.018, 0.018]],
                         lambda us, ws=w_sp, wt=w_leg_tip: blend_w(ws, wt, us),
                         "millipede_rings", (0.58, 0.98), n_seg=9)

    # Continuous ventral sternite keel strip along all 13 segments (matching `krator-fauna-crawlers.js`!)
    keel_pts = [[0.0, 0.34, -3.35 + 6.70 * (i / 15.0)] for i in range(16)]
    keel_r = [[0.30 * (1.0 - 0.22 * abs(2.0 * (i / 15.0) - 1.0) ** 3), 0.065] for i in range(16)]
    acc.add_tube(keel_pts, keel_r, lambda u: chain_w(u, spine_order), "millipede_rings", (0.02, 0.50), n_seg=12)

    # Head capsule + segmented antennae + chewing mandibles + anal valves
    acc.add_ellipsoid((0.0, 0.52, 3.48), (0.40, 0.25, 0.24), "HeadSeg", "millipede_rings", (0.02, 0.40), n_lat=10, n_lon=14)
    acc.add_ellipsoid((0.0, 0.54, -3.52), (0.36, 0.22, 0.16), "TailSeg", "millipede_rings", (0.02, 0.40), n_lat=8, n_lon=12)
    for s in (-1.0, 1.0):
        acc.add_ellipsoid((s * 0.28, 0.60, 3.56), (0.045, 0.042, 0.042), "HeadSeg", "br_hdw_eyes", (0.52, 0.98), n_lat=6, n_lon=8)
        ant = catmull_rom([[s * 0.18, 0.68, 3.54], [s * 0.34, 0.96, 3.78], [s * 0.48, 1.06, 3.96]], 10)
        acc.add_tube(ant, catmull_rom([[0.032, 0.032], [0.024, 0.024], [0.012, 0.012]], 10),
                     "HeadSeg", "millipede_rings", (0.36, 0.96), n_seg=7)
        acc.add_tube([[s * 0.28, 0.42, 3.44], [s * 0.12, 0.40, 3.74]], [[0.068, 0.065], [0.024, 0.024]],
                     "Mandibles", "millipede_rings", (0.58, 0.98), n_seg=8)

    # Tack 1: `Slot_Tack_LongcrawlerPanniers` (saddle on ring 4 + 3 pairs of articulated rattan caravan panniers!)
    t_pan = SkinnedBuilder(bnames, map_br_uv)
    add_saddle_frame_and_pads(t_pan, (0.0, 0.98, 1.12), 0.66, 0.36, 0.68, "Seg2", "br_leather_claw", (0.58, 0.96))
    for seg_nm, pz in (("Seg3", 0.28), ("Seg4", -0.56), ("Seg5", -1.40)):
        for s in (-1.0, 1.0):
            t_pan.add_box((s * 0.72, 0.78, pz), (0.18, 0.22, 0.28), seg_nm, "br_ironwood_cane", (0.54, 0.96))
        t_pan.add_tube([[-0.72, 0.98, pz], [0.72, 0.98, pz]], [[0.028, 0.018], [0.028, 0.018]],
                       seg_nm, "br_leather_claw", (0.02, 0.50), n_seg=6)

    # Tack 2: `Slot_Tack_CapstanYoke` (Girder / Mav's Refuge `brtWhim` capstan-bar timber peg block!)
    t_cap = SkinnedBuilder(bnames, map_br_uv)
    add_saddle_frame_and_pads(t_cap, (0.0, 0.98, 1.12), 0.66, 0.36, 0.64, "Seg2", "br_leather_claw", (0.58, 0.96))
    t_cap.add_box((0.0, 1.14, 1.08), (0.34, 0.10, 0.14), "Seg2", "br_ironwood_cane", (0.02, 0.48))
    t_cap.add_torus((0.0, 1.25, 1.08), (1.0, 0.0, 0.0), 0.085, 0.022, "Seg2", "br_hdw_eyes", (0.04, 0.44), n_maj=10)

    return finalize_species_package(
        "br_draught_millipede", "multipede", bones, acc, None,
        {"Slot_Tack_LongcrawlerPanniers": t_pan, "Slot_Tack_CapstanYoke": t_cap},
        ["Socket_Rider", "HitchSocket"], target_L=7.30, target_H=1.10,
        clips=GROUND_CLIPS, flying=False, stride_mps=1.15
    )


def build_br_loyalist_land_crab() -> Dict:
    """13. `br_loyalist_land_crab` (2.80 x 1.60 m 13th Loyalist Tribe armored war-crab)."""
    bones = [
        ("Carapace",     None,          ( 0.00, 0.92, -0.08)),
        ("Socket_Rider", "Carapace",    ( 0.00, 1.38, -0.10)),
        ("Head",         "Carapace",    ( 0.00, 0.90,  0.66)),
        ("EyeStalkL",    "Head",        ( 0.24, 1.08,  0.72)),
        ("EyeStalkR",    "Head",        (-0.24, 1.08,  0.72)),
        ("ClawL_Arm",    "Carapace",    ( 0.68, 0.94,  0.34)),
        ("ClawL_Pincer", "ClawL_Arm",   ( 0.92, 1.12,  0.86)),
        ("ClawL_Dactyl", "ClawL_Pincer",( 0.84, 1.24,  1.06)),
        ("ClawR_Arm",    "Carapace",    (-0.68, 0.94,  0.34)),
        ("ClawR_Pincer", "ClawR_Arm",   (-0.92, 1.12,  0.86)),
        ("ClawR_Dactyl", "ClawR_Pincer",(-0.84, 1.24,  1.06)),
    ]
    crab_legs = [
        ("Leg1", 0.72,  0.42, 1.38, 1.04,  0.54, 1.56,  0.64),
        ("Leg2", 0.80,  0.10, 1.56, 1.08,  0.14, 1.78,  0.16),
        ("Leg3", 0.78, -0.24, 1.52, 1.04, -0.32, 1.72, -0.40),
        ("Leg4", 0.66, -0.58, 1.28, 0.96, -0.76, 1.44, -0.94),
    ]
    for lpre, hx, hz, kx, ky, kz, fx, fz in crab_legs:
        for s, sd in ((1.0, "L"), (-1.0, "R")):
            bones.append((f"{lpre}{sd}_Hip",  "Carapace", (s * hx, 0.78, hz)))
            bones.append((f"{lpre}{sd}_Knee", f"{lpre}{sd}_Hip", (s * kx, ky, kz)))
            bones.append((f"{lpre}{sd}_Foot", f"{lpre}{sd}_Knee", (s * fx, 0.03, fz)))

    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2]) for b in bones}
    acc = SkinnedBuilder(bnames, map_br_uv)

    # Broad sculpted calcified terracotta-bronze carapace w/ marginal spines + tucked pleon apron!
    nr_c, nc_c = 18, 36
    P_cp = np.zeros((nr_c, nc_c, 3), dtype=np.float64)
    angs = np.linspace(0.0, TAU, nc_c + 1)[:-1]
    angs = np.append(angs, 0.0)
    P_cp = np.zeros((nr_c, nc_c + 1, 3), dtype=np.float64)
    for r, vf in enumerate(np.linspace(0.0, 1.0, nr_c)):
        hr = math.sin(vf * 0.5 * math.pi) ** 0.78
        for c, th in enumerate(angs):
            serr = 1.0 + 0.07 * math.cos(th * 9.0) * (vf ** 2)
            P_cp[r, c] = np.array([
                0.98 * hr * serr * math.sin(th),
                0.76 + 0.60 * (math.cos(vf * 0.5 * math.pi) ** 0.85) - 0.14 * (vf ** 3),
                -0.12 + 0.86 * hr * serr * math.cos(th),
            ])
    UV_cp = map_br_uv("staghorn_crab",
                      np.broadcast_to(np.linspace(0.0, 1.0, nc_c + 1)[None, :], (nr_c, nc_c + 1)),
                      np.broadcast_to(np.linspace(0.0, 1.0, nr_c)[:, None], (nr_c, nc_c + 1)), (0.54, 0.98))
    acc.add_grid(P_cp, UV_cp, "Carapace", closed_u=True, flip=False)
    acc.add_ellipsoid((0.0, 0.74, -0.12), (0.82, 0.24, 0.72), "Carapace", "millipede_rings", (0.38, 0.52), n_lat=12, n_lon=20)
    acc.add_ellipsoid((0.0, 0.64, -0.92), (0.40, 0.16, 0.22), "Carapace", "staghorn_crab", (0.54, 0.98), n_lat=8, n_lon=12)

    # Eyestalks + Massive Twin Serrated Crushing Chelipeds (`ClawL/R` + `Dactyl`!)
    for s, sd in ((1.0, "L"), (-1.0, "R")):
        eb = f"EyeStalk{sd}"
        acc.add_tube([[s * 0.20, 1.00, 0.66], [s * 0.28, 1.32, 0.78]], [[0.038, 0.038], [0.028, 0.028]],
                     eb, "staghorn_crab", (0.54, 0.98), n_seg=8)
        acc.add_ellipsoid((s * 0.29, 1.35, 0.80), (0.052, 0.052, 0.052), eb, "br_hdw_eyes", (0.52, 0.98), n_lat=8, n_lon=10)

        arm_b, pin_b, dac_b = f"Claw{sd}_Arm", f"Claw{sd}_Pincer", f"Claw{sd}_Dactyl"
        scale_asym = 1.12 if s > 0 else 0.96  # Natural crusher vs cutter crab asymmetry!
        arm_c = catmull_rom([[s * 0.66, 0.92, 0.30], [s * 1.08, 1.06, 0.56], [s * 0.92, 1.12, 0.88]], 14)
        acc.add_tube(arm_c, catmull_rom([[0.13, 0.13], [0.15, 0.14], [0.18 * scale_asym, 0.16 * scale_asym]], 14),
                     lambda u, a=arm_b, p=pin_b: chain_w(u, [a, p]), "staghorn_crab", (0.54, 0.98), n_seg=14)
        # Lower propodus palm + fixed finger
        low_p = catmull_rom([[s * 0.92, 1.08, 0.86], [s * 0.72, 1.06, 1.24], [s * 0.36, 1.10, 1.62]], 14)
        acc.add_tube(low_p, catmull_rom([[0.20 * scale_asym, 0.17 * scale_asym], [0.13 * scale_asym, 0.11], [0.020, 0.020]], 14),
                     pin_b, "staghorn_crab", (0.54, 0.98), n_seg=14)
        # Articulated upper crushing dactyl jaw!
        up_p = catmull_rom([[s * 0.84, 1.24, 1.04], [s * 0.64, 1.30, 1.36], [s * 0.34, 1.15, 1.62]], 12)
        acc.add_tube(up_p, catmull_rom([[0.11 * scale_asym, 0.10], [0.08 * scale_asym, 0.075], [0.018, 0.018]], 12),
                     dac_b, "millipede_rings", (0.58, 0.98), n_seg=12)

    # 8 Calcified Walking Legs
    for lpre, *_ in crab_legs:
        for sd in ("L", "R"):
            hp, kp, fp = jmap[f"{lpre}{sd}_Hip"], jmap[f"{lpre}{sd}_Knee"], jmap[f"{lpre}{sd}_Foot"]
            mid = 0.45 * kp + 0.55 * fp + np.array([0.0, 0.18, 0.0])
            acc.add_jointed_limb(
                [hp, kp, mid, fp],
                [(0.11, 0.11), (0.10, 0.10), (0.068, 0.068), (0.022, 0.022)],
                [f"{lpre}{sd}_Hip", f"{lpre}{sd}_Knee", f"{lpre}{sd}_Foot"], "Carapace",
                "staghorn_crab", (0.54, 0.98), n_seg=12, sub_per_seg=5
            )

    # `Slot_Tack_LoyalistShellSaddle` (13th Loyalist Tribe Iziz-lacquer carapace saddle & shin-guards!)
    t_loy = SkinnedBuilder(bnames, map_br_uv)
    add_saddle_frame_and_pads(t_loy, (0.0, 1.34, -0.10), 0.72, 0.36, 0.78, "Carapace", "br_leather_claw", (0.58, 0.96))
    for s in (-1.0, 1.0):
        # Curved chitin shin-shields protecting rider's legs from snapping chelipeds + Loyalist banner pole
        t_loy.add_box((s * 0.56, 1.24, 0.24), (0.04, 0.22, 0.20), "Carapace", "br_leather_claw", (0.58, 0.96), rot3=rot_y(s * 0.35))
    t_loy.add_tube([[0.0, 1.38, -0.46], [0.0, 1.98, -0.62]], [[0.022, 0.022], [0.014, 0.014]],
                   "Carapace", "br_ironwood_cane", (0.02, 0.48), n_seg=7)

    return finalize_species_package(
        "br_loyalist_land_crab", "arachnid8_crab", bones, acc, None,
        {"Slot_Tack_LoyalistShellSaddle": t_loy}, ["Socket_Rider"],
        target_L=2.80, target_H=1.60, clips=GROUND_CLIPS, flying=False, stride_mps=1.30
    )


# ==============================================================================
# 6. Pack 2 Builders: 3 Korona & Painted Highlands Fauna (STRICT 0.00 METALNESS)
# ==============================================================================

def build_kor_silk_colony_spider() -> Dict:
    """1. `kor_silk_colony_spider` (1.40 m Arachneapolita social gossamer weaver — 0.00 metal)."""
    bones = [
        ("Cephalothorax", None,            ( 0.00, 0.42,  0.24)),
        ("Head",          "Cephalothorax", ( 0.00, 0.40,  0.48)),
        ("CheliceraL",    "Head",          ( 0.06, 0.35,  0.56)),
        ("CheliceraR",    "Head",          (-0.06, 0.35,  0.56)),
        ("PedipalpL",     "Head",          ( 0.11, 0.38,  0.54)),
        ("PedipalpR",     "Head",          (-0.11, 0.38,  0.54)),
        ("Abdomen1",      "Cephalothorax", ( 0.00, 0.48, -0.08)),
        ("Abdomen2",      "Abdomen1",      ( 0.00, 0.56, -0.42)),
        ("Spinnerets",    "Abdomen2",      ( 0.00, 0.44, -0.74)),
    ]
    leg_cfg = [
        ("Leg1", 0.16,  0.38, 0.54, 0.88,  0.56, 0.72,  0.66),
        ("Leg2", 0.19,  0.26, 0.62, 0.92,  0.28, 0.82,  0.24),
        ("Leg3", 0.19,  0.14, 0.60, 0.88, -0.06, 0.80, -0.18),
        ("Leg4", 0.16,  0.04, 0.52, 0.84, -0.38, 0.70, -0.68),
    ]
    for lpre, hx, hz, kx, ky, kz, fx, fz in leg_cfg:
        for s, sd in ((1.0, "L"), (-1.0, "R")):
            bones.append((f"{lpre}{sd}_Hip",  "Cephalothorax", (s * hx, 0.41, hz)))
            bones.append((f"{lpre}{sd}_Knee", f"{lpre}{sd}_Hip", (s * kx, ky, kz)))
            bones.append((f"{lpre}{sd}_Foot", f"{lpre}{sd}_Knee", (s * fx, 0.02, fz)))

    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2]) for b in bones}
    acc = SkinnedBuilder(bnames, map_kp_uv)

    body_c = catmull_rom([
        [0.0, 0.42, -0.82, 0.025, 0.025],
        [0.0, 0.52, -0.66, 0.18, 0.18],
        [0.0, 0.58, -0.36, 0.30, 0.28],
        [0.0, 0.50, -0.10, 0.20, 0.18],
        [0.0, 0.42,  0.02, 0.075, 0.07],
        [0.0, 0.43,  0.22, 0.20, 0.14],
        [0.0, 0.41,  0.46, 0.15, 0.11],
    ], 42)
    acc.add_tube(body_c[:, :3], body_c[:, 3:5],
                 lambda s: chain_w(s, ["Spinnerets", "Abdomen2", "Abdomen1", "Cephalothorax", "Head"]),
                 "kor_spider_amber", (0.02, 0.96), n_seg=26)

    for s, sd in ((1.0, "L"), (-1.0, "R")):
        for ex, ey, ez in ((0.04, 0.45, 0.52), (0.085, 0.45, 0.49), (0.06, 0.47, 0.47)):
            acc.add_ellipsoid((s * ex, ey, ez), (0.018, 0.018, 0.018), "Head", "kor_chitin_glow", (0.04, 0.48), n_lat=6, n_lon=8)
        acc.add_tube([[s * 0.055, 0.38, 0.52], [s * 0.04, 0.27, 0.58]], [[0.036, 0.034], [0.008, 0.008]],
                     f"Chelicera{sd}", "kor_chitin_glow", (0.04, 0.48), n_seg=10)
        acc.add_jointed_limb(
            [[s * 0.11, 0.38, 0.52], [s * 0.17, 0.45, 0.64], [s * 0.13, 0.24, 0.70]],
            [(0.025, 0.025), (0.020, 0.020), (0.010, 0.010)], [f"Pedipalp{sd}", f"Pedipalp{sd}"], "Head",
            "kor_spider_legs", (0.02, 0.62), n_seg=10, sub_per_seg=5
        )
    # Glistening gossamer silk-tuft drawn from spinnerets
    acc.add_tube([[0.0, 0.42, -0.80], [0.0, 0.38, -0.96]], [[0.028, 0.020], [0.004, 0.004]],
                 "Spinnerets", "kor_spider_legs", (0.72, 0.98), n_seg=8)

    for lpre, *_ in leg_cfg:
        for sd in ("L", "R"):
            hp, kp, fp = jmap[f"{lpre}{sd}_Hip"], jmap[f"{lpre}{sd}_Knee"], jmap[f"{lpre}{sd}_Foot"]
            ank = 0.32 * kp + 0.68 * fp + np.array([0.0, 0.06, 0.0])
            acc.add_jointed_limb(
                [hp, kp, ank, fp],
                [(0.036, 0.036), (0.028, 0.028), (0.018, 0.018), (0.009, 0.009)],
                [f"{lpre}{sd}_Hip", f"{lpre}{sd}_Knee", f"{lpre}{sd}_Foot"], "Cephalothorax",
                "kor_spider_legs", (0.02, 0.62), n_seg=12, sub_per_seg=5
            )

    return finalize_species_package(
        "kor_silk_colony_spider", "kor_spider", bones, acc, None, {}, [],
        target_L=1.40, target_H=0.92,
        clips=["idle_weave", "walk", "calm_sway", "threat_rear"],
        flying=False, stride_mps=1.15, min_tris=6500, max_tris=12000
    )


def build_kor_tepui_toad_steed() -> Dict:
    """2. `kor_tepui_toad_steed` (2.20 m inner-lake Toad-Men amphibian mount — STRICT 0.00 metal)."""
    bones = [
        ("Pelvis",       None,          ( 0.00, 0.64, -0.56)),
        ("Spine",        "Pelvis",      ( 0.00, 0.88, -0.02)),
        ("Socket_Rider", "Spine",       ( 0.00, 1.24, -0.04)),
        ("Chest",        "Spine",       ( 0.00, 0.92,  0.46)),
        ("Head",         "Chest",       ( 0.00, 0.96,  0.84)),
        ("Jaw",          "Head",        ( 0.00, 0.76,  0.96)),
        ("ThroatSac",    "Jaw",         ( 0.00, 0.62,  0.92)),
        ("FrontL_Upper", "Chest",       ( 0.44, 0.72,  0.52)),
        ("FrontL_Lower", "FrontL_Upper",( 0.56, 0.36,  0.62)),
        ("FrontL_Foot",  "FrontL_Lower",( 0.52, 0.05,  0.76)),
        ("FrontR_Upper", "Chest",       (-0.44, 0.72,  0.52)),
        ("FrontR_Lower", "FrontR_Upper",(-0.56, 0.36,  0.62)),
        ("FrontR_Foot",  "FrontR_Lower",(-0.52, 0.05,  0.76)),
        # Powerful Z-folded amphibian leaping/swimming hindlegs!
        ("BackL_Thigh",  "Pelvis",      ( 0.42, 0.62, -0.58)),
        ("BackL_Tibia",  "BackL_Thigh", ( 0.78, 0.74, -0.18)),
        ("BackL_Tarsus", "BackL_Tibia", ( 0.68, 0.24, -0.82)),
        ("BackL_Foot",   "BackL_Tarsus",( 0.68, 0.04, -0.36)),
        ("BackR_Thigh",  "Pelvis",      (-0.42, 0.62, -0.58)),
        ("BackR_Tibia",  "BackR_Thigh", (-0.78, 0.74, -0.18)),
        ("BackR_Tarsus", "BackR_Tibia", (-0.68, 0.24, -0.82)),
        ("BackR_Foot",   "BackR_Tarsus",(-0.68, 0.04, -0.36)),
    ]
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2]) for b in bones}
    acc = SkinnedBuilder(bnames, map_kp_uv)

    # Squat sacral-humped batrachian body + broad amphibian skull + parotoid poison glands + inflatable ThroatSac!
    body_c = catmull_rom([
        [0.0, 0.56, -0.96, 0.16, 0.14],
        [0.0, 0.72, -0.64, 0.48, 0.36],
        [0.0, 0.90, -0.08, 0.62, 0.46],
        [0.0, 0.94,  0.46, 0.58, 0.42],
        [0.0, 0.96,  0.88, 0.52, 0.32],
        [0.0, 0.88,  1.24, 0.32, 0.16],
    ], 44)
    acc.add_tube(body_c[:, :3], body_c[:, 3:5],
                 lambda s: chain_w(s, ["Pelvis", "Pelvis", "Spine", "Chest", "Head", "Head"]),
                 "kor_toad_warty", (0.02, 0.96), n_seg=28)

    # Wide lower jaw + inflatable gular `ThroatSac` pouch!
    acc.add_ellipsoid((0.0, 0.78, 1.00), (0.44, 0.11, 0.28), "Jaw", "kor_toad_belly_sac", (0.02, 0.46), n_lat=10, n_lon=16)
    acc.add_ellipsoid((0.0, 0.62, 0.92), (0.30, 0.18, 0.24), "ThroatSac", "kor_toad_belly_sac", (0.54, 0.96), n_lat=12, n_lon=18)

    for s in (-1.0, 1.0):
        # Bulging dorsal golden horizontal-pupil amphibian eyes + swollen parotoid poison glands!
        acc.add_ellipsoid((s * 0.30, 1.14, 0.94), (0.12, 0.12, 0.13), "Head", "kor_toad_warty", (0.02, 0.96), n_lat=10, n_lon=12)
        acc.add_ellipsoid((s * 0.34, 1.16, 0.98), (0.085, 0.085, 0.085), "Head", "pm_horn_eye", (0.54, 0.98), n_lat=10, n_lon=12)
        acc.add_ellipsoid((s * 0.38, 1.04, 0.66), (0.13, 0.09, 0.20), "Head", "kor_toad_warty", (0.02, 0.96), n_lat=8, n_lon=12, rot3=rot_y(s * 0.2))

    # Forelimbs w/ 4 spread grip toes
    for s, pre in ((1.0, "FrontL"), (-1.0, "FrontR")):
        acc.add_jointed_limb(
            [jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Foot"]],
            [(0.15, 0.16), (0.12, 0.12), (0.08, 0.06)],
            [f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Foot"], "Chest",
            "kor_toad_warty", (0.02, 0.96), n_seg=14, sub_per_seg=7,
            foot_r=(0.13, 0.04, 0.14), n_claws=4, claw_len=0.09,
            claw_tile="kor_toad_belly_sac", claw_sub=(0.04, 0.46)
        )

    # Z-folded muscular jumping hindlegs + wide webbed swimming paddles flush on y=0!
    for s, pre in ((1.0, "BackL"), (-1.0, "BackR")):
        acc.add_jointed_limb(
            [jmap[f"{pre}_Thigh"], jmap[f"{pre}_Tibia"], jmap[f"{pre}_Tarsus"], jmap[f"{pre}_Foot"]],
            [(0.22, 0.24), (0.17, 0.18), (0.10, 0.10), (0.08, 0.05)],
            [f"{pre}_Thigh", f"{pre}_Tibia", f"{pre}_Tarsus", f"{pre}_Foot"], "Pelvis",
            "kor_toad_warty", (0.02, 0.96), n_seg=16, sub_per_seg=6
        )
        fp = jmap[f"{pre}_Foot"]
        P_web = np.zeros((6, 9, 3), dtype=np.float64)
        for r, rf in enumerate(np.linspace(0.0, 1.0, 6)):
            for c, ang in enumerate(np.linspace(-0.62, 0.62, 9)):
                l_ray = (0.36 + 0.06 * math.cos(ang * 4.0)) * rf
                P_web[r, c] = np.array([fp[0] + math.sin(ang) * l_ray, 0.025 + 0.015 * (1.0 - rf), fp[2] - 0.10 + math.cos(ang) * l_ray])
        acc.add_double_sheet(P_web, f"{pre}_Foot", "kor_toad_belly_sac", (0.04, 0.46), thick=0.016)

    # `Slot_Tack_ReedGuideSaddle` (STRICT 0.00 METALNESS plaited lake-reed mat, cointree wood, obsidian toggles & lacefan lantern!)
    t_rd = SkinnedBuilder(bnames, map_kp_uv)
    add_saddle_frame_and_pads(
        t_rd, (0.0, 1.24, -0.04), 0.60, 0.42, 0.76, "Spine",
        cloth_tile="kor_reed_tack", cloth_sub=(0.02, 0.48),
        wood_tile="kor_reed_tack", wood_sub=(0.56, 0.96),
        trim_tile="kor_spider_legs", trim_sub=(0.72, 0.98)
    )
    for s in (-1.0, 1.0):
        t_rd.add_ellipsoid((s * 0.62, 1.04, -0.26), (0.10, 0.14, 0.12), "Spine", "kor_chitin_glow", (0.56, 0.96), n_lat=8, n_lon=10)
        t_rd.add_torus((s * 0.56, 1.06, 0.24), (1.0, 0.0, 0.0), 0.055, 0.014, "Chest", "kor_chitin_glow", (0.04, 0.48), n_maj=10)

    return finalize_species_package(
        "kor_tepui_toad_steed", "kor_amphibian", bones, acc, None,
        {"Slot_Tack_ReedGuideSaddle": t_rd}, ["Socket_Rider"],
        target_L=2.20, target_H=1.28,
        clips=["idle_throat_pulse", "walk_hop", "swim_stroke", "croak_call"],
        flying=False, stride_mps=1.40, min_tris=6500, max_tris=12000
    )


def build_pm_cliff_pronghorn() -> Dict:
    """3. `pm_cliff_pronghorn` (1.90 m Painted Highlands canyon antelope — STRICT 0.00 metal)."""
    bones = [
        ("Pelvis",       None,          ( 0.00, 1.02, -0.52)),
        ("Spine",        "Pelvis",      ( 0.00, 1.04, -0.02)),
        ("Chest",        "Spine",       ( 0.00, 1.06,  0.46)),
        ("Neck1",        "Chest",       ( 0.00, 1.24,  0.66)),
        ("Neck2",        "Neck1",       ( 0.00, 1.46,  0.76)),
        ("Head",         "Neck2",       ( 0.00, 1.56,  0.86)),
        ("EarL",         "Head",        ( 0.09, 1.66,  0.80)),
        ("EarR",         "Head",        (-0.09, 1.66,  0.80)),
        ("Tail1",        "Pelvis",      ( 0.00, 1.04, -0.78)),
        ("FrontL_Upper", "Chest",       ( 0.16, 0.94,  0.48)),
        ("FrontL_Lower", "FrontL_Upper",( 0.16, 0.50,  0.45)),
        ("FrontL_Foot",  "FrontL_Lower",( 0.16, 0.05,  0.48)),
        ("FrontR_Upper", "Chest",       (-0.16, 0.94,  0.48)),
        ("FrontR_Lower", "FrontR_Upper",(-0.16, 0.50,  0.45)),
        ("FrontR_Foot",  "FrontR_Lower",(-0.16, 0.05,  0.48)),
        ("BackL_Upper",  "Pelvis",      ( 0.17, 0.96, -0.50)),
        ("BackL_Lower",  "BackL_Upper", ( 0.17, 0.50, -0.62)),
        ("BackL_Foot",   "BackL_Lower", ( 0.17, 0.05, -0.54)),
        ("BackR_Upper",  "Pelvis",      (-0.17, 0.96, -0.50)),
        ("BackR_Lower",  "BackR_Upper", (-0.17, 0.50, -0.62)),
        ("BackR_Foot",   "BackR_Lower", (-0.17, 0.05, -0.54)),
    ]
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2]) for b in bones}
    acc = SkinnedBuilder(bnames, map_kp_uv)

    body_c = catmull_rom([
        [0.0, 0.98, -0.88, 0.04, 0.04],
        [0.0, 1.04, -0.68, 0.18, 0.20],
        [0.0, 1.04, -0.35, 0.22, 0.26],
        [0.0, 1.05,  0.12, 0.23, 0.28],
        [0.0, 1.08,  0.48, 0.22, 0.28],
        [0.0, 1.28,  0.68, 0.12, 0.14],
        [0.0, 1.50,  0.78, 0.10, 0.11],
        [0.0, 1.56,  0.90, 0.10, 0.11],
        [0.0, 1.48,  1.16, 0.055, 0.060],
    ], 52)
    acc.add_tube(body_c[:, :3], body_c[:, 3:5],
                 lambda s: chain_w(s, ["Tail1", "Pelvis", "Pelvis", "Spine", "Chest", "Neck1", "Neck2", "Head", "Head"]),
                 "pm_pronghorn_coat", (0.02, 0.54), n_seg=28)

    # Flaring white rump-rosette flash + white throat crescent bars!
    acc.add_ellipsoid((0.0, 1.03, -0.68), (0.20, 0.19, 0.16), "Pelvis", "pm_pronghorn_coat", (0.62, 0.98), n_lat=10, n_lon=14)
    acc.add_ellipsoid((0.0, 1.32, 0.74), (0.11, 0.16, 0.11), "Neck1", "pm_pronghorn_coat", (0.62, 0.98), n_lat=8, n_lon=12)

    # Iconic black forked/pronged antilocaprid horns + long canyon ears + large lateral eyes!
    for s in (-1.0, 1.0):
        h_main = catmull_rom([
            [s * 0.065, 1.64, 0.88],
            [s * 0.10,  1.80, 0.88],
            [s * 0.11,  1.92, 0.85],
            [s * 0.075, 1.98, 0.78],
        ], 14)
        acc.add_tube(h_main, catmull_rom([[0.032, 0.040], [0.026, 0.032], [0.018, 0.020], [0.006, 0.006]], 14),
                     "Head", "pm_horn_eye", (0.02, 0.46), n_seg=10)
        # Forward prong tine!
        acc.add_tube([[s * 0.10, 1.81, 0.89], [s * 0.095, 1.87, 0.98]],
                     [[0.020, 0.022], [0.006, 0.006]], "Head", "pm_horn_eye", (0.02, 0.46), n_seg=8)
        eb = "EarL" if s > 0 else "EarR"
        acc.add_ellipsoid((s * 0.13, 1.72, 0.77), (0.032, 0.10, 0.045), eb, "pm_pronghorn_coat", (0.02, 0.54),
                          n_lat=8, n_lon=10, rot3=rot_z(-s * 0.35))
        acc.add_ellipsoid((s * 0.092, 1.58, 0.92), (0.024, 0.024, 0.026), "Head", "pm_horn_eye", (0.54, 0.98), n_lat=8, n_lon=10)

    # 4 Slender Spring-Loaded Cloven-Hoofed Canyon Legs
    for pre, top_b in (("FrontL", "Chest"), ("FrontR", "Chest"), ("BackL", "Pelvis"), ("BackR", "Pelvis")):
        acc.add_jointed_limb(
            [jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Foot"]],
            [(0.095, 0.12), (0.052, 0.056), (0.036, 0.038)],
            [f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Foot"], top_b,
            "pm_pronghorn_coat", (0.02, 0.54), n_seg=18, sub_per_seg=8,
            foot_r=(0.042, 0.040, 0.058), n_claws=2, claw_len=0.045,
            claw_tile="pm_horn_eye", claw_sub=(0.02, 0.46)
        )

    return finalize_species_package(
        "pm_cliff_pronghorn", "pm_antelope", bones, acc, None, {}, [],
        target_L=1.90, target_H=1.72,
        clips=["idle_graze", "walk", "bound_leap", "alert_stomp"],
        flying=False, stride_mps=1.95, min_tris=6500, max_tris=12000
    )


# ==============================================================================
# 7. Procedural Multi-Species Animation Clip Synthesizer
# ==============================================================================

def synthesize_species_clip(sp: Dict, clip_name: str, dur: float, n_frames: int) -> Tuple[str, np.ndarray, Dict[str, np.ndarray]]:
    kind = sp["kind"]
    bnames = [b[0] for b in sp["bones"]]
    bset = set(bnames)
    root_bn = bnames[0]
    root_rest = np.array(sp["bones"][0][2], dtype=np.float64)

    times = np.linspace(0.0, dur, n_frames, dtype=np.float32)
    rots: Dict[str, List[np.ndarray]] = {nm: [] for nm in bnames}
    root_tr: List[np.ndarray] = []

    def set_r(R: Dict[str, np.ndarray], nm: str, mat: np.ndarray):
        if nm in bset:
            R[nm] = mat

    for t in times:
        u = (float(t) / dur) % 1.0
        a1 = TAU * u
        a2 = TAU * 2.0 * u
        a4 = TAU * 4.0 * u
        pulse = float(smoothstep(0.10, 0.34, u) * (1.0 - smoothstep(0.68, 0.92, u)))
        strike = float(smoothstep(0.26, 0.44, u) * (1.0 - smoothstep(0.60, 0.84, u)))

        R = {nm: np.eye(3) for nm in bnames}
        d_pos = np.zeros(3)

        # ---------------- FLYERS (Quetzal, Archaeopteryx, Bat, Dragonfly) ----------------
        if kind.startswith("flyer_"):
            if clip_name == "idle_perch":
                d_pos[1] = 0.018 * math.sin(a1)
                set_r(R, "Neck1", rot_x(0.05 * math.sin(a1)))
                set_r(R, "Head", rot_y(0.14 * math.sin(a1)) @ rot_x(0.04 * math.cos(a2)))
                set_r(R, "EarL", rot_y(-0.22 * math.sin(a2)))
                set_r(R, "EarR", rot_y( 0.22 * math.cos(a2)))
                if kind == "flyer_dragonfly":
                    for wt, s in (("WingFL", 1), ("WingFR", -1), ("WingHL", 1), ("WingHR", -1)):
                        set_r(R, f"{wt}_Root", rot_z(s * 0.05 * math.sin(a2)))
                        set_r(R, "Abd2", rot_x(0.04 * math.sin(a1)))

            elif clip_name in ("fly_soar", "fly_flap"):
                is_flap = (clip_name == "fly_flap")
                flap = math.sin(a2 if (is_flap and kind == "flyer_dragonfly") else a1)
                d_pos[1] = (0.35 if not is_flap else 0.42 + 0.14 * math.cos(a1))
                if kind == "flyer_dragonfly":
                    amp = 0.48 if is_flap else 0.10
                    d_pos[1] = 0.28 + (0.06 * math.sin(a2) if is_flap else 0.04 * math.sin(a1))
                    set_r(R, "Thorax", rot_z(0.08 * math.sin(a1) if not is_flap else 0.0))
                    for wt, s, ph in (("WingFL", 1, 0.0), ("WingFR", -1, 0.0), ("WingHL", 1, math.pi * 0.65), ("WingHR", -1, math.pi * 0.65)):
                        w_ang = amp * math.sin((a4 if is_flap else a1) + ph)
                        set_r(R, f"{wt}_Root", rot_z(s * w_ang))
                        set_r(R, f"{wt}_Tip", rot_z(s * 0.35 * w_ang))
                else:
                    # Spread folded wings outward into horizontal flight plane + flap!
                    amp = 0.44 if is_flap else 0.08
                    for s, tag in ((1.0, "WingL"), (-1.0, "WingR")):
                        spread = 0.52 if kind != "flyer_archae" else 0.28
                        set_r(R, f"{tag}_Shoulder", rot_z(s * (spread + amp * flap)))
                        set_r(R, f"{tag}_Elbow", rot_z(s * (-0.35 + 0.25 * amp * flap)))
                        set_r(R, f"{tag}_Wrist", rot_z(s * (-0.30 + 0.20 * amp * flap)))
                    for pre in ("BackL", "BackR"):
                        set_r(R, f"{pre}_Upper", rot_x(0.45))

            elif clip_name == "attack_strike":
                d_pos[1] = 0.18 * pulse
                d_pos[2] = 0.28 * strike
                set_r(R, "Neck1", rot_x(0.32 * strike))
                set_r(R, "Neck2", rot_x(0.28 * strike))
                set_r(R, "Head", rot_x(-0.22 * strike))
                set_r(R, "Jaw", rot_x(0.36 * strike))
                if kind == "flyer_dragonfly":
                    for lt in ("FL", "FR", "ML", "MR"):
                        set_r(R, f"Leg{lt}_Upper", rot_x(-0.55 * strike))
                    for wt, s in (("WingFL", 1), ("WingFR", -1), ("WingHL", 1), ("WingHR", -1)):
                        set_r(R, f"{wt}_Root", rot_z(s * 0.42 * math.sin(a4) * pulse))
                else:
                    for s, tag in ((1.0, "WingL"), (-1.0, "WingR")):
                        set_r(R, f"{tag}_Shoulder", rot_z(s * 0.42 * pulse) @ rot_y(-s * 0.28 * strike))

            elif clip_name == "call":
                d_pos[1] = 0.08 * pulse
                set_r(R, "Neck1", rot_x(-0.22 * pulse))
                set_r(R, "Head", rot_x(-0.26 * pulse) @ rot_y(0.10 * math.sin(a2) * pulse))
                set_r(R, "Jaw", rot_x(0.42 * pulse + 0.08 * math.sin(a4) * pulse))
                set_r(R, "EarL", rot_z(-0.25 * pulse))
                set_r(R, "EarR", rot_z( 0.25 * pulse))
                for s, tag in ((1.0, "WingL"), (-1.0, "WingR")):
                    set_r(R, f"{tag}_Shoulder", rot_z(s * 0.28 * pulse))
                for wt, s in (("WingFL", 1), ("WingFR", -1), ("WingHL", 1), ("WingHR", -1)):
                    set_r(R, f"{wt}_Root", rot_z(s * 0.26 * math.sin(a4) * pulse))

        # ---------------- OCTOPODS (Giant Spider, Land Crab, Korona Spider) ----------------
        elif kind in ("arachnid8", "arachnid8_crab", "kor_spider"):
            if clip_name in ("walk", "run"):
                freq_m = 2.0 if clip_name == "run" else 1.0
                d_pos[1] = 0.024 * math.cos(a2 * freq_m)
                set_r(R, bnames[0], rot_y(0.04 * math.sin(a1 * freq_m)))
                set_r(R, "Abdomen1", rot_x(0.04 * math.sin(a2 * freq_m)))
                for li in range(1, 5):
                    for sd, s in (("L", 1.0), ("R", -1.0)):
                        # Alternating arachnid tetrapod gait: (L1,R2,L3,R4) vs (R1,L2,R3,L4)!
                        ph0 = 0.0 if ((li % 2 == 1 and sd == "L") or (li % 2 == 0 and sd == "R")) else 0.5
                        ph = (u * freq_m + ph0) % 1.0
                        sw = math.sin(TAU * ph)
                        lift = max(0.0, math.cos(TAU * ph))
                        set_r(R, f"Leg{li}{sd}_Hip", rot_y(s * 0.22 * sw) @ rot_z(s * 0.14 * lift))
                        set_r(R, f"Leg{li}{sd}_Knee", rot_z(-s * 0.18 * lift))
            elif clip_name in ("attack_strike", "rear_roar", "threat_rear"):
                is_roar = clip_name in ("rear_roar", "threat_rear")
                ev = pulse if is_roar else strike
                set_r(R, bnames[0], rot_x(-0.24 * ev))
                set_r(R, "Abdomen1", rot_x(0.20 * ev))
                for sd, s in (("L", 1.0), ("R", -1.0)):
                    set_r(R, f"Chelicera{sd}", rot_x(-0.35 * ev) @ rot_z(s * 0.22 * ev))
                    set_r(R, f"Pedipalp{sd}", rot_x(-0.55 * ev))
                    set_r(R, f"Leg1{sd}_Hip", rot_z(s * 0.52 * ev) @ rot_x(-0.30 * ev))
                    set_r(R, f"Claw{sd}_Arm", rot_x(-0.48 * ev) @ rot_z(s * 0.30 * ev))
                    set_r(R, f"Claw{sd}_Dactyl", rot_x(-0.45 * abs(math.sin(a2)) * ev))
            elif clip_name == "idle_weave":
                set_r(R, "Abdomen1", rot_y(0.10 * math.sin(a1)) @ rot_x(0.06 * math.cos(a2)))
                set_r(R, "Spinnerets", rot_y(0.22 * math.sin(a2)))
                for sd, s in (("L", 1.0), ("R", -1.0)):
                    set_r(R, f"Leg4{sd}_Hip", rot_y(s * 0.16 * math.sin(a2)))
                    set_r(R, f"Pedipalp{sd}", rot_x(0.18 * math.sin(a2 + s)))
            elif clip_name == "calm_sway":
                d_pos[0] = 0.035 * math.sin(a1)
                set_r(R, bnames[0], rot_z(0.08 * math.sin(a1)))
                set_r(R, "Abdomen1", rot_z(-0.10 * math.sin(a1)))
            else:  # idle_graze
                d_pos[1] = 0.012 * math.sin(a1)
                for sd, s in (("L", 1.0), ("R", -1.0)):
                    set_r(R, f"Pedipalp{sd}", rot_x(0.16 * math.sin(a2 + s)))
                    set_r(R, f"Claw{sd}_Dactyl", rot_x(-0.14 * (0.5 + 0.5 * math.sin(a1))))
                    set_r(R, f"EyeStalk{sd}", rot_y(0.18 * math.sin(a1)))

        # ---------------- HEXAPOD STAGHORN BEETLE ----------------
        elif kind == "hexapod_beetle":
            if clip_name in ("walk", "run"):
                fm = 2.0 if clip_name == "run" else 1.0
                d_pos[1] = 0.015 * math.cos(a2 * fm)
                if clip_name == "run":
                    set_r(R, "Elytra_L", rot_z( 0.22) @ rot_y( 0.12))
                    set_r(R, "Elytra_R", rot_z(-0.22) @ rot_y(-0.12))
                for ltag, ph0 in (("FL", 0.0), ("MR", 0.0), ("BL", 0.0), ("FR", 0.5), ("ML", 0.5), ("BR", 0.5)):
                    ph = (u * fm + ph0) % 1.0
                    sw = math.sin(TAU * ph)
                    lift = max(0.0, math.cos(TAU * ph))
                    s = 1.0 if "L" in ltag else -1.0
                    set_r(R, f"Leg{ltag}_Upper", rot_y(s * 0.24 * sw) @ rot_z(s * 0.16 * lift))
            elif clip_name == "attack_strike":
                set_r(R, "Thorax", rot_x(0.18 * pulse - 0.34 * strike))
                set_r(R, "Head", rot_x(0.24 * pulse - 0.42 * strike))
                set_r(R, "MandibleL", rot_y(-0.36 * strike + 0.22 * pulse))
                set_r(R, "MandibleR", rot_y( 0.36 * strike - 0.22 * pulse))
            elif clip_name == "rear_roar":
                # Open armored elytra + fan & buzz translucent veined hindwings!
                set_r(R, "Thorax", rot_x(-0.18 * pulse))
                set_r(R, "MandibleL", rot_y( 0.28 * pulse))
                set_r(R, "MandibleR", rot_y(-0.28 * pulse))
                set_r(R, "Elytra_L", rot_z( 0.58 * pulse) @ rot_y( 0.28 * pulse))
                set_r(R, "Elytra_R", rot_z(-0.58 * pulse) @ rot_y(-0.28 * pulse))
                buzz = 0.22 * math.sin(TAU * 6.0 * u) * pulse
                set_r(R, "Hindwing_L", rot_y( 0.72 * pulse) @ rot_z( 0.24 * pulse + buzz))
                set_r(R, "Hindwing_R", rot_y(-0.72 * pulse) @ rot_z(-0.24 * pulse - buzz))
            else:
                set_r(R, "Head", rot_x(0.12 * pulse) @ rot_y(0.08 * math.sin(a1)))
                set_r(R, "MandibleL", rot_y( 0.10 * (0.5 + 0.5 * math.sin(a2))))
                set_r(R, "MandibleR", rot_y(-0.10 * (0.5 + 0.5 * math.sin(a2))))

        # ---------------- MULTIPEDE LONGCRAWLER ----------------
        elif kind == "multipede":
            segs = ["HeadSeg", "Seg1", "Seg2", "Seg4", "Seg5", "Seg6", "TailSeg"]
            if clip_name in ("walk", "run"):
                fm = 2.0 if clip_name == "run" else 1.0
                for si, sn in enumerate(segs):
                    set_r(R, sn, rot_y(0.075 * math.sin(a1 * fm - 0.55 * si)))
                for wi in range(4):
                    ph = a1 * fm - 0.25 * TAU * wi
                    for sd, s in (("L", 1.0), ("R", -1.0)):
                        set_r(R, f"LegWave{sd}_{wi}", rot_y(s * 0.22 * math.sin(ph)) @ rot_z(s * 0.14 * max(0.0, math.cos(ph))))
            elif clip_name in ("attack_strike", "rear_roar"):
                ev = pulse if clip_name == "rear_roar" else strike
                set_r(R, "Seg2", rot_x(-0.22 * ev))
                set_r(R, "Seg1", rot_x(-0.26 * ev))
                set_r(R, "HeadSeg", rot_x(0.18 * ev) @ rot_y(0.14 * math.sin(a2) * ev))
                set_r(R, "Mandibles", rot_y(0.18 * math.sin(a4) * ev))
            else:
                set_r(R, "HeadSeg", rot_y(0.10 * math.sin(a1)) @ rot_x(0.08 * pulse))
                for wi in range(4):
                    set_r(R, f"LegWaveL_{wi}", rot_z( 0.04 * math.sin(a1 - wi)))
                    set_r(R, f"LegWaveR_{wi}", rot_z(-0.04 * math.sin(a1 - wi)))

        # ---------------- BIPED RAPTOR ----------------
        elif kind == "biped_raptor":
            if clip_name in ("walk", "run"):
                is_run = (clip_name == "run")
                amp = 0.52 if is_run else 0.32
                d_pos[1] = (0.06 if is_run else 0.03) * abs(math.sin(a1))
                set_r(R, "Spine", rot_x(0.18 if is_run else 0.04))
                set_r(R, "Neck1", rot_x(-0.14 if is_run else 0.05 * math.sin(a2)))
                for ti, tb in enumerate(("Tail1", "Tail2", "Tail3", "Tail4")):
                    set_r(R, tb, rot_y(0.10 * math.sin(a1 - 0.45 * ti)))
                for pre, ph0 in (("BackL", 0.0), ("BackR", 0.5)):
                    ph = (u + ph0) % 1.0
                    sw, lift = math.sin(TAU * ph), max(0.0, math.cos(TAU * ph))
                    set_r(R, f"{pre}_Upper", rot_x(-amp * sw))
                    set_r(R, f"{pre}_Lower", rot_x(0.55 * amp * lift))
                    set_r(R, f"{pre}_Foot", rot_x(amp * sw - 0.55 * amp * lift))
            elif clip_name == "attack_strike":
                d_pos[1] = 0.26 * strike
                d_pos[2] = 0.30 * strike
                set_r(R, "Pelvis", rot_x(-0.22 * strike))
                set_r(R, "Neck1", rot_x(0.32 * strike))
                set_r(R, "Jaw", rot_x(0.42 * strike))
                set_r(R, "BackL_Upper", rot_x(-0.65 * strike))
                set_r(R, "BackR_Upper", rot_x(-0.45 * strike))
            elif clip_name == "rear_roar":
                set_r(R, "Spine", rot_x(-0.24 * pulse))
                set_r(R, "Neck1", rot_x(-0.20 * pulse))
                set_r(R, "Jaw", rot_x(0.44 * pulse))
                set_r(R, "ArmL", rot_z( 0.48 * pulse))
                set_r(R, "ArmR", rot_z(-0.48 * pulse))
            else:
                set_r(R, "Neck1", rot_x(0.18 * pulse))
                set_r(R, "Head", rot_y(0.22 * math.sin(a1)))
                set_r(R, "Tail2", rot_y(0.08 * math.sin(a1)))

        # ---------------- KORONA TEPUl TOAD STEED ----------------
        elif kind == "kor_amphibian":
            if clip_name == "idle_throat_pulse":
                sac = 0.5 + 0.5 * math.sin(a2)
                set_r(R, "Jaw", rot_x(0.08 * sac))
                set_r(R, "ThroatSac", np.diag([1.0 + 0.25 * sac, 1.0 + 0.35 * sac, 1.0 + 0.25 * sac]))
                # Note: rotation channel uses unit quaternion; use Jaw/ThroatSac pitch for pure rotation!
                set_r(R, "ThroatSac", rot_x(0.28 * sac))
            elif clip_name == "walk_hop":
                hop = max(0.0, math.sin(a1))
                d_pos[1] = 0.28 * hop
                set_r(R, "Pelvis", rot_x(-0.18 * hop))
                for pre in ("BackL", "BackR"):
                    set_r(R, f"{pre}_Thigh", rot_x(0.55 * hop))
                    set_r(R, f"{pre}_Tibia", rot_x(-0.65 * hop))
                    set_r(R, f"{pre}_Tarsus", rot_x(0.45 * hop))
                for pre in ("FrontL", "FrontR"):
                    set_r(R, f"{pre}_Upper", rot_x(-0.32 * hop))
            elif clip_name == "swim_stroke":
                kick = math.sin(a1)
                d_pos[1] = 0.08 + 0.04 * kick
                for pre, s in (("BackL", 1.0), ("BackR", -1.0)):
                    ext = max(0.0, kick)
                    set_r(R, f"{pre}_Thigh", rot_y(-s * 0.42 * ext) @ rot_x(0.48 * ext))
                    set_r(R, f"{pre}_Tibia", rot_x(-0.55 * ext))
                for pre in ("FrontL", "FrontR"):
                    set_r(R, f"{pre}_Upper", rot_x(0.38))
            elif clip_name == "croak_call":
                set_r(R, "Head", rot_x(-0.24 * pulse))
                set_r(R, "Jaw", rot_x(0.26 * pulse))
                set_r(R, "ThroatSac", rot_x(0.52 * pulse + 0.08 * math.sin(a4) * pulse))

        # ---------------- QUADRUPEDS (Tiger, Threehorn, Glypto, Mammoth, Pronghorn) ----------------
        else:
            if clip_name in ("walk", "run", "bound_leap"):
                is_fast = clip_name in ("run", "bound_leap")
                amp = 0.42 if is_fast else (0.22 if kind == "quad_mammoth1" else 0.28)
                if clip_name == "bound_leap":
                    leap = max(0.0, math.sin(a1))
                    d_pos[1] = 0.34 * leap
                    for pre in ("FrontL", "FrontR"):
                        set_r(R, f"{pre}_Upper", rot_x(-0.48 * leap))
                        set_r(R, f"{pre}_Lower", rot_x(0.52 * leap))
                    for pre in ("BackL", "BackR"):
                        set_r(R, f"{pre}_Upper", rot_x(0.46 * leap))
                else:
                    d_pos[1] = (0.05 if is_fast else 0.025) * math.cos(a2)
                    phases = (("FrontL", 0.0), ("FrontR", 0.35 if is_fast else 0.5),
                              ("BackL", 0.55 if is_fast else 0.25), ("BackR", 0.85 if is_fast else 0.75))
                    for pre, ph0 in phases:
                        ph = (u + ph0) % 1.0
                        sw, lift = math.sin(TAU * ph), max(0.0, math.cos(TAU * ph))
                        set_r(R, f"{pre}_Upper", rot_x(-amp * sw))
                        set_r(R, f"{pre}_Lower", rot_x(amp * 1.15 * lift))
                        set_r(R, f"{pre}_Foot", rot_x(amp * sw - amp * 1.15 * lift))
                for k_t in range(1, 5):
                    set_r(R, f"Trunk{k_t}", rot_x(-0.08 * math.sin(a1 - 0.4 * k_t)))
                set_r(R, "Tail1", rot_y(0.12 * math.sin(a1)))
                set_r(R, "Tail2", rot_y(0.16 * math.sin(a1 - 0.6)))

            elif clip_name == "attack_strike":
                if kind == "quad_glypto":
                    # Pivot & violent lateral spiked Doedicurus tail-club smash!
                    swing = math.sin(a1) * pulse
                    set_r(R, "Pelvis", rot_y(0.28 * swing))
                    set_r(R, "Tail1", rot_y(0.45 * swing))
                    set_r(R, "Tail2", rot_y(0.52 * swing))
                    set_r(R, "TailClub", rot_y(0.38 * swing))
                elif kind == "quad_mammoth1":
                    set_r(R, "Neck1", rot_x(0.24 * pulse - 0.38 * strike))
                    set_r(R, "Head", rot_y(0.32 * math.sin(a2) * strike))
                    for k_t in range(1, 5):
                        set_r(R, f"Trunk{k_t}", rot_x(-0.34 * strike) @ rot_z(0.18 * math.sin(a2) * strike))
                else:
                    d_pos[2] = 0.22 * strike
                    set_r(R, "Neck1", rot_x(0.36 * pulse - 0.42 * strike))
                    set_r(R, "Head", rot_x(-0.24 * strike))
                    set_r(R, "Jaw", rot_x(0.40 * strike))
                    set_r(R, "FrontL_Upper", rot_x(-0.55 * strike))

            elif clip_name in ("rear_roar", "alert_stomp"):
                if clip_name == "alert_stomp":
                    stomp = max(0.0, math.sin(a2)) * pulse
                    set_r(R, "Neck1", rot_x(-0.18 * pulse))
                    set_r(R, "EarL", rot_z(-0.22 * pulse))
                    set_r(R, "EarR", rot_z( 0.22 * pulse))
                    set_r(R, "FrontL_Upper", rot_x(-0.48 * stomp))
                    set_r(R, "FrontL_Lower", rot_x( 0.55 * stomp))
                else:
                    d_pos[1] = 0.12 * pulse
                    set_r(R, "Spine", rot_x(-0.22 * pulse))
                    set_r(R, "Chest", rot_x(-0.20 * pulse))
                    set_r(R, "Head", rot_x(-0.22 * pulse))
                    set_r(R, "Jaw", rot_x(0.44 * pulse))
                    set_r(R, "EarL", rot_y(-0.30 * pulse))
                    set_r(R, "EarR", rot_y( 0.30 * pulse))
                    for k_t in range(1, 5):
                        set_r(R, f"Trunk{k_t}", rot_x(-0.38 * pulse))

            else:  # idle_graze
                d_pos[1] = 0.010 * math.sin(a1)
                set_r(R, "Neck1", rot_x(0.30 * pulse))
                set_r(R, "Neck2", rot_x(0.20 * pulse))
                set_r(R, "Head", rot_x(0.14 * pulse) @ rot_y(0.10 * math.sin(a2) * pulse))
                set_r(R, "EarL", rot_y(-0.14 * (0.5 + 0.5 * math.sin(a2))))
                set_r(R, "EarR", rot_y( 0.14 * (0.5 + 0.5 * math.cos(a2))))
                for k_t in range(1, 5):
                    set_r(R, f"Trunk{k_t}", rot_x(-0.16 * pulse * math.sin(a1 + 0.4 * k_t)) @ rot_z(0.10 * math.cos(a1)))
                set_r(R, "Tail1", rot_z(0.14 * math.sin(a1)))

        root_tr.append(root_rest + d_pos)
        for nm in bnames:
            q = mat_quat(R[nm])
            if rots[nm] and np.dot(rots[nm][-1], q) < 0:
                q = -q
            rots[nm].append(q)

    # Seamless loop closure
    for nm in bnames:
        rots[nm][-1] = rots[nm][0].copy() if np.dot(rots[nm][-1], rots[nm][0]) >= 0 else -rots[nm][0].copy()
    root_tr[-1] = root_tr[0].copy()
    return root_bn, np.array(root_tr, dtype=np.float32), {nm: np.array(v, dtype=np.float32) for nm, v in rots.items()}


# ==============================================================================
# 8. Multi-Species Rigged `.glb` Pack Exporter
# ==============================================================================

def export_rigged_pack_glb(
    out_path: Path,
    scene_name: str,
    generator_tag: str,
    species_list: List[Dict],
    materials_spec: List[Dict],
    images_spec: List[Tuple[bytes, str, str]],
    clip_durations: Dict[str, Tuple[float, int, bool]],
) -> float:
    g = GlbBuilder(generator_tag)
    g.j["images"] = [
        {"bufferView": g.view(img_bytes), "mimeType": mime, "name": im_nm}
        for img_bytes, mime, im_nm in images_spec
    ]
    g.j["samplers"] = [{"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497}]
    g.j["textures"] = [{"sampler": 0, "source": i} for i in range(len(images_spec))]
    g.j["materials"] = materials_spec

    nodes: List[Dict] = []
    meshes: List[Dict] = []
    skins: List[Dict] = []
    root_indices: List[int] = []
    bone_node_map: Dict[Tuple[str, str], int] = {}

    def emit_skinned_mesh(mname: str, prim_list: List[Tuple[int, Tuple]]) -> int:
        gl_prims = []
        for mat_idx, (P, N, TAN, UV, JT, WT, TRI) in prim_list:
            idx_dt = np.uint16 if len(P) < 65536 else np.uint32
            gl_prims.append({
                "attributes": {
                    "POSITION":   g.acc(P, "VEC3", 34962, minmax=True),
                    "NORMAL":     g.acc(N, "VEC3", 34962),
                    "TANGENT":    g.acc(TAN, "VEC4", 34962),
                    "TEXCOORD_0": g.acc(UV, "VEC2", 34962),
                    "JOINTS_0":   g.acc(JT, "VEC4", 34962),
                    "WEIGHTS_0":  g.acc(WT, "VEC4", 34962, normalized=True),
                },
                "indices": g.acc(TRI.reshape(-1).astype(idx_dt), "SCALAR", 34963),
                "material": mat_idx,
            })
        midx = len(meshes)
        meshes.append({"name": mname, "primitives": gl_prims})
        return midx

    def emit_rigid_mesh(mname: str, prim_list: List[Tuple[int, Tuple]]) -> int:
        gl_prims = []
        for mat_idx, (P, N, TAN, UV, _JT, _WT, TRI) in prim_list:
            idx_dt = np.uint16 if len(P) < 65536 else np.uint32
            gl_prims.append({
                "attributes": {
                    "POSITION":   g.acc(P, "VEC3", 34962, minmax=True),
                    "NORMAL":     g.acc(N, "VEC3", 34962),
                    "TANGENT":    g.acc(TAN, "VEC4", 34962),
                    "TEXCOORD_0": g.acc(UV, "VEC2", 34962),
                },
                "indices": g.acc(TRI.reshape(-1).astype(idx_dt), "SCALAR", 34963),
                "material": mat_idx,
            })
        midx = len(meshes)
        meshes.append({"name": mname, "primitives": gl_prims})
        return midx

    # Detect any tack slot name shared across >1 species in the same pack (e.g. `Slot_Cage_CauldronWild`)
    # so we emit it via `BoneAttachment3D` (`Skeleton3D/<tname>`) to prevent GLTFState `2` suffix renaming!
    tack_counts: Dict[str, int] = {}
    for sp in species_list:
        for tnm in sp["tack_slots"]:
            tack_counts[tnm] = tack_counts.get(tnm, 0) + 1
    shared_tack_names = {k for k, v in tack_counts.items() if v > 1}
    for sp in species_list:
        root_bn0, _, root_jpos0 = sp["bones"][0]
        for tnm in sp["tack_slots"]:
            if tnm in shared_tack_names:
                sp["bones"].append((tnm, root_bn0, root_jpos0))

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
                "translation": [round(float(x), 6) for x in rel],
                "rotation": [0.0, 0.0, 0.0, 1.0],
            })
        for i, (_, pa_nm, _) in enumerate(bones):
            if pa_nm is None:
                nodes[r_idx]["children"].append(j_nodes[i])
            else:
                nodes[j_nodes[bidx[pa_nm]]].setdefault("children", []).append(j_nodes[i])

        # Child anchor under every `Socket_Rider` & `HitchSocket` joint -> Godot synthesizes exact-named `BoneAttachment3D` (`Node3D`)!
        for sock_nm in sp["sockets"]:
            s_ni = j_nodes[bidx[sock_nm]]
            anchor_ni = len(nodes)
            nodes.append({
                "name": f"{sock_nm}_{sname}_Anchor",
                "translation": [0.0, 0.0, 0.0],
                "extras": {"socket_anchor": sock_nm, "species": sname},
            })
            nodes[s_ni].setdefault("children", []).append(anchor_ni)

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

        midx = emit_skinned_mesh(f"{sname}_Mesh", sp["primitives"])
        mnode_i = len(nodes)
        nodes.append({"name": f"{sname}_Mesh", "mesh": midx, "skin": skin_i})
        nodes[r_idx]["children"].append(mnode_i)

        tack_notes = []
        for tname, ttup in sp["tack_slots"].items():
            if tname in shared_tack_names:
                P_t, N_t, TAN_t, UV_t, JT_t, WT_t, TRI_t = ttup
                P_loc = (P_t.astype(np.float64) - jpos[0][None, :]).astype(np.float32)
                tmidx = emit_rigid_mesh(f"Mesh_{sname}_{tname}", [(0, (P_loc, N_t, TAN_t, UV_t, JT_t, WT_t, TRI_t))])
                tni = len(nodes)
                nodes.append({"name": f"Geom_{sname}_{tname}", "mesh": tmidx, "extras": {"tack_geom": tname, "species": sname}})
                nodes[j_nodes[bidx[tname]]].setdefault("children", []).append(tni)
                tack_notes.append(f"{tname}[BA]({len(TRI_t)}t)")
            else:
                tmidx = emit_skinned_mesh(f"{sname}_{tname}_Mesh", [(0, ttup)])
                tni = len(nodes)
                nodes.append({"name": tname, "mesh": tmidx, "skin": skin_i, "extras": {"tack_slot": True, "species": sname}})
                nodes[r_idx]["children"].append(tni)
                tack_notes.append(f"{tname}({len(ttup[6])}t)")

        all_P = np.vstack([pt[1][0] for pt in sp["primitives"]])
        bmin, bmax = all_P.min(axis=0), all_P.max(axis=0)
        print(
            f"  {sname:<26} | {len(bones):2d} joints | {sp['total_tris']:5d} tris | "
            f"W={bmax[0]-bmin[0]:4.2f}m H={bmax[1]:4.2f}m L={bmax[2]-bmin[2]:4.2f}m | "
            f"socks={sp['sockets']} | tack={tack_notes}"
        )

    # Emit all embedded `AnimationPlayer` clips (each species writes channels strictly to its declared `clips`!)
    animations: List[Dict] = []
    for clip_nm, (dur, n_fr, is_loop) in clip_durations.items():
        participating = [sp for sp in species_list if clip_nm in sp["clips"]]
        if not participating:
            continue
        t_arr = np.linspace(0.0, dur, n_fr, dtype=np.float32)
        t_acc = g.acc(t_arr, "SCALAR", minmax=True)
        samplers, channels = [], []
        for sp in participating:
            sname = sp["name"]
            root_bn, r_tr, rots_d = synthesize_species_clip(sp, clip_nm, dur, n_fr)
            p_acc = g.acc(r_tr, "VEC3", minmax=True)
            samplers.append({"input": t_acc, "output": p_acc, "interpolation": "LINEAR"})
            channels.append({"sampler": len(samplers) - 1, "target": {"node": bone_node_map[(sname, root_bn)], "path": "translation"}})
            for bnm, q_arr in rots_d.items():
                q_acc = g.acc(q_arr, "VEC4")
                samplers.append({"input": t_acc, "output": q_acc, "interpolation": "LINEAR"})
                channels.append({"sampler": len(samplers) - 1, "target": {"node": bone_node_map[(sname, bnm)], "path": "rotation"}})
        animations.append({
            "name": clip_nm,
            "samplers": samplers,
            "channels": channels,
            "extras": {"loop": is_loop},
        })

    g.j["nodes"] = nodes
    g.j["meshes"] = meshes
    g.j["skins"] = skins
    g.j["animations"] = animations
    g.j["scenes"] = [{"name": scene_name, "nodes": root_indices}]
    g.j["scene"] = 0

    glb_bytes = g.to_bytes()
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_bytes(glb_bytes)
    mib = len(glb_bytes) / (1024.0 * 1024.0)
    print(f"[OK] Wrote {out_path.relative_to(REPO_ROOT).as_posix()} ({mib:.3f} MiB, {len(species_list)} species, {len(animations)} clips).\n")
    return mib


# ==============================================================================
# 9. Main Orchestrator & `cluster3_fauna_spawner_specs.json` Emitter
# ==============================================================================

def main() -> None:
    print("=== Building Pack 1: All 13 Canon Beast Rider War-Mounts & Pack Beasts ===")
    br_alb, br_nrm, br_orm = build_br_opaque_atlas()
    bw_rgba, bw_nrm, bw_orm = build_br_wing_membrane_atlas()

    br_species = [
        build_br_quetzalcoatlus(),
        build_br_wingclaw_archaeopteryx(),
        build_br_nightwing_bat(),
        build_br_giant_dragonfly(),
        build_br_giant_spider(),
        build_br_ridge_raptor(),
        build_br_arena_tiger(),
        build_br_threehorn_tricorn(),
        build_br_hardshell_glyptodont(),
        build_br_jungle_mammoth(),
        build_br_staghorn_beetle(),
        build_br_draught_millipede(),
        build_br_loyalist_land_crab(),
    ]

    br_images = [
        (br_alb,  "image/jpeg", "br_opaque_albedo"),
        (br_nrm,  "image/jpeg", "br_opaque_normal"),
        (br_orm,  "image/jpeg", "br_opaque_orm"),
        (bw_rgba, "image/png",  "br_wing_albedo_rgba"),
        (bw_nrm,  "image/jpeg", "br_wing_normal"),
        (bw_orm,  "image/jpeg", "br_wing_orm"),
    ]
    br_materials = [
        {
            "name": "BeastRidersOpaquePBR",
            "pbrMetallicRoughness": {
                "baseColorTexture": {"index": 0},
                "metallicRoughnessTexture": {"index": 2},
                "metallicFactor": 1.0,
                "roughnessFactor": 1.0,
            },
            "normalTexture": {"index": 1, "scale": 1.0},
            "occlusionTexture": {"index": 2},
            "doubleSided": False,
        },
        {
            "name": "BeastRidersWingMembranePBR",
            "pbrMetallicRoughness": {
                "baseColorTexture": {"index": 3},
                "metallicRoughnessTexture": {"index": 5},
                "metallicFactor": 1.0,
                "roughnessFactor": 1.0,
            },
            "normalTexture": {"index": 4, "scale": 1.0},
            "occlusionTexture": {"index": 5},
            "alphaMode": "MASK",
            "alphaCutoff": 0.32,
            "doubleSided": True,
        },
    ]
    br_clips = {
        "idle_perch":    (3.20, 33, True),
        "fly_soar":      (3.00, 31, True),
        "fly_flap":      (1.20, 25, True),
        "call":          (2.20, 29, False),
        "idle_graze":    (3.40, 35, True),
        "walk":          (1.20, 25, True),
        "run":           (0.76, 21, True),
        "attack_strike": (1.50, 27, False),
        "rear_roar":     (2.20, 29, False),
    }
    export_rigged_pack_glb(
        OUT_BR_GLB, "BeastRidersMountsRigged",
        "godot/tools/build_cluster3_beast_rider_mounts.py#beast_riders",
        br_species, br_materials, br_images, br_clips
    )

    print("=== Building Pack 2: 3 Korona & Painted Highlands Rigged Fauna (STRICT 0.00 Metal) ===")
    kp_alb, kp_nrm, kp_orm, kp_orm_arr = build_korona_painted_atlas()
    kp_species = [
        build_kor_silk_colony_spider(),
        build_kor_tepui_toad_steed(),
        build_pm_cliff_pronghorn(),
    ]
    # Double-verify strict 0.00 metalness across every vertex UV of Korona & Painted fauna + tack
    H_k, W_k, _ = kp_orm_arr.shape
    for sp in kp_species:
        for _, tup in sp["primitives"] + [(0, t) for t in sp["tack_slots"].values()]:
            uv = tup[3]
            px = np.clip((uv[:, 0] * (W_k - 1)).astype(int), 0, W_k - 1)
            py = np.clip((uv[:, 1] * (H_k - 1)).astype(int), 0, H_k - 1)
            assert float(kp_orm_arr[py, px, 2].max()) == 0.0, f"Metalness > 0 on {sp['name']}!"

    kp_images = [
        (kp_alb, "image/jpeg", "kp_fauna_albedo"),
        (kp_nrm, "image/jpeg", "kp_fauna_normal"),
        (kp_orm, "image/jpeg", "kp_fauna_orm"),
    ]
    kp_materials = [{
        "name": "KoronaPaintedFaunaPBR",
        "pbrMetallicRoughness": {
            "baseColorTexture": {"index": 0},
            "metallicRoughnessTexture": {"index": 2},
            "metallicFactor": 0.0,
            "roughnessFactor": 1.0,
        },
        "normalTexture": {"index": 1, "scale": 1.0},
        "occlusionTexture": {"index": 2},
        "doubleSided": False,
    }]
    kp_clips = {
        "idle_weave":        (3.20, 33, True),
        "walk":              (1.10, 25, True),
        "calm_sway":         (3.40, 33, True),
        "threat_rear":       (1.80, 25, False),
        "idle_throat_pulse": (2.80, 29, True),
        "walk_hop":          (1.05, 25, True),
        "swim_stroke":       (1.30, 27, True),
        "croak_call":        (2.20, 29, False),
        "idle_graze":        (3.40, 35, True),
        "bound_leap":        (0.92, 23, True),
        "alert_stomp":       (1.80, 25, False),
    }
    export_rigged_pack_glb(
        OUT_KP_GLB, "KoronaPaintedFaunaRigged",
        "godot/tools/build_cluster3_beast_rider_mounts.py#korona_painted",
        kp_species, kp_materials, kp_images, kp_clips
    )

    # Emit ready-to-merge `cluster3_fauna_spawner_specs.json` for `caravan_spawner.gd`
    pack_br_res = "res://data/vehicles/beast_riders_mounts_rigged.glb"
    pack_kp_res = "res://data/vehicles/korona_painted_fauna_rigged.glb"

    fauna_specs: Dict[str, Dict] = {}
    for sp in br_species:
        idle_c = "idle_perch" if sp["flying"] else "idle_graze"
        move_c = "fly_soar" if sp["flying"] else "walk"
        fauna_specs[sp["name"]] = {
            "glb_path": pack_br_res,
            "node_name": sp["name"],
            "tack_slots": list(sp["tack_slots"].keys()),
            "move_clip": move_c,
            "idle_clip": idle_c,
            "all_clips": sp["clips"],
            "sockets": sp["sockets"],
            "flying": sp["flying"],
            "stride_mps": sp["stride_mps"],
        }
    kp_idle_move = {
        "kor_silk_colony_spider": ("idle_weave", "walk"),
        "kor_tepui_toad_steed":   ("idle_throat_pulse", "walk_hop"),
        "pm_cliff_pronghorn":     ("idle_graze", "walk"),
    }
    for sp in kp_species:
        ic, mc = kp_idle_move[sp["name"]]
        fauna_specs[sp["name"]] = {
            "glb_path": pack_kp_res,
            "node_name": sp["name"],
            "tack_slots": list(sp["tack_slots"].keys()),
            "move_clip": mc,
            "idle_clip": ic,
            "all_clips": sp["clips"],
            "sockets": sp["sockets"],
            "flying": False,
            "stride_mps": sp["stride_mps"],
        }

    corridor_presets = {
        "br_longcrawler_train": {
            "fauna": "br_draught_millipede",
            "tack": ["Slot_Tack_LongcrawlerPanniers"],
            "trailer": "",
            "trailer_slots": [],
        },
        "br_mammoth_timber_convoy": {
            "fauna": "br_jungle_mammoth",
            "tack": ["Slot_Tack_TimberHaul"],
            "trailer": "",
            "trailer_slots": [],
        },
        "br_quetzal_sky_patrol": {
            "fauna": "br_quetzalcoatlus",
            "tack": ["Slot_Tack_SkyScout"],
            "trailer": "",
            "trailer_slots": [],
        },
        "br_raptor_warband": {
            "fauna": "br_ridge_raptor",
            "tack": ["Slot_Tack_ThreeClawWar"],
            "trailer": "",
            "trailer_slots": [],
        },
        "korona_toad_guide_pack": {
            "fauna": "kor_tepui_toad_steed",
            "tack": ["Slot_Tack_ReedGuideSaddle"],
            "trailer": "",
            "trailer_slots": [],
        },
    }

    specs_payload = {
        "PACK_CONSTANTS": {
            "FAUNA_PACK_BEAST_RIDERS": pack_br_res,
            "FAUNA_PACK_KORONA_PAINTED": pack_kp_res,
        },
        "LOOP_CLIPS_TO_REGISTER": [
            "idle_perch", "fly_soar", "fly_flap", "run",
            "idle_weave", "calm_sway", "idle_throat_pulse",
            "walk_hop", "swim_stroke", "bound_leap",
        ],
        "FAUNA_SPECS": fauna_specs,
        "CORRIDOR_PRESETS": corridor_presets,
    }
    OUT_SPECS_JSON.write_text(json.dumps(specs_payload, indent=2) + "\n", encoding="utf-8")
    print(f"[OK] Wrote {OUT_SPECS_JSON.relative_to(REPO_ROOT).as_posix()} ({len(fauna_specs)} FAUNA_SPECS, {len(corridor_presets)} CORRIDOR_PRESETS).")


if __name__ == "__main__":
    main()
