#!/usr/bin/env python3
"""Deterministic Builder & Merger for Esper, Solta & Catch-Bowl Rigged Desert Fauna & Pack Tack.

Reads the canonical 7-species base rig (`core/charactermodels/pieces/vehicles/fauna_rigged.glb`, READ-ONLY)
preserving 100% of existing skeletons (`yak_Skeleton`, `mule_Skeleton`, `donkey_Skeleton`,
`bactrian-camel_Skeleton`, `pack-glyptodont_Skeleton`, `water-buffalo_Skeleton`, `horse_Skeleton`),
meshes, `Slot_Tack_*` variants, `HitchSocket`s, and animations (`walk`, `idle_graze`, `trot`),
re-compresses base PNG maps to crisp JPEG Q92 PBR (`albedo` + OpenGL `normal` + `ORM`), and merges:

  1. `dromedary` (`dromedary_Skeleton`, 31 joints w/ 3-segment S-neck, Jaw, Hump, 4x 4-bone couching legs):
     - ~2.15 m hump height, ~2.85 m nose-to-tail, sternal & knee callous pads, cloven padded feet (`min_y = 0.000 m`),
       braided leather head-halter + brass jaw ring.
     - Sockets (`BoneAttachment3D` `Node3D`s):
       * `Socket_LeadRope` (under jaw/muzzle halter ring on `Head`)
       * `Socket_Rider`    (astride the *shadad* riding seat over `Spine`/`Hump`)
     - Swappable Load/Tack Child Meshes (`Slot_Tack_*`):
       * `Slot_Tack_ShadadRiding` : Crossed hardwood *shadad* riding pommel & cantle forks, sheepskin seat, crimson/black *sadu* blanket + wool tassels
       * `Slot_Tack_HawiyaEmpty`  : State 1 — wooden *hawiya*/*masama* crossed pack-frame arches over *sadu* pad & straw flank cushions
       * `Slot_Tack_HalfLoad`     : State 2 — *hawiya* frame + plump *sadu* *khurj* saddlebags on both flanks + twin tied *qirba* goat-hide waterskins
       * `Slot_Tack_FullLoad`     : State 3 — *hawiya* + full *khurj* bags + *qirba* skins + rolled black-brown striped *bayt* goat-hair tent cloth across top + lashed 3.0 m wooden tent-pole bundle + coiled rope
     - Animation Clips: `walk` (ipsilateral camel pacing gait), `idle`, `couch` (`loop: false`),
       `rise` (`loop: false`), `couched_idle` (`loop: true`), `graze` (+ `idle_graze` & `trot`).

  2. `goat` (`goat_Skeleton`, 22 joints):
     - Black-and-russet Dasri desert goat (~0.72 m shoulder height, swept scimitar horns, chin beard, upright short tail);
       clips: `walk`, `graze`, `idle` (+ `idle_graze`, `trot`).

  3. `sheep` (`sheep_Skeleton`, 22 joints):
     - Desert fat-tailed Awassi sheep (~0.76 m shoulder height, cream/ecru curly fleece, dark brown/black face & lop ears,
       plump S-curved wool fat-tail); clips: `walk`, `graze`, `idle` (+ `idle_graze`, `trot`).

  4. `herding-dog` (`herding-dog_Skeleton`, 23 joints):
     - Lean desert *saluki*/pariah herding hound (~0.64 m shoulder height, sandy-ochre coat, feathered ears & J-tail,
       woven *sadu* collar); clips: `walk`, `graze` (nose-down scenting/foraging), `idle`, `trot` (+ `idle_graze`).

  5. Upgraded `donkey` (`donkey_Skeleton`):
     - Preserves `donkey_Mesh`, `Slot_Tack_OreTrain`, `HitchSocket`, and adds:
       * `Socket_LeadRope` (on `Head` right under jaw/muzzle halter ring)
       * `Slot_Tack_WaterPanniers` (wooden pack-saddle + twin plump tied *qirba* waterskins & rope-netted porous clay water jars)
       * `Slot_Tack_SaltPanniers`  (wooden pack-saddle + twin woven palm-leaf matting pannier baskets heaped with white crystalline Solta salt)
     - Clips: `walk`, `idle`, `idle_graze`, `graze`, `trot`.

Writes ONLY: `godot/data/vehicles/fauna_rigged.glb`.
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
DONOR_GLB = REPO_ROOT / "core" / "charactermodels" / "pieces" / "vehicles" / "fauna_rigged.glb"
OUT_GLB = REPO_ROOT / "godot" / "data" / "vehicles" / "fauna_rigged.glb"
MAT_LIB_DIR = REPO_ROOT / "core" / "materials" / "library"
MAT_PAT_DIR = REPO_ROOT / "core" / "materials" / "patterns"

TAU = 2.0 * math.pi

CT_DTYPE = {
    5120: np.int8,
    5121: np.uint8,
    5122: np.int16,
    5123: np.uint16,
    5125: np.uint32,
    5126: np.float32,
}
TYPE_NC = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}


# ==============================================================================
# 1. Shared Math, Quaternion, Tangents & Binary glTF 2.0 Helpers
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
    x, y, z, w = float(q[0]), float(q[1]), float(q[2]), float(q[3])
    return np.array([
        [1.0 - 2.0 * (y * y + z * z), 2.0 * (x * y - z * w), 2.0 * (x * z + y * w)],
        [2.0 * (x * y + z * w), 1.0 - 2.0 * (x * x + z * z), 2.0 * (y * z - x * w)],
        [2.0 * (x * z - y * w), 2.0 * (y * z + x * w), 1.0 - 2.0 * (x * x + y * y)],
    ], dtype=np.float64)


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


def read_glb_chunks(path: Path) -> Tuple[Dict, bytes]:
    raw = path.read_bytes()
    magic, ver, _ = struct.unpack("<III", raw[:12])
    assert magic == 0x46546C67 and ver == 2, f"Invalid GLB header in {path}"
    jlen, jtype = struct.unpack("<II", raw[12:20])
    assert jtype == 0x4E4F534A
    j = json.loads(raw[20:20 + jlen].decode("utf-8"))
    boff = 20 + jlen
    blen, btype = struct.unpack("<II", raw[boff:boff + 8])
    assert btype == 0x004E4942
    return j, raw[boff + 8:boff + 8 + blen]


def read_accessor_raw(j: Dict, b: bytes, acc_idx: int) -> np.ndarray:
    a = j["accessors"][acc_idx]
    bv = j["bufferViews"][a["bufferView"]]
    dt = CT_DTYPE[a["componentType"]]
    nc = TYPE_NC[a["type"]]
    off = int(bv.get("byteOffset", 0)) + int(a.get("byteOffset", 0))
    stride = int(bv.get("byteStride", 0))
    isz = np.dtype(dt).itemsize * nc
    cnt = int(a["count"])
    if stride and stride != isz:
        buf = np.frombuffer(b, np.uint8, stride * (cnt - 1) + isz, off)
        arr = np.stack([np.frombuffer(buf[k * stride:k * stride + isz].tobytes(), dt) for k in range(cnt)])
    else:
        arr = np.frombuffer(b, dt, cnt * nc, off).copy()
    return arr.reshape(cnt, nc) if nc > 1 else arr.reshape(cnt)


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
# 2. Esper, Solta & Catch-Bowl 1024x1024 4x4 PBR Texture Atlas (JPEG Q92)
# ==============================================================================

ESPER_TILES: Dict[str, Tuple[float, float, float, float]] = {
    # Row 0: Rigged Desert Coats & Fleeces
    "dromedary_coat":    (0.00, 0.00, 0.25, 0.25),  # Sandy-fawn camel hair, woolly hump crest & callous knee/chest pads
    "goat_coat":         (0.25, 0.00, 0.50, 0.25),  # Coarse black-and-russet Dasri goat pelage + tan blaze
    "sheep_fleece":      (0.50, 0.00, 0.75, 0.25),  # Top: cream/ecru curly Awassi fleece; Bot: dark brown/black face & legs
    "saluki_coat":       (0.75, 0.00, 1.00, 0.25),  # Top: sandy-ochre short hound coat; Bot: cream ear/tail feathering
    # Row 1: Dasri Sadu Textiles, Bayt Tent Cloth, Sheepskin & Palm Matting
    "sadu_tapestry":     (0.00, 0.25, 0.25, 0.50),  # Crimson, charcoal, ecru & saffron geometric Dasri sadu weave
    "bayt_goat_tent":    (0.25, 0.25, 0.50, 0.50),  # Rolled black & umber striped bayt al-sha'ar goat-hair tent cloth
    "sheepskin_cushion": (0.50, 0.25, 0.75, 0.50),  # Top: plush cream sheepskin seat; Bot: straw-stuffed burlap cushion
    "palm_mat_basket":   (0.75, 0.25, 1.00, 0.50),  # Woven date-palm-leaf matting pannier basketry (Solta salt baskets)
    # Row 2: Saddle Timber, Qirba Waterskins, Porous Clay Jars & Solta Salt
    "hardwood_poles":    (0.00, 0.50, 0.25, 0.75),  # Top: oiled acacia shadad/hawiya wood; Bot: peeled 3m tent poles
    "leather_qirba":     (0.25, 0.50, 0.50, 0.75),  # Top: braided camel-halter leather; Bot: plump greased qirba waterskin
    "clay_jar_rope":     (0.50, 0.50, 0.75, 0.75),  # Porous buff-terracotta desert water jar w/ raised knotted rope net
    "solta_salt_cryst":  (0.75, 0.50, 1.00, 0.75),  # Sparkling white & pale-rose crystalline Solta pan halite salt
    # Row 3: Rope/Tassels, Horns/Hooves/Pads, Brass Hardware & Glossy Eyes
    "rope_tassels":      (0.00, 0.75, 0.25, 1.00),  # Top: coiled palm/hemp rope; Bot: crimson/saffron/black wool tassels
    "horn_pad_claw":     (0.25, 0.75, 0.50, 1.00),  # Top: ridged scimitar goat horn; Bot: dark camel foot-pad & hooves
    "brass_iron_hdw":    (0.50, 0.75, 0.75, 1.00),  # Top: cast brass halter rings & bells; Bot: forged iron buckles
    "fauna_eyes_nose":   (0.75, 0.75, 1.00, 1.00),  # Top: glossy dark amber camel/dog/sheep eye; Bot: golden goat eye & nose
}


def map_esper_uv(tile: str, u, v, sub_v=(0.0, 1.0)) -> np.ndarray:
    u0, v0, u1, v1 = ESPER_TILES[tile]
    pu, pv = 0.009, 0.009
    au0, au1 = u0 + pu, u1 - pu
    av0, av1 = v0 + pv, v1 - pv
    sv0 = av0 + (av1 - av0) * sub_v[0]
    sv1 = av0 + (av1 - av0) * sub_v[1]
    uu = au0 + np.clip(u, 0.0, 1.0) * (au1 - au0)
    vv = sv0 + np.clip(v, 0.0, 1.0) * (sv1 - sv0)
    return np.stack([uu, vv], axis=-1)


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


def _load_verified_rgb(rel_dir: str, tw: int, th: int) -> Optional[np.ndarray]:
    for root in (MAT_LIB_DIR, MAT_PAT_DIR):
        d = root / rel_dir
        if d.is_dir():
            for fn in ("albedo.jpg", "albedo.png", "color.jpg", "color.png", "basecolor.jpg", "basecolor.png"):
                fp = d / fn
                if fp.is_file() and fp.stat().st_size > 2048:
                    with Image.open(fp) as im:
                        arr = np.asarray(im.convert("RGB").resize((tw, th), Image.Resampling.LANCZOS), dtype=np.float64)
                        return arr / 255.0
    return None


def _encode_jpg_bytes(arr_01: np.ndarray, quality: int = 92) -> bytes:
    im = Image.fromarray(np.round(np.clip(arr_01, 0.0, 1.0) * 255.0).astype(np.uint8), mode="RGB")
    buf = io.BytesIO()
    im.save(buf, format="JPEG", quality=quality, subsampling=1, optimize=True)
    return buf.getvalue()


def _reencode_png_blob_to_jpg(png_bytes: bytes, quality: int = 92) -> bytes:
    with Image.open(io.BytesIO(png_bytes)) as im:
        rgb = im.convert("RGB")
        buf = io.BytesIO()
        rgb.save(buf, format="JPEG", quality=quality, subsampling=1, optimize=True)
        return buf.getvalue()


def build_esper_solta_atlas() -> Tuple[bytes, bytes, bytes]:
    S = 1024
    tw = th = 256
    albedo = np.zeros((S, S, 3), dtype=np.float64)
    height = np.zeros((S, S), dtype=np.float64)
    rough = np.full((S, S), 0.76, dtype=np.float64)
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

    f_fur = _fbm(th, tw, [(12, 46, 0.55), (28, 92, 0.35), (6, 10, 0.25)], 7101)
    f_gen = _fbm(th, tw, [(14, 14, 0.55), (34, 34, 0.45)], 7102)
    f_cryst = _fbm(th, tw, [(22, 22, 0.50), (48, 48, 0.50)], 7103)
    strands = 0.5 + 0.5 * np.sin(xx * TAU * 20.0 + 2.5 * f_fur)
    curls = 0.5 + 0.5 * np.sin(xx * 28.0 + 3.8 * f_gen) * np.cos(yy * 28.0 - 3.6 * f_fur)
    weave = 0.5 + 0.25 * np.sin(xx * TAU * 38.0) + 0.25 * np.sin(yy * TAU * 56.0)

    lib_short = _load_verified_rgb("fur.short", tw, th)
    lib_fleece = _load_verified_rgb("wool.fleece", tw, th)
    lib_sadu = _load_verified_rgb("dasri/sadu-desert-horn", tw, th)
    lib_tent_blk = _load_verified_rgb("cloth.tent.black", tw, th)
    lib_plaited = _load_verified_rgb("straw.plaited", tw, th)
    lib_wood = _load_verified_rgb("wood.beam", tw, th)
    lib_lth = _load_verified_rgb("hide.leather008", tw, th)
    lib_clay = _load_verified_rgb("ceramic.terracotta", tw, th)
    lib_salt = _load_verified_rgb("ground.salt", tw, th)
    lib_rope = _load_verified_rgb("fibre.rope.twist", tw, th)
    lib_horn = _load_verified_rgb("bone.horn", tw, th)

    # (0,0) dromedary_coat: Warm sandy-fawn Dasri camel hide + woolly hump crest (0.58..0.80) + callous knee/chest pad (0.82..1.0)
    w_hump = smoothstep(0.56, 0.66, yy) * (1.0 - smoothstep(0.78, 0.84, yy))
    w_pad = smoothstep(0.81, 0.87, yy)
    w_sand = np.clip(1.0 - w_hump - w_pad, 0.0, 1.0)
    sand_col = np.array([0.74, 0.57, 0.37])[None, None, :] * (0.84 + 0.28 * (0.7 * f_fur + 0.3 * strands)[:, :, None])
    if lib_short is not None:
        sand_col = 0.72 * sand_col + 0.28 * (lib_short * np.array([1.15, 0.96, 0.72])[None, None, :])
    hump_col = np.array([0.46, 0.31, 0.18])[None, None, :] * (0.80 + 0.34 * curls[:, :, None])
    callous_cracks = 0.5 + 0.5 * np.sin(xx * 32.0 + 4.0 * f_gen) * np.sin(yy * 32.0 - 3.0 * f_gen)
    pad_col = np.array([0.28, 0.24, 0.21])[None, None, :] * (0.76 + 0.32 * callous_cracks[:, :, None])
    drom_alb = sand_col * w_sand[:, :, None] + hump_col * w_hump[:, :, None] + pad_col * w_pad[:, :, None]
    drom_h = 0.40 * f_fur * w_sand + 0.65 * curls * w_hump + 0.75 * callous_cracks * w_pad
    put(0, 0, drom_alb, drom_h, 0.78 * w_sand + 0.88 * w_hump + 0.92 * w_pad, occ=0.88 + 0.12 * drom_h)

    # (1,0) goat_coat: Coarse black-and-russet Dasri desert goat hair
    w_rus = smoothstep(0.62, 0.74, yy)
    goat_blk = np.array([0.11, 0.095, 0.09])[None, None, :] * (0.74 + 0.48 * (0.55 * strands + 0.45 * f_fur)[:, :, None])
    goat_rus = np.array([0.52, 0.26, 0.13])[None, None, :] * (0.80 + 0.34 * (0.60 * strands + 0.40 * f_fur)[:, :, None])
    put(1, 0, goat_blk * (1.0 - w_rus)[:, :, None] + goat_rus * w_rus[:, :, None],
        0.55 * strands + 0.45 * f_fur, 0.82 - 0.06 * strands, occ=0.84 + 0.16 * strands)

    # (2,0) sheep_fleece: Cream/ecru curly Awassi fleece (0..0.68) + dark brown/black face, lop ears & legs (0.68..1.0)
    w_dkf = smoothstep(0.66, 0.72, yy)
    flc_base = np.array([0.88, 0.83, 0.72])[None, None, :] * (0.82 + 0.26 * (0.65 * curls + 0.35 * f_gen)[:, :, None])
    if lib_fleece is not None:
        flc_base = 0.65 * flc_base + 0.35 * lib_fleece
    face_dk = np.array([0.16, 0.105, 0.08])[None, None, :] * (0.82 + 0.30 * f_fur[:, :, None])
    put(2, 0, flc_base * (1.0 - w_dkf)[:, :, None] + face_dk * w_dkf[:, :, None],
        (0.80 * curls + 0.20 * f_gen) * (1.0 - w_dkf) + 0.35 * f_fur * w_dkf,
        0.91 * (1.0 - w_dkf) + 0.72 * w_dkf,
        occ=(0.76 + 0.24 * curls) * (1.0 - w_dkf) + 0.92 * w_dkf)

    # (3,0) saluki_coat: Sleek sandy-ochre sighthound coat (0..0.66) + pale cream ear/tail feathering (0.66..1.0)
    w_fth = smoothstep(0.64, 0.72, yy)
    sal_top = np.array([0.76, 0.56, 0.33])[None, None, :] * (0.86 + 0.22 * f_fur[:, :, None])
    sal_fth = np.array([0.90, 0.84, 0.71])[None, None, :] * (0.84 + 0.26 * strands[:, :, None])
    put(3, 0, sal_top * (1.0 - w_fth)[:, :, None] + sal_fth * w_fth[:, :, None],
        0.30 * f_fur * (1.0 - w_fth) + 0.65 * strands * w_fth,
        0.64 * (1.0 - w_fth) + 0.78 * w_fth)

    # (0,1) sadu_tapestry: Crimson, charcoal-black, ecru-white & saffron geometric Dasri sadu weave
    im_sd = Image.new("RGB", (tw, th), (156, 30, 28))
    dsd = ImageDraw.Draw(im_sd)
    dsd.rectangle([0, 0, tw, 34], fill=(24, 22, 22))
    dsd.rectangle([0, th - 34, tw, th], fill=(24, 22, 22))
    dsd.rectangle([0, 34, tw, 46], fill=(238, 228, 204))
    dsd.rectangle([0, th - 46, tw, th - 34], fill=(238, 228, 204))
    dsd.rectangle([0, 96, tw, 160], fill=(26, 23, 23))
    dsd.rectangle([0, 88, tw, 96], fill=(218, 162, 42))
    dsd.rectangle([0, 160, tw, 168], fill=(218, 162, 42))
    for dx in range(-16, tw + 32, 32):
        # Center al-shajara / diamond chain
        dsd.polygon([(dx, 128), (dx + 16, 102), (dx + 32, 128), (dx + 16, 154)], fill=(238, 228, 204))
        dsd.polygon([(dx + 7, 128), (dx + 16, 113), (dx + 25, 128), (dx + 16, 143)], fill=(166, 32, 28))
        # Upper & lower triangle teeth
        dsd.polygon([(dx, 46), (dx + 8, 66), (dx + 16, 46)], fill=(238, 228, 204))
        dsd.polygon([(dx + 16, th - 46), (dx + 24, th - 66), (dx + 32, th - 46)], fill=(238, 228, 204))
    sd_arr = np.asarray(im_sd, dtype=np.float64) / 255.0
    if lib_sadu is not None:
        sd_arr = 0.72 * sd_arr + 0.28 * lib_sadu
    put(0, 1, sd_arr * (0.86 + 0.22 * weave[:, :, None]), 0.65 * weave, np.full((th, tw), 0.84), occ=0.86 + 0.14 * weave)

    # (1,1) bayt_goat_tent: Rolled black & dark-umber striped coarse goat-hair bayt tent cloth
    stripe_b = 0.5 + 0.5 * np.cos(yy * TAU * 4.0)
    w_umb_t = smoothstep(0.55, 0.75, stripe_b)
    tent_blk = np.array([0.09, 0.085, 0.082])[None, None, :]
    if lib_tent_blk is not None:
        tent_blk = 0.55 * tent_blk + 0.45 * lib_tent_blk
    tent_umb = np.array([0.28, 0.18, 0.11])[None, None, :]
    tent_ecru = np.exp(-(((np.sin(yy * math.pi * 8.0)) / 0.06) ** 2))
    coarse_warp = 0.5 + 0.30 * np.sin(xx * TAU * 44.0) + 0.20 * np.sin(yy * TAU * 28.0)
    bayt_c = (
        tent_blk * (1.0 - w_umb_t[:, :, None]) + tent_umb * w_umb_t[:, :, None]
    ) * (1.0 - 0.35 * tent_ecru[:, :, None]) + np.array([0.76, 0.70, 0.58])[None, None, :] * (0.35 * tent_ecru[:, :, None])
    put(1, 1, bayt_c * (0.80 + 0.34 * coarse_warp[:, :, None]),
        0.75 * coarse_warp + 0.25 * f_fur, np.full((th, tw), 0.90), occ=0.82 + 0.18 * coarse_warp)

    # (2,1) sheepskin_cushion: Top (0..0.52) plush cream sheepskin riding seat; Bot (0.52..1.0) straw-stuffed burlap cushion
    w_brl = smoothstep(0.50, 0.55, yy)
    sh_seat = np.array([0.91, 0.87, 0.77])[None, None, :] * (0.84 + 0.24 * curls[:, :, None])
    burlap_c = np.array([0.66, 0.55, 0.38])[None, None, :] * (0.80 + 0.32 * weave[:, :, None])
    put(2, 1, sh_seat * (1.0 - w_brl)[:, :, None] + burlap_c * w_brl[:, :, None],
        0.80 * curls * (1.0 - w_brl) + 0.65 * weave * w_brl, 0.90 * (1.0 - w_brl) + 0.85 * w_brl)

    # (3,1) palm_mat_basket: Woven date-palm-leaf matting basketry (chevron khous plait)
    chev_p = 0.5 + 0.5 * np.sin((xx * 14.0 + 0.45 * np.sin(yy * TAU * 10.0)) * TAU)
    rib_p = 0.5 + 0.5 * np.cos(yy * TAU * 18.0)
    plait_h = 0.55 * chev_p + 0.45 * rib_p
    palm_c = np.array([0.70, 0.58, 0.35])[None, None, :] * (0.74 + 0.42 * plait_h[:, :, None])
    if lib_plaited is not None:
        palm_c = 0.60 * palm_c + 0.40 * lib_plaited
    put(3, 1, palm_c, 0.85 * plait_h, 0.72 - 0.08 * plait_h, occ=0.78 + 0.22 * plait_h)

    # (0,2) hardwood_poles: Top (0..0.52) oiled desert acacia saddle arches; Bot (0.52..1.0) peeled 3m wooden tent poles
    w_pol = smoothstep(0.50, 0.55, yy)
    grain_w = 0.5 + 0.5 * np.sin(yy * TAU * 10.0 + 3.0 * f_fur)
    aca_c = np.array([0.40, 0.24, 0.12])[None, None, :] * (0.78 + 0.36 * grain_w[:, :, None])
    if lib_wood is not None:
        aca_c = 0.65 * aca_c + 0.35 * lib_wood
    pole_c = np.array([0.64, 0.51, 0.32])[None, None, :] * (0.82 + 0.28 * grain_w[:, :, None])
    put(0, 2, aca_c * (1.0 - w_pol)[:, :, None] + pole_c * w_pol[:, :, None],
        0.48 * grain_w, 0.48 * (1.0 - w_pol) + 0.58 * w_pol)

    # (1,2) leather_qirba: Top (0..0.52) braided camel-halter leather; Bot (0.52..1.0) greased dark-russet qirba waterskin
    w_qrb = smoothstep(0.50, 0.55, yy)
    braid_l = 0.5 + 0.5 * np.sin((xx * 16.0 + yy * 24.0) * TAU)
    halt_c = np.array([0.34, 0.19, 0.10])[None, None, :] * (0.80 + 0.30 * (0.5 * braid_l + 0.5 * f_gen)[:, :, None])
    if lib_lth is not None:
        halt_c = 0.70 * halt_c + 0.30 * lib_lth
    qirba_c = np.array([0.24, 0.12, 0.07])[None, None, :] * (0.78 + 0.36 * f_gen[:, :, None])
    put(1, 2, halt_c * (1.0 - w_qrb)[:, :, None] + qirba_c * w_qrb[:, :, None],
        (0.55 * braid_l + 0.25 * f_gen) * (1.0 - w_qrb) + 0.35 * f_gen * w_qrb,
        0.50 * (1.0 - w_qrb) + 0.34 * w_qrb)

    # (2,2) clay_jar_rope: Porous buff-terracotta evaporative water jar w/ raised knotted diamond rope-netting!
    clay_base = np.array([0.74, 0.53, 0.38])[None, None, :] * (0.84 + 0.24 * f_gen[:, :, None])
    if lib_clay is not None:
        clay_base = 0.65 * clay_base + 0.35 * (lib_clay * np.array([1.08, 1.02, 0.94])[None, None, :])
    d_net1 = np.abs(np.sin((xx * 5.0 + yy * 5.0) * math.pi))
    d_net2 = np.abs(np.sin((xx * 5.0 - yy * 5.0) * math.pi))
    net_mask = np.maximum(
        1.0 - smoothstep(0.05, 0.13, d_net1),
        1.0 - smoothstep(0.05, 0.13, d_net2),
    )
    rope_col = np.array([0.62, 0.51, 0.33])[None, None, :] * (0.82 + 0.28 * strands[:, :, None])
    jar_alb = clay_base * (1.0 - net_mask[:, :, None]) + rope_col * net_mask[:, :, None]
    put(2, 2, jar_alb, 0.25 * f_gen * (1.0 - net_mask) + 0.92 * net_mask,
        0.76 * (1.0 - net_mask) + 0.84 * net_mask, occ=0.92 - 0.16 * net_mask)

    # (3,2) solta_salt_cryst: Sparkling white & pale-rose crystalline Solta pan halite salt
    facets = np.abs(np.sin(xx * 34.0 + 4.2 * f_cryst) * np.cos(yy * 34.0 - 3.8 * f_cryst))
    salt_base = np.array([0.94, 0.93, 0.92])[None, None, :] * (0.88 + 0.14 * facets[:, :, None])
    rose_tint = np.array([0.95, 0.84, 0.82])[None, None, :]
    if lib_salt is not None:
        salt_base = 0.75 * salt_base + 0.25 * np.clip(lib_salt * 1.18, 0.0, 0.98)
    w_rose = smoothstep(0.55, 0.85, f_gen) * 0.35
    salt_alb = salt_base * (1.0 - w_rose[:, :, None]) + rose_tint * w_rose[:, :, None]
    put(3, 2, salt_alb, 0.85 * facets + 0.15 * f_cryst, 0.24 + 0.16 * (1.0 - facets), occ=0.86 + 0.14 * facets)

    # (0,3) rope_tassels: Top (0..0.52) coiled desert palm/hemp cordage; Bot (0.52..1.0) crimson/saffron/black wool tassels
    w_tas = smoothstep(0.50, 0.55, yy)
    twist = 0.5 + 0.5 * np.sin((xx * 18.0 + yy * 32.0) * TAU)
    rp_c = np.array([0.66, 0.55, 0.37])[None, None, :] * (0.76 + 0.36 * twist[:, :, None])
    if lib_rope is not None:
        rp_c = 0.65 * rp_c + 0.35 * lib_rope
    band_t = np.floor(xx * 6.0) % 3.0
    tas_c = (
        np.where((band_t == 0.0)[:, :, None], [0.68, 0.14, 0.14], 0.0)
        + np.where((band_t == 1.0)[:, :, None], [0.86, 0.62, 0.16], 0.0)
        + np.where((band_t == 2.0)[:, :, None], [0.14, 0.12, 0.12], 0.0)
    ) * (0.80 + 0.32 * strands[:, :, None])
    put(0, 3, rp_c * (1.0 - w_tas)[:, :, None] + tas_c * w_tas[:, :, None],
        0.78 * twist * (1.0 - w_tas) + 0.65 * strands * w_tas, 0.82)

    # (1,3) horn_pad_claw: Top (0..0.48) ridged scimitar goat horn; Bot (0.48..1.0) dark leathery foot-pad & cloven hooves
    w_hf = smoothstep(0.46, 0.52, yy)
    hrn_rings = 0.5 + 0.5 * np.sin(yy * TAU * 28.0 + 1.2 * f_gen)
    hrn_c = np.array([0.26, 0.22, 0.18])[None, None, :] * (0.72 + 0.44 * hrn_rings[:, :, None])
    if lib_horn is not None:
        hrn_c = 0.65 * hrn_c + 0.35 * (lib_horn * 0.55)
    pad_hf = np.array([0.16, 0.14, 0.125])[None, None, :] * (0.82 + 0.28 * f_gen[:, :, None])
    put(1, 3, hrn_c * (1.0 - w_hf)[:, :, None] + pad_hf * w_hf[:, :, None],
        0.70 * hrn_rings * (1.0 - w_hf) + 0.35 * f_gen * w_hf, 0.44 * (1.0 - w_hf) + 0.68 * w_hf)

    # (2,3) brass_iron_hdw: Top (0..0.52) cast brass halter rings & bells; Bot (0.52..1.0) wrought iron buckles
    w_irn = smoothstep(0.50, 0.55, yy)
    brs_c = np.array([0.84, 0.65, 0.24])[None, None, :] * (0.88 + 0.18 * f_gen[:, :, None])
    irn_c = np.array([0.26, 0.27, 0.29])[None, None, :] * (0.84 + 0.24 * f_gen[:, :, None])
    put(2, 3, brs_c * (1.0 - w_irn)[:, :, None] + irn_c * w_irn[:, :, None],
        0.25 * f_gen, 0.26 * (1.0 - w_irn) + 0.46 * w_irn, 0.90 * (1.0 - w_irn) + 0.82 * w_irn)

    # (3,3) fauna_eyes_nose: Top (0..0.52) glossy dark amber eye; Bot (0.52..1.0) golden horizontal-pupil goat eye & moist nose
    w_geye = smoothstep(0.50, 0.55, yy)
    er1 = np.sqrt(((xx - 0.50) * 2.4) ** 2 + ((yy - 0.25) * 4.8) ** 2)
    pup1 = 1.0 - smoothstep(0.28, 0.48, er1)
    eye1 = np.array([0.24, 0.14, 0.07])[None, None, :] * (1.0 - 0.86 * pup1[:, :, None])
    # Horizontal rectangular caprine pupil in golden iris!
    rect_pup = ((np.abs(xx - 0.50) < 0.20) & (np.abs(yy - 0.75) < 0.045)).astype(np.float64)
    er2 = np.sqrt(((xx - 0.50) * 2.4) ** 2 + ((yy - 0.75) * 4.8) ** 2)
    outer_dk = smoothstep(0.55, 0.72, er2)
    eye2 = (
        np.array([0.82, 0.64, 0.18])[None, None, :] * (1.0 - rect_pup[:, :, None]) * (1.0 - outer_dk[:, :, None])
        + np.array([0.09, 0.08, 0.08])[None, None, :] * np.clip(rect_pup + outer_dk, 0.0, 1.0)[:, :, None]
    )
    put(3, 3, eye1 * (1.0 - w_geye)[:, :, None] + eye2 * w_geye[:, :, None],
        0.10 * outer_dk * w_geye, 0.07 * (1.0 - outer_dk * w_geye) + 0.48 * outer_dk * w_geye)

    # OpenGL tangent-space normal map (+Y green = up) & ORM (R=AO, G=Roughness, B=Metallic)
    dh_dx = np.roll(height, -1, axis=1) - np.roll(height, 1, axis=1)
    dh_dy = np.roll(height, -1, axis=0) - np.roll(height, 1, axis=0)
    strength = 2.6
    nx = -dh_dx * strength
    ny = -dh_dy * strength
    nz = np.ones_like(nx)
    nlen = np.sqrt(nx * nx + ny * ny + nz * nz)
    nrm_rgb = np.stack([(nx / nlen) * 0.5 + 0.5, (ny / nlen) * 0.5 + 0.5, (nz / nlen) * 0.5 + 0.5], axis=-1)
    orm_rgb = np.stack([ao, np.clip(rough, 0.04, 1.0), np.clip(metal, 0.0, 1.0)], axis=-1)
    return _encode_jpg_bytes(albedo, 92), _encode_jpg_bytes(nrm_rgb, 91), _encode_jpg_bytes(orm_rgb, 91)


# ==============================================================================
# 3. Parametric Multi-Bone Skinned Mesh Sculptor
# ==============================================================================

def chain_weights(t: float, bones: List[str]) -> Dict[str, float]:
    n = len(bones)
    if n == 1:
        return {bones[0]: 1.0}
    pos = float(np.clip(t, 0.0, 1.0)) * (n - 1)
    k = min(n - 2, int(math.floor(pos)))
    u = float(smoothstep(0.0, 1.0, pos - k))
    return {bones[k]: 1.0 - u, bones[k + 1]: u}


class SkinnedMeshBuilder:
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
                    wd = weights_grid[r][c] if isinstance(weights_grid[r], list) else weights_grid[r]
                    j4, w4 = self._pack_w(wd)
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

    def add_tube(self, centers, radii_xy, weight_fn, tile: str, sub_v=(0.0, 1.0), n_seg: int = 12,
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
            d0 = 0.40 * float(np.mean(radii_xy[0]))
            rows_c.append(centers[0] - tangents[0] * d0); rows_r.append(radii_xy[0] * 0.01)
            rows_n.append(normals[0]); rows_b.append(binormals[0]); rows_u.append(0.0)
            rows_c.append(centers[0] - tangents[0] * (0.45 * d0)); rows_r.append(radii_xy[0] * 0.70)
            rows_n.append(normals[0]); rows_b.append(binormals[0]); rows_u.append(0.0)
        for i in range(m):
            rows_c.append(centers[i]); rows_r.append(radii_xy[i])
            rows_n.append(normals[i]); rows_b.append(binormals[i])
            rows_u.append(i / max(1.0, float(m - 1)))
        if cap_end:
            d1 = 0.40 * float(np.mean(radii_xy[-1]))
            rows_c.append(centers[-1] + tangents[-1] * (0.45 * d1)); rows_r.append(radii_xy[-1] * 0.70)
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
            w_row = {weight_fn: 1.0} if isinstance(weight_fn, str) else (weight_fn if isinstance(weight_fn, dict) else weight_fn(s))
            row_w = []
            for c_i, a in enumerate(angs):
                dx, dy = rx * math.sin(a), ry * math.cos(a)
                if profile_fn is not None:
                    dx, dy = profile_fn(s, a, dx, dy)
                pt = ctr + bb * dx + nn * dy
                P[r, c_i] = pt
                vv = v_fn(s, a, pt) if v_fn is not None else s
                UV[r, c_i] = map_esper_uv(tile, c_i / float(n_seg), vv, sub_v=sub_v)
                row_w.append(w_row(a, pt) if callable(w_row) else w_row)
            W_grid.append(row_w)
        self.add_grid(P, UV, W_grid, closed_u=True, flip=True)

    def add_ellipsoid(self, center, radii, bone_w, tile: str, sub_v=(0.0, 1.0),
                      n_lat: int = 8, n_lon: int = 12, rot3: Optional[np.ndarray] = None):
        ctr = np.asarray(center, dtype=np.float64)
        rx, ry, rz = radii
        R = np.eye(3) if rot3 is None else np.asarray(rot3, dtype=np.float64)
        thetas = np.linspace(0.0, math.pi, n_lat + 1)
        phis = np.linspace(0.0, TAU, n_lon + 1); phis[-1] = 0.0
        P = np.zeros((n_lat + 1, n_lon + 1, 3), dtype=np.float64)
        UV = np.zeros((n_lat + 1, n_lon + 1, 2), dtype=np.float64)
        Wg = []
        for i, th in enumerate(thetas):
            st, ct = math.sin(th), math.cos(th)
            row_w = []
            for j, ph in enumerate(phis):
                pt = ctr + R @ np.array([rx * st * math.sin(ph), ry * ct, rz * st * math.cos(ph)])
                P[i, j] = pt
                UV[i, j] = map_esper_uv(tile, j / float(n_lon), i / float(n_lat), sub_v=sub_v)
                row_w.append(bone_w(pt) if callable(bone_w) else bone_w)
            Wg.append(row_w)
        self.add_grid(P, UV, Wg, closed_u=True, flip=False)

    def add_box(self, center, half_xyz, rot3, bone_w, tile: str, sub_v=(0.0, 1.0), bevel: float = 0.14):
        ctr = np.asarray(center, dtype=np.float64)
        hx, hy, hz = half_xyz
        R = np.eye(3) if rot3 is None else np.asarray(rot3, dtype=np.float64)
        b = min(bevel, 0.42)
        c_pts = [
            (-1 + b, 1), (1 - b, 1), (1, 1 - b), (1, -1 + b),
            (1 - b, -1), (-1 + b, -1), (-1, -1 + b), (-1, 1 - b), (-1 + b, 1),
        ]
        rows_y = [(-1.0, 0.002), (-0.96, 0.90), (-1.0 + b * 0.7, 1.0), (1.0 - b * 0.7, 1.0), (0.96, 0.90), (1.0, 0.002)]
        P = np.zeros((len(rows_y), len(c_pts), 3), dtype=np.float64)
        UV = np.zeros((len(rows_y), len(c_pts), 2), dtype=np.float64)
        Wg = []
        for r_i, (yf, sf) in enumerate(rows_y):
            row_w = []
            for c_i, (xf, zf) in enumerate(c_pts):
                wp = ctr + R @ np.array([xf * hx * sf, yf * hy, zf * hz * sf])
                P[r_i, c_i] = wp
                UV[r_i, c_i] = map_esper_uv(tile, c_i / float(len(c_pts) - 1), (yf + 1.0) * 0.5, sub_v=sub_v)
                row_w.append(bone_w(wp) if callable(bone_w) else bone_w)
            Wg.append(row_w)
        self.add_grid(P, UV, Wg, closed_u=True, flip=False)

    def add_torus(self, center, normal_axis, major_r: float, minor_r: float, bone_w,
                  tile: str = "brass_iron_hdw", sub_v=(0.04, 0.48), n_maj: int = 12, n_min: int = 6):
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
                UV[i, j] = map_esper_uv(tile, j / float(n_min), i / float(n_maj), sub_v=sub_v)
        self.add_grid(P, UV, bone_w, closed_u=True, flip=True)

    def add_harness_band(self, ring_fn, width: float, thick: float, weight_fn, tile: str, sub_v=(0.04, 0.48), n_u: int = 16):
        us = np.linspace(0.0, TAU, n_u + 1); us[-1] = 0.0
        prof = [(-0.5, -0.2), (-0.5, 1.0), (0.5, 1.0), (0.5, -0.2), (-0.5, -0.2)]
        nr, nc = n_u + 1, len(prof)
        P = np.zeros((nr, nc, 3), dtype=np.float64)
        UV = np.zeros((nr, nc, 2), dtype=np.float64)
        Wg = []
        pts = np.array([ring_fn(a) for a in us], dtype=np.float64)
        tang = np.roll(pts[:-1], -1, axis=0) - np.roll(pts[:-1], 1, axis=0)
        tang = np.vstack([tang, tang[0:1]])
        for i in range(nr):
            t_vec = normalize(tang[i])
            p0 = pts[i]
            out_n = normalize(np.array([math.sin(us[i]), math.cos(us[i]) * 0.75, 0.22]))
            out_n = normalize(out_n - t_vec * np.dot(out_n, t_vec))
            side_b = normalize(np.cross(t_vec, out_n))
            wd = weight_fn(us[i], p0) if callable(weight_fn) else weight_fn
            Wg.append([wd] * nc)
            for j, (sw, st) in enumerate(prof):
                P[i, j] = p0 + side_b * (sw * width) + out_n * (st * thick)
                UV[i, j] = map_esper_uv(tile, (i / float(n_u)) * 2.0 % 1.0, sw + 0.5, sub_v=sub_v)
        self.add_grid(P, UV, Wg, closed_u=False, flip=False)

    def add_drape_sheet(self, z_vals, u_vals, surf_fn, thick: float, weight_fn, tile: str, sub_v=(0.02, 0.98)):
        nz, nu = len(z_vals), len(u_vals)
        for is_bot in (False, True):
            P = np.zeros((nz, nu, 3), dtype=np.float64)
            UV = np.zeros((nz, nu, 2), dtype=np.float64)
            Wg = []
            for i, z in enumerate(z_vals):
                sz = i / max(1.0, float(nz - 1))
                row_w = []
                for j, u in enumerate(u_vals):
                    pt, out_n = surf_fn(z, u, sz)
                    p_fin = pt + out_n * (-thick if is_bot else 0.0)
                    P[i, j] = p_fin
                    UV[i, j] = map_esper_uv(tile, (u + 1.0) * 0.5, sz, sub_v=sub_v)
                    row_w.append(weight_fn(p_fin) if callable(weight_fn) else weight_fn)
                Wg.append(row_w)
            self.add_grid(P, UV, Wg, closed_u=False, flip=(not is_bot))

    def add_open_basket(self, center, top_rx: float, top_rz: float, bot_rx: float, bot_rz: float,
                        height: float, wall_t: float, rot3, bone_w, tile: str, sub_v=(0.02, 0.98), n_seg: int = 12):
        """Thickened flared woven pannier basket (outer wall + rim lip + inner cavity)."""
        ctr = np.asarray(center, dtype=np.float64)
        R = np.eye(3) if rot3 is None else np.asarray(rot3, dtype=np.float64)
        prof = [
            (0.002 * bot_rx, 0.002 * bot_rz, -0.5 * height, 0.0),
            (bot_rx,         bot_rz,         -0.5 * height, 0.15),
            (0.5 * (bot_rx + top_rx), 0.5 * (bot_rz + top_rz), 0.0, 0.55),
            (top_rx,         top_rz,          0.5 * height, 0.92),
            (top_rx - wall_t, top_rz - wall_t, 0.5 * height, 0.98),
            (bot_rx * 0.84,  bot_rz * 0.84,  -0.30 * height, 0.30),
            (0.002 * bot_rx, 0.002 * bot_rz, -0.32 * height, 0.05),
        ]
        nr, nc = len(prof), n_seg + 1
        P = np.zeros((nr, nc, 3), dtype=np.float64)
        UV = np.zeros((nr, nc, 2), dtype=np.float64)
        angs = np.linspace(0.0, TAU, nc); angs[-1] = 0.0
        for r_i, (rx, rz, yy_l, vv) in enumerate(prof):
            for c_i, a in enumerate(angs):
                lp = np.array([rx * math.sin(a), yy_l, rz * math.cos(a)])
                P[r_i, c_i] = ctr + R @ lp
                UV[r_i, c_i] = map_esper_uv(tile, c_i / float(n_seg), vv, sub_v=sub_v)
        self.add_grid(P, UV, bone_w, closed_u=True, flip=True)

    def add_qirba_waterskin(self, top_tie_pos, belly_dir, length: float, width: float, bone_w):
        """Sculpted tied goat-hide qirba waterskin with wooden neck bung & leather sling."""
        p0 = np.asarray(top_tie_pos, dtype=np.float64)
        ax = normalize(belly_dir)
        hs = [0.0, 0.04 * length, 0.16 * length, 0.45 * length, 0.78 * length, 0.96 * length, 1.00 * length]
        rs = [
            [0.016, 0.016],
            [0.022, 0.020],
            [0.42 * width, 0.34 * width],
            [0.88 * width, 0.72 * width],
            [1.00 * width, 0.82 * width],
            [0.64 * width, 0.52 * width],
            [0.12 * width, 0.10 * width],
        ]
        self.add_tube([p0 + ax * h for h in hs], rs, bone_w, "leather_qirba", sub_v=(0.55, 0.98), n_seg=10)
        # Tied cord collar & wooden bung at spout
        self.add_torus(p0 + ax * (0.06 * length), ax, 0.024, 0.006, bone_w, "rope_tassels", sub_v=(0.04, 0.48), n_maj=8, n_min=5)
        self.add_tube([p0 - ax * 0.025, p0 + ax * 0.02], [[0.012, 0.012], [0.015, 0.015]],
                      bone_w, "hardwood_poles", sub_v=(0.04, 0.48), n_seg=6)

    def finalize(self, ground_snap: bool = False):
        P = np.concatenate(self.pos, axis=0).astype(np.float32)
        N = np.concatenate(self.nrm, axis=0).astype(np.float32)
        UV = np.concatenate(self.uv, axis=0).astype(np.float32)
        JT = np.concatenate(self.jt, axis=0).astype(np.uint8)
        WT = np.concatenate(self.wt, axis=0).astype(np.uint8)
        TRI = np.concatenate(self.tri, axis=0).astype(np.uint32)
        if ground_snap:
            P[:, 1] -= float(P[:, 1].min())
        T = compute_lengyel_tangents(P, N, UV, TRI)
        return P, N, T, UV, JT, WT, TRI


# ==============================================================================
# 4. #10 & #9: Rigged Single-Humped Desert Dromedary Camel (`dromedary`)
# ==============================================================================

DROM_BONES: List[Tuple[str, Optional[str], Tuple[float, float, float]]] = [
    ("Pelvis",          None,             ( 0.000, 1.440, -0.580)),
    ("Spine",           "Pelvis",         ( 0.000, 1.500, -0.040)),
    ("Hump",            "Spine",          ( 0.000, 1.860, -0.050)),
    ("Socket_Rider",    "Spine",          ( 0.000, 1.980, -0.050)),
    ("Chest",           "Spine",          ( 0.000, 1.420,  0.460)),
    ("Neck1",           "Chest",          ( 0.000, 1.220,  0.700)),
    ("Neck2",           "Neck1",          ( 0.000, 1.420,  1.000)),
    ("Neck3",           "Neck2",          ( 0.000, 1.760,  1.130)),
    ("Head",            "Neck3",          ( 0.000, 2.010,  1.200)),
    ("Jaw",             "Head",           ( 0.000, 1.930,  1.280)),
    ("EarL",            "Head",           ( 0.092, 2.115,  1.155)),
    ("EarR",            "Head",           (-0.092, 2.115,  1.155)),
    ("Socket_LeadRope", "Head",           ( 0.000, 1.835,  1.410)),
    ("Tail1",           "Pelvis",         ( 0.000, 1.460, -0.950)),
    ("Tail2",           "Tail1",          ( 0.000, 1.130, -1.160)),
    # 4-segment couching forelegs (Upper -> Forearm -> Carpus/Knee -> Foot pad)
    ("FrontL_Upper",    "Chest",          ( 0.200, 1.320,  0.480)),
    ("FrontL_Forearm",  "FrontL_Upper",   ( 0.195, 0.980,  0.400)),
    ("FrontL_Carpus",   "FrontL_Forearm", ( 0.190, 0.520,  0.460)),
    ("FrontL_Foot",     "FrontL_Carpus",  ( 0.190, 0.090,  0.490)),
    ("FrontR_Upper",    "Chest",          (-0.200, 1.320,  0.480)),
    ("FrontR_Forearm",  "FrontR_Upper",   (-0.195, 0.980,  0.400)),
    ("FrontR_Carpus",   "FrontR_Forearm", (-0.190, 0.520,  0.460)),
    ("FrontR_Foot",     "FrontR_Carpus",  (-0.190, 0.090,  0.490)),
    # 4-segment couching hindlegs (Thigh -> Stifle -> Hock -> Foot pad)
    ("BackL_Thigh",     "Pelvis",         ( 0.210, 1.360, -0.580)),
    ("BackL_Stifle",    "BackL_Thigh",    ( 0.210, 0.960, -0.460)),
    ("BackL_Hock",      "BackL_Stifle",   ( 0.200, 0.520, -0.640)),
    ("BackL_Foot",      "BackL_Hock",     ( 0.200, 0.090, -0.580)),
    ("BackR_Thigh",     "Pelvis",         (-0.210, 1.360, -0.580)),
    ("BackR_Stifle",    "BackR_Thigh",    (-0.210, 0.960, -0.460)),
    ("BackR_Hock",      "BackR_Stifle",   (-0.200, 0.520, -0.640)),
    ("BackR_Foot",      "BackR_Hock",     (-0.200, 0.090, -0.580)),
]


def _add_4seg_camel_limb(acc: SkinnedMeshBuilder, joints_4, radii_4, top_bone: str, limb_bones: List[str]):
    """Multi-ring 4-segment camel leg with calloused knee/hock joint relief & broad cloven desert foot-pad at y=0."""
    p0, p1, p2, p3 = [np.asarray(p, dtype=np.float64) for p in joints_4]
    r0, r1, r2, r3 = radii_4
    rings = []

    # Seg 0: Upper -> Forearm/Stifle
    for k in range(5):
        u = k / 4.0
        c = p0 * (1.0 - u) + p1 * u
        sw = 1.0 + 0.12 * math.sin(math.pi * u)
        rx = (r0[0] * (1 - u) + r1[0] * u) * sw
        rz = (r0[1] * (1 - u) + r1[1] * u) * sw
        w_top = max(0.0, 0.42 * (1.0 - u / 0.45))
        w_b1 = max(0.0, 0.35 * (u - 0.65) / 0.35)
        w_b0 = 1.0 - w_top - w_b1
        rings.append((c, rx, rz, {top_bone: w_top, limb_bones[0]: w_b0, limb_bones[1]: w_b1}, 0.20 + 0.14 * u))

    # Seg 1: Forearm/Stifle -> Carpus/Hock (calloused knee pad at k=4!)
    for k in range(1, 5):
        u = k / 4.0
        c = p1 * (1.0 - u) + p2 * u
        knobby = 1.12 if k == 4 else (1.0 + 0.08 * math.sin(math.pi * u))
        rx = (r1[0] * (1 - u) + r2[0] * u) * knobby
        rz = (r1[1] * (1 - u) + r2[1] * u) * (1.16 if k == 4 else knobby)
        w_b0 = max(0.0, 0.28 * (1.0 - u / 0.35))
        w_b2 = max(0.0, 0.42 * (u - 0.65) / 0.35)
        w_b1 = 1.0 - w_b0 - w_b2
        vv = 0.88 if k == 4 else (0.34 + 0.14 * u)
        rings.append((c, rx, rz, {limb_bones[0]: w_b0, limb_bones[1]: w_b1, limb_bones[2]: w_b2}, vv))

    # Seg 2: Carpus/Hock -> Fetlock/Foot
    for k in range(1, 5):
        u = k / 4.0
        c = p2 * (1.0 - u) + p3 * u
        rx = r2[0] * (1 - u) + r3[0] * u
        rz = r2[1] * (1 - u) + r3[1] * u
        w_b1 = max(0.0, 0.25 * (1.0 - u / 0.35))
        w_b3 = max(0.0, 0.45 * (u - 0.65) / 0.35)
        w_b2 = 1.0 - w_b1 - w_b3
        rings.append((c, rx, rz, {limb_bones[1]: w_b1, limb_bones[2]: w_b2, limb_bones[3]: w_b3}, 0.40 + 0.12 * u))

    n_seg = 10
    nc = n_seg + 1
    angs = np.linspace(0.0, TAU, nc); angs[-1] = 0.0
    nr = len(rings)
    P = np.zeros((nr, nc, 3), dtype=np.float64)
    UV = np.zeros((nr, nc, 2), dtype=np.float64)
    Wg = []
    for r_i, (ctr, rx, rz, wd, vv) in enumerate(rings):
        Wg.append([wd] * nc)
        for c_i, a in enumerate(angs):
            P[r_i, c_i] = np.array([ctr[0] + rx * math.sin(a), ctr[1], ctr[2] + rz * math.cos(a)])
            UV[r_i, c_i] = map_esper_uv("dromedary_coat", c_i / float(n_seg), vv, sub_v=(0.02, 0.96))
    acc.add_grid(P, UV, Wg, closed_u=True, flip=True)

    # Broad cushioned cloven 2-toed desert camel foot-pad resting flush on y = 0.000 m!
    pad_ctr_z = p3[2] + 0.032
    pad_rings = [
        (np.array([p3[0], p3[1], p3[2]]),           r3[0] * 0.96, r3[1] * 0.96, 0.00, {limb_bones[2]: 0.25, limb_bones[3]: 0.75}),
        (np.array([p3[0], 0.038, pad_ctr_z]),       0.082,        0.098,        0.02, {limb_bones[3]: 1.0}),
        (np.array([p3[0], 0.010, pad_ctr_z + 0.01]), 0.088,       0.106,        0.025, {limb_bones[3]: 1.0}),
        (np.array([p3[0], 0.000, pad_ctr_z + 0.01]), 0.084,       0.102,        0.022, {limb_bones[3]: 1.0}),
        (np.array([p3[0], 0.000, pad_ctr_z + 0.01]), 0.002,       0.002,        0.00, {limb_bones[3]: 1.0}),
    ]
    P_f = np.zeros((len(pad_rings), nc, 3), dtype=np.float64)
    UV_f = np.zeros((len(pad_rings), nc, 2), dtype=np.float64)
    Wg_f = []
    for r_i, (ctr, rx, rz, z_toe, wd) in enumerate(pad_rings):
        Wg_f.append([wd] * nc)
        for c_i, a in enumerate(angs):
            sa, ca = math.sin(a), math.cos(a)
            cleft = 1.0
            if ca > 0.35 and 1 <= r_i <= 3:
                cleft = 1.0 - 0.28 * math.exp(-((sa / 0.26) ** 2))
            P_f[r_i, c_i] = np.array([ctr[0] + rx * sa, ctr[1], ctr[2] + (rz * ca + (z_toe if ca > 0 else 0.0)) * cleft])
            UV_f[r_i, c_i] = map_esper_uv("horn_pad_claw", c_i / float(n_seg), r_i / 4.0, sub_v=(0.52, 0.96))
    acc.add_grid(P_f, UV_f, Wg_f, closed_u=True, flip=True)


def _dromedary_body_weights(pt: np.ndarray, s_hint: float) -> Dict[str, float]:
    z, y = float(pt[2]), float(pt[1])
    if s_hint > 0.80 or (y > 1.90 and z > 1.16):
        return {"Head": 1.0}
    if s_hint > 0.68:
        u = float(smoothstep(0.68, 0.81, s_hint))
        return {"Neck3": 1.0 - u, "Head": u}
    if s_hint > 0.56:
        u = float(smoothstep(0.56, 0.68, s_hint))
        return {"Neck2": 1.0 - u, "Neck3": u}
    if s_hint > 0.45:
        u = float(smoothstep(0.45, 0.56, s_hint))
        return {"Neck1": 1.0 - u, "Neck2": u}
    if s_hint > 0.36:
        u = float(smoothstep(0.36, 0.45, s_hint))
        return {"Chest": 1.0 - u, "Neck1": u}
    # Hump apex blend!
    if y > 1.72 and -0.42 < z < 0.32:
        wh = float(smoothstep(1.72, 1.94, y)) * math.exp(-(((z + 0.05) / 0.28) ** 2))
        if wh > 0.02:
            return {"Hump": wh, "Spine": 1.0 - wh}
    if z < -0.34:
        u = float(smoothstep(-0.88, -0.34, z))
        return {"Pelvis": 1.0 - u, "Spine": u}
    if z < 0.24:
        u = float(smoothstep(-0.34, 0.24, z))
        return {"Spine": 1.0 - u, "Chest": u}
    return {"Chest": 1.0}


def _build_dromedary_hawiya_base(t: SkinnedMeshBuilder, bone_names: List[str]):
    """Shared Dasri sadu under-blanket + straw-stuffed flank cushions + crossed hardwood hawiya pack arches."""
    w_sad = {"Spine": 0.62, "Hump": 0.20, "Chest": 0.18}
    # 1. Woven crimson/charcoal Sadu saddle-blanket draping over flanks around hump
    zs = np.linspace(-0.56, 0.42, 11)
    us = np.linspace(-1.0, 1.0, 15)

    def sadu_surf(z, u, sz):
        ang = u * 1.24
        hump_env = math.exp(-(((z + 0.05) / 0.28) ** 2))
        rx = 0.335 + 0.02 * (1.0 - abs(u))
        ry = 0.36 + 0.33 * hump_env * (max(0.0, math.cos(ang)) ** 2.0)
        y_c = 1.48 - 0.04 * abs(z)
        pt = np.array([rx * math.sin(ang), y_c + ry * math.cos(ang), z])
        return pt, normalize([math.sin(ang), math.cos(ang), 0.0])

    t.add_drape_sheet(zs, us, sadu_surf, 0.020, lambda p: _dromedary_body_weights(p, 0.24), "sadu_tapestry", sub_v=(0.02, 0.98))

    # 2. Plump straw-stuffed burlap *masama* flank cushions straddling both sides of the hump!
    for s in (-1.0, 1.0):
        c_pts = catmull_rom([
            [s * 0.25, 1.62, -0.46],
            [s * 0.31, 1.68, -0.06],
            [s * 0.26, 1.62,  0.34],
        ], 9)
        t.add_tube(c_pts, [[0.105, 0.125]] * 9, lambda _: w_sad, "sheepskin_cushion", sub_v=(0.54, 0.98), n_seg=8)

    # 3. Crossed seasoned acacia hardwood *hawiya* pack-frame X-arches (fore z=+0.30, aft z=-0.40) + side bars!
    for zc, tilt_z in ((0.30, 0.10), (-0.40, -0.10)):
        for s in (-1.0, 1.0):
            p_lo = [s * 0.37, 1.46, zc]
            p_hi = [-s * 0.09, 2.12, zc + tilt_z]
            t.add_tube([p_lo, p_hi], [[0.026, 0.022], [0.022, 0.018]], lambda _: w_sad, "hardwood_poles", sub_v=(0.04, 0.48), n_seg=6)
        # Rawhide lashing wrap at X-crossing
        t.add_torus([0.0, 1.98, zc + tilt_z * 0.78], [0.0, 0.0, 1.0], 0.045, 0.012, w_sad, "rope_tassels", sub_v=(0.04, 0.48), n_maj=8, n_min=5)

    for s in (-1.0, 1.0):
        for y_bar, x_bar in ((1.56, 0.36), (1.80, 0.27)):
            t.add_tube([[s * x_bar, y_bar, -0.48], [s * x_bar, y_bar, 0.38]],
                       [[0.022, 0.022], [0.022, 0.022]], lambda _: w_sad, "hardwood_poles", sub_v=(0.04, 0.48), n_seg=6)

    # 4. Braided girth strap, breastcollar & crupper
    t.add_harness_band(
        lambda a: [0.345 * math.sin(a), 1.44 + 0.385 * math.cos(a), 0.18],
        width=0.072, thick=0.016, weight_fn={"Spine": 0.5, "Chest": 0.5}, tile="leather_qirba", sub_v=(0.04, 0.48), n_u=14,
    )
    br_pts = catmull_rom([
        [-0.34, 1.54, 0.30], [-0.24, 1.24, 0.64], [0.0, 1.16, 0.72], [0.24, 1.24, 0.64], [0.34, 1.54, 0.30]
    ], 11)
    t.add_tube(br_pts, [[0.016, 0.028]] * 11, lambda u: {"Chest": 0.65, "Neck1": 0.35} if 0.25 < u < 0.75 else w_sad,
               "sadu_tapestry", sub_v=(0.15, 0.85), n_seg=6)


def _add_dromedary_khurj_and_qirbas(t: SkinnedMeshBuilder, full_bulge: bool = False):
    """Add twin Sadu-woven khurj saddlebags + twin tied goat-hide qirba waterskins on both flanks."""
    w_sad = {"Spine": 0.68, "Chest": 0.32}
    bulge = 1.16 if full_bulge else 1.00
    for s in (-1.0, 1.0):
        # Plump Sadu-woven *khurj* saddlebag slung on flank
        kx, ky, kz = s * 0.43, 1.38, -0.14
        t.add_box([kx, ky, kz], [0.125 * bulge, 0.22 * bulge, 0.29], rot_z(-s * 0.13),
                  w_sad, "sadu_tapestry", sub_v=(0.04, 0.96), bevel=0.24)
        # Decorative Sadu top flap + 3 hanging crimson/saffron wool tassels
        t.add_box([kx + s * 0.015, ky + 0.12 * bulge, kz], [0.132 * bulge, 0.085, 0.30], rot_z(-s * 0.13),
                  w_sad, "sadu_tapestry", sub_v=(0.20, 0.80), bevel=0.20)
        for dz_t in (-0.20, 0.0, 0.20):
            tx, ty, tz = kx + s * 0.08, ky - 0.20 * bulge, kz + dz_t
            t.add_tube([[tx, ty + 0.05, tz], [tx + s * 0.02, ty - 0.11, tz]],
                       [[0.016, 0.016], [0.028, 0.028]], lambda _: w_sad, "rope_tassels", sub_v=(0.56, 0.98), n_seg=6)

        # Slung plump greased *qirba* goat-hide waterskin forward of khurj!
        q_top = [s * 0.34, 1.66, 0.28]
        q_dir = [s * 0.26, -0.92, -0.06]
        t.add_qirba_waterskin(q_top, q_dir, length=0.46, width=0.125 * bulge, bone_w={"Chest": 0.55, "Spine": 0.45})


def build_dromedary() -> Dict:
    bnames = [b[0] for b in DROM_BONES]
    jmap = {b[0]: np.array(b[2], dtype=np.float64) for b in DROM_BONES}
    acc = SkinnedMeshBuilder(bnames)

    # 1. Anatomical barrel, single high dorsal hump (apex ~2.15 m!), slender deep S-curved neck & Roman-nosed head
    # Total nose-to-tail span: z = -1.31 m (tail tuft) to +1.54 m (muzzle tip) = 2.85 m!
    knots = [
        [0.0, 1.44, -0.96, 0.13, 0.15],
        [0.0, 1.46, -0.72, 0.26, 0.26],
        [0.0, 1.48, -0.38, 0.31, 0.32],
        [0.0, 1.48, -0.05, 0.33, 0.35],  # Under single dorsal hump!
        [0.0, 1.43,  0.34, 0.30, 0.37],  # Deep brisket/chest
        [0.0, 1.28,  0.62, 0.21, 0.25],  # Base of neck
        [0.0, 1.17,  0.86, 0.145, 0.19], # Deep S-curve dip!
        [0.0, 1.38,  1.05, 0.125, 0.165],
        [0.0, 1.72,  1.15, 0.115, 0.145],
        [0.0, 1.99,  1.20, 0.115, 0.135], # Occiput / poll
        [0.0, 2.02,  1.33, 0.098, 0.115], # Brow / Roman bridge
        [0.0, 1.95,  1.45, 0.072, 0.082],
        [0.0, 1.89,  1.53, 0.052, 0.062], # Split-lip muzzle tip!
    ]
    sp = catmull_rom(knots, 34)

    def drom_profile(s, a, dx, dy):
        ca = math.cos(a)
        # Single prominent Dasri dorsal hump centered around s = 0.25 (z ~ -0.05), reaching y = 2.15 m!
        h_env = math.exp(-(((s - 0.245) / 0.095) ** 2))
        if ca > 0.0:
            dy += 0.325 * h_env * (ca ** 1.85)
            dx *= 1.0 - 0.18 * h_env * (ca ** 1.4)
        else:
            # Tucked desert waist behind ribs (s ~ 0.15) & deep sternal keel at chest (s ~ 0.34)
            waist = math.exp(-(((s - 0.15) / 0.08) ** 2))
            keel = math.exp(-(((s - 0.34) / 0.07) ** 2))
            dy += 0.10 * waist * ((-ca) ** 1.4) - 0.08 * keel * ((-ca) ** 1.6)
        return dx, dy

    def drom_v(s, a, pt):
        ca = math.cos(a)
        h_env = math.exp(-(((s - 0.245) / 0.10) ** 2))
        woolly = float(smoothstep(0.35, 0.78, ca)) * float(smoothstep(0.25, 0.70, h_env))
        throat_mane = float(smoothstep(-0.20, -0.65, ca)) * float(smoothstep(0.42, 0.50, s)) * float(1.0 - smoothstep(0.72, 0.80, s))
        w_crest = max(woolly, throat_mane)
        return (0.08 + 0.42 * s) * (1.0 - w_crest) + 0.68 * w_crest

    acc.add_tube(sp[:, :3], sp[:, 3:5], lambda s: (lambda a, pt, sh=s: _dromedary_body_weights(pt, sh)),
                 "dromedary_coat", sub_v=(0.02, 0.80), n_seg=18, profile_fn=drom_profile, v_fn=drom_v)

    # Articulated lower mandible (`Jaw` bone) for realistic cud-chewing in `couched_idle`!
    jaw_pts = [[0.0, 1.92, 1.24], [0.0, 1.88, 1.38], [0.0, 1.855, 1.50]]
    acc.add_tube(jaw_pts, [[0.068, 0.052], [0.054, 0.044], [0.038, 0.032]],
                 "Jaw", "dromedary_coat", sub_v=(0.10, 0.52), n_seg=8)

    # Horny sternal pedestal pad under chest (`Chest` bone, contacts ground cleanly when couched!)
    acc.add_box([0.0, 1.02, 0.38], [0.095, 0.055, 0.15], rot_x(0.08),
                {"Chest": 0.85, "Spine": 0.15}, "dromedary_coat", sub_v=(0.83, 0.98), bevel=0.30)

    # Prominent supraorbital camel brows, glossy lidded amber eyes, and furry rounded ears (`EarL`, `EarR`)
    for s, eb in ((1.0, "EarL"), (-1.0, "EarR")):
        acc.add_ellipsoid([s * 0.098, 2.025, 1.31], [0.024, 0.026, 0.032], "Head", "fauna_eyes_nose", sub_v=(0.04, 0.48), n_lat=6, n_lon=8)
        acc.add_tube([[s * 0.088, 2.055, 1.27], [s * 0.112, 2.062, 1.315], [s * 0.092, 2.048, 1.355]],
                     [[0.016, 0.014], [0.022, 0.018], [0.015, 0.013]], "Head", "dromedary_coat", sub_v=(0.15, 0.50), n_seg=6)
        ep = jmap[eb]
        ed = normalize([s * 0.55, 0.78, -0.18])
        acc.add_tube([ep, ep + ed * 0.055, ep + ed * 0.105],
                     [[0.028, 0.018], [0.034, 0.020], [0.014, 0.010]],
                     lambda u, b=eb: {"Head": max(0.0, 1.0 - u * 2.5), b: min(1.0, u * 2.5)},
                     "dromedary_coat", sub_v=(0.56, 0.78), n_seg=8)

    # Tufted desert tail (`Tail1`, `Tail2`) reaching z = -1.31 m
    t_pts = catmull_rom([
        [0.0, 1.46, -0.95, 0.038, 0.038],
        [0.0, 1.28, -1.10, 0.030, 0.030],
        [0.0, 1.06, -1.22, 0.048, 0.038],
        [0.0, 0.90, -1.29, 0.058, 0.042],
        [0.0, 0.80, -1.31, 0.018, 0.016],
    ], 10)
    acc.add_tube(t_pts[:, :3], t_pts[:, 3:5], lambda u: chain_weights(u, ["Tail1", "Tail2"]),
                 "dromedary_coat", sub_v=(0.35, 0.78), n_seg=8)

    # 4 Articulated 4-segment legs resting at min_y = 0.000 m
    for pre in ("FrontL", "FrontR"):
        _add_4seg_camel_limb(
            acc,
            [jmap[f"{pre}_Upper"], jmap[f"{pre}_Forearm"], jmap[f"{pre}_Carpus"], jmap[f"{pre}_Foot"]],
            [(0.125, 0.145), (0.078, 0.092), (0.054, 0.062), (0.050, 0.056)],
            top_bone="Chest",
            limb_bones=[f"{pre}_Upper", f"{pre}_Forearm", f"{pre}_Carpus", f"{pre}_Foot"],
        )
    for pre in ("BackL", "BackR"):
        _add_4seg_camel_limb(
            acc,
            [jmap[f"{pre}_Thigh"], jmap[f"{pre}_Stifle"], jmap[f"{pre}_Hock"], jmap[f"{pre}_Foot"]],
            [(0.145, 0.175), (0.092, 0.110), (0.054, 0.066), (0.050, 0.056)],
            top_bone="Pelvis",
            limb_bones=[f"{pre}_Thigh", f"{pre}_Stifle", f"{pre}_Hock", f"{pre}_Foot"],
        )

    # Permanent braided leather head-halter (`khitam`) + brass lead-ring right at `Socket_LeadRope`!
    acc.add_harness_band(
        lambda a: [0.072 * math.sin(a), 1.93 + 0.082 * math.cos(a), 1.41],
        width=0.026, thick=0.009, weight_fn={"Head": 0.75, "Jaw": 0.25}, tile="leather_qirba", sub_v=(0.04, 0.48), n_u=12,
    )
    acc.add_harness_band(
        lambda a: [0.108 * math.sin(a), 2.00 + 0.115 * math.cos(a), 1.19 - 0.04 * math.cos(a)],
        width=0.026, thick=0.009, weight_fn="Head", tile="leather_qirba", sub_v=(0.04, 0.48), n_u=12,
    )
    for s in (-1.0, 1.0):
        acc.add_tube([[s * 0.074, 1.93, 1.41], [s * 0.110, 2.00, 1.20]],
                     [[0.010, 0.014], [0.010, 0.014]], "Head", "leather_qirba", sub_v=(0.04, 0.48), n_seg=6)
        acc.add_torus([s * 0.076, 1.93, 1.41], [1.0, 0.0, 0.0], 0.020, 0.005, "Head", "brass_iron_hdw", sub_v=(0.04, 0.48), n_maj=8, n_min=5)
    # Under-jaw brass halter lead-ring centered at Socket_LeadRope (0.0, 1.835, 1.410)!
    acc.add_torus([0.0, 1.835, 1.410], [1.0, 0.0, 0.0], 0.028, 0.007,
                  {"Head": 0.70, "Jaw": 0.30}, "brass_iron_hdw", sub_v=(0.04, 0.48), n_maj=10, n_min=5)

    # --- Build the 4 Swappable Load/Tack States (#9 & #13) ---
    # 1. `Slot_Tack_ShadadRiding` (#13: Crossed hardwood shadad riding saddle, sheepskin seat, crimson/black sadu blanket + wool tassels)
    t_shad = SkinnedMeshBuilder(bnames)
    w_sad = {"Spine": 0.62, "Hump": 0.22, "Chest": 0.16}
    zs_r = np.linspace(-0.58, 0.44, 11)
    us_r = np.linspace(-1.0, 1.0, 15)

    def shad_blanket(z, u, sz):
        ang = u * 1.32
        hump_env = math.exp(-(((z + 0.05) / 0.28) ** 2))
        rx = 0.34 + 0.03 * abs(u)
        ry = 0.365 + 0.32 * hump_env * (max(0.0, math.cos(ang)) ** 2.0)
        pt = np.array([rx * math.sin(ang), 1.48 - 0.03 * abs(z) + ry * math.cos(ang), z])
        return pt, normalize([math.sin(ang), math.cos(ang), 0.0])

    t_shad.add_drape_sheet(zs_r, us_r, shad_blanket, 0.022, lambda p: _dromedary_body_weights(p, 0.24), "sadu_tapestry", sub_v=(0.02, 0.98))
    # Hanging crimson/saffron/black wool tassels along both saddle-blanket hems & breastcollar!
    for s in (-1.0, 1.0):
        for z_t in np.linspace(-0.48, 0.34, 6):
            tx, ty = s * 0.345, 1.24
            t_shad.add_tube([[tx, ty + 0.04, z_t], [tx + s * 0.02, ty - 0.14, z_t]],
                            [[0.015, 0.015], [0.028, 0.028]], lambda _: w_sad, "rope_tassels", sub_v=(0.56, 0.98), n_seg=6)
    # Crossed hardwood *shadad* riding trees w/ tall carved pommel (*ghazala* z=+0.32) & cantle fork (z=-0.40)!
    for zc, h_peg, lean in ((0.30, 2.26, 0.08), (-0.38, 2.22, -0.08)):
        for s in (-1.0, 1.0):
            t_shad.add_tube([[s * 0.35, 1.50, zc], [-s * 0.04, 2.06, zc + lean * 0.6]],
                            [[0.024, 0.020], [0.020, 0.018]], lambda _: w_sad, "hardwood_poles", sub_v=(0.04, 0.48), n_seg=6)
        # Tall vertical turned hardwood pommel / cantle post with brass finial dome!
        t_shad.add_tube([[0.0, 1.98, zc + lean * 0.5], [0.0, h_peg, zc + lean]],
                        [[0.028, 0.028], [0.022, 0.022]], lambda _: w_sad, "hardwood_poles", sub_v=(0.04, 0.48), n_seg=8)
        t_shad.add_ellipsoid([0.0, h_peg + 0.018, zc + lean], [0.032, 0.028, 0.032], w_sad, "brass_iron_hdw", sub_v=(0.04, 0.48), n_lat=6, n_lon=8)
    for s in (-1.0, 1.0):
        t_shad.add_tube([[s * 0.24, 1.84, -0.42], [s * 0.24, 1.84, 0.34]],
                        [[0.022, 0.022], [0.022, 0.022]], lambda _: w_sad, "hardwood_poles", sub_v=(0.04, 0.48), n_seg=6)
    # Plush cream sheepskin seat pad cradled between pommel & cantle right under Socket_Rider!
    zs_sh = np.linspace(-0.34, 0.26, 9)
    us_sh = np.linspace(-1.0, 1.0, 11)

    def fleece_seat(z, u, sz):
        ang = u * 0.72
        sag = -0.05 * (1.0 - ((z + 0.04) / 0.30) ** 2)
        pt = np.array([0.26 * math.sin(ang), 1.72 + sag + 0.24 * math.cos(ang), z])
        return pt, normalize([math.sin(ang), math.cos(ang), 0.0])

    t_shad.add_drape_sheet(zs_sh, us_sh, fleece_seat, 0.032, w_sad, "sheepskin_cushion", sub_v=(0.02, 0.48))
    t_shad.add_harness_band(
        lambda a: [0.345 * math.sin(a), 1.44 + 0.385 * math.cos(a), 0.18],
        width=0.070, thick=0.016, weight_fn={"Spine": 0.5, "Chest": 0.5}, tile="leather_qirba", sub_v=(0.04, 0.48), n_u=14,
    )
    # Decorative Sadu breastcollar with brass bell & crimson chest tassel + leather riding reins!
    br_r = catmull_rom([[-0.34, 1.56, 0.28], [-0.23, 1.24, 0.64], [0.0, 1.15, 0.73], [0.23, 1.24, 0.64], [0.34, 1.56, 0.28]], 11)
    t_shad.add_tube(br_r, [[0.016, 0.030]] * 11, lambda u: {"Chest": 0.65, "Neck1": 0.35} if 0.25 < u < 0.75 else w_sad,
                    "sadu_tapestry", sub_v=(0.10, 0.90), n_seg=6)
    t_shad.add_tube([[0.0, 1.14, 0.74], [0.0, 0.94, 0.74]], [[0.018, 0.018], [0.034, 0.034]],
                    {"Chest": 0.65, "Neck1": 0.35}, "rope_tassels", sub_v=(0.56, 0.98), n_seg=6)
    for s in (-1.0, 1.0):
        rein = catmull_rom([[s * 0.076, 1.92, 1.40], [s * 0.16, 1.58, 1.02], [s * 0.18, 1.76, 0.56], [s * 0.05, 2.18, 0.34]], 11)
        t_shad.add_tube(rein, [[0.008, 0.008]] * 11,
                        lambda u: chain_weights(1.0 - u, ["Spine", "Chest", "Neck1", "Neck2", "Neck3", "Head"]),
                        "leather_qirba", sub_v=(0.04, 0.48), n_seg=5)

    # 2. `Slot_Tack_HawiyaEmpty` (#9 State 1 — Empty wooden hawiya pack-saddle over sadu pad & straw cushions)
    t_empty = SkinnedMeshBuilder(bnames)
    _build_dromedary_hawiya_base(t_empty, bnames)

    # 3. `Slot_Tack_HalfLoad` (#9 State 2 — Hawiya + plump sadu khurj saddlebags + twin tied qirba waterskins)
    t_half = SkinnedMeshBuilder(bnames)
    _build_dromedary_hawiya_base(t_half, bnames)
    _add_dromedary_khurj_and_qirbas(t_half, full_bulge=False)

    # 4. `Slot_Tack_FullLoad` (#9 State 3 — Hawiya + full khurj + qirbas + rolled striped bayt goat-hair tent cloth + 3.0m tent-pole bundle + coiled rope!)
    t_full = SkinnedMeshBuilder(bnames)
    _build_dromedary_hawiya_base(t_full, bnames)
    _add_dromedary_khurj_and_qirbas(t_full, full_bulge=True)

    # Heavy rolled black-and-brown striped *bayt* goat-hair tent bale strapped transversely across top crown!
    bayt_pts = catmull_rom([
        [-0.58, 2.02, -0.05], [-0.28, 2.16, -0.05], [0.0, 2.20, -0.05], [0.28, 2.16, -0.05], [0.58, 2.02, -0.05]
    ], 11)
    t_full.add_tube(bayt_pts, [[0.145, 0.135], [0.165, 0.155], [0.175, 0.160], [0.175, 0.160], [0.175, 0.160],
                               [0.180, 0.165], [0.175, 0.160], [0.175, 0.160], [0.175, 0.160], [0.165, 0.155], [0.145, 0.135]],
                    lambda _: w_sad, "bayt_goat_tent", sub_v=(0.02, 0.98), n_seg=12)
    for xr in (-0.32, 0.0, 0.32):
        t_full.add_torus([xr, 2.17 - 0.12 * abs(xr), -0.05], [1.0, 0.0, 0.0], 0.178, 0.011, w_sad, "rope_tassels", sub_v=(0.04, 0.48), n_maj=12, n_min=5)

    # Lashed 3.00 m wooden tent-pole bundle (`z = -1.46 .. +1.54 m` = 3.00 m exact!) along left (+X) upper pack arch!
    pole_pitch = rot_x(-0.08)  # slight nose-up rake so aft ends stay ~1.55 m standing / ~0.62 m couched (well clear of ground!)
    pole_ctr = np.array([0.41, 1.78, 0.04])
    pole_offsets = [(0.0, 0.0), (0.042, 0.024), (-0.038, 0.028), (0.036, -0.030), (-0.034, -0.028)]
    for ox, oy in pole_offsets:
        p_rear = pole_ctr + pole_pitch @ np.array([ox, oy, -1.50])
        p_fore = pole_ctr + pole_pitch @ np.array([ox, oy,  1.50])
        t_full.add_tube([p_rear, p_fore], [[0.021, 0.021], [0.018, 0.018]],
                        lambda _: w_sad, "hardwood_poles", sub_v=(0.54, 0.98), n_seg=6)
    for zl in (-0.85, -0.35, 0.25, 0.85):
        lc = pole_ctr + pole_pitch @ np.array([0.0, 0.0, zl])
        t_full.add_torus(lc, pole_pitch @ np.array([0.0, 0.0, 1.0]), 0.064, 0.011, w_sad, "rope_tassels", sub_v=(0.04, 0.48), n_maj=10, n_min=5)

    # Coiled caravan hemp well-rope hung cleanly on right (-X) forward pack-arch horn!
    for ri, mr in enumerate((0.115, 0.135, 0.155)):
        t_full.add_torus([-0.38 - 0.014 * ri, 1.82, 0.30], [1.0, 0.22, 0.0], mr, 0.016,
                         w_sad, "rope_tassels", sub_v=(0.04, 0.48), n_maj=12, n_min=6)

    return {
        "name": "dromedary",
        "kind": "dromedary",
        "bones": DROM_BONES,
        "sockets": ["Socket_LeadRope", "Socket_Rider"],
        "mesh": acc.finalize(ground_snap=True),
        "tack_slots": {
            "Slot_Tack_ShadadRiding": t_shad.finalize(),
            "Slot_Tack_HawiyaEmpty":  t_empty.finalize(),
            "Slot_Tack_HalfLoad":     t_half.finalize(),
            "Slot_Tack_FullLoad":     t_full.finalize(),
        },
        "hitch": [0.0, 1.48, 0.56],
        "walk_speed": 1.65,
    }


# ==============================================================================
# 5. #11: Rigged Desert Goat (`goat`), Awassi Sheep (`sheep`), & Herding Dog (`herding-dog`)
# ==============================================================================

def _small_quad_bones(pelvis_yz, spine_yz, chest_yz, neck1_yz, neck2_yz, head_yz, jaw_yz,
                      ear_xyz, tail_pts, front_x, front_joints_yz, back_x, back_joints_yz) -> List[Tuple[str, Optional[str], Tuple[float, float, float]]]:
    bones: List[Tuple[str, Optional[str], Tuple[float, float, float]]] = [
        ("Pelvis", None,    (0.0, pelvis_yz[0], pelvis_yz[1])),
        ("Spine",  "Pelvis",(0.0, spine_yz[0],  spine_yz[1])),
        ("Chest",  "Spine", (0.0, chest_yz[0],  chest_yz[1])),
        ("Neck1",  "Chest", (0.0, neck1_yz[0],  neck1_yz[1])),
        ("Neck2",  "Neck1", (0.0, neck2_yz[0],  neck2_yz[1])),
        ("Head",   "Neck2", (0.0, head_yz[0],   head_yz[1])),
        ("Jaw",    "Head",  (0.0, jaw_yz[0],    jaw_yz[1])),
        ("EarL",   "Head",  ( ear_xyz[0], ear_xyz[1], ear_xyz[2])),
        ("EarR",   "Head",  (-ear_xyz[0], ear_xyz[1], ear_xyz[2])),
    ]
    pa = "Pelvis"
    for i, tp in enumerate(tail_pts):
        bn = f"Tail{i + 1}"
        bones.append((bn, pa, (0.0, tp[0], tp[1])))
        pa = bn
    for sx, pre in ((1.0, "FrontL"), (-1.0, "FrontR")):
        bones.append((f"{pre}_Upper", "Chest",        (sx * front_x, front_joints_yz[0][0], front_joints_yz[0][1])))
        bones.append((f"{pre}_Lower", f"{pre}_Upper", (sx * front_x * 0.96, front_joints_yz[1][0], front_joints_yz[1][1])))
        bones.append((f"{pre}_Hoof",  f"{pre}_Lower", (sx * front_x * 0.96, front_joints_yz[2][0], front_joints_yz[2][1])))
    for sx, pre in ((1.0, "BackL"), (-1.0, "BackR")):
        bones.append((f"{pre}_Upper", "Pelvis",       (sx * back_x, back_joints_yz[0][0], back_joints_yz[0][1])))
        bones.append((f"{pre}_Lower", f"{pre}_Upper", (sx * back_x * 0.96, back_joints_yz[1][0], back_joints_yz[1][1])))
        bones.append((f"{pre}_Hoof",  f"{pre}_Lower", (sx * back_x * 0.96, back_joints_yz[2][0], back_joints_yz[2][1])))
    return bones


def _add_3seg_limb(acc: SkinnedMeshBuilder, joints_3, radii_4, top_bone: str, limb_bones: List[str],
                   coat_tile: str, coat_sub_v, cloven: bool = True, paw: bool = False):
    p0, p1, p2 = [np.asarray(p, dtype=np.float64) for p in joints_3]
    r0, r1, r2, r_hf = radii_4
    rings = []
    for k in range(5):
        u = k / 4.0
        c = p0 * (1.0 - u) + p1 * u
        sw = 1.0 + 0.12 * math.sin(math.pi * u)
        w_top = max(0.0, 0.40 * (1.0 - u / 0.45))
        w_lo = max(0.0, 0.35 * (u - 0.65) / 0.35)
        rings.append((c, (r0[0] * (1 - u) + r1[0] * u) * sw, (r0[1] * (1 - u) + r1[1] * u) * sw,
                      {top_bone: w_top, limb_bones[0]: 1.0 - w_top - w_lo, limb_bones[1]: w_lo}))
    for k in range(1, 5):
        u = k / 4.0
        c = p1 * (1.0 - u) + p2 * u
        w_up = max(0.0, 0.25 * (1.0 - u / 0.35))
        w_hf = max(0.0, 0.42 * (u - 0.65) / 0.35)
        rings.append((c, r1[0] * (1 - u) + r2[0] * u, r1[1] * (1 - u) + r2[1] * u,
                      {limb_bones[0]: w_up, limb_bones[1]: 1.0 - w_up - w_hf, limb_bones[2]: w_hf}))

    n_seg = 8
    nc = n_seg + 1
    angs = np.linspace(0.0, TAU, nc); angs[-1] = 0.0
    P = np.zeros((len(rings), nc, 3), dtype=np.float64)
    UV = np.zeros((len(rings), nc, 2), dtype=np.float64)
    Wg = []
    for r_i, (ctr, rx, rz, wd) in enumerate(rings):
        Wg.append([wd] * nc)
        for c_i, a in enumerate(angs):
            P[r_i, c_i] = np.array([ctr[0] + rx * math.sin(a), ctr[1], ctr[2] + rz * math.cos(a)])
            UV[r_i, c_i] = map_esper_uv(coat_tile, c_i / float(n_seg), r_i / float(len(rings) - 1), sub_v=coat_sub_v)
    acc.add_grid(P, UV, Wg, closed_u=True, flip=True)

    # Hoof or digitigrade dog paw flush on y = 0.000 m
    z_fwd = 0.028 if paw else 0.018
    f_tile = coat_tile if paw else "horn_pad_claw"
    f_sub = coat_sub_v if paw else (0.52, 0.96)
    f_rings = [
        (p2, r2[0] * 0.95, r2[1] * 0.95, 0.0, {limb_bones[1]: 0.25, limb_bones[2]: 0.75}),
        (np.array([p2[0], 0.022, p2[2] + z_fwd * 0.6]), r_hf[0], r_hf[1], z_fwd * 0.4, {limb_bones[2]: 1.0}),
        (np.array([p2[0], 0.000, p2[2] + z_fwd * 0.8]), r_hf[0] * 0.98, r_hf[1] * 1.04, z_fwd * 0.4, {limb_bones[2]: 1.0}),
        (np.array([p2[0], 0.000, p2[2] + z_fwd * 0.8]), 0.002, 0.002, 0.0, {limb_bones[2]: 1.0}),
    ]
    Pf = np.zeros((len(f_rings), nc, 3), dtype=np.float64)
    UVf = np.zeros((len(f_rings), nc, 2), dtype=np.float64)
    Wgf = []
    for r_i, (ctr, rx, rz, zt, wd) in enumerate(f_rings):
        Wgf.append([wd] * nc)
        for c_i, a in enumerate(angs):
            sa, ca = math.sin(a), math.cos(a)
            cleft = 1.0 - (0.24 * math.exp(-((sa / 0.28) ** 2)) if (cloven and ca > 0.35 and r_i in (1, 2)) else 0.0)
            Pf[r_i, c_i] = np.array([ctr[0] + rx * sa, ctr[1], ctr[2] + (rz * ca + (zt if ca > 0 else 0.0)) * cleft])
            UVf[r_i, c_i] = map_esper_uv(f_tile, c_i / float(n_seg), r_i / 3.0, sub_v=f_sub)
    acc.add_grid(Pf, UVf, Wgf, closed_u=True, flip=True)


def build_desert_goat() -> Dict:
    """Black-and-russet Dasri desert goat (~0.72 m shoulder height, swept scimitar horns, chin beard, upright short tail)."""
    bones = _small_quad_bones(
        pelvis_yz=(0.58, -0.28), spine_yz=(0.60, -0.02), chest_yz=(0.59, 0.22),
        neck1_yz=(0.64, 0.31), neck2_yz=(0.74, 0.39), head_yz=(0.82, 0.46), jaw_yz=(0.77, 0.50),
        ear_xyz=(0.055, 0.85, 0.44), tail_pts=[(0.66, -0.42), (0.76, -0.46)],
        front_x=0.088, front_joints_yz=[(0.50, 0.23), (0.26, 0.22), (0.06, 0.23)],
        back_x=0.094,  back_joints_yz=[(0.52, -0.27), (0.27, -0.32), (0.06, -0.29)],
    )
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2], dtype=np.float64) for b in bones}
    acc = SkinnedMeshBuilder(bnames)

    # Shoulder apex = 0.59 + 0.13 = 0.72 m exact!
    knots = [
        [0.0, 0.59, -0.42, 0.075, 0.085],
        [0.0, 0.60, -0.28, 0.125, 0.130],
        [0.0, 0.59, -0.02, 0.145, 0.150],
        [0.0, 0.59,  0.22, 0.130, 0.135],  # y_top = 0.725 m shoulder!
        [0.0, 0.67,  0.34, 0.085, 0.100],
        [0.0, 0.78,  0.43, 0.068, 0.080],
        [0.0, 0.83,  0.48, 0.066, 0.074],
        [0.0, 0.79,  0.57, 0.048, 0.054],
        [0.0, 0.75,  0.64, 0.034, 0.038],
    ]
    sp = catmull_rom(knots, 22)
    body_chain = ["Pelvis", "Spine", "Chest", "Neck1", "Neck2", "Head", "Head"]

    def goat_v(s, a, pt):
        # Black dorsal cape & chest, russet-tan flank/belly & facial blaze!
        ca = math.cos(a)
        russet_w = float(smoothstep(0.15, -0.45, ca)) * float(smoothstep(0.18, 0.30, s)) * float(1.0 - smoothstep(0.65, 0.78, s))
        blaze = float(smoothstep(0.55, 0.85, abs(math.sin(a)))) * float(smoothstep(0.75, 0.86, s))
        w = max(russet_w, blaze * 0.85)
        return (0.10 + 0.42 * s) * (1.0 - w) + 0.86 * w

    acc.add_tube(sp[:, :3], sp[:, 3:5], lambda s: chain_weights(s, body_chain),
                 "goat_coat", sub_v=(0.02, 0.98), n_seg=14, v_fn=goat_v)

    # Articulated lower jaw + tufted black goat chin-beard!
    acc.add_tube([[0.0, 0.76, 0.49], [0.0, 0.73, 0.61]], [[0.032, 0.026], [0.022, 0.018]],
                 "Jaw", "goat_coat", sub_v=(0.05, 0.55), n_seg=6)
    beard_pts = catmull_rom([[0.0, 0.735, 0.58], [0.0, 0.66, 0.60], [0.0, 0.59, 0.58]], 7)
    acc.add_tube(beard_pts, [[0.022, 0.026], [0.026, 0.032], [0.028, 0.035], [0.026, 0.032],
                             [0.020, 0.026], [0.012, 0.018], [0.004, 0.008]],
                 "Jaw", "goat_coat", sub_v=(0.05, 0.50), n_seg=6)

    # Swept ridged scimitar horns (`Head` bone) + golden horizontal-pupil caprine eyes + lively ears!
    for s, eb in ((1.0, "EarL"), (-1.0, "EarR")):
        h_pts = catmull_rom([
            [s * 0.028, 0.88, 0.46],
            [s * 0.055, 0.96, 0.40],
            [s * 0.090, 0.99, 0.28],
            [s * 0.115, 0.94, 0.16],
        ], 10)
        h_rads = [[0.028 * (1.0 - 0.78 * (i / 9.0)), 0.034 * (1.0 - 0.78 * (i / 9.0))] for i in range(10)]
        acc.add_tube(h_pts, h_rads, "Head", "horn_pad_claw", sub_v=(0.02, 0.45), n_seg=8, cap_start=False)
        acc.add_ellipsoid([s * 0.056, 0.82, 0.51], [0.012, 0.013, 0.016], "Head", "fauna_eyes_nose", sub_v=(0.56, 0.95), n_lat=6, n_lon=8)
        ep = jmap[eb]
        ed = normalize([s * 0.85, -0.18, -0.15])
        acc.add_tube([ep, ep + ed * 0.065, ep + ed * 0.125],
                     [[0.018, 0.012], [0.024, 0.012], [0.008, 0.006]],
                     lambda u, b=eb: {"Head": max(0.0, 1.0 - u * 2.5), b: min(1.0, u * 2.5)},
                     "goat_coat", sub_v=(0.68, 0.95), n_seg=6)

    # Jaunty upright short goat tail!
    acc.add_tube([[0.0, 0.64, -0.41], [0.0, 0.73, -0.45], [0.0, 0.80, -0.46]],
                 [[0.026, 0.026], [0.022, 0.024], [0.010, 0.012]],
                 lambda u: chain_weights(u, ["Tail1", "Tail2"]), "goat_coat", sub_v=(0.05, 0.50), n_seg=6)

    for pre, tb in (("FrontL", "Chest"), ("FrontR", "Chest"), ("BackL", "Pelvis"), ("BackR", "Pelvis")):
        _add_3seg_limb(acc, [jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Hoof"]],
                       [(0.056, 0.068), (0.030, 0.034), (0.022, 0.025), (0.025, 0.030)],
                       tb, [f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Hoof"],
                       "goat_coat", (0.08, 0.85), cloven=True)

    # Woven Sadu herd neckband + tiny cast brass goat bell!
    acc.add_harness_band(
        lambda a: [0.088 * math.sin(a), 0.66 + 0.102 * math.cos(a), 0.34 - 0.04 * math.cos(a)],
        width=0.026, thick=0.008, weight_fn={"Neck1": 0.7, "Chest": 0.3}, tile="sadu_tapestry", sub_v=(0.15, 0.85), n_u=12,
    )
    acc.add_ellipsoid([0.0, 0.54, 0.38], [0.020, 0.026, 0.020], {"Neck1": 0.7, "Chest": 0.3}, "brass_iron_hdw", sub_v=(0.04, 0.48), n_lat=6, n_lon=8)

    return {
        "name": "goat",
        "kind": "goat",
        "bones": bones,
        "sockets": [],
        "mesh": acc.finalize(ground_snap=True),
        "tack_slots": {},
        "hitch": None,
        "walk_speed": 1.15,
    }


def build_desert_sheep() -> Dict:
    """Desert fat-tailed Awassi sheep (~0.76 m shoulder height, cream curly fleece, dark brown/black face & lop ears, plump wool fat-tail)."""
    bones = _small_quad_bones(
        pelvis_yz=(0.58, -0.30), spine_yz=(0.60, -0.02), chest_yz=(0.59, 0.24),
        neck1_yz=(0.65, 0.33), neck2_yz=(0.74, 0.41), head_yz=(0.81, 0.48), jaw_yz=(0.76, 0.52),
        ear_xyz=(0.062, 0.82, 0.46), tail_pts=[(0.60, -0.45), (0.42, -0.52)],
        front_x=0.102, front_joints_yz=[(0.50, 0.24), (0.26, 0.23), (0.06, 0.24)],
        back_x=0.108,  back_joints_yz=[(0.52, -0.28), (0.27, -0.34), (0.06, -0.30)],
    )
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2], dtype=np.float64) for b in bones}
    acc = SkinnedMeshBuilder(bnames)

    # Plump woolly fleece barrel & neck ruff (shoulder apex = 0.59 + 0.17 = 0.76 m exact!)
    fleece_knots = [
        [0.0, 0.59, -0.44, 0.135, 0.135],
        [0.0, 0.60, -0.26, 0.195, 0.180],
        [0.0, 0.59,  0.00, 0.215, 0.195],
        [0.0, 0.59,  0.24, 0.185, 0.172],  # y_top = 0.762 m shoulder!
        [0.0, 0.67,  0.36, 0.130, 0.135],
        [0.0, 0.76,  0.44, 0.095, 0.100],
    ]
    sp_fl = catmull_rom(fleece_knots, 18)
    acc.add_tube(sp_fl[:, :3], sp_fl[:, 3:5],
                 lambda s: chain_weights(s, ["Pelvis", "Spine", "Chest", "Neck1", "Neck2"]),
                 "sheep_fleece", sub_v=(0.02, 0.62), n_seg=16)

    # Contrasting dark brown/black Roman-nosed Awassi sheep head + cream wool poll cap!
    head_knots = [
        [0.0, 0.81, 0.44, 0.068, 0.076],
        [0.0, 0.82, 0.51, 0.062, 0.072],
        [0.0, 0.78, 0.59, 0.048, 0.058],
        [0.0, 0.73, 0.65, 0.038, 0.042],
    ]
    acc.add_tube(catmull_rom(head_knots, 10)[:, :3], catmull_rom(head_knots, 10)[:, 3:5],
                 "Head", "sheep_fleece", sub_v=(0.72, 0.98), n_seg=12)
    acc.add_ellipsoid([0.0, 0.865, 0.46], [0.062, 0.042, 0.058], "Head", "sheep_fleece", sub_v=(0.05, 0.58), n_lat=6, n_lon=10)
    acc.add_tube([[0.0, 0.75, 0.50], [0.0, 0.71, 0.62]], [[0.034, 0.028], [0.024, 0.020]],
                 "Jaw", "sheep_fleece", sub_v=(0.72, 0.98), n_seg=6)

    # Dark pendulous Awassi lop ears (`EarL`, `EarR`) + glossy amber eyes
    for s, eb in ((1.0, "EarL"), (-1.0, "EarR")):
        acc.add_ellipsoid([s * 0.058, 0.815, 0.52], [0.012, 0.013, 0.016], "Head", "fauna_eyes_nose", sub_v=(0.04, 0.48), n_lat=6, n_lon=8)
        ep = jmap[eb]
        e_pts = catmull_rom([ep, ep + [s * 0.065, -0.045, -0.01], ep + [s * 0.095, -0.135, 0.00]], 7)
        acc.add_tube(e_pts, [[0.020, 0.012], [0.032, 0.012], [0.036, 0.011], [0.034, 0.010],
                             [0.028, 0.009], [0.020, 0.008], [0.010, 0.006]],
                     lambda u, b=eb: {"Head": max(0.0, 1.0 - u * 2.5), b: min(1.0, u * 2.5)},
                     "sheep_fleece", sub_v=(0.72, 0.98), n_seg=8)

    # Broad, plump S-curved Awassi wool fat-tail (*alya*) draping over hindquarters!
    ft_pts = catmull_rom([
        [0.0, 0.62, -0.42, 0.095, 0.065],
        [0.0, 0.54, -0.50, 0.135, 0.082],
        [0.0, 0.44, -0.53, 0.125, 0.075],
        [0.0, 0.37, -0.50, 0.075, 0.052],
        [0.0, 0.39, -0.46, 0.032, 0.028],
    ], 11)
    acc.add_tube(ft_pts[:, :3], ft_pts[:, 3:5], lambda u: chain_weights(u, ["Tail1", "Tail2"]),
                 "sheep_fleece", sub_v=(0.04, 0.60), n_seg=12)

    for pre, tb in (("FrontL", "Chest"), ("FrontR", "Chest"), ("BackL", "Pelvis"), ("BackR", "Pelvis")):
        _add_3seg_limb(acc, [jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Hoof"]],
                       [(0.068, 0.078), (0.032, 0.036), (0.024, 0.027), (0.026, 0.031)],
                       tb, [f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Hoof"],
                       "sheep_fleece", (0.70, 0.96), cloven=True)

    return {
        "name": "sheep",
        "kind": "sheep",
        "bones": bones,
        "sockets": [],
        "mesh": acc.finalize(ground_snap=True),
        "tack_slots": {},
        "hitch": None,
        "walk_speed": 1.05,
    }


def build_herding_dog() -> Dict:
    """Lean desert saluki/pariah herding hound (~0.64 m shoulder height, sandy-ochre coat, feathered ears & J-tail, woven sadu collar)."""
    bones = _small_quad_bones(
        pelvis_yz=(0.53, -0.32), spine_yz=(0.55, -0.05), chest_yz=(0.52, 0.22),
        neck1_yz=(0.59, 0.31), neck2_yz=(0.68, 0.39), head_yz=(0.74, 0.46), jaw_yz=(0.70, 0.51),
        ear_xyz=(0.054, 0.76, 0.43), tail_pts=[(0.54, -0.44), (0.37, -0.58), (0.33, -0.70)],
        front_x=0.078, front_joints_yz=[(0.46, 0.23), (0.24, 0.22), (0.055, 0.24)],
        back_x=0.084,  back_joints_yz=[(0.49, -0.31), (0.25, -0.38), (0.055, -0.34)],
    )
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2], dtype=np.float64) for b in bones}
    acc = SkinnedMeshBuilder(bnames)

    # Athletic deep-chested, tucked-loin sighthound body (shoulder apex = 0.52 + 0.12 = 0.64 m exact!)
    knots = [
        [0.0, 0.54, -0.44, 0.058, 0.068],
        [0.0, 0.55, -0.30, 0.095, 0.105],
        [0.0, 0.56, -0.10, 0.085, 0.092],  # Tucked sighthound abdominal waist!
        [0.0, 0.51,  0.18, 0.108, 0.135],  # Deep aerodynamic ribcage (y_top = 0.645 m!)
        [0.0, 0.60,  0.32, 0.072, 0.086],
        [0.0, 0.70,  0.41, 0.058, 0.068],
        [0.0, 0.75,  0.47, 0.056, 0.062],
        [0.0, 0.72,  0.57, 0.036, 0.042],
        [0.0, 0.70,  0.66, 0.022, 0.026],  # Long refined wedge snout!
    ]
    sp = catmull_rom(knots, 24)
    body_chain = ["Pelvis", "Spine", "Chest", "Neck1", "Neck2", "Head", "Head"]
    acc.add_tube(sp[:, :3], sp[:, 3:5], lambda s: chain_weights(s, body_chain),
                 "saluki_coat", sub_v=(0.04, 0.62), n_seg=14)

    # Dark wet canine nose leather + articulated lower jaw (`Jaw`)
    acc.add_ellipsoid([0.0, 0.708, 0.672], [0.018, 0.016, 0.018], "Head", "horn_pad_claw", sub_v=(0.55, 0.95), n_lat=6, n_lon=8)
    acc.add_tube([[0.0, 0.695, 0.49], [0.0, 0.678, 0.63]], [[0.026, 0.020], [0.016, 0.014]],
                 "Jaw", "saluki_coat", sub_v=(0.10, 0.58), n_seg=6)

    # Silky cream-feathered Saluki drop ears (`EarL`, `EarR`) + dark almond eyes
    for s, eb in ((1.0, "EarL"), (-1.0, "EarR")):
        acc.add_ellipsoid([s * 0.046, 0.745, 0.51], [0.010, 0.011, 0.014], "Head", "fauna_eyes_nose", sub_v=(0.04, 0.48), n_lat=6, n_lon=8)
        ep = jmap[eb]
        e_pts = catmull_rom([ep, ep + [s * 0.038, -0.065, -0.01], ep + [s * 0.032, -0.145, 0.005]], 8)
        acc.add_tube(e_pts, [[0.018, 0.010], [0.028, 0.011], [0.035, 0.012], [0.038, 0.012],
                             [0.036, 0.011], [0.030, 0.010], [0.020, 0.008], [0.008, 0.005]],
                     lambda u, b=eb: {"Head": max(0.0, 1.0 - u * 2.5), b: min(1.0, u * 2.5)},
                     "saluki_coat", sub_v=(0.66, 0.98), n_seg=8)

    # Graceful J-curved feathered sighthound tail (`Tail1`, `Tail2`, `Tail3`)!
    t_pts = catmull_rom([
        [0.0, 0.54, -0.44, 0.024, 0.026],
        [0.0, 0.40, -0.55, 0.020, 0.032],
        [0.0, 0.32, -0.66, 0.022, 0.042],
        [0.0, 0.35, -0.74, 0.018, 0.035],
        [0.0, 0.42, -0.77, 0.008, 0.014],
    ], 11)
    acc.add_tube(t_pts[:, :3], t_pts[:, 3:5], lambda u: chain_weights(u, ["Tail1", "Tail2", "Tail3"]),
                 "saluki_coat", sub_v=(0.62, 0.98), n_seg=8)

    for pre, tb in (("FrontL", "Chest"), ("FrontR", "Chest"), ("BackL", "Pelvis"), ("BackR", "Pelvis")):
        _add_3seg_limb(acc, [jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Hoof"]],
                       [(0.048, 0.062), (0.024, 0.028), (0.018, 0.021), (0.024, 0.030)],
                       tb, [f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Hoof"],
                       "saluki_coat", (0.12, 0.88), cloven=False, paw=True)

    # Crimson-and-black woven Sadu herding collar + brass leash ring!
    acc.add_harness_band(
        lambda a: [0.068 * math.sin(a), 0.64 + 0.078 * math.cos(a), 0.36 - 0.03 * math.cos(a)],
        width=0.030, thick=0.009, weight_fn={"Neck1": 0.6, "Neck2": 0.4}, tile="sadu_tapestry", sub_v=(0.10, 0.90), n_u=12,
    )
    acc.add_torus([0.0, 0.555, 0.39], [1.0, 0.0, 0.0], 0.016, 0.0045, {"Neck1": 0.6, "Neck2": 0.4}, "brass_iron_hdw", sub_v=(0.04, 0.48), n_maj=8, n_min=5)

    return {
        "name": "herding-dog",
        "kind": "dog",
        "bones": bones,
        "sockets": [],
        "mesh": acc.finalize(ground_snap=True),
        "tack_slots": {},
        "hitch": None,
        "walk_speed": 1.45,
    }


# ==============================================================================
# 6. #12 & #31: Upgraded Donkey Water & Salt Panniers (`donkey_Skeleton`)
# ==============================================================================

DONKEY_BONE_NAMES_24 = [
    "Pelvis", "Spine", "Chest", "Neck1", "Neck2", "Head", "EarL", "EarR",
    "Tail1", "Tail2", "Tail3",
    "FrontL_Upper", "FrontL_Lower", "FrontL_Hoof",
    "FrontR_Upper", "FrontR_Lower", "FrontR_Hoof",
    "BackL_Upper", "BackL_Lower", "BackL_Hoof",
    "BackR_Upper", "BackR_Lower", "BackR_Hoof",
    "Socket_LeadRope",
]


def _build_donkey_pack_frame(t: SkinnedMeshBuilder):
    """Shared woven straw/sadu saddle-pad + acacia cross-tree wooden pack-saddle for donkey (withers 1.08 m)."""
    S = 1.08 / 1.32
    L_sc = 0.83
    bw = 1.06
    w_sad = {"Spine": 0.68, "Chest": 0.32}

    zs = np.linspace(-0.40 * L_sc, 0.22 * L_sc, 9)
    us = np.linspace(-1.0, 1.0, 13)

    def donk_pad(z, u, sz):
        ang = u * 1.28
        pt = np.array([0.278 * S * bw * math.sin(ang), 1.03 * S + 0.268 * S * math.cos(ang), z])
        return pt, normalize([math.sin(ang), math.cos(ang), 0.0])

    t.add_drape_sheet(zs, us, donk_pad, 0.020, w_sad, "sadu_tapestry", sub_v=(0.04, 0.96))

    # Straw-stuffed burlap side pads + crossed wooden pack-saddle arches (fore & aft) + longitudinal rails
    for s in (-1.0, 1.0):
        t.add_box([s * 0.19, 1.03, -0.07], [0.065, 0.055, 0.24], rot_z(-s * 0.42),
                  w_sad, "sheepskin_cushion", sub_v=(0.54, 0.98), bevel=0.26)
        t.add_tube([[s * 0.22, 1.02, -0.32], [s * 0.22, 1.02, 0.18]],
                   [[0.018, 0.018], [0.018, 0.018]], w_sad, "hardwood_poles", sub_v=(0.04, 0.48), n_seg=6)
    for zc in (-0.26, 0.12):
        for s in (-1.0, 1.0):
            t.add_tube([[s * 0.25, 0.95, zc], [-s * 0.05, 1.20, zc]],
                       [[0.019, 0.016], [0.016, 0.014]], w_sad, "hardwood_poles", sub_v=(0.04, 0.48), n_seg=6)
    t.add_harness_band(
        lambda a: [0.278 * S * bw * math.sin(a), 1.02 * S + 0.272 * S * math.cos(a), -0.06],
        width=0.056, thick=0.014, weight_fn=w_sad, tile="leather_qirba", sub_v=(0.04, 0.48), n_u=14,
    )
    # Brass lead-ring right at donkey's jaw/muzzle halter (`Socket_LeadRope` = [0.0, 0.972, 0.963])
    t.add_torus([0.0, 0.972, 0.963], [1.0, 0.0, 0.0], 0.022, 0.0055, "Head", "brass_iron_hdw", sub_v=(0.04, 0.48), n_maj=8, n_min=5)


def build_donkey_water_panniers():
    """#12 `Slot_Tack_WaterPanniers`: wooden pack-saddle + twin plump tied qirba waterskins & rope-netted porous clay water jars."""
    t = SkinnedMeshBuilder(DONKEY_BONE_NAMES_24)
    _build_donkey_pack_frame(t)
    w_sad = {"Spine": 0.68, "Chest": 0.32}

    for s in (-1.0, 1.0):
        # Aft/main flank load: Porous buff-terracotta evaporative clay water jar (*zir*/*qulla*) in knotted rope netting!
        jx, jy, jz = s * 0.33, 0.78, -0.15
        jar_ax = normalize([s * 0.16, 1.0, 0.0])
        hs = [0.0, 0.03, 0.11, 0.22, 0.31, 0.36, 0.41]
        rs = [[0.035, 0.035], [0.095, 0.095], [0.145, 0.145], [0.138, 0.138], [0.065, 0.065], [0.055, 0.055], [0.072, 0.072]]
        j_base = np.array([jx, jy - 0.16, jz])
        t.add_tube([j_base + jar_ax * h for h in hs], rs, w_sad, "clay_jar_rope", sub_v=(0.02, 0.98), n_seg=12)
        # Wooden jar stopper bung + rope suspension sling from pack-saddle arch!
        t.add_tube([j_base + jar_ax * 0.40, j_base + jar_ax * 0.45], [[0.048, 0.048], [0.040, 0.040]],
                   w_sad, "hardwood_poles", sub_v=(0.54, 0.96), n_seg=8)
        for dz_r in (-0.09, 0.09):
            t.add_tube([[s * 0.18, 1.12, -0.15 + dz_r * 0.6], [jx + s * 0.08, jy + 0.02, jz + dz_r]],
                       [[0.010, 0.010], [0.010, 0.010]], w_sad, "rope_tassels", sub_v=(0.04, 0.48), n_seg=5)

        # Forward flank load: Plump tied greased goat-hide *qirba* waterskin!
        t.add_qirba_waterskin([s * 0.25, 1.06, 0.10], [s * 0.26, -0.92, 0.05], length=0.36, width=0.105, bone_w=w_sad)

    return t.finalize()


def build_donkey_salt_panniers():
    """#31 `Slot_Tack_SaltPanniers`: wooden pack-saddle + twin woven palm-leaf matting pannier baskets heaped with white crystalline Solta salt."""
    t = SkinnedMeshBuilder(DONKEY_BONE_NAMES_24)
    _build_donkey_pack_frame(t)
    w_sad = {"Spine": 0.68, "Chest": 0.32}

    for s in (-1.0, 1.0):
        bx, by, bz = s * 0.34, 0.86, -0.07
        R_b = rot_z(-s * 0.14)
        # Deep flared woven date-palm-leaf matting pannier basket
        t.add_open_basket([bx, by, bz], top_rx=0.145, top_rz=0.255, bot_rx=0.105, bot_rz=0.195,
                          height=0.31, wall_t=0.022, rot3=R_b, bone_w=w_sad, tile="palm_mat_basket", n_seg=12)
        # Plaited palm-cord rim & twin rope suspension loops up to wooden cross-trees!
        for z_h in (-0.16, 0.16):
            t.add_tube([[s * 0.16, 1.13, bz + z_h * 0.8], [bx + s * 0.06, by + 0.14, bz + z_h]],
                       [[0.011, 0.011], [0.011, 0.011]], w_sad, "rope_tassels", sub_v=(0.04, 0.48), n_seg=5)

        # Generous sparkling white crystalline Solta pan-salt mound + angular halite chunks crowning basket!
        mound_base = np.array([bx - s * 0.01, by + 0.07, bz])
        mound_ax = R_b @ np.array([0.0, 1.0, 0.0])
        t.add_tube(
            [mound_base, mound_base + mound_ax * 0.08, mound_base + mound_ax * 0.16, mound_base + mound_ax * 0.22],
            [[0.125, 0.225], [0.118, 0.210], [0.082, 0.145], [0.025, 0.045]],
            w_sad, "solta_salt_cryst", sub_v=(0.04, 0.96), n_seg=10,
        )
        for dx_c, dy_c, dz_c, rx_c, tilt in (
            ( 0.02, 0.16, -0.09, (0.055, 0.045, 0.058),  0.25),
            (-0.02, 0.18,  0.02, (0.060, 0.052, 0.062), -0.18),
            ( 0.01, 0.15,  0.11, (0.052, 0.044, 0.054),  0.32),
        ):
            cp = np.array([bx, by, bz]) + R_b @ np.array([dx_c, dy_c, dz_c])
            t.add_box(cp, rx_c, R_b @ rot_y(tilt) @ rot_x(tilt * 0.7),
                      w_sad, "solta_salt_cryst", sub_v=(0.04, 0.96), bevel=0.08)

    return t.finalize()


# ==============================================================================
# 7. Animation Clips (`walk`, `idle_graze`, `trot`, `idle`, `graze`, `couch`, `rise`, `couched_idle`)
# ==============================================================================

def _dromedary_couch_pose(u_couch: float, breath: float = 0.0, chew_phase: float = 0.0, look_phase: float = 0.0):
    """Exact two-stage anatomical camel kneel/couch kinematics parameterized by u_couch in [0, 1].
      u = 0.00: Standing rest (`min_y = 0.000 m`)
      u = 0.48: Kneeling on folded fore-knees (`Front_Carpus` on sand `y~0.06`, hindquarters still elevated `y~1.08`, torso pitched nose-down!)
      u = 1.00: Fully couched (`Pelvis y=0.51`, sternal pad & all 4 folded legs tucked cleanly on `y~0.01..0.07`!)
    """
    u = float(np.clip(u_couch, 0.0, 1.0))
    w_fore = float(smoothstep(0.00, 0.52, u))
    w_hind = float(smoothstep(0.42, 1.00, u))
    w_kneel_pitch = math.sin(math.pi * float(smoothstep(0.04, 0.96, u)))  # peaks mid-couch while kneeling on forelegs!

    # Pelvis vertical trajectory: drops slightly during fore-kneel (-0.28m), then folds down to -0.93m in stage 2!
    dy_pelvis = -0.26 * w_fore * (1.0 - w_hind) - 0.93 * w_hind + 0.004 * breath * w_hind
    dz_pelvis = 0.06 * w_fore * (1.0 - w_hind)

    R: Dict[str, np.ndarray] = {b[0]: np.eye(3) for b in DROM_BONES}
    pitch_torso = 0.34 * w_kneel_pitch
    R["Pelvis"] = rot_x(pitch_torso)
    R["Spine"]  = rot_x(0.03 * w_kneel_pitch - 0.008 * breath)
    R["Chest"]  = rot_x(0.02 * w_kneel_pitch + 0.010 * breath)

    # S-neck balances forward during kneel/rise, settles into regal upright couched carriage at u=1
    bal = w_kneel_pitch
    R["Neck1"] = rot_x(0.22 * bal - 0.06 * w_hind - 0.012 * breath) @ rot_y(0.06 * math.sin(look_phase) * w_hind)
    R["Neck2"] = rot_x(-0.10 * bal + 0.04 * w_hind)
    R["Neck3"] = rot_x(-0.24 * bal + 0.03 * w_hind)
    R["Head"]  = rot_x(-0.18 * bal + 0.02 * math.sin(chew_phase * 0.5)) @ rot_y(0.09 * math.sin(look_phase) * w_hind)

    # Rhythmic side-to-side + vertical cud-chewing mandible motion when couched!
    if w_hind > 0.85:
        R["Jaw"] = rot_x(0.065 * (0.5 + 0.5 * math.sin(chew_phase))) @ rot_y(0.085 * math.cos(chew_phase))
    R["EarL"]  = rot_z(0.10 * math.sin(look_phase * 2.0))
    R["EarR"]  = rot_z(-0.10 * math.cos(look_phase * 2.0))
    R["Tail1"] = rot_x(0.32 * w_hind) @ rot_z(0.08 * math.sin(look_phase))
    R["Tail2"] = rot_x(0.28 * w_hind)

    # Forelegs fold in Stage 1 (`w_fore`), cancelling torso pitch so folded cannons lie flat along ground!
    for pre in ("FrontL", "FrontR"):
        R[f"{pre}_Upper"]   = rot_x(0.62 * w_fore - pitch_torso * 0.95)
        R[f"{pre}_Forearm"] = rot_x(-2.12 * w_fore)
        R[f"{pre}_Carpus"]  = rot_x(2.96 * w_fore)
        R[f"{pre}_Foot"]    = rot_x(0.18 * w_fore)

    # Hindlegs flex moderately during Stage 1 to stay near ground, then Z-fold flat under belly in Stage 2 (`w_hind`)!
    w_h_pre = w_fore * (1.0 - w_hind)
    for pre in ("BackL", "BackR"):
        R[f"{pre}_Thigh"]  = rot_x(-0.34 * w_h_pre - 0.28 * w_hind - pitch_torso * 0.85)
        R[f"{pre}_Stifle"] = rot_x(0.68 * w_h_pre + 1.42 * w_hind)
        R[f"{pre}_Hock"]   = rot_x(-0.42 * w_h_pre - 2.58 * w_hind)
        R[f"{pre}_Foot"]   = rot_x(-0.12 * w_hind)

    return np.array([0.0, dy_pelvis, dz_pelvis], dtype=np.float64), R


def _make_dromedary_tracks(mode: str, dur: float, n_frames: int):
    times = np.linspace(0.0, dur, n_frames, dtype=np.float32)
    bnames = [b[0] for b in DROM_BONES]
    p_rest = np.array(DROM_BONES[0][2], dtype=np.float64)
    rots = {nm: [] for nm in bnames}
    ptr = []
    loop = mode not in ("couch", "rise")

    for idx, t in enumerate(times):
        u = float(t) / max(dur, 1e-6)
        u_loop = u % 1.0
        a1 = TAU * u_loop
        a2 = TAU * 2.0 * u_loop
        R = {nm: np.eye(3) for nm in bnames}
        d_pos = np.zeros(3, dtype=np.float64)

        if mode in ("walk", "trot"):
            # Authentic IPSILATERAL camel pacing gait: (FrontL + BackL) in phase 0.0, (FrontR + BackR) in phase 0.5!
            fast = (mode == "trot")
            amp_sw = 0.42 if fast else 0.30
            amp_kn = 0.52 if fast else 0.36
            d_pos[1] = (0.026 if fast else 0.014) * math.cos(a2)
            d_pos[0] = 0.016 * math.sin(a1)
            R["Pelvis"] = rot_z(0.032 * math.sin(a1)) @ rot_x(0.018 * math.cos(a2))
            R["Spine"]  = rot_z(-0.018 * math.sin(a1))
            R["Hump"]   = rot_z(0.045 * math.sin(a1 - 0.5))
            R["Chest"]  = rot_z(-0.028 * math.sin(a1))
            R["Neck1"]  = rot_x(0.055 * math.sin(a2))
            R["Neck2"]  = rot_x(0.035 * math.sin(a2 - 0.4))
            R["Neck3"]  = rot_x(-0.045 * math.sin(a2))
            R["Head"]   = rot_x(-0.040 * math.sin(a2))
            R["Tail1"]  = rot_z(0.14 * math.sin(a1)) @ rot_x(-0.08 if fast else 0.0)
            R["Tail2"]  = rot_z(0.18 * math.sin(a1 - 0.6))

            for side_pre, ph0 in ((("FrontL", "BackL"), 0.0), (("FrontR", "BackR"), 0.5)):
                ph = (u_loop + ph0) % 1.0
                sw = math.sin(TAU * ph)          # +1 swing forward (+Z -> rot_x < 0!), -1 push back
                lift = max(0.0, math.cos(TAU * ph))
                f_pre, b_pre = side_pre
                R[f"{f_pre}_Upper"]   = rot_x(-amp_sw * 0.65 * sw)
                R[f"{f_pre}_Forearm"] = rot_x(-amp_sw * 0.45 * sw + amp_kn * 0.45 * lift)
                R[f"{f_pre}_Carpus"]  = rot_x(amp_kn * 0.75 * lift)
                R[f"{f_pre}_Foot"]    = rot_x(amp_sw * 0.85 * sw - amp_kn * 0.90 * lift)

                R[f"{b_pre}_Thigh"]   = rot_x(-amp_sw * 0.75 * sw)
                R[f"{b_pre}_Stifle"]  = rot_x(amp_kn * 0.55 * lift - amp_sw * 0.25 * sw)
                R[f"{b_pre}_Hock"]    = rot_x(-amp_kn * 0.75 * lift)
                R[f"{b_pre}_Foot"]    = rot_x(amp_sw * 0.85 * sw + amp_kn * 0.20 * lift)

        elif mode == "idle":
            breath = math.sin(a1)
            d_pos[1] = 0.006 * breath
            R["Spine"] = rot_x(-0.008 * breath)
            R["Chest"] = rot_x(0.010 * breath)
            R["Neck1"] = rot_x(-0.018 * breath) @ rot_y(0.06 * math.sin(a1))
            R["Neck3"] = rot_y(0.05 * math.sin(a1))
            R["Head"]  = rot_y(0.08 * math.sin(a1)) @ rot_x(0.025 * math.cos(a2))
            R["Jaw"]   = rot_x(0.03 * max(0.0, math.sin(a2)))
            R["EarL"]  = rot_z(0.16 * math.sin(a2))
            R["EarR"]  = rot_z(-0.16 * math.cos(a2))
            R["Tail1"] = rot_z(0.14 * math.sin(a1))
            R["Tail2"] = rot_z(0.20 * math.sin(a1 - 0.6))

        elif mode in ("graze", "idle_graze"):
            gw = float(smoothstep(0.08, 0.28, u_loop) * (1.0 - smoothstep(0.72, 0.92, u_loop))) if mode == "graze" else \
                 float(smoothstep(0.15, 0.36, u_loop) * (1.0 - smoothstep(0.68, 0.88, u_loop)))
            breath = math.sin(a1)
            nib = gw * 0.065 * math.sin(TAU * 4.0 * u_loop)
            sweep = gw * 0.16 * math.sin(a2)
            d_pos[1] = 0.005 * breath - 0.03 * gw
            R["Chest"] = rot_x(0.08 * gw)
            # Deep sweeping S-neck browse down to low desert thorn-scrub!
            R["Neck1"] = rot_y(sweep * 0.55) @ rot_x(0.68 * gw - 0.015 * breath)
            R["Neck2"] = rot_y(sweep * 0.45) @ rot_x(0.56 * gw + nib * 0.4)
            R["Neck3"] = rot_x(0.42 * gw + nib * 0.5)
            R["Head"]  = rot_x(-0.12 * gw - nib * 0.8) @ rot_y(0.06 * math.sin(a1) * (1.0 - gw))
            R["Jaw"]   = rot_x(0.08 * gw * (0.5 + 0.5 * math.sin(TAU * 5.0 * u_loop)))
            R["EarL"]  = rot_z(0.14 * math.sin(a2))
            R["EarR"]  = rot_z(-0.14 * math.cos(a2))
            R["Tail1"] = rot_z(0.16 * math.sin(a1))
            R["Tail2"] = rot_z(0.22 * math.sin(a1 - 0.5))

        elif mode == "couch":
            d_pos, R = _dromedary_couch_pose(u, breath=0.0, chew_phase=0.0, look_phase=0.0)
        elif mode == "rise":
            d_pos, R = _dromedary_couch_pose(1.0 - u, breath=0.0, chew_phase=0.0, look_phase=0.0)
        elif mode == "couched_idle":
            # Exact zero-pop continuity at u=0 and u=1 with couch(u=1) and rise(u=0)!
            env = math.sin(math.pi * u_loop) ** 0.75
            d_pos, R = _dromedary_couch_pose(1.0, breath=math.sin(a1) * env, chew_phase=TAU * 4.0 * u_loop, look_phase=a1)

        ptr.append(p_rest + d_pos)
        for nm in bnames:
            q = mat_quat(R[nm])
            if rots[nm] and np.dot(rots[nm][-1], q) < 0:
                q = -q
            rots[nm].append(q)

    if loop:
        for nm in bnames:
            rots[nm][-1] = rots[nm][0].copy() if np.dot(rots[nm][-1], rots[nm][0]) >= 0 else -rots[nm][0].copy()
        ptr[-1] = ptr[0].copy()

    return "Pelvis", np.array(ptr, dtype=np.float32), {nm: np.array(v, dtype=np.float32) for nm, v in rots.items()}


def _make_small_herd_tracks(sp: Dict, mode: str, dur: float, n_frames: int):
    """Synthesize `walk`, `trot`, `idle`, `graze` (incl. dog scenting/foraging!), and `idle_graze` for goat, sheep, herding-dog."""
    times = np.linspace(0.0, dur, n_frames, dtype=np.float32)
    kind = sp["kind"]
    bnames = [b[0] for b in sp["bones"]]
    p_rest = np.array(sp["bones"][0][2], dtype=np.float64)
    rots = {nm: [] for nm in bnames}
    ptr = []

    for t in times:
        u = (float(t) / dur) % 1.0
        a1 = TAU * u
        a2 = TAU * 2.0 * u
        R = {nm: np.eye(3) for nm in bnames}
        d_pos = np.zeros(3, dtype=np.float64)

        if mode in ("walk", "trot"):
            is_trot = (mode == "trot")
            sw_amp = (0.44 if kind == "dog" else 0.36) if is_trot else (0.34 if kind == "dog" else 0.28)
            kn_amp = (0.50 if is_trot else 0.36)
            d_pos[1] = (0.020 if is_trot else 0.010) * math.cos(a2)
            R["Pelvis"] = rot_z(0.025 * math.sin(a1))
            R["Spine"]  = rot_x(-0.02 * math.cos(a2))
            R["Chest"]  = rot_z(-0.025 * math.sin(a1))
            R["Neck1"]  = rot_x(0.05 * math.sin(a2))
            R["Head"]   = rot_x(-0.04 * math.sin(a2))
            R["EarL"]   = rot_z(0.08 * math.sin(a2))
            R["EarR"]   = rot_z(-0.08 * math.sin(a2))
            if kind == "goat":
                R["Tail1"] = rot_z(0.18 * math.sin(a2))
                R["Tail2"] = rot_z(0.22 * math.cos(a2))
            elif kind == "sheep":
                # Plump Awassi fat-tail sway!
                R["Tail1"] = rot_z(0.16 * math.sin(a1)) @ rot_x(0.05 * math.cos(a2))
                R["Tail2"] = rot_z(0.20 * math.sin(a1 - 0.5))
            else:
                R["Tail1"] = rot_y(0.16 * math.sin(a1)) @ rot_x(0.12 if is_trot else 0.0)
                R["Tail2"] = rot_y(0.22 * math.sin(a1 - 0.6))
                R["Tail3"] = rot_y(0.24 * math.sin(a1 - 1.1))

            phases = (("FrontL", 0.0), ("BackR", 0.0), ("FrontR", 0.5), ("BackL", 0.5)) if is_trot else \
                     (("FrontL", 0.0), ("BackR", 0.25), ("FrontR", 0.5), ("BackL", 0.75))
            for pre, ph0 in phases:
                ph = (u + ph0) % 1.0
                sw = math.sin(TAU * ph)
                lift = max(0.0, math.cos(TAU * ph))
                R[f"{pre}_Upper"] = rot_x(-sw_amp * sw)
                R[f"{pre}_Lower"] = rot_x(kn_amp * lift)
                R[f"{pre}_Hoof"]  = rot_x(sw_amp * sw - kn_amp * lift)

        elif mode == "idle":
            breath = math.sin(a1)
            d_pos[1] = 0.004 * breath
            R["Spine"] = rot_x(-0.008 * breath)
            R["Neck1"] = rot_y(0.08 * math.sin(a1)) @ rot_x(-0.02 * breath)
            R["Head"]  = rot_y(0.12 * math.sin(a1)) @ rot_x(0.03 * math.cos(a2))
            R["Jaw"]   = rot_x(0.05 * (0.5 + 0.5 * math.sin(TAU * 3.0 * u)))
            R["EarL"]  = rot_z(0.14 * math.sin(a2))
            R["EarR"]  = rot_z(-0.14 * math.cos(a2))
            if kind == "dog":
                R["Tail1"] = rot_y(0.18 * math.sin(a2))
                R["Tail2"] = rot_y(0.24 * math.sin(a2 - 0.5))
                R["Tail3"] = rot_y(0.26 * math.sin(a2 - 1.0))
            else:
                R["Tail1"] = rot_z(0.14 * math.sin(a2))

        else:
            # `graze` or `idle_graze`: deep scrub grazing for goat/sheep; nose-down trail scenting/foraging for herding-dog!
            gw = float(smoothstep(0.08, 0.28, u) * (1.0 - smoothstep(0.72, 0.92, u))) if mode == "graze" else \
                 float(smoothstep(0.15, 0.36, u) * (1.0 - smoothstep(0.68, 0.88, u)))
            breath = math.sin(a1)
            sweep = gw * (0.24 if kind == "dog" else 0.14) * math.sin(a2)
            nib = gw * 0.06 * math.sin(TAU * 5.0 * u)
            d_pos[1] = 0.004 * breath - 0.02 * gw
            R["Chest"] = rot_x(0.10 * gw)
            R["Neck1"] = rot_y(sweep * 0.6) @ rot_x((0.62 if kind == "dog" else 0.68) * gw)
            R["Neck2"] = rot_y(sweep * 0.4) @ rot_x((0.46 if kind == "dog" else 0.52) * gw + nib)
            R["Head"]  = rot_x((-0.18 if kind == "dog" else -0.14) * gw - nib)
            R["Jaw"]   = rot_x(0.06 * gw * (0.5 + 0.5 * math.sin(TAU * 6.0 * u)))
            R["EarL"]  = rot_z(0.12 * math.sin(a2))
            R["EarR"]  = rot_z(-0.12 * math.cos(a2))
            if kind == "dog":
                # Eager wagging J-tail while nose-down scenting!
                R["Tail1"] = rot_y(0.26 * math.sin(TAU * 3.0 * u)) @ rot_x(-0.18 * gw)
                R["Tail2"] = rot_y(0.32 * math.sin(TAU * 3.0 * u - 0.5))
                R["Tail3"] = rot_y(0.34 * math.sin(TAU * 3.0 * u - 1.0))
            else:
                R["Tail1"] = rot_z(0.20 * math.sin(TAU * 3.0 * u))

        ptr.append(p_rest + d_pos)
        for nm in bnames:
            q = mat_quat(R[nm])
            if rots[nm] and np.dot(rots[nm][-1], q) < 0:
                q = -q
            rots[nm].append(q)

    for nm in bnames:
        rots[nm][-1] = rots[nm][0].copy() if np.dot(rots[nm][-1], rots[nm][0]) >= 0 else -rots[nm][0].copy()
    ptr[-1] = ptr[0].copy()
    return "Pelvis", np.array(ptr, dtype=np.float32), {nm: np.array(v, dtype=np.float32) for nm, v in rots.items()}


def _make_donkey_idle_or_graze(donor_j: Dict, donor_b: bytes, donkey_bone_nodes: Dict[str, int], mode: str, dur: float, n_frames: int):
    """Synthesize pure standing `idle` and dedicated `graze` for donkey by sampling & adapting its exact bind/idle_graze rig."""
    # Find donkey's idle_graze sampler data in donor GLB so leg IK & proportions stay 100% consistent!
    ig_anim = next(a for a in donor_j["animations"] if a["name"] == "idle_graze")
    ch_by_node = {}
    for ch in ig_anim["channels"]:
        ch_by_node[(ch["target"]["node"], ch["target"]["path"])] = ch["sampler"]

    pelvis_ni = donkey_bone_nodes["Pelvis"]
    p_times = read_accessor_raw(donor_j, donor_b, ig_anim["samplers"][ch_by_node[(pelvis_ni, "translation")]]["input"])
    p_vals = read_accessor_raw(donor_j, donor_b, ig_anim["samplers"][ch_by_node[(pelvis_ni, "translation")]]["output"])
    q_vals = {}
    for bnm, ni in donkey_bone_nodes.items():
        if (ni, "rotation") in ch_by_node:
            q_vals[bnm] = read_accessor_raw(donor_j, donor_b, ig_anim["samplers"][ch_by_node[(ni, "rotation")]]["output"])

    # Frame 0 of donor idle_graze is standing calm rest; Frame 36 (~1.80s) is full graze!
    times = np.linspace(0.0, dur, n_frames, dtype=np.float32)
    ptr = []
    rots = {bnm: [] for bnm in q_vals}

    for t in times:
        u = (float(t) / dur) % 1.0
        a1 = TAU * u
        a2 = TAU * 2.0 * u
        if mode == "idle":
            # Pure standing idle: gentle breathing, head look & ear/tail flicks (no deep graze dip)
            p0 = p_vals[0].astype(np.float64) + np.array([0.004 * math.sin(a1), 0.005 * math.sin(a1), 0.0])
            ptr.append(p0)
            for bnm in q_vals:
                R0 = quat_mat(q_vals[bnm][0])
                if bnm == "Neck1":
                    R0 = R0 @ rot_y(0.07 * math.sin(a1)) @ rot_x(-0.015 * math.sin(a1))
                elif bnm == "Head":
                    R0 = R0 @ rot_y(0.10 * math.sin(a1)) @ rot_x(0.03 * math.cos(a2))
                elif bnm == "EarL":
                    R0 = R0 @ rot_z(0.16 * math.sin(a2))
                elif bnm == "EarR":
                    R0 = R0 @ rot_z(-0.16 * math.cos(a2))
                elif bnm in ("Tail1", "Tail2", "Tail3"):
                    R0 = R0 @ rot_z(0.16 * math.sin(a1 - 0.4))
                q = mat_quat(R0)
                if rots[bnm] and np.dot(rots[bnm][-1], q) < 0:
                    q = -q
                rots[bnm].append(q)
        else:
            # Dedicated `graze`: smooth resample across donor's exact IK-solved `idle_graze` curve with sustained browse!
            t_src = float(u * p_times[-1])
            f_idx = float(np.interp(t_src, p_times, np.arange(len(p_times))))
            i0 = min(len(p_times) - 2, max(0, int(math.floor(f_idx))))
            al = f_idx - i0
            ptr.append((1.0 - al) * p_vals[i0] + al * p_vals[i0 + 1])
            for bnm in q_vals:
                qa, qb = q_vals[bnm][i0].astype(np.float64), q_vals[bnm][i0 + 1].astype(np.float64)
                if np.dot(qa, qb) < 0:
                    qb = -qb
                q = normalize((1.0 - al) * qa + al * qb)
                if rots[bnm] and np.dot(rots[bnm][-1], q) < 0:
                    q = -q
                rots[bnm].append(q)

    for bnm in rots:
        rots[bnm][-1] = rots[bnm][0].copy() if np.dot(rots[bnm][-1], rots[bnm][0]) >= 0 else -rots[bnm][0].copy()
    ptr[-1] = ptr[0].copy()
    return times, np.array(ptr, dtype=np.float32), {k: np.array(v, dtype=np.float32) for k, v in rots.items()}


# ==============================================================================
# 8. Deterministic LBS Verification & Binary GLB Merger
# ==============================================================================

def _verify_dromedary_kinematics(drom: Dict) -> None:
    """Verify mathematically via forward kinematics + LBS that dromedary standing, kneeling, and couched poses stay grounded."""
    bones = drom["bones"]
    bidx = {b[0]: i for i, b in enumerate(bones)}
    jpos = [np.array(b[2], dtype=np.float64) for b in bones]
    P, _, _, _, JT, WT_u8, _ = drom["mesh"]
    WT = WT_u8.astype(np.float64) / 255.0

    def eval_pose(d_root: np.ndarray, R_loc: Dict[str, np.ndarray]) -> Tuple[float, float]:
        Rw, Pw = {}, {}
        for i, (bn, pa, _) in enumerate(bones):
            rl = R_loc[bn]
            if pa is None:
                Rw[i] = rl
                Pw[i] = jpos[i] + d_root
            else:
                pi = bidx[pa]
                Rw[i] = Rw[pi] @ rl
                Pw[i] = Pw[pi] + Rw[pi] @ (jpos[i] - jpos[pi])
        V = np.zeros_like(P, dtype=np.float64)
        for s_i in range(4):
            ji = JT[:, s_i]
            wi = WT[:, s_i][:, None]
            for bi in np.unique(ji):
                m = ji == bi
                if np.any(m):
                    V[m] += wi[m] * ((P[m].astype(np.float64) - jpos[bi]) @ Rw[bi].T + Pw[bi])
        return float(V[:, 1].min()), float(V[:, 1].max())

    y0_min, y0_max = eval_pose(*_dromedary_couch_pose(0.0))
    yk_min, yk_max = eval_pose(*_dromedary_couch_pose(0.48))
    yc_min, yc_max = eval_pose(*_dromedary_couch_pose(1.0))
    print(f"  [LBS Audit] dromedary stand  (u=0.00): y = [{y0_min:+.4f} .. {y0_max:.3f}] m")
    print(f"  [LBS Audit] dromedary kneel  (u=0.48): y = [{yk_min:+.4f} .. {yk_max:.3f}] m (fore-knees down, rump up!)")
    print(f"  [LBS Audit] dromedary couched(u=1.00): y = [{yc_min:+.4f} .. {yc_max:.3f}] m (all 4 legs folded underneath!)")
    assert abs(y0_min) < 1e-4, f"dromedary bind pose not flush on y=0 ({y0_min})!"
    assert -0.05 <= yc_min <= 0.06 and yc_max < 1.48, f"dromedary couched bounds out of range: [{yc_min:.3f}, {yc_max:.3f}]!"


def build_and_merge() -> None:
    import sys
    tools_dir = str(Path(__file__).resolve().parent)
    if tools_dir not in sys.path:
        sys.path.insert(0, tools_dir)
    from build_ehighlands_fauna_rigged import (
        build_ehighlands_bundle,
        make_condor_tracks,
        make_llama_tracks,
        make_quadruped_highland_tracks,
        make_viscacha_tracks,
    )

    assert DONOR_GLB.is_file(), f"Missing canonical 7-species donor GLB: {DONOR_GLB}"
    donor_j, donor_b = read_glb_chunks(DONOR_GLB)

    print("=== Building Esper, Solta & Catch-Bowl Rigged Desert Fauna & Pack Tack ===")
    esp_alb, esp_nrm, esp_orm = build_esper_solta_atlas()

    dromedary = build_dromedary()
    _verify_dromedary_kinematics(dromedary)
    goat = build_desert_goat()
    sheep = build_desert_sheep()
    dog = build_herding_dog()
    new_species = [dromedary, goat, sheep, dog]

    donkey_water_tack = build_donkey_water_panniers()
    donkey_salt_tack = build_donkey_salt_panniers()

    eh_bundle = build_ehighlands_bundle()
    eh_alb, eh_nrm, eh_orm = eh_bundle["atlas_jpgs"]
    eh_species: List[Dict] = eh_bundle["species"]
    eh_by_name: Dict[str, Dict] = {sp["name"]: sp for sp in eh_species}
    donkey_qirba_tack: Dict[str, Tuple] = eh_bundle["donkey_qirba_tack"]

    g = GlbBuilder("godot/tools/build_esper_solta_fauna_rigged.py")

    # --- 1. Copy & re-compress donor's 3 PNG images -> JPEG Q92 + append Esper/Solta & Eastern Highlands PBR maps ---
    donor_jpgs = []
    for im_entry in donor_j["images"]:
        bv = donor_j["bufferViews"][im_entry["bufferView"]]
        off = int(bv.get("byteOffset", 0))
        raw_img = donor_b[off:off + int(bv["byteLength"])]
        if im_entry.get("mimeType") == "image/png":
            donor_jpgs.append(_reencode_png_blob_to_jpg(raw_img, 92))
        else:
            donor_jpgs.append(raw_img)

    g.j["images"] = [
        {"bufferView": g.view(donor_jpgs[0]), "mimeType": "image/jpeg", "name": "fauna_albedo"},
        {"bufferView": g.view(donor_jpgs[1]), "mimeType": "image/jpeg", "name": "fauna_normal"},
        {"bufferView": g.view(donor_jpgs[2]), "mimeType": "image/jpeg", "name": "fauna_orm"},
        {"bufferView": g.view(esp_alb),       "mimeType": "image/jpeg", "name": "esper_solta_albedo"},
        {"bufferView": g.view(esp_nrm),       "mimeType": "image/jpeg", "name": "esper_solta_normal"},
        {"bufferView": g.view(esp_orm),       "mimeType": "image/jpeg", "name": "esper_solta_orm"},
        {"bufferView": g.view(eh_alb),        "mimeType": "image/jpeg", "name": "ehighlands_albedo"},
        {"bufferView": g.view(eh_nrm),        "mimeType": "image/jpeg", "name": "ehighlands_normal"},
        {"bufferView": g.view(eh_orm),        "mimeType": "image/jpeg", "name": "ehighlands_orm"},
    ]
    g.j["samplers"] = [{"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497}]
    g.j["textures"] = [{"sampler": 0, "source": i} for i in range(9)]
    g.j["materials"] = [
        {
            "name": "FaunaDraftPBR",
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
            "name": "EsperSoltaFaunaPBR",
            "pbrMetallicRoughness": {
                "baseColorTexture": {"index": 3},
                "metallicRoughnessTexture": {"index": 5},
                "metallicFactor": 1.0,
                "roughnessFactor": 1.0,
            },
            "normalTexture": {"index": 4, "scale": 1.0},
            "occlusionTexture": {"index": 5},
            "doubleSided": False,
        },
        {
            "name": "EHighlandsFaunaPBR",
            "pbrMetallicRoughness": {
                "baseColorTexture": {"index": 6},
                "metallicRoughnessTexture": {"index": 8},
                "metallicFactor": 1.0,
                "roughnessFactor": 1.0,
            },
            "normalTexture": {"index": 7, "scale": 1.0},
            "occlusionTexture": {"index": 8},
            "doubleSided": False,
        },
    ]

    # --- 2. Copy 100% of donor nodes, meshes & skins cleanly into unified builder ---
    acc_remap: Dict[int, int] = {}

    def copy_donor_acc(old_ai: int, target_override: Optional[int] = None) -> int:
        if old_ai in acc_remap:
            return acc_remap[old_ai]
        a_old = donor_j["accessors"][old_ai]
        bv_old = donor_j["bufferViews"][a_old["bufferView"]]
        arr = read_accessor_raw(donor_j, donor_b, old_ai)
        tgt = target_override if target_override is not None else bv_old.get("target")
        new_ai = g.acc(
            arr, a_old["type"], target=tgt,
            normalized=bool(a_old.get("normalized", False)),
            minmax=("min" in a_old and "max" in a_old),
        )
        acc_remap[old_ai] = new_ai
        return new_ai

    nodes: List[Dict] = json.loads(json.dumps(donor_j["nodes"]))
    root_indices: List[int] = list(donor_j["scenes"][0]["nodes"])
    meshes: List[Dict] = []
    for m_old in donor_j["meshes"]:
        prims_new = []
        for pr in m_old["primitives"]:
            attrs_new = {k: copy_donor_acc(v, 34962) for k, v in pr["attributes"].items()}
            prims_new.append({
                "attributes": attrs_new,
                "indices": copy_donor_acc(pr["indices"], 34963),
                "material": int(pr.get("material", 0)),
            })
        meshes.append({"name": m_old["name"], "primitives": prims_new})

    skins: List[Dict] = []
    for sk_old in donor_j["skins"]:
        skins.append({
            "name": sk_old["name"],
            "joints": list(sk_old["joints"]),
            "skeleton": sk_old["skeleton"],
            "inverseBindMatrices": copy_donor_acc(sk_old["inverseBindMatrices"]),
        })

    def emit_skinned_mesh(mname: str, mtuple, mat_idx: int) -> int:
        P, N, T, UV, JT, WT, TRI = mtuple
        idx_dt = np.uint16 if len(P) < 65536 else np.uint32
        midx = len(meshes)
        meshes.append({
            "name": mname,
            "primitives": [{
                "attributes": {
                    "POSITION":   g.acc(P, "VEC3", 34962, minmax=True),
                    "NORMAL":     g.acc(N, "VEC3", 34962),
                    "TANGENT":    g.acc(T, "VEC4", 34962),
                    "TEXCOORD_0": g.acc(UV, "VEC2", 34962),
                    "JOINTS_0":   g.acc(JT, "VEC4", 34962),
                    "WEIGHTS_0":  g.acc(WT, "VEC4", 34962, normalized=True),
                },
                "indices": g.acc(TRI.reshape(-1).astype(idx_dt), "SCALAR", 34963),
                "material": mat_idx,
            }],
        })
        return midx

    # --- 3. Upgrade `donkey` (`donkey_Skeleton`) in-place (#12, #31 & Stage B3 #35 QirbaFull/QirbaEmpty) ---
    donkey_root_idx = next(ri for ri in root_indices if nodes[ri]["name"] == "donkey")
    donkey_skin_idx = next(i for i, sk in enumerate(skins) if sk["name"] == "donkey_Skeleton")
    donkey_joints = skins[donkey_skin_idx]["joints"]
    donkey_bone_nodes = {nodes[ni]["name"]: ni for ni in donkey_joints}
    donkey_head_ni = donkey_bone_nodes["Head"]

    # Append joint #23 `Socket_LeadRope` + joint #24 `Socket_Halter` under donkey's `Head` so Godot imports BoneAttachment3D nodes!
    # Donkey Head world bind = [0.0, 1.210909, 0.697200]
    donk_sock_joint_ni = len(nodes)
    nodes.append({
        "name": "Socket_LeadRope",
        "translation": [0.0, -0.2389, 0.2658],
        "rotation": [0.0, 0.0, 0.0, 1.0],
        "children": [donk_sock_joint_ni + 1],
    })
    nodes.append({
        "name": "LeadRopeHook_donkey",
        "translation": [0.0, 0.0, 0.0],
        "extras": {"socket_anchor": "Socket_LeadRope", "species": "donkey"},
    })
    nodes[donkey_head_ni].setdefault("children", []).append(donk_sock_joint_ni)
    donkey_joints.append(donk_sock_joint_ni)

    donk_halt_joint_ni = len(nodes)
    nodes.append({
        "name": "Socket_Halter",
        "translation": [0.0, -0.1849, 0.2248],
        "rotation": [0.0, 0.0, 0.0, 1.0],
        "children": [donk_halt_joint_ni + 1],
    })
    nodes.append({
        "name": "Socket_Halter_donkey_Anchor",
        "translation": [0.0, 0.0, 0.0],
        "extras": {"socket_anchor": "Socket_Halter", "species": "donkey"},
    })
    nodes[donkey_head_ni].setdefault("children", []).append(donk_halt_joint_ni)
    donkey_joints.append(donk_halt_joint_ni)

    # Extend donkey_Skeleton inverseBindMatrices from 23 -> 25 joints
    old_donk_ibm = read_accessor_raw(donor_j, donor_b, donor_j["skins"][donkey_skin_idx]["inverseBindMatrices"]).reshape(-1, 4, 4)
    sock_ibm = np.eye(4, dtype=np.float32)
    sock_ibm[:3, 3] = np.array([0.0, -0.972, -0.963], dtype=np.float32)
    halt_ibm = np.eye(4, dtype=np.float32)
    halt_ibm[:3, 3] = np.array([0.0, -1.026, -0.922], dtype=np.float32)
    new_donk_ibm = np.concatenate([old_donk_ibm, sock_ibm.T[None, :, :], halt_ibm.T[None, :, :]], axis=0)
    skins[donkey_skin_idx]["inverseBindMatrices"] = g.acc(new_donk_ibm.reshape(-1, 16), "MAT4")

    for tname, ttuple, midx_mat in (
        ("Slot_Tack_WaterPanniers", donkey_water_tack, 1),
        ("Slot_Tack_SaltPanniers",  donkey_salt_tack,  1),
        ("Slot_Tack_QirbaFull",     donkey_qirba_tack["Slot_Tack_QirbaFull"],  2),
        ("Slot_Tack_QirbaEmpty",    donkey_qirba_tack["Slot_Tack_QirbaEmpty"], 2),
    ):
        tm_idx = emit_skinned_mesh(tname, ttuple, midx_mat)
        tn_idx = len(nodes)
        nodes.append({
            "name": tname,
            "mesh": tm_idx,
            "skin": donkey_skin_idx,
            "extras": {"tack_slot": True, "species": "donkey"},
        })
        nodes[donkey_root_idx]["children"].append(tn_idx)
    print(
        f"  donkey (upgraded)  | +Socket_LeadRope, +Socket_Halter | "
        f"+WaterPanniers({len(donkey_water_tack[6])}t), +SaltPanniers({len(donkey_salt_tack[6])}t), "
        f"+QirbaFull({len(donkey_qirba_tack['Slot_Tack_QirbaFull'][6])}t), +QirbaEmpty({len(donkey_qirba_tack['Slot_Tack_QirbaEmpty'][6])}t)"
    )

    # --- 4. Emit Esper/Solta Desert Species (mat=1) + Eastern Highlands & Pastoral Species (mat=2) ---
    new_bone_node_map: Dict[Tuple[str, str], int] = {}

    all_added_batches = [
        (sp, 1, {"esper_solta_fauna": True}) for sp in new_species
    ] + [
        (sp, 2, {"ehighlands_fauna": True}) for sp in eh_species
    ]

    for sp, sp_mat_idx, base_extras in all_added_batches:
        sname = sp["name"]
        bones = sp["bones"]
        bidx = {b[0]: i for i, b in enumerate(bones)}
        jpos = [np.array(b[2], dtype=np.float64) for b in bones]

        r_idx = len(nodes)
        root_indices.append(r_idx)
        r_extras: Dict = dict(base_extras)
        if sname == "dromedary":
            r_extras["aliases"] = ["dromedary-camel"]
        elif sp.get("aliases"):
            r_extras["aliases"] = list(sp["aliases"])
        nodes.append({"name": sname, "translation": [0.0, 0.0, 0.0], "children": [], "extras": r_extras})

        j_nodes: List[int] = []
        for i, (bname, pa_nm, _) in enumerate(bones):
            rel = jpos[i] if pa_nm is None else (jpos[i] - jpos[bidx[pa_nm]])
            ni = len(nodes)
            j_nodes.append(ni)
            new_bone_node_map[(sname, bname)] = ni
            nodes.append({
                "name": bname,
                "translation": [round(float(x), 6) for x in rel],
                "rotation": [0.0, 0.0, 0.0, 1.0],
            })
        for i, (bname, pa_nm, _) in enumerate(bones):
            if pa_nm is None:
                nodes[r_idx]["children"].append(j_nodes[i])
            else:
                nodes[j_nodes[bidx[pa_nm]]].setdefault("children", []).append(j_nodes[i])

        # Attach child marker under every `Socket_*` joint so Godot synthesizes `Skeleton3D/Socket_*` [BoneAttachment3D]!
        for sock_nm in sp.get("sockets", []):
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
        sk_idx = len(skins)
        skins.append({
            "name": f"{sname}_Skeleton",
            "joints": j_nodes,
            "skeleton": j_nodes[0],
            "inverseBindMatrices": g.acc(ibm.reshape(-1, 16), "MAT4"),
        })

        m_idx = emit_skinned_mesh(f"{sname}_Mesh", sp["mesh"], sp_mat_idx)
        mn_idx = len(nodes)
        nodes.append({"name": f"{sname}_Mesh", "mesh": m_idx, "skin": sk_idx})
        nodes[r_idx]["children"].append(mn_idx)

        tack_notes = []
        for tname, ttuple in sp["tack_slots"].items():
            tm_idx = emit_skinned_mesh(tname, ttuple, sp_mat_idx)
            tn_idx = len(nodes)
            nodes.append({
                "name": tname,
                "mesh": tm_idx,
                "skin": sk_idx,
                "extras": {"tack_slot": True, "species": sname},
            })
            nodes[r_idx]["children"].append(tn_idx)
            tack_notes.append(f"{tname}({len(ttuple[6])}t)")

        if sp["hitch"] is not None:
            hi = len(nodes)
            nodes.append({"name": "HitchSocket", "translation": sp["hitch"], "extras": {"hitch_socket": True, "species": sname}})
            nodes[r_idx]["children"].append(hi)

        P = sp["mesh"][0]
        bmin, bmax = P.min(axis=0), P.max(axis=0)
        assert abs(float(bmin[1])) < 1e-4, f"{sname} not flush on y=0 ({bmin[1]})!"
        t_str = f" | tack: {', '.join(tack_notes)}" if tack_notes else ""
        print(
            f"  {sname:<18} | {len(sp['mesh'][6]):4d} tris | "
            f"W={bmax[0]-bmin[0]:4.2f}m | H={bmax[1]:4.2f}m | L={bmax[2]-bmin[2]:4.2f}m | min_y={bmin[1]:+.4f}m{t_str}"
        )

    # --- 5. Merge All Existing & New Highland Animations ---
    animations: List[Dict] = []

    def append_species_channels(samplers: List[Dict], channels: List[Dict], t_acc: int, sname: str,
                                root_bn: str, ptr_arr: np.ndarray, rots_d: Dict[str, np.ndarray],
                                custom_map: Optional[Dict[str, int]] = None):
        p_acc = g.acc(ptr_arr, "VEC3", minmax=True)
        samplers.append({"input": t_acc, "output": p_acc, "interpolation": "LINEAR"})
        r_ni = custom_map[root_bn] if custom_map is not None else new_bone_node_map[(sname, root_bn)]
        channels.append({"sampler": len(samplers) - 1, "target": {"node": r_ni, "path": "translation"}})
        for bnm, q_arr in rots_d.items():
            q_acc = g.acc(q_arr, "VEC4")
            samplers.append({"input": t_acc, "output": q_acc, "interpolation": "LINEAR"})
            b_ni = custom_map[bnm] if custom_map is not None else new_bone_node_map[(sname, bnm)]
            channels.append({"sampler": len(samplers) - 1, "target": {"node": b_ni, "path": "rotation"}})

    eh_quads = [eh_by_name["vicuna"], eh_by_name["hill_pony"], eh_by_name["mule_rigged"], eh_by_name["herding_dog"]]
    viscacha_sp = eh_by_name["viscacha"]
    condor_sp = eh_by_name["condor"]
    llama_sp = eh_by_name["llama"]

    # 5A. Copy 100% of donor animations (`walk` 1.10s, `idle_graze` 4.00s, `trot` 0.72s) + append Desert & Highland quadrupeds!
    for a_old in donor_j["animations"]:
        aname = a_old["name"]
        samplers = []
        for s_old in a_old["samplers"]:
            samplers.append({
                "input": copy_donor_acc(s_old["input"]),
                "output": copy_donor_acc(s_old["output"]),
                "interpolation": s_old.get("interpolation", "LINEAR"),
            })
        channels = json.loads(json.dumps(a_old["channels"]))
        ext = json.loads(json.dumps(a_old.get("extras", {"loop": True})))

        t_donor = read_accessor_raw(donor_j, donor_b, a_old["samplers"][0]["input"])
        dur = float(t_donor[-1])
        n_fr = 25 if aname == "walk" else (41 if aname == "idle_graze" else 19)
        t_new = np.linspace(0.0, dur, n_fr, dtype=np.float32)
        t_acc = g.acc(t_new, "SCALAR", minmax=True)

        r_bn, d_ptr, d_rots = _make_dromedary_tracks(aname, dur, n_fr)
        append_species_channels(samplers, channels, t_acc, "dromedary", r_bn, d_ptr, d_rots)
        for sp in (goat, sheep, dog):
            r_bn_s, s_ptr, s_rots = _make_small_herd_tracks(sp, aname, dur, n_fr)
            append_species_channels(samplers, channels, t_acc, sp["name"], r_bn_s, s_ptr, s_rots)
            if aname == "walk" and "species_speed_mps" in ext:
                ext["species_speed_mps"][sp["name"]] = sp["walk_speed"]
        if aname == "walk" and "species_speed_mps" in ext:
            ext["species_speed_mps"]["dromedary"] = dromedary["walk_speed"]

        # Append llama + vicuna + hill_pony + mule_rigged + herding_dog (+ viscacha in walk/idle_graze)
        r_ll, ll_ptr, ll_rots = make_llama_tracks(aname, dur, n_fr)
        append_species_channels(samplers, channels, t_acc, "llama", r_ll, ll_ptr, ll_rots)
        if aname == "walk" and "species_speed_mps" in ext:
            ext["species_speed_mps"]["llama"] = llama_sp["walk_speed"]
        for sp in eh_quads:
            rq, qp, qr = make_quadruped_highland_tracks(sp, aname, dur, n_fr)
            append_species_channels(samplers, channels, t_acc, sp["name"], rq, qp, qr)
            if aname == "walk" and "species_speed_mps" in ext:
                ext["species_speed_mps"][sp["name"]] = sp["walk_speed"]
        if aname in ("walk", "idle_graze"):
            rv, vp, vr = make_viscacha_tracks(aname, dur, n_fr)
            append_species_channels(samplers, channels, t_acc, "viscacha", rv, vp, vr)
            if aname == "walk" and "species_speed_mps" in ext:
                ext["species_speed_mps"]["viscacha"] = viscacha_sp["walk_speed"]

        animations.append({"name": aname, "samplers": samplers, "channels": channels, "extras": ext})

    # 5B. Dedicated `idle` (2.80s, loop=True) and `graze` (3.40s, loop=True)
    for aname, dur, n_fr in (("idle", 2.80, 29), ("graze", 3.40, 35)):
        samplers, channels = [], []
        t_arr, dk_ptr, dk_rots = _make_donkey_idle_or_graze(donor_j, donor_b, donkey_bone_nodes, aname, dur, n_fr)
        t_acc = g.acc(t_arr, "SCALAR", minmax=True)
        append_species_channels(samplers, channels, t_acc, "donkey", "Pelvis", dk_ptr, dk_rots, custom_map=donkey_bone_nodes)

        r_bn, d_ptr, d_rots = _make_dromedary_tracks(aname, dur, n_fr)
        append_species_channels(samplers, channels, t_acc, "dromedary", r_bn, d_ptr, d_rots)
        for sp in (goat, sheep, dog):
            r_bn_s, s_ptr, s_rots = _make_small_herd_tracks(sp, aname, dur, n_fr)
            append_species_channels(samplers, channels, t_acc, sp["name"], r_bn_s, s_ptr, s_rots)

        r_ll, ll_ptr, ll_rots = make_llama_tracks(aname, dur, n_fr)
        append_species_channels(samplers, channels, t_acc, "llama", r_ll, ll_ptr, ll_rots)
        for sp in eh_quads:
            rq, qp, qr = make_quadruped_highland_tracks(sp, aname, dur, n_fr)
            append_species_channels(samplers, channels, t_acc, sp["name"], rq, qp, qr)
        if aname == "idle":
            rc, cp, cr = make_condor_tracks("perch_idle", dur, n_fr)
            append_species_channels(samplers, channels, t_acc, "condor", rc, cp, cr)
            rv, vp, vr = make_viscacha_tracks("idle", dur, n_fr)
            append_species_channels(samplers, channels, t_acc, "viscacha", rv, vp, vr)
        animations.append({"name": aname, "samplers": samplers, "channels": channels, "extras": {"loop": True, "speed_mps": 0.0}})

    # 5C. Camelid Couching Clips (`couch`, `rise`, `couched_idle`) for `dromedary` & `llama`!
    for aname, dur, n_fr, is_loop in (
        ("couch",        2.20, 33, False),
        ("rise",         2.20, 33, False),
        ("couched_idle", 3.20, 33, True),
    ):
        t_arr = np.linspace(0.0, dur, n_fr, dtype=np.float32)
        t_acc = g.acc(t_arr, "SCALAR", minmax=True)
        samplers, channels = [], []
        r_bn, d_ptr, d_rots = _make_dromedary_tracks(aname, dur, n_fr)
        append_species_channels(samplers, channels, t_acc, "dromedary", r_bn, d_ptr, d_rots)
        r_ll, ll_ptr, ll_rots = make_llama_tracks(aname, dur, n_fr)
        append_species_channels(samplers, channels, t_acc, "llama", r_ll, ll_ptr, ll_rots)
        animations.append({"name": aname, "samplers": samplers, "channels": channels, "extras": {"loop": is_loop, "speed_mps": 0.0}})

    # 5D. Highland Camelid `alert` (`llama`, `vicuna`)
    t_al = np.linspace(0.0, 2.40, 25, dtype=np.float32)
    t_al_acc = g.acc(t_al, "SCALAR", minmax=True)
    samp_al, chan_al = [], []
    r_ll, ll_ptr, ll_rots = make_llama_tracks("alert", 2.40, 25)
    append_species_channels(samp_al, chan_al, t_al_acc, "llama", r_ll, ll_ptr, ll_rots)
    rq_v, qp_v, qr_v = make_quadruped_highland_tracks(eh_by_name["vicuna"], "alert", 2.40, 25)
    append_species_channels(samp_al, chan_al, t_al_acc, "vicuna", rq_v, qp_v, qr_v)
    animations.append({"name": "alert", "samplers": samp_al, "channels": chan_al, "extras": {"loop": True, "speed_mps": 0.0}})

    # 5E. Bounding `run` (`vicuna`, `hill_pony`, `mule_rigged`, `herding_dog`, `herding-dog`)
    t_run = np.linspace(0.0, 0.56, 17, dtype=np.float32)
    t_run_acc = g.acc(t_run, "SCALAR", minmax=True)
    samp_run, chan_run = [], []
    for sp in (eh_by_name["vicuna"], eh_by_name["hill_pony"], eh_by_name["mule_rigged"], eh_by_name["herding_dog"], dog):
        rq, qp, qr = make_quadruped_highland_tracks(sp, "run", 0.56, 17)
        append_species_channels(samp_run, chan_run, t_run_acc, sp["name"], rq, qp, qr)
    animations.append({"name": "run", "samplers": samp_run, "channels": chan_run, "extras": {"loop": True, "speed_mps": 4.2}})

    # 5F. Pastoral Dog `bark_herd` (`herding_dog`, `herding-dog`)
    t_bh = np.linspace(0.0, 1.80, 25, dtype=np.float32)
    t_bh_acc = g.acc(t_bh, "SCALAR", minmax=True)
    samp_bh, chan_bh = [], []
    for sp in (eh_by_name["herding_dog"], dog):
        rq, qp, qr = make_quadruped_highland_tracks(sp, "bark_herd", 1.80, 25)
        append_species_channels(samp_bh, chan_bh, t_bh_acc, sp["name"], rq, qp, qr)
    animations.append({"name": "bark_herd", "samplers": samp_bh, "channels": chan_bh, "extras": {"loop": True, "speed_mps": 0.0}})

    # 5G. Highland Condor Flight & Perch Clips (`soar_glide`, `flap`, `perch_idle`, `fly`)
    for aname, dur, n_fr, spd in (
        ("soar_glide", 3.60, 33, 6.5),
        ("flap",       1.50, 25, 5.5),
        ("perch_idle", 3.20, 29, 0.0),
        ("fly",        3.60, 33, 6.5),
    ):
        t_c = np.linspace(0.0, dur, n_fr, dtype=np.float32)
        t_c_acc = g.acc(t_c, "SCALAR", minmax=True)
        sc, cc = [], []
        rc, cp, cr = make_condor_tracks(aname, dur, n_fr)
        append_species_channels(sc, cc, t_c_acc, "condor", rc, cp, cr)
        animations.append({"name": aname, "samplers": sc, "channels": cc, "extras": {"loop": True, "speed_mps": spd}})

    # 5H. Megabreccia Viscacha Clips (`hop`, `forage`)
    for aname, dur, n_fr, spd in (
        ("hop",    0.84, 19, 1.8),
        ("forage", 3.00, 29, 0.0),
    ):
        t_v = np.linspace(0.0, dur, n_fr, dtype=np.float32)
        t_v_acc = g.acc(t_v, "SCALAR", minmax=True)
        sv, cv = [], []
        rv, vp, vr = make_viscacha_tracks(aname, dur, n_fr)
        append_species_channels(sv, cv, t_v_acc, "viscacha", rv, vp, vr)
        animations.append({"name": aname, "samplers": sv, "channels": cv, "extras": {"loop": True, "speed_mps": spd}})

    g.j["nodes"] = nodes
    g.j["meshes"] = meshes
    g.j["skins"] = skins
    g.j["animations"] = animations
    g.j["scenes"] = [{"name": "FaunaRigged", "nodes": root_indices}]
    g.j["scene"] = 0

    # Self-audit: 0 untextured primitives, 100% VEC4 TANGENTs
    for m in g.j["meshes"]:
        for pr in m["primitives"]:
            assert "TEXCOORD_0" in pr["attributes"] and "TANGENT" in pr["attributes"], f"Missing UV/TANGENT on {m['name']}!"
            mat = g.j["materials"][pr["material"]]
            assert "baseColorTexture" in mat["pbrMetallicRoughness"] and "normalTexture" in mat, f"Untextured {m['name']}!"

    glb_bytes = g.to_bytes()
    mib = len(glb_bytes) / (1024.0 * 1024.0)
    OUT_GLB.parent.mkdir(parents=True, exist_ok=True)
    OUT_GLB.write_bytes(glb_bytes)
    print(
        f"[OK] Wrote {OUT_GLB.relative_to(REPO_ROOT).as_posix()} "
        f"({mib:.2f} MiB, {len(root_indices)} species roots, {len(skins)} skins, {len(meshes)} meshes, {len(animations)} clips)."
    )


if __name__ == "__main__":
    build_and_merge()
