#!/usr/bin/env python3
"""The Bus Wizard (`pc_bus_wizard`): a recruitable PC in Hook. He lives in a post-apoc bus house in the Stacks and claims
magical powers; he may be completely crazy. Built from the owner's four-view reference sheet (2026-12-02).

Run from this folder:  python heroes_bus_wizard_native.py   (writes out/z_heroes_bus_wizard_manifest.json)
  BWZ_ONLY=head,torso,legs,feet   build only those pieces      BWZ_SEXES=m,f   which bodies (m by default)

The reference, measured (front, side, side, back; 830 px from the soles to the top of the head-wrap; the body is
1.786 m, so 1 px ~ 2.23 mm; heights in metres from the floor on the male body; the sheet's head is drawn about a
quarter larger than the body's, so the head's pieces are placed from the body's own head landmarks, not from these):
  - Coat: deep royal navy (#26306a lit, #1e274d shaded), open at the front from the collar down, the gap ~9 cm at
    the waist widening to ~20 cm at the hem (a constant ~0.6 rad of the circle); hem at 0.34 (mid-calf), 0.66 m wide
    and 0.42 m deep at the hem; a 5.5 cm knotwork border at the hem and a 2.7 cm one up each front edge, both between
    gold rails; gold embroidery: stars (4- and 8-pointed), crescent moons and constellation lines; on the back a column
    of stars down the centre, a crescent at mid-back and arcs over the hem.
  - Sleeves: bell (angel) sleeves, wide from the elbow, their lower edge hanging to ~0.87 in the A-pose (some 20 cm
    below the wrist), with a gold border at the opening and stars and crescents on the outside.
  - Collar: a padded cream shawl (#e4d6bd) over the shoulders, out to x = +-0.245, its points a V at 1.23 in front and
    at 1.32 behind, a gold rolled edge and gold scrollwork, red six-pointed stars (#b5262b) set round it with a large
    one at each point; a stand behind the neck rising ~7 cm (to ~1.60), down to nothing in front (the beard is there).
  - Under-robe: light periwinkle (#8e99c9), seen in the coat's front gap from the collar point down and as a band
    13 cm deep below the coat's hem (its hem at 0.21), with a gold-railed band of small stars at the hem.
  - Apron: a long periwinkle panel from the belt to a point at 0.335 (the coat's hem), 7 cm wide, a gold line down
    its centre, a large gold eight-pointed starburst at ~0.60, a gold edge.
  - Belts: two dark brown leather belts at the waist (1.12), the upper with a square brass buckle 6.7 cm across, the
    lower slanting down to the figure's right; two pouches: a large one (14 x 18 cm) at x = -0.16 (the figure's right,
    the viewer's left) and a smaller one (10 x 15 cm) at x = +0.18, flaps and brass studs.
  - Boots: worn brown leather, up to ~0.32, a fold at the top.
  - Head: a close wound turban of its own (not the legacy turban model: the owner, 2026-12-02, "do NOT use the
    original legacy turban"; then "wound turban"), blue with silver-white swirled stripes, broad winds crossing at the
    brow (just above the glasses), over a cap that shows at the crown and runs down to the nape; rectangular
    amber glasses in a heavy dark frame; a full, thick, curly black beard to the upper chest; a broad grin (the body
    kit's Grin expression, tools/bake_expressions.py).
"""
from __future__ import annotations

import math
import os
import sys
import time
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Sequence, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
if str(HERE) not in sys.path:
    sys.path.insert(0, str(HERE))

import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
import heroes_ogadei_jona_dawron_stefania_native as hog  # noqa: E402
from garments import core  # noqa: E402
from garments.core import Part, J, L, R, set_body, spine_at, first_hit, smooth_push  # noqa: E402
from garments.paint import P  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402
from garments.types.torso import torso_tube  # noqa: E402
from garments.types.limbs import limb_tube, skirt  # noqa: E402
from garments.types.footwear import boots, boot as footwear_boot  # noqa: E402
from garments.types.headgear import head_landmarks_exact  # noqa: E402
from garments.types.accoutrements import blob, rosette  # noqa: E402

CID = "islanders"          # Hook's Hukoa (PLAN.md: 35 % of the city): his people until the owner says otherwise

HEX = {
    "bwz_navy": "#18204a",
    "bwz_periwinkle": "#6370a6",
    "bwz_cream": "#e4d6bd",
    "bwz_star_red": "#b5262b",
    "bwz_gold": "#c9a24f",
    "bwz_belt": "#4b3428",
    "bwz_pouch": "#41291d",
    "bwz_brass": "#b08d4a",
    "bwz_boot": "#503a2e",
    "bwz_sole": "#2a2220",
    "bwz_wrap": "#33448f",
    "bwz_silver": "#cfd2dc",
    "bwz_frame": "#2b211c",
    "bwz_lens": "#c98a3c",
    "bwz_beard": "#1a1411",
    "bwz_trouser": "#2a2623",
    "bwz_boot_cuff": "#5a4334",
}


# ===========================================================================================================
# 1. TEXTURE PAINTING: fabric grain tinted to a colour, and gold embroidery drawn in metres on a part's own grid
# ===========================================================================================================

def _srgb_lin(hx: str) -> np.ndarray:
    return hog.lin_c(hx)


_ALB_CACHE: Dict[str, Optional[np.ndarray]] = {}


def _fabric_lum(lib_id: str, size: int = 256) -> np.ndarray:
    """The library set's albedo as a luminance map around 1.0 (the weave's light and dark), or flat if missing."""
    if lib_id not in _ALB_CACHE:
        p = lib.lfs_real(gnat.LIBRARY_ROOT / lib_id / "albedo.jpg") or lib.lfs_real(gnat.LIBRARY_ROOT / lib_id / "albedo.png")
        if p is None:
            _ALB_CACHE[lib_id] = None
        else:
            a = np.asarray(Image.open(p).convert("L").resize((size, size), Image.LANCZOS), dtype=np.float32) / 255.0
            _ALB_CACHE[lib_id] = a / max(float(a.mean()), 1e-3)
    a = _ALB_CACHE[lib_id]
    return a if a is not None else np.ones((size, size), np.float32)


class GridMetric:
    """A part's grid measured in metres: texel (u, v) -> x across (around) and y down, so shapes drawn there keep
    their proportions on the cloth. u runs across the columns (a closed grid's seam column repeated), v down the rows
    (core.py's atlas: v linear in the row index, a 1.5-texel pad top and bottom)."""

    def __init__(self, Pg: np.ndarray, closed: bool):
        R_ = Pg.shape[0]
        Q = np.concatenate([Pg, Pg[:, :1]], axis=1) if closed else Pg
        seg_u = np.linalg.norm(np.diff(Q, axis=1), axis=2)
        self.row_w = seg_u.sum(axis=1)
        seg_v = np.linalg.norm(np.diff(Pg, axis=0), axis=2).mean(axis=1)
        self.row_y = np.concatenate([[0.0], np.cumsum(seg_v)])
        self.row_z = Pg[:, :, 2].mean(axis=1)
        self.R = R_

    def coords(self, sh_h: int, W: int) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
        pad = 1.5 / max(sh_h, 1)
        v = np.clip((np.arange(sh_h, dtype=np.float32) + 0.5) / sh_h, 0.0, 1.0)
        v = np.clip((v - pad) / max(1.0 - 2.0 * pad, 1e-3), 0.0, 1.0)
        rf = v * (self.R - 1)
        r0 = np.clip(np.floor(rf).astype(int), 0, self.R - 2)
        t = rf - r0
        u = (np.arange(W, dtype=np.float32) + 0.5) / W
        y = (self.row_y[r0] * (1 - t) + self.row_y[r0 + 1] * t)[:, None] * np.ones((1, W))
        w_row = (self.row_w[r0] * (1 - t) + self.row_w[r0 + 1] * t)[:, None]
        z = (self.row_z[r0] * (1 - t) + self.row_z[r0 + 1] * t)[:, None] * np.ones((1, W))
        x = u[None, :] * w_row
        return x, y, z, w_row * np.ones((1, W))


def _ss(e0, e1, x):
    t = np.clip((x - e0) / np.maximum(e1 - e0, 1e-9), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def star_mask(x, y, cx, cy, R_, r_, n=5, rot=0.0, aa=0.0025):
    dx, dy = x - cx, y - cy
    rho = np.hypot(dx, dy)
    th = np.arctan2(dx, -dy) - rot
    t = (th * n / (2.0 * math.pi)) % 1.0
    d = np.minimum(t, 1.0 - t) * 2.0
    rad = R_ * (1.0 - d) + r_ * d
    return 1.0 - _ss(rad - aa, rad + aa, rho)


def disc_mask(x, y, cx, cy, r_, aa=0.0025):
    return 1.0 - _ss(r_ - aa, r_ + aa, np.hypot(x - cx, y - cy))


def crescent_mask(x, y, cx, cy, r_, aa=0.0025, off=0.38, rot=0.6):
    a = disc_mask(x, y, cx, cy, r_, aa)
    b = disc_mask(x, y, cx + off * r_ * math.cos(rot), cy - off * r_ * math.sin(rot), r_ * 0.86, aa)
    return np.clip(a - b, 0.0, 1.0)


def seg_mask(x, y, x0, y0, x1, y1, w, aa=0.0018):
    px, py = x - x0, y - y0
    vx, vy = x1 - x0, y1 - y0
    L2 = np.maximum(vx * vx + vy * vy, 1e-12)
    t = np.clip((px * vx + py * vy) / L2, 0.0, 1.0)
    d = np.hypot(px - t * vx, py - t * vy)
    return 1.0 - _ss(w * 0.5 - aa, w * 0.5 + aa, d)


def arc_mask(x, y, cx, cy, r_, w, a0, a1, aa=0.0018):
    """A circle's arc (angles from straight up, clockwise) of width w."""
    rho = np.hypot(x - cx, y - cy)
    th = np.arctan2(x - cx, -(y - cy))
    inside = (th >= a0) & (th <= a1)
    return np.where(inside, 1.0 - _ss(w * 0.5 - aa, w * 0.5 + aa, np.abs(rho - r_)), 0.0)


def braid_mask(x, y, y0, y1, period=0.028, w=0.0024, aa=0.0015):
    """Two gold rails at y0 and y1 and an interlace between them (a knotwork border); x runs along the border."""
    h = (y1 - y0)
    mid = 0.5 * (y0 + y1)
    amp = 0.30 * h
    k = 2.0 * math.pi / period
    s1 = mid + amp * np.sin(k * x)
    s2 = mid - amp * np.sin(k * x)
    m = np.maximum(1.0 - _ss(w * 0.5 - aa, w * 0.5 + aa, np.abs(y - s1)), 1.0 - _ss(w * 0.5 - aa, w * 0.5 + aa, np.abs(y - s2)))
    loops = 1.0 - _ss(0.0018, 0.0034, np.abs(np.hypot(((x % period) - 0.5 * period), (y - mid)) - 0.18 * h))
    band = (y > y0) & (y < y1)
    rails = np.maximum(1.0 - _ss(0.0012, 0.0026, np.abs(y - y0)), 1.0 - _ss(0.0012, 0.0026, np.abs(y - y1)))
    return np.maximum(np.where(band, np.maximum(m, 0.7 * loops), 0.0), rails)


def paint_fabric(sh_h: int, W: int, metric: GridMetric, base_hex: str, lib_id: str, rough: float,
                 motif_fn: Optional[Callable[..., List[Tuple[str, np.ndarray, str]]]] = None,
                 tex_m: float = 0.11, weave_k: float = 0.22, normal_strength: float = 3.0, normal_blend: float = 0.80) -> Dict[str, Any]:
    """The fabric's weave (its albedo's light and dark, tiled every tex_m metres) under a base colour, with the
    motifs on top: [(hex, mask, 'gold' | 'color')]. The fabric's normal map stays (the atlas made it); this sets the
    albedo, roughness, metal and a height for the embroidery's relief."""
    x, y, z, wrow = metric.coords(sh_h, W)
    lum = _fabric_lum(lib_id)
    n_t = lum.shape[0]
    ix = (np.floor(x / tex_m * n_t).astype(int)) % n_t
    iy = (np.floor(y / tex_m * n_t).astype(int)) % n_t
    weave = lum[iy, ix]
    base = _srgb_lin(base_hex)
    alb = base[None, None, :] * (1.0 + weave_k * (weave[..., None] - 1.0))
    hgt = 0.45 + 0.05 * (weave - 1.0)
    rgh = np.full((sh_h, W), rough, np.float32)
    met = np.zeros((sh_h, W), np.float32)
    ao = np.ones((sh_h, W), np.float32)
    if motif_fn is not None:
        for col_hex, mask, kind in motif_fn(x, y, z, wrow):
            m = np.clip(mask, 0.0, 1.0)[..., None]
            c = _srgb_lin(col_hex)
            if kind == "gold":
                thread = 0.85 + 0.15 * np.sin((x + y) * 900.0)[..., None]
                alb = alb * (1.0 - m) + (c * thread) * m
                hgt = np.maximum(hgt, 0.45 + 0.40 * m[..., 0])
                rgh = rgh * (1.0 - m[..., 0]) + 0.34 * m[..., 0]
                met = np.maximum(met, 0.72 * m[..., 0])
            else:
                alb = alb * (1.0 - m) + (c * (1.0 + 0.10 * (weave[..., None] - 1.0))) * m
                hgt = np.maximum(hgt, 0.45 + 0.32 * m[..., 0])
                rgh = rgh * (1.0 - m[..., 0]) + 0.62 * m[..., 0]
    return {"albedo_lin": np.clip(alb, 0.0, 1.0).astype(np.float32), "roughness": rgh.astype(np.float32),
            "metallic": met.astype(np.float32), "height": np.clip(hgt, 0.0, 1.0).astype(np.float32),
            "ao": ao.astype(np.float32), "normal_strength": normal_strength, "normal_blend": normal_blend}


# ===========================================================================================================
# 2. GEOMETRY HELPERS
# ===========================================================================================================

def _outward(p: np.ndarray) -> np.ndarray:
    c = spine_at(float(min(p[2], core.TOP)))
    d = np.array([p[0] - c[0], p[1] - c[1], 0.0])
    n = float(np.linalg.norm(d))
    return d / n if n > 1e-6 else np.array([0.0, -1.0, 0.0])


def box_part(name: str, center: np.ndarray, size: Tuple[float, float, float], fwd: np.ndarray, paint: Any,
             rows: int = 8, cols: int = 20, round_r: float = 0.012, rigid_joint: Optional[str] = "Hips",
             role: str = "band") -> Part:
    """A closed rounded box (a pouch's body): rows from top to bottom, the top and bottom rows drawn in to caps.
    size = (width across, height, depth along fwd)."""
    w, h, d = size
    fwd = np.asarray(fwd, float)
    fwd = fwd / np.linalg.norm(fwd)
    side = np.cross(np.array([0.0, 0.0, 1.0]), fwd)
    side /= np.linalg.norm(side)
    up = np.array([0.0, 0.0, 1.0])
    ang = np.linspace(0.0, 2.0 * math.pi, cols, endpoint=False)
    hw, hd = 0.5 * w - round_r, 0.5 * d - round_r
    ring = []
    for a in ang:
        ca, sa = math.cos(a), math.sin(a)
        ring.append((math.copysign(hw, ca) + round_r * ca, math.copysign(hd, sa) + round_r * sa))
    ring = np.array(ring)
    zs = np.linspace(0.5 * h, -0.5 * h, rows)
    Q = np.zeros((rows + 2, cols, 3))
    for i, zz in enumerate(zs):
        bulge = 1.0 + 0.06 * math.sin(math.pi * i / max(rows - 1, 1))
        Q[i + 1] = center[None, :] + side[None, :] * ring[:, :1] * bulge + fwd[None, :] * ring[:, 1:2] * bulge + up[None, :] * zz
    Q[0] = center + up * (0.5 * h + 0.002) + (Q[1] - Q[1].mean(axis=0)) * 0.15
    Q[-1] = center - up * (0.5 * h + 0.002) + (Q[-2] - Q[-2].mean(axis=0)) * 0.15
    pt = Part(name, Q, True, ["body"] * (rows + 2), paint, rigid_joint=rigid_joint, role=role)
    pt.no_conform = True
    return pt


def ring_tube(name: str, loop: np.ndarray, r_: float, paint: Any, n: int = 8, rigid_joint: Optional[str] = None,
              closed_loop: bool = True, role: str = "band", tex_len: Optional[float] = 0.03) -> Part:
    """A tube along a path (a rolled edge, piping, a frame's rim); a closed loop runs on past its first point.
    Its atlas share is that of a part tex_len long (the share reads lengths()[1], the path's length: a gold rim
    round a collar took a quarter of the torso's atlas); None keeps the path's own."""
    pts = np.asarray(loop, float)
    if closed_loop:
        pts = np.vstack([pts, pts[:1], pts[1:2] * 0.5 + pts[:1] * 0.5])
    Rn = len(pts)
    Q = np.zeros((Rn, n, 3))
    prev = None
    for i in range(Rn):
        t = pts[min(i + 1, Rn - 1)] - pts[max(i - 1, 0)]
        t /= max(float(np.linalg.norm(t)), 1e-9)
        ref = prev if prev is not None else (np.array([0.0, 0.0, 1.0]) if abs(t[2]) < 0.9 else np.array([1.0, 0.0, 0.0]))
        a = ref - t * float(ref.dot(t))
        a /= max(float(np.linalg.norm(a)), 1e-9)
        b = np.cross(t, a)
        prev = a
        for j in range(n):
            th = 2.0 * math.pi * j / n
            Q[i, j] = pts[i] + (a * math.cos(th) + b * math.sin(th)) * r_
    pt = Part(name, Q, True, ["body"] * Rn, paint, rigid_joint=rigid_joint, role=role)
    pt.no_conform = True
    if tex_len is not None:
        _r_t = pt.lengths()[0]
        pt.lengths = lambda: (_r_t, float(tex_len))
    return pt


def compile_piece(gid: str, label: str, slot: str, parts: Sequence[Any], covers_hair: bool = False,
                  covers_face: bool = False, legged: bool = False) -> Dict[str, Any]:
    """`heroes_ogadei...compile_hero_piece` without its clamp at the neck for parts marked `keep_high` (the collar's
    stand rises behind the neck by design)."""
    flat = gnat._flatten_parts(parts)
    if slot not in ("head", "back"):
        z_cap = float(core.TOP) - 0.010
        for pt in flat:
            if getattr(pt, "P", None) is not None and not getattr(pt, "keep_high", False):
                med = np.abs(pt.P[..., 0]) <= 0.115
                pt.P[..., 2] = np.where(med & (pt.P[..., 2] > z_cap), z_cap, pt.P[..., 2])
    hog._PRISTINE_PBR_CACHE.pop("last", None)
    ent = gnat.compile_godot_garment(gid=gid, label=label, slot=slot, parts=flat, culture=CID,
                                     covers_hair=covers_hair, covers_face=covers_face, legged=legged, open_torso=False)
    glb_p = hog.GODOT_CHAR_DIR / ent["glb"]
    hog.strip_non_head_bone_weights(glb_p, slot)
    hog.finalize_garment_glb_specs(glb_p, zero_metal=False, zero_red=False)
    return ent


# ===========================================================================================================
# 3. THE PIECES
# ===========================================================================================================

COAT_HEM = 0.34
UNDER_HEM = 0.21
GAP = 0.30                 # half the coat's front opening, radians


def build_coat(px: str) -> Part:
    p_coat = P("bwz_navy", 0.06, fabric="cloth.velvet")
    coat = torso_tube(f"{px}_star_coat", core.TOP - 0.010, COAT_HEM, ease=0.024, paint=p_coat, n=60,
                      arc=(math.pi + GAP, 3.0 * math.pi - GAP), flare=0.16)
    if isinstance(coat, list):
        coat = coat[0]
    _r_k, _c_k = coat.lengths()
    coat.lengths = lambda: (_r_k, 2.5 * _c_k)
    met = GridMetric(coat.P, False)
    hem_y = float(met.row_y[-1])

    def motifs(x, y, z, wrow):
        g = np.zeros_like(x)
        # the front edges' border: rails and a knot braid up each edge (x measured in from each edge)
        for edge_x in (x, wrow - x):
            band = 1.0 - _ss(0.030, 0.032, edge_x)
            g = np.maximum(g, braid_mask(y, edge_x, 0.004, 0.028, period=0.024) * band)
        # the hem's border
        g = np.maximum(g, braid_mask(x, hem_y - y, 0.008, 0.056, period=0.034))
        g = np.maximum(g, 1.0 - _ss(0.0012, 0.0026, np.abs((hem_y - y) - 0.064)))
        # back centre (half the row's width): a line of stars, a starburst, a crescent, arcs over the hem
        bx = 0.5 * wrow
        for zz, R_ in ((1.05, 0.016), (0.92, 0.012), (0.80, 0.014), (0.62, 0.010), (0.55, 0.013)):
            g = np.maximum(g, star_mask(x, -z, bx, -zz, R_, R_ * 0.32, n=4))
        g = np.maximum(g, star_mask(x, -z, bx, -0.98, 0.050, 0.010, n=8))
        g = np.maximum(g, star_mask(x, -z, bx, -0.98, 0.030, 0.008, n=4, rot=math.pi / 4))
        g = np.maximum(g, seg_mask(x, -z, bx, -1.20, bx, -0.40, 0.0022))
        g = np.maximum(g, crescent_mask(x, -z, bx, -0.70, 0.032))
        for r_arc in (0.16, 0.21):
            g = np.maximum(g, arc_mask(x, -z, bx, -0.30, r_arc, 0.0024, -1.25, 1.25))
        # each front panel: a crescent, a scatter of stars and constellation lines (x in from each front edge)
        for side_x, sgn in ((x, 1.0), (wrow - x, -1.0)):
            g = np.maximum(g, crescent_mask(side_x, -z, 0.12, -0.62, 0.028, rot=0.6 if sgn > 0 else 2.5))
            pts = [(0.07, 0.95), (0.15, 0.86), (0.11, 0.74), (0.19, 0.55), (0.09, 0.47), (0.16, 0.40)]
            for (sx, sz) in pts:
                g = np.maximum(g, star_mask(side_x, -z, sx, -sz, 0.011, 0.003, n=4))
            for (ax_, az_), (bx_, bz_) in zip(pts[:-1], pts[1:]):
                g = np.maximum(g, 0.85 * seg_mask(side_x, -z, ax_, -az_, bx_, -bz_, 0.0015))
            g = np.maximum(g, seg_mask(side_x, -z, 0.04, -1.10, 0.24, -0.80, 0.0018))
        # the sides: a few small stars
        for fx, zz in ((0.30, 0.90), (0.36, 0.66), (0.64, 0.80), (0.70, 0.58), (0.24, 0.48), (0.76, 0.44)):
            g = np.maximum(g, star_mask(x, -z, fx * wrow, -zz, 0.008, 0.0025, n=4))
        return [("#c9a24f", g, "gold")]

    coat.custom_pbr_fn = lambda sh_h, W: paint_fabric(sh_h, W, met, "#18204a", "cloth.velvet", 0.70, motifs, tex_m=0.09)
    return coat


def build_sleeves(px: str) -> List[Part]:
    p_slv = P("bwz_navy", 0.06, fabric="cloth.velvet")
    out = []
    for s in (L, R):
        a, e, h = J(s + "Arm"), J(s + "ForeArm"), J(s + "Hand")
        path = [a, e, h - (h - e) * 0.02]
        sl = limb_tube(f"{px}_bell_sleeve_{s[0]}", None, None, 0.022, p_slv, n=28, rows=14, ease_end=0.105,
                       start_back=0.048, path=path, bvh=core.BVH_A, rmax=0.30, role="sleeve", side=s[0], wide=True)
        Rn = sl.P.shape[0]
        for i in range(Rn):
            t = i / float(Rn - 1)
            sag = 0.17 * float(_ss(0.42, 1.0, np.array(t)))
            c = sl.P[i].mean(axis=0)
            for j in range(sl.P.shape[1]):
                off = sl.P[i, j] - c
                lo = max(0.0, -off[2] / max(float(np.linalg.norm(off)), 1e-6))
                sl.P[i, j, 2] -= sag * lo ** 1.3
        met = GridMetric(sl.P, True)
        ylen = float(met.row_y[-1])

        def motifs(x, y, z, wrow, ylen=ylen):
            g = braid_mask(x, ylen - y, 0.006, 0.040, period=0.026)
            g = np.maximum(g, 1.0 - _ss(0.0012, 0.0026, np.abs((ylen - y) - 0.050)))
            for (fx, fy, R_) in ((0.20, 0.30, 0.011), (0.32, 0.45, 0.009), (0.24, 0.62, 0.012), (0.70, 0.40, 0.010), (0.78, 0.58, 0.011), (0.55, 0.25, 0.008)):
                g = np.maximum(g, star_mask(x, y, fx * wrow, fy * ylen, R_, R_ * 0.3, n=4))
            g = np.maximum(g, crescent_mask(x, y, 0.27 * wrow, 0.78 * ylen - 0.02, 0.022))
            g = np.maximum(g, crescent_mask(x, y, 0.73 * wrow, 0.78 * ylen - 0.02, 0.022, rot=2.5))
            g = np.maximum(g, seg_mask(x, y, 0.20 * wrow, 0.30 * ylen, 0.24 * wrow, 0.62 * ylen, 0.0016))
            g = np.maximum(g, seg_mask(x, y, 0.70 * wrow, 0.40 * ylen, 0.78 * wrow, 0.58 * ylen, 0.0016))
            return [("#c9a24f", g, "gold")]

        sl.custom_pbr_fn = (lambda m, f: (lambda sh_h, W: paint_fabric(sh_h, W, m, "#18204a", "cloth.velvet", 0.70, f, tex_m=0.09)))(met, motifs)
        out.append(sl)
    return out


def push_over(Q: np.ndarray, host_pts: np.ndarray, clr: float, rows: Sequence[int]) -> np.ndarray:
    """Each point of the given rows moved out from the trunk's axis until it lies `clr` outside every host point
    near its bearing (a cone of 0.38 rad round its way out): a collar laid over the coat it is worn over."""
    from scipy.spatial import cKDTree
    tree = cKDTree(host_pts)
    Q = Q.copy()
    for r in rows:
        for c in range(Q.shape[1]):
            p = Q[r, c]
            c2 = spine_at(float(min(p[2], core.TOP)))
            ref = np.array([c2[0], c2[1], min(float(p[2]), float(core.SHOULDER) - 0.024)])
            v = p - ref
            L_ = float(np.linalg.norm(v))
            if L_ < 1e-6:
                continue
            u = v / L_
            idx = tree.query_ball_point(p, 0.10)
            if not idx:
                continue
            nb = host_pts[idx] - ref
            nl = np.linalg.norm(nb, axis=1)
            ok = (nb @ u) / np.maximum(nl, 1e-6) >= math.cos(0.38)
            if ok.any():
                need = float((nb[ok] @ u).max()) + clr
                if need > L_:
                    Q[r, c] = ref + u * need
    return Q


def _smooth_closed_grid(Q: np.ndarray, row_start: int, iters: int = 3, alpha: float = 0.40) -> np.ndarray:
    """Gentle Laplacian smoothing along columns (closed) and interior rows to remove push_over kinks."""
    Q = Q.copy()
    R_ = Q.shape[0]
    for _ in range(iters):
        Qn = Q.copy()
        for r in range(row_start, R_):
            prev_c = np.roll(Q[r], 1, axis=0)
            next_c = np.roll(Q[r], -1, axis=0)
            avg_c = 0.5 * (prev_c + next_c)
            if row_start < r < R_ - 1:
                avg_r = 0.5 * (Q[r - 1] + Q[r + 1])
                avg = 0.65 * avg_c + 0.35 * avg_r
            else:
                avg = avg_c
            Qn[r] = Q[r] * (1.0 - alpha) + avg * alpha
        Q = Qn
    return Q


def _push_band_over(P: np.ndarray, host_pts: np.ndarray, clr: float) -> np.ndarray:
    """Push a waist belt grid radially outward from spine_at(z) to clear every nearby host point by `clr`."""
    from scipy.spatial import cKDTree
    tree = cKDTree(host_pts)
    Q = P.copy()
    for r in range(Q.shape[0]):
        for c in range(Q.shape[1]):
            p = Q[r, c]
            c2 = spine_at(float(min(max(p[2], 0.1), core.TOP)))
            ref = np.array([c2[0], c2[1], float(p[2])])
            v = p - ref
            L_ = float(np.linalg.norm(v))
            if L_ < 1e-6:
                continue
            u = v / L_
            idx = tree.query_ball_point(p, 0.09)
            if not idx:
                continue
            nb = host_pts[idx]
            # Filter to points within +/- 2.8cm vertically of this belt vertex
            dz = np.abs(nb[:, 2] - p[2])
            nb = nb[dz <= 0.028]
            if not len(nb):
                continue
            rel = nb - ref
            rel[:, 2] = 0.0
            nl = np.linalg.norm(rel, axis=1)
            ok = (rel @ u) / np.maximum(nl, 1e-6) >= math.cos(0.32)
            if ok.any():
                need = float((rel[ok] @ u).max()) + clr
                if need > L_:
                    Q[r, c] = ref + u * need
    return _smooth_closed_grid(Q, 0, iters=2, alpha=0.35)


def build_collar(px: str, hosts: Sequence[Part] = ()) -> List[Part]:
    """The cream shawl collar: a closed ring of rows from a stand behind the neck, down the neck line, out over the
    shoulders to a V in front and behind; pushed off the body by its padding, and out over the coat and sleeves."""
    p_cream = P("bwz_cream", 0.05, fabric="cloth.weave.plain")
    p_gold = P("bwz_gold", 0.02, fabric="metal.gold")
    C = 72
    phis = np.linspace(0.0, 2.0 * math.pi, C, endpoint=False)   # 0 back (+y), pi/2 left (+x), pi front (-y)
    z_neck = float(core.TOP) - 0.012
    k_s = float(core.SHOULDER) / 1.428
    # (the sheet: a V shawl whose straight edges run from the top of each shoulder to the points; not a bib: its
    # corners sit on the shoulders' tops, inside the deltoids, and it does not lap over the sleeves)
    x_out, z_sh = 0.200 * k_s, float(core.SHOULDER) + 0.046
    zf, zb = 1.18 * k_s, 1.27 * k_s        # (the push and the padding lift the points ~5 cm: 1.23 and 1.32 measured)
    neck, outer = [], []
    for ph in phis:
        d = np.array([math.sin(ph), math.cos(ph), 0.0])
        c = spine_at(z_neck)
        hit = first_hit(np.array([c[0], c[1], z_neck]), d, maxd=0.3, bvh=core.BVH_T)
        r_n = (float(hit) if hit is not None else 0.065) + 0.010
        neck.append(np.array([c[0], c[1], z_neck]) + d * r_n)
        xo = x_out * math.sin(ph)
        zt = zf if math.cos(ph) < 0.0 else zb
        frac = min(1.0, abs(xo) / x_out)
        zo = zt + (z_sh - zt) * frac
        c2 = spine_at(min(zo, float(core.TOP)))
        hit2 = first_hit(np.array([c2[0], c2[1], zo]), d, maxd=0.45, bvh=core.BVH_T)
        p_o = np.array([c2[0], c2[1], zo]) + d * (float(hit2) if hit2 is not None else 0.14)
        if abs(xo) > abs(p_o[0]):
            p_o[0] = xo
        outer.append(p_o)
    neck, outer = np.array(neck), np.array(outer)
    stand_h = np.array([0.072 * max(0.0, math.cos(ph)) ** 0.8 + 0.012 * abs(math.sin(ph)) for ph in phis])
    rows = []
    for f in (1.0, 0.55, 0.0):
        rows.append(neck + np.column_stack([np.zeros(C), np.zeros(C), stand_h * f]) + np.array([_outward(p) for p in neck]) * (0.004 * f))
    n_sh = 11
    for k in range(1, n_sh + 1):
        s = k / float(n_sh)
        pts = neck * (1.0 - s) + outer * s
        pts = pts + np.array([_outward(p) for p in pts]) * (0.012 * math.sin(math.pi * s)) + np.array([0.0, 0.0, 0.008 * math.sin(math.pi * s)])
        rows.append(pts)
    Q = np.array(rows)
    eases = np.array([0.016 + 0.002 * math.sin(math.pi * k / n_sh) for k in range(1, n_sh + 1)])
    Q[3:] = smooth_push(Q[3:], True, 0.016, iters=3, rows_ease=eases, bvh=core.BVH)
    host_pts = lib.dense_surface_pts(list(hosts)) if hosts else None
    if host_pts is not None and len(host_pts):
        host_pts = host_pts[host_pts[:, 2] > float(core.WAIST)]
        Q = push_over(Q, host_pts, 0.018, range(1, len(Q)))
        Q = _smooth_closed_grid(Q, 3, iters=3, alpha=0.42)
        Q = push_over(Q, host_pts, 0.017, range(1, len(Q)))
        Q = _smooth_closed_grid(Q, 3, iters=1, alpha=0.25)
    sh = Part(f"{px}_star_collar", Q, True, ["body"] * len(Q), p_cream, rigid_joint="Spine2", role="band")
    sh.no_conform = True
    sh.keep_high = True
    # four times the plain share of the torso atlas: the stars want ~1.5 mm texels, not 4 (the share reads lengths()[1])
    _r_c, _c_c = sh.lengths()
    sh.lengths = lambda: (_r_c, 4.0 * _c_c)
    met = GridMetric(Q, True)
    y_out = float(met.row_y[-1])
    y3 = float(met.row_y[3])

    def motifs(x, y, z, wrow):
        g = braid_mask(x, y_out - y, 0.004, 0.022, period=0.030, w=0.0018)
        g = np.maximum(g, 1.0 - _ss(0.0012, 0.0026, np.abs(y - float(met.row_y[2]) - 0.006)))
        red = np.zeros_like(x)
        specs = [(math.pi, 0.72, 0.034), (0.0, 0.58, 0.027), (2.0 * math.pi, 0.58, 0.027)]
        # the front: seven stars in one bent row along the collar's edge, the big one at the point (the owner)
        for dphi in (0.30, 0.62, 0.98):
            for sgn in (-1.0, 1.0):
                specs.append((math.pi + sgn * dphi, 0.64 - 0.02 * (dphi > 0.9), 0.026 if dphi < 0.9 else 0.024))
                specs.append(((sgn * dphi) % (2 * math.pi), 0.58, 0.024))
        # Project each star using a smooth local tangent frame + per-texel normal alignment check
        # so stars never smear or stretch across curved shoulder/back folds!
        sh_h_, W_ = x.shape
        xyz, _ = hog.sample_part_xyz_on_uv(sh, sh_h_, W_)
        Puv = np.concatenate([sh.P, sh.P[:, :1]], axis=1)
        Rn, Cn = Puv.shape[:2]
        below_stand = (np.linspace(0.0, Rn - 1.0, sh_h_)[:, None] >= 3.4).astype(np.float64)

        def at(ri: float, cj: float) -> np.ndarray:
            ri = min(max(ri, 0.0), Rn - 1.001)
            cj = cj % (Cn - 1.0)
            i0, j0 = int(ri), int(cj)
            ti, tj = ri - i0, cj - j0
            r0 = Puv[i0, j0] * (1 - tj) + Puv[i0, j0 + 1] * tj
            r1 = Puv[i0 + 1, j0] * (1 - tj) + Puv[i0 + 1, j0 + 1] * tj
            return r0 * (1 - ti) + r1 * ti

        for phi, s, R_ in specs:
            ri = 3.0 + s * (Rn - 1 - 3.0)
            cj = (phi / (2 * math.pi)) * (Cn - 1)
            c3 = at(ri, cj)
            # Wider smooth finite differences (+/-1.5 cells) on the smoothed collar prevent local tilt
            tu = at(ri, cj + 1.5) - at(ri, cj - 1.5)
            tv = at(ri + 1.5, cj) - at(ri - 1.5, cj)
            nn = np.cross(tu, tv)
            nn /= max(float(np.linalg.norm(nn)), 1e-9)
            e1 = tu / max(float(np.linalg.norm(tu)), 1e-9)
            e2 = np.cross(nn, e1)
            if float(e2 @ tv) < 0.0:
                e2 = -e2
            d = xyz - c3
            uu, vv, ww = d @ e1, d @ e2, np.abs(d @ nn)
            dist3 = np.linalg.norm(d, axis=2)
            near = ((ww < 0.018) & (dist3 < R_ * 1.40)).astype(np.float64) * below_stand
            red = np.maximum(red, near * star_mask(uu, vv, 0.0, 0.0, R_, R_ * 0.46, n=6, aa=0.0012))
            ring = star_mask(uu, vv, 0.0, 0.0, R_ + 0.0035, (R_ + 0.0035) * 0.46, n=6, aa=0.0010) - star_mask(uu, vv, 0.0, 0.0, R_ + 0.0008, (R_ + 0.0008) * 0.46, n=6, aa=0.0010)
            g = np.maximum(g, near * np.clip(ring, 0.0, 1.0) * 0.9)
        return [("#c9a24f", g, "gold"), ("#b5262b", red, "color")]

    sh.custom_pbr_fn = lambda sh_h, W: paint_fabric(sh_h, W, met, "#e4d6bd", "cloth.weave.plain", 0.78, motifs, tex_m=0.05, weave_k=0.18, normal_strength=0.6, normal_blend=0.30)
    edge = ring_tube(f"{px}_collar_edge", Q[-1] + np.array([_outward(p) for p in Q[-1]]) * 0.0035, 0.0055, p_gold, n=8, rigid_joint="Spine2")
    edge.keep_high = True
    top = ring_tube(f"{px}_collar_stand_edge", Q[0] + np.array([_outward(p) for p in Q[0]]) * 0.0020, 0.0045, p_gold, n=8, rigid_joint="Spine2")
    top.keep_high = True
    return [sh, edge, top]


def build_placket(px: str) -> Part:
    """The under-robe's front, seen in the coat's gap between the collar's point and the belt."""
    p_per = P("bwz_periwinkle", 0.05, fabric="cloth.linen.sea")
    zs = np.linspace(1.30 * float(core.SHOULDER) / 1.428, float(core.WAIST) - 0.04, 9)
    xs = np.linspace(-0.07, 0.07, 9)
    Q = np.zeros((len(zs), len(xs), 3))
    for i, zz in enumerate(zs):
        c = spine_at(zz)
        for j, xx in enumerate(xs):
            o = np.array([xx, float(c[1]) - 0.40, zz])
            hit = first_hit(o, np.array([0.0, 1.0, 0.0]), maxd=0.6, bvh=core.BVH_T)
            yy = o[1] + (float(hit) if hit is not None else 0.28) - 0.010
            Q[i, j] = (xx, yy, zz)
    Q = smooth_push(Q, False, 0.010, iters=2, bvh=core.BVH_T)
    pt = Part(f"{px}_under_placket", Q, False, ["body"] * len(zs), p_per, role="drape")
    met = GridMetric(Q, False)
    pt.custom_pbr_fn = lambda sh_h, W: paint_fabric(sh_h, W, met, "#6370a6", "cloth.linen.sea", 0.78,
                                                   lambda x, y, z, w: [("#c9a24f", seg_mask(x, y, 0.5 * w, 0.0, 0.5 * w, 1.0, 0.0024), "gold")], tex_m=0.10)
    return pt


def build_belts(px: str, hosts: Sequence[Part]) -> List[Part]:
    p_belt = P("bwz_belt", 0.05, fabric="leather.polished")
    p_pouch = P("bwz_pouch", 0.06, fabric="leather.buckskin")
    p_brass = P("bwz_brass", 0.02, fabric="metal.brass.braid")
    w = float(core.WAIST)
    belt_a = lib.proud_waist_belt(f"{px}_belt_upper", w - 0.004, w + 0.040, p_belt, list(hosts))
    belt_b = lib.proud_waist_belt(f"{px}_belt_lower", w - 0.044, w - 0.008, p_belt, list(hosts) + [belt_a])
    # the lower belt slants gently down toward the figure's right (x < 0), where the large pouch hangs
    belt_b.P[..., 2] += 0.032 * np.clip(belt_b.P[..., 0], -0.25, 0.25)
    # Re-push BOTH belts cleanly outside the coat (and belt_b outside belt_a) AFTER slanting so
    # the coat never pokes through the back waist and the lowered right side clears the coat flare!
    host_pts = lib.dense_surface_pts(list(hosts)) if hosts else None
    if host_pts is not None and len(host_pts):
        host_waist = host_pts[(host_pts[:, 2] >= w - 0.14) & (host_pts[:, 2] <= w + 0.12)]
        if len(host_waist):
            belt_a.P = _push_band_over(belt_a.P, host_waist, 0.015)
            belt_a_pts = lib.dense_surface_pts([belt_a])
            belt_b.P = _push_band_over(belt_b.P, np.vstack([host_waist, belt_a_pts]), 0.018)
    parts: List[Part] = [belt_a, belt_b]
    # the buckle: a square brass frame on the upper belt's front, with a bar
    fr = belt_a.P.reshape(-1, 3)
    bc = np.array([0.0, float(fr[np.abs(fr[:, 0]) < 0.03][:, 1].min()) - 0.006, w + 0.018])
    hw, hh = 0.030, 0.026
    corners = [bc + np.array([sx, 0.0, sz]) for sx, sz in ((-hw, hh), (hw, hh), (hw, -hh), (-hw, -hh))]
    sq = []
    for k in range(4):
        a_, b_ = corners[k], corners[(k + 1) % 4]
        for t in np.linspace(0.0, 1.0, 5, endpoint=False):
            sq.append(a_ + (b_ - a_) * t)
    parts.append(ring_tube(f"{px}_buckle", np.array(sq), 0.0048, p_brass, n=8, rigid_joint="Hips"))
    parts.append(ring_tube(f"{px}_buckle_bar", np.array([bc + np.array([0.0, -0.001, hh - 0.004]), bc + np.array([0.0, -0.001, -hh + 0.004])]), 0.0032, p_brass, n=6, rigid_joint="Hips", closed_loop=False))
    # the pouches: a large one at the figure's right front, a smaller one at its left front
    for tag, xc, size, zt in (("R", -0.150, (0.130, 0.165, 0.055), w - 0.050), ("L", 0.170, (0.092, 0.140, 0.048), w - 0.035)):
        zc = zt - 0.5 * size[1]
        c = spine_at(zc)
        dirv = np.array([xc - c[0], -0.13, 0.0])
        dirv /= np.linalg.norm(dirv)
        # seated on the coat's own surface at that bearing (its back face 8 mm off the cloth), its whole height
        cp = hosts[0].P.reshape(-1, 3)
        near = cp[(np.abs(cp[:, 2] - zc) <= 0.5 * size[1] + 0.01)]
        rel = near[:, :2] - np.array([c[0], c[1]])
        along = rel @ dirv[:2]
        perp = np.abs(rel @ np.array([-dirv[1], dirv[0]]))
        sel = perp <= 0.5 * size[0] + 0.01
        r_c = float(along[sel].max()) if sel.any() else 0.22
        ctr = np.array([c[0], c[1], zc]) + dirv * (r_c + 0.5 * size[2] + 0.008)
        body = box_part(f"{px}_pouch_{tag}", ctr, size, dirv, p_pouch)
        flap = box_part(f"{px}_pouch_flap_{tag}", ctr + np.array([0.0, 0.0, 0.28 * size[1]]) + dirv * 0.004,
                        (size[0] + 0.010, 0.46 * size[1], size[2] + 0.010), dirv, p_pouch, rows=4, cols=20, round_r=0.010)
        side = np.cross(np.array([0.0, 0.0, 1.0]), dirv)
        stud_at = ctr + np.array([0.0, 0.0, 0.10 * size[1]]) + dirv * (0.5 * size[2] + 0.009)
        stud = rosette(f"{px}_pouch_stud_{tag}", stud_at, dirv, side, 0.0085, p_brass, n=12, thick=0.007, rigid_joint="Hips")
        loop_top = ctr + np.array([0.0, 0.0, 0.5 * size[1]])
        strap = ring_tube(f"{px}_pouch_loop_{tag}", np.array([loop_top, loop_top + np.array([0.0, 0.0, 0.035]) - dirv * 0.02]), 0.006, p_belt, n=6, rigid_joint="Hips", closed_loop=False)
        parts += [body, flap, stud, strap]
    return parts


def build_under_robe(px: str) -> List[Part]:
    p_per = P("bwz_periwinkle", 0.05, fabric="cloth.linen.sea")
    sk = skirt(f"{px}_under_robe", UNDER_HEM, float(core.WAIST) + 0.010, p_per, ease=0.010, flare=0.05, rows=20, n=56)
    met = GridMetric(sk.P, True)
    yl = float(met.row_y[-1])

    def motifs(x, y, z, wrow):
        g = 1.0 - _ss(0.0012, 0.0026, np.abs((yl - y) - 0.012))
        g = np.maximum(g, 1.0 - _ss(0.0012, 0.0026, np.abs((yl - y) - 0.062)))
        cx = (np.floor(x / 0.05) + 0.5) * 0.05
        g = np.maximum(g, star_mask(x, yl - y, cx, 0.037, 0.010, 0.003, n=4))
        g = np.maximum(g, disc_mask(x, yl - y, cx + 0.025, 0.037, 0.0025))
        g = np.maximum(g, 0.8 * (1.0 - _ss(0.0012, 0.0026, np.abs((yl - y) - 0.080))))
        return [("#c9a24f", g, "gold")]

    sk.custom_pbr_fn = lambda sh_h, W: paint_fabric(sh_h, W, met, "#6370a6", "cloth.linen.sea", 0.80, motifs, tex_m=0.10)

    # the apron: from under the belt to a point at the coat's hem
    w = float(core.WAIST)
    zs = np.linspace(w - 0.030, COAT_HEM + 0.030, 18)
    xs = np.linspace(-0.040, 0.040, 7)
    surf = sk.P.reshape(-1, 3)
    Q = np.zeros((len(zs), len(xs), 3))
    for i, zz in enumerate(zs):
        band = surf[np.abs(surf[:, 2] - zz) < 0.05]
        for j, xx in enumerate(xs):
            nb = band[np.abs(band[:, 0] - xx) < 0.03]
            yy = float(nb[:, 1].min()) if len(nb) else -0.15
            Q[i, j] = (xx, yy - 0.008, zz)
    # the point: the last rows draw in to the centre and down
    edge_k = np.abs(np.linspace(-1.0, 1.0, len(xs)))
    for i in range(len(zs) - 4, len(zs)):
        f = (i - (len(zs) - 5)) / 4.0
        Q[i, :, 0] *= (1.0 - 0.85 * f)
        Q[i, :, 2] -= 0.04 * f * (1.0 - edge_k)
    ap = Part(f"{px}_star_apron", Q, False, ["helper-skirt" if zz < core.CROTCH else "body" for zz in zs], p_per, role="drape")
    ap.cloth = {"start": 0, "stiff": 0.10, "layer": 2}
    am = GridMetric(Q, False)
    al = float(am.row_y[-1])

    def a_motifs(x, y, z, wrow):
        g = seg_mask(x, y, 0.5 * wrow, 0.0, 0.5 * wrow, al, 0.0026)
        g = np.maximum(g, 1.0 - _ss(0.0012, 0.0028, np.minimum(x, wrow - x) - 0.004))
        sy = al - (0.60 - COAT_HEM) * 1.05
        g = np.maximum(g, star_mask(x, y, 0.5 * wrow, sy, 0.050, 0.008, n=8))
        g = np.maximum(g, star_mask(x, y, 0.5 * wrow, sy, 0.026, 0.006, n=4, rot=math.pi / 4))
        for yy in (0.12, 0.24, 0.38):
            g = np.maximum(g, star_mask(x, y, 0.5 * wrow, yy * al, 0.012, 0.003, n=4))
        return [("#c9a24f", g, "gold")]

    ap.custom_pbr_fn = lambda sh_h, W: paint_fabric(sh_h, W, am, "#6370a6", "cloth.linen.sea", 0.78, a_motifs, tex_m=0.10)
    return [sk, ap]


def keep_inside(sk: Part, coat: Part, gap: float = 0.015) -> None:
    """The under-robe pulled in to lie `gap` inside the coat wherever the coat is round it (above the coat's hem;
    eased back to its own shape over the hem's last 8 cm, so the band below the hem keeps its flare)."""
    CP = coat.P
    cz = CP[:, :, 2].mean(axis=1)
    for i in range(sk.P.shape[0]):
        for j in range(sk.P.shape[1]):
            p = sk.P[i, j]
            if p[2] < COAT_HEM - 0.005:
                continue
            r_ = int(np.clip(np.searchsorted(-cz, -p[2]), 1, len(cz) - 1))
            ring = CP[r_]
            c2 = spine_at(float(min(p[2], core.TOP)))
            d = np.array([p[0] - c2[0], p[1] - c2[1]])
            rp = float(np.linalg.norm(d))
            if rp < 1e-6:
                continue
            ang = math.atan2(d[0], d[1])
            ra = np.arctan2(ring[:, 0] - c2[0], ring[:, 1] - c2[1])
            dang = np.abs((ra - ang + math.pi) % (2 * math.pi) - math.pi)
            k = int(np.argmin(dang))
            if dang[k] > 0.25:
                continue                       # the coat's front gap: no coat there
            rc = float(np.hypot(ring[k, 0] - c2[0], ring[k, 1] - c2[1]))
            want = rc - gap
            w = float(_ss(COAT_HEM - 0.005, COAT_HEM + 0.08, np.array(p[2])))
            if rp > want:
                rn = rp + (want - rp) * w
                sk.P[i, j, 0] = c2[0] + d[0] / rp * rn
                sk.P[i, j, 1] = c2[1] + d[1] / rp * rn


def under_parts(px: str, coat: Optional[Part] = None) -> List[Part]:
    """What of the under-robe goes in the coat's piece (BWZ_UNDER: all, apron, none)."""
    sk, ap = build_under_robe(px)
    if coat is not None:
        keep_inside(sk, coat)
    # only what shows: the band below the coat's hem, and the front panel in the coat's gap (hidden under the coat,
    # the rest of it was pushed out by the robe's shader as far as the coat and showed through it in patches)
    zr = sk.P[:, :, 2].mean(axis=1)
    # (below the coat's hem only: the assembly lays a sash_tail part 14 mm outside any trunk at its height, so a row
    # up inside the coat came out through it; the hem row lies at 0.351-0.354)
    lo = [i for i in range(len(zr)) if zr[i] <= COAT_HEM - 0.010]
    # (an open ring, its seam column repeated, in the role the assembly gives the coat's own weights to: each vertex
    # takes the nearest coat triangle's, so the band swings with the coat's hem chains. Rigid to the hips it stood
    # still as a drum round the striding legs)
    ringP = sk.P[lo].copy()
    ringP[0][:, 2] = COAT_HEM - 0.010
    # (its top rows drawn in under the coat's hem, so the hem, swinging, never has them through it)
    for i in range(len(ringP)):
        zi = float(ringP[i][:, 2].mean())
        k_in = 0.014 * float(_ss(COAT_HEM - 0.07, COAT_HEM - 0.01, np.array(zi)))
        if k_in > 0.0:
            c2 = spine_at(zi)
            v = ringP[i][:, :2] - np.array([c2[0], c2[1]])
            rr = np.linalg.norm(v, axis=1, keepdims=True)
            ringP[i][:, :2] = np.array([c2[0], c2[1]]) + v * (np.maximum(rr - k_in, 0.05) / np.maximum(rr, 1e-6))
    ringP = np.concatenate([ringP, ringP[:, :1]], axis=1)
    band = Part(f"{px}_under_robe_hem", ringP, False, ["helper-skirt"] * len(lo), sk.paint, role="sash_tail")
    band.no_conform = False    # (the weight transfer skips no_conform parts)
    bm = GridMetric(band.P, False)
    yl = float(bm.row_y[-1])

    def band_motifs(x, y, z, wrow):
        g = 1.0 - _ss(0.0012, 0.0026, np.abs((yl - y) - 0.012))
        g = np.maximum(g, 1.0 - _ss(0.0012, 0.0026, np.abs((yl - y) - 0.062)))
        cx = (np.floor(x / 0.05) + 0.5) * 0.05
        g = np.maximum(g, star_mask(x, yl - y, cx, 0.037, 0.010, 0.003, n=4))
        g = np.maximum(g, disc_mask(x, yl - y, cx + 0.025, 0.037, 0.0025))
        g = np.maximum(g, 0.8 * (1.0 - _ss(0.0012, 0.0026, np.abs((yl - y) - 0.080))))
        return [("#c9a24f", g, "gold")]

    band.custom_pbr_fn = lambda sh_h, W: paint_fabric(sh_h, W, bm, "#6370a6", "cloth.linen.sea", 0.80, band_motifs, tex_m=0.10)
    hi = [i for i in range(len(zr)) if zr[i] >= COAT_HEM - 0.01]
    ring = sk.P[hi[0]]
    c2 = spine_at(float(zr[hi[0]]))
    ang = np.arctan2(ring[:, 0] - c2[0], ring[:, 1] - c2[1])
    front = np.abs(np.abs(ang) - math.pi) <= 0.50
    cols = np.nonzero(front)[0]
    # (the front sector's columns in order across, the seam between them closed)
    cols = cols[np.argsort(ang[cols] % (2 * math.pi))]
    panel = Part(f"{px}_under_robe_front", sk.P[hi][:, cols].copy(), False, ["body"] * len(hi), sk.paint, rigid_joint="Hips", role="drape")
    panel.no_conform = True
    pm = GridMetric(panel.P, False)
    panel.custom_pbr_fn = lambda sh_h, W: paint_fabric(sh_h, W, pm, "#6370a6", "cloth.linen.sea", 0.80, None, tex_m=0.10)
    sk = None
    # (the under-robe has no chains of its own: a second cloth part in one piece takes the coat's chains from it, and
    # the coat's shoulders are left with no arm weights. Rigid to the hips, kept off the legs by the robe's push)
    mode = os.environ.get("BWZ_UNDER", "all")
    return [band, panel, ap] if mode == "all" else ([ap] if mode == "apron" else [])


def build_trousers_and_boots(px: str) -> Tuple[List[Part], List[Part]]:
    """Plain dark trousers (under the robes) tucked into worn leather boots up to ~0.32 with a turned-down top."""
    p_tr = P("bwz_trouser", 0.06, fabric="cloth.cotton.coarse")
    p_boot = P("bwz_boot", 0.07, fabric="leather.buckskin")
    p_cuff = P("bwz_boot_cuff", 0.07, fabric="leather.buckskin")
    p_sole = P("bwz_sole", 0.08, fabric="leather.polished")
    tr, _bt = lib.tucked_trousers_and_boots(f"{px}_trousers", f"{px}_worn_boots", p_tr, p_sole, p_boot, paint_cuff=p_cuff, bag=0.010, boot_top=0.60)
    # (the shared boots() builds at 20 sides, which facets a work boot's toe box: the same boot at 32, with the
    # ease boots() passes for ease_top 0.0095)
    bt: List[Part] = []
    for s_ in (L, R):
        bt += footwear_boot(f"{px}_worn_boots", s_, p_boot, top_f=0.60, ease=0.0095 - 0.008, sole_paint=p_sole, cuff_paint=p_cuff, n=32)
    return tr, [work_boot(p) for p in bt]


def work_boot(p: Part) -> Part:
    """The shared boot's foot made a work boot's (the sheet: chunky, round-toed, on a thick sole). The shared toe
    narrows to a quarter of the foot's width at a point, a slipper's; here the vamp swells 8 % past the ankle, the toe
    box stands taller, ends round and closes in a small cap, and the sole thickens and follows the longer toe."""
    Q = p.P.copy()
    nm = p.name
    if "_foot_" in nm:
        R_ = Q.shape[0]
        y_old = float(Q[-1][:, 1].mean())
        # its first row is the shaft's last (one ring, welded): swept as the shaft's is
        r0 = Q[0]
        yc0 = float(r0[:, 1].mean())
        hd0 = max(0.5 * float(np.ptp(r0[:, 1])), 1e-4)
        r0[:, 1] -= 0.016 * np.clip((yc0 - r0[:, 1]) / hd0, 0.0, 1.0)
        # the vamp's next rows meet the swept shaft: lifted a little at the front, so the instep rounds over
        for k in (1, 2):
            row = Q[k]
            yc = float(row[:, 1].mean())
            hd = max(0.5 * float(np.ptp(row[:, 1])), 1e-4)
            front = np.clip((yc - row[:, 1]) / hd, 0.0, 1.0)
            row[:, 2] += (0.007 if k == 1 else 0.004) * front
        for k in range(2, R_):
            row = Q[k]
            xc = float(row[:, 0].mean())
            bot = float(row[:, 2].min())
            top = float(row[:, 2].max())
            grow = 1.0 + 0.08 * min(1.0, (k - 1) / 3.0)
            if k >= R_ - 3:
                # the toe box: full width to near the end, then rounded (the old taper was 0.88 and 0.24)
                src = Q[R_ - 4]
                hw_src = 0.5 * float(np.ptp(src[:, 0]))
                hw_row = max(0.5 * float(np.ptp(row[:, 0])), 1e-4)
                w_f = {R_ - 3: 1.0, R_ - 2: 0.97, R_ - 1: 0.82}[k] * hw_src / hw_row
                z_new = {R_ - 3: 0.053, R_ - 2: 0.051, R_ - 1: 0.045}[k]
            else:
                w_f = 1.0
                z_new = max(top, 0.040) + 0.006
            row[:, 0] = xc + (row[:, 0] - xc) * grow * w_f
            if top - bot > 1e-4:
                row[:, 2] = bot + (row[:, 2] - bot) * (z_new - bot) / (top - bot)
        # a bluff toe with a little spring: the last rows' undersides lift, the end closes in a broad rounded cap
        Q[-1][:, 1] -= 0.010
        Q[-2][:, 1] -= 0.004
        for kk, lift in ((R_ - 2, 0.003), (R_ - 1, 0.008)):
            bot_k = float(Q[kk][:, 2].min())
            Q[kk][:, 2] = Q[kk][:, 2] + lift * (1.0 - (Q[kk][:, 2] - bot_k) / max(float(np.ptp(Q[kk][:, 2])), 1e-4))
        last = Q[-1]
        cap = last.mean(axis=0) + (last - last.mean(axis=0)) * 0.40 + np.array([0.0, -0.007, 0.002])
        Q = np.concatenate([Q, cap[None]], axis=0)
        p.P = Q
        p.group = list(p.group[:-1]) + ["body", p.group[-1]]
        p.toe_shift = float(Q[-1][:, 1].mean()) - y_old
    elif "_shaft_" in nm:
        # the instep curved: the shaft's front swept forward into the vamp over its last rows, no right angle at the ankle
        R_ = Q.shape[0]
        for r in range(3, R_):
            t = (r - 2) / float(R_ - 3)
            row = Q[r]
            yc = float(row[:, 1].mean())
            hd = max(0.5 * float(np.ptp(row[:, 1])), 1e-4)
            front = np.clip((yc - row[:, 1]) / hd, 0.0, 1.0)
            row[:, 1] -= 0.016 * t ** 1.6 * front
        p.P = Q
    elif "_sole_" in nm:
        y_heel = float(Q[0][:, 1].mean())
        y_toe = float(Q[-1][:, 1].mean())
        # (the vamp's new toe lies ~1.8 cm further forward: the sole follows it)
        k_y = (y_toe - 0.018 - y_heel) / (y_toe - y_heel)
        for k in range(Q.shape[0]):
            row = Q[k]
            xc = float(row[:, 0].mean())
            row[:, 0] = xc + (row[:, 0] - xc) * 1.11
            row[:, 1] = y_heel + (row[:, 1] - y_heel) * k_y
            row[:, 2] = row[:, 2] * 1.5
        p.P = Q
    return p


def _onto(points: np.ndarray, surf: np.ndarray, cen: np.ndarray, out: float) -> np.ndarray:
    """Each point put on the surface (a cloud of its points) along its ray from cen, `out` metres beyond it."""
    res = points.copy()
    for i in range(len(points)):
        dv = points[i] - cen
        dv /= np.linalg.norm(dv)
        rel = surf - cen
        proj = rel @ dv
        perp = np.linalg.norm(rel - np.outer(proj, dv), axis=1)
        k = int(np.argmin(perp - 0.2 * proj))
        res[i] = cen + dv * (float(proj[k]) + out)
    return res


def _beard_pbr(metric: GridMetric, base_hex: str = "#1a1411") -> Callable[[int, int], Dict[str, Any]]:
    """Tight dark curls: a field of small coils, lighter at their crowns, rough."""
    def fn(sh_h: int, W: int) -> Dict[str, Any]:
        x, y, z, w = metric.coords(sh_h, W)
        cu = np.sin(x * 330.0 + 3.2 * np.sin(y * 270.0)) * np.cos(y * 330.0 + 3.2 * np.sin(x * 250.0))
        coil = 0.5 + 0.5 * cu
        base = _srgb_lin(base_hex)
        alb = base[None, None, :] * (0.70 + 0.65 * coil[..., None])
        return {"albedo_lin": np.clip(alb, 0.0, 1.0).astype(np.float32), "roughness": (0.82 - 0.10 * coil).astype(np.float32),
                "metallic": np.zeros((sh_h, W), np.float32), "height": (0.30 + 0.55 * coil).astype(np.float32),
                "ao": (0.62 + 0.38 * coil).astype(np.float32), "normal_strength": 4.0, "normal_blend": 0.95}
    return fn


def build_beard(px: str) -> List[Part]:
    """A full, thick, curly beard (the sheet: wider than the face, to the upper chest): a shell round the jaw from the
    sideburns under the wrap and from just under the lower lip down to a rounded tip, thickest at the chin, and a
    heavy moustache over the lip joined into it at the mouth's corners. Rigid to the head (it hides the mouth's
    motion; the kit's short full beard is worn under it for the fringe at the cheeks)."""
    a, b, up, bk, left, f_nose, f_eyes, f_brow, f_crown, x_eye = head_landmarks_exact()
    fwd = -bk
    h_ab = float(np.linalg.norm(b - a))
    p_beard = P("bwz_beard", 0.04, fabric="fur.astrakhan")
    z_nose = float(a[2]) + float(f_nose) * h_ab
    z_eye = float(a[2]) + float(f_eyes) * h_ab
    z_mouth = z_nose - 0.031
    z_chin = z_nose - 0.074
    z_tip = z_chin - 0.115
    ax = np.array([0.0, float(a[1]) + 0.012, 0.0])
    thetas = np.linspace(-1.74, 1.74, 47)             # 0 straight ahead, +left
    R_ = 24
    Q = np.zeros((R_, len(thetas), 3))

    def skin_r(th: float, zz: float) -> Optional[float]:
        d = fwd * math.cos(th) + left * math.sin(th)
        d = np.array([d[0], d[1], 0.0])
        d /= np.linalg.norm(d)
        o = np.array([ax[0], ax[1], zz]) + d * 0.30
        hit = first_hit(o, -d, maxd=0.30, bvh=core.BVH)
        return (0.30 - float(hit)) if hit is not None else None

    for j, th in enumerate(thetas):
        c = abs(th)
        z_top = z_mouth - 0.012 + (z_eye - 0.022 - (z_mouth - 0.012)) * float(_ss(0.22, 0.75, np.array(c)))
        z_bot = z_tip + (z_chin + 0.004 - z_tip) * float(_ss(0.75, 1.60, np.array(c)))
        d = fwd * math.cos(th) + left * math.sin(th)
        d = np.array([d[0], d[1], 0.0])
        d /= np.linalg.norm(d)
        r_chin = skin_r(th, z_chin + 0.004) or 0.09
        for i in range(R_):
            s = i / float(R_ - 1)
            zz = z_top + (z_bot - z_top) * s
            r_sk = skin_r(th, zz) if zz > z_chin - 0.004 else None
            base_r = r_sk if r_sk is not None else r_chin * (1.0 - 0.10 * float(_ss(0.0, 1.0, np.array((z_chin - zz) / 0.12))))
            # the top rows lie on the cheek (the hair grows from the skin there), the mass builds below the mouth and
            # out at the jaw's sides (the sheet: the beard is wider than the face)
            ramp = float(_ss(0.0, 0.40, np.array(s)))
            body = math.sin(math.pi * min(1.0, 0.18 + 0.85 * s))
            side = float(_ss(0.5, 1.2, np.array(c))) * (1.0 - float(_ss(1.35, 1.74, np.array(c))))
            thick = 0.003 + ramp * (0.012 + 0.036 * body + 0.016 * side * body)
            # curls: a lumpy surface, not a smooth shell
            lump = (math.sin(th * 31.0 + s * 23.0) * math.sin(th * 17.0 - s * 37.0) + 0.6 * math.sin(th * 53.0 + s * 61.0))
            thick += ramp * (0.0085 * lump + 0.003 * math.sin(th * 97.0 + s * 89.0))
            tuck = float(_ss(0.82, 1.0, np.array(s))) * 0.024
            Q[i, j] = np.array([ax[0], ax[1], zz]) + d * (base_r + thick - tuck) + np.array([0.0, 0.0, tuck * 0.6])
    # a ragged edge: the bottom row scalloped, the sides' last columns drawn in to the sideburns
    for j in range(len(thetas)):
        Q[-1, j, 2] -= 0.012 * (0.5 + 0.5 * math.sin(j * 1.9 + 0.4))
        Q[-2, j, 2] -= 0.006 * (0.5 + 0.5 * math.sin(j * 1.9 + 0.4))
    Q = smooth_push(Q, False, 0.005, iters=2, bvh=core.BVH)
    sh = Part(f"{px}_curly_beard", Q, False, ["body"] * R_, p_beard, rigid_joint="Head", role="band")
    sh.no_conform = True
    _r_b, _c_b = sh.lengths()
    sh.lengths = lambda: (_r_b, 3.0 * _c_b)
    sh.custom_pbr_fn = _beard_pbr(GridMetric(Q, False))
    clumps: List[Part] = []
    # the moustache: a heavy roll over the upper lip, down past the corners into the beard
    pts = []
    for t in np.linspace(-1.0, 1.0, 13):
        th = 0.62 * t
        zz = z_mouth + 0.012 - 0.022 * float(_ss(0.55, 1.0, np.array(abs(t))))
        d = fwd * math.cos(th) + left * math.sin(th)
        d = np.array([d[0], d[1], 0.0])
        d /= np.linalg.norm(d)
        r_ = skin_r(th, zz) or 0.10
        pts.append(np.array([ax[0], ax[1], zz]) + d * (r_ + 0.007))
    # (a shell like the beard's, not a tube or a row of tufts, which read as a rod and as beads): from under the nose
    # to the lip line, thickest at its lower edge, which rolls in under; drooping at the corners into the beard
    th_m = np.linspace(-0.80, 0.80, 25)
    Rm = 9
    M = np.zeros((Rm, len(th_m), 3))
    for j, th in enumerate(th_m):
        c = abs(th) / 0.80
        z_hi = z_nose - 0.005 - 0.008 * c
        z_lo = z_mouth - 0.011 - 0.030 * float(_ss(0.35, 1.0, np.array(c)))
        d = fwd * math.cos(th) + left * math.sin(th)
        d = np.array([d[0], d[1], 0.0])
        d /= np.linalg.norm(d)
        for i in range(Rm):
            s = i / float(Rm - 1)
            zz = z_hi + (z_lo - z_hi) * min(1.0, s / 0.88)
            r_sk = skin_r(th, zz) or skin_r(th, z_mouth) or 0.09
            thick = 0.008 + 0.016 * min(1.0, s / 0.88) ** 0.7 * (1.0 - 0.25 * c)
            thick += 0.0018 * math.sin(th * 41.0 + s * 13.0) * min(1.0, s * 2.0)
            roll = float(_ss(0.80, 1.0, np.array(s)))
            M[i, j] = np.array([ax[0], ax[1], zz]) + d * (r_sk + thick - 0.010 * roll) + np.array([0.0, 0.0, 0.004 * roll])
    M = smooth_push(M, False, 0.003, iters=2, bvh=core.BVH)
    mo = Part(f"{px}_moustache", M, False, ["body"] * Rm, p_beard, rigid_joint="Head", role="band")
    mo.no_conform = True
    mo.custom_pbr_fn = _beard_pbr(GridMetric(M, False))
    clumps.append(mo)
    return [sh] + clumps


def wound_bands(px: str, cap: Part, a_mid: np.ndarray, up: np.ndarray, fwd: np.ndarray, left: np.ndarray,
                h_ab: float, p_wrap: Any) -> List[Part]:
    """The turban's winds (the owner, 2026-12-02: "wound turban"): five broad, padded bands of cloth wound over the
    cap, each tilted the other way so they cross in an X at the forehead and at the nape, each laid a little further
    out than the one before so it overlaps it; the lowest just above the glasses, the highest short of the crown,
    which the cap shows. Each band bulges across its width (padded cloth, its edges tucked down to the layer under
    it) and carries slanted pleats; blue with a swirled silver-white stripe and a gold thread, darker at the edges."""
    flat = cap.P.reshape(-1, 3)
    cen = a_mid + up * (0.55 * h_ab)
    rim = cap.P[0]
    z_front = float(rim[np.argmin(rim[:, 1]), 2])
    z_back = float(rim[np.argmax(rim[:, 1]), 2])
    z_top = float(cap.P[:, :, 2].max())
    y_f = float(rim[:, 1].min())
    y_b = float(rim[:, 1].max())
    out: List[Part] = []
    n_b, w_, n_r, n_c = 5, 0.040, 7, 56
    for k in range(n_b):
        zf = z_front + 0.020 + k * 0.021
        zb = z_back + 0.030 + k * 0.026
        zf, zb = min(zf, z_top - 0.035), min(zb, z_top - 0.045)
        pf_, pb_ = np.array([0.0, y_f, zf]), np.array([0.0, y_b, zb])
        c0 = (pf_ + pb_) * 0.5
        fb = pb_ - pf_
        fb /= np.linalg.norm(fb)
        beta = 0.21 * (1.0 if k % 2 == 0 else -1.0)
        side = left * math.cos(beta) + up * math.sin(beta)
        n_ = np.cross(fb, side)
        n_ /= np.linalg.norm(n_)
        if float(n_ @ up) < 0.0:
            n_ = -n_
        e1 = fb
        e2 = np.cross(n_, e1)
        Q = np.zeros((n_r, n_c, 3))
        for i in range(n_r):
            t = i / (n_r - 1.0)
            s = (0.5 - t) * w_
            loop = np.array([c0 + n_ * s + (e1 * math.cos(th) + e2 * math.sin(th)) * 0.14 for th in np.linspace(0.0, 2.0 * math.pi, n_c, endpoint=False)])
            pleat = np.array([math.sin(2.0 * math.pi * (j / n_c * 11.0 + t * 0.9 + 0.37 * k)) for j in range(n_c)])
            prof = math.sin(math.pi * t) ** 0.8
            base = 0.0030 + 0.0040 * k
            res = _onto(loop, flat, cen, 0.0)
            dirs = res - cen
            dirs /= np.linalg.norm(dirs, axis=1)[:, None]
            Q[i] = res + dirs * (base + 0.0105 * prof + 0.0022 * prof * pleat)[:, None]
        Q = Q[:, ::-1].copy()
        band = Part(f"{px}_wrap_wind_{k}", Q, True, ["body"] * n_r, p_wrap, rigid_joint="Head", role="band")
        band.no_conform = True
        _r_b, _c_b = band.lengths()
        band.lengths = lambda _r=_r_b, _c=_c_b: (_r, 4.0 * _c)
        bm = GridMetric(Q, True)

        def band_motifs(x, y, z, wrow, k_=k):
            tt = np.clip(y / w_, 0.0, 1.0)
            # one pale stripe running along the wind and swaying slowly across it, a gold thread at each of its edges
            c_ = 0.5 + 0.16 * np.sin(x / 0.085 + 1.9 * k_)
            dd = np.abs(tt - c_)
            pale = 1.0 - _ss(0.13, 0.17, dd)
            thread = 1.0 - _ss(0.008, 0.020, np.abs(dd - 0.15))
            crease = _ss(0.32, 0.5, np.abs(tt - 0.5)) * 0.55
            return [("#c9ccd6", pale, "color"), ("#1b2558", crease, "color"), ("#c9a24f", thread * 0.80, "gold")]

        band.custom_pbr_fn = (lambda m_, f_: (lambda sh_h, W: paint_fabric(sh_h, W, m_, "#2a3a80", "cloth.cotton.muslin", 0.80, f_, tex_m=0.08)))(bm, band_motifs)
        out.append(band)
    return out


def build_head(px: str) -> List[Part]:
    a, b, up, bk, left, f_nose, f_eyes, f_brow, f_crown, x_eye = head_landmarks_exact()
    fwd = -bk
    h_ab = float(np.linalg.norm(b - a))
    a_mid = np.array([0.0, float(a[1]), float(a[2])])
    p_wrap = P("bwz_wrap", 0.06, fabric="cloth.cotton.muslin")
    p_frame = P("bwz_frame", 0.04, fabric="leather.polished")
    p_lens = P("bwz_lens", 0.01, fabric="glass.moonglass.leaded")
    parts: List[Part] = []
    # the wrap: a close cap from just above the brow over the crown to the nape
    cap = pf.forged_skull_bowl(f"{px}_head_wrap", p_wrap, f_brow=float(f_brow) + 0.075, f_low=-0.05, ease=0.011, rows=16, n=48, medial_comb=0.0)
    cap.paint = p_wrap
    # the wrap's bands want texels: twelve times its plain share of the head atlas (the share reads lengths()[1])
    _r_w, _c_w = cap.lengths()
    cap.lengths = lambda: (_r_w, 12.0 * _c_w)
    cm = GridMetric(cap.P, True)
    w_max = float(cm.row_w.max())

    def wrap_motifs(x, y, z, wrow):
        # silver-white swirled stripes wound round the head on a slant, darker blue in the folds between
        # (the sheet: broad bands of pale grey-blue and blue wound on a slant, a gold thread along each pale band)
        ph = (x / max(w_max, 1e-3)) * 2.0 * math.pi * 4.0 + y / 0.030 + 0.6 * np.sin(x * 21.0 - y * 17.0)
        sv = np.sin(ph)
        pale = _ss(0.25, 0.45, sv)
        thread = np.maximum(1.0 - _ss(0.020, 0.045, np.abs(sv - 0.32)), 0.7 * (1.0 - _ss(0.015, 0.035, np.abs(sv - 0.86))))
        return [("#c9ccd6", pale, "color"), ("#1b2558", _ss(0.2, 0.9, -sv) * 0.40, "color"), ("#c9a24f", thread * 0.85, "gold")]

    cap.custom_pbr_fn = lambda sh_h, W: paint_fabric(sh_h, W, cm, "#2a3a80", "cloth.cotton.muslin", 0.80, wrap_motifs, tex_m=0.08)
    parts.append(cap)
    # the wrap's rolled lower edge, and three wound folds round the head on a tilt, lying on the cap
    rim = cap.P[0] + (cap.P[0] - cap.P[0].mean(axis=0)) * 0.03
    parts.append(ring_tube(f"{px}_wrap_roll", rim, 0.0085, p_wrap, n=10, rigid_joint="Head"))
    parts += wound_bands(px, cap, a_mid, up, fwd, left, h_ab, p_wrap)
    # the glasses: big rectangular amber lenses in heavy dark frames, a bridge, arms back to the ears
    z_eye = float(a[2]) + float(f_eyes) * h_ab
    hw, hh = 0.029, 0.0185

    def lens_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None] * np.ones((1, W), np.float32)
        alb = _srgb_lin("#c98a3c")[None, None, :] * (0.85 + 0.30 * (1.0 - v))[..., None]
        return {"albedo_lin": alb.astype(np.float32), "roughness": np.full((sh_h, W), 0.10, np.float32),
                "metallic": np.full((sh_h, W), 0.55, np.float32), "height": np.full((sh_h, W), 0.5, np.float32),
                "ao": np.ones((sh_h, W), np.float32)}

    # each lens column sits 10 mm in front of the most forward skin behind it and its frame (brow, lid, cheek; the
    # nose left out): from a single ray at the eye's centre, which passes through the skin's eye opening, the lenses
    # sat 2 cm deep and the eyes and lashes came through them (the owner, 2026-12-03)
    xs_l = np.linspace(-hw, hw, 6)
    y_of: Dict[str, Callable[[float], float]] = {}

    def front_y(x0: float) -> float:
        ys = []
        for zz in np.linspace(-hh - 0.007, hh + 0.007, 7):
            xq = x0 if abs(x0) >= 0.018 else math.copysign(0.018, x0 if x0 != 0 else 1.0)
            o_ = np.array([xq, float(a[1]) - 0.30, z_eye + zz])
            h_ = first_hit(o_, np.array([0.0, 1.0, 0.0]), maxd=0.40, bvh=core.BVH)
            if h_ is not None:
                ys.append(o_[1] + float(h_))
        return (min(ys) if ys else float(a[1]) - 0.11) - 0.010

    for sgn, tag in ((1.0, "L"), (-1.0, "R")):
        ex = sgn * float(abs(x_eye)) * 1.10
        raw = np.array([front_y(ex + xx) for xx in xs_l])
        sm = np.convolve(np.pad(raw, 1, mode="edge"), [0.25, 0.5, 0.25], mode="valid")
        ycol = np.minimum(raw, sm)
        y_at = (lambda xs_, ys_: (lambda xq: float(np.interp(xq, xs_, ys_))))(ex + xs_l, ycol)
        y_of[tag] = y_at
        cy = float(ycol.mean())
        rows = []
        for zz in np.linspace(hh, -hh, 4):
            rows.append([np.array([ex + xx, y_at(ex + xx), z_eye + zz]) for xx in xs_l])
        lens = pf.solidify_plate_grid(f"{px}_lens_{tag}", np.array(rows), p_lens, ref_origin=np.array([ex, cy + 0.05, z_eye]), thick=0.0030, rim_lip=0.0008, rigid_joint="Head", no_conform=True)
        lens.paint = p_lens
        lens.custom_pbr_fn = lens_pbr
        parts.append(lens)
        corners = [np.array([ex + xx, y_at(ex + xx) - 0.0015, z_eye + zz]) for xx, zz in ((-hw, hh), (hw, hh), (hw, -hh), (-hw, -hh))]
        rim_pts = []
        for k in range(4):
            a_, b_ = corners[k], corners[(k + 1) % 4]
            for t in np.linspace(0.0, 1.0, 5, endpoint=False):
                q_ = a_ + (b_ - a_) * t
                q_[1] = y_at(float(q_[0])) - 0.0015
                rim_pts.append(q_)
        parts.append(ring_tube(f"{px}_frame_{tag}", np.array(rim_pts), 0.0058, p_frame, n=8, rigid_joint="Head"))
        outer = (corners[1] if sgn > 0 else corners[0]) + np.array([0.0, 0.004, -0.002])
        ear = np.array([sgn * 0.076, float(a[1]) + 0.012, z_eye - 0.006])
        mid = outer * 0.5 + ear * 0.5 + np.array([sgn * 0.010, 0.0, 0.002])
        parts.append(ring_tube(f"{px}_arm_{tag}", np.array([outer, mid, ear]), 0.0040, p_frame, n=6, rigid_joint="Head", closed_loop=False))
    o = np.array([0.0, float(a[1]) - 0.30, z_eye])
    hit_n = first_hit(o, np.array([0.0, 1.0, 0.0]), maxd=0.40, bvh=core.BVH)
    y_n = o[1] + (float(hit_n) if hit_n is not None else 0.19) - 0.012
    x_in = float(abs(x_eye)) * 1.10 - hw
    bl = np.array([-x_in, y_of["R"](-x_in) - 0.0015, z_eye + 0.006])
    br = np.array([x_in, y_of["L"](x_in) - 0.0015, z_eye + 0.006])
    y_mid = min(y_n - 0.008, 0.5 * (bl[1] + br[1]))
    parts.append(ring_tube(f"{px}_bridge", np.array([bl, np.array([0.0, y_mid, z_eye + 0.004]), br]), 0.0045, p_frame, n=6, rigid_joint="Head", closed_loop=False))
    parts += build_beard(px)
    return parts


# ===========================================================================================================
# 4. THE OUTFIT
# ===========================================================================================================

def build_for_sex(s: str) -> List[Dict[str, Any]]:
    px = f"bwz_{s}"
    items: List[Dict[str, Any]] = []
    only = set(filter(None, os.environ.get("BWZ_ONLY", "").split(",")))
    if not only or "head" in only:
        items.append(compile_piece(f"{px}_wrap_and_glasses", "Bus Wizard's Swirl Head-Wrap & Amber Glasses", "head", build_head(px), covers_hair=True))
    if not only or "torso" in only:
        coat = build_coat(px)
        slvs = build_sleeves(px)
        lib.pre_expand_trunk_for_sleeves(coat, slvs)
        # the trousers (another piece) bulged through the coat at the widest of the hips, dark patches at its sides:
        # the coat stands clear of them
        tr_for_coat, _bt = build_trousers_and_boots(px)
        tr_pts = lib.dense_surface_pts(list(tr_for_coat))
        coat.P = push_over(coat.P, tr_pts, 0.014, [r for r in range(len(coat.P)) if float(coat.P[r][:, 2].mean()) > float(core.CROTCH) - 0.08])
        placket = build_placket(px)
        collar = build_collar(px, [coat] + slvs)
        belts = build_belts(px, [coat, placket])
        # (the under-robe and its apron go in the coat's piece: a loose coat over a loose legs piece is padded out
        # behind by the push shader, a bustle at the seat; in one piece they are one robe and its layers)
        items.append(compile_piece(f"{px}_star_coat", "Bus Wizard's Star-Embroidered Coat, Under-Robe, Star Collar & Pouch Belts", "torso",
                                   [coat] + slvs + [placket] + collar + belts + under_parts(px, coat)))
    if not only or "legs" in only or "feet" in only:
        tr, bt = build_trousers_and_boots(px)
        if not only or "legs" in only:
            items.append(compile_piece(f"{px}_trousers", "Bus Wizard's Plain Trousers", "legs", tr, legged=True))
        if not only or "feet" in only:
            items.append(compile_piece(f"{px}_worn_boots", "Bus Wizard's Worn Leather Boots", "feet", bt))
    return items


def outfit(s: str) -> Dict[str, Any]:
    px = f"bwz_{s}"
    out = {
        "head": f"{px}_wrap_and_glasses",
        "torso": f"{px}_star_coat",
        "legs": f"{px}_trousers",
        "feet": f"{px}_worn_boots",
        "char_type": "pc",
        "type": "pc",
        "role": "pc",
        "primary_sex": "male",
        "ancestry": {"african": 0.86, "asian": 0.06, "caucasian": 0.08},
        "skin": ["#6e4532"],
        "hair": None,
        "hair_colors": ["#16110e"],
        "eye_colors": ["#2a1a12"],
        "morph": {"weight": 0.34, "muscle": 0.30, "age": 0.06, "proportions": 0.10,
                  "mouth-angles-down-up": 1.0, "mouth-scale-horiz-decr-incr": 0.30, "cheek-volume-decr-incr": 0.35, "grin": 1.0},
    }
    if s == "m":
        out["beard"] = os.environ.get("BWZ_BEARD", "grinsegold_full_beard")    # (worn under the head piece's curls)
    return out


def main() -> None:
    t0 = time.perf_counter()
    sexes = os.environ.get("BWZ_SEXES", "m").split(",")
    male_items: List[Dict[str, Any]] = []
    female_items: List[Dict[str, Any]] = []
    with lib.cultural_motif_scope(HEX, {}), hog.hero_pbr_hook():
        if "m" in sexes:
            set_body("mpfb_male")
            male_items = build_for_sex("m")
        if "f" in sexes:
            set_body("mpfb_female")
            female_items = build_for_sex("f")
    # a partial build (BWZ_ONLY) keeps the pieces it did not rebuild
    if os.environ.get("BWZ_ONLY"):
        import json as _json
        old_p = gnat.OUT_MANIFEST_DIR / "z_heroes_bus_wizard_manifest.json"
        if old_p.exists():
            old = _json.loads(old_p.read_text(encoding="utf-8"))
            for key, lst in (("male_items", male_items), ("female_items", female_items)):
                have = {it["id"] for it in lst}
                lst[:0] = [it for it in old.get(key, []) if it["id"] not in have]
    tier: Dict[str, Any] = {"people_id": CID, "tier_id": "pc_bus_wizard", "share": 0.0, "label": "The Bus Wizard · Hook (PC)"}
    if male_items:
        tier["male"] = outfit("m")
    if female_items:
        tier["female"] = outfit("f")
    gnat.write_culture_manifest(culture_id=CID, people_entry=None, male_items=male_items, female_items=female_items,
                                props_list=[], elapsed_sec=time.perf_counter() - t0, manifest_stem="z_heroes_bus_wizard",
                                tier_patches=[tier])
    print("bus wizard: %d male, %d female items in %.0f s" % (len(male_items), len(female_items), time.perf_counter() - t0))


if __name__ == "__main__":
    main()
