#!/usr/bin/env python3
"""
godot/tools/_vothic_script_svg.py
Canonical rasterizer for the redrawn 33-letter Vothic alphabet (commit 403e956c6 in `lore/tongues-of-krator.html`)
and the 28-letter Shumari blade-alphabet (for Driyan / Suton-Qappu bilingual truce stelae).

Redrawn Vothic (60 x 86 cell, x-height 28, baseline 60, ascender 4, descender 86):
  - Round curling Georgian-style vowels (`a, e, i, o, u, ï`)
  - Lozenge-broken consonant bowls, spiral ascenders (`SP`), stem blade-cuts (`CUT`), swept-horn feet (`HO`)
  - Joined Latin pairs (`ch`, `tz`), long-s (`sh`), raised gold breath-thorn (`thon`), barred `dh`, root-tailed `ng`/`rh`
  - 45-degree broad-nib calligraphic stroke (`NIB = 7, STEP = 0.62`) + diamond full-stop (`◆`).
"""
from __future__ import annotations

import math
import re
from typing import Dict, List, Optional, Tuple

import numpy as np
from PIL import Image, ImageDraw


def _t_mark(x: float, y: float) -> str:
    return f"M{x} {y} l7 -11 l5 7"


def _sp(x: float) -> str:
    return f"M{x} 22 L{x} 12 Q{x} 2 {x+8} 3 Q{x+15} 6 {x+12} 13 Q{x+9} 17 {x+5} 13"


def _cut(x: float, y: float) -> str:
    return f"M{x-7} {y+5} L{x+7} {y-5}"


def _ho(x: float, y: float, d: int) -> str:
    return f"M{x} {y} Q{x+2*d} {y+8} {x+11*d} {y+5}"


_B: Dict[str, str] = {
    "ch": "M36 32 L22 30 L10 44 L22 60 L36 55" + _sp(40) + "M40 22 L40 58 M40 42 L50 32 L56 42 L56 58" + _ho(56, 58, 1) + _cut(40, 30),
    "d":  "M40 36 L26 30 L12 44 L26 60 L40 54" + _sp(40) + "M40 22 L40 58" + _ho(40, 58, 1) + _cut(40, 28),
    "k":  _sp(12) + "M12 22 L12 58" + _ho(12, 58, -1) + "M46 26 L30 38 L14 46 L30 50 L44 62" + _cut(12, 30),
    "l":  _sp(24) + "M24 22 L24 50 L34 60 L48 52" + _cut(24, 36),
    "n":  "M6 30 L12 34 L12 58" + _ho(12, 58, -1) + "M12 42 L24 30 L38 34 L42 46 L42 58" + _ho(42, 58, 1) + _cut(42, 46),
    "p":  "M6 30 L14 34 L14 76 Q14 88 4 84 Q0 80 6 76 M14 40 L30 30 L44 44 L30 58 L14 52" + _cut(14, 68),
    "r":  "M6 30 L14 34 L14 58" + _ho(14, 58, -1) + "M14 44 L28 30 L44 34 L52 28" + _cut(14, 46),
    "t":  "M24 12 L24 52 L34 60 L48 54 M8 30 L44 30 L50 24 M8 30 L4 36" + _cut(24, 44),
    "tz": "M16 12 L16 52 L24 60 M6 30 L46 30 L22 60 L50 60 L56 52 M6 30 L2 36 M30 45 L42 45",
}

# Exact 33 redrawn Vothic letters: key -> (ink_path, gold_mark_path)
VOTHIC_GLYPHS: Dict[str, Tuple[str, Optional[str]]] = {
    "a":   ("M44 38 Q36 26 24 30 Q12 36 14 48 Q16 60 28 60 Q38 60 44 48 L44 30 Q44 20 52 20 Q58 22 54 28 M44 48 L44 56 Q46 64 56 62", None),
    "b":   (_sp(14) + "M14 22 L14 58 M14 40 L30 30 L44 44 L30 60 L14 56" + _cut(14, 26), None),
    "ch":  (_B["ch"], None),
    "chh": (_B["ch"], _t_mark(50, 18)),
    "d":   (_B["d"], None),
    "dh":  (_B["d"], "M30 20 L56 11"),
    "e":   ("M12 46 L46 42 Q44 26 28 29 Q12 33 14 48 Q18 62 32 60 Q42 58 46 52 Q50 48 54 52 M46 42 Q54 40 52 34 Q48 30 44 34", None),
    "g":   ("M42 36 L28 30 L14 42 L26 56 L42 50 M42 30 L42 74 Q42 88 28 86 Q16 84 18 74 Q22 66 30 72" + _cut(42, 64), None),
    "h":   (_sp(12) + "M12 22 L12 58" + _ho(12, 58, -1) + "M12 44 L24 30 L38 34 L42 46 L42 58" + _ho(42, 58, 1) + _cut(12, 30), None),
    "hl":  (_B["l"], _t_mark(40, 22)),
    "i":   ("M20 32 Q30 26 30 38 L30 52 Q30 62 40 58 M26 14 L31 8 L36 14 L31 20 Z", None),
    "k":   (_B["k"], None),
    "kh":  (_B["k"], _t_mark(28, 22)),
    "l":   (_B["l"], None),
    "m":   ("M2 30 L8 34 L8 58" + _ho(8, 58, -1) + "M8 42 L18 30 L28 36 L28 58 M28 42 L38 30 L48 36 L48 58" + _ho(48, 58, 1) + _cut(28, 48), None),
    "n":   (_B["n"], None),
    "ng":  (_B["n"], "M42 62 L42 76 Q42 88 32 86 Q26 84 28 78"),
    "o":   ("M30 29 Q12 30 14 46 Q16 60 30 60 Q44 60 46 46 Q48 30 30 29 M30 29 Q30 16 40 14 Q46 14 44 20", None),
    "p":   (_B["p"], None),
    "ph":  (_B["p"], _t_mark(44, 20)),
    "r":   (_B["r"], None),
    "rh":  (_B["r"], "M14 64 L14 76 Q14 88 24 86 Q30 84 28 78"),
    "s":   ("M46 32 L30 28 L16 38 L42 48 L30 60 L12 56 L6 60 M46 32 L52 26" + _cut(29, 43), None),
    "sh":  ("M48 14 Q46 2 36 4 Q26 8 28 22 L30 74 Q30 88 18 86 Q10 84 12 78 Q16 72 22 78 M16 36 L44 36 L50 31", None),
    "t":   (_B["t"], None),
    "th":  (_B["t"], _t_mark(30, 14)),
    "tz":  (_B["tz"], None),
    "tzh": (_B["tz"], _t_mark(44, 18)),
    "u":   ("M6 30 Q14 28 14 38 L14 48 Q16 60 28 60 Q40 60 40 48 L40 30 Q40 22 48 24 M40 48 L40 56 Q42 64 52 62", None),
    "ï":   ("M20 32 Q30 26 30 38 L30 52 Q30 62 40 58 M20 20 L25 12 M40 20 L35 12", None),
    "v":   ("M4 26 L10 32 L30 62 L50 32 Q54 24 46 22 Q40 22 42 30" + _cut(20, 46), None),
    "y":   ("M4 26 L10 32 L30 56 M52 26 L48 32 L24 78 Q18 90 8 84 Q2 80 8 74", None),
    "z":   ("M8 30 L46 30 L14 60 L52 60 M18 45 L42 45 M8 30 L4 36 M46 30 L52 24 M52 60 L56 66", None),
}

VOTHIC_KEYS_SORTED: List[str] = sorted(VOTHIC_GLYPHS.keys(), key=len, reverse=True)

# 28-letter Shumari blade-alphabet (for Driyan / Suton-Qappu bilingual truce stelae)
def _sh_thorn(x: float, y: float) -> str:
    return f"M{x} {y} L{x+6} {y-10} L{x+12} {y-2}"

_SH_LONG = "M44 10 L52 6 L48 22"

SHUMARI_GLYPHS: Dict[str, Tuple[str, str, str]] = {
    "a": ("M16 58 L28 16 L44 16 L38 58 M21 38 L40 38", "", ""),
    "ā": ("M16 58 L28 16 L44 16 L38 58 M21 38 L40 38", _SH_LONG, ""),
    "e": ("M16 18 L44 18 L38 36 L20 36 L16 58 L44 58", "", ""),
    "ē": ("M16 18 L44 18 L38 36 L20 36 L16 58 L44 58", _SH_LONG, ""),
    "i": ("M24 18 L34 14 L28 58 L20 62", "", ""),
    "ī": ("M24 18 L34 14 L28 58 L20 62", _SH_LONG, ""),
    "o": ("M18 20 L42 16 L44 54 L16 58 Z", "", ""),
    "ō": ("M18 20 L42 16 L44 54 L16 58 Z", _SH_LONG, ""),
    "u": ("M16 16 L24 14 L20 56 L42 54 L44 16", "", ""),
    "ū": ("M16 16 L24 14 L20 56 L42 54 L44 16", _SH_LONG, ""),
    "p": ("M18 62 L22 14 L44 18 L38 38 L20 38", "", ""),
    "b": ("M18 62 L22 14 L44 18 L38 38 L20 38", "", "M12 48 L46 48"),
    "t": ("M12 16 L48 14 M30 15 L26 60 L18 64", "", ""),
    "ṭ": ("M12 16 L48 14 M30 15 L26 60 L18 64", _sh_thorn(26, 13), ""),
    "d": ("M12 16 L48 14 M30 15 L26 60 L18 64", "", "M16 38 L44 38"),
    "k": ("M18 14 L24 12 L20 60 M44 18 L22 38 L44 58", "", ""),
    "q": ("M18 14 L24 12 L20 60 M44 18 L22 38 L44 58", _sh_thorn(22, 12), ""),
    "g": ("M18 14 L24 12 L20 60 M44 18 L22 38 L44 58", "", "M12 38 L48 38"),
    "s": ("M42 16 L18 20 L40 40 L16 56 L24 60", "", ""),
    "ṣ": ("M42 16 L18 20 L40 40 L16 56 L24 60", _sh_thorn(24, 14), ""),
    "z": ("M42 16 L18 20 L40 40 L16 56 L24 60", "", "M14 38 L46 38"),
    "š": ("M16 18 L30 14 L26 58 M42 20 L28 38 L46 56", _sh_thorn(24, 12), ""),
    "č": ("M16 18 L30 14 L26 58 M42 20 L28 38 L46 56", "", "M14 38 L46 38"),
    "j": ("M20 16 L42 16 L36 56 L18 58", _sh_thorn(24, 13), "M14 36 L46 36"),
    "ḫ": ("M16 14 L22 12 L18 58 M42 14 L38 58 M19 36 L40 34", _sh_thorn(24, 12), ""),
    "m": ("M14 58 L18 16 L30 38 L42 16 L46 58", "", ""),
    "n": ("M16 58 L20 16 L40 54 L44 14", "", ""),
    "r": ("M18 60 L22 14 L42 18 L34 36 L44 58", "", ""),
    "w": ("M12 16 L22 58 L30 30 L38 58 L48 16", "", ""),
    "y": ("M16 16 L30 36 L44 16 M30 36 L26 60", "", ""),
    "ʾ": ("M28 14 L36 10 L30 32", "", ""),
}
SHUMARI_FALLBACK = {"h": "ḫ", "l": "r", "'": "ʾ", "f": "p", "v": "b"}

_SVG_TOK_RE = re.compile(r"[MLQZmlqz]|[-+]?(?:\d+\.?\d*|\.\d+)")


def parse_svg_polylines(path_str: str, q_steps: int = 8) -> List[List[Tuple[float, float]]]:
    """Parses SVG `M/L/l/Q/Z` commands into crisp polyline point lists."""
    if not path_str:
        return []
    toks = _SVG_TOK_RE.findall(path_str)
    polylines: List[List[Tuple[float, float]]] = []
    cur_line: List[Tuple[float, float]] = []
    cx, cy = 0.0, 0.0
    sx, sy = 0.0, 0.0
    cmd = "M"
    i = 0
    while i < len(toks):
        t = toks[i]
        if t in ("M", "L", "Q", "Z", "m", "l", "q", "z"):
            cmd = t
            i += 1
            if cmd in ("Z", "z"):
                if cur_line:
                    cur_line.append((sx, sy))
                cx, cy = sx, sy
            continue
        if cmd in ("M", "m"):
            nx, ny = float(toks[i]), float(toks[i + 1])
            if cmd == "m":
                nx += cx
                ny += cy
            if cur_line and len(cur_line) >= 2:
                polylines.append(cur_line)
            cx, cy = nx, ny
            sx, sy = cx, cy
            cur_line = [(cx, cy)]
            cmd = "L" if cmd == "M" else "l"
            i += 2
        elif cmd in ("L", "l"):
            nx, ny = float(toks[i]), float(toks[i + 1])
            if cmd == "l":
                nx += cx
                ny += cy
            cx, cy = nx, ny
            cur_line.append((cx, cy))
            i += 2
        elif cmd in ("Q", "q"):
            qx, qy = float(toks[i]), float(toks[i + 1])
            ex, ey = float(toks[i + 2]), float(toks[i + 3])
            if cmd == "q":
                qx += cx; qy += cy; ex += cx; ey += cy
            p0x, p0y = cx, cy
            for s in range(1, q_steps + 1):
                u = s / float(q_steps)
                om = 1.0 - u
                px = om * om * p0x + 2.0 * om * u * qx + u * u * ex
                py = om * om * p0y + 2.0 * om * u * qy + u * u * ey
                cur_line.append((px, py))
            cx, cy = ex, ey
            i += 4
        else:
            i += 1
    if cur_line and len(cur_line) >= 2:
        polylines.append(cur_line)
    return polylines


def tokenize_vothic(text: str) -> List[List[Tuple[str, str]]]:
    """Tokenizes romanized Vothic text into words of `('g', key)` or `('p', punct)`."""
    s = (
        text.lower()
        .replace("ɨ", "ï")
        .replace("’", "'")
        .replace("‘", "'")
        .replace("c", "k")
        .replace("f", "v")
        .replace("w", "v")
        .replace("j", "y")
        .replace("q", "k")
        .replace("x", "tz")
    )
    words: List[List[Tuple[str, str]]] = []
    cur: List[Tuple[str, str]] = []
    i = 0
    while i < len(s):
        ch = s[i]
        if ch.isspace() or ch == "-":
            if cur:
                words.append(cur)
                cur = []
            i += 1
            continue
        if ch in ("'", ".", ","):
            cur.append(("p", ch))
            i += 1
            continue
        hit = None
        for k in VOTHIC_KEYS_SORTED:
            if s.startswith(k, i):
                hit = k
                break
        if hit is not None:
            cur.append(("g", hit))
            i += len(hit)
        else:
            i += 1
    if cur:
        words.append(cur)
    return words


def draw_vothic_line_pil(
    draw: ImageDraw.ImageDraw,
    h_draw: Optional[ImageDraw.ImageDraw],
    text: str,
    box: Tuple[float, float, float, float],
    ink_rgb: Tuple[int, int, int] = (234, 227, 215),
    mark_rgb: Tuple[int, int, int] = (237, 185, 72),
    h_val: int = 220,
) -> None:
    """Draws centered redrawn-33 Vothic calligraphic script inside `box = (x0, y0, x1, y1)` on a PIL Image."""
    words = tokenize_vothic(text)
    if not words:
        return
    total_units = 0.0
    for wi, w in enumerate(words):
        if wi > 0:
            total_units += 28.0
        for kind, val in w:
            total_units += 26.0 if kind == "p" else 62.0
    x0, y0, x1, y1 = box
    avail_w = max(16.0, x1 - x0)
    avail_h = max(16.0, y1 - y0)
    sc = min(avail_w / max(total_units, 1.0), avail_h / 92.0)
    cur_x = x0 + 0.5 * (avail_w - total_units * sc)
    cur_y = y0 + 0.5 * (avail_h - 92.0 * sc)
    lw = max(1, int(round(2.4 * sc)))

    def _nib_stroke(path_s: str, ox: float, oy: float, col: Tuple[int, int, int]) -> None:
        polys = parse_svg_polylines(path_s)
        for nib_i in (0, 2, 4, 6):
            dx = nib_i * 0.62 * sc
            dy = -nib_i * 0.62 * sc
            for pl in polys:
                pts = [(ox + px * sc + dx, oy + py * sc + dy) for px, py in pl]
                draw.line(pts, fill=col, width=lw, joint="curve")
                if h_draw is not None:
                    h_draw.line(pts, fill=h_val, width=lw)

    for wi, w in enumerate(words):
        if wi > 0:
            cur_x += 28.0 * sc
        for kind, val in w:
            if kind == "p":
                if val == ".":
                    pts = [(cur_x + px * sc * 0.42, cur_y + py * sc) for px, py in [(30, 44), (38, 52), (30, 60), (22, 52)]]
                    draw.polygon(pts, fill=mark_rgb)
                    if h_draw is not None:
                        h_draw.polygon(pts, fill=h_val)
                elif val == "'":
                    _nib_stroke("M12 52 L20 40", cur_x, cur_y, mark_rgb)
                else:
                    _nib_stroke("M14 50 L10 62", cur_x, cur_y, ink_rgb)
                cur_x += 26.0 * sc
            else:
                ink_p, mrk_p = VOTHIC_GLYPHS[val]
                _nib_stroke(ink_p, cur_x, cur_y, ink_rgb)
                if mrk_p:
                    _nib_stroke(mrk_p, cur_x, cur_y, mark_rgb)
                cur_x += 62.0 * sc


def draw_shumari_line_pil(
    draw: ImageDraw.ImageDraw,
    h_draw: Optional[ImageDraw.ImageDraw],
    text: str,
    box: Tuple[float, float, float, float],
    blade_rgb: Tuple[int, int, int] = (224, 214, 196),
    thorn_rgb: Tuple[int, int, int] = (228, 178, 68),
    h_val: int = 215,
) -> None:
    """Draws centered 28-letter Shumari blade-script inside `box` (for Driyan / Suton-Qappu bilingual stelae)."""
    words = [w for w in text.lower().strip().split() if w]
    if not words:
        return
    tok_words: List[List[Tuple[str, str]]] = []
    total_units = 0.0
    for wi, w in enumerate(words):
        if wi > 0:
            total_units += 24.0
        tw: List[Tuple[str, str]] = []
        for ch in w:
            if ch in (".", "-"):
                tw.append(("p", ch))
                total_units += 32.0
            else:
                mc = SHUMARI_FALLBACK.get(ch, ch)
                if mc in SHUMARI_GLYPHS:
                    tw.append(("g", mc))
                    total_units += 58.0
        if tw:
            tok_words.append(tw)
    if not tok_words:
        return
    x0, y0, x1, y1 = box
    avail_w = max(16.0, x1 - x0)
    avail_h = max(16.0, y1 - y0)
    sc = min(avail_w / max(total_units, 1.0), avail_h / 72.0)
    cur_x = x0 + 0.5 * (avail_w - total_units * sc)
    cur_y = y0 + 0.5 * (avail_h - 72.0 * sc)
    lw = max(1, int(round(3.0 * sc)))

    for wi, tw in enumerate(tok_words):
        if wi > 0:
            cur_x += 24.0 * sc
        for kind, val in tw:
            if kind == "p":
                if val == ".":
                    pts = [(cur_x + px * sc, cur_y + py * sc) for px, py in [(16, 26), (25, 38), (16, 50), (7, 38)]]
                    draw.polygon(pts, fill=thorn_rgb)
                    if h_draw is not None:
                        h_draw.polygon(pts, fill=h_val)
                else:
                    pts = [(cur_x + 5 * sc, cur_y + 38 * sc), (cur_x + 25 * sc, cur_y + 38 * sc)]
                    draw.line(pts, fill=thorn_rgb, width=lw)
                    if h_draw is not None:
                        h_draw.line(pts, fill=h_val, width=lw)
                cur_x += 32.0 * sc
            else:
                blade_p, thorn_p, bar_p = SHUMARI_GLYPHS[val]
                for ps, col in ((blade_p, blade_rgb), (thorn_p, thorn_rgb), (bar_p, thorn_rgb)):
                    if not ps:
                        continue
                    for pl in parse_svg_polylines(ps):
                        pts = [(cur_x + px * sc, cur_y + py * sc) for px, py in pl]
                        draw.line(pts, fill=col, width=lw, joint="curve")
                        if h_draw is not None:
                            h_draw.line(pts, fill=h_val, width=lw)
                cur_x += 58.0 * sc
