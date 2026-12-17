#!/usr/bin/env python3
"""
godot/tools/build_native_industry_furnaces.py -- the `industry-furnaces` native building pack: workshop I/O chains with
kilns, furnaces and vats (core/region/CONTINENTAL-SCOPE.md rulings #2, #30, #65, #102 and the s2.1B works table).

Every piece is an enterable workshop whose interior lays the process out in order, from the street door on the left
(-x) to the dispatch door on the right (+x): INTAKE (raw-stuff bins, pug mills, ore crushers, sacks) -> the STATION
(the kiln / furnace / leaching carboys / delve shaft) -> COOLING and STORAGE (racks, shelves, lehr, mould bed) ->
OUTPUT (dispatch door, counter, packed crates). Each prototype carries `io` {ruling, inputs, outputs, station}.

  dalab_crucible_works     dalab            twin bottle kilns firing fireclay crucibles and glazed vat-biogel tuns
  xa_moonglass_furnace     xanadu           battered-stone reverberatory furnace, lehr and lens bench (Laitwal)
  ind_rare_earth_separator locus (Yuni)     acid-leaching stoneware carboy shed, settling pits, calciner
  ind_crucible_retort_works locus (Yuni)    fireclay retorts and crucibles, salvaged Ancient drum kilns
  vern_brick_tile_kiln     iziz-vernacular  brick and roof-tile works: moulding, drying hacks, Scotch kiln, stacking yard
  vern_crucible_works      iziz-vernacular  two-storey clay house with drying loft, bottle-kiln house, store
  voth_crucible_kiln       voth             clay court, domed downdraft kiln hall, cooling and dispatch room
  et_rare_earth_works      eternian         ore room, carboy leaching hall, calcining room, oxide store under a veranda
  ra_superconductor_delve  ria              iron-check tool issue, Lodestone delve shaft with a bronze windlass, sorting
  lz-calamine-foundry      lizardmen        calamine roasting, cementation furnace under a brick dome, casting floor

Skipped (already kit pieces with the same key in godot/data/kits/dalab.glb.json): dalab_biogel_vat, dalab_cryo_sanctum.

Run:  python godot/tools/build_native_industry_furnaces.py [--dry]
"""
from __future__ import annotations

import dataclasses
import math
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import _native_building_kit as K  # noqa: E402
from _native_building_kit import Opening, Piece, style  # noqa: E402

PACK = "industry-furnaces"
PI = math.pi
CS = "core/region/CONTINENTAL-SCOPE.md"
RIDE = "KIT-RIDE-ALONG-BUILDINGS.md"
CRUCIBLE_ROW = f"{CS} s2.1B works table (crucible-works: 2 fireclay + 1 grog/graphite/silica + 1 coal/charcoal)"

# extra material roles (library folder, tint, keep, tile m, rough bias, metallic); named "<culture>.<role>"
XMATS = {
    "kbrick": ("brick.red", (0.80, 0.52, 0.40), 0.75, 1.6, 0.0, 0.0),
    "fireclay": ("earth.clay.raw", (0.88, 0.80, 0.66), 0.55, 1.4, 0.0, 0.0),
    "carboy": ("ceramic.glaze", (0.50, 0.38, 0.27), 0.55, 0.8, -0.1, 0.0),
    "rust": ("metal.rust.plate", (0.66, 0.44, 0.32), 0.7, 1.6, 0.0, 0.45),
    "jade": ("stone.nephrite", (1.0, 1.0, 1.0), 0.85, 0.8, -0.1, 0.0),
    "lode": ("rock.magnetite", (1.0, 1.0, 1.0), 0.85, 1.2, 0.0, 0.0),
    "lens": ("glass.moonglass", (1.0, 1.0, 1.0), 0.85, 0.6, -0.2, 0.0),
    "verd": ("metal.bronze.verdigris", (1.0, 1.0, 1.0), 0.85, 1.0, 0.0, 0.6),
    "ore": ("ground.tailings.ore", (1.0, 1.0, 1.0), 0.85, 1.2, 0.0, 0.0),
    "sand": ("ground.park_sand", (0.92, 0.86, 0.74), 0.7, 1.2, 0.0, 0.0),
    "coal": ("rock.coal", (1.0, 1.0, 1.0), 0.85, 1.0, 0.0, 0.0),
    "tile": ("roof.clay_roof_tiles", (0.86, 0.50, 0.32), 0.75, 1.2, 0.0, 0.0),
    "brass": ("metal.brass.burnished", (1.0, 1.0, 1.0), 0.8, 0.8, -0.05, 0.85),
    "copper": ("metal.copper.weathered.streaked", (1.0, 1.0, 1.0), 0.8, 1.0, 0.0, 0.75),
    "horn": ("bone.horn", (1.0, 1.0, 1.0), 0.8, 0.8, 0.0, 0.0),
}


def use(p: Piece, *roles: str) -> None:
    """The pack's shared process materials, one texture set each for the whole pack (named "furn.<role>")."""
    for r in roles:
        lib, tint, keep, tile, rb, met = XMATS[r]
        p.add_mat(r, K.PBRMatSpec(name=f"furn.{r}", lib_id=lib, tint=tint, keep=keep, rough_bias=rb, metallic=met,
                                  tile_m=tile, out_res=512))


def src(key: str, rulings: str, size: str = "") -> str:
    s = f"{CS} {rulings}; {RIDE} ({key}{(' ' + size) if size else ''})"
    return s


def new(key: str, st, name: str, source: str, io: dict, family: str, culture: str | None = None, wealth: float = 0.5) -> Piece:
    p = Piece(key, st, "workshop", source, name=name, family=family, types=["workshop", family, "industry"],
              wealth=wealth, culture=culture)
    p.io = io
    return p


# ----------------------------------------------------------------------------------------------------------------------
# walls by OUTER rectangle, openings at absolute positions
# ----------------------------------------------------------------------------------------------------------------------
def walls(p: Piece, ox0, oz0, ox1, oz1, h, t=None, front=(), back=(), left=(), right=(), skip=(), role="wall",
          y0=None, bat=None, probe=True, noprobe=()):
    """A block's walls by its OUTER rectangle. Openings are (abs, Opening): abs = x on front/back, z on left/right.
    Front/back run the full width; left/right fit between them (or reach the outer edge where front/back is skipped,
    i.e. where a neighbouring block's wall closes the side). `bat` = {side: batter} (default: the style's)."""
    st = p.style
    t = st.wall_t if t is None else t
    bat = bat or {}
    cz1, cz0, cx0, cx1 = oz1 - t / 2, oz0 + t / 2, ox0 + t / 2, ox1 - t / 2
    mx = (ox0 + ox1) / 2

    def conv(lst, mid, sign):
        return [dataclasses.replace(o, u=sign * (a - mid)) for a, o in lst]

    def b(side):
        return bat.get(side)
    if "front" not in skip:
        p.wall((ox0, cz1), (ox1, cz1), h, t, y0, conv(front, mx, 1), role, b("front"), probe and "front" not in noprobe)
    if "back" not in skip:
        p.wall((ox1, cz0), (ox0, cz0), h, t, y0, conv(back, mx, -1), role, b("back"), probe and "back" not in noprobe)
    za = oz0 + (t if "back" not in skip else 0.0)
    zb = oz1 - (t if "front" not in skip else 0.0)
    mz = (za + zb) / 2
    if "right" not in skip:
        p.wall((cx1, zb), (cx1, za), h, t, y0, conv(right, mz, -1), role, b("right"), probe and "right" not in noprobe)
    if "left" not in skip:
        p.wall((cx0, za), (cx0, zb), h, t, y0, conv(left, mz, 1), role, b("left"), probe and "left" not in noprobe)
    return (ox0 + t, oz0 + t, ox1 - t, oz1 - t)


def xpart(p: Piece, x, iz0, iz1, h, doors=(), t=0.28, role="wall_in", y0=None):
    """A partition along z at x (n = -x); doors (z, Opening): out=+1 walks from -x into +x."""
    mid = (iz0 + iz1) / 2
    p.wall((x, iz0), (x, iz1), h, t, y0, [dataclasses.replace(o, u=z - mid) for z, o in doors], role, 0.0, probe=False)


def zpart(p: Piece, z, ix0, ix1, h, doors=(), t=0.28, role="wall_in", y0=None):
    """A partition along x at z (n = +z); doors (x, Opening): out=-1 walks from -z into +z."""
    mid = (ix0 + ix1) / 2
    p.wall((ix0, z), (ix1, z), h, t, y0, [dataclasses.replace(o, u=x - mid) for x, o in doors], role, 0.0, probe=False)


def door(w=None, h=None, out=1, style=None, approach=2.4, inside=1.8, arch=None):
    return Opening(0.0, w=w, h=h, kind="door", out=out, style=style, approach=approach, inside=inside, arch=arch)


def win(sill=None, w=None, h=None, grille=False, shutters=False, arch=None):
    return Opening(0.0, w=w, h=h, sill=sill or 0.0, kind="window", grille=grille, shutters=shutters, arch=arch)


def band(p: Piece, ox0, oz0, ox1, oz1, y, h=0.3, sides=("front", "back", "left", "right"), batter=None, role="band"):
    """The kernel band, set back by the batter at its top so it lies on a battered face."""
    bt = p.style.batter if batter is None else batter
    ins = bt * (y + h)
    p.band(ox0 + ins, oz0 + ins, ox1 - ins, oz1 - ins, y, h, proj=0.025 + bt * h, role=role, sides=sides)


def stylobate(p: Piece, ox0, oz0, ox1, oz1, h=None, step=0.45):
    """A plinth higher than one stride gets a half-height step course round it (the walker climbs 0.42 at a time)."""
    h = p.style.plinth_h if h is None else h
    if h > 0.33:
        p.box("plinth", ((ox0 + ox1) / 2, h / 4, (oz0 + oz1) / 2), (ox1 - ox0 + 2 * step, h / 2, oz1 - oz0 + 2 * step))
    return p.ground_slab(ox0, oz0, ox1, oz1, h=h)


def _at(x, y, z, ry):
    R = K.rot_y(ry)

    def at(lx, ly, lz):
        v = R @ np.array([lx, ly, lz], np.float64)
        return (x + float(v[0]), y + float(v[1]), z + float(v[2]))
    return at


def _r_at(prof, hh):
    for (r0, y0_), (r1, y1_) in zip(prof[:-1], prof[1:]):
        if y0_ <= hh <= y1_ and y1_ > y0_:
            return r0 + (r1 - r0) * (hh - y0_) / (y1_ - y0_)
    return prof[0][0]


# ----------------------------------------------------------------------------------------------------------------------
# kilns, furnaces and process fittings
# ----------------------------------------------------------------------------------------------------------------------
def bottle_kiln(p: Piece, x, z, r, body_h, top_y, ry=0.0, role="kbrick", hoop="metal", y=None):
    """A bottle kiln: bellied brick oven (the hovel) drawing in to a tall neck; two arched fire mouths, the bricked-up
    wicket (setting door) at the front (local +z), iron hoops round the belly."""
    with p.fitting("bottle_kiln"):
        y = p.y0 if y is None else y
        nh = top_y - y
        prof = [(r, 0.0), (r * 1.05, body_h * 0.3), (r * 1.0, body_h * 0.62), (r * 0.74, body_h * 0.86), (r * 0.44, body_h),
                (r * 0.32, nh - 0.35), (r * 0.40, nh - 0.3), (r * 0.40, nh), (0.0, nh)]
        p.lathe(role, prof, x, y, z, n=18)
        at = _at(x, y, z, ry)
        for hh in (0.55, body_h * 0.45, body_h * 0.78):
            rr = _r_at(prof, hh) + 0.012
            p.lathe(hoop, [(rr, hh - 0.04), (rr, hh + 0.04)], x, y, z, n=18)
        # wicket (bricked-up setting door, lighter fireclay) and its arch trim
        p.box("fireclay", at(0, 0.95, r * 0.98), (0.95, 1.8, 0.14), ry=ry, collide=False)
        p.box("trim", at(0, 1.92, r * 1.0), (1.15, 0.16, 0.16), ry=ry, collide=False)
        for a in (-0.95, 0.95):
            pa = at(r * 1.0 * math.sin(a), 0.42, r * 1.0 * math.cos(a))
            p.box("liquid", pa, (0.42, 0.5, 0.12), ry=ry + a, collide=False)
            pt = at(r * 1.02 * math.sin(a), 0.74, r * 1.02 * math.cos(a))
            p.box("trim", pt, (0.6, 0.12, 0.14), ry=ry + a, collide=False)
        p._collide_box((x, y + body_h / 2, z), (r * 1.5, body_h, r * 1.5), None)
        p._collide_box((x, y + (body_h + nh) / 2, z), (r * 0.6, nh - body_h, r * 0.6), None)
        p.fixture(at(0, 0.6, r + 0.7), kind="hearth", floor_y=y, ceil_y=y + 3.0, rng=5.5, amp=0.85)


def dome_kiln(p: Piece, x, z, r, wall_h, rise, ry=0.0, role="kbrick", stack_to=None, y=None, n_mouths=4):
    """A round downdraft kiln: cylindrical brick wall, corbelled dome, the wicket at local +z, fire mouths round the
    wall, a flue running back to a square stack (when stack_to)."""
    with p.fitting("dome_kiln"):
        y = p.y0 if y is None else y
        prof = [(r, 0.0), (r, wall_h), (r * 0.93, wall_h + rise * 0.42), (r * 0.68, wall_h + rise * 0.8),
                (r * 0.32, wall_h + rise * 0.97), (0.0, wall_h + rise)]
        p.lathe(role, prof, x, y, z, n=20)
        at = _at(x, y, z, ry)
        p.lathe("trim", [(r + 0.06, wall_h - 0.12), (r + 0.06, wall_h + 0.02)], x, y, z, n=20)
        p.box("fireclay", at(0, 0.95, r - 0.03), (0.9, 1.75, 0.14), ry=ry, collide=False)
        p.box("trim", at(0, 1.9, r), (1.1, 0.16, 0.18), ry=ry, collide=False)
        for k in range(n_mouths):
            a = PI / 2 + k * (2 * PI / n_mouths) + PI / n_mouths
            if abs(math.cos(a)) > 0.92 and math.sin(a) > -0.2:
                continue
            p.box("liquid", at(r * math.sin(a), 0.35, r * math.cos(a)), (0.4, 0.42, 0.14), ry=ry + a, collide=False)
            p.box("trim", at(r * 1.02 * math.sin(a), 0.64, r * 1.02 * math.cos(a)), (0.56, 0.1, 0.14), ry=ry + a, collide=False)
        if stack_to:
            sp = at(0, 0, -(r + 0.42))
            p.box(role, (sp[0], (y + stack_to) / 2, sp[2]), (0.8, stack_to - y, 0.8), ry=ry)
            fp = at(0, 0.45, -(r - 0.1))
            p.box(role, fp, (0.6, 0.9, 0.9), ry=ry)
            p.box("trim", (sp[0], stack_to + 0.06, sp[2]), (0.92, 0.12, 0.92), ry=ry, collide=False)
        p._collide_box((x, y + (wall_h + rise * 0.6) / 2, z), (r * 1.5, wall_h + rise * 0.6, r * 1.5), None)
        p.fixture(at(0, 0.6, r + 0.7), kind="hearth", floor_y=y, ceil_y=y + 3.0, rng=5.5, amp=0.85)


def scotch_kiln(p: Piece, x, z, w, d, h, stack_to, role="kbrick", y=None, n_fire=3):
    """A Scotch (intermittent rectangular) brick kiln: buttressed brick box, n arched fire-holes on the front (+z),
    the bricked-up wickets on both ends, a low crown, iron tie-bars, and the stack at the back rising to stack_to."""
    with p.fitting("scotch_kiln"):
        y = p.y0 if y is None else y
        p.box(role, (x, y + h / 2, z), (w, h, d))
        p.box(role, (x, y + h + 0.12, z), (w - 0.5, 0.24, d - 0.5))           # crown course
        for sx in (-1, 1):
            for sz in (-1, 1):
                p.box(role, (x + sx * (w / 2 + 0.12), y + (h - 0.3) / 2, z + sz * (d / 2 - 0.25)), (0.24, h - 0.3, 0.5))
            p.box("fireclay", (x + sx * (w / 2 + 0.01), y + 0.95, z), (0.06, 1.7, 0.9), collide=False)   # wicket
        for i in range(n_fire):
            fx = x - w / 2 + w * (i + 0.5) / n_fire
            p.box("liquid", (fx, y + 0.32, z + d / 2 + 0.005), (0.38, 0.4, 0.02), collide=False)
            p.box("trim", (fx, y + 0.6, z + d / 2 + 0.03), (0.56, 0.12, 0.08), collide=False)
        for yy in (h * 0.35, h * 0.75):
            p.box("metal", (x, y + yy, z + d / 2 + 0.03), (w + 0.1, 0.06, 0.04), collide=False)
            p.box("metal", (x, y + yy, z - d / 2 - 0.03), (w + 0.1, 0.06, 0.04), collide=False)
        sz_ = 0.85
        p.box(role, (x, (y + stack_to) / 2, z - d / 2 - sz_ / 2 + 0.05), (sz_, stack_to - y, sz_))
        p.box("trim", (x, stack_to + 0.06, z - d / 2 - sz_ / 2 + 0.05), (sz_ + 0.14, 0.12, sz_ + 0.14), collide=False)
        p.fixture((x, y + 0.6, z + d / 2 + 0.7), kind="hearth", floor_y=y, ceil_y=y + 3.0, rng=6.0, amp=0.9)


def reverb_furnace(p: Piece, x, z, L, wd, stack_to, role="trim", y=None, n_holes=3):
    """A reverberatory glass furnace along x: the firebox at -x (stoke mouth on its front), the hearth under a low
    arched crown with n working holes on the front (+z), each showing its fireclay glass pot; the flue and stack at +x."""
    with p.fitting("reverb_furnace"):
        y = p.y0 if y is None else y
        fb = 1.2
        x0, x1 = x - L / 2, x + L / 2
        p.box(role, (x0 + fb / 2, y + 0.85, z), (fb, 1.7, wd + 0.2))                       # firebox
        p.box("liquid", (x0 + fb / 2, y + 0.45, z + (wd + 0.2) / 2 + 0.005), (0.5, 0.5, 0.02), collide=False)
        p.box("metal", (x0 + fb / 2, y + 0.75, z + (wd + 0.2) / 2 + 0.02), (0.7, 0.06, 0.04), collide=False)
        hx0 = x0 + fb
        hl = x1 - hx0 - 0.5
        p.box(role, (hx0 + hl / 2, y + 0.5, z), (hl, 1.0, wd))                           # hearth
        prof = [(0.0, hx0), (wd / 2, hx0), (wd / 2, hx0 + hl), (0.0, hx0 + hl)]
        p.mb.add_lathe(role, prof, n_seg=10, axis="x", smooth_radial=True, theta0=-PI / 2, theta1=PI / 2,
                       offset=(0.0, y + 1.0, z))
        for i in range(n_holes):
            hx = hx0 + hl * (i + 0.5) / n_holes
            p.box("liquid", (hx, y + 1.12, z + wd / 2 * 0.92), (0.34, 0.3, 0.1), collide=False)
            p.cyl("fireclay", hx, y + 0.98, z + wd / 2 * 0.62, 0.2, 0.22, r_top=0.22, n=10, collide=False)
            p.box("trim", (hx, y + 1.0, z + wd / 2 + 0.06), (0.5, 0.06, 0.16), collide=False)
        p.box(role, (x1 - 0.25, (y + stack_to) / 2, z), (0.7, stack_to - y, 0.7))       # flue + stack
        p.box("trim", (x1 - 0.25, stack_to + 0.06, z), (0.84, 0.12, 0.84), collide=False)
        p._collide_box((x, y + 0.9, z), (L, 1.8, wd), None)
        p.fixture((x0 + fb / 2, y + 0.6, z + wd / 2 + 0.7), kind="hearth", floor_y=y, ceil_y=y + 3.0, rng=6.0, amp=1.0)
        p.fixture((hx0 + hl / 2, y + 1.1, z + wd / 2 + 0.7), kind="hearth", floor_y=y, ceil_y=y + 3.0, rng=5.0, amp=0.7)


def lehr(p: Piece, x, z, L, wd, role="trim", y=None):
    """An annealing lehr: a long low arched brick tunnel along x, iron door at the hot end, trays at the cold end."""
    with p.fitting("lehr"):
        y = p.y0 if y is None else y
        p.box(role, (x, y + 0.35, z), (L, 0.7, wd))
        p.mb.add_lathe(role, [(0.0, x - L / 2), (wd / 2, x - L / 2), (wd / 2, x + L / 2), (0.0, x + L / 2)], n_seg=8,
                       axis="x", smooth_radial=True, theta0=-PI / 2, theta1=PI / 2, offset=(0.0, y + 0.7, z))
        p.box("metal", (x - L / 2 - 0.02, y + 0.6, z), (0.04, 0.6, wd * 0.6), collide=False)
        p.box("liquid", (x + L / 2 + 0.005, y + 0.5, z), (0.02, 0.4, wd * 0.6), collide=False)
        p.box("plank", (x + L / 2 + 0.35, y + 0.75, z), (0.7, 0.05, wd * 0.8), collide=False)
        p._collide_box((x, y + 0.6, z), (L, 1.2, wd), None)


def drum_kiln(p: Piece, x, z, r, h, stack_to, ry=0.0, y=None):
    """A salvaged Ancient steel drum lined with fireclay, on a brick firebox (mouth at local +z), a riveted lid and a
    rusted stack pipe up to stack_to: the Geomancers' retort kiln."""
    with p.fitting("drum_kiln"):
        y = p.y0 if y is None else y
        at = _at(x, y, z, ry)
        p.box("kbrick", (x, y + 0.35, z), (2 * r + 0.3, 0.7, 2 * r + 0.3), ry=ry)
        fm = at(0, 0.32, r + 0.155)
        p.box("liquid", fm, (0.5, 0.36, 0.02), ry=ry, collide=False)
        p.cyl("rust", x, y + 0.7, z, r, h, n=16)
        for hh in (0.25, h * 0.5, h - 0.2):
            p.lathe("rust", [(r + 0.03, 0.7 + hh - 0.05), (r + 0.03, 0.7 + hh + 0.05)], x, y, z, n=16)
        p.cyl("fireclay", x, y + 0.7 + h, z, r * 0.92, 0.12, n=16, collide=False)
        p.cyl("rust", x, y + 0.7 + h + 0.12, z, r * 0.5, 0.1, n=12, collide=False)
        p.tube("rust", (x, y + 0.7 + h + 0.1, z), (x, stack_to, z), 0.16, n=10)
        p.cyl("rust", x, stack_to - 0.05, z, 0.26, 0.12, n=10, collide=False)
        p.fixture(at(0, 0.5, r + 0.8), kind="hearth", floor_y=y, ceil_y=y + 3.0, rng=5.0, amp=0.8)


def cementation_furnace(p: Piece, x, z, r, h, n_ports=5, role="kbrick", y=None):
    """The calamine-brass cementation furnace: a round brick furnace with n crucible ports round its shoulder (each
    showing a fireclay crucible packed with calamine, charcoal and copper), a stoke arch at the front, bronze bands."""
    with p.fitting("cementation_furnace"):
        y = p.y0 if y is None else y
        prof = [(r, 0.0), (r, h * 0.7), (r * 0.86, h * 0.9), (r * 0.6, h), (0.0, h)]
        p.lathe(role, prof, x, y, z, n=20)
        p.lathe("trim", [(r + 0.05, h * 0.7 - 0.1), (r + 0.05, h * 0.7 + 0.04)], x, y, z, n=20)
        p.lathe("verd", [(r + 0.02, 0.3), (r + 0.02, 0.42)], x, y, z, n=20)
        p.box("liquid", (x, y + 0.42, z + r - 0.04), (0.5, 0.55, 0.14), collide=False)
        p.box("trim", (x, y + 0.8, z + r + 0.02), (0.72, 0.14, 0.14), collide=False)
        for k in range(n_ports):
            a = PI / n_ports + k * 2 * PI / n_ports
            px, pz = x + 0.62 * r * math.sin(a), z + 0.62 * r * math.cos(a)
            p.cyl("fireclay", px, y + h - 0.02, pz, 0.2, 0.26, r_top=0.24, n=10, collide=False)
            p.cyl("coal", px, y + h + 0.2, pz, 0.17, 0.03, n=10, collide=False)
        p._collide_box((x, y + h / 2, z), (r * 1.5, h, r * 1.5), None)
        p.fixture((x, y + 0.6, z + r + 0.7), kind="hearth", floor_y=y, ceil_y=y + 3.0, rng=6.0, amp=1.0)


def carboy(p: Piece, x, y, z, r=0.22, h=0.6, role="carboy"):
    p.lathe(role, [(r * 0.82, 0.0), (r, 0.07), (r, h * 0.62), (r * 0.6, h * 0.84), (r * 0.24, h * 0.92), (r * 0.26, h),
                   (0.0, h)], x, y, z, n=10)


def carboy_rack(p: Piece, x, z, L, ry=0.0, tiers=2, y=None, d=0.7):
    """A timber leaching rack: four posts, plank tiers, a row of stoneware carboys on each tier with clay siphons."""
    with p.fitting("carboy_rack"):
        y = p.y0 if y is None else y
        at = _at(x, y, z, ry)
        top = 0.45 + 0.75 * tiers
        for sx in (-1, 1):
            for sz in (-1, 1):
                p.box("timber", at(sx * (L / 2 - 0.05), top / 2, sz * (d / 2 - 0.05)), (0.1, top, 0.1), ry=ry, collide=False)
        n = max(2, int(L / 0.55))
        for k in range(tiers):
            ty = 0.35 + 0.75 * k
            p.box("plank", at(0, ty - 0.03, 0), (L, 0.06, d), ry=ry, collide=False)
            for i in range(n):
                cx = -L / 2 + L * (i + 0.5) / n
                c = at(cx, ty, 0.0)
                carboy(p, c[0], c[1], c[2])
        p._collide_box(at(0, top / 2, 0), (L, top, d), K.rot_y(ry))


def pug_mill(p: Piece, x, z, r=0.55, y=None):
    """A horse/hand pug mill: a staved tub of wet clay, the upright blade shaft, the sweep arm."""
    with p.fitting("pug_mill"):
        y = p.y0 if y is None else y
        p.vat(x, z, r, 1.0, y, liquid=False)
        p.cyl("fireclay", x, y + 0.75, z, r * 0.92, 0.05, n=14, collide=False)
        p.cyl("timber", x, y + 0.8, z, 0.08, 1.3, n=8, collide=False)
        p.tube("timber", (x, y + 1.9, z), (x + 2.0, y + 1.0, z + 0.3), 0.05, n=6)


def heap(p: Piece, role, x, z, r, h, y=None, name="heap"):
    with p.fitting(name):
        y = p.y0 if y is None else y
        p.cyl(role, x, y, z, r, h, r_top=r * 0.25, n=12)


def bin_pit(p: Piece, x, z, w, d, fill, h=0.55, y=None, role="trim"):
    """A raised masonry bin (pit) heaped with its stuff (clay, sand, ore)."""
    with p.fitting(f"{fill}_bin"):
        y = p.y0 if y is None else y
        p.pit(x, z, w, d, h, y, liquid=False, role=role)
        p.box(fill, (x, y + (h - 0.08) / 2, z), (w - 0.36, h - 0.08, d - 0.36), collide=False)
        p.cyl(fill, x, y + h - 0.08, z, min(w, d) * 0.32, 0.22, r_top=0.08, n=10, collide=False)


def retort(p: Piece, x, y, z, s=1.0, ry=0.0, role="fireclay"):
    """A fireclay chemical retort: the pear body and its long neck bent down and away."""
    p.lathe(role, [(0.12 * s, 0.0), (0.2 * s, 0.1 * s), (0.18 * s, 0.26 * s), (0.08 * s, 0.36 * s), (0.0, 0.38 * s)], x, y, z, n=10)
    a = _at(x, y, z, ry)
    p.tube(role, a(0, 0.33 * s, 0), a(0.42 * s, 0.22 * s, 0), 0.03 * s, n=6)


def crucibles_on(p: Piece, x, y, z, n, dx=0.32, ry=0.0, r=0.13, role="fireclay"):
    a = _at(x, y, z, ry)
    for i in range(n):
        c = a(-dx * (n - 1) / 2 + dx * i, 0.0, 0.0)
        p.cyl(role, c[0], c[1], c[2], r * 0.75, r * 2.1, r_top=r, n=10, collide=False)


def drying_hack(p: Piece, x, z, L, ry=0.0, tiers=4, y=None, green="fireclay"):
    """A brickmaker's drying hack: posted plank tiers loaded with rows of green bricks / tiles, a plank roof."""
    with p.fitting("drying_hack"):
        y = p.y0 if y is None else y
        at = _at(x, y, z, ry)
        d = 0.55
        top = 0.3 + 0.42 * tiers
        for sx in (-1, 0, 1):
            for sz in (-1, 1):
                p.box("timber", at(sx * (L / 2 - 0.05), top / 2, sz * (d / 2 - 0.04)), (0.08, top, 0.08), ry=ry, collide=False)
        nb = max(3, int(L / 0.34))
        for k in range(tiers):
            ty = 0.22 + 0.42 * k
            p.box("plank", at(0, ty - 0.02, 0), (L, 0.04, d), ry=ry, collide=False)
            for row in (-0.13, 0.13):
                for i in range(nb):
                    bx = -L / 2 + L * (i + 0.5) / nb
                    p.box(green if (i + k) % 5 else "earth", at(bx, ty + 0.05, row), (0.24, 0.07, 0.12), ry=ry, collide=False)
        p.box("plank", at(0, top + 0.03, 0), (L + 0.2, 0.05, d + 0.2), ry=ry, collide=False)
        p._collide_box(at(0, top / 2, 0), (L, top, d), K.rot_y(ry))


def stack_of(p: Piece, role, x, z, w, d, h, y=None, name="stack", cap=None):
    """A stack of finished bricks / tiles / ingots (one block of the stuff, a capping course)."""
    with p.fitting(name):
        y = p.y0 if y is None else y
        p.box(role, (x, y + h / 2, z), (w, h, d))
        if cap:
            p.box(cap, (x, y + h + 0.04, z), (w - 0.1, 0.08, d - 0.1), collide=False)


def kick_wheel(p: Piece, x, z, ry=0.0, y=None):
    """A potter's kick wheel with its seat plank and a pot on the head."""
    with p.fitting("kick_wheel"):
        y = p.y0 if y is None else y
        a = _at(x, y, z, ry)
        p.cyl("timber", x, y, z, 0.38, 0.1, n=14)
        p.cyl("timber", x, y + 0.1, z, 0.04, 0.72, n=6, collide=False)
        p.cyl("plank", x, y + 0.82, z, 0.24, 0.05, n=14, collide=False)
        p.cyl("fireclay", x, y + 0.87, z, 0.1, 0.2, r_top=0.12, n=10, collide=False)
        s = a(0, 0.45, -0.6)
        p.box("plank", s, (0.7, 0.06, 0.3), ry=ry)
        for sx in (-1, 1):
            q = a(sx * 0.28, 0.21, -0.6)
            p.box("timber", q, (0.06, 0.42, 0.26), ry=ry, collide=False)


def windlass(p: Piece, x, z, span, drum_y, rope_to, y=None, role="timber", fit="bronze"):
    """A hand windlass over a shaft: two A-frame trestles across x, the drum, bronze cranks, the rope and kibble."""
    with p.fitting("windlass"):
        y = p.y0 if y is None else y
        for sx in (-1, 1):
            xx = x + sx * span / 2
            for sz in (-1, 1):
                p.tube(role, (xx, y + 0.02, z + sz * 0.7), (xx, drum_y + 0.15, z), 0.07, n=6)
            p.box(role, (xx, y + 0.4, z), (0.1, 0.1, 1.3), collide=False)
        p.mb.add_cylinder(role, 0.22, 0.22, span, n_seg=12, center=(x, drum_y, z), rot=K.rot_z(PI / 2))
        for sx in (-1, 1):
            p.tube(fit, (x + sx * (span / 2 + 0.02), drum_y, z), (x + sx * (span / 2 + 0.25), drum_y, z), 0.035, n=6)
            p.tube(fit, (x + sx * (span / 2 + 0.25), drum_y, z), (x + sx * (span / 2 + 0.25), drum_y - 0.4, z + 0.15), 0.03, n=6)
        p.tube("fireclay", (x, drum_y - 0.22, z), (x, rope_to + 0.55, z), 0.018, n=5)
        p.lathe(fit, [(0.22, 0.0), (0.28, 0.5), (0.0, 0.5)], x, rope_to, z, n=12)
        p._collide_box((x, (y + drum_y) / 2, z - 0.7), (span + 0.2, drum_y - y, 0.2), None)
        p._collide_box((x, (y + drum_y) / 2, z + 0.7), (span + 0.2, drum_y - y, 0.2), None)


def shaft_collar(p: Piece, x, z, r, h=0.85, role="trim", y=None):
    """The delve's shaft collar: a ring of dressed stone round the dark shaft mouth."""
    with p.fitting("shaft_collar"):
        y = p.y0 if y is None else y
        ri = r - 0.4
        p.lathe(role, [(r, 0.0), (r, h), (ri, h), (ri, 0.0)], x, y, z, n=24)
        p.lathe("lode", [(r + 0.02, h - 0.12), (r + 0.02, h), (ri - 0.02, h), (ri - 0.02, h - 0.12)], x, y, z, n=24)
        p.cyl("liquid", x, y + 0.01, z, ri, 0.02, n=24, collide=False)
        p._collide_box((x, y + h / 2, z), (2 * r * 0.95, h, 2 * r * 0.95), None)


def obelisk(p: Piece, x, z, h, s=0.38, role="lode", y=0.0):
    with p.fitting("obelisk"):
        p.box("trim", (x, y + 0.15, z), (s * 2.2, 0.3, s * 2.2))
        p.mb.add_cylinder(role, s * 0.75, s * 0.45, h, n_seg=4, center=(x, y + 0.3 + h / 2, z), rot=K.rot_y(PI / 4))
        p.mb.add_cylinder("bronze", s * 0.45, 0.01, 0.35, n_seg=4, center=(x, y + 0.3 + h + 0.175, z), rot=K.rot_y(PI / 4))
        p._collide_box((x, y + (h + 0.3) / 2, z), (s * 1.2, h + 0.3, s * 1.2), None)


def mould_bed(p: Piece, x, z, w, d, n=5, y=None):
    """A casting floor's sand mould bed: a low kerbed tray of moulding sand with a row of ingot moulds, some full."""
    with p.fitting("mould_bed"):
        y = p.y0 if y is None else y
        p.pit(x, z, w, d, 0.3, y, liquid=False, role="trim")
        p.box("sand", (x, y + 0.13, z), (w - 0.36, 0.26, d - 0.36), collide=False)
        for i in range(n):
            mx = x - (w - 0.7) / 2 + (w - 0.7) * i / max(1, n - 1)
            p.box("liquid", (mx, y + 0.265, z), (0.2, 0.01, d - 0.7), collide=False)
            if i % 2 == 0:
                p.box("brass", (mx, y + 0.28, z), (0.16, 0.03, d - 0.8), collide=False)


def tool_rack(p: Piece, x, z, w, ry=0.0, y=None, head="bronze", n=5):
    """A rack of long-handled tools (picks, bars, shovels) with heads in `head` (the delve's are bronze and jade)."""
    with p.fitting("tool_rack"):
        y = p.y0 if y is None else y
        a = _at(x, y, z, ry)
        for sx in (-1, 1):
            p.box("timber", a(sx * w / 2, 0.8, 0), (0.08, 1.6, 0.08), ry=ry)
        p.tube("timber", a(-w / 2, 1.45, 0), a(w / 2, 1.45, 0), 0.03, n=6)
        for i in range(n):
            tx = -w / 2 + w * (i + 0.5) / n
            p.tube("timber", a(tx, 0.05, 0.12), a(tx, 1.5, 0.02), 0.022, n=5)
            p.box(head if i % 2 == 0 else "jade", a(tx, 0.14, 0.13), (0.06, 0.18, 0.22), ry=ry, collide=False)


# ----------------------------------------------------------------------------------------------------------------------
# 1. dalab_crucible_works
# ----------------------------------------------------------------------------------------------------------------------
def dalab_crucible_works() -> Piece:
    st = style("dalab")
    p = new("dalab_crucible_works", st, "Twin bottle-kiln crucible works",
            src("dalab_crucible_works", "Ruling #2 (clay as a production input; s2.2 refractory fireclay), Ruling #3 "
                "(glazed vat-biogel tuns); " + CRUCIBLE_ROW, "14 x 10 x 6.0 m"),
            {"ruling": "Ruling #2 (CONTINENTAL-SCOPE: crucible-works, s2.2 refractory fireclay; potter row: glazed-biogel-tuns); Ruling #3",
             "inputs": ["fireclay", "grog", "common-clay", "charcoal", "salt"],
             "outputs": ["crucibles", "tuyeres", "furnace-linings", "glazed-biogel-tuns"],
             "station": "bottle_kiln"}, "crucible_works")
    use(p, "kbrick", "fireclay", "coal")
    t = st.wall_t
    ox0, oz0, ox1, oz1 = -7.0, -5.0, 7.0, 5.0
    y0 = p.ground_slab(ox0 - 0.15, oz0 - 0.15, ox1 + 0.15, oz1 + 0.15)
    H = 4.15
    top = y0 + H
    ix0, iz0, ix1, iz1 = walls(p, ox0, oz0, ox1, oz1, H,
                               front=[(-4.8, door(style="banded")), (-1.2, win()), (2.0, win()), (5.4, win())],
                               back=[(-5.0, win()), (5.4, win())],
                               left=[(0.0, win())],
                               right=[(-2.5, door()), (1.6, win())])
    px1, px2, tp = -3.0, 4.0, 0.3
    xpart(p, px1, iz0, iz1, H, [(2.6, door(inside=1.8))], t=tp)
    xpart(p, px2, iz0, iz1, H, [(2.6, door(inside=1.8))], t=tp)
    p.roof_hip(ox0, oz0, ox1, oz1, top, pitch=18.0)
    band(p, ox0, oz0, ox1, oz1, top - 0.42, 0.26)
    band(p, ox0, oz0, ox1, oz1, y0 + 0.05, 0.16, role="trim")
    # intake: fireclay bin, pug mill, grog sacks, wedging bench
    bin_pit(p, -5.0, -3.5, 2.6, 1.5, "fireclay")
    pug_mill(p, -4.3, -0.9)
    p.sacks(-6.0, -1.2, 4)
    p.table(-5.7, 1.0, 1.4, 0.8, 0.85)
    crucibles_on(p, -5.7, y0 + 0.85, 1.0, 3, ry=0.0)
    p.room("clay_intake", ix0, iz0, px1 - tp / 2, iz1, y0, top - 0.05, fixtures=1)
    # kiln hall: the twin bottle kilns (necks up through the roof), charcoal
    bottle_kiln(p, -1.0, -2.0, 1.25, 3.0, 7.3)
    bottle_kiln(p, 2.3, -2.0, 1.25, 3.0, 7.3)
    heap(p, "coal", 0.6, 3.6, 0.65, 0.55, name="charcoal")
    p.rack(-2.0, 4.2, 1.2, 1.7, hangs=None)
    p.room("kiln_hall", px1 + tp / 2, iz0, px2 - tp / 2, iz1, y0, top - 0.05, fixtures=2)
    # cooling and store: fired crucibles on shelves, glazed tuns, the dispatch door on the right
    p.shelves(5.3, iz0 + 0.22, 2.0, 0.4, 2.2, goods="jars")
    p.shelves(5.3, iz1 - 0.22, 2.0, 0.4, 2.2, ry=PI, goods="jars")
    p.vat(5.6, -0.5, 0.55, 1.1, role="kbrick", liquid=False)
    p.vat(5.0, 0.8, 0.5, 1.0, role="kbrick", liquid=False)
    p.room("cooling_store", px2 + tp / 2, iz0, ix1, iz1, y0, top - 0.05, fixtures=1)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# 2. xa_moonglass_furnace
# ----------------------------------------------------------------------------------------------------------------------
def xa_moonglass_furnace() -> Piece:
    st = style("xanadu")
    p = new("xa_moonglass_furnace", st, "Moonglass furnace (Laitwal)",
            src("xa_moonglass_furnace", "Ruling #2 (Laitwal clay=253 fireclay; s2.2 Xanadu row); s2.1B works table "
                "(glassworks & moonglass-furnace)", "14 x 11 x 7.5 m"),
            {"ruling": "Ruling #2 (Laitwal clay=253 fireclay glass-pots and crucibles, exported to clay=0 Erehwon and Strongwall); s2.1B glassworks & moonglass-furnace",
             "inputs": ["silica", "alkali", "lime", "opal-potch", "borax", "fuel", "fireclay"],
             "outputs": ["moonglass", "lenses", "glassware", "crucibles"],
             "station": "reverberatory_furnace"}, "glassworks")
    use(p, "kbrick", "fireclay", "sand", "lens", "coal")
    t = st.wall_t
    oz0, oz1 = -5.5, 5.5
    xa, xb, xc, xd = -7.0, -3.0, 3.0, 7.0
    y0 = p.ground_slab(xa - 0.15, oz0 - 0.15, xd + 0.15, oz1 + 0.15)
    hs, hc = 3.6, 5.0
    # batch room (left block): main door
    walls(p, xa, oz0, xb, oz1, hs, front=[(-5.0, door(style="banded"))], back=[(-5.0, win())], left=[(-2.6, win())],
          skip=("right",))
    # furnace hall (centre, battered stone)
    walls(p, xb, oz0, xc, oz1, hc, role="plinth", bat={"front": 0.05, "back": 0.05},
          front=[(0.0, door()), (-1.8, win()), (1.8, win())],
          left=[(2.0, door(out=1))], right=[(2.0, door(out=-1))], noprobe=("left", "right"))
    # annealing and lens room (right block): dispatch door
    walls(p, xc, oz0, xd, oz1, hs, front=[(5.0, door())], back=[(5.0, win(sill=1.4))], right=[(-2.0, win())],
          skip=("left",))
    ys, yc = y0 + hs, y0 + hc
    p.roof_flat(xa, oz0, xb, oz1, ys, parapet_sides=("front", "back", "left"))
    p.roof_flat(xc, oz0, xd, oz1, ys, parapet_sides=("front", "back", "right"))
    p.roof_flat(xb, oz0, xc, oz1, yc)
    p.cornice(xb, oz0, xc, oz1, yc - 0.25)
    p.roof_dome(0.0, -1.2, 1.9, yc + 0.25, rise=1.65)
    band(p, xa, oz0, xb, oz1, ys - 0.7, 0.3, sides=("front", "back", "left"))
    band(p, xc, oz0, xd, oz1, ys - 0.7, 0.3, sides=("front", "back", "right"))
    # batch room
    bi = (xa + t, oz0 + t, xb, oz1 - t)
    bin_pit(p, -5.0, -4.2, 2.4, 1.4, "sand")
    p.crates(-6.0, -2.2, 3, s=0.55)
    p.sacks(-3.9, -2.6, 4)
    p.shelves(bi[0] + 0.22, 0.4, 1.6, 0.4, 2.0, ry=PI / 2, goods="jars")
    p.trough(-4.4, -0.4, 1.4)
    p.room("batch_room", bi[0], bi[1], bi[2], bi[3], y0, ys - 0.05, fixtures=1)
    # furnace hall
    hi = (xb + t, oz0 + t, xc - t, oz1 - t)
    reverb_furnace(p, 0.0, -3.4, 4.2, 1.7, yc + 2.6)
    p.table(-1.3, -0.3, 1.2, 0.7, 0.85)
    p.box("metal", (-1.3, y0 + 0.87, -0.3), (1.0, 0.04, 0.5), collide=False)
    p.barrel(1.9, -0.5, r=0.35, h=0.8)
    p.rack(1.6, oz1 - t - 0.6, 1.4, 1.6)
    p.room("furnace_hall", hi[0], hi[1], hi[2], hi[3], y0, yc - 0.05, fixtures=2)
    # annealing / lens room and store
    ai = (xc, oz0 + t, xd - t, oz1 - t)
    lehr(p, 4.9, -4.3, 3.2, 1.1)
    p.table(5.2, -1.4, 1.6, 0.8, 0.85)
    with p.fitting("lenses"):
        for i in range(4):
            p.cyl("lens", 4.65 + 0.36 * i, y0 + 0.86, -1.4, 0.12, 0.03, n=14, collide=False)
        p.cyl("bronze", 5.6, y0 + 0.86, -1.25, 0.2, 0.05, n=14, collide=False)
    p.shelves(ai[2] - 0.22, 1.0, 1.6, 0.4, 2.0, ry=-PI / 2, goods="jars")
    p.strongbox(3.6, 4.4, s=0.6)
    p.room("annealing_store", ai[0], ai[1], ai[2], ai[3], y0, ys - 0.05, fixtures=1)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# 3. ind_rare_earth_separator (locus, the Yuni Geomancers)
# ----------------------------------------------------------------------------------------------------------------------
RE_IO = {"inputs": ["rare-earth-ore", "sulfur", "acid", "alkali", "stoneware-carboys", "fuel"],
         "outputs": ["rare-earths"], "station": "leaching_carboys"}


def ind_rare_earth_separator() -> Piece:
    st = style("yuni")
    p = new("ind_rare_earth_separator", st, "Geomancers' rare-earth separator (carboy shed)",
            src("ind_rare_earth_separator", "Ruling #30 (Yuni Geomancer enclaves work Region 87 rare-earth lodes); "
                "s2.1B works table (rare-earth-separator)"),
            dict(RE_IO, ruling="Ruling #30 (Geomancer rare-earth lodes, Region 87); s2.1B rare-earth-separator (fireclay/stoneware leaching carboys)"),
            "rare_earth_separator", culture="locus")
    use(p, "carboy", "rust", "ore", "fireclay", "kbrick")
    t = st.wall_t
    oz0, oz1 = -5.0, 5.0
    xa, xb, xc, xd = -9.0, -4.0, 4.5, 9.0
    y0 = p.ground_slab(xa - 0.15, oz0 - 0.15, xd + 0.15, oz1 + 0.15)
    ha, hb = 3.3, 4.4
    walls(p, xa, oz0, xb, oz1, ha, front=[(-6.5, door(style="banded"))], back=[(-6.5, win())], left=[(-1.0, win())],
          skip=("right",))
    walls(p, xb, oz0, xc, oz1, hb, front=[(-2.0, win(sill=2.2)), (0.5, win(sill=2.2)), (3.0, win(sill=2.2))],
          back=[(-2.0, win(sill=2.6)), (0.5, win(sill=2.6)), (3.0, win(sill=2.6))],
          left=[(2.4, door(out=1))], right=[(2.4, door(out=-1))], noprobe=("left", "right"))
    walls(p, xc, oz0, xd, oz1, ha, front=[(7.0, door())], back=[(6.6, win())], right=[(-1.0, win())], skip=("left",))
    ya, yb = y0 + ha, y0 + hb
    p.roof_flat(xa, oz0, xb, oz1, ya, parapet_sides=("front", "back", "left"))
    p.roof_flat(xb, oz0, xc, oz1, yb)
    p.roof_flat(xc, oz0, xd, oz1, ya, parapet_sides=("front", "back", "right"))
    band(p, xb, oz0, xc, oz1, yb - 0.55, 0.28, sides=("front", "back"))
    # the vapour drum and stack on the shed roof (salvaged Ancient steel)
    rt = yb + 0.25
    p.cyl("rust", 1.2, rt, -1.6, 0.55, 1.1, n=14)
    p.tube("rust", (1.2, rt + 1.1, -1.6), (1.2, rt + 2.9, -1.6), 0.14, n=8)
    # ore intake
    ai = (xa + t, oz0 + t, xb, oz1 - t)
    p.millstones(-7.4, -3.0, r=0.7)
    bin_pit(p, -5.3, -3.5, 1.9, 1.4, "ore")
    p.sacks(-8.0, -0.8, 4)
    heap(p, "ore", -5.4, -0.6, 0.6, 0.5, name="ore heap")
    p.room("ore_intake", ai[0], ai[1], ai[2], ai[3], y0, ya - 0.05, fixtures=1)
    # leaching shed: carboy racks, acid vats, the sulfur burner, rusted Ancient columns
    bi = (xb + t, oz0 + t, xc - t, oz1 - t)
    for cx in (-1.7, 2.1):
        carboy_rack(p, cx, bi[1] + 0.42, 3.4)
        carboy_rack(p, cx, -1.5, 3.4)
    p.vat(-2.9, 0.7, 0.45, 0.9, role="carboy", liquid=True, hoops=False)
    p.vat(-1.9, 0.7, 0.45, 0.9, role="carboy", liquid=True, hoops=False)
    p.furnace(0.1, 3.4, 1.3, 1.1, 1.5, ry=PI)
    for cx in (-0.6, 1.4):
        p.cyl("rust", cx, y0, 0.6, 0.2, hb - 0.2, n=10)
        p.box("rust", (cx, yb - 0.1, 0.6), (0.6, 0.2, 0.6))
    p.room("leaching_shed", bi[0], bi[1], bi[2], bi[3], y0, yb - 0.05, fixtures=2)
    # precipitation, drying, calcining, the oxide store
    ci = (xc, oz0 + t, xd - t, oz1 - t)
    p.pit(5.5, -3.6, 1.6, 1.3, 0.6)
    p.pit(7.4, -3.6, 1.6, 1.3, 0.6)
    p.furnace(5.6, -0.8, 1.3, 1.1, 1.6)
    p.rack(8.0, -1.0, 1.4, 1.6, ry=PI / 2)
    p.shelves(ci[2] - 0.22, 1.2, 1.6, 0.4, 2.0, ry=-PI / 2, goods="jars")
    p.strongbox(5.0, 4.0)
    p.crates(8.0, 4.0, 3, s=0.5)
    p.room("calcining_store", ci[0], ci[1], ci[2], ci[3], y0, ya - 0.05, fixtures=1)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# 4. ind_crucible_retort_works (locus)
# ----------------------------------------------------------------------------------------------------------------------
def ind_crucible_retort_works() -> Piece:
    st = style("yuni")
    p = new("ind_crucible_retort_works", st, "Geomancers' crucible and retort works",
            src("ind_crucible_retort_works", "Ruling #2 (fireclay crucibles and Geomancer chemical retorts); " + CRUCIBLE_ROW),
            {"ruling": "Ruling #2 (crucible-works: crucibles, tuyeres, furnace-linings, glass-pots and Geomancer distillation retorts)",
             "inputs": ["fireclay", "grog", "graphite", "coal"],
             "outputs": ["chemical-retorts", "crucibles", "tuyeres"],
             "station": "drum_kiln"}, "crucible_works", culture="locus")
    use(p, "fireclay", "rust", "kbrick", "coal")
    t = st.wall_t
    oz0, oz1 = -5.5, 5.5
    xa, xb, xc, xd = -8.0, 1.0, 5.4, 8.0
    y0 = p.ground_slab(xa - 0.15, oz0 - 0.15, xd + 0.15, oz1 + 0.15)
    ha, hb = 3.4, 4.8
    walls(p, xa, oz0, xb, oz1, ha, front=[(-5.8, door(style="banded")), (-1.5, win())],
          back=[(-6.0, win()), (-1.5, win())], left=[(0.0, win())], skip=("right",))
    walls(p, xb, oz0, xc, oz1, hb, front=[(3.2, win(sill=2.2))], back=[(3.2, win(sill=2.8))],
          left=[(2.6, door(out=1))], right=[(2.6, door(out=-1))], noprobe=("left", "right"))
    walls(p, xc, oz0, xd, oz1, ha, right=[(-1.5, door()), (2.4, win())], front=[(6.8, win())], skip=("left",))
    ya, yb = y0 + ha, y0 + hb
    px, tp = -3.4, 0.3
    ai = (xa + t, oz0 + t, xb, oz1 - t)
    xpart(p, px, ai[1], ai[3], ha, [(2.6, door())], t=tp)
    p.roof_flat(xa, oz0, xb, oz1, ya, parapet_sides=("front", "back", "left"))
    p.roof_flat(xb, oz0, xc, oz1, yb)
    p.roof_flat(xc, oz0, xd, oz1, ya, parapet_sides=("front", "back", "right"))
    band(p, xb, oz0, xc, oz1, yb - 0.55, 0.28, sides=("front", "back"))
    # clay intake
    bin_pit(p, -5.8, -4.0, 2.4, 1.3, "fireclay")
    pug_mill(p, -4.5, -1.6)
    p.sacks(-7.1, -1.0, 4)
    p.crates(-7.1, 0.9, 2, s=0.5)
    p.room("clay_intake", ai[0], ai[1], px - tp / 2, ai[3], y0, ya - 0.05, fixtures=1)
    # forming room: kick wheels, the retort moulding table, green ware drying on shelves
    kick_wheel(p, -2.4, -3.9, ry=PI)
    kick_wheel(p, -0.5, -3.9, ry=PI)
    p.table(-1.4, -1.4, 1.8, 0.8, 0.85)
    with p.fitting("green retorts"):
        for i in range(3):
            retort(p, -2.0 + 0.55 * i, y0 + 0.85, -1.4, 0.9, ry=0.3 * i)
    p.shelves(-1.4, ai[3] - 0.22, 2.4, 0.4, 2.0, ry=PI, goods="jars")
    p.room("forming_room", px + tp / 2, ai[1], ai[2], ai[3], y0, ya - 0.05, fixtures=1)
    # kiln room: two salvaged drum kilns
    bi = (xb + t, oz0 + t, xc - t, oz1 - t)
    drum_kiln(p, 3.6, -3.5, 0.9, 1.9, yb + 1.6, ry=-PI / 2)
    drum_kiln(p, 3.6, -0.7, 0.9, 1.9, yb + 1.6, ry=-PI / 2)
    heap(p, "coal", 1.9, -2.1, 0.45, 0.45, name="coal")
    p.room("kiln_room", bi[0], bi[1], bi[2], bi[3], y0, yb - 0.05, fixtures=2)
    # cooling store and dispatch: fired retorts on racks, straw-packed crates
    ci = (xc, oz0 + t, xd - t, oz1 - t)
    p.shelves(6.6, ci[1] + 0.22, 2.0, 0.4, 2.0, goods="jars")
    p.table(6.4, 0.5, 1.6, 0.7, 0.85)
    with p.fitting("fired retorts"):
        for i in range(3):
            retort(p, 5.9 + 0.5 * i, y0 + 0.85, 0.5, 0.85, ry=-0.4 * i, role="fireclay")
    p.crates(6.4, 4.3, 3, s=0.5)
    p.room("cooling_store", ci[0], ci[1], ci[2], ci[3], y0, ya - 0.05, fixtures=1)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# 5. vern_brick_tile_kiln (iziz-vernacular)
# ----------------------------------------------------------------------------------------------------------------------
def vern_brick_tile_kiln() -> Piece:
    st = style("iziz-vernacular")
    p = new("vern_brick_tile_kiln", st, "Brick and roof-tile kiln works",
            src("vern_brick_tile_kiln", "Ruling #2 (common brick/roof-tile clay; s2.2 Empire of Iziz fires Imperial orange "
                "roof-tiles and bulk brick); s2.1B works table (brickworks & tile-kiln)"),
            {"ruling": "Ruling #2 (brickworks & tile-kiln: 2 common-clay + 1 fuel + sand)",
             "inputs": ["common-clay", "sand", "fuel"],
             "outputs": ["bricks", "roof-tile"],
             "station": "scotch_kiln"}, "brickworks")
    use(p, "kbrick", "fireclay", "sand", "tile", "coal")
    t = st.wall_t
    ox0, oz0, ox1, oz1 = -10.0, -5.0, 5.0, 5.0
    y0 = p.ground_slab(ox0 - 0.15, oz0 - 0.15, ox1 + 0.15, oz1 + 0.15)
    H = 4.0
    top = y0 + H
    ix0, iz0, ix1, iz1 = walls(p, ox0, oz0, ox1, oz1, H,
                               front=[(-7.4, door(style="banded")), (-2.8, win()), (0.9, win()), (3.6, win())],
                               back=[(-7.6, win()), (-2.6, win()), (3.6, win(sill=3.0, h=0.6))],
                               left=[(0.0, win())], right=[(2.0, door(out=-1)), (-2.6, win(sill=2.6, h=0.7))])
    pa, pb, tp = -5.0, -0.2, 0.26
    xpart(p, pa, iz0, iz1, H, [(2.4, door())], t=tp)
    xpart(p, pb, iz0, iz1, H, [(2.4, door())], t=tp)
    p.roof_gable(ox0, oz0, ox1, oz1, top, axis="x")
    band(p, ox0, oz0, ox1, oz1, top - 0.42, 0.24, sides=("front", "back"))
    # clay and moulding room
    bin_pit(p, -8.2, -3.6, 2.4, 1.4, "earth")
    heap(p, "sand", -6.2, -3.7, 0.7, 0.5, name="sand heap")
    p.table(-8.6, 0.6, 1.8, 0.8, 0.85, ry=PI / 2)
    with p.fitting("brick moulds"):
        for i in range(3):
            p.box("timber", (-8.6, y0 + 0.9, -0.1 + 0.5 * i), (0.3, 0.09, 0.16), chamfer=True, collide=False)
    p.sacks(-6.2, -0.8, 3)
    p.room("clay_moulding", ix0, iz0, pa - tp / 2, iz1, y0, top - 0.05, fixtures=1)
    # drying hacks
    drying_hack(p, -2.6, iz0 + 0.45, 3.8)
    drying_hack(p, -2.6, -1.8, 3.8)
    drying_hack(p, -2.6, 0.5, 3.8, green="tile")
    p.room("drying_hacks", pa + tp / 2, iz0, pb - tp / 2, iz1, y0, top - 0.05, fixtures=1)
    # kiln room: the Scotch kiln, its stack up through the back slope
    scotch_kiln(p, 2.3, -2.4, 3.4, 2.7, 2.6, top + 4.4)
    heap(p, "coal", 0.6, 0.5, 0.6, 0.55, name="coal")
    p.room("kiln_room", pb + tp / 2, iz0, ix1, iz1, y0, top - 0.05, fixtures=2)
    # stacking yard (open) with the cart gate
    tc = 0.26
    yx0, yx1 = ox1, ox1 + 5.0
    p.box("paving", ((yx0 + yx1 - tc) / 2, 0.03, 0.0), (yx1 - tc - yx0, 0.06, oz1 - oz0 - 2 * tc), collide=False)
    p.compound_wall(yx0 + tc / 2, oz0 + tc / 2, yx1 - tc / 2, oz1 - tc / 2, 2.6, t=tc,
                    gates={"front": [Opening(0.0, kind="gate", w=2.6)]}, skip=("left",))
    stack_of(p, "kbrick", 6.3, -3.3, 1.6, 1.2, 1.3, y=0.06, name="brick stack", cap="kbrick")
    stack_of(p, "kbrick", 8.5, -3.3, 1.6, 1.2, 1.1, y=0.06, name="brick stack 2")
    stack_of(p, "tile", 8.8, 0.3, 1.1, 1.0, 0.9, y=0.06, name="tile stack")
    stack_of(p, "tile", 6.4, -0.7, 1.1, 0.9, 0.8, y=0.06, name="tile stack 2")
    p.room("stacking_yard", yx0, oz0 + tc, yx1 - tc, oz1 - tc, 0.0, 3.0, enclosed=False, fixtures=0)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# 6. vern_crucible_works (iziz-vernacular)
# ----------------------------------------------------------------------------------------------------------------------
def vern_crucible_works() -> Piece:
    st = style("iziz-vernacular")
    p = new("vern_crucible_works", st, "Crucible works (bottle kiln and drying loft)",
            src("vern_crucible_works", "Ruling #2 (Empire of Iziz fires fireclay crucibles; s2.2); " + CRUCIBLE_ROW),
            {"ruling": "Ruling #2 (crucible-works: crucibles, tuyeres, furnace-linings, glass-pots)",
             "inputs": ["fireclay", "grog", "charcoal"],
             "outputs": ["crucibles", "tuyeres", "furnace-linings", "glass-pots"],
             "station": "bottle_kiln"}, "crucible_works")
    use(p, "kbrick", "fireclay", "coal")
    t = st.wall_t
    oz0, oz1 = -5.0, 5.0
    xa, xb, xc = -7.0, 0.5, 7.0
    y0 = p.ground_slab(xa - 0.15, oz0 - 0.15, xc + 0.15, oz1 + 0.15)
    h1, h2 = 3.35, 3.0
    f1 = y0 + h1
    top = f1 + h2
    # the clay house: two storeys (ground: intake; upper: drying loft)
    walls(p, xa, oz0, xb, oz1, h1, front=[(-3.6, door(style="banded")), (-1.2, win())], back=[(-1.2, win(sill=2.0))],
          left=[(1.6, win())], right=[(2.4, door(out=-1))], noprobe=("right",))
    walls(p, xa, oz0, xb, oz1, h2, y0=f1, front=[(-5.4, win()), (-3.0, win()), (-0.8, win())],
          back=[(-5.4, win()), (-3.0, win()), (-0.8, win())], left=[(0.0, win())], probe=False)
    mi = (xa + t, oz0 + t, xb - t, oz1 - t)
    # the foot 1.0 m off the left wall (room for the walker coming at it), 0.25 m treads so the head stays 0.9 m clear
    s = p.stairs(mi[0] + 1.0, mi[1] + 0.55, "+x", 1.0, y0, f1, tread=0.25, max_rise=0.2)
    hx0, hz0, hx1, hz1 = s["hole"]
    p.floor(mi[0], mi[1], mi[2], mi[3], f1, holes=[s["hole"]])
    p.balustrade((hx0, hz1), (hx1, hz1), f1)
    p.roof_gable(xa, oz0, xb, oz1, top, axis="x")
    band(p, xa, oz0, xb, oz1, top - 0.42, 0.24, sides=("front", "back"))
    band(p, xa, oz0, xb, oz1, f1 - 0.12, 0.16, sides=("front", "back", "left"), role="trim")
    # the kiln house: lean-to against the clay house
    hk = 4.2
    yk = y0 + hk
    walls(p, xb, oz0, xc, oz1, hk, front=[(2.4, win()), (5.8, win())], back=[(5.8, win())],
          right=[(-1.6, door()), (2.0, win())], skip=("left",))
    hi_y = 5.8
    pitch = math.degrees(math.atan((hi_y - yk) / (xc - xb)))
    p.roof_shed(xb, oz0, xc, oz1, yk, pitch=pitch, high="left", high_fill=False, oh_high=0.0)
    ki = (xb, oz0 + t, xc - t, oz1 - t)
    pk, tp = 4.6, 0.26
    xpart(p, pk, ki[1], ki[3], hk, [(2.4, door())], t=tp)
    # ground floor: clay intake
    bin_pit(p, -5.0, -1.9, 2.2, 1.3, "fireclay")
    pug_mill(p, -2.2, -2.2)
    p.sacks(-6.2, 0.6, 3)
    p.table(-5.6, 3.6, 1.4, 0.7, 0.85)
    p.room("clay_intake", mi[0], mi[1], mi[2], mi[3], y0, f1 - 0.2, fixtures=1)
    # upper floor: the drying loft (green crucibles on shelves and boards)
    p.shelves(-3.4, mi[3] - 0.22, 3.0, 0.4, 2.0, ry=PI, goods="jars", y=f1)
    p.shelves(mi[0] + 0.22, 1.2, 2.2, 0.4, 2.0, ry=PI / 2, goods="jars", y=f1)
    p.table(-2.6, 0.6, 2.0, 0.8, 0.8, y=f1)
    crucibles_on(p, -2.6, f1 + 0.8, 0.6, 5)
    p.room("drying_loft", mi[0], mi[1], mi[2], mi[3], f1, top - 0.05, fixtures=2)
    # kiln room: the bottle kiln (neck through the lean-to)
    bottle_kiln(p, 2.5, -2.1, 1.3, 3.0, yk + 3.0)
    heap(p, "coal", 1.4, 0.7, 0.55, 0.5, name="charcoal")
    p.room("kiln_room", ki[0], ki[1], pk - tp / 2, ki[3], y0, yk - 0.05, fixtures=1)
    # cooling store and dispatch
    p.shelves(5.8, ki[1] + 0.22, 1.8, 0.4, 2.0, goods="jars")
    p.shelves(5.8, ki[3] - 0.22, 1.8, 0.4, 2.0, ry=PI, goods="jars")
    p.crates(5.5, 0.4, 2, s=0.5)
    p.room("cooling_store", pk + tp / 2, ki[1], ki[2], ki[3], y0, yk - 0.05, fixtures=1)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# 7. voth_crucible_kiln
# ----------------------------------------------------------------------------------------------------------------------
def voth_crucible_kiln() -> Piece:
    st = style("voth")
    p = new("voth_crucible_kiln", st, "Crucible kiln (Voth)",
            src("voth_crucible_kiln", "Ruling #2 (Kingdom of Voth: fireclay crucibles for Drum salvage smelters; s2.2); "
                + CRUCIBLE_ROW),
            {"ruling": "Ruling #2 (Voth crucible-works: fireclay crucibles for the Drum salvage smelters)",
             "inputs": ["fireclay", "grog", "charcoal"],
             "outputs": ["crucibles", "tuyeres", "furnace-linings"],
             "station": "dome_kiln"}, "crucible_works")
    use(p, "kbrick", "fireclay", "coal")
    t = st.wall_t
    oz0, oz1 = -6.0, 1.0
    xa, xb, xc, xd = -8.0, -3.0, 3.5, 8.0
    y0 = p.ground_slab(xa - 0.15, oz0 - 0.15, xd + 0.15, oz1 + 0.15)
    ha, hb = 3.6, 5.0
    walls(p, xa, oz0, xb, oz1, ha, front=[(-5.8, door(style="banded"))], back=[(-5.5, win())], left=[(-2.5, win())],
          skip=("right",))
    walls(p, xb, oz0, xc, oz1, hb, front=[(0.0, door()), (-1.8, win(grille=True)), (2.0, win(grille=True))],
          left=[(-0.9, door(out=1))], right=[(-0.9, door(out=-1))], noprobe=("left", "right"))
    walls(p, xc, oz0, xd, oz1, ha, front=[(5.8, door())], back=[(5.6, win())], right=[(-2.5, win())], skip=("left",))
    ya, yb = y0 + ha, y0 + hb
    p.roof_flat(xa, oz0, xb, oz1, ya, parapet_sides=("front", "back", "left"))
    p.roof_flat(xb, oz0, xc, oz1, yb)
    p.roof_flat(xc, oz0, xd, oz1, ya, parapet_sides=("front", "back", "right"))
    band(p, xa, oz0, xb, oz1, ya - 0.75, 0.3, sides=("front", "back", "left"))
    band(p, xc, oz0, xd, oz1, ya - 0.75, 0.3, sides=("front", "back", "right"))
    band(p, xb, oz0, xc, oz1, yb - 0.75, 0.3, sides=("front", "back"))
    # clay store
    ai = (xa + t, oz0 + t, xb, oz1 - t)
    bin_pit(p, -5.4, -4.6, 2.6, 1.3, "fireclay")
    p.sacks(-7.0, -3.0, 4)
    pug_mill(p, -4.1, -2.9, r=0.5)
    p.room("clay_store", ai[0], ai[1], ai[2], ai[3], y0, ya - 0.05, fixtures=1)
    # kiln hall: the domed downdraft kiln and its stack
    bi = (xb + t, oz0 + t, xc - t, oz1 - t)
    dome_kiln(p, 0.25, -3.3, 1.45, 1.6, 1.3, stack_to=yb + 2.3)
    heap(p, "coal", -1.95, -4.9, 0.5, 0.5, name="charcoal")
    p.room("kiln_hall", bi[0], bi[1], bi[2], bi[3], y0, yb - 0.05, fixtures=2)
    # cooling and dispatch
    ci = (xc, oz0 + t, xd - t, oz1 - t)
    p.shelves(5.6, ci[1] + 0.22, 2.4, 0.4, 2.1, goods="jars")
    p.table(5.4, -2.8, 1.6, 0.7, 0.85)
    crucibles_on(p, 5.4, y0 + 0.85, -2.8, 4)
    p.counter(7.0, -0.1, 1.2, 0.6, 1.0, ry=PI / 2)
    p.room("cooling_dispatch", ci[0], ci[1], ci[2], ci[3], y0, ya - 0.05, fixtures=1)
    # the clay court (open) in front, with the street gate
    tc = 0.4
    p.box("paving", (0.0, 0.03, (oz1 + 6.0 - tc) / 2), (16.0 - 2 * tc, 0.06, 6.0 - tc - oz1), collide=False)
    p.compound_wall(xa + tc / 2, oz1 - tc / 2, xd - tc / 2, 6.0 - tc / 2, 2.8, t=tc,
                    gates={"front": [Opening(0.0, kind="gate", w=2.6)]}, skip=("back",))
    heap(p, "fireclay", -3.2, 3.8, 0.8, 0.7, y=0.06, name="raw fireclay")
    heap(p, "coal", 3.4, 3.9, 0.7, 0.6, y=0.06, name="charcoal stack")
    p.room("clay_court", xa + tc, oz1, xd - tc, 6.0 - tc, 0.0, 3.0, enclosed=False, fixtures=0)
    return p


def calciner_stack(p: Piece, x, oz_back, z_in, top, w=1.0, out=0.35, wt=0.22, role="kbrick"):
    """A brick flue stack engaged in a back wall (outer face at z = oz_back): from the ground, standing `out` proud of
    the wall outside and reaching z_in inside (into the furnace's flue collar), up through the eave to `top`. Solid to
    1.2 m under the top, then a hollow crown (four cheeks round the open flue, its sooted throat 0.5 m down) under a
    corbelled brick course."""
    z0, z1 = oz_back - out, z_in
    yh = top - 1.2
    zc, d = (z0 + z1) / 2, z1 - z0
    p.box(role, (x, yh / 2, zc), (w, yh, d))
    for s in (-1, 1):
        p.box(role, (x + s * (w - wt) / 2, (yh + top) / 2, zc), (wt, top - yh, d))
        p.box(role, (x, (yh + top) / 2, zc + s * (d - wt) / 2), (w - 2 * wt, top - yh, wt))
    p.box("coal", (x, top - 0.55, zc), (w - 2 * wt + 0.02, 0.1, d - 2 * wt + 0.02), collide=False)
    yc, pr = top - 0.32, 0.08                       # the corbel course: a ring (the flue stays open through it)
    for s in (-1, 1):
        p.box(role, (x + s * (w / 2 - wt / 2 + pr / 2), yc, zc), (wt + pr, 0.16, d + 2 * pr), collide=False)
        p.box(role, (x, yc, zc + s * (d / 2 - wt / 2 + pr / 2)), (w - 2 * wt - 0.02, 0.16, wt + pr), collide=False)


# ----------------------------------------------------------------------------------------------------------------------
# 8. et_rare_earth_works (eternian)
# ----------------------------------------------------------------------------------------------------------------------
def et_rare_earth_works() -> Piece:
    st = style("eternian")
    p = new("et_rare_earth_works", st, "Rare-earth works (Eternal State)",
            src("et_rare_earth_works", "s2.1B works table (rare-earth-separator: Eternal State 38.2% world share)"),
            dict(RE_IO, ruling="s2.1B rare-earth-separator (Eternal State 38.2% world share; fireclay/stoneware leaching carboys)",
                 station="leaching_hall"),
            "rare_earth_separator", wealth=0.6)
    use(p, "carboy", "ore", "kbrick", "fireclay", "coal")
    t = st.wall_t
    ox0, oz0, ox1, oz1 = -10.0, -6.0, 10.0, 6.0
    ver = 2.4
    y0 = stylobate(p, ox0 - 0.15, oz0 - 0.15, ox1 + 0.15, oz1 + ver)
    H = 4.2
    top = y0 + H
    ix0, iz0, ix1, iz1 = walls(p, ox0, oz0, ox1, oz1, H,
                               front=[(-7.5, door(style="banded")), (-3.6, win()), (-0.8, win()), (2.0, win()),
                                      (4.8, win()), (8.3, door())],
                               back=[(-7.5, win()), (-3.0, win(sill=1.9)), (1.0, win(sill=1.9)), (5.75, win(w=0.9)),
                                     (8.2, win())],
                               left=[(-1.0, win())], right=[(-2.0, win())])
    tp = 0.26
    parts = (-5.0, 3.0, 6.5)
    for px in parts:
        xpart(p, px, iz0, iz1, H, [(2.4, door())], t=tp)
    ridge = p.roof_hip(ox0, oz0, ox1, oz1, top)
    p.roof_shed(ox0, oz1, ox1, oz1 + ver, y0 + 2.8, pitch=20.0, high="back", high_fill=False, oh_high=0.0)
    for vx in (-9.7, -5.6, -2.2, 1.2, 4.6, 6.6, 9.7):
        p.post(vx, oz1 + ver - 0.2, 2.8, s=0.2)
    band(p, ox0, oz0, ox1, oz1, top - 0.36, 0.2, sides=("back", "left", "right"))
    # ore room: crusher, ore bins, roasting heap
    p.millstones(-8.6, -3.9, r=0.7)
    bin_pit(p, -6.4, -4.6, 2.2, 1.3, "ore")
    p.sacks(-9.0, -0.8, 4)
    heap(p, "ore", -6.4, -1.4, 0.6, 0.5, name="ore heap")
    p.room("ore_room", ix0, iz0, parts[0] - tp / 2, iz1, y0, top - 0.05, fixtures=1)
    # leaching hall: carboy racks, acid vats, precipitation tanks
    for cx in (-3.1, 1.0):
        carboy_rack(p, cx, iz0 + 0.42, 3.4, tiers=2)
        carboy_rack(p, cx, -2.4, 3.4, tiers=2)
    p.vat(-4.0, 0.4, 0.45, 0.9, role="carboy", hoops=False)
    p.vat(-3.0, 0.4, 0.45, 0.9, role="carboy", hoops=False)
    p.pit(0.6, 0.4, 1.7, 1.2, 0.65)
    p.pit(2.3, -0.6, 1.0, 1.0, 0.65)
    p.room("leaching_hall", parts[0] + tp / 2, iz0, parts[1] - tp / 2, iz1, y0, top - 0.05, fixtures=2)
    # calcining room: the calciner against the back wall, its flue a brick stack engaged in the back wall and rising
    # through the eave to above the ridge, open at the top
    fx = 4.0
    p.furnace(fx, -4.5, 1.6, 1.4, 1.8, flue=False)      # its back abuts the stack: one flue, not a second up the roof
    calciner_stack(p, fx, oz0, -5.0, ridge + 0.7)
    p.rack(4.75, -1.0, 1.8, 1.7, hangs=None)
    p.room("calcining_room", parts[1] + tp / 2, iz0, parts[2] - tp / 2, iz1, y0, top - 0.05, fixtures=1)
    # oxide store and the dispatch counter
    p.shelves(8.2, iz0 + 0.22, 2.6, 0.4, 2.1, goods="jars")
    p.shelves(ix1 - 0.22, -1.2, 2.0, 0.4, 2.1, ry=-PI / 2, goods="jars")
    p.strongbox(7.3, -3.0, s=0.6)
    p.strongbox(7.3, -1.9, s=0.5)
    p.counter(9.25, 3.6, 1.4, 0.6, 1.0, ry=PI / 2)
    p.room("oxide_store", parts[2] + tp / 2, iz0, ix1, iz1, y0, top - 0.05, fixtures=1)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# 9. ra_superconductor_delve (ria)
# ----------------------------------------------------------------------------------------------------------------------
def ra_superconductor_delve() -> Piece:
    st = style("ria")
    p = new("ra_superconductor_delve", st, "Lodestone superconductor delve-head",
            src("ra_superconductor_delve", "Ruling #102 (the Pioneers: superconductors, 85 mT flux); s2.1B works table "
                "(superconductor-delve); core/region/CROOK-RIA-SCOPE.md (Lodestone superconductor-delve)"),
            {"ruling": "Ruling #102; s2.1B superconductor-delve (Lodestone 85 mT: tin-bronze and nephrite-jade tools only, 0 iron)",
             "inputs": ["tin-bronze-tools", "nephrite-jade-tools", "lamp-oil", "lodestone-vein"],
             "outputs": ["superconductors", "lodestone-magnets"],
             "station": "delve_shaft", "banned": ["iron-bar-tools"]}, "superconductor_delve", wealth=0.7)
    use(p, "jade", "lode", "fireclay")
    # the delve takes no iron: every 'metal' fitting (grilles, hoops, frames) is bronze here
    p.add_mat("metal", K.PBRMatSpec(name="ria.delve_bronze", lib_id="metal.bronze.cast", tint=(0.66, 0.48, 0.28),
                                    keep=0.7, rough_bias=0.0, metallic=0.8, tile_m=1.0, out_res=512))
    t = st.wall_t
    ox0, oz0, ox1, oz1 = -9.0, -6.0, 9.0, 6.0
    y0 = stylobate(p, ox0 - 0.15, oz0 - 0.15, ox1 + 0.15, oz1 + 0.15)
    H = 4.4
    top = y0 + H
    ix0, iz0, ix1, iz1 = walls(p, ox0, oz0, ox1, oz1, H,
                               front=[(-6.3, door(style="banded")), (-1.7, win()), (1.7, win()), (6.3, door())],
                               back=[(-6.3, win()), (-1.6, win(sill=2.0)), (1.6, win(sill=2.0)), (6.3, win())],
                               left=[(0.0, win())], right=[(1.0, win())])
    tp = 0.3
    pa, pb = -3.5, 3.5
    xpart(p, pa, iz0, iz1, H, [(2.4, door())], t=tp)
    xpart(p, pb, iz0, iz1, H, [(2.4, door())], t=tp)
    p.roof_hip(ox0, oz0, ox1, oz1, top)
    band(p, ox0, oz0, ox1, oz1, top - 0.42, 0.24)
    p.cornice(ox0, oz0, ox1, oz1, top - 0.16, h=0.16, proj=0.1)
    obelisk(p, -1.4, oz1 + 1.3, 2.6)
    obelisk(p, 1.4, oz1 + 1.3, 2.6)
    # tool issue: iron is surrendered at the counter; bronze and jade tools, lamp oil
    p.counter(-8.0, 2.6, 1.6, 0.6, 1.0, ry=PI / 2, grille=True)
    p.strongbox(ix0 + 0.4, 4.4, s=0.6)
    tool_rack(p, -6.6, iz0 + 0.3, 2.2)
    tool_rack(p, -4.6, iz0 + 0.3, 1.6)
    p.shelves(ix0 + 0.22, -2.0, 2.0, 0.4, 2.0, ry=PI / 2, goods="jars")
    p.table(-5.6, -2.4, 1.6, 0.8, 0.85)
    with p.fitting("jade tools"):
        for i in range(4):
            p.box("jade", (-6.1 + 0.32 * i, y0 + 0.9, -2.4), (0.12, 0.08, 0.5), chamfer=True, collide=False)
    p.room("tool_issue", ix0, iz0, pa - tp / 2, iz1, y0, top - 0.05, fixtures=1)
    # delve head: shaft collar, the bronze-fitted windlass, the kibble
    shaft_collar(p, 0.0, -2.2, 1.5)
    windlass(p, 0.0, -2.2, 3.6, y0 + 2.2, y0 + 0.9)
    heap(p, "lode", 2.2, 0.6, 0.55, 0.45, name="lodestone ore")
    p.room("delve_head", pa + tp / 2, iz0, pb - tp / 2, iz1, y0, top - 0.05, fixtures=2)
    # sorting, quench and the magnet store
    p.table(5.2, -3.8, 1.8, 0.8, 0.85)
    with p.fitting("lodestone lumps"):
        for i in range(4):
            p.box("lode", (4.6 + 0.4 * i, y0 + 0.93, -3.8 + 0.1 * (i % 2)), (0.22, 0.16, 0.2), chamfer=True, collide=False)
    p.vat(7.7, -4.3, 0.5, 0.9, role="bronze")
    p.strongbox(8.2, -1.6, s=0.6)
    p.strongbox(8.2, -0.7, s=0.5)
    p.shelves(ix1 - 0.22, 1.2, 1.4, 0.4, 2.0, ry=-PI / 2, goods="ledgers")
    p.counter(7.9, 3.4, 1.4, 0.6, 1.0, ry=PI / 2)
    p.room("sorting_store", pb + tp / 2, iz0, ix1, iz1, y0, top - 0.05, fixtures=1)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# 10. lz-calamine-foundry (lizardmen)
# ----------------------------------------------------------------------------------------------------------------------
LZ_MATS = {
    "wall": ("brick.red", (0.74, 0.46, 0.34), 0.75, 1.6, 0.0, 0.0, 1024),
    "wall_in": ("plaster.clay_block_wall", (0.80, 0.66, 0.52), 0.6, 2.0, 0.0, 0.0, 1024),
    "plinth": ("rock.basalt.polygonal", (0.50, 0.50, 0.52), 0.8, 2.4, 0.0, 0.0, 1024),
    "trim": ("rock.basalt.vesicular", (0.40, 0.40, 0.42), 0.8, 2.0, 0.0, 0.0, 512),
    "band": ("wood.lacquer.crimson", (0.42, 0.10, 0.08), 0.6, 1.2, 0.0, 0.0, 512),
    "roof": ("stone.flag.basalt", (0.52, 0.52, 0.54), 0.8, 2.0, 0.0, 0.0, 1024),
    "timber": ("wood.lacquer", (0.16, 0.13, 0.11), 0.6, 1.2, 0.0, 0.0, 512),
    "floor": ("paving.red_brick", (0.70, 0.50, 0.40), 0.75, 2.0, 0.0, 0.0, 1024),
    "paving": ("stone.flag.basalt", (0.50, 0.50, 0.52), 0.8, 2.0, 0.0, 0.0, 1024),
    "metal": ("metal.bronze.cast", (0.62, 0.46, 0.26), 0.7, 1.0, -0.05, 0.8, 512),
    "bronze": ("metal.bronze.verdigris", (1.0, 1.0, 1.0), 0.8, 1.0, 0.0, 0.6, 512),
}


def lz_calamine_foundry() -> Piece:
    st = style("lizardmen", wall_t=0.45, storey_h=3.8, upper_h=3.2, door_h=2.4, door_w=1.4, roof="flat", pitch_deg=0.0,
               overhang=0.0, parapet_h=0.45, plinth_h=0.35, cornice=False, batter=0.0,   # plumb: a batter turns coursed brick
               window=(0.45, 0.45, 2.0, False), arch_doors=False, palette=("#8A4A3A", "#3A3C40", "#6E1E18", "#4E8A6E"),
               ornament="oxblood leiwen band, verdigris collars, horns")
    p = new("lz-calamine-foundry", st, "Calamine brass foundry (caste-metal)",
            src("lz-calamine-foundry", "Ruling #65 (golden calamine zinc-brass caste-metal + Ancient cupronickel salvage; "
                "tin goodY = 0); s2.1B works table (nonferrous-foundry: 1 zinc calamine brass, fireclay crucibles)"),
            {"ruling": "Ruling #65 (caste-metal = golden calamine zinc-brass Cu+Zn + Ancient cupronickel salvage); s2.1B nonferrous-foundry",
             "inputs": ["copper", "calamine", "charcoal", "fireclay-crucibles", "cupronickel-salvage"],
             "outputs": ["caste-metal"],
             "station": "cementation_furnace"}, "nonferrous_foundry", wealth=0.6)
    for role, (lib, tint, keep, tile, rb, met, res) in LZ_MATS.items():
        p.add_mat(role, None, lib=lib, tint=tint, keep=keep, tile_m=tile, rough_bias=rb, metallic=met, out_res=res)
    use(p, "kbrick", "fireclay", "coal", "ore", "verd", "brass", "copper", "sand", "horn")
    t = st.wall_t
    oz0, oz1 = -6.5, 6.5
    xa, xb, xc, xd = -9.5, -4.0, 4.0, 9.5
    y0 = p.ground_slab(xa - 0.2, oz0 - 0.2, xd + 0.2, oz1 + 0.2)
    ha, hb = 3.8, 4.8
    pd = dict(arch="pointed")
    walls(p, xa, oz0, xb, oz1, ha, front=[(-6.8, door(style="banded", **pd))], back=[(-6.8, win())],
          left=[(-3.0, win()), (2.0, win())], skip=("right",))
    walls(p, xb, oz0, xc, oz1, hb, front=[(-1.8, win()), (1.8, win())], back=[(2.6, win(sill=2.6))],
          left=[(1.5, door(out=1, **pd))], right=[(-0.5, door(out=-1, **pd))], noprobe=("left", "right"))
    walls(p, xc, oz0, xd, oz1, ha, front=[(6.8, door(**pd))], back=[(6.8, win())], right=[(-3.0, win()), (3.4, win())],
          skip=("left",))
    ya, yb = y0 + ha, y0 + hb
    ci = (xc, oz0 + t, xd - t, oz1 - t)
    zp, tp = 0.5, 0.3
    zpart(p, zp, ci[0], ci[2], ha, [(6.8, door(out=-1, **pd))], t=tp)
    p.roof_flat(xa, oz0, xb, oz1, ya, parapet_sides=("front", "back", "left"))
    p.roof_flat(xb, oz0, xc, oz1, yb)
    p.roof_flat(xc, oz0, xd, oz1, ya, parapet_sides=("front", "back", "right"))
    for (a, b, y, sides) in ((xa, xb, ya, ("front", "back", "left")), (xc, xd, ya, ("front", "back", "right")),
                             (xb, xc, yb, ("front", "back"))):
        band(p, a, oz0, b, oz1, y - 0.62, 0.26, sides=sides)
    # the corbelled brick dome over the cementation furnace, its verdigris-collared flue
    fx, fz = -0.6, -3.1
    crown = p.roof_dome(fx, fz, 2.2, yb + 0.25, rise=2.1, drum_h=0.45, role="kbrick", drum_role="kbrick", finial=False)
    p.cyl("kbrick", fx, crown - 0.3, fz, 0.42, 1.1, n=12)
    p.cyl("verd", fx, crown + 0.72, fz, 0.52, 0.26, n=12, collide=False)
    # five horns along the hall's front parapet (odd counts)
    for i in range(5):
        hx = xb + 1.0 + (xc - xb - 2.0) * i / 4
        b0 = (hx, yb + 0.25 + 0.45 + 0.1, oz1 - 0.18)
        p.tube("horn", b0, (hx + 0.1, b0[1] + 0.7, oz1 + 0.12), 0.09, n=6)
        p.tube("horn", (hx + 0.1, b0[1] + 0.7, oz1 + 0.12), (hx + 0.32, b0[1] + 1.05, oz1 + 0.05), 0.05, n=6)
    # calamine roasting and intake
    ai = (xa + t, oz0 + t, xb, oz1 - t)
    dome_kiln(p, -7.6, -4.4, 1.1, 1.2, 0.95, ry=0.0)
    bin_pit(p, -5.3, -5.0, 2.0, 1.3, "ore")
    heap(p, "coal", -8.3, -0.8, 0.6, 0.55, name="charcoal")
    p.crates(-5.2, -2.2, 2, s=0.5)
    with p.fitting("copper granules"):
        p.box("copper", (-5.2, y0 + 1.12, -2.2), (0.42, 0.1, 0.42), collide=False)
    p.room("calcining_intake", ai[0], ai[1], ai[2], ai[3], y0, ya - 0.05, fixtures=1)
    # cementation hall: the round furnace with five crucible ports; tongs and a spare crucible
    bi = (xb + t, oz0 + t, xc - t, oz1 - t)
    cementation_furnace(p, fx, fz, 1.6, 1.5, n_ports=5)
    with p.fitting("tongs and crucibles"):
        p.tube("metal", (1.6, y0 + 0.05, -1.0), (1.75, y0 + 1.6, -1.4), 0.025, n=5)
        crucibles_on(p, 1.9, y0, -3.6, 3, r=0.16)
    p.room("cementation_hall", bi[0], bi[1], bi[2], bi[3], y0, yb - 0.05, fixtures=2)
    # casting floor (back of the right block) and the caste-metal store (front)
    mould_bed(p, 6.9, -4.2, 3.2, 1.8)
    p.trough(5.0, -2.4, 1.2)
    p.rack(ci[2] - 0.35, -3.6, 1.6, 1.5, ry=PI / 2)
    p.room("casting_floor", ci[0], ci[1], ci[2], zp - tp / 2, y0, ya - 0.05, fixtures=1)
    stack_of(p, "brass", 5.0, 2.0, 0.8, 0.5, 0.45, name="ingot stack")
    stack_of(p, "brass", 5.0, 4.6, 0.8, 0.5, 0.35, name="ingot stack 2")
    p.shelves(ci[2] - 0.22, 3.0, 1.6, 0.4, 2.0, ry=-PI / 2, goods="jars")
    p.room("caste_metal_store", ci[0], zp + tp / 2, ci[2], ci[3], y0, ya - 0.05, fixtures=1)
    return p


# ----------------------------------------------------------------------------------------------------------------------
def build() -> list:
    return [dalab_crucible_works(), xa_moonglass_furnace(), ind_rare_earth_separator(), ind_crucible_retort_works(),
            vern_brick_tile_kiln(), vern_crucible_works(), voth_crucible_kiln(), et_rare_earth_works(),
            ra_superconductor_delve(), lz_calamine_foundry()]


REQ_ROOMS = {
    "dalab_crucible_works": ("clay_intake", "kiln_hall", "cooling_store"),
    "xa_moonglass_furnace": ("batch_room", "furnace_hall", "annealing_store"),
    "ind_rare_earth_separator": ("ore_intake", "leaching_shed", "calcining_store"),
    "ind_crucible_retort_works": ("clay_intake", "forming_room", "kiln_room", "cooling_store"),
    "vern_brick_tile_kiln": ("clay_moulding", "drying_hacks", "kiln_room", "stacking_yard"),
    "vern_crucible_works": ("clay_intake", "drying_loft", "kiln_room", "cooling_store"),
    "voth_crucible_kiln": ("clay_store", "kiln_hall", "cooling_dispatch", "clay_court"),
    "et_rare_earth_works": ("ore_room", "leaching_hall", "calcining_room", "oxide_store"),
    "ra_superconductor_delve": ("tool_issue", "delve_head", "sorting_store"),
    "lz-calamine-foundry": ("calcining_intake", "cementation_hall", "casting_floor", "caste_metal_store"),
}


def check(pieces, meta_path: Path) -> None:
    import json
    doc = json.loads(meta_path.read_text(encoding="utf-8"))
    for p in pieces:
        pm = doc["prototypes"][f"{p.key}#0"]
        doors = [x for x in pm["lighting"]["portals"] if x["kind"] == "door"]
        assert len(doors) >= 3, f"{p.key}: {len(doors)} doors"
        min_h = 3.6 if p.culture == "dalab" else 2.2
        for d_ in doors:
            assert d_["h"] >= min_h - 1e-3, f"{p.key}: door {d_['id']} only {d_['h']} m (min {min_h})"
            assert d_["w"] >= 0.9, f"{p.key}: door {d_['id']} only {d_['w']} m wide"
        assert pm["tris"] <= 40000, f"{p.key}: {pm['tris']} tris"
        assert abs(pm["lighting"]["bounds"][1]) < 0.005
        names = {r["name"] for r in pm["rooms"]}
        for need in REQ_ROOMS[p.key]:
            assert need in names, f"{p.key}: no {need} room"
        io = pm.get("io") or {}
        assert pm["venue"] == "workshop" and io.get("inputs") and io.get("outputs") and io.get("station") and io.get("ruling")
        assert not pm.get("laneDropped"), f"{p.key}: fittings dropped from door lanes: {pm.get('laneDropped')}"
        print(f"  ok {p.key} ({pm['culture']}): {pm['w']}x{pm['d']}x{pm['h']} m, {pm['tris']} tris, {len(doors)} doors, "
              f"rooms {[r['name'] for r in pm['rooms']]}")


if __name__ == "__main__":
    ps = build()
    if "--dry" in sys.argv:
        bad = sorted({f"{sp.name}:{sp.lib_id}" for p in ps for sp in p.mats.values() if not K.lib_ok(sp.lib_id)})
        print("unusable library folders:", bad)
        for p in ps:
            c = p.compile()
            m = c["meta"]
            print(f"  {p.key}: {m['w']}x{m['d']}x{m['h']} m, {sum(len(x['idx']) // 3 for x in c['prims'])} tris, "
                  f"{len([q for q in p.portals if q['kind'] == 'door'])} doors, {len(p.rooms)} rooms, "
                  f"moved {m.get('laneMoved', [])} dropped {m.get('laneDropped', [])}")
        sys.exit(0)
    glb, meta = K.write_pack(PACK, ps, title="Industry: furnaces, kilns and vats (workshop I/O chains)", culture="mixed")
    check(ps, meta)
    print(f"{PACK} OK")
