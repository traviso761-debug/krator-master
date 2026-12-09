#!/usr/bin/env python3
"""Godot-native 1K PBR hand props for the Sultanate's gold, from the lode to the gilt roof (`xau_`, 36 props).

The scope is `settlements/xanadu/GOLD-PROPS-SCOPE.md`, sections 2.1, 3.2, 4.2, 5.2, 6.2 and 7.2, under the owner's
answers of 2026-12-07 at its top: **no mercury** (no squeeze cloth, quicksilver flask, retort sponge or fire-gilding
brush; gilding is leaf laid on size), and the gold leaf and thread are props only.

    python3 godot/tools/godot_native_garments/xanadu_gold_props_native.py              # build the GLBs and the manifest
    python3 godot/tools/godot_native_garments/xanadu_gold_props_native.py --register   # ... and upsert the rows
    python3 godot/tools/godot_native_garments/xanadu_gold_props_native.py --register-only   # rows from the manifest
    python3 godot/tools/godot_native_garments/xanadu_gold_props_native.py --only xau_bullion_bar,xau_single_jack

Writes `godot/data/characters/pieces/props/<id>.glb` (gitignored, like every piece: rerun this to make them) and
`out/xanadu_gold_props_manifest.json`, which `merge_native_overlay.py` reads when it rebuilds `godot_native_props.json`.
`--register` upserts the rows by id into `godot/data/characters/godot_native_props.json`, the file read fresh and written
at once in its own format (other builders edit it too). The activities that hold these props (DRILL_ROCK, TRAM_ORE,
PAN_GOLD, ROCK_CRADLE, FEED_STAMPS, ASSAY_CUPEL, POUR_INGOT, BEAT_LEAF, DRAW_WIRE, GILD, SEARCH_WORKER) are written by
`godot/tools/gold_activities.py`.

The kernel (mesh, library PBR bands, the 1K exporter) is `pilgrimage_diplomacy_props_native.py`'s; the geometry helpers and
materials are `xanadu_guild_props_native.py`'s and the hang helpers `xanadu_war_props_native.py`'s, all imported, not
copied. Marks are the Sultanate's script (`draw_xanadui_aksara`, `lore/tongues-of-krator.html`) and its eight-spoked wheel.

Grip frames (`.claude/skills/character-modeling/references/arms-props-and-godot-native.md`): the origin is the grip; in the
right hand +Y runs past the thumb, +Z along the curled knuckles (a hammer's face), +X out of the palm; held forward with
the thumb leading, +Z is down, so a ladle, a shovel or a crucible opens toward -Z and a rake's tines point +Z. In the left
hand +Y runs past the little finger, so a left-hand steel or moil has its struck end at -Y and its point at +Y. A prop that
`hang`s is modelled upright with its bail along Z at the origin and turned (`hang_wrap`): its body hangs down +Z. A prop
laid on the open palm (`grip: flat`) rises along +X with `upright: [1, 0, 0]`.

Real sizes: the 1 kg bar is 11.5 x 4.5 x 1.0 cm of gold (19.3 g/cm3); the single jack's head 1.8 kg, the double jack's
3.5 kg, the goldbeater's hammer 7.5 kg; drill steels 0.45, 0.65 and 0.90 m; the iron pan 38 cm; a qud blank 18 mm and
4 g. Kold-Lod is above the tree line: the mine's tools are iron-shod and mended, felt-padded, rawhide-bound.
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
from PIL import ImageDraw

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
for _p in (str(HERE), str(GODOT_DIR / "tools")):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import pilgrimage_diplomacy_props_native as pdp  # noqa: E402
import xanadu_guild_props_native as xg  # noqa: E402
import xanadu_war_props_native as xw  # noqa: E402
from _trailside_pbr import assert_glb_100pct_pbr  # noqa: E402
from build_xanadu_oidong_trailside_kit import draw_eight_spoked_wheel  # noqa: E402

gnat = pdp.gnat
TAU = 2.0 * math.pi
MANIFEST_OUT = HERE / "out" / "xanadu_gold_props_manifest.json"
NATIVE_PROPS = GODOT_DIR / "data" / "characters" / "godot_native_props.json"
SRC = "xanadu_gold_props_native"
CULTURE = "Xanadu · the gold (Kold-Lod to the Mint)"
SUBSET = "Xanadu Gold: Mining, Assay, Mint and Gilding"

lathe, cyl, sphere, obox, box, rect_loft, tube, ring = xg.lathe, xg.cyl, xg.sphere, xg.obox, xg.box, xg.rect_loft, xg.tube, xg.ring
wheel_badge, painter, script_row = xg.wheel_badge, xg._painter, xg._script_row
hang_wrap, hang_clear = xw.hang_wrap, xw.hang_clear

XAU_IDS: List[str] = [
    # 2.1 the mine (Kold-Lod's adit camp)
    "xau_drill_steel_set", "xau_single_jack", "xau_double_jack", "xau_moil_and_gad", "xau_plug_and_feathers",
    "xau_fire_setting_rake", "xau_tallow_lamp_clay", "xau_kibble_bucket", "xau_ore_hand_sledge", "xau_tally_stick_bundle",
    "xau_searchers_wand",
    # 3.2 the mill (the mercury props are dropped: owner's answer 2)
    "xau_vanning_shovel", "xau_pulp_ladle",
    # 4.2 placer washing (the Golden Tears)
    "xau_gold_pan_iron", "xau_horn_spoon", "xau_grizzly_sieve", "xau_prospect_sample_bag",
    # 5.2 the assay court (Strongwall)
    "xau_cupel_tongs", "xau_cupel", "xau_assay_button", "xau_scorifier_dish", "xau_crucible_clay", "xau_ingot_mould_hand",
    "xau_bullion_bar", "xau_seal_matrix_strongwall",
    # 6.2 the Mint (Gihon)
    "xau_coin_strip", "xau_blank_tray", "xau_coin_die_pair", "xau_pyx_box",
    # 7.2 goldwork and gilding (no fire-gilding brush: owner's answer 2)
    "xau_goldbeaters_hammer", "xau_skin_packet", "xau_gilders_tip", "xau_gilders_cushion", "xau_gilders_knife",
    "xau_draw_plate", "xau_gold_thread_spool",
]
for _i in XAU_IDS:
    if _i not in pdp.EXPECTED_34_PROPS:
        pdp.EXPECTED_34_PROPS.append(_i)


# ==============================================================================
# 1. MATERIALS: the guild set's, and the mine's own (every slot a library set)
# ==============================================================================

M = xg.M
GOLD, GOLD_LEAF, BRASS, BRONZE, STEEL = xg.GOLD, xg.GOLD_LEAF, xg.BRASS, xg.BRONZE, xg.STEEL
IRON, IRON_PIT, RUST, PARCHMENT, ROPE = xg.IRON, xg.IRON_PIT, xg.RUST, xg.PARCHMENT, xg.ROPE
BOXWOOD, WALNUT, LACQUER_BLACK, LACQUER_RED = xg.BOXWOOD, xg.WALNUT, xg.LACQUER_BLACK, xg.LACQUER_RED
WAX_RED, SILK_MAROON, GOLD_THREAD, HORN, MOLTEN = xg.WAX_RED, xg.SILK_MAROON, xg.GOLD_THREAD, xg.HORN, xg.MOLTEN

ASH = M("#a88a62", "wood.timber", 0.0, 0.62)              # mule-borne ash hafts, dark with hands
ASH_WORN = M("#8a6c4a", "wood.softwood", 0.0, 0.66)
RAWHIDE = M("#c2a272", "leather.buckskin", 0.0, 0.60)
YAK_HIDE = M("#4a3222", "leather.buckskin", 0.0, 0.66)
FELT = M("#6c5c4a", "cloth.felt.boiled", 0.0, 0.92)
CLAY_LAMP = M("#9a6044", "ceramic.terracotta.sooty", 0.0, 0.84)
TALLOW = M("#e2d4a4", "wax.tallow", 0.0, 0.46)
FLAME = M("#ffc060", "wax.candle", 0.0, 0.50, emissive="#ff9a30", emissive_energy=3.0)
QUARTZ_ORE = M("#bdb3a2", "stone.alabaster", 0.0, 0.62)
COUNTRY_ROCK = M("#6a6460", "stone.tuff.hewn", 0.0, 0.86)
BLACK_SAND = M("#2c2a28", "stone.basalt.polished", 0.0, 0.80)
PULP = M("#7a746a", "stone.tuff.hewn", 0.0, 0.40)
BONE_ASH = M("#e6e2d6", "bone.ivory", 0.0, 0.88)
FIRECLAY = M("#c4ae92", "ceramic.terracotta", 0.0, 0.86)
SLAG = M("#1e2a24", "glass.bottle", 0.10, 0.12)
GUT_SKIN = M("#d6c49a", "hide.gut", 0.0, 0.42)
BADGER = M("#4a4038", "hair.crest", 0.0, 0.78, "pleated_hakama")
CALF = M("#7a4a2c", "leather.polished", 0.0, 0.40)
VELVET = M("#4a1418", "cloth.velvet", 0.0, 0.80)
DARK_WOOD = M("#4a3020", "wood.carved", 0.0, 0.50)


def _mk(base: Dict[str, Any], **kw: Any) -> Dict[str, Any]:
    d = dict(base)
    d.update(kw)
    return d


def _check_library(slots: Sequence[Dict[str, Any]]) -> None:
    xg._check_library(slots)


# ==============================================================================
# 2. PAINTERS: notches, rolled grain, the assay court's stamp, the wheel (no English)
# ==============================================================================

INK = (34, 24, 18)
GILT_INK = (232, 190, 84)


def _bar_stamp(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, w: int, h: int) -> None:
    """The assay court's stamp on a bar's top: a cartouche, the wheel at its centre, a line of the script either side
    (the court's name and the fineness), struck in (cut)."""
    mx, my = int(w * 0.06), int(h * 0.12)
    dh.rectangle([mx, my, w - mx, h - my], outline=40, width=max(2, h // 40))
    dc.rectangle([mx, my, w - mx, h - my], outline=(176, 128, 40), width=max(2, h // 40))
    r = h * 0.27
    draw_eight_spoked_wheel(dh, w * 0.5, h * 0.5, r, color=36, width=max(2, int(r / 7)))
    draw_eight_spoked_wheel(dc, w * 0.5, h * 0.5, r, color=(170, 120, 36), width=max(2, int(r / 7)))
    cell = h * 0.30
    script_row(dc, dh, mx + w * 0.03, w * 0.5 - r * 1.25, h * 0.5 - cell * 0.5, cell, 7, (168, 120, 40), hv=40)
    script_row(dc, dh, w * 0.5 + r * 1.25, w - mx - w * 0.02, h * 0.5 - cell * 0.5, cell, 19, (168, 120, 40), hv=40)


def _notches(seed: int, burn_wheel: bool = True) -> Callable[..., None]:
    """Tally notches across a split stick (cut, dark), with the crew's wheel burned at one end."""
    def draw(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, w: int, h: int) -> None:
        rng = random.Random(seed)
        x = w * 0.18
        while x < w * 0.95:
            big = rng.random() < 0.2
            dc.line([(x, 0), (x, h)], fill=(58, 40, 24), width=3 if big else 2)
            dh.line([(x, 0), (x, h)], fill=30, width=3 if big else 2)
            x += w * (0.035 if not big else 0.06) * rng.uniform(0.8, 1.3)
        if burn_wheel:
            r = h * 0.38
            draw_eight_spoked_wheel(dc, w * 0.08, h * 0.5, r, color=(44, 28, 16), width=2)
    return draw


def _wheel_mark(color: Tuple[int, int, int], scale: float = 0.36, hv: int = 40) -> Callable[..., None]:
    def draw(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, w: int, h: int) -> None:
        r = min(w, h) * scale
        draw_eight_spoked_wheel(dc, w / 2, h / 2, r, color=color, width=max(2, int(r / 8)))
        draw_eight_spoked_wheel(dh, w / 2, h / 2, r, color=hv, width=max(2, int(r / 8)))
    return draw


def _pan_tail(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, w: int, h: int) -> None:
    """The pan's last clean-up on a lathe band (u round, v outward): black sand, and the gold's tail in a crescent."""
    rng = random.Random(5)
    for _ in range(900):
        x, y = rng.uniform(0, w), rng.uniform(0, h)
        g = rng.randint(18, 70)
        dc.point((x, y), fill=(g, g - 4, g - 8))
    for _ in range(70):
        u = rng.uniform(0.30, 0.48) * w
        v = rng.uniform(0.25, 0.95) * h
        r = rng.uniform(1.0, 2.6)
        dc.ellipse([u - r, v - r, u + r, v + r], fill=(236, 186, 70))
        dh.ellipse([u - r, v - r, u + r, v + r], fill=170)


def _ore_specks(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, w: int, h: int) -> None:
    """Milky vein quartz with rusty iron stain and a few specks of free gold."""
    rng = random.Random(11)
    for _ in range(26):
        x, y = rng.uniform(0, w), rng.uniform(0, h)
        dc.line([(x, y), (x + rng.uniform(-30, 30), y + rng.uniform(-12, 12))], fill=(146, 98, 58), width=rng.randint(2, 5))
    for _ in range(300):
        x, y = rng.uniform(0, w), rng.uniform(0, h)
        g = rng.randint(150, 215)
        dc.point((x, y), fill=(g, g - 6, g - 14))
    for _ in range(26):
        x, y = rng.uniform(0, w), rng.uniform(0, h)
        r = rng.uniform(1.0, 2.2)
        dc.ellipse([x - r, y - r, x + r, y + r], fill=(232, 184, 70))


def _hide_seams(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, w: int, h: int) -> None:
    """A yak-hide bucket's two side seams, thonged, and the wheel branded once."""
    for xs in (0.25, 0.75):
        x = w * xs
        dc.line([(x, 0), (x, h)], fill=(30, 20, 14), width=3)
        for k in range(14):
            y = h * (k + 0.5) / 14
            dc.line([(x - 6, y - 3), (x + 6, y + 3)], fill=(176, 150, 110), width=3)
            dh.line([(x - 6, y - 3), (x + 6, y + 3)], fill=180, width=3)
    r = h * 0.18
    draw_eight_spoked_wheel(dc, w * 0.5, h * 0.55, r, color=(28, 18, 12), width=3)
    draw_eight_spoked_wheel(dh, w * 0.5, h * 0.55, r, color=60, width=3)


def _rolled_grain(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, w: int, h: int) -> None:
    """Fine lines along a rolled strip (the rolls' grain), slightly brighter."""
    rng = random.Random(3)
    for _ in range(60):
        y = rng.uniform(0, h)
        dc.line([(0, y), (w, y + rng.uniform(-2, 2))], fill=(240, 200, 100), width=1)
        dh.line([(0, y), (w, y)], fill=140, width=1)


def _skin_layers(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, w: int, h: int) -> None:
    """The packet's edge: goldbeater's skins in layers, a leaf of gold proud between each."""
    n = 26
    for k in range(n):
        y = h * (k + 0.5) / n
        dc.line([(0, y), (w, y)], fill=(234, 188, 76), width=2)
        dh.line([(0, y), (w, y)], fill=160, width=1)


def _draw_plate_holes(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, w: int, h: int) -> None:
    """Two rows of graded holes, largest at the foot, counted in rod numerals (strokes) between them."""
    n = 14
    for row, yy in enumerate((0.30, 0.70)):
        for k in range(n):
            x = w * (0.06 + 0.88 * k / (n - 1))
            r = h * (0.11 - 0.075 * k / (n - 1)) * (1.0 if row == 0 else 0.85)
            dc.ellipse([x - r, h * yy - r, x + r, h * yy + r], fill=(14, 12, 10))
            dh.ellipse([x - r, h * yy - r, x + r, h * yy + r], fill=10)
            if k % 3 == 0:
                for s in range(1 + k // 3):
                    xx = x - 4 + s * 3
                    dc.line([(xx, h * 0.46), (xx, h * 0.54)], fill=(60, 60, 64), width=1)


def _thread_wind(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, w: int, h: int) -> None:
    for k in range(90):
        y = h * (k + 0.5) / 90
        dc.line([(0, y), (w, y + 3)], fill=(246, 206, 98) if k % 2 else (196, 146, 52), width=1)
        dh.line([(0, y), (w, y + 3)], fill=170 if k % 2 else 90, width=1)


def _tag_marks(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, w: int, h: int) -> None:
    """A claim's tally tag: the wheel burned in, the claim's notches along one edge, a line of the script."""
    r = min(w, h) * 0.26
    draw_eight_spoked_wheel(dc, w * 0.5, h * 0.38, r, color=(40, 24, 14), width=3)
    for k in range(7):
        x = w * (0.15 + 0.1 * k)
        dc.line([(x, h * 0.86), (x, h)], fill=(40, 24, 14), width=3)
        dh.line([(x, h * 0.86), (x, h)], fill=30, width=3)
    script_row(dc, dh, w * 0.12, w * 0.9, h * 0.62, h * 0.18, 23, (40, 24, 14), hv=50)


def _hair_streaks(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, w: int, h: int) -> None:
    rng = random.Random(8)
    for _ in range(300):
        x = rng.uniform(0, w)
        g = rng.randint(30, 150)
        dc.line([(x, 0), (x + rng.uniform(-3, 3), h)], fill=(g, g - 8, g - 16), width=1)
        dh.line([(x, 0), (x, h)], fill=rng.randint(100, 180), width=1)


# ==============================================================================
# 3. RECORDS
# ==============================================================================

Built = Tuple[str, Any, List[Dict[str, Any]], Dict[str, Any]]


def meta(label: str, hand: str, grip: str, kind: str = "tool", **kw: Any) -> Dict[str, Any]:
    d = {"label": label, "hand": hand, "kind": kind, "grip": grip, "people": "xanadu", "culture_label": CULTURE,
         "subset": SUBSET}
    d.update(kw)
    return d


def octo(m: Any, y0: float, y1: float, r: float, slot: int, axis: str = "y", off: Sequence[float] = (0, 0, 0),
         r1: Optional[float] = None) -> None:
    """An octagonal bar (a drill steel, a hammer's head) between y0 and y1 on an axis, r across the flats / 2."""
    rc = r / math.cos(math.pi / 8)
    rc1 = rc if r1 is None else r1 / math.cos(math.pi / 8)
    prof = [(y0, 0.0003), (y0, rc * 0.92), (y0 + 0.002 * np.sign(y1 - y0), rc), (y1 - 0.002 * np.sign(y1 - y0), rc1),
            (y1, rc1 * 0.92), (y1, 0.0003)]
    lathe(m, prof, slot, axis, off, n=8, phase=math.pi / 8)


def grid_surface(m: Any, fn: Callable[[float, float], Sequence[float]], nu: int, nv: int, slot: int,
                 thick: float = 0.0, nrm_hint: Optional[Sequence[float]] = None) -> None:
    """A parametric sheet P(u, v), u and v in [0, 1]; with thick > 0 a second sheet offset along the hint and its rim."""
    g = np.zeros((nv + 1, nu + 1, 3), np.float32)
    uv = np.zeros((nv + 1, nu + 1, 2), np.float32)
    for i in range(nv + 1):
        for j in range(nu + 1):
            g[i, j] = fn(j / nu, i / nv)
            uv[i, j] = (j / nu, i / nv)
    m._append_grid(g, uv, slot, uv2s=uv * 2.0 - 1.0)
    if thick > 0.0 and nrm_hint is not None:
        off = np.asarray(nrm_hint, np.float32) * thick
        m._append_grid(g + off, uv, slot, flip=True, uv2s=uv * 2.0 - 1.0)
        for edge in (g[0, :], g[-1, :], g[:, 0], g[:, -1]):
            q = np.stack([edge, edge + off], axis=0)
            quv = np.zeros((2, len(edge), 2), np.float32)
            quv[0, :, 0] = np.linspace(0, 1, len(edge))
            quv[1, :, 0] = np.linspace(0, 1, len(edge))
            quv[1, :, 1] = 0.05
            m._append_grid(q.astype(np.float32), quv, slot, uv2s=quv * 2.0 - 1.0)


def lump(m: Any, c: Sequence[float], s: float, slot: int, seed: int) -> None:
    """A broken ore lump: a coarse, faceted ellipsoid knocked about (few sides, so it reads as broken rock)."""
    rng = random.Random(seed)
    sphere(m, c, (s * rng.uniform(0.7, 1.3), s * rng.uniform(0.5, 0.9), s * rng.uniform(0.7, 1.25)), slot,
           n=rng.choice((5, 6, 7)), rings=3, axis=rng.choice(("x", "y", "z")))


# ==============================================================================
# 4. THE MINE (section 2.1)
# ==============================================================================

def _mine() -> List[Built]:
    out: List[Built] = []

    # The drill steels: three octagonal steels of stepped length (0.45, 0.65, 0.90 m), the shortest with the widest bit,
    # their struck ends mushroomed by the jack; bundled at the grip with a rawhide thong. Left hand: struck ends at -Y.
    m = gnat.NativePropMesh()
    top = -0.085
    for k, (L, zc, bit) in enumerate(((0.45, -0.024, 0.019), (0.65, 0.0, 0.0165), (0.90, 0.024, 0.014))):
        y1 = top + L
        octo(m, top + 0.012, y1 - 0.045, 0.0105, 0, off=(0, 0, zc))
        lathe(m, [(top, 0.0003), (top, 0.010), (top + 0.003, 0.0142), (top + 0.008, 0.0128), (top + 0.014, 0.0115)], 2,
              "y", (0, 0, zc), n=10, flute=0.08, ff=5)
        rect_loft(m, [(y1 - 0.047, 0.0108, 0.0108), (y1 - 0.02, 0.0060, bit * 0.8), (y1 - 0.004, 0.0022, bit),
                      (y1, 0.0008, bit * 0.96)], 1, "y", (0, 0, zc))
    for y in (-0.018, 0.022):
        lathe(m, [(y - 0.011, 0.0003), (y - 0.011, 0.036), (y + 0.011, 0.036), (y + 0.011, 0.0003)], 3, "y", (0, 0, 0), n=24,
              sc=(0.42, 1.0), flute=0.04, ff=12)
    tube(m, [(0.014, 0.033, 0.0), (0.03, 0.045, 0.006), (0.034, 0.07, 0.004)], 0.0028, 3, n=6)
    out.append(("xau_drill_steel_set", m, [IRON, STEEL, IRON_PIT, RAWHIDE],
                meta("Kold-Lod Drill Steels: Three Octagonal Steels of Stepped Length, Rawhide-Bound", "L", "fist")))

    # The single jack: a 1.8 kg octagonal double-faced head on a short ash haft, the grip felt-wrapped against the
    # cold, a rawhide binding under the eye and an iron wedge in it.
    m = gnat.NativePropMesh()
    lathe(m, [(-0.078, 0.0003), (-0.078, 0.013), (-0.072, 0.0175), (-0.062, 0.0182), (0.05, 0.0150), (0.16, 0.0136),
              (0.205, 0.0136), (0.205, 0.0003)], 0, n=16, sc=(0.82, 1.0))
    lathe(m, [(-0.058, 0.0003), (-0.058, 0.0172), (-0.055, 0.0195), (0.055, 0.0178), (0.058, 0.016), (0.058, 0.0003)], 3,
          n=18, sc=(0.85, 1.0), flute=0.03, ff=18)
    lathe(m, [(0.14, 0.0150), (0.142, 0.0160), (0.168, 0.0156), (0.17, 0.0146)], 4, n=16, sc=(0.85, 1.0), flute=0.05, ff=10)
    octo(m, -0.075, 0.075, 0.0215, 1, "z", (0, 0.20, 0))
    box(m, (0, 0.2215, 0), (0.0045, 0.0012, 0.009), 2)
    out.append(("xau_single_jack", m, [ASH, IRON_PIT, IRON, FELT, RAWHIDE],
                meta("Miner's Single Jack (1.8 kg), Felt-Wrapped Ash Haft", "R", "fist")))

    # The double jack: a 3.5 kg head on an 0.8 m haft, swung two-handed by the striker.
    m = gnat.NativePropMesh()
    lathe(m, [(-0.045, 0.0003), (-0.045, 0.014), (-0.038, 0.0185), (-0.025, 0.0190), (0.40, 0.0168), (0.70, 0.0155),
              (0.778, 0.0155), (0.778, 0.0003)], 0, n=16, sc=(0.80, 1.0))
    lathe(m, [(-0.03, 0.0003), (-0.03, 0.0196), (0.09, 0.0192), (0.09, 0.0003)], 3, n=16, sc=(0.84, 1.0), flute=0.03, ff=18)
    lathe(m, [(0.70, 0.0162), (0.702, 0.0172), (0.735, 0.0168), (0.737, 0.0158)], 4, n=16, sc=(0.84, 1.0), flute=0.05, ff=10)
    octo(m, -0.10, 0.10, 0.026, 1, "z", (0, 0.76, 0))
    box(m, (0, 0.787, 0), (0.005, 0.0012, 0.010), 2)
    out.append(("xau_double_jack", m, [ASH, IRON_PIT, IRON, FELT, RAWHIDE],
                meta("Striker's Double Jack (3.5 kg) on an Ash Haft", "R", "fist", two_hand=True,
                     support=[0.0, 0.30, 0.0, 0.0, 0.58, 0.0])))

    # The moil and the gad: the pointed moil and the flat gad held together in the left fist, struck ends at -Y.
    m = gnat.NativePropMesh()
    octo(m, -0.072, 0.17, 0.0115, 0)
    rect_loft(m, [(0.168, 0.0124, 0.0124), (0.20, 0.0062, 0.0062), (0.232, 0.0008, 0.0008)], 1, "y")
    lathe(m, [(-0.086, 0.0003), (-0.086, 0.010), (-0.083, 0.0150), (-0.078, 0.0138), (-0.070, 0.0122)], 2, n=10, flute=0.1, ff=5)
    rect_loft(m, [(-0.064, 0.0072, 0.0115), (0.0, 0.0068, 0.0118), (0.075, 0.0022, 0.0132), (0.098, 0.0006, 0.0128)], 1, "y",
              (0, 0, 0.030))
    lathe(m, [(-0.074, 0.0003), (-0.074, 0.0118), (-0.068, 0.0125), (-0.064, 0.0110)], 2, n=8, sc=(0.65, 1.0),
          off=(0, 0, 0.030))
    lathe(m, [(-0.012, 0.0003), (-0.012, 0.030), (0.006, 0.030), (0.006, 0.0003)], 3, "y", (0, 0, 0.015), n=22,
          sc=(0.5, 1.1), flute=0.05, ff=11)
    out.append(("xau_moil_and_gad", m, [STEEL, IRON, IRON_PIT, RAWHIDE],
                meta("Miner's Moil and Gad (Point and Flat Wedge), Held Together", "L", "fist")))

    # Plug and feathers: three sets (an iron plug between two half-round feathers) on a hemp cord, carried hanging.
    m = gnat.NativePropMesh()
    ring(m, (0, -0.013, 0), 0.013, 0.0028, 2, "yz", n=20, nv=6)
    for k, (x, drop) in enumerate(((-0.032, 0.11), (0.0, 0.15), (0.032, 0.125))):
        yt = -0.026 - drop
        tube(m, [(0, -0.026, 0), (x * 0.5, -0.026 - drop * 0.5, 0.004 * (k - 1)), (x, yt + 0.004, 0)], 0.0019, 2, n=6)
        rect_loft(m, [(yt - 0.012, 0.0055, 0.0085), (yt - 0.10, 0.0018, 0.0068)], 0, "y", (x, 0, 0))
        box(m, (x, yt - 0.006, 0), (0.0068, 0.006, 0.009), 1)
        for s in (-1, 1):
            obox(m, (x + s * 0.0076, yt - 0.058, 0), (0.0022, 0, 0), (0, 0.045, 0), (0, 0, 0.0072), 1)
            obox(m, (x + s * 0.0098, yt - 0.0115, 0), (0.0030, 0, 0), (0, 0.0016, 0), (0, 0, 0.0072), 1)
    hang_wrap(m)
    out.append(("xau_plug_and_feathers", m, [IRON, IRON_PIT, ROPE],
                meta("Three Sets of Plug and Feathers on a Hemp Cord", "L", "fist", hang=[0, 0, 1], hang_clear=hang_clear(m))))

    # The fire-setting rake: an ash pole iron-shod for its last 0.6 m, a five-tined iron head for drawing the embers
    # off a heated face. Two-handed; the tines point +Z (down when the pole is held forward).
    m = gnat.NativePropMesh()
    lathe(m, [(-0.045, 0.0003), (-0.045, 0.015), (-0.035, 0.0175), (1.10, 0.0165), (1.10, 0.0003)], 0, n=14)
    lathe(m, [(1.04, 0.0003), (1.04, 0.0185), (1.14, 0.0175), (1.16, 0.010), (1.16, 0.0003)], 2, n=14)
    cyl(m, 1.15, 1.70, 0.0085, 0.0080, 1, n=10)
    obox(m, (0, 1.70, 0.008), (0.15, 0, 0), (0, 0.009, 0), (0, 0, 0.012), 1)
    for k in range(5):
        x = -0.13 + k * 0.065
        tube(m, [(x, 1.70, 0.016), (x, 1.703, 0.07), (x, 1.69, 0.115)], [(0.0060, 0.0045), (0.0052, 0.0040), (0.0025, 0.0022)], 1, n=8)
    tube(m, [(0.0, 1.64, 0.0), (-0.07, 1.695, 0.004)], 0.005, 1, n=8)
    tube(m, [(0.0, 1.64, 0.0), (0.07, 1.695, 0.004)], 0.005, 1, n=8)
    out.append(("xau_fire_setting_rake", m, [ASH_WORN, _mk(IRON_PIT, color="#3a3634"), IRON],
                meta("Fire-Setter's Long Iron-Shod Rake", "R", "fist", two_hand=True, support=[0.0, 0.32, 0.0, 0.0, 0.78, 0.0])))

    # The tallow lamp: a pinched clay saucer lamp on an iron spad hook (stuck in a timber set or hung), lit.
    m = gnat.NativePropMesh()
    tube(m, [(0, -0.014, 0.012), (0, -0.002, 0.009), (0, 0.0, 0.0), (0, -0.004, -0.010), (0, -0.016, -0.013), (0, -0.032, -0.010),
             (0, -0.068, -0.010)], 0.0024, 0, n=8)
    tube(m, [(0, -0.068, -0.010), (-0.020, -0.080, -0.010), (-0.044, -0.084, -0.006)], 0.0022, 0, n=8)
    lathe(m, [(-0.108, 0.0003), (-0.108, 0.020), (-0.104, 0.032), (-0.094, 0.043), (-0.084, 0.047), (-0.082, 0.044),
              (-0.090, 0.038), (-0.094, 0.0003)], 1, "y", (0, 0, 0), n=26, sc=(1.0, 0.9))
    lathe(m, [(-0.0905, 0.0003), (-0.0905, 0.040)], 2, "y", (0, 0, 0), n=26, sc=(1.0, 0.86))
    tube(m, [(0.030, -0.090, 0.0), (0.048, -0.087, 0.0), (0.060, -0.083, 0.0)], [(0.010, 0.006), (0.0075, 0.005), (0.0045, 0.0035)], 1, n=10)
    tube(m, [(0.050, -0.086, 0.0), (0.063, -0.079, 0.0)], 0.0012, 2, n=5)
    sphere(m, (0.064, -0.067, 0.0), (0.0045, 0.012, 0.0045), 3, n=10, rings=7)
    hang_wrap(m)
    out.append(("xau_tallow_lamp_clay", m, [IRON, CLAY_LAMP, TALLOW, FLAME],
                meta("Miner's Pinched Clay Tallow Lamp on an Iron Spad", "L", "fist", hang=[0, 0, 1],
                     hang_clear=hang_clear(m), lit=True)))

    # The kibble: a yak-hide ore bucket stiffened with iron hoops, on an iron bail with a wooden grip, half full of
    # broken vein quartz. Hangs from the fist.
    m = gnat.NativePropMesh()
    yb, yr = -0.30, -0.06
    lathe(m, [(yb, 0.0003), (yb, 0.104), (yb + 0.01, 0.110), (yr, 0.122), (yr + 0.004, 0.124)], 0, n=28)
    for y, r in ((yb + 0.012, 0.112), (yb + 0.12, 0.117), (yr - 0.008, 0.1225)):
        ring(m, (0, y, 0), r + 0.002, 0.0032, 1, "xz", n=36, nv=6)
    for s in (-1, 1):
        box(m, (0, -0.10, s * 0.125), (0.012, 0.022, 0.003), 1)
    bail = [(0.0, -0.10 + 0.10 * math.sin(t), 0.132 * math.cos(t)) for t in np.linspace(0.0, math.pi, 25)]
    tube(m, bail, 0.0042, 1, n=6)
    lathe(m, [(-0.042, 0.0003), (-0.042, 0.0095), (0.042, 0.0095), (0.042, 0.0003)], 2, "z", (0, 0.0, 0), n=12)
    for k in range(14):
        a = k * 2.39
        rr = 0.085 * math.sqrt((k + 0.5) / 14)
        lump(m, (rr * math.cos(a), yr - 0.03 + 0.012 * math.sin(k), rr * math.sin(a)), 0.020 + 0.012 * ((k * 5) % 3) / 2.0, 3, k)
    hang_wrap(m)
    out.append(("xau_kibble_bucket", m, [_mk(YAK_HIDE, painter=painter(_hide_seams, 3.0, 0.35)), IRON_PIT, ASH,
                                        _mk(QUARTZ_ORE, painter=painter(_ore_specks, 1.0, 0.2))],
                meta("Yak-Hide Kibble on an Iron Bail, Half Full of Vein Quartz", "R", "fist", hang=[0, 0, 1],
                     hang_clear=hang_clear(m))))

    # The ore sledge: a short two-runner sledge, iron-shod, a crib of planks on it heaped with ore, dragged by a rope
    # from a wooden toggle in the fist. Modelled hanging (the rope down, the sledge at its foot on the drift floor).
    m = gnat.NativePropMesh()
    lathe(m, [(-0.055, 0.0003), (-0.055, 0.012), (0.055, 0.012), (0.055, 0.0003)], 0, "z", (0, 0, 0), n=12)
    tube(m, [(0, -0.004, 0), (-0.02, -0.25, 0.0), (-0.05, -0.55, 0.0), (-0.085, -0.735, 0.0)], 0.0055, 3, n=7)
    for s in (-1, 1):
        tube(m, [(-0.085, -0.735, 0.0), (-0.11, -0.76, s * 0.14)], 0.0045, 3, n=6)
    gy = -0.80
    for s in (-1, 1):
        z = s * 0.145
        tube(m, [(-0.10, gy + 0.075, z), (-0.13, gy + 0.03, z), (-0.20, gy + 0.008, z), (-0.80, gy + 0.008, z)],
             [(0.016, 0.022)] * 4, 0, n=8)
        tube(m, [(-0.13, gy + 0.018, z), (-0.20, gy - 0.004, z), (-0.80, gy - 0.004, z)], [(0.004, 0.016)] * 3, 1, n=6)
    for k in range(6):
        x = -0.24 - k * 0.105
        box(m, (x, gy + 0.040, 0), (0.042, 0.007, 0.17), 0)
    for s in (-1, 1):
        box(m, (-0.50, gy + 0.075, s * 0.165), (0.29, 0.035, 0.008), 0)
    rng = random.Random(31)
    for k in range(34):
        x = rng.uniform(-0.76, -0.25)
        z = rng.uniform(-0.13, 0.13)
        heap = 1.0 - (abs(z) / 0.16) ** 2 * 0.6 - abs(x + 0.5) / 0.3 * 0.4
        lump(m, (x, gy + 0.06 + 0.07 * heap * rng.uniform(0.4, 1.0), z), rng.uniform(0.022, 0.040), 2 if k % 3 else 4, k + 30)
    hang_wrap(m)
    out.append(("xau_ore_hand_sledge", m, [ASH_WORN, IRON_PIT, _mk(QUARTZ_ORE, painter=painter(_ore_specks, 1.0, 0.2)), ROPE,
                                          COUNTRY_ROCK],
                meta("Drift Ore Sledge on a Drag Rope (before the rails)", "R", "fist", hang=[0, 0, 1],
                     hang_clear=hang_clear(m), drag=True)))

    # The tally sticks: split hazel sticks notched for each crew's buckets, the wheel burned at the head, two bound
    # bundles; each crew keeps the matching half.
    m = gnat.NativePropMesh()
    rng = random.Random(4)
    k = 0
    for row in (-1, 1):
        for col in range(5):
            z = -0.026 + col * 0.013
            y0 = -0.085 + rng.uniform(-0.01, 0.01)
            obox(m, (0.0045 * row, y0 + 0.115, z), (0.0040, 0, 0), (0, 0.115, 0), (0, 0, 0.0058), k % 3)
            k += 1
    for y in (-0.04, 0.10):
        lathe(m, [(y - 0.005, 0.0003), (y - 0.005, 0.040), (y + 0.005, 0.040), (y + 0.005, 0.0003)], 3, "y", (0, 0, 0),
              n=20, sc=(0.30, 0.86), flute=0.05, ff=10)
    out.append(("xau_tally_stick_bundle", m,
                [_mk(BOXWOOD, painter=painter(_notches(1), 10.0, 0.5)), _mk(ASH, painter=painter(_notches(2), 10.0, 0.5)),
                 _mk(BOXWOOD, color="#b08a56", painter=painter(_notches(3, False), 10.0, 0.5)), RAWHIDE],
                meta("Crews' Split Tally Sticks, Notched and Bound", "L", "fist")))

    # The searcher's wand: a short black-lacquered staff, a gilt eight-spoked wheel for its finial (facing +Z), a
    # maroon cord at the collar, an iron ferrule.
    m = gnat.NativePropMesh()
    lathe(m, [(-0.205, 0.0003), (-0.205, 0.008), (-0.19, 0.0105), (0.39, 0.0128), (0.39, 0.0003)], 0, n=16)
    cyl(m, -0.215, -0.185, 0.0095, 0.0110, 1, n=14)
    lathe(m, [(0.385, 0.0003), (0.385, 0.0145), (0.395, 0.0168), (0.405, 0.0150), (0.412, 0.0098), (0.42, 0.0080), (0.42, 0.0003)], 2, n=16)
    wheel_badge(m, (0, 0.468, 0), 0.044, "xy", 2, 2, t=0.0030)
    ring(m, (0, 0.468, 0), 0.034, 0.0022, 2, "xy", n=28, nv=6)
    tube(m, [(0, 0.40, 0.012), (0.004, 0.37, 0.022), (0.006, 0.33, 0.022)], 0.0024, 3, n=6)
    lathe(m, [(0.30, 0.0003), (0.30, 0.0055), (0.33, 0.0042), (0.335, 0.0003)], 3, "y", (0.006, 0, 0.022), n=10, flute=0.2, ff=8)
    out.append(("xau_searchers_wand", m, [LACQUER_BLACK, IRON, GOLD, SILK_MAROON],
                meta("Searcher's Lacquered Wand with the Gilt Wheel Finial", "R", "fist")))
    return out


# ==============================================================================
# 5. THE MILL (3.2) AND THE PLACER (4.2)
# ==============================================================================

def _mill_placer() -> List[Built]:
    out: List[Built] = []

    # The vanning shovel: a broad, shallow iron blade (26 x 30 cm) for tossing a sample of pulp in water, on an ash
    # shaft. Two-handed; the blade's dish opens -Z (up when held forward).
    m = gnat.NativePropMesh()
    lathe(m, [(-0.04, 0.0003), (-0.04, 0.016), (-0.03, 0.0175), (0.80, 0.0160), (0.80, 0.0003)], 0, n=14)
    lathe(m, [(0.76, 0.0003), (0.76, 0.0185), (0.86, 0.0160), (0.88, 0.0110), (0.88, 0.0003)], 1, n=14)
    for s in (-1, 1):
        obox(m, (s * 0.010, 0.86, -0.006), (0.0012, 0, 0), (0, 0.05, 0), (0, 0, 0.010), 1)

    def blade(u: float, v: float) -> Tuple[float, float, float]:
        uu = u * 2.0 - 1.0
        w = 0.105 + 0.025 * v
        return (uu * w, 0.865 + 0.30 * v, -0.026 * uu * uu - 0.006 * (1.0 - v))
    grid_surface(m, blade, 12, 10, 1, thick=0.0022, nrm_hint=(0, 0, 1))
    out.append(("xau_vanning_shovel", m, [ASH, _mk(IRON, color="#5c5a58")],
                meta("Millman's Broad Vanning Shovel", "R", "fist", two_hand=True, support=[0.0, 0.30, 0.0, 0.0, 0.58, 0.0])))

    # The pulp ladle: a forged iron ladle (a 10 cm bowl on a 45 cm handle with a hanging hook), a sample of grey pulp in
    # it; the bowl opens -Z.
    m = gnat.NativePropMesh()
    tube(m, [(0, -0.075, 0.0), (0, -0.088, 0.008), (0, -0.082, 0.016), (0, -0.07, 0.014)], 0.0042, 0, n=8)
    tube(m, [(0, -0.075, 0), (0, 0.10, -0.002), (0, 0.35, -0.010), (0, 0.395, -0.012)], [(0.0062, 0.0048)] * 4, 0, n=10)
    lathe(m, [(0.034, 0.0003), (0.030, 0.020), (0.020, 0.036), (0.006, 0.047), (-0.008, 0.050), (-0.010, 0.048)], 0,
          "z", (0, 0.442, 0), n=24)
    lathe(m, [(0.012, 0.0003), (0.012, 0.042)], 1, "z", (0, 0.442, 0), n=24)
    out.append(("xau_pulp_ladle", m, [IRON, _mk(PULP, color="#6e6a60")],
                meta("Mill Sampler's Iron Pulp Ladle", "R", "fist")))

    # The iron gold pan: a 38 cm sheet-iron pan with sloped walls and a rolled rim, the last clean-up in it (black sand,
    # the gold's tail). Laid on the left palm.
    m = gnat.NativePropMesh()
    lathe(m, [(0.012, 0.0003), (0.012, 0.100), (0.014, 0.108), (0.068, 0.184), (0.072, 0.188)], 0, "x", n=40)
    ring(m, (0.072, 0, 0), 0.189, 0.0028, 0, "yz", n=48, nv=6)
    lathe(m, [(0.0132, 0.0003), (0.0138, 0.080), (0.016, 0.100)], 1, "x", n=40)
    out.append(("xau_gold_pan_iron", m, [_mk(IRON, color="#4e4a46", roughness=0.62),
                                        _mk(BLACK_SAND, painter=painter(_pan_tail, 4.0, 0.25))],
                meta("Golden Tears' Sheet-Iron Gold Pan with Its Clean-Up", "L", "flat", upright=[1, 0, 0])))

    # The horn spoon: a split ox-horn prospecting spoon; the scoop opens -Z.
    m = gnat.NativePropMesh()
    tube(m, [(0, -0.07, 0.003), (0, -0.02, 0.0), (0, 0.04, -0.002), (0, 0.085, 0.0)],
         [(0.0045, 0.0090), (0.0050, 0.0100), (0.0042, 0.0110), (0.0035, 0.0140)], 0, n=10)

    def scoop(u: float, v: float) -> Tuple[float, float, float]:
        uu = u * 2.0 - 1.0
        w = 0.024 * math.sin(math.pi * (0.18 + 0.82 * v)) + 0.008
        return (uu * w, 0.08 + 0.12 * v, 0.016 * (1.0 - uu * uu) * math.sin(math.pi * (0.1 + 0.9 * v)))
    grid_surface(m, scoop, 10, 12, 0, thick=0.0022, nrm_hint=(0, 0, -1))
    out.append(("xau_horn_spoon", m, [HORN], meta("Prospector's Split-Horn Spoon", "R", "fist")))

    # The grizzly sieve: a hand grizzly of iron bars in a wooden frame with a handle, a few cobbles knocked out on it.
    # Held like a pan by the handle; the frame lies in X-Y, its boards rising -Z.
    m = gnat.NativePropMesh()
    lathe(m, [(-0.065, 0.0003), (-0.065, 0.013), (0.07, 0.0145), (0.07, 0.0003)], 0, n=12)
    for s in (-1, 1):
        box(m, (s * 0.165, 0.29, -0.02), (0.010, 0.21, 0.032), 0)
    for y in (0.085, 0.495):
        box(m, (0, y, -0.02), (0.175, 0.010, 0.032), 0)
    for k in range(9):
        x = -0.135 + k * 0.034
        cyl(m, 0.075, 0.505, 0.0055, 0.0055, 1, n=8, off=(x, 0, 0.002))
    for k in range(5):
        lump(m, (-0.10 + k * 0.05, 0.18 + 0.06 * ((k * 3) % 4), -0.028), 0.026, 2, k + 70)
    out.append(("xau_grizzly_sieve", m, [ASH_WORN, IRON_PIT, COUNTRY_ROCK],
                meta("Hand Grizzly: Iron Bars in a Wooden Frame", "R", "fist")))

    # The sample bag: a leather bag drawn shut, the claim's wooden tally tag tied to its neck. Hangs from the fist.
    m = gnat.NativePropMesh()
    ring(m, (0, -0.014, 0), 0.014, 0.0022, 2, "yz", n=20, nv=6)
    lathe(m, [(-0.165, 0.0003), (-0.163, 0.030), (-0.150, 0.050), (-0.11, 0.058), (-0.07, 0.050), (-0.045, 0.026),
              (-0.034, 0.0135), (-0.028, 0.016), (-0.024, 0.0003)], 0, n=22, flute=0.06, ff=7)
    lathe(m, [(-0.043, 0.0003), (-0.043, 0.0175), (-0.036, 0.0175), (-0.036, 0.0003)], 2, n=14, flute=0.08, ff=9)
    tube(m, [(0.012, -0.040, 0.0), (0.030, -0.055, 0.006), (0.040, -0.070, 0.010)], 0.0013, 2, n=5)
    obox(m, (0.044, -0.094, 0.012), (0.0028, 0, 0), (0, 0.026, 0), (0, 0, 0.017), 1)
    out.append(("xau_prospect_sample_bag", m, [_mk(RAWHIDE, color="#8a5e3a"), _mk(BOXWOOD, painter=painter(_tag_marks, 0.66, 0.5)),
                                              ROPE],
                meta("Prospector's Leather Sample Bag with the Claim's Tally Tag", "L", "fist", hang=[0, 0, 1],
                     hang_clear=hang_clear(hang_wrap(m)))))
    return out


# ==============================================================================
# 6. THE ASSAY COURT (5.2)
# ==============================================================================

def _assay() -> List[Built]:
    out: List[Built] = []

    # Cupel tongs: long spring tongs with a bowed top, their jaws two curved cups that close round a cupel.
    m = gnat.NativePropMesh()
    for s in (-1, 1):
        tube(m, [(0, -0.17, s * 0.006), (0, 0.10, s * 0.0085), (0, 0.27, s * 0.011), (0, 0.300, s * 0.020)],
             [(0.0040, 0.0060)] * 4, 0, n=8)
        ring(m, (0, 0.322, 0.0), 0.022, 0.0026, 0, "xz", n=14, nv=6, arc=0.42, a0=(0.04 if s > 0 else math.pi + 0.04))
    ring(m, (0, -0.17, 0), 0.006, 0.0035, 0, "yz", n=12, nv=6, arc=0.5, a0=math.pi)
    lathe(m, [(-0.12, 0.0003), (-0.12, 0.0135), (0.02, 0.0135), (0.02, 0.0003)], 1, n=14, sc=(0.6, 1.0))
    out.append(("xau_cupel_tongs", m, [IRON, _mk(RAWHIDE, color="#6a4a30")],
                meta("Assayer's Cupel Tongs (curved cup jaws)", "R", "fist")))

    # The cupel: a pressed bone-ash cup, its shallow dish stained where the lead was absorbed.
    m = gnat.NativePropMesh()
    lathe(m, [(-0.012, 0.0003), (-0.012, 0.0165), (0.009, 0.0190), (0.0105, 0.0178), (0.0085, 0.0130), (0.0050, 0.0070),
              (0.0040, 0.0003)], 0, n=24)
    lathe(m, [(0.0042, 0.0003), (0.0050, 0.0060)], 1, n=24)
    out.append(("xau_cupel", m, [BONE_ASH, _mk(BONE_ASH, color="#b08a5a")],
                meta("Bone-Ash Cupel", "R", "pinch", upright=[0, 1, 0])))

    # The assay button: the bead of gold left on the cupel's floor, set on a small copper button pan for the balance.
    m = gnat.NativePropMesh()
    lathe(m, [(0.012, 0.0003), (0.012, 0.020), (0.0175, 0.028), (0.019, 0.030)], 0, "x", n=28)
    ring(m, (0.019, 0, 0), 0.0302, 0.0012, 0, "yz", n=32, nv=5)
    sphere(m, (0.0155, 0.002, -0.003), (0.0028, 0.0034, 0.0034), 1, n=12, rings=8, axis="x")
    out.append(("xau_assay_button", m, [xg.COPPER, GOLD], meta("Assay Button of Gold on a Copper Pan", "L", "flat", upright=[1, 0, 0])))

    # The scorifier: a thick fireclay dish, dark glassy slag in its bowl.
    m = gnat.NativePropMesh()
    lathe(m, [(-0.012, 0.0003), (-0.012, 0.028), (0.010, 0.032), (0.013, 0.031), (0.013, 0.025), (0.005, 0.018),
              (0.001, 0.008), (0.0005, 0.0003)], 0, n=26)
    lathe(m, [(0.0045, 0.0003), (0.0045, 0.0160)], 1, n=26)
    out.append(("xau_scorifier_dish", m, [FIRECLAY, SLAG], meta("Fireclay Scorifier with Slag", "R", "pinch", upright=[0, 1, 0])))

    # The crucible: a three-cornered clay crucible in an iron ring shank, a melt of gold glowing in it; opens -Z.
    m = gnat.NativePropMesh()
    tube(m, [(0, -0.09, 0), (0, 0.10, 0.0), (0, 0.24, -0.004), (0, 0.255, -0.006)], 0.0068, 0, n=10)
    lathe(m, [(-0.09, 0.0003), (-0.09, 0.0140), (0.06, 0.0150), (0.06, 0.0003)], 2, n=14)
    ring(m, (0, 0.295, -0.004), 0.040, 0.0045, 0, "xy", n=30, nv=6)
    lathe(m, [(0.054, 0.0003), (0.054, 0.016), (0.047, 0.025), (0.02, 0.033), (-0.02, 0.037), (-0.036, 0.039),
              (-0.040, 0.036), (-0.034, 0.032)], 1, "z", (0, 0.295, 0), n=24, flute=0.07, ff=3)
    lathe(m, [(-0.026, 0.0003), (-0.026, 0.031)], 3, "z", (0, 0.295, 0), n=24, flute=0.06, ff=3)
    out.append(("xau_crucible_clay", m, [IRON, CRUCIBLE_CLAY_HOT, WALNUT, MOLTEN],
                meta("Clay Crucible of Molten Gold in an Iron Ring Shank", "R", "fist", lit=True)))

    # The ingot mould: a one-bar cast-iron mould (its cavity a kilo bar's, 11.7 x 4.7 x 1.1 cm), sooted inside, with
    # two lugs; laid on the left palm.
    m = gnat.NativePropMesh()
    box(m, (0.023, 0, 0), (0.011, 0.082, 0.036), 0)
    for s in (-1, 1):
        box(m, (0.0395, s * 0.0705, 0), (0.0055, 0.0115, 0.036), 0)
        box(m, (0.0395, 0, s * 0.0298), (0.0055, 0.059, 0.0062), 0)
        ring(m, (0.024, s * 0.092, 0), 0.010, 0.0032, 0, "xy", n=16, nv=6, arc=0.5, a0=(-math.pi / 2 if s > 0 else math.pi / 2))
    rect_loft(m, [(0.0341, 0.0585, 0.0235), (0.0343, 0.0585, 0.0235)], 1, "x")
    out.append(("xau_ingot_mould_hand", m, [IRON_PIT, _mk(IRON, color="#222020", roughness=0.9)],
                meta("One-Bar Cast-Iron Ingot Mould", "L", "flat", upright=[1, 0, 0])))

    # The bullion bar: a kilo of gold, 11.5 x 4.5 x 1.0 cm, cast with a wider top, the assay court's stamp (the wheel
    # in a cartouche between two lines of the script) struck into its top face. Laid on the left palm.
    m = gnat.NativePropMesh()
    rect_loft(m, [(0.0125, 0.0540, 0.0205), (0.0130, 0.0548, 0.0212), (0.0220, 0.0574, 0.0224), (0.0225, 0.0571, 0.0221)], 0, "x")
    obox(m, (0.02255, 0, 0), (0.00012, 0, 0), (0, 0.052, 0), (0, 0, 0.0196), 1)
    vol = 0.115 * 0.045 * 0.010 * 1e6
    out.append(("xau_bullion_bar", m, [GOLD, _mk(GOLD, painter=painter(_bar_stamp, 0.052 / 0.0196, 0.55))],
                meta("Kilo Bar of Gold with Strongwall's Assay Stamp", "L", "flat", upright=[1, 0, 0],
                     mass_kg=round(vol * 19.3 / 1000.0, 2))))

    # The sealer's set: a black lacquer tray with a bronze pot of red wax (a stick of it standing in the pot) and the
    # court's bronze seal matrix lying beside it, its face (the wheel) turned up. Laid on the left palm.
    m = gnat.NativePropMesh()
    box(m, (0.0145, 0, 0), (0.0025, 0.072, 0.050), 0)
    for s in (-1, 1):
        box(m, (0.0205, s * 0.069, 0), (0.0035, 0.003, 0.050), 0)
        box(m, (0.0205, 0, s * 0.047), (0.0035, 0.066, 0.003), 0)
    lathe(m, [(0.017, 0.0003), (0.017, 0.019), (0.022, 0.022), (0.048, 0.021), (0.052, 0.0225), (0.052, 0.018)], 1, "x",
          (0, -0.032, 0.0), n=22)
    lathe(m, [(0.046, 0.0003), (0.046, 0.0185)], 2, "x", (0, -0.032, 0.0), n=22)
    cyl(m, 0.040, 0.092, 0.0042, 0.0042, 2, axis="x", off=(0, -0.026, 0.006), n=10)
    lathe(m, [(-0.028, 0.0003), (-0.028, 0.006), (-0.018, 0.0105), (0.0, 0.0072), (0.018, 0.0088), (0.026, 0.0120),
              (0.030, 0.0125), (0.030, 0.0003)], 1, "y", (0.030, 0.034, 0.0), n=18)
    lathe(m, [(0.0302, 0.0003), (0.0302, 0.0118), (0.0306, 0.0118), (0.0306, 0.0003)], 3, "y", (0.030, 0.034, 0.0), n=22)
    out.append(("xau_seal_matrix_strongwall", m,
                [LACQUER_BLACK, BRONZE, WAX_RED, _mk(BRONZE, painter=painter(_wheel_mark((96, 64, 30), 0.38), 1.0, 0.6))],
                meta("Strongwall Sealer's Tray: Bronze Matrix and Pot of Red Wax", "L", "flat", upright=[1, 0, 0])))
    return out


CRUCIBLE_CLAY_HOT = M("#6a5446", "ceramic.terracotta.sooty", 0.0, 0.80)


# ==============================================================================
# 7. THE MINT (6.2) AND GOLDWORK AND GILDING (7.2)
# ==============================================================================

def _mint_gilding() -> List[Built]:
    out: List[Built] = []

    # The coin strip: a cast strip of gold rolled to the qud's thickness (0.9 mm), 2.2 cm wide, held at one end.
    m = gnat.NativePropMesh()
    rect_loft(m, [(-0.035, 0.00045, 0.011), (0.25, 0.00045, 0.011), (0.262, 0.00045, 0.0095)], 0, "y")
    out.append(("xau_coin_strip", m, [_mk(GOLD, painter=painter(_rolled_grain, 8.0, 0.2))],
                meta("Rolled Gold Coin Strip (qud thickness)", "L", "fist")))

    # The blank tray: a walnut tray of cut qud blanks (18 mm, 4 g) in rows, a few stacked. Laid on the left palm.
    m = gnat.NativePropMesh()
    box(m, (0.0145, 0, 0), (0.0025, 0.115, 0.078), 0)
    for s in (-1, 1):
        box(m, (0.0215, s * 0.112, 0), (0.0045, 0.003, 0.078), 0)
        box(m, (0.0215, 0, s * 0.075), (0.0045, 0.109, 0.003), 0)
    rng = random.Random(2)
    for r in range(6):
        for c in range(10):
            y, z = -0.093 + c * 0.0206, -0.056 + r * 0.0224
            h = 1 + (1 if rng.random() < 0.25 else 0)
            for k in range(h):
                lathe(m, [(0.0170 + k * 0.001, 0.0003), (0.0170 + k * 0.001, 0.0090), (0.0179 + k * 0.001, 0.0090),
                          (0.0179 + k * 0.001, 0.0003)], 1, "x", (0, y + rng.uniform(-0.001, 0.001), z), n=14)
    out.append(("xau_blank_tray", m, [WALNUT, GOLD], meta("Walnut Tray of Cut Qud Blanks", "L", "flat", upright=[1, 0, 0])))

    # The coin dies: the pile (the obverse die, squat, its face up with the wheel cut in) standing on a leather pad,
    # and the trussel (the reverse punch, its struck head mushroomed) lying beside it. Laid on the left palm.
    m = gnat.NativePropMesh()
    box(m, (0.0145, 0, 0), (0.0025, 0.060, 0.042), 0)
    lathe(m, [(0.017, 0.0003), (0.017, 0.024), (0.055, 0.021), (0.062, 0.0125), (0.0625, 0.0003)], 1, "x", (0, -0.022, -0.004), n=20)
    lathe(m, [(0.0623, 0.0003), (0.0623, 0.0118)], 2, "x", (0, -0.022, -0.004), n=20)
    lathe(m, [(-0.045, 0.0003), (-0.045, 0.0105), (-0.040, 0.0150), (-0.034, 0.0135), (0.040, 0.0118), (0.046, 0.0100),
              (0.046, 0.0003)], 1, "y", (0.031, 0.020, 0.024), n=14)
    lathe(m, [(0.0462, 0.0003), (0.0462, 0.0098)], 2, "y", (0.031, 0.020, 0.024), n=14)
    out.append(("xau_coin_die_pair", m, [_mk(CALF, color="#4a2c1c"), STEEL,
                                        _mk(STEEL, painter=painter(_wheel_mark((40, 40, 44), 0.42), 1.0, 0.7))],
                meta("Mint Coin Dies: Pile and Trussel", "L", "flat", upright=[1, 0, 0])))

    # The pyx box: the sealed trial box, iron-strapped dark wood with a coin slot, two red seals on cords across the
    # lid, the gilt wheel on its front (+Z). Held upright in the left hand.
    m = gnat.NativePropMesh()
    box(m, (0, 0.0, 0), (0.040, 0.040, 0.060), 0)
    box(m, (0, 0.044, 0), (0.042, 0.004, 0.062), 0)
    for zz in (-0.04, 0.04):
        box(m, (0, 0.0, zz), (0.0415, 0.0415, 0.0035), 1)
    box(m, (0, 0.0485, 0), (0.0055, 0.0006, 0.022), 4)
    for zz in (-0.02, 0.02):
        tube(m, [(0.0425, 0.03, zz), (0.0425, 0.044, zz), (0.0425, 0.0495, zz)], 0.0010, 3, n=5)
        lathe(m, [(0.0425, 0.0003), (0.0425, 0.0072), (0.0465, 0.0068), (0.0480, 0.0003)], 2, "x", (0, 0.038, zz), n=14, flute=0.12, ff=7)
    wheel_badge(m, (0, 0.0, 0.0612), 0.020, "xy", 5, 5, t=0.0015)
    out.append(("xau_pyx_box", m, [DARK_WOOD, IRON, WAX_RED, SILK_MAROON, IRON_PIT, GOLD],
                meta("Sealed Pyx Box of the Mint's Trial", "L", "wide", upright=[0, 1, 0])))

    # The goldbeater's hammer: a 7.5 kg cylindrical head (9 cm across, 15 cm long), its face domed, on a stout short haft.
    m = gnat.NativePropMesh()
    lathe(m, [(-0.075, 0.0003), (-0.075, 0.015), (-0.068, 0.0195), (0.05, 0.0185), (0.155, 0.0175), (0.155, 0.0003)], 0, n=16,
          sc=(0.85, 1.0))
    lathe(m, [(0.078, 0.0003), (0.078, 0.032), (0.074, 0.040), (0.064, 0.045), (-0.060, 0.045), (-0.068, 0.043),
              (-0.072, 0.036), (-0.072, 0.0003)], 1, "z", (0, 0.20, 0), n=28)
    lathe(m, [(-0.040, 0.0003), (-0.040, 0.0195), (0.040, 0.0198), (0.040, 0.0003)], 2, n=16, sc=(0.85, 1.0), flute=0.03, ff=16)
    out.append(("xau_goldbeaters_hammer", m, [WALNUT, STEEL, CALF], meta("Goldbeater's Heavy Hammer (7.5 kg)", "R", "fist")))

    # The skin packet: goldbeater's skins with a leaf of gold between each, in a parchment cover bound with two vellum
    # bands. Laid on the left palm.
    m = gnat.NativePropMesh()
    box(m, (0.0245, 0, 0), (0.0095, 0.058, 0.058), 0)
    for x in (0.0138, 0.0352):
        box(m, (x, 0, 0), (0.0012, 0.0615, 0.0615), 1)
    for zz in (-0.025, 0.025):
        box(m, (0.0245, 0, zz), (0.0124, 0.0628, 0.006), 2)
    out.append(("xau_skin_packet", m, [_mk(GUT_SKIN, painter=painter(_skin_layers, 6.0, 0.25)), PARCHMENT,
                                      _mk(PARCHMENT, color="#d8c8a2")],
                meta("Goldbeater's Packet of Skins and Leaf", "L", "flat", upright=[1, 0, 0])))

    # The gilder's tip: a broad flat brush of badger hair between two cards, for lifting a leaf.
    m = gnat.NativePropMesh()
    box(m, (0, 0.0, 0), (0.0014, 0.016, 0.046), 0)
    obox(m, (0, 0.040, 0), (0.0007, 0, 0), (0, 0.026, 0), (0, 0, 0.044), 1)
    out.append(("xau_gilders_tip", m, [_mk(PARCHMENT, color="#c8a878"), _mk(BADGER, painter=painter(_hair_streaks, 1.7, 0.3))],
                meta("Gilder's Tip (badger hair between cards)", "R", "pinch")))

    # The gilder's cushion: a calf-padded board with a parchment screen round one end, three leaves of gold laid on it,
    # a thumb strap below. Laid on the left palm.
    m = gnat.NativePropMesh()
    box(m, (0.0160, 0, 0), (0.0040, 0.120, 0.072), 0)
    rect_loft(m, [(0.0198, 0.118, 0.070), (0.0270, 0.116, 0.068), (0.0300, 0.110, 0.063)], 1, "x")
    obox(m, (0.058, 0.115, 0), (0.028, 0, 0), (0, 0.0008, 0), (0, 0, 0.068), 2)
    for s in (-1, 1):
        obox(m, (0.058, 0.088, s * 0.068), (0.028, 0, 0), (0, 0.027, 0), (0, 0, 0.0008), 2)
    for k, (y, z, a) in enumerate(((-0.05, -0.02, 0.1), (0.0, 0.02, -0.08), (0.045, -0.015, 0.2))):
        obox(m, (0.0303, y, z), (0.00018, 0, 0), xg.rot_vec((0, 0.038, 0), "x", a), xg.rot_vec((0, 0, 0.038), "x", a), 3)
    tube(m, [(0.012, -0.04, 0.072), (0.006, -0.04, 0.03), (0.006, -0.04, -0.03), (0.012, -0.04, -0.072)], [(0.0012, 0.006)] * 4, 4, n=6)
    out.append(("xau_gilders_cushion", m, [DARK_WOOD, CALF, PARCHMENT, GOLD_LEAF, _mk(CALF, color="#3a2414")],
                meta("Gilder's Cushion with Parchment Screen and Leaf", "L", "flat", upright=[1, 0, 0])))

    # The gilder's knife: a long, flat, blunt steel blade on a turned boxwood handle; its flat faces the palm.
    m = gnat.NativePropMesh()
    lathe(m, [(-0.065, 0.0003), (-0.065, 0.0070), (-0.055, 0.0095), (0.040, 0.0088), (0.052, 0.0072), (0.052, 0.0003)], 0, n=14)
    cyl(m, 0.050, 0.062, 0.0070, 0.0060, 2, n=14)
    rect_loft(m, [(0.060, 0.0012, 0.0055), (0.075, 0.0009, 0.0105), (0.21, 0.0007, 0.0110), (0.228, 0.0006, 0.0085),
                  (0.236, 0.0005, 0.0040)], 1, "y")
    out.append(("xau_gilders_knife", m, [BOXWOOD, STEEL, BRASS], meta("Gilder's Long Blunt Knife", "R", "fist")))

    # The draw plate: a hardened steel plate with two rows of graded holes, a gold wire drawn through the finest.
    m = gnat.NativePropMesh()
    obox(m, (0, 0.05, 0), (0.0042, 0, 0), (0, 0.105, 0), (0, 0, 0.024), 0)
    tube(m, [(-0.03, 0.135, -0.008), (-0.004, 0.137, -0.008), (0.004, 0.137, -0.008), (0.03, 0.14, -0.006), (0.05, 0.16, 0.0),
             (0.055, 0.19, 0.006)], 0.0007, 1, n=6)
    out.append(("xau_draw_plate", m, [_mk(STEEL, painter=painter(_draw_plate_holes, 0.21 / 0.048, 0.6)), GOLD],
                meta("Wire-Drawer's Steel Draw Plate, Gold Wire in the Finest Hole", "L", "fist")))

    # The gold thread spool: a turned spool wound with gold thread (silk core, gold strip), its loose end trailing.
    m = gnat.NativePropMesh()
    lathe(m, [(-0.050, 0.0003), (-0.050, 0.0270), (-0.044, 0.0280), (-0.042, 0.0140), (0.042, 0.0140), (0.044, 0.0280),
              (0.050, 0.0270), (0.050, 0.0003)], 0, n=22)
    lathe(m, [(-0.042, 0.0145), (-0.040, 0.0222), (0.040, 0.0230), (0.042, 0.0150)], 1, n=26)
    tube(m, [(0.0230, 0.01, 0.0), (0.035, 0.0, 0.008), (0.042, -0.03, 0.016)], 0.0006, 2, n=5)
    out.append(("xau_gold_thread_spool", m, [BOXWOOD, _mk(GOLD_THREAD, painter=painter(_thread_wind, 3.0, 0.3)), GOLD_THREAD],
                meta("Spool of Gold Thread for the Brocade Looms", "L", "wide", upright=[0, 1, 0])))
    return out


# ==============================================================================
# 8. BUILD, MANIFEST, REGISTRATION (upsert by id, the file read fresh)
# ==============================================================================

def _all_built() -> List[Built]:
    built: List[Built] = []
    for fn in (_mine, _mill_placer, _assay, _mint_gilding):
        built.extend(fn())
    ids = [b[0] for b in built]
    assert ids == XAU_IDS, f"built {ids} != {XAU_IDS}"
    return built


def build_all(only: Optional[List[str]] = None) -> List[Dict[str, Any]]:
    recs: List[Dict[str, Any]] = []
    for pid, mesh, slots, pm in _all_built():
        if only and pid not in only:
            continue
        _check_library(slots)
        rec = pdp._export_prop_glb(pid, mesh, slots, pm)
        rec["name"] = rec["label"]
        rec["src"] = SRC
        recs.append(rec)
    return recs


def _json_dump_like(path: Path, data: Any, raw: str) -> None:
    ea = not any(ord(ch) > 127 for ch in raw) or "\\u" in raw
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(json.dumps(data, indent=1, ensure_ascii=ea) + "\n")


def register(recs: List[Dict[str, Any]]) -> Tuple[int, int, int]:
    raw = NATIVE_PROPS.read_text(encoding="utf-8")
    doc = json.loads(raw)
    rows = doc["props"]
    before = len(rows)
    at = {r["id"]: i for i, r in enumerate(rows)}
    added = 0
    for rec in recs:
        if rec["id"] in at:
            rows[at[rec["id"]]] = rec
        else:
            rows.append(rec)
            at[rec["id"]] = len(rows) - 1
            added += 1
    _json_dump_like(NATIVE_PROPS, doc, raw)
    after = len(json.loads(NATIVE_PROPS.read_text(encoding="utf-8"))["props"])
    assert after == before + added, (before, added, after)
    return before, added, after


def main() -> None:
    args = sys.argv[1:]
    if "--register-only" in args:
        man = json.loads(MANIFEST_OUT.read_text(encoding="utf-8"))
        b, a, n = register(man["props"])
        print(f"[OK] godot_native_props.json: {b} rows, {a} added, {n} now")
        return
    only = None
    if "--only" in args:
        only = args[args.index("--only") + 1].split(",")
    t0 = time.perf_counter()
    recs = build_all(only)
    total = 0
    for rec in recs:
        p = pdp.OUT_PROPS_DIR / f"{rec['id']}.glb"
        assert p.is_file() and p.stat().st_size > 1024, p
        assert_glb_100pct_pbr(p)
        total += p.stat().st_size
        print(f"  {rec['id'] + '.glb':<34} {p.stat().st_size / 1024.0:7.1f} KB  1K PBR ok")
    if not only:
        manifest = {"compiler_version": 2, "culture": "xanadu", "module": "xanadu_gold_props", "prop_count": len(recs),
                    "compile_seconds": round(time.perf_counter() - t0, 2),
                    "total_glb_mb": round(total / (1024.0 * 1024.0), 2), "people": "xanadu", "props": recs}
        MANIFEST_OUT.parent.mkdir(parents=True, exist_ok=True)
        with open(MANIFEST_OUT, "w", encoding="utf-8", newline="\n") as f:
            f.write(json.dumps(manifest, indent=1) + "\n")
        print(f"[OK] {len(recs)} xau_ props ({manifest['total_glb_mb']} MB) in {time.perf_counter() - t0:.1f}s -> "
              f"{MANIFEST_OUT.relative_to(REPO_ROOT)}")
    if "--register" in args:
        if only:
            raise SystemExit("--register with --only would register a partial set: build all first")
        b, a, n = register(recs)
        print(f"[OK] godot_native_props.json: {b} rows, {a} added, {n} now")


if __name__ == "__main__":
    main()
