#!/usr/bin/env python3
"""
godot/tools/build_native_penal_cableway.py -- the `penal-cableway` native building pack (2026-12-15).

PENAL LABOUR SITES (Ruling #110; core/region/CONTRABAND-LAW-PENAL-SCOPE.md s4.2; settlements/ALL-BUILDS-REBUILD-PLAN.md
Queue 3 row 6 "Physical Penal Labor Sites": guarded quarry/mine/dredge/vat compound + chain-gang barracks). Each camp is
one placeable prototype, a walled compound entered by a gated street front (+z), with:
  * a CHAIN-GANG BARRACKS (enterable; two rows of bunks along the long walls, a centre aisle, the gang's shackle bars
    along the bunk ends, high barred windows; its door is the piece's main door);
  * a GUARD POST by the gate (the turnkeys' room: desk, key strongbox, arms rack, bench) and a timber WATCH TOWER;
  * the WORK FACE the scope names, drawn in the yard;
  * a muster rail where gangs are chained before marching out, and a water trough.
Sites (key, culture, scope):
  tal_penal_skarn_camp     talia                 PL-01 skarn / silver shafts (headframe, horse whim, windlass shaft,
                                                 ore-sorting loggia on marble columns, ore and tailings heaps)
  hl_rep_bore_stockade     highlands-republican  PL-02 / PL-05 Cascade-Drum karst bore face (dressed portal headwall cut
                                                 into a limestone hillside, shored bore gallery, rails to the spoil tip,
                                                 powder magazine; Republic term-convicts: lockers, no shackle bars, the
                                                 guard post keeps the hazard-pay tally desk -- Ruling #78)
  dhelv_penal_salt_quarry  zeijani               PL-03 salt / lime convict quarry + tuff-cistern cutters (stepped tuff
                                                 benches, derrick, cut blocks, rock-cut cistern, salt pans, lime kiln)
  et_penal_dredge_camp     eternian              PL-04 Ling-Ma canal dredging and kaolin pits (silt basin with a convict
                                                 treadwheel bucket-elevator, spoil tip, kaolin settling tanks, drying
                                                 racks, Censorate iron-tally post)
  pyl_slag_pit_camp        pylon                 Iziz row 3: Pylon Monolith slag-pits (slag heaps, breaking floor,
                                                 Monolith scrap plates on cradles, sorting bins, derrick)
  dalab_penal_clay_vats    dalab                 PL-06 Kleibruk clay pits and biogel-mash vats (giant scale, doors >= 3.6 m:
                                                 clay and lime pits, hip-roofed mash-vat court with four great vats)
  xa_penal_adit_camp       xanadu                PL-07 Strongwall scarp gold/copper adits and Lizard-March rampart corvee
                                                 (two adits in a rhyolite scarp, ore carts, the compound's right side a
                                                 crenellated rampart with a breach under repair and its scaffold)
  et_penal_salt_corvee_camp eternian             PL-09 Saltwhite Gate frontier salt-pan and mountain-road corvee
                                                 (appendix hub; salt pans, salt heaps, a road bed being metalled and
                                                 paved, stone roller, sett stacks)
  Skipped appendix hubs: PL-08 Shell (three kits named, no one culture for the plantation) and PL-10 Ria (barges are
  vessels, not a building).

THE VERGE OIL-BARREL CABLEWAY (CONTINENTAL-SCOPE Ruling #45; KIT-RIDE-ALONG-BUILDINGS s3.3 `ind_cableway_head`; ALL-BUILDS
plan Verge GH-03), culture `locus` (the Geomancers' kit, Yuni frame lineage, so the Yuni material set in Locus's blush
wash): a naphtha-winched jig-back drum cableway carrying sealed oil barrels up the 856 m Verge scarp.
  ind_cableway_head        upper (drive) station: winch hall (naphtha engine, flywheel, winding drum), barrel store,
                           cable bay with the track-rope anchors and the mouth saddles
  ind_cableway_tail        foot (return) station: loading shed, gauger's office, cable bay with the haul-rope return
                           sheave and the track-rope tension weights
  ind_cableway_pylon       a line pylon: hollow banco pier (inspection door, ladder) and a steel lattice tower with
                           the track-rope saddles and haul-rope sheaves
  ind_cableway_barrel_car  the car: carriage on the track rope, hanger, a steel cage of six sealed drums with a door
The cable geometry is recorded per piece in meta `cableAttach` (local frame; each rope's id, kind track|haul, side l|r,
pos, the direction it leaves the piece) and `cableway` (gauge, rope heights), so a scene can string the span later.

Run:  python godot/tools/build_native_penal_cableway.py           (writes godot/data/buildings/penal-cableway.glb + .json)
      python godot/tools/build_native_penal_cableway.py --dry     (compile only: tris, doors, lane moves; no bake)
"""
from __future__ import annotations

import math
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import _native_building_kit as K  # noqa: E402
from _native_building_kit import Opening, Piece, style  # noqa: E402
from _trailside_pbr import rot_x, rot_y, rot_z, TAU  # noqa: E402

PI = math.pi
PACK = "penal-cableway"

# extra material roles (lib, tint, keep, tile_m, rough_bias, metallic); one spec per role so every piece of a culture
# names the same material the same way
EXTRA = {
    "rock_skarn": ("rock.skarn.banded", (0.80, 0.80, 0.74), 0.75, 3.0, 0.0, 0.0),
    "rock_karst": ("rock.limestone.karst", (0.82, 0.80, 0.76), 0.75, 3.0, 0.0, 0.0),
    "rock_tuff": ("rock.hewn.drillmarked", (0.88, 0.80, 0.66), 0.7, 2.4, 0.0, 0.0),
    "rock_scarp": ("rock.rhyolite.flowbanded", (0.82, 0.74, 0.68), 0.75, 3.0, 0.0, 0.0),
    "spoil": ("ground.tailings.ore", (0.80, 0.76, 0.70), 0.75, 2.4, 0.05, 0.0),
    "ore": ("rock.gossan", (0.90, 0.84, 0.78), 0.75, 1.6, 0.0, 0.0),
    "salt": ("ground.salt", (0.97, 0.96, 0.93), 0.7, 2.0, 0.0, 0.0),
    "brine": ("ground.brine.mud", (0.55, 0.62, 0.64), 0.5, 2.0, -0.45, 0.0),
    "silt": ("ground.brown_mud_02", (0.62, 0.56, 0.46), 0.6, 2.0, -0.25, 0.0),
    "kaolin": ("ground.travertine.white", (0.96, 0.95, 0.91), 0.6, 1.6, 0.0, 0.0),
    "slag": ("ground.cinder", (0.56, 0.53, 0.50), 0.75, 2.0, 0.0, 0.0),
    "scrap": ("metal.ancient", (0.74, 0.73, 0.71), 0.7, 2.0, -0.05, 0.6),
    "rust": ("metal.rust.heavy", (0.78, 0.60, 0.48), 0.7, 1.6, 0.0, 0.45),
    "steel": ("metal.steel.hammered", (0.60, 0.60, 0.62), 0.7, 1.2, -0.05, 0.8),
    "clay": ("earth.clay.raw", (0.72, 0.52, 0.38), 0.6, 1.6, -0.35, 0.0),
    "lime": ("ground.travertine.white", (0.90, 0.92, 0.88), 0.5, 1.6, -0.3, 0.0),
    "mash": ("ground.brine.mud", (0.58, 0.62, 0.38), 0.5, 1.6, -0.5, 0.0),
    "gravel": ("ground.gravel042", (0.80, 0.78, 0.74), 0.75, 1.6, 0.0, 0.0),
    "rail": ("metal.rail.rusted", (0.70, 0.62, 0.56), 0.7, 1.0, -0.05, 0.6),
}


def xm(p: Piece, *roles: str) -> None:
    """Add the EXTRA material roles to a piece."""
    for r in roles:
        lib, tint, keep, tile, rb, met = EXTRA[r]
        p.add_mat(r, None, lib=lib, tint=tint, keep=keep, tile_m=tile, rough_bias=rb, metallic=met, out_res=512)


# ----------------------------------------------------------------------------------------------------------------------
# small geometry helpers (in this builder, not the kernel)
# ----------------------------------------------------------------------------------------------------------------------
def heap(p: Piece, role: str, cx: float, cz: float, rx: float, rz: float, h: float, seed: int = 1, y: float = 0.0,
         n: int = 14, collide: bool = True) -> None:
    """A spoil/ore/slag/salt heap: a lumpy mound with its full footprint on y (no egg standing on its tip), flat-shaded,
    world-metre UVs."""
    rng = np.random.default_rng(seed)
    k = rng.uniform(0.0, TAU, 4)
    prof = [(1.0, 0.0), (0.86, 0.32), (0.6, 0.64), (0.3, 0.88)]
    rings = []
    for (fr, fy) in prof:
        ring = []
        for i in range(n):
            a = TAU * i / n
            wob = 1.0 + 0.12 * math.cos(2 * a + k[0]) + 0.07 * math.sin(3 * a + k[1])
            hy = 0.0 if fy == 0.0 else h * fy * (1.0 + 0.07 * math.sin(4 * a + k[2]))
            ring.append(np.array([cx + rx * fr * wob * math.sin(a), y + hy, cz + rz * fr * wob * math.cos(a)]))
        rings.append(ring)
    apex = np.array([cx + 0.08 * rx * math.cos(k[3]), y + h, cz + 0.08 * rz * math.sin(k[3])])
    faces = []
    for j in range(len(rings) - 1):
        for i in range(n):
            a, b = rings[j][i], rings[j][(i + 1) % n]
            c, d = rings[j + 1][(i + 1) % n], rings[j + 1][i]
            faces.append([a, b, c])
            faces.append([a, c, d])
    for i in range(n):
        faces.append([rings[-1][i], rings[-1][(i + 1) % n], apex])
    inv_t = 1.0 / max(p.mats[role].tile_m, 0.05)
    ctr = np.array([cx, y + h * 0.25, cz])
    P, N, U, I = [], [], [], []
    for f in faces:
        nn = np.cross(f[1] - f[0], f[2] - f[0])
        ln = np.linalg.norm(nn)
        if ln < 1e-9:
            continue
        nn /= ln
        if float(nn @ (sum(f) / 3 - ctr)) < 0:
            nn = -nn
        ref = np.array([0.0, 1.0, 0.0]) if abs(nn[1]) < 0.9 else np.array([1.0, 0.0, 0.0])
        ta = np.cross(ref, nn)
        ta /= np.linalg.norm(ta)
        ba = np.cross(nn, ta)
        base = len(P)
        for q in f:
            P.append(q)
            N.append(nn)
            U.append((float(q @ ta) * inv_t, -float(q @ ba) * inv_t))
        I.extend([base, base + 1, base + 2])
    p.mb.add_raw(role, np.array(P, np.float32), np.array(N, np.float32), np.array(U, np.float32), np.array(I, np.uint32))
    if collide:
        p._collide_box((cx, y + h * 0.35, cz), (rx * 1.4, h * 0.7, rz * 1.4), None)


def prism_x(p: Piece, role: str, poly_zy, x0: float, x1: float, collide: bool = True) -> None:
    """A convex (z, y) profile extruded from x0 to x1."""
    p.prism(role, poly_zy, (x0, 0.0, 0.0), (0, 0, 1), (0, 1, 0), -(x1 - x0), collide=collide)


def oil_drum(p: Piece, x: float, z: float, y: float = 0.0, r: float = 0.29, h: float = 0.88, role: str = "rust") -> None:
    """A sealed steel oil drum: body, two rolling hoops, the lid with its bung (one fitting)."""
    with p.fitting("oil drum"):
        p.lathe(role, [(0.0, 0.0), (r, 0.0), (r, h), (0.0, h)], x, y, z, n=12)
        for hh in (h * 0.33, h * 0.66):
            p.lathe(role, [(r + 0.012, hh - 0.02), (r + 0.012, hh + 0.02)], x, y, z, n=12)
        p.cyl("steel", x + r * 0.5, y + h, z, 0.035, 0.02, n=6, collide=False)
        p._collide_box((x, y + h / 2, z), (2 * r, h, 2 * r), None)


def drum_group(p: Piece, pts, y: float = 0.0) -> None:
    for (x, z) in pts:
        oil_drum(p, x, z, y)


def rails(p: Piece, x: float, z0: float, z1: float, gauge: float = 0.9) -> None:
    """A mine-cart track along z: sleepers and two rails, low enough to step over."""
    n = max(2, int(abs(z1 - z0) / 0.7))
    for i in range(n + 1):
        zz = z0 + (z1 - z0) * i / n
        p.box("timber", (x, 0.04, zz), (gauge + 0.5, 0.08, 0.18), collide=False)
    for s in (-1, 1):
        p.box("rail", (x + s * gauge / 2, 0.12, (z0 + z1) / 2), (0.06, 0.08, abs(z1 - z0)), collide=False)


def mine_cart(p: Piece, x: float, z: float, gauge: float = 0.9, load: str = "ore") -> None:
    """A tub on the rails: four wheels, a tapered iron tub heaped with its load (one fitting)."""
    with p.fitting("mine cart"):
        for sx in (-1, 1):
            for sz in (-1, 1):
                p.mb.add_cylinder("metal", 0.17, 0.17, 0.06, n_seg=10, center=(x + sx * gauge / 2, 0.33, z + sz * 0.42),
                                  rot=rot_z(PI / 2))
        p.box("metal", (x, 0.55, z), (gauge + 0.1, 0.12, 1.3), collide=False)
        p.solid("metal", [(x - 0.6, 0.6, z - 0.75), (x + 0.6, 0.6, z - 0.75), (x + 0.6, 0.6, z + 0.75), (x - 0.6, 0.6, z + 0.75),
                         (x - 0.72, 1.25, z - 0.85), (x + 0.72, 1.25, z - 0.85), (x + 0.72, 1.25, z + 0.85), (x - 0.72, 1.25, z + 0.85)],
                [(0, 1, 2, 3), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)])
        heap(p, load, x, z, 0.62, 0.75, 0.3, seed=int(abs(x * 13 + z * 7)) + 3, y=1.24, n=10, collide=False)
        p._collide_box((x, 0.65, z), (1.5, 1.3, 1.8), None)


def shed_canopy(p: Piece, x0: float, z0: float, x1: float, z1: float, y_lo: float, y_hi: float, role: str = "roof",
                post_role: str = "timber", posts_x: int = 3, post_r: float = 0.14, pillar: bool = False) -> None:
    """An open lean-to canopy on posts (high edge at z0): posts at both eaves, eave beams, a tilted roof slab."""
    for zz, yy in ((z0 + 0.25, y_hi), (z1 - 0.25, y_lo)):
        for i in range(posts_x):
            xx = x0 + 0.25 + (x1 - x0 - 0.5) * i / max(1, posts_x - 1)
            if pillar:
                p.pillar(xx, zz, yy - 0.2, r=post_r, y0=0.0, role=post_role)
            else:
                p.box(post_role, (xx, (yy - 0.2) / 2, zz), (2 * post_r, yy - 0.2, 2 * post_r))
        p.box("timber", ((x0 + x1) / 2, yy - 0.1, zz), (x1 - x0, 0.2, 0.22), collide=False)
    run = (z1 - z0) - 0.5
    ang = math.atan2(y_hi - y_lo, run)
    L = math.hypot(run, y_hi - y_lo) + 0.9
    p.box(role, ((x0 + x1) / 2, (y_hi + y_lo) / 2 + 0.08, (z0 + z1) / 2), (x1 - x0 + 0.6, 0.12, L), rot=rot_x(ang))


# ----------------------------------------------------------------------------------------------------------------------
# camp parts
# ----------------------------------------------------------------------------------------------------------------------
def roof_for(p: Piece, kind: str, x0: float, z0: float, x1: float, z1: float, y: float, merl: bool = False,
             crow: bool = False, overhang=None) -> None:
    st = p.style
    if kind == "gable":
        yr = p.roof_gable(x0, z0, x1, z1, y, axis="x" if (x1 - x0) >= (z1 - z0) else "z", overhang=overhang)
        if crow:
            crow_steps(p, x0, z0, x1, z1, y, yr)
    elif kind == "hip":
        p.roof_hip(x0, z0, x1, z1, y, overhang=overhang)
    else:
        p.roof_flat(x0, z0, x1, z1, y)
        if st.cornice:
            p.cornice(x0, z0, x1, z1, y - 0.3)
        if merl and st.parapet_h > 0.05:
            pt = min(0.3, st.wall_t * 0.8)
            p.merlons(x0, z0, x1, z1, y + 0.25 + st.parapet_h + 0.1, h=0.45, w=0.45, gap=0.45, t=pt)
    if st.ornament:
        p.band(x0, z0, x1, z1, y - (0.75 if kind == "flat" else 0.45), 0.3)


def crow_steps(p: Piece, x0: float, z0: float, x1: float, z1: float, y: float, yr: float, n: int = 5) -> None:
    """Highlands-republican crow-step gables on the two gable ends of an x-axis gable roof (3 cm proud of the gable)."""
    gt = p.style.wall_t
    zc, half = (z0 + z1) / 2, (z1 - z0) / 2
    slope = (yr - y) / half
    for xe in (x0 + gt / 2, x1 - gt / 2):
        for s in (-1, 1):
            for k in range(n):
                d0, d1 = half * k / n, half * (k + 1) / n           # from the ridge outward
                top = y + (half - d0) * slope + 0.16 / math.cos(math.atan(slope)) + 0.22
                zz = zc + s * (d0 + d1) / 2
                p.box("trim", (xe, (y + top) / 2, zz), (gt + 0.06, top - y, d1 - d0 - 0.04), collide=False)


def barracks(p: Piece, x0: float, z0: float, x1: float, z1: float, h: float, *, sc: float = 1.0, chains: bool = True,
             lockers: bool = False, crow: bool = False, merl: bool = False, beds: str = "bunk", roof=None) -> None:
    """The chain-gang barracks: door in the middle of the front (+z) long wall, high barred windows, two rows of bunks
    with their heads to the long walls and a centre aisle, shackle bars along the bunk ends (not for the Republic's
    term-convicts: lockers instead), water and slop barrels at the ends."""
    st = p.style
    t = st.wall_t
    p.ground_slab(x0 - 0.1, z0 - 0.1, x1 + 0.1, z1 + 0.1)
    y0 = p.y0
    L = x1 - x0
    dw = max(st.door_w, 1.2 * sc)
    xc = (x0 + x1) / 2
    win = dict(kind="window", w=0.7 * sc, h=0.5 * sc, sill=h - 1.45 * sc, grille=True, arch="flat")
    nw = max(2, int(L / 3.2))
    back_w = [Opening(-L / 2 + (i + 0.5) * L / nw, **win) for i in range(nw)]
    front_w = [Opening(s * (L / 2 - 1.6 * sc), **win) for s in (-1, 1)]
    p.rect_walls(x0 + t / 2, z0 + t / 2, x1 - t / 2, z1 - t / 2, h,
                 sides={"front": [Opening(0.0, kind="door", w=dw, style="iron", inside=1.8, approach=2.4)] + front_w,
                        "back": back_w,
                        "left": [Opening(0.0, **win)], "right": [Opening(0.0, **win)]})
    ix0, iz0, ix1, iz1 = x0 + t, z0 + t, x1 - t, z1 - t
    bl = 3.4 if beds == "bed" else 2.0 * sc            # "bed": the Dalab giants' pallets, one high
    bwid = 1.5 if beds == "bed" else 0.9 * sc
    pitch = bwid + 0.2 * sc
    nb = int((ix1 - ix0 - (0.9 if lockers else 0.5) * 2) / pitch)
    xs = [ix0 + (ix1 - ix0) / 2 + (i - (nb - 1) / 2) * pitch for i in range(nb)]
    gap = dw / 2 + 0.42 + 0.45 * sc
    for row, zb in (("back", iz0 + bl / 2 + 0.05), ("front", iz1 - bl / 2 - 0.05)):
        for x in xs:
            if row == "front" and abs(x - xc) < gap + bwid / 2:
                continue
            if beds == "bed":
                p.bed(x, zb, 0.0, y0, w=bwid, l=bl)
            else:
                p.bunk(x, zb, 0.0, y0, w=bwid, l=bl)
    zbar_b = iz0 + bl + 0.12
    zbar_f = iz1 - bl - 0.12
    if chains:
        segs = [(zbar_b, ix0 + 0.3, ix1 - 0.3), (zbar_f, ix0 + 0.3, xc - gap - 0.2), (zbar_f, xc + gap + 0.2, ix1 - 0.3)]
        for (zz, a, b) in segs:
            if b - a < 0.6:
                continue
            p.tube("metal", (a, y0 + 0.28, zz), (b, y0 + 0.28, zz), 0.025, n=6)
            npost = max(2, int((b - a) / 2.0) + 1)
            for i in range(npost):
                xx = a + (b - a) * i / (npost - 1)
                p.box("metal", (xx, y0 + 0.15, zz), (0.07, 0.3, 0.07), collide=False)
            for x in xs:
                if a + 0.1 < x < b - 0.1:
                    p.mb.add_torus("metal", 0.06, 0.012, n_maj=8, n_min=4, axis="x", offset=(x, y0 + 0.22, zz))
    if lockers:
        for (xx, ry) in ((ix0 + 0.22, PI / 2), (ix1 - 0.22, -PI / 2)):
            p.shelves(xx, (iz0 + iz1) / 2, min(1.6, (iz1 - iz0) - 2 * bl - 0.6), 0.4, 1.9 * sc, ry=ry, y=y0, n=4, goods="sacks")
    else:
        p.barrel(ix0 + 0.4, (iz0 + iz1) / 2, y0)
        p.barrel(ix1 - 0.4, (iz0 + iz1) / 2, y0, r=0.25, h=0.5)
    p.room("chain_gang_barracks", ix0, iz0, ix1, iz1, y0, y0 + h - 0.05, fixtures=2)
    roof_for(p, roof or st.roof, x0, z0, x1, z1, y0 + h, merl=merl, crow=crow, overhang=0.15 if crow else None)


def guard_post(p: Piece, x0: float, z0: float, x1: float, z1: float, h: float, *, sc: float = 1.0, pay: bool = False,
               merl: bool = False, dome: bool = False, roof=None) -> None:
    """The turnkeys' guard post inside the gate: door in its left (-x) wall toward the gate lane, barred windows, a desk,
    the key strongbox, an arms rack and a bench (the Republic's also keeps the hazard-pay tally: pigeonholes and a grilled
    pay counter)."""
    st = p.style
    t = st.wall_t
    p.ground_slab(x0 - 0.1, z0 - 0.1, x1 + 0.1, z1 + 0.1)
    y0 = p.y0
    D = z1 - z0
    dw = st.door_w
    Ll = D - 2 * t
    u = Ll / 2 - dw / 2 - 0.3
    win = dict(kind="window", w=0.8 * sc, h=0.8 * sc, sill=1.1 * sc, grille=True)
    p.rect_walls(x0 + t / 2, z0 + t / 2, x1 - t / 2, z1 - t / 2, h,
                 sides={"left": [Opening(u, kind="door", w=dw, style="iron", inside=1.6, approach=2.2)],
                        "back": [Opening(0.0, **win)], "front": [Opening(0.0, **win)]})
    ix0, iz0, ix1, iz1 = x0 + t, z0 + t, x1 - t, z1 - t
    p.desk(ix1 - 0.9 * sc, iz0 + 0.6 * sc, 1.3 * sc, 0.65 * sc, ry=PI, y=y0)
    p.strongbox(ix0 + 0.45, iz0 + 0.45, y=y0, s=0.55 * sc)
    p.rack((ix0 + ix1) / 2 - 0.2, iz0 + 0.18, min(1.4, ix1 - ix0 - 2.6), 1.8 * sc, y=y0, role="timber", n=2)
    p.bench(ix1 - 0.3 * sc, (iz0 + iz1) / 2 + 0.6 * sc, 1.5 * sc, 0.4 * sc, 0.45 * sc, ry=PI / 2, y=y0)
    if pay:
        p.pigeonholes(ix1 - 1.0, iz1 - 0.22, 1.2, 1.0, ry=PI, y=y0, y_base=0.9)
    p.room("guard_post", ix0, iz0, ix1, iz1, y0, y0 + h - 0.05, fixtures=1)
    kind = roof or st.roof
    roof_for(p, kind, x0, z0, x1, z1, y0 + h, merl=merl)
    if dome and kind == "flat":
        p.roof_dome((x0 + x1) / 2, (z0 + z1) / 2, min(x1 - x0, z1 - z0) * 0.28, y0 + h + 0.25, drum_h=0.5)


def watch_tower(p: Piece, cx: float, cz: float, *, sc: float = 1.0, h: float = 4.6, s: float = 2.4,
                roof: str = "hip") -> None:
    """A timber watch tower: four posts with braces, a railed platform, a small roof, a ladder up the back."""
    h *= sc
    s *= sc
    a = s / 2
    top = h + 2.3 * sc
    for sx in (-1, 1):
        for sz in (-1, 1):
            p.box("timber", (cx + sx * a, top / 2, cz + sz * a), (0.2 * sc, top, 0.2 * sc))
    for (pa, pb) in (((-a, -a), (a, -a)), ((a, -a), (a, a)), ((a, a), (-a, a)), ((-a, a), (-a, -a))):
        p.tube("timber", (cx + pa[0], 0.3, cz + pa[1]), (cx + pb[0], h - 0.3, cz + pb[1]), 0.06, n=6)
        p.tube("timber", (cx + pb[0], 0.3, cz + pb[1]), (cx + pa[0], h - 0.3, cz + pa[1]), 0.06, n=6)
    p.box("plank", (cx, h - 0.06, cz), (s + 0.4, 0.12, s + 0.4))
    e = a + 0.18
    p.balustrade((cx - e, cz + e), (cx + e, cz + e), h, h=1.0, spacing=0.3)
    p.balustrade((cx + e, cz + e), (cx + e, cz - e), h, h=1.0, spacing=0.3)
    p.balustrade((cx - e, cz - e), (cx - e, cz + e), h, h=1.0, spacing=0.3)
    p.balustrade((cx + e, cz - e), (cx + 0.45, cz - e), h, h=1.0, spacing=0.3)      # ladder gap on the back
    p.balustrade((cx - 0.45 - 0.0, cz - e), (cx - e, cz - e), h, h=1.0, spacing=0.3)
    p.ladder(cx, cz - e - 0.12, 0.0, h + 0.9, ry=0.0, w=0.5)
    if roof == "hip":
        p.roof_hip(cx - a - 0.1, cz - a - 0.1, cx + a + 0.1, cz + a + 0.1, top, overhang=0.35, wall_t=0.0, pitch=30)
    else:
        p.box("plank", (cx, top + 0.08, cz), (s + 0.8, 0.16, s + 0.8))
        p.box("trim", (cx, top + 0.2, cz), (s + 0.9, 0.08, s + 0.9), collide=False)


def camp(key: str, culture: str, *, name: str, src: str, io: dict, W: float, D: float, work, sc: float = 1.0,
         wall_role: str = "wall", wall_h: float = 3.4, bar=(13.0, 6.8), guard=(5.2, 4.6), chains: bool = True,
         lockers: bool = False, crow: bool = False, merl: bool = False, dome: bool = False, pay: bool = False,
         tower_roof: str = "hip", gate_w: float = 3.2, skip=(), style_over=None, beds: str = "bunk",
         extra=(), types=None) -> Piece:
    st = style(culture, **(style_over or {}))
    p = Piece(key, st, "penal_labor_site", src, name=name, family="penal_labor_site",
              types=types or ["penal_labor_site", "chain_gang_barracks", "guard_post"], wealth=0.3)
    p.io = io
    xm(p, *extra)
    t = st.wall_t
    tc = max(0.45, t) * (1.25 if sc > 1 else 1.0)
    X0, Z0, X1, Z1 = -W / 2, -D / 2, W / 2, D / 2
    bw, bd = bar
    bx0, bz0 = X0 + tc + 1.5 * sc, Z0 + tc + 1.5 * sc
    bh = max(st.storey_h, st.door_h + 0.9)
    barracks(p, bx0, bz0, bx0 + bw, bz0 + bd, bh, sc=sc, chains=chains, lockers=lockers, crow=crow, merl=merl, beds=beds)
    gx = X0 + 7.0 * sc
    gw_, gd_ = guard
    gpx0 = gx + gate_w / 2 + 1.4 * sc
    gpz1 = Z1 - tc - 1.0 * sc
    guard_post(p, gpx0, gpz1 - gd_, gpx0 + gw_, gpz1, max(st.storey_h, st.door_h + 0.9), sc=sc, pay=pay, merl=merl,
               dome=dome)
    watch_tower(p, X1 - tc - 2.6 * sc, Z1 - tc - 2.6 * sc, sc=sc, roof=tower_roof)
    # muster rail (the gangs are chained here before they march out) and a trough by the gate
    mz = bz0 + bd + 4.5 * sc
    ma, mb_ = bx0 + 0.4, bx0 + min(4.5 * sc, bw / 2 - 2.0 * sc)
    p.tube("metal", (ma, 0.85, mz), (mb_, 0.85, mz), 0.03, n=6)
    for i in range(3):
        xx = ma + (mb_ - ma) * i / 2
        p.box("timber", (xx, 0.5, mz), (0.18, 1.0, 0.18))
    for i in range(6):
        xx = ma + 0.3 + (mb_ - ma - 0.6) * i / 5
        p.mb.add_torus("metal", 0.07, 0.013, n_maj=8, n_min=4, axis="x", offset=(xx, 0.74, mz))
    p.trough(X0 + tc + 1.1, Z1 - tc - 3.2 * sc, 1.6, ry=PI / 2, y=0.0)
    wx0, wx1 = bx0 + bw + 2.5 * sc, X1 - tc - 0.8
    wz0, wz1 = Z0 + tc + 0.6, Z1 - tc - 6.2 * sc
    work(p, wx0, wz0, wx1, wz1, dict(X0=X0, Z0=Z0, X1=X1, Z1=Z1, tc=tc, sc=sc, gx=gx))
    gh = max(2.8, st.door_h + 0.4)
    p.compound_wall(X0 + tc / 2, Z0 + tc / 2, X1 - tc / 2, Z1 - tc / 2, wall_h, t=tc, role=wall_role, skip=skip,
                    gates={"front": [Opening(gx, kind="gate", w=gate_w, h=gh, approach=2.4, inside=2.0)]})
    p.room("compound_yard", X0 + tc, Z0 + tc, X1 - tc, Z1 - tc, 0.0, 3.0, enclosed=False, fixtures=0)
    return p


def rock_portal(p: Piece, role: str, x0: float, x1: float, zb: float, zf: float, H: float, portals, *,
                head_role: str = "plinth", head_t: float = 0.9, slope: float = 1.0, room_prefix: str = "bore_gallery",
                shoring: bool = True) -> list:
    """A hillside (rock) from z = zb back to the portal line zf, rising to H, with arched portals: a dressed headwall
    with the arch(es), each opening into a shored gallery cut `depth` metres into the hill (side walls, the working face
    at its end, a rock ceiling). The hill's front stands vertical behind the headwall up to its top, then slopes back.
    portals: [(gx, gw, gh, depth)]. Returns the gallery boxes."""
    ps = sorted(portals, key=lambda q: q[0])
    hz = zf - head_t / 2                     # the headwall's back face; the hill starts here
    hw_h = max(gh + gw / 2 for (_, gw, gh, _) in ps) + 1.5
    # the headwall (portal face) across the portals
    hx0 = ps[0][0] - ps[0][1] / 2 - 2.2
    hx1 = ps[-1][0] + ps[-1][1] / 2 + 2.2
    mid = (hx0 + hx1) / 2
    ops = [Opening(gx - mid, w=gw, h=gh, kind="arch", arch="round", inside=2.6, approach=2.4) for (gx, gw, gh, _) in ps]
    p.wall((hx0, zf), (hx1, zf), hw_h, t=head_t, y0=0.0, openings=ops, role=head_role)
    p.box(head_role, ((hx0 + hx1) / 2, hw_h + 0.12, zf), (hx1 - hx0 + 0.2, 0.24, head_t + 0.2), collide=False)

    def hill_block(a: float, b: float, y_bot: float, z_front: float = hz) -> None:
        if b - a < 0.05:
            return
        zt = z_front - slope * (H - hw_h)
        poly = [(zb, y_bot), (z_front, y_bot), (z_front, hw_h), (zt, H), (zb, H)]
        prism_x(p, role, poly, a, b)

    gal = []
    cur = x0
    wt = 0.6
    for (gx, gw, gh, dep) in ps:
        a, b = gx - gw / 2, gx + gw / 2
        yc = gh + gw / 2 + 0.1
        zback = hz - dep
        hill_block(cur, a - wt, 0.0)
        for (sa, sb) in ((a - wt, a), (b, b + wt)):                       # gallery side walls
            p.box(role, ((sa + sb) / 2, (yc + 0.5) / 2, (zback + hz) / 2), (sb - sa, yc + 0.5, hz - zback))
        p.box(role, (gx, (yc + 0.5) / 2, (zb + zback) / 2), (gw, yc + 0.5, zback - zb))       # the working face
        p.box(role, (gx, yc + 0.25, (zback + hz) / 2), (gw, 0.5, hz - zback))                 # the gallery's rock ceiling
        hill_block(a - wt, b + wt, yc + 0.5)                                                   # the hill over it
        if shoring:
            k = max(2, int(dep / 1.6))
            for i in range(k):
                zz = hz - 0.6 - i * (dep - 1.0) / max(1, k - 1)
                for s in (-1, 1):
                    p.box("timber", (gx + s * (gw / 2 - 0.12), (yc - 0.1) / 2, zz), (0.2, yc - 0.1, 0.2))
                p.box("timber", (gx, yc - 0.12, zz), (gw - 0.04, 0.22, 0.24), collide=False)
        gal.append((a, zback, b, hz, yc))
        p.room(f"{room_prefix}{'' if len(ps) == 1 else len(gal)}", a, zback, b, hz, 0.0, yc - 0.15, fixtures=1)
        cur = b + wt
    hill_block(cur, x1, 0.0)
    # break the hill's box silhouette: talus fans against both ends and the headwall's flanks, rock knolls on top
    zt = hz - slope * (H - hw_h)
    # (each fan kept clear of the nearest gallery mouth: the heap's wobble reaches ~1.2 rx)
    rl = min(3.0, (ps[0][0] - ps[0][1] / 2 - wt - x0) / 2.4)
    rr = min(3.0, (x1 - ps[-1][0] - ps[-1][1] / 2 - wt) / 2.4)
    for k, (xx, rx, hh) in enumerate(((x0 + 1.05 * rl, rl, H * 0.8), (x1 - 1.05 * rr, rr, H * 0.8))):
        if rx < 0.6:
            continue
        heap(p, role, xx, (zb + hz) / 2 + 0.9, rx, (hz - zb) / 2 + 0.4, hh, seed=101 + k)
    for k, xx in enumerate((hx0 - 0.9, hx1 + 0.9)):
        if x0 + 1.0 < xx < x1 - 1.0:
            heap(p, role, xx, hz + 0.3, 1.5, 1.2, hw_h * 0.55, seed=111 + k)
    # knolls: two staggered rows of low lumps sunk 0.9 m into the hilltop (no base edge shows, none floats over the slope)
    n_k = max(3, int((x1 - x0) / 3.2))
    rng = np.random.default_rng(int(abs(x0 * 7 + zb * 3)) + 5)
    for k in range(n_k):
        xx = x0 + (x1 - x0) * (k + 0.5) / n_k + rng.uniform(-0.6, 0.6)
        back = k % 2 == 0
        zz = zb + (zt - zb) * (0.3 if back else 0.75) + rng.uniform(-0.4, 0.4)
        rxk = (x1 - x0) / n_k * rng.uniform(0.75, 1.05)
        rzk = max(0.9, (zt - zb) * rng.uniform(0.25, 0.4))
        xx = min(max(xx, x0 + 1.25 * rxk), x1 - 1.25 * rxk)
        zz = min(max(zz, zb + 1.25 * rzk), zt + 0.8 - 1.25 * rzk)
        heap(p, role, xx, zz, rxk, rzk, rng.uniform(1.4, 2.4) if back else rng.uniform(1.1, 1.7),
             seed=121 + k, y=H - 0.9, n=10, collide=False)
    return gal


# ----------------------------------------------------------------------------------------------------------------------
# work faces
# ----------------------------------------------------------------------------------------------------------------------
def work_skarn(p: Piece, wx0: float, wz0: float, wx1: float, wz1: float, c: dict) -> None:
    """PL-01: the skarn/silver shafts. A headframe over the main shaft wound by a horse whim, a windlass over the second
    shaft, rails from the shaft to an ore-sorting loggia on marble columns (clay-tile lean-to), ore and tailings heaps."""
    hx, hz = wx0 + 4.5, wz0 + 5.0
    p.headframe(hx, hz, h=8.5, y=0.0, shaft=2.2)
    # horse whim: a vertical drum on a king post, a sweep arm, the rope to the headframe sheave
    wxh, wzh = wx0 + 4.5, wz0 + 13.0
    p.cyl("timber", wxh, 0.0, wzh, 0.16, 4.2, n=8)
    p.cyl("plank", wxh, 1.3, wzh, 0.9, 0.9, n=14)
    p.box("timber", (wxh, 4.2, wzh), (2.6, 0.2, 0.2), collide=False)
    for s in (-1, 1):
        p.tube("timber", (wxh + s * 1.3, 4.2, wzh), (wxh + s * 1.6, 0.0, wzh), 0.08, n=6)
    p.tube("timber", (wxh, 1.1, wzh), (wxh + 4.0, 1.1, wzh + 0.4), 0.07, n=6)
    p.tube("metal", (wxh, 2.15, wzh - 0.9), (hx, 9.5, hz + 0.9), 0.015, n=4)
    # second shaft with a windlass
    sx, sz = wx0 + 11.5, wz0 + 4.0
    for s in (-1, 1):
        p.box("plinth", (sx + s * 0.95, 0.25, sz), (0.3, 0.5, 2.2))
        p.box("plinth", (sx, 0.25, sz + s * 0.95), (1.6, 0.5, 0.3))
    p.box("liquid", (sx, 0.02, sz), (1.6, 0.02, 1.6), collide=False)
    for s in (-1, 1):
        p.box("timber", (sx + s * 1.25, 0.75, sz), (0.16, 1.5, 0.16))
    p.mb.add_cylinder("timber", 0.14, 0.14, 2.4, n_seg=10, center=(sx, 1.35, sz), rot=rot_z(PI / 2))
    p.tube("timber", (sx + 1.3, 1.35, sz), (sx + 1.3, 1.0, sz + 0.45), 0.03, n=4)
    p.tube("metal", (sx, 1.25, sz + 0.12), (sx, 0.1, sz + 0.12), 0.012, n=4)
    # rails from the shaft to the sorting loggia, a tub on them
    rails(p, hx + 0.0, hz + 1.6, wz0 + 9.5)
    mine_cart(p, hx, wz0 + 8.4)
    # ore-sorting loggia: marble columns, clay-tile lean-to, sorting tables with ore
    lx0, lz0, lx1, lz1 = wx0 + 8.5, wz0 + 9.0, wx1 - 0.5, wz0 + 15.0
    shed_canopy(p, lx0, lz0, lx1, lz1, 3.4, 4.3, role="roof", post_role="plinth", posts_x=4, post_r=0.2, pillar=True)
    for i in range(3):
        tx = lx0 + 1.6 + i * (lx1 - lx0 - 3.2) / 2
        p.table(tx, (lz0 + lz1) / 2, 2.0, 0.9, 0.85, y=0.0)
        heap(p, "ore", tx, (lz0 + lz1) / 2, 0.6, 0.25, 0.2, seed=11 + i, y=0.85, n=8, collide=False)
    p.room("ore_sorting_loggia", lx0, lz0, lx1, lz1, 0.0, 3.3, enclosed=False, fixtures=1)
    heap(p, "ore", wx1 - 3.0, wz0 + 4.0, 2.4, 2.0, 1.6, seed=3)
    heap(p, "spoil", wx1 - 2.6, wz1 - 2.0, 2.8, 2.2, 2.2, seed=5)
    heap(p, "spoil", wx0 + 2.4, wz0 + 1.8, 1.6, 1.3, 0.9, seed=6)


def work_bore(p: Piece, wx0: float, wz0: float, wx1: float, wz1: float, c: dict) -> None:
    """PL-02/05: the Cascade-Drum bore face. A dressed headwall with the round-arched bore portal set into a karst
    hillside, the shored bore gallery ending at the working face (a rubble heap before it), rails out to the spoil tip,
    a tub, the drill-steel rack, and a slate-roofed powder magazine."""
    zf = wz0 + 8.0
    gx = (wx0 + wx1) / 2 - 1.0
    rock_portal(p, "rock_karst", wx0, wx1, wz0, zf, 9.0, [(gx, 4.0, 2.9, 6.5)], head_role="plinth", head_t=1.0)
    heap(p, "spoil", gx, zf - 0.5 - 6.5 + 0.9, 1.5, 0.7, 0.7, seed=21)
    rails(p, gx, zf - 0.5 - 6.5 + 2.0, wz1 - 0.6)
    mine_cart(p, gx, zf + 4.4, load="spoil")
    heap(p, "spoil", wx1 - 2.6, wz1 - 2.4, 2.6, 2.4, 2.4, seed=22)
    p.rack(gx - 3.4, zf + 1.4, 1.6, 1.8, ry=0.0, y=0.0, role="metal", n=3)
    # powder magazine: a small vaulted stone store with an iron door (slate gable)
    mx0, mz0 = wx1 - 5.0, zf + 4.0
    mx1, mz1 = wx1 - 0.6, zf + 7.6
    t = p.style.wall_t
    p.ground_slab(mx0 - 0.1, mz0 - 0.1, mx1 + 0.1, mz1 + 0.1)
    hm = 3.0
    p.rect_walls(mx0 + t / 2, mz0 + t / 2, mx1 - t / 2, mz1 - t / 2, hm,
                 sides={"left": [Opening(0.0, kind="door", w=1.1, style="iron", inside=1.4, approach=2.2)]})
    p.crates(mx1 - t - 1.1,mz0 + t + 0.4, n=4, y=p.y0, s=0.5)
    p.room("powder_magazine", mx0 + t, mz0 + t, mx1 - t, mz1 - t, p.y0, p.y0 + hm - 0.05, fixtures=1)
    p.roof_gable(mx0, mz0, mx1, mz1, p.y0 + hm, axis="x")


def work_quarry(p: Piece, wx0: float, wz0: float, wx1: float, wz1: float, c: dict) -> None:
    """PL-03 (Dhelv): the salt/lime convict quarry and tuff-cistern cutters. Tuff benches stepping up toward the back,
    blocks half-cut out of the bench faces, a derrick lifting a block, stacked cut blocks, a rock-cut cistern being
    sunk (rim walls, its water), salt pans and a lime kiln."""
    d = 10.0
    for k in range(4):
        zf = wz0 + d - 2.4 * k
        yb, yt = 1.5 * k, 1.5 * (k + 1)
        p.box("rock_tuff", ((wx0 + wx1) / 2, (yb + yt) / 2, (wz0 + zf) / 2), (wx1 - wx0 - 0.9 * k, yt - yb, zf - wz0))
        # blocks being cut out of this bench's face (proud 6 cm, a sawn gap between them)
        for i in range(3):
            bx = wx0 + 2.0 + 0.45 * k + i * 1.3 + (k % 2) * 4.0
            p.box("rock_tuff", (bx, yt - 0.45, zf + 0.06), (1.2, 0.8, 0.12), collide=False)
    p.room("quarry_benches", wx0, wz0, wx1, wz0 + d, 0.0, 6.0, enclosed=False, fixtures=0)
    p.derrick(wx0 + 6.0, wz0 + d + 2.6, h=7.0, ry=0.6, y=0.0, boom=5.0)
    bx, bz = wx0 + 1.4, wz0 + d + 4.6
    with p.fitting("cut blocks"):
        for i, (ox, oz, lev) in enumerate(((0, 0, 0), (1.1, 0, 0), (2.2, 0, 0), (0.55, 0, 1), (0.3, 1.0, 0))):
            p.box("rock_tuff", (bx + ox, 0.3 + 0.6 * lev, bz + oz), (1.0, 0.6, 0.8), ry=0.04 * (i - 2), chamfer=True)
    # the cistern being cut: tuff rim, water standing in it
    cx, cz, cw, cd = wx1 - 4.0, wz0 + d + 3.4, 4.6, 3.6
    p.pit(cx, cz, cw, cd, h=0.9, y=0.0, liquid=False, role="rock_tuff")
    p.box("brine", (cx, 0.62, cz), (cw - 0.36, 0.02, cd - 0.36), collide=False)
    p.ladder(cx - cw / 2 + 0.5, cz, 0.0, 1.4, ry=PI / 2, w=0.45)
    # salt pans (shallow curbed pans with their crust) and the lime kiln
    for i in range(3):
        px = wx0 + 1.8 + i * 2.6
        pz = wz1 - 1.4
        p.pit(px, pz, 2.3, 1.9, h=0.25, y=0.0, liquid=False, role="plinth")
        p.box("salt", (px, 0.17, pz), (1.9, 0.02, 1.5), collide=False)
    heap(p, "salt", wx0 + 9.6, wz1 - 1.6, 1.0, 0.8, 0.7, seed=31)
    p.kiln(wx1 - 2.0, wz1 - 1.8, r=1.3, h=2.8, y=0.0, role="plinth")


def work_dredge(p: Piece, wx0: float, wz0: float, wx1: float, wz1: float, c: dict) -> None:
    """PL-04 (Shuang-Zha): Ling-Ma canal dredging and the kaolin pits. A stone-curbed silt basin (the canal's dredgings
    tipped and settled) with a convict treadwheel driving a bucket elevator up to the spoil tip, kaolin settling tanks
    with their white slip, drying racks of kaolin cakes, and the Censorate's iron-tally post."""
    bx0, bz0, bx1, bz1 = wx0 + 0.5, wz0 + 0.5, wx0 + 9.5, wz0 + 6.0
    p.pit((bx0 + bx1) / 2, (bz0 + bz1) / 2, bx1 - bx0, bz1 - bz0, h=0.8, y=0.0, liquid=False, role="plinth")
    p.box("silt", ((bx0 + bx1) / 2, 0.6, (bz0 + bz1) / 2), (bx1 - bx0 - 0.36, 0.02, bz1 - bz0 - 0.36), collide=False)
    # treadwheel on its A-frames beside the basin, the bucket chain from the basin to the tip head
    tx, tz = bx1 + 1.8, (bz0 + bz1) / 2
    p.waterwheel(tx, tz, r=2.3, w=1.3, axis="x", y=0.0, n_spokes=8, n_paddles=24)
    for s in (-1, 1):
        xx = tx + s * 1.1
        p.tube("timber", (xx, 0.0, tz - 1.6), (xx, 2.5, tz), 0.1, n=6)
        p.tube("timber", (xx, 0.0, tz + 1.6), (xx, 2.5, tz), 0.1, n=6)
    top = (bx1 + 1.0, 4.6, bz0 + 0.6)
    bot = (bx1 - 1.4, 0.7, bz0 + 2.2)
    p.tube("timber", bot, top, 0.08, n=6)
    for i in range(9):
        f = (i + 0.5) / 9
        q = (bot[0] + (top[0] - bot[0]) * f, bot[1] + (top[1] - bot[1]) * f + 0.2, bot[2] + (top[2] - bot[2]) * f)
        p.box("plank", q, (0.35, 0.25, 0.3), collide=False)
    p.box("timber", (top[0], top[1] / 2, top[2]), (0.24, top[1], 0.24))
    heap(p, "silt", wx1 - 3.0, wz0 + 3.0, 3.0, 2.6, 2.6, seed=41)
    p.box("plank", ((top[0] + wx1 - 4.6) / 2, 4.0, top[2] + 0.4), (wx1 - 4.6 - top[0], 0.08, 0.6), rot=rot_z(-0.35),
          collide=False)
    # kaolin settling tanks and drying racks
    for i in range(3):
        kx = wx0 + 1.8 + i * 3.1
        kz = wz0 + 9.0
        p.pit(kx, kz, 2.8, 2.2, h=0.7, y=0.0, liquid=False, role="plinth")
        p.box("kaolin", (kx, 0.52, kz), (2.44, 0.02, 1.84), collide=False)
    for i in range(3):
        rx, rz = wx0 + 2.0 + i * 3.4, wz1 - 1.0
        with p.fitting("kaolin rack"):
            for lev in (0.5, 1.15):
                p.box("plank", (rx, lev, rz), (2.6, 0.06, 0.8))
                for j in range(6):
                    p.box("kaolin", (rx - 1.05 + j * 0.42, lev + 0.09, rz), (0.3, 0.12, 0.5), chamfer=True, collide=False)
            for sx in (-1, 1):
                for sz in (-1, 1):
                    p.box("timber", (rx + sx * 1.25, 0.8, rz + sz * 0.35), (0.08, 1.6, 0.08), collide=False)
    # the Censorate's iron-tally post: a stele with a rail of hanging iron tallies
    sx, sz = wx1 - 1.6, wz1 - 1.2
    p.stele(sx, sz, h=2.0, y=0.0, role="plinth")
    p.tube("metal", (sx - 1.2, 1.7, sz + 0.5), (sx + 1.2, 1.7, sz + 0.5), 0.02, n=4)
    for i in range(8):
        xx = sx - 1.05 + i * 0.3
        p.box("metal", (xx, 1.45, sz + 0.5), (0.05, 0.45, 0.02), collide=False)
    for s in (-1, 1):
        p.box("timber", (sx + s * 1.25, 0.9, sz + 0.5), (0.1, 1.8, 0.1))


def work_slag(p: Piece, wx0: float, wz0: float, wx1: float, wz1: float, c: dict) -> None:
    """Pylon's Monolith slag-pits: slag heaps along the back, a concrete breaking floor with stone anvils and sledges,
    Monolith scrap plates and girders on timber cradles, concrete sorting bins, a derrick."""
    heap(p, "slag", wx0 + 3.6, wz0 + 3.0, 3.4, 2.6, 3.0, seed=51)
    heap(p, "slag", wx0 + 10.0, wz0 + 2.6, 3.0, 2.2, 2.4, seed=52)
    heap(p, "slag", wx1 - 3.0, wz0 + 3.2, 2.8, 2.6, 3.4, seed=53)
    fx0, fz0, fx1, fz1 = wx0 + 1.0, wz0 + 8.0, wx0 + 10.0, wz0 + 14.0
    p.box("plinth", ((fx0 + fx1) / 2, 0.06, (fz0 + fz1) / 2), (fx1 - fx0, 0.12, fz1 - fz0))
    for i in range(6):
        ax = fx0 + 1.5 + (i % 3) * 3.0
        az = fz0 + 1.6 + (i // 3) * 2.8
        with p.fitting("breaking block"):
            p.box("plinth", (ax, 0.12 + 0.3, az), (0.8, 0.6, 0.8), ry=0.2 * i, chamfer=True)
            heap(p, "slag", ax + 0.6, az + 0.3, 0.4, 0.35, 0.25, seed=60 + i, y=0.12, n=8, collide=False)
            p.tube("timber", (ax - 0.3, 0.12, az + 0.6), (ax - 0.5, 0.95, az + 0.65), 0.03, n=4)
            p.box("metal", (ax - 0.52, 1.0, az + 0.65), (0.12, 0.12, 0.24), collide=False)
    p.room("breaking_floor", fx0, fz0, fx1, fz1, 0.12, 3.0, enclosed=False, fixtures=0)
    # Monolith scrap: big plates leaning on cradles, girders lying
    for i, (sx_, sz_, ang) in enumerate(((wx1 - 5.0, wz0 + 9.0, 0.5), (wx1 - 2.6, wz0 + 9.6, -0.4))):
        p.box("timber", (sx_, 0.25, sz_), (3.0, 0.5, 0.4))
        p.box("scrap", (sx_, 1.1 * math.cos(ang) + 0.07, sz_ + 0.55 * math.copysign(1, ang)), (2.8, 2.2, 0.12),
              rot=rot_x(ang))
    for i in range(3):
        p.box("scrap", (wx1 - 4.0, 0.22 + 0.44 * i * 0.0 + (0.44 if i == 2 else 0.0), wz0 + 12.0 + 0.6 * (i % 2)),
              (5.0, 0.44, 0.32), ry=0.08 * i)
    # sorting bins
    for i in range(3):
        bx_, bz_ = wx0 + 12.0 + i * 2.4, wz1 - 1.6
        p.pit(bx_, bz_, 2.2, 1.8, h=0.9, y=0.0, liquid=False, role="plinth")
        heap(p, "scrap" if i == 1 else "slag", bx_, bz_, 0.7, 0.55, 0.6, seed=70 + i, y=0.1, n=8, collide=False)
    p.derrick(wx1 - 6.5, wz0 + 15.5, h=7.0, ry=-2.4, y=0.0, boom=4.5)     # 5 m guys clear the walls


def work_clay(p: Piece, wx0: float, wz0: float, wx1: float, wz1: float, c: dict) -> None:
    """PL-06 (Kleibruk): the clay pits and the biogel-mash vat court, at Dalab's giant scale: two great clay pits and a
    lime pit (raised curbs, the slurry in them), clay-block stacks, and an open hip-roofed vat court on log posts over
    four great mash vats with their stirring paddles."""
    for i, (px, pz, pw, pd, mat) in enumerate(((wx0 + 4.0, wz0 + 3.5, 6.8, 5.2, "clay"), (wx0 + 12.0, wz0 + 3.5, 6.8, 5.2, "clay"),
                                               (wx1 - 3.6, wz0 + 3.2, 4.6, 4.2, "lime"))):
        p.pit(px, pz, pw, pd, h=0.8, y=0.0, liquid=False, role="plinth")
        p.box(mat, (px, 0.6, pz), (pw - 0.36, 0.02, pd - 0.36), collide=False)
    for i in range(4):
        with p.fitting("clay blocks"):
            bx, bz = wx0 + 2.0 + i * 1.6, wz0 + 8.4
            for lev in range(3):
                p.box("earth", (bx, 0.25 + lev * 0.5, bz), (1.3, 0.48, 0.9), ry=0.04 * ((i + lev) % 3 - 1), chamfer=True)
    # the mash-vat court
    vx0, vz0, vx1, vz1 = wx0 + 1.0, wz1 - 10.5, wx1 - 1.0, wz1 - 0.4
    ph = 5.6
    for i in range(4):
        for zz in (vz0 + 0.3, vz1 - 0.3):
            xx = vx0 + 0.3 + (vx1 - vx0 - 0.6) * i / 3
            p.cyl("timber", xx, 0.0, zz, 0.28, ph, n=10)
    for zz in (vz0 + 0.3, vz1 - 0.3):
        p.box("timber", ((vx0 + vx1) / 2, ph + 0.15, zz), (vx1 - vx0, 0.3, 0.4), collide=False)
    for xx in (vx0 + 0.3, vx1 - 0.3):
        p.box("timber", (xx, ph + 0.15, (vz0 + vz1) / 2), (0.4, 0.3, vz1 - vz0 - 0.8), collide=False)
    p.roof_hip(vx0, vz0, vx1, vz1, ph + 0.3, overhang=0.8, wall_t=0.0)
    for i in range(4):
        vxx = vx0 + 2.6 + i * (vx1 - vx0 - 5.2) / 3
        vzz = (vz0 + vz1) / 2 - 0.6
        p.box("plinth", (vxx, 0.15, vzz), (3.3, 0.3, 3.3))
        p.vat(vxx, vzz, r=1.4, h=1.9, y=0.3, liquid=False, role="timber")
        p.cyl("mash", vxx, 0.3 + 1.9 * 0.78, vzz, 1.3, 0.02, n=16, collide=False)
        p.tube("timber", (vxx + 0.5, 1.6, vzz + 0.2), (vxx + 1.5, 3.4, vzz + 0.6), 0.05, n=6)
    p.room("mash_vat_court", vx0, vz0, vx1, vz1, 0.0, ph, enclosed=False, fixtures=2)


def work_adit(p: Piece, wx0: float, wz0: float, wx1: float, wz1: float, c: dict) -> None:
    """PL-07 (Strongwall): two gold/copper adits in the rhyolite scarp (a whitewashed headwall with two pointed
    portals), rails from both to the ore heap, tubs, and the rampart corvee (drawn by xa_rampart on the compound's right
    side)."""
    zf = wz0 + 7.5
    g1 = wx0 + 4.5
    g2 = wx1 - 6.5
    rock_portal(p, "rock_scarp", wx0, wx1 - 2.0, wz0, zf, 8.5, [(g1, 2.8, 2.4, 5.5), (g2, 2.8, 2.4, 4.5)],
                head_role="trim", head_t=0.9, room_prefix="adit")
    for g in (g1, g2):
        rails(p, g, zf - 3.6, wz1 - 1.0)
    mine_cart(p, g1, zf + 4.0)
    mine_cart(p, g2, zf + 5.2)
    heap(p, "ore", (g1 + g2) / 2, wz1 - 2.0, 2.2, 1.8, 1.4, seed=81)
    heap(p, "spoil", wx0 + 1.6, wz1 - 1.6, 1.4, 1.4, 1.2, seed=82)


def xa_rampart(p: Piece, c: dict) -> None:
    """The Lizard-March rampart under corvee repair: the compound's right side is a thick crenellated rampart (1.4 m,
    5.4 m to the wall-walk) with a breached stretch being rebuilt (lower course, block stack, timber scaffold, ladder)."""
    X1, Z0, Z1, tc = c["X1"], c["Z0"], c["Z1"], c["tc"]
    tr, hr = 1.4, 5.4
    xc = X1 + 0.2 - tr / 2
    za, zb = Z0 - 0.2, Z1 + 0.2
    bz0, bz1 = -3.0, 3.0                                   # the breach
    yb = 2.2
    for (a, b, hh) in ((za, bz0, hr), (bz0, bz1, yb), (bz1, zb, hr)):
        p.box("wall", (xc, hh / 2, (a + b) / 2), (tr, hh, b - a))
    for (a, b) in ((za, bz0), (bz1, zb)):
        n = int((b - a) / 0.95)
        for i in range(n):
            zz = a + (i + 0.5) * (b - a) / n
            for s in (-1, 1):
                p.box("wall", (xc + s * (tr / 2 - 0.15), hr + 0.35, zz), (0.3, 0.7, 0.5), collide=False)
        p.box("band", (xc + tr / 2 + 0.01, hr - 0.55, (a + b) / 2), (0.02, 0.3, b - a), collide=False)
        p.box("trim", (xc, hr + 0.04, (a + b) / 2), (tr + 0.1, 0.08, b - a), collide=False)
    p.wall_probes.append({"from": [round(xc + 2.6, 4), 0.0, round((za + bz0) / 2, 4)],
                          "to": [round(xc - 1.4, 4), 0.0, round((za + bz0) / 2, 4)]})
    # repair: a stack of dressed blocks on the course, scaffold poles and planks inside, a ladder
    for i in range(4):
        p.box("trim", (xc, yb + 0.25, bz0 + 0.8 + i * 1.45), (1.2, 0.5, 1.3), ry=0.03 * (i - 2), chamfer=True, collide=False)
    sx = xc - tr / 2 - 1.2
    for zz in (bz0 + 0.3, 0.0, bz1 - 0.3):
        for xx in (sx - 0.6, sx + 0.6):
            p.tube("timber", (xx, 0.0, zz), (xx, 5.0, zz), 0.06, n=6)
    for yy in (2.2, 4.0):
        p.box("plank", (sx, yy, 0.0), (1.6, 0.06, bz1 - bz0), collide=False)
        p.tube("timber", (sx - 0.6, yy + 0.9, bz0 + 0.3), (sx - 0.6, yy + 0.9, bz1 - 0.3), 0.04, n=4)
    p.ladder(sx - 0.9, bz0 + 1.2, 0.0, 2.9, ry=PI / 2, w=0.45)
    for i in range(3):
        with p.fitting("rampart blocks"):
            p.box("trim", (sx - 2.6, 0.25 + 0.5 * (i == 2), bz0 + 0.8 + (i % 2) * 1.4), (1.2, 0.5, 1.2), ry=0.06 * i, chamfer=True)


def work_salt_road(p: Piece, wx0: float, wz0: float, wx1: float, wz1: float, c: dict) -> None:
    """PL-09 (Saltwhite Gate): the frontier salt-pan and mountain-road corvee. A grid of curbed salt pans with brine
    and crust, raked salt heaps, and a stretch of road being made: the gravel bed, kerbs, the setts laid from the far
    end, sett stacks, a gravel heap and the convicts' stone roller."""
    for i in range(3):
        for j in range(2):
            px, pz = wx0 + 1.8 + i * 3.0, wz0 + 1.6 + j * 2.6
            p.pit(px, pz, 2.7, 2.3, h=0.3, y=0.0, liquid=False, role="plinth")
            p.box("brine" if (i + j) % 2 else "salt", (px, 0.2, pz), (2.3, 0.02, 1.9), collide=False)
    heap(p, "salt", wx0 + 2.0, wz0 + 7.2, 1.3, 1.1, 1.0, seed=91)
    heap(p, "salt", wx0 + 5.0, wz0 + 7.4, 1.1, 1.0, 0.85, seed=92)
    # the road: bed, kerbs, setts on its far half
    rx0, rx1 = wx1 - 5.2, wx1 - 1.4
    rz0, rz1 = wz0 + 0.6, wz1 - 0.4
    p.box("gravel", ((rx0 + rx1) / 2, 0.04, (rz0 + rz1) / 2), (rx1 - rx0, 0.08, rz1 - rz0))
    for xx in (rx0 - 0.12, rx1 + 0.12):
        p.box("plinth", (xx, 0.11, (rz0 + rz1) / 2), (0.24, 0.22, rz1 - rz0))
    zm = (rz0 + rz1) / 2
    p.box("paving", ((rx0 + rx1) / 2, 0.09, (rz0 + zm) / 2), (rx1 - rx0, 0.02, zm - rz0), collide=False)
    for i in range(3):
        with p.fitting("sett stack"):
            p.crates(rx0 - 1.6, zm + 1.0 + i * 2.2, n=4, y=0.0, s=0.45)
    heap(p, "gravel", rx0 - 2.2, rz1 - 1.6, 1.4, 1.2, 0.9, seed=93)
    with p.fitting("stone roller"):
        rx_, rz_ = (rx0 + rx1) / 2, zm + 1.2
        p.mb.add_cylinder("plinth", 0.45, 0.45, 1.4, n_seg=14, center=(rx_, 0.47, rz_), rot=rot_z(PI / 2))
        for s in (-1, 1):
            p.box("timber", (rx_ + s * 0.8, 0.5, rz_), (0.1, 0.12, 1.0), collide=False)
        p.tube("timber", (rx_, 0.55, rz_ + 0.5), (rx_, 0.9, rz_ + 2.6), 0.05, n=6)
        p._collide_box((rx_, 0.47, rz_), (1.7, 0.94, 1.0), None)
    sx, sz = wx0 + 9.0, wz1 - 1.2
    p.stele(sx, sz, h=2.0, y=0.0, role="plinth")


# ----------------------------------------------------------------------------------------------------------------------
# the camps
# ----------------------------------------------------------------------------------------------------------------------
PSRC = ("core/region/CONTRABAND-LAW-PENAL-SCOPE.md s4 Ruling #110 (s4.2 {row}); settlements/ALL-BUILDS-REBUILD-PLAN.md "
        "Queue 3 row 6 Physical Penal Labor Sites ({pl}); core/region/CONTINENTAL-SCOPE.md Ruling #110")
RUL = "Ruling #110 (CONTRABAND-LAW-PENAL-SCOPE s4.2; ALL-BUILDS Queue 3 row 6 {pl})"


def penal_io(pl: str, inputs, outputs, station: str, **extra) -> dict:
    d = {"ruling": RUL.format(pl=pl), "inputs": ["convict_labour", "rations"] + list(inputs), "outputs": list(outputs),
         "station": station, "exits": ["quota_worked_off", "amber_seal_ransom", "pardon_charter", "prison_break"]}
    d.update(extra)
    return d


def build_camps() -> list:
    out = []
    out.append(camp(
        "tal_penal_skarn_camp", "talia", name="Talian penal skarn and silver shafts (PL-01)",
        src=PSRC.format(row="Talia skarn/silver shafts", pl="PL-01"),
        io=penal_io("PL-01", ["timber_props", "lamp_oil", "rope"], ["skarn_ore", "silver_ore", "tailings"], "shaft_collar"),
        W=38.0, D=30.0, work=work_skarn, merl=False, extra=("ore", "spoil", "rail"),tower_roof="flat"))
    out.append(camp(
        "hl_rep_bore_stockade", "highlands-republican", name="Republic bore stockade, Cascade-Drum bore face (PL-02/PL-05)",
        src=PSRC.format(row="row 6 Iron Republic 89 km Cascade<->Drum bore re-excavation", pl="PL-02 / PL-05") +
        "; CONTINENTAL-SCOPE Ruling #57 (the bore), Ruling #78 (fixed term-sentences, credited hazard pay, guild supervision)",
        io=penal_io("PL-02/PL-05", ["blasting_powder", "drill_steel", "timber_props", "lamp_oil"],
                    ["cleared_bore_metres", "karst_spoil", "limestone_rubble"], "bore_face",
                    regime="fixed judicial term-sentences, credited hazard pay, guild supervision (Ruling #78)"),
        W=38.0, D=31.0, work=work_bore, chains=False, lockers=True, crow=True, pay=True, extra=("rock_karst", "spoil", "rail"),
        types=["penal_labor_site", "bore_face", "chain_gang_barracks", "guard_post"]))
    out.append(camp(
        "dhelv_penal_salt_quarry", "zeijani", name="Dhelv penal salt and lime quarry, tuff-cistern cutters (PL-03)",
        src=PSRC.format(row="row 10 Zeijani tuff-cistern cutters", pl="PL-03 Dhelv salt/lime convict quarry") +
        "; ALL-BUILDS Dhelv: Penal Volcanic Tuff-Cistern Cutters & Rock-Cut Brig",
        io=penal_io("PL-03", ["iron_wedges", "water", "fuel"], ["tuff_blocks", "salt", "quicklime", "cistern_capacity"],
                    "quarry_bench"),
        W=38.0, D=31.0, work=work_quarry, merl=True, extra=("rock_tuff", "salt", "brine"), tower_roof="flat"))
    out.append(camp(
        "et_penal_dredge_camp", "eternian", name="Ling-Ma penal canal-dredging and kaolin-pit corvee camp (PL-04)",
        src=PSRC.format(row="row 1 Eternal State Ling-Ma canal dredging", pl="PL-04") +
        "; ALL-BUILDS Shuang-Zha: Censorate Docket Court, Brig & PL-04 Ling-Ma Penal Canal-Dredging & Kaolin-Pit Corvee Camp",
        io=penal_io("PL-04", ["iron_tallies"], ["dredged_canal_depth", "canal_silt", "kaolin"], "treadwheel_dredge",
                    tally="Censorate iron tallies, exact ton-quota work-off"),
        W=38.0, D=30.0, work=work_dredge, extra=("silt", "kaolin")))
    out.append(camp(
        "pyl_slag_pit_camp", "pylon", name="Pylon Monolith slag-pit penal camp",
        src=PSRC.format(row="row 3 Empire of Iziz: Pylon (869, 1002) Monolith Slag-Pits", pl="Pylon slag-pit") +
        "; ALL-BUILDS Pylon: Monolith Slag-Pit Penal Labor Camp (convict slag-breakers)",
        io=penal_io("slag-pit", ["sledges", "monolith_slag"], ["monolith_scrap", "broken_slag", "sapper_volunteers"],
                    "breaking_floor", commutation="volunteer for penal Hook pacification / sapper cohorts"),
        W=38.0, D=30.0, work=work_slag, extra=("slag", "scrap"), tower_roof="flat"))
    out.append(camp(
        "dalab_penal_clay_vats", "dalab", name="Kleibruk penal clay pits and biogel-mash vats (PL-06)",
        src=PSRC.format(row="row 7 Realm of Dalab Kleibruk/Waitbruk clay & lime pits, dalab-biogel-vat mash-courts",
                        pl="PL-06"),
        io=penal_io("PL-06", ["raw_starch", "water", "limestone"], ["clay", "limestone", "inferior-biogel"], "mash_vat",
                    ward="Tier 4 sacrilege: 14-day Reformation Prep Ward (Genepriest Tribunal)"),
        W=50.0, D=40.0, sc=1.4, wall_h=4.6, bar=(17.0, 10.6), guard=(7.0, 6.0), gate_w=4.0, beds="bed", work=work_clay,
        extra=("clay", "lime", "mash")))
    out.append(camp(
        "xa_penal_adit_camp", "xanadu", name="Strongwall penal adits and rampart corvee stockade (PL-07)",
        src=PSRC.format(row="row 8 Xanadu Sultanate Strongwall gold/copper adits & Lizard-March rampart corvee",
                        pl="PL-07"),
        io=penal_io("PL-07", ["timber_props", "lamp_oil", "dressed_stone"], ["gold_ore", "copper_ore", "rampart_repair"],
                    "adit_face", pardon="convicts who repel a Lizardman raid earn the Sultan's pardon"),
        W=38.0, D=30.0, work=lambda p, a, b, c_, d, ctx: (work_adit(p, a, b, c_ - 1.4, d, ctx), xa_rampart(p, ctx)),
        skip=("right",), merl=False, dome=True, extra=("rock_scarp", "ore", "spoil", "rail"), tower_roof="flat"))
    out.append(camp(
        "et_penal_salt_corvee_camp", "eternian", name="Saltwhite Gate frontier salt-pan and road corvee camp (PL-09)",
        src=PSRC.format(row="Eternal State", pl="appendix hub Saltwhite Gate PL-09 Frontier Salt-Pan & Mountain-Road Penal Corvee Camp"),
        io=penal_io("PL-09", ["brine", "paving_setts", "gravel"], ["salt", "mountain_road_metres"], "salt_pan"),
        W=36.0, D=28.0, bar=(12.0, 6.8), work=work_salt_road, extra=("salt", "brine", "gravel")))
    return out


# ----------------------------------------------------------------------------------------------------------------------
# the Verge cableway
# ----------------------------------------------------------------------------------------------------------------------
CSRC = ("core/region/CONTINENTAL-SCOPE.md Ruling #45 (Verge 856 m Geomancer naphtha-winched oil-barrel drum cableway); "
        "KIT-RIDE-ALONG-BUILDINGS.md s3.3 locus {key}; settlements/ALL-BUILDS-REBUILD-PLAN.md Verge GH-03")
CRUL = "Ruling #45 (CONTINENTAL-SCOPE; Verge 856 m scarp, Geomancer GH-03)"
GAUGE = 3.6                      # the two track ropes (up / down line), x = +-1.8
TRACK_Y = 4.8                    # track-rope centre over the floor at the stations (the parked car's wheels)
HAUL_DY = 0.45                   # the haul rope runs this far below its track rope
PYLON_TRACK_Y = 16.0


def locus_style(**over):
    return style("yuni", **over)


def locus_piece(key: str, venue: str, name: str, st=None, types=None) -> Piece:
    p = Piece(key, st or locus_style(), venue, CSRC.format(key=key), name=name, family="cableway",
              types=types or ["cableway", venue], wealth=0.55, culture="locus")
    # Locus dress over the Yuni frame: the Abyss's blush limewash on banco, tin-and-rust ironwork
    p.add_mat("wall", None, lib="earth.banco", tint=(0.90, 0.70, 0.60), keep=0.6, tile_m=2.4, out_res=1024)
    xm(p, "rust", "steel")
    return p


def attach(p: Piece, ropes) -> None:
    p.meta["cableAttach"] = [{"id": i, "kind": k, "side": s, "pos": [round(v, 4) for v in pos],
                              "dir": [round(v, 4) for v in d]} for (i, k, s, pos, d) in ropes]
    p.meta["cableway"] = {"system": "verge_oil_barrel_cableway", "ruling": CRUL, "scarpDrop_m": 856.0, "gauge_m": GAUGE,
                          "trackY_station": TRACK_Y, "haulDrop_m": HAUL_DY, "trackY_pylon": PYLON_TRACK_Y,
                          "type": "jig-back bicable: two track ropes, a haul rope wound on the head-station drum",
                          "pieces": ["ind_cableway_head", "ind_cableway_tail", "ind_cableway_pylon", "ind_cableway_barrel_car"]}


def station_bay(p: Piece, z_back: float, z_mouth: float, roof_y: float = 6.6) -> None:
    """The open cable bay behind a station house: paved floor, steel portal frames carrying a rusted lean-to roof, and
    the mouth beam with the two track-rope saddles."""
    bx0, bx1 = -4.6, 4.6
    p.ground_slab(bx0, z_mouth, bx1, z_back - 0.02, h=p.style.plinth_h, role="plinth", top_role="paving")
    zs = [z_back - 0.5, (z_back + z_mouth) / 2, z_mouth + 0.4]
    for zz in zs:
        for xx in (bx0 + 0.2, bx1 - 0.2):
            p.box("steel", (xx, roof_y / 2, zz), (0.26, roof_y, 0.26))
        p.box("steel", (0.0, roof_y - 0.2, zz), (bx1 - bx0, 0.36, 0.22))
    for xx in (bx0 + 0.2, bx1 - 0.2):
        p.box("steel", (xx, roof_y - 0.2, (z_back + z_mouth) / 2), (0.22, 0.36, z_back - z_mouth))
        p.tube("steel", (xx, 0.4, zs[0]), (xx, roof_y - 0.5, zs[1]), 0.05, n=6)
        p.tube("steel", (xx, 0.4, zs[2]), (xx, roof_y - 0.5, zs[1]), 0.05, n=6)
    L = z_back - z_mouth + 0.6
    p.box("rust", (0.0, roof_y + 0.04, (z_back + z_mouth) / 2 - 0.3), (bx1 - bx0 + 0.6, 0.08, L))
    # mouth saddles for the track ropes, hung from the mouth frame's beam
    for s in (-1, 1):
        xx = s * GAUGE / 2
        p.box("steel", (xx, (TRACK_Y + roof_y - 0.38) / 2, z_mouth + 0.4), (0.12, roof_y - 0.38 - TRACK_Y, 0.12), collide=False)
        p.box("steel", (xx, TRACK_Y - 0.12, z_mouth + 0.4), (0.22, 0.14, 1.2), collide=False)
        p.mb.add_torus("steel", 0.28, 0.04, n_maj=14, n_min=5, axis="x", offset=(xx, TRACK_Y - HAUL_DY - 0.3, z_mouth + 0.4))
    p.room("cable_bay", bx0 + 0.4, z_mouth + 0.6, bx1 - 0.4, z_back - 0.2, p.style.plinth_h, roof_y - 0.4, enclosed=False,
           fixtures=2)


def cableway_head() -> Piece:
    p = locus_piece("ind_cableway_head", "cableway_station", "Verge cableway head station (naphtha winch)",
                    types=["cableway", "cableway_station", "transshipment_yard"])
    p.io = {"ruling": CRUL, "inputs": ["sealed_oil_barrels", "naphtha", "machine-wax"],
            "outputs": ["kerosene", "naphtha", "machine-wax"], "station": "winding_drum",
            "note": "barrels winched up the 856 m scarp from Lower Verge; the engine burns naphtha, the drum and ropes take machine-wax"}
    st = p.style
    t = st.wall_t
    X0, X1, Z0, Z1 = -7.5, 7.5, 0.0, 9.0
    H = 5.4
    p.ground_slab(X0 - 0.1, Z0, X1 + 0.1, Z1 + 0.1)
    y0 = p.y0
    xp = 3.4                                         # partition between the winch hall and the barrel store
    p.rect_walls(X0 + t / 2, Z0 + t / 2, X1 - t / 2, Z1 - t / 2, H, sides={
        "front": [Opening(-2.5, kind="door", w=2.2, pair=True, style="banded", inside=1.8),
                  Opening(5.3, kind="door", w=1.4, inside=1.6), Opening(-5.6, kind="window", grille=True),
                  Opening(1.2, kind="window", grille=True)],
        "back": [Opening(0.0, kind="door", w=1.4, style="iron", inside=1.6, approach=2.2),
                 Opening(-1.8, kind="window", w=0.9, h=0.6, sill=3.95, arch="flat"),
                 Opening(1.8, kind="window", w=0.9, h=0.6, sill=3.95, arch="flat"),
                 Opening(-5.6, kind="window", grille=True), Opening(5.4, kind="window", grille=True)],
        "left": [Opening(0.0, kind="window", grille=True)], "right": [Opening(0.0, kind="window", grille=True)]})
    tp = 0.3
    p.wall((xp, Z0 + t), (xp, Z1 - t), H, t=tp, role="wall_in", probe=False, batter=0.0,
           openings=[Opening(2.5 - (Z0 + Z1) / 2, kind="door", w=1.1, inside=1.3, approach=1.3)])
    # winding drum (axis x) between two masonry bearers, the haul ropes leaving its top for the back-wall slots
    dz, dy, dr = 4.6, y0 + 1.6, 1.0
    with p.fitting("winding drum"):
        for s in (-1, 1):
            p.box("plinth", (s * 2.25, y0 + 0.8, dz), (0.45, 1.6, 1.6))
        p.mb.add_cylinder("steel", dr, dr, 4.0, n_seg=20, center=(0.0, dy, dz), rot=rot_z(PI / 2))
        for xx in (-2.0, -0.5, 0.5, 2.0):
            p.mb.add_cylinder("rust", dr + 0.12, dr + 0.12, 0.08, n_seg=20, center=(xx, dy, dz), rot=rot_z(PI / 2))
        for xx in (-1.6, -1.2, -0.9, 0.9, 1.3):
            p.mb.add_torus("metal", dr + 0.03, 0.03, n_maj=20, n_min=4, axis="x", offset=(xx, dy, dz))
        p.mb.add_cylinder("steel", 0.1, 0.1, 5.6, n_seg=8, center=(-0.6, dy, dz), rot=rot_z(PI / 2))
        p._collide_box((0.0, dy, dz), (4.4, 2 * dr + 0.3, 2 * dr + 0.3), None)
    for s in (-1, 1):
        p.tube("metal", (s * 1.8, dy + dr + 0.02, dz), (s * 1.8, TRACK_Y - HAUL_DY, Z0 + 0.1), 0.025, n=6)
    # naphtha engine: bed, cylinder, crosshead, flywheel on the drum shaft, exhaust stack through the roof, day tank
    with p.fitting("naphtha engine"):
        p.box("plinth", (-5.2, y0 + 0.3, dz), (2.6, 0.6, 1.6))
        p.mb.add_cylinder("steel", 0.36, 0.36, 1.5, n_seg=14, center=(-5.6, y0 + 1.0, dz), rot=rot_z(PI / 2))
        p.box("rust", (-4.4, y0 + 0.95, dz), (0.5, 0.7, 0.9))
        p.tube("steel", (-4.6, y0 + 1.0, dz), (-3.3, dy, dz), 0.06, n=6)
        p.mb.add_torus("rust", 1.0, 0.09, n_maj=24, n_min=6, axis="x", offset=(-3.2, dy, dz))
        for k in range(6):
            a = TAU * k / 6
            p.tube("rust", (-3.2, dy, dz), (-3.2, dy + 0.95 * math.cos(a), dz + 0.95 * math.sin(a)), 0.04, n=4)
        p._collide_box((-4.8, y0 + 0.8, dz), (3.6, 1.6, 2.2), None)
    p.tube("rust", (-5.9, y0 + 1.2, dz - 0.3), (-5.9, y0 + H + 2.6, dz - 0.3), 0.14, n=10)
    p.cyl("rust", -5.9, y0 + H + 2.6, dz - 0.3, 0.22, 0.25, n=10, collide=False)
    with p.fitting("naphtha day tank"):
        p.cyl("rust", -6.2, y0 + 0.9, 7.4, 0.5, 1.3, n=14)
        for sx in (-1, 1):
            for sz in (-1, 1):
                p.box("steel", (-6.2 + sx * 0.35, y0 + 0.45, 7.4 + sz * 0.35), (0.07, 0.9, 0.07), collide=False)
        p.tube("steel", (-6.2, y0 + 0.95, 6.9), (-5.6, y0 + 0.9, dz + 0.4), 0.02, n=4)
    p.room("winch_hall", X0 + t, Z0 + t, xp - tp / 2, Z1 - t, y0, y0 + H - 0.05, fixtures=2)
    # barrel store: standing drums along the right wall and the back, the gauger's desk
    pts = [(6.5, z) for z in (0.95, 1.6, 3.6, 4.25, 4.9, 5.55)] + [(5.85, z) for z in (3.6, 4.25, 4.9)]
    pts += [(x, 0.95) for x in (4.0, 4.65, 5.3, 5.95)]
    drum_group(p, pts, y0)
    p.desk(6.4, 7.7, 1.2, 0.6, ry=-PI / 2, y=y0)
    p.room("barrel_store", xp + tp / 2, Z0 + t, X1 - t, Z1 - t, y0, y0 + H - 0.05, fixtures=1)
    p.roof_flat(X0, Z0, X1, Z1, y0 + H)
    p.band(X0, Z0, X1, Z1, y0 + H - 0.75, 0.3)
    # cable bay: the track-rope anchors (banco piers with anchor drums), the haul-rope deflection sheaves
    zm = -9.0
    station_bay(p, Z0, zm)
    for s in (-1, 1):
        xx = s * GAUGE / 2
        p.box("wall", (xx, (TRACK_Y - 0.35) / 2, -1.0), (0.9, TRACK_Y - 0.35, 0.9))
        p.mb.add_cylinder("steel", 0.3, 0.3, 0.7, n_seg=14, center=(xx, TRACK_Y - 0.05, -1.0), rot=rot_z(PI / 2))
        p.tube("metal", (xx, TRACK_Y, -1.0), (xx, TRACK_Y, zm), 0.03, n=6)
        p.mb.add_torus("steel", 0.3, 0.04, n_maj=14, n_min=5, axis="x", offset=(xx, TRACK_Y - HAUL_DY - 0.3, -0.5))
        p.tube("metal", (xx, TRACK_Y - HAUL_DY, Z0 + 0.1), (xx, TRACK_Y - HAUL_DY, zm), 0.022, n=6)
    drum_group(p, [(-3.6, -3.0), (-3.6, -3.65), (3.6, -6.4)], p.style.plinth_h)
    attach(p, [("track_l", "track", "l", (-GAUGE / 2, TRACK_Y, zm), (0, 0, -1)),
               ("track_r", "track", "r", (GAUGE / 2, TRACK_Y, zm), (0, 0, -1)),
               ("haul_l", "haul", "l", (-GAUGE / 2, TRACK_Y - HAUL_DY, zm), (0, 0, -1)),
               ("haul_r", "haul", "r", (GAUGE / 2, TRACK_Y - HAUL_DY, zm), (0, 0, -1))])
    p.meta["cableway"]["end"] = "head (drive, track ropes anchored)"
    return p


def cableway_tail() -> Piece:
    p = locus_piece("ind_cableway_tail", "cableway_station", "Verge cableway foot station (return and tension)",
                    types=["cableway", "cableway_station", "transshipment_yard"])
    p.io = {"ruling": CRUL, "inputs": ["kerosene", "naphtha", "machine-wax"], "outputs": ["sealed_oil_barrels"],
            "station": "loading_bay",
            "note": "Locus caravans' barrels gauged, sealed and loaded into the cars at the foot of the scarp (Lower Verge)"}
    st = p.style
    t = st.wall_t
    X0, X1, Z0, Z1 = -6.5, 6.5, 0.0, 8.0
    H = 4.4
    p.ground_slab(X0 - 0.1, Z0, X1 + 0.1, Z1 + 0.1)
    y0 = p.y0
    xp = -1.8
    p.rect_walls(X0 + t / 2, Z0 + t / 2, X1 - t / 2, Z1 - t / 2, H, sides={
        "front": [Opening(2.3, kind="door", w=2.4, pair=True, style="banded", inside=1.8),
                  Opening(-4.2, kind="door", w=1.2, inside=1.6), Opening(-1.0, kind="window", grille=True)],
        "back": [Opening(-3.6, kind="door", w=1.4, style="banded", inside=1.6, approach=2.2),
                 Opening(4.2, kind="window", grille=True)],
        "left": [Opening(0.0, kind="window", grille=True)], "right": [Opening(0.0, kind="window", grille=True)]})
    tp = 0.3
    p.wall((xp, Z0 + t), (xp, Z1 - t), H, t=tp, role="wall_in", probe=False, batter=0.0,
           openings=[Opening(5.0 - (Z0 + Z1) / 2, kind="door", w=1.0, inside=1.2, approach=1.2)])
    # loading shed: drums waiting, a gauging bench with a seal press, a hand crane
    pts = [(x, z) for x in (4.6, 5.25) for z in (0.95, 1.6, 2.25, 2.9)] + [(x, 7.05) for x in (4.9, 5.55)]
    drum_group(p, pts, y0)
    p.counter(-0.3, 1.0, 2.2, 0.7, 0.95, y=y0)
    with p.fitting("gauge rods"):
        for i in range(4):
            p.tube("steel", (-1.1 + i * 0.4, y0 + 0.97, 1.0), (-1.1 + i * 0.4, y0 + 0.97, 1.3), 0.01, n=4)
    p.room("loading_shed", xp + tp / 2, Z0 + t, X1 - t, Z1 - t, y0, y0 + H - 0.05, fixtures=2)
    # gauger's office: desk, sealed-barrel register (pigeonholes), strongbox of seals
    p.desk(-4.2, 1.2, 1.3, 0.65, ry=PI, y=y0)
    p.pigeonholes(X0 + t + 0.25, 3.0, 1.4, 1.2, ry=PI / 2, y=y0)
    p.strongbox(-2.6, 0.9, y=y0, s=0.5)
    p.room("gaugers_office", X0 + t, Z0 + t, xp - tp / 2, Z1 - t, y0, y0 + H - 0.05, fixtures=1)
    p.roof_flat(X0, Z0, X1, Z1, y0 + H)
    p.band(X0, Z0, X1, Z1, y0 + H - 0.75, 0.3)
    zm = -9.0
    station_bay(p, Z0, zm, roof_y=6.4)
    # the haul rope's return sheave (horizontal bull wheel) on a banco pedestal at the back of the bay
    bz = -1.9
    p.box("wall", (0.0, (TRACK_Y - HAUL_DY - 0.25) / 2, bz), (1.0, TRACK_Y - HAUL_DY - 0.25, 1.0))
    p.mb.add_torus("steel", GAUGE / 2, 0.07, n_maj=32, n_min=6, axis="y", offset=(0.0, TRACK_Y - HAUL_DY, bz))
    for k in range(6):
        a = TAU * k / 6
        p.tube("steel", (0.0, TRACK_Y - HAUL_DY, bz), (GAUGE / 2 * math.sin(a), TRACK_Y - HAUL_DY, bz + GAUGE / 2 * math.cos(a)),
               0.04, n=4)
    p.tube("metal", (0.0, TRACK_Y - HAUL_DY - 0.25, bz), (0.0, TRACK_Y - HAUL_DY + 0.2, bz), 0.12, n=8)
    # track-rope tension: rope from the mouth saddle back over a tension sheave, down to a hanging counterweight in a
    # banco weight pit
    for s in (-1, 1):
        xx = s * GAUGE / 2
        tz = -1.2
        for dx in (-0.45, 0.45):
            p.box("steel", (xx + dx, (TRACK_Y + 0.3) / 2, tz), (0.16, TRACK_Y + 0.3, 0.16))
        p.box("steel", (xx, TRACK_Y + 0.35, tz), (1.1, 0.12, 0.3), collide=False)
        p.mb.add_torus("steel", 0.35, 0.045, n_maj=16, n_min=5, axis="x", offset=(xx, TRACK_Y - 0.35, tz))
        p.tube("metal", (xx, TRACK_Y, zm), (xx, TRACK_Y, tz - 0.35), 0.03, n=6)
        p.tube("metal", (xx, TRACK_Y - 0.35, tz + 0.35), (xx, 2.9, tz + 0.35), 0.03, n=6)
        p.box("plinth", (xx, 2.0, tz + 0.35), (0.8, 1.6, 0.8))
        for (a, b, c_, d_) in ((xx - 0.7, tz - 0.3, xx + 0.7, tz - 0.3), (xx - 0.7, tz + 1.0, xx + 0.7, tz + 1.0)):
            p.box("wall", ((a + c_) / 2, 0.6, b), (c_ - a, 1.2, 0.2))
        p.tube("metal", (xx, TRACK_Y - HAUL_DY, -1.9), (xx, TRACK_Y - HAUL_DY, zm), 0.022, n=6)
    drum_group(p, [(-3.7, -4.4), (-3.7, -5.05), (3.7, -6.6), (3.7, -7.25)], p.style.plinth_h)
    attach(p, [("track_l", "track", "l", (-GAUGE / 2, TRACK_Y, zm), (0, 0, -1)),
               ("track_r", "track", "r", (GAUGE / 2, TRACK_Y, zm), (0, 0, -1)),
               ("haul_l", "haul", "l", (-GAUGE / 2, TRACK_Y - HAUL_DY, zm), (0, 0, -1)),
               ("haul_r", "haul", "r", (GAUGE / 2, TRACK_Y - HAUL_DY, zm), (0, 0, -1))])
    p.meta["cableway"]["end"] = "tail (return sheave, track ropes tensioned by counterweights)"
    return p


def cableway_pylon() -> Piece:
    p = locus_piece("ind_cableway_pylon", "cableway_pylon", "Verge cableway line pylon")
    p.io = {"ruling": CRUL, "inputs": ["machine-wax"], "outputs": [], "station": "rope_saddles",
            "note": "line support; the inspection chamber in the pier keeps the saddle grease and the lineman's tools"}
    st = p.style
    t = st.wall_t
    S = 3.6
    h = 3.4
    p.ground_slab(-S / 2 - 0.15, -S / 2 - 0.15, S / 2 + 0.15, S / 2 + 0.15, h=0.25)
    y0 = p.y0
    p.rect_walls(-S / 2 + t / 2, -S / 2 + t / 2, S / 2 - t / 2, S / 2 - t / 2, h, sides={
        "front": [Opening(0.0, kind="door", w=1.0, style="iron", inside=1.0, approach=2.2)],
        "left": [Opening(0.0, kind="window", w=0.4, h=0.5, sill=1.8, grille=True, arch="flat")],
        "right": [Opening(0.0, kind="window", w=0.4, h=0.5, sill=1.8, grille=True, arch="flat")]})
    ytop = y0 + h
    p.roof_flat(-S / 2, -S / 2, S / 2, S / 2, ytop, t=0.3, parapet=0.0)
    p.ladder(0.0, -S / 2 + t + 0.12, y0, ytop - 0.05, ry=0.0, w=0.5)
    p.box("plank", (0.0, ytop - 0.03, -S / 2 + t + 0.5), (0.8, 0.04, 0.8), collide=False)
    with p.fitting("roof hatch"):                                        # the hatch the inside ladder climbs to
        hz_ = -S / 2 + t + 0.5
        for (cx_, cz_, sx_, sz_) in ((0.0, hz_ - 0.43, 0.94, 0.06), (0.0, hz_ + 0.43, 0.94, 0.06),
                                     (-0.44, hz_, 0.06, 0.8), (0.44, hz_, 0.06, 0.8)):
            p.box("steel", (cx_, ytop - 0.1, cz_), (sx_, 0.12, sz_), collide=False)
        p.box("steel", (0.3, ytop - 0.09, hz_), (0.14, 0.04, 0.04), collide=False)          # the hatch's hasp
    p.shelves(S / 2 - t - 0.22, -0.2, 1.2, 0.36, 1.6, ry=-PI / 2, y=y0, n=3, goods="jars")
    p.room("pier_chamber", -S / 2 + t, -S / 2 + t, S / 2 - t, S / 2 - t, y0, ytop - 0.05, fixtures=1)
    p.band(-S / 2, -S / 2, S / 2, S / 2, ytop - 0.55, 0.25)
    # the steel lattice tower on the pier
    yb = ytop + 0.3
    ya = 14.4
    b0, b1 = 1.35, 0.55
    p.box("steel", (0.0, yb - 0.05, 0.0), (2 * b0 + 0.3, 0.1, 2 * b0 + 0.3), collide=False)

    def leg(sx, sz, y):
        f = (y - yb) / (ya - yb)
        b = b0 + (b1 - b0) * f
        return (sx * b, y, sz * b)
    for sx in (-1, 1):
        for sz in (-1, 1):
            p.tube("steel", leg(sx, sz, yb), leg(sx, sz, ya), 0.09, n=8)
    levels = [yb + (ya - yb) * k / 5 for k in range(6)]
    faces = [((-1, -1), (1, -1)), ((1, -1), (1, 1)), ((1, 1), (-1, 1)), ((-1, 1), (-1, -1))]
    for k in range(5):
        y_a, y_b = levels[k], levels[k + 1]
        for (a, b) in faces:
            p.tube("steel", leg(*a, y_b), leg(*b, y_b), 0.045, n=6)
            p.tube("steel", leg(*a, y_a), leg(*b, y_b), 0.035, n=5)
            p.tube("steel", leg(*b, y_a), leg(*a, y_b), 0.035, n=5)
    # crossarm, saddles (track ropes) over sheaves (haul ropes), the lineman's platform and cage ladder
    p.box("steel", (0.0, ya + 0.2, 0.0), (2 * GAUGE / 2 + 1.4, 0.4, 0.5))
    for sx in (-1, 1):
        p.tube("steel", (sx * b1, ya - 1.6, 0.0), (sx * (GAUGE / 2 + 0.5), ya, 0.0), 0.05, n=6)
    for s in (-1, 1):
        xx = s * GAUGE / 2
        for dx in (-0.13, 0.13):
            p.box("steel", (xx + dx, ya + 0.4 + (PYLON_TRACK_Y - 0.25 - ya - 0.4) / 2, 0.0),
                  (0.04, PYLON_TRACK_Y - 0.25 - ya - 0.4, 0.7), collide=False)
        for k, ang in enumerate((-0.18, 0.0, 0.18)):
            p.box("steel", (xx, PYLON_TRACK_Y - 0.12 - abs(ang) * 0.4, (k - 1) * 0.5), (0.24, 0.16, 0.52), rot=rot_x(ang),
                  collide=False)
        p.mb.add_torus("steel", 0.3, 0.04, n_maj=16, n_min=5, axis="x", offset=(xx, PYLON_TRACK_Y - HAUL_DY - 0.3, 0.0))
        p.mb.add_cylinder("steel", 0.05, 0.05, 0.3, n_seg=6, center=(xx, PYLON_TRACK_Y - HAUL_DY - 0.3, 0.0), rot=rot_z(PI / 2))
    p.box("steel", (0.0, ya - 0.03, 0.85), (GAUGE + 1.2, 0.06, 1.3), collide=False)
    for (a, b) in ((-GAUGE / 2 - 0.6, -0.4), (0.4, GAUGE / 2 + 0.6)):
        p.balustrade((a, 1.48), (b, 1.48), ya, h=1.0, role="steel", spacing=0.5)
    p.ladder(0.0, 0.42, ytop + 0.3, ya + 0.05, ry=0.0, w=0.45)        # up the tower's core to the platform hatch
    attach(p, [("track_l", "track", "l", (-GAUGE / 2, PYLON_TRACK_Y, 0.0), (0, 0, -1)),
               ("track_r", "track", "r", (GAUGE / 2, PYLON_TRACK_Y, 0.0), (0, 0, -1)),
               ("haul_l", "haul", "l", (-GAUGE / 2, PYLON_TRACK_Y - HAUL_DY, 0.0), (0, 0, -1)),
               ("haul_r", "haul", "r", (GAUGE / 2, PYLON_TRACK_Y - HAUL_DY, 0.0), (0, 0, -1))])
    p.meta["cableway"]["end"] = "line pylon (ropes pass over in both directions along z)"
    return p


def cableway_car() -> Piece:
    st = locus_style(wall_t=0.06, batter=0.0, door_w=1.0, plinth_h=0.14)
    p = locus_piece("ind_cableway_barrel_car", "cableway_car", "Verge cableway barrel car (six sealed drums)", st=st)
    p.io = {"ruling": CRUL, "inputs": ["sealed_oil_barrels"], "outputs": ["sealed_oil_barrels"], "station": "car",
            "capacity": {"drums": 6, "kg": 1150}}
    W, D = 3.0, 2.2
    h = 2.55
    p.ground_slab(-W / 2, -D / 2, W / 2, D / 2, h=0.14, role="rust", top_role="plank")
    y0 = p.y0
    t = 0.06
    slot = dict(kind="window", w=0.9, h=0.3, sill=1.7, grille=True, arch="flat", frame=False)
    p.rect_walls(-W / 2 + t / 2, -D / 2 + t / 2, W / 2 - t / 2, D / 2 - t / 2, h, t=t, role="rust", batter=0.0, sides={
        "front": [Opening(0.7, kind="door", w=1.0, h=2.25, style="iron", inside=0.75, approach=2.0, frame=False)],
        "back": [Opening(-0.7, **slot), Opening(0.7, **slot)], "left": [Opening(0.0, **dict(slot, w=0.8))],
        "right": [Opening(0.0, **dict(slot, w=0.8))]}, probe=False)
    # corner angles and rubbing strakes
    for sx in (-1, 1):
        for sz in (-1, 1):
            p.box("steel", (sx * (W / 2 - 0.02), (y0 + h + y0) / 2, sz * (D / 2 - 0.02)), (0.1, h, 0.1), collide=False)
    for yy in (y0 + 0.5, y0 + 1.4):
        p.box("steel", (0.0, yy, -D / 2 - 0.02), (W, 0.08, 0.05), collide=False)
    p.roof_flat(-W / 2 - 0.1, -D / 2 - 0.1, W / 2 + 0.1, D / 2 + 0.1, y0 + h, t=0.1, parapet=0.0, role="rust",
                ceiling_role=None)
    drum_group(p, [(-1.08, -0.68), (-0.36, -0.68), (0.36, -0.68), (1.08, -0.68), (-1.08, 0.2), (-0.42, 0.2)], y0)
    p.room("barrel_cage", -W / 2 + t, -D / 2 + t, W / 2 - t, D / 2 - t, y0, y0 + h - 0.05, fixtures=1)
    # hanger: two arms from the roof to the yoke, the grip on the haul rope, the carriage on the track rope
    yr = y0 + h + 0.1
    yk = TRACK_Y - HAUL_DY - 0.35
    for s in (-1, 1):
        p.tube("steel", (s * 1.2, yr, 0.0), (0.0, yk, 0.0), 0.07, n=8)
    p.tube("steel", (0.0, yk, 0.0), (0.0, TRACK_Y - 0.05, 0.0), 0.08, n=8)
    p.box("steel", (0.0, TRACK_Y - HAUL_DY, 0.0), (0.22, 0.26, 0.5), collide=False)       # the haul-rope grip
    p.box("rust", (0.0, TRACK_Y + 0.05, 0.0), (0.12, 0.5, 1.5), collide=False)             # carriage side plate
    for zz in (-0.5, 0.5):
        p.mb.add_cylinder("steel", 0.17, 0.17, 0.08, n_seg=14, center=(0.1, TRACK_Y + 0.03 + 0.17, zz), rot=rot_z(PI / 2))
        p.mb.add_cylinder("steel", 0.04, 0.04, 0.3, n_seg=6, center=(0.04, TRACK_Y + 0.2, zz), rot=rot_z(PI / 2))
    p.tube("metal", (0.1 + 0.0, TRACK_Y, -1.2), (0.1, TRACK_Y, 1.2), 0.03, n=6)          # a stub of the track rope
    attach(p, [("track", "track", "c", (0.1, TRACK_Y, 0.0), (0, 0, 1)),
               ("haul", "haul", "c", (0.0, TRACK_Y - HAUL_DY, 0.0), (0, 0, 1))])
    p.meta["cableway"]["end"] = "car (wheels ride the track rope along z; the grip clamps the haul rope)"
    return p


def build() -> list:
    return build_camps() + [cableway_head(), cableway_tail(), cableway_pylon(), cableway_car()]


def check(pieces, meta_path: Path) -> None:
    import json
    doc = json.loads(meta_path.read_text(encoding="utf-8"))
    for p in pieces:
        pm = doc["prototypes"][f"{p.key}#0"]
        doors = [x for x in pm["lighting"]["portals"] if x["kind"] == "door"]
        min_h = 3.6 if p.culture == "dalab" else 2.2
        for d_ in doors:
            if d_.get("archway"):
                continue
            assert d_["h"] >= min_h - 1e-3, f"{p.key}: door {d_['id']} only {d_['h']} m (min {min_h})"
            assert d_["w"] >= 0.9, f"{p.key}: door {d_['id']} only {d_['w']} m wide"
        assert pm["tris"] <= 40000, f"{p.key}: {pm['tris']} tris"
        assert abs(pm["lighting"]["bounds"][1]) < 0.005
        names = {r["name"] for r in pm["rooms"]}
        if pm["venue"] == "penal_labor_site":
            for need in ("chain_gang_barracks", "guard_post", "compound_yard"):
                assert need in names, f"{p.key}: no {need} room"
        else:
            assert pm.get("cableAttach"), f"{p.key}: no cable attach points"
        assert "io" in pm and pm["io"].get("inputs") is not None, f"{p.key}: no io"
        assert not pm.get("laneDropped"), f"{p.key}: fittings dropped from door lanes {pm.get('laneDropped')}"
        print(f"  ok {p.key} ({p.culture}): {pm['w']}x{pm['d']}x{pm['h']} m, {pm['tris']} tris, {len(doors)} doors, "
              f"rooms {sorted(names)}")


if __name__ == "__main__":
    bad = [f"{r}: {v[0]}" for r, v in EXTRA.items() if not K.lib_ok(v[0])]
    assert not bad, f"library folders the baker cannot use: {bad}"
    ps = build()
    only = [a.split("=", 1)[1] for a in sys.argv if a.startswith("--only=")]
    if only:
        ps = [p for p in ps if p.key in only[0].split(",")]
    if "--dry" in sys.argv:
        for p in ps:
            c = p.compile()
            m = c["meta"]
            print(f"  {p.key}: {m['w']}x{m['d']}x{m['h']} m, {sum(len(x['idx']) // 3 for x in c['prims'])} tris, "
                  f"{len([q for q in p.portals if q['kind'] == 'door'])} doors, {len(p.rooms)} rooms, "
                  f"{len(c['prims'])} mats, moved {m.get('laneMoved', [])} dropped {m.get('laneDropped', [])}")
        sys.exit(0)
    glb, meta = K.write_pack(PACK, ps, title="Penal labour sites and the Verge oil-barrel cableway", culture="mixed")
    check(ps, meta)
    print(f"{PACK} OK")
