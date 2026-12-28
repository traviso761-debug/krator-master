#!/usr/bin/env python3
"""Godot-Native 1K PBR Dzagh-Vardzi Chivalric Arms, Shields, Troubadour Lute & Feast Props
(`godot/tools/godot_native_garments/dzagh_vardzi_arms_native.py`).

Sculpts & bakes 13 1K PBR (`1024x1024` JPEG Q95 Albedo + Normal + `512x512` 4:4:4 JPEG Q95 ORM,
zero bare vertex-color surfaces, strict zero-gunpowder archaic chivalry, zero white-quartz)
cultural arms, shields, musical instruments, carriers & edibles for `people: "dzagh_vardzi"`
(`LORE.md` §6.26, `kits/dzagh-vardzi/PLAN.md`):

  1.  `dv_silver_chased_broadsword`      (`sword`,  `R`, `sheath: "dv_broadsword_nephrite_scabbard"`)
  2.  `dv_broadsword_nephrite_scabbard`  (`sheath`, `L`, `for_weapon: "dv_silver_chased_broadsword"`)
  3.  `dv_nephrite_bossed_buckler`       (`shield`, `L`, `low_turn: 90`, `rot_x(180)` + `-X` outward + `+X` handle)
  4.  `dv_magnetite_heirloom_kite_shield`(`shield`, `L`, `low_turn: 90`, `rot_x(180)` + `-X` outward + `+X` handle)
  5.  `dv_skybridge_dueling_lance`       (`spear`,  `R`, 3-node Verlet `Tassel_0 -> Tassel_0_tip` silk pennant)
  6.  `dv_skarn_flanged_mace`            (`mace`,   `R`, golden-skarn & magnetite *Dzagh-Mep'e* royal mace)
  7.  `dv_gorge_ibex_horn_bow`           (`bow`,    `L`, `[0,0,0]` riser, live `"string"`, `"arrow": "dv_gorge_arrow"`, `"arrow_arm": 1.65`)
  8.  `dv_gorge_arrow`                   (`arrow`,  `R`, `for_weapon: "dv_gorge_ibex_horn_bow"`)
  9.  `dv_kindjal_dagger`                (`dagger`, `R`, silver-filigree & nephrite Caucasian *kindjal*)
  10. `dv_panduri_lute`                  (`tool`,   `L`, 3-string *Ashugh-Gmiri* *panduri* w/ `tuff-panduri-frieze` rosette)
  11. `dv_mepe_qvevri_horn_cup`          (`cup`,    `R`, `upright: [0, 1, 0]`, *khantsi* horn w/ `Sip_0`, `Sip_1`, `Sip_2`)
  12. `dv_apricot_walnut_churchkhela`    (`food`,   `R`, apricot-walnut *churchkhela* & *shotis puri* w/ `Bite_0`, `Bite_1`, `Bite_2`)
  13. `dv_nephrite_weregild_slab`        (`tool`,   `R`, sawn emerald-nephrite tally-slab w/ gold-skarn clasp & `Slot_Slab_0`)

Writes ONLY:
  - `godot/data/characters/pieces/props/dv_*.glb`
  - `godot/tools/godot_native_garments/out/dzagh_vardzi_arms_manifest.json`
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
PATTERNS_ROOT = REPO_ROOT / "core" / "materials" / "patterns"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"

for _p in (str(HERE), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
import glbio  # noqa: E402

CULTURE_ID = "dzagh_vardzi"
CULTURE_LABEL = "Petty Gorge-Kingdoms of Dzagh-Vardzi"
SUBSET_LABEL = "Dzagh-Vardzi Chivalric Arms & Troubadour Props"


def lin_c(hx: str) -> np.ndarray:
    return np.asarray(gnat.srgb_hex_to_lin(hx), dtype=np.float32)


# ===========================================================================================================
# 1. PROCEDURAL & ON-DISK 1K PBR MATERIAL BAND SYNTHESIZERS (ZERO BARE VERTEX COLORS, ZERO WHITE QUARTZ)
# ===========================================================================================================

def pbr_band_emerald_nephrite(vein_hex: str = "#38a368", base_hex: str = "#195c39") -> Callable[[int, int], Dict[str, Any]]:
    """Sawn & cabochon-polished emerald-green Crookwash nephrite jade (`metal=0.0, rough=0.16..0.22`)."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        vein1 = 0.5 + 0.5 * np.sin(u * 13.0 + 1.9 * np.sin(v * 8.0) + 0.8 * np.cos((u + v) * 17.0))
        vein2 = np.exp(-(((np.sin(u * 9.0 - v * 6.5 + 0.6 * np.sin(v * 14.0))) / 0.14) ** 2))
        saw_kerf = 0.5 + 0.5 * np.cos((v * 52.0 + 0.12 * np.sin(u * 12.0)) * 2.0 * math.pi)
        c_lo = lin_c(base_hex)
        c_hi = lin_c(vein_hex)
        c_dk = lin_c("#0e3621")
        alb = c_lo[None, None, :] * (1.0 - 0.38 * vein1[..., None]) + c_hi[None, None, :] * (0.38 * vein1[..., None])
        alb = alb * (1.0 - 0.25 * vein2[..., None]) + (c_hi * 1.18)[None, None, :] * (0.25 * vein2[..., None])
        alb = np.clip(alb * (0.94 + 0.09 * saw_kerf[..., None]), 0.0, 1.0)
        alb = np.where(((v < 0.06) | (v > 0.94))[..., None], c_dk[None, None, :], alb)
        rgh = np.clip(0.16 + 0.06 * (1.0 - vein1) + 0.02 * saw_kerf, 0.13, 0.26).astype(np.float32)
        hgt = (0.52 + 0.16 * vein1 + 0.10 * vein2 + 0.04 * saw_kerf).astype(np.float32)
        ao = np.clip(0.92 + 0.07 * vein1, 0.80, 1.0).astype(np.float32)
        return {"albedo_lin": alb.astype(np.float32), "roughness": rgh, "metallic": np.zeros((sh_h, W), np.float32), "height": hgt, "ao": ao, "normal_strength": 2.6}
    return _fn


def pbr_band_silver_niello() -> Callable[[int, int], Dict[str, Any]]:
    """Kartvelian *khmali* & *kindjal* chased silver (`metal=0.95, rough=0.20`) inlaid with jet-black niello arabesques."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        scroll = np.sin(u * 16.0 * math.pi + 1.2 * np.sin(v * 6.0 * math.pi)) * np.cos(v * 8.0 * math.pi - 0.9 * np.cos(u * 12.0 * math.pi))
        niello = (np.abs(scroll) < 0.20) & (v > 0.14) & (v < 0.86)
        border = (np.abs(v - 0.12) < 0.03) | (np.abs(v - 0.88) < 0.03)
        c_silv = lin_c("#d4dae0")
        c_niel = lin_c("#18191e")
        c_gilt = lin_c("#dbb04a")
        alb = np.where(border[..., None], c_gilt[None, None, :], np.where(niello[..., None], c_niel[None, None, :], c_silv[None, None, :]))
        pat = lib.lfs_load_pattern_pbr("talia/damascene-niello", size=256)
        if pat is not None:
            palb = gnat._tile_sample_2d(pat["albedo_lin"], sh_h, W, 3.0, 1.5)
            plum = palb.mean(axis=-1, keepdims=True)
            alb = np.clip(alb * (0.85 + 0.30 * plum), 0.0, 1.0)
        rgh = np.where(niello, 0.34, np.where(border, 0.22, 0.19)).astype(np.float32)
        met = np.where(niello, 0.35, 0.95).astype(np.float32)
        hgt = np.where(border, 0.86, np.where(niello, 0.24, 0.68)).astype(np.float32)
        ao = np.where(niello, 0.72, 0.96).astype(np.float32)
        return {"albedo_lin": alb.astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.2}
    return _fn


def pbr_band_ablaq_akhtamar() -> Callable[[int, int], Dict[str, Any]]:
    """Polychrome *Akhtamar* horizontal *ablaq* courses: apricot-rose tuff lacquer (`#c97352`) & charcoal-magnetite (`#262930`)
    fused with chip-carved `dzagh-vardzi/tuff-panduri-frieze` relief (`0` white-quartz!)."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        course = np.floor(v * 8.0).astype(np.int32)
        cv = (v * 8.0) % 1.0
        is_apricot = (course % 2) == 0
        skarn_piping = (cv < 0.08) | (cv > 0.92)
        c_apr = lin_c("#c86e4b")
        c_bas = lin_c("#262930")
        c_skn = lin_c("#d6a63e")
        alb = np.where(is_apricot[..., None], c_apr[None, None, :], c_bas[None, None, :])
        pat = lib.lfs_load_pattern_pbr("dzagh-vardzi/tuff-panduri-frieze", size=512)
        frieze_h = np.full((sh_h, W), 0.5, dtype=np.float32)
        if pat is not None:
            palb = gnat._tile_sample_2d(pat["albedo_lin"], sh_h, W, 2.0, 2.0)
            frieze_h = palb.mean(axis=-1).astype(np.float32)
            alb = np.clip(0.68 * alb + 0.32 * palb, 0.0, 1.0)
        alb = np.where(skarn_piping[..., None], c_skn[None, None, :], alb)
        rgh = np.where(skarn_piping, 0.25, np.where(is_apricot, 0.44, 0.52)).astype(np.float32)
        met = np.where(skarn_piping, 0.92, np.where(is_apricot, 0.00, 0.28)).astype(np.float32)
        hgt = np.where(skarn_piping, 0.84, 0.38 + 0.36 * frieze_h).astype(np.float32)
        ao = np.where((cv >= 0.06) & (cv <= 0.12), 0.74, 0.94).astype(np.float32)
        return {"albedo_lin": alb.astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.3}
    return _fn


def pbr_band_panduri_rosette_soundboard() -> Callable[[int, int], Dict[str, Any]]:
    """Golden-apricot seasoned cypress *panduri* soundboard inlaid with `dzagh-vardzi/tuff-panduri-frieze` rosette & silver purfling."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        grain = 0.92 + 0.08 * np.sin(u * 140.0 + 0.4 * np.sin(v * 18.0))
        dx, dy = (u - 0.5) * 2.4, (v - 0.52) * 2.4
        rr = np.hypot(dx, dy)
        ang = np.arctan2(dy, dx)
        rosette_ring = (rr >= 0.24) & (rr <= 0.46)
        sound_holes = (rr < 0.23) & ((np.abs(np.sin(ang * 3.0)) > 0.45) | (rr < 0.09))
        purfling = (u < 0.05) | (u > 0.95) | (v < 0.06) | (v > 0.94)

        c_wood = lin_c("#c78c52")
        c_dark = lin_c("#1c1410")
        c_silv = lin_c("#d5dce2")
        c_jade = lin_c("#217549")
        alb = c_wood[None, None, :] * grain[..., None]
        pat = lib.lfs_load_pattern_pbr("dzagh-vardzi/tuff-panduri-frieze", size=512)
        fh = np.full((sh_h, W), 0.5, dtype=np.float32)
        if pat is not None:
            palb = gnat._tile_sample_2d(pat["albedo_lin"], sh_h, W, 2.0, 1.0)
            fh = palb.mean(axis=-1).astype(np.float32)
            alb = np.where(rosette_ring[..., None], np.clip(0.45 * palb + 0.55 * c_jade[None, None, :], 0.0, 1.0), alb)
        alb = np.where(purfling[..., None], c_silv[None, None, :], alb)
        alb = np.where(sound_holes[..., None], c_dark[None, None, :], alb)
        rgh = np.where(purfling, 0.22, np.where(rosette_ring, 0.26, np.where(sound_holes, 0.88, 0.38))).astype(np.float32)
        met = np.where(purfling, 0.94, 0.0).astype(np.float32)
        hgt = np.where(sound_holes, 0.08, np.where(purfling, 0.80, np.where(rosette_ring, 0.35 + 0.45 * fh, 0.55 * grain))).astype(np.float32)
        ao = np.where(sound_holes, 0.32, 0.95).astype(np.float32)
        return {"albedo_lin": alb.astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.1}
    return _fn


def pbr_band_ibex_horn() -> Callable[[int, int], Dict[str, Any]]:
    """Annulated Caucasian *tur* / gorge-ibex horn (`metal=0.0, rough=0.34`) with transverse growth rings."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        ann = 0.5 + 0.5 * np.cos((v * 26.0 + 0.08 * np.sin(u * 6.0 * math.pi)) * 2.0 * math.pi)
        stri = 0.94 + 0.06 * np.sin(u * 90.0)
        c_dk = lin_c("#261c15")
        c_lt = lin_c("#594230")
        alb = (c_dk[None, None, :] * (1.0 - 0.55 * ann[..., None]) + c_lt[None, None, :] * (0.55 * ann[..., None])) * stri[..., None]
        rgh = (0.30 + 0.14 * (1.0 - ann)).astype(np.float32)
        hgt = (0.30 + 0.52 * ann).astype(np.float32)
        ao = (0.76 + 0.22 * ann).astype(np.float32)
        return {"albedo_lin": np.clip(alb, 0.0, 1.0).astype(np.float32), "roughness": rgh, "metallic": np.zeros((sh_h, W), np.float32), "height": hgt, "ao": ao, "normal_strength": 3.4}
    return _fn


# ===========================================================================================================
# 2. SCULPTED 3D PROP MESH PRIMITIVES, SHIELD ORIENTATION (`rot_x(180)` + `-X` FACE) & 1K PBR EXPORTER
# ===========================================================================================================

def add_swept_tube(
    mesh: gnat.NativePropMesh,
    spine_pts: Sequence[Tuple[float, float, float]],
    radii: Sequence[Tuple[float, float]],
    mat_slot: int = 0,
    n_seg: int = 16,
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
    n_seg: int = 22,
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


def add_fullered_blade(
    mesh: gnat.NativePropMesh,
    spine_pts: Sequence[Tuple[float, float, float]],
    widths: Sequence[float],
    thicks: Sequence[float],
    edge_dir: Tuple[float, float, float] = (0.0, 0.0, 1.0),
    mat_blade: int = 0,
    mat_fuller: Optional[int] = None,
    double_edged: bool = False,
) -> None:
    """Forged diamond/fullered blade (`edge_dir = +Z` for convex cutting edge on `R` hand) + optional inlaid fuller strip."""
    pts = np.asarray(spine_pts, dtype=np.float64)
    ed = np.asarray(edge_dir, dtype=np.float64)
    ed /= max(float(np.linalg.norm(ed)), 1e-9)
    Rn = len(pts)
    Cn = 9
    grid = np.zeros((Rn, Cn, 3), dtype=np.float32)
    uvs = np.zeros((Rn, Cn, 2), dtype=np.float32)
    uv2s = np.zeros((Rn, Cn, 2), dtype=np.float32)
    if double_edged:
        sec_e = [1.0, 0.48, 0.0, -0.48, -1.0, -0.48, 0.0, 0.48, 1.0]
        sec_s = [0.0, 0.55, 1.0, 0.55, 0.0, -0.55, -1.0, -0.55, 0.0]
    else:
        sec_e = [1.0, 0.52, 0.0, -0.45, -0.56, -0.45, 0.0, 0.52, 1.0]
        sec_s = [0.0, 0.42, 1.0, 0.88, 0.0, -0.88, -1.0, -0.42, 0.0]

    tangs, e_vecs, s_vecs = [], [], []
    for i in range(Rn):
        tang = (pts[1] - pts[0]) if i == 0 else ((pts[-1] - pts[-2]) if i == Rn - 1 else (pts[i + 1] - pts[i - 1]))
        tang /= max(float(np.linalg.norm(tang)), 1e-9)
        e_vec = ed - tang * float(np.dot(ed, tang))
        e_vec /= max(float(np.linalg.norm(e_vec)), 1e-9)
        s_vec = np.cross(tang, e_vec)
        s_vec /= max(float(np.linalg.norm(s_vec)), 1e-9)
        tangs.append(tang)
        e_vecs.append(e_vec)
        s_vecs.append(s_vec)
        w, th = float(widths[i]), 0.5 * float(thicks[i])
        vc = i / float(max(Rn - 1, 1))
        for j in range(Cn):
            grid[i, j] = pts[i] + e_vec * (sec_e[j] * w) + s_vec * (sec_s[j] * th)
            uvs[i, j] = (j / 8.0, vc)
            uv2s[i, j] = (1.0 if j in (0, 8) else (-1.0 if j == 4 else 0.0), 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_blade, uv2s=uv2s)

    if mat_fuller is not None and Rn >= 4:
        sub_r = Rn - 2
        for sgn in (1.0, -1.0):
            fg = np.zeros((sub_r, 3, 3), dtype=np.float32)
            fuv = np.zeros((sub_r, 3, 2), dtype=np.float32)
            fuv2 = np.zeros((sub_r, 3, 2), dtype=np.float32)
            for k_i in range(sub_r):
                i = k_i + 1
                w, th = float(widths[i]), 0.5 * float(thicks[i])
                vc = k_i / float(max(sub_r - 1, 1))
                e_off = -0.10 * w if not double_edged else 0.0
                for cj, u_f in enumerate((-0.24, 0.0, 0.24)):
                    fg[k_i, cj] = pts[i] + e_vecs[i] * (e_off + u_f * w) + s_vecs[i] * (sgn * (th + 0.00055))
                    fuv[k_i, cj] = (0.5 + cj * 0.25 - 0.25, vc)
                    fuv2[k_i, cj] = (0.0, 2.0 * vc - 1.0)
            mesh._append_grid(fg, fuv, mat_fuller, flip=(sgn < 0), uv2s=fuv2)


def apply_shield_left_hand_basis(mesh: gnat.NativePropMesh) -> None:
    """Apply canonical `LeftHand` shield transform (`arms-props-and-godot-native.md` §1):
    Author shield upright with front artwork along `+Z`, rear grip handle on `-Z`, top at `+Y`, right at `+X`;
    then map front `+Z -> -X` (outward from left forearm) + rear `-Z -> +X`, and apply `rot_x(180)` (`y -> -y, z -> -z`)
    with a `4°` external forearm-clearance cant so top sits at `-Y` (thumb-side on `L`) and rims clear `LeftForeArm`."""
    # Step 1: Rotate -90° about Y so authored +Z (front) -> -X (outward), -Z (handle) -> +X (palm), +X -> +Z, +Y -> +Y
    R_y = np.array([
        [0.0, 0.0, -1.0],
        [0.0, 1.0,  0.0],
        [1.0, 0.0,  0.0],
    ], dtype=np.float32)
    # Step 2: Apply exact `rot_x(180)` (`(x, y, z) -> (x, -y, -z)`) so authored top `+Y` -> `-Y` (LeftHand thumb-side!)
    R_x180 = np.array([
        [1.0,  0.0,  0.0],
        [0.0, -1.0,  0.0],
        [0.0,  0.0, -1.0],
    ], dtype=np.float32)
    # Step 3: Slight 4° external forearm-clearance tilt around Z so proximal `+Y` rim tips slightly outward (`-X`)
    ca, sa = math.cos(math.radians(4.0)), math.sin(math.radians(4.0))
    R_cant = np.array([
        [ca, -sa, 0.0],
        [sa,  ca, 0.0],
        [0.0, 0.0, 1.0],
    ], dtype=np.float32)
    M = R_cant @ R_x180 @ R_y  # det(M) == +1.0 (proper rotation, preserves triangle winding!)
    for idx in range(len(mesh.P)):
        mesh.P[idx] = (mesh.P[idx] @ M.T).astype(np.float32)
        mesh.N[idx] = (mesh.N[idx] @ M.T).astype(np.float32)


def make_verlet_pennant_pair(
    l1: float,
    l2: float,
    width_top: float,
    width_mid: float,
    slot_a: int,
    slot_b: int,
) -> Tuple[gnat.NativePropMesh, gnat.NativePropMesh]:
    """Build 3-node Verlet silk pennant (`Tassel_0` `[0,0,0]..[0,0,+l1]` -> `Tassel_0_tip` `[0,0,0]..[0,0,+l2]`)."""
    t1 = gnat.NativePropMesh()
    add_swept_tube(
        t1,
        [(0.0, 0.0, 0.0), (0.0, 0.0, 0.50 * l1), (0.0, 0.0, l1)],
        [(0.004, width_top), (0.0035, 0.92 * width_top), (0.003, width_mid)],
        mat_slot=slot_a, n_seg=12,
    )
    t2 = gnat.NativePropMesh()
    # Twin forked swallowtail silk pennant tails spanning `[0,0,0]..[0,0,+l2]`
    for sgn in (-1.0, 1.0):
        add_swept_tube(
            t2,
            [(0.0, sgn * 0.35 * width_mid, 0.0), (0.0, sgn * 0.52 * width_mid, 0.55 * l2), (0.0, sgn * 0.65 * width_mid, l2)],
            [(0.0028, 0.46 * width_mid), (0.0024, 0.34 * width_mid), (0.0015, 0.08 * width_mid)],
            mat_slot=slot_b, n_seg=10,
        )
    return t1, t2


def export_dv_prop_glb(
    prop_id: str,
    mesh: gnat.NativePropMesh,
    slot_materials: Sequence[Dict[str, Any]],
    prop_meta: Dict[str, Any],
    tassel_spec: Optional[Tuple[Tuple[float, float, float], float, float, gnat.NativePropMesh, gnat.NativePropMesh]] = None,
    stage_nodes: Optional[Sequence[Tuple[str, gnat.NativePropMesh, Tuple[float, float, float], Dict[str, Any]]]] = None,
    marker_nodes: Optional[Sequence[Tuple[str, Tuple[float, float, float], Dict[str, Any]]]] = None,
) -> Dict[str, Any]:
    """Export a 1024x1024 JPEG Q95 Albedo + Normal + 512x512 4:4:4 JPEG Q95 ORM prop `.glb` with zero bare vertex colors."""
    assert prop_id.startswith("dv_"), f"Prop ID {prop_id!r} must start with 'dv_'"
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
            col_lin = lin_c(sm["color"]) if isinstance(sm["color"], str) else np.asarray(sm["color"], dtype=np.float32)
            met = float(sm.get("metallic", 0.0))
            rgh = float(sm.get("roughness", 0.50))
            relief = str(sm.get("relief", "watered_fluted" if met > 0.5 else "quilted_kazaghand"))
            hgt_s, ao_s, _ = gnat._procedural_relief(relief, sh, W, 0.28, 0.36)
            nrm_s = gnat._sobel_height_to_normal(hgt_s, 2.8)
            alb_s = np.clip(col_lin[None, None, :] * (0.86 + 0.28 * hgt_s[..., None]), 0.0, 1.0)
            pat_rel = sm.get("pattern")
            if pat_rel:
                pat = lib.lfs_load_pattern_pbr(str(pat_rel), size=512)
                if pat is not None:
                    palb = gnat._tile_sample_2d(pat["albedo_lin"], sh, W, 2.2, 1.4)
                    pnrm = gnat._tile_sample_2d(pat["normal_xyz"], sh, W, 2.2, 1.4)
                    prgh = gnat._tile_sample_2d(pat["roughness"], sh, W, 2.2, 1.4)
                    mix_a = float(sm.get("pat_mix", 0.52))
                    alb_s = alb_s * (1.0 - mix_a) + palb * mix_a
                    nrm_s = gnat._blend_rnm(nrm_s, pnrm, 0.72)
                    rgh_arr = np.clip(0.55 * rgh + 0.45 * prgh, 0.12, 0.92)
                else:
                    rgh_arr = np.full((sh, W), rgh, dtype=np.float32)
            else:
                rgh_arr = np.full((sh, W), rgh, dtype=np.float32)
            alb[y0:y1] = alb_s
            ao_1k[y0:y1] = ao_s
            rgh_1k[y0:y1] = rgh_arr
            met_1k[y0:y1] = met
            nrm[y0:y1] = np.clip(nrm_s * 0.5 + 0.5, 0.0, 1.0)

    # 512x512 ORM (`R=AO, G=Roughness, B=Metallic`)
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
        T_all = np.concatenate(m_obj.T, axis=0).astype(np.uint16)

        UV_all = UV_raw.copy()
        for si in range(n_slots):
            mask = M_all == si
            v0 = (si * band_h + 2.5) / H
            v1 = (((si + 1) * band_h if si < n_slots - 1 else H) - 2.5) / H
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

    gltf_meshes: List[Dict[str, Any]] = []
    root_children: List[int] = []
    gltf_meshes.append(_emit_mesh_obj(mesh, prop_id))
    gltf_nodes: List[Dict[str, Any]] = [{"name": prop_id, "mesh": 0}]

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

    def _put_img_jpeg(rgb01: np.ndarray, is_srgb: bool, tag: str, subsampling: int) -> int:
        vis = np.power(np.clip(rgb01, 0.0, 1.0), 1.0 / 2.2) if is_srgb else np.clip(rgb01, 0.0, 1.0)
        buf = io.BytesIO()
        Image.fromarray(np.rint(vis * 255.0).astype(np.uint8), "RGB").save(buf, "JPEG", quality=95, subsampling=subsampling, optimize=True)
        raw = buf.getvalue()
        bv_i = len(bvs)
        bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw)})
        blobs.append(raw)
        im_i = len(images)
        images.append({"bufferView": bv_i, "mimeType": "image/jpeg", "name": f"{prop_id}_{tag}"})
        tx_i = len(textures)
        textures.append({"sampler": 0, "source": im_i})
        return tx_i

    tx_alb = _put_img_jpeg(alb, True, "alb", subsampling=1)
    tx_orm = _put_img_jpeg(orm_512, False, "orm", subsampling=0)
    tx_nrm = _put_img_jpeg(nrm, False, "nrm", subsampling=1)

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
        "normalTexture": {"index": tx_nrm, "scale": 0.90},
    }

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
        "asset": {"version": "2.0", "generator": "Krator Dzagh-Vardzi 1K Prop Compiler v2"},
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
    rec["people"] = CULTURE_ID
    rec["culture_label"] = CULTURE_LABEL
    rec["subset"] = SUBSET_LABEL
    rec.setdefault("grip", "fist")
    rec["godot_native"] = True
    return rec


# ===========================================================================================================
# 3. BUILD ALL 13 DZAGH-VARDZI 1K PBR CHIVALRIC ARMS, SHIELDS, LUTE & FEAST PROPS
# ===========================================================================================================

def build_all_dzagh_vardzi_props() -> List[Dict[str, Any]]:
    props: List[Dict[str, Any]] = []

    # 1. `dv_silver_chased_broadsword` (`kind: "sword"`, `hand: "R"`, linked `sheath: "dv_broadsword_nephrite_scabbard"`)
    m_swd = gnat.NativePropMesh()
    # Crimson leather & silver-wire grip (`y = -0.105 .. +0.060`), gilt-skarn & emerald-nephrite cross-medallion pommel (`y = -0.145`)
    add_lathe_axis(m_swd, [(-0.108, 0.011), (-0.092, 0.017), (-0.04, 0.016), (0.02, 0.017), (0.058, 0.020)], n_seg=18, mat_slot=3, scale_xz=(0.72, 1.15), flute_amp=0.06, flute_freq=6)
    add_lathe_axis(m_swd, [(-0.028, 0.004), (-0.022, 0.028), (0.0, 0.032), (0.022, 0.028), (0.028, 0.004)], n_seg=20, mat_slot=2, offset=(0.0, -0.128, 0.0), scale_xz=(0.45, 1.0))
    # Raised 3D emerald-nephrite cross-medallion on pommel faces (`±X`)
    m_swd.add_box((0.0, -0.128, 0.0), (0.016, 0.021, 0.007), mat_slot=1, bevel=0.002)
    m_swd.add_box((0.0, -0.128, 0.0), (0.016, 0.007, 0.021), mat_slot=1, bevel=0.002)
    # Down-curved Kartvelian silver-niello quillons (`z = -0.088 .. +0.088`) + nephrite cabochon langet
    add_swept_tube(
        m_swd,
        [(0.0, 0.056, -0.088), (0.0, 0.068, -0.046), (0.0, 0.070, 0.0), (0.0, 0.068, 0.046), (0.0, 0.056, 0.088)],
        [(0.009, 0.009), (0.011, 0.013), (0.014, 0.018), (0.011, 0.013), (0.009, 0.009)],
        mat_slot=0, n_seg=14,
    )
    m_swd.add_box((0.0, 0.072, 0.0), (0.016, 0.018, 0.014), mat_slot=1, bevel=0.003)
    # 300-year heirloom Kartvelian *khmali* broadsword blade (`y = 0.080 .. 0.865`, convex cutting edge `+Z`, silver-niello fuller!)
    swd_spine = [
        (0.0, 0.078, 0.0),
        (0.0, 0.220, 0.004),
        (0.0, 0.380, 0.012),
        (0.0, 0.540, 0.020),
        (0.0, 0.690, 0.024),
        (0.0, 0.805, 0.018),
        (0.0, 0.865, 0.004),
    ]
    add_fullered_blade(
        m_swd, swd_spine,
        widths=[0.026, 0.025, 0.024, 0.023, 0.021, 0.014, 0.002],
        thicks=[0.0085, 0.0080, 0.0072, 0.0065, 0.0056, 0.0040, 0.0014],
        edge_dir=(0.0, 0.0, 1.0), mat_blade=4, mat_fuller=0, double_edged=False,
    )
    props.append(export_dv_prop_glb(
        "dv_silver_chased_broadsword", m_swd,
        [
            {"custom_band_fn": pbr_band_silver_niello()},
            {"custom_band_fn": pbr_band_emerald_nephrite()},
            {"color": "#d6a43c", "metallic": 0.94, "roughness": 0.23, "pattern": "dzagh-vardzi/tuff-panduri-frieze", "pat_mix": 0.25},
            {"color": "#821a20", "metallic": 0.00, "roughness": 0.56, "pattern": "court/brocade", "pat_mix": 0.35},
            {"color": "#d6dce4", "metallic": 0.96, "roughness": 0.18},
        ],
        {
            "label": "Heirloom Kartvelian Silver-Niello & Nephrite-Pommel Khmali Broadsword",
            "slot": "hand", "hand": "R", "kind": "sword",
            "blade": [0.085, 0.865],
            "sheath": "dv_broadsword_nephrite_scabbard",
        },
    ))

    # 2. `dv_broadsword_nephrite_scabbard` (`kind: "sheath"`, `hand: "L"`, `for_weapon: "dv_silver_chased_broadsword"`)
    # Mouth near `[0, 0.045, 0]`, chape extending down `-Y` curving gently toward `+Z` (`arms-props-and-godot-native.md` §1)
    m_scb = gnat.NativePropMesh()
    scb_pts = [
        (0.0, 0.048, 0.0),
        (0.0, -0.060, 0.003),
        (0.0, -0.220, 0.010),
        (0.0, -0.400, 0.022),
        (0.0, -0.570, 0.036),
        (0.0, -0.695, 0.046),
        (0.0, -0.755, 0.052),
    ]
    add_swept_tube(
        m_scb, scb_pts,
        [(0.013, 0.029), (0.012, 0.027), (0.0115, 0.026), (0.011, 0.025), (0.010, 0.023), (0.0085, 0.017), (0.004, 0.006)],
        mat_slot=0, n_seg=18,
    )
    # Gilt-skarn locket throat (`y = +0.050 .. -0.035`), mid suspension bands, & chape (`y = -0.61 .. -0.758`)
    add_swept_tube(m_scb, [(0.0, 0.050, 0.0), (0.0, -0.035, 0.002)], [(0.0148, 0.0315), (0.0138, 0.0295)], mat_slot=1, n_seg=18)
    add_swept_tube(m_scb, [(0.0, -0.245, 0.011), (0.0, -0.305, 0.015)], [(0.0135, 0.0280)] * 2, mat_slot=3, n_seg=18)
    add_swept_tube(m_scb, [(0.0, -0.610, 0.039), (0.0, -0.700, 0.046), (0.0, -0.760, 0.053)], [(0.0115, 0.0245), (0.0098, 0.0185), (0.006, 0.008)], mat_slot=1, n_seg=18)
    # Sawn polished emerald-nephrite scabbard plaques inlaid along both cheeks (`±X`)
    for yc_p, zc_p in ((-0.135, 0.006), (-0.395, 0.022), (-0.535, 0.033)):
        m_scb.add_box((0.0, yc_p, zc_p), (0.0138, 0.042, 0.015), mat_slot=2, bevel=0.003)
    props.append(export_dv_prop_glb(
        "dv_broadsword_nephrite_scabbard", m_scb,
        [
            {"color": "#851b21", "metallic": 0.00, "roughness": 0.48, "pattern": "dzagh-vardzi/tuff-panduri-frieze", "pat_mix": 0.30},
            {"color": "#d8a63d", "metallic": 0.94, "roughness": 0.23, "pattern": "dzagh-vardzi/tuff-panduri-frieze", "pat_mix": 0.28},
            {"custom_band_fn": pbr_band_emerald_nephrite()},
            {"custom_band_fn": pbr_band_silver_niello()},
        ],
        {
            "label": "Crimson-Leather, Gilt-Skarn & Sawn-Nephrite Broadsword Scabbard",
            "hand": "L", "kind": "sheath",
            "for_weapon": "dv_silver_chased_broadsword",
        },
    ))

    # 3. `dv_nephrite_bossed_buckler` (`kind: "shield"`, `hand: "L"`, `low_turn: 90`, `rot_x(180)` + `-X` outward + `+X` handle)
    # Authored in `(front=+Z, handle=-Z, top=+Y)` then transformed by `apply_shield_left_hand_basis` (`+Z -> -X`, `rot_x(180)`)!
    m_bkl = gnat.NativePropMesh()
    n_seg_b = 32
    bkl_rings = [
        (0.002, 0.106, 0),  # Cabochon emerald-nephrite central boss (`r <= 0.062`)
        (0.046, 0.098, 0),
        (0.064, 0.084, 2),  # Gilt-skarn bezel collar (`0.064 .. 0.084`)
        (0.084, 0.078, 2),
        (0.088, 0.076, 1),  # Concentric fluted dark-magnetite & tin-bronze buckler field (`0.088 .. 0.196`)
        (0.145, 0.062, 1),
        (0.194, 0.048, 1),
        (0.198, 0.047, 2),  # Chip-carved `tuff-panduri-frieze` bronze rosette rim (`0.198 .. 0.242`)
        (0.242, 0.038, 2),
    ]
    for si_b in range(len(bkl_rings) - 1):
        r0_b, z0_b, m_id = bkl_rings[si_b]
        r1_b, z1_b, _ = bkl_rings[si_b + 1]
        for is_back, dz_w, m_use in ((False, 0.0, m_id), (True, -0.011, 3)):
            g_s = np.zeros((2, n_seg_b + 1, 3), dtype=np.float32)
            uv_s = np.zeros((2, n_seg_b + 1, 2), dtype=np.float32)
            uv2_s = np.zeros((2, n_seg_b + 1, 2), dtype=np.float32)
            for ri_s, (rv, zv) in enumerate(((r0_b, z0_b), (r1_b, z1_b))):
                for cj_s in range(n_seg_b + 1):
                    ang = (cj_s % n_seg_b) * (2.0 * math.pi / n_seg_b)
                    g_s[ri_s, cj_s] = (math.cos(ang) * rv, math.sin(ang) * rv, zv + dz_w)
                    uv_s[ri_s, cj_s] = (cj_s / float(n_seg_b), rv / 0.242)
                    uv2_s[ri_s, cj_s] = (0.0, 2.0 * (rv / 0.242) - 1.0)
            m_bkl._append_grid(g_s, uv_s, m_use, flip=(not is_back), uv2s=uv2_s)
    # 12 radial silver-niello ribs & rim rivets on front (`+Z`), plus rear grip handle on `-Z` (becomes `+X` after transform!)
    for k_r in range(12):
        ang_r = 2.0 * math.pi * k_r / 12.0
        cx_r, cy_r = math.cos(ang_r), math.sin(ang_r)
        add_swept_tube(
            m_bkl,
            [(cx_r * 0.082, cy_r * 0.082, 0.079), (cx_r * 0.196, cy_r * 0.196, 0.050)],
            [(0.0045, 0.0075), (0.0040, 0.0065)], mat_slot=4, n_seg=8,
        )
        m_bkl.add_box((cx_r * 0.220, cy_r * 0.220, 0.044), (0.008, 0.008, 0.006), mat_slot=4, bevel=0.002)
    # Rear fist grip bar (`z = +0.028 -> -0.008` in authored space => `x = -0.028 -> +0.008` rear `+X` handle!)
    add_swept_tube(
        m_bkl,
        [(0.0, -0.078, 0.032), (0.0, -0.052, -0.008), (0.0, 0.052, -0.008), (0.0, 0.078, 0.032)],
        [(0.012, 0.012)] * 4, mat_slot=3, n_seg=12,
    )
    apply_shield_left_hand_basis(m_bkl)
    props.append(export_dv_prop_glb(
        "dv_nephrite_bossed_buckler", m_bkl,
        [
            {"custom_band_fn": pbr_band_emerald_nephrite()},
            {"color": "#31353d", "metallic": 0.91, "roughness": 0.30, "pattern": "talia/damascene-niello", "pat_mix": 0.25},
            {"color": "#b87e3c", "metallic": 0.93, "roughness": 0.25, "pattern": "dzagh-vardzi/tuff-panduri-frieze", "pat_mix": 0.45},
            {"color": "#6d201c", "metallic": 0.00, "roughness": 0.62},
            {"custom_band_fn": pbr_band_silver_niello()},
        ],
        {
            "label": "Caucasian Bronze & Magnetite Buckler w/ Cabochon Nephrite Boss",
            "slot": "shield", "hand": "L", "kind": "shield", "low_turn": 90,
        },
    ))

    # 4. `dv_magnetite_heirloom_kite_shield` (`kind: "shield"`, `hand: "L"`, `low_turn: 90`, `rot_x(180)` + `-X` outward + `+X` handle)
    # Authored upright (`y = +0.46` wide rounded top -> `y = -0.52` tapered kite point; `apply_shield_left_hand_basis` maps
    # `+Z` front -> `-X` outward, `-Z` handle -> `+X` palm, and `rot_x(180)` maps `+Y` wide top -> `-Y` LeftHand thumb-side!)
    m_kit = gnat.NativePropMesh()
    kite_rows = [
        (0.46, 0.145, 0.044),
        (0.40, 0.245, 0.052),
        (0.28, 0.275, 0.058),
        (0.12, 0.262, 0.058),
        (-0.06, 0.222, 0.054),
        (-0.24, 0.160, 0.048),
        (-0.40, 0.088, 0.040),
        (-0.52, 0.016, 0.032),
    ]
    R_k, C_k = len(kite_rows), 15
    for is_back, dz_off, m_use in ((False, 0.0, 0), (True, -0.014, 3)):
        gk = np.zeros((R_k, C_k, 3), dtype=np.float32)
        uvk = np.zeros((R_k, C_k, 2), dtype=np.float32)
        uv2k = np.zeros((R_k, C_k, 2), dtype=np.float32)
        for ri_k, (yv, hw, zc) in enumerate(kite_rows):
            vk = ri_k / float(R_k - 1)
            for cj_k in range(C_k):
                uk = (cj_k / float(C_k - 1)) * 2.0 - 1.0
                arch = 0.052 * (1.0 - uk * uk) * (0.45 + 0.55 * (1.0 - vk))
                gk[ri_k, cj_k] = (uk * hw, yv, zc + arch + dz_off)
                uvk[ri_k, cj_k] = (0.5 + 0.5 * uk, vk)
                uv2k[ri_k, cj_k] = (uk, 2.0 * vk - 1.0)
        m_kit._append_grid(gk, uvk, m_use, flip=is_back, uv2s=uv2k)

    # Heavy riveted tin-bronze & dark-magnetite border moulding around kite perimeter
    perim_l = [(-hw, yv, zc + 0.002) for (yv, hw, zc) in kite_rows]
    perim_r = [(hw, yv, zc + 0.002) for (yv, hw, zc) in reversed(kite_rows)]
    perim_loop = perim_l + perim_r + [perim_l[0]]
    add_swept_tube(m_kit, perim_loop, [(0.014, 0.012)] * len(perim_loop), mat_slot=2, n_seg=10)

    # Raised 3D *Akhtamar* emerald-nephrite cross-medallion & golden-skarn central umbo (`y = +0.14`)
    add_swept_tube(m_kit, [(0.0, -0.08, 0.112), (0.0, 0.14, 0.116), (0.0, 0.34, 0.108)], [(0.020, 0.008), (0.024, 0.010), (0.020, 0.008)], mat_slot=1, n_seg=10)
    add_swept_tube(m_kit, [(-0.16, 0.14, 0.104), (0.0, 0.14, 0.117), (0.16, 0.14, 0.104)], [(0.020, 0.008), (0.024, 0.010), (0.020, 0.008)], mat_slot=1, n_seg=10)
    add_lathe_axis(m_kit, [(-0.008, 0.052), (0.0, 0.056), (0.014, 0.036), (0.024, 0.004)], n_seg=20, mat_slot=4, offset=(0.0, 0.14, 0.114), scale_xz=(1.0, 1.0))
    for bx, by, bz in ((-0.16, 0.14, 0.108), (0.16, 0.14, 0.108), (0.0, 0.34, 0.112), (0.0, -0.08, 0.115)):
        m_kit.add_box((bx, by, bz), (0.018, 0.018, 0.008), mat_slot=4, bevel=0.003)

    # Rear crimson-leather arm pad & `+X` grip handle (`z = -0.012` in authored space => `x = +0.012` after transform!)
    m_kit.add_box((0.0, 0.04, 0.036), (0.068, 0.145, 0.010), mat_slot=3, bevel=0.004)
    add_swept_tube(
        m_kit,
        [(0.0, -0.075, 0.038), (0.0, -0.052, -0.012), (0.0, 0.052, -0.012), (0.0, 0.075, 0.038)],
        [(0.012, 0.013)] * 4, mat_slot=3, n_seg=12,
    )
    apply_shield_left_hand_basis(m_kit)
    props.append(export_dv_prop_glb(
        "dv_magnetite_heirloom_kite_shield", m_kit,
        [
            {"custom_band_fn": pbr_band_ablaq_akhtamar()},
            {"custom_band_fn": pbr_band_emerald_nephrite()},
            {"color": "#a87236", "metallic": 0.93, "roughness": 0.27, "pattern": "dzagh-vardzi/tuff-panduri-frieze", "pat_mix": 0.35},
            {"color": "#6e1b1f", "metallic": 0.00, "roughness": 0.56, "pattern": "highlands/harlequin-dark", "pat_mix": 0.25},
            {"color": "#daa83e", "metallic": 0.95, "roughness": 0.22},
        ],
        {
            "label": "Akhtamar Ablaq, Magnetite & Nephrite-Cross Heirloom Kite Shield",
            "slot": "shield", "hand": "L", "kind": "shield", "low_turn": 90,
        },
    ))

    # 5. `dv_skybridge_dueling_lance` (`kind: "spear"`, `hand: "R"`, 3-node Verlet `Tassel_0 -> Tassel_0_tip` silk pennant!)
    m_lnc = gnat.NativePropMesh()
    add_lathe_axis(m_lnc, [(-0.68, 0.004), (-0.58, 0.019), (-0.54, 0.016), (-0.12, 0.017), (0.14, 0.018), (1.12, 0.015), (1.19, 0.022)], n_seg=16, mat_slot=0)
    # Bronze butt-spike (`y = -0.68 .. -0.55`), crimson leather grip (`y = -0.10 .. +0.14`), & flared bronze vamplate (`y = +0.16`)
    add_lathe_axis(m_lnc, [(-0.68, 0.004), (-0.58, 0.020), (-0.54, 0.017)], n_seg=16, mat_slot=1)
    add_lathe_axis(m_lnc, [(-0.10, 0.0185), (0.14, 0.0195)], n_seg=16, mat_slot=3)
    add_lathe_axis(m_lnc, [(0.14, 0.020), (0.165, 0.056), (0.185, 0.026)], n_seg=20, mat_slot=1)
    # Nephrite & skarn socket collar (`y = 1.11 .. 1.20`) + lugged tin-bronze & magnetite leaf spearhead (`y = 1.20 .. 1.62`)
    add_lathe_axis(m_lnc, [(1.11, 0.018), (1.15, 0.025), (1.20, 0.022)], n_seg=18, mat_slot=2)
    add_swept_tube(m_lnc, [(0.0, 1.205, -0.058), (0.0, 1.215, 0.0), (0.0, 1.205, 0.058)], [(0.006, 0.008), (0.012, 0.015), (0.006, 0.008)], mat_slot=1, n_seg=10)
    add_fullered_blade(
        m_lnc,
        [(0.0, 1.19, 0.0), (0.0, 1.29, 0.0), (0.0, 1.42, 0.0), (0.0, 1.54, 0.0), (0.0, 1.62, 0.0)],
        widths=[0.020, 0.036, 0.028, 0.015, 0.002],
        thicks=[0.014, 0.012, 0.009, 0.006, 0.0015],
        edge_dir=(0.0, 0.0, 1.0), mat_blade=1, mat_fuller=4, double_edged=True,
    )
    t1_lnc, t2_lnc = make_verlet_pennant_pair(0.16, 0.18, 0.036, 0.032, 3, 3)
    props.append(export_dv_prop_glb(
        "dv_skybridge_dueling_lance", m_lnc,
        [
            {"color": "#662f20", "metallic": 0.00, "roughness": 0.44},
            {"color": "#b0783a", "metallic": 0.93, "roughness": 0.25, "pattern": "dzagh-vardzi/tuff-panduri-frieze", "pat_mix": 0.28},
            {"custom_band_fn": pbr_band_emerald_nephrite()},
            {"color": "#9c1e24", "metallic": 0.00, "roughness": 0.42, "pattern": "court/brocade", "pat_mix": 0.65},
            {"color": "#2f333b", "metallic": 0.91, "roughness": 0.28},
        ],
        {
            "label": "Red-Cypress & Tin-Bronze Sky-Bridge Dueling Lance w/ Silk Pennant",
            "slot": "hand", "hand": "R", "kind": "spear",
            "blade": [1.18, 1.62],
            "support": [0.0, -0.32, 0.0, 0.0, 0.36, 0.0],
        },
        tassel_spec=((0.0, 1.145, -0.018), 0.16, 0.18, t1_lnc, t2_lnc),
    ))

    # 6. `dv_skarn_flanged_mace` (`kind: "mace"`, `hand: "R"`, golden-skarn & magnetite-banded *Dzagh-Mep'e* royal flanged mace)
    m_mac = gnat.NativePropMesh()
    add_lathe_axis(m_mac, [(-0.18, 0.005), (-0.165, 0.024), (-0.135, 0.016), (0.06, 0.017), (0.34, 0.019), (0.53, 0.024), (0.585, 0.004)], n_seg=18, mat_slot=2)
    # Magnetite spiral shaft bands & crimson grip + nephrite pommel jewel
    for yr in (-0.15, 0.08, 0.24, 0.35, 0.525):
        add_lathe_axis(m_mac, [(yr - 0.010, 0.022), (yr, 0.025), (yr + 0.010, 0.022)], n_seg=18, mat_slot=1)
    add_lathe_axis(m_mac, [(-0.13, 0.018), (0.07, 0.0185)], n_seg=18, mat_slot=4)
    add_lathe_axis(m_mac, [(0.53, 0.020), (0.555, 0.028), (0.585, 0.004)], n_seg=16, mat_slot=3)
    # 8 radial golden-skarn royal flanges (`y = 0.355 .. 0.525`)
    for kf in range(8):
        ang = kf * (math.pi / 4.0)
        cx_f, cz_f = math.cos(ang), math.sin(ang)
        fl_pts = [
            (cx_f * 0.022, 0.355, cz_f * 0.022),
            (cx_f * 0.056, 0.395, cz_f * 0.056),
            (cx_f * 0.068, 0.445, cz_f * 0.068),
            (cx_f * 0.054, 0.495, cz_f * 0.054),
            (cx_f * 0.022, 0.525, cz_f * 0.022),
        ]
        add_swept_tube(m_mac, fl_pts, [(0.005, 0.012), (0.0055, 0.024), (0.006, 0.028), (0.0055, 0.022), (0.005, 0.010)], mat_slot=0, n_seg=10)
    props.append(export_dv_prop_glb(
        "dv_skarn_flanged_mace", m_mac,
        [
            {"color": "#dca93c", "metallic": 0.95, "roughness": 0.22, "pattern": "dzagh-vardzi/tuff-panduri-frieze", "pat_mix": 0.30},
            {"color": "#2b2f37", "metallic": 0.92, "roughness": 0.29},
            {"color": "#612b1d", "metallic": 0.00, "roughness": 0.45},
            {"custom_band_fn": pbr_band_emerald_nephrite()},
            {"color": "#881b21", "metallic": 0.00, "roughness": 0.52, "pattern": "court/brocade", "pat_mix": 0.40},
        ],
        {
            "label": "Dzagh-Mep'e Golden-Skarn & Magnetite-Banded Royal Flanged Mace",
            "slot": "hand", "hand": "R", "kind": "mace",
            "blade": [0.35, 0.585],
        },
    ))

    # 7. `dv_gorge_ibex_horn_bow` (`kind: "bow"`, `hand: "L"`, `[0,0,0]` riser, live `"string"`, `"arrow": "dv_gorge_arrow"`, `"arrow_arm": 1.65`)
    # ZERO static bowstring vertices; limbs extend `±Y`, string nocks at `(0, ±0.62, -0.095)`!
    m_bow = gnat.NativePropMesh()
    bow_stations = [
        (0.0, -0.635, -0.098),
        (0.0, -0.620, -0.095),
        (0.0, -0.530, -0.048),
        (0.0, -0.390, 0.012),
        (0.0, -0.220, 0.022),
        (0.0, -0.085, 0.006),
        (0.0, 0.000, 0.000),
        (0.0, 0.085, 0.006),
        (0.0, 0.220, 0.022),
        (0.0, 0.390, 0.012),
        (0.0, 0.530, -0.048),
        (0.0, 0.620, -0.095),
        (0.0, 0.635, -0.098),
    ]
    bow_rads = [
        (0.006, 0.008), (0.009, 0.012), (0.011, 0.016), (0.013, 0.020),
        (0.014, 0.021), (0.016, 0.020), (0.017, 0.021), (0.016, 0.020),
        (0.014, 0.021), (0.013, 0.020), (0.011, 0.016), (0.009, 0.012), (0.006, 0.008),
    ]
    add_swept_tube(m_bow, bow_stations, bow_rads, mat_slot=0, n_seg=16, flute_amp=0.07, flute_freq=6)
    # Apricot-madder sinew backing strip on `+Z` face of limbs
    add_swept_tube(m_bow, [(x, y, z + 0.008) for (x, y, z) in bow_stations[2:-2]], [(0.010, 0.006)] * 9, mat_slot=1, n_seg=12)
    # Crimson leather & silver-niello riser grip centered at `[0,0,0]` + nephrite sight jewel + bronze siyah tips
    add_swept_tube(m_bow, [(0.0, -0.085, 0.004), (0.0, 0.0, 0.0), (0.0, 0.085, 0.004)], [(0.0185, 0.0225)] * 3, mat_slot=2, n_seg=16)
    m_bow.add_box((0.0, 0.0, 0.020), (0.019, 0.024, 0.007), mat_slot=3, bevel=0.002)
    for sgn in (-1.0, 1.0):
        add_swept_tube(m_bow, [(0.0, sgn * 0.54, -0.052), (0.0, sgn * 0.635, -0.098)], [(0.0115, 0.014), (0.007, 0.009)], mat_slot=4, n_seg=12)
    props.append(export_dv_prop_glb(
        "dv_gorge_ibex_horn_bow", m_bow,
        [
            {"custom_band_fn": pbr_band_ibex_horn()},
            {"color": "#b85c3e", "metallic": 0.00, "roughness": 0.40, "pattern": "dzagh-vardzi/tuff-panduri-frieze", "pat_mix": 0.42},
            {"color": "#871b21", "metallic": 0.00, "roughness": 0.54, "pattern": "court/brocade", "pat_mix": 0.45},
            {"custom_band_fn": pbr_band_emerald_nephrite()},
            {"color": "#b57d3c", "metallic": 0.93, "roughness": 0.26},
        ],
        {
            "label": "Archaic Composite Gorge-Ibex Horn & Red-Cypress Recurve Bow",
            "slot": "hand", "hand": "L", "both": True, "kind": "bow",
            "arrow_arm": 1.65,
            "arrow": "dv_gorge_arrow",
            "string": [0.0, 0.62, -0.095, 0.0, -0.62, -0.095],
        },
    ))

    # 8. `dv_gorge_arrow` (`kind: "arrow"`, `hand: "R"`, `z = 0.00 .. +0.78 m` matching `arrow.glb` / `mole_arrow.glb`)
    m_arr = gnat.NativePropMesh()
    # Bronze/bone nock (`z = 0.00 .. 0.032`), red-cypress shaft (`z = 0.02 .. 0.70`), socketed bronze/magnetite bodkin-leaf head (`z = 0.69 .. 0.78`)
    add_swept_tube(m_arr, [(0.0, 0.0, 0.0), (0.0, 0.0, 0.032)], [(0.0055, 0.0055), (0.0048, 0.0048)], mat_slot=1, n_seg=10)
    add_swept_tube(m_arr, [(0.0, 0.0, 0.028), (0.0, 0.0, 0.175), (0.0, 0.0, 0.695)], [(0.0044, 0.0044), (0.0045, 0.0045), (0.0042, 0.0042)], mat_slot=0, n_seg=10)
    add_swept_tube(m_arr, [(0.0, 0.0, 0.032), (0.0, 0.0, 0.052), (0.0, 0.0, 0.162), (0.0, 0.0, 0.175)], [(0.0052, 0.0052)] * 4, mat_slot=3, n_seg=10)
    # 3 radial mountain-hawk fletching vanes (`z = 0.045 .. 0.160`)
    for kv in range(3):
        ang_v = kv * (2.0 * math.pi / 3.0)
        vx, vy = math.cos(ang_v), math.sin(ang_v)
        add_swept_tube(
            m_arr,
            [(vx * 0.005, vy * 0.005, 0.045), (vx * 0.014, vy * 0.014, 0.085), (vx * 0.012, vy * 0.012, 0.140), (vx * 0.004, vy * 0.004, 0.162)],
            [(0.0012, 0.003), (0.0012, 0.008), (0.0012, 0.007), (0.0010, 0.002)],
            mat_slot=2, n_seg=8,
        )
    # Broadhead (`z = 0.690 .. 0.780`)
    add_swept_tube(
        m_arr,
        [(0.0, 0.0, 0.688), (0.0, 0.0, 0.715), (0.0, 0.0, 0.748), (0.0, 0.0, 0.780)],
        [(0.0055, 0.0055), (0.0045, 0.0155), (0.0035, 0.0105), (0.0010, 0.0015)],
        mat_slot=1, n_seg=10,
    )
    props.append(export_dv_prop_glb(
        "dv_gorge_arrow", m_arr,
        [
            {"color": "#7a4428", "metallic": 0.00, "roughness": 0.46},
            {"color": "#b47c3c", "metallic": 0.93, "roughness": 0.25},
            {"color": "#e2d6be", "metallic": 0.00, "roughness": 0.78, "pattern": "highlands/harlequin-dark", "pat_mix": 0.35},
            {"color": "#941d22", "metallic": 0.00, "roughness": 0.56},
        ],
        {
            "label": "Red-Cypress & Tin-Bronze Fletched Gorge Arrow",
            "hand": "R", "kind": "arrow", "length": 0.78,
            "for_weapon": "dv_gorge_ibex_horn_bow",
        },
    ))

    # 9. `dv_kindjal_dagger` (`kind: "dagger"`, `hand: "R"`, silver-filigree & nephrite Caucasian *kindjal* waist-dagger)
    m_knd = gnat.NativePropMesh()
    # Waisted Caucasian I-beam horn & silver-niello hilt (`y = -0.105 .. +0.065`) + 2 gilt rivet bosses + nephrite pommel jewel
    knd_hilt = [
        (-0.105, 0.004), (-0.098, 0.028), (-0.072, 0.026), (-0.052, 0.014),
        (0.022, 0.014), (0.042, 0.029), (0.064, 0.031), (0.068, 0.022),
    ]
    add_lathe_axis(m_knd, knd_hilt, n_seg=20, mat_slot=1, scale_xz=(0.55, 1.15))
    add_lathe_axis(m_knd, [(-0.102, 0.029), (-0.070, 0.027)], n_seg=20, mat_slot=0, scale_xz=(0.58, 1.18))
    add_lathe_axis(m_knd, [(0.038, 0.030), (0.066, 0.032)], n_seg=20, mat_slot=0, scale_xz=(0.58, 1.18))
    for yr_b in (-0.026, 0.012):
        m_knd.add_box((0.0, yr_b, 0.0), (0.012, 0.008, 0.008), mat_slot=3, bevel=0.002)
    m_knd.add_box((0.0, -0.086, 0.0), (0.017, 0.013, 0.016), mat_slot=2, bevel=0.003)
    # Broad double-edged leaf-tapering *kindjal* blade (`y = 0.066 .. 0.425`) w/ silver-niello fuller
    add_fullered_blade(
        m_knd,
        [(0.0, 0.065, 0.0), (0.0, 0.160, 0.0), (0.0, 0.275, 0.0), (0.0, 0.365, 0.0), (0.0, 0.425, 0.0)],
        widths=[0.027, 0.026, 0.023, 0.015, 0.002],
        thicks=[0.0080, 0.0075, 0.0065, 0.0048, 0.0014],
        edge_dir=(0.0, 0.0, 1.0), mat_blade=4, mat_fuller=0, double_edged=True,
    )
    props.append(export_dv_prop_glb(
        "dv_kindjal_dagger", m_knd,
        [
            {"custom_band_fn": pbr_band_silver_niello()},
            {"custom_band_fn": pbr_band_ibex_horn()},
            {"custom_band_fn": pbr_band_emerald_nephrite()},
            {"color": "#dbb046", "metallic": 0.95, "roughness": 0.21},
            {"color": "#d8dee6", "metallic": 0.96, "roughness": 0.18},
        ],
        {
            "label": "Silver-Filigree, Ibex-Horn & Nephrite Caucasian Kindjal Dagger",
            "slot": "hand", "hand": "R", "kind": "dagger",
            "blade": [0.066, 0.425],
        },
    ))

    # 10. `dv_panduri_lute` (`kind: "tool"`, `hand: "L"`, 3-string *Ashugh-Gmiri* *panduri* w/ `tuff-panduri-frieze` rosette soundboard!)
    # Held by neck at `[0, 0, 0]`, soundboard facing `-X` / `+Z` outward (`x = -0.028` front soundboard, hollowed red-cypress bowl `x = -0.028 .. +0.058`)
    m_lut = gnat.NativePropMesh()
    # Carve spade/pear-shaped hollowed red-cypress soundbox (`y = -0.44 .. -0.08`)
    body_rows = [
        (-0.445, 0.012, 0.010),
        (-0.425, 0.068, 0.046),
        (-0.355, 0.098, 0.062),
        (-0.265, 0.095, 0.060),
        (-0.180, 0.072, 0.048),
        (-0.115, 0.042, 0.032),
        (-0.075, 0.022, 0.022),
    ]
    R_l, C_l = len(body_rows), 15
    gb = np.zeros((R_l, C_l, 3), dtype=np.float32)
    uvb = np.zeros((R_l, C_l, 2), dtype=np.float32)
    uv2b = np.zeros((R_l, C_l, 2), dtype=np.float32)
    gf = np.zeros((R_l, C_l, 3), dtype=np.float32)
    uvf = np.zeros((R_l, C_l, 2), dtype=np.float32)
    uv2f = np.zeros((R_l, C_l, 2), dtype=np.float32)
    for ri_l, (yv, wz, dx_b) in enumerate(body_rows):
        vl = ri_l / float(R_l - 1)
        for cj_l in range(C_l):
            an_l = (cj_l / float(C_l - 1)) * math.pi  # 0 .. pi
            u_lin = (cj_l / float(C_l - 1)) * 2.0 - 1.0
            # Rounded cypress back shell bulging `+X`, flat soundboard at `x = -0.018` facing `-X` (outward on LeftHand!)
            gb[ri_l, cj_l] = (-0.018 + math.sin(an_l) * dx_b, yv, math.cos(an_l) * wz)
            uvb[ri_l, cj_l] = (cj_l / float(C_l - 1), vl)
            uv2b[ri_l, cj_l] = (0.0, 2.0 * vl - 1.0)
            gf[ri_l, cj_l] = (-0.018, yv, u_lin * wz)
            uvf[ri_l, cj_l] = (0.5 + 0.5 * u_lin, vl)
            uv2f[ri_l, cj_l] = (u_lin, 2.0 * vl - 1.0)
    m_lut._append_grid(gb, uvb, 0, flip=False, uv2s=uv2b)
    m_lut._append_grid(gf, uvf, 1, flip=True, uv2s=uv2f)
    # Fretted red-cypress & silver-inlaid neck passing through `[0,0,0]` (`y = -0.085 .. +0.225`) + scroll pegbox (`y = +0.225 .. +0.325`)
    add_swept_tube(
        m_lut,
        [(0.0, -0.085, 0.0), (0.0, 0.0, 0.0), (0.0, 0.225, 0.0), (0.018, 0.295, 0.0), (0.028, 0.325, 0.0)],
        [(0.018, 0.022), (0.016, 0.019), (0.014, 0.017), (0.016, 0.022), (0.012, 0.015)],
        mat_slot=0, n_seg=14,
    )
    # Fretboard (`x = -0.018`), nephrite headstock rosette, bridge (`y = -0.34`), 3 tuning pegs, & 3 taut silver strings!
    m_lut.add_box((-0.016, 0.075, 0.0), (0.004, 0.150, 0.016), mat_slot=3, bevel=0.002)
    m_lut.add_box((-0.023, -0.345, 0.0), (0.006, 0.008, 0.042), mat_slot=3, bevel=0.002)
    m_lut.add_box((-0.002, 0.290, 0.0), (0.018, 0.018, 0.016), mat_slot=2, bevel=0.003)
    for kp, yp in enumerate((0.245, 0.275, 0.305)):
        sgn_p = -1.0 if kp % 2 == 0 else 1.0
        add_swept_tube(m_lut, [(0.010, yp, 0.0), (0.010, yp, sgn_p * 0.044)], [(0.0045, 0.0045), (0.0065, 0.0035)], mat_slot=0, n_seg=8)
    for ks, zs in enumerate((-0.011, 0.0, 0.011)):
        add_swept_tube(m_lut, [(-0.027, -0.345, zs * 1.6), (-0.023, 0.225, zs), (0.006, 0.275, zs)], [(0.0013, 0.0013)] * 3, mat_slot=4, n_seg=6)
    props.append(export_dv_prop_glb(
        "dv_panduri_lute", m_lut,
        [
            {"color": "#692d1e", "metallic": 0.00, "roughness": 0.36, "pattern": "court/marquetry", "pat_mix": 0.35},
            {"custom_band_fn": pbr_band_panduri_rosette_soundboard()},
            {"custom_band_fn": pbr_band_emerald_nephrite()},
            {"custom_band_fn": pbr_band_silver_niello()},
            {"color": "#e2e7ee", "metallic": 0.96, "roughness": 0.16},
        ],
        {
            "label": "Ashugh-Gmiri Red-Cypress & Silver-Strung Three-String Panduri Lute",
            "slot": "hand", "hand": "L", "kind": "tool",
        },
    ))

    # 11. `dv_mepe_qvevri_horn_cup` (`kind: "cup"`, `hand: "R"`, `upright: [0, 1, 0]`, *khantsi* horn w/ `Sip_0`, `Sip_1`, `Sip_2`)
    m_cup = gnat.NativePropMesh()
    khantsi_pts = [
        (-0.012, -0.145, 0.118),
        (-0.008, -0.125, 0.082),
        (-0.003, -0.085, 0.036),
        (0.000, -0.035, 0.006),
        (0.006, 0.020, 0.000),
        (0.014, 0.080, 0.008),
        (0.022, 0.132, 0.022),
        (0.024, 0.142, 0.025),
    ]
    khantsi_rads = [
        (0.005, 0.005), (0.013, 0.013), (0.021, 0.021), (0.028, 0.028),
        (0.035, 0.035), (0.043, 0.043), (0.050, 0.050), (0.052, 0.052),
    ]
    add_swept_tube(m_cup, khantsi_pts, khantsi_rads, mat_slot=0, n_seg=22, flute_amp=0.05, flute_freq=10)
    # Chased silver-niello & emerald-nephrite rim mount (`y = 0.095 .. 0.144`), medial ring, & ram/ finial tip (`z = 0.118`)
    add_swept_tube(m_cup, khantsi_pts[5:], [(0.045, 0.045), (0.0525, 0.0525), (0.054, 0.054)], mat_slot=1, n_seg=22)
    add_swept_tube(m_cup, khantsi_pts[:3], [(0.008, 0.008), (0.0155, 0.0155), (0.023, 0.023)], mat_slot=1, n_seg=18)
    add_swept_tube(m_cup, [(0.002, -0.012, 0.003), (0.008, 0.032, 0.001)], [(0.036, 0.036), (0.039, 0.039)], mat_slot=2, n_seg=20)
    # Silver suspension chain draping from rim to tip
    chain_pts = [(0.020, 0.115, -0.028), (0.025, 0.010, -0.048), (0.010, -0.095, 0.018), (-0.008, -0.128, 0.086)]
    add_swept_tube(m_cup, chain_pts, [(0.0035, 0.0035)] * 4, mat_slot=1, n_seg=8, flute_amp=0.18, flute_freq=4, twist_rad=14.0)

    # Golden-amber *Mep'e-Qvevri* apricot-saffron brandy liquid stages (`Sip_0`, `Sip_1`, `Sip_2`) + `Sip_Pos`
    sip_stages = []
    for si_k, (snm, tr_xyz, sr_l) in enumerate([
        ("Sip_0", (0.022, 0.132, 0.022), 0.046),
        ("Sip_1", (0.017, 0.102, 0.014), 0.041),
        ("Sip_2", (0.012, 0.070, 0.007), 0.036),
    ]):
        sm_liq = gnat.NativePropMesh()
        add_lathe_axis(sm_liq, [(-0.003, 0.003), (-0.001, 0.65 * sr_l), (0.0, sr_l), (0.002, 0.55 * sr_l), (0.003, 0.003)], n_seg=20, mat_slot=3)
        sip_stages.append((snm, sm_liq, tr_xyz, {"stage": si_k, "edible": "drink"}))

    props.append(export_dv_prop_glb(
        "dv_mepe_qvevri_horn_cup", m_cup,
        [
            {"custom_band_fn": pbr_band_ibex_horn()},
            {"custom_band_fn": pbr_band_silver_niello()},
            {"custom_band_fn": pbr_band_emerald_nephrite()},
            {"color": "#df861d", "metallic": 0.08, "roughness": 0.12},
        ],
        {
            "label": "Silver-and-Nephrite Khantsi Horn of Century-Buried Mep'e-Qvevri Brandy",
            "slot": "hand", "hand": "R", "kind": "cup",
            "upright": [0, 1, 0],
            "point": [0.064, 0.145, -0.011],
            "point_l": [0.065, -0.125, -0.056],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
        },
        stage_nodes=sip_stages,
        marker_nodes=[("Sip_Pos", (0.064, 0.145, -0.011), {"socket": "Sip_Pos"})],
    ))

    # 12. `dv_apricot_walnut_churchkhela` (`kind: "food"`, `hand: "R"`, apricot-walnut *churchkhela* & *shotis puri* skewer w/ `Bite_0/1/2`)
    m_fod = gnat.NativePropMesh()
    # Red-cypress skewer (`y = -0.08 .. +0.228`) + crisp golden-baked crescent *shotis puri* bread wrap at grip (`y = -0.02 .. +0.068`)
    add_lathe_axis(m_fod, [(-0.082, 0.003), (-0.065, 0.0085), (0.060, 0.0065), (0.228, 0.0025)], n_seg=12, mat_slot=0)
    add_swept_tube(
        m_fod,
        [(0.0, -0.020, 0.0), (0.0, 0.022, 0.004), (0.0, 0.064, 0.006)],
        [(0.024, 0.016), (0.042, 0.026), (0.036, 0.022)],
        mat_slot=1, n_seg=16, flute_amp=0.08, flute_freq=6,
    )
    bite_stages = []
    for st_i, (st_nm, y_lo, y_hi) in enumerate([
        ("Bite_0", 0.174, 0.228),
        ("Bite_1", 0.118, 0.176),
        ("Bite_2", 0.062, 0.120),
    ]):
        bm = gnat.NativePropMesh()
        ym = 0.5 * (y_lo + y_hi)
        # Lobed walnut-stuffed apricot *badagi* churchkhela segment (`rough=0.28` waxy glaze) + toasted walnut half peeking out
        prof_ch = [
            (y_lo, 0.006),
            (y_lo + 0.010, 0.025),
            (ym - 0.008, 0.020),
            (ym + 0.008, 0.026),
            (y_hi - 0.010, 0.023),
            (y_hi, 0.006),
        ]
        add_lathe_axis(bm, prof_ch, n_seg=18, mat_slot=2, flute_amp=0.09, flute_freq=5)
        bm.add_box((0.0, ym, 0.022), (0.012, 0.012, 0.008), mat_slot=3, bevel=0.003)
        bite_stages.append((st_nm, bm, (0.0, 0.0, 0.0), {"stage": st_i, "edible": "food"}))

    props.append(export_dv_prop_glb(
        "dv_apricot_walnut_churchkhela", m_fod,
        [
            {"color": "#6e3422", "metallic": 0.00, "roughness": 0.52},
            {"color": "#d4984e", "metallic": 0.00, "roughness": 0.72},
            {"color": "#b53e1e", "metallic": 0.00, "roughness": 0.28},
            {"color": "#b88c54", "metallic": 0.00, "roughness": 0.62},
        ],
        {
            "label": "Sunny-Wall Apricot-Badagi & Walnut Churchkhela on Shotis Puri Skewer",
            "slot": "hand", "hand": "R", "kind": "food",
            "point": [0.024, 0.201, 0.003],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
        },
        stage_nodes=bite_stages,
        marker_nodes=[("Bite_Pos", (0.024, 0.201, 0.003), {"socket": "Bite_Pos"})],
    ))

    # 13. `dv_nephrite_weregild_slab` (`kind: "tool"`, `hand: "R"`, sawn polished emerald-nephrite tally-slab w/ gold-skarn clasp & `Slot_Slab_0`)
    m_slb = gnat.NativePropMesh()
    # Main sawn polished nephrite tablet (`x <= 0.002`, `y = -0.14 .. +0.16`, `z = -0.078 .. +0.078`) + gold-skarn clasp & ring
    m_slb.add_box((-0.010, 0.015, 0.0), (0.011, 0.145, 0.076), mat_slot=0, bevel=0.004)
    # Golden-skarn binding frame straps, side clasp hinge, & top carrying ring
    for y_fr in (-0.122, 0.152):
        m_slb.add_box((0.0, y_fr, 0.0), (0.024, 0.012, 0.080), mat_slot=1, bevel=0.003)
    m_slb.add_box((0.0, 0.015, 0.078), (0.025, 0.028, 0.009), mat_slot=1, bevel=0.003)
    add_swept_tube(
        m_slb,
        [(0.0, 0.162, -0.032), (0.0, 0.195, -0.018), (0.0, 0.202, 0.0), (0.0, 0.195, 0.018), (0.0, 0.162, 0.032)],
        [(0.0055, 0.0055)] * 5, mat_slot=1, n_seg=10,
    )
    # Raised `tuff-panduri-frieze` chivalric cross-seal boss on outer slab face
    m_slb.add_box((-0.022, 0.020, 0.0), (0.004, 0.052, 0.014), mat_slot=2, bevel=0.002)
    m_slb.add_box((-0.022, 0.020, 0.0), (0.004, 0.014, 0.044), mat_slot=2, bevel=0.002)

    # Detachable mating weregild counter-slab (`Slot_Slab_0`) w/ interlocking V-notched truce tallies
    m_slb_half = gnat.NativePropMesh()
    m_slb_half.add_box((0.0, 0.0, 0.0), (0.010, 0.132, 0.072), mat_slot=0, bevel=0.004)
    for kn in range(5):
        yn = -0.088 + kn * 0.044
        m_slb_half.add_box((0.011, yn, 0.0), (0.0035, 0.008, 0.056), mat_slot=1, bevel=0.002)

    props.append(export_dv_prop_glb(
        "dv_nephrite_weregild_slab", m_slb,
        [
            {"custom_band_fn": pbr_band_emerald_nephrite()},
            {"color": "#dba83e", "metallic": 0.95, "roughness": 0.22, "pattern": "dzagh-vardzi/tuff-panduri-frieze", "pat_mix": 0.28},
            {"custom_band_fn": pbr_band_silver_niello()},
        ],
        {
            "label": "Sawn Polished Emerald-Nephrite Weregild Tally-Slab & Skarn Clasp",
            "slot": "hand", "hand": "R", "kind": "tool", "grip": "flat",
            "upright": [1, 0, 0],
            "slots": {"Slot_Slab_0": "nephrite_tally_counterplate"},
        },
        stage_nodes=[("Slot_Slab_0", m_slb_half, (0.012, 0.015, 0.0), {"slot": "slab_0", "prop_id": "nephrite_tally_counterplate"})],
    ))

    return props


def verify_dzagh_vardzi_arms(props_list: Sequence[Dict[str, Any]]) -> None:
    expected_ids = [
        "dv_silver_chased_broadsword",
        "dv_broadsword_nephrite_scabbard",
        "dv_nephrite_bossed_buckler",
        "dv_magnetite_heirloom_kite_shield",
        "dv_skybridge_dueling_lance",
        "dv_skarn_flanged_mace",
        "dv_gorge_ibex_horn_bow",
        "dv_gorge_arrow",
        "dv_kindjal_dagger",
        "dv_panduri_lute",
        "dv_mepe_qvevri_horn_cup",
        "dv_apricot_walnut_churchkhela",
        "dv_nephrite_weregild_slab",
    ]
    got_ids = [p["id"] for p in props_list]
    assert got_ids == expected_ids, f"Expected exact 13 props {expected_ids}, got {got_ids}"

    by_id = {p["id"]: p for p in props_list}
    assert by_id["dv_silver_chased_broadsword"]["sheath"] == "dv_broadsword_nephrite_scabbard"
    assert by_id["dv_broadsword_nephrite_scabbard"]["for_weapon"] == "dv_silver_chased_broadsword"
    assert by_id["dv_gorge_ibex_horn_bow"]["arrow"] == "dv_gorge_arrow"
    assert abs(float(by_id["dv_gorge_ibex_horn_bow"]["arrow_arm"]) - 1.65) < 1e-6

    for pr in props_list:
        pid = pr["id"]
        assert pr["people"] == "dzagh_vardzi", f"{pid} people != dzagh_vardzi"
        gp = GODOT_CHAR_DIR / pr["glb"]
        assert gp.exists() and gp.stat().st_size > 4096, f"Missing/empty GLB: {gp}"
        j, b = glbio.read_glb(gp.read_bytes())
        assert len(j.get("images", [])) == 3, f"{pid}: expected 3 PBR maps, got {len(j.get('images', []))}"
        for im_m in j["images"]:
            assert im_m["mimeType"] == "image/jpeg", f"{pid}: expected JPEG Q95, got {im_m['mimeType']}"
            bv = j["bufferViews"][im_m["bufferView"]]
            im_pil = Image.open(io.BytesIO(bytes(b[bv["byteOffset"]:bv["byteOffset"] + bv["byteLength"]])))
            if str(im_m["name"]).endswith("_orm"):
                assert im_pil.size == (512, 512), f"{pid}: ORM size {im_pil.size} != (512, 512)"
            else:
                assert im_pil.size == (1024, 1024), f"{pid}: {im_m['name']} size {im_pil.size} != (1024, 1024)"

        pts_all = []
        for m_obj in j["meshes"]:
            for prim in m_obj["primitives"]:
                at = prim["attributes"]
                assert "COLOR_0" not in at, f"{pid}: bare vertex color COLOR_0 forbidden!"
                for req_a in ("POSITION", "NORMAL", "TANGENT", "TEXCOORD_0", "TEXCOORD_1"):
                    assert req_a in at, f"{pid}: missing {req_a}"
                pts_all.append(glbio.accessor(j, b, at["POSITION"]))
        P = np.vstack(pts_all)
        assert np.isfinite(P).all(), f"{pid}: non-finite vertices!"

        node_names = {nd.get("name") for nd in j["nodes"]}
        if pid in ("dv_nephrite_bossed_buckler", "dv_magnetite_heirloom_kite_shield"):
            assert pr.get("low_turn") == 90 and pr.get("hand") == "L" and pr.get("kind") == "shield"
            # Verify outward face extends into -X (`min_x < -0.09`) and rear handle sits near 0/+X (`max_x >= -0.012`)
            assert float(P[:, 0].min()) < -0.095 and float(P[:, 0].max()) > -0.010, (
                f"{pid}: bad shield X bounds [{P[:, 0].min():.3f}, {P[:, 0].max():.3f}]"
            )
            if pid == "dv_magnetite_heirloom_kite_shield":
                w_top = float(np.ptp(P[P[:, 1] < -0.20, 2]))
                w_bot = float(np.ptp(P[P[:, 1] > 0.25, 2]))
                assert w_top > w_bot * 1.4, f"{pid}: kite top (-Y) width {w_top:.3f} must exceed bottom (+Y) width {w_bot:.3f}"
        elif pid == "dv_skybridge_dueling_lance":
            assert "Tassel_0" in node_names and "Tassel_0_tip" in node_names, f"{pid}: missing Verlet tassel chain!"
        elif pid == "dv_mepe_qvevri_horn_cup":
            assert {"Sip_0", "Sip_1", "Sip_2"}.issubset(node_names), f"{pid}: missing Sip_0..2!"
            assert pr.get("upright") == [0, 1, 0]
        elif pid == "dv_apricot_walnut_churchkhela":
            assert {"Bite_0", "Bite_1", "Bite_2"}.issubset(node_names), f"{pid}: missing Bite_0..2!"
        elif pid == "dv_nephrite_weregild_slab":
            assert "Slot_Slab_0" in node_names, f"{pid}: missing Slot_Slab_0!"


def main() -> None:
    t0 = time.perf_counter()
    props_list = build_all_dzagh_vardzi_props()
    verify_dzagh_vardzi_arms(props_list)
    gnat.write_culture_manifest(
        culture_id=CULTURE_ID,
        people_entry=None,
        male_items=[],
        female_items=[],
        props_list=props_list,
        elapsed_sec=time.perf_counter() - t0,
        manifest_stem="dzagh_vardzi_arms",
    )


if __name__ == "__main__":
    main()
