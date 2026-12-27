#!/usr/bin/env python3
"""Godot-Native Kulanewa Free-Towns — 8 Sculpted 1K PBR Civic, Trade, Siege & Edible Hand Props
(`godot/tools/godot_native_garments/kulanewa_props_native.py`).

Builds 8 bespoke 1K PBR (`1024x1024` JPEG Q95 Albedo + Normal + `512x512` 4:4:4 ORM, Lengyel `TANGENT` +
`TEXCOORD_0` + `TEXCOORD_1` `UV2` bevels, zero bare vertex-color surfaces) hand props for `people: "kulanewa"`:
  1. `kl_ampala_clay_tablet`      (`hand: "L"`, 64-sign `ampala-kiri` cylinder-sealed clay contract envelope & case w/ `Slot_Tablet_0`)
  2. `kl_raha_bark_draft_scroll`  (`hand: "L"`, rolled birch-bark `raha` exchange draft scroll w/ Baltic amber wax seal & `paktong` stylus)
  3. `kl_suurgild_amber_balance`  (`hand: "R"`, `paktong` & Baltic-amber assay balance beam w/ 3-node Verlet `Tassel_0 -> Tassel_0_tip` pan)
  4. `kl_ikki_uncrowned_bell`     (`hand: "R"`, cast white-bronze `valge-vask` *Kellakoda* / *Uncrowned Bell* covenant muster hand-bell)
  5. `kl_ikki_foundry_petard`     (`kind: "mace"`, `hand: "R"`, `MC-12` hooped cast-bronze foundry petard bomb w/ slow-match `Tassel_0 -> Tassel_0_tip`)
  6. `kl_kalja_birch_tankard`     (`kind: "cup"`, `hand: "R"`, `upright: [0,1,0]`, Karelian birch & `paktong` *kalja* tankard w/ `Sip_0..2`)
  7. `kl_smoked_lamprey_rye_board`(`kind: "food"`, `hand: "R"`, smoked *Suur-Neva* lamprey & dark rye *karask* on alder trencher w/ `Bite_0..2`)
  8. `kl_suudme_uktena_lantern`   (`hand: "L"`, `hang: [0,0,1]`, bimetallic `paktong` & lapis-glazed *Suudme* wharf lantern w/ emissive core)

Strict File Ownership Boundary:
  - Writes ONLY `godot/data/characters/pieces/props/kl_*.glb` and `godot/tools/godot_native_garments/out/kulanewa_props_manifest.json`
  - Does NOT run `merge_native_overlay.py` or touch shared registries (`props.json`, `peoples.json`, `godot_native_*.json`).
"""
from __future__ import annotations

import io
import json
import math
import os
import struct
import sys
import time
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Sequence, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"

for _p in (str(HERE), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
import glbio  # noqa: E402


# ===========================================================================================================
# 1. PROCEDURAL & PATTERN-BLENDED 1K PBR BAND SYNTHESIZERS (64-Sign Ampala-Kiri, Birch Bark, Valge-Vask, Glaze)
# ===========================================================================================================

def _lin(hx: str) -> np.ndarray:
    return np.asarray(gnat.srgb_hex_to_lin(hx), dtype=np.float32)


def render_ampala_64_script_mask(u_raw: np.ndarray, v: np.ndarray, cols: int = 12, rows: int = 4) -> np.ndarray:
    """64-sign Finnic-Rian `ampala-kiri` syllabic tablet impressions + circular cylinder-seal border (`1.0 - u` safe)."""
    u = 1.0 - u_raw
    cu = (u * cols) % 1.0
    cv = (v * rows) % 1.0
    gi = (np.floor(u * cols).astype(np.int32) * 5 + np.floor(v * rows).astype(np.int32) * 11) % 8

    # Wedge-and-reed syllabary strokes inside each cell (zero Latin/English glyphs!)
    top_bar = (np.abs(cv - 0.26) < 0.075) & (cu > 0.16) & (cu < 0.84) & ((gi % 2) == 0)
    vert_a = (np.abs(cu - (0.30 + 0.12 * (gi % 3))) < 0.075) & (cv > 0.20) & (cv < 0.80)
    diag_w = (np.abs((cu - 0.52) - 0.55 * (cv - 0.52)) < 0.075) & (cv > 0.24) & (cv < 0.78) & ((gi % 3) != 1)
    hook_lo = (np.abs(cv - 0.74) < 0.070) & (cu > 0.26) & (cu < 0.78) & ((gi % 2) == 1)
    pip = (np.hypot(cu - 0.72, cv - 0.34) < 0.095) & ((gi % 4) == 2)
    rule_line = np.abs(cv - 0.92) < 0.045
    return (top_bar | vert_a | diag_w | hook_lo | pip | rule_line).astype(np.float32)


def band_ampala_clay(clay_hex: str = "#c88d55") -> Callable[[int, int], Dict[str, Any]]:
    """Kiln-baked `ampala-kiri` clay surface with deep 64-sign stylus impressions & cylinder-seal relief."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        scr = render_ampala_64_script_mask(u, v, cols=14, rows=5)
        grain = 0.5 + 0.5 * np.sin(u * 67.0 + v * 43.0) * np.cos(u * 29.0 - v * 53.0)
        c_clay = _lin(clay_hex)
        c_deep = _lin("#7d4e29")
        alb = c_clay[None, None, :] * (0.90 + 0.16 * grain[..., None])
        alb = alb * (1.0 - 0.58 * scr[..., None]) + c_deep[None, None, :] * (0.58 * scr[..., None])
        rgh = np.clip(0.76 + 0.10 * grain - 0.06 * scr, 0.58, 0.92).astype(np.float32)
        met = np.zeros((sh_h, W), dtype=np.float32)
        hgt = np.clip(0.68 + 0.12 * grain - 0.44 * scr, 0.05, 1.0).astype(np.float32)
        ao = np.clip(0.96 - 0.34 * scr, 0.45, 1.0).astype(np.float32)
        return {"albedo_lin": alb.astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.4}
    return _fn


def band_karelian_birch_bark(with_script: bool = True) -> Callable[[int, int], Dict[str, Any]]:
    """Cream-gold Karelian birch bark (`toht`) with dark horizontal lenticel dashes & optional `raha` draft tallies."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        # Characteristic horizontal birch-bark lenticels
        lu = ((u * 9.0 + 0.37 * np.floor(v * 26.0)) % 1.0) - 0.5
        lv = ((v * 26.0) % 1.0) - 0.5
        lenticel = (np.abs(lu) < 0.22) & (np.abs(lv) < 0.13) & ((np.sin(u * 19.0 + v * 41.0)) > 0.15)
        peel_wave = 0.5 + 0.5 * np.sin(v * 38.0 + 0.4 * np.sin(u * 12.0))
        scr = render_ampala_64_script_mask(u, v, cols=12, rows=4) if with_script else np.zeros_like(u + v)

        c_bark = _lin("#ebe0c8")
        c_warm = _lin("#d8c39a")
        c_lent = _lin("#4a3322")
        c_ink = _lin("#202d4a")
        alb = c_bark[None, None, :] * (1.0 - 0.25 * peel_wave[..., None]) + c_warm[None, None, :] * (0.25 * peel_wave[..., None])
        alb = np.where(lenticel[..., None], c_lent[None, None, :], alb)
        if with_script:
            in_txt = (v > 0.16) & (v < 0.84) & (scr > 0.5)
            alb = np.where(in_txt[..., None], c_ink[None, None, :], alb)
        rgh = np.where(lenticel, 0.86, 0.64 + 0.10 * peel_wave).astype(np.float32)
        met = np.zeros((sh_h, W), dtype=np.float32)
        hgt = np.clip(0.58 + 0.16 * peel_wave - 0.26 * lenticel.astype(np.float32) - 0.18 * scr, 0.05, 1.0).astype(np.float32)
        ao = np.clip(0.96 - 0.22 * lenticel.astype(np.float32), 0.55, 1.0).astype(np.float32)
        return {"albedo_lin": alb.astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 2.8}
    return _fn


def band_baltic_amber() -> Callable[[int, int], Dict[str, Any]]:
    """Glowing fossil Baltic amber (`merevaik`) with internal golden-cognac swirls & low-roughness clearcoat sheen."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        swirl = 0.5 + 0.5 * np.sin(u * 14.0 + 2.2 * np.cos(v * 11.0)) * np.cos(v * 17.0 - 1.5 * np.sin(u * 9.0))
        facet = np.abs(np.sin(u * 8.0 * math.pi)) * np.abs(np.sin(v * 4.0 * math.pi))
        c_deep = _lin("#b85612")
        c_gold = _lin("#f2a428")
        alb = c_deep[None, None, :] * (1.0 - 0.68 * swirl[..., None]) + c_gold[None, None, :] * (0.68 * swirl[..., None])
        rgh = np.clip(0.14 + 0.08 * (1.0 - swirl), 0.10, 0.28).astype(np.float32)
        met = np.full((sh_h, W), 0.04, dtype=np.float32)
        hgt = np.clip(0.50 + 0.30 * facet + 0.12 * swirl, 0.0, 1.0).astype(np.float32)
        ao = np.clip(0.88 + 0.12 * swirl, 0.72, 1.0).astype(np.float32)
        return {"albedo_lin": alb.astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 2.4}
    return _fn


def band_valge_vask_paktong(tint_hex: str = "#d4d8de", warm_bronze: bool = False) -> Callable[[int, int], Dict[str, Any]]:
    """Brushed & chased `valge-vask` (`paktong` nickel-brass) or white bell-bronze blended with `fleet-born/paktong-wave-scale`."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_base = _lin("#c7a874" if warm_bronze else tint_hex)
        c_groove = _lin("#6e5b3e" if warm_bronze else "#7c828c")
        # Finnic octagonal runo-notch border at top/bottom + brushed lathe sheen
        du = np.abs(((u * 16.0) % 1.0) - 0.5) * 2.0
        dv_top = np.abs(v - 0.14) * 9.0
        dv_bot = np.abs(v - 0.86) * 9.0
        runo = ((du + dv_top) < 0.75) | ((du + dv_bot) < 0.75)
        lathe = 0.94 + 0.06 * np.sin(v * 95.0 + 0.2 * np.cos(u * 24.0))
        alb = c_base[None, None, :] * lathe[..., None]
        alb = np.where(runo[..., None], c_groove[None, None, :], alb)
        pat = lib.lfs_load_pattern_pbr("fleet-born/paktong-wave-scale", size=256)
        if pat is not None:
            palb = gnat._tile_sample_2d(pat["albedo_lin"], sh_h, W, 3.0, 1.5)
            alb = 0.74 * alb + 0.26 * palb
        rgh = np.where(runo, 0.42, 0.23 if not warm_bronze else 0.27).astype(np.float32)
        met = np.full((sh_h, W), 0.95 if not warm_bronze else 0.93, dtype=np.float32)
        hgt = np.where(runo, 0.28, 0.68 + 0.12 * np.sin(v * 95.0)).astype(np.float32)
        ao = np.where(runo, 0.68, 0.96).astype(np.float32)
        return {"albedo_lin": alb.astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 2.9}
    return _fn


def band_suudme_lapis_glaze() -> Callable[[int, int], Dict[str, Any]]:
    """Suudme-Kaarum Babylonian lapis-cobalt, celadon-emerald & gilt glazed tile relief (`rough=0.15`)."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        cu = (u * 12.0) % 1.0
        cv = (v * 6.0) % 1.0
        mortar = (cu < 0.08) | (cu > 0.92) | (cv < 0.10) | (cv > 0.90)
        rosette_d = np.hypot((cu - 0.5) * 1.6, (cv - 0.5) * 1.6)
        is_gold = (v < 0.12) | (v > 0.88) | ((rosette_d < 0.24) & (np.floor(v * 6.0) % 2 == 0))
        is_emer = (v >= 0.12) & (v <= 0.28)
        c_lap = _lin("#18428c")
        c_emr = _lin("#248c68")
        c_glt = _lin("#e4b43c")
        c_mrt = _lin("#0e224d")
        alb = np.where(is_emer[..., None], c_emr[None, None, :], c_lap[None, None, :])
        alb = np.where(mortar[..., None], c_mrt[None, None, :], alb)
        alb = np.where(is_gold[..., None], c_glt[None, None, :], alb)
        rgh = np.where(is_gold, 0.22, np.where(mortar, 0.45, 0.15)).astype(np.float32)
        met = np.where(is_gold, 0.94, 0.02).astype(np.float32)
        hgt = np.where(is_gold, 0.88, np.where(mortar, 0.26, 0.72)).astype(np.float32)
        ao = np.where(mortar, 0.65, 0.97).astype(np.float32)
        return {"albedo_lin": alb.astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.1}
    return _fn


# ===========================================================================================================
# 2. SCULPTED 3D MESH HELPERS & STANDALONE 1K PBR GLB EXPORTER
# ===========================================================================================================

def add_swept_tube(
    mesh: gnat.NativePropMesh,
    spine_pts: Sequence[Tuple[float, float, float]],
    radii: Sequence[Tuple[float, float]],
    mat_slot: int = 0,
    n_seg: int = 18,
    cap_ends: bool = True,
    twist_rad: float = 0.0,
    flute_amp: float = 0.0,
    flute_freq: int = 6,
) -> None:
    pts_c = np.asarray(spine_pts, dtype=np.float64)
    r_arr = np.asarray(radii, dtype=np.float64)
    if cap_ends:
        t0 = pts_c[1] - pts_c[0]
        t0 /= max(float(np.linalg.norm(t0)), 1e-9)
        t1 = pts_c[-1] - pts_c[-2]
        t1 /= max(float(np.linalg.norm(t1)), 1e-9)
        pts_c = np.vstack([pts_c[0] - t0 * 0.0018, pts_c, pts_c[-1] + t1 * 0.0018])
        r_arr = np.vstack([[r_arr[0] * 0.04], r_arr, [r_arr[-1] * 0.04]])

    R_n = len(pts_c)
    C_n = n_seg + 1
    grid = np.zeros((R_n, C_n, 3), dtype=np.float32)
    uvs = np.zeros((R_n, C_n, 2), dtype=np.float32)
    uv2s = np.zeros((R_n, C_n, 2), dtype=np.float32)
    prev_n = np.array([1.0, 0.0, 0.0], dtype=np.float64)
    for i in range(R_n):
        tang = (pts_c[1] - pts_c[0]) if i == 0 else ((pts_c[-1] - pts_c[-2]) if i == R_n - 1 else (pts_c[i + 1] - pts_c[i - 1]))
        tang /= max(float(np.linalg.norm(tang)), 1e-9)
        n_vec = prev_n - tang * float(np.dot(prev_n, tang))
        if float(np.linalg.norm(n_vec)) < 1e-5:
            alt = np.array([0.0, 0.0, 1.0]) if abs(tang[2]) < 0.85 else np.array([0.0, 1.0, 0.0])
            n_vec = np.cross(tang, alt)
        n_vec /= max(float(np.linalg.norm(n_vec)), 1e-9)
        b_vec = np.cross(tang, n_vec)
        b_vec /= max(float(np.linalg.norm(b_vec)), 1e-9)
        prev_n = n_vec
        rn, rb = float(r_arr[i, 0]), float(r_arr[i, 1])
        vc = i / float(max(R_n - 1, 1))
        for j in range(C_n):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            fl = 1.0 + flute_amp * math.cos(flute_freq * ang + twist_rad * vc)
            grid[i, j] = pts_c[i] + n_vec * (math.cos(ang) * rn * fl) + b_vec * (math.sin(ang) * rb * fl)
            uvs[i, j] = (j / float(n_seg), vc)
            uv2s[i, j] = (0.0, 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


def add_lathe_axis(
    mesh: gnat.NativePropMesh,
    profile_yr: Sequence[Tuple[float, float]],
    n_seg: int = 28,
    mat_slot: int = 0,
    offset: Tuple[float, float, float] = (0.0, 0.0, 0.0),
    scale_xz: Tuple[float, float] = (1.0, 1.0),
    flute_amp: float = 0.0,
    flute_freq: int = 8,
) -> None:
    R_n = len(profile_yr)
    C_n = n_seg + 1
    grid = np.zeros((R_n, C_n, 3), dtype=np.float32)
    uvs = np.zeros((R_n, C_n, 2), dtype=np.float32)
    uv2s = np.zeros((R_n, C_n, 2), dtype=np.float32)
    ox, oy, oz = offset
    sx, sz = scale_xz
    for i, (yv, rv) in enumerate(profile_yr):
        vc = i / float(max(R_n - 1, 1))
        for j in range(C_n):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            fl = 1.0 + flute_amp * math.cos(flute_freq * ang) * math.sin(vc * math.pi)
            grid[i, j] = (ox + math.cos(ang) * rv * sx * fl, oy + yv, oz + math.sin(ang) * rv * sz * fl)
            uvs[i, j] = (j / float(n_seg), vc)
            uv2s[i, j] = (0.0, 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


def add_chamfered_slab(
    mesh: gnat.NativePropMesh,
    center: Tuple[float, float, float],
    half_xyz: Tuple[float, float, float],
    mat_slot: int = 0,
    n_ring: int = 24,
    rows: int = 9,
    pillow: float = 0.003,
) -> None:
    """High-detail rounded/pillow-faced tablet, case, or board slab (`n_ring x rows` watertight superellipse)."""
    cx, cy, cz = center
    hx, hy, hz = half_xyz
    angs = np.linspace(0.0, 2.0 * math.pi, n_ring + 1)
    grid = np.zeros((rows, n_ring + 1, 3), dtype=np.float32)
    uvs = np.zeros((rows, n_ring + 1, 2), dtype=np.float32)
    uv2s = np.zeros((rows, n_ring + 1, 2), dtype=np.float32)
    for i in range(rows):
        vf = i / float(max(rows - 1, 1))
        if i == 0:
            sy, sc = -1.0, 0.04
        elif i == rows - 1:
            sy, sc = 1.0, 0.04
        elif i == 1:
            sy, sc = -0.92, 0.88
        elif i == rows - 2:
            sy, sc = 0.92, 0.88
        else:
            sy = -0.82 + 1.64 * ((i - 1) / float(max(rows - 3, 1)))
            sc = 1.0 + 0.04 * math.sin(vf * math.pi)
        for j, an in enumerate(angs):
            ca, sa = math.cos(an), math.sin(an)
            denom = max((abs(ca) ** 4.2 + abs(sa) ** 4.2) ** (1.0 / 4.2), 1e-6)
            rx = (ca / denom) * hz * sc
            ry = (sa / denom) * hx * sc
            bulge = pillow * sc * max(0.0, 1.0 - 0.5 * (ca * ca + sa * sa))
            # Map superellipse ring in YZ or XZ? Wait: let's sweep along `Y` (`sy * hy`) and ring in `(X, Z)`!
            px = cx + (ca / denom) * hx * sc + math.copysign(bulge * 0.25, ca)
            pz = cz + (sa / denom) * hz * sc + math.copysign(bulge * 0.25, sa)
            py = cy + sy * hy
            grid[i, j] = (px, py, pz)
            uvs[i, j] = (j / float(n_ring), vf)
            uv2s[i, j] = (0.0, 2.0 * vf - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


def export_kl_prop_glb(
    prop_id: str,
    mesh: gnat.NativePropMesh,
    slot_materials: Sequence[Dict[str, Any]],
    prop_meta: Dict[str, Any],
    tassel_spec: Optional[Tuple[Tuple[float, float, float], float, float, gnat.NativePropMesh, gnat.NativePropMesh]] = None,
    stage_nodes: Optional[Sequence[Tuple[str, gnat.NativePropMesh, Tuple[float, float, float], Dict[str, Any]]]] = None,
    marker_nodes: Optional[Sequence[Tuple[str, Tuple[float, float, float], Dict[str, Any]]]] = None,
) -> Dict[str, Any]:
    """Export a 1024x1024 JPEG Q95 Albedo/Normal + 512x512 4:4:4 ORM prop `.glb` with `TEXCOORD_0`, `TEXCOORD_1`,
    Lengyel `TANGENT`, and optional Verlet `Tassel_0 -> Tassel_0_tip`, `Slot_*`/`Sip_*`/`Bite_*` children & markers."""
    assert prop_id.startswith("kl_"), f"Out-of-scope prop_id: {prop_id}"
    out_dir = GODOT_CHAR_DIR / "pieces" / "props"
    out_dir.mkdir(parents=True, exist_ok=True)
    out_path = out_dir / f"{prop_id}.glb"

    n_slots = max(1, len(slot_materials))
    H = W = 1024
    alb = np.zeros((H, W, 3), dtype=np.float32)
    ao_1k = np.ones((H, W), dtype=np.float32)
    rgh_1k = np.full((H, W), 0.50, dtype=np.float32)
    met_1k = np.zeros((H, W), dtype=np.float32)
    nrm = np.dstack([np.zeros((H, W), np.float32), np.zeros((H, W), np.float32), np.ones((H, W), np.float32)])
    em_full: Optional[np.ndarray] = None
    em_max = 0.0

    band_h = H // n_slots
    for si, sm in enumerate(slot_materials):
        y0 = si * band_h
        y1 = H if si == n_slots - 1 else (si + 1) * band_h
        sh = y1 - y0
        custom_fn = sm.get("custom_band_fn")
        if custom_fn is not None:
            res = custom_fn(sh, W)
            alb[y0:y1] = np.clip(res["albedo_lin"], 0.0, 1.0)
            ao_1k[y0:y1] = np.clip(res["ao"], 0.25, 1.0)
            rgh_1k[y0:y1] = np.clip(res["roughness"], 0.08, 0.96)
            met_1k[y0:y1] = np.clip(res["metallic"], 0.0, 1.0)
            nrm_s = gnat._sobel_height_to_normal(res["height"].astype(np.float32), float(res.get("normal_strength", 3.0)))
            nrm[y0:y1] = np.clip(nrm_s * 0.5 + 0.5, 0.0, 1.0)
        else:
            col_lin = _lin(sm["color"]) if isinstance(sm["color"], str) else np.asarray(sm["color"], dtype=np.float32)
            met = float(sm.get("metallic", 0.0))
            rgh = float(sm.get("roughness", 0.50))
            relief = str(sm.get("relief", "watered_fluted" if met > 0.5 else "quilted_kazaghand"))
            hgt_s, ao_s, _ = gnat._procedural_relief(relief, sh, W, 0.28, 0.36)
            nrm_s = gnat._sobel_height_to_normal(hgt_s, 2.8)
            alb_s = np.clip(col_lin[None, None, :] * (0.86 + 0.28 * hgt_s[..., None]), 0.0, 1.0)
            pat_rel = sm.get("pattern")
            if pat_rel:
                pat = lib.lfs_load_pattern_pbr(str(pat_rel), size=256)
                if pat is not None:
                    palb = gnat._tile_sample_2d(pat["albedo_lin"], sh, W, 2.0, 1.5)
                    pnrm = gnat._tile_sample_2d(pat["normal_xyz"], sh, W, 2.0, 1.5)
                    mix_a = float(sm.get("pat_mix", 0.55))
                    alb_s = alb_s * (1.0 - mix_a) + palb * mix_a
                    nrm_s = gnat._blend_rnm(nrm_s, pnrm, 0.72)
            alb[y0:y1] = alb_s
            ao_1k[y0:y1] = ao_s
            rgh_1k[y0:y1] = rgh
            met_1k[y0:y1] = met
            nrm[y0:y1] = np.clip(nrm_s * 0.5 + 0.5, 0.0, 1.0)

        if sm.get("emissive") is not None:
            if em_full is None:
                em_full = np.zeros((H, W, 3), dtype=np.float32)
            ec = _lin(sm["emissive"]) if isinstance(sm["emissive"], str) else np.asarray(sm["emissive"], dtype=np.float32)
            e_en = float(sm.get("emissive_energy", 2.0))
            em_full[y0:y1] = ec[None, None, :] * e_en
            em_max = max(em_max, float((ec * e_en).max()))

    ao_512 = 0.25 * (ao_1k[0::2, 0::2] + ao_1k[1::2, 0::2] + ao_1k[0::2, 1::2] + ao_1k[1::2, 1::2])
    rgh_512 = 0.25 * (rgh_1k[0::2, 0::2] + rgh_1k[1::2, 0::2] + rgh_1k[0::2, 1::2] + rgh_1k[1::2, 1::2])
    met_512 = 0.25 * (met_1k[0::2, 0::2] + met_1k[1::2, 0::2] + met_1k[0::2, 1::2] + met_1k[1::2, 1::2])
    orm_512 = np.dstack([np.clip(ao_512, 0.0, 1.0), np.clip(rgh_512, 0.06, 1.0), np.clip(met_512, 0.0, 1.0)])

    bvs: List[Dict[str, Any]] = []
    accs: List[Dict[str, Any]] = []
    blobs: List[bytes] = []

    def _put_arr(arr: np.ndarray, ctype: int, vtype: str, target: int, minmax: bool = False) -> int:
        raw = np.ascontiguousarray(arr).tobytes()
        bv_i = len(bvs)
        bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw), "target": target})
        blobs.append(raw)
        a_obj: Dict[str, Any] = {"bufferView": bv_i, "componentType": ctype, "count": len(arr), "type": vtype}
        if minmax:
            a_obj["min"] = [float(x) for x in arr.min(axis=0)]
            a_obj["max"] = [float(x) for x in arr.max(axis=0)]
        ai = len(accs)
        accs.append(a_obj)
        return ai

    def _emit_mesh_obj(m_obj: gnat.NativePropMesh, m_name: str) -> Dict[str, Any]:
        P_all = np.concatenate(m_obj.P, axis=0).astype(np.float32)
        N_all = np.concatenate(m_obj.N, axis=0).astype(np.float32)
        UV_raw = np.concatenate(m_obj.UV, axis=0).astype(np.float32)
        UV2_all = np.concatenate(m_obj.UV2, axis=0).astype(np.float32)
        M_all = np.concatenate(m_obj.MAT_ID, axis=0)
        assert len(P_all) < 65535, f"Mesh {m_name} exceeds uint16 vertex index limit ({len(P_all)})"
        T_all = np.concatenate(m_obj.T, axis=0).astype(np.uint16)

        UV_all = UV_raw.copy()
        for si in range(n_slots):
            mask = M_all == si
            v0 = (si * band_h + 2.0) / H
            v1 = (((si + 1) * band_h if si < n_slots - 1 else H) - 2.0) / H
            UV_all[mask, 1] = v0 + np.clip(UV_raw[mask, 1], 0.0, 1.0) * (v1 - v0)

        TAN_all = gnat.compute_lengyel_tangents(P_all, N_all, UV_all, T_all.astype(np.int32))
        return {
            "name": m_name,
            "primitives": [{
                "attributes": {
                    "POSITION": _put_arr(P_all, 5126, "VEC3", 34962, minmax=True),
                    "NORMAL": _put_arr(N_all, 5126, "VEC3", 34962),
                    "TANGENT": _put_arr(TAN_all, 5126, "VEC4", 34962),
                    "TEXCOORD_0": _put_arr(UV_all, 5126, "VEC2", 34962),
                    "TEXCOORD_1": _put_arr(UV2_all, 5126, "VEC2", 34962),
                },
                "indices": _put_arr(T_all.reshape(-1), 5123, "SCALAR", 34963),
                "material": 0,
            }],
        }

    gltf_meshes: List[Dict[str, Any]] = [_emit_mesh_obj(mesh, prop_id)]
    gltf_nodes: List[Dict[str, Any]] = [{"name": prop_id, "mesh": 0}]
    root_children: List[int] = []

    if tassel_spec is not None:
        sock_xyz, l1_v, l2_v, m_t1, m_t2 = tassel_spec
        m1_i = len(gltf_meshes)
        gltf_meshes.append(_emit_mesh_obj(m_t1, "Tassel_0"))
        m2_i = len(gltf_meshes)
        gltf_meshes.append(_emit_mesh_obj(m_t2, "Tassel_0_tip"))
        n1_i = len(gltf_nodes)
        n2_i = n1_i + 1
        root_children.append(n1_i)
        gltf_nodes.append({
            "name": "Tassel_0",
            "mesh": m1_i,
            "translation": [round(float(x), 4) for x in sock_xyz],
            "children": [n2_i],
            "extras": {"l1": round(float(l1_v), 4), "l2": round(float(l2_v), 4)},
        })
        gltf_nodes.append({
            "name": "Tassel_0_tip",
            "mesh": m2_i,
            "translation": [0.0, 0.0, round(float(l1_v), 4)],
        })

    if stage_nodes is not None:
        for st_name, st_mesh, st_tr, st_ex in stage_nodes:
            m_i = len(gltf_meshes)
            gltf_meshes.append(_emit_mesh_obj(st_mesh, f"{st_name}_mesh"))
            nd_i = len(gltf_nodes)
            root_children.append(nd_i)
            nd_obj: Dict[str, Any] = {"name": st_name, "mesh": m_i, "extras": dict(st_ex)}
            if any(abs(float(c)) > 1e-6 for c in st_tr):
                nd_obj["translation"] = [round(float(c), 4) for c in st_tr]
            gltf_nodes.append(nd_obj)

    if marker_nodes is not None:
        for mk_name, mk_tr, mk_ex in marker_nodes:
            nd_i = len(gltf_nodes)
            root_children.append(nd_i)
            gltf_nodes.append({
                "name": mk_name,
                "translation": [round(float(c), 4) for c in mk_tr],
                "extras": dict(mk_ex),
            })

    if root_children:
        gltf_nodes[0]["children"] = root_children

    images: List[Dict[str, Any]] = []
    textures: List[Dict[str, Any]] = []

    def _put_img_bytes(raw: bytes, mime: str, tag: str) -> int:
        bv_i = len(bvs)
        bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw)})
        blobs.append(raw)
        im_i = len(images)
        images.append({"bufferView": bv_i, "mimeType": mime, "name": f"{prop_id}_{tag}"})
        tx_i = len(textures)
        textures.append({"sampler": 0, "source": im_i})
        return tx_i

    alb_srgb = np.power(np.clip(alb, 0.0, 1.0), 1.0 / 2.2)
    alb_buf = io.BytesIO()
    Image.fromarray(np.rint(alb_srgb * 255.0).astype(np.uint8), "RGB").save(alb_buf, "JPEG", quality=95, subsampling=1, optimize=True)
    tx_alb = _put_img_bytes(alb_buf.getvalue(), "image/jpeg", "alb")

    orm_buf = io.BytesIO()
    Image.fromarray(np.rint(np.clip(orm_512, 0.0, 1.0) * 255.0).astype(np.uint8), "RGB").save(orm_buf, "JPEG", quality=95, subsampling=0, optimize=True)
    tx_orm = _put_img_bytes(orm_buf.getvalue(), "image/jpeg", "orm")

    nrm_buf = io.BytesIO()
    Image.fromarray(np.rint(np.clip(nrm, 0.0, 1.0) * 255.0).astype(np.uint8), "RGB").save(nrm_buf, "JPEG", quality=95, subsampling=1, optimize=True)
    tx_nrm = _put_img_bytes(nrm_buf.getvalue(), "image/jpeg", "nrm")

    mat_def: Dict[str, Any] = {
        "name": prop_id,
        "doubleSided": True,
        "pbrMetallicRoughness": {
            "baseColorFactor": [1.0, 1.0, 1.0, 1.0],
            "baseColorTexture": {"index": tx_alb},
            "metallicFactor": 1.0,
            "roughnessFactor": 1.0,
            "metallicRoughnessTexture": {"index": tx_orm},
        },
        "occlusionTexture": {"index": tx_orm, "strength": 0.90},
        "normalTexture": {"index": tx_nrm, "scale": 0.92},
    }
    if em_full is not None and em_max > 1e-4:
        em_srgb = np.power(np.clip(em_full / em_max, 0.0, 1.0), 1.0 / 2.2)
        em_buf = io.BytesIO()
        Image.fromarray(np.rint(em_srgb * 255.0).astype(np.uint8), "RGB").save(em_buf, "JPEG", quality=95)
        tx_em = _put_img_bytes(em_buf.getvalue(), "image/jpeg", "em")
        mat_def["emissiveTexture"] = {"index": tx_em}
        mat_def["emissiveFactor"] = [round(em_max, 4)] * 3

    off = 0
    packed_parts: List[bytes] = []
    for k_i, raw in enumerate(blobs):
        pad = (-off) % 4
        packed_parts.append(b"\0" * pad)
        off += pad
        bvs[k_i]["byteOffset"] = off
        bvs[k_i]["byteLength"] = len(raw)
        packed_parts.append(raw)
        off += len(raw)
    binb = b"".join(packed_parts) + b"\0" * ((-off) % 4)

    gltf_j = {
        "asset": {"version": "2.0", "generator": "Krator Kulanewa 1K PBR Prop Compiler v2"},
        "scene": 0,
        "scenes": [{"nodes": [0]}],
        "nodes": gltf_nodes,
        "meshes": gltf_meshes,
        "materials": [mat_def],
        "samplers": [{}],
        "images": images,
        "textures": textures,
        "bufferViews": bvs,
        "accessors": accs,
        "buffers": [{"byteLength": len(binb)}],
    }
    js = json.dumps(gltf_j, separators=(",", ":")).encode()
    js += b" " * ((-len(js)) % 4)
    out_path.write_bytes(
        struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb))
        + struct.pack("<II", len(js), 0x4E4F534A) + js
        + struct.pack("<II", len(binb), 0x004E4942) + binb
    )

    rec = dict(prop_meta)
    rec["id"] = prop_id
    rec.setdefault("name", rec.get("label", prop_id))
    rec["glb"] = f"pieces/props/{prop_id}.glb"
    rec.setdefault("grip", "fist")
    rec["people"] = "kulanewa"
    rec["culture_label"] = "Kulanewa Free-Towns"
    rec["godot_native"] = True
    return rec


# ===========================================================================================================
# 3. ALL 8 SCULPTED KULANEWA 1K PBR CIVIC, TRADE, SIEGE & EDIBLE HAND PROPS
# ===========================================================================================================

def build_all_kulanewa_props() -> List[Dict[str, Any]]:
    props: List[Dict[str, Any]] = []

    # -------------------------------------------------------------------------------------------------------
    # 1. `kl_ampala_clay_tablet` (`hand: "L"`, 64-sign `ampala-kiri` cylinder-sealed clay contract envelope & case w/ `Slot_Tablet_0`)
    # -------------------------------------------------------------------------------------------------------
    p1 = gnat.NativePropMesh()
    p1_tab = gnat.NativePropMesh()
    # Carved dark-cedar & paktong-cornered protective notary case (`x = -0.018..0.002`)
    add_chamfered_slab(p1, (-0.009, 0.0, 0.0), (0.010, 0.132, 0.094), mat_slot=1, n_ring=28, rows=9, pillow=0.002)
    # 4 brushed paktong corner reinforcement brackets
    for sy in (-0.118, 0.118):
        for sz in (-0.080, 0.080):
            p1.add_box((-0.007, sy, sz), (0.013, 0.018, 0.018), mat_slot=2, bevel=0.004)
    # Outer cylinder-sealed kiln-clay contract envelope (`x = 0.003..0.022`, open throat at thumb-side `-Y`!)
    add_chamfered_slab(p1, (0.012, 0.018, 0.0), (0.011, 0.106, 0.082), mat_slot=0, n_ring=28, rows=9, pillow=0.0035)
    # Cross-bound flax notary cord + rolled Baltic amber (`merevaik`) cylinder-seal bulla on top face (`+X`)
    for z_c in (-0.028, 0.028):
        add_swept_tube(p1, [(-0.020, 0.018, z_c), (0.025, 0.018, z_c)], [(0.0032, 0.084), (0.0032, 0.084)], mat_slot=2, n_seg=12)
    add_lathe_axis(p1, [(-0.024, 0.003), (-0.020, 0.015), (0.0, 0.017), (0.020, 0.015), (0.024, 0.003)], n_seg=24, mat_slot=3, offset=(0.026, 0.018, 0.0), flute_amp=0.06, flute_freq=10)
    # Detachable inner 64-sign `ampala-kiri` clay contract tablet in `Slot_Tablet_0` sliding out `-Y` (thumb side on `L`!)
    add_chamfered_slab(p1_tab, (0.0, 0.0, 0.0), (0.0075, 0.072, 0.066), mat_slot=0, n_ring=24, rows=9, pillow=0.003)
    props.append(export_kl_prop_glb(
        "kl_ampala_clay_tablet",
        p1,
        [
            {"custom_band_fn": band_ampala_clay("#c98d54")},
            {"color": "#452b1c", "metallic": 0.00, "roughness": 0.42, "pattern": "republic/folk-formline-a", "pat_mix": 0.30},
            {"custom_band_fn": band_valge_vask_paktong("#d4d8de")},
            {"custom_band_fn": band_baltic_amber()},
        ],
        {
            "label": "Kulanewa 64-Sign Ampala-Kiri Cylinder-Sealed Clay Contract Envelope & Case",
            "hand": "L",
            "kind": "tool",
            "grip": "flat",
            "upright": [1, 0, 0],
            "slots": {"Slot_Tablet_0": "ampala_inner_tablet"},
            "subset": "Kulanewa — Karum Civic & Trade",
        },
        stage_nodes=[("Slot_Tablet_0", p1_tab, (0.012, -0.088, 0.0), {"slot": "tablet_0", "prop_id": "ampala_inner_tablet"})],
    ))

    # -------------------------------------------------------------------------------------------------------
    # 2. `kl_raha_bark_draft_scroll` (`hand: "L"`, rolled birch-bark `raha` exchange draft scroll w/ Baltic amber wax seal & `paktong` stylus)
    # -------------------------------------------------------------------------------------------------------
    p2 = gnat.NativePropMesh()
    # Rolled Karelian birch-bark (`toht`) cylinder (`y = -0.165 .. +0.165`) + turned dark-birch & paktong roller finials
    add_lathe_axis(
        p2,
        [(-0.162, 0.025), (-0.110, 0.027), (-0.040, 0.0265), (0.040, 0.0265), (0.110, 0.027), (0.162, 0.025)],
        n_seg=32, mat_slot=0, flute_amp=0.025, flute_freq=5,
    )
    for sgn_y in (-1.0, 1.0):
        add_lathe_axis(
            p2,
            [(sgn_y * 0.156, 0.028), (sgn_y * 0.172, 0.031), (sgn_y * 0.186, 0.018), (sgn_y * 0.198, 0.022), (sgn_y * 0.204, 0.004)],
            n_seg=24, mat_slot=1,
        )
    # Unfurling birch-bark clearing-draft tongue curving outward toward `+X/+Z` with 64-sign ink tallies
    flap_pts = [(0.018, -0.115 + 0.029 * i, 0.022 + 0.006 * i) for i in range(9)]
    add_swept_tube(p2, flap_pts, [(0.0022, 0.038)] * 9, mat_slot=0, n_seg=16)
    # Braided Suurgild indigo silk ribbon band + dangling Baltic-amber wax bulla seal
    add_lathe_axis(p2, [(-0.016, 0.0285), (0.0, 0.0295), (0.016, 0.0285)], n_seg=28, mat_slot=3)
    rib_pts = [(0.028, 0.0, 0.006), (0.042, 0.028, 0.026), (0.048, 0.062, 0.038)]
    add_swept_tube(p2, rib_pts, [(0.003, 0.012), (0.003, 0.011), (0.003, 0.009)], mat_slot=3, n_seg=12)
    add_lathe_axis(p2, [(-0.007, 0.003), (-0.005, 0.022), (0.0, 0.025), (0.005, 0.022), (0.007, 0.003)], n_seg=24, mat_slot=2, offset=(0.050, 0.068, 0.040), scale_xz=(0.38, 1.0))
    # Faceted `paktong` notary stylus w/ Baltic-amber pommel holstered along `-Z` in leather loops
    add_lathe_axis(
        p2,
        [(-0.125, 0.0015), (-0.095, 0.0055), (0.065, 0.0062), (0.095, 0.0095), (0.112, 0.003)],
        n_seg=16, mat_slot=1, offset=(0.0, 0.0, -0.033), flute_amp=0.08, flute_freq=6,
    )
    add_lathe_axis(p2, [(0.108, 0.004), (0.120, 0.011), (0.132, 0.004)], n_seg=16, mat_slot=2, offset=(0.0, 0.0, -0.033))
    props.append(export_kl_prop_glb(
        "kl_raha_bark_draft_scroll",
        p2,
        [
            {"custom_band_fn": band_karelian_birch_bark(with_script=True)},
            {"custom_band_fn": band_valge_vask_paktong("#d6dade")},
            {"custom_band_fn": band_baltic_amber()},
            {"color": "#233d72", "metallic": 0.00, "roughness": 0.42, "pattern": "republic/saxon-borten-festive", "pat_mix": 0.60},
        ],
        {
            "label": "Kulanewa Birch-Bark Raha Exchange Draft Scroll, Amber Seal & Paktong Stylus",
            "hand": "L",
            "kind": "tool",
            "grip": "fist",
            "subset": "Kulanewa — Karum Civic & Trade",
        },
    ))

    # -------------------------------------------------------------------------------------------------------
    # 3. `kl_suurgild_amber_balance` (`hand: "R"`, `paktong` & Baltic-amber assay balance beam w/ 3-node Verlet `Tassel_0 -> Tassel_0_tip` pan)
    # -------------------------------------------------------------------------------------------------------
    p3 = gnat.NativePropMesh()
    # Turned dark-cedar & paktong grip stem (`y = -0.12 .. +0.06`) + forked Suurgild assay shears (`y = 0.06 .. 0.185`)
    add_lathe_axis(
        p3,
        [(-0.125, 0.004), (-0.110, 0.017), (-0.065, 0.013), (0.040, 0.014), (0.062, 0.020), (0.070, 0.010)],
        n_seg=24, mat_slot=2,
    )
    for yr in (-0.105, 0.052):
        add_lathe_axis(p3, [(yr - 0.008, 0.0185), (yr, 0.021), (yr + 0.008, 0.0185)], n_seg=24, mat_slot=0)
    # Forked fulcrum shears + pointer needle + Baltic amber finial cabochon at top `(0, 0.192, 0)`
    for sx in (-0.013, 0.013):
        add_swept_tube(p3, [(sx * 0.4, 0.065, 0.0), (sx, 0.135, 0.0), (sx * 0.5, 0.182, 0.0)], [(0.0045, 0.006)] * 3, mat_slot=0, n_seg=12)
    add_lathe_axis(p3, [(0.178, 0.004), (0.192, 0.015), (0.206, 0.004)], n_seg=20, mat_slot=1)
    # Horizontal `paktong` balance beam along `Z` (`z = -0.135 .. +0.145` at `y = 0.140`)
    beam_pts = [(0.0, 0.140 + 0.008 * math.cos((i - 4) * 0.25), -0.135 + 0.035 * i) for i in range(9)]
    beam_rads = [(0.0055 + 0.004 * (1.0 - abs(i - 4) / 4.0), 0.0075 + 0.005 * (1.0 - abs(i - 4) / 4.0)) for i in range(9)]
    add_swept_tube(p3, beam_pts, beam_rads, mat_slot=0, n_seg=16)
    # Counterweight faceted Baltic-amber & bronze standard weight suspended on `-Z` (`z = -0.130`)
    add_swept_tube(p3, [(0.0, 0.138, -0.130), (0.0, 0.088, -0.130)], [(0.003, 0.003), (0.003, 0.003)], mat_slot=0, n_seg=10)
    add_lathe_axis(
        p3,
        [(0.032, 0.004), (0.044, 0.024), (0.068, 0.026), (0.084, 0.014), (0.090, 0.005)],
        n_seg=20, mat_slot=1, offset=(0.0, 0.0, -0.130), flute_amp=0.08, flute_freq=8,
    )
    add_lathe_axis(p3, [(0.052, 0.027), (0.062, 0.027)], n_seg=20, mat_slot=3, offset=(0.0, 0.0, -0.130))

    # Dynamic 3-node Verlet suspended scale pan (`Tassel_0` `[0,0,0]..[0,0,0.095]` -> `Tassel_0_tip` `[0,0,0]..[0,0,0.085]`)!
    l1_3, l2_3 = 0.095, 0.085
    t1_3 = gnat.NativePropMesh()
    t2_3 = gnat.NativePropMesh()
    add_swept_tube(t1_3, [(0.0, 0.0, -0.004), (0.0, 0.0, 0.012)], [(0.008, 0.008), (0.006, 0.006)], mat_slot=3, n_seg=12)
    for kc in range(3):
        ang = kc * (2.0 * math.pi / 3.0)
        cx1, cy1 = math.cos(ang) * 0.024, math.sin(ang) * 0.024
        cx2, cy2 = math.cos(ang) * 0.046, math.sin(ang) * 0.046
        add_swept_tube(t1_3, [(0.0, 0.0, 0.006), (cx1 * 0.55, cy1 * 0.55, 0.5 * l1_3), (cx1, cy1, l1_3)], [(0.0028, 0.0028)] * 3, mat_slot=0, n_seg=8, flute_amp=0.14, flute_freq=4, twist_rad=14.0)
        add_swept_tube(t2_3, [(cx1, cy1, 0.0), (0.5 * (cx1 + cx2), 0.5 * (cy1 + cy2), 0.42 * l2_3), (cx2, cy2, 0.78 * l2_3)], [(0.0026, 0.0026)] * 3, mat_slot=0, n_seg=8, flute_amp=0.14, flute_freq=4, twist_rad=14.0)
    # Dished hammered `paktong` assay pan at `z = 0.74*l2_3 .. l2_3` + Baltic amber assay nugget resting inside pan!
    add_swept_tube(
        t2_3,
        [(0.0, 0.0, 0.74 * l2_3), (0.0, 0.0, 0.80 * l2_3), (0.0, 0.0, 0.93 * l2_3), (0.0, 0.0, l2_3)],
        [(0.050, 0.050), (0.052, 0.052), (0.036, 0.036), (0.008, 0.008)],
        mat_slot=0, n_seg=24,
    )
    add_swept_tube(t2_3, [(0.0, 0.0, 0.64 * l2_3), (0.0, 0.0, 0.75 * l2_3), (0.0, 0.0, 0.84 * l2_3)], [(0.005, 0.005), (0.018, 0.015), (0.012, 0.010)], mat_slot=1, n_seg=14)
    props.append(export_kl_prop_glb(
        "kl_suurgild_amber_balance",
        p3,
        [
            {"custom_band_fn": band_valge_vask_paktong("#d8dde3")},
            {"custom_band_fn": band_baltic_amber()},
            {"color": "#422a1c", "metallic": 0.00, "roughness": 0.40},
            {"color": "#a87c3c", "metallic": 0.94, "roughness": 0.24},
        ],
        {
            "label": "Suurgild Paktong & Baltic-Amber Assay Balance Beam",
            "hand": "R",
            "kind": "tool",
            "grip": "fist",
            "upright": [0, 1, 0],
            "tassel": {"node": "Tassel_0", "tip": "Tassel_0_tip", "l1": l1_3, "l2": l2_3},
            "subset": "Kulanewa — Karum Civic & Trade",
        },
        tassel_spec=((0.0, 0.138, 0.142), l1_3, l2_3, t1_3, t2_3),
    ))

    # -------------------------------------------------------------------------------------------------------
    # 4. `kl_ikki_uncrowned_bell` (`hand: "R"`, cast white-bronze `valge-vask` *Kellakoda* / *Uncrowned Bell* covenant muster hand-bell)
    # -------------------------------------------------------------------------------------------------------
    p4 = gnat.NativePropMesh()
    # Turned bog-oak & `valge-vask` grip (`y = -0.105 .. +0.055`)
    add_lathe_axis(
        p4,
        [(-0.108, 0.004), (-0.095, 0.020), (-0.060, 0.015), (0.025, 0.016), (0.048, 0.022)],
        n_seg=24, mat_slot=2, flute_amp=0.04, flute_freq=8,
    )
    # Deliberately flat, shorn crownless canon-yoke (`Ilma-Kuluuna` — "Uncrowned"!) at `y = 0.048 .. 0.088`
    p4.add_box((0.0, 0.068, 0.0), (0.032, 0.016, 0.024), mat_slot=0, bevel=0.004)
    for sx in (-0.022, 0.022):
        add_swept_tube(p4, [(sx, 0.052, -0.014), (sx, 0.086, 0.0), (sx, 0.052, 0.014)], [(0.0055, 0.0055)] * 3, mat_slot=0, n_seg=10)
    # Flaring octagonal-fluted cast white-bronze (`valge-vask`) *Kellakoda* bell skirt (`y = 0.082 .. 0.258`, hollow interior!)
    bell_prof = [
        (0.080, 0.006), (0.086, 0.036), (0.115, 0.042), (0.155, 0.050), (0.195, 0.064),
        (0.228, 0.082), (0.248, 0.096), (0.258, 0.098), (0.256, 0.086), (0.220, 0.072),
        (0.165, 0.043), (0.105, 0.032), (0.095, 0.005),
    ]
    add_lathe_axis(p4, bell_prof, n_seg=32, mat_slot=0, flute_amp=0.035, flute_freq=8)
    # Raised cast bronze sound-bow covenant rings (`y = 0.125, 0.215, 0.245`) + forged dark-iron clapper ball inside mouth!
    for yr, rr in ((0.125, 0.045), (0.215, 0.077), (0.244, 0.096)):
        add_lathe_axis(p4, [(yr - 0.006, rr * 0.96), (yr, rr * 1.03), (yr + 0.006, rr * 0.96)], n_seg=32, mat_slot=1)
    add_lathe_axis(
        p4,
        [(0.110, 0.006), (0.218, 0.007), (0.236, 0.022), (0.254, 0.024), (0.270, 0.012), (0.276, 0.003)],
        n_seg=20, mat_slot=3,
    )
    props.append(export_kl_prop_glb(
        "kl_ikki_uncrowned_bell",
        p4,
        [
            {"custom_band_fn": band_valge_vask_paktong("#d5dbe0", warm_bronze=False)},
            {"custom_band_fn": band_valge_vask_paktong("#c8a872", warm_bronze=True)},
            {"color": "#382418", "metallic": 0.00, "roughness": 0.46, "pattern": "republic/folk-formline-b", "pat_mix": 0.30},
            {"color": "#323740", "metallic": 0.90, "roughness": 0.34},
        ],
        {
            "label": "Talku-Küla Valge-Vask Uncrowned Covenant Muster Hand-Bell",
            "hand": "R",
            "kind": "tool",
            "grip": "fist",
            "subset": "Kulanewa — Ikki Communes",
        },
    ))

    # -------------------------------------------------------------------------------------------------------
    # 5. `kl_ikki_foundry_petard` (`kind: "mace"`, `hand: "R"`, `MC-12` hooped cast-bronze foundry petard bomb w/ slow-match `Tassel_0 -> Tassel_0_tip`)
    # -------------------------------------------------------------------------------------------------------
    p5 = gnat.NativePropMesh()
    # Foundry pigskin-wrapped ash trunnion haft (`y = -0.15 .. +0.065`) + forged iron base-plate
    add_lathe_axis(
        p5,
        [(-0.152, 0.005), (-0.138, 0.022), (-0.095, 0.017), (0.045, 0.018), (0.065, 0.032)],
        n_seg=24, mat_slot=2, flute_amp=0.05, flute_freq=6,
    )
    add_lathe_axis(p5, [(0.062, 0.034), (0.075, 0.066), (0.084, 0.064)], n_seg=28, mat_slot=3)
    # Heavy cast bell-bronze conical/pear petard mortar shell (`y = 0.080 .. 0.285`)
    pet_prof = [
        (0.080, 0.062), (0.115, 0.076), (0.160, 0.084), (0.205, 0.082),
        (0.248, 0.068), (0.275, 0.042), (0.288, 0.022), (0.294, 0.005),
    ]
    add_lathe_axis(p5, pet_prof, n_seg=32, mat_slot=0, flute_amp=0.025, flute_freq=8)
    # 3 shrunk-on `valge-vask` (`paktong`) reinforcing tension hoops + 4 side lifting/breaching lugs!
    for yh, rh in ((0.118, 0.079), (0.178, 0.087), (0.236, 0.074)):
        add_lathe_axis(p5, [(yh - 0.009, rh * 0.98), (yh, rh * 1.03), (yh + 0.009, rh * 0.98)], n_seg=32, mat_slot=1)
    for kl_i in range(4):
        ang = kl_i * (0.5 * math.pi)
        lx, lz = math.cos(ang) * 0.086, math.sin(ang) * 0.086
        add_swept_tube(p5, [(lx * 0.88, 0.155, lz * 0.88), (lx * 1.08, 0.178, lz * 1.08), (lx * 0.88, 0.202, lz * 0.88)], [(0.006, 0.008)] * 3, mat_slot=3, n_seg=10)
    # Touch-hole fuse nozzle at `(0.0, 0.282, 0.018)` + Verlet braided slow-match fuse (`Tassel_0 -> Tassel_0_tip`) w/ glowing ember!
    add_swept_tube(p5, [(0.0, 0.268, 0.010), (0.0, 0.296, 0.024)], [(0.014, 0.014), (0.011, 0.011)], mat_slot=1, n_seg=14)
    l1_5, l2_5 = 0.085, 0.095
    t1_5 = gnat.NativePropMesh()
    t2_5 = gnat.NativePropMesh()
    add_swept_tube(
        t1_5,
        [(0.0, 0.0, 0.0), (0.004, -0.006, 0.5 * l1_5), (0.0, 0.0, l1_5)],
        [(0.0065, 0.0065), (0.0062, 0.0062), (0.0060, 0.0060)],
        mat_slot=2, n_seg=12, flute_amp=0.18, flute_freq=3, twist_rad=18.0,
    )
    add_swept_tube(
        t2_5,
        [(0.0, 0.0, 0.0), (-0.004, -0.005, 0.5 * l2_5), (0.0, 0.0, 0.78 * l2_5)],
        [(0.0060, 0.0060), (0.0058, 0.0058), (0.0055, 0.0055)],
        mat_slot=2, n_seg=12, flute_amp=0.18, flute_freq=3, twist_rad=18.0,
    )
    add_swept_tube(
        t2_5,
        [(0.0, 0.0, 0.74 * l2_5), (0.0, 0.0, 0.88 * l2_5), (0.0, 0.0, l2_5)],
        [(0.0065, 0.0065), (0.0085, 0.0085), (0.0035, 0.0035)],
        mat_slot=4, n_seg=12,
    )
    props.append(export_kl_prop_glb(
        "kl_ikki_foundry_petard",
        p5,
        [
            {"color": "#9e6e38", "metallic": 0.92, "roughness": 0.30},
            {"custom_band_fn": band_valge_vask_paktong("#d2d8de")},
            {"color": "#6e5538", "metallic": 0.00, "roughness": 0.78, "pattern": "republic/streltsy-ryasy-braid", "pat_mix": 0.35},
            {"color": "#32363e", "metallic": 0.89, "roughness": 0.36},
            {"color": "#ff7820", "metallic": 0.00, "roughness": 0.30, "emissive": "#ff5e14", "emissive_energy": 2.8},
        ],
        {
            "label": "MC-12 Uncrowned Bell Hooped Cast-Bronze Foundry Petard",
            "hand": "R",
            "kind": "mace",
            "subkind": "tool",
            "blade": [0.08, 0.295],
            "tassel": {"node": "Tassel_0", "tip": "Tassel_0_tip", "l1": l1_5, "l2": l2_5},
            "subset": "Kulanewa — Ikki Communes",
        },
        tassel_spec=((0.0, 0.294, 0.024), l1_5, l2_5, t1_5, t2_5),
    ))

    # -------------------------------------------------------------------------------------------------------
    # 6. `kl_kalja_birch_tankard` (`kind: "cup"`, `hand: "R"`, `upright: [0,1,0]`, coopered Karelian birch & `paktong` *kalja* tankard w/ `Sip_0..2`)
    # -------------------------------------------------------------------------------------------------------
    p6 = gnat.NativePropMesh()
    # Carved birch D-handle at `[0,0,0]` (`z = -0.006 .. +0.028`, `y = -0.068 .. +0.072`) + coopered stave body at `(0, 0, 0.074)`
    hdl6 = [(0.0, 0.072, 0.028), (0.0, 0.056, 0.002), (0.0, 0.0, -0.006), (0.0, -0.054, 0.002), (0.0, -0.068, 0.032)]
    add_swept_tube(p6, hdl6, [(0.009, 0.014)] * 5, mat_slot=0, n_seg=16)
    # Coopered Karelian birch stave tankard body (`16`-stave fluting, hollow interior from `y = 0.112` down to `y = 0.015`)
    tk_prof = [
        (-0.095, 0.005), (-0.092, 0.064), (-0.078, 0.062), (-0.020, 0.058), (0.045, 0.054),
        (0.108, 0.050), (0.114, 0.046), (0.106, 0.042), (0.018, 0.045), (0.012, 0.004),
    ]
    add_lathe_axis(p6, tk_prof, n_seg=32, mat_slot=0, offset=(0.0, 0.0, 0.074), flute_amp=0.028, flute_freq=16)
    # 3 shrunk-on `paktong` cooperage hoops (`y = -0.074, 0.012, 0.096`)
    for yh, rh in ((-0.074, 0.063), (0.012, 0.0575), (0.096, 0.052)):
        add_lathe_axis(p6, [(yh - 0.008, rh * 0.99), (yh, rh * 1.03), (yh + 0.008, rh * 0.99)], n_seg=32, mat_slot=1, offset=(0.0, 0.0, 0.074))
    # Hinged `paktong` & Baltic-amber thumb-lever lid flipped open toward `-Z` (`z = 0.018`, `y = 0.105 .. 0.178`) for clean drinking!
    p6.add_box((0.0, 0.104, 0.024), (0.012, 0.014, 0.012), mat_slot=1, bevel=0.003)
    add_swept_tube(p6, [(0.0, 0.102, 0.012), (0.0, 0.122, -0.004)], [(0.008, 0.005), (0.011, 0.005)], mat_slot=2, n_seg=12)
    add_lathe_axis(
        p6,
        [(-0.006, 0.004), (-0.004, 0.046), (0.004, 0.048), (0.010, 0.022), (0.014, 0.004)],
        n_seg=24, mat_slot=1, offset=(0.0, 0.145, 0.016), scale_xz=(1.0, 0.28),
    )
    add_lathe_axis(p6, [(-0.008, 0.003), (0.0, 0.012), (0.008, 0.003)], n_seg=16, mat_slot=2, offset=(0.0, 0.145, 0.004))

    s6_stages = []
    for si_k, (snm, sy_l, sr_l) in enumerate([("Sip_0", 0.102, 0.042), ("Sip_1", 0.068, 0.043), ("Sip_2", 0.032, 0.044)]):
        sm_k = gnat.NativePropMesh()
        # Creamy malt-foam collar + dark *kalja* rye-beer meniscus
        add_lathe_axis(sm_k, [(-0.004, 0.003), (-0.002, sr_l * 0.98), (0.002, sr_l), (0.005, sr_l * 0.72), (0.006, 0.003)], n_seg=24, mat_slot=3 if si_k == 0 else 4)
        s6_stages.append((snm, sm_k, (0.0, sy_l, 0.074), {"stage": si_k, "edible": "drink"}))

    props.append(export_kl_prop_glb(
        "kl_kalja_birch_tankard",
        p6,
        [
            {"custom_band_fn": band_karelian_birch_bark(with_script=False)},
            {"custom_band_fn": band_valge_vask_paktong("#d5dbe0")},
            {"custom_band_fn": band_baltic_amber()},
            {"color": "#ede3cc", "metallic": 0.00, "roughness": 0.55},
            {"color": "#3d1e0e", "metallic": 0.02, "roughness": 0.12},
        ],
        {
            "label": "Coopered Karelian Birch & Paktong-Hooped Kalja Malt-Beer Tankard",
            "hand": "R",
            "kind": "cup",
            "grip": "fist",
            "upright": [0, 1, 0],
            "point": [0.036, 0.114, 0.046],
            "point_l": [0.036, -0.114, -0.102],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "subset": "Kulanewa — Civic & Tavern",
        },
        stage_nodes=s6_stages,
        marker_nodes=[("Sip_Pos", (0.036, 0.114, 0.046), {"socket": "Sip_Pos"})],
    ))

    # -------------------------------------------------------------------------------------------------------
    # 7. `kl_smoked_lamprey_rye_board` (`kind: "food"`, `hand: "R"`, smoked *Suur-Neva* lamprey & dark rye *karask* on alder trencher w/ `Bite_0..2`)
    # -------------------------------------------------------------------------------------------------------
    p7 = gnat.NativePropMesh()
    # Carved alder-wood Baltic wharf paddle-trencher (`[0,0,0]` handle -> board `z = 0.035 .. 0.215`, raised rim + paktong ferrule)
    add_swept_tube(p7, [(0.0, 0.0, -0.045), (0.0, 0.0, 0.028)], [(0.018, 0.009), (0.024, 0.010)], mat_slot=0, n_seg=16)
    add_swept_tube(p7, [(0.0, 0.0, 0.016), (0.0, 0.0, 0.032)], [(0.026, 0.012), (0.028, 0.012)], mat_slot=3, n_seg=16)
    add_chamfered_slab(p7, (0.0, 0.0, 0.125), (0.074, 0.009, 0.092), mat_slot=0, n_ring=28, rows=7, pillow=0.002)
    # Raised carved rim around alder trencher top (`y = 0.011`)
    rim_pts = [
        (math.cos(an) * 0.068, 0.011, 0.125 + math.sin(an) * 0.085)
        for an in np.linspace(0.0, 2.0 * math.pi, 21)
    ]
    add_swept_tube(p7, rim_pts, [(0.0045, 0.0055)] * 21, mat_slot=0, n_seg=10, cap_ends=False)

    b7_stages = []
    # Progressive 3-stage bites from front tip (`Bite_0`, `z=0.16..0.205`) -> middle (`Bite_1`, `z=0.105..0.16`) -> base (`Bite_2`, `z=0.05..0.105`)!
    for st_i, (st_nm, z_lo, z_hi) in enumerate([("Bite_0", 0.158, 0.205), ("Bite_1", 0.104, 0.160), ("Bite_2", 0.050, 0.106)]):
        bm = gnat.NativePropMesh()
        zc = 0.5 * (z_lo + z_hi)
        # Coiled glossy bronze-smoked *Suur-Neva* river-lamprey (*silmud*) on `-X` half of trencher
        lamp_pts = [
            (-0.028 + 0.014 * math.sin((k_l + st_i * 3) * 0.65), 0.019, z_lo + (z_hi - z_lo) * (k_l / 6.0))
            for k_l in range(7)
        ]
        lamp_r = [(0.0135 - 0.0012 * st_i, 0.0115) for _ in range(7)]
        add_swept_tube(bm, lamp_pts, lamp_r, mat_slot=1, n_seg=16, flute_amp=0.08, flute_freq=7)
        # Dark Estonian/Finnic rye *karask* / *must leib* slice wedge w/ golden butter pat on `+X` half of trencher
        add_chamfered_slab(bm, (0.030, 0.020, zc), (0.028, 0.012, 0.024), mat_slot=2, n_ring=18, rows=7, pillow=0.003)
        add_chamfered_slab(bm, (0.030, 0.033, zc), (0.014, 0.0035, 0.012), mat_slot=4, n_ring=12, rows=5, pillow=0.001)
        b7_stages.append((st_nm, bm, (0.0, 0.0, 0.0), {"stage": st_i, "edible": "food"}))

    props.append(export_kl_prop_glb(
        "kl_smoked_lamprey_rye_board",
        p7,
        [
            {"color": "#8f5c38", "metallic": 0.00, "roughness": 0.52, "pattern": "republic/folk-painted", "pat_mix": 0.22},
            {"color": "#5e3018", "metallic": 0.08, "roughness": 0.22},
            {"color": "#2e1f16", "metallic": 0.00, "roughness": 0.86},
            {"custom_band_fn": band_valge_vask_paktong("#d4d8de")},
            {"color": "#edd274", "metallic": 0.00, "roughness": 0.34},
        ],
        {
            "label": "Smoked Suur-Neva River-Lamprey & Dark Rye Karask on Alder Trencher",
            "hand": "R",
            "kind": "food",
            "grip": "flat",
            "upright": [0, 1, 0],
            "point": [0.051, 0.022, 0.196],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "subset": "Kulanewa — Civic & Tavern",
        },
        stage_nodes=b7_stages,
        marker_nodes=[("Bite_Pos", (0.051, 0.022, 0.196), {"socket": "Bite_Pos"})],
    ))

    # -------------------------------------------------------------------------------------------------------
    # 8. `kl_suudme_uktena_lantern` (`hand: "L"`, `hang: [0,0,1]`, bimetallic `paktong` & lapis-glazed *Suudme* wharf lantern w/ emissive core)
    # -------------------------------------------------------------------------------------------------------
    p8 = gnat.NativePropMesh()
    # Forged `paktong` bail ring at `[0,0,0]` hanging along `+Z` (`z = 0.0 .. 0.31`) per `hang: [0,0,1]` convention!
    for sgn in (-1.0, 1.0):
        add_swept_tube(
            p8,
            [(0.0, 0.0, 0.0), (sgn * 0.052, 0.0, 0.042), (sgn * 0.058, 0.0, 0.108)],
            [(0.0050, 0.0050)] * 3, mat_slot=0, n_seg=10,
        )
    # Miniature 5-headed bimetallic `paktong` & gilt *Uktena* river-serpent crest fanning over crown (`z = 0.068 .. 0.110`)!
    for kh, ang_u in enumerate((-0.52, -0.26, 0.0, 0.26, 0.52)):
        hx = math.sin(ang_u) * 0.046
        hz_top = 0.068 + 0.012 * abs(kh - 2)
        add_swept_tube(
            p8,
            [(hx * 0.35, 0.018, 0.106), (hx * 0.85, 0.034, 0.086), (hx, 0.044, hz_top)],
            [(0.0055, 0.0055), (0.0075, 0.0055), (0.0040, 0.0035)],
            mat_slot=0 if kh % 2 == 1 else 2, n_seg=10,
        )
    # Telescopic Rian *Bell-Mondop* / *Pyatthat* octagonal Babylonian lapis-glazed ceramic hood (`z = 0.096 .. 0.148`)
    add_swept_tube(
        p8,
        [(0.0, 0.0, 0.092), (0.0, 0.0, 0.112), (0.0, 0.0, 0.128), (0.0, 0.0, 0.146)],
        [(0.018, 0.018), (0.048, 0.048), (0.072, 0.072), (0.064, 0.064)],
        mat_slot=1, n_seg=24, flute_amp=0.05, flute_freq=8,
    )
    # 8 `paktong` protective wharf-cage mullions + warm amber-gold emissive leaded-glass lantern core (`z = 0.144 .. 0.248`)
    for km in range(8):
        am = km * (0.25 * math.pi)
        add_swept_tube(
            p8,
            [(math.cos(am) * 0.060, math.sin(am) * 0.060, 0.144), (math.cos(am) * 0.054, math.sin(am) * 0.054, 0.250)],
            [(0.0040, 0.0040)] * 2, mat_slot=0, n_seg=8,
        )
    add_swept_tube(
        p8,
        [(0.0, 0.0, 0.144), (0.0, 0.0, 0.196), (0.0, 0.0, 0.248)],
        [(0.048, 0.048), (0.052, 0.052), (0.044, 0.044)],
        mat_slot=3, n_seg=24, flute_amp=0.04, flute_freq=8,
    )
    # Lapis-glazed & gilt-hooped oil fount base (`z = 0.248 .. 0.308`)
    add_swept_tube(
        p8,
        [(0.0, 0.0, 0.248), (0.0, 0.0, 0.278), (0.0, 0.0, 0.302), (0.0, 0.0, 0.310)],
        [(0.056, 0.056), (0.060, 0.060), (0.036, 0.036), (0.010, 0.010)],
        mat_slot=1, n_seg=24, flute_amp=0.04, flute_freq=8,
    )
    add_swept_tube(p8, [(0.0, 0.0, 0.272), (0.0, 0.0, 0.284)], [(0.062, 0.062)] * 2, mat_slot=2, n_seg=24)

    props.append(export_kl_prop_glb(
        "kl_suudme_uktena_lantern",
        p8,
        [
            {"custom_band_fn": band_valge_vask_paktong("#d6dce2")},
            {"custom_band_fn": band_suudme_lapis_glaze()},
            {"color": "#e6b83c", "metallic": 0.95, "roughness": 0.21},
            {"color": "#ffca58", "metallic": 0.02, "roughness": 0.16, "emissive": "#ffab2e", "emissive_energy": 2.6, "pattern": "highlands/lattice-lantern", "pat_mix": 0.24},
        ],
        {
            "label": "Suudme-Kaarum Bimetallic Paktong, Lapis-Glaze & Uktena Wharf Lantern",
            "hand": "L",
            "kind": "tool",
            "grip": "fist",
            "hang": [0, 0, 1],
            "hang_clear": [0.08, 0.06, 0.25],
            "subset": "Kulanewa — Suudme Estuary",
        },
    ))

    return props


def verify_kulanewa_props(props_list: Sequence[Dict[str, Any]], manifest_path: Path) -> None:
    expected_ids = [
        "kl_ampala_clay_tablet",
        "kl_raha_bark_draft_scroll",
        "kl_suurgild_amber_balance",
        "kl_ikki_uncrowned_bell",
        "kl_ikki_foundry_petard",
        "kl_kalja_birch_tankard",
        "kl_smoked_lamprey_rye_board",
        "kl_suudme_uktena_lantern",
    ]
    got_ids = [p["id"] for p in props_list]
    assert got_ids == expected_ids, f"Prop ID mismatch: got {got_ids}, expected {expected_ids}"
    assert manifest_path.exists(), f"Missing manifest: {manifest_path}"

    for p in props_list:
        assert p.get("people") == "kulanewa", f"{p['id']} people != kulanewa"
        glb_p = GODOT_CHAR_DIR / p["glb"]
        assert glb_p.exists() and glb_p.stat().st_size > 12_000, f"Invalid GLB: {glb_p}"
        j, _ = glbio.read_glb(glb_p.read_bytes())
        imgs = j.get("images", [])
        assert len(imgs) >= 3, f"{p['id']} has <3 PBR textures ({len(imgs)})"
        assert all(im.get("mimeType") == "image/jpeg" for im in imgs), f"{p['id']} non-JPEG texture found!"
        node_names = {nd.get("name") for nd in j.get("nodes", [])}
        tot_tris = 0
        for m_obj in j["meshes"]:
            prim = m_obj["primitives"][0]
            at = prim["attributes"]
            assert "COLOR_0" not in at, f"{p['id']} has forbidden vertex-color surface!"
            for req in ("POSITION", "NORMAL", "TANGENT", "TEXCOORD_0", "TEXCOORD_1"):
                assert req in at, f"{p['id']} missing {req}"
            tot_tris += j["accessors"][prim["indices"]]["count"] // 3
        assert 900 <= tot_tris <= 6000, f"{p['id']} unexpected tri count {tot_tris}"

        if p["id"] == "kl_ampala_clay_tablet":
            assert "Slot_Tablet_0" in node_names and p["hand"] == "L"
        elif p["id"] in ("kl_suurgild_amber_balance", "kl_ikki_foundry_petard"):
            assert "Tassel_0" in node_names and "Tassel_0_tip" in node_names and p["hand"] == "R"
        elif p["id"] == "kl_kalja_birch_tankard":
            assert {"Sip_0", "Sip_1", "Sip_2", "Sip_Pos"}.issubset(node_names) and p["upright"] == [0, 1, 0]
        elif p["id"] == "kl_smoked_lamprey_rye_board":
            assert {"Bite_0", "Bite_1", "Bite_2", "Bite_Pos"}.issubset(node_names) and p["kind"] == "food"
        elif p["id"] == "kl_suudme_uktena_lantern":
            assert p["hand"] == "L" and p.get("hang") == [0, 0, 1]
            assert "emissiveTexture" in j["materials"][0], "Lantern missing emissiveTexture!"
        print(f"  [PROP AUDIT OK] {p['id']:<30} hand={p['hand']} kind={p['kind']:<5} tris={tot_tris:>4} size={glb_p.stat().st_size / 1024.0:>5.1f} KB")


def main() -> None:
    t0 = time.perf_counter()
    print("[kulanewa_props_native] Building 8 sculpted 1K PBR Kulanewa hand props...")
    props_list = build_all_kulanewa_props()
    elapsed = time.perf_counter() - t0
    manifest_p = gnat.write_culture_manifest(
        culture_id="kulanewa",
        people_entry=None,
        male_items=[],
        female_items=[],
        props_list=props_list,
        elapsed_sec=elapsed,
        manifest_stem="kulanewa_props",
    )
    verify_kulanewa_props(props_list, manifest_p)


if __name__ == "__main__":
    main()
