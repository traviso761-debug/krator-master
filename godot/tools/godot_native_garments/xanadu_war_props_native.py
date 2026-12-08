#!/usr/bin/env python3
"""Godot-native 1K PBR hand props for the Sultanate's side of the Rift war (`settlements/marches/RIFT-WAR-PROPS-SCOPE.md` 3.2).

    python3 godot/tools/godot_native_garments/xanadu_war_props_native.py              # build the GLBs + manifest
    python3 godot/tools/godot_native_garments/xanadu_war_props_native.py --register   # build, then upsert the records
        into godot/data/characters/godot_native_props.json and bind them in BOTH activities.json twins
    python3 godot/tools/godot_native_garments/xanadu_war_props_native.py --register-only   # no rebuild

The fifteen `xw_` props of section 3.2: the musketeers' powder flask and slow match, the gunners' rammer-and-sponge and
linstock, the March rider's lance, the bill against the Lizardmen's Bulwarks, the posts' caltrop bag, watch rattle,
signal flag and pierced patrol lantern, the karnay war trumpet and the naqqara drum pair, the scout's report tube, and
the war hakim's cautery brazier and instrument roll. The GLBs go to `godot/data/characters/pieces/props/` (gitignored;
this script is their source); the records go to `out/xanadu_war_props_manifest.json`, which
`merge_native_overlay.py` reads when it rebuilds `godot_native_props.json`, and are upserted into that file by id.

Frames (character-modeling, references/arms-props-and-godot-native.md): the grip is the origin; a fist's haft runs along
+Y, +X out of the palm, +Z along the knuckles. Polearms are `kind: "spear"`, `subkind: "polearm"` with `blade` (the
keep-out span along +Y) and `support` (the left hand's span, two points in the right grip's frame); the karnay's tube runs
along +Z (its support is on Z). Props that hang from the fist (the caltrop bag, the match coil, the lantern, the cautery
brazier, the naqqara pair) are modelled upright with their bail along Z at the origin and turned for `hang: [0,0,1]`.

The naqqara pair is a saddle prop in the scope. The horse fauna has no tack and no saddle socket yet (scope 3.5), so it
is built HAND-HELD: the two kettle drums on their leather saddle yoke, carried from the fist by the yoke's loop (`hang`),
with the pair of beaters tucked under the coupling strap. The record carries `saddle: true` so the tack pass can re-seat it.

The signal flag pair is ONE GLB of one flag with `upright: [0,1,0]`; the bindings put it in both hands.

Materials: steel, brass, bronze, lacquer and silk, with horn, leather, fleece, wood and cord where the thing is made of
them; every slot samples a `core/materials/library/` set. Marks: the Sultanate's script (the canonical aksara strokes of
`godot/tools/build_xanadu_oidong_trailside_kit.py`, from `lore/tongues-of-krator.html`) and the eight-spoked wheel. No
English. The March's colour is its maroon band (`settlements/marches/PLAN.md` section 3); gilt and saffron trim it.

Kernel: the self-contained PBR prop kernel and exporter of `pilgrimage_diplomacy_props_native.py` (imported, not copied).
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
TOOLS = HERE.parent
for _p in (str(HERE), str(TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import pilgrimage_diplomacy_props_native as pdn  # noqa: E402
from build_xanadu_oidong_trailside_kit import XAN_CONS, XAN_VS, draw_eight_spoked_wheel, draw_xanadui_aksara  # noqa: E402

gnat = pdn.gnat
tube = pdn._add_swept_tube
lathe_y = pdn._add_lathe_y
lathe_z = pdn._add_lathe_z
ring = pdn._add_ring_xz
ellip = pdn._add_ellipsoid

REPO = HERE.parents[2]
CHAR_DIR = REPO / "godot" / "data" / "characters"
OUT_PROPS_DIR = pdn.OUT_PROPS_DIR
MANIFEST_OUT = HERE / "out" / "xanadu_war_props_manifest.json"
NATIVE_PROPS = CHAR_DIR / "godot_native_props.json"
ACT_TWINS = [CHAR_DIR / "activities.json", REPO / "core" / "charactermodels" / "data" / "activities.json"]
TAU = 2.0 * math.pi
SUBSET = "Xanadu War Props (the Rift)"
SRC = "xanadu_war_props_native"

ALL_IDS = [
    "xw_powder_flask", "xw_match_cord_coil", "xw_gun_rammer_sponge", "xw_linstock", "xw_march_lance",
    "xw_bulwark_bill", "xw_caltrop_bag", "xw_watch_rattle", "xw_signal_flag_pair", "xw_karnay_war_trumpet",
    "xw_naqqara_drum_pair", "xw_scout_report_tube", "xw_cautery_iron", "xw_hakim_instrument_roll", "xw_patrol_lantern",
]

# pdn's exporter refuses ids outside its own list: let it take ours in this process (its file is not changed).
for _pid in ALL_IDS:
    if _pid not in pdn.EXPECTED_34_PROPS:
        pdn.EXPECTED_34_PROPS.append(_pid)

MAROON = (110, 22, 30)
SAFFRON = (222, 146, 38)
GILT_RGB = (226, 184, 80)


# ==============================================================================
# Geometry helpers
# ==============================================================================

def rot_x(a: float) -> np.ndarray:
    c, s = math.cos(a), math.sin(a)
    return np.array([[1, 0, 0], [0, c, -s], [0, s, c]], dtype=np.float64)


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
    for P, N, UV, UV2, MID in zip(tmp.P, tmp.N, tmp.UV, tmp.UV2, tmp.MAT_ID):
        dst.P.append(((P.astype(np.float64) @ Rm.T) + tv).astype(np.float32))
        dst.N.append((N.astype(np.float64) @ Rm.T).astype(np.float32))
        dst.UV.append(UV)
        dst.UV2.append(UV2)
        dst.MAT_ID.append(MID)
    off = dst._v_off
    for T in tmp.T:
        dst.T.append(T + off)
    dst._v_off += tmp._v_off


def box(m: gnat.NativePropMesh, c: Sequence[float], half: Sequence[float], slot: int, bevel: float = 0.002) -> None:
    m.add_box(tuple(c), tuple(half), mat_slot=slot, bevel=bevel)


def seg(m: gnat.NativePropMesh, a: Sequence[float], b: Sequence[float], r: float, slot: int,
        r2: Optional[float] = None, n: int = 12) -> None:
    a = np.asarray(a, dtype=np.float64)
    b = np.asarray(b, dtype=np.float64)
    r2 = r if r2 is None else r2
    pts = [tuple(a + (b - a) * (i / 2.0)) for i in range(3)]
    rads = [(r + (r2 - r) * (i / 2.0),) * 2 for i in range(3)]
    tube(m, pts, rads, mat_slot=slot, n_seg=n)


def curve(m: gnat.NativePropMesh, pts: Sequence[Sequence[float]], r: Any, slot: int, n: int = 12,
          sub: int = 6, rb: Any = None, cap: bool = True) -> None:
    """A tube through control points (Catmull-Rom), radius a float or a per-control list; rb flattens the section."""
    P = np.asarray(pts, dtype=np.float64)
    k = len(P)
    rr = np.full(k, r, dtype=np.float64) if np.isscalar(r) else np.asarray(r, dtype=np.float64)
    rbb = rr if rb is None else (np.full(k, rb, dtype=np.float64) if np.isscalar(rb) else np.asarray(rb, dtype=np.float64))
    out_p, out_r = [], []
    for i in range(k - 1):
        p0, p1, p2, p3 = P[max(i - 1, 0)], P[i], P[i + 1], P[min(i + 2, k - 1)]
        for s in range(sub):
            u = s / sub
            q = 0.5 * ((2 * p1) + (-p0 + p2) * u + (2 * p0 - 5 * p1 + 4 * p2 - p3) * u * u + (-p0 + 3 * p1 - 3 * p2 + p3) * u ** 3)
            out_p.append(tuple(q))
            out_r.append((rr[i] + (rr[i + 1] - rr[i]) * u, rbb[i] + (rbb[i + 1] - rbb[i]) * u))
    out_p.append(tuple(P[-1]))
    out_r.append((rr[-1], rbb[-1]))
    tube(m, out_p, out_r, mat_slot=slot, n_seg=n, cap_ends=cap)


def _ear_clip(poly: List[Tuple[float, float]]) -> List[Tuple[int, int, int]]:
    """Triangulate a simple polygon (counter-clockwise) by ear clipping."""
    idx = list(range(len(poly)))
    tris: List[Tuple[int, int, int]] = []

    def cross(o, a, b):
        return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])

    def inside(p, a, b, c):
        return cross(a, b, p) >= 0 and cross(b, c, p) >= 0 and cross(c, a, p) >= 0

    guard = 0
    while len(idx) > 3 and guard < 4000:
        guard += 1
        for k in range(len(idx)):
            i0, i1, i2 = idx[k - 1], idx[k], idx[(k + 1) % len(idx)]
            a, b, c = poly[i0], poly[i1], poly[i2]
            if cross(a, b, c) <= 1e-12:
                continue
            if any(inside(poly[j], a, b, c) for j in idx if j not in (i0, i1, i2)):
                continue
            tris.append((i0, i1, i2))
            idx.pop(k)
            break
        else:
            break
    if len(idx) == 3:
        tris.append((idx[0], idx[1], idx[2]))
    return tris


def slab_yz(m: gnat.NativePropMesh, poly: Sequence[Tuple[float, float]], half_x: float, slot: int, x0: float = 0.0) -> None:
    """A flat plate in the Y-Z plane, half_x thick each side of x0: poly is (y, z) points. The faces' UV spans the
    polygon's box (u along z, v along y), so a painter's art lies on both faces."""
    pts = [(float(y), float(z)) for y, z in poly]
    # orientation in (z, y) so u=z, v=y reads like a picture
    zy = [(z, y) for y, z in pts]
    area = sum(zy[i][0] * zy[(i + 1) % len(zy)][1] - zy[(i + 1) % len(zy)][0] * zy[i][1] for i in range(len(zy)))
    if area < 0:
        pts = pts[::-1]
        zy = zy[::-1]
    tris = _ear_clip(zy)
    zs = [p[0] for p in zy]
    ys = [p[1] for p in zy]
    z0, z1, y0, y1 = min(zs), max(zs), min(ys), max(ys)
    n = len(zy)
    uv = np.array([((z - z0) / max(z1 - z0, 1e-6), (y - y0) / max(y1 - y0, 1e-6)) for z, y in zy], dtype=np.float32)
    for sgn in (1.0, -1.0):
        P = np.array([(x0 + sgn * half_x, y, z) for z, y in zy], dtype=np.float32)
        # (z, y) counter-clockwise has normal along -X under (x, y, z) handedness: z x y = -x
        T = np.array([(a, b, c) if sgn < 0 else (a, c, b) for a, b, c in tris], dtype=np.int32)
        N = np.tile(np.array([sgn, 0.0, 0.0], dtype=np.float32), (n, 1))
        m.P.append(P)
        m.N.append(N)
        m.UV.append(uv.copy())
        m.UV2.append((uv * 2.0 - 1.0).astype(np.float32))
        m.T.append(T + m._v_off)
        m.MAT_ID.append(np.full(n, slot, dtype=np.int32))
        m._v_off += n
    # the rim
    for i in range(n):
        za, ya = zy[i]
        zb, yb = zy[(i + 1) % n]
        quad = np.array([[(x0 - half_x, ya, za), (x0 - half_x, yb, zb)], [(x0 + half_x, ya, za), (x0 + half_x, yb, zb)]], dtype=np.float32)
        quv = np.array([[[0.0, 0.0], [1.0, 0.0]], [[0.0, 0.04], [1.0, 0.04]]], dtype=np.float32)
        m._append_grid(quad, quv, slot, flip=True, uv2s=quv * 2.0 - 1.0)


def hang_wrap(src: gnat.NativePropMesh) -> gnat.NativePropMesh:
    """A prop modelled upright (+Y up) with its bail along Z over the top at the origin, turned for `hang: [0,0,1]`."""
    R = rot_x(-math.pi / 2)
    for i in range(len(src.P)):
        src.P[i] = (src.P[i].astype(np.float64) @ R.T).astype(np.float32)
        src.N[i] = (src.N[i].astype(np.float64) @ R.T).astype(np.float32)
    return src


def hang_clear(m: gnat.NativePropMesh) -> List[float]:
    P = np.concatenate(m.P, axis=0)
    return [round(float(np.abs(P[:, 0]).max()), 3), round(float(np.abs(P[:, 1]).max()), 3), round(float(P[:, 2].max()), 3)]


def caltrop(m: gnat.NativePropMesh, c: Sequence[float], s: float, slot: int, seed: int) -> None:
    rng = random.Random(seed)
    R = rot_z(rng.uniform(0, TAU)) @ rot_x(rng.uniform(0, TAU))
    dirs = np.array([(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)], dtype=np.float64) / math.sqrt(3.0)
    cc = np.asarray(c, dtype=np.float64)
    for d in dirs:
        seg(m, cc, cc + (R @ d) * s, s * 0.13, slot, r2=s * 0.02, n=6)


# ==============================================================================
# Painters: the Sultanate's script (canonical aksara strokes) and the eight-spoked wheel. No English.
# ==============================================================================

_CONS_KEYS = [c[0] for c in XAN_CONS]
_VOWELS = list(XAN_VS.keys()) + ["a", "a", None]


def _to_srgb_img(alb: np.ndarray) -> Image.Image:
    return Image.fromarray(np.rint(np.power(np.clip(alb, 0.0, 1.0), 1.0 / 2.2) * 255.0).astype(np.uint8), "RGB")


def art(base: Optional[Callable[[ImageDraw.ImageDraw, int, int], None]],
        marks: Optional[Callable[[ImageDraw.ImageDraw, int, int], None]],
        ink: Tuple[int, int, int], size: Tuple[int, int] = (512, 512), flip_v: bool = True,
        relief: float = 0.30, gloss: float = 0.0, base_mix: float = 1.0) -> Callable[[np.ndarray, np.ndarray, np.ndarray], None]:
    """A band painter at the geometry's own aspect: `base` paints colour fields (mixed over the library-tinted albedo
    by base_mix), `marks` draws an L-mode mask laid in `ink` and raised (relief > 0) or cut (relief < 0) in the height."""
    def _paint(alb: np.ndarray, hgt: np.ndarray, rgh: np.ndarray) -> None:
        sh, sw = alb.shape[:2]
        aw, ah = size
        src = _to_srgb_img(alb).resize((aw, ah), Image.Resampling.LANCZOS)
        im = src.copy()
        if base is not None:
            base(ImageDraw.Draw(im), aw, ah)
            if base_mix < 1.0:
                im = Image.blend(src, im, base_mix)
        mk = Image.new("L", (aw, ah), 0)
        if marks is not None:
            marks(ImageDraw.Draw(mk), aw, ah)
        if flip_v:
            im = im.transpose(Image.Transpose.FLIP_TOP_BOTTOM)
            mk = mk.transpose(Image.Transpose.FLIP_TOP_BOTTOM)
        im = im.resize((sw, sh), Image.Resampling.LANCZOS)
        mk = mk.resize((sw, sh), Image.Resampling.LANCZOS)
        a = np.power(np.asarray(im, dtype=np.float32) / 255.0, 2.2)
        mv = np.asarray(mk, dtype=np.float32)[..., None] / 255.0
        ink_lin = np.power(np.asarray(ink, dtype=np.float32) / 255.0, 2.2)[None, None, :]
        alb[:] = a * (1.0 - mv) + ink_lin * mv * (0.86 + 0.28 * a.mean(axis=-1, keepdims=True))
        hgt[:] = np.clip(hgt + mv[..., 0] * relief, 0.0, 1.0)
        if gloss > 0.0:
            rgh[:] = np.where(mv[..., 0] > 0.4, np.minimum(rgh, gloss), rgh)
    return _paint


def script_line(dm: ImageDraw.ImageDraw, x0: float, y0: float, x1: float, cell: float, seed: int, width: int = 3,
                stop_every: int = 6) -> None:
    """A run of Xanadui syllables, left to right, with the wheel as the full stop."""
    rng = random.Random(seed)
    x = x0
    k = 0
    w = cell * 0.74
    while x + w <= x1:
        if k and k % stop_every == 0:
            draw_eight_spoked_wheel(dm, x + w * 0.45, y0 + cell * 0.52, cell * 0.30, 255, max(1, width - 1))
        else:
            draw_xanadui_aksara(dm, x, y0, cell, rng.choice(_CONS_KEYS), rng.choice(_VOWELS), rng.random() < 0.18, 255, width)
        x += w
        k += 1


def script_column(dm: ImageDraw.ImageDraw, x0: float, y0: float, y1: float, cell: float, seed: int, width: int = 3) -> None:
    rng = random.Random(seed)
    y = y0
    k = 0
    while y + cell <= y1:
        if k and k % 5 == 0:
            draw_eight_spoked_wheel(dm, x0 + cell * 0.36, y + cell * 0.45, cell * 0.28, 255, max(1, width - 1))
        else:
            draw_xanadui_aksara(dm, x0, y, cell, rng.choice(_CONS_KEYS), rng.choice(_VOWELS), rng.random() < 0.18, 255, width)
        y += cell * 1.08
        k += 1


def band_script(seed: int, n_wheels: int = 2, cell_frac: float = 0.62, width: int = 3):
    """Marks for a narrow ring band: a script line round it, wheels spaced along it."""
    def fn(dm, W, H):
        cell = H * cell_frac
        script_line(dm, 6, (H - cell) * 0.5, W - 6, cell, seed, width)
        for k in range(n_wheels):
            cx = W * (k + 0.5) / n_wheels
            dm.rectangle([cx - H * 0.42, 0, cx + H * 0.42, H], fill=0)
            draw_eight_spoked_wheel(dm, cx, H * 0.5, H * 0.38, 255, width)
    return fn


def wheel_mark(cx: float, cy: float, rf: float, width: int = 4):
    def fn(dm, W, H):
        draw_eight_spoked_wheel(dm, W * cx, H * cy, min(W, H) * rf, 255, width)
    return fn


def fill(rgb: Tuple[int, int, int]):
    def fn(dc, W, H):
        dc.rectangle([0, 0, W, H], fill=rgb)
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


STEEL = lambda p=None: M("#a4a6a8", "metal.steel.hammered", 0.24, 0.94, "", p)  # noqa: E731
BRASS = lambda p=None: M("#c79a44", "metal.brass.burnished", 0.28, 0.92, "watered_fluted", p)  # noqa: E731
BRONZE = lambda p=None: M("#9a7038", "metal.bronze.cast", 0.34, 0.90, "", p)  # noqa: E731
IRON = lambda: M("#4a4846", "metal.iron.pitted", 0.56, 0.84, "")  # noqa: E731
LACQ_MAROON = lambda p=None: M("#5a1418", "wood.lacquer.crimson", 0.18, 0.02, "", p)  # noqa: E731
LACQ_BLK = lambda p=None: M("#1e1a18", "wood.lacquer", 0.16, 0.02, "", p)  # noqa: E731
WOOD = lambda col="#7a5232": M(col, "wood.carved", 0.60, 0.0, "")  # noqa: E731
ASH = lambda: M("#a2845c", "wood.softwood", 0.62, 0.0, "")  # noqa: E731
SILK = lambda col, p=None: M(col, "cloth.silk", 0.46, 0.0, "pleated_hakama", p, 1.4)  # noqa: E731
LEATHER = lambda col="#6a4426", p=None: M(col, "leather.polished", 0.54, 0.0, "", p)  # noqa: E731
HORN = lambda: M("#6a5236", "bone.horn", 0.30, 0.0, "")  # noqa: E731
CORD = lambda col="#8a6a44": M(col, "bark.cord.braided", 0.78, 0.0, "pleated_hakama")  # noqa: E731
EMBER = lambda: M("#d4400c", "metal.iron.pitted", 0.80, 0.0, "", None, 1.0, "#ff4a08", 1.1)  # noqa: E731


# ==============================================================================
# Records
# ==============================================================================

def rec(label: str, hand: str = "R", grip: str = "fist", kind: str = "tool", **kw) -> Dict[str, Any]:
    d: Dict[str, Any] = {"label": label, "hand": hand, "kind": kind, "grip": grip, "people": "xanadu",
                         "culture_label": "Xanadu · the Rift war", "subset": SUBSET}
    d.update(kw)
    return d


def export(pid: str, m: gnat.NativePropMesh, slots: List[Dict[str, Any]], meta: Dict[str, Any]) -> Dict[str, Any]:
    r = pdn._export_prop_glb(pid, m, slots, meta)
    r["src"] = SRC
    return r


# ==============================================================================
# The musketeers and the gunners
# ==============================================================================

def build_powder_flask() -> Dict[str, Any]:
    """A cow-horn priming flask: brass base cap and spring nozzle, two engraved bands with suspension rings, a cord."""
    m = gnat.NativePropMesh()
    spine = [(0.0, -0.085, 0.0), (0.0, -0.02, 0.003), (0.0, 0.05, 0.010), (0.0, 0.10, 0.018), (0.0, 0.13, 0.024)]
    curve(m, spine, [0.033, 0.031, 0.025, 0.017, 0.012], 0, n=18, sub=5)
    lathe_y(m, [(-0.096, 0.0005), (-0.096, 0.028), (-0.090, 0.0355), (-0.080, 0.0350), (-0.076, 0.0005)], n_seg=24, mat_slot=1)
    disc = [(-0.0975, 0.0005), (-0.0975, 0.022), (-0.0960, 0.0225), (-0.0955, 0.0005)]
    lathe_y(m, disc, n_seg=24, mat_slot=1)
    # engraved bands (script round them, the wheel twice)
    lathe_y(m, [(-0.050, 0.0335), (-0.034, 0.0335)], n_seg=24, mat_slot=2, offset=(0.0, 0.0, 0.0015))
    lathe_y(m, [(0.050, 0.0262), (0.064, 0.0258)], n_seg=24, mat_slot=2, offset=(0.0, 0.0, 0.009))
    # spring nozzle and its lever
    lathe_y(m, [(0.124, 0.0135), (0.136, 0.0125), (0.150, 0.0085), (0.172, 0.0055), (0.176, 0.0005)], n_seg=16, mat_slot=1, offset=(0.0, 0.0, 0.025))
    seg(m, (0.0, 0.128, 0.039), (0.0, 0.160, 0.034), 0.0022, 1, n=6)
    box(m, (0.0, 0.162, 0.033), (0.004, 0.004, 0.003), 1, bevel=0.001)
    # suspension rings on -Z and the silk cord between them
    for y, z, r in ((-0.042, -0.036, 0.0), (0.057, -0.019, 0.0)):
        ring(m, (0.0, y, z), 0.008, 0.0018, mat_slot=1, n_u=14, n_v=6, tilt_z=math.pi / 2)
    curve(m, [(0.0, -0.046, -0.042), (0.0, -0.02, -0.075), (0.0, 0.03, -0.068), (0.0, 0.053, -0.026)], 0.0028, 3, n=8)
    slots = [HORN(), BRASS(), BRASS(art(None, band_script(11), GILT_RGB, (512, 64), relief=-0.35)), SILK("#6e161e")]
    return export("xw_powder_flask", m, slots, rec(
        "Horn-and-Brass Priming Flask (the hired musketeers')", "R", "fist", "tool"))


def build_match_cord_coil() -> Dict[str, Any]:
    """Slow match coiled and bound at the top (the bail), its lit end hanging smouldering."""
    m = gnat.NativePropMesh()
    for k in range(6):
        dx = -0.018 + k * 0.0072
        rr = 0.066 + 0.003 * math.sin(k * 1.7)
        ring(m, (dx, -0.002 - rr, 0.004 * math.cos(k)), rr, 0.0042, mat_slot=0, n_u=40, n_v=6, tilt_z=math.pi / 2)
    # leather wrap and brass belt hook binding the bundle at the top
    lathe_z(m, [(-0.026, 0.0005), (-0.026, 0.017), (-0.022, 0.019), (0.022, 0.019), (0.026, 0.017), (0.026, 0.0005)],
            n_seg=16, mat_slot=1, offset=(0.0, -0.004, 0.0))
    curve(m, [(-0.019, 0.004, -0.010), (-0.030, 0.026, -0.006), (-0.026, 0.044, 0.004), (-0.014, 0.040, 0.010)], 0.0026, 2, n=8)
    # the lit tail
    tail = [(0.016, -0.010, 0.020), (0.024, -0.060, 0.050), (0.026, -0.120, 0.058), (0.022, -0.168, 0.050)]
    curve(m, tail, 0.0040, 0, n=8)
    ellip(m, (0.022, -0.176, 0.049), (0.0048, 0.010, 0.0048), mat_slot=4, n_seg=10, n_rings=6)
    ellip(m, (0.022, -0.168, 0.050), (0.0046, 0.004, 0.0046), mat_slot=3, n_seg=10, n_rings=4)
    hang_wrap(m)
    slots = [CORD("#7e6a4c"), LEATHER("#4a2e1c"), BRASS(), M("#6a6660", "metal.iron.pitted", 0.9, 0.0, ""), EMBER()]
    return export("xw_match_cord_coil", m, slots, rec(
        "Coil of Slow Match, the End Lit (a musketeer's belt coil)", "L", "fist", "tool", hang=[0, 0, 1],
        hang_clear=hang_clear(m), lit=True))


def build_gun_rammer_sponge() -> Dict[str, Any]:
    """The field gun's double-ended staff: a turned rammer head below, a fleece sponge on a brass ferrule above."""
    m = gnat.NativePropMesh()
    lathe_y(m, [(-0.915, 0.0005), (-0.915, 0.0165), (0.0, 0.0175), (0.94, 0.0160), (0.945, 0.0005)], n_seg=14, mat_slot=0)
    lathe_y(m, [(-1.02, 0.0005), (-1.02, 0.040), (-1.012, 0.045), (-0.945, 0.045), (-0.935, 0.032), (-0.905, 0.020), (-0.90, 0.0005)],
            n_seg=24, mat_slot=1)
    for y in (-0.985, -0.955):
        ring(m, (0.0, y, 0.0), 0.046, 0.0028, mat_slot=2, n_u=24, n_v=6)
    lathe_y(m, [(0.925, 0.0005), (0.925, 0.020), (0.935, 0.024), (0.965, 0.024), (0.970, 0.0005)], n_seg=20, mat_slot=2)
    lathe_y(m, [(0.962, 0.0005), (0.962, 0.044), (0.975, 0.053), (1.105, 0.054), (1.125, 0.042), (1.132, 0.0005)], n_seg=28,
            mat_slot=3, flute_amp=0.14, flute_freq=22)
    # leather grip wraps and a marked brass collar
    for y0, y1 in ((-0.10, 0.10), (0.42, 0.60)):
        lathe_y(m, [(y0, 0.0185), (y1, 0.0185)], n_seg=14, mat_slot=4)
    lathe_y(m, [(0.24, 0.0190), (0.29, 0.0190)], n_seg=20, mat_slot=5)
    slots = [ASH(), WOOD("#6a4628"), BRASS(), M("#9c8e76", "wool.fleece", 0.94, 0.0, "salamander_scute", None, 4.0),
             LEATHER("#4e3020"), BRASS(art(None, band_script(23, 2), (34, 22, 12), (512, 48), relief=-0.4))]
    return export("xw_gun_rammer_sponge", m, slots, rec(
        "Field Gun Rammer and Sponge (double-ended, two-handed)", "R", "fist", "staff", subkind="polearm",
        support=[0.0, 0.30, 0.0, 0.0, 0.72, 0.0], two_hand=True))


def build_linstock() -> Dict[str, Any]:
    """A gunner's forked staff: a spear point between two brass serpent jaws that hold the lit match."""
    m = gnat.NativePropMesh()
    lathe_y(m, [(-0.56, 0.0005), (-0.56, 0.0150), (0.0, 0.0160), (0.76, 0.0145), (0.765, 0.0005)], n_seg=14, mat_slot=0)
    lathe_y(m, [(-0.67, 0.0005), (-0.62, 0.0070), (-0.575, 0.0150), (-0.55, 0.0165), (-0.545, 0.0005)], n_seg=14, mat_slot=2)
    lathe_y(m, [(0.735, 0.0005), (0.735, 0.0170), (0.80, 0.0195), (0.825, 0.0130), (0.83, 0.0005)], n_seg=20, mat_slot=1)
    lathe_y(m, [(0.70, 0.0158), (0.735, 0.0158)], n_seg=20, mat_slot=5)
    # the spear point, flat in X
    lathe_y(m, [(0.825, 0.0005), (0.825, 0.0100), (0.86, 0.0260), (0.93, 0.0190), (1.005, 0.0005)], n_seg=16, mat_slot=2,
            scale_xz=(0.26, 1.0))
    for s in (1.0, -1.0):
        arm = [(0.0, 0.79, 0.0), (0.0, 0.815, s * 0.035), (0.0, 0.87, s * 0.072), (0.0, 0.93, s * 0.078), (0.0, 0.965, s * 0.060)]
        curve(m, arm, [0.0075, 0.0070, 0.0062, 0.0058, 0.0060], 1, n=10)
        ellip(m, (0.0, 0.972, s * 0.054), (0.0085, 0.012, 0.0095), mat_slot=1, n_seg=12, n_rings=8)   # the serpent's head
        # the match, wound twice round the haft and up into the jaws
        pts = [(0.0, 0.985, s * 0.050), (0.0, 0.955, s * 0.046)]
        for k in range(9):
            a = k * 0.85 + (0.0 if s > 0 else math.pi)
            pts.append((math.cos(a) * 0.020, 0.90 - k * 0.022, s * 0.02 * (1 - k / 8.0) + math.sin(a) * 0.020))
        curve(m, pts, 0.0032, 3, n=6, sub=4)
        ellip(m, (0.0, 0.992, s * 0.050), (0.0042, 0.0085, 0.0042), mat_slot=4, n_seg=8, n_rings=6)
    slots = [LACQ_BLK(), BRASS(), STEEL(), CORD("#7e6a4c"), EMBER(),
             BRASS(art(None, band_script(31, 2), (30, 20, 10), (512, 48), relief=-0.4))]
    return export("xw_linstock", m, slots, rec(
        "Gunner's Serpent-Jawed Linstock (spear point, the match lit)", "R", "fist", "spear", subkind="polearm",
        blade=[0.825, 1.005], support=[0.0, 0.26, 0.0, 0.0, 0.60, 0.0], two_hand=True, lit=True))


# ==============================================================================
# The March's riders and posts
# ==============================================================================

def _pennon_base(dc, W, H):
    dc.rectangle([0, 0, W, H], fill=MAROON)
    dc.rectangle([0, 0, W, int(H * 0.07)], fill=SAFFRON)
    dc.rectangle([0, int(H * 0.93), W, H], fill=SAFFRON)


def build_march_lance() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    lathe_y(m, [(-1.00, 0.0005), (-1.00, 0.0175), (0.0, 0.0195), (1.98, 0.0150), (1.985, 0.0005)], n_seg=14, mat_slot=0)
    lathe_y(m, [(-1.09, 0.0005), (-1.04, 0.0080), (-1.005, 0.0180), (-0.985, 0.0185), (-0.98, 0.0005)], n_seg=14, mat_slot=1)
    lathe_y(m, [(-0.07, 0.0210), (0.13, 0.0210)], n_seg=16, mat_slot=3)
    for y in (-0.075, 0.135):
        ring(m, (0.0, y, 0.0), 0.021, 0.0030, mat_slot=2, n_u=18, n_v=6)
    lathe_y(m, [(1.955, 0.0005), (1.955, 0.0165), (2.02, 0.0150), (2.055, 0.0105), (2.06, 0.0005)], n_seg=16, mat_slot=1)
    ring(m, (0.0, 1.960, 0.0), 0.0170, 0.0030, mat_slot=2, n_u=18, n_v=6)
    lathe_y(m, [(2.05, 0.0005), (2.05, 0.0085), (2.10, 0.0240), (2.20, 0.0175), (2.30, 0.0005)], n_seg=16, mat_slot=1, scale_xz=(0.30, 1.0))
    # the pennon in the March's maroon, a gilt wheel at the hoist; it trails aft (-Z) of the knuckles' edge
    poly = [(1.805, -0.015), (1.945, -0.015), (1.915, -0.44), (1.873, -0.33), (1.835, -0.44)]
    slab_yz(m, poly, 0.0012, 4)
    for y in (1.815, 1.875, 1.935):
        ring(m, (0.0, y, -0.004), 0.017, 0.0022, mat_slot=5, n_u=14, n_v=6)
    slots = [LACQ_MAROON(), STEEL(), BRASS(), LEATHER("#3e2618"),
             SILK("#6e161e", art(_pennon_base, wheel_mark(0.17, 0.5, 0.36, 5), GILT_RGB, (512, 128), relief=0.3)),
             CORD("#d0a040")]
    return export("xw_march_lance", m, slots, rec(
        "March Rider's Lance with a Maroon Pennon (the eight-spoked wheel)", "R", "fist", "spear", subkind="polearm",
        blade=[2.05, 2.30], support=[0.0, 0.30, 0.0, 0.0, 0.85, 0.0], two_hand=True))


def build_bulwark_bill() -> Dict[str, Any]:
    """A long hooked bill: a broad cleaving blade with a forward hook, a top spike and a back spur, made to reach and
    hook a 3.8 m Bulwark. The edge faces +Z (the knuckles)."""
    m = gnat.NativePropMesh()
    lathe_y(m, [(-0.70, 0.0005), (-0.70, 0.0190), (0.0, 0.0200), (1.79, 0.0180), (1.795, 0.0005)], n_seg=14, mat_slot=0)
    lathe_y(m, [(-0.78, 0.0005), (-0.75, 0.0120), (-0.715, 0.0205), (-0.69, 0.0205), (-0.685, 0.0005)], n_seg=14, mat_slot=1)
    lathe_y(m, [(1.77, 0.0005), (1.77, 0.0215), (1.85, 0.0225), (1.875, 0.0150), (1.88, 0.0005)], n_seg=18, mat_slot=1)
    for s in (1.0, -1.0):   # langets down the haft
        seg(m, (0.0, 1.78, s * 0.0205), (0.0, 1.56, s * 0.0195), 0.0035, 1, r2=0.0028, n=6)
    for y in (1.555, 0.95, 0.35):
        ring(m, (0.0, y, 0.0), 0.0205, 0.0030, mat_slot=2, n_u=18, n_v=6)
    poly = [(1.86, -0.022), (1.92, -0.030), (1.96, -0.130), (1.99, -0.040), (2.12, -0.025), (2.32, 0.0),
            (2.12, 0.030), (2.10, 0.090), (2.07, 0.150), (2.02, 0.168), (2.035, 0.126), (1.99, 0.106),
            (1.93, 0.100), (1.885, 0.060), (1.865, 0.020)]
    slab_yz(m, poly, 0.0042, 3)
    slots = [WOOD("#6e4a2c"), STEEL(), BRASS(),
             M("#b4b6b8", "metal.steel.hammered", 0.36, 0.80, "", art(None, wheel_mark(0.62, 0.42, 0.14, 7), GILT_RGB, (256, 512), relief=0.25, gloss=0.2))]
    return export("xw_bulwark_bill", m, slots, rec(
        "March Bulwark-Bill (long hooked bill, gilt-wheel koftgari)", "R", "fist", "spear", subkind="polearm",
        blade=[1.86, 2.32], support=[0.0, 0.30, 0.0, 0.0, 0.90, 0.0], two_hand=True))


def build_caltrop_bag() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    lathe_y(m, [(-0.215, 0.0005), (-0.212, 0.030), (-0.192, 0.058), (-0.142, 0.068), (-0.092, 0.058), (-0.062, 0.030),
                (-0.052, 0.021), (-0.042, 0.028), (-0.032, 0.033), (-0.030, 0.0005)], n_seg=56, mat_slot=0, flute_amp=0.05, flute_freq=9)
    ring(m, (0.0, -0.052, 0.0), 0.022, 0.0032, mat_slot=1, n_u=20, n_v=6)
    curve(m, [(0.0, -0.050, -0.020), (0.0, -0.022, -0.020), (0.0, 0.0, 0.0), (0.0, -0.022, 0.020), (0.0, -0.050, 0.020)], 0.0030, 1, n=8)
    # a brass tag on the cord, struck with the wheel
    curve(m, [(0.012, -0.052, 0.018), (0.016, -0.075, 0.030)], 0.0016, 1, n=6)
    lathe_z(m, [(-0.0015, 0.0005), (-0.0015, 0.016), (0.0015, 0.016), (0.0015, 0.0005)], n_seg=20, mat_slot=3, offset=(0.018, -0.090, 0.033))
    for k, (c, s) in enumerate((((0.014, -0.026, 0.012), 0.024), ((-0.014, -0.025, -0.010), 0.024), ((0.003, -0.028, -0.018), 0.022))):
        caltrop(m, c, s, 2, 7 + k)
    hang_wrap(m)
    slots = [LEATHER("#5a3820", art(None, wheel_mark(0.5, 0.42, 0.30, 5), (40, 24, 14), (430, 200), relief=-0.35)),
             CORD("#5a3a22"), IRON(), BRASS(art(None, wheel_mark(0.5, 0.5, 0.40, 6), (40, 26, 12), (256, 256), relief=-0.4))]
    return export("xw_caltrop_bag", m, slots, rec(
        "Leather Bag of Iron Caltrops (for a post's approaches)", "L", "fist", "tool", hang=[0, 0, 1], hang_clear=hang_clear(m)))


def build_watch_rattle() -> Dict[str, Any]:
    """A wooden ratchet rattle: a turned handle, a cog, a lacquered frame that whirls round it with its slat."""
    m = gnat.NativePropMesh()
    lathe_y(m, [(-0.10, 0.0005), (-0.10, 0.014), (-0.09, 0.0175), (0.045, 0.0160), (0.055, 0.0120), (0.059, 0.0005)], n_seg=16, mat_slot=0)
    lathe_y(m, [(0.071, 0.0005), (0.071, 0.026), (0.105, 0.026), (0.105, 0.0005)], n_seg=40, mat_slot=0, flute_amp=0.22, flute_freq=10)
    seg(m, (0.0, 0.055, 0.0), (0.0, 0.122, 0.0), 0.0055, 2, n=10)
    lathe_y(m, [(0.118, 0.0005), (0.118, 0.010), (0.124, 0.009), (0.128, 0.0005)], n_seg=14, mat_slot=2)
    box(m, (0.0, 0.0645, 0.088), (0.019, 0.0050, 0.118), 1)
    box(m, (0.0, 0.1110, 0.088), (0.019, 0.0050, 0.118), 1)
    box(m, (0.0, 0.0878, 0.196), (0.019, 0.0182, 0.010), 1)
    box(m, (0.0, 0.0878, 0.118), (0.0035, 0.0140, 0.072), 0, bevel=0.001)
    slots = [WOOD("#8a5e36"),
             LACQ_MAROON(art(None, lambda dm, W, H: script_line(dm, 8, H * 0.2, W - 8, H * 0.6, 41, 3), GILT_RGB, (512, 128), relief=0.25, gloss=0.2)),
             BRASS()]
    return export("xw_watch_rattle", m, slots, rec("Post Watchman's Night-Alarm Rattle", "R", "fist", "tool"))


def _flag_base(dc, W, H):
    dc.polygon([(0, 0), (W, 0), (W, H)], fill=MAROON)
    dc.polygon([(0, 0), (0, H), (W, H)], fill=SAFFRON)
    dc.rectangle([0, 0, W - 1, H - 1], outline=GILT_RGB, width=6)


def build_signal_flag_pair() -> Dict[str, Any]:
    """One of the pair (the bindings put it in both hands): a short lacquered staff and a square flag split maroon over
    saffron on the diagonal, the wheel at its heart."""
    m = gnat.NativePropMesh()
    lathe_y(m, [(-0.12, 0.0005), (-0.12, 0.0110), (0.0, 0.0115), (0.55, 0.0100), (0.556, 0.0005)], n_seg=14, mat_slot=0)
    lathe_y(m, [(0.548, 0.0005), (0.552, 0.0120), (0.572, 0.0110), (0.590, 0.0040), (0.600, 0.0005)], n_seg=14, mat_slot=1)
    lathe_y(m, [(-0.130, 0.0005), (-0.130, 0.0090), (-0.112, 0.0120), (-0.106, 0.0005)], n_seg=14, mat_slot=1)
    slab_yz(m, [(0.225, -0.012), (0.545, -0.012), (0.545, -0.345), (0.225, -0.345)], 0.0012, 2)
    slots = [LACQ_BLK(), BRASS(), SILK("#6e161e", art(_flag_base, wheel_mark(0.5, 0.5, 0.24, 6), GILT_RGB, (256, 256), relief=0.3))]
    return export("xw_signal_flag_pair", m, slots, rec(
        "Post-to-Post Signal Flag (one of a pair; one in each hand)", "R", "fist", "tool", upright=[0, 1, 0], pair=True))


def build_karnay_war_trumpet() -> Dict[str, Any]:
    """A long straight brass karnay: the mouthpiece behind the fist (-Z), the bell forward and a little up."""
    def body(mm: gnat.NativePropMesh) -> None:
        lathe_z(mm, [(-0.245, 0.0005), (-0.245, 0.0150), (-0.238, 0.0170), (-0.228, 0.0080), (-0.20, 0.0068), (0.40, 0.0085),
                     (0.85, 0.0115), (1.02, 0.0180), (1.14, 0.0360), (1.22, 0.0680), (1.262, 0.0960), (1.258, 0.0890),
                     (1.18, 0.0380), (1.12, 0.0005)], n_seg=32, mat_slot=0)
        for z0, z1, r in ((-0.06, -0.01, 0.0095), (0.30, 0.36, 0.0098), (0.68, 0.74, 0.0118), (0.98, 1.03, 0.0190)):
            lathe_z(mm, [(z0, 0.0005), (z0, r * 0.9), (z0 + 0.006, r), (z1 - 0.006, r), (z1, r * 0.9), (z1, 0.0005)], n_seg=24, mat_slot=1)
        ring(mm, (0.0, 0.0, 1.262), 0.0960, 0.0040, mat_slot=0, n_u=40, n_v=6, tilt_x=math.pi / 2)
        # crimson silk cords and tassels hanging off two bands
        for z in (0.33, 0.71):
            r = 0.0100 if z < 0.5 else 0.0120
            curve(mm, [(0.0, -r, z - 0.01), (0.0, -0.05, z + 0.01), (0.0, -0.09, z + 0.03)], 0.0022, 2, n=6)
            lathe_y(mm, [(-0.15, 0.0005), (-0.148, 0.008), (-0.12, 0.010), (-0.095, 0.004), (-0.09, 0.0005)], n_seg=12, mat_slot=2,
                    offset=(0.0, 0.0, z + 0.03), flute_amp=0.25, flute_freq=12)
    m = gnat.NativePropMesh()
    part(m, body, rot_x(-0.10), (0.0, 0.0, 0.0))
    slots = [BRASS(), BRASS(art(None, band_script(53, 1, 0.66), (36, 22, 10), (512, 64), relief=-0.4)), SILK("#7a1820")]
    return export("xw_karnay_war_trumpet", m, slots, rec(
        "Karnay War Trumpet (long brass horn for drill and the signal line)", "R", "fist", "tool",
        support=[0.0, 0.03, 0.30, 0.0, 0.05, 0.52], two_hand=True))


def build_naqqara_drum_pair() -> Dict[str, Any]:
    """Two copper kettle drums of a pair on their leather saddle yoke, carried from the fist by the yoke's loop."""
    m = gnat.NativePropMesh()
    for zc, r, dep in ((0.104, 0.100, 0.120), (-0.094, 0.082, 0.100)):
        yc = -0.165
        lathe_y(m, [(-dep, 0.0005), (-dep * 0.95, 0.025), (-dep * 0.72, r * 0.70), (-dep * 0.32, r * 0.95), (0.0, r), (0.004, r * 1.02),
                    (0.006, 0.0005)], n_seg=36, mat_slot=0, offset=(0.0, yc, zc))
        lathe_y(m, [(0.004, 0.0005), (0.004, r * 1.035), (0.010, r * 1.035), (0.012, 0.0005)], n_seg=36, mat_slot=1, offset=(0.0, yc, zc))
        ring(m, (0.0, yc + 0.002, zc), r * 1.035, 0.0040, mat_slot=2, n_u=40, n_v=6)
        lathe_y(m, [(-0.030, r * 0.86), (-0.012, r * 0.97)], n_seg=36, mat_slot=5, offset=(0.0, yc, zc))
        ring(m, (0.0, yc - dep * 0.80, zc), 0.024, 0.0035, mat_slot=3, n_u=16, n_v=6)
        for k in range(12):
            a = k * TAU / 12.0
            seg(m, (math.cos(a) * r * 1.03, yc + 0.004, zc + math.sin(a) * r * 1.03),
                (math.cos(a + 0.26) * 0.026, yc - dep * 0.80, zc + math.sin(a + 0.26) * 0.026), 0.0017, 3, n=5)
    # the yoke: from each drum's outer rim up to the fist; a coupling strap between the inner rims
    curve(m, [(0.0, -0.160, 0.205), (0.0, -0.090, 0.150), (0.0, -0.030, 0.060), (0.0, 0.0, 0.0), (0.0, -0.030, -0.060),
              (0.0, -0.090, -0.135), (0.0, -0.160, -0.178)], 0.0026, 3, n=10, rb=0.014)
    seg(m, (0.0, -0.160, 0.012), (0.0, -0.160, -0.020), 0.006, 3, n=8)
    # the pair of beaters tucked under the coupling strap, lying across the heads
    for x in (0.038, -0.038):
        curve(m, [(x, -0.150, 0.20), (x * 1.1, -0.146, 0.05), (x * 1.1, -0.146, -0.05), (x, -0.142, -0.15)],
              [0.0062, 0.0058, 0.0050, 0.0042], 4, n=8)
        ellip(m, (x, -0.142, -0.156), (0.0085, 0.0085, 0.0110), mat_slot=4, n_seg=10, n_rings=6)
    hang_wrap(m)
    slots = [M("#a8603a", "metal.copper.mantra", 0.30, 0.90, ""), M("#d8c4a0", "hide.leather008", 0.66, 0.0, ""), BRASS(),
             LEATHER("#4a2c1a"), WOOD("#3c2416"),
             BRASS(art(None, band_script(61, 3), (34, 20, 10), (512, 48), relief=-0.4))]
    return export("xw_naqqara_drum_pair", m, slots, rec(
        "Naqqara Kettle-Drum Pair on its Saddle Yoke (carried by hand; beaters tucked)", "L", "fist", "tool",
        hang=[0, 0, 1], hang_clear=hang_clear(m), saddle=True))


def build_scout_report_tube() -> Dict[str, Any]:
    m = gnat.NativePropMesh()
    lathe_y(m, [(-0.150, 0.0005), (-0.150, 0.0250), (0.150, 0.0250), (0.150, 0.0005)], n_seg=28, mat_slot=0)
    for y0, y1 in ((-0.165, -0.115), (0.115, 0.168)):
        lathe_y(m, [(y0, 0.0005), (y0, 0.0255), (y0 + 0.004, 0.0275), (y1 - 0.004, 0.0275), (y1, 0.0255), (y1, 0.0005)], n_seg=28, mat_slot=1)
    lathe_y(m, [(0.168, 0.0005), (0.168, 0.0200), (0.172, 0.0185), (0.173, 0.0005)], n_seg=28, mat_slot=3)
    for y in (-0.135, 0.135):
        ring(m, (0.0, y, -0.031), 0.008, 0.0018, mat_slot=1, n_u=14, n_v=6, tilt_z=math.pi / 2)
    curve(m, [(0.0, -0.137, -0.038), (0.0, -0.06, -0.075), (0.0, 0.06, -0.075), (0.0, 0.137, -0.038)], 0.0025, 2, n=8)
    curve(m, [(0.0, 0.17, 0.0), (0.012, 0.176, 0.018), (0.02, 0.150, 0.03)], 0.0016, 2, n=6)
    ellip(m, (0.021, 0.146, 0.031), (0.010, 0.010, 0.004), mat_slot=4, n_seg=14, n_rings=6)
    slots = [LACQ_BLK(art(None, lambda dm, W, H: (script_column(dm, W * 0.10, 30, H - 30, W * 0.11, 71, 4),
                                                  script_column(dm, W * 0.58, 30, H - 30, W * 0.11, 72, 4)),
                          GILT_RGB, (300, 560), relief=0.2, gloss=0.15)),
             BRASS(), SILK("#7a1820"),
             BRASS(art(None, wheel_mark(0.5, 0.5, 0.42, 5), (40, 26, 12), (256, 256), relief=-0.4)),
             M("#8a1a14", "wax.candle", 0.40, 0.0, "")]
    return export("xw_scout_report_tube", m, slots, rec(
        "Lacquered Message Tube (the mirror line's written report)", "R", "fist", "tool"))


# ==============================================================================
# The war hakim
# ==============================================================================

def build_cautery_iron() -> Dict[str, Any]:
    """A pierced brass brazier pot on a bail, coals alight, two cautery irons heating in it (one by its olive head
    in the coals, its wooden handle out to the side)."""
    m = gnat.NativePropMesh()
    lathe_y(m, [(-0.205, 0.0005), (-0.205, 0.030), (-0.190, 0.054), (-0.130, 0.066), (-0.082, 0.058), (-0.070, 0.060),
                (-0.066, 0.0005)], n_seg=32, mat_slot=0)
    ring(m, (0.0, -0.068, 0.0), 0.061, 0.0040, mat_slot=1, n_u=36, n_v=6)
    for k in range(3):
        a = k * TAU / 3.0 + 0.3
        seg(m, (math.cos(a) * 0.026, -0.203, math.sin(a) * 0.026), (math.cos(a) * 0.036, -0.222, math.sin(a) * 0.036), 0.0055, 1, r2=0.0045, n=8)
    lathe_y(m, [(-0.082, 0.0005), (-0.082, 0.056), (-0.078, 0.0005)], n_seg=28, mat_slot=3)
    rng = random.Random(5)
    for k in range(9):
        a = rng.uniform(0, TAU)
        rr = rng.uniform(0.0, 0.040)
        ellip(m, (math.cos(a) * rr, -0.080, math.sin(a) * rr), (0.011, 0.007, 0.010), mat_slot=3, n_seg=8, n_rings=5)
    curve(m, [(0.0, -0.066, -0.061), (0.0, -0.030, -0.050), (0.0, 0.0, 0.0), (0.0, -0.030, 0.050), (0.0, -0.066, 0.061)], 0.0032, 1, n=8)
    for sx in (1.0, -1.0):
        a = np.array([sx * 0.010, -0.090, 0.012 * sx])
        b = np.array([sx * 0.150, -0.020, 0.030 * sx])
        seg(m, a, b, 0.0034, 2, n=8)
        ellip(m, tuple(a), (0.009, 0.006, 0.006), mat_slot=4, n_seg=10, n_rings=6)
        d = (b - a) / np.linalg.norm(b - a)
        c = b + d * 0.045
        tube(m, [tuple(b - d * 0.005), tuple(b + d * 0.02), tuple(c)], [(0.0075, 0.0075), (0.0085, 0.0085), (0.0070, 0.0070)], mat_slot=5, n_seg=10)
    hang_wrap(m)

    def pierce(dm, W, H):
        for row in range(5):
            for col in range(24):
                x = (col + 0.5 * (row % 2)) * W / 24.0
                y = H * (0.18 + row * 0.15)
                r = H * 0.035
                dm.ellipse([x - r, y - r, x + r, y + r], fill=255)
    slots = [BRASS(art(None, pierce, (18, 10, 6), (512, 200), relief=-0.5)), BRASS(), IRON(),
             M("#c8400e", "metal.iron.pitted", 0.85, 0.0, "", None, 1.0, "#ff4a0a", 0.8), EMBER(), WOOD("#5a3a22")]
    return export("xw_cautery_iron", m, slots, rec(
        "War Hakim's Cautery Irons in a Pierced Brass Brazier Pot", "L", "fist", "tool", hang=[0, 0, 1],
        hang_clear=hang_clear(m), lit=True))


def build_hakim_instrument_roll() -> Dict[str, Any]:
    """A rolled leather instrument roll tied with its thong, the handles of the probes, lancets and forceps out at the top."""
    m = gnat.NativePropMesh()
    lathe_y(m, [(-0.130, 0.0005), (-0.130, 0.030), (-0.124, 0.034), (0.110, 0.034), (0.116, 0.030), (0.116, 0.0005)], n_seg=28, mat_slot=0,
            flute_amp=0.03, flute_freq=5)
    # the outer flap's edge, spiralling
    curve(m, [(0.034 * math.cos(a), -0.124 + 0.234 * (a / TAU), 0.034 * math.sin(a)) for a in np.linspace(0.2, 0.2 + TAU * 0.92, 9)],
          0.0030, 0, n=6, sub=4)
    for y in (-0.05, 0.05):
        ring(m, (0.0, y, 0.0), 0.0355, 0.0028, mat_slot=1, n_u=28, n_v=6)
    curve(m, [(0.0, 0.05, 0.036), (0.0, 0.03, 0.050), (0.006, -0.010, 0.056), (0.010, -0.040, 0.050)], 0.0022, 1, n=6)
    rng = random.Random(9)
    for k in range(7):
        a = k * TAU / 7.0
        x, z = math.cos(a) * 0.018, math.sin(a) * 0.018
        h = 0.150 + rng.uniform(-0.01, 0.025)
        seg(m, (x, 0.10, z), (x * 1.1, h, z * 1.1), 0.0034, 2 if k % 2 else 3, n=8)
        if k % 3 == 0:
            ellip(m, (x * 1.1, h + 0.004, z * 1.1), (0.0055, 0.0065, 0.0055), mat_slot=2, n_seg=8, n_rings=5)
        elif k % 3 == 1:
            ring(m, (x * 1.1, h + 0.008, z * 1.1), 0.007, 0.0016, mat_slot=3, n_u=12, n_v=5, tilt_z=math.pi / 2)
    slots = [LEATHER("#7a5232", art(None, wheel_mark(0.25, 0.5, 0.26, 5), (44, 26, 14), (420, 470), relief=-0.35)),
             LEATHER("#3a2414"), BRASS(), STEEL()]
    return export("xw_hakim_instrument_roll", m, slots, rec("War Hakim's Leather Instrument Roll", "R", "fist", "tool"))


def build_patrol_lantern() -> Dict[str, Any]:
    """A pierced brass lantern: a pierced dome, eight brass ribs (the wheel's spokes) over horn panes lit from within."""
    m = gnat.NativePropMesh()
    lathe_y(m, [(-0.262, 0.0005), (-0.262, 0.036), (-0.255, 0.050), (-0.238, 0.056), (-0.226, 0.056), (-0.222, 0.0005)], n_seg=32, mat_slot=0)
    lathe_y(m, [(-0.224, 0.0005), (-0.224, 0.0485), (-0.108, 0.0485), (-0.108, 0.0005)], n_seg=32, mat_slot=2)
    for k in range(8):
        a = k * TAU / 8.0
        seg(m, (math.cos(a) * 0.051, -0.226, math.sin(a) * 0.051), (math.cos(a) * 0.051, -0.106, math.sin(a) * 0.051), 0.0042, 0, n=6)
    lathe_y(m, [(-0.112, 0.0005), (-0.112, 0.057), (-0.104, 0.058), (-0.080, 0.046), (-0.058, 0.026), (-0.046, 0.012), (-0.040, 0.0005)],
            n_seg=32, mat_slot=1)
    lathe_y(m, [(-0.044, 0.0005), (-0.044, 0.008), (-0.030, 0.006), (-0.026, 0.0005)], n_seg=14, mat_slot=0)
    ring(m, (0.0, -0.014, 0.0), 0.013, 0.0030, mat_slot=0, n_u=16, n_v=6, tilt_z=math.pi / 2)
    hang_wrap(m)

    def pierce(dm, W, H):
        for row in range(4):
            n = 28 - row * 6
            for col in range(n):
                x = (col + 0.5 * (row % 2)) * W / n
                y = H * (0.82 - row * 0.19)
                r = H * (0.045 - row * 0.006)
                dm.polygon([(x, y - r * 1.6), (x + r, y), (x, y + r * 1.6), (x - r, y)], fill=255)
    slots = [BRASS(), BRASS(art(None, pierce, (14, 8, 4), (512, 160), relief=-0.5)),
             M("#c88a48", "bone.horn", 0.30, 0.0, "", None, 1.0, "#ff9a3a", 0.55)]
    return export("xw_patrol_lantern", m, slots, rec(
        "Pierced Brass Patrol Lantern (eight ribs, horn panes)", "L", "fist", "tool", hang=[0, 0, 1],
        hang_clear=hang_clear(m), lit=True))


BUILDERS: Dict[str, Callable[[], Dict[str, Any]]] = {
    "xw_powder_flask": build_powder_flask,
    "xw_match_cord_coil": build_match_cord_coil,
    "xw_gun_rammer_sponge": build_gun_rammer_sponge,
    "xw_linstock": build_linstock,
    "xw_march_lance": build_march_lance,
    "xw_bulwark_bill": build_bulwark_bill,
    "xw_caltrop_bag": build_caltrop_bag,
    "xw_watch_rattle": build_watch_rattle,
    "xw_signal_flag_pair": build_signal_flag_pair,
    "xw_karnay_war_trumpet": build_karnay_war_trumpet,
    "xw_naqqara_drum_pair": build_naqqara_drum_pair,
    "xw_scout_report_tube": build_scout_report_tube,
    "xw_cautery_iron": build_cautery_iron,
    "xw_hakim_instrument_roll": build_hakim_instrument_roll,
    "xw_patrol_lantern": build_patrol_lantern,
}


# ==============================================================================
# Activity bindings (both activities.json twins). The sims' ctx.role is the waypoint's role or the person's TIER, so
# `by_role` keyed by tier is the per-tier binding. `strongwall_gunner`, `march_rider`, `march_watchman` and
# `war_hakim` are the scope's new tiers (3.1); their bindings wait in place until the fits land.
# Each row: (activity, tier, prop dict, clips or None).
# ==============================================================================

BINDINGS: List[Tuple[str, str, Dict[str, Any], Optional[List[str]]]] = [
    # the hired musketeers (brief: the flask and the match cord)
    ("DRILL", "hired_musketeer", {"R": "xw_powder_flask", "L": "xw_match_cord_coil"}, ["reload", "ual_pistol_reload"]),
    ("GUARD", "hired_musketeer", {"L": "xw_match_cord_coil"}, ["ual_arms_folded", "combat_idle"]),
    ("MEND_ARMS", "hired_musketeer", {"R": "xw_powder_flask"}, ["craft_bench", "ual_repair"]),
    # the gunners
    ("DRILL", "strongwall_gunner", {"R": "xw_gun_rammer_sponge", "both": True}, ["spear_thrust", "guard_spear_rest"]),
    ("GUARD", "strongwall_gunner", {"R": "xw_linstock", "both": True}, ["guard_spear_rest"]),
    ("MEND_ARMS", "strongwall_gunner", {"R": "xw_gun_rammer_sponge", "both": True}, ["ual_repair"]),
    # the Wardens of the Caves of Ice (brief: the bill)
    ("GUARD", "icewarden", {"R": "xw_bulwark_bill", "both": True}, ["guard_spear_rest"]),
    ("DRILL", "icewarden", {"R": "xw_bulwark_bill", "both": True}, ["spear_thrust", "guard_spear_rest"]),
    # the horse archers (brief: the drums); the bow on the butts
    ("DRILL", "xnn_kaman_horse_archer", {"L": "xw_naqqara_drum_pair"}, ["txalaparta_play", "walk_carry"]),
    ("CHASE_RAID", "xnn_kaman_horse_archer", {"L": "xw_naqqara_drum_pair"}, ["walk_carry"]),
    ("ARCHERY", "xnn_kaman_horse_archer", {"L": "msh_xanadu_composite_bow", "R": "arrow"}, ["bow_draw", "bow_shot", "bow_scan"]),
    # the March's riders
    ("PATROL", "march_rider", {"R": "xw_march_lance"}, ["spear_walk"]),
    ("CHASE_RAID", "march_rider", {"R": "xw_march_lance"}, ["spear_walk", "spear_thrust"]),
    ("SIGNAL", "march_rider", {"R": "xw_scout_report_tube"}, ["ual_interact", "ual_talk"]),
    # the posts' watchmen
    ("PATROL", "march_watchman", {"L": "xw_patrol_lantern"}, ["ual_lantern"]),
    ("GUARD", "march_watchman", {"R": "xw_watch_rattle"}, ["ual_arms_folded", "wave_big"]),
    ("SIGNAL", "march_watchman", {"R": "xw_signal_flag_pair", "L": "xw_signal_flag_pair"}, ["cflit_semaphore_wave", "wave_big"]),
    # the garrison infantry
    ("PATROL", "askari", {"L": "xw_patrol_lantern"}, ["ual_lantern"]),
    ("GUARD", "askari", {"L": "xw_caltrop_bag"}, ["ual_arms_folded"]),
    ("SIGNAL", "askari", {"R": "xw_karnay_war_trumpet", "both": True}, ["wave_big"]),
    ("DRILL", "askari", {"R": "xw_karnay_war_trumpet", "both": True}, ["wave_big"]),
    # the war hakim, and the White Lily's lay brothers who serve as one
    ("FIELD_TREAT", "war_hakim", {"R": "xw_hakim_instrument_roll", "L": "xw_cautery_iron"}, ["kneel", "ual_repair"]),
    ("FIELD_TREAT", "monk_white_lily", {"R": "xw_hakim_instrument_roll", "L": "xw_cautery_iron"}, ["kneel", "ual_repair"]),
]

# Minimal entries for keys still absent when this runs (the raids builder writes the full definitions; never overwritten).
NEW_ACTIVITIES: Dict[str, Dict[str, Any]] = {
    "SIGNAL": {"clips": ["zeijani_skylight_mirror_signal", "cflit_semaphore_wave"], "about": "signalling to a far post: mirrors, flags, a horn",
               "gap": "tilting a hand mirror to flash a relay"},
    "CHASE_RAID": {"clips": ["walk_carry", "spear_walk"], "about": "riding out after a raid to take back the stock (the Violet Storm's one licensed sortie; the March's riders)",
                   "gap": "a mounted chase"},
    "FIELD_TREAT": {"clips": ["kneel", "ual_repair"], "about": "treating the wounded where they fell: binding, cautery, a dose",
                    "gap": "kneeling over a casualty, cauterising"},
    "MEND_ARMS": {"clips": ["craft_bench", "ual_repair"], "about": "mending and keeping arms: blades, locks, priming gear",
                  "gap": "working a gun lock at a bench"},
    "ARCHERY": {"clips": ["bow_draw", "bow_shot", "bow_scan"], "about": "shooting at the butts or on watch with a bow"},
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
        made = [aid for aid in NEW_ACTIVITIES if aid not in A]
        for aid in made:
            A[aid] = json.loads(json.dumps(NEW_ACTIVITIES[aid]))
        for aid, tier, prop, clips in BINDINGS:
            e = A.get(aid)
            if e is None:
                e = A[aid] = {"clips": list(clips or ["ual_arms_folded"]), "about": aid.lower().replace("_", " ")}
                made.append(aid)
            assert "alias" not in e, f"{aid} is an alias: bind its target"
            br = e.setdefault("by_role", {})
            o: Dict[str, Any] = {"prop": dict(prop)}
            if clips:
                o["clips"] = list(clips)
            br[tier] = o
        path.write_text(_dump_like(data, raw), encoding="utf-8", newline="\n")
        print(f"[bind] {path.relative_to(REPO)}: {len(BINDINGS)} by_role bindings; created {made or 'none'}")


# ==============================================================================

def build_all(only: Optional[List[str]] = None) -> List[Dict[str, Any]]:
    out: List[Dict[str, Any]] = []
    for pid, fn in BUILDERS.items():
        if only and pid not in only:
            continue
        out.append(fn())
        print(f"  built {pid}")
    return out


def main() -> None:
    args = sys.argv[1:]
    only = [a for a in args if a.startswith("xw_")]
    t0 = time.perf_counter()
    if "--register-only" in args:
        man = json.loads(MANIFEST_OUT.read_text(encoding="utf-8"))
        register_props(man["props"])
        bind_activities()
        return
    assert list(BUILDERS) == ALL_IDS
    props = build_all(only or None)
    for r in props:
        gp = OUT_PROPS_DIR / f"{r['id']}.glb"
        assert gp.is_file() and gp.stat().st_size > 1024, gp
        pdn.assert_glb_100pct_pbr(gp)
    if not only:
        man = {"module": "xanadu_war_props", "culture": "xanadu", "prop_count": len(props),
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
