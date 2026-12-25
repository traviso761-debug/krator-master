#!/usr/bin/env python3
"""Godot-Native 1K PBR Hand Props & Edibles Builder for Wave #3:
  - Talovolci (`talovolci` — Cloud Giants of Spirladunon, Clivobredos, Godstep, Daridel; 1.42x stature,
    strictly sunwise / right-handed `+1` La Tène spirals & triskeles, Gaulish tartan, Ogham-stave arrises,
    Scinropos lung-skin rope, Godstep copper & aura-quartz, pilgrim Pele's amber; 0% English)
  - Vrivolci (`free_giants` — Free Giants & Emancipated Freedmen of Greenstep: Tallwalls, Rilleforge,
    Tallhouse, Cloudstep; 2.0x 4-arm/2-arm Giants + 1.0x freedmen, reforged struck-fetter motifs,
    adopted Talovolci sunwise spirals, West-Crater saltpeter, madder/weld dyes; ZERO Dalab Solar-Eye /
    "The God" emblems, 0% English)
  - Laitwal Glaziers (`glaziers` — The Mara of Opal Valley; 0.94x nocturnal-eyed delvers & glassmasters,
    leaded common-opal moonglass, crystal-opal lenses, silvered Oidong seeing-mirrors, cholet rose/teal/saffron
    + Xanadui gilt, Order-blue Vein Register enamel, 8-spoke lamp-codes & Xanadui sound-grid syllabary; 0% English)

Strict Isolation:
  - Writes ONLY `godot/tools/godot_native_garments/out/talovolci_glaziers_props_manifest.json`
    and `godot/data/characters/pieces/props/<id>.glb` for the owned 51 props.
  - Touches ZERO shared files (`godot_native_props.json`, `activities.json`, etc.).
"""
from __future__ import annotations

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
MANIFEST_OUT = HERE / "out" / "talovolci_glaziers_props_manifest.json"

PATTERNS_ROOT = REPO_ROOT / "core" / "materials" / "patterns"
LIBRARY_ROOT = REPO_ROOT / "core" / "materials" / "library"

for _p in (str(HERE), str(TOOLS_DIR), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

from _trailside_pbr import _compute_lengyel_tangents, assert_glb_100pct_pbr  # noqa: E402

TAU = 2.0 * math.pi
_PATTERN_CACHE: Dict[str, Optional[Dict[str, Any]]] = {}
_LIBRARY_CACHE: Dict[str, Optional[Dict[str, Any]]] = {}


class _GnatNamespace:
    class NativePropMesh:
        def __init__(self) -> None:
            self.P: List[np.ndarray] = []
            self.N: List[np.ndarray] = []
            self.UV: List[np.ndarray] = []
            self.UV2: List[np.ndarray] = []
            self.T: List[np.ndarray] = []
            self.MAT_ID: List[np.ndarray] = []
            self._v_off = 0

        def add_box(
            self,
            center: Tuple[float, float, float],
            half_extents: Tuple[float, float, float],
            mat_slot: int = 0,
            bevel: float = 0.0035,
        ) -> None:
            cx, cy, cz = center
            hx, hy, hz = half_extents
            bv = min(bevel, 0.28 * min(hx, hy, hz))
            axes = [np.array([hx, 0, 0]), np.array([0, hy, 0]), np.array([0, 0, hz])]
            c = np.array([cx, cy, cz], dtype=np.float32)
            for fi in range(3):
                ua, va = axes[(fi + 1) % 3], axes[(fi + 2) % 3]
                lu = max(float(np.linalg.norm(ua)), 1e-6)
                lv = max(float(np.linalg.norm(va)), 1e-6)
                su = max(0.55, (lu - bv) / lu)
                sv = max(0.55, (lv - bv) / lv)
                for sgn in (1.0, -1.0):
                    out_v = sgn * axes[fi]
                    u_ax, v_ax = ua * su, va * sv
                    if np.cross(u_ax, v_ax).dot(out_v) < 0:
                        u_ax, v_ax = v_ax, u_ax
                    fc = c + out_v
                    quad = np.array(
                        [[fc - u_ax - v_ax, fc + u_ax - v_ax], [fc - u_ax + v_ax, fc + u_ax + v_ax]],
                        dtype=np.float32,
                    )
                    uv = np.array([[[0.0, 0.0], [1.0, 0.0]], [[0.0, 1.0], [1.0, 1.0]]], dtype=np.float32)
                    uv2 = np.array([[[-1.0, -1.0], [1.0, -1.0]], [[-1.0, 1.0], [1.0, 1.0]]], dtype=np.float32)
                    self._append_grid(quad, uv, mat_slot, uv2s=uv2)

        def _append_grid(
            self,
            pts: np.ndarray,
            uvs: np.ndarray,
            mat_slot: int,
            flip: bool = False,
            uv2s: Optional[np.ndarray] = None,
        ) -> None:
            R_cnt, C_cnt = pts.shape[:2]
            flat_p = pts.reshape(-1, 3)
            flat_uv = uvs.reshape(-1, 2)
            flat_uv2 = uv2s.reshape(-1, 2) if uv2s is not None else np.zeros_like(flat_uv)
            tris = []
            for i in range(R_cnt - 1):
                for j in range(C_cnt - 1):
                    a = i * C_cnt + j
                    b = (i + 1) * C_cnt + j
                    c = (i + 1) * C_cnt + (j + 1)
                    d = i * C_cnt + (j + 1)
                    if flip:
                        tris.append((a, c, b))
                        tris.append((a, d, c))
                    else:
                        tris.append((a, b, c))
                        tris.append((a, c, d))
            t_arr = np.array(tris, dtype=np.int32)
            va, vb, vc = flat_p[t_arr[:, 0]], flat_p[t_arr[:, 1]], flat_p[t_arr[:, 2]]
            fn = np.cross(vb - va, vc - va)
            vn = np.zeros_like(flat_p, dtype=np.float64)
            for k in range(3):
                np.add.at(vn, t_arr[:, k], fn)
            vn /= np.maximum(np.linalg.norm(vn, axis=1, keepdims=True), 1e-9)
            self.P.append(flat_p)
            self.N.append(vn.astype(np.float32))
            self.UV.append(flat_uv)
            self.UV2.append(flat_uv2)
            self.T.append(t_arr + self._v_off)
            self.MAT_ID.append(np.full(len(flat_p), mat_slot, dtype=np.int32))
            self._v_off += len(flat_p)

    @staticmethod
    def srgb_hex_to_lin(hx: str) -> Tuple[float, float, float]:
        s = hx.lstrip("#")
        return tuple((int(s[i : i + 2], 16) / 255.0) ** 2.2 for i in (0, 2, 4))  # type: ignore[return-value]

    @staticmethod
    def _tile_sample_2d(arr: np.ndarray, out_h: int, out_w: int, rep_u: float, rep_v: float) -> np.ndarray:
        sh, sw = arr.shape[:2]
        u = ((np.arange(out_w, dtype=np.float32) + 0.5) / max(out_w, 1) * max(rep_u, 0.25)) % 1.0
        v = ((np.arange(out_h, dtype=np.float32) + 0.5) / max(out_h, 1) * max(rep_v, 0.25)) % 1.0
        fx = u * sw - 0.5
        fy = v * sh - 0.5
        x0 = np.floor(fx).astype(np.int32) % sw
        y0 = np.floor(fy).astype(np.int32) % sh
        x1 = (x0 + 1) % sw
        y1 = (y0 + 1) % sh
        wx = (fx - np.floor(fx))[None, :]
        wy = (fy - np.floor(fy))[:, None]
        if arr.ndim == 3:
            wx = wx[..., None]
            wy = wy[..., None]
        return (1.0 - wy) * ((1.0 - wx) * arr[np.ix_(y0, x0)] + wx * arr[np.ix_(y0, x1)]) + wy * (
            (1.0 - wx) * arr[np.ix_(y1, x0)] + wx * arr[np.ix_(y1, x1)]
        )

    @staticmethod
    def _sobel_height_to_normal(hgt: np.ndarray, strength: float = 3.2) -> np.ndarray:
        hl, hr = np.roll(hgt, 1, axis=1), np.roll(hgt, -1, axis=1)
        hu, hd = np.roll(hgt, 1, axis=0), np.roll(hgt, -1, axis=0)
        dx = (
            (np.roll(hr, 1, axis=0) + 2.0 * hr + np.roll(hr, -1, axis=0))
            - (np.roll(hl, 1, axis=0) + 2.0 * hl + np.roll(hl, -1, axis=0))
        ) * (0.125 * strength)
        dy = (
            (np.roll(hd, 1, axis=1) + 2.0 * hd + np.roll(hd, -1, axis=1))
            - (np.roll(hu, 1, axis=1) + 2.0 * hu + np.roll(hu, -1, axis=1))
        ) * (0.125 * strength)
        n = np.dstack([-dx, -dy, np.ones_like(dx)])
        return n / np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-6)

    @staticmethod
    def _blend_rnm(n1: np.ndarray, n2: np.ndarray, weight: float = 0.65) -> np.ndarray:
        d = n2 * np.array([weight, weight, 1.0], dtype=np.float32)
        rx, ry = n1[..., 0] + d[..., 0], n1[..., 1] + d[..., 1]
        rz = n1[..., 2] * np.maximum(0.2, d[..., 2])
        inv = 1.0 / np.sqrt(rx * rx + ry * ry + rz * rz + 1e-8)
        return np.stack([rx * inv, ry * inv, rz * inv], axis=-1)

    @staticmethod
    def _procedural_relief(
        relief_kind: str, h: int, w: int, circ: float, length: float
    ) -> Tuple[np.ndarray, np.ndarray]:
        v = np.broadcast_to((np.arange(h, dtype=np.float32)[:, None] + 0.5) / max(h, 1), (h, w))
        u = np.broadcast_to((np.arange(w, dtype=np.float32)[None, :] + 0.5) / max(w, 1), (h, w))
        if relief_kind == "salamander_scute":
            n_rows, n_cols = max(4, int(round(length / 0.036))), max(10, int(round(circ / 0.034)))
            rv = (v * n_rows) % 1.0
            cu = ((u * n_cols + 0.5 * (np.floor(v * n_rows) % 2.0)) % 1.0) - 0.5
            d = np.sqrt((cu * 1.35) ** 2 + ((rv - 0.35) * 1.1) ** 2)
            keel = np.exp(-((cu / 0.11) ** 2)) * (1.0 - np.clip(d * 1.6, 0.0, 1.0))
            rim = np.clip(1.0 - np.abs(d - 0.44) / 0.10, 0.0, 1.0)
            return (
                np.clip(0.62 - 0.40 * np.clip(d * 1.4, 0.0, 1.0) + 0.25 * keel - 0.12 * rim, 0.0, 1.0),
                np.clip(1.0 - 0.36 * np.clip((d - 0.34) / 0.18, 0.0, 1.0), 0.50, 1.0),
            )
        if relief_kind == "quilted_kazaghand":
            nu, nv = max(8, int(round(circ / 0.048))), max(3, int(round(length / 0.048)))
            stitch = np.minimum(
                np.abs(((u * nu + v * nv) % 1.0) - 0.5) * 2.0,
                np.abs(((u * nu - v * nv) % 1.0) - 0.5) * 2.0,
            )
            puff = np.clip(stitch ** 0.55, 0.0, 1.0)
            stud = np.clip(1.0 - np.hypot(((u * nu + v * nv) % 1.0) - 0.5, ((u * nu - v * nv) % 1.0) - 0.5) / 0.11, 0.0, 1.0)
            return np.clip(0.24 + 0.58 * puff + 0.28 * stud, 0.0, 1.0), np.clip(0.66 + 0.34 * puff, 0.55, 1.0)
        if relief_kind == "pleated_hakama":
            saw = 1.0 - np.abs(((u * max(10, int(round(circ / 0.042)))) % 1.0) * 2.0 - 1.0)
            return np.clip(0.25 + 0.62 * saw, 0.0, 1.0), np.clip(0.68 + 0.32 * saw, 0.58, 1.0)
        if relief_kind == "watered_fluted":
            fu = (u * max(12, int(round(circ / 0.022)))) % 1.0
            flute = np.abs(np.sin(math.pi * fu)) ** 0.75
            dam = 0.06 * np.sin(TAU * (u * 22.0 + 0.35 * np.sin(TAU * v * 9.0)) + TAU * v * 14.0)
            return np.clip(0.28 + 0.58 * flute + dam, 0.0, 1.0), np.clip(0.72 + 0.28 * flute, 0.62, 1.0)
        drape = 0.025 * np.sin(TAU * u * 12.0) + 0.020 * np.sin(TAU * v * 8.0)
        return np.clip(0.50 + drape, 0.0, 1.0), np.full((h, w), 0.94, dtype=np.float32)

    @staticmethod
    def compute_lengyel_tangents(pos: np.ndarray, nrm: np.ndarray, uv: np.ndarray, tris: np.ndarray) -> np.ndarray:
        return _compute_lengyel_tangents(pos, nrm, uv, tris.reshape(-1).astype(np.uint32))


class _LibNamespace:
    @staticmethod
    def _valid_img(p: Path) -> bool:
        return p.is_file() and p.stat().st_size > 2048

    @classmethod
    def lfs_load_library_pbr(cls, lib_id: str, size: int = 256) -> Optional[Dict[str, Any]]:
        key = f"{lib_id}@{size}"
        if key in _LIBRARY_CACHE:
            return _LIBRARY_CACHE[key]
        ldir = LIBRARY_ROOT / lib_id
        if not ldir.is_dir():
            _LIBRARY_CACHE[key] = None
            return None
        n_xyz = None
        for nfn in ("normal.jpg", "normal.png"):
            np_p = ldir / nfn
            if cls._valid_img(np_p):
                with Image.open(np_p) as im:
                    n_raw = np.asarray(im.convert("RGB").resize((size, size), Image.Resampling.LANCZOS), dtype=np.float32) / 255.0
                n_xyz = n_raw * 2.0 - 1.0
                n_xyz /= np.maximum(np.linalg.norm(n_xyz, axis=-1, keepdims=True), 1e-6)
                break
        rgh = None
        for rfn in ("roughness.png", "roughness.jpg"):
            rp_p = ldir / rfn
            if cls._valid_img(rp_p):
                with Image.open(rp_p) as im:
                    rgh = np.asarray(im.convert("L").resize((size, size), Image.Resampling.LANCZOS), dtype=np.float32) / 255.0
                break
        alb_lin = None
        for afn in ("albedo.jpg", "albedo.png"):
            ap_p = ldir / afn
            if cls._valid_img(ap_p):
                with Image.open(ap_p) as im:
                    alb_srgb = np.asarray(im.convert("RGB").resize((size, size), Image.Resampling.LANCZOS), dtype=np.float32) / 255.0
                alb_lin = np.power(np.clip(alb_srgb, 0.0, 1.0), 2.2)
                break
        res = {"albedo_lin": alb_lin, "normal_xyz": n_xyz, "roughness": rgh}
        _LIBRARY_CACHE[key] = res
        return res

    @classmethod
    def lfs_load_pattern_pbr(cls, rel_path: str, size: int = 256) -> Optional[Dict[str, Any]]:
        key = f"{rel_path}@{size}"
        if key in _PATTERN_CACHE:
            return _PATTERN_CACHE[key]
        pdir = PATTERNS_ROOT / rel_path
        if not pdir.is_dir():
            _PATTERN_CACHE[key] = None
            return None
        alb_p = pdir / "albedo.jpg"
        if not cls._valid_img(alb_p):
            alb_p = pdir / "albedo.png"
        if not cls._valid_img(alb_p):
            _PATTERN_CACHE[key] = None
            return None
        with Image.open(alb_p) as im:
            alb_srgb = np.asarray(im.convert("RGB").resize((size, size), Image.Resampling.LANCZOS), dtype=np.float32) / 255.0
        alb_lin = np.power(np.clip(alb_srgb, 0.0, 1.0), 2.2)
        n_xyz = None
        for nfn in ("normal.jpg", "normal.png"):
            np_p = pdir / nfn
            if cls._valid_img(np_p):
                with Image.open(np_p) as im:
                    n_raw = np.asarray(im.convert("RGB").resize((size, size), Image.Resampling.LANCZOS), dtype=np.float32) / 255.0
                n_xyz = n_raw * 2.0 - 1.0
                n_xyz /= np.maximum(np.linalg.norm(n_xyz, axis=-1, keepdims=True), 1e-6)
                break
        if n_xyz is None:
            lum = 0.2126 * alb_srgb[..., 0] + 0.7152 * alb_srgb[..., 1] + 0.0722 * alb_srgb[..., 2]
            n_xyz = _GnatNamespace._sobel_height_to_normal(lum, 2.5)
        res = {"albedo_lin": alb_lin, "normal_xyz": n_xyz}
        _PATTERN_CACHE[key] = res
        return res


gnat = _GnatNamespace
lib = _LibNamespace

EXPECTED_PROPS: List[str] = [
    # 13 Ported Giant/Celtic Core Arms
    "msh_talovolci_celtic_arrow",
    "msh_talovolci_gaesum",
    "msh_talovolci_gallic_spear",
    "msh_talovolci_hexagonal_shield",
    "msh_talovolci_la_tene_dagger",
    "msh_talovolci_la_tene_long_sword",
    "msh_talovolci_long_oval_shield",
    "msh_talovolci_oblong_shield",
    "msh_talovolci_rectangular_shield",
    "msh_talovolci_round_shield",
    "msh_dalab_falx",
    "msh_dalab_rhomphaia",
    "msh_dalab_rhomphaia_breaker",
    # 8 Net-New Talovolci Props
    "tlv_carnyx_boar_warhorn",
    "tlv_scinropos_lungskin_coil",
    "tlv_druid_aura_quartz_sickle",
    "tlv_peles_amber_torc_casket",
    "tlv_ogham_spiral_tally_stave",
    "tlv_godstep_copper_ingot_tongs",
    "tlv_daridel_legion_phalera_baton",
    "tlv_spirladunon_felling_broadaxe",
    # 8 Net-New Vrivolci Props
    "vrv_rilleforge_fetter_chisel_maul",
    "vrv_four_arm_hooked_billhook",
    "vrv_struck_shackle_oath_standard",
    "vrv_tallwalls_nitre_leach_scoop",
    "vrv_walker_grappling_chain_hook",
    "vrv_madder_weld_dye_paddle",
    "vrv_clodosriba_glow_mushroom_lantern",
    "vrv_boulder_sling_lever_staff",
    # 4 Giant Progressive Edibles
    "Bite_TalovolciCombCakeWedge",
    "Sip_TalovolciHeatherBraggotHorn",
    "Bite_VrivolciRilleRoastBoarLoaf",
    "Sip_VrivolciGreenstepMistTeaTankard",
    # 9 Ported Glazier/Tungang Core Props
    "glazier_opal_click_wheel",
    "glazier_potch_wire_saw",
    "iridescent_opal_prism",
    "moonglass_pane",
    "msh_glazier_blowpipe_punt_lance",
    "msh_glazier_obsidian_shard_sling",
    "tungang_bait_tin_open",
    "lantern",
    "pickaxe",
    # 6 Net-New Glazier Props
    "glz_gaphar_glassblowing_iron",
    "glz_seeing_mirror_silvered_disc",
    "glz_crystal_opal_loupe_caliper",
    "glz_vein_register_enamel_ledger",
    "glz_waxcloth_dust_respirator_lamp",
    "glz_black_opal_fifth_casket",
    # 3 Glazier Progressive Edibles
    "Bite_GlazierRoastedOpalLotusRoot",
    "Bite_GlazierDarkAditAlecapPasty",
    "Sip_GlazierCeladonOidongTeaCup",
]


# ==============================================================================
# GEOMETRY & CULTURAL EPIGRAPHY HELPERS (0% English; sunwise +1 spirals; 0% Dalab Eye)
# ==============================================================================

def _add_swept_tube(
    mesh: _GnatNamespace.NativePropMesh,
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
    R_n, C_n = len(pts_c), n_seg + 1
    grid = np.zeros((R_n, C_n, 3), dtype=np.float32)
    uvs = np.zeros((R_n, C_n, 2), dtype=np.float32)
    uv2s = np.zeros((R_n, C_n, 2), dtype=np.float32)
    prev_n = np.array([1.0, 0.0, 0.0], dtype=np.float64)
    for i in range(R_n):
        tang = (
            (pts_c[1] - pts_c[0])
            if i == 0
            else ((pts_c[-1] - pts_c[-2]) if i == R_n - 1 else (pts_c[i + 1] - pts_c[i - 1]))
        )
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
            ang = (j % n_seg) * (TAU / n_seg)
            fl = 1.0 + flute_amp * math.cos(flute_freq * ang + twist_rad * vc)
            grid[i, j] = pts_c[i] + n_vec * (math.cos(ang) * rn * fl) + b_vec * (math.sin(ang) * rb * fl)
            uvs[i, j] = (j / float(n_seg), vc)
            uv2s[i, j] = (0.0, 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


def _add_lathe_y(
    mesh: _GnatNamespace.NativePropMesh,
    profile_yr: Sequence[Tuple[float, float]],
    n_seg: int = 24,
    mat_slot: int = 0,
    offset: Tuple[float, float, float] = (0.0, 0.0, 0.0),
    scale_xz: Tuple[float, float] = (1.0, 1.0),
    flute_amp: float = 0.0,
    flute_freq: int = 8,
) -> None:
    R_n, C_n = len(profile_yr), n_seg + 1
    grid = np.zeros((R_n, C_n, 3), dtype=np.float32)
    uvs = np.zeros((R_n, C_n, 2), dtype=np.float32)
    uv2s = np.zeros((R_n, C_n, 2), dtype=np.float32)
    ox, oy, oz = offset
    sx, sz = scale_xz
    for i, (yv, rv) in enumerate(profile_yr):
        vc = i / float(max(R_n - 1, 1))
        for j in range(C_n):
            ang = (j % n_seg) * (TAU / n_seg)
            fl = 1.0 + flute_amp * math.cos(flute_freq * ang) * math.sin(vc * math.pi)
            grid[i, j] = (ox + math.cos(ang) * rv * sx * fl, oy + yv, oz + math.sin(ang) * rv * sz * fl)
            uvs[i, j] = (j / float(n_seg), vc)
            uv2s[i, j] = (0.0, 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


def _add_lathe_z(
    mesh: _GnatNamespace.NativePropMesh,
    profile_zr: Sequence[Tuple[float, float]],
    n_seg: int = 24,
    mat_slot: int = 0,
    offset: Tuple[float, float, float] = (0.0, 0.0, 0.0),
    scale_xy: Tuple[float, float] = (1.0, 1.0),
    flute_amp: float = 0.0,
    flute_freq: int = 8,
) -> None:
    R_n, C_n = len(profile_zr), n_seg + 1
    grid = np.zeros((R_n, C_n, 3), dtype=np.float32)
    uvs = np.zeros((R_n, C_n, 2), dtype=np.float32)
    uv2s = np.zeros((R_n, C_n, 2), dtype=np.float32)
    ox, oy, oz = offset
    sx, sy = scale_xy
    for i, (zv, rv) in enumerate(profile_zr):
        vc = i / float(max(R_n - 1, 1))
        for j in range(C_n):
            ang = (j % n_seg) * (TAU / n_seg)
            fl = 1.0 + flute_amp * math.cos(flute_freq * ang) * math.sin(vc * math.pi)
            grid[i, j] = (ox + math.cos(ang) * rv * sx * fl, oy + math.sin(ang) * rv * sy * fl, oz + zv)
            uvs[i, j] = (j / float(n_seg), vc)
            uv2s[i, j] = (0.0, 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


def _add_ring_xz(
    mesh: gnat.NativePropMesh,
    center: Tuple[float, float, float],
    major_r: float,
    minor_r: float,
    mat_slot: int = 0,
    n_u: int = 24,
    n_v: int = 8,
    tilt_x: float = 0.0,
    tilt_z: float = 0.0,
    arc_frac: float = 1.0,
) -> None:
    cx, cy, cz = center
    ca_x, sa_x = math.cos(tilt_x), math.sin(tilt_x)
    ca_z, sa_z = math.cos(tilt_z), math.sin(tilt_z)
    pts: List[Tuple[float, float, float]] = []
    rads: List[Tuple[float, float]] = []
    for i in range(n_u + 1):
        ang = (TAU * arc_frac * i) / n_u
        lx, ly, lz = major_r * math.cos(ang), 0.0, major_r * math.sin(ang)
        y1 = ly * ca_x - lz * sa_x
        z1 = ly * sa_x + lz * ca_x
        x2 = lx * ca_z - y1 * sa_z
        y2 = lx * sa_z + y1 * ca_z
        pts.append((cx + x2, cy + y2, cz + z1))
        rads.append((minor_r, minor_r))
    _add_swept_tube(mesh, pts, rads, mat_slot=mat_slot, n_seg=n_v, cap_ends=(arc_frac < 0.999))


def _add_sunwise_spiral_3d(
    mesh: gnat.NativePropMesh,
    cx: float,
    cy: float,
    cz: float,
    radius: float,
    turns: float,
    tube_r: float,
    mat_slot: int,
    plane: str = "xy",
) -> None:
    """Strictly sunwise / right-handed (+1, outward clockwise as viewed from +Z or +Y) 3D tube spiral."""
    n = max(14, int(round(turns * 16)))
    pts: List[Tuple[float, float, float]] = []
    rads: List[Tuple[float, float]] = []
    for i in range(n + 1):
        t = i / float(n)
        rad = radius * (0.12 + 0.88 * t)
        ang = t * turns * TAU
        if plane == "xz":
            pts.append((cx + math.cos(ang) * rad, cy, cz + math.sin(ang) * rad))
        elif plane == "yz":
            pts.append((cx, cy + math.sin(-ang) * rad, cz + math.cos(-ang) * rad))
        else:
            pts.append((cx + math.cos(-ang) * rad, cy + math.sin(-ang) * rad, cz))
        rads.append((tube_r * (1.15 - 0.30 * t), tube_r * (1.15 - 0.30 * t)))
    _add_swept_tube(mesh, pts, rads, mat_slot=mat_slot, n_seg=7, cap_ends=True)


def _add_forged_blade_y(
    mesh: gnat.NativePropMesh,
    profile_yz_w_t: Sequence[Tuple[float, float, float, float]],
    mat_slot: int,
    x_off: float = 0.0,
) -> None:
    """Sculpted diamond-section forged blade along +Y.
    Each tuple: (y, z_center, half_width_z, half_thick_x).
    When z_center curves toward +Z, concave inner edge faces +Z (falx/rhomphaia/sickle).
    """
    R_n = len(profile_yz_w_t)
    C_n = 5
    grid = np.zeros((R_n, C_n, 3), dtype=np.float32)
    uvs = np.zeros((R_n, C_n, 2), dtype=np.float32)
    uv2s = np.zeros((R_n, C_n, 2), dtype=np.float32)
    for i, (yv, zc, hw, ht) in enumerate(profile_yz_w_t):
        vc = i / float(max(R_n - 1, 1))
        pts_ring = [
            (x_off, yv, zc + hw),
            (x_off + ht, yv, zc),
            (x_off, yv, zc - hw),
            (x_off - ht, yv, zc),
            (x_off, yv, zc + hw),
        ]
        for j in range(C_n):
            grid[i, j] = pts_ring[j]
            uvs[i, j] = (j / 4.0, vc)
            uv2s[i, j] = (1.0 if (j % 2 == 0) else 0.0, 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


def _apply_shield_left_hand_basis(mesh: gnat.NativePropMesh) -> None:
    """Canonical `LeftHand` (`low_turn: 90`) shield basis:
    authored `(front=+Z, rear_handle=-Z, top=+Y, right=+X)` ->
    `front=-X` (outward), `handle=+X` (palm), `top=-Y` (`LeftHand` thumb-side) + `4 deg` forearm cant."""
    R_y = np.array([[0.0, 0.0, -1.0], [0.0, 1.0, 0.0], [1.0, 0.0, 0.0]], dtype=np.float32)
    R_x180 = np.array([[1.0, 0.0, 0.0], [0.0, -1.0, 0.0], [0.0, 0.0, -1.0]], dtype=np.float32)
    ca, sa = math.cos(math.radians(4.0)), math.sin(math.radians(4.0))
    R_cant = np.array([[ca, -sa, 0.0], [sa, ca, 0.0], [0.0, 0.0, 1.0]], dtype=np.float32)
    M = R_cant @ R_x180 @ R_y
    for idx in range(len(mesh.P)):
        mesh.P[idx] = (mesh.P[idx] @ M.T).astype(np.float32)
        mesh.N[idx] = (mesh.N[idx] @ M.T).astype(np.float32)


def _add_shield_body_xy(
    mesh: gnat.NativePropMesh,
    shape: str,
    hw: float,
    hh: float,
    camber_z: float,
    thick: float,
    mat_front: int,
    mat_rim: int,
    mat_boss: int,
    mat_back: int,
) -> None:
    """Build cambered Gaulish shield in XY (`front=+Z`, rear grip at `(0,0,0)`), with spina, boss & rim."""
    nx, ny = 18, 22
    z_base = 0.026
    for side in (0, 1):
        mat = mat_front if side == 0 else mat_back
        z_off = z_base if side == 0 else (z_base - thick)
        pts_g = np.zeros((ny + 1, nx + 1, 3), dtype=np.float32)
        uvs_g = np.zeros((ny + 1, nx + 1, 2), dtype=np.float32)
        uv2s_g = np.zeros((ny + 1, nx + 1, 2), dtype=np.float32)
        for iy in range(ny + 1):
            ty = -1.0 + 2.0 * (iy / float(ny))
            yv = ty * hh
            if shape == "oval":
                w_scale = math.sqrt(max(0.04, 1.0 - 0.88 * ty * ty))
            elif shape == "hex":
                w_scale = max(0.38, 1.0 - 0.56 * max(0.0, abs(ty) - 0.34) / 0.66)
            elif shape == "oblong":
                w_scale = math.sqrt(max(0.20, 1.0 - 0.68 * (abs(ty) ** 3.2)))
            else:
                w_scale = 1.0
            for ix in range(nx + 1):
                tx = -1.0 + 2.0 * (ix / float(nx))
                xv = tx * hw * w_scale
                cz = camber_z * (1.0 - 0.72 * tx * tx - 0.18 * ty * ty)
                pts_g[iy, ix] = (xv, yv, z_off + cz)
                uvs_g[iy, ix] = (0.5 + 0.48 * tx * w_scale, 0.5 + 0.48 * ty)
                uv2s_g[iy, ix] = (tx, ty)
        mesh._append_grid(pts_g, uvs_g, mat, flip=(side == 1), uv2s=uv2s_g)

    # Outer stitched rawhide/bronze rim loop
    rim_pts: List[Tuple[float, float, float]] = []
    n_rim = 40
    for k in range(n_rim + 1):
        ang = TAU * k / float(n_rim)
        ty = math.sin(ang)
        tx = math.cos(ang)
        if shape == "oval":
            xv, yv = hw * tx * 0.98, hh * ty
        elif shape == "hex":
            # 6-point hexagon interpolation
            idx6 = (k * 6.0) / n_rim
            i0 = int(math.floor(idx6)) % 6
            f6 = idx6 - math.floor(idx6)
            hex_v = [
                (0.0, hh), (hw, hh * 0.42), (hw, -hh * 0.42),
                (0.0, -hh), (-hw, -hh * 0.42), (-hw, hh * 0.42),
            ]
            p0, p1 = hex_v[i0], hex_v[(i0 + 1) % 6]
            xv = p0[0] + (p1[0] - p0[0]) * f6
            yv = p0[1] + (p1[1] - p0[1]) * f6
        elif shape == "oblong":
            sgn_x = 1.0 if tx >= 0 else -1.0
            sgn_y = 1.0 if ty >= 0 else -1.0
            xv = sgn_x * hw * (abs(tx) ** 0.58)
            yv = sgn_y * hh * (abs(ty) ** 0.58)
        else:
            # Rectangular perimeter
            t_p = (k / float(n_rim)) * 4.0
            seg_i = int(math.floor(t_p)) % 4
            fs = t_p - math.floor(t_p)
            rect_v = [(-hw, hh), (hw, hh), (hw, -hh), (-hw, -hh)]
            p0, p1 = rect_v[seg_i], rect_v[(seg_i + 1) % 4]
            xv = p0[0] + (p1[0] - p0[0]) * fs
            yv = p0[1] + (p1[1] - p0[1]) * fs
        nx_f = xv / max(hw, 1e-4)
        ny_f = yv / max(hh, 1e-4)
        cz = camber_z * (1.0 - 0.72 * nx_f * nx_f - 0.18 * ny_f * ny_f)
        rim_pts.append((xv, yv, z_base - thick * 0.45 + cz))
    _add_swept_tube(mesh, rim_pts, [(thick * 0.75, thick * 0.75)] * len(rim_pts), mat_slot=mat_rim, n_seg=8, cap_ends=False)

    # Central Gaulish fusiform spina + butterfly/barleycorn bronze umbo boss + sunwise spirals
    spina_pts = [(0.0, -hh * 0.74, z_base + camber_z * 0.92), (0.0, 0.0, z_base + camber_z + 0.018), (0.0, hh * 0.74, z_base + camber_z * 0.92)]
    _add_swept_tube(mesh, spina_pts, [(0.012, 0.008), (0.036, 0.024), (0.012, 0.008)], mat_slot=mat_back, n_seg=12)
    _add_lathe_z(
        mesh,
        [(0.0, 0.078), (0.012, 0.072), (0.032, 0.048), (0.046, 0.018), (0.052, 0.003)],
        n_seg=22,
        mat_slot=mat_boss,
        offset=(0.0, 0.0, z_base + camber_z + 0.004),
    )
    mesh.add_box((0.0, 0.0, z_base + camber_z + 0.008), (0.125, 0.034, 0.008), mat_slot=mat_boss)
    for dy_s in (-hh * 0.44, hh * 0.44):
        _add_sunwise_spiral_3d(mesh, 0.0, dy_s, z_base + camber_z * 0.96 + 0.010, 0.085, 1.8, 0.0055, mat_boss, "xy")

    # Rear iron-and-oak grip bar centered at palm (0, 0, 0)
    mesh.add_box((0.0, 0.0, 0.0), (0.015, 0.082, 0.013), mat_slot=mat_back)
    for sy_g in (-0.076, 0.076):
        mesh.add_box((0.0, sy_g, 0.012), (0.018, 0.014, 0.016), mat_slot=mat_boss)


def _paint_band_sunwise_spiral_shield(bg_rgb: Tuple[int, int, int], fg_rgb: Tuple[int, int, int], accent_rgb: Tuple[int, int, int]) -> Callable[[np.ndarray, np.ndarray], None]:
    def _fn(alb_srgb: np.ndarray, hgt: np.ndarray) -> None:
        sh, sw = alb_srgb.shape[:2]
        px = min(14, max(1, sw // 12))
        py = min(10, max(1, sh // 10))
        if sw <= 2 * px or sh <= 2 * py:
            return
        im = Image.fromarray(np.clip(alb_srgb * 255.0, 0, 255).astype(np.uint8), "RGB")
        hm = Image.new("L", (sw, sh), 128)
        dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
        dc.rectangle([px, py, sw - px, sh - py], outline=fg_rgb, width=max(2, sh // 28))
        # 3 sunwise (+1 clockwise) triskele spirals across strip
        for cx_f in (0.25, 0.50, 0.75):
            cx, cy = int(sw * cx_f), sh // 2
            rad_max = min(sw * 0.10, sh * 0.34)
            pts = []
            for k in range(36):
                t = k / 35.0
                ang = t * 2.1 * TAU
                rr = rad_max * (0.12 + 0.88 * t)
                pts.append((cx + math.cos(ang) * rr, cy + math.sin(ang) * rr))
            col = fg_rgb if cx_f != 0.50 else accent_rgb
            dc.line(pts, fill=col, width=max(2, sh // 24))
            dh.line(pts, fill=225, width=max(2, sh // 24))
        alb_srgb[:] = np.asarray(im, np.float32) / 255.0
        hgt[:] = np.clip(hgt + (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.45, 0.0, 1.0)
    return _fn


def _paint_band_vrivolci_struck_fetter() -> Callable[[np.ndarray, np.ndarray], None]:
    """Vrivolci constitutional broken-shackle + adopted sunwise spiral motif (ZERO Dalab Solar-Eye, 0% English)."""
    def _fn(alb_srgb: np.ndarray, hgt: np.ndarray) -> None:
        sh, sw = alb_srgb.shape[:2]
        px = min(14, max(1, sw // 12))
        py = min(8, max(1, sh // 10))
        if sw <= 2 * px or sh <= 2 * py:
            return
        im = Image.fromarray(np.clip(alb_srgb * 255.0, 0, 255).astype(np.uint8), "RGB")
        hm = Image.new("L", (sw, sh), 128)
        dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
        weld = (224, 184, 56)
        iron = (64, 68, 76)
        dc.rectangle([px, py, sw - px, sh - py], outline=weld, width=max(2, sh // 26))
        cx, cy = sw // 2, sh // 2
        r_link = int(min(sw * 0.09, sh * 0.28))
        # Two sundered manacle halves parted horizontally
        dc.arc([cx - r_link * 2, cy - r_link, cx - 6, cy + r_link], start=70, end=290, fill=weld, width=max(3, sh // 18))
        dc.arc([cx + 6, cy - r_link, cx + r_link * 2, cy + r_link], start=-110, end=110, fill=weld, width=max(3, sh // 18))
        dh.arc([cx - r_link * 2, cy - r_link, cx - 6, cy + r_link], start=70, end=290, fill=232, width=max(3, sh // 18))
        dh.arc([cx + 6, cy - r_link, cx + r_link * 2, cy + r_link], start=-110, end=110, fill=232, width=max(3, sh // 18))
        # Flanking sunwise spirals
        for sgn in (-1, 1):
            scx = cx + sgn * int(sw * 0.28)
            pts = []
            rm = min(sw * 0.07, sh * 0.26)
            for k in range(28):
                t = k / 27.0
                ang = t * 1.8 * TAU
                rr = rm * (0.15 + 0.85 * t)
                pts.append((scx + math.cos(ang) * rr, cy + math.sin(ang) * rr))
            dc.line(pts, fill=weld, width=max(2, sh // 26))
            dh.line(pts, fill=215, width=max(2, sh // 26))
        _ = iron
        alb_srgb[:] = np.asarray(im, np.float32) / 255.0
        hgt[:] = np.clip(hgt + (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.45, 0.0, 1.0)
    return _fn


def _paint_band_glazier_lamp_register() -> Callable[[np.ndarray, np.ndarray], None]:
    """Order-blue enamel & Xanadui-gilt 8-spoke Tungang lamp-code wheel + sound-grid bars (0% English)."""
    def _fn(alb_srgb: np.ndarray, hgt: np.ndarray) -> None:
        sh, sw = alb_srgb.shape[:2]
        px = min(14, max(1, sw // 12))
        py = min(8, max(1, sh // 10))
        if sw <= 2 * px or sh <= 2 * py:
            return
        im = Image.fromarray(np.clip(alb_srgb * 255.0, 0, 255).astype(np.uint8), "RGB")
        hm = Image.new("L", (sw, sh), 128)
        dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
        gilt = (232, 186, 68)
        opal = (158, 226, 224)
        dc.rectangle([px, py, sw - px, sh - py], outline=gilt, width=max(2, sh // 24))
        cx, cy = int(sw * 0.28), sh // 2
        rw = max(4, int(min(sw * 0.09, sh * 0.32)))
        dc.ellipse([cx - rw, cy - rw, cx + rw, cy + rw], outline=gilt, width=max(2, sh // 28))
        for k in range(8):
            a = k * TAU / 8.0
            p1 = (cx + math.cos(a) * rw, cy + math.sin(a) * rw)
            dc.line([(cx, cy), p1], fill=gilt, width=max(1, sh // 36))
            dh.line([(cx, cy), p1], fill=226, width=max(1, sh // 36))
        # Xanadui sound-grid geometric syllabary cells & vein tally ticks (zero Latin letters)
        gx0 = int(sw * 0.48)
        cell_w = max(6, int(sw * 0.06))
        cell_h = max(4, int(sh * 0.16))
        for r_i in range(3):
            for c_i in range(5):
                x0 = gx0 + c_i * (cell_w + 6)
                y0 = py + 6 + r_i * (cell_h + 4)
                if x0 + cell_w < sw - px and y0 + cell_h < sh - py:
                    dc.rectangle([x0, y0, x0 + cell_w, y0 + cell_h], outline=gilt, width=1)
                    dc.ellipse([x0 + 2, y0 + 2, x0 + min(6, cell_w - 1), y0 + min(6, cell_h - 1)], fill=opal)
        alb_srgb[:] = np.asarray(im, np.float32) / 255.0
        hgt[:] = np.clip(hgt + (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.45, 0.0, 1.0)
    return _fn


# ==============================================================================
# 1K PBR GLB EXPORTER
# ==============================================================================

def _export_prop_glb(
    prop_id: str,
    mesh: gnat.NativePropMesh,
    slot_materials: Sequence[Dict[str, Any]],
    prop_meta: Dict[str, Any],
    tassel_spec: Optional[Tuple[Tuple[float, float, float], float, float, gnat.NativePropMesh, gnat.NativePropMesh]] = None,
    stage_nodes: Optional[Sequence[Tuple[str, gnat.NativePropMesh, Tuple[float, float, float], Dict[str, Any]]]] = None,
    marker_nodes: Optional[Sequence[Tuple[str, Tuple[float, float, float], Dict[str, Any]]]] = None,
) -> Dict[str, Any]:
    assert prop_id in EXPECTED_PROPS, f"Unexpected prop_id: {prop_id}"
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
        col_lin = np.asarray(
            gnat.srgb_hex_to_lin(sm["color"]) if isinstance(sm["color"], str) else sm["color"],
            dtype=np.float32,
        )
        met = float(sm.get("metallic", 0.0))
        rgh = float(sm.get("roughness", 0.50))
        relief = str(sm.get("relief", "watered_fluted" if met > 0.5 else "salamander_scute"))
        hgt_s, ao_s = gnat._procedural_relief(relief, sh, W, 0.28, 0.36)
        alb_s = np.clip(col_lin[None, None, :] * (0.86 + 0.28 * hgt_s[..., None]), 0.0, 1.0)

        lib_id = sm.get("library")
        lp = lib.lfs_load_library_pbr(str(lib_id), size=256) if lib_id else None
        if lp is not None and lp.get("albedo_lin") is not None:
            lalb = gnat._tile_sample_2d(lp["albedo_lin"], sh, W, 2.5, 1.5)
            lum = 0.2126 * lalb[..., 0] + 0.7152 * lalb[..., 1] + 0.0722 * lalb[..., 2]
            grain = np.clip(lum / max(float(lum.mean()), 0.06), 0.48, 1.55)[..., None]
            keep_l = float(sm.get("lib_keep", 0.32))
            alb_s = np.clip(alb_s * (1.0 - keep_l) * grain + lalb * keep_l, 0.0, 1.0)

        pat_rel = sm.get("pattern")
        pnrm_extra = None
        if pat_rel:
            pat = lib.lfs_load_pattern_pbr(str(pat_rel), size=256)
            if pat is not None:
                rep_u = float(sm.get("pat_rep_u", 2.5))
                rep_v = float(sm.get("pat_rep_v", 1.2))
                palb = gnat._tile_sample_2d(pat["albedo_lin"], sh, W, rep_u, rep_v)
                pnrm_extra = gnat._tile_sample_2d(pat["normal_xyz"], sh, W, rep_u, rep_v)
                mix_a = float(sm.get("pat_mix", 0.72))
                alb_s = alb_s * (1.0 - mix_a) + palb * mix_a

        painter = sm.get("painter")
        if painter is not None:
            alb_srgb_band = np.power(np.clip(alb_s, 0.0, 1.0), 1.0 / 2.2)
            painter(alb_srgb_band, hgt_s)
            alb_s = np.power(np.clip(alb_srgb_band, 0.0, 1.0), 2.2)

        nrm_s = gnat._sobel_height_to_normal(hgt_s, float(sm.get("relief_strength", 2.8)))
        if lp is not None and lp.get("normal_xyz") is not None:
            lnrm = gnat._tile_sample_2d(lp["normal_xyz"], sh, W, 2.5, 1.5)
            nrm_s = gnat._blend_rnm(nrm_s, lnrm, 0.62)
        if pnrm_extra is not None:
            nrm_s = gnat._blend_rnm(nrm_s, pnrm_extra, 0.72)

        if lp is not None and lp.get("roughness") is not None:
            lrgh = gnat._tile_sample_2d(lp["roughness"], sh, W, 2.5, 1.5)
            rgh_arr = np.clip(0.62 * rgh + 0.38 * lrgh, 0.06, 0.95)
        else:
            rgh_arr = np.full((sh, W), rgh, dtype=np.float32)

        if sm.get("emissive") is not None:
            if em_full is None:
                em_full = np.zeros((H, W, 3), dtype=np.float32)
            ec = np.asarray(
                gnat.srgb_hex_to_lin(sm["emissive"]) if isinstance(sm["emissive"], str) else sm["emissive"],
                dtype=np.float32,
            )
            e_en = float(sm.get("emissive_energy", 2.0))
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

    gltf_meshes: List[Dict[str, Any]] = []
    root_children: List[int] = []
    if len(mesh.P) > 0:
        gltf_meshes.append(_emit_mesh_obj(mesh, prop_id))
        gltf_nodes: List[Dict[str, Any]] = [{"name": prop_id, "mesh": 0}]
    else:
        gltf_nodes = [{"name": prop_id}]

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
    Image.fromarray(np.rint(alb_srgb * 255.0).astype(np.uint8), "RGB").save(
        alb_buf, "JPEG", quality=95, subsampling=1, optimize=True
    )
    tx_alb = _put_img_bytes(alb_buf.getvalue(), "image/jpeg", "albedo")

    orm_buf = io.BytesIO()
    Image.fromarray(np.rint(np.clip(orm_512, 0.0, 1.0) * 255.0).astype(np.uint8), "RGB").save(
        orm_buf, "JPEG", quality=95, subsampling=0, optimize=True
    )
    tx_orm = _put_img_bytes(orm_buf.getvalue(), "image/jpeg", "orm")

    nrm_buf = io.BytesIO()
    Image.fromarray(np.rint(np.clip(nrm, 0.0, 1.0) * 255.0).astype(np.uint8), "RGB").save(
        nrm_buf, "JPEG", quality=95, subsampling=1, optimize=True
    )
    tx_nrm = _put_img_bytes(nrm_buf.getvalue(), "image/jpeg", "normal")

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
        tx_em = _put_img_bytes(em_buf.getvalue(), "image/jpeg", "emissive")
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
        "asset": {"version": "2.0", "generator": "Krator Talovolci/Vrivolci/Glaziers 1K Prop Compiler v2"},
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
    js = json.dumps(gltf_j, separators=(",", ":")).encode("utf-8")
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
    rec["godot_native"] = True
    del alb, ao_1k, rgh_1k, met_1k, nrm, em_full, orm_512
    gc.collect()
    return rec


# ==============================================================================
# SHARED MATERIAL PRESETS
# ==============================================================================

MAT_TLV_OAK = {"color": "#7a5c3e", "metallic": 0.00, "roughness": 0.56, "library": "wood.beam"}
MAT_TLV_BRONZE = {"color": "#c99232", "metallic": 0.92, "roughness": 0.24, "library": "metal.bronze.cast"}
MAT_TLV_GOLD = {"color": "#e5b33a", "metallic": 0.96, "roughness": 0.19, "library": "metal.gold"}
MAT_TLV_STEEL = {"color": "#7c848e", "metallic": 0.93, "roughness": 0.23, "library": "metal.steel.hammered"}
MAT_TLV_IRON = {"color": "#484e56", "metallic": 0.88, "roughness": 0.36, "library": "metal.iron"}
MAT_TLV_LUNGSKIN = {"color": "#384846", "metallic": 0.00, "roughness": 0.48, "library": "leather.cuir_bouilli"}
MAT_TLV_LUNGRIB = {"color": "#7a887e", "metallic": 0.00, "roughness": 0.62, "library": "bark.cord.braided"}
MAT_TLV_COPPER = {"color": "#c25e30", "metallic": 0.93, "roughness": 0.25, "library": "metal.copper.mantra"}
MAT_TLV_CORAL = {"color": "#c84638", "metallic": 0.00, "roughness": 0.22, "relief": "watered_fluted"}
MAT_TLV_QUARTZ = {"color": "#7ce4ea", "metallic": 0.08, "roughness": 0.12, "library": "inlay.opal", "emissive": "#4cc8d2", "emissive_energy": 0.55}
MAT_TLV_AMBER = {"color": "#ee9624", "metallic": 0.04, "roughness": 0.14, "library": "rock.amber.blueearth", "emissive": "#d86e14", "emissive_energy": 0.45}
MAT_TLV_TARTAN = {"color": "#d8b838", "metallic": 0.00, "roughness": 0.78, "library": "cloth.wool.fulled", "pattern": "talovolci/gaulish-tartan", "pat_mix": 0.78}

MAT_VRV_IRON = {"color": "#3d424a", "metallic": 0.89, "roughness": 0.34, "library": "metal.iron.pitted"}
MAT_VRV_STEEL = {"color": "#8c949e", "metallic": 0.93, "roughness": 0.24, "library": "metal.steel.hammered"}
MAT_VRV_BASALT = {"color": "#3c3e44", "metallic": 0.00, "roughness": 0.68, "library": "rock.basalt.polygonal"}
MAT_VRV_CORKOAK = {"color": "#6e5034", "metallic": 0.00, "roughness": 0.58, "library": "wood.carved"}
MAT_VRV_MADDER = {"color": "#a82a22", "metallic": 0.00, "roughness": 0.64, "library": "cloth.wool.fulled"}
MAT_VRV_WELD = {"color": "#dcb83a", "metallic": 0.00, "roughness": 0.58, "library": "cloth.silk.golden_cable"}
MAT_VRV_NITRE = {"color": "#eef2f4", "metallic": 0.02, "roughness": 0.28, "library": "ground.salt"}
MAT_VRV_GLOWCAP = {"color": "#8cf0d4", "metallic": 0.00, "roughness": 0.26, "library": "ground.mushroom.glow", "emissive": "#62e8c4", "emissive_energy": 2.4}

MAT_GLZ_BRASS = {"color": "#cfa042", "metallic": 0.94, "roughness": 0.22, "library": "metal.brass.burnished"}
MAT_GLZ_GILT = {"color": "#e8ba44", "metallic": 0.96, "roughness": 0.18, "library": "metal.gold"}
MAT_GLZ_COPPER = {"color": "#b8643c", "metallic": 0.92, "roughness": 0.25, "library": "metal.copper.mantra"}
MAT_GLZ_MOONGLASS = {"color": "#cde2e6", "metallic": 0.06, "roughness": 0.12, "library": "glass.moonglass.leaded", "emissive": "#e8c488", "emissive_energy": 0.72}
MAT_GLZ_OPAL = {"color": "#9ae2dc", "metallic": 0.12, "roughness": 0.10, "library": "stone.ammolite.opalshell", "emissive": "#58c8d8", "emissive_energy": 0.45}
MAT_GLZ_BLACK_OPAL = {"color": "#1c4254", "metallic": 0.18, "roughness": 0.09, "library": "inlay.opal", "emissive": "#2898a8", "emissive_energy": 0.55}
MAT_GLZ_ORDER_ENAMEL = {"color": "#1e4b84", "metallic": 0.15, "roughness": 0.18, "library": "metal.enamel.scoured", "painter": _paint_band_glazier_lamp_register()}
MAT_GLZ_CELADON = {"color": "#92b8a8", "metallic": 0.00, "roughness": 0.16, "library": "ceramic.celadon.crackle"}
MAT_GLZ_BIRCH = {"color": "#bfa27a", "metallic": 0.00, "roughness": 0.48, "library": "wood.beam"}
MAT_GLZ_WAXCLOTH = {"color": "#383a3e", "metallic": 0.00, "roughness": 0.54, "library": "cloth.canvas.oiled"}
MAT_GLZ_CHOLET_ROSE = {"color": "#bc3e5a", "metallic": 0.00, "roughness": 0.36, "library": "plaster.white_stucco_02", "pattern": "glazier/cholet-front", "pat_mix": 0.65}


# ==============================================================================
# BUILDERS: 13 PORTED GIANT/CELTIC ARMS + 8 TALOVOLCI + 8 VRIVOLCI + 4 GIANT EDIBLES
# ==============================================================================

def build_giant_props() -> List[Dict[str, Any]]:
    props: List[Dict[str, Any]] = []

    # 1. msh_talovolci_celtic_arrow (nock at (0,0,0), shaft + head along +Z to +0.78 m per kchar_figure.gd!)
    m = gnat.NativePropMesh()
    _add_lathe_z(m, [(0.0, 0.003), (0.015, 0.0048), (0.705, 0.0046), (0.720, 0.0062)], n_seg=12, mat_slot=0)
    # Bronze nock collar & 3 woad-blue fletching vanes near z=0.025..0.145
    _add_lathe_z(m, [(0.0, 0.0054), (0.018, 0.0054)], n_seg=12, mat_slot=1)
    for vi in range(3):
        ang = vi * TAU / 3.0
        ca, sa = math.cos(ang), math.sin(ang)
        vane_pts = [(ca * 0.004, sa * 0.004, 0.025), (ca * 0.016, sa * 0.016, 0.065), (ca * 0.014, sa * 0.014, 0.135), (ca * 0.004, sa * 0.004, 0.150)]
        _add_swept_tube(m, vane_pts, [(0.0015, 0.004), (0.0015, 0.007), (0.0015, 0.006), (0.001, 0.002)], mat_slot=3, n_seg=6)
    # Barbed leaf-shaped iron/bronze Celtic broadhead (z = 0.70..0.78)
    m.add_box((0.0, 0.0, 0.735), (0.015, 0.0028, 0.028), mat_slot=2, bevel=0.001)
    _add_lathe_z(m, [(0.705, 0.0068), (0.742, 0.0095), (0.780, 0.0012)], n_seg=8, mat_slot=2, scale_xy=(1.45, 0.35))
    props.append(_export_prop_glb(
        "msh_talovolci_celtic_arrow", m,
        [MAT_TLV_OAK, MAT_TLV_BRONZE, MAT_TLV_STEEL, {"color": "#2e5b98", "metallic": 0.0, "roughness": 0.68, "library": "cloth.wool.fulled"}],
        {
            "label": "Talovolci Celtic Arrow", "hand": "R", "kind": "arrow", "grip": "fist",
            "for_weapon": "msh_talovolci_celtic_bow_arrow", "length": 0.78,
            "people": "talovolci", "culture_label": "Talovolci (Free Clans)", "subset": "Talovolci Arms",
        },
    ))

    # 2. msh_talovolci_gaesum (heavy Gaulish iron-shanked throwing javelin, blade [0.772, 1.268])
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.36, 0.006), (-0.34, 0.019), (-0.30, 0.015), (0.75, 0.016), (0.775, 0.021)], n_seg=16, mat_slot=0)
    _add_lathe_y(m, [(-0.07, 0.0175), (0.08, 0.0175)], n_seg=16, mat_slot=3)
    _add_lathe_y(m, [(0.76, 0.022), (0.79, 0.016), (1.06, 0.0095)], n_seg=14, mat_slot=2)
    _add_lathe_y(m, [(0.755, 0.023), (0.775, 0.023)], n_seg=16, mat_slot=1)
    _add_forged_blade_y(m, [(1.04, 0.0, 0.010, 0.006), (1.08, 0.0, 0.030, 0.007), (1.17, 0.0, 0.022, 0.0055), (1.268, 0.0, 0.002, 0.0015)], mat_slot=2)
    props.append(_export_prop_glb(
        "msh_talovolci_gaesum", m,
        [MAT_TLV_OAK, MAT_TLV_BRONZE, MAT_TLV_STEEL, MAT_TLV_LUNGSKIN],
        {
            "label": "Talovolci Gaesum", "hand": "R", "kind": "spear", "grip": "fist",
            "support": [0.0, 0.25, 0.0, 0.0, 0.657, 0.0], "blade": [0.772, 1.268],
            "people": "talovolci", "culture_label": "Talovolci (Free Clans)", "subset": "Talovolci Arms",
        },
    ))

    # 3. msh_talovolci_gallic_spear (broad-leaf La Tène war spear, blade [0.802, 1.268])
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.42, 0.005), (-0.36, 0.020), (-0.32, 0.016), (0.79, 0.017), (0.82, 0.022)], n_seg=16, mat_slot=0)
    _add_lathe_y(m, [(-0.42, 0.005), (-0.35, 0.021), (-0.32, 0.017)], n_seg=16, mat_slot=1)
    _add_lathe_y(m, [(0.78, 0.023), (0.83, 0.019), (0.87, 0.014)], n_seg=16, mat_slot=1)
    _add_forged_blade_y(m, [(0.802, 0.0, 0.014, 0.008), (0.88, 0.0, 0.044, 0.009), (1.04, 0.0, 0.036, 0.007), (1.18, 0.0, 0.020, 0.0045), (1.268, 0.0, 0.002, 0.0015)], mat_slot=2)
    props.append(_export_prop_glb(
        "msh_talovolci_gallic_spear", m,
        [MAT_TLV_OAK, MAT_TLV_BRONZE, MAT_TLV_STEEL],
        {
            "label": "Talovolci Gallic Spear", "hand": "R", "kind": "spear", "grip": "fist",
            "support": [0.0, 0.25, 0.0, 0.0, 0.682, 0.0], "blade": [0.802, 1.268],
            "people": "talovolci", "culture_label": "Talovolci (Free Clans)", "subset": "Talovolci Arms",
        },
    ))

    # 4. msh_talovolci_hexagonal_shield (`L`, `low_turn: 90`)
    m = gnat.NativePropMesh()
    _add_shield_body_xy(m, "hex", hw=0.31, hh=0.56, camber_z=0.042, thick=0.014, mat_front=0, mat_rim=1, mat_boss=2, mat_back=3)
    _apply_shield_left_hand_basis(m)
    props.append(_export_prop_glb(
        "msh_talovolci_hexagonal_shield", m,
        [
            {"color": "#2c4c7e", "metallic": 0.0, "roughness": 0.56, "library": "wood.beam", "painter": _paint_band_sunwise_spiral_shield((44, 76, 126), (216, 184, 56), (168, 58, 42))},
            MAT_TLV_LUNGSKIN, MAT_TLV_BRONZE, MAT_TLV_OAK,
        ],
        {
            "label": "Talovolci Hexagonal Shield", "hand": "L", "kind": "shield", "grip": "fist", "low_turn": 90,
            "people": "talovolci", "culture_label": "Talovolci (Free Clans)", "subset": "Talovolci Arms",
        },
    ))

    # 5. msh_talovolci_la_tene_dagger (`R`, anthropoid bronze hilt + coral stud, blade [0.05, 0.425])
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.085, 0.018), (-0.055, 0.013), (0.0, 0.016), (0.042, 0.013), (0.052, 0.022)], n_seg=18, mat_slot=1)
    for sx in (-0.024, 0.024):
        _add_swept_tube(m, [(0.0, -0.078, 0.0), (sx, -0.108, 0.0)], [(0.010, 0.010), (0.012, 0.012)], mat_slot=1, n_seg=10)
        _add_swept_tube(m, [(0.0, 0.048, 0.0), (sx * 1.25, 0.062, 0.0)], [(0.011, 0.008), (0.009, 0.007)], mat_slot=1, n_seg=10)
    m.add_box((0.0, 0.052, 0.0), (0.010, 0.010, 0.015), mat_slot=2)
    _add_forged_blade_y(m, [(0.050, 0.0, 0.024, 0.006), (0.15, 0.0, 0.019, 0.0055), (0.28, 0.0, 0.022, 0.005), (0.425, 0.0, 0.002, 0.0012)], mat_slot=0)
    props.append(_export_prop_glb(
        "msh_talovolci_la_tene_dagger", m,
        [MAT_TLV_STEEL, MAT_TLV_BRONZE, MAT_TLV_CORAL],
        {
            "label": "Talovolci La Tene Dagger", "hand": "R", "kind": "dagger", "grip": "fist",
            "blade": [0.05, 0.425],
            "people": "talovolci", "culture_label": "Talovolci (Free Clans)", "subset": "Talovolci Arms",
        },
    ))

    # 6. msh_talovolci_la_tene_long_sword (`R`, campanulate guard, blade [0.059, 0.92])
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.155, 0.006), (-0.135, 0.024), (-0.105, 0.014), (-0.04, 0.018), (0.02, 0.015), (0.052, 0.022)], n_seg=20, mat_slot=0)
    for yd in (-0.125, -0.045, 0.045):
        _add_lathe_y(m, [(yd - 0.007, 0.018), (yd, 0.023), (yd + 0.007, 0.018)], n_seg=20, mat_slot=1)
    # Campanulate bell-arch bronze guard at y = 0.059
    guard_pts = [(0.0, 0.044, -0.058), (0.0, 0.058, -0.032), (0.0, 0.068, 0.0), (0.0, 0.058, 0.032), (0.0, 0.044, 0.058)]
    _add_swept_tube(m, guard_pts, [(0.010, 0.008), (0.013, 0.010), (0.016, 0.012), (0.013, 0.010), (0.010, 0.008)], mat_slot=1, n_seg=12)
    m.add_box((0.0, 0.062, 0.0), (0.014, 0.010, 0.012), mat_slot=3)
    _add_forged_blade_y(m, [(0.059, 0.0, 0.028, 0.0065), (0.45, 0.0, 0.026, 0.006), (0.82, 0.0, 0.023, 0.005), (0.920, 0.0, 0.003, 0.0015)], mat_slot=2)
    props.append(_export_prop_glb(
        "msh_talovolci_la_tene_long_sword", m,
        [MAT_TLV_OAK, MAT_TLV_BRONZE, MAT_TLV_STEEL, MAT_TLV_CORAL],
        {
            "label": "Talovolci La Tene Long Sword", "hand": "R", "kind": "sword", "grip": "fist",
            "support": [0.0, -0.1, 0.0, 0.0, -0.1, 0.0], "blade": [0.059, 0.92],
            "people": "talovolci", "culture_label": "Talovolci (Free Clans)", "subset": "Talovolci Arms",
        },
    ))

    # 7. msh_talovolci_long_oval_shield (`L`, `low_turn: 90`)
    m = gnat.NativePropMesh()
    _add_shield_body_xy(m, "oval", hw=0.30, hh=0.60, camber_z=0.044, thick=0.014, mat_front=0, mat_rim=1, mat_boss=2, mat_back=3)
    _apply_shield_left_hand_basis(m)
    props.append(_export_prop_glb(
        "msh_talovolci_long_oval_shield", m,
        [
            {"color": "#9e2a22", "metallic": 0.0, "roughness": 0.58, "library": "wood.beam", "painter": _paint_band_sunwise_spiral_shield((158, 42, 34), (216, 184, 56), (44, 76, 126))},
            MAT_TLV_BRONZE, MAT_TLV_BRONZE, MAT_TLV_OAK,
        ],
        {
            "label": "Talovolci Long Oval Shield", "hand": "L", "kind": "shield", "grip": "fist", "low_turn": 90,
            "people": "talovolci", "culture_label": "Talovolci (Free Clans)", "subset": "Talovolci Arms",
        },
    ))

    # 8. msh_talovolci_oblong_shield (`L`, `low_turn: 90`)
    m = gnat.NativePropMesh()
    _add_shield_body_xy(m, "oblong", hw=0.30, hh=0.55, camber_z=0.040, thick=0.014, mat_front=0, mat_rim=1, mat_boss=2, mat_back=3)
    _apply_shield_left_hand_basis(m)
    props.append(_export_prop_glb(
        "msh_talovolci_oblong_shield", m,
        [MAT_TLV_TARTAN, MAT_TLV_IRON, MAT_TLV_BRONZE, MAT_TLV_OAK],
        {
            "label": "Talovolci Oblong Shield", "hand": "L", "kind": "shield", "grip": "fist", "low_turn": 90,
            "people": "talovolci", "culture_label": "Talovolci (Free Clans)", "subset": "Talovolci Arms",
        },
    ))

    # 9. msh_talovolci_rectangular_shield (`L`, `low_turn: 90`)
    m = gnat.NativePropMesh()
    _add_shield_body_xy(m, "rect", hw=0.29, hh=0.54, camber_z=0.046, thick=0.014, mat_front=0, mat_rim=1, mat_boss=2, mat_back=3)
    _apply_shield_left_hand_basis(m)
    props.append(_export_prop_glb(
        "msh_talovolci_rectangular_shield", m,
        [
            {"color": "#6e1d2a", "metallic": 0.0, "roughness": 0.52, "library": "wood.beam", "painter": _paint_band_sunwise_spiral_shield((110, 29, 42), (229, 179, 58), (44, 76, 126))},
            MAT_TLV_BRONZE, MAT_TLV_GOLD, MAT_TLV_OAK,
        ],
        {
            "label": "Talovolci Rectangular Shield", "hand": "L", "kind": "shield", "grip": "fist", "low_turn": 90,
            "people": "talovolci", "culture_label": "Talovolci (Free Clans)", "subset": "Talovolci Arms",
        },
    ))

    # 10. msh_talovolci_round_shield (`L`, `low_turn: 90`)
    m = gnat.NativePropMesh()
    _add_shield_body_xy(m, "oval", hw=0.36, hh=0.36, camber_z=0.038, thick=0.014, mat_front=0, mat_rim=1, mat_boss=2, mat_back=3)
    _apply_shield_left_hand_basis(m)
    props.append(_export_prop_glb(
        "msh_talovolci_round_shield", m,
        [
            {"color": "#d8b838", "metallic": 0.0, "roughness": 0.56, "library": "wood.beam", "painter": _paint_band_sunwise_spiral_shield((216, 184, 56), (44, 76, 126), (158, 42, 34))},
            MAT_TLV_BRONZE, MAT_TLV_BRONZE, MAT_TLV_OAK,
        ],
        {
            "label": "Talovolci Round Shield", "hand": "L", "kind": "shield", "grip": "fist", "low_turn": 90,
            "people": "talovolci", "culture_label": "Talovolci (Free Clans)", "subset": "Talovolci Arms",
        },
    ))

    # 11. msh_dalab_falx (`R`, forward-curving Dacian/Dalabite falx, concave belly toward +Z, blade [0.058, 0.902])
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.22, 0.008), (-0.19, 0.024), (-0.16, 0.016), (0.03, 0.017), (0.058, 0.022)], n_seg=18, mat_slot=0)
    _add_lathe_y(m, [(-0.14, 0.018), (0.02, 0.018)], n_seg=16, mat_slot=2)
    m.add_box((0.0, 0.054, 0.008), (0.014, 0.012, 0.036), mat_slot=1)
    _add_forged_blade_y(
        m,
        [
            (0.058, 0.00, 0.022, 0.006),
            (0.320, 0.01, 0.024, 0.006),
            (0.580, 0.04, 0.028, 0.0055),
            (0.760, 0.09, 0.026, 0.005),
            (0.860, 0.15, 0.018, 0.004),
            (0.902, 0.20, 0.003, 0.0015),
        ],
        mat_slot=1,
    )
    props.append(_export_prop_glb(
        "msh_dalab_falx", m,
        [MAT_TLV_OAK, MAT_VRV_STEEL, MAT_TLV_LUNGSKIN],
        {
            "label": "Dalab Falx", "hand": "R", "kind": "scimitar", "grip": "fist",
            "support": [0.0, -0.1, 0.0, 0.0, -0.1, 0.0], "blade": [0.058, 0.902],
            "sheath": "msh_dalab_sica_sheath",
            "people": "dalabites", "culture_label": "Dalabites", "subset": "Dalab Arms",
        },
    ))

    # 12. msh_dalab_rhomphaia (`R`, pole-hafted forward-curved rhomphaia, blade [0.682, 1.267])
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.35, 0.006), (-0.32, 0.021), (-0.28, 0.017), (0.65, 0.018), (0.682, 0.024)], n_seg=16, mat_slot=0)
    _add_lathe_y(m, [(0.66, 0.025), (0.71, 0.022)], n_seg=16, mat_slot=2)
    _add_forged_blade_y(
        m,
        [
            (0.682, 0.00, 0.024, 0.007),
            (0.880, 0.015, 0.027, 0.0065),
            (1.060, 0.055, 0.028, 0.006),
            (1.190, 0.110, 0.020, 0.0045),
            (1.267, 0.165, 0.003, 0.0015),
        ],
        mat_slot=1,
    )
    props.append(_export_prop_glb(
        "msh_dalab_rhomphaia", m,
        [MAT_TLV_OAK, MAT_VRV_STEEL, MAT_VRV_IRON],
        {
            "label": "Dalab Rhomphaia", "hand": "R", "kind": "spear", "grip": "fist",
            "support": [0.0, 0.25, 0.0, 0.0, 0.58, 0.0], "blade": [0.682, 1.267],
            "people": "dalabites", "culture_label": "Dalabites", "subset": "Dalab Arms",
        },
    ))

    # 13. msh_dalab_rhomphaia_breaker (`R`, heavy shield-splitter rhomphaia, blade [0.09, 1.02])
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.26, 0.008), (-0.23, 0.026), (-0.19, 0.018), (0.06, 0.019), (0.09, 0.026)], n_seg=18, mat_slot=0)
    _add_ring_xz(m, (0.0, -0.25, 0.0), 0.024, 0.006, mat_slot=2, tilt_x=math.pi * 0.5)
    m.add_box((0.0, 0.088, 0.006), (0.016, 0.016, 0.048), mat_slot=2)
    _add_forged_blade_y(
        m,
        [
            (0.090, 0.00, 0.028, 0.008),
            (0.440, 0.012, 0.032, 0.0075),
            (0.740, 0.055, 0.036, 0.007),
            (0.920, 0.125, 0.028, 0.0055),
            (1.020, 0.195, 0.004, 0.002),
        ],
        mat_slot=1,
    )
    props.append(_export_prop_glb(
        "msh_dalab_rhomphaia_breaker", m,
        [MAT_TLV_OAK, MAT_VRV_STEEL, MAT_VRV_IRON],
        {
            "label": "Dalabite Forward-Curved Iron Rhomphaia Breaker", "hand": "R", "kind": "sword", "grip": "fist",
            "support": [0.0, -0.18, 0.0, 0.0, -0.18, 0.0], "blade": [0.09, 1.02],
            "people": "dalabites", "culture_label": "Dalabites", "subset": "Dalab Arms",
        },
    ))

    # --- 8 NET-NEW TALOVOLCI PROPS (1.35-1.42x Giant proportions, strictly sunwise +1 spirals) ---

    # 14. tlv_carnyx_boar_warhorn (`R`, tall S-curved beaten tin-bronze Celtic carnyx w/ open-jawed boar bell)
    m = gnat.NativePropMesh()
    carnyx_spine = [
        (0.0, -0.32, 0.14), (0.0, -0.26, 0.04), (0.0, -0.14, 0.0), (0.0, 0.0, 0.0),
        (0.0, 0.42, 0.0), (0.0, 0.82, -0.02), (0.0, 0.98, 0.04), (0.0, 1.04, 0.16),
    ]
    carnyx_rad = [
        (0.014, 0.014), (0.016, 0.016), (0.019, 0.019), (0.022, 0.022),
        (0.028, 0.028), (0.042, 0.042), (0.068, 0.056), (0.082, 0.064),
    ]
    _add_swept_tube(m, carnyx_spine, carnyx_rad, mat_slot=0, n_seg=20, flute_amp=0.04, flute_freq=8)
    for yb in (-0.08, 0.12, 0.45, 0.76):
        _add_lathe_y(m, [(yb - 0.012, 0.032), (yb, 0.037), (yb + 0.012, 0.032)], n_seg=20, mat_slot=1)
    # Sculpted open-jawed boar head bell + dorsal crest fin + sunwise spiral cheek-plates
    m.add_box((0.0, 1.09, 0.19), (0.054, 0.032, 0.095), mat_slot=0)
    m.add_box((0.0, 0.99, 0.18), (0.046, 0.022, 0.085), mat_slot=0)
    m.add_box((0.0, 1.04, 0.17), (0.018, 0.008, 0.075), mat_slot=2)  # copper vibrating acoustic tongue
    m.add_box((0.0, 1.15, 0.06), (0.008, 0.065, 0.13), mat_slot=1)  # pierced boar-bristle dorsal crest
    for sx in (-0.058, 0.058):
        _add_sunwise_spiral_3d(m, sx, 1.05, 0.12, 0.042, 1.6, 0.005, 1, "yz")
        _add_lathe_z(m, [(0.16, 0.012), (0.20, 0.012)], n_seg=12, mat_slot=3, offset=(sx, 1.10, 0.0))  # coral eyes
    props.append(_export_prop_glb(
        "tlv_carnyx_boar_warhorn", m,
        [MAT_TLV_BRONZE, MAT_TLV_GOLD, MAT_TLV_COPPER, MAT_TLV_CORAL],
        {
            "label": "Spirladunon Beaten Tin-Bronze Boar-Crested Carnyx Warhorn",
            "hand": "R", "kind": "tool", "grip": "fist",
            "support": [0.0, 0.22, 0.0, 0.0, 0.52, 0.0],
            "people": "talovolci", "culture_label": "Talovolci · Cloud Giants", "subset": "Talovolci Arms & Ritual",
        },
    ))

    # 15. tlv_scinropos_lungskin_coil (`L`, `hang: [0, 0, 1]`, Clivobredos braided Scinropos lung-skin climbing coil)
    m = gnat.NativePropMesh()
    _add_ring_xz(m, (0.0, 0.0, 0.024), 0.036, 0.008, mat_slot=2, tilt_x=math.pi * 0.5)
    for ci, rz in enumerate((0.115, 0.132, 0.148)):
        _add_ring_xz(m, (0.0, (ci - 1) * 0.018, 0.185), rz, 0.016, mat_slot=0, n_u=28, n_v=10, tilt_x=math.pi * 0.5)
    # Lung-rib binding wraps & twin bronze cliff-piton carabiners
    m.add_box((0.0, 0.0, 0.052), (0.026, 0.034, 0.032), mat_slot=1)
    m.add_box((0.0, 0.0, 0.318), (0.026, 0.034, 0.024), mat_slot=1)
    for sx in (-0.11, 0.11):
        _add_ring_xz(m, (sx, 0.0, 0.22), 0.028, 0.006, mat_slot=2, tilt_z=0.35)
    props.append(_export_prop_glb(
        "tlv_scinropos_lungskin_coil", m,
        [MAT_TLV_LUNGSKIN, MAT_TLV_LUNGRIB, MAT_TLV_BRONZE],
        {
            "label": "Clivobredos Braided Scinropos Cliff-Lung Rope Coil & Bronze Pitons",
            "hand": "L", "kind": "tool", "grip": "fist",
            "hang": [0, 0, 1], "hang_clear": [0.14, 0.14, 0.36],
            "people": "talovolci", "culture_label": "Talovolci · Cloud Giants", "subset": "Clivobredos Cliff Gear",
        },
    ))

    # 16. tlv_druid_aura_quartz_sickle (`R`, golden-bronze ritual sickle w/ Godstep aura-quartz prism)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.13, 0.008), (-0.10, 0.022), (-0.06, 0.015), (0.04, 0.016), (0.068, 0.024)], n_seg=18, mat_slot=0)
    _add_sunwise_spiral_3d(m, 0.0, -0.135, 0.0, 0.030, 1.7, 0.006, 1, "xy")
    # Faceted hexagonal Godstep aura-quartz crystal cabochon set in bolster
    _add_lathe_y(m, [(0.048, 0.018), (0.072, 0.024), (0.096, 0.004)], n_seg=6, mat_slot=2, offset=(0.0, 0.0, 0.014))
    _add_forged_blade_y(
        m,
        [
            (0.065, 0.00, 0.020, 0.0055),
            (0.180, -0.02, 0.024, 0.005),
            (0.310, 0.01, 0.026, 0.0045),
            (0.410, 0.08, 0.020, 0.0038),
            (0.475, 0.16, 0.003, 0.0015),
        ],
        mat_slot=1,
    )
    props.append(_export_prop_glb(
        "tlv_druid_aura_quartz_sickle", m,
        [MAT_TLV_OAK, MAT_TLV_GOLD, MAT_TLV_QUARTZ],
        {
            "label": "Learned-Order Golden-Bronze & Godstep Aura-Quartz Ritual Sickle",
            "hand": "R", "kind": "dagger", "grip": "fist", "blade": [0.06, 0.48],
            "people": "talovolci", "culture_label": "Talovolci · Cloud Giants", "subset": "Talovolci Arms & Ritual",
        },
    ))

    # 17. tlv_peles_amber_torc_casket (`L`, `grip: "flat"`, `upright: [0, 1, 0]`, Pele's amber pilgrim torc casket)
    m = gnat.NativePropMesh()
    m.add_box((0.0, 0.042, 0.0), (0.135, 0.040, 0.095), mat_slot=0)
    for sx in (-0.132, 0.132):
        for sz in (-0.092, 0.092):
            m.add_box((sx, 0.042, sz), (0.010, 0.042, 0.010), mat_slot=1)
    # Velvet-lined interior cushion + twisted royal gold torc w/ glowing Pele's amber buffer terminals
    m.add_box((0.0, 0.082, 0.0), (0.122, 0.012, 0.082), mat_slot=3)
    _add_ring_xz(m, (0.0, 0.098, -0.005), 0.068, 0.011, mat_slot=2, n_u=24, n_v=8, arc_frac=0.82)
    for sx in (-0.032, 0.032):
        _add_lathe_y(m, [(-0.014, 0.005), (0.0, 0.018), (0.014, 0.005)], n_seg=14, mat_slot=4, offset=(sx, 0.102, 0.052))
    # Open hinged oak lid tilted at back (-Z) with sunwise triskele clasp
    m.add_box((0.0, 0.145, -0.096), (0.135, 0.068, 0.010), mat_slot=0)
    _add_sunwise_spiral_3d(m, 0.0, 0.145, -0.084, 0.042, 1.8, 0.005, 1, "xy")
    props.append(_export_prop_glb(
        "tlv_peles_amber_torc_casket", m,
        [MAT_TLV_OAK, MAT_TLV_BRONZE, MAT_TLV_GOLD, MAT_TLV_TARTAN, MAT_TLV_AMBER],
        {
            "label": "Pilgrim Cloud-Oak Reliquary Casket w/ Golden Torc & Pele's Amber Terminals",
            "hand": "L", "kind": "tool", "grip": "flat", "upright": [0, 1, 0],
            "people": "talovolci", "culture_label": "Talovolci · Cloud Giants", "subset": "Talovolci Arms & Ritual",
        },
    ))

    # 18. tlv_ogham_spiral_tally_stave (`R`, 1.48 m square-arris oak Ogham stave w/ bronze sunwise spiral caps)
    m = gnat.NativePropMesh()
    m.add_box((0.0, 0.42, 0.0), (0.022, 0.88, 0.022), mat_slot=0, bevel=0.004)
    # Sculpted 1-5 stroke Ogham notch clusters cut across the four arrises (0% English)
    for gi, yg in enumerate(np.linspace(-0.24, 1.16, 11)):
        strokes = (gi % 5) + 1
        arris_x = 0.021 if (gi % 2 == 0) else -0.021
        arris_z = 0.021 if ((gi // 2) % 2 == 0) else -0.021
        for si_n in range(strokes):
            yn = float(yg) + (si_n - 0.5 * (strokes - 1)) * 0.016
            m.add_box((arris_x, yn, arris_z), (0.008, 0.0032, 0.008), mat_slot=1, bevel=0.0008)
    # Opening (bottom) & closing (top) sunwise (+1) cast bronze spiral finials
    _add_lathe_y(m, [(-0.48, 0.006), (-0.45, 0.028), (-0.40, 0.026)], n_seg=16, mat_slot=1)
    _add_lathe_y(m, [(1.28, 0.028), (1.34, 0.032), (1.36, 0.014)], n_seg=16, mat_slot=1)
    _add_sunwise_spiral_3d(m, 0.0, 1.43, 0.0, 0.068, 2.2, 0.008, 2, "xy")
    props.append(_export_prop_glb(
        "tlv_ogham_spiral_tally_stave", m,
        [MAT_TLV_OAK, MAT_TLV_BRONZE, MAT_TLV_GOLD],
        {
            "label": "Talovolci Four-Arris Ogham Law-Speaker & Herd-Tally Spiral Stave",
            "hand": "R", "kind": "spear", "grip": "fist",
            "support": [0.0, 0.24, 0.0, 0.0, 0.62, 0.0], "blade": [1.10, 1.48],
            "people": "talovolci", "culture_label": "Talovolci · Cloud Giants", "subset": "Talovolci Arms & Ritual",
        },
    ))

    # 19. tlv_godstep_copper_ingot_tongs (`R`, Giant forged iron tongs gripping hot Godstep volcanic copper ingot)
    m = gnat.NativePropMesh()
    for sx in (-0.018, 0.018):
        _add_swept_tube(
            m,
            [(sx * 1.4, -0.18, 0.0), (sx, 0.0, 0.0), (0.0, 0.24, 0.0), (-sx * 1.8, 0.42, 0.0), (-sx * 1.5, 0.56, 0.0)],
            [(0.010, 0.010), (0.012, 0.012), (0.014, 0.014), (0.011, 0.008), (0.010, 0.008)],
            mat_slot=0, n_seg=10,
        )
    _add_lathe_z(m, [(-0.022, 0.018), (0.022, 0.018)], n_seg=14, mat_slot=2, offset=(0.0, 0.24, 0.0))
    # Oxhide-eared Godstep volcanic copper ingot clamped in jaws (y = 0.50..0.68)
    m.add_box((0.0, 0.59, 0.0), (0.048, 0.085, 0.024), mat_slot=1)
    for sx in (-0.052, 0.052):
        for sy in (0.515, 0.665):
            m.add_box((sx, sy, 0.0), (0.018, 0.018, 0.022), mat_slot=1)
    props.append(_export_prop_glb(
        "tlv_godstep_copper_ingot_tongs", m,
        [
            MAT_TLV_IRON,
            {"color": "#d4642e", "metallic": 0.88, "roughness": 0.26, "library": "metal.copper.mantra", "emissive": "#e85c18", "emissive_energy": 0.65},
            MAT_TLV_BRONZE,
        ],
        {
            "label": "Godstep Smelter's Iron Crucible Tongs & Glowing Volcanic Copper Ingot",
            "hand": "R", "kind": "tool", "grip": "fist", "blade": [0.12, 0.68],
            "people": "talovolci", "culture_label": "Talovolci · Cloud Giants", "subset": "Godstep Metallurgy",
        },
    ))

    # 20. tlv_daridel_legion_phalera_baton (`R`, returning Izani Legion comandaros phalera baton)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.14, 0.006), (-0.12, 0.024), (-0.09, 0.017), (0.48, 0.018), (0.52, 0.026)], n_seg=18, mat_slot=0)
    _add_lathe_y(m, [(-0.07, 0.019), (0.08, 0.019)], n_seg=18, mat_slot=3)
    for yi, yp in enumerate((0.18, 0.30, 0.42)):
        _add_lathe_z(m, [(-0.014, 0.036), (0.014, 0.036)], n_seg=20, mat_slot=(1 if yi % 2 == 0 else 2), offset=(0.0, yp, 0.012))
        _add_sunwise_spiral_3d(m, 0.0, yp, 0.028, 0.024, 1.5, 0.0035, 2, "xy")
    # Crown torc & boar crest finial
    _add_ring_xz(m, (0.0, 0.565, 0.0), 0.038, 0.008, mat_slot=2, tilt_x=math.pi * 0.5, arc_frac=0.84)
    m.add_box((0.0, 0.575, 0.0), (0.012, 0.024, 0.036), mat_slot=1)
    props.append(_export_prop_glb(
        "tlv_daridel_legion_phalera_baton", m,
        [MAT_TLV_OAK, {"color": "#cfd6de", "metallic": 0.95, "roughness": 0.20, "library": "metal.steel.brushed"}, MAT_TLV_GOLD, {"color": "#6e1d2a", "metallic": 0.0, "roughness": 0.52, "library": "leather.polished"}],
        {
            "label": "Daridel Returning Izani Legion Comandaros Silver-Phalera Baton",
            "hand": "R", "kind": "mace", "grip": "fist", "blade": [0.10, 0.62],
            "people": "talovolci", "culture_label": "Talovolci · Cloud Giants", "subset": "Daridel Legion Officers",
        },
    ))

    # 21. tlv_spirladunon_felling_broadaxe (`R`, 1.40x Cloud-Giant shipwright & forest broadaxe)
    m = gnat.NativePropMesh()
    axe_haft = [(0.0, -0.34, -0.02), (0.0, -0.14, -0.008), (0.0, 0.0, 0.0), (0.0, 0.42, 0.012), (0.0, 0.78, -0.006), (0.0, 0.94, 0.0)]
    _add_swept_tube(m, axe_haft, [(0.026, 0.020), (0.021, 0.017), (0.022, 0.018), (0.023, 0.018), (0.026, 0.020), (0.022, 0.018)], mat_slot=0, n_seg=16)
    _add_lathe_y(m, [(-0.08, 0.024), (0.10, 0.024)], n_seg=16, mat_slot=3)
    # Heavy socket + bearded bloomery-steel broadaxe bit facing +Z (y = 0.56..0.92)
    m.add_box((0.0, 0.78, 0.0), (0.028, 0.085, 0.038), mat_slot=1)
    _add_forged_blade_y(
        m,
        [
            (0.56, 0.14, 0.048, 0.005),
            (0.66, 0.11, 0.082, 0.009),
            (0.78, 0.10, 0.096, 0.012),
            (0.88, 0.11, 0.084, 0.008),
            (0.93, 0.13, 0.040, 0.004),
        ],
        mat_slot=1,
    )
    _add_sunwise_spiral_3d(m, 0.014, 0.77, 0.085, 0.038, 1.6, 0.004, 2, "yz")
    _add_sunwise_spiral_3d(m, -0.014, 0.77, 0.085, 0.038, 1.6, 0.004, 2, "yz")
    props.append(_export_prop_glb(
        "tlv_spirladunon_felling_broadaxe", m,
        [MAT_TLV_OAK, MAT_TLV_STEEL, MAT_TLV_BRONZE, MAT_TLV_LUNGSKIN],
        {
            "label": "Spirladunon Cloud-Giant Shipwright & Forest-Felling Broadaxe",
            "hand": "R", "kind": "axe", "grip": "fist",
            "support": [0.0, -0.22, 0.0, 0.0, 0.34, 0.0], "blade": [0.54, 0.96],
            "people": "talovolci", "culture_label": "Talovolci · Cloud Giants", "subset": "Talovolci Arms & Craft",
        },
    ))

    # --- 8 NET-NEW VRIVOLCI PROPS (1.5-1.8x Giant / 4-arm proportions, struck-fetter motifs, ZERO Dalab Solar-Eye!) ---

    # 22. vrv_rilleforge_fetter_chisel_maul (`R`, Rilleforge emancipation smith's maul w/ sundered shackle collar)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.32, 0.010), (-0.28, 0.030), (-0.24, 0.022), (0.66, 0.025), (0.86, 0.028)], n_seg=18, mat_slot=0)
    # Sundered iron shackle trophy collar bolted below head
    _add_ring_xz(m, (0.0, 0.62, 0.0), 0.048, 0.010, mat_slot=1, arc_frac=0.78)
    # Massive square striking poll (-Z) + forward hot-cut chain-splitting chisel wedge (+Z)
    m.add_box((0.0, 0.76, -0.045), (0.056, 0.062, 0.088), mat_slot=1, bevel=0.006)
    _add_forged_blade_y(m, [(0.695, 0.095, 0.068, 0.042), (0.760, 0.105, 0.078, 0.046), (0.825, 0.095, 0.068, 0.042)], mat_slot=2)
    m.add_box((0.0, 0.76, 0.165), (0.006, 0.064, 0.038), mat_slot=2, bevel=0.0015)
    props.append(_export_prop_glb(
        "vrv_rilleforge_fetter_chisel_maul", m,
        [MAT_VRV_CORKOAK, MAT_VRV_IRON, MAT_VRV_STEEL],
        {
            "label": "Rilleforge Chain-Breaker Hot-Cut Chisel Maul & Sundered Shackle Collar",
            "hand": "R", "kind": "mace", "grip": "fist",
            "support": [0.0, -0.24, 0.0, 0.0, 0.28, 0.0], "blade": [0.48, 0.88],
            "people": "free_giants", "culture_label": "Vrivolci (Free Giants)", "subset": "Rilleforge Emancipation Arms",
        },
    ))

    # 23. vrv_four_arm_hooked_billhook (`R`, 1.88 m 4-arm Giant pole-billhook w/ dynamic broken-chain Tassel_0!)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.34, 0.008), (-0.30, 0.028), (-0.25, 0.022), (0.94, 0.024), (0.98, 0.030)], n_seg=18, mat_slot=0)
    # Twin staggered grip wraps for upper & lower pairs of 4-arm Vrivolci Giant hands!
    for y0_g, y1_g in ((-0.12, 0.10), (0.28, 0.50)):
        _add_lathe_y(m, [(y0_g, 0.0255), (y1_g, 0.0255)], n_seg=18, mat_slot=3)
    # Reforged fetter socket + heavy hooked pruning/walker-tendon billhook (+Z) + dorsal spike (-Z)
    _add_forged_blade_y(
        m,
        [
            (0.94, 0.01, 0.034, 0.010),
            (1.18, 0.02, 0.048, 0.010),
            (1.38, 0.06, 0.056, 0.009),
            (1.48, 0.13, 0.044, 0.007),
            (1.54, 0.19, 0.012, 0.003),
        ],
        mat_slot=2,
    )
    m.add_box((0.0, 1.18, -0.068), (0.007, 0.024, 0.048), mat_slot=1)
    t1_bh, t2_bh = gnat.NativePropMesh(), gnat.NativePropMesh()
    _add_ring_xz(t1_bh, (0.0, 0.0, 0.055), 0.034, 0.008, mat_slot=1, tilt_x=math.pi * 0.5)
    _add_ring_xz(t2_bh, (0.0, 0.0, 0.055), 0.034, 0.008, mat_slot=1, arc_frac=0.72)
    props.append(_export_prop_glb(
        "vrv_four_arm_hooked_billhook", m,
        [MAT_VRV_CORKOAK, MAT_VRV_IRON, MAT_VRV_STEEL, MAT_TLV_LUNGSKIN],
        {
            "label": "Rilleforge Four-Arm Giant Reforged-Shackle Hooked Billhook",
            "hand": "R", "kind": "spear", "grip": "fist",
            "support": [0.0, 0.26, 0.0, 0.0, 0.68, 0.0], "blade": [0.92, 1.54],
            "people": "free_giants", "culture_label": "Vrivolci (Free Giants)", "subset": "Rilleforge Emancipation Arms",
        },
        tassel_spec=((0.0, 0.94, -0.028), 0.11, 0.11, t1_bh, t2_bh),
    ))

    # 24. vrv_struck_shackle_oath_standard (`R`, Greenstep Stepmoot broken-fetter & sunwise-spiral oath standard; ZERO Dalab Eye!)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.36, 0.008), (-0.32, 0.026), (-0.28, 0.020), (1.36, 0.021), (1.42, 0.028)], n_seg=18, mat_slot=0)
    m.add_box((0.0, 1.30, 0.0), (0.28, 0.018, 0.018), mat_slot=0)
    # Madder & weld lotus-silk banner displaying broken shackle + sunwise spirals (0% Solar-Eye, 0% English)
    m.add_box((0.0, 0.98, 0.014), (0.24, 0.30, 0.005), mat_slot=2)
    # Crowned with two parted forged-iron manacle halves struck open forever + flanking bronze sunwise spirals
    _add_ring_xz(m, (-0.068, 1.52, 0.0), 0.056, 0.012, mat_slot=1, tilt_x=math.pi * 0.5, arc_frac=0.62)
    _add_ring_xz(m, (0.068, 1.52, 0.0), 0.056, 0.012, mat_slot=1, tilt_x=math.pi * 0.5, tilt_z=math.pi, arc_frac=0.62)
    for sx in (-0.15, 0.15):
        _add_sunwise_spiral_3d(m, sx, 1.38, 0.0, 0.046, 1.7, 0.006, 3, "xy")
    props.append(_export_prop_glb(
        "vrv_struck_shackle_oath_standard", m,
        [
            MAT_VRV_CORKOAK,
            MAT_VRV_IRON,
            {"color": "#a82a22", "metallic": 0.0, "roughness": 0.56, "library": "cloth.wool.fulled", "painter": _paint_band_vrivolci_struck_fetter()},
            MAT_TLV_BRONZE,
        ],
        {
            "label": "Greenstep Stepmoot Struck-Shackle & Adopted-Spiral Constitutional Oath Standard",
            "hand": "R", "kind": "spear", "grip": "fist",
            "support": [0.0, 0.25, 0.0, 0.0, 0.66, 0.0], "blade": [1.15, 1.62],
            "people": "free_giants", "culture_label": "Vrivolci (Free Giants)", "subset": "Greenstep Civic & Oath Gear",
        },
    ))

    # 25. vrv_tallwalls_nitre_leach_scoop (`R`, perforated copper skimmer scoop brimming w/ white saltpeter crystals)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.26, 0.008), (-0.23, 0.024), (-0.18, 0.018), (0.58, 0.019), (0.64, 0.024)], n_seg=16, mat_slot=0)
    # Deep hammered copper scoop bowl + prismatic white saltpeter crystal cluster (y = 0.62..0.92)
    _add_lathe_y(m, [(0.62, 0.024), (0.68, 0.095), (0.82, 0.115), (0.88, 0.105)], n_seg=20, mat_slot=1, offset=(0.0, 0.0, 0.03), scale_xz=(1.0, 0.72))
    for cx_n, cy_n, cz_n, cr_n in ((0.0, 0.78, 0.04, 0.068), (-0.04, 0.84, 0.03, 0.042), (0.045, 0.85, 0.04, 0.044)):
        _add_lathe_y(m, [(-0.04, cr_n * 0.7), (0.02, cr_n), (0.07, 0.004)], n_seg=6, mat_slot=2, offset=(cx_n, cy_n, cz_n))
    props.append(_export_prop_glb(
        "vrv_tallwalls_nitre_leach_scoop", m,
        [MAT_VRV_CORKOAK, MAT_TLV_COPPER, MAT_VRV_NITRE],
        {
            "label": "Tallwalls West-Crater Copper Leach-Skimmer Scoop & Prismatic Saltpeter Crystals",
            "hand": "R", "kind": "tool", "grip": "fist",
            "support": [0.0, -0.18, 0.0, 0.0, 0.30, 0.0], "blade": [0.46, 0.92],
            "people": "free_giants", "culture_label": "Vrivolci (Free Giants)", "subset": "Tallwalls Nitre & Salt Works",
        },
    ))

    # 26. vrv_walker_grappling_chain_hook (`R`, 4-fluked anti-walker iron grapnel w/ Verlet trailing chain)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.14, 0.018), (-0.06, 0.020), (0.48, 0.022), (0.72, 0.016), (0.76, 0.005)], n_seg=14, mat_slot=0, flute_amp=0.14, flute_freq=4)
    _add_lathe_y(m, [(-0.07, 0.023), (0.07, 0.023)], n_seg=16, mat_slot=2)
    # 4 forged upward-curved anti-walker grapnel flukes
    for fi in range(4):
        ang = fi * TAU / 4.0 + math.pi * 0.25
        ca, sa = math.cos(ang), math.sin(ang)
        fluke_pts = [
            (0.0, 0.56, 0.0),
            (ca * 0.095, 0.48, sa * 0.095),
            (ca * 0.165, 0.54, sa * 0.165),
            (ca * 0.145, 0.66, sa * 0.145),
        ]
        _add_swept_tube(m, fluke_pts, [(0.020, 0.020), (0.018, 0.018), (0.014, 0.014), (0.004, 0.004)], mat_slot=1, n_seg=10)
    t1_gr, t2_gr = gnat.NativePropMesh(), gnat.NativePropMesh()
    _add_swept_tube(t1_gr, [(0.0, 0.0, 0.0), (0.0, 0.0, 0.14)], [(0.014, 0.010), (0.014, 0.010)], mat_slot=0, n_seg=8, flute_amp=0.22, flute_freq=2)
    _add_ring_xz(t2_gr, (0.0, 0.0, 0.06), 0.036, 0.009, mat_slot=0)
    props.append(_export_prop_glb(
        "vrv_walker_grappling_chain_hook", m,
        [MAT_VRV_IRON, MAT_VRV_STEEL, MAT_TLV_LUNGSKIN],
        {
            "label": "Rilleforge Four-Fluked Anti-Walker Grappling Hook & Reforged Fetter Chain",
            "hand": "R", "kind": "mace", "grip": "fist", "blade": [0.18, 0.76],
            "people": "free_giants", "culture_label": "Vrivolci (Free Giants)", "subset": "Rilleforge Emancipation Arms",
        },
        tassel_spec=((0.0, -0.14, 0.0), 0.14, 0.12, t1_gr, t2_gr),
    ))

    # 27. vrv_madder_weld_dye_paddle (`R`, Cloudstep fenestrated cork-oak dyeworks stirring oar)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.28, 0.008), (-0.24, 0.026), (-0.20, 0.018), (0.50, 0.019), (0.56, 0.025)], n_seg=16, mat_slot=0)
    # Broad dye-stained paddle blade (lower madder-crimson, upper weld-gold drip band) w/ side agitation ribs
    m.add_box((0.0, 0.72, 0.0), (0.075, 0.17, 0.012), mat_slot=2)
    m.add_box((0.0, 0.94, 0.0), (0.078, 0.14, 0.012), mat_slot=1)
    for sx in (-0.076, 0.076):
        m.add_box((sx, 0.82, 0.0), (0.012, 0.26, 0.016), mat_slot=0)
    props.append(_export_prop_glb(
        "vrv_madder_weld_dye_paddle", m,
        [MAT_VRV_CORKOAK, MAT_VRV_MADDER, MAT_VRV_WELD],
        {
            "label": "Cloudstep Cork-Oak Fulling & Madder-Weld Vat Dyeing Paddle",
            "hand": "R", "kind": "tool", "grip": "fist",
            "support": [0.0, -0.20, 0.0, 0.0, 0.32, 0.0], "blade": [0.48, 1.08],
            "people": "free_giants", "culture_label": "Vrivolci (Free Giants)", "subset": "Cloudstep Dye & Silk Works",
        },
    ))

    # 28. vrv_clodosriba_glow_mushroom_lantern (`L`, `hang: [0, 0, 1]`, split-fetter iron cage w/ Clodosriba glow-mushrooms)
    m = gnat.NativePropMesh()
    _add_ring_xz(m, (0.0, 0.0, 0.026), 0.038, 0.007, mat_slot=0, tilt_x=math.pi * 0.5)
    _add_lathe_z(m, [(0.050, 0.018), (0.072, 0.074), (0.086, 0.082)], n_seg=18, mat_slot=0)
    _add_lathe_z(m, [(0.265, 0.080), (0.285, 0.084), (0.308, 0.048), (0.316, 0.008)], n_seg=18, mat_slot=0)
    for ri in range(6):
        ang = ri * TAU / 6.0
        ca, sa = math.cos(ang), math.sin(ang)
        _add_swept_tube(m, [(ca * 0.076, sa * 0.076, 0.082), (ca * 0.084, sa * 0.084, 0.175), (ca * 0.076, sa * 0.076, 0.270)], [(0.006, 0.006)] * 3, mat_slot=0, n_seg=8)
    # Cluster of 3 glowing cyan-mint Clodosriba lava-tube mushrooms inside
    for mx_g, my_g, z_cap, r_cap in ((0.0, 0.0, 0.145, 0.044), (0.026, -0.018, 0.178, 0.028), (-0.024, 0.022, 0.188, 0.026)):
        _add_swept_tube(m, [(mx_g * 0.5, my_g * 0.5, 0.265), (mx_g, my_g, z_cap + 0.012)], [(0.010, 0.010), (0.008, 0.008)], mat_slot=1, n_seg=8)
        _add_lathe_z(m, [(z_cap - 0.016, 0.003), (z_cap, r_cap * 0.85), (z_cap + 0.016, r_cap)], n_seg=16, mat_slot=2, offset=(mx_g, my_g, 0.0))
    props.append(_export_prop_glb(
        "vrv_clodosriba_glow_mushroom_lantern", m,
        [MAT_VRV_IRON, MAT_VRV_CORKOAK, MAT_VRV_GLOWCAP],
        {
            "label": "Rille Lava-Tube Split-Fetter Cage Lantern w/ Bioluminescent Clodosriba Mushrooms",
            "hand": "L", "kind": "tool", "grip": "fist",
            "hang": [0, 0, 1], "hang_clear": [0.11, 0.11, 0.34],
            "people": "free_giants", "culture_label": "Vrivolci (Free Giants)", "subset": "Rilleforge & Lava-Tube Gear",
        },
    ))

    # 29. vrv_boulder_sling_lever_staff (`R`, Gatestep Giant cliff-defense fustibale boulder-sling staff)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.34, 0.010), (-0.30, 0.030), (-0.25, 0.023), (1.22, 0.026), (1.36, 0.032)], n_seg=18, mat_slot=0)
    for yb in (0.45, 0.95, 1.28):
        _add_lathe_y(m, [(yb - 0.018, 0.030), (yb + 0.018, 0.030)], n_seg=18, mat_slot=1)
    # Iron release hook + oxhide boulder-cradle cup & vesicular basalt crag-boulder (y = 1.24..1.46)
    _add_swept_tube(m, [(0.0, 1.34, 0.0), (0.0, 1.44, 0.065), (0.0, 1.40, 0.115)], [(0.014, 0.014), (0.011, 0.011), (0.006, 0.006)], mat_slot=1, n_seg=10)
    m.add_box((0.0, 1.22, 0.085), (0.068, 0.032, 0.068), mat_slot=2)
    _add_lathe_y(m, [(-0.058, 0.012), (-0.030, 0.056), (0.025, 0.060), (0.058, 0.014)], n_seg=14, mat_slot=3, offset=(0.0, 1.28, 0.088), flute_amp=0.09, flute_freq=5)
    props.append(_export_prop_glb(
        "vrv_boulder_sling_lever_staff", m,
        [MAT_VRV_CORKOAK, MAT_VRV_IRON, MAT_TLV_LUNGSKIN, MAT_VRV_BASALT],
        {
            "label": "Gatestep Free-Giant Fustibale Boulder-Sling Lever Staff",
            "hand": "R", "kind": "spear", "grip": "fist",
            "support": [0.0, 0.24, 0.0, 0.0, 0.64, 0.0], "blade": [0.95, 1.46],
            "people": "free_giants", "culture_label": "Vrivolci (Free Giants)", "subset": "Gatestep Cliff Defense",
        },
    ))

    # --- 4 GIANT PROGRESSIVE EDIBLES ---

    # 30. Bite_TalovolciCombCakeWedge
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.016, 0.056), (-0.008, 0.072), (0.0, 0.070), (0.0, 0.004)], n_seg=20, mat_slot=0)
    comb_stages = []
    for st_i, (st_nm, zc, hw_s) in enumerate([("Bite_0", 0.034, 0.026), ("Bite_1", 0.002, 0.038), ("Bite_2", -0.030, 0.048)]):
        bm = gnat.NativePropMesh()
        bm.add_box((0.0, 0.014, zc), (hw_s, 0.014, 0.016), mat_slot=1)
        bm.add_box((0.0, 0.031, zc), (hw_s * 0.82, 0.007, 0.013), mat_slot=2)
        comb_stages.append((st_nm, bm, (0.0, 0.0, 0.0), {"stage": st_i, "edible": "food"}))
    props.append(_export_prop_glb(
        "Bite_TalovolciCombCakeWedge", m,
        [
            MAT_TLV_OAK,
            {"color": "#c89652", "metallic": 0.0, "roughness": 0.70, "relief": "quilted_kazaghand"},
            {"color": "#e8a828", "metallic": 0.0, "roughness": 0.18, "relief": "salamander_scute"},
        ],
        {
            "label": "Talovolci Highland Heather-Honeycomb & Barley Cake Wedge",
            "hand": "R", "kind": "tool", "grip": "wide",
            "point": [0.020, 0.019, 0.042],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "talovolci", "culture_label": "Talovolci · Cloud Giants", "subset": "Giant Provisions",
        },
        stage_nodes=comb_stages,
        marker_nodes=[("Bite_Pos", (0.020, 0.019, 0.042), {"socket": "Bite_Pos"})],
    ))

    # 31. Sip_TalovolciHeatherBraggotHorn
    m = gnat.NativePropMesh()
    horn_pts = [(0.0, -0.14, 0.085), (0.0, -0.09, 0.032), (0.0, -0.02, 0.004), (0.0, 0.06, 0.0), (0.0, 0.135, 0.012)]
    horn_r = [(0.008, 0.008), (0.019, 0.019), (0.030, 0.030), (0.040, 0.040), (0.048, 0.048)]
    _add_swept_tube(m, horn_pts, horn_r, mat_slot=0, n_seg=22)
    _add_lathe_y(m, [(0.122, 0.047), (0.138, 0.050), (0.138, 0.043), (0.118, 0.041)], n_seg=22, mat_slot=1, offset=(0.0, 0.0, 0.012))
    _add_swept_tube(m, [(0.0, -0.15, 0.098), (0.0, -0.13, 0.075)], [(0.014, 0.014), (0.012, 0.012)], mat_slot=1, n_seg=14)
    brag_sips = []
    for si_k, (snm, sy_l, sr_l) in enumerate([("Sip_0", 0.128, 0.041), ("Sip_1", 0.104, 0.036), ("Sip_2", 0.078, 0.031)]):
        sm_w = gnat.NativePropMesh()
        _add_lathe_y(sm_w, [(-0.002, 0.002), (0.0, sr_l), (0.002, 0.002)], n_seg=18, mat_slot=2)
        brag_sips.append((snm, sm_w, (0.0, sy_l, 0.010), {"stage": si_k, "edible": "drink"}))
    props.append(_export_prop_glb(
        "Sip_TalovolciHeatherBraggotHorn", m,
        [
            {"color": "#dfd4bc", "metallic": 0.0, "roughness": 0.36, "relief": "watered_fluted"},
            MAT_TLV_BRONZE,
            {"color": "#c88422", "metallic": 0.04, "roughness": 0.09, "relief": ""},
        ],
        {
            "label": "Bronze-Rimmed Highland Aurochs Drinking Horn of Heather Braggot",
            "hand": "R", "kind": "tool", "grip": "wide",
            "upright": [0, 1, 0], "point": [0.038, 0.138, -0.020], "point_l": [0.040, -0.138, -0.041],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "people": "talovolci", "culture_label": "Talovolci · Cloud Giants", "subset": "Giant Provisions",
        },
        stage_nodes=brag_sips,
        marker_nodes=[("Sip_Pos", (0.038, 0.138, -0.020), {"socket": "Sip_Pos"})],
    ))

    # 32. Bite_VrivolciRilleRoastBoarLoaf
    m = gnat.NativePropMesh()
    m.add_box((0.0, -0.008, 0.0), (0.056, 0.010, 0.072), mat_slot=0)
    boar_stages = []
    for st_i, (st_nm, zc) in enumerate([("Bite_0", 0.042), ("Bite_1", 0.002), ("Bite_2", -0.038)]):
        bm = gnat.NativePropMesh()
        bm.add_box((0.0, 0.012, zc), (0.048, 0.014, 0.019), mat_slot=0)
        bm.add_box((0.0, 0.030, zc), (0.040, 0.012, 0.016), mat_slot=1)
        bm.add_box((0.012, 0.044, zc), (0.018, 0.006, 0.012), mat_slot=2)
        boar_stages.append((st_nm, bm, (0.0, 0.0, 0.0), {"stage": st_i, "edible": "food"}))
    props.append(_export_prop_glb(
        "Bite_VrivolciRilleRoastBoarLoaf", m,
        [
            {"color": "#b88446", "metallic": 0.0, "roughness": 0.72, "relief": "quilted_kazaghand"},
            {"color": "#7e2e24", "metallic": 0.0, "roughness": 0.34, "relief": "salamander_scute"},
            {"color": "#c8b896", "metallic": 0.0, "roughness": 0.56, "relief": "pleated_hakama"},
        ],
        {
            "label": "Vrivolci Giant Trencher Loaf w/ Rille Roast Boar & Cave Mushrooms",
            "hand": "R", "kind": "tool", "grip": "wide",
            "point": [0.034, 0.024, 0.050],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "free_giants", "culture_label": "Vrivolci (Free Giants)", "subset": "Giant Provisions",
        },
        stage_nodes=boar_stages,
        marker_nodes=[("Bite_Pos", (0.034, 0.024, 0.050), {"socket": "Bite_Pos"})],
    ))

    # 33. Sip_VrivolciGreenstepMistTeaTankard
    m = gnat.NativePropMesh()
    tx = 0.032
    _add_lathe_y(
        m,
        [(-0.085, 0.006), (-0.085, 0.062), (0.095, 0.054), (0.095, 0.046), (-0.072, 0.048), (-0.072, 0.004)],
        n_seg=22, mat_slot=0, offset=(tx, 0.0, 0.0), flute_amp=0.02, flute_freq=12,
    )
    for yh, rh in ((-0.055, 0.061), (0.065, 0.057)):
        _add_lathe_y(m, [(yh - 0.008, rh), (yh + 0.008, rh)], n_seg=22, mat_slot=1, offset=(tx, 0.0, 0.0))
    _add_swept_tube(m, [(tx - 0.052, 0.062, 0.0), (-0.022, 0.052, 0.0), (-0.024, -0.042, 0.0), (tx - 0.056, -0.055, 0.0)], [(0.011, 0.009)] * 4, mat_slot=0, n_seg=10)
    mist_sips = []
    for si_k, (snm, sy_l, sr_l) in enumerate([("Sip_0", 0.084, 0.045), ("Sip_1", 0.048, 0.046), ("Sip_2", 0.012, 0.047)]):
        sm_w = gnat.NativePropMesh()
        _add_lathe_y(sm_w, [(-0.002, 0.002), (0.0, sr_l), (0.002, 0.002)], n_seg=18, mat_slot=2)
        mist_sips.append((snm, sm_w, (tx, sy_l, 0.0), {"stage": si_k, "edible": "drink"}))
    props.append(_export_prop_glb(
        "Sip_VrivolciGreenstepMistTeaTankard", m,
        [
            MAT_VRV_CORKOAK,
            {"color": "#b4bcc6", "metallic": 0.90, "roughness": 0.28, "library": "metal.steel.brushed"},
            {"color": "#7ea862", "metallic": 0.02, "roughness": 0.08, "relief": ""},
        ],
        {
            "label": "Tin-Hooped Cork-Oak Giant Tankard of Greenstep Cloud-Mist Herbal Tea",
            "hand": "R", "kind": "tool", "grip": "fist",
            "upright": [0, 1, 0], "point": [0.074, 0.095, -0.033],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "people": "free_giants", "culture_label": "Vrivolci (Free Giants)", "subset": "Giant Provisions",
        },
        stage_nodes=mist_sips,
        marker_nodes=[("Sip_Pos", (0.074, 0.095, -0.033), {"socket": "Sip_Pos"})],
    ))

    return props


# ==============================================================================
# BUILDERS: 9 PORTED GLAZIER/TUNGANG PROPS + 6 NET-NEW GLAZIER + 3 GLAZIER EDIBLES
# ==============================================================================

def build_glazier_props() -> List[Dict[str, Any]]:
    props: List[Dict[str, Any]] = []

    # 34. glazier_opal_click_wheel (`R`, `upright: [0, 1, 0]`, ratcheted click-wheel w/ opal chips & silica spicule chimes)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.11, 0.005), (-0.09, 0.016), (-0.06, 0.012), (0.08, 0.013), (0.10, 0.020), (0.28, 0.006)], n_seg=18, mat_slot=0)
    # Gilt-and-moonglass octagonal click-wheel drum (y = 0.11..0.24) + hanging frost-willow silica spicule chimes
    _add_lathe_y(m, [(0.11, 0.016), (0.115, 0.058), (0.235, 0.058), (0.24, 0.016)], n_seg=8, mat_slot=1)
    _add_lathe_y(m, [(0.145, 0.060), (0.205, 0.060)], n_seg=16, mat_slot=2)
    _add_lathe_y(m, [(0.24, 0.022), (0.275, 0.004)], n_seg=14, mat_slot=3)
    for k in range(6):
        ang = k * TAU / 6.0
        cx_c, cz_c = math.cos(ang) * 0.062, math.sin(ang) * 0.062
        _add_swept_tube(m, [(cx_c, 0.115, cz_c), (cx_c * 1.12, 0.062, cz_c * 1.12)], [(0.003, 0.003), (0.004, 0.002)], mat_slot=3, n_seg=6)
    props.append(_export_prop_glb(
        "glazier_opal_click_wheel", m,
        [MAT_GLZ_BIRCH, MAT_GLZ_GILT, MAT_GLZ_ORDER_ENAMEL, MAT_GLZ_OPAL],
        {
            "label": "Laitwal Mara Opal-Inlaid Ratchet Click-Wheel & Silica Chimes",
            "hand": "R", "kind": "tool", "grip": "fist", "upright": [0, 1, 0],
            "people": "glaziers", "culture_label": "Laitwal Glaziers", "subset": "Mara Glassguild & Ritual Props",
        },
    ))

    # 35. glazier_potch_wire_saw (`R`, wet-abrasive copper & birch potch-opal bow wire saw)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.09, 0.006), (-0.07, 0.017), (0.07, 0.016), (0.09, 0.021)], n_seg=16, mat_slot=0)
    bow_pts = [(0.0, 0.085, 0.0), (0.0, 0.12, -0.085), (0.0, 0.24, -0.105), (0.0, 0.36, -0.075), (0.0, 0.38, 0.025)]
    _add_swept_tube(m, bow_pts, [(0.010, 0.010), (0.009, 0.009), (0.009, 0.009), (0.008, 0.008), (0.008, 0.008)], mat_slot=1, n_seg=10)
    # Taut emery-coated copper cutting wire along +Z edge + celadon drip-bulb reservoir
    _add_swept_tube(m, [(0.0, 0.088, 0.022), (0.0, 0.378, 0.025)], [(0.0022, 0.0022), (0.0022, 0.0022)], mat_slot=1, n_seg=6)
    _add_lathe_y(m, [(0.18, 0.005), (0.21, 0.024), (0.245, 0.018), (0.26, 0.006)], n_seg=14, mat_slot=2, offset=(0.0, 0.0, -0.095))
    props.append(_export_prop_glb(
        "glazier_potch_wire_saw", m,
        [MAT_GLZ_BIRCH, MAT_GLZ_COPPER, MAT_GLZ_CELADON],
        {
            "label": "Laitwal Mara Wet-Abrasive Copper & Birch Potch-Opal Wire Saw",
            "hand": "R", "kind": "tool", "grip": "fist",
            "people": "glaziers", "culture_label": "Laitwal Glaziers", "subset": "Mara Glassguild & Ritual Props",
        },
    ))

    # 36. iridescent_opal_prism (`R`, `grip: "flat"`, `upright: [0, 1, 0]`, gilt-fork crystal-opal dispersion prism)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(0.0, 0.042), (0.014, 0.036), (0.036, 0.014)], n_seg=18, mat_slot=0)
    for sx in (-0.038, 0.038):
        _add_swept_tube(m, [(0.0, 0.032, 0.0), (sx, 0.068, 0.0), (sx, 0.165, 0.0)], [(0.007, 0.007)] * 3, mat_slot=0, n_seg=8)
    # Triangular crystal-opal dispersion prism suspended horizontally at y = 0.135
    _add_lathe_y(m, [(0.068, 0.030), (0.198, 0.030)], n_seg=3, mat_slot=1)
    for yc in (0.068, 0.198):
        _add_lathe_y(m, [(yc - 0.006, 0.032), (yc + 0.006, 0.032)], n_seg=6, mat_slot=0)
    props.append(_export_prop_glb(
        "iridescent_opal_prism", m,
        [MAT_GLZ_GILT, MAT_GLZ_OPAL],
        {
            "label": "Iridescent Order Gilt-Fork Crystal-Opal Dispersion Prism",
            "hand": "R", "kind": "tool", "grip": "flat", "upright": [0, 1, 0],
            "people": "xanadu", "culture_label": "Xanadu", "subset": "Xanadu & Prismarchy Ritual Props",
        },
    ))

    # 37. moonglass_pane (`L`, `grip: "flat"`, `upright: [1, 0, 0]`, copper-came milky potch moonglass pane facing +X)
    m = gnat.NativePropMesh()
    m.add_box((0.004, 0.015, 0.0), (0.005, 0.130, 0.098), mat_slot=0, bevel=0.002)
    for sy_f in (-0.115, 0.145):
        m.add_box((0.005, sy_f, 0.0), (0.010, 0.010, 0.106), mat_slot=1, bevel=0.002)
    for sz_f in (-0.098, 0.098):
        m.add_box((0.005, 0.015, sz_f), (0.010, 0.135, 0.010), mat_slot=1, bevel=0.002)
    # Geometric 8-spoke copper-came muntins + central crystal-opal jewel boss
    for ang in (0.0, math.pi * 0.25, math.pi * 0.5, math.pi * 0.75):
        ca, sa = math.cos(ang), math.sin(ang)
        _add_swept_tube(m, [(0.009, 0.015 - ca * 0.09, -sa * 0.085), (0.009, 0.015 + ca * 0.09, sa * 0.085)], [(0.0035, 0.0035)] * 2, mat_slot=1, n_seg=6)
    _add_lathe_z(m, [(-0.025, 0.022), (0.025, 0.022)], n_seg=8, mat_slot=2, offset=(0.010, 0.015, 0.0))
    props.append(_export_prop_glb(
        "moonglass_pane", m,
        [MAT_GLZ_MOONGLASS, MAT_GLZ_COPPER, MAT_GLZ_OPAL],
        {
            "label": "Laitwal Bevel-Cut Milky Potch-Opal & Copper-Came Moonglass Pane",
            "hand": "L", "kind": "tool", "grip": "flat", "upright": [1, 0, 0],
            "people": "glaziers", "culture_label": "Laitwal Glaziers", "subset": "Mara Glassguild & Ritual Props",
        },
    ))

    # 38. msh_glazier_blowpipe_punt_lance (`R`, tubular blowpipe punt-lance w/ molten gather & obsidian tip, blade [0.95, 1.26])
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.28, 0.012), (-0.25, 0.018), (-0.22, 0.013), (0.94, 0.014), (0.98, 0.022)], n_seg=16, mat_slot=0)
    _add_lathe_y(m, [(-0.28, 0.013), (-0.23, 0.019)], n_seg=16, mat_slot=1)
    for y0_w, y1_w in ((-0.08, 0.12), (0.26, 0.52)):
        _add_lathe_y(m, [(y0_w, 0.018), (y1_w, 0.018)], n_seg=16, mat_slot=2)
    # Blazing incandescent molten glass gather + razor black-obsidian punt spearhead (0.95..1.26)
    _add_lathe_y(m, [(0.95, 0.020), (1.01, 0.048), (1.07, 0.042), (1.11, 0.020)], n_seg=18, mat_slot=3)
    _add_forged_blade_y(m, [(1.09, 0.0, 0.022, 0.008), (1.17, 0.0, 0.026, 0.007), (1.26, 0.0, 0.002, 0.0015)], mat_slot=4)
    props.append(_export_prop_glb(
        "msh_glazier_blowpipe_punt_lance", m,
        [
            {"color": "#58606a", "metallic": 0.90, "roughness": 0.30, "library": "metal.steel.brushed"},
            MAT_GLZ_BRASS,
            MAT_GLZ_WAXCLOTH,
            {"color": "#ff9e2c", "metallic": 0.0, "roughness": 0.12, "library": "glass.moonglass", "emissive": "#ff7a18", "emissive_energy": 2.8},
            {"color": "#161c22", "metallic": 0.08, "roughness": 0.08, "relief": "watered_fluted"},
        ],
        {
            "label": "Laitwal Glazier Molten-Gather Blowpipe Punt-Lance",
            "hand": "R", "kind": "spear", "grip": "fist",
            "support": [0.0, 0.22, 0.0, 0.0, 0.56, 0.0], "blade": [0.95, 1.26],
            "people": "glaziers", "culture_label": "Laitwal Glaziers", "subset": "Mara Glassguild Arms",
        },
    ))

    # 39. msh_glazier_obsidian_shard_sling (`R`, compact 0.94x obsidian & turquoise cullet staff-sling, blade [0.79, 1.02])
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.24, 0.006), (-0.21, 0.019), (-0.18, 0.015), (0.78, 0.016), (0.82, 0.022)], n_seg=16, mat_slot=0)
    for yb in (0.18, 0.48, 0.76):
        _add_lathe_y(m, [(yb - 0.012, 0.019), (yb + 0.012, 0.019)], n_seg=16, mat_slot=1)
    # Brass release fork + waxcloth sling cradle holding sharp turquoise-cullet & black-obsidian shard (0.79..1.02)
    _add_swept_tube(m, [(0.0, 0.80, 0.0), (0.0, 0.94, -0.025), (0.0, 1.01, 0.022)], [(0.012, 0.012), (0.009, 0.009), (0.005, 0.005)], mat_slot=1, n_seg=10)
    m.add_box((0.0, 0.88, 0.048), (0.036, 0.022, 0.042), mat_slot=2)
    _add_lathe_y(m, [(0.86, 0.012), (0.91, 0.034), (0.98, 0.005)], n_seg=6, mat_slot=3, offset=(0.0, 0.0, 0.048))
    props.append(_export_prop_glb(
        "msh_glazier_obsidian_shard_sling", m,
        [MAT_GLZ_BIRCH, MAT_GLZ_BRASS, MAT_GLZ_WAXCLOTH, MAT_GLZ_BLACK_OPAL],
        {
            "label": "Laitwal Glazier Obsidian & Turquoise Cullet Staff-Sling",
            "hand": "R", "kind": "spear", "grip": "fist",
            "support": [0.0, 0.2, 0.0, 0.0, 0.6, 0.0], "blade": [0.79, 1.02],
            "people": "glaziers", "culture_label": "Laitwal Glaziers", "subset": "Glazier Arms",
        },
    ))

    # 40. tungang_bait_tin_open (`L`, `grip: "flat"`, `upright: [1, 0, 0]`, progressive edible Bite_0..2!)
    m = gnat.NativePropMesh()
    # Open hinged chipped-cream & Order-blue enamel oval bait tin facing +X
    m.add_box((0.008, 0.0, 0.0), (0.016, 0.072, 0.052), mat_slot=0, bevel=0.005)
    m.add_box((-0.004, 0.095, -0.018), (0.008, 0.068, 0.050), mat_slot=1, bevel=0.004)  # hinged blue lid flipped up
    bait_stages = []
    for st_i, (st_nm, yc) in enumerate([("Bite_0", 0.038), ("Bite_1", 0.0), ("Bite_2", -0.038)]):
        bm = gnat.NativePropMesh()
        bm.add_box((0.026, yc, 0.0), (0.014, 0.018, 0.036), mat_slot=2, bevel=0.004)
        bait_stages.append((st_nm, bm, (0.0, 0.0, 0.0), {"stage": st_i, "edible": "food"}))
    props.append(_export_prop_glb(
        "tungang_bait_tin_open", m,
        [
            {"color": "#e2d8bc", "metallic": 0.12, "roughness": 0.24, "library": "metal.enamel.scoured"},
            MAT_GLZ_ORDER_ENAMEL,
            {"color": "#c8964e", "metallic": 0.0, "roughness": 0.68, "relief": "quilted_kazaghand"},
        ],
        {
            "label": "Tungang & Mara Hinged Enamel Miners Bait Tin & Crimped Fungus Pasty",
            "hand": "L", "kind": "tool", "grip": "flat", "upright": [1, 0, 0],
            "point": [0.040, 0.044, -0.026],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "glaziers", "culture_label": "Laitwal Glaziers", "subset": "Oidong & Xanadu Edible & Drinkable Props",
        },
        stage_nodes=bait_stages,
        marker_nodes=[("Bite_Pos", (0.040, 0.044, -0.026), {"socket": "Bite_Pos"})],
    ))

    # 41. lantern (`L`, `hang: [0, 0, 1]`, `hang_clear: [0.07, 0.05, 0.21]`)
    m = gnat.NativePropMesh()
    _add_ring_xz(m, (0.0, 0.0, 0.022), 0.032, 0.0055, mat_slot=0, tilt_x=math.pi * 0.5)
    _add_lathe_z(m, [(0.042, 0.012), (0.062, 0.052), (0.074, 0.058)], n_seg=8, mat_slot=0)
    _add_lathe_z(m, [(0.074, 0.048), (0.176, 0.044)], n_seg=8, mat_slot=1)
    _add_lathe_z(m, [(0.176, 0.056), (0.196, 0.052), (0.204, 0.010)], n_seg=8, mat_slot=0)
    for ri in range(4):
        ang = ri * TAU / 4.0 + math.pi * 0.25
        ca, sa = math.cos(ang), math.sin(ang)
        _add_swept_tube(m, [(ca * 0.052, sa * 0.052, 0.072), (ca * 0.048, sa * 0.048, 0.178)], [(0.0035, 0.0035)] * 2, mat_slot=0, n_seg=6)
    props.append(_export_prop_glb(
        "lantern", m,
        [
            MAT_GLZ_BRASS,
            {"color": "#ffe2a8", "metallic": 0.04, "roughness": 0.14, "library": "glass.moonglass.leaded", "emissive": "#ffaa38", "emissive_energy": 2.6},
        ],
        {
            "label": "Lantern", "hand": "L", "kind": "tool", "grip": "fist",
            "hang": [0, 0, 1], "hang_clear": [0.07, 0.05, 0.21],
            "people": "general", "culture_label": "General (Built-In)", "subset": "Base Props",
        },
    ))

    # 42. pickaxe (`R`, `support: [0, -0.12, 0, 0, 0.5, 0]`)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.18, 0.006), (-0.15, 0.020), (-0.11, 0.015), (0.54, 0.017), (0.61, 0.020)], n_seg=16, mat_slot=0)
    m.add_box((0.0, 0.555, 0.0), (0.024, 0.042, 0.032), mat_slot=1)
    pick_curve = [
        (0.0, 0.515, -0.22), (0.0, 0.548, -0.11), (0.0, 0.558, 0.0),
        (0.0, 0.548, 0.11), (0.0, 0.510, 0.23),
    ]
    pick_rad = [(0.004, 0.014), (0.014, 0.020), (0.022, 0.026), (0.014, 0.018), (0.003, 0.003)]
    _add_swept_tube(m, pick_curve, pick_rad, mat_slot=1, n_seg=12)
    props.append(_export_prop_glb(
        "pickaxe", m,
        [MAT_GLZ_BIRCH, MAT_VRV_STEEL],
        {
            "label": "Pickaxe", "hand": "R", "kind": "tool", "grip": "fist",
            "support": [0, -0.12, 0, 0, 0.5, 0],
            "people": "general", "culture_label": "General (Built-In)", "subset": "Base Props",
        },
    ))

    # --- 6 NET-NEW GLAZIER PROPS (0.94x compact Laitwal proportions, 0% everyday English) ---

    # 43. glz_gaphar_glassblowing_iron (`R`, gaphar punty iron w/ glowing-rimmed cholet moonglass vessel parison)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.20, 0.010), (-0.17, 0.016), (0.76, 0.012), (0.80, 0.018)], n_seg=16, mat_slot=0)
    _add_lathe_y(m, [(-0.06, 0.019), (0.14, 0.019)], n_seg=16, mat_slot=1)
    _add_lathe_y(m, [(0.24, 0.018), (0.44, 0.018)], n_seg=16, mat_slot=1)
    # Translucent cholet-teal & molten-rimmed blown moonglass amphoriskos parison (y = 0.79..0.94)
    _add_lathe_y(m, [(0.79, 0.016), (0.83, 0.052), (0.88, 0.056), (0.92, 0.032), (0.94, 0.038)], n_seg=20, mat_slot=2)
    _add_lathe_y(m, [(0.928, 0.035), (0.942, 0.040)], n_seg=20, mat_slot=3)
    props.append(_export_prop_glb(
        "glz_gaphar_glassblowing_iron", m,
        [
            {"color": "#58626c", "metallic": 0.90, "roughness": 0.28, "library": "metal.steel.brushed"},
            MAT_GLZ_BIRCH,
            MAT_GLZ_MOONGLASS,
            {"color": "#ff9224", "metallic": 0.0, "roughness": 0.12, "emissive": "#ff7414", "emissive_energy": 2.5},
        ],
        {
            "label": "Laitwal Gaphar Master's Marvering Punty Iron & Blown Moonglass Parison",
            "hand": "R", "kind": "tool", "grip": "fist",
            "support": [0.0, 0.16, 0.0, 0.0, 0.44, 0.0], "blade": [0.68, 0.94],
            "people": "glaziers", "culture_label": "Laitwal Glaziers", "subset": "Mara Glassguild Craft",
        },
    ))

    # 44. glz_seeing_mirror_silvered_disc (`L`, Oidong-backed silvered crystal-opal seeing-mirror hand-disc)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.10, 0.006), (-0.08, 0.017), (0.06, 0.015), (0.09, 0.022)], n_seg=16, mat_slot=0)
    # Specular silvered mirror face (+Z), Order-blue cloisonne enamel lotus back (-Z), gilt 8-notch bezel
    _add_lathe_z(m, [(-0.010, 0.092), (0.010, 0.092)], n_seg=24, mat_slot=0, offset=(0.0, 0.185, 0.0))
    _add_lathe_z(m, [(0.008, 0.002), (0.012, 0.084)], n_seg=24, mat_slot=1, offset=(0.0, 0.185, 0.0))
    _add_lathe_z(m, [(-0.013, 0.084), (-0.010, 0.002)], n_seg=24, mat_slot=2, offset=(0.0, 0.185, 0.0))
    _add_lathe_z(m, [(-0.018, 0.022), (-0.012, 0.026)], n_seg=14, mat_slot=3, offset=(0.0, 0.185, 0.0))
    props.append(_export_prop_glb(
        "glz_seeing_mirror_silvered_disc", m,
        [
            MAT_GLZ_GILT,
            {"color": "#eef4f8", "metallic": 0.98, "roughness": 0.06, "library": "metal.steel.brushed"},
            MAT_GLZ_ORDER_ENAMEL,
            MAT_GLZ_OPAL,
        ],
        {
            "label": "Oidong-Backed Silvered Crystal-Opal Seeing-Mirror & Cloisonne Bezel",
            "hand": "L", "kind": "tool", "grip": "fist",
            "people": "glaziers", "culture_label": "Laitwal Glaziers", "subset": "Mara Optical & Assay Gear",
        },
    ))

    # 45. glz_crystal_opal_loupe_caliper (`R`, `upright: [0, 1, 0]`, brass vernier seam-caliper w/ crystal-opal loupe)
    m = gnat.NativePropMesh()
    m.add_box((0.0, 0.055, 0.0), (0.008, 0.135, 0.004), mat_slot=0)
    for yj, zj in ((0.175, 0.036), (0.095, 0.032)):
        m.add_box((0.0, yj, zj), (0.007, 0.009, 0.038), mat_slot=0)
    # Swinging jeweler's doublet crystal-opal loupe ring at y = 0.135
    _add_lathe_z(m, [(-0.012, 0.028), (0.012, 0.028)], n_seg=18, mat_slot=0, offset=(0.028, 0.135, 0.015))
    _add_lathe_z(m, [(-0.008, 0.023), (0.0, 0.024), (0.008, 0.023)], n_seg=18, mat_slot=1, offset=(0.028, 0.135, 0.015))
    props.append(_export_prop_glb(
        "glz_crystal_opal_loupe_caliper", m,
        [MAT_GLZ_BRASS, MAT_GLZ_OPAL],
        {
            "label": "Precision Brass Vernier Seam-Caliper & Crystal-Opal Doublet Loupe",
            "hand": "R", "kind": "tool", "grip": "fist", "upright": [0, 1, 0],
            "people": "glaziers", "culture_label": "Laitwal Glaziers", "subset": "Mara Optical & Assay Gear",
        },
    ))

    # 46. glz_vein_register_enamel_ledger (`L`, `grip: "flat"`, `upright: [1, 0, 0]`, Order-blue enamel diptych tablet)
    m = gnat.NativePropMesh()
    for sz_leaf in (-0.044, 0.044):
        m.add_box((0.005, 0.012, sz_leaf), (0.005, 0.105, 0.041), mat_slot=0, bevel=0.002)
        m.add_box((0.005, 0.012, sz_leaf), (0.006, 0.108, 0.004), mat_slot=1)
    # Central brass piano hinge + 3 inlaid opal grade cabochons along right leaf
    _add_lathe_y(m, [(-0.095, 0.005), (0.118, 0.005)], n_seg=10, mat_slot=1, offset=(0.006, 0.0, 0.0))
    for yi_op in (-0.045, 0.012, 0.068):
        _add_lathe_z(m, [(-0.006, 0.011), (0.006, 0.011)], n_seg=10, mat_slot=2, offset=(0.012, yi_op, 0.048))
    props.append(_export_prop_glb(
        "glz_vein_register_enamel_ledger", m,
        [MAT_GLZ_ORDER_ENAMEL, MAT_GLZ_GILT, MAT_GLZ_OPAL],
        {
            "label": "Order-Blue Cloisonne Enamel & Gilt-Brass Register of the Veins Diptych",
            "hand": "L", "kind": "tool", "grip": "flat", "upright": [1, 0, 0],
            "people": "glaziers", "culture_label": "Laitwal Glaziers", "subset": "Mara Chancery & Treaty Gear",
        },
    ))

    # 47. glz_waxcloth_dust_respirator_lamp (`L`, `hang: [0, 0, 1]`, potch-delver silica respirator + moonglass adit lamp)
    m = gnat.NativePropMesh()
    _add_ring_xz(m, (0.0, 0.0, 0.022), 0.032, 0.0055, mat_slot=1, tilt_x=math.pi * 0.5)
    # Hooded brass & leaded-moonglass adit lamp (z = 0.05..0.21) + clipped wax-cloth wet-sponge dust respirator cup
    _add_lathe_z(m, [(0.045, 0.015), (0.068, 0.048), (0.175, 0.046), (0.195, 0.012)], n_seg=14, mat_slot=1, offset=(0.0, -0.018, 0.0))
    _add_lathe_z(m, [(0.082, 0.049), (0.162, 0.048)], n_seg=14, mat_slot=2, offset=(0.0, -0.018, 0.0))
    # Contoured charcoal wax-cloth respirator snout w/ perforated brass wet-filter canister on +Y side
    _add_lathe_y(m, [(0.012, 0.046), (0.048, 0.036), (0.068, 0.022)], n_seg=14, mat_slot=0, offset=(0.0, 0.0, 0.115), scale_xz=(0.86, 1.05))
    _add_lathe_y(m, [(0.066, 0.024), (0.082, 0.024), (0.084, 0.004)], n_seg=14, mat_slot=1, offset=(0.0, 0.0, 0.115))
    props.append(_export_prop_glb(
        "glz_waxcloth_dust_respirator_lamp", m,
        [
            MAT_GLZ_WAXCLOTH,
            MAT_GLZ_BRASS,
            {"color": "#ffe4ae", "metallic": 0.04, "roughness": 0.14, "library": "glass.moonglass.leaded", "emissive": "#f0a83a", "emissive_energy": 2.4},
        ],
        {
            "label": "Laitwal Potch-Delver Wax-Cloth Silica-Dust Respirator & Moonglass Adit Lamp",
            "hand": "L", "kind": "tool", "grip": "fist",
            "hang": [0, 0, 1], "hang_clear": [0.08, 0.08, 0.24],
            "people": "glaziers", "culture_label": "Laitwal Glaziers", "subset": "Mara Delving Gear",
        },
    ))

    # 48. glz_black_opal_fifth_casket (`L`, `grip: "flat"`, `upright: [0, 1, 0]`, Stair-Foot Fifth tribute casket)
    m = gnat.NativePropMesh()
    m.add_box((0.0, 0.036, 0.0), (0.112, 0.034, 0.078), mat_slot=0)
    for sx in (-0.110, 0.110):
        for sz in (-0.076, 0.076):
            m.add_box((sx, 0.036, sz), (0.008, 0.036, 0.008), mat_slot=1)
    m.add_box((0.0, 0.070, 0.0), (0.100, 0.008, 0.066), mat_slot=2)
    # 6 fire-flashing black crystal-opal cabochons of the Sultanate's Fifth
    for ox_i in (-0.058, 0.0, 0.058):
        for oz_i in (-0.024, 0.024):
            _add_lathe_y(m, [(0.0, 0.018), (0.012, 0.015), (0.018, 0.003)], n_seg=12, mat_slot=3, offset=(ox_i, 0.076, oz_i))
    m.add_box((0.0, 0.122, -0.080), (0.112, 0.056, 0.008), mat_slot=0)
    props.append(_export_prop_glb(
        "glz_black_opal_fifth_casket", m,
        [MAT_GLZ_CHOLET_ROSE, MAT_GLZ_GILT, MAT_GLZ_ORDER_ENAMEL, MAT_GLZ_BLACK_OPAL],
        {
            "label": "Stair-Foot Treaty Cholet-Gilt Tribute Casket of the Black-Opal Fifth",
            "hand": "L", "kind": "tool", "grip": "flat", "upright": [0, 1, 0],
            "people": "glaziers", "culture_label": "Laitwal Glaziers", "subset": "Mara Chancery & Treaty Gear",
        },
    ))

    # --- 3 GLAZIER PROGRESSIVE EDIBLES ---

    # 49. Bite_GlazierRoastedOpalLotusRoot
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.014, 0.036), (-0.004, 0.064), (0.006, 0.068), (0.006, 0.056), (-0.004, 0.004)], n_seg=20, mat_slot=0)
    lotus_stages = []
    for st_i, (st_nm, zc) in enumerate([("Bite_0", 0.028), ("Bite_1", 0.0), ("Bite_2", -0.028)]):
        bm = gnat.NativePropMesh()
        _add_lathe_y(bm, [(0.004, 0.024), (0.016, 0.024), (0.018, 0.004)], n_seg=14, mat_slot=1, offset=(0.0, 0.0, zc), flute_amp=0.12, flute_freq=7)
        lotus_stages.append((st_nm, bm, (0.0, 0.0, 0.0), {"stage": st_i, "edible": "food"}))
    props.append(_export_prop_glb(
        "Bite_GlazierRoastedOpalLotusRoot", m,
        [
            MAT_GLZ_CELADON,
            {"color": "#d89638", "metallic": 0.0, "roughness": 0.34, "relief": "salamander_scute"},
        ],
        {
            "label": "Celadon Dish of Saffron-Glazed Roasted Opal Water-Lotus Root",
            "hand": "R", "kind": "tool", "grip": "wide",
            "point": [0.012, 0.011, 0.040],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "glaziers", "culture_label": "Laitwal Glaziers", "subset": "Glazier Provisions",
        },
        stage_nodes=lotus_stages,
        marker_nodes=[("Bite_Pos", (0.012, 0.011, 0.040), {"socket": "Bite_Pos"})],
    ))

    # 50. Bite_GlazierDarkAditAlecapPasty
    m = gnat.NativePropMesh()
    m.add_box((0.0, -0.008, -0.012), (0.042, 0.008, 0.044), mat_slot=0, bevel=0.002)
    pasty_stages = []
    for st_i, (st_nm, zc) in enumerate([("Bite_0", 0.032), ("Bite_1", 0.002), ("Bite_2", -0.028)]):
        bm = gnat.NativePropMesh()
        bm.add_box((0.0, 0.008, zc), (0.036, 0.013, 0.015), mat_slot=1, bevel=0.004)
        bm.add_box((0.0, 0.012, zc), (0.026, 0.010, 0.012), mat_slot=2)
        pasty_stages.append((st_nm, bm, (0.0, 0.0, 0.0), {"stage": st_i, "edible": "food"}))
    props.append(_export_prop_glb(
        "Bite_GlazierDarkAditAlecapPasty", m,
        [
            {"color": "#dfd4b8", "metallic": 0.0, "roughness": 0.64, "relief": "pleated_hakama"},
            {"color": "#c6924a", "metallic": 0.0, "roughness": 0.68, "relief": "quilted_kazaghand"},
            {"color": "#582c64", "metallic": 0.0, "roughness": 0.42, "relief": "salamander_scute"},
        ],
        {
            "label": "Wax-Wrapped Laitwal Crimped Dark-Adit Alecap Mushroom Pasty",
            "hand": "R", "kind": "tool", "grip": "wide",
            "point": [0.030, 0.009, 0.038],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "glaziers", "culture_label": "Laitwal Glaziers", "subset": "Glazier Provisions",
        },
        stage_nodes=pasty_stages,
        marker_nodes=[("Bite_Pos", (0.030, 0.009, 0.038), {"socket": "Bite_Pos"})],
    ))

    # 51. Sip_GlazierCeladonOidongTeaCup
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.026, 0.024), (-0.018, 0.056), (-0.012, 0.058), (-0.012, 0.020)], n_seg=22, mat_slot=1)
    _add_lathe_y(
        m,
        [(-0.014, 0.018), (0.008, 0.038), (0.046, 0.046), (0.050, 0.047), (0.046, 0.041), (-0.006, 0.014), (-0.006, 0.003)],
        n_seg=22, mat_slot=0,
    )
    _add_lathe_y(m, [(0.046, 0.0465), (0.051, 0.0475)], n_seg=22, mat_slot=2)
    cel_sips = []
    for si_k, (snm, sy_l, sr_l) in enumerate([("Sip_0", 0.040, 0.040), ("Sip_1", 0.024, 0.034), ("Sip_2", 0.008, 0.024)]):
        sm_w = gnat.NativePropMesh()
        _add_lathe_y(sm_w, [(-0.002, 0.002), (0.0, sr_l), (0.002, 0.002)], n_seg=18, mat_slot=3)
        cel_sips.append((snm, sm_w, (0.0, sy_l, 0.0), {"stage": si_k, "edible": "drink"}))
    props.append(_export_prop_glb(
        "Sip_GlazierCeladonOidongTeaCup", m,
        [
            MAT_GLZ_CELADON,
            MAT_GLZ_COPPER,
            MAT_GLZ_GILT,
            {"color": "#9cb44c", "metallic": 0.02, "roughness": 0.08, "relief": ""},
        ],
        {
            "label": "Gilt-Rimmed Oidong Crackle-Celadon Tea Bowl on Copper Saucer",
            "hand": "R", "kind": "tool", "grip": "wide",
            "upright": [0, 1, 0], "point": [0.037, 0.051, -0.029],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "people": "glaziers", "culture_label": "Laitwal Glaziers", "subset": "Glazier Provisions",
        },
        stage_nodes=cel_sips,
        marker_nodes=[("Sip_Pos", (0.037, 0.051, -0.029), {"socket": "Sip_Pos"})],
    ))

    return props


def build_all_props() -> List[Dict[str, Any]]:
    return build_giant_props() + build_glazier_props()


def main() -> None:
    t0 = time.perf_counter()
    print(f"=== Building {len(EXPECTED_PROPS)} 1K PBR Props & Edibles (Talovolci, Vrivolci, Laitwal Glaziers) ===")
    props = build_all_props()
    built_ids = [p["id"] for p in props]
    assert built_ids == EXPECTED_PROPS, f"Mismatch: {built_ids} != {EXPECTED_PROPS}"

    total_bytes = 0
    for idx, rec in enumerate(props, 1):
        glb_path = OUT_PROPS_DIR / f"{rec['id']}.glb"
        assert glb_path.is_file() and glb_path.stat().st_size > 1024, f"Missing/empty GLB: {glb_path}"
        assert_glb_100pct_pbr(glb_path)
        sz = glb_path.stat().st_size
        total_bytes += sz
        print(f"  [{idx:2d}/{len(EXPECTED_PROPS)}] {rec['id'] + '.glb':<44} | {sz / 1024.0:6.1f} KB | 100% 1K PBR OK")

    elapsed = time.perf_counter() - t0
    manifest = {
        "compiler_version": 2,
        "culture": "talovolci_glaziers",
        "module": "talovolci_glaziers_props",
        "compile_seconds": round(elapsed, 2),
        "male_count": 0,
        "female_count": 0,
        "prop_count": len(props),
        "avg_garment_kb": 0.0,
        "total_glb_mb": round(total_bytes / (1024.0 * 1024.0), 2),
        "people": None,
        "male_items": [],
        "female_items": [],
        "props": props,
    }
    MANIFEST_OUT.parent.mkdir(parents=True, exist_ok=True)
    with open(MANIFEST_OUT, "w", encoding="utf-8", newline="\n") as fh:
        fh.write(json.dumps(manifest, indent=1) + "\n")
    print(f"[OK] Built {len(props)}/{len(EXPECTED_PROPS)} props ({manifest['total_glb_mb']} MB) in {elapsed:.2f}s -> {MANIFEST_OUT}")


if __name__ == "__main__":
    main()
