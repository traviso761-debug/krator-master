#!/usr/bin/env python3
"""
godot/tools/_ruin_props_kit.py
Shared kit for the Ancient ruins' props (`build_ancient_ruins_props.py`): the materials, the painted
1K plates (screens, faceplates, pictograms, stencils, charts), a portable stroke font for Ancient
stencils (no system font, so every machine bakes the same bytes), and the geometry helpers the
piece builders share (rounded boxes, extruded profiles, desk frames, transforms of a built part).

Coordinates follow the catalog's SPEC.md: 1.0 = 1 m, +Y up, +Z the piece's front, origin at the
footprint centre on the floor; a wall piece's back is the plane z = -d/2.
"""

from __future__ import annotations

import math
from typing import Callable, Dict, List, Optional, Sequence, Tuple

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

from _trailside_pbr import (
    TAU,
    MultiMatMeshBuilder,
    PBRMatSpec,
    basis_from_dir,
    rot_x,
    rot_y,
    rot_z,
)

Vec3 = Tuple[float, float, float]

# ==============================================================================
# 1. A portable stroke font (Ancient stencils, calibration codes)
# ==============================================================================
# Each glyph: polylines on a 4 x 6 grid (x right, y down), separated by '|'.
_O = "1,0 3,0 4,1 4,5 3,6 1,6 0,5 0,1 1,0"
_P = "0,6 0,0 3,0 4,1 4,2 3,3 0,3"
_GLYPHS: Dict[str, str] = {
    "A": "0,6 0,2 2,0 4,2 4,6|0,3.6 4,3.6",
    "B": "0,0 0,6 3,6 4,5 4,4 3,3 0,3|0,0 3,0 4,1 4,2 3,3",
    "C": "4,0 1,0 0,1 0,5 1,6 4,6",
    "D": "0,0 0,6 2.5,6 4,4.5 4,1.5 2.5,0 0,0",
    "E": "4,0 0,0 0,6 4,6|0,3 3,3",
    "F": "4,0 0,0 0,6|0,3 3,3",
    "G": "4,1 3,0 1,0 0,1 0,5 1,6 3,6 4,5 4,3.4 2,3.4",
    "H": "0,0 0,6|4,0 4,6|0,3 4,3",
    "I": "1,0 3,0|2,0 2,6|1,6 3,6",
    "J": "4,0 4,5 3,6 1,6 0,5",
    "K": "0,0 0,6|4,0 0,3.6|1.3,2.8 4,6",
    "L": "0,0 0,6 4,6",
    "M": "0,6 0,0 2,3 4,0 4,6",
    "N": "0,6 0,0 4,6 4,0",
    "O": _O,
    "P": _P,
    "Q": _O + "|2.5,4.5 4,6",
    "R": _P + "|2,3 4,6",
    "S": "4,1 3,0 1,0 0,1 0,2 1,3 3,3 4,4 4,5 3,6 1,6 0,5",
    "T": "0,0 4,0|2,0 2,6",
    "U": "0,0 0,5 1,6 3,6 4,5 4,0",
    "V": "0,0 2,6 4,0",
    "W": "0,0 1,6 2,3 3,6 4,0",
    "X": "0,0 4,6|4,0 0,6",
    "Y": "0,0 2,3 4,0|2,3 2,6",
    "Z": "0,0 4,0 0,6 4,6",
    "0": _O + "|4,1 0,5",
    "1": "1,1 2,0 2,6|1,6 3,6",
    "2": "0,1 1,0 3,0 4,1 4,2 0,6 4,6",
    "3": "0,0 4,0 2,2.5 3,2.5 4,3.5 4,5 3,6 1,6 0,5",
    "4": "3,6 3,0 0,4 4,4",
    "5": "4,0 0,0 0,3 3,3 4,4 4,5 3,6 0,6",
    "6": "3,0 1,0 0,1 0,5 1,6 3,6 4,5 4,4 3,3 0,3",
    "7": "0,0 4,0 1.5,6",
    "8": "1,0 3,0 4,1 4,2 3,3 1,3 0,2 0,1 1,0|1,3 0,4 0,5 1,6 3,6 4,5 4,4 3,3",
    "9": "4,3 1,3 0,2 0,1 1,0 3,0 4,1 4,5 3,6 1,6",
    "-": "0.6,3 3.4,3",
    ".": "1.7,5.5 2.3,5.5 2.3,6 1.7,6 1.7,5.5",
    "/": "4,0 0,6",
    "+": "2,1.5 2,4.5|0.5,3 3.5,3",
    ">": "0.5,1 3.5,3 0.5,5",
}


def text_width(text: str, ch: float) -> float:
    """Width in pixels of `text` drawn at cap height `ch`."""
    cw, gap = ch * 4.0 / 6.0, ch * 0.30
    return len(text) * cw + max(0, len(text) - 1) * gap


def draw_text(dc: ImageDraw.ImageDraw, text: str, x: float, y: float, ch: float, col, width: Optional[int] = None,
              dh: Optional[ImageDraw.ImageDraw] = None, hval: int = 160, anchor: str = "l") -> None:
    """Stroke `text` with its top-left at (x, y) (anchor 'c' centres it on x), cap height `ch` px."""
    cw, gap = ch * 4.0 / 6.0, ch * 0.30
    if anchor == "c":
        x -= 0.5 * text_width(text, ch)
    sw = width if width is not None else max(2, int(round(ch * 0.15)))
    cx = x
    for c in text.upper():
        g = _GLYPHS.get(c)
        if g:
            for line in g.split("|"):
                pts = [(cx + float(a) * cw / 4.0, y + float(b) * ch / 6.0)
                       for a, b in (p.split(",") for p in line.split())]
                for d in (dc, dh):
                    if d is None:
                        continue
                    fill = col if d is dc else hval
                    d.line(pts, fill=fill, width=sw, joint="curve")
                    r = sw / 2.0
                    for px, py in (pts[0], pts[-1]):
                        d.ellipse([px - r, py - r, px + r, py + r], fill=fill)
        cx += cw + gap


# ==============================================================================
# 2. Painters: draw on an aspect-correct canvas, resample into the square bake
# ==============================================================================
Painter = Callable[[np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray], None]


def canvas_painter(draw_fn: Callable[[Image.Image, ImageDraw.ImageDraw, ImageDraw.ImageDraw, Image.Image, int, int], None],
                   aspect: float = 1.0, base: Optional[Tuple[int, int, int]] = None, keep_base: float = 1.0,
                   rough: Optional[float] = None, metal: Optional[float] = None, h_gain: float = 0.7,
                   rough_map: bool = False) -> Painter:
    """`draw_fn(im, dc, dh, hm, W, H)` draws on an RGB image W x H (W = H * aspect) and its height map;
    the result is resampled into the square albedo (and height for the normal) of the bake.
    With `rough_map`, the height map's mid-grey areas keep the library roughness and bright strokes read glossier."""
    def _paint(alb, rgh, met, ao, h):
        S = alb.shape[0]
        H = S
        W = max(8, int(round(S * aspect)))
        src = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), "RGB").resize((W, H), Image.Resampling.BILINEAR)
        if base is not None:
            flat = Image.new("RGB", (W, H), base)
            src = Image.blend(flat, src, 1.0 - keep_base) if keep_base < 1.0 else src
            if keep_base >= 1.0:
                pass
        im = src
        hm = Image.new("L", (W, H), 128)
        dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
        draw_fn(im, dc, dh, hm, W, H)
        im2 = im.resize((S, S), Image.Resampling.LANCZOS)
        hm2 = hm.resize((S, S), Image.Resampling.LANCZOS)
        alb[:] = np.asarray(im2, np.float32) / 255.0
        hh = np.asarray(hm2, np.float32) / 255.0 - 0.5
        h[:] += hh * h_gain
        if rough is not None:
            rgh[:] = np.clip(0.5 * rgh + 0.5 * rough, 0.04, 0.98)
        if metal is not None:
            met[:] = metal
    return _paint


def _rng(seed: int) -> np.random.Generator:
    return np.random.default_rng(seed)


# --- screens -------------------------------------------------------------------
def paint_radar_screen(seed: int = 11, hue=(90, 255, 170)) -> Painter:
    """A plan-position radar: range rings, bearing ticks, a sweep with its fading wedge, contacts, a corner readout."""
    def draw(im, dc, dh, hm, W, H):
        r = _rng(seed)
        dc.rectangle([0, 0, W, H], fill=(4, 10, 8))
        cx, cy, R = W * 0.5, H * 0.53, H * 0.42
        glow = Image.new("RGB", (W, H), (0, 0, 0))
        g = ImageDraw.Draw(glow)
        dim = tuple(int(c * 0.28) for c in hue)
        mid = tuple(int(c * 0.55) for c in hue)
        # the sweep's fading wedge
        sweep = math.radians(-38.0)
        for k in range(60):
            a0 = sweep - math.radians(k * 1.6)
            f = (1.0 - k / 60.0) ** 1.6
            colw = tuple(int(c * 0.45 * f) for c in hue)
            g.pieslice([cx - R, cy - R, cx + R, cy + R], math.degrees(a0) - 1.7, math.degrees(a0), fill=colw)
        for k in range(1, 5):
            rr = R * k / 4.0
            g.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=mid, width=2)
        for k in range(36):
            a = TAU * k / 36.0
            r0 = R * (0.93 if k % 3 else 0.86)
            g.line([(cx + r0 * math.cos(a), cy + r0 * math.sin(a)), (cx + R * math.cos(a), cy + R * math.sin(a))], fill=mid, width=2)
        g.line([(cx - R, cy), (cx + R, cy)], fill=dim, width=1)
        g.line([(cx, cy - R), (cx, cy + R)], fill=dim, width=1)
        g.line([(cx, cy), (cx + R * math.cos(sweep), cy + R * math.sin(sweep))], fill=hue, width=3)
        # ground clutter near the centre, then contacts
        for _ in range(140):
            a, rr = r.uniform(0, TAU), abs(r.normal(0, 0.16)) * R
            x, y = cx + rr * math.cos(a), cy + rr * math.sin(a)
            g.ellipse([x - 1.5, y - 1.5, x + 1.5, y + 1.5], fill=mid)
        for a_deg, rr in ((-52, 0.62), (-30, 0.78), (40, 0.45), (150, 0.70)):
            a = math.radians(a_deg)
            x, y = cx + rr * R * math.cos(a), cy + rr * R * math.sin(a)
            g.rectangle([x - 6, y - 6, x + 6, y + 6], outline=hue, width=2)
            g.ellipse([x - 3, y - 3, x + 3, y + 3], fill=hue)
        draw_text(g, "312", W * 0.04, H * 0.04, H * 0.055, hue)
        draw_text(g, "18", W * 0.04, H * 0.12, H * 0.055, hue)
        draw_text(g, "T4", W * 0.75, H * 0.04, H * 0.055, hue)
        draw_text(g, "S-1", W * 0.75, H * 0.90, H * 0.050, mid)
        soft = glow.filter(ImageFilter.GaussianBlur(radius=max(1.0, H * 0.006)))
        im.paste(Image.blend(soft, glow, 0.55), (0, 0))
        # scan lines
        for y in range(0, H, 4):
            dc.line([(0, y), (W, y)], fill=(0, 0, 0), width=1)
    return canvas_painter(draw, aspect=1.15, rough=0.12, metal=0.0, h_gain=0.0)


def paint_dead_screen(seed: int = 3, cracked: bool = False) -> Painter:
    """A dead tube: near-black glass with a grey dust bloom and a soft reflection band; `cracked` adds a star break."""
    def draw(im, dc, dh, hm, W, H):
        r = _rng(seed)
        dc.rectangle([0, 0, W, H], fill=(10, 12, 13))
        dust = Image.new("L", (W, H), 0)
        dd = ImageDraw.Draw(dust)
        for _ in range(900):
            x, y = r.uniform(0, W), H * (0.25 + 0.75 * r.random() ** 0.6)
            s = r.uniform(1, 3)
            dd.ellipse([x - s, y - s, x + s, y + s], fill=int(r.uniform(20, 70)))
        dust = dust.filter(ImageFilter.GaussianBlur(2.0))
        grey = Image.new("RGB", (W, H), (92, 90, 84))
        im.paste(Image.composite(grey, im, dust), (0, 0))
        # a pale reflection band
        band = Image.new("L", (W, H), 0)
        ImageDraw.Draw(band).polygon([(W * 0.08, 0), (W * 0.30, 0), (W * 0.10, H), (-W * 0.12, H)], fill=26)
        band = band.filter(ImageFilter.GaussianBlur(H * 0.04))
        im.paste(Image.composite(Image.new("RGB", (W, H), (150, 160, 165)), im, band), (0, 0))
        if cracked:
            cx, cy = W * r.uniform(0.38, 0.62), H * r.uniform(0.36, 0.6)
            for k in range(11):
                a = TAU * k / 11.0 + r.uniform(-0.2, 0.2)
                pts = [(cx, cy)]
                x, y = cx, cy
                L = H * r.uniform(0.25, 0.7)
                for s in range(6):
                    a += r.uniform(-0.35, 0.35)
                    x += L / 6.0 * math.cos(a)
                    y += L / 6.0 * math.sin(a)
                    pts.append((x, y))
                dc.line(pts, fill=(176, 186, 190), width=2)
                dh.line(pts, fill=40, width=3)
            for k in range(3):
                rr = H * (0.06 + 0.07 * k)
                dc.ellipse([cx - rr, cy - rr * 0.9, cx + rr, cy + rr * 0.9], outline=(150, 160, 164), width=1)
            dc.ellipse([cx - 9, cy - 9, cx + 9, cy + 9], fill=(196, 204, 206))
    return canvas_painter(draw, aspect=1.15, rough=0.10, metal=0.0, h_gain=0.9)


def paint_burst_screen(seed: int = 17) -> Painter:
    """A burst tube seen through its bezel: the funnel's dark throat going back to the gun, phosphor flakes on the glass
    collar left round the rim, a grey-white powder at the bottom of the bell."""
    def draw(im, dc, dh, hm, W, H):
        r = _rng(seed)
        cx, cy = W * 0.5, H * 0.5
        for k in range(40, 0, -1):
            f = k / 40.0
            c = int(10 + 60 * f ** 1.5)
            dc.ellipse([cx - W * 0.5 * f, cy - H * 0.5 * f, cx + W * 0.5 * f, cy + H * 0.5 * f], fill=(c, c + 2, c + 3))
            dh.ellipse([cx - W * 0.5 * f, cy - H * 0.5 * f, cx + W * 0.5 * f, cy + H * 0.5 * f], fill=int(60 + 100 * f))
        dc.ellipse([cx - 18, cy - 18, cx + 18, cy + 18], fill=(70, 66, 60), outline=(120, 110, 96), width=3)
        dc.polygon([(W * 0.15, H), (W * 0.85, H), (W * 0.70, H * 0.82), (W * 0.30, H * 0.84)], fill=(150, 150, 142))
        for _ in range(220):
            a = r.uniform(0, TAU)
            rr = r.uniform(0.40, 0.50)
            x, y = cx + rr * W * math.cos(a), cy + rr * H * math.sin(a)
            s = r.uniform(4, 16)
            dc.polygon([(x, y - s), (x + s * 0.7, y), (x, y + s * 0.5), (x - s * 0.6, y + s * 0.1)], fill=(int(r.uniform(20, 60)),) * 3)
    return canvas_painter(draw, aspect=1.15, rough=0.5, metal=0.0, h_gain=0.9)


# --- faceplates --------------------------------------------------------------------
def paint_faceplate(module: str, code: str) -> Painter:
    """A console module's faceplate (0.46 x 0.42 m): silk-screened outlines and stencils round the 3D switches the builder
    lays at the same normalised spots (`FACE_MODULES`)."""
    def draw(im, dc, dh, hm, W, H):
        dc.rectangle([0, 0, W, H], fill=(58, 62, 64))
        dc.rectangle([6, 6, W - 6, H - 6], outline=(120, 126, 128), width=3)
        dh.rectangle([6, 6, W - 6, H - 6], outline=190, width=3)
        for sx, sy in ((22, 22), (W - 22, 22), (22, H - 22), (W - 22, H - 22)):
            dc.ellipse([sx - 8, sy - 8, sx + 8, sy + 8], fill=(150, 154, 156), outline=(40, 42, 44), width=2)
            dc.line([(sx - 5, sy), (sx + 5, sy)], fill=(40, 42, 44), width=2)
            dh.ellipse([sx - 8, sy - 8, sx + 8, sy + 8], fill=210)
        white = (214, 216, 208)
        for kind, u, t, lab in FACE_MODULES[module]:
            x, y = u * W, (1.0 - t) * H
            if kind == "toggle":
                dc.rectangle([x - 14, y - 24, x + 14, y + 24], outline=white, width=2)
                draw_text(dc, lab, x, y + 30, H * 0.032, white, anchor="c")
                draw_text(dc, "1", x, y - 44, H * 0.026, white, anchor="c")
            elif kind == "knob":
                for k in range(11):
                    a = math.radians(135 + 27 * k)
                    r0, r1 = 34, 44 if k % 5 == 0 else 39
                    dc.line([(x + r0 * math.cos(a), y + r0 * math.sin(a)), (x + r1 * math.cos(a), y + r1 * math.sin(a))], fill=white, width=2)
                draw_text(dc, lab, x, y + 50, H * 0.032, white, anchor="c")
            elif kind == "lamp":
                dc.ellipse([x - 14, y - 14, x + 14, y + 14], outline=white, width=2)
                draw_text(dc, lab, x, y + 20, H * 0.028, white, anchor="c")
            elif kind == "guard":
                dc.rectangle([x - 30, y - 30, x + 30, y + 30], fill=(196, 150, 34))
                for k in range(-4, 5):
                    dc.line([(x - 30 + k * 14, y + 30), (x - 30 + k * 14 + 30, y - 30)], fill=(30, 30, 30), width=6)
                dc.rectangle([x - 30, y - 30, x + 30, y + 30], outline=(30, 30, 30), width=3)
                draw_text(dc, lab, x, y + 38, H * 0.032, white, anchor="c")
            elif kind == "key":
                dc.rectangle([x - 15, y - 15, x + 15, y + 15], outline=white, width=1)
            elif kind == "meter":
                dc.rectangle([x - 60, y - 34, x + 60, y + 34], fill=(18, 20, 20), outline=white, width=2)
            elif kind == "label":
                draw_text(dc, lab, x, y, H * 0.05, white, anchor="c")
        dc.line([(W * 0.06, H * 0.12), (W * 0.94, H * 0.12)], fill=white, width=2)
        draw_text(dc, code, W * 0.5, H * 0.03, H * 0.06, white, anchor="c")
        dh.line([(W * 0.06, H * 0.12), (W * 0.94, H * 0.12)], fill=150, width=2)
    return canvas_painter(draw, aspect=0.46 / 0.42, rough=0.55, metal=0.1, h_gain=0.6)


# (kind, u across 0..1 left->right, t along 0..1 front->back, label)
FACE_MODULES: Dict[str, List[Tuple[str, float, float, str]]] = {
    "toggles": [("toggle", 0.14 + 0.144 * i, 0.42, lab) for i, lab in enumerate(("01", "02", "03", "04", "05", "06"))]
    + [("lamp", 0.14 + 0.144 * i, 0.72, "") for i in range(6)] + [("label", 0.5, 0.16, "D-2")],
    "knobs": [("knob", 0.25, 0.60, "G-1"), ("knob", 0.75, 0.60, "R-2"), ("meter", 0.5, 0.25, ""),
              ("lamp", 0.5, 0.60, "")],
    "fire": [("guard", 0.28, 0.52, "F-1"), ("guard", 0.72, 0.52, "A-1")]
    + [("key", 0.2 + 0.12 * i, 0.18, "") for i in range(6)] + [("lamp", 0.5, 0.80, "")],
}


# --- pictograms and placards -------------------------------------------------------
def _hazard_triangle(dc, dh, W, H, fill=(232, 182, 34)):
    m = W * 0.08
    tri = [(W * 0.5, m * 1.3), (W - m, H - m * 1.6), (m, H - m * 1.6)]
    dc.polygon(tri, fill=(18, 18, 18))
    inner = [(W * 0.5, m * 2.6), (W - m * 2.0, H - m * 2.35), (m * 2.0, H - m * 2.35)]
    dc.polygon(inner, fill=fill)
    dh.polygon(tri, fill=170)
    return W * 0.5, H * 0.60


def paint_placard(kind: str, seed: int = 5) -> Painter:
    """An enamelled pre-Cataclysm hazard placard: a black-edged yellow triangle with its pictogram over a stencil code,
    chipped to the iron at the rim, rust weeping from the bolt holes."""
    def draw(im, dc, dh, hm, W, H):
        r = _rng(seed)
        dc.rectangle([0, 0, W, H], fill=(226, 224, 214))
        dc.rectangle([10, 10, W - 10, H - 10], outline=(24, 24, 24), width=8)
        cx, cy = _hazard_triangle(dc, dh, W, H * 0.86)
        k = (24, 22, 20)
        if kind == "warning":
            dc.rounded_rectangle([cx - 14, cy - 110, cx + 14, cy + 10], 10, fill=k)
            dc.ellipse([cx - 16, cy + 30, cx + 16, cy + 62], fill=k)
        elif kind == "lightning":
            dc.polygon([(cx + 18, cy - 120), (cx - 46, cy + 8), (cx - 2, cy + 8), (cx - 26, cy + 76), (cx + 46, cy - 22), (cx + 4, cy - 22), (cx + 30, cy - 120)], fill=k)
        elif kind == "fall":
            dc.polygon([(cx - 70, cy - 108), (cx + 70, cy - 108), (cx + 54, cy - 86), (cx - 54, cy - 86)], fill=k)
            for (ox, oy, s) in ((-30, -50, 22), (18, -30, 26), (-6, 18, 20)):
                dc.polygon([(cx + ox - s, cy + oy), (cx + ox, cy + oy - s), (cx + ox + s, cy + oy - 4), (cx + ox + 6, cy + oy + s)], fill=k)
            dc.ellipse([cx - 18, cy + 46, cx + 18, cy + 70], fill=k)
            dc.line([(cx, cy + 70), (cx, cy + 74)], fill=k, width=10)
        elif kind == "beam":
            dc.ellipse([cx - 64, cy - 34, cx + 14, cy + 34], outline=k, width=12)
            dc.ellipse([cx - 40, cy - 14, cx - 12, cy + 14], fill=k)
            dc.polygon([(cx - 6, cy - 6), (cx + 76, cy - 44), (cx + 76, cy - 30), (cx + 2, cy + 6)], fill=k)
            dc.polygon([(cx - 6, cy + 6), (cx + 76, cy + 44), (cx + 76, cy + 30), (cx + 2, cy - 6)], fill=k)
        elif kind == "air":
            dc.ellipse([cx - 44, cy - 104, cx + 44, cy - 20], fill=k)
            dc.rectangle([cx - 28, cy - 30, cx + 28, cy + 4], fill=k)
            for ex in (-18, 18):
                dc.ellipse([cx + ex - 13, cy - 78, cx + ex + 13, cy - 52], fill=(232, 182, 34))
            for j in range(3):
                y = cy + 26 + j * 18
                dc.arc([cx - 70, y - 10, cx - 10, y + 10], 180, 360, fill=k, width=7)
                dc.arc([cx + 10, y - 10, cx + 70, y + 10], 180, 360, fill=k, width=7)
        elif kind == "mines":
            dc.ellipse([cx - 52, cy - 34, cx + 52, cy + 10], fill=k)
            dc.rectangle([cx - 52, cy - 12, cx + 52, cy + 22], fill=k)
            dc.rectangle([cx - 12, cy - 58, cx + 12, cy - 30], fill=k)
            for a in (-60, -20, 20, 60):
                aa = math.radians(a - 90)
                dc.line([(cx + 30 * math.cos(aa), cy - 70 + 30 * math.sin(aa)), (cx + 62 * math.cos(aa), cy - 70 + 62 * math.sin(aa))], fill=k, width=8)
            dc.line([(cx - 90, cy + 34), (cx + 90, cy + 34)], fill=k, width=8)
        code = {"warning": "GP-0", "lightning": "HV-4", "fall": "OH-2", "beam": "OPT-1", "air": "AIR-3", "mines": "MF-9"}[kind]
        draw_text(dc, code, W * 0.5, H * 0.855, H * 0.085, (24, 22, 20), anchor="c")
        # chips to the iron round the rim and a few on the face
        for _ in range(90):
            edge = r.random() < 0.8
            if edge:
                side = r.integers(4)
                t = r.uniform(0, 1)
                x, y = [(t * W, r.uniform(0, 22)), (t * W, H - r.uniform(0, 22)), (r.uniform(0, 22), t * H), (W - r.uniform(0, 22), t * H)][side]
            else:
                x, y = r.uniform(0, W), r.uniform(0, H)
            s = r.uniform(3, 12 if edge else 7)
            poly = [(x + s * math.cos(a) * r.uniform(0.5, 1.0), y + s * math.sin(a) * r.uniform(0.5, 1.0)) for a in np.linspace(0, TAU, 7)[:-1]]
            dc.polygon(poly, fill=(int(r.uniform(70, 100)), int(r.uniform(48, 62)), int(r.uniform(36, 44))))
            dh.polygon(poly, fill=96)
        for bx, by in ((34, 34), (W - 34, 34), (34, H - 34), (W - 34, H - 34)):
            streak = Image.new("L", (W, H), 0)
            ImageDraw.Draw(streak).polygon([(bx - 6, by), (bx + 6, by), (bx + 3, by + H * 0.22), (bx - 3, by + H * 0.22)], fill=110)
            streak = streak.filter(ImageFilter.GaussianBlur(5))
            im.paste(Image.composite(Image.new("RGB", (W, H), (120, 60, 30)), im, streak), (0, 0))
    return canvas_painter(draw, aspect=1.0, rough=0.42, metal=0.0, h_gain=0.6)


def paint_stencil_plate(text: str, sub: str = "", aspect: float = 2.5, bg=(206, 206, 198), ink=(28, 28, 28),
                        stripe: bool = False, seed: int = 7) -> Painter:
    """A riveted Ancient data plate with a stencilled designation (and an optional second line or a hazard stripe)."""
    def draw(im, dc, dh, hm, W, H):
        r = _rng(seed)
        dc.rectangle([0, 0, W, H], fill=bg)
        dc.rectangle([5, 5, W - 5, H - 5], outline=tuple(int(c * 0.55) for c in bg), width=5)
        for x in (H * 0.12, W - H * 0.12):
            for y in (H * 0.14, H - H * 0.14):
                rr = H * 0.045
                dc.ellipse([x - rr, y - rr, x + rr, y + rr], fill=(130, 132, 130), outline=(60, 60, 60), width=2)
                dh.ellipse([x - rr, y - rr, x + rr, y + rr], fill=230)
        if stripe:
            y0, y1 = H * 0.74, H * 0.92
            dc.rectangle([H * 0.25, y0, W - H * 0.25, y1], fill=(224, 170, 30))
            step = H * 0.2
            x = H * 0.25 - step
            while x < W - H * 0.25:
                dc.polygon([(x, y1), (x + step * 0.5, y1), (x + step, y0), (x + step * 0.5, y0)], fill=(26, 26, 26))
                x += step
            dc.rectangle([0, y0, H * 0.25, y1], fill=bg)
            dc.rectangle([W - H * 0.25, y0, W, y1], fill=bg)
        ch = H * (0.36 if sub else 0.46)
        draw_text(dc, text, W * 0.5, H * (0.14 if sub else 0.24), ch, ink, dh=dh, hval=104, anchor="c")
        if sub:
            draw_text(dc, sub, W * 0.5, H * 0.58, H * 0.15, ink, anchor="c")
        for _ in range(40):
            x, y, s = r.uniform(0, W), r.uniform(0, H), r.uniform(2, 6)
            dc.ellipse([x - s, y - s, x + s, y + s], fill=(96, 74, 56))
    return canvas_painter(draw, aspect=aspect, rough=0.5, metal=0.15, h_gain=0.5)


def paint_plot_chart(seed: int = 21) -> Painter:
    """The plotting table's lit plate: the spur's sector chart, range arcs from the battery, the minefield hatched,
    grease-pencil tracks and a last plot nobody wiped."""
    def draw(im, dc, dh, hm, W, H):
        r = _rng(seed)
        dc.rectangle([0, 0, W, H], fill=(14, 30, 34))
        grid = (36, 84, 92)
        for i in range(0, 41):
            x = W * i / 40.0
            dc.line([(x, 0), (x, H)], fill=grid if i % 5 else (54, 120, 128), width=1 if i % 5 else 2)
        for j in range(0, 25):
            y = H * j / 24.0
            dc.line([(0, y), (W, y)], fill=grid if j % 5 else (54, 120, 128), width=1 if j % 5 else 2)
        bx, by = W * 0.30, H * 0.62
        c2 = (120, 220, 226)
        for k in range(1, 7):
            rr = H * 0.13 * k
            dc.arc([bx - rr, by - rr, bx + rr, by + rr], 200, 340, fill=c2, width=2)
            draw_text(dc, str(k * 2), bx + rr * math.cos(math.radians(-25)) + 4, by + rr * math.sin(math.radians(-25)) - 10, H * 0.025, c2)
        # the spur's outline
        pts = [(W * 0.05, H * 0.9), (W * 0.18, H * 0.78), (W * 0.26, H * 0.70), (W * 0.40, H * 0.64), (W * 0.58, H * 0.62), (W * 0.74, H * 0.66), (W * 0.95, H * 0.74)]
        dc.line(pts, fill=(170, 236, 240), width=3)
        pts2 = [(W * 0.05, H * 0.98), (W * 0.20, H * 0.88), (W * 0.42, H * 0.80), (W * 0.60, H * 0.80), (W * 0.95, H * 0.86)]
        dc.line(pts2, fill=(170, 236, 240), width=3)
        # the minefield on the neck: a hatched band
        mf = [(W * 0.56, H * 0.62), (W * 0.74, H * 0.66), (W * 0.74, H * 0.82), (W * 0.56, H * 0.80)]
        dc.polygon(mf, outline=(240, 110, 90))
        for k in range(16):
            x = W * 0.56 + k * W * 0.012
            dc.line([(x, H * 0.62), (x - W * 0.02, H * 0.80)], fill=(220, 96, 80), width=2)
        draw_text(dc, "MF", W * 0.62, H * 0.70, H * 0.04, (250, 140, 120))
        dc.ellipse([bx - 10, by - 10, bx + 10, by + 10], outline=(250, 250, 250), width=3)
        draw_text(dc, "GP", bx - 14, by + 16, H * 0.04, (240, 250, 250))
        # grease-pencil tracks: red chinagraph lines with dashes, arrowheads, a time tick each
        for t in range(4):
            x0, y0 = W * r.uniform(0.55, 0.95), H * r.uniform(0.05, 0.35)
            ang = math.atan2(by - y0, bx - x0) + r.uniform(-0.4, 0.4)
            pts = []
            for s in range(7):
                pts.append((x0 + s * W * 0.04 * math.cos(ang), y0 + s * W * 0.04 * math.sin(ang)))
            for a, b in zip(pts[:-1], pts[1:]):
                dc.line([a, b], fill=(214, 60, 46), width=4)
            for p in pts:
                dc.ellipse([p[0] - 4, p[1] - 4, p[0] + 4, p[1] + 4], fill=(230, 80, 60))
            draw_text(dc, "T%d" % (t + 1), pts[0][0] + 8, pts[0][1] - 26, H * 0.03, (230, 90, 70))
        # smudges where a sleeve dragged the pencil
        sm = Image.new("L", (W, H), 0)
        sd = ImageDraw.Draw(sm)
        for _ in range(8):
            x, y = r.uniform(0, W), r.uniform(0, H)
            sd.ellipse([x - 60, y - 22, x + 60, y + 22], fill=60)
        sm = sm.filter(ImageFilter.GaussianBlur(14))
        im.paste(Image.composite(Image.new("RGB", (W, H), (90, 36, 30)), im, sm), (0, 0))
    return canvas_painter(draw, aspect=2.0 / 1.2, rough=0.08, metal=0.0, h_gain=0.0)


def paint_lamp_grid() -> Painter:
    """Under the plate: the light table's tube grid and diffuser ribs, unlit."""
    def draw(im, dc, dh, hm, W, H):
        dc.rectangle([0, 0, W, H], fill=(196, 200, 196))
        for i in range(8):
            y = H * (i + 0.5) / 8.0
            dc.rounded_rectangle([W * 0.04, y - H * 0.03, W * 0.96, y + H * 0.03], 8, fill=(236, 238, 232), outline=(150, 150, 146), width=2)
            dh.rounded_rectangle([W * 0.04, y - H * 0.03, W * 0.96, y + H * 0.03], 8, fill=220)
            for x in (W * 0.04, W * 0.96):
                dc.rectangle([x - 12, y - H * 0.045, x + 12, y + H * 0.045], fill=(60, 62, 62))
    return canvas_painter(draw, aspect=2.0 / 1.2, rough=0.5, metal=0.0, h_gain=0.8)


def paint_shell_band(seed: int = 9) -> Painter:
    """A projectile's olive body with its yellow HE band and a stencilled lot number, read round the shell (lathe UVs)."""
    def draw(im, dc, dh, hm, W, H):
        dc.rectangle([0, 0, W, H], fill=(76, 84, 58))
        dc.rectangle([0, H * 0.52, W, H * 0.62], fill=(214, 172, 40))
        for k in range(3):
            x = W * (0.1 + 0.33 * k)
            draw_text(dc, "88", x, H * 0.70, H * 0.07, (220, 220, 200))
            draw_text(dc, "HE-4", x, H * 0.80, H * 0.05, (220, 220, 200))
    return canvas_painter(draw, aspect=1.0, rough=0.55, metal=0.05, h_gain=0.2)


# ==============================================================================
# 3. Materials
# ==============================================================================
def lib(name: str, lib_id: str, tint, keep=0.45, rough=0.0, metal=0.0, tile=0.6, res=1024, **kw) -> PBRMatSpec:
    return PBRMatSpec(name, lib_id, tint=tint, keep=keep, rough_bias=rough, metallic=metal, tile_m=tile, out_res=res, **kw)


def plate(name: str, lib_id: str, painter: Painter, metal=0.0, rough=0.0, emissive=None, res=1024) -> PBRMatSpec:
    return PBRMatSpec(name, lib_id, tint=(1.0, 1.0, 1.0), keep=0.25, rough_bias=rough, metallic=metal, wrap_repeat=False,
                      out_res=res, painter=painter, emissive_factor=emissive)


def build_materials() -> Dict[str, PBRMatSpec]:
    m: Dict[str, PBRMatSpec] = {}
    for spec in (
        # Ancient alloys and paints
        lib("alloy_white", "metal.ancient.white", (0.84, 0.85, 0.82), keep=0.70, rough=0.04, metal=0.22, tile=1.1),
        lib("ceramic_white", "cyber.ceramic.surgical", (0.86, 0.86, 0.83), keep=0.75, rough=0.06, metal=0.0, tile=0.9),
        lib("panel_grey", "metal.painted.chipped", (0.48, 0.51, 0.50), keep=0.28, rough=0.02, metal=0.20, tile=1.4),
        lib("olive_paint", "metal.painted.chipped", (0.30, 0.34, 0.25), keep=0.30, rough=0.04, metal=0.18, tile=1.4),
        lib("dark_steel", "metal.titanium", (0.20, 0.21, 0.23), keep=0.55, rough=0.04, metal=0.80, tile=0.7),
        lib("steel", "metal.steel.brushed", (0.52, 0.54, 0.56), keep=0.30, rough=0.0, metal=0.90, tile=0.6),
        lib("rust", "metal.rust.plate", (0.42, 0.26, 0.17), keep=0.75, rough=0.06, metal=0.45, tile=0.9),
        lib("iron_pitted", "metal.iron.pitted", (0.30, 0.28, 0.27), keep=0.65, rough=0.04, metal=0.70, tile=0.6),
        lib("hazard", "cyber.stripe.hazard", (1.0, 1.0, 1.0), keep=1.0, rough=0.02, metal=0.05, tile=0.55),
        lib("rubber", "rubber.tyre", (0.07, 0.07, 0.075), keep=0.35, rough=0.04, metal=0.0, tile=0.5),
        lib("cable_bundle", "cyber.cable.bundle", (0.10, 0.10, 0.11), keep=0.85, rough=0.0, metal=0.05, tile=0.25),
        lib("plastic_dark", "plastic.moulded", (0.11, 0.115, 0.12), keep=0.35, rough=-0.02, metal=0.0, tile=0.5),
        lib("concrete", "concrete.ancient", (0.58, 0.58, 0.56), keep=0.75, rough=0.04, metal=0.0, tile=1.2),
        lib("brass", "metal.brass.burnished", (0.74, 0.56, 0.28), keep=0.18, rough=0.06, metal=0.92, tile=0.8),
        lib("brass_tarnish", "metal.bronze.cast", (0.46, 0.36, 0.18), keep=0.30, rough=0.12, metal=0.85, tile=0.5),
        lib("copper", "metal.copper.weathered.streaked", (0.62, 0.38, 0.24), keep=0.65, rough=0.0, metal=0.85, tile=0.4),
        # the dead and their kit
        lib("canvas", "cloth.canvas.duck.army", (0.36, 0.34, 0.22), keep=0.30, rough=0.04, tile=0.6),
        lib("canvas_faded", "cloth.weave.canvas", (0.42, 0.38, 0.28), keep=0.30, rough=0.06, tile=0.5),
        lib("leather", "hide.leather033c", (0.22, 0.15, 0.10), keep=0.30, rough=0.06, tile=0.5),
        lib("bone", "organic.bone", (0.56, 0.49, 0.36), keep=0.22, rough=0.22, tile=0.30),
        lib("rope", "fibre.rope.twist", (0.62, 0.52, 0.36), keep=0.75, rough=0.02, tile=0.20),
        lib("wood", "wood.reclaimed", (0.38, 0.28, 0.18), keep=0.32, rough=0.04, tile=0.7),
        lib("rag_white", "cloth.canvas", (0.80, 0.78, 0.70), keep=0.30, rough=0.04, tile=0.35),
        lib("rag_red", "cloth.canvas", (0.58, 0.10, 0.07), keep=0.22, rough=0.04, tile=0.35),
        lib("dirt", "ground.dirt", (0.40, 0.34, 0.27), keep=0.80, rough=0.04, tile=0.8),
        # glass and lamps
        lib("glass_dark", "glass.clear", (0.04, 0.05, 0.05), keep=0.15, rough=-0.35, metal=0.10, tile=0.5),
        lib("lens_red", "glass.clear", (0.36, 0.05, 0.04), keep=0.15, rough=-0.30, metal=0.0, tile=0.3),
        lib("lens_amber", "glass.clear", (0.42, 0.26, 0.05), keep=0.15, rough=-0.30, metal=0.0, tile=0.3),
        lib("lens_green", "glass.clear", (0.06, 0.26, 0.10), keep=0.15, rough=-0.30, metal=0.0, tile=0.3),
        lib("glow_cyan", "glass.moonglass", (0.40, 0.95, 1.0), keep=0.20, rough=-0.2, tile=0.3, emissive_factor=[0.5, 2.2, 2.6]),
        lib("glow_amber", "glass.moonglass", (1.0, 0.66, 0.20), keep=0.20, rough=-0.2, tile=0.3, emissive_factor=[2.6, 1.5, 0.3]),
        lib("glow_green", "glass.moonglass", (0.45, 1.0, 0.55), keep=0.20, rough=-0.2, tile=0.3, emissive_factor=[0.6, 2.6, 0.8]),
        lib("glow_red", "glass.moonglass", (1.0, 0.30, 0.22), keep=0.20, rough=-0.2, tile=0.3, emissive_factor=[2.6, 0.5, 0.3]),
    ):
        m[spec.name] = spec
    # emissive spec: PBRMatSpec takes emissive_factor
    for nm in ("glow_cyan", "glow_amber", "glow_green", "glow_red"):
        pass
    for spec in (
        plate("scr_radar", "glass.clear", paint_radar_screen(), emissive=[1.6, 1.6, 1.6]),
        plate("scr_dead", "glass.clear", paint_dead_screen(3)),
        plate("scr_dead_b", "glass.clear", paint_dead_screen(8)),
        plate("scr_crack", "glass.clear", paint_dead_screen(5, cracked=True)),
        plate("scr_crack_b", "glass.clear", paint_dead_screen(13, cracked=True)),
        plate("face_toggles", "metal.painted.chipped", paint_faceplate("toggles", "DRV-2"), metal=0.1),
        plate("face_knobs", "metal.painted.chipped", paint_faceplate("knobs", "RCV-2"), metal=0.1),
        plate("face_fire", "metal.painted.chipped", paint_faceplate("fire", "FC-2"), metal=0.1),
        plate("chart_plot", "glass.clear", paint_plot_chart(), emissive=[0.55, 0.55, 0.55]),
        plate("chart_unlit", "glass.clear", paint_plot_chart()),
        plate("lamp_grid", "plastic.moulded", paint_lamp_grid()),
        plate("shell_body", "metal.painted.chipped", paint_shell_band(), metal=0.05),
        plate("pl_warning", "metal.painted.chipped", paint_placard("warning", 5)),
        plate("pl_lightning", "metal.painted.chipped", paint_placard("lightning", 6)),
        plate("pl_fall", "metal.painted.chipped", paint_placard("fall", 7)),
        plate("pl_beam", "metal.painted.chipped", paint_placard("beam", 8)),
        plate("pl_air", "metal.painted.chipped", paint_placard("air", 9)),
        plate("pl_mines", "metal.painted.chipped", paint_placard("mines", 10)),
        plate("st_fc2", "metal.ancient.white", paint_stencil_plate("FC-2", "", aspect=4.0)),
        plate("scr_burst", "glass.clear", paint_burst_screen()),
        plate("st_mag", "metal.ancient.white", paint_stencil_plate("MAG 2", "H-88", aspect=2.0, stripe=True)),
        plate("st_rack", "metal.ancient.white", paint_stencil_plate("88 HE", "21", aspect=3.0)),
        plate("st_wasp", "metal.ancient.white", paint_stencil_plate("W-3", "C-3", aspect=2.0, bg=(212, 214, 208))),
        plate("st_mender", "metal.ancient.white", paint_stencil_plate("MND-1", "D-1", aspect=2.2)),
        plate("st_hopper", "metal.painted.chipped", paint_stencil_plate("SG-1", "F-1", aspect=2.2, bg=(78, 86, 62), ink=(226, 222, 200), stripe=True)),
        plate("st_drum", "metal.ancient.white", paint_stencil_plate("CBL 400", "", aspect=2.6)),
        plate("st_bin", "plastic.moulded", paint_stencil_plate("PRT-6", "", aspect=2.4, bg=(196, 128, 36))),
    ):
        m[spec.name] = spec
    return m


# ==============================================================================
# 4. Geometry helpers
# ==============================================================================
def mark(mb: MultiMatMeshBuilder) -> Dict[str, int]:
    """A checkpoint: everything added after it can be moved as one part (`xform_since`)."""
    return {k: len(v) for k, v in mb._pos.items()}


def xform_since(mb: MultiMatMeshBuilder, mk: Dict[str, int], R: Optional[np.ndarray] = None, t: Sequence[float] = (0.0, 0.0, 0.0)) -> None:
    tv = np.asarray(t, dtype=np.float32)
    for k in mb._pos:
        s = mk.get(k, 0)
        for i in range(s, len(mb._pos[k])):
            p, n = mb._pos[k][i], mb._nrm[k][i]
            if R is not None:
                p = p @ R.T
                n = n @ R.T
            nl = np.linalg.norm(n, axis=-1, keepdims=True)
            mb._pos[k][i] = (p + tv).astype(np.float32)
            mb._nrm[k][i] = (n / np.maximum(nl, 1e-8)).astype(np.float32)


def bounds(mb: MultiMatMeshBuilder, mk: Optional[Dict[str, int]] = None) -> Tuple[np.ndarray, np.ndarray]:
    pts = []
    for k in mb._pos:
        s = 0 if mk is None else mk.get(k, 0)
        pts.extend(mb._pos[k][s:])
    allp = np.vstack(pts)
    return allp.min(axis=0), allp.max(axis=0)


def ground(mb: MultiMatMeshBuilder) -> None:
    """Seat the whole piece on y = 0."""
    lo, _ = bounds(mb)
    xform_since(mb, {}, None, (0.0, -float(lo[1]), 0.0))


def rbox_solid(sx: float, sy: float, sz: float, r: float, seg: int = 6):
    """A rounded box (hull of eight corner spheres) as a manifold, centred."""
    import manifold3d as m3d
    r = min(r, 0.49 * min(sx, sy, sz))
    pts = []
    for ix in (-1, 1):
        for iy in (-1, 1):
            for iz in (-1, 1):
                c = (ix * (sx / 2 - r), iy * (sy / 2 - r), iz * (sz / 2 - r))
                for a in range(seg):
                    for b in range(seg // 2 + 1):
                        th, ph = TAU * a / seg, math.pi * (b / (seg // 2) - 0.5)
                        pts.append((c[0] + r * math.cos(ph) * math.cos(th), c[1] + r * math.sin(ph), c[2] + r * math.cos(ph) * math.sin(th)))
    return m3d.Manifold.hull_points(pts)


def rbox(mb: MultiMatMeshBuilder, reg: str, size: Vec3, r: float, center: Vec3 = (0, 0, 0), rot=None, seg: int = 8) -> None:
    mb.add_manifold(reg, rbox_solid(size[0], size[1], size[2], r, seg), sharp_angle=40.0, rot=rot, offset=center)


def profile_x(mb: MultiMatMeshBuilder, reg: str, poly_zy: List[Tuple[float, float]], x0: float, x1: float,
              round_r: float = 0.0, holes: Optional[List[List[Tuple[float, float]]]] = None) -> None:
    """Extrude a side profile drawn in (z, y) from x0 to x1 (a console's cheek, a rack's gusset)."""
    import manifold3d as m3d
    polys = [[(float(z), float(y)) for z, y in poly_zy]]
    cs = m3d.CrossSection(polys)
    if round_r > 0:
        cs = cs.offset(-round_r, m3d.JoinType.Round).offset(round_r, m3d.JoinType.Round)
    if holes:
        for hpoly in holes:
            cs = cs - m3d.CrossSection([[(float(z), float(y)) for z, y in hpoly]])
    # extrude along +Z of the section's plane; section x=z_world, y=y_world; then turn so extrusion runs along world x
    sol = cs.extrude(x1 - x0)
    # section coords (u=z_w, v=y_w, w=x_w - x0) -> world (x=w+x0, y=v, z=u)
    R = np.array([[0, 0, 1], [0, 1, 0], [1, 0, 0]], dtype=np.float32)
    mb.add_manifold(reg, sol, sharp_angle=40.0, rot=R, offset=(x0, 0.0, 0.0))


def profile_z(mb: MultiMatMeshBuilder, reg: str, poly_xy: List[Tuple[float, float]], z0: float, z1: float, round_r: float = 0.0,
              holes: Optional[List[List[Tuple[float, float]]]] = None, rot=None, offset: Vec3 = (0, 0, 0)) -> None:
    """Extrude a front profile drawn in (x, y) from z0 to z1 (a wrench's outline, a flange with holes)."""
    import manifold3d as m3d
    cs = m3d.CrossSection([[(float(x), float(y)) for x, y in poly_xy]])
    if round_r > 0:
        cs = cs.offset(-round_r, m3d.JoinType.Round).offset(round_r, m3d.JoinType.Round)
    if holes:
        for hpoly in holes:
            cs = cs - m3d.CrossSection([[(float(x), float(y)) for x, y in hpoly]])
    sol = cs.extrude(z1 - z0).translate([0.0, 0.0, z0])
    mb.add_manifold(reg, sol, sharp_angle=40.0, rot=rot, offset=offset)


def circle_pts(cx: float, cy: float, r: float, n: int = 20) -> List[Tuple[float, float]]:
    return [(cx + r * math.cos(TAU * k / n), cy + r * math.sin(TAU * k / n)) for k in range(n)]


def cyl_along(mb: MultiMatMeshBuilder, reg: str, p: Vec3, d: Vec3, r: float, h: float, n: int = 16, r_top: Optional[float] = None) -> None:
    """A cylinder of height h starting at p along direction d."""
    dv = np.asarray(d, dtype=np.float32)
    dv = dv / max(float(np.linalg.norm(dv)), 1e-6)
    c = np.asarray(p, dtype=np.float32) + dv * (h * 0.5)
    mb.add_cylinder(reg, r, r if r_top is None else r_top, h, n_seg=n, center=tuple(c), rot=basis_from_dir(dv))


def lathe_along(mb: MultiMatMeshBuilder, reg: str, prof: List[Tuple[float, float]], p: Vec3, d: Vec3, n: int = 18, smooth: bool = True) -> None:
    """A lathe (radius, axial) whose axis starts at p and runs along d."""
    dv = np.asarray(d, dtype=np.float32)
    dv = dv / max(float(np.linalg.norm(dv)), 1e-6)
    mb.add_lathe(reg, prof, n_seg=n, rot=basis_from_dir(dv), offset=p, smooth_radial=smooth)


def bolt_heads(mb: MultiMatMeshBuilder, reg: str, pts: List[Vec3], normal: Vec3, r: float = 0.008, h: float = 0.006, hexa: bool = True) -> None:
    for p in pts:
        lathe_along(mb, reg, [(0.0, 0.0), (r, 0.0), (r, h * 0.7), (r * 0.7, h), (0.0, h)], p, normal, n=6 if hexa else 10, smooth=not hexa)


def smooth_path(pts: List[Vec3], sub: int = 4) -> List[Vec3]:
    """Catmull-Rom through pts (a cable's lie)."""
    P = [np.asarray(p, dtype=np.float32) for p in pts]
    if len(P) < 3:
        return [tuple(p) for p in P]
    P = [P[0] + (P[0] - P[1])] + P + [P[-1] + (P[-1] - P[-2])]
    out = []
    for i in range(1, len(P) - 2):
        p0, p1, p2, p3 = P[i - 1], P[i], P[i + 1], P[i + 2]
        for s in range(sub):
            t = s / sub
            t2, t3 = t * t, t * t * t
            q = 0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2 + (-p0 + 3 * p1 - 3 * p2 + p3) * t3)
            out.append(tuple(float(c) for c in q))
    out.append(tuple(float(c) for c in P[-2]))
    return out


def cable(mb: MultiMatMeshBuilder, reg: str, pts: List[Vec3], r: float, sub: int = 4, n: int = 8) -> None:
    sp = [(x, max(y, r), z) for x, y, z in smooth_path(pts, sub)]   # never through the floor
    for i in range(len(sp) - 1):
        mb.add_tube_between(reg, sp[i], sp[i + 1], r, r, n_seg=n, caps=(i == 0 or i == len(sp) - 2))
    # joint balls hide the elbows between straight segments
    for p in sp[1:-1]:
        mb.add_sphere(reg, r, center=p, n_seg=n, n_rings=4)


def panel_decal(mb: MultiMatMeshBuilder, reg: str, w: float, h: float, center: Vec3, normal: str = "+z") -> None:
    """A flat painted plate facing an axis, 1.5 mm proud of the face it sits on (the caller passes the face's point)."""
    rots = {"+z": None, "-z": rot_y(math.pi), "+x": rot_y(math.pi / 2), "-x": rot_y(-math.pi / 2), "+y": rot_x(-math.pi / 2)}
    off = {"+z": (0, 0, 0.0015), "-z": (0, 0, -0.0015), "+x": (0.0015, 0, 0), "-x": (-0.0015, 0, 0), "+y": (0, 0.0015, 0)}[normal]
    c = (center[0] + off[0], center[1] + off[1], center[2] + off[2])
    mb.add_quad_panel(reg, w, h, c, rot=rots[normal])


def louvre(mb: MultiMatMeshBuilder, reg_frame: str, reg_slat: str, w: float, h: float, center: Vec3, n: int = 6, depth: float = 0.02) -> None:
    """A front-facing louvred vent: a frame and n angled slats over a dark cavity."""
    cx, cy, cz = center
    t = 0.014
    mb.add_box(reg_frame, (w, t, depth), (cx, cy + h / 2 - t / 2, cz))
    mb.add_box(reg_frame, (w, t, depth), (cx, cy - h / 2 + t / 2, cz))
    mb.add_box(reg_frame, (t, h, depth), (cx - w / 2 + t / 2, cy, cz))
    mb.add_box(reg_frame, (t, h, depth), (cx + w / 2 - t / 2, cy, cz))
    mb.add_box("plastic_dark", (w - 2 * t, h - 2 * t, 0.004), (cx, cy, cz - depth / 2 + 0.002))
    for i in range(n):
        y = cy - h / 2 + t + (i + 0.5) * (h - 2 * t) / n
        mb.add_box(reg_slat, (w - 2 * t, 0.006, (h - 2 * t) / n * 1.3), (cx, y, cz - 0.002), rot=rot_x(-0.75))


def d_handle(mb: MultiMatMeshBuilder, reg: str, center: Vec3, span: float = 0.12, stand: float = 0.035, r: float = 0.007, axis: str = "x") -> None:
    """A D pull handle standing off a front (+z) face."""
    cx, cy, cz = center
    if axis == "x":
        a, b = (cx - span / 2, cy, cz), (cx + span / 2, cy, cz)
    else:
        a, b = (cx, cy - span / 2, cz), (cx, cy + span / 2, cz)
    pts = [a, (a[0], a[1], cz + stand), (b[0], b[1], cz + stand), b]
    cable(mb, reg, pts, r, sub=3, n=8)


def ribbon(mb: MultiMatMeshBuilder, reg: str, pts: List[Vec3], widths: Sequence[float], side: Vec3 = (0.0, 0.0, 1.0),
           thick: float = 0.003) -> None:
    """A continuous cloth strip (a rag's tail, a torn coat flap): a centreline, its width at each point, the strip's
    across-direction hint; two faces `thick` apart so it reads from either side, edges closed."""
    P = np.asarray(pts, dtype=np.float32)
    n = len(P)
    sv = np.asarray(side, dtype=np.float32)
    tang = np.gradient(P, axis=0)
    tang /= np.maximum(np.linalg.norm(tang, axis=1, keepdims=True), 1e-6)
    across = sv[None, :] - tang * np.einsum("ij,j->i", tang, sv)[:, None]
    across /= np.maximum(np.linalg.norm(across, axis=1, keepdims=True), 1e-6)
    nrm = np.cross(tang, across)
    nrm /= np.maximum(np.linalg.norm(nrm, axis=1, keepdims=True), 1e-6)
    w = np.asarray(widths, dtype=np.float32)[:, None] * 0.5
    L = np.concatenate([[0.0], np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]).astype(np.float32)
    spec = mb._spec(reg)
    tile = max(spec.tile_m, 0.05)
    for sgn in (1.0, -1.0):
        off = nrm * (thick * 0.5 * sgn)
        a = P - across * w + off
        b = P + across * w + off
        pos = np.vstack([a, b])
        nn = np.vstack([nrm * sgn, nrm * sgn])
        uv = np.vstack([np.column_stack([np.zeros(n), L / tile]), np.column_stack([np.full(n, float(w.max() * 2 / tile)), L / tile])]).astype(np.float32)
        k = np.arange(n - 1, dtype=np.uint32)
        if sgn > 0:
            idx = np.column_stack([k, k + n, k + n + 1, k, k + n + 1, k + 1]).reshape(-1)
        else:
            idx = np.column_stack([k, k + n + 1, k + n, k, k + 1, k + n + 1]).reshape(-1)
        mb.add_raw(reg, pos, nn, uv, idx)
