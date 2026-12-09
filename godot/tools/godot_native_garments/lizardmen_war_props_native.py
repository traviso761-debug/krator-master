#!/usr/bin/env python3
"""Godot-native 1K PBR war hand props of the Lizardmen (`settlements/marches/RIFT-WAR-PROPS-SCOPE.md` 2.2, the `lzw_` rows).

    python3 godot/tools/godot_native_garments/lizardmen_war_props_native.py              # build the GLBs + manifest
    python3 godot/tools/godot_native_garments/lizardmen_war_props_native.py --register   # build, then upsert the records
        into godot/data/characters/godot_native_props.json and bind them in BOTH activities.json twins
    python3 godot/tools/godot_native_garments/lizardmen_war_props_native.py --register-only   # no rebuild

What it builds: the twelve scope rows and the cleaver's rawhide sheath (`lzw_flaying_cleaver_sheath`, kind `sheath`, linked
two-way with `lzw_flaying_cleaver`): 13 GLBs, palm-centred, in `godot/data/characters/pieces/props/` (gitignored; this
script is their source). The records also go to `out/lizardmen_war_props_manifest.json`, which
`merge_native_overlay.py` reads, so they survive a merge of the overlay.

The rules (LORE.md 6.20, `kits/lizardmen/DESIGN.md` 2): bronze only, never iron or steel (the one exception is the plunder
sack, whose contents are raided human iron tools, rusting because they cannot mend iron); black and oxblood lacquer, bone,
reed, cane, carapace and hide; no woven plant cloth (cords and nets are rawhide thong); odd counts (7, 5, 3, 9, 13);
exactly one deliberate flaw in every leiwen band (the Lie); the squared spiral (leiwen) on everything built, the round
whorl only on what is carved; no script but their spiral glyphs, which no human can read.

Caste sizes (DESIGN 3: each caste 1.25 x the one below). A held prop is drawn in the hand's frame and scales with the figure,
so each prop is modelled at its owner's proportions: local size = world size / caste scale, the caste scale being the
caste's height over the 1.75 m base body. A record carries `caste`, `caste_height_m`, `caste_scale` and `world_length_m`
(its longest extent at that caste's scale). The ram log is a 3.3 m log for a 3.80 m Bulwark; the tunnel pick a short
0.55 m pick for a 1.53 m Maker. Today every Lizardman tier draws at the people's one scale, 1.25; the per-caste outfit
`scale` (kchar.gd reads it) is the fits pass's to set.

Frames (character-modeling, references/arms-props-and-godot-native.md): the grip is the origin; a fist's haft runs along
+Y, +X out of the palm, +Z along the knuckles; blades run +Y with the edge on +Z; a sheath's mouth sits at [0, 0.04, 0]
with the body down -Y (a `sheath` in a hand hangs at that side's hip, the bolt case's way of being worn); the shield is
authored front +Z, top +Y, then turned to the left-hand basis (front -X, handle +X, top -Y, 4 deg cant) with
`low_turn: 90`; hanging props (`hang: [0,0,1]`) are modelled hanging down -Y and turned so +Z hangs. Two-hand hafts carry
`support` and `two_hand`, and their bindings `both: true`.

Kernel: the self-contained PBR prop kernel and exporter of `pilgrimage_diplomacy_props_native.py` (imported, not
copied); every slot samples a `core/materials/library/` set.
"""
from __future__ import annotations

import json
import math
import random
import sys
import time
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Sequence, Tuple

import numpy as np
from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
if str(HERE) not in sys.path:
    sys.path.insert(0, str(HERE))

import pilgrimage_diplomacy_props_native as pdn  # noqa: E402

gnat = pdn.gnat
tube = pdn._add_swept_tube
lathe_y = pdn._add_lathe_y
lathe_z = pdn._add_lathe_z
ring = pdn._add_ring_xz
ellip = pdn._add_ellipsoid

REPO = HERE.parents[2]
CHAR_DIR = REPO / "godot" / "data" / "characters"
OUT_PROPS_DIR = pdn.OUT_PROPS_DIR
MANIFEST_OUT = HERE / "out" / "lizardmen_war_props_manifest.json"
NATIVE_PROPS = CHAR_DIR / "godot_native_props.json"
ACT_TWINS = [CHAR_DIR / "activities.json", REPO / "core" / "charactermodels" / "data" / "activities.json"]
TAU = 2.0 * math.pi
SUBSET = "Lizardmen War Props (the Rift war)"

BASE_BODY_M = 1.75
CASTE_H = {"tender": 1.22, "maker": 1.53, "drover": 1.92, "line": 2.41, "interpreter": 3.03, "bulwark": 3.80}
CASTE_S = {k: round(v / BASE_BODY_M, 3) for k, v in CASTE_H.items()}

ALL_IDS = [
    "lzw_bronze_ji", "lzw_bulwark_ram_log", "lzw_catch_pole", "lzw_bronze_bolas", "lzw_tunnel_pick", "lzw_tunnel_pavise",
    "lzw_relic_club", "lzw_coil_rod", "lzw_flaying_cleaver", "lzw_flaying_cleaver_sheath", "lzw_lacquer_wound_pot",
    "lzw_bolt_case", "lzw_plunder_sack",
]

# pdn's exporter refuses ids outside its own list: let it take ours in this process (its file is not changed).
for _pid in ALL_IDS:
    if _pid not in pdn.EXPECTED_34_PROPS:
        pdn.EXPECTED_34_PROPS.append(_pid)


# ==============================================================================
# Geometry helpers
# ==============================================================================

def rot_x(a: float) -> np.ndarray:
    c, s = math.cos(a), math.sin(a)
    return np.array([[1, 0, 0], [0, c, -s], [0, s, c]], dtype=np.float64)


def rot_y(a: float) -> np.ndarray:
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]], dtype=np.float64)


def rot_z(a: float) -> np.ndarray:
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]], dtype=np.float64)


def transform(m: gnat.NativePropMesh, R: np.ndarray, t: Sequence[float] = (0.0, 0.0, 0.0), start: int = 0) -> None:
    """Rotate then move the mesh's chunks from index `start` on."""
    R = np.asarray(R, dtype=np.float64)
    tv = np.asarray(t, dtype=np.float64)
    for i in range(start, len(m.P)):
        m.P[i] = ((m.P[i].astype(np.float64) @ R.T) + tv).astype(np.float32)
        m.N[i] = (m.N[i].astype(np.float64) @ R.T).astype(np.float32)


def part(dst: gnat.NativePropMesh, build: Callable[[gnat.NativePropMesh], None],
         R: Optional[np.ndarray] = None, t: Sequence[float] = (0.0, 0.0, 0.0)) -> None:
    """Build a part in its own frame, then rotate by R and move by t into dst."""
    k0 = len(dst.P)
    build(dst)
    transform(dst, np.eye(3) if R is None else R, t, start=k0)


def box(m: gnat.NativePropMesh, c: Sequence[float], half: Sequence[float], slot: int,
        R: Optional[np.ndarray] = None, bevel: float = 0.002) -> None:
    if R is None:
        m.add_box(tuple(c), tuple(half), mat_slot=slot, bevel=bevel)
    else:
        part(m, lambda mm: mm.add_box((0.0, 0.0, 0.0), tuple(half), mat_slot=slot, bevel=bevel), R, c)


def seg(m: gnat.NativePropMesh, a: Sequence[float], b: Sequence[float], r: float, slot: int,
        r2: Optional[float] = None, n: int = 12, steps: int = 2) -> None:
    a = np.asarray(a, dtype=np.float64)
    b = np.asarray(b, dtype=np.float64)
    r2 = r if r2 is None else r2
    pts = [tuple(a + (b - a) * (i / steps)) for i in range(steps + 1)]
    rads = [(r + (r2 - r) * (i / steps),) * 2 for i in range(steps + 1)]
    tube(m, pts, rads, mat_slot=slot, n_seg=n)


def curve(m: gnat.NativePropMesh, pts: Sequence[Sequence[float]], r: Any, slot: int, n: int = 12,
          sub: int = 6, rb: Any = None, cap: bool = True) -> None:
    """A tube through control points (Catmull-Rom); radius a float or a per-control list; rb flattens the section."""
    P = np.asarray(pts, dtype=np.float64)
    k = len(P)
    rr = np.full(k, r, dtype=np.float64) if np.isscalar(r) else np.asarray(r, dtype=np.float64)
    rbb = rr if rb is None else (np.full(k, rb, dtype=np.float64) if np.isscalar(rb) else np.asarray(rb, dtype=np.float64))
    out_p, out_r = [], []
    for i in range(k - 1):
        p0, p1, p2, p3 = P[max(i - 1, 0)], P[i], P[i + 1], P[min(i + 2, k - 1)]
        for s in range(sub):
            u = s / sub
            u2, u3 = u * u, u * u * u
            q = 0.5 * ((2 * p1) + (-p0 + p2) * u + (2 * p0 - 5 * p1 + 4 * p2 - p3) * u2 + (-p0 + 3 * p1 - 3 * p2 + p3) * u3)
            out_p.append(tuple(q))
            out_r.append((rr[i] + (rr[i + 1] - rr[i]) * u, rbb[i] + (rbb[i + 1] - rbb[i]) * u))
    out_p.append(tuple(P[-1]))
    out_r.append((rr[-1], rbb[-1]))
    tube(m, out_p, out_r, mat_slot=slot, n_seg=n, cap_ends=cap)


def poly(m: gnat.NativePropMesh, pts: Sequence[Sequence[float]], r: float, slot: int, n: int = 8, cap: bool = True) -> None:
    """A tube along a polyline with sharp corners (each corner a short mitre segment), for the squared spiral."""
    P = [np.asarray(p, dtype=np.float64) for p in pts]
    out = [P[0]]
    for i in range(1, len(P) - 1):
        a, b, c = P[i - 1], P[i], P[i + 1]
        da = (a - b) / max(np.linalg.norm(a - b), 1e-9)
        dc = (c - b) / max(np.linalg.norm(c - b), 1e-9)
        out += [b + da * r * 0.9, b, b + dc * r * 0.9]
    out.append(P[-1])
    tube(m, [tuple(p) for p in out], [(r, r)] * len(out), mat_slot=slot, n_seg=n, cap_ends=cap)


def grid_oriented(m: gnat.NativePropMesh, g: np.ndarray, uv: np.ndarray, slot: int, uv2: Optional[np.ndarray] = None,
                  centres: Optional[np.ndarray] = None) -> None:
    """Append a closed grid with its normals turned outward (tested against each row's centre)."""
    g = np.asarray(g, dtype=np.float32)
    if uv2 is None:
        uv2 = np.stack([uv[..., 0] * 2 - 1, uv[..., 1] * 2 - 1], axis=-1).astype(np.float32)
    cen = g.mean(axis=1, keepdims=True) if centres is None else np.asarray(centres, dtype=np.float32)[:, None, :]
    a = g[:-1, :-1]
    b = g[1:, :-1]
    c = g[1:, 1:]
    fn = np.cross(b - a, c - a)
    out = ((a + b + c) / 3.0) - ((cen[:-1] + cen[1:]) * 0.5)
    flip = float((fn * out).sum()) < 0.0
    m._append_grid(g, np.asarray(uv, dtype=np.float32), slot, flip=flip, uv2s=uv2)


def lens_strip(m: gnat.NativePropMesh, A: np.ndarray, B: np.ndarray, tA: Any, tB: Any, tM: Any, slot: int,
               mid: float = 0.45, normal: Sequence[float] = (1.0, 0.0, 0.0)) -> None:
    """A blade between two edges A (spine) and B (edge), thickness along `normal`: a closed lens section per row."""
    A = np.asarray(A, dtype=np.float64)
    B = np.asarray(B, dtype=np.float64)
    n = len(A)
    nv = np.asarray(normal, dtype=np.float64)
    tA = np.broadcast_to(np.asarray(tA, dtype=np.float64), (n,))
    tB = np.broadcast_to(np.asarray(tB, dtype=np.float64), (n,))
    tM = np.broadcast_to(np.asarray(tM, dtype=np.float64), (n,))
    rows, uvs = [], []
    for i in range(n):
        Mp = A[i] + (B[i] - A[i]) * mid
        sec = [A[i] + nv * tA[i], Mp + nv * tM[i], B[i] + nv * tB[i], B[i] - nv * tB[i], Mp - nv * tM[i], A[i] - nv * tA[i],
               A[i] + nv * tA[i]]
        rows.append(sec)
        uvs.append([(j / 6.0, i / max(n - 1, 1)) for j in range(7)])
    g = np.asarray(rows, dtype=np.float32)
    cen = ((A + B) * 0.5).astype(np.float32)
    grid_oriented(m, g, np.asarray(uvs, dtype=np.float32), slot, centres=cen)


def shield_left_hand_basis(m: gnat.NativePropMesh) -> None:
    """Authored front +Z, handle -Z, top +Y -> front -X, handle +X, top -Y (rot_x 180) with a 4 deg forearm cant."""
    R_y = np.array([[0.0, 0.0, -1.0], [0.0, 1.0, 0.0], [1.0, 0.0, 0.0]])
    R_x180 = np.array([[1.0, 0.0, 0.0], [0.0, -1.0, 0.0], [0.0, 0.0, -1.0]])
    ca, sa = math.cos(math.radians(4.0)), math.sin(math.radians(4.0))
    R_c = np.array([[ca, -sa, 0.0], [sa, ca, 0.0], [0.0, 0.0, 1.0]])
    transform(m, R_c @ R_x180 @ R_y)


def hang_wrap(m: gnat.NativePropMesh) -> None:
    """Modelled hanging down -Y from the grip; turned so the hang axis is +Z (`hang: [0,0,1]`)."""
    transform(m, rot_x(-math.pi / 2))


def extent(m: gnat.NativePropMesh) -> Tuple[np.ndarray, np.ndarray]:
    P = np.concatenate(m.P, axis=0)
    return P.min(axis=0), P.max(axis=0)


# ==============================================================================
# Painters: the leiwen band with its one flaw, the spiral glyphs (no human script)
# ==============================================================================

def _srgb_to_lin(c: Sequence[int]) -> np.ndarray:
    return np.power(np.asarray(c, dtype=np.float32) / 255.0, 2.2)


def _spiral_path(x0: float, y0: float, w: float, h: float, turns: int, mirror: bool) -> List[Tuple[float, float]]:
    """A squared spiral (leiwen) in a cell, winding inward from its outer corner; mirrored for the paired chirality."""
    pts = []
    left, top, right, bot = 0.08, 0.08, 0.92, 0.92
    step = (0.42 / max(turns, 1)) / 2.0
    x, y = left, bot
    pts.append((x, y))
    k = 0
    while right - left > 0.05 and bot - top > 0.05 and k < turns * 4:
        d = k % 4
        if d == 0:
            y = top
        elif d == 1:
            x = right
            left += step * 2
        elif d == 2:
            y = bot
            top += step * 2
        else:
            x = left
            right -= step * 2
            bot -= step * 2
        pts.append((x, y))
        k += 1
    out = []
    for px, py in pts:
        if mirror:
            px = 1.0 - px
        out.append((x0 + px * w, y0 + py * h))
    return out


def leiwen(n_u: int = 7, n_v: int = 1, flaw: Tuple[int, int] = (3, 0), recess: Sequence[int] = (58, 120, 96),
           line_gain: float = 1.22, recess_mix: float = 0.70, turns: int = 3, transpose: bool = False,
           rough_line: Optional[float] = None, rough_recess: Optional[float] = None,
           margin: float = 0.0) -> Callable[[np.ndarray, np.ndarray, np.ndarray], None]:
    """Paint a leiwen band: n_u x n_v squared-spiral cells (odd n_u, mirrored pairs alternating), raised lines over a
    recessed ground filled with `recess` (verdigris in bronze, oxblood in black lacquer). Exactly one cell, `flaw`, has a
    broken spiral: one stroke missing at its middle turn (DESIGN 2.2, the Lie). transpose: units run along v (a tube)."""
    def _paint(alb: np.ndarray, hgt: np.ndarray, rgh: np.ndarray) -> None:
        sh, sw = alb.shape[:2]
        W, H = (sh, sw) if transpose else (sw, sh)
        mask = Image.new("L", (W, H), 0)
        dm = ImageDraw.Draw(mask)
        my = int(H * margin)
        cw, ch = W / n_u, (H - 2 * my) / n_v
        lw = max(1, int(min(cw, ch) * 0.075))
        for iu in range(n_u):
            for iv in range(n_v):
                pts = _spiral_path(iu * cw, my + iv * ch, cw, ch, turns, mirror=(iu + iv) % 2 == 1)
                for k in range(len(pts) - 1):
                    if (iu, iv) == tuple(flaw) and k == len(pts) // 2:
                        continue                                  # the flaw: one stroke left out
                    dm.line([pts[k], pts[k + 1]], fill=255, width=lw)
                # the cell's frame lines (the band's rails)
                dm.line([(iu * cw, my + iv * ch + lw * 0.5), ((iu + 1) * cw, my + iv * ch + lw * 0.5)], fill=255, width=max(1, lw // 2))
        if my > 0:
            dm.rectangle([0, 0, W, my], fill=255)
            dm.rectangle([0, H - my, W, H], fill=255)
        mv = np.asarray(mask, dtype=np.float32) / 255.0
        if transpose:
            mv = mv.T
        mv = mv[::-1]                                             # the band's v runs bottom-up
        rec = _srgb_to_lin(recess)[None, None, :]
        alb[:] = np.where(mv[..., None] > 0.5, np.clip(alb * line_gain, 0, 1), alb * (1 - recess_mix) + rec * recess_mix)
        hgt[:] = np.clip(hgt * 0.35 + 0.25 + 0.55 * mv, 0.0, 1.0)
        if rough_line is not None:
            rgh[:] = np.where(mv > 0.5, rough_line, rgh)
        if rough_recess is not None:
            rgh[:] = np.where(mv <= 0.5, rough_recess, rgh)
    return _paint


def spiral_glyphs(n: int = 5, seed: int = 7, ink: Sequence[int] = (120, 30, 22), field: Optional[Sequence[int]] = None,
                  box: Tuple[float, float, float, float] = (0.2, 0.25, 0.8, 0.75), turn: bool = False) -> Callable:
    """Their script (DESIGN 2.4): glyphs built of small squared-spiral strokes, laid on a squared spiral path (n odd).
    Seeded; no glyph is a human letter or face; nothing anyone can read."""
    def _paint(alb: np.ndarray, hgt: np.ndarray, rgh: np.ndarray) -> None:
        sh, sw = alb.shape[:2]
        W, H = (sh, sw) if turn else (sw, sh)
        im = Image.new("L", (W, H), 0)
        d = ImageDraw.Draw(im)
        rng = random.Random(seed)
        x0, y0, x1, y1 = box[0] * W, box[1] * H, box[2] * W, box[3] * H
        gs = min((x1 - x0) / (n * 0.9), (y1 - y0) * 0.7)
        lw = max(1, int(gs * 0.10))
        for i in range(n):
            gx = x0 + (x1 - x0) * (i + 0.5) / n - gs * 0.4
            gy = y0 + (y1 - y0) * 0.5 - gs * 0.4 + (gs * 0.12 if i % 2 else -gs * 0.12)
            form = rng.randrange(5)               # serpent, memory, node, Coil, fracture, and their compounds
            pts = _spiral_path(gx, gy, gs * 0.8, gs * 0.8, 1 + rng.randrange(2), mirror=rng.random() < 0.5)
            if form == 4:
                pts = pts[: max(3, len(pts) - 2)]
            for k in range(len(pts) - 1):
                if form == 4 and k == 1:
                    continue
                d.line([pts[k], pts[k + 1]], fill=255, width=lw)
            if form in (2, 3):
                d.rectangle([gx + gs * 0.62, gy - gs * 0.1, gx + gs * 0.76, gy + gs * 0.04], fill=255)
            if form == 1:
                d.line([(gx - gs * 0.05, gy + gs * 0.85), (gx + gs * 0.85, gy + gs * 0.85)], fill=255, width=lw)
        mv = np.asarray(im, dtype=np.float32) / 255.0
        if turn:
            mv = mv.T
        mv = mv[::-1]
        if field is not None:
            fx0, fx1 = int(box[0] * sw * 0.9), int(min(sw, box[2] * sw * 1.05))
            fy0, fy1 = int((1 - box[3]) * sh * 0.9), int(min(sh, (1 - box[1]) * sh * 1.05))
            if turn:
                fx0, fx1, fy0, fy1 = int((1 - box[3]) * sw), int((1 - box[1]) * sw), int(box[0] * sh), int(box[2] * sh)
            alb[fy0:fy1, fx0:fx1] = alb[fy0:fy1, fx0:fx1] * 0.3 + _srgb_to_lin(field)[None, None, :] * 0.7
        ink_l = _srgb_to_lin(ink)[None, None, :]
        alb[:] = np.where(mv[..., None] > 0.5, ink_l, alb)
        hgt[:] = np.clip(hgt - 0.22 * mv, 0.0, 1.0)              # incised
    return _paint


# ==============================================================================
# Material shorthands (every slot names a library set)
# ==============================================================================

def M(color: str, lib: str, rough: float, metal: float = 0.0, relief: str = "", painter=None,
      strength: float = 2.4) -> Dict[str, Any]:
    d: Dict[str, Any] = {"color": color, "metallic": metal, "roughness": rough, "relief": relief, "fabric": lib,
                         "relief_strength": strength}
    if painter is not None:
        d["painter"] = painter
    return d


VERDIGRIS = (52, 124, 104)
OXBLOOD = (92, 20, 16)

BRONZE = lambda: M("#a87a3c", "metal.bronze.cast", 0.34, 0.90, "")  # noqa: E731
BRONZE_OLD = lambda: M("#8c6a3a", "metal.bronze.verdigris", 0.46, 0.78, "")  # noqa: E731
BRONZE_LEI = lambda **kw: M("#b08040", "metal.bronze.cast", 0.30, 0.90, "", leiwen(**kw), 2.0)  # noqa: E731
LACQ_BLK = lambda: M("#151212", "wood.lacquer", 0.14, 0.02, "")  # noqa: E731
LACQ_OX = lambda: M("#4a120e", "wood.lacquer.crimson", 0.16, 0.02, "")  # noqa: E731
LACQ_BLK_LEI = lambda **kw: M("#141111", "wood.lacquer", 0.14, 0.02, "", leiwen(recess=OXBLOOD, line_gain=1.0, recess_mix=0.85, **kw), 1.6)  # noqa: E731
BONE = lambda: M("#d8ccb0", "bone.ossuary", 0.46, 0.0, "")  # noqa: E731
IVORY = lambda: M("#e0d4b8", "bone.ivory", 0.36, 0.0, "")  # noqa: E731
HORN = lambda: M("#3a2c22", "bone.horn", 0.32, 0.0, "")  # noqa: E731
RAWHIDE = lambda: M("#9a7a52", "armor.lamellar.rawhide", 0.62, 0.0, "")  # noqa: E731
THONG = lambda: M("#7a5a3a", "hide.gut", 0.58, 0.0, "pleated_hakama", None, 1.2)  # noqa: E731
HIDE = lambda: M("#6a4a30", "hide.leather008", 0.66, 0.0, "")  # noqa: E731
REED = lambda: M("#b09a62", "reed.bundle", 0.70, 0.0, "pleated_hakama")  # noqa: E731
CANE = lambda: M("#b89a58", "fibre.cane", 0.50, 0.0, "")  # noqa: E731
CARAPACE = lambda: M("#3c2a20", "leather.chitin.carapace", 0.28, 0.05, "salamander_scute")  # noqa: E731
CHITIN = lambda: M("#2a2420", "organic.chitin", 0.26, 0.05, "")  # noqa: E731


# ==============================================================================
# Records
# ==============================================================================

def rec(label: str, caste: str, hand: str = "R", grip: str = "fist", kind: str = "tool", **kw) -> Dict[str, Any]:
    d: Dict[str, Any] = {"label": label, "hand": hand, "kind": kind, "grip": grip, "people": "lizardmen",
                         "culture_label": "Lizardmen", "subset": SUBSET, "caste": caste,
                         "caste_height_m": CASTE_H[caste], "caste_scale": CASTE_S[caste], "zero_iron": True}
    d.update(kw)
    return d


def export(pid: str, m: gnat.NativePropMesh, slots: List[Dict[str, Any]], meta: Dict[str, Any]) -> Dict[str, Any]:
    lo, hi = extent(m)
    meta = dict(meta)
    meta["world_length_m"] = round(float((hi - lo).max()) * meta["caste_scale"], 2)
    r = pdn._export_prop_glb(pid, m, slots, meta)
    r["src"] = "lizardmen_war_props_native"
    return r


# ==============================================================================
# The props
# ==============================================================================

def build_bronze_ji() -> Dict[str, Any]:
    """A Line warrior's ji (2.41 m caste): the ge rack's missing partner. Black-lacquered haft bound in oxblood, a
    leaf spear tip and a crescent blade cast on one socket (edge out on +Z), a hooked back tang, a pointed bronze butt."""
    m = gnat.NativePropMesh()
    # 0 black-lacquered haft; 1 oxblood bands (5); 2 cast bronze; 3 leiwen socket band; 4 rawhide lashing
    lathe_y(m, [(-0.56, 0.0005), (-0.56, 0.0135), (-0.45, 0.0150), (0.0, 0.0155), (1.16, 0.0148), (1.17, 0.0005)], n_seg=13, mat_slot=0)
    for yc in (-0.40, 0.18, 0.52, 0.86, 1.08):
        lathe_y(m, [(-0.018, 0.0150), (-0.016, 0.0162), (0.016, 0.0162), (0.018, 0.0150)], n_seg=13, mat_slot=1, offset=(0.0, yc, 0.0))
    # the butt (zun), pointed, with one leiwen collar
    lathe_y(m, [(-0.64, 0.0005), (-0.62, 0.006), (-0.57, 0.0145), (-0.545, 0.0160), (-0.535, 0.0005)], n_seg=13, mat_slot=2)
    lathe_y(m, [(-0.555, 0.0162), (-0.530, 0.0164)], n_seg=21, mat_slot=3)
    # the socket with its leiwen band (one flaw), lashed below with three rawhide turns
    lathe_y(m, [(1.130, 0.0005), (1.130, 0.0172), (1.140, 0.0178), (1.255, 0.0176), (1.27, 0.0120), (1.28, 0.0005)], n_seg=21, mat_slot=3)
    for k in range(3):
        ring(m, (0.0, 1.095 + k * 0.011, 0.0), 0.0156, 0.0028, mat_slot=4, n_u=18, n_v=6)
    # the leaf spear tip (flat in YZ, thickness along X): ridge and two edges
    n = 22
    A, B = [], []
    for i in range(n + 1):
        t = i / n
        y = 1.255 + 0.255 * t
        w = (0.014 + 0.030 * math.sin(math.pi * min(1.0, t / 0.72) * 0.5)) * (1.0 - max(0.0, (t - 0.55) / 0.45) ** 1.3)
        w = max(w, 0.0004)
        A.append((0.0, y, -w))
        B.append((0.0, y, w))
    lens_strip(m, A, B, 0.0006, 0.0006, 0.0060, 2, mid=0.5)
    # the crescent blade (ge-like hu out to +Z): outer arc the edge, inner arc the spine, tapering to points
    cy, R0, th = 1.175, 0.165, math.radians(64)
    A, B, tA = [], [], []
    for i in range(29):
        a = -th + 2 * th * i / 28
        w = 0.050 * math.cos(a / th * math.pi * 0.5) ** 0.8 + 0.0015
        A.append((0.0, cy + math.sin(a) * (R0 - w), math.cos(a) * (R0 - w)))
        B.append((0.0, cy + math.sin(a) * R0, math.cos(a) * R0))
        tA.append(0.0045)
    lens_strip(m, A, B, tA, 0.0005, 0.0040, 2, mid=0.35)
    # the neck joining crescent to socket, two lashing slots read as raised ribs
    box(m, (0.0, 1.175, 0.072), (0.0050, 0.030, 0.056), 2, bevel=0.002)
    for zz in (0.055, 0.090):
        box(m, (0.0, 1.175, zz), (0.0062, 0.033, 0.0028), 2, bevel=0.001)
    # the back tang (nei) on -Z, hooked down at its end
    poly(m, [(0.0, 1.20, -0.016), (0.0, 1.20, -0.088), (0.0, 1.17, -0.104), (0.0, 1.145, -0.100)], 0.0052, 2, n=7)
    slots = [LACQ_BLK(), LACQ_OX(), BRONZE(), BRONZE_LEI(n_u=7, n_v=2, flaw=(4, 1), turns=2), THONG()]
    return export("lzw_bronze_ji", m, slots, rec(
        "Line-Warrior Bronze Ji: Leaf Spear and Crescent on One Socket, Black-Lacquered Haft", "line", "R", "fist", "spear",
        support=[0.0, 0.30, 0.0, 0.0, 0.74, 0.0], blade=[1.01, 1.51], two_hand=True))


def build_bulwark_ram_log() -> Dict[str, Any]:
    """A Bulwark's ram (3.80 m caste): a 13-faceted lacquered log shod in bronze, seven rawhide-wrapped bronze grips
    alternating sides (the hand on the fourth), five leiwen bands, a heptagonal butting head with two mirrored spiral eyes."""
    m = gnat.NativePropMesh()
    xc, r = 0.148, 0.092
    y0, y1 = -0.70, 0.80
    # 0 the log: lacquered black over the wood, 13 facets
    part(m, lambda mm: lathe_y(mm, [(y0 + 0.02, 0.0005), (y0 + 0.02, r * 0.96), (y0 + 0.10, r), (y1 - 0.12, r * 0.97), (y1 - 0.02, r * 0.94),
                                    (y1 - 0.02, 0.0005)], n_seg=13, mat_slot=0), None, (xc, 0.0, 0.0))
    # 1 five leiwen bronze bands (each with its own flaw)
    for yc in (-0.52, -0.11, 0.11, 0.33, 0.55):
        part(m, lambda mm: lathe_y(mm, [(-0.026, r * 0.97), (-0.022, r * 1.045), (0.022, r * 1.045), (0.026, r * 0.97)], n_seg=21, mat_slot=1),
             None, (xc, yc, 0.0))
    # 2 the bronze head: a heptagonal shoe and a blunt butting face
    part(m, lambda mm: lathe_y(mm, [(y1 - 0.20, r * 0.99), (y1 - 0.18, r * 1.08), (y1 - 0.02, r * 1.10), (y1 + 0.04, r * 1.02),
                                    (y1 + 0.10, r * 0.82), (y1 + 0.125, r * 0.40), (y1 + 0.13, 0.0005)], n_seg=7, mat_slot=2), None, (xc, 0.0, 0.0))
    # two mirrored squared spiral eyes cast on the head (paired chirality), on its two faces toward +-Z
    for sz in (1.0, -1.0):
        pts = [(xc + px * 0.05 * (1 if sz > 0 else -1), y1 + 0.03 + py * 0.05, sz * r * 1.06)
               for px, py in [(-0.5, -0.5), (-0.5, 0.5), (0.5, 0.5), (0.5, -0.3), (-0.3, -0.3), (-0.3, 0.3), (0.3, 0.3), (0.3, -0.1), (-0.1, -0.1), (-0.1, 0.1)]]
        poly(m, pts, 0.0045, 2, n=6)
    # the butt shoe
    part(m, lambda mm: lathe_y(mm, [(y0 - 0.03, 0.0005), (y0 - 0.03, r * 0.70), (y0 - 0.01, r * 0.98), (y0 + 0.08, r * 1.04),
                                    (y0 + 0.09, r * 0.97)], n_seg=7, mat_slot=2), None, (xc, 0.0, 0.0))
    # 3/4 seven grips: a rawhide-wrapped bronze bar on two posts; odd indices on the hand's side (-X), even on the far side
    ys = [-0.60, -0.40, -0.20, 0.0, 0.20, 0.40, 0.60]
    for i, yg in enumerate(ys):
        ang = math.pi if i % 2 == 1 else (0.0 if i != 6 else 0.35)
        dx, dz = math.cos(ang), math.sin(ang)
        rg = r + 0.050
        gx, gz = xc + dx * rg, dz * rg
        for s in (-1.0, 1.0):
            seg(m, (xc + dx * (r - 0.01), yg + s * 0.072, dz * (r - 0.01)), (gx, yg + s * 0.072, gz), 0.0085, 2, n=8)
        seg(m, (gx, yg - 0.080, gz), (gx, yg + 0.080, gz), 0.0095, 2, n=10)
        lathe_y(m, [(-0.058, 0.0128), (-0.052, 0.0150), (0.052, 0.0150), (0.058, 0.0128)], n_seg=11, mat_slot=3, offset=(gx, yg, gz))
    # the hand grip (index 3) is at x = xc - r - 0.05: shift the whole ram so that grip sits on the origin
    gx3 = xc - (r + 0.050)
    transform(m, np.eye(3), (-gx3, 0.0, 0.0))
    slots = [M("#1c1410", "wood.log.carved", 0.30, 0.02, ""), BRONZE_LEI(n_u=13, n_v=1, flaw=(6, 0), turns=2),
             BRONZE_OLD(), RAWHIDE()]
    return export("lzw_bulwark_ram_log", m, slots, rec(
        "Bulwark Breaching Ram: Bronze-Shod Lacquered Log with Seven Grips", "bulwark", "R", "fist", "mace",
        support=[0.0, 0.36, 0.0, 0.0, 0.44, 0.0], two_hand=True))


def build_catch_pole() -> Dict[str, Any]:
    """A Drover's catch-pole (1.92 m caste): a giant-cane pole with its nodes, a rawhide noose run through a bronze eye at
    the tip, the running end down the pole through three bronze guides to a bronze cleat by the hand."""
    m = gnat.NativePropMesh()
    ytop = 1.68
    lathe_y(m, [(-0.52, 0.0005), (-0.52, 0.0150), (0.0, 0.0158), (ytop, 0.0128), (ytop + 0.01, 0.0005)], n_seg=11, mat_slot=0)
    for k in range(9):                                        # nine nodes
        yn = -0.40 + k * 0.245
        rr = 0.0158 - 0.0030 * (yn + 0.52) / (ytop + 0.52)
        ring(m, (0.0, yn, 0.0), rr, 0.0022, mat_slot=0, n_u=16, n_v=5)
    # bronze tip eye and butt cap
    lathe_y(m, [(ytop - 0.05, 0.0132), (ytop - 0.045, 0.0150), (ytop + 0.01, 0.0150), (ytop + 0.02, 0.0005)], n_seg=11, mat_slot=1)
    ring(m, (0.0, ytop + 0.04, 0.0), 0.022, 0.0050, mat_slot=1, n_u=18, n_v=6, tilt_x=math.pi / 2)
    lathe_y(m, [(-0.55, 0.0005), (-0.55, 0.012), (-0.53, 0.0165), (-0.49, 0.0165), (-0.48, 0.0150)], n_seg=11, mat_slot=2)
    # the noose: a rawhide loop beyond the tip, in the YZ plane, a little sag
    c = np.array([0.0, ytop + 0.22, 0.012])
    pts = []
    for i in range(29):
        a = -math.pi / 2 + TAU * i / 28
        pts.append((0.0, c[1] + math.sin(a) * 0.19 * (1.0 - 0.06 * math.cos(a)), c[2] + math.cos(a) * 0.15))
    pts[0] = (0.0, ytop + 0.035, 0.005)
    pts[-1] = (0.0, ytop + 0.035, -0.005)
    curve(m, pts, 0.0050, 3, n=7, sub=2, cap=True)
    # the running end down the pole, guides and cleat
    run = [(0.0, ytop + 0.03, 0.020)] + [(0.0, y, 0.022) for y in np.linspace(ytop - 0.1, 0.22, 7)] + [(0.0, 0.16, 0.030)]
    curve(m, run, 0.0035, 3, n=6, sub=2)
    for yg in (0.62, 1.04, 1.40):
        ring(m, (0.0, yg, 0.004), 0.0195, 0.0030, mat_slot=2, n_u=16, n_v=5)
    box(m, (0.0, 0.17, 0.028), (0.0050, 0.040, 0.0060), 2, bevel=0.002)
    slots = [CANE(), BRONZE(), BRONZE_LEI(n_u=5, n_v=1, flaw=(2, 0), turns=2), THONG()]
    return export("lzw_catch_pole", m, slots, rec(
        "Drover Catch-Pole: Giant Cane with a Rawhide Noose through a Bronze Eye", "drover", "R", "fist", "tool",
        support=[0.0, 0.34, 0.0, 0.0, 0.74, 0.0], two_hand=True))


def build_bronze_bolas() -> Dict[str, Any]:
    """Three cast-bronze weights on rawhide thongs from one knot. Two are nine-faceted with a leiwen girdle; the third is
    cast wrong on purpose: lopsided, eight facets and its girdle turned the other way."""
    m = gnat.NativePropMesh()
    knot = np.array([0.0, -0.02, 0.0])
    ellip(m, tuple(knot), (0.016, 0.020, 0.016), mat_slot=2, n_seg=9, n_rings=6)
    ring(m, (0.0, 0.006, 0.0), 0.018, 0.004, mat_slot=2, n_u=14, n_v=5, tilt_x=math.pi / 2)  # the thumb loop
    ends = [(-0.07, -0.44, 0.03), (0.075, -0.48, 0.02), (0.0, -0.40, -0.085)]
    for i, e in enumerate(ends):
        e = np.array(e)
        mid = knot + (e - knot) * 0.5 + np.array([0.0, 0.0, 0.012 * (i - 1)])
        curve(m, [tuple(knot), tuple(mid), tuple(e + np.array([0, 0.03, 0]))], 0.0036, 2, n=6, sub=4)
        rw = 0.029
        if i < 2:
            lathe_y(m, [(-rw, 0.0005), (-rw * 0.70, rw * 0.72), (-rw * 0.28, rw)], n_seg=9, mat_slot=0, offset=tuple(e))
            lathe_y(m, [(-rw * 0.28, rw * 1.02), (rw * 0.28, rw * 1.02)], n_seg=9, mat_slot=1, offset=tuple(e))
            lathe_y(m, [(rw * 0.28, rw), (rw * 0.70, rw * 0.72), (rw, 0.0005)], n_seg=9, mat_slot=0, offset=tuple(e))
        else:                                                # the wrong one
            def _bad(mm):
                lathe_y(mm, [(-rw * 1.15, 0.0005), (-rw * 0.8, rw * 0.66), (-rw * 0.2, rw * 0.98)], n_seg=8, mat_slot=0)
                lathe_y(mm, [(-rw * 0.2, rw * 1.0), (rw * 0.35, rw * 0.96)], n_seg=8, mat_slot=1)
                lathe_y(mm, [(rw * 0.35, rw * 0.92), (rw * 0.75, rw * 0.62), (rw * 0.9, 0.0005)], n_seg=8, mat_slot=0)
            part(m, _bad, rot_z(0.32) @ rot_x(-0.25) @ np.diag([1.18, 1.0, 0.86]), tuple(e))
        ring(m, tuple(e + np.array([0, rw * 0.98, 0])), 0.007, 0.0022, mat_slot=0, n_u=10, n_v=5)
    hang_wrap(m)
    slots = [BRONZE_OLD(), BRONZE_LEI(n_u=9, n_v=1, flaw=(5, 0), turns=1), THONG()]
    return export("lzw_bronze_bolas", m, slots, rec(
        "Drover Bronze Bolas: Three Weights, One Cast Wrong", "drover", "R", "fist", "tool", hang=[0, 0, 1]))


def build_tunnel_pick() -> Dict[str, Any]:
    """A Maker's tunnel pick (1.53 m caste): a short lacquered haft, a cast bronze head with a four-sided point on +Z and
    a narrow chisel on -Z, a leiwen eye collar and an oxblood-wrapped grip."""
    m = gnat.NativePropMesh()
    lathe_y(m, [(-0.14, 0.0005), (-0.14, 0.0160), (-0.12, 0.0175), (0.0, 0.0158), (0.40, 0.0150), (0.47, 0.0140), (0.48, 0.0005)],
            n_seg=11, mat_slot=0)
    lathe_y(m, [(-0.09, 0.0170), (-0.085, 0.0180), (0.085, 0.0175), (0.09, 0.0165)], n_seg=11, mat_slot=1)
    # the eye collar (leiwen) and the head
    lathe_y(m, [(0.375, 0.0005), (0.375, 0.0205), (0.380, 0.0225), (0.470, 0.0225), (0.476, 0.0195), (0.476, 0.0005)], n_seg=21, mat_slot=3)
    yc = 0.425
    lathe_z(m, [(0.0, 0.020), (0.06, 0.018), (0.14, 0.012), (0.22, 0.005), (0.255, 0.0005)], n_seg=4, mat_slot=2, offset=(0.0, yc, 0.0))
    part(m, lambda mm: lathe_z(mm, [(-0.0, 0.020), (-0.07, 0.016), (-0.15, 0.013), (-0.19, 0.012), (-0.195, 0.0005)], n_seg=4, mat_slot=2),
         None, (0.0, yc, 0.0))
    # flatten the chisel end: a wide thin blade at the -Z tip
    box(m, (0.0, yc, -0.185), (0.016, 0.0045, 0.014), 2, bevel=0.0015)
    slots = [LACQ_BLK(), LACQ_OX(), BRONZE_OLD(), BRONZE_LEI(n_u=7, n_v=1, flaw=(2, 0), turns=2)]
    return export("lzw_tunnel_pick", m, slots, rec(
        "Maker Tunnel Pick: Bronze Point and Chisel on a Lacquered Haft", "maker", "R", "fist", "axe", blade=[0.40, 0.45]))


def build_tunnel_pavise() -> Dict[str, Any]:
    """A Maker's tunnel pavise (1.53 m caste): low and wide for crouching in a gallery. A hexapod carapace plate on a
    rawhide back, flat along the bottom, angled shoulders, seven bone ribs, a bronze rim and a leiwen strip along the top."""
    m = gnat.NativePropMesh()
    ybot, ymid, ytop = -0.30, 0.10, 0.33
    HW, TW, TH = 0.41, 0.22, 0.014

    def hw(y: float) -> float:
        return HW if y <= ymid else HW + (TW - HW) * (y - ymid) / (ytop - ymid)

    def zf(x: float, y: float) -> float:
        return 0.050 + 0.075 * (1.0 - (x / (HW + 0.02)) ** 2) + 0.016 * (1.0 - (y / 0.33) ** 2)

    ny, nx = 18, 20
    rows, uvs, cens = [], [], []
    for i in range(ny + 1):
        t = i / ny
        y = ybot + (ytop - ybot) * t
        h = hw(y)
        cap = 0.0 if i in (0, ny) else 1.0
        sec = []
        for j in range(nx + 1):
            x = -h + 2 * h * j / nx
            sec.append((x, y, zf(x, y)))
        for j in range(nx + 1):
            x = h - 2 * h * j / nx
            sec.append((x, y, zf(x, y) - TH * cap))
        rows.append(sec)
        uvs.append([(min(j, 2 * nx + 1 - j) / (nx + 0.5), t) for j in range(2 * nx + 2)])
        cens.append((0.0, y, zf(0.0, y) - TH * 0.5))
    g = np.asarray(rows, dtype=np.float32)
    uv = np.asarray(uvs, dtype=np.float32)
    # front half the carapace (slot 0), back half rawhide (slot 1): split the grid by columns
    grid_oriented(m, g[:, : nx + 1], uv[:, : nx + 1], 0, centres=np.asarray(cens) - np.array([0, 0, 0.05]))
    grid_oriented(m, g[:, nx + 1:], uv[:, nx + 1:], 1, centres=np.asarray(cens) + np.array([0, 0, 0.05]))
    # the edge strips joining front and back (sides and the two ends)
    for col_f, col_b in ((0, 2 * nx + 1), (nx, nx + 1)):
        side = np.stack([g[:, col_f], g[:, col_b]], axis=1)
        suv = np.dstack([np.tile([0.0, 1.0], (ny + 1, 1)), np.tile(np.linspace(0, 1, ny + 1)[:, None], (1, 2))])
        grid_oriented(m, side, suv, 1, centres=np.asarray(cens))
    for row in (0, ny):
        endg = np.stack([g[row, : nx + 1], g[row, nx + 1:][::-1]], axis=0)
        grid_oriented(m, endg, np.dstack([np.tile(np.linspace(0, 1, nx + 1), (2, 1)), np.tile([[0.0], [1.0]], (1, nx + 1))]), 1)
    # bronze rim along the outline (front edge)
    outline = []
    for y in np.linspace(ybot, ytop, 12):
        outline.append((-hw(y) - 0.002, y, zf(-hw(y), y) - TH * 0.5))
    for x in np.linspace(-TW, TW, 9)[1:-1]:
        outline.append((x, ytop + 0.003, zf(x, ytop) - TH * 0.5))
    for y in np.linspace(ytop, ybot, 12):
        outline.append((hw(y) + 0.002, y, zf(hw(y), y) - TH * 0.5))
    for x in np.linspace(HW, -HW, 13)[1:-1]:
        outline.append((x, ybot - 0.003, zf(x, ybot) - TH * 0.5))
    outline.append(outline[0])
    tube(m, outline, [(0.0095, 0.0095)] * len(outline), mat_slot=2, n_seg=7, cap_ends=False)
    # seven bone ribs over the face
    for k in range(7):
        x = -0.33 + k * 0.11
        ytop_k = min(ytop, ymid + (ytop - ymid) * (HW - abs(x)) / (HW - TW)) - 0.04 if abs(x) > TW else ytop - 0.04
        pts = [(x, y, zf(x, y) + 0.004) for y in np.linspace(ybot + 0.03, ytop_k, 7)]
        curve(m, pts, 0.0075, 3, n=7, sub=2, rb=0.0045)
    # the leiwen strip across the top, between the shoulders
    pts = [(x, ytop - 0.022, zf(x, ytop - 0.022) + 0.002) for x in np.linspace(-TW + 0.01, TW - 0.01, 9)]
    curve(m, pts, 0.0045, 4, n=8, sub=2, rb=0.018)
    # the rear grip: a rawhide-wrapped bar on two bronze posts through the origin
    curve(m, [(0.0, -0.085, zf(0, -0.085) - TH), (0.0, -0.060, -0.008), (0.0, 0.060, -0.008), (0.0, 0.085, zf(0, 0.085) - TH)],
          0.0115, 5, n=10, sub=3)
    shield_left_hand_basis(m)
    slots = [CARAPACE(), RAWHIDE(), BRONZE_OLD(), BONE(), BRONZE_LEI(n_u=9, n_v=1, flaw=(3, 0), turns=1, transpose=True), HIDE()]
    return export("lzw_tunnel_pavise", m, slots, rec(
        "Maker Tunnel Pavise: Low Wide Hexapod Carapace with Seven Bone Ribs", "maker", "L", "fist", "shield", low_turn=90))


def build_relic_club() -> Dict[str, Any]:
    """An Ancient object carried as a club (a Line warrior's, 2.41 m caste): a length of ribbed Ancient conduit for the
    shaft and a dead hand-tool's housing lashed on as the head, mounted the wrong way round, bound with three bronze bands
    (leiwen, one flaw) and reed; a reed-wrapped grip. It almost makes sense."""
    m = gnat.NativePropMesh()
    # 0 the conduit: ribbed, with a coupling nut part way
    prof = [(-0.15, 0.0005), (-0.15, 0.0145)]
    for k in range(26):
        yk = -0.13 + k * 0.022
        prof += [(yk, 0.0150), (yk + 0.006, 0.0168), (yk + 0.014, 0.0150)]
    prof += [(0.45, 0.0150), (0.455, 0.0005)]
    lathe_y(m, prof, n_seg=16, mat_slot=0)
    lathe_y(m, [(0.215, 0.0150), (0.218, 0.0192), (0.252, 0.0192), (0.255, 0.0150)], n_seg=6, mat_slot=0)   # hex coupling
    # 1 the housing: a rounded white shell, its dead lens pointing back down the shaft, a trigger guard upward
    hc = (0.0, 0.53, 0.012)
    box(m, hc, (0.034, 0.085, 0.052), 1, bevel=0.012)
    box(m, (0.0, 0.60, 0.064), (0.024, 0.030, 0.012), 1, bevel=0.006)
    lathe_z(m, [(0.0, 0.020), (0.012, 0.021), (0.016, 0.015), (0.017, 0.0005)], n_seg=20, mat_slot=4, offset=(0.0, 0.48, 0.064))
    for k in range(5):                                      # vent slots
        box(m, (0.0335, 0.50 + k * 0.022, -0.012), (0.0022, 0.0045, 0.030), 4, bevel=0.0008)
    curve(m, [(0.0, 0.47, -0.040), (0.0, 0.44, -0.075), (0.0, 0.50, -0.090), (0.0, 0.56, -0.062)], 0.0048, 1, n=8, sub=3)
    # 2 three bronze bands (leiwen) clamping housing to conduit; 3 reed binding between
    for yc in (0.478, 0.532, 0.588):                        # each band hugs the housing: an ellipse round its section
        lathe_y(m, [(-0.009, 0.0005), (-0.009, 1.0), (0.009, 1.0), (0.009, 0.0005)], n_seg=21, mat_slot=2,
                offset=(0.0, yc, 0.012), scale_xz=(0.0405, 0.0600))
    for k in range(9):
        ring(m, (0.0, 0.33 + k * 0.007, 0.0), 0.0168, 0.0026, mat_slot=3, n_u=14, n_v=5)
    # the grip: reed wrap with a bronze ferrule
    lathe_y(m, [(-0.11, 0.0160), (-0.105, 0.0185), (0.105, 0.0185), (0.11, 0.0160)], n_seg=13, mat_slot=3)
    lathe_y(m, [(-0.165, 0.0005), (-0.165, 0.0150), (-0.15, 0.0180), (-0.125, 0.0180), (-0.12, 0.0150)], n_seg=7, mat_slot=5)
    slots = [M("#5a5c5e", "metal.ancient", 0.40, 0.70, ""), M("#c8c6bc", "metal.ancient.white", 0.38, 0.10, ""),
             BRONZE_LEI(n_u=11, n_v=1, flaw=(7, 0), turns=1), REED(), M("#20262a", "metal.ancient", 0.12, 0.30, ""), BRONZE_OLD()]
    return export("lzw_relic_club", m, slots, rec(
        "Relic Club: Ancient Conduit and a Dead Tool's Housing, Lashed in Bronze and Reed", "line", "R", "fist", "mace",
        blade=[0.38, 0.64], relic=True))


def build_coil_rod() -> Dict[str, Any]:
    """The Interpreter's coil rod (3.03 m caste): a bronze rod with a lacquered grip, headed by two squared spirals of
    bronze wire in mirrored chirality, joined at a bone spiral eye. One stroke of the head is broken. It does not point."""
    m = gnat.NativePropMesh()
    lathe_y(m, [(-0.34, 0.0005), (-0.34, 0.0110), (0.0, 0.0125), (0.36, 0.0110), (0.37, 0.0005)], n_seg=13, mat_slot=0)
    lathe_y(m, [(-0.10, 0.0125), (-0.095, 0.0145), (0.095, 0.0145), (0.10, 0.0125)], n_seg=13, mat_slot=1)
    # butt: a round whorl knob (carved, so round)
    lathe_y(m, [(-0.395, 0.0005), (-0.39, 0.010), (-0.375, 0.0165), (-0.355, 0.0150), (-0.345, 0.0110)], n_seg=13, mat_slot=0,
            flute_amp=0.12, flute_freq=7)
    # collar
    lathe_y(m, [(0.33, 0.0115), (0.335, 0.0150), (0.375, 0.0150), (0.38, 0.0115)], n_seg=21, mat_slot=3)
    # the head: two squared spirals, the left counter-clockwise, the right clockwise, in the YZ plane
    s = 0.095
    for side in (-1.0, 1.0):
        sp = _spiral_path(0.0, 0.0, 1.0, 1.0, 3, mirror=(side > 0))
        pts = [(0.0, 0.40 + (1.0 - py) * s * 1.2, side * 0.008 + (px - 0.5) * s + side * s * 0.5) for px, py in sp]
        # break one stroke on the right spiral (the flaw)
        if side > 0:
            k = len(pts) // 2
            poly(m, pts[: k + 1], 0.0050, 0, n=7)
            poly(m, pts[k + 1:], 0.0050, 0, n=7)
        else:
            poly(m, pts, 0.0050, 0, n=7)
        poly(m, [(0.0, 0.375, 0.0), (0.0, 0.40 + 1.2 * s * 0.08, side * (0.008 + s * 0.04))], 0.0055, 0, n=7)
    ellip(m, (0.0, 0.40 + 0.6 * s, 0.0), (0.012, 0.016, 0.016), mat_slot=2, n_seg=14, n_rings=8)
    ellip(m, (0.0, 0.40 + 0.6 * s, 0.0), (0.0135, 0.006, 0.006), mat_slot=1, n_seg=10, n_rings=6)   # the spiral pupil
    slots = [BRONZE(), LACQ_BLK(), IVORY(), BRONZE_LEI(n_u=7, n_v=1, flaw=(1, 0), turns=1)]
    return export("lzw_coil_rod", m, slots, rec(
        "Interpreter's Coil Rod: Twin Squared Spirals and a Spiral Eye in Bronze", "interpreter", "R", "fist", "staff"))


def _cleaver_outline() -> Tuple[List[Tuple[float, float, float]], List[Tuple[float, float, float]]]:
    n = 22
    A, B = [], []
    for i in range(n + 1):
        t = i / n
        y = 0.085 + 0.28 * t
        spine_z = -0.012 - 0.004 * t
        width = 0.050 + 0.088 * t ** 0.8
        if t > 0.92:
            width *= 1.0 - (t - 0.92) / 0.08 * 0.55     # the squared-off end, clipped at the tip corner
        A.append((0.0, y, spine_z))
        B.append((0.0, y, spine_z + width))
    return A, B


def build_flaying_cleaver() -> Dict[str, Any]:
    """A wide bronze flaying cleaver (a Maker's, 1.53 m caste) for BUTCHER_FALLEN: an angular broadening blade, edge on +Z,
    a leiwen strip cast along the spine, bone grip scales on the tang and a squared ring pommel."""
    m = gnat.NativePropMesh()
    A, B = _cleaver_outline()
    lens_strip(m, A, B, 0.0042, 0.0004, 0.0030, 0, mid=0.30)
    # the spine strip (leiwen, one flaw)
    curve(m, [(0.0, a[1], a[2] - 0.001) for a in A[1:-1:3]], 0.0048, 3, n=8, sub=2, rb=0.0050)
    # bolster, grip, pommel
    box(m, (0.0, 0.078, 0.012), (0.0075, 0.010, 0.030), 1, bevel=0.0025)
    lathe_y(m, [(-0.085, 0.0120), (-0.08, 0.0150), (0.0, 0.0158), (0.065, 0.0150), (0.07, 0.0125)], n_seg=9, mat_slot=2)
    for yb in (-0.060, 0.0, 0.050):
        ring(m, (0.0, yb, 0.0), 0.0158, 0.0022, mat_slot=1, n_u=14, n_v=5)
    sq = [(0.0, -0.092, -0.022), (0.0, -0.092, 0.022), (0.0, -0.132, 0.022), (0.0, -0.132, -0.022), (0.0, -0.092, -0.022)]
    poly(m, sq, 0.0055, 1, n=7, cap=False)
    slots = [M("#b88a48", "metal.bronze.cast", 0.24, 0.92, ""), BRONZE_OLD(), BONE(),
             BRONZE_LEI(n_u=1, n_v=7, flaw=(0, 3), turns=1, transpose=False)]
    return export("lzw_flaying_cleaver", m, slots, rec(
        "Wide Bronze Flaying Cleaver with a Bone Grip and Squared Ring Pommel", "maker", "R", "fist", "sword",
        blade=[0.085, 0.365], sheath="lzw_flaying_cleaver_sheath"))


def build_flaying_cleaver_sheath() -> Dict[str, Any]:
    """The cleaver's sheath: rawhide stretched over a bone-slat frame in the blade's outline, mouth at [0, 0.04, 0], the
    body down -Y, the wide end toward +Z; a bronze throat and a rawhide belt loop."""
    m = gnat.NativePropMesh()
    A, B = _cleaver_outline()
    # turn the outline down: y -> 0.04 - (y - 0.085) * 1.04, widen a little
    A2 = [(0.0, 0.04 - (a[1] - 0.085) * 1.04, a[2] - 0.006) for a in A]
    B2 = [(0.0, 0.04 - (b[1] - 0.085) * 1.04, b[2] + 0.006) for b in B]
    lens_strip(m, A2, B2, 0.0070, 0.0050, 0.0110, 0, mid=0.4)
    # bone slats along both edges
    curve(m, [(0.0, p[1], p[2] - 0.002) for p in A2[::4]], 0.0045, 1, n=7, sub=2)
    curve(m, [(0.0, p[1], p[2] + 0.002) for p in B2[::4]], 0.0040, 1, n=7, sub=2)
    # throat
    box(m, (0.0, 0.032, 0.020), (0.0125, 0.012, 0.045), 2, bevel=0.003)
    curve(m, [(0.0, 0.03, -0.022), (0.0, 0.05, -0.04), (0.0, 0.0, -0.05), (0.0, -0.03, -0.024)], 0.004, 0, n=6, sub=3)
    slots = [RAWHIDE(), BONE(), BRONZE_OLD()]
    return export("lzw_flaying_cleaver_sheath", m, slots, rec(
        "Rawhide-and-Bone Sheath for the Flaying Cleaver", "maker", "L", "fist", "sheath", for_weapon="lzw_flaying_cleaver"))


def build_lacquer_wound_pot() -> Dict[str, Any]:
    """A Tender's wound pot (1.22 m caste): a small tripod ding of cast bronze, its leiwen girdle with one flaw, two upright
    loop handles, brim-full of glossy black lacquer, a bone spatula standing in it. The wounded are sealed, not stitched."""
    m = gnat.NativePropMesh()
    c = (0.060, -0.005, 0.0)
    cx, cy, cz = c
    # bowl: outside (bronze), girdle (leiwen), inner lip
    lathe_y(m, [(-0.002, 0.0005), (0.0, 0.030), (0.012, 0.044), (0.022, 0.048)], n_seg=27, mat_slot=0, offset=c)
    lathe_y(m, [(0.022, 0.0485), (0.050, 0.0490)], n_seg=27, mat_slot=1, offset=c)
    lathe_y(m, [(0.050, 0.0490), (0.056, 0.0500), (0.058, 0.046), (0.050, 0.0440)], n_seg=27, mat_slot=0, offset=c)
    # the lacquer surface
    lathe_y(m, [(0.050, 0.0441), (0.0505, 0.0005)], n_seg=27, mat_slot=2, offset=c)
    # three legs
    for k in range(3):
        a = k * TAU / 3 + 0.3
        p0 = (cx + math.cos(a) * 0.030, cy + 0.004, cz + math.sin(a) * 0.030)
        p1 = (cx + math.cos(a) * 0.036, cy - 0.034, cz + math.sin(a) * 0.036)
        seg(m, p0, p1, 0.0068, 0, 0.0050, n=7)
    # two loop handles on the rim, squared
    for s in (1.0, -1.0):
        z0 = s * 0.046
        poly(m, [(cx - 0.014, cy + 0.054, z0), (cx - 0.014, cy + 0.078, z0), (cx + 0.014, cy + 0.078, z0), (cx + 0.014, cy + 0.054, z0)],
             0.0040, 0, n=6)
    # the bone spatula leaning in the pot
    part(m, lambda mm: (lathe_y(mm, [(0.0, 0.0005), (0.002, 0.0045), (0.12, 0.0042), (0.125, 0.0005)], n_seg=8, mat_slot=3),
                        box(mm, (0.0, 0.0, 0.0), (0.0035, 0.020, 0.011), 3, bevel=0.002)),
         rot_z(-0.35), (cx - 0.006, cy + 0.028, cz + 0.006))
    slots = [BRONZE_OLD(), BRONZE_LEI(n_u=9, n_v=1, flaw=(6, 0), turns=1), M("#060505", "wood.lacquer", 0.05, 0.02, ""), BONE()]
    return export("lzw_lacquer_wound_pot", m, slots, rec(
        "Tender's Wound Pot: Bronze Tripod of Black Lacquer and a Bone Spatula", "tender", "L", "flat", "tool",
        upright=[0, 1, 0]))


def build_bolt_case() -> Dict[str, Any]:
    """A Drover crossbowman's bolt case (1.92 m caste), worn at the hip (kind `sheath`): a heptagonal black-lacquered case
    with an oxblood leiwen band (one flaw), a cartouche of their spiral glyphs, a bronze rim and chape, and seven bolts
    (bone-vaned reed shafts) standing in its mouth, heads down in the venom."""
    m = gnat.NativePropMesh()
    top, bot = 0.040, -0.33
    lathe_y(m, [(bot, 0.0005), (bot, 0.030), (top - 0.10, 0.034), (top, 0.036), (top + 0.002, 0.0005)], n_seg=7, mat_slot=0)
    lathe_y(m, [(top - 0.085, 0.0345), (top - 0.040, 0.0358)], n_seg=7, mat_slot=1)               # the leiwen band
    lathe_y(m, [(-0.24, 0.0322), (-0.14, 0.0332)], n_seg=7, mat_slot=2)                           # the glyph cartouche
    lathe_y(m, [(top - 0.012, 0.0362), (top - 0.008, 0.0385), (top + 0.004, 0.0385), (top + 0.006, 0.0340)], n_seg=7, mat_slot=3)
    lathe_y(m, [(bot - 0.012, 0.0005), (bot - 0.010, 0.018), (bot, 0.0315), (bot + 0.02, 0.0318)], n_seg=7, mat_slot=3)
    # rawhide suspension loop to the belt
    curve(m, [(0.0, top - 0.02, -0.036), (0.0, top + 0.02, -0.050), (0.0, top - 0.06, -0.056), (0.0, top - 0.09, -0.036)], 0.0045, 4, n=6, sub=3)
    # seven bolts
    for k in range(7):
        a = k * TAU / 7
        r = 0.0 if k == 0 else 0.019
        bx, bz = math.cos(a) * r, math.sin(a) * r
        h = top + 0.075 + 0.010 * ((k * 3) % 5) / 4
        seg(m, (bx, top - 0.06, bz), (bx, h, bz), 0.0040, 5, n=6)
        for v in range(3):                                   # three bone vanes
            va = a + v * TAU / 3
            box(m, (bx + math.cos(va) * 0.0055, h - 0.022, bz + math.sin(va) * 0.0055), (0.0008, 0.018, 0.0035), 6,
                R=rot_y(-va), bevel=0.0005)
    slots = [LACQ_BLK(), LACQ_BLK_LEI(n_u=7, n_v=1, flaw=(5, 0), turns=2),
             M("#151212", "wood.lacquer", 0.14, 0.02, "", spiral_glyphs(5, seed=20, ink=(140, 34, 24), field=(40, 14, 12),
                                                                          box=(0.12, 0.15, 0.88, 0.85)), 1.4),
             BRONZE_OLD(), THONG(), REED(), IVORY()]
    return export("lzw_bolt_case", m, slots, rec(
        "Drover Crossbowman's Lacquered Bolt Case: Seven Venom Bolts", "drover", "L", "fist", "sheath",
        for_weapon="msh_lizardman_crossbow"))


def build_plunder_sack() -> Dict[str, Any]:
    """A raid's plunder sack (a Drover's, 1.92 m caste): a rawhide net, thirteen meridians and nine rings knotted where they
    cross, gathered at the neck, holding raided human iron tools rusting because their takers cannot mend iron: an axe
    head, a sickle, a hammer, a saw blade and a mattock, with their wooden helves."""
    m = gnat.NativePropMesh()
    cy, ry, rr = -0.27, 0.20, 0.155

    def surf(theta: float, phi: float) -> Tuple[float, float, float]:
        # a sagging sack: wider low, the neck at the top
        y = cy + ry * math.cos(theta)                      # theta 0 at the neck, pi at the bottom
        rad = rr * math.sin(theta) * (1.0 + 0.09 * (1 - math.cos(theta)))
        return (math.cos(phi) * rad, y, math.sin(phi) * rad)

    for k in range(13):                                      # meridians
        phi = k * TAU / 13
        pts = [surf(th, phi) for th in np.linspace(0.12, math.pi - 0.18, 14)]
        pts = [(0.0, -0.05, 0.0)] + pts
        curve(m, pts, 0.0028, 2, n=6, sub=2)
    for th in np.linspace(0.55, 2.80, 9):                    # rings
        pts = [surf(th, ph) for ph in np.linspace(0, TAU, 22)]
        tube(m, pts, [(0.0026, 0.0026)] * len(pts), mat_slot=2, n_seg=6, cap_ends=False)
    pts = [surf(math.pi - 0.18, ph) for ph in np.linspace(0, TAU, 15)]
    tube(m, pts, [(0.0036, 0.0036)] * len(pts), mat_slot=2, n_seg=6, cap_ends=False)
    # the neck: gathered and wrapped, the carrying loop up to the fist
    lathe_y(m, [(-0.085, 0.006), (-0.075, 0.016), (-0.040, 0.014), (-0.030, 0.006)], n_seg=9, mat_slot=2)
    ring(m, (0.0, 0.0, 0.0), 0.024, 0.0042, mat_slot=2, n_u=16, n_v=6, tilt_x=math.pi / 2)
    seg(m, (0.0, -0.024, 0.0), (0.0, -0.040, 0.0), 0.006, 2, n=6)
    # the iron: 0 rusted iron, 1 pitted iron, 3 wood helves
    # axe head
    box(m, (0.03, -0.30, 0.05), (0.012, 0.045, 0.055), 0, R=rot_y(0.6) @ rot_z(0.3), bevel=0.004)
    seg(m, (0.02, -0.33, 0.02), (-0.10, -0.20, -0.04), 0.012, 3, n=8)
    seg(m, (-0.10, -0.20, -0.04), (-0.19, -0.13, -0.08), 0.011, 3, n=8)       # helve poking out through the net
    # sickle: a flat curved iron blade
    sk = [(0.04 + 0.08 * math.cos(a), -0.40 + 0.07 * math.sin(a), -0.05) for a in np.linspace(-0.2, 2.6, 9)]
    curve(m, sk, 0.0035, 1, n=6, sub=2, rb=0.012)
    seg(m, sk[0], (0.17, -0.42, -0.02), 0.010, 3, n=7)
    # hammer
    box(m, (-0.06, -0.22, 0.07), (0.016, 0.016, 0.045), 1, R=rot_x(0.5), bevel=0.004)
    seg(m, (-0.06, -0.23, 0.07), (-0.02, -0.38, 0.00), 0.0095, 3, n=7)
    # saw blade: a thin rusted plate with teeth along an edge
    box(m, (0.0, -0.34, -0.06), (0.10, 0.028, 0.0018), 0, R=rot_y(0.4) @ rot_z(-0.2), bevel=0.0008)
    for t in range(11):
        box(m, (-0.09 + t * 0.018, -0.372, -0.06), (0.004, 0.006, 0.0016), 0, R=rot_y(0.4) @ rot_z(-0.2 + 0.8), bevel=0.0005)
    # mattock head
    box(m, (-0.05, -0.38, -0.02), (0.07, 0.014, 0.018), 1, R=rot_z(0.7), bevel=0.004)
    hang_wrap(m)
    slots = [M("#6a3a22", "metal.rust.heavy", 0.78, 0.35, ""), M("#3c3836", "metal.iron.pitted", 0.58, 0.72, ""),
             THONG(), M("#6a4a2c", "wood.carved", 0.66, 0.0, "")]
    r = export("lzw_plunder_sack", m, slots, rec(
        "Raid Plunder Sack: Rawhide Net of Raided Iron Tools (rusting, unmended)", "drover", "L", "fist", "tool",
        hang=[0, 0, 1], carry=True))
    r["zero_iron"] = False                                  # the one exception: the contents are human iron
    r["holds"] = "plunder_iron_tools"
    return r


BUILDERS: Dict[str, Callable[[], Dict[str, Any]]] = {
    "lzw_bronze_ji": build_bronze_ji,
    "lzw_bulwark_ram_log": build_bulwark_ram_log,
    "lzw_catch_pole": build_catch_pole,
    "lzw_bronze_bolas": build_bronze_bolas,
    "lzw_tunnel_pick": build_tunnel_pick,
    "lzw_tunnel_pavise": build_tunnel_pavise,
    "lzw_relic_club": build_relic_club,
    "lzw_coil_rod": build_coil_rod,
    "lzw_flaying_cleaver": build_flaying_cleaver,
    "lzw_flaying_cleaver_sheath": build_flaying_cleaver_sheath,
    "lzw_lacquer_wound_pot": build_lacquer_wound_pot,
    "lzw_bolt_case": build_bolt_case,
    "lzw_plunder_sack": build_plunder_sack,
}


# ==============================================================================
# Activity bindings (both activities.json twins). ctx.role is the person's tier (godot/krator/sim_crowd.gd), so
# `by_role` keyed by a tier is the per-tier binding; `by_people.lizardmen` is the default for any Lizardman.
# The war tiers (bulwark_breacher, tunnel_sapper, raid_drover, tender_field_carrier, interpreter_war_seer) are the scope's
# 2.1 tiers, which the fits pass adds; their bindings wait here for them. Each row: (activity, role or None, prop, clips).
# ==============================================================================

JI = {"R": "lzw_bronze_ji", "both": True}
RAM = {"R": "lzw_bulwark_ram_log", "both": True}
SAPPER = {"R": "lzw_tunnel_pick", "L": "lzw_tunnel_pavise"}
RAIDER = {"R": "lzw_bronze_bolas", "L": "lzw_plunder_sack"}
BUTCHER = {"R": "lzw_flaying_cleaver", "L": "lzw_flaying_cleaver_sheath"}
XBOW = {"R": "msh_lizardman_crossbow", "L": "lzw_bolt_case", "both": True}

BINDINGS: List[Tuple[str, Optional[str], Dict[str, Any], Optional[List[str]]]] = [
    ("DRILL", None, JI, ["spear_thrust", "guard_spear_rest"]),
    ("DRILL", "ge_halberd_phalanx", JI, ["spear_thrust", "guard_spear_rest"]),
    ("DRILL", "bulwark_breacher", RAM, ["shield_push", "push"]),          # the breach
    ("DRILL", "komodo_juggernaut", RAM, ["shield_push", "push"]),
    ("GUARD", None, JI, ["guard_spear_rest"]),
    ("GUARD", "ge_halberd_phalanx", JI, ["guard_spear_rest"]),
    ("GUARD", "basilisk_stalker", {"R": "lzw_relic_club"}, ["combat_idle"]),
    ("GUARD", "tunnel_sapper", SAPPER, ["ual_crouch", "combat_idle"]),
    ("GUARD", "bulwark_breacher", RAM, ["combat_idle"]),
    ("SAP", None, SAPPER, ["quarry_pick_face", "dig", "ual_crouch"]),
    ("SAP", "tunnel_sapper", SAPPER, ["quarry_pick_face", "dig", "ual_crouch"]),
    ("SAP", "iguana_fisher", SAPPER, ["quarry_pick_face", "dig"]),
    ("SAP", "calamine_crucible_founder", SAPPER, ["quarry_pick_face", "dig"]),
    ("RAID_DRIVE", None, RAIDER, ["walk_herd_goad", "walk_sack"]),
    ("RAID_DRIVE", "raid_drover", {"R": "lzw_catch_pole", "both": True}, ["walk_herd_goad", "walk"]),
    ("RAID_DRIVE", "gila_venom_spitter", RAIDER, ["walk_herd_goad", "walk_sack", "throw"]),
    ("BUTCHER_FALLEN", None, BUTCHER, ["kneel", "ual_chop"]),
    ("BUTCHER_FALLEN", "iguana_fisher", BUTCHER, ["kneel", "ual_chop"]),
    ("BUTCHER_FALLEN", "calamine_crucible_founder", BUTCHER, ["kneel", "ual_chop"]),
    ("FIELD_TREAT", None, {"L": "lzw_lacquer_wound_pot"}, ["kneel"]),
    ("FIELD_TREAT", "tender_field_carrier", {"L": "lzw_lacquer_wound_pot"}, ["kneel"]),
    ("FIELD_TREAT", "skink_forager", {"L": "lzw_lacquer_wound_pot"}, ["kneel"]),
    ("ARCHERY", None, XBOW, ["voth_tufek_kneel_aim_fire", "reload_kneel", "walk_shoot"]),     # a crossbow: the rifle's clips,
    ("ARCHERY", "gila_venom_spitter", XBOW, ["voth_tufek_kneel_aim_fire", "reload_kneel", "walk_shoot"]),  # not the bow's
    ("IDLE", "interpreter_war_seer", {"R": "lzw_coil_rod"}, ["idle"]),     # the seer's stillness: it remembers
    ("IDLE", "tuatara_crest_priest", {"R": "lzw_coil_rod"}, ["idle"]),
]

# Minimal entries for keys still absent when we bind (the raids builder owns their definitions; never overwritten here).
NEW_ACTIVITIES: Dict[str, Dict[str, Any]] = {
    "DRILL": {"clips": ["combat_idle"], "about": "weapons drill"},
    "GUARD": {"clips": ["ual_arms_folded"], "about": "standing guard"},
    "SAP": {"clips": ["dig", "quarry_pick_face", "ual_crouch"], "about": "tunnel digging and countermining",
            "gap": "a crouched pick stroke in a low gallery"},
    "RAID_DRIVE": {"clips": ["walk_herd_goad", "walk"], "about": "driving off raided livestock"},
    "BUTCHER_FALLEN": {"clips": ["kneel", "ual_chop"], "about": "butchering the fallen for hide and bone (Lizardmen; off-screen or by implication)",
                       "gap": "kneeling over a body, out of close-up"},
    "FIELD_TREAT": {"clips": ["kneel"], "about": "treating the wounded in the field", "gap": "kneeling to dress a wound"},
    "ARCHERY": {"clips": ["bow_draw", "bow_shot", "bow_scan"], "about": "shooting at the butts or on watch"},
}


# ==============================================================================
# Registration (upsert by id, the file read fresh and written at once)
# ==============================================================================

def _dump_like(data: Any, raw: str) -> str:
    for ea in (True, False):
        if json.dumps(json.loads(raw), indent=1, ensure_ascii=ea) + "\n" == raw:
            return json.dumps(data, indent=1, ensure_ascii=ea) + "\n"
        if json.dumps(json.loads(raw), indent=1, ensure_ascii=ea) == raw:
            return json.dumps(data, indent=1, ensure_ascii=ea)
    return json.dumps(data, indent=1, ensure_ascii=True) + "\n"


def register_props(records: List[Dict[str, Any]]) -> None:
    raw = NATIVE_PROPS.read_text(encoding="utf-8")
    data = json.loads(raw)
    props = data["props"]
    idx = {p.get("id"): i for i, p in enumerate(props)}
    added = updated = 0
    for r in records:
        if r["id"] in idx:
            props[idx[r["id"]]] = r
            updated += 1
        else:
            props.append(r)
            idx[r["id"]] = len(props) - 1
            added += 1
    NATIVE_PROPS.write_text(_dump_like(data, raw), encoding="utf-8", newline="\n")
    print(f"[register] godot_native_props.json: {added} added, {updated} updated")


def bind_activities() -> None:
    for path in ACT_TWINS:
        raw = path.read_text(encoding="utf-8")
        data = json.loads(raw)
        A = data["activities"]
        made = []
        for aid, entry in NEW_ACTIVITIES.items():
            if aid not in A:
                A[aid] = json.loads(json.dumps(entry))
                made.append(aid)
        for aid, role, prop, clips in BINDINGS:
            e = A[aid]
            assert "alias" not in e, f"{aid} is an alias: bind its target"
            o: Dict[str, Any] = {"prop": dict(prop)}
            if clips:
                o["clips"] = list(clips)
            if role is None:
                e.setdefault("by_people", {})["lizardmen"] = o
            else:
                e.setdefault("by_role", {})[role] = o
        path.write_text(_dump_like(data, raw), encoding="utf-8", newline="\n")
        print(f"[bind] {path.relative_to(REPO)}: {len(BINDINGS)} bindings, new ids {made or 'none'}")


# ==============================================================================

def main() -> None:
    args = sys.argv[1:]
    only = [a for a in args if a.startswith("lzw_")]
    t0 = time.perf_counter()
    if "--register-only" in args:
        man = json.loads(MANIFEST_OUT.read_text(encoding="utf-8"))
        register_props(man["props"])
        bind_activities()
        return
    assert set(BUILDERS) == set(ALL_IDS)
    props = []
    for pid, fn in BUILDERS.items():
        if only and pid not in only:
            continue
        props.append(fn())
        print(f"  built {pid}  ({props[-1]['world_length_m']} m at the {props[-1]['caste']} caste)")
    for r in props:
        gp = OUT_PROPS_DIR / f"{r['id']}.glb"
        assert gp.is_file() and gp.stat().st_size > 1024, gp
        pdn.assert_glb_100pct_pbr(gp)
    if not only:
        man = {"module": "lizardmen_war_props", "culture": "lizardmen", "prop_count": len(props),
               "compile_seconds": round(time.perf_counter() - t0, 2),
               "total_glb_mb": round(sum((OUT_PROPS_DIR / f"{r['id']}.glb").stat().st_size for r in props) / 1048576.0, 2),
               "props": props}
        MANIFEST_OUT.parent.mkdir(parents=True, exist_ok=True)
        MANIFEST_OUT.write_text(json.dumps(man, indent=1) + "\n", encoding="utf-8", newline="\n")
        print(f"[OK] {len(props)} props ({man['total_glb_mb']} MB) -> {MANIFEST_OUT.relative_to(REPO)}")
        if "--register" in args:
            register_props(props)
            bind_activities()


if __name__ == "__main__":
    main()
