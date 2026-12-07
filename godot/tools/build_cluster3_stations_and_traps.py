#!/usr/bin/env python3
"""
godot/tools/build_cluster3_stations_and_traps.py
Deterministic 100%-PBR Procedural Builder for Cluster 3 (Beast Riders, Painted Men, Korona & Silkhead):
  1. 9 Animated Multi-Node Hero Stations (.glb) with embedded `idle_loop`, `work_cycle`, `interact_burst`
     clips, `*-convcolonly` StaticBody3D colliders, `Anchor_Operator_0` & `Anchor_Player` markers,
     exact `[W, D, H]` envelope (`min_y = +0.00000 m`), and automated >= 5.0 cm 8-phase 3D dynamic clearance audit:
       Beast Riders (`godot/data/beast_riders/`, 0 electricity, 0 IC engines):
         - br_mav_baobab_crawler_capstan_rig.glb     (4.80 x 4.80 x 4.20 m)
         - br_silk_loft_giant_reel_rig.glb           (3.20 x 2.10 x 2.80 m)
         - br_pinnacle_cliff_roost_hoist_rig.glb     (3.40 x 2.60 x 3.80 m)
       Painted Men (`godot/data/painted_men/`, 0 bamboo, 0 fired pottery, 0 Tlingit formlines, 0 letters):
         - pm_ochre_celadonite_muller_rig.glb        (2.60 x 2.20 x 1.80 m)
         - pm_pukamani_bullroarer_wind_rig.glb       (2.80 x 2.80 x 5.20 m)
         - pm_alcove_counterweight_ladder_rig.glb    (2.20 x 3.00 x 4.50 m)
       Korona & Silkhead (`godot/data/korona/`):
         - kor_silkhead_gorge_winch_rig.glb          (3.60 x 4.80 x 5.60 m)
         - kor_hum_resonance_pipe_stone_rig.glb      (2.40 x 1.80 x 2.90 m — 0 tribal metal/iron, 0 letters!)
         - kor_silkhead_lodestone_pendulum_rig.glb   (2.20 x 2.20 x 3.10 m — 0.00 ferrous iron/steel!)

  2. 15 Cluster 3 Trailside Setpiece Roots in `godot/data/korona/cluster3_trailside_kit.glb`
     (globally unique child Node3D names, cultural material & script laws strictly enforced).

  3. 5 Animated Korona Carnivore Hazard Setpieces in `godot/data/korona/korona_carnivore_traps.glb`
     (`Korona_ManEaterPitcher`, `Korona_PunjiPitMembrane` w/ Intact + Torn 4-flap groups,
      `Korona_BearTrapJaw`, `Korona_CoilTendril`, `Korona_NumbThornFlower`, plus baked `idle_lure` & `snap_shut`).
"""

from __future__ import annotations

import json
import math
import re
import struct
import sys
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Set, Tuple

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
    _compute_lengyel_tangents,
    assert_glb_100pct_pbr,
    bake_pbr_textures,
    basis_from_dir,
    build_convex_box_collider,
    export_pbr_setpieces_glb,
    rot_x,
    rot_y,
    rot_z,
)

OUT_BR = REPO_ROOT / "godot" / "data" / "beast_riders"
OUT_PM = REPO_ROOT / "godot" / "data" / "painted_men"
OUT_KOR = REPO_ROOT / "godot" / "data" / "korona"


# ==============================================================================
# 1. CANONICAL IN-WORLD EPIGRAPHY & SURFACE-ART PAINTERS (0 ENGLISH PROSE!)
#    - 27-Letter Yuni Gate Capitals (`UNIV. & 04` / `AGGONMEKKI`) + Three-Claw Slash
#    - Payntja-Tuka Polychrome Rarrk, Wandjina Cloud-Eyes & Stencilled Ochre Hands
#    - Korona Hām ("The Hum") 6-Tone Pitch-Contour Grooves & Vowel-Colour Dots (0 letters!)
#    - Xanadui Sound-Grid Syllabary + 8-Spoked Wheel Stop (0 English!)
# ==============================================================================

_GATE_GLYPHS: Dict[str, List[Tuple[float, float, float, float]]] = {
    "A": [(0.12, 0.92, 0.44, 0.08), (0.88, 0.92, 0.56, 0.08), (0.26, 0.58, 0.74, 0.58)],
    "E": [(0.16, 0.08, 0.16, 0.92), (0.28, 0.08, 0.84, 0.08), (0.28, 0.50, 0.72, 0.50), (0.28, 0.92, 0.84, 0.92)],
    "G": [(0.80, 0.20, 0.48, 0.08), (0.38, 0.08, 0.14, 0.30), (0.14, 0.38, 0.14, 0.68), (0.14, 0.74, 0.46, 0.92), (0.56, 0.92, 0.84, 0.76), (0.84, 0.76, 0.84, 0.52), (0.54, 0.52, 0.84, 0.52)],
    "I": [(0.26, 0.08, 0.74, 0.08), (0.50, 0.18, 0.50, 0.82), (0.26, 0.92, 0.74, 0.92)],
    "K": [(0.18, 0.08, 0.18, 0.92), (0.82, 0.10, 0.30, 0.50), (0.34, 0.54, 0.84, 0.92)],
    "M": [(0.12, 0.92, 0.12, 0.08), (0.20, 0.14, 0.50, 0.56), (0.80, 0.14, 0.50, 0.56), (0.88, 0.92, 0.88, 0.08)],
    "N": [(0.16, 0.92, 0.16, 0.08), (0.26, 0.14, 0.74, 0.86), (0.84, 0.92, 0.84, 0.08)],
    "O": [(0.44, 0.08, 0.16, 0.28), (0.16, 0.36, 0.16, 0.64), (0.16, 0.72, 0.44, 0.92), (0.56, 0.92, 0.84, 0.72), (0.84, 0.64, 0.84, 0.36), (0.84, 0.28, 0.56, 0.08)],
    "U": [(0.16, 0.08, 0.16, 0.72), (0.16, 0.76, 0.44, 0.92), (0.56, 0.92, 0.84, 0.76), (0.84, 0.72, 0.84, 0.08)],
    "V": [(0.12, 0.08, 0.45, 0.88), (0.88, 0.08, 0.55, 0.88)],
    "Y": [(0.14, 0.08, 0.46, 0.48), (0.86, 0.08, 0.54, 0.48), (0.50, 0.56, 0.50, 0.92)],
    "&": [(0.72, 0.26, 0.48, 0.08), (0.42, 0.08, 0.22, 0.24), (0.22, 0.28, 0.76, 0.88), (0.42, 0.48, 0.16, 0.72), (0.16, 0.76, 0.46, 0.92), (0.54, 0.92, 0.86, 0.64)],
    "0": [(0.44, 0.08, 0.18, 0.28), (0.18, 0.36, 0.18, 0.64), (0.18, 0.72, 0.44, 0.92), (0.56, 0.92, 0.82, 0.72), (0.82, 0.64, 0.82, 0.36), (0.82, 0.28, 0.56, 0.08), (0.28, 0.74, 0.72, 0.26)],
    "4": [(0.68, 0.08, 0.14, 0.64), (0.14, 0.64, 0.86, 0.64), (0.68, 0.44, 0.68, 0.92)],
    "6": [(0.74, 0.12, 0.34, 0.10), (0.24, 0.16, 0.18, 0.76), (0.22, 0.84, 0.56, 0.92), (0.64, 0.90, 0.82, 0.68), (0.80, 0.54, 0.26, 0.52)],
}


def _draw_yuni_gate_stencil(
    draw: ImageDraw.ImageDraw, code_str: str, x0: float, y0: float, cell_h: float,
    color: Tuple[int, int, int] | int, stroke_w: int = 5,
) -> None:
    cw = cell_h * 0.64
    cx = x0
    for ch in code_str:
        if ch == " ":
            cx += cw * 0.46
            continue
        if ch in (".", "·"):
            ry = y0 + (0.86 if ch == "." else 0.50) * cell_h
            r = max(2.0, stroke_w * 0.7)
            draw.ellipse([cx + 0.2 * cw - r, ry - r, cx + 0.2 * cw + r, ry + r], fill=color)
            cx += cw * 0.44
            continue
        segs = _GATE_GLYPHS.get(ch, _GATE_GLYPHS["&"])
        for x1, y1, x2, y2 in segs:
            draw.line([(cx + x1 * cw, y0 + y1 * cell_h), (cx + x2 * cw, y0 + y2 * cell_h)], fill=color, width=stroke_w)
        cx += cw * 1.14


def _paint_br_yuni_lease_sign(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    """27-letter Yuni Gate Capitals ('YUNI & 06' / 'AGGONMEKKI', 0 English!) + Yellow Hyperboloid + green Three-Claw slash."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
    yel = (232, 186, 46)
    ink = (34, 30, 28)
    claw_grn = (44, 154, 72)
    dc.rectangle([18, 22, S - 18, S - 22], outline=yel, width=14)
    dh.rectangle([18, 22, S - 18, S - 22], outline=215, width=14)
    # Canonical Yuni Yellow Hyperboloid sign on left + 27-letter Gate Capitals
    hx0, hy0, hy1 = int(S * 0.14), int(S * 0.14), int(S * 0.46)
    dc.polygon([(hx0 - 28, hy0), (hx0 + 28, hy0), (hx0 + 12, (hy0 + hy1) // 2), (hx0 + 30, hy1), (hx0 - 30, hy1), (hx0 - 12, (hy0 + hy1) // 2)], fill=yel)
    _draw_yuni_gate_stencil(dc, "YUNI & 06", int(S * 0.24), int(S * 0.15), S * 0.24, yel, stroke_w=max(6, S // 72))
    _draw_yuni_gate_stencil(dh, "YUNI & 06", int(S * 0.24), int(S * 0.15), S * 0.24, 220, stroke_w=max(6, S // 72))
    _draw_yuni_gate_stencil(dc, "AGGONMEKKI", int(S * 0.09), int(S * 0.58), S * 0.22, ink, stroke_w=max(6, S // 78))
    _draw_yuni_gate_stencil(dh, "AGGONMEKKI", int(S * 0.09), int(S * 0.58), S * 0.22, 85, stroke_w=max(6, S // 78))
    # Defaced diagonally by Beast Rider Green Three-Talon Claw Slash!
    for off in (-68, 0, 68):
        pts = [(int(S * 0.18) + off, int(S * 0.14)), (int(S * 0.52) + off, int(S * 0.50)), (int(S * 0.78) + off, int(S * 0.88))]
        dc.line(pts, fill=claw_grn, width=max(14, S // 34))
        dh.line(pts, fill=60, width=max(14, S // 34))
    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.90
    rgh[:] = np.clip(rgh - 0.08, 0.26, 0.92)


def _paint_wandjina_rock_art(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    """Payntja-Tuka Wandjina cloud-spirit eyes, pipeclay dot-halos, track-rings & stencilled ochre hand (0 letters, 0 Tlingit!)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
    pipeclay = (242, 236, 222)
    red_ochre = (176, 54, 34)
    yel_ochre = (218, 162, 48)
    charcoal = (32, 28, 26)
    celadon = (68, 138, 116)
    c = S * 0.5

    # Pipeclay cloud-spirit ground halo + radiating rain-ray rarrk strokes
    dc.ellipse([int(S * 0.12), int(S * 0.10), int(S * 0.88), int(S * 0.78)], fill=pipeclay, outline=red_ochre, width=14)
    dh.ellipse([int(S * 0.12), int(S * 0.10), int(S * 0.88), int(S * 0.78)], fill=152, outline=195, width=14)
    for k in range(28):
        a = -math.pi + (k / 27.0) * math.pi
        r0, r1 = S * 0.28, S * 0.42
        dc.line([(c + r0 * math.cos(a), S * 0.42 + r0 * 0.78 * math.sin(a)),
                 (c + r1 * math.cos(a), S * 0.42 + r1 * 0.78 * math.sin(a))],
                fill=red_ochre if k % 2 == 0 else yel_ochre, width=6)
    # Mouthless Wandjina twin owl-eyes & nose bridge + concentric camp track-rings & ochre hand-stencil below
    for sgn in (-1, 1):
        ex, ey = c + sgn * S * 0.13, S * 0.36
        dc.ellipse([ex - 42, ey - 48, ex + 42, ey + 48], fill=charcoal, outline=red_ochre, width=8)
        dc.ellipse([ex - 14, ey - 16, ex + 14, ey + 16], fill=pipeclay)
    dc.polygon([(c - 16, S * 0.34), (c + 16, S * 0.34), (c + 10, S * 0.54), (c - 10, S * 0.54)], fill=yel_ochre)
    # Concentric Payntja track-rings & stencilled ochre hand in lower register
    for r_tr, col_tr in ((74, red_ochre), (52, celadon), (30, yel_ochre)):
        dc.ellipse([c - r_tr, S * 0.76 - r_tr * 0.65, c + r_tr, S * 0.76 + r_tr * 0.65], outline=col_tr, width=7)
    # Stencilled ochre hand silhouette
    hx, hy = S * 0.24, S * 0.78
    dc.ellipse([hx - 48, hy - 48, hx + 48, hy + 48], fill=red_ochre)
    dc.ellipse([hx - 18, hy - 14, hx + 18, hy + 24], fill=pipeclay)
    for fi, fa in enumerate((-0.7, -0.32, 0.05, 0.42, 0.85)):
        ln = 32 if fi in (0, 4) else 44
        dc.line([(hx + 10 * math.sin(fa), hy - 8), (hx + ln * math.sin(fa), hy - ln * math.cos(fa))], fill=pipeclay, width=7)
    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.55
    rgh[:] = np.clip(rgh + 0.06, 0.55, 0.95)


def _paint_hum_contour_tablet(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    """Korona Hām ('The Hum') 6-tone continuous pitch-contour grooves w/ vowel-colour dots & nasal hooks (0 consonants, 0 letters!)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 145)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
    groove_col = (44, 38, 42)
    rim_col = (196, 178, 156)
    vowel_cols = [
        (214, 68, 56),   # a: crimson pitcher
        (66, 168, 136),  # i: cyan-green lacefan
        (232, 184, 52),  # u: golden silk
        (148, 76, 164),  # e: orchil violet
        (238, 234, 220), # o: quartz white
    ]
    dc.rectangle([20, 20, S - 20, S - 20], outline=rim_col, width=10)
    dh.rectangle([20, 20, S - 20, S - 20], outline=210, width=10)
    # 4 horizontal staves of 6-tone Hām whistle contours (HL, HR, HF, LL, LR, LF) + vowel colour dots & nasal terminal hooks
    tones = [
        (-0.32, -0.32),  # HL high level
        (+0.05, -0.36),  # HR high rising
        (-0.36, +0.08),  # HF high falling
        (+0.28, +0.28),  # LL low level
        (+0.32, -0.06),  # LR low rising
        (-0.04, +0.34),  # LF low falling
    ]
    for row_i, ry in enumerate((0.20, 0.40, 0.60, 0.80)):
        cy = S * ry
        seg_w = (S - 110) / 5.0
        for si in range(5):
            x0 = 55 + si * seg_w
            x1 = x0 + seg_w * 0.78
            dy0, dy1 = tones[(row_i * 3 + si) % 6]
            ym = cy + 0.5 * (dy0 + dy1) * (S * 0.14) + ((-1) ** si) * S * 0.025
            pts = [
                (x0, cy + dy0 * S * 0.14),
                (0.5 * (x0 + x1), ym),
                (x1, cy + dy1 * S * 0.14),
            ]
            # Nasal hook at end of every 2nd contour
            if (si + row_i) % 2 == 1:
                pts.append((x1 + 12, pts[-1][1] + 16))
            dc.line(pts, fill=groove_col, width=10)
            dh.line(pts, fill=42, width=12)
            # Vowel-colour mineral dot above/below contour peak
            vc = vowel_cols[(row_i * 2 + si) % len(vowel_cols)]
            dx, dy = 0.5 * (x0 + x1), ym - 20
            dc.ellipse([dx - 9, dy - 9, dx + 9, dy + 9], fill=vc)
            dh.ellipse([dx - 9, dy - 9, dx + 9, dy + 9], fill=215)
    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.56) * 1.10
    ao[:] = np.clip(ao - 0.18 * np.maximum(0.0, 0.52 - np.asarray(hm, np.float32) / 255.0), 0.42, 1.0)


XAN_C: Dict[str, str] = {
    "k": "M30 14 L30 60 Q30 68 22 66 M8 38 Q30 30 50 38 Q56 41 52 46",
    "q": "M12 22 L12 62 L46 62 L46 36 Q46 24 34 28 L22 40",
    "x": "M8 22 L48 64 M48 22 Q20 34 16 62",
    "d": "M12 22 L12 62 M12 22 Q50 22 50 42 Q50 62 12 62",
    "n": "M6 62 L50 62 M28 62 L28 22 L16 22",
    "b": "M12 22 L48 22 L48 62 L12 62 L12 22 M12 22 L4 14",
    "l": "M10 22 L10 50 Q10 62 22 62 L48 62 L48 40",
    "r": "M38 16 Q14 30 28 42 Q42 54 22 66",
    "s": "M10 22 L10 46 Q10 62 28 62 Q46 62 46 46 L46 22 M46 40 L18 40",
}
XAN_VS: Dict[str, str] = {
    "ā": "M50 22 L58 22 L58 38",
    "i": "M24 18 Q28 4 42 10",
    "u": "M28 66 L28 78 L38 78",
}


def _svg_strokes(path_str: str, tx: float, ty: float, sc: float) -> List[List[Tuple[float, float]]]:
    tokens = re.findall(r"[MLQ]|-?\d+(?:\.\d+)?", path_str)
    out: List[List[Tuple[float, float]]] = []
    cur: List[Tuple[float, float]] = []
    i, cx, cy = 0, 0.0, 0.0
    while i < len(tokens):
        t = tokens[i]
        if t == "M":
            if len(cur) >= 2:
                out.append(cur)
            cx, cy = float(tokens[i + 1]), float(tokens[i + 2])
            cur = [(tx + cx * sc, ty + cy * sc)]
            i += 3
        elif t == "L":
            ex, ey = float(tokens[i + 1]), float(tokens[i + 2])
            cur.append((tx + ex * sc, ty + ey * sc))
            cx, cy = ex, ey
            i += 3
        elif t == "Q":
            qx, qy, ex, ey = float(tokens[i + 1]), float(tokens[i + 2]), float(tokens[i + 3]), float(tokens[i + 4])
            for s in range(1, 9):
                u = s / 8.0
                ou = 1.0 - u
                cur.append((tx + (ou * ou * cx + 2 * ou * u * qx + u * u * ex) * sc,
                            ty + (ou * ou * cy + 2 * ou * u * qy + u * u * ey) * sc))
            cx, cy = ex, ey
            i += 5
        else:
            i += 1
    if len(cur) >= 2:
        out.append(cur)
    return out


def _paint_xanadui_stele(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    """Broken-Stair pre-rupture Imperial milestone carved strictly in Xanadui Sound-Grid syllabary + 8-spoke Wheel (0 English!)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 142)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
    chisel = (54, 52, 48)
    gilt_rem = (196, 158, 68)
    c = S * 0.5
    dc.rectangle([26, 26, S - 26, S - 26], outline=chisel, width=10)
    dh.rectangle([26, 26, S - 26, S - 26], outline=65, width=10)
    # Top 8-spoked Imperial Wheel medallion
    rw = S * 0.14
    wy = S * 0.22
    dc.ellipse([c - rw, wy - rw, c + rw, wy + rw], outline=gilt_rem, width=9)
    dh.ellipse([c - rw, wy - rw, c + rw, wy + rw], outline=215, width=9)
    for k in range(8):
        a = k * TAU / 8.0
        dc.line([(c, wy), (c + rw * math.cos(a), wy + rw * math.sin(a))], fill=gilt_rem, width=6)
        dh.line([(c, wy), (c + rw * math.cos(a), wy + rw * math.sin(a))], fill=210, width=6)
    # 3 registers of deeply incised Tocharian-weight Xanadui Sound-Grid syllables
    seq = [("x", "ā"), ("n", ""), ("d", "u"), ("s", "i"), ("l", "ā"), ("k", "u"), ("r", "i"), ("q", "ā"), ("b", "i")]
    sc = (S * 0.15) / 84.0
    for row_i, ry in enumerate((0.40, 0.58, 0.76)):
        for col_i in range(4):
            ck, vw = seq[(row_i * 3 + col_i) % len(seq)]
            tx = S * 0.14 + col_i * (S * 0.19)
            ty = S * ry
            for st in _svg_strokes(XAN_C[ck], tx, ty, sc):
                dc.line(st, fill=chisel, width=8)
                dh.line(st, fill=48, width=10)
            if vw in XAN_VS:
                for st in _svg_strokes(XAN_VS[vw], tx, ty, sc):
                    dc.line(st, fill=chisel, width=6)
                    dh.line(st, fill=52, width=8)
    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.55) * 1.05


def _paint_silkhead_bronze_dial(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    """Zero-iron Silkhead lodestone assay dial: cast tin-bronze 16-ray magnetic rose + nephrite center + Hām contour ring (0 letters!)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
    c = S * 0.5
    brz_hi = (236, 186, 96)
    jade = (52, 134, 96)
    verdigris = (58, 108, 92)
    for rf, wf in ((0.45, 12), (0.34, 8), (0.18, 9)):
        rr = S * rf
        dc.ellipse([c - rr, c - rr, c + rr, c + rr], outline=brz_hi, width=wf)
        dh.ellipse([c - rr, c - rr, c + rr, c + rr], outline=235, width=wf)
    for k in range(48):
        a = k * TAU / 48.0
        r0 = S * (0.39 if k % 4 == 0 else 0.415)
        r1 = S * 0.445
        dc.line([(c + r0 * math.cos(a), c + r0 * math.sin(a)), (c + r1 * math.cos(a), c + r1 * math.sin(a))],
                fill=brz_hi, width=5 if k % 4 == 0 else 2)
    for k in range(8):
        a = k * TAU / 8.0
        tip = S * (0.33 if k % 2 == 0 else 0.24)
        pts = [(c + tip * math.cos(a), c + tip * math.sin(a)),
               (c + S * 0.06 * math.cos(a + 0.36), c + S * 0.06 * math.sin(a + 0.36)),
               (c + S * 0.06 * math.cos(a - 0.36), c + S * 0.06 * math.sin(a - 0.36))]
        dc.polygon(pts, fill=brz_hi if k % 2 == 0 else verdigris)
        dh.polygon(pts, fill=232 if k % 2 == 0 else 175)
    rj = S * 0.095
    dc.ellipse([c - rj, c - rj, c + rj, c + rj], fill=jade, outline=brz_hi, width=5)
    alb[:] = np.asarray(im, np.float32) / 255.0
    yy, xx = np.ogrid[:S, :S]
    in_jade = ((xx - c) ** 2 + (yy - c) ** 2) <= (rj * 0.92) ** 2
    met[in_jade] = 0.0
    rgh[in_jade] = 0.24
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.85


# ==============================================================================
# 2. STRICT CULTURAL PBR MATERIAL TABLES
# ==============================================================================

def build_beast_rider_mats() -> Dict[str, PBRMatSpec]:
    """Beast Riders: 0 electricity, 0 IC engines — baobab, ironbark, bone, chitin, spider-silk, glow-fungus."""
    return {
        "br_baobab_bark": PBRMatSpec("br_baobab_bark", "bark.baobab", tint=(0.64, 0.52, 0.44), keep=0.65, rough_bias=0.06, metallic=0.0, tile_m=1.20),
        "br_ironbark": PBRMatSpec("br_ironbark", "bark.ironbark", tint=(0.38, 0.27, 0.20), keep=0.60, rough_bias=0.04, metallic=0.0, tile_m=0.95),
        "br_ironwood": PBRMatSpec("br_ironwood", "wood.mahogany", tint=(0.42, 0.24, 0.15), keep=0.55, rough_bias=-0.04, metallic=0.0, tile_m=0.80),
        "br_carved_timber": PBRMatSpec("br_carved_timber", "wood.totem.adzed", tint=(0.54, 0.36, 0.22), keep=0.58, rough_bias=0.02, metallic=0.0, tile_m=0.85),
        "br_bone_trophy": PBRMatSpec("br_bone_trophy", "bone.skull", tint=(0.90, 0.86, 0.76), keep=0.68, rough_bias=0.02, metallic=0.0, tile_m=0.55),
        "br_horn_dark": PBRMatSpec("br_horn_dark", "bone.horn", tint=(0.28, 0.24, 0.20), keep=0.60, rough_bias=-0.06, metallic=0.0, tile_m=0.45),
        "br_bone_inlay": PBRMatSpec("br_bone_inlay", "patterns/beast-riders/bone-inlay", tint=(0.96, 0.94, 0.88), keep=0.85, rough_bias=0.0, metallic=0.0, tile_m=0.65),
        "br_threeclaw_emblem": PBRMatSpec("br_threeclaw_emblem", "patterns/beast-riders/emblem", tint=(0.95, 0.98, 0.92), keep=0.88, rough_bias=0.02, metallic=0.0, wrap_repeat=False),
        "br_claw_hide": PBRMatSpec("br_claw_hide", "patterns/beast-riders/claw-tapestry", tint=(0.96, 0.96, 0.92), keep=0.86, rough_bias=0.04, metallic=0.0, tile_m=0.85),
        "br_chitin_crawler": PBRMatSpec("br_chitin_crawler", "chitin.millipede", tint=(0.22, 0.32, 0.24), keep=0.62, rough_bias=-0.12, metallic=0.0, tile_m=0.50),
        "br_spider_silk": PBRMatSpec("br_spider_silk", "cloth.silk.spider", tint=(0.95, 0.92, 0.82), keep=0.68, rough_bias=-0.10, metallic=0.0, tile_m=0.45),
        "br_golden_cable": PBRMatSpec("br_golden_cable", "cloth.silk.golden_cable", tint=(0.94, 0.76, 0.28), keep=0.68, rough_bias=-0.12, metallic=0.0, tile_m=0.40),
        "br_rattan_wicker": PBRMatSpec("br_rattan_wicker", "fibre.rattan", tint=(0.76, 0.60, 0.38), keep=0.62, rough_bias=0.04, metallic=0.0, tile_m=0.45),
        "br_rawhide_lash": PBRMatSpec("br_rawhide_lash", "leather.cuir_bouilli", tint=(0.50, 0.31, 0.18), keep=0.58, rough_bias=0.02, metallic=0.0, tile_m=0.45),
        "br_hemp_rope": PBRMatSpec("br_hemp_rope", "fibre.rope.twist", tint=(0.72, 0.60, 0.40), keep=0.60, rough_bias=0.06, metallic=0.0, tile_m=0.35),
        "br_basalt_stone": PBRMatSpec("br_basalt_stone", "stone.basalt.polished", tint=(0.30, 0.32, 0.34), keep=0.58, rough_bias=0.08, metallic=0.0, tile_m=1.10),
        "br_halite_lick": PBRMatSpec("br_halite_lick", "rock.halite.cut", tint=(0.94, 0.82, 0.80), keep=0.65, rough_bias=-0.08, metallic=0.0, tile_m=0.50),
        "br_bronze_fitting": PBRMatSpec("br_bronze_fitting", "metal.bronze.cast", tint=(0.78, 0.54, 0.28), keep=0.52, rough_bias=-0.04, metallic=0.88, tile_m=0.55),
        "br_glow_fungus": PBRMatSpec("br_glow_fungus", "ground.mushroom.glow", tint=(0.28, 0.96, 0.78), keep=0.52, rough_bias=-0.12, metallic=0.0, tile_m=0.45, emissive_factor=[0.26, 1.45, 1.05]),
        "br_yuni_lease_sign": PBRMatSpec("br_yuni_lease_sign", "earth.adobe.pale", tint=(0.28, 0.26, 0.24), keep=0.30, rough_bias=0.04, metallic=0.0, wrap_repeat=False, painter=_paint_br_yuni_lease_sign),
    }


def build_painted_men_mats() -> Dict[str, PBRMatSpec]:
    """Painted Men: STRICTLY 0 bamboo, 0 fired brick/tile/pottery, 0 Tlingit formlines, 0 metal, 0 letters!"""
    return {
        "pm_danxia_red": PBRMatSpec("pm_danxia_red", "rock.sandstone.bedded.red", tint=(0.78, 0.38, 0.26), keep=0.68, rough_bias=0.06, metallic=0.0, tile_m=1.15),
        "pm_handstencil_rock": PBRMatSpec("pm_handstencil_rock", "rock.danxia.handstencils", tint=(0.95, 0.90, 0.85), keep=0.88, rough_bias=0.04, metallic=0.0, tile_m=1.10),
        "pm_wandjina_slab": PBRMatSpec("pm_wandjina_slab", "rock.sandstone.bedded.red", tint=(0.76, 0.42, 0.30), keep=0.45, rough_bias=0.06, metallic=0.0, wrap_repeat=False, painter=_paint_wandjina_rock_art),
        "pm_rarrk_bark": PBRMatSpec("pm_rarrk_bark", "patterns/painted/rarrk-bark", tint=(0.98, 0.95, 0.90), keep=0.90, rough_bias=0.04, metallic=0.0, tile_m=0.75),
        "pm_juniper_viga": PBRMatSpec("pm_juniper_viga", "bark.juniper", tint=(0.56, 0.38, 0.25), keep=0.62, rough_bias=0.04, metallic=0.0, tile_m=0.85),
        "pm_ironbark_pole": PBRMatSpec("pm_ironbark_pole", "bark.ironbark", tint=(0.44, 0.29, 0.20), keep=0.60, rough_bias=0.04, metallic=0.0, tile_m=0.90),
        "pm_coolamon_burl": PBRMatSpec("pm_coolamon_burl", "wood.carved.reddish", tint=(0.58, 0.32, 0.18), keep=0.62, rough_bias=-0.06, metallic=0.0, tile_m=0.55),
        "pm_willow_wicker": PBRMatSpec("pm_willow_wicker", "fibre.wicker", tint=(0.74, 0.58, 0.38), keep=0.64, rough_bias=0.06, metallic=0.0, tile_m=0.40),
        "pm_pinyon_pitch": PBRMatSpec("pm_pinyon_pitch", "ground.tar.seep", tint=(0.16, 0.12, 0.09), keep=0.52, rough_bias=-0.22, metallic=0.0, tile_m=0.45),
        "pm_muller_granite": PBRMatSpec("pm_muller_granite", "stone.travertine", tint=(0.68, 0.64, 0.58), keep=0.62, rough_bias=0.04, metallic=0.0, tile_m=0.80),
        "pm_obsidian_flaked": PBRMatSpec("pm_obsidian_flaked", "stone.obsidian.pancake_flaked", tint=(0.14, 0.15, 0.17), keep=0.65, rough_bias=-0.20, metallic=0.0, tile_m=0.35),
        "pm_ochre_red": PBRMatSpec("pm_ochre_red", "ground.salt.ochre", tint=(0.76, 0.24, 0.15), keep=0.48, rough_bias=0.10, metallic=0.0, tile_m=0.45),
        "pm_ochre_yellow": PBRMatSpec("pm_ochre_yellow", "ground.salt.ochre", tint=(0.88, 0.66, 0.18), keep=0.48, rough_bias=0.10, metallic=0.0, tile_m=0.45),
        "pm_pipeclay_white": PBRMatSpec("pm_pipeclay_white", "stone.alabaster", tint=(0.94, 0.92, 0.87), keep=0.55, rough_bias=0.14, metallic=0.0, tile_m=0.45),
        "pm_celadonite_teal": PBRMatSpec("pm_celadonite_teal", "rock.malachite", tint=(0.30, 0.62, 0.50), keep=0.55, rough_bias=0.08, metallic=0.0, tile_m=0.45),
        "pm_sinew_cord": PBRMatSpec("pm_sinew_cord", "fibre.rope.twist", tint=(0.78, 0.68, 0.50), keep=0.58, rough_bias=0.04, metallic=0.0, tile_m=0.30),
        "pm_buckskin": PBRMatSpec("pm_buckskin", "leather.buckskin", tint=(0.72, 0.54, 0.36), keep=0.62, rough_bias=0.04, metallic=0.0, tile_m=0.50),
    }


def build_korona_tribal_zero_metal_mats() -> Dict[str, PBRMatSpec]:
    """Korona Tribal & Carnivore Traps: STRICTLY 0.00 metalness (0 iron/copper/bronze) & 0 letters!"""
    return {
        "kor_tepui_quartzite": PBRMatSpec("kor_tepui_quartzite", "rock.quartzite.tepui", tint=(0.68, 0.60, 0.62), keep=0.68, rough_bias=0.04, metallic=0.0, tile_m=1.10),
        "kor_mossy_bark": PBRMatSpec("kor_mossy_bark", "bark.mossy", tint=(0.36, 0.44, 0.28), keep=0.68, rough_bias=0.06, metallic=0.0, tile_m=0.85),
        "kor_cointree_wood": PBRMatSpec("kor_cointree_wood", "wood.gnarled", tint=(0.48, 0.31, 0.20), keep=0.60, rough_bias=0.02, metallic=0.0, tile_m=0.80),
        "kor_obsidian": PBRMatSpec("kor_obsidian", "stone.obsidian", tint=(0.13, 0.14, 0.16), keep=0.62, rough_bias=-0.22, metallic=0.0, tile_m=0.40),
        "kor_wild_silk": PBRMatSpec("kor_wild_silk", "cloth.silk.spider", tint=(0.94, 0.91, 0.80), keep=0.68, rough_bias=-0.10, metallic=0.0, tile_m=0.45),
        "kor_golden_silk": PBRMatSpec("kor_golden_silk", "cloth.silk.golden_cable", tint=(0.95, 0.78, 0.28), keep=0.68, rough_bias=-0.12, metallic=0.0, tile_m=0.40),
        "kor_orchil_cloth": PBRMatSpec("kor_orchil_cloth", "cloth.wool.hoar_orchil", tint=(0.56, 0.22, 0.52), keep=0.65, rough_bias=0.04, metallic=0.0, tile_m=0.55),
        "kor_reed_plaited": PBRMatSpec("kor_reed_plaited", "fibre.reedmat", tint=(0.72, 0.64, 0.42), keep=0.65, rough_bias=0.04, metallic=0.0, tile_m=0.50),
        "kor_rattan_basket": PBRMatSpec("kor_rattan_basket", "fibre.rattan", tint=(0.76, 0.58, 0.36), keep=0.64, rough_bias=0.04, metallic=0.0, tile_m=0.45),
        "kor_liana_cord": PBRMatSpec("kor_liana_cord", "fibre.rope.twist", tint=(0.48, 0.44, 0.28), keep=0.58, rough_bias=0.06, metallic=0.0, tile_m=0.35),
        "kor_chitin_dark": PBRMatSpec("kor_chitin_dark", "chitin.spider", tint=(0.24, 0.16, 0.20), keep=0.62, rough_bias=-0.14, metallic=0.0, tile_m=0.45),
        "kor_bone_warn": PBRMatSpec("kor_bone_warn", "bone.ossuary", tint=(0.88, 0.84, 0.74), keep=0.66, rough_bias=0.04, metallic=0.0, tile_m=0.50),
        "kor_hum_carved": PBRMatSpec("kor_hum_carved", "rock.quartzite.tepui", tint=(0.72, 0.64, 0.64), keep=0.48, rough_bias=0.02, metallic=0.0, wrap_repeat=False, painter=_paint_hum_contour_tablet),
        "kor_xanadui_stele": PBRMatSpec("kor_xanadui_stele", "stone.sandstone.ashlar", tint=(0.68, 0.66, 0.60), keep=0.52, rough_bias=0.06, metallic=0.0, wrap_repeat=False, painter=_paint_xanadui_stele),
        # Carnivore Hazard & Night-Emissive Lacefan Materials
        "kor_pitcher_urn": PBRMatSpec("kor_pitcher_urn", "organic.pitcher.giant", tint=(0.68, 0.20, 0.34), keep=0.68, rough_bias=-0.08, metallic=0.0, tile_m=0.65),
        "kor_pitcher_throat": PBRMatSpec("kor_pitcher_throat", "organic.pitcher.throat", tint=(0.86, 0.42, 0.52), keep=0.68, rough_bias=-0.14, metallic=0.0, tile_m=0.50),
        "kor_tendril_flesh": PBRMatSpec("kor_tendril_flesh", "organic.tendril.banded", tint=(0.44, 0.58, 0.28), keep=0.66, rough_bias=-0.06, metallic=0.0, tile_m=0.45),
        "kor_membrane_intact": PBRMatSpec("kor_membrane_intact", "organic.flesh.cells", tint=(0.48, 0.42, 0.30), keep=0.60, rough_bias=0.04, metallic=0.0, tile_m=0.55),
        "kor_numbthorn_petal": PBRMatSpec("kor_numbthorn_petal", "organic.cap.violet", tint=(0.74, 0.24, 0.68), keep=0.66, rough_bias=-0.10, metallic=0.0, tile_m=0.45),
        "kor_lacefan_glow": PBRMatSpec("kor_lacefan_glow", "ground.mushroom.glow", tint=(0.20, 0.96, 0.78), keep=0.50, rough_bias=-0.16, metallic=0.0, tile_m=0.40, emissive_factor=[0.24, 1.55, 1.18]),
        "kor_peristome_lure": PBRMatSpec("kor_peristome_lure", "organic.pitcher.throat", tint=(0.92, 0.30, 0.74), keep=0.48, rough_bias=-0.18, metallic=0.0, tile_m=0.40, emissive_factor=[1.25, 0.28, 0.95]),
    }


def build_silkhead_zero_iron_mats() -> Dict[str, PBRMatSpec]:
    """Silkhead Guild (`KH6`): STRICTLY 0.00 FERROUS IRON/STEEL — tin-bronze, copper, nephrite, cork-oak, wild-silk, dielectric magnetite!"""
    m = dict(build_korona_tribal_zero_metal_mats())
    m.update({
        "sh_tin_bronze": PBRMatSpec("sh_tin_bronze", "metal.bronze.cast", tint=(0.80, 0.56, 0.28), keep=0.52, rough_bias=-0.06, metallic=0.90, tile_m=0.55),
        "sh_verdigris_bronze": PBRMatSpec("sh_verdigris_bronze", "metal.bronze.verdigris", tint=(0.38, 0.66, 0.56), keep=0.58, rough_bias=0.02, metallic=0.84, tile_m=0.60),
        "sh_copper": PBRMatSpec("sh_copper", "metal.copper.mantra", tint=(0.84, 0.45, 0.25), keep=0.52, rough_bias=-0.06, metallic=0.91, tile_m=0.55),
        "sh_assay_dial": PBRMatSpec("sh_assay_dial", "metal.bronze.cast", tint=(0.78, 0.55, 0.27), keep=0.45, rough_bias=-0.06, metallic=0.90, wrap_repeat=False, painter=_paint_silkhead_bronze_dial),
        "sh_nephrite": PBRMatSpec("sh_nephrite", "stone.nephrite", tint=(0.26, 0.56, 0.40), keep=0.62, rough_bias=-0.14, metallic=0.0, tile_m=0.50),
        "sh_cork_oak": PBRMatSpec("sh_cork_oak", "bark.cork", tint=(0.68, 0.50, 0.33), keep=0.65, rough_bias=0.08, metallic=0.0, tile_m=0.55),
        "sh_lodestone": PBRMatSpec("sh_lodestone", "rock.magnetite", tint=(0.22, 0.23, 0.26), keep=0.55, rough_bias=-0.04, metallic=0.0, tile_m=0.45),
    })
    return m


# ==============================================================================
# 3. QUATERNION, ANIMATED MULTI-NODE SCENE COMPILER & 8-PHASE CLEARANCE AUDITOR
# ==============================================================================

def _quat_axis_angle(axis: Tuple[float, float, float], angle: float) -> List[float]:
    ax = np.asarray(axis, dtype=np.float64)
    n = float(np.linalg.norm(ax))
    if n < 1e-12:
        return [0.0, 0.0, 0.0, 1.0]
    ax /= n
    s = math.sin(0.5 * angle)
    return [float(ax[0] * s), float(ax[1] * s), float(ax[2] * s), float(math.cos(0.5 * angle))]


def _quat_mul(q1: List[float] | np.ndarray, q2: List[float] | np.ndarray) -> np.ndarray:
    x1, y1, z1, w1 = float(q1[0]), float(q1[1]), float(q1[2]), float(q1[3])
    x2, y2, z2, w2 = float(q2[0]), float(q2[1]), float(q2[2]), float(q2[3])
    q = np.array([
        w1 * x2 + x1 * w2 + y1 * z2 - z1 * y2,
        w1 * y2 - x1 * z2 + y1 * w2 + z1 * x2,
        w1 * z2 + x1 * y2 - y1 * x2 + z1 * w2,
        w1 * w2 - x1 * x2 - y1 * y2 - z1 * z2,
    ], dtype=np.float64)
    return q / max(float(np.linalg.norm(q)), 1e-12)


def _rot_from_quat(q: List[float] | np.ndarray) -> np.ndarray:
    x, y, z, w = float(q[0]), float(q[1]), float(q[2]), float(q[3])
    return np.array([
        [1.0 - 2.0 * (y * y + z * z), 2.0 * (x * y - z * w), 2.0 * (x * z + y * w)],
        [2.0 * (x * y + z * w), 1.0 - 2.0 * (x * x + z * z), 2.0 * (y * z - x * w)],
        [2.0 * (x * z - y * w), 2.0 * (y * z + x * w), 1.0 - 2.0 * (x * x + y * y)],
    ], dtype=np.float32)


PoseDict = Dict[str, Tuple[Optional[Tuple[float, float, float]], Optional[List[float]]]]


def _sample_surface_cloud(prims: List[Dict[str, Any]], max_pts: int = 550) -> np.ndarray:
    """Dense vertex + triangle-centroid + edge-midpoint sample cloud for 3D dynamic clearance auditing."""
    chunks: List[np.ndarray] = []
    for p in prims:
        pos = p["pos"]
        tris = p["idx"].reshape(-1, 3)
        v0, v1, v2 = pos[tris[:, 0]], pos[tris[:, 1]], pos[tris[:, 2]]
        chunks.append(pos)
        chunks.append((v0 + v1 + v2) / 3.0)
        chunks.append(0.5 * (v0 + v1))
        chunks.append(0.5 * (v1 + v2))
        chunks.append(0.5 * (v2 + v0))
    pts = np.vstack(chunks).astype(np.float32)
    if len(pts) > max_pts:
        step = max(1, len(pts) // max_pts)
        pts = pts[::step]
    return pts


class AnimatedRigScene:
    def __init__(self, root_name: str, mat_specs: Dict[str, PBRMatSpec]) -> None:
        self.root_name = root_name
        self.mat_specs = mat_specs
        self.nodes: List[Dict[str, Any]] = [{
            "name": root_name,
            "translation": [0.0, 0.0, 0.0],
            "rotation": [0.0, 0.0, 0.0, 1.0],
            "children": [],
        }]
        self._name_to_idx: Dict[str, int] = {root_name: 0}
        self._visual_builders: Dict[int, MultiMatMeshBuilder] = {}
        self._collider_specs: Dict[int, Tuple[Tuple[float, float, float], float, float, float]] = {}
        self._clips: List[Dict[str, Any]] = []

    def new_mesh(self, label: str) -> MultiMatMeshBuilder:
        return MultiMatMeshBuilder(label, self.mat_specs)

    def add_empty(
        self, name: str, parent: int = 0,
        translation: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        rotation_quat: Optional[List[float]] = None,
    ) -> int:
        assert name not in self._name_to_idx, f"Duplicate node {name!r} in {self.root_name}"
        ni = len(self.nodes)
        self.nodes.append({
            "name": name,
            "translation": [float(c) for c in translation],
            "rotation": [0.0, 0.0, 0.0, 1.0] if rotation_quat is None else [float(c) for c in rotation_quat],
        })
        self._name_to_idx[name] = ni
        self.nodes[parent].setdefault("children", []).append(ni)
        return ni

    def add_visual(
        self, name: str, builder: MultiMatMeshBuilder, parent: int = 0,
        translation: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        rotation_quat: Optional[List[float]] = None,
    ) -> int:
        ni = self.add_empty(name, parent=parent, translation=translation, rotation_quat=rotation_quat)
        self._visual_builders[ni] = builder
        return ni

    def add_collider_box(
        self, name: str, size_whd: Tuple[float, float, float],
        y0: float = 0.0, cx: float = 0.0, cz: float = 0.0, parent: int = 0,
    ) -> int:
        assert name.lower().endswith("-convcolonly"), f"Collider {name!r} must end with -convcolonly"
        ni = self.add_empty(name, parent=parent)
        self._collider_specs[ni] = (size_whd, y0, cx, cz)
        return ni

    def add_clip(self, clip_name: str, duration: float, n_frames: int, loop: bool, pose_fn: Callable[[float], PoseDict]) -> None:
        self._clips.append({"name": clip_name, "duration": duration, "n_frames": n_frames, "loop": loop, "pose_fn": pose_fn})

    def _world_visual_points(self, compiled: Dict[int, List[Dict[str, Any]]]) -> np.ndarray:
        pts: List[np.ndarray] = []

        def _walk(ni: int, pr: np.ndarray, pp: np.ndarray) -> None:
            nd = self.nodes[ni]
            tr = np.asarray(nd["translation"], dtype=np.float32)
            wr = pr @ _rot_from_quat(nd["rotation"])
            wp = pp + pr @ tr
            if ni in compiled:
                for p in compiled[ni]:
                    pts.append(p["pos"] @ wr.T + wp)
            for ch in nd.get("children", []):
                _walk(int(ch), wr, wp)

        _walk(0, np.eye(3, dtype=np.float32), np.zeros(3, dtype=np.float32))
        return np.vstack(pts)

    def fit_to_target_wdh(self, target_wdh: Tuple[float, float, float]) -> None:
        tmp_compiled = {ni: b.compile_primitives() for ni, b in self._visual_builders.items()}
        all_p = self._world_visual_points(tmp_compiled)
        bmin, bmax = all_p.min(axis=0), all_p.max(axis=0)
        span = np.maximum(bmax - bmin, 1e-5)
        tw, td, th = target_wdh
        sx, sy, sz = tw / float(span[0]), th / float(span[1]), td / float(span[2])
        scale = np.array([sx, sy, sz], dtype=np.float32)
        inv_s = np.array([1.0 / sx, 1.0 / sy, 1.0 / sz], dtype=np.float32)
        cx, cz = 0.5 * float(bmin[0] + bmax[0]), 0.5 * float(bmin[2] + bmax[2])
        shift0 = np.array([-cx, -float(bmin[1]), -cz], dtype=np.float32)

        for ni, b in self._visual_builders.items():
            for m in b._pos:
                for i in range(len(b._pos[m])):
                    b._pos[m][i] = b._pos[m][i] * scale
                    n = b._nrm[m][i] * inv_s
                    nl = np.linalg.norm(n, axis=-1, keepdims=True)
                    b._nrm[m][i] = np.where(nl > 1e-8, n / np.maximum(nl, 1e-8), n)

        root_children = set(self.nodes[0].get("children", []))
        for ni in range(1, len(self.nodes)):
            nd = self.nodes[ni]
            nm = str(nd["name"])
            if nm.startswith("Anchor_"):
                continue
            t = np.asarray(nd["translation"], dtype=np.float32)
            t = (t + shift0) * scale if ni in root_children else (t * scale)
            nd["translation"] = [float(t[0]), float(t[1]), float(t[2])]

        re_compiled = {ni: b.compile_primitives() for ni, b in self._visual_builders.items()}
        p2 = self._world_visual_points(re_compiled)
        dy_fix = -float(p2[:, 1].min())
        if abs(dy_fix) > 1e-6:
            for ch in self.nodes[0].get("children", []):
                nm = str(self.nodes[ch]["name"])
                if not nm.startswith("Anchor_") and ch not in self._collider_specs:
                    self.nodes[ch]["translation"][1] += dy_fix

    def audit_8phase_clearance(
        self, out_nodes: List[Dict[str, Any]], compiled: Dict[int, List[Dict[str, Any]]], min_clear_m: float = 0.050,
    ) -> Tuple[float, float]:
        """Evaluates 8 phases across all clips (`idle_loop`, `work_cycle`, `interact_burst`), verifying:
           1. Dynamic ground clearance (`anim_min_y >= -0.0005 m`)
           2. Pairwise 3D surface clearance (`>= min_clear_m`, i.e. >= 5.0 cm) between every animated node
              and all static/other visual nodes!"""
        local_clouds = {ni: _sample_surface_cloud(prims) for ni, prims in compiled.items()}
        vis_nis = sorted(local_clouds.keys())
        anim_names: Set[str] = set()
        for cl in self._clips:
            anim_names.update(cl["pose_fn"](0.0).keys())
        anim_nis = {self._name_to_idx[nm] for nm in anim_names}

        worst_clear = 999.0
        worst_pair = ("", "")
        global_min_y = 999.0

        for cl in self._clips:
            pose_fn = cl["pose_fn"]
            for step_i in range(8):
                u = step_i / 8.0
                fr = pose_fn(u)
                world_clouds: Dict[int, np.ndarray] = {}

                def _walk_pose(ni: int, pr: np.ndarray, pp: np.ndarray, inherited_anim: bool) -> Tuple[Dict[int, bool], None]:
                    nd = out_nodes[ni]
                    nm = str(nd["name"])
                    rt = np.asarray(nd["translation"], dtype=np.float64)
                    rq = np.asarray(nd["rotation"], dtype=np.float64)
                    is_anim = inherited_anim or (ni in anim_nis)
                    if nm in fr:
                        dt, dq = fr[nm]
                        if dt is not None:
                            rt = rt + np.asarray(dt, dtype=np.float64)
                        if dq is not None:
                            rq = _quat_mul(rq, dq)
                    wr = pr @ _rot_from_quat(rq)
                    wp = pp + (pr @ rt.astype(np.float32))
                    if ni in local_clouds:
                        wc = local_clouds[ni] @ wr.T + wp
                        world_clouds[ni] = wc
                    for ch in nd.get("children", []):
                        _walk_pose(int(ch), wr, wp, is_anim)
                    return {}, None

                _walk_pose(0, np.eye(3, dtype=np.float32), np.zeros(3, dtype=np.float32), False)
                for ni, wc in world_clouds.items():
                    global_min_y = min(global_min_y, float(wc[:, 1].min()))

                for idx_a, ni_a in enumerate(vis_nis):
                    for ni_b in vis_nis[idx_a + 1:]:
                        if (ni_a not in anim_nis) and (ni_b not in anim_nis):
                            continue
                        ca, cb = world_clouds[ni_a], world_clouds[ni_b]
                        diff = ca[:, None, :] - cb[None, :, :]
                        dmin = float(np.sqrt(np.min(np.sum(diff * diff, axis=-1))))
                        if dmin < worst_clear:
                            worst_clear = dmin
                            worst_pair = (str(out_nodes[ni_a]["name"]), str(out_nodes[ni_b]["name"]))

        assert global_min_y >= -1e-3, f"{self.root_name}: animated geometry dips underground (min_y={global_min_y:.4f} m)!"
        assert worst_clear >= min_clear_m, (
            f"{self.root_name}: dynamic self-clipping clearance {worst_clear * 100.0:.2f} cm < {min_clear_m * 100.0:.1f} cm "
            f"between {worst_pair[0]} and {worst_pair[1]}!"
        )
        return worst_clear, global_min_y

    def export_glb(
        self, out_path: Path, target_wdh: Tuple[float, float, float],
        expected_clips: Optional[List[str]] = None, min_clear_m: float = 0.050,
    ) -> Dict[str, Any]:
        self.fit_to_target_wdh(target_wdh)

        compiled: Dict[int, List[Dict[str, Any]]] = {}
        used_mats: List[str] = []
        used_set: Set[str] = set()
        for ni, b in self._visual_builders.items():
            prims = b.compile_primitives()
            compiled[ni] = prims
            for pr in prims:
                mn = str(pr["material"])
                if mn not in used_set:
                    used_set.add(mn)
                    used_mats.append(mn)
        assert used_mats, f"{out_path}: no visual materials"

        pts_final = self._world_visual_points(compiled)
        bmin, bmax = pts_final.min(axis=0), pts_final.max(axis=0)
        assert abs(float(bmin[1])) <= 1e-4, f"{out_path.name}: min_y={bmin[1]} violates 0.00000"

        out_nodes = [json.loads(json.dumps(nd)) for nd in self.nodes]
        min_clear, anim_min_y = self.audit_8phase_clearance(out_nodes, compiled, min_clear_m=min_clear_m)

        spec_by_mname = {f"mat_{s.name}": s for s in self.mat_specs.values()}
        bin_chunks: List[bytes] = []
        buffer_views: List[Dict[str, Any]] = []
        accessors: List[Dict[str, Any]] = []
        byte_offset = 0

        def _bv(raw: bytes, target: Optional[int] = None) -> int:
            nonlocal byte_offset
            pad = (4 - (len(raw) % 4)) % 4
            idx = len(buffer_views)
            e: Dict[str, Any] = {"buffer": 0, "byteOffset": byte_offset, "byteLength": len(raw)}
            if target is not None:
                e["target"] = target
            buffer_views.append(e)
            bin_chunks.append(raw + (b"\x00" * pad))
            byte_offset += len(raw) + pad
            return idx

        def _acc(arr: np.ndarray, comp: int, atype: str, target: Optional[int], minmax: bool = False) -> int:
            ac = np.ascontiguousarray(arr)
            if np.issubdtype(ac.dtype, np.floating):
                assert np.all(np.isfinite(ac)), f"NaN/Inf in {out_path.name}"
            bv_i = _bv(ac.tobytes(), target=target)
            entry: Dict[str, Any] = {"bufferView": bv_i, "byteOffset": 0, "componentType": comp, "count": int(len(ac)), "type": atype}
            if minmax:
                fl = ac.reshape(len(ac), -1)
                entry["min"] = [float(fl[:, 0].min())] if fl.shape[1] == 1 else [float(x) for x in fl.min(axis=0)]
                entry["max"] = [float(fl[:, 0].max())] if fl.shape[1] == 1 else [float(x) for x in fl.max(axis=0)]
            idx = len(accessors)
            accessors.append(entry)
            return idx

        samplers = [
            {"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497},
            {"magFilter": 9729, "minFilter": 9987, "wrapS": 33071, "wrapT": 33071},
        ]
        images, textures, materials_list = [], [], []
        mat_idx_map: Dict[str, int] = {}
        img_dedup: Dict[bytes, int] = {}
        tex_dedup: Dict[Tuple[int, int], int] = {}

        for mname in used_mats:
            mspec = spec_by_mname[mname]
            alb_jpg, orm_jpg, nrm_jpg = bake_pbr_textures(mspec)
            samp_i = 0 if mspec.wrap_repeat else 1
            t_ids = []
            for sfx, jb in (("albedo", alb_jpg), ("orm", orm_jpg), ("normal", nrm_jpg)):
                ii = img_dedup.get(jb)
                if ii is None:
                    ii = len(images)
                    images.append({"name": f"{mspec.name}_{sfx}", "bufferView": _bv(jb, None), "mimeType": "image/jpeg"})
                    img_dedup[jb] = ii
                tk = (samp_i, ii)
                ti = tex_dedup.get(tk)
                if ti is None:
                    ti = len(textures)
                    textures.append({"sampler": samp_i, "source": ii})
                    tex_dedup[tk] = ti
                t_ids.append(ti)

            me: Dict[str, Any] = {
                "name": mname,
                "pbrMetallicRoughness": {
                    "baseColorFactor": [1.0, 1.0, 1.0, float(mspec.base_alpha)],
                    "baseColorTexture": {"index": t_ids[0]},
                    "metallicFactor": 1.0,
                    "roughnessFactor": 1.0,
                    "metallicRoughnessTexture": {"index": t_ids[1]},
                },
                "normalTexture": {"index": t_ids[2], "scale": 1.0},
                "occlusionTexture": {"index": t_ids[1], "strength": 0.85},
                "doubleSided": bool(mspec.double_sided),
            }
            if mspec.emissive_factor is not None:
                me["emissiveFactor"] = [float(x) for x in mspec.emissive_factor]
                me["emissiveTexture"] = {"index": t_ids[0]}
            mat_idx_map[mname] = len(materials_list)
            materials_list.append(me)

        meshes_list: List[Dict[str, Any]] = []
        vis_tris = 0
        for ni, prims in compiled.items():
            g_prims = []
            for p in prims:
                pos, idx = p["pos"], p["idx"]
                ap = _acc(pos, 5126, "VEC3", 34962, minmax=True)
                an = _acc(p["nrm"], 5126, "VEC3", 34962)
                at = _acc(p["tan"], 5126, "VEC4", 34962)
                au = _acc(p["uv"], 5126, "VEC2", 34962)
                ai = _acc(idx.astype(np.uint16), 5123, "SCALAR", 34963) if len(pos) <= 65535 else _acc(idx.astype(np.uint32), 5125, "SCALAR", 34963)
                vis_tris += len(idx) // 3
                g_prims.append({
                    "attributes": {"POSITION": ap, "NORMAL": an, "TANGENT": at, "TEXCOORD_0": au},
                    "indices": ai,
                    "material": mat_idx_map[str(p["material"])],
                    "mode": 4,
                })
            mi = len(meshes_list)
            meshes_list.append({"name": f"{out_nodes[ni]['name']}Mesh", "primitives": g_prims})
            out_nodes[ni]["mesh"] = mi

        for ni, (sz_whd, cy0, ccx, ccz) in self._collider_specs.items():
            col = build_convex_box_collider(sz_whd, y0=cy0, cx=ccx, cz=ccz)
            ap = _acc(col["pos"], 5126, "VEC3", 34962, minmax=True)
            an = _acc(col["nrm"], 5126, "VEC3", 34962)
            at = _acc(col["tan"], 5126, "VEC4", 34962)
            au = _acc(col["uv"], 5126, "VEC2", 34962)
            ai = _acc(col["idx"].astype(np.uint16), 5123, "SCALAR", 34963)
            mi = len(meshes_list)
            meshes_list.append({
                "name": f"{out_nodes[ni]['name']}Mesh",
                "primitives": [{"attributes": {"POSITION": ap, "NORMAL": an, "TANGENT": at, "TEXCOORD_0": au}, "indices": ai, "material": 0, "mode": 4}],
            })
            out_nodes[ni]["mesh"] = mi

        for nd in out_nodes:
            if not nd.get("children"):
                nd.pop("children", None)

        animations: List[Dict[str, Any]] = []
        for cl in self._clips:
            n_fr = int(cl["n_frames"])
            times = np.linspace(0.0, float(cl["duration"]), n_fr, dtype=np.float32)
            u_vals = np.linspace(0.0, 1.0, n_fr, dtype=np.float64)
            pose_fn = cl["pose_fn"]
            s0 = pose_fn(0.0)
            trs_map: Dict[str, List[np.ndarray]] = {nm: [] for nm, (dt, _) in s0.items() if dt is not None}
            rot_map: Dict[str, List[np.ndarray]] = {nm: [] for nm, (_, dq) in s0.items() if dq is not None}

            for u in u_vals:
                fr = pose_fn(float(u))
                for nm in s0:
                    ni = self._name_to_idx[nm]
                    rt = np.asarray(out_nodes[ni]["translation"], dtype=np.float64)
                    rq = np.asarray(out_nodes[ni]["rotation"], dtype=np.float64)
                    dt, dq = fr[nm]
                    if nm in trs_map and dt is not None:
                        trs_map[nm].append((rt + np.asarray(dt, dtype=np.float64)).astype(np.float32))
                    if nm in rot_map and dq is not None:
                        qa = _quat_mul(rq, dq)
                        if rot_map[nm] and float(np.dot(rot_map[nm][-1], qa)) < 0.0:
                            qa = -qa
                        rot_map[nm].append(qa.astype(np.float32))

            ta = _acc(times, 5126, "SCALAR", None, minmax=True)
            samps, chans = [], []
            for nm, arr_l in trs_map.items():
                va = _acc(np.vstack(arr_l), 5126, "VEC3", None, minmax=True)
                samps.append({"input": ta, "output": va, "interpolation": "LINEAR"})
                chans.append({"sampler": len(samps) - 1, "target": {"node": self._name_to_idx[nm], "path": "translation"}})
            for nm, arr_l in rot_map.items():
                qa = _acc(np.vstack(arr_l), 5126, "VEC4", None)
                samps.append({"input": ta, "output": qa, "interpolation": "LINEAR"})
                chans.append({"sampler": len(samps) - 1, "target": {"node": self._name_to_idx[nm], "path": "rotation"}})
            animations.append({"name": cl["name"], "samplers": samps, "channels": chans, "extras": {"loop": bool(cl["loop"])}})

        if expected_clips is not None:
            assert [a["name"] for a in animations] == expected_clips, f"{out_path.name}: clips {[a['name'] for a in animations]} != {expected_clips}"

        gltf: Dict[str, Any] = {
            "asset": {"version": "2.0", "generator": "Krator build_cluster3_stations_and_traps.py"},
            "scene": 0,
            "scenes": [{"name": self.root_name, "nodes": [0]}],
            "nodes": out_nodes,
            "meshes": meshes_list,
            "materials": materials_list,
            "textures": textures,
            "images": images,
            "samplers": samplers,
            "accessors": accessors,
            "bufferViews": buffer_views,
            "buffers": [{"byteLength": byte_offset}],
        }
        if animations:
            gltf["animations"] = animations

        jb_raw = json.dumps(gltf, separators=(",", ":"), allow_nan=False).encode("utf-8")
        j_pad = (4 - (len(jb_raw) % 4)) % 4
        json_chunk = jb_raw + (b" " * j_pad)
        bin_blob = b"".join(bin_chunks)
        assert len(bin_blob) == byte_offset

        total_len = 12 + 8 + len(json_chunk) + 8 + len(bin_blob)
        out_path.parent.mkdir(parents=True, exist_ok=True)
        with open(out_path, "wb") as f:
            f.write(struct.pack("<III", 0x46546C67, 2, total_len))
            f.write(struct.pack("<II", len(json_chunk), 0x4E4F534A))
            f.write(json_chunk)
            f.write(struct.pack("<II", len(bin_blob), 0x004E4942))
            f.write(bin_blob)

        assert_glb_100pct_pbr(out_path)
        span = bmax - bmin
        return {
            "name": self.root_name,
            "path": str(out_path.relative_to(REPO_ROOT)).replace("\\", "/"),
            "tris": vis_tris,
            "kb": total_len / 1024.0,
            "wdh": (float(span[0]), float(span[2]), float(span[1])),
            "min_y": float(bmin[1]),
            "anim_min_y": anim_min_y,
            "min_clear_cm": min_clear * 100.0,
            "mats": used_mats,
        }


def _add_tri_clips(
    rig: AnimatedRigScene,
    idle_fn: Callable[[float], PoseDict],
    work_fn: Callable[[float], PoseDict],
    burst_fn: Callable[[float], PoseDict],
    durs: Tuple[float, float, float] = (4.4, 2.8, 2.0),
) -> None:
    rig.add_clip("idle_loop", durs[0], 25, True, idle_fn)
    rig.add_clip("work_cycle", durs[1], 25, True, work_fn)
    rig.add_clip("interact_burst", durs[2], 21, False, burst_fn)


# ==============================================================================
# 4. BUILD ALL 9 CLUSTER 3 ANIMATED HERO STATIONS
# ==============================================================================

def build_9_cluster3_hero_stations(
    br_mats: Dict[str, PBRMatSpec],
    pm_mats: Dict[str, PBRMatSpec],
    kor_mats: Dict[str, PBRMatSpec],
    sh_mats: Dict[str, PBRMatSpec],
) -> List[Dict[str, Any]]:
    req_clips = ["idle_loop", "work_cycle", "interact_burst"]
    results: List[Dict[str, Any]] = []

    # --------------------------------------------------------------------------
    # 1. br_mav_baobab_crawler_capstan_rig (4.80 x 4.80 x 4.20 m)
    #    Hollow-baobab `brtWhim` lift at Mav's Refuge, Girder & Pinnacle Rock (0 electricity, 0 IC engines)
    #    100% connected load paths: piers carry cross-beams, clevis carries sheave, fairlead captures rope!
    # --------------------------------------------------------------------------
    rig = AnimatedRigScene("br_mav_baobab_crawler_capstan_rig", br_mats)
    base = rig.new_mesh("BaobabCapstanBase")
    # Dressed basalt ring curb (4.80 x 4.80 m)
    base.add_cylinder("br_basalt_stone", 2.40, 2.34, 0.24, n_seg=24, center=(0.0, 0.12, 0.0))
    # 5 Fluted baobab buttress piers aligned directly beneath the E-W & N-S headframe beams (leaving +Z walk-up & lift bay open!)
    pier_coords = [(-1.86, 0.0), (1.86, 0.0), (0.0, -1.86), (-1.36, -1.36), (1.36, -1.36)]
    for px, pz in pier_coords:
        base.add_lathe("br_baobab_bark", [(0.35, 0.20), (0.29, 1.90), (0.25, 3.86), (0.22, 4.02), (0.0, 4.06)],
                       n_seg=10, offset=(px, 0.0, pz))
        base.add_sphere("br_glow_fungus", 0.14, center=(px * 0.86, 1.95, pz * 0.86), scale_xyz=(1.3, 0.42, 1.1))
    # Perimeter timber girt braces tying all 5 baobab piers into a rigid collar at y = 3.74 m
    for (ax, az), (bx, bz) in [((-1.86, 0.0), (-1.36, -1.36)), ((-1.36, -1.36), (0.0, -1.86)),
                               ((0.0, -1.86), (1.36, -1.36)), ((1.36, -1.36), (1.86, 0.0))]:
        base.add_tube_between("br_ironbark", (ax, 3.74, az), (bx, 3.74, bz), 0.095, 0.095, n_seg=8)
    # Mortised bolster corbels on the -X, +X & -Z piers directly supporting the overhead cross-beams
    for sx_b in (-1.82, 1.82):
        base.add_box("br_carved_timber", (0.64, 0.16, 0.44), center=(sx_b, 3.82, 0.0))
    base.add_box("br_carved_timber", (0.44, 0.16, 0.64), center=(0.0, 3.92, -1.82))
    # Overhead E-W arch beam (y = 3.84..4.08 m) resting squarely on ±X piers + N-S spine beam (y = 3.96..4.20 m) from -Z pier out over +Z sheave!
    base.add_box("br_ironbark", (4.16, 0.24, 0.36), center=(0.0, 3.96, 0.0))
    base.add_box("br_carved_timber", (0.36, 0.24, 3.98), center=(0.0, 4.08, -0.04))
    # Twin diagonal knee-braces from E-W arch beam out to the cantilevered +Z hoist boom
    for sx_k in (-0.52, 0.52):
        base.add_tube_between("br_ironwood", (sx_k, 3.94, 0.06), (0.0, 4.02, 1.24), 0.075, 0.065, n_seg=8)
    # Three-Claw emblem mounted on a carved backing board embedded into the rear -Z baobab pier (zero floating!)
    base.add_box("br_carved_timber", (0.74, 0.74, 0.12), center=(0.0, 2.25, -1.60))
    base.add_quad_panel("br_threeclaw_emblem", 0.66, 0.66, center=(0.0, 2.25, -1.535))
    # Lower basalt pintle socket (y = 0.24..0.50 m) & upper hollow bronze journal collar (r_in = 0.20 m at y = 3.78 m) capturing the spindle!
    base.add_cylinder("br_basalt_stone", 0.38, 0.30, 0.26, n_seg=16, center=(0.0, 0.37, 0.0))
    base.add_torus("br_bronze_fitting", 0.238, 0.036, n_maj=16, n_min=6, axis="y", offset=(0.0, 3.79, 0.0))
    # Forged bronze & ironwood clevis hanger fork bolted under the +Z boom tip (z = 1.64 m) carrying `Node_OverheadSheave` + lower rope fairlead!
    for sx_c in (-0.112, 0.112):
        base.add_box("br_bronze_fitting", (0.040, 0.62, 0.15), center=(sx_c, 3.74, 1.64))
        base.add_cylinder("br_bronze_fitting", 0.055, 0.055, 0.036, n_seg=12, axis="x", center=(sx_c * 1.18, 3.58, 1.64))
        base.add_tube_between("br_bronze_fitting", (sx_c, 3.45, 1.64), (0.092 * (-1.0 if sx_c < 0 else 1.0), 3.22, 1.64), 0.022, 0.020, n_seg=6)
    base.add_torus("br_bronze_fitting", 0.088, 0.018, n_maj=14, n_min=6, axis="y", offset=(0.0, 3.22, 1.64))
    # Taut golden spider-silk haul line running from above the winding barrel up into the boom fairlead eye
    base.add_cylinder("br_bronze_fitting", 0.055, 0.055, 0.12, n_seg=10, center=(0.0, 3.92, 1.34))
    base.add_tube_between("br_golden_cable", (0.0, 2.74, 0.42), (0.0, 3.89, 1.34), 0.020, 0.020, n_seg=8)
    rig.add_visual("BaobabWhimBase", base)

    # Articulated Central Capstan Spindle & Longcrawler Chitin Sweep Yoke (`Node_WhimSweep` at (0.0, 0.56, 0.0))
    sweep = rig.new_mesh("WhimSweep")
    sweep.add_cylinder("br_ironwood", 0.175, 0.142, 3.22, n_seg=14, center=(0.0, 1.61, 0.0))
    sweep.add_cylinder("br_golden_cable", 0.33, 0.33, 0.72, n_seg=16, center=(0.0, 1.88, 0.0))
    for sy_f in (1.48, 2.28):
        sweep.add_cylinder("br_carved_timber", 0.42, 0.42, 0.08, n_seg=16, center=(0.0, sy_f, 0.0))
    for sgn in (-1.0, 1.0):
        sweep.add_tube_between("br_ironwood", (0.0, 0.42, 0.0), (sgn * 0.92, 0.38, 0.0), 0.065, 0.052, n_seg=8)
        sweep.add_torus("br_chitin_crawler", 0.16, 0.034, n_maj=12, n_min=6, axis="z", arc0=0.0, arc1=math.pi,
                        offset=(sgn * 0.90, 0.28, 0.0))
    rig.add_visual("Node_WhimSweep", sweep, translation=(0.0, 0.56, 0.0))

    # Articulated Overhead Headframe Sheave Wheel (`Node_OverheadSheave` captured inside clevis at (0.0, 3.58, 1.64))
    sheave = rig.new_mesh("OverheadSheave")
    sheave.add_torus("br_bronze_fitting", 0.20, 0.032, n_maj=16, n_min=6, axis="x")
    sheave.add_cylinder("br_ironwood", 0.165, 0.165, 0.068, n_seg=14, axis="x")
    rig.add_visual("Node_OverheadSheave", sheave, translation=(0.0, 3.58, 1.64))

    # Articulated Rattan & Bone Freight Lift Basket (`Node_LiftBasket` at (0.0, 1.76, 1.64) — cable telescopes inside bronze fairlead at y = 3.22 m!)
    bsk = rig.new_mesh("LiftBasket")
    bsk.add_lathe("br_rattan_wicker", [(0.0, -0.38), (0.38, -0.38), (0.44, 0.18), (0.38, 0.18), (0.34, -0.30), (0.0, -0.30)], n_seg=14)
    bsk.add_torus("br_rawhide_lash", 0.42, 0.024, n_maj=14, n_min=5, offset=(0.0, 0.18, 0.0))
    for ka in range(4):
        a = (ka + 0.5) * TAU / 4.0
        bsk.add_tube_between("br_golden_cable", (0.38 * math.sin(a), 0.19, 0.38 * math.cos(a)), (0.0, 0.74, 0.0), 0.016, n_seg=6)
    bsk.add_tube_between("br_golden_cable", (0.0, 0.74, 0.0), (0.0, 1.44, 0.0), 0.018, n_seg=8)
    rig.add_visual("Node_LiftBasket", bsk, translation=(0.0, 1.76, 1.64))

    rig.add_collider_box("BaobabCapstanCol-convcolonly", (4.30, 3.80, 4.30), y0=0.0)
    rig.add_empty("Pivot_TealLightPane", translation=(0.0, 2.35, -1.65))
    rig.add_empty("Anchor_Operator_0", translation=(1.35, 0.0, 1.75))
    rig.add_empty("Anchor_Player", translation=(-1.25, 0.0, 1.85))

    def _br1_pose(turns: int, lift: float):
        def _fn(u: float) -> PoseDict:
            ph = TAU * turns * u
            dy = lift * math.sin(TAU * u)
            return {
                "Node_WhimSweep": (None, _quat_axis_angle((0.0, 1.0, 0.0), ph)),
                "Node_OverheadSheave": (None, _quat_axis_angle((1.0, 0.0, 0.0), 2.0 * ph)),
                "Node_LiftBasket": ((0.0, dy, 0.0), _quat_axis_angle((0.0, 1.0, 0.0), 0.08 * math.sin(TAU * u))),
            }
        return _fn

    _add_tri_clips(rig, _br1_pose(1, 0.04), _br1_pose(1, 0.07), _br1_pose(2, 0.09), durs=(5.2, 3.2, 2.2))
    results.append(rig.export_glb(OUT_BR / "br_mav_baobab_crawler_capstan_rig.glb", (4.80, 4.80, 4.20), req_clips))

    # --------------------------------------------------------------------------
    # 2. br_silk_loft_giant_reel_rig (3.20 x 2.10 x 2.80 m)
    #    Giant Arachneapolita spider-silk reeling frame
    # --------------------------------------------------------------------------
    rig = AnimatedRigScene("br_silk_loft_giant_reel_rig", br_mats)
    base = rig.new_mesh("SilkReelFrame")
    base.add_box("br_basalt_stone", (3.20, 0.20, 2.10), center=(0.0, 0.10, 0.0))
    # Twin heavy carved ironwood A-frame uprights at x = -1.36 and +1.36 m (reel spans x = -1.08..+1.08 -> 28 cm clear!)
    for sx in (-1.36, 1.36):
        base.add_tube_between("br_ironwood", (sx, 0.20, -0.82), (sx, 2.68, 0.0), 0.085, 0.068, n_seg=8)
        base.add_tube_between("br_ironwood", (sx, 0.20, +0.82), (sx, 2.68, 0.0), 0.085, 0.068, n_seg=8)
        base.add_box("br_bone_inlay", (0.18, 0.16, 1.10), center=(sx, 1.15, 0.0))
        # Top cap finial reaching y = 2.80 m
        base.add_sphere("br_bone_trophy", 0.11, center=(sx, 2.72, 0.0), scale_xyz=(0.9, 1.1, 0.9))
    # Low warm stone cocoon-degumming basin at front-bottom (y = 0.20..0.62 m, z = +0.58 m — well below reel r=0.82 at y=1.82!)
    base.add_box("br_basalt_stone", (2.10, 0.40, 0.56), center=(0.0, 0.40, 0.62))
    for cx_c in (-0.65, -0.22, 0.22, 0.65):
        base.add_sphere("br_spider_silk", 0.10, center=(cx_c, 0.64, 0.62), scale_xyz=(1.3, 0.85, 0.95))
    base.add_sphere("br_glow_fungus", 0.12, center=(-1.36, 1.95, 0.42), scale_xyz=(1.2, 0.45, 1.0))
    rig.add_visual("SilkLoftTrestle", base)

    # Articulated Giant 6-Arm Spider-Silk Swift Reel (`Node_GiantSilkReel` at (0.0, 1.84, -0.06))
    reel = rig.new_mesh("GiantSilkReel")
    reel.add_cylinder("br_ironwood", 0.09, 0.09, 2.16, n_seg=12, axis="x")
    for sx_h in (-0.92, 0.0, 0.92):
        for ka in range(6):
            a = ka * TAU / 6.0
            reel.add_tube_between("br_carved_timber", (sx_h, 0.0, 0.0), (sx_h, 0.78 * math.cos(a), 0.78 * math.sin(a)), 0.032, n_seg=6)
    for ka in range(6):
        a = ka * TAU / 6.0
        reel.add_tube_between("br_bone_trophy", (-1.02, 0.78 * math.cos(a), 0.78 * math.sin(a)),
                              (+1.02, 0.78 * math.cos(a), 0.78 * math.sin(a)), 0.028, n_seg=8)
    # Broad skein bands of lustrous golden & white spider-silk wound around swift
    for sx_s, smat in ((-0.62, "br_golden_cable"), (0.0, "br_spider_silk"), (0.62, "br_golden_cable")):
        reel.add_annulus(smat, 0.70, 0.76, sx_s - 0.18, sx_s + 0.18, n_seg=6, axis="x", smooth=False)
    rig.add_visual("Node_GiantSilkReel", reel, translation=(0.0, 1.84, -0.06))

    # Articulated Bone-Eye Traverse Guide Bar (`Node_TraverseGuide` at (0.0, 0.92, 0.56), >= 22 cm clear of basin & reel!)
    trav = rig.new_mesh("TraverseGuide")
    trav.add_box("br_bone_inlay", (1.68, 0.065, 0.075), center=(0.0, 0.0, 0.0))
    for gx in (-0.62, 0.0, 0.62):
        trav.add_torus("br_bone_trophy", 0.055, 0.015, n_maj=10, n_min=5, axis="z", offset=(gx, 0.08, 0.0))
    rig.add_visual("Node_TraverseGuide", trav, translation=(0.0, 0.92, 0.56))

    # Articulated Foot-Treadle Lever (`Node_FootTreadle` at (0.0, 0.34, -0.72), rear lane clear of basin!)
    trd = rig.new_mesh("FootTreadle")
    trd.add_box("br_ironwood", (1.45, 0.06, 0.24), center=(0.0, 0.0, 0.0))
    rig.add_visual("Node_FootTreadle", trd, translation=(0.0, 0.38, -0.72))

    rig.add_collider_box("SilkGiantReelCol-convcolonly", (2.95, 2.55, 1.90), y0=0.0)
    rig.add_empty("Anchor_Operator_0", translation=(0.0, 0.0, 1.28))
    rig.add_empty("Anchor_Player", translation=(1.15, 0.0, 1.25))

    def _br2_pose(turns: int, trav_dx: float, trd_ang: float):
        def _fn(u: float) -> PoseDict:
            ph = TAU * turns * u
            return {
                "Node_GiantSilkReel": (None, _quat_axis_angle((1.0, 0.0, 0.0), ph)),
                "Node_TraverseGuide": ((trav_dx * math.sin(TAU * u), 0.0, 0.0), None),
                "Node_FootTreadle": (None, _quat_axis_angle((1.0, 0.0, 0.0), trd_ang * math.sin(ph))),
            }
        return _fn

    _add_tri_clips(rig, _br2_pose(1, 0.08, 0.06), _br2_pose(2, 0.22, 0.16), _br2_pose(3, 0.28, 0.22), durs=(4.6, 2.8, 2.0))
    results.append(rig.export_glb(OUT_BR / "br_silk_loft_giant_reel_rig.glb", (3.20, 2.10, 2.80), req_clips))

    # --------------------------------------------------------------------------
    # 3. br_pinnacle_cliff_roost_hoist_rig (3.40 x 2.60 x 3.80 m)
    #    Flyer cliff-roost crane hoist (Pinnacle Rock Wingclaw / Quetzal eyrie)
    # --------------------------------------------------------------------------
    rig = AnimatedRigScene("br_pinnacle_cliff_roost_hoist_rig", br_mats)
    base = rig.new_mesh("RoostHoistBase")
    base.add_box("br_basalt_stone", (3.40, 0.26, 2.60), center=(0.0, 0.13, 0.0))
    # Wingclaw/Quetzal rawhide-wrapped landing T-perch & pink halite salt-lick on -X (-1.18, y, -0.35)
    base.add_cylinder("br_ironbark", 0.13, 0.11, 1.65, n_seg=12, center=(-1.18, 1.08, -0.35))
    base.add_cylinder("br_rawhide_lash", 0.12, 0.12, 1.15, n_seg=12, axis="z", center=(-1.18, 1.94, -0.35))
    base.add_box("br_halite_lick", (0.48, 0.34, 0.42), center=(-1.18, 0.43, 0.58))
    # Mast stone collar socket at (+0.38, y=0.26..1.18, -0.52) — stops at y=1.18 so rotating jib at y=1.32 clears by 14 cm!
    base.add_cylinder("br_basalt_stone", 0.46, 0.38, 0.92, n_seg=16, center=(0.38, 0.72, -0.52))
    base.add_quad_panel("br_threeclaw_emblem", 0.56, 0.56, center=(0.38, 0.72, -0.04))
    # Separate windlass stanchion cheeks on +X (+1.26, y=0.26..1.15, +0.42) -> >= 8 cm axial gap from drum flanges!
    for sx_w in (0.88, 1.64):
        base.add_box("br_ironwood", (0.10, 0.95, 0.28), center=(sx_w, 0.73, 0.42))
    rig.add_visual("CliffRoostPlinth", base)

    # Articulated Slewing Ironwood Crane Mast & Jib (`Node_RoostJib` at (+0.38, 1.34, -0.52))
    jib = rig.new_mesh("RoostJib")
    jib.add_cylinder("br_ironbark", 0.15, 0.12, 2.38, n_seg=12, center=(0.0, 1.19, 0.0))
    # Cantilevered forward jib boom reaching (0.0, 2.42, +1.55) + rear bone/stone counterweight box
    jib.add_tube_between("br_ironwood", (0.0, 2.15, -0.45), (0.0, 2.44, 1.56), 0.085, 0.065, n_seg=8)
    jib.add_tube_between("br_carved_timber", (0.0, 1.25, 0.08), (0.0, 2.32, 1.08), 0.065, n_seg=8)
    jib.add_box("br_basalt_stone", (0.42, 0.36, 0.38), center=(0.0, 2.08, -0.56))
    jib.add_sphere("br_bone_trophy", 0.14, center=(0.0, 2.46, 0.0), scale_xyz=(0.9, 1.0, 1.3))
    rig.add_visual("Node_RoostJib", jib, translation=(0.38, 1.34, -0.52))

    # Articulated Geared Bone-and-Bronze Windlass Drum (`Node_WindlassDrum` at (1.26, 0.96, 0.42), >= 9 cm gap from cheeks!)
    wdrum = rig.new_mesh("WindlassDrum")
    wdrum.add_cylinder("br_golden_cable", 0.16, 0.16, 0.32, n_seg=14, axis="x")
    for sx_f in (-0.17, 0.17):
        wdrum.add_cylinder("br_bronze_fitting", 0.23, 0.23, 0.04, n_seg=14, axis="x", center=(sx_f, 0.0, 0.0))
    rig.add_visual("Node_WindlassDrum", wdrum, translation=(1.26, 0.96, 0.42))

    # Articulated Flyer Tack & Carcass Hoist Cradle (`Node_PreyCradle` at (0.38, 1.55, 1.04), >= 45 cm clear of mast, jib & windlass!)
    cradle = rig.new_mesh("PreyCradle")
    cradle.add_tube_between("br_golden_cable", (0.0, 0.42, 0.0), (0.0, 1.24, 0.0), 0.018, n_seg=8)
    cradle.add_torus("br_rattan_wicker", 0.36, 0.042, n_maj=14, n_min=6, offset=(0.0, 0.0, 0.0))
    cradle.add_cylinder("br_claw_hide", 0.33, 0.26, 0.22, n_seg=12, center=(0.0, -0.10, 0.0))
    for ka in range(3):
        a = ka * TAU / 3.0
        cradle.add_tube_between("br_rawhide_lash", (0.34 * math.sin(a), 0.02, 0.34 * math.cos(a)), (0.0, 0.44, 0.0), 0.014, n_seg=6)
    rig.add_visual("Node_PreyCradle", cradle, translation=(0.38, 1.55, 1.04))

    rig.add_collider_box("RoostHoistCol-convcolonly", (3.15, 3.20, 2.35), y0=0.0)
    rig.add_empty("Anchor_Operator_0", translation=(1.26, 0.0, 1.25))
    rig.add_empty("Anchor_Player", translation=(-0.45, 0.0, 1.38))

    def _br3_pose(slew_ang: float, turns: int, lift: float):
        def _fn(u: float) -> PoseDict:
            yaw = slew_ang * math.sin(TAU * u)
            # Couple cradle XZ lightly with jib tip around (0.38, y, -0.52) at radius 1.56 m
            dx = 1.56 * math.sin(yaw)
            dz = 1.56 * (math.cos(yaw) - 1.0)
            return {
                "Node_RoostJib": (None, _quat_axis_angle((0.0, 1.0, 0.0), yaw)),
                "Node_WindlassDrum": (None, _quat_axis_angle((1.0, 0.0, 0.0), TAU * turns * u)),
                "Node_PreyCradle": ((dx, lift * math.sin(TAU * u), dz), _quat_axis_angle((0.0, 1.0, 0.0), yaw)),
            }
        return _fn

    _add_tri_clips(rig, _br3_pose(0.08, 1, 0.06), _br3_pose(0.22, 2, 0.22), _br3_pose(0.30, 3, 0.32), durs=(4.8, 3.0, 2.2))
    results.append(rig.export_glb(OUT_BR / "br_pinnacle_cliff_roost_hoist_rig.glb", (3.40, 2.60, 3.80), req_clips))

    # --------------------------------------------------------------------------
    # 4. pm_ochre_celadonite_muller_rig (2.60 x 2.20 x 1.80 m)
    #    Painted Men rocking pigment muller stone (STRICTLY 0 bamboo, 0 pottery!)
    # --------------------------------------------------------------------------
    rig = AnimatedRigScene("pm_ochre_celadonite_muller_rig", pm_mats)
    base = rig.new_mesh("PigmentMullerBase")
    # Dressed red-danxia sandstone grinding slab & pigment sorting apron (2.60 x 2.20 m)
    base.add_box("pm_danxia_red", (2.60, 0.24, 2.20), center=(0.0, 0.12, 0.0))
    # Raised sandstone grinding trough block at center-left (-0.28, y=0.24..0.72, 0.0)
    base.add_box("pm_handstencil_rock", (1.38, 0.48, 0.96), center=(-0.28, 0.48, 0.0))
    # Crushed mineral pigment beds on top of grinding table (y = 0.72..0.76 m)
    for px_p, pmat in ((-0.62, "pm_ochre_red"), (-0.28, "pm_celadonite_teal"), (0.06, "pm_ochre_yellow")):
        base.add_cylinder(pmat, 0.18, 0.16, 0.04, n_seg=12, center=(px_p, 0.74, 0.0))
    # Carved hardwood burl `coolamon` troughs & pinyon-pitch sealed willow `tus` water jugs on +X bench (0 pottery!)
    base.add_box("pm_danxia_red", (0.72, 0.38, 1.56), center=(0.86, 0.43, 0.0))
    for cz_t, cmat in ((-0.46, "pm_pipeclay_white"), (0.0, "pm_ochre_red")):
        base.add_sphere("pm_coolamon_burl", 0.22, center=(0.86, 0.68, cz_t), scale_xyz=(1.15, 0.35, 0.72))
        base.add_sphere(cmat, 0.14, center=(0.86, 0.72, cz_t), scale_xyz=(1.1, 0.28, 0.65))
    # Pitch-coated woven willow `tus` water jug at (0.86, 0.62..1.06, +0.48)
    base.add_lathe("pm_willow_wicker", [(0.0, 0.62), (0.14, 0.64), (0.18, 0.80), (0.11, 0.96), (0.13, 1.04), (0.0, 1.04)],
                   n_seg=14, offset=(0.86, 0.0, 0.48))
    base.add_torus("pm_pinyon_pitch", 0.12, 0.018, n_maj=12, n_min=5, offset=(0.86, 0.96, 0.48))
    # Rear juniper-viga & polychrome `rarrk` bark shade screen reaching y = 1.80 m at z = -0.92 m (0 bamboo!)
    for sx_v in (-1.08, 0.52):
        base.add_cylinder("pm_juniper_viga", 0.075, 0.062, 1.56, n_seg=10, center=(sx_v, 1.02, -0.92))
    base.add_quad_panel("pm_rarrk_bark", 1.56, 0.76, center=(-0.28, 1.32, -0.84), double_sided=True)
    rig.add_visual("PigmentQuarryBench", base)

    # Articulated Heavy Crescent Granite Rocking Muller Stone (`Node_RockingMuller` at (-0.28, 1.04, 0.0), >= 10 cm above bed!)
    muller = rig.new_mesh("RockingMuller")
    muller.add_lathe("pm_muller_granite", [(0.0, -0.18), (0.24, -0.18), (0.26, 0.0), (0.24, 0.18), (0.0, 0.18)],
                     n_seg=16, axis="z", theta0=0.60 * math.pi, theta1=1.40 * math.pi, offset=(0.0, 0.08, 0.0))
    muller.add_box("pm_muller_granite", (0.58, 0.12, 0.36), center=(0.0, 0.06, 0.0))
    # Twin juniper push handles projecting upward/outward
    for sz_h in (-0.24, 0.24):
        muller.add_cylinder("pm_juniper_viga", 0.034, 0.030, 0.36, n_seg=8, axis="z", center=(0.0, 0.12, sz_h))
    rig.add_visual("Node_RockingMuller", muller, translation=(-0.28, 1.04, 0.0))

    # Articulated Overhead Counterpoise Juniper Spring-Pole (`Node_CounterpoisePole` at (-1.06, 1.72, -0.52), >= 22 cm above muller & screen!)
    cpole = rig.new_mesh("CounterpoisePole")
    cpole.add_tube_between("pm_juniper_viga", (0.0, 0.0, 0.0), (1.08, 0.06, 0.32), 0.045, 0.030, n_seg=8)
    cpole.add_sphere("pm_danxia_red", 0.11, center=(-0.20, -0.02, -0.06))
    rig.add_visual("Node_CounterpoisePole", cpole, translation=(-1.06, 1.72, -0.52))

    # Articulated Sun-Drying Pigment Cake Board (`Node_DryingBoard` at (0.86, 1.24, -0.22), >= 16 cm above bench jugs!)
    dboard = rig.new_mesh("DryingBoard")
    dboard.add_box("pm_coolamon_burl", (0.46, 0.04, 0.62), center=(0.0, 0.0, 0.0))
    for cz_k, kmat in ((-0.18, "pm_ochre_red"), (0.0, "pm_celadonite_teal"), (0.18, "pm_ochre_yellow")):
        dboard.add_cylinder(kmat, 0.075, 0.068, 0.045, n_seg=10, center=(0.0, 0.042, cz_k))
    rig.add_visual("Node_DryingBoard", dboard, translation=(0.86, 1.24, -0.22))

    rig.add_collider_box("PigmentMullerCol-convcolonly", (2.40, 1.55, 1.95), y0=0.0)
    rig.add_empty("Anchor_Operator_0", translation=(-0.28, 0.0, 1.22))
    rig.add_empty("Anchor_Player", translation=(0.68, 0.0, 1.28))

    def _pm1_pose(rock_ang: float, pole_ang: float):
        def _fn(u: float) -> PoseDict:
            s = math.sin(TAU * u)
            return {
                "Node_RockingMuller": ((0.10 * s, 0.015 * abs(s), 0.0), _quat_axis_angle((0.0, 0.0, 1.0), -rock_ang * s)),
                "Node_CounterpoisePole": (None, _quat_axis_angle((0.0, 0.0, 1.0), pole_ang * math.cos(TAU * u))),
                "Node_DryingBoard": (None, _quat_axis_angle((0.0, 1.0, 0.0), 0.10 * s)),
            }
        return _fn

    _add_tri_clips(rig, _pm1_pose(0.08, 0.03), _pm1_pose(0.24, 0.08), _pm1_pose(0.34, 0.12), durs=(4.2, 2.6, 1.9))
    pm1_res = rig.export_glb(OUT_PM / "pm_ochre_celadonite_muller_rig.glb", (2.60, 2.20, 1.80), req_clips)
    results.append(pm1_res)

    # --------------------------------------------------------------------------
    # 5. pm_pukamani_bullroarer_wind_rig (2.80 x 2.80 x 5.20 m)
    #    Carved truce-ring Pukamani pole w/ wind-whirling bullroarer vanes
    # --------------------------------------------------------------------------
    rig = AnimatedRigScene("pm_pukamani_bullroarer_wind_rig", pm_mats)
    base = rig.new_mesh("PukamaniPoleBase")
    # Concentric Payntja truce-ring stone & ochre-earth altar mound (2.80 x 2.80 m)
    base.add_cylinder("pm_danxia_red", 1.40, 1.32, 0.22, n_seg=24, center=(0.0, 0.11, 0.0))
    base.add_torus("pm_pipeclay_white", 1.12, 0.075, n_maj=24, n_min=6, offset=(0.0, 0.24, 0.0))
    base.add_torus("pm_ochre_red", 0.78, 0.065, n_maj=20, n_min=6, offset=(0.0, 0.25, 0.0))
    # Towering sculpted ironbark Pukamani truce post w/ carved waist-notches & polychrome rarrk bands (y = 0.22..4.12 m)
    puk_prof = [
        (0.32, 0.22), (0.28, 1.15), (0.18, 1.35), (0.28, 1.55),
        (0.27, 2.55), (0.16, 2.75), (0.26, 2.95), (0.24, 3.98), (0.14, 4.10), (0.0, 4.12),
    ]
    base.add_lathe("pm_rarrk_bark", puk_prof, n_seg=16)
    for ry_ring, rmat in ((0.95, "pm_pipeclay_white"), (2.05, "pm_ochre_yellow"), (3.45, "pm_celadonite_teal")):
        base.add_torus(rmat, 0.285, 0.032, n_maj=16, n_min=6, offset=(0.0, ry_ring, 0.0))
    # Side carved hollow-log *ulura* resonance chamber mounted on stone chocks at (-0.82, 0.56, 0.0)
    base.add_cylinder("pm_ironbark_pole", 0.20, 0.18, 1.18, n_seg=14, axis="z", center=(-0.82, 0.52, 0.0))
    rig.add_visual("PukamaniTrucePost", base)

    # Articulated Wind-Whirling Bullroarer Crown (`Node_WindCrown` at (0.0, 4.38, 0.0), >= 24 cm above post top at 4.12 m!)
    crown = rig.new_mesh("BullroarerCrown")
    crown.add_cylinder("pm_ironbark_pole", 0.16, 0.12, 0.82, n_seg=12, center=(0.0, 0.41, 0.0))
    for kv in range(4):
        a = kv * TAU / 4.0
        # Juniper cross-spar + sinew cord + angled carved lanceolate bullroarer slat (`turndun`)
        crown.add_tube_between("pm_juniper_viga", (0.0, 0.36, 0.0), (0.98 * math.sin(a), 0.36, 0.98 * math.cos(a)), 0.038, 0.028, n_seg=8)
        crown.add_tube_between("pm_sinew_cord", (0.96 * math.sin(a), 0.34, 0.96 * math.cos(a)),
                               (1.06 * math.sin(a), -0.05, 1.06 * math.cos(a)), 0.012, n_seg=6)
        vane_rot = rot_y(a) @ rot_z(0.38)
        crown.add_sphere("pm_rarrk_bark", 0.28, center=(1.06 * math.sin(a), -0.34, 1.06 * math.cos(a)),
                         scale_xyz=(0.36, 1.25, 0.09), rot=vane_rot)
    rig.add_visual("Node_WindCrown", crown, translation=(0.0, 4.38, 0.0))

    # Articulated Counter-Spinning Lower Acoustic Vane Ring (`Node_AcousticRing` at (0.0, 3.05, 0.0), inner r=0.58 >= 30 cm clear of post r=0.26!)
    aring = rig.new_mesh("AcousticRing")
    aring.add_torus("pm_juniper_viga", 0.62, 0.032, n_maj=16, n_min=6)
    for kb in range(6):
        a = kb * TAU / 6.0
        aring.add_box("pm_ochre_red" if kb % 2 == 0 else "pm_pipeclay_white", (0.08, 0.26, 0.025),
                      center=(0.64 * math.sin(a), 0.0, 0.64 * math.cos(a)), rot=rot_y(a + 0.4))
    rig.add_visual("Node_AcousticRing", aring, translation=(0.0, 3.05, 0.0))

    # Articulated Hollow-Log Resonance Striker (`Node_LogStriker` at (-0.82, 0.98, 0.0), >= 22 cm above ulura log!)
    lstrk = rig.new_mesh("LogStriker")
    lstrk.add_tube_between("pm_juniper_viga", (0.0, 0.0, -0.38), (0.0, 0.06, 0.32), 0.032, n_seg=8)
    lstrk.add_sphere("pm_coolamon_burl", 0.085, center=(0.0, -0.08, 0.30))
    rig.add_visual("Node_LogStriker", lstrk, translation=(-0.82, 0.98, 0.0))

    rig.add_collider_box("PukamaniWindCol-convcolonly", (2.50, 4.60, 2.50), y0=0.0)
    rig.add_empty("Anchor_Operator_0", translation=(0.0, 0.0, 1.58))
    rig.add_empty("Anchor_Player", translation=(1.15, 0.0, 1.35))

    def _pm2_pose(turns: int, strike_amp: float):
        def _fn(u: float) -> PoseDict:
            ph = TAU * turns * u
            hit = strike_amp * (abs(math.sin(2.0 * ph)) ** 4)
            return {
                "Node_WindCrown": (None, _quat_axis_angle((0.0, 1.0, 0.0), ph)),
                "Node_AcousticRing": (None, _quat_axis_angle((0.0, 1.0, 0.0), -0.5 * ph)),
                "Node_LogStriker": (None, _quat_axis_angle((1.0, 0.0, 0.0), hit)),
            }
        return _fn

    _add_tri_clips(rig, _pm2_pose(1, 0.06), _pm2_pose(2, 0.18), _pm2_pose(3, 0.26), durs=(4.8, 2.8, 2.0))
    results.append(rig.export_glb(OUT_PM / "pm_pukamani_bullroarer_wind_rig.glb", (2.80, 2.80, 5.20), req_clips))

    # --------------------------------------------------------------------------
    # 6. pm_alcove_counterweight_ladder_rig (2.20 x 3.00 x 4.50 m)
    #    Retractable notched Dogon cliff ladder (0 bamboo, <= 4.20 m vigas!)
    # --------------------------------------------------------------------------
    rig = AnimatedRigScene("pm_alcove_counterweight_ladder_rig", pm_mats)
    base = rig.new_mesh("AlcoveLadderBase")
    # Red-danxia cliff ledge & lower step apron (2.20 x 3.00 m)
    base.add_box("pm_danxia_red", (2.20, 0.24, 3.00), center=(0.0, 0.12, 0.0))
    # Rear cliff-alcove sandstone wall & mortised juniper viga gallows portal (z = -0.78..-1.38 m, height up to 4.50 m)
    base.add_box("pm_handstencil_rock", (2.10, 2.45, 0.56), center=(0.0, 1.46, -1.16))
    for sx_p in (-0.88, 0.88):
        # Twin juniper/ironbark upright portal timbers (3.95 m length <= 4.20 m canon limit!)
        base.add_cylinder("pm_juniper_viga", 0.11, 0.095, 3.95, n_seg=10, center=(sx_p, 2.22, -0.72))
        base.add_tube_between("pm_juniper_viga", (sx_p, 2.85, -0.72), (sx_p, 4.18, 0.16), 0.075, 0.065, n_seg=8)
    # Double mortised juniper cross-vigas crowning the cliff portal at y = 4.24..4.50 m
    base.add_box("pm_juniper_viga", (2.16, 0.22, 0.26), center=(0.0, 4.28, -0.72))
    base.add_box("pm_juniper_viga", (2.06, 0.20, 0.24), center=(0.0, 4.38, 0.16))
    base.add_quad_panel("pm_wandjina_slab", 1.24, 0.88, center=(0.0, 1.85, -0.86))
    rig.add_visual("AlcoveGallowsBase", base)

    # Articulated Retractable Notched Single-Trunk Dogon Cliff Ladder (`Node_NotchedLadder` pivoted at (0.0, 3.55, 0.18))
    # Spans downward/forward to (0.0, 0.42, 1.22) -> clears uprights at x=+-0.88 by 62 cm and ground by >= 40 cm!
    lad = rig.new_mesh("NotchedDogonLadder")
    # Bifurcated Y-forked single-trunk ironbark ladder log w/ 8 deep carved Dogon step-notches
    lad.add_tube_between("pm_ironbark_pole", (0.0, -2.95, 0.96), (0.0, -0.25, 0.08), 0.145, 0.125, n_seg=12)
    for sx_y in (-0.22, 0.22):
        lad.add_tube_between("pm_ironbark_pole", (0.0, -0.28, 0.09), (sx_y, 0.18, 0.0), 0.095, 0.075, n_seg=8)
    for st_i in range(8):
        f = (st_i + 0.8) / 8.8
        sy_s = -2.95 * (1.0 - f) - 0.25 * f
        sz_s = 0.96 * (1.0 - f) + 0.08 * f
        lad.add_box("pm_coolamon_burl", (0.36, 0.075, 0.16), center=(0.0, sy_s, sz_s + 0.08))
    rig.add_visual("Node_NotchedLadder", lad, translation=(0.0, 3.55, 0.18))

    # Articulated Braided Sinew-and-Rawhide Winch Roller (`Node_RawhideWinch` at (0.0, 3.88, -0.32), >= 26 cm clear!)
    winch = rig.new_mesh("RawhideWinch")
    winch.add_cylinder("pm_juniper_viga", 0.12, 0.12, 1.22, n_seg=12, axis="x")
    winch.add_cylinder("pm_sinew_cord", 0.16, 0.16, 0.56, n_seg=14, axis="x")
    rig.add_visual("Node_RawhideWinch", winch, translation=(0.0, 3.88, -0.32))

    # Articulated Slung Sandstone Counterweight Boulder (`Node_StoneCounterweight` at (-0.52, 2.25, -0.32), clear lane!)
    cwt = rig.new_mesh("StoneCounterweight")
    cwt.add_sphere("pm_danxia_red", 0.22, center=(0.0, 0.0, 0.0), scale_xyz=(0.95, 1.15, 0.90))
    cwt.add_torus("pm_buckskin", 0.21, 0.025, n_maj=12, n_min=5, axis="x")
    cwt.add_tube_between("pm_sinew_cord", (0.0, 0.24, 0.0), (0.0, 1.15, 0.0), 0.018, n_seg=6)
    rig.add_visual("Node_StoneCounterweight", cwt, translation=(-0.52, 2.15, -0.32))

    rig.add_collider_box("AlcoveLadderCol-convcolonly", (2.05, 4.10, 2.75), y0=0.0)
    rig.add_empty("Anchor_Operator_0", translation=(0.68, 0.0, 1.38))
    rig.add_empty("Anchor_Player", translation=(-0.65, 0.0, 1.45))

    def _pm3_pose(lift_ang: float, cwt_drop: float):
        def _fn(u: float) -> PoseDict:
            env = 0.5 - 0.5 * math.cos(TAU * u)
            return {
                # Negative X rotation swings bottom of ladder (+Z, -Y) upward & forward into +Z!
                "Node_NotchedLadder": (None, _quat_axis_angle((1.0, 0.0, 0.0), -lift_ang * env)),
                "Node_RawhideWinch": (None, _quat_axis_angle((1.0, 0.0, 0.0), 2.4 * lift_ang * env)),
                "Node_StoneCounterweight": ((0.0, -cwt_drop * env, 0.0), None),
            }
        return _fn

    _add_tri_clips(rig, _pm3_pose(0.05, 0.06), _pm3_pose(0.28, 0.34), _pm3_pose(0.44, 0.52), durs=(4.6, 3.0, 2.2))
    results.append(rig.export_glb(OUT_PM / "pm_alcove_counterweight_ladder_rig.glb", (2.20, 3.00, 4.50), req_clips))

    # --------------------------------------------------------------------------
    # 7. kor_silkhead_gorge_winch_rig (3.60 x 4.80 x 5.60 m)
    #    Silkhead cliff silk-basket gorge hoist (`KH6`, zero ferrous iron!)
    # --------------------------------------------------------------------------
    rig = AnimatedRigScene("kor_silkhead_gorge_winch_rig", sh_mats)
    base = rig.new_mesh("SilkheadWinchBase")
    # Tepui-quartzite cliff-lip bastion & cointree timber A-frame headworks (3.60 x 4.80 x 5.60 m)
    base.add_box("kor_tepui_quartzite", (3.60, 0.34, 4.80), center=(0.0, 0.17, 0.0))
    for sx_b in (-1.48, 1.48):
        base.add_box("kor_tepui_quartzite", (0.56, 1.65, 1.35), center=(sx_b, 1.16, -1.25))
        # Twin massive inclined cointree shears cantilevered over +Z gorge lip up to y = 5.60 m
        base.add_tube_between("kor_cointree_wood", (sx_b, 0.34, -2.05), (sx_b * 0.72, 5.28, 1.75), 0.135, 0.105, n_seg=10)
        base.add_tube_between("kor_cointree_wood", (sx_b, 0.34, +1.05), (sx_b * 0.72, 5.28, 1.75), 0.125, 0.100, n_seg=10)
    base.add_box("kor_cointree_wood", (2.55, 0.28, 0.42), center=(0.0, 5.42, 1.75))
    base.add_quad_panel("kor_hum_carved", 1.15, 0.68, center=(-1.48, 1.25, -0.55))
    base.add_sphere("kor_lacefan_glow", 0.15, center=(1.48, 2.08, -1.25), scale_xyz=(1.1, 1.2, 1.1))
    rig.add_visual("SilkheadGorgeGantry", base)

    # Articulated Twin Golden-Cable Wild-Silk Winding Drum (`Node_SilkMainDrum` at (0.0, 1.52, -1.25), spans x=-0.95..+0.95 -> >= 25 cm clear of piers at +-1.48!)
    sdrum = rig.new_mesh("SilkMainDrum")
    sdrum.add_cylinder("kor_golden_silk", 0.52, 0.52, 1.56, n_seg=18, axis="x")
    for sx_f in (-0.82, 0.82):
        sdrum.add_cylinder("kor_cointree_wood", 0.74, 0.74, 0.10, n_seg=18, axis="x", center=(sx_f, 0.0, 0.0))
        sdrum.add_torus("sh_tin_bronze", 0.74, 0.024, n_maj=18, n_min=6, axis="x", offset=(sx_f, 0.0, 0.0))
    rig.add_visual("Node_SilkMainDrum", sdrum, translation=(0.0, 1.52, -1.25))

    # Articulated Overhead Bronze Cliff-Lip Sheave (`Node_CliffSheave` at (0.0, 4.82, 1.75), >= 22 cm below top beam at 5.42 m!)
    csheave = rig.new_mesh("CliffSheave")
    csheave.add_torus("sh_tin_bronze", 0.34, 0.045, n_maj=18, n_min=6, axis="x")
    csheave.add_cylinder("sh_verdigris_bronze", 0.28, 0.28, 0.10, n_seg=14, axis="x")
    rig.add_visual("Node_CliffSheave", csheave, translation=(0.0, 4.82, 1.75))

    # Articulated Woven Rattan & Wild-Silk Gorge Passenger/Cargo Basket (`Node_SilkGorgeBasket` at (0.0, 2.05, 1.75))
    gbsk = rig.new_mesh("SilkGorgeBasket")
    gbsk.add_lathe("kor_rattan_basket", [(0.0, -0.58), (0.54, -0.58), (0.64, 0.26), (0.56, 0.26), (0.48, -0.48), (0.0, -0.48)], n_seg=16)
    gbsk.add_torus("kor_golden_silk", 0.61, 0.032, n_maj=16, n_min=6, offset=(0.0, 0.26, 0.0))
    for ka in range(4):
        a = (ka + 0.5) * TAU / 4.0
        gbsk.add_tube_between("kor_golden_silk", (0.56 * math.sin(a), 0.28, 0.56 * math.cos(a)), (0.0, 1.15, 0.0), 0.020, n_seg=6)
    gbsk.add_tube_between("kor_golden_silk", (0.0, 1.15, 0.0), (0.0, 1.62, 0.0), 0.026, n_seg=8)
    rig.add_visual("Node_SilkGorgeBasket", gbsk, translation=(0.0, 2.05, 1.75))

    rig.add_collider_box("SilkheadGorgeWinchCol-convcolonly", (3.35, 4.40, 4.45), y0=0.0)
    rig.add_empty("Pivot_TealLightPane", translation=(1.48, 2.15, -1.25))
    rig.add_empty("Anchor_Operator_0", translation=(1.25, 0.0, 0.35))
    rig.add_empty("Anchor_Player", translation=(-1.25, 0.0, 0.55))

    def _kor1_pose(turns: int, lift: float):
        def _fn(u: float) -> PoseDict:
            ph = TAU * turns * u
            return {
                "Node_SilkMainDrum": (None, _quat_axis_angle((1.0, 0.0, 0.0), ph)),
                "Node_CliffSheave": (None, _quat_axis_angle((1.0, 0.0, 0.0), 1.5 * ph)),
                "Node_SilkGorgeBasket": ((0.0, lift * math.sin(TAU * u), 0.0), _quat_axis_angle((0.0, 0.0, 1.0), 0.04 * math.sin(TAU * u))),
            }
        return _fn

    _add_tri_clips(rig, _kor1_pose(1, 0.10), _kor1_pose(2, 0.38), _kor1_pose(3, 0.55), durs=(5.0, 3.0, 2.2))
    sh_winch_res = rig.export_glb(OUT_KOR / "kor_silkhead_gorge_winch_rig.glb", (3.60, 4.80, 5.60), req_clips)
    results.append(sh_winch_res)

    # --------------------------------------------------------------------------
    # 8. kor_hum_resonance_pipe_stone_rig (2.40 x 1.80 x 2.90 m)
    #    Tepui-lip 6-tone Hām whistle stone (STRICTLY 0.00 METAL/IRON, 0 LETTERS!)
    # --------------------------------------------------------------------------
    rig = AnimatedRigScene("kor_hum_resonance_pipe_stone_rig", kor_mats)
    base = rig.new_mesh("HumResonanceBase")
    base.add_box("kor_tepui_quartzite", (2.40, 0.24, 1.80), center=(0.0, 0.12, 0.0))
    # Stepped pink-grey tepui quartzite acoustic monolith housing 6 graduated Hām tone-bores (`HL..LF`)
    base.add_box("kor_tepui_quartzite", (1.68, 0.88, 0.86), center=(-0.18, 0.68, -0.18))
    base.add_quad_panel("kor_hum_carved", 1.48, 0.66, center=(-0.18, 0.70, 0.26))
    for pi in range(6):
        px_p = -0.82 + pi * 0.26
        ph_p = 1.62 - pi * 0.16
        pr_p = 0.115 - pi * 0.008
        base.add_cylinder("kor_tepui_quartzite", pr_p, pr_p * 0.90, ph_p, n_seg=12, center=(px_p, 1.12 + 0.5 * ph_p, -0.18))
        # Carved obsidian labium whistle lip on +Z front of each bore
        base.add_box("kor_obsidian", (pr_p * 1.3, 0.08, 0.04), center=(px_p, 1.26, -0.18 + pr_p))
    # Bioluminescent lacefan lantern pods flanking plinth
    base.add_sphere("kor_lacefan_glow", 0.12, center=(-1.02, 0.42, 0.58), scale_xyz=(0.9, 1.3, 0.9))
    rig.add_visual("HumWhistleMonolith", base)

    # Articulated Cointree & Obsidian 6-Tone Baffle Slider Rack (`Node_ToneBaffleSliders` at (-0.18, 1.26, 0.38), >= 12 cm in front of stone!)
    sliders = rig.new_mesh("ToneBaffleSliders")
    sliders.add_box("kor_cointree_wood", (1.56, 0.07, 0.08), center=(0.0, 0.0, 0.0))
    for pi in range(6):
        sx_s = -0.64 + pi * 0.26
        sliders.add_box("kor_obsidian", (0.11, 0.24, 0.045), center=(sx_s, 0.10 + (pi % 2) * 0.04, 0.0))
    rig.add_visual("Node_ToneBaffleSliders", sliders, translation=(-0.18, 1.26, 0.38))

    # Articulated Tepui Wind-Collector Chitin Vane Rotor (`Node_WindVaneRotor` at (+0.86, 2.32, -0.18), clear on +X!)
    wrotor = rig.new_mesh("WindVaneRotor")
    wrotor.add_cylinder("kor_cointree_wood", 0.055, 0.045, 0.92, n_seg=10, center=(0.0, -0.18, 0.0))
    for kv in range(4):
        a = kv * TAU / 4.0
        wrotor.add_tube_between("kor_cointree_wood", (0.0, 0.18, 0.0), (0.34 * math.sin(a), 0.18, 0.34 * math.cos(a)), 0.024, n_seg=6)
        wrotor.add_sphere("kor_chitin_dark", 0.14, center=(0.36 * math.sin(a), 0.18, 0.36 * math.cos(a)),
                          scale_xyz=(0.35, 0.95, 0.85), rot=rot_y(a))
    rig.add_visual("Node_WindVaneRotor", wrotor, translation=(0.86, 2.38, -0.18))

    # Articulated Wild-Silk & Quartzite Air-Bellows Chest (`Node_SilkAirBladder` at (+0.94, 0.78, 0.44), >= 12 cm clear!)
    blad = rig.new_mesh("SilkAirBladder")
    blad.add_cylinder("kor_wild_silk", 0.22, 0.20, 0.34, n_seg=14, center=(0.0, 0.0, 0.0))
    blad.add_cylinder("kor_tepui_quartzite", 0.24, 0.22, 0.09, n_seg=14, center=(0.0, 0.20, 0.0))
    rig.add_visual("Node_SilkAirBladder", blad, translation=(0.94, 0.78, 0.44))

    rig.add_collider_box("HumPipeStoneCol-convcolonly", (2.20, 2.65, 1.60), y0=0.0)
    rig.add_empty("Pivot_TealLightPane", translation=(-1.02, 0.50, 0.58))
    rig.add_empty("Anchor_Operator_0", translation=(-0.18, 0.0, 1.18))
    rig.add_empty("Anchor_Player", translation=(0.78, 0.0, 1.22))

    def _kor2_pose(slide_dx: float, turns: int, pump_dy: float):
        def _fn(u: float) -> PoseDict:
            s = math.sin(TAU * u)
            return {
                "Node_ToneBaffleSliders": ((slide_dx * s, 0.03 * math.cos(TAU * u), 0.0), None),
                "Node_WindVaneRotor": (None, _quat_axis_angle((0.0, 1.0, 0.0), TAU * turns * u)),
                "Node_SilkAirBladder": ((0.0, pump_dy * s, 0.0), None),
            }
        return _fn

    _add_tri_clips(rig, _kor2_pose(0.03, 1, 0.03), _kor2_pose(0.10, 2, 0.09), _kor2_pose(0.14, 3, 0.13), durs=(5.0, 3.0, 2.0))
    hum_res = rig.export_glb(OUT_KOR / "kor_hum_resonance_pipe_stone_rig.glb", (2.40, 1.80, 2.90), req_clips)
    for mnm in hum_res["mats"]:
        assert all(tok not in mnm for tok in ("iron", "steel", "bronze", "copper", "brass", "gold")), f"Tribal Korona metal violation: {mnm}"
    results.append(hum_res)

    # --------------------------------------------------------------------------
    # 9. kor_silkhead_lodestone_pendulum_rig (2.20 x 2.20 x 3.10 m)
    #    Non-ferrous bronze/cordage lodestone assay pendulum (STRICTLY 0.00 IRON!)
    # --------------------------------------------------------------------------
    rig = AnimatedRigScene("kor_silkhead_lodestone_pendulum_rig", sh_mats)
    base = rig.new_mesh("LodestonePendulumBase")
    # Cork-oak & tepui-quartzite non-magnetic octagonal isolation pedestal (2.20 x 2.20 m)
    base.add_cylinder("sh_cork_oak", 1.10, 1.06, 0.14, n_seg=16, center=(0.0, 0.07, 0.0))
    base.add_cylinder("kor_tepui_quartzite", 0.92, 0.84, 0.34, n_seg=16, center=(0.0, 0.31, 0.0))
    # Engraved zero-iron cast tin-bronze & nephrite azimuth assay table at y = 0.48..0.56 m
    base.add_cylinder("sh_assay_dial", 0.64, 0.62, 0.08, n_seg=24, center=(0.0, 0.52, 0.0))
    # Towering 3-legged cast tin-bronze & cointree tripod arch rising to crown ring at y = 3.10 m
    for kl in range(3):
        a = kl * TAU / 3.0 + math.pi / 3.0  # Open walk-up face toward +Z!
        base.add_tube_between("kor_cointree_wood", (0.94 * math.sin(a), 0.14, 0.94 * math.cos(a)),
                              (0.30 * math.sin(a), 2.92, 0.30 * math.cos(a)), 0.072, 0.055, n_seg=10)
        base.add_cylinder("sh_tin_bronze", 0.11, 0.095, 0.12, n_seg=12, center=(0.94 * math.sin(a), 0.20, 0.94 * math.cos(a)))
    base.add_torus("sh_tin_bronze", 0.32, 0.042, n_maj=18, n_min=6, offset=(0.0, 2.96, 0.0))
    base.add_sphere("sh_nephrite", 0.12, center=(0.0, 3.02, 0.0), scale_xyz=(1.0, 0.7, 1.0))
    rig.add_visual("AssayTripodBase", base)

    # Articulated Copper Gimbal Suspension Ring (`Node_GimbalRing` at (0.0, 2.66, 0.0), >= 22 cm below crown!)
    gim = rig.new_mesh("GimbalRing")
    gim.add_torus("sh_copper", 0.22, 0.024, n_maj=18, n_min=6)
    for ka in range(4):
        a = ka * TAU / 4.0
        gim.add_sphere("sh_nephrite", 0.035, center=(0.22 * math.cos(a), 0.0, 0.22 * math.sin(a)))
    rig.add_visual("Node_GimbalRing", gim, translation=(0.0, 2.66, 0.0))

    # Articulated Braided Wild-Silk Cord & Natural Lodestone Assay Bob (`Node_LodestonePendulum` pivoted at (0.0, 2.44, 0.0))
    # Bob hangs down to y_local = -1.32 -> world y = 1.12 m (>= 24 cm above VernierRing & assay dial!)
    pend = rig.new_mesh("LodestonePendulum")
    pend.add_tube_between("kor_golden_silk", (0.0, -0.04, 0.0), (0.0, -1.08, 0.0), 0.016, n_seg=8)
    pend.add_sphere("sh_lodestone", 0.18, center=(0.0, -1.20, 0.0), n_seg=16, n_rings=8, scale_xyz=(0.95, 1.15, 0.95))
    pend.add_torus("sh_tin_bronze", 0.185, 0.020, n_maj=16, n_min=6, offset=(0.0, -1.20, 0.0))
    pend.add_cylinder("sh_copper", 0.035, 0.008, 0.12, n_seg=10, center=(0.0, -1.42, 0.0))
    rig.add_visual("Node_LodestonePendulum", pend, translation=(0.0, 2.44, 0.0))

    # Articulated Rotary Bronze Flux-Vernier Ring (`Node_VernierRing` at (0.0, 0.72, 0.0), >= 14 cm above dial & below bob!)
    vern = rig.new_mesh("VernierRing")
    vern.add_torus("sh_verdigris_bronze", 0.56, 0.026, n_maj=22, n_min=6)
    for kv in range(4):
        a = kv * TAU / 4.0
        vern.add_box("sh_tin_bronze", (0.05, 0.08, 0.09), center=(0.56 * math.sin(a), 0.03, 0.56 * math.cos(a)), rot=rot_y(a))
    rig.add_visual("Node_VernierRing", vern, translation=(0.0, 0.68, 0.0))

    rig.add_collider_box("LodestonePendulumCol-convcolonly", (2.00, 2.85, 2.00), y0=0.0)
    rig.add_empty("Anchor_Operator_0", translation=(0.0, 0.0, 1.32))
    rig.add_empty("Anchor_Player", translation=(0.92, 0.0, 1.25))

    def _kor3_pose(swing_ang: float, turns: int):
        def _fn(u: float) -> PoseDict:
            ph = TAU * u
            ax = swing_ang * math.sin(ph)
            az = 0.65 * swing_ang * math.cos(ph)
            q_sw = _quat_mul(_quat_axis_angle((1.0, 0.0, 0.0), ax), _quat_axis_angle((0.0, 0.0, 1.0), az)).tolist()
            return {
                "Node_GimbalRing": (None, _quat_axis_angle((1.0, 0.0, 0.0), 0.5 * ax)),
                "Node_LodestonePendulum": (None, q_sw),
                "Node_VernierRing": (None, _quat_axis_angle((0.0, 1.0, 0.0), TAU * turns * u * 0.25)),
            }
        return _fn

    _add_tri_clips(rig, _kor3_pose(0.06, 1), _kor3_pose(0.18, 2), _kor3_pose(0.26, 4), durs=(4.8, 3.0, 2.2))
    pend_res = rig.export_glb(OUT_KOR / "kor_silkhead_lodestone_pendulum_rig.glb", (2.20, 2.20, 3.10), req_clips)
    for mnm in pend_res["mats"]:
        assert "iron" not in mnm and "steel" not in mnm, f"Silkhead zero-iron violation: {mnm}"
    results.append(pend_res)

    return results


# ==============================================================================
# 5. BUILD ALL 15 CLUSTER 3 TRAILSIDE SETPIECE ROOTS (`cluster3_trailside_kit.glb`)
# ==============================================================================

def build_15_cluster3_trailside_setpieces(all_mats: Dict[str, PBRMatSpec]) -> Dict[str, Any]:
    roots: List[SceneNodeSpec] = []

    def _push(rname: str, vis: MultiMatMeshBuilder, target_wdh: Tuple[float, float, float]) -> None:
        vis.fit_envelope(target_wdh[0], target_wdh[1], target_wdh[2])
        col = build_convex_box_collider((target_wdh[0] * 0.88, target_wdh[2] * 0.88, target_wdh[1] * 0.88), y0=0.0)
        roots.append(SceneNodeSpec(
            name=rname,
            children=[
                SceneNodeSpec(name=f"{rname}_Visual", visual=vis),
                SceneNodeSpec(name=f"{rname}_Col-convcolonly", collider=col),
            ],
        ))

    # --- BEAST RIDERS (5) ---
    # 1. BR_ThreeClawSkullBoundaryPole (1.45 x 1.25 x 3.60 m)
    m = MultiMatMeshBuilder("BR_ThreeClawSkullBoundaryPole", all_mats)
    m.add_rock_boulder("br_basalt_stone", (0.68, 0.28, 0.60), base_y=0.0, seed=11)
    m.add_cylinder("br_ironbark", 0.11, 0.075, 3.25, n_seg=10, center=(0.0, 1.72, 0.0))
    m.add_box("br_carved_timber", (1.28, 0.10, 0.12), center=(0.0, 2.58, 0.0))
    m.add_quad_panel("br_threeclaw_emblem", 0.62, 0.72, center=(0.0, 2.02, 0.08), double_sided=True)
    # Tricorn/raptor horned skull crowning standard + hanging bone chimes
    m.add_sphere("br_bone_trophy", 0.24, center=(0.0, 3.32, 0.06), scale_xyz=(0.95, 0.85, 1.35))
    for sgn in (-1.0, 1.0):
        m.add_polyline_taper("br_horn_dark", [(sgn * 0.14, 3.42, 0.08), (sgn * 0.42, 3.55, 0.18), (sgn * 0.56, 3.62, 0.30)], 0.055, 0.014, n_seg=8)
        m.add_cylinder("br_bone_trophy", 0.032, 0.024, 0.38, n_seg=7, center=(sgn * 0.48, 2.30, 0.0))
    _push("BR_ThreeClawSkullBoundaryPole", m, (1.45, 1.25, 3.60))

    # 2. BR_FlyerPerchAndSaltLickTrough (2.40 x 1.55 x 2.75 m)
    m = MultiMatMeshBuilder("BR_FlyerPerchAndSaltLickTrough", all_mats)
    m.add_box("br_basalt_stone", (2.40, 0.22, 1.55), center=(0.0, 0.11, 0.0))
    # Tall ironbark T-perch wrapped in rawhide for Wingclaw/Quetzal talons
    m.add_cylinder("br_ironbark", 0.14, 0.11, 2.42, n_seg=12, center=(-0.48, 1.42, 0.0))
    m.add_cylinder("br_rawhide_lash", 0.13, 0.13, 1.52, n_seg=12, axis="x", center=(-0.48, 2.62, 0.0))
    for sx_b in (-0.98, 0.02):
        m.add_tube_between("br_carved_timber", (-0.48, 1.85, 0.0), (sx_b, 2.56, 0.0), 0.055, n_seg=8)
    # Chiseled basalt salt-lick trough w/ pink halite blocks on +X
    m.add_box("br_basalt_stone", (0.86, 0.46, 1.12), center=(0.66, 0.45, 0.0))
    for sz_h in (-0.26, 0.24):
        m.add_box("br_halite_lick", (0.42, 0.26, 0.36), center=(0.66, 0.74, sz_h), rot=rot_y(0.22 * sz_h))
    _push("BR_FlyerPerchAndSaltLickTrough", m, (2.40, 1.55, 2.75))

    # 3. BR_LongcrawlerHitchingAndLogCrib (2.85 x 1.65 x 1.45 m)
    m = MultiMatMeshBuilder("BR_LongcrawlerHitchingAndLogCrib", all_mats)
    m.add_box("br_basalt_stone", (2.85, 0.18, 1.65), center=(0.0, 0.09, 0.0))
    # Notched ironbark log fodder crib on -X + fungus/foliage feed mound
    for ly in (0.30, 0.54, 0.78):
        for sz_l in (-0.46, 0.46):
            m.add_cylinder("br_ironbark", 0.09, 0.09, 1.65, n_seg=8, axis="x", center=(-0.48, ly, sz_l))
        for sx_l in (-1.22, 0.26):
            m.add_cylinder("br_ironbark", 0.09, 0.09, 1.06, n_seg=8, axis="z", center=(sx_l, ly + 0.08, 0.0))
    m.add_sphere("br_glow_fungus", 0.34, center=(-0.48, 0.82, 0.0), scale_xyz=(1.8, 0.55, 1.1))
    # Heavy hitching bollard & millipede-chitin yoke rings on +X
    m.add_cylinder("br_carved_timber", 0.16, 0.14, 1.25, n_seg=12, center=(0.98, 0.80, 0.0))
    m.add_torus("br_chitin_crawler", 0.22, 0.035, n_maj=12, n_min=6, axis="z", offset=(0.98, 1.08, 0.18))
    m.add_torus("br_hemp_rope", 0.18, 0.028, n_maj=12, n_min=5, offset=(0.98, 0.88, 0.0))
    _push("BR_LongcrawlerHitchingAndLogCrib", m, (2.85, 1.65, 1.45))

    # 4. BR_DeepRootGlowFungusShrine (1.95 x 1.65 x 2.35 m)
    m = MultiMatMeshBuilder("BR_DeepRootGlowFungusShrine", all_mats)
    m.add_rock_boulder("br_basalt_stone", (0.94, 0.28, 0.80), base_y=0.0, seed=19)
    # Arching baobab buttress-root hood sheltering glowing bioluminescent shelf fungi & bone offerings
    for sgn in (-1.0, 1.0):
        m.add_polyline_taper("br_baobab_bark", [(sgn * 0.72, 0.18, 0.36), (sgn * 0.52, 1.35, -0.18), (0.0, 2.28, -0.05)], 0.24, 0.12, n_seg=9)
    m.add_lathe("br_baobab_bark", [(0.62, 0.22), (0.54, 1.65), (0.28, 2.22), (0.0, 2.32)], n_seg=10, theta0=math.pi * 0.55, theta1=math.pi * 1.45, offset=(0.0, 0.0, -0.12))
    for fy, fx, fr in ((0.78, -0.18, 0.22), (1.16, 0.16, 0.25), (1.52, -0.08, 0.19)):
        m.add_sphere("br_glow_fungus", fr, center=(fx, fy, 0.08), scale_xyz=(1.35, 0.36, 1.05))
    m.add_sphere("br_bone_trophy", 0.14, center=(0.0, 0.42, 0.38), scale_xyz=(1.1, 0.75, 1.2))
    _push("BR_DeepRootGlowFungusShrine", m, (1.95, 1.65, 2.35))

    # 5. BR_YuniOilLeaseWarningSign (1.60 x 1.10 x 2.45 m — 27-letter Yuni Gate Capitals, 0 English!)
    m = MultiMatMeshBuilder("BR_YuniOilLeaseWarningSign", all_mats)
    m.add_rock_boulder("br_basalt_stone", (0.76, 0.26, 0.52), base_y=0.0, seed=23)
    for sx_p in (-0.44, 0.44):
        m.add_cylinder("br_ironwood", 0.068, 0.058, 2.15, n_seg=10, center=(sx_p, 1.18, 0.0))
    m.add_box("br_carved_timber", (1.18, 0.84, 0.08), center=(0.0, 1.72, 0.0))
    m.add_quad_panel("br_yuni_lease_sign", 1.08, 0.74, center=(0.0, 1.72, 0.048))
    # Beast Rider feathered javelin driven diagonally into warning post + bone skull warning
    m.add_tube_between("br_ironwood", (-0.62, 2.28, 0.34), (0.28, 1.38, 0.06), 0.022, 0.016, n_seg=8)
    m.add_sphere("br_bone_trophy", 0.15, center=(0.44, 2.32, 0.04), scale_xyz=(0.9, 0.85, 1.25))
    _push("BR_YuniOilLeaseWarningSign", m, (1.60, 1.10, 2.45))

    # --- PAINTED MEN (5 — STRICTLY 0 BAMBOO, 0 FIRED POTTERY, 0 TLINGIT, 0 LETTERS!) ---
    # 6. PM_WandjinaOverhangRockArtSlab (2.65 x 1.75 x 2.55 m)
    m = MultiMatMeshBuilder("PM_WandjinaOverhangRockArtSlab", all_mats)
    m.add_rock_boulder("pm_danxia_red", (1.28, 0.36, 0.84), base_y=0.0, seed=31)
    # Canted red-danxia sandstone overhang shelter slab + painted Wandjina & hand-stencil face
    over_rot = rot_x(0.24)
    m.add_box("pm_handstencil_rock", (2.28, 2.15, 0.42), center=(0.0, 1.32, -0.18), rot=over_rot)
    m.add_quad_panel("pm_wandjina_slab", 1.76, 1.56, center=(0.0, 1.28, 0.05), rot=over_rot)
    # Offering burl coolamon & ochre cakes at foot of slab
    m.add_sphere("pm_coolamon_burl", 0.24, center=(0.0, 0.38, 0.42), scale_xyz=(1.25, 0.32, 0.72))
    m.add_cylinder("pm_ochre_red", 0.09, 0.08, 0.05, n_seg=10, center=(-0.08, 0.44, 0.42))
    m.add_cylinder("pm_pipeclay_white", 0.08, 0.07, 0.05, n_seg=10, center=(+0.09, 0.44, 0.42))
    _push("PM_WandjinaOverhangRockArtSlab", m, (2.65, 1.75, 2.55))

    # 7. PM_PukamaniTruceRingPoles (2.45 x 2.45 x 3.45 m)
    m = MultiMatMeshBuilder("PM_PukamaniTruceRingPoles", all_mats)
    m.add_cylinder("pm_danxia_red", 1.22, 1.16, 0.20, n_seg=20, center=(0.0, 0.10, 0.0))
    m.add_torus("pm_pipeclay_white", 0.98, 0.065, n_maj=20, n_min=6, offset=(0.0, 0.22, 0.0))
    # Trio of carved ironbark Pukamani truce poles painted in Arnhem-style rarrk & track-rings (0 Tlingit!)
    for kp, (px, pz, ph) in enumerate(((0.0, -0.28, 3.25), (-0.52, 0.34, 2.75), (0.52, 0.34, 2.55))):
        m.add_lathe("pm_rarrk_bark", [(0.18, 0.20), (0.16, ph * 0.52), (0.10, ph * 0.60), (0.16, ph * 0.68), (0.15, ph), (0.0, ph + 0.06)],
                    n_seg=12, offset=(px, 0.0, pz))
        m.add_torus("pm_ochre_yellow" if kp == 0 else "pm_celadonite_teal", 0.165, 0.025, n_maj=12, n_min=5, offset=(px, ph * 0.82, pz))
    _push("PM_PukamaniTruceRingPoles", m, (2.45, 2.45, 3.45))

    # 8. PM_OchreQuarryMortarAndCakes (2.15 x 1.75 x 1.15 m)
    m = MultiMatMeshBuilder("PM_OchreQuarryMortarAndCakes", all_mats)
    m.add_rock_boulder("pm_danxia_red", (1.04, 0.34, 0.84), base_y=0.0, seed=37)
    # 3 chiseled bedrock mortar hollows w/ granite pestles & stacked sun-drying pigment cakes
    for mx, mz, pmat in ((-0.42, -0.12, "pm_ochre_red"), (0.12, -0.22, "pm_celadonite_teal"), (0.46, 0.18, "pm_ochre_yellow")):
        m.add_annulus("pm_muller_granite", 0.12, 0.24, 0.38, 0.56, n_seg=12, offset=(mx, 0.0, mz))
        m.add_cylinder(pmat, 0.13, 0.13, 0.06, n_seg=10, center=(mx, 0.44, mz))
        m.add_cylinder("pm_muller_granite", 0.055, 0.042, 0.42, n_seg=10, center=(mx + 0.04, 0.66, mz), rot=rot_z(0.22))
    # Juniper drying hurdle w/ 6 moulded ochre/pipeclay cakes (0 pottery!)
    m.add_box("pm_coolamon_burl", (0.78, 0.05, 0.42), center=(-0.22, 0.68, 0.36), rot=rot_x(0.18))
    for kx, km in ((-0.42, "pm_ochre_red"), (-0.22, "pm_pipeclay_white"), (-0.02, "pm_celadonite_teal")):
        m.add_cylinder(km, 0.075, 0.068, 0.05, n_seg=10, center=(kx, 0.74, 0.36))
    _push("PM_OchreQuarryMortarAndCakes", m, (2.15, 1.75, 1.15))

    # 9. PM_SwitchbackAmbushCairnAndDarts (1.85 x 1.55 x 1.65 m)
    m = MultiMatMeshBuilder("PM_SwitchbackAmbushCairnAndDarts", all_mats)
    m.add_rock_boulder("pm_danxia_red", (0.88, 0.32, 0.72), base_y=0.0, seed=41)
    m.add_rock_boulder("pm_handstencil_rock", (0.62, 0.42, 0.48), base_y=0.42, cx=-0.16, cz=-0.12, seed=42)
    m.add_rock_boulder("pm_danxia_red", (0.38, 0.32, 0.34), base_y=0.98, cx=-0.14, cz=-0.10, seed=43)
    # Forked juniper dart-rest + 5 obsidian-tipped hardwood woomera darts (0 bamboo!) + carved woomera thrower
    m.add_cylinder("pm_juniper_viga", 0.05, 0.04, 0.92, n_seg=8, center=(0.38, 0.62, 0.14))
    for di in range(5):
        dz = -0.16 + di * 0.08
        m.add_tube_between("pm_juniper_viga", (-0.18, 0.42, dz), (0.68, 1.48, dz), 0.018, 0.014, n_seg=6)
        m.add_crystal_prism("pm_obsidian_flaked", (0.68, 1.48, dz), (0.62, 0.78, 0.0), 0.028, 0.14, n_sides=4)
    m.add_sphere("pm_coolamon_burl", 0.32, center=(0.24, 0.56, 0.34), scale_xyz=(0.28, 1.15, 0.12), rot=rot_z(-0.45))
    _push("PM_SwitchbackAmbushCairnAndDarts", m, (1.85, 1.55, 1.65))

    # 10. PM_PitchTusSeepCistern (2.10 x 1.75 x 1.55 m — 0 fired pottery!)
    m = MultiMatMeshBuilder("PM_PitchTusSeepCistern", all_mats)
    m.add_rock_boulder("pm_danxia_red", (1.02, 0.30, 0.84), base_y=0.0, seed=47)
    # Hollowed sandstone seep basin + juniper bark shade hood + 3 pinyon-pitch sealed willow `tus` water jugs
    m.add_annulus("pm_danxia_red", 0.36, 0.56, 0.28, 0.74, n_seg=14, offset=(-0.28, 0.0, -0.08))
    m.add_cylinder("pm_pinyon_pitch", 0.36, 0.36, 0.05, n_seg=12, center=(-0.28, 0.52, -0.08))
    m.add_box("pm_rarrk_bark", (1.18, 0.06, 0.96), center=(-0.28, 1.42, -0.14), rot=rot_x(0.20))
    for sx_s in (-0.78, 0.22):
        m.add_cylinder("pm_juniper_viga", 0.055, 0.048, 1.18, n_seg=8, center=(sx_s, 0.84, -0.44))
    for jx, jz, jsc in ((0.48, 0.16, 1.0), (0.68, -0.22, 0.86), (0.28, 0.42, 0.78)):
        m.add_lathe("pm_willow_wicker", [(0.0, 0.34), (0.14 * jsc, 0.36), (0.19 * jsc, 0.56), (0.10 * jsc, 0.76), (0.13 * jsc, 0.84), (0.0, 0.84)],
                    n_seg=14, offset=(jx, 0.0, jz))
        m.add_lathe("pm_pinyon_pitch", [(0.10 * jsc, 0.68), (0.14 * jsc, 0.84), (0.0, 0.85)], n_seg=12, offset=(jx, 0.0, jz))
    _push("PM_PitchTusSeepCistern", m, (2.10, 1.75, 1.55))

    # --- KORONA & SILKHEAD (5) ---
    # 11. Korona_SafePathHumCairn (1.55 x 1.35 x 2.35 m — 0 iron/metal, 0 letters!)
    m = MultiMatMeshBuilder("Korona_SafePathHumCairn", all_mats)
    m.add_rock_boulder("kor_tepui_quartzite", (0.74, 0.28, 0.64), base_y=0.0, seed=53)
    m.add_box("kor_tepui_quartzite", (0.92, 1.28, 0.68), center=(0.0, 0.96, 0.0))
    m.add_quad_panel("kor_hum_carved", 0.78, 1.04, center=(0.0, 0.98, 0.348))
    # Pierced wind-whistle capstone & glowing lacefan waymark bulb
    m.add_annulus("kor_tepui_quartzite", 0.14, 0.34, 1.62, 2.18, n_seg=12, axis="z", offset=(0.0, 0.0, 0.0))
    m.add_sphere("kor_lacefan_glow", 0.14, center=(0.0, 2.22, 0.0))
    _push("Korona_SafePathHumCairn", m, (1.55, 1.35, 2.35))

    # 12. Korona_ManEaterBoneWarningStake (1.65 x 1.30 x 2.65 m — 0 iron/metal!)
    m = MultiMatMeshBuilder("Korona_ManEaterBoneWarningStake", all_mats)
    m.add_rock_boulder("kor_tepui_quartzite", (0.76, 0.26, 0.60), base_y=0.0, seed=59)
    # Crossed cointree warning stakes lashed w/ golden wild silk + dried crimson pitcher hood & prey skulls
    m.add_tube_between("kor_cointree_wood", (-0.52, 0.18, 0.0), (0.42, 2.52, 0.0), 0.068, 0.045, n_seg=8)
    m.add_tube_between("kor_cointree_wood", (+0.52, 0.18, 0.0), (-0.42, 2.48, 0.08), 0.068, 0.045, n_seg=8)
    m.add_torus("kor_golden_silk", 0.16, 0.032, n_maj=12, n_min=5, axis="z", offset=(0.0, 1.42, 0.04))
    m.add_lathe("kor_pitcher_urn", [(0.0, 1.48), (0.20, 1.56), (0.24, 1.98), (0.18, 2.12)], n_seg=12, offset=(0.0, 0.0, 0.16))
    for sx_sk in (-0.36, 0.36):
        m.add_sphere("kor_bone_warn", 0.15, center=(sx_sk, 1.88, 0.12), scale_xyz=(0.9, 1.05, 1.2))
    _push("Korona_ManEaterBoneWarningStake", m, (1.65, 1.30, 2.65))

    # 13. Korona_SilkSpanAnchorBollard (2.25 x 1.85 x 1.75 m)
    m = MultiMatMeshBuilder("Korona_SilkSpanAnchorBollard", all_mats)
    m.add_box("kor_tepui_quartzite", (2.25, 0.32, 1.85), center=(0.0, 0.16, 0.0))
    # Twin inclined quartzite & cointree span bollards wrapped in gleaming golden wild-silk hawsers
    for sx_b in (-0.56, 0.56):
        m.add_cylinder("kor_tepui_quartzite", 0.34, 0.28, 1.28, n_seg=14, center=(sx_b, 0.94, 0.0), rot=rot_x(-0.14))
        for wy in (0.72, 0.96, 1.20):
            m.add_torus("kor_golden_silk", 0.32, 0.042, n_maj=16, n_min=6, offset=(sx_b, wy, 0.0), rot=rot_x(-0.14))
        m.add_cylinder("kor_cointree_wood", 0.34, 0.30, 0.14, n_seg=14, center=(sx_b, 1.62, -0.09), rot=rot_x(-0.14))
    m.add_tube_between("kor_golden_silk", (-0.56, 1.05, 0.28), (0.56, 1.05, 0.28), 0.045, n_seg=8)
    _push("Korona_SilkSpanAnchorBollard", m, (2.25, 1.85, 1.75))

    # 14. Korona_BrokenStairImperialMilestone (1.50 x 1.25 x 2.50 m — Xanadui Sound-Grid, 0 English!)
    m = MultiMatMeshBuilder("Korona_BrokenStairImperialMilestone", all_mats)
    m.add_rock_boulder("kor_tepui_quartzite", (0.72, 0.28, 0.60), base_y=0.0, seed=67)
    # Ancient fractured Imperial milestone stele bound with tepui lianas & carved in Xanadui Sound-Grid
    m.add_box("kor_tepui_quartzite", (0.86, 1.98, 0.42), center=(0.0, 1.26, 0.0), rot=rot_z(0.05))
    m.add_quad_panel("kor_xanadui_stele", 0.74, 1.68, center=(0.0, 1.30, 0.218), rot=rot_z(0.05))
    m.add_polyline_tube("kor_liana_cord", [(-0.44, 0.38, 0.22), (0.44, 0.82, 0.24), (-0.42, 1.36, -0.22), (0.38, 1.85, 0.22)], 0.028, n_seg=7)
    m.add_sphere("kor_mossy_bark", 0.26, center=(-0.22, 2.32, 0.0), scale_xyz=(1.3, 0.55, 1.0))
    _push("Korona_BrokenStairImperialMilestone", m, (1.50, 1.25, 2.50))

    # 15. Korona_ToadGuideReedLanding (2.75 x 2.05 x 1.95 m)
    m = MultiMatMeshBuilder("Korona_ToadGuideReedLanding", all_mats)
    # Cointree stilt piles + plaited inner-lake reed landing deck + carved toad-head mooring post & lacefan globe
    for sx_p in (-1.05, 0.0, 1.05):
        for sz_p in (-0.72, 0.72):
            m.add_cylinder("kor_cointree_wood", 0.10, 0.09, 0.92, n_seg=8, center=(sx_p, 0.46, sz_p))
    m.add_box("kor_reed_plaited", (2.68, 0.16, 1.92), center=(0.0, 0.88, 0.0))
    m.add_cylinder("kor_cointree_wood", 0.15, 0.13, 0.96, n_seg=12, center=(-0.92, 1.38, 0.62))
    m.add_sphere("kor_mossy_bark", 0.22, center=(-0.92, 1.82, 0.66), scale_xyz=(1.15, 0.72, 1.25))
    m.add_torus("kor_golden_silk", 0.26, 0.042, n_maj=14, n_min=6, offset=(0.58, 1.00, 0.38))
    m.add_cylinder("kor_cointree_wood", 0.045, 0.038, 0.88, n_seg=8, center=(0.98, 1.36, -0.56))
    m.add_sphere("kor_lacefan_glow", 0.16, center=(0.98, 1.82, -0.56))
    _push("Korona_ToadGuideReedLanding", m, (2.75, 2.05, 1.95))

    out_path = OUT_KOR / "cluster3_trailside_kit.glb"
    tris, nbytes, stats = export_pbr_setpieces_glb(
        out_path, "Cluster3TrailsideKit", roots, all_mats, "Krator build_cluster3_stations_and_traps.py"
    )
    assert_glb_100pct_pbr(out_path)
    assert len(stats) == 15, f"Expected 15 trailside roots, got {len(stats)}"
    for rname, rtris, bmin, bmax in stats:
        assert abs(float(bmin[1])) <= 1e-3, f"{rname}: min_y={bmin[1]} != 0.000"
    return {
        "path": str(out_path.relative_to(REPO_ROOT)).replace("\\", "/"),
        "tris": tris,
        "kb": nbytes / 1024.0,
        "roots": [s[0] for s in stats],
    }


# ==============================================================================
# 6. BUILD ALL 5 ANIMATED KORONA CARNIVORE HAZARD SETPIECES (`korona_carnivore_traps.glb`)
#    Roots: Korona_ManEaterPitcher (2.6 m), Korona_PunjiPitMembrane (Intact + Torn 4-flap),
#           Korona_BearTrapJaw, Korona_CoilTendril, Korona_NumbThornFlower
#    Clips: `idle_lure` (looping) + `snap_shut` (one-shot strike!)
# ==============================================================================

def build_5_korona_carnivore_traps(kor_mats: Dict[str, PBRMatSpec]) -> Dict[str, Any]:
    # Multi-root glTF 2.0 scene with 5 top-level root Node3Ds + shared baked `idle_lure` & `snap_shut` animations!
    nodes: List[Dict[str, Any]] = []
    name_to_idx: Dict[str, int] = {}
    vis_builders: Dict[int, MultiMatMeshBuilder] = {}
    col_specs: Dict[int, Tuple[Tuple[float, float, float], float, float, float]] = {}
    top_roots: List[int] = []

    def _add_node(name: str, parent: Optional[int], trs: Tuple[float, float, float] = (0.0, 0.0, 0.0), rot_q: Optional[List[float]] = None) -> int:
        assert name not in name_to_idx, f"Duplicate trap node {name!r}"
        ni = len(nodes)
        nodes.append({
            "name": name,
            "translation": [float(c) for c in trs],
            "rotation": [0.0, 0.0, 0.0, 1.0] if rot_q is None else [float(c) for c in rot_q],
            "children": [],
        })
        name_to_idx[name] = ni
        if parent is None:
            top_roots.append(ni)
        else:
            nodes[parent]["children"].append(ni)
        return ni

    def _add_vis(name: str, parent: int, mb: MultiMatMeshBuilder, trs: Tuple[float, float, float] = (0.0, 0.0, 0.0)) -> int:
        ni = _add_node(name, parent, trs)
        vis_builders[ni] = mb
        return ni

    def _add_col(name: str, parent: int, whd: Tuple[float, float, float]) -> int:
        ni = _add_node(name, parent)
        col_specs[ni] = (whd, 0.0, 0.0, 0.0)
        return ni

    # 1. Korona_ManEaterPitcher (1.75 x 1.75 x 2.60 m)
    r1 = _add_node("Korona_ManEaterPitcher", None)
    b1 = MultiMatMeshBuilder("PitcherBody", kor_mats)
    b1.add_cylinder("kor_mossy_bark", 0.86, 0.74, 0.22, n_seg=18, center=(0.0, 0.11, 0.0))
    # Fluted bulbous crimson-veined digestive urn rising to ribbed bioluminescent peristome lip at y = 1.98 m
    urn_prof = [
        (0.0, 0.18), (0.58, 0.22), (0.72, 0.68), (0.64, 1.25),
        (0.52, 1.68), (0.62, 1.96), (0.50, 1.98), (0.44, 1.45), (0.0, 1.38),
    ]
    b1.add_lathe("kor_pitcher_urn", urn_prof, n_seg=20)
    b1.add_torus("kor_peristome_lure", 0.56, 0.075, n_maj=20, n_min=8, offset=(0.0, 1.96, 0.0))
    _add_vis("Korona_ManEaterPitcher_Urn", r1, b1)

    lid1 = MultiMatMeshBuilder("PitcherLid", kor_mats)
    lid1.add_sphere("kor_pitcher_throat", 0.56, center=(0.0, 0.34, 0.36), scale_xyz=(1.05, 0.22, 1.15), rot=rot_x(-0.52))
    lid1.add_sphere("kor_lacefan_glow", 0.14, center=(0.0, 0.26, 0.42), scale_xyz=(1.2, 0.4, 1.2))
    _add_vis("Korona_ManEaterPitcher_Lid", r1, lid1, trs=(0.0, 2.02, -0.52))

    lure1 = MultiMatMeshBuilder("PitcherLures", kor_mats)
    for kl in range(3):
        a = (kl + 0.5) * TAU / 3.0
        lure1.add_polyline_taper("kor_tendril_flesh", [
            (0.58 * math.sin(a), 0.0, 0.58 * math.cos(a)),
            (0.84 * math.sin(a), 0.32, 0.84 * math.cos(a)),
            (0.72 * math.sin(a), 0.54, 0.72 * math.cos(a)),
        ], 0.045, 0.016, n_seg=8)
        lure1.add_sphere("kor_lacefan_glow", 0.055, center=(0.72 * math.sin(a), 0.55, 0.72 * math.cos(a)))
    _add_vis("Korona_ManEaterPitcher_Lure", r1, lure1, trs=(0.0, 1.72, 0.0))
    _add_col("Korona_ManEaterPitcher_Col-convcolonly", r1, (1.50, 2.40, 1.50))

    # 2. Korona_PunjiPitMembrane (2.40 x 2.40 x 1.15 m — Intact + Torn 4-flap groups!)
    r2 = _add_node("Korona_PunjiPitMembrane", None)
    b2 = MultiMatMeshBuilder("PunjiPitRim", kor_mats)
    b2.add_annulus("kor_mossy_bark", 0.78, 1.20, 0.0, 0.42, n_seg=20)
    b2.add_cylinder("kor_tepui_quartzite", 0.82, 0.82, 0.06, n_seg=18, center=(0.0, 0.03, 0.0))
    b2.add_torus("kor_lacefan_glow", 0.84, 0.038, n_maj=20, n_min=6, offset=(0.0, 0.42, 0.0))
    # Ring of sharpened obsidian & chitin punji spikes inside pit floor (`y = 0.06..0.38 m`)
    for ks in range(9):
        a = ks * TAU / 9.0
        rr = 0.28 if ks % 2 == 0 else 0.52
        b2.add_crystal_prism("kor_obsidian" if ks % 2 == 0 else "kor_chitin_dark",
                             (rr * math.sin(a), 0.05, rr * math.cos(a)), (0.0, 1.0, 0.0), 0.048, 0.34, n_sides=5)
    _add_vis("Korona_PunjiPitMembrane_RimAndSpikes", r2, b2)

    # Group A: Intact deceptive bog membrane skin
    g_intact = _add_node("Korona_PunjiPitMembrane_Intact", r2, trs=(0.0, 0.40, 0.0))
    m_int = MultiMatMeshBuilder("IntactSkin", kor_mats)
    m_int.add_sphere("kor_membrane_intact", 0.82, center=(0.0, 0.02, 0.0), scale_xyz=(1.0, 0.10, 1.0))
    _add_vis("Korona_PunjiPitMembrane_IntactMesh", g_intact, m_int)

    # Group B: Torn 4-flap ruptured membrane group (`Flap_N`, `Flap_E`, `Flap_S`, `Flap_W`)
    g_torn = _add_node("Korona_PunjiPitMembrane_TornFlaps", r2, trs=(0.0, 0.42, 0.0))
    for fnm, fx, fz, fyaw in (("Flap_N", 0.0, -0.78, 0.0), ("Flap_S", 0.0, 0.78, math.pi),
                              ("Flap_E", 0.78, 0.0, -0.5 * math.pi), ("Flap_W", -0.78, 0.0, 0.5 * math.pi)):
        fm = MultiMatMeshBuilder(fnm, kor_mats)
        fm.add_sphere("kor_pitcher_throat", 0.38, center=(0.0, 0.18, 0.24), scale_xyz=(0.95, 0.14, 0.90), rot=rot_x(-0.55))
        _add_vis(f"Korona_PunjiPitMembrane_{fnm}", g_torn, fm, trs=(fx, 0.0, fz))
        nodes[name_to_idx[f"Korona_PunjiPitMembrane_{fnm}"]]["rotation"] = _quat_axis_angle((0.0, 1.0, 0.0), fyaw)
    _add_col("Korona_PunjiPitMembrane_Col-convcolonly", r2, (2.15, 0.55, 2.15))

    # 3. Korona_BearTrapJaw (2.10 x 1.80 x 1.25 m)
    r3 = _add_node("Korona_BearTrapJaw", None)
    b3 = MultiMatMeshBuilder("BearTrapBase", kor_mats)
    b3.add_cylinder("kor_mossy_bark", 0.88, 0.76, 0.22, n_seg=18, center=(0.0, 0.11, 0.0))
    for kb in range(6):
        a = kb * TAU / 6.0
        b3.add_sphere("kor_tendril_flesh", 0.42, center=(0.56 * math.sin(a), 0.22, 0.56 * math.cos(a)),
                      scale_xyz=(0.65, 0.18, 1.15), rot=rot_y(a))
    b3.add_sphere("kor_peristome_lure", 0.20, center=(0.0, 0.32, 0.0), scale_xyz=(0.8, 0.55, 1.6))
    _add_vis("Korona_BearTrapJaw_Rosette", r3, b3)

    for sgn, lnm in ((-1.0, "Korona_BearTrapJaw_LobeL"), (1.0, "Korona_BearTrapJaw_LobeR")):
        lm = MultiMatMeshBuilder(lnm, kor_mats)
        lm.add_sphere("kor_pitcher_urn", 0.62, center=(sgn * 0.42, 0.22, 0.0), scale_xyz=(0.82, 0.16, 1.18), rot=rot_z(-sgn * 0.42))
        for kt in range(6):
            tz = -0.52 + kt * 0.21
            lm.add_crystal_prism("kor_chitin_dark", (sgn * 0.76, 0.40, tz), (-sgn * 0.45, 0.88, 0.0), 0.036, 0.28, n_sides=4)
        lm.add_sphere("kor_lacefan_glow", 0.08, center=(sgn * 0.34, 0.28, 0.0), scale_xyz=(0.6, 0.8, 1.8))
        _add_vis(lnm, r3, lm, trs=(sgn * 0.08, 0.28, 0.0))
    _add_col("Korona_BearTrapJaw_Col-convcolonly", r3, (1.85, 1.05, 1.60))

    # 4. Korona_CoilTendril (1.90 x 1.90 x 2.25 m)
    r4 = _add_node("Korona_CoilTendril", None)
    b4 = MultiMatMeshBuilder("CoilBulbBase", kor_mats)
    b4.add_cylinder("kor_tepui_quartzite", 0.78, 0.72, 0.20, n_seg=16, center=(0.0, 0.10, 0.0))
    b4.add_sphere("kor_pitcher_urn", 0.46, center=(0.0, 0.38, 0.0), scale_xyz=(1.1, 0.78, 1.1))
    _add_vis("Korona_CoilTendril_Bulb", r4, b4)

    for kw in range(3):
        a = kw * TAU / 3.0
        wm = MultiMatMeshBuilder(f"CoilWhip_{kw}", kor_mats)
        pts_w = [
            (0.0, 0.0, 0.0),
            (0.38 * math.sin(a), 0.56, 0.38 * math.cos(a)),
            (0.54 * math.sin(a + 0.4), 1.18, 0.54 * math.cos(a + 0.4)),
            (0.26 * math.sin(a + 1.0), 1.66, 0.26 * math.cos(a + 1.0)),
        ]
        wm.add_polyline_taper("kor_tendril_flesh", pts_w, 0.11, 0.032, n_seg=10)
        wm.add_sphere("kor_lacefan_glow", 0.095, center=pts_w[-1])
        _add_vis(f"Korona_CoilTendril_Whip{kw}", r4, wm, trs=(0.24 * math.sin(a), 0.48, 0.24 * math.cos(a)))
    _add_col("Korona_CoilTendril_Col-convcolonly", r4, (1.65, 2.05, 1.65))

    # 5. Korona_NumbThornFlower (1.80 x 1.80 x 1.65 m)
    r5 = _add_node("Korona_NumbThornFlower", None)
    b5 = MultiMatMeshBuilder("NumbThornCalyx", kor_mats)
    b5.add_cylinder("kor_mossy_bark", 0.72, 0.64, 0.20, n_seg=16, center=(0.0, 0.10, 0.0))
    b5.add_lathe("kor_tendril_flesh", [(0.0, 0.18), (0.34, 0.22), (0.28, 0.68), (0.42, 0.88), (0.0, 0.84)], n_seg=14)
    _add_vis("Korona_NumbThornFlower_Calyx", r5, b5)

    pet5 = MultiMatMeshBuilder("NumbThornPetals", kor_mats)
    for kp in range(5):
        a = kp * TAU / 5.0
        pet5.add_sphere("kor_numbthorn_petal", 0.44, center=(0.46 * math.sin(a), 0.16, 0.46 * math.cos(a)),
                        scale_xyz=(0.52, 0.16, 1.05), rot=rot_y(a) @ rot_x(-0.34))
        pet5.add_crystal_prism("kor_chitin_dark", (0.76 * math.sin(a), 0.30, 0.76 * math.cos(a)),
                               (-0.4 * math.sin(a), 0.9, -0.4 * math.cos(a)), 0.028, 0.18, n_sides=4)
    _add_vis("Korona_NumbThornFlower_Petals", r5, pet5, trs=(0.0, 0.86, 0.0))

    stg5 = MultiMatMeshBuilder("NumbThornStinger", kor_mats)
    stg5.add_crystal_prism("kor_obsidian", (0.0, 0.0, 0.0), (0.0, 1.0, 0.0), 0.075, 0.56, n_sides=6)
    stg5.add_torus("kor_peristome_lure", 0.14, 0.038, n_maj=14, n_min=6, offset=(0.0, 0.12, 0.0))
    stg5.add_sphere("kor_lacefan_glow", 0.075, center=(0.0, 0.54, 0.0))
    _add_vis("Korona_NumbThornFlower_Stinger", r5, stg5, trs=(0.0, 0.84, 0.0))
    _add_col("Korona_NumbThornFlower_Col-convcolonly", r5, (1.60, 1.50, 1.60))

    # Compile & enforce exact min_y = 0.00000 per root!
    compiled: Dict[int, List[Dict[str, Any]]] = {}
    used_mats: List[str] = []
    used_set: Set[str] = set()
    for ni, mb in vis_builders.items():
        prims = mb.compile_primitives()
        compiled[ni] = prims
        for p in prims:
            mn = str(p["material"])
            if mn not in used_set:
                used_set.add(mn)
                used_mats.append(mn)

    def _root_pts(r_ni: int) -> np.ndarray:
        pts_l: List[np.ndarray] = []
        def _w(ni: int, pr: np.ndarray, pp: np.ndarray) -> None:
            nd = nodes[ni]
            wr = pr @ _rot_from_quat(nd["rotation"])
            wp = pp + pr @ np.asarray(nd["translation"], dtype=np.float32)
            if ni in compiled:
                for p in compiled[ni]:
                    pts_l.append(p["pos"] @ wr.T + wp)
            for ch in nd["children"]:
                _w(ch, wr, wp)
        _w(r_ni, np.eye(3, dtype=np.float32), np.zeros(3, dtype=np.float32))
        return np.vstack(pts_l)

    # Fit Korona_ManEaterPitcher to exact 2.60 m height and zero-floor all 5 roots!
    for r_ni in top_roots:
        rp = _root_pts(r_ni)
        rnm = str(nodes[r_ni]["name"])
        dy = -float(rp[:, 1].min())
        if abs(dy) > 1e-6:
            for ch in nodes[r_ni]["children"]:
                if ch not in col_specs:
                    nodes[ch]["translation"][1] += dy
        if rnm == "Korona_ManEaterPitcher":
            rp2 = _root_pts(r_ni)
            h_cur = float(rp2[:, 1].max() - rp2[:, 1].min())
            sy = 2.60 / max(h_cur, 1e-4)
            for ch in nodes[r_ni]["children"]:
                if ch in vis_builders:
                    for m_k in vis_builders[ch]._pos:
                        for i in range(len(vis_builders[ch]._pos[m_k])):
                            vis_builders[ch]._pos[m_k][i][:, 1] *= sy
                    compiled[ch] = vis_builders[ch].compile_primitives()
                nodes[ch]["translation"][1] *= sy

    spec_by_mname = {f"mat_{s.name}": s for s in kor_mats.values()}
    bin_chunks: List[bytes] = []
    buffer_views: List[Dict[str, Any]] = []
    accessors: List[Dict[str, Any]] = []
    byte_offset = 0

    def _bv(raw: bytes, target: Optional[int] = None) -> int:
        nonlocal byte_offset
        pad = (4 - (len(raw) % 4)) % 4
        idx = len(buffer_views)
        e: Dict[str, Any] = {"buffer": 0, "byteOffset": byte_offset, "byteLength": len(raw)}
        if target is not None:
            e["target"] = target
        buffer_views.append(e)
        bin_chunks.append(raw + (b"\x00" * pad))
        byte_offset += len(raw) + pad
        return idx

    def _acc(arr: np.ndarray, comp: int, atype: str, target: Optional[int], minmax: bool = False) -> int:
        ac = np.ascontiguousarray(arr)
        bv_i = _bv(ac.tobytes(), target=target)
        entry: Dict[str, Any] = {"bufferView": bv_i, "byteOffset": 0, "componentType": comp, "count": int(len(ac)), "type": atype}
        if minmax:
            fl = ac.reshape(len(ac), -1)
            entry["min"] = [float(fl[:, 0].min())] if fl.shape[1] == 1 else [float(x) for x in fl.min(axis=0)]
            entry["max"] = [float(fl[:, 0].max())] if fl.shape[1] == 1 else [float(x) for x in fl.max(axis=0)]
        idx = len(accessors)
        accessors.append(entry)
        return idx

    samplers = [
        {"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497},
        {"magFilter": 9729, "minFilter": 9987, "wrapS": 33071, "wrapT": 33071},
    ]
    images, textures, materials_list = [], [], []
    mat_idx_map: Dict[str, int] = {}
    img_dedup: Dict[bytes, int] = {}
    tex_dedup: Dict[Tuple[int, int], int] = {}

    for mname in used_mats:
        mspec = spec_by_mname[mname]
        alb_jpg, orm_jpg, nrm_jpg = bake_pbr_textures(mspec)
        samp_i = 0 if mspec.wrap_repeat else 1
        t_ids = []
        for sfx, jb in (("albedo", alb_jpg), ("orm", orm_jpg), ("normal", nrm_jpg)):
            ii = img_dedup.get(jb)
            if ii is None:
                ii = len(images)
                images.append({"name": f"{mspec.name}_{sfx}", "bufferView": _bv(jb, None), "mimeType": "image/jpeg"})
                img_dedup[jb] = ii
            tk = (samp_i, ii)
            ti = tex_dedup.get(tk)
            if ti is None:
                ti = len(textures)
                textures.append({"sampler": samp_i, "source": ii})
                tex_dedup[tk] = ti
            t_ids.append(ti)
        me: Dict[str, Any] = {
            "name": mname,
            "pbrMetallicRoughness": {
                "baseColorFactor": [1.0, 1.0, 1.0, 1.0],
                "baseColorTexture": {"index": t_ids[0]},
                "metallicFactor": 1.0,
                "roughnessFactor": 1.0,
                "metallicRoughnessTexture": {"index": t_ids[1]},
            },
            "normalTexture": {"index": t_ids[2], "scale": 1.0},
            "occlusionTexture": {"index": t_ids[1], "strength": 0.85},
            "doubleSided": True,
        }
        if mspec.emissive_factor is not None:
            me["emissiveFactor"] = [float(x) for x in mspec.emissive_factor]
            me["emissiveTexture"] = {"index": t_ids[0]}
        mat_idx_map[mname] = len(materials_list)
        materials_list.append(me)

    meshes_list: List[Dict[str, Any]] = []
    vis_tris = 0
    for ni, prims in compiled.items():
        g_prims = []
        for p in prims:
            pos, idx = p["pos"], p["idx"]
            ap = _acc(pos, 5126, "VEC3", 34962, minmax=True)
            an = _acc(p["nrm"], 5126, "VEC3", 34962)
            at = _acc(p["tan"], 5126, "VEC4", 34962)
            au = _acc(p["uv"], 5126, "VEC2", 34962)
            ai = _acc(idx.astype(np.uint16), 5123, "SCALAR", 34963)
            vis_tris += len(idx) // 3
            g_prims.append({"attributes": {"POSITION": ap, "NORMAL": an, "TANGENT": at, "TEXCOORD_0": au}, "indices": ai, "material": mat_idx_map[str(p["material"])], "mode": 4})
        nodes[ni]["mesh"] = len(meshes_list)
        meshes_list.append({"name": f"{nodes[ni]['name']}Mesh", "primitives": g_prims})

    for ni, (whd, cy0, ccx, ccz) in col_specs.items():
        col = build_convex_box_collider(whd, y0=cy0, cx=ccx, cz=ccz)
        ap = _acc(col["pos"], 5126, "VEC3", 34962, minmax=True)
        an = _acc(col["nrm"], 5126, "VEC3", 34962)
        at = _acc(col["tan"], 5126, "VEC4", 34962)
        au = _acc(col["uv"], 5126, "VEC2", 34962)
        ai = _acc(col["idx"].astype(np.uint16), 5123, "SCALAR", 34963)
        nodes[ni]["mesh"] = len(meshes_list)
        meshes_list.append({"name": f"{nodes[ni]['name']}Mesh", "primitives": [{"attributes": {"POSITION": ap, "NORMAL": an, "TANGENT": at, "TEXCOORD_0": au}, "indices": ai, "material": 0, "mode": 4}]})

    for nd in nodes:
        if not nd["children"]:
            nd.pop("children", None)

    def _trap_pose_idle(u: float) -> PoseDict:
        s = math.sin(TAU * u)
        return {
            "Korona_ManEaterPitcher_Lid": (None, _quat_axis_angle((1.0, 0.0, 0.0), 0.10 * s)),
            "Korona_ManEaterPitcher_Lure": (None, _quat_axis_angle((0.0, 1.0, 0.0), 0.18 * s)),
            "Korona_PunjiPitMembrane_Intact": ((0.0, 0.018 * s, 0.0), None),
            "Korona_PunjiPitMembrane_Flap_N": (None, _quat_axis_angle((1.0, 0.0, 0.0), 0.05 * s)),
            "Korona_PunjiPitMembrane_Flap_S": (None, _quat_axis_angle((1.0, 0.0, 0.0), 0.05 * s)),
            "Korona_PunjiPitMembrane_Flap_E": (None, _quat_axis_angle((1.0, 0.0, 0.0), 0.05 * s)),
            "Korona_PunjiPitMembrane_Flap_W": (None, _quat_axis_angle((1.0, 0.0, 0.0), 0.05 * s)),
            "Korona_BearTrapJaw_LobeL": (None, _quat_axis_angle((0.0, 0.0, 1.0), 0.12 * (0.5 + 0.5 * s))),
            "Korona_BearTrapJaw_LobeR": (None, _quat_axis_angle((0.0, 0.0, 1.0), -0.12 * (0.5 + 0.5 * s))),
            "Korona_CoilTendril_Whip0": (None, _quat_axis_angle((1.0, 0.0, 0.4), 0.16 * s)),
            "Korona_CoilTendril_Whip1": (None, _quat_axis_angle((-0.5, 0.0, 1.0), 0.16 * math.cos(TAU * u))),
            "Korona_CoilTendril_Whip2": (None, _quat_axis_angle((-0.5, 0.0, -1.0), -0.16 * s)),
            "Korona_NumbThornFlower_Petals": (None, _quat_axis_angle((0.0, 1.0, 0.0), 0.12 * s)),
            "Korona_NumbThornFlower_Stinger": ((0.0, 0.03 * (0.5 + 0.5 * s), 0.0), None),
        }

    def _trap_pose_snap(u: float) -> PoseDict:
        # Rapid predatory snap strike peaking at u = 0.35 and holding shut before slow reset
        snap = min(1.0, u / 0.25) if u < 0.25 else max(0.0, 1.0 - (u - 0.65) / 0.35) if u > 0.65 else 1.0
        return {
            "Korona_ManEaterPitcher_Lid": (None, _quat_axis_angle((1.0, 0.0, 0.0), 0.62 * snap)),
            "Korona_ManEaterPitcher_Lure": (None, _quat_axis_angle((0.0, 1.0, 0.0), -0.45 * snap)),
            "Korona_PunjiPitMembrane_Intact": ((0.0, -0.30 * snap, 0.0), None),
            "Korona_PunjiPitMembrane_Flap_N": (None, _quat_axis_angle((1.0, 0.0, 0.0), -0.52 * snap)),
            "Korona_PunjiPitMembrane_Flap_S": (None, _quat_axis_angle((1.0, 0.0, 0.0), -0.52 * snap)),
            "Korona_PunjiPitMembrane_Flap_E": (None, _quat_axis_angle((1.0, 0.0, 0.0), -0.52 * snap)),
            "Korona_PunjiPitMembrane_Flap_W": (None, _quat_axis_angle((1.0, 0.0, 0.0), -0.52 * snap)),
            "Korona_BearTrapJaw_LobeL": (None, _quat_axis_angle((0.0, 0.0, 1.0), -0.52 * snap)),
            "Korona_BearTrapJaw_LobeR": (None, _quat_axis_angle((0.0, 0.0, 1.0), +0.52 * snap)),
            "Korona_CoilTendril_Whip0": (None, _quat_axis_angle((1.0, 0.0, 0.0), -0.58 * snap)),
            "Korona_CoilTendril_Whip1": (None, _quat_axis_angle((-0.5, 0.0, 0.86), -0.58 * snap)),
            "Korona_CoilTendril_Whip2": (None, _quat_axis_angle((-0.5, 0.0, -0.86), -0.58 * snap)),
            "Korona_NumbThornFlower_Petals": (None, _quat_axis_angle((0.0, 1.0, 0.0), 0.55 * snap)),
            "Korona_NumbThornFlower_Stinger": ((0.0, 0.24 * snap, 0.0), None),
        }

    animations = []
    for cname, dur, loop, pfn in (("idle_lure", 3.6, True, _trap_pose_idle), ("snap_shut", 1.6, False, _trap_pose_snap)):
        n_fr = 25
        times = np.linspace(0.0, dur, n_fr, dtype=np.float32)
        u_vals = np.linspace(0.0, 1.0, n_fr, dtype=np.float64)
        s0 = pfn(0.0)
        trs_m: Dict[str, List[np.ndarray]] = {k: [] for k, (dt, _) in s0.items() if dt is not None}
        rot_m: Dict[str, List[np.ndarray]] = {k: [] for k, (_, dq) in s0.items() if dq is not None}
        for u in u_vals:
            fr = pfn(float(u))
            for nm in s0:
                ni = name_to_idx[nm]
                rt = np.asarray(nodes[ni]["translation"], dtype=np.float64)
                rq = np.asarray(nodes[ni]["rotation"], dtype=np.float64)
                dt, dq = fr[nm]
                if nm in trs_m and dt is not None:
                    trs_m[nm].append((rt + np.asarray(dt, dtype=np.float64)).astype(np.float32))
                if nm in rot_m and dq is not None:
                    qa = _quat_mul(rq, dq)
                    if rot_m[nm] and float(np.dot(rot_m[nm][-1], qa)) < 0.0:
                        qa = -qa
                    rot_m[nm].append(qa.astype(np.float32))
        ta = _acc(times, 5126, "SCALAR", None, minmax=True)
        samps, chans = [], []
        for nm, al in trs_m.items():
            va = _acc(np.vstack(al), 5126, "VEC3", None, minmax=True)
            samps.append({"input": ta, "output": va, "interpolation": "LINEAR"})
            chans.append({"sampler": len(samps) - 1, "target": {"node": name_to_idx[nm], "path": "translation"}})
        for nm, al in rot_m.items():
            qa = _acc(np.vstack(al), 5126, "VEC4", None)
            samps.append({"input": ta, "output": qa, "interpolation": "LINEAR"})
            chans.append({"sampler": len(samps) - 1, "target": {"node": name_to_idx[nm], "path": "rotation"}})
        animations.append({"name": cname, "samplers": samps, "channels": chans, "extras": {"loop": loop}})

    gltf = {
        "asset": {"version": "2.0", "generator": "Krator build_cluster3_stations_and_traps.py"},
        "scene": 0,
        "scenes": [{"name": "KoronaCarnivoreTraps", "nodes": top_roots}],
        "nodes": nodes,
        "meshes": meshes_list,
        "materials": materials_list,
        "textures": textures,
        "images": images,
        "samplers": samplers,
        "accessors": accessors,
        "bufferViews": buffer_views,
        "buffers": [{"byteLength": byte_offset}],
        "animations": animations,
    }
    jb_raw = json.dumps(gltf, separators=(",", ":"), allow_nan=False).encode("utf-8")
    j_pad = (4 - (len(jb_raw) % 4)) % 4
    json_chunk = jb_raw + (b" " * j_pad)
    bin_blob = b"".join(bin_chunks)
    total_len = 12 + 8 + len(json_chunk) + 8 + len(bin_blob)
    out_path = OUT_KOR / "korona_carnivore_traps.glb"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    with open(out_path, "wb") as f:
        f.write(struct.pack("<III", 0x46546C67, 2, total_len))
        f.write(struct.pack("<II", len(json_chunk), 0x4E4F534A))
        f.write(json_chunk)
        f.write(struct.pack("<II", len(bin_blob), 0x004E4942))
        f.write(bin_blob)

    assert_glb_100pct_pbr(out_path)
    return {
        "path": str(out_path.relative_to(REPO_ROOT)).replace("\\", "/"),
        "tris": vis_tris,
        "kb": total_len / 1024.0,
        "roots": [str(nodes[ri]["name"]) for ri in top_roots],
        "clips": [a["name"] for a in animations],
    }


def main() -> None:
    print("=== Building Cluster 3 Hero Stations (9), Trailside Setpieces (15) & Korona Carnivore Traps (5) ===")
    br_mats = build_beast_rider_mats()
    pm_mats = build_painted_men_mats()
    kor_mats = build_korona_tribal_zero_metal_mats()
    sh_mats = build_silkhead_zero_iron_mats()

    st_results = build_9_cluster3_hero_stations(br_mats, pm_mats, kor_mats, sh_mats)
    print("\n[Hero Stations — 9/9 Built & 8-Phase Clearance Audited]")
    for r in st_results:
        w, d, h = r["wdh"]
        print(f"  [OK] {r['path']:<58} | {r['tris']:>4d} tris | {w:.2f}x{d:.2f}x{h:.2f} m | min_y={r['min_y']:+.5f} | clear={r['min_clear_cm']:.1f} cm")

    all_ts_mats: Dict[str, PBRMatSpec] = {}
    all_ts_mats.update(br_mats)
    all_ts_mats.update(pm_mats)
    all_ts_mats.update(kor_mats)
    ts_res = build_15_cluster3_trailside_setpieces(all_ts_mats)
    print(f"\n[Trailside Setpieces — 15/15 Roots] {ts_res['path']} | {ts_res['tris']} tris | {ts_res['kb']:.1f} KB")

    trap_res = build_5_korona_carnivore_traps(kor_mats)
    print(f"[Carnivore Hazards  —  5/5 Roots] {trap_res['path']} | {trap_res['tris']} tris | {trap_res['kb']:.1f} KB | clips={trap_res['clips']}")
    print("\n[SUCCESS] All Cluster 3 Hero Stations, Trailside Setpieces & Animated Carnivore Traps verified 100% PBR!")


if __name__ == "__main__":
    main()
