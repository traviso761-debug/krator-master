#!/usr/bin/env python3
"""
godot/tools/build_yuni_flamboyant.py -- `yuni-flamboyant`: the Flamboyant modular components for the Yuni city
(openworld/PLAN-YUNI-CITY.md section 9: the colourful, flamboyant Gaudi-inspired parts thrown in with the modular and
original Yuni sets).

A part library, then houses assembled from it. Every part is a function on a house's Shell, so the same parts recombine
on any frame; each house records its parts in meta 'flamboyant' ({frame, colour, parts}) and the whole library is
written to godot/data/yuni/flamboyant_parts.json (slot -> parts, colour sets) for the YMOD form `flamboyant` to read.

  Frames      bone   bone-columned loggia, knuckled piers at the corners, a scalloped canopy
              wave   an undulating crown along the parapet and wave-edged canopies
  Parts       crown.wave, crown.scallop, roof.dragon (a ridge of glazed scales and a spine of orbs),
              chimney.mushroom, chimney.twist, pinnacle.bulb, loggia.bone, canopy.wave, surround.oval (window
              surrounds), panel.trencadis, bench.serpent, gate.parabola, pier.knuckle
  Colour sets sea, fire, orchard, night, sugar (tile, tile2, glazed, painted iron, accent, the render colour)

Houses: cottages, two-storey houses, a tower house, a corner shop, a mushroom villa, a kiosk, a gate pavilion and a
serpent-bench court. Trencadis is the library's broken-tile set re-tinted per colour set (the shader version is owed).

Run:  python godot/tools/build_yuni_flamboyant.py [--dry]
"""
from __future__ import annotations

import json
import math
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import _native_building_kit as K  # noqa: E402
from _yuni_city_common import COLOUR_SETS, PI, Opening, cp, rot_x, rot_y, rot_z, sconce, yst  # noqa: E402

PACK = "yuni-flamboyant"
SRC = "section 9 (the Flamboyant form)"
ROOT = Path(__file__).resolve().parents[2]
PARTS_JSON = ROOT / "godot" / "data" / "yuni" / "flamboyant_parts.json"
FL_STYLE = dict(cornice=False, ornament="", batter=0.0, wall_t=0.4, parapet_h=0.4, window=(1.1, 1.5, 0.9, False))


def fl_piece(key, name, venue, colour, frame, types=None, wealth=0.75):
    p = cp(key, venue, name, "flamboyant", types or [venue, "flamboyant"], wealth, SRC, roles=("*",), colour=colour,
           st=yst(**FL_STYLE))
    p.add_mat("wall", p.mats["fwall"])
    p.add_mat("trim", p.mats["accent"])
    p.add_mat("plinth", p.mats["tile2"])
    p.meta["flamboyant"] = {"frame": frame, "colour": colour, "parts": []}
    return p


def used(p, part):
    p.meta["flamboyant"]["parts"].append(part)


def _clear(u, us, gap):
    return all(abs(u - v) > gap for v in us)


# ----------------------------------------------------------------------------------------------------------------------
# parts
# ----------------------------------------------------------------------------------------------------------------------
def crown_wave(p, sh, amp=0.7, period=3.2, sides=("front", "back", "left", "right")):
    """An undulating crown on the parapet: tile slabs rising and falling, glazed orbs at the crests."""
    used(p, "crown.wave")
    top = sh.top + p.style.parapet_h
    runs = {"front": ((sh.ox0, sh.oz1), (sh.ox1, sh.oz1)), "back": ((sh.ox1, sh.oz0), (sh.ox0, sh.oz0)),
            "left": ((sh.ox0, sh.oz0), (sh.ox0, sh.oz1)), "right": ((sh.ox1, sh.oz1), (sh.ox1, sh.oz0))}
    for side in sides:
        (ax, az), (bx, bz) = runs[side]
        L = math.hypot(bx - ax, bz - az)
        n = max(4, int(L / 0.5))
        for k in range(n):
            t = (k + 0.5) / n
            x, z = ax + (bx - ax) * t, az + (bz - az) * t
            h = 0.25 + amp * (0.5 + 0.5 * math.sin(2 * PI * t * L / period))
            ry = math.atan2(-(bz - az), bx - ax)
            p.box("tile" if k % 2 else "tile2", (x, top + h / 2, z), (L / n + 0.01, h, p.style.wall_t), ry=ry, collide=False)
            if k % max(1, int(period / (L / n))) == 0 and h > 0.5 + amp * 0.4:
                p.sphere("accent", (x, top + h + 0.18, z), 0.2, n=10)


def crown_scallop(p, sh, r=0.45):
    """A scalloped crown: half-discs along the front parapet."""
    used(p, "crown.scallop")
    top = sh.top + p.style.parapet_h
    n = max(3, int((sh.ox1 - sh.ox0) / (2 * r)))
    for k in range(n):
        x = sh.ox0 + (k + 0.5) * (sh.ox1 - sh.ox0) / n
        p.mb.add_cylinder("tile" if k % 2 else "tile2", r, r, p.style.wall_t, n_seg=14, center=(x, top, sh.oz1 - p.style.wall_t / 2),
                          rot=rot_x(PI / 2))


def roof_dragon(p, sh, zc=None, depth=None, x0=None, x1=None, step=0.42):
    """The dragon's back (Casa Batllo's roof): one long arched body running across the roof along x, rising to a hump
    and dipping to tail and head, its whole skin laid in overlapping glazed scales that shade from tile2 at the tail
    through tile to the glaze at the head, a ridge of round accent tiles along the spine and a bulb tower at the tail."""
    used(p, "roof.dragon")
    y = sh.top
    x0 = sh.ox0 + 0.7 if x0 is None else x0
    x1 = sh.ox1 - 0.7 if x1 is None else x1
    zc = (sh.oz0 + sh.oz1) / 2 + (sh.oz1 - sh.oz0) * 0.22 if zc is None else zc
    d0 = (sh.oz1 - sh.oz0) * 0.21 if depth is None else depth / 2
    L = x1 - x0

    def hump(t):  # height of the back: low tail, hump past the middle, a lifted head
        return 0.45 + 2.3 * math.sin(PI * min(1.0, t / 0.62) * 0.5) ** 1.4 * (1.0 if t <= 0.62 else 1.0 - 0.55 * ((t - 0.62) / 0.38) ** 1.6)

    def half(t):  # half depth of the body across z
        return d0 * (0.62 + 0.38 * math.sin(PI * t))

    def S(t, a):
        return np.array([x0 + L * t, y + hump(t) * math.sin(a), zc + half(t) * math.cos(a)], np.float64)

    # the body: a closed arched skin (no collision: a roof ornament)
    nt, na = 28, 14
    for i in range(nt):
        t0, t1 = i / nt, (i + 1) / nt
        for j in range(na):
            a0, a1 = PI * j / na, PI * (j + 1) / na
            p.quad("tile2", [tuple(S(t0, a0)), tuple(S(t1, a0)), tuple(S(t1, a1)), tuple(S(t0, a1))])
    for t in (0.0, 1.0):
        c = (x0 + L * t, y, zc)
        for j in range(na):
            a0, a1 = PI * j / na, PI * (j + 1) / na
            p.quad("tile2", [c, tuple(S(t, a0)), tuple(S(t, a1)), c])

    # the scales: rows along the body, each row round the arch, staggered, each tipped so its lower edge stands proud
    rows = int(L / step)
    for i in range(rows + 1):
        t = i / rows
        arc = PI * 0.5 * (hump(t) + half(t))  # rough half-ellipse arc length
        n_a = max(4, int(arc / step))
        off = 0.5 if i % 2 else 0.0
        for j in range(n_a):
            a = PI * (j + 0.5 + off * 0.5) / (n_a + 0.5)
            if a >= PI:
                continue
            P = S(t, a)
            dt, da = 1e-3, 1e-3
            Tt = S(min(1, t + dt), a) - S(max(0, t - dt), a)
            Ta = S(t, a + da) - S(t, a - da)
            Tt /= np.linalg.norm(Tt)
            Ta /= np.linalg.norm(Ta)
            N = np.cross(Ta, Tt)
            if N[1] < 0:
                N = -N
            N /= np.linalg.norm(N)
            Ta = np.cross(Tt, N)
            tip = 0.22  # shingle tilt about the row axis
            Nb = N * math.cos(tip) + Ta * math.sin(tip)
            Tb = np.cross(Tt, Nb)
            R = np.stack([Tt, Nb, Tb], axis=1).astype(np.float32)
            h = (i * 73856093 ^ j * 19349663) % 97
            role = "accent" if h < 8 else ("tile2" if t + (h % 13 - 6) * 0.03 < 0.38 else ("tile" if t + (h % 11 - 5) * 0.03 < 0.74 else "glassy"))
            p.box(role, tuple(P + N * 0.05), (step * 1.08, 0.05, step * 1.12), rot=R, collide=False, chamfer=True)

    # the spine: round ridge tiles along the top of the back, a knob at every third
    for i in range(rows * 2 + 1):
        t = i / (rows * 2)
        c = S(t, PI / 2) + np.array([0, 0.12, 0])
        p.sphere("accent", tuple(c), 0.2, scale=(1.3, 0.9, 0.9), n=10)
        if i % 3 == 0:
            p.sphere("glassy", tuple(c + np.array([0, 0.2, 0])), 0.13, n=8)
    # the tower at the tail, with its bulb
    pinnacle_bulb(p, x0 - 0.1, y, zc - half(0) - 0.5, h=3.2)


def chimney_mushroom(p, x, y, z, h=1.8):
    used(p, "chimney.mushroom")
    with p.fitting("mushroom chimney"):
        p.lathe("fwall", [(0.0, 0.0), (0.34, 0.0), (0.26, h * 0.5), (0.3, h * 0.85), (0.0, h * 0.86)], x, y, z, n=14)
        p.sphere("tile", (x, y + h, z), 0.55, scale=(1.0, 0.55, 1.0), n=14)
        for k in range(6):
            a = k / 6 * 2 * PI
            p.sphere("accent", (x + math.cos(a) * 0.36, y + h + 0.18, z + math.sin(a) * 0.36), 0.08, n=6)


def chimney_twist(p, x, y, z, h=2.0):
    used(p, "chimney.twist")
    with p.fitting("twist chimney"):
        p.cyl("fwall", x, y, z, 0.26, h, n=10)
        for k in range(10):
            a = k * 0.7
            p.box("tile2", (x + math.cos(a) * 0.24, y + 0.1 + k * h / 10, z + math.sin(a) * 0.24), (0.14, h / 10 + 0.02, 0.14),
                  ry=-a, collide=False)
        p.lathe("tile", [(0.0, 0.0), (0.38, 0.0), (0.18, 0.45), (0.0, 0.6)], x, y + h, z, n=12)


def pinnacle_bulb(p, x, y, z, h=2.6):
    used(p, "pinnacle.bulb")
    p.lathe("tile", [(0.0, 0.0), (0.45, 0.0), (0.38, h * 0.3), (0.52, h * 0.5), (0.3, h * 0.72), (0.08, h * 0.95), (0.0, h)],
            x, y, z, n=16)
    p.sphere("accent", (x, y + h + 0.16, z), 0.2, n=10)


def pier_knuckle(p, x, z, y0, h, r=0.32, role="fwall"):
    """A bone pier: a shaft that swells at knuckles."""
    used(p, "pier.knuckle")
    prof, n = [(0.0, 0.0)], 4
    for k in range(n + 1):
        yy = k * h / n
        prof.append((r * (1.35 if k % 2 == 0 else 0.85), yy))
    prof.append((0.0, h))
    p.lathe(role, prof, x, y0, z, n=14)


def loggia_bone(p, sh, depth=2.4, door_us=(0.0,)):
    """A loggia of bone columns along the front, carrying a tiled canopy at the first floor line (no walking on it)."""
    used(p, "loggia.bone")
    y0 = sh.floors[0]
    yh = (sh.floors[1] if len(sh.floors) > 1 else sh.top) - 0.25
    z = sh.oz1 + depth
    n = max(3, int((sh.ox1 - sh.ox0) / 2.4))
    xs = [sh.ox0 + 0.4 + k * (sh.ox1 - sh.ox0 - 0.8) / n for k in range(n + 1)]
    for x in xs:
        if not _clear(x, door_us, 0.9):
            continue
        pier_knuckle(p, x, z, 0.0, yh, r=0.2, role="accent")
    canopy_wave(p, sh.ox0, sh.oz1, sh.ox1, z + 0.4, yh)
    p.box("tile2", ((sh.ox0 + sh.ox1) / 2, 0.06, sh.oz1 + depth / 2 + 0.2), (sh.ox1 - sh.ox0, 0.12, depth + 0.4), collide=False)


def canopy_wave(p, x0, z0, x1, z1, y, t=0.2):
    used(p, "canopy.wave")
    p.box("slab", ((x0 + x1) / 2, y + t / 2, (z0 + z1) / 2), (x1 - x0, t, z1 - z0))
    n = max(4, int((x1 - x0) / 0.6))
    for k in range(n):
        x = x0 + (k + 0.5) * (x1 - x0) / n
        h = 0.2 + 0.25 * (0.5 + 0.5 * math.sin(k * 1.1))
        p.box("tile" if k % 2 else "tile2", (x, y + t + h / 2, z1 - 0.1), ((x1 - x0) / n + 0.01, h, 0.2), collide=False)


def surround_oval(p, x, y, z, w=1.1, h=1.5, face="+z"):
    """An oval glazed surround round a window (its centre at x, y, z on the face plane)."""
    used(p, "surround.oval")
    yaw = {"+z": 0.0, "-z": PI, "+x": PI / 2, "-x": -PI / 2}[face]
    S = np.diag([w / 2 + 0.15, h / 2 + 0.2, 1.0]).astype(np.float32)
    p.mb.add_torus("tile", 1.0, 0.1, n_maj=24, n_min=6, rot=rot_y(yaw) @ S @ rot_x(PI / 2), offset=(x, y, z))


def panel_trencadis(p, x, y, z, w, h, face="+z", role="tile2"):
    used(p, "panel.trencadis")
    nx, nz = {"+z": (0, 1), "-z": (0, -1), "+x": (1, 0), "-x": (-1, 0)}[face]
    p.box(role, (x + nx * 0.03, y, z + nz * 0.03), (w if nz else 0.06, h, 0.06 if nz else w), collide=False)


def bench_serpent(p, cx, cz, length=10.0, amp=1.0, n=22, y=None):
    """The serpent bench: a sinuous tiled seat with a rolled back, wound along a sine."""
    used(p, "bench.serpent")
    y = p.y0 if y is None else y
    with p.fitting("serpent bench"):
        for k in range(n):
            t0, t1 = k / n, (k + 1) / n
            xa, xb = cx - length / 2 + length * t0, cx - length / 2 + length * t1
            za, zb = cz + amp * math.sin(t0 * 2 * PI * 1.5), cz + amp * math.sin(t1 * 2 * PI * 1.5)
            mx, mz = (xa + xb) / 2, (za + zb) / 2
            L = math.hypot(xb - xa, zb - za) + 0.04
            ry = math.atan2(-(zb - za), xb - xa)
            nxv, nzv = -math.sin(-ry), -math.cos(-ry)
            role = ("tile", "tile2", "accent")[k % 3]
            p.box(role, (mx, y + 0.22, mz), (L, 0.44, 0.5), ry=ry)
            p.box(role, (mx + nxv * 0.28, y + 0.6, mz + nzv * 0.28), (L, 0.5, 0.16), ry=ry)


def gate_parabola(p, x, z, w=3.0, h=4.2, t=0.5):
    """A parabolic arch gate of glazed tile."""
    used(p, "gate.parabola")
    n = 14
    base = 0.6
    for s_ in (-1, 1):
        p.box("accent", (x + s_ * w / 2, base / 2, z), (t * 1.5, base, t * 1.5))
    for k in range(n):
        a0, a1 = -1 + 2 * k / n, -1 + 2 * (k + 1) / n
        xa, xb = x + a0 * w / 2, x + a1 * w / 2
        ya, yb = h * (1 - a0 * a0), h * (1 - a1 * a1)
        mx, my = (xa + xb) / 2, (ya + yb) / 2 + base
        L = math.hypot(xb - xa, yb - ya) + 0.06
        ang = math.atan2(yb - ya, xb - xa)
        p.box("tile" if k % 2 else "tile2", (mx, my, z), (L, t, t), rot=rot_z(ang), collide=k in (0, n - 1))


# ----------------------------------------------------------------------------------------------------------------------
# houses
# ----------------------------------------------------------------------------------------------------------------------
def house_shell(p, w, d, storeys, door_u=0.0, win_us=(), stair=None, shop=False):
    front = [Opening(door_u, kind="door", w=1.6 if shop else 1.1, h=2.5, style="banded")]
    for u in win_us:
        front.append(Opening(u, kind="window", w=1.1 if not shop else 2.0, h=1.5, sill=0.9))
    sh = K.build_shell(p, w, d, storeys=storeys, roof="flat", front=front, stair=stair, windows=True, room_name="hall")
    for u in win_us:
        surround_oval(p, u, sh.floors[0] + 0.9 + 0.75, sh.oz1 + 0.04, w=1.1 if not shop else 2.0)
    return sh


def furnish_house(p, sh, beds=True):
    y0 = sh.floors[0]
    p.table(sh.x0 + 2.2, sh.z0 + 1.6, 1.8, 0.9)
    p.bench(sh.x0 + 2.2, sh.z0 + 2.4, 1.8)
    p.hearth(sh.x0 + 0.8, (sh.z0 + sh.z1) / 2)
    p.rug((sh.x0 + sh.x1) / 2 - 1.0, (sh.z0 + sh.z1) / 2 + 0.6, 2.4, 1.6)
    if len(sh.floors) > 1 and beds:
        with p.level(sh.floors[1]):
            p.bed(sh.x0 + 1.3, sh.z0 + 1.2)
            p.chest(sh.x0 + 2.8, sh.z0 + 0.6)
            p.rug(sh.x0 + 2.4, sh.z0 + 2.6, 2.0, 1.4)
    elif beds:
        p.bed(sh.x0 + 1.3, sh.z1 - 1.3, ry=PI)
    sconce(p, (sh.x0 + sh.x1) / 2, y0 + 2.4, sh.z0, "+z", kind="brass")


def fl_bone_cottage():
    p = fl_piece("fl_bone_cottage", "Flamboyant cottage (bone frame, sea)", "house", "sea", "bone", types=["house", "flamboyant"])
    sh = house_shell(p, 10.0, 8.0, 1, door_u=-1.6, win_us=(1.8,))
    loggia_bone(p, sh, depth=2.0, door_us=(-1.6,))
    crown_scallop(p, sh)
    chimney_mushroom(p, sh.ox1 - 1.2, sh.top, sh.oz0 + 1.2)
    furnish_house(p, sh)
    return p


def fl_wave_cottage():
    p = fl_piece("fl_wave_cottage", "Flamboyant cottage (wave frame, fire)", "house", "fire", "wave", types=["house", "flamboyant"])
    sh = house_shell(p, 10.0, 8.0, 1, door_u=0.0, win_us=(-2.8, 2.8))
    crown_wave(p, sh)
    canopy_wave(p, -1.4, sh.oz1, 1.4, sh.oz1 + 1.2, sh.floors[0] + 2.9)
    for s in (-1, 1):
        pier_knuckle(p, s * 1.2, sh.oz1 + 1.0, 0.0, sh.floors[0] + 2.9, r=0.13, role="accent")
    chimney_twist(p, sh.ox0 + 1.2, sh.top, sh.oz0 + 1.2)
    furnish_house(p, sh)
    return p


def fl_bone_house():
    p = fl_piece("fl_bone_house", "Flamboyant house (bone frame, orchard)", "house", "orchard", "bone", types=["house", "flamboyant"])
    sh = house_shell(p, 12.0, 10.0, 2, door_u=0.0, win_us=(-3.4, 3.4), stair={"x": 4.0, "z": -4.0, "dir": "+z", "w": 1.0})
    loggia_bone(p, sh, depth=2.4, door_us=(0.0,))
    crown_scallop(p, sh)
    for (x, z) in ((sh.ox0, sh.oz1), (sh.ox1, sh.oz1)):
        pinnacle_bulb(p, x, sh.top + p.style.parapet_h, z)
    chimney_mushroom(p, sh.ox1 - 1.4, sh.top, sh.oz0 + 1.4)
    furnish_house(p, sh)
    return p


def fl_wave_house():
    p = fl_piece("fl_wave_house", "Flamboyant house (wave frame, night)", "house", "night", "wave", types=["house", "flamboyant"])
    sh = house_shell(p, 12.0, 10.0, 2, door_u=-2.0, win_us=(1.0, 3.6), stair={"x": 4.0, "z": -4.0, "dir": "+z", "w": 1.0})
    crown_wave(p, sh, amp=0.9)
    canopy_wave(p, -3.4, sh.oz1, -0.6, sh.oz1 + 1.4, sh.floors[0] + 2.9)
    for x in (-3.2, -0.8):
        pier_knuckle(p, x, sh.oz1 + 1.2, 0.0, sh.floors[0] + 2.9, r=0.13, role="accent")
    for k in range(3):
        panel_trencadis(p, -4.6 + k * 4.6, sh.floors[1] + 0.4, sh.oz1, 1.2, 0.5, role="tile")
    chimney_twist(p, sh.ox0 + 1.4, sh.top, sh.oz0 + 1.4, h=2.4)
    chimney_twist(p, sh.ox1 - 1.4, sh.top, sh.oz0 + 1.4, h=2.0)
    furnish_house(p, sh)
    return p


def fl_dragon_house():
    p = fl_piece("fl_dragon_house", "Flamboyant house with the dragon roof (sea)", "house", "sea", "wave",
                 types=["house", "flamboyant"], wealth=0.85)
    sh = house_shell(p, 12.0, 11.0, 2, door_u=0.0, win_us=(-3.6, 3.6), stair={"x": 4.0, "z": -4.4, "dir": "+z", "w": 1.0})
    roof_dragon(p, sh)
    canopy_wave(p, -1.6, sh.oz1, 1.6, sh.oz1 + 1.4, sh.floors[0] + 2.9)
    for s in (-1, 1):
        pier_knuckle(p, s * 1.4, sh.oz1 + 1.2, 0.0, sh.floors[0] + 2.9, r=0.14, role="accent")
    chimney_mushroom(p, sh.ox0 + 1.2, sh.top, sh.oz1 - 1.2, h=1.6)
    furnish_house(p, sh)
    return p


def fl_bone_tower_house():
    p = fl_piece("fl_bone_tower_house", "Flamboyant tower house (bone frame, fire)", "house", "fire", "bone",
                 types=["house", "flamboyant", "tower"], wealth=0.85)
    sh = house_shell(p, 9.0, 9.0, 3, door_u=-1.6, win_us=(1.8,), stair={"x": 1.0, "z": -3.6, "dir": "+z", "w": 0.95})
    for (x, z) in ((sh.ox0, sh.oz0), (sh.ox1, sh.oz0), (sh.ox0, sh.oz1), (sh.ox1, sh.oz1)):
        pier_knuckle(p, x, z, 0.0, sh.top, r=0.36)
        pinnacle_bulb(p, x, sh.top, z, h=2.2)
    crown_wave(p, sh, amp=0.5, period=2.4)
    p.lathe("tile", [(0.0, 0.0), (2.2, 0.0), (2.3, 1.2), (1.6, 2.6), (0.6, 3.4), (0.0, 3.5)], 0.0, sh.top + p.style.parapet_h, 0.0, n=24)
    p.sphere("accent", (0.0, sh.top + p.style.parapet_h + 3.7, 0.0), 0.3, n=12)
    furnish_house(p, sh)
    return p


def fl_wave_corner_shop():
    p = fl_piece("fl_wave_corner_shop", "Flamboyant corner shop (wave frame, sea)", "shop", "sea", "wave",
                 types=["shop", "house", "flamboyant"])
    sh = house_shell(p, 12.0, 10.0, 2, door_u=-2.6, win_us=(1.6,), shop=True, stair={"x": 4.0, "z": -4.0, "dir": "+z", "w": 1.0})
    crown_wave(p, sh, amp=0.8)
    p.awning(sh.ox0 + 0.3, sh.oz1, sh.ox1 - 0.3, sh.oz1 + 1.8, sh.floors[0] + 2.6, sh.floors[0] + 3.2, role="stripe")
    for x in (sh.ox0 + 0.6, sh.ox1 - 0.6):
        pier_knuckle(p, x, sh.oz1 + 1.6, 0.0, sh.floors[0] + 2.6, r=0.12, role="accent")
    y0 = sh.floors[0]
    p.counter(0.6, 0.8, 4.0, 0.7)
    p.shelves(0.0, sh.z0 + 0.35, 5.0, 0.5, 2.2, goods="jars")
    with p.level(sh.floors[1]):
        p.bed(sh.x0 + 1.3, sh.z0 + 1.2)
        p.chest(sh.x0 + 2.8, sh.z0 + 0.6)
    sconce(p, -3.0, y0 + 2.4, sh.z0, "+z", kind="brass")
    return p


def fl_mushroom_villa():
    p = fl_piece("fl_mushroom_villa", "Flamboyant villa of the mushroom chimneys (bone frame, orchard)", "house", "orchard", "bone",
                 types=["house", "flamboyant", "villa"], wealth=0.92)
    sh = house_shell(p, 18.0, 12.0, 2, door_u=0.0, win_us=(-5.6, -3.0, 3.0, 5.6), stair={"x": 7.0, "z": -5.0, "dir": "+z", "w": 1.1})
    loggia_bone(p, sh, depth=2.8, door_us=(0.0,))
    crown_wave(p, sh, amp=0.6, period=4.0)
    for k, (x, z) in enumerate(((-6.0, -3.6), (-2.0, -4.2), (2.4, -3.4), (6.0, -4.0), (-4.0, 3.0), (4.0, 3.2))):
        (chimney_mushroom if k % 2 == 0 else chimney_twist)(p, x, sh.top, z, h=1.6 + 0.3 * (k % 3))
    furnish_house(p, sh)
    with p.level(sh.floors[1]):
        p.bed(sh.x1 - 3.0, sh.z0 + 1.2)
    return p


def fl_kiosk():
    p = fl_piece("fl_kiosk", "Flamboyant kiosk (wave frame, sugar)", "stall", "sugar", "wave", types=["stall", "flamboyant"])
    R = 2.6
    p.ground_slab(-R - 0.3, -R - 0.3, R + 0.3, R + 0.3, h=0.15, role="tile2")
    y0 = p.y0
    p.ring_wall(0.0, 0.0, R, 2.8, t=0.3, n=20, role="fwall", y0=y0, gaps=[
        (0.0, 1.4, Opening(0.0, kind="door", w=1.0, h=2.3)),
        (PI * 0.6, 1.6, Opening(0.0, kind="window", w=1.4, h=1.0, sill=1.0)),
        (PI * 1.4, 1.6, Opening(0.0, kind="window", w=1.4, h=1.0, sill=1.0))])
    p.roof_dome(0.0, 0.0, R + 0.35, y0 + 2.8, rise=1.6, t=0.18, role="tile", n=20, drum_h=0.0, inner_role="limewhite")
    pinnacle_bulb(p, 0.0, y0 + 4.3, 0.0, h=1.4)
    p.counter(0.0, -1.2, 2.0, 0.6)
    p.room("kiosk", -R + 0.4, -R + 0.4, R - 0.4, R - 0.4, y0, y0 + 2.78, fixtures=1)
    p.fixture((0.0, y0 + 2.5, 0.0), kind="ceiling", ceil_y=y0 + 2.75, rng=5.0, amp=0.7, lamp_kind="pendant")
    used(p, "kiosk.round")
    return p


def fl_gate_pavilion():
    p = fl_piece("fl_gate_pavilion", "Flamboyant gate pavilion (bone frame, night)", "gatehouse", "night", "bone",
                 types=["gatehouse", "flamboyant"])
    W, D = 12.0, 5.0
    p.ground_slab(-W / 2, -D / 2, W / 2, D / 2, h=0.15, role="tile2")
    y0 = p.y0
    for s in (-1, 1):
        cx = s * 3.8
        p.rect_walls(cx - 2.0, -D / 2 + 0.2, cx + 2.0, D / 2 - 0.2, 3.4, t=0.35, sides={
            "front": [Opening(-0.6 * s, kind="door", w=1.0, h=2.3, style="banded")]})
        p.roof_dome(cx, 0.0, 2.3, y0 + 3.4, rise=1.4, t=0.18, role="tile", n=16, drum_h=0.0, inner_role="limewhite") \
            if False else p.roof_flat(cx - 2.2, -D / 2, cx + 2.2, D / 2, y0 + 3.4, parapet=0.3)
        p.room(f"lodge_{'w' if s < 0 else 'e'}", cx - 1.8, -D / 2 + 0.4, cx + 1.8, D / 2 - 0.4, y0, y0 + 3.38, fixtures=1)
        p.lathe("tile", [(0.0, 0.0), (1.4, 0.0), (1.2, 0.9), (0.5, 1.6), (0.0, 1.7)], cx, y0 + 3.7, 0.0, n=16)
        pinnacle_bulb(p, cx, y0 + 5.4, 0.0, h=1.6)
    gate_parabola(p, 0.0, 0.0, w=3.2, h=5.2)
    for s in (-1, 1):
        sconce(p, s * 2.2, y0 + 2.6, D / 2 - 0.2, "+z")
    return p


def fl_serpent_court():
    p = fl_piece("fl_serpent_court", "Flamboyant court of the serpent bench (fire)", "garden", "fire", "wave",
                 types=["garden", "court", "flamboyant"])
    W = 18.0
    p.ground_slab(-W / 2, -W / 2, W / 2, W / 2, h=0.15, role="mosaicfloor")
    y0 = p.y0
    # the pavilion at the back (the court's room)
    p.rect_walls(-3.0, -W / 2 + 0.5, 3.0, -W / 2 + 4.5, 3.2, t=0.35, sides={
        "front": [Opening(0.0, kind="door", w=1.4, h=2.5, style="banded")]})
    p.roof_flat(-3.2, -W / 2 + 0.3, 3.2, -W / 2 + 4.7, y0 + 3.2, parapet=0.3)
    p.room("pavilion", -2.8, -W / 2 + 0.7, 2.8, -W / 2 + 4.3, y0, y0 + 3.18, fixtures=1)
    p.lathe("tile", [(0.0, 0.0), (2.0, 0.0), (1.8, 1.0), (0.8, 1.9), (0.0, 2.0)], 0.0, y0 + 3.5, -W / 2 + 2.5, n=20)
    p.compound_wall(-W / 2, -W / 2, W / 2, W / 2, 2.4, gates={"front": [Opening(0.0, kind="gate", w=2.4, h=2.6, style="banded")]},
                    role="fwall")
    bench_serpent(p, 0.0, 1.0, length=12.0, amp=1.2)
    for (x, z) in ((-6.0, 5.5), (6.0, 5.5), (-6.0, -2.0), (6.0, -2.0)):
        with p.fitting("planter"):
            p.cyl("tile2", x, y0, z, 0.8, 0.7, r_top=0.95, n=16)
            p.sphere("dirt", (x, y0 + 0.7, z), 0.85, scale=(1, 0.15, 1), n=12)
    p.table(0.0, -W / 2 + 2.5, 1.6, 0.8)
    return p


PIECES = [fl_bone_cottage, fl_wave_cottage, fl_bone_house, fl_wave_house, fl_dragon_house, fl_bone_tower_house,
          fl_wave_corner_shop, fl_mushroom_villa, fl_kiosk, fl_gate_pavilion, fl_serpent_court]
LIBRARY = {
    "frames": {"bone": ["loggia.bone", "pier.knuckle", "crown.scallop", "pinnacle.bulb"],
               "wave": ["crown.wave", "canopy.wave", "chimney.twist", "panel.trencadis"]},
    "slots": {"crown": ["crown.wave", "crown.scallop"], "roof": ["roof.dragon", "flat"],
              "chimney": ["chimney.mushroom", "chimney.twist"], "corner": ["pinnacle.bulb", "pier.knuckle"],
              "front": ["loggia.bone", "canopy.wave"], "window": ["surround.oval"], "panel": ["panel.trencadis"],
              "court": ["bench.serpent", "gate.parabola"]},
    "colourSets": {k: {r: [round(c, 3) for c in v] for r, v in cs.items()} for k, cs in COLOUR_SETS.items()},
}


def main() -> None:
    dry = "--dry" in sys.argv
    pieces = [fn() for fn in PIECES]
    if dry:
        for p in pieces:
            d = p.compile()
            tris = sum(len(pr["idx"]) // 3 for pr in d["prims"])
            print(f"  {p.key:<22} {tris:>7} tris  {p.meta['flamboyant']['frame']:<5} {p.meta['flamboyant']['colour']:<8} "
                  f"parts={sorted(set(p.meta['flamboyant']['parts']))}")
        return
    K.write_pack(PACK, pieces, title="Yuni city: the Flamboyant set", culture="yuni")
    lib = dict(LIBRARY)
    lib["format"] = "krator-yuni-flamboyant-parts"
    lib["pack"] = PACK
    lib["houses"] = {p.key: {"frame": p.meta["flamboyant"]["frame"], "colour": p.meta["flamboyant"]["colour"],
                             "parts": sorted(set(p.meta["flamboyant"]["parts"]))} for p in pieces}
    PARTS_JSON.parent.mkdir(parents=True, exist_ok=True)
    PARTS_JSON.write_text(json.dumps(lib, indent=1) + "\n", encoding="utf-8", newline="\n")
    print(f"  wrote {PARTS_JSON.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
