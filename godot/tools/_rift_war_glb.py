#!/usr/bin/env python3
"""Shared kit for the Rift war's fauna tack and carts (`build_rift_war_fauna_tack.py`, `build_rift_war_carts.py`).

- GLB read / accessor decode, and an idempotent patcher that drops named nodes (and their meshes and materials) from a
  rigged pack and appends new skinned meshes, repacking only what is still referenced.
- A rig evaluator (node TRS, animation sampling, linear-blend skinning) so a tack mesh can be audited against the
  animal's own clips in Python before Godot sees it.
- A body caster: rays against the animal's bind-pose mesh return the surface point, its normal and the hit triangle's
  barycentric blend of joints and weights. Tack built on those hits carries the body's own skinning, so it moves with
  the skin through every clip.
- Library materials: one glTF material per `core/materials/library` (or `patterns/`) set, its albedo tinted, its
  roughness and metal packed into an ORM image, UVs in metres over the set's real-world `scale`.
"""
from __future__ import annotations

import io
import json
import os
import math
import struct
from pathlib import Path
from typing import Dict, List, Optional, Sequence, Tuple

import numpy as np
from PIL import Image

REPO_ROOT = Path(__file__).resolve().parents[2]
MAT_ROOT = REPO_ROOT / "core" / "materials"

CT_DTYPE = {5120: np.int8, 5121: np.uint8, 5122: np.int16, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}
TYPE_NC = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}
TAU = 2.0 * math.pi


# ==============================================================================
# GLB I/O
# ==============================================================================

def read_glb(path: Path) -> Tuple[dict, bytes]:
    b = path.read_bytes()
    magic, ver, _ = struct.unpack_from("<III", b, 0)
    assert magic == 0x46546C67 and ver == 2, f"{path} is not a glTF 2 binary (LFS pointer?)"
    jl = struct.unpack_from("<I", b, 12)[0]
    j = json.loads(b[20:20 + jl])
    off = 20 + jl
    bl = struct.unpack_from("<I", b, off)[0]
    return j, b[off + 8: off + 8 + bl]


def accessor(j: dict, bb: bytes, ai: int) -> np.ndarray:
    a = j["accessors"][ai]
    bv = j["bufferViews"][a["bufferView"]]
    dt = np.dtype(CT_DTYPE[a["componentType"]])
    nc = TYPE_NC[a["type"]]
    o = bv.get("byteOffset", 0) + a.get("byteOffset", 0)
    st = bv.get("byteStride", dt.itemsize * nc)
    if st == dt.itemsize * nc:
        arr = np.frombuffer(bb, dt, a["count"] * nc, o).reshape(a["count"], nc)
    else:
        arr = np.stack([np.frombuffer(bb, dt, nc, o + k * st) for k in range(a["count"])])
    arr = arr.copy()
    if a.get("normalized") and dt.kind in "ui":
        arr = arr.astype(np.float32) / float(np.iinfo(dt).max)
    return arr


def write_glb(path: Path, j: dict, blob: bytes) -> int:
    blob = blob + b"\x00" * ((-len(blob)) % 4)
    j["buffers"] = [{"byteLength": len(blob)}]
    jb = json.dumps(j, separators=(",", ":"), allow_nan=False).encode("utf-8")
    jb += b" " * ((-len(jb)) % 4)
    total = 12 + 8 + len(jb) + 8 + len(blob)
    # written beside the pack and renamed over it, so a scene loading the pack meanwhile never reads half a file
    tmp = path.with_name(path.name + ".tmp")
    tmp.write_bytes(struct.pack("<III", 0x46546C67, 2, total) + struct.pack("<II", len(jb), 0x4E4F534A) + jb
                    + struct.pack("<II", len(blob), 0x004E4942) + blob)
    os.replace(tmp, path)
    return total


class GlbWriter:
    """Accumulates bufferViews and accessors into one binary chunk."""

    def __init__(self) -> None:
        self.views: List[dict] = []
        self.accs: List[dict] = []
        self.chunks: List[bytes] = []
        self.off = 0

    def view(self, raw: bytes, target: Optional[int] = None, stride: Optional[int] = None) -> int:
        pad = (-self.off) % 4
        if pad:
            self.chunks.append(b"\x00" * pad)
            self.off += pad
        e = {"buffer": 0, "byteOffset": self.off, "byteLength": len(raw)}
        if target is not None:
            e["target"] = int(target)
        if stride is not None:
            e["byteStride"] = int(stride)
        self.views.append(e)
        self.chunks.append(raw)
        self.off += len(raw)
        return len(self.views) - 1

    def acc(self, arr: np.ndarray, kind: str, target: Optional[int] = None, normalized: bool = False,
            minmax: bool = False) -> int:
        ac = np.ascontiguousarray(arr)
        ct = {np.dtype(np.float32): 5126, np.dtype(np.uint8): 5121, np.dtype(np.uint16): 5123,
              np.dtype(np.uint32): 5125}[ac.dtype]
        e = {"bufferView": self.view(ac.tobytes(), target), "componentType": ct, "count": int(len(ac)), "type": kind}
        if normalized:
            e["normalized"] = True
        if minmax and len(ac):
            fl = ac.reshape(len(ac), -1)
            e["min"] = [float(x) for x in fl.min(axis=0)]
            e["max"] = [float(x) for x in fl.max(axis=0)]
        self.accs.append(e)
        return len(self.accs) - 1

    def blob(self) -> bytes:
        return b"".join(self.chunks)


# ==============================================================================
# LIBRARY MATERIALS
# ==============================================================================

def _srgb_to_lin(c: Sequence[float]) -> np.ndarray:
    c = np.asarray(c, np.float32)
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


class LibMat:
    """One library texture set as a glTF material: tinted albedo, normal, packed ORM (R=AO, G=rough, B=metal)."""

    def __init__(self, name: str, set_id: str, tint: Optional[Tuple[float, float, float]] = None,
                 recolour: bool = False, metal: Optional[float] = None, rough_bias: float = 0.0,
                 size: int = 512, scale: Optional[Tuple[float, float]] = None, double_sided: bool = False) -> None:
        self.name = name
        self.set_id = set_id
        folder = MAT_ROOT / set_id if set_id.startswith("patterns/") else MAT_ROOT / "library" / set_id
        assert folder.is_dir(), f"missing material set {folder}"
        meta = json.loads((folder / "meta.json").read_text(encoding="utf-8")).get("record", {})
        self.scale = tuple(scale or meta.get("scale") or (1.0, 1.0))
        self.double_sided = double_sided

        def _img(stem: str, mode: str) -> np.ndarray:
            for ext in (".jpg", ".png", ".jpeg"):
                p = folder / f"{stem}{ext}"
                if p.is_file():
                    assert p.stat().st_size > 2048, f"{p} is an LFS pointer: git lfs pull it"
                    with Image.open(p) as im:
                        return np.asarray(im.convert(mode).resize((size, size), Image.Resampling.LANCZOS),
                                          np.float32) / 255.0
            raise FileNotFoundError(f"{stem} in {folder}")

        alb = _img("albedo", "RGB")
        nrm = _img("normal", "RGB")
        rgh = _img("roughness", "L")
        if tint is not None:
            t = np.asarray(tint, np.float32)
            if recolour:
                # coloured source (a lacquer, a wood): keep its luminance grain, take the new colour
                lum = alb @ np.array([0.2126, 0.7152, 0.0722], np.float32)
                g = np.clip(lum / max(float(lum.mean()), 0.05), 0.35, 1.8)[..., None]
                alb = np.clip(t[None, None, :] * g, 0.0, 1.0)
            else:
                # grey tintable source: its mean becomes the tint colour
                alb = np.clip(alb / max(float(alb.mean()), 0.05) * t[None, None, :], 0.0, 1.0)
        m = float(meta.get("metal", 0.0) if metal is None else metal)
        rgh = np.clip(rgh + rough_bias, 0.06, 1.0)
        lum = alb.mean(axis=-1)
        ao = np.clip(0.80 + 0.35 * (lum / max(float(lum.mean()), 0.05) - 1.0), 0.55, 1.0)
        orm = np.stack([ao, rgh, np.full_like(rgh, m)], axis=-1)
        self.jpgs = (_jpg(alb, 90), _jpg(nrm, 90), _jpg(orm, 90))

    def uv(self, u_m: np.ndarray, v_m: np.ndarray) -> np.ndarray:
        """UVs from metres along the surface."""
        return np.column_stack([np.asarray(u_m, np.float32) / self.scale[0],
                                np.asarray(v_m, np.float32) / self.scale[1]]).astype(np.float32)


def _jpg(arr: np.ndarray, q: int) -> bytes:
    u8 = np.clip(np.round(arr * 255.0), 0, 255).astype(np.uint8)
    buf = io.BytesIO()
    Image.fromarray(u8, "RGB").save(buf, format="JPEG", quality=q, subsampling=1, optimize=True)
    return buf.getvalue()


def emit_materials(w: GlbWriter, j: dict, mats: List[LibMat], sampler: int) -> Dict[str, int]:
    """Appends each LibMat's images, textures and material to `j` (lists must exist); returns name -> index."""
    out: Dict[str, int] = {}
    for lm in mats:
        tb = len(j["textures"])
        for sfx, data in zip(("albedo", "normal", "orm"), lm.jpgs):
            ii = len(j["images"])
            j["images"].append({"name": f"{lm.name}_{sfx}", "bufferView": w.view(data), "mimeType": "image/jpeg"})
            j["textures"].append({"sampler": sampler, "source": ii})
        out[lm.name] = len(j["materials"])
        j["materials"].append({
            "name": lm.name,
            "pbrMetallicRoughness": {"baseColorTexture": {"index": tb}, "metallicRoughnessTexture": {"index": tb + 2},
                                     "metallicFactor": 1.0, "roughnessFactor": 1.0},
            "normalTexture": {"index": tb + 1, "scale": 1.0},
            "occlusionTexture": {"index": tb + 2},
            "doubleSided": bool(lm.double_sided),
        })
    return out


# ==============================================================================
# GEOMETRY: per-material accumulator with optional skin data
# ==============================================================================

def tangents(pos: np.ndarray, nrm: np.ndarray, uv: np.ndarray, idx: np.ndarray) -> np.ndarray:
    tan1 = np.zeros_like(pos, dtype=np.float64)
    tan2 = np.zeros_like(pos, dtype=np.float64)
    tr = idx.reshape(-1, 3)
    i0, i1, i2 = tr[:, 0], tr[:, 1], tr[:, 2]
    e1 = pos[i1].astype(np.float64) - pos[i0]
    e2 = pos[i2].astype(np.float64) - pos[i0]
    d1 = uv[i1].astype(np.float64) - uv[i0]
    d2 = uv[i2].astype(np.float64) - uv[i0]
    den = d1[:, 0] * d2[:, 1] - d2[:, 0] * d1[:, 1]
    ok = np.abs(den) > 1e-12
    r = np.where(ok, 1.0 / np.where(ok, den, 1.0), 0.0)[:, None]
    sd = (d2[:, 1:2] * e1 - d1[:, 1:2] * e2) * r
    td = (d1[:, 0:1] * e2 - d2[:, 0:1] * e1) * r
    for ii in (i0, i1, i2):
        np.add.at(tan1, ii, sd)
        np.add.at(tan2, ii, td)
    n = nrm.astype(np.float64)
    t = tan1 - n * np.einsum("ij,ij->i", n, tan1)[:, None]
    tl = np.linalg.norm(t, axis=-1)
    fb = np.cross(n, np.where(np.abs(n[:, 1:2]) < 0.9, [0.0, 1.0, 0.0], [1.0, 0.0, 0.0]))
    fb /= np.maximum(np.linalg.norm(fb, axis=-1, keepdims=True), 1e-9)
    t = np.where((tl > 1e-7)[:, None], t / np.maximum(tl, 1e-9)[:, None], fb)
    h = np.where(np.einsum("ij,ij->i", np.cross(n, t), tan2) < 0.0, -1.0, 1.0)
    out = np.column_stack([t, h]).astype(np.float32)
    assert np.all(np.isfinite(out))
    return out


class Part:
    """Geometry for one mesh node, split by material. Skin data (joints, weights) optional per vertex."""

    def __init__(self, mats: Dict[str, LibMat], skinned: bool = False) -> None:
        self.mats = mats
        self.skinned = skinned
        self.buf: Dict[str, Dict[str, list]] = {}

    def _b(self, mat: str) -> Dict[str, list]:
        assert mat in self.mats, mat
        return self.buf.setdefault(mat, {"p": [], "n": [], "uv": [], "i": [], "j": [], "w": [], "vc": [0]})

    def add(self, mat: str, P, N, UV, TRI, J=None, W=None) -> None:
        P = np.asarray(P, np.float32).reshape(-1, 3)
        N = np.asarray(N, np.float32).reshape(-1, 3)
        nl = np.linalg.norm(N, axis=-1, keepdims=True)
        N = np.where(nl > 1e-9, N / np.maximum(nl, 1e-9), np.array([0, 1, 0], np.float32))
        TRI = np.asarray(TRI, np.int64).reshape(-1, 3).copy()
        # wind every triangle so its face normal agrees with the vertex normals (outward front faces)
        v0, v1, v2 = P[TRI[:, 0]], P[TRI[:, 1]], P[TRI[:, 2]]
        fn = np.cross(v1 - v0, v2 - v0)
        flip = np.einsum("ij,ij->i", fn, N[TRI[:, 0]] + N[TRI[:, 1]] + N[TRI[:, 2]]) < 0.0
        TRI[flip, 1], TRI[flip, 2] = TRI[flip, 2].copy(), TRI[flip, 1].copy()
        b = self._b(mat)
        b["p"].append(P)
        b["n"].append(N)
        b["uv"].append(np.asarray(UV, np.float32).reshape(-1, 2))
        b["i"].append(TRI.reshape(-1) + b["vc"][0])
        if self.skinned:
            assert J is not None and W is not None
            b["j"].append(np.asarray(J, np.int64).reshape(-1, 4))
            b["w"].append(np.asarray(W, np.float32).reshape(-1, 4))
        b["vc"][0] += len(P)

    def compile(self) -> Dict[str, Dict[str, np.ndarray]]:
        out = {}
        for mat, b in self.buf.items():
            if not b["p"]:
                continue
            P = np.vstack(b["p"]).astype(np.float32)
            N = np.vstack(b["n"]).astype(np.float32)
            UV = np.vstack(b["uv"]).astype(np.float32)
            I = np.concatenate(b["i"]).astype(np.uint32)
            rec = {"P": P, "N": N, "UV": UV, "I": I, "T": tangents(P, N, UV, I)}
            if self.skinned:
                J = np.vstack(b["j"])
                W = np.vstack(b["w"]).astype(np.float64)
                W = W / np.maximum(W.sum(axis=1, keepdims=True), 1e-9)
                wq = np.round(W * 255.0).astype(np.int32)
                wq[:, 0] += 255 - wq.sum(axis=1)
                rec["J"] = J.astype(np.uint8)
                rec["W"] = np.clip(wq, 0, 255).astype(np.uint8)
            out[mat] = rec
        return out

    def tris(self) -> int:
        return int(sum(sum(len(i) for i in b["i"]) for b in self.buf.values()) // 3)

    def all_points(self) -> np.ndarray:
        return np.vstack([p for b in self.buf.values() for p in b["p"]]) if self.buf else np.zeros((0, 3), np.float32)

    def translate(self, d: Sequence[float]) -> None:
        for b in self.buf.values():
            b["p"] = [p + np.asarray(d, np.float32) for p in b["p"]]


def emit_part(w: GlbWriter, j: dict, part: Part, mat_idx: Dict[str, int], name: str) -> int:
    prims = []
    for mat, r in part.compile().items():
        attrs = {
            "POSITION": w.acc(r["P"], "VEC3", 34962, minmax=True),
            "NORMAL": w.acc(r["N"], "VEC3", 34962),
            "TANGENT": w.acc(r["T"], "VEC4", 34962),
            "TEXCOORD_0": w.acc(r["UV"], "VEC2", 34962),
        }
        if "J" in r:
            attrs["JOINTS_0"] = w.acc(r["J"], "VEC4", 34962)
            attrs["WEIGHTS_0"] = w.acc(r["W"], "VEC4", 34962, normalized=True)
        idx = r["I"].astype(np.uint16) if len(r["P"]) < 65536 else r["I"]
        prims.append({"attributes": attrs, "indices": w.acc(idx, "SCALAR", 34963), "material": mat_idx[mat]})
    j["meshes"].append({"name": name, "primitives": prims})
    return len(j["meshes"]) - 1


# ---- primitive generators (return P, N, UV-in-metres) ----------------------------------------------------------

def frame_from(d: Sequence[float], up_hint=(0.0, 1.0, 0.0)) -> np.ndarray:
    """Columns (x, y, z): y along d."""
    y = np.asarray(d, np.float64)
    y = y / max(np.linalg.norm(y), 1e-12)
    up = np.asarray(up_hint, np.float64)
    if abs(float(np.dot(up, y))) > 0.95:
        up = np.array([0.0, 0.0, 1.0]) if abs(y[2]) < 0.9 else np.array([1.0, 0.0, 0.0])
    x = np.cross(up, y)
    x /= np.linalg.norm(x)
    z = np.cross(x, y)
    return np.column_stack([x, y, z])


def grid_tris(nu: int, nv: int, closed_u: bool = False) -> np.ndarray:
    tris = []
    cu = nu if closed_u else nu - 1
    for iv in range(nv - 1):
        for iu in range(cu):
            a = iv * nu + iu
            b = iv * nu + (iu + 1) % nu
            c = (iv + 1) * nu + (iu + 1) % nu
            d = (iv + 1) * nu + iu
            tris += [a, b, c, a, c, d]
    return np.asarray(tris, np.int64)


def sweep_tube(pts: np.ndarray, radii: np.ndarray, n_seg: int = 10, caps: bool = True, ellipse=None,
               up_hint=(0.0, 1.0, 0.0)):
    """A tube along a polyline; radii (n,) or (n,2) for an ellipse (rx, ry in the local frame).
    Returns P, N, UVm (u = around in metres, v = along in metres), TRI, and per-vertex ring index."""
    pts = np.asarray(pts, np.float64)
    n = len(pts)
    R = np.asarray(radii, np.float64)
    if R.ndim == 1:
        R = np.column_stack([R, R])
    tang = np.gradient(pts, axis=0)
    tang /= np.maximum(np.linalg.norm(tang, axis=1, keepdims=True), 1e-12)
    # parallel-transported frame
    f = frame_from(tang[0], up_hint)
    xs, zs = [f[:, 0]], [f[:, 2]]
    for i in range(1, n):
        x = xs[-1] - tang[i] * np.dot(xs[-1], tang[i])
        x /= max(np.linalg.norm(x), 1e-12)
        xs.append(x)
        zs.append(np.cross(x, tang[i]))
    ang = np.linspace(0.0, TAU, n_seg + 1)
    P, N, UV, RI = [], [], [], []
    along = np.concatenate([[0.0], np.cumsum(np.linalg.norm(np.diff(pts, axis=0), axis=1))])
    for i in range(n):
        for k, a in enumerate(ang):
            c, s = math.cos(a), math.sin(a)
            off = xs[i] * c * R[i, 0] + zs[i] * s * R[i, 1]
            nn = xs[i] * c * R[i, 1] + zs[i] * s * R[i, 0]
            P.append(pts[i] + off)
            N.append(nn)
            UV.append((a * 0.5 * (R[i, 0] + R[i, 1]), along[i]))
            RI.append(i)
    TRI = list(grid_tris(n_seg + 1, n))
    P, N, UV, RI = [list(x) for x in (P, N, UV, RI)]
    if caps:
        for i, sgn in ((0, -1.0), (n - 1, 1.0)):
            c0 = len(P)
            P.append(pts[i])
            N.append(tang[i] * sgn)
            UV.append((0.0, 0.0))
            RI.append(i)
            base = len(P)
            for k, a in enumerate(ang):
                c, s = math.cos(a), math.sin(a)
                P.append(pts[i] + xs[i] * c * R[i, 0] + zs[i] * s * R[i, 1])
                N.append(tang[i] * sgn)
                UV.append((c * R[i, 0], s * R[i, 1]))
                RI.append(i)
            for k in range(n_seg):
                TRI += [c0, base + k, base + k + 1]
    return (np.asarray(P, np.float32), np.asarray(N, np.float32), np.asarray(UV, np.float32),
            np.asarray(TRI, np.int64), np.asarray(RI, np.int64))


def box(center, half, rot=None):
    hx, hy, hz = half
    F = [
        ([(+hx, -hy, +hz), (+hx, -hy, -hz), (+hx, +hy, -hz), (+hx, +hy, +hz)], (1, 0, 0), (2 * hz, 2 * hy)),
        ([(-hx, -hy, -hz), (-hx, -hy, +hz), (-hx, +hy, +hz), (-hx, +hy, -hz)], (-1, 0, 0), (2 * hz, 2 * hy)),
        ([(-hx, +hy, +hz), (+hx, +hy, +hz), (+hx, +hy, -hz), (-hx, +hy, -hz)], (0, 1, 0), (2 * hx, 2 * hz)),
        ([(-hx, -hy, -hz), (+hx, -hy, -hz), (+hx, -hy, +hz), (-hx, -hy, +hz)], (0, -1, 0), (2 * hx, 2 * hz)),
        ([(-hx, -hy, +hz), (+hx, -hy, +hz), (+hx, +hy, +hz), (-hx, +hy, +hz)], (0, 0, 1), (2 * hx, 2 * hy)),
        ([(+hx, -hy, -hz), (-hx, -hy, -hz), (-hx, +hy, -hz), (+hx, +hy, -hz)], (0, 0, -1), (2 * hx, 2 * hy)),
    ]
    P, N, UV, T = [], [], [], []
    for vs, n, (du, dv) in F:
        b = len(P)
        P += vs
        N += [n] * 4
        UV += [(0, 0), (du, 0), (du, dv), (0, dv)]
        T += [b, b + 1, b + 2, b, b + 2, b + 3]
    P = np.asarray(P, np.float64)
    N = np.asarray(N, np.float64)
    if rot is not None:
        P = P @ np.asarray(rot).T
        N = N @ np.asarray(rot).T
    return (P + np.asarray(center)).astype(np.float32), N.astype(np.float32), np.asarray(UV, np.float32), np.asarray(T)


def lathe(profile_r_y: Sequence[Tuple[float, float]], n_seg: int = 16, center=(0, 0, 0), rot=None):
    """Surface of revolution about local +Y. Returns P, N, UVm, TRI."""
    prof = np.asarray(profile_r_y, np.float64)
    ang = np.linspace(0.0, TAU, n_seg + 1)
    P, N, UV = [], [], []
    seg = np.concatenate([[0.0], np.cumsum(np.linalg.norm(np.diff(prof, axis=0), axis=1))])
    for i, (r, y) in enumerate(prof):
        i0, i1 = max(0, i - 1), min(len(prof) - 1, i + 1)
        dr, dy = prof[i1, 0] - prof[i0, 0], prof[i1, 1] - prof[i0, 1]
        nr, ny = dy, -dr
        L = math.hypot(nr, ny) or 1.0
        for a in ang:
            c, s = math.cos(a), math.sin(a)
            P.append((r * s, y, r * c))
            N.append((nr / L * s, ny / L, nr / L * c))
            UV.append((a * max(r, 0.01), seg[i]))
    P = np.asarray(P, np.float64)
    N = np.asarray(N, np.float64)
    if rot is not None:
        P = P @ np.asarray(rot).T
        N = N @ np.asarray(rot).T
    return ((P + np.asarray(center)).astype(np.float32), N.astype(np.float32), np.asarray(UV, np.float32),
            grid_tris(n_seg + 1, len(prof)))


def torus(r_maj: float, r_min: float, n_maj: int = 16, n_min: int = 6, center=(0, 0, 0), rot=None):
    """Ring in the local XZ plane (axis +Y)."""
    P, N, UV = [], [], []
    for i in range(n_maj + 1):
        a = TAU * i / n_maj
        ca, sa = math.cos(a), math.sin(a)
        for k in range(n_min + 1):
            b = TAU * k / n_min
            cb, sb = math.cos(b), math.sin(b)
            P.append(((r_maj + r_min * cb) * sa, r_min * sb, (r_maj + r_min * cb) * ca))
            N.append((cb * sa, sb, cb * ca))
            UV.append((a * r_maj, b * r_min))
    P = np.asarray(P, np.float64)
    N = np.asarray(N, np.float64)
    if rot is not None:
        P = P @ np.asarray(rot).T
        N = N @ np.asarray(rot).T
    T = []
    for i in range(n_maj):
        for k in range(n_min):
            a = i * (n_min + 1) + k
            b = (i + 1) * (n_min + 1) + k
            T += [a, b, b + 1, a, b + 1, a + 1]
    return (P + np.asarray(center)).astype(np.float32), N.astype(np.float32), np.asarray(UV, np.float32), np.asarray(T)


def rot_x(a):
    c, s = math.cos(a), math.sin(a)
    return np.array([[1, 0, 0], [0, c, -s], [0, s, c]], np.float64)


def rot_y(a):
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]], np.float64)


def rot_z(a):
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]], np.float64)


# ==============================================================================
# RIG: skeleton, clips, skinning, and the body caster
# ==============================================================================

def _q2m(q) -> np.ndarray:
    x, y, z, w = q
    return np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                     [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                     [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])


def _trs(t, r, s) -> np.ndarray:
    m = np.eye(4)
    m[:3, :3] = _q2m(r) * np.asarray(s)[None, :]
    m[:3, 3] = t
    return m


class Rig:
    def __init__(self, glb: Path, species: str) -> None:
        self.j, self.bb = read_glb(glb)
        j = self.j
        self.N = j["nodes"]
        self.root = next(r for r in j["scenes"][0]["nodes"] if self.N[r]["name"] == species)
        self.species = species
        self.parent = {}
        for i, n in enumerate(self.N):
            for c in n.get("children", []):
                self.parent[c] = i
        mesh_node = next(c for c in self.N[self.root]["children"] if self.N[c]["name"] == f"{species}_Mesh")
        self.skin_i = int(self.N[mesh_node]["skin"])
        sk = j["skins"][self.skin_i]
        self.joints = list(sk["joints"])
        self.joint_names = [self.N[k]["name"] for k in self.joints]
        self.ibm = accessor(j, self.bb, sk["inverseBindMatrices"]).reshape(-1, 4, 4).transpose(0, 2, 1)
        prim = j["meshes"][self.N[mesh_node]["mesh"]]["primitives"][0]
        a = prim["attributes"]
        self.P = accessor(j, self.bb, a["POSITION"]).astype(np.float64)
        self.Nrm = accessor(j, self.bb, a["NORMAL"]).astype(np.float64)
        self.J = accessor(j, self.bb, a["JOINTS_0"]).astype(np.int64)
        W = accessor(j, self.bb, a["WEIGHTS_0"]).astype(np.float64)
        self.W = W / np.maximum(W.sum(axis=1, keepdims=True), 1e-9)
        self.I = accessor(j, self.bb, prim["indices"]).reshape(-1, 3).astype(np.int64)
        self.anims = {an.get("name"): an for an in j.get("animations", [])}

    # ---- clips
    def clip_length(self, name: str) -> float:
        an = self.anims[name]
        mx = 0.0
        for ch in an["channels"]:
            if ch["target"]["node"] in self.joints or ch["target"]["node"] == self.root:
                inp = self.j["accessors"][an["samplers"][ch["sampler"]]["input"]]
                mx = max(mx, float(inp.get("max", [0])[0]))
        return mx

    def _local(self, ni: int, over: Dict[Tuple[int, str], np.ndarray]) -> np.ndarray:
        n = self.N[ni]
        t = over.get((ni, "translation"), n.get("translation", [0, 0, 0]))
        r = over.get((ni, "rotation"), n.get("rotation", [0, 0, 0, 1]))
        s = over.get((ni, "scale"), n.get("scale", [1, 1, 1]))
        return _trs(t, r, s)

    def pose(self, clip: Optional[str], t: float) -> np.ndarray:
        over: Dict[Tuple[int, str], np.ndarray] = {}
        if clip is not None:
            an = self.anims[clip]
            for ch in an["channels"]:
                ni = ch["target"]["node"]
                if ni not in self.joints:
                    continue
                sp = an["samplers"][ch["sampler"]]
                ts = accessor(self.j, self.bb, sp["input"]).reshape(-1)
                vs = accessor(self.j, self.bb, sp["output"]).astype(np.float64)
                path = ch["target"]["path"]
                if path == "weights":
                    continue
                vs = vs.reshape(len(ts), -1)
                tt = min(max(t, ts[0]), ts[-1])
                k = int(np.searchsorted(ts, tt, side="right") - 1)
                k = min(max(k, 0), len(ts) - 1)
                if k >= len(ts) - 1 or sp.get("interpolation", "LINEAR") == "STEP":
                    v = vs[k]
                else:
                    u = (tt - ts[k]) / max(ts[k + 1] - ts[k], 1e-9)
                    a, b = vs[k], vs[k + 1]
                    if path == "rotation":
                        if np.dot(a, b) < 0:
                            b = -b
                        v = a * (1 - u) + b * u
                        v = v / np.linalg.norm(v)
                    else:
                        v = a * (1 - u) + b * u
                over[(ni, path)] = v
        glob: Dict[int, np.ndarray] = {}

        def g(ni: int) -> np.ndarray:
            if ni in glob:
                return glob[ni]
            m = self._local(ni, over)
            if ni in self.parent:
                m = g(self.parent[ni]) @ m
            glob[ni] = m
            return m

        return np.stack([g(jn) @ self.ibm[k] for k, jn in enumerate(self.joints)])

    @staticmethod
    def skin(P: np.ndarray, J: np.ndarray, W: np.ndarray, mats: np.ndarray, normals: Optional[np.ndarray] = None):
        Ph = np.column_stack([P, np.ones(len(P))])
        M = np.einsum("vk,vkij->vij", W, mats[J])
        out = np.einsum("vij,vj->vi", M, Ph)[:, :3]
        if normals is None:
            return out
        n = np.einsum("vij,vj->vi", M[:, :3, :3], normals)
        return out, n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)

    # ---- body caster
    def cast(self, origins: np.ndarray, dirs: np.ndarray, mask_tris: Optional[np.ndarray] = None):
        """First hit of each ray on the bind-pose body. Returns hit(bool), point, normal, J(4), W(4), t."""
        O = np.asarray(origins, np.float64).reshape(-1, 3)
        D = np.asarray(dirs, np.float64).reshape(-1, 3)
        D = D / np.linalg.norm(D, axis=1, keepdims=True)
        tri = self.I if mask_tris is None else self.I[mask_tris]
        v0, v1, v2 = self.P[tri[:, 0]], self.P[tri[:, 1]], self.P[tri[:, 2]]
        e1, e2 = v1 - v0, v2 - v0
        n_r = len(O)
        hit = np.zeros(n_r, bool)
        best_t = np.full(n_r, np.inf)
        best_f = np.zeros(n_r, np.int64)
        best_uv = np.zeros((n_r, 2))
        for s0 in range(0, n_r, 256):
            o = O[s0:s0 + 256][:, None, :]
            d = D[s0:s0 + 256][:, None, :]
            pv = np.cross(d, e2[None])
            det = np.einsum("rfk,fk->rf", pv, e1)
            ok = np.abs(det) > 1e-12
            inv = np.where(ok, 1.0 / np.where(ok, det, 1.0), 0.0)
            tv = o - v0[None]
            u = np.einsum("rfk,rfk->rf", tv, pv) * inv
            qv = np.cross(tv, e1[None])
            v = np.einsum("rfk,rfk->rf", np.broadcast_to(d, qv.shape), qv) * inv
            t = np.einsum("fk,rfk->rf", e2, qv) * inv
            good = ok & (u >= -1e-6) & (v >= -1e-6) & (u + v <= 1 + 1e-6) & (t > 1e-6)
            t = np.where(good, t, np.inf)
            f = np.argmin(t, axis=1)
            tb = t[np.arange(len(f)), f]
            sl = slice(s0, s0 + len(f))
            best_t[sl] = tb
            best_f[sl] = f
            best_uv[sl, 0] = u[np.arange(len(f)), f]
            best_uv[sl, 1] = v[np.arange(len(f)), f]
            hit[sl] = np.isfinite(tb)
        bt = np.where(hit, best_t, 0.0)
        pts = O + D * bt[:, None]
        tr = tri[best_f]
        b0 = 1.0 - best_uv[:, 0] - best_uv[:, 1]
        bc = np.column_stack([b0, best_uv[:, 0], best_uv[:, 1]])
        nrm = np.einsum("rk,rkj->rj", bc, self.Nrm[tr])
        nrm /= np.maximum(np.linalg.norm(nrm, axis=1, keepdims=True), 1e-12)
        Jo, Wo = self.blend_weights(tr, bc)
        return hit, pts, nrm, Jo, Wo, bt

    def blend_weights(self, tri_vidx: np.ndarray, bary: np.ndarray):
        """Blend the weights of 3 vertices per row with barycentrics; keep the 4 largest joints."""
        n_j = len(self.joints)
        acc = np.zeros((len(tri_vidx), n_j))
        for c in range(3):
            vi = tri_vidx[:, c]
            for k in range(4):
                np.add.at(acc, (np.arange(len(vi)), self.J[vi, k]), bary[:, c] * self.W[vi, k])
        return top4(acc)

    def nearest_weights(self, pts: np.ndarray, k: int = 6, allow_joints: Optional[Sequence[str]] = None):
        """Inverse-distance blend of the k nearest body vertices' weights (optionally only vertices whose main joint is
        in `allow_joints`)."""
        P = self.P
        cand = np.arange(len(P))
        if allow_joints is not None:
            ids = [self.joint_names.index(n) for n in allow_joints]
            main = self.J[np.arange(len(P)), np.argmax(self.W, axis=1)]
            cand = cand[np.isin(main, ids)]
        pts = np.asarray(pts, np.float64).reshape(-1, 3)
        d = np.linalg.norm(pts[:, None, :] - P[cand][None], axis=2)
        nn = np.argsort(d, axis=1)[:, :k]
        dd = np.take_along_axis(d, nn, axis=1)
        wv = 1.0 / np.maximum(dd, 1e-3) ** 2
        acc = np.zeros((len(pts), len(self.joints)))
        for c in range(k):
            vi = cand[nn[:, c]]
            for q in range(4):
                np.add.at(acc, (np.arange(len(pts)), self.J[vi, q]), wv[:, c] * self.W[vi, q])
        return top4(acc)

    def fixed_weights(self, n: int, wd: Dict[str, float]):
        acc = np.zeros((n, len(self.joints)))
        for nm, w in wd.items():
            acc[:, self.joint_names.index(nm)] = w
        return top4(acc)


def top4(acc: np.ndarray):
    idx = np.argsort(-acc, axis=1)[:, :4]
    w = np.take_along_axis(acc, idx, axis=1)
    w = w / np.maximum(w.sum(axis=1, keepdims=True), 1e-12)
    return idx.astype(np.int64), w.astype(np.float64)


def lerp_weights(Ja, Wa, Jb, Wb, u: np.ndarray, n_joints: int):
    acc = np.zeros((len(u), n_joints))
    for k in range(4):
        np.add.at(acc, (np.arange(len(u)), Ja[:, k]), (1 - u) * Wa[:, k])
        np.add.at(acc, (np.arange(len(u)), Jb[:, k]), u * Wb[:, k])
    return top4(acc)


# ==============================================================================
# PATCHING A RIGGED PACK
# ==============================================================================

def patch_pack(glb: Path, drop_node_names: set, drop_mat_names: set, add_fn, generator: str) -> int:
    """Rewrites `glb` without the named nodes (their meshes) and materials, then calls add_fn(j, writer) which may
    append materials, meshes and nodes. Only referenced views are kept."""
    src, sb = read_glb(glb)
    j = json.loads(json.dumps(src))
    keep_mat = [i for i, m in enumerate(j["materials"]) if m.get("name") not in drop_mat_names]
    mat_map = {o: n for n, o in enumerate(keep_mat)}
    drop_nodes = {i for i, n in enumerate(j["nodes"]) if n.get("name") in drop_node_names}
    drop_meshes = {j["nodes"][i]["mesh"] for i in drop_nodes if "mesh" in j["nodes"][i]}
    # a mesh still used by a kept node stays
    for i, n in enumerate(j["nodes"]):
        if i not in drop_nodes and "mesh" in n:
            drop_meshes.discard(n["mesh"])
    node_map, nodes = {}, []
    for i, n in enumerate(j["nodes"]):
        if i in drop_nodes:
            continue
        node_map[i] = len(nodes)
        nodes.append(n)
    mesh_map, meshes = {}, []
    for i, m in enumerate(j["meshes"]):
        if i in drop_meshes:
            continue
        mesh_map[i] = len(meshes)
        for pr in m["primitives"]:
            assert pr.get("material", 0) in mat_map, f"kept mesh {m['name']} uses a dropped material"
            pr["material"] = mat_map[pr.get("material", 0)]
        meshes.append(m)
    for n in nodes:
        if "children" in n:
            ch = [node_map[c] for c in n["children"] if c in node_map]
            if ch:
                n["children"] = ch
            else:
                n.pop("children")
        if "mesh" in n:
            n["mesh"] = mesh_map[n["mesh"]]
    roots = [node_map[r] for r in j["scenes"][0]["nodes"] if r in node_map]
    for sk in j.get("skins", []):
        sk["joints"] = [node_map[x] for x in sk["joints"]]
        if "skeleton" in sk:
            sk["skeleton"] = node_map[sk["skeleton"]]
    for an in j.get("animations", []):
        an["channels"] = [c for c in an["channels"] if c["target"].get("node") in node_map]
        for c in an["channels"]:
            c["target"]["node"] = node_map[c["target"]["node"]]
    mats = [j["materials"][i] for i in keep_mat]

    w = GlbWriter()
    bv_map: Dict[int, int] = {}

    def copy_bv(bi: int) -> int:
        if bi not in bv_map:
            ob = src["bufferViews"][bi]
            o = ob.get("byteOffset", 0)
            bv_map[bi] = w.view(sb[o:o + ob["byteLength"]], ob.get("target"), ob.get("byteStride"))
        return bv_map[bi]

    acc_map: Dict[int, int] = {}

    def copy_acc(ai: int) -> int:
        if ai not in acc_map:
            a = json.loads(json.dumps(src["accessors"][ai]))
            a["bufferView"] = copy_bv(a["bufferView"])
            w.accs.append(a)
            acc_map[ai] = len(w.accs) - 1
        return acc_map[ai]

    used_tex = set()
    for m in mats:
        p = m.get("pbrMetallicRoughness", {})
        for tr in (p.get("baseColorTexture"), p.get("metallicRoughnessTexture"), m.get("normalTexture"),
                   m.get("occlusionTexture"), m.get("emissiveTexture")):
            if tr:
                used_tex.add(tr["index"])
    tex_map, img_map, textures, images = {}, {}, [], []
    for ti in sorted(used_tex):
        t = src["textures"][ti]
        ii = t["source"]
        if ii not in img_map:
            im = json.loads(json.dumps(src["images"][ii]))
            im["bufferView"] = copy_bv(im["bufferView"])
            img_map[ii] = len(images)
            images.append(im)
        tex_map[ti] = len(textures)
        nt = dict(t)
        nt["source"] = img_map[ii]
        textures.append(nt)
    for m in mats:
        p = m.get("pbrMetallicRoughness", {})
        for tr in (p.get("baseColorTexture"), p.get("metallicRoughnessTexture"), m.get("normalTexture"),
                   m.get("occlusionTexture"), m.get("emissiveTexture")):
            if tr:
                tr["index"] = tex_map[tr["index"]]
    for m in meshes:
        for pr in m["primitives"]:
            pr["attributes"] = {k: copy_acc(v) for k, v in pr["attributes"].items()}
            if "indices" in pr:
                pr["indices"] = copy_acc(pr["indices"])
    for sk in j.get("skins", []):
        if "inverseBindMatrices" in sk:
            sk["inverseBindMatrices"] = copy_acc(sk["inverseBindMatrices"])
    for an in j.get("animations", []):
        for s in an["samplers"]:
            s["input"] = copy_acc(s["input"])
            s["output"] = copy_acc(s["output"])

    out = {k: v for k, v in j.items() if k not in ("buffers", "bufferViews", "accessors")}
    out["asset"] = dict(j.get("asset", {"version": "2.0"}))
    out["asset"]["generator"] = generator
    out["nodes"], out["meshes"], out["materials"] = nodes, meshes, mats
    out["textures"], out["images"] = textures, images
    out["scenes"] = [dict(j["scenes"][0], nodes=roots)]
    if not out.get("samplers"):
        out["samplers"] = [{"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497}]
    add_fn(out, w)
    out["bufferViews"], out["accessors"] = w.views, w.accs
    return write_glb(glb, out, w.blob())
