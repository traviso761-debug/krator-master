#!/usr/bin/env python3
"""Godot-native 1K PBR hand props for the Xanadu guilds and merchant houses (`xg_`, 30 props).

The scope is `settlements/xanadu/GUILDS-FITS-PROPS-SCOPE.md` section 3: the goldsmiths', spicers', alchemists' and masons'
tools, the weavers' and dyers', the lacquerer's, the cacao and tea hands', the prayer-wheel works' punch, the money and
office props (purse, changer's tray, the factor's ledger of the Fifth, the toll seal), the three houses' ledger, plaque and
tally, and the salvagers' cutting bar.

    python3 godot/tools/godot_native_garments/xanadu_guild_props_native.py              # build the GLBs and the manifest
    python3 godot/tools/godot_native_garments/xanadu_guild_props_native.py --register   # ... and upsert the props rows
    python3 godot/tools/godot_native_garments/xanadu_guild_props_native.py --bind       # ... and the activity bindings
    python3 godot/tools/godot_native_garments/xanadu_guild_props_native.py --register --bind --only xg_qud_purse

Writes `godot/data/characters/pieces/props/<id>.glb` (gitignored, like every piece: rerun this to make them) and
`out/xanadu_guild_props_manifest.json`. `--register` upserts the 30 rows by id into
`godot/data/characters/godot_native_props.json`; `--bind` sets this builder's keys (by_people `xanadu`, by_role on the
scope's tier ids, by_trade on the guilds) in both `activities.json` twins. Both read the file fresh, change only this
builder's entries and write it back at once in the file's own format: other builders edit the same files.

The prop kernel (mesh, library PBR bands, the 1K exporter) is `pilgrimage_diplomacy_props_native.py`'s, imported, not
copied; the Sultanate's script and its eight-spoked wheel are `godot/tools/build_xanadu_oidong_trailside_kit.py`'s
rasteriser (`lore/tongues-of-krator.html`). No English anywhere: guild marks are motifs, ledgers carry the script.

Grip frames (`.claude/skills/character-modeling/references/arms-props-and-godot-native.md`): the origin is the grip;
in the right hand +Y runs past the thumb, +Z along the curled knuckles (a hammer's face), +X out of the palm. In the left
hand +Y runs past the little finger, so a left-hand chisel or punch has its struck end at -Y and its edge at +Y. A prop
with `upright` turns the wrist to keep that axis up (a left-hand one is modelled as for the right). A prop that `hang`s
hangs from a bail along the grip's Y, its body down +Z; a prop laid on the open palm (`grip: flat`) rises along +X with
`upright: [1, 0, 0]`.
"""
from __future__ import annotations

import json
import math
import sys
import time
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Sequence, Tuple

import numpy as np
from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
for _p in (str(HERE), str(GODOT_DIR / "tools")):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import pilgrimage_diplomacy_props_native as pdp  # noqa: E402
from _trailside_pbr import assert_glb_100pct_pbr  # noqa: E402
from build_xanadu_oidong_trailside_kit import XAN_CONS, draw_eight_spoked_wheel, draw_xanadui_aksara  # noqa: E402

gnat = pdp.gnat
TAU = 2.0 * math.pi
MANIFEST_OUT = HERE / "out" / "xanadu_guild_props_manifest.json"
NATIVE_PROPS = GODOT_DIR / "data" / "characters" / "godot_native_props.json"
ACTIVITIES = [REPO_ROOT / "core" / "charactermodels" / "data" / "activities.json",
              GODOT_DIR / "data" / "characters" / "activities.json"]

XG_IDS: List[str] = [
    # goldsmith
    "xg_chasing_hammer", "xg_burnisher", "xg_gold_leaf_book", "xg_mouth_blowpipe", "xg_ring_mandrel",
    # spicer
    "xg_spice_scoop", "xg_saffron_casket", "xg_spice_balance", "xg_mortar_pestle",
    # alchemist
    "xg_alembic_flask", "xg_crucible_tongs", "xg_reagent_vial",
    # mason
    "xg_mason_mallet", "xg_bolster_chisel", "xg_plumb_bob",
    # weaver and dyer
    "xg_dye_stick", "xg_silk_skein", "xg_brocade_shuttle",
    # lacquerer, cacao and tea, wheelwright
    "xg_lacquer_brush", "xg_cacao_paddle", "xg_tea_picking_basket", "xg_repousse_punch",
    # money and office
    "xg_qud_purse", "xg_changers_tray", "xg_factor_fifth_ledger", "xg_toll_seal",
    # houses
    "xg_tears_counting_ledger", "xg_deviser_licence_plaque", "xg_twohorns_badge_tally",
    # salvage
    "xg_salvage_cutting_bar",
]
# the kernel's exporter checks ids against its own list: admit ours
for _i in XG_IDS:
    if _i not in pdp.EXPECTED_34_PROPS:
        pdp.EXPECTED_34_PROPS.append(_i)

CULTURE = "Xanadu (Guilds & Merchant Houses)"
SUBSET = "Xanadu Guilds & Merchant Houses"


# ==============================================================================
# 1. MATERIALS: every slot a library set (core/materials/library), its colour a tint over the set's own drift
# ==============================================================================

def M(color: str, fabric: str, metallic: float = 0.0, roughness: float = 0.5, relief: str = "", **kw: Any) -> Dict[str, Any]:
    d = {"color": color, "fabric": fabric, "metallic": metallic, "roughness": roughness, "relief": relief}
    d.update(kw)
    return d


GOLD = M("#e2b444", "metal.gold", 0.95, 0.20)
GOLD_LEAF = M("#ecc254", "metal.gold.sheet.beaten", 0.96, 0.16)
BRASS = M("#c99a46", "metal.brass.burnished", 0.92, 0.26)
BRONZE = M("#a8783a", "metal.bronze.cast", 0.90, 0.32)
COPPER = M("#c4744a", "metal.copper.mantra", 0.92, 0.28)
STEEL = M("#9a9ea4", "metal.steel.hammered", 0.92, 0.30)
IRON = M("#55575a", "metal.iron", 0.86, 0.52)
IRON_PIT = M("#4a4644", "metal.iron.pitted", 0.80, 0.62)
RUST = M("#7a4a2c", "metal.rust.fine", 0.40, 0.78)
SILVER = M("#d4d6d8", "metal.paktong.brushed", 0.94, 0.22)
WALNUT = M("#6a4428", "wood.carved", 0.0, 0.46)
BOXWOOD = M("#c8a064", "wood.carved", 0.0, 0.42)
LIGNUM = M("#4a2c1c", "wood.mahogany", 0.0, 0.40)
ASHWOOD = M("#b89a72", "wood.timber", 0.0, 0.58)
LACQUER_BLACK = M("#1c1412", "wood.lacquer", 0.0, 0.14)
LACQUER_RED = M("#9c1c16", "wood.lacquer.crimson", 0.0, 0.10)
LEATHER = M("#6a3c22", "leather.polished", 0.0, 0.46)
LEATHER_DARK = M("#2e1c14", "leather.polished", 0.0, 0.40)
HIDE = M("#8a5a34", "leather.buckskin", 0.0, 0.70)
PARCHMENT = M("#eadcc0", "paper.parchment", 0.0, 0.62)
SILK_SAFFRON = M("#d8901e", "cloth.silk", 0.0, 0.40, "pleated_hakama")
SILK_MAROON = M("#6a1a20", "cloth.silk", 0.0, 0.44)
SILK_MADDER = M("#a82a22", "cloth.silk", 0.0, 0.42)
GOLD_THREAD = M("#e4b84a", "cloth.silk.golden_cable", 0.80, 0.28)
INDIGO_SILK = M("#20305e", "cloth.silk", 0.0, 0.40)
COTTON = M("#ddd2bc", "cloth.cotton.coarse", 0.0, 0.80)
ROPE = M("#b89a6a", "fibre.rope.twist", 0.0, 0.74)
WICKER = M("#9a8a5a", "fibre.wicker", 0.0, 0.70)
CANE = M("#c4a26a", "fibre.cane", 0.0, 0.56)
HORN = M("#3a2a1e", "bone.horn", 0.0, 0.30)
IVORY = M("#e8dcc4", "bone.ivory", 0.0, 0.30)
GLASS = M("#7c9e96", "glass.clear", 0.10, 0.04)
GLASS_GREEN = M("#3a8a6a", "glass.bottle", 0.0, 0.06)
GLASS_BLUE = M("#2a5aa0", "glass.bottle", 0.0, 0.06)
AGATE = M("#7a2a1e", "stone.basalt.polished", 0.0, 0.08)
TOUCHSTONE = M("#1a1a1c", "stone.marble.black", 0.0, 0.34)
CRUCIBLE_CLAY = M("#5a4a40", "ceramic.terracotta.sooty", 0.0, 0.80)
WAX_RED = M("#b4241c", "wax.candle", 0.0, 0.26)
CORK = M("#9a7448", "wood.softwood", 0.0, 0.80)
SAFFRON_SPICE = M("#9a1a0c", "cloth.silk.slub", 0.0, 0.80)
SPICE_OCHRE = M("#c88a2a", "cloth.cotton.coarse", 0.0, 0.90)
TEA_LEAF = M("#4a6a2a", "foliage.tea.clipped", 0.0, 0.60)
CACAO_MASH = M("#4a2a18", "wood.carved", 0.0, 0.40)
INDIGO_WOOD = M("#2a3450", "wood.timber", 0.0, 0.50)
VERMILION_PASTE = M("#a8281c", "wax.candle", 0.0, 0.62)
MOLTEN = M("#ffcc66", "metal.gold", 0.40, 0.20, emissive="#ff9a20", emissive_energy=3.2)


def _check_library(slots: Sequence[Dict[str, Any]]) -> None:
    """Loud: every slot's set must be a real image, not an LFS pointer (`git lfs pull --include=...`)."""
    for s in slots:
        fab = s.get("fabric")
        assert fab, f"slot without a library set: {s}"
        d = pdp.LIBRARY_ROOT / str(fab)
        ok = False
        for fn in ("albedo.jpg", "albedo.png"):
            p = d / fn
            if p.is_file() and p.stat().st_size > 512:
                with open(p, "rb") as fb:
                    ok = not fb.read(64).startswith(b"version https://git-lfs")
            if ok:
                break
        assert ok, f"library set {fab} is missing or an LFS pointer: git lfs pull --include='core/materials/library/{fab}/*'"


# ==============================================================================
# 2. GEOMETRY: lathes on any axis, oriented boxes, rect lofts, tubes (all faced outward)
# ==============================================================================

_AX = {"x": (1, 0, 2), "y": (0, 1, 2), "z": (0, 2, 1)}   # (index of r*cos, index of h, index of r*sin)


def _flip_last(m: Any) -> None:
    m.N[-1] = -m.N[-1]
    m.T[-1] = m.T[-1][:, [0, 2, 1]]


def lathe(m: Any, prof: Sequence[Tuple[float, float]], slot: int, axis: str = "y", off: Sequence[float] = (0, 0, 0),
          n: int = 20, sc: Tuple[float, float] = (1.0, 1.0), flute: float = 0.0, ff: int = 8, phase: float = 0.0) -> None:
    """A surface of revolution: prof is [(h, r), ...] along the axis; sc scales the two radial directions."""
    ic, ih, is_ = _AX[axis]
    R, C = len(prof), n + 1
    grid = np.zeros((R, C, 3), np.float32)
    uvs = np.zeros((R, C, 2), np.float32)
    uv2 = np.zeros((R, C, 2), np.float32)
    for i, (h, r) in enumerate(prof):
        v = i / float(max(R - 1, 1))
        for j in range(C):
            a = (j % n) * TAU / n + phase
            fl = 1.0 + flute * math.cos(ff * a)
            p = [0.0, 0.0, 0.0]
            p[ic] = math.cos(a) * r * sc[0] * fl
            p[ih] = h
            p[is_] = math.sin(a) * r * sc[1] * fl
            grid[i, j] = (off[0] + p[0], off[1] + p[1], off[2] + p[2])
            uvs[i, j] = (j / float(n), v)
            uv2[i, j] = (0.0, 2.0 * v - 1.0)
    m._append_grid(grid, uvs, slot, uv2s=uv2)
    rad = m.P[-1] - np.asarray(off, np.float32)
    rad[:, ih] = 0.0
    if float((rad * m.N[-1]).sum()) < 0.0:
        _flip_last(m)


def cyl(m: Any, h0: float, h1: float, r0: float, r1: Optional[float], slot: int, axis: str = "y",
        off: Sequence[float] = (0, 0, 0), n: int = 18, sc: Tuple[float, float] = (1.0, 1.0)) -> None:
    """A capped cylinder or cone frustum, hard-edged at both caps (repeated rim rows)."""
    r1 = r0 if r1 is None else r1
    prof = [(h0, 0.0003), (h0, r0), (h0, r0), (h1, r1), (h1, r1), (h1, 0.0003)]
    lathe(m, prof, slot, axis, off, n, sc)


def sphere(m: Any, c: Sequence[float], r: Sequence[float], slot: int, n: int = 16, rings: int = 10, axis: str = "y") -> None:
    rx, ry, rz = r
    prof = []
    for i in range(rings + 1):
        ph = -0.5 * math.pi + math.pi * i / rings
        prof.append((math.sin(ph), max(0.0006, math.cos(ph))))
    ic, ih, is_ = _AX[axis]
    rr = [rx, ry, rz]
    lathe(m, [(h * rr[ih], r_) for h, r_ in prof], slot, axis, c, n, (rr[ic], rr[is_]))


_UVQ = np.array([[[0.0, 0.0], [1.0, 0.0]], [[0.0, 1.0], [1.0, 1.0]]], np.float32)
_UV2Q = np.array([[[-1.0, -1.0], [1.0, -1.0]], [[-1.0, 1.0], [1.0, 1.0]]], np.float32)


def obox(m: Any, c: Sequence[float], a0: Sequence[float], a1: Sequence[float], a2: Sequence[float], slot: int) -> None:
    """A box on three half-extent vectors. Face fi's texture runs u along a[fi+1], v along a[fi+2]."""
    axes = [np.asarray(a0, np.float64), np.asarray(a1, np.float64), np.asarray(a2, np.float64)]
    cc = np.asarray(c, np.float64)
    for fi in range(3):
        u, v = axes[(fi + 1) % 3], axes[(fi + 2) % 3]
        for sgn in (1.0, -1.0):
            out = sgn * axes[fi]
            fc = cc + out
            quad = np.array([[fc - u - v, fc + u - v], [fc - u + v, fc + u + v]], np.float32)
            m._append_grid(quad, _UVQ, slot, uv2s=_UV2Q)
            if float((m.N[-1] * out.astype(np.float32)).sum()) < 0.0:
                _flip_last(m)


def box(m: Any, c: Sequence[float], h: Sequence[float], slot: int) -> None:
    obox(m, c, (h[0], 0, 0), (0, h[1], 0), (0, 0, h[2]), slot)


def rot_vec(v: Sequence[float], axis: str, ang: float) -> Tuple[float, float, float]:
    x, y, z = v
    ca, sa = math.cos(ang), math.sin(ang)
    if axis == "x":
        return (x, y * ca - z * sa, y * sa + z * ca)
    if axis == "y":
        return (x * ca + z * sa, y, -x * sa + z * ca)
    return (x * ca - y * sa, x * sa + y * ca, z)


def rect_loft(m: Any, rows: Sequence[Tuple[float, float, float]], slot: int, axis: str = "y",
              off: Sequence[float] = (0, 0, 0)) -> None:
    """A capped loft of rectangles along an axis: rows are (h, half_a, half_b); for axis y a is X and b is Z."""
    ic, ih, is_ = _AX[axis]
    corners = [(-1, -1), (1, -1), (1, 1), (-1, 1), (-1, -1)]
    full = [(rows[0][0], 0.0002, 0.0002)] + list(rows) + [(rows[-1][0], 0.0002, 0.0002)]
    R, C = len(full), len(corners)
    grid = np.zeros((R, C, 3), np.float32)
    uvs = np.zeros((R, C, 2), np.float32)
    uv2 = np.zeros((R, C, 2), np.float32)
    for i, (h, ha, hb) in enumerate(full):
        v = i / float(R - 1)
        for j, (sa, sb) in enumerate(corners):
            p = [0.0, 0.0, 0.0]
            p[ic], p[ih], p[is_] = sa * ha, h, sb * hb
            grid[i, j] = (off[0] + p[0], off[1] + p[1], off[2] + p[2])
            uvs[i, j] = (j / 4.0, v)
            uv2[i, j] = (sa, 2.0 * v - 1.0)
    m._append_grid(grid, uvs, slot, uv2s=uv2)
    rad = m.P[-1] - np.asarray(off, np.float32)
    rad[:, ih] = 0.0
    if float((rad * m.N[-1]).sum()) < 0.0:
        _flip_last(m)


def tube(m: Any, pts: Sequence[Sequence[float]], radii: Any, slot: int, n: int = 10, cap: bool = True,
         flute: float = 0.0, ff: int = 6, twist: float = 0.0) -> None:
    """A swept tube along a spine (the kernel's), turned to face out from its spine."""
    rr = radii if isinstance(radii, (list, tuple)) and isinstance(radii[0], (list, tuple)) else [(float(radii), float(radii))] * len(pts)
    pdp._add_swept_tube(m, [tuple(p) for p in pts], rr, mat_slot=slot, n_seg=n, cap_ends=cap,
                        flute_amp=flute, flute_freq=ff, twist_rad=twist)
    # outward from the nearest spine point
    P = m.P[-1]
    sp = np.asarray(pts, np.float32)
    d = ((P[:, None, :] - sp[None, :, :]) ** 2).sum(-1)
    near = sp[np.argmin(d, axis=1)]
    if float(((P - near) * m.N[-1]).sum()) < 0.0:
        _flip_last(m)


def ring(m: Any, c: Sequence[float], R: float, r: float, slot: int, plane: str = "xz", n: int = 24, nv: int = 8,
         arc: float = 1.0, a0: float = 0.0) -> None:
    """A torus (or an arc of one) round c in a coordinate plane."""
    pts = []
    for i in range(n + 1):
        a = a0 + TAU * arc * i / n
        cu, sv = R * math.cos(a), R * math.sin(a)
        if plane == "xz":
            pts.append((c[0] + cu, c[1], c[2] + sv))
        elif plane == "xy":
            pts.append((c[0] + cu, c[1] + sv, c[2]))
        else:  # yz
            pts.append((c[0], c[1] + cu, c[2] + sv))
    if arc >= 0.999:
        pts[-1] = pts[0]
    pdp._add_swept_tube(m, pts, [(r, r)] * len(pts), mat_slot=slot, n_seg=nv, cap_ends=arc < 0.999)
    P = m.P[-1]
    sp = np.asarray(pts, np.float32)
    dd = ((P[:, None, :] - sp[None, :, :]) ** 2).sum(-1)
    near = sp[np.argmin(dd, axis=1)]
    if float(((P - near) * m.N[-1]).sum()) < 0.0:
        _flip_last(m)


def wheel_badge(m: Any, c: Sequence[float], R: float, plane: str, rim_slot: int, hub_slot: int, t: float = 0.0016) -> None:
    """The Sultanate's eight-spoked wheel in relief: a rim, a hub and eight spokes in a coordinate plane."""
    ring(m, c, R, t, rim_slot, plane, n=28, nv=6)
    nrm = {"xz": (0, 1, 0), "xy": (0, 0, 1), "yz": (1, 0, 0)}[plane]
    if plane == "xz":
        e1, e2 = np.array([1.0, 0, 0]), np.array([0, 0, 1.0])
    elif plane == "xy":
        e1, e2 = np.array([1.0, 0, 0]), np.array([0, 1.0, 0])
    else:
        e1, e2 = np.array([0, 1.0, 0]), np.array([0, 0, 1.0])
    cc = np.asarray(c, np.float64)
    hub = [R * 0.24] * 3
    hub[[0, 1, 2][list(nrm).index(1)]] = t * 1.4
    sphere(m, c, hub, hub_slot, n=12, rings=6)
    for k in range(8):
        a = k * math.pi / 4.0
        d = e1 * math.cos(a) + e2 * math.sin(a)
        mid = cc + d * (R * 0.62)
        side = np.cross(np.asarray(nrm, np.float64), d)
        obox(m, mid, d * (R * 0.38), side * (t * 0.7), np.asarray(nrm, np.float64) * t * 0.8, rim_slot)


# ==============================================================================
# 3. PAINTERS: marks drawn at the face's own aspect, then fitted to the slot's band
# ==============================================================================

def _painter(draw_fn: Callable[[ImageDraw.ImageDraw, ImageDraw.ImageDraw, int, int], None], aspect: float = 1.0,
             h_gain: float = 0.4, rough: Optional[Tuple[float, float]] = None, base_h: int = 256) -> Callable[..., None]:
    """draw_fn(colour_draw, height_draw, w, h) on a canvas of w:h = aspect; the result is fitted onto the band."""

    def paint(alb: np.ndarray, hgt: np.ndarray, rgh: np.ndarray) -> None:
        sh, sw = alb.shape[:2]
        ch = base_h
        cw = max(16, int(round(base_h * aspect)))
        src = Image.fromarray(np.rint(np.power(np.clip(alb, 0, 1), 1 / 2.2) * 255).astype(np.uint8), "RGB").resize((cw, ch), Image.Resampling.BILINEAR)
        hm = Image.new("L", (cw, ch), 128)
        draw_fn(ImageDraw.Draw(src), ImageDraw.Draw(hm), cw, ch)
        src = src.resize((sw, sh), Image.Resampling.LANCZOS)
        hm = hm.resize((sw, sh), Image.Resampling.LANCZOS)
        srgb = np.asarray(src, np.float32) / 255.0
        alb[:] = np.power(np.clip(srgb, 0, 1), 2.2)
        hh = np.asarray(hm, np.float32) / 255.0 - 0.5
        hgt[:] = np.clip(hgt + hh * h_gain, 0.0, 1.0)
        if rough is not None:
            rgh[:] = np.where(np.abs(hh) > 0.06, rough[1], np.clip(rgh, rough[0], 1.0))

    return paint


def _script_row(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, x0: float, x1: float, y: float, cell: float,
                seed: int, ink: Tuple[int, int, int], hv: int = 96) -> None:
    """A line of the Sultanate's syllabary (draw_xanadui_aksara), drawn into colour and height alike."""
    vowels = ["a", "ā", "i", "u", "e", "o", "a", None]
    x = x0
    k = seed
    w = max(1, int(cell / 14))
    while x + cell * 0.7 < x1:
        cons = XAN_CONS[(k * 7 + 3) % len(XAN_CONS)][0]
        vw = vowels[(k * 5 + 1) % len(vowels)]
        draw_xanadui_aksara(dc, x, y, cell, cons, vw, nasal=(k % 6 == 0), color=ink, width=w)
        draw_xanadui_aksara(dh, x, y, cell, cons, vw, nasal=(k % 6 == 0), color=hv, width=w)
        x += cell * 0.74
        k += 1
        if k % 5 == 0:
            x += cell * 0.3   # a word break


def _rod_numeral(dc: ImageDraw.ImageDraw, x: float, y: float, h: float, val: int, ink: Tuple[int, int, int]) -> float:
    """Counting-rod numerals (strokes, not letters), units first: returns the width used."""
    s = str(val)
    xx = x
    for i, ch in enumerate(s):
        d = int(ch)
        vert = (len(s) - 1 - i) % 2 == 0
        if d == 0:
            dc.ellipse([xx, y + h * 0.35, xx + h * 0.3, y + h * 0.65], outline=ink, width=1)
            xx += h * 0.45
            continue
        five, ones = divmod(d, 5)
        for k in range(ones):
            if vert:
                dc.line([(xx + k * h * 0.14, y), (xx + k * h * 0.14, y + h)], fill=ink, width=2)
            else:
                dc.line([(xx, y + k * h * 0.2 + h * 0.1), (xx + h * 0.6, y + k * h * 0.2 + h * 0.1)], fill=ink, width=2)
        if five:
            if vert:
                dc.line([(xx - h * 0.05, y + h * 0.15), (xx + max(ones, 1) * h * 0.14, y + h * 0.15)], fill=ink, width=2)
            else:
                dc.line([(xx + h * 0.3, y), (xx + h * 0.3, y + h)], fill=ink, width=2)
        xx += max(ones, 1) * h * 0.14 + h * 0.4
    return xx - x


def _ledger_draw(seed: int, tear: bool = False, fifth: bool = False) -> Callable[..., None]:
    ink = (40, 30, 24)
    rubric = (150, 36, 28)
    gold = (196, 150, 50)

    def draw(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, w: int, h: int) -> None:
        mx, my = int(w * 0.07), int(h * 0.07)
        dc.rectangle([mx, my, w - mx, h - my], outline=rubric, width=2)
        col = int(w * 0.70)
        dc.line([(col, my), (col, h - my)], fill=rubric, width=2)
        rows = 9
        cell = (h - 2 * my) / (rows + 1.2)
        for r in range(rows):
            y = my + cell * (0.6 + r)
            dc.line([(mx + 4, y + cell * 0.92), (w - mx - 4, y + cell * 0.92)], fill=(178, 150, 120), width=1)
            _script_row(dc, dh, mx + 8, col - 10, y, cell * 0.86, seed * 31 + r * 11, ink)
            _rod_numeral(dc, col + 10, y + cell * 0.12, cell * 0.64, (seed * 97 + r * 53) % 900 + 12, ink)
            if tear and r % 3 == 1:   # the Golden Tears' tear in the margin: a paid line
                cx, cy = mx * 0.5, y + cell * 0.45
                dc.polygon([(cx, cy - cell * 0.32), (cx + cell * 0.18, cy + cell * 0.12), (cx, cy + cell * 0.3),
                            (cx - cell * 0.18, cy + cell * 0.12)], fill=gold)
        if fifth:   # the Fifth's quincunx stamped at the foot
            cx, cy, s = w - mx * 2.2, h - my * 2.2, my * 0.9
            for ox, oy in ((0, 0), (-1, -1), (1, -1), (-1, 1), (1, 1)):
                dc.ellipse([cx + ox * s - s * 0.35, cy + oy * s - s * 0.35, cx + ox * s + s * 0.35, cy + oy * s + s * 0.35], fill=rubric)

    return draw


def _wheel_draw(color: Tuple[int, int, int], scale: float = 0.36) -> Callable[..., None]:
    def draw(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, w: int, h: int) -> None:
        r = min(w, h) * scale
        draw_eight_spoked_wheel(dc, w / 2, h / 2, r, color=color, width=max(2, int(r / 9)))
        draw_eight_spoked_wheel(dh, w / 2, h / 2, r, color=200, width=max(2, int(r / 9)))
        dc.rectangle([3, 3, w - 4, h - 4], outline=color, width=max(2, int(min(w, h) / 40)))

    return draw


def _lattice_draw(color: Tuple[int, int, int]) -> Callable[..., None]:
    """Parcel-gilt lattice of lozenges and dots (the Sultanate's silverwork)."""

    def draw(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, w: int, h: int) -> None:
        st = max(16, h // 4)
        for cy in range(st // 2, h + st, st):
            for cx in range(st // 2, w + st, st):
                p = [(cx, cy - st * 0.42), (cx + st * 0.42, cy), (cx, cy + st * 0.42), (cx - st * 0.42, cy)]
                dc.line(p + [p[0]], fill=color, width=2)
                dh.line(p + [p[0]], fill=180, width=2)
                dc.ellipse([cx - 3, cy - 3, cx + 3, cy + 3], fill=color)

    return draw


def _plaque_draw(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, w: int, h: int) -> None:
    """A Rare Devisers' licence: punched border, the artifact glyph (a cog in a triangle), two lines of script."""
    ink = (70, 46, 20)
    for x in range(8, w - 6, 10):
        for y in (6, h - 8):
            dc.ellipse([x - 2, y - 2, x + 2, y + 2], fill=ink)
            dh.ellipse([x - 2, y - 2, x + 2, y + 2], fill=70)
    cx, cy, r = w * 0.2, h * 0.5, h * 0.3
    tri = [(cx, cy - r * 1.15), (cx + r * 1.05, cy + r * 0.7), (cx - r * 1.05, cy + r * 0.7), (cx, cy - r * 1.15)]
    dc.line(tri, fill=ink, width=3)
    dh.line(tri, fill=60, width=3)
    for k in range(10):
        a = k * TAU / 10
        dc.line([(cx + r * 0.32 * math.cos(a), cy + r * 0.12 + r * 0.32 * math.sin(a)),
                 (cx + r * 0.5 * math.cos(a), cy + r * 0.12 + r * 0.5 * math.sin(a))], fill=ink, width=3)
    dc.ellipse([cx - r * 0.34, cy + r * 0.12 - r * 0.34, cx + r * 0.34, cy + r * 0.12 + r * 0.34], outline=ink, width=2)
    _script_row(dc, dh, w * 0.4, w * 0.95, h * 0.16, h * 0.32, 5, ink, hv=60)
    _script_row(dc, dh, w * 0.4, w * 0.95, h * 0.54, h * 0.32, 17, ink, hv=60)


def _streak_draw(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, w: int, h: int) -> None:
    """A touchstone's streaks: gold, pale gold and silver rubbed across the black stone."""
    for i, colr in enumerate(((214, 170, 70), (226, 196, 110), (190, 190, 186), (200, 150, 60))):
        y = h * (0.22 + 0.17 * i)
        dc.line([(w * 0.18, y), (w * 0.8, y - h * 0.04)], fill=colr, width=max(3, h // 22))


def _fore_edge_draw(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, w: int, h: int) -> None:
    for y in range(0, h, 3):
        dh.line([(0, y), (w, y)], fill=110 if (y // 3) % 2 else 140, width=1)
    dc.rectangle([0, 0, w, int(h * 0.12)], fill=(150, 36, 28))
    dc.rectangle([0, int(h * 0.88), w, h], fill=(150, 36, 28))


# ==============================================================================
# 4. THE THIRTY PROPS
# ==============================================================================

def meta(label: str, hand: str, grip: str, **kw: Any) -> Dict[str, Any]:
    d = {"label": label, "hand": hand, "kind": "tool", "grip": grip, "people": "xanadu", "culture_label": CULTURE,
         "subset": SUBSET}
    d.update(kw)
    return d


Built = Tuple[str, Any, List[Dict[str, Any]], Dict[str, Any]]


def _goldsmith() -> List[Built]:
    out: List[Built] = []
    # the chasing hammer: a slim walnut handle with a pistol bulb under the little finger, a broad face forward (+Z)
    m = gnat.NativePropMesh()
    lathe(m, [(-0.088, 0.0003), (-0.088, 0.012), (-0.08, 0.0175), (-0.06, 0.019), (-0.035, 0.0155), (-0.01, 0.0115),
              (0.05, 0.0072), (0.14, 0.0062), (0.152, 0.0062), (0.152, 0.0003)], 1, n=16)
    cyl(m, 0.138, 0.152, 0.0072, 0.0072, 2, n=14)
    lathe(m, [(-0.036, 0.0003), (-0.036, 0.0045), (-0.033, 0.0072), (-0.026, 0.0082), (-0.016, 0.0078), (-0.004, 0.0085),
              (0.012, 0.0102), (0.03, 0.0138), (0.042, 0.0168), (0.046, 0.0168), (0.046, 0.0168), (0.047, 0.0003)],
          0, axis="z", off=(0, 0.163, 0.0), n=20)
    box(m, (0, 0.163, 0.0), (0.0068, 0.0108, 0.0105), 0)   # the eye's boss round the handle's tip
    out.append(("xg_chasing_hammer", m, [STEEL, WALNUT, BRASS],
                meta("Goldsmith's Walnut Pistol-Grip Chasing Hammer", "R", "fist")))

    # the burnisher: a turned handle, a brass ferrule, a curved bloodstone agate tooth
    m = gnat.NativePropMesh()
    lathe(m, [(-0.062, 0.0003), (-0.062, 0.0085), (-0.052, 0.0128), (-0.02, 0.0132), (0.02, 0.0118), (0.048, 0.0098),
              (0.052, 0.0098), (0.052, 0.0003)], 1, n=16)
    cyl(m, 0.05, 0.064, 0.0098, 0.0078, 2, n=16)
    tube(m, [(0, 0.062, 0), (0, 0.09, 0.0015), (0, 0.115, 0.006), (0, 0.135, 0.015), (0, 0.148, 0.027)],
         [(0.0072, 0.0072), (0.0068, 0.0058), (0.0056, 0.0044), (0.0040, 0.0030), (0.0020, 0.0016)], 0, n=14)
    out.append(("xg_burnisher", m, [AGATE, WALNUT, BRASS],
                meta("Goldsmith's Bloodstone-Agate Burnisher on a Turned Handle", "R", "fist")))

    # the gold-leaf book: rouged tissue leaves between saffron boards stamped with the wheel, one leaf of gold proud of
    # the edge, tied with a maroon ribbon; laid on the open left palm (+X up)
    m = gnat.NativePropMesh()
    for x in (0.0155, 0.0305):
        box(m, (x, 0.0, 0.0), (0.0009, 0.045, 0.044), 0)
    box(m, (0.023, -0.001, 0.0), (0.0065, 0.043, 0.042), 1)
    obox(m, (0.0232, 0.034, 0.002), (0.0003, 0, 0), (0, 0.022, 0.0), (0, 0.0, 0.034), 2)
    for (cx, hx, hy) in ((0.0145, 0.0004, 0.0042), (0.0315, 0.0004, 0.0042)):
        box(m, (cx, -0.012, 0.0), (hx, hy, 0.0446), 3)
    box(m, (0.023, -0.012, 0.0449), (0.0082, 0.0042, 0.0004), 3)
    box(m, (0.023, -0.012, -0.0449), (0.0082, 0.0042, 0.0004), 3)
    tube(m, [(0.032, -0.012, 0.0), (0.04, -0.006, 0.012), (0.036, 0.004, 0.03)], 0.0016, 3, n=6)
    tube(m, [(0.032, -0.012, 0.0), (0.04, -0.02, 0.014), (0.037, -0.032, 0.028)], 0.0016, 3, n=6)
    out.append(("xg_gold_leaf_book", m,
                [dict(SILK_SAFFRON, relief="", painter=_painter(_wheel_draw((120, 60, 20)), 1.0, 0.5)), PARCHMENT, GOLD_LEAF, SILK_MAROON],
                meta("Saffron-Boarded Book of Beaten Gold Leaf, Tied with Maroon Silk", "L", "flat", upright=[1, 0, 0])))

    # the mouth blowpipe: a brass tube, its tip bent to the flame, a horn mouthpiece and a turned wooden finger sleeve
    m = gnat.NativePropMesh()
    tube(m, [(0, -0.075, 0), (0, 0.04, 0), (0, 0.12, 0.003), (0, 0.155, 0.014), (0, 0.172, 0.032)],
         [(0.0042, 0.0042), (0.0042, 0.0042), (0.0036, 0.0036), (0.0026, 0.0026), (0.0016, 0.0016)], 0, n=12)
    sphere(m, (0, -0.082, 0), (0.0068, 0.012, 0.0068), 1, n=14, rings=8)
    lathe(m, [(-0.03, 0.0046), (-0.026, 0.0064), (0.02, 0.0062), (0.025, 0.0046)], 2, n=14)
    out.append(("xg_mouth_blowpipe", m, [BRASS, HORN, BOXWOOD],
                meta("Goldsmith's Brass Mouth Blowpipe with Horn Mouthpiece", "R", "pinch")))

    # the ring mandrel: a tapered steel triblet graduated with gold-inlaid rings, on a walnut handle
    m = gnat.NativePropMesh()
    lathe(m, [(-0.078, 0.0003), (-0.078, 0.012), (-0.068, 0.0155), (0.03, 0.0145), (0.046, 0.0128), (0.05, 0.0112),
              (0.05, 0.0003)], 1, n=16)
    cyl(m, 0.05, 0.062, 0.0118, 0.0118, 2, n=16)
    lathe(m, [(0.06, 0.0003), (0.06, 0.0126), (0.06, 0.0126), (0.272, 0.0052), (0.278, 0.0040), (0.281, 0.0003)], 0, n=18)
    for k in range(9):
        y = 0.085 + k * 0.021
        r = 0.0126 + (0.0052 - 0.0126) * (y - 0.06) / 0.212
        ring(m, (0, y, 0), r, 0.0006, 2, "xz", n=20, nv=4)
    out.append(("xg_ring_mandrel", m, [STEEL, WALNUT, GOLD],
                meta("Goldsmith's Graduated Steel Ring Mandrel with Gold-Inlaid Sizes", "R", "fist")))
    return out


def _slant_cup(m: Any, y0: float, y_lo: float, y_hi: float, r: float, slot: int, n: int = 24, rows: int = 6) -> None:
    """A cylinder along +Y from y0, its mouth cut slanting from y_lo (+Z side) to y_hi (-Z side): a scoop."""
    C = n + 1
    grid = np.zeros((rows, C, 3), np.float32)
    uvs = np.zeros((rows, C, 2), np.float32)
    for i in range(rows):
        t = i / float(rows - 1)
        for j in range(C):
            a = (j % n) * TAU / n
            s = math.sin(a)
            yt = 0.5 * (y_lo + y_hi) - 0.5 * (y_hi - y_lo) * s
            grid[i, j] = (r * math.cos(a), y0 + t * (yt - y0), r * s)
            uvs[i, j] = (j / float(n), t)
    m._append_grid(grid, uvs, slot, uv2s=np.zeros((rows, C, 2), np.float32))
    rad = m.P[-1].copy()
    rad[:, 1] = 0.0
    if float((rad * m.N[-1]).sum()) < 0.0:
        _flip_last(m)


def _spicer() -> List[Built]:
    out: List[Built] = []
    # the spice scoop: a brass scoop with a slanting mouth (opening -Z), saffron-red powder in it, on a walnut handle
    m = gnat.NativePropMesh()
    lathe(m, [(-0.072, 0.0003), (-0.072, 0.0085), (-0.062, 0.0108), (0.02, 0.0098), (0.034, 0.0078), (0.036, 0.0003)], 1, n=14)
    cyl(m, 0.03, 0.05, 0.0058, 0.0048, 0, n=12)
    cyl(m, 0.048, 0.052, 0.027, 0.027, 0, n=24)
    _slant_cup(m, 0.05, 0.088, 0.155, 0.027, 0)
    _slant_cup(m, 0.05, 0.088, 0.155, 0.0262, 0)    # the inner wall
    ring(m, (0, 0.052, 0), 0.027, 0.0016, 2, "xz", n=24, nv=6)
    sphere(m, (0, 0.076, -0.003), (0.0215, 0.022, 0.0125), 3, n=16, rings=8)
    out.append(("xg_spice_scoop", m, [BRASS, WALNUT, GOLD, SAFFRON_SPICE],
                meta("Spicer's Slant-Mouthed Brass Scoop Heaped with Saffron-Red Powder", "R", "fist")))

    # the saffron casket: a parcel-gilt silver box, its lid ajar on threads of saffron; held upright in the left hand
    m = gnat.NativePropMesh()
    box(m, (0, -0.005, 0), (0.028, 0.029, 0.036), 0)
    for sx in (-1, 1):
        for sz in (-1, 1):
            sphere(m, (sx * 0.024, -0.037, sz * 0.031), (0.0045, 0.0045, 0.0045), 1, n=10, rings=6)
    box(m, (0, 0.0226, 0), (0.026, 0.0016, 0.034), 2)
    ang = math.radians(24)
    hc = np.array([0.0, 0.024, -0.036])     # the hinge along the back edge
    d_z = np.array([0.0, math.sin(ang), math.cos(ang)])
    d_y = np.array([0.0, math.cos(ang), -math.sin(ang)])
    lc = hc + d_z * 0.036 + d_y * 0.004
    obox(m, lc, (0.0285, 0, 0), d_y * 0.004, d_z * 0.037, 3)
    ring(m, (0, 0.024, -0.036), 0.0024, 0.0012, 1, "yz", n=12, nv=5)
    out.append(("xg_saffron_casket", m,
                [dict(SILVER, painter=_painter(_lattice_draw((214, 168, 66)), 2.0, 0.35)), GOLD, SAFFRON_SPICE,
                 dict(SILVER, painter=_painter(_wheel_draw((214, 168, 66), 0.3), 0.77, 0.45))],
                meta("Parcel-Gilt Silver Saffron Casket, Lid Ajar on Red Threads", "L", "wide", upright=[0, 1, 0])))

    # the spice balance: a bail in the fist, the beam on a cord below it (+Z), two pans on three cords each
    m = gnat.NativePropMesh()
    cyl(m, -0.03, 0.03, 0.0042, 0.0042, 0, n=12)
    tube(m, [(0, 0, 0.004), (0, 0, 0.05)], 0.0015, 1, n=6)
    box(m, (0, 0, 0.055), (0.0022, 0.006, 0.006), 0)                      # the shears
    tube(m, [(0, -0.125, 0.062), (0, 0.125, 0.062)], 0.0034, 0, n=10)     # the beam
    tube(m, [(0, 0, 0.062), (0, 0, 0.032)], [(0.0022, 0.0012), (0.0008, 0.0006)], 0, n=6)   # the tongue
    for sy in (-1, 1):
        sphere(m, (0, sy * 0.128, 0.062), (0.0055, 0.0055, 0.0055), 0, n=10, rings=6)
        cy_ = sy * 0.112
        for k in range(3):
            a = k * TAU / 3 + 0.3
            tube(m, [(0, sy * 0.118, 0.066), (0.042 * math.cos(a), cy_ + 0.042 * math.sin(a), 0.194)], 0.0009, 1, n=4)
        lathe(m, [(0.21, 0.0003), (0.21, 0.022), (0.205, 0.036), (0.197, 0.045), (0.194, 0.0465)], 0, axis="z",
              off=(0, cy_, 0), n=22)
    sphere(m, (0, -0.112, 0.202), (0.024, 0.024, 0.008), 2, n=14, rings=6)
    cyl(m, 0.196, 0.207, 0.009, 0.008, 0, axis="z", off=(0, 0.112, 0), n=12)
    cyl(m, 0.188, 0.196, 0.006, 0.005, 0, axis="z", off=(0, 0.112, 0), n=12)
    out.append(("xg_spice_balance", m, [BRASS, ROPE, SAFFRON_SPICE],
                meta("Spicer's Brass Hand Balance with Saffron and a Weight in Its Pans", "L", "fist", hang=[0, 0, 1],
                     hang_clear=[0.07, 0.05, 0.22])))

    # the mortar and pestle: a flanged bronze havan with lion-ring handles; the pestle in the right fist, its head down
    # in the bowl, the left hand on the mortar's flank (support)
    m = gnat.NativePropMesh()
    lathe(m, [(0.058, 0.0003), (0.058, 0.009), (0.05, 0.0135), (0.04, 0.0105), (-0.07, 0.0112), (-0.12, 0.0158),
              (-0.15, 0.019), (-0.166, 0.0165), (-0.172, 0.0003)], 0, n=18)
    lathe(m, [(-0.252, 0.0003), (-0.252, 0.05), (-0.246, 0.056), (-0.215, 0.058), (-0.17, 0.063), (-0.148, 0.074),
              (-0.14, 0.074), (-0.14, 0.074), (-0.142, 0.059), (-0.19, 0.042), (-0.215, 0.0003)], 0, n=28, flute=0.012, ff=16)
    lathe(m, [(-0.186, 0.0003), (-0.186, 0.046)], 1, n=24)
    for sz in (-1, 1):
        ring(m, (0, -0.19, sz * 0.071), 0.012, 0.0022, 0, "yz", n=16, nv=6)
        sphere(m, (0, -0.178, sz * 0.062), (0.008, 0.008, 0.005), 0, n=12, rings=6)
    out.append(("xg_mortar_pestle", m, [BRONZE, SPICE_OCHRE],
                meta("Spicer's Flanged Bronze Mortar and Pestle with Lion-Ring Handles", "R", "fist", upright=[0, 1, 0],
                     two_hand=True, support=[0.0, -0.235, -0.072, 0.0, -0.165, -0.078])))
    return out


def _alchemist() -> List[Built]:
    out: List[Built] = []
    # the alembic: a glass cucurbit with green liquor in its belly, a still-head luted with red wax and a beak
    m = gnat.NativePropMesh()
    lathe(m, [(-0.062, 0.0003), (-0.062, 0.028), (-0.05, 0.046), (-0.03, 0.055), (-0.012, 0.0565)], 1, n=26)
    lathe(m, [(-0.012, 0.0565), (0.012, 0.052), (0.034, 0.032), (0.05, 0.0165), (0.074, 0.0158)], 0, n=26)
    cyl(m, 0.068, 0.08, 0.0185, 0.0185, 2, n=18)
    lathe(m, [(0.076, 0.016), (0.086, 0.028), (0.1, 0.031), (0.115, 0.024), (0.124, 0.011), (0.128, 0.0003)], 0, n=22)
    tube(m, [(0, 0.098, 0.026), (0, 0.092, 0.06), (0, 0.078, 0.1), (0, 0.064, 0.135)],
         [(0.0068, 0.0068), (0.0052, 0.0052), (0.0040, 0.0040), (0.0032, 0.0032)], 0, n=12)
    ring(m, (0, -0.03, 0), 0.0555, 0.0018, 3, "xz", n=30, nv=6)
    out.append(("xg_alembic_flask", m, [GLASS, GLASS_GREEN, WAX_RED, BRASS],
                meta("Alchemist's Glass Cucurbit and Beaked Still-Head, Luted with Red Wax", "L", "wide", upright=[0, 1, 0])))

    # the crucible tongs: crossed iron arms riveted at the pivot, their bowed jaws round a sooty crucible of molten
    # gold, its mouth to -Z
    m = gnat.NativePropMesh()
    for sx, dz in ((1, 0.0035), (-1, -0.0035)):
        tube(m, [(sx * 0.013, -0.13, dz), (sx * 0.011, -0.02, dz), (sx * 0.006, 0.12, dz), (0.0, 0.2, dz),
                 (-sx * 0.022, 0.24, dz), (-sx * 0.042, 0.27, dz), (-sx * 0.047, 0.3, dz), (-sx * 0.04, 0.328, dz)],
             [(0.0048, 0.0042)] * 3 + [(0.0058, 0.0040)] + [(0.0040, 0.0030)] * 4, 0, n=8)
        sphere(m, (sx * 0.013, -0.134, dz), (0.0062, 0.0062, 0.0062), 0, n=10, rings=6)
    cyl(m, -0.012, 0.012, 0.0062, 0.0062, 0, axis="z", off=(0, 0.2, 0), n=12)
    lathe(m, [(0.03, 0.0003), (0.03, 0.022), (0.022, 0.03), (-0.02, 0.036), (-0.034, 0.038), (-0.034, 0.038),
              (-0.031, 0.034), (0.0, 0.029)], 1, axis="z", off=(0, 0.298, 0), n=22)
    lathe(m, [(-0.024, 0.0003), (-0.024, 0.033)], 2, axis="z", off=(0, 0.298, 0), n=22)
    out.append(("xg_crucible_tongs", m, [IRON, CRUCIBLE_CLAY, MOLTEN],
                meta("Alchemist's Bow-Jawed Iron Tongs Holding a Crucible of Molten Gold", "R", "fist")))

    # the reagent vial: a stoppered glass phial of blue vitriol, its cork sealed with red wax
    m = gnat.NativePropMesh()
    lathe(m, [(-0.042, 0.0003), (-0.042, 0.0088), (-0.038, 0.0108), (0.004, 0.0108)], 1, n=18)
    lathe(m, [(0.004, 0.0108), (0.03, 0.0108), (0.037, 0.0072), (0.046, 0.0068), (0.049, 0.0086), (0.051, 0.0086)], 0, n=18)
    cyl(m, 0.044, 0.058, 0.0066, 0.0072, 2, n=14)
    lathe(m, [(0.054, 0.0078), (0.059, 0.008), (0.063, 0.006), (0.065, 0.0003)], 3, n=14, flute=0.08, ff=5)
    out.append(("xg_reagent_vial", m, [GLASS, GLASS_BLUE, CORK, WAX_RED],
                meta("Alchemist's Stoppered Phial of Blue Vitriol, Sealed in Red Wax", "R", "pinch", upright=[0, 1, 0])))
    return out


def _mason() -> List[Built]:
    out: List[Built] = []
    # the carver's mallet: an ash handle and a round lignum head on the same axis
    m = gnat.NativePropMesh()
    lathe(m, [(-0.095, 0.0003), (-0.095, 0.0145), (-0.084, 0.0172), (0.0, 0.0148), (0.08, 0.0128), (0.094, 0.0135),
              (0.094, 0.0003)], 1, n=16)
    lathe(m, [(0.09, 0.0003), (0.09, 0.034), (0.1, 0.05), (0.13, 0.0575), (0.17, 0.0565), (0.205, 0.05), (0.218, 0.036),
              (0.222, 0.0003)], 0, n=26)
    out.append(("xg_mason_mallet", m, [LIGNUM, ASHWOOD],
                meta("Mason's Round Lignum Carving Mallet", "R", "fist")))

    # the bolster chisel, in the left hand: struck end at -Y (the thumb's side), the broad edge at +Y
    m = gnat.NativePropMesh()
    lathe(m, [(-0.102, 0.0003), (-0.102, 0.0095), (-0.097, 0.0122), (-0.088, 0.0102), (0.08, 0.0098), (0.088, 0.0104)],
          0, n=8, phase=math.pi / 8)
    rect_loft(m, [(0.088, 0.0098, 0.011), (0.1, 0.0082, 0.022), (0.125, 0.0048, 0.034), (0.146, 0.0016, 0.036),
                  (0.15, 0.0006, 0.0355)], 1)
    lathe(m, [(-0.03, 0.0104), (-0.026, 0.0112), (0.03, 0.0112), (0.034, 0.0104)], 2, n=8, phase=math.pi / 8)
    out.append(("xg_bolster_chisel", m, [STEEL, M("#8c939c", "metal.steel.brushed", 0.94, 0.20), HIDE],
                meta("Mason's Octagonal Steel Bolster Chisel with a Hide Grip Wrap", "L", "fist")))

    # the plumb bob: a boxwood toggle in the fist, the cord down (+Z) to a pointed brass bob
    m = gnat.NativePropMesh()
    cyl(m, -0.036, 0.036, 0.0062, 0.0062, 0, n=12)
    for k in range(5):
        ring(m, (0, -0.012 + k * 0.006, 0), 0.0072, 0.0011, 1, "xz", n=16, nv=4)
    tube(m, [(0, 0.0, 0.007), (0, 0.0, 0.13), (0, 0.0, 0.252)], 0.0011, 1, n=5)
    lathe(m, [(0.25, 0.0003), (0.25, 0.0042), (0.256, 0.0058), (0.262, 0.0152), (0.278, 0.0188), (0.295, 0.0168),
              (0.318, 0.0058), (0.33, 0.0003)], 2, axis="z", n=20)
    out.append(("xg_plumb_bob", m, [BOXWOOD, ROPE, BRASS],
                meta("Mason's Brass Plumb Bob on a Boxwood Cord Toggle", "L", "fist", hang=[0, 0, 1],
                     hang_clear=[0.022, 0.24, 0.33])))
    return out


def _twist_hank(m: Any, y0: float, y1: float, r_core: float, r_strand: float, slot: int, turns: float = 3.0,
                off: Sequence[float] = (0, 0, 0), axis: str = "y") -> None:
    """A twisted silk hank: two strands wound round each other."""
    for k in range(2):
        pts = []
        for i in range(29):
            t = i / 28.0
            a = TAU * turns * t + k * math.pi
            h = y0 + (y1 - y0) * t
            if axis == "y":
                pts.append((off[0] + r_core * math.cos(a), off[1] + h, off[2] + r_core * math.sin(a)))
            else:
                pts.append((off[0] + r_core * math.cos(a), off[1] + r_core * math.sin(a), off[2] + h))
        tube(m, pts, r_strand, slot, n=9, flute=0.12, ff=7, twist=20.0)


def _weaver() -> List[Built]:
    out: List[Built] = []
    # the dye stick: an ash stick, its lower end stained indigo, a wet indigo hank twisted over its hooked foot
    m = gnat.NativePropMesh()
    lathe(m, [(0.145, 0.0003), (0.145, 0.0098), (0.135, 0.0118), (-0.22, 0.0118)], 0, n=14)
    lathe(m, [(-0.22, 0.0118), (-0.46, 0.0112), (-0.468, 0.0086), (-0.47, 0.0003)], 1, n=14)
    tube(m, [(0, -0.455, 0), (0, -0.48, 0.008), (0, -0.488, 0.024), (0, -0.476, 0.036)], [(0.005, 0.005)] * 4, 1, n=8)
    _twist_hank(m, -0.475, -0.66, 0.0105, 0.0105, 2, turns=2.5, off=(0, 0, 0.036))
    ring(m, (0, -0.47, 0.036), 0.014, 0.0075, 2, "xy", n=16, nv=8)
    out.append(("xg_dye_stick", m, [ASHWOOD, INDIGO_WOOD, INDIGO_SILK],
                meta("Dyer's Indigo-Stained Ash Lifting Stick with a Wet Indigo Hank", "R", "fist",
                     support=[0.0, -0.12, 0.0, 0.0, -0.32, 0.0])))

    # the silk skein: a twisted hank of saffron silk, its looped head and madder ties
    m = gnat.NativePropMesh()
    _twist_hank(m, -0.105, 0.1, 0.0072, 0.0078, 0, turns=3.0)
    ring(m, (0, 0.118, 0), 0.016, 0.0058, 0, "yz", n=22, nv=8)
    for y in (-0.07, 0.07):
        ring(m, (0, y, 0), 0.0122, 0.0024, 1, "xz", n=16, nv=5)
    for k in range(6):
        a = k * TAU / 6
        tube(m, [(0.006 * math.cos(a), -0.104, 0.006 * math.sin(a)),
                 (0.011 * math.cos(a), -0.122, 0.011 * math.sin(a))], [(0.0026, 0.0026), (0.0012, 0.0012)], 0, n=6)
    out.append(("xg_silk_skein", m, [SILK_SAFFRON, SILK_MADDER],
                meta("Twisted Hank of Saffron Reeled Silk with Madder Ties", "L", "wide")))

    # the brocade shuttle: a boxwood boat shuttle with brass tips, its pirn of gold thread showing on the +X face
    m = gnat.NativePropMesh()
    lathe(m, [(-0.118, 0.0058), (-0.09, 0.0138), (-0.05, 0.0186), (0.05, 0.0186), (0.09, 0.0138), (0.118, 0.0058)],
          0, n=18, sc=(0.82, 1.0))
    for sgn in (-1, 1):
        lathe(m, [(sgn * 0.116, 0.0064), (sgn * 0.128, 0.0042), (sgn * 0.138, 0.0018), (sgn * 0.142, 0.0003)], 1, n=14,
              sc=(0.82, 1.0))
    box(m, (0.0142, 0.0, 0.0), (0.0011, 0.042, 0.0105), 3)
    cyl(m, -0.036, 0.036, 0.0052, 0.0052, 2, off=(0.0158, 0, 0), n=14)
    tube(m, [(0.017, 0.004, 0.0045), (0.024, 0.012, 0.02), (0.022, 0.03, 0.04)], 0.0009, 2, n=5)
    out.append(("xg_brocade_shuttle", m, [BOXWOOD, BRASS, GOLD_THREAD, LACQUER_BLACK],
                meta("Brocade Weaver's Brass-Tipped Boxwood Shuttle with a Pirn of Gold Thread", "R", "wide")))
    return out


def _crafts() -> List[Built]:
    out: List[Built] = []
    # the lacquer brush: a flat black-lacquered body, the hair through it, the tip wet with red lacquer
    m = gnat.NativePropMesh()
    rect_loft(m, [(-0.095, 0.0052, 0.0098), (0.09, 0.0058, 0.0112)], 0)
    rect_loft(m, [(0.09, 0.0042, 0.0104), (0.106, 0.0040, 0.0102)], 1)
    rect_loft(m, [(0.106, 0.0040, 0.0102), (0.114, 0.0030, 0.0098), (0.118, 0.0012, 0.009)], 2)
    for y in (-0.04, 0.03):
        rect_loft(m, [(y, 0.0060, 0.0118), (y + 0.006, 0.0060, 0.0118)], 3)
    out.append(("xg_lacquer_brush", m, [LACQUER_BLACK, M("#2a201a", "cloth.felt", 0.0, 0.8), LACQUER_RED, GOLD],
                meta("Lacquerer's Flat Hair Brush, Its Tip Wet with Red Lacquer", "R", "fist")))

    # the cacao paddle: a long softwood paddle, its blade dark with fermenting cacao (two-handed)
    m = gnat.NativePropMesh()
    lathe(m, [(0.13, 0.0003), (0.13, 0.0125), (0.12, 0.0145), (-0.6, 0.0138), (-0.62, 0.0125)], 0, n=14)
    rect_loft(m, [(-0.6, 0.009, 0.016), (-0.64, 0.0068, 0.05), (-0.76, 0.0058, 0.058), (-0.79, 0.0048, 0.05),
                  (-0.8, 0.003, 0.03)], 1)
    for k in range(5):
        sphere(m, (0.0, -0.66 - k * 0.025, (k % 2 - 0.5) * 0.04), (0.012, 0.009, 0.01), 1, n=10, rings=6)
    out.append(("xg_cacao_paddle", m, [ASHWOOD, CACAO_MASH],
                meta("Cacao House Fermenting Paddle, Its Blade Dark with Mash", "R", "fist",
                     support=[0.0, -0.18, 0.0, 0.0, -0.45, 0.0])))

    # the tea-picking basket: a cane bail through the fist, the wicker basket hanging below (+Z), its mouth heaped
    # with fresh leaves
    m = gnat.NativePropMesh()
    tube(m, [(0, -0.076, 0.056), (0, -0.064, 0.022), (0, -0.04, 0.002), (0, 0.0, -0.004), (0, 0.04, 0.002),
             (0, 0.064, 0.022), (0, 0.076, 0.056)], 0.0048, 1, n=8)
    lathe(m, [(0.056, 0.078), (0.07, 0.074), (0.14, 0.063), (0.19, 0.052), (0.2, 0.046), (0.2, 0.0003)], 0, axis="z", n=26)
    ring(m, (0, 0, 0.056), 0.078, 0.0042, 1, "xy", n=30, nv=6)
    ring(m, (0, 0, 0.2), 0.047, 0.0036, 1, "xy", n=24, nv=6)
    sphere(m, (0, 0, 0.064), (0.07, 0.07, 0.026), 2, n=18, rings=8, axis="z")
    out.append(("xg_tea_picking_basket", m, [WICKER, CANE, TEA_LEAF],
                meta("Tea Picker's Cane-Bailed Wicker Basket Heaped with Fresh Leaf", "L", "fist", hang=[0, 0, 1],
                     hang_clear=[0.08, 0.05, 0.2])))

    # the repousse punch, in the left hand: struck end at -Y, the lotus-petal tip at +Y
    m = gnat.NativePropMesh()
    lathe(m, [(-0.068, 0.0003), (-0.068, 0.0052), (-0.064, 0.0068), (0.03, 0.0062), (0.05, 0.0046), (0.058, 0.0028),
              (0.061, 0.0003)], 0, n=8, phase=math.pi / 8)
    lathe(m, [(-0.012, 0.0068), (-0.01, 0.0074), (0.018, 0.0074), (0.02, 0.0068)], 1, n=10)
    out.append(("xg_repousse_punch", m, [STEEL, HIDE],
                meta("Wheel-Works Steel Repousse Punch with a Lotus Tip", "L", "fist")))
    return out


def _office() -> List[Built]:
    out: List[Built] = []
    # the qud purse: hung by its drawstring neck, a gilt wheel on each face, coin rims at its gathered mouth
    m = gnat.NativePropMesh()
    tube(m, [(0, 0, -0.012), (0, 0, 0.026)], [(0.0105, 0.0105), (0.0125, 0.0125)], 1, n=8)
    lathe(m, [(0.004, 0.006), (0.012, 0.016), (0.022, 0.012), (0.028, 0.0145)], 0, axis="z", n=18, flute=0.16, ff=9)
    lathe(m, [(0.026, 0.0145), (0.045, 0.034), (0.075, 0.05), (0.104, 0.052), (0.126, 0.038), (0.136, 0.012),
              (0.138, 0.0003)], 0, axis="z", n=22, sc=(0.86, 1.0))
    for sx in (-1, 1):
        wheel_badge(m, (sx * 0.0445, 0.0, 0.088), 0.0145, "yz", 2, 2)
    for k, (dy, a) in enumerate(((0.004, 0.4), (-0.005, -0.3))):
        obox(m, (0.0, dy, 0.003), rot_vec((0.0095, 0, 0), "y", a), (0, 0.0095, 0), rot_vec((0, 0, 0.0011), "y", a), 2)
    for sy in (-1, 1):
        tube(m, [(0, sy * 0.01, 0.022), (0.0, sy * 0.03, 0.045), (0.004, sy * 0.035, 0.07)], 0.0014, 1, n=5)
        sphere(m, (0.004, sy * 0.035, 0.072), (0.0042, 0.0042, 0.006), 1, n=10, rings=6)
    out.append(("xg_qud_purse", m, [LEATHER, ROPE, GOLD],
                meta("Drawstring Qud Purse of Polished Leather with Gilt Wheels", "L", "wide", hang=[0, 0, 1],
                     hang_clear=[0.055, 0.02, 0.14])))

    # the changer's tray: a brass-rimmed walnut tray on the open left palm (+X up): a folding balance, a touchstone
    # streaked with gold, two coin pans and stacks of qud
    m = gnat.NativePropMesh()
    box(m, (0.012, 0.0, 0.02), (0.0045, 0.125, 0.088), 0)
    for sy in (-1, 1):
        box(m, (0.02, sy * 0.123, 0.02), (0.0085, 0.0025, 0.09), 1)
    for sz in (-1, 1):
        box(m, (0.02, 0.0, 0.02 + sz * 0.0865), (0.0085, 0.1255, 0.0025), 1)
    box(m, (0.02, 0.06, -0.035), (0.0035, 0.04, 0.026), 2)                        # the touchstone
    cyl(m, 0.016, 0.11, 0.0022, 0.0022, 1, axis="x", off=(0, -0.085, -0.04), n=8)  # the balance's post
    tube(m, [(0.11, -0.115, -0.04), (0.11, -0.055, -0.04)], 0.0018, 1, n=6)
    for yc in (-0.113, -0.057):
        for k in range(3):
            a = k * TAU / 3
            tube(m, [(0.108, yc, -0.04), (0.048, yc + 0.016 * math.cos(a), -0.04 + 0.016 * math.sin(a))], 0.0006, 3, n=4)
        lathe(m, [(0.04, 0.0003), (0.04, 0.012), (0.044, 0.0175), (0.048, 0.018)], 1, axis="x", off=(0, yc, -0.04), n=16)
    for (yc, zc) in ((0.055, 0.045), (-0.02, 0.06)):
        lathe(m, [(0.0165, 0.0003), (0.0165, 0.028), (0.022, 0.034), (0.028, 0.036)], 1, axis="x", off=(0, yc, zc), n=24)
    for k in range(5):
        yy, zz = 0.055 + 0.012 * math.cos(k * 1.3), 0.045 + 0.012 * math.sin(k * 1.3)
        obox(m, (0.019 + k * 0.0012, yy, zz), (0.0008, 0, 0), rot_vec((0, 0.009, 0), "x", k * 0.5), rot_vec((0, 0, 0.009), "x", k * 0.5), 4)
    for k in range(4):
        yy, zz = -0.02 + 0.011 * math.cos(k * 1.7), 0.06 + 0.011 * math.sin(k * 1.7)
        obox(m, (0.019 + k * 0.0012, yy, zz), (0.0008, 0, 0), (0, 0.0085, 0), (0, 0, 0.0085), 5)
    for (yc, zc, hgt, s) in ((-0.04, -0.005, 0.03, 4), (-0.02, -0.002, 0.018, 4), (-0.002, -0.015, 0.024, 5), (0.03, 0.0, 0.012, 4)):
        lathe(m, [(0.0165, 0.0003), (0.0165, 0.0095), (0.0165 + hgt, 0.0095), (0.0165 + hgt, 0.0003)], s, axis="x",
              off=(0, yc, zc), n=16, flute=0.03, ff=24)
    out.append(("xg_changers_tray", m,
                [WALNUT, BRASS, dict(TOUCHSTONE, painter=_painter(_streak_draw, 1.5, 0.2)), ROPE, GOLD, SILVER],
                meta("Money Changer's Brass-Rimmed Tray: Balance, Touchstone, Coin Pans and Qud", "L", "flat", upright=[1, 0, 0])))

    # the factor's ledger of the Fifth: a long ledger closed between maroon brocade boards, the Fifth's brass boss
    # (a wheel and five studs) on its cover, a saffron tie; laid on the open left palm (+X up)
    m = gnat.NativePropMesh()
    for x in (0.0145, 0.0505):
        box(m, (x, 0.0, 0.02), (0.0025, 0.132, 0.056), 0)
    box(m, (0.0325, 0.0, 0.02), (0.0155, 0.128, 0.053), 1)
    lathe(m, [(0.053, 0.0003), (0.053, 0.022), (0.0555, 0.02), (0.057, 0.0003)], 2, axis="x", off=(0, 0.0, 0.02), n=24)
    wheel_badge(m, (0.0575, 0.0, 0.02), 0.014, "yz", 2, 2, t=0.0012)
    for k in range(5):
        a = k * TAU / 5 + math.pi / 2
        sphere(m, (0.0545, 0.0175 * math.cos(a), 0.02 + 0.0175 * math.sin(a)), (0.0022, 0.0022, 0.0022), 2, n=8, rings=5)
    for (x, hx, hz) in ((0.0125, 0.0005, 0.0575), (0.0525, 0.0005, 0.0575)):
        box(m, (x, 0.07, 0.02), (hx, 0.006, hz), 3)
    for sz in (-1, 1):
        box(m, (0.0325, 0.07, 0.02 + sz * 0.0575), (0.0205, 0.006, 0.0005), 3)
    out.append(("xg_factor_fifth_ledger", m,
                [dict(SILK_MAROON, painter=pdp._paint_imperial_brocade),
                 dict(PARCHMENT, painter=_painter(_fore_edge_draw, 8.0, 0.3)), BRASS, SILK_SAFFRON],
                meta("Sultan's Factor's Ledger of the Fifth in Maroon Brocade Boards", "L", "flat", upright=[1, 0, 0])))

    # the toll seal: a walnut handle, a bronze matrix below (-Y, struck down), the wheel cut on its face and red with
    # paste
    m = gnat.NativePropMesh()
    lathe(m, [(0.082, 0.0003), (0.082, 0.009), (0.076, 0.0135), (0.066, 0.0128), (0.056, 0.0088), (0.02, 0.0125),
              (-0.03, 0.0135), (-0.04, 0.012)], 1, n=18)
    sphere(m, (0, 0.086, 0), (0.0072, 0.0072, 0.0072), 2, n=12, rings=6)
    lathe(m, [(-0.036, 0.0128), (-0.05, 0.02), (-0.066, 0.029), (-0.072, 0.031), (-0.08, 0.031), (-0.08, 0.031),
              (-0.08, 0.0003)], 0, n=28)
    wheel_badge(m, (0, -0.0815, 0), 0.022, "xz", 3, 3, t=0.0017)
    ring(m, (0, -0.0815, 0), 0.028, 0.0013, 3, "xz", n=30, nv=5)
    out.append(("xg_toll_seal", m, [BRONZE, WALNUT, GOLD, VERMILION_PASTE],
                meta("Toll House Bronze Seal Matrix with the Eight-Spoked Wheel", "R", "fist")))
    return out


def _houses() -> List[Built]:
    out: List[Built] = []
    # the Golden Tears' counting ledger: open on the left palm, ruled in the script with counting-rod sums and the
    # house's gold tears in the margin; a gold tear on a ribbon marker
    m = gnat.NativePropMesh()
    a = math.radians(12)
    for s in (-1, 1):
        u = np.array([0.0, s * math.cos(a), 0.0]) + np.array([math.sin(a), 0.0, 0.0])   # across the leaf (unit)
        u = u / np.linalg.norm(u)
        nrm = np.array([math.cos(a), -s * math.sin(a), 0.0])
        c = np.array([0.018, 0.0, 0.0]) + u * 0.068
        obox(m, c, nrm * 0.003, u * 0.071, (0, 0, 0.1), 0)
        obox(m, c + nrm * 0.0085, nrm * 0.0055, u * 0.067, (0, 0, 0.095), 2)
        obox(m, c + nrm * 0.01405, nrm * 0.00005, u * 0.064, (0, 0, 0.092), 1 if s < 0 else 3)
    rect_loft(m, [(-0.1, 0.006, 0.006), (0.1, 0.006, 0.006)], 0, axis="z", off=(0.018, 0.0, 0.0))
    tube(m, [(0.034, 0.0, 0.09), (0.03, 0.004, 0.115), (0.022, 0.002, 0.135)], [(0.0016, 0.004)] * 3, 4, n=6)
    sphere(m, (0.021, 0.002, 0.145), (0.0045, 0.0045, 0.0085), 5, n=12, rings=8, axis="z")
    page_l = dict(PARCHMENT, painter=_painter(_ledger_draw(3, tear=True), 0.64 / 0.92, 0.25))
    page_r = dict(PARCHMENT, painter=_painter(_ledger_draw(8, tear=True), 0.64 / 0.92, 0.25))
    out.append(("xg_tears_counting_ledger", m, [LEATHER_DARK, page_l, dict(PARCHMENT, painter=None), page_r, SILK_MAROON, GOLD],
                meta("Golden Tears Counting-Room Ledger, Open, with the House's Gold Tear", "L", "flat", upright=[1, 0, 0])))

    # the Rare Devisers' licence plaque: a brass plaque on a chain, punched and engraved with the artifact glyph and
    # the licence in the script
    m = gnat.NativePropMesh()
    for k in range(5):
        ring(m, (0, 0.0, 0.004 + k * 0.0075), 0.0042, 0.0009, 1, "yz" if k % 2 else "xz", n=12, nv=4)
    box(m, (0, 0, 0.078), (0.0022, 0.045, 0.031), 0)
    for sy in (-1, 1):
        for sz in (-1, 1):
            sphere(m, (0.0024, sy * 0.039, 0.078 + sz * 0.025), (0.0016, 0.0022, 0.0022), 1, n=8, rings=5, axis="x")
    sphere(m, (0.0028, 0.026, 0.096), (0.0024, 0.0064, 0.0064), 2, n=12, rings=6, axis="x")
    out.append(("xg_deviser_licence_plaque", m,
                [dict(BRASS, painter=_painter(_plaque_draw, 0.9 / 0.62, 0.45, rough=(0.2, 0.5))), STEEL, WAX_RED],
                meta("Rare Devisers' Engraved Brass Licence Plaque on a Chain", "L", "wide", hang=[0, 0, 1],
                     hang_clear=[0.048, 0.03, 0.115])))

    # the Two Horns' badge tally: a split hazel tally (stock and foil) notched with sums, bound at the top, the house's
    # bronze two-horn badge on a cord
    m = gnat.NativePropMesh()
    for sx in (-1, 1):
        rect_loft(m, [(-0.085, 0.0042, 0.0095), (0.155, 0.0042, 0.0095), (0.162, 0.0036, 0.0080)], 0,
                  off=(sx * 0.0044, 0, 0))
    for k in range(11):
        y = -0.05 + k * 0.018
        depth = 0.0038 if k % 5 == 4 else 0.0022
        box(m, (0.0, y, 0.0094 - depth * 0.5 + 0.0012), (0.0089, 0.0012, depth * 0.5), 1)
    for k in range(4):
        ring(m, (0, 0.13 + k * 0.0045, 0), 0.0105, 0.0012, 2, "xz", n=14, nv=4)
    tube(m, [(0, 0.146, 0.0105), (0, 0.158, 0.03), (0, 0.15, 0.05)], 0.0011, 2, n=5)
    lathe(m, [(-0.002, 0.0003), (-0.002, 0.012), (0.002, 0.012), (0.002, 0.0003)], 3, axis="x", off=(0, 0.146, 0.062), n=18)
    for sy in (-1, 1):
        tube(m, [(0.0, 0.146 + sy * 0.004, 0.058), (0.0, 0.146 + sy * 0.016, 0.054), (0.0, 0.146 + sy * 0.026, 0.044),
                 (0.0, 0.146 + sy * 0.028, 0.03), (0.0, 0.146 + sy * 0.022, 0.022)],
             [(0.0042, 0.0032), (0.0036, 0.0028), (0.003, 0.0024), (0.0022, 0.0018), (0.0012, 0.001)], 3, n=8)
    out.append(("xg_twohorns_badge_tally", m, [M("#a88a62", "wood.carved", 0.0, 0.6), LEATHER_DARK, ROPE, BRONZE],
                meta("Two Horns Factor's Notched Split Tally with the Two-Horn Badge", "R", "fist")))
    return out


def _salvage() -> List[Built]:
    out: List[Built] = []
    # the cutting bar: an octagonal iron bar, a chisel foot, a hooked flattened cutting head forward (+Z), a hide wrap
    m = gnat.NativePropMesh()
    lathe(m, [(-0.3, 0.0158), (0.62, 0.0158)], 0, n=8, phase=math.pi / 8)
    rect_loft(m, [(-0.3, 0.0158, 0.0158), (-0.33, 0.0105, 0.0175), (-0.36, 0.0032, 0.018), (-0.365, 0.0008, 0.0172)], 1)
    tube(m, [(0, 0.6, 0), (0, 0.66, 0.004), (0, 0.705, 0.024), (0, 0.735, 0.058), (0, 0.738, 0.095), (0, 0.726, 0.118)],
         [(0.0158, 0.0158), (0.0168, 0.013), (0.0185, 0.0085), (0.0195, 0.0055), (0.0185, 0.0032), (0.012, 0.0012)], 1, n=10)
    for k in range(12):
        ring(m, (0, -0.07 + k * 0.0145, 0), 0.0172, 0.0026, 2, "xz", n=14, nv=5)
    out.append(("xg_salvage_cutting_bar", m, [IRON_PIT, RUST, HIDE],
                meta("Salvagers' Guild Hooked Iron Hull-Cutting Bar", "R", "fist",
                     support=[0.0, 0.16, 0.0, 0.0, 0.46, 0.0])))
    return out


def build_all(only: Optional[List[str]] = None) -> List[Dict[str, Any]]:
    built: List[Built] = []
    for fn in (_goldsmith, _spicer, _alchemist, _mason, _weaver, _crafts, _office, _houses, _salvage):
        built.extend(fn())
    ids = [b[0] for b in built]
    assert ids == XG_IDS, f"built {ids} != {XG_IDS}"
    recs: List[Dict[str, Any]] = []
    for pid, mesh, slots, pm in built:
        if only and pid not in only:
            continue
        _check_library(slots)
        rec = pdp._export_prop_glb(pid, mesh, slots, pm)
        rec["name"] = rec["label"]
        recs.append(rec)
    return recs


# ==============================================================================
# 5. REGISTRATION (upsert by id) AND ACTIVITY BINDINGS (both twins)
# ==============================================================================

def _json_dump_like(path: Path, data: Any, raw: str) -> None:
    """Write data back in the file's own format: indent 1, a final newline, escaped unless it already holds non-ASCII."""
    ea = not any(ord(ch) > 127 for ch in raw)
    if "\\u" in raw:
        ea = True
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(json.dumps(data, indent=1, ensure_ascii=ea) + "\n")


ROW_KEYS = ("id", "label", "hand", "kind", "glb", "grip", "people", "culture_label", "subset", "name", "upright", "support",
            "two_hand", "hang", "hang_clear", "godot_native")


def register(recs: List[Dict[str, Any]]) -> int:
    raw = NATIVE_PROPS.read_text(encoding="utf-8")
    doc = json.loads(raw)
    rows = doc["props"]
    at = {r["id"]: i for i, r in enumerate(rows)}
    n = 0
    for rec in recs:
        row = {k: rec[k] for k in ROW_KEYS if k in rec}
        if rec["id"] in at:
            rows[at[rec["id"]]] = row
        else:
            rows.append(row)
        n += 1
    _json_dump_like(NATIVE_PROPS, doc, raw)
    return n


# (activity, layer, key) -> override; this builder's keys only
P = lambda **kw: {"prop": dict(kw)}  # noqa: E731
GUILD_WORK = {
    # by_trade: the guilds (the sim's works kinds where it has one: goldsmiths, weavers, wheel-works, cacao-house,
    # tea-terraces, assay-house)
    "goldsmiths": P(R="xg_chasing_hammer", L="xg_ring_mandrel"),
    "spicers": {"prop": {"R": "xg_mortar_pestle", "both": True}},
    "alchemists": P(R="xg_crucible_tongs", L="xg_alembic_flask"),
    "masons": P(R="xg_mason_mallet", L="xg_bolster_chisel"),
    "weavers": P(R="xg_brocade_shuttle", L="xg_silk_skein"),
    "dyers": P(R="xg_dye_stick"),
    "silk growers": P(L="xg_tea_picking_basket"),
    "wheel-works": P(R="xg_chasing_hammer", L="xg_repousse_punch"),
    "lacquerers": P(R="xg_lacquer_brush"),
    "cacao-house": P(R="xg_cacao_paddle"),
    "tea-terraces": P(L="xg_tea_picking_basket"),
    "assay-house": P(R="xg_crucible_tongs", L="xg_reagent_vial"),
    "salvagers": P(R="xg_salvage_cutting_bar"),
    "money changers": P(L="xg_changers_tray"),
    "merchants' guild": P(L="xg_qud_purse"),
    "toll and customs": P(R="xg_toll_seal", L="xg_factor_fifth_ledger"),
    "golden tears": P(L="xg_tears_counting_ledger"),
    "rare devisers": P(L="xg_deviser_licence_plaque"),
    "two horns": P(R="xg_twohorns_badge_tally"),
}
TIER_WORK = {
    # by_role: the scope's tiers (section 2), which the fits builder adds to people xanadu
    "guild_goldsmith": P(R="xg_chasing_hammer", L="xg_ring_mandrel"),
    "guild_spicer": {"prop": {"R": "xg_mortar_pestle", "both": True}},
    "guild_alchemist": P(R="xg_crucible_tongs", L="xg_alembic_flask"),
    "guild_mason": P(R="xg_mason_mallet", L="xg_bolster_chisel"),
    "craft_weaver_dyer": P(R="xg_brocade_shuttle", L="xg_silk_skein"),
    "craft_silk_grower": P(L="xg_tea_picking_basket"),
    "craft_wheelwright_qiblai": P(R="xg_chasing_hammer", L="xg_repousse_punch"),
    "craft_lacquerer": P(R="xg_lacquer_brush"),
    "craft_cacao_tea_hand": P(R="xg_cacao_paddle"),
    "salvager_xanadui": P(R="xg_salvage_cutting_bar"),
    "merchant_guild": P(L="xg_qud_purse"),
    "money_changer": P(L="xg_changers_tray"),
    "sultan_factor": P(L="xg_factor_fifth_ledger"),
    "toll_officer": P(R="xg_toll_seal", L="xg_factor_fifth_ledger"),
    "assayer_strongwall": P(R="xg_crucible_tongs", L="xg_reagent_vial"),
    "tears_clerk": P(L="xg_tears_counting_ledger"),
    "deviser_licence_keeper": P(L="xg_deviser_licence_plaque"),
    "twohorns_factor": P(R="xg_twohorns_badge_tally"),
}
BINDINGS: List[Tuple[str, str, str, Dict[str, Any]]] = [
    ("BUY", "by_people", "xanadu", P(L="xg_qud_purse")),
    ("SELL", "by_people", "xanadu", P(L="xg_qud_purse")),
    ("SELL", "by_role", "money_changer", P(L="xg_changers_tray")),
    ("SELL", "by_role", "guild_spicer", P(R="xg_spice_scoop", L="xg_spice_balance")),
    ("CRAFT", "by_role", "guild_goldsmith", P(R="xg_mouth_blowpipe", L="xg_ring_mandrel")),
    ("CRAFT", "by_role", "craft_wheelwright_qiblai", P(R="xg_chasing_hammer", L="xg_repousse_punch")),
    ("CRAFT", "by_role", "guild_mason", P(R="xg_mason_mallet", L="xg_bolster_chisel")),
    ("REPAIR", "by_role", "guild_mason", P(R="xg_mason_mallet", L="xg_plumb_bob")),
    ("COUNT", "by_people", "xanadu", {"clips": ["count_coins"], "prop": {"L": "xg_changers_tray"}}),
    ("COUNT", "by_role", "money_changer", P(L="xg_changers_tray")),
    ("COUNT", "by_role", "sultan_factor", P(L="xg_factor_fifth_ledger")),
    ("COUNT", "by_role", "tears_clerk", P(L="xg_tears_counting_ledger")),
    ("COUNT", "by_role", "twohorns_factor", P(R="xg_twohorns_badge_tally")),
    ("COUNT", "by_role", "deviser_licence_keeper", P(L="xg_deviser_licence_plaque")),
    ("KEEP_SHOP", "by_people", "xanadu", P(L="xg_qud_purse")),
    ("KEEP_SHOP", "by_role", "guild_spicer", P(R="xg_spice_scoop", L="xg_saffron_casket")),
    ("KEEP_SHOP", "by_role", "guild_goldsmith", P(R="xg_burnisher", L="xg_gold_leaf_book")),
    ("KEEP_SHOP", "by_role", "money_changer", P(L="xg_changers_tray")),
    ("KEEP_SHOP", "by_role", "merchant_guild", P(L="xg_qud_purse")),
    ("COLLECT_TOLL", "by_people", "xanadu", P(R="xg_toll_seal", L="xg_factor_fifth_ledger")),
    ("WEAVE", "by_people", "xanadu", {"clips": ["weave"], "prop": {"R": "xg_brocade_shuttle", "L": "xg_silk_skein"}}),
    ("ALCHEMY", "by_people", "xanadu", P(R="xg_crucible_tongs", L="xg_alembic_flask")),
    ("ALCHEMY", "by_role", "guild_alchemist", P(R="xg_reagent_vial", L="xg_alembic_flask")),
    ("ALCHEMY", "by_role", "assayer_strongwall", P(R="xg_crucible_tongs", L="xg_reagent_vial")),
] + [("WORK", "by_trade", k, v) for k, v in GUILD_WORK.items()] + [("WORK", "by_role", k, v) for k, v in TIER_WORK.items()]


def bind() -> int:
    """Set this builder's keys in both activities.json twins, from the first twin read fresh; the twins stay identical."""
    raw = ACTIVITIES[0].read_text(encoding="utf-8")
    raw_g = ACTIVITIES[1].read_text(encoding="utf-8")
    assert raw == raw_g, "the activities.json twins differ before the bind: python3 godot/tools/sync_core.py --check"
    doc = json.loads(raw)
    A = doc["activities"]
    for act, layer, key, val in BINDINGS:
        e = A[act]
        assert "alias" not in e, f"{act} is an alias"
        e.setdefault(layer, {})[key] = val
    for p in ACTIVITIES:
        _json_dump_like(p, doc, raw)
    return len(BINDINGS)


def main() -> None:
    args = sys.argv[1:]
    only = None
    if "--only" in args:
        only = args[args.index("--only") + 1].split(",")
    t0 = time.perf_counter()
    recs = build_all(only)
    total = 0
    for rec in recs:
        p = pdp.OUT_PROPS_DIR / f"{rec['id']}.glb"
        assert_glb_100pct_pbr(p)
        total += p.stat().st_size
        print(f"  {rec['id'] + '.glb':<34} {p.stat().st_size / 1024.0:7.1f} KB  1K PBR ok")
    if not only:
        manifest = {"compiler_version": 2, "culture": "xanadu", "module": "xanadu_guild_props", "prop_count": len(recs),
                    "total_glb_mb": round(total / (1024.0 * 1024.0), 2), "people": "xanadu",
                    "props": [{k: r[k] for k in ROW_KEYS if k in r} for r in recs]}
        MANIFEST_OUT.parent.mkdir(parents=True, exist_ok=True)
        with open(MANIFEST_OUT, "w", encoding="utf-8", newline="\n") as f:
            f.write(json.dumps(manifest, indent=1) + "\n")
    print(f"[OK] {len(recs)} xg_ props in {time.perf_counter() - t0:.1f}s")
    if "--register" in args:
        print(f"[OK] upserted {register(recs)} rows into {NATIVE_PROPS.relative_to(REPO_ROOT)}")
    if "--bind" in args:
        print(f"[OK] set {bind()} activity bindings in both activities.json twins")


if __name__ == "__main__":
    main()
