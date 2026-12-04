#!/usr/bin/env python3
"""
godot/tools/build_eternian_trade_cargo.py
Deterministic 1K-PBR Modular Trade Cargo & Cultural Packaging Builder for Subagent E1:

  1. Non-destructively appends **5 Cultural Packaging Triads** to
     `godot/data/props/trade/cultural_packaging_kit.glb` (`36 -> 41` cultures, preserving 100% of existing nodes):
       - `eternian`      : Lux white porcelain & vermilion/gold `office` & `heir` Eternian seal + closed-eye *Sutar-Pira* medallion
       - `hayrant`       : Birch-bark, deep-teal *cyber-formline*, Mirabilis white porcelain & closed-eye *Sutar-Pira* + `~utari` coda
       - `farside`       : Cobalt `shop` cloth (`house:fish`, `~cama`, `~qòwa` clicks) + pelagic nacre seal + kelp-indigo cord
       - `battered_isle` : Anti-Sanctum Inversion — rustproof cupronickel (`#b8c2c8`), open-eyed figurehead & Latin block-press (`0` gold!)
       - `yusar_wheel`   : Pale Carcosan electrum-gold & obsidian Shumari seal + Wheel `warning` (`beware:danger`) + crimson/cyan trim
     Exports both canonical `Seal_<c>`, `Tag_<c>`, `Cloth_<c>` AND `Emblem_<c>`, `Flourish_<c>` root nodes
     sharing compiled mesh indices, passing `assert_glb_100pct_pbr`.

  2. Exports **7 Grounded 1K PBR Trade Cargo `.glb`s** in `godot/data/props/trade/`
     (`min_y == 0.0000`, `1024x1024` JPEG Q95 Albedo + `1024x1024` Normal + `512x512` 4:4:4 ORM,
      `Socket_Emblem_Front` / `Socket_Seal_Top` / `Socket_Flourish_Tie` + short & shipping aliases,
      Lengyel `TANGENT`s, 100% `assert_glb_100pct_pbr` pass):
       1. `lux_celadon_porcelain_jar_crate.glb`
       2. `tone_champagne_urushi_case.glb`
       3. `eternian_mulberry_paper_ream_bale.glb`
       4. `jimjam_alabaster_onyx_tracery_crate.glb`
       5. `farside_kelp_potash_coral_lime_barrel.glb`
       6. `mirabilis_hv_insulator_saltpeter_crate.glb`
       7. `yusar_cybernetics_energy_cell_rack.glb`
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
from _eternian_script_svg import draw_closed_eye_medallion_pil, draw_eternian_board_pil  # noqa: E402
from _trailside_pbr import TAU, assert_glb_100pct_pbr, rot_x, rot_y, rot_z  # noqa: E402
from _vothic_script_svg import draw_shumari_line_pil  # noqa: E402

OUT_TRADE_DIR = REPO_ROOT / "godot" / "data" / "props" / "trade"
KIT_GLB_PATH = OUT_TRADE_DIR / "cultural_packaging_kit.glb"

OWNED_CULTURES = ("eternian", "hayrant", "farside", "battered_isle", "yusar_wheel")
OWNED_CARGO_IDS = (
    "lux_celadon_porcelain_jar_crate",
    "tone_champagne_urushi_case",
    "eternian_mulberry_paper_ream_bale",
    "jimjam_alabaster_onyx_tracery_crate",
    "farside_kelp_potash_coral_lime_barrel",
    "mirabilis_hv_insulator_saltpeter_crate",
    "yusar_cybernetics_energy_cell_rack",
)

_LATIN_5X7: Dict[str, List[str]] = {
    "A": ["01110", "10001", "10001", "11111", "10001", "10001", "10001"],
    "B": ["11110", "10001", "10001", "11110", "10001", "10001", "11110"],
    "D": ["11110", "10001", "10001", "10001", "10001", "10001", "11110"],
    "E": ["11111", "10000", "10000", "11110", "10000", "10000", "11111"],
    "F": ["11111", "10000", "10000", "11110", "10000", "10000", "10000"],
    "I": ["11111", "00100", "00100", "00100", "00100", "00100", "11111"],
    "L": ["10000", "10000", "10000", "10000", "10000", "10000", "11111"],
    "O": ["01110", "10001", "10001", "10001", "10001", "10001", "01110"],
    "P": ["11110", "10001", "10001", "11110", "10000", "10000", "10000"],
    "R": ["11110", "10001", "10001", "11110", "10100", "10010", "10001"],
    "S": ["01111", "10000", "10000", "01110", "00001", "00001", "11110"],
    "T": ["11111", "00100", "00100", "00100", "00100", "00100", "00100"],
}


def _rgb_u8(hx: str) -> Tuple[int, int, int]:
    s = hx.lstrip("#")
    return (int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16))


def _draw_latin_stamp(
    dc: ImageDraw.ImageDraw,
    dh: ImageDraw.ImageDraw,
    text: str,
    box: Tuple[float, float, float, float],
    col: Tuple[int, int, int],
    h_val: int = 215,
) -> None:
    chars = [c for c in text.upper() if c in _LATIN_5X7 or c == " "]
    if not chars:
        return
    x0, y0, x1, y1 = box
    cols_tot = len(chars) * 6 - 1
    step = min((x1 - x0) / max(cols_tot, 1), (y1 - y0) / 7.0)
    ox = x0 + 0.5 * ((x1 - x0) - cols_tot * step)
    oy = y0 + 0.5 * ((y1 - y0) - 7.0 * step)
    for ci, ch in enumerate(chars):
        if ch == " ":
            continue
        bx = ox + ci * 6.0 * step
        for ry, row in enumerate(_LATIN_5X7[ch]):
            for rx, bit in enumerate(row):
                if bit == "1":
                    r_b = [bx + rx * step, oy + ry * step, bx + (rx + 0.95) * step, oy + (ry + 0.95) * step]
                    dc.rectangle(r_b, fill=col)
                    dh.rectangle(r_b, fill=h_val)


# ===========================================================================================================
# 1. CUSTOM ETERNIAN, HAYRANT, FARSIDE, BATTERED ISLE & YUSAR/WHEEL PBR TILE SYNTHESIZERS
# ===========================================================================================================

def register_eternian_cargo_tiles(tile_lib: Dict[str, TC.TileData]) -> None:
    S = TC.TILE_CORE
    fbm_fine = TC._periodic_fbm(S, [6, 12, 24, 48], [0.40, 0.30, 0.18, 0.12], seed=811)
    fbm_med = TC._periodic_fbm(S, [3, 6, 12], [0.50, 0.32, 0.18], seed=829)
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
                alb = np.clip(alb * (0.80 + 0.38 * lum), 0.0, 1.0)
        alb = np.clip(alb * (0.94 + 0.12 * fbm_fine[..., None]), 0.0, 1.0)
        h = np.asarray(h_im, dtype=np.float32) / 255.0 + 0.05 * fbm_fine
        ao = np.clip(0.95 - 0.24 * np.abs(h - 0.5), 0.56, 1.0)
        rgh = np.clip(rough + 0.06 * (fbm_med - 0.5), 0.16, 0.92)
        met = np.full((S, S), met_val if is_metal else 0.0, dtype=np.float32)
        nrm = TC._height_to_normal(h, 3.2)
        td = TC.TileData(name, is_metal, alb, np.stack([ao, rgh, met], axis=-1), nrm)
        td.orm[..., 1] = rgh  # Preserve glossy porcelain/urushi roughness down to 0.16!
        return td

    # 1. `eternian` Packaging Tiles: `office` porcelain cargo seal + `heir` urushi-gold closed-eye medallion + celadon silk
    def _d_etn_office_seal(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        dc.rectangle([8, 8, s - 8, s - 8], outline=_rgb_u8("#b8291e"), width=7)
        dh.rectangle([8, 8, s - 8, s - 8], outline=218, width=7)
        draw_closed_eye_medallion_pil(
            dc, dh, s * 0.5, s * 0.34, s * 0.21,
            rim_rgb=_rgb_u8("#dfb038"), face_rgb=_rgb_u8("#f2efe8"), slit_rgb=_rgb_u8("#141416"), h_val=232,
        )
        draw_eternian_board_pil(
            dc, dh, ("office:seal", "market", "#88"),
            (18, s * 0.60, s - 18, s - 16), direction="h", scheme="office", h_val=226, fill_bg=False,
        )

    tile_lib["etn_office_seal"] = _make_painted_tile("etn_office_seal", "#f2efe8", 0.22, False, 0.0, _d_etn_office_seal)

    def _d_etn_heir_seal(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        dc.rectangle([10, 10, s - 10, s - 10], outline=_rgb_u8("#dfb038"), width=8)
        dh.rectangle([10, 10, s - 10, s - 10], outline=232, width=8)
        draw_closed_eye_medallion_pil(
            dc, dh, s * 0.5, s * 0.36, s * 0.22,
            rim_rgb=_rgb_u8("#dfb038"), face_rgb=_rgb_u8("#7da88b"), slit_rgb=_rgb_u8("#141416"), h_val=236,
        )
        draw_eternian_board_pil(
            dc, dh, ("!gold", "house:wine", "loop"),
            (18, s * 0.62, s - 18, s - 16), direction="h", scheme="heir", h_val=232, fill_bg=False,
        )

    tile_lib["etn_heir_urushi_seal"] = _make_painted_tile("etn_heir_urushi_seal", "#141416", 0.18, False, 0.0, _d_etn_heir_seal)
    tile_lib["etn_celadon_silk"] = _make_painted_tile(
        "etn_celadon_silk", "#7da88b", 0.52, False, 0.0,
        lambda dc, dh, s: (
            dc.rectangle([0, s // 3, s, 2 * s // 3], fill=_rgb_u8("#1a4d54")),
            dc.line([(0, s // 3), (s, s // 3)], fill=_rgb_u8("#dfb038"), width=5),
            dc.line([(0, 2 * s // 3), (s, 2 * s // 3)], fill=_rgb_u8("#dfb038"), width=5),
            dh.line([(0, s // 3), (s, s // 3)], fill=215, width=5),
        ),
        "patterns/eternian/closed-eye-ancestor-damask",
    )

    # 2. `hayrant` Packaging Tiles: Mirabilis porcelain + closed-eye Sutar-Pira + `~utari` coda & `warning` saltpeter board
    def _d_hayrant_seal(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        dc.rectangle([8, 8, s - 8, s - 8], fill=_rgb_u8("#1a4d54"), outline=_rgb_u8("#cfd6de"), width=7)
        dh.rectangle([8, 8, s - 8, s - 8], fill=135, outline=222, width=7)
        draw_closed_eye_medallion_pil(
            dc, dh, s * 0.5, s * 0.35, s * 0.21,
            rim_rgb=_rgb_u8("#cfd6de"), face_rgb=_rgb_u8("#f2efe8"), slit_rgb=_rgb_u8("#141416"), h_val=232,
        )
        draw_eternian_board_pil(
            dc, dh, ("~utari", "mountain", "#4"),
            (16, s * 0.60, s - 16, s - 16), direction="h", scheme="shop", h_val=224, fill_bg=False,
        )

    tile_lib["hayrant_utari_seal"] = _make_painted_tile("hayrant_utari_seal", "#1a4d54", 0.32, False, 0.0, _d_hayrant_seal)
    tile_lib["hayrant_warning_board"] = _make_painted_tile(
        "hayrant_warning_board", "#eee6d6", 0.38, False, 0.0,
        lambda dc, dh, s: (
            dc.rectangle([8, 8, s - 8, s - 8], outline=_rgb_u8("#b8291e"), width=7),
            dh.rectangle([8, 8, s - 8, s - 8], outline=218, width=7),
            draw_eternian_board_pil(dc, dh, ("beware:fire", "~kep", "#9"), (16, 28, s - 16, s - 28), direction="h", scheme="warning", h_val=224, fill_bg=True),
        ),
    )
    tile_lib["hayrant_teal_cloth"] = _make_painted_tile(
        "hayrant_teal_cloth", "#1a4d54", 0.66, False, 0.0,
        lambda dc, dh, s: (
            dc.rectangle([0, s // 3, s, 2 * s // 3], fill=_rgb_u8("#7da88b")),
            dc.line([(0, s // 2), (s, s // 2)], fill=_rgb_u8("#f2efe8"), width=6),
            dh.line([(0, s // 2), (s, s // 2)], fill=215, width=6),
        ),
        "patterns/hayrant/cyber-formline",
    )

    # 3. `farside` Packaging Tiles: Cobalt `shop` cloth (`house:fish`, `~cama`, `~qòwa` clicks) + pelagic nacre
    def _d_farside_seal(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        dc.rectangle([8, 8, s - 8, s - 8], outline=_rgb_u8("#f4f1e8"), width=6)
        dh.rectangle([8, 8, s - 8, s - 8], outline=220, width=6)
        draw_eternian_board_pil(
            dc, dh, ("house:fish", "~cama", "~qòwa"),
            (14, 24, s - 14, s - 24), direction="h", scheme="shop", h_val=226, fill_bg=True,
        )

    tile_lib["farside_shop_seal"] = _make_painted_tile("farside_shop_seal", "#1f3f7a", 0.42, False, 0.0, _d_farside_seal, "cloth.cotton.coarse")
    tile_lib["farside_nacre_disc"] = _make_painted_tile(
        "farside_nacre_disc", "#dceee8", 0.18, False, 0.0,
        lambda dc, dh, s: (
            dc.ellipse([14, 14, s - 14, s - 14], fill=_rgb_u8("#e4f4ee"), outline=_rgb_u8("#7da88b"), width=8),
            dc.ellipse([48, 48, s - 48, s - 48], outline=_rgb_u8("#6ff2ff"), width=5),
            dh.ellipse([14, 14, s - 14, s - 14], fill=195, outline=232, width=8),
        ),
        "patterns/nacre/pearl-mosaic",
    )

    # 4. `battered_isle` Anti-Sanctum Inversion: Cupronickel (`#b8c2c8`), OPEN-EYED figurehead & Latin block-press (`0` gold!)
    def _d_battered_seal(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        ind = _rgb_u8("#1e3358")
        dc.rectangle([8, 8, s - 8, s - 8], fill=_rgb_u8("#dde3e8"), outline=ind, width=7)
        dh.rectangle([8, 8, s - 8, s - 8], fill=165, outline=222, width=7)
        # Wide-OPEN figurehead eyes (Anti-Sanctum inversion: ZERO closed-eye slits, ZERO gold!)
        rad = s * 0.21
        cy = s * 0.34
        dc.ellipse([c - rad, cy - rad, c + rad, cy + rad], fill=_rgb_u8("#f2f5f8"), outline=ind, width=5)
        for sx in (-1.0, 1.0):
            ex, ey = c + sx * rad * 0.36, cy - rad * 0.06
            dc.ellipse([ex - 13, ey - 9, ex + 13, ey + 9], fill=(255, 255, 255), outline=ind, width=3)
            dc.ellipse([ex - 5, ey - 5, ex + 5, ey + 5], fill=ind)
            dh.ellipse([ex - 5, ey - 5, ex + 5, ey + 5], fill=242)
        dc.line([(c - 12, cy + rad * 0.36), (c + 12, cy + rad * 0.36)], fill=ind, width=4)
        _draw_latin_stamp(dc, dh, "FREE PORT", (16, s * 0.62, s - 16, s * 0.88), col=ind, h_val=230)

    tile_lib["battered_rebel_seal"] = _make_painted_tile("battered_rebel_seal", "#cfd8df", 0.36, False, 0.0, _d_battered_seal)
    tile_lib["battered_cupronickel"] = _make_painted_tile(
        "battered_cupronickel", "#b8c2c8", 0.24, True, 0.94,
        lambda dc, dh, s: [
            (dc.ellipse([rx - 7, ry - 7, rx + 7, ry + 7], fill=_rgb_u8("#ced6dc")), dh.ellipse([rx - 7, ry - 7, rx + 7, ry + 7], fill=225))
            for rx in (28, s - 28) for ry in (28, s - 28)
        ],
        "metal.steel.brushed",
    )
    tile_lib["battered_indigo_cord"] = _make_painted_tile(
        "battered_indigo_cord", "#283e66", 0.72, False, 0.0,
        lambda dc, dh, s: [
            (dc.line([(0, yk), (s, yk)], fill=_rgb_u8("#3d5a8a"), width=6), dh.line([(0, yk), (s, yk)], fill=195, width=6))
            for yk in range(16, s, 28)
        ],
        "cloth.cotton.coarse",
    )

    # 5. `yusar_wheel` Packaging Tiles: Shumari / Carcosa pale-electrum & obsidian + `warning` Ley cell hazard
    def _d_yusar_seal(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        dc.rectangle([10, 10, s - 10, s - 10], fill=_rgb_u8("#18171f"), outline=_rgb_u8("#e5cf78"), width=7)
        dh.rectangle([10, 10, s - 10, s - 10], fill=120, outline=228, width=7)
        draw_shumari_line_pil(
            dc, dh, "shumari . yusar",
            (18, 26, s - 18, s * 0.50), blade_rgb=_rgb_u8("#e5cf78"), thorn_rgb=_rgb_u8("#b82924"), h_val=234,
        )
        draw_eternian_board_pil(
            dc, dh, ("beware:danger", "#7"),
            (22, s * 0.54, s - 22, s - 18), direction="h", scheme="warning", h_val=226, fill_bg=True,
        )

    tile_lib["yusar_wheel_seal"] = _make_painted_tile("yusar_wheel_seal", "#18171f", 0.28, False, 0.0, _d_yusar_seal)
    tile_lib["yusar_crimson_silk"] = _make_painted_tile(
        "yusar_crimson_silk", "#7a1b1e", 0.56, False, 0.0,
        lambda dc, dh, s: (
            dc.rectangle([0, s // 3, s, 2 * s // 3], fill=_rgb_u8("#18171f")),
            dc.line([(0, s // 2), (s, s // 2)], fill=_rgb_u8("#e5cf78"), width=6),
            dh.line([(0, s // 2), (s, s // 2)], fill=220, width=6),
        ),
        "patterns/shumari/ablaq-mamluk-silk",
    )

    # 6. Cargo-Specific 1K PBR Material Tiles:
    # Lux crackle-glazed jade-celadon porcelain, State-Black urushi, Tone green champagne bottle, Mulberry paper reams,
    # Alabaster & banded State-Black onyx, Kelp potash & calcined coral lime, Mirabilis white HV porcelain, Voltaic cyan Ley cell
    crackle = np.abs(np.sin(TAU * (xx * 7.0 + 0.4 * fbm_med)) * np.cos(TAU * (yy * 7.0 - 0.4 * fbm_med)))
    cel_alb = np.clip(np.array([0.49, 0.66, 0.55], np.float32)[None, None, :] * (0.90 + 0.16 * crackle[..., None]), 0.0, 1.0)
    cel_td = TC.TileData("lux_celadon_glaze", False, cel_alb, np.dstack([np.full((S, S), 0.95, np.float32), np.full((S, S), 0.18, np.float32), np.zeros((S, S), np.float32)]), TC._height_to_normal(0.35 * crackle, 1.2))
    cel_td.orm[..., 1] = 0.17
    tile_lib["lux_celadon_glaze"] = cel_td

    uru_alb = np.clip(np.array([0.08, 0.08, 0.09], np.float32)[None, None, :] * (0.92 + 0.16 * fbm_fine[..., None]), 0.0, 1.0)
    uru_td = TC.TileData("sanctum_black_urushi", False, uru_alb, np.dstack([np.full((S, S), 0.96, np.float32), np.full((S, S), 0.18, np.float32), np.zeros((S, S), np.float32)]), TC._height_to_normal(0.25 * fbm_fine, 1.0))
    uru_td.orm[..., 1] = 0.16
    tile_lib["sanctum_black_urushi"] = uru_td

    bot_alb = np.clip(np.array([0.13, 0.30, 0.20], np.float32)[None, None, :] * (0.88 + 0.24 * fbm_fine[..., None]), 0.0, 1.0)
    bot_td = TC.TileData("tone_bottle_glass", False, bot_alb, np.dstack([np.full((S, S), 0.96, np.float32), np.full((S, S), 0.18, np.float32), np.zeros((S, S), np.float32)]), TC._height_to_normal(0.2 * fbm_fine, 0.9))
    bot_td.orm[..., 1] = 0.15
    tile_lib["tone_bottle_glass"] = bot_td

    tile_lib["mulberry_paper_edges"] = _make_painted_tile(
        "mulberry_paper_edges", "#f0eadc", 0.70, False, 0.0,
        lambda dc, dh, s: [
            (dc.line([(0, y_l), (s, y_l)], fill=_rgb_u8("#d8cfb8"), width=2), dh.line([(0, y_l), (s, y_l)], fill=145, width=2))
            for y_l in range(4, s, 7)
        ],
    )

    vein_a = 0.5 + 0.5 * np.sin(TAU * (xx * 3.0 + 0.35 * np.sin(TAU * yy * 2.0)) + 2.2 * fbm_med)
    alab_alb = np.array([0.95, 0.93, 0.88], np.float32)[None, None, :] * (1.0 - 0.14 * vein_a[..., None]) + np.array([0.82, 0.76, 0.64], np.float32)[None, None, :] * (0.14 * vein_a[..., None])
    alab_td = TC.TileData("jimjam_translucent_alabaster", False, alab_alb, np.dstack([np.full((S, S), 0.95, np.float32), np.full((S, S), 0.24, np.float32), np.zeros((S, S), np.float32)]), TC._height_to_normal(vein_a, 1.5))
    alab_td.orm[..., 1] = 0.22
    tile_lib["jimjam_translucent_alabaster"] = alab_td

    onyx_alb = np.array([0.09, 0.09, 0.11], np.float32)[None, None, :] * (1.0 - 0.28 * vein_a[..., None]) + np.array([0.72, 0.62, 0.36], np.float32)[None, None, :] * (0.28 * vein_a[..., None])
    onyx_td = TC.TileData("jimjam_banded_onyx", False, onyx_alb, np.dstack([np.full((S, S), 0.95, np.float32), np.full((S, S), 0.22, np.float32), np.zeros((S, S), np.float32)]), TC._height_to_normal(vein_a, 1.6))
    onyx_td.orm[..., 1] = 0.19
    tile_lib["jimjam_banded_onyx"] = onyx_td

    tile_lib["kelp_potash_ash"] = _make_painted_tile(
        "kelp_potash_ash", "#263832", 0.68, False, 0.0,
        lambda dc, dh, s: [
            (dc.ellipse([gx - 18, gy - 12, gx + 18, gy + 12], fill=_rgb_u8("#3b564c")), dh.ellipse([gx - 18, gy - 12, gx + 18, gy + 12], fill=185))
            for gx, gy in ((52, 56), (152, 64), (104, 128), (178, 168), (64, 184))
        ],
        "bark.kelp.stipe",
    )
    tile_lib["calcined_coral_lime"] = _make_painted_tile(
        "calcined_coral_lime", "#f2efe8", 0.74, False, 0.0,
        lambda dc, dh, s: [
            (dc.polygon([(gx - 16, gy), (gx, gy - 14), (gx + 18, gy + 4), (gx - 4, gy + 16)], fill=_rgb_u8("#e0dcd0")), dh.polygon([(gx - 16, gy), (gx, gy - 14), (gx + 18, gy + 4), (gx - 4, gy + 16)], fill=208))
            for gx, gy in ((48, 52), (144, 58), (96, 122), (176, 148), (62, 188), (156, 196))
        ],
    )
    tile_lib["mirabilis_white_porcelain"] = _make_painted_tile(
        "mirabilis_white_porcelain", "#f4f3ee", 0.18, False, 0.0,
        lambda dc, dh, s: (
            dc.line([(0, s // 2), (s, s // 2)], fill=_rgb_u8("#dce2e6"), width=6),
            dh.line([(0, s // 2), (s, s // 2)], fill=190, width=6),
        ),
    )
    tile_lib["voltaic_ley_cyan_cell"] = _make_painted_tile(
        "voltaic_ley_cyan_cell", "#46d8ec", 0.18, False, 0.0,
        lambda dc, dh, s: (
            dc.rectangle([0, 28, s, 54], fill=_rgb_u8("#9cf8ff")),
            dc.rectangle([0, s - 54, s, s - 28], fill=_rgb_u8("#9cf8ff")),
            dh.rectangle([0, 28, s, 54], fill=215),
        ),
    )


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
) -> Tuple[bytes, bytes, bytes, Dict[str, Tuple[str, int, int, int, int]]]:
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

    alb_wh = (1024, 1024) if force_1k_cargo else None
    orm_wh = (512, 512) if force_1k_cargo else None
    return _encode_jpg_q95(alb, 1, alb_wh), _encode_jpg_q95(orm, 0, orm_wh), _encode_jpg_q95(nrm, 1, alb_wh), uv_map


def export_cargo_glb_1k_pbr(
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
        ab, ob, nb, md = _pack_tile_sheet_jpeg(diel_tiles, tile_lib, "mat_dielectric", force_1k_cargo=True)
        uv_map.update(md)
        tex_packs.append(("mat_dielectric", False, ab, ob, nb))
    if met_tiles:
        ab, ob, nb, mm = _pack_tile_sheet_jpeg(met_tiles, tile_lib, "mat_metallic", force_1k_cargo=True)
        uv_map.update(mm)
        tex_packs.append(("mat_metallic", True, ab, ob, nb))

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
        "asset": {"version": "2.0", "generator": "build_eternian_trade_cargo.py"},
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
# 3. BUILD 5 CULTURAL PACKAGING TRIADS & APPEND NON-DESTRUCTIVELY TO `cultural_packaging_kit.glb`
# ===========================================================================================================

def build_eternian_packaging_triads() -> List[Tuple[str, TC.PropMeshBuilder, TC.PropMeshBuilder, TC.PropMeshBuilder]]:
    triads = []

    # 1. `eternian`: Octagonal closed-eye porcelain/gold seal + State-Black urushi/gold plaque + celadon-gold silk ribbons
    m_tag = TC.PropMeshBuilder("Tag_eternian")
    oct_t = [(0.056 * math.cos(k * TAU / 8.0 + math.pi / 8.0), 0.056 * math.sin(k * TAU / 8.0 + math.pi / 8.0)) for k in range(8)]
    m_tag.add_polygon_extrusion("etn_office_seal", oct_t, -0.001, 0.010, bevel=0.002)
    m_tag.add_torus("placer_gold", 0.042, 0.004, n_maj=8, n_min=4, axis="z", offset=(0.0, 0.0, 0.011))

    m_seal = TC.PropMeshBuilder("Seal_eternian")
    oct_s = [(0.045 * math.cos(k * TAU / 8.0 + math.pi / 8.0), 0.045 * math.sin(k * TAU / 8.0 + math.pi / 8.0)) for k in range(8)]
    m_seal.add_polygon_extrusion("etn_heir_urushi_seal", oct_s, -0.001, 0.009, bevel=0.002)
    m_seal.add_cylinder("lux_celadon_glaze", 0.020, 0.017, 0.006, n_seg=8, axis="z", center=(0.0, 0.0, 0.012))

    m_cloth = TC.PropMeshBuilder("Cloth_eternian")
    m_cloth.add_torus("placer_gold", 0.013, 0.004, n_maj=10, n_min=4, axis="z", offset=(0.0, 0.028, 0.008))
    for sx, rot_a in ((-0.014, 0.14), (0.014, -0.14)):
        m_cloth.add_trapezoid_prism("etn_celadon_silk", (0.018, 0.005), (0.024, 0.006), 0.054, center=(sx, -0.006, 0.011), rot=rot_z(rot_a))
        m_cloth.add_box("placer_gold", (0.024, 0.005, 0.007), center=(sx * 1.25, -0.032, 0.011), rot=rot_z(rot_a))
    triads.append(("eternian", m_tag, m_seal, m_cloth))

    # 2. `hayrant`: Highland *Utari* closed-eye plaque + shedded Mirabilis porcelain insulator seal + shaved-willow & teal cord
    m_tag = TC.PropMeshBuilder("Tag_hayrant")
    sh_pts = [(-0.046, 0.056), (0.046, 0.056), (0.052, -0.018), (0.0, -0.058), (-0.052, -0.018)]
    m_tag.add_polygon_extrusion("hayrant_utari_seal", sh_pts, -0.001, 0.010, bevel=0.002)
    m_tag.add_torus("coin_silver", 0.030, 0.004, n_maj=10, n_min=4, axis="z", offset=(0.0, 0.012, 0.011))

    m_seal = TC.PropMeshBuilder("Seal_hayrant")
    disc_h = [(0.044 * math.cos(k * TAU / 12.0), 0.044 * math.sin(k * TAU / 12.0)) for k in range(12)]
    m_seal.add_polygon_extrusion("hayrant_utari_seal", disc_h, -0.001, 0.008, bevel=0.002)
    m_seal.add_cylinder("mirabilis_white_porcelain", 0.022, 0.016, 0.008, n_seg=12, axis="z", center=(0.0, 0.0, 0.011))

    m_cloth = TC.PropMeshBuilder("Cloth_hayrant")
    m_cloth.add_torus("coin_silver", 0.013, 0.004, n_maj=9, n_min=4, axis="z", offset=(0.0, 0.028, 0.008))
    for sx in (-0.014, 0.014):
        m_cloth.add_trapezoid_prism("hayrant_teal_cloth", (0.016, 0.005), (0.022, 0.006), 0.050, center=(sx, -0.005, 0.011), rot=rot_z(sx * 9.0))
        m_cloth.add_ellipsoid("birch_bark_pale", (0.008, 0.020, 0.005), center=(sx * 1.35, -0.022, 0.014), n_seg=8, n_rings=4)
    triads.append(("hayrant", m_tag, m_seal, m_cloth))

    # 3. `farside`: Cobalt `shop` click-tally board + iridescent pelagic nacre shell seal + kelp-indigo cordage
    m_tag = TC.PropMeshBuilder("Tag_farside")
    fs_pts = [(-0.052, 0.044), (0.052, 0.044), (0.058, 0.0), (0.052, -0.044), (-0.052, -0.044), (-0.058, 0.0)]
    m_tag.add_polygon_extrusion("farside_shop_seal", fs_pts, -0.001, 0.010, bevel=0.002)
    m_tag.add_cylinder("cast_bronze", 0.006, 0.005, 0.006, n_seg=8, axis="z", center=(-0.042, 0.0, 0.012))
    m_tag.add_cylinder("cast_bronze", 0.006, 0.005, 0.006, n_seg=8, axis="z", center=(0.042, 0.0, 0.012))

    m_seal = TC.PropMeshBuilder("Seal_farside")
    sh_p = [(0.045 * math.cos(k * TAU / 14.0), 0.045 * math.sin(k * TAU / 14.0)) for k in range(14)]
    m_seal.add_polygon_extrusion("farside_nacre_disc", sh_p, -0.001, 0.008, bevel=0.002)
    m_seal.add_torus("cast_bronze", 0.032, 0.0038, n_maj=12, n_min=4, axis="z", offset=(0.0, 0.0, 0.010))

    m_cloth = TC.PropMeshBuilder("Cloth_farside")
    m_cloth.add_torus("hemp_rope", 0.014, 0.0045, n_maj=10, n_min=4, axis="z", offset=(0.0, 0.028, 0.008))
    for sx in (-0.013, 0.013):
        m_cloth.add_trapezoid_prism("cloth_indigo", (0.017, 0.005), (0.022, 0.006), 0.052, center=(sx, -0.006, 0.011), rot=rot_z(sx * 8.0))
    m_cloth.add_ellipsoid("farside_nacre_disc", (0.012, 0.012, 0.006), center=(0.0, 0.014, 0.013), n_seg=10, n_rings=4)
    triads.append(("farside", m_tag, m_seal, m_cloth))

    # 4. `battered_isle`: Anti-Sanctum Inversion — rustproof cupronickel, OPEN-EYED figurehead & Latin block-press (`0` gold!)
    m_tag = TC.PropMeshBuilder("Tag_battered_isle")
    bt_pts = [(-0.050, 0.052), (0.050, 0.052), (0.050, -0.034), (0.0, -0.056), (-0.050, -0.034)]
    m_tag.add_polygon_extrusion("battered_rebel_seal", bt_pts, -0.001, 0.010, bevel=0.002)
    for rx, ry in ((-0.038, 0.040), (0.038, 0.040), (-0.038, -0.024), (0.038, -0.024)):
        m_tag.add_cylinder("battered_cupronickel", 0.005, 0.0045, 0.006, n_seg=6, axis="z", center=(rx, ry, 0.012))

    m_seal = TC.PropMeshBuilder("Seal_battered_isle")
    hx_b = [(0.044 * math.cos(k * TAU / 6.0), 0.044 * math.sin(k * TAU / 6.0)) for k in range(6)]
    m_seal.add_polygon_extrusion("battered_cupronickel", hx_b, -0.001, 0.008, bevel=0.002)
    m_seal.add_box("battered_rebel_seal", (0.050, 0.050, 0.006), center=(0.0, 0.0, 0.010))

    m_cloth = TC.PropMeshBuilder("Cloth_battered_isle")
    m_cloth.add_torus("battered_cupronickel", 0.014, 0.0045, n_maj=10, n_min=4, axis="z", offset=(0.0, 0.028, 0.008))
    for sx in (-0.013, 0.013):
        m_cloth.add_box("battered_indigo_cord", (0.018, 0.052, 0.007), center=(sx, -0.006, 0.011), rot=rot_z(sx * 8.5))
    triads.append(("battered_isle", m_tag, m_seal, m_cloth))

    # 5. `yusar_wheel`: Pale Carcosan electrum-gold & obsidian Shumari/Wheel warning seal + voltaic Ley cell & crimson silk
    m_tag = TC.PropMeshBuilder("Tag_yusar_wheel")
    yw_pts = [(-0.048, 0.054), (0.048, 0.054), (0.056, 0.0), (0.048, -0.054), (-0.048, -0.054), (-0.056, 0.0)]
    m_tag.add_polygon_extrusion("yusar_wheel_seal", yw_pts, -0.001, 0.010, bevel=0.002)
    m_tag.add_torus("brass_machined", 0.036, 0.004, n_maj=12, n_min=4, axis="z", offset=(0.0, 0.0, 0.011))

    m_seal = TC.PropMeshBuilder("Seal_yusar_wheel")
    oc_y = [(0.044 * math.cos(k * TAU / 8.0), 0.044 * math.sin(k * TAU / 8.0)) for k in range(8)]
    m_seal.add_polygon_extrusion("yusar_wheel_seal", oc_y, -0.001, 0.008, bevel=0.002)
    m_seal.add_cylinder("voltaic_ley_cyan_cell", 0.018, 0.016, 0.007, n_seg=10, axis="z", center=(0.0, 0.0, 0.011))

    m_cloth = TC.PropMeshBuilder("Cloth_yusar_wheel")
    m_cloth.add_torus("brass_machined", 0.013, 0.004, n_maj=10, n_min=4, axis="z", offset=(0.0, 0.028, 0.008))
    for sx, rot_a in ((-0.014, 0.14), (0.014, -0.14)):
        m_cloth.add_trapezoid_prism("yusar_crimson_silk", (0.018, 0.005), (0.024, 0.006), 0.052, center=(sx, -0.006, 0.011), rot=rot_z(rot_a))
    triads.append(("yusar_wheel", m_tag, m_seal, m_cloth))

    return triads


def append_triads_to_packaging_kit(
    kit_path: Path,
    triads: List[Tuple[str, TC.PropMeshBuilder, TC.PropMeshBuilder, TC.PropMeshBuilder]],
    tile_lib: Dict[str, TC.TileData],
) -> Tuple[int, int, int]:
    """Non-destructively appends 5 new culture triads onto `cultural_packaging_kit.glb`, preserving 100% of existing cultures."""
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
        assert len(new_bvs) == old_bvi
        new_bvs.append(nbv)
        new_blobs.append(raw)

    kept_scene_nodes = [
        ni for ni in j_old["scenes"][0]["nodes"]
        if j_old["nodes"][ni].get("name", "") not in owned_node_names
    ]
    kept_materials = [m for m in j_old.get("materials", []) if not m.get("name", "").startswith("mat_etn_e1_")]
    j_old["materials"] = kept_materials

    used_tiles = sorted({t for _, bt, bs, bc in triads for mb in (bt, bs, bc) for t in mb._pos.keys()})
    diel_t = [t for t in used_tiles if not tile_lib[t].is_metal]
    met_t = [t for t in used_tiles if tile_lib[t].is_metal]

    uv_map: Dict[str, Tuple[str, int, int, int, int]] = {}
    mat_idx_by_name: Dict[str, int] = {}

    def _add_kit_mat(mname: str, is_met: bool, tlist: List[str]) -> None:
        ab, ob, nb, mp = _pack_tile_sheet_jpeg(tlist, tile_lib, "mat_metallic" if is_met else "mat_dielectric", force_1k_cargo=False)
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
        _add_kit_mat("mat_etn_e1_diel", False, diel_t)
    if met_t:
        _add_kit_mat("mat_etn_e1_met", True, met_t)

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

    # Count distinct root Emblem_/Tag_ cultures matching KratorItemCatalog.available_packaging_cultures()!
    root_names = [j_old["nodes"][ni].get("name", "") for ni in kept_scene_nodes]
    distinct_cults = set()
    for rn in root_names:
        if rn.startswith("Emblem_"):
            distinct_cults.add(rn[len("Emblem_"):])
        elif rn.startswith("Tag_"):
            distinct_cults.add(rn[len("Tag_"):])
    return len(kept_scene_nodes), added_nodes, len(distinct_cults)


# ===========================================================================================================
# 4. BUILD ALL 7 GROUNDED 1K PBR TRADE CARGO `.glb` PROPS (`min_y == 0.0000`)
# ===========================================================================================================

def build_7_eternian_cargo_props(tile_lib: Dict[str, TC.TileData]) -> List[Tuple[str, int, np.ndarray, np.ndarray]]:
    OUT_TRADE_DIR.mkdir(parents=True, exist_ok=True)
    specs: List[Tuple[str, Tuple[float, float, float], TC.PropMeshBuilder, List[TC.SocketSpec]]] = []

    # 1. `lux_celadon_porcelain_jar_crate.glb` (0.50 x 0.42 x 0.40 m)
    m = TC.PropMeshBuilder("lux_celadon_porcelain_jar_crate")
    m.add_box("cedar_warm", (0.485, 0.028, 0.405), center=(0.0, 0.014, 0.0))
    for sx in (-0.228, 0.228):
        for sz in (-0.188, 0.188):
            m.add_box("hardwood_dark", (0.030, 0.26, 0.030), center=(sx, 0.145, sz))
            m.add_box("cast_bronze", (0.036, 0.042, 0.036), center=(sx, 0.258, sz))
    for sy in (0.09, 0.21):
        for sz in (-0.194, 0.194):
            m.add_box("cedar_warm", (0.494, 0.036, 0.016), center=(0.0, sy, sz))
        for sx in (-0.234, 0.234):
            m.add_box("cedar_warm", (0.016, 0.036, 0.414), center=(sx, sy, 0.0))
    m.add_box("frostoat_straw", (0.44, 0.12, 0.36), center=(0.0, 0.095, 0.0))
    # 4 crackle-glazed Lux jade-celadon porcelain baluster jars w/ gold-rimmed lids
    for jx in (-0.115, 0.115):
        for jz in (-0.088, 0.088):
            m.add_lathe("lux_celadon_glaze", [(0.0, 0.13), (0.068, 0.17), (0.084, 0.26), (0.056, 0.34), (0.062, 0.37), (0.0, 0.37)], n_seg=14, offset=(jx, 0.0, jz))
            m.add_cylinder("placer_gold", 0.065, 0.062, 0.018, n_seg=12, center=(jx, 0.378, jz))
    m.add_box("etn_office_seal", (0.14, 0.085, 0.014), center=(0.0, 0.15, 0.202))
    sk = m.normalize_to_envelope((0.50, 0.42, 0.40), _make_cargo_sockets(
        front_xyz=(0.0, 0.15, 0.208), top_xyz=(0.115, 0.395, 0.088), tie_xyz=(0.228, 0.258, 0.198),
    ))
    specs.append(("lux_celadon_porcelain_jar_crate", (0.50, 0.42, 0.40), m, sk))

    # 2. `tone_champagne_urushi_case.glb` (0.52 x 0.38 x 0.36 m)
    m = TC.PropMeshBuilder("tone_champagne_urushi_case")
    m.add_box("sanctum_black_urushi", (0.50, 0.20, 0.36), center=(0.0, 0.10, 0.0))
    for sx in (-0.242, 0.242):
        for sz in (-0.172, 0.172):
            m.add_box("placer_gold", (0.032, 0.206, 0.032), center=(sx, 0.103, sz))
    m.add_box("etn_celadon_silk", (0.46, 0.030, 0.32), center=(0.0, 0.195, 0.0))
    # 6 green-glass gold-foiled Tone sparkling champagne bottles rising from celadon-velvet rack
    for bx in (-0.15, 0.0, 0.15):
        for bz in (-0.075, 0.075):
            m.add_lathe("tone_bottle_glass", [(0.0, 0.18), (0.044, 0.19), (0.044, 0.27), (0.018, 0.32), (0.016, 0.35), (0.0, 0.35)], n_seg=12, offset=(bx, 0.0, bz))
            m.add_cylinder("placer_gold", 0.018, 0.017, 0.038, n_seg=10, center=(bx, 0.340, bz))
    m.add_box("etn_heir_urushi_seal", (0.15, 0.09, 0.014), center=(0.0, 0.105, 0.184))
    sk = m.normalize_to_envelope((0.52, 0.38, 0.36), _make_cargo_sockets(
        front_xyz=(0.0, 0.105, 0.190), top_xyz=(0.0, 0.358, 0.075), tie_xyz=(0.242, 0.195, 0.178),
    ))
    specs.append(("tone_champagne_urushi_case", (0.52, 0.38, 0.36), m, sk))

    # 3. `eternian_mulberry_paper_ream_bale.glb` (0.50 x 0.40 x 0.36 m)
    m = TC.PropMeshBuilder("eternian_mulberry_paper_ream_bale")
    m.add_box("rattan_cane", (0.49, 0.032, 0.39), center=(0.0, 0.016, 0.0))
    for iy_r in range(3):
        m.add_box("mulberry_paper_edges", (0.45 - 0.008 * iy_r, 0.082, 0.35 - 0.006 * iy_r), center=(0.0, 0.075 + iy_r * 0.088, 0.0))
    m.add_box("cloth_indigo", (0.465, 0.06, 0.365), center=(0.0, 0.295, 0.0))
    m.add_box("rattan_cane", (0.485, 0.024, 0.385), center=(0.0, 0.328, 0.0))
    for sz_s in (-0.09, 0.0, 0.09):
        m.add_cylinder("mulberry_paper_edges", 0.026, 0.026, 0.42, n_seg=12, axis="x", center=(0.0, 0.352, sz_s))
        m.add_cylinder("etn_celadon_silk", 0.028, 0.028, 0.06, n_seg=12, axis="x", center=(0.0, 0.352, sz_s))
    for sx in (-0.15, 0.15):
        m.add_torus("hemp_rope", 0.195, 0.011, n_maj=16, n_min=5, axis="x", scale_xz=(0.88, 1.02), offset=(sx, 0.18, 0.0))
        m.add_box("cast_bronze", (0.026, 0.34, 0.398), center=(sx * 0.65, 0.17, 0.0))
    m.add_box("etn_office_seal", (0.15, 0.095, 0.015), center=(0.0, 0.18, 0.192))
    sk = m.normalize_to_envelope((0.50, 0.40, 0.36), _make_cargo_sockets(
        front_xyz=(0.0, 0.18, 0.198), top_xyz=(0.0, 0.358, 0.0), tie_xyz=(0.15, 0.33, 0.196),
    ))
    specs.append(("eternian_mulberry_paper_ream_bale", (0.50, 0.40, 0.36), m, sk))

    # 4. `jimjam_alabaster_onyx_tracery_crate.glb` (0.56 x 0.42 x 0.42 m)
    m = TC.PropMeshBuilder("jimjam_alabaster_onyx_tracery_crate")
    for sz in (-0.168, 0.168):
        m.add_box("hardwood_dark", (0.545, 0.038, 0.058), center=(0.0, 0.019, sz))
    for sx in (-0.238, 0.238):
        m.add_box("hardwood_dark", (0.046, 0.038, 0.405), center=(sx, 0.048, 0.0))
        m.add_tube("cedar_warm", (sx, 0.055, -0.178), (sx, 0.375, -0.036), 0.020, 0.018, n_seg=10)
        m.add_tube("cedar_warm", (sx, 0.055, 0.178), (sx, 0.375, 0.036), 0.020, 0.018, n_seg=10)
        m.add_box("placer_gold", (0.054, 0.036, 0.106), center=(sx, 0.382, 0.0))
        m.add_torus("hemp_rope", 0.165, 0.010, n_maj=14, n_min=4, axis="x", offset=(sx * 0.72, 0.22, 0.0))
    m.add_box("etn_celadon_silk", (0.48, 0.028, 0.24), center=(0.0, 0.072, 0.0))
    # 3 carved Deco-Gothic/Jimjam stone tracery slabs: translucent alabaster flanking banded State-Black onyx + pierced ogee arches!
    for sz_s, smat, sh_s in ((-0.058, "jimjam_translucent_alabaster", 0.32), (0.0, "jimjam_banded_onyx", 0.335), (0.058, "jimjam_translucent_alabaster", 0.32)):
        m.add_box(smat, (0.43, sh_s, 0.030), center=(0.0, 0.075 + 0.5 * sh_s, sz_s))
    for tx_r in (-0.105, 0.105):
        m.add_torus("jimjam_translucent_alabaster", 0.068, 0.013, n_maj=14, n_min=5, axis="z", offset=(tx_r, 0.26, 0.078))
    m.add_torus("placer_gold", 0.048, 0.010, n_maj=12, n_min=4, axis="z", offset=(0.0, 0.28, 0.080))
    m.add_box("etn_office_seal", (0.14, 0.088, 0.014), center=(0.0, 0.165, 0.150), rot=rot_x(-0.35))
    sk = m.normalize_to_envelope((0.56, 0.42, 0.42), _make_cargo_sockets(
        front_xyz=(0.0, 0.165, 0.158), top_xyz=(0.0, 0.415, 0.0), tie_xyz=(0.238, 0.382, 0.055),
    ))
    specs.append(("jimjam_alabaster_onyx_tracery_crate", (0.56, 0.42, 0.42), m, sk))

    # 5. `farside_kelp_potash_coral_lime_barrel.glb` (0.42 x 0.42 x 0.48 m)
    m = TC.PropMeshBuilder("farside_kelp_potash_coral_lime_barrel")
    m.add_lathe("timber_stave", [
        (0.0, 0.0), (0.172, 0.0), (0.205, 0.14), (0.208, 0.28),
        (0.188, 0.44), (0.172, 0.472), (0.155, 0.472), (0.155, 0.425), (0.0, 0.425),
    ], n_seg=18)
    for hy, hr, hmat in ((0.075, 0.188, "rattan_cane"), (0.235, 0.208, "cast_bronze"), (0.395, 0.194, "rattan_cane")):
        m.add_torus(hmat, hr, 0.012, n_maj=18, n_min=5, offset=(0.0, hy, 0.0))
    # Divided pelagic barrel head: calcined white coral-lime + dark wineweed kelp-potash cakes + nacre tally
    m.add_ellipsoid("calcined_coral_lime", (0.078, 0.032, 0.135), center=(-0.055, 0.435, 0.0), n_seg=12, n_rings=5, flat_bottom=True)
    m.add_ellipsoid("kelp_potash_ash", (0.078, 0.032, 0.135), center=(0.055, 0.435, 0.0), n_seg=12, n_rings=5, flat_bottom=True)
    m.add_box("cedar_warm", (0.018, 0.038, 0.30), center=(0.0, 0.445, 0.0))
    m.add_box("farside_shop_seal", (0.13, 0.088, 0.014), center=(0.0, 0.235, 0.204))
    sk = m.normalize_to_envelope((0.42, 0.42, 0.48), _make_cargo_sockets(
        front_xyz=(0.0, 0.235, 0.210), top_xyz=(0.0, 0.465, 0.0), tie_xyz=(0.115, 0.395, 0.175),
    ))
    specs.append(("farside_kelp_potash_coral_lime_barrel", (0.42, 0.42, 0.48), m, sk))

    # 6. `mirabilis_hv_insulator_saltpeter_crate.glb` (0.54 x 0.42 x 0.40 m)
    m = TC.PropMeshBuilder("mirabilis_hv_insulator_saltpeter_crate")
    m.add_box("birch_bark_pale", (0.52, 0.030, 0.40), center=(0.0, 0.015, 0.0))
    for sx in (-0.242, 0.242):
        for sz in (-0.185, 0.185):
            m.add_box("cedar_warm", (0.032, 0.26, 0.032), center=(sx, 0.145, sz))
            m.add_box("coin_silver", (0.038, 0.045, 0.038), center=(sx, 0.258, sz))
    for sy in (0.09, 0.21):
        for sz in (-0.192, 0.192):
            m.add_box("timber_stave", (0.528, 0.036, 0.016), center=(0.0, sy, sz))
        for sx in (-0.248, 0.248):
            m.add_box("timber_stave", (0.016, 0.036, 0.408), center=(sx, sy, 0.0))
    m.add_box("frostoat_straw", (0.47, 0.12, 0.35), center=(0.0, 0.095, 0.0))
    # 2 triple-shedded white Mirabilis HV porcelain petticoat insulators + sealed Kep-Kotan saltpeter stoneware jar!
    for ix_m in (-0.145, 0.0):
        m.add_lathe("mirabilis_white_porcelain", [
            (0.0, 0.14), (0.068, 0.18), (0.036, 0.21), (0.068, 0.25), (0.036, 0.28), (0.064, 0.32), (0.028, 0.37), (0.0, 0.37)
        ], n_seg=14, offset=(ix_m, 0.0, 0.0))
        m.add_cylinder("coin_silver", 0.024, 0.022, 0.025, n_seg=10, center=(ix_m, 0.380, 0.0))
    m.add_lathe("stoneware_glaze", [(0.0, 0.14), (0.072, 0.18), (0.078, 0.29), (0.052, 0.35), (0.0, 0.35)], n_seg=14, offset=(0.148, 0.0, 0.0))
    m.add_ellipsoid("white_flour", (0.048, 0.028, 0.048), center=(0.148, 0.358, 0.0), n_seg=10, n_rings=4)
    m.add_box("hayrant_warning_board", (0.15, 0.09, 0.014), center=(0.0, 0.15, 0.200))
    sk = m.normalize_to_envelope((0.54, 0.42, 0.40), _make_cargo_sockets(
        front_xyz=(0.0, 0.15, 0.206), top_xyz=(0.0, 0.392, 0.0), tie_xyz=(0.242, 0.258, 0.195),
    ))
    specs.append(("mirabilis_hv_insulator_saltpeter_crate", (0.54, 0.42, 0.40), m, sk))

    # 7. `yusar_cybernetics_energy_cell_rack.glb` (0.52 x 0.40 x 0.38 m)
    m = TC.PropMeshBuilder("yusar_cybernetics_energy_cell_rack")
    m.add_box("oiled_iron", (0.50, 0.036, 0.38), center=(0.0, 0.018, 0.0))
    for sx in (-0.232, 0.232):
        for sz in (-0.172, 0.172):
            m.add_tube("oiled_iron", (sx, 0.03, sz), (sx, 0.33, sz), 0.018, 0.016, n_seg=8)
    m.add_box("brass_machined", (0.506, 0.028, 0.386), center=(0.0, 0.335, 0.0))
    # 3 glowing cyan voltaic Ley-energy cells + chrome cybernetic servo-forearm module
    for cx_c in (-0.15, -0.02, 0.11):
        m.add_cylinder("voltaic_ley_cyan_cell", 0.048, 0.048, 0.25, n_seg=14, center=(cx_c, 0.175, -0.04))
        m.add_cylinder("brass_machined", 0.052, 0.052, 0.026, n_seg=14, center=(cx_c, 0.305, -0.04))
    m.add_tube("bright_steel", (-0.16, 0.12, 0.095), (0.16, 0.15, 0.095), 0.032, 0.024, n_seg=10)
    m.add_torus("copper_hammered", 0.036, 0.008, n_maj=12, n_min=4, axis="x", offset=(0.0, 0.135, 0.095))
    m.add_box("yusar_wheel_seal", (0.145, 0.088, 0.014), center=(0.0, 0.18, 0.192))
    sk = m.normalize_to_envelope((0.52, 0.40, 0.38), _make_cargo_sockets(
        front_xyz=(0.0, 0.18, 0.198), top_xyz=(-0.02, 0.352, -0.04), tie_xyz=(0.232, 0.335, 0.188),
    ))
    specs.append(("yusar_cybernetics_energy_cell_rack", (0.52, 0.40, 0.38), m, sk))

    results = []
    for cname, target_wdh, mb, sockets in specs:
        out_p = OUT_TRADE_DIR / f"{cname}.glb"
        tris, nbytes, bmin, bmax = export_cargo_glb_1k_pbr(out_p, cname, mb, sockets, tile_lib)
        span = bmax - bmin
        assert abs(float(bmin[1])) <= 1e-4, f"{cname}: min_y={bmin[1]} != 0.0000"
        assert 250 <= tris <= 1500, f"{cname}: tris={tris} outside [250, 1500]"
        results.append((cname, tris, bmin, bmax))
        print(
            f"  [CARGO] {cname + '.glb':<42} | {tris:4d} tris | "
            f"{span[0]:.3f}x{span[2]:.3f}x{span[1]:.3f} m | min_y={bmin[1]:+.5f} | {nbytes / 1024.0:.1f} KB"
        )
    return results


def main() -> None:
    print("=== [E1 Part B] Building 5 Cultural Packaging Triads + 7 Grounded 1K PBR Trade Cargo Props ===")
    tile_lib = TC.synthesize_tile_library()
    register_eternian_cargo_tiles(tile_lib)

    triads = build_eternian_packaging_triads()
    tot_kit_nodes, added_nodes, n_cults = append_triads_to_packaging_kit(KIT_GLB_PATH, triads, tile_lib)
    print(
        f"  [KIT]   Updated {KIT_GLB_PATH.name}: {tot_kit_nodes} total root Node3Ds "
        f"(+{added_nodes} nodes -> {n_cults} distinct cultures)"
    )

    cargo_res = build_7_eternian_cargo_props(tile_lib)
    assert len(cargo_res) == 7
    print("[OK] All 7 1K PBR Trade Cargo .glbs & cultural_packaging_kit.glb passed assert_glb_100pct_pbr!")


if __name__ == "__main__":
    main()
