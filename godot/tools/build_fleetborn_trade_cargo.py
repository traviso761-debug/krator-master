#!/usr/bin/env python3
"""
godot/tools/build_fleetborn_trade_cargo.py
Deterministic 1K-PBR Modular Trade Cargo & Cultural Packaging Builder for Lane FB1:

  1. Non-destructively appends **2 Cultural Packaging Triads** to
     `godot/data/props/trade/cultural_packaging_kit.glb` (`41 -> 43` cultures, preserving 100% of existing nodes):
       - `cflit_qbon` : Interlocked silvery `paktong` & sawn green-`nephrite` 3-ring Ark-Chain emblem,
                        knotted `catechu`/sea-bone/`paktong` token seal, & porpoise-fluke flourish (`0` iron, `0` letters)
       - `shore_kin`  : Golden `sea-byssus` & plaited `pandan` Arch tally-tag, byssus-wax & `paktong` customs seal,
                        & golden `sea-byssus` skein flourish (`0` iron, `0` letters)
     Exports both canonical `Seal_<c>`, `Tag_<c>`, `Cloth_<c>` AND `Emblem_<c>`, `Flourish_<c>` root nodes.

  2. Exports **5 Grounded 1K PBR Trade Cargo `.glb`s** in `godot/data/props/trade/`
     (`min_y == 0.0000`, `1024x1024` JPEG Q95 Albedo + `1024x1024` Normal + `512x512` 4:4:4 ORM,
      `Socket_Emblem_Front` / `Socket_Seal_Top` / `Socket_Flourish_Tie` + short & shipping aliases,
      Lengyel `TANGENT`s, 100% `assert_glb_100pct_pbr` pass, STRICT `0%` ferrous iron):
       1. `paktong_ingot_nephrite_cradle.glb`
       2. `frost_coral_brine_carboy.glb`
       3. `golden_sea_byssus_skein_bale.glb`
       4. `pearl_nacre_ambergris_strongbox.glb`
       5. `pycnandra_nickel_bioash_cask.glb`
"""
from __future__ import annotations

import io
import json
import math
import os
import struct
import sys
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import numpy as np
from PIL import Image, ImageDraw

TOOLS_DIR = Path(__file__).resolve().parent
REPO_ROOT = TOOLS_DIR.parent.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
for _p in (str(TOOLS_DIR), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import build_modular_trade_cargo_props as TC  # noqa: E402
import glbio  # noqa: E402
from _trailside_pbr import TAU, assert_glb_100pct_pbr, rot_x, rot_y, rot_z  # noqa: E402

OUT_TRADE_DIR = REPO_ROOT / "godot" / "data" / "props" / "trade"
KIT_GLB_PATH = OUT_TRADE_DIR / "cultural_packaging_kit.glb"

OWNED_CULTURES = ("cflit_qbon", "shore_kin")
OWNED_CARGO_IDS = (
    "paktong_ingot_nephrite_cradle",
    "frost_coral_brine_carboy",
    "golden_sea_byssus_skein_bale",
    "pearl_nacre_ambergris_strongbox",
    "pycnandra_nickel_bioash_cask",
)


def _rgb_u8(hx: str) -> Tuple[int, int, int]:
    s = hx.lstrip("#")
    return (int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16))


# ===========================================================================================================
# 1. CUSTOM FLEET-BORN & SHORE-KIN 1K PBR TILE SYNTHESIZERS (`0%` Ferrous Iron, `0%` Letters!)
# ===========================================================================================================

def register_fleetborn_cargo_tiles(tile_lib: Dict[str, TC.TileData]) -> Dict[str, Tuple[float, float, float]]:
    """Register non-ferrous Fleet-Born & Shore-Kin PBR tiles; returns optional emissive RGB per tile name."""
    S = TC.TILE_CORE
    fbm_fine = TC._periodic_fbm(S, [6, 12, 24, 48], [0.40, 0.30, 0.18, 0.12], seed=911)
    fbm_med = TC._periodic_fbm(S, [3, 6, 12], [0.50, 0.32, 0.18], seed=929)
    yy = np.arange(S, dtype=np.float32)[:, None] / S
    xx = np.arange(S, dtype=np.float32)[None, :] / S
    emissive_tiles: Dict[str, Tuple[float, float, float]] = {}

    def _make_painted_tile(
        name: str,
        bg_hex: str,
        rough: float,
        is_metal: bool,
        met_val: float,
        draw_fn: Callable[[ImageDraw.ImageDraw, ImageDraw.ImageDraw, int], None],
        lib_mat: Optional[str] = None,
    ) -> TC.TileData:
        col_im = Image.new("RGB", (S, S), _rgb_u8(bg_hex))
        h_im = Image.new("L", (S, S), 118)
        dc = ImageDraw.Draw(col_im)
        dh = ImageDraw.Draw(h_im)
        draw_fn(dc, dh, S)
        alb = np.asarray(col_im, dtype=np.float32) / 255.0
        if lib_mat:
            base_alb = TC._load_lib_rgb(lib_mat, "albedo.jpg", S)
            if base_alb is not None:
                lum = base_alb.mean(axis=-1, keepdims=True)
                alb = np.clip(alb * (0.80 + 0.38 * lum), 0.0, 1.0)
        alb = np.clip(alb * (0.94 + 0.12 * fbm_fine[..., None]), 0.0, 1.0)
        h = np.asarray(h_im, dtype=np.float32) / 255.0 + 0.05 * fbm_fine
        ao = np.clip(0.95 - 0.24 * np.abs(h - 0.5), 0.56, 1.0)
        rgh = np.clip(rough + 0.06 * (fbm_med - 0.5), 0.16, 0.92)
        met = np.full((S, S), met_val if is_metal else 0.0, dtype=np.float32)
        nrm = TC._height_to_normal(h, 3.2)
        td = TC.TileData(name, is_metal, alb, np.stack([ao, rgh, met], axis=-1), nrm)
        td.orm[..., 1] = rgh
        return td

    # 1. `cflit_qbon` Packaging Tiles: Interlocked 3-ring paktong/nephrite emblem + knotted catechu token seal + seve-bleue batik
    def _d_fb_emblem(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        dc.rectangle([8, 8, s - 8, s - 8], outline=_rgb_u8("#cfd7df"), width=7)
        dh.rectangle([8, 8, s - 8, s - 8], outline=228, width=7)
        cy = s * 0.44
        rr = s * 0.19
        for ox, col_r, hv in ((-rr * 1.08, "#dde4ea", 236), (rr * 1.08, "#dde4ea", 236), (0.0, "#35805a", 214)):
            cx = s * 0.5 + ox
            dc.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=_rgb_u8(col_r), width=8)
            dh.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=hv, width=8)
        # Porpoise-fluke syzygy bar below
        dc.polygon([(s * 0.24, s * 0.80), (s * 0.50, s * 0.70), (s * 0.76, s * 0.80), (s * 0.50, s * 0.88)], fill=_rgb_u8("#dcb44a"))
        dh.polygon([(s * 0.24, s * 0.80), (s * 0.50, s * 0.70), (s * 0.76, s * 0.80), (s * 0.50, s * 0.88)], fill=210)

    tile_lib["fb_three_ring_plaque"] = _make_painted_tile(
        "fb_three_ring_plaque", "#202b3c", 0.34, False, 0.0, _d_fb_emblem,
        "patterns/fleet-born/catechu-three-ring-border",
    )

    def _d_fb_knot_seal(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        dc.ellipse([12, 12, s - 12, s - 12], fill=_rgb_u8("#7e3424"), outline=_rgb_u8("#d4dce3"), width=7)
        dh.ellipse([12, 12, s - 12, s - 12], fill=145, outline=232, width=7)
        for k_a in range(6):
            ang = k_a * TAU / 6.0
            kx, ky = c + math.cos(ang) * (s * 0.28), c + math.sin(ang) * (s * 0.28)
            col_b = "#eae2ce" if k_a % 2 == 0 else "#dcb44a"
            dc.ellipse([kx - 13, ky - 13, kx + 13, ky + 13], fill=_rgb_u8(col_b), outline=_rgb_u8("#4a1d14"), width=3)
            dh.ellipse([kx - 13, ky - 13, kx + 13, ky + 13], fill=218)
        dc.ellipse([c - 28, c - 28, c + 28, c + 28], fill=_rgb_u8("#2f6e4d"), outline=_rgb_u8("#dde4ea"), width=5)
        dh.ellipse([c - 28, c - 28, c + 28, c + 28], fill=205, outline=236, width=5)

    tile_lib["fb_catechu_token_seal"] = _make_painted_tile("fb_catechu_token_seal", "#7e3424", 0.44, False, 0.0, _d_fb_knot_seal)
    tile_lib["fb_seve_bleue_batik"] = _make_painted_tile(
        "fb_seve_bleue_batik", "#1b4d5c", 0.56, False, 0.0,
        lambda dc, dh, s: (
            dc.rectangle([0, s // 3, s, 2 * s // 3], fill=_rgb_u8("#266778")),
            dc.line([(0, s // 3), (s, s // 3)], fill=_rgb_u8("#dcb44a"), width=5),
            dc.line([(0, 2 * s // 3), (s, 2 * s // 3)], fill=_rgb_u8("#dcb44a"), width=5),
            dh.line([(0, s // 3), (s, s // 3)], fill=210, width=5),
        ),
        "patterns/fleet-born/seve-bleue-batik",
    )

    # 2. `shore_kin` Packaging Tiles: Golden sea-byssus & pandan tally-tag + byssus/bronze seal
    def _d_sk_tally(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        dc.rectangle([8, 8, s - 8, s - 8], fill=_rgb_u8("#c8b07a"), outline=_rgb_u8("#7e3424"), width=7)
        dh.rectangle([8, 8, s - 8, s - 8], fill=152, outline=212, width=7)
        # Woven golden byssus chevron band + 5 Shore-Kin notched tally bars (0 letters!)
        dc.rectangle([18, int(s * 0.20), s - 18, int(s * 0.46)], fill=_rgb_u8("#dcb448"), outline=_rgb_u8("#1e4b58"), width=4)
        dh.rectangle([18, int(s * 0.20), s - 18, int(s * 0.46)], fill=215)
        for ti_x in range(5):
            bx = int(s * (0.20 + 0.15 * ti_x))
            dc.rectangle([bx - 6, int(s * 0.56), bx + 6, int(s * 0.84)], fill=_rgb_u8("#2f6e4d" if ti_x == 2 else "#1e3a46"))
            dh.rectangle([bx - 6, int(s * 0.56), bx + 6, int(s * 0.84)], fill=90)

    tile_lib["sk_pandan_tally_tag"] = _make_painted_tile("sk_pandan_tally_tag", "#c8b07a", 0.62, False, 0.0, _d_sk_tally, "straw.plaited")
    tile_lib["sk_golden_byssus"] = _make_painted_tile(
        "sk_golden_byssus", "#e0b84c", 0.30, False, 0.0,
        lambda dc, dh, s: [
            (dc.line([(0, yk), (s, yk)], fill=_rgb_u8("#f2cf68"), width=5), dh.line([(0, yk), (s, yk)], fill=208, width=5))
            for yk in range(10, s, 20)
        ],
        "cloth.silk.golden_cable",
    )

    # 3. Non-Ferrous Fleet-Born Cargo Material Tiles:
    # Brushed silvery `paktong` (`Cu-Ni-Zn`, metallic=0.95), sawn green `nephrite`, glowing cyan-teal `frost-coral`,
    # iridescent `pearl_nacre`, marbled `ambergris`, alkaline `brucite_soap`, & green-teal `pycnandra_nickel_ash`!
    tile_lib["paktong_ingot_silvery"] = _make_painted_tile(
        "paktong_ingot_silvery", "#d4dce3", 0.22, True, 0.95,
        lambda dc, dh, s: (
            dc.rectangle([14, 14, s - 14, s - 14], outline=_rgb_u8("#eef3f7"), width=6),
            dc.ellipse([s // 2 - 22, s // 2 - 22, s // 2 + 22, s // 2 + 22], outline=_rgb_u8("#b8c3cc"), width=5),
            dh.rectangle([14, 14, s - 14, s - 14], outline=228, width=6),
        ),
        "metal.paktong.brushed",
    )
    tile_lib["sawn_green_nephrite"] = _make_painted_tile(
        "sawn_green_nephrite", "#2f6e4d", 0.21, False, 0.0,
        lambda dc, dh, s: (
            dc.line([(0, s // 3), (s, s // 2)], fill=_rgb_u8("#49926c"), width=6),
            dc.line([(0, 2 * s // 3), (s, s // 2 + 24)], fill=_rgb_u8("#1e4c34"), width=5),
            dh.line([(0, s // 3), (s, s // 2)], fill=175, width=6),
        ),
        "stone.nephrite",
    )
    tile_lib["frost_coral_glow"] = _make_painted_tile(
        "frost_coral_glow", "#6ef4ff", 0.18, False, 0.0,
        lambda dc, dh, s: [
            (dc.ellipse([gx - 18, gy - 18, gx + 18, gy + 18], fill=_rgb_u8("#b8fcff")), dh.ellipse([gx - 18, gy - 18, gx + 18, gy + 18], fill=232))
            for gx, gy in ((58, 58), (156, 68), (112, 128), (68, 180), (168, 174))
        ],
    )
    emissive_tiles["frost_coral_glow"] = (0.30, 0.94, 1.00)

    tile_lib["pelagic_pearl_nacre"] = _make_painted_tile(
        "pelagic_pearl_nacre", "#e4f4f0", 0.16, False, 0.0,
        lambda dc, dh, s: [
            (dc.ellipse([gx - 22, gy - 22, gx + 22, gy + 22], fill=_rgb_u8("#f6fbfa"), outline=_rgb_u8("#b8ddd6"), width=3),
             dh.ellipse([gx - 22, gy - 22, gx + 22, gy + 22], fill=228))
            for gx, gy in ((56, 56), (148, 62), (102, 126), (58, 182), (158, 178))
        ],
        "shell.nacre",
    )
    tile_lib["ambergris_marbled"] = _make_painted_tile(
        "ambergris_marbled", "#8b7960", 0.42, False, 0.0,
        lambda dc, dh, s: (
            dc.ellipse([24, 34, s - 32, s - 28], fill=_rgb_u8("#a89272"), outline=_rgb_u8("#5c4d3b"), width=6),
            dh.ellipse([24, 34, s - 32, s - 28], fill=185, outline=110, width=6),
        ),
    )
    tile_lib["brucite_marine_soap"] = _make_painted_tile(
        "brucite_marine_soap", "#dfe8e4", 0.34, False, 0.0,
        lambda dc, dh, s: (
            dc.rectangle([16, 16, s - 16, s - 16], outline=_rgb_u8("#b8cbc4"), width=5),
            dh.rectangle([16, 16, s - 16, s - 16], outline=198, width=5),
        ),
    )
    tile_lib["pycnandra_nickel_bioash"] = _make_painted_tile(
        "pycnandra_nickel_bioash", "#366858", 0.72, False, 0.0,
        lambda dc, dh, s: [
            (dc.polygon([(gx - 18, gy), (gx, gy - 16), (gx + 20, gy + 4), (gx - 4, gy + 18)], fill=_rgb_u8("#4e8e78")),
             dh.polygon([(gx - 18, gy), (gx, gy - 16), (gx + 20, gy + 4), (gx - 4, gy + 18)], fill=208))
            for gx, gy in ((52, 54), (150, 62), (104, 122), (172, 160), (62, 184))
        ],
    )
    tile_lib["fireclay_refractory"] = _make_painted_tile(
        "fireclay_refractory", "#c8a888", 0.68, False, 0.0,
        lambda dc, dh, s: (
            dc.rectangle([10, 10, s - 10, s - 10], outline=_rgb_u8("#a88668"), width=6),
            dh.rectangle([10, 10, s - 10, s - 10], outline=175, width=6),
        ),
    )
    tile_lib["catechu_cordage"] = _make_painted_tile(
        "catechu_cordage", "#7e3424", 0.70, False, 0.0,
        lambda dc, dh, s: [
            (dc.line([(0, yk), (s, yk)], fill=_rgb_u8("#9c4430"), width=6), dh.line([(0, yk), (s, yk)], fill=195, width=6))
            for yk in range(14, s, 26)
        ],
        "fibre.rope.twist",
    )
    tile_lib["whalebone_carved"] = _make_painted_tile(
        "whalebone_carved", "#eae2ce", 0.34, False, 0.0,
        lambda dc, dh, s: (
            dc.line([(0, s // 2), (s, s // 2)], fill=_rgb_u8("#cfc4ac"), width=4),
            dh.line([(0, s // 2), (s, s // 2)], fill=165, width=4),
        ),
        "bone.ivory",
    )
    return emissive_tiles


# ===========================================================================================================
# 2. 1K JPEG-Q95 PBR GLB EXPORTER & NON-DESTRUCTIVE `cultural_packaging_kit.glb` APPENDER
# ===========================================================================================================

def _encode_jpg_q95(arr01: np.ndarray, subsampling: int = 1, target_wh: Optional[Tuple[int, int]] = None) -> bytes:
    u8 = np.clip(arr01 * 255.0 + 0.5, 0.0, 255.0).astype(np.uint8)
    im = Image.fromarray(u8, mode="RGB")
    if target_wh is not None and im.size != target_wh:
        im = im.resize(target_wh, Image.Resampling.LANCZOS)
    buf = io.BytesIO()
    im.save(buf, format="JPEG", quality=95, subsampling=subsampling, optimize=True)
    return buf.getvalue()


def _pack_tile_sheet_jpeg(
    tile_names: List[str],
    tile_lib: Dict[str, TC.TileData],
    mat_name: str,
    force_1k_cargo: bool = False,
    emissive_tiles: Optional[Dict[str, Tuple[float, float, float]]] = None,
) -> Tuple[bytes, bytes, bytes, Optional[bytes], Dict[str, Tuple[str, int, int, int, int]]]:
    k = len(tile_names)
    cols = max(1, int(math.ceil(math.sqrt(k))))
    rows = max(1, int(math.ceil(k / float(cols))))
    w_px, h_px = cols * TC.TILE_CELL, rows * TC.TILE_CELL
    alb = np.zeros((h_px, w_px, 3), dtype=np.float32)
    orm = np.zeros((h_px, w_px, 3), dtype=np.float32)
    orm[..., 0] = 1.0
    orm[..., 1] = 0.75
    orm[..., 2] = 0.92 if mat_name == "mat_metallic" else 0.0
    nrm = np.dstack([np.full((h_px, w_px), 0.5, np.float32), np.full((h_px, w_px), 0.5, np.float32), np.ones((h_px, w_px), np.float32)])
    has_em = bool(emissive_tiles and any(tn in emissive_tiles for tn in tile_names))
    em = np.zeros((h_px, w_px, 3), dtype=np.float32) if has_em else None

    uv_map: Dict[str, Tuple[str, int, int, int, int]] = {}
    ix = (np.arange(TC.TILE_CELL) - TC.TILE_GUTTER) % TC.TILE_CORE
    iy = (np.arange(TC.TILE_CELL) - TC.TILE_GUTTER) % TC.TILE_CORE
    for idx_t, tname in enumerate(tile_names):
        cx, cy = idx_t % cols, idx_t // cols
        x0, y0 = cx * TC.TILE_CELL, cy * TC.TILE_CELL
        td = tile_lib[tname]
        alb_cell = td.alb[np.ix_(iy, ix)]
        alb[y0:y0 + TC.TILE_CELL, x0:x0 + TC.TILE_CELL] = alb_cell
        orm[y0:y0 + TC.TILE_CELL, x0:x0 + TC.TILE_CELL] = td.orm[np.ix_(iy, ix)]
        nrm[y0:y0 + TC.TILE_CELL, x0:x0 + TC.TILE_CELL] = td.nrm[np.ix_(iy, ix)]
        if em is not None and emissive_tiles and tname in emissive_tiles:
            ec = np.asarray(emissive_tiles[tname], dtype=np.float32)
            em[y0:y0 + TC.TILE_CELL, x0:x0 + TC.TILE_CELL] = np.clip(alb_cell * ec[None, None, :], 0.0, 1.0)
        uv_map[tname] = (mat_name, cx, cy, w_px, h_px)

    alb_wh = (1024, 1024) if force_1k_cargo else None
    orm_wh = (512, 512) if force_1k_cargo else None
    em_bytes = _encode_jpg_q95(em, 1, alb_wh) if em is not None else None
    return _encode_jpg_q95(alb, 1, alb_wh), _encode_jpg_q95(orm, 0, orm_wh), _encode_jpg_q95(nrm, 1, alb_wh), em_bytes, uv_map


def export_cargo_glb_1k_pbr(
    out_path: Path,
    prop_name: str,
    mb: TC.PropMeshBuilder,
    sockets: List[TC.SocketSpec],
    tile_lib: Dict[str, TC.TileData],
    emissive_tiles: Dict[str, Tuple[float, float, float]],
) -> Tuple[int, int, np.ndarray, np.ndarray]:
    used_tiles = sorted(mb._pos.keys())
    diel_tiles = [t for t in used_tiles if not tile_lib[t].is_metal]
    met_tiles = [t for t in used_tiles if tile_lib[t].is_metal]

    uv_map: Dict[str, Tuple[str, int, int, int, int]] = {}
    tex_packs: List[Tuple[str, bool, bytes, bytes, bytes, Optional[bytes]]] = []
    if diel_tiles:
        ab, ob, nb, eb, md = _pack_tile_sheet_jpeg(diel_tiles, tile_lib, "mat_dielectric", force_1k_cargo=True, emissive_tiles=emissive_tiles)
        uv_map.update(md)
        tex_packs.append(("mat_dielectric", False, ab, ob, nb, eb))
    if met_tiles:
        ab, ob, nb, eb, mm_u = _pack_tile_sheet_jpeg(met_tiles, tile_lib, "mat_metallic", force_1k_cargo=True, emissive_tiles=emissive_tiles)
        uv_map.update(mm_u)
        tex_packs.append(("mat_metallic", True, ab, ob, nb, eb))

    prims = mb.compile_primitives(uv_map)

    bin_chunks: List[bytes] = []
    bvs: List[Dict[str, Any]] = []
    accs: List[Dict[str, Any]] = []
    byte_offset = 0

    def _append_bv(raw: bytes, target: Optional[int] = None) -> int:
        nonlocal byte_offset
        pad = (4 - (len(raw) % 4)) % 4
        bv_idx = len(bvs)
        ent: Dict[str, Any] = {"buffer": 0, "byteOffset": byte_offset, "byteLength": len(raw)}
        if target is not None:
            ent["target"] = target
        bvs.append(ent)
        bin_chunks.append(raw + (b"\x00" * pad))
        byte_offset += len(raw) + pad
        return bv_idx

    def _append_acc(arr: np.ndarray, ctype: int, atype: str, target: Optional[int], minmax: bool = False) -> int:
        bv = _append_bv(np.ascontiguousarray(arr).tobytes(), target=target)
        a: Dict[str, Any] = {"bufferView": bv, "byteOffset": 0, "componentType": ctype, "count": int(len(arr)), "type": atype}
        if minmax:
            a["min"] = [float(x) for x in arr.min(axis=0)]
            a["max"] = [float(x) for x in arr.max(axis=0)]
        ai = len(accs)
        accs.append(a)
        return ai

    images: List[Dict[str, Any]] = []
    textures: List[Dict[str, Any]] = []
    materials: List[Dict[str, Any]] = []
    samplers = [{"magFilter": 9729, "minFilter": 9987, "wrapS": 33071, "wrapT": 33071}]

    for mat_name, is_metal, alb_b, orm_b, nrm_b, em_b in tex_packs:
        tb = len(textures)
        for sfx, raw_b in (("albedo", alb_b), ("orm", orm_b), ("normal", nrm_b)):
            bv_i = _append_bv(raw_b, None)
            im_i = len(images)
            images.append({"name": f"{mat_name}_{sfx}", "bufferView": bv_i, "mimeType": "image/jpeg"})
            textures.append({"sampler": 0, "source": im_i})
        mat_obj: Dict[str, Any] = {
            "name": mat_name,
            "pbrMetallicRoughness": {
                "baseColorFactor": [1.0, 1.0, 1.0, 1.0],
                "baseColorTexture": {"index": tb + 0},
                "metallicFactor": 1.0 if is_metal else 0.0,
                "roughnessFactor": 1.0,
                "metallicRoughnessTexture": {"index": tb + 1},
            },
            "normalTexture": {"index": tb + 2, "scale": 1.0},
            "occlusionTexture": {"index": tb + 1, "strength": 0.88},
            "doubleSided": False,
        }
        if em_b is not None:
            bv_e = _append_bv(em_b, None)
            im_e = len(images)
            images.append({"name": f"{mat_name}_emissive", "bufferView": bv_e, "mimeType": "image/jpeg"})
            tx_e = len(textures)
            textures.append({"sampler": 0, "source": im_e})
            mat_obj["emissiveTexture"] = {"index": tx_e}
            mat_obj["emissiveFactor"] = [2.4, 2.4, 2.4]
        materials.append(mat_obj)
    mat_idx_map = {m["name"]: i for i, m in enumerate(materials)}

    g_prims = []
    all_pts = []
    total_tris = 0
    for p in prims:
        pos = p["pos"]
        idx = p["idx"]
        all_pts.append(pos)
        total_tris += len(idx) // 3
        g_prims.append({
            "attributes": {
                "POSITION": _append_acc(pos, 5126, "VEC3", 34962, minmax=True),
                "NORMAL": _append_acc(p["nrm"], 5126, "VEC3", 34962),
                "TANGENT": _append_acc(p["tan"], 5126, "VEC4", 34962),
                "TEXCOORD_0": _append_acc(p["uv"], 5126, "VEC2", 34962),
            },
            "indices": _append_acc(idx.astype(np.uint16), 5123, "SCALAR", 34963) if len(pos) <= 65535 else _append_acc(idx.astype(np.uint32), 5125, "SCALAR", 34963),
            "material": mat_idx_map[p["material"]],
            "mode": 4,
        })

    nodes: List[Dict[str, Any]] = [{"name": prop_name, "mesh": 0}]
    child_indices = []
    for sk in sockets:
        ci = len(nodes)
        child_indices.append(ci)
        nodes.append({
            "name": sk.name,
            "translation": [round(float(v), 5) for v in sk.pos],
            "rotation": TC._socket_quat_from_normal(sk.normal, sk.up_hint),
        })
    if child_indices:
        nodes[0]["children"] = child_indices

    gltf_dict = {
        "asset": {"version": "2.0", "generator": "build_fleetborn_trade_cargo.py"},
        "scene": 0,
        "scenes": [{"name": prop_name, "nodes": [0]}],
        "nodes": nodes,
        "meshes": [{"name": f"{prop_name}_mesh", "primitives": g_prims}],
        "materials": materials,
        "textures": textures,
        "images": images,
        "samplers": samplers,
        "accessors": accs,
        "bufferViews": bvs,
        "buffers": [{"byteLength": byte_offset}],
    }
    js = json.dumps(gltf_dict, separators=(",", ":"), allow_nan=False).encode("utf-8")
    js += b" " * ((-len(js)) % 4)
    bin_blob = b"".join(bin_chunks)
    total_len = 28 + len(js) + len(bin_blob)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_bytes(
        struct.pack("<III", 0x46546C67, 2, total_len)
        + struct.pack("<II", len(js), 0x4E4F534A) + js
        + struct.pack("<II", len(bin_blob), 0x004E4942) + bin_blob
    )
    assert_glb_100pct_pbr(out_path)
    p_cat = np.vstack(all_pts)
    return total_tris, total_len, p_cat.min(axis=0), p_cat.max(axis=0)


def _make_cargo_sockets(
    front_xyz: Tuple[float, float, float],
    top_xyz: Tuple[float, float, float],
    tie_xyz: Tuple[float, float, float],
) -> List[TC.SocketSpec]:
    base = list(TC._std_sockets(front_xyz=front_xyz, top_xyz=top_xyz, tie_xyz=tie_xyz, include_short_aliases=True))
    by_nm = {s.name: s for s in base}
    f_sk = by_nm["Socket_Emblem_Front"]
    t_sk = by_nm["Socket_Seal_Top"]
    c_sk = by_nm["Socket_Flourish_Tie"]
    base.extend([
        TC.SocketSpec("Socket_ShippingTag", tuple(f_sk.pos.tolist()), tuple(f_sk.normal.tolist()), tuple(f_sk.up_hint.tolist()), True),
        TC.SocketSpec("Socket_CultureSeal", tuple(t_sk.pos.tolist()), tuple(t_sk.normal.tolist()), tuple(t_sk.up_hint.tolist()), True),
        TC.SocketSpec("Socket_TrimCloth", tuple(c_sk.pos.tolist()), tuple(c_sk.normal.tolist()), tuple(c_sk.up_hint.tolist()), True),
    ])
    return base


# ===========================================================================================================
# 3. BUILD 2 PACKAGING TRIADS (`cflit_qbon`, `shore_kin`) & APPEND TO `cultural_packaging_kit.glb` (`41 -> 43`)
# ===========================================================================================================

def build_fleetborn_packaging_triads() -> List[Tuple[str, TC.PropMeshBuilder, TC.PropMeshBuilder, TC.PropMeshBuilder]]:
    triads = []

    # 1. `cflit_qbon`: Interlocked 3-ring paktong & nephrite emblem + knotted catechu token seal + porpoise-fluke flourish
    m_tag = TC.PropMeshBuilder("Tag_cflit_qbon")
    oct_fb = [(0.056 * math.cos(k * TAU / 8.0 + math.pi / 8.0), 0.048 * math.sin(k * TAU / 8.0 + math.pi / 8.0)) for k in range(8)]
    m_tag.add_polygon_extrusion("fb_three_ring_plaque", oct_fb, -0.001, 0.009, bevel=0.002)
    m_tag.add_torus("paktong_ingot_silvery", 0.018, 0.0036, n_maj=10, n_min=4, axis="z", offset=(-0.019, 0.004, 0.011))
    m_tag.add_torus("sawn_green_nephrite", 0.018, 0.0038, n_maj=10, n_min=4, axis="z", offset=(0.0, 0.004, 0.012))
    m_tag.add_torus("paktong_ingot_silvery", 0.018, 0.0036, n_maj=10, n_min=4, axis="z", offset=(0.019, 0.004, 0.011))

    m_seal = TC.PropMeshBuilder("Seal_cflit_qbon")
    disc_fb = [(0.045 * math.cos(k * TAU / 12.0), 0.045 * math.sin(k * TAU / 12.0)) for k in range(12)]
    m_seal.add_polygon_extrusion("fb_catechu_token_seal", disc_fb, -0.001, 0.008, bevel=0.002)
    m_seal.add_torus("paktong_ingot_silvery", 0.032, 0.0038, n_maj=10, n_min=4, axis="z", offset=(0.0, 0.0, 0.010))
    m_seal.add_cylinder("sawn_green_nephrite", 0.015, 0.013, 0.006, n_seg=10, axis="z", center=(0.0, 0.0, 0.011))

    m_cloth = TC.PropMeshBuilder("Cloth_cflit_qbon")
    m_cloth.add_torus("paktong_ingot_silvery", 0.014, 0.0042, n_maj=10, n_min=4, axis="z", offset=(0.0, 0.028, 0.008))
    # Twin `seve-bleue` ribbons terminating in diverging carved whalebone/paktong porpoise-fluke lobes!
    for sx, rot_a in ((-0.015, 0.24), (0.015, -0.24)):
        m_cloth.add_trapezoid_prism("fb_seve_bleue_batik", (0.016, 0.005), (0.024, 0.006), 0.046, center=(sx, -0.002, 0.011), rot=rot_z(rot_a))
        m_cloth.add_ellipsoid("whalebone_carved", (0.018, 0.009, 0.005), center=(sx * 1.65, -0.028, 0.012), n_seg=10, n_rings=4, rot=rot_z(rot_a * 1.8))
    triads.append(("cflit_qbon", m_tag, m_seal, m_cloth))

    # 2. `shore_kin`: Golden sea-byssus & pandan tally-tag + byssus/bronze seal + golden byssus skein flourish
    m_tag = TC.PropMeshBuilder("Tag_shore_kin")
    sk_pts = [(-0.048, 0.052), (0.048, 0.052), (0.054, -0.012), (0.0, -0.056), (-0.054, -0.012)]
    m_tag.add_polygon_extrusion("sk_pandan_tally_tag", sk_pts, -0.001, 0.009, bevel=0.002)
    m_tag.add_torus("paktong_ingot_silvery", 0.012, 0.0035, n_maj=9, n_min=4, axis="z", offset=(0.0, 0.036, 0.011))

    m_seal = TC.PropMeshBuilder("Seal_shore_kin")
    sk_disc = [(0.044 * math.cos(k * TAU / 12.0), 0.044 * math.sin(k * TAU / 12.0)) for k in range(12)]
    m_seal.add_polygon_extrusion("sk_golden_byssus", sk_disc, -0.001, 0.008, bevel=0.002)
    m_seal.add_torus("cast_bronze", 0.033, 0.0038, n_maj=10, n_min=4, axis="z", offset=(0.0, 0.0, 0.010))
    m_seal.add_cylinder("paktong_ingot_silvery", 0.015, 0.013, 0.006, n_seg=10, axis="z", center=(0.0, 0.0, 0.011))

    m_cloth = TC.PropMeshBuilder("Cloth_shore_kin")
    m_cloth.add_torus("cast_bronze", 0.014, 0.0042, n_maj=10, n_min=4, axis="z", offset=(0.0, 0.028, 0.008))
    for sx, rot_a in ((-0.014, 0.16), (0.014, -0.16)):
        m_cloth.add_trapezoid_prism("sk_golden_byssus", (0.017, 0.005), (0.023, 0.006), 0.052, center=(sx, -0.006, 0.011), rot=rot_z(rot_a))
    triads.append(("shore_kin", m_tag, m_seal, m_cloth))

    return triads


def append_triads_to_packaging_kit(
    kit_path: Path,
    triads: List[Tuple[str, TC.PropMeshBuilder, TC.PropMeshBuilder, TC.PropMeshBuilder]],
    tile_lib: Dict[str, TC.TileData],
) -> Tuple[int, int, int]:
    """Non-destructively appends `cflit_qbon` & `shore_kin` triads onto `cultural_packaging_kit.glb` (`41 -> 43`)."""
    assert kit_path.is_file(), f"Missing {kit_path}"
    j_old, b_old = glbio.read_glb(kit_path.read_bytes())

    owned_node_names = set()
    for cid, _, _, _ in triads:
        for pfx in ("Emblem_", "Seal_", "Flourish_", "Tag_", "Cloth_"):
            owned_node_names.add(f"{pfx}{cid}")

    new_bvs: List[Dict[str, Any]] = []
    new_blobs: List[bytes] = []
    img_bv_set = {im["bufferView"]: im for im in j_old.get("images", []) if "bufferView" in im}
    for old_bvi, bv in enumerate(j_old.get("bufferViews", [])):
        raw = bytes(b_old[bv.get("byteOffset", 0):bv.get("byteOffset", 0) + bv["byteLength"]])
        if old_bvi in img_bv_set:
            im_obj = img_bv_set[old_bvi]
            if raw[:2] != b"\xff\xd8":
                pil_im = Image.open(io.BytesIO(raw)).convert("RGB")
                buf = io.BytesIO()
                pil_im.save(buf, format="JPEG", quality=95, subsampling=0, optimize=True)
                raw = buf.getvalue()
            im_obj["mimeType"] = "image/jpeg"
        nbv: Dict[str, Any] = {"buffer": 0, "byteOffset": 0, "byteLength": len(raw)}
        if "target" in bv:
            nbv["target"] = bv["target"]
        if "byteStride" in bv:
            nbv["byteStride"] = bv["byteStride"]
        new_bvs.append(nbv)
        new_blobs.append(raw)

    kept_scene_nodes = [
        ni for ni in j_old["scenes"][0]["nodes"]
        if j_old["nodes"][ni].get("name", "") not in owned_node_names
    ]
    kept_materials = [m for m in j_old.get("materials", []) if not m.get("name", "").startswith("mat_fb1_")]
    j_old["materials"] = kept_materials

    used_tiles = sorted({t for _, bt, bs, bc in triads for mb in (bt, bs, bc) for t in mb._pos.keys()})
    diel_t = [t for t in used_tiles if not tile_lib[t].is_metal]
    met_t = [t for t in used_tiles if tile_lib[t].is_metal]

    uv_map: Dict[str, Tuple[str, int, int, int, int]] = {}
    mat_idx_by_name: Dict[str, int] = {}

    def _add_kit_mat(mname: str, is_met: bool, tlist: List[str]) -> None:
        ab, ob, nb, _, mp = _pack_tile_sheet_jpeg(tlist, tile_lib, "mat_metallic" if is_met else "mat_dielectric", force_1k_cargo=False)
        for k_t, (_, cx, cy, wp, hp) in mp.items():
            uv_map[k_t] = (mname, cx, cy, wp, hp)
        tb = len(j_old["textures"])
        for sfx, rb in (("albedo", ab), ("orm", ob), ("normal", nb)):
            bvi = len(new_bvs)
            new_bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(rb)})
            new_blobs.append(rb)
            imi = len(j_old["images"])
            j_old["images"].append({"name": f"{mname}_{sfx}", "bufferView": bvi, "mimeType": "image/jpeg"})
            j_old["textures"].append({"sampler": 0, "source": imi})
        mi = len(j_old["materials"])
        j_old["materials"].append({
            "name": mname,
            "pbrMetallicRoughness": {
                "baseColorFactor": [1.0, 1.0, 1.0, 1.0],
                "baseColorTexture": {"index": tb + 0},
                "metallicFactor": 1.0 if is_met else 0.0,
                "roughnessFactor": 1.0,
                "metallicRoughnessTexture": {"index": tb + 1},
            },
            "normalTexture": {"index": tb + 2, "scale": 1.0},
            "occlusionTexture": {"index": tb + 1, "strength": 0.88},
            "doubleSided": False,
        })
        mat_idx_by_name[mname] = mi

    if diel_t:
        _add_kit_mat("mat_fb1_diel", False, diel_t)
    if met_t:
        _add_kit_mat("mat_fb1_met", True, met_t)

    def _put_acc(arr: np.ndarray, ctype: int, atype: str, target: int, minmax: bool = False) -> int:
        raw = np.ascontiguousarray(arr).tobytes()
        bvi = len(new_bvs)
        new_bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw), "target": target})
        new_blobs.append(raw)
        a_obj: Dict[str, Any] = {"bufferView": bvi, "byteOffset": 0, "componentType": ctype, "count": int(len(arr)), "type": atype}
        if minmax:
            a_obj["min"] = [float(x) for x in arr.min(axis=0)]
            a_obj["max"] = [float(x) for x in arr.max(axis=0)]
        ai = len(j_old["accessors"])
        j_old["accessors"].append(a_obj)
        return ai

    def _compile_kit_mesh(mname: str, mb: TC.PropMeshBuilder) -> Tuple[int, int]:
        prims = mb.compile_primitives(uv_map)
        g_prims = []
        tris = 0
        for p in prims:
            pos = p["pos"]
            idx = p["idx"]
            tris += len(idx) // 3
            g_prims.append({
                "attributes": {
                    "POSITION": _put_acc(pos, 5126, "VEC3", 34962, minmax=True),
                    "NORMAL": _put_acc(p["nrm"], 5126, "VEC3", 34962),
                    "TANGENT": _put_acc(p["tan"], 5126, "VEC4", 34962),
                    "TEXCOORD_0": _put_acc(p["uv"], 5126, "VEC2", 34962),
                },
                "indices": _put_acc(idx.astype(np.uint16), 5123, "SCALAR", 34963),
                "material": mat_idx_by_name[p["material"]],
                "mode": 4,
            })
        mi = len(j_old["meshes"])
        j_old["meshes"].append({"name": f"{mname}_mesh", "primitives": g_prims})
        return mi, tris

    added_nodes = 0
    for cid, mb_tag, mb_seal, mb_cloth in triads:
        mi_tag, tr_tag = _compile_kit_mesh(f"Tag_{cid}", mb_tag)
        mi_seal, tr_seal = _compile_kit_mesh(f"Seal_{cid}", mb_seal)
        mi_cloth, tr_cloth = _compile_kit_mesh(f"Cloth_{cid}", mb_cloth)
        for nm_t, tr_c in ((f"Tag_{cid}", tr_tag), (f"Seal_{cid}", tr_seal), (f"Cloth_{cid}", tr_cloth)):
            assert 36 <= tr_c <= 360, f"{nm_t}: tri count {tr_c} outside [36, 360]"
        for n_name, m_idx in (
            (f"Emblem_{cid}", mi_tag),
            (f"Seal_{cid}", mi_seal),
            (f"Flourish_{cid}", mi_cloth),
            (f"Tag_{cid}", mi_tag),
            (f"Cloth_{cid}", mi_cloth),
        ):
            ni = len(j_old["nodes"])
            j_old["nodes"].append({"name": n_name, "mesh": m_idx})
            kept_scene_nodes.append(ni)
            added_nodes += 1

    j_old["scenes"][0]["nodes"] = kept_scene_nodes

    off = 0
    packed: List[bytes] = []
    for i, raw in enumerate(new_blobs):
        pad = (-off) % 4
        if pad:
            packed.append(b"\x00" * pad)
            off += pad
        new_bvs[i]["byteOffset"] = off
        new_bvs[i]["byteLength"] = len(raw)
        packed.append(raw)
        off += len(raw)
    tail_pad = (-off) % 4
    if tail_pad:
        packed.append(b"\x00" * tail_pad)
        off += tail_pad
    bin_final = b"".join(packed)

    j_old["bufferViews"] = new_bvs
    j_old["buffers"] = [{"byteLength": len(bin_final)}]
    js = json.dumps(j_old, separators=(",", ":"), allow_nan=False).encode("utf-8")
    js += b" " * ((-len(js)) % 4)
    kit_path.write_bytes(
        struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(bin_final))
        + struct.pack("<II", len(js), 0x4E4F534A) + js
        + struct.pack("<II", len(bin_final), 0x004E4942) + bin_final
    )
    assert_glb_100pct_pbr(kit_path)

    root_names = [j_old["nodes"][ni].get("name", "") for ni in kept_scene_nodes]
    distinct_cults = set()
    for rn in root_names:
        if rn.startswith("Emblem_"):
            distinct_cults.add(rn[len("Emblem_"):])
        elif rn.startswith("Tag_"):
            distinct_cults.add(rn[len("Tag_"):])
    return len(kept_scene_nodes), added_nodes, len(distinct_cults)


# ===========================================================================================================
# 4. BUILD ALL 5 GROUNDED 1K PBR FLEET-BORN & SHORE-KIN TRADE CARGO `.glb` PROPS (`min_y == 0.0000`)
# ===========================================================================================================

def build_5_fleetborn_cargo_props(
    tile_lib: Dict[str, TC.TileData],
    emissive_tiles: Dict[str, Tuple[float, float, float]],
) -> List[Tuple[str, int, np.ndarray, np.ndarray]]:
    OUT_TRADE_DIR.mkdir(parents=True, exist_ok=True)
    specs: List[Tuple[str, Tuple[float, float, float], TC.PropMeshBuilder, List[TC.SocketSpec]]] = []

    # 1. `paktong_ingot_nephrite_cradle.glb` (`0.54 x 0.40 x 0.34 m`, `273.4 t` planetary `paktong` export!)
    m = TC.PropMeshBuilder("paktong_ingot_nephrite_cradle")
    for sz in (-0.145, 0.145):
        m.add_box("sawn_green_nephrite", (0.52, 0.052, 0.068), center=(0.0, 0.026, sz))
    for sx in (-0.215, 0.215):
        m.add_box("hardwood_dark", (0.054, 0.048, 0.38), center=(sx, 0.065, 0.0))
        m.add_torus("catechu_cordage", 0.155, 0.012, n_maj=16, n_min=5, axis="x", scale_xz=(0.86, 1.04), offset=(sx * 0.72, 0.175, 0.0))
    # Pyramid stack of 5 heavy notched silvery `paktong` (`Cu-Ni-Zn`) boat-ingots (3 base + 2 upper)
    for bi_z in (-0.105, 0.0, 0.105):
        m.add_trapezoid_prism("paktong_ingot_silvery", (0.44, 0.082), (0.39, 0.068), 0.082, center=(0.0, 0.128, bi_z))
    for ti_z in (-0.056, 0.056):
        m.add_trapezoid_prism("paktong_ingot_silvery", (0.41, 0.080), (0.36, 0.064), 0.082, center=(0.0, 0.212, ti_z))
    # Top locking sawn-nephrite clamp bar + 3-ring assay plaque
    m.add_box("sawn_green_nephrite", (0.072, 0.036, 0.32), center=(0.0, 0.268, 0.0))
    m.add_box("fb_three_ring_plaque", (0.145, 0.082, 0.015), center=(0.0, 0.135, 0.188))
    sk = m.normalize_to_envelope((0.54, 0.40, 0.34), _make_cargo_sockets(
        front_xyz=(0.0, 0.135, 0.195), top_xyz=(0.0, 0.292, 0.0), tie_xyz=(0.215, 0.225, 0.175),
    ))
    specs.append(("paktong_ingot_nephrite_cradle", (0.54, 0.40, 0.34), m, sk))

    # 2. `frost_coral_brine_carboy.glb` (`0.46 x 0.46 x 0.48 m`, emissive `frost-coral` in `paktong`-caged brine carboy!)
    m = TC.PropMeshBuilder("frost_coral_brine_carboy")
    m.add_cylinder("reed_mat", 0.215, 0.205, 0.135, n_seg=18, center=(0.0, 0.068, 0.0))
    # 6 curved brushed `paktong` cage ribs + upper & lower paktong collar rings
    for hy_r, hr_r in ((0.135, 0.205), (0.325, 0.185)):
        m.add_torus("paktong_ingot_silvery", hr_r, 0.012, n_maj=18, n_min=5, offset=(0.0, hy_r, 0.0))
    for ri_c in range(6):
        ang = ri_c * TAU / 6.0
        ca, sa = math.cos(ang), math.sin(ang)
        m.add_tube("paktong_ingot_silvery", (ca * 0.202, 0.05, sa * 0.202), (ca * 0.182, 0.34, sa * 0.182), 0.011, 0.010, n_seg=8)
    # Thick sea-brine glass carboy + internal glowing cyan-teal `frost-coral` branch (`frost_coral_glow` w/ `emissiveTexture`!)
    m.add_lathe("optical_cyan_glass", [
        (0.0, 0.04), (0.165, 0.06), (0.178, 0.20), (0.155, 0.33), (0.062, 0.41), (0.068, 0.44), (0.0, 0.44),
    ], n_seg=18)
    m.add_tube("frost_coral_glow", (0.0, 0.10, 0.0), (0.01, 0.34, 0.01), 0.034, 0.018, n_seg=10)
    m.add_tube("frost_coral_glow", (0.0, 0.18, 0.0), (0.085, 0.30, 0.045), 0.024, 0.012, n_seg=8)
    m.add_tube("frost_coral_glow", (0.0, 0.20, 0.0), (-0.080, 0.31, -0.040), 0.024, 0.012, n_seg=8)
    m.add_cylinder("sawn_green_nephrite", 0.058, 0.052, 0.036, n_seg=14, center=(0.0, 0.455, 0.0))
    m.add_box("fb_three_ring_plaque", (0.125, 0.082, 0.014), center=(0.0, 0.225, 0.198))
    sk = m.normalize_to_envelope((0.46, 0.46, 0.48), _make_cargo_sockets(
        front_xyz=(0.0, 0.225, 0.206), top_xyz=(0.0, 0.476, 0.0), tie_xyz=(0.155, 0.325, 0.115),
    ))
    specs.append(("frost_coral_brine_carboy", (0.46, 0.46, 0.48), m, sk))

    # 3. `golden_sea_byssus_skein_bale.glb` (`0.52 x 0.40 x 0.38 m`, golden `sea-byssus` hanks & `seve-bleue` batik bolts)
    m = TC.PropMeshBuilder("golden_sea_byssus_skein_bale")
    m.add_box("reed_mat", (0.50, 0.036, 0.38), center=(0.0, 0.018, 0.0))
    # Lower tier: 2 rolled `seve-bleue-batik` cloth bolts
    for bz in (-0.092, 0.092):
        m.add_cylinder("fb_seve_bleue_batik", 0.082, 0.082, 0.46, n_seg=16, axis="x", center=(0.0, 0.112, bz))
    # Upper tier: 3 twisted shimmering golden `sea-byssus` hanks/skeins + kauri press-slats
    for sz_h in (-0.10, 0.0, 0.10):
        m.add_torus("sk_golden_byssus", 0.145, 0.042, n_maj=16, n_min=8, axis="y", scale_xz=(1.35, 0.48), offset=(0.0, 0.245, sz_h))
        m.add_cylinder("fb_seve_bleue_batik", 0.048, 0.048, 0.055, n_seg=12, axis="x", center=(0.0, 0.245, sz_h))
    m.add_box("cedar_warm", (0.48, 0.024, 0.34), center=(0.0, 0.325, 0.0))
    for sx_b in (-0.145, 0.145):
        m.add_torus("catechu_cordage", 0.185, 0.011, n_maj=16, n_min=5, axis="x", scale_xz=(0.94, 1.02), offset=(sx_b, 0.185, 0.0))
        m.add_box("paktong_ingot_silvery", (0.032, 0.018, 0.042), center=(sx_b, 0.342, 0.0))
    m.add_box("sk_pandan_tally_tag", (0.14, 0.085, 0.014), center=(0.0, 0.175, 0.190))
    sk = m.normalize_to_envelope((0.52, 0.40, 0.38), _make_cargo_sockets(
        front_xyz=(0.0, 0.175, 0.196), top_xyz=(0.0, 0.348, 0.0), tie_xyz=(0.145, 0.335, 0.172),
    ))
    specs.append(("golden_sea_byssus_skein_bale", (0.52, 0.40, 0.38), m, sk))

    # 4. `pearl_nacre_ambergris_strongbox.glb` (`0.50 x 0.38 x 0.36 m`, drift-teak & `paktong` pearls / ambergris / marine-soap chest)
    m = TC.PropMeshBuilder("pearl_nacre_ambergris_strongbox")
    m.add_box("hardwood_dark", (0.48, 0.22, 0.36), center=(0.0, 0.11, 0.0))
    for sx in (-0.232, 0.232):
        for sz in (-0.172, 0.172):
            m.add_box("paktong_ingot_silvery", (0.032, 0.226, 0.032), center=(sx, 0.113, sz))
    for sx_s in (-0.13, 0.13):
        m.add_box("paktong_ingot_silvery", (0.026, 0.228, 0.368), center=(sx_s, 0.114, 0.0))
    m.add_box("fb_seve_bleue_batik", (0.44, 0.024, 0.32), center=(0.0, 0.218, 0.0))
    # 3 treasury bays: (-X) iridescent pearl-nacre shells, (0) marbled ambergris nodules, (+X) brucite marine-soap cakes
    for px_o, pz_o in ((-0.155, -0.055), (-0.135, 0.055), (-0.170, 0.015)):
        m.add_ellipsoid("pelagic_pearl_nacre", (0.045, 0.032, 0.042), center=(px_o, 0.248, pz_o), n_seg=12, n_rings=5)
    for ax_o, az_o in ((-0.015, -0.048), (0.018, 0.048)):
        m.add_ellipsoid("ambergris_marbled", (0.052, 0.038, 0.046), center=(ax_o, 0.252, az_o), n_seg=12, n_rings=5)
    for soap_z in (-0.058, 0.058):
        m.add_box("brucite_marine_soap", (0.095, 0.046, 0.088), center=(0.145, 0.248, soap_z))
    # Angled propped teak & paktong lid at rear (`z = -0.14`)
    m.add_box("hardwood_dark", (0.484, 0.032, 0.24), center=(0.0, 0.295, -0.105), rot=rot_x(-0.62))
    m.add_box("sawn_green_nephrite", (0.078, 0.068, 0.022), center=(0.0, 0.135, 0.184))  # Nephrite hasp lock
    sk = m.normalize_to_envelope((0.50, 0.38, 0.36), _make_cargo_sockets(
        front_xyz=(0.0, 0.135, 0.194), top_xyz=(0.0, 0.345, -0.095), tie_xyz=(0.232, 0.225, 0.178),
    ))
    specs.append(("pearl_nacre_ambergris_strongbox", (0.50, 0.38, 0.36), m, sk))

    # 5. `pycnandra_nickel_bioash_cask.glb` (`0.44 x 0.44 x 0.48 m`, fireclay-lined `Pycnandra`/`tealcoppice` nickel bio-ash cask)
    m = TC.PropMeshBuilder("pycnandra_nickel_bioash_cask")
    m.add_lathe("oak_keg", [
        (0.0, 0.0), (0.178, 0.0), (0.212, 0.14), (0.215, 0.28),
        (0.192, 0.44), (0.176, 0.468), (0.155, 0.468), (0.155, 0.415), (0.0, 0.415),
    ], n_seg=18)
    # Non-ferrous `paktong` & marine `cast_bronze` hoops (`0%` iron!) + fireclay refractory rim liner
    for hy_c, hr_c, hmat_c in ((0.075, 0.196, "cast_bronze"), (0.235, 0.216, "paktong_ingot_silvery"), (0.395, 0.198, "cast_bronze")):
        m.add_torus(hmat_c, hr_c, 0.012, n_maj=18, n_min=5, offset=(0.0, hy_c, 0.0))
    m.add_torus("fireclay_refractory", 0.162, 0.016, n_maj=18, n_min=5, offset=(0.0, 0.455, 0.0))
    # Calcined teal-green `Pycnandra`/`tealcoppice` nickel bio-ash mound + roasted `Cu-Zn` ore nodules
    m.add_ellipsoid("pycnandra_nickel_bioash", (0.138, 0.044, 0.138), center=(0.0, 0.438, 0.0), n_seg=14, n_rings=5, flat_bottom=True)
    for ox_n, oz_n in ((-0.052, 0.038), (0.056, -0.034), (0.012, 0.062)):
        m.add_ellipsoid("verdigris_bronze", (0.032, 0.022, 0.028), center=(ox_n, 0.468, oz_n), n_seg=10, n_rings=4)
    m.add_box("sk_pandan_tally_tag", (0.132, 0.086, 0.014), center=(0.0, 0.235, 0.212))
    sk = m.normalize_to_envelope((0.44, 0.44, 0.48), _make_cargo_sockets(
        front_xyz=(0.0, 0.235, 0.218), top_xyz=(0.0, 0.478, 0.0), tie_xyz=(0.145, 0.395, 0.145),
    ))
    specs.append(("pycnandra_nickel_bioash_cask", (0.44, 0.44, 0.48), m, sk))

    results = []
    for cname, target_wdh, mb, sockets in specs:
        out_p = OUT_TRADE_DIR / f"{cname}.glb"
        tris, nbytes, bmin, bmax = export_cargo_glb_1k_pbr(out_p, cname, mb, sockets, tile_lib, emissive_tiles)
        span = bmax - bmin
        assert abs(float(bmin[1])) <= 1e-4, f"{cname}: min_y={bmin[1]} != 0.0000"
        assert 250 <= tris <= 1600, f"{cname}: tris={tris} outside [250, 1600]"
        results.append((cname, tris, bmin, bmax))
        print(
            f"  [CARGO] {cname + '.glb':<42} | {tris:4d} tris | "
            f"{span[0]:.3f}x{span[2]:.3f}x{span[1]:.3f} m | min_y={bmin[1]:+.5f} | {nbytes / 1024.0:.1f} KB"
        )
    return results


def main() -> None:
    print("=== [FB1 Part 3] Building 2 Packaging Triads (`cflit_qbon`, `shore_kin`) + 5 Grounded 1K PBR Trade Cargo Props ===")
    tile_lib = TC.synthesize_tile_library()
    emissive_tiles = register_fleetborn_cargo_tiles(tile_lib)

    triads = build_fleetborn_packaging_triads()
    tot_kit_nodes, added_nodes, n_cults = append_triads_to_packaging_kit(KIT_GLB_PATH, triads, tile_lib)
    print(
        f"  [KIT]   Updated {KIT_GLB_PATH.name}: {tot_kit_nodes} total root Node3Ds "
        f"(+{added_nodes} nodes -> {n_cults} distinct cultures)"
    )
    assert n_cults == 43, f"Expected 43 packaging cultures (41 + 2), got {n_cults}"

    cargo_res = build_5_fleetborn_cargo_props(tile_lib, emissive_tiles)
    assert len(cargo_res) == 5
    print("[OK] All 5 Fleet-Born & Shore-Kin 1K PBR Trade Cargo .glbs & cultural_packaging_kit.glb (43 cultures) passed assert_glb_100pct_pbr!")


if __name__ == "__main__":
    main()
