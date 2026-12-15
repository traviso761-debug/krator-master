#!/usr/bin/env python3
"""Outlaw trailside setpiece kits: one kit for each bandit and pirate band (W6 part 2 of
`core/region/PLAN-BANDIT-OUTFITS-AND-PROPS.md`, section 3.3 item 2).

Writes 14 kits, `godot/data/props/outlaws/bdt_<prefix>_trailside_kit.glb`, each with 4 roots:
  1. the toll or token post on the road,
  2. an ambush laid (felled tree, caltrops, a rope drop, a sunk skiff, a sand pit...),
  3. a raided caravan's or boat's aftermath,
  4. the band's mark left behind.

Bands: BF-04 rv, BF-05 sth, BF-06 ge, BF-07 ts, BF-08 fg, BF-11 xb, BF-12 ddv, BF-13 lf, BF-14 ifr,
BF-16 fdy, BF-17 khv, PF-02 kr, PF-07 lr, PF-08 bw (BF-01, BF-02 and BF-15 are out of scope).

Laws: no English anywhere (painted marks are pictures, tallies and abstract figures); the Goldclaws'
pieces are bronze, bone, stone and hide only; the Black Ninth have no Japanese forms. Every surface
is 1K PBR from `core/materials/library`, every root is grounded at min_y == 0 (anything built below
the ground is pressed flat onto it), and each root carries `*-convcolonly` box colliders.

Plumb roots stand on a low mound 0.22 m high, so the loader's 0.18 m skirt sink leaves the mound's
crown showing; slope roots stand on a 0.06-0.08 m ground pad (the loader sinks them 0.04 m).

Run:  python godot/tools/build_outlaw_trailside_kits.py [prefix ...]
"""
from __future__ import annotations

import math
import os
import sys
from pathlib import Path
from typing import Callable, Dict, List, Optional, Sequence, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import numpy as np
from PIL import Image, ImageDraw

TOOLS_DIR = Path(__file__).resolve().parent
if str(TOOLS_DIR) not in sys.path:
    sys.path.insert(0, str(TOOLS_DIR))

from _trailside_pbr import (  # noqa: E402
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

OUT_DIR = REPO_ROOT / "godot" / "data" / "props" / "outlaws"
GEN = "build_outlaw_trailside_kits.py"
PI = math.pi
V3 = Tuple[float, float, float]


# ==============================================================================
# 1. PAINTED MARKS (pictures, tallies and abstract figures only: no letters)
# ==============================================================================

def _begin(alb: np.ndarray) -> Tuple[Image.Image, Image.Image, int]:
    s = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB").convert("RGBA")
    hm = Image.new("L", (s, s), 128)
    return im, hm, s


def _end(alb: np.ndarray, h: np.ndarray, im: Image.Image, hm: Image.Image, overlay: Image.Image, amp: float = 0.6) -> None:
    im = Image.alpha_composite(im, overlay).convert("RGB")
    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * amp


def _chalk_line(d: ImageDraw.ImageDraw, rng: np.random.Generator, p0, p1, col, w: int) -> None:
    """A rough chalk or daub stroke: three jittered passes of falling opacity."""
    for k, a in enumerate((210, 150, 90)):
        j = rng.normal(0.0, 2.2 + k, 4)
        d.line([(p0[0] + j[0], p0[1] + j[1]), (p1[0] + j[2], p1[1] + j[3])], fill=col + (a,), width=max(2, w - 2 * k))


def _hand(d: ImageDraw.ImageDraw, cx: float, cy: float, sc: float, col) -> None:
    """An open hand, palm down the picture, fingers up."""
    d.ellipse([cx - 62 * sc, cy - 50 * sc, cx + 62 * sc, cy + 70 * sc], fill=col)
    for i, (dx, ln) in enumerate(((-46, 96), (-16, 118), (14, 122), (43, 100))):
        x = cx + dx * sc
        d.rounded_rectangle([x - 13 * sc, cy - (40 + ln) * sc, x + 13 * sc, cy - 20 * sc], radius=int(12 * sc), fill=col)
    d.polygon([(cx - 58 * sc, cy + 10 * sc), (cx - 132 * sc, cy - 46 * sc), (cx - 118 * sc, cy - 68 * sc), (cx - 44 * sc, cy - 22 * sc)], fill=col)


def _paint_rv_tally(alb, rgh, met, ao, h) -> None:
    """Red-Chalk Reivers: the arrears tally in red raddle, rows of ten struck through, and a red hand."""
    im, hm, s = _begin(alb)
    ov = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    rng = np.random.default_rng(404)
    red = (166, 46, 34)
    for row in range(5):
        y0 = 70 + row * 112
        n = 10 if row < 4 else 6
        for i in range(n):
            x = 60 + i * 34
            _chalk_line(d, rng, (x, y0), (x + rng.normal(0, 3), y0 + 78), red, 9)
        if n == 10:
            _chalk_line(d, rng, (48, y0 + 70), (60 + 9 * 34 + 14, y0 + 6), red, 8)
    _hand(d, 560, 300, 1.0, red + (200,))
    # A turned disc: a ring with its stud at the bottom (the disc hung upside down)
    d.ellipse([480, 520, 660, 700], outline=red + (200,), width=14)
    d.ellipse([556, 664, 584, 692], fill=red + (200,))
    _end(alb, h, im, hm, ov)
    rgh[:] = np.clip(rgh + 0.06, 0.06, 0.98)


def _paint_fg_tally(alb, rgh, met, ao, h) -> None:
    """Fellgang: a red-ochre daub of the Feather above a notch tally in fives."""
    im, hm, s = _begin(alb)
    ov = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    rng = np.random.default_rng(808)
    ochre = (150, 58, 30)
    # The Feather: a quill with barbs, slanting
    _chalk_line(d, rng, (200, 420), (560, 90), ochre, 12)
    for k in range(13):
        t = 0.15 + 0.06 * k
        px, py = 200 + (560 - 200) * t, 420 + (90 - 420) * t
        _chalk_line(d, rng, (px, py), (px - 70, py - 20), ochre, 7)
        _chalk_line(d, rng, (px, py), (px + 22, py + 64), ochre, 7)
    # Notches cut in the vane: the year's tally
    for k in range(3):
        t = 0.45 + 0.1 * k
        px, py = 200 + (560 - 200) * t, 420 + (90 - 420) * t
        d.ellipse([px - 16, py - 16, px + 16, py + 16], fill=(0, 0, 0, 0))
    for g in range(4):
        x0 = 90 + g * 160
        for i in range(4):
            _chalk_line(d, rng, (x0 + i * 26, 520), (x0 + i * 26, 640), ochre, 9)
        _chalk_line(d, rng, (x0 - 14, 630), (x0 + 96, 530), ochre, 8)
    _end(alb, h, im, hm, ov)


def _paint_ge_daub(alb, rgh, met, ao, h) -> None:
    """Glass-Eaters: the cracked-retort mark, a black square, a slanted black bar, a pale crack."""
    im, hm, s = _begin(alb)
    ov = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    rng = np.random.default_rng(606)
    blk = (18, 16, 15)
    pts = [(150, 170), (480, 158), (492, 500), (160, 512)]
    d.polygon([(x + rng.normal(0, 5), y + rng.normal(0, 5)) for x, y in pts], fill=blk + (235,))
    d.polygon([(560, 140), (640, 150), (560, 600), (480, 590)], fill=blk + (230,))
    crack = [(210, 200), (280, 290), (250, 340), (340, 400), (310, 450), (420, 488)]
    d.line(crack, fill=(226, 214, 186, 240), width=10, joint="curve")
    d.line([(280, 290), (330, 270)], fill=(226, 214, 186, 220), width=6)
    # Soot smears below
    for k in range(9):
        x = 160 + k * 52
        _chalk_line(d, rng, (x, 540), (x + rng.normal(0, 8), 600 + rng.uniform(0, 80)), (30, 26, 24), 10)
    _end(alb, h, im, hm, ov, 0.3)


_SEG = {  # seven-segment figures of the Stalker plates (a, b, c, d, e, f, g)
    0: "abcdef", 1: "bc", 2: "abged", 3: "abgcd", 4: "fgbc", 5: "afgcd", 6: "afgedc", 7: "abc", 8: "abcdefg", 9: "abcdfg",
}


def _seg_fig(d: ImageDraw.ImageDraw, x: float, y: float, w: float, hh: float, segs: str, col) -> None:
    t = w * 0.2
    box = {
        "a": (x, y, x + w, y + t), "g": (x, y + hh / 2 - t / 2, x + w, y + hh / 2 + t / 2), "d": (x, y + hh - t, x + w, y + hh),
        "f": (x, y, x + t, y + hh / 2), "b": (x + w - t, y, x + w, y + hh / 2),
        "e": (x, y + hh / 2, x + t, y + hh), "c": (x + w - t, y + hh / 2, x + w, y + hh),
    }
    for sname in segs:
        d.rectangle(box[sname], fill=col)


def _paint_ts_serial(alb, rgh, met, ao, h) -> None:
    """Tin-Skulls: a stencilled serial on a pale plate: four black figures and a plate glyph, rivets at the corners."""
    im, hm, s = _begin(alb)
    ov = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    d.rectangle([20, 20, s - 20, s - 20], fill=(214, 208, 192, 170))
    d.rectangle([20, 20, s - 20, s - 20], outline=(24, 24, 24, 255), width=18)
    blk = (20, 20, 20, 245)
    for i, segs in enumerate(("abfg", "adg", "bcef", "cdeg")):  # plate figures, not numerals
        _seg_fig(d, 70 + i * 140, 250, 96, 230, segs, blk)
    # The glyph after the figures: a triangle with a bar (a plate mark, not a letter)
    d.polygon([(640, 470), (700, 470), (670, 260)], fill=blk)
    d.rectangle([622, 360, 718, 380], fill=(214, 208, 192, 255))
    for cx, cy in ((60, 60), (s - 60, 60), (60, s - 60), (s - 60, s - 60)):
        d.ellipse([cx - 18, cy - 18, cx + 18, cy + 18], fill=(70, 66, 60, 255))
    ImageDraw.Draw(hm).rectangle([60, 250, s - 60, 480], fill=120)
    _end(alb, h, im, hm, ov, 0.3)
    rgh[:] = np.clip(rgh * 0.85, 0.06, 0.98)


def _paint_ddv_hand(alb, rgh, met, ao, h) -> None:
    """Dust-Devils: the horns in red ochre over an open red hand, on granite."""
    im, hm, s = _begin(alb)
    ov = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    red = (158, 44, 28, 215)
    cx = s // 2
    d.arc([cx - 260, 40, cx - 20, 330], start=100, end=250, fill=red, width=42)
    d.arc([cx + 20, 40, cx + 260, 330], start=290, end=80, fill=red, width=42)
    d.rectangle([cx - 150, 300, cx + 150, 336], fill=red)
    _hand(d, cx + 20, 560, 1.15, red)
    rng = np.random.default_rng(1212)
    for _ in range(260):  # weathered flecks in the paint
        x, y = rng.uniform(80, s - 80), rng.uniform(40, s - 40)
        r = rng.uniform(2, 7)
        d.ellipse([x - r, y - r, x + r, y + r], fill=(0, 0, 0, 0))
    _end(alb, h, im, hm, ov, 0.2)


def _paint_lf_bone(alb, rgh, met, ao, h) -> None:
    """Goldclaws: the train's weight scratched on an oracle bone in squared spirals, and an odd count of pits."""
    im, hm, s = _begin(alb)
    ov = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    dh = ImageDraw.Draw(hm)
    ink = (70, 52, 36, 230)
    for col in range(3):
        for row in range(4):
            x0, y0 = 120 + col * 190, 90 + row * 150
            pts = [(x0, y0), (x0 + 100, y0), (x0 + 100, y0 + 100), (x0 + 20, y0 + 100), (x0 + 20, y0 + 25), (x0 + 75, y0 + 25), (x0 + 75, y0 + 75), (x0 + 45, y0 + 75)]
            if (col + row) % 3 == 1:
                pts = pts[:6]
            d.line(pts, fill=ink, width=8)
            dh.line(pts, fill=40, width=8)
    for k in range(7):  # the odd count: seven burn pits
        x = 110 + k * 82
        d.ellipse([x - 16, s - 110, x + 16, s - 78], fill=(48, 34, 24, 230))
        dh.ellipse([x - 16, s - 110, x + 16, s - 78], fill=30)
    _end(alb, h, im, hm, ov, 0.7)


def _paint_fdy_receipt(alb, rgh, met, ao, h) -> None:
    """Fourth Dynasty: a stamped receipt: columns of brush marks and the vermilion seal of the Court."""
    im, hm, s = _begin(alb)
    ov = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    rng = np.random.default_rng(1616)
    d.rectangle([28, 28, s - 28, s - 28], outline=(44, 96, 78, 220), width=10)
    for c in range(5):
        x = 600 - c * 108
        y = 70
        while y < 640:
            kind = int(rng.integers(0, 4))
            w = 40 + rng.uniform(-6, 6)
            if kind == 0:
                d.line([(x - w / 2, y), (x + w / 2, y)], fill=(24, 22, 20, 235), width=7)
            elif kind == 1:
                d.line([(x, y - 10), (x, y + 26)], fill=(24, 22, 20, 235), width=7)
                d.line([(x - w / 2, y + 6), (x + w / 2, y + 6)], fill=(24, 22, 20, 235), width=6)
            elif kind == 2:
                d.rectangle([x - w / 2, y - 6, x + w / 2, y + 22], outline=(24, 22, 20, 235), width=6)
            else:
                d.line([(x - w / 2, y + 20), (x, y - 6), (x + w / 2, y + 20)], fill=(24, 22, 20, 235), width=6)
            y += 46 + rng.uniform(0, 12)
    d.rectangle([90, 470, 270, 650], fill=(178, 42, 28, 225))
    d.rectangle([108, 488, 252, 632], outline=(240, 214, 190, 200), width=8)
    d.line([(130, 520), (230, 520), (230, 600), (150, 600), (150, 545), (205, 545)], fill=(240, 214, 190, 200), width=9)
    _end(alb, h, im, hm, ov, 0.2)


def _paint_kr_jack(alb, rgh, met, ao, h) -> None:
    """Tei Lete: the White Moon with a red tail under it, on teal."""
    im, hm, s = _begin(alb)
    ov = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    d.rectangle([0, 0, s, s], fill=(22, 118, 116, 205))
    cx, cy, r = s * 0.48, s * 0.36, 150
    d.polygon([(cx - 70, cy + 120), (cx + 70, cy + 120), (cx + 120, cy + 250), (cx + 30, cy + 330), (cx + 90, cy + 430), (cx - 10, cy + 340), (cx - 80, cy + 250)], fill=(176, 36, 30, 245))
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(240, 236, 220, 250))
    d.ellipse([cx - r + 18, cy - r + 18, cx + r - 18, cy + r - 18], outline=(214, 208, 190, 220), width=6)
    _end(alb, h, im, hm, ov, 0.1)


def _paint_lr_flag(alb, rgh, met, ao, h) -> None:
    """Lake Reavers: a white fir over a bronze oar, on lye-grey."""
    im, hm, s = _begin(alb)
    ov = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    d.rectangle([0, 0, s, s], fill=(150, 152, 146, 215))
    white = (238, 236, 226, 250)
    cx = s * 0.5
    for k, (w, y) in enumerate(((320, 470), (250, 360), (180, 255), (110, 160))):
        d.polygon([(cx - w / 2, y), (cx + w / 2, y), (cx, y - 150)], fill=white)
    d.rectangle([cx - 18, 470, cx + 18, 540], fill=white)
    bronze = (176, 122, 56, 250)
    d.line([(90, 640), (620, 560)], fill=bronze, width=26)
    d.polygon([(600, 530), (720, 512), (728, 590), (612, 606)], fill=bronze)
    _end(alb, h, im, hm, ov, 0.1)


# ==============================================================================
# 2. MATERIALS (1K PBR from core/materials/library)
# ==============================================================================

def _m(name: str, lib: str, tint, keep=0.55, rb=0.0, met=0.0, tile=0.8, **kw) -> PBRMatSpec:
    return PBRMatSpec(name, lib, tint=tint, keep=keep, rough_bias=rb, metallic=met, tile_m=tile, out_res=1024, **kw)


def _decal(name: str, lib: str, painter, tint=(0.85, 0.85, 0.85), keep=0.5, rb=0.0, met=0.0) -> PBRMatSpec:
    return PBRMatSpec(name, lib, tint=tint, keep=keep, rough_bias=rb, metallic=met, wrap_repeat=False, out_res=1024, painter=painter)


def build_materials() -> Dict[str, PBRMatSpec]:
    L = [
        # stone
        _m("basalt", "rock.basalt.vesicular", (0.22, 0.215, 0.21), 0.22, 0.04, tile=0.9),
        _m("basalt_black", "stone.flag.basalt", (0.15, 0.15, 0.16), 0.45, 0.02, tile=0.8),
        _m("basalt_green", "rock.basalt.flowbanded", (0.30, 0.35, 0.31), 0.5, 0.04, tile=0.9),
        _m("granite", "rock.granite.tor", (0.62, 0.55, 0.48), 0.6, 0.04, tile=1.1),
        _m("granite_grey", "rock.granite.tor", (0.52, 0.52, 0.51), 0.45, 0.04, tile=1.1),
        _m("drystone", "rock.old_stone_wall", (0.48, 0.47, 0.45), 0.55, 0.04, tile=1.2),
        _m("desert_stone", "rock.granite.tor.b", (0.64, 0.52, 0.40), 0.4, 0.04, tile=0.9),
        _m("concrete", "concrete.ancient", (0.62, 0.60, 0.56), 0.6, 0.02, tile=1.2),
        _m("pale_brick", "brick.buff", (0.86, 0.80, 0.68), 0.6, 0.02, tile=1.0),
        _m("lime", "plaster.white_stucco_02", (0.90, 0.88, 0.82), 0.6, 0.02, tile=1.0),
        _m("verdigris_glaze", "ceramic.celadon.glazed", (0.34, 0.60, 0.46), 0.5, -0.06, tile=0.6),
        _m("nitre_stone", "mineral.crust.brucite", (0.86, 0.85, 0.80), 0.55, 0.06, tile=0.8),
        _m("salt_block", "rock.halite.cut", (0.90, 0.88, 0.84), 0.6, -0.02, tile=0.5),
        _m("alabaster", "stone.alabaster", (0.92, 0.89, 0.84), 0.6, -0.04, tile=0.6),
        # ground pads
        _m("g_road", "ground.road.ruts", (0.50, 0.44, 0.36), 0.65, 0.04, tile=1.6),
        _m("g_fell", "ground.fellfield.fines", (0.50, 0.49, 0.46), 0.65, 0.04, tile=1.6),
        _m("g_steppe", "ground.steppe", (0.54, 0.48, 0.38), 0.65, 0.04, tile=1.6),
        _m("g_wash", "ground.wadi.cobble", (0.62, 0.52, 0.40), 0.65, 0.04, tile=1.6),
        _m("g_sand", "ground.sand.dune", (0.76, 0.64, 0.46), 0.65, 0.04, tile=1.6),
        _m("g_salt", "ground.salt", (0.86, 0.84, 0.80), 0.65, 0.04, tile=1.6),
        _m("g_soda", "ground.soda.crust", (0.78, 0.77, 0.72), 0.65, 0.04, tile=1.6),
        _m("g_nitre", "ground.efflorescence", (0.80, 0.78, 0.72), 0.65, 0.04, tile=1.6),
        _m("g_reed", "ground.reedbed", (0.34, 0.31, 0.22), 0.35, 0.0, tile=1.6),
        _m("g_jungle", "ground.cloudforest.litter", (0.36, 0.32, 0.22), 0.65, 0.02, tile=1.6),
        _m("g_beach", "ground.damp_beach_sand", (0.62, 0.56, 0.44), 0.65, 0.0, tile=1.6),
        _m("g_cinder", "ground.cinder", (0.30, 0.28, 0.27), 0.65, 0.04, tile=1.6),
        _m("g_burn", "ground.burn", (0.26, 0.23, 0.20), 0.65, 0.04, tile=1.6),
        _m("g_rime", "ground.rime.crust", (0.80, 0.82, 0.84), 0.65, 0.0, tile=1.6),
        _m("g_grus", "ground.gravelly_sand", (0.66, 0.56, 0.44), 0.65, 0.04, tile=1.6),
        _m("g_basin", "ground.playa.red", (0.66, 0.56, 0.46), 0.65, 0.04, tile=1.6),
        # wood and plant
        _m("plank", "wood.weathered_brown_planks", (0.50, 0.40, 0.30), 0.6, 0.04, tile=0.8),
        _m("timber", "wood.timber", (0.52, 0.40, 0.28), 0.6, 0.02, tile=0.8),
        _m("tarred", "wood.tarred", (0.20, 0.17, 0.14), 0.55, 0.0, tile=0.8),
        _m("wood_black", "wood.plank.smoked", (0.08, 0.08, 0.08), 0.35, 0.02, tile=0.8),
        _m("fir_bark", "bark.spruce", (0.40, 0.32, 0.26), 0.6, 0.04, tile=0.7),
        _m("hemlock_bark", "bark.pine.scale", (0.44, 0.33, 0.25), 0.6, 0.04, tile=0.7),
        _m("juniper", "bark.juniper", (0.52, 0.40, 0.30), 0.6, 0.04, tile=0.6),
        _m("mesquite", "bark.mesquite", (0.46, 0.36, 0.28), 0.6, 0.04, tile=0.6),
        _m("poplar", "bark.poplar.euphrates", (0.56, 0.52, 0.44), 0.6, 0.04, tile=0.7),
        _m("endgrain", "wood.endgrain", (0.70, 0.56, 0.40), 0.6, 0.02, tile=0.5),
        _m("charred", "bark.char", (0.10, 0.09, 0.08), 0.5, 0.06, tile=0.6),
        _m("bamboo", "wood.bamboo001c", (0.66, 0.60, 0.40), 0.6, 0.0, tile=0.5),
        _m("palm_frond", "leaf.palm.thatch", (0.56, 0.50, 0.34), 0.6, 0.04, tile=0.6),
        _m("reed", "reed.bundle", (0.62, 0.56, 0.38), 0.6, 0.04, tile=0.5),
        _m("brush", "foliage.thorn.cut", (0.44, 0.40, 0.30), 0.6, 0.04, tile=0.6),
        _m("myrtle", "foliage.tea.clipped", (0.28, 0.40, 0.22), 0.6, 0.0, tile=0.4),
        _m("coopered", "wood.oak.coopered", (0.50, 0.38, 0.26), 0.6, 0.0, tile=0.6),
        _m("carved", "wood.carved.reddish", (0.50, 0.32, 0.22), 0.6, 0.0, tile=0.6),
        _m("lacquer_crimson", "wood.lacquer.crimson", (0.66, 0.10, 0.08), 0.5, -0.06, tile=0.5),
        _m("abysslac", "wood.kundal.abysslac", (0.62, 0.12, 0.08), 0.5, -0.04, tile=0.6),
        _m("wicker", "fibre.wicker", (0.58, 0.47, 0.30), 0.22, 0.04, tile=0.5),
        _m("pandanus", "weave.matting.palm", (0.70, 0.60, 0.42), 0.6, 0.04, tile=0.5),
        # textiles, cord
        _m("burlap", "cloth.weave.burlap", (0.60, 0.50, 0.36), 0.6, 0.04, tile=0.5),
        _m("burlap_sulfur", "cloth.weave.burlap", (0.72, 0.64, 0.30), 0.55, 0.04, tile=0.5),
        _m("silk", "cloth.silk.slub", (0.86, 0.80, 0.66), 0.55, -0.04, tile=0.5),
        _m("felt", "cloth.felt", (0.66, 0.60, 0.50), 0.6, 0.04, tile=0.6),
        _m("felt_smoked", "cloth.felt", (0.30, 0.27, 0.24), 0.55, 0.04, tile=0.6),
        _m("raddle", "plaster.limewash.red", (0.62, 0.16, 0.12), 0.45, 0.06, tile=0.5),
        _m("canvas_striped", "cloth.canvas.striped", (0.70, 0.62, 0.50), 0.6, 0.02, tile=0.8),
        _m("goathair", "cloth.goathair.saha", (0.30, 0.26, 0.22), 0.6, 0.04, tile=0.6),
        _m("yak_black", "cloth.tent.black", (0.06, 0.06, 0.06), 0.4, 0.04, tile=0.6),
        _m("crimson_rag", "cloth.cotton.coarse", (0.62, 0.08, 0.06), 0.4, 0.02, tile=0.4),
        _m("cream_rag", "cloth.cotton.coarse", (0.86, 0.80, 0.66), 0.5, 0.02, tile=0.4),
        _m("red_rag", "cloth.cotton.coarse", (0.66, 0.14, 0.10), 0.45, 0.02, tile=0.4),
        _m("sun_sail", "cloth.canvas.sail", (0.64, 0.12, 0.10), 0.45, 0.02, tile=1.0),
        _m("ochre_canopy", "cloth.canvas.tent", (0.78, 0.56, 0.28), 0.55, 0.02, tile=0.9),
        _m("oilskin", "cloth.oilskin.tarred_seams", (0.30, 0.26, 0.20), 0.6, 0.0, tile=0.6),
        _m("rope", "fibre.rope.twist", (0.62, 0.52, 0.38), 0.6, 0.04, tile=0.3),
        _m("net_cord", "fibre.rope", (0.56, 0.50, 0.40), 0.6, 0.04, tile=0.3),
        _m("paper", "paper.parchment", (0.86, 0.80, 0.66), 0.6, 0.0, tile=0.4),
        # hide, bone
        _m("hide", "leather.buckskin", (0.60, 0.46, 0.32), 0.6, 0.02, tile=0.6),
        _m("hide_sewn", "hide.panels.sewn", (0.56, 0.44, 0.32), 0.6, 0.02, tile=0.8),
        _m("hide_black", "leather.cuir_bouilli", (0.08, 0.07, 0.06), 0.4, -0.08, tile=0.6),
        _m("goatskin", "leather.buckskin", (0.36, 0.26, 0.18), 0.5, -0.04, tile=0.5),
        _m("leather", "leather.polished", (0.36, 0.24, 0.16), 0.55, 0.0, tile=0.5),
        _m("bone", "organic.bone", (0.86, 0.80, 0.68), 0.6, 0.0, tile=0.4),
        _m("ivory", "bone.ivory", (0.92, 0.88, 0.78), 0.6, -0.04, tile=0.4),
        _m("horn", "bone.horn", (0.46, 0.38, 0.30), 0.6, -0.04, tile=0.4),
        _m("feather_ochre", "feather.flight", (0.62, 0.24, 0.12), 0.45, 0.02, tile=0.3),
        _m("lizard_scale", "skin.reptile.scales", (0.48, 0.44, 0.34), 0.6, 0.0, tile=0.4),
        _m("eggshell", "organic.bone", (0.90, 0.86, 0.76), 0.5, -0.06, tile=0.3),
        _m("shell_white", "shell.nacre", (0.94, 0.92, 0.88), 0.55, -0.08, tile=0.4),
        # metal
        _m("bronze", "metal.bronze.cast", (0.74, 0.54, 0.28), 0.55, -0.06, 0.9, tile=0.5),
        _m("verdigris", "metal.bronze.verdigris", (0.34, 0.62, 0.52), 0.55, -0.02, 0.6, tile=0.5),
        _m("iron", "metal.iron.pitted", (0.34, 0.33, 0.32), 0.6, 0.0, 0.85, tile=0.5),
        _m("iron_black", "metal.iron", (0.07, 0.07, 0.07), 0.45, 0.02, 0.8, tile=0.5),
        _m("rust", "metal.rust.heavy", (0.46, 0.26, 0.16), 0.6, 0.06, 0.5, tile=0.6),
        _m("hullplate", "metal.ancient.white", (0.80, 0.78, 0.72), 0.6, -0.02, 0.6, tile=0.8),
        _m("salvage", "armor.salvage.tread_plate", (0.40, 0.42, 0.44), 0.55, 0.0, 0.85, tile=0.6),
        _m("rail_iron", "metal.rail.rusted", (0.42, 0.30, 0.22), 0.6, 0.04, 0.7, tile=0.6),
        _m("corrugated", "metal.corrugated.rusty", (0.50, 0.36, 0.26), 0.6, 0.04, 0.6, tile=0.8),
        _m("tin", "metal.tin.patchwork", (0.66, 0.66, 0.64), 0.6, -0.04, 0.85, tile=0.5),
        _m("gilt", "metal.gilt.leaf", (0.90, 0.72, 0.32), 0.5, -0.1, 0.95, tile=0.4),
        # ceramic, glass, goods
        _m("terracotta", "ceramic.terracotta", (0.66, 0.40, 0.26), 0.6, 0.02, tile=0.5),
        _m("terracotta_sooty", "ceramic.terracotta.sooty", (0.48, 0.30, 0.22), 0.6, 0.06, tile=0.5),
        _m("glass_smoked", "glass.frosted", (0.46, 0.44, 0.38), 0.5, -0.3, tile=0.4),
        _m("cullet", "glass.bottle", (0.30, 0.52, 0.40), 0.5, -0.3, tile=0.3),
        _m("cullet_amber", "glass.bottle", (0.66, 0.42, 0.16), 0.5, -0.3, tile=0.3),
        _m("sulfur", "ground.sulfur.crust", (0.86, 0.76, 0.26), 0.6, 0.04, tile=0.4),
        _m("wax", "wax.machine", (0.72, 0.62, 0.40), 0.55, -0.1, tile=0.4),
        _m("tea_brick", "food.crust", (0.30, 0.20, 0.12), 0.55, 0.04, tile=0.3),
        _m("grain", "straw.bedding", (0.74, 0.62, 0.38), 0.6, 0.04, tile=0.4),
        _m("spice", "earth.clay.raw", (0.72, 0.42, 0.18), 0.5, 0.04, tile=0.4),
        _m("dung", "earth.dung.stack", (0.32, 0.26, 0.20), 0.6, 0.04, tile=0.4),
        _m("fish_dried", "skin.marine", (0.62, 0.54, 0.40), 0.55, 0.0, tile=0.3),
        _m("rubber", "rubber.tyre", (0.12, 0.11, 0.10), 0.55, 0.04, tile=0.5),
        _m("earth", "earth.rammed", (0.50, 0.42, 0.32), 0.6, 0.04, tile=0.8),
        # painted marks
        _decal("dec_rv_tally", "rock.granite.tor", _paint_rv_tally, tint=(0.52, 0.52, 0.51), keep=0.45),
        _decal("dec_fg_tally", "rock.old_stone_wall", _paint_fg_tally, tint=(0.50, 0.49, 0.47), keep=0.5),
        _decal("dec_ge_daub", "rock.basalt.vesicular", _paint_ge_daub, tint=(0.40, 0.38, 0.36), keep=0.5),
        _decal("dec_ts_serial", "metal.ancient.white", _paint_ts_serial, tint=(0.80, 0.78, 0.72), keep=0.5, met=0.4),
        _decal("dec_ddv_hand", "rock.granite.tor", _paint_ddv_hand, tint=(0.64, 0.56, 0.48), keep=0.55),
        _decal("dec_lf_bone", "organic.bone", _paint_lf_bone, tint=(0.88, 0.82, 0.70), keep=0.55),
        _decal("dec_fdy_receipt", "paper.parchment", _paint_fdy_receipt, tint=(0.88, 0.82, 0.68), keep=0.55),
        _decal("dec_kr_jack", "cloth.canvas.sail", _paint_kr_jack, tint=(0.80, 0.80, 0.76), keep=0.4),
        _decal("dec_lr_flag", "cloth.canvas.sail", _paint_lr_flag, tint=(0.80, 0.80, 0.76), keep=0.4),
    ]
    return {s.name: s for s in L}


# ==============================================================================
# 3. GEOMETRY HELPERS
# ==============================================================================

class SubBuilder(MultiMatMeshBuilder):
    """Forwards every primitive to a parent builder through a local rotation and offset (nested groups)."""

    def __init__(self, parent: MultiMatMeshBuilder, rot: Optional[np.ndarray] = None, offset: V3 = (0.0, 0.0, 0.0)) -> None:
        self.parent = parent
        self.name = parent.name
        self.mat_specs = parent.mat_specs
        self.R = (np.eye(3, dtype=np.float32) if rot is None else rot).astype(np.float32)
        self.T = np.asarray(offset, dtype=np.float32)

    def add_raw(self, region, pos, nrm, uv, idx, rot=None, offset=None) -> None:  # type: ignore[override]
        p = pos.astype(np.float32, copy=True)
        n = nrm.astype(np.float32, copy=True)
        if rot is not None:
            p = p @ rot.T
            n = n @ rot.T
        if offset is not None:
            p = p + np.asarray(offset, dtype=np.float32)
        self.parent.add_raw(region, p, n, uv, idx, rot=self.R, offset=self.T)


def _vertex_normals(pos: np.ndarray, idx: np.ndarray) -> np.ndarray:
    tris = idx.reshape(-1, 3)
    fn = np.cross(pos[tris[:, 1]] - pos[tris[:, 0]], pos[tris[:, 2]] - pos[tris[:, 0]])
    vn = np.zeros_like(pos)
    for k in range(3):
        np.add.at(vn, tris[:, k], fn)
    ln = np.linalg.norm(vn, axis=1, keepdims=True)
    return vn / np.maximum(ln, 1e-9)


PAD_U = (0.0, 0.55, 0.86, 1.0)
PAD_H = (1.0, 0.97, 0.80, 0.0)


class Root:
    """One setpiece root: a builder, an optional ground pad, and its box colliders."""

    def __init__(self, name: str, mats: Dict[str, PBRMatSpec]) -> None:
        self.name = name
        self.m = MultiMatMeshBuilder(name, mats)
        self.cols: List[Tuple[float, float, float, float, float, float]] = []
        self.padp: Optional[Tuple[float, float, float, float, float]] = None

    def pad(self, mat: str, rx: float, rz: float, h: float, cx: float = 0.0, cz: float = 0.0, seed: int = 0, n: int = 26) -> None:
        """An elliptical ground pad or mound, edge on y = 0, crown at y = h."""
        self.padp = (rx, rz, h, cx, cz)
        rng = np.random.default_rng(seed + 7)
        k1, k2 = rng.uniform(0, TAU, 2)
        pos = [(cx, h, cz)]
        for u, fh in zip(PAD_U[1:], PAD_H[1:]):
            for j in range(n):
                a = TAU * j / n
                w = 1.0 + (0.07 * math.sin(3 * a + k1) + 0.05 * math.sin(5 * a + k2)) * (u ** 2)
                pos.append((cx + rx * u * w * math.cos(a), h * fh, cz + rz * u * w * math.sin(a)))
        P = np.asarray(pos, np.float32)
        tri = []
        for j in range(n):
            tri += [0, 1 + (j + 1) % n, 1 + j]
        for r in range(2):
            b0, b1 = 1 + r * n, 1 + (r + 1) * n
            for j in range(n):
                j1 = (j + 1) % n
                tri += [b0 + j, b0 + j1, b1 + j1, b0 + j, b1 + j1, b1 + j]
        I = np.asarray(tri, np.uint32)
        N = _vertex_normals(P, I)
        N[N[:, 1] < 0] *= -1.0
        tile = self.m.mat_specs[mat].tile_m
        UV = np.stack([P[:, 0] / tile, P[:, 2] / tile], axis=1)
        self.m.add_raw(mat, P, N, UV, I)

    def y(self, x: float, z: float) -> float:
        if self.padp is None:
            return 0.0
        rx, rz, h, cx, cz = self.padp
        u = math.hypot((x - cx) / rx, (z - cz) / rz)
        return float(np.interp(u, PAD_U, PAD_H)) * h if u < 1.0 else 0.0

    def col(self, sx: float, sy: float, sz: float, cx: float = 0.0, cz: float = 0.0, y0: float = 0.0) -> None:
        self.cols.append((sx, sy, sz, cx, cz, y0))

    def finish(self) -> SceneNodeSpec:
        # Press anything built below the ground flat onto it, then ground the root at min_y == 0.
        allp = []
        for mat in self.m._pos:
            for arr in self.m._pos[mat]:
                np.maximum(arr[:, 1], 0.0, out=arr[:, 1])
                allp.append(arr)
        mn = float(np.vstack(allp)[:, 1].min())
        for arr in allp:
            arr[:, 1] -= mn
        assert self.cols, f"{self.name}: no collider"
        kids = [
            SceneNodeSpec(name=f"{self.name}_Col{i}-convcolonly", collider=build_convex_box_collider((sx, sy, sz), y0, cx, cz))
            for i, (sx, sy, sz, cx, cz, y0) in enumerate(self.cols)
        ]
        return SceneNodeSpec(name=self.name, visual=self.m, children=kids)


def post(m, mat, x, z, h, r, y0=0.0, taper=0.85, n=10) -> None:
    m.add_cylinder(mat, r, r * taper, h, n_seg=n, center=(x, y0 + h * 0.5, z))


def tube(m, mat, p0, p1, r, r1=None, n=8) -> None:
    m.add_tube_between(mat, p0, p1, r, r1, n_seg=n)


def rock(m, mat, x, z, rx, ry, rz, y0=0.0, seed=1, yaw=0.0) -> None:
    m.add_rock_boulder(mat, (rx, ry, rz), y0, cx=x, cz=z, seed=seed, n_seg=10, n_rings=6, rot=rot_y(yaw) if yaw else None)


def cairn(m, mat, x, z, r, h, y0=0.0, seed=1, tiers=3) -> None:
    """Stacked stones: a broad ring at the foot narrowing to a capstone."""
    rng = np.random.default_rng(seed)
    y = y0
    for t in range(tiers):
        rr = r * (1.0 - 0.28 * t)
        th = h / tiers
        cnt = max(1, 5 - 2 * t)
        for k in range(cnt):
            a = TAU * k / cnt + rng.uniform(0, 0.6)
            d = rr * 0.5 if cnt > 1 else 0.0
            rock(m, mat, x + d * math.cos(a), z + d * math.sin(a), rr * 0.6, th * 0.5, rr * 0.52, y - 0.03, seed=seed * 31 + t * 7 + k, yaw=a)
        y += th * 0.85
    rock(m, mat, x, z, r * 0.34, h * 0.09, r * 0.28, y - 0.04, seed=seed + 99)


def sack(m, mat, x, y, z, r, sy=0.62, yaw=0.0, tie=None) -> None:
    m.add_sphere(mat, r, center=(x, y + r * sy * 0.92, z), n_seg=12, n_rings=7, scale_xyz=(1.0, sy, 0.78), rot=rot_y(yaw))
    if tie:
        dx, dz = math.cos(yaw) * r * 0.95, -math.sin(yaw) * r * 0.95
        m.add_cylinder(tie, 0.05 * r / 0.25, 0.03 * r / 0.25, 0.14 * r / 0.25, n_seg=8, axis="x", center=(x + dx, y + r * sy * 0.95, z + dz), rot=rot_y(yaw))


def barrel(m, staves, hoops, x, y, z, r, h, lying_yaw=None) -> None:
    if lying_yaw is None:
        g = SubBuilder(m, None, (x, y, z))
    else:
        g = SubBuilder(m, rot_y(lying_yaw) @ rot_z(PI / 2), (x, y + r * 0.96, z))
        g = SubBuilder(g, None, (0.0, -h / 2, 0.0))
    g.add_lathe(staves, [(0.0, 0.0), (r * 0.84, 0.0), (r, h * 0.5), (r * 0.84, h), (0.0, h)], n_seg=14)
    for t in (0.14, 0.86):
        rr = r * (0.84 + 0.16 * math.sin(PI * t)) + 0.006
        g.add_annulus(hoops, rr - 0.01, rr, h * t - 0.025, h * t + 0.025, n_seg=14)


def jar(m, mat, x, y, z, r, h, rot=None) -> None:
    prof = [(0.0, 0.0), (r * 0.55, 0.0), (r, h * 0.42), (r * 0.82, h * 0.74), (r * 0.36, h * 0.88), (r * 0.42, h), (r * 0.30, h), (0.0, h * 0.9)]
    m.add_lathe(mat, prof, n_seg=14, rot=rot, offset=(x, y, z))


def shard(m, mat, x, y, z, r, a0, yaw, tilt=1.35) -> None:
    """A curved potsherd lying on the ground."""
    m.add_lathe(mat, [(r, 0.0), (r * 0.96, 0.10)], n_seg=4, theta0=a0, theta1=a0 + 0.9,
                rot=rot_y(yaw) @ rot_x(tilt), offset=(x, y + 0.02, z))


def wheel(m, wood, cx, cy, cz, r, rot=None, spokes=10, tire=None, broken=0) -> None:
    """A spoked wheel built flat (axle on y), then turned by `rot`."""
    g = SubBuilder(m, rot, (cx, cy, cz))
    g.add_torus(wood, r, 0.035, n_maj=20, n_min=6, arc0=0.0, arc1=TAU - broken * TAU / spokes)
    if tire:
        g.add_torus(tire, r + 0.03, 0.014, n_maj=20, n_min=4, arc0=0.0, arc1=TAU - broken * TAU / spokes)
    g.add_cylinder(wood, 0.075, 0.075, 0.16, n_seg=10, center=(0.0, 0.0, 0.0))
    for k in range(spokes - broken):
        a = TAU * (k + 0.5) / spokes
        g.add_tube_between(wood, (0.07 * math.cos(a), 0.0, 0.07 * math.sin(a)), (r * math.cos(a), 0.0, r * math.sin(a)), 0.018, n_seg=5, caps=False)


def wheel_flat(m, wood, x, y, z, r, tire=None, broken=0) -> None:
    wheel(m, wood, x, y + 0.045, z, r, None, tire=tire, broken=broken)


def wheel_up(m, wood, x, y, z, r, yaw=0.0, tire=None, broken=0) -> None:
    """A standing wheel, axle along local x turned by `yaw`."""
    wheel(m, wood, x, y + r + 0.03, z, r, rot_y(yaw) @ rot_z(PI / 2), tire=tire, broken=broken)


def cart(m, wood, x, y, z, yaw=0.0, roll=0.0, pitch=0.0, L=2.0, W=1.1, wheels=(True, True), tire=None, shafts=True, bed=None, sides=(True, True, True)) -> SubBuilder:
    """A two-wheeled cart, axle on local z; roll tips it about its length (a lost wheel side drops)."""
    bed = bed or wood
    g = SubBuilder(m, rot_y(yaw) @ rot_x(roll) @ rot_z(pitch), (x, y, z))
    g.add_box(bed, (L, 0.06, W), (0.0, 0.66, 0.0))
    for k in range(3):
        g.add_box(wood, (0.08, 0.08, W), (-L / 2 + 0.1 + k * (L - 0.2) / 2, 0.59, 0.0))
    if sides[0]:
        g.add_box(bed, (L, 0.26, 0.04), (0.0, 0.82, W / 2 - 0.02))
    if sides[1]:
        g.add_box(bed, (L, 0.26, 0.04), (0.0, 0.82, -W / 2 + 0.02))
    if sides[2]:
        g.add_box(bed, (0.04, 0.26, W), (-L / 2 + 0.02, 0.82, 0.0))
    g.add_cylinder(wood, 0.045, 0.045, W + 0.26, n_seg=8, axis="z", center=(0.0, 0.5, 0.0))
    for side, has in zip((1.0, -1.0), wheels):
        if has:
            wheel(g, wood, 0.0, 0.5, side * (W / 2 + 0.1), 0.48, rot_x(PI / 2), tire=tire)
    if shafts:
        for s in (0.32, -0.32):
            g.add_tube_between(wood, (L / 2 - 0.1, 0.62, s), (L / 2 + 1.25, 0.18, s * 0.8), 0.035, n_seg=6)
    return g


def hull(m, mat, L, B, D, rot=None, offset=(0.0, 0.0, 0.0), s0=-0.5, s1=0.5, n_st=11, n_t=12, skip=None, rail=None, thwarts=None) -> None:
    """A clinker-ish open boat skin (double-sided material), length on x, keel at y = 0."""
    g = SubBuilder(m, rot, offset)
    us = np.linspace(s0, s1, n_st)
    ts = np.linspace(-1.0, 1.0, n_t + 1)
    tile = m.mat_specs[mat].tile_m
    P, N, UV = [], [], []
    for u in us:
        e = (2 * u) ** 2
        b = 0.5 * B * max(0.06, 1.0 - e) ** 0.55
        kr = 0.28 * D * (2 * u) ** 4
        top = D * (1.0 + 0.22 * e)
        for t in ts:
            a = t * PI / 2
            P.append((u * L, kr + (top - kr) * (1.0 - math.cos(a)), b * math.sin(a)))
            nv = np.array([0.0, -math.cos(a), math.sin(a) * (1.0 if b > 0.02 else 0.0) + 1e-4])
            N.append(nv / np.linalg.norm(nv))
            UV.append((u * L / tile, t * D * 1.6 / tile))
    nt = n_t + 1
    I = []
    for i in range(n_st - 1):
        for j in range(n_t):
            if skip is not None and skip(i, j):
                continue
            a0, a1 = i * nt + j, i * nt + j + 1
            b0, b1 = a0 + nt, a1 + nt
            I += [a0, b0, b1, a0, b1, a1]
    g.add_raw(mat, np.asarray(P, np.float32), np.asarray(N, np.float32), np.asarray(UV, np.float32), np.asarray(I, np.uint32))
    if rail:
        for side in (0, n_t):
            pts = [tuple(P[i * nt + side]) for i in range(n_st)]
            g.add_polyline_tube(rail, pts, 0.03, n_seg=6)
    if thwarts:
        for u in thwarts:
            e = (2 * u) ** 2
            b = 0.5 * B * max(0.06, 1.0 - e) ** 0.55
            g.add_box(thwarts and rail or mat, (0.16, 0.04, 2 * b * 0.92), (u * L, D * 0.72, 0.0))


def net(m, mat, x0, x1, y0, y1, z, step=0.11, th=0.01, sag=0.06) -> None:
    """A hung net as a grid of thin cords."""
    nx = int(round((x1 - x0) / step))
    ny = int(round((y1 - y0) / step))
    for i in range(nx + 1):
        x = x0 + i * (x1 - x0) / nx
        m.add_box(mat, (th, y1 - y0, th), (x, 0.5 * (y0 + y1), z))
    for j in range(ny + 1):
        y = y0 + j * (y1 - y0) / ny
        m.add_box(mat, (x1 - x0, th, th), (0.5 * (x0 + x1), y - sag * (1 - j / ny), z))


def flag(m, cloth, pole, x, z, y0, pole_h, fw, fh, r=0.045, yaw=0.0) -> None:
    post(m, pole, x, z, pole_h, r, y0=y0, taper=0.8)
    g = SubBuilder(m, rot_y(yaw), (x, y0, z))
    g.add_quad_panel(cloth, fw, fh, (r + fw / 2, pole_h - fh / 2 - 0.08, 0.0), double_sided=True)
    g.add_tube_between("rope", (0.0, pole_h - 0.06, 0.0), (r + 0.02, pole_h - 0.08, 0.0), 0.008, n_seg=4)


def coil(m, mat, x, y, z, r, turns=3, th=0.022) -> None:
    for k in range(turns):
        m.add_torus(mat, r - k * 0.012, th, n_maj=14, n_min=5, offset=(x, y + th + k * th * 1.7, z))


def waterskin(m, skin, x, y, z, s=1.0, rot=None) -> None:
    """A goat-skin bag hung neck up (y is the neck tip)."""
    g = SubBuilder(m, rot, (x, y, z))
    g.add_sphere(skin, 0.2 * s, center=(0.0, -0.34 * s, 0.0), n_seg=12, n_rings=7, scale_xyz=(1.0, 1.35, 0.72))
    g.add_cylinder(skin, 0.05 * s, 0.035 * s, 0.12 * s, n_seg=8, center=(0.0, -0.06 * s, 0.0))
    for sx in (-1.0, 1.0):
        for sy in (-0.5, -0.14):
            g.add_tube_between(skin, (sx * 0.11 * s, sy * s, 0.0), (sx * 0.26 * s, sy * s + 0.05 * s, 0.0), 0.03 * s, 0.018 * s, n_seg=6)


def caltrop(m, mat, x, y, z, s=0.05, seed=0) -> None:
    rng = np.random.default_rng(seed)
    R = rot_y(rng.uniform(0, TAU))
    dirs = np.array([(0, 1, 0), (0.943, -0.333, 0), (-0.471, -0.333, 0.816), (-0.471, -0.333, -0.816)], np.float32) @ R.T
    c = np.array((x, y + s * 0.34, z), np.float32)
    for d in dirs:
        m.add_tube_between(mat, tuple(c), tuple(c + d * s), 0.007, 0.0015, n_seg=4)


def scale_plate(m, mat, x, y, z, w, h, rot=None) -> None:
    """A rounded lacquered scale, about 1 cm thick."""
    m.add_sphere(mat, 0.5, center=(x, y, z), n_seg=8, n_rings=4, scale_xyz=(w, h, 0.02), rot=rot)


# ==============================================================================
# 4. THE KITS
# ==============================================================================

KitFn = Callable[[Dict[str, PBRMatSpec]], List[SceneNodeSpec]]


# ---------- BF-04 Red-Chalk Reivers (rv): basalt gorge, dry-stone, smoked felt, bronze, red raddle ----------
def kit_rv(M) -> List[SceneNodeSpec]:
    out = []
    # 1. The arrears toll boom: a chain between two dry-stone cairn towers, a bronze steelyard on a frame
    r = Root("BdtRv_ArrearsTollBoom", M); m = r.m
    r.pad("g_road", 2.2, 1.1, 0.22, seed=41)
    for sx in (-1.45, 1.45):
        y0 = r.y(sx, 0.0) - 0.04
        m.add_cylinder("drystone", 0.44, 0.34, 1.35, n_seg=9, smooth=False, center=(sx, y0 + 0.675, 0.0))
        rock(m, "granite_grey", sx, 0.0, 0.36, 0.1, 0.32, y0 + 1.33, seed=int(sx * 10) + 50)
        m.add_annulus("raddle", 0.33, 0.372, y0 + 1.0, y0 + 1.12, n_seg=9, smooth=False, offset=(sx, 0.0, 0.0))
        m.add_cylinder("iron", 0.03, 0.03, 0.12, n_seg=6, axis="x", center=(sx - math.copysign(0.38, sx), y0 + 0.98, 0.0))
    for k in range(19):
        t = k / 18.0
        x = -1.05 + 2.1 * t
        yc = r.y(0, 0) + 0.94 - 0.22 * (1 - (2 * t - 1) ** 2)
        m.add_torus("iron", 0.05, 0.011, n_maj=8, n_min=4, axis="z" if k % 2 else "y", offset=(x, yc, 0.0))
    for sx in (-0.25, 0.75):
        post(m, "timber", sx, -0.62, 1.75, 0.06, y0=r.y(sx, -0.62) - 0.05)
    tube(m, "timber", (-0.32, r.y(0, -0.6) + 1.62, -0.62), (0.82, r.y(0, -0.6) + 1.62, -0.62), 0.05)
    yb = r.y(0.25, -0.62) + 1.2
    tube(m, "bronze", (0.25, yb + 0.4, -0.62), (0.25, yb + 0.06, -0.62), 0.008)
    tube(m, "bronze", (-0.2, yb, -0.62), (0.62, yb + 0.03, -0.62), 0.02, 0.014)
    m.add_sphere("bronze", 0.06, center=(0.56, yb - 0.1, -0.62))
    tube(m, "rope", (-0.14, yb, -0.62), (-0.14, yb - 0.3, -0.62), 0.006)
    m.add_lathe("bronze", [(0.0, 0.0), (0.16, 0.0), (0.2, 0.05), (0.0, 0.03)], n_seg=12, offset=(-0.14, yb - 0.36, -0.62))
    for k, (bx, bz) in enumerate(((-0.6, -0.55), (-0.85, -0.7))):
        m.add_box("silk", (0.5, 0.36, 0.34), (bx, r.y(bx, bz) + 0.16, bz), rot=rot_y(0.3 * k))
        m.add_box("raddle", (0.06, 0.37, 0.35), (bx, r.y(bx, bz) + 0.165, bz), rot=rot_y(0.3 * k))
    r.col(0.95, 1.6, 0.95, -1.45, 0.0); r.col(0.95, 1.6, 0.95, 1.45, 0.0); r.col(1.2, 1.8, 0.3, 0.25, -0.62)
    out.append(r.finish())

    # 2. Felled hemlock across the road under a chalk-marked lookout cairn with its horn
    r = Root("BdtRv_FelledHemlockAmbush", M); m = r.m
    r.pad("g_fell", 2.4, 1.15, 0.07, seed=42)
    y = r.y(0, 0)
    m.add_polyline_taper("hemlock_bark", [(-2.05, y + 0.25, -0.2), (-0.4, y + 0.21, 0.0), (1.9, y + 0.14, 0.28)], 0.25, 0.12, n_seg=12)
    m.add_cylinder("endgrain", 0.25, 0.25, 0.02, n_seg=12, axis="x", center=(-2.06, y + 0.25, -0.2))
    for k, (t, a) in enumerate(((0.25, 0.9), (0.4, -0.8), (0.55, 1.4), (0.7, -1.2), (0.82, 0.5), (0.92, -0.4))):
        px, pz = -2.05 + 3.95 * t, -0.2 + 0.48 * t
        py = y + 0.25 - 0.11 * t
        tube(m, "hemlock_bark", (px, py, pz), (px + 0.25, py + 0.35 + 0.1 * (k % 2), pz + 0.45 * math.sin(a)), 0.05, 0.02, n=6)
    post(m, "hemlock_bark", -2.0, -0.85, 0.42, 0.27, y0=r.y(-2.0, -0.85) - 0.03, taper=0.96, n=12)
    m.add_cylinder("endgrain", 0.26, 0.26, 0.02, n_seg=12, center=(-2.0, r.y(-2.0, -0.85) + 0.39, -0.85))
    for k in range(5):
        a = TAU * k / 5
        m.add_box("endgrain", (0.05, 0.02, 0.03), (-1.6 + 0.3 * math.cos(a), y + 0.01, -0.5 + 0.2 * math.sin(a)), rot=rot_y(a))
    cairn(m, "granite_grey", 1.5, -0.75, 0.42, 0.85, y0=r.y(1.5, -0.75) - 0.02, seed=43)
    m.add_box("raddle", (0.2, 0.06, 0.012), (1.5, r.y(1.5, -0.75) + 0.36, -0.52))
    post(m, "juniper", 1.92, -0.6, 1.2, 0.03, y0=r.y(1.92, -0.6) - 0.03)
    m.add_polyline_taper("horn", [(1.95, r.y(0, 0) + 1.0, -0.6), (2.1, r.y(0, 0) + 0.88, -0.55), (2.18, r.y(0, 0) + 0.66, -0.45)], 0.055, 0.015, n_seg=8)
    r.col(3.9, 0.55, 0.7, -0.05, 0.05); r.col(0.9, 0.9, 0.9, 1.5, -0.75)
    out.append(r.finish())

    # 3. A tolled silk train's leavings: a dropped sawbuck pack saddle, bales striped as paid, a slashed bale, a wheel
    r = Root("BdtRv_TolledSilkTrainLeavings", M); m = r.m
    r.pad("g_road", 1.9, 1.25, 0.06, seed=44)
    g = SubBuilder(m, rot_y(0.4) @ rot_z(0.5), (-0.7, r.y(-0.7, 0.2) + 0.18, 0.2))
    for sx in (-0.25, 0.25):
        g.add_tube_between("timber", (sx, 0.0, -0.3), (sx, 0.42, 0.25), 0.03, n_seg=6)
        g.add_tube_between("timber", (sx, 0.0, 0.3), (sx, 0.42, -0.25), 0.03, n_seg=6)
    for sz in (-0.24, 0.24):
        g.add_tube_between("timber", (-0.4, 0.06, sz), (0.4, 0.06, sz), 0.025, n_seg=6)
    g.add_box("felt_smoked", (0.7, 0.03, 0.8), (0.0, -0.02, 0.0))
    for k, (bx, bz, yaw, paid) in enumerate(((0.5, -0.4, 0.2, True), (1.05, 0.1, -0.5, True), (0.55, 0.35, 1.1, False))):
        by = r.y(bx, bz)
        m.add_box("silk", (0.56, 0.34, 0.38), (bx, by + 0.17, bz), rot=rot_y(yaw))
        if paid:
            m.add_box("raddle", (0.07, 0.35, 0.39), (bx, by + 0.175, bz), rot=rot_y(yaw))
        else:
            m.add_box("felt", (0.58, 0.012, 0.42), (bx, by + 0.35, bz), rot=rot_y(yaw) @ rot_x(0.12))
    for k in range(5):
        m.add_torus("silk", 0.07, 0.022, n_maj=10, n_min=5, offset=(0.95 + 0.12 * k, r.y(1, 0.6) + 0.02, 0.62 - 0.05 * k))
    wheel_flat(m, "timber", -0.9, r.y(-0.9, -0.6), -0.65, 0.42, broken=2)
    r.col(1.2, 0.45, 1.1, 0.75, 0.0); r.col(0.9, 0.5, 0.9, -0.7, 0.2)
    out.append(r.finish())

    # 4. The arrears stone: red-chalk tally in rows of ten, a red hand, a bronze disc turned face down
    r = Root("BdtRv_TurnedDiscArrearsStone", M); m = r.m
    r.pad("g_fell", 1.05, 0.85, 0.22, seed=45)
    y0 = r.y(0, 0) - 0.05
    g = SubBuilder(m, rot_z(0.04), (0.0, y0 + 0.875, -0.1))
    g.add_box("granite_grey", (0.92, 1.75, 0.36), (0.0, 0.0, 0.0))
    g.add_quad_panel("dec_rv_tally", 0.84, 1.36, (0.0, 0.12, 0.183))
    rock(m, "granite_grey", 0.5, 0.42, 0.2, 0.08, 0.17, r.y(0.5, 0.42) - 0.02, seed=46)
    m.add_cylinder("bronze", 0.17, 0.17, 0.025, n_seg=16, center=(0.5, r.y(0.5, 0.42) + 0.15, 0.42))
    m.add_annulus("bronze", 0.04, 0.06, 0.0, 0.02, n_seg=12, offset=(0.5, r.y(0.5, 0.42) + 0.163, 0.42))
    for k in range(3):
        rock(m, "granite_grey", -0.6 + 0.25 * k, 0.4 - 0.08 * k, 0.12, 0.06, 0.1, r.y(-0.5, 0.4) - 0.02, seed=47 + k)
    r.col(1.0, 1.9, 0.45, 0.0, -0.1)
    out.append(r.finish())
    return out


# ---------- BF-05 Salt-Thirsters (sth): scarp wash, burlap salt sacks, palm fronds, weathered planks ----------
def kit_sth(M) -> List[SceneNodeSpec]:
    out = []
    r = Root("BdtSth_WaterRansomDropCairn", M); m = r.m
    r.pad("g_wash", 1.5, 1.1, 0.22, seed=51)
    cairn(m, "desert_stone", -0.35, -0.15, 0.6, 1.25, y0=r.y(-0.35, -0.15) - 0.04, seed=52)
    for k, (x, z) in enumerate(((0.45, 0.35), (0.7, 0.05), (0.3, 0.65))):
        jar(m, "terracotta", x, r.y(x, z) - 0.02, z, 0.16, 0.46)
    barrel(m, "coopered", "rust", 0.95, r.y(0.95, -0.45) - 0.02, -0.45, 0.24, 0.62)
    barrel(m, "coopered", "rust", 0.55, r.y(0.55, -0.6) - 0.02, -0.6, 0.22, 0.56, lying_yaw=0.6)
    r.col(1.1, 1.3, 1.0, -0.35, -0.15); r.col(0.6, 0.65, 0.6, 0.95, -0.45)
    out.append(r.finish())

    r = Root("BdtSth_WagonWreckBarricade", M); m = r.m
    r.pad("g_wash", 2.4, 1.15, 0.07, seed=53)
    cart(m, "plank", -0.95, r.y(0, 0) - 0.3, -0.05, yaw=0.08, roll=0.45, pitch=0.0, wheels=(False, True), shafts=False, bed="plank")
    cart(m, "plank", 1.0, r.y(0, 0) + 0.22, 0.1, yaw=-0.12, roll=-1.25, wheels=(True, False), shafts=False)
    wheel_up(m, "plank", 0.0, r.y(0, 0.55) - 0.02, 0.6, 0.46, yaw=0.3)
    for k, (x, z) in enumerate(((-0.2, -0.4), (0.15, -0.55), (-1.9, 0.5), (-0.05, -0.15))):
        sack(m, "burlap", x, r.y(x, z), z, 0.27, yaw=k * 0.8, tie="rope")
    for k in range(5):
        a = -0.6 + 0.3 * k
        m.add_box("palm_frond", (1.6, 0.012, 0.3), (-0.6 + 0.4 * k, r.y(0, 0) + 0.9 - 0.08 * k, -0.15), rot=rot_y(a) @ rot_z(0.25 - 0.1 * k))
    m.add_sphere("brush", 0.5, center=(2.0, r.y(2, -0.4) + 0.2, -0.45), n_seg=10, n_rings=6, scale_xyz=(1.0, 0.6, 0.8))
    r.col(4.0, 1.3, 1.3, 0.0, 0.0)
    out.append(r.finish())

    r = Root("BdtSth_SlitSaltSackLeavings", M); m = r.m
    r.pad("g_wash", 1.7, 1.2, 0.06, seed=54)
    for k, (x, z, yaw) in enumerate(((-0.6, -0.3, 0.3), (-0.15, 0.2, 1.4), (0.5, -0.4, 2.2))):
        sack(m, "burlap", x, r.y(x, z) - 0.03, z, 0.3, sy=0.42, yaw=yaw)
        m.add_box("goathair", (0.3, 0.01, 0.06), (x, r.y(x, z) + 0.12, z + 0.2), rot=rot_y(yaw))
    m.add_lathe("salt_block", [(0.0, 0.0), (0.5, 0.0), (0.0, 0.16)], n_seg=12, offset=(0.1, r.y(0.1, 0.55) - 0.02, 0.55))
    for k, (x, z, yaw) in enumerate(((0.9, 0.2, 0.4), (1.1, -0.2, 1.3), (0.75, 0.6, 2.4), (-1.05, 0.45, 0.9))):
        m.add_box("salt_block", (0.36, 0.14, 0.22), (x, r.y(x, z) + 0.06, z), rot=rot_y(yaw) @ rot_z(0.1 * (k - 1)))
    for k in range(5):
        shard(m, "terracotta", -0.8 + 0.18 * k, r.y(-0.6, 0.6), 0.6 + 0.06 * (k % 2), 0.17, k * 1.2, k * 1.3)
    m.add_lathe("terracotta", [(0.0, 0.0), (0.1, 0.0), (0.17, 0.12), (0.16, 0.18), (0.0, 0.17)], n_seg=12, offset=(-0.4, r.y(-0.4, 0.75) - 0.01, 0.75))
    for sx in (-1.3, 1.35):
        post(m, "plank", sx, -0.8, 1.0, 0.035, y0=r.y(sx, -0.8) - 0.04)
    tube(m, "rope", (-1.3, r.y(0, 0) + 0.9, -0.8), (1.35, r.y(0, 0) + 0.86, -0.8), 0.008)
    for k in range(3):
        waterskin(m, "goatskin", -0.6 + 0.7 * k, r.y(0, 0) + 0.88, -0.8, s=0.55)
    r.col(1.7, 0.4, 1.0, -0.1, -0.1)
    out.append(r.finish())

    r = Root("BdtSth_CrackedWaterskinPole", M); m = r.m
    r.pad("g_wash", 0.95, 0.85, 0.22, seed=55)
    cairn(m, "desert_stone", 0.0, 0.0, 0.48, 0.6, y0=r.y(0, 0) - 0.05, seed=56)
    post(m, "plank", 0.0, 0.0, 2.6, 0.06, y0=r.y(0, 0) - 0.1)
    tube(m, "plank", (-0.05, r.y(0, 0) + 2.25, 0.0), (0.7, r.y(0, 0) + 2.3, 0.0), 0.035)
    tube(m, "rope", (0.6, r.y(0, 0) + 2.28, 0.0), (0.6, r.y(0, 0) + 2.02, 0.0), 0.008)
    waterskin(m, "goatskin", 0.6, r.y(0, 0) + 2.02, 0.0, s=1.0)
    m.add_box("tarred", (0.025, 0.3, 0.012), (0.6, r.y(0, 0) + 1.64, 0.145), rot=rot_z(0.4))
    m.add_box("tarred", (0.02, 0.12, 0.012), (0.66, r.y(0, 0) + 1.5, 0.14), rot=rot_z(-0.3))
    m.add_box("goathair", (0.5, 0.7, 0.012), (-0.25, r.y(0, 0) + 1.7, 0.07), rot=rot_y(0.2) @ rot_z(0.12))
    r.col(0.9, 0.7, 0.9, 0.0, 0.0); r.col(0.2, 2.6, 0.2, 0.0, 0.0)
    out.append(r.finish())
    return out


# ---------- BF-06 Glass-Eaters (ge): basalt slot, sooty terracotta, cullet, sulfur, tarred wood ----------
def kit_ge(M) -> List[SceneNodeSpec]:
    out = []
    r = Root("BdtGe_RetortTributeCairn", M); m = r.m
    r.pad("g_cinder", 1.15, 0.95, 0.22, seed=61)
    y = r.y(0, 0) - 0.04
    for k, (rr, hh) in enumerate(((0.38, 0.32), (0.32, 0.3), (0.26, 0.28))):
        m.add_cylinder("basalt", rr, rr * 0.96, hh, n_seg=7, smooth=False, center=(0.02 * k, y + hh / 2, -0.03 * k), rot=rot_y(0.4 * k))
        y += hh
    post(m, "tarred", 0.0, 0.0, 1.0, 0.05, y0=y - 0.02)
    yt = y + 0.98
    m.add_sphere("glass_smoked", 0.16, center=(0.0, yt + 0.12, 0.0), n_seg=14, n_rings=8)
    tube(m, "glass_smoked", (0.08, yt + 0.24, 0.0), (0.42, yt + 0.12, 0.05), 0.035, 0.012, n=8)
    m.add_box("tarred", (0.012, 0.18, 0.01), (0.07, yt + 0.12, 0.15), rot=rot_z(0.5))
    rng = np.random.default_rng(62)
    for k in range(16):
        a, d = rng.uniform(0, TAU), rng.uniform(0.45, 0.85)
        x, z = d * math.cos(a), d * math.sin(a) * 0.85
        m.add_crystal_prism("cullet" if k % 3 else "cullet_amber", (x, r.y(x, z) - 0.01, z), (rng.normal(), 0.6, rng.normal()), 0.025, 0.09, n_sides=4)
    jar(m, "terracotta_sooty", 0.55, r.y(0.55, 0.35) - 0.02, 0.35, 0.14, 0.38)
    r.col(0.8, 1.0, 0.8, 0.0, 0.0); r.col(0.15, 2.0, 0.15, 0.0, 0.0)
    out.append(r.finish())

    r = Root("BdtGe_FirePotBreastwork", M); m = r.m
    r.pad("g_cinder", 2.0, 1.1, 0.07, seed=63)
    for k in range(5):
        x = -1.3 + 0.65 * k
        m.add_box("basalt", (0.66, 0.34, 0.5), (x, r.y(x, 0.25) + 0.15, 0.25), rot=rot_y(0.06 * (k - 2)))
        m.add_box("basalt", (0.6, 0.3, 0.44), (x + 0.3, r.y(x, 0.25) + 0.46, 0.25), rot=rot_y(-0.05 * k))
    rng = np.random.default_rng(64)
    for k in range(14):
        x = -1.3 + 2.6 * k / 13
        m.add_crystal_prism("cullet" if k % 2 else "glass_smoked", (x, r.y(x, 0.25) + 0.6, 0.25 + rng.normal(0, 0.05)), (rng.normal(0, 0.3), 1.0, rng.normal(0, 0.3)), 0.03, 0.14, n_sides=4)
    for sx in (-0.9, 0.7):
        post(m, "tarred", sx, -0.45, 0.5, 0.04, y0=r.y(sx, -0.45) - 0.03)
    m.add_box("tarred", (1.8, 0.04, 0.3), (-0.1, r.y(0, -0.45) + 0.48, -0.45))
    for k in range(5):
        x = -0.85 + 0.38 * k
        yb = r.y(0, -0.45) + 0.5
        m.add_sphere("terracotta_sooty", 0.12, center=(x, yb + 0.115, -0.45), n_seg=12, n_rings=7)
        m.add_cylinder("terracotta_sooty", 0.04, 0.05, 0.06, n_seg=8, center=(x, yb + 0.25, -0.45))
        m.add_box("oilskin", (0.05, 0.1, 0.02), (x, yb + 0.31, -0.45), rot=rot_z(0.3))
    for k, (x, z) in enumerate(((1.25, -0.35), (1.55, 0.0))):
        sack(m, "burlap_sulfur", x, r.y(x, z), z, 0.25, yaw=k)
    for k in range(4):
        rock(m, "sulfur", 1.2 + 0.15 * k, -0.75 + 0.05 * k, 0.06, 0.03, 0.05, r.y(1.2, -0.7) - 0.01, seed=65 + k)
    r.col(3.1, 0.65, 0.55, 0.0, 0.25)
    out.append(r.finish())

    r = Root("BdtGe_BurntKeroseneTrain", M); m = r.m
    r.pad("g_burn", 1.9, 1.25, 0.06, seed=66)
    cart(m, "charred", -0.25, r.y(0, 0) - 0.23, 0.0, yaw=0.3, roll=-0.34, wheels=(True, False), shafts=True, sides=(True, False, False))
    wheel_flat(m, "charred", 1.25, r.y(1.25, -0.6), -0.6, 0.46, broken=3)
    for k, (x, z, yaw) in enumerate(((0.9, 0.45, 0.2), (1.3, 0.15, 1.1))):
        jar(m, "terracotta_sooty", x, r.y(x, z) + 0.17, z, 0.17, 0.52, rot=rot_y(yaw) @ rot_z(PI / 2))
    for k in range(6):
        shard(m, "terracotta_sooty", 0.4 + 0.2 * k, r.y(0.5, 0.75), 0.75 - 0.08 * (k % 3), 0.18, k, k * 0.9)
    for k in range(3):
        m.add_box("oilskin", (0.4, 0.01, 0.3), (-1.3 + 0.2 * k, r.y(-1.2, 0.6) + 0.01 + 0.005 * k, 0.6 - 0.2 * k), rot=rot_y(k))
    m.add_lathe("sulfur", [(0.0, 0.0), (0.4, 0.0), (0.0, 0.09)], n_seg=12, offset=(-1.1, r.y(-1.1, -0.6) - 0.02, -0.6))
    r.col(2.2, 1.0, 1.4, -0.25, 0.0)
    out.append(r.finish())

    r = Root("BdtGe_CrackedRetortDaubStele", M); m = r.m
    r.pad("g_cinder", 0.95, 0.8, 0.22, seed=67)
    y0 = r.y(0, 0) - 0.05
    m.add_box("basalt", (0.82, 1.5, 0.34), (0.0, y0 + 0.75, -0.08))
    m.add_quad_panel("dec_ge_daub", 0.74, 1.0, (0.0, y0 + 0.92, 0.093))
    m.add_box("basalt", (0.95, 0.18, 0.46), (0.0, y0 + 0.09, -0.06))
    m.add_sphere("glass_smoked", 0.13, center=(0.42, r.y(0.42, 0.4) + 0.06, 0.4), n_seg=12, n_rings=6, scale_xyz=(1.0, 0.55, 1.0))
    for k in range(4):
        m.add_crystal_prism("glass_smoked", (0.25 + 0.08 * k, r.y(0.3, 0.5) - 0.01, 0.55 - 0.05 * k), (0.4 * k - 0.6, 0.4, 1.0), 0.03, 0.1, n_sides=3)
    r.col(0.9, 1.55, 0.45, 0.0, -0.08)
    out.append(r.finish())
    return out


# ---------- BF-07 Tin-Skulls (ts): dune floor, Ancient hull plate, machine-wax, hide, rust ----------
def kit_ts(M) -> List[SceneNodeSpec]:
    out = []
    r = Root("BdtTs_DeclarationPost", M); m = r.m
    r.pad("g_sand", 1.5, 1.0, 0.22, seed=71)
    y0 = r.y(0, 0) - 0.06
    m.add_box("salvage", (0.16, 2.2, 0.16), (-0.6, y0 + 1.1, 0.0))
    m.add_box("hullplate", (0.9, 0.56, 0.04), (-0.6, y0 + 1.72, 0.1))
    m.add_quad_panel("dec_ts_serial", 0.84, 0.5, (-0.6, y0 + 1.72, 0.122))
    for sx in (0.25, 1.15):
        m.add_box("rail_iron", (0.1, 1.7, 0.1), (sx, y0 + 0.85, -0.1))
    m.add_box("rail_iron", (1.06, 0.1, 0.12), (0.7, y0 + 1.66, -0.1))
    tube(m, "rust", (0.7, y0 + 1.6, -0.1), (0.7, y0 + 1.42, -0.1), 0.012)
    tube(m, "rail_iron", (0.32, y0 + 1.42, -0.1), (1.08, y0 + 1.40, -0.1), 0.025)
    for sx, drop in ((0.38, 0.42), (1.02, 0.36)):
        tube(m, "rope", (sx, y0 + 1.40, -0.1), (sx, y0 + 1.40 - drop, -0.1), 0.006)
        m.add_lathe("hullplate", [(0.0, 0.0), (0.17, 0.0), (0.2, 0.05), (0.0, 0.03)], n_seg=12, offset=(sx, y0 + 1.40 - drop - 0.03, -0.1))
    m.add_lathe("wax", [(0.0, 0.0), (0.12, 0.0), (0.13, 0.16), (0.11, 0.16), (0.0, 0.14)], n_seg=12, offset=(-0.2, r.y(-0.2, 0.45) - 0.02, 0.45))
    r.col(0.3, 2.2, 0.3, -0.6, 0.0); r.col(1.1, 1.75, 0.25, 0.7, -0.1)
    out.append(r.finish())

    r = Root("BdtTs_SandBedAmbushPit", M); m = r.m
    r.pad("g_sand", 2.6, 1.6, 0.08, seed=72)
    y = r.y(0, 0)
    m.add_box("hide", (3.4, 0.03, 1.8), (0.0, y + 0.006, 0.0))
    for k, (x, z, a) in enumerate(((-1.55, 0.75, 0.1), (1.5, -0.7, -0.2), (1.62, 0.6, 0.3), (-1.4, -0.8, 0.0))):
        m.add_box("salvage", (0.5, 0.02, 0.3), (x, r.y(x, z) + 0.02, z), rot=rot_y(a) @ rot_z(0.06))
    rng = np.random.default_rng(73)
    for k in range(7):
        x, z = rng.uniform(-1.3, 1.3), rng.uniform(-0.6, 0.6)
        m.add_sphere("g_sand", 0.5, center=(x, y - 0.01, z), n_seg=10, n_rings=4, scale_xyz=(rng.uniform(0.6, 1.2), 0.08, rng.uniform(0.4, 0.8)))
    post(m, "rail_iron", 2.05, 0.95, 0.55, 0.03, y0=r.y(2.05, 0.95) - 0.08)
    tube(m, "rope", (2.05, r.y(0, 0) + 0.4, 0.95), (1.7, r.y(0, 0) + 0.02, 0.88), 0.008)
    tube(m, "rope", (1.7, r.y(0, 0) + 0.02, 0.88), (1.6, r.y(0, 0), 0.6), 0.008)
    r.col(3.4, 0.1, 1.8, 0.0, 0.0)
    out.append(r.finish())

    r = Root("BdtTs_StrippedCartLeavings", M); m = r.m
    r.pad("g_sand", 1.9, 1.25, 0.06, seed=74)
    cart(m, "plank", -0.3, r.y(0, 0) - 0.43, 0.0, yaw=-0.25, roll=0.0, pitch=0.15, wheels=(False, False), shafts=True, sides=(True, False, True))
    for k, (x, z, yaw) in enumerate(((0.95, 0.5, 0.3), (1.25, 0.05, 1.5), (0.8, -0.55, 2.4))):
        sack(m, "hide_sewn", x, r.y(x, z) - 0.02, z, 0.26, sy=0.5, yaw=yaw)
    for k in range(4):
        m.add_box("hullplate", (0.42, 0.018, 0.3), (-1.0 + 0.45 * k, r.y(-1, 0.8) + 0.02, 0.8 - 0.1 * k), rot=rot_y(0.7 * k) @ rot_x(0.1))
    g = SubBuilder(m, rot_z(PI / 2 - 0.2), (1.4, r.y(1.4, 0.8) + 0.13, 0.8))
    g.add_lathe("wax", [(0.0, 0.0), (0.12, 0.0), (0.13, 0.16), (0.11, 0.16), (0.0, 0.14)], n_seg=12)
    m.add_cylinder("wax", 0.22, 0.24, 0.012, n_seg=14, center=(1.5, r.y(1.5, 0.95) + 0.005, 0.98))
    r.col(2.3, 0.95, 1.4, -0.3, 0.0)
    out.append(r.finish())

    r = Root("BdtTs_TinSkullTotem", M); m = r.m
    r.pad("g_sand", 0.95, 0.85, 0.22, seed=75)
    y0 = r.y(0, 0) - 0.08
    post(m, "rail_iron", 0.0, 0.0, 2.5, 0.06, y0=y0, taper=0.9)
    for k in range(5):
        a = 0.9 * k
        m.add_box("hullplate" if k % 2 else "salvage", (0.42, 0.3, 0.025), (0.0, y0 + 0.65 + 0.3 * k, 0.0), rot=rot_y(a) @ rot_z(0.2 * (k % 3 - 1)))
    m.add_quad_panel("dec_ts_serial", 0.4, 0.3, (0.0, y0 + 0.65 + 0.3 * 2, 0.0135), rot=rot_y(1.8))
    yh = y0 + 2.5
    m.add_sphere("hullplate", 0.19, center=(0.0, yh + 0.1, 0.0), n_seg=14, n_rings=8, scale_xyz=(1.0, 1.15, 1.05))
    m.add_box("iron_black", (0.24, 0.035, 0.02), (0.0, yh + 0.12, 0.19))
    m.add_box("salvage", (0.3, 0.05, 0.28), (0.0, yh - 0.04, 0.0))
    for sx in (-0.14, 0.14):
        m.add_sphere("rust", 0.025, center=(sx, yh + 0.2, 0.15), n_seg=6, n_rings=4)
    for k, sx in enumerate((-0.25, 0.25)):
        tube(m, "rope", (sx * 0.4, y0 + 1.9, 0.0), (sx, y0 + 1.6, 0.05), 0.006)
        m.add_cylinder("salvage", 0.04, 0.04, 0.16, n_seg=8, center=(sx, y0 + 1.5, 0.05))
    r.col(0.25, 2.8, 0.25, 0.0, 0.0)
    out.append(r.finish())
    return out


# ---------- BF-08 Fellgang bands (fg): high fells, dry-stone, fir, plate salvage, hide ----------
def kit_fg(M) -> List[SceneNodeSpec]:
    out = []
    r = Root("BdtFg_FirTokenPost", M); m = r.m
    r.pad("g_fell", 1.1, 0.95, 0.22, seed=81)
    y0 = r.y(0, 0) - 0.1
    post(m, "fir_bark", 0.0, 0.0, 2.4, 0.1, y0=y0)
    tube(m, "fir_bark", (-0.7, y0 + 1.95, 0.0), (0.7, y0 + 1.95, 0.0), 0.05)
    for sx, kind in ((-0.55, "feather"), (-0.15, "ring"), (0.3, "horn"), (0.6, "feather")):
        top = (sx, y0 + 1.93, 0.0)
        bot = (sx, y0 + 1.6, 0.0)
        tube(m, "rope", top, bot, 0.006)
        if kind == "feather":
            m.add_box("feather_ochre", (0.06, 0.34, 0.008), (sx, y0 + 1.42, 0.0), rot=rot_z(0.1))
            tube(m, "bone", (sx, y0 + 1.6, 0.0), (sx + 0.03, y0 + 1.24, 0.0), 0.005)
        elif kind == "ring":
            m.add_torus("ivory", 0.06, 0.015, n_maj=14, n_min=6, axis="z", offset=(sx, y0 + 1.54, 0.0))
        else:
            m.add_polyline_taper("horn", [(sx, y0 + 1.6, 0.0), (sx + 0.03, y0 + 1.48, 0.0), (sx + 0.08, y0 + 1.4, 0.0)], 0.03, 0.006, n_seg=8)
    m.add_box("granite_grey", (0.7, 0.36, 0.5), (0.45, y0 + 0.18, 0.45), rot=rot_y(0.2))
    m.add_box("salvage", (0.32, 0.22, 0.24), (0.45, y0 + 0.47, 0.45), rot=rot_y(0.2))
    m.add_box("iron_black", (0.16, 0.012, 0.03), (0.45, y0 + 0.585, 0.45), rot=rot_y(0.2))
    r.col(0.3, 2.4, 0.3, 0.0, 0.0); r.col(0.75, 0.6, 0.6, 0.45, 0.45)
    out.append(r.finish())

    r = Root("BdtFg_RockfallTripCrib", M); m = r.m
    r.pad("g_fell", 2.1, 1.25, 0.07, seed=82)
    for sx in (-1.2, 0.0, 1.2):
        post(m, "fir_bark", sx, -0.05, 1.05, 0.06, y0=r.y(sx, 0) - 0.05)
    for k in range(3):
        tube(m, "fir_bark", (-1.5, r.y(0, 0) + 0.25 + 0.3 * k, 0.03), (1.5, r.y(0, 0) + 0.25 + 0.3 * k, 0.03), 0.055)
    for k, (x, z, s) in enumerate(((-0.9, -0.45, 0.42), (0.1, -0.5, 0.48), (1.0, -0.45, 0.4), (-0.4, -0.7, 0.36), (0.55, -0.8, 0.38), (-0.2, -0.45, 0.3))):
        rock(m, "granite_grey", x, z, s, s * 0.7, s * 0.8, r.y(x, z) - 0.03 + (0.25 if k > 2 else 0.0), seed=83 + k)
    tube(m, "rope", (0.0, r.y(0, 0) + 0.85, 0.05), (0.6, r.y(0, 0) + 0.2, 0.7), 0.008)
    tube(m, "rope", (0.6, r.y(0, 0) + 0.2, 0.7), (1.6, r.y(0, 0) + 0.05, 0.8), 0.008)
    post(m, "fir_bark", 1.62, 0.8, 0.35, 0.035, y0=r.y(1.6, 0.8) - 0.05)
    r.col(3.0, 1.2, 1.2, 0.0, -0.35)
    out.append(r.finish())

    r = Root("BdtFg_OverturnedIceSledge", M); m = r.m
    r.pad("g_rime", 1.9, 1.2, 0.06, seed=84)
    g = SubBuilder(m, rot_y(0.35) @ rot_x(PI - 0.08), (0.0, r.y(0, 0) + 0.42, -0.1))
    for sz in (-0.4, 0.4):
        g.add_polyline_taper("fir_bark", [(-1.1, 0.0, sz), (0.7, 0.0, sz), (1.0, 0.06, sz), (1.15, 0.24, sz)], 0.035, 0.03, n_seg=6)
        for sx in (-0.8, -0.2, 0.4):
            g.add_tube_between("fir_bark", (sx, 0.0, sz), (sx, 0.3, sz), 0.025, n_seg=5)
    for k in range(6):
        g.add_box("timber", (0.16, 0.03, 0.92), (-0.95 + 0.3 * k, 0.32, 0.0))
    for k, (x, z, yaw) in enumerate(((0.9, 0.55, 0.4), (1.3, 0.1, 1.2), (-1.1, 0.6, 2.0))):
        sack(m, "hide_sewn", x, r.y(x, z) - 0.02, z, 0.27, sy=0.55, yaw=yaw, tie="rope")
    tube(m, "timber", (-1.2, r.y(-1, -0.6) + 0.06, -0.75), (-0.2, r.y(-1, -0.6) + 0.05, -0.95), 0.04)
    for sx in (-0.9, -0.45):
        m.add_torus("hide", 0.12, 0.025, n_maj=10, n_min=5, axis="x", offset=(sx, r.y(-0.7, -0.8) + 0.07, -0.82))
    r.col(2.2, 0.5, 1.1, 0.0, -0.1)
    out.append(r.finish())

    r = Root("BdtFg_FeatherTallyCairn", M); m = r.m
    r.pad("g_fell", 1.0, 0.85, 0.22, seed=85)
    cairn(m, "drystone", -0.15, -0.15, 0.55, 1.1, y0=r.y(0, 0) - 0.05, seed=86)
    y0 = r.y(0.25, 0.25) - 0.04
    g = SubBuilder(m, rot_y(-0.25) @ rot_x(-0.12), (0.25, y0 + 0.35, 0.28))
    g.add_box("granite_grey", (0.62, 0.7, 0.16), (0.0, 0.0, 0.0))
    g.add_quad_panel("dec_fg_tally", 0.56, 0.62, (0.0, 0.01, 0.083))
    yt = r.y(0, 0) + 1.0
    m.add_box("feather_ochre", (0.07, 0.5, 0.008), (-0.12, yt + 0.25, -0.12), rot=rot_z(-0.2))
    tube(m, "bone", (-0.17, yt - 0.02, -0.12), (-0.07, yt + 0.5, -0.12), 0.006)
    m.add_polyline_taper("horn", [(0.1, yt - 0.15, -0.0), (0.18, yt - 0.05, 0.05), (0.26, yt + 0.02, 0.12)], 0.035, 0.008, n_seg=8)
    r.col(1.0, 1.1, 0.9, -0.1, -0.1)
    out.append(r.finish())
    return out


# ---------- BF-11 Black Ninth (xb): Dry Hollow cold steppe, black basalt, black yak-hair, juniper, iron ----------
def kit_xb(M) -> List[SceneNodeSpec]:
    out = []
    r = Root("BdtXb_SixthTallyPost", M); m = r.m
    r.pad("g_steppe", 1.1, 0.95, 0.22, seed=111)
    y0 = r.y(0, 0) - 0.06
    m.add_box("basalt_black", (0.8, 0.36, 0.62), (0.0, y0 + 0.18, 0.0))
    post(m, "wood_black", 0.0, -0.1, 2.0, 0.07, y0=y0 + 0.3)
    tube(m, "wood_black", (-0.62, y0 + 2.0, -0.1), (0.62, y0 + 2.0, -0.1), 0.04)
    for k in range(9):
        x = -0.56 + 0.14 * k
        tube(m, "rope", (x, y0 + 1.98, -0.1), (x, y0 + 1.86, -0.1), 0.004)
        m.add_cylinder("juniper", 0.014, 0.014, 0.42, n_seg=6, center=(x, y0 + 1.64, -0.1))
        for nk in range(k % 3 + 1):
            m.add_box("endgrain", (0.03, 0.012, 0.012), (x, y0 + 1.5 + 0.06 * nk, -0.087))
    m.add_box("iron", (0.4, 0.02, 0.3), (0.12, y0 + 0.37, 0.12))
    tube(m, "wood_black", (0.05, y0 + 1.4, -0.1), (0.55, y0 + 1.4, 0.2), 0.03)
    for k in range(3):
        a = TAU * k / 3
        tube(m, "iron", (0.55, y0 + 1.38, 0.2), (0.55 + 0.14 * math.cos(a), y0 + 1.0, 0.2 + 0.14 * math.sin(a)), 0.004)
    m.add_lathe("iron", [(0.0, 0.0), (0.16, 0.0), (0.18, 0.05), (0.0, 0.03)], n_seg=12, offset=(0.55, y0 + 0.97, 0.2))
    for k in range(3):
        m.add_box("yak_black", (0.05, 0.5 - 0.08 * k, 0.012), (-0.08 + 0.08 * k, y0 + 1.1, -0.02), rot=rot_z(0.06 * (k - 1)))
    r.col(0.85, 0.4, 0.65, 0.0, 0.0); r.col(0.25, 2.3, 0.25, 0.0, -0.1)
    out.append(r.finish())

    r = Root("BdtXb_CaltropRopeDrop", M); m = r.m
    r.pad("g_steppe", 2.1, 1.2, 0.07, seed=112)
    rock(m, "basalt_black", -0.9, -0.55, 1.0, 0.82, 0.72, r.y(-0.9, -0.55) - 0.05, seed=113)
    rock(m, "basalt_black", 0.25, -0.8, 0.6, 0.42, 0.5, r.y(0.25, -0.8) - 0.04, seed=114)
    post(m, "juniper", -1.55, -0.2, 0.6, 0.04, y0=r.y(-1.55, -0.2) - 0.05)
    ytop = r.y(-0.9, -0.55) + 1.5
    tube(m, "rope", (-1.55, r.y(0, 0) + 0.5, -0.2), (-0.95, ytop, -0.55), 0.012)
    tube(m, "rope", (-0.75, ytop - 0.05, -0.45), (-0.45, r.y(-0.45, 0.0) + 0.12, -0.05), 0.012)
    coil(m, "rope", -0.4, r.y(-0.4, 0.15), 0.15, 0.2, turns=3, th=0.018)
    rng = np.random.default_rng(115)
    for k in range(15):
        x, z = rng.uniform(-0.2, 1.8), rng.uniform(-0.2, 0.9)
        caltrop(m, "iron_black", x, r.y(x, z), z, s=0.055, seed=116 + k)
    m.add_lathe("terracotta_sooty", [(0.0, 0.0), (0.12, 0.0), (0.16, 0.12), (0.12, 0.22), (0.0, 0.2)], n_seg=12, offset=(0.7, r.y(0.7, -0.5) - 0.02, -0.5))
    for k in range(4):
        m.add_sphere("dung", 0.05, center=(0.6 + 0.06 * k, r.y(0.6, -0.4) + 0.02, -0.3 + 0.04 * (k % 2)), n_seg=8, n_rings=4, scale_xyz=(1.0, 0.5, 1.0))
    r.col(1.7, 2.0, 1.2, -0.9, -0.55); r.col(1.1, 1.1, 0.9, 0.1, -0.75)
    out.append(r.finish())

    r = Root("BdtXb_YakTrainLeavings", M); m = r.m
    r.pad("g_steppe", 1.8, 1.2, 0.06, seed=117)
    for k, (x, z, yaw, roll) in enumerate(((-0.6, -0.2, 0.4, 0.6), (0.55, 0.35, -0.9, 0.0))):
        g = SubBuilder(m, rot_y(yaw) @ rot_x(roll), (x, r.y(x, z) + 0.05 + 0.15 * (roll > 0), z))
        for sx in (-0.3, 0.3):
            g.add_tube_between("juniper", (sx, 0.0, -0.32), (sx, 0.38, 0.0), 0.028, n_seg=6)
            g.add_tube_between("juniper", (sx, 0.0, 0.32), (sx, 0.38, 0.0), 0.028, n_seg=6)
        g.add_tube_between("juniper", (-0.4, 0.36, 0.0), (0.4, 0.36, 0.0), 0.03, n_seg=6)
        g.add_box("felt_smoked", (0.7, 0.03, 0.75), (0.0, -0.01, 0.0))
    rng = np.random.default_rng(118)
    for k in range(9):
        x, z = 0.3 + rng.uniform(-0.6, 1.0), -0.45 + rng.uniform(-0.3, 0.3)
        m.add_box("tea_brick", (0.24, 0.05, 0.14) if k % 3 else (0.12, 0.05, 0.14), (x, r.y(x, z) + 0.025, z), rot=rot_y(rng.uniform(0, PI)) @ rot_z(rng.normal(0, 0.15)))
    m.add_box("salt_block", (0.3, 0.12, 0.2), (-1.1, r.y(-1.1, 0.5) + 0.06, 0.5), rot=rot_y(0.6))
    m.add_box("yak_black", (0.7, 0.01, 0.05), (-0.6, r.y(-0.6, 0.6) + 0.006, 0.65), rot=rot_y(0.3))
    r.col(1.0, 0.55, 0.95, -0.6, -0.2); r.col(0.9, 0.5, 0.9, 0.55, 0.35)
    out.append(r.finish())

    r = Root("BdtXb_InvertedBlackWheel", M); m = r.m
    r.pad("g_steppe", 1.05, 0.9, 0.22, seed=119)
    y0 = r.y(0, 0) - 0.06
    m.add_box("basalt_black", (0.6, 0.3, 0.5), (-0.55, y0 + 0.15, 0.0))
    post(m, "wood_black", -0.55, 0.0, 2.5, 0.07, y0=y0 + 0.25)
    tube(m, "wood_black", (-0.6, y0 + 2.6, 0.0), (0.55, y0 + 2.6, 0.0), 0.045)
    tube(m, "wood_black", (-0.55, y0 + 2.05, 0.0), (-0.1, y0 + 2.58, 0.0), 0.03)
    wc = (0.25, y0 + 1.55, 0.0)
    tube(m, "iron_black", (0.25, y0 + 2.58, 0.0), (0.25, y0 + 2.18, 0.0), 0.012)
    # the pedestal above, upside down: the wheel hangs from its own lotus foot
    m.add_lathe("iron_black", [(0.0, 0.0), (0.16, 0.0), (0.12, 0.05), (0.06, 0.12), (0.05, 0.18), (0.0, 0.18)], n_seg=12, rot=rot_x(PI), offset=(0.25, y0 + 2.2, 0.0))
    g = SubBuilder(m, rot_x(PI / 2), wc)
    g.add_torus("iron_black", 0.42, 0.028, n_maj=24, n_min=6)
    g.add_torus("iron_black", 0.1, 0.03, n_maj=12, n_min=6)
    for k in range(8):
        a = TAU * k / 8 + PI / 8
        g.add_tube_between("iron_black", (0.1 * math.cos(a), 0.0, 0.1 * math.sin(a)), (0.42 * math.cos(a), 0.0, 0.42 * math.sin(a)), 0.018, 0.012, n_seg=5)
    tube(m, "iron_black", (0.25, y0 + 2.02, 0.0), (0.25, y0 + 1.97, 0.0), 0.015)
    tube(m, "rope", (-0.5, y0 + 2.3, 0.0), (0.9, y0 + 1.2, 0.5), 0.005)
    for k in range(4):
        t = 0.18 + 0.2 * k
        px, py, pz = -0.5 + 1.4 * t, y0 + 2.3 - 1.1 * t, 0.5 * t
        m.add_box("yak_black", (0.16, 0.22, 0.008), (px, py - 0.12, pz), rot=rot_y(-0.35))
    r.col(0.65, 0.35, 0.55, -0.55, 0.0); r.col(0.2, 2.6, 0.2, -0.55, 0.0)
    out.append(r.finish())
    return out


# ---------- BF-12 Dust-Devils (ddv): granite tors, mesquite, buckskin, hide, horn ----------
def kit_ddv(M) -> List[SceneNodeSpec]:
    out = []
    r = Root("BdtDdv_HorsePicketRock", M); m = r.m
    r.pad("g_grus", 1.4, 1.0, 0.22, seed=121)
    rock(m, "granite", -0.6, -0.3, 0.7, 0.55, 0.55, r.y(-0.6, -0.3) - 0.06, seed=122)
    g = SubBuilder(m, rot_y(0.35) @ rot_x(-0.25), (-0.35, r.y(-0.35, 0.2) + 0.2, 0.22))
    g.add_box("granite", (0.5, 0.42, 0.12), (0.0, 0.0, 0.0))
    g.add_quad_panel("dec_ddv_hand", 0.38, 0.32, (0.0, 0.0, 0.063))
    post(m, "mesquite", 0.55, 0.0, 1.35, 0.06, y0=r.y(0.55, 0) - 0.08)
    m.add_torus("hide", 0.07, 0.015, n_maj=10, n_min=5, axis="z", offset=(0.55, r.y(0.55, 0) + 1.05, 0.06))
    tube(m, "hide", (0.55, r.y(0, 0) + 1.0, 0.06), (0.75, r.y(0, 0) + 0.4, 0.45), 0.012)
    tube(m, "hide", (0.75, r.y(0, 0) + 0.4, 0.45), (0.9, r.y(0.9, 0.55) + 0.02, 0.55), 0.012)
    coil(m, "hide", 0.95, r.y(0.95, 0.55), 0.55, 0.14, turns=2, th=0.014)
    for k in range(5):
        a = TAU * k / 5
        rock(m, "granite", 0.55 + 0.32 * math.cos(a), 0.32 * math.sin(a), 0.1, 0.07, 0.08, r.y(0.55, 0) - 0.03, seed=123 + k)
    m.add_lathe("granite", [(0.0, 0.0), (0.3, 0.0), (0.32, 0.12), (0.24, 0.12), (0.0, 0.06)], n_seg=10, smooth_radial=False, offset=(-0.2, r.y(-0.2, 0.6) - 0.06, 0.6))
    r.col(1.3, 1.1, 1.0, -0.6, -0.3); r.col(0.2, 1.3, 0.2, 0.55, 0.0)
    out.append(r.finish())

    r = Root("BdtDdv_TorBreastwork", M); m = r.m
    r.pad("g_grus", 2.4, 1.15, 0.07, seed=124)
    for sx, sd in ((-1.75, 125), (1.8, 128)):
        rock(m, "granite", sx, -0.1, 0.6, 0.55, 0.55, r.y(sx, 0) - 0.04, seed=sd)
        rock(m, "granite", sx + 0.1, -0.05, 0.45, 0.35, 0.42, r.y(sx, 0) + 0.98, seed=sd + 1)
        rock(m, "granite", sx - 0.15, 0.0, 0.28, 0.2, 0.26, r.y(sx, 0) + 1.6, seed=sd + 2)
    rng = np.random.default_rng(130)
    for tier in range(3):
        for k in range(7 - tier):
            x = -1.15 + (2.3 / (6 - tier)) * k + 0.1 * tier
            if tier == 2 and abs(x) < 0.3:
                continue
            m.add_box("granite", (0.36, 0.24, 0.34), (x, r.y(x, 0) + 0.11 + 0.23 * tier, 0.0 + rng.normal(0, 0.03)), rot=rot_y(rng.normal(0, 0.2)) @ rot_z(rng.normal(0, 0.06)))
    for k in range(3):
        m.add_sphere("brush", 0.3, center=(-0.12 + 0.14 * k, r.y(0, 0) + 0.72, 0.02), n_seg=8, n_rings=5, scale_xyz=(1.0, 0.55, 0.8))
    for k in range(4):
        tube(m, "mesquite", (1.0 + 0.12 * k, r.y(1, 0.55) + 0.03, 0.5), (1.15 + 0.12 * k, r.y(1, 0.55) + 0.9, 0.42), 0.025)
    tube(m, "mesquite", (0.95, r.y(1, 0.5) + 0.6, 0.47), (1.6, r.y(1, 0.5) + 0.62, 0.43), 0.02)
    r.col(2.5, 0.8, 0.45, 0.0, 0.0); r.col(1.2, 1.8, 1.1, -1.75, -0.1); r.col(1.2, 1.8, 1.1, 1.8, -0.1)
    out.append(r.finish())

    r = Root("BdtDdv_CutHorseLine", M); m = r.m
    r.pad("g_grus", 1.9, 1.2, 0.06, seed=131)
    for sx in (-1.4, 1.4):
        post(m, "mesquite", sx, -0.6, 0.9, 0.045, y0=r.y(sx, -0.6) - 0.05)
    tube(m, "rope", (-1.4, r.y(0, 0) + 0.8, -0.6), (-0.2, r.y(0, 0) + 0.45, -0.55), 0.01)
    tube(m, "rope", (-0.2, r.y(0, 0) + 0.45, -0.55), (-0.1, r.y(0, 0) + 0.02, -0.4), 0.01)
    tube(m, "rope", (1.4, r.y(0, 0) + 0.8, -0.6), (0.6, r.y(0, 0) + 0.3, -0.62), 0.01)
    tube(m, "rope", (0.6, r.y(0, 0) + 0.3, -0.62), (0.45, r.y(0, 0) + 0.02, -0.5), 0.01)
    g = SubBuilder(m, rot_y(0.6) @ rot_x(0.25), (0.3, r.y(0.3, 0.3) + 0.02, 0.3))
    g.add_lathe("leather", [(0.24, -0.26), (0.24, 0.26)], n_seg=10, axis="z", theta0=0.0, theta1=PI)
    for sz, hh in ((-0.24, 0.2), (0.24, 0.12)):
        g.add_lathe("leather", [(0.0, sz), (0.24 + hh * 0.3, sz), (0.24 + hh * 0.3, sz + 0.04), (0.0, sz + 0.04)], n_seg=10, axis="z", theta0=0.0, theta1=PI)
    g.add_cylinder("mesquite", 0.03, 0.025, 0.14, n_seg=8, center=(0.0, 0.3, 0.24))
    g.add_box("hide", (0.6, 0.01, 0.4), (0.0, -0.02, 0.0))
    for k, (x, z, yaw) in enumerate(((-0.8, 0.35, 0.4), (-0.4, 0.65, 1.6))):
        sack(m, "burlap", x, r.y(x, z) - 0.02, z, 0.27, sy=0.5, yaw=yaw)
    m.add_lathe("grain", [(0.0, 0.0), (0.42, 0.0), (0.0, 0.08)], n_seg=12, offset=(-0.95, r.y(-0.95, 0.75) - 0.02, 0.75))
    m.add_box("hide", (0.6, 0.012, 0.5), (1.0, r.y(1, 0.4) + 0.008, 0.4), rot=rot_y(0.5))
    r.col(0.8, 0.5, 0.8, 0.3, 0.3); r.col(0.15, 0.9, 0.15, -1.4, -0.6); r.col(0.15, 0.9, 0.15, 1.4, -0.6)
    out.append(r.finish())

    r = Root("BdtDdv_HornsAndHandRock", M); m = r.m
    r.pad("g_grus", 1.45, 1.0, 0.22, seed=132)
    rock(m, "granite", -0.75, -0.35, 0.6, 0.7, 0.55, r.y(-0.75, -0.35) - 0.06, seed=133)
    rock(m, "granite", 0.85, -0.3, 0.55, 0.55, 0.5, r.y(0.85, -0.3) - 0.06, seed=134)
    y0 = r.y(0, 0) - 0.06
    g = SubBuilder(m, rot_x(-0.08), (0.05, y0 + 0.85, -0.25))
    g.add_box("granite", (1.3, 1.7, 0.42), (0.0, 0.0, 0.0))
    g.add_quad_panel("dec_ddv_hand", 1.05, 1.3, (0.0, 0.05, 0.213))
    rock(m, "granite", 0.1, -0.3, 0.55, 0.22, 0.4, y0 + 1.66, seed=135)
    r.col(2.6, 1.9, 1.0, 0.05, -0.3)
    out.append(r.finish())
    return out


# ---------- BF-13 Goldclaws (lf): Rift-floor jungle ravine. Bronze, bone, stone and hide only ----------
def kit_lf(M) -> List[SceneNodeSpec]:
    out = []
    r = Root("BdtLf_LacquerHideCache", M); m = r.m
    r.pad("g_jungle", 1.25, 1.0, 0.22, seed=131)
    y0 = r.y(0, 0) - 0.05
    for k in range(9):
        a = TAU * k / 9
        m.add_box("basalt_green", (0.34, 0.22, 0.2), (0.62 * math.cos(a), y0 + 0.11, 0.45 * math.sin(a)), rot=rot_y(-a + PI / 2))
    m.add_cylinder("basalt_green", 0.6, 0.6, 0.04, n_seg=9, smooth=False, center=(0.0, y0 + 0.02, 0.0))
    m.add_box("hide_black", (1.25, 0.035, 0.9), (0.0, y0 + 0.235, 0.0), rot=rot_y(0.1))
    for sx in (-0.5, 0.5):
        tube(m, "hide", (sx, y0 + 0.26, -0.45), (sx, y0 + 0.26, 0.45), 0.01)
    y1 = r.y(0.85, -0.3) - 0.1
    m.add_polyline_taper("bone", [(0.85, y1, -0.3), (0.86, y1 + 0.8, -0.3), (0.88, y1 + 1.45, -0.3)], 0.04, 0.02, n_seg=8)
    # A squared spiral of bronze rod (the glyph spiral), pinned flat on the stake's face
    sq = [(0, 0), (1, 0), (1, 1), (-1, 1), (-1, -2), (2, -2), (2, 2), (-2, 2)]
    pts = [(0.88 + 0.028 * a, y1 + 1.2 + 0.028 * b, -0.3 + 0.045) for a, b in sq]
    m.add_polyline_tube("bronze", pts, 0.007, n_seg=4)
    tube(m, "bronze", (0.88, y1 + 1.2, -0.3), (0.88, y1 + 1.2, -0.3 + 0.045), 0.008, n=4)
    r.col(1.4, 0.3, 1.0, 0.0, 0.0); r.col(0.15, 1.5, 0.15, 0.85, -0.3)
    out.append(r.finish())

    r = Root("BdtLf_BoneRibBlind", M); m = r.m
    r.pad("g_jungle", 1.9, 1.15, 0.07, seed=136)
    y = r.y(0, 0) - 0.02
    m.add_lathe("hide_sewn", [(0.72, -1.15), (0.72, 1.15)], n_seg=12, axis="x", theta0=-PI / 2, theta1=PI / 2, offset=(0.0, y, -0.1))
    for k in range(7):
        x = -1.08 + 2.16 * k / 6
        pts = [(x, y + 0.74 * math.cos(a), -0.1 + 0.74 * math.sin(a)) for a in np.linspace(-PI / 2, PI / 2, 7)]
        m.add_polyline_tube("bone", pts, 0.022, n_seg=5)
    m.add_box("hide", (0.6, 0.6, 0.012), (1.25, y + 0.3, 0.5), rot=rot_y(0.9) @ rot_z(0.25))
    for sx in (1.0, 1.3):
        tube(m, "hide", (sx, y + 0.02, 0.85), (sx - 0.05, y + 0.25, 0.55), 0.008)
    for k in range(3):
        rock(m, "basalt_green", -1.45 + 0.2 * k, 0.6 - 0.15 * k, 0.13, 0.08, 0.11, r.y(-1.4, 0.5) - 0.02, seed=137 + k)
    r.col(2.3, 0.8, 1.5, 0.0, -0.1)
    out.append(r.finish())

    r = Root("BdtLf_WeighedTrainRemains", M); m = r.m
    r.pad("g_jungle", 1.85, 1.2, 0.06, seed=138)
    for k, (x, z, yaw) in enumerate(((-0.8, -0.35, 0.3), (-0.3, -0.55, 1.2), (0.25, 0.3, 2.0))):
        sack(m, "hide", x, r.y(x, z) - 0.03, z, 0.32, sy=0.4, yaw=yaw)
    g = SubBuilder(m, rot_y(-0.5) @ rot_z(1.2), (0.9, r.y(0.9, -0.3) + 0.05, -0.3))
    for sz in (-0.22, 0.22):
        g.add_tube_between("bone", (0.0, -0.5, sz), (0.0, 0.5, sz), 0.022, n_seg=6)
    for sy in (-0.3, 0.1, 0.4):
        g.add_tube_between("bone", (0.0, sy, -0.25), (0.0, sy, 0.25), 0.016, n_seg=5)
    m.add_box("bronze", (0.5, 0.04, 0.34), (-0.5, r.y(-0.5, 0.5) + 0.02, 0.5), rot=rot_y(0.4))
    for k in range(7):
        x = -1.3 + 0.42 * k
        rock(m, "basalt_green", x, 0.95, 0.08, 0.06, 0.07, r.y(x, 0.9) - 0.03, seed=139 + k)
    r.col(1.4, 0.3, 0.8, -0.5, -0.4)
    out.append(r.finish())

    r = Root("BdtLf_FaceDownOracleBone", M); m = r.m
    r.pad("g_jungle", 0.95, 0.75, 0.22, seed=146)
    y0 = r.y(0, 0) - 0.05
    m.add_box("basalt_green", (0.95, 0.28, 0.62), (0.0, y0 + 0.14, 0.0))
    m.add_sphere("bone", 0.5, center=(-0.18, y0 + 0.29, 0.0), n_seg=12, n_rings=5, scale_xyz=(0.34, 0.035, 0.24), rot=rot_y(0.4))
    m.add_box("bone", (0.3, 0.03, 0.2), (0.24, y0 + 0.295, 0.02), rot=rot_y(-0.2))
    m.add_quad_panel("dec_lf_bone", 0.26, 0.17, (0.24, y0 + 0.3115, 0.02), rot=rot_y(-0.2) @ rot_x(-PI / 2))
    for k in range(7):
        m.add_sphere("basalt_green", 0.03, center=(-0.38 + 0.12 * k, y0 + 0.29, 0.25), n_seg=6, n_rings=4, scale_xyz=(1.0, 0.6, 1.0))
    r.col(1.0, 0.35, 0.65, 0.0, 0.0)
    out.append(r.finish())
    return out


# ---------- BF-14 Ifrilen (ifr): abyss salt pans, crimson abyss-lac, salvage stilts, pale sand ----------
def kit_ifr(M) -> List[SceneNodeSpec]:
    out = []
    r = Root("BdtIfr_FrillTollPost", M); m = r.m
    r.pad("g_salt", 1.2, 0.95, 0.22, seed=141)
    y0 = r.y(0, 0) - 0.08
    post(m, "timber", -0.45, 0.0, 2.4, 0.07, y0=y0, taper=0.9)
    m.add_sphere("gilt", 0.1, center=(-0.45, y0 + 2.48, 0.0), n_seg=12, n_rings=7)
    for k in range(5):
        tube(m, "red_rag", (-0.45, y0 + 2.2 - 0.07 * k, 0.07), (-0.38 + 0.03 * k, y0 + 1.85 - 0.08 * k, 0.12), 0.018, 0.012, n=5)
        m.add_sphere("red_rag", 0.03, center=(-0.45, y0 + 2.2 - 0.07 * k, 0.07), n_seg=6, n_rings=4)
    for sx in (0.15, 1.05):
        post(m, "plank", sx, 0.0, 1.5, 0.045, y0=y0)
    m.add_box("plank", (1.1, 0.7, 0.04), (0.6, y0 + 1.15, 0.0))
    for row in range(4):
        for col in range(6):
            if row == 3 and col > 3:
                continue
            scale_plate(m, "lacquer_crimson", 0.18 + 0.165 * col, y0 + 1.4 - 0.16 * row, 0.03, 0.11, 0.13)
            m.add_box("rope", (0.008, 0.03, 0.008), (0.18 + 0.165 * col, y0 + 1.47 - 0.16 * row, 0.03))
    r.col(0.2, 2.5, 0.2, -0.45, 0.0); r.col(1.2, 1.5, 0.2, 0.6, 0.0)
    out.append(r.finish())

    r = Root("BdtIfr_SunSailLieUp", M); m = r.m
    r.pad("g_salt", 2.0, 1.2, 0.07, seed=142)
    corners = [(-1.1, -0.65, 1.7), (1.1, -0.65, 1.7), (-1.1, 0.6, 1.25), (1.1, 0.6, 1.25)]
    for x, z, hh in corners:
        post(m, "salvage", x, z, hh, 0.035, y0=r.y(x, z) - 0.05, taper=1.0)
    P = np.array([(-1.15, corners[0][2] + r.y(0, 0) - 0.06, -0.7), (1.15, corners[1][2] + r.y(0, 0) - 0.06, -0.7), (1.15, corners[3][2] + r.y(0, 0) - 0.06, 0.65), (-1.15, corners[2][2] + r.y(0, 0) - 0.06, 0.65)], np.float32)
    P[:, 1] -= np.array([0.0, 0.0, 0.0, 0.0], np.float32)
    mid = P.mean(axis=0) - np.array([0.0, 0.08, 0.0], np.float32)
    Pv = np.vstack([P, mid[None]])
    I = np.array([0, 1, 4, 1, 2, 4, 2, 3, 4, 3, 0, 4], np.uint32)
    N = np.tile(np.array([[0.0, 1.0, 0.0]], np.float32), (5, 1))
    m.add_raw("sun_sail", Pv, N, np.stack([Pv[:, 0], Pv[:, 2]], axis=1), I)
    post(m, "timber", 1.55, 0.95, 0.9, 0.05, y0=r.y(1.55, 0.95) - 0.05)
    tube(m, "rope", (1.55, r.y(0, 0) + 0.7, 0.95), (1.2, r.y(0, 0) + 0.02, 1.05), 0.01)
    post(m, "timber", -1.6, 0.9, 1.05, 0.02, y0=r.y(-1.6, 0.9) - 0.05)
    m.add_cylinder("tin", 0.1, 0.1, 0.015, n_seg=14, axis="z", center=(-1.6, r.y(0, 0) + 1.02, 0.92), rot=rot_x(-0.4))
    m.add_box("hide", (0.9, 0.02, 0.6), (0.0, r.y(0, 0) + 0.01, -0.05), rot=rot_y(0.2))
    r.col(0.12, 1.7, 0.12, -1.1, -0.65); r.col(0.12, 1.7, 0.12, 1.1, -0.65); r.col(0.15, 0.9, 0.15, 1.55, 0.95)
    out.append(r.finish())

    r = Root("BdtIfr_LacTrainLeavings", M); m = r.m
    r.pad("g_salt", 1.85, 1.2, 0.06, seed=143)
    g = SubBuilder(m, rot_y(0.5) @ rot_z(1.3), (-0.6, r.y(-0.6, 0) + 0.04, 0.0))
    for sz in (-0.3, 0.3):
        g.add_tube_between("timber", (-0.45, 0.0, sz), (0.0, 0.7, 0.0), 0.03, n_seg=6)
        g.add_tube_between("timber", (0.45, 0.0, sz), (0.0, 0.7, 0.0), 0.03, n_seg=6)
    g.add_tube_between("timber", (-0.3, 0.25, -0.2), (0.3, 0.25, -0.2), 0.025, n_seg=6)
    for k, (x, z, yaw) in enumerate(((0.4, -0.4, 0.3), (0.65, -0.1, 1.2), (0.3, 0.05, 2.0))):
        m.add_box("tin", (0.24, 0.34, 0.24) if k else (0.34, 0.24, 0.24), (x, r.y(x, z) + (0.17 if k else 0.12), z), rot=rot_y(yaw))
    for k, (x, z) in enumerate(((1.15, 0.4), (0.95, 0.7))):
        jar(m, "terracotta", x, r.y(x, z) - 0.01, z, 0.13, 0.3)
        m.add_cylinder("abysslac", 0.07, 0.07, 0.03, n_seg=10, center=(x, r.y(x, z) + 0.29, z))
    m.add_box("rubber", (0.7, 0.02, 0.5), (-0.4, r.y(-0.4, 0.7) + 0.01, 0.7), rot=rot_y(0.3) @ rot_z(0.04))
    m.add_lathe("wicker", [(0.0, 0.0), (0.2, 0.0), (0.26, 0.24), (0.24, 0.24), (0.18, 0.02), (0.0, 0.02)], n_seg=12, rot=rot_z(PI / 2 - 0.1), offset=(-1.2, r.y(-1.2, -0.5) + 0.25, -0.5))
    for k in range(4):
        m.add_lathe("eggshell", [(0.0, 0.0), (0.05, 0.02), (0.06, 0.06)], n_seg=8, theta0=0, theta1=PI * 1.2, offset=(-0.9 + 0.1 * k, r.y(-0.9, -0.7) - 0.005, -0.75 + 0.06 * k))
    r.col(1.2, 0.6, 0.9, -0.6, 0.0); r.col(0.8, 0.4, 0.8, 0.5, -0.2)
    out.append(r.finish())

    r = Root("BdtIfr_RedScaleStake", M); m = r.m
    r.pad("g_salt", 0.95, 0.8, 0.22, seed=144)
    y0 = r.y(0, 0) - 0.08
    post(m, "salvage", 0.0, 0.0, 2.7, 0.045, y0=y0, taper=1.0)
    g = SubBuilder(m, None, (0.0, y0 + 2.1, 0.0))
    g.add_lathe("abysslac", [(0.0, 0.0), (0.55, 0.0)], n_seg=10, axis="z", theta0=0.15, theta1=PI / 2 + 0.1)
    for k in range(5):
        a = 0.15 + (PI / 2 - 0.05) * k / 4
        g.add_tube_between("bone", (0.0, 0.0, 0.01), (0.56 * math.cos(a), 0.56 * math.sin(a), 0.01), 0.008, n_seg=4)
    for k in range(4):
        tube(m, "crimson_rag", (0.0, y0 + 1.7 - 0.1 * k, 0.04), (0.06 - 0.04 * k, y0 + 1.25 - 0.1 * k, 0.12), 0.02, 0.012, n=5)
    tube(m, "rope", (0.0, y0 + 1.35, 0.05), (0.02, y0 + 1.1, 0.07), 0.005)
    scale_plate(m, "lacquer_crimson", 0.02, y0 + 1.0, 0.07, 0.16, 0.2)
    rock(m, "salt_block", 0.3, 0.25, 0.14, 0.08, 0.1, r.y(0.3, 0.25) - 0.03, seed=145)
    rock(m, "salt_block", -0.25, 0.3, 0.12, 0.07, 0.1, r.y(-0.25, 0.3) - 0.03, seed=146)
    r.col(0.15, 2.7, 0.15, 0.0, 0.0)
    out.append(r.finish())
    return out


# ---------- BF-16 Fourth Dynasty (fdy): west dam bed, pale brick, lime, verdigris bronze, paper ----------
def kit_fdy(M) -> List[SceneNodeSpec]:
    out = []
    r = Root("BdtFdy_TitheTollDesk", M); m = r.m
    r.pad("g_basin", 1.35, 1.0, 0.22, seed=161)
    y0 = r.y(0, 0) - 0.06
    m.add_box("pale_brick", (1.4, 0.95, 0.62), (-0.2, y0 + 0.475, 0.0))
    m.add_box("lime", (1.5, 0.06, 0.72), (-0.2, y0 + 0.98, 0.0))
    for k in range(4):
        m.add_box("paper", (0.24, 0.012, 0.3), (-0.6, y0 + 1.017 + 0.012 * k, 0.05), rot=rot_y(0.05 * k))
    m.add_box("leather", (0.36, 0.06, 0.26), (-0.15, y0 + 1.04, -0.12), rot=rot_y(-0.2))
    m.add_lathe("verdigris", [(0.0, 0.0), (0.06, 0.0), (0.06, 0.03), (0.025, 0.05), (0.025, 0.12), (0.04, 0.14), (0.0, 0.16)], n_seg=10, offset=(0.2, y0 + 1.01, 0.1))
    m.add_box("dec_fdy_receipt", (0.12, 0.004, 0.12), (0.32, y0 + 1.013, 0.18))
    post(m, "lime", 0.75, -0.2, 1.9, 0.06, y0=y0, taper=0.95)
    tube(m, "verdigris", (0.75, y0 + 1.85, -0.2), (0.75, y0 + 1.85, 0.2), 0.015)
    g = SubBuilder(m, None, (0.75, y0 + 1.5, 0.2))
    for sx in (-0.08, 0.08):
        for sz in (-0.08, 0.08):
            g.add_box("verdigris", (0.015, 0.26, 0.015), (sx, 0.0, sz))
    g.add_box("verdigris", (0.2, 0.02, 0.2), (0.0, -0.13, 0.0))
    g.add_lathe("verdigris", [(0.12, 0.13), (0.0, 0.25)], n_seg=4, smooth_radial=False, theta0=PI / 4, theta1=PI / 4 + TAU)
    g.add_box("glass_smoked", (0.14, 0.2, 0.14), (0.0, 0.0, 0.0))
    tube(m, "verdigris", (0.75, y0 + 1.85, 0.2), (0.75, y0 + 1.75, 0.2), 0.008)
    r.col(1.5, 1.05, 0.72, -0.2, 0.0); r.col(0.15, 1.9, 0.15, 0.75, -0.2)
    out.append(r.finish())

    r = Root("BdtFdy_FalseCheckpointBar", M); m = r.m
    r.pad("g_basin", 2.2, 1.1, 0.07, seed=162)
    for sx in (-1.55, 1.55):
        m.add_box("pale_brick", (0.5, 1.15, 0.5), (sx, r.y(sx, 0) + 0.55, 0.0))
        m.add_box("lime", (0.56, 0.08, 0.56), (sx, r.y(sx, 0) + 1.14, 0.0))
    m.add_cylinder("verdigris", 0.06, 0.06, 0.12, n_seg=10, axis="z", center=(-1.55, r.y(0, 0) + 0.95, 0.28))
    for k in range(6):
        x0 = -1.5 + 0.5 * k
        m.add_cylinder("lime" if k % 2 == 0 else "verdigris_glaze", 0.05, 0.05, 0.5, n_seg=8, axis="x", center=(x0 + 0.25, r.y(0, 0) + 0.95 - 0.012 * k, 0.32))
    for k, (x, z) in enumerate(((-0.6, -0.6), (0.4, -0.7), (1.0, 0.6))):
        m.add_box("pale_brick", (0.24, 0.07, 0.12), (x, r.y(x, z) + 0.035, z), rot=rot_y(k * 0.9))
        m.add_box("pale_brick", (0.24, 0.07, 0.12), (x + 0.1, r.y(x, z) + 0.1, z + 0.05), rot=rot_y(k * 0.9 + 0.5))
    jar(m, "verdigris", 1.15, r.y(1.15, -0.45) - 0.02, -0.45, 0.1, 0.26)
    r.col(0.55, 1.2, 0.55, -1.55, 0.0); r.col(0.55, 1.2, 0.55, 1.55, 0.0); r.col(2.6, 0.12, 0.12, 0.0, 0.32, 0.89)
    out.append(r.finish())

    r = Root("BdtFdy_AuditedCaravanRemains", M); m = r.m
    r.pad("g_basin", 1.85, 1.2, 0.06, seed=163)
    y = r.y(-0.4, -0.2)
    m.add_box("timber", (0.8, 0.42, 0.5), (-0.4, y + 0.2, -0.2), rot=rot_y(0.3))
    g = SubBuilder(m, rot_y(0.3), (-0.4, y + 0.42, -0.2))
    g.add_box("timber", (0.8, 0.05, 0.5), (0.0, 0.22, -0.3), rot=rot_x(-1.9))
    g.add_box("verdigris", (0.06, 0.06, 0.04), (0.0, -0.02, 0.25))
    rng = np.random.default_rng(164)
    for k in range(10):
        x, z = rng.uniform(-0.2, 1.4), rng.uniform(-0.2, 0.9)
        m.add_box("paper" if k % 4 else "dec_fdy_receipt", (0.22, 0.004, 0.3), (x, r.y(x, z) + 0.004 + 0.003 * (k % 3), z), rot=rot_y(rng.uniform(0, PI)) @ rot_z(rng.normal(0, 0.05)))
    tube(m, "red_rag", (-1.0, r.y(-1, 0.4) + 0.01, 0.4), (-0.6, r.y(-1, 0.4) + 0.01, 0.6), 0.006)
    g = SubBuilder(m, rot_y(0.8), (0.7, r.y(0.7, -0.6), -0.6))
    g.add_box("verdigris", (0.5, 0.02, 0.02), (0.0, 0.1, 0.0), rot=rot_z(0.35))
    g.add_lathe("verdigris", [(0.0, 0.0), (0.08, 0.0), (0.1, 0.025), (0.0, 0.015)], n_seg=10, offset=(0.2, 0.0, 0.05))
    g.add_lathe("verdigris", [(0.0, 0.0), (0.08, 0.0), (0.1, 0.025), (0.0, 0.015)], n_seg=10, offset=(-0.15, 0.0, -0.12))
    wheel_flat(m, "timber", -1.15, r.y(-1.15, -0.45), -0.45, 0.42, broken=1)
    r.col(0.9, 0.5, 0.65, -0.4, -0.2)
    out.append(r.finish())

    r = Root("BdtFdy_VerdigrisReceiptStele", M); m = r.m
    r.pad("g_basin", 0.9, 0.75, 0.22, seed=165)
    y0 = r.y(0, 0) - 0.06
    m.add_box("lime", (0.78, 0.25, 0.42), (0.0, y0 + 0.125, 0.0))
    m.add_box("verdigris_glaze", (0.6, 1.5, 0.24), (0.0, y0 + 0.97, 0.0))
    m.add_lathe("verdigris_glaze", [(0.0, 0.0), (0.2, 0.0), (0.0, 0.16)], n_seg=4, smooth_radial=False, theta0=PI / 4, theta1=PI / 4 + TAU, offset=(0.0, y0 + 1.72, 0.0))
    m.add_quad_panel("dec_fdy_receipt", 0.4, 0.52, (0.0, y0 + 1.0, 0.123))
    m.add_sphere("verdigris", 0.022, center=(0.0, y0 + 1.25, 0.13), n_seg=8, n_rings=4)
    r.col(0.8, 1.85, 0.45, 0.0, 0.0)
    out.append(r.finish())
    return out


# ---------- BF-17 the Halved (khv): nitre flats on the west rim, Yonni canopies, Ancient ruin, black powder ----------
def kit_khv(M) -> List[SceneNodeSpec]:
    out = []
    r = Root("BdtKhv_ShadeCanopySpearPost", M); m = r.m
    r.pad("g_nitre", 1.15, 1.0, 0.22, seed=171)
    y0 = r.y(0, 0) - 0.08
    post(m, "timber", 0.0, 0.0, 2.3, 0.04, y0=y0, taper=0.9)
    m.add_polyline_taper("bronze", [(0.0, y0 + 2.3, 0.0), (0.0, y0 + 2.5, 0.0), (0.0, y0 + 2.62, 0.0)], 0.035, 0.003, n_seg=4)
    m.add_lathe("ochre_canopy", [(0.0, 0.32), (0.55, 0.12), (0.9, 0.0)], n_seg=12, offset=(0.0, y0 + 1.82, 0.0))
    for k in range(12):
        a = TAU * k / 12
        tube(m, "timber", (0.0, y0 + 2.13, 0.0), (0.9 * math.sin(a), y0 + 1.82, 0.9 * math.cos(a)), 0.008, n=4)
    m.add_lathe("wicker", [(0.0, 0.0), (0.2, 0.0), (0.26, 0.22), (0.24, 0.22), (0.18, 0.02), (0.0, 0.02)], n_seg=12, offset=(0.45, r.y(0.45, 0.35) - 0.02, 0.35))
    tube(m, "rope", (0.0, y0 + 1.4, 0.04), (0.02, y0 + 1.2, 0.06), 0.005)
    for k in range(6):
        m.add_sphere("myrtle", 0.05, center=(0.03 * math.cos(k), y0 + 1.15 - 0.03 * k, 0.07 + 0.02 * math.sin(k)), n_seg=8, n_rings=4)
    r.col(0.15, 2.4, 0.15, 0.0, 0.0)
    out.append(r.finish())

    r = Root("BdtKhv_PowderMinedNarrows", M); m = r.m
    r.pad("g_nitre", 2.1, 1.2, 0.07, seed=172)
    for k, (x, z, s) in enumerate(((-1.2, -0.5, 0.55), (-0.5, -0.65, 0.45), (0.4, -0.6, 0.5), (1.2, -0.5, 0.42))):
        rock(m, "nitre_stone", x, z, s, s * 0.6, s * 0.7, r.y(x, z) - 0.04, seed=173 + k)
    for k, (x, z) in enumerate(((-0.8, -0.05), (0.0, 0.05), (0.75, -0.05))):
        barrel(m, "coopered", "iron", x, r.y(x, z) - 0.25, z, 0.2, 0.46)
        rock(m, "nitre_stone", x + 0.2, z + 0.15, 0.16, 0.08, 0.14, r.y(x, z) - 0.02, seed=180 + k)
    pts = [(-0.8, r.y(0, 0) + 0.22, -0.05), (-0.4, r.y(0, 0) + 0.01, 0.15), (0.0, r.y(0, 0) + 0.22, 0.05)]
    m.add_polyline_tube("tarred", pts, 0.008, n_seg=4)
    m.add_polyline_tube("tarred", [(0.0, r.y(0, 0) + 0.22, 0.05), (0.4, r.y(0, 0) + 0.01, 0.2), (0.75, r.y(0, 0) + 0.22, -0.05)], 0.008, n_seg=4)
    m.add_polyline_tube("tarred", [(0.75, r.y(0, 0) + 0.22, -0.05), (1.2, r.y(0, 0) + 0.01, 0.5), (1.7, r.y(0, 0) + 0.01, 0.7)], 0.008, n_seg=4)
    rock(m, "concrete", 1.75, 0.75, 0.18, 0.12, 0.15, r.y(1.75, 0.75) - 0.03, seed=184)
    r.col(3.0, 0.9, 0.9, 0.0, -0.45)
    out.append(r.finish())

    r = Root("BdtKhv_SalvageTrainLeavings", M); m = r.m
    r.pad("g_nitre", 1.9, 1.2, 0.06, seed=185)
    cart(m, "plank", -0.3, r.y(0, 0) - 0.23, 0.0, yaw=0.4, roll=0.33, wheels=(False, True), tire="rust", shafts=True, sides=(False, True, True))
    for k, (x, z, s) in enumerate(((0.9, 0.5, 0.2), (1.2, 0.0, 0.16), (0.7, 0.85, 0.14))):
        m.add_box("concrete", (s * 2.2, s, s * 1.4), (x, r.y(x, z) + s * 0.45, z), rot=rot_y(k) @ rot_z(0.1 * k))
    m.add_box("rust", (0.6, 0.02, 0.45), (1.0, r.y(1, -0.5) + 0.03, -0.55), rot=rot_y(0.5) @ rot_z(0.06))
    m.add_box("corrugated", (0.7, 0.02, 0.4), (-1.2, r.y(-1.2, 0.7) + 0.02, 0.7), rot=rot_y(-0.3))
    for k in range(3):
        m.add_box("salt_block", (0.32, 0.08, 0.22), (-0.9 + 0.3 * k, r.y(-0.6, -0.8) + 0.04 + 0.03 * (k == 1), -0.85 + 0.05 * k), rot=rot_y(0.4 * k))
    tube(m, "leather", (0.9, r.y(0, 0) + 0.02, -0.9), (1.5, r.y(0, 0) + 0.02, -0.7), 0.012)
    r.col(2.2, 1.0, 1.4, -0.3, 0.0)
    out.append(r.finish())

    r = Root("BdtKhv_HalvedFinialMark", M); m = r.m
    r.pad("g_nitre", 0.95, 0.85, 0.22, seed=186)
    cairn(m, "nitre_stone", 0.0, 0.0, 0.5, 0.65, y0=r.y(0, 0) - 0.05, seed=187)
    y0 = r.y(0, 0) - 0.08
    post(m, "timber", 0.0, 0.0, 2.1, 0.035, y0=y0, taper=0.9)
    yf = y0 + 2.1
    tube(m, "bronze", (-0.22, yf + 0.05, 0.0), (0.22, yf + 0.05, 0.0), 0.02)
    m.add_lathe("bronze", [(0.0, 0.0), (0.035, 0.0), (0.03, 0.08), (0.0, 0.08)], n_seg=8, offset=(0.0, yf - 0.02, 0.0))
    tube(m, "bronze", (-0.2, yf + 0.05, 0.0), (-0.2, yf + 0.25, 0.0), 0.018)
    m.add_polyline_taper("bronze", [(-0.2, yf + 0.25, 0.0), (-0.2, yf + 0.42, 0.0), (-0.2, yf + 0.6, 0.0)], 0.04, 0.002, n_seg=4)
    tube(m, "bronze", (0.2, yf + 0.05, 0.0), (0.2, yf + 0.13, 0.0), 0.018)
    m.add_crystal_prism("bronze", (0.2, yf + 0.12, 0.0), (0.2, 1.0, 0.1), 0.019, 0.04, n_sides=5)
    g = SubBuilder(m, rot_y(0.7) @ rot_z(PI / 2 - 0.05), (0.45, r.y(0.45, 0.5) + 0.02, 0.5))
    g.add_tube_between("bronze", (0.0, 0.0, 0.0), (0.0, 0.08, 0.0), 0.018, n_seg=5)
    g.add_polyline_taper("bronze", [(0.0, 0.08, 0.0), (0.0, 0.25, 0.0), (0.0, 0.43, 0.0)], 0.04, 0.002, n_seg=4)
    r.col(0.9, 0.7, 0.9, 0.0, 0.0); r.col(0.15, 2.5, 0.15, 0.0, 0.0)
    out.append(r.finish())
    return out


# ---------- PF-02 Tei Lete (kr): mangrove creek coves, bamboo, pandanus, teal and white moon ----------
def kit_kr(M) -> List[SceneNodeSpec]:
    out = []
    r = Root("BdtKr_OfferingRaftMoonPost", M); m = r.m
    r.pad("g_beach", 1.5, 1.05, 0.22, seed=21)
    y0 = r.y(0, 0) - 0.02
    for k in range(9):
        z = -0.6 + 0.15 * k
        m.add_cylinder("bamboo", 0.07, 0.07, 1.9, n_seg=8, axis="x", center=(-0.1, y0 + 0.07, z))
    for sx in (-0.85, 0.65):
        m.add_cylinder("bamboo", 0.05, 0.05, 1.4, n_seg=8, axis="z", center=(sx, y0 + 0.17, 0.0))
        for k in range(4):
            m.add_torus("rope", 0.075, 0.01, n_maj=8, n_min=4, axis="x", offset=(sx, y0 + 0.1, -0.5 + 0.33 * k))
    post(m, "carved", 0.6, -0.35, 1.7, 0.09, y0=y0 + 0.1, taper=0.8)
    for k in range(3):
        m.add_torus("carved", 0.085 - 0.006 * k, 0.025, n_maj=10, n_min=5, offset=(0.6, y0 + 0.5 + 0.35 * k, -0.35))
    m.add_cylinder("shell_white", 0.24, 0.24, 0.04, n_seg=18, axis="z", center=(0.6, y0 + 1.98, -0.35))
    m.add_lathe("pandanus", [(0.0, 0.0), (0.2, 0.0), (0.25, 0.2), (0.23, 0.2), (0.18, 0.02), (0.0, 0.02)], n_seg=12, offset=(-0.4, y0 + 0.21, 0.2))
    jar(m, "terracotta", -0.85, y0 + 0.21, -0.3, 0.13, 0.34)
    r.col(2.0, 0.3, 1.45, -0.1, 0.0); r.col(0.2, 2.0, 0.2, 0.6, -0.35)
    out.append(r.finish())

    r = Root("BdtKr_HiddenLogBoom", M); m = r.m
    r.pad("g_beach", 2.4, 1.0, 0.07, seed=22)
    logs = [(-2.0, -0.7, 0.1), (-0.65, 0.55, 0.15), (0.95, 2.05, 0.05)]
    for k, (x0, x1, z) in enumerate(logs):
        y = r.y(0, 0) + 0.19
        m.add_polyline_taper("tarred" if k == 1 else "poplar", [(x0, y, z), (0.5 * (x0 + x1), y + 0.01, z + 0.03), (x1, y - 0.03, z)], 0.21, 0.17, n_seg=10)
        m.add_cylinder("endgrain", 0.21, 0.21, 0.02, n_seg=10, axis="x", center=(x0 - 0.01, y, z))
    for x, z in ((-0.68, 0.12), (0.55, 0.15)):
        m.add_torus("rope", 0.2, 0.018, n_maj=12, n_min=5, axis="x", offset=(x, r.y(0, 0) + 0.18, z))
    for x in (-0.68, 0.9):
        post(m, "poplar", x, -0.35, 0.9, 0.05, y0=r.y(x, -0.35) - 0.05)
        tube(m, "rope", (x, r.y(0, 0) + 0.75, -0.35), (x + 0.05, r.y(0, 0) + 0.3, 0.05), 0.01)
    for k in range(5):
        m.add_cylinder("bamboo", 0.025, 0.02, 0.7 + 0.1 * k, n_seg=6, center=(2.1 + 0.05 * k, r.y(2.1, -0.6) + 0.3, -0.6 + 0.1 * k), rot=rot_z(0.1 * (k - 2)))
    r.col(4.2, 0.45, 0.5, 0.0, 0.1)
    out.append(r.finish())

    r = Root("BdtKr_StruckCoasterWreck", M); m = r.m
    r.pad("g_beach", 2.0, 1.25, 0.07, seed=23)
    hull(m, "tarred", 3.4, 1.3, 0.75, rot=rot_y(0.15) @ rot_x(1.05), offset=(-0.2, r.y(0, 0) + 0.28, -0.35), s0=-0.5, s1=0.3,
         skip=lambda i, j: (3 <= i <= 5 and 3 <= j <= 6), rail="timber", thwarts=(-0.2, 0.1))
    for k, (x, z, yaw) in enumerate(((0.9, 0.55, 0.3), (1.25, 0.15, 1.4), (0.5, 0.85, 2.5))):
        sack(m, "burlap", x, r.y(x, z) - 0.02, z, 0.26, sy=0.55, yaw=yaw, tie="rope")
    m.add_lathe("spice", [(0.0, 0.0), (0.38, 0.0), (0.0, 0.07)], n_seg=12, offset=(1.25, r.y(1.25, 0.6) - 0.02, 0.62))
    for k in range(2):
        m.add_cylinder("red_rag" if k else "cream_rag", 0.08, 0.08, 0.6, n_seg=10, axis="x", center=(-0.6 + 0.2 * k, r.y(-0.6, 0.7) + 0.08, 0.7 + 0.18 * k), rot=rot_y(0.4 + k))
    tube(m, "timber", (-1.4, r.y(0, 0) + 0.03, 0.9), (-0.3, r.y(0, 0) + 0.03, 1.05), 0.025)
    m.add_box("timber", (0.4, 0.02, 0.14), (-1.55, r.y(-1.5, 0.9) + 0.02, 0.88), rot=rot_y(-0.13))
    r.col(2.6, 1.0, 1.0, -0.3, -0.35)
    out.append(r.finish())

    r = Root("BdtKr_WhiteMoonJack", M); m = r.m
    r.pad("g_beach", 1.0, 0.85, 0.22, seed=24)
    y0 = r.y(0, 0) - 0.08
    flag(m, "dec_kr_jack", "bamboo", -0.3, 0.0, y0, 3.0, 1.2, 0.8, r=0.05)
    for k in range(5):
        m.add_torus("rope", 0.06, 0.008, n_maj=8, n_min=4, offset=(-0.3, y0 + 0.5 + 0.5 * k, 0.0))
    post(m, "carved", 0.5, 0.25, 1.1, 0.06, y0=y0)
    m.add_cylinder("shell_white", 0.18, 0.18, 0.035, n_seg=16, axis="z", center=(0.5, y0 + 1.25, 0.25))
    m.add_box("red_rag", (0.05, 0.3, 0.01), (0.5, y0 + 0.95, 0.31), rot=rot_z(0.15))
    r.col(0.2, 3.0, 0.2, -0.3, 0.0); r.col(0.2, 1.4, 0.2, 0.5, 0.25)
    out.append(r.finish())
    return out


# ---------- PF-07 Lake Reavers (lr): Lake Serai soda shore, basalt skerries, bronze, tarred hemlock ----------
def kit_lr(M) -> List[SceneNodeSpec]:
    out = []
    r = Root("BdtLr_WardDiscSkerryPost", M); m = r.m
    r.pad("g_soda", 1.3, 1.0, 0.22, seed=71)
    rock(m, "basalt", -0.15, -0.1, 0.75, 0.3, 0.6, r.y(0, 0) - 0.08, seed=72)
    y0 = r.y(0, 0) + 0.3
    post(m, "poplar", -0.2, -0.1, 2.0, 0.06, y0=y0 - 0.3)
    tube(m, "poplar", (-0.25, y0 + 1.25, -0.1), (0.35, y0 + 1.25, -0.1), 0.025)
    for k in range(5):
        m.add_cylinder("bronze", 0.1, 0.1, 0.022, n_seg=16, center=(0.3, y0 + 1.3 + 0.025 * k, -0.1))
    tube(m, "bronze", (0.3, y0 + 1.25, -0.1), (0.3, y0 + 1.45, -0.1), 0.012)
    tube(m, "rope", (-0.2, y0 + 1.55, -0.04), (-0.2, y0 + 1.35, 0.0), 0.006)
    waterskin(m, "goatskin", -0.2, y0 + 1.35, 0.06, s=0.8)
    tube(m, "poplar", (-0.25, y0 + 0.9, -0.1), (-0.75, y0 + 0.9, -0.1), 0.025)
    tube(m, "bronze", (-0.85, y0 + 0.82, -0.1), (-0.45, y0 + 0.84, -0.1), 0.015, 0.011)
    tube(m, "rope", (-0.62, y0 + 0.9, -0.1), (-0.62, y0 + 0.83, -0.1), 0.005)
    m.add_sphere("bronze", 0.045, center=(-0.82, y0 + 0.74, -0.1), n_seg=8, n_rings=5)
    r.col(1.4, 0.6, 1.1, -0.15, -0.1); r.col(0.2, 2.3, 0.2, -0.2, -0.1)
    out.append(r.finish())

    r = Root("BdtLr_SunkLyeSkiff", M); m = r.m
    r.pad("g_soda", 2.2, 1.1, 0.08, seed=73)
    hull(m, "tarred", 3.6, 1.1, 0.55, rot=rot_y(-0.1) @ rot_z(0.12) @ rot_x(0.12), offset=(0.0, r.y(0, 0) - 0.3, 0.0), rail="bronze", thwarts=(-0.25, 0.0, 0.25))
    for k in range(3):
        tube(m, "tarred", (-1.2 + 0.7 * k, r.y(0, 0) + 0.12, -0.25 + 0.05 * k), (-0.6 + 0.7 * k, r.y(0, 0) + 0.12, 0.35 - 0.05 * k), 0.025)
    post(m, "poplar", 2.05, 0.7, 0.6, 0.04, y0=r.y(2, 0.7) - 0.05)
    tube(m, "rope", (2.05, r.y(0, 0) + 0.5, 0.7), (1.5, r.y(0, 0) + 0.15, 0.2), 0.01)
    for k in range(6):
        m.add_cylinder("reed", 0.03, 0.01, 0.6 + 0.08 * k, n_seg=5, center=(-1.9 + 0.08 * k, r.y(-1.9, 0.5) + 0.3, 0.55 - 0.05 * k), rot=rot_z(0.12 * (k - 3)))
    r.col(3.4, 0.4, 1.0, 0.0, 0.0)
    out.append(r.finish())

    r = Root("BdtLr_RobbedBargeBow", M); m = r.m
    r.pad("g_soda", 2.0, 1.25, 0.07, seed=74)
    hull(m, "tarred", 4.4, 1.6, 0.8, rot=rot_y(0.3) @ rot_x(0.25), offset=(-0.2, r.y(0, 0) - 0.12, -0.2), s0=0.0, s1=0.5,
         skip=lambda i, j: (i <= 1 and j % 3 == 0), rail="timber", thwarts=(0.15,))
    for k in range(4):
        tube(m, "timber", (-0.3 + 0.12 * k, r.y(0, 0) + 0.05, -0.75 + 0.3 * k), (-0.1 + 0.15 * k, r.y(0, 0) + 0.55, -0.7 + 0.32 * k), 0.035)
    for k, (x, z, yaw) in enumerate(((0.9, 0.55, 0.2), (1.3, 0.2, 0.9), (0.4, 0.9, 1.6))):
        m.add_box("plank", (0.5, 0.36, 0.4), (x, r.y(x, z) + 0.17, z), rot=rot_y(yaw) @ rot_z(0.05 * k))
    m.add_box("plank", (0.5, 0.03, 0.4), (-0.5, r.y(-0.5, 0.8) + 0.02, 0.8), rot=rot_y(0.5))
    for k in range(3):
        m.add_torus("rust", 0.07, 0.012, n_maj=10, n_min=4, offset=(-1.1 + 0.12 * k, r.y(-1, 0.5) + 0.012, 0.5 + 0.1 * k))
    coil(m, "rope", -1.3, r.y(-1.3, 0.0), 0.0, 0.18, turns=2)
    r.col(2.0, 1.0, 1.4, 0.3, -0.2); r.col(1.2, 0.4, 0.9, 0.9, 0.5)
    out.append(r.finish())

    r = Root("BdtLr_FirOverOarBanner", M); m = r.m
    r.pad("g_soda", 1.1, 0.9, 0.22, seed=75)
    y0 = r.y(0, 0) - 0.08
    flag(m, "dec_lr_flag", "poplar", -0.4, -0.1, y0, 2.9, 1.1, 0.8, r=0.05)
    rock(m, "basalt", 0.45, 0.2, 0.35, 0.28, 0.3, r.y(0.45, 0.2) - 0.06, seed=76)
    m.add_torus("bronze", 0.09, 0.018, n_maj=12, n_min=6, axis="z", offset=(0.45, r.y(0.45, 0.2) + 0.32, 0.47))
    tube(m, "rope", (0.45, r.y(0, 0) + 0.24, 0.5), (0.7, r.y(0, 0) + 0.02, 0.7), 0.012)
    coil(m, "rope", 0.75, r.y(0.75, 0.7) - 0.01, 0.7, 0.16, turns=2)
    tube(m, "bronze", (-0.3, r.y(0, 0) + 0.04, 0.5), (0.2, r.y(0, 0) + 0.03, 0.75), 0.022)
    m.add_box("bronze", (0.26, 0.02, 0.12), (-0.38, r.y(-0.38, 0.47) + 0.03, 0.47), rot=rot_y(-0.46))
    r.col(0.2, 2.9, 0.2, -0.4, -0.1); r.col(0.75, 0.6, 0.65, 0.45, 0.2)
    out.append(r.finish())
    return out


# ---------- PF-08 Bargewreckers (bw): Jimjam's Lake reed shallows, poplar, net, basalt, bronze ----------
def kit_bw(M) -> List[SceneNodeSpec]:
    out = []
    r = Root("BdtBw_LakesShareCairn", M); m = r.m
    r.pad("g_reed", 1.15, 0.95, 0.22, seed=81)
    cairn(m, "basalt", -0.2, -0.15, 0.55, 1.0, y0=r.y(0, 0) - 0.05, seed=82)
    jar(m, "terracotta", 0.45, r.y(0.45, 0.3) - 0.02, 0.3, 0.15, 0.36)
    m.add_cylinder("terracotta", 0.07, 0.07, 0.03, n_seg=10, center=(0.45, r.y(0.45, 0.3) + 0.35, 0.3))
    m.add_lathe("wicker", [(0.0, 0.0), (0.22, 0.0), (0.28, 0.18), (0.26, 0.18), (0.2, 0.02), (0.0, 0.02)], n_seg=12, offset=(0.1, r.y(0.1, 0.55) - 0.02, 0.55))
    for k in range(4):
        m.add_sphere("fish_dried", 0.12, center=(0.02 + 0.06 * k, r.y(0.1, 0.55) + 0.17, 0.5 + 0.03 * k), n_seg=8, n_rings=4, scale_xyz=(1.0, 0.25, 0.35), rot=rot_y(0.5 * k))
    r.col(1.0, 1.0, 0.9, -0.2, -0.15)
    out.append(r.finish())

    r = Root("BdtBw_FalseChannelTells", M); m = r.m
    r.pad("g_reed", 2.3, 1.15, 0.07, seed=83)
    for k, (x, z) in enumerate(((-1.6, 0.5), (-0.6, -0.1), (0.5, 0.45), (1.6, -0.2))):
        post(m, "poplar", x, z, 1.9, 0.035, y0=r.y(x, z) - 0.06, taper=0.8)
        rag = "red_rag" if k % 2 == 0 else "cream_rag"
        tube(m, rag, (x, r.y(x, z) + 1.7, z + 0.03), (x + 0.25, r.y(x, z) + 1.35, z + 0.1), 0.03, 0.015, n=5)
        m.add_sphere(rag, 0.04, center=(x, r.y(x, z) + 1.72, z + 0.02), n_seg=6, n_rings=4)
    rng = np.random.default_rng(84)
    for c in range(5):
        cx, cz = rng.uniform(-2.0, 2.0), rng.uniform(-0.8, 0.8)
        for k in range(5):
            m.add_cylinder("reed", 0.03, 0.008, rng.uniform(0.6, 1.1), n_seg=5, center=(cx + 0.06 * k, r.y(cx, cz) + 0.35, cz + 0.05 * (k % 2)), rot=rot_z(rng.normal(0, 0.15)) @ rot_x(rng.normal(0, 0.1)))
    hull(m, "tarred", 3.0, 1.2, 0.6, rot=rot_y(0.5) @ rot_z(0.45), offset=(0.0, r.y(0, 0) - 0.42, -0.6), s0=0.1, s1=0.5, rail="poplar")
    r.col(1.4, 0.5, 0.8, 0.5, -0.6)
    out.append(r.finish())

    r = Root("BdtBw_BargeBreakyard", M); m = r.m
    r.pad("g_reed", 2.0, 1.2, 0.07, seed=85)
    for t in range(4):
        for k in range(4 - (t > 1)):
            m.add_box("plank", (2.0 - 0.1 * t, 0.05, 0.22), (-0.6, r.y(-0.6, -0.4) + 0.03 + 0.055 * t, -0.65 + 0.24 * k + 0.03 * t), rot=rot_y(0.02 * (k - t)))
    for k in range(4):
        x = 0.3 + 0.35 * k
        pts = [(x, r.y(x, 0.2) + 0.02, -0.4), (x, r.y(x, 0.2) + 0.55, -0.15), (x, r.y(x, 0.2) + 0.7, 0.25)]
        m.add_polyline_taper("poplar", pts, 0.045, 0.03, n_seg=6)
    y0 = r.y(-1.35, 0.55) - 0.05
    m.add_box("poplar", (0.7, 0.12, 0.7), (-1.35, y0 + 0.06, 0.55))
    m.add_cylinder("poplar", 0.16, 0.16, 0.75, n_seg=10, center=(-1.35, y0 + 0.5, 0.55))
    m.add_cylinder("poplar", 0.2, 0.2, 0.06, n_seg=10, center=(-1.35, y0 + 0.86, 0.55))
    for a in (0.0, PI / 2):
        m.add_cylinder("poplar", 0.025, 0.025, 1.3, n_seg=6, axis="x", center=(-1.35, y0 + 0.8, 0.55), rot=rot_y(a))
    for k, (x, z) in enumerate(((0.6, 0.75), (1.05, 0.55))):
        m.add_box("alabaster", (0.36, 0.3, 0.3), (x, r.y(x, z) + 0.14, z), rot=rot_y(0.3 * k))
        m.add_lathe("wicker", [(0.0, 0.0), (0.2, 0.0), (0.25, 0.16), (0.23, 0.16), (0.18, 0.02), (0.0, 0.02)], n_seg=12, offset=(x, r.y(x, z) + 0.29, z))
        for f in range(3):
            m.add_sphere("fish_dried", 0.11, center=(x - 0.05 + 0.05 * f, r.y(x, z) + 0.43, z), n_seg=8, n_rings=4, scale_xyz=(1.0, 0.25, 0.35), rot=rot_y(f))
    r.col(2.0, 0.3, 1.0, -0.6, -0.3); r.col(0.75, 1.0, 0.75, -1.35, 0.55); r.col(1.3, 0.8, 0.8, 0.8, 0.0)
    out.append(r.finish())

    r = Root("BdtBw_OarAcrossHungNet", M); m = r.m
    r.pad("g_reed", 1.3, 0.85, 0.22, seed=86)
    y0 = r.y(0, 0) - 0.08
    for sx in (-0.9, 0.9):
        post(m, "poplar", sx, 0.0, 2.1, 0.06, y0=y0, taper=0.85)
    tube(m, "poplar", (-1.0, y0 + 2.0, 0.0), (1.0, y0 + 2.0, 0.0), 0.045)
    net(m, "net_cord", -0.78, 0.78, y0 + 0.55, y0 + 1.96, 0.03, step=0.12, th=0.01, sag=0.0)
    for k in range(5):
        m.add_sphere("poplar", 0.04, center=(-0.7 + 0.35 * k, y0 + 0.5, 0.03), n_seg=6, n_rings=4, scale_xyz=(1.0, 0.6, 0.6))
    g = SubBuilder(m, rot_z(-0.32), (0.0, y0 + 1.3, 0.09))
    g.add_cylinder("poplar", 0.025, 0.025, 1.6, n_seg=8, axis="x", center=(-0.1, 0.0, 0.0))
    g.add_box("poplar", (0.6, 0.15, 0.025), (0.95, 0.0, 0.0))
    for sx in (-0.5, 0.5):
        tube(m, "rope", (sx, y0 + 1.3 - 0.32 * sx - 0.03, 0.06), (sx, y0 + 1.3 - 0.32 * sx + 0.03, 0.12), 0.012)
    r.col(0.2, 2.1, 0.2, -0.9, 0.0); r.col(0.2, 2.1, 0.2, 0.9, 0.0)
    out.append(r.finish())
    return out


KITS: List[Tuple[str, str, KitFn]] = [
    ("rv", "BF-04 Red-Chalk Reivers", kit_rv),
    ("sth", "BF-05 Salt-Thirsters", kit_sth),
    ("ge", "BF-06 Glass-Eaters", kit_ge),
    ("ts", "BF-07 Tin-Skulls", kit_ts),
    ("fg", "BF-08 Fellgang bands", kit_fg),
    ("xb", "BF-11 Black Ninth", kit_xb),
    ("ddv", "BF-12 Dust-Devils", kit_ddv),
    ("lf", "BF-13 Goldclaws", kit_lf),
    ("ifr", "BF-14 Ifrilen", kit_ifr),
    ("fdy", "BF-16 Fourth Dynasty", kit_fdy),
    ("khv", "BF-17 the Halved", kit_khv),
    ("kr", "PF-02 Tei Lete", kit_kr),
    ("lr", "PF-07 Lake Reavers", kit_lr),
    ("bw", "PF-08 Bargewreckers", kit_bw),
]

# Per-kit material folds: minor regions drawn with a material the kit already carries (smaller GLBs).
FOLDS: Dict[str, Dict[str, str]] = {
    "rv": {"juniper": "timber", "felt": "felt_smoked", "g_road": "g_fell", "iron": "bronze"},
    "sth": {"brush": "palm_frond"},
    "fg": {"timber": "fir_bark", "iron_black": "salvage", "hide": "hide_sewn", "drystone": "granite_grey"},
    "ifr": {"plank": "timber", "crimson_rag": "red_rag", "abysslac": "lacquer_crimson", "eggshell": "bone", "rubber": "hide"},
    "khv": {"plank": "timber", "iron": "rust", "corrugated": "rust", "leather": "rope"},
    "kr": {"poplar": "timber"},
}

# The Goldclaws' law: bronze, bone, stone and hide only (no iron or steel, no woven plant cloth).
GOLDCLAW_LIBS = ("metal.bronze", "organic.bone", "bone.", "rock.", "stone.", "leather.", "hide.", "ground.")


def main(argv: Sequence[str]) -> None:
    want = set(argv) if argv else None
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    mats = build_materials()
    names: set = set()
    total_kb = 0.0
    for pfx, band, fn in KITS:
        if want and pfx not in want:
            continue
        fold = FOLDS.get(pfx, {})
        roots = fn({k: mats[fold.get(k, k)] for k in mats})
        assert len(roots) == 4, f"{pfx}: {len(roots)} roots"
        for rs in roots:
            assert rs.name not in names, f"duplicate root {rs.name}"
            names.add(rs.name)
        if pfx == "lf":
            for rs in roots:
                for mat in rs.visual._pos:
                    lib = mats[mat[len("mat_"):]].lib_id
                    assert lib.startswith(GOLDCLAW_LIBS), f"{rs.name}: {lib} breaks the Goldclaws' law"
        out_p = OUT_DIR / f"bdt_{pfx}_trailside_kit.glb"
        tris, nbytes, stats = export_pbr_setpieces_glb(out_p, f"bdt_{pfx}_trailside_kit", roots, mats, GEN)
        assert_glb_100pct_pbr(out_p)
        kb = out_p.stat().st_size / 1024.0
        total_kb += kb
        nmat = len({mt for rs in roots for mt in rs.visual._pos})
        print(f"[{pfx:>3}] {band:<26} {out_p.name:<30} {tris:6d} tris  {nmat:2d} mats  {kb:8.1f} KB  100% PBR")
        for rname, rtris, bmin, bmax in stats:
            span = bmax - bmin
            assert abs(float(bmin[1])) <= 1e-4, f"{rname}: min_y={bmin[1]}"
            print(f"      {rname:<36} {rtris:5d} tris  {span[0]:.2f} x {span[2]:.2f} x {span[1]:.2f} m  min_y={bmin[1]:+.4f}")
    print(f"[OK] {len(names)} roots, {total_kb / 1024.0:.1f} MB")


if __name__ == "__main__":
    main(sys.argv[1:])
