#!/usr/bin/env python3
"""
godot/tools/build_cluster1_stations_and_trailside.py
Deterministic 100%-PBR Procedural Builder for Cluster 1B/1C:
  1. 8 Animated Multi-Node Hero Stations (.glb) with embedded `idle_loop`, `work_cycle`, `interact_burst`
     clips, `*-convcolonly` StaticBody3D colliders, `Anchor_Operator_*` & `Anchor_Player` markers:
       - godot/data/locus/locus_pumpjack_walking_beam_rig.glb            (4.80 x 1.80 x 3.90 m)
       - godot/data/locus/locus_starfish_rotary_kelly_rig.glb            (5.40 x 4.80 x 8.60 m)
       - godot/data/locus/locus_fractional_cracking_retort_rig.glb       (3.80 x 2.20 x 3.60 m)
       - godot/data/yuni/verge_naphtha_cableway_hoist_rig.glb            (6.20 x 4.60 x 4.80 m)
       - godot/data/yuni/yuni_grand_vault_geothermal_governor.glb        (3.20 x 2.60 x 3.40 m)
       - godot/data/yuni/siphon_sulfur_wax_cauldron_rig.glb              (3.00 x 2.60 x 2.50 m)
       - godot/data/qiblai/qiblai_water_great_wheel_rig.glb              (4.40 x 4.40 x 5.20 m)
       - godot/data/compasshills/compass_lodestone_flux_theodolite_rig.glb (1.80 x 1.80 x 1.95 m, 0.00 iron!)
  2. 10 Trailside Setpiece Roots in `godot/data/yuni/yuni_qiblai_geomancer_trailside_kit.glb`
     (globally unique child Node3D names across all 10 roots, Compass Hills 0.00 iron enforced!)
  3. Articulated Caravan Tank-Wagon `locus_naphtha_tank_wagon` in `godot/data/vehicles/cluster1_wagons.glb`
     (1.75 m W x 3.90 m L x 2.15 m H, `DraftHitch` + `HitchSocket` + `Pivot_Wheel_FL/FR/RL/RR` + `*-convcolonly`).

Hard Contracts:
  - ZERO untextured or COLOR_0 primitives: every primitive has TEXCOORD_0, Lengyel VEC4 TANGENT,
    and 3-map PBR textures sampled from `core/materials/{library,patterns}/`.
  - In-world stencils strictly use 27-letter Yuni Gate Capitals codes or Tocharian Sound-Grid aksaras (0 English prose!).
  - Compass Hills Law: `compass_lodestone_flux_theodolite_rig`, `Compass_NoIronThirdStoneStele`, and
    `Compass_BronzePlugFeatherSplitTor` use 0.00 ferrous iron/steel (tin-bronze, copper, porcelain,
    cork-oak, fluxgrass, nephrite jade, and dielectric lodestone stone only!).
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

OUT_LOCUS = REPO_ROOT / "godot" / "data" / "locus"
OUT_YUNI = REPO_ROOT / "godot" / "data" / "yuni"
OUT_QIBLAI = REPO_ROOT / "godot" / "data" / "qiblai"
OUT_COMPASS = REPO_ROOT / "godot" / "data" / "compasshills"
OUT_VEHICLES = REPO_ROOT / "godot" / "data" / "vehicles"


# ==============================================================================
# 1. CANONICAL IN-WORLD EPIGRAPHY PAINTERS (0 ENGLISH PROSE!)
#    - 27-Letter Yuni Gate Capitals (`lore/tongues-of-krator.html#yuni`)
#    - Tocharian Sound-Grid (`lore/tongues-of-krator.html#xanadui`)
#    - Compass Hills Non-Ferrous Geometric Rose & Third-Stone Glyphs
# ==============================================================================

# Vector stroke definitions in [0..1]x[0..1] cell for bridged Yuni Gate Capitals + `&` + numerals
_GATE_GLYPHS: Dict[str, List[Tuple[float, float, float, float]]] = {
    "A": [(0.12, 0.92, 0.44, 0.08), (0.88, 0.92, 0.56, 0.08), (0.26, 0.58, 0.74, 0.58)],
    "C": [(0.82, 0.22, 0.56, 0.08), (0.44, 0.08, 0.16, 0.28), (0.16, 0.36, 0.16, 0.64), (0.16, 0.72, 0.44, 0.92), (0.56, 0.92, 0.82, 0.78)],
    "D": [(0.16, 0.08, 0.16, 0.92), (0.28, 0.08, 0.68, 0.14), (0.68, 0.14, 0.84, 0.50), (0.84, 0.50, 0.68, 0.86), (0.68, 0.86, 0.28, 0.92)],
    "E": [(0.16, 0.08, 0.16, 0.92), (0.28, 0.08, 0.84, 0.08), (0.28, 0.50, 0.72, 0.50), (0.28, 0.92, 0.84, 0.92)],
    "G": [(0.80, 0.20, 0.48, 0.08), (0.38, 0.08, 0.14, 0.30), (0.14, 0.38, 0.14, 0.68), (0.14, 0.74, 0.46, 0.92), (0.56, 0.92, 0.84, 0.76), (0.84, 0.76, 0.84, 0.52), (0.54, 0.52, 0.84, 0.52)],
    "H": [(0.16, 0.08, 0.16, 0.92), (0.84, 0.08, 0.84, 0.92), (0.28, 0.50, 0.72, 0.50)],
    "I": [(0.26, 0.08, 0.74, 0.08), (0.50, 0.18, 0.50, 0.82), (0.26, 0.92, 0.74, 0.92)],
    "K": [(0.18, 0.08, 0.18, 0.92), (0.82, 0.10, 0.30, 0.50), (0.34, 0.54, 0.84, 0.92)],
    "L": [(0.18, 0.08, 0.18, 0.92), (0.30, 0.92, 0.84, 0.92)],
    "M": [(0.12, 0.92, 0.12, 0.08), (0.20, 0.14, 0.50, 0.56), (0.80, 0.14, 0.50, 0.56), (0.88, 0.92, 0.88, 0.08)],
    "N": [(0.16, 0.92, 0.16, 0.08), (0.26, 0.14, 0.74, 0.86), (0.84, 0.92, 0.84, 0.08)],
    "O": [(0.44, 0.08, 0.16, 0.28), (0.16, 0.36, 0.16, 0.64), (0.16, 0.72, 0.44, 0.92), (0.56, 0.92, 0.84, 0.72), (0.84, 0.64, 0.84, 0.36), (0.84, 0.28, 0.56, 0.08)],
    "P": [(0.18, 0.08, 0.18, 0.92), (0.30, 0.08, 0.74, 0.14), (0.74, 0.14, 0.82, 0.32), (0.82, 0.32, 0.72, 0.50), (0.72, 0.50, 0.30, 0.52)],
    "R": [(0.18, 0.08, 0.18, 0.92), (0.30, 0.08, 0.74, 0.14), (0.74, 0.14, 0.82, 0.32), (0.82, 0.32, 0.72, 0.48), (0.72, 0.48, 0.30, 0.50), (0.52, 0.56, 0.84, 0.92)],
    "T": [(0.10, 0.08, 0.90, 0.08), (0.50, 0.20, 0.50, 0.92)],
    "U": [(0.16, 0.08, 0.16, 0.72), (0.16, 0.76, 0.44, 0.92), (0.56, 0.92, 0.84, 0.76), (0.84, 0.72, 0.84, 0.08)],
    "V": [(0.12, 0.08, 0.45, 0.88), (0.88, 0.08, 0.55, 0.88)],
    "Y": [(0.14, 0.08, 0.46, 0.48), (0.86, 0.08, 0.54, 0.48), (0.50, 0.56, 0.50, 0.92)],
    "&": [(0.72, 0.26, 0.48, 0.08), (0.42, 0.08, 0.22, 0.24), (0.22, 0.28, 0.76, 0.88), (0.42, 0.48, 0.16, 0.72), (0.16, 0.76, 0.46, 0.92), (0.54, 0.92, 0.86, 0.64)],
    "0": [(0.44, 0.08, 0.18, 0.28), (0.18, 0.36, 0.18, 0.64), (0.18, 0.72, 0.44, 0.92), (0.56, 0.92, 0.82, 0.72), (0.82, 0.64, 0.82, 0.36), (0.82, 0.28, 0.56, 0.08), (0.28, 0.74, 0.72, 0.26)],
    "4": [(0.68, 0.08, 0.14, 0.64), (0.14, 0.64, 0.86, 0.64), (0.68, 0.44, 0.68, 0.92)],
    "5": [(0.80, 0.08, 0.20, 0.08), (0.20, 0.16, 0.20, 0.46), (0.28, 0.46, 0.76, 0.52), (0.82, 0.58, 0.76, 0.86), (0.70, 0.92, 0.20, 0.88)],
    "6": [(0.74, 0.12, 0.34, 0.10), (0.24, 0.16, 0.18, 0.76), (0.22, 0.84, 0.56, 0.92), (0.64, 0.90, 0.82, 0.68), (0.80, 0.54, 0.26, 0.52)],
    "8": [(0.26, 0.12, 0.74, 0.12), (0.78, 0.18, 0.78, 0.44), (0.22, 0.18, 0.22, 0.44), (0.28, 0.50, 0.72, 0.50), (0.82, 0.56, 0.82, 0.84), (0.18, 0.56, 0.18, 0.84), (0.26, 0.90, 0.74, 0.90)],
}


def draw_yuni_gate_stencil(
    draw: ImageDraw.ImageDraw, code_str: str, x0: float, y0: float, cell_h: float,
    color: Tuple[int, int, int] | int, stroke_w: int = 5,
) -> None:
    """Renders 27-letter Yuni Gate Capitals stencil tokens (e.g. 'UNIV. & 04', 'NONCHRI &', 'AGGONMEKKI')."""
    cw = cell_h * 0.66
    cx = x0
    for ch in code_str:
        if ch == " ":
            cx += cw * 0.48
            continue
        if ch in (".", "·"):
            ry = y0 + (0.86 if ch == "." else 0.50) * cell_h
            r = max(2.0, stroke_w * 0.7)
            draw.ellipse([cx + 0.2 * cw - r, ry - r, cx + 0.2 * cw + r, ry + r], fill=color)
            cx += cw * 0.45
            continue
        segs = _GATE_GLYPHS.get(ch, _GATE_GLYPHS["&"])
        for x1, y1, x2, y2 in segs:
            draw.line([(cx + x1 * cw, y0 + y1 * cell_h), (cx + x2 * cw, y0 + y2 * cell_h)], fill=color, width=stroke_w)
        cx += cw * 1.16


XAN_ASP = "M44 62 Q58 60 56 72 Q53 82 43 76"
XAN_RET = "M14 22 Q4 16 8 8 L16 6"
XAN_C: Dict[str, str] = {
    "k": "M30 14 L30 60 Q30 68 22 66 M8 38 Q30 30 50 38 Q56 41 52 46",
    "q": "M12 22 L12 62 L46 62 L46 36 Q46 24 34 28 L22 40",
    "x": "M8 22 L48 64 M48 22 Q20 34 16 62",
    "d": "M12 22 L12 62 M12 22 Q50 22 50 42 Q50 62 12 62",
    "n": "M6 62 L50 62 M28 62 L28 22 L16 22",
    "p": "M10 22 L10 46 Q10 62 28 62 Q46 62 46 46 L46 22",
    "b": "M12 22 L48 22 L48 62 L12 62 L12 22 M12 22 L4 14",
    "l": "M10 22 L10 50 Q10 62 22 62 L48 62 L48 40",
    "r": "M38 16 Q14 30 28 42 Q42 54 22 66",
    "s": "M10 22 L10 46 Q10 62 28 62 Q46 62 46 46 L46 22 M46 40 L18 40",
}
XAN_VS: Dict[str, str] = {
    "ā": "M50 22 L58 22 L58 38",
    "i": "M24 18 Q28 4 42 10",
    "ī": "M14 16 Q26 0 44 8 L48 16",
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


def draw_soundgrid_frieze(
    draw: ImageDraw.ImageDraw, x0: float, y0: float, w: float, cell_h: float,
    color: Tuple[int, int, int] | int, stroke_w: int = 4,
) -> None:
    """Draws canonical Tocharian Sound-Grid syllables (`Qiblāi · Ḍikrī · Xānaḍu ☸`) across width w."""
    seq = [
        ("q", "i", None), ("b", "ā", None), ("l", "i", None),
        ("d", "i", XAN_RET), ("k", "ī", None), ("r", "u", None),
        ("x", "ā", None), ("n", "a", None), ("d", "u", XAN_RET),
    ]
    sc = cell_h / 88.0
    step = max(36.0, 62.0 * sc)
    cx = x0 + 8.0
    idx = 0
    while cx + step * 0.85 < x0 + w:
        if idx % 5 == 4:
            # 8-spoked Wheel of the Decree
            r_o = cell_h * 0.24
            wc_x, wc_y = cx + r_o + 4.0, y0 + cell_h * 0.46
            draw.ellipse([wc_x - r_o, wc_y - r_o, wc_x + r_o, wc_y + r_o], outline=color, width=max(2, stroke_w - 1))
            for k in range(8):
                a = k * math.pi / 4.0
                draw.line([(wc_x, wc_y), (wc_x + r_o * math.cos(a), wc_y + r_o * math.sin(a))], fill=color, width=max(1, stroke_w - 2))
            cx += r_o * 2.4 + 10.0
        else:
            ck, vw, mod = seq[idx % len(seq)]
            for st in _svg_strokes(XAN_C[ck], cx, y0, sc):
                draw.line(st, fill=color, width=stroke_w)
            if mod:
                for st in _svg_strokes(mod, cx, y0, sc):
                    draw.line(st, fill=color, width=max(2, stroke_w - 1))
            if vw in XAN_VS:
                for st in _svg_strokes(XAN_VS[vw], cx, y0, sc):
                    draw.line(st, fill=color, width=max(2, stroke_w - 1))
            cx += step
        idx += 1


# ==============================================================================
# 2. PBR MATERIAL LIBRARIES (GENERAL CLUSTER 1 + ZERO-IRON COMPASS HILLS)
# ==============================================================================

def _paint_yuni_stencil_plate(code_top: str, code_bot: str):
    def _fn(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
        S = alb.shape[0]
        im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
        hm = Image.new("L", (S, S), 128)
        dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
        # Saffron-gold Yuni Gate border bars + bridged 27-letter stencil capitals
        yel = (224, 178, 44)
        ink = (36, 32, 28)
        dc.rectangle([20, 28, S - 20, S - 28], outline=yel, width=14)
        dh.rectangle([20, 28, S - 20, S - 28], outline=210, width=14)
        dc.line([(36, S // 2), (S - 36, S // 2)], fill=yel, width=8)
        draw_yuni_gate_stencil(dc, code_top, 56, int(S * 0.14), S * 0.27, yel, stroke_w=max(6, S // 68))
        draw_yuni_gate_stencil(dh, code_top, 56, int(S * 0.14), S * 0.27, 225, stroke_w=max(6, S // 68))
        draw_yuni_gate_stencil(dc, code_bot, 64, int(S * 0.57), S * 0.25, ink, stroke_w=max(6, S // 72))
        draw_yuni_gate_stencil(dh, code_bot, 64, int(S * 0.57), S * 0.25, 85, stroke_w=max(6, S // 72))
        alb[:] = np.asarray(im, np.float32) / 255.0
        hd = (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.85
        h[:] += hd
        rgh[:] = np.clip(rgh - 0.10 * np.abs(hd), 0.18, 0.94)
    return _fn


def _paint_qiblai_soundgrid_drum(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 120)
    mm = Image.new("L", (S, S), int(float(met.mean()) * 255))
    dc, dh, dm = ImageDraw.Draw(im), ImageDraw.Draw(hm), ImageDraw.Draw(mm)
    # Deep monastic maroon ground bands + raised beaten-gold Tocharian Sound-Grid mantra registers!
    maroon = (108, 24, 28)
    gold = (242, 198, 72)
    saffron = (214, 126, 32)
    dc.rectangle([0, int(S * 0.08), S, int(S * 0.92)], fill=maroon)
    dm.rectangle([0, int(S * 0.08), S, int(S * 0.92)], fill=20)
    for yb in (int(S * 0.08), int(S * 0.36), int(S * 0.64), int(S * 0.90)):
        dc.rectangle([0, yb, S, yb + 14], fill=gold)
        dh.rectangle([0, yb, S, yb + 14], fill=235)
        dm.rectangle([0, yb, S, yb + 14], fill=238)
    for ry in (int(S * 0.12), int(S * 0.40), int(S * 0.68)):
        draw_soundgrid_frieze(dc, 8, ry, S - 16, S * 0.21, gold, stroke_w=max(5, S // 86))
        draw_soundgrid_frieze(dh, 8, ry, S - 16, S * 0.21, 245, stroke_w=max(5, S // 86))
        draw_soundgrid_frieze(dm, 8, ry, S - 16, S * 0.21, 240, stroke_w=max(5, S // 86))
    dc.rectangle([0, 0, S, int(S * 0.08)], fill=saffron)
    dc.rectangle([0, int(S * 0.92), S, S], fill=saffron)
    alb[:] = np.asarray(im, np.float32) / 255.0
    met[:] = np.asarray(mm, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.47) * 0.95
    rgh[:] = np.where(met > 0.5, 0.28, 0.58)


def _paint_compass_bronze_dial(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    """Zero-iron Compass Hills engraved tin-bronze & green nephrite 16-point flux rose + barred-iron taboo mark."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
    c = S * 0.5
    jade = (58, 132, 96)
    brz_hi = (238, 188, 98)
    patina = (52, 98, 84)
    for r_f, w_f in ((0.44, 14), (0.35, 8), (0.18, 10)):
        rr = S * r_f
        dc.ellipse([c - rr, c - rr, c + rr, c + rr], outline=brz_hi, width=w_f)
        dh.ellipse([c - rr, c - rr, c + rr, c + rr], outline=235, width=w_f)
    # 72 degree-ticks around outer limb (0 English letters!)
    for k in range(72):
        a = k * TAU / 72.0
        r0 = S * (0.39 if k % 6 == 0 else 0.415)
        r1 = S * 0.438
        dc.line([(c + r0 * math.cos(a), c + r0 * math.sin(a)), (c + r1 * math.cos(a), c + r1 * math.sin(a))],
                fill=brz_hi, width=5 if k % 6 == 0 else 2)
        dh.line([(c + r0 * math.cos(a), c + r0 * math.sin(a)), (c + r1 * math.cos(a), c + r1 * math.sin(a))],
                fill=220, width=5 if k % 6 == 0 else 2)
    # 8-point magnetic flux star + central nephrite jade cabochon
    for k in range(8):
        a = k * TAU / 8.0
        tip = S * (0.34 if k % 2 == 0 else 0.25)
        pts = [
            (c + tip * math.cos(a), c + tip * math.sin(a)),
            (c + S * 0.06 * math.cos(a + 0.38), c + S * 0.06 * math.sin(a + 0.38)),
            (c + S * 0.06 * math.cos(a - 0.38), c + S * 0.06 * math.sin(a - 0.38)),
        ]
        dc.polygon(pts, fill=brz_hi if k % 2 == 0 else patina)
        dh.polygon(pts, fill=230 if k % 2 == 0 else 175)
    rj = S * 0.095
    dc.ellipse([c - rj, c - rj, c + rj, c + rj], fill=jade, outline=brz_hi, width=5)
    dh.ellipse([c - rj, c - rj, c + rj, c + rj], fill=245, outline=250, width=5)
    alb[:] = np.asarray(im, np.float32) / 255.0
    # Nephrite center is dielectric (metallic = 0.0), surrounding tin-bronze is metallic = 0.90!
    yy, xx = np.ogrid[:S, :S]
    in_jade = ((xx - c) ** 2 + (yy - c) ** 2) <= (rj * 0.92) ** 2
    met[in_jade] = 0.0
    rgh[in_jade] = 0.24
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.85


def build_general_mat_specs() -> Dict[str, PBRMatSpec]:
    return {
        # Locus / Geomancers / Verge / Siphon Pits
        "oiled_steel": PBRMatSpec("oiled_steel", "metal.steel.hammered", tint=(0.30, 0.33, 0.36), keep=0.45, rough_bias=-0.04, metallic=0.89, tile_m=0.85),
        "bright_steel": PBRMatSpec("bright_steel", "metal.steel.brushed", tint=(0.76, 0.80, 0.84), keep=0.50, rough_bias=-0.12, metallic=0.93, tile_m=0.65),
        "olive_tank_plate": PBRMatSpec("olive_tank_plate", "metal.iron.pitted", tint=(0.24, 0.30, 0.23), keep=0.35, rough_bias=0.02, metallic=0.78, tile_m=1.10),
        "ochre_rig_paint": PBRMatSpec("ochre_rig_paint", "metal.iron.pitted", tint=(0.84, 0.58, 0.16), keep=0.30, rough_bias=0.04, metallic=0.35, tile_m=0.90),
        "brass_machined": PBRMatSpec("brass_machined", "metal.gold", tint=(0.86, 0.66, 0.26), keep=0.45, rough_bias=-0.08, metallic=0.91, tile_m=0.55),
        "copper_coil": PBRMatSpec("copper_coil", "metal.copper.mantra", tint=(0.84, 0.44, 0.24), keep=0.50, rough_bias=-0.06, metallic=0.91, tile_m=0.60),
        "tin_bronze": PBRMatSpec("tin_bronze", "metal.bronze.cast", tint=(0.78, 0.54, 0.28), keep=0.50, rough_bias=-0.04, metallic=0.89, tile_m=0.65),
        "ancient_white": PBRMatSpec("ancient_white", "metal.ancient.white", tint=(0.90, 0.93, 0.96), keep=0.65, rough_bias=-0.10, metallic=0.92, tile_m=0.75),
        "geomancer_strata": PBRMatSpec("geomancer_strata", "patterns/geomancers/circuit-strata-trim", tint=(0.92, 0.86, 0.72), keep=0.82, rough_bias=0.0, metallic=0.35, tile_m=0.95),
        "sandstone_ashlar": PBRMatSpec("sandstone_ashlar", "stone.sandstone.ashlar", tint=(0.82, 0.71, 0.54), keep=0.60, rough_bias=0.04, metallic=0.0, tile_m=1.20),
        "basalt_dressed": PBRMatSpec("basalt_dressed", "stone.basalt.polished", tint=(0.28, 0.30, 0.33), keep=0.55, rough_bias=0.08, metallic=0.0, tile_m=1.10),
        "tuff_refractory": PBRMatSpec("tuff_refractory", "stone.tuff.hewn", tint=(0.54, 0.46, 0.40), keep=0.58, rough_bias=0.08, metallic=0.0, tile_m=1.00),
        "timber_heavy": PBRMatSpec("timber_heavy", "wood.weathered_brown_planks", tint=(0.48, 0.32, 0.19), keep=0.52, rough_bias=0.04, metallic=0.0, tile_m=1.00),
        "hardwood_oiled": PBRMatSpec("hardwood_oiled", "wood.mahogany", tint=(0.38, 0.22, 0.13), keep=0.55, rough_bias=-0.04, metallic=0.0, tile_m=0.80),
        "hemp_hawser": PBRMatSpec("hemp_hawser", "fibre.rope.twist", tint=(0.74, 0.62, 0.42), keep=0.55, rough_bias=0.06, metallic=0.0, tile_m=0.35),
        "spinner_cord": PBRMatSpec("spinner_cord", "organic.cable.ironsilica", tint=(0.64, 0.78, 0.86), keep=0.55, rough_bias=-0.12, metallic=0.25, tile_m=0.40),
        "machine_wax": PBRMatSpec("machine_wax", "wax.machine", tint=(0.90, 0.68, 0.24), keep=0.58, rough_bias=-0.10, metallic=0.0, tile_m=0.55),
        "sulfur_crust": PBRMatSpec("sulfur_crust", "bark.brimstone", tint=(0.92, 0.82, 0.18), keep=0.55, rough_bias=0.06, metallic=0.0, tile_m=0.70),
        "bitumen_tar": PBRMatSpec("bitumen_tar", "ground.tar.seep", tint=(0.12, 0.11, 0.10), keep=0.50, rough_bias=-0.16, metallic=0.0, tile_m=0.75),
        # Yuni Sahel + Gaudi + Electric Arc
        "yuni_adobe": PBRMatSpec("yuni_adobe", "earth.adobe.pale", tint=(0.84, 0.68, 0.50), keep=0.58, rough_bias=0.06, metallic=0.0, tile_m=1.25),
        "yuni_tiebele": PBRMatSpec("yuni_tiebele", "patterns/yuni/paintcol", tint=(0.98, 0.94, 0.88), keep=0.85, rough_bias=0.02, metallic=0.0, tile_m=1.10),
        "yuni_trencadis": PBRMatSpec("yuni_trencadis", "patterns/yuni/trencadis-academic-mosaic", tint=(0.98, 0.98, 0.98), keep=0.88, rough_bias=-0.12, metallic=0.0, tile_m=0.85),
        "porcelain_insul": PBRMatSpec("porcelain_insul", "ceramic.mask.porcelain", tint=(0.95, 0.96, 0.98), keep=0.65, rough_bias=-0.18, metallic=0.0, tile_m=0.50),
        "arc_blue_glow": PBRMatSpec("arc_blue_glow", "glass.moonglass", tint=(0.32, 0.82, 1.00), keep=0.35, rough_bias=-0.22, metallic=0.0, tile_m=0.50, emissive_factor=[0.45, 1.35, 1.95]),
        "ember_furnace_glow": PBRMatSpec("ember_furnace_glow", "ceramic.terracotta", tint=(1.00, 0.48, 0.14), keep=0.25, rough_bias=-0.10, metallic=0.0, tile_m=0.50, emissive_factor=[1.85, 0.72, 0.18]),
        # Stencil Plaques (`wrap_repeat=False`, `CLAMP_TO_EDGE`, 0 English prose!)
        "stencil_univ_04": PBRMatSpec("stencil_univ_04", "earth.adobe.pale", tint=(0.24, 0.22, 0.20), keep=0.30, rough_bias=0.02, metallic=0.0, wrap_repeat=False, painter=_paint_yuni_stencil_plate("UNIV. & 04", "DEPT. · IV")),
        "stencil_verge_856": PBRMatSpec("stencil_verge_856", "metal.iron.pitted", tint=(0.20, 0.22, 0.24), keep=0.35, rough_bias=0.0, metallic=0.45, wrap_repeat=False, painter=_paint_yuni_stencil_plate("UNIV. & 856", "AGGONMEKKI")),
        "stencil_nonchri": PBRMatSpec("stencil_nonchri", "metal.ancient.white", tint=(0.82, 0.85, 0.88), keep=0.50, rough_bias=-0.08, metallic=0.65, wrap_repeat=False, painter=_paint_yuni_stencil_plate("NONCHRI &", "EMER. · 04")),
        # Qiblai (Tibetan Cubes + Gilt Crowns + Tocharian Sound-Grid)
        "qiblai_whitewash": PBRMatSpec("qiblai_whitewash", "plaster.white_stucco_02", tint=(0.95, 0.93, 0.88), keep=0.62, rough_bias=0.04, metallic=0.0, tile_m=1.20),
        "qiblai_maroon": PBRMatSpec("qiblai_maroon", "ceramic.terracotta", tint=(0.48, 0.13, 0.15), keep=0.38, rough_bias=0.08, metallic=0.0, tile_m=0.90),
        "qiblai_gilt_crown": PBRMatSpec("qiblai_gilt_crown", "metal.gold.sheet.beaten", tint=(0.95, 0.76, 0.26), keep=0.60, rough_bias=-0.10, metallic=0.94, tile_m=0.65),
        "qiblai_soundgrid": PBRMatSpec("qiblai_soundgrid", "metal.gold.sheet.beaten", tint=(0.92, 0.72, 0.24), keep=0.45, rough_bias=-0.06, metallic=0.88, wrap_repeat=False, painter=_paint_qiblai_soundgrid_drum),
        "qiblai_brocade": PBRMatSpec("qiblai_brocade", "patterns/xanadu/two-horns-brocade", tint=(0.96, 0.88, 0.72), keep=0.85, rough_bias=0.02, metallic=0.15, tile_m=0.75),
        "honey_milk_glaze": PBRMatSpec("honey_milk_glaze", "stone.alabaster", tint=(0.97, 0.92, 0.78), keep=0.55, rough_bias=-0.18, metallic=0.0, tile_m=0.45),
    }


def build_compass_zero_iron_mat_specs() -> Dict[str, PBRMatSpec]:
    """STRICT 0.00 FERROUS IRON/STEEL material table for Compass Hills stations & setpieces."""
    return {
        "ch_tin_bronze": PBRMatSpec("ch_tin_bronze", "metal.bronze.cast", tint=(0.80, 0.56, 0.28), keep=0.52, rough_bias=-0.06, metallic=0.90, tile_m=0.55),
        "ch_verdigris_bronze": PBRMatSpec("ch_verdigris_bronze", "metal.bronze.verdigris", tint=(0.38, 0.66, 0.56), keep=0.58, rough_bias=0.02, metallic=0.82, tile_m=0.60),
        "ch_copper_hammered": PBRMatSpec("ch_copper_hammered", "metal.copper.mantra", tint=(0.84, 0.45, 0.25), keep=0.52, rough_bias=-0.06, metallic=0.91, tile_m=0.55),
        "ch_compass_dial": PBRMatSpec("ch_compass_dial", "metal.bronze", tint=(0.78, 0.55, 0.27), keep=0.45, rough_bias=-0.06, metallic=0.90, wrap_repeat=False, painter=_paint_compass_bronze_dial),
        "ch_nephrite_jade": PBRMatSpec("ch_nephrite_jade", "stone.nephrite", tint=(0.26, 0.56, 0.40), keep=0.62, rough_bias=-0.14, metallic=0.0, tile_m=0.55),
        "ch_celadon_porcelain": PBRMatSpec("ch_celadon_porcelain", "ceramic.celadon.crackle", tint=(0.82, 0.90, 0.84), keep=0.68, rough_bias=-0.16, metallic=0.0, tile_m=0.50),
        "ch_white_porcelain": PBRMatSpec("ch_white_porcelain", "ceramic.mask.porcelain", tint=(0.95, 0.95, 0.92), keep=0.65, rough_bias=-0.16, metallic=0.0, tile_m=0.50),
        "ch_cork_oak": PBRMatSpec("ch_cork_oak", "bark.cork", tint=(0.68, 0.50, 0.33), keep=0.65, rough_bias=0.08, metallic=0.0, tile_m=0.55),
        "ch_fluxgrass": PBRMatSpec("ch_fluxgrass", "straw.plaited", tint=(0.82, 0.72, 0.42), keep=0.60, rough_bias=0.04, metallic=0.0, tile_m=0.45),
        "ch_tor_granite": PBRMatSpec("ch_tor_granite", "stone.travertine", tint=(0.74, 0.71, 0.65), keep=0.62, rough_bias=0.06, metallic=0.0, tile_m=1.15),
        # Natural mineral magnetite/lodestone core (`metallic = 0.0` dielectric mineral stone; zero smelted iron/steel!)
        "ch_lodestone_mineral": PBRMatSpec("ch_lodestone_mineral", "rock.magnetite", tint=(0.22, 0.23, 0.26), keep=0.55, rough_bias=-0.04, metallic=0.0, tile_m=0.45),
    }


# ==============================================================================
# 3. QUATERNION & ANIMATED MULTI-NODE GLB COMPILER (`StationRigExporter`)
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


class AnimatedRigScene:
    """Multi-node glTF 2.0 scene compiler with exact `[W, D, H]` envelope scaling, `min_y = 0.00000 m`,
    3-map PBR baking from `core/materials/`, `*-convcolonly` collider, and baked `AnimationPlayer` clips."""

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
        extras: Optional[Dict[str, Any]] = None,
    ) -> int:
        assert name not in self._name_to_idx, f"Duplicate node name {name!r} in {self.root_name}"
        ni = len(self.nodes)
        nd: Dict[str, Any] = {
            "name": name,
            "translation": [float(c) for c in translation],
            "rotation": [0.0, 0.0, 0.0, 1.0] if rotation_quat is None else [float(c) for c in rotation_quat],
        }
        if extras:
            nd["extras"] = extras
        self.nodes.append(nd)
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
        assert name.lower().endswith("-convcolonly"), f"Collider node {name!r} must end with -convcolonly"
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
        """Uniformly/anisotropically fits rest-pose visual geometry + pivot translations to exact (W, D, H) with min_y = 0.00000!"""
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

        # Scale all visual builders in local space, and scale node translations + shift direct children of root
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
            if ni in root_children:
                t = (t + shift0) * scale
            else:
                t = t * scale
            nd["translation"] = [float(t[0]), float(t[1]), float(t[2])]

        # Exact min_y == 0.00000 pass
        re_compiled = {ni: b.compile_primitives() for ni, b in self._visual_builders.items()}
        p2 = self._world_visual_points(re_compiled)
        dy_fix = -float(p2[:, 1].min())
        if abs(dy_fix) > 1e-6:
            for ch in self.nodes[0].get("children", []):
                nm = str(self.nodes[ch]["name"])
                if not nm.startswith("Anchor_") and ch not in self._collider_specs:
                    self.nodes[ch]["translation"][1] += dy_fix

    def export_glb(
        self, out_path: Path, target_wdh: Tuple[float, float, float],
        expected_clips: Optional[List[str]] = None,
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
        out_nodes = [json.loads(json.dumps(nd)) for nd in self.nodes]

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
            "asset": {"version": "2.0", "generator": "Krator build_cluster1_stations_and_trailside.py"},
            "scene": 0,
            # the scene named apart from its root: Godot's reader names its wrapper after the scene, and a wrapper named as
            # the root renames one of the two "<name>2" (ASSET-PACK-NOTES.md; tools/glb_readback.py)
            "scenes": [{"name": self.root_name + "_scene", "nodes": [0]}],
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

        jb = json.dumps(gltf, separators=(",", ":"), allow_nan=False).encode("utf-8")
        jb += b" " * ((4 - (len(jb) % 4)) % 4)
        bb = b"".join(bin_chunks)
        assert len(bb) == byte_offset
        total_len = 12 + 8 + len(jb) + 8 + len(bb)
        out_path.parent.mkdir(parents=True, exist_ok=True)
        with open(out_path, "wb") as f:
            f.write(struct.pack("<III", 0x46546C67, 2, total_len))
            f.write(struct.pack("<II", len(jb), 0x4E4F534A))
            f.write(jb)
            f.write(struct.pack("<II", len(bb), 0x004E4942))
            f.write(bb)

        gjson = assert_glb_100pct_pbr(out_path)
        all_names = [n.get("name", "") for n in gjson["nodes"]]
        assert len(all_names) == len(set(all_names)), f"{out_path.name}: duplicate node names {all_names}"
        span = bmax - bmin
        return {
            "path": out_path.relative_to(REPO_ROOT).as_posix(),
            "tris": vis_tris,
            "wdh": (round(float(span[0]), 3), round(float(span[2]), 3), round(float(span[1]), 3)),
            "min_y": round(float(bmin[1]), 6),
            "kb": round(total_len / 1024.0, 1),
            "mats": [m["name"] for m in gjson["materials"]],
        }


# ==============================================================================
# 4. BUILD ALL 8 ANIMATED MULTI-NODE HERO STATIONS
# ==============================================================================

def _add_tri_clips(
    rig: AnimatedRigScene,
    idle_fn: Callable[[float], PoseDict],
    work_fn: Callable[[float], PoseDict],
    burst_fn: Callable[[float], PoseDict],
    durs: Tuple[float, float, float] = (4.0, 2.6, 2.0),
) -> None:
    rig.add_clip("idle_loop", durs[0], 25, True, idle_fn)
    rig.add_clip("work_cycle", durs[1], 29, True, work_fn)
    rig.add_clip("interact_burst", durs[2], 25, False, burst_fn)


def build_8_hero_stations(gen_mats: Dict[str, PBRMatSpec], ch_mats: Dict[str, PBRMatSpec]) -> List[Dict[str, Any]]:
    results: List[Dict[str, Any]] = []
    req_clips = ["idle_loop", "work_cycle", "interact_burst"]

    # --------------------------------------------------------------------------
    # 1. locus_pumpjack_walking_beam_rig (4.8 x 1.8 x 3.9 m)
    # --------------------------------------------------------------------------
    rig = AnimatedRigScene("locus_pumpjack_walking_beam_rig", gen_mats)
    base = rig.new_mesh("PumpjackBase")
    # Heavy sandstone-and-steel oilfield skid (4.80 m X, 1.80 m Z)
    base.add_box("sandstone_ashlar", (4.80, 0.24, 1.80), center=(0.0, 0.12, 0.0))
    for sz in (-0.68, 0.68):
        base.add_box("oiled_steel", (4.56, 0.16, 0.14), center=(0.0, 0.32, sz))
    for sx in (-2.05, -0.55, 0.55, 2.05):
        base.add_box("oiled_steel", (0.14, 0.14, 1.48), center=(sx, 0.31, 0.0))
    # Samson-post 4-legged steel A-frame rising to saddle bearing at y = 2.85 m
    for sx in (-0.52, 0.52):
        for sz in (-0.56, 0.56):
            base.add_tube_between("oiled_steel", (sx, 0.38, sz), (0.0, 2.82, sz * 0.28), 0.068, 0.055, n_seg=8)
    base.add_tube_between("oiled_steel", (-0.34, 1.55, -0.40), (0.34, 1.55, -0.40), 0.042, n_seg=8)
    base.add_tube_between("oiled_steel", (-0.34, 1.55, +0.40), (0.34, 1.55, +0.40), 0.042, n_seg=8)
    base.add_cylinder("brass_machined", 0.11, 0.11, 0.44, n_seg=12, axis="z", center=(0.0, 2.85, 0.0))
    # Wellhead Christmas-tree stuffing box on -X (-1.82, y, 0.0) + flowline pipe
    base.add_cylinder("olive_tank_plate", 0.19, 0.17, 0.72, n_seg=14, center=(-1.82, 0.60, 0.0))
    base.add_annulus("brass_machined", 0.10, 0.24, 0.92, 0.99, n_seg=14, offset=(-1.82, 0.0, 0.0))
    base.add_cylinder("brass_machined", 0.085, 0.075, 0.28, n_seg=12, center=(-1.82, 1.12, 0.0))
    base.add_tube_between("olive_tank_plate", (-1.82, 0.68, 0.0), (-1.82, 0.68, -0.78), 0.065, n_seg=10)
    base.add_cylinder("ochre_rig_paint", 0.12, 0.12, 0.04, n_seg=12, axis="z", center=(-1.82, 0.68, -0.82))
    # Gearbox & prime-mover housing on +X (+1.48, y, 0.0) + Yuni Gate Capitals plate
    base.add_box("olive_tank_plate", (0.98, 0.92, 0.76), center=(1.48, 0.84, 0.0))
    base.add_cylinder("oiled_steel", 0.28, 0.28, 0.62, n_seg=14, axis="x", center=(2.12, 0.68, 0.0))
    base.add_quad_panel("stencil_univ_04", 0.62, 0.36, center=(1.48, 0.88, 0.386))
    rig.add_visual("PumpjackFrame", base)

    # Articulated Horsehead Walking-Beam at (0.0, 2.85, 0.0)
    beam = rig.new_mesh("WalkingBeam")
    beam.add_box("oiled_steel", (3.42, 0.22, 0.18), center=(-0.12, 0.14, 0.0))
    beam.add_box("oiled_steel", (3.46, 0.05, 0.30), center=(-0.12, 0.26, 0.0))
    beam.add_box("oiled_steel", (3.46, 0.05, 0.30), center=(-0.12, 0.02, 0.0))
    # Sculpted curved yellow-ochre Horsehead arc at -X end (-1.82 m from pivot!) reaching y_top = 3.90 m
    hh_pts = [(-1.62 - 0.24 * math.cos(a), 0.15 + 0.88 * math.sin(a), 0.0) for a in np.linspace(-0.85, 0.95, 9)]
    for sz_h in (-0.13, 0.13):
        beam.add_polyline_tube("ochre_rig_paint", [(x, y, sz_h) for x, y, _ in hh_pts], radius=0.055, n_seg=8)
    beam.add_box("ochre_rig_paint", (0.28, 1.38, 0.32), center=(-1.74, 0.18, 0.0), rot=rot_z(0.14))
    # Tail equalizer crossbar at +X (+1.48 m)
    beam.add_cylinder("brass_machined", 0.065, 0.065, 0.98, n_seg=10, axis="z", center=(1.48, 0.04, 0.0))
    rig.add_visual("Node_WalkingBeam", beam, translation=(0.0, 2.85, 0.0))

    # Articulated Twin Counterweighted Pitman Cranks at (+1.48, 1.15, 0.0)
    crank = rig.new_mesh("PitmanCranks")
    crank.add_cylinder("bright_steel", 0.075, 0.075, 1.06, n_seg=12, axis="z", center=(0.0, 0.0, 0.0))
    for sz_c in (-0.48, 0.48):
        # Rotary counterweight lobe + Pitman arm link upward
        crank.add_box("ochre_rig_paint", (0.76, 0.34, 0.11), center=(-0.22, -0.16, sz_c), rot=rot_z(0.35))
        crank.add_cylinder("oiled_steel", 0.22, 0.22, 0.12, n_seg=12, axis="z", center=(-0.44, -0.26, sz_c))
        crank.add_tube_between("oiled_steel", (0.26, 0.14, sz_c), (0.04, 1.56, sz_c), 0.038, n_seg=8)
    rig.add_visual("Node_PitmanCranks", crank, translation=(1.48, 1.15, 0.0))

    # Articulated Polished Rod & Wireline Bridle at (-1.82, 1.80, 0.0)
    prod = rig.new_mesh("PolishedRod")
    prod.add_cylinder("bright_steel", 0.032, 0.032, 1.48, n_seg=10, center=(0.0, -0.10, 0.0))
    prod.add_box("ochre_rig_paint", (0.14, 0.10, 0.28), center=(0.0, 0.62, 0.0))
    for sz_w in (-0.09, 0.09):
        prod.add_tube_between("spinner_cord", (0.0, 0.65, sz_w), (0.0, 1.42, sz_w), 0.014, n_seg=6)
    rig.add_visual("Node_PolishedRod", prod, translation=(-1.82, 1.80, 0.0))

    rig.add_collider_box("PumpjackCol-convcolonly", (4.50, 2.95, 1.65), y0=0.0)
    rig.add_empty("Anchor_Operator_0", translation=(1.48, 0.0, 1.25))
    rig.add_empty("Anchor_Player", translation=(0.0, 0.0, 1.45))

    def _pj_pose(amp_ang: float, turns: int):
        def _fn(u: float) -> PoseDict:
            ph = TAU * turns * u
            tilt = amp_ang * math.sin(ph)
            # +tilt around Z lifts +X and drops -X; polished rod at x=-1.82 moves by -1.82*sin(tilt)
            dy_rod = -1.78 * math.sin(tilt)
            return {
                "Node_WalkingBeam": (None, _quat_axis_angle((0.0, 0.0, 1.0), tilt)),
                "Node_PitmanCranks": (None, _quat_axis_angle((0.0, 0.0, 1.0), ph)),
                "Node_PolishedRod": ((0.0, dy_rod, 0.0), None),
            }
        return _fn

    _add_tri_clips(rig, _pj_pose(0.11, 1), _pj_pose(0.20, 1), _pj_pose(0.24, 2), durs=(4.4, 2.8, 2.2))
    results.append(rig.export_glb(OUT_LOCUS / "locus_pumpjack_walking_beam_rig.glb", (4.80, 1.80, 3.90), req_clips))

    # --------------------------------------------------------------------------
    # 2. locus_starfish_rotary_kelly_rig (5.4 x 4.8 x 8.6 m)
    # --------------------------------------------------------------------------
    rig = AnimatedRigScene("locus_starfish_rotary_kelly_rig", gen_mats)
    base = rig.new_mesh("StarfishRigBase")
    # Substructure & raised timber/steel drill floor (5.40 x 4.80 m, floor deck at y = 1.15 m)
    for sx in (-2.45, 0.0, 2.45):
        base.add_box("sandstone_ashlar", (0.44, 0.28, 4.55), center=(sx, 0.14, 0.0))
    for sx in (-1.95, 1.95):
        for sz in (-1.85, 1.85):
            base.add_box("oiled_steel", (0.24, 0.92, 0.24), center=(sx, 0.72, sz))
    base.add_box("timber_heavy", (4.50, 0.16, 4.10), center=(0.0, 1.18, 0.0))
    # Cellar Blowout Preventer (BOP) stack below rotary floor (0, 0.20..1.10, 0)
    base.add_cylinder("olive_tank_plate", 0.34, 0.32, 0.88, n_seg=16, center=(0.0, 0.64, 0.0))
    base.add_box("ochre_rig_paint", (1.28, 0.26, 0.36), center=(0.0, 0.68, 0.0))
    base.add_tube_between("oiled_steel", (0.64, 0.68, 0.0), (1.58, 0.98, 1.48), 0.036, n_seg=8)
    # Towering 8.60 m 4-leg bolted lattice derrick mast + X-bracing + crown block sheaves
    corners_b = [(-1.68, 1.24, -1.58), (1.68, 1.24, -1.58), (1.68, 1.24, 1.58), (-1.68, 1.24, 1.58)]
    corners_t = [(-0.56, 8.15, -0.52), (0.56, 8.15, -0.52), (0.56, 8.15, 0.52), (-0.56, 8.15, 0.52)]
    for i in range(4):
        base.add_tube_between("oiled_steel", corners_b[i], corners_t[i], 0.072, 0.052, n_seg=8)
    for lvl in (0.22, 0.45, 0.68, 0.90):
        prev_l = max(0.0, lvl - 0.22)
        for i in range(4):
            j = (i + 1) % 4
            pa = tuple(np.array(corners_b[i]) * (1 - lvl) + np.array(corners_t[i]) * lvl)
            pb = tuple(np.array(corners_b[j]) * (1 - lvl) + np.array(corners_t[j]) * lvl)
            pa0 = tuple(np.array(corners_b[i]) * (1 - prev_l) + np.array(corners_t[i]) * prev_l)
            base.add_tube_between("oiled_steel", pa, pb, 0.036, n_seg=6)
            base.add_tube_between("ochre_rig_paint", pa0, pb, 0.026, n_seg=6)
    # Crown block deck & 3 sheaves reaching y = 8.60 m
    base.add_box("ochre_rig_paint", (1.36, 0.22, 1.28), center=(0.0, 8.24, 0.0))
    for sx_s in (-0.28, 0.0, 0.28):
        base.add_cylinder("brass_machined", 0.26, 0.26, 0.08, n_seg=14, axis="x", center=(sx_s, 8.34, 0.0))
    # Duplex Mud-Pump skid & standpipe hose on -X (-2.05, y, -0.55) + stacked drill-pipe rack on +X
    base.add_box("olive_tank_plate", (1.10, 0.68, 1.65), center=(-2.05, 0.62, -0.45))
    base.add_sphere("ochre_rig_paint", 0.24, center=(-2.05, 1.22, -0.95), scale_xyz=(1.0, 1.35, 1.0))
    base.add_polyline_tube("copper_coil", [(-2.05, 1.48, -0.95), (-1.45, 3.80, -1.10), (-0.55, 5.85, -0.45), (0.0, 5.55, 0.0)], 0.048, n_seg=8)
    for px_i in range(4):
        base.add_tube_between("bright_steel", (1.85 + 0.14 * px_i, 0.34, -1.65), (1.42 + 0.10 * px_i, 4.85, -1.35), 0.048, n_seg=8)
    base.add_quad_panel("geomancer_strata", 1.25, 0.42, center=(0.0, 1.16, 2.06))
    rig.add_visual("StarfishDerrickBase", base)

    # Articulated Starfish Carbide Rotary Kelly Table at (0.0, 1.28, 0.0)
    kelly = rig.new_mesh("KellyTable")
    kelly.add_cylinder("ochre_rig_paint", 0.64, 0.60, 0.18, n_seg=18, center=(0.0, 0.09, 0.0))
    kelly.add_annulus("brass_machined", 0.22, 0.56, 0.17, 0.22, n_seg=18)
    # Square kelly drive stem + 5-ray Ancient `Starfish` white-alloy carbide cutter collar
    kelly.add_box("bright_steel", (0.15, 4.10, 0.15), center=(0.0, 2.10, 0.0))
    for k_ray in range(5):
        ang = k_ray * TAU / 5.0
        kelly.add_box("ancient_white", (0.12, 0.22, 0.46), center=(0.24 * math.sin(ang), 0.34, 0.24 * math.cos(ang)), rot=rot_y(ang))
    rig.add_visual("Node_KellyTable", kelly, translation=(0.0, 1.28, 0.0))

    # Articulated Mud-Pump Crosshead Rod at (-2.05, 0.98, 0.05)
    mpump = rig.new_mesh("MudPumpRod")
    for sx_p in (-0.22, 0.22):
        mpump.add_cylinder("bright_steel", 0.055, 0.055, 0.72, n_seg=10, axis="z", center=(sx_p, 0.0, 0.0))
        mpump.add_cylinder("brass_machined", 0.11, 0.11, 0.16, n_seg=10, axis="z", center=(sx_p, 0.0, 0.22))
    rig.add_visual("Node_MudPumpRod", mpump, translation=(-2.05, 0.98, 0.05))

    # Articulated BOP Handwheel at (1.58, 0.98, 1.52)
    bop = rig.new_mesh("BOPWheel")
    bop.add_torus("ochre_rig_paint", 0.30, 0.028, n_maj=16, n_min=6, axis="z")
    for k_sp in range(6):
        a = k_sp * TAU / 6.0
        bop.add_tube_between("brass_machined", (0.0, 0.0, 0.0), (0.29 * math.cos(a), 0.29 * math.sin(a), 0.0), 0.018, n_seg=6)
    rig.add_visual("Node_BOPWheel", bop, translation=(1.58, 0.98, 1.52))

    # Articulated Traveling Swivel Block at (0.0, 5.55, 0.0)
    swiv = rig.new_mesh("TravelingSwivel")
    swiv.add_box("ochre_rig_paint", (0.48, 0.68, 0.38), center=(0.0, 0.34, 0.0))
    swiv.add_cylinder("brass_machined", 0.16, 0.12, 0.38, n_seg=12, center=(0.0, -0.16, 0.0))
    rig.add_visual("Node_TravelingSwivel", swiv, translation=(0.0, 5.55, 0.0))

    rig.add_collider_box("StarfishKellyCol-convcolonly", (4.80, 4.20, 4.30), y0=0.0)
    rig.add_empty("Anchor_Operator_0", translation=(1.58, 0.0, 2.25))
    rig.add_empty("Anchor_Player", translation=(0.0, 0.0, 2.60))

    def _sf_pose(turns: int, stroke: float, bop_ang: float):
        def _fn(u: float) -> PoseDict:
            ph = TAU * turns * u
            feed = -stroke * (0.5 - 0.5 * math.cos(TAU * u))
            return {
                "Node_KellyTable": ((0.0, 0.35 * feed, 0.0), _quat_axis_angle((0.0, 1.0, 0.0), ph)),
                "Node_MudPumpRod": ((0.0, 0.0, stroke * math.sin(ph)), None),
                "Node_BOPWheel": (None, _quat_axis_angle((0.0, 0.0, 1.0), bop_ang * math.sin(TAU * u))),
                "Node_TravelingSwivel": ((0.0, feed, 0.0), None),
            }
        return _fn

    _add_tri_clips(rig, _sf_pose(1, 0.06, 0.15), _sf_pose(2, 0.18, 0.85), _sf_pose(3, 0.24, 2.20), durs=(4.5, 2.8, 2.2))
    results.append(rig.export_glb(OUT_LOCUS / "locus_starfish_rotary_kelly_rig.glb", (5.40, 4.80, 8.60), req_clips))

    # --------------------------------------------------------------------------
    # 3. locus_fractional_cracking_retort_rig (3.8 x 2.2 x 3.6 m)
    # --------------------------------------------------------------------------
    rig = AnimatedRigScene("locus_fractional_cracking_retort_rig", gen_mats)
    base = rig.new_mesh("RetortBase")
    # Refractory brick/tuff furnace + 3.80 x 2.20 m stone pad
    base.add_box("sandstone_ashlar", (3.80, 0.22, 2.20), center=(0.0, 0.11, 0.0))
    base.add_box("tuff_refractory", (1.36, 1.05, 1.42), center=(-0.92, 0.74, 0.0))
    base.add_box("ember_furnace_glow", (0.48, 0.36, 0.08), center=(-0.92, 0.56, 0.70))
    # Riveted copper-and-steel 4-cut bubble-cap fractional column rising to y = 3.60 m
    base.add_cylinder("olive_tank_plate", 0.44, 0.42, 2.38, n_seg=18, center=(-0.92, 2.18, 0.0))
    base.add_sphere("copper_coil", 0.42, center=(-0.92, 3.22, 0.0), scale_xyz=(1.0, 0.65, 1.0))
    # 4 flanged bubble-cap trays + sight glasses + 4 copper side-draw coils into 4 receiver drums on +X!
    for cut_i, cy_t in enumerate((1.38, 1.86, 2.34, 2.82)):
        base.add_annulus("brass_machined", 0.38, 0.50, cy_t - 0.035, cy_t + 0.035, n_seg=18, offset=(-0.92, 0.0, 0.0))
        base.add_cylinder("arc_blue_glow", 0.055, 0.055, 0.12, n_seg=10, axis="z", center=(-0.92, cy_t, 0.44))
        rx_d = 0.28 + cut_i * 0.42
        rz_d = -0.36 if cut_i % 2 == 0 else 0.36
        base.add_polyline_tube("copper_coil", [(-0.48, cy_t, 0.0), (0.05, cy_t - 0.18, rz_d), (rx_d, 1.02, rz_d)], 0.032, n_seg=8)
        drum_mat = "olive_tank_plate" if cut_i < 2 else ("copper_coil" if cut_i == 2 else "bitumen_tar")
        base.add_cylinder(drum_mat, 0.21, 0.21, 0.78, n_seg=14, center=(rx_d, 0.61, rz_d))
        base.add_torus("brass_machined", 0.215, 0.015, n_maj=14, n_min=5, offset=(rx_d, 0.82, rz_d))
    base.add_quad_panel("stencil_univ_04", 0.58, 0.34, center=(0.85, 0.72, 0.86))
    rig.add_visual("CrackingColumnBase", base)

    # Articulated Clapper Gauge atop column (-0.92, 3.38, 0.12)
    clap = rig.new_mesh("ClapperGauge")
    clap.add_cylinder("brass_machined", 0.065, 0.055, 0.18, n_seg=10, center=(0.0, 0.09, 0.0))
    clap.add_box("brass_machined", (0.56, 0.038, 0.042), center=(0.20, 0.19, 0.0))
    clap.add_cylinder("ochre_rig_paint", 0.075, 0.075, 0.12, n_seg=10, center=(0.44, 0.17, 0.0))
    rig.add_visual("Node_ClapperGauge", clap, translation=(-0.92, 3.38, 0.12))

    # Articulated Reflux Valve Handwheel at (-0.28, 1.42, 0.68)
    rwheel = rig.new_mesh("RefluxValveWheel")
    rwheel.add_torus("copper_coil", 0.22, 0.024, n_maj=14, n_min=5, axis="z")
    for k in range(5):
        a = k * TAU / 5.0
        rwheel.add_tube_between("brass_machined", (0.0, 0.0, 0.0), (0.21 * math.cos(a), 0.21 * math.sin(a), 0.0), 0.016, n_seg=6)
    rig.add_visual("Node_RefluxValveWheel", rwheel, translation=(-0.28, 1.42, 0.68))

    # Articulated Firebox Draft Damper at (-1.16, 0.56, 0.74)
    damp = rig.new_mesh("FireboxDamper")
    damp.add_box("oiled_steel", (0.50, 0.38, 0.045), center=(0.24, 0.0, 0.02))
    damp.add_cylinder("brass_machined", 0.025, 0.025, 0.14, n_seg=8, axis="z", center=(0.42, 0.0, 0.06))
    rig.add_visual("Node_FireboxDamper", damp, translation=(-1.16, 0.56, 0.74))

    rig.add_collider_box("CrackingRetortCol-convcolonly", (3.60, 3.10, 2.00), y0=0.0)
    rig.add_empty("Socket_EmberGlow", translation=(-0.92, 0.58, 0.82))
    rig.add_empty("Anchor_Operator_0", translation=(-0.28, 0.0, 1.45))
    rig.add_empty("Anchor_Player", translation=(0.35, 0.0, 1.50))

    def _ret_pose(clap_amp: float, wheel_ang: float, damp_ang: float):
        def _fn(u: float) -> PoseDict:
            chatter = clap_amp * abs(math.sin(TAU * 3.0 * u))
            return {
                "Node_ClapperGauge": (None, _quat_axis_angle((0.0, 0.0, 1.0), chatter)),
                "Node_RefluxValveWheel": (None, _quat_axis_angle((0.0, 0.0, 1.0), wheel_ang * math.sin(TAU * u))),
                "Node_FireboxDamper": (None, _quat_axis_angle((0.0, 1.0, 0.0), -damp_ang * (0.5 - 0.5 * math.cos(TAU * u)))),
            }
        return _fn

    _add_tri_clips(rig, _ret_pose(0.08, 0.20, 0.08), _ret_pose(0.24, 1.25, 0.38), _ret_pose(0.36, 2.60, 0.65), durs=(3.8, 2.6, 2.0))
    results.append(rig.export_glb(OUT_LOCUS / "locus_fractional_cracking_retort_rig.glb", (3.80, 2.20, 3.60), req_clips))

    # --------------------------------------------------------------------------
    # 4. verge_naphtha_cableway_hoist_rig (6.2 x 4.6 x 4.8 m)
    # --------------------------------------------------------------------------
    rig = AnimatedRigScene("verge_naphtha_cableway_hoist_rig", gen_mats)
    base = rig.new_mesh("VergeHoistBase")
    # Cliff-edge masonry & Yuni Tiebele buttress platform (6.20 x 4.60 m)
    base.add_box("sandstone_ashlar", (6.20, 0.34, 4.60), center=(0.0, 0.17, 0.0))
    for sx in (-2.45, 2.45):
        base.add_box("yuni_tiebele", (0.72, 2.35, 1.45), center=(sx, 1.51, -0.85))
    # Heavy cantilevered timber-and-steel cableway headframe reaching y = 4.80 m over +Z cliff edge
    for sx in (-1.65, 1.65):
        base.add_tube_between("timber_heavy", (sx, 0.34, -1.85), (sx * 0.72, 4.55, 1.65), 0.125, 0.105, n_seg=8)
        base.add_tube_between("timber_heavy", (sx, 0.34, 1.55), (sx * 0.72, 4.55, 1.65), 0.115, 0.100, n_seg=8)
        base.add_tube_between("oiled_steel", (sx * 0.85, 2.45, -0.15), (sx * 0.80, 2.45, 1.58), 0.055, n_seg=8)
    base.add_box("ochre_rig_paint", (3.10, 0.28, 0.56), center=(0.0, 4.62, 1.65))
    base.add_cylinder("brass_machined", 0.38, 0.38, 0.14, n_seg=16, axis="x", center=(0.0, 4.42, 1.68))
    # Winding machinery pillow blocks + band-brake quadrant + `UNIV. & 856` stencil plaque
    for sx in (-1.35, 1.35):
        base.add_box("oiled_steel", (0.34, 1.45, 1.15), center=(sx, 1.06, -0.75))
    base.add_quad_panel("stencil_verge_856", 0.96, 0.52, center=(-2.45, 1.65, -0.11))
    rig.add_visual("VergeHeadframeBase", base)

    # Articulated Massive Naphtha Engine Flywheel at (-1.75, 1.68, -0.75)
    fly = rig.new_mesh("NaphthaFlywheel")
    fly.add_torus("oiled_steel", 1.18, 0.095, n_maj=22, n_min=8, axis="x")
    fly.add_cylinder("brass_machined", 0.22, 0.22, 0.32, n_seg=14, axis="x")
    for k in range(6):
        a = k * TAU / 6.0
        fly.add_tube_between("ochre_rig_paint", (0.0, 0.0, 0.0), (0.0, 1.12 * math.cos(a), 1.12 * math.sin(a)), 0.055, n_seg=8)
    rig.add_visual("Node_Flywheel", fly, translation=(-1.75, 1.68, -0.75))

    # Articulated Bull-Gear & Cable Winding Drum at (0.0, 1.68, -0.75)
    drum = rig.new_mesh("BullGearDrum")
    drum.add_cylinder("spinner_cord", 0.62, 0.62, 1.85, n_seg=18, axis="x")
    for sx_f in (-0.96, 0.96):
        drum.add_cylinder("ochre_rig_paint", 0.92, 0.92, 0.10, n_seg=20, axis="x", center=(sx_f, 0.0, 0.0))
    for kt in range(16):
        a = kt * TAU / 16.0
        drum.add_box("brass_machined", (0.12, 0.11, 0.14), center=(0.96, 0.96 * math.cos(a), 0.96 * math.sin(a)), rot=rot_x(a))
    rig.add_visual("Node_BullGearDrum", drum, translation=(0.0, 1.68, -0.75))

    # Articulated Suspended Naphtha Barrel Sling at (0.0, 2.25, 1.68)
    sling = rig.new_mesh("NaphthaBarrelSling")
    sling.add_tube_between("spinner_cord", (0.0, 0.55, 0.0), (0.0, 2.05, 0.0), 0.022, n_seg=8)
    for sx_b in (-0.32, 0.32):
        sling.add_cylinder("olive_tank_plate", 0.25, 0.25, 0.74, n_seg=14, center=(sx_b, 0.0, 0.0))
        sling.add_torus("brass_machined", 0.255, 0.016, n_maj=14, n_min=5, offset=(sx_b, 0.18, 0.0))
    sling.add_box("ochre_rig_paint", (1.28, 0.08, 0.62), center=(0.0, -0.40, 0.0))
    rig.add_visual("Node_NaphthaBarrelSling", sling, translation=(0.0, 2.25, 1.68))

    rig.add_collider_box("VergeHoistCol-convcolonly", (5.80, 3.60, 4.20), y0=0.0)
    rig.add_empty("Anchor_Operator_0", translation=(1.65, 0.0, 1.35))
    rig.add_empty("Anchor_Player", translation=(-1.45, 0.0, 1.55))

    def _vh_pose(fw_turns: int, bg_turns: int, lift: float):
        def _fn(u: float) -> PoseDict:
            return {
                "Node_Flywheel": (None, _quat_axis_angle((1.0, 0.0, 0.0), TAU * fw_turns * u)),
                "Node_BullGearDrum": (None, _quat_axis_angle((1.0, 0.0, 0.0), TAU * bg_turns * u)),
                "Node_NaphthaBarrelSling": ((0.0, lift * math.sin(TAU * u), 0.0), _quat_axis_angle((0.0, 0.0, 1.0), 0.04 * math.sin(TAU * u))),
            }
        return _fn

    _add_tri_clips(rig, _vh_pose(1, 1, 0.08), _vh_pose(2, 1, 0.34), _vh_pose(3, 2, 0.52), durs=(4.6, 2.8, 2.2))
    results.append(rig.export_glb(OUT_YUNI / "verge_naphtha_cableway_hoist_rig.glb", (6.20, 4.60, 4.80), req_clips))

    # --------------------------------------------------------------------------
    # 5. yuni_grand_vault_geothermal_governor (3.2 x 2.6 x 3.4 m)
    # --------------------------------------------------------------------------
    rig = AnimatedRigScene("yuni_grand_vault_geothermal_governor", gen_mats)
    base = rig.new_mesh("VaultGovernorBase")
    # Trencadis-mosaic & dressed basalt octagonal plinth (3.20 x 2.60 m)
    base.add_box("basalt_dressed", (3.20, 0.26, 2.60), center=(0.0, 0.13, 0.0))
    base.add_box("yuni_trencadis", (2.36, 0.42, 1.88), center=(0.0, 0.47, 0.0))
    # Gleaming white Ancient-metal steam-chest & governor arch rising to y = 3.40 m
    base.add_cylinder("ancient_white", 0.58, 0.52, 0.88, n_seg=20, center=(0.0, 1.12, 0.0))
    for sx_a in (-0.68, 0.68):
        base.add_tube_between("ancient_white", (sx_a, 0.68, 0.0), (sx_a * 0.48, 3.12, 0.0), 0.068, 0.052, n_seg=10)
    base.add_sphere("ancient_white", 0.38, center=(0.0, 3.16, 0.0), scale_xyz=(1.35, 0.62, 0.95))
    # 4 Ribbed porcelain high-voltage standoffs + glowing blue arc-busbars!
    for sx_p in (-1.18, 1.18):
        for sz_p in (-0.72, 0.72):
            for rib in range(5):
                base.add_cylinder("porcelain_insul", 0.13, 0.095, 0.11, n_seg=12, center=(sx_p, 0.76 + rib * 0.14, sz_p))
            base.add_sphere("arc_blue_glow", 0.11, center=(sx_p, 1.54, sz_p))
        base.add_tube_between("copper_coil", (sx_p, 1.54, -0.72), (sx_p, 1.54, 0.72), 0.036, n_seg=8)
        base.add_tube_between("arc_blue_glow", (sx_p, 1.62, -0.58), (sx_p * 0.36, 2.65, 0.0), 0.026, n_seg=8)
    base.add_quad_panel("stencil_nonchri", 0.72, 0.40, center=(0.0, 1.08, 0.62))
    rig.add_visual("VaultGovernorPedestal", base)

    # Articulated White Ancient-Metal Centrifugal Flyball Spindle at (0.0, 2.25, 0.0)
    gov = rig.new_mesh("FlyballSpindle")
    gov.add_cylinder("ancient_white", 0.058, 0.058, 1.56, n_seg=12, center=(0.0, 0.0, 0.0))
    for sx_fb in (-1.0, 1.0):
        gov.add_tube_between("ancient_white", (0.0, 0.68, 0.0), (sx_fb * 0.48, 0.08, 0.0), 0.028, n_seg=8)
        gov.add_tube_between("brass_machined", (sx_fb * 0.48, 0.08, 0.0), (0.0, -0.38, 0.0), 0.022, n_seg=8)
        gov.add_sphere("ancient_white", 0.155, center=(sx_fb * 0.50, 0.06, 0.0))
    rig.add_visual("Node_FlyballSpindle", gov, translation=(0.0, 2.25, 0.0))

    # Articulated Sliding Throttle Collar & Linkage at (0.0, 1.82, 0.0)
    slv = rig.new_mesh("ThrottleSleeve")
    slv.add_cylinder("brass_machined", 0.135, 0.135, 0.20, n_seg=14)
    slv.add_box("ancient_white", (0.86, 0.055, 0.075), center=(0.32, 0.0, 0.0))
    rig.add_visual("Node_ThrottleSleeve", slv, translation=(0.0, 1.82, 0.0))

    # Articulated Blue Arc Phase Ring at (0.0, 2.86, 0.0)
    arc_r = rig.new_mesh("ArcSwitchRing")
    arc_r.add_torus("copper_coil", 0.42, 0.028, n_maj=18, n_min=6)
    for k_b in range(4):
        a = k_b * TAU / 4.0
        arc_r.add_sphere("arc_blue_glow", 0.065, center=(0.42 * math.cos(a), 0.0, 0.42 * math.sin(a)))
    rig.add_visual("Node_ArcSwitchRing", arc_r, translation=(0.0, 2.86, 0.0))

    rig.add_collider_box("VaultGovernorCol-convcolonly", (3.00, 2.95, 2.40), y0=0.0)
    rig.add_empty("Socket_BlueFlame", translation=(0.0, 2.65, 0.0))
    rig.add_empty("Anchor_Operator_0", translation=(0.0, 0.0, 1.55))
    rig.add_empty("Anchor_Player", translation=(0.95, 0.0, 1.55))

    def _gov_pose(turns: int, lift: float):
        def _fn(u: float) -> PoseDict:
            ph = TAU * turns * u
            env = 0.5 - 0.5 * math.cos(TAU * u)
            return {
                "Node_FlyballSpindle": (None, _quat_axis_angle((0.0, 1.0, 0.0), ph)),
                "Node_ThrottleSleeve": ((0.0, lift * env, 0.0), None),
                "Node_ArcSwitchRing": (None, _quat_axis_angle((0.0, 1.0, 0.0), -0.5 * ph)),
            }
        return _fn

    _add_tri_clips(rig, _gov_pose(1, 0.04), _gov_pose(2, 0.14), _gov_pose(4, 0.22), durs=(3.6, 2.4, 2.0))
    results.append(rig.export_glb(OUT_YUNI / "yuni_grand_vault_geothermal_governor.glb", (3.20, 2.60, 3.40), req_clips))

    # --------------------------------------------------------------------------
    # 6. siphon_sulfur_wax_cauldron_rig (3.0 x 2.6 x 2.5 m)
    # --------------------------------------------------------------------------
    rig = AnimatedRigScene("siphon_sulfur_wax_cauldron_rig", gen_mats)
    base = rig.new_mesh("SulfurWaxBase")
    # Brimstone-crusted Pit-Head 04 fumarole masonry hearth & cooling bench (3.00 x 2.60 m)
    base.add_box("tuff_refractory", (3.00, 0.24, 2.60), center=(0.0, 0.12, 0.0))
    base.add_cylinder("tuff_refractory", 0.96, 0.88, 0.86, n_seg=18, center=(-0.42, 0.65, 0.0))
    base.add_torus("sulfur_crust", 0.92, 0.085, n_maj=16, n_min=6, offset=(-0.42, 0.34, 0.0))
    base.add_box("ember_furnace_glow", (0.36, 0.26, 0.10), center=(-0.42, 0.48, 0.88))
    # Wide riveted copper cauldron brimmed with golden molten `machine-wax`!
    base.add_lathe("copper_coil", [(0.0, 0.72), (0.82, 0.75), (0.94, 1.18), (0.98, 1.32), (0.88, 1.32), (0.84, 1.12)], n_seg=20, offset=(-0.42, 0.0, 0.0))
    base.add_cylinder("machine_wax", 0.85, 0.85, 0.08, n_seg=18, center=(-0.42, 1.22, 0.0))
    # Timber A-frame skimmer gantry rising to y = 2.50 m + side ingot cooling mold trough on +X
    for sz_g in (-0.96, 0.96):
        base.add_tube_between("timber_heavy", (-1.18, 0.24, sz_g), (-0.42, 2.42, sz_g * 0.25), 0.072, 0.058, n_seg=8)
        base.add_tube_between("timber_heavy", (+0.34, 0.24, sz_g), (-0.42, 2.42, sz_g * 0.25), 0.072, 0.058, n_seg=8)
    base.add_box("timber_heavy", (0.26, 0.18, 0.88), center=(-0.42, 2.41, 0.0))
    # Ingot mold cooling bench at (+0.98, 0.72, 0.0)
    base.add_box("sandstone_ashlar", (0.78, 0.68, 1.58), center=(0.98, 0.58, 0.0))
    for mz in (-0.48, -0.16, 0.16, 0.48):
        base.add_box("machine_wax", (0.38, 0.10, 0.20), center=(0.98, 0.96, mz))
    base.add_quad_panel("stencil_univ_04", 0.56, 0.34, center=(0.98, 0.60, 0.80))
    rig.add_visual("CauldronHearthBase", base)

    # Articulated Machine-Wax Skimmer Sweep at (-0.42, 1.35, 0.0)
    skim = rig.new_mesh("SkimmerSweep")
    skim.add_cylinder("brass_machined", 0.048, 0.048, 1.98, n_seg=10, center=(0.0, 0.48, 0.0))
    for sx_p in (-1.0, 1.0):
        skim.add_box("tin_bronze", (0.62, 0.14, 0.032), center=(sx_p * 0.38, -0.06, 0.0), rot=rot_x(0.28 * sx_p))
        skim.add_torus("tin_bronze", 0.16, 0.018, n_maj=12, n_min=5, offset=(sx_p * 0.54, -0.04, 0.18))
    rig.add_visual("Node_SkimmerSweep", skim, translation=(-0.42, 1.35, 0.0))

    # Articulated Ingot Pouring Ladle Arm at (0.32, 1.38, 0.0)
    ladle = rig.new_mesh("PouringLadle")
    ladle.add_tube_between("oiled_steel", (-0.42, 0.0, 0.0), (0.56, 0.04, 0.0), 0.026, n_seg=8)
    ladle.add_lathe("copper_coil", [(0.0, -0.14), (0.14, -0.12), (0.17, 0.02), (0.14, 0.02), (0.11, -0.10), (0.0, -0.10)], n_seg=12, offset=(0.56, 0.0, 0.0))
    ladle.add_cylinder("machine_wax", 0.12, 0.12, 0.04, n_seg=10, center=(0.56, -0.02, 0.0))
    rig.add_visual("Node_PouringLadle", ladle, translation=(0.32, 1.38, 0.0))

    # Articulated Fumarole Steam-Vent Flapper at (-1.22, 1.15, -0.58)
    vent = rig.new_mesh("FumaroleFlapper")
    vent.add_cylinder("sulfur_crust", 0.16, 0.14, 0.62, n_seg=10, center=(0.0, -0.32, 0.0))
    vent.add_cylinder("tin_bronze", 0.18, 0.16, 0.05, n_seg=12, center=(0.0, 0.02, 0.0))
    rig.add_visual("Node_FumaroleValve", vent, translation=(-1.22, 1.15, -0.58))

    rig.add_collider_box("SulfurWaxCauldronCol-convcolonly", (2.85, 2.15, 2.35), y0=0.0)
    rig.add_empty("Socket_EmberGlow", translation=(-0.42, 0.52, 0.92))
    rig.add_empty("Anchor_Operator_0", translation=(-0.42, 0.0, 1.50))
    rig.add_empty("Anchor_Player", translation=(0.98, 0.0, 1.48))

    def _sw_pose(turns: int, tip_ang: float):
        def _fn(u: float) -> PoseDict:
            ph = TAU * turns * u
            return {
                "Node_SkimmerSweep": (None, _quat_axis_angle((0.0, 1.0, 0.0), ph)),
                "Node_PouringLadle": (None, _quat_axis_angle((0.0, 0.0, 1.0), -tip_ang * (0.5 - 0.5 * math.cos(TAU * u)))),
                "Node_FumaroleValve": ((0.0, 0.05 * abs(math.sin(TAU * 2.0 * u)), 0.0), _quat_axis_angle((1.0, 0.0, 0.0), 0.18 * abs(math.sin(TAU * 2.0 * u)))),
            }
        return _fn

    _add_tri_clips(rig, _sw_pose(1, 0.10), _sw_pose(1, 0.45), _sw_pose(2, 0.72), durs=(4.4, 2.8, 2.0))
    results.append(rig.export_glb(OUT_YUNI / "siphon_sulfur_wax_cauldron_rig.glb", (3.00, 2.60, 2.50), req_clips))

    # --------------------------------------------------------------------------
    # 7. qiblai_water_great_wheel_rig (4.4 x 4.4 x 5.2 m)
    # --------------------------------------------------------------------------
    rig = AnimatedRigScene("qiblai_water_great_wheel_rig", gen_mats)
    base = rig.new_mesh("QiblaiWheelBase")
    # Battered Tibetan ashlar flume basin & 4 corner pavilion piers (4.40 x 4.40 x 5.20 m)
    base.add_box("sandstone_ashlar", (4.40, 0.42, 4.40), center=(0.0, 0.21, 0.0))
    # Stone cataract flume channel along base
    for sz_f in (-0.88, 0.88):
        base.add_box("qiblai_whitewash", (4.20, 0.62, 0.34), center=(0.0, 0.72, sz_f))
    for sx_c in (-1.68, 1.68):
        for sz_c in (-1.68, 1.68):
            base.add_box("qiblai_whitewash", (0.46, 3.35, 0.46), center=(sx_c, 2.08, sz_c))
            base.add_box("qiblai_maroon", (0.50, 0.38, 0.50), center=(sx_c, 3.62, sz_c))
    # Stepped Tibetanmaroon twig-frieze cornice + gilt pavilion roof + 8-spoked Wheel & twin deer finial at y = 5.20 m!
    base.add_box("qiblai_maroon", (4.12, 0.34, 4.12), center=(0.0, 3.96, 0.0))
    base.add_lathe("qiblai_gilt_crown", [(2.28, 4.12), (1.42, 4.58), (0.52, 4.86), (0.0, 4.96)], n_seg=4, smooth_radial=False, rot=rot_y(math.pi / 4.0))
    base.add_torus("qiblai_gilt_crown", 0.22, 0.025, n_maj=16, n_min=6, axis="z", offset=(0.0, 5.02, 0.0))
    for sx_d in (-0.36, 0.36):
        base.add_sphere("qiblai_gilt_crown", 0.11, center=(sx_d, 4.92, 0.0), scale_xyz=(1.4, 0.8, 0.6))
    # 8-Tone Bronze Dulcimer Chime Rack at (+1.42, 1.55..2.85, +1.05)
    for ti in range(8):
        ty = 1.48 + ti * 0.17
        tw_bar = 0.68 - ti * 0.042
        base.add_box("tin_bronze", (0.06, 0.045, tw_bar), center=(1.42, ty, 0.85))
    rig.add_visual("QiblaiPavilionBase", base)

    # Articulated Cataract Water-Paddle Wheel at (0.0, 0.78, 0.0)
    pad = rig.new_mesh("CataractPaddle")
    pad.add_cylinder("hardwood_oiled", 0.36, 0.36, 0.32, n_seg=14)
    pad.add_torus("tin_bronze", 1.28, 0.045, n_maj=18, n_min=6)
    for kp in range(8):
        a = kp * TAU / 8.0
        pad.add_box("timber_heavy", (0.12, 0.34, 0.88), center=(0.86 * math.sin(a), 0.0, 0.86 * math.cos(a)), rot=rot_y(a))
    rig.add_visual("Node_CataractPaddleWheel", pad, translation=(0.0, 0.78, 0.0))

    # Articulated 8-Spoked Gilt Tocharian Sound-Grid Great Prayer Drum at (0.0, 2.38, 0.0)
    gdrum = rig.new_mesh("SoundGridGreatDrum")
    gdrum.add_cylinder("qiblai_soundgrid", 1.02, 1.02, 2.15, n_seg=24)
    for sy_r in (-1.10, 1.10):
        gdrum.add_cylinder("qiblai_gilt_crown", 1.14, 1.08, 0.12, n_seg=24, center=(0.0, sy_r, 0.0))
    for ks in range(8):
        a = ks * TAU / 8.0
        gdrum.add_tube_between("qiblai_gilt_crown", (0.0, -1.14, 0.0), (1.16 * math.sin(a), -1.14, 1.16 * math.cos(a)), 0.032, n_seg=6)
        gdrum.add_tube_between("qiblai_gilt_crown", (0.0, +1.14, 0.0), (1.16 * math.sin(a), +1.14, 1.16 * math.cos(a)), 0.032, n_seg=6)
    rig.add_visual("Node_SoundGridGreatDrum", gdrum, translation=(0.0, 2.38, 0.0))

    # Articulated 8-Tone Dulcimer Striker Bank at (1.18, 2.10, 0.85)
    strk = rig.new_mesh("DulcimerStriker")
    strk.add_cylinder("qiblai_gilt_crown", 0.035, 0.035, 1.38, n_seg=10)
    for ti in range(8):
        sy_h = -0.58 + ti * 0.165
        strk.add_tube_between("hardwood_oiled", (0.0, sy_h, 0.0), (0.22, sy_h, 0.0), 0.014, n_seg=6)
        strk.add_sphere("qiblai_gilt_crown", 0.038, center=(0.23, sy_h, 0.0))
    rig.add_visual("Node_DulcimerStrikerCam", strk, translation=(1.18, 2.10, 0.85))

    rig.add_collider_box("QiblaiGreatWheelCol-convcolonly", (4.10, 4.20, 4.10), y0=0.0)
    rig.add_empty("Anchor_Operator_0", translation=(0.0, 0.0, 2.35))
    rig.add_empty("Anchor_Player", translation=(1.35, 0.0, 2.25))

    def _qb_pose(turns: int, strike_amp: float):
        def _fn(u: float) -> PoseDict:
            ph = TAU * turns * u
            # 8 chime strikes per revolution!
            pulse = strike_amp * (abs(math.sin(4.0 * ph)) ** 4)
            return {
                "Node_CataractPaddleWheel": (None, _quat_axis_angle((0.0, 1.0, 0.0), ph)),
                "Node_SoundGridGreatDrum": (None, _quat_axis_angle((0.0, 1.0, 0.0), ph)),
                "Node_DulcimerStrikerCam": (None, _quat_axis_angle((0.0, 0.0, 1.0), -pulse)),
            }
        return _fn

    _add_tri_clips(rig, _qb_pose(1, 0.18), _qb_pose(1, 0.34), _qb_pose(2, 0.48), durs=(6.0, 3.6, 2.4))
    results.append(rig.export_glb(OUT_QIBLAI / "qiblai_water_great_wheel_rig.glb", (4.40, 4.40, 5.20), req_clips))

    # --------------------------------------------------------------------------
    # 8. compass_lodestone_flux_theodolite_rig (1.8 x 1.8 x 1.95 m — 0.00 IRON!)
    # --------------------------------------------------------------------------
    rig = AnimatedRigScene("compass_lodestone_flux_theodolite_rig", ch_mats)
    base = rig.new_mesh("CompassTheodoliteBase")
    # Cork-oak non-magnetic isolation mat + carved green nephrite jade & celadon-porcelain tripod base (1.80 x 1.80 m)
    base.add_cylinder("ch_cork_oak", 0.90, 0.86, 0.10, n_seg=18, center=(0.0, 0.05, 0.0))
    for k_leg in range(3):
        a = k_leg * TAU / 3.0
        base.add_tube_between("ch_nephrite_jade", (0.78 * math.sin(a), 0.10, 0.78 * math.cos(a)), (0.22 * math.sin(a), 0.96, 0.22 * math.cos(a)), 0.068, 0.052, n_seg=10)
        base.add_cylinder("ch_tin_bronze", 0.095, 0.085, 0.08, n_seg=12, center=(0.78 * math.sin(a), 0.14, 0.78 * math.cos(a)))
    base.add_cylinder("ch_celadon_porcelain", 0.38, 0.32, 0.22, n_seg=18, center=(0.0, 1.02, 0.0))
    # Engraved 16-point zero-iron tin-bronze & nephrite azimuth dial table
    base.add_cylinder("ch_compass_dial", 0.48, 0.46, 0.06, n_seg=24, center=(0.0, 1.15, 0.0))
    # Side nephrite-and-bronze arch carrying the Quench Bell up to y = 1.95 m
    base.add_tube_between("ch_tin_bronze", (0.42, 1.15, -0.18), (0.52, 1.88, -0.18), 0.032, 0.026, n_seg=8)
    base.add_tube_between("ch_tin_bronze", (0.52, 1.88, -0.18), (0.30, 1.88, -0.18), 0.026, n_seg=8)
    base.add_torus("ch_fluxgrass", 0.34, 0.028, n_maj=16, n_min=6, offset=(0.0, 0.56, 0.0))
    rig.add_visual("TheodolitePedestal", base)

    # Axis 1: Rotating Tin-Bronze Azimuth Alidade & Sighting Yoke at (0.0, 1.19, 0.0)
    ali = rig.new_mesh("AzimuthAlidade")
    ali.add_box("ch_tin_bronze", (0.86, 0.035, 0.11), center=(0.0, 0.02, 0.0))
    for sx_y in (-0.36, 0.36):
        ali.add_tube_between("ch_tin_bronze", (sx_y, 0.03, 0.0), (sx_y, 0.38, 0.0), 0.026, n_seg=8)
    # Sighting vanes
    for sz_v in (-0.42, 0.42):
        ali.add_box("ch_copper_hammered", (0.04, 0.24, 0.018), center=(0.0, 0.14, sz_v))
    rig.add_visual("Node_AzimuthAlidade", ali, translation=(0.0, 1.19, 0.0))

    # Axis 2: Copper & Nephrite Meridian Gimbal Ring at (0.0, 1.56, 0.0)
    gim = rig.new_mesh("GimbalOuterRing")
    gim.add_torus("ch_copper_hammered", 0.32, 0.024, n_maj=20, n_min=6, axis="z")
    for ka in range(4):
        a = ka * TAU / 4.0 + 0.25 * math.pi
        gim.add_sphere("ch_nephrite_jade", 0.036, center=(0.32 * math.cos(a), 0.32 * math.sin(a), 0.0))
    rig.add_visual("Node_GimbalOuterRing", gim, translation=(0.0, 1.56, 0.0))

    # Axis 3: Suspended Lodestone Mineral Sphere w/ White Porcelain Equator Band at (0.0, 1.56, 0.0)
    lode = rig.new_mesh("LodestoneFluxSphere")
    lode.add_sphere("ch_lodestone_mineral", 0.19, n_seg=18, n_rings=10)
    lode.add_torus("ch_white_porcelain", 0.192, 0.016, n_maj=18, n_min=6)
    lode.add_cylinder("ch_tin_bronze", 0.018, 0.018, 0.50, n_seg=8)
    rig.add_visual("Node_LodestoneFluxSphere", lode, translation=(0.0, 1.56, 0.0))

    # Articulated Cast Tin-Bronze Quench Bell at (0.32, 1.85, -0.18)
    bell = rig.new_mesh("QuenchBell")
    bell.add_lathe("ch_tin_bronze", [(0.0, 0.0), (0.06, -0.02), (0.11, -0.14), (0.16, -0.24), (0.13, -0.24), (0.08, -0.12), (0.0, -0.04)], n_seg=16)
    bell.add_sphere("ch_cork_oak", 0.035, center=(0.0, -0.22, 0.0))
    rig.add_visual("Node_QuenchBellStriker", bell, translation=(0.32, 1.85, -0.18))

    rig.add_collider_box("CompassTheodoliteCol-convcolonly", (1.60, 1.80, 1.60), y0=0.0)
    rig.add_empty("Anchor_Operator_0", translation=(0.0, 0.0, 1.18))
    rig.add_empty("Anchor_Player", translation=(0.82, 0.0, 1.12))

    def _ch_pose(yaw_amp: float, tilt_amp: float, bell_amp: float):
        def _fn(u: float) -> PoseDict:
            ph = TAU * u
            return {
                "Node_AzimuthAlidade": (None, _quat_axis_angle((0.0, 1.0, 0.0), yaw_amp * math.sin(ph))),
                "Node_GimbalOuterRing": (None, _quat_axis_angle((1.0, 0.0, 0.0), tilt_amp * math.cos(ph))),
                "Node_LodestoneFluxSphere": (None, _quat_axis_angle((0.32, 1.0, 0.18), ph)),
                "Node_QuenchBellStriker": (None, _quat_axis_angle((0.0, 0.0, 1.0), bell_amp * math.sin(3.0 * ph) * math.sin(math.pi * u))),
            }
        return _fn

    _add_tri_clips(rig, _ch_pose(0.18, 0.14, 0.02), _ch_pose(0.65, 0.42, 0.12), _ch_pose(1.35, 0.68, 0.48), durs=(4.8, 3.0, 2.2))
    ch_res = rig.export_glb(OUT_COMPASS / "compass_lodestone_flux_theodolite_rig.glb", (1.80, 1.80, 1.95), req_clips)
    # Enforce Compass Hills 0.00 iron/steel check on exported material names!
    for mnm in ch_res["mats"]:
        assert "iron" not in mnm and "steel" not in mnm, f"Compass Hills violation in {mnm}"
    results.append(ch_res)

    return results


# ==============================================================================
# 5. BUILD ALL 10 TRAILSIDE SETPIECE ROOTS (`yuni_qiblai_geomancer_trailside_kit.glb`)
#    NOTE: Every child Node3D name is globally unique across all 10 roots!
#          Compass Hills setpieces use ONLY `ch_*` zero-iron materials!
# ==============================================================================

def build_10_trailside_setpieces(all_mats: Dict[str, PBRMatSpec]) -> Dict[str, Any]:
    roots: List[SceneNodeSpec] = []

    def _push_root(rname: str, vis: MultiMatMeshBuilder, target_wdh: Tuple[float, float, float]) -> None:
        vis.fit_envelope(target_wdh[0], target_wdh[1], target_wdh[2])
        col = build_convex_box_collider((target_wdh[0] * 0.88, target_wdh[2] * 0.88, target_wdh[1] * 0.88), y0=0.0)
        roots.append(SceneNodeSpec(
            name=rname,
            children=[
                SceneNodeSpec(name=f"{rname}_Visual", visual=vis),
                SceneNodeSpec(name=f"{rname}_Col-convcolonly", collider=col),
            ],
        ))

    # 1. Yuni_GateStencilMilestoneAndArcPost (1.45 x 1.10 x 2.65 m)
    m = MultiMatMeshBuilder("Yuni_GateStencilMilestoneAndArcPost", all_mats)
    m.add_box("sandstone_ashlar", (1.45, 0.24, 1.10), center=(0.0, 0.12, 0.0))
    m.add_lathe("yuni_adobe", [(0.42, 0.24), (0.36, 1.48), (0.24, 1.72), (0.0, 1.78)], n_seg=8, smooth_radial=False, offset=(-0.28, 0.0, 0.0))
    m.add_box("yuni_trencadis", (0.64, 0.22, 0.64), center=(-0.28, 0.36, 0.0))
    m.add_quad_panel("stencil_univ_04", 0.48, 0.56, center=(-0.28, 0.98, 0.38))
    # Fluted copper & white-porcelain Yuni arc-lamp standard
    m.add_cylinder("copper_coil", 0.075, 0.055, 2.25, n_seg=12, center=(0.38, 1.34, 0.0))
    m.add_torus("copper_coil", 0.24, 0.025, n_maj=12, n_min=6, axis="z", arc0=0.0, arc1=math.pi, offset=(0.14, 2.42, 0.0))
    for rb in range(3):
        m.add_cylinder("porcelain_insul", 0.09, 0.07, 0.07, n_seg=10, center=(-0.10, 2.36 - rb * 0.08, 0.0))
    m.add_sphere("arc_blue_glow", 0.13, center=(-0.10, 2.08, 0.0))
    _push_root("Yuni_GateStencilMilestoneAndArcPost", m, (1.45, 1.10, 2.65))

    # 2. Yuni_QanatMotherWellAndWindcatcher (2.40 x 2.10 x 3.10 m)
    m = MultiMatMeshBuilder("Yuni_QanatMotherWellAndWindcatcher", all_mats)
    m.add_box("sandstone_ashlar", (2.40, 0.26, 2.10), center=(0.0, 0.13, 0.0))
    # Sahelian fluted mud-brick malqaf windcatcher tower w/ protruding toron timbers
    m.add_lathe("yuni_adobe", [(0.74, 0.26), (0.66, 2.15), (0.56, 2.98), (0.0, 3.10)], n_seg=12, offset=(-0.46, 0.0, -0.18))
    m.add_box("yuni_tiebele", (0.92, 0.72, 0.32), center=(-0.46, 2.46, 0.26))
    for ty in (1.25, 1.85, 2.42):
        for ang in (-0.6, 0.0, 0.6, 2.4, 3.14, 3.8):
            m.add_tube_between("timber_heavy", (-0.46 + 0.48 * math.sin(ang), ty, -0.18 + 0.48 * math.cos(ang)),
                               (-0.46 + 0.84 * math.sin(ang), ty, -0.18 + 0.84 * math.cos(ang)), 0.032, n_seg=6)
    # Stone-curbed qanat mother-well mouth + wooden windlass roller on +X/+Z
    m.add_annulus("sandstone_ashlar", 0.34, 0.54, 0.26, 0.82, n_seg=14, offset=(0.56, 0.0, 0.24))
    m.add_cylinder("bitumen_tar", 0.34, 0.34, 0.06, n_seg=12, center=(0.56, 0.56, 0.24))
    for sx_w in (0.12, 1.00):
        m.add_box("timber_heavy", (0.09, 0.82, 0.11), center=(sx_w, 1.18, 0.24))
    m.add_cylinder("hemp_hawser", 0.11, 0.11, 0.82, n_seg=12, axis="x", center=(0.56, 1.48, 0.24))
    _push_root("Yuni_QanatMotherWellAndWindcatcher", m, (2.40, 2.10, 3.10))

    # 3. Locus_PipelineExpansionLoopAndGauge (2.80 x 1.30 x 2.15 m)
    m = MultiMatMeshBuilder("Locus_PipelineExpansionLoopAndGauge", all_mats)
    for sx_s in (-1.12, 1.12):
        m.add_box("sandstone_ashlar", (0.48, 0.52, 1.26), center=(sx_s, 0.26, 0.0))
    # Horizontal trunk pipe + vertical Omega thermal expansion loop reaching y = 2.15 m
    m.add_cylinder("olive_tank_plate", 0.16, 0.16, 0.88, n_seg=14, axis="x", center=(-0.96, 0.68, 0.0))
    m.add_cylinder("olive_tank_plate", 0.16, 0.16, 0.88, n_seg=14, axis="x", center=(+0.96, 0.68, 0.0))
    loop_pts = [
        (-0.56, 0.68, 0.0), (-0.56, 1.56, 0.0), (-0.34, 1.98, 0.0),
        (+0.34, 1.98, 0.0), (+0.56, 1.56, 0.0), (+0.56, 0.68, 0.0),
    ]
    m.add_polyline_tube("olive_tank_plate", loop_pts, 0.155, n_seg=12)
    for fx in (-0.56, 0.56):
        m.add_cylinder("brass_machined", 0.23, 0.23, 0.06, n_seg=14, axis="x", center=(fx, 0.68, 0.0))
    # Pressure-gauge & gate-valve stand on +Z
    m.add_cylinder("copper_coil", 0.035, 0.035, 0.72, n_seg=8, center=(0.0, 1.05, 0.34))
    m.add_cylinder("brass_machined", 0.19, 0.19, 0.08, n_seg=16, axis="z", center=(0.0, 1.46, 0.36))
    m.add_torus("ochre_rig_paint", 0.22, 0.024, n_maj=14, n_min=5, axis="z", offset=(0.96, 0.98, 0.22))
    _push_root("Locus_PipelineExpansionLoopAndGauge", m, (2.80, 1.30, 2.15))

    # 4. Locus_WildcatLeaseBoundaryObelisk (1.35 x 1.35 x 2.30 m)
    m = MultiMatMeshBuilder("Locus_WildcatLeaseBoundaryObelisk", all_mats)
    m.add_box("sandstone_ashlar", (1.35, 0.28, 1.35), center=(0.0, 0.14, 0.0))
    m.add_box("geomancer_strata", (0.98, 0.28, 0.98), center=(0.0, 0.42, 0.0))
    m.add_lathe("sandstone_ashlar", [(0.44, 0.56), (0.28, 1.92), (0.0, 2.12)], n_seg=4, smooth_radial=False, rot=rot_y(math.pi / 4.0))
    # Salvaged 5-cone Starfish carbide bit trophy mounted at apex y = 2.30 m + stencil plate
    m.add_cylinder("ancient_white", 0.16, 0.12, 0.22, n_seg=10, center=(0.0, 2.12, 0.0))
    for kr in range(5):
        a = kr * TAU / 5.0
        m.add_crystal_prism("ancient_white", (0.11 * math.sin(a), 2.14, 0.11 * math.cos(a)), (0.55 * math.sin(a), 0.85, 0.55 * math.cos(a)), 0.065, 0.18, n_sides=6)
    m.add_quad_panel("stencil_univ_04", 0.44, 0.54, center=(0.0, 1.18, 0.30))
    _push_root("Locus_WildcatLeaseBoundaryObelisk", m, (1.35, 1.35, 2.30))

    # 5. LoomChasms_SpinnerCordAnchorBollard (1.90 x 1.50 x 1.65 m)
    m = MultiMatMeshBuilder("LoomChasms_SpinnerCordAnchorBollard", all_mats)
    m.add_rock_boulder("basalt_dressed", (0.92, 0.36, 0.72), base_y=0.0, seed=41)
    # Twin heavy inclined cast-bronze/steel cliff bollards + fairlead sheave + iridescent spinner-cord wraps!
    for sx_b in (-0.42, 0.42):
        m.add_cylinder("oiled_steel", 0.18, 0.15, 1.24, n_seg=14, center=(sx_b, 0.88, -0.10), rot=rot_x(-0.18))
        m.add_cylinder("brass_machined", 0.23, 0.21, 0.10, n_seg=14, center=(sx_b, 1.48, -0.21), rot=rot_x(-0.18))
        for wy in (0.76, 0.96, 1.16):
            m.add_torus("spinner_cord", 0.195, 0.032, n_maj=16, n_min=6, offset=(sx_b, wy, -0.10), rot=rot_x(-0.18))
    m.add_tube_between("spinner_cord", (-0.42, 1.02, -0.10), (0.42, 1.02, -0.10), 0.036, n_seg=8)
    m.add_tube_between("spinner_cord", (-0.42, 0.95, -0.05), (0.0, 0.48, 0.68), 0.034, n_seg=8)
    m.add_tube_between("spinner_cord", (+0.42, 0.95, -0.05), (0.0, 0.48, 0.68), 0.034, n_seg=8)
    m.add_cylinder("tin_bronze", 0.22, 0.22, 0.12, n_seg=14, axis="x", center=(0.0, 0.52, 0.58))
    _push_root("LoomChasms_SpinnerCordAnchorBollard", m, (1.90, 1.50, 1.65))

    # 6. SiphonPits_FumaroleSulfurCondenser (2.20 x 1.80 x 1.95 m)
    m = MultiMatMeshBuilder("SiphonPits_FumaroleSulfurCondenser", all_mats)
    m.add_rock_boulder("tuff_refractory", (1.05, 0.28, 0.86), base_y=0.0, seed=77)
    # Beehive brimstone sublimation dome + 3 inclined terracotta/copper condenser pipes feeding sulfur pans
    m.add_lathe("tuff_refractory", [(0.68, 0.22), (0.62, 1.15), (0.38, 1.78), (0.16, 1.95), (0.0, 1.95)], n_seg=14, offset=(-0.38, 0.0, 0.0))
    m.add_torus("sulfur_crust", 0.42, 0.075, n_maj=14, n_min=6, offset=(-0.38, 1.68, 0.0))
    for pz in (-0.38, 0.0, 0.38):
        m.add_tube_between("copper_coil", (-0.05, 1.48, pz), (0.76, 0.54, pz), 0.058, 0.048, n_seg=8)
        m.add_cylinder("tuff_refractory", 0.22, 0.18, 0.24, n_seg=10, center=(0.78, 0.36, pz))
        m.add_cylinder("sulfur_crust", 0.18, 0.16, 0.10, n_seg=10, center=(0.78, 0.49, pz))
    _push_root("SiphonPits_FumaroleSulfurCondenser", m, (2.20, 1.80, 1.95))

    # 7. Qiblai_KoraPrayerWheelChorten (1.95 x 1.95 x 3.20 m)
    m = MultiMatMeshBuilder("Qiblai_KoraPrayerWheelChorten", all_mats)
    m.add_box("sandstone_ashlar", (1.95, 0.32, 1.95), center=(0.0, 0.16, 0.0))
    m.add_box("qiblai_whitewash", (1.56, 0.34, 1.56), center=(0.0, 0.49, 0.0))
    m.add_box("qiblai_whitewash", (1.24, 0.96, 1.24), center=(0.0, 1.14, 0.0))
    m.add_box("qiblai_maroon", (1.30, 0.22, 1.30), center=(0.0, 1.72, 0.0))
    # Recessed kora Tocharian Sound-Grid prayer wheels on +Z & -Z faces
    for sz_w in (-0.58, 0.58):
        m.add_cylinder("qiblai_soundgrid", 0.22, 0.22, 0.58, n_seg=16, center=(0.0, 1.14, sz_w))
    # Bumpa dome + harmika cube + 13-ring gilt enlightenment spire + sun/crescent finial at y = 3.20 m
    m.add_lathe("qiblai_whitewash", [(0.56, 1.82), (0.64, 2.08), (0.48, 2.38), (0.26, 2.48)], n_seg=18)
    m.add_box("qiblai_gilt_crown", (0.42, 0.20, 0.42), center=(0.0, 2.58, 0.0))
    m.add_lathe("qiblai_gilt_crown", [(0.22 - 0.14 * (k / 12.0), 2.68 + 0.38 * (k / 12.0)) for k in range(13)] + [(0.0, 3.20)], n_seg=14)
    _push_root("Qiblai_KoraPrayerWheelChorten", m, (1.95, 1.95, 3.20))

    # 8. Qiblai_AlphGhatHoneyMilkShrine (2.10 x 1.60 x 2.05 m)
    m = MultiMatMeshBuilder("Qiblai_AlphGhatHoneyMilkShrine", all_mats)
    # 3 River-ghat ashlar steps + altar table + 7 offering bowls + twin gilt-copper honey-milk ewers + gilt canopy
    m.add_box("sandstone_ashlar", (2.10, 0.20, 1.60), center=(0.0, 0.10, 0.0))
    m.add_box("sandstone_ashlar", (1.84, 0.20, 1.24), center=(0.0, 0.30, -0.14))
    m.add_box("qiblai_whitewash", (1.52, 0.62, 0.78), center=(0.0, 0.71, -0.24))
    m.add_quad_panel("qiblai_brocade", 1.28, 0.46, center=(0.0, 0.72, 0.16))
    for bi in range(7):
        bx = -0.54 + bi * 0.18
        m.add_cylinder("qiblai_gilt_crown", 0.055, 0.072, 0.06, n_seg=10, center=(bx, 1.05, -0.04))
        m.add_cylinder("honey_milk_glaze", 0.062, 0.062, 0.02, n_seg=10, center=(bx, 1.08, -0.04))
    for sx_e in (-0.42, 0.42):
        m.add_lathe("copper_coil", [(0.0, 1.02), (0.11, 1.04), (0.15, 1.22), (0.07, 1.38), (0.10, 1.46), (0.0, 1.48)], n_seg=12, offset=(sx_e, 0.0, -0.32))
    for sx_p in (-0.68, 0.68):
        m.add_cylinder("qiblai_maroon", 0.06, 0.055, 1.35, n_seg=10, center=(sx_p, 1.08, -0.24))
    m.add_lathe("qiblai_gilt_crown", [(1.02, 1.74), (0.58, 1.96), (0.0, 2.05)], n_seg=4, smooth_radial=False, rot=rot_y(math.pi / 4.0), offset=(0.0, 0.0, -0.22))
    _push_root("Qiblai_AlphGhatHoneyMilkShrine", m, (2.10, 1.60, 2.05))

    # 9. Compass_NoIronThirdStoneStele (1.50 x 1.20 x 2.25 m — STRICT 0.00 IRON!)
    m = MultiMatMeshBuilder("Compass_NoIronThirdStoneStele", all_mats)
    m.add_box("ch_tor_granite", (1.50, 0.24, 1.20), center=(0.0, 0.12, 0.0))
    # Tall cleaved Third-Stone stele monolith inlaid with green nephrite jade & cast tin-bronze Compass-Rose disc
    m.add_lathe("ch_tor_granite", [(0.46, 0.24), (0.42, 1.86), (0.28, 2.18), (0.0, 2.25)], n_seg=6, smooth_radial=False, offset=(-0.18, 0.0, -0.08))
    m.add_cylinder("ch_compass_dial", 0.30, 0.30, 0.06, n_seg=20, axis="z", center=(-0.18, 1.42, 0.32))
    m.add_torus("ch_nephrite_jade", 0.32, 0.028, n_maj=18, n_min=6, axis="z", offset=(-0.18, 1.42, 0.32))
    # Cork-oak & celadon-porcelain non-magnetic check tray on +X where iron-bearers surrender steel before passing
    m.add_cylinder("ch_cork_oak", 0.26, 0.22, 0.68, n_seg=12, center=(0.42, 0.58, 0.14))
    m.add_lathe("ch_celadon_porcelain", [(0.0, 0.92), (0.24, 0.94), (0.30, 1.04), (0.26, 1.04), (0.20, 0.96), (0.0, 0.96)], n_seg=14, offset=(0.42, 0.0, 0.14))
    _push_root("Compass_NoIronThirdStoneStele", m, (1.50, 1.20, 2.25))

    # 10. Compass_BronzePlugFeatherSplitTor (2.30 x 1.75 x 1.65 m — STRICT 0.00 IRON!)
    m = MultiMatMeshBuilder("Compass_BronzePlugFeatherSplitTor", all_mats)
    # Two halves of a cleaved Compass Hills tor boulder separated by a crisp quarry seam!
    m.add_rock_boulder("ch_tor_granite", (0.62, 0.78, 0.76), base_y=0.0, cx=-0.52, cz=0.0, seed=108)
    m.add_rock_boulder("ch_tor_granite", (0.58, 0.72, 0.74), base_y=0.0, cx=+0.52, cz=0.0, seed=109)
    # Row of 5 cast tin-bronze plugs & hammered copper feathers driven along the split seam + bronze mallet on fluxgrass mat
    for sz_p in (-0.48, -0.24, 0.0, 0.24, 0.48):
        m.add_box("ch_copper_hammered", (0.09, 0.24, 0.05), center=(0.0, 1.08, sz_p))
        m.add_lathe("ch_tin_bronze", [(0.018, 0.96), (0.046, 1.26), (0.0, 1.28)], n_seg=6, smooth_radial=False, offset=(0.0, 0.0, sz_p))
    m.add_cylinder("ch_fluxgrass", 0.36, 0.38, 0.05, n_seg=14, center=(0.0, 0.025, 0.62))
    m.add_cylinder("ch_tin_bronze", 0.085, 0.085, 0.26, n_seg=10, axis="x", center=(0.08, 0.14, 0.62))
    m.add_tube_between("ch_cork_oak", (0.08, 0.14, 0.62), (-0.42, 0.22, 0.68), 0.024, n_seg=8)
    _push_root("Compass_BronzePlugFeatherSplitTor", m, (2.30, 1.75, 1.65))

    out_path = OUT_YUNI / "yuni_qiblai_geomancer_trailside_kit.glb"
    tot_tris, tot_bytes, stats = export_pbr_setpieces_glb(
        out_path, "YuniQiblaiGeomancerTrailsideKit", roots, all_mats,
        "Krator build_cluster1_stations_and_trailside.py#trailside",
    )
    gjson = assert_glb_100pct_pbr(out_path)
    all_node_names = [n.get("name", "") for n in gjson["nodes"]]
    assert len(all_node_names) == len(set(all_node_names)), f"Duplicate node names in trailside kit: {all_node_names}"

    # Verify Compass Hills roots use 0.00 ferrous iron/steel materials!
    nodes_g = gjson["nodes"]
    meshes_g = gjson["meshes"]
    mats_g = gjson["materials"]
    for rn_i in gjson["scenes"][0]["nodes"]:
        rn = nodes_g[rn_i]
        if rn["name"].startswith("Compass_"):
            for ci in rn.get("children", []):
                cn = nodes_g[ci]
                if "Col-convcolonly" in cn["name"]:
                    continue
                if "mesh" in cn:
                    for pr in meshes_g[cn["mesh"]]["primitives"]:
                        mnm = mats_g[pr["material"]]["name"]
                        assert mnm.startswith("mat_ch_"), f"{rn['name']} used non-Compass-Hills material {mnm}!"

    return {
        "path": out_path.relative_to(REPO_ROOT).as_posix(),
        "roots": len(stats),
        "tris": tot_tris,
        "kb": round(tot_bytes / 1024.0, 1),
        "stats": [(nm, tr, [round(float(x), 3) for x in (mx - mn)], round(float(mn[1]), 5)) for nm, tr, mn, mx in stats],
    }


# ==============================================================================
# 6. BUILD ARTICULATED CARAVAN TRAILER `locus_naphtha_tank_wagon`
#    `godot/data/vehicles/cluster1_wagons.glb` (1.75 m W x 3.90 m L x 2.15 m H)
# ==============================================================================

def _add_spoked_wheel(mb: MultiMatMeshBuilder, radius: float, width: float, n_spokes: int) -> None:
    mb.add_torus("oiled_steel", radius - 0.032, 0.032, n_maj=20, n_min=6, axis="x")
    mb.add_torus("timber_heavy", radius - 0.068, 0.036, n_maj=20, n_min=6, axis="x")
    mb.add_cylinder("brass_machined", 0.11, 0.11, width * 1.45, n_seg=12, axis="x")
    for k in range(n_spokes):
        a = k * TAU / n_spokes
        mb.add_tube_between("hardwood_oiled", (0.0, 0.0, 0.0), (0.0, (radius - 0.06) * math.cos(a), (radius - 0.06) * math.sin(a)), 0.022, 0.016, n_seg=6)


def build_locus_naphtha_tank_wagon(gen_mats: Dict[str, PBRMatSpec]) -> Dict[str, Any]:
    # Note: CaravanSpawner expects scenes[0].nodes = [root_idx] where root.name == "locus_naphtha_tank_wagon",
    # child `Pivot_Wheel_FL/FR/RL/RR`, `DraftHitch` / `HitchSocket`, `*-convcolonly`, and `roll_road_loop`!
    rig = AnimatedRigScene("locus_naphtha_tank_wagon", gen_mats)
    body = rig.new_mesh("TankWagonBody")

    # Timber chassis frame, notched tank cradles & axles (x in [-0.875, +0.875], z in [-1.95, +1.95], y apex = 2.15 m)
    for sx in (-0.48, 0.48):
        body.add_box("timber_heavy", (0.10, 0.12, 2.85), center=(sx, 0.72, -0.32))
    for cz in (-1.28, -0.32, 0.64):
        body.add_box("hardwood_oiled", (1.24, 0.24, 0.14), center=(0.0, 0.86, cz))
    body.add_cylinder("oiled_steel", 0.048, 0.048, 1.66, n_seg=10, axis="x", center=(0.0, 0.50, +0.82))
    body.add_cylinder("oiled_steel", 0.054, 0.054, 1.70, n_seg=10, axis="x", center=(0.0, 0.58, -1.08))

    # Riveted horizontal cylindrical Locus naphtha tank (r = 0.56 m, z = -1.68..+1.02) + 4 brass/steel tension bands
    body.add_lathe("olive_tank_plate", [
        (0.0, -1.72), (0.48, -1.66), (0.56, -1.48), (0.56, +0.84), (0.48, +1.02), (0.0, +1.08),
    ], n_seg=22, axis="z", offset=(0.0, 1.40, 0.0))
    for bz in (-1.28, -0.58, 0.12, 0.74):
        body.add_torus("brass_machined", 0.568, 0.018, n_maj=22, n_min=6, axis="z", offset=(0.0, 1.40, bz))
    # Expansion vapor dome & brass flame-arrestor vent reaching y = 2.15 m!
    body.add_cylinder("ochre_rig_paint", 0.22, 0.20, 0.20, n_seg=16, center=(0.0, 2.00, -0.24))
    body.add_cylinder("brass_machined", 0.10, 0.08, 0.10, n_seg=12, center=(0.0, 2.12, -0.24))
    # Rear brass decanting spigot manifold (-Z) + anti-static copper grounding chain + side Yuni stencil plates
    body.add_cylinder("brass_machined", 0.065, 0.055, 0.26, n_seg=10, axis="z", center=(0.0, 1.12, -1.80))
    body.add_box("ochre_rig_paint", (0.24, 0.05, 0.05), center=(0.0, 1.24, -1.88))
    body.add_tube_between("copper_coil", (0.22, 0.68, -1.55), (0.26, 0.08, -1.68), 0.016, n_seg=6)
    for sx_s, ry_s in ((-0.58, -0.5 * math.pi), (+0.58, +0.5 * math.pi)):
        body.add_quad_panel("stencil_univ_04", 0.92, 0.34, center=(sx_s, 1.42, -0.32), rot=rot_y(ry_s))
    # Forward Camel/Draft drawbar tongue reaching z = +1.95 m
    for sx_t in (-0.32, 0.32):
        body.add_tube_between("timber_heavy", (sx_t, 0.68, 0.85), (0.0, 0.78, 1.92), 0.046, 0.036, n_seg=8)
    body.add_cylinder("hardwood_oiled", 0.038, 0.038, 0.88, n_seg=8, axis="x", center=(0.0, 0.78, 1.88))
    rig.add_visual("TankWagonChassis", body)

    # 4 Articulated Spoked Wheels grounded at y = 0.000 m
    for wname, wx, wy, wz, wrad, wspk in (
        ("Pivot_Wheel_FL", +0.81, 0.50, +0.82, 0.50, 10),
        ("Pivot_Wheel_FR", -0.81, 0.50, +0.82, 0.50, 10),
        ("Pivot_Wheel_RL", +0.83, 0.58, -1.08, 0.58, 12),
        ("Pivot_Wheel_RR", -0.83, 0.58, -1.08, 0.58, 12),
    ):
        wm = rig.new_mesh(wname)
        _add_spoked_wheel(wm, radius=wrad, width=0.085, n_spokes=wspk)
        rig.add_visual(wname, wm, translation=(wx, wy, wz))

    rig.add_collider_box("locus_naphtha_tank_wagon_Col-convcolonly", (1.62, 1.95, 3.45), y0=0.10, cz=-0.12)
    rig.add_empty("DraftHitch", translation=(0.0, 0.78, 1.92), extras={"hitch": "caravan_team"})
    rig.add_empty("HitchSocket", translation=(0.0, 0.78, 1.92), extras={"hitch": "caravan_team"})

    def _roll_pose(u: float) -> PoseDict:
        a = TAU * u
        q = _quat_axis_angle((1.0, 0.0, 0.0), a)
        return {
            "Pivot_Wheel_FL": (None, q),
            "Pivot_Wheel_FR": (None, q),
            "Pivot_Wheel_RL": (None, q),
            "Pivot_Wheel_RR": (None, q),
        }

    rig.add_clip("roll_road_loop", 1.8, 25, True, _roll_pose)
    return rig.export_glb(OUT_VEHICLES / "cluster1_wagons.glb", (1.75, 3.90, 2.15), ["roll_road_loop"])


# ==============================================================================
# 7. MAIN ENTRYPOINT
# ==============================================================================

def main() -> None:
    print("=== Building Cluster 1B/1C: 8 Hero Stations, 10 Trailside Setpieces & Locus Naphtha Tank-Wagon ===")
    gen_mats = build_general_mat_specs()
    ch_mats = build_compass_zero_iron_mat_specs()
    merged_mats = {**gen_mats, **ch_mats}

    st_res = build_8_hero_stations(gen_mats, ch_mats)
    print("\n[Hero Stations (8)]")
    for r in st_res:
        print(f"  [OK] {r['path']:62s} | {r['tris']:4d} tris | WDH={r['wdh']} m | min_y={r['min_y']:+.5f} | {r['kb']:6.1f} KB")

    ts_res = build_10_trailside_setpieces(merged_mats)
    print(f"\n[Trailside Kit (10 roots)] {ts_res['path']} ({ts_res['tris']} tris, {ts_res['kb']} KB)")
    for nm, tr, wdh, my in ts_res["stats"]:
        print(f"  [OK] {nm:42s} | {tr:4d} tris | WDH={wdh} m | min_y={my:+.5f}")

    wg_res = build_locus_naphtha_tank_wagon(gen_mats)
    print(f"\n[Caravan Tank-Wagon] {wg_res['path']} | {wg_res['tris']} tris | WDH={wg_res['wdh']} m | min_y={wg_res['min_y']:+.5f} | {wg_res['kb']} KB")
    print("\n[SUCCESS] All 10 Cluster 1B/1C .glb files built and verified 100% PBR + zero-iron Compass Hills!")


if __name__ == "__main__":
    main()
