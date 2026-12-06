"""Godot-Native 1K PBR General-Population Frontier & Martial Hairstyles Builder (`hairstyles_frontier_native.py`).

Builds 14 sculpted, skull-fitted, tintable 1K PBR hairstyles (7 Female + 7 Male) inspired by
frontier/wasteland/martial silhouettes:
  - Exact skull-fitted ellipsoidal scalp domes measured directly from the active MPFB head mesh (`gc.CO`)
    with zero temple poke-through and zero floating helmet gap
  - Smooth 6-point quadratic/cubic Bezier hair-card ribbons (zero sharp elbows!)
  - Eye-clearing wispy bangs, lush overlapping hair-curtain shells, sagittal mohawks, and hair-tied ponytails
"""
from __future__ import annotations

import json
import math
import os
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Tuple

import numpy as np

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
GODOT_CHAR = GODOT_DIR / "data" / "characters"

for p in (str(HERE), str(CHAR_TOOLS)):
    if p not in sys.path:
        sys.path.insert(0, p)

import garments.core as gc
from compiler import compile_godot_garment, register_palette
from garments.core import Part, set_body, head_frame
from garments.paint import P

register_palette({
    "gp_hair_neutral": "#EAECEF",
    "gp_hair_stubble": "#B5BCC5",
})

P_HAIR = P("gp_hair_neutral", 0.14, fabric="cloth.silk")
P_STUBBLE = P("gp_hair_stubble", 0.22, fabric="cloth.wool")


def _bezier(p0: np.ndarray, p1: np.ndarray, p2: np.ndarray, n: int = 6) -> List[np.ndarray]:
    """Smooth quadratic Bezier curve with `n` points (eliminates sharp angular kinks)."""
    pts: List[np.ndarray] = []
    for i in range(n):
        t = i / float(max(1, n - 1))
        mt = 1.0 - t
        pts.append((mt * mt) * p0 + (2.0 * mt * t) * p1 + (t * t) * p2)
    return pts


def _bezier3(p0: np.ndarray, p1: np.ndarray, p2: np.ndarray, p3: np.ndarray, n: int = 7) -> List[np.ndarray]:
    """Smooth cubic Bezier curve with `n` points."""
    pts: List[np.ndarray] = []
    for i in range(n):
        t = i / float(max(1, n - 1))
        mt = 1.0 - t
        pts.append((mt**3) * p0 + 3.0 * (mt**2) * t * p1 + 3.0 * mt * (t**2) * p2 + (t**3) * p3)
    return pts


class SkullFit:
    """Exact cranium frame measured directly from the active MPFB head mesh (`gc.CO`)."""

    def __init__(self) -> None:
        a, b, up, bk, left = head_frame()
        fwd = -bk

        V = gc.CO
        d = V - a
        lx = d @ left
        ly = d @ fwd
        lz = d @ up

        crown_top = float(lz.max())
        mid = (lz > 0.42 * crown_top) & (lz < 0.78 * crown_top) & (np.abs(lx) < 0.13)
        cx = 0.5 * float(lx[mid].min() + lx[mid].max())
        cy_back = float(ly[mid].min())
        fhd = (lz > 0.62 * crown_top) & (lz < 0.82 * crown_top) & (np.abs(lx) < 0.05)
        cy_front = float(ly[fhd].max())
        cy = 0.5 * (cy_back + cy_front)

        self.a = a
        self.up = up
        self.fwd = fwd
        self.left = left
        self.crown_top = crown_top
        self.cz = 0.46 * crown_top
        self.center = a + left * cx + fwd * cy + up * self.cz
        # Slightly generous parietal clearance (+3%) so zero temple skin pokes through!
        self.rx = 0.5 * float(lx[mid].max() - lx[mid].min()) * 1.03
        self.ry = 0.5 * (cy_front - cy_back) * 1.02
        self.rz = (crown_top - self.cz) * 1.03

    def pt(self, el: float, phi: float, pad: float = 0.010) -> np.ndarray:
        se = math.sin(el)
        ce = math.cos(el)
        return (
            self.center
            + self.left * (math.cos(phi) * se * (self.rx + pad))
            + self.fwd * (math.sin(phi) * se * (self.ry + pad))
            + self.up * (ce * (self.rz + pad))
        )

    def nrm(self, el: float, phi: float) -> np.ndarray:
        v = (
            self.left * (math.cos(phi) * math.sin(el))
            + self.fwd * (math.sin(phi) * math.sin(el))
            + self.up * math.cos(el)
        )
        return v / max(float(np.linalg.norm(v)), 1e-6)


def _scalp_cap(
    name: str,
    sk: SkullFit,
    paint: Any = P_HAIR,
    pad: float = 0.011,
    el_front: float = 0.34 * math.pi,
    el_side: float = 0.52 * math.pi,
    el_back: float = 0.68 * math.pi,
) -> Part:
    """100% sealed cranium-fitted scalp dome (zero crown hole, zero temple poke-through)."""
    n_r, n_c = 14, 36
    Q = np.zeros((n_r, n_c, 3), dtype=np.float64)
    for ri in range(n_r):
        t = ri / float(n_r - 1)
        for ci in range(n_c):
            phi = 2.0 * math.pi * (ci / float(n_c))
            sf = math.sin(phi)
            if sf >= 0.0:
                el_max = el_side * (1.0 - sf) + el_front * sf
            else:
                el_max = el_side * (1.0 + sf) + el_back * (-sf)
            el = 0.015 + (el_max - 0.015) * t
            p_eff = pad * (1.0 - 0.40 * (t ** 3))
            Q[ri, ci] = sk.pt(el, phi, pad=p_eff)
    pt = Part(name, Q, True, ["body"] * n_r, paint, rigid_joint="Head", role="band")
    pt.no_conform = True
    return pt


def _hair_curtain(
    name: str,
    sk: SkullFit,
    phi_start_deg: float,
    phi_end_deg: float,
    drop_m: float,
    flare_m: float = 0.022,
    pad_top: float = 0.012,
    jag_amp: float = 0.022,
    jag_freq: float = 11.0,
    el_start: float = 0.14 * math.pi,
) -> Part:
    """Continuous skull-hugging hair-curtain shell that drapes smoothly from crown down over ears/nape."""
    n_r, n_c = 14, 36
    Q = np.zeros((n_r, n_c, 3), dtype=np.float64)
    phis = np.linspace(math.radians(phi_start_deg), math.radians(phi_end_deg), n_c)
    for ci, phi in enumerate(phis):
        sf, cf = math.sin(phi), math.cos(phi)
        p_eq = sk.pt(0.50 * math.pi, phi, pad=pad_top + 0.005)
        out_dir = sk.left * cf + sk.fwd * sf
        out_dir /= max(float(np.linalg.norm(out_dir)), 1e-6)
        jag = jag_amp * (0.5 + 0.5 * math.sin(jag_freq * phi + 0.9))
        for ri in range(n_r):
            u = ri / float(n_r - 1)
            if u < 0.42:
                t = u / 0.42
                el = el_start + (0.50 * math.pi - el_start) * t
                p = sk.pt(el, phi, pad=pad_top + 0.004 * t)
            else:
                t = (u - 0.42) / 0.58
                wave = 0.004 * math.sin(14.0 * phi + 3.0 * t) * t
                p = p_eq - sk.up * ((drop_m + jag) * t) + out_dir * (flare_m * (t ** 1.35) + wave)
            Q[ri, ci] = p
    pt = Part(name, Q, False, ["body"] * n_r, P_HAIR, rigid_joint="Head")
    pt.no_conform = True
    return pt


def _hair_ribbon(
    name: str,
    pts: List[np.ndarray],
    w0: float,
    w1: float,
    thick: float,
    normal_hint: np.ndarray,
    paint: Any = P_HAIR,
) -> Part:
    """Flat tapered blade-like hair-card ribbon (wide & thin, pointed tip)."""
    arr = np.asarray(pts, dtype=np.float64)
    n_r = len(arr)
    n_c = 8
    nh = normal_hint / max(float(np.linalg.norm(normal_hint)), 1e-6)
    Q = np.zeros((n_r, n_c, 3), dtype=np.float64)
    angs = np.linspace(0.0, 2.0 * math.pi, n_c, endpoint=False)
    for ri in range(n_r):
        u = ri / float(max(1, n_r - 1))
        t_vec = arr[min(ri + 1, n_r - 1)] - arr[max(ri - 1, 0)]
        t_vec /= max(float(np.linalg.norm(t_vec)), 1e-6)
        side = np.cross(t_vec, nh)
        if np.linalg.norm(side) < 1e-4:
            side = np.cross(t_vec, np.array([1.0, 0.0, 0.0]))
        side /= max(float(np.linalg.norm(side)), 1e-6)
        norm = np.cross(side, t_vec)
        norm /= max(float(np.linalg.norm(norm)), 1e-6)
        w = w0 * (1.0 - u) + w1 * u
        th = thick * (1.0 - 0.78 * u)
        for ci, an in enumerate(angs):
            Q[ri, ci] = arr[ri] + side * (math.cos(an) * w) + norm * (math.sin(an) * th)
    pt = Part(name, Q, True, ["body"] * n_r, paint, rigid_joint="Head")
    pt.no_conform = True
    return pt


def _bang_cards(
    prefix: str,
    sk: SkullFit,
    n_cards: int = 12,
    drop_m: float = 0.022,
    part_center: bool = False,
    choppy: bool = True,
    pad: float = 0.012,
) -> List[Part]:
    """Eye-clearing wispy brow bangs curving smoothly over the forehead."""
    parts: List[Part] = []
    for i in range(n_cards):
        u = (i / float(max(1, n_cards - 1))) * 2.0 - 1.0  # -1 (right) .. +1 (left)
        if part_center and abs(u) < 0.18:
            continue
        phi = math.pi * 0.5 - u * 0.34 * math.pi
        p0 = sk.pt(0.14 * math.pi, phi, pad=pad * 0.85)
        p1 = sk.pt(0.32 * math.pi, phi, pad=pad + 0.004)
        p2 = sk.pt(0.40 * math.pi, phi, pad=pad + 0.007)
        # Slightly longer at outer temples, shorter at center brow so eyes stay 100% clear!
        temple_bonus = 0.018 * (abs(u) ** 1.4)
        tj = (0.008 * ((i % 3) - 1)) if choppy else 0.0
        sweep = sk.left * (-math.copysign(0.014, u) if part_center else 0.0)
        p3 = p2 - sk.up * (drop_m + temple_bonus + tj) + sk.fwd * 0.004 + sweep
        nh = sk.nrm(0.38 * math.pi, phi)
        parts.append(_hair_ribbon(f"{prefix}_{i}", _bezier3(p0, p1, p2, p3, 6), 0.018, 0.0025, 0.0042, nh))
    return parts


def _layered_overcards(
    prefix: str,
    sk: SkullFit,
    phi_start_deg: float,
    phi_end_deg: float,
    n_cards: int,
    drop_m: float,
    flare_m: float = 0.024,
    pad: float = 0.015,
) -> List[Part]:
    """Overlapping choppy exterior hair-card ribbons draped over a curtain shell."""
    parts: List[Part] = []
    phis = np.linspace(math.radians(phi_start_deg), math.radians(phi_end_deg), n_cards)
    for i, phi in enumerate(phis):
        sf, cf = math.sin(phi), math.cos(phi)
        out_dir = sk.left * cf + sk.fwd * sf
        out_dir /= max(float(np.linalg.norm(out_dir)), 1e-6)
        p0 = sk.pt(0.16 * math.pi, phi, pad=pad * 0.85)
        p1 = sk.pt(0.46 * math.pi, phi, pad=pad + 0.005)
        dj = drop_m * (0.85 + 0.25 * ((i % 3) / 2.0))
        p2 = p1 - sk.up * (dj * 0.52) + out_dir * (flare_m * 0.55)
        p3 = p1 - sk.up * dj + out_dir * flare_m
        parts.append(_hair_ribbon(f"{prefix}_{i}", _bezier3(p0, p1, p2, p3, 6), 0.022, 0.0028, 0.0045, out_dir))
    return parts


def _mohawk_crest(
    prefix: str,
    sk: SkullFit,
    n_spikes: int = 16,
    height_m: float = 0.105,
    fan_lat: float = 0.014,
) -> List[Part]:
    """Sagittal punk mohawk crest: forehead -> crown -> nape (outward/backward, never through face)."""
    parts: List[Part] = []
    for i in range(n_spikes):
        u = i / float(n_spikes - 1)
        theta = math.radians(-28.0 + 136.0 * u)
        d = sk.up * math.cos(theta) - sk.fwd * math.sin(theta)
        el = abs(theta)
        phi = (0.5 * math.pi) if theta < 0.0 else (-0.5 * math.pi)
        base = sk.pt(el, phi, pad=0.003)
        ht = height_m * (0.70 + 0.34 * math.sin(math.pi * (0.15 + 0.78 * u)))
        for side_s in (-1.0, 0.0, 1.0):
            if side_s != 0.0 and (i % 2 == 1):
                continue
            lat = sk.left * (side_s * fan_lat)
            mid = base + d * (ht * 0.52) + lat * 0.75
            tip = base + d * ht + lat * 1.45 - sk.fwd * (0.012 * u)
            parts.append(_hair_ribbon(f"{prefix}_{i}_{int(side_s+1)}", _bezier(base, mid, tip, 5), 0.016, 0.0018, 0.0042, sk.left))
    return parts


def build_style(style_id: str) -> List[Part]:
    sk = SkullFit()
    parts: List[Part] = []

    # ---- 7 FEMALE STYLES ----
    if style_id == "hair_f_gp_parted_layered_bob":
        parts.append(_scalp_cap("cap", sk, pad=0.011, el_front=0.33 * math.pi, el_side=0.52 * math.pi, el_back=0.66 * math.pi))
        parts.append(_hair_curtain("bob_shell", sk, -210.0, 30.0, drop_m=0.115, flare_m=0.016, jag_amp=0.018, jag_freq=10.0))
        parts.extend(_layered_overcards("bob_card", sk, -200.0, 20.0, 12, drop_m=0.108, flare_m=0.020))
        parts.extend(_bang_cards("bang", sk, n_cards=11, drop_m=0.022, part_center=True, choppy=True))

    elif style_id == "hair_f_gp_hime_fringe_locks":
        parts.append(_scalp_cap("cap", sk, pad=0.011, el_front=0.33 * math.pi, el_side=0.52 * math.pi, el_back=0.68 * math.pi))
        parts.append(_hair_curtain("back_shell", sk, -200.0, 20.0, drop_m=0.195, flare_m=0.024, jag_amp=0.020, jag_freq=8.0))
        parts.extend(_layered_overcards("back_card", sk, -185.0, 5.0, 10, drop_m=0.185, flare_m=0.028))
        parts.extend(_bang_cards("bang", sk, n_cards=12, drop_m=0.018, part_center=False, choppy=False))
        # Sharp long hime cheek-locks framing both sides of the face
        for sgn, tag in ((-1.0, "R"), (1.0, "L")):
            for k, (ang_d, dm) in enumerate(((48.0, 0.210), (36.0, 0.168))):
                phi = math.radians(90.0 + sgn * ang_d)
                p0 = sk.pt(0.18 * math.pi, phi, pad=0.011)
                p1 = sk.pt(0.46 * math.pi, phi, pad=0.014)
                p2 = p1 - sk.up * (dm * 0.50) + sk.left * (sgn * 0.008) + sk.fwd * 0.008
                p3 = p1 - sk.up * dm + sk.left * (sgn * 0.005) + sk.fwd * 0.010
                parts.append(_hair_ribbon(f"hime_{tag}_{k}", _bezier3(p0, p1, p2, p3, 6), 0.018, 0.0020, 0.0045, sk.nrm(0.46 * math.pi, phi)))

    elif style_id == "hair_f_gp_spiked_mohawk":
        parts.append(_scalp_cap("buzz", sk, paint=P_STUBBLE, pad=0.0085, el_front=0.34 * math.pi, el_side=0.49 * math.pi, el_back=0.64 * math.pi))
        parts.extend(_mohawk_crest("hawk", sk, n_spikes=16, height_m=0.095, fan_lat=0.014))

    elif style_id == "hair_f_gp_halfup_temple_braids":
        parts.append(_scalp_cap("cap", sk, pad=0.011, el_front=0.33 * math.pi, el_side=0.52 * math.pi, el_back=0.68 * math.pi))
        parts.append(_hair_curtain("mane_shell", sk, -165.0, -15.0, drop_m=0.195, flare_m=0.025, jag_amp=0.018, jag_freq=8.0))
        parts.extend(_layered_overcards("mane_card", sk, -155.0, -25.0, 8, drop_m=0.185, flare_m=0.030))
        parts.extend(_bang_cards("bang", sk, n_cards=10, drop_m=0.020, part_center=False, choppy=True))
        # Half-up back topknot seated cleanly on upper occiput
        bun_base = sk.pt(0.32 * math.pi, -0.5 * math.pi, pad=0.009)
        for k in range(7):
            a0 = k * (2.0 * math.pi / 7.0)
            p0 = bun_base + sk.left * (math.cos(a0) * 0.018) + sk.up * (math.sin(a0) * 0.018)
            p1 = bun_base - sk.fwd * 0.035 + sk.left * (math.cos(a0) * 0.024) + sk.up * (math.sin(a0) * 0.014 + 0.006)
            p2 = bun_base - sk.fwd * 0.068 + sk.left * (math.cos(a0) * 0.020) + sk.up * (math.sin(a0) * 0.008 - 0.018)
            parts.append(_hair_ribbon(f"knot_{k}", _bezier(p0, p1, p2, 5), 0.018, 0.004, 0.0055, sk.up))
        # Twin hanging temple braids framing ears/cheeks
        for sgn, tag in ((-1.0, "R"), (1.0, "L")):
            phi = math.radians(90.0 + sgn * 62.0)
            b0 = sk.pt(0.36 * math.pi, phi, pad=0.011)
            b1 = sk.pt(0.54 * math.pi, phi, pad=0.014) + sk.fwd * 0.008
            b2 = b1 - sk.up * 0.072 + sk.fwd * 0.010
            b3 = b2 - sk.up * 0.080 + sk.fwd * 0.006
            parts.append(_hair_ribbon(f"tbraid_{tag}", _bezier3(b0, b1, b2, b3, 6), 0.011, 0.0035, 0.0075, sk.left * sgn))

    elif style_id == "hair_f_gp_high_swept_ponytail":
        parts.append(_scalp_cap("cap", sk, pad=0.011, el_front=0.33 * math.pi, el_side=0.51 * math.pi, el_back=0.65 * math.pi))
        parts.extend(_bang_cards("bang", sk, n_cards=11, drop_m=0.022, part_center=False, choppy=True))
        # Smooth arching high ponytail rooted right at upper occiput (zero sharp kink!)
        p_root = sk.pt(0.34 * math.pi, -0.5 * math.pi, pad=0.006)
        for k in range(13):
            u = (k / 12.0) * 2.0 - 1.0
            lat = sk.left * (u * 0.026)
            p1 = p_root - sk.fwd * 0.055 + sk.up * (0.045 - 0.016 * abs(u)) + lat * 0.65
            p2 = p_root - sk.fwd * 0.145 + sk.up * (0.015 - 0.024 * abs(u)) + lat * 1.15
            p3 = p_root - sk.fwd * 0.210 - sk.up * (0.145 + 0.030 * abs(u)) + lat * 1.45
            parts.append(_hair_ribbon(f"pony_{k}", _bezier3(p_root, p1, p2, p3, 7), 0.022, 0.0028, 0.0048, sk.up))

    elif style_id == "hair_f_gp_shaggy_choppy_shoulder":
        parts.append(_scalp_cap("cap", sk, pad=0.011, el_front=0.33 * math.pi, el_side=0.52 * math.pi, el_back=0.68 * math.pi))
        parts.append(_hair_curtain("shag_shell", sk, -212.0, 32.0, drop_m=0.165, flare_m=0.026, jag_amp=0.028, jag_freq=12.0))
        parts.extend(_layered_overcards("shag_card", sk, -205.0, 25.0, 14, drop_m=0.155, flare_m=0.032))
        parts.extend(_bang_cards("bang", sk, n_cards=12, drop_m=0.024, part_center=False, choppy=True))

    elif style_id == "hair_f_gp_shaved_undercut_sweep":
        parts.append(_scalp_cap("buzz", sk, paint=P_STUBBLE, pad=0.0075, el_front=0.34 * math.pi, el_side=0.49 * math.pi, el_back=0.63 * math.pi))
        # Fuller lifted asymmetric undercut sweep standing clearly above the shaved sides
        for i in range(15):
            u = (i / 14.0) * 2.0 - 1.0
            phi_b = -0.5 * math.pi + u * 0.26
            phi_f = 0.5 * math.pi - u * 0.26 - 0.14
            p0 = sk.pt(0.30 * math.pi, phi_b, pad=0.014)
            p1 = sk.pt(0.06 * math.pi, phi_f, pad=0.026) + sk.left * (u * 0.016 - 0.008)
            p2 = sk.pt(0.30 * math.pi, phi_f, pad=0.024) - sk.left * 0.014
            p3 = p2 - sk.up * (0.032 + 0.012 * ((i % 3) / 2.0)) - sk.left * 0.018 + sk.fwd * 0.008
            parts.append(_hair_ribbon(f"uc_{i}", _bezier3(p0, p1, p2, p3, 6), 0.019, 0.0026, 0.0055, sk.up))

    # ---- 7 MALE STYLES ----
    elif style_id == "hair_m_gp_undercut_crop":
        parts.append(_scalp_cap("buzz", sk, paint=P_STUBBLE, pad=0.0085, el_front=0.34 * math.pi, el_side=0.49 * math.pi, el_back=0.64 * math.pi))
        # Fuller lifted textured undercut crop standing clearly above shaved sides
        for i in range(15):
            u = (i / 14.0) * 2.0 - 1.0
            phi_b = -0.5 * math.pi + u * 0.28
            phi_f = 0.5 * math.pi - u * 0.28
            p0 = sk.pt(0.30 * math.pi, phi_b, pad=0.014)
            p1 = sk.pt(0.06 * math.pi, phi_f, pad=0.026) + sk.left * (u * 0.018)
            p2 = sk.pt(0.31 * math.pi, phi_f, pad=0.024)
            p3 = p2 - sk.up * (0.024 + 0.010 * (i % 2)) + sk.fwd * 0.008
            parts.append(_hair_ribbon(f"crop_{i}", _bezier3(p0, p1, p2, p3, 6), 0.019, 0.0026, 0.0055, sk.up))

    elif style_id == "hair_m_gp_tall_spiked_mohawk":
        parts.append(_scalp_cap("buzz", sk, paint=P_STUBBLE, pad=0.0085, el_front=0.34 * math.pi, el_side=0.49 * math.pi, el_back=0.64 * math.pi))
        parts.extend(_mohawk_crest("tallhawk", sk, n_spikes=18, height_m=0.140, fan_lat=0.015))

    elif style_id == "hair_m_gp_shaggy_shoulder_part":
        parts.append(_scalp_cap("cap", sk, pad=0.011, el_front=0.33 * math.pi, el_side=0.52 * math.pi, el_back=0.68 * math.pi))
        parts.append(_hair_curtain("mane_shell", sk, -210.0, 30.0, drop_m=0.175, flare_m=0.024, jag_amp=0.024, jag_freq=11.0))
        parts.extend(_layered_overcards("mane_card", sk, -200.0, 20.0, 14, drop_m=0.165, flare_m=0.030))
        parts.extend(_bang_cards("bang", sk, n_cards=11, drop_m=0.024, part_center=True, choppy=True))

    elif style_id == "hair_m_gp_shaved_crown_tuft":
        # Fuller front-crown samurai/monk ridge tuft seated cleanly on the forehead crown
        for i in range(9):
            u = (i / 8.0) * 2.0 - 1.0
            theta = math.radians(-26.0 + 24.0 * (i / 8.0))
            d = sk.up * math.cos(theta) - sk.fwd * math.sin(theta)
            p0 = sk.pt(abs(theta), 0.5 * math.pi, pad=0.002) + sk.left * (u * 0.008)
            p1 = p0 + d * 0.022 - sk.fwd * 0.006 + sk.left * (u * 0.009)
            p2 = p0 + d * 0.042 - sk.fwd * 0.018 + sk.left * (u * 0.010)
            parts.append(_hair_ribbon(f"tuft_{i}", _bezier(p0, p1, p2, 5), 0.014, 0.0022, 0.0045, sk.left))
        # Tight temple & nape fringe horseshoe (hugs skull above/behind ears & nape)
        for k in range(17):
            phi = math.radians(-192.0 + 204.0 * (k / 16.0))
            p0 = sk.pt(0.45 * math.pi, phi, pad=0.005)
            p1 = sk.pt(0.58 * math.pi, phi, pad=0.009)
            p2 = p1 - sk.up * 0.032
            parts.append(_hair_ribbon(f"fringe_{k}", _bezier(p0, p1, p2, 5), 0.018, 0.0040, 0.0042, sk.nrm(0.52 * math.pi, phi)))

    elif style_id == "hair_m_gp_warrior_mane_braids":
        parts.append(_scalp_cap("cap", sk, pad=0.011, el_front=0.34 * math.pi, el_side=0.52 * math.pi, el_back=0.68 * math.pi))
        parts.append(_hair_curtain("wmane_shell", sk, -170.0, -10.0, drop_m=0.195, flare_m=0.026, jag_amp=0.020, jag_freq=9.0))
        parts.extend(_layered_overcards("wmane_card", sk, -160.0, -20.0, 10, drop_m=0.185, flare_m=0.032))
        parts.extend(_bang_cards("bang", sk, n_cards=10, drop_m=0.022, part_center=True, choppy=True))
        for sgn, tag in ((-1.0, "R"), (1.0, "L")):
            phi = math.radians(90.0 + sgn * 62.0)
            b0 = sk.pt(0.36 * math.pi, phi, pad=0.011)
            b1 = sk.pt(0.54 * math.pi, phi, pad=0.014) + sk.fwd * 0.008
            b2 = b1 - sk.up * 0.075 + sk.fwd * 0.010
            b3 = b2 - sk.up * 0.085 + sk.fwd * 0.006
            parts.append(_hair_ribbon(f"wbraid_{tag}", _bezier3(b0, b1, b2, b3, 6), 0.012, 0.0035, 0.0080, sk.left * sgn))

    elif style_id == "hair_m_gp_swept_spiked_mane":
        parts.append(_scalp_cap("cap", sk, pad=0.011, el_front=0.33 * math.pi, el_side=0.50 * math.pi, el_back=0.66 * math.pi))
        parts.append(_hair_curtain("swp_base", sk, -175.0, -5.0, drop_m=0.115, flare_m=0.042, jag_amp=0.032, jag_freq=10.0))
        # Dense overlapping swept-back spiked warrior crest locks starting strictly ABOVE the forehead hairline
        # (never in the brow/eye zone!) plus side temple sweeps behind the brow
        for row_idx, (el_r, back_m, lift_m, n_k, sides_only) in enumerate((
            (0.15 * math.pi, 0.145, 0.062, 9, False),
            (0.26 * math.pi, 0.155, 0.038, 11, False),
            (0.36 * math.pi, 0.140, 0.014, 11, True),
        )):
            for k in range(n_k):
                u = (k / float(n_k - 1)) * 2.0 - 1.0
                if sides_only and abs(u) < 0.48:
                    continue
                phi = math.pi * 0.5 - u * 0.48 * math.pi
                p0 = sk.pt(el_r, phi, pad=0.010)
                nh = sk.nrm(el_r, phi)
                p1 = p0 - sk.fwd * (back_m * 0.45) + sk.up * lift_m + sk.left * (u * 0.020)
                p2 = p0 - sk.fwd * (back_m * 0.90) + sk.up * (lift_m * 0.30 - 0.022) + sk.left * (u * 0.026)
                p3 = p0 - sk.fwd * (back_m * 1.15) - sk.up * (0.062 + 0.022 * row_idx) + sk.left * (u * 0.028)
                parts.append(_hair_ribbon(f"swp_{row_idx}_{k}", _bezier3(p0, p1, p2, p3, 6), 0.024, 0.0026, 0.0055, nh))

    elif style_id == "hair_m_gp_wild_spiky_shag":
        parts.append(_scalp_cap("cap", sk, pad=0.011, el_front=0.33 * math.pi, el_side=0.52 * math.pi, el_back=0.68 * math.pi))
        parts.append(_hair_curtain("wshag_base", sk, -210.0, 30.0, drop_m=0.088, flare_m=0.030, jag_amp=0.032, jag_freq=14.0))
        parts.extend(_bang_cards("wshag_bang", sk, n_cards=11, drop_m=0.026, part_center=False, choppy=True))
        # Staggered organic tousled spikes (varied elevations & lengths — zero horizontal bands!)
        for i in range(28):
            phi = 2.0 * math.pi * (i / 28.0) + 0.11 * (i % 3)
            el_t = (0.14 + 0.34 * ((i * 7) % 11) / 10.0) * math.pi
            is_front = math.sin(phi) > 0.30
            om = (0.030 if is_front else 0.046) * (0.85 + 0.30 * ((i % 3) / 2.0))
            dm = (0.032 if is_front else 0.072) * (0.85 + 0.30 * (((i + 1) % 3) / 2.0))
            out_d = sk.left * math.cos(phi) + sk.fwd * math.sin(phi)
            p0 = sk.pt(el_t, phi, pad=0.009)
            p1 = p0 + out_d * (om * 0.65) + sk.up * (0.016 - 0.020 * (el_t / math.pi))
            p2 = p1 + out_d * (om * 0.40) - sk.up * (dm * 0.55)
            p3 = p2 + out_d * (om * 0.12) - sk.up * (dm * 0.60)
            parts.append(_hair_ribbon(f"wshag_{i}", _bezier3(p0, p1, p2, p3, 6), 0.022, 0.0024, 0.0050, out_d))

    return parts


FEMALE_STYLES = [
    ("hair_f_gp_parted_layered_bob",     "Parted Layered Bob"),
    ("hair_f_gp_hime_fringe_locks",      "Hime Fringe & Cheek Locks"),
    ("hair_f_gp_spiked_mohawk",          "Spiked Punk Mohawk"),
    ("hair_f_gp_halfup_temple_braids",   "Half-Up Topknot & Temple Braids"),
    ("hair_f_gp_high_swept_ponytail",    "High Swept Ponytail"),
    ("hair_f_gp_shaggy_choppy_shoulder", "Shaggy Choppy Shoulder-Length"),
    ("hair_f_gp_shaved_undercut_sweep",  "Shaved-Side Undercut Sweep"),
]

MALE_STYLES = [
    ("hair_m_gp_undercut_crop",          "Shaved-Side Undercut Crop"),
    ("hair_m_gp_tall_spiked_mohawk",     "Tall Spiked Raider Mohawk"),
    ("hair_m_gp_shaggy_shoulder_part",   "Shaggy Shoulder-Length Center-Part"),
    ("hair_m_gp_shaved_crown_tuft",      "Shaved-Crown Warrior Tuft & Fringes"),
    ("hair_m_gp_warrior_mane_braids",    "Swept Warrior Mane & Temple Braids"),
    ("hair_m_gp_swept_spiked_mane",      "Swept-Back Spiked Crest Mane"),
    ("hair_m_gp_wild_spiky_shag",        "Wild Spiky Tousled Shag"),
]


def _rebuild_gshapes(gender: str, new_entries: Dict[str, Dict[str, Any]]) -> None:
    from merge_native_overlay import build_base_godot_native_gshapes

    kit_dir = GODOT_CHAR / gender
    kit_native_path = kit_dir / "kit_godot_native.json"
    kit_base_path = kit_dir / "kit.json"

    kn = json.loads(kit_native_path.read_text(encoding="utf-8"))
    nat_items = list(kn.get("items", []))
    nat_idx = {it["id"]: i for i, it in enumerate(nat_items)}
    for gid, entry in new_entries.items():
        if gid in nat_idx:
            nat_items[nat_idx[gid]] = entry
        else:
            nat_idx[gid] = len(nat_items)
            nat_items.append(entry)
    kn["items"] = nat_items
    kit_native_path.write_text(
        json.dumps(kn, separators=(",", ":")), encoding="utf-8", newline="\n"
    )

    core_kit = json.loads(kit_base_path.read_text(encoding="utf-8"))
    merged_items = list(core_kit["items"])
    seen = {it["id"]: i for i, it in enumerate(merged_items)}
    for nit in nat_items:
        if nit["id"] in seen:
            merged_items[seen[nit["id"]]] = nit
        else:
            seen[nit["id"]] = len(merged_items)
            merged_items.append(nit)
    n_targets = len(core_kit["morph"]["targets"])
    build_base_godot_native_gshapes(gender, merged_items, n_targets)
    print(f"[{gender}] Updated {len(new_entries)} hairstyles & rebuilt base_godot_native.gshapes.bin")


def main() -> None:
    t0 = time.time()
    for gender, styles in (("mpfb_female", FEMALE_STYLES), ("mpfb_male", MALE_STYLES)):
        set_body(gender)
        entries: Dict[str, Dict[str, Any]] = {}
        out_dir = GODOT_CHAR / "pieces" / gender
        out_dir.mkdir(parents=True, exist_ok=True)
        for gid, label in styles:
            parts = build_style(gid)
            meta = compile_godot_garment(gid, label, "hair", parts, "general_pop")
            meta["slot"] = "hair"
            meta["role"] = "hair"
            meta["gender"] = "female" if gender == "mpfb_female" else "male"
            meta["glb"] = f"pieces/{gender}/{gid}.glb"
            entries[gid] = meta
        _rebuild_gshapes(gender, entries)
    print(f"Rebuilt all 14 polished Bezier hair-card styles in {time.time() - t0:.1f}s!")


if __name__ == "__main__":
    main()
