#!/usr/bin/env python3
"""Godot-Native 1K PBR Fleet-Born (`cflit_qbon`) & Shore-Kin (`shore_kin`) Hand Props & Edibles Builder
(`godot/tools/godot_native_garments/cflit_qbon_props_native.py`).

Authors all 26 non-ferrous 1K PBR character hand props, dive/acoustic/tally tools, shields, stringless bow,
and progressive `Sip_*` / `Bite_*` pelagic edibles (`fleet_born_and_deep_ward_scope.md` §4.1):
  - STRICT MATERIAL DOCTRINE (`0%` ferrous iron or rusty steel!):
      * Brushed/polished silvery `paktong` (`Cu-Ni-Zn`, `#cfd6dc`, `metallic=0.95`, `roughness=0.22`)
      * Marine `bronze` (`#c98545`, `metallic=0.92`), sawn green `nephrite` (`#2f6e4e`), dense `whalebone`
      * Serrated `mako-tooth`, bruised-indigo `stingray-hide`, translucent sea-turtle carapace scute
      * Shimmering golden `sea-byssus`, `catechu` cordage, *Agathis* `kauri` wood, iridescent `nacre`
      * Emissive cyan-teal `frost-coral` (`emissiveTexture` / `etex` on `fb_frost_coral_cage_lantern`)
  - True 1K PBR on every `.glb`: `1024x1024` JPEG Q95 sRGB Albedo + `1024x1024` JPEG Q95 OpenGL Tangent Normal
    + `512x512` 4:4:4 JPEG Q95 ORM (`R=AO, G=Roughness, B=Metallic`), Lengyel `TANGENT`, signed `UV2` bevels,
    `0` English text (canonical interlocked 3-ring paktong/nephrite & knotted catechu/bone iconography only).

Strict Isolation:
  - Writes ONLY `godot/tools/godot_native_garments/out/cflit_qbon_props_manifest.json`
    and `godot/data/characters/pieces/props/{fb_*,sk_*}.glb` for the 26 owned props.
  - Does NOT touch `core/charactermodels/`, `peoples.json`, or `merge_native_overlay.py`.
"""
from __future__ import annotations

import copy
import gc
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
from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
TOOLS_DIR = GODOT_DIR / "tools"
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"
OUT_PROPS_DIR = GODOT_CHAR_DIR / "pieces" / "props"

for _p in (str(HERE), str(TOOLS_DIR), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
import glbio  # noqa: E402
from _trailside_pbr import assert_glb_100pct_pbr  # noqa: E402

EXPECTED_11_ARMS: List[str] = [
    "fb_paktong_toggle_harpoon",
    "fb_trench_trident_gaff",
    "fb_whalebone_sharktooth_club",
    "fb_paktong_flensing_cutlass",
    "fb_abalone_diving_knife",
    "fb_baleen_recurve_deck_bow",
    "fb_unshackled_chain_hook",
    "fb_rayhide_moonpool_buckler",
    "fb_tortoiseshell_paktong_pavise",
    "sk_kauri_peavey_cant_hook",
    "sk_barnacle_caulking_adze",
]

EXPECTED_9_TOOLS: List[str] = [
    "fb_nephrite_jettison_weight",
    "fb_frost_coral_cage_lantern",
    "fb_phonolite_lithophone_mallet",
    "fb_hydrophone_ear_horn",
    "fb_catechu_knot_tally_frame",
    "fb_sounding_lead_and_reel",
    "fb_semaphore_signal_paddles",
    "sk_byssus_drop_spindle",
    "sk_paktong_steelyard_scale",
]

EXPECTED_6_EDIBLES: List[str] = [
    "fb_kelp_bladder_freshwater_flask",
    "fb_nacre_shell_lime_broth_cup",
    "fb_smoked_pelagic_roe_skewer",
    "fb_cured_blubber_kelp_roll",
    "sk_salted_sill_mullet_cake",
    "sk_fermented_palm_brine_gourd",
]

EXPECTED_ALL_26: List[str] = EXPECTED_11_ARMS + EXPECTED_9_TOOLS + EXPECTED_6_EDIBLES


def _lin(hx: str) -> np.ndarray:
    return np.asarray(gnat.srgb_hex_to_lin(hx), dtype=np.float32)


def _hex_u8(hx: str) -> Tuple[int, int, int]:
    s = hx.lstrip("#")
    return (int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16))


# ===========================================================================================================
# 1. SCULPTED 3D GEOMETRY PRIMITIVES (`NativePropMesh` + Fullers, Helical Cord, Shields, Verlet Chains)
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

    Rn = len(pts_c)
    Cn = n_seg + 1
    grid = np.zeros((Rn, Cn, 3), dtype=np.float32)
    uvs = np.zeros((Rn, Cn, 2), dtype=np.float32)
    uv2s = np.zeros((Rn, Cn, 2), dtype=np.float32)
    prev_n = np.array([1.0, 0.0, 0.0], dtype=np.float64)
    for i in range(Rn):
        tang = (pts_c[1] - pts_c[0]) if i == 0 else ((pts_c[-1] - pts_c[-2]) if i == Rn - 1 else (pts_c[i + 1] - pts_c[i - 1]))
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
        vc = i / float(max(Rn - 1, 1))
        for j in range(Cn):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            fl = 1.0 + flute_amp * math.cos(flute_freq * ang + twist_rad * vc)
            grid[i, j] = pts_c[i] + n_vec * (math.cos(ang) * rn * fl) + b_vec * (math.sin(ang) * rb * fl)
            uvs[i, j] = (j / float(n_seg), vc)
            uv2s[i, j] = (0.0, 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


def add_helical_cord(
    mesh: gnat.NativePropMesh,
    y0: float,
    y1: float,
    rx: float,
    rz: float,
    turns: float,
    r_cord: float,
    mat_slot: int,
    n_steps: int = 28,
    n_seg: int = 8,
    axis: str = "y",
    offset: Tuple[float, float, float] = (0.0, 0.0, 0.0),
) -> None:
    ox, oy, oz = offset
    pts = []
    for i in range(n_steps):
        t = i / float(max(n_steps - 1, 1))
        ang = t * turns * 2.0 * math.pi
        ax_v = y0 + (y1 - y0) * t
        if axis == "y":
            pts.append((ox + math.cos(ang) * rx, oy + ax_v, oz + math.sin(ang) * rz))
        else:
            pts.append((ox + math.cos(ang) * rx, oy + math.sin(ang) * rz, oz + ax_v))
    add_swept_tube(mesh, pts, [(r_cord, r_cord)] * n_steps, mat_slot=mat_slot, n_seg=n_seg, flute_amp=0.12, flute_freq=3, twist_rad=14.0)


def add_lathe_y(
    mesh: gnat.NativePropMesh,
    profile_yr: Sequence[Tuple[float, float]],
    n_seg: int = 24,
    mat_slot: int = 0,
    offset: Tuple[float, float, float] = (0.0, 0.0, 0.0),
    scale_xz: Tuple[float, float] = (1.0, 1.0),
    flute_amp: float = 0.0,
    flute_freq: int = 8,
) -> None:
    Rn = len(profile_yr)
    Cn = n_seg + 1
    grid = np.zeros((Rn, Cn, 3), dtype=np.float32)
    uvs = np.zeros((Rn, Cn, 2), dtype=np.float32)
    uv2s = np.zeros((Rn, Cn, 2), dtype=np.float32)
    ox, oy, oz = offset
    sx, sz = scale_xz
    for i, (yv, rv) in enumerate(profile_yr):
        vc = i / float(max(Rn - 1, 1))
        for j in range(Cn):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            fl = 1.0 + flute_amp * math.cos(flute_freq * ang) * math.sin(vc * math.pi)
            grid[i, j] = (ox + math.cos(ang) * rv * sx * fl, oy + yv, oz + math.sin(ang) * rv * sz * fl)
            uvs[i, j] = (j / float(n_seg), vc)
            uv2s[i, j] = (0.0, 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


def add_lathe_z(
    mesh: gnat.NativePropMesh,
    profile_zr: Sequence[Tuple[float, float]],
    n_seg: int = 24,
    mat_slot: int = 0,
    offset: Tuple[float, float, float] = (0.0, 0.0, 0.0),
    scale_xy: Tuple[float, float] = (1.0, 1.0),
    flute_amp: float = 0.0,
    flute_freq: int = 8,
) -> None:
    Rn = len(profile_zr)
    Cn = n_seg + 1
    grid = np.zeros((Rn, Cn, 3), dtype=np.float32)
    uvs = np.zeros((Rn, Cn, 2), dtype=np.float32)
    uv2s = np.zeros((Rn, Cn, 2), dtype=np.float32)
    ox, oy, oz = offset
    sx, sy = scale_xy
    for i, (zv, rv) in enumerate(profile_zr):
        vc = i / float(max(Rn - 1, 1))
        for j in range(Cn):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            fl = 1.0 + flute_amp * math.cos(flute_freq * ang) * math.sin(vc * math.pi)
            grid[i, j] = (ox + math.cos(ang) * rv * sx * fl, oy + math.sin(ang) * rv * sy * fl, oz + zv)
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

    e_vecs, s_vecs = [], []
    for i in range(Rn):
        tang = (pts[1] - pts[0]) if i == 0 else ((pts[-1] - pts[-2]) if i == Rn - 1 else (pts[i + 1] - pts[i - 1]))
        tang /= max(float(np.linalg.norm(tang)), 1e-9)
        e_vec = ed - tang * float(np.dot(ed, tang))
        e_vec /= max(float(np.linalg.norm(e_vec)), 1e-9)
        s_vec = np.cross(tang, e_vec)
        s_vec /= max(float(np.linalg.norm(s_vec)), 1e-9)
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
                    fg[k_i, cj] = pts[i] + e_vecs[i] * (e_off + u_f * w) + s_vecs[i] * (sgn * (th + 0.0006))
                    fuv[k_i, cj] = (0.25 * cj + 0.25, vc)
                    fuv2[k_i, cj] = (0.0, 2.0 * vc - 1.0)
            mesh._append_grid(fg, fuv, mat_fuller, flip=(sgn < 0), uv2s=fuv2)


def add_torus_link(
    mesh: gnat.NativePropMesh,
    center: Tuple[float, float, float],
    r_maj_a: float,
    r_maj_b: float,
    r_tube: float,
    plane: str,
    mat_slot: int,
    n_maj: int = 16,
    n_seg: int = 8,
    open_gap: bool = False,
) -> None:
    cx, cy, cz = center
    steps = n_maj if open_gap else (n_maj + 1)
    arc = 1.68 * math.pi if open_gap else 2.0 * math.pi
    pts = []
    for k in range(steps):
        ang = (k / float(n_maj)) * arc + (0.16 * math.pi if open_gap else 0.0)
        ca, sa = math.cos(ang), math.sin(ang)
        if plane == "yz":
            pts.append((cx, cy + ca * r_maj_a, cz + sa * r_maj_b))
        elif plane == "xz":
            pts.append((cx + ca * r_maj_a, cy, cz + sa * r_maj_b))
        else:
            pts.append((cx + ca * r_maj_a, cy + sa * r_maj_b, cz))
    add_swept_tube(mesh, pts, [(r_tube, r_tube)] * len(pts), mat_slot=mat_slot, n_seg=n_seg, cap_ends=open_gap)


def apply_shield_left_hand_basis(mesh: gnat.NativePropMesh) -> None:
    """Canonical `LeftHand` shield basis: authored `(front=+Z, rear_handle=-Z, top=+Y, right=+X)`
    -> `front=-X` (outward), `handle=+X` (palm), `top=-Y` (`LeftHand` thumb-side via `rot_x(180)`) + `4°` forearm cant."""
    R_y = np.array([[0.0, 0.0, -1.0], [0.0, 1.0, 0.0], [1.0, 0.0, 0.0]], dtype=np.float32)
    R_x180 = np.array([[1.0, 0.0, 0.0], [0.0, -1.0, 0.0], [0.0, 0.0, -1.0]], dtype=np.float32)
    ca, sa = math.cos(math.radians(4.0)), math.sin(math.radians(4.0))
    R_cant = np.array([[ca, -sa, 0.0], [sa, ca, 0.0], [0.0, 0.0, 1.0]], dtype=np.float32)
    M = R_cant @ R_x180 @ R_y
    for idx in range(len(mesh.P)):
        mesh.P[idx] = (mesh.P[idx] @ M.T).astype(np.float32)
        mesh.N[idx] = (mesh.N[idx] @ M.T).astype(np.float32)


def add_curved_panel_grid(
    mesh: gnat.NativePropMesh,
    hw: float,
    hh: float,
    z_front: float,
    camber_z: float,
    thick: float,
    mat_front: int,
    mat_back: int,
    nx: int = 16,
    ny: int = 20,
    window_hole: Optional[Tuple[float, float, float, float]] = None,
) -> None:
    xs = np.linspace(-hw, hw, nx, dtype=np.float32)
    ys = np.linspace(-hh, hh, ny, dtype=np.float32)

    def _z_at(xv: float, yv: float) -> float:
        u_n = xv / max(hw, 1e-5)
        v_n = yv / max(hh, 1e-5)
        return z_front + camber_z * (1.0 - u_n * u_n) * (1.0 - 0.16 * v_n * v_n)

    if window_hole is None:
        for is_back, dz, ms in ((False, 0.0, mat_front), (True, -thick, mat_back)):
            g = np.zeros((ny, nx, 3), dtype=np.float32)
            uv = np.zeros((ny, nx, 2), dtype=np.float32)
            uv2 = np.zeros((ny, nx, 2), dtype=np.float32)
            for iy, yv in enumerate(ys):
                for ix, xv in enumerate(xs):
                    g[iy, ix] = (xv, yv, _z_at(float(xv), float(yv)) + dz)
                    u01 = (xv + hw) / (2.0 * hw)
                    v01 = 1.0 - (yv + hh) / (2.0 * hh)
                    uv[iy, ix] = (u01, v01)
                    uv2[iy, ix] = (2.0 * u01 - 1.0, 2.0 * v01 - 1.0)
            mesh._append_grid(g, uv, ms, flip=is_back, uv2s=uv2)
    else:
        wx0, wx1, wy0, wy1 = window_hole
        strips = [(-hw, hw, -hh, wy0), (-hw, hw, wy1, hh), (-hw, wx0, wy0, wy1), (wx1, hw, wy0, wy1)]
        for sx0, sx1, sy0, sy1 in strips:
            sxs = np.linspace(sx0, sx1, 8, dtype=np.float32)
            sys = np.linspace(sy0, sy1, 8, dtype=np.float32)
            for is_back, dz, ms in ((False, 0.0, mat_front), (True, -thick, mat_back)):
                g = np.zeros((8, 8, 3), dtype=np.float32)
                uv = np.zeros((8, 8, 2), dtype=np.float32)
                uv2 = np.zeros((8, 8, 2), dtype=np.float32)
                for iy, yv in enumerate(sys):
                    for ix, xv in enumerate(sxs):
                        g[iy, ix] = (xv, yv, _z_at(float(xv), float(yv)) + dz)
                        u01 = (xv + hw) / (2.0 * hw)
                        v01 = 1.0 - (yv + hh) / (2.0 * hh)
                        uv[iy, ix] = (u01, v01)
                        uv2[iy, ix] = (2.0 * u01 - 1.0, 2.0 * v01 - 1.0)
                mesh._append_grid(g, uv, ms, flip=is_back, uv2s=uv2)


def add_shield_rear_grip(mesh: gnat.NativePropMesh, z_panel: float, mat_bar: int, mat_strap: int) -> None:
    add_swept_tube(
        mesh,
        [(0.0, -0.082, z_panel), (0.0, -0.056, -0.008), (0.0, 0.056, -0.008), (0.0, 0.082, z_panel)],
        [(0.013, 0.013)] * 4,
        mat_slot=mat_bar,
        n_seg=12,
    )
    add_swept_tube(
        mesh,
        [(-0.095, -0.145, z_panel), (-0.055, -0.145, -0.004), (0.055, -0.145, -0.004), (0.095, -0.145, z_panel)],
        [(0.006, 0.016)] * 4,
        mat_slot=mat_strap,
        n_seg=10,
    )


# ===========================================================================================================
# 2. FLEET-BORN & SHORE-KIN 1K PBR BAND SYNTHESIZERS (`0%` English, `0%` Ferrous Iron!)
# ===========================================================================================================

def band_three_ring_emblem(bg_hex: str = "#222940", pat_rel: str = "fleet-born/catechu-three-ring-border") -> Callable[[int, int], Dict[str, Any]]:
    """Interlocked silvery `paktong` & sawn green-`nephrite` 3-ring Ark-Chain emblem + porpoise-fluke border (`0` letters!)."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        col_im = Image.new("RGB", (W, sh_h), _hex_u8(bg_hex))
        h_im = Image.new("L", (W, sh_h), 118)
        dc = ImageDraw.Draw(col_im)
        dh = ImageDraw.Draw(h_im)

        pak = _hex_u8("#d6dde3")
        nep = _hex_u8("#347a56")
        cat = _hex_u8("#8c3926")
        bys = _hex_u8("#ddb64e")

        bh = max(3, sh_h // 14)
        dc.rectangle([0, bh, W, bh * 2], fill=pak)
        dc.rectangle([0, sh_h - bh * 2, W, sh_h - bh], fill=pak)
        dh.rectangle([0, bh, W, bh * 2], fill=226)
        dh.rectangle([0, sh_h - bh * 2, W, sh_h - bh], fill=226)

        # Interlocked 3-ring Ark-Ward emblem (`paktong` outer rings + `nephrite` center ring)
        cy = sh_h * 0.50
        rr = min(sh_h * 0.27, W * 0.11)
        lw = max(3, int(rr * 0.24))
        for ox, col_r, hv in ((-rr * 1.15, pak, 232), (rr * 1.15, pak, 232), (0.0, nep, 212)):
            cx = W * 0.50 + ox
            dc.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=col_r, width=lw)
            dh.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=hv, width=lw)

        # Flanking porpoise-fluke crescents & sawn-nephrite syzygy notches
        for side_s in (-1.0, 1.0):
            fx = W * (0.50 + side_s * 0.32)
            dc.polygon(
                [(fx, cy - rr * 0.65), (fx + side_s * rr * 0.75, cy), (fx, cy + rr * 0.65), (fx + side_s * rr * 0.28, cy)],
                fill=bys, outline=cat,
            )
            dh.polygon(
                [(fx, cy - rr * 0.65), (fx + side_s * rr * 0.75, cy), (fx, cy + rr * 0.65), (fx + side_s * rr * 0.28, cy)],
                fill=206,
            )

        srgb = np.asarray(col_im, dtype=np.float32) / 255.0
        alb_lin = np.power(np.clip(srgb, 0.0, 1.0), 2.2)
        pat = lib.lfs_load_pattern_pbr(pat_rel, size=256)
        if pat is not None and pat.get("albedo_lin") is not None:
            palb = gnat._tile_sample_2d(pat["albedo_lin"], sh_h, W, 2.0, 1.2)
            alb_lin = np.clip(0.74 * alb_lin + 0.26 * palb, 0.0, 1.0)
        hgt = np.asarray(h_im, dtype=np.float32) / 255.0
        is_pak = hgt > 0.86
        rgh = np.where(is_pak, 0.21, np.where(hgt > 0.78, 0.24, 0.44)).astype(np.float32)
        met = np.where(is_pak, 0.95, 0.00).astype(np.float32)
        ao = np.clip(0.84 + 0.16 * hgt, 0.66, 1.0).astype(np.float32)
        return {"albedo_lin": alb_lin.astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.0}
    return _fn


def band_tortoiseshell_scute() -> Callable[[int, int], Dict[str, Any]]:
    """Translucent amber-gold & deep kelp-brown sea-turtle carapace scutes riveted with silvery `paktong` bosses."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        yy = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        xx = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        # Mottled sea-turtle keratin blaze (`#3d2410` dark umber -> `#c8842e` translucent amber sunburst)
        mottle = 0.5 + 0.5 * np.sin(2.0 * math.pi * (3.0 * xx + 0.35 * np.sin(6.0 * math.pi * yy))) * np.cos(2.0 * math.pi * (4.0 * yy - 0.3 * np.cos(5.0 * math.pi * xx)))
        c_dark = np.array([0.22, 0.13, 0.06], dtype=np.float32)
        c_amb = np.array([0.78, 0.50, 0.18], dtype=np.float32)
        srgb = np.clip(c_dark[None, None, :] * (1.0 - (mottle ** 1.4)[..., None]) + c_amb[None, None, :] * ((mottle ** 1.4)[..., None]), 0.0, 1.0)
        col_im = Image.fromarray(np.rint(srgb * 255.0).astype(np.uint8), "RGB")
        h_im = Image.new("L", (W, sh_h), 165)
        dc = ImageDraw.Draw(col_im)
        dh = ImageDraw.Draw(h_im)

        # Hexagonal scute sutures + silvery paktong border rivets
        pak = _hex_u8("#d6dde3")
        sut = _hex_u8("#1e1208")
        for ry in (0.28, 0.56, 0.80):
            dc.line([(0, sh_h * ry), (W, sh_h * ry)], fill=sut, width=max(2, sh_h // 64))
            dh.line([(0, sh_h * ry), (W, sh_h * ry)], fill=90, width=max(2, sh_h // 64))
        for rx_p in np.linspace(0.08, 0.92, 7):
            for ry_p in (0.08, 0.92):
                cx, cy = W * rx_p, sh_h * ry_p
                rr = max(3, sh_h // 44)
                dc.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], fill=pak)
                dh.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], fill=236)

        srgb_out = np.asarray(col_im, dtype=np.float32) / 255.0
        alb_lin = np.power(np.clip(srgb_out, 0.0, 1.0), 2.2)
        hgt = np.asarray(h_im, dtype=np.float32) / 255.0
        is_riv = hgt > 0.88
        rgh = np.where(is_riv, 0.21, 0.19 + 0.08 * (1.0 - mottle)).astype(np.float32)
        met = np.where(is_riv, 0.95, 0.00).astype(np.float32)
        ao = np.clip(0.80 + 0.20 * hgt, 0.60, 1.0).astype(np.float32)
        return {"albedo_lin": alb_lin.astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 2.8}
    return _fn


def band_signal_semaphore() -> Callable[[int, int], Dict[str, Any]]:
    """High-visibility storm semaphore patchwork (`signal-flag-patchwork` + catechu/sève-bleue/saffron-byssus quarters)."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        col_im = Image.new("RGB", (W, sh_h), _hex_u8("#1c4a58"))
        h_im = Image.new("L", (W, sh_h), 148)
        dc = ImageDraw.Draw(col_im)
        dh = ImageDraw.Draw(h_im)

        # Bold diagonal semaphore quarters (0 letters — pure pelagic visual flag code!)
        dc.polygon([(0, 0), (W * 0.5, 0), (W * 0.5, sh_h * 0.5), (0, sh_h * 0.5)], fill=_hex_u8("#e2b844"))
        dc.polygon([(W * 0.5, sh_h * 0.5), (W, sh_h * 0.5), (W, sh_h), (W * 0.5, sh_h)], fill=_hex_u8("#e2b844"))
        dc.polygon([(W * 0.5, 0), (W, 0), (W, sh_h * 0.5), (W * 0.5, sh_h * 0.5)], fill=_hex_u8("#8c3422"))
        dc.polygon([(W * 0.5, sh_h * 0.16), (W * 0.84, sh_h * 0.5), (W * 0.5, sh_h * 0.84), (W * 0.16, sh_h * 0.5)], fill=_hex_u8("#efeae0"), outline=_hex_u8("#162836"), width=max(3, sh_h // 40))
        dh.polygon([(W * 0.5, sh_h * 0.16), (W * 0.84, sh_h * 0.5), (W * 0.5, sh_h * 0.84), (W * 0.16, sh_h * 0.5)], outline=212, width=max(3, sh_h // 40))

        srgb = np.asarray(col_im, dtype=np.float32) / 255.0
        alb_lin = np.power(np.clip(srgb, 0.0, 1.0), 2.2)
        pat = lib.lfs_load_pattern_pbr("fleet-born/signal-flag-patchwork", size=256)
        if pat is not None and pat.get("albedo_lin") is not None:
            palb = gnat._tile_sample_2d(pat["albedo_lin"], sh_h, W, 1.5, 1.5)
            alb_lin = np.clip(0.68 * alb_lin + 0.32 * palb, 0.0, 1.0)
        hgt = np.asarray(h_im, dtype=np.float32) / 255.0
        rgh = np.full((sh_h, W), 0.58, dtype=np.float32)
        ao = np.clip(0.86 + 0.14 * hgt, 0.72, 1.0).astype(np.float32)
        return {"albedo_lin": alb_lin.astype(np.float32), "roughness": rgh, "metallic": np.zeros((sh_h, W), np.float32), "height": hgt, "ao": ao, "normal_strength": 2.6}
    return _fn


# ===========================================================================================================
# 3. 1K PBR MULTI-NODE GLB EXPORTER (`1024x1024` JPEG Q95 Albedo & Normal + `512x512` 4:4:4 ORM + `etex`)
# ===========================================================================================================

def export_sculpted_prop_glb(
    prop_id: str,
    mesh: gnat.NativePropMesh,
    slot_materials: Sequence[Dict[str, Any]],
    prop_meta: Dict[str, Any],
    tassel_spec: Optional[Tuple[Tuple[float, float, float], float, float, gnat.NativePropMesh, gnat.NativePropMesh]] = None,
    stage_nodes: Optional[Sequence[Tuple[str, gnat.NativePropMesh, Tuple[float, float, float], Dict[str, Any]]]] = None,
    marker_nodes: Optional[Sequence[Tuple[str, Tuple[float, float, float], Dict[str, Any]]]] = None,
) -> Dict[str, Any]:
    OUT_PROPS_DIR.mkdir(parents=True, exist_ok=True)
    out_path = OUT_PROPS_DIR / f"{prop_id}.glb"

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
            continue

        col_lin = _lin(sm["color"]) if isinstance(sm["color"], str) else np.asarray(sm["color"], dtype=np.float32)
        met = float(sm.get("metallic", 0.0))
        rgh = float(sm.get("roughness", 0.50))
        relief = str(sm.get("relief", "watered_fluted" if met > 0.5 else "quilted_kazaghand"))
        hgt_s, ao_s, _ = gnat._procedural_relief(relief, sh, W, 0.28, 0.36)
        nrm_s = gnat._sobel_height_to_normal(hgt_s, float(sm.get("relief_strength", 2.7)))
        alb_s = np.clip(col_lin[None, None, :] * (0.86 + 0.28 * hgt_s[..., None]), 0.0, 1.0)
        rgh_arr = np.full((sh, W), rgh, dtype=np.float32)

        lib_id = sm.get("library")
        if lib_id:
            lp = lib.lfs_load_library_pbr(str(lib_id), size=256)
            if lp is not None:
                if lp.get("normal_xyz") is not None:
                    lnrm = gnat._tile_sample_2d(lp["normal_xyz"], sh, W, 2.0, 2.0)
                    nrm_s = gnat._blend_rnm(nrm_s, lnrm, 0.60)
                if lp.get("roughness") is not None:
                    lrgh = gnat._tile_sample_2d(lp["roughness"], sh, W, 2.0, 2.0)
                    rgh_arr = np.clip(0.65 * rgh + 0.35 * lrgh, 0.08, 0.94)

        pat_rel = sm.get("pattern")
        if pat_rel:
            pat = lib.lfs_load_pattern_pbr(str(pat_rel), size=256)
            if pat is not None:
                rep_u = float(sm.get("pat_rep_u", 2.2))
                rep_v = float(sm.get("pat_rep_v", 1.4))
                palb = gnat._tile_sample_2d(pat["albedo_lin"], sh, W, rep_u, rep_v)
                pnrm = gnat._tile_sample_2d(pat["normal_xyz"], sh, W, rep_u, rep_v)
                mix_a = float(sm.get("pat_mix", 0.52))
                alb_s = alb_s * (1.0 - mix_a) + palb * mix_a
                nrm_s = gnat._blend_rnm(nrm_s, pnrm, 0.72)

        if sm.get("emissive") is not None:
            if em_full is None:
                em_full = np.zeros((H, W, 3), dtype=np.float32)
            ec = _lin(sm["emissive"]) if isinstance(sm["emissive"], str) else np.asarray(sm["emissive"], dtype=np.float32)
            e_en = float(sm.get("emissive_energy", 2.6))
            em_val = ec[None, None, :] * e_en * (0.78 + 0.22 * hgt_s[..., None])
            em_full[y0:y1] = em_val
            em_max = max(em_max, float(em_val.max()))

        alb[y0:y1] = np.clip(alb_s, 0.0, 1.0)
        ao_1k[y0:y1] = ao_s
        rgh_1k[y0:y1] = rgh_arr
        met_1k[y0:y1] = met
        nrm[y0:y1] = np.clip(nrm_s * 0.5 + 0.5, 0.0, 1.0)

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
        assert len(P_all) < 65535, f"{prop_id}:{m_name} exceeds u16 index limit ({len(P_all)})"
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

    def _put_img_jpeg(rgb01: np.ndarray, is_srgb: bool, tag: str, subsampling: int) -> int:
        vis = np.power(np.clip(rgb01, 0.0, 1.0), 1.0 / 2.2) if is_srgb else np.clip(rgb01, 0.0, 1.0)
        buf = io.BytesIO()
        Image.fromarray(np.rint(vis * 255.0).astype(np.uint8), "RGB").save(
            buf, "JPEG", quality=95, subsampling=subsampling, optimize=True
        )
        raw = buf.getvalue()
        bv_i = len(bvs)
        bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw)})
        blobs.append(raw)
        im_i = len(images)
        images.append({"bufferView": bv_i, "mimeType": "image/jpeg", "name": f"{prop_id}_{tag}"})
        tx_i = len(textures)
        textures.append({"sampler": 0, "source": im_i})
        return tx_i

    tx_alb = _put_img_jpeg(alb, True, "albedo", subsampling=1)
    tx_orm = _put_img_jpeg(orm_512, False, "orm", subsampling=0)
    tx_nrm = _put_img_jpeg(nrm, False, "normal", subsampling=1)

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
        tx_em = _put_img_jpeg(np.clip(em_full / em_max, 0.0, 1.0), True, "emissive", subsampling=1)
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
        "asset": {"version": "2.0", "generator": "Krator Fleet-Born & Shore-Kin 1K Prop Compiler v2"},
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
    js = json.dumps(gltf_j, separators=(",", ":"), allow_nan=False).encode("utf-8")
    js += b" " * ((-len(js)) % 4)
    glb_bytes = (
        struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb))
        + struct.pack("<II", len(js), 0x4E4F534A) + js
        + struct.pack("<II", len(binb), 0x004E4942) + binb
    )
    out_path.write_bytes(glb_bytes)

    rec: Dict[str, Any] = dict(prop_meta)
    rec["id"] = prop_id
    rec.setdefault("name", rec.get("label", prop_id))
    rec["glb"] = f"pieces/props/{prop_id}.glb"
    rec.setdefault("grip", "fist")
    rec["godot_native"] = True

    del alb, ao_1k, rgh_1k, met_1k, nrm, em_full, orm_512
    gc.collect()
    return rec


# ===========================================================================================================
# 4. AUTHOR ALL 26 NON-FERROUS FLEET-BORN & SHORE-KIN 1K PBR PROPS & EDIBLES
# ===========================================================================================================

def build_all_26_fleetborn_props() -> Dict[str, Dict[str, Any]]:
    built: Dict[str, Dict[str, Any]] = {}

    # Canonical shared non-ferrous material palettes (`0%` ferrous iron / rusty steel!)
    MAT_PAKTONG = {"color": "#cfd7df", "metallic": 0.95, "roughness": 0.22, "library": "metal.paktong.brushed", "relief": "watered_fluted"}
    MAT_PAKTONG_SCALE = {"color": "#d4dce3", "metallic": 0.94, "roughness": 0.24, "pattern": "fleet-born/paktong-wave-scale", "pat_mix": 0.50}
    MAT_BRONZE = {"color": "#c98342", "metallic": 0.92, "roughness": 0.25, "library": "metal.bronze"}
    MAT_NEPHRITE = {"color": "#2f6e4d", "metallic": 0.00, "roughness": 0.20, "library": "stone.nephrite", "relief": "watered_fluted"}
    MAT_WHALEBONE = {"color": "#e8e0cc", "metallic": 0.00, "roughness": 0.34, "library": "bone.ivory", "relief": "watered_fluted"}
    MAT_MAKOTOOTH = {"color": "#f4f0e4", "metallic": 0.00, "roughness": 0.17, "relief": "watered_fluted"}
    MAT_RAYHIDE = {"color": "#2e2545", "metallic": 0.00, "roughness": 0.44, "library": "leather.shagreen.rayskin"}
    MAT_BYSSUS = {"color": "#dcb448", "metallic": 0.18, "roughness": 0.30, "library": "cloth.silk.golden_cable"}
    MAT_CATECHU = {"color": "#7e3424", "metallic": 0.00, "roughness": 0.66, "pattern": "fleet-born/catechu-three-ring-border", "pat_mix": 0.45}
    MAT_KAURI = {"color": "#8b633b", "metallic": 0.00, "roughness": 0.48, "library": "wood.carved"}
    MAT_KELP_LACQ = {"color": "#1d332a", "metallic": 0.00, "roughness": 0.28, "library": "bark.kelp.stipe"}
    MAT_NACRE = {"color": "#d4eeea", "metallic": 0.08, "roughness": 0.16, "library": "shell.nacre"}
    MAT_SEVE_BLEUE = {"color": "#1b4d5c", "metallic": 0.00, "roughness": 0.56, "pattern": "fleet-born/seve-bleue-batik", "pat_mix": 0.58}
    MAT_PANDAN = {"color": "#bfa978", "metallic": 0.00, "roughness": 0.70, "library": "straw.plaited"}

    # -------------------------------------------------------------------------------------------------------
    # 1. `fb_paktong_toggle_harpoon` (1H barbed `paktong` toggle-harpoon w/ braided `sea-byssus` line-coil)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.56, 0.005), (-0.50, 0.020), (-0.44, 0.016), (0.58, 0.017), (0.64, 0.024)], n_seg=20, mat_slot=0)
    add_helical_cord(m, -0.10, 0.14, 0.0185, 0.0185, 7.0, 0.0032, mat_slot=3, n_steps=26)
    add_lathe_y(m, [(0.62, 0.024), (0.68, 0.021), (0.74, 0.013)], n_seg=20, mat_slot=1)  # Paktong socket ferrule
    add_lathe_y(m, [(-0.52, 0.022), (-0.46, 0.022)], n_seg=18, mat_slot=2)  # Nephrite butt ring
    # Sculpted toggle-harpoon head (`y = 0.72..1.14`) w/ asymmetric twin toggle barbs & pivot pin
    add_fullered_blade(
        m,
        [(0.0, 0.72, 0.0), (0.0, 0.88, 0.0), (0.0, 1.04, 0.0), (0.0, 1.16, 0.0)],
        widths=[0.016, 0.036, 0.024, 0.002],
        thicks=[0.012, 0.013, 0.009, 0.002],
        mat_blade=1, mat_fuller=2, double_edged=True,
    )
    for sgn_b, yb_root in ((1.0, 0.94), (-1.0, 0.89)):
        add_swept_tube(
            m,
            [(0.0, yb_root, sgn_b * 0.012), (0.0, yb_root - 0.06, sgn_b * 0.052), (0.0, yb_root - 0.11, sgn_b * 0.068)],
            [(0.008, 0.010), (0.006, 0.008), (0.0015, 0.002)],
            mat_slot=1, n_seg=10,
        )
    # Coiled golden sea-byssus paying-line drum lashed forward of grip (`y = 0.24..0.38`)
    add_helical_cord(m, 0.24, 0.38, 0.026, 0.026, 8.0, 0.0042, mat_slot=4, n_steps=32)
    t1_h, t2_h = gnat.NativePropMesh(), gnat.NativePropMesh()
    add_swept_tube(t1_h, [(0.0, 0.0, 0.0), (0.0, 0.0, 0.13)], [(0.004, 0.004)] * 2, mat_slot=4, n_seg=8)
    add_lathe_z(t2_h, [(0.0, 0.004), (0.04, 0.016), (0.09, 0.012), (0.11, 0.003)], n_seg=14, mat_slot=2)
    built["fb_paktong_toggle_harpoon"] = export_sculpted_prop_glb(
        "fb_paktong_toggle_harpoon", m,
        [MAT_KAURI, MAT_PAKTONG, MAT_NEPHRITE, MAT_CATECHU, MAT_BYSSUS],
        {
            "label": "Fleet-Born Barbed Paktong Toggle-Harpoon & Golden Byssus Line-Coil",
            "hand": "R", "kind": "spear", "grip": "fist", "blade": [0.68, 1.16],
            "people": "cflit_qbon", "culture_label": "!Flīt-!Bōn (Fleet-Born)", "subset": "Pelagic & Dive Arms",
        },
        tassel_spec=((0.0, 0.24, -0.026), 0.13, 0.11, t1_h, t2_h),
    )

    # -------------------------------------------------------------------------------------------------------
    # 2. `fb_trench_trident_gaff` (2H three-pronged `paktong` & sawn-`nephrite` deep-dive pole-spear)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.70, 0.006), (-0.64, 0.024), (-0.56, 0.018), (0.82, 0.0185), (0.88, 0.028)], n_seg=22, mat_slot=0)
    add_lathe_y(m, [(-0.09, 0.020), (0.11, 0.020)], n_seg=20, mat_slot=3)
    add_lathe_y(m, [(0.22, 0.020), (0.58, 0.020)], n_seg=20, mat_slot=3)
    # Sawn green-nephrite & paktong 3-ring trident crossbar (`y = 0.88..0.94`)
    m.add_box((0.0, 0.91, 0.0), (0.022, 0.034, 0.112), mat_slot=2, bevel=0.005)
    m.add_box((0.0, 0.91, 0.0), (0.025, 0.020, 0.048), mat_slot=4, bevel=0.003)
    # Center spear tine (`y = 0.94..1.38`) + flanking barbed paktong tines (`z = ±0.092`) + recurved trench gaff
    add_fullered_blade(
        m,
        [(0.0, 0.94, 0.0), (0.0, 1.12, 0.0), (0.0, 1.28, 0.0), (0.0, 1.38, 0.0)],
        widths=[0.022, 0.032, 0.020, 0.002],
        thicks=[0.012, 0.012, 0.008, 0.002],
        mat_blade=1, mat_fuller=2, double_edged=True,
    )
    for sz_t in (-1.0, 1.0):
        add_swept_tube(
            m,
            [(0.0, 0.92, sz_t * 0.088), (0.0, 1.06, sz_t * 0.098), (0.0, 1.22, sz_t * 0.092), (0.0, 1.32, sz_t * 0.080)],
            [(0.011, 0.013), (0.010, 0.012), (0.008, 0.010), (0.002, 0.002)],
            mat_slot=1, n_seg=12,
        )
        add_swept_tube(
            m,
            [(0.0, 1.23, sz_t * 0.088), (0.0, 1.17, sz_t * 0.058)],
            [(0.006, 0.007), (0.0015, 0.002)],
            mat_slot=1, n_seg=8,
        )
    add_swept_tube(
        m,
        [(0.0, 0.85, 0.016), (0.0, 0.80, 0.082), (0.0, 0.73, 0.096)],
        [(0.010, 0.012), (0.008, 0.009), (0.002, 0.002)],
        mat_slot=1, n_seg=10,
    )
    built["fb_trench_trident_gaff"] = export_sculpted_prop_glb(
        "fb_trench_trident_gaff", m,
        [MAT_KELP_LACQ, MAT_PAKTONG, MAT_NEPHRITE, MAT_RAYHIDE, {"custom_band_fn": band_three_ring_emblem()}],
        {
            "label": "Trench-Ward Three-Pronged Paktong & Sawn-Nephrite Dive Trident-Gaff",
            "hand": "R", "kind": "spear", "grip": "fist",
            "support": [0.0, 0.22, 0.0, 0.0, 0.58, 0.0], "blade": [0.84, 1.38],
            "people": "cflit_qbon", "culture_label": "!Flīt-!Bōn (Fleet-Born)", "subset": "Pelagic & Dive Arms",
        },
    )

    # -------------------------------------------------------------------------------------------------------
    # 3. `fb_whalebone_sharktooth_club` (1H dense sperm-whale jawbone club inset w/ serrated mako teeth)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.16, 0.006), (-0.13, 0.026), (-0.09, 0.018), (0.12, 0.019), (0.16, 0.024)], n_seg=20, mat_slot=2)
    add_helical_cord(m, -0.09, 0.11, 0.020, 0.020, 6.5, 0.0032, mat_slot=3, n_steps=24)
    add_lathe_y(m, [(0.14, 0.025), (0.18, 0.026)], n_seg=20, mat_slot=4)  # Paktong bolster
    # Dense sculpted paddle-body of polished sperm-whale jawbone (`y = 0.17..0.70`)
    add_swept_tube(
        m,
        [(0.0, 0.17, 0.0), (0.0, 0.32, 0.005), (0.0, 0.50, 0.010), (0.0, 0.64, 0.006), (0.0, 0.71, 0.0)],
        [(0.016, 0.032), (0.018, 0.052), (0.019, 0.058), (0.016, 0.046), (0.008, 0.018)],
        mat_slot=0, n_seg=18,
    )
    # 12 serrated triangular white mako-shark teeth lashed along `+Z` and `-Z` edges with golden byssus cord
    for ti_y in np.linspace(0.24, 0.62, 6):
        w_loc = 0.048 if 0.28 <= ti_y <= 0.56 else 0.040
        for sgn_z in (1.0, -1.0):
            zc_t = 0.006 + sgn_z * w_loc
            m.add_blade(
                [
                    (ti_y - 0.022, zc_t, 0.016, 0.006),
                    (ti_y, zc_t + sgn_z * 0.024, 0.010, 0.004),
                    (ti_y + 0.022, zc_t, 0.003, 0.002),
                ],
                mat_slot=1,
            )
            add_lathe_y(m, [(ti_y - 0.006, 0.008), (ti_y + 0.006, 0.008)], n_seg=10, mat_slot=3, offset=(0.0, 0.0, zc_t - sgn_z * 0.004))
    built["fb_whalebone_sharktooth_club"] = export_sculpted_prop_glb(
        "fb_whalebone_sharktooth_club", m,
        [MAT_WHALEBONE, MAT_MAKOTOOTH, MAT_RAYHIDE, MAT_BYSSUS, MAT_PAKTONG],
        {
            "label": "Sperm-Whale Jawbone & Serrated Mako-Tooth Boarding Club",
            "hand": "R", "kind": "mace", "grip": "fist", "blade": [0.18, 0.71],
            "people": "cflit_qbon", "culture_label": "!Flīt-!Bōn (Fleet-Born)", "subset": "Pelagic & Dive Arms",
        },
    )

    # -------------------------------------------------------------------------------------------------------
    # 4. `fb_paktong_flensing_cutlass` (1H heavy corrosion-proof `paktong` boarding & blubber cleaver)
    #    Convex cutting edge strictly toward `+Z` (knuckles)!
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.11, 0.005), (-0.095, 0.024), (-0.075, 0.018)], n_seg=18, mat_slot=2)  # Nephrite wheel pommel
    add_lathe_y(m, [(-0.075, 0.017), (0.075, 0.018)], n_seg=18, mat_slot=3, scale_xz=(0.78, 1.15))  # Ray-hide grip
    add_helical_cord(m, -0.065, 0.068, 0.015, 0.021, 5.0, 0.0026, mat_slot=4, n_steps=22)
    # Swept `paktong-wave-scale` knuckle-bow D-guard protecting `+Z` knuckles
    m.add_box((0.0, 0.082, 0.006), (0.024, 0.010, 0.056), mat_slot=1, bevel=0.003)
    add_swept_tube(
        m,
        [(0.0, 0.082, 0.052), (0.0, 0.035, 0.072), (0.0, -0.045, 0.066), (0.0, -0.082, 0.020)],
        [(0.014, 0.007), (0.016, 0.006), (0.014, 0.006), (0.010, 0.006)],
        mat_slot=1, n_seg=12,
    )
    # Broad heavy flensing cutlass blade (`y = 0.09..0.74`, convex belly toward `+Z`)
    add_fullered_blade(
        m,
        [
            (0.0, 0.09, 0.004),
            (0.0, 0.24, 0.010),
            (0.0, 0.42, 0.020),
            (0.0, 0.58, 0.028),
            (0.0, 0.69, 0.018),
            (0.0, 0.75, -0.006),
        ],
        widths=[0.026, 0.032, 0.038, 0.044, 0.034, 0.003],
        thicks=[0.009, 0.0085, 0.008, 0.007, 0.005, 0.002],
        edge_dir=(0.0, 0.0, 1.0),
        mat_blade=0, mat_fuller=1, double_edged=False,
    )
    built["fb_paktong_flensing_cutlass"] = export_sculpted_prop_glb(
        "fb_paktong_flensing_cutlass", m,
        [MAT_PAKTONG, MAT_PAKTONG_SCALE, MAT_NEPHRITE, MAT_RAYHIDE, MAT_BYSSUS],
        {
            "label": "Fleet-Born Heavy Paktong Boarding & Blubber-Flensing Cutlass",
            "hand": "R", "kind": "sword", "grip": "fist", "blade": [0.09, 0.75],
            "people": "cflit_qbon", "culture_label": "!Flīt-!Bōn (Fleet-Born)", "subset": "Pelagic & Dive Arms",
        },
    )

    # -------------------------------------------------------------------------------------------------------
    # 5. `fb_abalone_diving_knife` (1H vent-diver's pointed pry-blade w/ green-nephrite pommel & abalone inlay)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.095, 0.004), (-0.082, 0.021), (-0.062, 0.016)], n_seg=16, mat_slot=2)  # Nephrite pry-pommel
    add_lathe_y(m, [(-0.062, 0.016), (0.062, 0.017)], n_seg=20, mat_slot=3, scale_xz=(0.76, 1.12))  # Abalone-nacre grip
    for ry_b in (-0.035, 0.0, 0.035):
        add_lathe_y(m, [(ry_b - 0.004, 0.0178), (ry_b + 0.004, 0.0178)], n_seg=18, mat_slot=0, scale_xz=(0.78, 1.14))
    m.add_box((0.0, 0.068, 0.0), (0.016, 0.008, 0.036), mat_slot=0, bevel=0.003)
    add_fullered_blade(
        m,
        [(0.0, 0.075, 0.0), (0.0, 0.18, 0.0), (0.0, 0.28, 0.0), (0.0, 0.355, 0.0)],
        widths=[0.022, 0.024, 0.018, 0.003],
        thicks=[0.008, 0.008, 0.006, 0.002],
        mat_blade=0, mat_fuller=1, double_edged=True,
    )
    built["fb_abalone_diving_knife"] = export_sculpted_prop_glb(
        "fb_abalone_diving_knife", m,
        [MAT_PAKTONG, MAT_PAKTONG_SCALE, MAT_NEPHRITE, MAT_NACRE],
        {
            "label": "Abalone-Inlaid Paktong & Nephrite Vent-Diver's Pry Knife",
            "hand": "R", "kind": "dagger", "grip": "fist", "blade": [0.07, 0.355],
            "people": "cflit_qbon", "culture_label": "!Flīt-!Bōn (Fleet-Born)", "subset": "Pelagic & Dive Arms",
        },
    )

    # -------------------------------------------------------------------------------------------------------
    # 6. `fb_baleen_recurve_deck_bow` (`L`, stringless laminated whale-baleen & drift-yew bow)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    # Riser at `[0, 0, 0]`, double-recurve limbs along `±Y`, string nocks at `(0, ±0.64, -0.095)` (`0` string mesh!)
    bow_pts = [
        (0.0, -0.645, -0.095),
        (0.0, -0.560, -0.042),
        (0.0, -0.410, 0.032),
        (0.0, -0.220, 0.026),
        (0.0, -0.085, 0.006),
        (0.0, 0.000, 0.000),
        (0.0, 0.085, 0.006),
        (0.0, 0.220, 0.026),
        (0.0, 0.410, 0.032),
        (0.0, 0.560, -0.042),
        (0.0, 0.645, -0.095),
    ]
    bow_rad = [
        (0.007, 0.010), (0.009, 0.016), (0.010, 0.022), (0.012, 0.024),
        (0.015, 0.021), (0.016, 0.020), (0.015, 0.021),
        (0.012, 0.024), (0.010, 0.022), (0.009, 0.016), (0.007, 0.010),
    ]
    add_swept_tube(m, bow_pts, bow_rad, mat_slot=0, n_seg=16)  # Laminated dark baleen & drift-yew core
    add_lathe_y(m, [(-0.078, 0.021), (0.078, 0.021)], n_seg=18, mat_slot=1, scale_xz=(0.82, 1.08))  # Ray-hide grip
    for sy_b in (-1.0, 1.0):
        add_lathe_y(m, [(sy_b * 0.085 - 0.014, 0.022), (sy_b * 0.085 + 0.014, 0.022)], n_seg=16, mat_slot=2)
        add_swept_tube(
            m,
            [(0.0, sy_b * 0.555, -0.040), (0.0, sy_b * 0.652, -0.098)],
            [(0.010, 0.014), (0.006, 0.009)],
            mat_slot=3, n_seg=12,
        )
    built["fb_baleen_recurve_deck_bow"] = export_sculpted_prop_glb(
        "fb_baleen_recurve_deck_bow", m,
        [MAT_KELP_LACQ, MAT_RAYHIDE, MAT_PAKTONG, MAT_WHALEBONE],
        {
            "label": "Laminated Whale-Baleen & Drift-Yew Salt-Proof Recurve Deck Bow",
            "hand": "L", "kind": "bow", "grip": "fist",
            "string": [0.0, 0.645, -0.095, 0.0, -0.645, -0.095],
            "arrow": "arrow", "arrow_arm": 1.65,
            "people": "cflit_qbon", "culture_label": "!Flīt-!Bōn (Fleet-Born)", "subset": "Pelagic & Dive Arms",
        },
    )

    # -------------------------------------------------------------------------------------------------------
    # 7. `fb_unshackled_chain_hook` (1H severed `paktong` mooring-shackle & boarding gaff w/ Verlet chain)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.18, 0.006), (-0.15, 0.024), (-0.11, 0.018), (0.52, 0.019), (0.58, 0.028)], n_seg=20, mat_slot=0)
    add_helical_cord(m, -0.08, 0.14, 0.020, 0.020, 6.0, 0.0034, mat_slot=2, n_steps=24)
    # Heavy paktong boarding gaff beak (`+Z`) + chisel spike (`y = 0.58..0.76`)
    add_fullered_blade(
        m,
        [(0.0, 0.58, 0.0), (0.0, 0.68, 0.0), (0.0, 0.77, 0.0)],
        widths=[0.022, 0.018, 0.003], thicks=[0.014, 0.010, 0.003],
        mat_blade=1, double_edged=True,
    )
    add_swept_tube(
        m,
        [(0.0, 0.57, 0.015), (0.0, 0.62, 0.095), (0.0, 0.54, 0.142), (0.0, 0.45, 0.115)],
        [(0.015, 0.018), (0.013, 0.016), (0.010, 0.012), (0.003, 0.004)],
        mat_slot=1, n_seg=12,
    )
    # Dynamic Verlet severed paktong mooring chain (`Tassel_0` intact links -> `Tassel_0_tip` OPEN severed shackle!)
    c_t1, c_t2 = gnat.NativePropMesh(), gnat.NativePropMesh()
    add_torus_link(c_t1, (0.0, 0.0, 0.045), 0.022, 0.042, 0.0075, "yz", mat_slot=1)
    add_torus_link(c_t1, (0.0, 0.0, 0.110), 0.022, 0.042, 0.0075, "xz", mat_slot=1)
    add_torus_link(c_t2, (0.0, 0.0, 0.055), 0.028, 0.052, 0.0085, "yz", mat_slot=1, open_gap=True)
    built["fb_unshackled_chain_hook"] = export_sculpted_prop_glb(
        "fb_unshackled_chain_hook", m,
        [MAT_KAURI, MAT_PAKTONG, {"custom_band_fn": band_signal_semaphore()}],
        {
            "label": "Unshackled Exile's Severed Paktong Shackle & Boarding Gaff",
            "hand": "R", "kind": "axe", "grip": "fist", "blade": [0.44, 0.77],
            "people": "cflit_qbon", "culture_label": "!Flīt-!Bōn (Fleet-Born)", "subset": "Pelagic & Dive Arms",
        },
        tassel_spec=((0.0, -0.15, 0.0), 0.145, 0.105, c_t1, c_t2),
    )

    # -------------------------------------------------------------------------------------------------------
    # 8. `fb_rayhide_moonpool_buckler` (`LeftHand`, `low_turn: 90`, bruised-indigo ray-hide & paktong buckler)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    # Build on `+Z` front, `-Z` grip, then transform via `apply_shield_left_hand_basis` -> front `-X`, top `-Y`!
    add_lathe_z(m, [(0.024, 0.215), (0.036, 0.185), (0.052, 0.078)], n_seg=28, mat_slot=0)  # Domed ray-hide face
    add_lathe_z(m, [(0.014, 0.215), (0.024, 0.215), (0.012, 0.008)], n_seg=28, mat_slot=3)  # Whalebone backing
    add_lathe_z(m, [(0.014, 0.222), (0.028, 0.222), (0.030, 0.206)], n_seg=28, mat_slot=1)  # Paktong wave-scale rim
    add_lathe_z(m, [(0.048, 0.082), (0.072, 0.056), (0.085, 0.005)], n_seg=22, mat_slot=1)  # Central paktong boss
    add_lathe_z(m, [(0.044, 0.118), (0.050, 0.084)], n_seg=24, mat_slot=2)  # Sawn-nephrite 3-ring boss collar
    for ri_b in range(8):
        ang_r = ri_b * (2.0 * math.pi / 8.0)
        add_lathe_z(
            m, [(0.026, 0.011), (0.035, 0.007), (0.037, 0.002)], n_seg=10, mat_slot=1,
            offset=(math.cos(ang_r) * 0.188, math.sin(ang_r) * 0.188, 0.0),
        )
    add_shield_rear_grip(m, 0.014, mat_bar=3, mat_strap=4)
    apply_shield_left_hand_basis(m)
    built["fb_rayhide_moonpool_buckler"] = export_sculpted_prop_glb(
        "fb_rayhide_moonpool_buckler", m,
        [MAT_RAYHIDE, MAT_PAKTONG_SCALE, MAT_NEPHRITE, MAT_WHALEBONE, MAT_CATECHU],
        {
            "label": "Moon-Pool Bruised-Indigo Stingray-Hide & Paktong Boarding Buckler",
            "hand": "L", "kind": "shield", "grip": "fist", "low_turn": 90,
            "people": "cflit_qbon", "culture_label": "!Flīt-!Bōn (Fleet-Born)", "subset": "Pelagic & Dive Arms",
        },
    )

    # -------------------------------------------------------------------------------------------------------
    # 9. `fb_tortoiseshell_paktong_pavise` (`LeftHand`, `low_turn: 90`, sea-turtle scute & paktong gangway shield)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_curved_panel_grid(
        m, hw=0.27, hh=0.43, z_front=0.038, camber_z=0.052, thick=0.014,
        mat_front=0, mat_back=3, window_hole=(-0.065, 0.065, 0.21, 0.28),
    )
    # Paktong wave-scale outer frame + rock-crystal viewing grille + 3-ring clan plaque
    for sx_p in (-0.272, 0.272):
        m.add_box((sx_p, 0.0, 0.034), (0.014, 0.436, 0.014), mat_slot=1, bevel=0.004)
    for sy_p in (-0.432, 0.432):
        m.add_box((0.0, sy_p, 0.056), (0.278, 0.015, 0.022), mat_slot=1, bevel=0.004)
    m.add_box((0.0, 0.245, 0.078), (0.075, 0.042, 0.008), mat_slot=1, bevel=0.003)
    m.add_box((0.0, -0.02, 0.090), (0.14, 0.095, 0.009), mat_slot=2, bevel=0.003)
    add_lathe_z(m, [(0.088, 0.048), (0.106, 0.032), (0.114, 0.004)], n_seg=18, mat_slot=4, offset=(0.0, -0.02, 0.0))
    add_shield_rear_grip(m, 0.026, mat_bar=3, mat_strap=1)
    apply_shield_left_hand_basis(m)
    built["fb_tortoiseshell_paktong_pavise"] = export_sculpted_prop_glb(
        "fb_tortoiseshell_paktong_pavise", m,
        [
            {"custom_band_fn": band_tortoiseshell_scute()},
            MAT_PAKTONG_SCALE,
            {"custom_band_fn": band_three_ring_emblem()},
            MAT_RAYHIDE,
            MAT_NEPHRITE,
        ],
        {
            "label": "Ark-Ward Sea-Turtle Carapace & Paktong-Wave-Scale Gangway Pavise",
            "hand": "L", "kind": "shield", "grip": "fist", "low_turn": 90,
            "people": "cflit_qbon", "culture_label": "!Flīt-!Bōn (Fleet-Born)", "subset": "Pelagic & Dive Arms",
        },
    )

    # -------------------------------------------------------------------------------------------------------
    # 10. `sk_kauri_peavey_cant_hook` (2H Shore-Kin `Kauri-Chute` spar-turning pike & hinged cant-hook)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_lathe_y(
        m,
        [(-0.62, 0.006), (-0.58, 0.024), (-0.50, 0.019), (0.20, 0.022), (0.68, 0.026), (0.86, 0.020), (0.98, 0.016)],
        n_seg=22, mat_slot=0,
    )
    add_helical_cord(m, -0.09, 0.12, 0.022, 0.022, 6.0, 0.0034, mat_slot=3, n_steps=24)
    add_helical_cord(m, 0.24, 0.56, 0.025, 0.025, 8.0, 0.0034, mat_slot=3, n_steps=28)
    # Cast marine-bronze & paktong clasp collar (`y = 0.78..0.88`) + terminal paktong log-pike (`y = 0.98..1.24`)
    add_lathe_y(m, [(0.78, 0.028), (0.88, 0.025)], n_seg=20, mat_slot=2)
    add_lathe_y(m, [(0.96, 0.021), (1.08, 0.013), (1.24, 0.002)], n_seg=16, mat_slot=1)
    # Hinged curved paktong cant-hook dog (`+Z` side, `y = 0.84 -> 0.62`)
    add_swept_tube(
        m,
        [(0.0, 0.84, 0.024), (0.0, 0.79, 0.105), (0.0, 0.69, 0.138), (0.0, 0.61, 0.092), (0.0, 0.64, 0.052)],
        [(0.012, 0.016), (0.011, 0.015), (0.010, 0.014), (0.008, 0.011), (0.003, 0.004)],
        mat_slot=1, n_seg=12,
    )
    built["sk_kauri_peavey_cant_hook"] = export_sculpted_prop_glb(
        "sk_kauri_peavey_cant_hook", m,
        [MAT_KAURI, MAT_PAKTONG, MAT_BRONZE, MAT_PANDAN],
        {
            "label": "Shore-Kin Kauri-Chute Bronze & Paktong Spar-Turning Peavey Cant-Hook",
            "hand": "R", "kind": "spear", "grip": "fist",
            "support": [0.0, 0.22, 0.0, 0.0, 0.56, 0.0], "blade": [0.60, 1.24],
            "people": "shore_kin", "culture_label": "Shore-Kin (Arch Half-Divers)", "subset": "Shore-Kin Timber & Careening Gear",
        },
    )

    # -------------------------------------------------------------------------------------------------------
    # 11. `sk_barnacle_caulking_adze` (1H Shore-Kin bronze/paktong careening scraper-adze)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_swept_tube(
        m,
        [(0.0, -0.17, -0.012), (0.0, -0.04, 0.0), (0.0, 0.16, 0.006), (0.0, 0.36, -0.008), (0.0, 0.44, -0.012)],
        [(0.016, 0.022), (0.015, 0.019), (0.015, 0.020), (0.016, 0.022), (0.014, 0.018)],
        mat_slot=0, n_seg=16,
    )
    add_helical_cord(m, -0.08, 0.09, 0.017, 0.021, 6.0, 0.003, mat_slot=3, n_steps=22)
    m.add_box((0.0, 0.39, -0.010), (0.024, 0.028, 0.032), mat_slot=1, bevel=0.004)
    # Transverse curved bronze adze blade (`+Z` side) + flared paktong caulking-mallet poll (`-Z` side)
    add_swept_tube(
        m,
        [(0.0, 0.395, 0.018), (0.0, 0.382, 0.072), (0.0, 0.345, 0.118), (0.0, 0.312, 0.142)],
        [(0.022, 0.009), (0.028, 0.008), (0.034, 0.006), (0.038, 0.002)],
        mat_slot=1, n_seg=12,
    )
    add_lathe_z(m, [(-0.088, 0.024), (-0.078, 0.026), (-0.038, 0.018)], n_seg=18, mat_slot=2, offset=(0.0, 0.39, 0.0))
    built["sk_barnacle_caulking_adze"] = export_sculpted_prop_glb(
        "sk_barnacle_caulking_adze", m,
        [MAT_KAURI, MAT_BRONZE, MAT_PAKTONG, MAT_CATECHU],
        {
            "label": "Shore-Kin Marine-Bronze & Paktong Careening Scraper-Adze",
            "hand": "R", "kind": "axe", "grip": "fist", "blade": [0.30, 0.45],
            "people": "shore_kin", "culture_label": "Shore-Kin (Arch Half-Divers)", "subset": "Shore-Kin Timber & Careening Gear",
        },
    )

    # -------------------------------------------------------------------------------------------------------
    # 12. `fb_nephrite_jettison_weight` (`L`, `hang: [0, 0, 1]`, carved green-nephrite free-dive descent weight)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    # Quick-slip catechu loop & whalebone slip-toggle at `[0, 0, 0]`, hydrodynamic fluted nephrite bell along `+Z`
    add_torus_link(m, (0.0, 0.0, 0.018), 0.034, 0.022, 0.006, "yz", mat_slot=2)
    add_lathe_y(m, [(-0.048, 0.004), (-0.035, 0.008), (0.035, 0.008), (0.048, 0.004)], n_seg=14, mat_slot=3, offset=(0.0, 0.0, 0.004))
    add_torus_link(m, (0.0, 0.0, 0.048), 0.016, 0.016, 0.005, "xz", mat_slot=1)
    add_lathe_z(
        m,
        [(0.056, 0.006), (0.072, 0.030), (0.115, 0.052), (0.168, 0.058), (0.198, 0.046), (0.212, 0.006)],
        n_seg=24, mat_slot=0, flute_amp=0.05, flute_freq=8,
    )
    add_lathe_z(m, [(0.132, 0.056), (0.152, 0.059)], n_seg=24, mat_slot=1)  # Paktong fathom-band
    built["fb_nephrite_jettison_weight"] = export_sculpted_prop_glb(
        "fb_nephrite_jettison_weight", m,
        [MAT_NEPHRITE, MAT_PAKTONG, MAT_CATECHU, MAT_WHALEBONE],
        {
            "label": "Quick-Jettison Fluted Green-Nephrite & Paktong Trench Descent Weight",
            "hand": "L", "kind": "tool", "grip": "fist",
            "hang": [0, 0, 1], "hang_clear": [0.068, 0.068, 0.22],
            "people": "cflit_qbon", "culture_label": "!Flīt-!Bōn (Fleet-Born)", "subset": "Dive, Acoustic & Tally Gear",
        },
    )

    # -------------------------------------------------------------------------------------------------------
    # 13. `fb_frost_coral_cage_lantern` (`L`, `hang: [0, 0, 1]`, `etex` glowing cyan-teal `frost-coral` dive-lantern!)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_torus_link(m, (0.0, 0.0, 0.022), 0.042, 0.026, 0.006, "yz", mat_slot=0)  # Paktong bail ring
    add_lathe_z(m, [(0.044, 0.014), (0.062, 0.056), (0.076, 0.068), (0.082, 0.062)], n_seg=24, mat_slot=0)  # Top pressure dome
    add_lathe_z(m, [(0.205, 0.062), (0.218, 0.066), (0.236, 0.042), (0.244, 0.008)], n_seg=24, mat_slot=1)  # Nephrite ballast base
    # 6 perforated paktong protective cage ribs (`z = 0.074..0.212`)
    for ri_c in range(6):
        ang_c = ri_c * (2.0 * math.pi / 6.0)
        ca_c, sa_c = math.cos(ang_c), math.sin(ang_c)
        add_swept_tube(
            m,
            [(ca_c * 0.062, sa_c * 0.062, 0.075), (ca_c * 0.072, sa_c * 0.072, 0.142), (ca_c * 0.062, sa_c * 0.062, 0.210)],
            [(0.0055, 0.0055)] * 3, mat_slot=0, n_seg=8,
        )
    # Multi-branched emissive cyan-teal `frost-coral` specimen glowing inside (`mat_slot = 2` w/ `etex`!)
    add_swept_tube(
        m,
        [(0.0, 0.0, 0.206), (0.004, -0.004, 0.155), (-0.006, 0.005, 0.105)],
        [(0.018, 0.018), (0.014, 0.014), (0.007, 0.007)],
        mat_slot=2, n_seg=12, flute_amp=0.14, flute_freq=5,
    )
    for bx_c, by_c, z0_c, z1_c in ((0.028, 0.016, 0.168, 0.118), (-0.026, 0.018, 0.162, 0.114), (0.005, -0.030, 0.172, 0.124)):
        add_swept_tube(
            m,
            [(0.0, 0.0, z0_c), (bx_c * 0.65, by_c * 0.65, 0.5 * (z0_c + z1_c)), (bx_c, by_c, z1_c)],
            [(0.011, 0.011), (0.009, 0.009), (0.005, 0.005)],
            mat_slot=2, n_seg=10,
        )
    built["fb_frost_coral_cage_lantern"] = export_sculpted_prop_glb(
        "fb_frost_coral_cage_lantern", m,
        [
            MAT_PAKTONG,
            MAT_NEPHRITE,
            {"color": "#7af6ff", "metallic": 0.00, "roughness": 0.16, "emissive": "#4df2ff", "emissive_energy": 3.0, "relief": "salamander_scute"},
        ],
        {
            "label": "Perforated Paktong & Nephrite Glowing Frost-Coral Dive-Cage Lantern",
            "hand": "L", "kind": "tool", "grip": "fist",
            "hang": [0, 0, 1], "hang_clear": [0.078, 0.078, 0.245],
            "people": "cflit_qbon", "culture_label": "!Flīt-!Bōn (Fleet-Born)", "subset": "Dive, Acoustic & Tally Gear",
        },
    )

    # -------------------------------------------------------------------------------------------------------
    # 14. `fb_phonolite_lithophone_mallet` (`R`, whalebone-shafted nephrite & phonolite syzygy striker)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.14, 0.004), (-0.12, 0.016), (-0.09, 0.011), (0.27, 0.0095), (0.31, 0.014)], n_seg=18, mat_slot=0)
    add_lathe_y(m, [(-0.06, 0.013), (0.07, 0.013)], n_seg=18, mat_slot=3)
    # Transverse ringing grey phonolite & green-nephrite striker head along `Z` (`y = 0.295`)
    add_lathe_z(
        m,
        [(-0.072, 0.005), (-0.066, 0.024), (-0.032, 0.028), (0.032, 0.028), (0.066, 0.024), (0.072, 0.005)],
        n_seg=22, mat_slot=1, offset=(0.0, 0.295, 0.0),
    )
    for sz_m in (-0.046, 0.046):
        add_lathe_z(m, [(sz_m - 0.008, 0.029), (sz_m + 0.008, 0.029)], n_seg=22, mat_slot=2, offset=(0.0, 0.295, 0.0))
    add_lathe_y(m, [(0.26, 0.016), (0.33, 0.015), (0.34, 0.004)], n_seg=16, mat_slot=4)
    built["fb_phonolite_lithophone_mallet"] = export_sculpted_prop_glb(
        "fb_phonolite_lithophone_mallet", m,
        [
            MAT_WHALEBONE,
            {"color": "#58626b", "metallic": 0.00, "roughness": 0.32, "relief": "watered_fluted"},
            MAT_NEPHRITE,
            MAT_SEVE_BLEUE,
            MAT_PAKTONG,
        ],
        {
            "label": "Syzygy Whalebone-Shafted Phonolite & Sawn-Nephrite Lithophone Mallet",
            "hand": "R", "kind": "tool", "grip": "fist", "blade": [0.24, 0.34],
            "people": "cflit_qbon", "culture_label": "!Flīt-!Bōn (Fleet-Born)", "subset": "Dive, Acoustic & Tally Gear",
        },
    )

    # -------------------------------------------------------------------------------------------------------
    # 15. `fb_hydrophone_ear_horn` (`R`, `260 Hz` ceramic & nephrite Ghost-Tsunami listening horn)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    horn_spine = [
        (0.0, -0.145, -0.028),
        (0.0, -0.075, -0.008),
        (0.0, 0.000, 0.000),
        (0.0, 0.095, 0.014),
        (0.0, 0.195, 0.048),
        (0.0, 0.275, 0.098),
        (0.0, 0.315, 0.132),
    ]
    horn_rad = [
        (0.026, 0.026), (0.014, 0.014), (0.017, 0.017),
        (0.022, 0.022), (0.038, 0.038), (0.068, 0.068), (0.092, 0.092),
    ]
    add_swept_tube(m, horn_spine, horn_rad, mat_slot=0, n_seg=24, flute_amp=0.03, flute_freq=10)
    add_helical_cord(m, -0.055, 0.065, 0.019, 0.019, 5.0, 0.003, mat_slot=3, n_steps=20)
    # Sawn-nephrite 260 Hz resonance ring & paktong bell rim + whalebone ear-cup
    add_lathe_y(m, [(-0.152, 0.030), (-0.138, 0.026)], n_seg=20, mat_slot=4, offset=(0.0, 0.0, -0.028))
    add_swept_tube(m, [(0.0, 0.295, 0.115), (0.0, 0.318, 0.135)], [(0.088, 0.088), (0.095, 0.095)], mat_slot=1, n_seg=24, cap_ends=False)
    add_lathe_y(m, [(0.082, 0.025), (0.112, 0.026)], n_seg=20, mat_slot=2, offset=(0.0, 0.0, 0.012))
    built["fb_hydrophone_ear_horn"] = export_sculpted_prop_glb(
        "fb_hydrophone_ear_horn", m,
        [
            {"color": "#dbe6e2", "metallic": 0.00, "roughness": 0.18, "relief": "watered_fluted"},
            MAT_PAKTONG,
            MAT_NEPHRITE,
            MAT_CATECHU,
            MAT_WHALEBONE,
        ],
        {
            "label": "260 Hz Glazed Sea-Ceramic & Sawn-Nephrite Ghost-Tsunami Listening Horn",
            "hand": "R", "kind": "tool", "grip": "fist",
            "people": "cflit_qbon", "culture_label": "!Flīt-!Bōn (Fleet-Born)", "subset": "Dive, Acoustic & Tally Gear",
        },
    )

    # -------------------------------------------------------------------------------------------------------
    # 16. `fb_catechu_knot_tally_frame` (`L`, `grip: "flat"`, `upright: [1, 0, 0]`, sea-ledger token frame)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    # Drift-slate backing & mortised whalebone frame (`0.26 × 0.19 m`, facing `+X`)
    m.add_box((-0.002, 0.008, 0.0), (0.007, 0.125, 0.088), mat_slot=0, bevel=0.003)
    for sy_f in (-0.122, 0.138):
        m.add_box((0.002, sy_f, 0.0), (0.012, 0.012, 0.098), mat_slot=1, bevel=0.003)
    for sz_f in (-0.090, 0.090):
        m.add_box((0.002, 0.008, sz_f), (0.012, 0.132, 0.010), mat_slot=1, bevel=0.003)
    m.add_box((0.008, 0.138, 0.0), (0.008, 0.014, 0.048), mat_slot=4, bevel=0.002)
    # 5 knotted catechu tally cords strung vertically across `+X` face w/ paktong rings, nephrite & bone tokens!
    for ci_t, zv_t in enumerate(np.linspace(-0.062, 0.062, 5)):
        add_swept_tube(m, [(0.009, -0.112, float(zv_t)), (0.009, 0.128, float(zv_t))], [(0.0032, 0.0032)] * 2, mat_slot=2, n_seg=8)
        for bi_k in range(3):
            yv_b = -0.065 + 0.062 * bi_k + 0.014 * ((ci_t + bi_k) % 2)
            slot_tok = [3, 1, 5, 2][(ci_t + bi_k) % 4]
            add_lathe_y(m, [(yv_b - 0.009, 0.004), (yv_b, 0.0105), (yv_b + 0.009, 0.004)], n_seg=12, mat_slot=slot_tok, offset=(0.010, 0.0, float(zv_t)))
    built["fb_catechu_knot_tally_frame"] = export_sculpted_prop_glb(
        "fb_catechu_knot_tally_frame", m,
        [
            {"color": "#263038", "metallic": 0.00, "roughness": 0.52, "relief": "watered_fluted"},
            MAT_WHALEBONE,
            MAT_CATECHU,
            MAT_PAKTONG,
            {"custom_band_fn": band_three_ring_emblem()},
            MAT_BYSSUS,
        ],
        {
            "label": "Drift-Slate & Whalebone Knotted Catechu, Paktong & Byssus Sea-Ledger Frame",
            "hand": "L", "kind": "tool", "grip": "flat", "upright": [1, 0, 0],
            "people": "cflit_qbon", "culture_label": "!Flīt-!Bōn (Fleet-Born)", "subset": "Dive, Acoustic & Tally Gear",
        },
    )

    # -------------------------------------------------------------------------------------------------------
    # 17. `fb_sounding_lead_and_reel` (`L`, `upright: [0, 1, 0]`, tallow-armed paktong sounding lead on horn reel)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    # Horn & whalebone H-frame hand-reel (`y = -0.11..+0.13`) w/ wound catechu fathom-line spool
    add_lathe_y(m, [(-0.115, 0.015), (0.125, 0.015)], n_seg=18, mat_slot=0)  # Central grip spindle
    for sy_rl in (-0.095, 0.105):
        m.add_box((0.0, sy_rl, 0.0), (0.014, 0.010, 0.092), mat_slot=0, bevel=0.003)
        for sz_h in (-0.082, 0.082):
            add_lathe_y(m, [(sy_rl - 0.022, 0.011), (sy_rl + 0.022, 0.011)], n_seg=12, mat_slot=1, offset=(0.0, 0.0, sz_h))
    # Wound catechu sounding-line barrel on upper/forward arms (`z = ±0.056`)
    for sz_sp in (-0.056, 0.056):
        add_lathe_y(m, [(-0.085, 0.024), (0.095, 0.024)], n_seg=18, mat_slot=2, offset=(0.0, 0.0, sz_sp), flute_amp=0.06, flute_freq=10)
    # Verlet suspended octagonal tallow-armed paktong sounding lead (`Tassel_0` line -> `Tassel_0_tip` lead)
    sl_1, sl_2 = gnat.NativePropMesh(), gnat.NativePropMesh()
    add_swept_tube(sl_1, [(0.0, 0.0, 0.0), (0.0, 0.0, 0.13)], [(0.004, 0.004)] * 2, mat_slot=2, n_seg=8)
    add_lathe_z(sl_2, [(0.0, 0.005), (0.018, 0.018), (0.095, 0.026), (0.112, 0.024), (0.115, 0.004)], n_seg=8, mat_slot=1)
    add_lathe_z(sl_2, [(0.108, 0.018), (0.118, 0.016), (0.121, 0.003)], n_seg=12, mat_slot=3)  # White tallow arming plug
    built["fb_sounding_lead_and_reel"] = export_sculpted_prop_glb(
        "fb_sounding_lead_and_reel", m,
        [MAT_WHALEBONE, MAT_PAKTONG, MAT_CATECHU, {"color": "#f0ece0", "metallic": 0.00, "roughness": 0.56}],
        {
            "label": "Tallow-Armed Octagonal Paktong Sounding Lead & Horn Fathom-Reel",
            "hand": "L", "kind": "tool", "grip": "fist", "upright": [0, 1, 0],
            "people": "cflit_qbon", "culture_label": "!Flīt-!Bōn (Fleet-Born)", "subset": "Dive, Acoustic & Tally Gear",
        },
        tassel_spec=((0.0, -0.095, 0.056), 0.13, 0.12, sl_1, sl_2),
    )

    # -------------------------------------------------------------------------------------------------------
    # 18. `fb_semaphore_signal_paddles` (`R`, `signal-flag-patchwork` storm-signaling deck bats)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.15, 0.005), (-0.12, 0.020), (-0.09, 0.015), (0.13, 0.016), (0.17, 0.022)], n_seg=18, mat_slot=0)
    add_helical_cord(m, -0.08, 0.09, 0.017, 0.017, 5.5, 0.0028, mat_slot=3, n_steps=20)
    # Primary upright storm-semaphore diamond/paddle (`y = 0.16..0.54`) + secondary lashed cross-paddle
    add_curved_panel_grid(m, hw=0.010, hh=0.19, z_front=0.006, camber_z=0.002, thick=0.012, mat_front=1, mat_back=1, nx=6, ny=10)
    # Shift paddle panel up to `y = 0.35` and widen across `Z`!
    m.P.pop(); m.N.pop(); m.UV.pop(); m.UV2.pop(); m.T.pop(); m.MAT_ID.pop()
    m._v_off = sum(len(p_a) for p_a in m.P)
    for ang_deg, cx_off in ((0.0, 0.0), (14.0, 0.018)):
        ca_p, sa_p = math.cos(math.radians(ang_deg)), math.sin(math.radians(ang_deg))
        for is_b, dx_s in ((False, 0.005), (True, -0.005)):
            gp = np.zeros((10, 10, 3), dtype=np.float32)
            uvp = np.zeros((10, 10, 2), dtype=np.float32)
            uv2p = np.zeros((10, 10, 2), dtype=np.float32)
            for iy, v01 in enumerate(np.linspace(0.0, 1.0, 10)):
                yv = 0.16 + 0.38 * v01
                hw_z = 0.135 * math.sin(math.pi * (0.08 + 0.84 * v01))
                for ix, u01 in enumerate(np.linspace(0.0, 1.0, 10)):
                    zv = (2.0 * u01 - 1.0) * hw_z
                    yr = 0.16 + (yv - 0.16) * ca_p - zv * sa_p
                    zr = (yv - 0.16) * sa_p + zv * ca_p
                    gp[iy, ix] = (cx_off + dx_s, yr, zr)
                    uvp[iy, ix] = (u01, 1.0 - v01)
                    uv2p[iy, ix] = (2.0 * u01 - 1.0, 2.0 * v01 - 1.0)
            m._append_grid(gp, uvp, 1, flip=is_b, uv2s=uv2p)
        m.add_box((cx_off, 0.16, 0.0), (0.012, 0.020, 0.042), mat_slot=2, bevel=0.003)
    built["fb_semaphore_signal_paddles"] = export_sculpted_prop_glb(
        "fb_semaphore_signal_paddles", m,
        [MAT_WHALEBONE, {"custom_band_fn": band_signal_semaphore()}, MAT_PAKTONG, MAT_CATECHU],
        {
            "label": "Signal-Flag-Patchwork & Paktong Storm-Watch Semaphore Deck Paddles",
            "hand": "R", "kind": "tool", "grip": "fist", "blade": [0.16, 0.54],
            "people": "cflit_qbon", "culture_label": "!Flīt-!Bōn (Fleet-Born)", "subset": "Dive, Acoustic & Tally Gear",
        },
    )

    # -------------------------------------------------------------------------------------------------------
    # 19. `sk_byssus_drop_spindle` (`R`, `upright: [0, 1, 0]`, golden `sea-byssus` & nephrite whorl drop spindle)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.165, 0.002), (-0.12, 0.0075), (0.0, 0.0085), (0.19, 0.0065), (0.215, 0.003)], n_seg=18, mat_slot=0)
    # Sawn green-nephrite whorl flywheel (`y = -0.078..-0.058`)
    add_lathe_y(m, [(-0.082, 0.010), (-0.075, 0.046), (-0.064, 0.046), (-0.056, 0.010)], n_seg=24, mat_slot=1)
    # Plump wound cone/cop of shimmering golden `sea-byssus` fibre (`y = 0.025..0.165`) + paktong top hook
    add_lathe_y(
        m,
        [(0.022, 0.009), (0.055, 0.036), (0.105, 0.038), (0.148, 0.022), (0.168, 0.008)],
        n_seg=24, mat_slot=2, flute_amp=0.05, flute_freq=12,
    )
    add_swept_tube(
        m,
        [(0.0, 0.212, 0.0), (0.0, 0.232, 0.010), (0.0, 0.242, -0.006), (0.0, 0.230, -0.012)],
        [(0.0035, 0.0035), (0.003, 0.003), (0.0025, 0.0025), (0.0015, 0.0015)],
        mat_slot=3, n_seg=10,
    )
    built["sk_byssus_drop_spindle"] = export_sculpted_prop_glb(
        "sk_byssus_drop_spindle", m,
        [MAT_KAURI, MAT_NEPHRITE, MAT_BYSSUS, MAT_PAKTONG],
        {
            "label": "Shore-Kin Golden Sea-Byssus & Sawn-Nephrite Whorl Drop Spindle",
            "hand": "R", "kind": "tool", "grip": "fist", "upright": [0, 1, 0],
            "people": "shore_kin", "culture_label": "Shore-Kin (Arch Half-Divers)", "subset": "Shore-Kin Timber & Careening Gear",
        },
    )

    # -------------------------------------------------------------------------------------------------------
    # 20. `sk_paktong_steelyard_scale` (`R`, `hang: [0, 0, 1]`, Shore-Kin Arch customs balance w/ nephrite weight)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_torus_link(m, (0.0, 0.0, 0.018), 0.030, 0.020, 0.0055, "yz", mat_slot=0)
    m.add_box((0.0, 0.0, 0.045), (0.012, 0.018, 0.018), mat_slot=0, bevel=0.003)
    # Horizontal graduated paktong weigh-beam along `Y` at `z = 0.052` (`y = -0.14..+0.28`)
    add_swept_tube(m, [(0.0, -0.145, 0.052), (0.0, 0.285, 0.052)], [(0.0075, 0.0095), (0.0055, 0.0070)], mat_slot=0, n_seg=12)
    # Sliding carved green-nephrite poise weight on `+Y` graduated arm (`y = +0.165`)
    add_torus_link(m, (0.0, 0.165, 0.068), 0.014, 0.014, 0.004, "yz", mat_slot=0)
    add_lathe_z(m, [(0.078, 0.006), (0.092, 0.026), (0.132, 0.030), (0.146, 0.006)], n_seg=18, mat_slot=1, offset=(0.0, 0.165, 0.0))
    # 3 braided catechu suspension cords on `-Y` load arm (`y = -0.115`) -> dished bronze/paktong assay pan at `z = +0.215`
    for ang_s in (0.0, 2.094, 4.188):
        px_p = math.cos(ang_s) * 0.058
        py_p = -0.115 + math.sin(ang_s) * 0.058
        add_swept_tube(m, [(0.0, -0.115, 0.058), (px_p, py_p, 0.212)], [(0.0026, 0.0026)] * 2, mat_slot=3, n_seg=6)
    add_lathe_z(m, [(0.206, 0.064), (0.222, 0.052), (0.226, 0.005)], n_seg=22, mat_slot=2, offset=(0.0, -0.115, 0.0))
    built["sk_paktong_steelyard_scale"] = export_sculpted_prop_glb(
        "sk_paktong_steelyard_scale", m,
        [MAT_PAKTONG, MAT_NEPHRITE, MAT_BRONZE, MAT_CATECHU],
        {
            "label": "Shore-Kin Rība Paktong-Tally Customs Steelyard Scale & Nephrite Poise",
            "hand": "R", "kind": "tool", "grip": "fist",
            "hang": [0, 0, 1], "hang_clear": [0.095, 0.165, 0.23],
            "people": "shore_kin", "culture_label": "Shore-Kin (Arch Half-Divers)", "subset": "Shore-Kin Timber & Careening Gear",
        },
    )

    # -------------------------------------------------------------------------------------------------------
    # 21. `fb_kelp_bladder_freshwater_flask` (`drink`, `R`, `upright: [0, 1, 0]`, bull-kelp flask w/ paktong spout)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    kx = 0.024
    flask_prof = [
        (-0.092, 0.005), (-0.084, 0.038), (-0.042, 0.062), (0.015, 0.058),
        (0.065, 0.032), (0.098, 0.018), (0.136, 0.020), (0.138, 0.015),
        (0.092, 0.013), (0.045, 0.004),
    ]
    add_lathe_y(m, flask_prof, n_seg=28, mat_slot=0, offset=(kx, 0.0, 0.0), scale_xz=(0.86, 1.06), flute_amp=0.04, flute_freq=6)
    add_lathe_y(m, [(0.092, 0.019), (0.138, 0.021), (0.139, 0.016)], n_seg=24, mat_slot=1, offset=(kx, 0.0, 0.0))  # Paktong spout
    add_helical_cord(m, -0.068, 0.052, 0.052, 0.062, 3.5, 0.0034, mat_slot=2, n_steps=26, offset=(kx, 0.0, 0.0))
    # Chained nephrite stopper hanging beside neck
    add_lathe_y(m, [(0.062, 0.004), (0.075, 0.014), (0.092, 0.012), (0.096, 0.004)], n_seg=14, mat_slot=3, offset=(kx, 0.0, 0.042))
    sip_kelp = []
    for sk_i, (snm, sy_l, sr_l) in enumerate((("Sip_0", 0.130, 0.014), ("Sip_1", 0.112, 0.0135), ("Sip_2", 0.095, 0.013))):
        sm = gnat.NativePropMesh()
        add_lathe_y(sm, [(-0.003, 0.002), (0.0, sr_l), (0.003, 0.002)], n_seg=18, mat_slot=4)
        sip_kelp.append((snm, sm, (kx, sy_l, 0.0), {"stage": sk_i, "edible": "drink"}))
    built["fb_kelp_bladder_freshwater_flask"] = export_sculpted_prop_glb(
        "fb_kelp_bladder_freshwater_flask", m,
        [
            {"color": "#3d4a26", "metallic": 0.00, "roughness": 0.28, "library": "cloth.kelp.oilskin"},
            MAT_PAKTONG,
            MAT_CATECHU,
            MAT_NEPHRITE,
            {"color": "#9cd8e8", "metallic": 0.04, "roughness": 0.07, "relief": ""},
        ],
        {
            "label": "Bull-Kelp Monsoon Rainwater Flask w/ Paktong Spout & Nephrite Stopper",
            "hand": "R", "kind": "cup", "grip": "fist",
            "upright": [0, 1, 0], "point": [0.040, 0.138, -0.013],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "people": "cflit_qbon", "culture_label": "!Flīt-!Bōn (Fleet-Born)", "subset": "Pelagic Edibles & Rations",
        },
        stage_nodes=sip_kelp,
        marker_nodes=[("Sip_Pos", (0.040, 0.138, -0.013), {"socket": "Sip_Pos"}), ("Sip_Rim", (0.040, 0.138, -0.013), {"socket": "Sip_Rim"})],
    )

    # -------------------------------------------------------------------------------------------------------
    # 22. `fb_nacre_shell_lime_broth_cup` (`drink`, `R`, `upright: [0, 1, 0]`, turbo-shell scurvygrass broth cup)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    cx_n = 0.024
    shell_prof = [
        (-0.050, 0.004), (-0.046, 0.028), (-0.032, 0.032), (-0.008, 0.048),
        (0.032, 0.058), (0.065, 0.062), (0.068, 0.056), (0.024, 0.048),
        (-0.015, 0.030), (-0.026, 0.004),
    ]
    add_lathe_y(m, shell_prof, n_seg=30, mat_slot=0, offset=(cx_n, 0.0, 0.0), scale_xz=(0.92, 1.08), flute_amp=0.045, flute_freq=9)
    add_lathe_y(m, [(0.061, 0.061), (0.068, 0.063), (0.069, 0.057)], n_seg=30, mat_slot=1, offset=(cx_n, 0.0, 0.0))  # Paktong lip rim
    add_lathe_y(m, [(-0.046, 0.030), (-0.034, 0.034)], n_seg=24, mat_slot=2, offset=(cx_n, 0.0, 0.0))  # Coir base ring
    sip_broth = []
    for sk_i, (snm, sy_l, sr_l) in enumerate((("Sip_0", 0.056, 0.053), ("Sip_1", 0.036, 0.048), ("Sip_2", 0.014, 0.038))):
        sm = gnat.NativePropMesh()
        add_lathe_y(sm, [(-0.003, 0.002), (0.0, sr_l), (0.004, 0.002)], n_seg=24, mat_slot=3)
        sip_broth.append((snm, sm, (cx_n, sy_l, 0.0), {"stage": sk_i, "edible": "drink"}))
    built["fb_nacre_shell_lime_broth_cup"] = export_sculpted_prop_glb(
        "fb_nacre_shell_lime_broth_cup", m,
        [
            MAT_NACRE,
            MAT_PAKTONG,
            MAT_PANDAN,
            {"color": "#b89a38", "metallic": 0.02, "roughness": 0.12, "relief": "quilted_kazaghand"},
        ],
        {
            "label": "Polished Turbo-Nacre Cup of Hot Scurvygrass, Shell-Lime & Urchin Broth",
            "hand": "R", "kind": "cup", "grip": "wide",
            "upright": [0, 1, 0], "point": [0.073, 0.068, -0.039],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "people": "cflit_qbon", "culture_label": "!Flīt-!Bōn (Fleet-Born)", "subset": "Pelagic Edibles & Rations",
        },
        stage_nodes=sip_broth,
        marker_nodes=[("Sip_Pos", (0.073, 0.068, -0.039), {"socket": "Sip_Pos"}), ("Sip_Rim", (0.073, 0.068, -0.039), {"socket": "Sip_Rim"})],
    )

    # -------------------------------------------------------------------------------------------------------
    # 23. `fb_smoked_pelagic_roe_skewer` (`food`, `R`, catechu-smoked bonito & golden roe on whalebone pin)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.105, 0.004), (-0.090, 0.015), (0.040, 0.013), (0.048, 0.018), (0.238, 0.002)], n_seg=16, mat_slot=0)
    add_torus_link(m, (0.0, -0.108, 0.0), 0.014, 0.014, 0.0035, "yz", mat_slot=1)
    roe_bites = []
    for bi, (bnm, yc) in enumerate((("Bite_0", 0.205), ("Bite_1", 0.142), ("Bite_2", 0.080))):
        bm = gnat.NativePropMesh()
        # Smoked mahogany bonito steak + plump golden pelagic roe sac
        add_lathe_y(bm, [(yc - 0.022, 0.006), (yc - 0.012, 0.032), (yc + 0.006, 0.030), (yc + 0.015, 0.006)], n_seg=20, mat_slot=2, scale_xz=(0.74, 1.12))
        add_lathe_y(bm, [(yc + 0.010, 0.005), (yc + 0.020, 0.022), (yc + 0.031, 0.004)], n_seg=18, mat_slot=3, scale_xz=(0.86, 1.05), flute_amp=0.07, flute_freq=9)
        roe_bites.append((bnm, bm, (0.0, 0.0, 0.0), {"stage": bi, "edible": "food"}))
    built["fb_smoked_pelagic_roe_skewer"] = export_sculpted_prop_glb(
        "fb_smoked_pelagic_roe_skewer", m,
        [
            MAT_WHALEBONE,
            MAT_PAKTONG,
            {"color": "#7a3120", "metallic": 0.00, "roughness": 0.36, "relief": "watered_fluted"},
            {"color": "#e29828", "metallic": 0.00, "roughness": 0.28, "relief": "quilted_kazaghand"},
        ],
        {
            "label": "Catechu-Smoked Pelagic Bonito & Golden Roe Whalebone Skewer",
            "hand": "R", "kind": "food", "grip": "fist", "point": [0.022, 0.210, 0.0],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "cflit_qbon", "culture_label": "!Flīt-!Bōn (Fleet-Born)", "subset": "Pelagic Edibles & Rations",
        },
        stage_nodes=roe_bites,
        marker_nodes=[("Bite_Pos", (0.022, 0.210, 0.0), {"socket": "Bite_Pos"}), ("Bite_Tip", (0.022, 0.210, 0.0), {"socket": "Bite_Tip"})],
    )

    # -------------------------------------------------------------------------------------------------------
    # 24. `fb_cured_blubber_kelp_roll` (`food`, `R`, deep-dive cured marine blubber & `landkelp` wrap)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.085, 0.005), (-0.075, 0.025), (0.034, 0.029), (0.040, 0.025), (-0.020, 0.004)], n_seg=22, mat_slot=0, flute_amp=0.05, flute_freq=7)
    add_helical_cord(m, -0.055, 0.026, 0.028, 0.028, 4.0, 0.0032, mat_slot=1, n_steps=20)
    blub_bites = []
    for bi, (bnm, y_top) in enumerate((("Bite_0", 0.168), ("Bite_1", 0.118), ("Bite_2", 0.072))):
        bm = gnat.NativePropMesh()
        add_lathe_y(bm, [(0.026, 0.027), (y_top - 0.010, 0.028), (y_top, 0.025), (y_top + 0.003, 0.005)], n_seg=22, mat_slot=2, flute_amp=0.06, flute_freq=8)
        add_lathe_y(bm, [(y_top - 0.002, 0.003), (y_top + 0.005, 0.019), (y_top + 0.009, 0.002)], n_seg=18, mat_slot=3)
        blub_bites.append((bnm, bm, (0.0, 0.0, 0.0), {"stage": bi, "edible": "food"}))
    built["fb_cured_blubber_kelp_roll"] = export_sculpted_prop_glb(
        "fb_cured_blubber_kelp_roll", m,
        [
            MAT_PANDAN,
            MAT_CATECHU,
            {"color": "#233c2a", "metallic": 0.00, "roughness": 0.34, "library": "bark.kelp.stipe"},
            {"color": "#ebd4ce", "metallic": 0.00, "roughness": 0.30, "relief": "watered_fluted"},
        ],
        {
            "label": "High-Calorie Cured Marine Blubber & Landkelp Free-Diver Roll",
            "hand": "R", "kind": "food", "grip": "fist", "point": [0.027, 0.165, 0.0],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "cflit_qbon", "culture_label": "!Flīt-!Bōn (Fleet-Born)", "subset": "Pelagic Edibles & Rations",
        },
        stage_nodes=blub_bites,
        marker_nodes=[("Bite_Pos", (0.027, 0.165, 0.0), {"socket": "Bite_Pos"}), ("Bite_Tip", (0.027, 0.165, 0.0), {"socket": "Bite_Tip"})],
    )

    # -------------------------------------------------------------------------------------------------------
    # 25. `sk_salted_sill_mullet_cake` (`food`, `R`, solar-pan salted mullet & Rian rice-cake on pandan leaf)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    # Folded green pandan-leaf holder boat (`y = -0.075..+0.042`) tied with coir twine
    add_lathe_y(m, [(-0.075, 0.005), (-0.065, 0.022), (-0.015, 0.036), (0.040, 0.044), (0.044, 0.038), (-0.010, 0.005)], n_seg=20, mat_slot=0, scale_xz=(0.76, 1.18))
    add_helical_cord(m, -0.055, 0.012, 0.024, 0.034, 3.0, 0.003, mat_slot=1, n_steps=18)
    mullet_bites = []
    for bi, (bnm, y_top) in enumerate((("Bite_0", 0.144), ("Bite_1", 0.104), ("Bite_2", 0.068))):
        bm = gnat.NativePropMesh()
        add_lathe_y(bm, [(0.024, 0.028), (y_top - 0.012, 0.032), (y_top, 0.026), (y_top + 0.006, 0.004)], n_seg=20, mat_slot=2, scale_xz=(0.72, 1.12))
        add_lathe_y(bm, [(0.032, 0.018), (y_top - 0.008, 0.020), (y_top + 0.004, 0.012), (y_top + 0.008, 0.003)], n_seg=16, mat_slot=3, offset=(0.012, 0.0, 0.0), scale_xz=(0.55, 1.15))
        mullet_bites.append((bnm, bm, (0.0, 0.0, 0.0), {"stage": bi, "edible": "food"}))
    built["sk_salted_sill_mullet_cake"] = export_sculpted_prop_glb(
        "sk_salted_sill_mullet_cake", m,
        [
            {"color": "#3d6a34", "metallic": 0.00, "roughness": 0.48, "library": "straw.plaited"},
            MAT_PANDAN,
            {"color": "#f0ece0", "metallic": 0.00, "roughness": 0.66, "relief": "quilted_kazaghand"},
            {"color": "#a87058", "metallic": 0.08, "roughness": 0.28, "relief": "salamander_scute"},
        ],
        {
            "label": "Sill-Pans Solar-Salted Mullet & Pressed Rian Rice-Cake on Pandan Leaf",
            "hand": "R", "kind": "food", "grip": "fist", "point": [0.022, 0.140, 0.0],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "shore_kin", "culture_label": "Shore-Kin (Arch Half-Divers)", "subset": "Pelagic Edibles & Rations",
        },
        stage_nodes=mullet_bites,
        marker_nodes=[("Bite_Pos", (0.022, 0.140, 0.0), {"socket": "Bite_Pos"}), ("Bite_Tip", (0.022, 0.140, 0.0), {"socket": "Bite_Tip"})],
    )

    # -------------------------------------------------------------------------------------------------------
    # 26. `sk_fermented_palm_brine_gourd` (`drink`, `R`, `upright: [0, 1, 0]`, Arch coastal palm-toddy gourd)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    gx_p = 0.026
    gourd_prof = [
        (-0.095, 0.005), (-0.088, 0.044), (-0.045, 0.058), (-0.005, 0.030),
        (0.032, 0.044), (0.085, 0.036), (0.124, 0.024), (0.128, 0.020),
        (0.080, 0.018), (0.040, 0.005),
    ]
    add_lathe_y(m, gourd_prof, n_seg=28, mat_slot=0, offset=(gx_p, 0.0, 0.0), flute_amp=0.03, flute_freq=8)
    add_lathe_y(m, [(-0.014, 0.033), (0.004, 0.033)], n_seg=24, mat_slot=1, offset=(gx_p, 0.0, 0.0))  # Creole waist cord
    add_lathe_y(m, [(0.116, 0.025), (0.128, 0.025)], n_seg=24, mat_slot=2, offset=(gx_p, 0.0, 0.0))  # Paktong rim collar
    sip_gourd = []
    for sk_i, (snm, sy_l, sr_l) in enumerate((("Sip_0", 0.120, 0.018), ("Sip_1", 0.098, 0.0175), ("Sip_2", 0.078, 0.016))):
        sm = gnat.NativePropMesh()
        add_lathe_y(sm, [(-0.003, 0.002), (0.0, sr_l), (0.004, 0.002)], n_seg=18, mat_slot=3)
        sip_gourd.append((snm, sm, (gx_p, sy_l, 0.0), {"stage": sk_i, "edible": "drink"}))
    built["sk_fermented_palm_brine_gourd"] = export_sculpted_prop_glb(
        "sk_fermented_palm_brine_gourd", m,
        [
            {"color": "#c48836", "metallic": 0.00, "roughness": 0.34, "relief": "watered_fluted"},
            MAT_SEVE_BLEUE,
            MAT_PAKTONG,
            {"color": "#ece2c4", "metallic": 0.00, "roughness": 0.22, "relief": "quilted_kazaghand"},
        ],
        {
            "label": "Shore-Kin Creole-Corded Fermented Palm-Brine Toddy Gourd",
            "hand": "R", "kind": "cup", "grip": "fist",
            "upright": [0, 1, 0], "point": [0.045, 0.128, -0.015],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "people": "shore_kin", "culture_label": "Shore-Kin (Arch Half-Divers)", "subset": "Pelagic Edibles & Rations",
        },
        stage_nodes=sip_gourd,
        marker_nodes=[("Sip_Pos", (0.045, 0.128, -0.015), {"socket": "Sip_Pos"}), ("Sip_Rim", (0.045, 0.128, -0.015), {"socket": "Sip_Rim"})],
    )

    return built


def _audit_all_26_props(built: Dict[str, Dict[str, Any]]) -> None:
    assert list(built.keys()) == EXPECTED_ALL_26, f"Prop key mismatch: {set(built) ^ set(EXPECTED_ALL_26)}"
    for pid in EXPECTED_ALL_26:
        glb_p = OUT_PROPS_DIR / f"{pid}.glb"
        assert glb_p.is_file(), f"Missing {glb_p}"
        assert_glb_100pct_pbr(glb_p)
        j, _ = glbio.read_glb(glb_p.read_bytes())
        node_names = {nd.get("name", "") for nd in j.get("nodes", [])}
        rec = built[pid]

        if rec.get("kind") == "shield":
            assert rec.get("hand") == "L" and rec.get("low_turn") == 90, f"{pid} bad shield meta: {rec}"
        if rec.get("kind") == "bow":
            assert "string" in rec and "arrow" in rec and rec.get("arrow_arm") == 1.65, f"{pid} bad bow meta: {rec}"
        if pid == "fb_frost_coral_cage_lantern":
            mat0 = j["materials"][0]
            assert "emissiveTexture" in mat0 and "emissiveFactor" in mat0, "fb_frost_coral_cage_lantern missing emissiveTexture!"
        if pid in EXPECTED_6_EDIBLES:
            ed = rec.get("edible", {})
            stages = ed.get("stages", [])
            assert len(stages) == 3, f"{pid} missing 3 edible stages"
            for st in stages:
                assert st in node_names, f"{pid} missing stage node {st}"
            assert ("Sip_Pos" in node_names and "Sip_Rim" in node_names) or ("Bite_Pos" in node_names and "Bite_Tip" in node_names)


def main() -> None:
    t0 = time.perf_counter()
    built = build_all_26_fleetborn_props()
    _audit_all_26_props(built)
    props_list = [built[pid] for pid in EXPECTED_ALL_26]
    elapsed = time.perf_counter() - t0
    gnat.write_culture_manifest(
        culture_id="cflit_qbon",
        people_entry=None,
        male_items=[],
        female_items=[],
        props_list=props_list,
        elapsed_sec=elapsed,
        manifest_stem="cflit_qbon_props",
    )


if __name__ == "__main__":
    main()
