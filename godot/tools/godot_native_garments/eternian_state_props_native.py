#!/usr/bin/env python3
"""Godot-Native 1K PBR Eternal State, Hayrant, Valley/Wheel/Yusar, Farport & Battered Isle Props Builder
(`godot/tools/godot_native_garments/eternian_state_props_native.py`).

Builds & upgrades ALL 52 1K PBR character props (`21` existing quality-pass upgrades + `31` net-new
doctrinal Deco-Gothic/Qing-Song arms, progressive `Sip_*`/`Bite_*` edibles, and bureaucratic/exile/visitor tools):
  - Preserves 100% of existing metadata from `godot/data/characters/props.json` & `godot_native_props.json`
    (`id`, `hand`, `slot`, `kind`, `grip`, `support`, `blade`, `stock`, `low_turn`, `sheath`, `for_weapon`,
    `arrow`, `arrow_arm`, `string`, `length`, `owner`, `aim`, `shield_rot`).
  - True 1K PBR on every `.glb`: `1024x1024` JPEG Q95 sRGB Albedo + `1024x1024` JPEG Q95 OpenGL Tangent Normal
    + `512x512` 4:4:4 JPEG Q95 ORM (`R=AO, G=Roughness, B=Metallic`), Lengyel `TANGENT` (`VEC4`), and signed
    `TEXCOORD_1` (`UV2`) edge-bevel coordinates (`0` bare `COLOR_0` surfaces, `100%` `assert_glb_100pct_pbr` pass).
  - Enforces Hard Doctrinal & Aesthetic Laws:
    * STRICT `0%` RED BAN on all Eternian, Lux, Farside, Farport & Hayrant Arms/Shields/Props:
      State Black (`#141416`), Lux celadon (`#7da88b`), deep teal (`#1a4d54`), bronze-orange (`#d87a38`),
      24k gold (`#dfb038`), brushed silver/steel, white porcelain, & `#6ff2ff` cyan Calling accents ONLY!
    * `100%` CLOSED HORIZONTAL EYES & `0%` SUN-RAYS on every Eternian & Hayrant ancestor face/medallion
      (`draw_closed_eye_medallion_pil` — NEVER open pupils, NEVER sun-rays!).
    * Battered Isle (`battered_*`) Anti-Sanctum Inversion: rustproof cupronickel / nickel-steel (`#b8c2c8`),
      washed indigo cord (`#283e66`), open-eyed figurehead carvings, and forbidden Latin block-press letters
      openly printed on `battered_uncensored_broadsheet` (`0` closed-eye masks, `0` Heirs' gold!).
    * Farport Overseas Visitors: alien pelagic nacre-shell iridescence, sea-ivory & kelp-lacquer w/ Farside
      *Mã-wè* click marks (`farport_visitor_nacre_click_cylinder`).

Strict File Ownership:
  - Writes ONLY `godot/tools/godot_native_garments/out/eternian_state_props_manifest.json`
    and `godot/data/characters/pieces/props/*.glb` for owned props.
  - Does NOT touch `merge_native_overlay.py`, `core/charactermodels/*`, or `comments.json`.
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
from PIL import Image, ImageDraw, ImageFilter

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
TOOLS_DIR = GODOT_DIR / "tools"
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
CORE_PROPS_DIR = REPO_ROOT / "core" / "charactermodels" / "pieces" / "props"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"
OUT_PROPS_DIR = GODOT_CHAR_DIR / "pieces" / "props"

for _p in (str(HERE), str(TOOLS_DIR), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
import glbio  # noqa: E402
from _eternian_script_svg import draw_closed_eye_medallion_pil, draw_eternian_board_pil  # noqa: E402
from _trailside_pbr import assert_glb_100pct_pbr  # noqa: E402
from _vothic_script_svg import draw_shumari_line_pil  # noqa: E402


EXPECTED_21_EXISTING: List[str] = [
    "msh_hayrant_insulator_staff",
    "msh_hayrant_makiri_sword",
    "msh_hayrant_cyber_tate",
    "msh_hayrant_kep_saltpeter_musket",
    "msh_hayrant_larch_bow",
    "msh_hayrant_yeti_boar_spear",
    "msh_yusar_shumar_notched_blade",
    "msh_yusar_carcosa_halberd",
    "msh_yusar_pallid_aegis",
    "msh_yusar_voltaic_ley_rifle",
    "msh_yusar_surgical_bone_saw_whip",
    "msh_lich_voltaic_phylactery_crozier",
    "msh_ancient_pneumatic_harpoon_rifle",
    "msh_mutant_biogel_cleaver",
    "msh_mutant_biogel_spine_lobber",
    "msh_mutant_rc6_starlight_censer_staff",
    "msh_eternian_sanctum_tanegashima",
    "msh_eternian_porcelain_monk_spade",
    "msh_eternian_naginata",
    "msh_eternian_yari",
    "cut_circle_lichen_scraper",
]

EXPECTED_17_ARMS: List[str] = [
    "etn_calling_tuning_stave",
    "etn_withdrawn_screen_stave",
    "etn_sanctum_jian",
    "etn_sanctum_jian_sheath",
    "etn_stepped_pier_halberd",
    "etn_alabaster_tracery_pavise",
    "etn_censor_iron_mace",
    "etn_clock_escapement_rod",
    "etn_canal_peidao",
    "etn_canal_peidao_sheath",
    "etn_closed_eye_hex_shield",
    "etn_porcelain_oculus_buckler",
    "etn_valley_null_lance",
    "etn_quarantine_lead_mantlet",
    "etn_song_repeating_crossbow",
    "etn_farside_octopus_gaff",
    "etn_farport_seal_pike",
]

EXPECTED_6_EDIBLES: List[str] = [
    "etn_celadon_tea_cup",
    "etn_tone_champagne_flute",
    "etn_steamed_rice_bun",
    "farside_dried_wineweed_kelp_roll",
    "hayrant_millet_garlic_skewer",
    "hayrant_buckwheat_beer_kaen_mug",
]

EXPECTED_8_TOOLS: List[str] = [
    "etn_pneumatic_brass_capsule",
    "etn_mulberry_register_and_brush",
    "lux_pyrometric_glaze_tongs",
    "hayrant_shaved_willow_inau",
    "battered_cupronickel_cutlass",
    "battered_dike_grapple_hook",
    "battered_uncensored_broadsheet",
    "farport_visitor_nacre_click_cylinder",
]

EXPECTED_ALL_52: List[str] = (
    EXPECTED_21_EXISTING + EXPECTED_17_ARMS + EXPECTED_6_EDIBLES + EXPECTED_8_TOOLS
)

ZERO_RED_PROP_IDS = {
    pid for pid in EXPECTED_ALL_52
    if pid.startswith(("msh_hayrant_", "msh_eternian_", "etn_", "lux_", "hayrant_", "farside_", "farport_"))
}

BATTERED_ISLE_PROP_IDS = {
    pid for pid in EXPECTED_ALL_52 if pid.startswith("battered_")
}


def _lin(hx: str) -> np.ndarray:
    return np.asarray(gnat.srgb_hex_to_lin(hx), dtype=np.float32)


def _hex_u8(hx: str) -> Tuple[int, int, int]:
    s = hx.lstrip("#")
    return (int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16))


def _load_existing_prop_records() -> Dict[str, Dict[str, Any]]:
    out: Dict[str, Dict[str, Any]] = {}
    for fn in ("props.json", "godot_native_props.json"):
        p = GODOT_CHAR_DIR / fn
        if p.is_file():
            data = json.loads(p.read_text(encoding="utf-8"))
            for entry in data.get("props", []):
                if isinstance(entry, dict) and "id" in entry:
                    pid = str(entry["id"])
                    if pid not in out:
                        out[pid] = copy.deepcopy(entry)
                    else:
                        merged = copy.deepcopy(out[pid])
                        merged.update(copy.deepcopy(entry))
                        out[pid] = merged
    return out


def _sanitize_zero_red_lin(alb_lin: np.ndarray) -> np.ndarray:
    """Guarantees 0% crimson/vermilion/red texels on Eternian & Hayrant arms/shields/props:
    any pixel whose sRGB R exceeds 1.48x G and 1.48x B (with R > 0.22) is remapped cleanly to
    bronze-orange / 24k gold (`G >= 0.72 * R`) so JPEG Q95 compression also has 0.00% red."""
    srgb = np.power(np.clip(alb_lin, 0.0, 1.0), 1.0 / 2.2)
    r, g, b = srgb[..., 0], srgb[..., 1], srgb[..., 2]
    bad = (r > 0.20) & (r > g * 1.42) & (r > b * 1.42)
    if np.any(bad):
        new_g = np.maximum(g, r * 0.74)
        new_b = np.maximum(b, r * 0.28)
        srgb = np.stack([r * 0.94, np.where(bad, new_g, g), np.where(bad, new_b, b)], axis=-1)
        return np.power(np.clip(srgb, 0.0, 1.0), 2.2).astype(np.float32)
    return alb_lin


# ===========================================================================================================
# 1. SCULPTED 3D GEOMETRY PRIMITIVES (`NativePropMesh` + Fullers, Helical Cord, Deco Shields, Tassels)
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


def add_ribbon_banner_z(
    mesh: gnat.NativePropMesh,
    z0: float,
    z1: float,
    half_widths: Sequence[float],
    thick: float = 0.0045,
    mat_slot: int = 0,
    wave_x: float = 0.005,
) -> None:
    Rn = len(half_widths)
    Cn = 7
    grid = np.zeros((Rn, Cn, 3), dtype=np.float32)
    uvs = np.zeros((Rn, Cn, 2), dtype=np.float32)
    uv2s = np.zeros((Rn, Cn, 2), dtype=np.float32)
    for i in range(Rn):
        t = i / float(max(Rn - 1, 1))
        zv = z0 + (z1 - z0) * t
        hw = float(half_widths[i])
        wx = wave_x * math.sin(t * math.pi * 1.5)
        ht = 0.5 * thick
        ring = [
            (wx - ht, -hw, zv),
            (wx + ht, -0.5 * hw, zv),
            (wx + ht, 0.5 * hw, zv),
            (wx - ht, hw, zv),
            (wx - ht, 0.5 * hw, zv),
            (wx - ht, -0.5 * hw, zv),
            (wx - ht, -hw, zv),
        ]
        for j in range(Cn):
            grid[i, j] = ring[j]
            uvs[i, j] = (j / 6.0, t)
            uv2s[i, j] = (2.0 * (j / 6.0) - 1.0, 2.0 * t - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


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
        return z_front + camber_z * (1.0 - u_n * u_n) * (1.0 - 0.18 * v_n * v_n)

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


def add_sculpted_closed_eye_boss(
    mesh: gnat.NativePropMesh,
    cx: float,
    cy: float,
    cz: float,
    rad: float,
    mat_rim: int,
    mat_face: int,
    mat_slit: int,
    axis: str = "z",
) -> None:
    """Sculpted 3D octagonal *Sutar-Pira* ancestor medallion with horizontal CLOSED eyelid slits (`0%` sun-rays!)."""
    if axis == "z":
        add_lathe_z(mesh, [(0.0, rad * 1.04), (0.009, rad * 0.96), (0.013, rad * 0.80)], n_seg=8, mat_slot=mat_rim, offset=(cx, cy, cz))
        add_lathe_z(mesh, [(0.010, rad * 0.78), (0.017, rad * 0.62), (0.020, 0.004)], n_seg=16, mat_slot=mat_face, offset=(cx, cy, cz))
        for sx in (-1.0, 1.0):
            mesh.add_box((cx + sx * rad * 0.32, cy + rad * 0.08, cz + 0.020), (rad * 0.19, rad * 0.032, 0.003), mat_slot=mat_slit, bevel=0.001)
        mesh.add_box((cx, cy - rad * 0.24, cz + 0.019), (rad * 0.18, rad * 0.025, 0.003), mat_slot=mat_slit, bevel=0.001)
    else:
        # On +X/-X faces of maces/staves
        for sgn_x in (-1.0, 1.0):
            mesh.add_box((cx + sgn_x * 0.004, cy, cz), (0.006, rad * 0.82, rad * 0.82), mat_slot=mat_rim, bevel=0.003)
            mesh.add_box((cx + sgn_x * 0.009, cy, cz), (0.004, rad * 0.64, rad * 0.64), mat_slot=mat_face, bevel=0.002)
            for sz in (-1.0, 1.0):
                mesh.add_box((cx + sgn_x * 0.013, cy + rad * 0.08, cz + sz * rad * 0.26), (0.0025, rad * 0.032, rad * 0.16), mat_slot=mat_slit, bevel=0.001)


def _make_verlet_pennant(l1: float, l2: float, slot_a: int, slot_b: int, hw: float = 0.032) -> Tuple[gnat.NativePropMesh, gnat.NativePropMesh]:
    t1 = gnat.NativePropMesh()
    add_ribbon_banner_z(t1, 0.0, l1, [0.35 * hw, 0.85 * hw, hw, 0.94 * hw, 0.88 * hw], thick=0.0045, mat_slot=slot_a, wave_x=0.006)
    t2 = gnat.NativePropMesh()
    add_ribbon_banner_z(t2, 0.0, l2, [0.88 * hw, 0.92 * hw, 0.72 * hw, 0.45 * hw, 0.12 * hw], thick=0.0040, mat_slot=slot_b, wave_x=-0.008)
    add_lathe_z(t2, [(-0.008, 0.003), (0.0, 0.011), (0.008, 0.003)], n_seg=14, mat_slot=slot_a)
    return t1, t2


# ===========================================================================================================
# 2. CUSTOM 1K PBR BAND SYNTHESIZERS (Eternian 0%-Red, Closed-Eye Medallions, Hayrant, Battered Latin, Nacre)
# ===========================================================================================================

_LATIN_GLYPHS_5X7: Dict[str, List[str]] = {
    "A": ["01110", "10001", "10001", "11111", "10001", "10001", "10001"],
    "B": ["11110", "10001", "10001", "11110", "10001", "10001", "11110"],
    "C": ["01111", "10000", "10000", "10000", "10000", "10000", "01111"],
    "D": ["11110", "10001", "10001", "10001", "10001", "10001", "11110"],
    "E": ["11111", "10000", "10000", "11110", "10000", "10000", "11111"],
    "F": ["11111", "10000", "10000", "11110", "10000", "10000", "10000"],
    "G": ["01111", "10000", "10000", "10111", "10001", "10001", "01111"],
    "H": ["10001", "10001", "10001", "11111", "10001", "10001", "10001"],
    "I": ["11111", "00100", "00100", "00100", "00100", "00100", "11111"],
    "K": ["10001", "10010", "10100", "11000", "10100", "10010", "10001"],
    "L": ["10000", "10000", "10000", "10000", "10000", "10000", "11111"],
    "M": ["10001", "11011", "10101", "10001", "10001", "10001", "10001"],
    "N": ["10001", "11001", "10101", "10011", "10001", "10001", "10001"],
    "O": ["01110", "10001", "10001", "10001", "10001", "10001", "01110"],
    "P": ["11110", "10001", "10001", "11110", "10000", "10000", "10000"],
    "R": ["11110", "10001", "10001", "11110", "10100", "10010", "10001"],
    "S": ["01111", "10000", "10000", "01110", "00001", "00001", "11110"],
    "T": ["11111", "00100", "00100", "00100", "00100", "00100", "00100"],
    "U": ["10001", "10001", "10001", "10001", "10001", "10001", "01110"],
    "V": ["10001", "10001", "10001", "10001", "10001", "01010", "00100"],
    "W": ["10001", "10001", "10001", "10001", "10101", "11011", "10001"],
    "Y": ["10001", "10001", "01010", "00100", "00100", "00100", "00100"],
    "-": ["00000", "00000", "00000", "11111", "00000", "00000", "00000"],
}


def draw_latin_block_press_pil(
    dc: ImageDraw.ImageDraw,
    dh: Optional[ImageDraw.ImageDraw],
    text: str,
    box: Tuple[float, float, float, float],
    ink_rgb: Tuple[int, int, int],
    h_val: int = 88,
) -> None:
    """Woodblock rebel printing-press Latin capitals for Battered Isle (`battered_uncensored_broadsheet`)."""
    chars = [c for c in text.upper() if c in _LATIN_GLYPHS_5X7 or c == " "]
    if not chars:
        return
    x0, y0, x1, y1 = box
    n = len(chars)
    cols_tot = n * 6 - 1
    pw = (x1 - x0) / max(cols_tot, 1)
    ph = (y1 - y0) / 7.0
    step = min(pw, ph)
    ox = x0 + 0.5 * ((x1 - x0) - cols_tot * step)
    oy = y0 + 0.5 * ((y1 - y0) - 7.0 * step)
    for ci, ch in enumerate(chars):
        if ch == " ":
            continue
        pat = _LATIN_GLYPHS_5X7[ch]
        bx = ox + ci * 6.0 * step
        for ry, row in enumerate(pat):
            for rx, bit in enumerate(row):
                if bit == "1":
                    r_box = [bx + rx * step, oy + ry * step, bx + (rx + 0.96) * step, oy + (ry + 0.96) * step]
                    dc.rectangle(r_box, fill=ink_rgb)
                    if dh is not None:
                        dh.rectangle(r_box, fill=h_val)


def draw_open_eye_figurehead_pil(
    dc: ImageDraw.ImageDraw,
    dh: Optional[ImageDraw.ImageDraw],
    cx: float,
    cy: float,
    rad: float,
    line_rgb: Tuple[int, int, int] = (24, 38, 64),
    fill_rgb: Tuple[int, int, int] = (224, 228, 232),
) -> None:
    """Battered Isle Anti-Sanctum Inversion: WIDE-OPEN defiant mariner figurehead eyes (`0` closed-eye masks, `0` gold!)."""
    dc.ellipse([cx - rad, cy - rad, cx + rad, cy + rad], fill=fill_rgb, outline=line_rgb, width=max(2, int(rad * 0.09)))
    if dh is not None:
        dh.ellipse([cx - rad, cy - rad, cx + rad, cy + rad], fill=195, outline=228, width=max(2, int(rad * 0.09)))
    lw = max(2, int(rad * 0.08))
    for sx in (-1.0, 1.0):
        ex, ey = cx + sx * rad * 0.36, cy - rad * 0.08
        ew, eh = rad * 0.24, rad * 0.16
        dc.ellipse([ex - ew, ey - eh, ex + ew, ey + eh], fill=(248, 250, 252), outline=line_rgb, width=lw)
        # Bold wide-open pupil!
        pr = rad * 0.10
        dc.ellipse([ex - pr, ey - pr, ex + pr, ey + pr], fill=line_rgb)
        if dh is not None:
            dh.ellipse([ex - pr, ey - pr, ex + pr, ey + pr], fill=242)
    dc.line([(cx - rad * 0.24, cy + rad * 0.36), (cx + rad * 0.24, cy + rad * 0.36)], fill=line_rgb, width=lw)


def band_eternian_doctrinal(
    items: Sequence[str],
    scheme: str = "garment_gold",
    bg_hex: str = "#141416",
    trim_hex: str = "#dfb038",
    with_closed_eye: bool = True,
    direction: str = "h",
) -> Callable[[int, int], Dict[str, Any]]:
    """STRICT 0%-RED Eternal State / Hayrant band with `draw_eternian_board_pil` (`garment_gold` or `garment_white`)
    and optional `draw_closed_eye_medallion_pil` (`100%` closed horizontal eyelids, `0%` sun-rays!)."""
    assert scheme in ("garment_gold", "garment_white", "stone"), f"Illegal red-bearing scheme on arm/shield: {scheme}"

    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        col_im = Image.new("RGB", (W, sh_h), _hex_u8(bg_hex))
        h_im = Image.new("L", (W, sh_h), 120)
        dc = ImageDraw.Draw(col_im)
        dh = ImageDraw.Draw(h_im)

        bh = max(3, sh_h // 16)
        dc.rectangle([0, bh, W, bh * 2], fill=_hex_u8(trim_hex))
        dc.rectangle([0, sh_h - bh * 2, W, sh_h - bh], fill=_hex_u8(trim_hex))
        dh.rectangle([0, bh, W, bh * 2], fill=225)
        dh.rectangle([0, sh_h - bh * 2, W, sh_h - bh], fill=225)

        # Stepped Art-Deco corner fretwork (strictly orthogonal/octagonal, ZERO sun-rays!)
        step_w = max(8, W // 28)
        for sx_c in (step_w, W - 2 * step_w):
            dc.rectangle([sx_c, bh * 2, sx_c + step_w, sh_h - bh * 2], outline=_hex_u8("#7da88b"), width=max(2, bh // 2))
            dh.rectangle([sx_c, bh * 2, sx_c + step_w, sh_h - bh * 2], outline=188, width=max(2, bh // 2))

        if with_closed_eye:
            rad = min(sh_h * 0.30, W * 0.14)
            draw_closed_eye_medallion_pil(
                dc, dh, W * 0.5, sh_h * 0.42, rad,
                rim_rgb=_hex_u8(trim_hex),
                face_rgb=_hex_u8("#e8ece6"),
                slit_rgb=_hex_u8("#141416"),
                h_val=232,
            )
            draw_eternian_board_pil(
                dc, dh, items,
                (W * 0.14, sh_h * 0.72, W * 0.86, sh_h * 0.94),
                direction="h", scheme=scheme, h_val=224, fill_bg=False,
            )
        else:
            draw_eternian_board_pil(
                dc, dh, items,
                (W * 0.10, sh_h * 0.18, W * 0.90, sh_h * 0.82),
                direction=direction, scheme=scheme, h_val=226, fill_bg=False,
            )

        srgb = np.asarray(col_im, dtype=np.float32) / 255.0
        alb_lin = _sanitize_zero_red_lin(np.power(np.clip(srgb, 0.0, 1.0), 2.2))
        hgt = np.asarray(h_im, dtype=np.float32) / 255.0
        is_metal_inlay = hgt > 0.82
        rgh = np.where(is_metal_inlay, 0.20, 0.19).astype(np.float32)
        met = np.where(is_metal_inlay, 0.94 if scheme == "garment_gold" else 0.88, 0.00).astype(np.float32)
        ao = np.clip(0.86 + 0.14 * hgt, 0.68, 1.0).astype(np.float32)
        return {"albedo_lin": alb_lin, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.0}
    return _fn


def band_hayrant_cyber_formline(
    sama_items: Sequence[str] = ("~utari", "shield"),
    with_closed_eye: bool = True,
) -> Callable[[int, int], Dict[str, Any]]:
    """STRICT 0%-RED Hayrant highland band: State Black (`#141416`), deep teal (`#1a4d54`), Lux celadon (`#7da88b`),
    brushed silver (`#cfd6de`), and 100% closed-horizontal-eyelid *Sutar-Pira* medallion (`0%` red, `0%` sun-rays!)."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        col_im = Image.new("RGB", (W, sh_h), _hex_u8("#141416"))
        h_im = Image.new("L", (W, sh_h), 116)
        dc = ImageDraw.Draw(col_im)
        dh = ImageDraw.Draw(h_im)

        # Deep-teal & celadon *Utari* cyber-formline ovoids & silver circuit traces (0% red!)
        dc.rectangle([0, int(sh_h * 0.14), W, int(sh_h * 0.86)], fill=_hex_u8("#1a4d54"), outline=_hex_u8("#cfd6de"), width=max(3, sh_h // 44))
        dh.rectangle([0, int(sh_h * 0.14), W, int(sh_h * 0.86)], fill=142, outline=222, width=max(3, sh_h // 44))
        for side_x in (W * 0.20, W * 0.80):
            ov = [side_x - W * 0.10, sh_h * 0.26, side_x + W * 0.10, sh_h * 0.62]
            dc.rounded_rectangle(ov, radius=max(8, sh_h // 12), fill=_hex_u8("#7da88b"), outline=_hex_u8("#141416"), width=max(3, sh_h // 48))
            dh.rounded_rectangle(ov, radius=max(8, sh_h // 12), fill=186, outline=96, width=max(3, sh_h // 48))

        if with_closed_eye:
            rad = min(sh_h * 0.28, W * 0.14)
            draw_closed_eye_medallion_pil(
                dc, dh, W * 0.5, sh_h * 0.43, rad,
                rim_rgb=_hex_u8("#d6dde5"),
                face_rgb=_hex_u8("#f0f2ee"),
                slit_rgb=_hex_u8("#141416"),
                h_val=234,
            )
        draw_eternian_board_pil(
            dc, dh, sama_items,
            (W * 0.14, sh_h * 0.68, W * 0.86, sh_h * 0.90),
            direction="h", scheme="garment_white", h_val=228, fill_bg=False,
        )

        srgb = np.asarray(col_im, dtype=np.float32) / 255.0
        alb_lin = _sanitize_zero_red_lin(np.power(np.clip(srgb, 0.0, 1.0), 2.2))
        hgt = np.asarray(h_im, dtype=np.float32) / 255.0
        is_silv = hgt > 0.84
        rgh = np.where(is_silv, 0.21, 0.30).astype(np.float32)
        met = np.where(is_silv, 0.93, 0.00).astype(np.float32)
        ao = np.clip(0.84 + 0.16 * hgt, 0.66, 1.0).astype(np.float32)
        return {"albedo_lin": alb_lin, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.1}
    return _fn


def band_battered_broadsheet_latin() -> Callable[[int, int], Dict[str, Any]]:
    """Battered Isle Anti-Sanctum Inversion (`battered_uncensored_broadsheet`):
    Unbleached rag-paper woodblock broadsheet openly printed in FORBIDDEN LATIN LETTERS + open-eyed mariner masthead
    (`0` closed-eye masks, `0` Heirs' gold!)."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        col_im = Image.new("RGB", (W, sh_h), _hex_u8("#e6e0d2"))
        h_im = Image.new("L", (W, sh_h), 165)
        dc = ImageDraw.Draw(col_im)
        dh = ImageDraw.Draw(h_im)

        ink = _hex_u8("#1b2638")
        ind = _hex_u8("#283e66")
        dc.rectangle([W * 0.05, sh_h * 0.05, W * 0.95, sh_h * 0.95], outline=ind, width=max(3, sh_h // 52))
        draw_open_eye_figurehead_pil(dc, dh, W * 0.18, sh_h * 0.22, min(W, sh_h) * 0.10, line_rgb=ind, fill_rgb=(234, 236, 238))
        draw_latin_block_press_pil(dc, dh, "FREE ISLE", (W * 0.31, sh_h * 0.10, W * 0.91, sh_h * 0.24), ink_rgb=ink, h_val=92)
        draw_latin_block_press_pil(dc, dh, "NO HEIRS", (W * 0.31, sh_h * 0.26, W * 0.91, sh_h * 0.38), ink_rgb=ind, h_val=92)
        dc.line([(W * 0.08, sh_h * 0.42), (W * 0.92, sh_h * 0.42)], fill=ink, width=max(2, sh_h // 64))
        draw_latin_block_press_pil(dc, dh, "OPEN EYES", (W * 0.09, sh_h * 0.47, W * 0.91, sh_h * 0.62), ink_rgb=ink, h_val=90)
        draw_latin_block_press_pil(dc, dh, "TRUTH NOW", (W * 0.09, sh_h * 0.66, W * 0.91, sh_h * 0.80), ink_rgb=ind, h_val=90)
        for ry_l in (0.85, 0.90):
            dc.line([(W * 0.09, sh_h * ry_l), (W * 0.91, sh_h * ry_l)], fill=ink, width=max(2, sh_h // 80))

        srgb = np.asarray(col_im, dtype=np.float32) / 255.0
        alb_lin = np.power(np.clip(srgb, 0.0, 1.0), 2.2)
        lp = lib.lfs_load_library_pbr("cloth.cotton.coarse", size=256)
        if lp is not None and lp.get("albedo_lin") is not None:
            l_alb = gnat._tile_sample_2d(lp["albedo_lin"], sh_h, W, 3.0, 2.0)
            alb_lin = np.clip(0.86 * alb_lin + 0.14 * l_alb, 0.0, 1.0)
        hgt = np.asarray(h_im, dtype=np.float32) / 255.0
        rgh = np.clip(0.78 - 0.10 * (1.0 - hgt), 0.60, 0.88).astype(np.float32)
        ao = np.clip(0.82 + 0.18 * hgt, 0.68, 1.0).astype(np.float32)
        return {"albedo_lin": alb_lin.astype(np.float32), "roughness": rgh, "metallic": np.zeros((sh_h, W), np.float32), "height": hgt, "ao": ao, "normal_strength": 2.4}
    return _fn


def band_farport_pelagic_nacre() -> Callable[[int, int], Dict[str, Any]]:
    """Alien pelagic nacre-shell iridescence & kelp-lacquer acoustic click-tracks (`farport_visitor_nacre_click_cylinder`)."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        yy = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        xx = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        # Pearlescent sea-green / aqua / pale-opal nacre interference (strictly 0% red!)
        ph = 2.0 * math.pi * (3.0 * xx + 2.0 * yy + 0.18 * np.sin(4.0 * math.pi * xx))
        r_ch = 0.72 + 0.10 * np.cos(ph + 0.4)
        g_ch = 0.88 + 0.09 * np.cos(ph - 0.7)
        b_ch = 0.89 + 0.09 * np.sin(ph + 0.9)
        srgb_bg = np.clip(np.stack([r_ch, g_ch, b_ch], axis=-1), 0.0, 1.0)
        col_im = Image.fromarray(np.rint(srgb_bg * 255.0).astype(np.uint8), "RGB")
        h_im = Image.new("L", (W, sh_h), 170)
        dc = ImageDraw.Draw(col_im)
        dh = ImageDraw.Draw(h_im)

        # Kelp-lacquer acoustic click-groove rings + Farside *Mã-wè* click marks (`c, q, x`)
        kelp = _hex_u8("#163d3a")
        for gy in (0.16, 0.84):
            dc.rectangle([0, int(sh_h * (gy - 0.04)), W, int(sh_h * (gy + 0.04))], fill=kelp)
            dh.rectangle([0, int(sh_h * (gy - 0.04)), W, int(sh_h * (gy + 0.04))], fill=95)
        draw_eternian_board_pil(
            dc, dh, ("~caca", "~qiqo", "~xuxa", "sea"),
            (W * 0.06, sh_h * 0.26, W * 0.94, sh_h * 0.74),
            direction="h", scheme="garment_gold", h_val=232, fill_bg=False,
        )
        srgb = np.asarray(col_im, dtype=np.float32) / 255.0
        alb_lin = _sanitize_zero_red_lin(np.power(np.clip(srgb, 0.0, 1.0), 2.2))
        pat = lib.lfs_load_pattern_pbr("nacre/pearl-mosaic", size=256)
        if pat is not None and pat.get("albedo_lin") is not None:
            palb = _sanitize_zero_red_lin(gnat._tile_sample_2d(pat["albedo_lin"], sh_h, W, 3.0, 2.0))
            alb_lin = np.clip(0.72 * alb_lin + 0.28 * palb, 0.0, 1.0)
        hgt = np.asarray(h_im, dtype=np.float32) / 255.0
        rgh = np.where(hgt > 0.82, 0.18, 0.14).astype(np.float32)
        met = np.where(hgt > 0.82, 0.88, 0.08).astype(np.float32)
        ao = np.clip(0.84 + 0.16 * hgt, 0.68, 1.0).astype(np.float32)
        return {"albedo_lin": alb_lin, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.2}
    return _fn


def band_yusar_shumari_inlay(shumari_text: str = "shumari . yusar", bg_hex: str = "#1a181e", gold_hex: str = "#e5cf78") -> Callable[[int, int], Dict[str, Any]]:
    """Carcosa / Yusar / Shumar obsidian & pale-electrum gold band w/ 28-letter Shumari blade-script."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        col_im = Image.new("RGB", (W, sh_h), _hex_u8(bg_hex))
        h_im = Image.new("L", (W, sh_h), 120)
        dc = ImageDraw.Draw(col_im)
        dh = ImageDraw.Draw(h_im)
        bh = max(3, sh_h // 14)
        dc.rectangle([0, bh, W, bh * 2], fill=_hex_u8(gold_hex))
        dc.rectangle([0, sh_h - bh * 2, W, sh_h - bh], fill=_hex_u8(gold_hex))
        dh.rectangle([0, bh, W, bh * 2], fill=226)
        dh.rectangle([0, sh_h - bh * 2, W, sh_h - bh], fill=226)
        draw_shumari_line_pil(
            dc, dh, shumari_text,
            (W * 0.08, sh_h * 0.24, W * 0.92, sh_h * 0.76),
            blade_rgb=_hex_u8(gold_hex), thorn_rgb=_hex_u8("#b82924"), h_val=234,
        )
        srgb = np.asarray(col_im, dtype=np.float32) / 255.0
        alb_lin = np.power(np.clip(srgb, 0.0, 1.0), 2.2)
        hgt = np.asarray(h_im, dtype=np.float32) / 255.0
        is_g = hgt > 0.80
        rgh = np.where(is_g, 0.19, 0.20).astype(np.float32)
        met = np.where(is_g, 0.94, 0.04).astype(np.float32)
        ao = np.clip(0.86 + 0.14 * hgt, 0.70, 1.0).astype(np.float32)
        return {"albedo_lin": alb_lin.astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.0}
    return _fn


# ===========================================================================================================
# 3. 1K PBR MULTI-NODE GLB EXPORTER & MESHY 1K PBR UPGRADER
# ===========================================================================================================

def export_sculpted_prop_glb(
    prop_id: str,
    mesh: gnat.NativePropMesh,
    slot_materials: Sequence[Dict[str, Any]],
    prop_meta: Dict[str, Any],
    existing_records: Dict[str, Dict[str, Any]],
    tassel_spec: Optional[Tuple[Tuple[float, float, float], float, float, gnat.NativePropMesh, gnat.NativePropMesh]] = None,
    stage_nodes: Optional[Sequence[Tuple[str, gnat.NativePropMesh, Tuple[float, float, float], Dict[str, Any]]]] = None,
    marker_nodes: Optional[Sequence[Tuple[str, Tuple[float, float, float], Dict[str, Any]]]] = None,
    extra_copy_glb_name: Optional[str] = None,
) -> Dict[str, Any]:
    OUT_PROPS_DIR.mkdir(parents=True, exist_ok=True)
    out_path = OUT_PROPS_DIR / f"{prop_id}.glb"
    zero_red = prop_id in ZERO_RED_PROP_IDS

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
            alb_b = np.clip(res["albedo_lin"], 0.0, 1.0)
            alb[y0:y1] = _sanitize_zero_red_lin(alb_b) if zero_red else alb_b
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

        if zero_red:
            alb_s = _sanitize_zero_red_lin(alb_s)

        if sm.get("emissive") is not None:
            if em_full is None:
                em_full = np.zeros((H, W, 3), dtype=np.float32)
            ec = _lin(sm["emissive"]) if isinstance(sm["emissive"], str) else np.asarray(sm["emissive"], dtype=np.float32)
            e_en = float(sm.get("emissive_energy", 2.4))
            em_val = ec[None, None, :] * e_en * (0.80 + 0.20 * hgt_s[..., None])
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

    tx_alb = _put_img_jpeg(alb, True, "albedo", subsampling=0 if zero_red else 1)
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
        "asset": {"version": "2.0", "generator": "Krator Eternal State & Hayrant 1K Prop Compiler v2"},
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
    if extra_copy_glb_name:
        (OUT_PROPS_DIR / extra_copy_glb_name).write_bytes(glb_bytes)

    rec = copy.deepcopy(existing_records.get(prop_id, {}))
    rec.update(prop_meta)
    rec["id"] = prop_id
    rec.setdefault("name", rec.get("label", prop_id))
    rec["glb"] = f"pieces/props/{prop_id}.glb"
    rec.setdefault("grip", "fist")
    rec["godot_native"] = True

    del alb, ao_1k, rgh_1k, met_1k, nrm, em_full, orm_512
    gc.collect()
    return rec


def _compute_mesh_uv2_creases(P: np.ndarray, N: np.ndarray, T: np.ndarray) -> np.ndarray:
    v0, v1, v2 = P[T[:, 0]], P[T[:, 1]], P[T[:, 2]]
    fn = np.cross(v1 - v0, v2 - v0)
    fl = np.linalg.norm(fn, axis=1, keepdims=True)
    fn /= np.maximum(fl, 1e-8)
    vn_diff = np.zeros(len(P), dtype=np.float32)
    counts = np.zeros(len(P), dtype=np.float32)
    for c in range(3):
        vi = T[:, c]
        dots = np.clip(np.einsum("ij,ij->i", fn, N[vi]), -1.0, 1.0)
        np.add.at(vn_diff, vi, 1.0 - dots)
        np.add.at(counts, vi, 1.0)
    sharp = np.clip((vn_diff / np.maximum(counts, 1.0)) * 3.2, 0.0, 1.0)
    ymin, ymax = float(P[:, 1].min()), float(P[:, 1].max())
    vc = 2.0 * (P[:, 1] - ymin) / max(ymax - ymin, 1e-5) - 1.0
    return np.column_stack([2.0 * sharp - 1.0, vc]).astype(np.float32)


def upgrade_meshy_eternian_prop_1k_pbr(
    prop_id: str,
    src_glb_path: Path,
    existing_records: Dict[str, Dict[str, Any]],
    extra_copy_glb_name: Optional[str] = None,
) -> Dict[str, Any]:
    """Upgrade an owner-curated Meshy Eternian `.glb` into a true 1K 3-map PBR `.glb` (`1024x1024` JPEG Q95 Albedo
    + `1024x1024` OpenGL Tangent Normal + `512x512` 4:4:4 JPEG Q95 ORM + Lengyel `TANGENT` + signed `UV2` bevels)
    with STRICT 0% RED enforcement."""
    assert src_glb_path.is_file(), f"Missing Meshy source: {src_glb_path}"
    j_src, b_src = glbio.read_glb(src_glb_path.read_bytes())

    prim0 = j_src["meshes"][0]["primitives"][0]
    P_orig = glbio.accessor(j_src, b_src, prim0["attributes"]["POSITION"]).astype(np.float32)
    N_orig = glbio.accessor(j_src, b_src, prim0["attributes"]["NORMAL"]).astype(np.float32)
    UV_orig = glbio.accessor(j_src, b_src, prim0["attributes"]["TEXCOORD_0"]).astype(np.float32)
    T_orig = glbio.accessor(j_src, b_src, prim0["indices"]).reshape(-1, 3).astype(np.int32)

    mat_src = j_src["materials"][prim0.get("material", 0)]
    pbr_src = mat_src.get("pbrMetallicRoughness", {})
    alb_tex_i = pbr_src["baseColorTexture"]["index"]
    alb_bv = j_src["bufferViews"][j_src["images"][j_src["textures"][alb_tex_i]["source"]]["bufferView"]]
    alb_pil = Image.open(io.BytesIO(b_src[alb_bv.get("byteOffset", 0):alb_bv.get("byteOffset", 0) + alb_bv["byteLength"]])).convert("RGB")
    if alb_pil.size != (1024, 1024):
        alb_pil = alb_pil.resize((1024, 1024), Image.Resampling.LANCZOS)
    srgb = np.asarray(alb_pil, dtype=np.float32) / 255.0
    alb_lin = _sanitize_zero_red_lin(np.power(np.clip(srgb, 0.0, 1.0), 2.2))
    srgb_clean = np.power(np.clip(alb_lin, 0.0, 1.0), 1.0 / 2.2)

    r, g, bl = srgb_clean[..., 0], srgb_clean[..., 1], srgb_clean[..., 2]
    cmax = np.maximum(np.maximum(r, g), bl)
    cmin = np.minimum(np.minimum(r, g), bl)
    sat = (cmax - cmin) / np.maximum(cmax, 1e-4)
    lum = 0.299 * r + 0.587 * g + 0.114 * bl

    is_gold = (r > 0.34) & (g > 0.24) & (r > bl * 1.35) & (sat > 0.20)
    is_steel = (lum > 0.36) & (sat < 0.18)
    is_celadon = (g > r * 1.05) & (cmax > 0.16)

    met_1k = np.where(is_gold, 0.94, np.where(is_steel, 0.95, 0.00)).astype(np.float32)
    rgh_base = np.where(is_steel, 0.16, np.where(is_gold, 0.20, np.where(is_celadon, 0.18, 0.24))).astype(np.float32)

    hgt_step = (0.52 * lum + 0.26 * is_gold.astype(np.float32) + 0.14 * is_celadon.astype(np.float32)).astype(np.float32)
    nrm_xyz = gnat._sobel_height_to_normal(hgt_step, strength=2.6)
    if "normalTexture" in mat_src:
        nt_i = mat_src["normalTexture"]["index"]
        nbv = j_src["bufferViews"][j_src["images"][j_src["textures"][nt_i]["source"]]["bufferView"]]
        npil = Image.open(io.BytesIO(b_src[nbv.get("byteOffset", 0):nbv.get("byteOffset", 0) + nbv["byteLength"]])).convert("RGB")
        if npil.size != (1024, 1024):
            npil = npil.resize((1024, 1024), Image.Resampling.LANCZOS)
        src_nxyz = np.asarray(npil, dtype=np.float32) / 127.5 - 1.0
        src_nxyz /= np.maximum(np.linalg.norm(src_nxyz, axis=-1, keepdims=True), 1e-6)
        nrm_xyz = gnat._blend_rnm(src_nxyz, nrm_xyz, 0.50)

    pat_steel = lib.lfs_load_pattern_pbr("shumari/shamshir-watered-steel", size=256)
    if pat_steel is not None and pat_steel.get("normal_xyz") is not None:
        snrm = gnat._tile_sample_2d(pat_steel["normal_xyz"], 1024, 1024, 3.0, 3.0)
        nrm_xyz = np.where(is_steel[..., None], gnat._blend_rnm(nrm_xyz, snrm, 0.52), nrm_xyz)

    blur_lum = np.asarray(Image.fromarray(np.rint(lum * 255.0).astype(np.uint8), "L").filter(ImageFilter.GaussianBlur(radius=4)), dtype=np.float32) / 255.0
    cav = np.clip(lum - blur_lum, -0.35, 0.35)
    ao_1k = np.clip(0.92 + 0.55 * cav, 0.48, 1.0).astype(np.float32)
    rgh_1k = np.clip(rgh_base - 0.12 * cav, 0.12, 0.88).astype(np.float32)

    UV2_orig = _compute_mesh_uv2_creases(P_orig, N_orig, T_orig)
    TAN_orig = gnat.compute_lengyel_tangents(P_orig, N_orig, UV_orig, T_orig)
    T_u16 = T_orig.astype(np.uint16)

    ao_512 = 0.25 * (ao_1k[0::2, 0::2] + ao_1k[1::2, 0::2] + ao_1k[0::2, 1::2] + ao_1k[1::2, 1::2])
    rgh_512 = 0.25 * (rgh_1k[0::2, 0::2] + rgh_1k[1::2, 0::2] + rgh_1k[0::2, 1::2] + rgh_1k[1::2, 1::2])
    met_512 = 0.25 * (met_1k[0::2, 0::2] + met_1k[1::2, 0::2] + met_1k[0::2, 1::2] + met_1k[1::2, 1::2])
    orm_512 = np.dstack([np.clip(ao_512, 0.0, 1.0), np.clip(rgh_512, 0.06, 1.0), np.clip(met_512, 0.0, 1.0)])
    nrm_01 = np.clip(nrm_xyz * 0.5 + 0.5, 0.0, 1.0)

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

    gltf_meshes = [{
        "name": prop_id,
        "primitives": [{
            "attributes": {
                "POSITION": _put_arr(P_orig, 5126, "VEC3", 34962, minmax=True),
                "NORMAL": _put_arr(N_orig, 5126, "VEC3", 34962),
                "TANGENT": _put_arr(TAN_orig, 5126, "VEC4", 34962),
                "TEXCOORD_0": _put_arr(UV_orig, 5126, "VEC2", 34962),
                "TEXCOORD_1": _put_arr(UV2_orig, 5126, "VEC2", 34962),
            },
            "indices": _put_arr(T_u16.reshape(-1), 5123, "SCALAR", 34963),
            "material": 0,
        }],
    }]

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

    tx_alb = _put_img_jpeg(alb_lin, True, "albedo", subsampling=0)
    tx_orm = _put_img_jpeg(orm_512, False, "orm", subsampling=0)
    tx_nrm = _put_img_jpeg(nrm_01, False, "normal", subsampling=1)

    mat_def = {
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
        "asset": {"version": "2.0", "generator": "Krator Eternian Meshy 1K PBR Upgrader v2"},
        "scene": 0,
        "scenes": [{"nodes": [0]}],
        "nodes": [{"name": prop_id, "mesh": 0}],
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
    OUT_PROPS_DIR.mkdir(parents=True, exist_ok=True)
    (OUT_PROPS_DIR / f"{prop_id}.glb").write_bytes(glb_bytes)
    if extra_copy_glb_name:
        (OUT_PROPS_DIR / extra_copy_glb_name).write_bytes(glb_bytes)

    rec = copy.deepcopy(existing_records[prop_id])
    rec["id"] = prop_id
    rec.setdefault("name", rec.get("label", prop_id))
    rec["glb"] = f"pieces/props/{prop_id}.glb"
    rec["godot_native"] = True
    gc.collect()
    return rec


# ===========================================================================================================
# 4. BUILD ALL 21 UPGRADED EXISTING PROPS (STRICT METADATA PARITY + 1K 3-MAP PBR + 0% RED ON ETERNIAN/HAYRANT)
# ===========================================================================================================

def build_upgraded_21_props(existing_records: Dict[str, Dict[str, Any]]) -> Dict[str, Dict[str, Any]]:
    built: Dict[str, Dict[str, Any]] = {}

    hayrant_mats = [
        {"color": "#d4dbe3", "metallic": 0.95, "roughness": 0.18, "library": "metal.steel.brushed", "relief": "watered_fluted"},
        {"color": "#f2f3ef", "metallic": 0.00, "roughness": 0.16, "relief": "watered_fluted"},  # White Mirabilis HV porcelain
        {"custom_band_fn": band_hayrant_cyber_formline(("~utari", "shield"), with_closed_eye=True)},
        {"color": "#a88252", "metallic": 0.00, "roughness": 0.48, "library": "bark.birch", "relief": "pleated_hakama"},
        {"color": "#6ff2ff", "metallic": 0.04, "roughness": 0.12, "emissive": "#6ff2ff", "emissive_energy": 2.6, "relief": ""},
    ]

    # 1. `msh_hayrant_insulator_staff` (`R`, `spear`, `support: [0, 0.25, 0, 0, 0.68, 0]`, `blade: [0.74, 1.235]`)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.665, 0.005), (-0.61, 0.021), (-0.55, 0.017), (0.74, 0.018), (0.78, 0.026)], n_seg=20, mat_slot=3)
    add_helical_cord(m, 0.20, 0.68, 0.019, 0.019, 10.0, 0.0032, mat_slot=2, n_steps=32)
    for yr in (-0.56, 0.20, 0.69, 0.75):
        add_lathe_y(m, [(yr - 0.014, 0.022), (yr, 0.025), (yr + 0.014, 0.022)], n_seg=20, mat_slot=0)
    # 3 shedded white Mirabilis HV petticoat porcelain insulators (`y = 0.78 .. 1.06`) + cyan Calling corona core + twin silver electrodes (`y -> 1.235`)
    for yi in (0.81, 0.90, 0.99):
        add_lathe_y(m, [(yi - 0.036, 0.022), (yi - 0.010, 0.052), (yi + 0.008, 0.056), (yi + 0.028, 0.024)], n_seg=26, mat_slot=1)
        add_lathe_y(m, [(yi + 0.026, 0.026), (yi + 0.034, 0.026)], n_seg=20, mat_slot=4)
    add_lathe_y(m, [(1.03, 0.026), (1.07, 0.038), (1.09, 0.022)], n_seg=22, mat_slot=0)
    for sz_p in (-1.0, 1.0):
        add_swept_tube(
            m,
            [(0.0, 1.07, sz_p * 0.020), (0.0, 1.15, sz_p * 0.056), (0.0, 1.21, sz_p * 0.044), (0.0, 1.235, sz_p * 0.024)],
            [(0.010, 0.012), (0.009, 0.011), (0.007, 0.009), (0.002, 0.003)],
            mat_slot=0, n_seg=12,
        )
    add_lathe_y(m, [(1.10, 0.004), (1.14, 0.018), (1.18, 0.004)], n_seg=16, mat_slot=4)
    built["msh_hayrant_insulator_staff"] = export_sculpted_prop_glb("msh_hayrant_insulator_staff", m, hayrant_mats, {}, existing_records)

    # 2. `msh_hayrant_makiri_sword` (`R`, `sword`, `blade: [0.075, 0.74]`, +Z cutting edge, 0% red!)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.140, 0.005), (-0.120, 0.022), (-0.095, 0.016), (0.055, 0.017), (0.072, 0.023)], n_seg=22, mat_slot=3, scale_xz=(0.76, 1.15))
    add_helical_cord(m, -0.090, 0.048, 0.014, 0.020, 7.0, 0.0030, mat_slot=2, n_steps=28)
    m.add_box((0.0, 0.070, 0.0), (0.016, 0.012, 0.046), mat_slot=0, bevel=0.003)
    m.add_box((0.0, -0.122, 0.0), (0.016, 0.018, 0.026), mat_slot=0, bevel=0.003)
    add_fullered_blade(
        m,
        [(0.0, 0.075, 0.0), (0.0, 0.24, 0.004), (0.0, 0.44, 0.010), (0.0, 0.62, 0.014), (0.0, 0.70, 0.008), (0.0, 0.740, -0.004)],
        widths=[0.026, 0.028, 0.030, 0.028, 0.020, 0.002],
        thicks=[0.0085, 0.0082, 0.0076, 0.0068, 0.0048, 0.0015],
        edge_dir=(0.0, 0.0, 1.0), mat_blade=0, mat_fuller=2, double_edged=False,
    )
    built["msh_hayrant_makiri_sword"] = export_sculpted_prop_glb("msh_hayrant_makiri_sword", m, hayrant_mats, {}, existing_records)

    # 3. `msh_hayrant_cyber_tate` (`L`, `shield`, `low_turn: 90`, closed-eye Sutar-Pira medallion, 0% red, 0% sun-rays!)
    m = gnat.NativePropMesh()
    add_curved_panel_grid(m, hw=0.25, hh=0.458, z_front=0.040, camber_z=0.042, thick=0.013, mat_front=2, mat_back=3, nx=16, ny=20)
    for sx_f in (-0.246, 0.246):
        m.add_box((sx_f, 0.0, 0.042), (0.014, 0.460, 0.016), mat_slot=0, bevel=0.003)
    for sy_f in (-0.452, 0.452):
        m.add_box((0.0, sy_f, 0.042), (0.254, 0.014, 0.016), mat_slot=0, bevel=0.003)
    add_sculpted_closed_eye_boss(m, 0.0, 0.04, 0.080, 0.082, mat_rim=0, mat_face=1, mat_slit=2, axis="z")
    for sy_i in (-0.30, 0.32):
        for sx_i in (-0.16, 0.16):
            add_lathe_z(m, [(0.056, 0.018), (0.068, 0.020), (0.074, 0.006)], n_seg=16, mat_slot=1, offset=(sx_i, sy_i, 0.0))
    add_shield_rear_grip(m, 0.040, mat_bar=0, mat_strap=3)
    apply_shield_left_hand_basis(m)
    built["msh_hayrant_cyber_tate"] = export_sculpted_prop_glb("msh_hayrant_cyber_tate", m, hayrant_mats, {}, existing_records)

    # 4. `msh_hayrant_kep_saltpeter_musket` (`R`, `rifle`, `grip: "trigger"`, `+Z` barrel, 0% red!)
    m = gnat.NativePropMesh()
    add_swept_tube(
        m,
        [(0.0, -0.095, -0.390), (0.0, -0.060, -0.25), (0.0, -0.018, -0.09), (0.0, 0.026, 0.14), (0.0, 0.032, 0.48), (0.0, 0.036, 0.72)],
        [(0.022, 0.052), (0.020, 0.042), (0.019, 0.028), (0.018, 0.022), (0.016, 0.019), (0.014, 0.016)],
        mat_slot=3, n_seg=18,
    )
    add_lathe_z(m, [(-0.04, 0.019), (0.30, 0.017), (0.66, 0.0155), (0.90, 0.015), (0.923, 0.021), (0.916, 0.011)], n_seg=16, mat_slot=0, offset=(0.0, 0.056, 0.0), flute_amp=0.05, flute_freq=8)
    add_lathe_z(m, [(0.16, 0.005), (0.86, 0.005), (0.88, 0.007)], n_seg=12, mat_slot=0, offset=(0.0, 0.034, 0.0))
    for zb_m in (0.14, 0.36, 0.58, 0.78):
        add_lathe_z(m, [(zb_m - 0.018, 0.021), (zb_m, 0.023), (zb_m + 0.018, 0.021)], n_seg=18, mat_slot=(2 if zb_m < 0.4 else 0), offset=(0.0, 0.056, 0.0))
    # White Mirabilis porcelain spark-igniter lock + cyan spark crystal on `+X`
    add_lathe_z(m, [(-0.01, 0.016), (0.03, 0.018), (0.05, 0.008)], n_seg=16, mat_slot=1, offset=(0.024, 0.058, 0.0))
    add_lathe_z(m, [(0.04, 0.004), (0.055, 0.010), (0.065, 0.003)], n_seg=12, mat_slot=4, offset=(0.024, 0.058, 0.0))
    add_swept_tube(m, [(0.0, 0.008, -0.05), (0.0, -0.040, 0.0), (0.0, 0.016, 0.055)], [(0.005, 0.007)] * 3, mat_slot=0, n_seg=12)
    built["msh_hayrant_kep_saltpeter_musket"] = export_sculpted_prop_glb("msh_hayrant_kep_saltpeter_musket", m, hayrant_mats, {}, existing_records)

    # 5. `msh_hayrant_larch_bow` (`L`, `bow`, `string: [0, 0.668, -0.1, 0, -0.668, -0.1]`, NO static bowstring chord!)
    m = gnat.NativePropMesh()
    bow_pts = [
        (0.0, -0.730, -0.082), (0.0, -0.668, -0.100), (0.0, -0.52, -0.042), (0.0, -0.28, 0.018),
        (0.0, 0.0, 0.028),
        (0.0, 0.28, 0.018), (0.0, 0.52, -0.042), (0.0, 0.668, -0.100), (0.0, 0.730, -0.082),
    ]
    bow_rad = [(0.006, 0.008), (0.009, 0.012), (0.013, 0.018), (0.016, 0.022), (0.018, 0.025), (0.016, 0.022), (0.013, 0.018), (0.009, 0.012), (0.006, 0.008)]
    add_swept_tube(m, bow_pts, bow_rad, mat_slot=3, n_seg=18)
    add_helical_cord(m, -0.14, 0.14, 0.019, 0.026, 8.0, 0.0032, mat_slot=2, n_steps=32, offset=(0.0, 0.0, 0.026))
    for yn_b in (-0.668, -0.34, 0.34, 0.668):
        zc_b = -0.100 if abs(yn_b) > 0.6 else 0.010
        add_lathe_y(m, [(yn_b - 0.016, 0.015), (yn_b, 0.018), (yn_b + 0.016, 0.015)], n_seg=16, mat_slot=(1 if abs(yn_b) > 0.6 else 0), offset=(0.0, 0.0, zc_b))
    built["msh_hayrant_larch_bow"] = export_sculpted_prop_glb("msh_hayrant_larch_bow", m, hayrant_mats, {}, existing_records)

    # 6. `msh_hayrant_yeti_boar_spear` (`R`, `spear`, `blade: [0.87, 1.32]`, Verlet `Tassel_0 -> Tassel_0_tip`, 0% red!)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.70, 0.005), (-0.63, 0.021), (-0.57, 0.017), (0.85, 0.018), (0.89, 0.026)], n_seg=20, mat_slot=3)
    add_helical_cord(m, 0.20, 0.60, 0.019, 0.019, 9.0, 0.0032, mat_slot=2, n_steps=30)
    # Winged yeti-stopping cross-lugs at `y = 0.88`
    add_swept_tube(m, [(0.0, 0.90, -0.142), (0.0, 0.875, 0.0), (0.0, 0.90, 0.142)], [(0.006, 0.009), (0.016, 0.024), (0.006, 0.009)], mat_slot=0, n_seg=12)
    add_fullered_blade(
        m,
        [(0.0, 0.88, 0.0), (0.0, 0.98, 0.0), (0.0, 1.12, 0.0), (0.0, 1.24, 0.0), (0.0, 1.320, 0.0)],
        widths=[0.026, 0.044, 0.036, 0.022, 0.002],
        thicks=[0.012, 0.013, 0.011, 0.007, 0.002],
        edge_dir=(0.0, 0.0, 1.0), mat_blade=0, mat_fuller=2, double_edged=True,
    )
    t1_yb, t2_yb = _make_verlet_pennant(0.140, 0.170, 2, 0, hw=0.030)
    built["msh_hayrant_yeti_boar_spear"] = export_sculpted_prop_glb(
        "msh_hayrant_yeti_boar_spear", m, hayrant_mats, {}, existing_records,
        tassel_spec=((0.0, 0.855, -0.026), 0.140, 0.170, t1_yb, t2_yb),
    )

    # --- Yusar / Shumar / Carcosa Shared Palette ---
    yusar_mats = [
        {"color": "#d6dce4", "metallic": 0.96, "roughness": 0.16, "pattern": "shumari/shamshir-watered-steel", "pat_mix": 0.38},
        {"color": "#e5cf78", "metallic": 0.95, "roughness": 0.19, "library": "metal.gold", "relief": "watered_fluted"},
        {"custom_band_fn": band_yusar_shumari_inlay("shumari . qappu . yusar", "#17161c", "#e5cf78")},
        {"color": "#8c1d1c", "metallic": 0.00, "roughness": 0.22, "pattern": "shumari/urushi-crimson-lamellar", "pat_mix": 0.45},
        {"color": "#5ef0ff", "metallic": 0.04, "roughness": 0.12, "emissive": "#5ef0ff", "emissive_energy": 2.6, "relief": ""},
    ]

    # 7. `msh_yusar_shumar_notched_blade` (`R`, `sword`, `blade: [0.08, 0.84]`)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.16, 0.005), (-0.135, 0.024), (-0.105, 0.016), (0.058, 0.017), (0.076, 0.024)], n_seg=22, mat_slot=3, scale_xz=(0.76, 1.15))
    add_helical_cord(m, -0.10, 0.052, 0.014, 0.020, 7.0, 0.003, mat_slot=1, n_steps=28)
    add_swept_tube(m, [(0.0, 0.074, -0.082), (0.0, 0.082, 0.0), (0.0, 0.074, 0.086)], [(0.008, 0.010), (0.014, 0.020), (0.008, 0.010)], mat_slot=1, n_seg=14)
    add_fullered_blade(
        m,
        [(0.0, 0.080, 0.0), (0.0, 0.28, 0.006), (0.0, 0.52, 0.016), (0.0, 0.72, 0.022), (0.0, 0.840, 0.0)],
        widths=[0.028, 0.030, 0.033, 0.028, 0.003],
        thicks=[0.0085, 0.0080, 0.0074, 0.0058, 0.0016],
        edge_dir=(0.0, 0.0, 1.0), mat_blade=0, mat_fuller=2, double_edged=False,
    )
    for yn_s in (0.22, 0.34, 0.46, 0.58):
        m.add_box((0.0, yn_s, -0.022), (0.006, 0.014, 0.014), mat_slot=3, bevel=0.002)
    built["msh_yusar_shumar_notched_blade"] = export_sculpted_prop_glb("msh_yusar_shumar_notched_blade", m, yusar_mats, {}, existing_records)

    # 8. `msh_yusar_carcosa_halberd` (`R`, `spear`, `blade: [0.78, 1.32]`, Verlet `Tassel_0 -> Tassel_0_tip`)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.70, 0.005), (-0.63, 0.021), (-0.56, 0.017), (0.80, 0.018), (0.86, 0.026)], n_seg=20, mat_slot=2)
    add_helical_cord(m, 0.22, 0.72, 0.019, 0.019, 10.0, 0.0032, mat_slot=1, n_steps=32)
    add_fullered_blade(
        m,
        [(0.0, 0.84, 0.0), (0.0, 1.04, 0.0), (0.0, 1.22, 0.0), (0.0, 1.320, 0.0)],
        widths=[0.024, 0.032, 0.020, 0.002],
        thicks=[0.010, 0.010, 0.007, 0.002],
        edge_dir=(0.0, 0.0, 1.0), mat_blade=1, mat_fuller=2, double_edged=True,
    )
    # Obsidian & pale-gold crescent moon-blade (`+Z`)
    add_fullered_blade(
        m,
        [(0.0, 0.78, 0.085), (0.0, 0.88, 0.135), (0.0, 0.98, 0.142), (0.0, 1.08, 0.095)],
        widths=[0.014, 0.044, 0.046, 0.014],
        thicks=[0.005, 0.009, 0.009, 0.005],
        edge_dir=(0.0, 0.0, 1.0), mat_blade=2, mat_fuller=1, double_edged=False,
    )
    add_swept_tube(m, [(0.0, 0.85, 0.0), (0.0, 0.85, 0.11), (0.0, 0.99, 0.11), (0.0, 0.99, 0.0)], [(0.009, 0.016)] * 4, mat_slot=1, n_seg=10)
    t1_ch, t2_ch = _make_verlet_pennant(0.145, 0.180, 1, 2, hw=0.030)
    built["msh_yusar_carcosa_halberd"] = export_sculpted_prop_glb(
        "msh_yusar_carcosa_halberd", m, yusar_mats, {}, existing_records,
        tassel_spec=((0.0, 0.79, -0.026), 0.145, 0.180, t1_ch, t2_ch),
    )

    # 9. `msh_yusar_pallid_aegis` (`L`, `shield`, `low_turn: 90`)
    pallid_mats = [
        {"color": "#16171d", "metallic": 0.05, "roughness": 0.12, "relief": "watered_fluted"},
        {"color": "#e5cf78", "metallic": 0.95, "roughness": 0.19, "library": "metal.gold"},
        {"custom_band_fn": band_yusar_shumari_inlay("yusar . carcosa", "#181720", "#e5cf78")},
        {"color": "#ebe6da", "metallic": 0.00, "roughness": 0.20, "relief": "watered_fluted"},
    ]
    m = gnat.NativePropMesh()
    add_curved_panel_grid(m, hw=0.256, hh=0.465, z_front=0.038, camber_z=0.048, thick=0.013, mat_front=2, mat_back=0, nx=16, ny=20)
    for sx_p in (-0.252, 0.252):
        add_swept_tube(m, [(sx_p, -0.465, 0.038), (sx_p, 0.465, 0.038)], [(0.013, 0.015)] * 2, mat_slot=1, n_seg=10)
    for sy_p in (-0.460, 0.460):
        add_swept_tube(m, [(-0.252, sy_p, 0.038), (0.252, sy_p, 0.038)], [(0.013, 0.015)] * 2, mat_slot=1, n_seg=10)
    # Sculpted serene ivory Pallid Mask oval boss on front
    add_lathe_z(m, [(0.076, 0.088), (0.092, 0.076), (0.106, 0.045), (0.112, 0.005)], n_seg=24, mat_slot=3, offset=(0.0, 0.06, 0.0), scale_xy=(0.78, 1.12))
    add_lathe_z(m, [(0.074, 0.098), (0.082, 0.092)], n_seg=24, mat_slot=1, offset=(0.0, 0.06, 0.0), scale_xy=(0.80, 1.14))
    add_shield_rear_grip(m, 0.040, mat_bar=1, mat_strap=0)
    apply_shield_left_hand_basis(m)
    built["msh_yusar_pallid_aegis"] = export_sculpted_prop_glb("msh_yusar_pallid_aegis", m, pallid_mats, {}, existing_records)

    # 10. `msh_yusar_voltaic_ley_rifle` (`R`, `rifle`, `grip: "trigger"`, `+Z` barrel)
    m = gnat.NativePropMesh()
    add_swept_tube(
        m,
        [(0.0, -0.088, -0.370), (0.0, -0.052, -0.22), (0.0, -0.015, -0.08), (0.0, 0.025, 0.14), (0.0, 0.030, 0.46)],
        [(0.022, 0.050), (0.020, 0.040), (0.019, 0.028), (0.020, 0.024), (0.017, 0.020)],
        mat_slot=2, n_seg=18,
    )
    add_lathe_z(m, [(-0.04, 0.021), (0.28, 0.019), (0.62, 0.018), (0.80, 0.026), (0.820, 0.014)], n_seg=22, mat_slot=0, offset=(0.0, 0.056, 0.0), flute_amp=0.10, flute_freq=10)
    # Twin glowing voltaic Leyden capacitor jars along receiver
    for zj in (0.10, 0.28):
        add_lathe_z(m, [(zj - 0.065, 0.005), (zj - 0.055, 0.022), (zj + 0.055, 0.022), (zj + 0.065, 0.005)], n_seg=18, mat_slot=4, offset=(0.0, 0.084, 0.0))
        add_lathe_z(m, [(zj - 0.066, 0.024), (zj - 0.050, 0.024)], n_seg=18, mat_slot=1, offset=(0.0, 0.084, 0.0))
        add_lathe_z(m, [(zj + 0.050, 0.024), (zj + 0.066, 0.024)], n_seg=18, mat_slot=1, offset=(0.0, 0.084, 0.0))
    add_swept_tube(m, [(0.0, 0.008, -0.05), (0.0, -0.040, 0.0), (0.0, 0.016, 0.055)], [(0.005, 0.007)] * 3, mat_slot=1, n_seg=12)
    built["msh_yusar_voltaic_ley_rifle"] = export_sculpted_prop_glb("msh_yusar_voltaic_ley_rifle", m, yusar_mats, {}, existing_records)

    # 11. `msh_yusar_surgical_bone_saw_whip` (`R`, `sword`, `blade: [0.07, 0.86]`, Verlet cyber-umbilical `Tassel_0 -> Tassel_0_tip`)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.16, 0.006), (-0.13, 0.024), (-0.09, 0.017), (0.05, 0.018), (0.075, 0.028)], n_seg=22, mat_slot=2)
    add_helical_cord(m, -0.11, 0.045, 0.0185, 0.0185, 8.0, 0.0030, mat_slot=1, n_steps=30)
    add_swept_tube(m, [(0.0, -0.10, 0.014), (0.0, -0.05, 0.055), (0.0, 0.03, 0.058), (0.0, 0.07, 0.028)], [(0.007, 0.009)] * 4, mat_slot=1, n_seg=12)
    m.add_box((0.0, 0.072, 0.010), (0.024, 0.030, 0.042), mat_slot=1, bevel=0.004)  # Pale-gold surgical drive housing
    add_lathe_z(m, [(-0.028, 0.022), (0.028, 0.022)], n_seg=16, mat_slot=0, offset=(0.0, 0.84, 0.01), flute_amp=0.18, flute_freq=8)
    add_fullered_blade(
        m,
        [(0.0, 0.09, 0.0), (0.0, 0.34, 0.004), (0.0, 0.62, 0.008), (0.0, 0.860, 0.0)],
        widths=[0.032, 0.034, 0.030, 0.014],
        thicks=[0.009, 0.0085, 0.0075, 0.004],
        edge_dir=(0.0, 0.0, 1.0), mat_blade=0, mat_fuller=4, double_edged=False,
    )
    for kt in range(12):
        yt = 0.14 + kt * 0.058
        m.add_box((0.0, yt, 0.036), (0.0035, 0.014, 0.012), mat_slot=0, bevel=0.001)
    m_u1, m_u2 = gnat.NativePropMesh(), gnat.NativePropMesh()
    add_swept_tube(m_u1, [(0.0, 0.0, 0.0), (0.0, -0.01, 0.14)], [(0.009, 0.009)] * 2, mat_slot=2, n_seg=10, flute_amp=0.18, flute_freq=6, twist_rad=16.0)
    add_swept_tube(m_u2, [(0.0, 0.0, 0.0), (0.0, 0.01, 0.15)], [(0.008, 0.008), (0.004, 0.004)], mat_slot=1, n_seg=10)
    built["msh_yusar_surgical_bone_saw_whip"] = export_sculpted_prop_glb(
        "msh_yusar_surgical_bone_saw_whip", m, yusar_mats, {}, existing_records,
        tassel_spec=((0.0, -0.155, 0.0), 0.140, 0.150, m_u1, m_u2),
    )

    # 12. `msh_lich_voltaic_phylactery_crozier` (`R`, `spear`, `blade: [0.86, 1.26]`)
    lich_mats = [
        {"color": "#9ca4b0", "metallic": 0.95, "roughness": 0.22, "library": "metal.steel.brushed"},
        {"color": "#d48344", "metallic": 0.95, "roughness": 0.20, "library": "metal.bronze.cast"},
        {"color": "#1c2028", "metallic": 0.20, "roughness": 0.30, "pattern": "ancients/glyph-band", "pat_mix": 0.55},
        {"color": "#64f5ff", "metallic": 0.04, "roughness": 0.10, "emissive": "#64f5ff", "emissive_energy": 2.9, "relief": ""},
    ]
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.703, 0.005), (-0.64, 0.022), (-0.58, 0.017), (0.84, 0.018), (0.89, 0.028)], n_seg=20, mat_slot=0)
    add_helical_cord(m, 0.20, 0.60, 0.019, 0.019, 10.0, 0.0032, mat_slot=2, n_steps=32)
    # Coiled copper-busbar bishop's crozier volute (`y = 0.89 .. 1.257`) + suspended glowing cranial phylactery core
    vol_pts = []
    for k in range(22):
        t = k / 21.0
        ang = -0.5 * math.pi + t * 2.35 * math.pi
        rad = 0.145 * (1.0 - 0.58 * t)
        vol_pts.append((0.0, 1.09 + math.sin(ang) * rad, 0.02 + math.cos(ang) * rad))
    add_swept_tube(m, vol_pts, [(0.013, 0.017)] * len(vol_pts), mat_slot=1, n_seg=14, flute_amp=0.12, flute_freq=6)
    add_lathe_y(m, [(1.02, 0.005), (1.055, 0.038), (1.095, 0.044), (1.135, 0.034), (1.155, 0.005)], n_seg=20, mat_slot=3, offset=(0.0, 0.0, 0.02))
    built["msh_lich_voltaic_phylactery_crozier"] = export_sculpted_prop_glb("msh_lich_voltaic_phylactery_crozier", m, lich_mats, {}, existing_records)

    # 13. `msh_ancient_pneumatic_harpoon_rifle` (`R`, `rifle`, `grip: "trigger"`, `+Z` barrel)
    m = gnat.NativePropMesh()
    add_swept_tube(
        m,
        [(0.0, -0.088, -0.380), (0.0, -0.048, -0.22), (0.0, -0.010, -0.06), (0.0, 0.024, 0.18), (0.0, 0.028, 0.48)],
        [(0.022, 0.050), (0.019, 0.036), (0.020, 0.028), (0.022, 0.026), (0.018, 0.020)],
        mat_slot=2, n_seg=18,
    )
    add_lathe_z(m, [(-0.04, 0.020), (0.58, 0.018), (0.68, 0.022), (0.685, 0.012)], n_seg=22, mat_slot=0, offset=(0.0, 0.058, 0.0))
    # Under-slung titanium air tank + clamping bands + optical rangefinder + protruding barbed harpoon shaft (`z -> 0.870`)
    add_lathe_z(m, [(0.08, 0.006), (0.12, 0.026), (0.48, 0.026), (0.52, 0.006)], n_seg=20, mat_slot=1, offset=(0.0, 0.014, 0.0))
    for zb_a in (0.18, 0.32, 0.45):
        add_lathe_z(m, [(zb_a - 0.012, 0.029), (zb_a, 0.031), (zb_a + 0.012, 0.029)], n_seg=18, mat_slot=0, offset=(0.0, 0.036, 0.0))
    add_lathe_z(m, [(0.02, 0.012), (0.16, 0.012), (0.17, 0.014)], n_seg=16, mat_slot=0, offset=(0.0, 0.092, 0.0))
    add_lathe_z(m, [(0.66, 0.007), (0.81, 0.007), (0.83, 0.016), (0.870, 0.002)], n_seg=14, mat_slot=0, offset=(0.0, 0.058, 0.0))
    add_lathe_z(m, [(0.02, 0.014), (0.04, 0.014)], n_seg=14, mat_slot=3, offset=(0.024, 0.054, 0.0))
    add_swept_tube(m, [(0.0, 0.008, -0.05), (0.0, -0.040, 0.0), (0.0, 0.016, 0.055)], [(0.005, 0.007)] * 3, mat_slot=0, n_seg=12)
    built["msh_ancient_pneumatic_harpoon_rifle"] = export_sculpted_prop_glb("msh_ancient_pneumatic_harpoon_rifle", m, lich_mats, {}, existing_records)

    # --- Valley Mutants Shared Palette ---
    mut_mats = [
        {"color": "#646970", "metallic": 0.90, "roughness": 0.38, "library": "metal.steel.hammered"},
        {"color": "#9b8e74", "metallic": 0.00, "roughness": 0.54, "library": "armor.osteoderm.scute", "relief": "salamander_scute"},
        {"color": "#5e402a", "metallic": 0.00, "roughness": 0.68, "library": "leather.cuir_bouilli"},
        {"color": "#74ff62", "metallic": 0.04, "roughness": 0.14, "emissive": "#62f250", "emissive_energy": 2.5, "relief": ""},
        {"color": "#4ce4ff", "metallic": 0.04, "roughness": 0.12, "emissive": "#4ce4ff", "emissive_energy": 2.8, "relief": ""},
    ]

    # 14. `msh_mutant_biogel_cleaver` (`R`, `axe`, `blade: [0.34, 0.74]`)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.16, 0.005), (-0.13, 0.024), (-0.09, 0.017), (0.34, 0.019), (0.72, 0.020), (0.744, 0.008)], n_seg=18, mat_slot=0)
    add_helical_cord(m, -0.10, 0.28, 0.019, 0.019, 9.0, 0.0034, mat_slot=2, n_steps=28)
    add_fullered_blade(
        m,
        [(0.0, 0.34, 0.055), (0.0, 0.46, 0.115), (0.0, 0.60, 0.135), (0.0, 0.735, 0.110)],
        widths=[0.028, 0.058, 0.068, 0.042],
        thicks=[0.010, 0.013, 0.013, 0.008],
        edge_dir=(0.0, 0.0, 1.0), mat_blade=0, mat_fuller=3, double_edged=False,
    )
    m.add_box((0.0, 0.54, 0.028), (0.018, 0.14, 0.036), mat_slot=1, bevel=0.005)
    built["msh_mutant_biogel_cleaver"] = export_sculpted_prop_glb("msh_mutant_biogel_cleaver", m, mut_mats, {}, existing_records)

    # 15. `msh_mutant_biogel_spine_lobber` (`R`, `rifle`, `grip: "trigger"`, `+Z` barrel)
    m = gnat.NativePropMesh()
    add_swept_tube(
        m,
        [(0.0, -0.088, -0.380), (0.0, -0.048, -0.22), (0.0, -0.010, -0.06), (0.0, 0.026, 0.18), (0.0, 0.030, 0.44)],
        [(0.022, 0.050), (0.020, 0.038), (0.020, 0.028), (0.024, 0.028), (0.020, 0.024)],
        mat_slot=1, n_seg=18,
    )
    add_helical_cord(m, 0.12, 0.42, 0.028, 0.030, 6.0, 0.0036, mat_slot=2, n_steps=24, axis="z", offset=(0.0, 0.050, 0.0))
    add_lathe_z(m, [(-0.04, 0.026), (0.52, 0.025), (0.68, 0.034), (0.710, 0.024)], n_seg=22, mat_slot=0, offset=(0.0, 0.058, 0.0), flute_amp=0.08, flute_freq=8)
    add_lathe_z(m, [(0.08, 0.006), (0.13, 0.032), (0.34, 0.032), (0.39, 0.006)], n_seg=20, mat_slot=3, offset=(0.028, 0.048, 0.0))
    add_swept_tube(m, [(0.028, 0.048, 0.39), (0.022, 0.058, 0.48), (0.0, 0.058, 0.54)], [(0.007, 0.007)] * 3, mat_slot=3, n_seg=10)
    add_swept_tube(m, [(0.0, 0.008, -0.05), (0.0, -0.040, 0.0), (0.0, 0.016, 0.055)], [(0.005, 0.007)] * 3, mat_slot=0, n_seg=12)
    built["msh_mutant_biogel_spine_lobber"] = export_sculpted_prop_glb("msh_mutant_biogel_spine_lobber", m, mut_mats, {}, existing_records)

    # 16. `msh_mutant_rc6_starlight_censer_staff` (`R`, `spear`, `blade: [0.88, 1.24]`, Verlet `Tassel_0 -> Tassel_0_tip`)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.68, 0.005), (-0.62, 0.021), (-0.56, 0.017), (0.88, 0.018), (0.94, 0.028)], n_seg=20, mat_slot=0)
    add_helical_cord(m, 0.20, 0.58, 0.019, 0.019, 9.0, 0.0032, mat_slot=2, n_steps=30)
    # RC-6 parabolic dish-horn crown (`y = 0.96 .. 1.24`) + Verlet Cherenkov censer
    add_lathe_z(m, [(-0.04, 0.016), (0.0, 0.068), (0.045, 0.118), (0.052, 0.112), (0.008, 0.024)], n_seg=24, mat_slot=0, offset=(0.0, 1.10, 0.0))
    add_lathe_z(m, [(0.005, 0.005), (0.045, 0.022), (0.075, 0.004)], n_seg=16, mat_slot=4, offset=(0.0, 1.10, 0.0))
    m.add_blade([(1.16, 0.0, 0.016, 0.008), (1.240, 0.0, 0.002, 0.002)], mat_slot=0)
    m_rc1, m_rc2 = gnat.NativePropMesh(), gnat.NativePropMesh()
    add_swept_tube(m_rc1, [(0.0, 0.0, 0.0), (0.0, 0.0, 0.135)], [(0.006, 0.006)] * 2, mat_slot=0, n_seg=8, flute_amp=0.22, flute_freq=4, twist_rad=14.0)
    add_lathe_z(m_rc2, [(0.0, 0.008), (0.045, 0.046), (0.090, 0.052), (0.135, 0.012)], n_seg=20, mat_slot=4, flute_amp=0.08, flute_freq=8)
    built["msh_mutant_rc6_starlight_censer_staff"] = export_sculpted_prop_glb(
        "msh_mutant_rc6_starlight_censer_staff", m, mut_mats, {}, existing_records,
        tassel_spec=((0.0, 0.95, 0.045), 0.135, 0.135, m_rc1, m_rc2),
    )

    # --- Eternal State Doctrinal 0%-RED Palette ---
    etn_mats = [
        {"color": "#141416", "metallic": 0.00, "roughness": 0.18, "relief": "watered_fluted"},  # State-Black urushi
        {"color": "#7da88b", "metallic": 0.00, "roughness": 0.16, "relief": "watered_fluted"},  # Lux jade-celadon porcelain
        {"color": "#dfb038", "metallic": 0.96, "roughness": 0.19, "library": "metal.gold", "relief": "watered_fluted"},
        {"color": "#d87a38", "metallic": 0.93, "roughness": 0.23, "library": "metal.bronze.cast"},
        {"color": "#d8dee6", "metallic": 0.96, "roughness": 0.15, "library": "metal.steel.brushed", "relief": "watered_fluted"},
        {"custom_band_fn": band_eternian_doctrinal(("power", "shield", "loop"), scheme="garment_gold", bg_hex="#1a4d54", trim_hex="#dfb038", with_closed_eye=True)},
    ]

    # 17. `msh_eternian_sanctum_tanegashima` (`R`, `rifle`, `grip: "trigger"`, `+Z` barrel, STRICT 0% RED!)
    m = gnat.NativePropMesh()
    add_swept_tube(
        m,
        [(0.0, -0.092, -0.330), (0.0, -0.055, -0.20), (0.0, -0.015, -0.06), (0.0, 0.025, 0.18), (0.0, 0.032, 0.56), (0.0, 0.035, 0.78)],
        [(0.020, 0.046), (0.019, 0.038), (0.018, 0.026), (0.018, 0.022), (0.016, 0.018), (0.014, 0.015)],
        mat_slot=0, n_seg=18,
    )
    add_lathe_z(m, [(-0.03, 0.018), (0.34, 0.0165), (0.68, 0.015), (0.92, 0.0145), (0.943, 0.020), (0.936, 0.011)], n_seg=16, mat_slot=4, offset=(0.0, 0.055, 0.0), flute_amp=0.05, flute_freq=8)
    for zb_e, ms_e in ((0.14, 5), (0.38, 1), (0.62, 2), (0.82, 3)):
        add_lathe_z(m, [(zb_e - 0.020, 0.020), (zb_e, 0.022), (zb_e + 0.020, 0.020)], n_seg=20, mat_slot=ms_e, offset=(0.0, 0.055, 0.0))
    add_swept_tube(m, [(0.020, 0.050, -0.02), (0.022, 0.086, 0.02), (0.020, 0.068, 0.05)], [(0.005, 0.007)] * 3, mat_slot=2, n_seg=10)
    add_swept_tube(m, [(0.0, 0.008, -0.05), (0.0, -0.040, 0.0), (0.0, 0.016, 0.055)], [(0.005, 0.007)] * 3, mat_slot=2, n_seg=12)
    built["msh_eternian_sanctum_tanegashima"] = export_sculpted_prop_glb("msh_eternian_sanctum_tanegashima", m, etn_mats, {}, existing_records)

    # 18. `msh_eternian_porcelain_monk_spade` (`R`, `spear`, `blade: [0.94, 1.222]`, STRICT 0% RED — replaces old 21%-red file!)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.62, 0.018), (0.92, 0.0185), (0.96, 0.028)], n_seg=22, mat_slot=0)
    add_helical_cord(m, 0.22, 0.62, 0.020, 0.020, 10.0, 0.0032, mat_slot=5, n_steps=32)
    for yr_c in (-0.58, -0.18, 0.22, 0.63, 0.90):
        add_lathe_y(m, [(yr_c - 0.016, 0.022), (yr_c, 0.025), (yr_c + 0.016, 0.022)], n_seg=22, mat_slot=(1 if abs(yr_c) < 0.7 else 2))
    # Song/Ming flat flared monk-spade shovel head (`y = 0.95 .. 1.222`) + `-Y` crescent moon horn (`y = -0.758 .. -0.62`)
    add_fullered_blade(
        m,
        [(0.0, 0.95, 0.0), (0.0, 1.05, 0.0), (0.0, 1.16, 0.0), (0.0, 1.222, 0.0)],
        widths=[0.036, 0.078, 0.118, 0.136],
        thicks=[0.012, 0.010, 0.008, 0.004],
        edge_dir=(0.0, 0.0, 1.0), mat_blade=4, mat_fuller=1, double_edged=True,
    )
    add_sculpted_closed_eye_boss(m, 0.0, 0.98, 0.0, 0.034, mat_rim=2, mat_face=1, mat_slit=0, axis="x")
    cres_pts = [(0.0, -0.758 + 0.11 * (u * u), u * 0.125) for u in np.linspace(-1.0, 1.0, 13)]
    add_swept_tube(m, cres_pts, [(0.006, 0.016)] * len(cres_pts), mat_slot=4, n_seg=12)
    built["msh_eternian_porcelain_monk_spade"] = export_sculpted_prop_glb(
        "msh_eternian_porcelain_monk_spade", m, etn_mats, {}, existing_records,
        extra_copy_glb_name="etn_fixed_monk_spade.glb",
    )

    # 19 & 20. `msh_eternian_naginata` & `msh_eternian_yari` (Owner-curated Meshy meshes upgraded to 1K 3-map JPEG Q95 PBR + 0% RED!)
    built["msh_eternian_naginata"] = upgrade_meshy_eternian_prop_1k_pbr(
        "msh_eternian_naginata", OUT_PROPS_DIR / "etn_fixed_naginata.glb", existing_records, extra_copy_glb_name="etn_fixed_naginata.glb"
    )
    built["msh_eternian_yari"] = upgrade_meshy_eternian_prop_1k_pbr(
        "msh_eternian_yari", OUT_PROPS_DIR / "etn_fixed_yari.glb", existing_records, extra_copy_glb_name="etn_fixed_yari.glb"
    )

    # 21. `cut_circle_lichen_scraper` (`R`, `tool`, Cut Tin-Bronze Mirror-Rock Chisel & Circlelichen Harvester Pouch)
    cut_mats = [
        {"color": "#cc8c42", "metallic": 0.93, "roughness": 0.24, "library": "metal.bronze.cast"},
        {"color": "#6e4628", "metallic": 0.00, "roughness": 0.62, "library": "leather.cuir_bouilli"},
        {"color": "#82a86e", "metallic": 0.00, "roughness": 0.68, "library": "bark.birch.lichen"},
        {"color": "#486b72", "metallic": 0.00, "roughness": 0.56, "pattern": "geomancers/circuit-strata-trim", "pat_mix": 0.52},
    ]
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.20, 0.005), (-0.17, 0.022), (-0.13, 0.016), (0.08, 0.017), (0.11, 0.024)], n_seg=22, mat_slot=1)
    add_helical_cord(m, -0.12, 0.07, 0.018, 0.018, 8.0, 0.003, mat_slot=3, n_steps=28)
    add_fullered_blade(
        m,
        [(0.0, 0.11, 0.0), (0.0, 0.18, 0.008), (0.0, 0.24, 0.018), (0.0, 0.270, 0.026)],
        widths=[0.020, 0.032, 0.044, 0.048],
        thicks=[0.009, 0.008, 0.006, 0.002],
        edge_dir=(0.0, 0.0, 1.0), mat_blade=0, mat_fuller=2, double_edged=True,
    )
    add_lathe_y(m, [(-0.15, 0.006), (-0.11, 0.034), (-0.05, 0.036), (-0.02, 0.012)], n_seg=18, mat_slot=1, offset=(0.0, 0.0, 0.052))
    add_lathe_y(m, [(-0.055, 0.010), (-0.035, 0.028), (-0.020, 0.008)], n_seg=16, mat_slot=2, offset=(0.0, 0.0, 0.052))
    built["cut_circle_lichen_scraper"] = export_sculpted_prop_glb("cut_circle_lichen_scraper", m, cut_mats, {}, existing_records)

    return built


# ===========================================================================================================
# 5. BUILD 17 NET-NEW DECO-GOTHIC / QING-SONG DOCTRINAL ARMS (STRICT 0% RED, 100% CLOSED EYES, 0% SUN-RAYS)
# ===========================================================================================================

def build_net_new_17_arms(existing_records: Dict[str, Dict[str, Any]]) -> Dict[str, Dict[str, Any]]:
    built: Dict[str, Dict[str, Any]] = {}

    sanctum_gold_mats = [
        {"color": "#141416", "metallic": 0.00, "roughness": 0.18, "relief": "watered_fluted"},       # 0: State Black urushi
        {"color": "#7da88b", "metallic": 0.00, "roughness": 0.16, "relief": "watered_fluted"},       # 1: Lux celadon porcelain
        {"color": "#dfb038", "metallic": 0.96, "roughness": 0.19, "library": "metal.gold"},          # 2: 24k Heirs' gold
        {"color": "#d87a38", "metallic": 0.93, "roughness": 0.23, "library": "metal.bronze.cast"},   # 3: Bronze-orange
        {"color": "#d8dee6", "metallic": 0.96, "roughness": 0.15, "library": "metal.steel.brushed"}, # 4: Brushed steel/silver
        {"custom_band_fn": band_eternian_doctrinal(("power", "shield", "loop"), scheme="garment_gold", bg_hex="#1a4d54", trim_hex="#dfb038", with_closed_eye=True)},
        {"color": "#6ff2ff", "metallic": 0.04, "roughness": 0.10, "emissive": "#6ff2ff", "emissive_energy": 2.7, "relief": ""},
    ]

    censor_white_mats = [
        {"color": "#141416", "metallic": 0.00, "roughness": 0.20, "relief": "watered_fluted"},
        {"color": "#646c76", "metallic": 0.92, "roughness": 0.34, "library": "metal.lead.sheet"},
        {"color": "#d6dde5", "metallic": 0.95, "roughness": 0.18, "library": "metal.steel.brushed"},
        {"color": "#7da88b", "metallic": 0.00, "roughness": 0.17, "relief": "watered_fluted"},
        {"custom_band_fn": band_eternian_doctrinal(("office:eye", "stop", "loop"), scheme="garment_white", bg_hex="#141416", trim_hex="#d6dde5", with_closed_eye=True)},
        {"color": "#6ff2ff", "metallic": 0.04, "roughness": 0.11, "emissive": "#6ff2ff", "emissive_energy": 2.5, "relief": ""},
    ]

    # 22. `etn_calling_tuning_stave` (`R`, `spear`, Deco-stepped Calling acoustic tuning-fork resonator stave)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.68, 0.005), (-0.62, 0.022), (-0.56, 0.017), (0.78, 0.018), (0.84, 0.032)], n_seg=22, mat_slot=0, flute_amp=0.04, flute_freq=8)
    add_helical_cord(m, 0.20, 0.62, 0.019, 0.019, 10.0, 0.0032, mat_slot=5, n_steps=32)
    for st_i, (sy, hw_p) in enumerate(((0.855, 0.052), (0.885, 0.042), (0.915, 0.034))):
        m.add_box((0.0, sy, 0.0), (0.022 - 0.002 * st_i, 0.014, hw_p), mat_slot=(2 if st_i % 2 == 0 else 1), bevel=0.003)
    add_sculpted_closed_eye_boss(m, 0.0, 0.885, 0.0, 0.032, mat_rim=2, mat_face=1, mat_slit=0, axis="x")
    # Twin parallel Deco acoustic tuning-fork prongs (`y = 0.92 .. 1.30`) + `#6ff2ff` Calling harmonic bridge
    for sgn_z in (-1.0, 1.0):
        add_swept_tube(
            m,
            [(0.0, 0.915, sgn_z * 0.026), (0.0, 0.98, sgn_z * 0.058), (0.0, 1.18, sgn_z * 0.058), (0.0, 1.300, sgn_z * 0.052)],
            [(0.012, 0.014), (0.011, 0.014), (0.010, 0.013), (0.005, 0.008)],
            mat_slot=4, n_seg=14,
        )
    add_lathe_y(m, [(0.98, 0.005), (1.08, 0.016), (1.18, 0.005)], n_seg=16, mat_slot=6)
    built["etn_calling_tuning_stave"] = export_sculpted_prop_glb(
        "etn_calling_tuning_stave", m, sanctum_gold_mats,
        {
            "label": "Eternian Calling-Resonator Deco Tuning-Fork Stave",
            "hand": "R", "kind": "spear", "grip": "fist",
            "support": [0.0, 0.24, 0.0, 0.0, 0.62, 0.0], "blade": [0.82, 1.30],
            "people": "eternian", "culture_label": "Eternians", "subset": "Doctrinal Sanctum Arms",
        },
        existing_records,
    )

    # 23. `etn_withdrawn_screen_stave` (`R`, `spear`, pierced Song/Deco screen plaque stave + Verlet celadon veil)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.68, 0.005), (-0.62, 0.021), (-0.56, 0.017), (0.80, 0.0175), (0.85, 0.026)], n_seg=22, mat_slot=0)
    add_helical_cord(m, 0.20, 0.60, 0.019, 0.019, 9.0, 0.0032, mat_slot=1, n_steps=30)
    # Pierced Song/Deco lattice screen head (`y = 0.86 .. 1.26`) with closed-eye medallion
    m.add_box((0.0, 1.04, 0.0), (0.012, 0.16, 0.092), mat_slot=5, bevel=0.004)
    for sz_r in (-0.088, 0.088):
        m.add_box((0.0, 1.04, sz_r), (0.016, 0.17, 0.012), mat_slot=2, bevel=0.003)
    for sy_r in (0.875, 1.205):
        m.add_box((0.0, sy_r, 0.0), (0.016, 0.014, 0.102), mat_slot=2, bevel=0.003)
    add_sculpted_closed_eye_boss(m, 0.0, 1.04, 0.0, 0.052, mat_rim=2, mat_face=1, mat_slit=0, axis="x")
    m.add_blade([(1.21, 0.0, 0.020, 0.008), (1.265, 0.0, 0.003, 0.003)], mat_slot=2)
    t1_ws, t2_ws = _make_verlet_pennant(0.150, 0.185, 1, 2, hw=0.036)
    built["etn_withdrawn_screen_stave"] = export_sculpted_prop_glb(
        "etn_withdrawn_screen_stave", m, sanctum_gold_mats,
        {
            "label": "Withdrawn Heir's Pierced Celadon-Screen Ceremonial Stave",
            "hand": "R", "kind": "spear", "grip": "fist",
            "support": [0.0, 0.22, 0.0, 0.0, 0.60, 0.0], "blade": [0.85, 1.265],
            "people": "eternian", "culture_label": "Eternians", "subset": "Doctrinal Sanctum Arms",
        },
        existing_records, tassel_spec=((0.0, 0.865, -0.092), 0.150, 0.185, t1_ws, t2_ws),
    )

    # 24. `etn_sanctum_jian` (`R`, `sword`, `sheath: "etn_sanctum_jian_sheath"`, canonical Song-Qing straight Jian)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.145, 0.005), (-0.122, 0.026), (-0.095, 0.016), (0.058, 0.0165), (0.076, 0.022)], n_seg=24, mat_slot=0, scale_xz=(0.74, 1.15))
    add_helical_cord(m, -0.090, 0.052, 0.0135, 0.020, 8.0, 0.0030, mat_slot=2, n_steps=30)
    add_lathe_y(m, [(-0.155, 0.004), (-0.132, 0.024), (-0.115, 0.012)], n_seg=16, mat_slot=1)  # Faceted Lux celadon pommel
    # Stepped Song-Deco cloud-wing guard (`y = 0.072 .. 0.098`)
    add_swept_tube(m, [(0.0, 0.096, -0.068), (0.0, 0.078, -0.032), (0.0, 0.084, 0.0), (0.0, 0.078, 0.032), (0.0, 0.096, 0.068)], [(0.008, 0.010), (0.013, 0.018), (0.016, 0.022), (0.013, 0.018), (0.008, 0.010)], mat_slot=2, n_seg=14)
    add_fullered_blade(
        m,
        [(0.0, 0.088, 0.0), (0.0, 0.28, 0.0), (0.0, 0.50, 0.0), (0.0, 0.72, 0.0), (0.0, 0.83, 0.0), (0.0, 0.880, 0.0)],
        widths=[0.028, 0.026, 0.024, 0.020, 0.013, 0.002],
        thicks=[0.009, 0.0082, 0.0074, 0.0062, 0.0042, 0.0015],
        edge_dir=(0.0, 0.0, 1.0), mat_blade=4, mat_fuller=5, double_edged=True,
    )
    built["etn_sanctum_jian"] = export_sculpted_prop_glb(
        "etn_sanctum_jian", m, sanctum_gold_mats,
        {
            "label": "Sanctum Celadon-Jade & Gilded Deco-Song Straight Jian",
            "hand": "R", "kind": "sword", "grip": "fist",
            "sheath": "etn_sanctum_jian_sheath", "blade": [0.088, 0.880],
            "people": "eternian", "culture_label": "Eternians", "subset": "Doctrinal Sanctum Arms",
        },
        existing_records,
    )

    # 25. `etn_sanctum_jian_sheath` (`L`, `sheath`, `for_weapon: "etn_sanctum_jian"`)
    m = gnat.NativePropMesh()
    add_swept_tube(
        m,
        [(0.0, 0.048, 0.0), (0.0, -0.14, 0.0), (0.0, -0.36, 0.0), (0.0, -0.58, 0.0), (0.0, -0.71, 0.0), (0.0, -0.76, 0.0)],
        [(0.014, 0.032), (0.0135, 0.030), (0.013, 0.028), (0.012, 0.025), (0.010, 0.018), (0.005, 0.008)],
        mat_slot=0, n_seg=24,
    )
    add_helical_cord(m, -0.46, -0.12, 0.015, 0.031, 8.0, 0.0028, mat_slot=2, n_steps=34, n_seg=10)
    for yb_j, hb_j, ms_j in ((0.022, 0.032, 2), (-0.16, 0.028, 1), (-0.34, 0.075, 5), (-0.70, 0.052, 2)):
        m.add_box((0.0, yb_j, 0.0), (0.0155, hb_j, 0.033), mat_slot=ms_j, bevel=0.003)
    for yr_r in (-0.12, -0.44):
        r_pts = [(0.0, yr_r + math.sin(2.0 * math.pi * k / 14.0) * 0.018, -0.040 + math.cos(2.0 * math.pi * k / 14.0) * 0.018) for k in range(15)]
        add_swept_tube(m, r_pts, [(0.004, 0.004)] * len(r_pts), mat_slot=2, n_seg=8, cap_ends=False)
    built["etn_sanctum_jian_sheath"] = export_sculpted_prop_glb(
        "etn_sanctum_jian_sheath", m, sanctum_gold_mats,
        {
            "label": "Sanctum State-Black Urushi & Celadon Jian Scabbard",
            "hand": "L", "kind": "sheath", "grip": "fist",
            "for_weapon": "etn_sanctum_jian",
            "people": "eternian", "culture_label": "Eternians", "subset": "Doctrinal Sanctum Arms",
        },
        existing_records,
    )

    # 26. `etn_stepped_pier_halberd` (`R`, `spear`, Song *Ji* / Deco stepped-pier halberd + Verlet pennant)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.70, 0.005), (-0.63, 0.022), (-0.56, 0.0175), (0.80, 0.018), (0.86, 0.028)], n_seg=22, mat_slot=0)
    add_helical_cord(m, 0.22, 0.68, 0.019, 0.019, 10.0, 0.0032, mat_slot=5, n_steps=32)
    add_fullered_blade(
        m,
        [(0.0, 0.86, 0.0), (0.0, 1.06, 0.0), (0.0, 1.24, 0.0), (0.0, 1.360, 0.0)],
        widths=[0.024, 0.032, 0.020, 0.002],
        thicks=[0.011, 0.010, 0.007, 0.002],
        edge_dir=(0.0, 0.0, 1.0), mat_blade=4, mat_fuller=2, double_edged=True,
    )
    # Deco stepped-pier crescent axe wing on `+Z` + bronze-orange counter-pier on `-Z`
    add_fullered_blade(
        m,
        [(0.0, 0.84, 0.095), (0.0, 0.94, 0.138), (0.0, 1.06, 0.138), (0.0, 1.16, 0.095)],
        widths=[0.018, 0.046, 0.046, 0.018],
        thicks=[0.006, 0.010, 0.010, 0.006],
        edge_dir=(0.0, 0.0, 1.0), mat_blade=4, mat_fuller=1, double_edged=False,
    )
    for sy_st in (0.90, 1.10):
        m.add_box((0.0, sy_st, 0.055), (0.012, 0.016, 0.052), mat_slot=2, bevel=0.003)
    m.add_box((0.0, 0.99, -0.048), (0.012, 0.042, 0.040), mat_slot=3, bevel=0.003)
    t1_ph, t2_ph = _make_verlet_pennant(0.145, 0.180, 5, 2, hw=0.032)
    built["etn_stepped_pier_halberd"] = export_sculpted_prop_glb(
        "etn_stepped_pier_halberd", m, sanctum_gold_mats,
        {
            "label": "Sanctum Deco Stepped-Pier Crescent Ji Halberd",
            "hand": "R", "kind": "spear", "grip": "fist",
            "support": [0.0, 0.25, 0.0, 0.0, 0.68, 0.0], "blade": [0.82, 1.36],
            "people": "eternian", "culture_label": "Eternians", "subset": "Doctrinal Sanctum Arms",
        },
        existing_records, tassel_spec=((0.0, 0.82, -0.028), 0.145, 0.180, t1_ph, t2_ph),
    )

    # 27. `etn_alabaster_tracery_pavise` (`L`, `shield`, `low_turn: 90`, Deco-Gothic alabaster & onyx tracery pavise)
    pav_mats = [
        {"color": "#f2efe6", "metallic": 0.00, "roughness": 0.22, "library": "stone.marble.white", "relief": "watered_fluted"},
        {"color": "#141416", "metallic": 0.00, "roughness": 0.18, "relief": "watered_fluted"},
        {"color": "#dfb038", "metallic": 0.96, "roughness": 0.19, "library": "metal.gold"},
        {"color": "#7da88b", "metallic": 0.00, "roughness": 0.16, "relief": "watered_fluted"},
        {"custom_band_fn": band_eternian_doctrinal(("shield", "power", "loop"), scheme="garment_gold", bg_hex="#f2efe6", trim_hex="#dfb038", with_closed_eye=True)},
    ]
    m = gnat.NativePropMesh()
    add_curved_panel_grid(m, hw=0.28, hh=0.52, z_front=0.038, camber_z=0.046, thick=0.014, mat_front=4, mat_back=1, nx=16, ny=22)
    for sx_a in (-0.275, 0.275):
        m.add_box((sx_a, 0.0, 0.042), (0.016, 0.522, 0.018), mat_slot=1, bevel=0.003)
    for sy_a in (-0.515, 0.515):
        m.add_box((0.0, sy_a, 0.042), (0.282, 0.016, 0.018), mat_slot=2, bevel=0.003)
    # Sculpted 3D Deco-Gothic pointed-arch stone tracery ribs + closed-eye boss
    arch_l = [(-0.22, -0.44, 0.068), (-0.20, 0.18, 0.072), (-0.10, 0.38, 0.068), (0.0, 0.46, 0.062)]
    arch_r = [(0.22, -0.44, 0.068), (0.20, 0.18, 0.072), (0.10, 0.38, 0.068), (0.0, 0.46, 0.062)]
    add_swept_tube(m, arch_l, [(0.012, 0.014)] * 4, mat_slot=0, n_seg=10)
    add_swept_tube(m, arch_r, [(0.012, 0.014)] * 4, mat_slot=0, n_seg=10)
    add_sculpted_closed_eye_boss(m, 0.0, 0.08, 0.082, 0.085, mat_rim=2, mat_face=3, mat_slit=1, axis="z")
    add_shield_rear_grip(m, 0.040, mat_bar=2, mat_strap=1)
    apply_shield_left_hand_basis(m)
    built["etn_alabaster_tracery_pavise"] = export_sculpted_prop_glb(
        "etn_alabaster_tracery_pavise", m, pav_mats,
        {
            "label": "Sanctum Alabaster, Onyx & Closed-Eye Deco-Tracery Pavise",
            "hand": "L", "kind": "shield", "grip": "fist", "low_turn": 90,
            "people": "eternian", "culture_label": "Eternians", "subset": "Doctrinal Sanctum Arms",
        },
        existing_records,
    )

    # 28. `etn_censor_iron_mace` (`R`, `mace`, Song/Ming Censorate 8-flanged Deco pillar mace w/ closed-eye medallions)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.18, 0.005), (-0.15, 0.025), (-0.12, 0.017), (0.46, 0.018), (0.50, 0.028)], n_seg=22, mat_slot=0)
    add_helical_cord(m, -0.10, 0.28, 0.0185, 0.0185, 9.0, 0.0032, mat_slot=4, n_steps=30)
    # 8-flanged Deco architectural mace head (`y = 0.50 .. 0.78`)
    add_lathe_y(m, [(0.50, 0.026), (0.54, 0.056), (0.64, 0.062), (0.74, 0.052), (0.780, 0.012)], n_seg=24, mat_slot=2, flute_amp=0.22, flute_freq=8)
    add_sculpted_closed_eye_boss(m, 0.0, 0.64, 0.0, 0.036, mat_rim=2, mat_face=3, mat_slit=0, axis="x")
    built["etn_censor_iron_mace"] = export_sculpted_prop_glb(
        "etn_censor_iron_mace", m, censor_white_mats,
        {
            "label": "Censorate Eight-Flanged Black-Iron & Celadon Guadui Mace",
            "hand": "R", "kind": "mace", "grip": "fist",
            "support": [0.0, -0.10, 0.0, 0.0, 0.26, 0.0], "blade": [0.48, 0.78],
            "people": "eternian", "culture_label": "Eternians", "subset": "Doctrinal Sanctum Arms",
        },
        existing_records,
    )

    # 29. `etn_clock_escapement_rod` (`R`, `mace`, Su Song / Art-Deco Horological Escapement Rod)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.20, 0.005), (-0.17, 0.024), (-0.14, 0.0165), (0.52, 0.0175), (0.56, 0.026)], n_seg=22, mat_slot=0)
    add_helical_cord(m, -0.12, 0.30, 0.018, 0.018, 8.0, 0.0030, mat_slot=5, n_steps=28)
    # Precision 12-tooth brass/gold escapement wheel (`y_center = 0.68`) + anchor pallet fork + cyan quartz timing vial (`y -> 0.84`)
    add_lathe_x_ring = [(0.0, 0.68 + math.sin(2.0 * math.pi * k / 24.0) * 0.088, math.cos(2.0 * math.pi * k / 24.0) * 0.088) for k in range(25)]
    add_swept_tube(m, add_lathe_x_ring, [(0.010, 0.014)] * len(add_lathe_x_ring), mat_slot=2, n_seg=12, cap_ends=False, flute_amp=0.18, flute_freq=12)
    for ka in range(6):
        ang = math.pi * ka / 3.0
        add_swept_tube(m, [(0.0, 0.68 - math.sin(ang) * 0.082, -math.cos(ang) * 0.082), (0.0, 0.68 + math.sin(ang) * 0.082, math.cos(ang) * 0.082)], [(0.005, 0.007)] * 2, mat_slot=3, n_seg=8)
    add_lathe_y(m, [(0.64, 0.005), (0.68, 0.026), (0.72, 0.005)], n_seg=18, mat_slot=6)
    add_swept_tube(m, [(0.0, 0.77, -0.065), (0.0, 0.81, 0.0), (0.0, 0.77, 0.065)], [(0.008, 0.010), (0.014, 0.018), (0.008, 0.010)], mat_slot=4, n_seg=12)
    m.add_blade([(0.80, 0.0, 0.016, 0.008), (0.845, 0.0, 0.003, 0.003)], mat_slot=2)
    built["etn_clock_escapement_rod"] = export_sculpted_prop_glb(
        "etn_clock_escapement_rod", m, sanctum_gold_mats,
        {
            "label": "Horological Bureau Brass Escapement-Wheel & Quartz Rod",
            "hand": "R", "kind": "mace", "grip": "fist",
            "support": [0.0, -0.12, 0.0, 0.0, 0.28, 0.0], "blade": [0.54, 0.845],
            "people": "eternian", "culture_label": "Eternians", "subset": "Doctrinal Sanctum Arms",
        },
        existing_records,
    )

    # 30. `etn_canal_peidao` (`R`, `scimitar`, `sheath: "etn_canal_peidao_sheath"`, Qing-Song Yanmaodao/Peidao, +Z convex edge!)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.135, 0.005), (-0.115, 0.024), (-0.085, 0.016), (0.058, 0.0165), (0.072, 0.021)], n_seg=22, mat_slot=0, scale_xz=(0.76, 1.15))
    add_helical_cord(m, -0.082, 0.052, 0.014, 0.020, 8.0, 0.0030, mat_slot=5, n_steps=30)
    # Round pierced Song/Ming disc guard (`panhushou`) at `y = 0.075`
    add_lathe_y(m, [(0.070, 0.046), (0.076, 0.048), (0.082, 0.044)], n_seg=24, mat_slot=3, scale_xz=(0.82, 1.05), flute_amp=0.06, flute_freq=8)
    add_fullered_blade(
        m,
        [(0.0, 0.082, 0.0), (0.0, 0.28, 0.004), (0.0, 0.50, 0.014), (0.0, 0.68, 0.024), (0.0, 0.79, 0.014), (0.0, 0.840, -0.008)],
        widths=[0.028, 0.029, 0.032, 0.035, 0.026, 0.003],
        thicks=[0.0085, 0.0082, 0.0076, 0.0066, 0.0048, 0.0015],
        edge_dir=(0.0, 0.0, 1.0), mat_blade=4, mat_fuller=5, double_edged=False,
    )
    built["etn_canal_peidao"] = export_sculpted_prop_glb(
        "etn_canal_peidao", m, sanctum_gold_mats,
        {
            "label": "Grand Canal Watch Teal-Corded Yanmaodao Peidao Sabre",
            "hand": "R", "kind": "scimitar", "grip": "fist",
            "sheath": "etn_canal_peidao_sheath", "blade": [0.082, 0.840],
            "people": "eternian", "culture_label": "Eternians", "subset": "Doctrinal Sanctum Arms",
        },
        existing_records,
    )

    # 31. `etn_canal_peidao_sheath` (`L`, `sheath`, `for_weapon: "etn_canal_peidao"`, +Z gentle curve)
    m = gnat.NativePropMesh()
    add_swept_tube(
        m,
        [(0.0, 0.046, 0.0), (0.0, -0.15, 0.004), (0.0, -0.38, 0.014), (0.0, -0.58, 0.024), (0.0, -0.71, 0.016), (0.0, -0.745, 0.006)],
        [(0.014, 0.032), (0.014, 0.032), (0.0135, 0.033), (0.013, 0.034), (0.011, 0.024), (0.006, 0.010)],
        mat_slot=0, n_seg=24,
    )
    add_helical_cord(m, -0.42, -0.14, 0.015, 0.033, 7.0, 0.0030, mat_slot=5, n_steps=32, n_seg=10, offset=(0.0, 0.0, 0.008))
    for yb_p, zc_p, ms_p in ((0.020, 0.0, 3), (-0.16, 0.004, 2), (-0.34, 0.012, 5), (-0.69, 0.016, 3)):
        m.add_box((0.0, yb_p, zc_p), (0.0155, 0.032, 0.035), mat_slot=ms_p, bevel=0.003)
    add_swept_tube(m, [(0.0, -0.16, -0.038), (0.0, -0.25, -0.048), (0.0, -0.34, -0.032)], [(0.005, 0.006)] * 3, mat_slot=3, n_seg=10)
    built["etn_canal_peidao_sheath"] = export_sculpted_prop_glb(
        "etn_canal_peidao_sheath", m, sanctum_gold_mats,
        {
            "label": "Grand Canal Watch Twin-Suspension Peidao Scabbard",
            "hand": "L", "kind": "sheath", "grip": "fist",
            "for_weapon": "etn_canal_peidao",
            "people": "eternian", "culture_label": "Eternians", "subset": "Doctrinal Sanctum Arms",
        },
        existing_records,
    )

    # 32. `etn_closed_eye_hex_shield` (`L`, `shield`, `low_turn: 90`, hexagonal Sutar-Pira closed-eye shield, 0% sun-rays!)
    m = gnat.NativePropMesh()
    n_hex = 6
    hex_rings = [(0.002, 0.108, 1), (0.105, 0.095, 2), (0.115, 0.088, 5), (0.315, 0.056, 5), (0.325, 0.054, 2), (0.365, 0.042, 0)]
    for si_h in range(len(hex_rings) - 1):
        r0_h, z0_h, m_f = hex_rings[si_h]
        r1_h, z1_h, _ = hex_rings[si_h + 1]
        for is_b, dz_b, ms_u in ((False, 0.0, m_f), (True, -0.013, 0)):
            gs = np.zeros((2, n_hex + 1, 3), dtype=np.float32)
            uvs = np.zeros((2, n_hex + 1, 2), dtype=np.float32)
            uv2s = np.zeros((2, n_hex + 1, 2), dtype=np.float32)
            for ri_s, (rv, zv) in enumerate(((r0_h, z0_h), (r1_h, z1_h))):
                for cj_s in range(n_hex + 1):
                    ang = (cj_s % n_hex) * (2.0 * math.pi / n_hex) + math.pi / 6.0
                    gs[ri_s, cj_s] = (math.cos(ang) * rv * 0.88, math.sin(ang) * rv * 1.16, zv + dz_b)
                    uvs[ri_s, cj_s] = (cj_s / float(n_hex), rv / 0.365)
                    uv2s[ri_s, cj_s] = (0.0, 2.0 * (rv / 0.365) - 1.0)
            m._append_grid(gs, uvs, ms_u, flip=(not is_b), uv2s=uv2s)
    # 6 perimeter Deco-gold rim mouldings around the hexagon (strictly perimeter, ZERO sun-rays!)
    hex_rim_pts = [
        (math.cos((k % 6) * math.pi / 3.0 + math.pi / 6.0) * 0.362 * 0.88,
         math.sin((k % 6) * math.pi / 3.0 + math.pi / 6.0) * 0.362 * 1.16, 0.042)
        for k in range(7)
    ]
    add_swept_tube(m, hex_rim_pts, [(0.011, 0.013)] * 7, mat_slot=2, n_seg=12, cap_ends=False)
    hex_in_pts = [
        (math.cos((k % 6) * math.pi / 3.0 + math.pi / 6.0) * 0.22 * 0.88,
         math.sin((k % 6) * math.pi / 3.0 + math.pi / 6.0) * 0.22 * 1.16, 0.072)
        for k in range(7)
    ]
    add_swept_tube(m, hex_in_pts, [(0.007, 0.009)] * 7, mat_slot=1, n_seg=10, cap_ends=False)
    add_sculpted_closed_eye_boss(m, 0.0, 0.0, 0.094, 0.102, mat_rim=2, mat_face=1, mat_slit=0, axis="z")
    add_shield_rear_grip(m, 0.040, mat_bar=2, mat_strap=0)
    apply_shield_left_hand_basis(m)
    built["etn_closed_eye_hex_shield"] = export_sculpted_prop_glb(
        "etn_closed_eye_hex_shield", m, sanctum_gold_mats,
        {
            "label": "Sanctum Hexagonal Closed-Eye Sutar-Pira Enamel Shield",
            "hand": "L", "kind": "shield", "grip": "fist", "low_turn": 90,
            "people": "eternian", "culture_label": "Eternians", "subset": "Doctrinal Sanctum Arms",
        },
        existing_records,
    )

    # 33. `etn_porcelain_oculus_buckler` (`L`, `shield`, `low_turn: 90`, Lux celadon & white porcelain closed-eye buckler)
    m = gnat.NativePropMesh()
    n_bk = 32
    bk_rings = [(0.002, 0.096, 1), (0.078, 0.086, 2), (0.085, 0.080, 1), (0.195, 0.056, 5), (0.235, 0.048, 3), (0.258, 0.040, 2)]
    for si_b in range(len(bk_rings) - 1):
        r0_b, z0_b, m_f = bk_rings[si_b]
        r1_b, z1_b, _ = bk_rings[si_b + 1]
        for is_b, dz_b, ms_u in ((False, 0.0, m_f), (True, -0.011, 0)):
            gs = np.zeros((2, n_bk + 1, 3), dtype=np.float32)
            uvs = np.zeros((2, n_bk + 1, 2), dtype=np.float32)
            uv2s = np.zeros((2, n_bk + 1, 2), dtype=np.float32)
            for ri_s, (rv, zv) in enumerate(((r0_b, z0_b), (r1_b, z1_b))):
                for cj_s in range(n_bk + 1):
                    ang = (cj_s % n_bk) * (2.0 * math.pi / n_bk)
                    gs[ri_s, cj_s] = (math.cos(ang) * rv, math.sin(ang) * rv, zv + dz_b)
                    uvs[ri_s, cj_s] = (cj_s / float(n_bk), rv / 0.258)
                    uv2s[ri_s, cj_s] = (0.0, 2.0 * (rv / 0.258) - 1.0)
            m._append_grid(gs, uvs, ms_u, flip=(not is_b), uv2s=uv2s)
    add_sculpted_closed_eye_boss(m, 0.0, 0.0, 0.082, 0.076, mat_rim=2, mat_face=1, mat_slit=0, axis="z")
    add_shield_rear_grip(m, 0.040, mat_bar=3, mat_strap=0)
    apply_shield_left_hand_basis(m)
    built["etn_porcelain_oculus_buckler"] = export_sculpted_prop_glb(
        "etn_porcelain_oculus_buckler", m, sanctum_gold_mats,
        {
            "label": "Lux Celadon & White-Porcelain Closed-Oculus Parry Buckler",
            "hand": "L", "kind": "shield", "grip": "fist", "low_turn": 90,
            "people": "eternian", "culture_label": "Eternians", "subset": "Doctrinal Sanctum Arms",
        },
        existing_records,
    )

    # 34. `etn_valley_null_lance` (`R`, `spear`, Valley Containment Null-Field Grounding Lance)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.70, 0.005), (-0.64, 0.022), (-0.58, 0.018), (0.78, 0.019), (0.84, 0.030)], n_seg=20, mat_slot=1)
    add_helical_cord(m, 0.20, 0.66, 0.020, 0.020, 10.0, 0.0034, mat_slot=4, n_steps=32)
    # 3 hexagonal celadon-porcelain & lead grounding toroids (`y = 0.86, 0.94, 1.02`) + tri-bladed containment spike (`y -> 1.38`)
    for yt_n in (0.86, 0.94, 1.02):
        add_lathe_y(m, [(yt_n - 0.022, 0.022), (yt_n, 0.054), (yt_n + 0.022, 0.022)], n_seg=6, mat_slot=3)
        add_lathe_y(m, [(yt_n + 0.020, 0.026), (yt_n + 0.028, 0.026)], n_seg=16, mat_slot=5)
    add_fullered_blade(
        m,
        [(0.0, 1.05, 0.0), (0.0, 1.18, 0.0), (0.0, 1.30, 0.0), (0.0, 1.380, 0.0)],
        widths=[0.026, 0.030, 0.018, 0.002],
        thicks=[0.022, 0.020, 0.012, 0.002],
        edge_dir=(0.0, 0.0, 1.0), mat_blade=2, mat_fuller=1, double_edged=True,
    )
    built["etn_valley_null_lance"] = export_sculpted_prop_glb(
        "etn_valley_null_lance", m, censor_white_mats,
        {
            "label": "Valley Cordon Lead-Clad & Porcelain Null-Grounding Lance",
            "hand": "R", "kind": "spear", "grip": "fist",
            "support": [0.0, 0.24, 0.0, 0.0, 0.66, 0.0], "blade": [0.84, 1.38],
            "people": "eternian", "culture_label": "Eternians", "subset": "Valley Cordon & Quarantine Arms",
        },
        existing_records,
    )

    # 35. `etn_quarantine_lead_mantlet` (`L`, `shield`, `low_turn: 90`, Cordon Lead-Sheathed Mantlet w/ celadon glass port)
    m = gnat.NativePropMesh()
    add_curved_panel_grid(
        m, hw=0.31, hh=0.50, z_front=0.038, camber_z=0.036, thick=0.015, mat_front=4, mat_back=1,
        window_hole=(-0.15, 0.15, 0.23, 0.36),
    )
    m.add_box((0.0, 0.295, 0.056), (0.148, 0.064, 0.005), mat_slot=3, bevel=0.002)  # Thick leaded Lux celadon viewing pane
    for sy_w in (0.23, 0.36):
        m.add_box((0.0, sy_w, 0.064), (0.17, 0.014, 0.016), mat_slot=2, bevel=0.003)
    for sx_m in (-0.305, 0.305):
        m.add_box((sx_m, 0.0, 0.042), (0.016, 0.502, 0.018), mat_slot=1, bevel=0.003)
    add_shield_rear_grip(m, 0.040, mat_bar=2, mat_strap=0)
    apply_shield_left_hand_basis(m)
    built["etn_quarantine_lead_mantlet"] = export_sculpted_prop_glb(
        "etn_quarantine_lead_mantlet", m, censor_white_mats,
        {
            "label": "Valley Quarantine Lead-Sheathed & Celadon-Port Mantlet",
            "hand": "L", "kind": "shield", "grip": "fist", "low_turn": 90,
            "people": "eternian", "culture_label": "Eternians", "subset": "Valley Cordon & Quarantine Arms",
        },
        existing_records,
    )

    # 36. `etn_song_repeating_crossbow` (`R`, `crossbow`, `grip: "trigger"`, `+Z` prod, Song *Zhuge Nu* top magazine hopper!)
    m = gnat.NativePropMesh()
    add_swept_tube(
        m,
        [(0.0, -0.035, -0.340), (0.0, 0.010, -0.18), (0.0, 0.030, 0.0), (0.0, 0.038, 0.24), (0.0, 0.042, 0.48)],
        [(0.020, 0.046), (0.019, 0.036), (0.020, 0.028), (0.019, 0.026), (0.017, 0.022)],
        mat_slot=0, n_seg=16,
    )
    # Iconic rectangular top bolt-magazine hopper (`z = -0.02 .. +0.34, y = 0.06 .. 0.165`) + hinged cocking lever!
    m.add_box((0.0, 0.112, 0.16), (0.032, 0.052, 0.18), mat_slot=5, bevel=0.004)
    m.add_box((0.0, 0.164, 0.16), (0.035, 0.008, 0.185), mat_slot=2, bevel=0.003)
    add_swept_tube(m, [(0.0, 0.125, -0.02), (0.0, 0.165, -0.18), (0.0, 0.145, -0.28)], [(0.012, 0.016), (0.010, 0.014), (0.012, 0.014)], mat_slot=3, n_seg=12)
    # Laminated steel/horn prod at `+Z` (`x = -0.33 .. +0.33`) + bowstring + protruding bolt tip (`z -> 0.54`)
    prod_pts = [(-0.33, 0.045, 0.24), (-0.20, 0.045, 0.39), (0.0, 0.045, 0.46), (0.20, 0.045, 0.39), (0.33, 0.045, 0.24)]
    add_swept_tube(m, prod_pts, [(0.008, 0.015), (0.012, 0.022), (0.016, 0.028), (0.012, 0.022), (0.008, 0.015)], mat_slot=3, n_seg=14)
    add_swept_tube(m, [(-0.326, 0.052, 0.24), (0.0, 0.056, 0.08), (0.326, 0.052, 0.24)], [(0.0028, 0.0028)] * 3, mat_slot=1, n_seg=8)
    add_helical_cord(m, 0.08, 0.32, 0.022, 0.028, 6.0, 0.0030, mat_slot=2, n_steps=24, axis="z", offset=(0.0, 0.036, 0.0))
    for kb in range(3):
        add_lathe_z(m, [(0.34, 0.0045), (0.50, 0.0045), (0.540, 0.001)], n_seg=10, mat_slot=4, offset=(0.0, 0.068 + kb * 0.018, 0.0))
    add_swept_tube(m, [(0.0, 0.016, -0.045), (0.0, -0.038, 0.0), (0.0, 0.022, 0.048)], [(0.005, 0.007)] * 3, mat_slot=2, n_seg=10)
    built["etn_song_repeating_crossbow"] = export_sculpted_prop_glb(
        "etn_song_repeating_crossbow", m, sanctum_gold_mats,
        {
            "label": "Song-Sanctum Urushi & Bronze Top-Magazine Repeating Crossbow",
            "hand": "R", "kind": "crossbow", "grip": "trigger",
            "support": [0.0, 0.05, 0.14, 0.0, 0.05, 0.38],
            "stock": [0.0, 0.0, -0.06, 0.0, 0.0, -0.34, 0.045, 0.02, 0.06],
            "people": "eternian", "culture_label": "Eternians", "subset": "Doctrinal Sanctum Arms",
        },
        existing_records,
    )

    # 37. `etn_farside_octopus_gaff` (`R`, `spear`, Farside kelp-lacquered & sea-bronze twin-barbed octopus gaff)
    farside_mats = [
        {"color": "#163d3a", "metallic": 0.00, "roughness": 0.22, "library": "bark.kelp.stipe", "relief": "watered_fluted"},
        {"color": "#d87a38", "metallic": 0.93, "roughness": 0.24, "library": "metal.bronze.cast"},
        {"color": "#1f3f7a", "metallic": 0.00, "roughness": 0.64, "library": "fibre.rope.twist"},
        {"custom_band_fn": band_eternian_doctrinal(("~cama", "fish", "sea"), scheme="garment_gold", bg_hex="#1a4d54", trim_hex="#d87a38", with_closed_eye=False)},
        {"color": "#eae6da", "metallic": 0.00, "roughness": 0.28, "relief": "watered_fluted"},
    ]
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.66, 0.005), (-0.60, 0.021), (-0.54, 0.017), (0.80, 0.0175), (0.86, 0.026)], n_seg=20, mat_slot=0)
    add_helical_cord(m, 0.18, 0.58, 0.019, 0.019, 10.0, 0.0034, mat_slot=2, n_steps=32)
    m.add_box((0.0, 0.72, 0.0), (0.020, 0.065, 0.022), mat_slot=3, bevel=0.003)
    m.add_blade([(0.86, 0.0, 0.022, 0.010), (1.08, 0.0, 0.018, 0.008), (1.240, 0.0, 0.002, 0.002)], mat_slot=1)
    # Twin recurved pelagic bronze octopus gaff hooks (`+Z` and `-Z`)
    for sgn_g, yg_top in ((1.0, 1.06), (-1.0, 0.98)):
        add_swept_tube(
            m,
            [(0.0, 0.88, 0.0), (0.0, yg_top, sgn_g * 0.095), (0.0, yg_top - 0.07, sgn_g * 0.125), (0.0, yg_top - 0.12, sgn_g * 0.085)],
            [(0.013, 0.015), (0.010, 0.012), (0.008, 0.010), (0.002, 0.003)],
            mat_slot=1, n_seg=12,
        )
    m_fg1, m_fg2 = gnat.NativePropMesh(), gnat.NativePropMesh()
    add_swept_tube(m_fg1, [(0.0, 0.0, 0.0), (0.0, 0.0, 0.12)], [(0.005, 0.005)] * 2, mat_slot=2, n_seg=8)
    add_lathe_z(m_fg2, [(0.0, 0.006), (0.04, 0.032), (0.09, 0.032), (0.12, 0.006)], n_seg=16, mat_slot=4)  # Sea-ivory float
    built["etn_farside_octopus_gaff"] = export_sculpted_prop_glb(
        "etn_farside_octopus_gaff", m, farside_mats,
        {
            "label": "Farside Kelp-Lacquered & Sea-Bronze Twin-Barbed Octopus Gaff",
            "hand": "R", "kind": "spear", "grip": "fist",
            "support": [0.0, 0.20, 0.0, 0.0, 0.56, 0.0], "blade": [0.80, 1.24],
            "people": "eternian", "culture_label": "Farside & Farport", "subset": "Maritime & Overseas Arms",
        },
        existing_records, tassel_spec=((0.0, -0.60, 0.0), 0.120, 0.120, m_fg1, m_fg2),
    )

    # 38. `etn_farport_seal_pike` (`R`, `spear`, Farport Harbour-Master's Customs & Quarantine Seal Pike)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.68, 0.005), (-0.62, 0.022), (-0.56, 0.0175), (0.82, 0.018), (0.88, 0.028)], n_seg=22, mat_slot=0)
    add_helical_cord(m, 0.22, 0.64, 0.019, 0.019, 10.0, 0.0032, mat_slot=1, n_steps=32)
    add_fullered_blade(
        m,
        [(0.0, 0.88, 0.0), (0.0, 1.04, 0.0), (0.0, 1.20, 0.0), (0.0, 1.340, 0.0)],
        widths=[0.026, 0.042, 0.028, 0.002],
        thicks=[0.011, 0.012, 0.008, 0.002],
        edge_dir=(0.0, 0.0, 1.0), mat_blade=4, mat_fuller=2, double_edged=True,
    )
    # Boat-fending hook on `+Z` + Verlet octagonal bronze customs seal pennant
    add_swept_tube(m, [(0.0, 0.89, 0.012), (0.0, 0.96, 0.092), (0.0, 0.90, 0.122)], [(0.012, 0.015), (0.009, 0.012), (0.003, 0.004)], mat_slot=3, n_seg=12)
    t1_fp, t2_fp = _make_verlet_pennant(0.140, 0.170, 5, 3, hw=0.032)
    built["etn_farport_seal_pike"] = export_sculpted_prop_glb(
        "etn_farport_seal_pike", m, sanctum_gold_mats,
        {
            "label": "Farport Harbour-Master's Celadon & Bronze Customs Seal Pike",
            "hand": "R", "kind": "spear", "grip": "fist",
            "support": [0.0, 0.24, 0.0, 0.0, 0.64, 0.0], "blade": [0.84, 1.34],
            "people": "eternian", "culture_label": "Farside & Farport", "subset": "Maritime & Overseas Arms",
        },
        existing_records, tassel_spec=((0.0, 0.86, -0.028), 0.140, 0.170, t1_fp, t2_fp),
    )

    return built


# ===========================================================================================================
# 6. BUILD 6 NET-NEW PROGRESSIVE `Sip_*` / `Bite_*` EDIBLES & 8 TOOLS (STRICT DOCTRINAL COMPLIANCE)
# ===========================================================================================================

def build_net_new_14_edibles_and_tools(existing_records: Dict[str, Dict[str, Any]]) -> Dict[str, Dict[str, Any]]:
    built: Dict[str, Dict[str, Any]] = {}

    # -------------------------------------------------------------------------------------------------------
    # 39. `etn_celadon_tea_cup` (`R`, `upright: [0, 1, 0]`, Lux jade-celadon Song tea bowl + `Sip_0..2`)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    gx = 0.024
    cup_prof = [
        (-0.048, 0.003), (-0.046, 0.024), (-0.036, 0.022), (-0.020, 0.038),
        (0.018, 0.052), (0.058, 0.058), (0.064, 0.060), (0.065, 0.054),
        (0.025, 0.046), (-0.012, 0.030), (-0.024, 0.003),
    ]
    add_lathe_y(m, cup_prof, n_seg=32, mat_slot=0, offset=(gx, 0.0, 0.0), flute_amp=0.025, flute_freq=12)
    add_lathe_y(m, [(0.058, 0.059), (0.065, 0.061), (0.066, 0.055)], n_seg=32, mat_slot=1, offset=(gx, 0.0, 0.0))
    add_lathe_y(m, [(0.012, 0.0525), (0.038, 0.0565)], n_seg=32, mat_slot=2, offset=(gx, 0.0, 0.0))
    sip_tea = []
    for sk_i, (snm, sy_l, sr_l) in enumerate((("Sip_0", 0.054, 0.052), ("Sip_1", 0.034, 0.047), ("Sip_2", 0.012, 0.039))):
        sm = gnat.NativePropMesh()
        add_lathe_y(sm, [(-0.002, 0.002), (0.0, sr_l), (0.003, 0.002)], n_seg=24, mat_slot=3)
        sip_tea.append((snm, sm, (gx, sy_l, 0.0), {"stage": sk_i, "edible": "drink"}))
    built["etn_celadon_tea_cup"] = export_sculpted_prop_glb(
        "etn_celadon_tea_cup", m,
        [
            {"color": "#7da88b", "metallic": 0.00, "roughness": 0.15, "relief": "watered_fluted"},
            {"color": "#dfb038", "metallic": 0.95, "roughness": 0.19, "library": "metal.gold"},
            {"custom_band_fn": band_eternian_doctrinal(("cup", "loop"), scheme="garment_gold", bg_hex="#7da88b", trim_hex="#dfb038", with_closed_eye=False)},
            {"color": "#649658", "metallic": 0.02, "roughness": 0.08, "relief": ""},
        ],
        {
            "label": "Lux Crackle-Glazed Jade-Celadon & Gold-Rimmed Steamed Tea Cup",
            "hand": "R", "kind": "cup", "grip": "wide",
            "upright": [0, 1, 0], "point": [0.072, 0.065, -0.037],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "people": "eternian", "culture_label": "Eternians", "subset": "Eternian Feast & Civic Props",
        },
        existing_records, stage_nodes=sip_tea, marker_nodes=[("Sip_Pos", (0.072, 0.065, -0.037), {"socket": "Sip_Pos"})],
    )

    # -------------------------------------------------------------------------------------------------------
    # 40. `etn_tone_champagne_flute` (`R`, `upright: [0, 1, 0]`, Art-Deco faceted Tone champagne flute + `Sip_0..2`)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    fx = 0.020
    flute_prof = [
        (-0.095, 0.003), (-0.093, 0.036), (-0.086, 0.032), (-0.075, 0.007),
        (-0.015, 0.0065), (0.005, 0.018), (0.055, 0.028), (0.125, 0.030),
        (0.142, 0.031), (0.143, 0.027), (0.060, 0.024), (0.012, 0.012), (0.005, 0.002),
    ]
    add_lathe_y(m, flute_prof, n_seg=16, mat_slot=0, offset=(fx, 0.0, 0.0), flute_amp=0.04, flute_freq=8)
    for yg_f, rg_f in ((-0.089, 0.035), (-0.010, 0.011), (0.138, 0.0315)):
        add_lathe_y(m, [(yg_f - 0.004, rg_f), (yg_f + 0.004, rg_f)], n_seg=20, mat_slot=1, offset=(fx, 0.0, 0.0))
    sip_flute = []
    for sk_i, (snm, sy_l, sr_l) in enumerate((("Sip_0", 0.122, 0.026), ("Sip_1", 0.086, 0.025), ("Sip_2", 0.048, 0.022))):
        sm = gnat.NativePropMesh()
        add_lathe_y(sm, [(-0.022, 0.004), (0.0, sr_l), (0.003, 0.002)], n_seg=20, mat_slot=2)
        sip_flute.append((snm, sm, (fx, sy_l, 0.0), {"stage": sk_i, "edible": "drink"}))
    built["etn_tone_champagne_flute"] = export_sculpted_prop_glb(
        "etn_tone_champagne_flute", m,
        [
            {"color": "#e8f2ee", "metallic": 0.05, "roughness": 0.09, "relief": "watered_fluted"},
            {"color": "#dfb038", "metallic": 0.96, "roughness": 0.18, "library": "metal.gold"},
            {"color": "#ebd47a", "metallic": 0.04, "roughness": 0.08, "relief": ""},
        ],
        {
            "label": "Art-Deco Faceted Crystal & Gilded Tone Sparkling Champagne Flute",
            "hand": "R", "kind": "cup", "grip": "fist",
            "upright": [0, 1, 0], "point": [0.045, 0.142, -0.019],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "people": "eternian", "culture_label": "Eternians", "subset": "Eternian Feast & Civic Props",
        },
        existing_records, stage_nodes=sip_flute, marker_nodes=[("Sip_Pos", (0.045, 0.142, -0.019), {"socket": "Sip_Pos"})],
    )

    # -------------------------------------------------------------------------------------------------------
    # 41. `etn_steamed_rice_bun` (`R`, progressive `Bite_0..2` Song pleated white steamed *baozi* rice bun)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    # Bamboo-leaf & mulberry-paper steaming coaster held in fist (`y = -0.045 .. +0.022`)
    add_lathe_y(m, [(-0.045, 0.004), (-0.038, 0.028), (-0.010, 0.048), (0.022, 0.054), (0.024, 0.048), (-0.015, 0.004)], n_seg=24, mat_slot=0, flute_amp=0.05, flute_freq=8)
    bun_bites = []
    for bi, (bnm, yc, rh) in enumerate((("Bite_0", 0.072, 0.048), ("Bite_1", 0.052, 0.044), ("Bite_2", 0.034, 0.038))):
        bm = gnat.NativePropMesh()
        add_lathe_y(bm, [(0.010, 0.024), (yc - 0.018, rh), (yc + 0.012, rh * 0.86), (yc + 0.026, 0.004)], n_seg=28, mat_slot=1, flute_amp=0.06, flute_freq=16)
        if bi > 0:
            add_lathe_y(bm, [(yc + 0.006, 0.004), (yc + 0.016, rh * 0.56), (yc + 0.022, 0.003)], n_seg=18, mat_slot=2)
        bun_bites.append((bnm, bm, (0.0, 0.0, 0.0), {"stage": bi, "edible": "food"}))
    built["etn_steamed_rice_bun"] = export_sculpted_prop_glb(
        "etn_steamed_rice_bun", m,
        [
            {"color": "#7da88b", "metallic": 0.00, "roughness": 0.62, "library": "straw.plaited"},
            {"color": "#f4f1e8", "metallic": 0.00, "roughness": 0.68, "relief": "pleated_hakama"},
            {"color": "#8b7248", "metallic": 0.00, "roughness": 0.42, "relief": "quilted_kazaghand"},
        ],
        {
            "label": "Sanctum Bamboo-Cupped Pleated Steamed Baozi Rice Bun",
            "hand": "R", "kind": "food", "grip": "fist", "point": [0.038, 0.086, 0.0],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "eternian", "culture_label": "Eternians", "subset": "Eternian Feast & Civic Props",
        },
        existing_records, stage_nodes=bun_bites, marker_nodes=[("Bite_Pos", (0.038, 0.086, 0.0), {"socket": "Bite_Pos"})],
    )

    # -------------------------------------------------------------------------------------------------------
    # 42. `farside_dried_wineweed_kelp_roll` (`R`, progressive `Bite_0..2` Farside pelagic cured wineweed kelp roll)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.085, 0.005), (-0.075, 0.024), (0.035, 0.028), (0.042, 0.024), (-0.020, 0.004)], n_seg=22, mat_slot=0, flute_amp=0.05, flute_freq=7)
    add_helical_cord(m, -0.055, 0.025, 0.027, 0.027, 4.0, 0.0032, mat_slot=1, n_steps=20)
    kelp_bites = []
    for bi, (bnm, y_top) in enumerate((("Bite_0", 0.168), ("Bite_1", 0.118), ("Bite_2", 0.072))):
        bm = gnat.NativePropMesh()
        add_lathe_y(bm, [(0.025, 0.026), (y_top - 0.012, 0.027), (y_top, 0.024), (y_top + 0.003, 0.004)], n_seg=22, mat_slot=2, flute_amp=0.06, flute_freq=8)
        add_lathe_y(bm, [(y_top - 0.002, 0.003), (y_top + 0.004, 0.016), (y_top + 0.007, 0.002)], n_seg=16, mat_slot=3)
        kelp_bites.append((bnm, bm, (0.0, 0.0, 0.0), {"stage": bi, "edible": "food"}))
    built["farside_dried_wineweed_kelp_roll"] = export_sculpted_prop_glb(
        "farside_dried_wineweed_kelp_roll", m,
        [
            {"color": "#d8ceaa", "metallic": 0.00, "roughness": 0.70, "library": "straw.plaited"},
            {"color": "#1f3f7a", "metallic": 0.00, "roughness": 0.66, "library": "fibre.rope.twist"},
            {"color": "#24443c", "metallic": 0.00, "roughness": 0.36, "library": "bark.kelp.stipe"},
            {"color": "#d89a38", "metallic": 0.00, "roughness": 0.42, "relief": "quilted_kazaghand"},
        ],
        {
            "label": "Farside Reed-Bound Dried Wineweed Kelp & Golden Roe Roll",
            "hand": "R", "kind": "food", "grip": "fist", "point": [0.027, 0.163, 0.0],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "eternian", "culture_label": "Farside & Farport", "subset": "Eternian Feast & Civic Props",
        },
        existing_records, stage_nodes=kelp_bites, marker_nodes=[("Bite_Pos", (0.027, 0.163, 0.0), {"socket": "Bite_Pos"})],
    )

    # -------------------------------------------------------------------------------------------------------
    # 43. `hayrant_millet_garlic_skewer` (`R`, progressive `Bite_0..2` toasted highland millet cake & wild garlic, 0% red!)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_swept_tube(m, [(0.0, -0.105 + 0.036 * i, 0.0) for i in range(11)], [(0.005, 0.005)] * 5 + [(0.004, 0.004)] * 5 + [(0.0012, 0.0012)], mat_slot=0, n_seg=12)
    add_lathe_y(m, [(-0.095, 0.004), (-0.082, 0.015), (0.035, 0.015), (0.044, 0.020), (0.050, 0.005)], n_seg=18, mat_slot=0)
    add_helical_cord(m, -0.070, 0.030, 0.016, 0.016, 6.0, 0.003, mat_slot=1, n_steps=22)
    millet_bites = []
    for bi, (bnm, yc) in enumerate((("Bite_0", 0.212), ("Bite_1", 0.144), ("Bite_2", 0.078))):
        bm = gnat.NativePropMesh()
        add_lathe_y(bm, [(yc - 0.024, 0.006), (yc - 0.014, 0.034), (yc + 0.008, 0.034), (yc + 0.018, 0.006)], n_seg=22, mat_slot=2, scale_xz=(0.76, 1.08))
        add_lathe_y(bm, [(yc + 0.014, 0.004), (yc + 0.024, 0.020), (yc + 0.034, 0.004)], n_seg=18, mat_slot=3, flute_amp=0.08, flute_freq=6)
        millet_bites.append((bnm, bm, (0.0, 0.0, 0.0), {"stage": bi, "edible": "food"}))
    built["hayrant_millet_garlic_skewer"] = export_sculpted_prop_glb(
        "hayrant_millet_garlic_skewer", m,
        [
            {"color": "#b88e58", "metallic": 0.00, "roughness": 0.50, "library": "bark.birch"},
            {"color": "#1a4d54", "metallic": 0.00, "roughness": 0.64, "library": "cloth.cotton.coarse"},
            {"color": "#dfc268", "metallic": 0.00, "roughness": 0.48, "relief": "quilted_kazaghand"},
            {"color": "#eee6cf", "metallic": 0.00, "roughness": 0.42, "relief": "pleated_hakama"},
        ],
        {
            "label": "Hayrant Toasted Golden-Millet Cake & Roasted Mountain-Garlic Skewer",
            "hand": "R", "kind": "food", "grip": "fist", "point": [0.026, 0.217, 0.0],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "hayrant", "culture_label": "Hayrant", "subset": "Hayrant Feast & Ritual Props",
        },
        existing_records, stage_nodes=millet_bites, marker_nodes=[("Bite_Pos", (0.026, 0.217, 0.0), {"socket": "Bite_Pos"})],
    )

    # -------------------------------------------------------------------------------------------------------
    # 44. `hayrant_buckwheat_beer_kaen_mug` (`R`, `upright: [0, 1, 0]`, Kaen-rimmed buckwheat beer mug + `Sip_0..2`, 0% red!)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    mx = 0.034
    mug_prof = [
        (-0.082, 0.004), (-0.078, 0.048), (-0.035, 0.052), (0.035, 0.056),
        (0.088, 0.062), (0.106, 0.068), (0.108, 0.058), (0.055, 0.048), (-0.050, 0.042), (-0.058, 0.004),
    ]
    add_lathe_y(m, mug_prof, n_seg=28, mat_slot=0, offset=(mx, 0.0, 0.0), flute_amp=0.06, flute_freq=8)
    add_lathe_y(m, [(-0.015, 0.055), (0.048, 0.058)], n_seg=28, mat_slot=1, offset=(mx, 0.0, 0.0))
    # Rear handle at `x ~ 0` for fist grip + Kaen sculpted wave-ears around rim
    add_swept_tube(m, [(mx - 0.046, -0.052, 0.0), (-0.006, -0.038, 0.0), (-0.006, 0.048, 0.0), (mx - 0.052, 0.068, 0.0)], [(0.011, 0.014)] * 4, mat_slot=2, n_seg=12)
    sip_beer = []
    for sk_i, (snm, sy_l, sr_l) in enumerate((("Sip_0", 0.096, 0.054), ("Sip_1", 0.062, 0.049), ("Sip_2", 0.025, 0.045))):
        sm = gnat.NativePropMesh()
        add_lathe_y(sm, [(-0.003, 0.002), (0.0, sr_l), (0.008, sr_l * 0.72), (0.012, 0.003)], n_seg=22, mat_slot=3, flute_amp=0.06, flute_freq=10)
        sip_beer.append((snm, sm, (mx, sy_l, 0.0), {"stage": sk_i, "edible": "drink"}))
    built["hayrant_buckwheat_beer_kaen_mug"] = export_sculpted_prop_glb(
        "hayrant_buckwheat_beer_kaen_mug", m,
        [
            {"color": "#8c6e48", "metallic": 0.00, "roughness": 0.46, "library": "wood.carved"},
            {"custom_band_fn": band_hayrant_cyber_formline(("~utari", "cup"), with_closed_eye=False)},
            {"color": "#cfd6de", "metallic": 0.94, "roughness": 0.20, "library": "metal.steel.brushed"},
            {"color": "#efe6cc", "metallic": 0.00, "roughness": 0.32, "relief": "quilted_kazaghand"},
        ],
        {
            "label": "Hayrant Kaen-Crested Stoneware & Silver Buckwheat Beer Mug",
            "hand": "R", "kind": "cup", "grip": "fist",
            "upright": [0, 1, 0], "point": [0.089, 0.106, -0.043],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "people": "hayrant", "culture_label": "Hayrant", "subset": "Hayrant Feast & Ritual Props",
        },
        existing_records, stage_nodes=sip_beer, marker_nodes=[("Sip_Pos", (0.089, 0.106, -0.043), {"socket": "Sip_Pos"})],
    )

    # -------------------------------------------------------------------------------------------------------
    # 45. `etn_pneumatic_brass_capsule` (`L`, `upright: [0, 1, 0]`, Sanctum Art-Deco pneumatic dispatch capsule)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.135, 0.006), (-0.125, 0.036), (-0.095, 0.038), (0.095, 0.038), (0.125, 0.036), (0.142, 0.018), (0.148, 0.005)], n_seg=32, mat_slot=0, flute_amp=0.03, flute_freq=12)
    add_lathe_y(m, [(-0.045, 0.039), (0.045, 0.039)], n_seg=32, mat_slot=1)  # Celadon inspection sleeve + Eternian dispatch code
    for yp_r in (-0.105, -0.052, 0.052, 0.105):
        add_lathe_y(m, [(yp_r - 0.010, 0.041), (yp_r, 0.044), (yp_r + 0.010, 0.041)], n_seg=28, mat_slot=(2 if abs(yp_r) > 0.08 else 0))  # Felt/brass pneumatic rings
    built["etn_pneumatic_brass_capsule"] = export_sculpted_prop_glb(
        "etn_pneumatic_brass_capsule", m,
        [
            {"color": "#dfb038", "metallic": 0.95, "roughness": 0.20, "library": "metal.brass"},
            {"custom_band_fn": band_eternian_doctrinal(("office:letter", "#84"), scheme="garment_gold", bg_hex="#7da88b", trim_hex="#dfb038", with_closed_eye=False)},
            {"color": "#141416", "metallic": 0.00, "roughness": 0.68, "library": "cloth.wool.fulled"},
        ],
        {
            "label": "Sanctum Art-Deco Brass & Celadon Pneumatic Dispatch Tube Capsule",
            "hand": "L", "kind": "tool", "grip": "fist", "upright": [0, 1, 0],
            "people": "eternian", "culture_label": "Eternians", "subset": "Eternian Feast & Civic Props",
        },
        existing_records,
    )

    # -------------------------------------------------------------------------------------------------------
    # 46. `etn_mulberry_register_and_brush` (`L`, `upright: [1, 0, 0]`, mulberry census register + `Slot_Brush_0`)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    m.add_box((0.0, 0.005, 0.0), (0.012, 0.145, 0.098), mat_slot=1, bevel=0.004)
    for sy_r in (-0.136, 0.146):
        m.add_box((0.0, sy_r, 0.0), (0.015, 0.010, 0.100), mat_slot=2, bevel=0.003)
    for hy_b in (-0.09, -0.03, 0.03, 0.09):
        add_lathe_y(m, [(hy_b - 0.012, 0.007), (hy_b, 0.009), (hy_b + 0.012, 0.007)], n_seg=18, mat_slot=2, offset=(0.0, 0.0, -0.099))
    # Inscribed mulberry-paper census page on `+X` (`v=0` at top `+Y`, 0% red!)
    g_reg = np.zeros((16, 16, 3), dtype=np.float32)
    uv_reg = np.zeros((16, 16, 2), dtype=np.float32)
    uv2_reg = np.zeros((16, 16, 2), dtype=np.float32)
    for iy, yv in enumerate(np.linspace(-0.122, 0.132, 16)):
        for ix, zv in enumerate(np.linspace(-0.082, 0.082, 16)):
            g_reg[iy, ix] = (0.0135, yv, zv)
            u01 = (zv + 0.082) / 0.164
            v01 = 1.0 - (yv + 0.122) / 0.254
            uv_reg[iy, ix] = (u01, v01)
            uv2_reg[iy, ix] = (2.0 * u01 - 1.0, 2.0 * v01 - 1.0)
    m._append_grid(g_reg, uv_reg, 0, flip=True, uv2s=uv2_reg)

    m_br = gnat.NativePropMesh()
    add_lathe_y(m_br, [(-0.095, 0.003), (-0.075, 0.006), (0.055, 0.0065), (0.072, 0.008), (0.098, 0.0015)], n_seg=22, mat_slot=3)
    add_lathe_y(m_br, [(0.050, 0.007), (0.068, 0.0085)], n_seg=22, mat_slot=2)
    built["etn_mulberry_register_and_brush"] = export_sculpted_prop_glb(
        "etn_mulberry_register_and_brush", m,
        [
            {"custom_band_fn": band_eternian_doctrinal(("paper", "man", "home", "#42"), scheme="garment_gold", bg_hex="#1a4d54", trim_hex="#dfb038", with_closed_eye=False)},
            {"color": "#141416", "metallic": 0.00, "roughness": 0.34, "library": "cloth.velvet"},
            {"color": "#dfb038", "metallic": 0.95, "roughness": 0.20, "library": "metal.gold"},
            {"color": "#7da88b", "metallic": 0.00, "roughness": 0.17, "relief": "watered_fluted"},
        ],
        {
            "label": "Censorate Accordion-Fold Mulberry Census Register & Celadon Brush",
            "hand": "L", "kind": "tool", "grip": "flat", "upright": [1, 0, 0],
            "slots": {"Slot_Brush_0": "etn_celadon_ink_brush"},
            "people": "eternian", "culture_label": "Eternians", "subset": "Eternian Feast & Civic Props",
        },
        existing_records, stage_nodes=[("Slot_Brush_0", m_br, (0.015, 0.005, -0.096), {"slot": "brush_0"})],
    )

    # -------------------------------------------------------------------------------------------------------
    # 47. `lux_pyrometric_glaze_tongs` (`R`, `tool`, Lux Kiln Master's bronze/iron pyrometric celadon test-ring tongs, 0% red!)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    for sgn_t in (-1.0, 1.0):
        arm_pts = [
            (0.0, -0.14, sgn_t * 0.022),
            (0.0, 0.02, sgn_t * 0.016),
            (0.0, 0.18, 0.0),
            (0.0, 0.36, -sgn_t * 0.042),
            (0.0, 0.48, -sgn_t * 0.056),
            (0.0, 0.54, -sgn_t * 0.028),
        ]
        add_swept_tube(m, arm_pts, [(0.008, 0.010)] * 6, mat_slot=(0 if sgn_t > 0 else 1), n_seg=12)
    add_lathe_x_pin = [(xv, 0.18, 0.0) for xv in (-0.016, 0.016)]
    add_swept_tube(m, add_lathe_x_pin, [(0.014, 0.014)] * 2, mat_slot=1, n_seg=14)
    # Kiln-drawn glowing celadon-gold pyrometric test ring held in jaws (`y = 0.52`, 0% red!)
    ring_py = [(0.0, 0.525 + math.sin(2.0 * math.pi * k / 20.0) * 0.032, math.cos(2.0 * math.pi * k / 20.0) * 0.032) for k in range(21)]
    add_swept_tube(m, ring_py, [(0.009, 0.009)] * len(ring_py), mat_slot=2, n_seg=10, cap_ends=False)
    built["lux_pyrometric_glaze_tongs"] = export_sculpted_prop_glb(
        "lux_pyrometric_glaze_tongs", m,
        [
            {"color": "#26282e", "metallic": 0.91, "roughness": 0.34, "library": "metal.steel.hammered"},
            {"color": "#d87a38", "metallic": 0.93, "roughness": 0.23, "library": "metal.bronze.cast"},
            {"color": "#7da88b", "metallic": 0.00, "roughness": 0.14, "emissive": "#6ff2ff", "emissive_energy": 1.6, "relief": "watered_fluted"},
        ],
        {
            "label": "Lux Imperial Kiln Bronze & Iron Pyrometric Celadon Glaze Tongs",
            "hand": "R", "kind": "tool", "grip": "fist", "blade": [0.18, 0.56],
            "people": "eternian", "culture_label": "Lux & Eternians", "subset": "Eternian Feast & Civic Props",
        },
        existing_records,
    )

    # -------------------------------------------------------------------------------------------------------
    # 48. `hayrant_shaved_willow_inau` (`R`, `tool`, Hayrant sacred *Inau* shaved-willow wand, 0% red!)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.18, 0.004), (-0.15, 0.016), (0.34, 0.015), (0.52, 0.012), (0.54, 0.004)], n_seg=20, mat_slot=0)
    add_helical_cord(m, -0.09, 0.09, 0.0165, 0.0165, 7.0, 0.0030, mat_slot=1, n_steps=26)
    add_lathe_y(m, [(0.24, 0.017), (0.28, 0.019), (0.31, 0.017)], n_seg=20, mat_slot=2)
    # 8 cascading spiral shaved-willow curls fanning around the crown (`y = 0.26 .. 0.52`)
    for kc in range(8):
        ang0 = 2.0 * math.pi * kc / 8.0
        curl_pts = []
        for s_i in range(9):
            u = s_i / 8.0
            ang = ang0 + u * 1.8
            rad = 0.014 + 0.068 * math.sin(u * math.pi * 0.85)
            curl_pts.append((math.cos(ang) * rad, 0.48 - u * 0.22, math.sin(ang) * rad))
        add_swept_tube(m, curl_pts, [(0.003, 0.012)] * 9, mat_slot=3, n_seg=8)
    built["hayrant_shaved_willow_inau"] = export_sculpted_prop_glb(
        "hayrant_shaved_willow_inau", m,
        [
            {"color": "#e6dcc4", "metallic": 0.00, "roughness": 0.54, "library": "wood.softwood"},
            {"custom_band_fn": band_hayrant_cyber_formline(("~utari", "tree"), with_closed_eye=False)},
            {"color": "#d4dbe3", "metallic": 0.94, "roughness": 0.20, "library": "metal.steel.brushed"},
            {"color": "#f2ead6", "metallic": 0.00, "roughness": 0.58, "relief": "pleated_hakama"},
        ],
        {
            "label": "Hayrant Sacred Shaved-Willow Inau Prayer Wand",
            "hand": "R", "kind": "tool", "grip": "fist",
            "people": "hayrant", "culture_label": "Hayrant", "subset": "Hayrant Feast & Ritual Props",
        },
        existing_records,
    )

    # --- Battered Isle Anti-Sanctum Inversion Palette (`0` closed-eye masks, `0` Heirs' gold!) ---
    battered_mats = [
        {"color": "#b8c2c8", "metallic": 0.95, "roughness": 0.19, "library": "metal.steel.brushed", "relief": "watered_fluted"},  # Rustproof cupronickel!
        {"color": "#283e66", "metallic": 0.00, "roughness": 0.66, "library": "fibre.rope.twist"},                                 # Washed indigo cord!
        {"color": "#584638", "metallic": 0.00, "roughness": 0.56, "library": "wood.weathered_brown_planks"},                      # Sea-oak driftwood
        {"color": "#8e9aa2", "metallic": 0.91, "roughness": 0.34, "library": "metal.steel.hammered"},                             # Riveted nickel-steel
    ]

    # 49. `battered_cupronickel_cutlass` (`R`, `scimitar`, rustproof `#b8c2c8` cupronickel cutlass, +Z convex edge, 0% gold!)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.115, 0.005), (-0.095, 0.023), (-0.068, 0.016), (0.052, 0.0165), (0.066, 0.021)], n_seg=22, mat_slot=2, scale_xz=(0.76, 1.15))
    add_helical_cord(m, -0.068, 0.048, 0.014, 0.020, 8.0, 0.0032, mat_slot=1, n_steps=30)
    # Swept rustproof cupronickel half-basket shell guard protecting `+Z` knuckles
    add_swept_tube(m, [(0.0, -0.092, 0.014), (0.0, -0.055, 0.062), (0.0, 0.015, 0.068), (0.0, 0.064, 0.036), (0.0, 0.066, -0.045)], [(0.014, 0.008), (0.024, 0.008), (0.028, 0.008), (0.022, 0.010), (0.010, 0.010)], mat_slot=0, n_seg=14)
    add_fullered_blade(
        m,
        [(0.0, 0.068, 0.0), (0.0, 0.24, 0.006), (0.0, 0.44, 0.018), (0.0, 0.62, 0.028), (0.0, 0.73, 0.016), (0.0, 0.780, -0.006)],
        widths=[0.030, 0.032, 0.036, 0.039, 0.028, 0.003],
        thicks=[0.009, 0.0086, 0.008, 0.007, 0.005, 0.0016],
        edge_dir=(0.0, 0.0, 1.0), mat_blade=0, mat_fuller=3, double_edged=False,
    )
    built["battered_cupronickel_cutlass"] = export_sculpted_prop_glb(
        "battered_cupronickel_cutlass", m, battered_mats,
        {
            "label": "Battered Isle Rustproof Cupronickel & Indigo-Cord Dike Cutlass",
            "hand": "R", "kind": "scimitar", "grip": "fist", "blade": [0.068, 0.780],
            "people": "eternian", "culture_label": "Battered Isle", "subset": "Battered Isle Rebel Panoply",
        },
        existing_records,
    )

    # 50. `battered_dike_grapple_hook` (`R`, `mace`, 3-fluke `#b8c2c8` cupronickel sea-dike grapple + Verlet indigo hawser, 0% gold!)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.13, 0.005), (-0.10, 0.024), (-0.075, 0.016), (0.38, 0.017), (0.48, 0.024), (0.535, 0.012)], n_seg=20, mat_slot=3)
    add_helical_cord(m, -0.07, 0.24, 0.018, 0.018, 8.0, 0.0034, mat_slot=1, n_steps=28)
    for kf in range(3):
        ang = 2.0 * math.pi * kf / 3.0
        cx_g, cz_g = math.cos(ang), math.sin(ang)
        fluke_pts = [
            (0.0, 0.48, 0.0),
            (cx_g * 0.072, 0.44, cz_g * 0.072),
            (cx_g * 0.132, 0.35, cz_g * 0.132),
            (cx_g * 0.145, 0.41, cz_g * 0.145),
            (cx_g * 0.120, 0.47, cz_g * 0.120),
        ]
        add_swept_tube(m, fluke_pts, [(0.015, 0.015), (0.013, 0.013), (0.011, 0.011), (0.008, 0.008), (0.002, 0.002)], mat_slot=0, n_seg=12)
    m_bg1, m_bg2 = gnat.NativePropMesh(), gnat.NativePropMesh()
    add_swept_tube(m_bg1, [(0.0, 0.0, 0.0), (0.0, 0.0, 0.145)], [(0.009, 0.009)] * 2, mat_slot=1, n_seg=10, flute_amp=0.18, flute_freq=3, twist_rad=16.0)
    coil_pts = [(math.cos(2.0 * math.pi * k / 16.0) * 0.048, math.sin(2.0 * math.pi * k / 16.0) * 0.048, 0.06 + 0.004 * k) for k in range(17)]
    add_swept_tube(m_bg2, coil_pts, [(0.009, 0.009)] * len(coil_pts), mat_slot=1, n_seg=8, cap_ends=True)
    built["battered_dike_grapple_hook"] = export_sculpted_prop_glb(
        "battered_dike_grapple_hook", m, battered_mats,
        {
            "label": "Battered Isle Three-Fluke Cupronickel Sea-Dike Grapple & Indigo Hawser",
            "hand": "R", "kind": "mace", "grip": "fist", "blade": [0.34, 0.535],
            "people": "eternian", "culture_label": "Battered Isle", "subset": "Battered Isle Rebel Panoply",
        },
        existing_records, tassel_spec=((0.0, -0.115, 0.0), 0.145, 0.135, m_bg1, m_bg2),
    )

    # 51. `battered_uncensored_broadsheet` (`L`, `upright: [1, 0, 0]`, forbidden Latin block-press & open-eyed masthead, 0% gold!)
    m = gnat.NativePropMesh()
    # Sea-oak newspaper stick & cupronickel spring clip + stacked crisp rag-paper broadsheet (`+X` face + `-X` backing sheet)
    add_lathe_y(m, [(-0.185, 0.005), (-0.165, 0.012), (0.165, 0.012), (0.180, 0.006)], n_seg=22, mat_slot=2, offset=(0.0, 0.0, -0.098))
    add_helical_cord(m, -0.15, -0.04, 0.013, 0.013, 6.0, 0.0025, mat_slot=1, n_steps=24, offset=(0.0, 0.0, -0.098))
    for hy_c in (-0.095, 0.0, 0.095):
        m.add_box((0.0, hy_c, -0.092), (0.015, 0.018, 0.014), mat_slot=1, bevel=0.003)
    m.add_box((0.004, 0.005, 0.005), (0.006, 0.148, 0.096), mat_slot=3, bevel=0.002)
    for sgn_f, x_f, ms_f in ((1.0, 0.011, 0), (-1.0, -0.003, 3)):
        g_bs = np.zeros((16, 16, 3), dtype=np.float32)
        uv_bs = np.zeros((16, 16, 2), dtype=np.float32)
        uv2_bs = np.zeros((16, 16, 2), dtype=np.float32)
        for iy, yv in enumerate(np.linspace(-0.142, 0.152, 16)):
            for ix, zv in enumerate(np.linspace(-0.090, 0.098, 16)):
                wx = x_f + 0.004 * math.sin((zv + 0.09) * 14.0)
                g_bs[iy, ix] = (wx, yv, zv)
                u01 = (zv + 0.090) / 0.188
                v01 = 1.0 - (yv + 0.142) / 0.294
                uv_bs[iy, ix] = (u01, v01)
                uv2_bs[iy, ix] = (2.0 * u01 - 1.0, 2.0 * v01 - 1.0)
        m._append_grid(g_bs, uv_bs, ms_f, flip=(sgn_f > 0), uv2s=uv2_bs)
    built["battered_uncensored_broadsheet"] = export_sculpted_prop_glb(
        "battered_uncensored_broadsheet", m,
        [
            {"custom_band_fn": band_battered_broadsheet_latin()},
            {"color": "#b8c2c8", "metallic": 0.95, "roughness": 0.20, "library": "metal.steel.brushed"},
            {"color": "#584638", "metallic": 0.00, "roughness": 0.54, "library": "wood.weathered_brown_planks"},
            {"color": "#dad4c4", "metallic": 0.00, "roughness": 0.78, "library": "cloth.cotton.coarse"},
        ],
        {
            "label": "Battered Isle Uncensored Latin-Type Rebel Broadsheet & Cupronickel Clip",
            "hand": "L", "kind": "tool", "grip": "flat", "upright": [1, 0, 0],
            "people": "eternian", "culture_label": "Battered Isle", "subset": "Battered Isle Rebel Panoply",
        },
        existing_records,
    )

    # -------------------------------------------------------------------------------------------------------
    # 52. `farport_visitor_nacre_click_cylinder` (`R`, `upright: [0, 1, 0]`, pelagic nacre-shell, sea-ivory & kelp-lacquer)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_lathe_y(
        m,
        [(-0.135, 0.005), (-0.125, 0.032), (-0.105, 0.044), (-0.088, 0.040), (0.088, 0.040), (0.105, 0.044), (0.125, 0.032), (0.142, 0.014), (0.148, 0.004)],
        n_seg=32, mat_slot=0, flute_amp=0.045, flute_freq=10,
    )
    for ye_c in (-0.108, 0.108):
        add_lathe_y(m, [(ye_c - 0.016, 0.042), (ye_c, 0.046), (ye_c + 0.016, 0.042)], n_seg=28, mat_slot=1)  # Carved sea-ivory endcaps
    for yk_c in (-0.042, 0.0, 0.042):
        add_lathe_y(m, [(yk_c - 0.007, 0.041), (yk_c, 0.043), (yk_c + 0.007, 0.041)], n_seg=28, mat_slot=2)  # Kelp-lacquer click-track rings
    built["farport_visitor_nacre_click_cylinder"] = export_sculpted_prop_glb(
        "farport_visitor_nacre_click_cylinder", m,
        [
            {"custom_band_fn": band_farport_pelagic_nacre()},
            {"color": "#f0ece0", "metallic": 0.00, "roughness": 0.24, "relief": "watered_fluted"},
            {"color": "#163d3a", "metallic": 0.00, "roughness": 0.19, "library": "bark.kelp.stipe"},
        ],
        {
            "label": "Farport Overseas Visitor's Pelagic Nacre, Sea-Ivory & Kelp-Lacquer Click Cylinder",
            "hand": "R", "kind": "tool", "grip": "fist", "upright": [0, 1, 0],
            "people": "eternian", "culture_label": "Farport Overseas Visitors", "subset": "Maritime & Overseas Arms",
        },
        existing_records,
    )

    return built


# ===========================================================================================================
# 7. FULL 52-PROP VERIFICATION SUITE (1K PBR, DOCTRINAL 0%-RED GATE, BATTERED 0%-GOLD GATE, SIP/BITE CHECKS)
# ===========================================================================================================

def verify_all_52_props(props_list: Sequence[Dict[str, Any]]) -> Tuple[int, float]:
    got_ids = [p["id"] for p in props_list]
    assert got_ids == EXPECTED_ALL_52, (
        f"Prop ID order/count mismatch ({len(got_ids)} vs {len(EXPECTED_ALL_52)}): "
        f"missing={set(EXPECTED_ALL_52) - set(got_ids)}, extra={set(got_ids) - set(EXPECTED_ALL_52)}"
    )

    total_tris_all = 0
    total_bytes_all = 0
    for pr in props_list:
        pid = pr["id"]
        gp = GODOT_CHAR_DIR / pr["glb"]
        assert gp.is_file() and gp.stat().st_size > 8192, f"Missing/undersized prop GLB: {gp}"
        total_bytes_all += gp.stat().st_size

        # 1) Strict `_trailside_pbr.assert_glb_100pct_pbr` gate
        assert_glb_100pct_pbr(gp)

        # 2) Verify exact 1024x1024 JPEG Albedo + Normal and 512x512 JPEG ORM + Lengyel TANGENT + UV2
        j, b = glbio.read_glb(gp.read_bytes())
        imgs = j.get("images", [])
        assert len(imgs) >= 3, f"{pid}: expected >=3 PBR textures, got {len(imgs)}"
        sizes = {}
        alb_arr = None
        orm_arr = None
        for im_meta in imgs:
            assert im_meta.get("mimeType") == "image/jpeg", f"{pid}: non-JPEG image {im_meta}"
            bv = j["bufferViews"][im_meta["bufferView"]]
            raw = bytes(b[bv.get("byteOffset", 0):bv.get("byteOffset", 0) + bv["byteLength"]])
            pil_im = Image.open(io.BytesIO(raw)).convert("RGB")
            sizes[im_meta["name"]] = pil_im.size
            if im_meta["name"] == f"{pid}_albedo":
                alb_arr = np.asarray(pil_im, dtype=np.float32) / 255.0
            elif im_meta["name"] == f"{pid}_orm":
                orm_arr = np.asarray(pil_im, dtype=np.float32) / 255.0

        assert sizes[f"{pid}_albedo"] == (1024, 1024), f"{pid}: albedo size {sizes.get(f'{pid}_albedo')}"
        assert sizes[f"{pid}_normal"] == (1024, 1024), f"{pid}: normal size {sizes.get(f'{pid}_normal')}"
        assert sizes[f"{pid}_orm"] == (512, 512), f"{pid}: orm size {sizes.get(f'{pid}_orm')}"

        # 3) Hard Doctrinal 0%-RED Check on Eternian, Lux, Farside, Farport & Hayrant props!
        if pid in ZERO_RED_PROP_IDS and alb_arr is not None:
            red_px = (alb_arr[..., 0] > 0.30) & (alb_arr[..., 0] > alb_arr[..., 1] * 1.60) & (alb_arr[..., 0] > alb_arr[..., 2] * 1.60)
            red_pct = 100.0 * float(red_px.mean())
            assert red_pct == 0.0, f"{pid}: VIOLATES STRICT 0% RED BAN ({red_pct:.4f}% red texels)!"

        # 4) Hard Battered Isle Anti-Sanctum Check (`0%` Heirs' gold metallic pixels!)
        if pid in BATTERED_ISLE_PROP_IDS and alb_arr is not None and orm_arr is not None:
            alb_512 = alb_arr[::2, ::2]
            gold_px = (orm_arr[..., 2] > 0.5) & (alb_512[..., 0] > alb_512[..., 2] * 1.25) & (alb_512[..., 1] > alb_512[..., 2] * 1.15)
            assert int(gold_px.sum()) == 0, f"{pid}: Battered Isle prop contains forbidden Heirs' gold pixels ({int(gold_px.sum())})!"

        prop_tris = 0
        for m_obj in j["meshes"]:
            prim = m_obj["primitives"][0]
            attrs = prim["attributes"]
            for req in ("POSITION", "NORMAL", "TANGENT", "TEXCOORD_0", "TEXCOORD_1"):
                assert req in attrs, f"{pid} missing {req}"
            assert "COLOR_0" not in attrs, f"{pid} has bare COLOR_0!"
            prop_tris += j["accessors"][prim["indices"]]["count"] // 3
        assert prop_tris >= 650, f"{pid}: too low poly ({prop_tris} tris < 650)"
        total_tris_all += prop_tris

        nd_names = {nd.get("name") for nd in j.get("nodes", [])}
        if pid in ("etn_celadon_tea_cup", "etn_tone_champagne_flute", "hayrant_buckwheat_beer_kaen_mug"):
            assert {"Sip_0", "Sip_1", "Sip_2", "Sip_Pos"}.issubset(nd_names), f"{pid}: missing Sip nodes {nd_names}"
            assert pr.get("upright") == [0, 1, 0], f"{pid}: missing upright [0,1,0]"
        elif pid in ("etn_steamed_rice_bun", "farside_dried_wineweed_kelp_roll", "hayrant_millet_garlic_skewer"):
            assert {"Bite_0", "Bite_1", "Bite_2", "Bite_Pos"}.issubset(nd_names), f"{pid}: missing Bite nodes {nd_names}"

    # Also verify legacy alias GLBs (`etn_fixed_*.glb`) pass 100% PBR!
    for alias_fn in ("etn_fixed_naginata.glb", "etn_fixed_yari.glb", "etn_fixed_monk_spade.glb"):
        assert_glb_100pct_pbr(OUT_PROPS_DIR / alias_fn)

    return total_tris_all, total_bytes_all / (1024.0 * 1024.0)


def main() -> None:
    t0 = time.perf_counter()
    print("[eternian_state_props_native] Loading existing prop metadata from props.json & godot_native_props.json...")
    existing_records = _load_existing_prop_records()

    print("[eternian_state_props_native] Upgrading 21 existing props + sculpting 31 net-new props (52 total 1K PBR)...")
    up_map = build_upgraded_21_props(existing_records)
    arms_map = build_net_new_17_arms(existing_records)
    ed_tools_map = build_net_new_14_edibles_and_tools(existing_records)

    all_map = {**up_map, **arms_map, **ed_tools_map}
    props_list = [all_map[pid] for pid in EXPECTED_ALL_52]
    tot_tris, tot_mb = verify_all_52_props(props_list)
    elapsed = time.perf_counter() - t0

    gnat.write_culture_manifest(
        culture_id="eternian_state",
        people_entry=None,
        male_items=[],
        female_items=[],
        props_list=props_list,
        elapsed_sec=elapsed,
        manifest_stem="eternian_state_props",
    )
    print(
        f"[OK] Compiled & verified all {len(props_list)} 1K PBR props "
        f"({tot_tris:,} total tris, {tot_mb:.2f} MiB, {elapsed:.1f}s) -> "
        f"out/eternian_state_props_manifest.json"
    )


if __name__ == "__main__":
    main()
