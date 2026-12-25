#!/usr/bin/env python3
"""Godot-Native 1K PBR Voth, Drum, Torus, Arena, Manhunter & Hazmat Props Builder
(`godot/tools/godot_native_garments/voth_arcologies_props_native.py`).

Builds & upgrades ALL 68 1K PBR character props (`50` existing quality-pass upgrades + `18` net-new
weapons, tools, civic/naval gear & progressive `Sip_*`/`Bite_*` edibles):
  - Preserves 100% of existing metadata from `godot/data/characters/props.json` & `godot_native_props.json`
    (`id`, `hand`, `slot`, `kind`, `grip`, `support`, `blade`, `stock`, `low_turn`, `sheath`, `for_weapon`,
    `arrow`, `arrow_arm`, `string`, `length`, `owner`, `aim`, `shield_rot`).
  - True 1K PBR on every `.glb`: `1024x1024` JPEG Q95 sRGB Albedo + `1024x1024` JPEG Q95 OpenGL Tangent Normal
    + `512x512` 4:4:4 JPEG Q95 ORM (`R=AO, G=Roughness, B=Metallic`), Lengyel `TANGENT` (`VEC4`), and signed
    `TEXCOORD_1` (`UV2`) edge-bevel coordinates (`0` bare `COLOR_0` surfaces, `100%` `assert_glb_100pct_pbr` pass).
  - Enforces Hard Lore Laws:
    * ZERO raw insect chitin on handheld shields/weapons (`msh_voth_eclipse_carapace_shield` & `msh_voth_mothwing_aegis`
      read as smooth sculpted calcined ash-resin / architectural lacquered composite & gilded bronze; chitin accent
      appears ONLY on naval `vth_chitin_bireme_sweep_oar`).
    * Drum (`msh_voth_drum_*`, `arc_vinvolk_*`, `arc_drum_*`): militarist Scrap-Vothic — salvaged rail-steel,
      rusted oil-drum steel, oxblood cord, *Blïtrit* purple lacquer bands, dripping ash-white Vothic diamonds,
      and redrawn 33-letter Vothic tallies (`draw_vothic_line_pil`, 0 literal musical drums, 0 English!).
    * Torus (`msh_voth_torus_leafspring_arbalest`, `arc_rinkvolk_grafting_billhook`, `arc_torus_cider_flask`):
      distinct *Rinkvolk* culture — sunlit ceramic-white polymer, seasoned orchard ash, terrace moss-green &
      amber-cider cooperage, Forest-Ring fruitvine motif (`0%` Scrap-Vothic oil-drum rust!).
    * `tz_scepter` (*Sunforged Scepter*): warm radiant solar-amber emissive core & stepped *Tzun* sun-disc halo.

Strict File Ownership:
  - Writes ONLY `godot/tools/godot_native_garments/out/voth_arcologies_props_manifest.json`
    and `godot/data/characters/pieces/props/*.glb` for the 68 owned props.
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
from _trailside_pbr import assert_glb_100pct_pbr  # noqa: E402
from _vothic_script_svg import draw_shumari_line_pil, draw_vothic_line_pil  # noqa: E402


EXPECTED_50_EXISTING: List[str] = [
    "msh_voth_eclipse_carapace_shield",
    "msh_voth_golden_third_eye_mask_shield",
    "msh_voth_jaguar_fang_shield",
    "msh_voth_mothwing_aegis",
    "msh_voth_sunstep_tower_shield",
    "msh_voth_jaguar_claw_axe",
    "msh_voth_mothwing_bow_arrows",
    "msh_voth_mothwing_arrow",
    "msh_voth_obsidian_moonblade",
    "msh_voth_solar_mace",
    "msh_voth_sun_eater_glaive",
    "tz_scepter",
    "tz_scimitar",
    "tz_sword",
    "tz_axe",
    "tz_spear",
    "tz_shield",
    "msh_voth_drum_rail_sword",
    "msh_voth_drum_rail_sword_scabbard",
    "msh_voth_drum_barrel_shield",
    "msh_voth_drum_panel_shield",
    "msh_voth_drum_tower_panel_shield",
    "msh_voth_drum_door_shield",
    "msh_voth_drum_hubcap_shield",
    "msh_voth_drum_curved_blade",
    "msh_voth_drum_signpost_staff",
    "msh_voth_drum_boiler_blunderbuss",
    "msh_voth_drum_rivet_flail_maul",
    "msh_voth_torus_leafspring_arbalest",
    "msh_voth_elegant_kilij",
    "msh_voth_elegant_kilij_scabbard",
    "msh_voth_elegant_sword",
    "msh_voth_elegant_sword_scabbard",
    "msh_voth_elegant_spear",
    "msh_voth_elegant_composite_bow",
    "msh_voth_elegant_rectangular_shield",
    "msh_voth_elegant_oval_shield",
    "msh_voth_elegant_kalkan",
    "msh_voth_elegant_buckler",
    "msh_voth_elegant_tower_shield",
    "msh_voth_janissary_solar_tufek",
    "msh_voth_azoth_macahuitl_greatsword",
    "vth_assassin_curved_glaive",
    "msh_arena_retiarius_trident",
    "msh_arena_span_bone_gladius",
    "msh_arena_lead_sling",
    "msh_slave_catcher_man_catcher",
    "msh_bounty_revolving_pepperbox_carbine",
    "msh_hazmat_quarantine_flare_pistol",
    "msh_hazmat_cauterizing_fumarole_lance",
]

EXPECTED_18_NEW: List[str] = [
    "vth_spiced_xocolatl_gourd",
    "vth_tamale_maize_wrap",
    "arc_drum_roasted_alecap_skewer",
    "arc_torus_cider_flask",
    "vth_sacrificial_obsidian_tecpatl",
    "vth_dhelv_ancestor_censer",
    "vth_blitrit_harvest_sickle",
    "vth_azoth_braided_slave_whip",
    "vth_almua_astrolabe_leadline",
    "vth_strider_goad_hook",
    "vth_chitin_bireme_sweep_oar",
    "arc_vinvolk_cable_sheave_wrench",
    "arc_rinkvolk_grafting_billhook",
    "cap_retiarius_weighted_castnet",
    "cap_wingman_quarry_wedge_hammer",
    "vth_king_hetanini_exile_mace",
    "vth_bireme_boarding_grapnel",
    "vth_shumari_clay_ledger_stylus",
]

EXPECTED_ALL_68: List[str] = EXPECTED_50_EXISTING + EXPECTED_18_NEW


def _lin(hx: str) -> np.ndarray:
    return np.asarray(gnat.srgb_hex_to_lin(hx), dtype=np.float32)


def _hex_u8(hx: str) -> Tuple[int, int, int]:
    s = hx.lstrip("#")
    return (int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16))


def _load_existing_prop_records() -> Dict[str, Dict[str, Any]]:
    """Load exact prop metadata from `godot/data/characters/props.json` + `godot_native_props.json`."""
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


# ===========================================================================================================
# 1. SCULPTED 3D GEOMETRY PRIMITIVES (`NativePropMesh` + Fullers, Rivets, Helical Cord, Shields, Tassels)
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
    corrug_amp: float = 0.0,
    corrug_freq: int = 0,
    window_hole: Optional[Tuple[float, float, float, float]] = None,
) -> None:
    """Sculpted curved shield/door panel in authored `(X=right, Y=up, Z=front)` space with UVs `[0..1]x[0..1]`."""
    xs = np.linspace(-hw, hw, nx, dtype=np.float32)
    ys = np.linspace(-hh, hh, ny, dtype=np.float32)

    def _z_at(xv: float, yv: float) -> float:
        u_n = xv / max(hw, 1e-5)
        v_n = yv / max(hh, 1e-5)
        zc = z_front + camber_z * (1.0 - u_n * u_n) * (1.0 - 0.18 * v_n * v_n)
        if corrug_amp > 0.0 and corrug_freq > 0:
            zc += corrug_amp * math.cos(v_n * math.pi * corrug_freq)
        return zc

    if window_hole is None:
        for is_back, dz, ms in ((False, 0.0, mat_front), (True, -thick, mat_back)):
            g = np.zeros((ny, nx, 3), dtype=np.float32)
            uv = np.zeros((ny, nx, 2), dtype=np.float32)
            uv2 = np.zeros((ny, nx, 2), dtype=np.float32)
            for iy, yv in enumerate(ys):
                for ix, xv in enumerate(xs):
                    g[iy, ix] = (xv, yv, _z_at(float(xv), float(yv)) + dz)
                    u01 = (xv + hw) / (2.0 * hw)
                    v01 = 1.0 - (yv + hh) / (2.0 * hh)  # Top (+Y) -> v=0 so PIL text reads upright!
                    uv[iy, ix] = (u01, v01)
                    uv2[iy, ix] = (2.0 * u01 - 1.0, 2.0 * v01 - 1.0)
            mesh._append_grid(g, uv, ms, flip=is_back, uv2s=uv2)
    else:
        wx0, wx1, wy0, wy1 = window_hole
        strips = [
            (-hw, hw, -hh, wy0),
            (-hw, hw, wy1, hh),
            (-hw, wx0, wy0, wy1),
            (wx1, hw, wy0, wy1),
        ]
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
    """Rear fist-handle at `z ~ -0.006` (becomes `+X` palm grip after `apply_shield_left_hand_basis`) + forearm strap."""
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
# 2. CUSTOM 1K PBR BAND SYNTHESIZERS (Redrawn 33-Letter Vothic, Shumari, Rinkvolk Fruitvine, Tzintzun Gold)
# ===========================================================================================================

def band_drum_blazon(vothic_text: str = "drïm . tzintzun", bg_hex: str = "#62422c") -> Callable[[int, int], Dict[str, Any]]:
    """Scrap-Vothic *Drum* blazon: rusted oil-drum / louver steel painted with *Blïtrit* purple lacquer band,
    dripping ash-white Vothic diamond, and crisp redrawn 33-letter Vothic tallies (`draw_vothic_line_pil`, 0 English!)."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        col_im = Image.new("RGB", (W, sh_h), _hex_u8(bg_hex))
        h_im = Image.new("L", (W, sh_h), 118)
        dc = ImageDraw.Draw(col_im)
        dh = ImageDraw.Draw(h_im)

        # Horizontal Blïtrit purple lacquer war-band across center
        by0, by1 = int(sh_h * 0.28), int(sh_h * 0.72)
        dc.rectangle([0, by0, W, by1], fill=_hex_u8("#4d1968"), outline=_hex_u8("#dfb038"), width=max(2, sh_h // 54))
        dh.rectangle([0, by0, W, by1], fill=148, outline=212, width=max(2, sh_h // 54))

        # Central dripping ash-white Vothic diamond + paint drips
        cx, cy = W * 0.5, sh_h * 0.46
        rx, ry = W * 0.16, sh_h * 0.28
        diam = [(cx, cy - ry), (cx + rx, cy), (cx, cy + ry), (cx - rx, cy)]
        dc.polygon(diam, fill=_hex_u8("#eae4da"), outline=_hex_u8("#2a0e36"))
        dh.polygon(diam, fill=190, outline=95)
        inner_d = [(cx, cy - ry * 0.52), (cx + rx * 0.52, cy), (cx, cy + ry * 0.52), (cx - rx * 0.52, cy)]
        dc.polygon(inner_d, fill=_hex_u8("#4d1968"))
        dh.polygon(inner_d, fill=145)
        for dx_off, d_len in ((-0.55, 0.16), (-0.18, 0.22), (0.22, 0.18), (0.60, 0.14)):
            px_d = cx + dx_off * rx
            py_start = cy + ry * (1.0 - abs(dx_off) * 0.85)
            dc.line([(px_d, py_start), (px_d, min(sh_h - 4, py_start + sh_h * d_len))], fill=_hex_u8("#eae4da"), width=max(3, W // 150))
            dh.line([(px_d, py_start), (px_d, min(sh_h - 4, py_start + sh_h * d_len))], fill=185, width=max(3, W // 150))

        # Redrawn 33-letter Vothic tallies along lower band & flanking registers
        draw_vothic_line_pil(
            dc, dh, vothic_text,
            (W * 0.12, sh_h * 0.74, W * 0.88, sh_h * 0.96),
            ink_rgb=_hex_u8("#eae4da"), mark_rgb=_hex_u8("#dfb038"), h_val=215,
        )

        srgb = np.asarray(col_im, dtype=np.float32) / 255.0
        alb_lin = np.power(np.clip(srgb, 0.0, 1.0), 2.2)
        lp = lib.lfs_load_library_pbr("metal.painted.chipped", size=256)
        if lp is not None and lp.get("albedo_lin") is not None:
            l_alb = gnat._tile_sample_2d(lp["albedo_lin"], sh_h, W, 3.0, 2.0)
            lum = l_alb.mean(axis=-1, keepdims=True)
            alb_lin = np.clip(alb_lin * (0.78 + 0.42 * lum), 0.0, 1.0)

        hgt = np.asarray(h_im, dtype=np.float32) / 255.0
        is_paint = hgt > 0.54
        rgh = np.where(is_paint, 0.34, 0.56).astype(np.float32)
        met = np.where(is_paint, 0.08, 0.84).astype(np.float32)
        ao = np.clip(0.84 + 0.16 * hgt, 0.65, 1.0).astype(np.float32)
        return {"albedo_lin": alb_lin.astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.1}
    return _fn


def band_vothic_royal_inscription(vothic_text: str = "tzintzun . voth", base_hex: str = "#4d1968", gold_hex: str = "#e8bc44") -> Callable[[int, int], Dict[str, Any]]:
    """Imperial Vothic *Blïtrit* purple lacquer inlaid with 24k solar gold & redrawn 33-letter Vothic calligraphy."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        col_im = Image.new("RGB", (W, sh_h), _hex_u8(base_hex))
        h_im = Image.new("L", (W, sh_h), 120)
        dc = ImageDraw.Draw(col_im)
        dh = ImageDraw.Draw(h_im)
        bh = max(3, sh_h // 14)
        dc.rectangle([0, bh, W, bh * 2], fill=_hex_u8(gold_hex))
        dc.rectangle([0, sh_h - bh * 2, W, sh_h - bh], fill=_hex_u8(gold_hex))
        dh.rectangle([0, bh, W, bh * 2], fill=228)
        dh.rectangle([0, sh_h - bh * 2, W, sh_h - bh], fill=228)
        draw_vothic_line_pil(
            dc, dh, vothic_text,
            (W * 0.06, sh_h * 0.22, W * 0.94, sh_h * 0.78),
            ink_rgb=_hex_u8(gold_hex), mark_rgb=_hex_u8("#faf2dc"), h_val=236,
        )
        srgb = np.asarray(col_im, dtype=np.float32) / 255.0
        alb_lin = np.power(np.clip(srgb, 0.0, 1.0), 2.2)
        pat = lib.lfs_load_pattern_pbr("voth/damask-purple-gold", size=256)
        if pat is not None:
            palb = gnat._tile_sample_2d(pat["albedo_lin"], sh_h, W, 3.0, 1.0)
            hgt_raw = np.asarray(h_im, dtype=np.float32) / 255.0
            bg_m = (hgt_raw < 0.65)[..., None]
            alb_lin = np.where(bg_m, 0.68 * alb_lin + 0.32 * palb, alb_lin)
        hgt = np.asarray(h_im, dtype=np.float32) / 255.0
        is_gold = hgt > 0.75
        rgh = np.where(is_gold, 0.19, 0.22).astype(np.float32)
        met = np.where(is_gold, 0.95, 0.00).astype(np.float32)
        ao = np.clip(0.88 + 0.12 * hgt, 0.72, 1.0).astype(np.float32)
        return {"albedo_lin": alb_lin.astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.0}
    return _fn


def band_rinkvolk_fruitvine(ceramic_hex: str = "#f2eee4") -> Callable[[int, int], Dict[str, Any]]:
    """Distinct Torus *Rinkvolk* Forest-Ring motif: sunlit ceramic-white polymer/glaze inlaid with
    terrace moss-green (`#4b6b3c`) & amber-cider (`#d88c28`) fruitvine relief (`0%` oil-drum rust!)."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        col_im = Image.new("RGB", (W, sh_h), _hex_u8(ceramic_hex))
        h_im = Image.new("L", (W, sh_h), 135)
        dc = ImageDraw.Draw(col_im)
        dh = ImageDraw.Draw(h_im)
        bh = max(3, sh_h // 14)
        dc.rectangle([0, bh, W, bh * 2], fill=_hex_u8("#4b6b3c"))
        dc.rectangle([0, sh_h - bh * 2, W, sh_h - bh], fill=_hex_u8("#4b6b3c"))
        dh.rectangle([0, bh, W, bh * 2], fill=195)
        dh.rectangle([0, sh_h - bh * 2, W, sh_h - bh], fill=195)
        # Sinusoidal Forest-Ring orchard vine + moss leaves + golden cider apples/pears
        cy = sh_h * 0.5
        amp = sh_h * 0.18
        vine_pts = [(x, cy + amp * math.sin(x * 2.0 * math.pi * 4.0 / W)) for x in range(0, W + 4, 8)]
        dc.line(vine_pts, fill=_hex_u8("#4b6b3c"), width=max(3, sh_h // 22))
        dh.line(vine_pts, fill=205, width=max(3, sh_h // 22))
        for k in range(8):
            vx = int((k + 0.5) * W / 8.0)
            vy = int(cy + amp * math.sin(vx * 2.0 * math.pi * 4.0 / W))
            sgn = 1 if (k % 2 == 0) else -1
            fr = max(6, sh_h // 9)
            fy = vy + sgn * int(sh_h * 0.14)
            dc.ellipse([vx - fr, fy - fr, vx + fr, fy + fr], fill=_hex_u8("#d88c28"), outline=_hex_u8("#b66a18"), width=2)
            dh.ellipse([vx - fr, fy - fr, vx + fr, fy + fr], fill=232)
            lx = vx + int(W * 0.03)
            ly = vy - sgn * int(sh_h * 0.11)
            dc.polygon([(vx, vy), (lx, ly - fr // 2), (lx + fr, ly), (lx, ly + fr // 2)], fill=_hex_u8("#4b6b3c"))
            dh.polygon([(vx, vy), (lx, ly - fr // 2), (lx + fr, ly), (lx, ly + fr // 2)], fill=205)

        srgb = np.asarray(col_im, dtype=np.float32) / 255.0
        alb_lin = np.power(np.clip(srgb, 0.0, 1.0), 2.2)
        hgt = np.asarray(h_im, dtype=np.float32) / 255.0
        rgh = np.where(hgt > 0.80, 0.24, 0.20).astype(np.float32)
        met = np.zeros((sh_h, W), dtype=np.float32)
        ao = np.clip(0.90 + 0.10 * hgt, 0.78, 1.0).astype(np.float32)
        return {"albedo_lin": alb_lin.astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 2.8}
    return _fn


def band_bilingual_vothic_shumari_clay() -> Callable[[int, int], Dict[str, Any]]:
    """Kiln-baked clay treaty ledger inscribed with BOTH redrawn 33-letter Vothic (`draw_vothic_line_pil`)
    AND 28-letter Shumari blade-script (`draw_shumari_line_pil`) — zero English!"""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        col_im = Image.new("RGB", (W, sh_h), _hex_u8("#c99464"))
        h_im = Image.new("L", (W, sh_h), 165)
        dc = ImageDraw.Draw(col_im)
        dh = ImageDraw.Draw(h_im)
        dc.line([(W * 0.06, sh_h * 0.50), (W * 0.94, sh_h * 0.50)], fill=_hex_u8("#7a4d2b"), width=max(2, sh_h // 48))
        dh.line([(W * 0.06, sh_h * 0.50), (W * 0.94, sh_h * 0.50)], fill=82, width=max(2, sh_h // 48))
        draw_vothic_line_pil(
            dc, dh, "tzintzun . almua . dhïlv",
            (W * 0.08, sh_h * 0.10, W * 0.92, sh_h * 0.46),
            ink_rgb=_hex_u8("#5e361c"), mark_rgb=_hex_u8("#4d1968"), h_val=75,
        )
        draw_shumari_line_pil(
            dc, dh, "shumari . qappu . karum",
            (W * 0.08, sh_h * 0.54, W * 0.92, sh_h * 0.90),
            blade_rgb=_hex_u8("#5e361c"), thorn_rgb=_hex_u8("#8c2c20"), h_val=75,
        )
        srgb = np.asarray(col_im, dtype=np.float32) / 255.0
        alb_lin = np.power(np.clip(srgb, 0.0, 1.0), 2.2)
        lp = lib.lfs_load_library_pbr("ceramic.terracotta", size=256)
        if lp is not None and lp.get("albedo_lin") is not None:
            l_alb = gnat._tile_sample_2d(lp["albedo_lin"], sh_h, W, 2.5, 1.5)
            alb_lin = np.clip(0.80 * alb_lin + 0.20 * l_alb, 0.0, 1.0)
        hgt = np.asarray(h_im, dtype=np.float32) / 255.0
        rgh = np.clip(0.74 - 0.10 * (1.0 - hgt), 0.55, 0.88).astype(np.float32)
        ao = np.clip(0.68 + 0.32 * hgt, 0.52, 1.0).astype(np.float32)
        return {"albedo_lin": alb_lin.astype(np.float32), "roughness": rgh, "metallic": np.zeros((sh_h, W), np.float32), "height": hgt, "ao": ao, "normal_strength": 3.4}
    return _fn


# ===========================================================================================================
# 3. 1K PBR MULTI-NODE GLB EXPORTER & MESHY 1K PBR QUALITY-PASS UPGRADER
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
) -> Dict[str, Any]:
    """Export a sculpted `1024x1024` JPEG Q95 Albedo + Normal + `512x512` 4:4:4 JPEG Q95 ORM prop `.glb`."""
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
                mix_a = float(sm.get("pat_mix", 0.58))
                alb_s = alb_s * (1.0 - mix_a) + palb * mix_a
                nrm_s = gnat._blend_rnm(nrm_s, pnrm, 0.72)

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
        "asset": {"version": "2.0", "generator": "Krator Voth & Arcologies 1K Prop Compiler v2"},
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
    out_path.write_bytes(
        struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb))
        + struct.pack("<II", len(js), 0x4E4F534A) + js
        + struct.pack("<II", len(binb), 0x004E4942) + binb
    )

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
    """Compute signed `TEXCOORD_1` (`UV2`) edge-bevel coordinates from sharp dihedral edges on arbitrary triangulated meshes."""
    v0, v1, v2 = P[T[:, 0]], P[T[:, 1]], P[T[:, 2]]
    fn = np.cross(v1 - v0, v2 - v0)
    fl = np.linalg.norm(fn, axis=1, keepdims=True)
    fn /= np.maximum(fl, 1e-8)

    # Deviation between face normal and vertex normal highlights sharp relief & silhouette ridges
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


def upgrade_meshy_voth_prop_1k_pbr(
    prop_id: str,
    existing_records: Dict[str, Dict[str, Any]],
    zero_chitin_lacquer: bool = False,
    splice_shield_handle: bool = False,
) -> Dict[str, Any]:
    """Upgrade an owner-curated Meshy Voth / Elegant Court `.glb` from `core/charactermodels/pieces/props/<id>.glb`
    into a true 1K PBR Godot-Native `.glb` (`1024x1024` JPEG Q95 Albedo + `1024x1024` OpenGL Tangent Normal +
    `512x512` 4:4:4 JPEG Q95 ORM + Lengyel `TANGENT` + signed `TEXCOORD_1` `UV2` bevels + spliced `+X` shield handle).
    Strictly ZERO bumpy insect-chitin micro-relief: dark/purple/cream panels polish to smooth architectural
    calcined ash-resin / *Blïtrit* lacquer (`rough = 0.18..0.24`), gold/bronze filigree to `metal = 0.94, rough = 0.20`."""
    src_path = CORE_PROPS_DIR / f"{prop_id}.glb"
    assert src_path.is_file(), f"Missing read-only Meshy source: {src_path}"
    j_src, b_src = glbio.read_glb(src_path.read_bytes())

    prim0 = j_src["meshes"][0]["primitives"][0]
    P_orig = glbio.accessor(j_src, b_src, prim0["attributes"]["POSITION"]).astype(np.float32)
    N_orig = glbio.accessor(j_src, b_src, prim0["attributes"]["NORMAL"]).astype(np.float32)
    UV_orig = glbio.accessor(j_src, b_src, prim0["attributes"]["TEXCOORD_0"]).astype(np.float32)
    T_orig = glbio.accessor(j_src, b_src, prim0["indices"]).reshape(-1, 3).astype(np.int32)

    # Extract 1024x1024 sRGB Albedo + optional existing Meshy Normal
    mat_src = j_src["materials"][prim0.get("material", 0)]
    pbr_src = mat_src.get("pbrMetallicRoughness", {})
    alb_tex_i = pbr_src["baseColorTexture"]["index"]
    alb_bv = j_src["bufferViews"][j_src["images"][j_src["textures"][alb_tex_i]["source"]]["bufferView"]]
    alb_pil = Image.open(io.BytesIO(b_src[alb_bv.get("byteOffset", 0):alb_bv.get("byteOffset", 0) + alb_bv["byteLength"]])).convert("RGB")
    if alb_pil.size != (1024, 1024):
        alb_pil = alb_pil.resize((1024, 1024), Image.Resampling.LANCZOS)
    srgb = np.asarray(alb_pil, dtype=np.float32) / 255.0

    # Material zone classification in sRGB space
    r, g, bl = srgb[..., 0], srgb[..., 1], srgb[..., 2]
    cmax = np.maximum(np.maximum(r, g), bl)
    cmin = np.minimum(np.minimum(r, g), bl)
    sat = (cmax - cmin) / np.maximum(cmax, 1e-4)
    lum = 0.299 * r + 0.587 * g + 0.114 * bl

    is_gold = (r > 0.34) & (g > 0.24) & (r > bl * 1.38) & (g > bl * 1.12) & (sat > 0.22)
    is_steel_blade = (lum > 0.36) & (sat < 0.16) & ("shield" not in prop_id) & ("aegis" not in prop_id) & ("bow" not in prop_id)
    is_jade = (g > r * 1.08) & (g > bl * 1.05) & (cmax > 0.16)
    is_purple_crimson = ((bl > g * 1.18) | (r > g * 1.45)) & (~is_gold) & (cmax > 0.12)

    if zero_chitin_lacquer:
        # Smoothly enrich dark/muddy texels into architectural calcined ash-resin / deep Blïtrit plum lacquer (0 bug-shell!)
        dark_comp = (~is_gold) & (~is_jade) & (lum < 0.22) & (cmax > 0.03)
        srgb = np.where(
            dark_comp[..., None],
            np.clip(srgb * np.array([1.06, 0.96, 1.18], dtype=np.float32)[None, None, :] + np.array([0.02, 0.01, 0.035], dtype=np.float32), 0.0, 1.0),
            srgb,
        )

    alb_lin = np.power(np.clip(srgb, 0.0, 1.0), 2.2).astype(np.float32)

    # Synthesize crisp per-pixel Metallic, Roughness, Cavity AO, and 1024x1024 OpenGL Tangent Normal
    met_1k = np.where(is_gold, 0.94, np.where(is_steel_blade, 0.95, 0.00)).astype(np.float32)
    rgh_base = np.where(
        is_steel_blade, 0.17,
        np.where(
            is_gold, 0.21,
            np.where(
                is_jade, 0.18,
                np.where(is_purple_crimson | zero_chitin_lacquer, 0.21, 0.36),
            ),
        ),
    ).astype(np.float32)

    # Fine planished gold & watered-steel micro-detail (strictly smooth architectural polish on lacquer, NEVER chitin!)
    lp_gold = lib.lfs_load_library_pbr("metal.gold", size=256)
    pat_steel = lib.lfs_load_pattern_pbr("shumari/shamshir-watered-steel", size=256)
    hgt_step = (0.52 * lum + 0.28 * is_gold.astype(np.float32) + 0.14 * is_jade.astype(np.float32)).astype(np.float32)
    nrm_xyz = gnat._sobel_height_to_normal(hgt_step, strength=2.6)

    if "normalTexture" in mat_src:
        nt_i = mat_src["normalTexture"]["index"]
        nbv = j_src["bufferViews"][j_src["images"][j_src["textures"][nt_i]["source"]]["bufferView"]]
        npil = Image.open(io.BytesIO(b_src[nbv.get("byteOffset", 0):nbv.get("byteOffset", 0) + nbv["byteLength"]])).convert("RGB")
        if npil.size != (1024, 1024):
            npil = npil.resize((1024, 1024), Image.Resampling.LANCZOS)
        src_nxyz = np.asarray(npil, dtype=np.float32) / 127.5 - 1.0
        src_nxyz /= np.maximum(np.linalg.norm(src_nxyz, axis=-1, keepdims=True), 1e-6)
        nrm_xyz = gnat._blend_rnm(src_nxyz, nrm_xyz, 0.55 if not zero_chitin_lacquer else 0.35)

    if lp_gold is not None and lp_gold.get("normal_xyz") is not None:
        gnrm = gnat._tile_sample_2d(lp_gold["normal_xyz"], 1024, 1024, 4.0, 4.0)
        nrm_xyz = np.where(is_gold[..., None], gnat._blend_rnm(nrm_xyz, gnrm, 0.45), nrm_xyz)
    if pat_steel is not None and pat_steel.get("normal_xyz") is not None:
        snrm = gnat._tile_sample_2d(pat_steel["normal_xyz"], 1024, 1024, 3.0, 3.0)
        nrm_xyz = np.where(is_steel_blade[..., None], gnat._blend_rnm(nrm_xyz, snrm, 0.55), nrm_xyz)

    # Cavity AO from blurred luminance contrast + gold/filigree bevel crevices
    blur_lum = np.asarray(Image.fromarray(np.rint(lum * 255.0).astype(np.uint8), "L").filter(ImageFilter.GaussianBlur(radius=4)), dtype=np.float32) / 255.0
    cav = np.clip(lum - blur_lum, -0.35, 0.35)
    ao_1k = np.clip(0.92 + 0.55 * cav, 0.48, 1.0).astype(np.float32)
    rgh_1k = np.clip(rgh_base - 0.12 * cav, 0.12, 0.88).astype(np.float32)

    # Splice a sculpted 3D gilded rear grip handle on `+X` if shield back sits forward of palm `[0,0,0]`
    if splice_shield_handle:
        near_grip = P_orig[(np.abs(P_orig[:, 1]) < 0.12) & (np.abs(P_orig[:, 2]) < 0.12)]
        x_back = float(near_grip[:, 0].max()) if len(near_grip) > 0 else float(P_orig[:, 0].max())
        if x_back < -0.012:
            # Find a clean interior gold pixel in the Meshy atlas to map the rear handle onto
            gold_ys, gold_xs = np.where(is_gold)
            if len(gold_xs) > 20:
                mid_k = len(gold_xs) // 2
                u_h = float(gold_xs[mid_k]) / 1024.0
                v_h = float(gold_ys[mid_k]) / 1024.0
            else:
                u_h, v_h = 0.5, 0.5
            hm = gnat.NativePropMesh()
            add_swept_tube(
                hm,
                [(x_back - 0.006, -0.076, 0.0), (0.008, -0.052, 0.0), (0.008, 0.052, 0.0), (x_back - 0.006, 0.076, 0.0)],
                [(0.012, 0.012)] * 4,
                mat_slot=0,
                n_seg=10,
            )
            Ph = np.concatenate(hm.P, axis=0).astype(np.float32)
            Nh = np.concatenate(hm.N, axis=0).astype(np.float32)
            UVh = np.column_stack([
                u_h + 0.002 * (np.concatenate(hm.UV, axis=0)[:, 0] - 0.5),
                v_h + 0.002 * (np.concatenate(hm.UV, axis=0)[:, 1] - 0.5),
            ]).astype(np.float32)
            Th = np.concatenate(hm.T, axis=0).astype(np.int32) + len(P_orig)
            P_orig = np.vstack([P_orig, Ph])
            N_orig = np.vstack([N_orig, Nh])
            UV_orig = np.vstack([UV_orig, UVh])
            T_orig = np.vstack([T_orig, Th])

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

    tx_alb = _put_img_jpeg(alb_lin, True, "albedo", subsampling=1)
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
        "asset": {"version": "2.0", "generator": "Krator Voth Meshy 1K PBR Upgrader v2"},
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
    OUT_PROPS_DIR.mkdir(parents=True, exist_ok=True)
    out_path = OUT_PROPS_DIR / f"{prop_id}.glb"
    out_path.write_bytes(
        struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb))
        + struct.pack("<II", len(js), 0x4E4F534A) + js
        + struct.pack("<II", len(binb), 0x004E4942) + binb
    )

    rec = copy.deepcopy(existing_records[prop_id])
    rec["id"] = prop_id
    rec.setdefault("name", rec.get("label", prop_id))
    rec["glb"] = f"pieces/props/{prop_id}.glb"
    rec["godot_native"] = True
    gc.collect()
    return rec


# ===========================================================================================================
# 4. BUILD ALL 50 EXISTING PROPS (22 MESHY 1K UPGRADES + 6 TZINTZUN + 11 DRUM + 11 TORUS/VOTH/ARENA/HAZMAT)
# ===========================================================================================================

def _make_verlet_pennant(l1: float, l2: float, slot_a: int, slot_b: int, hw: float = 0.032) -> Tuple[gnat.NativePropMesh, gnat.NativePropMesh]:
    t1 = gnat.NativePropMesh()
    add_ribbon_banner_z(t1, 0.0, l1, [0.35 * hw, 0.85 * hw, hw, 0.94 * hw, 0.88 * hw], thick=0.0045, mat_slot=slot_a, wave_x=0.006)
    t2 = gnat.NativePropMesh()
    add_ribbon_banner_z(t2, 0.0, l2, [0.88 * hw, 0.92 * hw, 0.72 * hw, 0.45 * hw, 0.12 * hw], thick=0.0040, mat_slot=slot_b, wave_x=-0.008)
    add_lathe_z(t2, [(-0.008, 0.003), (0.0, 0.011), (0.008, 0.003)], n_seg=14, mat_slot=slot_a)
    return t1, t2


def _add_stepped_tzun_halo(mesh: gnat.NativePropMesh, cy: float, r_inner: float, r_outer: float, mat_gold: int, n_rays: int = 12) -> None:
    """Sculpted 3D stepped *Tzun* solar halo ring + triangular sun-rays around `(0, cy, 0)`."""
    pts = []
    for k in range(33):
        ang = 2.0 * math.pi * k / 32.0
        pts.append((0.0, cy + math.sin(ang) * r_inner, math.cos(ang) * r_inner))
    add_swept_tube(mesh, pts, [(0.008, 0.011)] * len(pts), mat_slot=mat_gold, n_seg=10, cap_ends=False)
    for r_i in range(n_rays):
        ang = 2.0 * math.pi * r_i / float(n_rays)
        sy, sz = math.sin(ang), math.cos(ang)
        r_tip = r_outer if (r_i % 2 == 0) else (0.5 * (r_inner + r_outer))
        add_swept_tube(
            mesh,
            [(0.0, cy + sy * r_inner, sz * r_inner), (0.0, cy + sy * r_tip, sz * r_tip)],
            [(0.007, 0.010), (0.0018, 0.0025)],
            mat_slot=mat_gold,
            n_seg=8,
        )


def build_upgraded_50_props(existing_records: Dict[str, Dict[str, Any]]) -> Dict[str, Dict[str, Any]]:
    built: Dict[str, Dict[str, Any]] = {}

    # --- A1: 22 Owner-Curated Meshy Voth & Elegant Court Props -> True 1K PBR + Lengyel Tangents + UV2 ---
    meshy_11_voth = [
        ("msh_voth_eclipse_carapace_shield", True, True),
        ("msh_voth_golden_third_eye_mask_shield", False, True),
        ("msh_voth_jaguar_fang_shield", False, True),
        ("msh_voth_mothwing_aegis", True, True),
        ("msh_voth_sunstep_tower_shield", False, True),
        ("msh_voth_jaguar_claw_axe", False, False),
        ("msh_voth_mothwing_bow_arrows", True, False),
        ("msh_voth_mothwing_arrow", True, False),
        ("msh_voth_obsidian_moonblade", False, False),
        ("msh_voth_solar_mace", False, False),
        ("msh_voth_sun_eater_glaive", False, False),
    ]
    meshy_11_elegant = [
        ("msh_voth_elegant_kilij", False, False),
        ("msh_voth_elegant_kilij_scabbard", False, False),
        ("msh_voth_elegant_sword", False, False),
        ("msh_voth_elegant_sword_scabbard", False, False),
        ("msh_voth_elegant_spear", False, False),
        ("msh_voth_elegant_composite_bow", False, False),
        ("msh_voth_elegant_rectangular_shield", False, True),
        ("msh_voth_elegant_oval_shield", False, True),
        ("msh_voth_elegant_kalkan", False, True),
        ("msh_voth_elegant_buckler", False, True),
        ("msh_voth_elegant_tower_shield", False, True),
    ]
    for pid, z_chit, sp_sh in (meshy_11_voth + meshy_11_elegant):
        built[pid] = upgrade_meshy_voth_prop_1k_pbr(pid, existing_records, zero_chitin_lacquer=z_chit, splice_shield_handle=sp_sh)

    # Shared Royal Tzintzun 1K PBR Material Palette
    tz_mats = [
        {"color": "#e8b838", "metallic": 0.96, "roughness": 0.19, "library": "metal.gold", "relief": "watered_fluted"},
        {"custom_band_fn": band_vothic_royal_inscription("tzintzun . tzhun", "#4d1968", "#f0c448")},
        {"color": "#d8dce4", "metallic": 0.96, "roughness": 0.16, "pattern": "shumari/shamshir-watered-steel", "pat_mix": 0.36},
        {"color": "#1a8c62", "metallic": 0.00, "roughness": 0.18, "pattern": "voth/inlay-jade-gold", "pat_mix": 0.45},
        {"color": "#ffb424", "metallic": 0.04, "roughness": 0.12, "emissive": "#ff9e1c", "emissive_energy": 2.6, "relief": ""},
    ]

    # --- A2: 6 Royal Tzintzun Panoply Props (`tz_scepter`, `tz_scimitar`, `tz_sword`, `tz_axe`, `tz_spear`, `tz_shield`) ---
    # 12. `tz_scepter` (*Sunforged Scepter*: warm radiant solar-amber core & stepped *Tzun* sun-disc halo!)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.52, 0.004), (-0.48, 0.022), (-0.44, 0.017), (0.0, 0.017), (0.58, 0.018), (0.64, 0.032)], n_seg=24, mat_slot=1, flute_amp=0.05, flute_freq=8)
    add_helical_cord(m, -0.14, 0.48, 0.0185, 0.0185, 8.0, 0.0032, mat_slot=0, n_steps=32)
    for yr in (-0.45, -0.15, 0.18, 0.50, 0.63):
        add_lathe_y(m, [(yr - 0.012, 0.022), (yr, 0.027), (yr + 0.012, 0.022)], n_seg=24, mat_slot=0)
    # Stepped Tzun temple-plinth capital (`y = 0.64 .. 0.72`)
    for st_i, (sy, hw_s) in enumerate(((0.655, 0.046), (0.682, 0.038), (0.708, 0.030))):
        m.add_box((0.0, sy, 0.0), (0.022 - 0.003 * st_i, 0.013, hw_s), mat_slot=(0 if st_i % 2 == 0 else 3), bevel=0.003)
    # Radiant glowing solar-amber core (`y = 0.795`) framed inside stepped *Tzun* sun-disc halo (`y = 0.71 .. 0.952`)
    add_lathe_y(m, [(0.745, 0.005), (0.770, 0.038), (0.795, 0.048), (0.820, 0.038), (0.845, 0.005)], n_seg=28, mat_slot=4, scale_xz=(0.72, 1.0))
    _add_stepped_tzun_halo(m, 0.795, 0.068, 0.128, mat_gold=0, n_rays=16)
    m.add_blade([(0.895, 0.0, 0.018, 0.008), (0.930, 0.0, 0.012, 0.006), (0.954, 0.0, 0.002, 0.002)], mat_slot=0)
    built["tz_scepter"] = export_sculpted_prop_glb("tz_scepter", m, tz_mats, {}, existing_records)

    # 13. `tz_scimitar` (`blade: [0.158, 0.86]`, +Z convex edge)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.105, 0.005), (-0.092, 0.025), (-0.072, 0.016), (0.045, 0.016), (0.115, 0.020)], n_seg=20, mat_slot=1, scale_xz=(0.72, 1.15))
    add_helical_cord(m, -0.065, 0.095, 0.013, 0.019, 6.0, 0.003, mat_slot=0, n_steps=22)
    add_lathe_y(m, [(-0.118, 0.004), (-0.102, 0.024), (-0.088, 0.005)], n_seg=18, mat_slot=4)
    add_swept_tube(m, [(0.0, 0.120, -0.076), (0.0, 0.136, 0.0), (0.0, 0.120, 0.082)], [(0.008, 0.010), (0.015, 0.022), (0.008, 0.010)], mat_slot=0, n_seg=14)
    m.add_box((0.0, 0.138, 0.0), (0.016, 0.020, 0.022), mat_slot=3, bevel=0.003)
    add_fullered_blade(
        m,
        [(0.0, 0.150, 0.0), (0.0, 0.30, 0.008), (0.0, 0.48, 0.024), (0.0, 0.66, 0.038), (0.0, 0.79, 0.026), (0.0, 0.860, -0.004)],
        widths=[0.026, 0.027, 0.030, 0.034, 0.024, 0.002],
        thicks=[0.0085, 0.0080, 0.0072, 0.0064, 0.0045, 0.0015],
        edge_dir=(0.0, 0.0, 1.0), mat_blade=2, mat_fuller=1, double_edged=False,
    )
    built["tz_scimitar"] = export_sculpted_prop_glb("tz_scimitar", m, tz_mats, {}, existing_records)

    # 14. `tz_sword` (`blade: [0.202, 0.885]`, straight royal solar sword)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.115, 0.005), (-0.095, 0.028), (-0.070, 0.016), (0.145, 0.017), (0.178, 0.024)], n_seg=22, mat_slot=1, scale_xz=(0.74, 1.15))
    add_helical_cord(m, -0.065, 0.145, 0.0135, 0.020, 7.0, 0.003, mat_slot=0, n_steps=26)
    for st_i, (sy, hw_q) in enumerate(((0.175, 0.096), (0.190, 0.068), (0.202, 0.042))):
        m.add_box((0.0, sy, 0.0), (0.015 - 0.002 * st_i, 0.009, hw_q), mat_slot=0, bevel=0.0025)
    add_lathe_y(m, [(0.172, 0.004), (0.188, 0.020), (0.204, 0.004)], n_seg=18, mat_slot=4)
    add_fullered_blade(
        m,
        [(0.0, 0.202, 0.0), (0.0, 0.38, 0.0), (0.0, 0.58, 0.0), (0.0, 0.76, 0.0), (0.0, 0.84, 0.0), (0.0, 0.885, 0.0)],
        widths=[0.029, 0.027, 0.025, 0.021, 0.013, 0.002],
        thicks=[0.009, 0.008, 0.007, 0.006, 0.004, 0.0015],
        edge_dir=(0.0, 0.0, 1.0), mat_blade=2, mat_fuller=1, double_edged=True,
    )
    built["tz_sword"] = export_sculpted_prop_glb("tz_sword", m, tz_mats, {}, existing_records)

    # 15. `tz_axe` (`support: [0, -0.12, 0, 0, 0.386, 0]`, `blade: [0.49, 0.76]`)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.22, 0.004), (-0.19, 0.024), (-0.16, 0.017), (0.48, 0.018), (0.68, 0.022), (0.72, 0.015)], n_seg=22, mat_slot=1, scale_xz=(0.82, 1.12))
    add_helical_cord(m, -0.14, 0.40, 0.016, 0.021, 9.0, 0.0032, mat_slot=0, n_steps=30)
    m.add_box((0.0, 0.585, 0.0), (0.024, 0.058, 0.036), mat_slot=0, bevel=0.004)
    add_lathe_y(m, [(0.565, 0.004), (0.585, 0.024), (0.605, 0.004)], n_seg=18, mat_slot=4, scale_xz=(1.2, 0.8))
    # Crescent +Z bearded solar axe blade (`y = 0.49 .. 0.71`, `z -> +0.165`) + -Z solar spike + apex spear point (`0.76`)
    add_fullered_blade(
        m,
        [(0.0, 0.490, 0.135), (0.0, 0.545, 0.162), (0.0, 0.605, 0.168), (0.0, 0.665, 0.152), (0.0, 0.710, 0.115)],
        widths=[0.012, 0.048, 0.062, 0.048, 0.012],
        thicks=[0.004, 0.010, 0.012, 0.010, 0.004],
        edge_dir=(0.0, 0.0, 1.0), mat_blade=2, mat_fuller=0, double_edged=False,
    )
    add_swept_tube(m, [(0.0, 0.585, 0.015), (0.0, 0.585, 0.115)], [(0.012, 0.034), (0.009, 0.052)], mat_slot=0, n_seg=12)
    add_swept_tube(m, [(0.0, 0.585, -0.018), (0.0, 0.595, -0.095), (0.0, 0.575, -0.135)], [(0.011, 0.022), (0.008, 0.014), (0.002, 0.003)], mat_slot=0, n_seg=10)
    m.add_blade([(0.68, 0.0, 0.018, 0.009), (0.725, 0.0, 0.014, 0.007), (0.760, 0.0, 0.002, 0.002)], mat_slot=2)
    built["tz_axe"] = export_sculpted_prop_glb("tz_axe", m, tz_mats, {}, existing_records)

    # 16. `tz_spear` (`support: [0, 0.3, 0, 0, 0.606, 0]`, `blade: [0.72, 1.365]`, Verlet `Tassel_0 -> Tassel_0_tip`)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.66, 0.004), (-0.58, 0.020), (-0.52, 0.017), (0.70, 0.0175), (0.75, 0.028)], n_seg=22, mat_slot=1, flute_amp=0.04, flute_freq=8)
    add_helical_cord(m, 0.22, 0.65, 0.0185, 0.0185, 8.0, 0.0032, mat_slot=0, n_steps=28)
    _add_stepped_tzun_halo(m, 0.755, 0.032, 0.068, mat_gold=0, n_rays=8)
    add_fullered_blade(
        m,
        [(0.0, 0.76, 0.0), (0.0, 0.88, 0.0), (0.0, 1.04, 0.0), (0.0, 1.22, 0.0), (0.0, 1.365, 0.0)],
        widths=[0.022, 0.038, 0.032, 0.019, 0.002],
        thicks=[0.011, 0.012, 0.010, 0.007, 0.002],
        edge_dir=(0.0, 0.0, 1.0), mat_blade=2, mat_fuller=0, double_edged=True,
    )
    t1_sp, t2_sp = _make_verlet_pennant(0.145, 0.185, 1, 0)
    built["tz_spear"] = export_sculpted_prop_glb("tz_spear", m, tz_mats, {}, existing_records, tassel_spec=((0.0, 0.735, -0.028), 0.145, 0.185, t1_sp, t2_sp))

    # 17. `tz_shield` (`L`, `low_turn: 90`, Royal Tzintzun stepped-sun & solar-amber shield)
    m = gnat.NativePropMesh()
    n_seg_s = 32
    tz_rings = [(0.002, 0.125, 4), (0.068, 0.112, 4), (0.072, 0.098, 0), (0.125, 0.088, 0), (0.130, 0.084, 1), (0.295, 0.062, 1), (0.300, 0.060, 3), (0.365, 0.048, 3), (0.370, 0.048, 0), (0.425, 0.038, 0)]
    for si_r in range(len(tz_rings) - 1):
        r0_s, z0_s, m_f = tz_rings[si_r]
        r1_s, z1_s, _ = tz_rings[si_r + 1]
        for is_b, dz_b, ms_u in ((False, 0.0, m_f), (True, -0.012, 1)):
            gs = np.zeros((2, n_seg_s + 1, 3), dtype=np.float32)
            uvs = np.zeros((2, n_seg_s + 1, 2), dtype=np.float32)
            uv2s = np.zeros((2, n_seg_s + 1, 2), dtype=np.float32)
            for ri_s, (rv, zv) in enumerate(((r0_s, z0_s), (r1_s, z1_s))):
                for cj_s in range(n_seg_s + 1):
                    ang = (cj_s % n_seg_s) * (2.0 * math.pi / n_seg_s)
                    gs[ri_s, cj_s] = (math.cos(ang) * rv, math.sin(ang) * rv, zv + dz_b)
                    uvs[ri_s, cj_s] = (cj_s / float(n_seg_s), rv / 0.425)
                    uv2s[ri_s, cj_s] = (0.0, 2.0 * (rv / 0.425) - 1.0)
            m._append_grid(gs, uvs, ms_u, flip=(not is_b), uv2s=uv2s)
    for kr in range(16):
        ang = 2.0 * math.pi * kr / 16.0
        cx_s, cy_s = math.cos(ang), math.sin(ang)
        r_end = 0.360 if (kr % 2 == 0) else 0.255
        add_swept_tube(m, [(cx_s * 0.115, cy_s * 0.115, 0.092), (cx_s * r_end, cy_s * r_end, 0.056)], [(0.008, 0.012), (0.0025, 0.004)], mat_slot=0, n_seg=8)
    add_shield_rear_grip(m, 0.042, mat_bar=0, mat_strap=1)
    apply_shield_left_hand_basis(m)
    built["tz_shield"] = export_sculpted_prop_glb("tz_shield", m, tz_mats, {}, existing_records)

    # --- A3: 11 Militarist Scrap-Vothic *Drum* Props (`0%` bongo drums! Rail-steel, rusted barrel steel, Blïtrit purple, ash-white Vothic diamonds & tallies) ---
    drum_mats = [
        {"color": "#8b9098", "metallic": 0.94, "roughness": 0.24, "library": "metal.steel.hammered", "relief": "watered_fluted"},
        {"color": "#62422c", "metallic": 0.85, "roughness": 0.52, "library": "metal.painted.chipped", "relief": "quilted_kazaghand"},
        {"custom_band_fn": band_drum_blazon("drïm . tzintzun . voth", "#5e3e29")},
        {"color": "#482424", "metallic": 0.00, "roughness": 0.68, "library": "leather.cuir_bouilli", "relief": "pleated_hakama"},
        {"color": "#4d1968", "metallic": 0.00, "roughness": 0.28, "pattern": "voth/blitrit-diamond-brocade", "pat_mix": 0.52},
    ]

    # 18. `msh_voth_drum_rail_sword` (`sheath: "msh_voth_drum_rail_sword_scabbard"`, `blade: [0.059, 0.815]`)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.145, 0.006), (-0.125, 0.026), (-0.105, 0.016), (0.045, 0.016), (0.056, 0.020)], n_seg=22, mat_slot=3, scale_xz=(0.76, 1.14))
    add_helical_cord(m, -0.095, 0.042, 0.014, 0.0195, 8.0, 0.0032, mat_slot=4, n_steps=34, n_seg=10)
    m.add_box((0.0, -0.132, 0.0), (0.020, 0.018, 0.024), mat_slot=1, bevel=0.003)  # Salvaged hex-nut pommel
    m.add_box((0.0, 0.056, 0.0), (0.018, 0.014, 0.078), mat_slot=1, bevel=0.003)   # Bolted track-fishplate crossguard
    for sz_b in (-0.052, 0.052):
        add_lathe_y(m, [(0.046, 0.007), (0.066, 0.007)], n_seg=12, mat_slot=0, offset=(0.0, 0.0, sz_b))
    add_fullered_blade(
        m,
        [(0.0, 0.062, 0.0), (0.0, 0.20, 0.0), (0.0, 0.36, 0.0), (0.0, 0.52, 0.0), (0.0, 0.68, 0.0), (0.0, 0.76, 0.0), (0.0, 0.815, 0.0)],
        widths=[0.030, 0.029, 0.028, 0.027, 0.024, 0.016, 0.002],
        thicks=[0.010, 0.0095, 0.009, 0.0085, 0.0075, 0.005, 0.0016],
        edge_dir=(0.0, 0.0, 1.0), mat_blade=0, mat_fuller=2, double_edged=True,
    )
    built["msh_voth_drum_rail_sword"] = export_sculpted_prop_glb("msh_voth_drum_rail_sword", m, drum_mats, {}, existing_records)

    # 19. `msh_voth_drum_rail_sword_scabbard` (`L`, `kind: "sheath"`, `for_weapon: "msh_voth_drum_rail_sword"`)
    m = gnat.NativePropMesh()
    add_swept_tube(
        m,
        [(0.0, 0.052, 0.0), (0.0, -0.08, 0.0), (0.0, -0.22, 0.0), (0.0, -0.38, 0.0), (0.0, -0.54, 0.0), (0.0, -0.66, 0.0), (0.0, -0.71, 0.0)],
        [(0.015, 0.034), (0.0145, 0.033), (0.014, 0.032), (0.0135, 0.030), (0.0125, 0.028), (0.010, 0.020), (0.006, 0.010)],
        mat_slot=3, n_seg=24,
    )
    add_helical_cord(m, -0.44, -0.10, 0.016, 0.033, 8.0, 0.0032, mat_slot=4, n_steps=34, n_seg=10)
    for yb_s, hb_s, ms_s in ((0.015, 0.038, 1), (-0.24, 0.095, 2), (-0.48, 0.032, 4), (-0.65, 0.058, 1)):
        m.add_box((0.0, yb_s, 0.0), (0.0165, hb_s, 0.035), mat_slot=ms_s, bevel=0.003)
    for yr_r in (0.005, -0.48):
        r_pts = [(0.0, yr_r + math.sin(2.0 * math.pi * k / 16.0) * 0.020, -0.044 + math.cos(2.0 * math.pi * k / 16.0) * 0.020) for k in range(17)]
        add_swept_tube(m, r_pts, [(0.0045, 0.0045)] * len(r_pts), mat_slot=0, n_seg=8, cap_ends=False)
    built["msh_voth_drum_rail_sword_scabbard"] = export_sculpted_prop_glb("msh_voth_drum_rail_sword_scabbard", m, drum_mats, {}, existing_records)

    # 20. `msh_voth_drum_barrel_shield` (`L`, `low_turn: 90`: cut 55-gallon ribbed oil-drum stave shield + Vothic diamond & tallies)
    m = gnat.NativePropMesh()
    add_curved_panel_grid(m, hw=0.41, hh=0.39, z_front=0.038, camber_z=0.058, thick=0.011, mat_front=2, mat_back=1, nx=18, ny=20, corrug_amp=0.009, corrug_freq=6)
    for sy_c in (-0.385, -0.13, 0.13, 0.385):
        pts_c = [(xv, sy_c, 0.044 + 0.058 * (1.0 - (xv / 0.41) ** 2)) for xv in np.linspace(-0.41, 0.41, 15)]
        add_swept_tube(m, pts_c, [(0.009, 0.011)] * len(pts_c), mat_slot=0, n_seg=10)
    for sx_r in (-0.405, 0.405):
        add_swept_tube(m, [(sx_r, -0.39, 0.038), (sx_r, 0.39, 0.038)], [(0.010, 0.010)] * 2, mat_slot=1, n_seg=10)
    add_shield_rear_grip(m, 0.040, mat_bar=0, mat_strap=3)
    apply_shield_left_hand_basis(m)
    built["msh_voth_drum_barrel_shield"] = export_sculpted_prop_glb("msh_voth_drum_barrel_shield", m, drum_mats, {}, existing_records)

    # 21. `msh_voth_drum_panel_shield` (`L`, `low_turn: 90`: riveted arcology louver & hatch-plate shield)
    m = gnat.NativePropMesh()
    add_curved_panel_grid(m, hw=0.36, hh=0.45, z_front=0.040, camber_z=0.036, thick=0.012, mat_front=2, mat_back=1, nx=16, ny=18)
    for sx_f in (-0.355, 0.355):
        m.add_box((sx_f, 0.0, 0.042), (0.016, 0.455, 0.016), mat_slot=0, bevel=0.003)
    for sy_f in (-0.445, 0.445):
        m.add_box((0.0, sy_f, 0.042), (0.365, 0.016, 0.016), mat_slot=0, bevel=0.003)
    for ly in (-0.32, -0.24, 0.26, 0.34):
        m.add_box((0.0, ly, 0.072), (0.28, 0.016, 0.010), mat_slot=1, bevel=0.002)
    add_shield_rear_grip(m, 0.040, mat_bar=0, mat_strap=3)
    apply_shield_left_hand_basis(m)
    built["msh_voth_drum_panel_shield"] = export_sculpted_prop_glb("msh_voth_drum_panel_shield", m, drum_mats, {}, existing_records)

    # 22. `msh_voth_drum_tower_panel_shield` (`L`, `low_turn: 90`: tall curved arcology bulkhead bastion shield)
    m = gnat.NativePropMesh()
    add_curved_panel_grid(m, hw=0.295, hh=0.525, z_front=0.036, camber_z=0.056, thick=0.013, mat_front=2, mat_back=1, nx=16, ny=22)
    for sx_f in (-0.290, 0.290):
        add_swept_tube(m, [(sx_f, -0.525, 0.036), (sx_f, 0.525, 0.036)], [(0.013, 0.015)] * 2, mat_slot=0, n_seg=10)
    for sy_b in (-0.515, -0.18, 0.18, 0.515):
        pts_b = [(xv, sy_b, 0.042 + 0.056 * (1.0 - (xv / 0.295) ** 2)) for xv in np.linspace(-0.29, 0.29, 13)]
        add_swept_tube(m, pts_b, [(0.008, 0.012)] * len(pts_b), mat_slot=(4 if abs(sy_b) < 0.25 else 0), n_seg=8)
    add_shield_rear_grip(m, 0.042, mat_bar=0, mat_strap=3)
    apply_shield_left_hand_basis(m)
    built["msh_voth_drum_tower_panel_shield"] = export_sculpted_prop_glb("msh_voth_drum_tower_panel_shield", m, drum_mats, {}, existing_records)

    # 23. `msh_voth_drum_door_shield` (`L`, `low_turn: 90`: salvaged transit-bulkhead door shield w/ armored upper view-port cutout!)
    m = gnat.NativePropMesh()
    add_curved_panel_grid(
        m, hw=0.34, hh=0.51, z_front=0.038, camber_z=0.030, thick=0.014, mat_front=2, mat_back=1,
        window_hole=(-0.18, 0.18, 0.24, 0.39),
    )
    # Armored window coaming + protective vertical rebar grille bars + dogging latch handle
    for sy_w in (0.24, 0.39):
        m.add_box((0.0, sy_w, 0.062), (0.20, 0.015, 0.016), mat_slot=0, bevel=0.003)
    for sx_b in (-0.12, 0.0, 0.12):
        add_swept_tube(m, [(sx_b, 0.23, 0.062), (sx_b, 0.40, 0.062)], [(0.006, 0.006)] * 2, mat_slot=0, n_seg=8)
    add_swept_tube(m, [(0.22, -0.02, 0.065), (0.22, -0.02, 0.095), (0.12, -0.02, 0.095)], [(0.010, 0.010)] * 3, mat_slot=0, n_seg=10)
    add_shield_rear_grip(m, 0.038, mat_bar=0, mat_strap=3)
    apply_shield_left_hand_basis(m)
    built["msh_voth_drum_door_shield"] = export_sculpted_prop_glb("msh_voth_drum_door_shield", m, drum_mats, {}, existing_records)

    # 24. `msh_voth_drum_hubcap_shield` (`L`, `low_turn: 90`: dished haul-truck wheel rim, chrome hubcap boss, lug bolts & tyre tread rim)
    m = gnat.NativePropMesh()
    n_seg_h = 32
    hub_rings = [(0.002, 0.112, 0), (0.088, 0.096, 0), (0.094, 0.072, 1), (0.145, 0.070, 4), (0.295, 0.054, 2), (0.315, 0.056, 0), (0.370, 0.044, 3)]
    for si_r in range(len(hub_rings) - 1):
        r0_h, z0_h, m_f = hub_rings[si_r]
        r1_h, z1_h, _ = hub_rings[si_r + 1]
        for is_b, dz_b, ms_u in ((False, 0.0, m_f), (True, -0.012, 1)):
            gs = np.zeros((2, n_seg_h + 1, 3), dtype=np.float32)
            uvs = np.zeros((2, n_seg_h + 1, 2), dtype=np.float32)
            uv2s = np.zeros((2, n_seg_h + 1, 2), dtype=np.float32)
            for ri_s, (rv, zv) in enumerate(((r0_h, z0_h), (r1_h, z1_h))):
                for cj_s in range(n_seg_h + 1):
                    ang = (cj_s % n_seg_h) * (2.0 * math.pi / n_seg_h)
                    gs[ri_s, cj_s] = (math.cos(ang) * rv, math.sin(ang) * rv, zv + dz_b)
                    uvs[ri_s, cj_s] = (cj_s / float(n_seg_h), rv / 0.370)
                    uv2s[ri_s, cj_s] = (0.0, 2.0 * (rv / 0.370) - 1.0)
            m._append_grid(gs, uvs, ms_u, flip=(not is_b), uv2s=uv2s)
    for kl in range(8):
        ang = 2.0 * math.pi * kl / 8.0
        m.add_box((math.cos(ang) * 0.118, math.sin(ang) * 0.118, 0.078), (0.012, 0.012, 0.012), mat_slot=0, bevel=0.003)
    add_shield_rear_grip(m, 0.042, mat_bar=0, mat_strap=3)
    apply_shield_left_hand_basis(m)
    built["msh_voth_drum_hubcap_shield"] = export_sculpted_prop_glb("msh_voth_drum_hubcap_shield", m, drum_mats, {}, existing_records)

    # 25. `msh_voth_drum_curved_blade` (`blade: [0.056, 0.884]`, forged leaf-spring sabre w/ rebar knuckle-bow & +Z convex edge)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.095, 0.005), (-0.080, 0.022), (-0.055, 0.015), (0.045, 0.016)], n_seg=22, mat_slot=3, scale_xz=(0.76, 1.15))
    add_helical_cord(m, -0.060, 0.040, 0.013, 0.019, 7.0, 0.003, mat_slot=4, n_steps=32, n_seg=10)
    add_swept_tube(m, [(0.0, -0.082, 0.012), (0.0, -0.055, 0.056), (0.0, 0.015, 0.062), (0.0, 0.052, 0.032), (0.0, 0.054, -0.042)], [(0.007, 0.007)] * 5, mat_slot=1, n_seg=12, flute_amp=0.14, flute_freq=4)
    add_fullered_blade(
        m,
        [(0.0, 0.056, 0.0), (0.0, 0.20, 0.005), (0.0, 0.36, 0.012), (0.0, 0.52, 0.022), (0.0, 0.68, 0.028), (0.0, 0.82, 0.016), (0.0, 0.884, -0.008)],
        widths=[0.028, 0.029, 0.032, 0.035, 0.038, 0.026, 0.003],
        thicks=[0.009, 0.0088, 0.0084, 0.008, 0.007, 0.005, 0.0018],
        edge_dir=(0.0, 0.0, 1.0), mat_blade=0, mat_fuller=2, double_edged=False,
    )
    built["msh_voth_drum_curved_blade"] = export_sculpted_prop_glb("msh_voth_drum_curved_blade", m, drum_mats, {}, existing_records)

    # 26. `msh_voth_drum_signpost_staff` (`support: [0, 0.25, 0, 0, 0.666, 0]`, `blade: [0.783, 1.248]`, Vothic diamond signpost halberd!)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.66, 0.004), (-0.60, 0.020), (-0.55, 0.017), (0.82, 0.0175), (1.16, 0.016), (1.248, 0.003)], n_seg=20, mat_slot=0)
    add_helical_cord(m, 0.18, 0.68, 0.0185, 0.0185, 9.0, 0.0034, mat_slot=3, n_steps=30)
    for yr in (0.18, 0.44, 0.68, 0.80):
        add_lathe_y(m, [(yr - 0.014, 0.021), (yr, 0.023), (yr + 0.014, 0.021)], n_seg=18, mat_slot=4)
    # Sharpened diamond highway/arcology sign-plate cleaver head (`y = 0.785 .. 1.185`, `+Z` sharpened edge) w/ Vothic blazon!
    add_fullered_blade(
        m,
        [(0.0, 0.785, 0.022), (0.0, 0.90, 0.088), (0.0, 0.99, 0.118), (0.0, 1.09, 0.085), (0.0, 1.185, 0.018)],
        widths=[0.016, 0.068, 0.095, 0.068, 0.014],
        thicks=[0.005, 0.008, 0.009, 0.008, 0.005],
        edge_dir=(0.0, 0.0, 1.0), mat_blade=2, mat_fuller=0, double_edged=False,
    )
    for by_s in (0.86, 0.99, 1.11):
        m.add_box((0.0, by_s, 0.0), (0.022, 0.014, 0.024), mat_slot=1, bevel=0.003)
    t1_sg, t2_sg = _make_verlet_pennant(0.135, 0.165, 4, 3, hw=0.028)
    built["msh_voth_drum_signpost_staff"] = export_sculpted_prop_glb(
        "msh_voth_drum_signpost_staff", m, drum_mats, {}, existing_records,
        tassel_spec=((0.0, 0.780, -0.024), 0.135, 0.165, t1_sg, t2_sg),
    )

    # 27. `msh_voth_drum_boiler_blunderbuss` (`grip: "trigger"`, `+Z` barrel, `support`, `stock`)
    m = gnat.NativePropMesh()
    add_swept_tube(
        m,
        [(0.0, -0.085, -0.385), (0.0, -0.055, -0.24), (0.0, -0.022, -0.10), (0.0, 0.018, 0.04), (0.0, 0.028, 0.36)],
        [(0.022, 0.052), (0.020, 0.042), (0.019, 0.028), (0.022, 0.026), (0.018, 0.020)],
        mat_slot=3, n_seg=16,
    )
    # Seamless high-pressure boiler-pipe barrel (`z = -0.04 .. +0.652`) flaring into flared bell muzzle at `+Z`
    add_lathe_z(
        m,
        [(-0.04, 0.024), (0.06, 0.024), (0.38, 0.021), (0.52, 0.022), (0.60, 0.036), (0.652, 0.054), (0.648, 0.044), (0.56, 0.018)],
        n_seg=24, mat_slot=0, offset=(0.0, 0.056, 0.0),
    )
    for zb_b, ms_b in ((0.08, 2), (0.24, 4), (0.40, 1)):
        add_lathe_z(m, [(zb_b - 0.022, 0.027), (zb_b, 0.029), (zb_b + 0.022, 0.027)], n_seg=20, mat_slot=ms_b, offset=(0.0, 0.056, 0.0))
    # Trigger guard + side boiler pressure-gauge lockplate
    add_swept_tube(m, [(0.0, 0.005, -0.055), (0.0, -0.042, -0.015), (0.0, -0.038, 0.035), (0.0, 0.012, 0.055)], [(0.005, 0.008)] * 4, mat_slot=1, n_seg=10)
    add_lathe_z(m, [(-0.008, 0.022), (0.008, 0.022)], n_seg=16, mat_slot=1, offset=(0.026, 0.048, 0.02))
    built["msh_voth_drum_boiler_blunderbuss"] = export_sculpted_prop_glb("msh_voth_drum_boiler_blunderbuss", m, drum_mats, {}, existing_records)

    # 28. `msh_voth_drum_rivet_flail_maul` (`blade: [0.52, 0.74]`, hoist-chain & crane-pinion gear flail-maul w/ Verlet `Tassel_0 -> Tassel_0_tip`)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.31, 0.005), (-0.28, 0.026), (-0.25, 0.018), (0.56, 0.019), (0.68, 0.028), (0.735, 0.020)], n_seg=20, mat_slot=0)
    add_helical_cord(m, -0.18, 0.30, 0.020, 0.020, 9.0, 0.0034, mat_slot=3, n_steps=28)
    for yr in (-0.19, 0.06, 0.31, 0.56):
        add_lathe_y(m, [(yr - 0.016, 0.023), (yr, 0.025), (yr + 0.016, 0.023)], n_seg=18, mat_slot=(2 if yr > 0.4 else 4))
    # Dynamic 3-node Verlet hoist-chain (`l1=0.14`) + heavy toothed crane-pinion gear-maul head (`l2=0.16`)
    m_ch = gnat.NativePropMesh()
    add_swept_tube(m_ch, [(0.0, 0.0, 0.0), (0.0, 0.0, 0.07), (0.0, 0.0, 0.14)], [(0.012, 0.016)] * 3, mat_slot=1, n_seg=12, flute_amp=0.28, flute_freq=4, twist_rad=16.0)
    m_gr = gnat.NativePropMesh()
    add_swept_tube(m_gr, [(0.0, 0.0, 0.0), (0.0, 0.0, 0.055)], [(0.011, 0.014)] * 2, mat_slot=1, n_seg=10)
    add_lathe_z(m_gr, [(0.045, 0.012), (0.065, 0.062), (0.105, 0.074), (0.145, 0.062), (0.162, 0.010)], n_seg=24, mat_slot=0, flute_amp=0.18, flute_freq=10)
    add_lathe_z(m_gr, [(0.078, 0.078), (0.132, 0.078)], n_seg=20, mat_slot=2, flute_amp=0.22, flute_freq=10)
    built["msh_voth_drum_rivet_flail_maul"] = export_sculpted_prop_glb(
        "msh_voth_drum_rivet_flail_maul", m, drum_mats, {}, existing_records,
        tassel_spec=((0.0, 0.715, 0.026), 0.140, 0.162, m_ch, m_gr),
    )

    # --- A4: 11 Upgraded Torus, Voth Gunpowder/Azoth/Assassin, Arena, Manhunter & Hazmat Props ---
    # 29. `msh_voth_torus_leafspring_arbalest` (100% Rinkvolk Torus: sunlit ceramic-white polymer, orchard ash, moss-green & amber-cider, 0% rust!)
    torus_mats = [
        {"custom_band_fn": band_rinkvolk_fruitvine("#f4f0e6")},
        {"color": "#b8844c", "metallic": 0.00, "roughness": 0.44, "library": "wood.cedar.moorish", "relief": "pleated_hakama"},
        {"color": "#4b6b3c", "metallic": 0.00, "roughness": 0.62, "library": "cloth.cotton.coarse", "relief": "quilted_kazaghand"},
        {"color": "#d6922c", "metallic": 0.91, "roughness": 0.24, "library": "metal.brass", "relief": "watered_fluted"},
        {"color": "#ede9df", "metallic": 0.00, "roughness": 0.20, "relief": "watered_fluted"},
    ]
    m = gnat.NativePropMesh()
    # Seasoned golden orchard ash stock (`z = -0.335 .. +0.46`) + sunlit ceramic-white cheekpiece & prod mount
    add_swept_tube(
        m,
        [(0.0, -0.025, -0.335), (0.0, 0.015, -0.18), (0.0, 0.032, 0.0), (0.0, 0.042, 0.24), (0.0, 0.045, 0.46)],
        [(0.020, 0.048), (0.019, 0.038), (0.020, 0.030), (0.018, 0.026), (0.016, 0.022)],
        mat_slot=1, n_seg=16,
    )
    m.add_box((0.0, 0.048, -0.21), (0.022, 0.018, 0.095), mat_slot=0, bevel=0.004)
    m.add_box((0.0, 0.046, 0.41), (0.034, 0.028, 0.052), mat_slot=0, bevel=0.004)
    add_helical_cord(m, 0.08, 0.30, 0.021, 0.028, 6.0, 0.0032, mat_slot=2, n_steps=22, axis="z", offset=(0.0, 0.042, 0.0))
    # Sunlit ceramic-white laminated composite prod (`x = -0.355 .. +0.355` at `z = 0.42 -> 0.20`) + taut bowstring + amber-cider stirrup & bolt
    prod_pts = [(-0.355, 0.048, 0.205), (-0.22, 0.048, 0.365), (0.0, 0.048, 0.432), (0.22, 0.048, 0.365), (0.355, 0.048, 0.205)]
    add_swept_tube(m, prod_pts, [(0.008, 0.015), (0.012, 0.024), (0.016, 0.030), (0.012, 0.024), (0.008, 0.015)], mat_slot=4, n_seg=14)
    add_swept_tube(m, [(-0.352, 0.052, 0.205), (0.0, 0.056, 0.065), (0.352, 0.052, 0.205)], [(0.0028, 0.0028)] * 3, mat_slot=2, n_seg=8)
    add_swept_tube(m, [(-0.042, 0.045, 0.455), (-0.052, 0.045, 0.528), (0.052, 0.045, 0.528), (0.042, 0.045, 0.455)], [(0.0055, 0.0055)] * 4, mat_slot=3, n_seg=10)
    add_swept_tube(m, [(0.0, 0.062, 0.06), (0.0, 0.062, 0.49), (0.0, 0.062, 0.532)], [(0.005, 0.005), (0.005, 0.005), (0.001, 0.001)], mat_slot=3, n_seg=10)
    add_swept_tube(m, [(0.0, 0.018, -0.045), (0.0, -0.038, 0.0), (0.0, 0.024, 0.048)], [(0.005, 0.007)] * 3, mat_slot=3, n_seg=10)
    built["msh_voth_torus_leafspring_arbalest"] = export_sculpted_prop_glb("msh_voth_torus_leafspring_arbalest", m, torus_mats, {}, existing_records)

    # 41. `msh_voth_janissary_solar_tufek` (`grip: "trigger"`, `+Z` octagonal damascened barrel & Blïtrit purple/gold stock)
    m = gnat.NativePropMesh()
    add_swept_tube(
        m,
        [(0.0, -0.095, -0.388), (0.0, -0.072, -0.30), (0.0, -0.052, -0.22), (0.0, -0.015, -0.08), (0.0, 0.025, 0.12), (0.0, 0.032, 0.42), (0.0, 0.036, 0.68)],
        [(0.021, 0.050), (0.020, 0.044), (0.019, 0.038), (0.018, 0.026), (0.018, 0.022), (0.016, 0.019), (0.014, 0.016)],
        mat_slot=1, n_seg=20,
    )
    add_lathe_z(m, [(-0.04, 0.019), (0.24, 0.0175), (0.48, 0.016), (0.72, 0.015), (0.92, 0.0145), (0.982, 0.020), (0.975, 0.011)], n_seg=22, mat_slot=2, offset=(0.0, 0.056, 0.0), flute_amp=0.04, flute_freq=8)
    add_lathe_z(m, [(0.18, 0.005), (0.88, 0.005), (0.90, 0.007)], n_seg=12, mat_slot=0, offset=(0.0, 0.034, 0.0))  # Gilded ramrod
    for zb_t in (0.12, 0.34, 0.56, 0.78):
        add_lathe_z(m, [(zb_t - 0.018, 0.020), (zb_t, 0.022), (zb_t + 0.018, 0.020)], n_seg=20, mat_slot=0, offset=(0.0, 0.056, 0.0))
    m.add_box((0.0, 0.082, 0.18), (0.012, 0.016, 0.022), mat_slot=0, bevel=0.002)
    add_swept_tube(m, [(0.020, 0.052, -0.02), (0.022, 0.085, 0.01), (0.020, 0.072, 0.035)], [(0.005, 0.007)] * 3, mat_slot=0, n_seg=10)
    add_swept_tube(m, [(0.0, 0.008, -0.05), (0.0, -0.042, 0.0), (0.0, 0.016, 0.055)], [(0.005, 0.007)] * 3, mat_slot=0, n_seg=12)
    built["msh_voth_janissary_solar_tufek"] = export_sculpted_prop_glb("msh_voth_janissary_solar_tufek", m, tz_mats, {}, existing_records)

    # 42. `msh_voth_azoth_macahuitl_greatsword` (`blade: [0.08, 1.04]`, 16 prismatic volcanic obsidian *itztli* blades!)
    az_mats = [
        {"color": "#16181e", "metallic": 0.04, "roughness": 0.11, "relief": "watered_fluted"},
        {"custom_band_fn": band_vothic_royal_inscription("azoth . tzintzun", "#4d1968", "#e8b838")},
        {"color": "#e6b438", "metallic": 0.95, "roughness": 0.20, "library": "metal.gold", "relief": "watered_fluted"},
        {"color": "#4f2f1d", "metallic": 0.00, "roughness": 0.52, "library": "wood.mahogany", "relief": "pleated_hakama"},
    ]
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.28, 0.005), (-0.25, 0.028), (-0.22, 0.017), (0.06, 0.018), (0.085, 0.026)], n_seg=20, mat_slot=3, scale_xz=(0.76, 1.15))
    add_helical_cord(m, -0.21, 0.05, 0.015, 0.021, 8.0, 0.0032, mat_slot=2, n_steps=28)
    m.add_box((0.0, 0.085, 0.0), (0.020, 0.018, 0.068), mat_slot=2, bevel=0.003)
    # Sculpted hardwood & Blïtrit-inscribed paddle core (`y = 0.095 .. 1.01`) + 8 pairs of razor obsidian *itztli* teeth (`±Z -> ±0.088`)
    m.add_box((0.0, 0.550, 0.0), (0.015, 0.455, 0.044), mat_slot=1, bevel=0.004)
    for kt in range(8):
        yt = 0.155 + kt * 0.106
        for sgn in (-1.0, 1.0):
            add_fullered_blade(
                m,
                [(0.0, yt - 0.044, sgn * 0.056), (0.0, yt, sgn * 0.068), (0.0, yt + 0.044, sgn * 0.056)],
                widths=[0.022, 0.024, 0.022],
                thicks=[0.007, 0.009, 0.007],
                edge_dir=(0.0, 0.0, sgn), mat_blade=0, double_edged=False,
            )
    m.add_blade([(0.995, 0.0, 0.036, 0.012), (1.035, 0.0, 0.004, 0.003)], mat_slot=2)
    built["msh_voth_azoth_macahuitl_greatsword"] = export_sculpted_prop_glb("msh_voth_azoth_macahuitl_greatsword", m, az_mats, {}, existing_records)

    # 43. `vth_assassin_curved_glaive` (`blade: [0.34, 1.02]`, `support: [0, -0.26, 0, 0, 0.14, 0]`, dark-Damascus pole-glaive)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.86, 0.004), (-0.79, 0.020), (-0.74, 0.0165), (0.31, 0.017), (0.35, 0.026)], n_seg=22, mat_slot=1, flute_amp=0.04, flute_freq=8)
    add_helical_cord(m, -0.32, 0.22, 0.018, 0.018, 9.0, 0.0032, mat_slot=0, n_steps=30)
    m.add_box((0.0, 0.345, 0.0), (0.018, 0.022, 0.056), mat_slot=0, bevel=0.003)
    add_fullered_blade(
        m,
        [(0.0, 0.355, 0.0), (0.0, 0.52, 0.012), (0.0, 0.70, 0.034), (0.0, 0.88, 0.046), (0.0, 0.97, 0.024), (0.0, 1.020, -0.008)],
        widths=[0.030, 0.036, 0.044, 0.048, 0.028, 0.003],
        thicks=[0.010, 0.0095, 0.0085, 0.0075, 0.005, 0.0018],
        edge_dir=(0.0, 0.0, 1.0), mat_blade=2, mat_fuller=1, double_edged=False,
    )
    t1_as, t2_as = _make_verlet_pennant(0.135, 0.165, 1, 0, hw=0.024)
    built["vth_assassin_curved_glaive"] = export_sculpted_prop_glb(
        "vth_assassin_curved_glaive", m, tz_mats, {}, existing_records,
        tassel_spec=((0.0, 0.330, -0.026), 0.135, 0.165, t1_as, t2_as),
    )

    # Arena / Manhunter / Hazmat Shared Palettes
    arena_mats = [
        {"color": "#cd853f", "metallic": 0.92, "roughness": 0.26, "library": "metal.bronze.cast", "relief": "watered_fluted"},
        {"color": "#e5dac0", "metallic": 0.00, "roughness": 0.38, "library": "bone.ivory", "relief": "pleated_hakama"},
        {"color": "#5c3c24", "metallic": 0.00, "roughness": 0.58, "library": "wood.weathered_brown_planks", "relief": "pleated_hakama"},
        {"color": "#9c2224", "metallic": 0.00, "roughness": 0.68, "library": "cloth.wool.fulled", "relief": "quilted_kazaghand"},
        {"color": "#5c626b", "metallic": 0.90, "roughness": 0.36, "library": "metal.steel.hammered", "relief": "watered_fluted"},
    ]

    # 44. `msh_arena_retiarius_trident` (`blade: [0.82, 1.28]`, barbed 3-prong bronze *fuscina* + Verlet ribbon)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.68, 0.004), (-0.60, 0.020), (-0.54, 0.017), (0.80, 0.0175), (0.85, 0.026)], n_seg=20, mat_slot=2)
    add_helical_cord(m, 0.20, 0.74, 0.0185, 0.0185, 9.0, 0.0032, mat_slot=3, n_steps=30)
    add_swept_tube(m, [(0.0, 0.88, -0.145), (0.0, 0.85, -0.07), (0.0, 0.84, 0.0), (0.0, 0.85, 0.07), (0.0, 0.88, 0.145)], [(0.011, 0.013)] * 5, mat_slot=0, n_seg=12)
    for z_p, y_top in ((-0.145, 1.245), (0.0, 1.280), (0.145, 1.245)):
        add_swept_tube(m, [(0.0, 0.86, z_p), (0.0, 1.16, z_p), (0.0, y_top, z_p)], [(0.011, 0.011), (0.009, 0.009), (0.0018, 0.0018)], mat_slot=0, n_seg=12)
        for sgn_b in (-1.0, 1.0):
            add_swept_tube(m, [(0.0, y_top - 0.055, z_p), (0.0, y_top - 0.105, z_p + sgn_b * 0.024)], [(0.006, 0.006), (0.0015, 0.0015)], mat_slot=0, n_seg=8)
    t1_tr, t2_tr = _make_verlet_pennant(0.130, 0.165, 3, 0, hw=0.026)
    built["msh_arena_retiarius_trident"] = export_sculpted_prop_glb(
        "msh_arena_retiarius_trident", m, arena_mats, {}, existing_records,
        tassel_spec=((0.0, 0.825, -0.026), 0.130, 0.165, t1_tr, t2_tr),
    )

    # 45. `msh_arena_span_bone_gladius` (`blade: [0.08, 0.70]`, Span Arena megafauna-bone & work-hardened copper gladius)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.155, 0.005), (-0.125, 0.032), (-0.095, 0.016), (-0.020, 0.017), (0.055, 0.016), (0.080, 0.036), (0.092, 0.026)], n_seg=26, mat_slot=1, scale_xz=(0.76, 1.12), flute_amp=0.06, flute_freq=6)
    add_helical_cord(m, -0.088, 0.048, 0.014, 0.019, 8.0, 0.003, mat_slot=3, n_steps=32, n_seg=10)
    add_fullered_blade(
        m,
        [(0.0, 0.088, 0.0), (0.0, 0.18, 0.0), (0.0, 0.28, 0.0), (0.0, 0.38, 0.0), (0.0, 0.48, 0.0), (0.0, 0.56, 0.0), (0.0, 0.64, 0.0), (0.0, 0.700, 0.0)],
        widths=[0.038, 0.033, 0.029, 0.028, 0.032, 0.036, 0.022, 0.002],
        thicks=[0.010, 0.0095, 0.009, 0.0085, 0.0082, 0.008, 0.0055, 0.0018],
        edge_dir=(0.0, 0.0, 1.0), mat_blade=0, mat_fuller=1, double_edged=True,
    )
    built["msh_arena_span_bone_gladius"] = export_sculpted_prop_glb("msh_arena_span_bone_gladius", m, arena_mats, {}, existing_records)

    # 46. `msh_arena_lead_sling` (`blade: [0.10, 0.48]`, braided Balearic war-sling w/ dynamic Verlet `Tassel_0 -> Tassel_0_tip` & lead *glans*!)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.085, 0.004), (-0.072, 0.020), (0.065, 0.016), (0.095, 0.022), (0.115, 0.010)], n_seg=18, mat_slot=2)
    add_helical_cord(m, -0.065, 0.080, 0.018, 0.018, 7.0, 0.0035, mat_slot=3, n_steps=24)
    m_sl1 = gnat.NativePropMesh()
    for sgn_c in (-1.0, 1.0):
        add_swept_tube(m_sl1, [(0.0, sgn_c * 0.008, 0.0), (0.0, sgn_c * 0.016, 0.10), (0.0, sgn_c * 0.022, 0.19)], [(0.0045, 0.0045)] * 3, mat_slot=2, n_seg=8, flute_amp=0.16, flute_freq=3, twist_rad=14.0)
    m_sl2 = gnat.NativePropMesh()
    add_lathe_z(m_sl2, [(0.0, 0.012), (0.055, 0.036), (0.125, 0.036), (0.175, 0.010)], n_seg=18, mat_slot=2, scale_xy=(0.55, 1.15))
    add_lathe_z(m_sl2, [(0.048, 0.004), (0.090, 0.026), (0.132, 0.004)], n_seg=18, mat_slot=4, offset=(0.014, 0.0, 0.0))  # Cast lead glans projectile!
    built["msh_arena_lead_sling"] = export_sculpted_prop_glb(
        "msh_arena_lead_sling", m, arena_mats, {}, existing_records,
        tassel_spec=((0.0, 0.105, 0.012), 0.190, 0.175, m_sl1, m_sl2),
    )

    # 47. `msh_slave_catcher_man_catcher` (`blade: [0.88, 1.26]`, sprung-iron *sasumata* collar-catcher + Verlet shackle chain)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.69, 0.004), (-0.62, 0.020), (-0.56, 0.017), (0.86, 0.018), (0.91, 0.028)], n_seg=20, mat_slot=2)
    add_helical_cord(m, 0.18, 0.62, 0.019, 0.019, 8.0, 0.0032, mat_slot=3, n_steps=28)
    for sgn in (-1.0, 1.0):
        jaw_pts = [(0.0, 0.89, 0.0), (0.0, 0.96, sgn * 0.105), (0.0, 1.09, sgn * 0.155), (0.0, 1.21, sgn * 0.125), (0.0, 1.26, sgn * 0.062)]
        add_swept_tube(m, jaw_pts, [(0.014, 0.016), (0.012, 0.015), (0.011, 0.014), (0.009, 0.012), (0.004, 0.006)], mat_slot=4, n_seg=12)
        for sp_y, sp_z in ((1.02, 0.135), (1.13, 0.145)):
            add_swept_tube(m, [(0.0, sp_y, sgn * sp_z), (0.0, sp_y - 0.022, sgn * (sp_z - 0.048))], [(0.005, 0.005), (0.0015, 0.0015)], mat_slot=4, n_seg=8)
    m_mc1, m_mc2 = gnat.NativePropMesh(), gnat.NativePropMesh()
    add_swept_tube(m_mc1, [(0.0, 0.0, 0.0), (0.0, 0.0, 0.125)], [(0.009, 0.012)] * 2, mat_slot=4, n_seg=10, flute_amp=0.25, flute_freq=4, twist_rad=15.0)
    add_lathe_z(m_mc2, [(0.0, 0.010), (0.045, 0.032), (0.095, 0.032), (0.125, 0.008)], n_seg=16, mat_slot=0, scale_xy=(0.45, 1.0))
    built["msh_slave_catcher_man_catcher"] = export_sculpted_prop_glb(
        "msh_slave_catcher_man_catcher", m, arena_mats, {}, existing_records,
        tassel_spec=((0.0, 0.875, -0.026), 0.125, 0.125, m_mc1, m_mc2),
    )

    # 48. `msh_bounty_revolving_pepperbox_carbine` (`grip: "trigger"`, `+Z` 6-barrel pepperbox cluster)
    m = gnat.NativePropMesh()
    add_swept_tube(
        m,
        [(0.0, -0.092, -0.382), (0.0, -0.072, -0.30), (0.0, -0.052, -0.23), (0.0, -0.016, -0.09), (0.0, 0.024, 0.04), (0.0, 0.024, 0.18)],
        [(0.021, 0.050), (0.020, 0.044), (0.019, 0.038), (0.018, 0.026), (0.024, 0.028), (0.020, 0.022)],
        mat_slot=2, n_seg=20,
    )
    m.add_box((0.0, 0.048, 0.06), (0.028, 0.034, 0.085), mat_slot=0, bevel=0.004)
    # 6 revolving blued-steel barrels clustered around `(0, 0.058, z=0.14..0.67)` + brass muzzle spider
    for kb in range(6):
        ang = 2.0 * math.pi * kb / 6.0
        bx, by = math.cos(ang) * 0.018, 0.058 + math.sin(ang) * 0.018
        add_lathe_z(m, [(0.135, 0.0085), (0.38, 0.0084), (0.668, 0.0082), (0.670, 0.004)], n_seg=14, mat_slot=4, offset=(bx, by, 0.0))
    for zb_p in (0.16, 0.42, 0.62):
        add_lathe_z(m, [(zb_p - 0.014, 0.0285), (zb_p, 0.0295), (zb_p + 0.014, 0.0285)], n_seg=22, mat_slot=0, offset=(0.0, 0.058, 0.0))
    add_swept_tube(m, [(0.0, 0.082, 0.01), (0.0, 0.108, 0.025), (0.0, 0.095, 0.048)], [(0.005, 0.007)] * 3, mat_slot=4, n_seg=10)
    add_swept_tube(m, [(0.0, 0.006, -0.05), (0.0, -0.042, 0.0), (0.0, 0.014, 0.055)], [(0.005, 0.007)] * 3, mat_slot=0, n_seg=12)
    built["msh_bounty_revolving_pepperbox_carbine"] = export_sculpted_prop_glb("msh_bounty_revolving_pepperbox_carbine", m, arena_mats, {}, existing_records)

    # Hazmat Quarantine Palette
    haz_mats = [
        {"color": "#d6a036", "metallic": 0.93, "roughness": 0.25, "library": "metal.brass", "relief": "watered_fluted"},
        {"color": "#c86832", "metallic": 0.92, "roughness": 0.28, "library": "metal.copper.mantra", "relief": "watered_fluted"},
        {"color": "#cfc8b6", "metallic": 0.00, "roughness": 0.84, "library": "cloth.canvas.oiled", "relief": "quilted_kazaghand"},
        {"color": "#262322", "metallic": 0.00, "roughness": 0.56, "library": "leather.cuir_bouilli", "relief": "pleated_hakama"},
        {"color": "#ff9824", "metallic": 0.00, "roughness": 0.14, "emissive": "#ff6e14", "emissive_energy": 2.8, "relief": ""},
    ]

    # 49. `msh_hazmat_quarantine_flare_pistol` (`kind: "pistol"`, `grip: "trigger"`, `+Z` heavy cast-brass signal flare pistol)
    m = gnat.NativePropMesh()
    add_swept_tube(m, [(0.0, -0.108, -0.082), (0.0, -0.078, -0.062), (0.0, -0.048, -0.042), (0.0, -0.012, -0.022), (0.0, 0.018, -0.010)], [(0.018, 0.026), (0.0175, 0.025), (0.017, 0.024), (0.0175, 0.024), (0.018, 0.024)], mat_slot=3, n_seg=20)
    add_helical_cord(m, -0.072, -0.018, 0.019, 0.025, 5.0, 0.0028, mat_slot=2, n_steps=20, n_seg=8, offset=(0.0, -0.01, -0.045))
    add_lathe_z(
        m,
        [(-0.035, 0.022), (0.02, 0.032), (0.08, 0.029), (0.14, 0.032), (0.20, 0.029), (0.26, 0.036), (0.295, 0.044), (0.290, 0.032), (0.18, 0.022)],
        n_seg=28, mat_slot=0, offset=(0.0, 0.045, 0.0),
    )
    add_lathe_z(m, [(0.04, 0.014), (0.21, 0.014), (0.225, 0.010)], n_seg=18, mat_slot=1, offset=(0.0, -0.002, 0.0))  # Under-barrel flare ejector rod
    add_lathe_z(m, [(0.19, 0.004), (0.21, 0.024), (0.22, 0.004)], n_seg=18, mat_slot=4, offset=(0.0, 0.045, 0.0))    # Primed glowing signal flare shell
    add_swept_tube(m, [(0.0, 0.006, -0.015), (0.0, -0.038, 0.025), (0.0, 0.014, 0.065)], [(0.0045, 0.0065)] * 3, mat_slot=0, n_seg=12)
    built["msh_hazmat_quarantine_flare_pistol"] = export_sculpted_prop_glb("msh_hazmat_quarantine_flare_pistol", m, haz_mats, {}, existing_records)

    # 50. `msh_hazmat_cauterizing_fumarole_lance` (`blade: [0.84, 1.22]`, asbestos-insulated copper/brass thermal purge lance)
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.66, 0.005), (-0.60, 0.022), (-0.54, 0.018), (0.84, 0.018), (0.94, 0.030)], n_seg=20, mat_slot=1)
    add_helical_cord(m, 0.12, 0.62, 0.020, 0.020, 12.0, 0.0038, mat_slot=2, n_steps=36)  # Thick woven asbestos heat-shield wrap
    # Side pressurized naphtha fuel canister + brass shutoff handwheel (`y = 0.66 .. 0.88`)
    add_lathe_y(m, [(0.64, 0.005), (0.67, 0.024), (0.84, 0.024), (0.87, 0.006)], n_seg=18, mat_slot=0, offset=(0.0, 0.0, -0.038))
    add_lathe_z(m, [(-0.068, 0.024), (-0.060, 0.024)], n_seg=16, mat_slot=3, offset=(0.0, 0.72, 0.0))
    # Louvered brass burner shroud + white-hot glowing cauterizing fumarole lance tip (`y = 0.94 .. 1.22`)
    add_lathe_y(m, [(0.94, 0.030), (1.02, 0.034), (1.10, 0.028), (1.13, 0.020)], n_seg=22, mat_slot=0, flute_amp=0.08, flute_freq=8)
    add_lathe_y(m, [(1.11, 0.018), (1.17, 0.014), (1.220, 0.002)], n_seg=18, mat_slot=4)
    built["msh_hazmat_cauterizing_fumarole_lance"] = export_sculpted_prop_glb("msh_hazmat_cauterizing_fumarole_lance", m, haz_mats, {}, existing_records)

    return built


# ===========================================================================================================
# 5. BUILD ALL 18 NET-NEW 1K PBR PROPS & PROGRESSIVE `Sip_*` / `Bite_*` EDIBLES
# ===========================================================================================================

def build_net_new_18_props(existing_records: Dict[str, Dict[str, Any]]) -> Dict[str, Dict[str, Any]]:
    built: Dict[str, Dict[str, Any]] = {}

    # -------------------------------------------------------------------------------------------------------
    # 51. `vth_spiced_xocolatl_gourd` (`R`, `upright: [0, 1, 0]`, progressive `Sip_0..2` spiced chili-cacao)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    gx = 0.028
    gourd_prof = [
        (-0.072, 0.004), (-0.068, 0.036), (-0.058, 0.032), (-0.036, 0.052),
        (0.008, 0.062), (0.058, 0.058), (0.098, 0.054), (0.114, 0.056),
        (0.116, 0.050), (0.088, 0.048), (0.042, 0.050), (-0.015, 0.040), (-0.032, 0.004),
    ]
    add_lathe_y(m, gourd_prof, n_seg=32, mat_slot=0, offset=(gx, 0.0, 0.0), flute_amp=0.035, flute_freq=10)
    add_lathe_y(m, [(0.052, 0.060), (0.092, 0.056)], n_seg=32, mat_slot=1, offset=(gx, 0.0, 0.0))
    add_lathe_y(m, [(0.106, 0.055), (0.115, 0.0575), (0.117, 0.051)], n_seg=32, mat_slot=2, offset=(gx, 0.0, 0.0))
    sip_xoco = []
    for sk_i, (snm, sy_l, sr_l) in enumerate((("Sip_0", 0.104, 0.048), ("Sip_1", 0.076, 0.047), ("Sip_2", 0.046, 0.046))):
        sm = gnat.NativePropMesh()
        add_lathe_y(sm, [(-0.003, 0.002), (0.0, sr_l), (0.004, 0.62 * sr_l), (0.007, 0.003)], n_seg=24, mat_slot=3, flute_amp=0.05, flute_freq=8)
        sip_xoco.append((snm, sm, (gx, sy_l, 0.0), {"stage": sk_i, "edible": "drink"}))
    built["vth_spiced_xocolatl_gourd"] = export_sculpted_prop_glb(
        "vth_spiced_xocolatl_gourd", m,
        [
            {"color": "#5e2c1c", "metallic": 0.00, "roughness": 0.24, "library": "wood.carved.reddish", "relief": "watered_fluted"},
            {"custom_band_fn": band_vothic_royal_inscription("tzokolatl . voth", "#4d1968", "#e8b838")},
            {"color": "#e8b838", "metallic": 0.95, "roughness": 0.20, "library": "metal.gold"},
            {"color": "#3d1d12", "metallic": 0.02, "roughness": 0.14, "relief": "quilted_kazaghand"},
        ],
        {
            "label": "Vothic Gilded & Blïtrit-Lacquered Spiced Xocolatl Calabash Gourd",
            "hand": "R", "kind": "cup", "grip": "wide",
            "upright": [0, 1, 0], "point": [0.073, 0.115, -0.035],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "people": "chichani", "culture_label": "Chichani (Voth)", "subset": "Vothic Feast & Civic Props",
        },
        existing_records, stage_nodes=sip_xoco, marker_nodes=[("Sip_Pos", (0.073, 0.115, -0.035), {"socket": "Sip_Pos"})],
    )

    # -------------------------------------------------------------------------------------------------------
    # 52. `vth_tamale_maize_wrap` (`R`, progressive `Bite_0..2` chili-mole masa tamale in tied corn husk)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_lathe_y(
        m,
        [(-0.088, 0.004), (-0.078, 0.022), (-0.062, 0.015), (-0.035, 0.038), (0.035, 0.044), (0.088, 0.046), (0.092, 0.038), (0.030, 0.036), (-0.030, 0.004)],
        n_seg=24, mat_slot=0, scale_xz=(0.82, 1.12), flute_amp=0.07, flute_freq=9,
    )
    add_helical_cord(m, -0.065, -0.042, 0.017, 0.021, 3.0, 0.0035, mat_slot=1, n_steps=16)
    for sgn in (-1.0, 1.0):  # Peeled-back corn-husk petals framing masa top
        add_swept_tube(m, [(0.0, 0.068, sgn * 0.040), (0.0, 0.118, sgn * 0.062), (0.0, 0.148, sgn * 0.074)], [(0.026, 0.005), (0.020, 0.004), (0.006, 0.002)], mat_slot=0, n_seg=10)
    tamale_bites = []
    for bi, (bnm, yc, rh) in enumerate((("Bite_0", 0.148, 0.032), ("Bite_1", 0.105, 0.035), ("Bite_2", 0.062, 0.036))):
        bm = gnat.NativePropMesh()
        add_lathe_y(bm, [(yc - 0.028, 0.006), (yc - 0.012, rh), (yc + 0.014, rh * 0.94), (yc + 0.028, 0.005)], n_seg=22, mat_slot=2, scale_xz=(0.78, 1.08), flute_amp=0.05, flute_freq=6)
        add_lathe_y(bm, [(yc + 0.012, 0.004), (yc + 0.022, rh * 0.62), (yc + 0.030, 0.003)], n_seg=16, mat_slot=3, scale_xz=(0.75, 1.0))  # Chili-cacao mole filling!
        tamale_bites.append((bnm, bm, (0.0, 0.0, 0.0), {"stage": bi, "edible": "food"}))
    built["vth_tamale_maize_wrap"] = export_sculpted_prop_glb(
        "vth_tamale_maize_wrap", m,
        [
            {"color": "#d6b66a", "metallic": 0.00, "roughness": 0.72, "library": "straw.plaited", "relief": "pleated_hakama"},
            {"color": "#4d1968", "metallic": 0.00, "roughness": 0.68, "library": "fibre.rope.twist"},
            {"color": "#ead394", "metallic": 0.00, "roughness": 0.64, "relief": "quilted_kazaghand"},
            {"color": "#7a1e18", "metallic": 0.02, "roughness": 0.28, "relief": "watered_fluted"},
        ],
        {
            "label": "Steamed Vothic Maize-Husk Tamale w/ Red Chili-Cacao Mole",
            "hand": "R", "kind": "food", "grip": "fist", "point": [0.025, 0.149, 0.0],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "chichani", "culture_label": "Chichani (Voth)", "subset": "Vothic Feast & Civic Props",
        },
        existing_records, stage_nodes=tamale_bites, marker_nodes=[("Bite_Pos", (0.025, 0.149, 0.0), {"socket": "Bite_Pos"})],
    )

    # -------------------------------------------------------------------------------------------------------
    # 53. `arc_drum_roasted_alecap_skewer` (`R`, progressive `Bite_0..2` Drum vault roasted alecap mushrooms)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_swept_tube(m, [(0.0, -0.105 + 0.038 * i, 0.0) for i in range(11)], [(0.0055, 0.0055)] * 4 + [(0.0042, 0.0042)] * 6 + [(0.0012, 0.0012)], mat_slot=0, n_seg=12, flute_amp=0.14, flute_freq=4, twist_rad=14.0)
    add_lathe_y(m, [(-0.095, 0.004), (-0.085, 0.015), (0.038, 0.015), (0.048, 0.024), (0.054, 0.006)], n_seg=18, mat_slot=1)
    add_helical_cord(m, -0.068, 0.032, 0.016, 0.016, 6.0, 0.003, mat_slot=2, n_steps=22)
    alecap_bites = []
    for bi, (bnm, yc, tilt) in enumerate((("Bite_0", 0.218, 0.18), ("Bite_1", 0.148, -0.16), ("Bite_2", 0.082, 0.12))):
        bm = gnat.NativePropMesh()
        # Plump char-roasted subterranean Drum vault alecap mushroom cap + fluted gills + stem chunk
        cap_prof = [(yc - 0.024, 0.014), (yc - 0.008, 0.016), (yc - 0.004, 0.040), (yc + 0.010, 0.042), (yc + 0.024, 0.028), (yc + 0.030, 0.004)]
        add_lathe_y(bm, cap_prof, n_seg=24, mat_slot=3, offset=(0.0, 0.0, 0.004 * tilt), flute_amp=0.06, flute_freq=12)
        add_lathe_y(bm, [(yc - 0.008, 0.015), (yc - 0.003, 0.038), (yc + 0.001, 0.016)], n_seg=24, mat_slot=4, flute_amp=0.12, flute_freq=16)
        alecap_bites.append((bnm, bm, (0.0, 0.0, 0.0), {"stage": bi, "edible": "food"}))
    built["arc_drum_roasted_alecap_skewer"] = export_sculpted_prop_glb(
        "arc_drum_roasted_alecap_skewer", m,
        [
            {"color": "#7e838b", "metallic": 0.92, "roughness": 0.28, "library": "metal.steel.hammered"},
            {"color": "#482424", "metallic": 0.00, "roughness": 0.62, "library": "leather.cuir_bouilli"},
            {"color": "#4d1968", "metallic": 0.00, "roughness": 0.64, "pattern": "voth/blitrit-diamond-brocade", "pat_mix": 0.45},
            {"color": "#6e3824", "metallic": 0.00, "roughness": 0.34, "relief": "quilted_kazaghand"},
            {"color": "#d6be96", "metallic": 0.00, "roughness": 0.62, "relief": "pleated_hakama"},
        ],
        {
            "label": "Drum Mushroom-Vault Char-Roasted Alecap Fungus Skewer",
            "hand": "R", "kind": "food", "grip": "fist", "point": [0.043, 0.221, 0.001],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "voth_arcologies", "culture_label": "Drum & Torus Arcologies", "subset": "Arcology Edibles & Civic Props",
        },
        existing_records, stage_nodes=alecap_bites, marker_nodes=[("Bite_Pos", (0.043, 0.221, 0.001), {"socket": "Bite_Pos"})],
    )

    # -------------------------------------------------------------------------------------------------------
    # 54. `arc_torus_cider_flask` (`R`, `upright: [0, 1, 0]`, 100% Rinkvolk ceramic/ash/moss coopered cider flask + `Sip_0..2`, 0% rust!)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    fx = 0.026
    flask_prof = [
        (-0.082, 0.004), (-0.078, 0.044), (-0.045, 0.056), (0.015, 0.058),
        (0.062, 0.050), (0.092, 0.028), (0.118, 0.030), (0.124, 0.033),
        (0.125, 0.026), (0.090, 0.023), (0.055, 0.042), (0.0, 0.048), (-0.055, 0.004),
    ]
    add_lathe_y(m, flask_prof, n_seg=32, mat_slot=0, offset=(fx, 0.0, 0.0))
    # Seasoned orchard ash & terrace moss-green cooperage hoops + carved side handles
    for yh_c, rh_c, ms_c in ((-0.052, 0.055, 1), (0.015, 0.060, 2), (0.065, 0.051, 1)):
        add_lathe_y(m, [(yh_c - 0.008, rh_c * 0.98), (yh_c, rh_c), (yh_c + 0.008, rh_c * 0.98)], n_seg=32, mat_slot=ms_c, offset=(fx, 0.0, 0.0))
    for sgn in (-1.0, 1.0):
        add_swept_tube(m, [(fx, 0.045, sgn * 0.048), (fx, 0.078, sgn * 0.066), (fx, 0.108, sgn * 0.030)], [(0.006, 0.008)] * 3, mat_slot=1, n_seg=10)
    sip_cider = []
    for sk_i, (snm, sy_l, sr_l) in enumerate((("Sip_0", 0.114, 0.025), ("Sip_1", 0.078, 0.030), ("Sip_2", 0.042, 0.042))):
        sm = gnat.NativePropMesh()
        add_lathe_y(sm, [(-0.002, 0.002), (0.0, sr_l), (0.003, 0.002)], n_seg=22, mat_slot=3)
        sip_cider.append((snm, sm, (fx, sy_l, 0.0), {"stage": sk_i, "edible": "drink"}))
    built["arc_torus_cider_flask"] = export_sculpted_prop_glb(
        "arc_torus_cider_flask", m,
        [
            {"custom_band_fn": band_rinkvolk_fruitvine("#f3efe5")},
            {"color": "#b6824a", "metallic": 0.00, "roughness": 0.46, "library": "wood.cedar.moorish"},
            {"color": "#4b6b3c", "metallic": 0.00, "roughness": 0.58, "library": "cloth.cotton.coarse"},
            {"color": "#df9624", "metallic": 0.04, "roughness": 0.09, "relief": ""},
        ],
        {
            "label": "Torus Rinkvolk Ceramic-White & Orchard-Ash Forest-Ring Cider Flask",
            "hand": "R", "kind": "cup", "grip": "wide",
            "upright": [0, 1, 0], "point": [0.052, 0.124, -0.020],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "people": "voth_arcologies", "culture_label": "Torus Rinkvolk", "subset": "Arcology Edibles & Civic Props",
        },
        existing_records, stage_nodes=sip_cider, marker_nodes=[("Sip_Pos", (0.052, 0.124, -0.020), {"socket": "Sip_Pos"})],
    )

    # -------------------------------------------------------------------------------------------------------
    # 55. `vth_sacrificial_obsidian_tecpatl` (`R`, `dagger`, rainbow-sheen obsidian *tecpatl* sacrificial knife)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.115, 0.004), (-0.098, 0.026), (-0.070, 0.016), (-0.010, 0.017), (0.048, 0.017), (0.064, 0.028)], n_seg=26, mat_slot=1, scale_xz=(0.74, 1.14))
    add_helical_cord(m, -0.068, 0.042, 0.014, 0.020, 8.0, 0.003, mat_slot=2, n_steps=32, n_seg=10)
    m.add_box((0.0, 0.064, 0.0), (0.018, 0.014, 0.048), mat_slot=2, bevel=0.003)
    add_fullered_blade(
        m,
        [(0.0, 0.070, 0.0), (0.0, 0.115, 0.002), (0.0, 0.165, 0.005), (0.0, 0.225, 0.006), (0.0, 0.285, 0.004), (0.0, 0.345, 0.0)],
        widths=[0.026, 0.034, 0.039, 0.035, 0.022, 0.002],
        thicks=[0.010, 0.0115, 0.012, 0.010, 0.006, 0.0015],
        edge_dir=(0.0, 0.0, 1.0), mat_blade=0, mat_fuller=3, double_edged=True,
    )
    built["vth_sacrificial_obsidian_tecpatl"] = export_sculpted_prop_glb(
        "vth_sacrificial_obsidian_tecpatl", m,
        [
            {"color": "#14161c", "metallic": 0.05, "roughness": 0.10, "relief": "watered_fluted"},
            {"color": "#1b8e68", "metallic": 0.00, "roughness": 0.20, "pattern": "voth/inlay-jade-gold", "pat_mix": 0.62},
            {"color": "#e8b838", "metallic": 0.96, "roughness": 0.19, "library": "metal.gold"},
            {"custom_band_fn": band_vothic_royal_inscription("tzhun", "#4d1968", "#e8b838")},
        ],
        {
            "label": "Vothic Sacrificial Obsidian & Jade-Mosaic Tecpatl Heart-Knife",
            "hand": "R", "kind": "dagger", "grip": "fist", "blade": [0.070, 0.345],
            "people": "chichani", "culture_label": "Chichani (Voth)", "subset": "Vothic Ritual & Naval Props",
        },
        existing_records,
    )

    # -------------------------------------------------------------------------------------------------------
    # 56. `vth_dhelv_ancestor_censer` (`R`, `tool`, *Dhelv* ancestor-mask bronze censer on Verlet `Tassel_0 -> Tassel_0_tip`)
    # -------------------------------------------------------------------------------------------------------
    m_rod = gnat.NativePropMesh()
    add_lathe_y(m_rod, [(-0.115, 0.004), (-0.10, 0.022), (-0.08, 0.015), (0.06, 0.015), (0.085, 0.022)], n_seg=22, mat_slot=1)
    add_helical_cord(m_rod, -0.07, 0.055, 0.016, 0.016, 6.0, 0.003, mat_slot=0, n_steps=24)
    add_swept_tube(m_rod, [(0.0, 0.080, 0.0), (0.0, 0.145, 0.022), (0.0, 0.165, 0.058)], [(0.013, 0.013), (0.010, 0.010), (0.008, 0.008)], mat_slot=0, n_seg=14)
    m_c1, m_c2 = gnat.NativePropMesh(), gnat.NativePropMesh()
    for kc in range(3):
        ang = 2.0 * math.pi * kc / 3.0
        add_swept_tube(m_c1, [(math.cos(ang) * 0.008, math.sin(ang) * 0.008, 0.0), (math.cos(ang + 0.6) * 0.022, math.sin(ang + 0.6) * 0.022, 0.135)], [(0.004, 0.004)] * 2, mat_slot=0, n_seg=8, flute_amp=0.22, flute_freq=4, twist_rad=14.0)
        add_swept_tube(m_c2, [(math.cos(ang + 0.6) * 0.022, math.sin(ang + 0.6) * 0.022, 0.0), (math.cos(ang + 1.0) * 0.052, math.sin(ang + 1.0) * 0.052, 0.052)], [(0.004, 0.004)] * 2, mat_slot=0, n_seg=8)
    add_lathe_z(m_c2, [(0.062, 0.006), (0.105, 0.044), (0.148, 0.006)], n_seg=18, mat_slot=3)  # Glowing copal-clove incense heart
    add_lathe_z(m_c2, [(0.042, 0.005), (0.068, 0.056), (0.105, 0.066), (0.142, 0.054), (0.175, 0.018), (0.185, 0.004)], n_seg=26, mat_slot=0, flute_amp=0.06, flute_freq=8)
    add_lathe_z(m_c2, [(0.088, 0.067), (0.122, 0.067)], n_seg=26, mat_slot=1)
    built["vth_dhelv_ancestor_censer"] = export_sculpted_prop_glb(
        "vth_dhelv_ancestor_censer", m_rod,
        [
            {"color": "#dca836", "metallic": 0.95, "roughness": 0.21, "library": "metal.gold"},
            {"custom_band_fn": band_vothic_royal_inscription("dhïlv . voth", "#4d1968", "#e8b838")},
            {"color": "#1a845e", "metallic": 0.00, "roughness": 0.20, "pattern": "voth/relief-ancestors", "pat_mix": 0.55},
            {"color": "#ff9624", "metallic": 0.00, "roughness": 0.16, "emissive": "#ff6e18", "emissive_energy": 2.5, "relief": ""},
        ],
        {
            "label": "Vothic Dhelv Ancestor-Mask Gilded Bronze & Copal Incense Censer",
            "hand": "R", "kind": "tool", "grip": "fist",
            "people": "chichani", "culture_label": "Chichani (Voth)", "subset": "Vothic Ritual & Naval Props",
        },
        existing_records, tassel_spec=((0.0, 0.162, 0.058), 0.135, 0.185, m_c1, m_c2),
    )

    # -------------------------------------------------------------------------------------------------------
    # 57. `vth_blitrit_harvest_sickle` (`R`, `scimitar`, inward-curving +Z *Blïtrit* blood-reed harvest sickle)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.105, 0.004), (-0.090, 0.022), (-0.068, 0.015), (-0.010, 0.016), (0.052, 0.016), (0.068, 0.024)], n_seg=24, mat_slot=2)
    add_helical_cord(m, -0.065, 0.046, 0.0165, 0.0165, 8.0, 0.0032, mat_slot=1, n_steps=32, n_seg=10)
    sickle_spine = [
        (0.0, 0.068, 0.0), (0.0, 0.125, -0.034), (0.0, 0.195, -0.058), (0.0, 0.265, -0.062),
        (0.0, 0.340, -0.036), (0.0, 0.405, 0.020), (0.0, 0.445, 0.085), (0.0, 0.458, 0.155),
    ]
    add_fullered_blade(
        m, sickle_spine,
        widths=[0.022, 0.026, 0.030, 0.032, 0.030, 0.026, 0.016, 0.003],
        thicks=[0.008, 0.0078, 0.0075, 0.007, 0.0065, 0.0058, 0.0045, 0.0015],
        edge_dir=(0.0, 0.0, 1.0), mat_blade=0, mat_fuller=1, double_edged=False,
    )
    built["vth_blitrit_harvest_sickle"] = export_sculpted_prop_glb(
        "vth_blitrit_harvest_sickle", m,
        [
            {"color": "#cc8838", "metallic": 0.93, "roughness": 0.23, "library": "metal.bronze.cast"},
            {"custom_band_fn": band_vothic_royal_inscription("blïtrit", "#4d1968", "#e8b838")},
            {"color": "#6b4428", "metallic": 0.00, "roughness": 0.54, "pattern": "voth/dres-plantation-reed", "pat_mix": 0.48},
        ],
        {
            "label": "Vothic Blïtrit Blood-Reed Plantation Bronze-Steel Harvest Sickle",
            "hand": "R", "kind": "scimitar", "grip": "fist", "blade": [0.068, 0.458],
            "people": "chichani", "culture_label": "Chichani (Voth)", "subset": "Vothic Ritual & Naval Props",
        },
        existing_records,
    )

    # -------------------------------------------------------------------------------------------------------
    # 58. `vth_azoth_braided_slave_whip` (`R`, `mace`, *Azoth* overseer stock + Verlet 8-plait braided lash)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.115, 0.005), (-0.095, 0.026), (-0.072, 0.016), (0.28, 0.014), (0.36, 0.012), (0.38, 0.016)], n_seg=20, mat_slot=0, flute_amp=0.08, flute_freq=6)
    add_helical_cord(m, -0.070, 0.26, 0.016, 0.016, 10.0, 0.003, mat_slot=1, n_steps=32)
    m_w1, m_w2 = gnat.NativePropMesh(), gnat.NativePropMesh()
    add_swept_tube(m_w1, [(0.0, 0.0, 0.0), (0.0, -0.015, 0.11), (0.0, -0.025, 0.22)], [(0.010, 0.010), (0.008, 0.008), (0.0065, 0.0065)], mat_slot=2, n_seg=10, flute_amp=0.16, flute_freq=4, twist_rad=18.0)
    add_swept_tube(m_w2, [(0.0, 0.0, 0.0), (0.0, 0.018, 0.12), (0.0, 0.008, 0.24)], [(0.0065, 0.0065), (0.0045, 0.0045), (0.0022, 0.0022)], mat_slot=2, n_seg=8, flute_amp=0.16, flute_freq=4, twist_rad=18.0)
    add_lathe_z(m_w2, [(0.21, 0.003), (0.23, 0.010), (0.25, 0.002)], n_seg=12, mat_slot=0, offset=(0.0, 0.008, 0.0))
    built["vth_azoth_braided_slave_whip"] = export_sculpted_prop_glb(
        "vth_azoth_braided_slave_whip", m,
        [
            {"color": "#dfb038", "metallic": 0.95, "roughness": 0.21, "library": "metal.gold"},
            {"custom_band_fn": band_vothic_royal_inscription("azoth", "#4d1968", "#e8b838")},
            {"color": "#3d1e22", "metallic": 0.00, "roughness": 0.56, "library": "leather.cuir_bouilli"},
        ],
        {
            "label": "Vothic Azoth Overseer's Gilded & 8-Plait Braided Lash Whip",
            "hand": "R", "kind": "mace", "grip": "fist", "blade": [0.08, 0.56],
            "people": "chichani", "culture_label": "Chichani (Voth)", "subset": "Vothic Ritual & Naval Props",
        },
        existing_records, tassel_spec=((0.0, 0.378, 0.0), 0.220, 0.250, m_w1, m_w2),
    )

    # -------------------------------------------------------------------------------------------------------
    # 59. `vth_almua_astrolabe_leadline` (`L`, `hang: [0, 0, 1]`, *Almua* brass astrolabe & sounding leadline)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_swept_tube(m, [(0.0, -0.022, 0.0), (0.0, 0.0, 0.032), (0.0, 0.022, 0.0)], [(0.005, 0.005)] * 3, mat_slot=0, n_seg=10)
    # Pierced brass mariner's astrolabe mater ring (`z_center = 0.145`, `r = 0.095`) + rotating alidade sight rule + plumb leadline (`z -> 0.31`)
    ring_pts = [(0.0, math.sin(2.0 * math.pi * k / 32.0) * 0.095, 0.145 + math.cos(2.0 * math.pi * k / 32.0) * 0.095) for k in range(33)]
    add_swept_tube(m, ring_pts, [(0.009, 0.014)] * len(ring_pts), mat_slot=0, n_seg=12, cap_ends=False)
    in_pts = [(0.0, math.sin(2.0 * math.pi * k / 24.0) * 0.056, 0.145 + math.cos(2.0 * math.pi * k / 24.0) * 0.056) for k in range(25)]
    add_swept_tube(m, in_pts, [(0.005, 0.008)] * len(in_pts), mat_slot=1, n_seg=10, cap_ends=False)
    for ang_s in (0.0, 0.25 * math.pi, 0.5 * math.pi, 0.75 * math.pi):
        sy, sz = math.sin(ang_s) * 0.092, math.cos(ang_s) * 0.092
        add_swept_tube(m, [(0.0, -sy, 0.145 - sz), (0.0, sy, 0.145 + sz)], [(0.0045, 0.007)] * 2, mat_slot=(0 if ang_s != 0.25 * math.pi else 2), n_seg=8)
    # Coiled sounding hemp leadline + octagonal cast-lead sounding plummet at `+Z` bottom (`z = 0.245 .. 0.315`)
    add_swept_tube(m, [(0.0, 0.0, 0.240), (0.0, 0.0, 0.268)], [(0.0035, 0.0035)] * 2, mat_slot=3, n_seg=8)
    add_lathe_z(m, [(0.265, 0.004), (0.275, 0.016), (0.308, 0.022), (0.316, 0.005)], n_seg=8, mat_slot=2)
    built["vth_almua_astrolabe_leadline"] = export_sculpted_prop_glb(
        "vth_almua_astrolabe_leadline", m,
        [
            {"color": "#e2b23b", "metallic": 0.95, "roughness": 0.20, "library": "metal.brass"},
            {"custom_band_fn": band_vothic_royal_inscription("almua . tzhun", "#4d1968", "#f0c448")},
            {"color": "#686e76", "metallic": 0.89, "roughness": 0.38, "library": "metal.lead.sheet"},
            {"color": "#ba9c66", "metallic": 0.00, "roughness": 0.78, "library": "fibre.rope.twist"},
        ],
        {
            "label": "Vothic Almua Navigator's Solar Astrolabe & Sounding Leadline",
            "hand": "L", "kind": "tool", "grip": "fist",
            "hang": [0, 0, 1], "hang_clear": [0.084, 0.055, 0.316],
            "people": "chichani", "culture_label": "Chichani (Voth)", "subset": "Vothic Ritual & Naval Props",
        },
        existing_records,
    )

    # -------------------------------------------------------------------------------------------------------
    # 60. `vth_strider_goad_hook` (`R`, `spear`, bronze ankus strider-handler goad + Blïtrit pennant, 0% chitin!)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.68, 0.004), (-0.60, 0.019), (-0.54, 0.017), (0.86, 0.017), (0.91, 0.026)], n_seg=20, mat_slot=2)
    add_helical_cord(m, -0.22, 0.44, 0.0185, 0.0185, 10.0, 0.0032, mat_slot=1, n_steps=34)
    for yr in (-0.22, 0.12, 0.45, 0.88):
        add_lathe_y(m, [(yr - 0.012, 0.021), (yr, 0.024), (yr + 0.012, 0.021)], n_seg=20, mat_slot=0)
    # Bronze ankus spear-prod (`y = 0.91 .. 1.28`) + recurved `+Z` strider driving hook (`z -> +0.135`)
    m.add_blade([(0.91, 0.0, 0.024, 0.010), (1.10, 0.0, 0.018, 0.009), (1.28, 0.0, 0.002, 0.002)], mat_slot=0)
    add_swept_tube(
        m,
        [(0.0, 0.96, 0.012), (0.0, 1.06, 0.088), (0.0, 1.02, 0.135), (0.0, 0.93, 0.118), (0.0, 0.90, 0.078)],
        [(0.014, 0.018), (0.011, 0.014), (0.009, 0.011), (0.006, 0.008), (0.002, 0.003)],
        mat_slot=0, n_seg=14,
    )
    t1_st, t2_st = _make_verlet_pennant(0.140, 0.175, 1, 0, hw=0.030)
    built["vth_strider_goad_hook"] = export_sculpted_prop_glb(
        "vth_strider_goad_hook", m,
        [
            {"color": "#d8a436", "metallic": 0.94, "roughness": 0.22, "library": "metal.bronze.cast"},
            {"custom_band_fn": band_vothic_royal_inscription("tzintzun", "#4d1968", "#e8b838")},
            {"color": "#583422", "metallic": 0.00, "roughness": 0.44, "library": "wood.mahogany"},
        ],
        {
            "label": "Vothic Caravan Strider-Handler's Gilded Bronze Ankus Goad-Hook",
            "hand": "R", "kind": "spear", "grip": "fist",
            "support": [0.0, -0.22, 0.0, 0.0, 0.44, 0.0], "blade": [0.88, 1.28],
            "people": "chichani", "culture_label": "Chichani (Voth)", "subset": "Vothic Ritual & Naval Props",
        },
        existing_records, tassel_spec=((0.0, 0.875, -0.028), 0.140, 0.175, t1_st, t2_st),
    )

    # -------------------------------------------------------------------------------------------------------
    # 61. `vth_chitin_bireme_sweep_oar` (`R`, `spear` — naval hull/oar chitin accent explicitly allowed here!)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.72, 0.005), (-0.66, 0.024), (-0.60, 0.018), (0.66, 0.019), (0.72, 0.026)], n_seg=20, mat_slot=0)
    add_helical_cord(m, -0.32, 0.48, 0.020, 0.020, 10.0, 0.0032, mat_slot=3, n_steps=32)
    add_lathe_y(m, [(0.16, 0.028), (0.24, 0.032), (0.30, 0.026)], n_seg=20, mat_slot=2)  # Bronze thole-pin wear collar
    # Broad sculpted sea-chitin oar blade (`y = 0.70 .. 1.48`) bound with gilded bronze midrib & tip shoe
    add_fullered_blade(
        m,
        [(0.0, 0.70, 0.0), (0.0, 0.88, 0.0), (0.0, 1.12, 0.0), (0.0, 1.36, 0.0), (0.0, 1.48, 0.0)],
        widths=[0.028, 0.072, 0.092, 0.086, 0.042],
        thicks=[0.016, 0.014, 0.012, 0.010, 0.007],
        edge_dir=(0.0, 0.0, 1.0), mat_blade=1, mat_fuller=2, double_edged=True,
    )
    m.add_box((0.0, 1.465, 0.0), (0.009, 0.024, 0.068), mat_slot=2, bevel=0.003)
    built["vth_chitin_bireme_sweep_oar"] = export_sculpted_prop_glb(
        "vth_chitin_bireme_sweep_oar", m,
        [
            {"color": "#74482a", "metallic": 0.00, "roughness": 0.52, "library": "wood.cedar.moorish"},
            {"color": "#3d2e24", "metallic": 0.00, "roughness": 0.19, "library": "leather.chitin.carapace", "relief": "salamander_scute"},
            {"color": "#dba638", "metallic": 0.94, "roughness": 0.22, "library": "metal.bronze.cast"},
            {"custom_band_fn": band_vothic_royal_inscription("almua", "#4d1968", "#e8b838")},
        ],
        {
            "label": "Vothic War-Bireme Sea-Chitin & Bronze-Shod Sweep Oar",
            "hand": "R", "kind": "spear", "grip": "fist",
            "support": [0.0, -0.28, 0.0, 0.0, 0.48, 0.0], "blade": [0.70, 1.48],
            "people": "chichani", "culture_label": "Chichani (Voth)", "subset": "Vothic Ritual & Naval Props",
        },
        existing_records,
    )

    # -------------------------------------------------------------------------------------------------------
    # 62. `arc_vinvolk_cable_sheave_wrench` (`R`, `mace`, Drum *Vinvolk* cooling-fin cable-sheave spud wrench)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_swept_tube(
        m,
        [(0.0, -0.28, 0.0), (0.0, -0.18, 0.0), (0.0, 0.0, 0.0), (0.0, 0.38, 0.0), (0.0, 0.54, 0.0)],
        [(0.003, 0.003), (0.013, 0.016), (0.015, 0.020), (0.016, 0.024), (0.018, 0.032)],
        mat_slot=0, n_seg=16,
    )  # Tapered drift-pin tail at `-Y`!
    add_helical_cord(m, -0.14, 0.26, 0.016, 0.021, 8.0, 0.0032, mat_slot=3, n_steps=28)
    m.add_box((0.0, 0.34, 0.0), (0.018, 0.058, 0.026), mat_slot=2, bevel=0.003)  # Vothic tally collar
    # Heavy offset crescent wrench jaws (`y = 0.52 .. 0.72`) + knurled worm-nut
    add_swept_tube(m, [(0.0, 0.52, -0.022), (0.0, 0.62, -0.056), (0.0, 0.715, -0.024)], [(0.018, 0.026), (0.016, 0.024), (0.010, 0.016)], mat_slot=0, n_seg=12)
    add_swept_tube(m, [(0.0, 0.52, 0.024), (0.0, 0.61, 0.068), (0.0, 0.705, 0.042)], [(0.018, 0.026), (0.016, 0.024), (0.010, 0.016)], mat_slot=1, n_seg=12)
    add_lathe_z(m, [(-0.018, 0.018), (0.018, 0.018)], n_seg=14, mat_slot=4, offset=(0.0, 0.52, 0.024), flute_amp=0.14, flute_freq=10)
    built["arc_vinvolk_cable_sheave_wrench"] = export_sculpted_prop_glb(
        "arc_vinvolk_cable_sheave_wrench", m,
        [
            {"color": "#858a92", "metallic": 0.94, "roughness": 0.26, "library": "metal.steel.hammered"},
            {"color": "#62422c", "metallic": 0.86, "roughness": 0.50, "library": "metal.painted.chipped"},
            {"custom_band_fn": band_drum_blazon("drïm . vinvolk", "#5e3e29")},
            {"color": "#482424", "metallic": 0.00, "roughness": 0.66, "library": "leather.cuir_bouilli"},
            {"color": "#4d1968", "metallic": 0.00, "roughness": 0.30, "pattern": "voth/blitrit-diamond-brocade", "pat_mix": 0.50},
        ],
        {
            "label": "Drum Vinvolk Fin-Rigger's Forged Rail-Steel Cable-Sheave Spud Wrench",
            "hand": "R", "kind": "mace", "grip": "fist",
            "support": [0.0, -0.14, 0.0, 0.0, 0.24, 0.0], "blade": [0.48, 0.72],
            "people": "voth_arcologies", "culture_label": "Drum Vinvolk", "subset": "Arcology Edibles & Civic Props",
        },
        existing_records,
    )

    # -------------------------------------------------------------------------------------------------------
    # 63. `arc_rinkvolk_grafting_billhook` (`R`, `axe`, 100% Torus Rinkvolk orchardist's grafting billhook, 0% rust!)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.115, 0.004), (-0.10, 0.024), (-0.075, 0.016), (-0.010, 0.0165), (0.055, 0.0165), (0.082, 0.022)], n_seg=26, mat_slot=1, scale_xz=(0.80, 1.14))
    add_helical_cord(m, -0.070, 0.045, 0.014, 0.020, 8.0, 0.003, mat_slot=2, n_steps=32, n_seg=10)
    add_lathe_y(m, [(0.055, 0.020), (0.074, 0.0235), (0.092, 0.023)], n_seg=26, mat_slot=0)  # Sunlit ceramic-white & fruitvine ferrule!
    # Mirror-polished stainless orchard billhook blade curving forward (+Z) at tip (`y = 0.09 .. 0.48`) + rear bark-budding tab
    add_fullered_blade(
        m,
        [(0.0, 0.090, 0.0), (0.0, 0.17, 0.003), (0.0, 0.26, 0.009), (0.0, 0.35, 0.018), (0.0, 0.42, 0.040), (0.0, 0.46, 0.078), (0.0, 0.478, 0.112)],
        widths=[0.024, 0.032, 0.039, 0.044, 0.040, 0.028, 0.006],
        thicks=[0.008, 0.0078, 0.0075, 0.007, 0.0062, 0.005, 0.002],
        edge_dir=(0.0, 0.0, 1.0), mat_blade=3, mat_fuller=4, double_edged=False,
    )
    m.add_box((0.0, 0.28, -0.028), (0.004, 0.026, 0.018), mat_slot=3, bevel=0.002)
    built["arc_rinkvolk_grafting_billhook"] = export_sculpted_prop_glb(
        "arc_rinkvolk_grafting_billhook", m,
        [
            {"custom_band_fn": band_rinkvolk_fruitvine("#f4f0e6")},
            {"color": "#b8844c", "metallic": 0.00, "roughness": 0.44, "library": "wood.cedar.moorish"},
            {"color": "#4b6b3c", "metallic": 0.00, "roughness": 0.60, "library": "cloth.cotton.coarse"},
            {"color": "#dde3ea", "metallic": 0.96, "roughness": 0.15, "library": "metal.steel.brushed"},
            {"color": "#d8922c", "metallic": 0.92, "roughness": 0.22, "library": "metal.brass"},
        ],
        {
            "label": "Torus Rinkvolk Ceramic-White & Orchard-Ash Canopy Grafting Billhook",
            "hand": "R", "kind": "axe", "grip": "fist", "blade": [0.09, 0.48],
            "people": "voth_arcologies", "culture_label": "Torus Rinkvolk", "subset": "Arcology Edibles & Civic Props",
        },
        existing_records,
    )

    # -------------------------------------------------------------------------------------------------------
    # 64. `cap_retiarius_weighted_castnet` (`L`, `shield`, `low_turn: 90`: Arena *retiarius* draped hemp net & lead weights)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    # Authored in `(front=+Z, rear_handle=-Z, top=+Y)` -> transformed by `apply_shield_left_hand_basis`!
    # Gathered crown knot at `(0, 0.24, 0.06)` fanning into 9 draped hemp net folds & 11 cast-lead sinker weights
    add_lathe_y(m, [(0.20, 0.024), (0.24, 0.036), (0.28, 0.022)], n_seg=18, mat_slot=1, offset=(0.0, 0.0, 0.055))
    for kf in range(9):
        u_f = (kf - 4.0) / 4.0
        fx_e = u_f * 0.30
        fy_e = -0.34 + 0.06 * (u_f * u_f)
        fz_e = 0.048 + 0.022 * math.cos(u_f * math.pi)
        add_swept_tube(
            m,
            [(u_f * 0.025, 0.22, 0.058), (fx_e * 0.58, -0.04, fz_e + 0.025), (fx_e, fy_e, fz_e)],
            [(0.012, 0.012), (0.024, 0.014), (0.028, 0.012)],
            mat_slot=0, n_seg=10, flute_amp=0.18, flute_freq=4, twist_rad=12.0,
        )
        add_lathe_y(m, [(fy_e - 0.026, 0.004), (fy_e - 0.010, 0.018), (fy_e + 0.008, 0.005)], n_seg=12, mat_slot=2, offset=(fx_e, 0.0, fz_e))
    # Cross-knotted perimeter boltrope arcs across the draped net fan
    for row_y, row_w, row_z in ((0.08, 0.14, 0.072), (-0.08, 0.22, 0.074), (-0.24, 0.29, 0.062)):
        r_pts = [(xv, row_y + 0.03 * (xv / row_w) ** 2, row_z + 0.016 * (1.0 - (xv / row_w) ** 2)) for xv in np.linspace(-row_w, row_w, 13)]
        add_swept_tube(m, r_pts, [(0.007, 0.007)] * len(r_pts), mat_slot=0, n_seg=8)
    add_shield_rear_grip(m, 0.045, mat_bar=1, mat_strap=3)
    apply_shield_left_hand_basis(m)
    built["cap_retiarius_weighted_castnet"] = export_sculpted_prop_glb(
        "cap_retiarius_weighted_castnet", m,
        [
            {"color": "#bfa36f", "metallic": 0.00, "roughness": 0.80, "library": "fibre.rope.twist", "relief": "quilted_kazaghand"},
            {"color": "#6e4428", "metallic": 0.00, "roughness": 0.62, "library": "leather.cuir_bouilli"},
            {"color": "#646a73", "metallic": 0.89, "roughness": 0.40, "library": "metal.lead.sheet"},
            {"color": "#9b2224", "metallic": 0.00, "roughness": 0.68, "library": "cloth.wool.fulled"},
        ],
        {
            "label": "Arena Retiarius Lead-Weighted Hemp Fighting Cast-Net (Iaculum)",
            "hand": "L", "kind": "shield", "grip": "fist", "low_turn": 90,
            "people": "captives_and_arena", "culture_label": "Captives & Arena", "subset": "Gladiator Panoply",
        },
        existing_records,
    )

    # -------------------------------------------------------------------------------------------------------
    # 65. `cap_wingman_quarry_wedge_hammer` (`R`, `axe`, captive quarryman's sledge & rock-splitting wedge-pick)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.24, 0.005), (-0.21, 0.024), (-0.18, 0.017), (0.54, 0.018), (0.68, 0.022), (0.71, 0.014)], n_seg=20, mat_slot=1, scale_xz=(0.80, 1.15))
    add_helical_cord(m, -0.16, 0.36, 0.016, 0.021, 9.0, 0.0034, mat_slot=2, n_steps=30)
    add_lathe_y(m, [(0.48, 0.021), (0.56, 0.024)], n_seg=18, mat_slot=2)  # Rawhide overstrike collar
    # Heavy forged iron sledge face (`-Z`) + tapered rock-splitting quarry wedge-chisel (`+Z`) at `y = 0.61`
    m.add_box((0.0, 0.61, -0.045), (0.036, 0.042, 0.065), mat_slot=0, bevel=0.005)
    add_lathe_z(m, [(-0.125, 0.036), (-0.105, 0.040)], n_seg=8, mat_slot=3, offset=(0.0, 0.61, 0.0))
    add_swept_tube(
        m,
        [(0.0, 0.61, 0.015), (0.0, 0.605, 0.085), (0.0, 0.590, 0.155)],
        [(0.034, 0.038), (0.022, 0.028), (0.004, 0.026)],
        mat_slot=0, n_seg=12,
    )
    built["cap_wingman_quarry_wedge_hammer"] = export_sculpted_prop_glb(
        "cap_wingman_quarry_wedge_hammer", m,
        [
            {"color": "#4f545c", "metallic": 0.91, "roughness": 0.40, "library": "metal.steel.hammered"},
            {"color": "#7c5838", "metallic": 0.00, "roughness": 0.58, "library": "wood.weathered_brown_planks"},
            {"color": "#6e4226", "metallic": 0.00, "roughness": 0.66, "library": "leather.cuir_bouilli"},
            {"color": "#aeb4bc", "metallic": 0.95, "roughness": 0.22, "library": "metal.steel.brushed"},
        ],
        {
            "label": "Captive Wingman's Heavy Forged-Iron Quarry Wedge & Sledge Hammer",
            "hand": "R", "kind": "axe", "grip": "fist",
            "support": [0.0, -0.16, 0.0, 0.0, 0.34, 0.0], "blade": [0.54, 0.72],
            "people": "captives_and_arena", "culture_label": "Captives & Arena", "subset": "Quarry & Labor Tools",
        },
        existing_records,
    )

    # -------------------------------------------------------------------------------------------------------
    # 66. `vth_king_hetanini_exile_mace` (`R`, `mace`, Crown Auxiliary King Hetānini ironwood & nacre-kapkap war mace)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.20, 0.005), (-0.17, 0.026), (-0.14, 0.017), (0.48, 0.019), (0.56, 0.028), (0.76, 0.016), (0.785, 0.004)], n_seg=22, mat_slot=0)
    add_helical_cord(m, -0.12, 0.38, 0.019, 0.019, 9.0, 0.0032, mat_slot=1, n_steps=30)
    for yr in (-0.13, 0.39, 0.54, 0.73):
        add_lathe_y(m, [(yr - 0.012, 0.023), (yr, 0.027), (yr + 0.012, 0.023)], n_seg=22, mat_slot=2)
    # Sculpted Islander *gata*/*totokia* 8-flanged ironwood star-head (`y = 0.56 .. 0.72`) inlaid w/ nacre pearl-shell *kapkap* discs!
    add_lathe_y(m, [(0.55, 0.026), (0.60, 0.072), (0.64, 0.084), (0.68, 0.072), (0.73, 0.024)], n_seg=24, mat_slot=0, flute_amp=0.22, flute_freq=8)
    for kn in range(4):
        ang = 0.5 * math.pi * kn
        m.add_box((math.cos(ang) * 0.068, 0.64, math.sin(ang) * 0.068), (0.016, 0.022, 0.016), mat_slot=3, bevel=0.004)
    built["vth_king_hetanini_exile_mace"] = export_sculpted_prop_glb(
        "vth_king_hetanini_exile_mace", m,
        [
            {"color": "#3d2218", "metallic": 0.00, "roughness": 0.36, "library": "wood.mahogany", "relief": "pleated_hakama"},
            {"color": "#1c2f54", "metallic": 0.00, "roughness": 0.62, "pattern": "islander/kautoa-hinggi-ikat", "pat_mix": 0.72},
            {"color": "#e2b238", "metallic": 0.95, "roughness": 0.20, "library": "metal.gold"},
            {"color": "#edf2ee", "metallic": 0.08, "roughness": 0.14, "relief": "watered_fluted"},
        ],
        {
            "label": "King Hetānini's Exile Ironwood, Nacre-Kapkap & Solar-Gold War Mace",
            "hand": "R", "kind": "mace", "grip": "fist",
            "support": [0.0, -0.12, 0.0, 0.0, 0.36, 0.0], "blade": [0.54, 0.785],
            "people": "voth_arcologies", "culture_label": "Drum & Torus Arcologies", "subset": "Crown Auxiliary Hero Arms",
        },
        existing_records,
    )

    # -------------------------------------------------------------------------------------------------------
    # 67. `vth_bireme_boarding_grapnel` (`R`, `mace`, 4-fluke bronze/iron naval boarding grapnel + Verlet hawser)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.12, 0.005), (-0.095, 0.024), (-0.075, 0.016), (0.38, 0.017), (0.48, 0.024), (0.535, 0.012)], n_seg=20, mat_slot=0)
    add_helical_cord(m, -0.07, 0.22, 0.0175, 0.0175, 7.0, 0.0034, mat_slot=2, n_steps=26)
    # 4 recurved barbed boarding flukes sweeping outward & down from `(0, 0.48, 0)`
    for kf in range(4):
        ang = 0.5 * math.pi * kf + 0.25 * math.pi
        cx_g, cz_g = math.cos(ang), math.sin(ang)
        fluke_pts = [
            (0.0, 0.48, 0.0),
            (cx_g * 0.068, 0.44, cz_g * 0.068),
            (cx_g * 0.125, 0.36, cz_g * 0.125),
            (cx_g * 0.138, 0.41, cz_g * 0.138),
            (cx_g * 0.115, 0.46, cz_g * 0.115),
        ]
        add_swept_tube(m, fluke_pts, [(0.014, 0.014), (0.012, 0.012), (0.010, 0.010), (0.008, 0.008), (0.002, 0.002)], mat_slot=1, n_seg=10)
    m_h1, m_h2 = gnat.NativePropMesh(), gnat.NativePropMesh()
    add_swept_tube(m_h1, [(0.0, 0.0, 0.0), (0.0, 0.0, 0.15)], [(0.009, 0.009)] * 2, mat_slot=2, n_seg=10, flute_amp=0.18, flute_freq=3, twist_rad=16.0)
    coil_pts = [(math.cos(2.0 * math.pi * k / 16.0) * 0.048, math.sin(2.0 * math.pi * k / 16.0) * 0.048, 0.06 + 0.004 * k) for k in range(17)]
    add_swept_tube(m_h2, coil_pts, [(0.009, 0.009)] * len(coil_pts), mat_slot=2, n_seg=8, cap_ends=True)
    built["vth_bireme_boarding_grapnel"] = export_sculpted_prop_glb(
        "vth_bireme_boarding_grapnel", m,
        [
            {"color": "#525860", "metallic": 0.91, "roughness": 0.36, "library": "metal.steel.hammered"},
            {"color": "#cc8636", "metallic": 0.93, "roughness": 0.25, "library": "metal.bronze.cast"},
            {"color": "#9c7e52", "metallic": 0.00, "roughness": 0.80, "library": "fibre.rope.twist"},
        ],
        {
            "label": "Vothic War-Bireme Four-Fluke Bronze & Iron Boarding Grapnel",
            "hand": "R", "kind": "mace", "grip": "fist", "blade": [0.34, 0.535],
            "people": "chichani", "culture_label": "Chichani (Voth)", "subset": "Vothic Ritual & Naval Props",
        },
        existing_records, tassel_spec=((0.0, -0.105, 0.0), 0.150, 0.135, m_h1, m_h2),
    )

    # -------------------------------------------------------------------------------------------------------
    # 68. `vth_shumari_clay_ledger_stylus` (`L`, `upright: [1, 0, 0]`, bilingual Vothic-Shumari clay ledger + `Slot_Stylus_0`)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    # Cedar & gilded-bronze wax/clay diptych frame (`x = ±0.013, y = -0.135..+0.145, z = -0.095..+0.095`) + bilingual clay face on `+X`
    m.add_box((0.0, 0.005, 0.0), (0.012, 0.138, 0.095), mat_slot=1, bevel=0.004)
    for sy_t in (-0.128, 0.138):
        m.add_box((0.0, sy_t, 0.0), (0.015, 0.010, 0.098), mat_slot=2, bevel=0.003)
    for sz_t in (-0.090, 0.090):
        m.add_box((0.0, 0.005, sz_t), (0.015, 0.138, 0.010), mat_slot=2, bevel=0.003)
    # Bronze diptych hinge barrels along `-Z` spine + binding cord & corner bosses
    for hy_b in (-0.085, -0.025, 0.035, 0.095):
        add_lathe_y(m, [(hy_b - 0.012, 0.007), (hy_b, 0.0085), (hy_b + 0.012, 0.007)], n_seg=16, mat_slot=2, offset=(0.0, 0.0, -0.096))
    # Bilingual Vothic + Shumari inscribed clay face panel (`+X` face, `v=0` at top `+Y`)
    g_tab = np.zeros((10, 10, 3), dtype=np.float32)
    uv_tab = np.zeros((10, 10, 2), dtype=np.float32)
    uv2_tab = np.zeros((10, 10, 2), dtype=np.float32)
    for iy, yv in enumerate(np.linspace(-0.115, 0.125, 10)):
        for ix, zv in enumerate(np.linspace(-0.078, 0.078, 10)):
            g_tab[iy, ix] = (0.0135, yv, zv)
            u01 = (zv + 0.078) / 0.156
            v01 = 1.0 - (yv + 0.115) / 0.240
            uv_tab[iy, ix] = (u01, v01)
            uv2_tab[iy, ix] = (2.0 * u01 - 1.0, 2.0 * v01 - 1.0)
    m._append_grid(g_tab, uv_tab, 0, flip=True, uv2s=uv2_tab)
    # Blïtrit purple wax treaty bulla seal + braided silk seal ribbons at lower corner
    add_lathe_z(m, [(-0.005, 0.004), (0.0, 0.022), (0.005, 0.018), (0.007, 0.004)], n_seg=22, mat_slot=3, offset=(0.015, -0.095, 0.058))
    for sgn_r in (-1.0, 1.0):
        add_swept_tube(m, [(0.015, -0.105, 0.058), (0.016, -0.148, 0.058 + sgn_r * 0.018), (0.014, -0.175, 0.058 + sgn_r * 0.026)], [(0.0025, 0.007)] * 3, mat_slot=3, n_seg=10)

    m_sty = gnat.NativePropMesh()
    add_lathe_y(m_sty, [(-0.085, 0.0015), (-0.060, 0.005), (-0.010, 0.006), (0.055, 0.0055), (0.072, 0.0085), (0.084, 0.010), (0.094, 0.003)], n_seg=20, mat_slot=2, flute_amp=0.06, flute_freq=6)
    add_helical_cord(m_sty, -0.035, 0.035, 0.0062, 0.0062, 5.0, 0.0014, mat_slot=3, n_steps=18, n_seg=8)
    built["vth_shumari_clay_ledger_stylus"] = export_sculpted_prop_glb(
        "vth_shumari_clay_ledger_stylus", m,
        [
            {"custom_band_fn": band_bilingual_vothic_shumari_clay()},
            {"color": "#5e3820", "metallic": 0.00, "roughness": 0.48, "library": "wood.cedar.moorish"},
            {"color": "#dba638", "metallic": 0.94, "roughness": 0.21, "library": "metal.bronze.cast"},
            {"custom_band_fn": band_vothic_royal_inscription("tzintzun", "#4d1968", "#e8b838")},
        ],
        {
            "label": "Bilingual Vothic-Shumari Karum Clay Treaty Ledger & Bronze Stylus",
            "hand": "L", "kind": "tool", "grip": "flat", "upright": [1, 0, 0],
            "slots": {"Slot_Stylus_0": "vth_shumari_bronze_stylus"},
            "people": "chichani", "culture_label": "Chichani (Voth)", "subset": "Vothic Feast & Civic Props",
        },
        existing_records, stage_nodes=[("Slot_Stylus_0", m_sty, (0.014, 0.005, -0.094), {"slot": "stylus_0"})],
    )

    return built


# ===========================================================================================================
# 6. FULL 68-PROP VERIFICATION SUITE & MANIFEST WRITER
# ===========================================================================================================

def verify_all_68_props(props_list: Sequence[Dict[str, Any]]) -> Tuple[int, float]:
    got_ids = [p["id"] for p in props_list]
    assert got_ids == EXPECTED_ALL_68, (
        f"Prop ID order/count mismatch ({len(got_ids)} vs {len(EXPECTED_ALL_68)}): "
        f"missing={set(EXPECTED_ALL_68) - set(got_ids)}, extra={set(got_ids) - set(EXPECTED_ALL_68)}"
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
        for im_meta in imgs:
            assert im_meta.get("mimeType") == "image/jpeg", f"{pid}: non-JPEG image {im_meta}"
            bv = j["bufferViews"][im_meta["bufferView"]]
            raw = bytes(b[bv.get("byteOffset", 0):bv.get("byteOffset", 0) + bv["byteLength"]])
            sizes[im_meta["name"]] = Image.open(io.BytesIO(raw)).size
        assert sizes[f"{pid}_albedo"] == (1024, 1024), f"{pid}: albedo size {sizes.get(f'{pid}_albedo')}"
        assert sizes[f"{pid}_normal"] == (1024, 1024), f"{pid}: normal size {sizes.get(f'{pid}_normal')}"
        assert sizes[f"{pid}_orm"] == (512, 512), f"{pid}: orm size {sizes.get(f'{pid}_orm')}"

        prop_tris = 0
        for m_obj in j["meshes"]:
            prim = m_obj["primitives"][0]
            attrs = prim["attributes"]
            for req in ("POSITION", "NORMAL", "TANGENT", "TEXCOORD_0", "TEXCOORD_1"):
                assert req in attrs, f"{pid} missing {req}"
            assert "COLOR_0" not in attrs, f"{pid} has bare COLOR_0!"
            prop_tris += j["accessors"][prim["indices"]]["count"] // 3
        min_req = 450 if pid == "msh_voth_mothwing_arrow" else 700
        assert prop_tris >= min_req, f"{pid}: too low poly ({prop_tris} tris < {min_req})"
        total_tris_all += prop_tris

        nd_names = {nd.get("name") for nd in j.get("nodes", [])}
        if pid in ("vth_spiced_xocolatl_gourd", "arc_torus_cider_flask"):
            assert {"Sip_0", "Sip_1", "Sip_2", "Sip_Pos"}.issubset(nd_names), f"{pid}: missing Sip nodes {nd_names}"
            assert pr.get("upright") == [0, 1, 0], f"{pid}: missing upright [0,1,0]"
        elif pid in ("vth_tamale_maize_wrap", "arc_drum_roasted_alecap_skewer"):
            assert {"Bite_0", "Bite_1", "Bite_2", "Bite_Pos"}.issubset(nd_names), f"{pid}: missing Bite nodes {nd_names}"
        elif pid == "tz_scepter":
            assert "emissiveTexture" in j["materials"][0], "tz_scepter missing solar-amber emissiveTexture!"

    return total_tris_all, total_bytes_all / (1024.0 * 1024.0)


def main() -> None:
    t0 = time.perf_counter()
    print("[voth_arcologies_props_native] Loading existing prop metadata from props.json & godot_native_props.json...")
    existing_records = _load_existing_prop_records()

    print("[voth_arcologies_props_native] Upgrading 50 existing props + sculpting 18 net-new props (68 total 1K PBR)...")
    up_map = build_upgraded_50_props(existing_records)
    new_map = build_net_new_18_props(existing_records)

    all_map = {**up_map, **new_map}
    props_list = [all_map[pid] for pid in EXPECTED_ALL_68]
    tot_tris, tot_mb = verify_all_68_props(props_list)
    elapsed = time.perf_counter() - t0

    gnat.write_culture_manifest(
        culture_id="voth_arcologies",
        people_entry=None,
        male_items=[],
        female_items=[],
        props_list=props_list,
        elapsed_sec=elapsed,
        manifest_stem="voth_arcologies_props",
    )
    print(
        f"[OK] Compiled & verified all {len(props_list)} 1K PBR props "
        f"({tot_tris:,} total tris, {tot_mb:.2f} MiB, {elapsed:.1f}s) -> "
        f"out/voth_arcologies_props_manifest.json"
    )


if __name__ == "__main__":
    main()
