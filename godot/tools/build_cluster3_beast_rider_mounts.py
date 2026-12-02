#!/usr/bin/env python3
"""Cluster 3 Rigged War-Mounts & Regional Fauna Builder (`godot/tools/build_cluster3_beast_rider_mounts.py`).

Generates:
  1. `godot/data/vehicles/beast_riders_mounts_rigged.glb` — ALL 13 Canon Beast Rider Clan War-Mounts & Pack Beasts:
       - 8 Owner-Authored Rigged Meshy/Tripo Models imported directly from `kits/fauna/models/*.json`
         (real baked PBR textures `map`/`nrm`/`mr`, skeletons, animations, fitted cultural tack & 3D glossy eyes):
           1. `br_quetzalcoatlus`         <- `kits/fauna/models/quetzalcoatlus.json`
           2. `br_wingclaw_archaeopteryx` <- `kits/fauna/models/giant-archaeopteryx.json`
           3. `br_nightwing_bat`          <- `kits/fauna/models/giant-bat.json` (88-node skinned rig)
           4. `br_giant_dragonfly`        <- `kits/fauna/models/giant-dragonfly.json` (+ `M.mats.wing` 3-map alpha wings)
           5. `br_giant_spider`           <- `kits/fauna/models/spider.json` (`pick = 'rider'`, `eyes~hunter~long`)
          11. `br_staghorn_beetle`        <- `kits/fauna/models/staghorn-beetle.json`
          12. `br_draught_millipede`      <- `kits/fauna/models/draught-millipede.json` (17-ring 34-leg Longcrawler)
          13. `br_loyalist_land_crab`     <- `kits/fauna/models/giant-land-crab.json`
       - 5 Sculpted Multi-Bone Procedural War-Mounts w/ `add_gaze_eye` protruding orthographic glossy eyes & eyelids:
           6. `br_ridge_raptor`           (4.10 x 2.00 m sickle-clawed dromaeosaur)
           7. `br_arena_tiger`            (4.80 x 1.70 m hyperjungle sabercat)
           8. `br_threehorn_tricorn`      (4.50 x 2.40 m ceratopsian shield-charger)
           9. `br_hardshell_glyptodont`   (3.50 x 1.60 m spiked-tail Doedicurus war glyptodont)
          10. `br_jungle_mammoth`         (6.00 x 4.00 m 1-trunk Columbian forest mammoth)

  2. `godot/data/vehicles/korona_painted_fauna_rigged.glb` — 3 Korona & Painted Highlands Rigged Fauna (STRICT 0.00 metal):
       1. `kor_silk_colony_spider`    <- `kits/fauna/models/spider.json` (`pick = 'gilded'`, `eyes~rows~long`, 0.00 metal)
       2. `kor_tepui_toad_steed`      (2.20 m inner-lake Toad-Men amphibian mount w/ prominent golden horizontal-pupil gaze eyes)
       3. `pm_cliff_pronghorn`        (1.90 m Painted Highlands canyon antelope w/ large lateral horizontal-pupil gaze eyes)

  3. `godot/data/vehicles/cluster3_fauna_spawner_specs.json` — Ready-to-merge `FAUNA_SPECS` & `CORRIDOR_PRESETS`
     dictionaries for `godot/krator/caravan_spawner.gd`.
"""

from __future__ import annotations

import base64
import io
import json
import math
import struct
from pathlib import Path
from typing import Callable, Dict, List, Optional, Tuple

import numpy as np
from PIL import Image, ImageDraw

REPO_ROOT = Path(__file__).resolve().parents[2]
MAT_LIB_DIR = REPO_ROOT / "core" / "materials" / "library"
MAT_PAT_DIR = REPO_ROOT / "core" / "materials" / "patterns"
FAUNA_MODELS_DIR = REPO_ROOT / "kits" / "fauna" / "models"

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


def quat_mat(q) -> np.ndarray:
    x, y, z, w = [float(v) for v in q]
    n = math.sqrt(x * x + y * y + z * z + w * w)
    if n > 1e-12:
        x, y, z, w = x / n, y / n, z / n, w / n
    return np.array([
        [1.0 - 2.0 * (y * y + z * z), 2.0 * (x * y - z * w),       2.0 * (x * z + y * w)],
        [2.0 * (x * y + z * w),       1.0 - 2.0 * (x * x + z * z), 2.0 * (y * z - x * w)],
        [2.0 * (x * z - y * w),       2.0 * (y * z + x * w),       1.0 - 2.0 * (x * x + y * y)],
    ], dtype=np.float64)


def quat_mul(q1, q2) -> np.ndarray:
    x1, y1, z1, w1 = q1
    x2, y2, z2, w2 = q2
    out = np.array([
        w1 * x2 + x1 * w2 + y1 * z2 - z1 * y2,
        w1 * y2 - x1 * z2 + y1 * w2 + z1 * x2,
        w1 * z2 + x1 * y2 - y1 * x2 + z1 * w2,
        w1 * w2 - x1 * x2 - y1 * y2 - z1 * z2,
    ], dtype=np.float64)
    return out / max(1e-12, float(np.linalg.norm(out)))


def quat_slerp(q0, q1, alpha: float) -> np.ndarray:
    a = np.asarray(q0, dtype=np.float64)
    b = np.asarray(q1, dtype=np.float64)
    a /= max(1e-12, float(np.linalg.norm(a)))
    b /= max(1e-12, float(np.linalg.norm(b)))
    dot = float(np.dot(a, b))
    if dot < 0.0:
        b = -b
        dot = -dot
    if dot > 0.9995:
        res = a + alpha * (b - a)
        return res / max(1e-12, float(np.linalg.norm(res)))
    theta_0 = math.acos(min(1.0, max(-1.0, dot)))
    sin_0 = math.sin(theta_0)
    theta = theta_0 * alpha
    s0 = math.cos(theta) - dot * math.sin(theta) / sin_0
    s1 = math.sin(theta) / sin_0
    res = s0 * a + s1 * b
    return res / max(1e-12, float(np.linalg.norm(res)))


def trs_mat(t, q, s=(1.0, 1.0, 1.0)) -> np.ndarray:
    M = np.eye(4, dtype=np.float64)
    M[:3, :3] = quat_mat(q) * np.asarray(s, dtype=np.float64)[None, :]
    M[:3, 3] = np.asarray(t, dtype=np.float64)
    return M


def srgb_hex_to_linear(hex_str: str) -> List[float]:
    val = int(str(hex_str).replace("#", ""), 16)
    rgb = [((val >> 16) & 255) / 255.0, ((val >> 8) & 255) / 255.0, (val & 255) / 255.0]
    lin = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in rgb]
    return [round(lin[0], 6), round(lin[1], 6), round(lin[2], 6), 1.0]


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
    n_norm = np.linalg.norm(n64, axis=-1, keepdims=True)
    n64 = np.where(n_norm > 1e-8, n64 / np.maximum(n_norm, 1e-8), np.array([0.0, 1.0, 0.0]))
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


class MaterialRegistry:
    """Deduplicated image & 3-map PBR material registry for a multi-species `.glb` pack."""
    def __init__(self):
        self.images: List[Tuple[bytes, str, str]] = []
        self.img_key_map: Dict[str, int] = {}
        self.materials: List[Dict] = []
        self.mat_key_map: Dict[str, int] = {}

    def add_image(self, key: str, data: bytes, mime: str) -> int:
        if key in self.img_key_map:
            return self.img_key_map[key]
        idx = len(self.images)
        self.images.append((data, mime, key))
        self.img_key_map[key] = idx
        return idx

    def add_pbr_material(
        self,
        key: str,
        alb_idx: int,
        nrm_idx: int,
        orm_idx: int,
        metallic_factor: float = 1.0,
        roughness_factor: float = 1.0,
        base_color_factor: Optional[List[float]] = None,
        double_sided: bool = False,
        alpha_mode: Optional[str] = None,
        alpha_cutoff: float = 0.5,
    ) -> int:
        if key in self.mat_key_map:
            return self.mat_key_map[key]
        pbr: Dict = {
            "baseColorTexture": {"index": alb_idx},
            "metallicRoughnessTexture": {"index": orm_idx},
            "metallicFactor": float(metallic_factor),
            "roughnessFactor": float(roughness_factor),
        }
        if base_color_factor is not None:
            pbr["baseColorFactor"] = base_color_factor
        mat: Dict = {
            "name": key,
            "pbrMetallicRoughness": pbr,
            "normalTexture": {"index": nrm_idx, "scale": 1.0},
            "occlusionTexture": {"index": orm_idx},
            "doubleSided": bool(double_sided),
        }
        if alpha_mode == "MASK":
            mat["alphaMode"] = "MASK"
            mat["alphaCutoff"] = float(alpha_cutoff)
        elif alpha_mode == "BLEND":
            mat["alphaMode"] = "BLEND"
        idx = len(self.materials)
        self.materials.append(mat)
        self.mat_key_map[key] = idx
        return idx


# ==============================================================================
# 2. 1K PBR Texture Synthesis, Eye Tiles & Baked Model Map Decoder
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


def _encode_jpg(arr: np.ndarray, quality: int = 92) -> bytes:
    im = Image.fromarray(np.round(np.clip(arr, 0.0, 1.0) * 255.0).astype(np.uint8), mode="RGB")
    buf = io.BytesIO()
    im.save(buf, format="JPEG", quality=quality, subsampling=1, optimize=True)
    return buf.getvalue()


def _encode_png_rgb(arr_rgb: np.ndarray) -> bytes:
    im = Image.fromarray(np.round(np.clip(arr_rgb, 0.0, 1.0) * 255.0).astype(np.uint8), mode="RGB")
    buf = io.BytesIO()
    im.save(buf, format="PNG", optimize=True)
    return buf.getvalue()


def _encode_png_rgba(arr_rgba: np.ndarray) -> bytes:
    im = Image.fromarray(np.round(np.clip(arr_rgba, 0.0, 1.0) * 255.0).astype(np.uint8), mode="RGBA")
    buf = io.BytesIO()
    im.save(buf, format="PNG", optimize=True)
    return buf.getvalue()


def _decode_data_url_pil(data_url: str) -> Image.Image:
    _, b64 = data_url.split(",", 1)
    return Image.open(io.BytesIO(base64.b64decode(b64)))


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


def _paint_vivid_eye_tile(
    tw: int,
    th: int,
    iris_inner: Tuple[float, float, float],
    iris_outer: Tuple[float, float, float],
    sclera_col: Tuple[float, float, float],
    pupil_mode: str = "round",
) -> Tuple[np.ndarray, np.ndarray, np.ndarray]:
    """Synthesizes a high-contrast, glossy corneal eye tile (`rough = 0.04`, `metal = 0.00`)
    centered at `(u = 0.5, v = 0.5)` so orthographic gaze projection places sclera ring,
    limbal ring, radial-striated colored iris, jet-black pupil & crisp white catchlights
    directly facing outward on BOTH left and right eyes."""
    yy = np.broadcast_to(np.linspace(-1.0, 1.0, th)[:, None], (th, tw))
    xx = np.broadcast_to(np.linspace(-1.0, 1.0, tw)[None, :], (th, tw))
    rr = np.sqrt(xx * xx + yy * yy)
    ang = np.arctan2(yy, xx)

    # Radial iris fibers + subtle collarette ring (iris fills ~80% of visible cornea for authentic wildlife anatomy!)
    fibers = 0.5 + 0.35 * np.sin(ang * 32.0 + 3.5 * np.sin(rr * 9.0)) + 0.15 * np.cos(ang * 53.0)
    collarette = np.exp(-(((rr - 0.40) / 0.09) ** 2))
    iris_t = np.clip((rr - 0.22) / 0.58, 0.0, 1.0)
    c_in = np.array(iris_inner, dtype=np.float64)[None, None, :]
    c_out = np.array(iris_outer, dtype=np.float64)[None, None, :]
    iris_rgb = (c_in * (1.0 - iris_t[:, :, None]) + c_out * iris_t[:, :, None]) * (
        0.80 + 0.36 * fibers[:, :, None] + 0.24 * collarette[:, :, None]
    )

    # Dark limbal ring framing the large colored iris against a subtle warm sclera margin
    limbal = np.exp(-(((rr - 0.80) / 0.055) ** 2))
    in_iris = 1.0 - smoothstep(0.77, 0.83, rr)

    # Subtle warm sclera margin + dark outer eyelid-shadow rim
    scl_rgb = (np.array(sclera_col, dtype=np.float64) * 0.84)[None, None, :] * (
        1.0 - 0.25 * smoothstep(0.80, 0.94, rr)[:, :, None]
    )
    outer_rim = smoothstep(0.89, 0.99, rr)

    # Pupil shape (`slit`, `horiz`, `round`, or `arthropod`)
    if pupil_mode == "slit":
        p_dist = np.sqrt((xx / 0.14) ** 2 + (yy / 0.46) ** 2)
        pupil = 1.0 - smoothstep(0.84, 1.02, p_dist)
    elif pupil_mode == "horiz":
        p_dist = np.maximum(np.abs(xx) / 0.40, np.abs(yy) / 0.14) + 0.16 * ((xx / 0.40) ** 2)
        pupil = 1.0 - smoothstep(0.86, 1.02, p_dist)
    elif pupil_mode == "arthropod":
        hex_f = 0.5 + 0.5 * np.cos(xx * TAU * 18.0) * np.cos(yy * TAU * 18.0)
        iris_rgb = (c_in * (1.0 - smoothstep(0.0, 0.76, rr)[:, :, None]) + c_out * smoothstep(0.0, 0.76, rr)[:, :, None]) * (
            0.84 + 0.28 * hex_f[:, :, None]
        )
        in_iris = 1.0 - smoothstep(0.84, 0.93, rr)
        limbal = np.exp(-(((rr - 0.86) / 0.06) ** 2))
        pupil = 1.0 - smoothstep(0.22, 0.36, rr)
    else:  # "round"
        pupil = 1.0 - smoothstep(0.32, 0.37, rr)

    base = iris_rgb * in_iris[:, :, None] + scl_rgb * (1.0 - in_iris[:, :, None])
    dark_col = np.array([0.03, 0.025, 0.025])[None, None, :]
    dark_mask = np.clip(np.maximum(pupil, np.maximum(0.82 * limbal, 0.88 * outer_rim)), 0.0, 1.0)
    alb = base * (1.0 - dark_mask[:, :, None]) + dark_col * dark_mask[:, :, None]

    # Crisp upper-forward white corneal specular catchlight (`xx = +0.22, yy = -0.24`) + soft secondary reflex
    hl1 = 1.0 - smoothstep(0.085, 0.135, np.sqrt((xx - 0.22) ** 2 + (yy + 0.24) ** 2))
    hl2 = 0.55 * (1.0 - smoothstep(0.040, 0.075, np.sqrt((xx + 0.18) ** 2 + (yy - 0.26) ** 2)))
    hl = np.clip(hl1 + hl2, 0.0, 1.0)
    alb = alb * (1.0 - hl[:, :, None]) + np.array([0.99, 0.99, 0.98])[None, None, :] * hl[:, :, None]

    # Smooth convex cornea height & ultra-glossy wet roughness (`0.04`)
    hgt = np.clip(1.0 - 0.55 * (rr * rr), 0.0, 1.0)
    if pupil_mode == "arthropod":
        hgt += 0.08 * (0.5 + 0.5 * np.cos(xx * TAU * 18.0) * np.cos(yy * TAU * 18.0))
    rgh = np.full((th, tw), 0.04, dtype=np.float64) + 0.12 * outer_rim
    return np.clip(alb, 0.01, 0.99), hgt, rgh


# --- Pack 1: Beast Riders Opaque 4x4 1K PBR Atlas ---
BR_TILES: Dict[str, Tuple[float, float, float, float]] = {
    # Row 0: Dedicated High-Resolution Glossy 3D Gaze Eye Tiles!
    "eye_predator_amber": (0.00, 0.00, 0.25, 0.25),  # Slit-pupil fiery amber-gold predator eye w/ sclera & catchlight
    "eye_herbivore_hazel":(0.25, 0.00, 0.50, 0.25),  # Round-pupil warm hazel-gold & cream-sclera eye w/ catchlight
    "eye_arthropod_ruby": (0.50, 0.00, 0.75, 0.25),  # Glossy crimson-ruby & obsidian faceted arthropod/spider eye
    "dragonfly_chitin":   (0.75, 0.00, 1.00, 0.25),  # Iridescent teal/sapphire chitin trim
    # Row 1: Raptor, Sabercat & Ceratopsian
    "spider_chitin":      (0.00, 0.25, 0.25, 0.50),  # Dark chitin & crimson/gold markings
    "raptor_feathers":    (0.25, 0.25, 0.50, 0.50),  # Barred moss-green plumage + buff belly; Bot: amber crest & scaled shank
    "tiger_stripes":      (0.50, 0.25, 0.75, 0.50),  # Burnt-orange hyperjungle tiger pelt w/ black stripes; Bot: white ruff
    "threehorn_hide":     (0.75, 0.25, 1.00, 0.50),  # Olive-slate ceratopsian scutes; Bot: crimson-ochre eye-spot frill
    # Row 2: Glyptodont, Jungle Mammoth, Chitin & Rings
    "glypto_rosettes":    (0.00, 0.50, 0.25, 0.75),  # Ochre/umber hexagonal rosette carapace; Bot: grey belly & tail club
    "mammoth_jungle":     (0.25, 0.50, 0.50, 0.75),  # Creased grey-brown pachyderm hide; Bot: russet hair locks & Schreger ivory
    "staghorn_crab":      (0.50, 0.50, 0.75, 0.75),  # Emerald/gold & terracotta chitin trim
    "millipede_rings":    (0.75, 0.50, 1.00, 0.75),  # Mahogany tergite + ochre collar & rust trim
    # Row 3: Beast Rider Cultural Tack, Silk, Ironwood, Glow-Fungus & Hardware
    "br_ironwood_cane":   (0.00, 0.75, 0.25, 1.00),  # Carved dark ironwood saddle/cage bars; Bot: plaited rattan/cane howdah
    "br_leather_claw":    (0.25, 0.75, 0.50, 1.00),  # Oiled rawhide w/ Green Three-Claw slash; Bot: Loyalist crimson lacquer
    "br_gossamer_glow":   (0.50, 0.75, 0.75, 1.00),  # Golden-Cable woven spider-silk cloth; Bot: bioluminescent glow-fungus & horn
    "br_hdw_eyes":        (0.75, 0.75, 1.00, 1.00),  # Cold-forged Girder bronze/scrap rings; Bot: glossy amber eye
}

# --- Pack 2: Korona & Painted Highlands Zero-Metal 1K PBR Atlas ---
KP_TILES: Dict[str, Tuple[float, float, float, float]] = {
    "kor_spider_eye":     (0.00, 0.00, 0.50, 0.25),  # Glossy 0.00-metal ruby-amber Arachneapolita ocellus eye w/ catchlight
    "kor_spider_legs":    (0.50, 0.00, 1.00, 0.25),  # Banded amber/sepia trim + glistening white gossamer silk (0 metal)
    "kor_toad_warty":     (0.00, 0.25, 0.50, 0.50),  # Glistening mossy-jade & ochre warty amphibian skin (0 metal)
    "kor_toad_belly_sac": (0.50, 0.25, 1.00, 0.50),  # Cream-spotted batrachian belly, vocal throat-sac & webbed toes (0 metal)
    "kor_reed_tack":      (0.00, 0.50, 0.50, 0.75),  # Plaited reed-mat saddle, cointree wood & wild-silk cordage (0.00 metal)
    "kor_chitin_glow":    (0.50, 0.50, 1.00, 0.75),  # Obsidian/pitcher-chitin toggles + bioluminescent lacefan gourd (0.00 metal)
    "pm_pronghorn_coat":  (0.00, 0.75, 0.50, 1.00),  # Rich canyon tan-ochre coat + crisp white throat bars & rump flash (0 metal)
    "pm_horn_eye":        (0.50, 0.75, 1.00, 1.00),  # Top: black keratin pronghorn/hooves; Bot: golden horizontal-pupil gaze eye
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

    # (0,0) eye_predator_amber: Fiery amber-gold slit-pupil predator eye
    put(0, 0, *_paint_vivid_eye_tile(tw, th, (0.98, 0.72, 0.14), (0.82, 0.34, 0.05), (0.94, 0.90, 0.80), "slit"))
    # (1,0) eye_herbivore_hazel: Warm hazel-gold round-pupil eye w/ bright ivory sclera ring
    put(1, 0, *_paint_vivid_eye_tile(tw, th, (0.90, 0.66, 0.22), (0.58, 0.34, 0.12), (0.95, 0.92, 0.86), "round"))
    # (2,0) eye_arthropod_ruby: Deep crimson-ruby & golden-obsidian compound/ocellus eye dome
    put(2, 0, *_paint_vivid_eye_tile(tw, th, (0.86, 0.18, 0.10), (0.28, 0.04, 0.06), (0.14, 0.06, 0.05), "arthropod"))

    # (3,0) dragonfly_chitin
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

    # (0,1) spider_chitin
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

    # (1,1) raptor_feathers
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

    # (2,1) tiger_stripes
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

    # (3,1) threehorn_hide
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

    # (0,2) glypto_rosettes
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

    # (1,2) mammoth_jungle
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

    # (2,2) staghorn_crab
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

    # (3,2) millipede_rings
    w_mlg = smoothstep(0.54, 0.60, yy)
    w_col = smoothstep(0.38, 0.44, yy) * (1.0 - w_mlg)
    ml_trg = np.array([0.29, 0.18, 0.13])[None, None, :] * (0.84 + 0.26 * f_gen[:, :, None])
    if lib_milli is not None:
        ml_trg = 0.65 * ml_trg + 0.35 * lib_milli
    ml_col = np.array([0.74, 0.42, 0.22])[None, None, :] * (0.86 + 0.22 * f_gen[:, :, None])
    ml_mnd = np.array([0.58, 0.20, 0.13])[None, None, :] * (0.84 + 0.24 * strands[:, :, None])
    put(3, 2, ml_trg * (1.0 - w_mlg - w_col)[:, :, None] + ml_col * w_col[:, :, None] + ml_mnd * w_mlg[:, :, None],
        0.40 * f_gen + 0.30 * strands, np.full((th, tw), 0.30))

    # (0,3) br_ironwood_cane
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

    # (1,3) br_leather_claw
    im_lc = Image.new("RGB", (tw, th), (78, 48, 30))
    dlc = ImageDraw.Draw(im_lc)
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

    # (2,3) br_gossamer_glow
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

    # (3,3) br_hdw_eyes: Cold-forged Girder bronze hardware (0..0.48) | backup glossy predator eye (0.48..1.0)
    w_eye = smoothstep(0.46, 0.50, yy)
    hdw_c = np.array([0.62, 0.48, 0.28])[None, None, :] * (0.84 + 0.26 * f_gen[:, :, None])
    sub_eye_alb, sub_eye_hgt, sub_eye_rgh = _paint_vivid_eye_tile(tw, th // 2, (0.98, 0.70, 0.14), (0.80, 0.34, 0.05), (0.94, 0.90, 0.80), "slit")
    full_eye_alb = np.zeros_like(hdw_c)
    full_eye_alb[th // 2:] = sub_eye_alb
    full_eye_hgt = np.zeros((th, tw), dtype=np.float64)
    full_eye_hgt[th // 2:] = sub_eye_hgt
    put(3, 3, hdw_c * (1.0 - w_eye)[:, :, None] + full_eye_alb * w_eye[:, :, None],
        0.35 * f_gen * (1.0 - w_eye) + full_eye_hgt * w_eye,
        0.32 * (1.0 - w_eye) + 0.04 * w_eye, met=0.82 * (1.0 - w_eye))

    nrm_rgb, orm_rgb = _height_to_normal_and_orm(height, rough, metal, ao=ao, strength=2.6)
    return _encode_jpg(albedo, 92), _encode_jpg(nrm_rgb, 91), _encode_jpg(orm_rgb, 91)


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
        rough[y0:y0 + th, x0:x0 + tw] = np.clip(rgh, 0.04, 0.99)

    # (0,0) kor_spider_eye: Glossy 0.00-metal gilded-ruby/obsidian Arachneapolita spider ocelli eye w/ catchlight!
    put_k(0, 0, *_paint_vivid_eye_tile(tw, th, (0.90, 0.46, 0.12), (0.24, 0.05, 0.06), (0.14, 0.08, 0.05), "arthropod"))

    # (1,0) kor_spider_legs: Banded amber/sepia trim (0..0.68) + glistening white gossamer silk (0.68..1.0)
    w_slk = smoothstep(0.66, 0.72, yy)
    l_ring = (np.sin(yy * TAU * 10.0) > 0.35).astype(np.float64)
    lg_c = (
        np.array([0.68, 0.40, 0.14])[None, None, :] * (1.0 - 0.55 * l_ring[:, :, None])
        + np.array([0.24, 0.15, 0.10])[None, None, :] * (0.55 * l_ring[:, :, None])
    ) * (0.86 + 0.20 * strands[:, :, None])
    gos_c = np.array([0.95, 0.93, 0.86])[None, None, :] * (0.90 + 0.14 * strands[:, :, None])
    put_k(1, 0, lg_c * (1.0 - w_slk)[:, :, None] + gos_c * w_slk[:, :, None], 0.40 * strands, 0.32)

    # (0,1) kor_toad_warty
    warts = np.maximum(0.0, np.cos(xx * TAU * 18.0 + 1.8 * f_gen) * np.cos(yy * TAU * 10.0 - 1.8 * f_gen)) ** 2
    mottle = smoothstep(0.45, 0.68, f_gen)
    td_c = (
        np.array([0.20, 0.39, 0.22])[None, None, :] * (1.0 - 0.48 * mottle[:, :, None])
        + np.array([0.52, 0.46, 0.20])[None, None, :] * (0.48 * mottle[:, :, None])
        + np.array([0.12, 0.20, 0.12])[None, None, :] * (0.35 * warts[:, :, None])
    )
    if lib_toad is not None:
        td_c = 0.62 * td_c + 0.38 * lib_toad
    put_k(0, 1, td_c, 0.78 * warts + 0.22 * f_gen, 0.22 + 0.18 * (1.0 - warts))

    # (1,1) kor_toad_belly_sac
    w_sac = smoothstep(0.50, 0.58, yy)
    spots = (f_gen > 0.66).astype(np.float64)
    tb_c = np.array([0.82, 0.79, 0.64])[None, None, :] * (1.0 - 0.32 * spots[:, :, None])
    ts_c = np.array([0.84, 0.68, 0.48])[None, None, :] * (0.88 + 0.18 * np.sin(xx * TAU * 20.0)[:, :, None])
    put_k(1, 1, tb_c * (1.0 - w_sac)[:, :, None] + ts_c * w_sac[:, :, None], 0.30 * f_gen, 0.26)

    # (0,2) kor_reed_tack
    w_wd = smoothstep(0.52, 0.58, yy)
    plait = 0.5 + 0.5 * np.sin(xx * TAU * 24.0 + 0.6 * np.sin(yy * TAU * 18.0))
    rd_c = np.array([0.64, 0.56, 0.34])[None, None, :] * (0.78 + 0.34 * plait[:, :, None])
    if lib_reed is not None:
        rd_c = 0.58 * rd_c + 0.42 * lib_reed
    ct_c = np.array([0.42, 0.29, 0.18])[None, None, :] * (0.82 + 0.28 * strands[:, :, None])
    put_k(0, 2, rd_c * (1.0 - w_wd)[:, :, None] + ct_c * w_wd[:, :, None],
          0.72 * plait * (1.0 - w_wd) + 0.45 * strands * w_wd, 0.68 * (1.0 - w_wd) + 0.54 * w_wd)

    # (1,2) kor_chitin_glow
    w_lg = smoothstep(0.52, 0.58, yy)
    ob_c = np.array([0.14, 0.12, 0.15])[None, None, :] * (0.82 + 0.28 * f_gen[:, :, None])
    lf_c = np.array([0.36, 0.90, 0.72])[None, None, :] * (0.84 + 0.22 * f_gen[:, :, None])
    put_k(1, 2, ob_c * (1.0 - w_lg)[:, :, None] + lf_c * w_lg[:, :, None], 0.25 * f_gen, 0.16 * (1.0 - w_lg) + 0.28 * w_lg)

    # (0,3) pm_pronghorn_coat
    w_wht = smoothstep(0.56, 0.62, yy)
    pr_tan = np.array([0.74, 0.47, 0.24])[None, None, :] * (0.84 + 0.26 * (0.6 * f_fur + 0.4 * strands)[:, :, None])
    if lib_fur is not None:
        pr_tan = 0.68 * pr_tan + 0.32 * (lib_fur * np.array([1.2, 0.9, 0.65])[None, None, :])
    pr_wht = np.array([0.93, 0.91, 0.86])[None, None, :] * (0.88 + 0.16 * strands[:, :, None])
    put_k(0, 3, pr_tan * (1.0 - w_wht)[:, :, None] + pr_wht * w_wht[:, :, None], 0.48 * strands + 0.30 * f_fur, 0.72)

    # (1,3) pm_horn_eye: Black ridged pronghorn/hooves (0..0.50) | vivid golden horizontal-pupil gaze eye (0.50..1.0)!
    w_ey = smoothstep(0.48, 0.51, yy)
    hr_c = np.array([0.15, 0.14, 0.13])[None, None, :] * (0.82 + 0.28 * strands[:, :, None])
    sub_ey_alb, sub_ey_hgt, sub_ey_rgh = _paint_vivid_eye_tile(
        tw, th // 2, (0.98, 0.80, 0.18), (0.76, 0.46, 0.08), (0.94, 0.91, 0.82), "horiz"
    )
    full_ey_alb = np.zeros_like(hr_c)
    full_ey_alb[th // 2:] = sub_ey_alb
    full_ey_hgt = np.zeros((th, tw), dtype=np.float64)
    full_ey_hgt[th // 2:] = sub_ey_hgt
    full_ey_rgh = np.full((th, tw), 0.40, dtype=np.float64)
    full_ey_rgh[th // 2:] = sub_ey_rgh
    put_k(1, 3, hr_c * (1.0 - w_ey)[:, :, None] + full_ey_alb * w_ey[:, :, None],
          0.45 * strands * (1.0 - w_ey) + full_ey_hgt * w_ey,
          0.40 * (1.0 - w_ey) + full_ey_rgh * w_ey)

    nrm_rgb, orm_rgb = _height_to_normal_and_orm(height, rough, metal, strength=2.5)
    assert float(orm_rgb[..., 2].max()) == 0.0, "Zero-metal violation in Korona/Painted atlas!"
    # Lossless PNG for ORM guarantees exact 0/255 blue channel after decompression in Godot!
    orm_png = _encode_png_rgb(orm_rgb)
    dec_check = np.asarray(Image.open(io.BytesIO(orm_png)))
    assert int(dec_check[..., 2].max()) == 0, "Non-zero blue byte in encoded Korona ORM PNG!"
    return _encode_jpg(albedo, 92), _encode_jpg(nrm_rgb, 91), orm_png, orm_rgb


def register_baked_tex_triplet(
    reg: MaterialRegistry,
    prefix: str,
    tex_dict: Dict[str, str],
    zero_metal: bool = False,
    max_albedo_res: int = 1024,
) -> Tuple[int, int, int]:
    """Decodes (`map`, `nrm`, `mr`) data-URLs from `kits/fauna/models/*.json` and registers them
    in `reg` (`zero_metal=True` zeros blue channel losslessly for Korona!)."""
    im_map = _decode_data_url_pil(tex_dict["map"]).convert("RGB")
    if max(im_map.size) > max_albedo_res:
        im_map = im_map.resize((max_albedo_res, max_albedo_res), Image.Resampling.LANCZOS)
    buf_map = io.BytesIO()
    im_map.save(buf_map, format="JPEG", quality=91, subsampling=1, optimize=True)
    i_alb = reg.add_image(f"{prefix}_map", buf_map.getvalue(), "image/jpeg")

    im_nrm = _decode_data_url_pil(tex_dict["nrm"]).convert("RGB")
    if max(im_nrm.size) > 1024:
        im_nrm = im_nrm.resize((1024, 1024), Image.Resampling.LANCZOS)
    buf_nrm = io.BytesIO()
    im_nrm.save(buf_nrm, format="JPEG", quality=90, subsampling=1, optimize=True)
    i_nrm = reg.add_image(f"{prefix}_nrm", buf_nrm.getvalue(), "image/jpeg")

    im_mr = _decode_data_url_pil(tex_dict["mr"]).convert("RGB")
    arr_mr = np.asarray(im_mr, dtype=np.uint8).copy()
    if zero_metal:
        arr_mr[..., 2] = 0
        buf_mr = io.BytesIO()
        Image.fromarray(arr_mr, mode="RGB").save(buf_mr, format="PNG", optimize=True)
        mr_bytes = buf_mr.getvalue()
        assert int(np.asarray(Image.open(io.BytesIO(mr_bytes)))[..., 2].max()) == 0
        i_orm = reg.add_image(f"{prefix}_mr_0metal", mr_bytes, "image/png")
    else:
        buf_mr = io.BytesIO()
        Image.fromarray(arr_mr, mode="RGB").save(buf_mr, format="JPEG", quality=90, subsampling=1, optimize=True)
        i_orm = reg.add_image(f"{prefix}_mr", buf_mr.getvalue(), "image/jpeg")
    return i_alb, i_nrm, i_orm


def register_rgba_wing_card_material(reg: MaterialRegistry, prefix: str, mat_spec: Dict) -> int:
    """Builds a complete 3-map PBR alpha-masked wing material from `M.mats.wing` (`giant-dragonfly.json`)."""
    im_rgba = _decode_data_url_pil(mat_spec["map"]).convert("RGBA")
    arr_rgba = np.asarray(im_rgba, dtype=np.float64) / 255.0
    # Boost delicate hyaline cell alpha slightly so `MASK` (`alphaCutoff=0.10`) preserves 100% of wing cells
    # while clipping the 0-alpha exterior cleanly!
    alp = arr_rgba[..., 3]
    arr_rgba[..., 3] = np.where(alp > 0.04, np.clip(0.35 + 0.65 * alp, 0.35, 1.0), 0.0)
    i_alb = reg.add_image(f"{prefix}_rgba", _encode_png_rgba(arr_rgba), "image/png")

    vein_h = np.clip((alp - 0.30) / 0.65, 0.0, 1.0)
    rgh_val = float(mat_spec.get("roughness", 0.28))
    rgh_arr = np.full_like(vein_h, rgh_val) + 0.14 * vein_h
    met_arr = 0.18 * (1.0 - vein_h) * (alp > 0.04).astype(np.float64)
    nrm_rgb, orm_rgb = _height_to_normal_and_orm(vein_h, rgh_arr, met_arr, strength=2.2)
    i_nrm = reg.add_image(f"{prefix}_nrm", _encode_jpg(nrm_rgb, 90), "image/jpeg")
    i_orm = reg.add_image(f"{prefix}_orm", _encode_jpg(orm_rgb, 90), "image/jpeg")
    return reg.add_pbr_material(
        f"Mat_{prefix}", i_alb, i_nrm, i_orm,
        metallic_factor=1.0, roughness_factor=1.0,
        double_sided=True, alpha_mode="MASK", alpha_cutoff=0.10
    )


# ==============================================================================
# 3. Fast Vectorized Multi-Bone Skinned Mesh Sculptor (`SkinnedBuilder`) + `add_gaze_eye`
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

    def add_gaze_eye(
        self,
        side_sign: float,
        approx_pos,
        radius: float,
        head_bone,
        tile: str,
        sub_v=(0.0, 1.0),
        gaze_dir=None,
        eyelid_tile: Optional[str] = None,
        eyelid_sub=(0.02, 0.48),
        ref_pts: Optional[np.ndarray] = None,
        fwd_hint=(0.0, 0.0, 1.0),
        n_lat: int = 12,
        n_lon: int = 18,
    ) -> np.ndarray:
        """Emits a lifelike 3D glossy eyeball + sculpted upper/lower eyelids:
          1. Measures the true outer skull surface near `approx_pos` along `gaze_dir` and pushes the
             eyeball center outward so ~82% of the outer hemisphere protrudes cleanly outside the skull!
          2. Projects UVs orthographically along `gaze_dir` so sclera, colored iris, pupil & white corneal
             catchlight face directly outward toward the viewer on BOTH left and right sides!
          3. Wraps sculpted upper & lower eyelid / supraorbital brow rims around the eye socket!
        """
        approx = np.asarray(approx_pos, dtype=np.float64)
        f = normalize([side_sign * 0.78, 0.16, 0.60] if gaze_dir is None else gaze_dir)

        pts_check = ref_pts
        if pts_check is None and self.pos:
            pts_check = np.vstack(self.pos)

        ctr = approx.copy()
        if pts_check is not None and len(pts_check) > 0:
            rel = pts_check.astype(np.float64) - approx[None, :]
            t_along = rel @ f
            perp = np.linalg.norm(rel - t_along[:, None] * f[None, :], axis=-1)
            cyl_r = max(radius * 2.1, 0.065)
            mask = (perp <= cyl_r) & (t_along >= -radius * 3.0) & (t_along <= radius * 4.0)
            if np.any(mask):
                t_surf = float(np.percentile(t_along[mask], 97))
                # Ensure >= 78% of the front hemisphere protrudes outside `t_surf` (while back stays anchored!)
                t_target = t_surf - 0.22 * radius
                if t_target > -0.35 * radius:
                    ctr = approx + max(-0.15 * radius, t_target) * f

        up_ref = np.array([0.0, 1.0, 0.0], dtype=np.float64)
        if abs(float(np.dot(up_ref, f))) > 0.94:
            up_ref = np.array([0.0, 0.0, 1.0], dtype=np.float64)
        up_tan = normalize(up_ref - float(np.dot(up_ref, f)) * f)

        fh = np.asarray(fwd_hint, dtype=np.float64)
        fwd_proj = fh - float(np.dot(fh, f)) * f - float(np.dot(fh, up_tan)) * up_tan
        if float(np.linalg.norm(fwd_proj)) < 1e-6:
            fwd_tan = normalize(np.cross(up_tan, f))
        else:
            fwd_tan = normalize(fwd_proj)

        # Right-handed 3D basis `[rh_x, f, -up_tan]` with polar `cos(theta)` along `+f` (`theta=0` at cornea apex!)
        rh_x = normalize(np.cross(up_tan, f))
        thetas = np.linspace(0.0, math.pi, n_lat + 1)[:, None]
        phis = np.linspace(0.0, TAU, n_lon + 1)[None, :]
        phis[0, -1] = 0.0
        st, ct = np.sin(thetas), np.cos(thetas)
        sp, cp = np.sin(phis), np.cos(phis)

        # `theta = 0` -> `+f` (cornea apex); `theta = pi` -> `-f` (optic nerve inside skull)
        # Check winding: dP/dphi x dP/dtheta along outward normal -> `local = rh_x*(st*sp) + up_tan*(st*cp) + f*ct`
        # At theta=pi/2, phi=0: P = up_tan, dP/dphi = rh_x, dP/dtheta = -f -> rh_x x (-f) = -(-up_tan) = +up_tan! Outward!
        V_rel = (
            (radius * st * sp)[:, :, None] * rh_x[None, None, :]
            + (radius * st * cp)[:, :, None] * up_tan[None, None, :]
            + (radius * ct)[:, :, None] * f[None, None, :]
        )
        P_eye = ctr[None, None, :] + V_rel

        # Orthographic UV projection along `f` (clamped at equator so back hemisphere never mirrors pupil!)
        du = (V_rel @ fwd_tan) / max(radius, 1e-8)
        dv = (V_rel @ up_tan) / max(radius, 1e-8)
        back = (V_rel @ f) < 0.0
        if np.any(back):
            r_xy = np.maximum(np.sqrt(du * du + dv * dv), 1e-6)
            du = np.where(back, du / r_xy, du)
            dv = np.where(back, dv / r_xy, dv)
        uu = np.clip(0.5 + 0.46 * du, 0.02, 0.98)
        vv = np.clip(0.5 - 0.46 * dv, 0.02, 0.98)
        UV_eye = self.uv_fn(tile, uu, vv, sub_v=sub_v)
        self.add_grid(P_eye, UV_eye, head_bone, closed_u=True, flip=False)

        # Sculpted upper supraorbital brow / eyelid + lower eyelid rim!
        if eyelid_tile is not None:
            upper_pts = catmull_rom([
                ctr + radius * (-0.94 * fwd_tan - 0.08 * up_tan - 0.05 * f),
                ctr + radius * (-0.48 * fwd_tan + 0.78 * up_tan + 0.24 * f),
                ctr + radius * ( 0.04 * fwd_tan + 0.96 * up_tan + 0.34 * f),
                ctr + radius * ( 0.54 * fwd_tan + 0.74 * up_tan + 0.22 * f),
                ctr + radius * ( 0.96 * fwd_tan - 0.10 * up_tan - 0.04 * f),
            ], 9)
            r_up = radius * 0.24
            upper_r = [[r_up * (0.45 + 0.65 * math.sin(math.pi * (i / 8.0)))] * 2 for i in range(9)]
            self.add_tube(upper_pts, upper_r, head_bone, eyelid_tile, sub_v=eyelid_sub, n_seg=7, up_hint=f)

            lower_pts = catmull_rom([
                ctr + radius * (-0.88 * fwd_tan - 0.10 * up_tan - 0.05 * f),
                ctr + radius * (-0.42 * fwd_tan - 0.72 * up_tan + 0.18 * f),
                ctr + radius * ( 0.04 * fwd_tan - 0.86 * up_tan + 0.24 * f),
                ctr + radius * ( 0.48 * fwd_tan - 0.70 * up_tan + 0.18 * f),
                ctr + radius * ( 0.90 * fwd_tan - 0.12 * up_tan - 0.04 * f),
            ], 9)
            r_lo = radius * 0.17
            lower_r = [[r_lo * (0.45 + 0.60 * math.sin(math.pi * (i / 8.0)))] * 2 for i in range(9)]
            self.add_tube(lower_pts, lower_r, head_bone, eyelid_tile, sub_v=eyelid_sub, n_seg=6, up_hint=f)

        return ctr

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

    def add_double_sheet(self, P: np.ndarray, weights_spec, tile: str, sub_v=(0.0, 1.0), thick: float = 0.012):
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
        pts = np.asarray(joints_xyz, dtype=np.float64)
        rads = np.asarray(radii_xy, dtype=np.float64)
        if rads.ndim == 1:
            rads = np.stack([rads, rads], axis=-1)
        m_j = len(pts)
        tot_samples = (m_j - 1) * sub_per_seg + 1
        curve_p = catmull_rom(pts, tot_samples)
        curve_r = catmull_rom(rads, tot_samples)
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

    def finalize_ready_tuple(self) -> Optional[Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray]]:
        raw = self.finalize_raw()
        if raw is None:
            return None
        P, _, UV, JT, WT, TRI = raw
        N2 = compute_vertex_normals(P, TRI)
        T2 = compute_lengyel_tangents(P, N2, UV, TRI)
        return (P, N2, T2, UV, JT, WT, TRI)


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
    min_tris: int = 6500,
    max_tris: int = 15000,
) -> Dict:
    """Uniformly ground (`min_y = 0.0000`) and fit `(target_L, target_H)` for procedural species."""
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
    sx = 0.5 * (sy + sz)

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

    fin_min_y = min(float(pt[1][0][:, 1].min()) for pt in prims)
    if abs(fin_min_y) > 1e-7:
        for _, pt in prims:
            pt[0][:, 1] -= fin_min_y

    scaled_bones = []
    bidx = {b[0]: i for i, b in enumerate(bones)}
    j_world = []
    for bnm, pnm, jxyz in bones:
        jp = xform_pts(np.array([jxyz], dtype=np.float32))[0].astype(np.float64)
        jp[1] -= fin_min_y
        j_world.append(jp)
    for i, (bnm, pnm, _) in enumerate(bones):
        rel = j_world[i] if pnm is None else (j_world[i] - j_world[bidx[pnm]])
        w_mat = trs_mat(j_world[i], [0.0, 0.0, 0.0, 1.0])
        scaled_bones.append({
            "name": bnm,
            "parent": pnm,
            "loc_t": (float(rel[0]), float(rel[1]), float(rel[2])),
            "loc_q": (0.0, 0.0, 0.0, 1.0),
            "world_pos": (float(j_world[i][0]), float(j_world[i][1]), float(j_world[i][2])),
            "world_mat": w_mat,
        })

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
        "primitives": prims,
        "tack_slots": tack_prims,
        "sockets": sockets,
        "clips": clips,
        "flying": flying,
        "stride_mps": stride_mps,
        "total_tris": tot_tris,
        "imported_anims": None,
    }


# ==============================================================================
# 4. Owner-Authored Rigged Meshy/Tripo JSON Model Importer (`kits/fauna/models/`)
# ==============================================================================

def _b64_np(s: str, dt) -> np.ndarray:
    return np.frombuffer(base64.b64decode(s), dtype=dt).copy()


def _pick_family_model(F: Dict, pick_name: str) -> Dict:
    """Exact port of `pickModel(F, name)` from `kits/fauna/krator-fauna-runtime.js` (lines 90-102)."""
    p = F["picks"][pick_name]
    B = F["bodies"][p["body"]]
    meshes: Dict[str, Dict] = {}
    nodes: List[Dict] = []

    def scaled(m: Dict, sc: float) -> Dict:
        if sc == 1.0:
            return m
        m2 = dict(m)
        m2["min"] = [x * sc for x in m["min"]]
        m2["size"] = [x * sc for x in m["size"]]
        return m2

    def add_nd(n: str, parent: Optional[str], t: List[float], mesh: Optional[Dict]):
        nodes.append({"name": n, "parent": parent, "t": list(t)})
        if mesh is not None:
            meshes[n] = mesh

    for nd in B["nodes"]:
        add_nd(nd["name"], nd.get("_parent"), nd["t"], F["meshes"].get(f"{nd['name']}~{p['body']}"))
    for n in F["swap"]:
        sc = float(p.get(f"{n}Scale", 1.0))
        add_nd(n, B["par"][n], B["at"][n], scaled(F["meshes"][f"{n}~{p[n]}"], sc))
    if p.get("eyes"):
        E = F["meshes"][f"eyes~{p['eyes']}~{p['body']}"]
        add_nd("eyes", "thorax", E["at"], E)

    ix = {nd["name"]: i for i, nd in enumerate(nodes)}
    for nd in nodes:
        nd["parent"] = -1 if nd["parent"] is None else ix[nd["parent"]]

    return {
        "key": f"{F['key']}#{pick_name}",
        "scale": float(p["scale"]),
        "rest": dict(B["rest"]),
        "nodes": nodes,
        "meshes": meshes,
        "anims": B["anims"],
        "tex": F["tex"][p["body"]],
        "texs": F["tex"],
        "tint": p["tint"],
        "anchors": p.get("anchors", {}),
        "family": F["key"],
        "mats": F.get("mats"),
    }


def _project_spider_ocelli_uvs(P_world: np.ndarray, TRI: np.ndarray, uv_fn: Callable, tile: str, sub_v=(0.0, 1.0)) -> np.ndarray:
    """Finds each of the 8 connected 42-vertex spider eye spheres in `eyes~*` and projects
    outward orthographic gaze UVs onto our glossy ruby-obsidian eye tile so every ocellus gleams!"""
    n_v = len(P_world)
    par = list(range(n_v))

    def find(a: int) -> int:
        while par[a] != a:
            par[a] = par[par[a]]
            a = par[a]
        return a

    for a, b, c in TRI.reshape(-1, 3):
        ra, rb, rc = find(int(a)), find(int(b)), find(int(c))
        par[rb] = ra
        par[rc] = ra

    comps: Dict[int, List[int]] = {}
    for v_i in range(n_v):
        comps.setdefault(find(v_i), []).append(v_i)

    head_ctr = np.array([float(np.median(P_world[:, 0])), float(P_world[:, 1].min()), float(P_world[:, 2].min()) - 0.08])
    UV_out = np.zeros((n_v, 2), dtype=np.float32)
    up_ref = np.array([0.0, 1.0, 0.0])

    for v_indices in comps.values():
        idx_arr = np.array(v_indices, dtype=np.int32)
        pts = P_world[idx_arr].astype(np.float64)
        c_oc = pts.mean(axis=0)
        rad = max(float(np.linalg.norm(pts - c_oc[None, :], axis=-1).max()), 1e-5)
        f = normalize(c_oc - head_ctr + np.array([0.0, 0.12 * rad, 0.35 * rad]))
        up_t = normalize(up_ref - float(np.dot(up_ref, f)) * f)
        rh_x = normalize(np.cross(up_t, f))
        v_rel = (pts - c_oc[None, :]) / rad
        du = v_rel @ rh_x
        dv = v_rel @ up_t
        uu = np.clip(0.5 + 0.45 * du, 0.03, 0.97)
        vv = np.clip(0.5 - 0.45 * dv, 0.03, 0.97)
        UV_out[idx_arr] = uv_fn(tile, uu, vv, sub_v=sub_v).astype(np.float32)
    return UV_out


def load_json_fauna_rig(
    species_name: str,
    json_filename: str,
    pick_name: Optional[str],
    target_scale: float,
    reg: MaterialRegistry,
    atlas_mat_idx: int,
    uv_fn: Callable,
    sockets_spec: List[Tuple[str, str, Tuple[float, float, float]]],
    clips: List[str],
    flying: bool,
    stride_mps: float,
    bake_perch_bind: bool = False,
    zero_metal: bool = False,
    spider_eye_tile: Tuple[str, Tuple[float, float]] = ("eye_arthropod_ruby", (0.0, 1.0)),
) -> Tuple[Dict, Dict[str, np.ndarray], SkinnedBuilder]:
    """Loads an owner-authored rigged model from `kits/fauna/models/<json_filename>`, decodes its
    baked 3-map PBR textures, skeleton, skinning & animations at `target_scale` with exact
    `min_y == 0.0000`, and returns `(sp_pkg, part_world_pts, eye_builder_on_atlas)`."""
    raw_json = json.loads((FAUNA_MODELS_DIR / json_filename).read_text(encoding="utf-8"))
    M = _pick_family_model(raw_json, pick_name) if pick_name else raw_json

    S = float(target_scale)
    top_offset = np.array([
        -float(M["rest"]["center"][0]) * S,
        -float(M["rest"]["ground"]) * S,
        -float(M["rest"]["center"][1]) * S,
    ], dtype=np.float64)

    src_nodes = M["nodes"]
    nmap = {nd["name"]: i for i, nd in enumerate(src_nodes)}

    # Local bind transforms in meter scale S
    bind_t = [np.array(nd["t"], dtype=np.float64) * S for nd in src_nodes]
    bind_q = [np.array(nd.get("r", [0.0, 0.0, 0.0, 1.0]), dtype=np.float64) for nd in src_nodes]
    for i, nd in enumerate(src_nodes):
        if nd["parent"] < 0:
            bind_t[i] = bind_t[i] + top_offset
        bind_q[i] /= max(1e-12, float(np.linalg.norm(bind_q[i])))

    # Raw (un-animated) world matrices for `M.skin` bind reference
    raw_w_mats: List[Optional[np.ndarray]] = [None] * len(src_nodes)
    def get_raw_w(i: int) -> np.ndarray:
        if raw_w_mats[i] is not None:
            return raw_w_mats[i]
        p = src_nodes[i]["parent"]
        loc = trs_mat(bind_t[i], bind_q[i])
        raw_w_mats[i] = loc if p < 0 else (get_raw_w(p) @ loc)
        return raw_w_mats[i]
    for i in range(len(src_nodes)):
        get_raw_w(i)

    # Optionally bake `perch` t=0 rotations into bind pose (e.g. `staghorn-beetle.json`)
    if bake_perch_bind and "perch" in M["anims"]:
        for tr in M["anims"]["perch"]["tracks"]:
            ni = nmap.get(tr["node"])
            if ni is not None and tr["path"] == "quaternion":
                q0 = _b64_np(tr["v"], np.float32)[:4].astype(np.float64)
                bind_q[ni] = q0 / max(1e-12, float(np.linalg.norm(q0)))
            elif ni is not None and tr["path"] == "position":
                p0 = _b64_np(tr["v"], np.float32)[:3].astype(np.float64) * S
                bind_t[ni] = p0 + (top_offset if src_nodes[ni]["parent"] < 0 else 0.0)

    w_mats: List[Optional[np.ndarray]] = [None] * len(src_nodes)
    def get_bind_w(i: int) -> np.ndarray:
        if w_mats[i] is not None:
            return w_mats[i]
        p = src_nodes[i]["parent"]
        loc = trs_mat(bind_t[i], bind_q[i])
        w_mats[i] = loc if p < 0 else (get_bind_w(p) @ loc)
        return w_mats[i]
    for i in range(len(src_nodes)):
        get_bind_w(i)

    # Register materials and decode geometry buckets (`mat_idx -> list of (P, N, UV, JT, WT, TRI)`)
    buckets: Dict[int, List[Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray]]] = {}
    part_world_pts: Dict[str, np.ndarray] = {}

    if M.get("skin"):
        i_alb, i_nrm, i_orm = register_baked_tex_triplet(reg, species_name, M["tex"], zero_metal=zero_metal)
        mat_i = reg.add_pbr_material(
            f"Mat_{species_name}", i_alb, i_nrm, i_orm,
            metallic_factor=0.0 if zero_metal else 1.0, roughness_factor=1.0, double_sided=True
        )
        sm = M["skin"]["mesh"]
        p16 = _b64_np(sm["pos"], np.uint16).reshape(-1, 3)
        pos_top = (np.array(sm["min"], dtype=np.float64) + (p16 / 65535.0) * np.array(sm["size"], dtype=np.float64)) * S + top_offset
        n8 = _b64_np(sm["nrm"], np.int8).reshape(-1, 3).astype(np.float64) / 127.0
        u16 = _b64_np(sm["uv"], np.uint16).reshape(-1, 2).astype(np.float32) / 65535.0
        idx = _b64_np(sm["idx"], np.uint32 if sm.get("wide") else np.uint16).reshape(-1, 3).astype(np.uint32)
        j8 = _b64_np(sm["j"], np.uint8).reshape(-1, 4)
        w8_raw = _b64_np(sm["w"], np.uint8).reshape(-1, 4).astype(np.int32)
        # Ensure exact sum == 255 on every skinned vertex!
        w_sum = w8_raw.sum(axis=1)
        zero_m = w_sum == 0
        if np.any(zero_m):
            w8_raw[zero_m, 0] = 255
            w_sum[zero_m] = 255
        w_flt = w8_raw.astype(np.float64) / w_sum[:, None]
        w8_norm = np.round(w_flt * 255.0).astype(np.int32)
        w8_norm[:, 0] += 255 - w8_norm.sum(axis=1)
        WT = np.clip(w8_norm, 0, 255).astype(np.uint8)

        if bake_perch_bind:
            skin_mats = np.array([w_mats[b] @ np.linalg.inv(raw_w_mats[b]) for b in range(len(src_nodes))])
            pos4 = np.column_stack([pos_top, np.ones(len(pos_top))])
            wf = WT.astype(np.float64) / 255.0
            P_w = sum(np.einsum("nij,nj->ni", skin_mats[j8[:, k]][:, :3, :], pos4) * wf[:, k:k + 1] for k in range(4))
            N_w = sum(np.einsum("nij,nj->ni", skin_mats[j8[:, k]][:, :3, :3], n8) * wf[:, k:k + 1] for k in range(4))
        else:
            P_w = pos_top
            N_w = n8
        nlen = np.maximum(np.linalg.norm(N_w, axis=-1, keepdims=True), 1e-8)
        N_w = (N_w / nlen).astype(np.float32)
        buckets.setdefault(mat_i, []).append((P_w.astype(np.float32), N_w, u16, j8, WT, idx))
        part_world_pts["skin"] = P_w.copy()
        for b_i, nd in enumerate(src_nodes):
            m_b = j8[:, 0] == b_i
            if np.any(m_b):
                part_world_pts[nd["name"]] = P_w[m_b].copy()
    else:
        part_mat_override: Dict[str, int] = {}
        if M.get("family"):
            src_trips: Dict[str, Tuple[int, int, int]] = {}
            for part_nm, m in M["meshes"].items():
                src = m["src"]
                if src == "eye":
                    part_mat_override[part_nm] = atlas_mat_idx
                    continue
                if src not in src_trips:
                    src_trips[src] = register_baked_tex_triplet(
                        reg, f"{M['family']}_{src}", M["texs"][src], zero_metal=zero_metal
                    )
                i_alb, i_nrm, i_orm = src_trips[src]
                grp = "abd" if part_nm.startswith("abd") else ("legs" if part_nm.startswith("leg") else "body")
                tint_hex = M["tint"][grp]
                mkey = f"Mat_{species_name}_{src}_{grp}"
                part_mat_override[part_nm] = reg.add_pbr_material(
                    mkey, i_alb, i_nrm, i_orm,
                    metallic_factor=0.0 if zero_metal else 1.0,
                    roughness_factor=1.0,
                    base_color_factor=srgb_hex_to_linear(tint_hex),
                    double_sided=True,
                )
        else:
            i_alb, i_nrm, i_orm = register_baked_tex_triplet(reg, species_name, M["tex"], zero_metal=zero_metal)
            main_mat = reg.add_pbr_material(
                f"Mat_{species_name}", i_alb, i_nrm, i_orm,
                metallic_factor=0.0 if zero_metal else 1.0, roughness_factor=1.0, double_sided=True
            )
            for mn_k, mq in (M.get("mats") or {}).items():
                w_mat_idx = register_rgba_wing_card_material(reg, f"{species_name}_{mn_k}", mq)
                for p_nm in mq["parts"]:
                    part_mat_override[p_nm] = w_mat_idx

        for part_nm, m in M["meshes"].items():
            ni = nmap[part_nm]
            W = w_mats[ni]
            p16 = _b64_np(m["pos"], np.uint16).reshape(-1, 3)
            pos_loc = (np.array(m["min"], dtype=np.float64) + (p16 / 65535.0) * np.array(m["size"], dtype=np.float64)) * S
            n8 = _b64_np(m["nrm"], np.int8).reshape(-1, 3).astype(np.float64) / 127.0
            u16 = _b64_np(m["uv"], np.uint16).reshape(-1, 2).astype(np.float32) / 65535.0
            idx = _b64_np(m["idx"], np.uint32 if m.get("wide") else np.uint16).reshape(-1, 3).astype(np.uint32)

            P_w = (pos_loc @ W[:3, :3].T) + W[:3, 3]
            N_w = n8 @ W[:3, :3].T
            N_w /= np.maximum(np.linalg.norm(N_w, axis=-1, keepdims=True), 1e-8)

            if M.get("family") and m.get("src") == "eye":
                u16 = _project_spider_ocelli_uvs(P_w, idx, uv_fn, spider_eye_tile[0], sub_v=spider_eye_tile[1])

            JT = np.zeros((len(P_w), 4), dtype=np.uint8)
            JT[:, 0] = ni
            WT = np.zeros((len(P_w), 4), dtype=np.uint8)
            WT[:, 0] = 255

            m_idx = part_mat_override.get(part_nm, main_mat if not M.get("family") else atlas_mat_idx)
            buckets.setdefault(m_idx, []).append((P_w.astype(np.float32), N_w.astype(np.float32), u16, JT, WT, idx))
            part_world_pts[part_nm] = P_w.copy()

    # Exact `min_y == 0.0000` ground snap across all imported vertices & bones!
    min_y = min(float(tup[0][:, 1].min()) for blist in buckets.values() for tup in blist)
    if abs(min_y) > 1e-7:
        for blist in buckets.values():
            for tup in blist:
                tup[0][:, 1] -= min_y
        for k_p in part_world_pts:
            part_world_pts[k_p][:, 1] -= min_y
        for i, nd in enumerate(src_nodes):
            if nd["parent"] < 0:
                bind_t[i][1] -= min_y
        w_mats = [None] * len(src_nodes)
        for i in range(len(src_nodes)):
            get_bind_w(i)

    # Build final bone list (+ `Socket_Rider` / `HitchSocket` child joints!)
    bones_out: List[Dict] = []
    for i, nd in enumerate(src_nodes):
        p_idx = nd["parent"]
        p_nm = None if p_idx < 0 else src_nodes[p_idx]["name"]
        W = w_mats[i]
        bones_out.append({
            "name": nd["name"],
            "parent": p_nm,
            "loc_t": (float(bind_t[i][0]), float(bind_t[i][1]), float(bind_t[i][2])),
            "loc_q": (float(bind_q[i][0]), float(bind_q[i][1]), float(bind_q[i][2]), float(bind_q[i][3])),
            "world_pos": (float(W[0, 3]), float(W[1, 3]), float(W[2, 3])),
            "world_mat": W.copy(),
        })

    for sock_nm, par_nm, world_xyz in sockets_spec:
        pi = nmap[par_nm]
        Wp = w_mats[pi]
        w_pt = np.array([world_xyz[0], world_xyz[1] - min_y, world_xyz[2]], dtype=np.float64)
        # Express socket joint in `par_nm`'s local frame with world-aligned orientation (`inv(R_p)`)
        loc_pt = np.linalg.inv(Wp)[:3, :] @ np.append(w_pt, 1.0)
        q_cancel = mat_quat(Wp[:3, :3].T)
        W_sock = trs_mat(w_pt, [0.0, 0.0, 0.0, 1.0])
        bones_out.append({
            "name": sock_nm,
            "parent": par_nm,
            "loc_t": (float(loc_pt[0]), float(loc_pt[1]), float(loc_pt[2])),
            "loc_q": (float(q_cancel[0]), float(q_cancel[1]), float(q_cancel[2]), float(q_cancel[3])),
            "world_pos": (float(w_pt[0]), float(w_pt[1]), float(w_pt[2])),
            "world_mat": W_sock,
        })

    all_bnames = [b["name"] for b in bones_out]
    eye_acc = SkinnedBuilder(all_bnames, uv_fn)

    pkg = {
        "name": species_name,
        "kind": f"imported_{species_name}",
        "bones": bones_out,
        "_buckets": buckets,
        "_atlas_mat_idx": atlas_mat_idx,
        "primitives": [],
        "tack_slots": {},
        "sockets": [s[0] for s in sockets_spec],
        "clips": clips,
        "flying": flying,
        "stride_mps": stride_mps,
        "total_tris": 0,
        "imported_anims": {
            "anims": M["anims"],
            "scale": S,
            "top_offset": top_offset - np.array([0.0, min_y, 0.0]),
            "src_nodes": src_nodes,
        },
    }
    return pkg, part_world_pts, eye_acc


def finalize_imported_species(
    pkg: Dict,
    eye_acc: SkinnedBuilder,
    tack_builders: Dict[str, SkinnedBuilder],
) -> Dict:
    """Merges any added 3D glossy `eye_acc` geometry into the atlas primitive, computes Lengyel
    `TANGENT` on 100% of primitives, and finalizes cultural `Slot_Tack_*` meshes."""
    buckets = pkg.pop("_buckets")
    atlas_mat_idx = pkg.pop("_atlas_mat_idx")

    eye_raw = eye_acc.finalize_raw()
    if eye_raw is not None:
        P_e, N_e, UV_e, JT_e, WT_e, TRI_e = eye_raw
        buckets.setdefault(atlas_mat_idx, []).append((P_e, N_e, UV_e, JT_e, WT_e, TRI_e))

    prims: List[Tuple[int, Tuple]] = []
    for m_idx in sorted(buckets.keys()):
        blist = buckets[m_idx]
        Ps, Ns, UVs, JTs, WTs, TRIs = [], [], [], [], [], []
        v_off = 0
        for P, N, UV, JT, WT, TRI in blist:
            Ps.append(P); Ns.append(N); UVs.append(UV); JTs.append(JT); WTs.append(WT)
            TRIs.append(TRI + v_off)
            v_off += len(P)
        Pm = np.vstack(Ps).astype(np.float32)
        Nm = np.vstack(Ns).astype(np.float32)
        UVm = np.vstack(UVs).astype(np.float32)
        JTm = np.vstack(JTs).astype(np.uint8)
        WTm = np.vstack(WTs).astype(np.uint8)
        TRIm = np.vstack(TRIs).astype(np.uint32)
        # Re-normalize normals & compute Lengyel VEC4 tangents!
        nlen = np.linalg.norm(Nm, axis=-1, keepdims=True)
        Nm = np.where(nlen > 1e-8, Nm / np.maximum(nlen, 1e-8), np.array([0.0, 1.0, 0.0], dtype=np.float32))
        TANm = compute_lengyel_tangents(Pm, Nm, UVm, TRIm)
        prims.append((m_idx, (Pm, Nm, TANm, UVm, JTm, WTm, TRIm)))

    # Verify exact grounded `min_y == 0.0000`
    fin_min_y = min(float(pt[1][0][:, 1].min()) for pt in prims)
    if abs(fin_min_y) > 1e-6:
        for _, pt in prims:
            pt[0][:, 1] -= fin_min_y
        for b in pkg["bones"]:
            if b["parent"] is None:
                lt = b["loc_t"]
                b["loc_t"] = (lt[0], lt[1] - fin_min_y, lt[2])
            wp = b["world_pos"]
            b["world_pos"] = (wp[0], wp[1] - fin_min_y, wp[2])
            b["world_mat"][1, 3] -= fin_min_y
        pkg["imported_anims"]["top_offset"][1] -= fin_min_y

    tack_prims: Dict[str, Tuple] = {}
    for tnm, tb in tack_builders.items():
        ttup = tb.finalize_ready_tuple()
        assert ttup is not None, f"Empty tack slot {tnm} on {pkg['name']}"
        if abs(fin_min_y) > 1e-6:
            ttup[0][:, 1] -= fin_min_y
        tack_prims[tnm] = ttup

    pkg["primitives"] = prims
    pkg["tack_slots"] = tack_prims
    pkg["total_tris"] = sum(len(pt[1][6]) for pt in prims)
    return pkg


# ==============================================================================
# 5. Shared Cultural Tack Helpers (Beast Riders & Korona)
# ==============================================================================

def add_saddle_frame_and_pads(tb: SkinnedBuilder, seat_pos, body_rx: float, body_ry: float, saddle_len: float,
                              bone_w, cloth_tile: str, cloth_sub=(0.02, 0.50), wood_tile: str = "br_ironwood_cane",
                              wood_sub=(0.02, 0.48), trim_tile: str = "br_gossamer_glow", trim_sub=(0.02, 0.44)):
    sx, sy, sz = seat_pos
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
        st_top = np.array([sx + s * (body_rx * 0.86), sy - body_ry * 0.32, sz + 0.04])
        st_bot = st_top + np.array([s * 0.04, -min(0.56, body_ry * 0.95), 0.0])
        tb.add_tube([st_top, st_bot], [[0.018, 0.008], [0.018, 0.008]], bone_w, trim_tile, sub_v=trim_sub, n_seg=6)
        tb.add_torus(st_bot + np.array([0.0, -0.055, 0.0]), (0.0, 0.0, 1.0), 0.062, 0.013,
                     bone_w, wood_tile, sub_v=wood_sub, n_maj=10, n_min=6)

    angs = np.linspace(0.0, TAU, 21); angs[-1] = 0.0
    g_pts = np.column_stack([
        sx + (body_rx + 0.016) * np.sin(angs),
        (sy - body_ry) + (body_ry + 0.016) * np.cos(angs),
        np.full_like(angs, sz + 0.08 * saddle_len),
    ])
    tb.add_tube(g_pts, [[0.034, 0.012]] * 21, bone_w, trim_tile, sub_v=trim_sub, n_seg=6, cap_start=False, cap_end=False)


def add_cauldron_wild_cage(tb: SkinnedBuilder, z0: float, z1: float, y_bot: float, y_top: float, half_w: float):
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
    tb.add_torus((0.0, 0.65 * y_top, 0.55 * z1), (0.0, 0.3, 1.0), 0.28, 0.042,
                 "Neck1", "br_leather_claw", sub_v=(0.02, 0.50), n_maj=12, n_min=6)


# ==============================================================================
# 6. Pack 1 Builders: 8 Imported Meshy/Tripo Models + 5 Sculpted Mounts (All w/ Gaze Eyes!)
# ==============================================================================

FLYER_CLIPS = ["idle_perch", "fly_soar", "fly_flap", "attack_strike", "call"]
GROUND_CLIPS = ["idle_graze", "walk", "run", "attack_strike", "rear_roar"]


def build_br_quetzalcoatlus(reg: MaterialRegistry) -> Dict:
    """1. `br_quetzalcoatlus` <- `kits/fauna/models/quetzalcoatlus.json` (~9.6m open wingspan, 3.53m tall)."""
    S = 6.3 * (9.60 / 12.006)
    pkg, ppts, eye_acc = load_json_fauna_rig(
        "br_quetzalcoatlus", "quetzalcoatlus.json", None, S, reg, 0, map_br_uv,
        sockets_spec=[("Socket_Rider", "torso", (0.05, 1.94, -0.68))],
        clips=FLYER_CLIPS, flying=True, stride_mps=5.20,
    )
    h_pts = ppts["head"]
    # True skull midline X = +0.075; add vivid golden-amber eagle-raptor gaze eyes in both sockets!
    for s, ax in ((1.0, 0.215), (-1.0, -0.075)):
        eye_acc.add_gaze_eye(
            s, (ax, 3.105, 0.445), 0.054, "head",
            "eye_predator_amber", gaze_dir=(s * 0.86, 0.12, 0.49),
            eyelid_tile="threehorn_hide", eyelid_sub=(0.04, 0.46), ref_pts=h_pts,
        )
    bnames = [b["name"] for b in pkg["bones"]]
    t_mav = SkinnedBuilder(bnames, map_br_uv)
    add_saddle_frame_and_pads(t_mav, (0.05, 1.90, -0.68), 0.50, 0.42, 0.78, "torso", "br_leather_claw", (0.02, 0.50))
    for s in (-1.0, 1.0):
        t_mav.add_tube([[0.05 + s * 0.48, 1.72, -0.92], [0.05 + s * 0.54, 2.16, -1.22]],
                       [[0.060, 0.060], [0.070, 0.070]], "torso", "br_ironwood_cane", (0.54, 0.96), n_seg=8)
        for j_i in range(3):
            t_mav.add_tube([[0.05 + s * 0.54, 2.14, -1.20 + 0.03 * j_i], [0.05 + s * 0.58, 2.62, -1.42 + 0.04 * j_i]],
                           [[0.012, 0.012], [0.005, 0.005]], "torso", "br_ironwood_cane", (0.04, 0.46), n_seg=5)

    t_sct = SkinnedBuilder(bnames, map_br_uv)
    add_saddle_frame_and_pads(t_sct, (0.05, 1.90, -0.68), 0.49, 0.42, 0.68, "torso", "br_gossamer_glow", (0.02, 0.44))
    for s in (-1.0, 1.0):
        t_sct.add_box((0.05 + s * 0.50, 1.68, -0.78), (0.07, 0.14, 0.18), "torso", "br_leather_claw", (0.02, 0.50))
        t_sct.add_torus((0.05 + s * 0.46, 1.72, -0.42), (1.0, 0.0, 0.0), 0.10, 0.026, "torso", "br_gossamer_glow", (0.02, 0.44))

    return finalize_imported_species(pkg, eye_acc, {"Slot_Tack_MavParamount": t_mav, "Slot_Tack_SkyScout": t_sct})


def build_br_wingclaw_archaeopteryx(reg: MaterialRegistry) -> Dict:
    """2. `br_wingclaw_archaeopteryx` <- `kits/fauna/models/giant-archaeopteryx.json` (7.50m wingspan)."""
    S = 3.72 * (7.50 / 7.019)
    pkg, ppts, eye_acc = load_json_fauna_rig(
        "br_wingclaw_archaeopteryx", "giant-archaeopteryx.json", None, S, reg, 0, map_br_uv,
        sockets_spec=[("Socket_Rider", "torso", (0.05, 3.38, 1.85))],
        clips=FLYER_CLIPS, flying=True, stride_mps=4.60,
    )
    h_pts = ppts["head"]
    # Head mesh snout axis is `fwd = [0.571, 0, 0.821]`, lateral `+lat = [0.821, 0, -0.571]`!
    fwd_a = np.array([0.571, 0.0, 0.821])
    lat_a = np.array([0.821, 0.0, -0.571])
    for s, approx in ((1.0, (0.26, 3.96, 2.85)), (-1.0, (-0.11, 3.92, 3.07))):
        gdir = normalize(s * 0.80 * lat_a + 0.14 * np.array([0.0, 1.0, 0.0]) + 0.58 * fwd_a)
        eye_acc.add_gaze_eye(
            s, approx, 0.064, "head",
            "eye_predator_amber", gaze_dir=gdir,
            eyelid_tile="raptor_feathers", eyelid_sub=(0.80, 0.98),
            ref_pts=h_pts, fwd_hint=fwd_a,
        )
    bnames = [b["name"] for b in pkg["bones"]]
    t_pin = SkinnedBuilder(bnames, map_br_uv)
    add_saddle_frame_and_pads(t_pin, (0.05, 3.34, 1.85), 0.56, 0.48, 0.84, "torso", "br_leather_claw", (0.02, 0.50))
    t_pin.add_tube([[0.58, 3.12, 1.72], [0.62, 3.22, 2.32]], [[0.055, 0.055], [0.068, 0.068]],
                   "torso", "br_ironwood_cane", (0.02, 0.48), n_seg=8)
    return finalize_imported_species(pkg, eye_acc, {"Slot_Tack_PinnacleLance": t_pin})


def build_br_nightwing_bat(reg: MaterialRegistry) -> Dict:
    """3. `br_nightwing_bat` <- `kits/fauna/models/giant-bat.json` (88-node skinned bat, 4.20m wingspan)."""
    S = 9.193675 * (4.20 / 9.000)
    pkg, ppts, eye_acc = load_json_fauna_rig(
        "br_nightwing_bat", "giant-bat.json", None, S, reg, 0, map_br_uv,
        sockets_spec=[("Socket_Rider", "tripo_Spine_2", (0.01, 1.66, -0.40))],
        clips=FLYER_CLIPS, flying=True, stride_mps=4.20,
    )
    h_pts = ppts.get("tripo_Head_2", ppts["skin"])
    for s, ax in ((1.0, 0.108), (-1.0, -0.092)):
        eye_acc.add_gaze_eye(
            s, (ax, 2.235, 0.325), 0.046, "tripo_Head_2",
            "eye_herbivore_hazel", gaze_dir=(s * 0.52, 0.12, 0.84),
            eyelid_tile="mammoth_jungle", eyelid_sub=(0.04, 0.42), ref_pts=h_pts,
        )
    bnames = [b["name"] for b in pkg["bones"]]
    t_cav = SkinnedBuilder(bnames, map_br_uv)
    # Dorsal back pad (`-Z` in upright perch -> becomes `+Y` top saddle in horizontal `fly_soar`/`fly_flap`!)
    nr_p, nc_p = 8, 11
    P_bp = np.zeros((nr_p, nc_p, 3), dtype=np.float64)
    for i, yf in enumerate(np.linspace(1.42, 1.92, nr_p)):
        for j, uf in enumerate(np.linspace(-1.0, 1.0, nc_p)):
            ang = uf * 1.05
            P_bp[i, j] = np.array([0.01 + 0.29 * math.sin(ang), yf, -0.14 - 0.27 * math.cos(ang)])
    t_cav.add_double_sheet(P_bp, "tripo_Spine_2", "br_leather_claw", (0.02, 0.50), thick=0.018)
    # Pommel handgrip arch on upper dorsal back + chest harness straps + twin glow-fungus cresset pods!
    grip = catmull_rom([[-0.18, 1.84, -0.34], [-0.10, 1.90, -0.52], [0.12, 1.90, -0.52], [0.20, 1.84, -0.34]], 10)
    t_cav.add_tube(grip, [[0.024, 0.024]] * 10, "tripo_Spine_2", "br_ironwood_cane", (0.02, 0.48), n_seg=7)
    for y_cinch in (1.52, 1.80):
        angs = np.linspace(0.0, TAU, 21); angs[-1] = 0.0
        c_pts = np.column_stack([0.01 + 0.30 * np.sin(angs), np.full_like(angs, y_cinch), -0.10 + 0.31 * np.cos(angs)])
        t_cav.add_tube(c_pts, [[0.024, 0.010]] * 21, "tripo_Spine_2", "br_gossamer_glow", (0.02, 0.44),
                       n_seg=6, cap_start=False, cap_end=False)
    for s in (-1.0, 1.0):
        t_cav.add_ellipsoid((0.01 + s * 0.27, 1.86, 0.16), (0.055, 0.070, 0.055), "tripo_Spine_3", "br_gossamer_glow", (0.50, 0.72), n_lat=8, n_lon=10)
        t_cav.add_torus((0.01 + s * 0.27, 1.86, 0.16), (0.0, 0.0, 1.0), 0.062, 0.012, "tripo_Spine_3", "br_ironwood_cane", (0.02, 0.48), n_maj=10)

    return finalize_imported_species(pkg, eye_acc, {"Slot_Tack_CaveHarness": t_cav})


def build_br_giant_dragonfly(reg: MaterialRegistry) -> Dict:
    """4. `br_giant_dragonfly` <- `kits/fauna/models/giant-dragonfly.json` (8.20m wingspan + `M.mats.wing`)."""
    S = 3.84 * (8.20 / 7.313)
    pkg, ppts, eye_acc = load_json_fauna_rig(
        "br_giant_dragonfly", "giant-dragonfly.json", None, S, reg, 0, map_br_uv,
        sockets_spec=[("Socket_Rider", "thorax", (0.05, 1.35, 0.55))],
        clips=FLYER_CLIPS, flying=True, stride_mps=6.40,
    )
    # Add 3 glistening dorsal ocelli jewels between the giant teal compound eyes on `head`!
    h_pts = ppts["head"]
    for ox, oy, oz in ((0.0, 1.12, 1.54), (0.08, 1.10, 1.48), (-0.08, 1.10, 1.48)):
        eye_acc.add_gaze_eye(
            1.0 if ox >= 0 else -1.0, (ox, oy, oz), 0.032, "head",
            "eye_arthropod_ruby", gaze_dir=(ox * 2.0, 0.55, 0.82), ref_pts=h_pts,
        )
    bnames = [b["name"] for b in pkg["bones"]]
    t_skm = SkinnedBuilder(bnames, map_br_uv)
    add_saddle_frame_and_pads(t_skm, (0.05, 1.31, 0.55), 0.52, 0.42, 0.64, "thorax", "br_ironwood_cane", (0.54, 0.96))
    t_skm.add_box((0.05, 1.48, 0.88), (0.18, 0.11, 0.05), "thorax", "br_gossamer_glow", (0.76, 0.98), rot3=rot_x(-0.4))
    for s in (-1.0, 1.0):
        t_skm.add_tube([[0.05 + s * 0.50, 1.08, 0.36], [0.05 + s * 0.54, 1.32, -0.06]],
                       [[0.052, 0.052], [0.060, 0.060]], "thorax", "br_ironwood_cane", (0.54, 0.96), n_seg=8)

    return finalize_imported_species(pkg, eye_acc, {"Slot_Tack_ReedSkimmer": t_skm})


def build_br_giant_spider(reg: MaterialRegistry) -> Dict:
    """5. `br_giant_spider` <- `kits/fauna/models/spider.json` (`pick = 'rider'`, 6.20m leg-span)."""
    S = 4.75 * (6.20 / 7.546)
    pkg, _, eye_acc = load_json_fauna_rig(
        "br_giant_spider", "spider.json", "rider", S, reg, 0, map_br_uv,
        sockets_spec=[("Socket_Rider", "thorax", (0.01, 2.06, 0.68))],
        clips=GROUND_CLIPS, flying=False, stride_mps=2.85,
        spider_eye_tile=("eye_arthropod_ruby", (0.0, 1.0)),
    )
    bnames = [b["name"] for b in pkg["bones"]]
    t_slk = SkinnedBuilder(bnames, map_br_uv)
    add_saddle_frame_and_pads(t_slk, (0.01, 2.02, 0.68), 0.74, 0.46, 0.72, "thorax", "br_gossamer_glow", (0.02, 0.44))
    for s in (-1.0, 1.0):
        t_slk.add_tube([[s * 0.76, 2.18, -0.38], [s * 0.76, 2.18, -0.92]], [[0.20, 0.20], [0.20, 0.20]],
                       "abd", "br_gossamer_glow", (0.02, 0.44), n_seg=12)
        t_slk.add_torus((s * 0.76, 2.18, -0.38), (0.0, 0.0, 1.0), 0.22, 0.026, "abd", "br_ironwood_cane", (0.02, 0.48), n_maj=12)
        t_slk.add_torus((s * 0.76, 2.18, -0.92), (0.0, 0.0, 1.0), 0.22, 0.026, "abd", "br_ironwood_cane", (0.02, 0.48), n_maj=12)

    t_ven = SkinnedBuilder(bnames, map_br_uv)
    add_saddle_frame_and_pads(t_ven, (0.01, 2.02, 0.68), 0.74, 0.46, 0.68, "thorax", "br_leather_claw", (0.02, 0.50))
    for s in (-1.0, 1.0):
        for k_g in range(3):
            t_ven.add_ellipsoid((s * 0.82, 1.72, 0.42 + 0.28 * k_g), (0.12, 0.18, 0.12),
                                "thorax", "br_ironwood_cane", (0.54, 0.96), n_lat=8, n_lon=10)

    return finalize_imported_species(pkg, eye_acc, {"Slot_Tack_SilkWeaver": t_slk, "Slot_Tack_VenomPack": t_ven})


def build_br_ridge_raptor() -> Dict:
    """6. `br_ridge_raptor` (4.10 x 2.00 m sickle-clawed dromaeosaur w/ keen amber gaze eyes)."""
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

    acc.add_tube([[0.0, 1.69, 1.30], [0.0, 1.65, 1.63]], [[0.085, 0.05], [0.038, 0.03]], "Jaw", "raptor_feathers", (0.80, 0.98), n_seg=14)
    head_snap = np.vstack(acc.pos)
    for s in (-1.0, 1.0):
        acc.add_gaze_eye(
            s, (s * 0.105, 1.82, 1.36), 0.056, "Head",
            "eye_predator_amber", gaze_dir=(s * 0.78, 0.14, 0.61),
            eyelid_tile="raptor_feathers", eyelid_sub=(0.80, 0.98), ref_pts=head_snap,
        )
        for k_t in range(5):
            tz = 1.38 + k_t * 0.052
            acc.add_tube([[s * 0.055, 1.73, tz], [s * 0.052, 1.68, tz]], [[0.010, 0.010], [0.002, 0.002]],
                         "Head", "br_gossamer_glow", (0.76, 0.98), n_seg=5)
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

    for s, pre in ((1.0, "BackL"), (-1.0, "BackR")):
        acc.add_jointed_limb(
            [jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Tarsus"], jmap[f"{pre}_Foot"]],
            [(0.18, 0.24), (0.12, 0.13), (0.070, 0.075), (0.055, 0.055)],
            [f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Tarsus", f"{pre}_Foot"], "Pelvis",
            "raptor_feathers", (0.80, 0.98), n_seg=16, sub_per_seg=6,
            foot_r=(0.08, 0.045, 0.14), n_claws=2, claw_len=0.14
        )
        fp = jmap[f"{pre}_Foot"]
        sk_pts = catmull_rom([
            [fp[0] - s * 0.06, 0.08, fp[2] + 0.05],
            [fp[0] - s * 0.07, 0.24, fp[2] + 0.15],
            [fp[0] - s * 0.07, 0.20, fp[2] + 0.26],
            [fp[0] - s * 0.06, 0.09, fp[2] + 0.24],
        ], 10)
        sk_r = catmull_rom([[0.032, 0.032], [0.024, 0.024], [0.016, 0.016], [0.004, 0.004]], 10)
        acc.add_tube(sk_pts, sk_r, f"{pre}_Foot", "br_gossamer_glow", (0.76, 0.98), n_seg=8)

    t_war = SkinnedBuilder(bnames, map_br_uv)
    add_saddle_frame_and_pads(t_war, (0.0, 1.50, 0.08), 0.29, 0.34, 0.72, "Spine", "br_leather_claw", (0.02, 0.50))
    t_war.add_tube([[0.30, 1.36, -0.18], [0.34, 1.98, -0.46]], [[0.018, 0.018], [0.010, 0.010]], "Spine", "br_ironwood_cane", (0.02, 0.48), n_seg=6)

    t_cag = SkinnedBuilder(bnames, map_br_uv)
    add_cauldron_wild_cage(t_cag, -1.65, 1.45, 0.02, 1.96, 0.54)

    return finalize_species_package(
        "br_ridge_raptor", "biped_raptor", bones, acc, None,
        {"Slot_Tack_ThreeClawWar": t_war, "Slot_Cage_CauldronWild": t_cag}, ["Socket_Rider"],
        target_L=4.10, target_H=2.00, clips=GROUND_CLIPS, flying=False, stride_mps=2.60
    )


def build_br_arena_tiger() -> Dict:
    """7. `br_arena_tiger` (4.80 x 1.70 m hyperjungle sabercat w/ fierce forward amber gaze eyes)."""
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
        [0.0, 1.32,  0.62, 0.40, 0.42],
        [0.0, 1.38,  1.15, 0.30, 0.32],
        [0.0, 1.46,  1.58, 0.28, 0.27],
        [0.0, 1.38,  1.98, 0.16, 0.15],
    ], 50)
    b_ch = ["Tail3", "Tail2", "Tail1", "Pelvis", "Spine", "Chest", "Neck1", "Head", "Head"]
    acc.add_tube(body_c[:, :3], body_c[:, 3:5], lambda s: chain_w(s, b_ch), "tiger_stripes", (0.02, 0.65), n_seg=28)

    acc.add_tube([[0.0, 1.27, 1.62], [0.0, 1.22, 1.94]], [[0.14, 0.08], [0.10, 0.06]], "Jaw", "tiger_stripes", (0.72, 0.98), n_seg=12)
    for s in (-1.0, 1.0):
        acc.add_ellipsoid((s * 0.24, 1.38, 1.62), (0.11, 0.12, 0.12), "Head", "tiger_stripes", (0.72, 0.98), n_lat=8, n_lon=10)
    head_snap = np.vstack(acc.pos)
    for s in (-1.0, 1.0):
        acc.add_gaze_eye(
            s, (s * 0.17, 1.46, 1.68), 0.054, "Head",
            "eye_predator_amber", gaze_dir=(s * 0.60, 0.14, 0.79),
            eyelid_tile="tiger_stripes", eyelid_sub=(0.04, 0.58), ref_pts=head_snap,
        )
        eb = "EarL" if s > 0 else "EarR"
        acc.add_ellipsoid((s * 0.18, 1.67, 1.46), (0.075, 0.085, 0.035), eb, "tiger_stripes", (0.02, 0.64), n_lat=8, n_lon=10)
        fang_pts = catmull_rom([
            [s * 0.11, 1.32, 1.90],
            [s * 0.115, 1.12, 1.93],
            [s * 0.105, 0.96, 1.88],
        ], 10)
        acc.add_tube(fang_pts, catmull_rom([[0.034, 0.046], [0.024, 0.034], [0.005, 0.006]], 10),
                     "Head", "mammoth_jungle", (0.76, 0.98), n_seg=9)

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

    t_sab = SkinnedBuilder(bnames, map_br_uv)
    add_saddle_frame_and_pads(t_sab, (0.0, 1.50, 0.05), 0.36, 0.36, 0.84, "Spine", "br_leather_claw", (0.02, 0.50))
    t_sab.add_torus((0.0, 1.32, 0.96), (0.0, 0.3, 1.0), 0.34, 0.032, "Chest", "br_leather_claw", (0.02, 0.50), n_maj=14)

    t_cag = SkinnedBuilder(bnames, map_br_uv)
    add_cauldron_wild_cage(t_cag, -1.55, 1.75, 0.02, 1.68, 0.58)

    return finalize_species_package(
        "br_arena_tiger", "quad_feline", bones, acc, None,
        {"Slot_Tack_SabreProwler": t_sab, "Slot_Cage_CauldronWild": t_cag}, ["Socket_Rider"],
        target_L=4.80, target_H=1.70, clips=GROUND_CLIPS, flying=False, stride_mps=2.45
    )


def build_br_threehorn_tricorn() -> Dict:
    """8. `br_threehorn_tricorn` (4.50 x 2.40 m ceratopsian shield-charger w/ clear lateral gaze eyes)."""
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

    acc.add_tube([[0.0, 0.96, 1.88], [0.0, 0.82, 2.24]], [[0.12, 0.10], [0.03, 0.04]], "Jaw", "br_gossamer_glow", (0.76, 0.98), n_seg=10)
    acc.add_tube([[0.0, 1.18, 2.02], [0.0, 1.48, 2.22]], [[0.08, 0.08], [0.015, 0.015]], "Head", "br_gossamer_glow", (0.76, 0.98), n_seg=9)
    head_snap = np.vstack(acc.pos)
    for s in (-1.0, 1.0):
        bh = catmull_rom([[s * 0.22, 1.52, 1.62], [s * 0.30, 1.78, 2.08], [s * 0.28, 2.02, 2.48]], 14)
        acc.add_tube(bh, catmull_rom([[0.10, 0.10], [0.065, 0.065], [0.012, 0.012]], 14), "Head", "br_gossamer_glow", (0.76, 0.98), n_seg=10)
        acc.add_gaze_eye(
            s, (s * 0.30, 1.36, 1.72), 0.072, "Head",
            "eye_herbivore_hazel", gaze_dir=(s * 0.82, 0.12, 0.56),
            eyelid_tile="threehorn_hide", eyelid_sub=(0.04, 0.46), ref_pts=head_snap,
        )

    nr_f, nc_f = 10, 17
    P_fr = np.zeros((nr_f, nc_f, 3), dtype=np.float64)
    for r, rf in enumerate(np.linspace(0.12, 1.0, nr_f)):
        for c, ang in enumerate(np.linspace(-0.35, math.pi + 0.35, nc_f)):
            lx = 0.88 * rf * math.cos(ang)
            ly = 0.76 * rf * math.sin(ang)
            dish = -0.10 * (rf ** 2)
            P_fr[r, c] = np.array([0.0, 1.66, 1.42]) + rot_x(-0.62) @ np.array([lx, ly, dish])
    acc.add_double_sheet(P_fr, "Head", "threehorn_hide", (0.54, 0.98), thick=0.048)
    for k_ep in range(11):
        ang = -0.25 + (math.pi + 0.50) * (k_ep / 10.0)
        p0 = np.array([0.0, 1.66, 1.42]) + rot_x(-0.62) @ np.array([0.88 * math.cos(ang), 0.76 * math.sin(ang), -0.10])
        p1 = np.array([0.0, 1.66, 1.42]) + rot_x(-0.62) @ np.array([1.01 * math.cos(ang), 0.88 * math.sin(ang), -0.11])
        acc.add_tube([p0, p1], [[0.055, 0.045], [0.010, 0.010]], "Head", "br_gossamer_glow", (0.76, 0.98), n_seg=6)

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

    t_prw = SkinnedBuilder(bnames, map_br_uv)
    add_saddle_frame_and_pads(t_prw, (0.0, 2.02, 0.10), 0.70, 0.65, 1.05, "Spine", "br_leather_claw", (0.02, 0.50))
    for s in (-1.0, 1.0):
        t_prw.add_tube([[s * 0.29, 1.86, 2.22], [s * 0.28, 2.04, 2.52]], [[0.050, 0.050], [0.016, 0.016]],
                       "Head", "br_hdw_eyes", (0.04, 0.44), n_seg=8)
    t_prw.add_torus((0.0, 1.24, 1.08), (0.0, 0.2, 1.0), 0.56, 0.045, "Chest", "br_ironwood_cane", (0.02, 0.48), n_maj=14)

    return finalize_species_package(
        "br_threehorn_tricorn", "quad_ceratops", bones, acc, None,
        {"Slot_Tack_BatteringProw": t_prw}, ["Socket_Rider", "HitchSocket"],
        target_L=4.50, target_H=2.40, clips=GROUND_CLIPS, flying=False, stride_mps=1.55
    )


def build_br_hardshell_glyptodont() -> Dict:
    """9. `br_hardshell_glyptodont` (3.50 x 1.60 m spiked-tail Doedicurus war glyptodont w/ clear gaze eyes)."""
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
    acc.add_tube(P_dm[-1], [[0.055, 0.048]] * nc_d, "Spine", "glypto_rosettes", (0.02, 0.60), n_seg=8, cap_start=False, cap_end=False)
    acc.add_ellipsoid((0.0, 0.68, 0.02), (0.78, 0.36, 1.08), "Spine", "glypto_rosettes", (0.66, 0.98), n_lat=12, n_lon=20)

    acc.add_tube([[0.0, 0.72, 1.06], [0.0, 0.66, 1.38], [0.0, 0.52, 1.62]],
                 [[0.26, 0.26], [0.21, 0.22], [0.10, 0.12]], "Head", "glypto_rosettes", (0.66, 0.98), n_seg=16)
    acc.add_ellipsoid((0.0, 0.78, 1.36), (0.20, 0.08, 0.20), "Head", "glypto_rosettes", (0.02, 0.60), n_lat=8, n_lon=12)
    acc.add_tube([[0.0, 0.50, 1.32], [0.0, 0.45, 1.56]], [[0.12, 0.06], [0.07, 0.04]], "Jaw", "glypto_rosettes", (0.66, 0.98), n_seg=10)
    # Measure head only (not carapace overhang) so eyes sit cleanly on the sides of the casqued skull!
    head_only_pts = np.vstack(acc.pos[-3:])
    for s in (-1.0, 1.0):
        acc.add_gaze_eye(
            s, (s * 0.20, 0.67, 1.40), 0.058, "Head",
            "eye_herbivore_hazel", gaze_dir=(s * 0.76, 0.14, 0.63),
            eyelid_tile="glypto_rosettes", eyelid_sub=(0.04, 0.56), ref_pts=head_only_pts,
        )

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

    for pre, top_b in (("FrontL", "Chest"), ("FrontR", "Chest"), ("BackL", "Pelvis"), ("BackR", "Pelvis")):
        acc.add_jointed_limb(
            [jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Foot"]],
            [(0.20, 0.22), (0.18, 0.18), (0.16, 0.16)],
            [f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Foot"], top_b,
            "glypto_rosettes", (0.66, 0.98), n_seg=14, sub_per_seg=6,
            foot_r=(0.19, 0.07, 0.21), n_claws=3, claw_len=0.10
        )

    t_brk = SkinnedBuilder(bnames, map_br_uv)
    add_saddle_frame_and_pads(t_brk, (0.0, 1.60, 0.04), 0.72, 0.52, 0.96, "Spine", "br_leather_claw", (0.02, 0.50))
    for s in (-1.0, 1.0):
        t_brk.add_box((s * 0.56, 1.68, 0.02), (0.04, 0.18, 0.46), "Spine", "br_ironwood_cane", (0.54, 0.96))

    return finalize_species_package(
        "br_hardshell_glyptodont", "quad_glypto", bones, acc, None,
        {"Slot_Tack_BreakerBarding": t_brk}, ["Socket_Rider"],
        target_L=3.50, target_H=1.60, clips=GROUND_CLIPS, flying=False, stride_mps=1.10
    )


def build_br_jungle_mammoth() -> Dict:
    """10. `br_jungle_mammoth` (6.00 x 4.00 m 1-trunk Columbian forest mammoth w/ soulful hazel gaze eyes)."""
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

    body_c = catmull_rom([
        [0.0, 1.48, -2.32, 0.05, 0.05],
        [0.0, 2.48, -2.05, 0.36, 0.38],
        [0.0, 2.68, -1.48, 0.88, 0.84],
        [0.0, 2.98, -0.45, 1.06, 1.04],
        [0.0, 3.28,  0.68, 1.04, 1.12],
        [0.0, 3.24,  1.40, 0.82, 0.92],
        [0.0, 3.48,  1.92, 0.72, 0.96],
        [0.0, 2.92,  2.32, 0.42, 0.48],
    ], 42)
    acc.add_tube(body_c[:, :3], body_c[:, 3:5],
                 lambda s: chain_w(s, ["Tail2", "Tail1", "Pelvis", "Spine", "Chest", "Neck1", "Head", "Head"]),
                 "mammoth_jungle", (0.02, 0.44), n_seg=26)
    acc.add_ellipsoid((0.0, 3.96, 1.88), (0.44, 0.22, 0.42), "Head", "mammoth_jungle", (0.48, 0.72), n_lat=8, n_lon=14)
    acc.add_ellipsoid((0.0, 3.62, 0.68), (0.62, 0.24, 0.56), "Chest", "mammoth_jungle", (0.48, 0.72), n_lat=8, n_lon=14)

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

    head_snap = np.vstack(acc.pos)
    for s in (-1.0, 1.0):
        acc.add_gaze_eye(
            s, (s * 0.56, 3.28, 2.12), 0.088, "Head",
            "eye_herbivore_hazel", gaze_dir=(s * 0.80, 0.10, 0.59),
            eyelid_tile="mammoth_jungle", eyelid_sub=(0.04, 0.42), ref_pts=head_snap,
        )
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

    for pre, top_b in (("FrontL", "Chest"), ("FrontR", "Chest"), ("BackL", "Pelvis"), ("BackR", "Pelvis")):
        acc.add_jointed_limb(
            [jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Foot"]],
            [(0.46, 0.50), (0.36, 0.36), (0.34, 0.34)],
            [f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Foot"], top_b,
            "mammoth_jungle", (0.02, 0.44), n_seg=16, sub_per_seg=7,
            foot_r=(0.38, 0.11, 0.40), n_claws=4, claw_len=0.07
        )

    t_how = SkinnedBuilder(bnames, map_br_uv)
    add_saddle_frame_and_pads(t_how, (0.0, 3.62, 0.15), 1.06, 0.96, 1.55, "Spine", "br_leather_claw", (0.02, 0.50))
    for s in (-1.0, 1.0):
        t_how.add_box((s * 0.68, 3.92, 0.05), (0.05, 0.34, 0.72), "Spine", "br_ironwood_cane", (0.54, 0.96))
        for z_p in (-0.64, 0.74):
            t_how.add_tube([[s * 0.66, 3.62, z_p], [s * 0.66, 4.46, z_p]], [[0.036, 0.036], [0.030, 0.030]],
                           "Spine", "br_ironwood_cane", (0.02, 0.48), n_seg=6)
    for z_w in (-0.66, 0.76):
        t_how.add_box((0.0, 3.88, z_w), (0.68, 0.30, 0.05), "Spine", "br_ironwood_cane", (0.54, 0.96))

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


def build_br_staghorn_beetle(reg: MaterialRegistry) -> Dict:
    """11. `br_staghorn_beetle` <- `kits/fauna/models/staghorn-beetle.json` (3.70m length, baked `perch` bind)."""
    S = 2.0855 * (3.70 / 4.543)
    pkg, ppts, eye_acc = load_json_fauna_rig(
        "br_staghorn_beetle", "staghorn-beetle.json", None, S, reg, 0, map_br_uv,
        sockets_spec=[("Socket_Rider", "thorax", (0.01, 1.26, -0.36))],
        clips=GROUND_CLIPS, flying=False, stride_mps=1.50,
        bake_perch_bind=True,
    )
    h_pts = ppts["head"]
    for s, ax in ((1.0, 0.36), (-1.0, -0.34)):
        eye_acc.add_gaze_eye(
            s, (ax, 0.85, 0.44), 0.068, "head",
            "eye_arthropod_ruby", gaze_dir=(s * 0.84, 0.22, 0.50),
            eyelid_tile="staghorn_crab", eyelid_sub=(0.04, 0.46), ref_pts=h_pts,
        )
    bnames = [b["name"] for b in pkg["bones"]]
    t_ch = SkinnedBuilder(bnames, map_br_uv)
    add_saddle_frame_and_pads(t_ch, (0.01, 1.22, -0.36), 0.49, 0.36, 0.64, "thorax", "br_leather_claw", (0.02, 0.50))
    return finalize_imported_species(pkg, eye_acc, {"Slot_Tack_ChitinSaddle": t_ch})


def build_br_draught_millipede(reg: MaterialRegistry) -> Dict:
    """12. `br_draught_millipede` <- `kits/fauna/models/draught-millipede.json` (7.30m 17-ring Longcrawler)."""
    S = 3.84 * (7.30 / 7.266)
    pkg, ppts, eye_acc = load_json_fauna_rig(
        "br_draught_millipede", "draught-millipede.json", None, S, reg, 0, map_br_uv,
        sockets_spec=[
            ("Socket_Rider", "seg3",  (0.00, 0.94,  1.28)),
            ("HitchSocket",  "seg16", (0.00, 0.54, -3.60)),
        ],
        clips=GROUND_CLIPS, flying=False, stride_mps=1.15,
    )
    h_pts = ppts["head"]
    for s in (-1.0, 1.0):
        eye_acc.add_gaze_eye(
            s, (s * 0.31, 0.61, 2.98), 0.072, "head",
            "eye_arthropod_ruby", gaze_dir=(s * 0.80, 0.28, 0.53),
            eyelid_tile="millipede_rings", eyelid_sub=(0.04, 0.44), ref_pts=h_pts,
        )
    bnames = [b["name"] for b in pkg["bones"]]
    t_pan = SkinnedBuilder(bnames, map_br_uv)
    add_saddle_frame_and_pads(t_pan, (0.0, 0.90, 1.28), 0.66, 0.32, 0.54, "seg3", "br_leather_claw", (0.58, 0.96))
    for seg_nm, pz in (("seg5", 0.58), ("seg7", 0.00), ("seg9", -0.69), ("seg11", -1.35)):
        for s in (-1.0, 1.0):
            t_pan.add_box((s * 0.78, 0.72, pz), (0.17, 0.21, 0.23), seg_nm, "br_ironwood_cane", (0.54, 0.96))
        t_pan.add_tube([[-0.78, 0.91, pz], [0.78, 0.91, pz]], [[0.026, 0.016], [0.026, 0.016]],
                       seg_nm, "br_leather_claw", (0.02, 0.50), n_seg=6)

    t_cap = SkinnedBuilder(bnames, map_br_uv)
    add_saddle_frame_and_pads(t_cap, (0.0, 0.90, 1.28), 0.66, 0.32, 0.50, "seg3", "br_leather_claw", (0.58, 0.96))
    t_cap.add_box((0.0, 1.06, 1.26), (0.34, 0.09, 0.14), "seg3", "br_ironwood_cane", (0.02, 0.48))
    t_cap.add_torus((0.0, 1.16, 1.26), (1.0, 0.0, 0.0), 0.082, 0.020, "seg3", "br_hdw_eyes", (0.04, 0.44), n_maj=10)

    return finalize_imported_species(pkg, eye_acc, {"Slot_Tack_LongcrawlerPanniers": t_pan, "Slot_Tack_CapstanYoke": t_cap})


def build_br_loyalist_land_crab(reg: MaterialRegistry) -> Dict:
    """13. `br_loyalist_land_crab` <- `kits/fauna/models/giant-land-crab.json` (3.20m war-crab span)."""
    S = 1.1 * (3.20 / 1.90)
    pkg, ppts, eye_acc = load_json_fauna_rig(
        "br_loyalist_land_crab", "giant-land-crab.json", None, S, reg, 0, map_br_uv,
        sockets_spec=[("Socket_Rider", "thorax", (0.01, 2.03, -0.14))],
        clips=GROUND_CLIPS, flying=False, stride_mps=1.30,
    )
    t_pts = ppts["thorax"]
    # Eyestalk sockets sit symmetrically on the front dorsal carapace rim of `thorax`!
    for s, ax in ((1.0, 0.255), (-1.0, -0.275)):
        eye_acc.add_gaze_eye(
            s, (ax, 1.78, 0.39), 0.066, "thorax",
            "eye_arthropod_ruby", gaze_dir=(s * 0.42, 0.32, 0.85),
            eyelid_tile="staghorn_crab", eyelid_sub=(0.54, 0.96), ref_pts=t_pts,
        )
    bnames = [b["name"] for b in pkg["bones"]]
    t_loy = SkinnedBuilder(bnames, map_br_uv)
    add_saddle_frame_and_pads(t_loy, (0.01, 1.99, -0.14), 0.64, 0.38, 0.74, "thorax", "br_leather_claw", (0.58, 0.96))
    for s in (-1.0, 1.0):
        t_loy.add_box((0.01 + s * 0.54, 1.90, 0.18), (0.04, 0.20, 0.18), "thorax", "br_leather_claw", (0.58, 0.96), rot3=rot_y(s * 0.35))
    t_loy.add_tube([[0.01, 2.02, -0.48], [0.01, 2.58, -0.64]], [[0.022, 0.022], [0.014, 0.014]],
                   "thorax", "br_ironwood_cane", (0.02, 0.48), n_seg=7)

    return finalize_imported_species(pkg, eye_acc, {"Slot_Tack_LoyalistShellSaddle": t_loy})


# ==============================================================================
# 7. Pack 2 Builders: 3 Korona & Painted Highlands Fauna (STRICT 0.00 METALNESS)
# ==============================================================================

def build_kor_silk_colony_spider(reg: MaterialRegistry) -> Dict:
    """1. `kor_silk_colony_spider` <- `kits/fauna/models/spider.json` (`pick = 'gilded'`, 1.40m, 0.00 metal)."""
    S = 0.88 * (1.40 / 1.398)
    pkg, _, eye_acc = load_json_fauna_rig(
        "kor_silk_colony_spider", "spider.json", "gilded", S, reg, 0, map_kp_uv,
        sockets_spec=[],
        clips=["idle_weave", "walk", "calm_sway", "threat_rear"],
        flying=False, stride_mps=1.15,
        zero_metal=True,
        spider_eye_tile=("kor_spider_eye", (0.0, 1.0)),
    )
    return finalize_imported_species(pkg, eye_acc, {})


def build_kor_tepui_toad_steed() -> Dict:
    """2. `kor_tepui_toad_steed` (2.20 m inner-lake Toad-Men amphibian mount — prominent golden gaze eyes)."""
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

    acc.add_ellipsoid((0.0, 0.78, 1.00), (0.44, 0.11, 0.28), "Jaw", "kor_toad_belly_sac", (0.02, 0.46), n_lat=10, n_lon=16)
    acc.add_ellipsoid((0.0, 0.62, 0.92), (0.30, 0.18, 0.24), "ThroatSac", "kor_toad_belly_sac", (0.54, 0.96), n_lat=12, n_lon=18)

    # Parotoid glands & low orbital bases first, then HUGE protruding golden horizontal-pupil amphibian eyes!
    for s in (-1.0, 1.0):
        acc.add_ellipsoid((s * 0.28, 1.08, 0.93), (0.10, 0.08, 0.11), "Head", "kor_toad_warty", (0.02, 0.96), n_lat=8, n_lon=10)
        acc.add_ellipsoid((s * 0.38, 1.04, 0.66), (0.13, 0.09, 0.20), "Head", "kor_toad_warty", (0.02, 0.96), n_lat=8, n_lon=12, rot3=rot_y(s * 0.2))
    head_snap = np.vstack(acc.pos)
    for s in (-1.0, 1.0):
        acc.add_gaze_eye(
            s, (s * 0.31, 1.15, 0.96), 0.108, "Head",
            "pm_horn_eye", sub_v=(0.52, 0.98),
            gaze_dir=(s * 0.72, 0.34, 0.60),
            eyelid_tile="kor_toad_warty", eyelid_sub=(0.04, 0.92), ref_pts=head_snap,
        )

    for s, pre in ((1.0, "FrontL"), (-1.0, "FrontR")):
        acc.add_jointed_limb(
            [jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Foot"]],
            [(0.15, 0.16), (0.12, 0.12), (0.08, 0.06)],
            [f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Foot"], "Chest",
            "kor_toad_warty", (0.02, 0.96), n_seg=14, sub_per_seg=7,
            foot_r=(0.13, 0.04, 0.14), n_claws=4, claw_len=0.09,
            claw_tile="kor_toad_belly_sac", claw_sub=(0.04, 0.46)
        )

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
        flying=False, stride_mps=1.40, min_tris=6500, max_tris=13000
    )


def build_pm_cliff_pronghorn() -> Dict:
    """3. `pm_cliff_pronghorn` (1.90 m Painted Highlands canyon antelope — large lateral golden gaze eyes)."""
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

    acc.add_ellipsoid((0.0, 1.03, -0.68), (0.20, 0.19, 0.16), "Pelvis", "pm_pronghorn_coat", (0.62, 0.98), n_lat=10, n_lon=14)
    acc.add_ellipsoid((0.0, 1.32, 0.74), (0.11, 0.16, 0.11), "Neck1", "pm_pronghorn_coat", (0.62, 0.98), n_lat=8, n_lon=12)

    head_snap = np.vstack(acc.pos)
    for s in (-1.0, 1.0):
        acc.add_gaze_eye(
            s, (s * 0.095, 1.58, 0.91), 0.046, "Head",
            "pm_horn_eye", sub_v=(0.52, 0.98),
            gaze_dir=(s * 0.84, 0.14, 0.52),
            eyelid_tile="pm_pronghorn_coat", eyelid_sub=(0.04, 0.50), ref_pts=head_snap,
        )
        h_main = catmull_rom([
            [s * 0.065, 1.64, 0.88],
            [s * 0.10,  1.80, 0.88],
            [s * 0.11,  1.92, 0.85],
            [s * 0.075, 1.98, 0.78],
        ], 14)
        acc.add_tube(h_main, catmull_rom([[0.032, 0.040], [0.026, 0.032], [0.018, 0.020], [0.006, 0.006]], 14),
                     "Head", "pm_horn_eye", (0.02, 0.46), n_seg=10)
        acc.add_tube([[s * 0.10, 1.81, 0.89], [s * 0.095, 1.87, 0.98]],
                     [[0.020, 0.022], [0.006, 0.006]], "Head", "pm_horn_eye", (0.02, 0.46), n_seg=8)
        eb = "EarL" if s > 0 else "EarR"
        acc.add_ellipsoid((s * 0.13, 1.72, 0.77), (0.032, 0.10, 0.045), eb, "pm_pronghorn_coat", (0.02, 0.54),
                          n_lat=8, n_lon=10, rot3=rot_z(-s * 0.35))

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
        flying=False, stride_mps=1.95, min_tris=6500, max_tris=12500
    )


# ==============================================================================
# 8. Animation Clip Sampler (`M.anims` for 9 Imported Species + Procedural for 7)
# ==============================================================================

def _interp_track_vec(t_keys: np.ndarray, v_keys: np.ndarray, t_query: float) -> np.ndarray:
    if len(t_keys) <= 1 or t_query <= float(t_keys[0]):
        return v_keys[0].copy()
    if t_query >= float(t_keys[-1]):
        return v_keys[-1].copy()
    k = int(np.searchsorted(t_keys, t_query, side="right")) - 1
    k = max(0, min(len(t_keys) - 2, k))
    dt = float(t_keys[k + 1] - t_keys[k])
    a = (t_query - float(t_keys[k])) / max(dt, 1e-8)
    return v_keys[k] * (1.0 - a) + v_keys[k + 1] * a


def _interp_track_quat(t_keys: np.ndarray, q_keys: np.ndarray, t_query: float) -> np.ndarray:
    if len(t_keys) <= 1 or t_query <= float(t_keys[0]):
        return q_keys[0].copy()
    if t_query >= float(t_keys[-1]):
        return q_keys[-1].copy()
    k = int(np.searchsorted(t_keys, t_query, side="right")) - 1
    k = max(0, min(len(t_keys) - 2, k))
    dt = float(t_keys[k + 1] - t_keys[k])
    a = (t_query - float(t_keys[k])) / max(dt, 1e-8)
    return quat_slerp(q_keys[k], q_keys[k + 1], a)


def synthesize_imported_species_clip(
    sp: Dict, clip_name: str, dur: float, n_frames: int, is_loop: bool
) -> Tuple[Dict[str, np.ndarray], Dict[str, np.ndarray], Dict[str, np.ndarray]]:
    """Maps & resamples owner-authored `M.anims` tracks (`perch`, `walk`, `flap`, `glide`, `hover`,
    `strike`) onto every expected `caravan_spawner.gd` clip, plus natural strike/roar/call overlays."""
    imp = sp["imported_anims"]
    anims = imp["anims"]
    S = imp["scale"]
    top_off = imp["top_offset"]
    bones = sp["bones"]
    bmap = {b["name"]: b for b in bones}
    bset = set(bmap.keys())
    root_names = {b["name"] for b in bones if b["parent"] is None}

    # Discover all bones that have scale tracks in ANY clip so we emit scale channels consistently!
    scale_bones = set()
    for a_obj in anims.values():
        for tr in a_obj["tracks"]:
            if tr["path"] == "scale" and tr["node"] in bset:
                scale_bones.add(tr["node"])

    # Choose source clip & cycle multiplier
    if clip_name in ("idle_perch", "idle_graze", "idle_weave", "calm_sway"):
        src_cn = "perch" if "perch" in anims else list(anims.keys())[0]
        speed_mult = 1.0
    elif clip_name == "walk":
        src_cn = "walk" if "walk" in anims else "perch"
        speed_mult = 1.0
    elif clip_name == "run":
        src_cn = "walk" if "walk" in anims else "perch"
        speed_mult = 2.0
    elif clip_name == "fly_soar":
        src_cn = "glide" if "glide" in anims else ("hover" if "hover" in anims else ("flap" if "flap" in anims else "perch"))
        speed_mult = 1.0
    elif clip_name == "fly_flap":
        src_cn = "flap" if "flap" in anims else ("hover" if "hover" in anims else "perch")
        speed_mult = 1.0
    elif clip_name == "attack_strike":
        if "strike" in anims:
            src_cn = "strike"
        elif sp["flying"] and "hover" in anims:
            src_cn = "hover"
        elif sp["flying"] and "flap" in anims:
            src_cn = "flap"
        else:
            src_cn = "perch"
        speed_mult = 1.0
    else:  # "call", "rear_roar", "threat_rear"
        src_cn = "perch" if "perch" in anims else list(anims.keys())[0]
        speed_mult = 1.0

    src_anim = anims[src_cn]
    src_dur = max(float(src_anim["dur"]), 1e-4)
    n_cycles = max(1, int(round((dur * speed_mult) / src_dur))) if is_loop else 1

    # Decode source tracks once
    tr_pos: Dict[str, Tuple[np.ndarray, np.ndarray]] = {}
    tr_rot: Dict[str, Tuple[np.ndarray, np.ndarray]] = {}
    tr_scl: Dict[str, Tuple[np.ndarray, np.ndarray]] = {}
    for tr in src_anim["tracks"]:
        nd_nm = tr["node"]
        if nd_nm not in bset:
            continue
        tk = _b64_np(tr["t"], np.float32).astype(np.float64)
        vk = _b64_np(tr["v"], np.float32).astype(np.float64)
        if tr["path"] == "quaternion":
            tr_rot[nd_nm] = (tk, vk.reshape(-1, 4))
        elif tr["path"] == "position":
            vp = vk.reshape(-1, 3) * S
            if nd_nm in root_names:
                vp = vp + top_off[None, :]
            tr_pos[nd_nm] = (tk, vp)
        elif tr["path"] == "scale":
            tr_scl[nd_nm] = (tk, vk.reshape(-1, 3))

    # Determine which bones get translation/rotation/scale channels
    pos_targets = set(tr_pos.keys()) | root_names
    rot_targets = [b["name"] for b in bones if not b["name"].startswith("Socket_") and not b["name"].startswith("HitchSocket")]

    out_pos: Dict[str, List[np.ndarray]] = {nm: [] for nm in pos_targets}
    out_rot: Dict[str, List[np.ndarray]] = {nm: [] for nm in rot_targets}
    out_scl: Dict[str, List[np.ndarray]] = {nm: [] for nm in scale_bones}

    times = np.linspace(0.0, dur, n_frames, dtype=np.float64)
    sname = sp["name"]

    for t in times:
        u = (t / dur) % 1.0
        a1 = TAU * u
        a2 = TAU * 2.0 * u
        pulse = float(smoothstep(0.10, 0.34, u) * (1.0 - smoothstep(0.68, 0.92, u)))
        strike = float(smoothstep(0.24, 0.44, u) * (1.0 - smoothstep(0.60, 0.86, u)))

        t_src = (((u * n_cycles) % 1.0) * src_dur) if is_loop else min(src_dur, u * src_dur)

        # Overlay rotations for synthetic action clips when not natively authored
        extra_rot: Dict[str, np.ndarray] = {}
        root_delta = np.zeros(3, dtype=np.float64)

        if clip_name == "attack_strike" and "strike" not in anims:
            root_delta[2] = 0.22 * strike
            if "head" in bset:
                extra_rot["head"] = mat_quat(rot_x(-0.26 * strike))
            if "neck" in bset:
                extra_rot["neck"] = mat_quat(rot_x(0.30 * strike))
            if "jaw" in bset:
                extra_rot["jaw"] = mat_quat(rot_x(0.32 * strike))
            for lb, s_gn in (("leg0L", 1.0), ("leg0R", -1.0)):
                if lb in bset:
                    extra_rot[lb] = mat_quat(rot_x(-0.35 * strike) @ rot_z(s_gn * 0.28 * strike))
        elif clip_name in ("rear_roar", "threat_rear"):
            for tb_nm in ("thorax", "torso", "seg0", "seg1", "seg2"):
                if tb_nm in bset:
                    extra_rot[tb_nm] = mat_quat(rot_x(-0.22 * pulse))
            if "abd" in bset:
                extra_rot["abd"] = mat_quat(rot_x(0.18 * pulse))
            if "head" in bset:
                extra_rot["head"] = mat_quat(rot_x(-0.20 * pulse) @ rot_y(0.12 * math.sin(a2) * pulse))
            for lb, s_gn in (("leg0L", 1.0), ("leg0R", -1.0), ("armL", 1.0), ("armR", -1.0)):
                if lb in bset:
                    extra_rot[lb] = mat_quat(rot_z(s_gn * 0.36 * pulse) @ rot_x(-0.26 * pulse))
        elif clip_name == "call":
            if "neck" in bset:
                extra_rot["neck"] = mat_quat(rot_x(-0.20 * pulse))
            if "head" in bset:
                extra_rot["head"] = mat_quat(rot_x(-0.24 * pulse) @ rot_y(0.10 * math.sin(a2) * pulse))
        elif clip_name == "calm_sway":
            root_delta[0] = 0.03 * math.sin(a1)
            if "thorax" in bset:
                extra_rot["thorax"] = mat_quat(rot_z(0.07 * math.sin(a1)))
            if "abd" in bset:
                extra_rot["abd"] = mat_quat(rot_y(0.10 * math.sin(a1)))
        elif clip_name == "idle_weave" and sname == "kor_silk_colony_spider":
            if "abd" in bset:
                extra_rot["abd"] = mat_quat(rot_y(0.10 * math.sin(a1)) @ rot_x(0.06 * math.cos(a2)))
            if "jaw" in bset:
                extra_rot["jaw"] = mat_quat(rot_x(0.12 * math.sin(a2)))

        for nm in pos_targets:
            base_p = _interp_track_vec(*tr_pos[nm], t_src) if nm in tr_pos else np.array(bmap[nm]["loc_t"], dtype=np.float64)
            if nm in root_names:
                base_p = base_p + root_delta
            out_pos[nm].append(base_p)

        for nm in rot_targets:
            q_val = _interp_track_quat(*tr_rot[nm], t_src) if nm in tr_rot else np.array(bmap[nm]["loc_q"], dtype=np.float64)
            if nm in extra_rot:
                q_val = quat_mul(q_val, extra_rot[nm])
            if out_rot[nm] and float(np.dot(out_rot[nm][-1], q_val)) < 0.0:
                q_val = -q_val
            out_rot[nm].append(q_val)

        for nm in scale_bones:
            s_val = _interp_track_vec(*tr_scl[nm], t_src) if nm in tr_scl else np.array([1.0, 1.0, 1.0], dtype=np.float64)
            out_scl[nm].append(s_val)

    if is_loop:
        for nm in pos_targets:
            out_pos[nm][-1] = out_pos[nm][0].copy()
        for nm in rot_targets:
            q0 = out_rot[nm][0].copy()
            out_rot[nm][-1] = q0 if float(np.dot(out_rot[nm][-1], q0)) >= 0.0 else -q0
        for nm in scale_bones:
            out_scl[nm][-1] = out_scl[nm][0].copy()

    return (
        {k: np.array(v, dtype=np.float32) for k, v in out_pos.items()},
        {k: np.array(v, dtype=np.float32) for k, v in out_rot.items()},
        {k: np.array(v, dtype=np.float32) for k, v in out_scl.items()},
    )


def synthesize_procedural_species_clip(
    sp: Dict, clip_name: str, dur: float, n_frames: int
) -> Tuple[Dict[str, np.ndarray], Dict[str, np.ndarray], Dict[str, np.ndarray]]:
    kind = sp["kind"]
    bnames = [b["name"] for b in sp["bones"]]
    bset = set(bnames)
    root_bn = bnames[0]
    root_rest = np.array(sp["bones"][0]["loc_t"], dtype=np.float64)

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

        if kind == "biped_raptor":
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

        elif kind == "kor_amphibian":
            if clip_name == "idle_throat_pulse":
                sac = 0.5 + 0.5 * math.sin(a2)
                set_r(R, "Jaw", rot_x(0.08 * sac))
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
            else:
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

    for nm in bnames:
        rots[nm][-1] = rots[nm][0].copy() if np.dot(rots[nm][-1], rots[nm][0]) >= 0 else -rots[nm][0].copy()
    root_tr[-1] = root_tr[0].copy()
    return (
        {root_bn: np.array(root_tr, dtype=np.float32)},
        {nm: np.array(v, dtype=np.float32) for nm, v in rots.items()},
        {},
    )


# ==============================================================================
# 9. Multi-Species Rigged `.glb` Pack Exporter
# ==============================================================================

def export_rigged_pack_glb(
    out_path: Path,
    scene_name: str,
    generator_tag: str,
    species_list: List[Dict],
    reg: MaterialRegistry,
    clip_durations: Dict[str, Tuple[float, int, bool]],
) -> float:
    g = GlbBuilder(generator_tag)
    g.j["images"] = [
        {"bufferView": g.view(img_bytes), "mimeType": mime, "name": im_nm}
        for img_bytes, mime, im_nm in reg.images
    ]
    g.j["samplers"] = [{"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497}]
    g.j["textures"] = [{"sampler": 0, "source": i} for i in range(len(reg.images))]
    g.j["materials"] = reg.materials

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

    tack_counts: Dict[str, int] = {}
    for sp in species_list:
        for tnm in sp["tack_slots"]:
            tack_counts[tnm] = tack_counts.get(tnm, 0) + 1
    shared_tack_names = {k for k, v in tack_counts.items() if v > 1}
    for sp in species_list:
        b0 = sp["bones"][0]
        for tnm in sp["tack_slots"]:
            if tnm in shared_tack_names:
                q_c = mat_quat(b0["world_mat"][:3, :3].T)
                sp["bones"].append({
                    "name": tnm,
                    "parent": b0["name"],
                    "loc_t": (0.0, 0.0, 0.0),
                    "loc_q": (float(q_c[0]), float(q_c[1]), float(q_c[2]), float(q_c[3])),
                    "world_pos": b0["world_pos"],
                    "world_mat": trs_mat(b0["world_pos"], [0.0, 0.0, 0.0, 1.0]),
                })

    for sp in species_list:
        sname = sp["name"]
        bones = sp["bones"]
        bidx = {b["name"]: i for i, b in enumerate(bones)}

        r_idx = len(nodes)
        root_indices.append(r_idx)
        nodes.append({"name": sname, "translation": [0.0, 0.0, 0.0], "children": []})

        j_nodes: List[int] = []
        for b in bones:
            bname = b["name"]
            ni = len(nodes)
            j_nodes.append(ni)
            bone_node_map[(sname, bname)] = ni
            nodes.append({
                "name": bname,
                "translation": [round(float(x), 6) for x in b["loc_t"]],
                "rotation": [round(float(x), 6) for x in b["loc_q"]],
                "scale": [1.0, 1.0, 1.0],
            })
        for i, b in enumerate(bones):
            pa_nm = b["parent"]
            if pa_nm is None:
                nodes[r_idx]["children"].append(j_nodes[i])
            else:
                nodes[j_nodes[bidx[pa_nm]]].setdefault("children", []).append(j_nodes[i])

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
        for i, b in enumerate(bones):
            inv_w = np.linalg.inv(b["world_mat"]).astype(np.float32)
            assert abs(float(np.linalg.det(inv_w))) > 1e-4, f"Singular IBM on {sname}:{b['name']}"
            ibm[i] = inv_w.T  # glTF column-major MAT4!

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
                w0 = np.array(bones[0]["world_pos"], dtype=np.float64)
                P_loc = (P_t.astype(np.float64) - w0[None, :]).astype(np.float32)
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
        tag_src = "MESHY" if sp.get("imported_anims") else "PROC"
        print(
            f"  [{tag_src:<5}] {sname:<26} | {len(bones):2d} joints | {sp['total_tris']:5d} tris | "
            f"W={bmax[0]-bmin[0]:5.2f}m H={bmax[1]:4.2f}m L={bmax[2]-bmin[2]:4.2f}m | "
            f"socks={sp['sockets']} | tack={tack_notes}"
        )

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
            if sp.get("imported_anims") is not None:
                pos_d, rot_d, scl_d = synthesize_imported_species_clip(sp, clip_nm, dur, n_fr, is_loop)
            else:
                pos_d, rot_d, scl_d = synthesize_procedural_species_clip(sp, clip_nm, dur, n_fr)

            for bnm, p_arr in pos_d.items():
                p_acc = g.acc(p_arr, "VEC3", minmax=True)
                samplers.append({"input": t_acc, "output": p_acc, "interpolation": "LINEAR"})
                channels.append({"sampler": len(samplers) - 1, "target": {"node": bone_node_map[(sname, bnm)], "path": "translation"}})
            for bnm, q_arr in rot_d.items():
                q_acc = g.acc(q_arr, "VEC4")
                samplers.append({"input": t_acc, "output": q_acc, "interpolation": "LINEAR"})
                channels.append({"sampler": len(samplers) - 1, "target": {"node": bone_node_map[(sname, bnm)], "path": "rotation"}})
            for bnm, s_arr in scl_d.items():
                s_acc = g.acc(s_arr, "VEC3", minmax=True)
                samplers.append({"input": t_acc, "output": s_acc, "interpolation": "LINEAR"})
                channels.append({"sampler": len(samplers) - 1, "target": {"node": bone_node_map[(sname, bnm)], "path": "scale"}})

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
    print(f"[OK] Wrote {out_path.relative_to(REPO_ROOT).as_posix()} ({mib:.3f} MiB, {len(species_list)} species, {len(reg.materials)} materials, {len(animations)} clips).\n")
    return mib


# ==============================================================================
# 10. Main Orchestrator & `cluster3_fauna_spawner_specs.json` Emitter
# ==============================================================================

def main() -> None:
    print("=== Building Pack 1: All 13 Canon Beast Rider War-Mounts & Pack Beasts ===")
    br_reg = MaterialRegistry()
    br_alb, br_nrm, br_orm = build_br_opaque_atlas()
    i_br_alb = br_reg.add_image("br_opaque_albedo", br_alb, "image/jpeg")
    i_br_nrm = br_reg.add_image("br_opaque_normal", br_nrm, "image/jpeg")
    i_br_orm = br_reg.add_image("br_opaque_orm", br_orm, "image/jpeg")
    mat_br_atlas = br_reg.add_pbr_material("BeastRidersOpaquePBR", i_br_alb, i_br_nrm, i_br_orm, 1.0, 1.0, double_sided=False)
    assert mat_br_atlas == 0

    br_species = [
        build_br_quetzalcoatlus(br_reg),
        build_br_wingclaw_archaeopteryx(br_reg),
        build_br_nightwing_bat(br_reg),
        build_br_giant_dragonfly(br_reg),
        build_br_giant_spider(br_reg),
        build_br_ridge_raptor(),
        build_br_arena_tiger(),
        build_br_threehorn_tricorn(),
        build_br_hardshell_glyptodont(),
        build_br_jungle_mammoth(),
        build_br_staghorn_beetle(br_reg),
        build_br_draught_millipede(br_reg),
        build_br_loyalist_land_crab(br_reg),
    ]

    br_clips = {
        "idle_perch":    (3.20, 33, True),
        "fly_soar":      (3.00, 31, True),
        "fly_flap":      (1.20, 31, True),
        "call":          (2.20, 29, False),
        "idle_graze":    (3.40, 35, True),
        "walk":          (1.20, 31, True),
        "run":           (0.76, 25, True),
        "attack_strike": (1.50, 29, False),
        "rear_roar":     (2.20, 29, False),
    }
    export_rigged_pack_glb(
        OUT_BR_GLB, "BeastRidersMountsRigged",
        "godot/tools/build_cluster3_beast_rider_mounts.py#beast_riders",
        br_species, br_reg, br_clips
    )

    print("=== Building Pack 2: 3 Korona & Painted Highlands Rigged Fauna (STRICT 0.00 Metal) ===")
    kp_reg = MaterialRegistry()
    kp_alb, kp_nrm, kp_orm_png, _ = build_korona_painted_atlas()
    i_kp_alb = kp_reg.add_image("kp_fauna_albedo", kp_alb, "image/jpeg")
    i_kp_nrm = kp_reg.add_image("kp_fauna_normal", kp_nrm, "image/jpeg")
    i_kp_orm = kp_reg.add_image("kp_fauna_orm", kp_orm_png, "image/png")
    mat_kp_atlas = kp_reg.add_pbr_material("KoronaPaintedFaunaPBR", i_kp_alb, i_kp_nrm, i_kp_orm, 0.0, 1.0, double_sided=False)
    assert mat_kp_atlas == 0

    kp_species = [
        build_kor_silk_colony_spider(kp_reg),
        build_kor_tepui_toad_steed(),
        build_pm_cliff_pronghorn(),
    ]

    # Strict 0.00 metalness verification across EVERY ORM image & material in Pack 2!
    for m_spec in kp_reg.materials:
        assert float(m_spec["pbrMetallicRoughness"]["metallicFactor"]) == 0.0
        orm_src_i = m_spec["pbrMetallicRoughness"]["metallicRoughnessTexture"]["index"]
        orm_bytes, _, orm_nm = kp_reg.images[orm_src_i]
        orm_dec = np.asarray(Image.open(io.BytesIO(orm_bytes)))
        assert int(orm_dec[..., 2].max()) == 0, f"Metalness > 0 in {orm_nm}!"

    kp_clips = {
        "idle_weave":        (3.20, 33, True),
        "walk":              (1.10, 29, True),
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
        kp_species, kp_reg, kp_clips
    )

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
