#!/usr/bin/env python3
"""Godot-native 1K PBR hand props for the eight Prismatic Orders (`settlements/xanadu/GUILDS-FITS-PROPS-SCOPE.md` 8.1-8.9).

    python3 godot/tools/godot_native_garments/prismatic_orders_props_native.py              # build the GLBs + manifest
    python3 godot/tools/godot_native_garments/prismatic_orders_props_native.py --register   # build, then upsert the
        records into godot/data/characters/godot_native_props.json and bind them in BOTH activities.json twins
    python3 godot/tools/godot_native_garments/prismatic_orders_props_native.py --register-only   # no rebuild

What it builds (the `ord_*` rows of section 8, less `ord_viridian_tea_brick_stack`, which is cargo):
  - 36 single props, one per scope row;
  - the spoke banner staff as EIGHT ids, `ord_spoke_banner_staff_<colour>` (crimson, saffron, gold, green, turquoise,
    blue, violet, white). The hand-prop pipeline (KCharFigure, KCharNativeKits) loads one GLB per id and has no
    material-swap hook for a held prop, so the scope's "one mesh, eight material swaps" is built as eight GLBs of the
    same mesh with the silk band repainted. A `variant_of: "ord_spoke_banner_staff"` and `colour` key on each record
    group them;
  - the dao's lacquered scabbard, `ord_violet_dao_scabbard` (kind `sheath`, linked two-way with `ord_violet_dao`).
  45 GLBs in all, palm-centred, in `godot/data/characters/pieces/props/` (gitignored; this script is their source).

The records go to `out/prismatic_orders_props_manifest.json`, which `merge_native_overlay.py` reads with every other
`*_manifest.json` when it rebuilds `godot_native_props.json`; `--register` also upserts them into that JSON by id now,
so the entries are there before the next merge and survive it.

Frames (character-modeling, references/arms-props-and-godot-native.md): the grip is the origin; a fist's haft runs
along +Y, +X out of the palm, +Z along the knuckles. Flat-held books and boards rest on the palm with their face on +X
(`upright: [1,0,0]`); vessels keep +Y up (`upright: [0,1,0]`) and stand in front of the palm (+X) or off a side
handle (+Z), as the existing Order props (`azure_hooded_keeper_lamp`, `poppy_sap_bowl`) do. Blades run +Y with the
cutting edge on +Z; the scabbard's mouth sits at [0, 0.04, 0] with its chape down -Y curving to +Z. The bow is held
in L with limbs on +-Y and the live string on -Z (no modelled string). Two-hand hafts carry `support`.

Kernel: the self-contained PBR prop kernel and exporter of `pilgrimage_diplomacy_props_native.py` (imported, not
copied); every surface samples a `core/materials/library/` set. In-world marks are Xanadui (the Sultanate's script,
`lore/tongues-of-krator.html`): syllable blocks with head bars, stacked sub-letters, nasal dots and kill strokes, and
the eight-spoked wheel as the full stop. No English anywhere.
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
cloth_strip = pdn._add_draped_cloth_strip
medallion_cord = pdn._add_medallion_cord_and_bail

REPO = HERE.parents[2]
CHAR_DIR = REPO / "godot" / "data" / "characters"
OUT_PROPS_DIR = pdn.OUT_PROPS_DIR
MANIFEST_OUT = HERE / "out" / "prismatic_orders_props_manifest.json"
NATIVE_PROPS = CHAR_DIR / "godot_native_props.json"
ACT_TWINS = [CHAR_DIR / "activities.json", REPO / "core" / "charactermodels" / "data" / "activities.json"]
TAU = 2.0 * math.pi
SUBSET = "Prismatic Orders Hand Props"

# The eight Orders: banner colour (sRGB), the spoke index on the colour wheel, the monk tier it dresses.
ORDERS: List[Tuple[str, str, int, str, str]] = [
    # colour,      hex,       spoke, tier,                     label
    ("crimson",   "#a3161c", 0, "monk_crimson",          "Order of the Flashing Eye"),
    ("saffron",   "#e08a1a", 1, "xan_saffron_prismarch", "Order of Longsong (the History Monks' spoke)"),
    ("gold",      "#d4a514", 2, "monk_beacon",           "Order of the Beacon"),
    ("green",     "#2f7a3a", 3, "monk_viridian",         "Order of Viridian Thought"),
    ("turquoise", "#1f9e9a", 4, "monk_iridescent",       "Iridescent Order"),
    ("blue",      "#1f4fa8", 5, "monk_azure",            "Order of the Azure Dream"),
    ("violet",    "#5b2a8c", 6, "monk_violet_storm",     "Order of the Violet Storm"),
    ("white",     "#ece8dc", 7, "monk_white_lily",       "Order of the White Lily"),
]
ORDER_HEX = {c: h for c, h, _, _, _ in ORDERS}
WHEEL_RGB = [tuple(int(h[i:i + 2], 16) for i in (1, 3, 5)) for _, h, _, _, _ in ORDERS]

BANNER_IDS = [f"ord_spoke_banner_staff_{c}" for c, *_ in ORDERS]
SINGLE_IDS = [
    "ord_council_tally_rod", "ord_abbot_seal_case", "ord_song_fragment_scroll",
    "ord_crimson_sighting_board", "ord_crimson_signal_mirror_pair", "ord_crimson_tally_cord", "ord_crimson_watch_cloak_roll",
    "ord_saffron_eighth_coffer", "ord_saffron_chronicle_codex",
    "ord_beacon_lamp_trimmer_kit", "ord_beacon_oil_ewer", "ord_beacon_salvage_lens_shard", "ord_beacon_watch_hourglass",
    "ord_viridian_plucking_basket", "ord_viridian_pruning_knife", "ord_viridian_brick_press_mould", "ord_viridian_council_kettle",
    "ord_iridescent_light_bowl", "ord_iridescent_ford_pole", "ord_iridescent_offering_opal_dish",
    "ord_azure_night_fishing_lamp", "ord_azure_fish_spear", "ord_azure_lotus_mortar", "ord_azure_bathing_ewer", "ord_azure_dream_ledger",
    "ord_violet_recurve_bow", "ord_violet_practice_sword", "ord_violet_dao", "ord_violet_dao_scabbard", "ord_violet_raid_horn", "ord_violet_vow_cord",
    "ord_lily_poppy_scoring_knife", "ord_lily_latex_scraper_cup", "ord_lily_dosing_spoon_set", "ord_lily_bandage_roll",
    "ord_lily_herb_satchel", "ord_lily_share_ledger",
]
ALL_IDS = BANNER_IDS + SINGLE_IDS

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


def part(dst: gnat.NativePropMesh, build: Callable[[gnat.NativePropMesh], None],
         R: Optional[np.ndarray] = None, t: Sequence[float] = (0.0, 0.0, 0.0)) -> None:
    """Build a part in its own frame, then rotate by R and move by t into dst."""
    tmp = gnat.NativePropMesh()
    build(tmp)
    Rm = np.eye(3) if R is None else np.asarray(R, dtype=np.float64)
    tv = np.asarray(t, dtype=np.float64)
    for P, N, UV, UV2, T, MID in zip(tmp.P, tmp.N, tmp.UV, tmp.UV2, tmp.T, tmp.MAT_ID):
        dst.P.append(((P.astype(np.float64) @ Rm.T) + tv).astype(np.float32))
        dst.N.append((N.astype(np.float64) @ Rm.T).astype(np.float32))
        dst.UV.append(UV)
        dst.UV2.append(UV2)
        dst.MAT_ID.append(MID)
    off = dst._v_off
    for T in tmp.T:
        dst.T.append(T + off)
    dst._v_off += tmp._v_off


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
    """A tube through control points (Catmull-Rom), radius a float or a per-control list; rb flattens the section."""
    P = np.asarray(pts, dtype=np.float64)
    k = len(P)
    rr = np.full(k, r, dtype=np.float64) if np.isscalar(r) else np.asarray(r, dtype=np.float64)
    rb_arr = rr if rb is None else (np.full(k, rb, dtype=np.float64) if np.isscalar(rb) else np.asarray(rb, dtype=np.float64))
    out_p, out_r = [], []
    for i in range(k - 1):
        p0 = P[max(i - 1, 0)]
        p1, p2 = P[i], P[i + 1]
        p3 = P[min(i + 2, k - 1)]
        for s in range(sub):
            u = s / sub
            u2, u3 = u * u, u * u * u
            q = 0.5 * ((2 * p1) + (-p0 + p2) * u + (2 * p0 - 5 * p1 + 4 * p2 - p3) * u2 + (-p0 + 3 * p1 - 3 * p2 + p3) * u3)
            out_p.append(tuple(q))
            out_r.append((rr[i] + (rr[i + 1] - rr[i]) * u, rb_arr[i] + (rb_arr[i + 1] - rb_arr[i]) * u))
    out_p.append(tuple(P[-1]))
    out_r.append((rr[-1], rb_arr[-1]))
    tube(m, out_p, out_r, mat_slot=slot, n_seg=n, cap_ends=cap)


def disc_y(m: gnat.NativePropMesh, c: Sequence[float], r: float, h: float, slot: int, n: int = 28) -> None:
    lathe_y(m, [(-h / 2, 0.0005), (-h / 2, r), (h / 2, r), (h / 2, 0.0005)], n_seg=n, mat_slot=slot, offset=tuple(c))


def hang_wrap(src: gnat.NativePropMesh) -> gnat.NativePropMesh:
    """A prop modelled upright (+Y up) with its bail along Z over the top at the origin, turned for `hang: [0,0,1]`:
    the bail becomes the grip's Y and the body hangs along +Z (KCharFigure._hang_turn levels the bail and swings the
    prop so its hang axis points down)."""
    R = rot_x(-math.pi / 2)
    for i in range(len(src.P)):
        src.P[i] = (src.P[i].astype(np.float64) @ R.T).astype(np.float32)
        src.N[i] = (src.N[i].astype(np.float64) @ R.T).astype(np.float32)
    return src


# ==============================================================================
# Painters: Xanadui syllable script, the colour wheel, stripes (no English)
# ==============================================================================

def _to_srgb_img(alb: np.ndarray) -> Image.Image:
    return Image.fromarray(np.rint(np.power(np.clip(alb, 0.0, 1.0), 1.0 / 2.2) * 255.0).astype(np.uint8), "RGB")


def art(draw_fn: Callable[[ImageDraw.ImageDraw, ImageDraw.ImageDraw, int, int], None],
        size: Tuple[int, int] = (512, 512), flip_v: bool = True, gloss_mask: float = 0.0,
        h_gain: float = 0.40) -> Callable[[np.ndarray, np.ndarray, np.ndarray], None]:
    """A band painter drawing at the geometry's own aspect (size), resized into the atlas band. The band's v runs
    bottom-up on the geometry, so the art is flipped (flip_v) to read upright. gloss_mask: roughness where raised."""
    def _paint(alb: np.ndarray, hgt: np.ndarray, rgh: np.ndarray) -> None:
        sh, sw = alb.shape[:2]
        aw, ah = size
        im = _to_srgb_img(alb).resize((aw, ah), Image.Resampling.LANCZOS)
        hm = Image.new("L", (aw, ah), 128)
        draw_fn(ImageDraw.Draw(im), ImageDraw.Draw(hm), aw, ah)
        if flip_v:
            im = im.transpose(Image.Transpose.FLIP_TOP_BOTTOM)
            hm = hm.transpose(Image.Transpose.FLIP_TOP_BOTTOM)
        im = im.resize((sw, sh), Image.Resampling.LANCZOS)
        hm = hm.resize((sw, sh), Image.Resampling.LANCZOS)
        alb[:] = np.power(np.asarray(im, dtype=np.float32) / 255.0, 2.2)
        hv = np.asarray(hm, dtype=np.float32) / 255.0
        hgt[:] = np.clip(hgt + (hv - 0.5) * h_gain, 0.0, 1.0)
        if gloss_mask > 0.0:
            rgh[:] = np.where(hv > 0.62, np.minimum(rgh, gloss_mask), rgh)
    return _paint


def xan_glyph(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, x: float, y: float, s: float,
              col: Tuple[int, int, int], rng: random.Random, hv: int = 92) -> None:
    """One Xanadui syllable block: a slanted head bar, a heavy stem, a vowel sign, maybe a stacked sub-letter, a
    nasal dot or a kill stroke (tongues-of-krator: one letter per syllable, the heavy slanted weight of Tocharian)."""
    w = max(2, int(s * 0.16))
    sl = s * 0.18                                       # the slant
    dc.line([(x, y), (x + s * 0.78, y - s * 0.06)], fill=col, width=w)          # head bar
    dh.line([(x, y), (x + s * 0.78, y - s * 0.06)], fill=hv, width=w)
    form = rng.randrange(5)
    stem_x = x + s * (0.20 + 0.36 * rng.random())
    dc.line([(stem_x, y), (stem_x - sl, y + s * 0.82)], fill=col, width=w)
    dh.line([(stem_x, y), (stem_x - sl, y + s * 0.82)], fill=hv, width=w)
    if form in (0, 3):                                  # a bowl hung off the stem
        dc.arc([stem_x - sl - s * 0.05, y + s * 0.30, stem_x + s * 0.36, y + s * 0.78], 300, 120, fill=col, width=max(1, w - 1))
        dh.arc([stem_x - sl - s * 0.05, y + s * 0.30, stem_x + s * 0.36, y + s * 0.78], 300, 120, fill=hv, width=max(1, w - 1))
    if form in (1, 4):                                  # a second stroke crossing
        dc.line([(x + s * 0.05, y + s * 0.45), (x + s * 0.66, y + s * 0.34)], fill=col, width=max(1, w - 1))
        dh.line([(x + s * 0.05, y + s * 0.45), (x + s * 0.66, y + s * 0.34)], fill=hv, width=max(1, w - 1))
    if form == 2:                                       # the breath tail curling under
        dc.arc([stem_x - sl - s * 0.30, y + s * 0.62, stem_x - sl + s * 0.06, y + s * 1.02], 0, 200, fill=col, width=max(1, w - 1))
        dh.arc([stem_x - sl - s * 0.30, y + s * 0.62, stem_x - sl + s * 0.06, y + s * 1.02], 0, 200, fill=hv, width=max(1, w - 1))
    vs = rng.randrange(4)                               # vowel sign: above, after, below or none
    if vs == 0:
        dc.arc([x + s * 0.30, y - s * 0.40, x + s * 0.78, y + s * 0.02], 200, 340, fill=col, width=max(1, w - 1))
    elif vs == 1:
        dc.line([(x + s * 0.80, y - s * 0.02), (x + s * 0.70, y + s * 0.70)], fill=col, width=max(1, w - 1))
    elif vs == 2:
        dc.line([(stem_x - sl, y + s * 0.86), (stem_x - sl + s * 0.30, y + s * 1.02)], fill=col, width=max(1, w - 1))
    extra = rng.randrange(6)
    if extra == 0:                                      # the nasal dot
        r = max(1.5, s * 0.07)
        dc.ellipse([x + s * 0.62 - r, y - s * 0.30 - r, x + s * 0.62 + r, y - s * 0.30 + r], fill=col)
    elif extra == 1:                                    # the kill stroke
        dc.line([(x + s * 0.72, y + s * 0.80), (x + s * 0.90, y + s * 0.58)], fill=col, width=max(1, w - 1))
    elif extra == 2:                                    # a consonant stacked small beneath
        ss = s * 0.45
        dc.line([(stem_x - sl, y + s * 0.92), (stem_x - sl + ss * 0.7, y + s * 0.90)], fill=col, width=max(1, w - 2))
        dc.line([(stem_x - sl + ss * 0.35, y + s * 0.91), (stem_x - sl + ss * 0.22, y + s * 1.25)], fill=col, width=max(1, w - 2))


def xan_wheel(dc: ImageDraw.ImageDraw, dh: Optional[ImageDraw.ImageDraw], cx: float, cy: float, r: float,
              col: Tuple[int, int, int], width: int = 3, spoke_cols: bool = False, hi: Optional[int] = None,
              hv: int = 196) -> None:
    """The eight-spoked wheel (the full stop, and the Prismarchy's colour wheel when spoke_cols)."""
    for k in range(8):
        a = -math.pi / 2 + k * TAU / 8.0
        c = WHEEL_RGB[k] if spoke_cols else col
        wdt = width * (2 if hi == k else 1)
        if spoke_cols:
            p0 = (cx, cy)
            p1 = (cx + math.cos(a - TAU / 16) * r, cy + math.sin(a - TAU / 16) * r)
            p2 = (cx + math.cos(a + TAU / 16) * r, cy + math.sin(a + TAU / 16) * r)
            dc.polygon([p0, p1, p2], fill=c)
        dc.line([(cx, cy), (cx + math.cos(a) * r, cy + math.sin(a) * r)], fill=col if not spoke_cols else (230, 190, 80), width=wdt)
        if dh is not None:
            dh.line([(cx, cy), (cx + math.cos(a) * r, cy + math.sin(a) * r)], fill=hv, width=wdt)
    dc.ellipse([cx - r, cy - r, cx + r, cy + r], outline=col, width=width + 1)
    dc.ellipse([cx - r * 0.18, cy - r * 0.18, cx + r * 0.18, cy + r * 0.18], fill=col)
    if dh is not None:
        dh.ellipse([cx - r, cy - r, cx + r, cy + r], outline=hv, width=width + 1)
        if hi is not None:
            a = -math.pi / 2 + hi * TAU / 8.0
            dh.line([(cx, cy), (cx + math.cos(a) * r, cy + math.sin(a) * r)], fill=255, width=width * 3)


def text_block(dc, dh, x0, y0, x1, y1, s, col, seed, vertical=False, hv=92, stop_every=7):
    rng = random.Random(seed)
    if vertical:
        x = x0
        while x + s <= x1:
            y = y0 + s * 0.4
            k = 0
            while y + s * 1.1 <= y1:
                if k and k % stop_every == 0:
                    xan_wheel(dc, dh, x + s * 0.4, y + s * 0.35, s * 0.32, col, width=1, hv=hv)
                else:
                    xan_glyph(dc, dh, x, y, s, col, rng, hv)
                y += s * 1.35
                k += 1
            x += s * 1.3
    else:
        y = y0 + s * 0.4
        while y + s * 1.1 <= y1:
            x = x0
            k = 0
            while x + s <= x1:
                if k and k % stop_every == 0:
                    xan_wheel(dc, dh, x + s * 0.4, y + s * 0.35, s * 0.32, col, width=1, hv=hv)
                else:
                    xan_glyph(dc, dh, x, y, s, col, rng, hv)
                x += s * 1.15
                k += 1
            y += s * 1.6


def stripes(n_bands: int, a: Tuple[int, int, int], b: Tuple[int, int, int], horiz: bool = True):
    def fn(dc, dh, W, H):
        for i in range(n_bands):
            c = a if i % 2 == 0 else b
            if horiz:
                y0, y1 = int(i * H / n_bands), int((i + 1) * H / n_bands)
                dc.rectangle([0, y0, W, y1], fill=c)
                dh.rectangle([0, y0, W, y1], fill=140 if i % 2 else 116)
            else:
                x0, x1 = int(i * W / n_bands), int((i + 1) * W / n_bands)
                dc.rectangle([x0, 0, x1, H], fill=c)
    return fn


# ==============================================================================
# Material shorthands (every slot names a library set)
# ==============================================================================

def M(color: str, lib: str, rough: float, metal: float = 0.0, relief: str = "", painter=None,
      strength: float = 2.6, emissive: Optional[str] = None, e_en: float = 2.0) -> Dict[str, Any]:
    d: Dict[str, Any] = {"color": color, "metallic": metal, "roughness": rough, "relief": relief, "fabric": lib,
                         "relief_strength": strength}
    if painter is not None:
        d["painter"] = painter
    if emissive is not None:
        d["emissive"] = emissive
        d["emissive_energy"] = e_en
    return d


GILT = lambda: M("#d8aa3e", "metal.gold", 0.22, 0.94, "watered_fluted")  # noqa: E731
BRASS = lambda: M("#c79a44", "metal.brass.burnished", 0.28, 0.92, "watered_fluted")  # noqa: E731
IRON = lambda: M("#4a4846", "metal.iron.pitted", 0.52, 0.86, "")  # noqa: E731
STEEL = lambda: M("#9a9c9e", "metal.steel.hammered", 0.26, 0.92, "")  # noqa: E731
LACQ_RED = lambda: M("#5e1610", "wood.lacquer.crimson", 0.18, 0.02, "")  # noqa: E731
LACQ_BLK = lambda: M("#1e1a18", "wood.lacquer", 0.16, 0.02, "")  # noqa: E731
CEDAR = lambda: M("#9a6a42", "wood.cedar.moorish", 0.58, 0.0, "")  # noqa: E731
WOOD = lambda: M("#7a5232", "wood.carved", 0.60, 0.0, "")  # noqa: E731
CORD = lambda col="#c8b48a": M(col, "bark.cord.braided", 0.74, 0.0, "pleated_hakama")  # noqa: E731
SILK = lambda col: M(col, "cloth.silk", 0.48, 0.0, "pleated_hakama")  # noqa: E731
LINEN = lambda col="#e2dccb": M(col, "cloth.linen.sea", 0.80, 0.0, "pleated_hakama")  # noqa: E731
LEATHER = lambda col="#6a4426": M(col, "leather.polished", 0.52, 0.0, "")  # noqa: E731
HORN = lambda col="#3a2c22": M(col, "bone.horn", 0.30, 0.0, "")  # noqa: E731
PAPER = lambda painter=None: M("#e8dcbc", "paper.parchment", 0.78, 0.0, "", painter, 1.6)  # noqa: E731


# ==============================================================================
# Record defaults
# ==============================================================================

def rec(label: str, hand: str = "R", grip: str = "fist", kind: str = "tool", **kw) -> Dict[str, Any]:
    d: Dict[str, Any] = {"label": label, "hand": hand, "kind": kind, "grip": grip, "people": "xanadu",
                         "culture_label": "Xanadu · the Prismatic Orders", "subset": SUBSET}
    d.update(kw)
    return d


def export(pid: str, m: gnat.NativePropMesh, slots: List[Dict[str, Any]], meta: Dict[str, Any], **kw) -> Dict[str, Any]:
    r = pdn._export_prop_glb(pid, m, slots, meta, **kw)
    r["src"] = "prismatic_orders_props_native"
    return r


# ==============================================================================
# 8.1 Shared by every Order
# ==============================================================================

def build_banner(colour: str, hexc: str, spoke: int, tier: str, olabel: str) -> Dict[str, Any]:
    pid = f"ord_spoke_banner_staff_{colour}"
    m = gnat.NativePropMesh()
    top = 1.62
    # 0 lacquered staff, grip wraps, ferrule
    lathe_y(m, [(-0.62, 0.0005), (-0.62, 0.011), (-0.50, 0.0145), (0.0, 0.0155), (top, 0.0140), (top + 0.02, 0.0005)], n_seg=14, mat_slot=0)
    # 1 gilt: ferrule, collars, crossbar caps, finial wheel and lotus bud
    lathe_y(m, [(-0.66, 0.0005), (-0.655, 0.006), (-0.62, 0.0125), (-0.58, 0.0165), (-0.575, 0.0005)], n_seg=14, mat_slot=1)
    for yc in (0.42, 1.0, top - 0.05):
        ring(m, (0.0, yc, 0.0), 0.0165, 0.0035, mat_slot=1, n_u=18, n_v=6)
    lathe_y(m, [(top + 0.005, 0.0005), (top + 0.01, 0.018), (top + 0.03, 0.020), (top + 0.045, 0.006), (top + 0.06, 0.005)], n_seg=14, mat_slot=1)
    wc = (0.0, top + 0.155, 0.0)
    ring(m, wc, 0.085, 0.0065, mat_slot=1, n_u=36, n_v=8, tilt_x=math.pi * 0.5)
    for k in range(8):
        a = math.pi / 2 + k * TAU / 8.0
        seg(m, (wc[0] + math.cos(a) * 0.014, wc[1] + math.sin(a) * 0.014, 0.0),
            (wc[0] + math.cos(a) * 0.082, wc[1] + math.sin(a) * 0.082, 0.0), 0.0042 if k != spoke else 0.0060, 1, 0.0030, n=8)
    ellip(m, wc, (0.016, 0.016, 0.012), mat_slot=1, n_seg=14, n_rings=8)
    lathe_y(m, [(0.0, 0.0005), (0.012, 0.012), (0.034, 0.010), (0.052, 0.0005)], n_seg=12, mat_slot=1, offset=(0.0, wc[1] + 0.088, 0.0),
            flute_amp=0.18, flute_freq=8)
    seg(m, (0.0, top + 0.06, 0.0), (0.0, wc[1] - 0.085, 0.0), 0.0055, 1, n=10)
    # crossbar the banner hangs from
    cb_y, bz = top - 0.08, -0.024
    seg(m, (-0.215, cb_y, bz), (0.215, cb_y, bz), 0.0085, 0, n=10)
    for sx in (-1.0, 1.0):
        lathe_z(m, [(-0.012, 0.0005), (-0.010, 0.011), (0.006, 0.013), (0.016, 0.0005)], n_seg=12, mat_slot=1,
                offset=(sx * 0.225, cb_y, bz))
        # silk cord tassel off each end
        seg(m, (sx * 0.225, cb_y - 0.012, bz), (sx * 0.225, cb_y - 0.10, bz), 0.0035, 3, 0.006, n=8)
    seg(m, (0.0, cb_y, 0.0), (0.0, cb_y, bz), 0.010, 1, n=10)
    # 2 the Order's silk banner: panel behind the staff, flounce above, three tongues below
    bw, bh, by = 0.40, 0.54, cb_y - 0.045 - 0.27
    box(m, (0.0, by, bz - 0.003), (bw / 2, bh / 2, 0.0025), 2, bevel=0.001)
    seg(m, (-bw / 2 - 0.004, cb_y - 0.03, bz), (bw / 2 + 0.004, cb_y - 0.03, bz), 0.016, 3, n=12)
    for k, tx in enumerate((-0.13, 0.0, 0.13)):
        L = 0.15 if k == 1 else 0.12
        cloth_strip(m, [(tx, by - bh / 2 + 0.01, bz - 0.003), (tx, by - bh / 2 - L * 0.5, bz - 0.006), (tx, by - bh / 2 - L, bz - 0.003)],
                    [0.050, 0.044, 0.020], 0.004, mat_slot=3, pleat_amp=0.0015, pleat_freq=3)
    rgb = tuple(int(hexc[i:i + 2], 16) for i in (1, 3, 5))
    ink = (40, 26, 14) if colour == "white" else (236, 196, 92)

    def draw(dc, dh, W, H):
        dc.rectangle([0, 0, W, H], fill=rgb)
        dc.rectangle([10, 10, W - 10, H - 10], outline=(226, 184, 72), width=9)
        dh.rectangle([10, 10, W - 10, H - 10], outline=200, width=9)
        xan_wheel(dc, dh, W * 0.5, H * 0.30, W * 0.30, (224, 182, 70), width=6, spoke_cols=True, hi=spoke)
        text_block(dc, dh, W * 0.14, H * 0.60, W * 0.88, H * 0.92, W * 0.085, ink, seed=101 + spoke, vertical=False, stop_every=5)
    slots = [
        M("#3a1a12", "wood.lacquer.crimson", 0.18, 0.02),
        GILT(),
        M(hexc, "cloth.silk", 0.46, 0.0, "", art(draw, (400, 540), gloss_mask=0.30), 1.4),
        M("#d9b048" if colour != "gold" else "#a3161c", "cloth.silk.shot", 0.42, 0.0, "pleated_hakama"),
    ]
    return export(pid, m, slots, rec(
        f"Processional Spoke Banner Staff ({olabel}, {colour})", "R", "fist", "staff",
        support=[0.0, 0.42, 0.0, 0.0, 1.10, 0.0], two_hand=True, variant_of="ord_spoke_banner_staff", colour=colour,
        order_tier=tier))


def build_council_tally_rod() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    # octagonal lacquered rod with notch grooves: the Order's votes and its share of the council's income
    prof = [(-0.10, 0.0005), (-0.10, 0.010)]
    y = -0.09
    for k in range(22):
        y0 = -0.07 + k * 0.018
        prof += [(y0 - 0.004, 0.0115), (y0, 0.0085 if k % 4 else 0.0070), (y0 + 0.004, 0.0115)]
    prof += [(0.34, 0.0115), (0.345, 0.0005)]
    lathe_y(m, prof, n_seg=8, mat_slot=0)
    # inlaid band of the eight colours, one per face
    lathe_y(m, [(0.30, 0.0119), (0.335, 0.0119)], n_seg=8, mat_slot=2)
    lathe_y(m, [(-0.065, 0.0119), (-0.045, 0.0119)], n_seg=8, mat_slot=2)
    # gilt caps (the saffron eighth's cap is the wheel)
    lathe_y(m, [(0.338, 0.0005), (0.338, 0.0135), (0.352, 0.0140), (0.362, 0.008), (0.366, 0.0005)], n_seg=16, mat_slot=1)
    lathe_y(m, [(-0.118, 0.0005), (-0.114, 0.008), (-0.104, 0.0135), (-0.096, 0.0130), (-0.094, 0.0005)], n_seg=16, mat_slot=1)
    for k in range(8):
        a = k * TAU / 8.0
        seg(m, (0, 0.366, 0), (math.cos(a) * 0.012, 0.364, math.sin(a) * 0.012), 0.0018, 1, n=6)
    # saffron cord and tassel from the foot
    curve(m, [(0, -0.118, 0), (0.004, -0.15, 0.01), (0.012, -0.19, 0.02)], 0.0028, 3, n=8)
    lathe_y(m, [(-0.27, 0.010), (-0.24, 0.012), (-0.205, 0.008), (-0.192, 0.004)], n_seg=14, mat_slot=3, offset=(0.012, 0.0, 0.02),
            flute_amp=0.20, flute_freq=12)
    slots = [
        M("#1c1814", "wood.lacquer", 0.20, 0.02, ""),
        GILT(),
        M("#ffffff", "wood.lacquer", 0.22, 0.0, "", stripes(8, (0, 0, 0), (0, 0, 0), horiz=False)),
        SILK("#e08a1a"),
    ]
    slots[2]["painter"] = _wheel_stripes_painter()
    return export("ord_council_tally_rod", m, slots, rec("Prismarchy Council Tally Rod (votes and the saffron eighth)"))


def _wheel_stripes_painter():
    def fn(dc, dh, W, H):
        for k in range(8):
            dc.rectangle([int(k * W / 8), 0, int((k + 1) * W / 8), H], fill=WHEEL_RGB[k])
            dh.line([(int(k * W / 8), 0), (int(k * W / 8), H)], fill=60, width=3)
    return art(fn, (512, 64), flip_v=False)


def build_abbot_seal_case() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    mc = (0.012, -0.085, 0.014)
    lathe_y(m, [(-0.040, 0.0005), (-0.040, 0.019), (-0.036, 0.021), (0.010, 0.021), (0.014, 0.0225), (0.018, 0.021)], n_seg=28,
            mat_slot=0, offset=mc, flute_amp=0.04, flute_freq=16)
    # domed lid with a lotus knop
    lathe_y(m, [(0.018, 0.0225), (0.024, 0.0230), (0.036, 0.016), (0.042, 0.007), (0.046, 0.004), (0.050, 0.0005)], n_seg=28,
            mat_slot=0, offset=mc)
    ring(m, (mc[0], mc[1] + 0.016, mc[2]), 0.0228, 0.0022, mat_slot=0, n_u=28, n_v=6)
    ring(m, (mc[0], mc[1] - 0.034, mc[2]), 0.0214, 0.0022, mat_slot=0, n_u=28, n_v=6)
    # painted enamel band (the colour wheel round the case)
    lathe_y(m, [(-0.024, 0.02125), (0.004, 0.02125)], n_seg=32, mat_slot=1, offset=mc)
    # the seal face under the case: eight spokes cut in relief
    for k in range(8):
        a = k * TAU / 8.0
        seg(m, (mc[0] + math.cos(a) * 0.003, mc[1] - 0.0415, mc[2] + math.sin(a) * 0.003),
            (mc[0] + math.cos(a) * 0.016, mc[1] - 0.0415, mc[2] + math.sin(a) * 0.016), 0.0014, 0, n=6)
    ring(m, (mc[0], mc[1] - 0.0415, mc[2]), 0.017, 0.0015, mat_slot=0, n_u=24, n_v=6)
    medallion_cord(m, (mc[0], mc[1] + 0.050, mc[2]), mat_bail=0, mat_cord=2, cord_h=0.070, cord_w=0.030)

    def band(dc, dh, W, H):
        for k in range(16):
            dc.rectangle([int(k * W / 16), 0, int((k + 1) * W / 16), H], fill=WHEEL_RGB[k % 8])
        for k in range(16):
            xan_wheel(dc, dh, (k + 0.5) * W / 16, H * 0.5, H * 0.32, (232, 190, 80), width=2)
    slots = [GILT(), M("#ffffff", "ceramic.glaze", 0.20, 0.10, "", art(band, (1024, 64), flip_v=False)), SILK("#c8302a")]
    return export("ord_abbot_seal_case", m, slots, rec("Abbot's Gilt Seal Case on a Cord (the spoke cut in the face)", "L", "wide"))


def build_song_fragment_scroll() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    # cedar roller through the fist, turned knobs, the rolled-up bulk
    lathe_y(m, [(-0.085, 0.0005), (-0.085, 0.006), (0.215, 0.006), (0.215, 0.0005)], n_seg=12, mat_slot=0)
    for yk in (-0.085, 0.215):
        ellip(m, (0.0, yk + (-0.012 if yk < 0 else 0.012), 0.0), (0.012, 0.016, 0.012), mat_slot=1, n_seg=14, n_rings=8)
    lathe_y(m, [(0.025, 0.0005), (0.025, 0.017), (0.195, 0.017), (0.195, 0.0005)], n_seg=20, mat_slot=2)
    # the unrolled sheet off the roll toward +Z, its far end rolled again
    L = 0.19
    box(m, (0.0, 0.11, 0.017 + L / 2), (0.0011, 0.085, L / 2), 2, bevel=0.0004)
    lathe_y(m, [(0.025, 0.0005), (0.025, 0.010), (0.195, 0.010), (0.195, 0.0005)], n_seg=16, mat_slot=2, offset=(0.0, 0.0, 0.017 + L + 0.008))
    # saffron silk tie trailing from the roll
    cloth_strip(m, [(0.017, 0.07, 0.0), (0.03, 0.03, 0.02), (0.035, -0.02, 0.035), (0.03, -0.07, 0.04)], [0.006, 0.007, 0.007, 0.005], 0.0015,
                mat_slot=3)

    def text(dc, dh, W, H):
        dc.rectangle([6, 6, W - 6, H - 6], outline=(150, 34, 26), width=4)
        text_block(dc, dh, 22, 18, W - 22, H - 18, 22, (36, 24, 16), seed=7, vertical=True, stop_every=6)
    slots = [CEDAR(), GILT(), PAPER(art(text, (380, 340), flip_v=False)), SILK("#e08a1a")]
    return export("ord_song_fragment_scroll", m, slots, rec("Song-Fragment Scroll on a Cedar Roller (an Order's portion of the Song)", "L", "fist"))


# ==============================================================================
# 8.2 Crimson: the Order of the Flashing Eye
# ==============================================================================

def build_crimson_sighting_board() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    # board on the palm, face +X: 0.28 (Z) x 0.20 (Y) x 0.014
    box(m, (0.007, 0.0, 0.04), (0.007, 0.10, 0.14), 0, bevel=0.003)
    box(m, (0.0145, 0.0, 0.04), (0.0006, 0.090, 0.130), 1, bevel=0.0003)    # the bearing card with the rim ticks
    # the sighting rule (alidade) with two vanes and a pivot boss
    box(m, (0.018, 0.010, 0.04), (0.0025, 0.010, 0.125), 2, R=rot_x(0.35), bevel=0.001)
    for dz in (-0.115, 0.115):
        p = np.array([0.0, 0.0, dz]) @ rot_x(0.35).T + np.array([0.018, 0.010, 0.04])
        box(m, (p[0] + 0.022, p[1], p[2]), (0.022, 0.009, 0.0012), 2, R=rot_x(0.35), bevel=0.0005)
    part(m, lambda mm: lathe_y(mm, [(0.0, 0.0005), (0.0, 0.008), (0.006, 0.006), (0.008, 0.0005)], n_seg=14, mat_slot=2),
         rot_z(-math.pi / 2), (0.020, 0.010, 0.04))
    # the wax pad in its tray at the near corner
    box(m, (0.016, -0.068, -0.075), (0.003, 0.024, 0.032), 2, bevel=0.001)
    box(m, (0.019, -0.068, -0.075), (0.0012, 0.020, 0.027), 3, bevel=0.0008)
    # plumb line and bob over the far edge (it hangs off the board, under gravity -X when the board lies flat)
    seg(m, (0.010, 0.10, 0.17), (-0.07, 0.105, 0.172), 0.0012, 4, n=6)
    part(m, lambda mm: lathe_y(mm, [(-0.020, 0.0005), (-0.012, 0.0075), (0.004, 0.0065), (0.010, 0.0015), (0.011, 0.0005)], n_seg=14, mat_slot=2),
         rot_z(math.pi / 2), (-0.082, 0.105, 0.172))

    def card(dc, dh, W, H):
        dc.rectangle([0, 0, W, H], fill=(214, 196, 158))
        cx, cy, r = W * 0.5, H * 0.5, min(W, H) * 0.44
        dc.ellipse([cx - r, cy - r, cx + r, cy + r], outline=(120, 26, 20), width=4)
        for k in range(64):
            a = k * TAU / 64
            l = 0.10 if k % 8 == 0 else 0.05
            dc.line([(cx + math.cos(a) * r, cy + math.sin(a) * r), (cx + math.cos(a) * r * (1 - l), cy + math.sin(a) * r * (1 - l))],
                    fill=(60, 30, 20), width=3 if k % 8 == 0 else 1)
        # the Rift's skyline: a broken ridge round the inner ring
        pts = []
        for k in range(97):
            a = k * TAU / 96
            rr = r * (0.70 + 0.07 * math.sin(a * 7) + 0.04 * math.sin(a * 19 + 1.3))
            pts.append((cx + math.cos(a) * rr, cy + math.sin(a) * rr))
        dc.line(pts, fill=(70, 48, 36), width=2)
        xan_wheel(dc, dh, cx, cy, r * 0.16, (163, 22, 28), width=2)
        text_block(dc, dh, W * 0.06, H * 0.04, W * 0.30, H * 0.20, 14, (60, 30, 20), seed=21)
    slots = [
        M("#6a3a22", "wood.carved", 0.62),
        PAPER(art(card, (560, 400), flip_v=False)),
        BRASS(),
        M("#9e1c18", "wax.candle", 0.34, 0.0, "salamander_scute"),
        CORD("#b8a27a"),
    ]
    return export("ord_crimson_sighting_board", m, slots, rec(
        "Flashing Eye Scout's Sighting Board (rule, plumb and wax pad)", "L", "flat", upright=[1, 0, 0]))


def build_crimson_signal_mirror_pair() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    # turned handle in the fist
    lathe_y(m, [(-0.07, 0.0005), (-0.07, 0.012), (-0.05, 0.0145), (0.04, 0.0135), (0.06, 0.016), (0.075, 0.0005)], n_seg=16, mat_slot=0)
    # the shutter frame: two round mirrors side by side (along X), facing +Z
    fy = 0.165
    for sx in (-1.0, 1.0):
        cx = sx * 0.062
        ring(m, (cx, fy, 0.0), 0.056, 0.0075, mat_slot=1, n_u=36, n_v=8, tilt_x=math.pi * 0.5)
        lathe_z(m, [(-0.004, 0.0005), (-0.004, 0.052), (0.003, 0.052), (0.004, 0.0005)], n_seg=36, mat_slot=2, offset=(cx, fy, 0.0))
        # shutter louvres above each mirror, half open (tilted slats)
        for k in range(4):
            yy = fy + 0.064 + k * 0.016
            box(m, (cx, yy, 0.010), (0.050, 0.0016, 0.010), 0, R=rot_x(0.75), bevel=0.0006)
        seg(m, (cx - 0.054, fy + 0.058, 0.0), (cx - 0.054, fy + 0.13, 0.0), 0.0035, 1, n=8)
        seg(m, (cx + 0.054, fy + 0.058, 0.0), (cx + 0.054, fy + 0.13, 0.0), 0.0035, 1, n=8)
        # a sighting hole in each mirror's centre is the speculum's bead
        ellip(m, (cx, fy, 0.005), (0.004, 0.004, 0.002), mat_slot=1, n_seg=10, n_rings=6)
    box(m, (0.0, fy, -0.006), (0.010, 0.060, 0.006), 0, bevel=0.002)
    seg(m, (-0.118, fy + 0.135, 0.0), (0.118, fy + 0.135, 0.0), 0.005, 0, n=8)
    seg(m, (0.0, 0.075, 0.0), (0.0, fy - 0.058, 0.0), 0.009, 0, n=10)
    slots = [LACQ_RED(), BRASS(), M("#d6d8da", "metal.steel.brushed", 0.06, 1.0, "")]
    return export("ord_crimson_signal_mirror_pair", m, slots, rec("Flashing Eye Relay Men's Paired Signal Mirrors in a Shutter Frame"))


def build_crimson_tally_cord() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    rng = random.Random(33)
    # the top cord through the fist, then out along +Z with the pendant strands hanging from it
    top = [(0.0, -0.06, 0.0), (0.0, 0.0, 0.0), (0.0, 0.05, 0.004), (0.006, 0.06, 0.04), (0.008, 0.04, 0.10), (0.006, 0.02, 0.16), (0.004, 0.0, 0.21)]
    curve(m, top, 0.0045, 0, n=8)
    kinds = [1, 2, 3]
    for i in range(9):
        t = 0.04 + i * 0.019
        x0, y0 = 0.007, 0.045 - (t - 0.04) * 0.30
        L = 0.11 + 0.05 * rng.random()
        pts = [(x0, y0, t), (x0 + 0.003, y0 - L * 0.5, t + 0.004), (x0 + 0.001, y0 - L, t + 0.002)]
        curve(m, pts, 0.0024, 0, n=6, sub=4)
        kind = kinds[i % 3]
        for k in range(rng.randrange(2, 5)):
            yk = y0 - 0.02 - k * 0.022
            ellip(m, (x0 + 0.002, yk, t + 0.003), (0.0055, 0.0065, 0.0055), mat_slot=kind, n_seg=10, n_rings=6)
    # the end of the top cord: a red cap knot
    ellip(m, (0.004, 0.0, 0.215), (0.008, 0.008, 0.009), mat_slot=1, n_seg=12, n_rings=8)
    slots = [CORD("#c2ab84"), M("#9e1c18", "bark.cord.braided", 0.70, 0.0, "pleated_hakama"),
             M("#262220", "bark.cord.braided", 0.72, 0.0, "pleated_hakama"), M("#c98a2a", "bark.cord.braided", 0.70, 0.0, "pleated_hakama")]
    return export("ord_crimson_tally_cord", m, slots, rec(
        "Flashing Eye Knotted Tally Cord (Lizardmen bands seen, a knot colour per kind)", "L", "fist"))


def build_crimson_watch_cloak_roll() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    # a rolled red-dun hide carried by its sling strap (modelled upright, the sling's top along Z, then hung)
    rc = (0.0, -0.20, 0.0)
    lathe_z(m, [(-0.27, 0.0005), (-0.27, 0.060), (-0.25, 0.072), (0.25, 0.072), (0.27, 0.060), (0.27, 0.0005)], n_seg=24, mat_slot=0,
            offset=rc, flute_amp=0.05, flute_freq=5)
    # the spiral of the roll's end, seen on each end
    for sz in (-1.0, 1.0):
        for k, rr in enumerate((0.052, 0.036, 0.020)):
            part(m, lambda mm, rr=rr: ring(mm, (0, 0, 0), rr, 0.0045, mat_slot=1, n_u=24, n_v=6), rot_x(math.pi / 2),
                 (rc[0], rc[1], rc[2] + sz * 0.268))
    # two buckled straps round the roll and the sling up to the fist
    for sz in (-0.16, 0.16):
        part(m, lambda mm: ring(mm, (0, 0, 0), 0.075, 0.006, mat_slot=2, n_u=28, n_v=6), rot_x(math.pi / 2), (rc[0], rc[1], rc[2] + sz))
        box(m, (rc[0] + 0.0, rc[1] + 0.076, rc[2] + sz), (0.010, 0.004, 0.012), 3, bevel=0.0015)
    curve(m, [(0.0, rc[1] + 0.078, rc[2] - 0.16), (0.0, -0.05, -0.08), (0.0, 0.0, 0.0), (0.0, -0.05, 0.12), (0.0, rc[1] + 0.078, rc[2] + 0.16)],
          0.009, 2, n=8, rb=0.003)
    slots = [M("#8a4a32", "hide.fur.brown", 0.82, 0.0, "salamander_scute"), M("#5a2c1c", "hide.leather008", 0.66),
             LEATHER("#3a2416"), IRON()]
    return export("ord_crimson_watch_cloak_roll", hang_wrap(m), slots, rec(
        "Flashing Eye Red-Dun Hide Watch Roll (for lying out on scree)", "L", "fist", hang=[0, 0, 1], hang_clear=[0.08, 0.10, 0.29],
        wear_slot="back"))


# ==============================================================================
# 8.3 Saffron: the History Monks' spoke
# ==============================================================================

def build_saffron_eighth_coffer() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    # iron-bound coffer under a top handle: outside 0.26 x 0.14 x 0.15, inside 0.23 x 0.11 x 0.10 (2.5 L)
    cy = -0.125
    box(m, (0.0, cy, 0.0), (0.070, 0.055, 0.130), 0, bevel=0.004)
    # barrel lid (half cylinder along Z)
    def lid(mm):
        g = np.zeros((2, 13, 3), dtype=np.float32)
        uv = np.zeros((2, 13, 2), dtype=np.float32)
        for i, z in enumerate((-0.131, 0.131)):
            for j in range(13):
                a = math.pi * j / 12.0
                g[i, j] = (math.cos(a) * 0.071, math.sin(a) * 0.035, z)
                uv[i, j] = (j / 12.0, i)
        mm._append_grid(g, uv, 0)
        lathe_z(mm, [(-0.131, 0.0005), (-0.131, 0.0711)], n_seg=24, mat_slot=0, scale_xy=(1.0, 0.49))
        lathe_z(mm, [(0.131, 0.0711), (0.131, 0.0005)], n_seg=24, mat_slot=0, scale_xy=(1.0, 0.49))
    part(m, lid, None, (0.0, cy + 0.055, 0.0))
    # iron straps: round the body and over the lid, corner plates, hasp and the saffron eighth's seal
    for z in (-0.095, 0.0, 0.095):
        box(m, (0.0, cy, z), (0.0725, 0.0565, 0.0085), 1, bevel=0.0015)
        curve(m, [(math.cos(math.pi * j / 8.0) * 0.073, cy + 0.055 + math.sin(math.pi * j / 8.0) * 0.037, z) for j in range(9)], 0.0055, 1, n=6, sub=2,
              rb=0.0085)
    for sx in (-1, 1):
        for sz in (-1, 1):
            box(m, (sx * 0.064, cy - 0.048, sz * 0.122), (0.010, 0.010, 0.010), 1, bevel=0.002)
    box(m, (0.073, cy + 0.03, 0.0), (0.003, 0.022, 0.016), 2, bevel=0.0012)
    part(m, lambda mm: lathe_y(mm, [(0.0, 0.0005), (0.0, 0.014), (0.004, 0.013), (0.005, 0.0005)], n_seg=18, mat_slot=3),
         rot_z(-math.pi / 2), (0.074, cy - 0.012, 0.0))
    # the top handle (along Z here; the fist's Y once hung) with its two iron stirrups
    for sz in (-1.0, 1.0):
        curve(m, [(0.0, 0.0, sz * 0.038), (0.0, -0.018, sz * 0.050), (0.0, cy + 0.092, sz * 0.055)], 0.004, 1, n=6)
    seg(m, (0.0, 0.0, -0.038), (0.0, 0.0, 0.038), 0.011, 2, n=12)
    slots = [M("#5a3a22", "wood.cedar.moorish", 0.56), IRON(), BRASS(), M("#d4821a", "wax.candle", 0.30, 0.0, "salamander_scute")]
    return export("ord_saffron_eighth_coffer", hang_wrap(m), slots, rec(
        "Iron-Bound Coffer of the Council's Eighth (qud)", "L", "fist", hang=[0, 0, 1], hang_clear=[0.13, 0.06, 0.24],
        holds={"good": "coin", "unit": "qud", "inner_m3": 0.0025, "note": "0.23 x 0.11 x 0.10 m inside"}))


def _book(m: gnat.NativePropMesh, L: float, H: float, T: float, cover_slot: int, page_slot: int, metal_slot: int,
          z0: float = 0.04) -> None:
    """A closed book on the palm: covers on +-X, pages between, spine at -Y... (the face reads from +X)."""
    box(m, (0.003, 0.0, z0), (0.003, H / 2, L / 2), cover_slot, bevel=0.0015)
    box(m, (T - 0.003, 0.0, z0), (0.003, H / 2, L / 2), cover_slot, bevel=0.0015)
    box(m, (T / 2, 0.004, z0), (T / 2 - 0.006, H / 2 - 0.004, L / 2 - 0.006), page_slot, bevel=0.001)
    # spine along Z at -Y
    part(m, lambda mm: lathe_z(mm, [(-L / 2, 0.0005), (-L / 2, T / 2), (L / 2, T / 2), (L / 2, 0.0005)], n_seg=16, mat_slot=cover_slot),
         None, (T / 2, -H / 2 + T * 0.36, z0))
    for sy in (-1, 1):
        for sz in (-1, 1):
            box(m, (T + 0.0006, sy * (H / 2 - 0.012), z0 + sz * (L / 2 - 0.012)), (0.0012, 0.012, 0.012), metal_slot, bevel=0.001)


def build_saffron_chronicle_codex() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    L, H, T = 0.30, 0.22, 0.085
    _book(m, L, H, T, 0, 1, 2)
    # the lectern strap round the book and a gilt clasp
    for z in (-0.07, 0.15):
        box(m, (T / 2, 0.0, z), (T / 2 + 0.0025, H / 2 + 0.002, 0.009), 3, bevel=0.001)
    box(m, (T + 0.004, H / 2 - 0.01, 0.04), (0.003, 0.016, 0.020), 2, bevel=0.0012)
    # the front panel: the cover's art (+X face)
    box(m, (T + 0.0004, 0.0, 0.04), (0.0006, H / 2 - 0.026, L / 2 - 0.030), 4, bevel=0.0003)

    def front(dc, dh, W, H_):
        dc.rectangle([0, 0, W, H_], fill=(120, 52, 18))
        dc.rectangle([12, 12, W - 12, H_ - 12], outline=(226, 176, 64), width=8)
        dh.rectangle([12, 12, W - 12, H_ - 12], outline=210, width=8)
        xan_wheel(dc, dh, W * 0.5, H_ * 0.42, H_ * 0.26, (226, 176, 64), width=5, hi=1)
        text_block(dc, dh, W * 0.18, H_ * 0.76, W * 0.84, H_ * 0.94, 20, (232, 184, 74), seed=55, hv=196)
    slots = [M("#7a3a14", "leather.polished", 0.48), M("#e4d6b0", "paper.parchment", 0.84, 0.0, "pleated_hakama"),
             GILT(), SILK("#e08a1a"), M("#ffffff", "leather.polished", 0.40, 0.0, "", art(front, (480, 340), flip_v=False, gloss_mask=0.22))]
    return export("ord_saffron_chronicle_codex", m, slots, rec(
        "History Monks' Bound Chronicle on a Lectern Strap", "L", "flat", upright=[1, 0, 0]))


# ==============================================================================
# 8.4 Gold: the Order of the Beacon
# ==============================================================================

def build_beacon_lamp_trimmer_kit() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    # an unrolled leather tool roll on the palm (face +X), its rolled end at -Z
    box(m, (0.004, 0.0, 0.05), (0.003, 0.085, 0.13), 0, bevel=0.0015)
    part(m, lambda mm: lathe_y(mm, [(-0.085, 0.0005), (-0.085, 0.020), (0.085, 0.020), (0.085, 0.0005)], n_seg=20, mat_slot=0),
         None, (0.020, 0.0, -0.085))
    for z in (-0.02, 0.05, 0.12):       # stitched pockets
        box(m, (0.0085, -0.045, z), (0.0015, 0.040, 0.022), 1, bevel=0.0008)
    # the shears: two blades crossed at a rivet, ring bows
    sx = 0.014
    for s in (-1.0, 1.0):
        curve(m, [(sx, 0.010 * s, -0.02), (sx, 0.004 * s, 0.03), (sx, -0.002 * s, 0.08), (sx, -0.004 * s, 0.12)], [0.004, 0.004, 0.003, 0.0008], 2, n=6,
              rb=[0.0012, 0.0012, 0.001, 0.0006])
        part(m, lambda mm: ring(mm, (0, 0, 0), 0.012, 0.0025, mat_slot=2, n_u=18, n_v=6), None, (sx, 0.018 * s, -0.035))
    ellip(m, (sx + 0.002, 0.0, 0.03), (0.0035, 0.0035, 0.0035), mat_slot=3, n_seg=10, n_rings=6)
    # three wick pins with bead heads in their pockets, the soot brush
    for k, yy in enumerate((-0.025, -0.045, -0.065)):
        seg(m, (0.012, yy, -0.03), (0.012, yy, 0.09 - 0.012 * k), 0.0015, 2, 0.0006, n=6)
        ellip(m, (0.012, yy, -0.032), (0.004, 0.004, 0.004), mat_slot=3, n_seg=10, n_rings=6)
    seg(m, (0.016, 0.055, -0.04), (0.016, 0.055, 0.09), 0.0055, 4, 0.0045, n=10)
    lathe_z(m, [(0.088, 0.006), (0.10, 0.0085), (0.14, 0.012), (0.152, 0.004)], n_seg=14, mat_slot=5, offset=(0.016, 0.055, 0.0),
            flute_amp=0.25, flute_freq=14)
    # tie thong
    curve(m, [(0.022, 0.06, -0.085), (0.03, 0.02, -0.10), (0.02, -0.04, -0.11), (0.0, -0.09, -0.10)], 0.0018, 1, n=6)
    slots = [M("#6e4a2a", "leather.buckskin", 0.70), LEATHER("#3a2414"), STEEL(), BRASS(), CEDAR(),
             M("#2a2420", "hide.fur.brown", 0.86, 0.0, "pleated_hakama")]
    return export("ord_beacon_lamp_trimmer_kit", m, slots, rec(
        "Beacon Lamp-Trimmer's Roll (shears, wick pins, soot brush)", "L", "flat", upright=[1, 0, 0]))


def _ewer(m: gnat.NativePropMesh, c: Tuple[float, float, float], s: float, body: int, metal: int, spout_long: bool = True,
          handle: bool = True) -> None:
    cx, cy, cz = c
    prof = [(-0.16, 0.0005), (-0.16, 0.070), (-0.15, 0.082), (-0.11, 0.110), (-0.04, 0.138), (0.03, 0.128), (0.08, 0.092),
            (0.115, 0.050), (0.150, 0.040), (0.170, 0.044), (0.176, 0.040)]
    lathe_y(m, [(y * s, r * s) for y, r in prof], n_seg=28, mat_slot=body, offset=c)
    lathe_y(m, [(0.176 * s, 0.040 * s), (0.180 * s, 0.046 * s), (0.196 * s, 0.040 * s), (0.215 * s, 0.018 * s), (0.232 * s, 0.006 * s),
                (0.24 * s, 0.0005)], n_seg=24, mat_slot=metal, offset=c)
    for yy in (-0.150, 0.000, 0.115):
        ring(m, (cx, cy + yy * s, cz), (0.083 if yy < -0.1 else (0.138 if yy == 0.0 else 0.051)) * s, 0.004 * s, mat_slot=metal, n_u=32, n_v=6)
    # spout: from the belly forward (+Z), rising
    if spout_long:
        sp = [(cx, cy - 0.02 * s, cz + 0.12 * s), (cx, cy + 0.04 * s, cz + 0.20 * s), (cx, cy + 0.12 * s, cz + 0.27 * s), (cx, cy + 0.22 * s, cz + 0.31 * s)]
        curve(m, sp, [0.030 * s, 0.018 * s, 0.012 * s, 0.010 * s], metal, n=14)
    else:
        curve(m, [(cx, cy + 0.10 * s, cz + 0.05 * s), (cx, cy + 0.15 * s, cz + 0.11 * s), (cx, cy + 0.17 * s, cz + 0.16 * s)],
              [0.020 * s, 0.012 * s, 0.009 * s], metal, n=12)


def build_beacon_oil_ewer() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    # 18 L brass ewer off its side handle: the handle is the fist's haft (Y at the origin), the body at +Z
    s = 1.0
    c = (0.0, -0.04, 0.155)
    _ewer(m, c, s, 0, 1, spout_long=True)
    # the side handle: a bold strap loop from the neck to the belly, its straight run through the fist
    curve(m, [(0.0, c[1] + 0.12, c[2] - 0.05), (0.0, 0.10, 0.01), (0.0, 0.05, 0.0), (0.0, -0.05, 0.0), (0.0, -0.10, 0.02),
              (0.0, c[1] - 0.06, c[2] - 0.125)], 0.011, 1, n=12, rb=0.0075)
    # salvaged reservoir plate riveted to the belly: a local calibration label (Xanadui), no Ancient text
    part(m, lambda mm: mm.add_box((0, 0, 0), (0.040, 0.026, 0.0015), mat_slot=2, bevel=0.0006), rot_y(math.pi / 2),
         (0.138, c[1] - 0.02, c[2]))

    def label(dc, dh, W, H):
        dc.rectangle([0, 0, W, H], fill=(70, 60, 52))
        dc.rectangle([4, 4, W - 4, H - 4], outline=(200, 168, 90), width=3)
        text_block(dc, dh, 12, 8, W - 12, H - 6, 16, (220, 190, 110), seed=81, hv=180, stop_every=4)
        for k in range(5):
            dc.line([(W - 20, 10 + k * (H - 20) / 4), (W - 10, 10 + k * (H - 20) / 4)], fill=(220, 190, 110), width=2)
    slots = [M("#b88a3a", "metal.brass.burnished", 0.32, 0.92, "watered_fluted"), M("#9a6a2a", "metal.bronze.cast", 0.36, 0.90, ""),
             M("#ffffff", "metal.ancient", 0.40, 0.60, "", art(label, (160, 104), flip_v=False))]
    return export("ord_beacon_oil_ewer", m, slots, rec(
        "Beacon Long-Spouted Brass Lamp-Oil Ewer (18 L)", "R", "fist", upright=[0, 1, 0],
        holds={"good": "oil", "litres": 18, "note": "the parcels cargo twin is the cargo builder's"}))


def build_beacon_salvage_lens_shard() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    cx = 0.065
    # a padded cradle on the palm: base block, two saddle cheeks
    box(m, (cx, -0.005, 0.0), (0.050, 0.012, 0.085), 0, bevel=0.004)
    for sz in (-0.06, 0.06):
        box(m, (cx, 0.020, sz), (0.040, 0.018, 0.008), 0, bevel=0.003)
        box(m, (cx, 0.034, sz), (0.036, 0.004, 0.009), 1, bevel=0.002)
    # the Fresnel shard: concentric ridged arcs of an Ancient lens, standing in the cradle (arcs in the YZ plane)
    oc = np.array([cx, -0.06, 0.0])
    for k, r0 in enumerate((0.085, 0.100, 0.115, 0.130, 0.145, 0.160)):
        a0, a1 = math.radians(60), math.radians(120)
        pts = [(oc[0], oc[1] + math.sin(a0 + (a1 - a0) * i / 10.0) * r0, oc[2] + math.cos(a0 + (a1 - a0) * i / 10.0) * r0) for i in range(11)]
        tube(m, pts, [(0.0075 + 0.0006 * k, 0.0060)] * 11, mat_slot=2, n_seg=8)
    # its broken edge: a few chips
    for i in range(4):
        ellip(m, (cx + 0.001, -0.06 + 0.08 + i * 0.022, (-1) ** i * 0.004 + 0.08), (0.004, 0.006, 0.005), mat_slot=2, n_seg=8, n_rings=5)
    # brass clips on the shard and the calibration tag on its thread
    for sz in (-0.06, 0.06):
        box(m, (cx, 0.045, sz), (0.010, 0.010, 0.003), 3, bevel=0.0012)
    curve(m, [(cx, 0.075, 0.07), (cx + 0.02, 0.06, 0.10), (cx + 0.03, 0.03, 0.115)], 0.0011, 4, n=5)
    part(m, lambda mm: mm.add_box((0, 0, 0), (0.0006, 0.022, 0.014), mat_slot=5, bevel=0.0003), rot_y(0.4), (cx + 0.032, 0.008, 0.12))

    def tag(dc, dh, W, H):
        dc.rectangle([0, 0, W, H], fill=(222, 206, 168))
        dc.ellipse([W * 0.42, 6, W * 0.58, 6 + W * 0.16], outline=(90, 60, 40), width=2)
        text_block(dc, dh, 8, H * 0.22, W - 8, H - 6, 14, (40, 28, 18), seed=91, vertical=True, stop_every=4)
    slots = [M("#4a2e1c", "wood.carved", 0.58), M("#6a1c1a", "cloth.velvet", 0.86, 0.0, "quilted_kazaghand"),
             M("#7fa8b0", "glass.clear", 0.04, 0.30, ""), BRASS(), CORD("#b49a6c"), PAPER(art(tag, (120, 200), flip_v=True))]
    return export("ord_beacon_salvage_lens_shard", m, slots, rec(
        "Beacon Relic: a Cradled Shard of the Ancient Lens with its Calibration Tag", "L", "flat", upright=[0, 1, 0]))


def build_beacon_watch_hourglass() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    # held by one of its three pillars (the pillar is the fist's haft, the glass at +Z)
    c = np.array([0.0, 0.0, 0.065])
    for yy in (-0.165, 0.165):
        disc_y(m, (c[0], yy, c[2]), 0.085, 0.020, 0, n=32)
        ring(m, (c[0], yy + (0.011 if yy > 0 else -0.011), c[2]), 0.083, 0.004, mat_slot=1, n_u=32, n_v=6)
    for k in range(3):
        a = -math.pi / 2 + k * TAU / 3.0
        px, pz = math.cos(a) * 0.065, c[2] + math.sin(a) * 0.065
        lathe_y(m, [(-0.155, 0.0005), (-0.155, 0.009), (-0.12, 0.007), (-0.06, 0.009), (0.0, 0.0075), (0.06, 0.009), (0.12, 0.007),
                    (0.155, 0.009), (0.155, 0.0005)], n_seg=12, mat_slot=1, offset=(px, 0.0, pz))
    # the two bulbs, the sand (more below: a watch half run)
    # the bulbs: the glass is one opaque material, so where sand lies behind it the glass is drawn as glazed sand
    # (slot 3), and where the bulb is empty as clear glass (slot 2); a watch half run, the sand heaped below
    lathe_y(m, [(-0.150, 0.010), (-0.140, 0.038), (-0.10, 0.050), (-0.072, 0.047)], n_seg=28, mat_slot=3, offset=tuple(c))
    lathe_y(m, [(-0.072, 0.047), (-0.05, 0.040), (-0.015, 0.012), (0.0, 0.005), (0.015, 0.012), (0.05, 0.040), (0.085, 0.049)],
            n_seg=28, mat_slot=2, offset=tuple(c))
    lathe_y(m, [(0.085, 0.049), (0.10, 0.050), (0.140, 0.038), (0.150, 0.010)], n_seg=28, mat_slot=3, offset=tuple(c))
    seg(m, (c[0], -0.07, c[2]), (c[0], 0.0, c[2]), 0.0015, 3, n=6)
    slots = [LACQ_BLK(), GILT(), M("#3a4a4c", "glass.clear", 0.03, 0.35, ""), M("#c89a52", "stone.sandstone.ashlar", 0.10, 0.05, "")]
    return export("ord_beacon_watch_hourglass", m, slots, rec(
        "Beacon Four-Hour Watch Glass in a Gilt Frame", "R", "fist", upright=[0, 1, 0]))


# ==============================================================================
# 8.5 Green: the Order of Viridian Thought
# ==============================================================================

def build_viridian_plucking_basket() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    # a small hip basket carried by its bamboo hoop (modelled upright, the hoop's top along Z, then hung)
    bc = (0.0, -0.15, 0.0)
    lathe_y(m, [(-0.075, 0.0005), (-0.075, 0.060), (-0.060, 0.085), (-0.020, 0.105), (0.040, 0.112), (0.060, 0.110)], n_seg=28,
            mat_slot=0, offset=bc, flute_amp=0.03, flute_freq=14)
    lathe_y(m, [(0.060, 0.110), (0.058, 0.102), (-0.060, 0.080), (-0.066, 0.0005)], n_seg=28, mat_slot=0, offset=bc)
    ring(m, (bc[0], bc[1] + 0.062, bc[2]), 0.111, 0.0075, mat_slot=1, n_u=36, n_v=8)
    ring(m, (bc[0], bc[1] - 0.072, bc[2]), 0.062, 0.006, mat_slot=1, n_u=28, n_v=6)
    # bamboo hoop handle over the top, through the fist
    curve(m, [(0.0, bc[1] + 0.065, -0.110), (0.0, -0.035, -0.075), (0.0, 0.0, -0.022), (0.0, 0.0, 0.022), (0.0, -0.035, 0.075),
              (0.0, bc[1] + 0.065, 0.110)], 0.0065, 1, n=8)
    # hip cord and the spring flush inside: two leaves and a bud, heaped
    rng = random.Random(55)
    for i in range(36):
        a = rng.random() * TAU
        rr = rng.random() * 0.085
        y = bc[1] + 0.045 + 0.025 * (1 - rr / 0.09) + rng.random() * 0.012
        part(m, lambda mm: ellip(mm, (0, 0, 0), (0.014, 0.0025, 0.007), mat_slot=2, n_seg=8, n_rings=4),
             rot_y(rng.random() * TAU) @ rot_x(rng.uniform(-0.6, 0.6)), (bc[0] + math.cos(a) * rr, y, bc[2] + math.sin(a) * rr))
    curve(m, [(0.0, bc[1] + 0.06, bc[2] - 0.11), (0.03, bc[1] + 0.0, bc[2] - 0.16), (0.05, bc[1] - 0.08, bc[2] - 0.15)], 0.003, 3, n=6)
    slots = [M("#b89a5a", "wood.bamboo001c", 0.72, 0.0, "quilted_kazaghand"), M("#8a6a34", "bark.bamboo.jade", 0.56),
             M("#4f8a32", "card.crop.tea", 0.52, 0.0, "salamander_scute"), CORD("#2f7a3a")]
    return export("ord_viridian_plucking_basket", hang_wrap(m), slots, rec(
        "Viridian Spring-Flush Hip Basket (two leaves and a bud)", "L", "fist", hang=[0, 0, 1], hang_clear=[0.12, 0.08, 0.23]))


def build_viridian_pruning_knife() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    lathe_y(m, [(-0.065, 0.0005), (-0.065, 0.011), (-0.05, 0.014), (0.0, 0.0145), (0.04, 0.013), (0.055, 0.0125), (0.058, 0.0005)], n_seg=12,
            mat_slot=0, flute_amp=0.06, flute_freq=6)
    lathe_y(m, [(0.050, 0.0005), (0.050, 0.0135), (0.066, 0.0125), (0.068, 0.0005)], n_seg=14, mat_slot=1)
    # hooked bill blade: spine on -Z, the hook's inner (cutting) edge facing +Z at the tip
    sp = [(0.0, 0.066, -0.004), (0.0, 0.11, -0.008), (0.0, 0.16, -0.006), (0.0, 0.195, 0.010), (0.0, 0.208, 0.034), (0.0, 0.198, 0.052)]
    curve(m, sp, [0.0035, 0.0030, 0.0028, 0.0024, 0.0016, 0.0006], 2, n=8, rb=[0.016, 0.019, 0.019, 0.015, 0.009, 0.003])
    slots = [M("#5a3a22", "wood.carved", 0.58), BRASS(), STEEL()]
    return export("ord_viridian_pruning_knife", m, slots, rec("Viridian Hooked Tea-Bush Pruning Knife", blade=[0.066, 0.208]))


def build_viridian_brick_press_mould() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    L, W = 0.22, 0.14
    # base plate on the palm (+X up) carved with the Order's mark on its inner face; four walls
    box(m, (0.009, 0.0, 0.03), (0.009, W / 2, L / 2), 0, bevel=0.003)
    box(m, (0.0185, 0.0, 0.03), (0.0006, W / 2 - 0.018, L / 2 - 0.018), 1, bevel=0.0003)
    for sy in (-1, 1):
        box(m, (0.040, sy * (W / 2 - 0.009), 0.03), (0.022, 0.009, L / 2), 0, bevel=0.002)
    for sz in (-1, 1):
        box(m, (0.040, 0.0, 0.03 + sz * (L / 2 - 0.009)), (0.022, W / 2 - 0.018, 0.009), 0, bevel=0.002)
    # brass corner straps and wedges
    for sy in (-1, 1):
        for sz in (-1, 1):
            box(m, (0.040, sy * (W / 2 + 0.0008), 0.03 + sz * (L / 2 - 0.02)), (0.020, 0.0012, 0.016), 2, bevel=0.0006)
            box(m, (0.064, sy * (W / 2 - 0.009), 0.03 + sz * (L / 2 + 0.010)), (0.004, 0.006, 0.006), 0, bevel=0.0015)

    def mark(dc, dh, W_, H_):
        dc.rectangle([0, 0, W_, H_], fill=(122, 86, 52))
        xan_wheel(dc, dh, W_ * 0.5, H_ * 0.45, H_ * 0.30, (60, 38, 22), width=5, hi=3, hv=60)
        for s in (-1, 1):       # two leaves and a bud
            dc.ellipse([W_ * 0.5 + s * W_ * 0.10 - 22, H_ * 0.80 - 10, W_ * 0.5 + s * W_ * 0.10 + 22, H_ * 0.80 + 10], outline=(60, 38, 22), width=4)
            dh.ellipse([W_ * 0.5 + s * W_ * 0.10 - 22, H_ * 0.80 - 10, W_ * 0.5 + s * W_ * 0.10 + 22, H_ * 0.80 + 10], outline=40, width=4)
        text_block(dc, dh, W_ * 0.08, H_ * 0.06, W_ * 0.30, H_ * 0.40, 16, (60, 38, 22), seed=131, hv=50, vertical=True)
    slots = [M("#8a6440", "wood.softwood", 0.70), M("#ffffff", "wood.carved", 0.66, 0.0, "", art(mark, (300, 200), flip_v=False, h_gain=0.9)),
             BRASS()]
    return export("ord_viridian_brick_press_mould", m, slots, rec(
        "Viridian Tea-Brick Press Mould (the Order's mark cut in the base)", "L", "flat", upright=[1, 0, 0]))


def build_viridian_council_kettle() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    kc = (0.0, -0.02, 0.115)
    lathe_y(m, [(-0.055, 0.0005), (-0.055, 0.060), (-0.040, 0.082), (0.0, 0.092), (0.030, 0.084), (0.050, 0.060), (0.058, 0.040),
                (0.062, 0.040)], n_seg=28, mat_slot=0, offset=kc)
    lathe_y(m, [(0.062, 0.042), (0.066, 0.044), (0.074, 0.034), (0.080, 0.012), (0.088, 0.010), (0.094, 0.0005)], n_seg=24, mat_slot=1, offset=kc)
    curve(m, [(kc[0], kc[1] - 0.01, kc[2] + 0.085), (kc[0], kc[1] + 0.02, kc[2] + 0.13), (kc[0], kc[1] + 0.06, kc[2] + 0.15)], [0.016, 0.010, 0.007], 0, n=12)
    # side ring handle of bound cane, the fist's haft
    curve(m, [(0.0, kc[1] + 0.05, kc[2] - 0.075), (0.0, 0.07, 0.0), (0.0, 0.0, -0.004), (0.0, -0.06, 0.0), (0.0, kc[1] - 0.04, kc[2] - 0.085)],
          0.0085, 2, n=10)
    # the brazier ring under it: a brass ring on three legs, a charcoal dish
    rc = (kc[0], kc[1] - 0.075, kc[2])
    ring(m, rc, 0.074, 0.006, mat_slot=3, n_u=32, n_v=8)
    for k in range(3):
        a = k * TAU / 3.0 + 0.5
        seg(m, (rc[0] + math.cos(a) * 0.074, rc[1], rc[2] + math.sin(a) * 0.074), (rc[0] + math.cos(a) * 0.084, rc[1] - 0.060, rc[2] + math.sin(a) * 0.084),
            0.0045, 3, 0.0035, n=8)
        seg(m, (rc[0] + math.cos(a) * 0.074, rc[1], rc[2] + math.sin(a) * 0.074), (rc[0] + math.cos(a) * 0.060, rc[1] + 0.022, rc[2] + math.sin(a) * 0.060),
            0.004, 3, n=6)
    lathe_y(m, [(-0.050, 0.0005), (-0.050, 0.040), (-0.030, 0.060), (-0.025, 0.058), (-0.040, 0.0005)], n_seg=24, mat_slot=3, offset=rc)
    for i in range(6):
        a = i * TAU / 6.0
        ellip(m, (rc[0] + math.cos(a) * 0.025, rc[1] - 0.032, rc[2] + math.sin(a) * 0.025), (0.012, 0.008, 0.010), mat_slot=4, n_seg=8, n_rings=5)
    slots = [M("#6c7466", "stone.soapstone", 0.42, 0.0, "", strength=1.0), M("#4e5650", "stone.soapstone", 0.38, 0.0, "", strength=1.0),
             M("#9a7a44", "bark.bamboo.jade", 0.56), BRASS(),
             M("#1c1a18", "ash.hearth", 0.92, 0.0, "salamander_scute", emissive="#ff6a1a", e_en=0.5)]
    return export("ord_viridian_council_kettle", m, slots, rec(
        "Viridian Soapstone Council Kettle on its Brazier Ring", "R", "fist", upright=[0, 1, 0]))


# ==============================================================================
# 8.6 Turquoise: the Iridescent Order
# ==============================================================================

def build_iridescent_light_bowl() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    c = (0.066, 0.0, 0.0)
    lathe_y(m, [(-0.018, 0.0005), (-0.018, 0.040), (-0.012, 0.070), (0.004, 0.105), (0.020, 0.122), (0.024, 0.124)], n_seg=40, mat_slot=0, offset=c)
    lathe_y(m, [(0.024, 0.124), (0.022, 0.116), (0.008, 0.100), (-0.008, 0.062), (-0.012, 0.0005)], n_seg=40, mat_slot=0, offset=c)
    disc_y(m, (c[0], 0.010, c[2]), 0.106, 0.002, 1, n=40)
    ring(m, (c[0], 0.024, c[2]), 0.124, 0.004, mat_slot=2, n_u=40, n_v=6)
    ring(m, (c[0], -0.018, c[2]), 0.040, 0.004, mat_slot=2, n_u=24, n_v=6)

    def water(dc, dh, W, H):
        # the spectrum the bowl throws, caught on its own water: concentric bands of the eight colours. The disc is a
        # lathe (v: bottom centre 0 -> rim 1/3 -> rim 2/3 -> top centre 1), so the bands are rows of the top third.
        dc.rectangle([0, 0, W, H], fill=(150, 190, 196))
        for k in range(8):
            y0 = H * (0.70 + k * 0.022)
            dc.rectangle([0, y0, W, y0 + H * 0.018], fill=WHEEL_RGB[k])
            dh.rectangle([0, y0, W, y0 + H * 0.018], fill=150)
    # moonglass is milky and holds light: unlit, the bowl's shaded underside read dark grey, so it glows faintly in its own colour
    slots = [M("#c6e6ec", "glass.moonglass", 0.08, 0.0, "", emissive="#c6e6ec", e_en=0.22),
             M("#9cc6cc", "glass.clear", 0.03, 0.0, "", art(water, (256, 256), flip_v=False), 0.6),
             M("#1f9e9a", "metal.copper.mantra", 0.30, 0.86, "")]
    return export("ord_iridescent_light_bowl", m, slots, rec(
        "Iridescent Moonglass Light Bowl (it throws the sun's spectrum)", "L", "flat", upright=[0, 1, 0]))


def build_iridescent_ford_pole() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    y0, y1 = -1.05, 1.55
    lathe_y(m, [(y0 + 0.08, 0.0005), (y0 + 0.08, 0.017), (0.0, 0.0195), (y1, 0.016), (y1 + 0.005, 0.0005)], n_seg=14, mat_slot=0)
    # iron shoe for the river bed, a turned top ring
    lathe_y(m, [(y0, 0.0005), (y0 + 0.03, 0.008), (y0 + 0.08, 0.0175), (y0 + 0.13, 0.0185), (y0 + 0.135, 0.0005)], n_seg=14, mat_slot=1)
    part(m, lambda mm: ring(mm, (0, 0, 0), 0.030, 0.0055, mat_slot=2, n_u=24, n_v=6), rot_x(math.pi / 2), (0.0, y1 + 0.03, 0.0))
    for yy in (0.40, 1.10):
        ring(m, (0.0, yy, 0.0), 0.019, 0.003, mat_slot=2, n_u=16, n_v=6)
    n_bands = int(round((y1 - y0) / 0.25)) * 2
    slots = [M("#ffffff", "wood.softwood", 0.62, 0.0, "", art(stripes(n_bands, (30, 150, 146), (232, 226, 206)), (64, 1024), flip_v=False)),
             IRON(), M("#1f9e9a", "metal.copper.mantra", 0.32, 0.86, "")]
    return export("ord_iridescent_ford_pole", m, slots, rec(
        "Iridescent Banded Sounding Pole for the Opal Ford", "R", "fist", "staff",
        support=[0.0, 0.45, 0.0, 0.0, 1.20, 0.0], two_hand=True))


def build_iridescent_offering_opal_dish() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    c = (0.055, 0.0, 0.0)
    lathe_y(m, [(-0.012, 0.0005), (-0.012, 0.030), (-0.006, 0.050), (0.008, 0.074), (0.012, 0.078)], n_seg=32, mat_slot=0, offset=c)
    lathe_y(m, [(0.012, 0.078), (0.010, 0.072), (-0.002, 0.050), (-0.006, 0.0005)], n_seg=32, mat_slot=0, offset=c)
    ring(m, (c[0], 0.012, c[2]), 0.078, 0.0035, mat_slot=1, n_u=32, n_v=6)
    rng = random.Random(77)
    for i in range(9):
        a = rng.random() * TAU
        rr = rng.random() * 0.045
        part(m, lambda mm: ellip(mm, (0, 0, 0), (rng.uniform(0.010, 0.018), rng.uniform(0.006, 0.010), rng.uniform(0.008, 0.014)),
                                  mat_slot=2 if i % 3 else 3, n_seg=7, n_rings=5),
             rot_y(rng.random() * TAU) @ rot_z(rng.uniform(-0.4, 0.4)), (c[0] + math.cos(a) * rr, 0.002 + rng.random() * 0.006, c[2] + math.sin(a) * rr))
    slots = [M("#c8b8a0", "ceramic.terracotta", 0.66), M("#1f9e9a", "ceramic.glaze", 0.18, 0.0, ""),
             M("#c2ccd0", "stone.ammolite.opalshell", 0.26, 0.0, ""), M("#5a5650", "stone.basalt.polished", 0.50, 0.0, "")]
    return export("ord_iridescent_offering_opal_dish", m, slots, rec(
        "Iridescent Offering Dish of Rough Potch (for the outlet's shrine)", "L", "flat", upright=[0, 1, 0]))


# ==============================================================================
# 8.7 Blue: the Order of the Azure Dream
# ==============================================================================

def build_azure_night_fishing_lamp() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    # a bent pole: down into the prow socket, up and over to +Z where the lamp hangs
    curve(m, [(0.0, -0.45, 0.0), (0.0, 0.0, 0.0), (0.0, 0.45, 0.01), (0.0, 0.62, 0.08), (0.0, 0.66, 0.20), (0.0, 0.63, 0.32)],
          [0.016, 0.017, 0.015, 0.013, 0.011, 0.009], 0, n=12)
    ring(m, (0.0, -0.20, 0.0), 0.018, 0.003, mat_slot=1, n_u=16, n_v=6)
    lc = (0.0, 0.48, 0.33)
    seg(m, (0.0, 0.625, 0.325), (0.0, lc[1] + 0.065, lc[2]), 0.0022, 1, n=6)
    # the lamp: iron cage, cobalt glass chimney, an oil font, the flame
    lathe_y(m, [(0.055, 0.0005), (0.055, 0.010), (0.045, 0.040), (0.038, 0.048), (0.035, 0.0005)], n_seg=20, mat_slot=1, offset=lc)
    lathe_y(m, [(-0.040, 0.036), (-0.020, 0.044), (0.020, 0.044), (0.036, 0.036)], n_seg=24, mat_slot=2, offset=lc)
    lathe_y(m, [(-0.072, 0.0005), (-0.072, 0.040), (-0.055, 0.048), (-0.040, 0.040), (-0.040, 0.0005)], n_seg=20, mat_slot=1, offset=lc)
    for k in range(4):
        a = k * TAU / 4 + 0.4
        seg(m, (lc[0] + math.cos(a) * 0.046, lc[1] - 0.045, lc[2] + math.sin(a) * 0.046),
            (lc[0] + math.cos(a) * 0.046, lc[1] + 0.040, lc[2] + math.sin(a) * 0.046), 0.0025, 1, n=6)
    ellip(m, (lc[0], lc[1] - 0.008, lc[2]), (0.008, 0.020, 0.008), mat_slot=3, n_seg=10, n_rings=6)
    slots = [M("#8a7a5a", "wood.bamboo001c", 0.62), IRON(), M("#3a6ad0", "glass.moonglass", 0.08, 0.0, "", emissive="#2a70ff", e_en=0.5),
             M("#ffcf6a", "wax.candle", 0.30, 0.0, "", emissive="#ffb040", e_en=1.6)]
    return export("ord_azure_night_fishing_lamp", m, slots, rec(
        "Azure Fishermonk's Prow Lamp on a Bent Pole", "R", "fist", lit=True))


def build_azure_fish_spear() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    y0, y1 = -0.80, 1.38
    lathe_y(m, [(y0, 0.0005), (y0, 0.013), (0.0, 0.0155), (y1, 0.012), (y1 + 0.002, 0.0005)], n_seg=12, mat_slot=0)
    for yy in np.arange(y0 + 0.30, y1, 0.32):   # bamboo nodes
        ring(m, (0.0, float(yy), 0.0), 0.0150, 0.0026, mat_slot=0, n_u=14, n_v=6)
    # bound socket and three barbed tines fanned in the Z plane
    lathe_y(m, [(y1 - 0.06, 0.016), (y1 - 0.02, 0.018), (y1 + 0.02, 0.016), (y1 + 0.03, 0.0005)], n_seg=12, mat_slot=2)
    for k, dz in enumerate((-0.034, 0.0, 0.034)):
        sp = [(0.0, y1 + 0.02, dz * 0.3), (0.0, y1 + 0.10, dz * 0.8), (0.0, y1 + 0.24, dz)]
        curve(m, sp, [0.0038, 0.0032, 0.0008], 1, n=8, sub=4)
        tip = np.array([0.0, y1 + 0.235, dz])
        side = 1.0 if dz >= 0 else -1.0
        curve(m, [tuple(tip - [0, 0.0, 0]), tuple(tip + [0, -0.03, side * 0.010 if dz else 0.012])], [0.0022, 0.0006], 1, n=6, sub=2)
    for yy in (y1 - 0.05, y1 - 0.03, y1 - 0.01):
        ring(m, (0.0, yy, 0.0), 0.0175, 0.0024, mat_slot=3, n_u=16, n_v=6)
    slots = [M("#a48a5a", "wood.bamboo001c", 0.58), STEEL(), IRON(), CORD("#1f4fa8")]
    return export("ord_azure_fish_spear", m, slots, rec(
        "Azure Fishermonk's Three-Tined Fish Spear", "R", "fist", "spear",
        support=[0.0, 0.40, 0.0, 0.0, 1.00, 0.0], blade=[y1 + 0.02, y1 + 0.24], two_hand=True))


def build_azure_lotus_mortar() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    c = (0.058, 0.0, 0.0)
    lathe_y(m, [(-0.030, 0.0005), (-0.030, 0.048), (-0.020, 0.064), (0.020, 0.070), (0.040, 0.066), (0.044, 0.060)], n_seg=32, mat_slot=0, offset=c,
            flute_amp=0.02, flute_freq=8)
    lathe_y(m, [(0.044, 0.060), (0.040, 0.052), (0.010, 0.046), (-0.010, 0.030), (-0.016, 0.0005)], n_seg=32, mat_slot=0, offset=c)
    # crushed blue lotus inside: petals
    rng = random.Random(9)
    for i in range(11):
        a = rng.random() * TAU
        rr = rng.random() * 0.030
        part(m, lambda mm: ellip(mm, (0, 0, 0), (0.016, 0.003, 0.008), mat_slot=2, n_seg=8, n_rings=4),
             rot_y(rng.random() * TAU) @ rot_x(rng.uniform(-0.5, 0.5)), (c[0] + math.cos(a) * rr, 0.012 + rng.random() * 0.016, c[2] + math.sin(a) * rr))
    # the pestle leaning in the bowl
    part(m, lambda mm: lathe_y(mm, [(-0.02, 0.0005), (-0.018, 0.012), (0.0, 0.015), (0.06, 0.009), (0.12, 0.010), (0.128, 0.0005)], n_seg=16, mat_slot=1),
         rot_z(0.45), (c[0] + 0.010, 0.0, c[2]))
    slots = [M("#6a6a6c", "stone.basalt.polished", 0.46), M("#8a8a86", "stone.basalt.polished", 0.36),
             M("#3a5ac8", "cloth.silk", 0.50, 0.0, "salamander_scute")]
    return export("ord_azure_lotus_mortar", m, slots, rec(
        "Azure Dream Stone Mortar and Pestle with Blue Lotus", "L", "flat", upright=[0, 1, 0]))


def build_azure_bathing_ewer() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    c = (0.085, 0.0, 0.0)
    # the basin on the palm
    lathe_y(m, [(-0.020, 0.0005), (-0.020, 0.060), (-0.010, 0.110), (0.020, 0.140), (0.026, 0.150), (0.030, 0.150)], n_seg=40, mat_slot=0, offset=c)
    lathe_y(m, [(0.030, 0.150), (0.026, 0.140), (0.0, 0.110), (-0.012, 0.0005)], n_seg=40, mat_slot=0, offset=c)
    ring(m, (c[0], 0.030, c[2]), 0.150, 0.004, mat_slot=1, n_u=40, n_v=6)
    # the ewer standing in it (scaled ewer, short spout) with a handle
    ec = (c[0] - 0.02, -0.012 + 0.16 * 0.55, c[2])
    _ewer(m, ec, 0.55, 2, 1, spout_long=False)
    curve(m, [(ec[0], ec[1] + 0.09, ec[2] - 0.025), (ec[0], ec[1] + 0.10, ec[2] - 0.09), (ec[0], ec[1] + 0.02, ec[2] - 0.10),
              (ec[0], ec[1] - 0.05, ec[2] - 0.06)], 0.0055, 1, n=8)
    slots = [M("#2a52a8", "ceramic.celadon.crackle", 0.24, 0.0, ""), BRASS(), M("#e8ecf0", "ceramic.glaze", 0.18, 0.0, "")]
    return export("ord_azure_bathing_ewer", m, slots, rec(
        "Azure Dream Faster's Ewer and Basin (the bath before the Hall)", "L", "flat", upright=[0, 1, 0]))


def build_azure_dream_ledger() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    L, H, T = 0.26, 0.19, 0.042
    _book(m, L, H, T, 0, 1, 2)
    box(m, (T + 0.0004, 0.0, 0.04), (0.0006, H / 2 - 0.020, L / 2 - 0.024), 3, bevel=0.0003)
    seg(m, (T / 2, H / 2 + 0.002, 0.04), (T / 2, H / 2 - 0.05, 0.20), 0.0016, 4, n=6)

    def cov(dc, dh, W, H_):
        dc.rectangle([0, 0, W, H_], fill=(28, 60, 140))
        dc.rectangle([10, 10, W - 10, H_ - 10], outline=(200, 214, 236), width=5)
        # a crescent over closed eyes: sleep
        dc.arc([W * 0.36, H_ * 0.18, W * 0.64, H_ * 0.50], 200, 340, fill=(220, 230, 246), width=6)
        for s in (-1, 1):
            dc.arc([W * 0.5 + s * W * 0.10 - 26, H_ * 0.52, W * 0.5 + s * W * 0.10 + 26, H_ * 0.62], 10, 170, fill=(220, 230, 246), width=4)
        text_block(dc, dh, W * 0.16, H_ * 0.70, W * 0.86, H_ * 0.94, 18, (220, 230, 246), seed=313, hv=180)
    slots = [M("#1f3c86", "cloth.weave.twill", 0.70, 0.0, "pleated_hakama"), M("#e2d6b6", "paper.parchment", 0.84, 0.0, "pleated_hakama"),
             M("#c4c8cc", "metal.pewter", 0.32, 0.86, ""), M("#ffffff", "cloth.weave.twill", 0.62, 0.0, "", art(cov, (440, 300), flip_v=False)),
             SILK("#e8ecf2")]
    return export("ord_azure_dream_ledger", m, slots, rec(
        "Azure Dream Ledger (sleepers' dreams taken down at dawn)", "L", "flat", upright=[1, 0, 0]))


# ==============================================================================
# 8.8 Violet: the Order of the Violet Storm
# ==============================================================================

def build_violet_recurve_bow() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    # held in L: limbs on +-Y, the live string on -Z (props.json `string`), arrows from the fit's bowpack
    nock_y, nock_z = 0.575, -0.095
    for s in (1.0, -1.0):
        pts = [(0.0, s * 0.055, 0.006), (0.0, s * 0.20, 0.004), (0.0, s * 0.34, -0.022), (0.0, s * 0.46, -0.058), (0.0, s * 0.545, -0.088),
               (0.0, s * nock_y, nock_z), (0.0, s * 0.605, -0.080), (0.0, s * 0.630, -0.050)]
        curve(m, pts, [0.016, 0.014, 0.012, 0.010, 0.008, 0.0075, 0.007, 0.005], 0, n=10, rb=[0.012, 0.010, 0.009, 0.0078, 0.0068, 0.0066, 0.0062, 0.0046])
        # gilt bands at the siyah joint and a horn nock
        ring(m, (0.0, s * 0.545, -0.088), 0.0095, 0.0024, mat_slot=2, n_u=16, n_v=6, tilt_x=s * -0.5)
        ellip(m, (0.0, s * 0.632, -0.048), (0.006, 0.007, 0.006), mat_slot=3, n_seg=10, n_rings=6)
    # the riser and the violet-wrapped grip
    lathe_y(m, [(-0.075, 0.0005), (-0.075, 0.016), (-0.055, 0.019), (0.055, 0.019), (0.075, 0.016), (0.075, 0.0005)], n_seg=14, mat_slot=1,
            offset=(0.0, 0.0, 0.004))
    for yy in (-0.072, 0.072):
        ring(m, (0.0, yy, 0.004), 0.0175, 0.0025, mat_slot=2, n_u=16, n_v=6)
    # arrow shelf
    box(m, (0.0, 0.082, 0.012), (0.006, 0.004, 0.010), 3, bevel=0.0015)
    slots = [M("#2a1e22", "bone.horn", 0.22, 0.0, ""), M("#5b2a8c", "cloth.silk.golden_cable", 0.62, 0.0, "pleated_hakama"), GILT(),
             M("#e6dcc8", "bone.ivory", 0.34, 0.0, "")]
    return export("ord_violet_recurve_bow", m, slots, rec(
        "Violet Storm Lacquered Horn Recurve (violet-wrapped grip)", "L", "fist", "bow",
        string=[0.0, nock_y, nock_z, 0.0, -nock_y, nock_z], arrow="arrow", arrow_arm=1.65, both=True))


def _blade_grid(m: gnat.NativePropMesh, y0: float, y1: float, w_fn, curve_fn, t_spine: float, slot: int, n: int = 28,
                tip_frac: float = 0.10, clip_tip: bool = True) -> None:
    """A single-edged blade along +Y: the edge on +Z, the spine on -Z. Section: edge, two edge flats, spine."""
    rows = []
    uvs = []
    for i in range(n + 1):
        t = i / n
        y = y0 + (y1 - y0) * t
        w = w_fn(t)
        zc = curve_fn(t)
        ts = t_spine * (1.0 - 0.55 * t)
        if t > 1.0 - tip_frac:
            f = (1.0 - t) / tip_frac
            w *= max(f, 0.02) if not clip_tip else max(0.02, f ** 0.6)
            ts *= max(f, 0.2)
        z_sp = zc - w * 0.42
        z_ed = zc + w * 0.58
        z_sh = z_ed - w * 0.30                       # where the bevel starts
        sec = [(0.0, z_ed), (ts * 0.30, z_sh), (ts * 0.50, z_sp + w * 0.12), (ts * 0.5, z_sp), (0.0, z_sp - 0.0005),
               (-ts * 0.5, z_sp), (-ts * 0.50, z_sp + w * 0.12), (-ts * 0.30, z_sh), (0.0, z_ed)]
        rows.append([(x, y, z) for x, z in sec])
        uvs.append([(j / (len(sec) - 1), t) for j in range(len(sec))])
    g = np.asarray(rows, dtype=np.float32)
    uv = np.asarray(uvs, dtype=np.float32)
    uv2 = np.stack([uv[..., 0] * 2 - 1, uv[..., 1] * 2 - 1], axis=-1).astype(np.float32)
    m._append_grid(g, uv, slot, uv2s=uv2)


def build_violet_practice_sword() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    # grip (cord-wrapped), a disc guard, a heavy wooden blade with a lead-weighted core (the weight is in the wood's mass)
    lathe_y(m, [(-0.13, 0.0005), (-0.13, 0.020), (-0.12, 0.024), (-0.105, 0.016), (0.09, 0.016), (0.10, 0.0005)], n_seg=14, mat_slot=1)
    disc_y(m, (0.0, 0.103, 0.0), 0.042, 0.012, 0, n=24)
    _blade_grid(m, 0.11, 0.86, lambda t: 0.040, lambda t: -0.02 * t * t, 0.020, 0, n=20, tip_frac=0.08)
    slots = [M("#4a2e1e", "wood.carved", 0.58), M("#5b2a8c", "bark.cord.braided", 0.72, 0.0, "pleated_hakama")]
    return export("ord_violet_practice_sword", m, slots, rec(
        "Violet Storm Weighted Wooden Practice Sword", "R", "fist", "sword", blade=[0.11, 0.86], slot="hand"))


def build_violet_dao() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    # a broad single-edged dao: the convex edge on +Z (knuckles), the curve back toward the spine (-Z) near the tip
    lathe_y(m, [(-0.175, 0.0005), (-0.175, 0.016), (-0.165, 0.021), (-0.150, 0.0155), (0.0, 0.0150), (0.06, 0.0145), (0.07, 0.0005)], n_seg=14,
            mat_slot=2, flute_amp=0.04, flute_freq=10)
    lathe_y(m, [(-0.190, 0.0005), (-0.188, 0.012), (-0.176, 0.020), (-0.168, 0.0005)], n_seg=16, mat_slot=1)
    ring(m, (0.0, -0.18, -0.02), 0.012, 0.0025, mat_slot=1, n_u=16, n_v=6, tilt_x=math.pi / 2)
    part(m, lambda mm: lathe_y(mm, [(-0.006, 0.0005), (-0.006, 0.050), (0.006, 0.050), (0.006, 0.0005)], n_seg=24, mat_slot=1),
         None, (0.0, 0.075, 0.004))
    lathe_y(m, [(0.081, 0.0005), (0.081, 0.020), (0.098, 0.016), (0.100, 0.0005)], n_seg=14, mat_slot=1)
    _blade_grid(m, 0.10, 0.87, lambda t: 0.052 + 0.030 * t ** 1.5, lambda t: -0.030 * t * t, 0.0075, 0, n=32, tip_frac=0.14)
    # violet tassel off the pommel ring
    curve(m, [(0.0, -0.19, -0.02), (0.0, -0.22, -0.03), (0.0, -0.26, -0.035)], 0.0025, 3, n=6)
    lathe_y(m, [(-0.33, 0.009), (-0.30, 0.011), (-0.265, 0.006), (-0.258, 0.003)], n_seg=12, mat_slot=3, offset=(0.0, 0.0, -0.035),
            flute_amp=0.25, flute_freq=12)
    slots = [M("#c4c6c8", "metal.steel.brushed", 0.24, 0.92, "", strength=0.6), M("#8a6a3a", "metal.bronze.cast", 0.34, 0.90, ""),
             M("#3a1e46", "cloth.silk.golden_cable", 0.62, 0.0, "pleated_hakama"), SILK("#5b2a8c")]
    return export("ord_violet_dao", m, slots, rec(
        "Violet Storm Broad Dao (single-edged, for the watch and the chase)", "R", "fist", "sword", blade=[0.10, 0.87],
        sheath="ord_violet_dao_scabbard", slot="hand"))


def build_violet_dao_scabbard() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    # the mouth at [0, 0.04, 0]; the chape down -Y, curving toward +Z (the blade's curve mirrored as it hangs)
    n = 12
    pts, rads = [], []
    for i in range(n + 1):
        t = i / n
        y = 0.04 - 0.80 * t
        z = 0.030 * t * t
        w = 0.050 + 0.024 * t
        if t > 0.9:
            w *= 1.0 - (t - 0.9) * 4.0
        pts.append((0.0, y, z))
        rads.append((0.0085 * (1 - 0.3 * t), w * 0.55))
    tube(m, pts, rads, mat_slot=0, n_seg=12)
    # bronze throat, two suspension bands with rings, the chape
    for t, sl in ((0.0, 1), (0.16, 1), (0.42, 1)):
        y = 0.04 - 0.80 * t
        part(m, lambda mm, t=t: lathe_y(mm, [(-0.012, 0.0005), (-0.012, 1.0), (0.012, 1.0), (0.012, 0.0005)], n_seg=12, mat_slot=1,
                                        scale_xz=(0.0105, (0.050 + 0.024 * t) * 0.60)), None, (0.0, y, 0.030 * t * t))
    for t in (0.16, 0.42):
        y = 0.04 - 0.80 * t
        ring(m, (0.0, y, -0.040 - 0.008 * t), 0.010, 0.0022, mat_slot=1, n_u=14, n_v=6, tilt_x=math.pi / 2)
    tube(m, pts[-3:], [(r[0] * 1.15, r[1] * 1.08) for r in rads[-3:]], mat_slot=1, n_seg=12)
    slots = [M("#2a1030", "wood.lacquer", 0.16, 0.02, ""), M("#8a6a3a", "metal.bronze.cast", 0.34, 0.90, "")]
    return export("ord_violet_dao_scabbard", m, slots, rec(
        "Violet Storm Lacquered Dao Scabbard", "L", "fist", "sheath", for_weapon="ord_violet_dao"))


def build_violet_raid_horn() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    # a long horn: the mouthpiece behind the fist (-Z), the bell forward and up; held near the mouthpiece
    pts = [(0.0, -0.01, -0.13), (0.0, 0.0, -0.05), (0.0, 0.01, 0.05), (0.0, 0.05, 0.22), (0.0, 0.12, 0.40), (0.0, 0.22, 0.56), (0.0, 0.33, 0.66)]
    curve(m, pts, [0.009, 0.012, 0.015, 0.022, 0.032, 0.046, 0.060], 0, n=16)
    part(m, lambda mm: lathe_y(mm, [(0.0, 0.056), (0.025, 0.070), (0.045, 0.088), (0.055, 0.094), (0.050, 0.082), (0.010, 0.054)], n_seg=28, mat_slot=1),
         rot_x(math.radians(42)), (0.0, 0.31, 0.64))
    for p, r in ((pts[1], 0.013), (pts[3], 0.023), (pts[4], 0.033)):
        a = np.array(p)
        part(m, lambda mm, r=r: lathe_y(mm, [(-0.012, r), (0.012, r)], n_seg=20, mat_slot=1), rot_x(math.radians(20)), tuple(a))
    lathe_z(m, [(-0.16, 0.0005), (-0.16, 0.018), (-0.15, 0.019), (-0.135, 0.009), (-0.125, 0.0085)], n_seg=16, mat_slot=1, offset=(0.0, -0.012, 0.0))
    # violet cord sling between the bands
    curve(m, [(0.0, -0.005, -0.06), (0.0, -0.08, 0.06), (0.0, -0.09, 0.20), (0.0, 0.03, 0.24)], 0.0035, 2, n=6)
    slots = [M("#3a2a20", "bone.horn", 0.28, 0.0, ""), BRASS(), SILK("#5b2a8c")]
    return export("ord_violet_raid_horn", m, slots, rec("Violet Storm Long Raid Horn (calls the riders out)"))


def build_violet_vow_cord() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    c = np.array([0.018, -0.035, 0.020])
    pts = [tuple(c + [0.0, math.cos(a) * 0.036, math.sin(a) * 0.036]) for a in np.linspace(0, TAU, 33)]
    tube(m, pts, [(0.0026, 0.0026)] * len(pts), mat_slot=0, n_seg=8, cap_ends=False, flute_amp=0.14, flute_freq=3, twist_rad=18.0)
    for k in range(8):
        a = k * TAU / 8 + 0.2
        ellip(m, tuple(c + [0.0, math.cos(a) * 0.036, math.sin(a) * 0.036]), (0.0058, 0.0058, 0.0058), mat_slot=1 if k else 2, n_seg=10, n_rings=6)
    curve(m, [tuple(c + [0.0, -0.036, 0.0]), tuple(c + [0.002, -0.055, 0.004]), tuple(c + [0.002, -0.075, 0.006])], 0.002, 0, n=6)
    lathe_y(m, [(-0.04, 0.006), (-0.025, 0.0075), (-0.005, 0.004), (0.0, 0.002)], n_seg=12, mat_slot=0, offset=tuple(c + [0.002, -0.07, 0.006]),
            flute_amp=0.25, flute_freq=10)
    slots = [M("#5b2a8c", "bark.cord.braided", 0.70, 0.0, "pleated_hakama"), M("#3a1a58", "bark.cord.braided", 0.70, 0.0, "pleated_hakama"),
             GILT()]
    return export("ord_violet_vow_cord", m, slots, rec("Violet Storm Eight-Knot Vow Cord (against war-making)", "L", "pinch"))


# ==============================================================================
# 8.9 White: the Order of the White Lily
# ==============================================================================

def build_lily_poppy_scoring_knife() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    lathe_y(m, [(-0.055, 0.0005), (-0.055, 0.009), (-0.040, 0.012), (0.030, 0.011), (0.045, 0.009), (0.050, 0.0005)], n_seg=12, mat_slot=0)
    lathe_y(m, [(0.044, 0.0005), (0.044, 0.011), (0.058, 0.011), (0.060, 0.0005)], n_seg=12, mat_slot=1)
    # three short parallel blades bound side by side (along X), points up
    for dx in (-0.006, 0.0, 0.006):
        _blade_grid_x(m, dx)
    seg(m, (-0.010, 0.050, 0.0), (0.010, 0.050, 0.0), 0.0048, 1, n=8)
    slots = [M("#e6dcc8", "bone.ivory", 0.36), BRASS(), STEEL()]
    return export("ord_lily_poppy_scoring_knife", m, slots, rec(
        "White Lily Multi-Bladed Poppy Scoring Knife", "R", "pinch", blade=[0.060, 0.094]))


def _blade_grid_x(m, dx):
    part(m, lambda mm: _blade_grid(mm, 0.058, 0.094, lambda t: 0.012, lambda t: 0.0, 0.0016, 2, n=6, tip_frac=0.45), None, (dx, 0.0, -0.002))


def build_lily_latex_scraper_cup() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    c = (0.036, -0.01, 0.0)
    lathe_y(m, [(-0.032, 0.0005), (-0.032, 0.032), (0.030, 0.036), (0.034, 0.037)], n_seg=28, mat_slot=0, offset=c)
    lathe_y(m, [(0.034, 0.037), (0.032, 0.033), (-0.028, 0.029), (-0.028, 0.0005)], n_seg=28, mat_slot=0, offset=c)
    ring(m, (c[0], c[1] + 0.033, c[2]), 0.0365, 0.0022, mat_slot=0, n_u=28, n_v=6)
    # the dried tears inside and on the rim
    rng = random.Random(12)
    for i in range(10):
        a = rng.random() * TAU
        rr = rng.random() * 0.024
        ellip(m, (c[0] + math.cos(a) * rr, c[1] + 0.012 + rng.random() * 0.012, c[2] + math.sin(a) * rr), (0.008, 0.005, 0.007), mat_slot=3, n_seg=8, n_rings=5)
    for i in range(5):
        a = 0.6 + i * 0.5
        ellip(m, (c[0] + math.cos(a) * 0.036, c[1] + 0.030 - i * 0.004, c[2] + math.sin(a) * 0.036), (0.005, 0.009, 0.005), mat_slot=3, n_seg=8, n_rings=5)
    # the scraper: a crescent iron blade on a wooden handle, hooked over the rim
    seg(m, (c[0] - 0.034, c[1] + 0.034, c[2]), (c[0] - 0.034, c[1] + 0.12, c[2] - 0.02), 0.0055, 1, 0.0048, n=10)
    curve(m, [(c[0] - 0.034, c[1] + 0.034, c[2]), (c[0] - 0.025, c[1] + 0.000, c[2] + 0.005), (c[0] - 0.020, c[1] - 0.012, c[2] + 0.010)],
          [0.0012, 0.0010, 0.0006], 2, n=6, rb=[0.010, 0.012, 0.008])
    slots = [M("#a8aaa8", "metal.tin.patchwork", 0.36, 0.86, ""), M("#6a4a2a", "wood.carved", 0.60), STEEL(),
             M("#4a2a14", "wax.candle", 0.30, 0.0, "salamander_scute")]
    return export("ord_lily_latex_scraper_cup", m, slots, rec(
        "White Lily Latex Scraper and Tin Tear-Cup", "L", "wide", upright=[0, 1, 0]))


def build_lily_dosing_spoon_set() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    rc = np.array([0.006, -0.03, 0.0])
    part(m, lambda mm: ring(mm, (0, 0, 0), 0.026, 0.0025, mat_slot=1, n_u=28, n_v=6), rot_x(math.pi / 2), tuple(rc))
    # five graduated horn spoons hung by their pierced handle ends
    for k in range(5):
        a = -math.pi / 2 + (k - 2) * 0.30
        top = rc + [0.0, math.sin(a) * 0.026, math.cos(a) * 0.026]
        L = 0.075 + 0.012 * k
        dz = (k - 2) * 0.014
        end = top + [0.004 * k, -L, dz]
        seg(m, tuple(top), tuple(end), 0.0030, 0, 0.0024, n=8)
        rb = 0.008 + 0.0035 * k
        lathe_y(m, [(0.0, 0.0005), (-0.002, rb * 0.6), (0.002, rb), (0.004, rb * 0.95)], n_seg=16, mat_slot=0,
                offset=tuple(end + [0.0, -rb * 0.9, 0.0]), scale_xz=(0.55, 1.0))
    slots = [M("#d8ccb0", "bone.horn", 0.30), BRASS()]
    return export("ord_lily_dosing_spoon_set", m, slots, rec("White Lily Graduated Horn Dosing Spoons on a Ring", "L", "pinch"))


def build_lily_bandage_roll() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    c = (0.080, 0.0, 0.0)
    lathe_y(m, [(-0.050, 0.0005), (-0.050, 0.080), (0.040, 0.092), (0.046, 0.094)], n_seg=32, mat_slot=0, offset=c, scale_xz=(0.8, 1.2),
            flute_amp=0.02, flute_freq=20)
    lathe_y(m, [(0.046, 0.094), (0.042, 0.088), (-0.044, 0.076), (-0.044, 0.0005)], n_seg=32, mat_slot=0, offset=c, scale_xz=(0.8, 1.2))
    # linen rolls standing and lying inside
    for k, (dx, dz) in enumerate(((-0.025, -0.05), (0.022, -0.035), (-0.020, 0.010), (0.028, 0.025), (0.0, 0.065))):
        part(m, lambda mm: lathe_y(mm, [(-0.040, 0.0005), (-0.040, 0.024), (0.040, 0.024), (0.040, 0.0005)], n_seg=18, mat_slot=2),
             rot_x(math.pi / 2) if k % 2 else None, (c[0] + dx, 0.012 + (0.012 if k % 2 else 0.0), c[2] + dz))
    # the lid, ajar on its hinge, and the white lily painted on it
    lid = lambda mm: lathe_y(mm, [(0.0, 0.0005), (0.0, 0.098), (0.014, 0.090), (0.020, 0.040), (0.022, 0.0005)], n_seg=32, mat_slot=3,
                             scale_xz=(0.82, 1.22))
    part(m, lid, rot_z(0.9), (c[0] - 0.072, 0.074, c[2]))

    def lily(dc, dh, W, H):
        dc.rectangle([0, 0, W, H], fill=(196, 176, 136))
        for k in range(6):
            a = k * TAU / 6
            cx, cy = W / 2 + math.cos(a) * W * 0.09, H / 2 + math.sin(a) * H * 0.09
            dc.ellipse([cx - W * 0.08, cy - H * 0.05, cx + W * 0.08, cy + H * 0.05], fill=(244, 242, 232), outline=(150, 130, 96), width=2)
        dc.ellipse([W / 2 - 10, H / 2 - 10, W / 2 + 10, H / 2 + 10], fill=(220, 170, 60))
    slots = [M("#c0a070", "wood.bamboo001c", 0.72, 0.0, "quilted_kazaghand"), BRASS(), LINEN("#eee8da"),
             M("#ffffff", "wood.bamboo001c", 0.66, 0.0, "quilted_kazaghand", art(lily, (512, 128), flip_v=False))]
    return export("ord_lily_bandage_roll", m, slots, rec(
        "White Lily Lidded Basket of Linen Bandage Rolls", "L", "flat", upright=[0, 1, 0]))


def build_lily_herb_satchel() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    bc = (0.0, -0.17, 0.0)
    box(m, bc, (0.040, 0.085, 0.120), 0, bevel=0.022)
    # the flap over the top and front (+X) with the lily worked on it
    box(m, (bc[0] + 0.043, bc[1] + 0.035, bc[2]), (0.003, 0.055, 0.112), 1, bevel=0.004)
    box(m, (bc[0] + 0.022, bc[1] + 0.087, bc[2]), (0.024, 0.0035, 0.112), 0, bevel=0.002)
    # strap handle up through the fist
    curve(m, [(0.0, bc[1] + 0.085, -0.10), (0.0, -0.035, -0.06), (0.0, 0.0, -0.02), (0.0, 0.0, 0.02), (0.0, -0.035, 0.06),
              (0.0, bc[1] + 0.085, 0.10)], 0.008, 2, n=8, rb=0.0028)
    # simples poking out at the back: sprigs with leaves
    rng = random.Random(4)
    for k in range(6):
        z = bc[2] - 0.08 + k * 0.03
        base = (bc[0] - 0.02, bc[1] + 0.085, z)
        tip = (bc[0] - 0.03 - rng.random() * 0.02, bc[1] + 0.16 + rng.random() * 0.04, z + rng.uniform(-0.02, 0.02))
        seg(m, base, tip, 0.0016, 3, 0.0010, n=6)
        for j in range(3):
            t = 0.4 + 0.25 * j
            p = np.array(base) + (np.array(tip) - np.array(base)) * t
            part(m, lambda mm: ellip(mm, (0, 0, 0), (0.008, 0.0018, 0.004), mat_slot=3, n_seg=7, n_rings=4),
                 rot_y(rng.random() * TAU) @ rot_z(0.7), tuple(p))

    def flap(dc, dh, W, H):
        dc.rectangle([0, 0, W, H], fill=(214, 200, 170))
        dc.rectangle([8, 8, W - 8, H - 8], outline=(110, 84, 54), width=4)
        cx, cy = W / 2, H * 0.48
        for k in range(6):
            a = -math.pi / 2 + k * TAU / 6
            px, py = cx + math.cos(a) * H * 0.18, cy + math.sin(a) * H * 0.18
            dc.polygon([(cx, cy), (px + math.cos(a + 1.6) * H * 0.07, py + math.sin(a + 1.6) * H * 0.07), (px + math.cos(a) * H * 0.08, py + math.sin(a) * H * 0.08),
                        (px + math.cos(a - 1.6) * H * 0.07, py + math.sin(a - 1.6) * H * 0.07)], fill=(252, 250, 244), outline=(130, 120, 100))
            dh.polygon([(cx, cy), (px, py)] + [(px + 2, py + 2)], fill=200)
        dc.ellipse([cx - 8, cy - 8, cx + 8, cy + 8], fill=(210, 160, 50))
        dc.line([(cx, cy + H * 0.06), (cx, H - 14)], fill=(70, 110, 60), width=4)
    slots = [M("#a88a62", "leather.buckskin", 0.72), M("#ffffff", "leather.buckskin", 0.68, 0.0, "", art(flap, (440, 220), flip_v=True)),
             LEATHER("#8a7458"), M("#4a7a3a", "card.crop.tea", 0.60, 0.0, "salamander_scute")]
    return export("ord_lily_herb_satchel", hang_wrap(m), slots, rec(
        "White Lily Visiting Nurse's Satchel of Simples", "L", "fist", hang=[0, 0, 1], hang_clear=[0.09, 0.08, 0.26]))


def build_lily_share_ledger() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    L, H, T = 0.27, 0.20, 0.050
    _book(m, L, H, T, 0, 1, 2)
    box(m, (T + 0.0004, 0.0, 0.04), (0.0006, H / 2 - 0.020, L / 2 - 0.024), 3, bevel=0.0003)
    # a tally strip tucked in the pages
    box(m, (T / 2, H / 2 + 0.018, 0.10), (0.0008, 0.022, 0.008), 4, bevel=0.0003)

    def cov(dc, dh, W, H_):
        dc.rectangle([0, 0, W, H_], fill=(236, 232, 220))
        dc.rectangle([10, 10, W - 10, H_ - 10], outline=(150, 120, 60), width=5)
        xan_wheel(dc, dh, W * 0.5, H_ * 0.36, H_ * 0.20, (150, 120, 60), width=3, hi=7)
        # the two columns: the house's share and the seat's fee
        dc.line([(W * 0.5, H_ * 0.62), (W * 0.5, H_ * 0.92)], fill=(150, 120, 60), width=3)
        text_block(dc, dh, W * 0.12, H_ * 0.62, W * 0.46, H_ * 0.92, 14, (60, 48, 34), seed=707, vertical=True)
        text_block(dc, dh, W * 0.56, H_ * 0.62, W * 0.90, H_ * 0.92, 14, (60, 48, 34), seed=708, vertical=True)
    slots = [M("#ece6d6", "cloth.weave.twill", 0.72, 0.0, "pleated_hakama"), M("#e2d6b6", "paper.parchment", 0.84, 0.0, "pleated_hakama"),
             BRASS(), M("#ffffff", "cloth.weave.twill", 0.66, 0.0, "", art(cov, (460, 320), flip_v=False)), PAPER()]
    return export("ord_lily_share_ledger", m, slots, rec(
        "White Lily Ledger of the Latex House's Share and the Seat's Fee", "L", "flat", upright=[1, 0, 0]))


BUILDERS: Dict[str, Callable[[], Dict[str, Any]]] = {
    "ord_council_tally_rod": build_council_tally_rod,
    "ord_abbot_seal_case": build_abbot_seal_case,
    "ord_song_fragment_scroll": build_song_fragment_scroll,
    "ord_crimson_sighting_board": build_crimson_sighting_board,
    "ord_crimson_signal_mirror_pair": build_crimson_signal_mirror_pair,
    "ord_crimson_tally_cord": build_crimson_tally_cord,
    "ord_crimson_watch_cloak_roll": build_crimson_watch_cloak_roll,
    "ord_saffron_eighth_coffer": build_saffron_eighth_coffer,
    "ord_saffron_chronicle_codex": build_saffron_chronicle_codex,
    "ord_beacon_lamp_trimmer_kit": build_beacon_lamp_trimmer_kit,
    "ord_beacon_oil_ewer": build_beacon_oil_ewer,
    "ord_beacon_salvage_lens_shard": build_beacon_salvage_lens_shard,
    "ord_beacon_watch_hourglass": build_beacon_watch_hourglass,
    "ord_viridian_plucking_basket": build_viridian_plucking_basket,
    "ord_viridian_pruning_knife": build_viridian_pruning_knife,
    "ord_viridian_brick_press_mould": build_viridian_brick_press_mould,
    "ord_viridian_council_kettle": build_viridian_council_kettle,
    "ord_iridescent_light_bowl": build_iridescent_light_bowl,
    "ord_iridescent_ford_pole": build_iridescent_ford_pole,
    "ord_iridescent_offering_opal_dish": build_iridescent_offering_opal_dish,
    "ord_azure_night_fishing_lamp": build_azure_night_fishing_lamp,
    "ord_azure_fish_spear": build_azure_fish_spear,
    "ord_azure_lotus_mortar": build_azure_lotus_mortar,
    "ord_azure_bathing_ewer": build_azure_bathing_ewer,
    "ord_azure_dream_ledger": build_azure_dream_ledger,
    "ord_violet_recurve_bow": build_violet_recurve_bow,
    "ord_violet_practice_sword": build_violet_practice_sword,
    "ord_violet_dao": build_violet_dao,
    "ord_violet_dao_scabbard": build_violet_dao_scabbard,
    "ord_violet_raid_horn": build_violet_raid_horn,
    "ord_violet_vow_cord": build_violet_vow_cord,
    "ord_lily_poppy_scoring_knife": build_lily_poppy_scoring_knife,
    "ord_lily_latex_scraper_cup": build_lily_latex_scraper_cup,
    "ord_lily_dosing_spoon_set": build_lily_dosing_spoon_set,
    "ord_lily_bandage_roll": build_lily_bandage_roll,
    "ord_lily_herb_satchel": build_lily_herb_satchel,
    "ord_lily_share_ledger": build_lily_share_ledger,
}


# ==============================================================================
# Activity bindings (both activities.json twins). The sims' ctx.role is the waypoint's role or the person's TIER
# (godot/krator/sim_crowd.gd _pick_idle_clip), so `by_role` keyed by the monk tiers is the per-tier binding.
# Each row: (activity, tier, prop dict, clips or None, scope verb it stands for).
# ==============================================================================

TIER_OF = {c: t for c, _, _, t, _ in ORDERS}

BINDINGS: List[Tuple[str, str, Dict[str, Any], Optional[List[str]], str]] = []
for _c, _h, _s, _t, _l in ORDERS:
    BINDINGS.append(("PROCESS", _t, {"R": f"ord_spoke_banner_staff_{_c}", "both": True}, None, "PROCESS"))
    BINDINGS.append(("MONK_CHANT", _t, {"L": "ord_song_fragment_scroll"}, None, "CHANT"))
BINDINGS += [
    ("RULE", "xan_saffron_prismarch", {"R": "ord_council_tally_rod", "L": "ord_abbot_seal_case"}, None, "COUNCIL_SIT, SEAL_DOC (GOVERN aliases RULE)"),
    ("COUNT", "xan_saffron_prismarch", {"R": "ord_council_tally_rod", "L": "ord_saffron_chronicle_codex"}, None, "LEDGER"),
    ("COLLECT_TOLL", "xan_saffron_prismarch", {"L": "ord_saffron_eighth_coffer"}, None, "COLLECT"),
    ("STUDY", "xan_saffron_prismarch", {"L": "ord_saffron_chronicle_codex"}, None, "READ, WRITE"),
    ("KEEP", "monk_crimson", {"L": "ord_crimson_sighting_board"}, ["look", "idle_5", "ual_crouch_walk"], "OBSERVE (WATCH aliases KEEP)"),
    ("SCOUT", "monk_crimson", {"R": "ord_crimson_sighting_board", "L": "ord_crimson_tally_cord"}, None, "SCOUT_REPORT"),
    ("SIGNAL", "monk_crimson", {"R": "ord_crimson_signal_mirror_pair"}, None, "SIGNAL"),
    ("CAMP", "monk_crimson", {"L": "ord_crimson_watch_cloak_roll"}, None, "the scout fit's add-on (carried)"),
    ("REPAIR", "monk_beacon", {"L": "ord_beacon_lamp_trimmer_kit", "R": "ord_beacon_oil_ewer"}, None, "MAINTAIN, REFILL (MAINTAIN aliases REPAIR)"),
    ("WORSHIP", "monk_beacon", {"L": "ord_beacon_salvage_lens_shard"}, None, "VENERATE"),
    ("SEARCH", "monk_beacon", {"L": "ord_beacon_salvage_lens_shard"}, None, "INSPECT (INVESTIGATE aliases SEARCH)"),
    ("KEEP", "monk_beacon", {"R": "ord_beacon_watch_hourglass"}, ["idle_5", "look"], "TIMEKEEP"),
    ("HARVEST_TEA", "monk_viridian", {"L": "ord_viridian_plucking_basket"}, None, "HARVEST_TEA"),
    ("FARM", "monk_viridian", {"R": "ord_viridian_pruning_knife", "L": "ord_viridian_plucking_basket"}, None, "TEND_CROP"),
    ("CRAFT", "monk_viridian", {"L": "ord_viridian_brick_press_mould"}, ["craft_bench"], "PRESS"),
    ("BREW", "monk_viridian", {"R": "ord_viridian_council_kettle"}, ["pour_high_chai", "craft_bench"], "BREW"),
    ("TEA", "monk_viridian", {"R": "ord_viridian_council_kettle", "L": "celadon_tea_bowl"}, None, "SERVE"),
    ("CONTEMPLATE", "monk_iridescent", {"L": "ord_iridescent_light_bowl"}, None, "MEDITATE"),
    ("PRIEST", "monk_iridescent", {"L": "ord_iridescent_light_bowl"}, None, "RITE (RITUAL aliases PRIEST)"),
    ("PATROL", "monk_iridescent", {"R": "ord_iridescent_ford_pole", "both": True}, ["walk"], "GUIDE_CROSSING (ESCORT aliases PATROL)"),
    ("WORSHIP", "monk_iridescent", {"L": "ord_iridescent_offering_opal_dish"}, None, "OFFER"),
    ("FISH_NIGHT", "monk_azure", {"R": "ord_azure_night_fishing_lamp"}, None, "FISH_NIGHT"),
    ("FISH", "monk_azure", {"R": "ord_azure_fish_spear", "both": True}, ["spear_thrust", "idle_5"], "FISH"),
    ("BREW", "monk_azure", {"L": "ord_azure_lotus_mortar"}, ["craft_bench", "cook_stir"], "PREPARE"),
    ("PRIEST", "monk_azure", {"L": "ord_azure_bathing_ewer"}, None, "BATHE, RITE"),
    ("STUDY", "monk_azure", {"R": "soundgrid_stylus", "L": "ord_azure_dream_ledger"}, ["write", "read"], "WRITE"),
    ("ARCHERY", "monk_violet_storm", {"L": "ord_violet_recurve_bow", "R": "arrow"}, None, "ARCHERY"),
    ("PATROL", "monk_violet_storm", {"L": "ord_violet_recurve_bow"}, ["bow_walk", "walk"], "PATROL"),
    ("TRAIN", "monk_violet_storm", {"R": "ord_violet_practice_sword"}, None, "TRAIN"),
    ("GUARD", "monk_violet_storm", {"R": "ord_violet_dao"}, ["ual_sword_idle", "ual_arms_folded"], "GUARD"),
    ("ALARM", "monk_violet_storm", {"R": "ord_violet_raid_horn"}, None, "ALARM"),
    ("IDLE", "monk_violet_storm", {"L": "ord_violet_vow_cord"}, None, "idle fidget"),
    ("HARVEST_LATEX", "monk_white_lily", {"R": "ord_lily_poppy_scoring_knife", "L": "ord_lily_latex_scraper_cup"}, None, "HARVEST_LATEX"),
    ("HEAL", "monk_white_lily", {"R": "ord_lily_dosing_spoon_set", "L": "ord_lily_bandage_roll"}, None, "TREAT"),
    ("VISIT_SICK", "monk_white_lily", {"L": "ord_lily_herb_satchel"}, None, "VISIT_SICK"),
    ("COUNT", "monk_white_lily", {"L": "ord_lily_share_ledger"}, None, "LEDGER"),
]

# Activity ids the scope names that had no entry: added with stand-in clips (marked gap) and the base prop null.
NEW_ACTIVITIES: Dict[str, Dict[str, Any]] = {
    "PROCESS": {"clips": ["walk", "monk_kora_walk_wheel"], "about": "walking in a procession, a banner or a relic carried (the Prismatic Orders' spoke banners at the kora's monk escort)",
                "gap": "a slow processional step with a staff held upright in both hands"},
    "SIGNAL": {"clips": ["zeijani_skylight_mirror_signal", "cflit_semaphore_wave"], "about": "signalling to a far post: heliograph mirrors, flags",
               "gap": "tilting a hand mirror to flash a relay"},
    "FISH_NIGHT": {"clips": ["ual_lantern", "fish_rod", "idle_5"], "about": "fishing by night from a dugout under a prow lamp (the Azure Dream's fishermonks)",
                   "gap": "holding the lamp pole out over the water; spearing in its light"},
    "HARVEST_TEA": {"clips": ["ual_harvest", "pick_fruit", "collect"], "about": "plucking the spring flush (two leaves and a bud) into a hip basket",
                    "gap": "a two-handed pluck at bush height"},
    "ARCHERY": {"clips": ["bow_draw", "bow_shot", "bow_scan"], "about": "shooting at the butts or on watch with a bow"},
    "ALARM": {"clips": ["wave_big", "look"], "about": "sounding the alarm: a horn blown to call riders out, a shout to the post",
              "gap": "blowing a long horn"},
    "HARVEST_LATEX": {"clips": ["tap_frankincense_bark", "collect"], "about": "scoring poppy heads and scraping the dried latex tears into a cup (the White Lily's latex house)"},
    "VISIT_SICK": {"clips": ["ual_talk", "kneel", "ual_repair"], "about": "a nurse visiting the sick at home: herbs, a word, a dose",
                   "gap": "kneeling at a sickbed"},
}


# ==============================================================================
# Registration (upsert by id, the file read fresh and written at once)
# ==============================================================================

def _dump_like(path: Path, data: Any, raw: str) -> str:
    for ea in (True, False):
        s = json.dumps(data, indent=1, ensure_ascii=ea) + "\n"
        if json.dumps(json.loads(raw), indent=1, ensure_ascii=ea) + "\n" == raw:
            return s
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
    NATIVE_PROPS.write_text(_dump_like(NATIVE_PROPS, data, raw), encoding="utf-8", newline="\n")
    print(f"[register] godot_native_props.json: {added} added, {updated} updated")


def bind_activities() -> None:
    for path in ACT_TWINS:
        raw = path.read_text(encoding="utf-8")
        data = json.loads(raw)
        A = data["activities"]
        for aid, entry in NEW_ACTIVITIES.items():
            if aid not in A:
                A[aid] = json.loads(json.dumps(entry))
        for aid, tier, prop, clips, _verb in BINDINGS:
            e = A.get(aid)
            assert e is not None, f"activity {aid} missing"
            assert "alias" not in e, f"{aid} is an alias: bind its target"
            br = e.setdefault("by_role", {})
            o: Dict[str, Any] = {"prop": dict(prop)}
            if clips:
                o["clips"] = list(clips)
            br[tier] = o
        path.write_text(_dump_like(path, data, raw), encoding="utf-8", newline="\n")
        print(f"[bind] {path.relative_to(REPO)}: {len(BINDINGS)} by_role bindings, {len(NEW_ACTIVITIES)} new ids ensured")


# ==============================================================================

def build_all(only: Optional[List[str]] = None) -> List[Dict[str, Any]]:
    out: List[Dict[str, Any]] = []
    for c, h, s, t, l in ORDERS:
        pid = f"ord_spoke_banner_staff_{c}"
        if only and pid not in only:
            continue
        out.append(build_banner(c, h, s, t, l))
        print(f"  built {pid}")
    for pid, fn in BUILDERS.items():
        if only and pid not in only:
            continue
        out.append(fn())
        print(f"  built {pid}")
    return out


def main() -> None:
    args = sys.argv[1:]
    only = [a for a in args if a.startswith("ord_")]
    t0 = time.perf_counter()
    if "--register-only" in args:
        man = json.loads(MANIFEST_OUT.read_text(encoding="utf-8"))
        register_props(man["props"])
        bind_activities()
        return
    assert set(BUILDERS) | set(BANNER_IDS) == set(ALL_IDS)
    props = build_all(only or None)
    for r in props:
        gp = OUT_PROPS_DIR / f"{r['id']}.glb"
        assert gp.is_file() and gp.stat().st_size > 1024, gp
        pdn.assert_glb_100pct_pbr(gp)
    if not only:
        man = {"module": "prismatic_orders_props", "culture": "xanadu", "prop_count": len(props),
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
