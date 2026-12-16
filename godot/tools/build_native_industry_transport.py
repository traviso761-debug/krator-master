#!/usr/bin/env python3
"""
godot/tools/build_native_industry_transport.py -- the `industry-transport` native building pack: workshop I/O chains for
transport and trade (core/region/CONTINENTAL-SCOPE.md rulings #26, #29, #31, #44, #47, #57, #68, #71, #105), each piece
enterable, with its working interior laid out in the order the goods move through it.

  vern_cable_oil_rig       iziz-vernacular  Forgemasters' shallow cable-tool rig: engine house (boiler, steam engine) and
                                            tool-dresser's shop, the derrick floor (band wheel, walking beam, bull wheel,
                                            the 17 m derrick), crude stock tanks (#44)
  trade_date_press         yuni             date-honey press (madbasa with its channelled floor), boiling room, jar store,
                                            the walled date court; syrup and vinegar, no alcohol (#71)
  yt_prohibition_gate      yeti             White Pass toll and dry-law inspection post: vaulted gate passage between a
                                            domed toll house and a domed inspection hall with its barred seizure cage (#71)
  tal_transfer_serai       talia            1.55 atm foothill transfer serai: Longcrawler bay with its inside transfer dock,
                                            mule stables, pannier store, tally office, lung-salt depot, drovers' lodging
                                            upstairs (#105, #29, #80)
  br_foothill_transfer_pen beast-riders     the 1.60 atm hand-off: segmented barrel-vaulted Longcrawler shed with the
                                            transfer dock between crawler lane and mule lane, the mule pen, tally hut (#29)
  br_landcrab_jetty        beast-riders     the Land-Crab tribe's mangrove-stilt jetty: carapace-roofed crab stalls and
                                            salvage store, the crab ramp, a tidal crab pen, pincer standards (#31)
  br_flyer_elevator_tree   beast-riders     the buttress-root winch house, guide tower and cage elevator, the helical stair
                                            round the trunk to the crown deck and its bough-landing house (#26)
  hl_rep_nauen_boatyard    highlands-rep.   Nauen lake-barge building shed with a hull on the stocks, joinery store and
                                            the mould loft upstairs (#57)
  hl_rep_lake_quay         highlands-rep.   stone lake quay: harbour/weigh office, bonded transit shed, quay crane (#57)
  yu_customs_gate          yuni             the Caravan Gate and the Aʿyān hawāla clearinghouse: customs hall, gate passage,
                                            counting room, strongroom, brokers' gallery and gate chamber upstairs (#47/#68)

Nothing skipped: no kit (godot/data/kits/*.glb.json) or native pack has these keys or the same function for the same
culture (nearest: highlands-republican hl_rep_hull_yard is a hull-BREAKER's salvage yard; beast-riders
br_bldg_river_landing is a river cargo landing and br_tent_crawler_shed a camp tent; talia tal_caravanserai is lodging).

Run:  python godot/tools/build_native_industry_transport.py [--dry]
"""
from __future__ import annotations

import dataclasses
import math
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import _native_building_kit as K  # noqa: E402
from _native_building_kit import Opening, Piece, style, rot_x, rot_y, rot_z  # noqa: E402

PACK = "industry-transport"
PI = math.pi
TAU = 2 * math.pi
CS = "core/region/CONTINENTAL-SCOPE.md"
RIDE = "KIT-RIDE-ALONG-BUILDINGS.md"

# pack-wide process materials (library folder, tint, keep, tile m, rough bias, metallic); named "tr.<role>"
XMATS = {
    "rust": ("metal.rust.plate", (0.66, 0.44, 0.32), 0.7, 1.6, 0.0, 0.45),
    "rope": ("fibre.rope", (0.78, 0.68, 0.50), 0.7, 0.6, 0.0, 0.0),
    "brass": ("metal.brass.burnished", (1.0, 1.0, 1.0), 0.8, 0.8, -0.05, 0.85),
    # fibre.wicker's albedo is a cane lattice keyed on magenta (#FF00FF, no cut-out mask yet): keep 0 bakes the tint
    # alone so no pink shows; reed.mat.woven would be the next choice
    "wicker": ("fibre.wicker", (0.80, 0.68, 0.48), 0.0, 0.8, 0.0, 0.0),
    "coal": ("rock.coal", (1.0, 1.0, 1.0), 0.85, 1.0, 0.0, 0.0),
    "straw": ("straw.bedding", (1.0, 1.0, 1.0), 0.85, 1.4, 0.0, 0.0),
    "dates": ("food.crust", (0.46, 0.24, 0.12), 0.6, 0.6, -0.1, 0.0),
    "salt": ("ground.gypsum.crust", (0.96, 0.84, 0.82), 0.7, 1.2, 0.0, 0.0),
    "palm": ("weave.matting.palm", (0.86, 0.74, 0.52), 0.75, 1.2, 0.0, 0.0),
    "mangrove": ("bark.mangrove", (1.0, 1.0, 1.0), 0.85, 1.6, 0.0, 0.0),
    "shell_red": ("organic.chitin.shingle", (0.62, 0.17, 0.12), 0.6, 1.4, -0.1, 0.0),
    "shell_orange": ("organic.chitin.shingle", (0.90, 0.46, 0.16), 0.6, 1.4, -0.1, 0.0),
    "bark": ("bark.ironbark", (0.62, 0.52, 0.42), 0.8, 2.4, 0.0, 0.0),
    "tar": ("wood.tarred", (0.30, 0.26, 0.22), 0.7, 1.6, 0.0, 0.0),
}

# culture sets the kernel has no preset for (lib, tint, keep, tile, rough bias, metallic, res); named "<culture>.<role>"
# Beast Riders: Girder's palette (kits/beast-riders/src/50-br-mounts.js, materials.json): tarred stave walls on a stone
# footing, steep shingle hips with verdigris hip ribs and a red lacquer eave band, carved timber, stable-yard ground
BR_MATS = {
    "wall": ("wood.medieval_wood", (0.50, 0.38, 0.27), 0.65, 1.6, 0.0, 0.0, 1024),
    "wall_in": ("wood.weathered_brown_planks", (0.60, 0.47, 0.34), 0.7, 1.6, 0.0, 0.0, 1024),
    "plinth": ("rock.rock_face", (0.60, 0.58, 0.54), 0.8, 2.4, 0.0, 0.0, 1024),
    "trim": ("wood.lacquer.crimson", (0.54, 0.18, 0.16), 0.6, 1.2, 0.0, 0.0, 512),
    "band": ("metal.bronze.verdigris", (0.80, 0.95, 0.90), 0.85, 1.0, 0.0, 0.5, 512),
    "roof": ("roof.shingle", (0.44, 0.38, 0.30), 0.75, 1.6, 0.0, 0.0, 1024),
    "timber": ("wood.medieval_wood", (0.40, 0.30, 0.21), 0.65, 1.6, 0.0, 0.0, 512),
    "plank": ("wood.weathered_brown_planks", (0.55, 0.42, 0.30), 0.7, 1.6, 0.0, 0.0, 512),
    "floor": ("wood.old_wooden_floor_02", (0.50, 0.40, 0.30), 0.7, 2.0, 0.0, 0.0, 1024),
    "paving": ("ground.stable.yard", (1.0, 1.0, 1.0), 0.85, 2.4, 0.0, 0.0, 1024),
}
# Yeti (Khaayken): kits/yeti/materials.json -- dry slab stone, pycrete domes, sewn-hide linings, soapstone, larch
YT_MATS = {
    "wall": ("stone.corbel.slab", (0.78, 0.78, 0.78), 0.8, 2.0, 0.0, 0.0, 1024),
    "wall_in": ("hide.panels.sewn", (0.74, 0.60, 0.46), 0.7, 1.6, 0.0, 0.0, 1024),
    "plinth": ("stone.corbel.slab", (0.62, 0.62, 0.62), 0.8, 2.0, 0.0, 0.0, 1024),
    "trim": ("stone.soapstone", (0.66, 0.68, 0.66), 0.8, 1.0, 0.0, 0.0, 512),
    "roof": ("ice.pycrete", (0.90, 0.90, 0.90), 0.7, 1.5, 0.0, 0.0, 1024),
    "band": ("wood.carved", (0.56, 0.40, 0.28), 0.6, 1.2, 0.0, 0.0, 512),
    "timber": ("wood.softwood", (0.52, 0.40, 0.29), 0.7, 1.6, 0.0, 0.0, 512),
    "plank": ("wood.softwood", (0.62, 0.50, 0.36), 0.7, 1.6, 0.0, 0.0, 512),
    "floor": ("paving.flagstone", (0.62, 0.62, 0.60), 0.75, 2.0, 0.0, 0.0, 1024),
}


def use(p: Piece, *roles: str) -> None:
    for r in roles:
        lib, tint, keep, tile, rb, met = XMATS[r]
        p.add_mat(r, K.PBRMatSpec(name=f"tr.{r}", lib_id=lib, tint=tint, keep=keep, rough_bias=rb, metallic=met,
                                  tile_m=tile, wrap_repeat=True, double_sided=True, out_res=512))


def set_mats(p: Piece, culture: str, table: dict) -> None:
    for role, m in table.items():
        p.add_mat(role, K._spec_from(culture, role, K._m(*m)))


def br_style():
    return style("beast-riders", wall_t=0.26, storey_h=3.4, upper_h=3.0, door_h=2.7, door_w=1.3, roof="hip", pitch_deg=48,
                 overhang=0.6, parapet_h=0.0, plinth_h=0.35, cornice=False, batter=0.0, window=(0.7, 0.8, 1.2, False),
                 arch_doors=False, palette=("#6e5238", "#8a2f2a", "#2f6a5a", "#b08432"),
                 ornament="red lacquer eave band, verdigris hip ribs, beast-head finials")


def src(key: str, rulings: str, extra: str = "") -> str:
    return f"{CS} {rulings}; {RIDE} ({key}){(' ' + extra) if extra else ''}"


def new(key: str, st, name: str, source: str, io: dict, venue: str = "workshop", family: str = "workshop",
        types=None, culture=None, wealth: float = 0.5) -> Piece:
    p = Piece(key, st, venue, source, name=name, family=family, types=types or [venue, family, "transport"],
              wealth=wealth, culture=culture)
    p.io = io
    return p


# ----------------------------------------------------------------------------------------------------------------------
# walls by OUTER rectangle, openings at absolute positions (the industry-furnaces convention)
# ----------------------------------------------------------------------------------------------------------------------
def walls(p: Piece, ox0, oz0, ox1, oz1, h, t=None, front=(), back=(), left=(), right=(), skip=(), role="wall",
          y0=None, bat=None, probe=True, noprobe=()):
    """A block's walls by its OUTER rectangle. Openings are (abs, Opening): abs = x on front/back, z on left/right.
    Front/back run the full width; left/right fit between them (or reach the outer edge where front/back is skipped).
    `bat` = {side: batter} (default: the style's)."""
    st = p.style
    t = st.wall_t if t is None else t
    bat = bat if bat is not None else {}
    cz1, cz0, cx0, cx1 = oz1 - t / 2, oz0 + t / 2, ox0 + t / 2, ox1 - t / 2
    mx = (ox0 + ox1) / 2

    def conv(lst, mid, sign):
        return [dataclasses.replace(o, u=sign * (a - mid)) for a, o in lst]

    def b(side):
        return bat.get(side, bat.get("all"))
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
    """A partition along z at x; doors (z, Opening): out=+1 walks from -x into +x."""
    mid = (iz0 + iz1) / 2
    p.wall((x, iz0), (x, iz1), h, t, y0, [dataclasses.replace(o, u=z - mid) for z, o in doors], role, 0.0, probe=False)


def zpart(p: Piece, z, ix0, ix1, h, doors=(), t=0.28, role="wall_in", y0=None):
    """A partition along x at z; doors (x, Opening): out=-1 walks from -z into +z."""
    mid = (ix0 + ix1) / 2
    p.wall((ix0, z), (ix1, z), h, t, y0, [dataclasses.replace(o, u=x - mid) for x, o in doors], role, 0.0, probe=False)


def door(w=None, h=None, out=1, style=None, approach=2.4, inside=1.8, arch=None, locked=False):
    return Opening(0.0, w=w, h=h, kind="door", out=out, style=style, approach=approach, inside=inside, arch=arch,
                   locked=locked)


def gate(w=None, h=None, out=1, approach=2.4, inside=1.8, style="banded"):
    return Opening(0.0, w=w, h=h, kind="gate", out=out, approach=approach, inside=inside, style=style, pair=True)


def arch(w=None, h=None, out=1, approach=2.4, inside=1.4):
    return Opening(0.0, w=w, h=h, kind="arch", out=out, approach=approach, inside=inside)


def win(sill=None, w=None, h=None, grille=False, shutters=False, arch_=None):
    return Opening(0.0, w=w, h=h, sill=sill or 0.0, kind="window", grille=grille, shutters=shutters, arch=arch_)


def hole(w, h, sill=0.0):
    return Opening(0.0, w=w, h=h, sill=sill, kind="hole", frame=False)


def band(p: Piece, ox0, oz0, ox1, oz1, y, h=0.3, sides=("front", "back", "left", "right"), batter=None, role="band"):
    bt = p.style.batter if batter is None else batter
    ins = bt * (y + h)
    p.band(ox0 + ins, oz0 + ins, ox1 - ins, oz1 - ins, y, h, proj=0.025 + bt * h, role=role, sides=sides)


def _at(x, y, z, ry):
    R = rot_y(ry)

    def at(lx, ly, lz):
        v = R @ np.array([lx, ly, lz], np.float64)
        return (x + float(v[0]), y + float(v[1]), z + float(v[2]))
    return at


# ----------------------------------------------------------------------------------------------------------------------
# shared detail helpers
# ----------------------------------------------------------------------------------------------------------------------
def heap(p: Piece, role, x, z, r, h, y=0.0, name="heap", n=10):
    with p.fitting(name):
        p.lathe(role, [(r, 0.0), (r * 0.8, h * 0.45), (r * 0.42, h * 0.85), (0.0, h)], x, y, z, n=n)
        p._collide_box((x, y + h / 2, z), (r * 1.4, h, r * 1.4), None)


def rope_coil(p: Piece, x, z, y, r=0.42, n=3, axis="y"):
    with p.fitting("rope coil"):
        for k in range(n):
            p.mb.add_torus("rope", r - 0.03 * k, 0.065, n_maj=14, n_min=5, axis=axis,
                           offset=(x, y + 0.065 + 0.12 * k, z))
        p._collide_box((x, y + 0.2, z), (2 * r + 0.1, 0.4, 2 * r + 0.1), None)


def basket(p: Piece, x, z, y, r=0.28, h=0.45):
    p.lathe("wicker", [(r * 0.8, 0.0), (r, h), (r - 0.03, h), (r * 0.78, 0.04), (0.0, 0.04)], x, y, z, n=10)


def panniers(p: Piece, x, z, y, n=3, ry=0.0, name="panniers"):
    with p.fitting(name):
        at = _at(x, y, z, ry)
        for k in range(n):
            q = at(-0.35 * (n - 1) + 0.7 * k, 0.0, 0.0)
            basket(p, q[0], q[2], y, 0.3, 0.55)
        p._collide_box((x, y + 0.28, z), (0.7 * n + 0.1, 0.56, 0.7), rot_y(ry))


def steelyard(p: Piece, x, z, ry=0.0, y=None, w=1.8, h=2.5):
    """A weighing frame: two posts and a head beam; the iron steelyard hangs from it on a hook, a pan on chains at the
    short arm, the poise on the long arm."""
    y = p.y0 if y is None else y
    at = _at(x, y, z, ry)
    with p.fitting("steelyard"):
        for s in (-1, 1):
            p.box("timber", at(s * w / 2, h / 2, 0), (0.14, h, 0.14), ry=ry)
            p.box("timber", at(s * w / 2, 0.06, 0), (0.16, 0.12, 0.7), ry=ry, collide=False)
        p.box("timber", at(0, h + 0.07, 0), (w + 0.3, 0.16, 0.18), ry=ry)
        p.tube("metal", at(0, h, 0), at(0, h - 0.5, 0), 0.012, n=4)
        p.box("metal", at(0.25, h - 0.55, 0), (1.3, 0.05, 0.05), ry=ry, collide=False)
        for s in (-1, 1):
            p.tube("metal", at(-0.3, h - 0.55, 0), at(-0.3 + s * 0.22, h - 1.4, 0), 0.006, n=3)
        p.cyl("bronze", *at(-0.3, h - 1.45, 0), 0.26, 0.05, n=12, collide=False)
        p.sphere("metal", at(0.75, h - 0.68, 0), 0.07, n=8)
        p._collide_box(at(0, h / 2, 0), (w + 0.2, h, 0.3), rot_y(ry))


def sun_orb(p: Piece, x, y, z, r=0.42, facing=(0, 1)):
    """An Imperial brass Sun-Orb medallion on a wall face (facing = outward (nx, nz))."""
    nx, nz = facing
    yaw = math.atan2(nx, nz)
    R = rot_y(yaw) @ rot_x(PI / 2)
    p.mb.add_cylinder("brass", r, r, 0.06, n_seg=20, center=(x + nx * 0.03, y, z + nz * 0.03), rot=R)
    for k in range(10):
        a = TAU * k / 10
        dx, dy = math.cos(a), math.sin(a)
        c = (x + nx * 0.03 + nz * dx * (r + 0.16), y + dy * (r + 0.16), z + nz * 0.03 - nx * dx * (r + 0.16))
        p.box("brass", c, (0.06, 0.24, 0.03), rot=rot_y(yaw) @ rot_z(-a + PI / 2), collide=False)


def finial(p: Piece, x, y, z, dx, dz, s=1.0, role="timber"):
    """Girder's beast-head finial: a neck rising out along (dx, dz), then the head."""
    qx, qy, qz = x + dx * 0.7 * s, y + 1.1 * s, z + dz * 0.7 * s
    p.tube(role, (x - dx * 0.2 * s, y - 0.1, z - dz * 0.2 * s), (qx, qy, qz), 0.11 * s, n=6)
    p.tube(role, (qx, qy - 0.05 * s, qz), (qx + dx * 0.55 * s, qy + 0.12 * s, qz + dz * 0.55 * s), 0.13 * s, n=6)


def br_hip(p: Piece, x0, z0, x1, z1, y, pitch=None):
    """A Beast Rider hall roof: steep shingle hip, verdigris hip ribs, the red lacquer eave band, beast-head finials."""
    st = p.style
    pd = st.pitch_deg if pitch is None else pitch
    yr = p.roof_hip(x0, z0, x1, z1, y, pitch=pd, ridge_role="band")
    oh = st.overhang
    ye = y - oh * math.tan(math.radians(pd))
    ex0, ex1, ez0, ez1 = x0 - oh, x1 + oh, z0 - oh, z1 + oh
    bh = 0.24
    p.box("trim", ((ex0 + ex1) / 2, ye + 0.02, ez1 + 0.05), (ex1 - ex0 + 0.2, bh, 0.1), collide=False)
    p.box("trim", ((ex0 + ex1) / 2, ye + 0.02, ez0 - 0.05), (ex1 - ex0 + 0.2, bh, 0.1), collide=False)
    p.box("trim", (ex0 - 0.05, ye + 0.02, (ez0 + ez1) / 2), (0.1, bh, ez1 - ez0), collide=False)
    p.box("trim", (ex1 + 0.05, ye + 0.02, (ez0 + ez1) / 2), (0.1, bh, ez1 - ez0), collide=False)
    W, D = x1 - x0, z1 - z0
    cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
    rl = abs(W - D) / 2
    top = yr + 0.16 / math.cos(math.radians(pd))
    if rl < 0.3:
        p.cyl("band", cx, top - 0.1, cz, 0.12, 1.1, r_top=0.03, n=8, collide=False)
        p.sphere("trim", (cx, top + 0.45, cz), 0.16, n=8)
    elif W >= D:
        for s in (-1, 1):
            finial(p, cx + s * rl, top, cz, s, 0.0, 0.9)
    else:
        for s in (-1, 1):
            finial(p, cx, top, cz + s * rl, 0.0, s, 0.9)
    return yr


def crow_steps(p: Piece, a0, a1, c, y, pitch_deg, axis="z", n=4, t=None, role="trim"):
    """Crow-stepped gable copings (the Republic's): over a gable end wall spanning a0..a1 (x when the ridge runs along
    z, z when it runs along x) on the wall centre line c, eaves at y."""
    t = p.style.wall_t if t is None else t
    half = (a1 - a0) / 2
    cm = (a0 + a1) / 2
    tp = math.tan(math.radians(pitch_deg))
    for s in (-1, 1):
        for k in range(n):
            d_out = half - half * k / n
            d_in = half - half * (k + 1) / n
            top = y + (half - d_in) * tp + 0.32
            bot = y + (half - d_out) * tp - 0.12
            mid = cm + s * (d_out + d_in) / 2
            sz = (d_out - d_in) + 0.02
            if axis == "z":
                p.box(role, (mid, (top + bot) / 2, c), (sz, top - bot, t + 0.06), collide=False)
            else:
                p.box(role, (c, (top + bot) / 2, mid), (t + 0.06, top - bot, sz), collide=False)
    ytop = y + half * tp
    if axis == "z":
        p.box(role, (cm, ytop + 0.25, c), (0.7, 0.9, t + 0.1), collide=False)
    else:
        p.box(role, (c, ytop + 0.25, cm), (t + 0.1, 0.9, 0.7), collide=False)


def torons(p: Piece, a, b, nrm, ys, avoid=(), step=1.15, out=0.32, length=0.55, batter=0.0):
    """Sudano-Sahelian toron beams: rows of timber stubs standing out of a wall's outer face a->b (outward nrm)."""
    L = math.hypot(b[0] - a[0], b[1] - a[1])
    d = ((b[0] - a[0]) / L, (b[1] - a[1]) / L)
    n = max(1, int(L / step))
    for yy in ys:
        ins = batter * yy
        for k in range(n):
            u = (k + 0.5) * L / n
            if any(u0 - 0.25 < u < u1 + 0.25 for u0, u1 in avoid):
                continue
            px = a[0] + d[0] * u + nrm[0] * (out - length / 2 - ins)
            pz = a[1] + d[1] * u + nrm[1] * (out - length / 2 - ins)
            sz = (0.11, 0.11, length) if abs(nrm[1]) > 0.5 else (length, 0.11, 0.11)
            p.box("trim", (px, yy, pz), sz, collide=False)


def pinnacle(p: Piece, x, z, y, h=1.1, r=0.32):
    p.cyl("wall", x, y, z, r, h, r_top=r * 0.35, n=8, collide=False)
    p.sphere("wall_in", (x, y + h + 0.08, z), 0.11, n=8)


def pilaster(p: Piece, x, z_face, top, nz, w=0.7, d=0.55, batter=0.0, pin=True):
    """A buttress pilaster standing on the ground against a (battered) wall face at z_face (outward nz = +-1), rising
    to `top` and crowned with a pinnacle."""
    back = z_face - nz * batter * top - nz * 0.02
    front = z_face + nz * d
    cz = (back + front) / 2
    p.box("wall", (x, top / 2, cz), (w, top, abs(front - back)))
    if pin:
        pinnacle(p, x, cz, top, 1.0, w * 0.42)


def shell(p: Piece, role, cx, cz, a, b, y, rise, e=3.5, n=36, rings=7, rim_role=None):
    """A superellipse carapace shell (|x/a|^e + |z/b|^e = 1 at the rim y, crown at y + rise), faceted like plates,
    world-metre planar UVs; one surface (the materials are double-sided). Optional rim tube."""
    inv = 1.0 / max(p.mats[role].tile_m, 0.05)

    def rim(th):
        c, s = math.cos(th), math.sin(th)
        r = (abs(c) ** e + abs(s) ** e) ** (-1.0 / e)
        return r * c, r * s
    grid = []
    for j in range(rings):
        tt = j / rings
        f = math.cos(tt * PI / 2)
        yy = y + rise * math.sin(tt * PI / 2)
        grid.append([(cx + a * f * rim(TAU * i / n)[0], yy, cz + b * f * rim(TAU * i / n)[1]) for i in range(n)])
    apex = (cx, y + rise, cz)
    tris = []
    for j in range(rings - 1):
        for i in range(n):
            i2 = (i + 1) % n
            tris.append((grid[j][i], grid[j][i2], grid[j + 1][i2]))
            tris.append((grid[j][i], grid[j + 1][i2], grid[j + 1][i]))
    for i in range(n):
        tris.append((grid[-1][i], grid[-1][(i + 1) % n], apex))
    P, N, U, I = [], [], [], []
    for tri in tris:
        q = [np.array(v, np.float64) for v in tri]
        nn = np.cross(q[1] - q[0], q[2] - q[0])
        ln = np.linalg.norm(nn)
        if ln < 1e-9:
            continue
        nn /= ln
        if nn[1] < 0:
            nn = -nn
            q = [q[0], q[2], q[1]]
        base = len(P)
        for v in q:
            P.append(v)
            N.append(nn)
            U.append((v[0] * inv, v[2] * inv))
        I.extend([base, base + 1, base + 2])
    p.mb.add_raw(role, np.array(P, np.float32), np.array(N, np.float32), np.array(U, np.float32), np.array(I, np.uint32))
    p._collide_box((cx, y + rise * 0.45, cz), (a * 1.5, rise * 0.9, b * 1.5), None)
    if rim_role:
        pts = [grid[0][i] for i in range(n)] + [grid[0][0]]
        p.mb.add_polyline_tube(rim_role, pts, 0.07, n_seg=6)


def helix_stair(p: Piece, cx, cz, r_in, r_out, y0, y1, a0, rise=0.19, tread=0.29, role="plank", rail_role="timber"):
    """A helical stair round a trunk (angle 0 = +z, pi/2 = +x, climbing with the angle): solid treads 0.32 m thick,
    an outer rail on posts, struts back to the trunk. Returns (angle of the top step, da per step, step rise)."""
    nst = int(math.ceil((y1 - y0) / rise))
    rs = (y1 - y0) / nst
    rm = (r_in + r_out) / 2
    da = tread / rm
    wt = da * r_out + 0.03
    posts = []
    for k in range(nst):
        a = a0 + (k + 0.5) * da
        top = y0 + (k + 1) * rs
        bot = max(0.0, top - 0.32)
        c = (cx + rm * math.sin(a), (top + bot) / 2, cz + rm * math.cos(a))
        p.box(role, c, (wt, top - bot, r_out - r_in), ry=a)
        if k % 3 == 0:
            rp = r_out - 0.07
            posts.append((cx + rp * math.sin(a), top, cz + rp * math.cos(a)))
        if k % 4 == 2 and top > 1.4:
            s0 = (cx + (r_in - 0.3) * math.sin(a), top - 1.25, cz + (r_in - 0.3) * math.cos(a))
            s1 = (cx + (r_out - 0.2) * math.sin(a), top - 0.33, cz + (r_out - 0.2) * math.cos(a))
            p.tube(rail_role, s0, s1, 0.06, n=6)
    for q in posts:
        p.tube(rail_role, q, (q[0], q[1] + 1.0, q[2]), 0.035, n=5)
    for qa, qb in zip(posts[:-1], posts[1:]):
        p.tube(rail_role, (qa[0], qa[1] + 1.0, qa[2]), (qb[0], qb[1] + 1.0, qb[2]), 0.03, n=5)
    return a0 + nst * da, da, rs


def root_fin(p: Piece, cx, cz, ang, r0=2.9, r1=7.2, h=3.4, w0=0.56, w1=0.24, role="bark"):
    """A buttress root: a tapering wedge from the trunk out along angle `ang` (0 = +z)."""
    def P(r, y, t):
        return (cx + r * math.sin(ang) + t * math.cos(ang), y, cz + r * math.cos(ang) - t * math.sin(ang))
    V = [P(r0, 0.0, -w0 / 2), P(r0, 0.0, w0 / 2), P(r1, 0.0, -w1 / 2), P(r1, 0.0, w1 / 2), P(r0 - 0.1, h, -w0 * 0.32),
         P(r0 - 0.1, h, w0 * 0.32)]
    p.solid(role, V, [(0, 1, 3, 2), (4, 5, 3, 2), (0, 1, 5, 4), (0, 2, 4), (1, 3, 5)])
    rm = (r0 + r1) / 2
    p._collide_box((cx + rm * math.sin(ang), h * 0.3, cz + rm * math.cos(ang)), (w0, h * 0.6, r1 - r0), rot_y(ang))


def wheel(p: Piece, role, c, r, axis, spokes=8, minor=0.07, hub=0.14, shaft=None):
    """A spoked wheel (rim torus, spokes, hub) about `axis` ('x' or 'z') at c."""
    p.mb.add_torus(role, r, minor, n_maj=24, n_min=6, axis=axis, offset=c)
    for k in range(spokes):
        a = TAU * k / spokes
        e = (0.0, r * math.cos(a), r * math.sin(a)) if axis == "x" else (r * math.cos(a), r * math.sin(a), 0.0)
        p.tube(role, c, (c[0] + e[0], c[1] + e[1], c[2] + e[2]), 0.035, n=4)
    Ra = rot_z(PI / 2) if axis == "x" else rot_x(PI / 2)
    p.mb.add_cylinder(role, hub, hub, 0.3, n_seg=10, center=c, rot=Ra)
    if shaft:
        p.mb.add_cylinder("metal", 0.06, 0.06, shaft, n_seg=8, center=c, rot=Ra)


# ======================================================================================================================
# 1. vern_cable_oil_rig (iziz-vernacular) -- Ruling #44
# ======================================================================================================================
def vern_cable_oil_rig() -> Piece:
    st = style("iziz-vernacular")
    p = new("vern_cable_oil_rig", st, "Forgemasters' cable-tool oil rig",
            src("vern_cable_oil_rig", "Ruling #44 (Imperial Forgemasters drill the shallow wells; licensed Geomancers the "
                "deep); core/region/GEOMANCER-SCOPE.md (shallow cable-tool wells <= 120 m)", "s3.5 iziz-vernacular"),
            {"ruling": "Ruling #44 (CONTINENTAL-SCOPE: Empire of Iziz two-tier oil -- Forgemasters sink shallow cable-tool "
                       "wells <= 120 m into surface seeps; deep high-pressure wells are the licensed Geomancers')",
             "inputs": ["firewood", "coal", "boiler-water", "drilling-line", "iron-bits", "casing-iron", "barrel-staves"],
             "outputs": ["crude-oil", "brine"], "station": "cable_tool_derrick"},
            family="oil_rig", types=["workshop", "oil_rig", "industry", "transport"])
    use(p, "rust", "rope", "coal", "tar")
    t = st.wall_t
    ox0, oz0, ox1, oz1 = -10.5, -4.5, -2.5, 4.5
    y0 = p.ground_slab(ox0 - 0.15, oz0 - 0.15, ox1 + 0.15, oz1 + 0.15)
    H = 4.2
    ix0, iz0, ix1, iz1 = walls(p, ox0, oz0, ox1, oz1, H,
                               front=[(-4.0, door(style="banded")), (-9.2, win()), (-6.6, win())],
                               back=[(-6.5, door(style="plank")), (-9.0, win())],
                               left=[(2.4, win()), (-2.4, win())],
                               right=[(3.2, door()), (1.3, hole(0.8, 2.8, 0.2))])
    zpart(p, 0.0, ix0, ix1, H, [(-7.6, door(w=1.0, approach=1.4, inside=1.4))], t=0.24)
    ytop = y0 + H
    p.roof_gable(ox0, oz0, ox1, oz1, ytop, axis="z")
    band(p, ox0, oz0, ox1, oz1, ytop - 0.45, 0.24)
    # engine room: boiler on its brick setting, the stack through the roof, steam engine and flywheel
    with p.fitting("boiler"):
        p.box("trim", (-8.6, y0 + 0.45, 2.9), (3.1, 0.9, 1.5))
        p.mb.add_cylinder("rust", 0.68, 0.68, 2.8, n_seg=16, center=(-8.6, y0 + 1.5, 2.9), rot=rot_z(PI / 2))
        p.box("metal", (-7.08, y0 + 0.5, 2.9), (0.06, 0.45, 0.6), collide=False)
        p.box("liquid", (-7.04, y0 + 0.5, 2.9), (0.02, 0.32, 0.42), collide=False)
        p.cyl("bronze", -8.2, y0 + 2.15, 2.9, 0.12, 0.35, n=8, collide=False)
    p.tube("metal", (-7.6, y0 + 2.1, 2.9), (-5.1, y0 + 1.6, 1.3), 0.05, n=6)
    p.box("trim", (-9.75, (y0 + 9.0) / 2, 2.9), (0.7, 9.0 - y0, 0.7))
    p.box("trim", (-9.75, 9.06, 2.9), (0.86, 0.12, 0.86), collide=False)
    with p.fitting("steam engine"):
        p.box("trim", (-5.1, y0 + 0.3, 1.3), (1.9, 0.6, 0.7))
        p.mb.add_cylinder("metal", 0.3, 0.3, 0.8, n_seg=12, center=(-5.6, y0 + 0.95, 1.3), rot=rot_z(PI / 2))
        p.box("metal", (-4.6, y0 + 0.82, 1.3), (0.8, 0.08, 0.3), collide=False)
        for zz in (0.75, 1.85):
            p.box("trim", (-3.9, y0 + 0.65, zz), (0.4, 1.3, 0.3))
        p.mb.add_cylinder("metal", 0.07, 0.07, 1.4, n_seg=8, center=(-3.9, y0 + 1.25, 1.3), rot=rot_x(PI / 2))
        wheel(p, "metal", (-3.9, y0 + 1.25, 1.3), 0.75, "z", spokes=6, minor=0.08)
        p._collide_box((-4.6, y0 + 1.0, 1.3), (2.8, 2.0, 1.2), None)
    heap(p, "coal", -9.4, 1.1, 0.55, 0.45, y0, "coal")
    # the drive belt through the wall slot to the band wheel
    for (ya, yb) in ((y0 + 1.25 + 0.75, y0 + 1.6 + 1.2), (y0 + 1.25 - 0.75, y0 + 1.6 - 1.2)):
        L = math.hypot(3.0, yb - ya)
        p.box("hide", (-2.4, (ya + yb) / 2, 1.3), (L, 0.014, 0.2), rot=rot_z(math.atan2(yb - ya, 3.0)), collide=False)
    p.room("engine_room", ix0, 0.12, ix1, iz1, y0, ytop - 0.05, fixtures=2)
    # tool-dresser's shop: forge (flue through the roof), bit rack, bench with bits
    p.forge(-9.2, -2.6, ry=PI / 2, flue_to=7.4)
    p.box("trim", (-9.2, 7.46, -2.6), (0.66, 0.12, 0.66), collide=False)
    with p.fitting("bit bench"):
        p.table(-4.6, -2.8, 2.0, 0.8, 0.85)
        for k in range(3):
            p.mb.add_cylinder("rust", 0.07, 0.07, 1.6, n_seg=8, center=(-4.6, y0 + 0.93, -3.0 + 0.2 * k), rot=rot_z(PI / 2))
    with p.fitting("bit rack"):
        p.rack(-3.15, -2.4, 1.6, 1.9, ry=PI / 2)
        for k in range(4):
            p.tube("rust", (-3.0, y0 + 0.05, -3.0 + 0.4 * k), (-3.1, y0 + 1.8, -3.0 + 0.4 * k), 0.06, n=6)
    rope_coil(p, -4.6, -0.9, y0, 0.45, 3)
    p.room("tool_dresser_shop", ix0, iz0, ix1, -0.12, y0, ytop - 0.05, fixtures=1)

    # ---- the derrick floor ----
    p.box("plank", (2.325, 0.1, 0.0), (9.35, 0.2, 9.0))
    yd = 0.2
    cx, cz = 3.0, 0.0
    b0, b1, ytopd = 2.3, 0.55, 17.0

    def hw(yy):
        return b0 - (b0 - b1) * (yy - yd) / (ytopd - yd)
    corners = [(-1, -1), (1, -1), (1, 1), (-1, 1)]
    for sx, sz in corners:
        p.tube("timber", (cx + sx * b0, yd, cz + sz * b0), (cx + sx * b1, ytopd, cz + sz * b1), 0.13, n=6)
    for yy in (2.8, 5.6, 8.4, 11.2, 14.0, 16.6):
        h_ = hw(yy)
        p.box("timber", (cx, yy, cz + h_), (2 * h_, 0.14, 0.14), collide=False)
        p.box("timber", (cx, yy, cz - h_), (2 * h_, 0.14, 0.14), collide=False)
        p.box("timber", (cx + h_, yy, cz), (0.14, 0.14, 2 * h_), collide=False)
        p.box("timber", (cx - h_, yy, cz), (0.14, 0.14, 2 * h_), collide=False)
    for ya, yb in ((yd + 0.3, 5.6), (5.6, 11.2)):
        ha, hb = hw(ya), hw(yb)
        for (s0, s1, fz) in ((-1, 1, -1), (1, -1, -1)):          # back face X
            p.tube("timber", (cx + s0 * ha, ya, cz + fz * ha), (cx + s1 * hb, yb, cz + fz * hb), 0.06, n=5)
        for fx in (-1, 1):                                       # side faces X
            for (s0, s1) in ((-1, 1), (1, -1)):
                p.tube("timber", (cx + fx * ha, ya, cz + s0 * ha), (cx + fx * hb, yb, cz + s1 * hb), 0.06, n=5)
    p.box("plank", (cx, ytopd + 0.07, cz), (1.7, 0.14, 1.7), collide=False)
    for sx, sz in corners:
        p.box("timber", (cx + sx * 0.8, ytopd + 0.55, cz + sz * 0.8), (0.08, 0.9, 0.08), collide=False)
    p.box("timber", (cx, ytopd + 0.4, cz), (0.9, 0.5, 0.3), collide=False)
    p.mb.add_torus("metal", 0.36, 0.05, n_maj=18, n_min=6, axis="x", offset=(cx, ytopd + 0.55, cz))
    p.ladder(cx - 0.85, cz - 0.42, yd, ytopd - 0.05)
    # casing head, the tool string on the drilling line, the temper screw under the walking beam
    p.cyl("rust", cx, yd, cz, 0.26, 0.55, n=12)
    p.cyl("metal", cx, yd + 0.55, cz, 0.32, 0.08, n=12, collide=False)
    p.mb.add_cylinder("rust", 0.11, 0.11, 1.7, n_seg=8, center=(cx, 2.0, cz))
    p.tube("metal", (cx, 2.85, cz), (cx, 4.15, cz), 0.04, n=6)
    p.tube("rope", (cx, 4.4, cz), (cx, ytopd + 0.2, cz), 0.022, n=5)
    # walking beam on the samson post; pitman down to the band-wheel crank
    for zz in (-0.32, 0.32):
        p.box("timber", (0.9, (yd + 4.1) / 2, zz), (0.3, 4.1 - yd, 0.24))
        p.tube("timber", (0.1, yd, zz * 2.4), (0.9, 3.2, zz), 0.07, n=5)
    p.box("timber", (1.05, 4.28, 0.0), (4.3, 0.36, 0.3))
    p.box("metal", (0.9, 4.06, 0.0), (0.4, 0.1, 0.8), collide=False)
    p.box("timber", (3.15, 4.28, 0.0), (0.4, 0.55, 0.34), collide=False)
    ybw = yd + 1.6
    p.tube("timber", (-0.45, ybw, 0.0), (-0.9, 4.12, 0.0), 0.07, n=6)
    # band wheel (belted from the engine), its shaft and crank
    for zz in (-0.15, 1.75):
        p.box("timber", (-0.9, (yd + ybw) / 2, zz), (0.32, ybw - yd, 0.3))
    wheel(p, "timber", (-0.9, ybw, 1.3), 1.2, "z", spokes=8, minor=0.08, hub=0.18)
    p.mb.add_cylinder("metal", 0.08, 0.08, 1.9, n_seg=8, center=(-0.9, ybw, 0.75), rot=rot_x(PI / 2))
    p.box("metal", (-0.68, ybw, 0.02), (0.5, 0.12, 0.08), collide=False)
    # bull wheel with the drilling line run up to the crown block
    for xx in (1.25, 4.75):
        p.box("timber", (xx, (yd + 1.6) / 2, -3.4), (0.3, 1.6 - yd, 0.3))
    for xx in (1.8, 4.2):
        wheel(p, "timber", (xx, 1.45, -3.4), 0.9, "x", spokes=6, minor=0.07)
    p.mb.add_cylinder("metal", 0.07, 0.07, 3.6, n_seg=8, center=(3.0, 1.45, -3.4), rot=rot_z(PI / 2))
    p.mb.add_cylinder("rope", 0.34, 0.34, 1.9, n_seg=12, center=(3.0, 1.45, -3.4), rot=rot_z(PI / 2))
    p.tube("rope", (3.0, 1.78, -3.4), (cx, ytopd + 0.55, cz - 0.38), 0.022, n=5)
    p.room("derrick_floor", -2.35, -4.5, 7.0, 4.5, yd, ytopd, enclosed=False, fixtures=0)
    # crude: the flow line to two stave stock tanks, filled barrels
    p.tube("rust", (cx + 0.3, 0.45, cz), (7.6, 0.45, -2.0), 0.07, n=6)
    p.tube("rust", (7.6, 0.45, -2.0), (7.6, 2.7, -2.0), 0.07, n=6)
    for (tx, tz, r, h) in ((8.85, -2.1, 1.45, 2.6), (8.85, 2.1, 1.25, 2.2)):
        p.vat(tx, tz, r, h, y=0.0, liquid=True, role="tar")
        p.ladder(tx - r - 0.12, tz, 0.0, h + 0.05, ry=PI / 2)
    for k in range(5):
        p.barrel(5.2 + 0.7 * (k % 3), 3.3 + 0.7 * (k // 3), y=yd)
    p.room("tank_yard", 7.0, -4.5, 10.4, 4.5, 0.0, 3.0, enclosed=False, fixtures=0)
    return p


# ======================================================================================================================
# 2. trade_date_press (yuni) -- Ruling #71: date syrup and vinegar, no alcohol
# ======================================================================================================================
def trade_date_press() -> Piece:
    st = style("yuni")
    p = new("trade_date_press", st, "Date-honey press (madbasa)",
            src("trade_date_press", "Ruling #71 (per-polity legality matrix: Yuni dry law -- the date press makes syrup "
                "and vinegar, never date wine or arak)", "s3.3 yuni YU_TRADES"),
            {"ruling": "Ruling #71 (CONTINENTAL-SCOPE: Yuni/Order dry rules -- the press is non-alcoholic: date syrup "
                       "(dibs) and date vinegar, no wine or arak); KIT-RIDE-ALONG s3.3 trade_date_press",
             "inputs": ["dates", "water", "firewood", "palm-fibre-sacks", "jars"],
             "outputs": ["date-syrup", "date-vinegar", "date-paste", "date-pits"], "station": "madbasa_press"},
            family="date_press", types=["workshop", "date_press", "food"])
    use(p, "dates", "palm", "wicker")
    t = st.wall_t
    bt = st.batter
    ox0, oz0, ox1, oz1 = -8.0, -6.0, 8.0, 1.0
    y0 = p.ground_slab(ox0 - 0.15, oz0 - 0.15, ox1 + 0.15, oz1 + 0.15)
    H = 3.7
    ix0, iz0, ix1, iz1 = walls(p, ox0, oz0, ox1, oz1, H,
                               front=[(-5.0, door(style="plank")), (0.3, door()), (5.3, door()),
                                      (-7.0, win()), (-1.5, win()), (2.0, win()), (7.0, win())],
                               back=[(-5.0, win(sill=2.2)), (1.8, win(sill=2.2)), (5.3, win(sill=2.2))],
                               left=[(-2.5, win())], right=[(-2.5, win())])
    xpart(p, -2.5, iz0, iz1, H, [(-3.8, door(w=1.0, approach=1.4, inside=1.4))])
    xpart(p, 2.8, iz0, iz1, H, [(-3.8, door(w=1.0, approach=1.4, inside=1.4))])
    ytop = y0 + H
    ins = bt * (ytop + 0.3)
    p.roof_flat(ox0 + ins, oz0 + ins, ox1 - ins, oz1 - ins, ytop)
    band(p, ox0, oz0, ox1, oz1, ytop - 0.75, 0.32)
    for xx in (-8.0 + 0.35, -2.5, 2.8, 8.0 - 0.35):
        pilaster(p, xx, oz1, ytop + 0.25 + st.parapet_h + 0.2, 1, batter=bt)
    for zz in (-6.0 + 0.35,):
        for xx in (-8.0 + 0.35, 8.0 - 0.35):
            pilaster(p, xx, oz0, ytop + 0.25 + st.parapet_h + 0.2, -1, batter=bt)
    av = [(u - 0.55, u + 0.55) for u in (3.0, 8.3, 13.3)] + [(u - 0.3, u + 0.3) for u in (1.0, 6.5, 10.0, 15.0)] + \
         [(-0.1, 0.9), (15.1, 16.1), (5.15, 6.25), (10.45, 11.55)]
    torons(p, (ox0, oz1), (ox1, oz1), (0, 1), [y0 + 2.75, ytop - 0.15], av, batter=bt)
    torons(p, (ox1, oz0), (ox0, oz0), (0, -1), [ytop - 0.15], [], batter=bt)
    # madbasa: the channelled press bed, stacked date sacks, the sunken syrup jar
    with p.fitting("madbasa bed"):
        p.box("plinth", (-6.05, y0 + 0.125, -3.7), (3.0, 0.25, 3.4))
        for k in range(8):
            p.box("liquid", (-6.1, y0 + 0.256, -5.2 + 0.45 * k), (2.8, 0.012, 0.07), collide=False)
        p.box("liquid", (-4.62, y0 + 0.256, -3.7), (0.1, 0.012, 3.2), collide=False)
        for (sx, sz) in ((-6.75, -4.5), (-5.25, -4.5), (-6.75, -2.9)):
            for lv in range(3):
                for a in range(3):
                    for b in range(2):
                        p.sphere("palm", (sx - 0.42 + 0.42 * a, y0 + 0.25 + 0.14 + 0.27 * lv, sz - 0.25 + 0.5 * b), 0.26,
                                 scale=(0.85, 0.55, 0.95), n=8)
    p.box("liquid", (-3.95, y0 + 0.006, -2.2), (1.3, 0.012, 0.1), collide=False)
    with p.fitting("syrup jar"):
        p.lathe("earth", [(0.3, 0.0), (0.42, 0.35), (0.3, 0.62), (0.25, 0.68), (0.0, 0.68)], -3.2, y0, -2.2, n=12)
        p.cyl("liquid", -3.2, y0 + 0.69, -2.2, 0.22, 0.01, n=12, collide=False)
    for k in range(3):
        p.lathe("earth", [(0.18, 0.0), (0.25, 0.3), (0.13, 0.55), (0.0, 0.55)], -7.2 + 0.55 * k, y0, -0.3, n=10)
    p.room("madbasa", ix0, iz0, -2.64, iz1, y0, ytop - 0.05, fixtures=2)
    # boiling room: two cauldrons on the stove, its chimney, firewood, cooling jars
    with p.fitting("stove"):
        p.box("trim", (0.15, y0 + 0.45, -5.08), (4.0, 0.9, 1.0))
        for xx in (-0.9, 1.2):
            p.lathe("bronze", [(0.0, 0.0), (0.5, 0.1), (0.58, 0.45), (0.6, 0.5), (0.55, 0.5), (0.45, 0.14), (0.0, 0.1)],
                    xx, y0 + 0.62, -5.08, n=16)
            p.cyl("dates", xx, y0 + 0.95, -5.08, 0.5, 0.02, n=16, collide=False)
            p.box("liquid", (xx, y0 + 0.4, -4.575), (0.45, 0.35, 0.02), collide=False)
        p.tube("timber", (1.2, y0 + 0.95, -5.0), (1.55, y0 + 1.9, -4.7), 0.025, n=5)
        p.fixture((0.15, y0 + 0.6, -4.3), kind="hearth", floor_y=y0, ceil_y=ytop, rng=5.5, amp=0.8)
    p.box("wall", (0.15, (y0 + 0.9 + ytop + 1.5) / 2, -5.3), (0.6, ytop + 1.5 - y0 - 0.9, 0.5))
    p.box("trim", (0.15, ytop + 1.55, -5.3), (0.74, 0.1, 0.64), collide=False)
    with p.fitting("firewood"):
        for lv in range(3):
            for k in range(4 - lv):
                p.mb.add_cylinder("timber", 0.1, 0.1, 1.1, n_seg=8,
                                  center=(-1.55, y0 + 0.1 + 0.18 * lv, -0.9 + 0.21 * k + 0.1 * lv), rot=rot_z(PI / 2))
        p._collide_box((-1.55, y0 + 0.3, -0.55), (1.2, 0.6, 1.0), None)
    for k in range(4):
        p.lathe("earth", [(0.2, 0.0), (0.27, 0.35), (0.15, 0.62), (0.0, 0.62)], 2.2, y0, -2.0 + 0.6 * k, n=10)
    p.table(-0.2, -2.4, 1.4, 0.7, 0.85)
    p.room("boiling_room", -2.36, iz0, 2.66, iz1, y0, ytop - 0.05, fixtures=1)
    # jar store: shelved jars, syrup amphorae, vinegar jars, the sale counter
    for xx in (4.0, 6.4):
        p.shelves(xx, iz0 + 0.22, 2.2, 0.4, 2.0, goods="jars")
    with p.fitting("amphorae"):
        for a in range(2):
            for b in range(3):
                p.lathe("earth", [(0.12, 0.0), (0.34, 0.35), (0.3, 0.85), (0.13, 1.05), (0.15, 1.15), (0.0, 1.15)],
                        6.2 + 0.75 * a, y0, -3.0 + 0.75 * b, n=12)
        p._collide_box((6.6, y0 + 0.55, -2.25), (1.6, 1.1, 2.3), None)
    with p.fitting("vinegar jars"):
        for k in range(2):
            p.lathe("glaze", [(0.3, 0.0), (0.45, 0.5), (0.32, 0.95), (0.0, 0.95)], 3.6 + 0.95 * k, y0, -3.2, n=12)
        p._collide_box((4.05, y0 + 0.48, -3.2), (1.9, 0.95, 0.95), None)
    p.counter(3.9, -0.55, 1.3, 0.55, 1.0, ry=0.0)
    p.room("jar_store", 2.94, iz0, ix1, iz1, y0, ytop - 0.05, fixtures=1)
    # the date court: compound wall with its gate, shade pergola over the drying mats, baskets, sorting table
    tc = st.wall_t * 0.8
    p.compound_wall(ox0 + tc / 2, oz1 - 0.35, ox1 - tc / 2, 7.0 - tc / 2, 2.6, t=tc,
                    gates={"front": [Opening(0.0, kind="gate", w=2.4)]}, skip=("back",))
    p.box("paving", (0.0, 0.03, 4.0), (16.0 - 2 * tc - 0.02, 0.06, 6.0 - tc - 0.02), collide=False)
    for xx in (-7.0, -3.0):                                     # the shade pergola (fixed: no fitting to slide)
        for zz in (2.2, 5.8):
            p.box("timber", (xx, 1.35, zz), (0.16, 2.7, 0.16))
    for zz in (2.2, 5.8):
        p.box("timber", (-5.0, 2.75, zz), (4.4, 0.14, 0.14), collide=False)
    for k in range(6):
        p.box("timber", (-7.2 + 0.88 * k, 2.86, 4.0), (0.08, 0.08, 4.2), collide=False)
    p.box("palm", (-5.0, 2.93, 4.0), (4.4, 0.03, 4.0), collide=False)
    with p.fitting("drying mats"):
        for zz in (3.2, 4.8):
            p.box("palm", (-5.0, 0.07, zz), (3.4, 0.02, 1.3), collide=False)
            for k in range(5):
                p.sphere("dates", (-6.4 + 0.7 * k, 0.1, zz + 0.15 * ((k % 2) * 2 - 1)), 0.28, scale=(1.0, 0.3, 0.9), n=8)
    with p.fitting("sorting table"):
        p.table(4.6, 3.8, 2.2, 0.9, 0.8, y=0.06)
        for k in range(3):
            basket(p, 3.9 + 0.7 * k, 2.9, 0.06, 0.25, 0.4)
        for k in range(2):
            p.sphere("dates", (4.2 + 0.8 * k, 0.92, 3.8), 0.24, scale=(1.0, 0.35, 0.8), n=8)
    p.room("date_court", ox0 + tc, 1.0, ox1 - tc, 7.0 - tc, 0.06, 3.0, enclosed=False, fixtures=0)
    return p


# ======================================================================================================================
# 3. yt_prohibition_gate (yeti) -- Ruling #71, the White Pass toll at Whitelake
# ======================================================================================================================
def _dome_hall(p: Piece, cx, cz, r, t, h, rise, gaps, band_y):
    p.cyl("floor", cx, 0.0, cz, r + t / 2, p.y0, n=28)
    p.ring_wall(cx, cz, r, h, t=t, gaps=gaps, n=28, y0=0.0001)
    p.lathe("band", [(r + t / 2 + 0.03, band_y), (r + t / 2 + 0.03, band_y + 0.26)], cx, 0.0, cz, n=28)
    top = p.roof_dome(cx, cz, r + t / 2, h + 0.0001, rise=rise, t=0.26, role="roof", inner_role="wall_in", finial=False)
    p.cyl("trim", cx, top - 0.12, cz, 0.45, 0.35, r_top=0.35, n=12, collide=False)
    return top


def _tunnel(p: Piece, xa, xb, w, h, x_vault_a, x_vault_b):
    """A short vaulted tunnel along x (inner width w) on the ground from xa to xb (wall ends), the vault x_vault_a..b."""
    tw = 0.5
    zc = w / 2 + tw / 2
    p.box("floor", ((xa + xb) / 2, p.y0 / 2, 0.0), (abs(xb - xa), p.y0, w + 0.02))
    lo, hi = min(xa, xb), max(xa, xb)
    p.wall((lo, zc), (hi, zc), h - p.y0, tw, None, [], "wall", 0.0, probe=False)
    p.wall((hi, -zc), (lo, -zc), h - p.y0, tw, None, [], "wall", 0.0, probe=False)
    va, vb = min(x_vault_a, x_vault_b), max(x_vault_a, x_vault_b)
    p.roof_vault(va, -(w / 2 + tw), vb, w / 2 + tw, h, axis="x", t=0.3, role="roof", fill_role="wall")


def yt_prohibition_gate() -> Piece:
    st = style("yeti", wall_t=0.6, door_h=3.0, door_w=1.45, storey_h=3.8, plinth_h=0.15, overhang=0.3, roof="dome",
               window=(0.6, 0.6, 1.6, False))
    p = new("yt_prohibition_gate", st, "White Pass toll and dry-law inspection post",
            src("yt_prohibition_gate", "Ruling #71 (strict alcohol prohibition in the Yeti Kingdom, Qoold Lheek and "
                "Leng); s Whitelake (White Pass toll on supp.white_pass_corridor)", "s4 kits/yeti"),
            {"ruling": "Ruling #71 (CONTINENTAL-SCOPE: strict alcohol prohibition in the Yeti Kingdom; Whitelake tolls "
                       "the White Pass corridor Arkerum <-> Whitelake <-> Qoold Lheek, seizing bootleg spirits)",
             "inputs": ["caravan-packs", "toll-coin", "bootleg-spirits (seized)"],
             "outputs": ["cleared-packs", "toll-receipts", "seized-spirits (held, poured out)"],
             "station": "inspection_tables"},
            venue="customs_gate", family="prohibition_gate", types=["customs_gate", "toll_gate", "prohibition_post"],
            culture="yeti")
    set_mats(p, "yeti", YT_MATS)
    use(p, "rope", "brass")
    t = st.wall_t
    H = 3.75                       # ring wall top (the floors are at 0.15)
    p.y0 = 0.15
    # ---- the toll house (east dome): its street door is the main door ----
    tcx, tr = 8.6, 3.9
    _dome_hall(p, tcx, 0.0, tr, t, H, 3.7,
               [(0.0, 1.7, Opening(kind="door", w=1.45, h=3.0, sill=0.15, style="banded")),
                (3 * PI / 2, 1.7, Opening(kind="door", w=1.45, h=3.0, sill=0.15, style="plank"))], 2.9)
    p.counter(10.5, 0.75, 2.0, 0.6, 1.05, ry=-PI / 2, grille=True, grille_h=0.9)
    p.strongbox(11.4, -1.1, ry=-PI / 2, s=0.65)
    p.bench(6.7, -2.3, 1.6, 0.45, 0.5, ry=0.6)
    p.shelves(10.2, -2.35, 1.4, 0.4, 2.0, ry=-PI / 4, goods="ledgers", n=5)
    with p.fitting("soapstone lamp"):
        p.cyl("timber", 7.0, p.y0, 2.0, 0.12, 0.9, n=8)
        p.lathe("trim", [(0.0, 0.0), (0.3, 0.02), (0.34, 0.1), (0.0, 0.08)], 7.0, p.y0 + 0.9, 2.0, n=12)
        p.fixture((7.0, p.y0 + 1.2, 2.0), kind="hearth", floor_y=p.y0, ceil_y=H, rng=5.0, amp=0.7)
    p.room("toll_house", tcx - tr + 0.5, -tr + 0.5, tcx + tr - 0.5, tr - 0.5, p.y0, H, fixtures=1)
    # ---- the gate passage: vaulted, gated both ends, archways to the two tunnels ----
    p.ground_slab(-2.8, -6.0, 2.8, 6.0, h=0.15)
    Hp = 4.4
    walls(p, -2.8, -6.0, 2.8, 6.0, Hp,
          front=[(0.0, gate(w=3.2, h=3.5))], back=[(0.0, gate(w=3.2, h=3.5))],
          left=[(0.0, arch(w=2.0, h=3.0))], right=[(0.0, arch(w=2.0, h=3.0))])
    p.roof_vault(-2.8, -6.0, 2.8, 6.0, p.y0 + Hp, axis="z", t=0.35, role="roof", fill_role="wall")
    p.room("gate_passage", -2.2, -5.4, 2.2, 5.4, p.y0, p.y0 + Hp - 0.05, fixtures=2)
    # tunnels: passage <-> inspection hall (west), passage <-> toll house (east)
    _tunnel(p, -4.35, -2.8, 2.2, H, -4.25, -2.8)
    _tunnel(p, 2.8, 4.75, 2.2, H, 2.8, 4.6)
    # ---- the inspection hall (west dome) with its barred seizure cage ----
    icx, ir = -9.3, 5.0
    _dome_hall(p, icx, 0.0, ir, t, H, 4.4, [(PI / 2, 1.7, Opening(kind="door", w=1.45, h=3.0, sill=0.15, style="plank"))],
               2.9)
    for zz in (-1.0, 1.6):
        p.table(-8.0 if zz < 0 else -8.2, zz, 2.6, 0.9, 0.9, ry=PI / 2)
    p.crates(-11.6, 2.6, 3, ry=0.3, s=0.55)
    p.sacks(-12.6, 0.6, 4)
    steelyard(p, -10.6, 3.5, ry=0.5)
    p.desk(-12.6, -1.2, 1.3, 0.7, ry=PI / 2)
    zc = -2.3
    xa_ = icx - math.sqrt((ir - t / 2) ** 2 - zc ** 2) - 0.08
    xb_ = icx + math.sqrt((ir - t / 2) ** 2 - zc ** 2) + 0.08
    p.cell_front((xa_, zc), (xb_, zc), 2.7, gate_u=0.0, gate_w=1.2, cell="seizure_cage")
    for k in range(4):
        p.barrel(-11.4 + 0.75 * k, -3.4, r=0.34, h=0.95)
    p.tun(-8.9, -4.2, 0.42, 1.3, ry=0.0, lying=True)
    with p.fitting("spill pit"):
        p.pit(-7.2, -3.3, 1.0, 0.8, 0.25, liquid=True)
    p.room("inspection_hall", icx - ir + 0.6, -2.2, icx + ir - 0.6, ir - 0.6, p.y0, H, fixtures=2)
    p.room("seizure_cage", icx - 4.0, -4.3, icx + 4.0, zc - 0.06, p.y0, H, fixtures=1)
    # ---- the raised barrier pole on the road outside the gate ----
    for xx in (3.4, -3.4):
        p.box("timber", (xx, 0.75, 8.6), (0.3, 1.5, 0.3))
    p.tube("timber", (3.4, 1.4, 8.6), (3.4 - 5.6 * math.cos(1.15), 1.4 + 5.6 * math.sin(1.15), 8.6), 0.09, n=6)
    p.box("trim", (3.4 + 0.55, 1.2, 8.6), (0.5, 0.5, 0.5), collide=False)
    p.tube("timber", (3.4, 1.4, 8.6), (3.4 + 0.6, 1.25, 8.6), 0.07, n=5)
    return p


# ======================================================================================================================
# 4. tal_transfer_serai (talia) -- the 1.55 atm Longcrawler-to-mule transfer serai and lung-salt depot
# ======================================================================================================================
def tal_transfer_serai() -> Piece:
    st = style("talia")
    p = new("tal_transfer_serai", st, "Foothill transfer serai and lung-salt depot",
            src("tal_transfer_serai", "Ruling #105 (corridor convoys break bulk at the foothill halts); Ruling #29 / "
                "#106 (Longcrawlers barred above the 1.60 atm line); Ruling #80 (lung-salt hypoxia tonics)",
                "s4.3 talia (1.55 atm foothill Longcrawler-to-mule transfer + lung-salt depot)"),
            {"ruling": "Ruling #105 (SIM.convoy pack trains break bulk at dense-air foothill transshipment halts: "
                       "Longcrawler freight hands off to mule strings climbing to Talia, 1.55 atm); Rulings #29/#106 "
                       "(arthropod hard gate < 1.60 atm); Ruling #80 (lung-salt hypoxia tonics)",
             "inputs": ["longcrawler-freight", "leaf-litter-fodder", "mule-feed", "lung-salt"],
             "outputs": ["mule-pack-loads", "lung-salt-tonic", "tally-receipts", "return-loads"],
             "station": "transfer_dock"},
            family="transfer_serai", types=["workshop", "caravanserai", "transfer", "transport"])
    use(p, "straw", "wicker", "salt", "rope")
    t = st.wall_t
    y0 = p.ground_slab(-13.15, -12.15, 13.15, 11.15)
    H1, H2 = 4.65, 3.4
    # ---- front block: tally office | gate passage | lung-salt depot; drovers' lodging upstairs ----
    walls(p, -13, 4, 13, 11, H1,
          front=[(-8.0, door(style="panel")), (0.0, gate(w=3.6, h=3.8)), (8.0, door()), (-11.0, win()), (-5.0, win()),
                 (5.0, win()), (11.0, win())],
          back=[(0.0, arch(w=3.6, h=3.8)), (-8.0, win()), (8.0, win())],
          left=[(7.5, win())], right=[(7.5, win())])
    xpart(p, -2.4, 4.35, 10.65, H1, [(7.5, door(out=-1, approach=1.6, inside=1.8))], t=0.3)
    xpart(p, 2.4, 4.35, 10.65, H1, [(7.5, door(out=1, approach=1.6, inside=1.8))], t=0.3)
    yu = y0 + H1
    st_ = p.stairs(-12.2, 4.95, "+x", 1.1, y0, yu)
    p.floor(-12.65, 4.35, 12.65, 10.65, yu, holes=[st_["hole"]])
    hx0, hz0, hx1, hz1 = st_["hole"]
    p.balustrade((hx0, hz1), (hx1, hz1), yu)
    walls(p, -13, 4, 13, 11, H2, y0=yu, probe=False,
          front=[(xx, win()) for xx in (-10.5, -5.5, 0.0, 5.5, 10.5)],
          back=[(xx, win()) for xx in (-4.0, 4.0, 10.5)], left=[(7.5, win())], right=[(7.5, win())])
    ytop = yu + H2
    p.roof_flat(-13, 4, 13, 11, ytop)
    p.cornice(-13, 4, 13, 11, ytop - 0.25)
    p.band(-13, 4, 13, 11, yu - 0.2, 0.32, sides=("front", "left", "right"))
    p.band(-13, 4, 13, 11, ytop - 0.8, 0.3, sides=("front", "back", "left", "right"))
    # tally office
    p.desk(-10.3, 9.6, 1.4, 0.7, ry=PI)
    p.pigeonholes(-12.4, 8.0, 1.6, 1.3, ry=PI / 2)
    steelyard(p, -5.6, 8.9, ry=0.0)
    p.strongbox(-3.6, 10.1, ry=PI)
    p.bench(-11.9, 6.4, 1.4, 0.42, 0.45, ry=PI / 2)
    p.room("tally_office", -12.65, 4.35, -2.55, 10.65, y0, yu - 0.2, fixtures=2)
    # lung-salt depot
    p.counter(6.2, 8.4, 3.0, 0.6, 1.0, ry=0.0)
    for xx in (4.4, 6.8, 9.2):
        p.shelves(xx, 4.57, 2.2, 0.4, 2.2, goods="jars")
    with p.fitting("salt blocks"):
        for a in range(2):
            for b in range(2):
                for lv in range(2):
                    p.box("salt", (11.3 + 0.55 * a, y0 + 0.2 + 0.4 * lv, 6.0 + 0.55 * b), (0.5, 0.38, 0.5), chamfer=True)
        p._collide_box((11.57, y0 + 0.4, 6.27), (1.1, 0.8, 1.1), None)
    p.sacks(11.2, 9.4, 4)
    p.room("lung_salt_depot", 2.55, 4.35, 12.65, 10.65, y0, yu - 0.2, fixtures=2)
    p.room("gate_passage", -2.25, 4.35, 2.25, 10.65, y0, yu - 0.2, fixtures=1)
    # drovers' lodging
    for k in range(8):
        xx = -11.3 + 3.1 * k
        if abs(xx) < 1.6:
            continue
        p.bunk(xx, 10.0, ry=PI / 2, y=yu)
    for xx in (2.5, 6.5, 10.5):
        p.bunk(xx, 5.0, ry=PI / 2, y=yu)
    p.rug(-3.0, 7.6, 3.0, 1.8, y=yu)
    p.hearth(0.0, 7.6, 1.0, 0.8, y=yu, hood=False)
    p.room("drovers_lodging", -12.65, 4.35, 12.65, 10.65, yu, ytop - 0.05, fixtures=3)
    # ---- the crawler bay: drive-through for Longcrawlers, the transfer dock inside along the court wall ----
    Hb = 5.6
    hatch = hole(2.4, 2.0, 1.1)
    walls(p, -13, -12, 13, -6, Hb,
          back=[(-8.0, gate(w=3.4, h=3.8)), (8.0, gate(w=3.4, h=3.8))],
          front=[(-6.2, door(style="plank")), (-3.4, hatch), (0.6, dataclasses.replace(hatch)),
                 (4.6, dataclasses.replace(hatch))],
          left=[(-9.0, win(sill=2.4))], right=[(-9.0, win(sill=2.4))])
    yb = y0 + Hb
    p.roof_flat(-13, -12, 13, -6, yb)
    p.cornice(-13, -12, 13, -6, yb - 0.25)
    yd = y0 + 1.1
    p.box("plinth", (0.7, yd / 2, -7.13), (11.8, yd, 1.54))
    p.box("timber", (0.7, yd + 0.04, -7.88), (11.8, 0.08, 0.1), collide=False)
    p.stairs(8.28, -7.13, "-x", 1.4, y0, yd)
    panniers(p, -3.2, -7.2, yd, 3)
    panniers(p, 2.6, -7.3, yd, 2, ry=0.2)
    p.crates(4.3, -7.25, 3, y=yd, s=0.5)        # clear of the steps' head (x 6.6..8.3)
    p.sacks(-0.6, -7.5, 4, y=yd)
    heap(p, "straw", -11.5, -10.6, 0.9, 0.7, y0, "leaf litter")
    heap(p, "straw", 11.3, -10.6, 0.8, 0.6, y0, "leaf litter")
    p.trough(0.0, -11.3, 2.4, y=y0)
    for xx in (-10.6, 10.6):
        p.trough(xx, -8.4, 1.4, ry=PI / 2, y=y0)
    p.room("crawler_bay", -12.65, -11.65, 12.65, -6.35, y0, yb - 0.05, fixtures=3)
    p.room("transfer_dock", -5.2, -7.9, 6.6, -6.36, yd, yb - 0.05, fixtures=1)
    # ---- mule stables (west wing), pannier store (east wing): shed roofs against the taller blocks ----
    Hw = 3.6
    walls(p, -13, -6, -7, 4, Hw, skip=("front", "back"),
          right=[(-3.4, arch(w=2.2, h=3.0)), (1.2, arch(w=2.2, h=3.0))], left=[(-1.1, win(sill=1.7, h=1.2))])
    yw = y0 + Hw
    pit = 14.0
    hi_y = p.roof_shed(-13, -6, -7, 4, yw, pitch=pit, high="left", overhang=0.3, side_fill=False, oh_high=0.3)
    p.box("wall", (-13 + t / 2, (yw + hi_y - 0.012) / 2, -1.0), (t, hi_y - 0.012 - yw, 10.0))
    for zz in (-4.4, -2.0, 0.4, 2.8):
        p.box("plank", (-11.45, y0 + 0.7, zz), (2.4, 1.4, 0.08))
    for zz in (-3.2, -0.8, 1.6):
        p.trough(-12.3, zz, 1.4, ry=PI / 2, y=y0)
        p.box("straw", (-11.2, y0 + 0.02, zz), (2.0, 0.03, 2.2), collide=False)
    p.rack(-8.0, 3.4, 1.6, 1.8, y=y0, hangs="hide")
    p.room("mule_stables", -12.65, -6.0, -7.35, 4.0, y0, yw - 0.05, fixtures=2)
    walls(p, 7, -6, 13, 4, Hw, skip=("front", "back"),
          left=[(-1.0, door()), (2.4, win())], right=[(-1.1, win(sill=1.7, h=1.2))])
    hi_y2 = p.roof_shed(7, -6, 13, 4, yw, pitch=pit, high="right", overhang=0.3, side_fill=False, oh_high=0.3)
    p.box("wall", (13 - t / 2, (yw + hi_y2 - 0.012) / 2, -1.0), (t, hi_y2 - 0.012 - yw, 10.0))
    for zz in (-4.6, -2.6):
        p.rack(12.1, zz, 1.6, 1.8, ry=PI / 2, y=y0, hangs="hide")
    panniers(p, 9.6, -5.1, y0, 3, name="spare panniers")
    heap(p, "straw", 11.6, 2.6, 0.9, 1.0, y0, "hay")
    p.sacks(8.0, 2.6, 4)
    p.room("pannier_store", 7.35, -6.0, 12.65, 4.0, y0, yw - 0.05, fixtures=1)
    # ---- the courtyard ----
    p.box("paving", (0.0, y0 + 0.005, -1.0), (13.98, 0.01, 9.98), collide=False)
    p.trough(0.0, -1.0, 3.0, y=y0)
    for xx in (-4.6, -0.6):                                     # hitching rail along the bay wall, clear of the doors
        p.post(xx, -4.6, 1.1, 0.14)
    p.tube("timber", (-4.6, y0 + 1.0, -4.6), (-0.6, y0 + 1.0, -4.6), 0.05, n=6)
    p.room("courtyard", -7.0, -6.0, 7.0, 4.0, y0, y0 + 3.5, enclosed=False, fixtures=0)
    return p


# ======================================================================================================================
# 5. br_foothill_transfer_pen (beast-riders) -- Ruling #29, the 1.60 atm hand-off
# ======================================================================================================================
def br_foothill_transfer_pen() -> Piece:
    st = br_style()
    p = new("br_foothill_transfer_pen", st, "Foothill transfer pen (Longcrawler to mule)",
            src("br_foothill_transfer_pen", "Ruling #29 (Beast Rider mount trade; giant arthropods barred outside the "
                ">= 1.60-1.65 atm lowlands -- freight hands off at the dense-air foothill gates Girder, Talon, Shade, "
                "Nusidi/Vaklu); Ruling #106 (arthropod hard gate < 1.60 atm)", "s6 item 7, kits/beast-riders"),
            {"ruling": "Ruling #29 (CONTINENTAL-SCOPE: Longcrawler caravans barred from the highlands; freight hands off "
                       "at dense-air foothill gates, 1.60 atm); Ruling #106 (arthropods < 1.60 atm hard gate); "
                       "RING-SEA-SCOPE s2.6 C (Longcrawler caravan guild; Girder hands off to mules and crawlers)",
             "inputs": ["longcrawler-freight", "leaf-litter-fodder", "mule-feed", "water"],
             "outputs": ["mule-pack-loads", "threehorn-dray-loads", "tally-staffs", "return-loads"],
             "station": "transfer_dock"},
            family="transfer_pen", types=["workshop", "transfer", "pen", "transport"], culture="beast-riders")
    set_mats(p, "beast-riders", BR_MATS)
    use(p, "straw", "wicker", "rope")
    t = st.wall_t
    # ---- the tally hut (main door) ----
    y0 = p.ground_slab(4.85, 0.85, 11.15, 8.15)
    walls(p, 5, 1, 11, 8, 3.4, front=[(8.0, door(style="plank"))], left=[(4.5, win())], right=[(4.5, win())],
          back=[(10.0, win())])
    br_hip(p, 5, 1, 11, 8, y0 + 3.4)
    p.counter(6.9, 4.2, 2.4, 0.6, 1.0)
    with p.fitting("tally staffs"):
        p.rack(8.0, 1.6, 2.4, 1.9)
        for k in range(9):
            p.tube("timber", (6.95 + 0.26 * k, y0 + 0.05, 1.42), (7.0 + 0.26 * k, y0 + 1.7, 1.55), 0.025, n=5)
            p.box("band" if k % 2 else "trim", (6.97 + 0.26 * k, y0 + 1.2, 1.5), (0.06, 0.1, 0.06), collide=False)
    p.strongbox(10.2, 2.0, ry=-PI / 2)
    p.bench(10.4, 5.6, 1.6, 0.42, 0.45, ry=PI / 2)
    p.room("tally_hut", 5.26, 1.26, 10.74, 7.74, y0, y0 + 3.35, fixtures=1)
    # ---- the Longcrawler shed: stave walls, a segmented barrel vault with red ribs, gates at both ends ----
    p.ground_slab(-13.15, -8.15, 3.15, 0.15, top_role="paving")
    Hs = 3.6
    walls(p, -13, -8, 3, 0, Hs,
          front=[(-8.0, door(w=1.6, style="plank")), (-1.0, door(w=1.6, style="plank"))],
          back=[(-9.0, win(sill=1.6)), (-4.0, win(sill=1.6)), (1.0, win(sill=1.6))],
          left=[(-5.8, gate(w=2.8, h=3.0))], right=[(-5.8, gate(w=2.8, h=3.0))])
    ys = y0 + Hs
    crown = p.roof_vault(-13, -8, 3, 0, ys, axis="x", t=0.3, role="roof", fill_role="wall")
    for k in range(9):
        xx = -12.6 + 1.9 * k if k < 8 else 2.6
        pts = [(xx, ys + 4.07 * math.sin(PI * i / 12), -4.0 + 4.07 * math.cos(PI * i / 12)) for i in range(13)]
        p.mb.add_polyline_tube("trim" if k % 2 == 0 else "band", pts, 0.09, n_seg=6)
    for zz in (-8.06, 0.06):
        p.box("band", (-5.0, ys - 0.15, zz), (16.1, 0.22, 0.08), collide=False)
    # inside: crawler lane | transfer dock | mule lane
    yd = y0 + 1.1
    p.box("plinth", (-5.25, yd / 2, -3.1), (12.5, yd, 1.8))
    p.box("timber", (-5.25, yd + 0.03, -2.22), (12.5, 0.06, 0.12), collide=False)
    p.stairs(-4.5, -0.6, "-z", 1.0, y0, yd)
    panniers(p, -10.0, -3.1, yd, 3)
    panniers(p, -6.6, -3.0, yd, 2, ry=0.3)
    p.crates(-2.0, -3.15, 3, y=yd, s=0.5)
    p.sacks(-0.4, -3.5, 2, y=yd)
    rope_coil(p, 0.4, -3.1, yd, 0.38, 2)
    heap(p, "straw", -11.6, -7.2, 0.6, 0.55, y0, "leaf litter")
    p.trough(-6.0, -7.4, 1.6, y=y0)
    p.trough(-2.0, -7.4, 1.6, y=y0)
    p.room("crawler_shed", -12.74, -7.74, 2.74, -0.26, y0, crown - 0.4, fixtures=3)
    p.room("transfer_dock", -11.5, -4.0, 1.0, -2.2, yd, crown - 0.6, fixtures=1)
    # mile-tally staffs at the two crawler gates
    for (xx, zz) in ((-13.6, -7.6), (-13.6, -4.0), (3.6, -7.6), (3.6, -4.0)):
        p.box("timber", (xx, 1.3, zz), (0.16, 2.6, 0.16))
        for k in range(4):
            p.box("trim" if k % 2 == 0 else "band", (xx, 1.0 + 0.36 * k, zz), (0.2, 0.12, 0.2), collide=False)
    # ---- the mule pen before the shed, the painted pannier arch over its gate ----
    p.box("paving", (-5.0, 0.01, 5.1), (15.9, 0.02, 9.7), collide=False)
    p.pen(-13, 0.25, 3, 10, h=1.6, y=0.0, gate_side="front", gate_w=3.0, skip=("back",))
    for xx in (-6.9, -3.1):
        p.box("timber", (xx, 1.9, 10.0), (0.2, 3.8, 0.2))
    arc = [(-5.0 + 1.9 * math.cos(PI * i / 10), 3.7 + 0.9 * math.sin(PI * i / 10), 10.0) for i in range(11)]
    p.mb.add_polyline_tube("trim", arc, 0.1, n_seg=6)
    p.mb.add_polyline_tube("band", [(x_, y_ + 0.2, z_) for (x_, y_, z_) in arc], 0.06, n_seg=6)
    for zz in (2.5, 5.0, 7.5):
        p.trough(-12.2, zz, 1.4, ry=PI / 2, y=0.0)
    p.rack(1.8, 8.5, 1.8, 1.8, ry=PI / 2, y=0.0, hangs="straw")
    with p.fitting("pack saddles"):
        p.box("timber", (-9.0, 0.9, 8.8), (3.0, 0.1, 0.1))
        for xx in (-10.3, -9.0, -7.7):
            p.box("timber", (xx, 0.45, 8.8), (0.1, 0.9, 0.1))
            p.box("hide", (xx + 0.3, 1.0, 8.8), (0.5, 0.25, 0.7), chamfer=True, collide=False)
        p._collide_box((-9.0, 0.6, 8.8), (3.0, 1.2, 0.8), None)
    p.room("mule_pen", -13.0, 0.25, 3.0, 10.0, 0.0, 3.0, enclosed=False, fixtures=0)
    return p


# ======================================================================================================================
# 6. br_landcrab_jetty (beast-riders, the Land-Crab tribe) -- Ruling #31
# ======================================================================================================================
def br_landcrab_jetty() -> Piece:
    st = br_style()
    p = new("br_landcrab_jetty", st, "Land-Crab jetty (crab stalls and salvage store)",
            src("br_landcrab_jetty", "Ruling #31 (Loyalist Land-Crab tribe near Nusidi on the Imperial mangrove "
                "littoral); core/region/RING-SEA-SCOPE.md s2.6 B row 13 and E (crimson-and-orange lacquered "
                "carapace roofs on intertidal mangrove-stilt piers, tidal seawater pens, pincer standards, Imperial "
                "brass Sun-Orb medallions)", "s6 item 7"),
            {"ruling": "Ruling #31 (CONTINENTAL-SCOPE: ~3,200 Loyalist Land-Crab souls near Nusidi under the Marka de "
                       "Fridon i Vaklu); RING-SEA-SCOPE s2.6 E (armoured land-crabs as Fort Vaklu's coastal scouts and "
                       "wreck-salvagers)",
             "inputs": ["crab-feed (fish offal, kelp)", "seawater", "salvage-rope", "timber"],
             "outputs": ["wreck-salvage (brass, iron, timber)", "crab-scout-patrols", "ferried-cargo"],
             "station": "crab_ramp"},
            family="landcrab_jetty", types=["workshop", "jetty", "stable", "salvage", "transport"], culture="beast-riders")
    set_mats(p, "beast-riders", BR_MATS)
    use(p, "mangrove", "shell_red", "shell_orange", "brass", "rope", "straw")
    yd = 1.8
    p.deck(-7.8, -16.0, 7.8, 5.0, yd, piles=True, role="plank", pile_role="mangrove", pile_r=0.2, spacing=2.6)
    p.y0 = yd
    p.stairs(0.0, 5.0 + 2.8, "-z", 2.2, 0.0, yd)
    for a, b in (((-7.7, -16.0), (-7.7, 5.0)), ((7.7, 5.0), (7.7, -16.0)), ((-7.7, 4.9), (-1.35, 4.9)),
                 ((1.35, 4.9), (7.7, 4.9)), ((-0.6, -15.9), (7.7, -15.9))):
        p.balustrade(a, b, yd, h=1.0)
    # ---- the crab house: salvage store and crab stalls under the overlapping carapace roofs ----
    H = 3.0
    ix0, iz0, ix1, iz1 = walls(p, -5.0, -6.0, 5.0, 2.0, H, y0=yd,
                               front=[(-2.5, door(style="plank")), (2.8, door(style="banded"))],
                               back=[(-2.5, gate(w=2.6, h=2.6))], left=[(-2.0, win())], right=[(-2.0, win())])
    xpart(p, 0.6, iz0, iz1, H, [(-1.0, door(w=1.1, approach=1.4, inside=1.4))], t=0.2, y0=yd)
    ytop = yd + H
    p.roof_flat(-5.0, -6.0, 5.0, 2.0, ytop, t=0.2, parapet=0.0, role="plank")
    shell(p, "shell_red", 0.0, -2.0, 6.4, 5.3, ytop - 0.25, 2.3, e=3.5, rim_role="trim")
    shell(p, "shell_orange", 0.0, -1.7, 4.3, 3.4, ytop + 1.3, 1.3, e=3.0, rim_role="brass")
    sun_orb(p, 0.15, ytop - 0.55, 2.0, 0.42, (0, 1))
    sun_orb(p, -2.5, ytop - 0.15, -6.0, 0.32, (0, -1))
    # salvage store
    p.shelves(2.7, iz0 + 0.22, 2.0, 0.4, 2.0, goods="jars")
    p.crates(4.0, -4.6, 4, ry=PI / 2, s=0.5)
    rope_coil(p, 1.6, -4.7, yd, 0.45, 3)
    with p.fitting("anchor"):
        p.tube("metal", (4.2, yd + 0.15, -1.2), (4.2, yd + 1.6, -1.2), 0.06, n=6)
        p.mb.add_polyline_tube("metal", [(3.65, yd + 0.55, -1.2), (3.8, yd + 0.2, -1.2), (4.2, yd + 0.08, -1.2),
                                         (4.6, yd + 0.2, -1.2), (4.75, yd + 0.55, -1.2)], 0.05, n_seg=6)
        p.box("timber", (4.2, yd + 1.45, -1.2), (0.1, 0.1, 1.0), collide=False)
        p.mb.add_torus("metal", 0.12, 0.025, n_maj=12, n_min=4, axis="z", offset=(4.2, yd + 1.75, -1.2))
        p._collide_box((4.2, yd + 0.9, -1.2), (1.2, 1.8, 0.4), None)
    for k in range(3):
        p.barrel(1.4 + 0.75 * k, 1.1, r=0.3, h=0.85)
    p.room("salvage_store", 0.7, iz0, ix1, iz1, yd, ytop - 0.05, fixtures=1)
    # crab stalls
    for zz in (-4.7, -2.1, 0.5):
        p.box("plank", (-4.1, yd + 0.6, zz), (1.3, 1.2, 0.08))
    for zz in (-3.4, -0.8):
        p.trough(-4.3, zz, 1.4, ry=PI / 2, liquid=True)
        p.box("straw", (-3.6, yd + 0.015, zz), (2.0, 0.02, 2.2), collide=False)
    p.rack(-0.4, -3.6, 1.5, 1.8, ry=PI / 2, hangs="hide")
    p.room("crab_stalls", ix0, iz0, 0.5, iz1, yd, ytop - 0.05, fixtures=1)
    # pincer standards at the stair head
    for sx in (-1, 1):
        xx, zz = sx * 1.8, 4.55
        p.cyl("trim", xx, yd, zz, 0.09, 4.6, n=8)
        top = yd + 4.6
        for s2 in (-1, 1):
            claw = [(xx + s2 * (0.05 + 0.32 * math.sin(PI * i / 6)), top + 0.9 * i / 6, zz) for i in range(7)]
            p.mb.add_polyline_tube("shell_red", claw, 0.07 - 0.008 * 0, n_seg=6)
        p.sphere("brass", (xx, top + 0.25, zz), 0.16, n=10)
    # the crab ramp from the seaward end down to the water
    L = 6.2
    th = math.asin((yd - 0.15 * math.cos(0.27)) / L)
    cy = (L / 2) * math.sin(th) + 0.075 * math.cos(th)
    cz = -16.0 - (L / 2) * math.cos(th) + 0.04
    p.box("plank", (-3.0, cy, cz), (4.0, 0.15, L), rot=rot_x(-th))
    for k in range(10):
        f = (k + 0.5) / 10 - 0.5
        p.box("timber", (-3.0, cy + f * L * math.sin(th) + 0.09, cz + f * L * math.cos(th)), (3.9, 0.05, 0.08),
              rot=rot_x(-th), collide=False)
    p.room("jetty_deck", -7.8, -16.0, 7.8, 5.0, yd, yd + 3.0, enclosed=False, fixtures=0)
    # the tidal crab pen beside the jetty: a stake fence with its sea gate and the wet floor
    p.box("liquid", (11.75, 0.01, -9.0), (6.3, 0.02, 9.8), collide=False)
    p.palisade((8.5, -4.0), (15.0, -4.0), h=1.7, r=0.1, gates=[Opening(0.0, kind="gate", w=2.2, h=2.2)])
    p.palisade((15.0, -4.0), (15.0, -14.0), h=1.7, r=0.1)
    p.palisade((15.0, -14.0), (8.5, -14.0), h=1.7, r=0.1)
    p.palisade((8.5, -14.0), (8.5, -4.0), h=1.7, r=0.1)
    p.room("tidal_pen", 8.6, -13.9, 14.9, -4.1, 0.0, 2.0, enclosed=False, fixtures=0)
    return p


# ======================================================================================================================
# 7. br_flyer_elevator_tree (beast-riders) -- Ruling #26
# ======================================================================================================================
def br_flyer_elevator_tree() -> Piece:
    st = br_style()
    p = new("br_flyer_elevator_tree", st, "Flyer elevator tree (root-gate winch, cage and crown deck)",
            src("br_flyer_elevator_tree", "Ruling #26 (Mav's Refuge R2 raised to 15,000 + Flyer elevator-trees); "
                "core/region/RING-SEA-SCOPE.md s2.6 A (single-megatree crown villages: a fortified buttress-root "
                "winching gate and a counterweighted braided-vine / water-ballast cage elevator up the trunk)",
                "s6 item 7"),
            {"ruling": "Ruling #26 (CONTINENTAL-SCOPE: 10 single-megatree Flyer crown villages; RING-SEA-SCOPE s2.6 A: "
                       "buttress-root winching gate, counterweighted braided-vine and water-ballast cage elevator)",
             "inputs": ["braided-vine-rope", "ballast-water", "goods-up (food, timber, water)", "goods-down (flyer "
                        "tack, silk, feathers)"],
             "outputs": ["lifted-loads", "lowered-loads", "passenger-lifts"], "station": "capstan_winch"},
            family="elevator_tree", types=["workshop", "elevator", "gate", "transport"], culture="beast-riders")
    set_mats(p, "beast-riders", BR_MATS)
    use(p, "bark", "rope", "wicker", "straw")
    t = st.wall_t
    # ---- the root-gate winch house (main door) ----
    y0 = p.ground_slab(-3.35, 7.25, 3.35, 13.55)
    walls(p, -3.2, 7.4, 3.2, 13.4, 3.4, front=[(-2.0, door(style="banded")), (1.6, win())],
          back=[(0.0, hole(0.6, 0.6, 2.0))], left=[(10.4, win())], right=[(10.4, win())])
    br_hip(p, -3.2, 7.4, 3.2, 13.4, y0 + 3.4)
    cxw, czw = 0.0, 10.4
    with p.fitting("capstan"):
        p.lathe("timber", [(0.5, 0.0), (0.42, 0.2), (0.42, 1.0), (0.55, 1.15), (0.0, 1.15)], cxw, y0, czw, n=14)
        for k in range(4):
            a = PI / 4 + k * PI / 2
            p.tube("timber", (cxw + 0.4 * math.sin(a), y0 + 0.95, czw + 0.4 * math.cos(a)),
                   (cxw + 1.7 * math.sin(a), y0 + 0.95, czw + 1.7 * math.cos(a)), 0.05, n=6)
        p.mb.add_cylinder("rope", 0.47, 0.47, 0.4, n_seg=14, center=(cxw, y0 + 0.55, czw))
        p._collide_box((cxw, y0 + 0.6, czw), (1.1, 1.2, 1.1), None)
    p.tube("rope", (cxw, y0 + 0.6, czw - 0.47), (0.0, y0 + 2.3, 7.4), 0.03, n=5)
    p.tube("rope", (0.0, y0 + 2.3, 7.4), (0.0, 20.75, 6.2), 0.03, n=5)
    rope_coil(p, 2.2, 8.4, y0, 0.45, 3)
    for k in range(3):
        p.lathe("earth", [(0.2, 0.0), (0.3, 0.4), (0.17, 0.7), (0.0, 0.7)], -2.4, y0, 8.3 + 0.7 * k, n=10)
    p.room("winch_house", -2.94, 7.66, 2.94, 13.14, y0, y0 + 3.35, fixtures=1)
    # ---- the megatree trunk and its buttress roots ----
    p.lathe("bark", [(3.6, 0.0), (3.2, 0.8), (3.0, 2.5), (2.85, 8.0), (2.65, 14.0), (2.45, 19.9), (2.4, 23.4),
                     (0.0, 23.4)], 0.0, 0.0, 0.0, n=28)
    p._collide_box((0.0, 11.7, 0.0), (4.6, 23.4, 4.6), None)
    for k in range(1, 6):
        root_fin(p, 0.0, 0.0, k * PI / 3)
    # ---- the guide tower, the cage, the sheave and the water-ballast counterweight ----
    yt = 20.0
    for sx in (-1, 1):
        for zz in (5.3, 7.1):
            p.box("timber", (sx * 1.05, (yt + 0.9) / 2, zz), (0.2, yt + 0.9, 0.2))
    for yy in (4.0, 8.0, 12.0, 16.0):
        for zz in (5.3, 7.1):
            p.box("timber", (0.0, yy, zz), (2.3, 0.14, 0.14), collide=False)
        for sx in (-1, 1):
            p.box("timber", (sx * 1.05, yy, 6.2), (0.14, 0.14, 1.9), collide=False)
    # braces back to the trunk at levels the helical stair does not pass
    for yy in (6.0, 10.0, 14.0):
        for sx in (-1, 1):
            p.tube("timber", (sx * 1.05, yy, 5.2), (sx * 0.9, yy - 0.6, 2.75), 0.08, n=6)
    p.box("timber", (0.0, yt + 0.95, 6.2), (2.5, 0.16, 2.1), collide=False)
    wheel(p, "timber", (0.0, yt + 1.6, 6.2), 0.6, "x", spokes=6, minor=0.06, hub=0.12, shaft=2.2)
    with p.fitting("cage"):
        cz_ = 6.2
        p.box("plank", (0.0, 0.08, cz_), (1.6, 0.12, 1.4))
        for sx in (-1, 1):
            for sz in (-1, 1):
                p.box("timber", (sx * 0.76, 1.3, cz_ + sz * 0.66), (0.08, 2.4, 0.08), collide=False)
        p.box("timber", (0.0, 2.5, cz_), (1.6, 0.1, 1.4), collide=False)
        for k in range(5):
            p.box("wicker", (-0.78, 0.5 + 0.45 * k, cz_), (0.03, 0.06, 1.3), collide=False)
            p.box("wicker", (0.78, 0.5 + 0.45 * k, cz_), (0.03, 0.06, 1.3), collide=False)
            p.box("wicker", (0.0, 0.5 + 0.45 * k, cz_ - 0.68), (1.5, 0.06, 0.03), collide=False)
        p.tube("rope", (0.0, 2.55, cz_), (0.0, yt + 1.0, cz_ - 0.55), 0.03, n=5)
        p._collide_box((0.0, 1.3, cz_), (1.7, 2.6, 1.5), None)
    p.tube("rope", (0.0, yt + 1.6, 6.8), (1.75, 15.6, 6.2), 0.03, n=5)
    p.vat(1.75, 6.2, 0.45, 1.2, y=14.3, liquid=True, role="plank")
    p.room("cage_landing", -1.0, 5.4, 1.0, 7.3, 0.0, 3.0, enclosed=False, fixtures=0)
    # ---- the helical stair round the trunk to the crown deck ----
    a0 = math.radians(-52.0)
    a_top, da, rs = helix_stair(p, 0.0, 0.0, 3.3, 4.35, 0.0, yt, a0)
    # ---- the crown deck (lowest platform of the crown village) and the bough-landing house ----
    holes = [(-2.45, -2.45, 2.45, 2.45), (-0.9, 5.3, 0.9, 6.95)]
    for (d0, d1) in ((-8.0, 12.0), (12.0, 30.0), (30.0, 50.0)):
        xs, zs = [], []
        for dd in np.linspace(d0, d1, 6):
            for rr in (3.2, 4.45):
                xs.append(rr * math.sin(math.radians(dd)))
                zs.append(rr * math.cos(math.radians(dd)))
        holes.append((min(xs) - 0.05, min(zs) - 0.05, max(xs) + 0.05, max(zs) + 0.05))
    p.floor(-8.0, -8.0, 8.0, 8.0, yt, t=0.22, holes=holes, role="plank", under_role="timber")
    p.lathe("plank", [(2.36, yt - 0.18), (3.5, yt - 0.18), (3.5, yt + 0.04), (2.36, yt + 0.04)], 0.0, 0.0, 0.0, n=24,
            theta0=math.radians(52.0), theta1=math.radians(352.0), smooth=True)
    p.lathe("plank", [(2.36, yt - 0.18), (3.16, yt - 0.18), (3.16, yt + 0.04), (2.36, yt + 0.04)], 0.0, 0.0, 0.0, n=6,
            theta0=math.radians(-8.0), theta1=math.radians(52.0), smooth=True)
    # deck struts in planes the stair keeps clear of (checked against every pass of the helix)
    for k in range(16):
        ang = TAU * k / 16 + PI / 16
        ok = True
        for w_ in range(-1, 3):
            aa = ang + TAU * w_
            ks = (aa - a0) / da
            if 0 <= ks <= (a_top - a0) / da:
                ys_ = ks * rs
                if ys_ - 2.4 < 17.4 and ys_ + 0.5 > 14.6:
                    ok = False
        if ok:
            p.tube("timber", (2.7 * math.sin(ang), 14.6, 2.7 * math.cos(ang)), (6.6 * math.sin(ang), yt - 0.3,
                                                                                 6.6 * math.cos(ang)), 0.13, n=6)
    for a, b in (((-7.9, -7.9), (7.9, -7.9)), ((7.9, -7.9), (7.9, 7.9)), ((7.9, 7.9), (-7.9, 7.9)),
                 ((-7.9, 7.9), (-7.9, -7.9)), ((-0.95, 5.35), (-0.95, 6.9)), ((0.95, 6.9), (0.95, 5.35))):
        p.balustrade(a, b, yt, h=1.05)
    p.room("crown_deck", -8.0, -8.0, 8.0, 8.0, yt, yt + 3.0, enclosed=False, fixtures=0)
    Hh = 3.4
    walls(p, -5.0, -5.0, 5.0, 5.0, Hh, y0=yt, front=[(-3.0, door(style="plank"))], back=[(0.0, win())],
          left=[(0.0, win())], right=[(0.0, win())])
    yh = yt + Hh
    p.box("wall_in", (0.0, yh - 0.04, 0.0), (9.46, 0.08, 9.46), collide=False)
    br_hip(p, -5.0, -5.0, 5.0, 5.0, yh)
    with p.fitting("hatch rail"):
        for (d0, d1) in ((-6.0, 12.0), (12.0, 30.0), (30.0, 48.0)):
            ra = 4.5
            p.balustrade((ra * math.sin(math.radians(d0)), ra * math.cos(math.radians(d0))),
                         (ra * math.sin(math.radians(d1)), ra * math.cos(math.radians(d1))), yt, h=1.0)
    for (bx, bz, br) in ((-4.3, -1.0, PI / 2), (4.3, -1.0, -PI / 2), (-1.0, -4.3, 0.0)):
        p.bench(bx, bz, 2.2, 0.42, 0.45, ry=br, y=yt)
    with p.fitting("flyer tack"):
        p.rack(3.6, -4.3, 1.8, 1.9, y=yt, hangs="hide")
    for k in range(3):
        p.lathe("earth", [(0.2, 0.0), (0.3, 0.42), (0.17, 0.72), (0.0, 0.72)], -4.2, yt, -3.6 + 0.65 * k, n=10)
    p.room("bough_landing", -4.74, -4.74, 4.74, 4.74, yt, yh - 0.1, fixtures=2)
    return p


# ======================================================================================================================
# 8. hl_rep_nauen_boatyard (highlands-republican) -- Ruling #57
# ======================================================================================================================
NAUEN_IO = "Ruling #57 (CONTINENTAL-SCOPE: 96 landlocked Nauen lake vessels across L1-L7, Kors-Slussen; the Cascade <-> Drum bore partly collapsed at game start)"


def hl_rep_nauen_boatyard() -> Piece:
    st = style("highlands-republican")
    p = new("hl_rep_nauen_boatyard", st, "Nauen barge yard",
            src("hl_rep_nauen_boatyard", "Ruling #57 (96 Nauen lake vessels on L1-L7); CONVOY-LOGISTICS-SCOPE.md "
                "(40 t Nauen alpine lake barges)", "s3.4 highlands-republican"),
            {"ruling": NAUEN_IO + "; CONVOY-LOGISTICS-SCOPE (40 t Nauen barges)",
             "inputs": ["larch-timber", "oak-planking", "iron-fittings", "pitch", "oakum", "hemp-rope"],
             "outputs": ["nauen-lake-barge", "barge-repairs"], "station": "slipway"},
            family="boatyard", types=["workshop", "boatyard", "transport"])
    use(p, "tar", "rope")
    t = st.wall_t
    # ---- the side block: joinery store below, the mould loft above (main door) ----
    y0 = p.ground_slab(1.85, -2.15, 9.15, 12.15)
    H1, H2 = 3.6, 3.0
    walls(p, 1.9, -2.0, 9.0, 12.0, H1, front=[(5.45, door(style="panel")), (3.3, win()), (7.6, win())],
          back=[(5.45, win())], right=[(1.0, win()), (5.0, win()), (9.0, win())],
          left=[(5.0, door(w=1.4, style="plank"))])
    yu = y0 + H1
    st_ = p.stairs(2.9, -1.0, "+x", 1.1, y0, yu)
    p.floor(2.3, -1.6, 8.6, 11.6, yu, holes=[st_["hole"]])
    hx0, hz0, hx1, hz1 = st_["hole"]
    p.balustrade((hx0, hz1), (hx1 - 1.3, hz1), yu)          # open at the head: the flight runs up to the end wall
    walls(p, 1.9, -2.0, 9.0, 12.0, H2, y0=yu, probe=False, front=[(5.45, win())], back=[(5.45, win())],
          right=[(1.0, win()), (5.0, win()), (9.0, win())])
    yt = yu + H2
    p.roof_gable(1.9, -2.0, 9.0, 12.0, yt, axis="z")
    crow_steps(p, 1.9, 9.0, 12.0 - t / 2, yt, st.pitch_deg, axis="z")
    crow_steps(p, 1.9, 9.0, -2.0 + t / 2, yt, st.pitch_deg, axis="z")
    p.band(1.9, -2.0, 9.0, 12.0, yu - 0.25, 0.3, sides=("front", "back", "right"))
    # joinery store
    for zz in (4.0, 8.2):
        p.table(8.1, zz, 2.2, 0.8, 0.9, ry=PI / 2)
    with p.fitting("plank rack"):
        p.rack(8.35, 1.2, 1.6, 2.2, ry=PI / 2, n=4)
        for k in range(4):
            p.box("plank", (8.35, y0 + 1.2 + 0.32 * k, 1.2), (0.3, 0.04, 3.6), collide=False)
    p.vat(3.0, 10.4, 0.45, 0.8, liquid=True, role="tar")
    p.box("trim", (3.0, y0 + 0.1, 10.4), (1.0, 0.2, 1.0))
    for k in range(3):
        p.barrel(2.8 + 0.7 * k, 1.0, r=0.3, h=0.85)
    p.sacks(6.6, 10.2, 4)
    rope_coil(p, 3.0, 7.6, y0, 0.42, 3)
    p.room("joinery_store", 2.3, -1.6, 8.6, 11.6, y0, yu - 0.2, fixtures=2)
    # mould loft: the lofted frame lines on the floor, templates on the walls, the drafting table
    with p.fitting("lofting lines"):
        for k in range(7):
            pts = [(3.4 + 0.65 * k + 0.25 * math.sin(PI * i / 10), yu + 0.004, 1.5 + 8.0 * i / 10) for i in range(11)]
            for qa, qb in zip(pts[:-1], pts[1:]):
                Lq = math.hypot(qb[0] - qa[0], qb[2] - qa[2])
                p.box("wall_in", ((qa[0] + qb[0]) / 2, yu + 0.004, (qa[2] + qb[2]) / 2), (0.03, 0.008, Lq + 0.01),
                      ry=math.atan2(qb[0] - qa[0], qb[2] - qa[2]), collide=False)
    p.table(5.5, 10.4, 2.4, 1.0, 0.9, y=yu)
    p.rack(8.35, 6.0, 2.4, 2.2, ry=PI / 2, y=yu, hangs="plank")
    p.room("mould_loft", 2.3, -1.6, 8.6, 11.6, yu, yt - 0.05, fixtures=2)
    # ---- the building shed: slipway, a Nauen barge on the stocks, staging, steam box, saw pit ----
    p.ground_slab(-8.15, -14.15, 1.85, 12.15, top_role="paving")
    Hs = 6.0
    walls(p, -8.0, -14.0, 1.9, 12.0, Hs, skip=("right",),
          front=[(-3.05, gate(w=4.4, h=4.8))], back=[(-3.05, hole(8.4, 5.4))],
          left=[(-10.0, win()), (-5.0, win()), (0.0, win()), (5.0, win())])
    p.wall((1.7, -1.6), (1.7, -13.6), Hs, t, None, [Opening(-3.4 + 0.0, kind="hole", w=3.0, h=3.6, frame=False),
                                                     Opening(2.0, kind="hole", w=3.0, h=3.6, frame=False)])
    ys = y0 + Hs
    p.roof_gable(-8.0, -14.0, 1.9, 12.0, ys, axis="z", overhang=0.38)
    crow_steps(p, -8.0, 1.9, 12.0 - t / 2, ys, st.pitch_deg, axis="z")
    p.slipway(-5.6, -13.6, -0.5, 8.0)
    p.hull_frame(-3.05, -3.0, l=15.0, b=4.4, ry=0.0, planked=0.55)
    for zz in np.arange(-10.0, 5.1, 3.0):                       # staging along both sides of the hull (fixed)
        p.box("timber", (-6.1, y0 + 1.1, float(zz)), (0.12, 2.2, 0.12))
    p.box("plank", (-6.1, y0 + 1.6, -2.5), (0.6, 0.06, 15.4), collide=False)
    for zz in np.arange(-11.0, 1.1, 3.0):
        p.box("timber", (0.0, y0 + 1.1, float(zz)), (0.12, 2.2, 0.12))
    p.box("plank", (0.0, y0 + 1.6, -5.0), (0.6, 0.06, 12.4), collide=False)
    p.ladder(-6.1, 5.6, y0, y0 + 1.6, ry=PI / 2)
    with p.fitting("steam box"):
        for zz in (5.0, 8.4):
            p.box("timber", (-7.1, y0 + 0.5, zz), (0.7, 1.0, 0.12))
        p.box("plank", (-7.1, y0 + 1.3, 6.7), (0.7, 0.6, 5.0))
        p.lathe("metal", [(0.0, 0.0), (0.42, 0.0), (0.42, 1.0), (0.2, 1.25), (0.0, 1.25)], -7.1, y0, 10.0, n=12)
        p.box("liquid", (-6.66, y0 + 0.3, 10.0), (0.02, 0.3, 0.3), collide=False)
        p.tube("metal", (-7.1, y0 + 1.6, 9.35), (-7.1, y0 + 1.3, 9.2), 0.06, n=5)
    p.tube("metal", (-7.1, y0 + 1.25, 10.0), (-7.1, ys + 2.6, 10.0), 0.12, n=8)
    with p.fitting("saw pit"):
        for xx in (-6.4, -4.8):
            p.box("timber", (xx, y0 + 0.5, 10.4), (0.14, 1.0, 1.6))
        p.mb.add_cylinder("timber", 0.32, 0.32, 3.2, n_seg=10, center=(-5.6, y0 + 1.32, 10.4), rot=rot_z(PI / 2))
        p.box("metal", (-5.6, y0 + 1.2, 10.4), (0.02, 1.8, 0.24), collide=False)
    with p.fitting("timber stack"):
        for lv in range(3):
            for k in range(4 - lv):
                p.mb.add_cylinder("timber", 0.25, 0.25, 4.2, n_seg=10,
                                  center=(-7.0 + 0.5 * k + 0.25 * lv, y0 + 0.25 + 0.43 * lv, -10.5), rot=rot_x(PI / 2))
        p._collide_box((-6.3, y0 + 0.65, -10.5), (2.2, 1.3, 4.2), None)
    p.room("building_shed", -7.6, -13.6, 1.5, 11.6, y0, ys - 0.05, fixtures=4)
    return p


# ======================================================================================================================
# 9. hl_rep_lake_quay (highlands-republican) -- Ruling #57
# ======================================================================================================================
def hl_rep_lake_quay() -> Piece:
    st = style("highlands-republican")
    p = new("hl_rep_lake_quay", st, "Lake quay (harbour office and transit shed)",
            src("hl_rep_lake_quay", "Ruling #57 (96 Nauen lake vessels on L1-L7; throttled Drum coal/sulfur/crucible "
                "haulage while the bore is re-dug); CONVOY-LOGISTICS-SCOPE.md rows 10-11", "s3.4 highlands-republican"),
            {"ruling": NAUEN_IO + "; CONVOY-LOGISTICS-SCOPE rows 10-11 (Slussport, Cascade barge strings)",
             "inputs": ["barge-cargo-in (coal, sulfur, fireclay crucibles, grain, timber)",
                        "cargo-out (hydro-forged iron, clockwork, cheese)"],
             "outputs": ["transshipped-freight", "wharfage-dues", "weigh-tallies"], "station": "quay_crane"},
            venue="quay", family="quay", types=["quay", "workshop", "transport"])
    use(p, "rope", "coal")
    t = st.wall_t
    y0 = p.ground_slab(-15.0, -8.0, 15.0, 6.0, h=1.5, top_role="paving")
    p.box("trim", (0.0, y0 + 0.04, -7.75), (30.0, 0.08, 0.5), collide=False)
    for k in range(10):
        p.box("timber", (-13.5 + 3.0 * k, 0.75, -8.07), (0.25, 1.4, 0.14), collide=False)
    for xx in (-12.5, -6.5, -0.5, 5.5):
        with p.fitting("bollard"):
            p.cyl("metal", xx, y0, -7.2, 0.18, 0.5, n=10)
            p.sphere("metal", (xx, y0 + 0.55, -7.2), 0.21, scale=(1, 0.6, 1), n=8)
    p.stairs(-11.0, -10.24, "+z", 1.6, 0.0, y0)
    p.stairs(-4.5, 8.24, "-z", 2.6, 0.0, y0)
    p.box("plank", (5.0, y0 - 0.1, 6.3), (16.0, 0.2, 0.6))
    for xx in (-2.0, 3.0, 8.0, 12.0):
        p.box("timber", (xx, (y0 - 0.2) / 2, 6.5), (0.2, y0 - 0.2, 0.2))
    # ---- the harbour and weigh office (main door on the quay) ----
    walls(p, -14.0, -1.0, -7.0, 5.0, 3.6, y0=y0, back=[(-10.5, door(style="panel"))], front=[(-10.5, win())],
          left=[(2.0, win())], right=[(2.0, win())], noprobe=("front", "left"))     # quay-edge walls: a probe would start off the platform
    yo = y0 + 3.6
    p.roof_gable(-14.0, -1.0, -7.0, 5.0, yo, axis="x")
    crow_steps(p, -1.0, 5.0, -14.0 + t / 2, yo, st.pitch_deg, axis="x")
    crow_steps(p, -1.0, 5.0, -7.0 - t / 2, yo, st.pitch_deg, axis="x")
    p.counter(-10.5, 2.0, 3.0, 0.6, 1.05, ry=PI, grille=True)
    p.desk(-12.6, 3.7, 1.4, 0.7, ry=PI)
    p.pigeonholes(-8.0, 4.4, 1.6, 1.4, ry=PI)
    steelyard(p, -12.6, 0.6, ry=0.0)
    p.strongbox(-7.9, 2.4, ry=-PI / 2)
    p.bench(-8.1, -0.2, 1.4, 0.42, 0.45, ry=0.0)
    p.room("harbour_office", -13.6, -0.6, -7.4, 4.6, y0, yo - 0.05, fixtures=1)
    # ---- the bonded transit shed ----
    walls(p, -3.0, -1.0, 14.0, 5.5, 4.8, y0=y0,
          back=[(1.0, gate(w=3.0, h=3.6)), (9.0, gate(w=3.0, h=3.6))],
          front=[(1.0, hole(2.6, 2.6)), (9.0, hole(2.6, 2.6))], left=[(2.25, win())], right=[(2.25, win())], noprobe=("front", "right"))
    ysh = y0 + 4.8
    p.roof_gable(-3.0, -1.0, 14.0, 5.5, ysh, axis="x")
    crow_steps(p, -1.0, 5.5, -3.0 + t / 2, ysh, st.pitch_deg, axis="x")
    crow_steps(p, -1.0, 5.5, 14.0 - t / 2, ysh, st.pitch_deg, axis="x")
    p.crates(-1.8, 3.8, 6, s=0.6)
    p.sacks(4.2, 3.6, 6)
    with p.fitting("barrels"):
        for k in range(6):
            p.barrel(6.0 + 0.7 * (k % 3), 3.2 + 0.7 * (k // 3), r=0.3)
    heap(p, "coal", 12.2, 3.5, 1.2, 1.0, y0, "coal heap")
    with p.fitting("bales"):
        for k in range(4):
            p.box("cloth", (-1.6 + 0.9 * (k % 2), y0 + 0.35 + 0.7 * (k // 2), 1.6), (0.85, 0.68, 1.2), chamfer=True)
    p.room("transit_shed", -2.6, -0.6, 13.6, 5.1, y0, ysh - 0.05, fixtures=3)
    # ---- the quay apron: crane, capstan, stacked cargo ----
    cxr, czr = 12.0, -5.2
    with p.fitting("quay crane"):
        p.box("timber", (cxr, y0 + 0.15, czr), (2.6, 0.3, 0.4))
        p.box("timber", (cxr, y0 + 0.15, czr), (0.4, 0.3, 2.6))
        p.tube("timber", (cxr, y0, czr), (cxr, y0 + 7.2, czr), 0.2, n=8)
        tip = (cxr - 0.6, y0 + 6.4, -11.2)
        p.tube("timber", (cxr, y0 + 1.2, czr), tip, 0.14, n=6)
        p.tube("timber", (cxr, y0 + 7.2, czr), tip, 0.06, n=6)
        p.tube("rope", tip, (tip[0], y0 + 1.0, tip[2]), 0.02, n=4)
        p.box("rope", (tip[0], y0 + 0.7, tip[2]), (0.9, 0.6, 0.9), collide=False)
        p.mb.add_cylinder("timber", 0.25, 0.25, 1.4, n_seg=10, center=(cxr, y0 + 0.9, czr + 0.7), rot=rot_z(PI / 2))
        for s in (-1, 1):
            p.box("timber", (cxr + s * 0.75, y0 + 0.6, czr + 0.7), (0.1, 1.2, 0.3))
        p._collide_box((cxr, y0 + 1.5, czr), (2.6, 3.0, 2.6), None)
    with p.fitting("capstan"):
        p.lathe("timber", [(0.4, 0.0), (0.32, 0.15), (0.32, 0.8), (0.42, 0.95), (0.0, 0.95)], -5.5, y0, -6.0, n=12)
        for k in range(4):
            a = k * PI / 2
            p.tube("timber", (-5.5, y0 + 0.85, -6.0), (-5.5 + 1.2 * math.sin(a), y0 + 0.85, -6.0 + 1.2 * math.cos(a)),
                   0.04, n=5)
    p.crates(2.0, -5.0, 5, ry=0.2, s=0.6)
    with p.fitting("cargo barrels"):
        for k in range(4):
            p.barrel(6.4 + 0.7 * k, -4.6, r=0.3)
    rope_coil(p, -1.0, -6.4, y0, 0.45, 3)
    p.room("quay_apron", -15.0, -8.0, 15.0, -1.0, y0, y0 + 3.0, enclosed=False, fixtures=0)
    return p


# ======================================================================================================================
# 10. yu_customs_gate (yuni) -- Rulings #47/#68: the Caravan Gate + hawāla clearinghouse
# ======================================================================================================================
def yu_customs_gate() -> Piece:
    st = style("yuni")
    p = new("yu_customs_gate", st, "Caravan Gate and hawala clearinghouse",
            src("yu_customs_gate", "Ruling #47 (Yuni Merchants' Guild = the old oasis patrician A'yan families); "
                "Ruling #68 (hawala / feiqian clearinghouses within +-15% bullion-settle bands)",
                "s3.3 yuni civic_customs_gate (Caravan Gate + A'yan hawala clearinghouse)"),
            {"ruling": "Ruling #47 (CONTINENTAL-SCOPE: the Yuni Merchants' Guild of oasis patrician A'yan families); "
                       "Ruling #68 (currencies clear across merchant guild houses -- the Yuni A'yan hawala -- within "
                       "+-15% bullion bands; deficits settle by bullion convoys)",
             "inputs": ["caravan-goods (inspected)", "customs-duties (qud)", "remittance-orders", "bullion"],
             "outputs": ["cleared-goods", "duty-receipts", "hawala-settlements", "bullion-convoy-orders"],
             "station": "counting_room"},
            venue="customs_gate", family="customs_gate", types=["customs_gate", "clearinghouse", "caravan_gate"])
    use(p, "brass")
    t = st.wall_t
    bt = st.batter
    y0 = p.ground_slab(-14.15, -6.15, 14.15, 5.15)
    H1, H2 = 4.4, 3.2
    yu = y0 + H1
    nob = {"all": 0.0}
    # ---- the clearinghouse (east; main door) ----
    walls(p, 3.2, -6.0, 14.0, 5.0, H1, skip=("left",), bat=nob,
          front=[(6.5, door(style="banded")), (9.0, win()), (11.8, win())],
          back=[(7.5, win(sill=2.4)), (12.0, win(sill=2.4))], right=[(-0.5, win())])
    xpart(p, 10.05, -0.65, 4.58, H1, [(1.5, door(w=1.0, style="iron", approach=1.6, inside=1.4))], t=0.3)
    zpart(p, -0.8, 9.9, 13.58, H1, t=0.3)
    st_ = p.stairs(4.2, -5.0, "+x", 1.1, y0, yu)
    p.floor(3.2, -5.58, 13.58, 4.58, yu, holes=[st_["hole"]])
    hx0, hz0, hx1, hz1 = st_["hole"]
    p.balustrade((hx0, hz1), (hx1, hz1), yu)
    walls(p, 3.2, -6.0, 14.0, 5.0, H2, y0=yu, skip=("left",), bat=nob, probe=False,
          front=[(6.5, win()), (9.5, win()), (12.0, win())], back=[(9.0, win())], right=[(-0.5, win())])
    yt = yu + H2
    p.roof_flat(3.2, -6.0, 14.0, 5.0, yt, parapet_sides=("front", "back", "right"))
    band(p, 3.2, -6.0, 14.0, 5.0, yu - 0.3, 0.3, sides=("front", "back", "right"), batter=0.0)
    # counting room: brokers' low desks on rugs, the sarraf's grilled counter, ledgers
    for xx in (4.5, 8.2):
        p.rug(xx, 2.5, 2.0, 1.6)
        p.desk(xx, 2.5, 1.4, 0.7, ry=PI)
    p.counter(8.6, 3.75, 1.8, 0.6, 1.0, ry=0.0, grille=True, grille_h=0.8)
    p.shelves(3.42, 1.0, 1.8, 0.4, 2.2, ry=PI / 2, goods="ledgers")
    p.pigeonholes(6.6, -3.6, 1.8, 1.3, ry=0.0)
    with p.fitting("bullion scale"):
        p.table(8.6, -2.2, 1.2, 0.7, 0.8)
        p.box("bronze", (8.6, y0 + 1.15, -2.2), (0.8, 0.03, 0.03), collide=False)
        p.cyl("bronze", 8.6, y0 + 0.8, -2.2, 0.03, 0.35, n=6, collide=False)
        for s in (-1, 1):
            p.cyl("bronze", 8.6 + s * 0.38, y0 + 0.95, -2.2, 0.12, 0.02, n=10, collide=False)
    p.room("hawala_counting_room", 3.2, -5.58, 9.9, 4.58, y0, yu - 0.2, fixtures=2)
    # strongroom
    for (sx, sz) in ((11.0, 3.9), (12.4, 3.9), (13.0, 2.3), (13.0, 0.6)):
        p.strongbox(sx, sz, ry=PI if sz > 3 else -PI / 2, s=0.62)
    with p.fitting("bullion"):
        for k in range(6):
            p.box("brass", (11.2 + 0.24 * (k % 3), y0 + 0.08 + 0.09 * (k // 3), 0.1), (0.2, 0.08, 0.1), chamfer=True)
        p._collide_box((11.45, y0 + 0.1, 0.1), (0.8, 0.2, 0.2), None)
    p.room("strongroom", 10.2, -0.65, 13.58, 4.58, y0, yu - 0.2, fixtures=1)
    # brokers' gallery upstairs
    p.rug(7.0, 1.6, 3.2, 2.2, y=yu)
    for (bx, bz, br) in ((5.4, 1.6, PI / 2), (8.6, 1.6, -PI / 2), (7.0, 3.9, PI)):
        p.bench(bx, bz, 1.8, 0.5, 0.35, ry=br, y=yu)
    p.table(7.0, 1.6, 1.0, 0.6, 0.35, y=yu)
    p.pigeonholes(12.6, 2.0, 1.6, 1.2, ry=-PI / 2, y=yu)
    p.room("brokers_gallery", 3.2, -5.58, 13.58, 4.58, yu, yt - 0.05, fixtures=2)
    # ---- the gate tower: passage below, gate chamber above ----
    walls(p, -3.2, -6.0, 3.2, 5.0, H1, bat=nob,
          front=[(0.0, gate(w=3.4, h=3.6))], back=[(0.0, gate(w=3.4, h=3.6))],
          left=[(-2.0, door(out=-1, style="plank"))], right=[(-2.0, door(out=-1, style="plank"))],
          noprobe=("left", "right"))
    p.floor(-2.78, -5.58, 2.78, 4.58, yu)
    walls(p, -3.2, -6.0, 3.2, 5.0, H2, y0=yu, bat=nob, probe=False,
          front=[(0.0, win(w=1.2, h=1.2, sill=1.1, grille=True))], back=[(0.0, win())], left=[(-0.5, win(sill=1.5))],
          right=[(0.0, door(out=-1, style="plank", approach=1.6, inside=1.6))])
    p.roof_flat(-3.2, -6.0, 3.2, 5.0, yt, parapet=1.2)
    for (xx, zz) in ((-2.95, 4.75), (2.95, 4.75), (-2.95, -5.75), (2.95, -5.75), (0.0, 4.75), (0.0, -5.75)):
        pinnacle(p, xx, zz, yt + 0.25 + 1.2 + 0.1, 1.2, 0.3)
    p.room("gate_passage", -2.78, -5.58, 2.78, 4.58, y0, yu - 0.2, fixtures=2)
    p.bench(-2.3, 0.5, 2.0, 0.45, 0.45, ry=PI / 2, y=yu)
    p.rug(0.0, -1.5, 2.4, 1.6, y=yu)
    p.room("gate_chamber", -2.78, -5.58, 2.78, 4.58, yu, yt - 0.05, fixtures=1)
    # pilasters flanking the gate, front and back, with their pinnacles
    for xx in (-2.55, 2.55):
        pilaster(p, xx, 5.0, yt + 0.25 + 1.2 + 0.2, 1, w=0.9, d=0.6, batter=0.0)
        pilaster(p, xx, -6.0, yt + 0.25 + 1.2 + 0.2, -1, w=0.9, d=0.6, batter=0.0)
    # ---- the customs hall (west, battered banco) ----
    walls(p, -14.0, -6.0, -3.2, 5.0, H1, skip=("right",), bat={"front": bt, "back": bt, "left": bt},
          front=[(-9.0, door(style="plank")), (-12.0, win()), (-6.0, win())],
          back=[(-12.0, win(sill=2.2)), (-6.0, win(sill=2.2))], left=[(-0.5, win())])
    ins = bt * (yu + 0.3)
    p.roof_flat(-14.0 + ins, -6.0 + ins, -3.2, 5.0 - ins, yu, parapet_sides=("front", "back", "left"))
    band(p, -14.0, -6.0, -3.2, 5.0, yu - 0.75, 0.3, sides=("front", "back", "left"))
    for xx in (-13.65, -6.6):
        pilaster(p, xx, 5.0, yu + 0.25 + st.parapet_h + 0.2, 1, batter=bt)
    for xx in (-13.65,):
        pilaster(p, xx, -6.0, yu + 0.25 + st.parapet_h + 0.2, -1, batter=bt)
    av = [(u - 0.6, u + 0.6) for u in (5.0,)] + [(u - 0.35, u + 0.35) for u in (2.0, 8.0)] + [(6.95, 7.75), (-0.1, 0.7)]
    torons(p, (-14.0, 5.0), (-3.2, 5.0), (0, 1), [y0 + 2.9, yu - 0.2], av, batter=bt)
    torons(p, (3.2, 5.0), (14.0, 5.0), (0, 1), [yu - 0.2, yt - 0.2], [(2.65, 3.95), (5.35, 6.25), (8.15, 9.05)])
    p.counter(-9.0, 0.9, 3.2, 0.7, 0.95, ry=0.0)
    p.table(-7.0, -3.6, 2.4, 0.9, 0.85)
    steelyard(p, -12.0, -3.2, ry=0.0)
    p.desk(-12.5, 2.8, 1.4, 0.7, ry=PI / 2)
    with p.fitting("bales"):
        for k in range(4):
            p.box("cloth", (-12.9 + 0.9 * (k % 2), y0 + 0.35 + 0.7 * (k // 2), -0.9), (0.85, 0.68, 1.1), chamfer=True)
    p.sacks(-5.6, 3.4, 4)
    p.crates(-5.2, -4.9, 3, s=0.55)
    p.room("customs_hall", -13.58, -5.58, -3.62, 4.58, y0, yu - 0.1, fixtures=3)
    return p


# ----------------------------------------------------------------------------------------------------------------------
def build() -> list:
    return [vern_cable_oil_rig(), trade_date_press(), yt_prohibition_gate(), tal_transfer_serai(),
            br_foothill_transfer_pen(), br_landcrab_jetty(), br_flyer_elevator_tree(), hl_rep_nauen_boatyard(),
            hl_rep_lake_quay(), yu_customs_gate()]


REQ_ROOMS = {
    "vern_cable_oil_rig": ("engine_room", "tool_dresser_shop", "derrick_floor", "tank_yard"),
    "trade_date_press": ("madbasa", "boiling_room", "jar_store", "date_court"),
    "yt_prohibition_gate": ("toll_house", "gate_passage", "inspection_hall", "seizure_cage"),
    "tal_transfer_serai": ("tally_office", "lung_salt_depot", "gate_passage", "drovers_lodging", "crawler_bay",
                           "transfer_dock", "mule_stables", "pannier_store", "courtyard"),
    "br_foothill_transfer_pen": ("tally_hut", "crawler_shed", "transfer_dock", "mule_pen"),
    "br_landcrab_jetty": ("salvage_store", "crab_stalls", "jetty_deck", "tidal_pen"),
    "br_flyer_elevator_tree": ("winch_house", "cage_landing", "crown_deck", "bough_landing"),
    "hl_rep_nauen_boatyard": ("joinery_store", "mould_loft", "building_shed"),
    "hl_rep_lake_quay": ("harbour_office", "transit_shed", "quay_apron"),
    "yu_customs_gate": ("hawala_counting_room", "strongroom", "brokers_gallery", "gate_passage", "gate_chamber",
                        "customs_hall"),
}


def check(pieces, meta_path: Path) -> None:
    import json
    doc = json.loads(meta_path.read_text(encoding="utf-8"))
    for p in pieces:
        pm = doc["prototypes"][f"{p.key}#0"]
        doors = [x for x in pm["lighting"]["portals"] if x["kind"] == "door"]
        assert len(doors) >= 2, f"{p.key}: {len(doors)} doors"
        for d_ in doors:
            if d_.get("archway"):
                continue
            assert d_["h"] >= 2.2 - 1e-3, f"{p.key}: door {d_['id']} only {d_['h']} m"
            assert d_["w"] >= 0.9, f"{p.key}: door {d_['id']} only {d_['w']} m wide"
        assert pm["tris"] <= 40000, f"{p.key}: {pm['tris']} tris"
        assert abs(pm["lighting"]["bounds"][1]) < 0.005
        names = {r["name"] for r in pm["rooms"]}
        for need in REQ_ROOMS[p.key]:
            assert need in names, f"{p.key}: no {need} room"
        io = pm.get("io") or {}
        assert io.get("inputs") and io.get("outputs") and io.get("station") and io.get("ruling"), f"{p.key}: io"
        assert not pm.get("laneDropped"), f"{p.key}: fittings dropped from door lanes: {pm.get('laneDropped')}"
        print(f"  ok {p.key} ({pm['culture']}, {pm['venue']}): {pm['w']}x{pm['d']}x{pm['h']} m, {pm['tris']} tris, "
              f"{len(doors)} doors, rooms {[r['name'] for r in pm['rooms']]}")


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
    glb, meta = K.write_pack(PACK, ps, title="Industry: transport and trade (workshop I/O chains)", culture="mixed")
    check(ps, meta)
    print(f"{PACK} OK")
