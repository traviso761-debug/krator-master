#!/usr/bin/env python3
"""
godot/tools/build_eternian_stations.py
Deterministic 100%-1K-PBR Procedural Builder for 10 Family B (`Pivot_*`) Hero Stations
for the Eternal State (Eternia, Lux, Farside), Hayrant (*Sutar-Pira* & Sheritu),
Battered Isle, and The Wheel (Yusar Cyberlich):

  1. eternian_anker_clock_parade_rig.glb         (tracks Sun + Gas Giant + 6 Moons, 0 planets, closed-eyed rank figures!)
  2. eternian_pneumatic_tube_dispatch_rig.glb    (`office:letter` porcelain plaque w/ vermilion frame!)
  3. eternian_talking_head_terminal_rig.glb      (faceted bronze/alabaster ancestor head w/ #6ff2ff cyan strip & jaw shutter!)
  4. eternian_canal_miter_lock_winch_rig.glb     (`office:water` canal miter-lock winch & sluice rack!)
  5. lux_celadon_dragon_kiln_damper_rig.glb      (`house:bowl` cobalt banner & counterweighted damper!)
  6. farside_kelp_potash_calciner_rig.glb        (rotary kelp-ash calciner & Farside click sa-ma `salt` tally!)
  7. hayrant_cyber_totem_resonator_rig.glb       (100% closed-eye Sutar-Pira totem + HV celadon insulators + nephrite chimes!)
  8. hayrant_sheritu_larch_flume_gate_rig.glb    (Sheritu fur-larch escarpment flume paddlewheel & sluice gate!)
  9. battered_port_tsunami_cliff_hoist_rig.glb   (90-second twin-chain lugger hoist + nickel-bronze tsunami gong + open-eyed figurehead!)
  10. wheel_cyberlich_phylactery_cradle_rig.glb  (rotary cryo-biogel chassis-swap & 4-arm neural-busbar communion rig!)

Outputs to: `godot/data/stations/eternian_state/*.glb`
"""

from __future__ import annotations

import math
import os
import sys
from pathlib import Path
from typing import Dict, List, Sequence, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import numpy as np
from PIL import Image, ImageDraw

TOOLS_DIR = Path(__file__).resolve().parent
if str(TOOLS_DIR) not in sys.path:
    sys.path.insert(0, str(TOOLS_DIR))

from _trailside_pbr import (
    TAU,
    MultiMatMeshBuilder,
    PBRMatSpec,
    REPO_ROOT,
    SceneNodeSpec,
    assert_glb_100pct_pbr,
    build_convex_box_collider,
    export_pbr_setpieces_glb,
    rot_x,
    rot_y,
    rot_z,
)
from _eternian_script_svg import (
    SCHEMES as ET_SCHEMES,
    draw_closed_eye_medallion_pil,
    draw_eternian_board_pil,
)

OUT_DIR = REPO_ROOT / "godot" / "data" / "stations" / "eternian_state"


# ==============================================================================
# 1. CANONICAL 72-SIGN ETERNIAN, HAYRANT UTARI, BATTERED ISLE & YUSAR PLAQUES
# ==============================================================================

def _make_eternian_plaque_painter(
    items: Sequence[str],
    scheme: str = "office",
    direction: str = "h",
    with_medallion: bool = True,
):
    """Renders a 1024x1024 1K PBR plaque using the expanded 72-sign Eternal State script
    and optional 100% closed-eye ancestor medallion (0% sun-rays!)."""
    def _paint(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
        S = alb.shape[0]
        pal = ET_SCHEMES.get(scheme, ET_SCHEMES["office"])
        im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
        hm = Image.new("L", (S, S), 128)
        dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
        dc.rectangle([16, 16, S - 16, S - 16], fill=pal["bg"], outline=pal["seal"], width=22)
        dc.rectangle([48, 48, S - 48, S - 48], outline=pal["ink"], width=8)
        dh.rectangle([16, 16, S - 16, S - 16], outline=224, width=22)
        if with_medallion:
            draw_closed_eye_medallion_pil(
                dc, dh, S * 0.5, S * 0.25, S * 0.13,
                rim_rgb=pal["gold"] if scheme == "heir" else pal["seal"],
                face_rgb=pal["bg"],
                slit_rgb=pal["ink"],
                h_val=228,
            )
            text_box = (84, int(S * 0.43), S - 84, S - 84)
        else:
            text_box = (84, 84, S - 84, S - 84)
        draw_eternian_board_pil(dc, dh, items, text_box, direction=direction, scheme=scheme, h_val=226, fill_bg=False)
        alb[:] = np.asarray(im, np.float32) / 255.0
        h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.88
    return _paint


def _draw_latin_block_word(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, word: str,
                           box: Tuple[float, float, float, float], col: Tuple[int, int, int], h_val: int = 226) -> None:
    """Deterministic geometric vector strokes for Battered Isle / Yusar forbidden Latin capitals."""
    x0, y0, x1, y1 = box
    n = max(1, len(word))
    slot = (x1 - x0) / n
    ch_h = y1 - y0
    lw = max(4, int(round(min(slot, ch_h) * 0.16)))
    strokes = {
        "A": [((0.0, 1.0), (0.5, 0.0), (1.0, 1.0)), ((0.2, 0.62), (0.8, 0.62))],
        "C": [((1.0, 0.0), (0.0, 0.0), (0.0, 1.0), (1.0, 1.0))],
        "E": [((1.0, 0.0), (0.0, 0.0), (0.0, 1.0), (1.0, 1.0)), ((0.0, 0.5), (0.78, 0.5))],
        "F": [((1.0, 0.0), (0.0, 0.0), (0.0, 1.0)), ((0.0, 0.5), (0.78, 0.5))],
        "G": [((1.0, 0.0), (0.0, 0.0), (0.0, 1.0), (1.0, 1.0), (1.0, 0.52), (0.52, 0.52))],
        "H": [((0.0, 0.0), (0.0, 1.0)), ((1.0, 0.0), (1.0, 1.0)), ((0.0, 0.5), (1.0, 0.5))],
        "I": [((0.15, 0.0), (0.85, 0.0)), ((0.5, 0.0), (0.5, 1.0)), ((0.15, 1.0), (0.85, 1.0))],
        "K": [((0.0, 0.0), (0.0, 1.0)), ((1.0, 0.0), (0.0, 0.5), (1.0, 1.0))],
        "L": [((0.0, 0.0), (0.0, 1.0), (1.0, 1.0))],
        "N": [((0.0, 1.0), (0.0, 0.0), (1.0, 1.0), (1.0, 0.0))],
        "O": [((0.0, 0.0), (1.0, 0.0), (1.0, 1.0), (0.0, 1.0), (0.0, 0.0))],
        "P": [((0.0, 1.0), (0.0, 0.0), (1.0, 0.0), (1.0, 0.48), (0.0, 0.48))],
        "R": [((0.0, 1.0), (0.0, 0.0), (1.0, 0.0), (1.0, 0.48), (0.0, 0.48)), ((0.45, 0.48), (1.0, 1.0))],
        "S": [((1.0, 0.0), (0.0, 0.0), (0.0, 0.5), (1.0, 0.5), (1.0, 1.0), (0.0, 1.0))],
        "T": [((0.0, 0.0), (1.0, 0.0)), ((0.5, 0.0), (0.5, 1.0))],
        "U": [((0.0, 0.0), (0.0, 1.0), (1.0, 1.0), (1.0, 0.0))],
        "V": [((0.0, 0.0), (0.5, 1.0), (1.0, 0.0))],
        "W": [((0.0, 0.0), (0.25, 1.0), (0.5, 0.35), (0.75, 1.0), (1.0, 0.0))],
        "X": [((0.0, 0.0), (1.0, 1.0)), ((1.0, 0.0), (0.0, 1.0))],
        "Y": [((0.0, 0.0), (0.5, 0.5), (1.0, 0.0)), ((0.5, 0.5), (0.5, 1.0))],
        "9": [((1.0, 0.5), (0.0, 0.5), (0.0, 0.0), (1.0, 0.0), (1.0, 1.0), (0.0, 1.0))],
        "0": [((0.0, 0.0), (1.0, 0.0), (1.0, 1.0), (0.0, 1.0), (0.0, 0.0)), ((0.0, 1.0), (1.0, 0.0))],
        "-": [((0.15, 0.5), (0.85, 0.5))],
    }
    for idx, ch in enumerate(word.upper()):
        if ch == " " or ch not in strokes:
            continue
        gx = x0 + idx * slot + slot * 0.14
        gw = slot * 0.72
        for seg in strokes[ch]:
            pts = [(gx + px * gw, y0 + py * ch_h) for px, py in seg]
            dc.line(pts, fill=col, width=lw)
            dh.line(pts, fill=h_val, width=lw)


def _make_battered_isle_plaque_painter():
    """Battered Isle Seamount-Watch & Nine-Hull plaque: forbidden Latin 'IX HULLS / 90 SEC' + phonetic sa-ma."""
    def _paint(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
        S = alb.shape[0]
        im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
        hm = Image.new("L", (S, S), 128)
        dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
        bg = (42, 46, 52)
        nickel = (182, 192, 196)
        red = (184, 54, 42)
        white = (240, 236, 226)
        dc.rectangle([18, 18, S - 18, S - 18], fill=bg, outline=nickel, width=18)
        dh.rectangle([18, 18, S - 18, S - 18], outline=224, width=18)
        # Chiselled-blank horizontal bar at top (anti-Sanctum defiance: 0 closed-eye medallion!)
        dc.rectangle([160, 56, S - 160, 148], fill=(96, 100, 106), outline=nickel, width=6)
        for gx in range(190, S - 180, 48):
            dc.line([(gx, 68), (gx + 22, 136)], fill=(58, 60, 66), width=8)
            dh.line([(gx, 68), (gx + 22, 136)], fill=90, width=8)
        _draw_latin_block_word(dc, dh, "IX HULLS", (80, 190, S - 80, 360), white, 228)
        _draw_latin_block_word(dc, dh, "90 SEC", (120, 410, S - 120, 580), red, 228)
        draw_eternian_board_pil(dc, dh, ["~woke", "#90"], (120, 630, S - 120, S - 76), direction="h", scheme="shop", h_val=224, fill_bg=False)
        alb[:] = np.asarray(im, np.float32) / 255.0
        h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.88
    return _paint


def _make_yusar_wheel_plaque_painter():
    """Wheel Cyberlich Hub plaque: Yusar avoidance-speech 'CROOKSAY / LONGLIVE' + 8-spoke Wheel emblem."""
    def _paint(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
        S = alb.shape[0]
        im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
        hm = Image.new("L", (S, S), 128)
        dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
        dk = (32, 36, 42)
        yel = (228, 182, 48)
        cyan = (110, 242, 255)
        white = (238, 236, 230)
        dc.rectangle([16, 16, S - 16, S - 16], fill=dk, outline=yel, width=20)
        dh.rectangle([16, 16, S - 16, S - 16], outline=226, width=20)
        cx, cy, rr = S * 0.5, S * 0.50, S * 0.14
        dc.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=cyan, width=14)
        dh.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=228, width=14)
        for k in range(8):
            a = k * TAU / 8.0
            p1 = (cx + math.cos(a) * rr, cy + math.sin(a) * rr)
            dc.line([(cx, cy), p1], fill=yel, width=8)
            dh.line([(cx, cy), p1], fill=222, width=8)
        _draw_latin_block_word(dc, dh, "CROOKSAY", (76, 86, S - 76, 260), yel, 228)
        _draw_latin_block_word(dc, dh, "LONGLIVE", (76, S - 260, S - 76, S - 86), white, 228)
        alb[:] = np.asarray(im, np.float32) / 255.0
        h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.88
    return _paint


# ==============================================================================
# 2. 1024x1024 (1K) CULTURAL PBR MATERIAL PALETTES
# ==============================================================================

def build_station_materials() -> Dict[str, PBRMatSpec]:
    return {
        # Eternal State / Lux / Farside
        "et_onyx": PBRMatSpec("et_onyx", "stone.obsidian", tint=(0.15, 0.15, 0.17), keep=0.52, rough_bias=-0.14, metallic=0.0, tile_m=0.85, out_res=1024),
        "et_basalt": PBRMatSpec("et_basalt", "stone.basalt.polished", tint=(0.28, 0.28, 0.30), keep=0.58, rough_bias=0.04, metallic=0.0, tile_m=0.95, out_res=1024),
        "et_alabaster": PBRMatSpec("et_alabaster", "ceramic.mask.porcelain", tint=(0.94, 0.91, 0.85), keep=0.48, rough_bias=-0.08, metallic=0.0, tile_m=0.70, out_res=1024),
        "et_lime": PBRMatSpec("et_lime", "ceramic.mask.porcelain", tint=(0.91, 0.89, 0.83), keep=0.55, rough_bias=0.16, metallic=0.0, tile_m=0.85, out_res=1024),
        "et_celadon": PBRMatSpec("et_celadon", "ceramic.celadon.crackle", tint=(0.56, 0.74, 0.64), keep=0.55, rough_bias=-0.14, metallic=0.0, tile_m=0.55, out_res=1024),
        "et_porcelain": PBRMatSpec("et_porcelain", "ceramic.mask.porcelain", tint=(0.95, 0.94, 0.91), keep=0.45, rough_bias=-0.16, metallic=0.0, tile_m=0.55, out_res=1024),
        "et_terracotta": PBRMatSpec("et_terracotta", "ceramic.terracotta", tint=(0.72, 0.42, 0.28), keep=0.58, rough_bias=0.04, metallic=0.0, tile_m=0.55, out_res=1024),
        "et_urushi_black": PBRMatSpec("et_urushi_black", "wood.lacquer", tint=(0.11, 0.10, 0.11), keep=0.48, rough_bias=-0.18, metallic=0.0, tile_m=0.65, out_res=1024),
        "et_timber": PBRMatSpec("et_timber", "wood.mahogany", tint=(0.32, 0.22, 0.16), keep=0.58, rough_bias=0.02, metallic=0.0, tile_m=0.80, out_res=1024),
        "et_bronze": PBRMatSpec("et_bronze", "metal.bronze.cast", tint=(0.70, 0.54, 0.26), keep=0.55, rough_bias=-0.08, metallic=0.90, tile_m=0.55, out_res=1024),
        "et_gold": PBRMatSpec("et_gold", "metal.gold.sheet.beaten", tint=(0.90, 0.73, 0.28), keep=0.55, rough_bias=-0.14, metallic=0.94, tile_m=0.55, out_res=1024),
        "et_iron": PBRMatSpec("et_iron", "metal.iron.pitted", tint=(0.25, 0.26, 0.28), keep=0.56, rough_bias=0.04, metallic=0.88, tile_m=0.60, out_res=1024),
        "et_silver": PBRMatSpec("et_silver", "metal.ancient.white", tint=(0.82, 0.84, 0.87), keep=0.52, rough_bias=-0.12, metallic=0.90, tile_m=0.65, out_res=1024),
        "et_cyan_glow": PBRMatSpec("et_cyan_glow", "glass.moonglass", tint=(0.435, 0.949, 1.0), keep=0.30, rough_bias=-0.22, metallic=0.0, tile_m=0.45, out_res=1024, emissive_factor=[0.65, 1.65, 1.85]),
        "et_ember_glow": PBRMatSpec("et_ember_glow", "ground.mushroom.glow", tint=(0.98, 0.46, 0.14), keep=0.38, rough_bias=0.04, metallic=0.0, tile_m=0.45, out_res=1024, emissive_factor=[1.65, 0.58, 0.14]),
        "et_rope": PBRMatSpec("et_rope", "fibre.rope.twist", tint=(0.70, 0.58, 0.40), keep=0.62, rough_bias=0.06, metallic=0.0, tile_m=0.32, out_res=1024),

        # Hayrant, Battered Isle & Wheel Specialties
        "hy_larch": PBRMatSpec("hy_larch", "wood.carved", tint=(0.56, 0.32, 0.21), keep=0.58, rough_bias=0.02, metallic=0.0, tile_m=0.75, out_res=1024),
        "hy_nephrite": PBRMatSpec("hy_nephrite", "ceramic.celadon.crackle", tint=(0.18, 0.52, 0.36), keep=0.48, rough_bias=-0.14, metallic=0.0, tile_m=0.50, out_res=1024),
        "hy_plaid_cloth": PBRMatSpec("hy_plaid_cloth", "cloth.velvet.cut", tint=(0.60, 0.20, 0.18), keep=0.45, rough_bias=0.04, metallic=0.0, tile_m=0.48, out_res=1024),
        "bp_cupronickel": PBRMatSpec("bp_cupronickel", "metal.ancient.white", tint=(0.72, 0.76, 0.75), keep=0.55, rough_bias=-0.10, metallic=0.92, tile_m=0.60, out_res=1024),
        "bp_ochre_wood": PBRMatSpec("bp_ochre_wood", "wood.carved", tint=(0.72, 0.45, 0.22), keep=0.56, rough_bias=0.04, metallic=0.0, tile_m=0.65, out_res=1024),
        "yw_titanium": PBRMatSpec("yw_titanium", "metal.plate.riveted.painted", tint=(0.68, 0.72, 0.75), keep=0.50, rough_bias=-0.08, metallic=0.88, tile_m=0.70, out_res=1024),
        "yw_copper": PBRMatSpec("yw_copper", "metal.copper.mantra", tint=(0.78, 0.44, 0.24), keep=0.52, rough_bias=-0.08, metallic=0.90, tile_m=0.55, out_res=1024),
        "yw_biogel": PBRMatSpec("yw_biogel", "glass.moonglass", tint=(0.36, 0.94, 0.98), keep=0.35, rough_bias=-0.20, metallic=0.0, tile_m=0.50, out_res=1024, emissive_factor=[0.45, 1.45, 1.65]),

        # 10 Dedicated 1K Cultural Epigraphy Plaques (`wrap_repeat=False`)
        "plaque_anker_clock": PBRMatSpec(
            "plaque_anker_clock", "ceramic.mask.porcelain", tint=(0.94, 0.92, 0.88), keep=0.22, rough_bias=-0.12, metallic=0.0, wrap_repeat=False, out_res=1024,
            painter=_make_eternian_plaque_painter(["office:time", "#6"], scheme="office", with_medallion=True),
        ),
        "plaque_pneumatic_office": PBRMatSpec(
            "plaque_pneumatic_office", "ceramic.mask.porcelain", tint=(0.95, 0.94, 0.90), keep=0.22, rough_bias=-0.14, metallic=0.0, wrap_repeat=False, out_res=1024,
            painter=_make_eternian_plaque_painter(["office:letter"], scheme="office", with_medallion=True),
        ),
        "plaque_talking_head": PBRMatSpec(
            "plaque_talking_head", "ceramic.mask.porcelain", tint=(0.95, 0.94, 0.90), keep=0.22, rough_bias=-0.14, metallic=0.0, wrap_repeat=False, out_res=1024,
            painter=_make_eternian_plaque_painter(["office:word", "law"], scheme="office", with_medallion=True),
        ),
        "plaque_canal_lock": PBRMatSpec(
            "plaque_canal_lock", "stone.basalt.polished", tint=(0.60, 0.59, 0.56), keep=0.28, rough_bias=0.04, metallic=0.0, wrap_repeat=False, out_res=1024,
            painter=_make_eternian_plaque_painter(["office:water", "#1"], scheme="stone", with_medallion=True),
        ),
        "plaque_lux_bowl": PBRMatSpec(
            "plaque_lux_bowl", "cloth.velvet.cut", tint=(0.14, 0.26, 0.50), keep=0.25, rough_bias=0.04, metallic=0.0, wrap_repeat=False, out_res=1024,
            painter=_make_eternian_plaque_painter(["house:bowl"], scheme="shop", direction="v", with_medallion=True),
        ),
        "plaque_farside_salt": PBRMatSpec(
            "plaque_farside_salt", "stone.basalt.polished", tint=(0.58, 0.57, 0.54), keep=0.28, rough_bias=0.06, metallic=0.0, wrap_repeat=False, out_res=1024,
            painter=_make_eternian_plaque_painter(["salt", "~cqa"], scheme="stone", with_medallion=False),
        ),
        "plaque_hayrant_totem": PBRMatSpec(
            "plaque_hayrant_totem", "wood.lacquer", tint=(0.14, 0.14, 0.15), keep=0.25, rough_bias=-0.12, metallic=0.10, wrap_repeat=False, out_res=1024,
            painter=_make_eternian_plaque_painter(["!gold", "god", "~utari"], scheme="heir", with_medallion=True),
        ),
        "plaque_sheritu_flume": PBRMatSpec(
            "plaque_sheritu_flume", "ceramic.mask.porcelain", tint=(0.94, 0.92, 0.88), keep=0.22, rough_bias=-0.10, metallic=0.0, wrap_repeat=False, out_res=1024,
            painter=_make_eternian_plaque_painter(["wood", "water", "~utari"], scheme="office", with_medallion=True),
        ),
        "plaque_battered_hoist": PBRMatSpec(
            "plaque_battered_hoist", "metal.plate.riveted.painted", tint=(0.24, 0.26, 0.30), keep=0.25, rough_bias=0.0, metallic=0.45, wrap_repeat=False, out_res=1024,
            painter=_make_battered_isle_plaque_painter(),
        ),
        "plaque_wheel_phylactery": PBRMatSpec(
            "plaque_wheel_phylactery", "metal.plate.riveted.painted", tint=(0.20, 0.22, 0.26), keep=0.25, rough_bias=-0.06, metallic=0.50, wrap_repeat=False, out_res=1024,
            painter=_make_yusar_wheel_plaque_painter(),
        ),
    }


def _build_spoked_wheel(
    mb: MultiMatMeshBuilder, rim_mat: str, spoke_mat: str, hub_mat: str,
    radius: float, rim_thick: float, axial_w: float, n_spokes: int = 8,
    paddles: int = 0, axis: str = "z",
) -> None:
    mb.add_annulus(rim_mat, radius - rim_thick, radius, -0.5 * axial_w, +0.5 * axial_w, n_seg=24, axis=axis)
    mb.add_cylinder(hub_mat, min(0.11, radius * 0.24), min(0.11, radius * 0.24), axial_w * 1.35, n_seg=14, axis=axis)
    for k in range(n_spokes):
        a = k * TAU / n_spokes
        ca, sa = math.cos(a), math.sin(a)
        if axis == "z":
            p0 = (ca * 0.055, sa * 0.055, 0.0)
            p1 = (ca * (radius - rim_thick * 0.5), sa * (radius - rim_thick * 0.5), 0.0)
        else:
            p0 = (ca * 0.055, 0.0, sa * 0.055)
            p1 = (ca * (radius - rim_thick * 0.5), 0.0, sa * (radius - rim_thick * 0.5))
        mb.add_tube_between(spoke_mat, p0, p1, 0.020, 0.016, n_seg=8)
    for k in range(paddles):
        a = k * TAU / paddles
        ca, sa = math.cos(a), math.sin(a)
        if axis == "z":
            mb.add_box(spoke_mat, (0.026, rim_thick * 1.3, axial_w * 0.92),
                       center=(ca * (radius + rim_thick * 0.44), sa * (radius + rim_thick * 0.44), 0.0),
                       rot=rot_z(a - math.pi * 0.5))


def _add_closed_eye_head(
    mb: MultiMatMeshBuilder, face_mat: str, lid_mat: str, crown_mat: str,
    cx: float, cy: float, cz: float, scale: float = 1.0, cyan_strip: bool = False,
) -> None:
    """Builds a sculpted faceted Eternal State / Sutar-Pira ancestor head with
    100% CLOSED HORIZONTAL EYELIDS and 0% sun-rays."""
    s = scale
    mb.add_box(face_mat, (0.28 * s, 0.40 * s, 0.24 * s), center=(cx, cy, cz))
    mb.add_box(face_mat, (0.055 * s, 0.14 * s, 0.045 * s), center=(cx, cy + 0.01 * s, cz + 0.13 * s))
    for sx in (-0.068 * s, 0.068 * s):
        mb.add_box(lid_mat, (0.082 * s, 0.018 * s, 0.022 * s), center=(cx + sx, cy + 0.07 * s, cz + 0.125 * s))
    mb.add_box(lid_mat, (0.088 * s, 0.015 * s, 0.020 * s), center=(cx, cy - 0.10 * s, cz + 0.125 * s))
    mb.add_box(crown_mat, (0.32 * s, 0.06 * s, 0.27 * s), center=(cx, cy + 0.23 * s, cz))
    mb.add_box(crown_mat, (0.22 * s, 0.055 * s, 0.21 * s), center=(cx, cy + 0.285 * s, cz - 0.01 * s))
    if cyan_strip:
        mb.add_box("et_cyan_glow", (0.26 * s, 0.026 * s, 0.022 * s), center=(cx, cy + 0.145 * s, cz + 0.126 * s))


# ==============================================================================
# 3. TEN ARTICULATED FAMILY B HERO STATIONS
# ==============================================================================

def build_all_10_stations(mats: Dict[str, PBRMatSpec]) -> List[Tuple[str, SceneNodeSpec]]:
    stations: List[Tuple[str, SceneNodeSpec]] = []

    # --------------------------------------------------------------------------
    # 1. eternian_anker_clock_parade_rig
    #    Tracks Sun + Gas Giant + 6 Moons ONLY (0 planets!) + closed-eyed parading rank figures!
    # --------------------------------------------------------------------------
    b1 = MultiMatMeshBuilder("part", mats)
    b1.add_box("et_onyx", (2.44, 0.18, 1.72), center=(0.0, 0.09, 0.0))
    b1.add_box("et_urushi_black", (1.96, 0.82, 1.24), center=(0.0, 0.59, -0.06))
    b1.add_box("plaque_anker_clock", (0.76, 0.38, 0.045), center=(0.0, 0.62, 0.58))
    b1.add_box("et_bronze", (2.12, 0.09, 1.36), center=(0.0, 1.045, -0.06))
    # Corner piers around the open rank-parade gallery (y = 1.09..1.74, piers at x = ±0.92, z = ±0.52)
    for sx in (-0.92, 0.92):
        for sz in (-0.58, 0.44):
            b1.add_box("et_bronze", (0.14, 0.66, 0.14), center=(sx, 1.42, sz))
    # Upper stepped horologium hood (y = 1.75..2.92, front face at z = +0.28)
    b1.add_box("et_urushi_black", (1.98, 0.98, 0.92), center=(0.0, 2.24, -0.18))
    b1.add_cylinder("et_porcelain", 0.44, 0.44, 0.04, n_seg=24, axis="z", center=(0.0, 2.28, 0.29))
    for st in range(3):
        b1.add_box("et_bronze", (2.06 - st * 0.42, 0.09, 1.02 - st * 0.18), center=(0.0, 2.775 + st * 0.09, -0.18))

    # Revolving carousel of 6 closed-eyed parading rank figures (`Pivot_WheelShaft` -> `spin_y` at (0, 1.28, -0.06))
    pv1_parade = MultiMatMeshBuilder("part", mats)
    pv1_parade.add_annulus("et_bronze", 0.34, 0.48, -0.025, 0.025, n_seg=20, axis="y")
    rank_mats = ["et_gold", "et_celadon", "et_porcelain", "et_bronze", "et_celadon", "et_porcelain"]
    for k in range(6):
        a = k * TAU / 6.0
        rx, rz = math.cos(a) * 0.41, math.sin(a) * 0.41
        pv1_parade.add_cylinder(rank_mats[k], 0.048, 0.038, 0.16, n_seg=10, center=(rx, 0.105, rz))
        # Closed-eyed miniature head facing outward
        pv1_parade.add_box(rank_mats[k], (0.062, 0.072, 0.062), center=(rx, 0.225, rz), rot=rot_y(-a))
        pv1_parade.add_box("et_urushi_black", (0.048, 0.008, 0.010), center=(rx * 1.08, 0.232, rz * 1.08), rot=rot_y(-a))

    # Astronomical dial ring: Sun + Gas Giant + 6 Moons ONLY — 0 planets! (`Pivot_Vernier` -> `spin_z` at (0, 2.28, 0.44))
    pv1_astro = MultiMatMeshBuilder("part", mats)
    pv1_astro.add_torus("et_bronze", 0.36, 0.022, n_maj=24, n_min=8, axis="z")
    pv1_astro.add_sphere("et_gold", 0.068, center=(0.0, 0.0, 0.0))  # Central Sun (0 rays!)
    pv1_astro.add_tube_between("et_bronze", (0.0, 0.0, 0.0), (0.24, 0.08, 0.0), 0.014, 0.012, n_seg=8)
    pv1_astro.add_sphere("et_celadon", 0.052, center=(0.24, 0.08, 0.02))  # The Gas Giant
    for m in range(6):
        ma = m * TAU / 6.0 + 0.25
        mx, my = 0.24 + math.cos(ma) * 0.095, 0.08 + math.sin(ma) * 0.095
        pv1_astro.add_sphere("et_silver", 0.016, center=(mx, my, 0.032))  # 6 Moons (0 planets!)

    stations.append(("eternian_anker_clock_parade_rig", SceneNodeSpec("eternian_anker_clock_parade_rig", visual=b1, children=[
        SceneNodeSpec("Pivot_WheelShaft", visual=pv1_parade, translation=(0.0, 1.28, -0.06)),
        SceneNodeSpec("Pivot_Vernier", visual=pv1_astro, translation=(0.0, 2.28, 0.44)),
        SceneNodeSpec("Socket_WarmUplight", translation=(0.0, 1.56, 0.36)),
        SceneNodeSpec("Anchor_Operator_0", translation=(0.0, 0.0, 1.28)),
        SceneNodeSpec("Anchor_Player", translation=(-0.64, 0.0, 1.32)),
        SceneNodeSpec("eternian_anker_clock-convcolonly", collider=build_convex_box_collider((2.36, 2.60, 1.64), y0=0.0)),
    ])))

    # --------------------------------------------------------------------------
    # 2. eternian_pneumatic_tube_dispatch_rig
    #    `office:letter` porcelain plaque w/ vermilion frame!
    # --------------------------------------------------------------------------
    b2 = MultiMatMeshBuilder("part", mats)
    b2.add_box("et_onyx", (2.28, 0.16, 1.64), center=(0.0, 0.08, 0.0))
    b2.add_box("et_urushi_black", (1.92, 0.84, 1.12), center=(0.0, 0.58, -0.10))
    b2.add_box("et_bronze", (2.04, 0.08, 1.22), center=(0.0, 1.04, -0.08))
    b2.add_box("plaque_pneumatic_office", (0.72, 0.42, 0.045), center=(0.0, 0.58, 0.48))
    # Rear manifold header & twin arched brass pneumatic dispatch pipes (at z = -0.44)
    for sx in (-0.52, 0.52):
        b2.add_polyline_tube("et_bronze", [
            (sx, 1.08, -0.42), (sx, 2.12, -0.42), (sx * 0.75, 2.46, -0.24), (sx * 0.65, 2.58, 0.06)
        ], radius=0.068, n_seg=12)
        b2.add_torus("et_gold", 0.082, 0.018, n_maj=14, n_min=6, offset=(sx, 1.58, -0.42))
    # Right-hand breech receiver pedestal (x = +0.52, z = +0.02, front face at z = +0.18)
    b2.add_box("et_iron", (0.42, 0.52, 0.34), center=(0.52, 1.34, 0.00))

    # Rising/falling brass accumulator bell & celadon capsule (`Pivot_PressureBell` -> `hoist_up_y` at (-0.48, 1.32, 0.04))
    pv2_bell = MultiMatMeshBuilder("part", mats)
    pv2_bell.add_cylinder("et_bronze", 0.15, 0.15, 0.36, n_seg=16, center=(0.0, 0.18, 0.0))
    pv2_bell.add_cylinder("et_celadon", 0.075, 0.075, 0.24, n_seg=14, center=(0.0, 0.50, 0.0))
    pv2_bell.add_sphere("et_gold", 0.08, center=(0.0, 0.64, 0.0), scale_xyz=(1.0, 0.55, 1.0))

    # Rotary breech air-valve wheel (`Pivot_BleedValve` -> `spin_z` at (+0.52, 1.36, +0.34))
    pv2_valve = MultiMatMeshBuilder("part", mats)
    _build_spoked_wheel(pv2_valve, "et_bronze", "et_gold", "et_iron", 0.26, 0.036, 0.05, n_spokes=6, axis="z")

    stations.append(("eternian_pneumatic_tube_dispatch_rig", SceneNodeSpec("eternian_pneumatic_tube_dispatch_rig", visual=b2, children=[
        SceneNodeSpec("Pivot_PressureBell", visual=pv2_bell, translation=(-0.48, 1.26, 0.04)),
        SceneNodeSpec("Pivot_BleedValve", visual=pv2_valve, translation=(0.52, 1.36, 0.34)),
        SceneNodeSpec("Anchor_Operator_0", translation=(0.18, 0.0, 1.24)),
        SceneNodeSpec("Anchor_Player", translation=(-0.54, 0.0, 1.28)),
        SceneNodeSpec("eternian_pneumatic_dispatch-convcolonly", collider=build_convex_box_collider((2.20, 2.40, 1.56), y0=0.0)),
    ])))

    # --------------------------------------------------------------------------
    # 3. eternian_talking_head_terminal_rig
    #    Faceted bronze/alabaster ancestor head w/ #6ff2ff cyan strip & articulated jaw shutter!
    # --------------------------------------------------------------------------
    b3 = MultiMatMeshBuilder("part", mats)
    b3.add_box("et_onyx", (2.36, 0.18, 1.68), center=(0.0, 0.09, 0.0))
    b3.add_box("et_onyx", (1.84, 0.86, 1.06), center=(0.0, 0.61, -0.14))
    b3.add_box("plaque_talking_head", (0.72, 0.40, 0.045), center=(0.0, 0.62, 0.42))
    # Monumental stepped onyx & bronze wall tabernacle + dorsal armored waveguide
    b3.add_box("et_onyx", (1.76, 1.36, 0.28), center=(0.0, 1.72, -0.52))
    for sx in (-0.74, 0.74):
        b3.add_box("et_onyx", (0.24, 1.36, 0.76), center=(sx, 1.72, -0.26))
    for st in range(3):
        b3.add_box("et_bronze", (1.86 - st * 0.36, 0.09, 0.86 - st * 0.14), center=(0.0, 2.445 + st * 0.09, -0.24))
    b3.add_polyline_tube("et_iron", [(0.0, 1.06, -0.34), (0.0, 1.68, -0.36), (0.0, 2.28, -0.32)], radius=0.058, n_seg=10)
    # Upper cranium & closed horizontal eyes of the Talking Head at (0, 1.84, -0.06), front face at z = +0.16
    b3.add_cylinder("et_bronze", 0.22, 0.16, 0.22, n_seg=12, center=(0.0, 1.16, -0.08))
    _add_closed_eye_head(b3, "et_alabaster", "et_onyx", "et_bronze", 0.0, 1.84, -0.06, scale=1.75, cyan_strip=True)

    # Articulated faceted bronze jaw-shutter (`Pivot_DraftShutter` -> `door_flap_out_x` at (0.0, 1.38, 0.22))
    pv3_jaw = MultiMatMeshBuilder("part", mats)
    pv3_jaw.add_box("et_bronze", (0.34, 0.15, 0.12), center=(0.0, -0.02, 0.04))
    pv3_jaw.add_box("et_cyan_glow", (0.22, 0.024, 0.02), center=(0.0, 0.04, 0.105))

    # Cipher-tuning bronze dial wheel on right pilaster (`Pivot_Vernier` -> `spin_z` at (0.74, 1.44, 0.28))
    pv3_dial = MultiMatMeshBuilder("part", mats)
    _build_spoked_wheel(pv3_dial, "et_bronze", "et_gold", "et_onyx", 0.22, 0.032, 0.045, n_spokes=6, axis="z")

    stations.append(("eternian_talking_head_terminal_rig", SceneNodeSpec("eternian_talking_head_terminal_rig", visual=b3, children=[
        SceneNodeSpec("Pivot_DraftShutter", visual=pv3_jaw, translation=(0.0, 1.38, 0.22)),
        SceneNodeSpec("Pivot_Vernier", visual=pv3_dial, translation=(0.74, 1.44, 0.28)),
        SceneNodeSpec("Socket_CyanGlow", translation=(0.0, 2.08, 0.24)),
        SceneNodeSpec("Anchor_Operator_0", translation=(0.0, 0.0, 1.28)),
        SceneNodeSpec("Anchor_Player", translation=(-0.62, 0.0, 1.32)),
        SceneNodeSpec("eternian_talking_head-convcolonly", collider=build_convex_box_collider((2.28, 2.50, 1.60), y0=0.0)),
    ])))

    # --------------------------------------------------------------------------
    # 4. eternian_canal_miter_lock_winch_rig
    # --------------------------------------------------------------------------
    b4 = MultiMatMeshBuilder("part", mats)
    b4.add_box("et_basalt", (2.48, 0.20, 1.84), center=(0.0, 0.10, 0.0))
    # Twin cast-bronze & ashlar lock-gate gear standards at x = ±0.74, z = -0.10
    for sx in (-0.74, 0.74):
        b4.add_box("et_basalt", (0.34, 0.56, 0.62), center=(sx, 0.48, -0.10))
        b4.add_box("et_iron", (0.18, 1.32, 0.26), center=(sx, 1.42, -0.10))
    b4.add_box("et_bronze", (1.76, 0.16, 0.34), center=(0.0, 2.16, -0.10))
    b4.add_box("plaque_canal_lock", (0.68, 0.34, 0.045), center=(-0.74, 0.48, 0.24))

    # Spoked bronze miter-gate crank wheel in front (`Pivot_WindlassCrank` -> `spin_z` at (0.0, 1.32, 0.38))
    pv4_wheel = MultiMatMeshBuilder("part", mats)
    _build_spoked_wheel(pv4_wheel, "et_bronze", "et_iron", "et_gold", 0.42, 0.048, 0.07, n_spokes=8, axis="z")
    pv4_wheel.add_tube_between("et_timber", (0.0, 0.34, 0.04), (0.0, 0.34, 0.22), 0.024, 0.022, n_seg=8)

    # Rising/falling toothed bronze sluice rack & counterweight (`Pivot_CounterweightBlock` -> `hoist_y` at (0.0, 1.22, -0.10))
    pv4_rack = MultiMatMeshBuilder("part", mats)
    pv4_rack.add_box("et_bronze", (0.14, 0.96, 0.12), center=(0.0, 0.12, 0.0))
    pv4_rack.add_box("et_iron", (0.52, 0.28, 0.24), center=(0.0, -0.34, 0.0))

    stations.append(("eternian_canal_miter_lock_winch_rig", SceneNodeSpec("eternian_canal_miter_lock_winch_rig", visual=b4, children=[
        SceneNodeSpec("Pivot_WindlassCrank", visual=pv4_wheel, translation=(0.0, 1.32, 0.38)),
        SceneNodeSpec("Pivot_CounterweightBlock", visual=pv4_rack, translation=(0.0, 1.22, -0.10)),
        SceneNodeSpec("Anchor_Operator_0", translation=(0.0, 0.0, 1.30)),
        SceneNodeSpec("Anchor_Player", translation=(0.66, 0.0, 1.26)),
        SceneNodeSpec("eternian_canal_winch-convcolonly", collider=build_convex_box_collider((2.40, 2.28, 1.76), y0=0.0)),
    ])))

    # --------------------------------------------------------------------------
    # 5. lux_celadon_dragon_kiln_damper_rig
    #    `house:bowl` cobalt banner!
    # --------------------------------------------------------------------------
    b5 = MultiMatMeshBuilder("part", mats)
    b5.add_box("et_basalt", (2.64, 0.18, 1.96), center=(0.0, 0.09, 0.0))
    # Vaulted terracotta & celadon-glazed dragon-kiln chamber breast (`z = -0.24`, front face at `z = +0.26`)
    b5.add_box("et_terracotta", (1.68, 1.56, 1.00), center=(-0.18, 0.96, -0.24))
    b5.add_box("et_celadon", (1.74, 0.28, 1.06), center=(-0.18, 1.88, -0.24))
    b5.add_cylinder("et_terracotta", 0.34, 0.28, 0.56, n_seg=16, center=(-0.18, 2.30, -0.34))
    b5.add_sphere("et_ember_glow", 0.28, center=(-0.18, 0.48, 0.18), scale_xyz=(1.1, 0.7, 0.5))
    # Stacked fireclay saggers on -x + cobalt `house:bowl` shop banner on +x mast!
    for sy in (0.30, 0.56, 0.82):
        b5.add_cylinder("et_terracotta", 0.19, 0.19, 0.24, n_seg=14, center=(-1.12, sy, 0.22))
    b5.add_cylinder("et_celadon", 0.14, 0.09, 0.22, n_seg=14, center=(-1.12, 1.05, 0.22))
    b5.add_cylinder("et_timber", 0.055, 0.045, 2.44, n_seg=10, center=(1.02, 1.40, 0.18))
    b5.add_box("et_bronze", (0.62, 0.055, 0.055), center=(0.76, 2.52, 0.18))
    b5.add_box("plaque_lux_bowl", (0.46, 0.88, 0.032), center=(0.72, 2.02, 0.18))

    # Overhead counterweighted damper rocker beam (`Pivot_BalanceBeam` -> `lever_osc_z` at (-0.18, 2.78, -0.34))
    pv5_beam = MultiMatMeshBuilder("part", mats)
    pv5_beam.add_box("et_timber", (1.36, 0.09, 0.10), center=(0.0, 0.0, 0.0))
    pv5_beam.add_cylinder("et_iron", 0.12, 0.12, 0.18, n_seg=12, center=(0.58, -0.14, 0.0))
    pv5_beam.add_box("et_celadon", (0.38, 0.06, 0.38), center=(-0.48, -0.10, 0.0))

    # Hinged kiln spyhole & primary-air draft door (`Pivot_DraftShutter` -> `door_flap_out_x` at (-0.18, 1.02, 0.34))
    pv5_door = MultiMatMeshBuilder("part", mats)
    pv5_door.add_box("et_iron", (0.48, 0.42, 0.05), center=(0.0, -0.16, 0.04))
    pv5_door.add_torus("et_bronze", 0.08, 0.016, n_maj=12, n_min=6, axis="z", offset=(0.0, -0.16, 0.08))

    stations.append(("lux_celadon_dragon_kiln_damper_rig", SceneNodeSpec("lux_celadon_dragon_kiln_damper_rig", visual=b5, children=[
        SceneNodeSpec("Pivot_BalanceBeam", visual=pv5_beam, translation=(-0.18, 2.78, -0.34)),
        SceneNodeSpec("Pivot_DraftShutter", visual=pv5_door, translation=(-0.18, 1.02, 0.34)),
        SceneNodeSpec("Socket_EmberGlow", translation=(-0.18, 0.54, 0.32)),
        SceneNodeSpec("Anchor_Operator_0", translation=(-0.18, 0.0, 1.34)),
        SceneNodeSpec("Anchor_Player", translation=(0.56, 0.0, 1.32)),
        SceneNodeSpec("lux_dragon_kiln-convcolonly", collider=build_convex_box_collider((2.56, 2.60, 1.88), y0=0.0)),
    ])))

    # --------------------------------------------------------------------------
    # 6. farside_kelp_potash_calciner_rig
    # --------------------------------------------------------------------------
    b6 = MultiMatMeshBuilder("part", mats)
    b6.add_box("et_basalt", (2.68, 0.18, 1.92), center=(0.0, 0.09, 0.0))
    # Coral-lime & basalt trunnion piers at x = ±1.02, z = -0.06 + glowing kelp-ash fire trough below
    for sx in (-1.02, 1.02):
        b6.add_box("et_lime", (0.36, 1.32, 0.78), center=(sx, 0.84, -0.06))
        b6.add_box("et_iron", (0.24, 0.18, 0.28), center=(sx, 1.56, -0.06))
    b6.add_box("et_basalt", (1.56, 0.34, 0.82), center=(0.0, 0.35, -0.06))
    b6.add_box("et_ember_glow", (1.28, 0.08, 0.52), center=(0.0, 0.54, -0.06))
    b6.add_box("plaque_farside_salt", (0.58, 0.34, 0.045), center=(1.02, 0.82, 0.36))
    b6.add_torus("et_rope", 0.22, 0.048, n_maj=16, n_min=8, offset=(0.86, 0.23, 0.62))

    # Horizontal rotary kelp-ash calcining drum (`Pivot_Flywheel` -> `spin_x` at (0.0, 1.34, -0.06))
    pv6_drum = MultiMatMeshBuilder("part", mats)
    pv6_drum.add_cylinder("et_iron", 0.38, 0.38, 1.36, n_seg=18, axis="x", center=(0.0, 0.0, 0.0))
    for rx in (-0.46, 0.0, 0.46):
        pv6_drum.add_torus("et_bronze", 0.40, 0.026, n_maj=18, n_min=6, axis="x", offset=(rx, 0.0, 0.0))

    # Front geared bronze hand-crank wheel on west pier (`Pivot_WindlassCrank` -> `spin_z` at (-1.02, 1.16, 0.48))
    pv6_crank = MultiMatMeshBuilder("part", mats)
    _build_spoked_wheel(pv6_crank, "et_bronze", "et_timber", "et_iron", 0.30, 0.04, 0.06, n_spokes=6, axis="z")

    stations.append(("farside_kelp_potash_calciner_rig", SceneNodeSpec("farside_kelp_potash_calciner_rig", visual=b6, children=[
        SceneNodeSpec("Pivot_Flywheel", visual=pv6_drum, translation=(0.0, 1.34, -0.06)),
        SceneNodeSpec("Pivot_WindlassCrank", visual=pv6_crank, translation=(-1.02, 1.16, 0.48)),
        SceneNodeSpec("Socket_EmberGlow", translation=(0.0, 0.66, 0.12)),
        SceneNodeSpec("Anchor_Operator_0", translation=(-0.82, 0.0, 1.28)),
        SceneNodeSpec("Anchor_Player", translation=(0.24, 0.0, 1.32)),
        SceneNodeSpec("farside_kelp_calciner-convcolonly", collider=build_convex_box_collider((2.58, 1.96, 1.84), y0=0.0)),
    ])))

    # --------------------------------------------------------------------------
    # 7. hayrant_cyber_totem_resonator_rig
    #    *Sutar-Pira* 100% CLOSED-EYE cyber-syncretic totem + HV celadon insulators + nephrite chimes!
    # --------------------------------------------------------------------------
    b7 = MultiMatMeshBuilder("part", mats)
    b7.add_box("et_basalt", (2.56, 0.18, 1.84), center=(0.0, 0.09, 0.0))
    # Left (-x = -0.48): Octagonal basalt plinth + 2-head Sutar-Pira closed-eye cyber-totem shaft
    b7.add_cylinder("et_basalt", 0.48, 0.40, 0.32, n_seg=8, smooth=False, center=(-0.48, 0.34, -0.08))
    b7.add_cylinder("et_urushi_black", 0.20, 0.18, 1.72, n_seg=12, center=(-0.48, 1.36, -0.08))
    _add_closed_eye_head(b7, "et_bronze", "et_urushi_black", "et_celadon", -0.48, 0.92, 0.08, scale=1.18, cyan_strip=True)
    _add_closed_eye_head(b7, "hy_nephrite", "et_urushi_black", "et_bronze", -0.48, 1.66, 0.08, scale=1.12, cyan_strip=True)
    for sy in (0.92, 1.66):
        for ws in (-0.36, 0.36):
            b7.add_box("hy_plaid_cloth", (0.22, 0.28, 0.04), center=(-0.48 + ws, sy, -0.06))
    b7.add_box("plaque_hayrant_totem", (0.56, 0.34, 0.045), center=(-0.48, 0.36, 0.36))
    # Right (+x = +0.58): Fur-larch & bronze nephrite-chime gallows (posts at x = +0.16 and +1.00, top beam y = 2.08)
    for sx in (0.16, 1.00):
        b7.add_box("hy_larch", (0.12, 1.86, 0.14), center=(sx, 1.11, -0.06))
    b7.add_box("et_bronze", (1.04, 0.12, 0.18), center=(0.58, 2.08, -0.06))

    # Crown revolving Faraday crossarm w/ 4 HV celadon & porcelain petticoat insulators (`Pivot_WheelShaft` -> `spin_y` at (-0.48, 2.48, -0.08))
    pv7_ins = MultiMatMeshBuilder("part", mats)
    pv7_ins.add_cylinder("et_bronze", 0.14, 0.14, 0.10, n_seg=12, center=(0.0, 0.0, 0.0))
    pv7_ins.add_sphere("et_cyan_glow", 0.11, center=(0.0, 0.14, 0.0))
    for k in range(4):
        a = k * TAU / 4.0
        ix, iz = math.cos(a) * 0.34, math.sin(a) * 0.34
        pv7_ins.add_tube_between("et_bronze", (0.0, 0.0, 0.0), (ix, 0.0, iz), 0.024, 0.022, n_seg=8)
        ins_mat = "et_celadon" if k % 2 == 0 else "et_porcelain"
        pv7_ins.add_lathe(ins_mat, [
            (0.0, 0.0), (0.075, 0.0), (0.042, 0.06), (0.072, 0.12), (0.040, 0.18), (0.065, 0.24), (0.0, 0.24)
        ], n_seg=14, offset=(ix, 0.02, iz))

    # Swinging tuned emerald-nephrite seismic chime rack (`Pivot_BellYoke` -> `bell_yoke_x` at (0.58, 1.82, -0.06))
    pv7_chime = MultiMatMeshBuilder("part", mats)
    pv7_chime.add_box("hy_larch", (0.56, 0.06, 0.07), center=(0.0, 0.0, 0.0))
    for ci in (-1, 0, 1):
        cx_i = ci * 0.17
        sh = 0.56 - abs(ci) * 0.07
        pv7_chime.add_tube_between("et_rope", (cx_i, -0.03, 0.0), (cx_i, -0.14, 0.0), 0.010, 0.010, n_seg=6)
        pv7_chime.add_box("hy_nephrite", (0.12, sh, 0.038), center=(cx_i, -0.14 - sh * 0.5, 0.0))

    stations.append(("hayrant_cyber_totem_resonator_rig", SceneNodeSpec("hayrant_cyber_totem_resonator_rig", visual=b7, children=[
        SceneNodeSpec("Pivot_WheelShaft", visual=pv7_ins, translation=(-0.48, 2.48, -0.08)),
        SceneNodeSpec("Pivot_BellYoke", visual=pv7_chime, translation=(0.58, 1.82, -0.06)),
        SceneNodeSpec("Socket_CyanGlow", translation=(-0.48, 2.66, -0.08)),
        SceneNodeSpec("Anchor_Operator_0", translation=(0.58, 0.0, 1.24)),
        SceneNodeSpec("Anchor_Player", translation=(-0.48, 0.0, 1.32)),
        SceneNodeSpec("hayrant_cyber_totem-convcolonly", collider=build_convex_box_collider((2.48, 2.68, 1.76), y0=0.0)),
    ])))

    # --------------------------------------------------------------------------
    # 8. hayrant_sheritu_larch_flume_gate_rig
    # --------------------------------------------------------------------------
    b8 = MultiMatMeshBuilder("part", mats)
    b8.add_box("et_basalt", (2.72, 0.18, 1.92), center=(0.0, 0.09, 0.0))
    # Elevated Sheritu fur-larch timber flume trough along X (z = -0.18, y = 0.78..1.22)
    for sx in (-1.04, 0.08, 1.04):
        b8.add_box("et_basalt", (0.28, 0.62, 0.72), center=(sx, 0.49, -0.18))
    b8.add_box("hy_larch", (2.48, 0.10, 0.68), center=(0.0, 0.85, -0.18))
    for sz in (-0.48, 0.12):
        b8.add_box("hy_larch", (2.48, 0.36, 0.08), center=(0.0, 1.08, sz))
    # Sluice gate gallows on +x = +0.62 (posts at x = +0.20 and +1.04, clear of gate leaf)
    for sx in (0.20, 1.04):
        b8.add_box("hy_larch", (0.11, 1.18, 0.12), center=(sx, 1.85, -0.18))
    b8.add_box("et_bronze", (1.02, 0.12, 0.18), center=(0.62, 2.48, -0.18))
    b8.add_box("plaque_sheritu_flume", (0.64, 0.34, 0.045), center=(-0.56, 0.52, 0.22))

    # Undershot fur-larch paddle wheel spinning clear in front (`Pivot_WaterWheel` -> `spin_z` at (-0.56, 1.18, 0.44))
    pv8_wheel = MultiMatMeshBuilder("part", mats)
    _build_spoked_wheel(pv8_wheel, "hy_larch", "hy_larch", "et_bronze", 0.48, 0.055, 0.16, n_spokes=8, paddles=10, axis="z")

    # Rising/falling iron-bound larch sluice gate (`Pivot_BucketRope` -> `hoist_y` at (0.62, 1.54, -0.18))
    pv8_gate = MultiMatMeshBuilder("part", mats)
    pv8_gate.add_box("hy_larch", (0.54, 0.44, 0.06), center=(0.0, -0.12, 0.0))
    pv8_gate.add_box("et_iron", (0.09, 0.68, 0.08), center=(0.0, 0.24, 0.0))

    stations.append(("hayrant_sheritu_larch_flume_gate_rig", SceneNodeSpec("hayrant_sheritu_larch_flume_gate_rig", visual=b8, children=[
        SceneNodeSpec("Pivot_WaterWheel", visual=pv8_wheel, translation=(-0.56, 1.18, 0.44)),
        SceneNodeSpec("Pivot_BucketRope", visual=pv8_gate, translation=(0.62, 1.54, -0.18)),
        SceneNodeSpec("Anchor_Operator_0", translation=(0.56, 0.0, 1.28)),
        SceneNodeSpec("Anchor_Player", translation=(-0.48, 0.0, 1.34)),
        SceneNodeSpec("hayrant_sheritu_flume-convcolonly", collider=build_convex_box_collider((2.64, 2.52, 1.84), y0=0.0)),
    ])))

    # --------------------------------------------------------------------------
    # 9. battered_port_tsunami_cliff_hoist_rig
    #    90-second twin-chain lugger hoist + nickel-bronze Seamount-Watch tsunami gong + open-eyed figurehead!
    # --------------------------------------------------------------------------
    b9 = MultiMatMeshBuilder("part", mats)
    b9.add_box("et_basalt", (2.76, 0.18, 1.96), center=(0.0, 0.09, 0.0))
    # Scoria & hull-teak cliff-edge hoist A-frame (legs at x = -1.06 and +0.26, z = -0.16) + chiselled-blank lintel!
    for sx in (-1.06, 0.26):
        b9.add_box("et_basalt", (0.36, 0.48, 0.84), center=(sx, 0.42, -0.16))
        b9.add_box("et_timber", (0.18, 1.82, 0.24), center=(sx, 1.57, -0.16))
    b9.add_box("et_basalt", (1.62, 0.24, 0.34), center=(-0.40, 2.58, -0.16))
    # Open-eyed Nine-Hull wooden ship figurehead bust on west post (WIDE-OPEN white-porcelain & obsidian-pupil eyes!)
    b9.add_box("bp_ochre_wood", (0.30, 0.42, 0.28), center=(-1.06, 1.62, 0.14))
    for ex in (-1.13, -0.99):
        b9.add_sphere("et_porcelain", 0.036, center=(ex, 1.70, 0.28), scale_xyz=(1.1, 0.85, 0.6))
        b9.add_sphere("et_onyx", 0.018, center=(ex, 1.70, 0.30))
    b9.add_box("plaque_battered_hoist", (0.64, 0.40, 0.045), center=(0.26, 0.92, 0.16))
    # Seamount-Watch nickel-bronze tsunami warning gong suspended on +x = +0.72, z = -0.16
    b9.add_box("et_timber", (0.14, 1.86, 0.16), center=(1.14, 1.11, -0.16))
    b9.add_box("et_timber", (0.94, 0.12, 0.18), center=(0.72, 2.08, -0.16))
    b9.add_cylinder("et_bronze", 0.32, 0.32, 0.055, n_seg=22, axis="z", center=(0.66, 1.48, -0.16))
    b9.add_sphere("bp_cupronickel", 0.085, center=(0.66, 1.48, -0.12), scale_xyz=(1.0, 1.0, 0.5))

    # Twin-chain cupronickel hoist sheave (`Pivot_SheavePulley` -> `spin_z` at (-0.40, 2.12, 0.14))
    pv9_sheave = MultiMatMeshBuilder("part", mats)
    _build_spoked_wheel(pv9_sheave, "bp_cupronickel", "et_iron", "bp_cupronickel", 0.34, 0.048, 0.09, n_spokes=6, axis="z")

    # Twin-chain lugger cradle hook (`Pivot_BucketRope` -> `hoist_y` at (-0.40, 1.06, 0.14))
    pv9_cradle = MultiMatMeshBuilder("part", mats)
    for cx_c in (-0.18, 0.18):
        pv9_cradle.add_tube_between("bp_cupronickel", (cx_c, 0.42, 0.0), (cx_c, 0.0, 0.0), 0.018, 0.018, n_seg=8)
    pv9_cradle.add_box("et_timber", (0.58, 0.10, 0.32), center=(0.0, -0.05, 0.0))
    pv9_cradle.add_torus("bp_cupronickel", 0.08, 0.020, n_maj=12, n_min=6, axis="z", offset=(0.0, -0.16, 0.0))

    # Tsunami gong striker arm (`Pivot_ChimeStriker` -> `striker_z` at (1.10, 1.84, 0.12), clear in front of gong!)
    pv9_mallet = MultiMatMeshBuilder("part", mats)
    pv9_mallet.add_tube_between("et_timber", (0.0, 0.0, 0.0), (-0.22, -0.32, 0.0), 0.022, 0.020, n_seg=8)
    pv9_mallet.add_sphere("bp_ochre_wood", 0.058, center=(-0.24, -0.35, 0.0))

    stations.append(("battered_port_tsunami_cliff_hoist_rig", SceneNodeSpec("battered_port_tsunami_cliff_hoist_rig", visual=b9, children=[
        SceneNodeSpec("Pivot_SheavePulley", visual=pv9_sheave, translation=(-0.40, 2.12, 0.14)),
        SceneNodeSpec("Pivot_BucketRope", visual=pv9_cradle, translation=(-0.40, 1.06, 0.14)),
        SceneNodeSpec("Pivot_ChimeStriker", visual=pv9_mallet, translation=(1.10, 1.84, 0.12)),
        SceneNodeSpec("Anchor_Operator_0", translation=(-0.36, 0.0, 1.34)),
        SceneNodeSpec("Anchor_Player", translation=(0.64, 0.0, 1.30)),
        SceneNodeSpec("battered_tsunami_hoist-convcolonly", collider=build_convex_box_collider((2.68, 2.66, 1.88), y0=0.0)),
    ])))

    # --------------------------------------------------------------------------
    # 10. wheel_cyberlich_phylactery_cradle_rig
    #     Rotary cryo-biogel chassis-swap & 4-arm neural-busbar communion rig!
    # --------------------------------------------------------------------------
    b10 = MultiMatMeshBuilder("part", mats)
    b10.add_cylinder("yw_titanium", 1.34, 1.26, 0.20, n_seg=8, smooth=False, center=(0.0, 0.10, 0.0))
    b10.add_cylinder("et_iron", 0.86, 0.78, 0.34, n_seg=8, smooth=False, center=(0.16, 0.37, -0.08))
    # Rear 4-arm laminated copper-brass neural-busbar arch rising behind the rotary cradle (z = -0.78)
    b10.add_box("yw_titanium", (1.28, 2.24, 0.24), center=(0.16, 1.32, -0.82))
    for arm_i, (ax, ay) in enumerate([(-0.48, 1.92), (0.80, 1.92), (-0.56, 1.42), (0.88, 1.42)]):
        b10.add_polyline_tube("yw_copper", [
            (0.16 + (ax - 0.16) * 0.4, ay + 0.28, -0.72),
            (ax, ay + 0.14, -0.44),
            (ax, ay, -0.18),
        ], radius=0.036, n_seg=10)
        b10.add_sphere("et_cyan_glow", 0.048, center=(ax, ay, -0.15))
    # Front-left communion telemetry console (`x = -0.78, z = +0.44`) + Yusar `CROOKSAY LONGLIVE` plaque
    b10.add_box("et_iron", (0.64, 0.86, 0.48), center=(-0.78, 0.63, 0.44))
    b10.add_box("plaque_wheel_phylactery", (0.54, 0.36, 0.042), center=(-0.78, 0.64, 0.70))

    # Rotary 3-bay cryo-biogel phylactery & porcelain-chassis carousel (`Pivot_WheelShaft` -> `spin_y` at (0.16, 1.28, -0.08))
    pv10_carousel = MultiMatMeshBuilder("part", mats)
    pv10_carousel.add_cylinder("yw_titanium", 0.12, 0.12, 1.24, n_seg=14, center=(0.0, 0.0, 0.0))
    for sy in (-0.54, 0.54):
        pv10_carousel.add_annulus("yw_copper", 0.12, 0.42, sy - 0.03, sy + 0.03, n_seg=18, axis="y")
    for k in range(3):
        a = k * TAU / 3.0
        px, pz = math.cos(a) * 0.30, math.sin(a) * 0.30
        if k == 0:
            # Core-memory glowing biogel phylactery capsule
            pv10_carousel.add_cylinder("yw_biogel", 0.11, 0.11, 0.86, n_seg=14, center=(px, 0.0, pz))
            pv10_carousel.add_torus("et_gold", 0.125, 0.018, n_maj=14, n_min=6, offset=(px, 0.0, pz))
        else:
            # Spare white porcelain-polymer 4-socket cybernetic torso chassis
            pv10_carousel.add_lathe("et_porcelain", [
                (0.0, -0.36), (0.09, -0.36), (0.13, -0.08), (0.14, 0.22), (0.07, 0.38), (0.0, 0.38)
            ], n_seg=14, offset=(px, 0.0, pz))

    # Front phase-sync vernier wheel on communion console (`Pivot_Vernier` -> `spin_z` at (-0.78, 1.26, 0.62))
    pv10_sync = MultiMatMeshBuilder("part", mats)
    _build_spoked_wheel(pv10_sync, "yw_copper", "yw_titanium", "et_cyan_glow", 0.22, 0.032, 0.045, n_spokes=8, axis="z")

    stations.append(("wheel_cyberlich_phylactery_cradle_rig", SceneNodeSpec("wheel_cyberlich_phylactery_cradle_rig", visual=b10, children=[
        SceneNodeSpec("Pivot_WheelShaft", visual=pv10_carousel, translation=(0.16, 1.28, -0.08)),
        SceneNodeSpec("Pivot_Vernier", visual=pv10_sync, translation=(-0.78, 1.26, 0.62)),
        SceneNodeSpec("Socket_CyanGlow", translation=(0.16, 1.48, 0.28)),
        SceneNodeSpec("Anchor_Operator_0", translation=(-0.72, 0.0, 1.32)),
        SceneNodeSpec("Anchor_Player", translation=(0.24, 0.0, 1.38)),
        SceneNodeSpec("wheel_phylactery_cradle-convcolonly", collider=build_convex_box_collider((2.52, 2.48, 1.96), y0=0.0)),
    ])))

    return stations


# ==============================================================================
# 4. AUTOMATED 16-PHASE KINEMATIC SELF-CLIPPING AUDITOR (MATCHES hero_station_rig.gd)
# ==============================================================================

def _classify_mode_py(nm: str) -> str:
    low = nm.lower()
    if low.startswith("pivot_stamp_"):
        return "cam_stamp"
    if low == "pivot_platenblock":
        return "platen_drop_y"
    if "pullbar" in low or "capstanbar" in low:
        return "press_bar_y"
    if "wheelshaft" in low or "drawbarsweep" in low or "crowngear" in low:
        return "spin_y"
    if ("vernier" in low or "escapementwheel" in low or "waterwheel" in low or "maindrum" in low
            or "sheavepulley" in low or "windlasscrank" in low or "bleedvalve" in low):
        return "spin_z"
    if "spindle" in low:
        return "screw_press_y"
    if "camshaft" in low or "flywheel" in low:
        return "spin_x"
    if "chimestriker" in low:
        return "striker_z"
    if "bellyoke" in low:
        return "bell_yoke_x"
    if "beamtilt" in low or "balancebeam" in low:
        return "lever_osc_z"
    if "pressurebell" in low:
        return "hoist_up_y"
    if "basaltslab" in low:
        return "hoist_down_y"
    if "bosunchair" in low or "bucketrope" in low or "counterweightblock" in low:
        return "hoist_y"
    if "draftshutter" in low:
        return "door_flap_out_x"
    if "counterweightslide" in low:
        return "slide_x"
    return "lever_osc_x"


def _gather_builder_pts(mb: MultiMatMeshBuilder) -> np.ndarray:
    return np.vstack([np.vstack(v) for v in mb._pos.values()])


def audit_station_16_phases(sid: str, root: SceneNodeSpec) -> float:
    assert root.visual is not None
    static_pts = _gather_builder_pts(root.visual)
    assert abs(float(static_pts[:, 1].min())) <= 1e-4, f"{sid}: static min_y={static_pts[:, 1].min():.5f} != 0"

    pivots = []
    for ch in root.children:
        if ch.name.startswith("Pivot_") and ch.visual is not None:
            idx = int(ch.name.split("_")[-1]) if ch.name.startswith("Pivot_Stamp_") else len(pivots)
            pivots.append((ch.name, _classify_mode_py(ch.name), idx, np.asarray(ch.translation, np.float32), _gather_builder_pts(ch.visual)))

    assert len(pivots) >= 2, f"{sid}: expected >= 2 animated Pivot_* nodes, got {len(pivots)}"

    def _sub(pts: np.ndarray, cap: int = 450) -> np.ndarray:
        if len(pts) <= cap:
            return pts
        step = max(1, len(pts) // cap)
        return pts[::step]

    st_sub = _sub(static_pts, 650)
    worst_clr = 999.0

    for step_i in range(16):
        clock_sec = (step_i / 16.0) * TAU
        world_sets = []
        for nm, mode, idx, bpos, lpts in pivots:
            ph = clock_sec * 2.2 + float(idx) * 0.65
            rmat = np.eye(3, dtype=np.float32)
            pos = bpos.copy()
            if mode == "spin_y":
                rmat = rot_y(clock_sec * 1.35)
            elif mode == "spin_z":
                rmat = rot_z(clock_sec * 1.65)
            elif mode == "spin_x":
                rmat = rot_x(clock_sec * 1.85)
            elif mode == "cam_stamp":
                pos[1] += max(0.0, math.sin(clock_sec * 2.8 + idx * math.pi * 0.5)) * 0.16
            elif mode == "platen_drop_y":
                pos[1] -= (0.5 - 0.5 * math.cos(clock_sec * 2.4)) * 0.08
            elif mode == "press_bar_y":
                rmat = rot_y(math.sin(clock_sec * 2.4) * 0.48)
            elif mode == "screw_press_y":
                cyc = math.sin(clock_sec * 2.4)
                rmat = rot_y(cyc * 1.6)
                pos[1] -= max(0.0, cyc) * 0.07
            elif mode == "striker_z":
                rmat = rot_z(-(max(0.0, math.sin(clock_sec * 1.35)) ** 8) * 0.18)
            elif mode == "bell_yoke_x":
                rmat = rot_x(math.sin(clock_sec * 2.6) * 0.14)
            elif mode == "hoist_up_y":
                pos[1] += (0.5 - 0.5 * math.cos(clock_sec * 1.4)) * 0.04
            elif mode == "hoist_down_y":
                pos[1] -= (0.5 - 0.5 * math.cos(clock_sec * 1.4)) * 0.16
            elif mode == "hoist_y":
                pos[1] += math.sin(clock_sec * 1.4 + idx * 0.5) * 0.14
            elif mode == "door_flap_out_x":
                rmat = rot_x(-(0.5 - 0.5 * math.cos(ph)) * 0.06)
            elif mode == "slide_x":
                pos[0] += math.sin(ph * 1.1) * 0.10
            elif mode == "lever_osc_z":
                rmat = rot_z(math.sin(ph) * 0.14)
            else:
                rmat = rot_x(math.sin(ph) * 0.20)

            wpts = (lpts @ rmat.T) + pos
            assert float(wpts[:, 1].min()) >= 0.02, f"{sid}/{nm}: dips near/below ground ({wpts[:, 1].min():.3f} m)"
            wsub = _sub(wpts, 350)
            dists_st = np.linalg.norm(wsub[:, None, :] - st_sub[None, :, :], axis=-1)
            clr_st = float(dists_st.min())
            if clr_st < 0.030:
                raise AssertionError(f"{sid}: {nm} clips static frame at phase {step_i} (min_dist={clr_st:.4f} m < 0.030 m)")
            worst_clr = min(worst_clr, clr_st)
            world_sets.append((nm, wsub))

        for i in range(len(world_sets)):
            for j in range(i + 1, len(world_sets)):
                d_ij = float(np.linalg.norm(world_sets[i][1][:, None, :] - world_sets[j][1][None, :, :], axis=-1).min())
                if d_ij < 0.030:
                    raise AssertionError(f"{sid}: {world_sets[i][0]} clips {world_sets[j][0]} at phase {step_i} ({d_ij:.4f} m)")
                worst_clr = min(worst_clr, d_ij)

    return worst_clr


def main() -> None:
    print("=== Building 10 Family B 1K-PBR Hero Stations (Eternal State, Hayrant, Battered Isle & Wheel) ===")
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    mats = build_station_materials()
    stations = build_all_10_stations(mats)
    assert len(stations) == 10

    for idx, (sid, root_spec) in enumerate(stations, 1):
        min_clr = audit_station_16_phases(sid, root_spec)
        out_p = OUT_DIR / f"{sid}.glb"
        tris, nbytes, stats = export_pbr_setpieces_glb(
            out_p, sid, [root_spec], mats, "build_eternian_stations.py"
        )
        _, _, bmin, bmax = stats[0]
        span = bmax - bmin
        assert abs(float(bmin[1])) <= 1e-4, f"{sid}: min_y={bmin[1]} != 0"
        assert_glb_100pct_pbr(out_p)
        print(
            f"  [{idx:2d}/10] {sid + '.glb':<46} | {tris:5d} tris | "
            f"{span[0]:.2f}x{span[2]:.2f}x{span[1]:.2f} m | min_y={bmin[1]:+.4f} | "
            f"min_clr={min_clr * 100.0:5.1f} cm | {nbytes / 1024.0:6.1f} KB"
        )
    print("[OK] All 10 Family B 1K-PBR Hero Stations exported & 16-phase clearance-verified cleanly!")


if __name__ == "__main__":
    main()
