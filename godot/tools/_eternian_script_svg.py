#!/usr/bin/env python3
"""
godot/tools/_eternian_script_svg.py
Canonical Python rasterizer for the expanded 72-sign Eternal State script (`core/script/eternian-signs.json`
+ `30-script-eternian.js`, commits 1ecb86f78 & 742812c03):
  - 72 brushed/carved logographic signs + 10 seven-bar Ancient numerals (`#0..#9` -> `n0..n9`)
  - 4 structural frames (`house:<sign>`, `office:<sign>`, `no:<sign>`, `beware:<sign>`)
  - `sã-ma` sound-marks (`~wòke`, Hayrant *Utari-Tuka* small coda consonants, Farside *Mã-wè* click marks `c, q, x`)
  - Canonical street & garment schemes:
      * `"shop"`         : white (`#f4f1e8`) on cobalt cloth (`#1f3f7a`)
      * `"office"`       : black (`#141416`) w/ vermilion frame (`#b8291e`) on Lux white porcelain (`#f2efe8`)
      * `"heir"`         : 24k gold (`#dfb038`) on black urushi lacquer (`#141416`)
      * `"warning"`      : black & vermilion (`#b8291e`) warning board
      * `"stone"`        : incised grey/dark-slate carved way stone
      * `"garment_gold"` : STRICT 0%-RED garment/shield embroidery (24k gold / bronze-orange on celadon/teal/State-Black)
      * `"garment_white"`: STRICT 0%-RED white/silver circuit-rank ink on matte State Black (`#141416`)
  - Plus `draw_closed_eye_medallion_pil` (enforces 100% closed horizontal eyelid slit & 0% sun-rays!).
"""
from __future__ import annotations

import json
import math
from pathlib import Path
from typing import Dict, List, Optional, Sequence, Tuple

from PIL import ImageDraw

from _vothic_script_svg import parse_svg_polylines

REPO_ROOT = Path(__file__).resolve().parents[2]
SIGNS_JSON_PATH = REPO_ROOT / "core" / "script" / "eternian-signs.json"
_ES_DATA = json.loads(SIGNS_JSON_PATH.read_text(encoding="utf-8"))
ET_SIGNS: Dict[str, Dict] = _ES_DATA["signs"]
ET_FRAMES: Dict[str, Dict] = _ES_DATA["frames"]

# `sã-ma` sound-marks (0..20 x 0..28 consonant strokes + vowel marks + Hayrant coda scale + Farside clicks c/q/x)
_SAMA_CP: Dict[str, str] = {
    "":  "M10 2 L10 26",
    "p": "M2 4 L18 4 M6 4 L6 27",
    "t": "M2 9 L18 9 M10 2 L10 27",
    "k": "M3 4 L17 4 L8 27",
    "m": "M3 5 L3 25 L17 25 L17 5",
    "n": "M4 3 Q16 8 7 27",
    "s": "M16 3 L5 14 L17 26",
    "f": "M3 5 L17 5 M11 5 Q3 16 11 27",
    "l": "M9 2 L9 21 Q9 27 17 25",
    "r": "M3 8 Q11 1 16 9 Q12 17 4 17 L17 27",
    "w": "M3 6 Q10 34 17 6",
    "y": "M3 4 L10 14 L17 4 M10 14 L10 27",
    "h": "M4 2 L4 27 M4 13 Q16 10 15 27",
    "c": "M7 2 L7 27 M13 2 L13 10",       # Farside dental click |
    "q": "M10 2 L10 18",                   # Farside alveolar click ! (+ dot at 10,25)
    "x": "M6 2 L6 27 M14 2 L14 27",       # Farside lateral click ||
}
_SAMA_VOICED = {"b": "p", "d": "t", "g": "k", "z": "s", "v": "f"}
_SAMA_VOWELS = {"a", "è", "i", "o", "ò", "u", "e"}
_SAMA_NAS = {"ã": "a", "ẽ": "è", "ĩ": "i", "õ": "o", "ũ": "u"}
_SAMA_ALIAS = {"ɓ": "b", "ɗ": "d", "j": "y", "ō": "o", "é": "e", "ā": "a", "ī": "i", "ū": "u"}

SCHEMES: Dict[str, Dict[str, Tuple[int, int, int]]] = {
    "shop":          {"bg": (31, 63, 122),  "ink": (244, 241, 232), "seal": (244, 241, 232), "gold": (228, 184, 68)},
    "office":        {"bg": (242, 239, 232),"ink": (22, 22, 26),    "seal": (184, 41, 30),   "gold": (212, 162, 52)},
    "heir":          {"bg": (20, 20, 22),   "ink": (223, 176, 56),  "seal": (216, 122, 56),  "gold": (240, 198, 78)},
    "warning":       {"bg": (238, 230, 214),"ink": (22, 22, 26),    "seal": (184, 41, 30),   "gold": (216, 122, 56)},
    "stone":         {"bg": (152, 150, 144),"ink": (44, 44, 48),    "seal": (58, 56, 54),    "gold": (186, 152, 72)},
    # STRICT 0%-RED garment/armor schemes:
    "garment_gold":  {"bg": (26, 77, 84),   "ink": (223, 176, 56),  "seal": (216, 122, 56),  "gold": (240, 198, 78)},
    "garment_white": {"bg": (20, 20, 22),   "ink": (236, 236, 232), "seal": (125, 168, 139), "gold": (223, 176, 56)},
}


def _draw_sama_syllables(
    draw: ImageDraw.ImageDraw,
    h_draw: Optional[ImageDraw.ImageDraw],
    word: str,
    ox: float,
    oy: float,
    cell_sc: float,
    col: Tuple[int, int, int],
    h_val: int,
) -> float:
    """Draws `sã-ma` sound-mark blocks inside a 40-high row starting at `(ox, oy)`, returning width in 40-cell units."""
    u: List[str] = []
    for raw in word.lower():
        ch = _SAMA_ALIAS.get(raw, raw)
        if ch in _SAMA_CP or ch in _SAMA_VOICED or ch in _SAMA_VOWELS or ch in _SAMA_NAS:
            u.append(ch)
    if not u:
        return 20.0
    lw = max(1, int(round(2.1 * cell_sc)))
    x_u = 0.0
    i = 0
    while i < len(u):
        ch = u[i]
        is_v = ch in _SAMA_VOWELS or ch in _SAMA_NAS
        if is_v:
            cons, vow = "", ch
            adv = 24.0
            i += 1
        elif i + 1 < len(u) and (u[i + 1] in _SAMA_VOWELS or u[i + 1] in _SAMA_NAS):
            cons, vow = ch, u[i + 1]
            adv = 26.0
            i += 2
        else:
            cons, vow = ch, None
            adv = 15.0
            i += 1

        sub_s = 1.0 if vow is not None else 0.58  # Hayrant / coda small consonant mark!
        bx = ox + x_u * cell_sc
        by = oy + (4.0 if vow is not None else 15.0) * cell_sc
        base_c = _SAMA_VOICED.get(cons, cons)
        for pl in parse_svg_polylines(_SAMA_CP.get(base_c, _SAMA_CP[""])):
            pts = [(bx + (2.0 + px * sub_s) * cell_sc, by + py * sub_s * cell_sc) for px, py in pl]
            draw.line(pts, fill=col, width=lw, joint="curve")
            if h_draw is not None:
                h_draw.line(pts, fill=h_val, width=lw)
        if base_c == "q":
            cx_q, cy_q, rq = bx + (2.0 + 10.0 * sub_s) * cell_sc, by + 24.0 * sub_s * cell_sc, max(1.2, 1.8 * cell_sc)
            draw.ellipse([cx_q - rq, cy_q - rq, cx_q + rq, cy_q + rq], fill=col)
        if cons in _SAMA_VOICED:
            for dx_v in (18.0, 22.0):
                p_v = [(bx + dx_v * sub_s * cell_sc, by), (bx + (dx_v + 2.0) * sub_s * cell_sc, by + 5.0 * sub_s * cell_sc)]
                draw.line(p_v, fill=col, width=lw)
        if vow is not None:
            nas = vow in _SAMA_NAS
            vv = _SAMA_NAS.get(vow, vow)
            if vv == "i":
                r_d = max(1.3, 2.0 * cell_sc)
                draw.ellipse([bx + 12 * cell_sc - r_d, oy + 3 * cell_sc - r_d, bx + 12 * cell_sc + r_d, oy + 3 * cell_sc + r_d], fill=col)
            elif vv == "e":
                r_d = max(1.3, 1.8 * cell_sc)
                draw.ellipse([bx + 23 * cell_sc - r_d, oy + 11 * cell_sc - r_d, bx + 23 * cell_sc + r_d, oy + 11 * cell_sc + r_d], fill=col)
            elif vv == "è":
                draw.line([(bx + 21 * cell_sc, oy + 20 * cell_sc), (bx + 25 * cell_sc, oy + 15 * cell_sc)], fill=col, width=lw)
            elif vv in ("o", "ò"):
                pts_o = [(bx + 5 * cell_sc, oy + 36 * cell_sc), (bx + 18 * cell_sc, oy + 36 * cell_sc)]
                if vv == "ò":
                    pts_o.append((bx + 21 * cell_sc, oy + 33 * cell_sc))
                draw.line(pts_o, fill=col, width=lw)
            elif vv == "u":
                draw.line([(bx + 21 * cell_sc, oy + 26 * cell_sc), (bx + 25 * cell_sc, oy + 31 * cell_sc), (bx + 21 * cell_sc, oy + 36 * cell_sc)], fill=col, width=lw)
            if nas:
                rn = max(1.5, 2.4 * cell_sc)
                draw.ellipse([bx + 4 * cell_sc - rn, oy + 4 * cell_sc - rn, bx + 4 * cell_sc + rn, oy + 4 * cell_sc + rn], outline=col, width=max(1, lw - 1))
        x_u += adv
    return max(x_u, 16.0)


def draw_eternian_board_pil(
    draw: ImageDraw.ImageDraw,
    h_draw: Optional[ImageDraw.ImageDraw],
    items: Sequence[str],
    box: Tuple[float, float, float, float],
    direction: str = "h",
    scheme: str = "office",
    h_val: int = 215,
    fill_bg: bool = False,
) -> None:
    """Renders a sequence of Eternian board items (`'house:bread'`, `'office:coin'`, `'beware:danger'`, `'#12'`, `'~utari'`, `'!gold'`)
    using the exact closed polygons in `core/script/eternian-signs.json`."""
    pal = SCHEMES.get(scheme, SCHEMES["office"])
    x0, y0, x1, y1 = box
    if fill_bg:
        draw.rectangle([x0, y0, x1, y1], fill=pal["bg"])

    expanded: List[Tuple[str, str, bool]] = []
    next_gold = False
    for it in items:
        if it == "!gold":
            next_gold = True
            continue
        if it.startswith("#"):
            for dg in it[1:]:
                if f"n{dg}" in ET_SIGNS:
                    expanded.append(("sign", f"n{dg}", next_gold))
            next_gold = False
        elif it.startswith("~"):
            expanded.append(("sama", it[1:], next_gold))
            next_gold = False
        elif ":" in it:
            expanded.append(("framed", it, next_gold))
            next_gold = False
        else:
            if it in ET_SIGNS:
                expanded.append(("sign", it, next_gold))
            next_gold = False

    if not expanded:
        return

    n_cells = len(expanded)
    avail_w = max(16.0, x1 - x0)
    avail_h = max(16.0, y1 - y0)
    if direction == "v":
        total_h = n_cells * 40.0 + (n_cells - 1) * 6.0
        sc = min(avail_w / 44.0, avail_h / max(total_h, 1.0))
        cx0 = x0 + 0.5 * (avail_w - 40.0 * sc)
        cy0 = y0 + 0.5 * (avail_h - total_h * sc)
    else:
        total_w = sum(64.0 if k == "sama" else 40.0 for k, _, _ in expanded) + (n_cells - 1) * 6.0
        sc = min(avail_w / max(total_w, 1.0), avail_h / 44.0)
        cx0 = x0 + 0.5 * (avail_w - total_w * sc)
        cy0 = y0 + 0.5 * (avail_h - 40.0 * sc)

    def _fill_polys(polys: List[List[List[float]]], ox: float, oy: float, p_sc: float, col: Tuple[int, int, int]) -> None:
        for poly in polys:
            if len(poly) >= 3:
                pts = [(ox + p[0] * p_sc, oy + p[1] * p_sc) for p in poly]
                draw.polygon(pts, fill=col)
                if h_draw is not None:
                    h_draw.polygon(pts, fill=h_val)

    cur_x, cur_y = cx0, cy0
    for kind, val, is_gold in expanded:
        ink_col = pal["gold"] if is_gold else pal["ink"]
        if kind == "sign":
            _fill_polys(ET_SIGNS[val]["polys"], cur_x, cur_y, sc, ink_col)
            step_w = 40.0
        elif kind == "framed":
            fr_nm, sg_nm = val.split(":", 1)
            fr = ET_FRAMES.get(fr_nm)
            sg = ET_SIGNS.get(sg_nm)
            if fr and sg:
                fr_col = pal["gold"] if is_gold else (pal["seal"] if fr.get("ink") == "seal" else pal["ink"])
                bx, by, bsc = fr["box"]
                if not fr.get("over", False):
                    _fill_polys(fr["polys"], cur_x, cur_y, sc, fr_col)
                    _fill_polys(sg["polys"], cur_x + bx * sc, cur_y + by * sc, sc * bsc, ink_col)
                else:
                    _fill_polys(sg["polys"], cur_x + bx * sc, cur_y + by * sc, sc * bsc, ink_col)
                    _fill_polys(fr["polys"], cur_x, cur_y, sc, fr_col)
            step_w = 40.0
        else:  # sama
            _draw_sama_syllables(draw, h_draw, val, cur_x, cur_y, sc * 0.72, ink_col, h_val)
            step_w = 64.0

        if direction == "v":
            cur_y += 46.0 * sc
        else:
            cur_x += (step_w + 6.0) * sc


def draw_closed_eye_medallion_pil(
    draw: ImageDraw.ImageDraw,
    h_draw: Optional[ImageDraw.ImageDraw],
    cx: float,
    cy: float,
    rad: float,
    rim_rgb: Tuple[int, int, int] = (223, 176, 56),
    face_rgb: Tuple[int, int, int] = (232, 230, 224),
    slit_rgb: Tuple[int, int, int] = (20, 20, 22),
    h_val: int = 225,
) -> None:
    """Draws the canonical Eternal State / Hayrant *Sutar-Pira* faceted ancestor medallion with
    100% CLOSED HORIZONTAL EYELIDS and 0% sun-rays!"""
    oct_pts = [
        (cx + rad * math.cos(a), cy + rad * math.sin(a))
        for a in [i * (math.pi / 4.0) + math.pi / 8.0 for i in range(8)]
    ]
    in_pts = [
        (cx + rad * 0.80 * math.cos(a), cy + rad * 0.80 * math.sin(a))
        for a in [i * (math.pi / 4.0) + math.pi / 8.0 for i in range(8)]
    ]
    draw.polygon(oct_pts, fill=rim_rgb)
    draw.polygon(in_pts, fill=face_rgb)
    if h_draw is not None:
        h_draw.polygon(oct_pts, fill=h_val)
    lw = max(2, int(round(rad * 0.09)))
    # Two closed horizontal eyelid slits + calm nose bridge + serene sealed mouth line (ZERO open pupils, ZERO sun-rays!)
    for sx in (-1.0, 1.0):
        ex = cx + sx * rad * 0.34
        ey = cy - rad * 0.10
        ew = rad * 0.22
        draw.line([(ex - ew, ey), (ex + ew, ey)], fill=slit_rgb, width=lw)
        draw.arc([ex - ew, ey - ew * 0.45, ex + ew, ey + ew * 0.45], start=10, end=170, fill=slit_rgb, width=max(1, lw - 1))
    draw.line([(cx, cy - rad * 0.22), (cx, cy + rad * 0.16)], fill=rim_rgb, width=max(1, lw - 1))
    draw.line([(cx - rad * 0.22, cy + rad * 0.34), (cx + rad * 0.22, cy + rad * 0.34)], fill=slit_rgb, width=max(1, lw - 1))
