#!/usr/bin/env python3
"""Build Autonomous Ancient Stalker Rigs GLB:
  -> godot/data/mechs/stalker_rigs.glb (<= 2.5 MiB)

Grounded against:
  - kits/mechs/krator-mechs-stalker.js
  - kits/mechs/krator-mechs-stalker-harpooner.js
  - kits/mechs/krator-mechs-stalker-blade.js
  - kits/mechs/KNOWN_ISSUES.md & Catch/Stalker Range Prop Scope (Tier 3A)

Coordinate & Rig Contract (1.0 unit = 1.00 m, +Y Up, +Z Forward, y = 0.000 m Ground):
  1. `st_harpooner` (~1.92 m H):
     - Sand-scoured ghost-white Ancient enamel carapace (`metal.enamel.scoured`), titanium-abraded edges,
       stark crimson 4-slash unit identification stripes, glowing cyan power conduits & side running lights,
       glowing crimson cyclops optical sensor lens, dorsal sensor fin + twin whip aerials, thin under-chin
       manipulators, sleeved digitigrade legs w/ 3-clawed titanium feet on y = 0.000 m.
     - Twin forearm pneumatic harpoon launchers (`Muzzle_L`, `Muzzle_R`), child meshes `HarpoonBarb_L` and
       `HarpoonBarb_R` (1.00 m barbed steel projectiles), plus segmented/articulated `HarpoonTether_L`
       (`TetherSeg_0..3` bones extending forward along +Z during `attack` / `harpoon_fire_reel`).
  2. `st_blade` (~1.90 m H):
     - Hunched predatory hunter-killer rig with swelling white-enamel shoulder cowls, exposed dark-titanium
       machine core w/ teal & crimson hydraulic hoses, glowing crimson cyclops sensor eye, secondary chest
       grippers, digitigrade legs, and twin swept 0.92 m white-enamel & cyan-conduit hooked forearm scything blades.
  3. 7 AnimationPlayer Clips driving both rigs:
     - `idle`          (2.00 s loop: menacing sensor-head scan & hydraulic breathing)
     - `walk`          (1.00 s loop: crisp predatory digitigrade stalk @ 1.80 m/s)
     - `buried_idle`   (2.00 s loop: torso & limbs folded flat below y <= 0.02 m so ONLY the dorsal sensor-fin /
                        harpoon tip sits +0.08 m proud of y = 0.000 m!)
     - `ambush_rise`   (1.10 s one-shot, 56 kf @ 50 fps: 5-beat sand-breakout — seismic underground coil,
                        leg-driven vault & weapon sand-parting burst, mid-air flare, FK-grounded impact crouch,
                        combat-stance lock!)
     - `ambush_bury`   (1.30 s one-shot: tactical re-burrow with claw-dig shuffle from combat stance to `buried_idle`)
     - `attack`        (1.20 s: `harpoon_fire_reel` launching barb + 4-segment tether extension & winch-back on
                        `st_harpooner`; twin cross-slash lunge on `st_blade`!)
     - `blade_tornado` (1.80 s one-shot, 109 kf @ 60 fps: special `st_blade` attack — braced wide low stance while
                        `Torso` spins rapidly 4 full revolutions around the hip hinge with hooked scythes flung
                        horizontally edge-first!)
"""

from __future__ import annotations

import io
import json
import math
import os
import struct
import sys
from pathlib import Path
from typing import Dict, List, Tuple

import numpy as np
from PIL import Image, ImageDraw

REPO_ROOT = Path(__file__).resolve().parents[2]
MAT_LIB_DIR = REPO_ROOT / "core" / "materials" / "library"
OUT_GLB = REPO_ROOT / "godot" / "data" / "mechs" / "stalker_rigs.glb"

TAU = 2.0 * math.pi


# ==============================================================================
# Math & Quaternion Helpers
# ==============================================================================

def normalize(v: np.ndarray) -> np.ndarray:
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


def quat_mat(q: np.ndarray) -> np.ndarray:
    x, y, z, w = [float(c) for c in q]
    return np.array([
        [1.0 - 2.0 * (y * y + z * z), 2.0 * (x * y - z * w), 2.0 * (x * z + y * w)],
        [2.0 * (x * y + z * w), 1.0 - 2.0 * (x * x + z * z), 2.0 * (y * z - x * w)],
        [2.0 * (x * z - y * w), 2.0 * (y * z + x * w), 1.0 - 2.0 * (x * x + y * y)],
    ], dtype=np.float64)


def quat_slerp(q0: np.ndarray, q1: np.ndarray, u: float) -> np.ndarray:
    q0 = np.asarray(q0, dtype=np.float64)
    q1 = np.asarray(q1, dtype=np.float64)
    dot = float(np.dot(q0, q1))
    if dot < 0.0:
        q1 = -q1
        dot = -dot
    if dot > 0.9995:
        res = q0 + u * (q1 - q0)
        return res / np.linalg.norm(res)
    th0 = math.acos(min(1.0, max(-1.0, dot)))
    sth0 = math.sin(th0)
    s0 = math.sin((1.0 - u) * th0) / sth0
    s1 = math.sin(u * th0) / sth0
    return s0 * q0 + s1 * q1


def smoothstep(edge0: float, edge1: float, x):
    t = np.clip((x - edge0) / max(edge1 - edge0, 1e-9), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


# ==============================================================================
# glTF 2.0 Binary Writer (Strict NaN-free)
# ==============================================================================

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

    def view(self, data: bytes, target: int | None = None) -> int:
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

    def acc(self, arr: np.ndarray, kind: str, target: int | None = None,
            normalized: bool = False, minmax: bool = False) -> int:
        arr = np.ascontiguousarray(arr)
        if np.issubdtype(arr.dtype, np.floating):
            assert np.all(np.isfinite(arr)), f"Non-finite values detected in {kind} accessor!"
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
# 4x3 Sand-Scoured Ancient Stalker PBR + Emissive Texture Atlas (1024x768)
# ==============================================================================

TILES: Dict[str, Tuple[float, float, float, float]] = {
    # Row 0
    "enamel_white":   (0.00, 0.00, 0.25, 0.3333),  # Sand-scoured ghost-white Ancient enamel + Ti edge abrasion
    "enamel_stripe":  (0.25, 0.00, 0.50, 0.3333),  # White enamel w/ stark crimson 4-slash unit identification band
    "enamel_dark":    (0.50, 0.00, 0.75, 0.3333),  # Scoured ceramic-taupe lower hull / sole / cowl plates
    "titanium_frame": (0.75, 0.00, 1.00, 0.3333),  # Matte grey structural Ancient titanium alloy frame
    # Row 1
    "joint_greasy":   (0.00, 0.3333, 0.25, 0.6667),  # Dark gunmetal rotary actuators & hydraulic cylinders
    "sleeve_ribbed":  (0.25, 0.3333, 0.50, 0.6667),  # Flexible accordion-ribbed ballistic dust sleeve
    "scythe_blade":   (0.50, 0.3333, 0.75, 0.6667),  # Honed titanium-carbide blade steel w/ cyan conduit fuller
    "harpoon_steel":  (0.75, 0.3333, 1.00, 0.6667),  # Cold-forged barbed steel shaft & braided wire tether cable
    # Row 2
    "conduit_cyan":   (0.00, 0.6667, 0.25, 1.00),  # Glowing cyan power conduit & running-light crystal
    "sensor_crimson": (0.25, 0.6667, 0.50, 1.00),  # Glowing crimson cyclops optical sensor aperture
    "hose_teal_red":  (0.50, 0.6667, 0.75, 1.00),  # Top: braided teal core hose; Mid: crimson hose; Bot: dark rubber
    "crimson_paint":  (0.75, 0.6667, 1.00, 1.00),  # Abraded stark crimson unit ring & breech markings
}


def map_uv(tile: str, u: np.ndarray | float, v: np.ndarray | float, sub_v=(0.0, 1.0)) -> np.ndarray:
    u0, v0, u1, v1 = TILES[tile]
    pu, pv = 0.008, 0.010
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


def _load_verified_lib(rel_dir: str, tw: int, th: int) -> np.ndarray | None:
    d = MAT_LIB_DIR / rel_dir
    if d.is_dir():
        for fn in ("albedo.jpg", "albedo.png", "color.jpg"):
            fp = d / fn
            if fp.is_file() and fp.stat().st_size > 2048:
                with Image.open(fp) as im:
                    return np.asarray(im.convert("RGB").resize((tw, th), Image.Resampling.LANCZOS), dtype=np.float64) / 255.0
    return None


def build_stalker_atlas() -> Tuple[bytes, bytes, bytes, bytes]:
    W, H = 1024, 768
    tw, th = 256, 256
    albedo = np.zeros((H, W, 3), dtype=np.float64)
    height = np.zeros((H, W), dtype=np.float64)
    rough = np.full((H, W), 0.45, dtype=np.float64)
    metal = np.zeros((H, W), dtype=np.float64)
    emissive = np.zeros((H, W, 3), dtype=np.float64)

    yy = np.linspace(0.0, 1.0, th)[:, None]
    xx = np.linspace(0.0, 1.0, tw)[None, :]

    def put(col: int, row: int, alb: np.ndarray, hgt: np.ndarray, rgh: np.ndarray,
            met: np.ndarray | None = None, emi: np.ndarray | None = None):
        y0, x0 = row * th, col * tw
        albedo[y0:y0 + th, x0:x0 + tw] = np.clip(alb, 0.01, 0.99)
        height[y0:y0 + th, x0:x0 + tw] = hgt
        rough[y0:y0 + th, x0:x0 + tw] = np.clip(rgh, 0.04, 0.99)
        if met is not None:
            metal[y0:y0 + th, x0:x0 + tw] = np.clip(met, 0.0, 1.0)
        if emi is not None:
            emissive[y0:y0 + th, x0:x0 + tw] = np.clip(emi, 0.0, 1.0)

    # Shared wind-scour directional sand abrasion field
    f_scour = _fbm(th, tw, [(8, 48, 0.50), (20, 96, 0.35), (6, 6, 0.25)], 3101)
    f_chip = _fbm(th, tw, [(14, 14, 0.55), (36, 36, 0.45)], 3102)
    lib_chip = _load_verified_lib("metal.painted.chipped", tw, th)
    if lib_chip is not None:
        lum = 0.299 * lib_chip[..., 0] + 0.587 * lib_chip[..., 1] + 0.114 * lib_chip[..., 2]
        f_chip = 0.55 * f_chip + 0.45 * lum
    # Exposed sand-abraded titanium streaks near edges (v near 0/1) and high scour streaks
    edge_wear = smoothstep(0.84, 0.98, np.maximum(1.0 - 2.0 * np.minimum(yy, 1.0 - yy), f_scour * 1.08))
    ti_col = np.array([0.52, 0.53, 0.55])[None, None, :] * (0.85 + 0.25 * f_scour[:, :, None])
    sand_dust = smoothstep(0.68, 0.92, f_chip) * 0.14

    # (0,0) enamel_white: Sand-scoured ghost-white Ancient enamel (#e2ded5) + abraded titanium
    enamel_base = (
        np.array([0.895, 0.878, 0.842])[None, None, :] * (0.93 + 0.11 * f_scour[:, :, None])
        - np.array([0.04, 0.05, 0.07])[None, None, :] * sand_dust[:, :, None]
    )
    alb_en = enamel_base * (1.0 - edge_wear[:, :, None]) + ti_col * edge_wear[:, :, None]
    rgh_en = (0.34 + 0.16 * f_scour) * (1.0 - edge_wear) + 0.26 * edge_wear
    met_en = 0.06 * (1.0 - edge_wear) + 0.86 * edge_wear
    put(0, 0, alb_en, 0.35 * f_scour - 0.25 * edge_wear, rgh_en, met_en)

    # (1,0) enamel_stripe: White enamel + stark crimson 4-slash unit identification hatch (#c0392b)
    im_st = Image.fromarray(np.round(np.clip(alb_en, 0.01, 0.99) * 255.0).astype(np.uint8), mode="RGB")
    dr = ImageDraw.Draw(im_st)
    # 4 slanted Ancient unit slashes across middle band + crisp unit chevron bar
    for k in range(4):
        sx = 42 + k * 46
        dr.polygon([(sx, 176), (sx + 24, 176), (sx + 44, 78), (sx + 20, 78)], fill=(192, 54, 41))
    dr.rectangle([20, 192, 236, 204], fill=(192, 54, 41))
    st_arr = np.asarray(im_st, dtype=np.float64) / 255.0
    is_red = ((st_arr[..., 0] - st_arr[..., 1]) > 0.25).astype(np.float64)
    scour_mask = smoothstep(0.72, 0.92, f_scour) * is_red * 0.45
    st_alb = st_arr * (1.0 - scour_mask[:, :, None]) + alb_en * scour_mask[:, :, None]
    put(1, 0, st_alb, 0.35 * f_scour + 0.18 * is_red, rgh_en * (1.0 - 0.1 * is_red), met_en * (1.0 - is_red))

    # (2,0) enamel_dark: Scoured ceramic-taupe belly/sole/cowl plates (#c7c2b7)
    dk_base = np.array([0.755, 0.735, 0.692])[None, None, :] * (0.90 + 0.16 * f_scour[:, :, None])
    alb_dk = dk_base * (1.0 - edge_wear[:, :, None]) + ti_col * edge_wear[:, :, None]
    put(2, 0, alb_dk, 0.40 * f_scour - 0.22 * edge_wear, 0.42 * (1.0 - edge_wear) + 0.28 * edge_wear,
        0.08 * (1.0 - edge_wear) + 0.85 * edge_wear)

    # (3,0) titanium_frame: Matte grey structural Ancient titanium alloy (#6d6b67 / #4a4946)
    f_ti = _fbm(th, tw, [(16, 32, 0.6), (40, 80, 0.4)], 3104)
    panel_seam = 1.0 - 0.45 * (np.exp(-(((yy - 0.50) / 0.018) ** 2)) + np.exp(-(((xx - 0.50) / 0.018) ** 2)))
    ti_frame = np.array([0.41, 0.40, 0.39])[None, None, :] * (0.82 + 0.30 * f_ti[:, :, None]) * panel_seam[:, :, None]
    put(3, 0, ti_frame, 0.30 * f_ti * panel_seam, 0.38 + 0.12 * (1.0 - f_ti), np.full((th, tw), 0.86))

    # (0,1) joint_greasy: Dark gunmetal rotary actuators & hydraulic rams (#2e2e30)
    lib_jt = _load_verified_lib("metal.joint.greasy", tw, th)
    f_jt = _fbm(th, tw, [(20, 20, 0.6), (48, 48, 0.4)], 3105)
    grooves = 0.5 + 0.5 * np.cos(yy * TAU * 16.0)
    jt_col = np.array([0.185, 0.188, 0.200])[None, None, :] * (0.78 + 0.36 * f_jt[:, :, None])
    if lib_jt is not None:
        jt_col = 0.65 * jt_col + 0.35 * lib_jt * 0.45
    put(0, 1, jt_col, 0.45 * grooves + 0.35 * f_jt, 0.28 + 0.14 * f_jt, np.full((th, tw), 0.90))

    # (1,1) sleeve_ribbed: Flexible accordion-ribbed grey-taupe leg dust sleeve (#8d8a84)
    f_sl = _fbm(th, tw, [(24, 24, 0.6), (56, 56, 0.4)], 3106)
    ribs = 0.5 + 0.5 * np.sin(yy * TAU * 18.0)
    weave = 0.5 + 0.25 * np.sin(xx * TAU * 48.0) + 0.25 * np.sin(yy * TAU * 48.0)
    sl_col = np.array([0.555, 0.542, 0.518])[None, None, :] * (0.76 + 0.32 * ribs[:, :, None]) * (0.92 + 0.14 * f_sl[:, :, None])
    put(1, 1, sl_col, 0.78 * ribs + 0.22 * weave, 0.78 + 0.10 * (1.0 - ribs), np.full((th, tw), 0.04))

    # (2,1) scythe_blade: Honed titanium-carbide blade steel (#d2d6dc) + glowing cyan fuller groove!
    f_bl = _fbm(th, tw, [(6, 48, 0.65), (18, 96, 0.35)], 3107)
    edge_hone = smoothstep(0.62, 0.92, xx)  # gleaming razor bevel toward +u
    cyan_groove = np.exp(-(((xx - 0.34) / 0.038) ** 2)) * smoothstep(0.08, 0.18, yy) * (1.0 - smoothstep(0.84, 0.95, yy))
    steel_base = (
        np.array([0.56, 0.59, 0.63])[None, None, :] * (1.0 - edge_hone[:, :, None])
        + np.array([0.86, 0.89, 0.93])[None, None, :] * edge_hone[:, :, None]
    ) * (0.90 + 0.16 * f_bl[:, :, None])
    cyan_c = np.array([0.38, 0.88, 0.95])[None, None, :]
    bl_alb = steel_base * (1.0 - cyan_groove[:, :, None]) + cyan_c * cyan_groove[:, :, None]
    bl_emi = np.array([0.22, 0.82, 0.94])[None, None, :] * cyan_groove[:, :, None]
    put(2, 1, bl_alb, 0.22 * f_bl - 0.45 * cyan_groove + 0.20 * edge_hone,
        0.16 * edge_hone + 0.26 * (1.0 - edge_hone), 0.95 * (1.0 - cyan_groove), bl_emi)

    # (3,1) harpoon_steel: Top half (0..0.55) cold-forged barbed projectile steel; Bottom (0.55..1.0) braided wire cable
    f_hp = _fbm(th, tw, [(12, 36, 0.6), (28, 72, 0.4)], 3108)
    twist = 0.5 + 0.5 * np.sin((xx * 8.0 + yy * 28.0) * TAU)
    w_cable = smoothstep(0.53, 0.59, yy)
    barb_c = np.array([0.66, 0.69, 0.73])[None, None, :] * (0.86 + 0.24 * f_hp[:, :, None])
    cable_c = np.array([0.42, 0.45, 0.49])[None, None, :] * (0.72 + 0.44 * twist[:, :, None])
    put(3, 1, barb_c * (1.0 - w_cable)[:, :, None] + cable_c * w_cable[:, :, None],
        0.25 * f_hp * (1.0 - w_cable) + 0.85 * twist * w_cable,
        0.22 * (1.0 - w_cable) + 0.36 * w_cable, np.full((th, tw), 0.92))

    # (0,2) conduit_cyan: Glowing cyan power conduit & running-light crystal (#5fd8e4)
    core_cy = 1.0 - 0.45 * np.abs(2.0 * xx - 1.0)
    pulse_stripes = 0.85 + 0.15 * np.cos(yy * TAU * 12.0)
    cy_alb = np.array([0.42, 0.90, 0.97])[None, None, :] * (0.78 + 0.22 * core_cy[:, :, None]) * pulse_stripes[:, :, None]
    cy_emi = np.array([0.28, 0.88, 0.98])[None, None, :] * (0.72 + 0.28 * core_cy[:, :, None])
    put(0, 2, cy_alb, 0.30 * core_cy, np.full((th, tw), 0.12), np.full((th, tw), 0.10), cy_emi)

    # (1,2) sensor_crimson: Glowing crimson cyclops optical sensor lens (#ff4a36) w/ aperture rings
    dx_e, dy_e = (xx - 0.50) * 2.0, (yy - 0.50) * 2.0
    rr_e = np.sqrt(dx_e * dx_e + dy_e * dy_e)
    lens_bezel = smoothstep(0.76, 0.88, rr_e)
    pupil_glow = np.exp(-((rr_e / 0.58) ** 2))
    ap_rings = 0.88 + 0.12 * np.cos(rr_e * TAU * 7.0)
    eye_c = (
        np.array([1.00, 0.34, 0.22])[None, None, :] * (0.55 + 0.45 * pupil_glow[:, :, None]) * ap_rings[:, :, None] * (1.0 - lens_bezel[:, :, None])
        + np.array([0.12, 0.12, 0.14])[None, None, :] * lens_bezel[:, :, None]
    )
    eye_emi = np.array([1.00, 0.22, 0.12])[None, None, :] * (0.45 + 0.55 * pupil_glow[:, :, None]) * (1.0 - lens_bezel[:, :, None])
    put(1, 2, eye_c, 0.35 * (1.0 - rr_e), 0.08 * (1.0 - lens_bezel) + 0.35 * lens_bezel, 0.85 * lens_bezel, eye_emi)

    # (2,2) hose_teal_red: v in [0..0.34] teal core hose; [0.34..0.67] crimson hose; [0.67..1.0] matte rubber
    braid_h = 0.5 + 0.5 * np.sin((xx * 10.0 + yy * 24.0) * TAU) * np.cos((xx * 10.0 - yy * 24.0) * TAU)
    w_mid = smoothstep(0.32, 0.36, yy) * (1.0 - smoothstep(0.65, 0.69, yy))
    w_bot = smoothstep(0.67, 0.71, yy)
    w_top = np.clip(1.0 - w_mid - w_bot, 0.0, 1.0)
    teal_c = np.array([0.19, 0.58, 0.63])[None, None, :] * (0.80 + 0.30 * braid_h[:, :, None])
    red_h = np.array([0.76, 0.21, 0.17])[None, None, :] * (0.80 + 0.30 * braid_h[:, :, None])
    rub_c = np.array([0.15, 0.15, 0.16])[None, None, :] * (0.86 + 0.22 * f_jt[:, :, None])
    put(2, 2, teal_c * w_top[:, :, None] + red_h * w_mid[:, :, None] + rub_c * w_bot[:, :, None],
        0.65 * braid_h * (1.0 - w_bot) + 0.25 * f_jt * w_bot,
        0.54 * (1.0 - w_bot) + 0.76 * w_bot, np.full((th, tw), 0.08))

    # (3,2) crimson_paint: Sand-scoured crimson identification band (#c0392b)
    red_base = np.array([0.76, 0.22, 0.165])[None, None, :] * (0.88 + 0.20 * f_scour[:, :, None])
    red_wear = smoothstep(0.76, 0.94, f_scour) * 0.45
    put(3, 2, red_base * (1.0 - red_wear[:, :, None]) + ti_col * red_wear[:, :, None],
        0.35 * f_scour, 0.38 * (1.0 - red_wear) + 0.28 * red_wear, 0.85 * red_wear)

    # Tangent-space normal map
    dh_dx = np.roll(height, -1, axis=1) - np.roll(height, 1, axis=1)
    dh_dy = np.roll(height, -1, axis=0) - np.roll(height, 1, axis=0)
    nx, ny = -dh_dx * 2.4, -dh_dy * 2.4
    nz = np.ones_like(nx)
    nlen = np.sqrt(nx * nx + ny * ny + nz * nz)
    nrm_rgb = np.stack([(nx / nlen) * 0.5 + 0.5, (ny / nlen) * 0.5 + 0.5, (nz / nlen) * 0.5 + 0.5], axis=-1)
    mr_rgb = np.stack([np.ones_like(rough), np.clip(rough, 0.04, 1.0), np.clip(metal, 0.0, 1.0)], axis=-1)

    def _encode_jpg(arr: np.ndarray, quality: int = 92) -> bytes:
        im = Image.fromarray(np.round(np.clip(arr, 0.0, 1.0) * 255.0).astype(np.uint8), mode="RGB")
        buf = io.BytesIO()
        im.save(buf, format="JPEG", quality=quality, subsampling=2, optimize=True)
        return buf.getvalue()

    return _encode_jpg(albedo, 93), _encode_jpg(nrm_rgb, 92), _encode_jpg(mr_rgb, 92), _encode_jpg(emissive, 92)


# ==============================================================================
# Skinned Sculptural Geometry Accumulator
# ==============================================================================

class SkinnedAcc:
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
        if isinstance(weights_grid, dict):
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

    def add_ellipsoid(self, center, radii, bone: str, tile: str, sub_v=(0.0, 1.0),
                      n_lat: int = 12, n_lon: int = 18, rot3: np.ndarray | None = None):
        ctr = np.asarray(center, dtype=np.float64)
        rx, ry, rz = radii
        R = np.eye(3) if rot3 is None else np.asarray(rot3, dtype=np.float64)
        thetas = np.linspace(0.0, math.pi, n_lat + 1)
        phis = np.linspace(0.0, TAU, n_lon + 1)
        phis[-1] = 0.0
        P = np.zeros((n_lat + 1, n_lon + 1, 3), dtype=np.float64)
        UV = np.zeros((n_lat + 1, n_lon + 1, 2), dtype=np.float64)
        for i, th in enumerate(thetas):
            st, ct = math.sin(th), math.cos(th)
            vv = i / float(n_lat)
            for j, ph in enumerate(phis):
                lp = np.array([rx * st * math.sin(ph), ry * ct, rz * st * math.cos(ph)])
                P[i, j] = ctr + R @ lp
                UV[i, j] = map_uv(tile, j / float(n_lon), vv, sub_v=sub_v)
        self.add_grid(P, UV, {bone: 1.0}, closed_u=True, flip=False)

    def add_box(self, center, half_xyz, bone: str, tile: str, sub_v=(0.0, 1.0),
                rot3: np.ndarray | None = None, bevel: float = 0.08):
        ctr = np.asarray(center, dtype=np.float64)
        hx, hy, hz = half_xyz
        R = np.eye(3) if rot3 is None else np.asarray(rot3, dtype=np.float64)
        b = min(bevel, 0.42)
        c_pts = [
            (-1 + b, 1), (1 - b, 1), (1, 1 - b), (1, -1 + b),
            (1 - b, -1), (-1 + b, -1), (-1, -1 + b), (-1, 1 - b), (-1 + b, 1),
        ]
        rows_y = [(-1.0, 0.002), (-0.97, 0.92), (-1.0 + b * 0.6, 1.0), (1.0 - b * 0.6, 1.0), (0.97, 0.92), (1.0, 0.002)]
        nr, nc = len(rows_y), len(c_pts)
        P = np.zeros((nr, nc, 3), dtype=np.float64)
        UV = np.zeros((nr, nc, 2), dtype=np.float64)
        for r_i, (yf, sf) in enumerate(rows_y):
            vv = (yf + 1.0) * 0.5
            for c_i, (xf, zf) in enumerate(c_pts):
                lp = np.array([xf * hx * sf, yf * hy, zf * hz * sf])
                P[r_i, c_i] = ctr + R @ lp
                UV[r_i, c_i] = map_uv(tile, c_i / float(nc - 1), vv, sub_v=sub_v)
        self.add_grid(P, UV, {bone: 1.0}, closed_u=True, flip=False)

    def add_tube(self, centers, radii_xy, weight_fn, tile: str, sub_v=(0.0, 1.0),
                 n_seg: int = 12, cap_start: bool = True, cap_end: bool = True,
                 up_hint=(0.0, 1.0, 0.0), profile_fn=None):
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
            d0 = 0.30 * float(np.mean(radii_xy[0]))
            rows_c.append(centers[0] - tangents[0] * d0)
            rows_r.append(radii_xy[0] * 0.01)
            rows_n.append(normals[0]); rows_b.append(binormals[0]); rows_u.append(0.0)
            rows_c.append(centers[0] - tangents[0] * (0.35 * d0))
            rows_r.append(radii_xy[0] * 0.78)
            rows_n.append(normals[0]); rows_b.append(binormals[0]); rows_u.append(0.0)
        for i in range(m):
            rows_c.append(centers[i]); rows_r.append(radii_xy[i])
            rows_n.append(normals[i]); rows_b.append(binormals[i])
            rows_u.append(i / max(1.0, float(m - 1)))
        if cap_end:
            d1 = 0.30 * float(np.mean(radii_xy[-1]))
            rows_c.append(centers[-1] + tangents[-1] * (0.35 * d1))
            rows_r.append(radii_xy[-1] * 0.78)
            rows_n.append(normals[-1]); rows_b.append(binormals[-1]); rows_u.append(1.0)
            rows_c.append(centers[-1] + tangents[-1] * d1)
            rows_r.append(radii_xy[-1] * 0.01)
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
                dx, dy = rx * math.sin(a), ry * math.cos(a)
                if profile_fn is not None:
                    dx, dy = profile_fn(s, a, dx, dy)
                P[r, c_i] = ctr + bb * dx + nn * dy
                UV[r, c_i] = map_uv(tile, c_i / float(n_seg), s, sub_v=sub_v)
        self.add_grid(P, UV, W_grid, closed_u=True, flip=True)

    def add_cyl(self, p0, p1, r0: float, r1: float, bone: str, tile: str,
                sub_v=(0.0, 1.0), n_seg: int = 12, cap_start: bool = True, cap_end: bool = True):
        c = np.array([p0, p1], dtype=np.float64)
        r = np.array([[r0, r0], [r1, r1]], dtype=np.float64)
        self.add_tube(c, r, bone, tile, sub_v=sub_v, n_seg=n_seg, cap_start=cap_start, cap_end=cap_end)

    def finalize(self) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
        P = np.concatenate(self.pos, axis=0).astype(np.float32)
        N = np.concatenate(self.nrm, axis=0).astype(np.float32)
        UV = np.concatenate(self.uv, axis=0).astype(np.float32)
        JT = np.concatenate(self.jt, axis=0).astype(np.uint8)
        WT = np.concatenate(self.wt, axis=0).astype(np.uint8)
        TRI = np.concatenate(self.tri, axis=0).astype(np.uint32)
        return P, N, UV, JT, WT, TRI


# ==============================================================================
# Build Rig 1: `st_harpooner` (~1.92 m H, Twin Pneumatic Harpoon Guns + Tether)
# ==============================================================================

HARPOONER_BONES: List[Tuple[str, str | None, Tuple[float, float, float]]] = [
    ("Body",          None,            ( 0.000, 0.940, -0.020)),  # 0
    ("Torso",         "Body",          ( 0.000, 1.040,  0.000)),  # 1
    ("Head",          "Torso",         ( 0.000, 1.430,  0.450)),  # 2
    ("Ant_L",         "Torso",         ( 0.075, 1.620, -0.190)),  # 3
    ("Ant_R",         "Torso",         (-0.075, 1.620, -0.190)),  # 4
    ("ArmL_Upper",    "Torso",         ( 0.330, 1.420,  0.020)),  # 5
    ("ArmL_Forearm",  "ArmL_Upper",    ( 0.395, 1.340,  0.120)),  # 6
    ("Muzzle_L",      "ArmL_Forearm",  ( 0.395, 1.320,  0.720)),  # 7
    ("TetherSeg_0",   "Muzzle_L",      ( 0.395, 1.320,  0.420)),  # 8
    ("TetherSeg_1",   "TetherSeg_0",   ( 0.395, 1.320,  0.520)),  # 9
    ("TetherSeg_2",   "TetherSeg_1",   ( 0.395, 1.320,  0.620)),  # 10
    ("TetherSeg_3",   "TetherSeg_2",   ( 0.395, 1.320,  0.720)),  # 11
    ("BarbBone_L",    "Muzzle_L",      ( 0.395, 1.320,  0.720)),  # 12
    ("ArmR_Upper",    "Torso",         (-0.330, 1.420,  0.020)),  # 13
    ("ArmR_Forearm",  "ArmR_Upper",    (-0.395, 1.340,  0.120)),  # 14
    ("Muzzle_R",      "ArmR_Forearm",  (-0.395, 1.320,  0.720)),  # 15
    ("BarbBone_R",    "Muzzle_R",      (-0.395, 1.320,  0.720)),  # 16
    ("ChinArm_L",     "Torso",         ( 0.115, 1.170,  0.290)),  # 17
    ("ChinArm_R",     "Torso",         (-0.115, 1.170,  0.290)),  # 18
    ("LegL_Hip",      "Body",          ( 0.210, 0.900, -0.020)),  # 19
    ("LegL_Knee",     "LegL_Hip",      ( 0.225, 0.530,  0.130)),  # 20
    ("LegL_Hock",     "LegL_Knee",     ( 0.230, 0.230, -0.090)),  # 21
    ("LegL_Foot",     "LegL_Hock",     ( 0.235, 0.055,  0.020)),  # 22
    ("LegR_Hip",      "Body",          (-0.210, 0.900, -0.020)),  # 23
    ("LegR_Knee",     "LegR_Hip",      (-0.225, 0.530,  0.130)),  # 24
    ("LegR_Hock",     "LegR_Knee",     (-0.230, 0.230, -0.090)),  # 25
    ("LegR_Foot",     "LegR_Hock",     (-0.235, 0.055,  0.020)),  # 26
]


def _build_digitigrade_leg(acc: SkinnedAcc, side: int, hip_p, knee_p, hock_p, foot_p,
                           pre: str, armored_thigh: bool = False):
    s = float(side)
    # Hip rotary actuator drum
    acc.add_cyl((hip_p[0] - 0.065, hip_p[1], hip_p[2]), (hip_p[0] + 0.065, hip_p[1], hip_p[2]),
                0.072, 0.072, f"{pre}_Hip", "joint_greasy", n_seg=14)
    # Upper thigh: ballistic ribbed sleeve or sleek white enamel armor
    if armored_thigh:
        acc.add_tube(
            [hip_p, 0.5 * (hip_p + knee_p) + np.array([s * 0.015, 0.0, 0.02]), knee_p],
            [[0.095, 0.105], [0.115, 0.128], [0.078, 0.085]],
            f"{pre}_Hip", "enamel_white", n_seg=14
        )
        acc.add_cyl((hip_p[0] + s * 0.085, 0.5 * (hip_p[1] + knee_p[1]), 0.5 * (hip_p[2] + knee_p[2])),
                    (hip_p[0] + s * 0.115, 0.5 * (hip_p[1] + knee_p[1]), 0.5 * (hip_p[2] + knee_p[2])),
                    0.045, 0.042, f"{pre}_Hip", "enamel_stripe", n_seg=12)
    else:
        acc.add_tube(
            [hip_p, 0.5 * (hip_p + knee_p), knee_p],
            [[0.088, 0.096], [0.098, 0.106], [0.074, 0.082]],
            f"{pre}_Hip", "sleeve_ribbed", n_seg=14
        )
        for u_c in (0.30, 0.72):
            cp = hip_p * (1.0 - u_c) + knee_p * u_c
            acc.add_cyl(cp - np.array([0.0, 0.012, 0.0]), cp + np.array([0.0, 0.012, 0.0]),
                        0.104, 0.104, f"{pre}_Hip", "titanium_frame", n_seg=14)

    # Knee rotary joint + sculpted forward white-enamel patella shield
    acc.add_cyl((knee_p[0] - 0.056, knee_p[1], knee_p[2]), (knee_p[0] + 0.056, knee_p[1], knee_p[2]),
                0.060, 0.060, f"{pre}_Knee", "joint_greasy", n_seg=12)
    acc.add_ellipsoid(knee_p + np.array([0.0, 0.015, 0.068]), (0.072, 0.092, 0.052),
                      f"{pre}_Knee", "enamel_white", n_lat=10, n_lon=14, rot3=rot_x(-0.22))

    # Reverse-bent digitigrade shin -> hock
    acc.add_tube(
        [knee_p, 0.5 * (knee_p + hock_p), hock_p],
        [[0.072, 0.080], [0.078, 0.086], [0.056, 0.064]],
        f"{pre}_Knee", "enamel_white" if armored_thigh else "sleeve_ribbed", n_seg=14
    )
    # Glowing cyan conduit strip along outer shin
    p_c0 = knee_p * 0.75 + hock_p * 0.25 + np.array([s * 0.078, 0.0, 0.0])
    p_c1 = knee_p * 0.25 + hock_p * 0.75 + np.array([s * 0.066, 0.0, 0.0])
    acc.add_cyl(p_c0, p_c1, 0.010, 0.009, f"{pre}_Knee", "conduit_cyan", n_seg=8)

    # Hock actuator & tarsal strut down to foot
    acc.add_cyl((hock_p[0] - 0.048, hock_p[1], hock_p[2]), (hock_p[0] + 0.048, hock_p[1], hock_p[2]),
                0.050, 0.050, f"{pre}_Hock", "joint_greasy", n_seg=12)
    acc.add_tube([hock_p, foot_p], [[0.048, 0.056], [0.044, 0.052]], f"{pre}_Hock", "titanium_frame", n_seg=10)
    # Hydraulic tendon piston behind shin/hock
    acc.add_cyl(hock_p + np.array([0.0, 0.02, -0.035]), knee_p + np.array([0.0, -0.04, -0.045]),
                0.016, 0.014, f"{pre}_Knee", "joint_greasy", n_seg=8)

    # 3-clawed splayed titanium hunter foot resting flush on y = 0.000 m!
    fx, fy, fz = foot_p
    # Main tarsal sole pad (bottom at y = 0.002 m so claws kiss y = 0.000 m!)
    acc.add_box((fx, 0.032, fz + 0.025), (0.082, 0.030, 0.105), f"{pre}_Foot", "enamel_dark", bevel=0.08)
    for ti, yaw in ((-1, -0.26), (0, 0.0), (1, +0.26)):
        R_toe = rot_y(yaw)
        base_t = np.array([fx + ti * 0.056, 0.024, fz + 0.115])
        tip_t = base_t + R_toe @ np.array([0.0, -0.016, 0.105])
        tip_t[1] = 0.008
        acc.add_tube(
            [base_t, 0.55 * base_t + 0.45 * tip_t + np.array([0.0, 0.008, 0.0]),
             np.array([tip_t[0], 0.004, tip_t[2]])],
            [[0.026, 0.022], [0.020, 0.016], [0.004, 0.004]],
            f"{pre}_Foot", "titanium_frame", n_seg=8
        )
    # Rear stabilizing heel spur flush at y = 0.000 m
    acc.add_box((fx, 0.018, fz - 0.095), (0.032, 0.018, 0.038), f"{pre}_Foot", "joint_greasy", bevel=0.10)


def _build_harpoon_barb_mesh(bone_names: List[str], barb_bone: str, muz_pos: Tuple[float, float, float]):
    """Build 1.00 m cold-forged barbed steel harpoon projectile (`z` spans [-0.74, +0.26] around muzzle)."""
    acc = SkinnedAcc(bone_names)
    mx, my, mz = muz_pos
    # Shaft runs from mz - 0.74 to mz + 0.26 -> exact 1.000 m total projectile length!
    pts = [
        (mx, my, mz - 0.74),  # Rear tether eye inside barrel
        (mx, my, mz - 0.12),  # Main cylindrical steel shaft
        (mx, my, mz + 0.06),  # Collar ahead of muzzle
        (mx, my, mz + 0.20),  # Broadhead shoulder
        (mx, my, mz + 0.26),  # Needle-sharp armor-piercing point
    ]
    rads = [[0.011, 0.011], [0.013, 0.013], [0.016, 0.016], [0.018, 0.018], [0.002, 0.002]]
    acc.add_tube(pts, rads, barb_bone, "harpoon_steel", sub_v=(0.02, 0.50), n_seg=10)
    # 4 swept folding retention barbs flaring back from the broadhead!
    for k in range(4):
        ang = k * 0.5 * math.pi + 0.25 * math.pi
        dx, dy = math.cos(ang), math.sin(ang)
        b_tip = np.array([mx + dx * 0.006, my + dy * 0.006, mz + 0.21])
        b_rear = np.array([mx + dx * 0.044, my + dy * 0.044, mz + 0.07])
        acc.add_tube([b_tip, b_rear], [[0.004, 0.004], [0.007, 0.004]], barb_bone, "harpoon_steel",
                     sub_v=(0.02, 0.50), n_seg=6)
    # Rear cable-shackle ring
    acc.add_box((mx, my, mz - 0.72), (0.016, 0.016, 0.020), barb_bone, "joint_greasy")
    return acc.finalize()


def _build_harpoon_tether_mesh(bone_names: List[str], muz_pos: Tuple[float, float, float]):
    """Segmented/articulated braided steel harpoon tether weighted across Muzzle_L + TetherSeg_0..3."""
    acc = SkinnedAcc(bone_names)
    mx, my, mz = muz_pos
    # Spans z in [mz - 0.30, mz + 0.00] at rest (tucked inside barrel), with 28 rings weighted across TetherSeg_0..3!
    n_pts = 28
    zs = np.linspace(mz - 0.30, mz, n_pts)
    pts = np.stack([np.full_like(zs, mx), np.full_like(zs, my), zs], axis=-1)
    rads = np.full((n_pts, 2), 0.0085, dtype=np.float64)
    chain = ["TetherSeg_0", "TetherSeg_1", "TetherSeg_2", "TetherSeg_3"]

    def _wfn(s: float) -> Dict[str, float]:
        pos = np.clip(s, 0.0, 1.0) * (len(chain) - 1)
        k = min(len(chain) - 2, int(math.floor(pos)))
        u = float(smoothstep(0.0, 1.0, pos - k))
        return {chain[k]: 1.0 - u, chain[k + 1]: u}

    acc.add_tube(pts, rads, _wfn, "harpoon_steel", sub_v=(0.56, 0.98), n_seg=8, cap_start=True, cap_end=True)
    return acc.finalize()


def build_st_harpooner():
    bnames = [b[0] for b in HARPOONER_BONES]
    bmap = {b[0]: np.array(b[2], dtype=np.float64) for b in HARPOONER_BONES}
    acc = SkinnedAcc(bnames)

    # 1. Pelvis / Body chassis
    acc.add_box((0.0, 0.94, -0.02), (0.175, 0.075, 0.145), "Body", "titanium_frame", bevel=0.14)
    acc.add_cyl((0.0, 0.98, -0.01), (0.0, 1.11, 0.00), 0.115, 0.130, "Torso", "joint_greasy", n_seg=16)

    # 2. Sleek forward-leaning sand-scoured white Ancient carapace (`Torso`)
    acc.add_ellipsoid((0.0, 1.40, 0.04), (0.315, 0.285, 0.455), "Torso", "enamel_white",
                      n_lat=14, n_lon=22, rot3=rot_x(0.26))
    # Dorsal power-cell hump & lower scoured chin plate
    acc.add_ellipsoid((0.0, 1.59, -0.15), (0.235, 0.175, 0.265), "Torso", "enamel_white",
                      n_lat=12, n_lon=18, rot3=rot_x(0.18))
    acc.add_ellipsoid((0.0, 1.21, 0.29), (0.195, 0.130, 0.175), "Torso", "enamel_dark",
                      n_lat=10, n_lon=16, rot3=rot_x(0.24))
    # Dorsal stealth ambush sensor fin (sits cleanly at apex of carapace!)
    acc.add_box((0.0, 1.74, -0.06), (0.022, 0.075, 0.140), "Torso", "enamel_stripe",
                rot3=rot_x(0.12), bevel=0.12)
    acc.add_cyl((0.0, 1.805, 0.05), (0.0, 1.805, 0.09), 0.016, 0.012, "Torso", "sensor_crimson", n_seg=10)

    # Stark crimson unit stripe cheeks + glowing cyan power conduits & side running lights
    for s in (-1.0, 1.0):
        acc.add_box((s * 0.295, 1.44, 0.02), (0.024, 0.085, 0.135), "Torso", "enamel_stripe",
                    rot3=rot_x(0.26) @ rot_y(s * 0.14), bevel=0.12)
        # Glowing cyan power conduit along hull chine
        acc.add_tube(
            [(s * 0.255, 1.50, -0.24), (s * 0.292, 1.41, 0.02), (s * 0.255, 1.35, 0.28)],
            [[0.012, 0.012], [0.014, 0.014], [0.011, 0.011]],
            "Torso", "conduit_cyan", n_seg=8
        )
        # Twin cyan side running lights
        for li in range(2):
            acc.add_ellipsoid((s * 0.282, 1.38 - li * 0.048, 0.22 + li * 0.03),
                              (0.015, 0.015, 0.018), "Torso", "conduit_cyan", n_lat=6, n_lon=8)

    # Twin flexible whip aerials rising cleanly to y = 1.920 m!
    for s, ab in ((1.0, "Ant_L"), (-1.0, "Ant_R")):
        ap = bmap[ab]
        acc.add_tube([ap, ap + np.array([s * 0.015, 0.15, -0.02]), np.array([ap[0] + s * 0.02, 1.912, ap[2] - 0.045])],
                     [[0.009, 0.009], [0.006, 0.006], [0.004, 0.004]], ab, "titanium_frame", n_seg=6)
        acc.add_ellipsoid((ap[0] + s * 0.02, 1.912, ap[2] - 0.045), (0.009, 0.008, 0.009), ab, "conduit_cyan", n_lat=6, n_lon=8)

    # 3. Gimbaled Cyclops Sensor Head (`Head`)
    hp = bmap["Head"]
    acc.add_cyl(hp + np.array([0.0, 0.0, -0.05]), hp + np.array([0.0, 0.0, 0.10]),
                0.095, 0.088, "Head", "enamel_white", n_seg=18)
    acc.add_cyl(hp + np.array([0.0, 0.0, 0.09]), hp + np.array([0.0, 0.0, 0.135]),
                0.076, 0.072, "Head", "joint_greasy", n_seg=18)
    # Glowing crimson cyclops optical sensor lens!
    acc.add_ellipsoid(hp + np.array([0.0, 0.0, 0.135]), (0.052, 0.052, 0.022), "Head", "sensor_crimson", n_lat=10, n_lon=16)
    acc.add_cyl(hp + np.array([0.0, 0.06, -0.01]), hp + np.array([0.0, 0.115, -0.01]),
                0.028, 0.024, "Head", "enamel_dark", n_seg=10)

    # 4. Twin Forearm Pneumatic Harpoon Launchers (`ArmL_*`, `ArmR_*`, `Muzzle_L`, `Muzzle_R`)
    for s, side_ch in ((1.0, "L"), (-1.0, "R")):
        up_b = f"Arm{side_ch}_Upper"
        fo_b = f"Arm{side_ch}_Forearm"
        up_p, fo_p = bmap[up_b], bmap[fo_b]
        # Shoulder outrigger & joint
        acc.add_box(((up_p[0] + s * 0.27) * 0.5, up_p[1], up_p[2]), (0.065, 0.045, 0.075), up_b, "titanium_frame")
        acc.add_cyl(up_p - np.array([0.0, 0.035, 0.0]), up_p + np.array([0.0, 0.035, 0.0]),
                    0.048, 0.048, up_b, "joint_greasy", n_seg=12)
        acc.add_tube([up_p, fo_p], [[0.046, 0.052], [0.052, 0.058]], up_b, "enamel_white", n_seg=12)

        # Pneumatic Forearm Harpoon Cannon (muz at z = +0.72)
        gx, gy, gz = fo_p
        # Enamel upper shroud & stark crimson breech collar
        acc.add_box((gx, gy + 0.028, gz + 0.12), (0.058, 0.044, 0.24), fo_b, "enamel_white", bevel=0.14)
        acc.add_cyl((gx, gy, gz - 0.14), (gx, gy, gz + 0.36), 0.052, 0.048, fo_b, "titanium_frame", n_seg=16)
        acc.add_cyl((gx, gy, gz + 0.02), (gx, gy, gz + 0.07), 0.058, 0.058, fo_b, "crimson_paint", n_seg=16)
        # Forward high-pressure pneumatic barrel + muzzle brake collar right up to Muzzle_L/R (z = 0.72)
        acc.add_cyl((gx, gy, gz + 0.35), (gx, gy, gz + 0.58), 0.032, 0.030, fo_b, "joint_greasy", n_seg=14)
        acc.add_cyl((gx, gy, gz + 0.56), (gx, gy, gz + 0.60), 0.042, 0.038, fo_b, "titanium_frame", n_seg=14)
        # Glowing cyan pressure-charge rail along barrel flank
        acc.add_cyl((gx + s * 0.048, gy + 0.012, gz - 0.06), (gx + s * 0.036, gy + 0.012, gz + 0.52),
                    0.009, 0.008, fo_b, "conduit_cyan", n_seg=8)
        # Under-slung white enamel compressed-air flask + motorized tether winch drum
        acc.add_cyl((gx, gy - 0.078, gz - 0.10), (gx, gy - 0.078, gz + 0.22), 0.038, 0.038, fo_b, "enamel_white", n_seg=14)
        acc.add_ellipsoid((gx, gy - 0.078, gz + 0.22), (0.038, 0.038, 0.034), fo_b, "enamel_stripe", n_lat=8, n_lon=12)
        acc.add_cyl((gx - s * 0.038, gy - 0.038, gz + 0.30), (gx + s * 0.038, gy - 0.038, gz + 0.30),
                    0.036, 0.036, fo_b, "joint_greasy", n_seg=12)
        # Braided pneumatic supply hose from torso core to launcher breech
        h_pts = [
            np.array([s * 0.22, 1.33, -0.18]),
            np.array([s * 0.33, 1.24, -0.12]),
            np.array([gx, gy - 0.04, gz - 0.14]),
        ]
        acc.add_tube(h_pts, [[0.014, 0.014], [0.014, 0.014], [0.014, 0.014]],
                     lambda u, _f=fo_b: {"Torso": 1.0 - u, _f: u},
                     "hose_teal_red", sub_v=(0.02, 0.32 if s > 0 else 0.65), n_seg=8)

    # 5. Thin Under-Chin Manipulator Grippers (`ChinArm_L`, `ChinArm_R`)
    for s, cb in ((1.0, "ChinArm_L"), (-1.0, "ChinArm_R")):
        cp = bmap[cb]
        elbow_c = cp + np.array([s * 0.01, -0.26, 0.08])
        wrist_c = elbow_c + np.array([-s * 0.01, -0.22, 0.12])
        acc.add_tube([cp, elbow_c], [[0.018, 0.018], [0.015, 0.015]], cb, "hose_teal_red", sub_v=(0.02, 0.30), n_seg=8)
        acc.add_tube([elbow_c, wrist_c], [[0.015, 0.015], [0.012, 0.012]], cb, "titanium_frame", n_seg=8)
        for ps in (-1.0, 1.0):
            acc.add_tube([wrist_c, wrist_c + np.array([ps * 0.024, -0.045, 0.035]),
                          wrist_c + np.array([ps * 0.006, -0.085, 0.065])],
                         [[0.007, 0.007], [0.006, 0.006], [0.003, 0.003]], cb, "joint_greasy", n_seg=6)

    # 6. Sleeved Digitigrade Legs (`LegL_*`, `LegR_*`)
    _build_digitigrade_leg(acc, +1, bmap["LegL_Hip"], bmap["LegL_Knee"], bmap["LegL_Hock"], bmap["LegL_Foot"], "LegL", False)
    _build_digitigrade_leg(acc, -1, bmap["LegR_Hip"], bmap["LegR_Knee"], bmap["LegR_Hock"], bmap["LegR_Foot"], "LegR", False)

    main_mesh = acc.finalize()
    # Ground flush snap on feet (exact y_min = 0.000 m!)
    y_min = float(main_mesh[0][:, 1].min())
    main_mesh[0][:, 1] -= y_min

    barb_l = _build_harpoon_barb_mesh(bnames, "BarbBone_L", tuple(bmap["Muzzle_L"]))
    barb_r = _build_harpoon_barb_mesh(bnames, "BarbBone_R", tuple(bmap["Muzzle_R"]))
    tether_l = _build_harpoon_tether_mesh(bnames, tuple(bmap["Muzzle_L"]))

    return {
        "name": "st_harpooner",
        "bones": HARPOONER_BONES,
        "main_mesh": main_mesh,
        "child_meshes": [
            ("HarpoonBarb_L", barb_l),
            ("HarpoonBarb_R", barb_r),
            ("HarpoonTether_L", tether_l),
        ],
    }


# ==============================================================================
# Build Rig 2: `st_blade` (~1.90 m H, Twin 0.92 m Hooked Forearm Scything Blades)
# ==============================================================================

BLADE_BONES: List[Tuple[str, str | None, Tuple[float, float, float]]] = [
    ("Body",          None,             ( 0.000, 0.860, -0.020)),  # 0
    ("Torso",         "Body",           ( 0.000, 0.960,  0.000)),  # 1
    ("Head",          "Torso",          ( 0.000, 1.420,  0.190)),  # 2
    ("ArmL_Shoulder", "Torso",          ( 0.420, 1.560, -0.020)),  # 3
    ("ArmL_Elbow",    "ArmL_Shoulder",  ( 0.465, 1.050,  0.040)),  # 4
    ("ArmL_Wrist",    "ArmL_Elbow",     ( 0.460, 0.650,  0.170)),  # 5
    ("BladeTip_L",    "ArmL_Wrist",     ( 0.440, 0.180,  0.760)),  # 6
    ("ArmR_Shoulder", "Torso",          (-0.420, 1.560, -0.020)),  # 7
    ("ArmR_Elbow",    "ArmR_Shoulder",  (-0.465, 1.050,  0.040)),  # 8
    ("ArmR_Wrist",    "ArmR_Elbow",     (-0.460, 0.650,  0.170)),  # 9
    ("BladeTip_R",    "ArmR_Wrist",     (-0.440, 0.180,  0.760)),  # 10
    ("BellyArm_L",    "Torso",          ( 0.095, 1.150,  0.160)),  # 11
    ("BellyArm_R",    "Torso",          (-0.095, 1.150,  0.160)),  # 12
    ("LegL_Hip",      "Body",           ( 0.220, 0.820, -0.020)),  # 13
    ("LegL_Knee",     "LegL_Hip",       ( 0.255, 0.480,  0.125)),  # 14
    ("LegL_Hock",     "LegL_Knee",      ( 0.265, 0.205, -0.085)),  # 15
    ("LegL_Foot",     "LegL_Hock",      ( 0.270, 0.055,  0.020)),  # 16
    ("LegR_Hip",      "Body",           (-0.220, 0.820, -0.020)),  # 17
    ("LegR_Knee",     "LegR_Hip",       (-0.255, 0.480,  0.125)),  # 18
    ("LegR_Hock",     "LegR_Knee",      (-0.265, 0.205, -0.085)),  # 19
    ("LegR_Foot",     "LegR_Hock",      (-0.270, 0.055,  0.020)),  # 20
]


def _build_scythe_blade(acc: SkinnedAcc, side: int, wrist_p: np.ndarray, bone: str):
    """Build swept 0.92 m sand-scoured white-enamel & cyan-conduit hooked forearm scything blade!"""
    s = float(side)
    # 0.92 m curved scything arc starting from forearm cuff above wrist (wrist_p + [0, +0.16, -0.06])
    # sweeping down and forward into a vicious inward-hooked predatory talon!
    c_pts = np.array([
        wrist_p + np.array([0.0,  0.16, -0.06]),   # 0.00 m forearm mount
        wrist_p + np.array([0.0, -0.04,  0.02]),   # 0.22 m wrist collar
        wrist_p + np.array([-s * 0.008, -0.24, 0.14]),  # 0.46 m mid-blade sweep
        wrist_p + np.array([-s * 0.016, -0.40, 0.34]),  # 0.72 m primary curve
        wrist_p + np.array([-s * 0.024, -0.45, 0.56]),  # 0.92 m hooked scything point!
        wrist_p + np.array([-s * 0.026, -0.37, 0.64]),  # upturned gut-hook tip!
    ], dtype=np.float64)
    # Verify arc length ~ 0.92 m
    widths = [0.055, 0.068, 0.078, 0.066, 0.036, 0.004]
    thicks = [0.022, 0.018, 0.015, 0.012, 0.008, 0.002]

    # Build diamond/wedge blade cross-section grid (spine in white enamel + cyan conduit, forward edge razor steel)
    nr = len(c_pts)
    # 7-point closed blade profile around chord: spine-back -> left-cheek -> edge-bevel -> razor-edge -> right-bevel -> right-cheek -> spine
    prof = [
        (0.0, -1.0),   # 0 armoured spine back
        (1.0, -0.55),  # 1 cheek
        (0.55, 0.45),  # 2 fuller / cyan conduit ridge
        (0.0,  1.0),   # 3 honed razor cutting edge (+forward/downward)
        (-0.55, 0.45), # 4 fuller
        (-1.0, -0.55), # 5 cheek
        (0.0, -1.0),   # 6 close
    ]
    nc = len(prof)
    P = np.zeros((nr, nc, 3), dtype=np.float64)
    UV = np.zeros((nr, nc, 2), dtype=np.float64)
    u_map = [0.05, 0.22, 0.34, 0.92, 0.34, 0.22, 0.05]  # 0.34 hits glowing cyan groove; 0.92 hits razor bevel!

    tang = np.zeros_like(c_pts)
    tang[1:-1] = c_pts[2:] - c_pts[:-2]
    tang[0] = c_pts[1] - c_pts[0]
    tang[-1] = c_pts[-1] - c_pts[-2]
    lat = np.array([1.0, 0.0, 0.0], dtype=np.float64)
    for r in range(nr):
        t_dir = normalize(tang[r])
        edge_dir = normalize(np.cross(lat, t_dir))  # points +Z / downward-forward inside curve!
        if edge_dir[2] < 0.0:
            edge_dir = -edge_dir
        w_half = widths[r]
        t_half = thicks[r]
        vv = 0.10 + 0.80 * (r / float(nr - 1))
        for c_i, (px, pz) in enumerate(prof):
            P[r, c_i] = c_pts[r] + lat * (px * t_half) + edge_dir * (pz * w_half)
            UV[r, c_i] = map_uv("scythe_blade", u_map[c_i], vv)
    acc.add_grid(P, UV, {bone: 1.0}, closed_u=True, flip=False)

    # White-enamel armored spine cowling & glowing cyan conduit strip along upper 0.52 m of blade back
    spine_pts = [c_pts[0] + np.array([0.0, 0.0, -0.045]), c_pts[1] + np.array([0.0, 0.0, -0.052]),
                 c_pts[2] + np.array([0.0, 0.02, -0.045])]
    acc.add_tube(spine_pts, [[0.032, 0.026], [0.028, 0.024], [0.016, 0.016]], bone, "enamel_white", n_seg=8)


def build_st_blade():
    bnames = [b[0] for b in BLADE_BONES]
    bmap = {b[0]: np.array(b[2], dtype=np.float64) for b in BLADE_BONES}
    acc = SkinnedAcc(bnames)

    # 1. Pelvis / Body chassis
    acc.add_box((0.0, 0.86, -0.02), (0.165, 0.072, 0.135), "Body", "titanium_frame", bevel=0.14)

    # 2. Hunched Torso: open dark-titanium machine core, massive shoulder yoke, white dorsal carapace & ambush fin
    acc.add_ellipsoid((0.0, 1.08, 0.02), (0.155, 0.120, 0.140), "Torso", "joint_greasy", n_lat=10, n_lon=14)
    acc.add_box((0.0, 1.32, 0.00), (0.185, 0.220, 0.145), "Torso", "titanium_frame", rot3=rot_x(0.24), bevel=0.14)
    # Heavy transverse shoulder yoke
    acc.add_box((0.0, 1.56, -0.02), (0.350, 0.070, 0.130), "Torso", "titanium_frame", bevel=0.16)
    # Sculpted sand-scoured white dorsal carapace pack + dorsal ambush sensor fin
    acc.add_ellipsoid((0.0, 1.40, -0.16), (0.235, 0.275, 0.165), "Torso", "enamel_white",
                      n_lat=12, n_lon=18, rot3=rot_x(0.20))
    acc.add_box((0.0, 1.72, -0.08), (0.024, 0.085, 0.145), "Torso", "enamel_stripe", rot3=rot_x(0.15), bevel=0.12)
    acc.add_ellipsoid((0.0, 1.78, 0.04), (0.018, 0.018, 0.025), "Torso", "sensor_crimson", n_lat=6, n_lon=10)

    # Teal & crimson hydraulic hoses crossing open front core + cyan running lights
    acc.add_tube([(-0.11, 1.48, 0.12), (-0.02, 1.33, 0.17), (0.07, 1.18, 0.14)],
                 [[0.013, 0.013], [0.013, 0.013], [0.013, 0.013]], "Torso", "hose_teal_red", sub_v=(0.02, 0.30), n_seg=8)
    acc.add_tube([(0.11, 1.46, 0.12), (0.03, 1.31, 0.17), (-0.06, 1.16, 0.14)],
                 [[0.012, 0.012], [0.012, 0.012], [0.012, 0.012]], "Torso", "hose_teal_red", sub_v=(0.36, 0.64), n_seg=8)
    for s in (-1.0, 1.0):
        acc.add_ellipsoid((s * 0.185, 1.44, 0.13), (0.014, 0.028, 0.016), "Torso", "conduit_cyan", n_lat=6, n_lon=8)

    # 3. Recessed Armored Cyclops Sensor Head (`Head`)
    hp = bmap["Head"]
    acc.add_box(hp + np.array([0.0, 0.0, -0.02]), (0.110, 0.095, 0.075), "Head", "enamel_dark", rot3=rot_x(0.18), bevel=0.16)
    acc.add_cyl(hp + np.array([0.0, 0.0, 0.03]), hp + np.array([0.0, 0.0, 0.075]), 0.056, 0.052, "Head", "joint_greasy", n_seg=16)
    acc.add_ellipsoid(hp + np.array([0.0, 0.0, 0.075]), (0.042, 0.042, 0.022), "Head", "sensor_crimson", n_lat=10, n_lon=14)

    # 4. Great Scything Blade-Arms (`ArmL_*`, `ArmR_*`, swelling shoulders reaching y = 1.900 m!)
    for s, side_ch in ((1.0, "L"), (-1.0, "R")):
        sh_b = f"Arm{side_ch}_Shoulder"
        el_b = f"Arm{side_ch}_Elbow"
        wr_b = f"Arm{side_ch}_Wrist"
        sh_p, el_p, wr_p = bmap[sh_b], bmap[el_b], bmap[wr_b]

        # Great swelling sand-scoured white shoulder pauldron rising cleanly to y = 1.900 m!
        acc.add_ellipsoid(sh_p + np.array([s * 0.045, 0.090, 0.0]), (0.168, 0.250, 0.188),
                          sh_b, "enamel_white", n_lat=14, n_lon=18)
        # Stark crimson unit hatch on outer pauldron + glowing cyan conduit slot
        acc.add_box(sh_p + np.array([s * 0.205, 0.095, 0.01]), (0.018, 0.075, 0.095),
                    sh_b, "enamel_stripe", rot3=rot_z(-s * 0.12), bevel=0.12)
        acc.add_cyl(sh_p + np.array([s * 0.16, 0.20, 0.06]), sh_p + np.array([s * 0.18, 0.02, 0.08]),
                    0.010, 0.009, sh_b, "conduit_cyan", n_seg=8)

        # Upper arm white shell + crimson band
        acc.add_tube([sh_p, el_p], [[0.115, 0.120], [0.092, 0.098]], sh_b, "enamel_white", n_seg=14)
        ring1 = sh_p * 0.24 + el_p * 0.76
        acc.add_cyl(ring1 - np.array([0.0, 0.018, 0.0]), ring1 + np.array([0.0, 0.018, 0.0]),
                    0.104, 0.104, sh_b, "crimson_paint", n_seg=14)

        # Elbow rotary drum + tapered forearm shell + crimson wrist band
        acc.add_cyl(el_p - np.array([0.068, 0.0, 0.0]), el_p + np.array([0.068, 0.0, 0.0]),
                    0.066, 0.066, el_b, "joint_greasy", n_seg=14)
        acc.add_tube([el_p, wr_p], [[0.092, 0.096], [0.074, 0.080]], el_b, "enamel_white", n_seg=14)
        ring2 = el_p * 0.22 + wr_p * 0.78
        acc.add_cyl(ring2 - np.array([0.0, 0.015, 0.0]), ring2 + np.array([0.0, 0.015, 0.0]),
                    0.086, 0.086, el_b, "crimson_paint", n_seg=14)

        # Wrist locking collar + 0.92 m white-enamel & cyan-conduit hooked forearm scything blade!
        acc.add_cyl(wr_p + np.array([0.0, 0.02, -0.01]), wr_p + np.array([0.0, -0.05, 0.01]),
                    0.074, 0.068, wr_b, "titanium_frame", n_seg=12)
        _build_scythe_blade(acc, int(s), wr_p, wr_b)

    # 5. Folded Secondary Chest Grippers (`BellyArm_L`, `BellyArm_R`)
    for s, bb in ((1.0, "BellyArm_L"), (-1.0, "BellyArm_R")):
        bp = bmap[bb]
        b_el = bp + np.array([s * 0.02, -0.17, 0.08])
        b_wr = b_el + np.array([-s * 0.02, -0.08, 0.15])
        acc.add_tube([bp, b_el], [[0.022, 0.022], [0.018, 0.018]], bb, "enamel_white", n_seg=8)
        acc.add_tube([b_el, b_wr], [[0.018, 0.018], [0.014, 0.014]], bb, "enamel_dark", n_seg=8)
        for t_s in (-1.0, 1.0):
            acc.add_tube([b_wr, b_wr + np.array([t_s * 0.022, -0.035, 0.055])],
                         [[0.007, 0.007], [0.003, 0.003]], bb, "joint_greasy", n_seg=6)

    # 6. Armored Digitigrade Hunter Legs (`LegL_*`, `LegR_*`)
    _build_digitigrade_leg(acc, +1, bmap["LegL_Hip"], bmap["LegL_Knee"], bmap["LegL_Hock"], bmap["LegL_Foot"], "LegL", True)
    _build_digitigrade_leg(acc, -1, bmap["LegR_Hip"], bmap["LegR_Knee"], bmap["LegR_Hock"], bmap["LegR_Foot"], "LegR", True)

    main_mesh = acc.finalize()
    y_min = float(main_mesh[0][:, 1].min())
    main_mesh[0][:, 1] -= y_min

    return {
        "name": "st_blade",
        "bones": BLADE_BONES,
        "main_mesh": main_mesh,
        "child_meshes": [],
    }


# ==============================================================================
# Exact Forward Kinematics Deformer (Verifies Buried Ambush & Ground Contacts!)
# ==============================================================================

def evaluate_rig_pose(rig: Dict, local_rots: Dict[str, np.ndarray],
                      local_trs_delta: Dict[str, np.ndarray] | None = None,
                      include_children: bool = False) -> Tuple[float, float]:
    """Compute exact skinned world min_y and max_y for any pose."""
    bones = rig["bones"]
    bidx = {b[0]: i for i, b in enumerate(bones)}
    jpos = [np.array(b[2], dtype=np.float64) for b in bones]
    local_trs_delta = local_trs_delta or {}

    Rw: List[np.ndarray] = [np.eye(3)] * len(bones)
    Pw: List[np.ndarray] = [np.zeros(3)] * len(bones)
    for i, (nm, pa_nm, _) in enumerate(bones):
        rl = local_rots.get(nm, np.eye(3))
        dt = local_trs_delta.get(nm, np.zeros(3))
        if pa_nm is None:
            Rw[i] = rl
            Pw[i] = jpos[i] + dt
        else:
            pi = bidx[pa_nm]
            rel_rest = jpos[i] - jpos[pi]
            Rw[i] = Rw[pi] @ rl
            Pw[i] = Pw[pi] + Rw[pi] @ (rel_rest + dt)

    meshes_to_eval = [rig["main_mesh"]]
    if include_children:
        meshes_to_eval.extend(m for _, m in rig["child_meshes"])

    ymin_all, ymax_all = 1e9, -1e9
    for P, _, _, JT, WT, _ in meshes_to_eval:
        Wf = WT.astype(np.float64) / 255.0
        Vdef = np.zeros_like(P, dtype=np.float64)
        for slot in range(4):
            ji = JT[:, slot]
            wi = Wf[:, slot][:, None]
            for bi in np.unique(ji):
                sel = ji == bi
                if np.any(sel):
                    Vdef[sel] += wi[sel] * ((P[sel] - jpos[bi]) @ Rw[bi].T + Pw[bi])
        ymin_all = min(ymin_all, float(Vdef[:, 1].min()))
        ymax_all = max(ymax_all, float(Vdef[:, 1].max()))
    return ymin_all, ymax_all


# ==============================================================================
# Author All 5 Animation Clips (`idle`, `walk`, `buried_idle`, `ambush_rise`, `attack`)
# ==============================================================================

def _buried_base_rots(is_harpooner: bool, scan_phase: float = 0.0) -> Dict[str, np.ndarray]:
    """Fold torso & limbs tightly flat below sand so ONLY dorsal sensor-fin / harpoon tip peeks +0.08 m above y=0!"""
    scan = math.sin(scan_phase)
    if is_harpooner:
        return {
            "Body":         rot_x(0.18),
            "Torso":        rot_x(0.42),  # pitches hull horizontal; dorsal sensor fin & muzzle tip sit at top!
            "Head":         rot_x(-0.48) @ rot_y(0.10 * scan),
            "Ant_L":        rot_x(-1.35),  # fold whip aerials flat along carapace!
            "Ant_R":        rot_x(-1.35),
            "ArmL_Upper":   rot_z(-0.22) @ rot_x(-0.44),
            "ArmL_Forearm": rot_x(-0.10 + 0.02 * scan),  # muzzles angled slightly upward just under/at surface!
            "ArmR_Upper":   rot_z(0.22) @ rot_x(-0.44),
            "ArmR_Forearm": rot_x(-0.10 - 0.02 * scan),
            "ChinArm_L":    rot_x(-1.15),
            "ChinArm_R":    rot_x(-1.15),
            "LegL_Hip":     rot_x(-1.42) @ rot_z(0.18),
            "LegL_Knee":    rot_x(2.38),
            "LegL_Hock":    rot_x(-1.18),
            "LegL_Foot":    rot_x(0.22),
            "LegR_Hip":     rot_x(-1.42) @ rot_z(-0.18),
            "LegR_Knee":    rot_x(2.38),
            "LegR_Hock":    rot_x(-1.18),
            "LegR_Foot":    rot_x(0.22),
        }
    else:
        return {
            "Body":          rot_x(0.24),
            "Torso":         rot_x(0.56),  # folds shoulders down below dorsal sensor fin!
            "Head":          rot_x(-0.62) @ rot_y(0.12 * scan),
            "ArmL_Shoulder": rot_x(-1.12) @ rot_z(0.32),  # tuck 0.92 m blades flat horizontally under sand!
            "ArmL_Elbow":    rot_x(-0.55),
            "ArmL_Wrist":    rot_x(0.42) @ rot_z(-0.38),
            "ArmR_Shoulder": rot_x(-1.12) @ rot_z(-0.32),
            "ArmR_Elbow":    rot_x(-0.55),
            "ArmR_Wrist":    rot_x(0.42) @ rot_z(0.38),
            "BellyArm_L":    rot_x(-1.05),
            "BellyArm_R":    rot_x(-1.05),
            "LegL_Hip":      rot_x(-1.44) @ rot_z(0.22),
            "LegL_Knee":     rot_x(2.40),
            "LegL_Hock":     rot_x(-1.20),
            "LegL_Foot":     rot_x(0.24),
            "LegR_Hip":      rot_x(-1.44) @ rot_z(-0.22),
            "LegR_Knee":     rot_x(2.40),
            "LegR_Hock":     rot_x(-1.20),
            "LegR_Foot":     rot_x(0.24),
        }


def calibrate_buried_body_dy(rig: Dict, is_harpooner: bool) -> float:
    """Compute exact Body Y offset so buried_idle sits at exact +0.080 m apex proud of y = 0.000 m!"""
    rots0 = _buried_base_rots(is_harpooner, 0.0)
    _, ymax0 = evaluate_rig_pose(rig, rots0, {"Body": np.zeros(3)}, include_children=True)
    return 0.080 - ymax0


def make_idle_clip(rigs: List[Dict]):
    """1. `idle` (2.00 s loop: menacing sensor-head scan & hydraulic breathing)."""
    dur = 2.00
    n_f = 41
    times = np.linspace(0.0, dur, n_f, dtype=np.float32)
    tracks = {}
    for rig in rigs:
        is_hp = rig["name"] == "st_harpooner"
        bnames = [b[0] for b in rig["bones"]]
        rots = {nm: [] for nm in bnames}
        trs = {"Body": []}
        body_rest = np.array(rig["bones"][0][2], dtype=np.float64)

        for idx, t in enumerate(times):
            u = (float(t) / dur) % 1.0
            a1 = TAU * u
            a2 = TAU * 2.0 * u
            breath = math.sin(a1)
            scan = math.sin(a1) * 0.34 + 0.10 * math.sin(a2)

            trs["Body"].append(body_rest + np.array([0.006 * math.sin(a1), 0.014 * breath, 0.0]))
            R = {nm: np.eye(3) for nm in bnames}
            R["Body"] = rot_x(0.015 * breath)
            R["Torso"] = rot_x(-0.022 * breath) @ rot_y(0.06 * math.sin(a1))
            R["Head"] = rot_y(scan) @ rot_x(0.06 * math.cos(a1))

            if is_hp:
                R["Ant_L"] = rot_x(-0.06 * math.sin(a2)) @ rot_z(0.04 * breath)
                R["Ant_R"] = rot_x(-0.06 * math.cos(a2)) @ rot_z(-0.04 * breath)
                R["ArmL_Forearm"] = rot_x(0.03 * math.sin(a1 + 0.5)) @ rot_y(0.04 * scan)
                R["ArmR_Forearm"] = rot_x(0.03 * math.sin(a1 + 2.1)) @ rot_y(0.04 * scan)
                R["ChinArm_L"] = rot_x(0.11 * math.sin(a1))
                R["ChinArm_R"] = rot_x(0.11 * math.sin(a1 + 1.8))
            else:
                R["ArmL_Shoulder"] = rot_x(0.04 * breath) @ rot_z(0.03 * (1.0 + breath))
                R["ArmR_Shoulder"] = rot_x(0.04 * breath) @ rot_z(-0.03 * (1.0 + breath))
                R["ArmL_Wrist"] = rot_x(0.09 * math.sin(a1))
                R["ArmR_Wrist"] = rot_x(0.09 * math.sin(a1 + 2.0))
                R["BellyArm_L"] = rot_x(0.16 * math.sin(a1))
                R["BellyArm_R"] = rot_x(0.16 * math.sin(a1 + 1.6))

            # Subtle knee compensation keeping feet grounded during hydraulic breathing
            for side_ch in ("L", "R"):
                R[f"Leg{side_ch}_Hip"] = rot_x(-0.025 * breath)
                R[f"Leg{side_ch}_Knee"] = rot_x(0.045 * breath)
                R[f"Leg{side_ch}_Hock"] = rot_x(-0.020 * breath)

            for nm in bnames:
                q = mat_quat(R[nm])
                if rots[nm] and np.dot(rots[nm][-1], q) < 0:
                    q = -q
                rots[nm].append(q)

        for nm in bnames:
            rots[nm][-1] = rots[nm][0].copy() if np.dot(rots[nm][-1], rots[nm][0]) >= 0 else -rots[nm][0].copy()
        trs["Body"][-1] = trs["Body"][0].copy()
        tracks[rig["name"]] = (
            {nm: np.array(v, dtype=np.float32) for nm, v in rots.items()},
            {nm: np.array(v, dtype=np.float32) for nm, v in trs.items()},
        )
    return times, tracks


def make_walk_clip(rigs: List[Dict]):
    """2. `walk` (1.00 s loop: crisp predatory digitigrade stalk @ 1.80 m/s)."""
    dur = 1.00
    n_f = 33
    times = np.linspace(0.0, dur, n_f, dtype=np.float32)
    tracks = {}
    for rig in rigs:
        is_hp = rig["name"] == "st_harpooner"
        bnames = [b[0] for b in rig["bones"]]
        rots = {nm: [] for nm in bnames}
        trs = {"Body": []}
        body_rest = np.array(rig["bones"][0][2], dtype=np.float64)

        for t in times:
            u = (float(t) / dur) % 1.0
            a1 = TAU * u
            a2 = TAU * 2.0 * u

            bob_y = -0.028 * math.cos(a2)
            sway_x = 0.028 * math.sin(a1)
            trs["Body"].append(body_rest + np.array([sway_x, bob_y, 0.0]))

            R = {nm: np.eye(3) for nm in bnames}
            R["Body"] = rot_z(-0.035 * math.sin(a1)) @ rot_x(0.045 + 0.020 * math.sin(a2))
            R["Torso"] = rot_y(-0.075 * math.sin(a1)) @ rot_x(0.035 - 0.018 * math.sin(a2))
            R["Head"] = rot_y(0.075 * math.sin(a1)) @ rot_x(-0.05)

            if is_hp:
                R["Ant_L"] = rot_x(-0.18 - 0.10 * math.sin(a2))
                R["Ant_R"] = rot_x(-0.18 - 0.10 * math.cos(a2))
                R["ArmL_Upper"] = rot_x(0.14 * math.sin(a1 + math.pi))
                R["ArmR_Upper"] = rot_x(0.14 * math.sin(a1))
                R["ChinArm_L"] = rot_x(0.18 * math.sin(a1))
                R["ChinArm_R"] = rot_x(-0.18 * math.sin(a1))
            else:
                # Predatory counter-swinging scythe arms!
                R["ArmL_Shoulder"] = rot_x(0.28 * math.sin(a1 + math.pi)) @ rot_z(0.05)
                R["ArmL_Elbow"] = rot_x(-0.18 + 0.12 * math.cos(a1))
                R["ArmR_Shoulder"] = rot_x(0.28 * math.sin(a1)) @ rot_z(-0.05)
                R["ArmR_Elbow"] = rot_x(-0.18 - 0.12 * math.cos(a1))
                R["BellyArm_L"] = rot_x(0.14 * math.sin(a2))
                R["BellyArm_R"] = rot_x(-0.14 * math.sin(a2))

            # Digitigrade 2-leg stalk gait (phase 0.0 Left, phase 0.5 Right, duty 0.58)
            for side_ch, ph0 in (("L", 0.0), ("R", 0.5)):
                ph = (u + ph0) % 1.0
                duty = 0.58
                if ph < duty:
                    # Stance: drive backward from +stride to -stride
                    s_st = ph / duty
                    hip_a = -0.42 * (1.0 - 2.0 * s_st)
                    knee_a = 0.14 * math.sin(math.pi * s_st)
                    hock_a = -0.10 * math.sin(math.pi * s_st)
                    foot_a = -(hip_a + knee_a + hock_a)
                else:
                    # Predatory high-hock swing forward!
                    s_sw = (ph - duty) / (1.0 - duty)
                    sw = math.sin(math.pi * s_sw)
                    hip_a = 0.42 - 0.84 * float(smoothstep(0.0, 1.0, s_sw)) - 0.28 * sw
                    knee_a = 0.78 * sw
                    hock_a = -0.62 * sw
                    foot_a = 0.35 * sw - (hip_a + knee_a + hock_a) * 0.5
                R[f"Leg{side_ch}_Hip"] = rot_x(hip_a)
                R[f"Leg{side_ch}_Knee"] = rot_x(knee_a)
                R[f"Leg{side_ch}_Hock"] = rot_x(hock_a)
                R[f"Leg{side_ch}_Foot"] = rot_x(foot_a)

            for nm in bnames:
                q = mat_quat(R[nm])
                if rots[nm] and np.dot(rots[nm][-1], q) < 0:
                    q = -q
                rots[nm].append(q)

        for nm in bnames:
            rots[nm][-1] = rots[nm][0].copy() if np.dot(rots[nm][-1], rots[nm][0]) >= 0 else -rots[nm][0].copy()
        trs["Body"][-1] = trs["Body"][0].copy()
        tracks[rig["name"]] = (
            {nm: np.array(v, dtype=np.float32) for nm, v in rots.items()},
            {nm: np.array(v, dtype=np.float32) for nm, v in trs.items()},
        )
    return times, tracks


def make_buried_idle_clip(rigs: List[Dict], buried_dy_map: Dict[str, float]):
    """3. `buried_idle` (2.00 s loop: folded flat below y <= 0.02 m, dorsal sensor-fin / tip +0.08 m proud!)."""
    dur = 2.00
    n_f = 33
    times = np.linspace(0.0, dur, n_f, dtype=np.float32)
    tracks = {}
    for rig in rigs:
        rname = rig["name"]
        is_hp = rname == "st_harpooner"
        bnames = [b[0] for b in rig["bones"]]
        rots = {nm: [] for nm in bnames}
        trs = {"Body": []}
        body_rest = np.array(rig["bones"][0][2], dtype=np.float64)
        dy_buried = buried_dy_map[rname]

        for t in times:
            u = (float(t) / dur) % 1.0
            ph = TAU * u
            # Tiny stealth micro-settling (+/-2 mm) while periscope fin scans
            trs["Body"].append(body_rest + np.array([0.0, dy_buried + 0.002 * math.sin(ph), 0.0]))
            Rb = _buried_base_rots(is_hp, ph)
            for nm in bnames:
                q = mat_quat(Rb.get(nm, np.eye(3)))
                if rots[nm] and np.dot(rots[nm][-1], q) < 0:
                    q = -q
                rots[nm].append(q)

        for nm in bnames:
            rots[nm][-1] = rots[nm][0].copy() if np.dot(rots[nm][-1], rots[nm][0]) >= 0 else -rots[nm][0].copy()
        trs["Body"][-1] = trs["Body"][0].copy()
        tracks[rname] = (
            {nm: np.array(v, dtype=np.float32) for nm, v in rots.items()},
            {nm: np.array(v, dtype=np.float32) for nm, v in trs.items()},
        )
    return times, tracks


def make_ambush_rise_clip(rigs: List[Dict], buried_dy_map: Dict[str, float]):
    """4. `ambush_rise` (1.10 s one-shot, 56 kf @ 50 fps): 5-beat biomechanical sand-breakout choreography.
       Beat 1 (0.00..0.14 s): Underground seismic coil & servo shudder; cyclops lens locks onto prey.
       Beat 2 (0.14..0.44 s): Digitigrade legs thrust downward to vault the hull upward out of the sand;
                              arms/scythes tear outward to part the sand, whip aerials trail behind.
       Beat 3 (0.44..0.66 s): Mid-air vault apex & predatory sand-shake flare (wide scythe spread /
                              harpoon pneumatic lock-check + damped aerial whip).
       Beat 4 (0.66..0.88 s): Staggered heavy digitigrade foot-plant & impact compression crouch
                              (FK-grounded so claws kiss exact y = 0.000 m on landing).
       Beat 5 (0.88..1.10 s): Damped hydraulic recovery into exact upright combat stance."""
    dur = 1.10
    n_f = 56
    times = np.linspace(0.0, dur, n_f, dtype=np.float32)
    tracks = {}
    for rig in rigs:
        rname = rig["name"]
        is_hp = rname == "st_harpooner"
        bnames = [b[0] for b in rig["bones"]]
        bmap = {b[0]: np.array(b[2], dtype=np.float64) for b in rig["bones"]}
        rots = {nm: [] for nm in bnames}
        trs: Dict[str, List[np.ndarray]] = {"Body": []}
        if is_hp:
            barb_l_rest = bmap["BarbBone_L"] - bmap["Muzzle_L"]
            barb_r_rest = bmap["BarbBone_R"] - bmap["Muzzle_R"]
            trs["BarbBone_L"] = []
            trs["BarbBone_R"] = []

        body_rest = bmap["Body"].copy()
        dy_buried = buried_dy_map[rname]

        R_start = _buried_base_rots(is_hp, 0.0)
        q_start = {nm: mat_quat(R_start.get(nm, np.eye(3))) for nm in bnames}
        q_ident = np.array([0.0, 0.0, 0.0, 1.0], dtype=np.float64)

        for idx, t in enumerate(times):
            tf = float(t)

            # Beat 1: Underground seismic coil & high-frequency hydraulic shudder (0.00..0.15 s)
            coil_w = float(smoothstep(0.00, 0.08, tf) * (1.0 - smoothstep(0.10, 0.19, tf)))
            quake_env = float(smoothstep(0.01, 0.05, tf) * (1.0 - smoothstep(0.13, 0.25, tf)))
            quake = math.sin(tf * 78.0) * quake_env

            # Beat 2-3: Staged unfolding — legs thrust first, then torso & arms tear free, then head locks
            leg_u = float(smoothstep(0.11, 0.45, tf))
            torso_u = float(smoothstep(0.14, 0.50, tf))
            arm_u = float(smoothstep(0.16, 0.54, tf))
            head_u = float(smoothstep(0.06, 0.36, tf))
            ant_u = float(smoothstep(0.22, 0.62, tf))

            # Vertical vault curve: coil dip -> violent upward surge to +0.13 m apex -> drop to landing crouch
            rise_y_u = float(smoothstep(0.12, 0.46, tf))
            vault_arc = math.sin(math.pi * float(smoothstep(0.18, 0.72, tf)))
            land_w = math.sin(math.pi * float(smoothstep(0.64, 0.98, tf)))
            settle = math.exp(-8.0 * max(0.0, tf - 0.76)) * math.sin(24.0 * max(0.0, tf - 0.76)) * float(smoothstep(0.74, 0.80, tf)) * (1.0 - float(smoothstep(0.98, 1.09, tf)))

            # Weapon/carapace breach envelope (peaking as machine rips clear of sand at t ~ 0.42..0.52 s)
            breach = math.sin(math.pi * float(smoothstep(0.15, 0.69, tf)))
            # Mid-air sand-shake micro-twist (0.40..0.64 s)
            shake_env = float(smoothstep(0.36, 0.46, tf) * (1.0 - smoothstep(0.56, 0.68, tf)))
            shake = math.sin((tf - 0.36) * 34.0) * shake_env

            # Push-off leg extension during launch (0.13..0.44 s), tuck during mid-air apex (0.44..0.65 s)
            push_off = math.sin(math.pi * float(smoothstep(0.13, 0.45, tf)))
            air_tuck = math.sin(math.pi * float(smoothstep(0.42, 0.68, tf)))

            # Horizontal predatory forward surge out of the pit
            dx_body = 0.010 * quake + (0.014 * shake if not is_hp else 0.008 * shake)
            dy_body = (
                dy_buried * (1.0 - rise_y_u)
                - 0.036 * coil_w
                + 0.135 * vault_arc
                - 0.110 * land_w
                + 0.010 * settle
            )
            dz_body = -0.11 * (1.0 - rise_y_u) + 0.08 * vault_arc + 0.035 * land_w

            R_frame: Dict[str, np.ndarray] = {}
            for nm in bnames:
                if nm.startswith("Leg"):
                    u_b = leg_u
                elif nm == "Head":
                    u_b = head_u
                elif nm.startswith("Ant_"):
                    u_b = ant_u
                elif nm.startswith("Arm") or nm.startswith("Chin") or nm.startswith("Belly"):
                    u_b = arm_u
                else:
                    u_b = torso_u

                q_base = quat_slerp(q_start[nm], q_ident, u_b)
                R_extra = np.eye(3)

                if nm == "Body":
                    R_extra = rot_x(0.06 * coil_w - 0.10 * vault_arc + 0.08 * land_w) @ rot_z(0.035 * quake)
                elif nm == "Torso":
                    # Arch back aggressively while bursting clear, then absorb landing pitch forward
                    twist_y = (0.14 * shake) if not is_hp else (0.07 * shake)
                    R_extra = rot_x(0.08 * coil_w - 0.22 * breach + 0.14 * land_w - 0.03 * settle) @ rot_y(twist_y) @ rot_z(0.04 * quake)
                elif nm == "Head":
                    # Cyclops sensor snaps up early and stays target-locked during landing compression
                    R_extra = rot_x(-0.16 * coil_w + 0.14 * breach - 0.12 * land_w) @ rot_y(0.16 * quake - 0.10 * shake)
                elif nm.startswith("Leg"):
                    side_ch = "L" if nm.startswith("LegL") else "R"
                    s_sgn = 1.0 if side_ch == "L" else -1.0
                    # Slight L/R stagger (left foot reaches & plants 0.035 s ahead of right for lifelike mass!)
                    t_s = tf + (0.020 if side_ch == "L" else -0.015)
                    land_s = math.sin(math.pi * float(smoothstep(0.62, 0.96, t_s)))
                    tuck_s = math.sin(math.pi * float(smoothstep(0.40, 0.66, t_s)))
                    if nm.endswith("_Hip"):
                        R_extra = rot_x(0.32 * push_off - 0.36 * tuck_s - 0.36 * land_s) @ rot_z(s_sgn * (0.08 * breach + 0.05 * land_s))
                    elif nm.endswith("_Knee"):
                        R_extra = rot_x(-0.48 * push_off + 0.68 * tuck_s + 0.66 * land_s)
                    elif nm.endswith("_Hock"):
                        R_extra = rot_x(0.28 * push_off - 0.42 * tuck_s - 0.34 * land_s)
                    elif nm.endswith("_Foot"):
                        R_extra = rot_x(-0.22 * push_off + 0.18 * tuck_s + 0.04 * land_s)
                elif not is_hp:
                    # `st_blade`: massive hooked scythe arms rip outward & high through sand, then slam into cross-guard!
                    if nm in ("ArmL_Shoulder", "ArmR_Shoulder"):
                        s_sgn = 1.0 if "L" in nm else -1.0
                        R_extra = (
                            rot_x(-1.18 * breach - 0.24 * land_w + 0.05 * settle)
                            @ rot_z(s_sgn * (0.76 * breach - 0.16 * land_w + 0.08 * shake))
                        )
                    elif nm in ("ArmL_Elbow", "ArmR_Elbow"):
                        R_extra = rot_x(-0.48 * breach - 0.22 * land_w)
                    elif nm in ("ArmL_Wrist", "ArmR_Wrist"):
                        s_sgn = 1.0 if "L" in nm else -1.0
                        R_extra = rot_x(0.28 * breach - 0.14 * land_w) @ rot_z(s_sgn * 0.26 * breach)
                    elif nm in ("BellyArm_L", "BellyArm_R"):
                        s_sgn = 1.0 if "L" in nm else -1.0
                        R_extra = rot_x(-0.55 * breach - 0.25 * land_w) @ rot_y(s_sgn * 0.18 * shake)
                else:
                    # `st_harpooner`: pneumatic cannons clear the sand rim, rack level, aerials whip free!
                    if nm in ("ArmL_Upper", "ArmR_Upper"):
                        s_sgn = 1.0 if "L" in nm else -1.0
                        R_extra = rot_x(-0.24 * breach + 0.08 * land_w) @ rot_z(s_sgn * (0.28 * breach + 0.06 * land_w))
                    elif nm in ("ArmL_Forearm", "ArmR_Forearm"):
                        s_sgn = 1.0 if "L" in nm else -1.0
                        rack_kick = math.exp(-(((tf - 0.62) / 0.055) ** 2))
                        R_extra = rot_x(-0.36 * breach + 0.12 * land_w - 0.09 * rack_kick) @ rot_y(s_sgn * 0.14 * breach)
                    elif nm in ("Ant_L", "Ant_R"):
                        s_sgn = 1.0 if "L" in nm else -1.0
                        # Drag backward during upward vault, then snap forward with elastic whip oscillation
                        whip_drag = -0.68 * math.sin(math.pi * float(smoothstep(0.16, 0.56, tf)))
                        whip_osc = math.exp(-5.5 * max(0.0, tf - 0.48)) * math.sin(24.0 * max(0.0, tf - 0.48)) * float(smoothstep(0.45, 0.54, tf)) * (1.0 - float(smoothstep(0.96, 1.09, tf)))
                        R_extra = rot_x(whip_drag + 0.44 * whip_osc) @ rot_z(s_sgn * (0.14 * breach - 0.10 * whip_osc))
                    elif nm in ("ChinArm_L", "ChinArm_R"):
                        R_extra = rot_x(-0.42 * breach - 0.20 * land_w)

                R_frame[nm] = quat_mat(q_base) @ R_extra

            # Exact FK foot-plant ground lock during Beat 4 & Beat 5 (t >= 0.64 s) so claws kiss y = 0.000 m!
            if tf >= 0.64 and idx < n_f - 1:
                lock_w = float(smoothstep(0.64, 0.72, tf))
                ymin_now, _ = evaluate_rig_pose(
                    rig, R_frame, {"Body": np.array([dx_body, dy_body, dz_body])}, include_children=False
                )
                dy_body -= ymin_now * lock_w

            trs["Body"].append(body_rest + np.array([dx_body, dy_body, dz_body]))

            if is_hp:
                # Pneumatic breech pressure-check micro-cycle as cannons snap into combat lock (0.56..0.76 s)
                cock_l = math.exp(-(((tf - 0.60) / 0.045) ** 2))
                cock_r = math.exp(-(((tf - 0.66) / 0.045) ** 2))
                trs["BarbBone_L"].append(barb_l_rest + np.array([0.0, 0.0, 0.055 * cock_l]))
                trs["BarbBone_R"].append(barb_r_rest + np.array([0.0, 0.0, 0.055 * cock_r]))

            for nm in bnames:
                q = mat_quat(R_frame[nm])
                if rots[nm] and np.dot(rots[nm][-1], q) < 0:
                    q = -q
                rots[nm].append(q)

        # Exact lock to buried_idle at t=0.0 and upright combat rest at t=1.10 s!
        trs["Body"][0] = body_rest + np.array([0.0, dy_buried, 0.0])
        trs["Body"][-1] = body_rest.copy()
        if is_hp:
            trs["BarbBone_L"][0] = trs["BarbBone_L"][-1] = barb_l_rest.copy()
            trs["BarbBone_R"][0] = trs["BarbBone_R"][-1] = barb_r_rest.copy()
        for nm in bnames:
            rots[nm][0] = q_start[nm].copy()
            rots[nm][-1] = q_ident.copy() if np.dot(rots[nm][-1], q_ident) >= 0 else -q_ident.copy()

        tracks[rname] = (
            {nm: np.array(v, dtype=np.float32) for nm, v in rots.items()},
            {nm: np.array(v, dtype=np.float32) for nm, v in trs.items()},
        )
    return times, tracks


def make_ambush_bury_clip(rigs: List[Dict], buried_dy_map: Dict[str, float]):
    """5b. `ambush_bury` (1.30 s one-shot, 40 kf): tactical re-burrow from upright combat stance into `buried_idle`.
       Crouches, shuffles digitigrade claws to excavate a pit, folds scythes/cannons flush, and sinks to +0.08 m apex."""
    dur = 1.30
    n_f = 40
    times = np.linspace(0.0, dur, n_f, dtype=np.float32)
    tracks = {}
    for rig in rigs:
        rname = rig["name"]
        is_hp = rname == "st_harpooner"
        bnames = [b[0] for b in rig["bones"]]
        body_rest = np.array(rig["bones"][0][2], dtype=np.float64)
        dy_buried = buried_dy_map[rname]
        rots = {nm: [] for nm in bnames}
        trs = {"Body": []}

        R_end = _buried_base_rots(is_hp, 0.0)
        q_end = {nm: mat_quat(R_end.get(nm, np.eye(3))) for nm in bnames}
        q_ident = np.array([0.0, 0.0, 0.0, 1.0], dtype=np.float64)

        for t in times:
            tf = float(t)
            crouch_u = float(smoothstep(0.04, 0.42, tf))
            sink_u = float(smoothstep(0.28, 1.18, tf))
            fold_u = float(smoothstep(0.18, 1.14, tf))
            dig_env = float(smoothstep(0.20, 0.36, tf) * (1.0 - smoothstep(0.95, 1.16, tf)))
            dig_osc = math.sin((tf - 0.20) * 26.0) * dig_env

            dy = dy_buried * sink_u - 0.08 * crouch_u * (1.0 - sink_u)
            dx = 0.022 * dig_osc
            dz = -0.04 * sink_u
            trs["Body"].append(body_rest + np.array([dx, dy, dz]))

            for nm in bnames:
                q_base = quat_slerp(q_ident, q_end[nm], fold_u)
                R_extra = np.eye(3)
                if nm == "Body":
                    R_extra = rot_z(-0.07 * dig_osc)
                elif nm == "Torso":
                    R_extra = rot_y(0.09 * dig_osc)
                elif nm.startswith("Leg"):
                    s_sgn = 1.0 if nm.startswith("LegL") else -1.0
                    if nm.endswith("_Hip"):
                        R_extra = rot_x(0.24 * s_sgn * dig_osc) @ rot_z(s_sgn * 0.14 * dig_env)
                    elif nm.endswith("_Knee"):
                        R_extra = rot_x(-0.22 * s_sgn * dig_osc)
                q = mat_quat(quat_mat(q_base) @ R_extra)
                if rots[nm] and np.dot(rots[nm][-1], q) < 0:
                    q = -q
                rots[nm].append(q)

        trs["Body"][0] = body_rest.copy()
        trs["Body"][-1] = body_rest + np.array([0.0, dy_buried, 0.0])
        for nm in bnames:
            rots[nm][0] = q_ident.copy()
            rots[nm][-1] = q_end[nm].copy() if np.dot(rots[nm][-1], q_end[nm]) >= 0 else -q_end[nm].copy()

        tracks[rname] = (
            {nm: np.array(v, dtype=np.float32) for nm, v in rots.items()},
            {nm: np.array(v, dtype=np.float32) for nm, v in trs.items()},
        )
    return times, tracks


def make_blade_tornado_clip(rigs: List[Dict]):
    """7. `blade_tornado` (1.80 s one-shot, 109 kf @ 60 fps): special `st_blade` hip-hinge rotary cyclone!
       Beat 1 (0.00..0.24 s): Wide braced digitigrade crouch + counter-clockwise waist windup (+0.55 rad).
       Beat 2 (0.24..0.52 s): Explosive clockwise spin-up around the hip hinge (`Torso` local Y); hooked scythe
                              arms fling out wide horizontally in staggered cutting planes with razor edges
                              aligned forward into rotation.
       Beat 3 (0.52..1.34 s): Blistering full-RPM blade tornado (4 full 360-deg revolutions total, ~4.2 rev/s
                              peak, <= 26 deg/kf for rock-solid quaternion interpolation) while legs stay
                              FK-grounded at y = 0.000 m resisting torque.
       Beat 4 (1.34..1.80 s): Heavy hydraulic counter-torque brake, overshoot & damped recovery back to exact
                              combat stance (`4 * TAU === 0 mod 2*pi`)."""
    dur = 1.80
    n_f = 109
    times = np.linspace(0.0, dur, n_f, dtype=np.float32)
    tracks = {}

    # Pre-integrate smooth angular velocity profile omega(t) so total spin is EXACTLY -4 * TAU (clockwise from above)
    dt_step = dur / float(n_f - 1)
    omega_profile = np.zeros(n_f, dtype=np.float64)
    for i, t in enumerate(times):
        tf = float(t)
        # Smooth ramp up 0.22..0.48 s, full speed 0.48..1.32 s, ramp down 1.32..1.64 s
        ramp_up = float(smoothstep(0.22, 0.48, tf))
        ramp_dn = 1.0 - float(smoothstep(1.32, 1.64, tf))
        omega_profile[i] = ramp_up * ramp_dn

    # Trapezoidal cumulative integral normalized to exact 4 full revolutions (4 * TAU)
    cum = np.zeros(n_f, dtype=np.float64)
    for i in range(1, n_f):
        cum[i] = cum[i - 1] + 0.5 * (omega_profile[i - 1] + omega_profile[i]) * dt_step
    total_int = float(cum[-1])
    spin_angle_4rev = -(4.0 * TAU) * (cum / max(total_int, 1e-9))

    for rig in rigs:
        rname = rig["name"]
        is_hp = rname == "st_harpooner"
        bnames = [b[0] for b in rig["bones"]]
        body_rest = np.array(rig["bones"][0][2], dtype=np.float64)
        rots = {nm: [] for nm in bnames}
        trs = {"Body": []}
        q_ident = np.array([0.0, 0.0, 0.0, 1.0], dtype=np.float64)

        for idx, t in enumerate(times):
            tf = float(t)
            # Braced low stance envelope: drop in 0.00..0.24 s, hold through spin, rise 1.48..1.80 s
            brace = float(smoothstep(0.00, 0.24, tf) * (1.0 - smoothstep(1.48, 1.78, tf)))
            # Centrifugal spin intensity (0..1) following angular velocity
            spin_w = float(omega_profile[idx])
            # Counter-clockwise windup before spin-up (+0.55 rad peaking at t ~ 0.17 s)
            windup = math.sin(math.pi * float(smoothstep(0.00, 0.28, tf)))
            # Hydraulic brake overshoot & damped snap after spin stops (t ~ 1.54..1.78 s)
            brake_env = float(smoothstep(1.46, 1.56, tf) * (1.0 - smoothstep(1.70, 1.80, tf)))
            brake_osc = -0.20 * math.exp(-7.0 * max(0.0, tf - 1.54)) * math.sin(22.0 * max(0.0, tf - 1.54)) * brake_env

            # Total hip-hinge Y rotation: 4 revs for st_blade, 1 crisp perimeter sweep for st_harpooner
            if not is_hp:
                torso_yaw = spin_angle_4rev[idx] + 0.54 * windup + brake_osc
            else:
                torso_yaw = (spin_angle_4rev[idx] * 0.25) + 0.24 * windup + 0.4 * brake_osc

            # Gyroscopic micro-vibration & hydraulic stance pulse at high RPM
            vib_x = 0.011 * math.sin(tf * 56.0) * spin_w
            vib_z = 0.011 * math.cos(tf * 56.0) * spin_w
            dy_crouch = -0.14 * brace - 0.018 * spin_w * (0.5 + 0.5 * math.sin(tf * 32.0))

            R_frame: Dict[str, np.ndarray] = {nm: np.eye(3) for nm in bnames}
            # Lower pelvis stays firmly anchored forward, absorbing reactive torque tremor
            R_frame["Body"] = rot_x(0.06 * brace + 0.03 * spin_w) @ rot_z(0.025 * math.sin(tf * 42.0) * spin_w)
            # Torso rotates rapidly around the hip hinge (local Y), leaning slightly into the cyclone
            R_frame["Torso"] = rot_y(torso_yaw) @ rot_x(0.07 * spin_w - 0.08 * windup)

            # Wide, planted digitigrade stance anchoring the lower body solidly to the ground
            for side_ch, s_sgn in (("L", 1.0), ("R", -1.0)):
                leg_pulse = 0.03 * math.sin(tf * 32.0 + (0.0 if side_ch == "L" else math.pi)) * spin_w
                R_frame[f"Leg{side_ch}_Hip"] = rot_x(-0.42 * brace - leg_pulse) @ rot_z(s_sgn * (0.14 * brace + 0.03 * spin_w))
                R_frame[f"Leg{side_ch}_Knee"] = rot_x(0.76 * brace + 1.8 * leg_pulse)
                R_frame[f"Leg{side_ch}_Hock"] = rot_x(-0.36 * brace - 0.8 * leg_pulse)
                R_frame[f"Leg{side_ch}_Foot"] = rot_x(0.02 * brace) @ rot_z(-s_sgn * 0.14 * brace)

            if not is_hp:
                # `st_blade`: centrifugal twin-blade turbine!
                # Left scythe sweeps upper-chest plane, Right scythe sweeps waist plane;
                # Right wrist rotates ~180 deg around forearm axis so BOTH hooked edges lead clockwise!
                arm_ext = float(smoothstep(0.18, 0.44, tf) * (1.0 - smoothstep(1.38, 1.72, tf)))
                R_frame["Head"] = rot_x(0.16 * brace + 0.08 * spin_w)
                R_frame["ArmL_Shoulder"] = (
                    rot_z(1.42 * arm_ext + 0.25 * windup)
                    @ rot_x(-0.14 * arm_ext - 0.42 * windup)
                )
                R_frame["ArmL_Elbow"] = rot_x(-0.12 * arm_ext - 0.48 * windup)
                R_frame["ArmL_Wrist"] = rot_x(0.18 * arm_ext) @ rot_z(-0.12 * arm_ext)

                R_frame["ArmR_Shoulder"] = (
                    rot_z(-1.26 * arm_ext - 0.25 * windup)
                    @ rot_x(0.12 * arm_ext - 0.42 * windup)
                )
                R_frame["ArmR_Elbow"] = rot_x(-0.12 * arm_ext - 0.48 * windup)
                # Align Right hooked blade edge to lead into clockwise spin (-Z tangent)
                R_frame["ArmR_Wrist"] = rot_y(math.pi * arm_ext) @ rot_x(0.16 * arm_ext) @ rot_z(0.10 * arm_ext)

                # Tuck secondary chest grippers tight to core during spin
                R_frame["BellyArm_L"] = rot_x(-0.85 * brace)
                R_frame["BellyArm_R"] = rot_x(-0.85 * brace)
            else:
                # `st_harpooner`: braced 360-deg suppressing sweep
                arm_ext = float(smoothstep(0.18, 0.44, tf) * (1.0 - smoothstep(1.38, 1.72, tf)))
                R_frame["Head"] = rot_x(-0.06 * brace)
                R_frame["ArmL_Upper"] = rot_z(0.32 * arm_ext)
                R_frame["ArmR_Upper"] = rot_z(-0.32 * arm_ext)
                R_frame["ArmL_Forearm"] = rot_y(0.18 * arm_ext)
                R_frame["ArmR_Forearm"] = rot_y(-0.18 * arm_ext)
                R_frame["Ant_L"] = rot_z(-0.35 * spin_w) @ rot_x(-0.22 * spin_w)
                R_frame["Ant_R"] = rot_z(-0.35 * spin_w) @ rot_x(-0.22 * spin_w)

            # Exact FK ground lock on every frame so planted digitigrade claws kiss y = 0.000 m throughout spin!
            if 0 < idx < n_f - 1:
                ymin_now, _ = evaluate_rig_pose(
                    rig, R_frame, {"Body": np.array([vib_x, dy_crouch, vib_z])}, include_children=False
                )
                dy_crouch -= ymin_now

            trs["Body"].append(body_rest + np.array([vib_x, dy_crouch, vib_z]))

            for nm in bnames:
                q = mat_quat(R_frame[nm])
                if rots[nm] and np.dot(rots[nm][-1], q) < 0:
                    q = -q
                rots[nm].append(q)

        # Exact seamless lock to upright combat rest at t = 0.00 s and t = 1.80 s!
        trs["Body"][0] = body_rest.copy()
        trs["Body"][-1] = body_rest.copy()
        for nm in bnames:
            rots[nm][0] = q_ident.copy()
            rots[nm][-1] = q_ident.copy() if np.dot(rots[nm][-1], q_ident) >= 0 else -q_ident.copy()

        tracks[rname] = (
            {nm: np.array(v, dtype=np.float32) for nm, v in rots.items()},
            {nm: np.array(v, dtype=np.float32) for nm, v in trs.items()},
        )
    return times, tracks


def make_attack_clip(rigs: List[Dict]):
    """5. `attack` (1.20 s: `harpoon_fire_reel` launching HarpoonBarb_L + 4-segment TetherSeg_0..3 extension
       and motorized winch-back on `st_harpooner`; twin cross-slash lunge on `st_blade`!)."""
    dur = 1.20
    n_f = 41
    times = np.linspace(0.0, dur, n_f, dtype=np.float32)
    tracks = {}

    for rig in rigs:
        rname = rig["name"]
        is_hp = rname == "st_harpooner"
        bnames = [b[0] for b in rig["bones"]]
        bmap = {b[0]: np.array(b[2], dtype=np.float64) for b in rig["bones"]}
        rots = {nm: [] for nm in bnames}

        if is_hp:
            trs = {
                "Body": [],
                "BarbBone_L": [],
                "TetherSeg_0": [],
                "TetherSeg_1": [],
                "TetherSeg_2": [],
                "TetherSeg_3": [],
            }
            # Rest local translations for tether & barb bones:
            t0_rest = bmap["TetherSeg_0"] - bmap["Muzzle_L"]   # [0, 0, -0.30]
            t1_rest = bmap["TetherSeg_1"] - bmap["TetherSeg_0"] # [0, 0, +0.10]
            t2_rest = bmap["TetherSeg_2"] - bmap["TetherSeg_1"] # [0, 0, +0.10]
            t3_rest = bmap["TetherSeg_3"] - bmap["TetherSeg_2"] # [0, 0, +0.10]
            barb_rest = bmap["BarbBone_L"] - bmap["Muzzle_L"]  # [0, 0,  0.00]

            for t in times:
                tf = float(t)
                # Timeline (1.20 s):
                #   0.00..0.18 s: brace & lock target
                #   0.18..0.46 s: pneumatic launch! Barb rockets +4.60 m along +Z, tether whips taut
                #   0.46..0.66 s: barb embeds at +4.60 m, winch locks tension
                #   0.66..1.08 s: high-torque reel-in drags barb & cable back into Muzzle_L
                #   1.08..1.20 s: breech re-cock settle
                launch = float(smoothstep(0.18, 0.44, tf))
                reel = float(smoothstep(0.64, 1.06, tf))
                ext_frac = launch * (1.0 - reel)
                dist_z = 4.60 * ext_frac  # +4.60 m harpoon reach in front of Muzzle_L!

                recoil = math.exp(-(((tf - 0.21) / 0.055) ** 2))
                winch_pull = float(smoothstep(0.60, 0.72, tf) * (1.0 - smoothstep(0.98, 1.12, tf)))

                trs["Body"].append(bmap["Body"] + np.array([
                    0.0,
                    -0.055 * float(smoothstep(0.05, 0.20, tf) * (1.0 - smoothstep(1.00, 1.18, tf))),
                    -0.065 * recoil - 0.050 * winch_pull,
                ]))
                # Barb projectile flies forward along +Z with tiny ballistic drop, then reels straight home
                barb_drop = -0.06 * (ext_frac ** 2) * (1.0 - winch_pull)
                trs["BarbBone_L"].append(barb_rest + np.array([0.0, barb_drop, dist_z]))

                # TetherSeg_0..3 smoothly bridge Muzzle_L [0,0,0] -> Barb tail eye [0, barb_drop, dist_z - 0.72]
                if ext_frac > 0.02:
                    w_out = float(smoothstep(0.02, 0.15, ext_frac))
                    cable_len = max(0.30, dist_z - 0.70)
                    whip = 0.035 * math.sin(tf * 34.0) * ext_frac * (1.0 - winch_pull)
                    p0 = t0_rest * (1.0 - w_out)
                    seg_d = cable_len / 3.0
                    p1 = t1_rest * (1.0 - w_out) + np.array([0.0, 0.4 * barb_drop + whip, seg_d]) * w_out
                    p2 = t2_rest * (1.0 - w_out) + np.array([0.0, 0.4 * barb_drop - 0.7 * whip, seg_d]) * w_out
                    p3 = t3_rest * (1.0 - w_out) + np.array([0.0, 0.2 * barb_drop + 0.3 * whip, seg_d]) * w_out
                else:
                    p0, p1, p2, p3 = t0_rest.copy(), t1_rest.copy(), t2_rest.copy(), t3_rest.copy()
                trs["TetherSeg_0"].append(p0)
                trs["TetherSeg_1"].append(p1)
                trs["TetherSeg_2"].append(p2)
                trs["TetherSeg_3"].append(p3)

                R = {nm: np.eye(3) for nm in bnames}
                brace = float(smoothstep(0.04, 0.18, tf) * (1.0 - smoothstep(1.02, 1.18, tf)))
                R["Torso"] = rot_x(0.08 * brace - 0.11 * recoil - 0.14 * winch_pull) @ rot_y(0.07 * recoil)
                R["Head"] = rot_x(-0.06 * brace + 0.09 * winch_pull)
                R["ArmL_Upper"] = rot_x(-0.14 * recoil - 0.10 * winch_pull)
                R["ArmL_Forearm"] = rot_x(-0.12 * recoil + 0.05 * brace)
                R["ArmR_Forearm"] = rot_x(0.04 * brace)
                R["ChinArm_L"] = rot_x(-0.35 * winch_pull)
                R["ChinArm_R"] = rot_x(-0.35 * winch_pull)
                for side_ch in ("L", "R"):
                    R[f"Leg{side_ch}_Hip"] = rot_x(-0.12 * brace - 0.08 * winch_pull)
                    R[f"Leg{side_ch}_Knee"] = rot_x(0.24 * brace + 0.14 * winch_pull)
                    R[f"Leg{side_ch}_Hock"] = rot_x(-0.12 * brace - 0.06 * winch_pull)

                for nm in bnames:
                    q = mat_quat(R[nm])
                    if rots[nm] and np.dot(rots[nm][-1], q) < 0:
                        q = -q
                    rots[nm].append(q)

            for k_tr in trs:
                trs[k_tr][0] = trs[k_tr][-1] = trs[k_tr][0].copy()
        else:
            # `st_blade`: Ferocious 1.20 s twin hooked cross-slash lunge!
            trs = {"Body": []}
            for t in times:
                tf = float(t)
                windup = float(smoothstep(0.00, 0.26, tf) * (1.0 - smoothstep(0.28, 0.46, tf)))
                slash_r = float(smoothstep(0.26, 0.46, tf) * (1.0 - smoothstep(0.68, 1.05, tf)))
                wind_l = float(smoothstep(0.24, 0.52, tf) * (1.0 - smoothstep(0.56, 0.74, tf)))
                slash_l = float(smoothstep(0.54, 0.74, tf) * (1.0 - smoothstep(0.92, 1.16, tf)))
                lunge = float(smoothstep(0.24, 0.52, tf) * (1.0 - smoothstep(0.88, 1.18, tf)))

                trs["Body"].append(bmap["Body"] + np.array([
                    0.0,
                    0.03 * windup - 0.095 * lunge,
                    -0.10 * windup + 0.38 * lunge,
                ]))
                R = {nm: np.eye(3) for nm in bnames}
                R["Body"] = rot_x(0.14 * lunge - 0.08 * windup)
                R["Torso"] = (
                    rot_x(-0.18 * windup + 0.28 * lunge)
                    @ rot_y(0.32 * windup - 0.38 * slash_r + 0.42 * slash_l)
                )
                R["Head"] = rot_x(-0.18 * lunge)
                # Right hooked blade overhead windup -> diagonal cross-slash!
                R["ArmR_Shoulder"] = rot_x(-2.15 * windup - 0.55 * slash_r) @ rot_z(-0.35 * windup + 0.42 * slash_r)
                R["ArmR_Elbow"] = rot_x(-0.55 * windup - 0.15 * slash_r)
                R["ArmR_Wrist"] = rot_x(0.35 * slash_r)
                # Left hooked blade follow-up cross-slash!
                R["ArmL_Shoulder"] = rot_x(-2.05 * wind_l - 0.58 * slash_l) @ rot_z(0.35 * wind_l - 0.44 * slash_l)
                R["ArmL_Elbow"] = rot_x(-0.55 * wind_l - 0.15 * slash_l)
                R["ArmL_Wrist"] = rot_x(0.35 * slash_l)
                R["BellyArm_L"] = rot_x(-0.45 * lunge)
                R["BellyArm_R"] = rot_x(-0.45 * lunge)

                for side_ch in ("L", "R"):
                    R[f"Leg{side_ch}_Hip"] = rot_x(-0.24 * lunge)
                    R[f"Leg{side_ch}_Knee"] = rot_x(0.46 * lunge)
                    R[f"Leg{side_ch}_Hock"] = rot_x(-0.22 * lunge)

                for nm in bnames:
                    q = mat_quat(R[nm])
                    if rots[nm] and np.dot(rots[nm][-1], q) < 0:
                        q = -q
                    rots[nm].append(q)

            trs["Body"][-1] = trs["Body"][0].copy()

        q_id = np.array([0.0, 0.0, 0.0, 1.0], dtype=np.float64)
        for nm in bnames:
            rots[nm][0] = q_id.copy()
            rots[nm][-1] = q_id.copy() if np.dot(rots[nm][-1], q_id) >= 0 else -q_id.copy()

        tracks[rname] = (
            {nm: np.array(v, dtype=np.float32) for nm, v in rots.items()},
            {nm: np.array(v, dtype=np.float32) for nm, v in trs.items()},
        )
    return times, tracks


# ==============================================================================
# glTF 2.0 Assembly & Verification
# ==============================================================================

def _emit_skinned_mesh(g: GlbBuilder, meshes: List[Dict], mname: str, mesh_tuple) -> int:
    P, N, UV, JT, WT, TRI = mesh_tuple
    idx_dt = np.uint16 if len(P) < 65536 else np.uint32
    attrs = {
        "POSITION":   g.acc(P, "VEC3", 34962, minmax=True),
        "NORMAL":     g.acc(N, "VEC3", 34962),
        "TEXCOORD_0": g.acc(UV, "VEC2", 34962),
        "JOINTS_0":   g.acc(JT, "VEC4", 34962),
        "WEIGHTS_0":  g.acc(WT, "VEC4", 34962, normalized=True),
    }
    midx = len(meshes)
    meshes.append({
        "name": mname,
        "primitives": [{
            "attributes": attrs,
            "indices": g.acc(TRI.reshape(-1).astype(idx_dt), "SCALAR", 34963),
            "material": 0,
        }],
    })
    return midx


def main() -> None:
    print("=== Building Autonomous Ancient Stalker Rigs (godot/data/mechs/stalker_rigs.glb) ===")
    alb_jpg, nrm_jpg, mr_jpg, emi_jpg = build_stalker_atlas()

    rigs = [build_st_harpooner(), build_st_blade()]

    # Calibrate exact buried_idle +0.080 m proud apex for both Stalkers
    buried_dy_map = {
        "st_harpooner": calibrate_buried_body_dy(rigs[0], True),
        "st_blade":     calibrate_buried_body_dy(rigs[1], False),
    }

    g = GlbBuilder("godot/tools/build_stalker_rigs.py")
    g.j["images"] = [
        {"bufferView": g.view(alb_jpg), "mimeType": "image/jpeg", "name": "stalker_albedo"},
        {"bufferView": g.view(nrm_jpg), "mimeType": "image/jpeg", "name": "stalker_normal"},
        {"bufferView": g.view(mr_jpg),  "mimeType": "image/jpeg", "name": "stalker_orm"},
        {"bufferView": g.view(emi_jpg), "mimeType": "image/jpeg", "name": "stalker_emissive"},
    ]
    g.j["samplers"] = [{"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497}]
    g.j["textures"] = [{"sampler": 0, "source": i} for i in range(4)]
    g.j["materials"] = [{
        "name": "StalkerEnamelScouredPBR",
        "pbrMetallicRoughness": {
            "baseColorTexture": {"index": 0},
            "metallicRoughnessTexture": {"index": 2},
            "metallicFactor": 1.0,
            "roughnessFactor": 1.0,
        },
        "normalTexture": {"index": 1, "scale": 1.0},
        "occlusionTexture": {"index": 2},
        "emissiveTexture": {"index": 3},
        "emissiveFactor": [1.6, 1.6, 1.6],
        "doubleSided": False,
    }]

    nodes: List[Dict] = []
    meshes: List[Dict] = []
    skins: List[Dict] = []
    root_indices: List[int] = []
    bone_node_map: Dict[Tuple[str, str], int] = {}

    for rig in rigs:
        rname = rig["name"]
        bones = rig["bones"]
        bidx = {b[0]: i for i, b in enumerate(bones)}
        jpos = [np.array(b[2], dtype=np.float64) for b in bones]

        root_i = len(nodes)
        root_indices.append(root_i)
        nodes.append({"name": rname, "translation": [0.0, 0.0, 0.0], "children": []})

        joint_node_indices: List[int] = []
        for i, (bname, pa_nm, _) in enumerate(bones):
            rel_t = jpos[i] if pa_nm is None else (jpos[i] - jpos[bidx[pa_nm]])
            nd_i = len(nodes)
            joint_node_indices.append(nd_i)
            bone_node_map[(rname, bname)] = nd_i
            nodes.append({
                "name": bname,
                "translation": [round(float(x), 6) for x in rel_t],
                "rotation": [0.0, 0.0, 0.0, 1.0],
            })
        for i, (_, pa_nm, _) in enumerate(bones):
            if pa_nm is None:
                nodes[root_i]["children"].append(joint_node_indices[i])
            else:
                nodes[joint_node_indices[bidx[pa_nm]]].setdefault("children", []).append(joint_node_indices[i])

        ibm = np.zeros((len(bones), 4, 4), dtype=np.float32)
        for i in range(len(bones)):
            m4 = np.eye(4, dtype=np.float32)
            m4[:3, 3] = -jpos[i].astype(np.float32)
            ibm[i] = m4.T
        skin_i = len(skins)
        skins.append({
            "name": f"{rname}_Skeleton",
            "joints": joint_node_indices,
            "skeleton": joint_node_indices[0],
            "inverseBindMatrices": g.acc(ibm.reshape(-1, 16), "MAT4"),
        })

        main_midx = _emit_skinned_mesh(g, meshes, f"{rname}_Mesh", rig["main_mesh"])
        mnode_i = len(nodes)
        nodes.append({"name": f"{rname}_Mesh", "mesh": main_midx, "skin": skin_i})
        nodes[root_i]["children"].append(mnode_i)

        c_tris = 0
        c_names = []
        for cname, cmesh in rig["child_meshes"]:
            cm_i = _emit_skinned_mesh(g, meshes, cname, cmesh)
            cn_i = len(nodes)
            nodes.append({"name": cname, "mesh": cm_i, "skin": skin_i})
            nodes[root_i]["children"].append(cn_i)
            c_tris += len(cmesh[5])
            c_names.append(f"{cname}({len(cmesh[5])}t)")

        P = rig["main_mesh"][0]
        bmin, bmax = P.min(axis=0), P.max(axis=0)
        tot_t = len(rig["main_mesh"][5]) + c_tris
        _, ymax_buried = evaluate_rig_pose(
            rig, _buried_base_rots(rname == "st_harpooner", 0.0),
            {"Body": np.array([0.0, buried_dy_map[rname], 0.0])}, include_children=True
        )
        assert abs(bmin[1]) < 1e-4, f"{rname} feet not grounded (y_min={bmin[1]:.5f})!"
        assert 1.88 <= bmax[1] <= 1.96, f"{rname} height {bmax[1]:.3f} m outside ~1.90-1.92 m spec!"
        assert 0.070 <= ymax_buried <= 0.090, f"{rname} buried_idle apex {ymax_buried:.3f} m != +0.080 m!"
        extra_s = f" | children: {', '.join(c_names)}" if c_names else ""
        print(
            f"  {rname:<14} | {tot_t:5d} tris | x=[{bmin[0]:+.2f},{bmax[0]:+.2f}]m | "
            f"y=[{bmin[1]:+.4f},{bmax[1]:+.3f}]m | z=[{bmin[2]:+.2f},{bmax[2]:+.2f}]m | "
            f"buried_apex={ymax_buried:+.3f}m{extra_s}"
        )

    # Emit all 6 animations (5 original + ambush_bury)
    ambush_rise_data = make_ambush_rise_clip(rigs, buried_dy_map)
    # Audit ambush_rise kinematics (vault peak & FK-grounded foot-plant contact)
    ar_times, ar_trk_map = ambush_rise_data
    for rig in rigs:
        rname = rig["name"]
        ar_rots, ar_trs = ar_trk_map[rname]
        body_rest = np.array(rig["bones"][0][2], dtype=np.float64)
        peak_ymax = -1e9
        plant_ymins = []
        for fi, tf in enumerate(ar_times):
            rm = {bn: quat_mat(ar_rots[bn][fi]) for bn in ar_rots}
            dt_b = ar_trs["Body"][fi].astype(np.float64) - body_rest
            ymn, ymx = evaluate_rig_pose(rig, rm, {"Body": dt_b}, include_children=False)
            peak_ymax = max(peak_ymax, ymx)
            if 0.72 <= float(tf) <= 0.96:
                plant_ymins.append(ymn)
        max_plant_err = max(abs(v) for v in plant_ymins) if plant_ymins else 0.0
        assert peak_ymax >= 1.96, f"{rname} ambush_rise vault apex too low ({peak_ymax:.3f} m)"
        assert max_plant_err < 0.005, f"{rname} ambush_rise foot-plant drift ({max_plant_err:.4f} m)"
        print(f"  [audit] {rname:<12} ambush_rise vault_apex={peak_ymax:.3f}m | foot_plant_err={max_plant_err:.4f}m")

    blade_tornado_data = make_blade_tornado_clip(rigs)
    bt_times, bt_trk_map = blade_tornado_data
    for rig in rigs:
        rname = rig["name"]
        bt_rots, bt_trs = bt_trk_map[rname]
        body_rest = np.array(rig["bones"][0][2], dtype=np.float64)
        max_foot_err = 0.0
        max_torso_deg = 0.0
        t_quats = bt_rots["Torso"]
        for fi in range(len(bt_times)):
            rm = {bn: quat_mat(bt_rots[bn][fi]) for bn in bt_rots}
            dt_b = bt_trs["Body"][fi].astype(np.float64) - body_rest
            ymn, _ = evaluate_rig_pose(rig, rm, {"Body": dt_b}, include_children=False)
            max_foot_err = max(max_foot_err, abs(ymn))
            if fi > 0:
                dot_q = min(1.0, abs(float(np.dot(t_quats[fi - 1], t_quats[fi]))))
                max_torso_deg = max(max_torso_deg, math.degrees(2.0 * math.acos(dot_q)))
        assert max_foot_err < 0.005, f"{rname} blade_tornado foot drift ({max_foot_err:.4f} m)"
        assert max_torso_deg < 45.0, f"{rname} blade_tornado step too coarse ({max_torso_deg:.1f} deg/kf)"
        print(f"  [audit] {rname:<12} blade_tornado max_step={max_torso_deg:.1f}deg/kf | foot_plant_err={max_foot_err:.4f}m")

    clip_defs = [
        ("idle",          make_idle_clip(rigs),                          True,  0.00),
        ("walk",          make_walk_clip(rigs),                          True,  1.80),
        ("buried_idle",   make_buried_idle_clip(rigs, buried_dy_map),    True,  0.00),
        ("ambush_rise",   ambush_rise_data,                              False, 0.00),
        ("ambush_bury",   make_ambush_bury_clip(rigs, buried_dy_map),    False, 0.00),
        ("attack",        make_attack_clip(rigs),                        False, 0.00),
        ("blade_tornado", blade_tornado_data,                            False, 0.00),
    ]
    animations = []
    for cname, (times, trk_map), is_loop, spd in clip_defs:
        t_acc = g.acc(times, "SCALAR", minmax=True)
        samplers, channels = [], []
        for rig in rigs:
            rname = rig["name"]
            rots_d, trs_d = trk_map[rname]
            for bname, tr_arr in trs_d.items():
                p_acc = g.acc(tr_arr, "VEC3", minmax=True)
                samplers.append({"input": t_acc, "output": p_acc, "interpolation": "LINEAR"})
                channels.append({
                    "sampler": len(samplers) - 1,
                    "target": {"node": bone_node_map[(rname, bname)], "path": "translation"},
                })
            for bname, q_arr in rots_d.items():
                q_acc = g.acc(q_arr, "VEC4")
                samplers.append({"input": t_acc, "output": q_acc, "interpolation": "LINEAR"})
                channels.append({
                    "sampler": len(samplers) - 1,
                    "target": {"node": bone_node_map[(rname, bname)], "path": "rotation"},
                })
        ext = {"loop": is_loop, "speed_mps": spd}
        if cname == "attack":
            ext["st_harpooner_mode"] = "harpoon_fire_reel"
            ext["st_blade_mode"] = "twin_cross_slash"
        elif cname == "ambush_rise":
            ext["beats_sec"] = {"quake": 0.02, "breach": 0.14, "flare": 0.44, "plant": 0.70, "lock": 1.10}
        elif cname == "blade_tornado":
            ext["st_blade_mode"] = "hip_hinge_cyclone_4rev"
            ext["revolutions"] = 4
            ext["beats_sec"] = {"windup": 0.00, "spin_up": 0.24, "full_rpm": 0.52, "brake": 1.34, "lock": 1.80}
        animations.append({
            "name": cname,
            "samplers": samplers,
            "channels": channels,
            "extras": ext,
        })

    g.j["nodes"] = nodes
    g.j["meshes"] = meshes
    g.j["skins"] = skins
    g.j["animations"] = animations
    g.j["scenes"] = [{"name": "StalkerRigs", "nodes": root_indices}]
    g.j["scene"] = 0

    glb_bytes = g.to_bytes()
    mib = len(glb_bytes) / (1024.0 * 1024.0)
    assert mib <= 2.50, f"stalker_rigs.glb size {mib:.3f} MiB exceeds 2.50 MiB limit!"

    OUT_GLB.parent.mkdir(parents=True, exist_ok=True)
    OUT_GLB.write_bytes(glb_bytes)
    print(f"[OK] Wrote {OUT_GLB.relative_to(REPO_ROOT).as_posix()} ({mib:.3f} MiB, {len(animations)} clips).")


if __name__ == "__main__":
    main()
