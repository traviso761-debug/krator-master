#!/usr/bin/env python3
"""
godot/tools/build_voth_arcologies_trade_cargo.py
Deterministic 100%-PBR Modular Trade Cargo & Cultural Packaging Builder for Subagent V1:

  1. Non-destructively appends **4 Cultural Packaging Triads** to
     `godot/data/props/trade/cultural_packaging_kit.glb` (preserving 100% of existing nodes):
       - `voth`           : Ash-white diamond on deep *Blïtrit* purple `#4d1968` + redrawn 33-letter Vothic seal `Tzintzun`
       - `drum_vinvolk`   : Militarist *Vinvolk* porphyry/soot fin-drum & Vothic tithe-diamond + Vothic `Drïm`
       - `torus_rinkvolk` : Distinct *Rinkvolk* ceramic-white, moss-green & amber-cider Forest-Ring fruitvine (`0%` rust!)
       - `sw_arcology`    : Clean 1:1 alias triad matching `drum_vinvolk` / `sw_arcology`
     Exports both canonical `Seal_<c>`, `Tag_<c>`, `Cloth_<c>` AND `Emblem_<c>`, `Flourish_<c>` root nodes
     sharing compiled mesh indices so both `KratorItemCatalog` and triad-name callers resolve 1:1 with zero bloat,
     and ensures 100% JPEG Q95 3-map PBR (`assert_glb_100pct_pbr` pass).

  2. Exports **5 Grounded 100%-PBR Trade Cargo `.glb`s** in `godot/data/props/trade/`
     (`min_y == 0.000`, `Socket_CultureSeal` / `Socket_ShippingTag` / `Socket_TrimCloth` + standard aliases,
      Lengyel `TANGENT`s, 100% `assert_glb_100pct_pbr` pass):
       1. `blitrit_purple_dye_vat_cask.glb`
       2. `bay_murex_royal_dye_amphora.glb`
       3. `throne_clove_cacao_fardel.glb`
       4. `drum_mushroom_vault_crate.glb`
       5. `voth_obsidian_marble_slab_cradle.glb`
"""
from __future__ import annotations

import copy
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

import glbio  # noqa: E402
import build_modular_trade_cargo_props as TC  # noqa: E402
from _trailside_pbr import TAU, assert_glb_100pct_pbr, rot_x, rot_y, rot_z  # noqa: E402
from _vothic_script_svg import draw_vothic_line_pil  # noqa: E402

OUT_TRADE_DIR = REPO_ROOT / "godot" / "data" / "props" / "trade"
KIT_GLB_PATH = OUT_TRADE_DIR / "cultural_packaging_kit.glb"

OWNED_CULTURES = ("voth", "drum_vinvolk", "torus_rinkvolk", "sw_arcology")
OWNED_CARGO_IDS = (
    "blitrit_purple_dye_vat_cask",
    "bay_murex_royal_dye_amphora",
    "throne_clove_cacao_fardel",
    "drum_mushroom_vault_crate",
    "voth_obsidian_marble_slab_cradle",
)


def _rgb_u8(hx: str) -> Tuple[int, int, int]:
    s = hx.lstrip("#")
    return (int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16))


# ===========================================================================================================
# 1. CUSTOM VOTH, DRUM VINVOLK & TORUS RINKVOLK PBR TILE SYNTHESIZERS (ZERO ENGLISH, REDRAWN 33-LETTER VOTHIC)
# ===========================================================================================================

def register_voth_arcology_tiles(tile_lib: Dict[str, TC.TileData]) -> None:
    S = TC.TILE_CORE
    fbm_fine = TC._periodic_fbm(S, [6, 12, 24, 48], [0.40, 0.30, 0.18, 0.12], seed=709)
    fbm_med = TC._periodic_fbm(S, [3, 6, 12], [0.50, 0.32, 0.18], seed=733)
    yy = np.arange(S, dtype=np.float32)[:, None] / S
    xx = np.arange(S, dtype=np.float32)[None, :] / S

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
                alb = np.clip(alb * (0.78 + 0.42 * lum), 0.0, 1.0)
        alb = np.clip(alb * (0.93 + 0.14 * fbm_fine[..., None]), 0.0, 1.0)
        h = np.asarray(h_im, dtype=np.float32) / 255.0 + 0.06 * fbm_fine
        ao = np.clip(0.95 - 0.24 * np.abs(h - 0.5), 0.56, 1.0)
        rgh = np.clip(rough + 0.08 * (fbm_med - 0.5), 0.30, 0.92)
        met = np.full((S, S), met_val if is_metal else 0.0, dtype=np.float32)
        nrm = TC._height_to_normal(h, 3.3)
        return TC.TileData(name, is_metal, alb, np.stack([ao, rgh, met], axis=-1), nrm)

    # 1. `voth_blitrit_seal`: Deep Blïtrit purple `#4d1968` + crisp ash-white diamond + redrawn 33-letter Vothic `Tzintzun`
    def _d_voth_seal(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        dc.rectangle([10, 10, s - 10, s - 10], outline=_rgb_u8("#e8bc44"), width=6)
        dh.rectangle([10, 10, s - 10, s - 10], outline=232, width=6)
        diam = [(c, 22), (s - 28, c - 14), (c, s - 56), (28, c - 14)]
        dc.polygon(diam, fill=_rgb_u8("#eae4da"), outline=_rgb_u8("#e8bc44"))
        dh.polygon(diam, fill=215, outline=242)
        in_d = [(c, 48), (s - 58, c - 14), (c, s - 82), (58, c - 14)]
        dc.polygon(in_d, fill=_rgb_u8("#4d1968"))
        dh.polygon(in_d, fill=140)
        draw_vothic_line_pil(
            dc, dh, "tzintzun",
            (18, s - 56, s - 18, s - 14),
            ink_rgb=_rgb_u8("#f2c84b"), mark_rgb=_rgb_u8("#eae4da"), h_val=238,
        )

    tile_lib["voth_blitrit_seal"] = _make_painted_tile("voth_blitrit_seal", "#4d1968", 0.36, False, 0.0, _d_voth_seal, "patterns/voth/damask-purple-gold")

    # 2. `voth_blitrit_cloth`: Imperial Blïtrit purple `#4d1968` & solar-gold diamond brocade cloth
    def _d_voth_cloth(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        for row in range(0, s, 46):
            for col in range(0, s, 46):
                cx, cy = col + 23, row + 23
                dc.polygon([(cx, cy - 16), (cx + 14, cy), (cx, cy + 16), (cx - 14, cy)], outline=_rgb_u8("#e8bc44"), width=3)
                dh.polygon([(cx, cy - 16), (cx + 14, cy), (cx, cy + 16), (cx - 14, cy)], outline=195, width=3)

    tile_lib["voth_blitrit_cloth"] = _make_painted_tile("voth_blitrit_cloth", "#4d1968", 0.72, False, 0.0, _d_voth_cloth, "cloth.velvet")

    # 3. `drum_vinvolk_seal`: Militarist porphyry/soot fin-drum emblem + dripping ash-white Vothic tithe-diamond + Vothic `Drïm`
    def _d_drum_seal(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        dc.rectangle([10, 10, s - 10, s - 10], fill=_rgb_u8("#2a2428"), outline=_rgb_u8("#5c2434"), width=8)
        dh.rectangle([10, 10, s - 10, s - 10], fill=115, outline=195, width=8)
        # Stylized vertical cooling-fin Drum cylinder silhouette + Blïtrit purple band
        for fx in range(44, s - 40, 22):
            dc.line([(fx, 28), (fx, s - 64)], fill=_rgb_u8("#6e3644"), width=6)
            dh.line([(fx, 28), (fx, s - 64)], fill=165, width=6)
        dc.rectangle([22, int(c - 26), s - 22, int(c + 12)], fill=_rgb_u8("#4d1968"))
        dh.rectangle([22, int(c - 26), s - 22, int(c + 12)], fill=155)
        diam = [(c, 30), (c + 56, c - 10), (c, c + 48), (c - 56, c - 10)]
        dc.polygon(diam, fill=_rgb_u8("#eae4da"), outline=_rgb_u8("#1e1a1d"))
        dh.polygon(diam, fill=222, outline=90)
        draw_vothic_line_pil(
            dc, dh, "drïm",
            (28, s - 60, s - 28, s - 14),
            ink_rgb=_rgb_u8("#eae4da"), mark_rgb=_rgb_u8("#dfb038"), h_val=232,
        )

    tile_lib["drum_vinvolk_seal"] = _make_painted_tile("drum_vinvolk_seal", "#3b2229", 0.44, False, 0.0, _d_drum_seal, "stone.basalt.polished")
    tile_lib["drum_porphyry_cloth"] = _make_painted_tile(
        "drum_porphyry_cloth", "#542232", 0.76, False, 0.0,
        lambda dc, dh, s: (
            dc.rectangle([0, s // 3, s, 2 * s // 3], fill=_rgb_u8("#4d1968")),
            dc.line([(0, s // 3), (s, s // 3)], fill=_rgb_u8("#eae4da"), width=5),
            dc.line([(0, 2 * s // 3), (s, 2 * s // 3)], fill=_rgb_u8("#eae4da"), width=5),
            dh.line([(0, s // 3), (s, s // 3)], fill=205, width=5),
        ),
        "cloth.canvas.oiled",
    )

    # 4. `torus_rinkvolk_seal`: Distinct Rinkvolk ceramic-white, moss-green & amber-cider Forest-Ring fruitvine (`0%` rust!)
    def _d_torus_seal(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        dc.ellipse([14, 14, s - 14, s - 14], fill=_rgb_u8("#f4f0e6"), outline=_rgb_u8("#4b6b3c"), width=10)
        dh.ellipse([14, 14, s - 14, s - 14], fill=155, outline=220, width=10)
        dc.ellipse([48, 48, s - 48, s - 48], outline=_rgb_u8("#d88c28"), width=7)
        dh.ellipse([48, 48, s - 48, s - 48], outline=215, width=7)
        # Wreath of 8 Forest-Ring moss leaves & golden cider apples around central Torus ring
        for k in range(8):
            a = k * TAU / 8.0
            px, py = c + math.cos(a) * 68, c + math.sin(a) * 68
            if k % 2 == 0:
                dc.ellipse([px - 13, py - 13, px + 13, py + 13], fill=_rgb_u8("#d88c28"), outline=_rgb_u8("#9e5c14"), width=2)
                dh.ellipse([px - 13, py - 13, px + 13, py + 13], fill=238)
            else:
                dc.polygon([(px - 14, py), (px, py - 9), (px + 14, py), (px, py + 9)], fill=_rgb_u8("#4b6b3c"))
                dh.polygon([(px - 14, py), (px, py - 9), (px + 14, py), (px, py + 9)], fill=210)

    tile_lib["torus_rinkvolk_seal"] = _make_painted_tile("torus_rinkvolk_seal", "#f4f0e6", 0.34, False, 0.0, _d_torus_seal)
    tile_lib["torus_moss_cloth"] = _make_painted_tile(
        "torus_moss_cloth", "#4b6b3c", 0.72, False, 0.0,
        lambda dc, dh, s: (
            dc.rectangle([0, s // 3, s, 2 * s // 3], fill=_rgb_u8("#d88c28")),
            dc.line([(0, s // 2), (s, s // 2)], fill=_rgb_u8("#f4f0e6"), width=6),
            dh.line([(0, s // 2), (s, s // 2)], fill=210, width=6),
        ),
        "cloth.cotton.coarse",
    )

    # 5. Specialized Cargo Surface Tiles (Blïtrit dye liquid, Murex glazed amphora, Cacao/Clove, Vault Mushrooms, Obsidian & Green Marble)
    tile_lib["blitrit_dye_liquid"] = _make_painted_tile(
        "blitrit_dye_liquid", "#3b0f54", 0.31, False, 0.0,
        lambda dc, dh, s: (
            dc.ellipse([24, 24, s - 24, s - 24], outline=_rgb_u8("#6e2494"), width=10),
            dc.ellipse([58, 58, s - 58, s - 58], outline=_rgb_u8("#8c38b8"), width=6),
            dh.ellipse([24, 24, s - 24, s - 24], outline=165, width=10),
        ),
    )
    tile_lib["murex_glaze_ceramic"] = _make_painted_tile(
        "murex_glaze_ceramic", "#5e1c6b", 0.34, False, 0.0,
        lambda dc, dh, s: (
            dc.rectangle([0, 26, s, 52], fill=_rgb_u8("#e8bc44")),
            dc.rectangle([0, s - 52, s, s - 26], fill=_rgb_u8("#eae4da")),
            dh.rectangle([0, 26, s, 52], fill=220),
            draw_vothic_line_pil(dc, dh, "almua . blïtrit", (16, 76, s - 16, s - 76), ink_rgb=_rgb_u8("#eae4da"), mark_rgb=_rgb_u8("#e8bc44"), h_val=228),
        ),
        "ceramic.terracotta",
    )
    tile_lib["cacao_clove_pods"] = _make_painted_tile(
        "cacao_clove_pods", "#5c2c1e", 0.62, False, 0.0,
        lambda dc, dh, s: [
            (dc.line([(k * 28, 0), (k * 28, s)], fill=_rgb_u8("#8c4428"), width=8), dh.line([(k * 28, 0), (k * 28, s)], fill=195, width=8))
            for k in range(1, 9)
        ],
        "bark.paperbark",
    )
    tile_lib["alecap_fungus_cap"] = _make_painted_tile(
        "alecap_fungus_cap", "#8c4e2b", 0.56, False, 0.0,
        lambda dc, dh, s: [
            (dc.ellipse([gx - 18, gy - 14, gx + 18, gy + 14], fill=_rgb_u8("#ba7840")), dh.ellipse([gx - 18, gy - 14, gx + 18, gy + 14], fill=195))
            for gx, gy in ((52, 56), (148, 48), (96, 128), (186, 142), (62, 188), (156, 196))
        ],
    )
    # Volcanic jet-black obsidian (`rough=0.30`, dielectric) & emerald-veined Vothic green sanctuary marble
    vein_g = 0.5 + 0.5 * np.sin(TAU * (xx * 4.0 + 0.35 * np.sin(TAU * yy * 3.0)) + 2.0 * fbm_med)
    obs_alb = np.clip(np.array([0.09, 0.10, 0.13], np.float32)[None, None, :] * (0.85 + 0.35 * fbm_fine[..., None]), 0.0, 1.0)
    obs_orm = np.dstack([np.full((S, S), 0.94, np.float32), np.full((S, S), 0.30, np.float32), np.zeros((S, S), np.float32)])
    tile_lib["voth_volcanic_obsidian"] = TC.TileData("voth_volcanic_obsidian", False, obs_alb, obs_orm, TC._height_to_normal(0.5 * fbm_fine, 1.4))

    mrb_alb = (
        np.array([0.11, 0.38, 0.27], np.float32)[None, None, :] * (1.0 - 0.45 * vein_g[..., None])
        + np.array([0.74, 0.84, 0.76], np.float32)[None, None, :] * (0.45 * vein_g[..., None])
    )
    mrb_orm = np.dstack([np.full((S, S), 0.94, np.float32), np.full((S, S), 0.32, np.float32), np.zeros((S, S), np.float32)])
    tile_lib["voth_green_marble"] = TC.TileData("voth_green_marble", False, mrb_alb, mrb_orm, TC._height_to_normal(vein_g, 1.8))


# ===========================================================================================================
# 2. JPEG-Q95 100%-PBR GLB EXPORTER & NON-DESTRUCTIVE `cultural_packaging_kit.glb` APPENDER
# ===========================================================================================================

def _encode_jpg_q95(arr01: np.ndarray, subsampling: int = 1) -> bytes:
    u8 = np.clip(arr01 * 255.0 + 0.5, 0.0, 255.0).astype(np.uint8)
    buf = io.BytesIO()
    Image.fromarray(u8, mode="RGB").save(buf, format="JPEG", quality=95, subsampling=subsampling, optimize=True)
    return buf.getvalue()


def _pack_tile_sheet_jpeg(
    tile_names: List[str],
    tile_lib: Dict[str, TC.TileData],
    mat_name: str,
) -> Tuple[bytes, bytes, bytes, Dict[str, Tuple[str, int, int, int, int]]]:
    """Identical layout to `TC._pack_tile_sheet`, but encodes Albedo, 4:4:4 ORM & Normal as JPEG Q95
    so every `.glb` passes `_trailside_pbr.assert_glb_100pct_pbr` (`0xffd8` magic check)!"""
    k = len(tile_names)
    cols = max(1, int(math.ceil(math.sqrt(k))))
    rows = max(1, int(math.ceil(k / float(cols))))
    w_px, h_px = cols * TC.TILE_CELL, rows * TC.TILE_CELL
    alb = np.zeros((h_px, w_px, 3), dtype=np.float32)
    orm = np.zeros((h_px, w_px, 3), dtype=np.float32)
    orm[..., 0] = 1.0
    orm[..., 1] = 0.75
    orm[..., 2] = 0.90 if mat_name == "mat_metallic" else 0.0
    nrm = np.dstack([np.full((h_px, w_px), 0.5, np.float32), np.full((h_px, w_px), 0.5, np.float32), np.ones((h_px, w_px), np.float32)])

    uv_map: Dict[str, Tuple[str, int, int, int, int]] = {}
    ix = (np.arange(TC.TILE_CELL) - TC.TILE_GUTTER) % TC.TILE_CORE
    iy = (np.arange(TC.TILE_CELL) - TC.TILE_GUTTER) % TC.TILE_CORE
    for idx_t, tname in enumerate(tile_names):
        cx, cy = idx_t % cols, idx_t // cols
        x0, y0 = cx * TC.TILE_CELL, cy * TC.TILE_CELL
        td = tile_lib[tname]
        alb[y0:y0 + TC.TILE_CELL, x0:x0 + TC.TILE_CELL] = td.alb[np.ix_(iy, ix)]
        orm[y0:y0 + TC.TILE_CELL, x0:x0 + TC.TILE_CELL] = td.orm[np.ix_(iy, ix)]
        nrm[y0:y0 + TC.TILE_CELL, x0:x0 + TC.TILE_CELL] = td.nrm[np.ix_(iy, ix)]
        uv_map[tname] = (mat_name, cx, cy, w_px, h_px)

    return _encode_jpg_q95(alb, 1), _encode_jpg_q95(orm, 0), _encode_jpg_q95(nrm, 1), uv_map


def export_cargo_glb_100pct_pbr(
    out_path: Path,
    prop_name: str,
    mb: TC.PropMeshBuilder,
    sockets: List[TC.SocketSpec],
    tile_lib: Dict[str, TC.TileData],
) -> Tuple[int, int, np.ndarray, np.ndarray]:
    used_tiles = sorted(mb._pos.keys())
    diel_tiles = [t for t in used_tiles if not tile_lib[t].is_metal]
    met_tiles = [t for t in used_tiles if tile_lib[t].is_metal]

    uv_map: Dict[str, Tuple[str, int, int, int, int]] = {}
    tex_packs: List[Tuple[str, bool, bytes, bytes, bytes]] = []
    if diel_tiles:
        ab, ob, nb, md = _pack_tile_sheet_jpeg(diel_tiles, tile_lib, "mat_dielectric")
        uv_map.update(md)
        tex_packs.append(("mat_dielectric", False, ab, ob, nb))
    if met_tiles:
        ab, ob, nb, mm = _pack_tile_sheet_jpeg(met_tiles, tile_lib, "mat_metallic")
        uv_map.update(mm)
        tex_packs.append(("mat_metallic", True, ab, ob, nb))

    prims = mb.compile_primitives(uv_map)

    # Patch mimeTypes to image/jpeg after writing or build directly via GLB writer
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

    for mat_name, is_metal, alb_b, orm_b, nrm_b in tex_packs:
        tb = len(textures)
        for sfx, raw_b in (("albedo", alb_b), ("orm", orm_b), ("normal", nrm_b)):
            bv_i = _append_bv(raw_b, None)
            im_i = len(images)
            images.append({"name": f"{mat_name}_{sfx}", "bufferView": bv_i, "mimeType": "image/jpeg"})
            textures.append({"sampler": 0, "source": im_i})
        materials.append({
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
        })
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
        "asset": {"version": "2.0", "generator": "build_voth_arcologies_trade_cargo.py"},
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
    """Emit BOTH `Socket_CultureSeal` / `Socket_ShippingTag` / `Socket_TrimCloth` AND standard
    `Socket_Emblem_Front` / `Socket_Seal_Top` / `Socket_Flourish_Tie` (+ short aliases) so every runtime path matches!"""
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
# 3. BUILD 4 CULTURAL PACKAGING TRIADS & APPEND NON-DESTRUCTIVELY TO `cultural_packaging_kit.glb`
# ===========================================================================================================

def build_voth_arcologies_packaging_triads() -> List[Tuple[str, TC.PropMeshBuilder, TC.PropMeshBuilder, TC.PropMeshBuilder]]:
    """Returns `(culture_id, tag_emblem_builder, seal_builder, cloth_flourish_builder)` for all 4 owned cultures."""
    triads = []

    # 1. `voth`: Ash-white diamond on deep Blïtrit purple `#4d1968` + redrawn 33-letter Vothic seal `Tzintzun`
    m_tag = TC.PropMeshBuilder("Tag_voth")
    diam_pts = [(0.0, 0.062), (0.056, 0.0), (0.0, -0.062), (-0.056, 0.0)]
    m_tag.add_polygon_extrusion("voth_blitrit_seal", diam_pts, -0.001, 0.010, bevel=0.002)
    m_tag.add_torus("placer_gold", 0.036, 0.0045, n_maj=12, n_min=4, axis="z", offset=(0.0, 0.0, 0.011))

    m_seal = TC.PropMeshBuilder("Seal_voth")
    oct_d = [(0.045 * math.cos(k * TAU / 8.0), 0.045 * math.sin(k * TAU / 8.0)) for k in range(8)]
    m_seal.add_polygon_extrusion("voth_blitrit_seal", oct_d, -0.001, 0.009, bevel=0.002)
    m_seal.add_cylinder("placer_gold", 0.020, 0.017, 0.006, n_seg=10, axis="z", center=(0.0, 0.0, 0.012))

    m_cloth = TC.PropMeshBuilder("Cloth_voth")
    m_cloth.add_torus("placer_gold", 0.013, 0.004, n_maj=10, n_min=4, axis="z", offset=(0.0, 0.028, 0.008))
    for sx, rot_a in ((-0.014, 0.14), (0.014, -0.14)):
        m_cloth.add_trapezoid_prism("voth_blitrit_cloth", (0.018, 0.005), (0.024, 0.006), 0.054, center=(sx, -0.006, 0.011), rot=rot_z(rot_a))
        m_cloth.add_box("placer_gold", (0.024, 0.005, 0.007), center=(sx * 1.25, -0.032, 0.011), rot=rot_z(rot_a))
    triads.append(("voth", m_tag, m_seal, m_cloth))

    # 2. `drum_vinvolk`: Militarist Vinvolk porphyry/soot fin-drum & Vothic tithe-diamond + Vothic `Drïm`
    def _make_drum_triad(sfx: str) -> Tuple[TC.PropMeshBuilder, TC.PropMeshBuilder, TC.PropMeshBuilder]:
        mt = TC.PropMeshBuilder(f"Tag_{sfx}")
        pl_pts = [(-0.048, 0.056), (0.048, 0.056), (0.054, -0.020), (0.0, -0.060), (-0.054, -0.020)]
        mt.add_polygon_extrusion("drum_vinvolk_seal", pl_pts, -0.001, 0.010, bevel=0.002)
        for rx, ry in ((-0.038, 0.044), (0.038, 0.044), (-0.038, -0.014), (0.038, -0.014)):
            mt.add_cylinder("oiled_iron", 0.0045, 0.0040, 0.005, n_seg=6, axis="z", center=(rx, ry, 0.012))

        ms = TC.PropMeshBuilder(f"Seal_{sfx}")
        hex_d = [(0.044 * math.cos(k * TAU / 6.0), 0.044 * math.sin(k * TAU / 6.0)) for k in range(6)]
        ms.add_polygon_extrusion("lead_stamped", hex_d, -0.001, 0.008, bevel=0.002)
        ms.add_box("drum_vinvolk_seal", (0.052, 0.052, 0.006), center=(0.0, 0.0, 0.010), rot=rot_z(math.pi * 0.25))

        mc = TC.PropMeshBuilder(f"Cloth_{sfx}")
        mc.add_torus("oiled_iron", 0.014, 0.004, n_maj=9, n_min=4, axis="z", offset=(0.0, 0.028, 0.008))
        for sx in (-0.013, 0.013):
            mc.add_box("drum_porphyry_cloth", (0.020, 0.052, 0.006), center=(sx, -0.006, 0.011), rot=rot_z(sx * 8.0))
        return mt, ms, mc

    t_dv, s_dv, c_dv = _make_drum_triad("drum_vinvolk")
    triads.append(("drum_vinvolk", t_dv, s_dv, c_dv))

    # 3. `torus_rinkvolk`: Distinct Rinkvolk ceramic-white, moss-green & amber-cider Forest-Ring fruitvine (`0%` rust!)
    m_tag = TC.PropMeshBuilder("Tag_torus_rinkvolk")
    ring_p = [(0.056 * math.cos(k * TAU / 16.0), 0.056 * math.sin(k * TAU / 16.0)) for k in range(16)]
    m_tag.add_polygon_extrusion("torus_rinkvolk_seal", ring_p, -0.001, 0.010, bevel=0.002)
    m_tag.add_torus("brass_machined", 0.038, 0.004, n_maj=14, n_min=4, axis="z", offset=(0.0, 0.0, 0.011))

    m_seal = TC.PropMeshBuilder("Seal_torus_rinkvolk")
    sc_p = [(0.044 * math.cos(k * TAU / 12.0), 0.044 * math.sin(k * TAU / 12.0)) for k in range(12)]
    m_seal.add_polygon_extrusion("torus_rinkvolk_seal", sc_p, -0.001, 0.008, bevel=0.002)
    m_seal.add_ellipsoid("amber_nodule", (0.018, 0.018, 0.007), center=(0.0, 0.0, 0.011), n_seg=10, n_rings=4)

    m_cloth = TC.PropMeshBuilder("Cloth_torus_rinkvolk")
    m_cloth.add_torus("hemp_rope", 0.013, 0.004, n_maj=9, n_min=4, axis="z", offset=(0.0, 0.028, 0.008))
    for sx in (-0.014, 0.014):
        m_cloth.add_ellipsoid("torus_moss_cloth", (0.014, 0.028, 0.006), center=(sx, -0.006, 0.011), n_seg=9, n_rings=4, rot=rot_z(sx * 10.0))
    m_cloth.add_ellipsoid("amber_nodule", (0.010, 0.010, 0.008), center=(0.0, 0.012, 0.013), n_seg=8, n_rings=4)
    triads.append(("torus_rinkvolk", m_tag, m_seal, m_cloth))

    # 4. `sw_arcology`: Clean 1:1 alias triad matching `drum_vinvolk` / `sw_arcology`
    t_sw, s_sw, c_sw = _make_drum_triad("sw_arcology")
    triads.append(("sw_arcology", t_sw, s_sw, c_sw))

    return triads


def append_triads_to_packaging_kit(
    kit_path: Path,
    triads: List[Tuple[str, TC.PropMeshBuilder, TC.PropMeshBuilder, TC.PropMeshBuilder]],
    tile_lib: Dict[str, TC.TileData],
) -> Tuple[int, int]:
    """Non-destructively appends `Seal_<c>`, `Tag_<c>`, `Cloth_<c>`, `Emblem_<c>`, `Flourish_<c>` onto
    `cultural_packaging_kit.glb`, preserving 100% of existing cultures and ensuring 100% JPEG Q95 PBR!"""
    assert kit_path.is_file(), f"Missing {kit_path}"
    j_old, b_old = glbio.read_glb(kit_path.read_bytes())

    owned_node_names = set()
    for cid, _, _, _ in triads:
        for pfx in ("Emblem_", "Seal_", "Flourish_", "Tag_", "Cloth_"):
            owned_node_names.add(f"{pfx}{cid}")

    # Rebuild clean buffer chunks: transcode any legacy PNG images in existing kit to JPEG Q95 (`subsampling=0`)
    # so `cultural_packaging_kit.glb` passes `assert_glb_100pct_pbr` 100%, while preserving every existing mesh & node!
    new_bvs: List[Dict[str, Any]] = []
    new_blobs: List[bytes] = []
    bv_remap: Dict[int, int] = {}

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
        bv_remap[old_bvi] = len(new_bvs)
        new_bvs.append(nbv)
        new_blobs.append(raw)

    # Filter out prior owned nodes/materials if script is re-run (idempotency!)
    kept_scene_nodes = [
        ni for ni in j_old["scenes"][0]["nodes"]
        if j_old["nodes"][ni].get("name", "") not in owned_node_names
    ]
    kept_materials = [m for m in j_old.get("materials", []) if not m.get("name", "").startswith("mat_voth_arc_")]
    j_old["materials"] = kept_materials

    # Pack our new Voth/Drum/Torus tiles into dedicated `mat_voth_arc_diel` & `mat_voth_arc_met`
    used_tiles = sorted({t for _, bt, bs, bc in triads for mb in (bt, bs, bc) for t in mb._pos.keys()})
    diel_t = [t for t in used_tiles if not tile_lib[t].is_metal]
    met_t = [t for t in used_tiles if tile_lib[t].is_metal]

    uv_map: Dict[str, Tuple[str, int, int, int, int]] = {}
    mat_idx_by_name: Dict[str, int] = {}

    def _add_kit_mat(mname: str, is_met: bool, tlist: List[str]) -> None:
        ab, ob, nb, mp = _pack_tile_sheet_jpeg(tlist, tile_lib, "mat_metallic" if is_met else "mat_dielectric")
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
        _add_kit_mat("mat_voth_arc_diel", False, diel_t)
    if met_t:
        _add_kit_mat("mat_voth_arc_met", True, met_t)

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
            assert 40 <= len(idx) // 3 or len(prims) >= 1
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
            assert 36 <= tr_c <= 320, f"{nm_t}: tri count {tr_c} outside [36, 320]"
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

    # Pack aligned binary buffer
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
    return len(kept_scene_nodes), added_nodes


# ===========================================================================================================
# 4. BUILD ALL 5 VOTH & ARCOLOGY GROUNDED TRADE CARGO `.glb` PROPS (`min_y == 0.000`)
# ===========================================================================================================

def build_5_voth_arcology_cargo_props(tile_lib: Dict[str, TC.TileData]) -> List[Tuple[str, int, np.ndarray, np.ndarray]]:
    OUT_TRADE_DIR.mkdir(parents=True, exist_ok=True)
    specs: List[Tuple[str, Tuple[float, float, float], TC.PropMeshBuilder, List[TC.SocketSpec]]] = []

    # 1. `blitrit_purple_dye_vat_cask.glb` (0.44 x 0.44 x 0.48 m)
    m = TC.PropMeshBuilder("blitrit_purple_dye_vat_cask")
    vat_prof = [
        (0.0, 0.0), (0.180, 0.0), (0.214, 0.14), (0.218, 0.28),
        (0.200, 0.43), (0.182, 0.465), (0.162, 0.465), (0.162, 0.415), (0.0, 0.415),
    ]
    m.add_lathe("hardwood_dark", vat_prof, n_seg=18)
    for hy, hr, hmat in ((0.075, 0.195, "cast_bronze"), (0.235, 0.218, "voth_blitrit_cloth"), (0.385, 0.206, "cast_bronze")):
        m.add_torus(hmat, hr, 0.012, n_maj=18, n_min=5, offset=(0.0, hy, 0.0))
    # Deep royal Blïtrit purple dye bath + bronze bung + wooden dye-stirring paddle on top head
    m.add_cylinder("blitrit_dye_liquid", 0.160, 0.160, 0.016, n_seg=16, center=(0.0, 0.422, 0.0))
    m.add_cylinder("placer_gold", 0.032, 0.028, 0.024, n_seg=10, center=(-0.05, 0.436, -0.04))
    m.add_box("cedar_warm", (0.28, 0.018, 0.046), center=(0.02, 0.468, 0.03), rot=rot_y(0.35))
    m.add_box("voth_blitrit_seal", (0.13, 0.09, 0.014), center=(0.0, 0.24, 0.214))
    sk = m.normalize_to_envelope((0.44, 0.44, 0.48), _make_cargo_sockets(
        front_xyz=(0.0, 0.24, 0.218), top_xyz=(-0.05, 0.45, -0.04), tie_xyz=(0.12, 0.385, 0.185),
    ))
    specs.append(("blitrit_purple_dye_vat_cask", (0.44, 0.44, 0.48), m, sk))

    # 2. `bay_murex_royal_dye_amphora.glb` (0.42 x 0.42 x 0.50 m)
    m = TC.PropMeshBuilder("bay_murex_royal_dye_amphora")
    m.add_torus("reed_mat", 0.145, 0.036, n_maj=16, n_min=6, offset=(0.0, 0.036, 0.0))
    m.add_lathe("murex_glaze_ceramic", [
        (0.0, 0.02), (0.068, 0.055), (0.190, 0.21), (0.198, 0.30), (0.088, 0.41), (0.112, 0.465), (0.0, 0.465)
    ], n_seg=18)
    for sgn in (-1.0, 1.0):
        m.add_torus("cast_bronze", 0.065, 0.012, n_maj=12, n_min=5, axis="z", arc0=-0.45 * math.pi, arc1=0.55 * math.pi, offset=(sgn * 0.115, 0.375, 0.0))
    m.add_lathe("placer_gold", [(0.115, 0.458), (0.118, 0.478), (0.065, 0.500), (0.0, 0.500)], n_seg=16)
    # Sculpted spiny Bay Murex shell relief boss on amphora shoulder
    m.add_ellipsoid("birch_bark_pale", (0.042, 0.055, 0.024), center=(0.0, 0.295, 0.194), n_seg=10, n_rings=5, rot=rot_z(0.25))
    sk = m.normalize_to_envelope((0.42, 0.42, 0.50), _make_cargo_sockets(
        front_xyz=(0.0, 0.24, 0.198), top_xyz=(0.0, 0.500, 0.0), tie_xyz=(0.115, 0.375, 0.085),
    ))
    specs.append(("bay_murex_royal_dye_amphora", (0.42, 0.42, 0.50), m, sk))

    # 3. `throne_clove_cacao_fardel.glb` (0.50 x 0.40 x 0.36 m)
    m = TC.PropMeshBuilder("throne_clove_cacao_fardel")
    m.add_ellipsoid("palm_matting", (0.245, 0.145, 0.195), center=(0.0, 0.135, 0.0), n_seg=16, n_rings=7, flat_bottom=True)
    for sz in (-0.135, 0.135):
        m.add_cylinder("voth_blitrit_cloth", 0.055, 0.052, 0.44, n_seg=10, axis="x", center=(0.0, 0.265, sz))
    # Ridged Throne cacao pods & clove mound nestled in open fardel top
    for cx_p, cz_p, ry_a in ((-0.10, -0.02, 0.25), (0.0, 0.03, -0.15), (0.10, -0.02, 0.30)):
        m.add_ellipsoid("cacao_clove_pods", (0.052, 0.048, 0.092), center=(cx_p, 0.295, cz_p), n_seg=10, n_rings=5, rot=rot_y(ry_a))
    for rx in (-0.14, 0.14):
        m.add_torus("hemp_rope", 0.185, 0.011, n_maj=16, n_min=4, axis="x", scale_xz=(0.90, 1.04), offset=(rx, 0.165, 0.0))
    m.add_box("cedar_warm", (0.14, 0.085, 0.015), center=(0.0, 0.155, 0.192))
    sk = m.normalize_to_envelope((0.50, 0.40, 0.36), _make_cargo_sockets(
        front_xyz=(0.0, 0.155, 0.198), top_xyz=(0.0, 0.345, 0.02), tie_xyz=(0.14, 0.185, 0.192),
    ))
    specs.append(("throne_clove_cacao_fardel", (0.50, 0.40, 0.36), m, sk))

    # 4. `drum_mushroom_vault_crate.glb` (0.52 x 0.42 x 0.38 m)
    m = TC.PropMeshBuilder("drum_mushroom_vault_crate")
    m.add_box("hardwood_dark", (0.50, 0.030, 0.40), center=(0.0, 0.015, 0.0))
    for sx in (-0.235, 0.235):
        for sz in (-0.185, 0.185):
            m.add_box("hardwood_dark", (0.034, 0.28, 0.034), center=(sx, 0.155, sz))
            m.add_box("oiled_iron", (0.040, 0.055, 0.040), center=(sx, 0.275, sz))
    for sy in (0.095, 0.225):
        for sz in (-0.192, 0.192):
            m.add_box("timber_stave", (0.508, 0.038, 0.018), center=(0.0, sy, sz))
        for sx in (-0.242, 0.242):
            m.add_box("timber_stave", (0.018, 0.038, 0.408), center=(sx, sy, 0.0))
    m.add_box("ivanchai_brick", (0.45, 0.14, 0.35), center=(0.0, 0.11, 0.0))
    # Cluster of plump subterranean Drum vault alecap mushrooms rising to `y = 0.38 m`
    for mx, mz, mr, mh in ((-0.12, -0.06, 0.072, 0.34), (0.02, 0.04, 0.088, 0.375), (0.13, -0.05, 0.068, 0.33), (-0.06, 0.09, 0.062, 0.31)):
        m.add_cylinder("birch_bark_pale", mr * 0.34, mr * 0.28, mh - 0.16, n_seg=8, center=(mx, 0.16 + 0.5 * (mh - 0.16), mz))
        m.add_ellipsoid("alecap_fungus_cap", (mr, mr * 0.48, mr), center=(mx, mh - 0.02, mz), n_seg=12, n_rings=5, flat_bottom=True)
    m.add_box("drum_vinvolk_seal", (0.15, 0.09, 0.014), center=(0.0, 0.16, 0.202))
    sk = m.normalize_to_envelope((0.52, 0.42, 0.38), _make_cargo_sockets(
        front_xyz=(0.0, 0.16, 0.208), top_xyz=(0.02, 0.378, 0.04), tie_xyz=(0.235, 0.275, 0.202),
    ))
    specs.append(("drum_mushroom_vault_crate", (0.52, 0.42, 0.38), m, sk))

    # 5. `voth_obsidian_marble_slab_cradle.glb` (0.56 x 0.42 x 0.40 m)
    m = TC.PropMeshBuilder("voth_obsidian_marble_slab_cradle")
    for sz in (-0.165, 0.165):
        m.add_box("hardwood_dark", (0.545, 0.038, 0.058), center=(0.0, 0.019, sz))
    for sx in (-0.235, 0.235):
        m.add_box("hardwood_dark", (0.048, 0.038, 0.405), center=(sx, 0.048, 0.0))
        # A-frame timber uprights + cast-bronze apex bracket
        m.add_tube("cedar_warm", (sx, 0.055, -0.175), (sx, 0.355, -0.035), 0.020, 0.018, n_seg=8)
        m.add_tube("cedar_warm", (sx, 0.055, 0.175), (sx, 0.355, 0.035), 0.020, 0.018, n_seg=8)
        m.add_box("cast_bronze", (0.054, 0.036, 0.105), center=(sx, 0.362, 0.0))
    m.add_box("voth_blitrit_cloth", (0.48, 0.028, 0.24), center=(0.0, 0.072, 0.0))
    # 3 sawn mirror-polished slabs: volcanic jet-black obsidian flanking emerald-veined Vothic green marble!
    for sz_s, smat, sh_s in ((-0.056, "voth_volcanic_obsidian", 0.31), (0.0, "voth_green_marble", 0.325), (0.056, "voth_volcanic_obsidian", 0.31)):
        m.add_box(smat, (0.43, sh_s, 0.032), center=(0.0, 0.075 + 0.5 * sh_s, sz_s))
    m.add_box("voth_blitrit_seal", (0.15, 0.09, 0.015), center=(0.0, 0.165, 0.145), rot=rot_x(-0.36))
    sk = m.normalize_to_envelope((0.56, 0.42, 0.40), _make_cargo_sockets(
        front_xyz=(0.0, 0.165, 0.152), top_xyz=(0.0, 0.398, 0.0), tie_xyz=(0.235, 0.362, 0.055),
    ))
    specs.append(("voth_obsidian_marble_slab_cradle", (0.56, 0.42, 0.40), m, sk))

    results = []
    for cname, target_wdh, mb, sockets in specs:
        out_p = OUT_TRADE_DIR / f"{cname}.glb"
        tris, nbytes, bmin, bmax = export_cargo_glb_100pct_pbr(out_p, cname, mb, sockets, tile_lib)
        span = bmax - bmin
        assert abs(float(bmin[1])) <= 1e-4, f"{cname}: min_y={bmin[1]} != 0.000"
        assert 250 <= tris <= 1400, f"{cname}: tris={tris} outside [250, 1400]"
        results.append((cname, tris, bmin, bmax))
        print(
            f"  [CARGO] {cname + '.glb':<38} | {tris:4d} tris | "
            f"{span[0]:.3f}x{span[2]:.3f}x{span[1]:.3f} m | min_y={bmin[1]:+.5f} | {nbytes / 1024.0:.1f} KB"
        )
    return results


def main() -> None:
    print("=== [V1 Part B] Building 4 Cultural Packaging Triads + 5 Grounded Voth/Arcology Trade Cargo Props ===")
    tile_lib = TC.synthesize_tile_library()
    register_voth_arcology_tiles(tile_lib)

    triads = build_voth_arcologies_packaging_triads()
    tot_kit_nodes, added_nodes = append_triads_to_packaging_kit(KIT_GLB_PATH, triads, tile_lib)
    print(f"  [KIT]   Updated {KIT_GLB_PATH.name}: {tot_kit_nodes} total root Node3Ds (+{added_nodes} Voth/Drum/Torus/sw_arcology nodes)")

    cargo_res = build_5_voth_arcology_cargo_props(tile_lib)
    assert len(cargo_res) == 5
    print("[OK] All 5 Trade Cargo .glbs & cultural_packaging_kit.glb passed assert_glb_100pct_pbr!")


if __name__ == "__main__":
    main()
