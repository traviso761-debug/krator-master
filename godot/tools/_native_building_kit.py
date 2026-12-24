#!/usr/bin/env python3
"""
godot/tools/_native_building_kit.py -- the Godot-native building kernel (2026-12-15).

Python-built, 100%-PBR, enterable buildings packed in the kit format, so a town lays them like any kit piece:

    city := KratorMultikitCity.new("res://data/buildings")
    city.ensure_kit("<pack>")
    city.build_plan({"lots": [{"kit": "<pack>", "key": "<key>", "v": 0, "x": 0, "z": 0, "ry": 0}]})

Built on `_trailside_pbr.py` (PBR baker from core/materials/library, Lengyel tangents, `assert_glb_100pct_pbr`).
Read this docstring before writing a builder; `build_native_civic_law.py` and `build_native_trade_samples.py` are worked
examples.

FRAME AND UNITS
  Metres. A piece is built in its own frame: y up, y = 0 the ground (min_y must be 0), footprint centred on x = z = 0,
  the main front (street side, main door) facing +Z. KratorMultikitCity turns it by the lot's `ry`.

QUICK START
    from _native_building_kit import Piece, style, write_pack, Opening
    st = style("iziz-vernacular")                       # a CultureStyle (materials, wall_t, storey_h, door_h, roof...)
    p = Piece("vern_bakery", st, venue="workshop", source="KIT-RIDE-ALONG-BUILDINGS.md s3.5", name="Bakery")
    p.ground_slab(-5, -4, 5, 4)                         # the plinth / ground floor, top at st.plinth_h
    p.rect_walls(-5, -4, 5, 4, h=3.2, sides={"front": [Opening(0.0, kind="door")]})
    p.roof_gable(-5, -4, 5, 4, y=3.2 + p.y0, axis="x")
    p.room("bakehouse", -4.8, -3.8, 4.8, 3.8, p.y0, 3.2 + p.y0)
    p.oven_beehive(2.5, -2.5, r=1.1)
    write_pack("my-pack", [p], title="My pack")         # godot/data/buildings/my-pack.glb + .glb.json + manifest entry
  Or use a TRADE TEMPLATE (below): `p = trade_bakery("vern_bakery", "iziz-vernacular")`, then customise `p` before
  write_pack.

MATERIALS (all from core/materials/library, baked to 1K/512 JPEG albedo + normal + ORM; world-metre UVs)
  ROLES used by every helper: wall, wall_in (inner render), plinth, trim (cornice/jambs/stone trim), band (ornament band),
  roof, timber (beams/posts/frames), plank (boards/shelves/benches), floor, paving (yard/threshold), metal (wrought
  iron), bronze, glaze, earth (clay ovens/pits), liquid (vat/pit liquor), cloth (canvas/awning), felt, hide, reed,
  thatch, fabric (rugs/cushions).
  culture_mats(culture) -> {role: PBRMatSpec}   per-culture presets (CULTURE_MATS) over DEFAULT_MATS.
  mat(culture, role) -> PBRMatSpec               one preset.   Materials are named "<culture>.<role>" (prefix-free of glow
  / glass / water words, so KratorMultikitCity keeps their embedded textures). Piece.add_mat(role, spec) adds a custom one.
  The maps live ONCE in the shared texDir godot/data/buildings/tex (TEX_DIR): each baked material is a family
  "<name>.<hash8 of its maps>" in tex/pack.json (files m<hash8>.albedo/.normal/.orm.jpg, one file for the same maps
  under several cultures' names; map / normalMap / roughnessMap = the ORM, whose G the library
  shader reads; scale [1, 1] because the UVs are already in tiles; metal), and the GLB's materials carry no images, only
  extras.fam naming the family. `_upgrade_kit_scene_materials` matches the family and KratorKmat loads each map once a
  session for every pack (memory, 2026-12-15: embedded, each pack decoded its own copy of its cultures' maps, ~7.3 GB
  across 16 packs). Identical materials in two packs share one family; pack.json records which packs use each family
  and a rebuild drops the families no pack uses any more.

STYLES
  CultureStyle: culture, mats, wall_t, storey_h, upper_h, door_h, door_w, roof ('gable'|'hip'|'flat'|'shed'|'vault'|
  'dome'|'cone'|'tent'), pitch_deg, overhang, parapet_h, plinth_h, cornice, batter (inset m per m of height), window
  (w, h, sill, arched), arch_doors, palette, ornament.   style(culture, **overrides) -> CultureStyle.   STYLES lists the
  ~26 cultures (iziz-vernacular, highlands-republican, highlands-rustic, voth, talia, pylon, dalab, eternian, xanadu,
  yuni, hykkousoi, zeijani, eastern-abyssal, dasri, reedlake, screamers, noahs-regret, port, scyvoi, ash-nomads,
  desert-nomads, dilihan, marr, ria, kimr, yeti).

PIECE (one prototype; every method draws into the piece and records its colliders)
  Piece(key, style_or_culture, venue, source, v=0, name=None, family=None, types=None, wealth=0.5)
  Massing:
    ground_slab(x0,z0,x1,z1, h=None, role='plinth')     plinth from y=0 to h (default style.plinth_h); sets p.y0
    floor(x0,z0,x1,z1, y, t=0.18, holes=[(x0,z0,x1,z1)], role='floor')   upper floor slab (top at y) minus stair holes
    wall(a, b, h, t=None, y0=None, openings=[Opening], role='wall', batter=None, probe=True, collide=True, inner_role=None)
        a straight wall on the centre line a->b ((x,z) tuples), outward normal = right of a->b seen from above with
        +z toward the viewer: n = (-dz, dx). Openings are cut as real holes (piers, sills, lintels, arch heads).
    rect_walls(x0,z0,x1,z1, h, sides={'front'|'back'|'left'|'right': [Opening]}, ...)   four walls on the centre-line
        rectangle (front = +z). Front/back run the full width, sides fit between (no coplanar corners).
    ring_wall(cx,cz, r, h, t=None, gaps=[(angle_rad, width_m, Opening)], n=24, role='wall')   round wall (centre-line r)
    battered: pass batter=<m inset per m> to wall/rect_walls (outer face leans in; openings stay square-headed).
    compound_wall(x0,z0,x1,z1, h, gates={'front': [Opening(.., kind='gate')]}, coping=True, skip=())   courtyard /
        compound walls on y = 0 (raised to clear their gates); skip a side that is another block's wall
    palisade(a, b, h=3.2, r=0.13, gates=[Opening(kind='gate')])   a stockade of pointed upright logs with rails, gate posts,
        a lintel log and swinging gate portals (n as for wall())
    Gates are Opening(kind='gate') in a wall/compound/palisade: swinging leaves (KratorKitDoors, a pair when w >= 1.75).
  Openings: Opening(u, w=None, h=None, sill=0, kind='door'|'arch'|'gate'|'window'|'hole', arch=None|'round'|'pointed'|
    'flat', out=+1, style=None, locked=False, grille=False, shutters=False, inside=1.8, approach=2.4, frame=True,
    pair=None)
    u = offset of the opening's centre from the wall's MIDDLE along a->b. 'door'/'gate' make a KratorKitDoors portal
    (a swinging leaf; `out=-1` when the wall's n is the inside), 'arch' an open archway portal, 'window' a window portal
    (frame, optional iron grille/shutters), 'hole' a plain open gap with no portal. h is the clear height at the jambs
    (the springing line, the leaf's height); an arched head rises above it into the wall left over (flat if < 0.12 m).
    Every door portal records walkFrom (approach m out on the `out` side) and walkTo (inside m in): keep that lane clear
    of furniture -- native_buildings_test walks it.
  Roofs (pitfalls s1/s31 rules: closed, slopes from the rectangle's own spans, eaves sit on the wall's outer edge,
  gable/hip infill from the same planes, soffits double-sided, no coplanar faces):
    roof_flat(x0,z0,x1,z1, y, t=0.25, parapet=None, coping=True, parapet_sides=(all four))   slab + parapets (0: none)
    roof_gable(x0,z0,x1,z1, y, pitch=None, axis='x'|'z', overhang=None, gable_role='wall')   ridge along `axis`
    roof_hip(x0,z0,x1,z1, y, pitch=None, overhang=None)                  ridge along the long side, true 45-degree hips
    roof_shed(x0,z0,x1,z1, y, pitch=None, high='back'|'front'|'left'|'right', overhang=None, fill_role='wall',
              high_fill=True, oh_high=None, side_fill=True)     lean-to; high_fill=False / oh_high=0 against a taller block
    roof_vault(x0,z0,x1,z1, y, axis='x'|'z', t=0.3)                      barrel vault springing at y; tympana filled
    roof_dome(cx,cz, r, y, rise=None, t=0.22, drum_h=0, role='roof')    dome (on a drum) over a round or slab base
    roof_cone(cx,cz, r, y, h, overhang=0.6, role='roof', a0=0)        conical roof (role='thatch' for thatch)
    eave_fill(x0,z0,x1,z1, y, slope, wt, sides)   the wedge between wall tops and a pitched roof's underside (gable, hip and
        shed call it: no light between wall and roof); solid(role, verts, faces) any closed convex solid
  Architecture: cornice(x0,z0,x1,z1, y), band(x0,z0,x1,z1, y, h), merlons(x0,z0,x1,z1, y), colonnade(points, h, r, ...),
    arcade(a, b, n, h, ...), gallery(a, b, y, depth, ...) (balcony on brackets with a balustrade), balustrade(a, b, y),
    stairs(x, z, dir, w, y0, y1) (solid treads, returns {'hole': rect, 'top': (x,z)}), ladder(...), pillar(...), post(...)
  Fitted interiors (all ground on the floor y they are given, default p.y0):
    cell_front(a, b, h, gate_u=0, gate_w=1.0, role='metal')   barred cell front with a barred gate (closed; recorded in
        `cellGates` for the sims), bars 0.035 m at 0.13 m
    court_bar(a, b, gap_u=0, gap_w=0.9)   the bar (rail) between public and court
    counter(x,z,w,d,h=1.0,ry=0, grille=False)   bench(x,z,w,d=0.42,ry=0, back=False)   table(x,z,w,d,ry=0)
    desk(x,z,w=1.4,d=0.7,ry=0)  dais(x,z,w,d,h=0.45,ry=0, steps=True)  shelves(x,z,w,d=0.4,h=2.0,ry=0,n=5, goods='ledgers')
    pigeonholes(x,z,w,h,ry)  strongbox(x,z,ry)  chest(x,z,ry)  bed(x,z,ry)  bunk(x,z,ry)  cot(x,z,ry)
    hearth(x,z,w=1.2,d=0.8,ry=0)  oven_beehive(x,z,r=1.0,ry=0)  kiln(x,z,r=1.3)  furnace(x,z,w,d,h,ry)  forge(x,z,ry)
    anvil(x,z,ry)  vat(x,z,r,h, liquid=True)  tun(x,z,r,h,ry)  still(x,z,ry)  pit(x,z,w,d,h=0.6, liquid=True)
    hooks_rail(a,b,y)  block(x,z)  rack(x,z,w,h,ry)  loom(x,z,ry)  millstones(x,z,r)  waterwheel(x,z,r,w,axis)
    churn(x,z)  cheese_rack(x,z,w,ry)  crates(x,z,n,ry)  sacks(x,z,n)  barrel(x,z)  trough(x,z,w,ry)  pen(x0,z0,x1,z1,h,
    gate_side='front', skip=())
    coop(x,z,ry)  headframe(x,z,h)  derrick(x,z,h,ry)  slipway(x0,z0,x1,z1, drop)  hull_frame(x,z,l,b,ry)  deck(x0,z0,x1,
    z1,y, piles=True)  awning(x0,z0,x1,z1,y_lo,y_hi)  bier(x,z,ry)  stele(x,z,h)  lamp(x,y,z)  rug(x,z,w,d,ry)
  Walk lanes: every fitted-interior method above is a FITTING; `with p.fitting(name): ...` groups any other drawing
    (p.box hide piles, fire-pit plinths) into one. At compile() a fitting standing in a door's walk lane (walkFrom ->
    walkTo, LANE_R 0.42 m either side, from LANE_STEP 0.42 m to LANE_HEAD 1.95 m over the floor) slides sideways or
    deeper in to the nearest clear spot that does not push it into walls (meta 'laneMoved'), or is left out with a
    warning (meta 'laneDropped'). Lay fittings sensibly anyway; this is the safety net, not the layout.
  Door bar: style() raises any door_h under DOOR_H_MIN (2.25 m) and the storey to match; build_shell grows storeys to
    clear their openings (upper storeys >= 2.65 m); shelters size their walls from the door (Dalab 3.6 m doors fit).
  Lighting (KratorKitLighting): room(name, x0,z0,x1,z1, y0, y1, enclosed=True, fixtures=1) records a room and its ceiling
    fixture(s); interiorBox = the enclosed rooms' box; fixture(pos, kind, floorY, ceilY, range, amp) adds one by hand.
    hasMesh (the runtime draws no housing of its own): a ceiling fixture's drawn lamp, the kernel's fires, and a
    builder's own hearth / brazier / lamp fixture wherever something is drawn at it (checked at compile; a light with
    nothing drawn under it stays hasMesh False and is listed in meta 'fixturesUndrawn').
  Meta: p.io = {...} (workshops: ruling, inputs, outputs, station);  p.meta[...] = anything extra.
  Colliders: every structural box records an oriented box collider in the piece's `colliders` meta ([cx,cy,cz, sx,sy,sz,
    qx,qy,qz,qw]); towns may use those or (as kit pieces do) KratorKitWalkBoxes over the mesh. Door leaves bring their own.

PACK
  write_pack(pack, pieces, title=None, culture=None, out_dir=None, manifest=True) -> (glb_path, meta_path)
    one godot/data/buildings/<pack>.glb (one node "<key>__v<v>" per piece, one mesh child, one primitive per material,
    triangles sorted by height for the construction quantiles) and <pack>.glb.json in the kit format (format, version,
    kitId, pack, texDir "godot/data/buildings/tex", glbFile, bytes, protoCount, totalTris, prototypes{"<key>#<v>": node, key, v, name, w, d, h,
    tris, native, culture, venue, source, io?, lighting{enclosed, sheltered, storeys, habY0, bounds, interiorBox,
    fixtures, portals, fountains, flues}, surfaces[], colliders, wallProbes, cellGates, rooms, doorH}), asserted by
    _check_tex_families and check_pack_meta; and merges the pack's entry into godot/data/buildings/kits-manifest.json
    under a lock file (other packs' entries are never touched; safe with several builders at once).
  check_pack_meta(meta) asserts the format (every proto grounded, portals with doors, interiorBox, fixtures, surfaces).
  lib_ok(lib) / validate_presets(): a library folder the baker can use (albedo + normal + roughness, no LFS stubs);
    write_pack refuses a pack whose materials fail it before baking anything.
  Verify a pack: godot/tests/native_buildings_test.gd (headless, through the lane lock) and godot/tools/
    native_buildings_shots.gd (GPU, two outside angles and one inside per piece).

TRADE TEMPLATES (the trade layer; one function per trade form, each takes (key, culture, **opts) and returns a Piece the
  builder can customise before write_pack; `io` comes from TRADE_IO plus the culture's *_TRADES row when one exists):
    trade_bakery  trade_butcher  trade_brewhouse (mash tun + still)  trade_tannery  trade_dairy  trade_mill
    trade_boatyard  trade_fish_dock  trade_healers  trade_funerary_court  trade_school  trade_barracks
    trade_warehouse  trade_orchard_shed  trade_mine_head  trade_quarry  trade_guild_hall  trade_sty_coop  trade_smithy
    trade_dye_yard  trade_ferry_stage  trade_market_stall  trade_market_raft  trade_shop
  Shared opts: w, d (footprint), storeys, roof (override the style's), v, name, source, venue, wealth.
  trade_io(culture, form) -> io dict;  trades_row(culture, census_trade) -> the *_TRADES row (keys, note, gap) or None.
  build_shell(p, w, d, storeys=1, roof=None, front=[Opening], back/left/right=[...], storey_h=None, stair={'x','z','dir',
    'w'}, roof_axis=None, cx=0, cz=0, windows=True, room_name, plinth=True) -> Shell(x0,z0,x1,z1 inner faces, floors, top,
    ox0..oz1 outer): the culture-styled rectangular shell every template starts from (plinth, walls per storey band with
    window rows, floors with stair wells and flights, the style's roof, ornament band, rooms + fixtures). The storey
    grows to clear its openings.
  SHELTERS (tents, yurts, huts, for the nomad and swamp kits): shelter_yurt, shelter_black_tent, shelter_ridge_tent,
    shelter_round_hut, shelter_stilt_hut; and nomad trade tents tent_trade(key, culture, trade) for trade in
    butcher|weaver|brew|guest|healer|dairy|warband|mess.
"""

from __future__ import annotations

import contextlib
import dataclasses
import hashlib
import json
import math
import os
import re
import struct
import sys
import time
import zlib
from pathlib import Path
from typing import Any, Dict, Iterable, List, Optional, Sequence, Tuple

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import _trailside_pbr as tp  # noqa: E402
from _trailside_pbr import PBRMatSpec, MultiMatMeshBuilder, rot_x, rot_y, rot_z, TAU  # noqa: E402

REPO_ROOT = Path(__file__).resolve().parents[2]
GODOT_ROOT = REPO_ROOT / "godot"
DATA_BUILDINGS = GODOT_ROOT / "data" / "buildings"
TEX_REL = "godot/data/buildings/tex"     # the packs' shared texDir, relative to the repo root (as the kits' texDirs are)
LIB_ROOT = REPO_ROOT / "core" / "materials" / "library"
Vec2 = Tuple[float, float]
Vec3 = Tuple[float, float, float]

# ----------------------------------------------------------------------------------------------------------------------
# MATERIALS
# ----------------------------------------------------------------------------------------------------------------------
# (lib, tint, keep, tile_m, rough_bias, metallic, out_res)
_M = Tuple[str, Tuple[float, float, float], float, float, float, float, int]


def _m(lib: str, tint=(1.0, 1.0, 1.0), keep: float = 0.6, tile: float = 2.0, rb: float = 0.0, met: float = 0.0,
       res: int = 1024) -> _M:
    return (lib, tuple(tint), keep, tile, rb, met, res)


def _hex(h: str) -> Tuple[float, float, float]:
    h = h.lstrip("#")
    return (int(h[0:2], 16) / 255.0, int(h[2:4], 16) / 255.0, int(h[4:6], 16) / 255.0)


DEFAULT_MATS: Dict[str, _M] = {
    "wall": _m("plaster", (0.86, 0.82, 0.74), 0.5, 2.0),
    "wall_in": _m("plaster", (0.90, 0.87, 0.80), 0.45, 2.0),
    "plinth": _m("stone.cut", (0.72, 0.70, 0.66), 0.7, 2.4),
    "trim": _m("stone.cut.b", (0.80, 0.77, 0.70), 0.7, 2.0, res=512),
    "band": _m("plaster.ochre", (0.80, 0.52, 0.30), 0.35, 1.6, res=512),
    "roof": _m("roof.tile", (0.72, 0.42, 0.30), 0.7, 1.6),
    "timber": _m("wood.beam", (0.50, 0.38, 0.27), 0.65, 1.6, res=512),
    "plank": _m("wood.weathered_brown_planks", (0.55, 0.42, 0.30), 0.7, 1.6, res=512),
    "floor": _m("paving.flagstone", (0.66, 0.62, 0.56), 0.7, 2.0),
    "paving": _m("paving.cobblestone_01", (0.62, 0.60, 0.56), 0.75, 2.0),
    "metal": _m("metal.iron", (0.30, 0.30, 0.31), 0.6, 1.0, rb=-0.05, met=0.75, res=512),
    "bronze": _m("metal.bronze", (0.62, 0.45, 0.24), 0.6, 1.0, rb=-0.1, met=0.85, res=512),
    "glaze": _m("ceramic.glaze", (0.30, 0.55, 0.55), 0.6, 1.0, rb=-0.2, res=512),
    "earth": _m("earth.clay.raw", (0.62, 0.44, 0.32), 0.6, 1.6, res=512),
    "liquid": _m("earth.clay.raw", (0.20, 0.14, 0.09), 0.25, 1.6, rb=-0.55, res=512),
    "cloth": _m("cloth.canvas", (0.82, 0.76, 0.62), 0.6, 1.5, res=512),
    "felt": _m("cloth.felt", (0.86, 0.82, 0.74), 0.6, 1.5, res=512),
    "hide": _m("hide.leather009", (0.55, 0.38, 0.24), 0.7, 1.2, res=512),
    "reed": _m("reed.bundle", (0.80, 0.70, 0.45), 0.75, 1.6, res=512),
    "thatch": _m("roof.thatch", (0.70, 0.60, 0.42), 0.75, 2.0),
    "fabric": _m("cloth.rug.wool", (0.60, 0.22, 0.18), 0.75, 1.2, res=512),
    # masonry and fired brick for the fitted interiors (hearth curbs, oven bases, pits, troughs, stelae, furnaces,
    # forges, still fireboxes, quarry rock): 'trim' is a culture's ornament (dark wood for yuni, crimson lacquer for
    # scyvoi, chitin for ash-nomads) and must not stand in for stone. 'stone' falls back to the culture's plinth when
    # that is stone or rock (mat()).
    "stone": _m("stone.cut.b", (0.74, 0.71, 0.66), 0.7, 2.0, res=512),
    "brick": _m("brick.red", (0.72, 0.44, 0.32), 0.75, 1.6, res=512),
    "brass": _m("metal.brass.burnished", (1.0, 1.0, 1.0), 0.8, 0.8, rb=-0.05, met=0.85, res=512),
    # the kernel's hanging lamps / lanterns (Piece.fixture draws them; non-structural, never in the walk boxes)
    "lamp": _m("metal.bronze", (0.62, 0.45, 0.24), 0.6, 1.0, rb=-0.1, met=0.85, res=512),
}

CULTURE_MATS: Dict[str, Dict[str, _M]] = {
    "iziz-vernacular": {
        "wall": _m("plaster", _hex("E9CB8C"), 0.45, 2.0), "wall_in": _m("plaster", (0.92, 0.86, 0.72), 0.45, 2.0),
        "plinth": _m("stone.cut", (0.74, 0.70, 0.62), 0.7, 2.4), "trim": _m("brick.red", (0.75, 0.45, 0.32), 0.8, 1.6, res=512),
        "band": _m("plaster.ochre", _hex("E07A2A"), 0.3, 1.6, res=512), "roof": _m("roof.shingle", (0.62, 0.42, 0.30), 0.7, 1.6),
        "timber": _m("wood.weathered_brown_planks", _hex("9A6A42"), 0.6, 1.6, res=512), "floor": _m("concrete.ancient.b", (0.70, 0.66, 0.58), 0.7, 2.0),
    },
    "highlands-republican": {
        "wall": _m("stone.cut", _hex("EEE3C8"), 0.7, 2.4), "wall_in": _m("plaster", (0.90, 0.88, 0.82), 0.45, 2.0),
        "plinth": _m("rock.rock_wall_11", (0.62, 0.62, 0.60), 0.8, 2.4), "trim": _m("rock.rock_wall_11", (0.70, 0.70, 0.68), 0.8, 2.0, res=512),
        "band": _m("plaster.ochre", _hex("3F7F5F"), 0.3, 1.6, res=512), "roof": _m("roof.scale.slate", _hex("565C66"), 0.75, 1.6),
        "timber": _m("wood.weathered_brown_planks", (0.42, 0.30, 0.22), 0.65, 1.6, res=512), "floor": _m("rock.rock_wall_12", (0.60, 0.58, 0.55), 0.75, 2.0),
        "paving": _m("rock.rock_wall_12", (0.58, 0.57, 0.55), 0.8, 2.0),
    },
    "highlands-rustic": {
        "wall": _m("wood.log.carved", _hex("C08850"), 0.65, 1.6), "wall_in": _m("wood.weathered_brown_planks", (0.62, 0.46, 0.32), 0.7, 1.6),
        "plinth": _m("rock.old_stone_wall", (0.62, 0.60, 0.56), 0.8, 2.0), "trim": _m("wood.carved", _hex("8A2E22"), 0.5, 1.2, res=512),
        "band": _m("wood.carved", _hex("B83224"), 0.4, 1.2, res=512), "roof": _m("roof.shingle", (0.46, 0.36, 0.28), 0.75, 1.6),
        "timber": _m("wood.beam", (0.46, 0.34, 0.24), 0.65, 1.6, res=512), "floor": _m("wood.old_wooden_floor_02", (0.55, 0.42, 0.30), 0.7, 2.0),
    },
    "voth": {
        "wall": _m("earth.banco.eroded", _hex("B35A3A"), 0.55, 2.4), "wall_in": _m("plaster.white_stucco_02", _hex("E8E1D2"), 0.5, 2.0),
        "plinth": _m("stone.sandstone.ashlar", (0.74, 0.62, 0.48), 0.75, 2.4), "trim": _m("rock.large_sandstone_blocks", (0.76, 0.64, 0.50), 0.75, 2.4, res=512),
        "band": _m("plaster.white_stucco_02", _hex("3F6B56"), 0.35, 1.6, res=512), "roof": _m("earth.banco.eroded", (0.62, 0.40, 0.30), 0.6, 2.4),
        "timber": _m("wood.beam", (0.40, 0.28, 0.20), 0.7, 1.6, res=512), "floor": _m("paving.tiles144", (0.66, 0.54, 0.42), 0.7, 2.0),
        "paving": _m("paving.flagstone", (0.62, 0.56, 0.48), 0.75, 2.0),
    },
    "talia": {
        "wall": _m("stone.marble.ashlar", _hex("F4F1EA"), 0.75, 2.4), "wall_in": _m("plaster", (0.94, 0.92, 0.88), 0.45, 2.0),
        "plinth": _m("stone.marble.ashlar", (0.80, 0.78, 0.74), 0.8, 2.4), "trim": _m("render.orange.worn", _hex("D2601E"), 0.5, 1.6, res=512),
        "band": _m("mosaic.orange.honeycomb", (1.0, 1.0, 1.0), 0.9, 1.2, res=512), "roof": _m("roof.clay_roof_tiles", _hex("C0583A"), 0.75, 1.6),
        "timber": _m("wood.weathered_brown_planks", (0.48, 0.34, 0.24), 0.65, 1.6, res=512), "floor": _m("mosaic.orange.honeycomb", (1.0, 1.0, 1.0), 0.85, 2.0),
    },
    "pylon": {
        "wall": _m("concrete.board", _hex("EEEBE5"), 0.6, 2.4), "wall_in": _m("concrete.board", (0.86, 0.85, 0.82), 0.55, 2.4),
        "plinth": _m("concrete.board", _hex("8E8B86"), 0.7, 2.4), "trim": _m("concrete.board", _hex("E3A02E"), 0.4, 2.0, res=512),
        "band": _m("tile.hex.ceramic", _hex("E3A02E"), 0.5, 1.0, res=512), "roof": _m("concrete.board", (0.70, 0.69, 0.66), 0.6, 2.4),
        "timber": _m("wood.weathered_brown_planks", (0.50, 0.40, 0.30), 0.6, 1.6, res=512), "floor": _m("tile.hex.ceramic", (0.80, 0.78, 0.74), 0.7, 1.2),
    },
    "dalab": {
        "wall": _m("earth.rammed", _hex("B5824F"), 0.6, 2.4), "wall_in": _m("earth.banco.eroded.b", (0.78, 0.62, 0.46), 0.6, 2.4),
        "plinth": _m("rock.sandstone_blocks_04", (0.66, 0.52, 0.40), 0.75, 2.4), "trim": _m("stone.rendered", _hex("A8382A"), 0.35, 2.0, res=512),
        "band": _m("stone.rendered", _hex("2F9A8A"), 0.35, 1.6, res=512), "roof": _m("roof.tile", (0.62, 0.34, 0.24), 0.7, 1.6),
        "timber": _m("wood.log.carved", (0.46, 0.32, 0.22), 0.65, 1.6, res=512), "floor": _m("earth.floor.packed", (0.62, 0.48, 0.36), 0.7, 2.0),
        "thatch": _m("roof.thatch", (0.66, 0.56, 0.40), 0.75, 2.0),
    },
    "eternian": {
        "wall": _m("plaster.white_stucco_02", _hex("E8E2D4"), 0.5, 2.0), "wall_in": _m("plaster.white_stucco_02", (0.92, 0.90, 0.85), 0.5, 2.0),
        "plinth": _m("stone.cut.b", (0.66, 0.66, 0.64), 0.75, 2.4), "trim": _m("wood.lacquer.crimson", (0.62, 0.12, 0.10), 0.6, 1.2, res=512),
        "band": _m("concrete.block.relief", _hex("8FB8A0"), 0.45, 1.6, res=512), "roof": _m("roof.tile.celadon", _hex("6A6E72"), 0.7, 1.6),
        "timber": _m("wood.lacquer.crimson", (0.56, 0.12, 0.10), 0.6, 1.2, res=512), "floor": _m("paving.flagstone", (0.58, 0.58, 0.56), 0.75, 2.0),
    },
    "xanadu": {
        "wall": _m("plaster.white_stucco_02", _hex("F2EDE2"), 0.5, 2.0), "wall_in": _m("plaster.white_stucco_02", (0.94, 0.91, 0.84), 0.5, 2.0),
        "plinth": _m("rock.old_stone_wall", (0.70, 0.66, 0.60), 0.8, 2.4), "trim": _m("stone.cut", (0.84, 0.80, 0.72), 0.7, 2.0, res=512),
        "band": _m("band.xanadu.twig", (1.0, 1.0, 1.0), 0.9, 1.0, res=512), "roof": _m("tile.muqarnas.turquoise", _hex("2AA5A0"), 0.8, 1.2),
        "timber": _m("wood.weathered_brown_planks", (0.50, 0.36, 0.24), 0.65, 1.6, res=512), "floor": _m("paving.tiles144", (0.76, 0.70, 0.60), 0.7, 2.0),
    },
    "yuni": {
        "wall": _m("earth.banco", _hex("C89A62"), 0.6, 2.4), "wall_in": _m("plaster", (0.86, 0.80, 0.70), 0.5, 2.0),
        "plinth": _m("earth.banco", (0.62, 0.48, 0.34), 0.6, 2.4), "trim": _m("wood.beam", _hex("4A3624"), 0.6, 1.6, res=512),
        "band": _m("plaster", _hex("2E5A8A"), 0.3, 1.6, res=512), "roof": _m("earth.banco", (0.68, 0.52, 0.38), 0.6, 2.4),
        "timber": _m("wood.beam", _hex("4A3624"), 0.65, 1.6, res=512), "floor": _m("earth.floor.packed", (0.64, 0.52, 0.40), 0.7, 2.0),
    },
    "hykkousoi": {
        "wall": _m("stone.travertine", _hex("F3ECE0"), 0.7, 2.4), "wall_in": _m("shell.nacre.ys", (0.95, 0.92, 0.88), 0.7, 1.6),
        "plinth": _m("stone.sandstone.ashlar", (0.74, 0.68, 0.58), 0.75, 2.4), "trim": _m("shell.ribbed", _hex("E8A08C"), 0.6, 1.2, res=512),
        "band": _m("shell.nacre.ys", _hex("3E9C96"), 0.55, 1.2, res=512), "roof": _m("roof.scale.slate", (0.46, 0.54, 0.58), 0.75, 1.6),
        "floor": _m("shell.ribbed.b", (0.86, 0.80, 0.72), 0.75, 2.0),
    },
    "zeijani": {
        "wall": _m("stone.tuff.hewn", _hex("D9C8A6"), 0.7, 2.4), "wall_in": _m("plaster.clay_block_wall", (0.84, 0.76, 0.62), 0.6, 2.0),
        "plinth": _m("rock.basalt.vesicular", _hex("5C6672"), 0.8, 2.4), "trim": _m("rock.basalt.vesicular", (0.42, 0.44, 0.48), 0.8, 2.0, res=512),
        "band": _m("ceramic.glaze", _hex("9A3A3C"), 0.5, 1.0, res=512), "roof": _m("roof.thatch", (0.62, 0.52, 0.36), 0.75, 2.0),
        "timber": _m("wood.toron", (0.48, 0.36, 0.26), 0.65, 1.6, res=512),
    },
    "eastern-abyssal": {
        "wall": _m("earth.banco", _hex("E07B39"), 0.45, 2.4), "wall_in": _m("concrete.board", (0.80, 0.76, 0.70), 0.6, 2.4),
        "plinth": _m("concrete.board", (0.62, 0.60, 0.56), 0.7, 2.4), "trim": _m("metal.tin.patchwork", (0.70, 0.70, 0.70), 0.7, 1.2, met=0.6, res=512),
        "band": _m("plaster", _hex("2FA59A"), 0.3, 1.6, res=512), "roof": _m("metal.corrugated_iron_02", _hex("9A2C26"), 0.6, 1.6, met=0.5),
        "timber": _m("wood.beam", (0.42, 0.32, 0.24), 0.65, 1.6, res=512),
    },
    "dasri": {
        "wall": _m("earth.banco", _hex("C69A6B"), 0.6, 2.4), "wall_in": _m("plaster.white_stucco_02", _hex("FAF8F2"), 0.5, 2.0),
        "plinth": _m("stone.sandstone.ashlar", (0.74, 0.62, 0.48), 0.75, 2.4), "trim": _m("stone.stucco.yeseria", (0.92, 0.88, 0.80), 0.8, 1.2, res=512),
        "band": _m("plaster", _hex("A86044"), 0.3, 1.6, res=512), "roof": _m("earth.rammed", (0.70, 0.56, 0.42), 0.6, 2.4),
        "timber": _m("wood.cedar.moorish", (0.58, 0.40, 0.26), 0.7, 1.2, res=512), "floor": _m("earth.floor.packed", (0.66, 0.54, 0.42), 0.7, 2.0),
    },
    "reedlake": {
        "wall": _m("reed.layers", _hex("D8C27E"), 0.75, 1.6), "wall_in": _m("fibre.reedmat", (0.80, 0.70, 0.50), 0.75, 1.2),
        "plinth": _m("ground.reedbed", (0.62, 0.56, 0.40), 0.75, 2.0), "trim": _m("reed.bundle", (0.74, 0.64, 0.40), 0.75, 1.2, res=512),
        "band": _m("reed.mat.woven", _hex("6F8F3A"), 0.6, 1.0, res=512), "roof": _m("roof.thatch.reed", (0.74, 0.64, 0.44), 0.75, 2.0),
        "thatch": _m("roof.thatch.reed", (0.74, 0.64, 0.44), 0.75, 2.0),
        "timber": _m("wood.log.carved", _hex("8A7A62"), 0.65, 1.6, res=512), "floor": _m("fibre.reedmat", (0.76, 0.66, 0.46), 0.75, 1.2),
    },
    "screamers": {
        "wall": _m("wood.lash", _hex("6B5A33"), 0.7, 1.6), "wall_in": _m("bark.ironbark", (0.52, 0.44, 0.34), 0.7, 1.6),
        "plinth": _m("concrete.board", _hex("7C746C"), 0.6, 2.4), "trim": _m("metal.scrap", (0.54, 0.50, 0.46), 0.7, 1.2, met=0.5, res=512),
        "band": _m("metal.corrugated", (0.50, 0.46, 0.40), 0.7, 1.2, met=0.4, res=512), "roof": _m("roof.thatch", (0.58, 0.50, 0.36), 0.75, 2.0),
        "timber": _m("bark.ironbark", (0.44, 0.36, 0.28), 0.7, 1.6, res=512), "floor": _m("earth.floor.packed", (0.50, 0.44, 0.36), 0.7, 2.0),
    },
    "noahs-regret": {
        "wall": _m("concrete.board", _hex("ECEAE4"), 0.6, 2.4), "wall_in": _m("metal.ancient.white", (0.86, 0.85, 0.82), 0.6, 2.0),
        "plinth": _m("concrete.board", (0.66, 0.64, 0.60), 0.7, 2.4), "trim": _m("metal.painted.chipped", _hex("CFC8B8"), 0.6, 1.2, met=0.3, res=512),
        "band": _m("metal.painted.chipped", (0.30, 0.42, 0.50), 0.5, 1.2, met=0.3, res=512), "roof": _m("concrete.board", (0.70, 0.68, 0.64), 0.6, 2.4),
        "timber": _m("wood.tarred", (0.34, 0.28, 0.22), 0.7, 1.6, res=512), "floor": _m("wood.old_wooden_floor_02", (0.50, 0.40, 0.30), 0.7, 2.0),
    },
    "port": {
        "wall": _m("concrete.ancient", (0.80, 0.78, 0.74), 0.7, 2.4), "wall_in": _m("concrete.slab", (0.80, 0.78, 0.74), 0.7, 2.4),
        "plinth": _m("concrete.slab", (0.64, 0.62, 0.60), 0.75, 2.4), "trim": _m("metal.container", (0.50, 0.30, 0.22), 0.7, 1.2, met=0.4, res=512),
        "band": _m("metal.container", (0.26, 0.40, 0.50), 0.6, 1.2, met=0.4, res=512), "roof": _m("metal.corrugated_iron_02", (0.60, 0.60, 0.58), 0.7, 1.6, met=0.5),
    },
    "scyvoi": {
        "wall": _m("cloth.felt", _hex("F4EFE6"), 0.6, 1.5), "wall_in": _m("cloth.felt", (0.90, 0.86, 0.78), 0.6, 1.5),
        "trim": _m("wood.lacquer.crimson", (0.62, 0.14, 0.12), 0.6, 1.2, res=512), "band": _m("cloth.felt", _hex("23345A"), 0.4, 1.2, res=512),
        "roof": _m("cloth.felt", (0.86, 0.82, 0.74), 0.6, 1.5), "timber": _m("wood.carved", (0.56, 0.20, 0.14), 0.6, 1.2, res=512),
        "floor": _m("cloth.rug.wool", (0.66, 0.24, 0.18), 0.75, 1.6), "felt": _m("cloth.felt", _hex("F4EFE6"), 0.6, 1.5),
    },
    "ash-nomads": {
        "wall": _m("cloth.tent.ash", _hex("2A2826"), 0.7, 1.5), "wall_in": _m("cloth.felt", (0.60, 0.56, 0.50), 0.6, 1.5),
        "trim": _m("chitin.millipede", (0.46, 0.34, 0.24), 0.7, 1.2, res=512), "band": _m("cloth.felt", _hex("3E5C9A"), 0.4, 1.2, res=512),
        "roof": _m("cloth.tent.ash", (0.40, 0.38, 0.36), 0.7, 1.5), "timber": _m("wood.beam", (0.40, 0.32, 0.24), 0.65, 1.6, res=512),
        "floor": _m("cloth.rug.wool", _hex("E0B02A"), 0.6, 1.6),
    },
    "desert-nomads": {
        "wall": _m("cloth.tent.black", (0.30, 0.27, 0.24), 0.7, 1.5), "wall_in": _m("cloth.tent.brown", _hex("8A6446"), 0.7, 1.5),
        "trim": _m("cloth.goathair.saha", _hex("8A2A22"), 0.6, 1.2, res=512), "band": _m("cloth.goathair.saha", _hex("E6DCC8"), 0.5, 1.2, res=512),
        "roof": _m("cloth.tent.black", (0.28, 0.25, 0.22), 0.7, 1.5), "timber": _m("wood.beam", (0.46, 0.36, 0.26), 0.65, 1.6, res=512),
        "floor": _m("cloth.rug.wool", (0.62, 0.22, 0.16), 0.75, 1.6),
    },
    "dilihan": {
        "wall": _m("brick.red.band", _hex("E07A2A"), 0.75, 1.6), "wall_in": _m("plaster.ochre", (0.86, 0.72, 0.54), 0.5, 2.0),
        "plinth": _m("stone.marble.ashlar", (0.78, 0.76, 0.72), 0.8, 2.4), "trim": _m("stone.marble.ashlar", (0.86, 0.84, 0.80), 0.8, 2.0, res=512),
        "band": _m("brick.oxblood", _hex("764E30"), 0.7, 1.6, res=512), "roof": _m("roof.scale.terracotta", (0.72, 0.42, 0.28), 0.75, 1.6),
    },
    "marr": {
        "wall": _m("stone.sandstone.ashlar", _hex("DFA848"), 0.7, 2.4), "wall_in": _m("plaster", (0.92, 0.84, 0.70), 0.5, 2.0),
        "trim": _m("stone.stucco.yeseria", (0.90, 0.84, 0.74), 0.8, 1.2, res=512), "band": _m("mosaic.trencadis", (1.0, 1.0, 1.0), 0.85, 1.2, res=512),
        "roof": _m("roof.clay_roof_tiles", _hex("D87654"), 0.75, 1.6),
    },
    "ria": {
        "wall": _m("stone.marble.ashlar", (0.90, 0.90, 0.88), 0.75, 2.4), "wall_in": _m("plaster.white_stucco_02", (0.92, 0.90, 0.86), 0.5, 2.0),
        "plinth": _m("stone.travertine", (0.76, 0.72, 0.64), 0.8, 2.4), "trim": _m("wood.lacquer.crimson", (0.62, 0.14, 0.12), 0.6, 1.2, res=512),
        "band": _m("roof.scale.gilt", _hex("E4B840"), 0.7, 1.0, met=0.6, res=512), "roof": _m("roof.scale.slate", _hex("1C4A8C"), 0.6, 1.6),
        "timber": _m("wood.mahogany", (0.46, 0.26, 0.18), 0.7, 1.2, res=512), "floor": _m("wood.old_wooden_floor_02", (0.50, 0.38, 0.28), 0.7, 2.0),
    },
    # Kimr pueblos (biomes/labyrinth/KIMR.md s2-4, kits/kimr): adobe / dung-straw plaster over a dry-laid rock plinth,
    # kaolin-washed inside, viga poles, ochre-red bands; flat terrace roofs of packed adobe
    "kimr": {
        "wall": _m("earth.adobe", _hex("B48552"), 0.6, 2.4), "wall_in": _m("plaster", _hex("ECE5D3"), 0.45, 2.0),
        "plinth": _m("rock.old_stone_wall", _hex("8A7A66"), 0.8, 2.4), "trim": _m("wood.beam", (0.42, 0.32, 0.22), 0.65, 1.6, res=512),
        "band": _m("plaster.ochre", _hex("9C3B23"), 0.35, 1.6, res=512), "roof": _m("earth.adobe", (0.62, 0.48, 0.34), 0.6, 2.4),
        "timber": _m("wood.log.carved", (0.44, 0.34, 0.26), 0.7, 1.6, res=512), "floor": _m("earth.floor.packed", (0.52, 0.44, 0.36), 0.7, 2.0),
        "stone": _m("rock.old_stone_wall", _hex("8A7A66"), 0.8, 2.0, res=512), "brick": _m("brick.mud.coursed", _hex("A87E56"), 0.7, 1.6, res=512),
    },
    # Khaayken (kits/yeti/PLAN.md s1-2, materials.json): granite and pycrete, a hide-lined inside, corbelled slab plinths,
    # carved larch (serge) trim, flagstone floors
    "yeti": {
        "wall": _m("rock.granite.tor", (0.74, 0.74, 0.74), 0.8, 2.4), "roof": _m("roof.scale.slate", (0.50, 0.52, 0.56), 0.75, 1.6),
        "wall_in": _m("hide.panels.sewn", _hex("DAC8A8"), 0.7, 1.6), "plinth": _m("stone.corbel.slab", _hex("8A8C8A"), 0.8, 2.4),
        "trim": _m("wood.carved", _hex("A07A50"), 0.55, 1.2, res=512), "band": _m("cloth.felt", _hex("7A2E22"), 0.45, 1.2, res=512),
        "timber": _m("wood.log.carved", (0.46, 0.36, 0.28), 0.7, 1.6, res=512), "floor": _m("paving.flagstone", _hex("7E7A74"), 0.75, 2.0),
        "stone": _m("rock.granite.tor", (0.66, 0.66, 0.66), 0.8, 2.0, res=512),
    },
    # Locus (kits/locus/NOTES.md, settlements/locus/src/05-palette.js): pastel lime-wash over banco, a deep plinth band,
    # parabolic openings, flat terraces under canvas sails, plank decks on piles, blue mosaic bands, rusted Ancient steel
    "locus": {
        "wall": _m("plaster", _hex("F1D3AD"), 0.45, 2.0), "wall_in": _m("plaster", (0.92, 0.88, 0.80), 0.45, 2.0),
        "plinth": _m("earth.banco", _hex("8A6A44"), 0.6, 2.4), "trim": _m("earth.banco", _hex("C89A62"), 0.55, 2.0, res=512),
        "band": _m("mosaic.trencadis", _hex("BDD2E2"), 0.7, 1.2, res=512), "roof": _m("earth.banco", (0.72, 0.62, 0.48), 0.6, 2.4),
        "timber": _m("wood.beam", (0.46, 0.36, 0.26), 0.65, 1.6, res=512), "floor": _m("wood.old_wooden_floor_02", (0.56, 0.46, 0.34), 0.7, 2.0),
        "cloth": _m("cloth.canvas.striped", _hex("E6DBC2"), 0.6, 1.5, res=512), "metal": _m("metal.rusty_metal_04", (0.55, 0.42, 0.34), 0.7, 1.2, met=0.5, res=512),
    },
    # Lizardmen (kits/lizardmen/DESIGN.md s2): baked ochre brick and polygonal basalt, black lacquer, oxblood leiwen bands,
    # reed rib roofs, bronze only (verdigris)
    "lizardmen": {
        "wall": _m("brick.ochre", _hex("A88050"), 0.75, 1.6), "wall_in": _m("plaster.clay_block_wall", (0.80, 0.70, 0.56), 0.6, 2.0),
        "plinth": _m("rock.basalt.polygonal", _hex("5E6A5E"), 0.8, 2.4), "trim": _m("wood.lacquer", _hex("2A221C"), 0.6, 1.2, res=512),
        "band": _m("plaster.ochre", _hex("5A1A16"), 0.35, 1.6, res=512), "roof": _m("reed.layers", _hex("B89A5A"), 0.75, 1.6),
        "timber": _m("wood.beam", (0.36, 0.26, 0.18), 0.65, 1.6, res=512), "floor": _m("stone.basalt.polished", (0.46, 0.50, 0.46), 0.75, 2.0),
        "bronze": _m("metal.bronze.verdigris", (0.70, 0.80, 0.70), 0.7, 1.0, rb=-0.05, met=0.7, res=512),
        "stone": _m("rock.basalt.polygonal", _hex("5E6A5E"), 0.8, 2.0, res=512), "brick": _m("brick.ochre", _hex("A88050"), 0.75, 1.6, res=512),
        "thatch": _m("reed.layers", _hex("B89A5A"), 0.75, 1.6),
    },
    # Beast-riders (kits/beast-riders/README.md, settlements/girder palette): tarred stave walls, red sandstone, steep
    # cedar-shingle hips, red and gilt carved posts
    "beast-riders": {
        "wall": _m("wood.tarred", _hex("6E5238"), 0.7, 1.6), "wall_in": _m("wood.weathered_brown_planks", (0.56, 0.44, 0.32), 0.7, 1.6),
        "plinth": _m("rock.sandstone.bedded.red", (0.72, 0.52, 0.42), 0.8, 2.4), "trim": _m("wood.carved", _hex("8A2F2A"), 0.5, 1.2, res=512),
        "band": _m("wood.carved", _hex("B08432"), 0.45, 1.2, res=512), "roof": _m("roof.shingle.cedar", _hex("6A5A44"), 0.75, 1.6),
        "timber": _m("wood.medieval_wood", _hex("5E4630"), 0.65, 1.6, res=512), "floor": _m("wood.old_wooden_floor_02", (0.50, 0.40, 0.30), 0.7, 2.0),
        "thatch": _m("roof.thatch", _hex("B09A5A"), 0.75, 2.0),
    },
    # Tungang fellgangs (kits/tungang/PLAN.md s2-3): drystone under turf on bell-fir poles, gypsum-plastered rock rooms,
    # lashed salvage plate, red and ochre paint
    "tungang": {
        "wall": _m("rock.old_stone_wall", _hex("8A8274"), 0.8, 2.4), "wall_in": _m("plaster.white_stucco_02", (0.90, 0.88, 0.84), 0.5, 2.0),
        "plinth": _m("rock.hewn.drillmarked", (0.62, 0.60, 0.56), 0.8, 2.4), "trim": _m("bark.spruce", _hex("9A9284"), 0.65, 1.6, res=512),
        "band": _m("plaster", _hex("A8321E"), 0.3, 1.6, res=512), "roof": _m("roof.turf", _hex("8E9C5E"), 0.75, 2.0),
        "timber": _m("bark.spruce", (0.56, 0.52, 0.46), 0.7, 1.6, res=512), "floor": _m("earth.floor.packed", (0.56, 0.50, 0.42), 0.7, 2.0),
        "metal": _m("metal.rust.plate", (0.60, 0.44, 0.34), 0.7, 1.2, met=0.4, res=512),
        "stone": _m("rock.hewn.drillmarked", (0.62, 0.60, 0.56), 0.8, 2.0, res=512),
    },
    # the Order (godot/tools/build_native_civic_orders.py ORDER_MATS): banco walls, eroded banco plinths, the Order's blue
    # mosaic band
    "order": {
        "wall": _m("earth.banco", (0.78, 0.60, 0.40), 0.6, 2.4), "wall_in": _m("plaster", (0.88, 0.84, 0.76), 0.45, 2.0),
        "plinth": _m("earth.banco.eroded", (0.52, 0.40, 0.30), 0.6, 2.4, res=512), "trim": _m("stone.cut", (0.80, 0.74, 0.64), 0.7, 2.0, res=512),
        "band": _m("paving.marble_mosaic_tiles", (0.62, 0.74, 1.0), 0.7, 1.2, res=512), "roof": _m("earth.banco", (0.70, 0.56, 0.42), 0.6, 2.4),
        "floor": _m("paving.flagstone", (0.62, 0.58, 0.52), 0.7, 2.0),
    },
    # Islanders (kits/islanders/README.md): rumah on piles, dark tarred timber, red-black-white painted gables, carved red
    # posts, black palm-fibre thatch, coral-stone footings
    "islanders": {
        "wall": _m("wood.tarred", _hex("3A2A20"), 0.7, 1.6), "wall_in": _m("wood.bamboo_wall", _hex("C8B080"), 0.7, 1.6),
        "plinth": _m("rock.coral_stone_wall", _hex("D8CCB4"), 0.8, 2.4), "trim": _m("wood.carved.reddish", _hex("9A2A1E"), 0.55, 1.2, res=512),
        "band": _m("plaster", _hex("ECE4D0"), 0.3, 1.6, res=512), "roof": _m("leaf.palm.thatch", _hex("625648"), 0.75, 2.0),
        "thatch": _m("leaf.palm.thatch", _hex("625648"), 0.75, 2.0), "timber": _m("wood.tarred", _hex("3A2A20"), 0.7, 1.6, res=512),
        "floor": _m("wood.old_wooden_floor_02", (0.46, 0.36, 0.26), 0.7, 2.0),
        "stone": _m("rock.coral_stone_wall", _hex("D8CCB4"), 0.8, 2.0, res=512),
    },
}


_STONE_LIBS = ("stone.", "rock.")

# how each culture hangs its room lights (Piece.lamp); a culture not listed hangs a bronze lantern
LAMP_KIND = {"kimr": "bowl", "yeti": "bowl", "screamers": "bowl", "reedlake": "bowl", "desert-nomads": "bowl",
             "ash-nomads": "bowl", "islanders": "bowl", "lizardmen": "bowl", "tungang": "bowl"}
# electrified cultures keep the runtime's own switchable housings (no lamp drawn into the piece)
ELECTRIC_CULTURES = {"port", "pylon", "noahs-regret"}
# cultures whose builder draws its own lamps over the fixtures afterwards (it adds the culture here at import)
OWN_LAMP_CULTURES: set = set()
# a builder's own hearth / brazier / lamp fixture is hasMesh when a triangle lies wholly within FIRE_NEAR_R m of it
# (horizontally), above the floor and starting under FIRE_NEAR_UP m over it (Piece._drawn_near)
FIRE_NEAR_R = 1.4
FIRE_NEAR_UP = 0.8


def _thatch_lib(lib: str) -> bool:
    """A thatch / leaf roof covering (left out of the walk boxes, as towns' KratorKitWalkBoxes leave out 'thatch' fams)."""
    return "thatch" in lib or lib.startswith("leaf.")


def _spec_from(culture: str, role: str, m: _M) -> PBRMatSpec:
    lib, tint, keep, tile, rb, met, res = m
    return PBRMatSpec(name=f"{culture}.{role}", lib_id=lib, tint=tint, keep=keep, rough_bias=rb, metallic=met,
                      tile_m=tile, wrap_repeat=True, double_sided=True, out_res=res)


def mat(culture: str, role: str) -> PBRMatSpec:
    """One preset material: the culture's own if it has one for that role, else the shared default ('stone' falls back
    to the culture's plinth when that is stone or rock)."""
    cm = CULTURE_MATS.get(culture, {})
    m = cm.get(role)
    if m is None and role == "stone" and cm.get("plinth") and cm["plinth"][0].startswith(_STONE_LIBS):
        pl = cm["plinth"]
        m = (pl[0], pl[1], pl[2], pl[3], pl[4], pl[5], 512)
    return _spec_from(culture, role, m or DEFAULT_MATS[role])


def culture_mats(culture: str) -> Dict[str, PBRMatSpec]:
    """Every role's material for a culture (name -> PBRMatSpec, names "<culture>.<role>")."""
    return {role: mat(culture, role) for role in DEFAULT_MATS}


def lib_ok(lib: str) -> bool:
    """A library folder the baker can use: albedo, normal and roughness maps present and not LFS stubs."""
    folder = LIB_ROOT / lib
    if not folder.is_dir():
        return False
    for stem in ("albedo", "normal", "roughness"):
        if not any((folder / f"{stem}{ext}").is_file() and (folder / f"{stem}{ext}").stat().st_size > 2048
                   for ext in (".jpg", ".png", ".jpeg", ".webp")):
            return False
    return True


def validate_presets() -> List[str]:
    """Presets whose library folder the baker cannot use (expected: [])."""
    bad = []
    for cul, roles in list(CULTURE_MATS.items()) + [("default", DEFAULT_MATS)]:
        for role, m in roles.items():
            if not lib_ok(m[0]):
                bad.append(f"{cul}.{role}: {m[0]}")
    return bad


# ----------------------------------------------------------------------------------------------------------------------
# STYLES
# ----------------------------------------------------------------------------------------------------------------------
@dataclasses.dataclass
class CultureStyle:
    culture: str
    wall_t: float = 0.3
    storey_h: float = 3.4
    upper_h: float = 3.0
    door_h: float = 2.4
    door_w: float = 1.2
    roof: str = "gable"
    pitch_deg: float = 33.0
    overhang: float = 0.45
    parapet_h: float = 0.0
    plinth_h: float = 0.15
    cornice: bool = False
    batter: float = 0.0
    window: Tuple[float, float, float, bool] = (0.9, 1.3, 1.0, False)   # w, h, sill, arched
    arch_doors: bool = False
    palette: Tuple[str, ...] = ()
    ornament: str = ""
    lineage: str = "native"
    ladders: bool = False          # pueblo access: build_shell leans a ladder up the front to a flat roof terrace

    @property
    def mats(self) -> Dict[str, PBRMatSpec]:
        return culture_mats(self.culture)


STYLES: Dict[str, CultureStyle] = {
    "iziz-vernacular": CultureStyle("iziz-vernacular", 0.3, 3.35, 3.0, 2.4, 1.2, "gable", 33, 0.5, 0.0, 0.2, True, 0,
                                    (0.9, 1.3, 1.0, False), False, ("#E07A2A", "#E9CB8C", "#9A6A42"), "stepped cornice, orange band"),
    "highlands-republican": CultureStyle("highlands-republican", 0.4, 3.4, 3.0, 2.5, 1.2, "gable", 50, 0.45, 0.0, 0.3, True, 0,
                                         (0.8, 1.5, 0.95, True), True, ("#EEE3C8", "#565C66", "#3F7F5F"), "crow-step gables, painted frieze"),
    "highlands-rustic": CultureStyle("highlands-rustic", 0.35, 2.8, 2.8, 2.2, 1.0, "gable", 45, 0.7, 0.0, 0.35, False, 0,
                                     (0.7, 0.9, 1.0, False), False, ("#C08850", "#8A2E22", "#B83224"), "carved painted trim"),
    "voth": CultureStyle("voth", 0.5, 3.6, 3.4, 2.5, 1.3, "flat", 23, 0.2, 0.9, 0.3, True, 0.035,
                         (0.7, 1.1, 1.3, False), False, ("#B35A3A", "#E8E1D2", "#3F6B56"), "stucco fret relief, jade inlay"),
    "talia": CultureStyle("talia", 0.35, 4.65, 3.4, 2.6, 1.3, "flat", 22, 0.3, 0.8, 0.35, True, 0,
                          (0.9, 1.9, 0.9, True), True, ("#F4F1EA", "#D2601E", "#C0583A"), "arcaded loggia, meander band"),
    "pylon": CultureStyle("pylon", 0.3, 3.3, 3.26, 2.6, 1.3, "flat", 0, 0.0, 0.7, 0.2, True, 0,
                          (1.2, 1.2, 1.1, False), False, ("#EEEBE5", "#8E8B86", "#E3A02E"), "orange cornice band, hex grilles"),
    "dalab": CultureStyle("dalab", 0.45, 4.6, 3.6, 3.6, 2.0, "hip", 32, 0.6, 0.0, 0.3, True, 0.02,
                          (1.2, 1.8, 1.2, False), False, ("#B5824F", "#A8382A", "#2F9A8A"), "red-ochre and turquoise fret bands"),
    "eternian": CultureStyle("eternian", 0.3, 3.4, 3.55, 2.5, 1.3, "hip", 28, 0.9, 0.0, 0.45, True, 0,
                             (1.1, 1.4, 0.9, False), False, ("#E8E2D4", "#6A6E72", "#8FB8A0"), "lacquer brackets, pierced screens"),
    "xanadu": CultureStyle("xanadu", 0.4, 3.3, 3.3, 2.5, 1.2, "flat", 0, 0.0, 0.9, 0.3, True, 0.02,
                           (0.8, 1.3, 1.1, True), True, ("#F2EDE2", "#A8382A", "#2AA5A0"), "twig band under parapet, domes"),
    "yuni": CultureStyle("yuni", 0.42, 3.2, 2.9, 2.4, 1.1, "flat", 0, 0.0, 0.7, 0.2, True, 0.04,
                         (0.6, 0.8, 1.4, False), False, ("#C89A62", "#2E5A8A", "#4A3624"), "toron posts, blue wash"),
    "hykkousoi": CultureStyle("hykkousoi", 0.34, 3.9, 3.4, 2.5, 1.3, "dome", 30, 0.3, 0.6, 0.3, True, 0,
                              (1.0, 1.6, 0.9, True), True, ("#F3ECE0", "#E8A08C", "#3E9C96"), "nacre band, shell domes"),
    "zeijani": CultureStyle("zeijani", 0.45, 3.0, 2.9, 2.5, 1.1, "flat", 0, 0.0, 0.8, 0.3, True, 0.02,
                            (0.7, 1.0, 1.2, False), False, ("#D9C8A6", "#5C6672", "#9A3A3C"), "merlons, glazed frieze"),
    "eastern-abyssal": CultureStyle("eastern-abyssal", 0.3, 3.0, 3.0, 2.3, 1.1, "gable", 25, 0.8, 0.0, 0.3, False, 0,
                                    (0.9, 1.0, 1.1, False), False, ("#E07B39", "#2FA59A", "#9A2C26"), "sail canopies"),
    "dasri": CultureStyle("dasri", 0.4, 3.3, 3.0, 2.3, 1.1, "flat", 0, 0.0, 0.7, 0.2, True, 0.015,
                          (0.7, 1.2, 1.2, True), True, ("#C69A6B", "#FAF8F2", "#A86044"), "yeseria stucco, mashrabiya"),
    "reedlake": CultureStyle("reedlake", 0.12, 2.4, 2.2, 2.2, 1.0, "gable", 51, 0.6, 0.0, 0.25, False, 0,
                             (0.6, 0.6, 1.1, False), False, ("#D8C27E", "#6F8F3A", "#8A7A62"), "eave fringe, finials"),
    "screamers": CultureStyle("screamers", 0.2, 2.8, 2.6, 2.6, 1.2, "gable", 40, 0.6, 0.0, 0.2, False, 0,
                              (0.6, 0.6, 1.2, False), False, ("#6B5A33", "#7C746C"), "lashing, salvage patchwork"),
    "noahs-regret": CultureStyle("noahs-regret", 0.28, 3.0, 3.0, 2.4, 1.2, "flat", 0, 0.0, 0.6, 0.25, True, 0,
                                 (1.0, 1.1, 1.0, False), False, ("#ECEAE4", "#CFC8B8"), "glyph bands"),
    "port": CultureStyle("port", 0.3, 3.2, 3.0, 2.6, 1.4, "flat", 0, 0.0, 0.5, 0.3, False, 0,
                         (1.2, 1.0, 1.2, False), False, (), ""),
    "scyvoi": CultureStyle("scyvoi", 0.12, 1.6, 1.6, 2.1, 1.0, "tent", 24, 0.1, 0.0, 0.05, False, 0,
                           (0.0, 0.0, 0.0, False), False, ("#23345A", "#F4EFE6", "#C8963A"), "crimson lacquer door frame"),
    "ash-nomads": CultureStyle("ash-nomads", 0.1, 1.8, 1.8, 2.1, 1.0, "tent", 26, 0.1, 0.0, 0.05, False, 0,
                               (0.0, 0.0, 0.0, False), False, ("#2A2826", "#3E5C9A", "#E0B02A"), "fret bands"),
    "desert-nomads": CultureStyle("desert-nomads", 0.08, 1.8, 1.8, 2.1, 1.2, "tent", 18, 0.2, 0.0, 0.05, False, 0,
                                  (0.0, 0.0, 0.0, False), False, ("#E6DCC8", "#8A6446", "#8A2A22"), "sadu bands"),
    "dilihan": CultureStyle("dilihan", 0.32, 3.6, 3.4, 2.5, 1.2, "flat", 0, 0.0, 0.8, 0.3, True, 0,
                            (0.9, 1.5, 1.0, True), True, ("#E07A2A", "#764E30", "#2F959C"), "banded brick, merlons"),
    "marr": CultureStyle("marr", 0.28, 3.55, 3.3, 2.5, 1.2, "hip", 30, 0.5, 0.0, 0.3, True, 0,
                         (0.9, 1.6, 0.9, True), True, ("#DFA848", "#D87654", "#24628C"), "arcades, iron balconies"),
    "ria": CultureStyle("ria", 0.35, 3.4, 3.2, 2.4, 1.2, "hip", 34, 0.7, 0.0, 0.45, True, 0,
                        (0.9, 1.4, 0.9, False), False, ("#1C4A8C", "#485284", "#E4B840"), "cavetto cornice, swan finials"),
    # pueblo: stepped flat-roofed room blocks (2.4-2.8 m storeys), parapets with mammoth ribs, ladders to the terraces
    "kimr": CultureStyle("kimr", 0.5, 2.7, 2.6, 2.2, 1.1, "flat", 0, 0.0, 0.7, 0.3, False, 0.02,
                         (0.5, 0.6, 1.2, False), False, ("#B48552", "#9C3B23", "#ECE5D3", "#D0A03C"),
                         "vigas, ochre hand-prints, horn-capped ladder poles, mammoth-rib parapets", ladders=True),
    "yeti": CultureStyle("yeti", 0.5, 3.4, 3.0, 2.8, 1.4, "gable", 38, 0.6, 0.0, 0.3, False, 0,
                         (0.7, 0.9, 1.2, False), False, ("#8A8C8A", "#DAC8A8", "#A07A50", "#7A2E22"), "snow eaves"),
    "locus": CultureStyle("locus", 0.3, 3.2, 3.0, 2.4, 1.2, "flat", 0, 0.0, 0.7, 0.4, True, 0,
                          (0.8, 1.2, 1.0, True), True, ("#F1D3AD", "#E9C3B4", "#C3DCC6", "#BDD2E2", "#8A6A44"),
                          "pastel lime-wash, deep plinth band, parabolic openings, canvas sails"),
    "lizardmen": CultureStyle("lizardmen", 0.45, 3.8, 3.2, 2.4, 1.4, "flat", 0, 0.0, 0.45, 0.35, False, 0.03,
                              (0.45, 0.45, 2.0, False), False, ("#A88050", "#5A1A16", "#4A8A7A", "#E4DCC6"),
                              "oxblood leiwen band, verdigris collars, horns"),
    "beast-riders": CultureStyle("beast-riders", 0.26, 3.4, 3.0, 2.7, 1.3, "hip", 48, 0.6, 0.0, 0.35, False, 0,
                                 (0.7, 0.8, 1.2, False), False, ("#6E5238", "#8A2F2A", "#2F6A5A", "#B08432"),
                                 "red lacquer eave band, verdigris hip ribs, beast-head finials"),
    "tungang": CultureStyle("tungang", 0.6, 3.0, 2.8, 2.25, 1.2, "flat", 0, 0.0, 0.0, 0.1, False, 0,
                            (0.6, 0.5, 1.6, False), False, ("#8A8274", "#8E9C5E", "#A8321E", "#C8902E"),
                            "turf roofs on bell-fir poles, lashed salvage plate"),
    "order": CultureStyle("order", 0.45, 3.4, 3.0, 2.4, 1.2, "flat", 33, 0.45, 0.0, 0.15, False, 0,
                          (0.9, 1.3, 1.0, False), False, ("#B4683E", "#2E5A8A"), "the Order's blue band"),
    "islanders": CultureStyle("islanders", 0.2, 3.2, 3.0, 2.3, 1.2, "gable", 40, 0.9, 0.0, 0.5, False, 0,
                              (0.8, 0.9, 1.0, False), False, ("#3A2A20", "#9A2A1E", "#ECE4D0", "#625648"),
                              "painted red-black-white boards, horned ridge, carved red posts"),
}


def style(culture: str, **overrides) -> CultureStyle:
    """The culture's style (a copy), with any field overridden."""
    st = STYLES.get(culture) or CultureStyle(culture)
    st = dataclasses.replace(st, **overrides)
    if st.door_h < DOOR_H_MIN:          # the walk-in bar: every doorway clears the esper walker with headroom
        st = dataclasses.replace(st, door_h=DOOR_H_MIN, storey_h=max(st.storey_h, DOOR_H_MIN + 0.45))
    return st


DOOR_H_MIN = 2.25


# ----------------------------------------------------------------------------------------------------------------------
# GEOMETRY PRIMITIVES
# ----------------------------------------------------------------------------------------------------------------------
@dataclasses.dataclass
class Opening:
    u: float = 0.0                     # centre offset from the wall's middle, along a->b
    w: Optional[float] = None          # default: style.door_w (doors/arches/gates), style.window[0]
    h: Optional[float] = None
    sill: float = 0.0
    kind: str = "door"                 # door | arch | gate | window | hole
    arch: Optional[str] = None         # None (style default) | 'round' | 'pointed' | 'flat'
    out: int = 1                       # +1: the wall's n is outside; -1: the other side
    style: Optional[str] = None        # door leaf style (KratorKitDoors / KDoor STYLES)
    locked: bool = False
    grille: bool = False               # windows: iron grille
    shutters: bool = False
    inside: float = 1.8                # walk-in target distance past the threshold
    approach: float = 2.4              # walk-in start distance before the threshold (on the `out` side)
    frame: bool = True
    pair: Optional[bool] = None


# a door's walk lane (Piece.fitting): the esper walker's capsule radius 0.36 + margin; what it steps over; its height + margin
LANE_R = 0.42
LANE_STEP = 0.42
LANE_HEAD = 1.95


def _quat_to_mat(q) -> np.ndarray:
    x, y, z, w = (float(v) for v in q)
    return np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                     [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                     [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])


def _quat_from_mat(R: np.ndarray) -> Tuple[float, float, float, float]:
    m = R.astype(np.float64)
    tr = m[0, 0] + m[1, 1] + m[2, 2]
    if tr > 0:
        s = math.sqrt(tr + 1.0) * 2
        w = 0.25 * s
        x = (m[2, 1] - m[1, 2]) / s
        y = (m[0, 2] - m[2, 0]) / s
        z = (m[1, 0] - m[0, 1]) / s
    elif m[0, 0] > m[1, 1] and m[0, 0] > m[2, 2]:
        s = math.sqrt(1.0 + m[0, 0] - m[1, 1] - m[2, 2]) * 2
        w = (m[2, 1] - m[1, 2]) / s
        x = 0.25 * s
        y = (m[0, 1] + m[1, 0]) / s
        z = (m[0, 2] + m[2, 0]) / s
    elif m[1, 1] > m[2, 2]:
        s = math.sqrt(1.0 + m[1, 1] - m[0, 0] - m[2, 2]) * 2
        w = (m[0, 2] - m[2, 0]) / s
        x = (m[0, 1] + m[1, 0]) / s
        y = 0.25 * s
        z = (m[1, 2] + m[2, 1]) / s
    else:
        s = math.sqrt(1.0 + m[2, 2] - m[0, 0] - m[1, 1]) * 2
        w = (m[1, 0] - m[0, 1]) / s
        x = (m[0, 2] + m[2, 0]) / s
        y = (m[1, 2] + m[2, 1]) / s
        z = 0.25 * s
    return (x, y, z, w)


# unit box faces: (normal, tangent(u), bitangent(v up), 4 corner signs)
_BOX_FACES = [
    ((1, 0, 0), (0, 0, -1), (0, 1, 0)),
    ((-1, 0, 0), (0, 0, 1), (0, 1, 0)),
    ((0, 1, 0), (1, 0, 0), (0, 0, -1)),
    ((0, -1, 0), (1, 0, 0), (0, 0, 1)),
    ((0, 0, 1), (1, 0, 0), (0, 1, 0)),
    ((0, 0, -1), (-1, 0, 0), (0, 1, 0)),
]


def _seed(*parts) -> int:
    """A random seed from stable data (CRC32 of the parts' text, floats to the cm): the same piece gives the same
    numbers in every run (Python's hash() of a str is salted per process, so shelves drifted by ~100 tris a bake)."""
    txt = "|".join(f"{p_:.2f}" if isinstance(p_, float) else str(p_) for p_ in parts)
    return zlib.crc32(txt.encode("utf-8")) & 0x7FFFFFFF


def _yaw_of(dx: float, dz: float) -> float:
    """rot_y angle that maps local +x onto (dx, 0, dz)."""
    return math.atan2(-dz, dx)


class Piece:
    """One building prototype. See the module docstring for the whole API."""

    def __init__(self, key: str, st, venue: str, source: str, v: int = 0, name: Optional[str] = None,
                 family: Optional[str] = None, types: Optional[List[str]] = None, wealth: float = 0.5,
                 culture: Optional[str] = None) -> None:
        self.style: CultureStyle = style(st) if isinstance(st, str) else st
        self.culture = culture or self.style.culture
        self.key = key
        self.v = int(v)
        self.name = name or key
        self.venue = venue
        self.source = source
        self.family = family or venue
        self.types = types or [venue]
        self.wealth = wealth
        self.mats: Dict[str, PBRMatSpec] = culture_mats(self.style.culture)
        self.mb = MultiMatMeshBuilder(key, self.mats)
        self.colliders: List[List[float]] = []
        self.portals: List[Dict[str, Any]] = []
        self.rooms: List[Dict[str, Any]] = []
        self.fixtures: List[Dict[str, Any]] = []
        self.wall_probes: List[Dict[str, Any]] = []
        self.cell_gates: List[Dict[str, Any]] = []
        self.io: Optional[Dict[str, Any]] = None
        self.meta: Dict[str, Any] = {}
        self.y0 = 0.0
        self.non_structural: set = {"fabric", "band", "lamp"}   # ornament: no walk boxes (towns' KratorKitWalkBoxes too)
        self._door_id = 0
        self._fittings: List[Dict[str, Any]] = []
        self._fit_depth = 0
        self._grounds: List[Tuple[float, float, float, float, float]] = []   # slabs / decks: (x0, z0, x1, z1, top)
        self._level: Optional[float] = None                                 # `with p.level(y)`: fittings' default floor
        self._walls: List[Dict[str, Any]] = []                              # every wall() (faces, batter, openings)
        self.stairs_rec: List[Dict[str, Any]] = []                          # every stairs(): foot and landing
        self._flues: List[Dict[str, Any]] = []                              # flues worked out to the roof at compile
        self.flues_rec: List[Dict[str, Any]] = []
        self._passes_done = False

    # -- materials --------------------------------------------------------------------------------------------------
    def add_mat(self, role: str, spec_or_culture, lib: Optional[str] = None, **kw) -> str:
        """Add/replace a material role: add_mat('gilt', PBRMatSpec(...)) or add_mat('wall', 'voth') (another culture's
        preset for that role) or add_mat('stone2', None, lib='stone.cut', tint=(..), tile_m=2.0)."""
        if isinstance(spec_or_culture, PBRMatSpec):
            spec = spec_or_culture
        elif isinstance(spec_or_culture, str):
            spec = mat(spec_or_culture, role)
        else:
            spec = PBRMatSpec(name=f"{self.culture}.{role}", lib_id=lib, tint=kw.get("tint", (1, 1, 1)),
                              keep=kw.get("keep", 0.6), rough_bias=kw.get("rough_bias", 0.0),
                              metallic=kw.get("metallic", 0.0), tile_m=kw.get("tile_m", 2.0), out_res=kw.get("out_res", 512))
        self.mats[role] = spec
        self.mb.mat_specs[role] = spec
        return role

    # -- raw emitters -----------------------------------------------------------------------------------------------
    def _collide_box(self, center, size, R: Optional[np.ndarray]) -> None:
        q = _quat_from_mat(R) if R is not None else (0.0, 0.0, 0.0, 1.0)
        self.colliders.append([round(float(c), 4) for c in center] + [round(float(s), 4) for s in size] +
                              [round(float(x), 6) for x in q])

    def box(self, role: str, center: Vec3, size: Vec3, ry: float = 0.0, rot: Optional[np.ndarray] = None,
            collide: bool = True, chamfer: bool = False) -> None:
        """An axis box (turned by ry about y, or by a full `rot`), world-metre planar UVs per face (continuous across
        coplanar neighbours); chamfer=True for loose furniture/trim (44-tri bevelled, local UVs)."""
        w, h, d = (float(size[0]), float(size[1]), float(size[2]))
        if w <= 1e-4 or h <= 1e-4 or d <= 1e-4:
            return
        R = rot if rot is not None else (rot_y(ry) if abs(ry) > 1e-9 else None)
        spec = self.mats[role]
        if chamfer:
            mn = min(w, h, d)
            bv = min(0.012, 0.12 * mn) if mn >= 0.05 else 0.0
            pos, nrm, uv, idx = tp._chamfer_box_mesh(w, h, d, spec.tile_m, bv)
            self.mb.add_raw(role, pos, nrm, uv, idx, rot=R, offset=center)
        else:
            c = np.asarray(center, np.float32)
            half = np.array([w, h, d], np.float32) * 0.5
            Rm = R if R is not None else np.eye(3, dtype=np.float32)
            P, N, U, I = [], [], [], []
            inv_t = 1.0 / max(spec.tile_m, 0.05)
            for fi, (n, t, b) in enumerate(_BOX_FACES):
                n, t, b = np.array(n, np.float32), np.array(t, np.float32), np.array(b, np.float32)
                corners = []
                for su, sv in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
                    corners.append(n * half + t * half * su + b * half * sv)
                wn, wt, wb = Rm @ n, Rm @ t, Rm @ b
                for lc in corners:
                    p = Rm @ lc + c
                    P.append(p)
                    N.append(wn)
                    U.append((float(p @ wt) * inv_t, -float(p @ wb) * inv_t))
                k = fi * 4
                I.extend([k, k + 1, k + 2, k, k + 2, k + 3])
            self.mb.add_raw(role, np.array(P, np.float32), np.array(N, np.float32), np.array(U, np.float32),
                            np.array(I, np.uint32))
        if collide:
            self._collide_box(center, size, R)

    def prism(self, role: str, poly: Sequence[Vec2], origin: Vec3, ax_u: Vec3, ax_v: Vec3, depth: float,
              collide: bool = False) -> None:
        """A convex polygon (u,v coordinates in the plane origin + u*ax_u + v*ax_v) extruded by `depth` along
        ax_u x ax_v. World-metre UVs per face."""
        o = np.asarray(origin, np.float64)
        au = np.asarray(ax_u, np.float64)
        av = np.asarray(ax_v, np.float64)
        au /= np.linalg.norm(au)
        av /= np.linalg.norm(av)
        an = np.cross(au, av)
        spec = self.mats[role]
        inv_t = 1.0 / max(spec.tile_m, 0.05)
        pts0 = [o + au * u + av * v for (u, v) in poly]
        pts1 = [p + an * depth for p in pts0]
        P, N, U, I = [], [], [], []

        def face(pts, nrm, t_ax, b_ax):
            base = len(P)
            for p in pts:
                P.append(p)
                N.append(nrm)
                U.append((float(p @ t_ax) * inv_t, -float(p @ b_ax) * inv_t))
            for k in range(1, len(pts) - 1):
                I.extend([base, base + k, base + k + 1])

        sgn = 1.0 if depth >= 0 else -1.0
        face(pts1, an * sgn, au, av)
        face(pts0[::-1], -an * sgn, au, av)
        n_p = len(poly)
        cen = sum(pts0) / n_p
        for i in range(n_p):
            a0, a1 = pts0[i], pts0[(i + 1) % n_p]
            b0, b1 = pts1[i], pts1[(i + 1) % n_p]
            e = a1 - a0
            el = np.linalg.norm(e)
            if el < 1e-7:
                continue
            e /= el
            nn = np.cross(e, an * sgn)
            mid = 0.5 * (a0 + a1)
            if float(np.dot(nn, mid - cen)) < 0:
                nn = -nn
            face([a0, a1, b1, b0], nn, e, an * sgn)
        self.mb.add_raw(role, np.array(P, np.float32), np.array(N, np.float32), np.array(U, np.float32),
                        np.array(I, np.uint32))
        if collide:
            allp = np.array(pts0 + pts1)
            # oriented box in the (au, av, an) frame
            R = np.column_stack([au, av, an]).astype(np.float32)
            loc = (allp - o) @ R
            lo, hi = loc.min(axis=0), loc.max(axis=0)
            cen_l = 0.5 * (lo + hi)
            self._collide_box(tuple(o + R @ cen_l), tuple(hi - lo), R)

    def solid(self, role: str, verts: Sequence[Vec3], faces: Sequence[Sequence[int]]) -> None:
        """A closed convex solid from vertices and (convex polygon) faces; flat normals pointing away from the
        centroid, world-metre planar UVs. Used for eave fills, mitred pieces and anything boxes cannot make."""
        V = np.asarray(verts, np.float64)
        cen = V.mean(axis=0)
        inv_t = 1.0 / max(self.mats[role].tile_m, 0.05)
        P, N, U, I = [], [], [], []
        for f in faces:
            pts = V[list(f)]
            n = np.zeros(3)
            for k in range(1, len(pts) - 1):
                n += np.cross(pts[k] - pts[0], pts[k + 1] - pts[0])
            ln = np.linalg.norm(n)
            if ln < 1e-10:
                continue
            n /= ln
            if float(n @ (pts.mean(axis=0) - cen)) < 0:
                n = -n
            ref = np.array([0.0, 1.0, 0.0]) if abs(n[1]) < 0.9 else np.array([1.0, 0.0, 0.0])
            t_ax = np.cross(ref, n)
            t_ax /= np.linalg.norm(t_ax)
            b_ax = np.cross(n, t_ax)
            base = len(P)
            for q in pts:
                P.append(q)
                N.append(n)
                U.append((float(q @ t_ax) * inv_t, -float(q @ b_ax) * inv_t))
            for k in range(1, len(pts) - 1):
                I.extend([base, base + k, base + k + 1])
        self.mb.add_raw(role, np.array(P, np.float32), np.array(N, np.float32), np.array(U, np.float32),
                        np.array(I, np.uint32))

    def eave_fill(self, x0: float, z0: float, x1: float, z1: float, y: float, slope: float, wt: float,
                  sides: Sequence[str] = ("front", "back", "left", "right"), role: str = "wall",
                  trim_ends: float = 0.0) -> None:
        """Fill the wedge between the wall tops (at y, the walls' outer rectangle x0..z1, wall thickness wt) and a
        roof underside that rises inward from the outer top edge at `slope` (tan of the pitch), 8 mm under it, so no
        light shows between wall and roof. Wedges of adjacent sides meet on mitres; trim_ends > 0 instead stops each
        wedge short of the ends (gable ends, where the gable triangle takes over)."""
        rise = max(0.0, wt * slope - 0.008)
        if rise < 0.004:
            return
        oc = {"front": ((x0, z1), (x1, z1), (0, -1)), "back": ((x1, z0), (x0, z0), (0, 1)),
              "left": ((x0, z0), (x0, z1), (1, 0)), "right": ((x1, z1), (x1, z0), (-1, 0))}
        for s in sides:
            a, b, inw = oc[s]
            d = np.array([b[0] - a[0], b[1] - a[1]], np.float64)
            L = np.linalg.norm(d)
            d /= L
            if trim_ends > 0:
                a2 = np.array(a) + d * trim_ends
                b2 = np.array(b) - d * trim_ends
                ai, bi = a2 + np.array(inw) * wt, b2 + np.array(inw) * wt
                a_o, b_o = a2, b2
            else:
                a_o, b_o = np.array(a, np.float64), np.array(b, np.float64)
                ai = a_o + np.array(inw) * wt + d * wt
                bi = b_o + np.array(inw) * wt - d * wt
            verts = [(a_o[0], y, a_o[1]), (b_o[0], y, b_o[1]), (bi[0], y, bi[1]), (ai[0], y, ai[1]),
                     (bi[0], y + rise, bi[1]), (ai[0], y + rise, ai[1])]
            faces = [(0, 1, 2, 3), (3, 2, 4, 5), (0, 1, 4, 5), (0, 3, 5), (1, 2, 4)]
            self.solid(role, verts, faces)

    def quad(self, role: str, pts: Sequence[Vec3], two_sided: bool = True) -> None:
        """A flat quad or triangle (3 or 4 points), for thin cloth/awnings."""
        p = np.asarray(pts, np.float64)
        n = np.cross(p[1] - p[0], p[2] - p[0])
        n /= max(np.linalg.norm(n), 1e-9)
        t = p[1] - p[0]
        t /= max(np.linalg.norm(t), 1e-9)
        b = np.cross(n, t)
        inv_t = 1.0 / max(self.mats[role].tile_m, 0.05)
        uv = np.array([(float(q @ t) * inv_t, -float(q @ b) * inv_t) for q in p], np.float32)
        idx = [0, 1, 2] + ([0, 2, 3] if len(p) == 4 else [])
        self.mb.add_raw(role, p.astype(np.float32), np.tile(n, (len(p), 1)).astype(np.float32), uv,
                        np.array(idx, np.uint32))
        if two_sided:
            self.mb.add_raw(role, p.astype(np.float32), np.tile(-n, (len(p), 1)).astype(np.float32), uv,
                            np.array(idx[::-1], np.uint32))

    def cyl(self, role: str, x: float, y0: float, z: float, r: float, h: float, r_top: Optional[float] = None,
            n: int = 12, collide: bool = True, caps: bool = True) -> None:
        """A vertical cylinder/frustum standing on y0."""
        self.mb.add_cylinder(role, r, r if r_top is None else r_top, h, n_seg=n, center=(x, y0 + h * 0.5, z),
                             cap_bot=caps, cap_top=caps)
        if collide:
            rr = max(r, r if r_top is None else r_top) * 1.414
            self._collide_box((x, y0 + h * 0.5, z), (rr, h, rr), None)

    def tube(self, role: str, p0: Vec3, p1: Vec3, r: float, n: int = 8) -> None:
        """A round bar p0 -> p1. An end at or near the ground is lifted just enough that its tilted cap disc stays
        at y >= 0 (the piece must stay grounded at min_y == 0)."""
        a = np.array(p0, np.float64)
        b = np.array(p1, np.float64)
        L = float(np.linalg.norm(b - a))
        if L < 1e-5:
            return
        drop = r * math.sqrt(max(0.0, 1.0 - ((b[1] - a[1]) / L) ** 2))
        for q in (a, b):
            if -1e-6 <= q[1] < drop:
                q[1] = drop
        self.mb.add_tube_between(role, tuple(a), tuple(b), r, r, n_seg=n, caps=True)

    def lathe(self, role: str, profile: Sequence[Vec2], x: float, y: float, z: float, n: int = 24,
              theta0: float = 0.0, theta1: float = TAU, smooth: bool = True) -> None:
        """Revolve (r, y) profile points about the vertical axis at (x, z), from height y."""
        self.mb.add_lathe(role, list(profile), n_seg=n, axis="y", smooth_radial=smooth, theta0=theta0, theta1=theta1,
                          offset=(x, y, z))

    def sphere(self, role: str, c: Vec3, r: float, scale: Vec3 = (1, 1, 1), n: int = 10) -> None:
        self.mb.add_sphere(role, r, center=c, n_seg=n, n_rings=max(4, n // 2), scale_xyz=scale)

    # -- massing ----------------------------------------------------------------------------------------------------
    def ground_slab(self, x0: float, z0: float, x1: float, z1: float, h: Optional[float] = None,
                    role: str = "plinth", top_role: Optional[str] = "floor") -> float:
        """The plinth/ground floor slab from y=0 to h (the style's plinth_h); sets self.y0 = h. A top floor finish of
        `top_role` is laid flush (2 cm) when given."""
        h = self.style.plinth_h if h is None else h
        h = max(h, 0.06)
        if top_role and top_role != role:
            self.box(role, ((x0 + x1) / 2, (h - 0.02) / 2, (z0 + z1) / 2), (x1 - x0, h - 0.02, z1 - z0))
            self.box(top_role, ((x0 + x1) / 2, h - 0.01, (z0 + z1) / 2), (x1 - x0, 0.02, z1 - z0), collide=False)
        else:
            self.box(role, ((x0 + x1) / 2, h / 2, (z0 + z1) / 2), (x1 - x0, h, z1 - z0))
        self.y0 = max(self.y0, h)
        self._grounds.append((min(x0, x1), min(z0, z1), max(x0, x1), max(z0, z1), h))
        return h

    def floor(self, x0: float, z0: float, x1: float, z1: float, y: float, t: float = 0.18,
              holes: Sequence[Tuple[float, float, float, float]] = (), role: str = "floor",
              under_role: Optional[str] = "wall_in") -> None:
        """A floor slab (top at y, t thick) over the rectangle, minus the hole rectangles (stair wells)."""
        rects = _rect_minus([(x0, z0, x1, z1)], holes)
        for (a0, b0, a1, b1) in rects:
            cx, cz = (a0 + a1) / 2, (b0 + b1) / 2
            if under_role:
                self.box(role, (cx, y - 0.02, cz), (a1 - a0, 0.04, b1 - b0), collide=False)
                self.box(under_role, (cx, y - 0.04 - (t - 0.04) / 2, cz), (a1 - a0, t - 0.04, b1 - b0), collide=False)
                self._collide_box((cx, y - t / 2, cz), (a1 - a0, t, b1 - b0), None)
            else:
                self.box(role, (cx, y - t / 2, cz), (a1 - a0, t, b1 - b0))

    def wall(self, a: Vec2, b: Vec2, h: float, t: Optional[float] = None, y0: Optional[float] = None,
             openings: Sequence[Opening] = (), role: str = "wall", batter: Optional[float] = None,
             probe: bool = True, collide: bool = True, inner_role: Optional[str] = None, ext: float = 0.0,
             floor_y: Optional[float] = None, _layer: Optional[str] = None,
             lean_ends: Tuple[bool, bool] = (False, False)) -> Dict[str, Any]:
        """A straight wall on the centre line a->b, from y0 (default: the ground, y = 0, so its foot meets the ground;
        openings' sills are then measured from self.y0, the slab top). `ext` lengthens both ends (corner overlap).
        floor_y: the floor openings are measured from when it differs from y0 (a ring wall standing on the ground round
        a raised platform). Returns {'d', 'n', 'len', 'mid', 'top', 'raised'}.
          - An opening whose head would reach the wall top: a window shrinks to fit (or is left out, with a warning); a
            door / gate / arch / hole keeps its height and the wall is raised locally over it (two piers and a lintel or
            arched head above the wall top; 'raised' lists (u0, u1, head top) of each).
          - Battered walls (batter > 0) keep their arched heads and frames on the leaning face, and their coursing
            horizontal (the leaning faces are solids with world-planar UVs).
          - A wall thicker than 0.9 m is built in three layers: the middle 0.9 m with the openings as given, the outer
            layers with doors / gates / arches splayed 0.25 m wider each side (towns' KratorKitWalkBoxes cut a door's
            portal only 0.45 m either side of its centre line; the splay keeps the rest of the reveal clear)."""
        t = self.style.wall_t if t is None else t
        batter = self.style.batter if batter is None else batter
        base = 0.0 if y0 is None else y0
        fl = floor_y if floor_y is not None else (self.y0 if y0 is None else y0)         # the floor openings are measured from
        top = fl + h if y0 is None else y0 + h
        if _layer is None and t > 0.9 + 1e-6 and any(op.kind in ("door", "gate", "arch", "hole") for op in openings):
            return self._thick_wall(a, b, h, t, y0, openings, role, batter, probe, collide, ext, floor_y)
        ax, az = a
        bx, bz = b
        dx, dz = bx - ax, bz - az
        L = math.hypot(dx, dz)
        assert L > 0.05, f"{self.key}: degenerate wall {a}->{b}"
        d = np.array([dx / L, 0.0, dz / L])
        n = np.array([-d[2], 0.0, d[0]])
        mid = np.array([(ax + bx) / 2, 0.0, (az + bz) / 2])
        L2 = L + 2 * ext
        yaw = _yaw_of(d[0], d[2])
        R = rot_y(yaw)
        st = self.style
        n_off = 0.0 if _layer is None else float(_layer.split(":")[1])     # a thick wall's layer: its centre line offset
        mid = mid + n * n_off

        def nout(y):                       # the (+n) face's offset from this wall's centre line at height y
            return t / 2 - batter * (y - base)

        ops = []
        for op in openings:
            kind = op.kind
            if kind == "window":
                w = op.w or st.window[0]
                hh = op.h or st.window[1]
                sill = op.sill or st.window[2]
                arch = op.arch if op.arch is not None else ("round" if st.window[3] else "flat")
            else:
                w = op.w or (st.door_w if kind != "gate" else max(2.2, st.door_w * 1.8))
                hh = op.h or (st.door_h if kind != "gate" else max(st.door_h, 2.6))
                sill = op.sill
                arch = op.arch if op.arch is not None else ("round" if st.arch_doors and kind != "hole" else "flat")
            u0, u1 = op.u - w / 2, op.u + w / 2
            assert u0 > -L2 / 2 + 0.05 and u1 < L2 / 2 - 0.05, f"{self.key}: opening {op} does not fit wall len {L2:.2f}"
            y_bot = fl + sill
            y_top = y_bot + hh
            raised = False
            if y_top > top - 0.05:
                if kind == "window":
                    hh = top - 0.15 - y_bot
                    if hh < 0.3:
                        print(f"  WARNING {self.key}: window at u={op.u:.2f} has no room under the wall top {top:.2f}: left out")
                        continue
                    y_top = y_bot + hh
                    arch = "flat"
                else:
                    raised = True          # the wall is raised locally over it (piers + head above the wall top)
            # an arched head rises ABOVE the opening's height (h = the springing line, the clear height at the jambs and
            # the door leaf's height); the rise shrinks to the wall left above it, and under 0.12 m the head goes flat
            rise = 0.0
            head = top
            if arch in ("round", "pointed"):
                full = w / 2 if arch == "round" else w * 0.62
                rise = full if raised else min(full, max(0.0, top - y_top - 0.15))
                if rise < 0.12:
                    rise, arch = 0.0, "flat"
            if raised:
                head = y_top + rise + 0.35
            ops.append(dict(op=op, u0=u0, u1=u1, yb=y_bot, yt=y_top + rise, arch=arch, rise=rise, w=w, h=hh,
                            raised=raised, head=head))
        ops.sort(key=lambda o: o["u0"])

        def P(u: float, y: float, nn: float = 0.0) -> np.ndarray:
            return mid + d * u + n * nn + np.array([0.0, y, 0.0])

        def block(u0: float, u1: float, ya: float, yb: float, rl: str = role, coll: bool = collide) -> None:
            u0, u1 = max(u0, -L2 / 2), min(u1, L2 / 2)
            if u1 - u0 < 1e-4 or yb - ya < 1e-4:
                return
            if batter <= 1e-6:
                c = P((u0 + u1) / 2, (ya + yb) / 2)
                self.box(rl, tuple(c), (u1 - u0, yb - ya, t), rot=R, collide=coll)
            else:
                # an end that turns a corner into a battered side wall leans back with that wall's face (lean_ends)
                ea = batter * (ya - base) if lean_ends[0] and u0 <= -L2 / 2 + 1e-6 else 0.0
                eb = batter * (yb - base) if lean_ends[0] and u0 <= -L2 / 2 + 1e-6 else 0.0
                fa = batter * (ya - base) if lean_ends[1] and u1 >= L2 / 2 - 1e-6 else 0.0
                fb = batter * (yb - base) if lean_ends[1] and u1 >= L2 / 2 - 1e-6 else 0.0
                self._wslab(rl, mid, d, n, [(u0 + ea, ya), (u1 - fa, ya), (u1 - fb, yb), (u0 + eb, yb)], -t / 2, nout)
                if coll:
                    tm = (t / 2 + (nout(ya) + nout(yb)) / 2) / 2
                    c = P((u0 + u1) / 2, (ya + yb) / 2, ((nout(ya) + nout(yb)) / 2 - t / 2) / 2)
                    self._collide_box(tuple(c), (u1 - u0, yb - ya, 2 * tm), R)

        cur = -L2 / 2
        piers = []
        raised_rec = []
        for o in ops:
            pw = 0.3 if o["raised"] else 0.0
            block(cur, o["u0"], base, top)
            piers.append((cur, o["u0"]))
            # below the sill
            block(o["u0"], o["u1"], base, o["yb"])
            htop = o["head"]
            if o["raised"]:
                # the raised gateway: piers either side from the wall top to the head, a coping slab over it
                block(o["u0"] - pw, o["u0"], top, htop)
                block(o["u1"], o["u1"] + pw, top, htop)
                raised_rec.append((o["u0"] - pw, o["u1"] + pw, htop))
            # above the head
            if o["rise"] > 1e-3:
                k = 8
                ys = o["yt"] - o["rise"]          # spring line
                cx = (o["u0"] + o["u1"]) / 2
                hw = (o["u1"] - o["u0"]) / 2

                def curve(u, o=o, ys=ys, cx=cx, hw=hw):
                    x = (u - cx) / hw
                    if o["arch"] == "round":
                        return ys + o["rise"] * math.sqrt(max(0.0, 1 - x * x))
                    # pointed (two-centred): circles of radius 'rad' centred at the opposite springing point offset
                    rad = (hw * hw + o["rise"] * o["rise"]) / (2 * hw)
                    xc = hw - rad if x >= 0 else -(hw - rad)
                    xx = abs((u - cx)) if x >= 0 else -abs(u - cx)
                    return ys + math.sqrt(max(0.0, rad * rad - (xx - xc) ** 2))
                # jambs up to the spring are open; head slices from the curve to the wall top (or the raised head)
                for i in range(k):
                    ua = o["u0"] + (o["u1"] - o["u0"]) * i / k
                    ub = o["u0"] + (o["u1"] - o["u0"]) * (i + 1) / k
                    ya_, yb_ = curve(ua), curve(ub)
                    poly = [(ua, ya_), (ub, yb_), (ub, htop), (ua, htop)]
                    if batter <= 1e-6:
                        org = mid - n * (t / 2)
                        self.prism(role, poly, tuple(org), tuple(d), (0, 1, 0), t if np.cross(d, [0, 1, 0]) @ n > 0 else -t)
                    else:
                        self._wslab(role, mid, d, n, poly, -t / 2, nout)
                if collide:
                    c = P(cx, (ys + o["rise"] * 0.7 + htop) / 2)
                    self._collide_box(tuple(c), (o["u1"] - o["u0"], max(0.05, htop - ys - o["rise"] * 0.7), t), R)
                if o["op"].frame and o["op"].kind != "hole" and _layer in (None, "mid:0"):
                    self._arch_ring(o, mid, d, n, t, curve, nout if batter > 1e-6 else None)
            else:
                block(o["u0"], o["u1"], o["yt"], htop)
            if o["op"].frame and o["op"].kind in ("door", "gate", "window", "arch") and _layer in (None, "mid:0"):
                self._opening_frame(o, mid, d, n, t, R, nout if batter > 1e-6 else None)
            cur = o["u1"]
        block(cur, L2 / 2, base, top)
        piers.append((cur, L2 / 2))
        if inner_role:
            pass  # interior render is drawn by rooms' wall_in lining when asked (kept simple: single material walls)
        # portals (a thick wall's outer layers record none)
        for o in ops if _layer in (None, "mid:0") else ():
            op = o["op"]
            if op.kind in ("door", "gate", "arch"):
                outn = n * (1 if op.out >= 0 else -1)
                c = P((o["u0"] + o["u1"]) / 2, o["yb"])
                yaw_p = math.atan2(outn[0], outn[2])
                rec = {
                    "id": f"{self.key}.d{self._door_id}", "pos": [round(float(c[0]), 4), round(float(c[1]), 4), round(float(c[2]), 4)],
                    "yaw": round(yaw_p, 6), "sign": 1, "w": round(o["w"], 4), "h": round(o["h"], 4),
                    "t": 0.07, "doorKind": "swing", "pair": bool(op.pair if op.pair is not None else o["w"] >= 1.75),
                    "style": op.style, "archway": op.kind == "arch", "explicit": True, "kind": "door",
                    "walkFrom": [round(float(v), 4) for v in (c + outn * op.approach)],
                    "walkTo": [round(float(v), 4) for v in (c - outn * op.inside)],
                }
                if op.locked:
                    rec["locked"] = True
                self.portals.append(rec)
                self._door_id += 1
            elif op.kind == "window":
                c = P((o["u0"] + o["u1"]) / 2, o["yb"])
                outn = n * (1 if op.out >= 0 else -1)
                self.portals.append({"id": f"{self.key}.w{len(self.portals)}", "kind": "window",
                                     "pos": [round(float(c[0]), 4), round(float(c[1]), 4), round(float(c[2]), 4)],
                                     "yaw": round(math.atan2(outn[0], outn[2]), 6), "w": round(o["w"], 4), "h": round(o["h"], 4)})
                if op.grille:
                    self._grille(o, mid, d, n, t, R)
                if op.shutters:
                    for s in (-1, 1):
                        cu = (o["u0"] if s < 0 else o["u1"]) + s * o["w"] / 4
                        ym = (o["yb"] + o["yt"]) / 2
                        if batter > 1e-6:           # flat on the leaning face
                            ua_, ub_ = cu - o["w"] / 4, cu + o["w"] / 4
                            ya_, yb_ = ym - (o["h"] - 0.05) / 2, ym + (o["h"] - 0.05) / 2
                            self._wslab("plank", mid, d, n, [(ua_, ya_), (ub_, ya_), (ub_, yb_), (ua_, yb_)],
                                        lambda y: nout(y) + 0.0125, lambda y: nout(y) + 0.0475)
                        else:
                            cc = P(cu, ym, nout(ym) + 0.03)
                            self.box("plank", tuple(cc), (o["w"] / 2, o["h"] - 0.05, 0.035), rot=R, collide=False)
        # wall probe: the longest solid pier
        if probe and piers and _layer in (None, "mid:0"):
            pu0, pu1 = max(piers, key=lambda p: p[1] - p[0])
            if pu1 - pu0 >= 1.4:
                c = P((pu0 + pu1) / 2, fl)
                self.wall_probes.append({"from": [round(float(v), 4) for v in (c + n * 2.2)],
                                         "to": [round(float(v), 4) for v in (c - n * 1.6)]})
        if _layer is None:
            self._walls.append({"mid": (float(mid[0]), float(mid[2])), "d": (float(d[0]), float(d[2])),
                                "n": (float(n[0]), float(n[2])), "len": L2, "t": t, "batter": batter, "base": base,
                                "top": top, "ops": [(o["u0"], o["u1"], o["yb"], max(o["yt"], o["head"] if o["raised"] else 0.0))
                                                    for o in ops]})
        return {"d": d, "n": n, "len": L2, "mid": mid, "top": top, "raised": raised_rec}

    def _thick_wall(self, a, b, h, t, y0, openings, role, batter, probe, collide, ext, floor_y) -> Dict[str, Any]:
        """wall() over 0.9 m thick: a 0.9 m middle layer with the openings as given, and two outer layers whose doors /
        gates / arches / holes are 0.5 m wider (a splayed reveal), so the voxel walk boxes keep the whole reveal clear."""
        tm = 0.9
        to = (t - tm) / 2
        L = math.hypot(b[0] - a[0], b[1] - a[1]) + 2 * ext
        wide = []
        st = self.style
        for op in openings:
            if op.kind in ("door", "gate", "arch", "hole"):
                w = op.w or (st.door_w if op.kind != "gate" else max(2.2, st.door_w * 1.8))
                room_ = 2 * min(op.u - w / 2 + L / 2, L / 2 - (op.u + w / 2)) - 0.12
                wide.append(dataclasses.replace(op, w=w + max(0.0, min(0.5, room_)), frame=False))
            else:
                wide.append(dataclasses.replace(op, frame=False))
        res = self.wall(a, b, h, tm, y0, openings, role, 0.0, probe, collide, None, ext, floor_y, _layer="mid:0")
        self.wall(a, b, h, to, y0, wide, role, batter, False, collide, None, ext, floor_y, _layer=f"out:{tm / 2 + to / 2}")
        self.wall(a, b, h, to, y0, wide, role, 0.0, False, collide, None, ext, floor_y, _layer=f"in:{-(tm / 2 + to / 2)}")
        base = 0.0 if y0 is None else y0
        top = res["top"]
        d, n, mid = res["d"], res["n"], res["mid"]
        self._walls.append({"mid": (float(mid[0]), float(mid[2])), "d": (float(d[0]), float(d[2])), "n": (float(n[0]), float(n[2])),
                            "len": res["len"], "t": t, "batter": batter, "base": base, "top": top,
                            "ops": [w_ for w_ in self._walls_ops_from(openings, L, top, floor_y, y0)]})
        return res

    def _walls_ops_from(self, openings, L, top, floor_y, y0):
        st = self.style
        fl = floor_y if floor_y is not None else (self.y0 if y0 is None else y0)
        for op in openings:
            if op.kind == "window":
                w, hh, sill = op.w or st.window[0], op.h or st.window[1], op.sill or st.window[2]
            else:
                w = op.w or (st.door_w if op.kind != "gate" else max(2.2, st.door_w * 1.8))
                hh, sill = op.h or (st.door_h if op.kind != "gate" else max(st.door_h, 2.6)), op.sill
            yield (op.u - w / 2, op.u + w / 2, fl + sill, min(top, fl + sill + hh + w / 2))

    def _wslab(self, role: str, mid, d, n, poly: Sequence[Vec2], n_in, n_out, collide: bool = False) -> None:
        """A slab of a wall between the face n_in (offset along n from the centre line `mid`, constant) and the face
        n_out(y) (offset at height y: a battered face), over the convex polygon `poly` of (u along d, y) points. A solid
        with world-planar UVs: coursed brick and stone stay horizontal on a leaning face."""
        up = np.array([0.0, 1.0, 0.0])
        k = len(poly)
        verts = [tuple(mid + d * u + up * y + n * float(n_in(y) if callable(n_in) else n_in)) for (u, y) in poly] + \
                [tuple(mid + d * u + up * y + n * float(n_out(y))) for (u, y) in poly]
        faces = [tuple(range(k)), tuple(range(k, 2 * k))] + [(i, (i + 1) % k, k + (i + 1) % k, k + i) for i in range(k)]
        self.solid(role, verts, faces)

    def _opening_frame(self, o, mid, d, n, t, R, nfn=None) -> None:
        """Jamb and lintel trim (timber for door/window, trim stone for arches) proud of both faces by 3 cm (of the
        leaning face too, on a battered wall)."""
        kind = o["op"].kind
        role = "trim" if kind in ("arch", "gate") or o["rise"] > 0 else "timber"
        fw = 0.10
        for side in (o["u0"] - fw / 2, o["u1"] + fw / 2):
            yb, yt = o["yb"], (o["yt"] - o["rise"]) if o["rise"] > 0 else o["yt"]
            if nfn is None:
                c = mid + d * side + np.array([0, (yb + yt) / 2, 0])
                self.box(role, tuple(c), (fw, yt - yb, t + 0.06), rot=R, collide=False)
            else:
                self._wslab(role, mid, d, n, [(side - fw / 2, yb), (side + fw / 2, yb), (side + fw / 2, yt), (side - fw / 2, yt)],
                            -t / 2 - 0.03, lambda y: nfn(y) + 0.03)
        if o["rise"] <= 0:
            if nfn is None:
                c = mid + d * ((o["u0"] + o["u1"]) / 2) + np.array([0, o["yt"] + fw / 2, 0])
                self.box(role, tuple(c), (o["u1"] - o["u0"] + 2 * fw, fw, t + 0.06), rot=R, collide=False)
            else:
                ua, ub = o["u0"] - fw, o["u1"] + fw
                self._wslab(role, mid, d, n, [(ua, o["yt"]), (ub, o["yt"]), (ub, o["yt"] + fw), (ua, o["yt"] + fw)],
                            -t / 2 - 0.03, lambda y: nfn(y) + 0.03)
        if kind == "window":
            if nfn is None:
                c = mid + d * ((o["u0"] + o["u1"]) / 2) + np.array([0, o["yb"] - 0.04, 0]) + n * 0.03
                self.box("trim", tuple(c), (o["u1"] - o["u0"] + 0.16, 0.08, t + 0.12), rot=R, collide=False)
            else:
                ua, ub = o["u0"] - 0.08, o["u1"] + 0.08
                self._wslab("trim", mid, d, n, [(ua, o["yb"] - 0.08), (ub, o["yb"] - 0.08), (ub, o["yb"]), (ua, o["yb"])],
                            -t / 2 - 0.03, lambda y: nfn(y) + 0.09)

    def _arch_ring(self, o, mid, d, n, t, curve, nfn=None) -> None:
        """An archivolt ring: k voussoir blocks following the intrados, proud 3 cm of both faces (of the leaning face
        too, on a battered wall)."""
        k = 9
        for i in range(k):
            ua = o["u0"] + (o["u1"] - o["u0"]) * i / k
            ub = o["u0"] + (o["u1"] - o["u0"]) * (i + 1) / k
            ya, yb = curve(ua), curve(ub)
            dirv = np.array([ub - ua, yb - ya])
            ln = np.linalg.norm(dirv)
            if ln < 1e-5:
                continue
            nrm2 = np.array([-dirv[1], dirv[0]]) / ln
            if (ya + yb) / 2 - (o["yt"] - o["rise"]) < 0:
                nrm2 = -nrm2
            # nrm2 points away from the opening (up/outward); voussoir band 0.16 deep from the intrados
            th = 0.16
            p0 = (ua, ya)
            p1 = (ub, yb)
            p2 = (ub + nrm2[0] * th, yb + nrm2[1] * th)
            p3 = (ua + nrm2[0] * th, ya + nrm2[1] * th)
            if nfn is None:
                org = mid - n * (t / 2 + 0.03)
                dep = t + 0.06
                sgn = 1 if float(np.cross(d, [0, 1, 0]) @ n) > 0 else -1
                self.prism("trim", [p0, p1, p2, p3], tuple(org), tuple(d), (0, 1, 0), dep * sgn)
            else:
                self._wslab("trim", mid, d, n, [p0, p1, p2, p3], -t / 2 - 0.03, lambda y: nfn(y) + 0.03)

    def _grille(self, o, mid, d, n, t, R) -> None:
        nb = max(2, int((o["u1"] - o["u0"]) / 0.13))
        yb, yt = o["yb"], o["yt"] - o["rise"]
        for i in range(1, nb):
            u = o["u0"] + (o["u1"] - o["u0"]) * i / nb
            c = mid + d * u + np.array([0, (yb + yt) / 2, 0])
            self.box("metal", tuple(c), (0.025, yt - yb, 0.025), rot=R, collide=False)
        for yy in (yb + (yt - yb) * 0.33, yb + (yt - yb) * 0.66):
            c = mid + d * ((o["u0"] + o["u1"]) / 2) + np.array([0, yy, 0])
            self.box("metal", tuple(c), (o["u1"] - o["u0"], 0.03, 0.012), rot=R, collide=False)

    def rect_walls(self, x0: float, z0: float, x1: float, z1: float, h: float, t: Optional[float] = None,
                   sides: Optional[Dict[str, Sequence[Opening]]] = None, role: str = "wall",
                   batter: Optional[float] = None, y0: Optional[float] = None, probe: bool = True,
                   skip: Sequence[str] = ()) -> None:
        """Four walls on the centre-line rectangle; front (+z) and back run the full outer width, left/right fit between.
        sides: openings per side (u measured from each wall's middle along its own run: front runs -x -> +x, right
        runs +z -> -z, back +x -> -x, left -z -> +z; for every side the wall's n is outward)."""
        t = self.style.wall_t if t is None else t
        sides = sides or {}
        # front/back ends lean back with a battered side wall's face (they stood proud of it at the top)
        le = (("left" not in skip, "right" not in skip), ("right" not in skip, "left" not in skip))
        if "front" not in skip:
            self.wall((x0, z1), (x1, z1), h, t, y0, sides.get("front", ()), role, batter, probe, ext=t / 2, lean_ends=le[0])
        if "back" not in skip:
            self.wall((x1, z0), (x0, z0), h, t, y0, sides.get("back", ()), role, batter, probe, ext=t / 2, lean_ends=le[1])
        if "right" not in skip:
            self.wall((x1, z1 - t / 2), (x1, z0 + t / 2), h, t, y0, sides.get("right", ()), role, batter, probe)
        if "left" not in skip:
            self.wall((x0, z0 + t / 2), (x0, z1 - t / 2), h, t, y0, sides.get("left", ()), role, batter, probe)

    def compound_wall(self, x0: float, z0: float, x1: float, z1: float, h: float = 2.6, t: Optional[float] = None,
                      gates: Optional[Dict[str, Sequence[Opening]]] = None, role: str = "wall", coping: bool = True,
                      skip: Sequence[str] = ()) -> None:
        """Courtyard/compound walls (four walls on y = 0 around the centre-line rectangle, front/back full width, sides
        between) with a coping course. Gates: Opening(kind='gate'); a gate taller than the wall raises the wall only
        over itself (piers and a head, coped), never the whole wall."""
        t = (self.style.wall_t * 0.8) if t is None else t
        gates = gates or {}
        runs = {"front": ((x0, z1), (x1, z1), t / 2), "back": ((x1, z0), (x0, z0), t / 2),
                "right": ((x1, z1 - t / 2), (x1, z0 + t / 2), 0.0), "left": ((x0, z0 + t / 2), (x0, z1 - t / 2), 0.0)}
        res = {}
        for side, (a, b, ex) in runs.items():
            if side in skip:
                continue
            res[side] = self.wall(a, b, h, t, 0.0, gates.get(side, ()), role, 0.0, True, ext=ex)
        if not coping:
            return
        # copings meet without overlapping: front/back run over the side copings' ends (+5 cm overhang either way),
        # the sides stop at the front/back copings' inner edges
        e = 0.05
        zs0 = z0 + t / 2 + (e if "back" not in skip else 0.0)
        zs1 = z1 - t / 2 - (e if "front" not in skip else 0.0)
        cop = {"front": ((x0 - t / 2 - e, z1), (x1 + t / 2 + e, z1)), "back": ((x1 + t / 2 + e, z0), (x0 - t / 2 - e, z0)),
               "right": ((x1, zs1), (x1, zs0)), "left": ((x0, zs0), (x0, zs1))}
        for side, W in res.items():
            a, b = cop[side]
            A = np.array([a[0], 0.0, a[1]])
            B = np.array([b[0], 0.0, b[1]])
            Lc = float(np.linalg.norm(B - A))
            dd = (B - A) / Lc
            gaps = []
            for (u0, u1, head) in W["raised"]:
                s0 = float((W["mid"] + W["d"] * u0 - A) @ dd)
                s1 = float((W["mid"] + W["d"] * u1 - A) @ dd)
                gaps.append((min(s0, s1), max(s0, s1)))
                c = W["mid"] + W["d"] * ((u0 + u1) / 2)
                self.box("trim", (float(c[0]), head + 0.06, float(c[2])), (abs(u1 - u0) + 0.1, 0.12, t + 0.1),
                         ry=_yaw_of(float(dd[0]), float(dd[2])), collide=False)
            cur = 0.0
            for (g0, g1) in sorted(gaps) + [(Lc, Lc)]:
                if g0 - cur > 0.02:
                    pa, pb = A + dd * cur, A + dd * g0
                    self._coping_run((float(pa[0]), float(pa[2])), (float(pb[0]), float(pb[2])), h, t)
                cur = max(cur, g1)

    def _coping_run(self, a, b, h, t, *_unused) -> None:
        L = math.hypot(b[0] - a[0], b[1] - a[1])
        yaw = _yaw_of((b[0] - a[0]) / L, (b[1] - a[1]) / L)
        self.box("trim", ((a[0] + b[0]) / 2, h + 0.06, (a[1] + b[1]) / 2), (L, 0.12, t + 0.1), ry=yaw, collide=False)

    def ring_wall(self, cx: float, cz: float, r: float, h: float, t: Optional[float] = None,
                  gaps: Sequence[Tuple[float, float, Opening]] = (), n: int = 24, role: str = "wall",
                  y0: float = 0.0, polygon: bool = False, a0: Optional[float] = None) -> None:
        """A round wall on centre-line radius r, standing on y0, its top at y0 + h. gaps: (angle (rad, 0 = +z, pi/2 = +x),
        width m, Opening) -- the opening is a door/arch/window cut as a straight panel across the gap (its sill measured
        from the piece's floor p.y0 when that is above y0: a ring round a raised platform).
        polygon=True: a true regular n-gon instead (an octagon with n=8): straight walls on the centre-line apothem r,
        mitred corner blocks, vertices at a0 + i * 2pi/n (default a0 = -pi/n: a side faces +z); each gap's opening is cut
        in the side its angle falls on. Use roof_cone(..., n=n, a0=a0) with the vertex radius r / cos(pi/n) over it."""
        t = self.style.wall_t if t is None else t
        fy = self.y0 if self.y0 > y0 else y0
        if polygon:
            self._poly_ring(cx, cz, r, h, t, gaps, n, role, y0, fy, -math.pi / n if a0 is None else a0)
            return
        ri, ro = r - t / 2, r + t / 2
        gaps = sorted(gaps, key=lambda g: g[0] % TAU)
        spans = []
        if not gaps:
            spans.append((0.0, TAU))
        else:
            hw = [(g[0] % TAU, (g[1] / 2 + 0.25) / r) for g in gaps]
            for i, (a, w) in enumerate(hw):
                a_next, w_next = hw[(i + 1) % len(hw)]
                s0 = a + w
                s1 = a_next - w_next + (TAU if i == len(hw) - 1 else 0.0)
                if s1 > s0:
                    spans.append((s0, s1))
        for s0, s1 in spans:
            k = max(2, int(math.ceil((s1 - s0) / (TAU / n))))
            self.lathe(role, [(ro, y0), (ro, y0 + h), (ri, y0 + h), (ri, y0), (ro, y0)], cx, 0.0, cz, n=k,
                       theta0=s0, theta1=s1, smooth=True)
            for th in (s0, s1):     # jamb end faces
                ca, sa = math.cos(th), math.sin(th)
                pts = [(cx + ri * sa, y0, cz + ri * ca), (cx + ro * sa, y0, cz + ro * ca),
                       (cx + ro * sa, y0 + h, cz + ro * ca), (cx + ri * sa, y0 + h, cz + ri * ca)]
                self.quad(role, pts)
            for i in range(k):
                a0 = s0 + (s1 - s0) * i / k
                a1 = s0 + (s1 - s0) * (i + 1) / k
                am = 0.5 * (a0 + a1)
                chord = 2 * ro * math.sin((a1 - a0) / 2)
                c = (cx + r * math.sin(am), y0 + h / 2, cz + r * math.cos(am))
                self._collide_box(c, (chord, h, t), rot_y(am - math.pi / 2 + math.pi / 2))
        for (ang, w, op) in gaps:
            # the straight panel across the gap, chord at radius r, its n outward
            a = ang % TAU
            half = (w / 2 + 0.25) / r
            pa = (cx + r * math.sin(a - half), cz + r * math.cos(a - half))
            pb = (cx + r * math.sin(a + half), cz + r * math.cos(a + half))
            # wall from pb -> pa has n pointing outward? n = (-dz, dx) of (pa - pb): check and swap
            dxx, dzz = pa[0] - pb[0], pa[1] - pb[1]
            nn = (-dzz, dxx)
            outv = (math.sin(a), math.cos(a))
            if nn[0] * outv[0] + nn[1] * outv[1] < 0:
                pa, pb = pb, pa
            opx = dataclasses.replace(op, u=0.0, w=op.w or w)
            self.wall(pb, pa, h, t, y0, [opx], role, 0.0, probe=False, ext=0.06, floor_y=fy)

    def _poly_ring(self, cx, cz, r, h, t, gaps, n, role, y0, fy, a0) -> None:
        th = TAU / n
        e = (t / 2) * math.tan(th / 2)                       # each side stops where the inner faces meet
        Rv = r / math.cos(th / 2)                            # centre-line vertex radius
        per_side: Dict[int, List[Opening]] = {}
        for (ang, w, op) in gaps:
            j = int(math.floor(((ang - a0) % TAU) / th))
            m = a0 + (j + 0.5) * th
            u = r * math.tan(((ang - m + math.pi) % TAU) - math.pi)
            per_side.setdefault(j, []).append(dataclasses.replace(op, u=u, w=op.w or w))
        for j in range(n):
            va, vb = a0 + j * th, a0 + (j + 1) * th
            pa = np.array([cx + Rv * math.sin(va), cz + Rv * math.cos(va)])
            pb = np.array([cx + Rv * math.sin(vb), cz + Rv * math.cos(vb)])
            dd = (pb - pa) / np.linalg.norm(pb - pa)
            self.wall(tuple(pa + dd * e), tuple(pb - dd * e), h, t, y0, per_side.get(j, ()), role, 0.0,
                      probe=not per_side.get(j), floor_y=fy)
            # the corner block at vertex b: centre-line vertex, the two sides' outer end corners, the outer vertex
            m_in = np.array([math.sin(vb), math.cos(vb)])
            nb_ = np.array([-dd[1], dd[0]])                  # side j's outward normal (n of wall a->b)
            dn = np.array([math.sin(vb + th / 2) - math.sin(vb - th / 2), math.cos(vb + th / 2) - math.cos(vb - th / 2)])
            d2 = np.array([math.cos(vb + th / 2), -math.sin(vb + th / 2)])   # next side's direction
            n2 = np.array([-d2[1], d2[0]])
            V = pb
            vi = V - m_in * (t / 2) / math.cos(th / 2)
            vo = V + m_in * (t / 2) / math.cos(th / 2)
            ca = pb - dd * e + nb_ * (t / 2)
            cb = V + d2 * e + n2 * (t / 2)
            _ = dn
            pts2 = [vi, ca, vo, cb]
            verts = [(q[0], y0, q[1]) for q in pts2] + [(q[0], y0 + h, q[1]) for q in pts2]
            self.solid(role, verts, [(0, 1, 2, 3), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)])
            self._collide_box((V[0], y0 + h / 2, V[1]), (t, h, t), rot_y(vb))

    # -- roofs ------------------------------------------------------------------------------------------------------
    def roof_flat(self, x0: float, z0: float, x1: float, z1: float, y: float, t: float = 0.25,
                  parapet: Optional[float] = None, role: str = "roof", parapet_role: str = "wall",
                  coping: bool = True, ceiling_role: Optional[str] = "wall_in", pt: Optional[float] = None,
                  parapet_sides: Sequence[str] = ("front", "back", "left", "right"), coping_role: str = "trim") -> None:
        """A flat roof slab on the wall tops (outer rectangle x0..x1, z0..z1 = the walls' OUTER faces), with parapet on
        `parapet_sides` (leave out a side that abuts a taller block) capped in `coping_role`."""
        parapet = self.style.parapet_h if parapet is None else parapet
        # over battered walls the slab sits on their leaning faces' tops (no slab lip standing proud of the batter)
        x0, z0, x1, z1 = self._battered_rect(x0, z0, x1, z1, y)
        cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
        self.box(role, (cx, y + t / 2 + 0.01, cz), (x1 - x0, t - 0.02, z1 - z0))
        if ceiling_role:
            self.box(ceiling_role, (cx, y + 0.005, cz), (x1 - x0 - 0.02, 0.01, z1 - z0 - 0.02), collide=False)
        if parapet > 0.05:
            pt = (pt or min(0.3, self.style.wall_t * 0.8))
            yb = y + t
            ps = set(parapet_sides)
            # front/back run full width; left/right fit between them (no coplanar corner faces)
            zl0 = z0 + (pt if "back" in ps else 0.0)
            zl1 = z1 - (pt if "front" in ps else 0.0)
            yc = yb + parapet + 0.05
            if "front" in ps:
                self.box(parapet_role, (cx, yb + parapet / 2, z1 - pt / 2), (x1 - x0, parapet, pt))
                if coping:
                    self.box(coping_role, (cx, yc, z1 - pt / 2), (x1 - x0 + 0.08, 0.1, pt + 0.08), collide=False)
            if "back" in ps:
                self.box(parapet_role, (cx, yb + parapet / 2, z0 + pt / 2), (x1 - x0, parapet, pt))
                if coping:
                    self.box(coping_role, (cx, yc, z0 + pt / 2), (x1 - x0 + 0.08, 0.1, pt + 0.08), collide=False)
            for side, xx in (("left", x0 + pt / 2), ("right", x1 - pt / 2)):
                if side in ps:
                    self.box(parapet_role, (xx, yb + parapet / 2, (zl0 + zl1) / 2), (pt, parapet, zl1 - zl0))
                    if coping:
                        self.box(coping_role, (xx, yc, (zl0 + zl1) / 2), (pt + 0.08, 0.1, zl1 - zl0 - 0.08), collide=False)

    def roof_gable(self, x0: float, z0: float, x1: float, z1: float, y: float, pitch: Optional[float] = None,
                   axis: str = "x", overhang: Optional[float] = None, t: float = 0.16, role: str = "roof",
                   gable_role: str = "wall", gable_t: Optional[float] = None, ridge_role: str = "trim",
                   ceiling_role: Optional[str] = "wall_in", fill: Tuple[bool, bool] = (True, True),
                   wall_t: Optional[float] = None) -> float:
        """Gable roof over the walls' OUTER rectangle (x0..x1, z0..z1), eave line at y on the outer faces, ridge along
        `axis`. Slabs rest on the wall's outer edge; gable-end triangles from the same planes (pitfalls s1, s31).
        Returns the ridge height."""
        pitch = math.radians(self.style.pitch_deg if pitch is None else pitch)
        oh = self.style.overhang if overhang is None else overhang
        gt = self.style.wall_t if gable_t is None else gable_t
        if axis == "x":
            span, length, c_span, c_len = (z1 - z0), (x1 - x0), (z0 + z1) / 2, (x0 + x1) / 2
        else:
            span, length, c_span, c_len = (x1 - x0), (z1 - z0), (x0 + x1) / 2, (z0 + z1) / 2
        half = span / 2
        yr = y + half * math.tan(pitch)
        Ls = (half + oh) / math.cos(pitch)
        for s in (-1, 1):
            # slab whose underside passes (c_span + s*half, y) and (c_span, yr); local x down-slope
            um = (half + oh) / 2                                     # horizontal mid of the underside
            ux = c_span + s * um
            uy = yr - um * math.tan(pitch)
            nrm_s = np.array([s * math.sin(pitch), math.cos(pitch)])   # (span-dir, y)
            cs = ux + nrm_s[0] * t / 2
            cy = uy + nrm_s[1] * t / 2
            if axis == "x":
                R = rot_x(s * pitch)                                    # local z tilts: +z side down for s=+1
                self.box(role, (c_len, cy, cs), (length + 2 * oh, t, Ls), rot=R)
                if ceiling_role:
                    self.box(ceiling_role, (c_len, uy - 0.006 * math.cos(pitch), ux - s * 0.006 * math.sin(pitch)),
                             (length - 0.04, 0.008, Ls - 0.02), rot=R, collide=False)
            else:
                R = rot_z(-s * pitch)
                self.box(role, (cs, cy, c_len), (Ls, t, length + 2 * oh), rot=R)
                if ceiling_role:
                    self.box(ceiling_role, (ux - s * 0.006 * math.sin(pitch), uy - 0.006 * math.cos(pitch), c_len),
                             (Ls - 0.02, 0.008, length - 0.04), rot=R, collide=False)
        # ridge cap
        if axis == "x":
            self.box(ridge_role, (c_len, yr + t / math.cos(pitch) + 0.02, c_span), (length + 2 * oh, 0.14, 0.26), collide=False)
        else:
            self.box(ridge_role, (c_span, yr + t / math.cos(pitch) + 0.02, c_len), (0.26, 0.14, length + 2 * oh), collide=False)
        # wall-top wedges under the eaves (no light between wall and slab), stopping at the gable walls
        self.eave_fill(x0, z0, x1, z1, y, math.tan(pitch), self.style.wall_t if wall_t is None else wall_t,
                       sides=("front", "back") if axis == "x" else ("left", "right"), role=gable_role,
                       trim_ends=gt if any(fill) else 0.0)
        # gable triangles in the end walls (wall centre plane = outer face - gt/2), 1 cm under the slab planes
        for k, end in enumerate((-1, 1)):
            if not fill[k]:
                continue
            e = c_len + end * (length / 2 - gt / 2)
            tri = [(-half + 0.01, y), (half - 0.01, y), (0.0, yr - 0.012)]
            if axis == "x":
                org = (e - gt / 2, 0.0, c_span)
                self.prism(gable_role, tri, org, (0, 0, 1), (0, 1, 0), -gt, collide=True)
            else:
                org = (c_span, 0.0, e - gt / 2)
                self.prism(gable_role, tri, org, (1, 0, 0), (0, 1, 0), gt, collide=True)
        return yr

    def roof_hip(self, x0: float, z0: float, x1: float, z1: float, y: float, pitch: Optional[float] = None,
                 overhang: Optional[float] = None, t: float = 0.16, role: str = "roof", ridge_role: str = "trim",
                 ceiling: bool = True, wall_t: Optional[float] = None, fill_role: str = "wall") -> float:
        """Hip roof over the walls' outer rectangle: ridge along the long side, hips at 45 degrees in plan (all four
        planes share one pitch). Each plane is a prism of thickness t over its underside polygon. Returns ridge y."""
        p = math.radians(self.style.pitch_deg if pitch is None else pitch)
        oh = self.style.overhang if overhang is None else overhang
        tp_ = math.tan(p)
        W, D = x1 - x0, z1 - z0
        cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
        swap = D > W
        if swap:
            W, D = D, W
        hd = D / 2
        yr = y + hd * tp_
        ye = y - oh * tp_
        ex, ez = W / 2 + oh, D / 2 + oh
        rl = (W - D) / 2

        def to_w(px, py, pz):
            return (cx + (pz if swap else px), py, cz + (px if swap else pz))
        planes = [
            [(-ex, ye, ez), (ex, ye, ez), (rl, yr, 0.0), (-rl, yr, 0.0)],
            [(ex, ye, -ez), (-ex, ye, -ez), (-rl, yr, 0.0), (rl, yr, 0.0)],
            [(ex, ye, ez), (ex, ye, -ez), (rl, yr, 0.0)],
            [(-ex, ye, -ez), (-ex, ye, ez), (-rl, yr, 0.0)],
        ]
        if rl < 1e-3:
            planes[0] = planes[0][:3]
            planes[1] = planes[1][:3]
        for pl in planes:
            pts = np.array([to_w(*q) for q in pl], np.float64)
            nrm = np.cross(pts[1] - pts[0], pts[2] - pts[0])
            nrm /= np.linalg.norm(nrm)
            if nrm[1] < 0:
                nrm = -nrm
            au = pts[1] - pts[0]
            au /= np.linalg.norm(au)
            av = np.cross(nrm, au)
            org = pts[0]
            poly = [(float((q - org) @ au), float((q - org) @ av)) for q in pts]
            self.prism(role, poly, tuple(org), tuple(au), tuple(av), t if np.cross(au, av) @ nrm > 0 else -t,
                       collide=False)
            if ceiling:
                self.prism("wall_in", poly, tuple(org - nrm * 0.012), tuple(au), tuple(av),
                           0.008 if np.cross(au, av) @ nrm > 0 else -0.008)
        self.eave_fill(x0, z0, x1, z1, y, tp_, self.style.wall_t if wall_t is None else wall_t, role=fill_role)
        # hip and ridge caps
        caps = [((-rl, yr, 0.0), (rl, yr, 0.0))] if rl > 1e-3 else []
        for sx in (-1, 1):
            for sz in (-1, 1):
                caps.append(((sx * ex, ye, sz * ez), (sx * rl, yr, 0.0)))
        for a, b in caps:
            pa, pb = np.array(to_w(*a)), np.array(to_w(*b))
            nup = np.array([0, t / math.cos(p) + 0.03, 0])
            self.tube(ridge_role, tuple(pa + nup), tuple(pb + nup), 0.09, n=6)
        # colliders: one oriented slab per plane (its bounding box in the plane's frame)
        for pl in planes:
            pts = np.array([to_w(*q) for q in pl], np.float64)
            nrm = np.cross(pts[1] - pts[0], pts[2] - pts[0])
            nrm /= np.linalg.norm(nrm)
            if nrm[1] < 0:
                nrm = -nrm
            au = (pts[1] - pts[0]) / np.linalg.norm(pts[1] - pts[0])
            av = np.cross(nrm, au)
            Rm = np.column_stack([au, av, nrm]).astype(np.float32)
            loc = (pts - pts[0]) @ Rm
            lo_, hi_ = loc.min(axis=0), loc.max(axis=0)
            c_l = 0.5 * (lo_ + hi_)
            c_l[2] = t / 2
            self._collide_box(tuple(pts[0] + Rm @ c_l), (float(hi_[0] - lo_[0]) * 0.8, float(hi_[1] - lo_[1]) * 0.8, t), Rm)
        return yr

    def roof_shed(self, x0: float, z0: float, x1: float, z1: float, y: float, pitch: Optional[float] = None,
                  high: str = "back", overhang: Optional[float] = None, t: float = 0.14, role: str = "roof",
                  fill_role: str = "wall", fill_t: Optional[float] = None, ceiling_role: Optional[str] = "wall_in",
                  high_fill: bool = True, oh_high: Optional[float] = None, side_fill: bool = True) -> float:
        """Single-pitch (lean-to) roof over the walls' outer rectangle: low eave at y on the `high` side's opposite wall,
        high side raised by span*tan(pitch); the two side walls get their sloped top fill (prisms) from the same plane."""
        p = math.radians(self.style.pitch_deg * 0.6 if pitch is None else pitch)
        oh = self.style.overhang if overhang is None else overhang
        ft = self.style.wall_t if fill_t is None else fill_t
        along_z = high in ("back", "front")
        span = (z1 - z0) if along_z else (x1 - x0)
        length = (x1 - x0) if along_z else (z1 - z0)
        ohh = oh if oh_high is None else oh_high
        rise = span * math.tan(p)
        L = (span + oh + ohh) / math.cos(p)
        sc = (span + ohh - oh) / 2                       # slab centre, measured from the low outer face toward high
        cy = y + sc * math.tan(p) + (t / 2) / math.cos(p)
        uy = y + (span / 2) * math.tan(p)                # underside at the span middle (for the ceiling lining)
        mx, mz = (x0 + x1) / 2, (z0 + z1) / 2
        if high == "back":       # high at -z: slab tilts with +z down -> rot_x(+p)
            R = rot_x(p)
            c = (mx, cy, z1 - sc)
            self.box(role, c, (length + 2 * oh, t, L), rot=R)
        elif high == "front":
            R = rot_x(-p)
            c = (mx, cy, z0 + sc)
            self.box(role, c, (length + 2 * oh, t, L), rot=R)
        elif high == "left":     # high at -x: +x down -> rot_z(-p)
            R = rot_z(-p)
            c = (x1 - sc, cy, mz)
            self.box(role, c, (L, t, length + 2 * oh), rot=R)
        else:
            R = rot_z(p)
            c = (x0 + sc, cy, mz)
            self.box(role, c, (L, t, length + 2 * oh), rot=R)
        if ceiling_role:
            cc = np.array([mx, uy, mz]) + R @ np.array([0, -0.006, 0])
            sz = (length - 0.04, 0.008, span / math.cos(p) - 0.04) if along_z else (span / math.cos(p) - 0.04, 0.008, length - 0.04)
            self.box(ceiling_role, tuple(cc), sz, rot=R, collide=False)
        low_side = {"back": "front", "front": "back", "left": "right", "right": "left"}[high]
        self.eave_fill(x0, z0, x1, z1, y, math.tan(p), ft, sides=(low_side,), role=fill_role,
                       trim_ends=ft if side_fill else 0.0)
        # the high wall's top course and the sloped fills of the two side walls (planes under the slab, 1 cm low)
        lo_end, hi_end = (z1, z0) if high == "back" else (z0, z1) if high == "front" else (x1, x0) if high == "left" else (x0, x1)
        _ = lo_end, hi_end
        if not side_fill:
            pass
        elif along_z:
            zs = [z1, z0] if high == "back" else [z0, z1]       # low side first
            for xs in (x0 + ft / 2, x1 - ft / 2):
                tri = [(zs[0], y), (zs[1], y), (zs[1], y + rise - 0.012)]
                self.prism(fill_role, [(q[0] * 1.0, q[1]) for q in tri], (xs - ft / 2, 0.0, 0.0), (0, 0, 1), (0, 1, 0), -ft,
                           collide=True)
            # high wall: a strip from y to y+rise between the side fills
            zh = zs[1] + (ft / 2 if zs[1] == z0 else -ft / 2)
            if high_fill:
                self.box(fill_role, ((x0 + x1) / 2, y + (rise - 0.012) / 2, zh), (x1 - x0 - 2 * ft, rise - 0.012, ft))
        else:
            xs_ = [x1, x0] if high == "left" else [x0, x1]
            for zz in (z0 + ft / 2, z1 - ft / 2):
                tri = [(xs_[0], y), (xs_[1], y), (xs_[1], y + rise - 0.012)]
                self.prism(fill_role, tri, (0.0, 0.0, zz - ft / 2), (1, 0, 0), (0, 1, 0), ft, collide=True)
            xh = xs_[1] + (ft / 2 if xs_[1] == x0 else -ft / 2)
            if high_fill:
                self.box(fill_role, (xh, y + (rise - 0.012) / 2, (z0 + z1) / 2), (ft, rise - 0.012, z1 - z0 - 2 * ft))
        return y + rise

    def roof_vault(self, x0: float, z0: float, x1: float, z1: float, y: float, axis: str = "x", t: float = 0.3,
                   role: str = "roof", inner_role: str = "wall_in", fill_role: str = "wall", n: int = 14,
                   end_t: Optional[float] = None) -> float:
        """Barrel vault over the walls' OUTER rectangle, axis along x or z, springing at y on the long walls; the
        tympana (half discs) close the two ends. Returns the crown height."""
        et = self.style.wall_t if end_t is None else end_t
        if axis == "x":
            span, a0, a1, c = (z1 - z0), x0, x1, (z0 + z1) / 2
        else:
            span, a0, a1, c = (x1 - x0), z0, z1, (x0 + x1) / 2
        ro = span / 2
        ri = ro - t
        prof = [(ro, a0), (ro, a1), (ri, a1), (ri, a0), (ro, a0)]
        if axis == "x":
            # lathe axis 'x': positions (a, r cos th, r sin th) -> y = r cos th, z = r sin th; th in [-pi/2, pi/2]
            self.mb.add_lathe(role, prof, n_seg=n, axis="x", smooth_radial=True, theta0=-math.pi / 2,
                              theta1=math.pi / 2, offset=(0.0, y, c))
        else:
            # axis 'z': positions (r cos th, r sin th, a): x = r cos, y = r sin, th in [0, pi]
            self.mb.add_lathe(role, prof, n_seg=n, axis="z", smooth_radial=True, theta0=0.0, theta1=math.pi,
                              offset=(c, y, 0.0))
        # tympana: half discs in the end walls, radius ri (inside the vault shell), et thick
        for end in (a0 + et / 2, a1 - et / 2):
            k = n
            poly = [(-ri + 0.005, 0.0)] + [(-ri * math.cos(math.pi * i / k), ri * math.sin(math.pi * i / k) - 0.005)
                                           for i in range(1, k)] + [(ri - 0.005, 0.0)]
            if axis == "x":
                self.prism(fill_role, poly, (end - et / 2, y, c), (0, 0, 1), (0, 1, 0), -et, collide=True)
            else:
                self.prism(fill_role, poly, (c, y, end - et / 2), (1, 0, 0), (0, 1, 0), et, collide=True)
        # colliders: slices of the shell
        for i in range(6):
            th0 = math.pi * i / 6
            th1 = math.pi * (i + 1) / 6
            tm = 0.5 * (th0 + th1)
            px, py = -ro * math.cos(tm) + 0.0, ro * math.sin(tm)
            chord = 2 * ro * math.sin((th1 - th0) / 2)
            if axis == "x":
                self._collide_box(((a0 + a1) / 2, y + py - t / 2 * math.sin(tm), c + px), (a1 - a0, t, chord), rot_x(-(tm - math.pi / 2)))
            else:
                self._collide_box((c + px, y + py - t / 2 * math.sin(tm), (a0 + a1) / 2), (chord, t, a1 - a0), rot_z(tm - math.pi / 2))
        _ = inner_role
        return y + ro

    def roof_dome(self, cx: float, cz: float, r: float, y: float, rise: Optional[float] = None, t: float = 0.22,
                  drum_h: float = 0.0, role: str = "roof", drum_role: str = "wall", n: int = 24, finial: bool = True,
                  inner_role: str = "wall_in") -> float:
        """A dome of outer radius r (rise = r for a hemisphere) on an optional drum, seated at y. Shell of thickness t
        (outer + inner surfaces + rim). Returns the crown height."""
        rise = r if rise is None else rise
        yb = y
        if drum_h > 0:
            self.lathe(drum_role, [(r, y), (r, y + drum_h), (r - t, y + drum_h), (r - t, y), (r, y)], cx, 0.0, cz, n=n)
            for k8 in range(8):                       # the drum as a ring of slabs (hollow: no box filling the inside)
                am = TAU * (k8 + 0.5) / 8
                self._collide_box((cx + (r - t / 2) * math.sin(am), y + drum_h / 2, cz + (r - t / 2) * math.cos(am)),
                                  (2 * r * math.sin(TAU / 16) + 0.02, drum_h, t), rot_y(am))
            yb = y + drum_h
        k = 8
        outer = [(r * math.cos(0.5 * math.pi * i / k), yb + rise * math.sin(0.5 * math.pi * i / k)) for i in range(k + 1)]
        ri = r - t
        rri = max(0.1, rise - t)
        inner = [(ri * math.cos(0.5 * math.pi * i / k), yb + rri * math.sin(0.5 * math.pi * i / k)) for i in range(k, -1, -1)]
        self.lathe(role, outer, cx, 0.0, cz, n=n)
        self.lathe(inner_role, inner, cx, 0.0, cz, n=n)
        self.lathe("trim", [(ri, yb), (r + 0.06, yb), (r + 0.06, yb + 0.1), (ri, yb + 0.1)], cx, 0.0, cz, n=n)
        top = yb + rise
        if finial:
            self.cyl("bronze", cx, top - 0.05, cz, 0.06, 0.7, r_top=0.01, n=8, collide=False)
            self.sphere("bronze", (cx, top + 0.25, cz), 0.12, n=8)
        # the shell as oriented slabs (8 around x 3 up): the dome stays hollow for the walker and the towns' colliders
        rm = r - t / 2
        for j3 in range(3):
            e0, e1 = 0.5 * math.pi * j3 / 3, 0.5 * math.pi * (j3 + 1) / 3
            em = 0.5 * (e0 + e1)
            ring_r = rm * math.cos(em)
            yc = yb + (rise - t / 2) * math.sin(em)
            # the slab's slope in the (radial, up) plane follows the ellipse's tangent
            tr = np.array([-rm * math.sin(em), (rise - t / 2) * math.cos(em)])
            el_len = float(np.linalg.norm(tr)) * (e1 - e0)
            tilt = math.atan2(tr[1], -tr[0])          # angle of the tangent from horizontal (outward)
            for k8 in range(8):
                am = TAU * (k8 + 0.5) / 8
                chord = 2 * max(ring_r, 0.1) * math.sin(TAU / 16) + 0.02
                # local x round the ring, local z along the meridian (rot_x(tilt) turns +z onto the tangent), y = across
                self._collide_box((cx + ring_r * math.sin(am), yc, cz + ring_r * math.cos(am)), (chord, t, el_len),
                                  rot_y(am) @ rot_x(tilt))
        return top

    def roof_cone(self, cx: float, cz: float, r: float, y: float, h: float, overhang: float = 0.6,
                  role: str = "roof", t: float = 0.2, n: int = 20, inner_role: Optional[str] = "timber",
                  finial: bool = True, a0: float = 0.0) -> float:
        """A conical roof on a round wall of outer radius r at y, apex at y+h, eave overhang. role: the culture's 'roof'
        by default (pass role='thatch' for thatch); a0: the angle of the first of the n facets' edges (match a
        polygon ring_wall: n = its sides, a0 = its a0, r = its outer vertex radius)."""
        slope = h / r
        re = r + overhang
        ye = y - overhang * slope
        self.lathe(role, [(re, ye), (re, ye + t * 0.6), (0.0, y + h + t)], cx, 0.0, cz, n=n, theta0=a0, theta1=a0 + TAU)
        if inner_role:
            self.lathe(inner_role, [(0.0, y + h - 0.02), (r - 0.02, y - 0.02)], cx, 0.0, cz, n=n, theta0=a0, theta1=a0 + TAU)
        if finial:
            self.cyl("timber", cx, y + h + t - 0.1, cz, 0.06, 0.6, r_top=0.03, n=6, collide=False)
        self._collide_box((cx, y + h * 0.35, cz), (r * 1.3, h * 0.7, r * 1.3), None)
        return y + h + t

    # -- architecture -----------------------------------------------------------------------------------------------
    def _face_walls(self, side: str, x0: float, z0: float, x1: float, z1: float) -> List[Dict[str, Any]]:
        """The recorded walls whose outer face lies on a side of the outer rectangle (front = +z face at z1 ...)."""
        sn = {"front": (0.0, 1.0), "back": (0.0, -1.0), "left": (-1.0, 0.0), "right": (1.0, 0.0)}[side]
        fc = {"front": z1, "back": -z0, "left": -x0, "right": x1}[side]
        lo, hi = (x0, x1) if side in ("front", "back") else (z0, z1)
        out = []
        for W in self._walls:
            if W["n"][0] * sn[0] + W["n"][1] * sn[1] < 0.99:
                continue
            face = (W["mid"][0] + W["n"][0] * W["t"] / 2) * sn[0] + (W["mid"][1] + W["n"][1] * W["t"] / 2) * sn[1]
            if abs(face - fc) > 0.06:
                continue
            ax_ = 0 if side in ("front", "back") else 1
            e0 = W["mid"][ax_] - abs(W["d"][ax_]) * W["len"] / 2
            e1 = W["mid"][ax_] + abs(W["d"][ax_]) * W["len"] / 2
            if e1 > lo + 0.05 and e0 < hi - 0.05:
                out.append(W)
        return out

    def _inset_fn(self, side: str, x0: float, z0: float, x1: float, z1: float, y: float):
        """How far a battered face on that side leans in at height y (0 where the walls there stand plumb)."""
        for W in self._face_walls(side, x0, z0, x1, z1):
            if W["batter"] > 1e-6 and W["base"] - 0.05 <= y <= W["top"] + 0.6:
                b_, base_ = W["batter"], W["base"]
                return lambda yy: max(0.0, b_ * (yy - base_))
        return lambda yy: 0.0

    def _battered_rect(self, x0: float, z0: float, x1: float, z1: float, y: float) -> Tuple[float, float, float, float]:
        """The outer rectangle at height y over battered walls (each side moved in by its own face's lean)."""
        return (x0 + self._inset_fn("left", x0, z0, x1, z1, y)(y), z0 + self._inset_fn("back", x0, z0, x1, z1, y)(y),
                x1 - self._inset_fn("right", x0, z0, x1, z1, y)(y), z1 - self._inset_fn("front", x0, z0, x1, z1, y)(y))

    def _face_slab(self, role: str, side: str, x0: float, z0: float, x1: float, z1: float, ya: float, yb: float,
                   proj: float, inset, s_lo=None, s_hi=None, ext: float = 0.0) -> None:
        """A course on one side of the outer rectangle between ya and yb, `proj` proud of the face, following the face's
        lean (inset(y)); along the run from s_lo to s_hi (default: the whole side; front/back also `ext` past the corners
        to cover the side courses' ends; left/right fit between)."""
        V = []
        for y in (ya, yb):
            i_ = inset(y)
            if side in ("front", "back"):
                lo = (x0 + i_ - ext) if s_lo is None else s_lo
                hi = (x1 - i_ + ext) if s_hi is None else s_hi
                f = (z1 - i_) if side == "front" else (z0 + i_)
                f2 = f + proj if side == "front" else f - proj
                for s_ in (lo, hi):
                    for k in (f, f2):
                        V.append((s_, y, k))
            else:
                lo = (z0 + i_) if s_lo is None else s_lo
                hi = (z1 - i_) if s_hi is None else s_hi
                f = (x0 + i_) if side == "left" else (x1 - i_)
                f2 = f - proj if side == "left" else f + proj
                for s_ in (lo, hi):
                    for k in (f, f2):
                        V.append((k, y, s_))
        if abs(V[2][0] - V[0][0]) + abs(V[2][2] - V[0][2]) < 1e-3:
            return
        self.solid(role, V, [(0, 1, 3, 2), (4, 5, 7, 6), (0, 1, 5, 4), (2, 3, 7, 6), (0, 2, 6, 4), (1, 3, 7, 5)])

    def cornice(self, x0: float, z0: float, x1: float, z1: float, y: float, h: float = 0.22, proj: float = 0.12,
                role: str = "trim") -> None:
        """A projecting cornice course around the outer rectangle at height y (two stepped courses); on battered walls it
        follows each face's lean."""
        for k, (hh, pj) in enumerate(((h * 0.45, proj * 0.5), (h * 0.55, proj))):
            yy = y + (0 if k == 0 else h * 0.45)
            for side in ("front", "back", "left", "right"):
                ins = self._inset_fn(side, x0, z0, x1, z1, yy)
                self._face_slab(role, side, x0, z0, x1, z1, yy, yy + hh, pj, ins, ext=pj)

    def band(self, x0: float, z0: float, x1: float, z1: float, y: float, h: float = 0.3, proj: float = 0.02,
             role: str = "band", sides: Sequence[str] = ("front", "back", "left", "right")) -> None:
        """A flat ornament band (paint/fret/mosaic) 2 cm proud of the outer faces between y and y+h. It follows a
        battered face's lean, and it breaks around the openings (and their frames / arch heads) it would cross on the
        walls recorded on that face."""
        for side in ("front", "back", "left", "right"):
            if side not in sides:
                continue
            walls = self._face_walls(side, x0, z0, x1, z1)
            ins = self._inset_fn(side, x0, z0, x1, z1, y)
            ax_ = 0 if side in ("front", "back") else 1
            gaps = []
            for W in walls:
                for (u0, u1, yb_, yt_) in W["ops"]:
                    if yt_ + 0.2 <= y or yb_ - 0.12 >= y + h:
                        continue
                    a_ = W["mid"][ax_] + W["d"][ax_] * u0
                    b_ = W["mid"][ax_] + W["d"][ax_] * u1
                    gaps.append((min(a_, b_) - 0.14, max(a_, b_) + 0.14))
            if not gaps:
                self._face_slab(role, side, x0, z0, x1, z1, y, y + h, proj, ins, ext=proj)
                continue
            # the run's ends at the band's mid height (a battered run is shorter higher up)
            i_m = ins(y + h / 2)
            if ax_ == 0:
                run0, run1 = x0 + i_m - proj, x1 - i_m + proj
            else:
                run0, run1 = z0 + i_m, z1 - i_m
            cur = run0
            for (g0, g1) in sorted(gaps) + [(run1, run1)]:
                if g0 - cur > 0.05:
                    self._face_slab(role, side, x0, z0, x1, z1, y, y + h, proj, ins,
                                    s_lo=None if cur == run0 else cur, s_hi=None if g0 >= run1 else g0, ext=proj)
                cur = max(cur, g1)

    def merlons(self, x0: float, z0: float, x1: float, z1: float, y: float, h: float = 0.45, w: float = 0.45,
                gap: float = 0.4, t: float = 0.3, role: str = "wall") -> None:
        """Crenellation merlons along the outer rectangle's top (on a parapet's top at y)."""
        for (a, b) in (((x0, z1 - t / 2), (x1, z1 - t / 2)), ((x0, z0 + t / 2), (x1, z0 + t / 2)),
                       ((x0 + t / 2, z0 + t), (x0 + t / 2, z1 - t)), ((x1 - t / 2, z0 + t), (x1 - t / 2, z1 - t))):
            L = math.hypot(b[0] - a[0], b[1] - a[1])
            nm = max(1, int((L + gap) / (w + gap)))
            yaw = _yaw_of((b[0] - a[0]) / L, (b[1] - a[1]) / L)
            for i in range(nm):
                f = (i + 0.5) / nm
                self.box(role, (a[0] + (b[0] - a[0]) * f, y + h / 2, a[1] + (b[1] - a[1]) * f), (w, h, t), ry=yaw,
                         collide=False)

    def pillar(self, x: float, z: float, h: float, r: float = 0.18, y0: Optional[float] = None, role: str = "trim",
               square: bool = False, base: bool = True, capital: bool = True) -> None:
        """A column (round, or square pier) with base and capital blocks, standing on y0 (default self.y0)."""
        y0 = self.y0 if y0 is None else y0
        bh = 0.18 if base else 0.0
        ch = 0.2 if capital else 0.0
        if base:
            self.box(role, (x, y0 + bh / 2, z), (r * 2.6, bh, r * 2.6), chamfer=True)
        if square:
            self.box(role, (x, y0 + bh + (h - bh - ch) / 2, z), (2 * r, h - bh - ch, 2 * r))
        else:
            self.cyl(role, x, y0 + bh, z, r, h - bh - ch, r_top=r * 0.9, n=12)
        if capital:
            self.box(role, (x, y0 + h - ch / 2, z), (r * 2.7, ch, r * 2.7), chamfer=True, collide=False)

    def post(self, x: float, z: float, h: float, s: float = 0.16, y0: Optional[float] = None, role: str = "timber") -> None:
        y0 = self.y0 if y0 is None else y0
        self.box(role, (x, y0 + h / 2, z), (s, h, s))

    def colonnade(self, pts: Sequence[Vec2], h: float, r: float = 0.18, y0: Optional[float] = None,
                  role: str = "trim", beam_role: Optional[str] = "trim", beam_h: float = 0.35,
                  square: bool = False) -> None:
        """Columns at the points and an entablature beam joining consecutive columns. Beams butt at the inner columns
        on a joint block a little larger than the beams (no two beams overlapping coplanar over a column: no z-fight);
        the end beams run on past the end columns."""
        y0 = self.y0 if y0 is None else y0
        for (x, z) in pts:
            self.pillar(x, z, h, r, y0, role, square)
        if beam_role:
            bw = r * 2.7
            m = len(pts)
            for i, (a, b) in enumerate(zip(pts[:-1], pts[1:])):
                L = math.hypot(b[0] - a[0], b[1] - a[1])
                dx, dz = (b[0] - a[0]) / L, (b[1] - a[1]) / L
                yaw = _yaw_of(dx, dz)
                s0 = -bw / 2 if i == 0 else bw / 2              # run past an end column; stop at an inner joint block
                s1 = L + bw / 2 if i == m - 2 else L - bw / 2
                if s1 - s0 < 0.02:
                    continue
                c = (a[0] + dx * (s0 + s1) / 2, y0 + h + beam_h / 2, a[1] + dz * (s0 + s1) / 2)
                self.box(beam_role, c, (s1 - s0, beam_h, bw), ry=yaw)
            for i in range(1, m - 1):
                a, b = pts[i - 1], pts[i]
                L = math.hypot(b[0] - a[0], b[1] - a[1])
                yaw = _yaw_of((b[0] - a[0]) / L, (b[1] - a[1]) / L)
                self.box(beam_role, (pts[i][0], y0 + h + (beam_h + 0.02) / 2 - 0.005, pts[i][1]), (bw + 0.03, beam_h + 0.02, bw + 0.03),
                         ry=yaw)

    def arcade(self, a: Vec2, b: Vec2, n: int, h: float, t: float = 0.45, pier_w: float = 0.55,
               y0: Optional[float] = None, role: str = "wall", arch: str = "round") -> None:
        """An arcade wall a->b with n equal arched bays (open archways; every bay a walkable portal)."""
        L = math.hypot(b[0] - a[0], b[1] - a[1])
        bay = (L - pier_w) / n
        w = bay - pier_w
        ops = [Opening(-L / 2 + pier_w + bay * i + w / 2, w=w, h=h * 0.8, kind="arch", arch=arch, inside=1.4) for i in range(n)]
        self.wall(a, b, h, t, y0, ops, role, batter=0.0, probe=False)

    def palisade(self, a: Vec2, b: Vec2, h: float = 3.2, r: float = 0.13, gates: Sequence[Opening] = (),
                 role: str = "timber", y0: float = 0.0, rails: bool = True, pointed: bool = True) -> None:
        """A stockade of upright pointed logs from a to b (outward n = right of a->b, as for wall()), standing on y0,
        with inner rails; gates (Opening kind 'gate', u from the middle) get two gate posts, a lintel log and a
        swinging gate portal. One box collider per solid run."""
        L = math.hypot(b[0] - a[0], b[1] - a[1])
        d = np.array([(b[0] - a[0]) / L, 0.0, (b[1] - a[1]) / L])
        n = np.array([-d[2], 0.0, d[0]])
        mid = np.array([(a[0] + b[0]) / 2, y0, (a[1] + b[1]) / 2])
        yaw = _yaw_of(d[0], d[2])
        cuts = []
        for op in gates:
            w = op.w or max(2.2, self.style.door_w * 1.8)
            gh = op.h or max(self.style.door_h, 2.6)
            cuts.append((op.u - w / 2, op.u + w / 2, op, w, gh))
        cuts.sort(key=lambda c: c[0])
        runs, cur = [], -L / 2
        for (u0, u1, op, w, gh) in cuts:
            runs.append((cur, u0))
            cur = u1
        runs.append((cur, L / 2))
        for (u0, u1) in runs:
            if u1 - u0 < 0.05:
                continue
            k = max(1, int(round((u1 - u0) / (2 * r))))
            for i in range(k):
                u = u0 + (u1 - u0) * (i + 0.5) / k
                c = mid + d * u
                hh = h * (0.96 + 0.08 * ((i * 37) % 7) / 7.0)
                self.cyl(role, c[0], y0, c[2], r, hh - (0.35 if pointed else 0.0), n=6, collide=False, caps=not pointed)
                if pointed:
                    self.cyl(role, c[0], y0 + hh - 0.35, c[2], r, 0.35, r_top=0.0, n=6, collide=False, caps=False)
            if rails:
                for yy in (0.6, h - 0.7):
                    pa = mid + d * u0 - n * (r + 0.05)
                    pb = mid + d * u1 - n * (r + 0.05)
                    self.tube(role, (pa[0], y0 + yy, pa[2]), (pb[0], y0 + yy, pb[2]), 0.07, n=6)
            cc = mid + d * ((u0 + u1) / 2) + np.array([0, h / 2, 0])
            self._collide_box(tuple(cc), (u1 - u0, h, 2 * r), rot_y(yaw))
        for (u0, u1, op, w, gh) in cuts:
            for su in (u0 - 0.16, u1 + 0.16):
                c = mid + d * su
                self.cyl(role, c[0], y0, c[2], 0.17, gh + 0.6, n=8)
            c = mid + d * ((u0 + u1) / 2)
            self.mb.add_cylinder(role, 0.15, 0.15, w + 0.8, n_seg=8, center=(c[0], y0 + gh + 0.17, c[2]), rot=rot_y(yaw) @ rot_z(math.pi / 2))
            outn = n * (1 if op.out >= 0 else -1)
            self.portals.append({
                "id": f"{self.key}.d{self._door_id}", "pos": [round(float(c[0]), 4), round(float(y0), 4), round(float(c[2]), 4)],
                "yaw": round(math.atan2(outn[0], outn[2]), 6), "sign": 1, "w": round(w, 4), "h": round(gh, 4), "t": 0.09,
                "doorKind": "swing", "pair": bool(op.pair if op.pair is not None else w >= 1.75), "style": op.style or "banded",
                "archway": False, "explicit": True, "kind": "door",
                "walkFrom": [round(float(v), 4) for v in (c + outn * op.approach)],
                "walkTo": [round(float(v), 4) for v in (c - outn * op.inside)]})
            self._door_id += 1

    def balustrade(self, a: Vec2, b: Vec2, y: float, h: float = 0.95, role: str = "timber", spacing: float = 0.14,
                   rail: float = 0.08) -> None:
        """A rail with balusters between a and b, standing on y."""
        L = math.hypot(b[0] - a[0], b[1] - a[1])
        yaw = _yaw_of((b[0] - a[0]) / L, (b[1] - a[1]) / L)
        self.box(role, ((a[0] + b[0]) / 2, y + h - rail / 2, (a[1] + b[1]) / 2), (L, rail, rail * 1.2), ry=yaw)
        self.box(role, ((a[0] + b[0]) / 2, y + 0.06, (a[1] + b[1]) / 2), (L, 0.08, rail * 1.2), ry=yaw, collide=False)
        nb = max(2, int(L / spacing))
        for i in range(nb + 1):
            f = i / nb
            self.box(role, (a[0] + (b[0] - a[0]) * f, y + h / 2, a[1] + (b[1] - a[1]) * f), (0.04, h - 0.1, 0.04), ry=yaw,
                     collide=False)

    def gallery(self, a: Vec2, b: Vec2, y: float, depth: float = 1.1, role: str = "plank", bracket_role: str = "timber",
                rail_role: str = "timber") -> None:
        """A balcony gallery along the wall line a->b (n of the wall = outward), deck top at y, on brackets, with a
        balustrade on the outer edge."""
        L = math.hypot(b[0] - a[0], b[1] - a[1])
        d = ((b[0] - a[0]) / L, (b[1] - a[1]) / L)
        n = (-d[1], d[0])
        yaw = _yaw_of(*d)
        c = ((a[0] + b[0]) / 2 + n[0] * depth / 2, (a[1] + b[1]) / 2 + n[1] * depth / 2)
        self.box(role, (c[0], y - 0.06, c[1]), (L, 0.12, depth), ry=yaw)
        nbk = max(2, int(L / 1.6) + 1)
        for i in range(nbk):
            f = (i + 0.5) / nbk
            px, pz = a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f
            p0 = (px + n[0] * 0.05, y - 0.9, pz + n[1] * 0.05)
            p1 = (px + n[0] * depth * 0.85, y - 0.14, pz + n[1] * depth * 0.85)
            self.tube(bracket_role, p0, p1, 0.06, n=6)
        self.balustrade((a[0] + n[0] * (depth - 0.05), a[1] + n[1] * (depth - 0.05)),
                        (b[0] + n[0] * (depth - 0.05), b[1] + n[1] * (depth - 0.05)), y, role=rail_role)

    def stairs(self, x: float, z: float, direction: str, w: float, y0: float, y1: float, role: str = "plank",
               tread: float = 0.28, max_rise: float = 0.19, stringer_role: Optional[str] = "timber",
               solid: bool = True) -> Dict[str, Any]:
        """A straight flight from (x, z) (the foot, centre of the bottom step's nosing line) in direction '+x'|'-x'|
        '+z'|'-z', rising y0 -> y1. Solid stacked treads (walkable colliders). Returns {'hole': (x0,z0,x1,z1) the
        well to cut in the upper floor, 'top': (x, z) the landing point, 'run': length}."""
        nstep = max(1, int(math.ceil((y1 - y0) / max_rise)))
        rise = (y1 - y0) / nstep
        dv = {"+x": (1, 0), "-x": (-1, 0), "+z": (0, 1), "-z": (0, -1)}[direction]
        c0 = len(self.colliders)
        self.stairs_rec.append({"foot": (x, y0, z), "dv": dv, "w": w, "y1": y1, "run": nstep * tread, "tread": tread,
                                "rise": rise, "cols": [c0, None]})
        for k in range(nstep):
            s0, s1 = k * tread, (k + 1) * tread
            top = y0 + (k + 1) * rise
            cx = x + dv[0] * (s0 + s1) / 2
            cz = z + dv[1] * (s0 + s1) / 2
            sx = tread if dv[0] else w
            sz = tread if dv[1] else w
            if solid:
                self.box(role, (cx, (y0 + top) / 2, cz), (sx, top - y0, sz))
            else:
                self.box(role, (cx, top - 0.025, cz), (sx, 0.05, sz))
        run = nstep * tread
        if stringer_role and not solid:
            for s in (-1, 1):
                off = (dv[1] * s * (w / 2 + 0.03), dv[0] * s * (w / 2 + 0.03))
                p0 = (x + off[0], y0 + 0.1, z + off[1])
                p1 = (x + dv[0] * run + off[0], y1, z + dv[1] * run + off[1])
                self.tube(stringer_role, p0, p1, 0.05, n=6)
        self.stairs_rec[-1]["cols"][1] = len(self.colliders)
        ex, ez = x + dv[0] * run, z + dv[1] * run
        xs = sorted([x, ex])
        zs = sorted([z, ez])
        # the well: 0.3 m wider than the flight each side and 0.3 m back over its foot (0.05 at the head), so a walker
        # (r 0.36, 1.74 m) on the flight clears the floor's edges even in a town's walk boxes (the mesh voxelized in
        # 0.25 m cells: an edge can stand 0.25 m nearer than drawn)
        ms, mf, mh = 0.3, 0.3, 0.05
        if dv[0]:
            hole = (xs[0] - (mf if dv[0] > 0 else mh), z - w / 2 - ms, xs[1] + (mh if dv[0] > 0 else mf), z + w / 2 + ms)
        else:
            hole = (x - w / 2 - ms, zs[0] - (mf if dv[1] > 0 else mh), x + w / 2 + ms, zs[1] + (mh if dv[1] > 0 else mf))
        return {"hole": hole, "top": (ex, ez), "run": run, "steps": nstep, "rise": rise}

    def ladder(self, x: float, z: float, y0: float, y1: float, ry: float = 0.0, w: float = 0.5,
               role: str = "timber") -> None:
        R = rot_y(ry)
        for s in (-1, 1):
            o = R @ np.array([s * w / 2, 0, 0])
            self.tube(role, (x + o[0], y0, z + o[2]), (x + o[0], y1, z + o[2]), 0.035, n=6)
        k = max(2, int((y1 - y0) / 0.3))
        for i in range(1, k):
            yy = y0 + (y1 - y0) * i / k
            self.box(role, (x, yy, z), (w, 0.04, 0.04), ry=ry, collide=False)

    # -- fitted interiors -------------------------------------------------------------------------------------------
    def _y(self, y: Optional[float], x: Optional[float] = None, z: Optional[float] = None) -> float:
        """A fitting's floor when the builder gives no y: the `with p.level(y)` floor if one is open; else the top of
        the slab / deck the piece recorded under (x, z) (ground_slab, deck); else the floor of the lowest room recorded
        over (x, z); else the ground (y = 0) when the piece has slabs but none under (x, z) (a yard beside the house);
        else p.y0 (a piece that set its floor by hand)."""
        if y is not None:
            return y
        if self._level is not None:
            return self._level
        if x is None or z is None:
            return self.y0
        e = 1e-3
        tops = [g[4] for g in self._grounds if g[0] - e <= x <= g[2] + e and g[1] - e <= z <= g[3] + e]
        if tops:
            return max(tops)
        fl = [r["box"][1] for r in self.rooms if r["box"][0] - e <= x <= r["box"][3] + e and r["box"][2] - e <= z <= r["box"][5] + e]
        if fl:
            return min(fl)
        return 0.0 if self._grounds else self.y0

    @contextlib.contextmanager
    def level(self, y: float):
        """`with p.level(shell.floors[1]): p.bed(...); p.chest(...)` -- every fitting drawn inside without its own y stands
        on that floor (an upper storey, a loft, a gallery)."""
        prev = self._level
        self._level = float(y)
        try:
            yield
        finally:
            self._level = prev

    def cell_front(self, a: Vec2, b: Vec2, h: float, gate_u: float = 0.0, gate_w: float = 1.0, y: Optional[float] = None,
                   role: str = "metal", frame_role: str = "metal", bar: float = 0.035, pitch: float = 0.13,
                   locked: bool = True, cell: str = "") -> None:
        """A barred cell front from a to b (rails top/bottom/middle, square bars every `pitch`), with a barred gate
        (closed, hinge pins and a lock box) centred at gate_u from the middle. One collider for the whole front. The
        gate is recorded in the piece's `cellGates` (pos, yaw, w, h, locked) for the sims."""
        y = self._y(y, (a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
        L = math.hypot(b[0] - a[0], b[1] - a[1])
        d = np.array([(b[0] - a[0]) / L, 0, (b[1] - a[1]) / L])
        n = np.array([-d[2], 0, d[0]])
        mid = np.array([(a[0] + b[0]) / 2, y, (a[1] + b[1]) / 2])
        yaw = _yaw_of(d[0], d[2])
        R = rot_y(yaw)
        for yy in (0.06, h * 0.5, h - 0.06):
            self.box(frame_role, tuple(mid + np.array([0, yy, 0])), (L, 0.07, 0.06), rot=R, collide=False)
        nb = int(L / pitch)
        g0, g1 = gate_u - gate_w / 2, gate_u + gate_w / 2
        for i in range(nb + 1):
            u = -L / 2 + L * i / nb
            if g0 - 0.02 < u < g1 + 0.02:
                continue
            self.box(role, tuple(mid + d * u + np.array([0, h / 2, 0])), (bar, h, bar), rot=R, collide=False)
        # gate: its own stiles, rails and bars, 3 cm inside the front plane
        gm = mid + d * gate_u - n * 0.04
        for su in (g0, g1):
            self.box(frame_role, tuple(mid + d * su + np.array([0, h / 2, 0])), (0.06, h, 0.08), rot=R, collide=False)
        for yy in (0.12, h * 0.5 + 0.08, h - 0.14):
            self.box(frame_role, tuple(gm + d * 0 + np.array([0, yy, 0])), (gate_w - 0.08, 0.05, 0.04), rot=R, collide=False)
        ngb = max(3, int(gate_w / pitch))
        for i in range(1, ngb):
            u = g0 + gate_w * i / ngb
            self.box(role, tuple(mid + d * u - n * 0.04 + np.array([0, (h - 0.1) / 2 + 0.06, 0])), (bar, h - 0.2, bar),
                     rot=R, collide=False)
        lock = gm + d * (gate_w / 2 - 0.12) + np.array([0, 1.05, 0]) - n * 0.03
        self.box("bronze", tuple(lock), (0.12, 0.16, 0.1), rot=R, chamfer=True, collide=False)
        for yy in (0.3, h - 0.3):
            self.cyl(frame_role, *(mid + d * (g0 + 0.03))[[0]], y + yy - 0.08, (mid + d * (g0 + 0.03))[2], 0.03, 0.16,
                     n=6, collide=False)
        self._collide_box(tuple(mid + np.array([0, h / 2, 0])), (L, h, 0.12), R)
        gp = mid + d * gate_u
        self.cell_gates.append({"cell": cell, "pos": [round(float(v), 4) for v in gp],
                                "yaw": round(math.atan2(n[0], n[2]), 6), "w": gate_w, "h": h, "locked": locked})

    def court_bar(self, a: Vec2, b: Vec2, gap_u: float = 0.0, gap_w: float = 0.9, y: Optional[float] = None,
                  h: float = 1.0, role: str = "timber") -> None:
        """The bar of the court: a heavy rail on turned posts between the public and the court, a gap (the dock
        wicket) at gap_u."""
        y = self._y(y, (a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
        L = math.hypot(b[0] - a[0], b[1] - a[1])
        d = ((b[0] - a[0]) / L, (b[1] - a[1]) / L)
        segs = [(-L / 2, gap_u - gap_w / 2), (gap_u + gap_w / 2, L / 2)]
        mx, mz = (a[0] + b[0]) / 2, (a[1] + b[1]) / 2
        for (u0, u1) in segs:
            if u1 - u0 < 0.2:
                continue
            p0 = (mx + d[0] * u0, mz + d[1] * u0)
            p1 = (mx + d[0] * u1, mz + d[1] * u1)
            self.balustrade(p0, p1, y, h, role=role, spacing=0.22, rail=0.12)
            for p in (p0, p1):
                self.box(role, (p[0], y + (h + 0.12) / 2, p[1]), (0.16, h + 0.12, 0.16), chamfer=True)

    def counter(self, x: float, z: float, w: float, d: float = 0.6, h: float = 1.0, ry: float = 0.0,
                y: Optional[float] = None, role: str = "plank", top_role: str = "timber", grille: bool = False,
                grille_h: float = 0.9) -> None:
        """A counter (front panel, top, shelf); grille=True adds an iron screen with a pass slot on top (bail and
        ransom desks, pawn counters)."""
        y = self._y(y, x, z)
        R = rot_y(ry)

        def at(lx, ly, lz):
            p = R @ np.array([lx, ly, lz])
            return (x + p[0], y + p[1], z + p[2])
        self.box(role, at(0, (h - 0.05) / 2, d / 2 - 0.04), (w, h - 0.05, 0.05), ry=ry)
        for s in (-1, 1):
            self.box(role, at(s * (w / 2 - 0.03), (h - 0.05) / 2, 0), (0.05, h - 0.05, d), ry=ry, collide=False)
        self.box(top_role, at(0, h - 0.025, 0), (w + 0.06, 0.05, d + 0.06), ry=ry, chamfer=True, collide=False)
        self.box(role, at(0, 0.35, 0), (w - 0.1, 0.03, d - 0.12), ry=ry, collide=False)
        if grille:
            nb = max(3, int(w / 0.12))
            for i in range(nb + 1):
                lx = -w / 2 + w * i / nb
                if abs(lx) < 0.22:
                    self.box("metal", at(lx, h + 0.32 + grille_h / 2 - 0.25, 0), (0.02, grille_h - 0.5, 0.02), ry=ry, collide=False)
                else:
                    self.box("metal", at(lx, h + grille_h / 2, 0), (0.02, grille_h, 0.02), ry=ry, collide=False)
            for ly in (h + 0.3, h + grille_h):
                self.box("metal", at(0, ly, 0), (w, 0.03, 0.03), ry=ry, collide=False)

    def bench(self, x: float, z: float, w: float, d: float = 0.42, h: float = 0.45, ry: float = 0.0,
              y: Optional[float] = None, back: bool = False, role: str = "plank") -> None:
        y = self._y(y, x, z)
        R = rot_y(ry)

        def at(lx, ly, lz):
            p = R @ np.array([lx, ly, lz])
            return (x + p[0], y + p[1], z + p[2])
        self.box(role, at(0, h - 0.03, 0), (w, 0.06, d), ry=ry, chamfer=True)
        for s in (-1, 1):
            self.box(role, at(s * (w / 2 - 0.08), (h - 0.06) / 2, 0), (0.06, h - 0.06, d - 0.06), ry=ry, collide=False)
        if back:
            self.box(role, at(0, h + 0.4, -d / 2 + 0.03), (w, 0.5, 0.05), ry=ry, collide=False)

    def table(self, x: float, z: float, w: float = 1.6, d: float = 0.8, h: float = 0.76, ry: float = 0.0,
              y: Optional[float] = None, role: str = "plank") -> None:
        y = self._y(y, x, z)
        R = rot_y(ry)

        def at(lx, ly, lz):
            p = R @ np.array([lx, ly, lz])
            return (x + p[0], y + p[1], z + p[2])
        self.box(role, at(0, h - 0.03, 0), (w, 0.06, d), ry=ry, chamfer=True)
        for sx in (-1, 1):
            for sz in (-1, 1):
                self.box("timber", at(sx * (w / 2 - 0.08), (h - 0.06) / 2, sz * (d / 2 - 0.08)), (0.07, h - 0.06, 0.07),
                         ry=ry, collide=False)
        self._collide_box(at(0, h / 2, 0), (w, h, d), R)

    def desk(self, x: float, z: float, w: float = 1.4, d: float = 0.7, ry: float = 0.0, y: Optional[float] = None,
             papers: bool = True) -> None:
        """A writing desk with a pedestal of drawers, a slope and ledgers."""
        y = self._y(y, x, z)
        self.table(x, z, w, d, 0.78, ry, y)
        R = rot_y(ry)

        def at(lx, ly, lz):
            p = R @ np.array([lx, ly, lz])
            return (x + p[0], y + p[1], z + p[2])
        self.box("plank", at(w / 2 - 0.25, 0.37, 0), (0.42, 0.72, d - 0.1), ry=ry, collide=False)
        if papers:
            self.box("fabric", at(-0.2, 0.81, -0.05), (0.32, 0.05, 0.24), ry=ry + 0.1, collide=False)
            self.box("hide", at(0.15, 0.82, 0.05), (0.26, 0.07, 0.2), ry=ry - 0.2, chamfer=True, collide=False)

    def dais(self, x: float, z: float, w: float, d: float, h: float = 0.45, ry: float = 0.0, y: Optional[float] = None,
             role: str = "trim", steps: bool = True, step_role: str = "trim") -> None:
        """A raised platform (judge's or speaker's) with a front flight of steps (front = local +z)."""
        y = self._y(y, x, z)
        R = rot_y(ry)

        def at(lx, ly, lz):
            p = R @ np.array([lx, ly, lz])
            return (x + p[0], y + p[1], z + p[2])
        self.box(role, at(0, h / 2, 0), (w, h, d), ry=ry)
        if steps:
            ns = max(1, int(math.ceil(h / 0.17)))
            rs = h / ns
            sw = min(w * 0.6, 2.0)
            for k in range(ns - 1, 0, -1):
                top = rs * k
                lz = d / 2 + 0.28 * (ns - k) - 0.14
                self.box(step_role, at(0, top / 2, lz), (sw, top, 0.28), ry=ry)

    def shelves(self, x: float, z: float, w: float, d: float = 0.4, h: float = 2.0, ry: float = 0.0,
                y: Optional[float] = None, n: int = 5, goods: str = "ledgers", role: str = "plank") -> None:
        """Open shelving against a wall (back = local -z), n boards, stocked with ledgers/jars/bolts/sacks."""
        y = self._y(y, x, z)
        R = rot_y(ry)

        def at(lx, ly, lz):
            p = R @ np.array([lx, ly, lz])
            return (x + p[0], y + p[1], z + p[2])
        for s in (-1, 1):
            self.box(role, at(s * (w / 2 - 0.02), h / 2, 0), (0.04, h, d), ry=ry, collide=False)
        self.box(role, at(0, h / 2, -d / 2 + 0.01), (w, h, 0.02), ry=ry, collide=False)
        rng = np.random.default_rng(_seed(self.key, 'shelves', x, z, goods))   # stable across runs (not hash())
        for i in range(n):
            yy = 0.1 + (h - 0.15) * i / max(1, n - 1)
            self.box(role, at(0, yy, 0), (w - 0.06, 0.03, d - 0.02), ry=ry, collide=False)
            if i == n - 1:
                continue
            gap = (h - 0.15) / max(1, n - 1)
            lx = -w / 2 + 0.08
            while lx < w / 2 - 0.12:
                if goods == "ledgers":
                    bw = float(rng.uniform(0.04, 0.09))
                    bh = float(min(gap - 0.06, rng.uniform(0.22, 0.32)))
                    self.box("hide" if rng.random() < 0.6 else "fabric", at(lx + bw / 2, yy + 0.015 + bh / 2, 0.0),
                             (bw, bh, d * 0.7), ry=ry, collide=False)
                    lx += bw + 0.005
                elif goods == "jars":
                    r = float(rng.uniform(0.06, 0.1))
                    p = at(lx + r, yy + 0.015, 0.0)
                    self.cyl("glaze" if rng.random() < 0.5 else "earth", p[0], p[1], p[2], r, min(gap - 0.06, r * 2.6),
                             r_top=r * 0.6, n=8, collide=False)
                    lx += 2 * r + 0.04
                elif goods == "bolts":
                    r = float(min(gap * 0.4, 0.12))
                    p = at(lx + r, yy + 0.015 + r, 0.0)
                    self.mb.add_cylinder("fabric", r, r, d * 0.8, n_seg=8, center=p, rot=R @ rot_x(math.pi / 2))
                    lx += 2 * r + 0.02
                else:
                    bw = float(rng.uniform(0.18, 0.3))
                    self.box("plank", at(lx + bw / 2, yy + 0.015 + 0.1, 0), (bw, 0.2, d * 0.8), ry=ry, chamfer=True, collide=False)
                    lx += bw + 0.04
        self._collide_box(at(0, h / 2, 0), (w, h, d), R)

    def pigeonholes(self, x: float, z: float, w: float = 1.6, h: float = 1.4, ry: float = 0.0,
                    y: Optional[float] = None, y_base: float = 0.9) -> None:
        """A grid of warrant/docket pigeonholes with rolled papers, on a cabinet."""
        y = self._y(y, x, z)
        R = rot_y(ry)

        def at(lx, ly, lz):
            p = R @ np.array([lx, ly, lz])
            return (x + p[0], y + p[1], z + p[2])
        d = 0.35
        self.box("plank", at(0, y_base / 2, 0), (w, y_base, d + 0.1), ry=ry)
        nx_, ny_ = max(2, int(w / 0.22)), max(2, int(h / 0.2))
        for i in range(nx_ + 1):
            self.box("plank", at(-w / 2 + w * i / nx_, y_base + h / 2, 0), (0.02, h, d), ry=ry, collide=False)
        for j in range(ny_ + 1):
            self.box("plank", at(0, y_base + h * j / ny_, 0), (w, 0.02, d), ry=ry, collide=False)
        self.box("plank", at(0, y_base + h / 2, -d / 2), (w, h, 0.02), ry=ry, collide=False)
        rng = np.random.default_rng(_seed(self.key, 'pigeonholes', x, z))
        for i in range(nx_):
            for j in range(ny_):
                if rng.random() < 0.6:
                    cx = -w / 2 + w * (i + 0.5) / nx_
                    cy = y_base + h * j / ny_ + 0.06
                    p = at(cx, cy, 0.02)
                    self.mb.add_cylinder("felt", 0.035, 0.035, d * 0.8, n_seg=6, center=p, rot=R @ rot_x(math.pi / 2))

    def strongbox(self, x: float, z: float, ry: float = 0.0, y: Optional[float] = None, s: float = 0.6) -> None:
        """An iron-bound strongbox (escrow chest) with hasps."""
        y = self._y(y, x, z)
        self.box("plank", (x, y + s * 0.35, z), (s, s * 0.7, s * 0.6), ry=ry, chamfer=True)
        R = rot_y(ry)
        for lx in (-s * 0.35, 0.0, s * 0.35):
            p = R @ np.array([lx, 0, 0])
            self.box("metal", (x + p[0], y + s * 0.35, z + p[2]), (0.05, s * 0.72, s * 0.62), ry=ry, collide=False)
        p = R @ np.array([0, 0, s * 0.31])
        self.box("bronze", (x + p[0], y + s * 0.5, z + p[2]), (0.1, 0.12, 0.03), ry=ry, collide=False)

    def chest(self, x: float, z: float, ry: float = 0.0, y: Optional[float] = None) -> None:
        self.strongbox(x, z, ry, y, s=0.8)

    def bed(self, x: float, z: float, ry: float = 0.0, y: Optional[float] = None, w: float = 0.9, l: float = 2.0) -> None:
        """A cot/bed: frame, mattress (fabric), blanket."""
        y = self._y(y, x, z)
        self.box("plank", (x, y + 0.2, z), (w, 0.4, l) if abs(math.sin(ry)) < 0.5 else (l, 0.4, w), chamfer=True)
        self.box("felt", (x, y + 0.45, z), (w - 0.06, 0.1, l - 0.06) if abs(math.sin(ry)) < 0.5 else (l - 0.06, 0.1, w - 0.06),
                 chamfer=True, collide=False)

    cot = bed

    def bunk(self, x: float, z: float, ry: float = 0.0, y: Optional[float] = None, w: float = 0.9, l: float = 2.0) -> None:
        """Two-high bunk: posts, two decks with mattresses, a ladder."""
        y = self._y(y, x, z)
        along_z = abs(math.sin(ry)) < 0.5
        sx, sz = (w, l) if along_z else (l, w)
        for k, yy in enumerate((0.35, 1.45)):
            self.box("plank", (x, y + yy, z), (sx, 0.08, sz), collide=(k == 0))
            self.box("felt", (x, y + yy + 0.09, z), (sx - 0.06, 0.1, sz - 0.06), chamfer=True, collide=False)
        for ax in (-1, 1):
            for az in (-1, 1):
                self.box("timber", (x + ax * (sx / 2 - 0.04), y + 0.95, z + az * (sz / 2 - 0.04)), (0.07, 1.9, 0.07), collide=False)
        self._collide_box((x, y + 0.95, z), (sx, 1.9, sz), None)

    def hearth(self, x: float, z: float, w: float = 1.2, d: float = 0.8, ry: float = 0.0, y: Optional[float] = None,
               hood: bool = True, flue_to: Any = None) -> None:
        """A raised hearth: stone curb, fire bed (earth), andirons; with hood=True a hood and its flue: flue_to=None
        takes the flue up through whatever roof is over it (worked out at compile), a number stops it at that height,
        False leaves the hood without a flue (the builder draws its own)."""
        y = self._y(y, x, z)
        R = rot_y(ry)

        def at(lx, ly, lz):
            p = R @ np.array([lx, ly, lz])
            return (x + p[0], y + p[1], z + p[2])
        self.box("stone", at(0, 0.12, 0), (w, 0.24, d), ry=ry)
        self.box("earth", at(0, 0.245, 0), (w - 0.2, 0.02, d - 0.2), ry=ry, collide=False)
        for s in (-1, 1):
            self.box("metal", at(s * 0.25, 0.36, 0), (0.04, 0.22, d * 0.6), ry=ry, collide=False)
        self.box("timber", at(0, 0.3, 0.02), (w * 0.6, 0.1, 0.1), ry=ry + 0.3, collide=False)
        self.fixture((x, y + 0.6, z), kind="hearth", floor_y=y, ceil_y=y + 2.8, rng=6.0, amp=0.9, has_mesh=True)
        if hood:
            yh = y + 1.8
            hp = at(0, 1.8 + 0.35, -d * 0.1)
            self.box("wall_in", hp, (w + 0.1, 0.7, d * 0.8), ry=ry, collide=False)
            fp = at(0, 0, -d * 0.2)
            if flue_to is None:
                self._flue_req(fp[0], fp[2], yh + 0.7, 0.5, 0.45, ry, "wall_in", "hearth")
            elif flue_to is not False and flue_to > yh + 0.7:
                fp = at(0, (1.8 + 0.7 + flue_to - y) / 2, -d * 0.2)
                self.box("wall_in", (fp[0], fp[1], fp[2]), (0.5, flue_to - yh - 0.7, 0.45), ry=ry, collide=False)

    def oven_beehive(self, x: float, z: float, r: float = 1.0, ry: float = 0.0, y: Optional[float] = None,
                     role: str = "earth") -> None:
        """A domed (beehive) bread oven on a masonry base: base plinth, dome, arched mouth facing local +z (a dark
        recess box), ash ledge, and a peel leaning beside it."""
        y = self._y(y, x, z)
        R = rot_y(ry)

        def at(lx, ly, lz):
            p = R @ np.array([lx, ly, lz])
            return (x + p[0], y + p[1], z + p[2])
        bh = 0.85
        self.box("stone", at(0, bh / 2, 0), (2 * r + 0.3, bh, 2 * r + 0.3), ry=ry)
        k = 8
        prof = [(r * math.cos(0.5 * math.pi * i / k), bh + r * 0.85 * math.sin(0.5 * math.pi * i / k)) for i in range(k + 1)]
        self.lathe(role, prof, x, y, z, n=16)
        mp = at(0, bh + 0.22, r * 0.92)
        self.box("liquid", mp, (0.5, 0.42, 0.24), ry=ry, collide=False)
        self.box("trim", at(0, bh + 0.47, r * 0.97), (0.66, 0.1, 0.16), ry=ry, collide=False)
        self.box("trim", at(0, bh - 0.04, r + 0.27), (0.8, 0.08, 0.3), ry=ry, collide=False)
        # flue pot on the crown
        top = at(0, bh + r * 0.85, -r * 0.2)
        self.cyl("earth", top[0], top[1] - 0.1, top[2], 0.1, 0.45, r_top=0.08, n=8, collide=False)
        # peel: long handle + paddle
        p0 = at(r + 0.3, 0.02, r * 0.6)
        p1 = at(r + 0.42, 1.9, r * 0.4)
        self.tube("timber", p0, p1, 0.02, n=6)
        pp = at(r + 0.32, 0.25, r * 0.58)
        self.box("plank", pp, (0.28, 0.42, 0.02), ry=ry + 0.3, collide=False)
        self._collide_box(at(0, (bh + r * 0.85) / 2, 0), (2 * r, bh + r * 0.85, 2 * r), R)
        self.fixture(at(0, bh + 0.3, r + 0.6), kind="hearth", floor_y=y, ceil_y=y + 3.0, rng=5.5, amp=0.8, has_mesh=True)

    def kiln(self, x: float, z: float, r: float = 1.3, h: float = 2.6, y: Optional[float] = None, ry: float = 0.0,
             role: str = "earth") -> None:
        """A bottle kiln: tapered round body with a stoke-hole arch and a chimney neck."""
        y = self._y(y, x, z)
        R = rot_y(ry)
        self.lathe(role, [(r, 0.0), (r * 0.95, h * 0.6), (r * 0.45, h), (r * 0.35, h + 0.8), (0.0, h + 0.8)], x, y, z, n=16)
        p = R @ np.array([0, 0, r * 0.95])
        self.box("liquid", (x + p[0], y + 0.35, z + p[2]), (0.5, 0.6, 0.2), ry=ry, collide=False)
        self.box("trim", (x + p[0], y + 0.7, z + p[2]), (0.7, 0.12, 0.22), ry=ry, collide=False)
        self._collide_box((x, y + h / 2, z), (r * 1.6, h, r * 1.6), None)
        self.fixture((x + p[0] * 1.3, y + 0.6, z + p[2] * 1.3), kind="hearth", floor_y=y, ceil_y=y + 3.0, rng=5.0, amp=0.8,
                     has_mesh=True)

    def furnace(self, x: float, z: float, w: float = 1.6, d: float = 1.4, h: float = 1.9, ry: float = 0.0,
                y: Optional[float] = None, role: str = "brick", flue: Any = None) -> None:
        """A brick furnace with a fire mouth (local +z), an iron door frame, and a stack: flue=None takes it up through
        whatever roof is over it (compile), a number stops it at that height, False leaves it off."""
        y = self._y(y, x, z)
        R = rot_y(ry)

        def at(lx, ly, lz):
            p = R @ np.array([lx, ly, lz])
            return (x + p[0], y + p[1], z + p[2])
        self.box(role, at(0, h / 2, 0), (w, h, d), ry=ry)
        self.box("liquid", at(0, 0.55, d / 2 + 0.005), (0.55, 0.45, 0.02), ry=ry, collide=False)
        self.box("metal", at(0, 0.82, d / 2 + 0.02), (0.75, 0.06, 0.05), ry=ry, collide=False)
        for s in (-1, 1):
            self.box("metal", at(s * 0.33, 0.55, d / 2 + 0.02), (0.06, 0.6, 0.05), ry=ry, collide=False)
        sp = at(0, h, -d * 0.2)
        if flue is None:
            self._flue_req(sp[0], sp[2], y + h, 0.6, 0.6, ry, role, "furnace")
        elif flue is not False and flue > y + h + 0.2:
            self.box(role, at(0, (h + flue - y) / 2, -d * 0.2), (0.6, flue - y - h, 0.6), ry=ry)
        self.fixture(at(0, 0.7, d / 2 + 0.6), kind="hearth", floor_y=y, ceil_y=y + 3.0, rng=5.0, amp=0.9, has_mesh=True)

    def anvil(self, x: float, z: float, ry: float = 0.0, y: Optional[float] = None) -> None:
        y = self._y(y, x, z)
        self.cyl("timber", x, y, z, 0.22, 0.55, n=10)
        self.box("metal", (x, y + 0.63, z), (0.6, 0.16, 0.2), ry=ry, chamfer=True, collide=False)
        p = rot_y(ry) @ np.array([0.38, 0, 0])
        self.cyl("metal", x + p[0], y + 0.6, z + p[2], 0.07, 0.1, r_top=0.01, n=6, collide=False)

    def forge(self, x: float, z: float, ry: float = 0.0, y: Optional[float] = None, flue_to: Any = None) -> None:
        """A smith's forge: brick hearth with hood and flue, bellows, anvil, quench trough, tool rack. flue_to=None takes
        the flue up through whatever roof is over it (compile), a number stops it there, False: hood only."""
        y = self._y(y, x, z)
        R = rot_y(ry)

        def at(lx, lz):
            p = R @ np.array([lx, 0, lz])
            return (x + p[0], z + p[2])
        hx, hz = at(0, 0)
        self.box("brick", (hx, y + 0.42, hz), (1.4, 0.84, 1.0), ry=ry)
        self.box("earth", (hx, y + 0.85, hz), (1.0, 0.02, 0.6), ry=ry, collide=False)
        self.box("wall_in", (hx, y + 2.0, hz), (1.5, 0.6, 1.1), ry=ry, collide=False)
        if flue_to is None:
            self._flue_req(hx, hz, y + 2.3, 0.5, 0.5, ry, "wall_in", "forge")
        elif flue_to is not False:
            self.box("wall_in", (hx, (y + 2.3 + flue_to) / 2, hz), (0.5, flue_to - y - 2.3, 0.5), ry=ry, collide=False)
        bx, bz = at(-1.15, 0)
        self.box("hide", (bx, y + 0.75, bz), (0.5, 0.24, 0.8), ry=ry, chamfer=True, collide=False)
        self.box("plank", (bx, y + 0.35, bz), (0.4, 0.7, 0.4), ry=ry)
        ax_, az_ = at(0.2, 1.2)
        self.anvil(ax_, az_, ry, y)
        tx, tz = at(1.25, 0.6)
        self.trough(tx, tz, 1.0, ry + math.pi / 2, y)
        rx, rz = at(0, -0.75)
        self.rack(rx, rz, 1.2, 1.6, ry, y)
        self.fixture((hx, y + 1.0, hz), kind="hearth", floor_y=y, ceil_y=y + 3.0, rng=6.0, amp=1.0, has_mesh=True)

    def vat(self, x: float, z: float, r: float = 0.7, h: float = 1.0, y: Optional[float] = None, liquid: bool = True,
            role: str = "plank", hoops: bool = True) -> None:
        """A coopered vat (staves + iron hoops) with its liquor surface."""
        y = self._y(y, x, z)
        self.lathe(role, [(r * 0.92, 0.0), (r, h), (r - 0.05, h), (r * 0.88, 0.06), (0.0, 0.06)], x, y, z, n=16)
        if hoops:
            for hh in (0.15, h * 0.55, h - 0.1):
                f = r * (0.92 + 0.08 * hh / h)
                self.lathe("metal", [(f + 0.012, hh - 0.03), (f + 0.012, hh + 0.03)], x, y, z, n=16)
        if liquid:
            self.cyl("liquid", x, y + h * 0.78, z, r * 0.95, 0.02, n=16, collide=False)
        self._collide_box((x, y + h / 2, z), (r * 1.5, h, r * 1.5), None)

    def tun(self, x: float, z: float, r: float = 0.9, h: float = 1.6, ry: float = 0.0, y: Optional[float] = None,
            lying: bool = False) -> None:
        """A great tun (upright mash/fermenting tun on a plinth, or lying on cradles)."""
        y = self._y(y, x, z)
        if not lying:
            self.box("stone", (x, y + 0.1, z), (2 * r + 0.2, 0.2, 2 * r + 0.2))
            self.vat(x, z, r, h, y + 0.2)
            return
        R = rot_y(ry) @ rot_z(math.pi / 2)
        L = h
        prof = [(0.0, -L / 2), (r * 0.9, -L / 2), (r, 0.0), (r * 0.9, L / 2), (0.0, L / 2)]
        self.mb.add_lathe("plank", prof, n_seg=16, axis="y", smooth_radial=True, rot=R, offset=(x, y + r + 0.25, z))
        for s in (-1, 1):
            p = rot_y(ry) @ np.array([s * L * 0.3, 0, 0])
            self.box("timber", (x + p[0], y + 0.18, z + p[2]), (0.2, 0.36, r * 1.6), ry=ry)
        self._collide_box((x, y + r + 0.25, z), (L, 2 * r, 2 * r), rot_y(ry))

    def still(self, x: float, z: float, ry: float = 0.0, y: Optional[float] = None, scale: float = 1.0,
              flue: bool = True) -> None:
        """A copper pot still: brick firebox, pot, swan-neck lyne arm to a worm tub (coiled condenser in a vat); the
        firebox's iron stovepipe goes up through whatever roof is over it (flue=False: the builder draws its own)."""
        y = self._y(y, x, z)
        s = scale
        R = rot_y(ry)

        def at(lx, ly, lz):
            p = R @ np.array([lx, ly, lz])
            return (x + p[0], y + p[1], z + p[2])
        self.box("brick", at(0, 0.35 * s, 0), (1.1 * s, 0.7 * s, 1.1 * s), ry=ry)
        self.box("liquid", at(0, 0.28 * s, 0.556 * s), (0.4 * s, 0.3 * s, 0.01), ry=ry, collide=False)
        if flue:
            fp = at(-0.45 * s, 0, -0.45 * s)
            self._flue_req(fp[0], fp[2], y + 0.7 * s, 0.16, 0.16, ry, "metal", "still", pipe=True)
        c = at(0, 0.7 * s, 0)
        self.lathe("bronze", [(0.0, 0.0), (0.42 * s, 0.05 * s), (0.5 * s, 0.45 * s), (0.3 * s, 0.85 * s), (0.12 * s, 1.0 * s),
                              (0.1 * s, 1.35 * s), (0.0, 1.35 * s)], c[0], c[1], c[2], n=14)
        a0 = at(0, 2.0 * s, 0)
        a1 = at(1.3 * s, 1.6 * s, 0)
        self.tube("bronze", a0, a1, 0.05 * s, n=6)
        wx = at(1.6 * s, 0, 0)
        self.vat(wx[0], wx[2], 0.45 * s, 1.5 * s, y, liquid=True)
        self.tube("bronze", a1, at(1.6 * s, 1.5 * s, 0), 0.05 * s, n=6)
        self.tube("bronze", at(1.6 * s, 0.25 * s, 0.4 * s), at(1.6 * s, 0.25 * s, 0.7 * s), 0.03 * s, n=6)
        self._collide_box(at(0, 0.9 * s, 0), (1.1 * s, 1.8 * s, 1.1 * s), R)
        self.fixture(at(0, 0.6, 1.0), kind="hearth", floor_y=y, ceil_y=y + 3.0, rng=5.0, amp=0.7, has_mesh=True)

    def pit(self, x: float, z: float, w: float = 1.6, d: float = 1.2, h: float = 0.6, y: Optional[float] = None,
            liquid: bool = True, role: str = "stone", ry: float = 0.0) -> None:
        """A raised masonry tank/pit (tan pit, dye pit, lime pit) with its liquor 8 cm below the rim."""
        y = self._y(y, x, z)
        t = 0.18
        R = rot_y(ry)

        def at(lx, ly, lz):
            p = R @ np.array([lx, ly, lz])
            return (x + p[0], y + p[1], z + p[2])
        for s in (-1, 1):
            self.box(role, at(0, h / 2, s * (d / 2 - t / 2)), (w, h, t), ry=ry)
            self.box(role, at(s * (w / 2 - t / 2), h / 2, 0), (t, h, d - 2 * t), ry=ry)
        if liquid:
            self.box("liquid", at(0, h - 0.09, 0), (w - 2 * t, 0.02, d - 2 * t), ry=ry, collide=False)
            self.box(role, at(0, (h - 0.1) / 2, 0), (w - 2 * t, h - 0.1, d - 2 * t), ry=ry, collide=False)

    def hooks_rail(self, a: Vec3, b: Vec3, n: int = 6, carcass: int = 2, posts: bool = True) -> None:
        """A meat rail (iron bar) with S-hooks, some carrying joints (hide-wrapped forms); posts=True stands it on two
        timber posts down to the floor under its ends (posts=False: it hangs from a beam the builder drew)."""
        self.tube("metal", a, b, 0.025, n=6)
        if posts:
            for e in (a, b):
                fy = self._y(None, float(e[0]), float(e[2]))
                if e[1] - fy > 0.4:
                    self.box("timber", (e[0], (fy + e[1] + 0.08) / 2, e[2]), (0.1, e[1] + 0.08 - fy, 0.1))
        for i in range(n):
            f = (i + 0.5) / n
            p = np.array(a) + (np.array(b) - np.array(a)) * f
            self.tube("metal", tuple(p), tuple(p - np.array([0, 0.18, 0])), 0.008, n=4)
            if i < carcass:
                self.sphere("hide", tuple(p - np.array([0, 0.55, 0])), 0.18, scale=(0.9, 2.0, 0.7), n=8)

    def block(self, x: float, z: float, y: Optional[float] = None) -> None:
        """A butcher's end-grain block with a cleaver."""
        y = self._y(y, x, z)
        self.cyl("timber", x, y, z, 0.32, 0.82, n=10)
        self.box("metal", (x + 0.1, y + 0.85, z), (0.3, 0.02, 0.12), ry=0.4, collide=False)

    def rack(self, x: float, z: float, w: float = 1.6, h: float = 1.8, ry: float = 0.0, y: Optional[float] = None,
             role: str = "timber", hangs: Optional[str] = None, n: int = 3) -> None:
        """A pole rack (drying/hide/dye/tool rack): two posts, n rails, optional hanging cloth/hide panels."""
        y = self._y(y, x, z)
        R = rot_y(ry)

        def at(lx, ly, lz):
            p = R @ np.array([lx, ly, lz])
            return (x + p[0], y + p[1], z + p[2])
        for s in (-1, 1):
            self.box(role, at(s * w / 2, h / 2, 0), (0.08, h, 0.08), ry=ry)
        for i in range(n):
            yy = h * (0.45 + 0.55 * (i + 1) / n) - 0.05
            self.tube(role, at(-w / 2, yy, 0), at(w / 2, yy, 0), 0.025, n=6)
            if hangs:
                self.box(hangs, at(0, yy - 0.45, 0.04 * (i - 1)), (w * 0.8, 0.85, 0.01), ry=ry, collide=False)
        for s in (-1, 1):
            self.box(role, at(s * w / 2, 0.04, 0), (0.12, 0.08, 0.6), ry=ry, collide=False)

    def loom(self, x: float, z: float, ry: float = 0.0, y: Optional[float] = None) -> None:
        """A floor loom: frame, warp beam, cloth beam, the warp (fabric sheet), a bench."""
        y = self._y(y, x, z)
        R = rot_y(ry)

        def at(lx, ly, lz):
            p = R @ np.array([lx, ly, lz])
            return (x + p[0], y + p[1], z + p[2])
        for sx in (-0.7, 0.7):
            for sz in (-0.6, 0.6):
                self.box("timber", at(sx, 0.8, sz), (0.08, 1.6, 0.08), ry=ry, collide=False)
            self.box("timber", at(sx, 1.6, 0), (0.08, 0.08, 1.3), ry=ry, collide=False)
        self.tube("timber", at(-0.75, 0.9, -0.6), at(0.75, 0.9, -0.6), 0.06, n=8)
        self.tube("timber", at(-0.75, 0.8, 0.6), at(0.75, 0.8, 0.6), 0.06, n=8)
        self.box("fabric", at(0, 0.86, 0), (1.3, 0.01, 1.15), ry=ry, collide=False)
        self._collide_box(at(0, 0.8, 0), (1.5, 1.6, 1.3), R)
        b = at(0, 0, 1.0)
        self.bench(b[0], b[2], 1.0, 0.3, 0.45, ry, y)

    def millstones(self, x: float, z: float, r: float = 0.7, y: Optional[float] = None) -> None:
        """A pair of millstones on a timber hurst with a hopper, shoe and meal spout."""
        y = self._y(y, x, z)
        self.box("timber", (x, y + 0.45, z), (2 * r + 0.6, 0.9, 2 * r + 0.6))
        self.cyl("stone", x, y + 0.9, z, r, 0.2, n=16, collide=False)
        self.cyl("stone", x, y + 1.1, z, r, 0.22, n=16, collide=False)
        self.cyl("plank", x, y + 1.32, z, r + 0.06, 0.06, n=16, collide=False)
        self.lathe("plank", [(0.08, 0.0), (0.4, 0.5), (0.38, 0.5), (0.06, 0.02)], x, y + 1.55, z, n=4, smooth=False)
        for s in (-1, 1):
            self.box("timber", (x + s * 0.42, y + 1.6, z), (0.06, 0.6, 0.06), collide=False)
        self.tube("plank", (x, y + 0.85, z + r), (x, y + 0.5, z + r + 0.45), 0.07, n=4)
        self.sacks(x + r + 0.6, z + r, 2, y)

    def waterwheel(self, x: float, z: float, r: float = 2.2, w: float = 0.8, axis: str = "x", y: Optional[float] = None,
                   n_spokes: int = 8, n_paddles: int = 16) -> None:
        """An undershot/overshot wheel with hub, spokes, rims and paddles; axle along `axis`, axle height r + 0.1 over y."""
        y = self._y(y, x, z)
        cy = y + r + 0.1
        Ra = rot_z(math.pi / 2) if axis == "x" else rot_x(math.pi / 2)
        self.mb.add_cylinder("timber", 0.12, 0.12, w + 1.2, n_seg=10, center=(x, cy, z), rot=Ra)
        for s in (-1, 1):
            off = np.array([s * w / 2, 0, 0]) if axis == "x" else np.array([0, 0, s * w / 2])
            self.mb.add_torus("timber", r, 0.06, n_maj=24, n_min=6, axis=axis, offset=(x + off[0], cy, z + off[2]))
            for k in range(n_spokes):
                a = TAU * k / n_spokes
                e = (0.0, r * math.cos(a), r * math.sin(a)) if axis == "x" else (r * math.sin(a), r * math.cos(a), 0.0)
                self.tube("timber", (x + off[0], cy, z + off[2]), (x + off[0] + e[0], cy + e[1], z + off[2] + e[2]), 0.04, n=4)
        for k in range(n_paddles):
            a = TAU * (k + 0.5) / n_paddles
            if axis == "x":
                c = (x, cy + r * math.cos(a), z + r * math.sin(a))
                self.box("plank", c, (w, 0.03, 0.45), rot=rot_x(-a), collide=False)
            else:
                c = (x + r * math.sin(a), cy + r * math.cos(a), z)
                self.box("plank", c, (0.45, 0.03, w), rot=rot_z(a), collide=False)

    def churn(self, x: float, z: float, y: Optional[float] = None) -> None:
        y = self._y(y, x, z)
        self.lathe("plank", [(0.2, 0.0), (0.16, 0.9), (0.0, 0.92)], x, y, z, n=10)
        self.tube("timber", (x, y + 0.9, z), (x, y + 1.4, z), 0.02, n=4)

    def cheese_rack(self, x: float, z: float, w: float = 1.4, ry: float = 0.0, y: Optional[float] = None) -> None:
        """Ripening shelves with wheels of cheese."""
        y = self._y(y, x, z)
        self.shelves(x, z, w, 0.5, 1.8, ry, y, n=4, goods="none")
        R = rot_y(ry)
        for j in range(3):
            for i in range(max(1, int(w / 0.4))):
                lx = -w / 2 + 0.25 + i * 0.4
                p = R @ np.array([lx, 0, 0])
                self.cyl("felt", x + p[0], y + 0.13 + j * 0.55, z + p[2], 0.16, 0.12, n=10, collide=False)

    def crates(self, x: float, z: float, n: int = 4, ry: float = 0.0, y: Optional[float] = None, s: float = 0.6) -> None:
        """Stacked crates (2 high max), slightly turned."""
        y = self._y(y, x, z)
        R = rot_y(ry)
        for i in range(n):
            lx = (i % 3) * (s + 0.05) - s
            lev = i // 3
            p = R @ np.array([lx, 0, 0])
            self.box("plank", (x + p[0], y + s / 2 + lev * s, z + p[2]), (s, s, s), ry=ry + 0.05 * ((i * 7) % 3 - 1), chamfer=True)

    def sacks(self, x: float, z: float, n: int = 4, y: Optional[float] = None) -> None:
        y = self._y(y, x, z)
        for i in range(n):
            cx = x + (i % 2) * 0.5
            cz = z + (i // 2) * 0.45
            self.sphere("cloth", (cx, y + 0.285, cz), 0.3, scale=(0.75, 0.95, 0.6), n=8)   # its foot on y, not under it
        self._collide_box((x + 0.25, y + 0.28, z + 0.2), (1.0, 0.56, 0.9), None)

    def barrel(self, x: float, z: float, y: Optional[float] = None, r: float = 0.32, h: float = 0.9) -> None:
        y = self._y(y, x, z)
        self.lathe("plank", [(0.0, 0.0), (r * 0.85, 0.0), (r, h / 2), (r * 0.85, h), (0.0, h)], x, y, z, n=12)
        for hh in (0.12, h - 0.12):
            self.lathe("metal", [(r * 0.9 + 0.012, hh - 0.025), (r * 0.9 + 0.012, hh + 0.025)], x, y, z, n=12)
        self._collide_box((x, y + h / 2, z), (2 * r, h, 2 * r), None)

    def trough(self, x: float, z: float, w: float = 1.4, ry: float = 0.0, y: Optional[float] = None, liquid: bool = True) -> None:
        y = self._y(y, x, z)
        self.pit(x, z, w, 0.5, 0.5, y, liquid, role="stone", ry=ry)

    def pen(self, x0: float, z0: float, x1: float, z1: float, h: float = 1.1, y: Optional[float] = None,
            gate_side: str = "front", gate_w: float = 1.2, role: str = "timber", skip: Sequence[str] = ()) -> None:
        """A post-and-rail pen with a gap (gate) on one side; `skip` sides another wall closes (e.g. the shed's)."""
        y = self._y(y, (x0 + x1) / 2, (z0 + z1) / 2)
        sides = {"front": ((x0, z1), (x1, z1)), "back": ((x1, z0), (x0, z0)), "left": ((x0, z0), (x0, z1)),
                 "right": ((x1, z1), (x1, z0))}
        for name, (a, b) in sides.items():
            if name in skip:
                continue
            L = math.hypot(b[0] - a[0], b[1] - a[1])
            d = ((b[0] - a[0]) / L, (b[1] - a[1]) / L)
            segs = [(0.0, L)] if name != gate_side else [(0.0, L / 2 - gate_w / 2), (L / 2 + gate_w / 2, L)]
            for (u0, u1) in segs:
                if u1 - u0 < 0.1:
                    continue
                pa = (a[0] + d[0] * u0, a[1] + d[1] * u0)
                pb = (a[0] + d[0] * u1, a[1] + d[1] * u1)
                np_ = max(1, int((u1 - u0) / 1.8))
                for k in range(np_ + 1):
                    f = k / np_
                    self.box(role, (pa[0] + (pb[0] - pa[0]) * f, y + h / 2, pa[1] + (pb[1] - pa[1]) * f), (0.1, h, 0.1))
                for yy in (h * 0.35, h * 0.85):
                    self.tube(role, (pa[0], y + yy, pa[1]), (pb[0], y + yy, pb[1]), 0.035, n=5)
                yaw = _yaw_of(*d)
                self._collide_box(((pa[0] + pb[0]) / 2, y + h / 2, (pa[1] + pb[1]) / 2), (u1 - u0, h, 0.1), rot_y(yaw))

    def coop(self, x: float, z: float, ry: float = 0.0, y: Optional[float] = None) -> None:
        """A raised hen coop: box on legs, pent lid, ramp, nest boxes."""
        y = self._y(y, x, z)
        R = rot_y(ry)

        def at(lx, ly, lz):
            p = R @ np.array([lx, ly, lz])
            return (x + p[0], y + p[1], z + p[2])
        for sx in (-0.6, 0.6):
            for sz in (-0.45, 0.45):
                self.box("timber", at(sx, 0.3, sz), (0.08, 0.6, 0.08), ry=ry, collide=False)
        self.box("plank", at(0, 0.95, 0), (1.3, 0.7, 1.0), ry=ry)
        self.box("roof", at(0, 1.36, 0), (1.5, 0.08, 1.25), rot=R @ rot_x(0.15), collide=False)
        p0, p1 = at(0.2, 0.62, 0.5), at(0.2, 0.02, 1.3)
        self.tube("plank", p0, p1, 0.04, n=4)

    def headframe(self, x: float, z: float, h: float = 7.0, y: Optional[float] = None, shaft: float = 2.0) -> None:
        """A mine headframe: shaft collar (curb), four legs to a sheave deck, the winding wheel and the rope."""
        y = self._y(y, x, z)
        s = shaft / 2
        for (sx, sz) in ((-1, -1), (1, -1), (-1, 1), (1, 1)):
            self.box("stone", (x + sx * (s + 0.2), y + 0.25, z + sz * (s - 0.0) * 0), (0.4, 0.5, shaft + 0.8) if sx else (0, 0, 0))
        for (sx, sz) in ((-1, 0), (1, 0)):
            self.box("stone", (x, y + 0.25, z + (s + 0.2) * (1 if sx > 0 else -1)), (shaft + 0.8, 0.5, 0.4))
        self.box("liquid", (x, y + 0.02, z), (shaft, 0.02, shaft), collide=False)
        legs = [(-s - 0.1, -s - 0.1), (s + 0.1, -s - 0.1), (-s - 0.1, s + 0.1), (s + 0.1, s + 0.1)]
        for (lx, lz) in legs:
            self.tube("timber", (x + lx * 1.3, y, z + lz * 1.3), (x + lx * 0.5, y + h, z + lz * 0.5), 0.12, n=6)
        for k in (0.35, 0.7):
            yy = y + h * k
            f = 1.3 - 0.8 * k
            for (a, b) in zip(legs, legs[1:] + legs[:1]):
                pass
            self.box("timber", (x, yy, z - (s + 0.1) * f), ((s + 0.1) * 2 * f, 0.15, 0.15), collide=False)
            self.box("timber", (x, yy, z + (s + 0.1) * f), ((s + 0.1) * 2 * f, 0.15, 0.15), collide=False)
        self.box("plank", (x, y + h + 0.1, z), (2 * (s + 0.1) * 0.5 + 0.4, 0.2, 2 * (s + 0.1) * 0.5 + 0.4), collide=False)
        self.mb.add_torus("metal", 0.9, 0.05, n_maj=20, n_min=6, axis="x", offset=(x, y + h + 1.0, z))
        self.mb.add_cylinder("metal", 0.06, 0.06, 0.6, n_seg=8, center=(x, y + h + 1.0, z), rot=rot_z(math.pi / 2))
        self.tube("metal", (x, y + h + 0.1, z + 0.9), (x, y + 0.8, z + 0.9), 0.015, n=4)
        self._collide_box((x, y + 0.6, z), (shaft + 1.2, 1.2, shaft + 1.2), None)

    def derrick(self, x: float, z: float, h: float = 6.0, ry: float = 0.0, y: Optional[float] = None, boom: float = 5.0) -> None:
        """A guyed derrick crane: mast, boom, tackle and a hanging block of stone."""
        y = self._y(y, x, z)
        R = rot_y(ry)
        self.tube("timber", (x, y, z), (x, y + h, z), 0.14, n=8)
        b = R @ np.array([boom * 0.9, 0, 0])
        tip = (x + b[0], y + h * 0.8, z + b[2])
        self.tube("timber", (x, y + 0.6, z), tip, 0.1, n=6)
        self.tube("metal", (x, y + h, z), tip, 0.015, n=4)
        self.tube("metal", tip, (tip[0], y + 1.6, tip[2]), 0.015, n=4)
        self.box("stone", (tip[0], y + 1.2, tip[2]), (0.9, 0.6, 0.6), ry=ry, chamfer=True, collide=False)
        for k in range(3):
            a = ry + TAU * k / 3 + 0.5
            self.tube("metal", (x, y + h, z), (x + 5 * math.cos(a), y, z + 5 * math.sin(a)), 0.012, n=4)
        self._collide_box((x, y + h / 2, z), (0.4, h, 0.4), None)

    def slipway(self, x0: float, z0: float, x1: float, z1: float, drop: float = 0.0, y: Optional[float] = None,
                role: str = "plank") -> None:
        """A timber slipway (ways + cross sleepers) from the yard (z0) down toward the water (z1) -- it stays >= 0."""
        y = self._y(y, (x0 + x1) / 2, (z0 + z1) / 2)
        L = z1 - z0
        for k in range(int(L / 0.9) + 1):
            zz = z0 + k * 0.9
            self.box("timber", ((x0 + x1) / 2, y + 0.06, zz), (x1 - x0, 0.12, 0.22))
        for s in (-1, 1):
            xx = (x0 + x1) / 2 + s * (x1 - x0) * 0.25
            self.box(role, (xx, y + 0.17, (z0 + z1) / 2), (0.3, 0.1, L), collide=False)
        _ = drop

    def hull_frame(self, x: float, z: float, l: float = 8.0, b: float = 2.4, ry: float = 0.0, y: Optional[float] = None,
                   planked: float = 0.4) -> None:
        """A boat on the stocks: keel, stem, sternpost, ribs (U frames) and the lower strakes planked to `planked`
        of the length; cradled on blocks."""
        y = self._y(y, x, z)
        R = rot_y(ry)

        def at(lx, ly, lz):
            p = R @ np.array([lx, ly, lz])
            return (x + p[0], y + p[1], z + p[2])
        ky = 0.5
        self.box("timber", at(0, ky, 0), (0.18, 0.22, l), ry=ry)
        self.tube("timber", at(0, ky, l / 2), at(0, ky + 1.6, l / 2 + 0.6), 0.09, n=6)
        self.tube("timber", at(0, ky, -l / 2), at(0, ky + 1.4, -l / 2 - 0.2), 0.09, n=6)
        nr = int(l / 0.6)
        for i in range(1, nr):
            lz = -l / 2 + l * i / nr
            f = math.sin(math.pi * i / nr) ** 0.6
            hb = b / 2 * f
            pts = [at(-hb, ky + 1.3 * (0.8 + 0.2 * f), lz), at(-hb * 0.8, ky + 0.35, lz), at(0, ky, lz),
                   at(hb * 0.8, ky + 0.35, lz), at(hb, ky + 1.3 * (0.8 + 0.2 * f), lz)]
            for a, c in zip(pts[:-1], pts[1:]):
                self.tube("timber", a, c, 0.04, n=4)
            if lz < -l / 2 + l * planked:
                for s in (-1, 1):
                    self.box("plank", at(s * hb * 0.86, ky + 0.55, lz), (0.04, 0.6, l / nr + 0.02), ry=ry + s * 0.0,
                             collide=False)
        for k in (-0.3, 0.0, 0.3):
            self.box("timber", at(0, ky / 2 - 0.05, k * l), (0.6, ky - 0.1, 0.5), ry=ry)

    def deck(self, x0: float, z0: float, x1: float, z1: float, y: float, piles: bool = True, role: str = "plank",
             pile_role: str = "timber", t: float = 0.12, pile_r: float = 0.14, spacing: float = 2.2) -> None:
        """A timber deck (planks across joists) at height y on round piles down to the ground (y = 0)."""
        self.box(role, ((x0 + x1) / 2, y - t / 2, (z0 + z1) / 2), (x1 - x0, t, z1 - z0))
        self._grounds.append((min(x0, x1), min(z0, z1), max(x0, x1), max(z0, z1), y))
        for zz in np.arange(z0 + 0.3, z1, 1.2):
            self.box("timber", ((x0 + x1) / 2, y - t - 0.1, zz), (x1 - x0, 0.2, 0.14), collide=False)
        if piles and y > 0.2:
            nx_ = max(1, int((x1 - x0) / spacing))
            nz_ = max(1, int((z1 - z0) / spacing))
            for i in range(nx_ + 1):
                for j in range(nz_ + 1):
                    px = x0 + 0.2 + (x1 - x0 - 0.4) * i / nx_
                    pz = z0 + 0.2 + (z1 - z0 - 0.4) * j / nz_
                    self.cyl(pile_role, px, 0.0, pz, pile_r, y - t - 0.2, n=8)

    def awning(self, x0: float, z0: float, x1: float, z1: float, y_lo: float, y_hi: float, role: str = "cloth",
               posts: bool = True) -> None:
        """A sloped canvas awning: high edge at z0 (y_hi), low edge at z1 (y_lo), on posts at the low corners."""
        self.quad(role, [(x0, y_hi, z0), (x1, y_hi, z0), (x1, y_lo, z1), (x0, y_lo, z1)])
        if posts:
            for xx in (x0 + 0.05, x1 - 0.05):
                self.box("timber", (xx, y_lo / 2, z1 - 0.05), (0.08, y_lo, 0.08))

    def bier(self, x: float, z: float, ry: float = 0.0, y: Optional[float] = None) -> None:
        """A funerary bier/catafalque: stepped stone base, slab, shroud."""
        y = self._y(y, x, z)
        self.box("stone", (x, y + 0.2, z), (1.2, 0.4, 2.4) if abs(math.sin(ry)) < 0.5 else (2.4, 0.4, 1.2))
        self.box("stone", (x, y + 0.55, z), (0.9, 0.3, 2.1) if abs(math.sin(ry)) < 0.5 else (2.1, 0.3, 0.9))
        self.box("felt", (x, y + 0.75, z), (0.6, 0.12, 1.8) if abs(math.sin(ry)) < 0.5 else (1.8, 0.12, 0.6), chamfer=True,
                 collide=False)

    def stele(self, x: float, z: float, h: float = 2.2, ry: float = 0.0, y: Optional[float] = None, role: str = "stone") -> None:
        y = self._y(y, x, z)
        self.box(role, (x, y + 0.15, z), (0.9, 0.3, 0.6), ry=ry)
        self.box(role, (x, y + 0.3 + h / 2, z), (0.6, h, 0.3), ry=ry, chamfer=True)

    def lamp(self, x: float, y: float, z: float, hang: float = 0.6, kind: Optional[str] = None) -> None:
        """A hanging lamp from the ceiling at y, its light `hang` below it, in the culture's way (LAMP_KIND): 'lantern'
        (a bronze lantern on a chain), 'bowl' (an oil bowl on three chains), 'ring' (a ring of cups: a hall's
        chandelier). Non-structural ('lamp'): no walk boxes, no shadows."""
        kind = kind or LAMP_KIND.get(self.culture, "lantern")
        yl = y - hang
        if kind == "bowl":
            self.tube("lamp", (x, y, z), (x, yl + 0.25, z), 0.008, n=4)
            for k in range(3):
                a = TAU * k / 3
                self.tube("lamp", (x, yl + 0.25, z), (x + 0.17 * math.cos(a), yl + 0.01, z + 0.17 * math.sin(a)), 0.006, n=3)
            self.lathe("lamp", [(0.0, -0.08), (0.12, -0.065), (0.19, 0.0), (0.16, 0.012), (0.0, -0.04)], x, yl, z, n=10)
        elif kind == "ring":
            self.tube("lamp", (x, y, z), (x, yl + 0.45, z), 0.01, n=4)
            for k in range(4):
                a = TAU * k / 4
                self.tube("lamp", (x, yl + 0.45, z), (x + 0.45 * math.cos(a), yl, z + 0.45 * math.sin(a)), 0.006, n=3)
            self.mb.add_torus("lamp", 0.45, 0.02, n_maj=16, n_min=4, axis="y", offset=(x, yl, z))
            for k in range(6):
                a = TAU * (k + 0.5) / 6
                self.cyl("lamp", x + 0.45 * math.cos(a), yl, z + 0.45 * math.sin(a), 0.045, 0.06, r_top=0.03, n=6, collide=False)
        else:
            self.tube("lamp", (x, y, z), (x, yl + 0.1, z), 0.008, n=4)
            self.lathe("lamp", [(0.0, -0.22), (0.1, -0.2), (0.12, -0.06), (0.07, 0.02), (0.02, 0.1), (0.0, 0.1)], x, yl + 0.05, z, n=6)

    def rock(self, x: float, z: float, rx: float = 0.6, ry_: float = 0.4, rz: float = 0.5, y: Optional[float] = None,
             role: str = "stone", seed: Optional[int] = None, base: float = 0.7, yaw: float = 0.0) -> None:
        """A boulder sitting on the floor / ground (broad-based by default: base=0 gives the library's narrow foot)."""
        y = self._y(y, x, z)
        sd = _seed(self.key, "rock", x, z) if seed is None else seed
        self.mb.add_rock_boulder(role, (rx, ry_, rz), y, x, z, seed=sd, rot=rot_y(yaw) if yaw else None, base=base)
        self._collide_box((x, y + ry_, z), (rx * 1.6, ry_ * 2, rz * 1.6), rot_y(yaw))

    def rug(self, x: float, z: float, w: float = 2.0, d: float = 1.4, ry: float = 0.0, y: Optional[float] = None) -> None:
        y = self._y(y, x, z)
        self.box("fabric", (x, y + 0.006, z), (w, 0.012, d), ry=ry, collide=False)

    # -- walk lanes ---------------------------------------------------------------------------------------------------
    @contextlib.contextmanager
    def fitting(self, name: str = "fitting"):
        """Group what is drawn inside as ONE movable fitting: `with p.fitting('hide pile'): p.box(...)`. Every fitted-
        interior method (counter, bench, table, shelves, hearth, ovens, vats, racks, sacks...) is already one. At
        compile() a fitting that stands in a door's walk lane (walkFrom -> walkTo, the esper walker's 0.36 m capsule
        plus a margin, from a 0.42 m step up to 1.95 m) is slid sideways (or deeper in) to the nearest clear spot that
        does not push it further into walls; failing that it is left out, with a warning, and listed in
        meta['laneDropped']."""
        if self._fit_depth > 0:
            self._fit_depth += 1
            try:
                yield
            finally:
                self._fit_depth -= 1
            return
        mb = self.mb
        snap = {m: len(v) for m, v in mb._pos.items()}
        c0, f0, l0 = len(self.colliders), len(self.fixtures), len(self._flues)
        self._fit_depth = 1
        try:
            yield
        finally:
            self._fit_depth = 0
        chunks = {m: (snap.get(m, 0), len(v)) for m, v in mb._pos.items() if len(v) > snap.get(m, 0)}
        if chunks:
            self._fittings.append({"name": name, "chunks": chunks, "cols": (c0, len(self.colliders)),
                                   "fix": (f0, len(self.fixtures)), "flu": (l0, len(self._flues))})

    def _lanes(self) -> List[Tuple]:
        out = []
        for d in self.portals:
            if d.get("kind") != "door" or "walkFrom" not in d:
                continue
            f, t = d["walkFrom"], d["walkTo"]
            out.append((float(f[0]), float(f[2]), float(t[0]), float(t[2]), min(float(f[1]), float(t[1])),
                        max(float(f[1]), float(t[1])), d.get("id")))
        return out

    @staticmethod
    def _lane_hits(bb, lanes) -> List[Tuple]:
        x0, y0, z0, x1, y1, z1 = bb
        hits = []
        for L in lanes:
            fx, fz, tx, tz, ylo, yhi, _ = L
            if y1 <= ylo + LANE_STEP or y0 >= yhi + LANE_HEAD:
                continue
            n = max(2, int(math.hypot(tx - fx, tz - fz) / 0.05))
            for i in range(n + 1):
                px, pz = fx + (tx - fx) * i / n, fz + (tz - fz) * i / n
                if math.hypot(max(x0 - px, 0.0, px - x1), max(z0 - pz, 0.0, pz - z1)) < LANE_R:
                    hits.append(L)
                    break
        return hits

    def _fit_parts(self, F, ox: float = 0.0, oz: float = 0.0) -> np.ndarray:
        """Each part's own box (one per drawn primitive: a table top, a leg, a rail), (K, 6), shifted by (ox, oz)."""
        bbs = []
        for m, (a, b) in F["chunks"].items():
            for i in range(a, b):
                P = self.mb._pos[m][i]
                lo, hi = P.min(axis=0), P.max(axis=0)
                bbs.append((lo[0] + ox, lo[1], lo[2] + oz, hi[0] + ox, hi[1], hi[2] + oz))
        return np.array(bbs, float).reshape(-1, 6)

    @staticmethod
    def _parts_hit(parts: np.ndarray, lanes) -> List[Tuple]:
        """The door lanes any part stands in (a part under the 0.42 m step or over the 1.95 m head is stepped over /
        walked under; the lane is the walker's 0.36 m capsule plus a margin)."""
        hits = []
        if len(parts) == 0:
            return hits
        for L in lanes:
            fx, fz, tx, tz, ylo, yhi, _ = L
            sel = (parts[:, 4] > ylo + LANE_STEP) & (parts[:, 1] < yhi + LANE_HEAD)
            if not sel.any():
                continue
            P = parts[sel]
            n = max(2, int(math.hypot(tx - fx, tz - fz) / 0.05))
            t = np.linspace(0.0, 1.0, n + 1)
            px = (fx + (tx - fx) * t)[None, :]
            pz = (fz + (tz - fz) * t)[None, :]
            dx = np.maximum(np.maximum(P[:, 0:1] - px, 0.0), px - P[:, 3:4])
            dz = np.maximum(np.maximum(P[:, 2:3] - pz, 0.0), pz - P[:, 5:6])
            if (np.hypot(dx, dz) < LANE_R).any():
                hits.append(L)
        return hits

    def _fit_bb(self, F) -> Tuple[float, ...]:
        pts = np.vstack([self.mb._pos[m][i] for m, (a, b) in F["chunks"].items() for i in range(a, b)])
        lo, hi = pts.min(axis=0), pts.max(axis=0)
        return (float(lo[0]), float(lo[1]), float(lo[2]), float(hi[0]), float(hi[1]), float(hi[2]))

    def _resolve_lanes(self) -> None:
        if not self._fittings:
            return
        lanes = self._lanes()
        if not lanes:
            return
        owned = set()
        for F in self._fittings:
            owned.update(range(*F["cols"]))

        def col_bb(c):
            R = _quat_to_mat(c[6:10])
            he = np.abs(R) @ (np.array(c[3:6]) / 2.0)
            return (c[0] - he[0], c[1] - he[1], c[2] - he[2], c[0] + he[0], c[1] + he[1], c[2] + he[2])

        solid = [col_bb(c) for i, c in enumerate(self.colliders) if i not in owned and c is not None]
        fbbs = [self._fit_bb(F) for F in self._fittings]       # every fitting where it stands now (moves update it)

        def overlaps(bb, me=-1):
            x0, y0, z0, x1, y1, z1 = bb
            k = 0
            for (a0, b0, c0, a1, b1, c1) in solid + [fb for j, fb in enumerate(fbbs) if j != me]:
                if b1 <= y0 + 0.05 or b0 >= y1 - 0.02:
                    continue
                if a0 < x1 - 0.03 and a1 > x0 + 0.03 and c0 < z1 - 0.03 and c1 > z0 + 0.03:
                    k += 1
            return k

        def room_of(bb):
            cx, cz = (bb[0] + bb[3]) / 2, (bb[2] + bb[5]) / 2
            for r in self.rooms:
                b = r["box"]
                if b[0] <= cx <= b[3] and b[2] <= cz <= b[5] and b[1] - 0.3 <= bb[1] <= b[4]:
                    return b
            return None

        dropped = []
        for fi, F in enumerate(self._fittings):
            bb = fbbs[fi]
            hits = self._parts_hit(self._fit_parts(F), lanes)
            if not hits:
                continue
            base_ov = overlaps(bb, fi)
            rm = room_of(bb)
            fx, fz, tx, tz = hits[0][:4]
            L = math.hypot(tx - fx, tz - fz) or 1.0
            ax, az = (tx - fx) / L, (tz - fz) / L
            dirs = [(-az, ax), (az, -ax), (ax, az)]
            best = None
            for k in range(1, 41):
                dist = 0.1 * k
                for (dx, dz) in dirs:
                    ox, oz = dx * dist, dz * dist
                    nb = (bb[0] + ox, bb[1], bb[2] + oz, bb[3] + ox, bb[4], bb[5] + oz)
                    if self._parts_hit(self._fit_parts(F, ox, oz), lanes) or overlaps(nb, fi) > base_ov:
                        continue
                    if rm is not None:
                        cx, cz = (nb[0] + nb[3]) / 2, (nb[2] + nb[5]) / 2
                        if not (rm[0] <= cx <= rm[3] and rm[2] <= cz <= rm[5]):
                            continue
                    best = (ox, oz, nb)
                    break
                if best:
                    break
            if best is None:
                dropped.append(F)
                for j in range(*F.get("flu", (0, 0))):
                    self._flues[j]["dropped"] = True
                fbbs[fi] = (0.0, -9.0, 0.0, 0.0, -9.0, 0.0)     # gone: no longer in anyone's way
                print(f"  WARNING {self.key}: fitting '{F['name']}' stands in door lane {hits[0][6]} with no clear spot -- left out")
                continue
            ox, oz, nb = best
            off = np.array([ox, 0.0, oz], np.float32)
            for m, (a, b) in F["chunks"].items():
                for i in range(a, b):
                    self.mb._pos[m][i] = self.mb._pos[m][i] + off
            for i in range(*F["cols"]):
                c = self.colliders[i]
                c[0] = round(c[0] + ox, 4)
                c[2] = round(c[2] + oz, 4)
            for i in range(*F["fix"]):
                fp = self.fixtures[i]["pos"]
                fp[0] = round(fp[0] + ox, 4)
                fp[2] = round(fp[2] + oz, 4)
            for j in range(*F.get("flu", (0, 0))):
                self._flues[j]["x"] += ox
                self._flues[j]["z"] += oz
            self.meta.setdefault("laneMoved", []).append(F["name"])
            fbbs[fi] = nb
        if dropped:
            self.meta["laneDropped"] = [F["name"] for F in dropped]
            drop_cols = set()
            drop_chunks: Dict[str, set] = {}
            for F in dropped:
                drop_cols.update(range(*F["cols"]))
                for m, (a, b) in F["chunks"].items():
                    drop_chunks.setdefault(m, set()).update(range(a, b))
            self.colliders = [c for i, c in enumerate(self.colliders) if i not in drop_cols]
            mb = self.mb
            for m, gone in drop_chunks.items():
                P, N, U, I = mb._pos[m], mb._nrm[m], mb._uv[m], mb._idx[m]
                nP, nN, nU, nI = [], [], [], []
                old_base = new_base = 0
                for i in range(len(P)):
                    nv = len(P[i])
                    if i not in gone:
                        nP.append(P[i]); nN.append(N[i]); nU.append(U[i])
                        nI.append((I[i].astype(np.int64) - old_base + new_base).astype(np.uint32))
                        new_base += nv
                    old_base += nv
                if nP:
                    mb._pos[m], mb._nrm[m], mb._uv[m], mb._idx[m], mb._vcount[m] = nP, nN, nU, nI, new_base
                else:
                    for dct in (mb._pos, mb._nrm, mb._uv, mb._idx, mb._vcount):
                        dct.pop(m, None)
        self._fittings = []

    # -- compile-time passes: door steps, flues, stairs ------------------------------------------------------------
    def _settle_fixtures(self) -> None:
        """A room's ceiling fixtures go with the room when the builder forgot it (a build_shell hall replaced by its
        partitions' rooms: its lamp would hang in a partition wall), unless that would leave the piece unlit; then each
        remaining ceiling fixture's lamp is drawn."""
        keep = [f for f in self.fixtures if "_room" not in f or any(f["_room"] is r for r in self.rooms)]
        if keep and len(keep) < len(self.fixtures):
            self.meta["fixturesDropped"] = len(self.fixtures) - len(keep)
            self.fixtures = keep
        # a builder's own hearth / brazier / lamp fixture: hasMesh only where something is drawn at it (before the
        # ceiling lamps below are drawn, so a hanging lamp never stands in for a fire)
        own = [f for f in self.fixtures if f.pop("_drawn", False)]
        if own:
            tris = self._all_tris()
            for f in own:
                if not self._drawn_near(tris, f["pos"], f["floorY"]):
                    f["hasMesh"] = False
                    self.meta.setdefault("fixturesUndrawn", []).append(f["pos"])
        for f in self.fixtures:
            f.pop("_room", None)
            lp = f.pop("_lamp", None)
            if lp is not None:
                x, y, z = f["pos"]
                self.lamp(x, lp[0], z, hang=max(0.12, lp[0] - y), kind=lp[1])

    def _flue_req(self, x: float, z: float, y0: float, w: float, d: float, ry: float, role: str, kind: str,
                  pipe: bool = False, stack_check: bool = True) -> None:
        """Ask for a flue from (x, y0, z) up through whatever roof is over it (worked out at compile(), after the
        fittings have left the door lanes: the flue follows its fitting). A builder may ask for one itself (a hood it
        drew); stack_check=False builds it even where upright faces near it (a crow-stepped gable) would read as a
        stack of the builder's own."""
        self._flues.append({"x": float(x), "z": float(z), "y0": float(y0), "w": float(w), "d": float(d), "ry": float(ry),
                            "role": role, "kind": kind, "pipe": pipe, "stack_check": stack_check})

    def _role_of_mat(self) -> Dict[str, str]:
        return {f"mat_{s.name}": r for r, s in self.mats.items()}

    def _struct_tris(self) -> np.ndarray:
        """Every structural triangle drawn so far (not a fitting's, not non-structural ornament or thatch), (N, 3, 3)."""
        owned: Dict[str, set] = {}
        for F in self._fittings:
            for m, (a, b) in F["chunks"].items():
                owned.setdefault(m, set()).update(range(a, b))
        rol = self._role_of_mat()
        out = []
        for m, P in self.mb._pos.items():
            if not P:
                continue
            role = rol.get(m, "")
            spec = self.mats.get(role)
            if role in self.non_structural or (spec is not None and _thatch_lib(spec.lib_id)):
                continue
            allp = np.vstack(P)
            own = owned.get(m, set())
            for i, I in enumerate(self.mb._idx[m]):
                if i not in own:
                    out.append(allp[I.reshape(-1, 3).astype(np.int64)])
        return np.concatenate(out) if out else np.zeros((0, 3, 3), np.float32)

    def _all_tris(self) -> np.ndarray:
        """Every triangle drawn so far, whatever its role, (N, 3, 3)."""
        out = []
        for m, P in self.mb._pos.items():
            if not P:
                continue
            allp = np.vstack(P)
            for I in self.mb._idx[m]:
                out.append(allp[I.reshape(-1, 3).astype(np.int64)])
        return np.concatenate(out) if out else np.zeros((0, 3, 3), np.float32)

    @staticmethod
    def _drawn_near(tris: np.ndarray, pos: Sequence[float], floor_y: float) -> bool:
        """Is something drawn at a fire / lamp fixture: a triangle lying wholly within FIRE_NEAR_R (horizontally) of pos,
        reaching above the floor (by 3 cm) and starting under pos + FIRE_NEAR_UP? Walls, floors and roofs are larger
        than that, so they do not count."""
        if len(tris) == 0:
            return False
        x, y, z = (float(v) for v in pos)
        dh = np.hypot(tris[:, :, 0] - x, tris[:, :, 2] - z)
        ys = tris[:, :, 1]
        sel = (dh < FIRE_NEAR_R).all(axis=1) & (ys.max(axis=1) > floor_y + 0.03) & (ys.min(axis=1) < y + FIRE_NEAR_UP)
        return bool(sel.any())

    @staticmethod
    def _hits_y(tris: np.ndarray, x: float, z: float) -> np.ndarray:
        """Heights where a vertical line through (x, z) meets the triangles (non-vertical ones)."""
        if len(tris) == 0:
            return np.zeros(0)
        a, b, c = tris[:, 0], tris[:, 1], tris[:, 2]
        lo = np.minimum(np.minimum(a, b), c)
        hi = np.maximum(np.maximum(a, b), c)
        sel = (lo[:, 0] <= x) & (hi[:, 0] >= x) & (lo[:, 2] <= z) & (hi[:, 2] >= z)
        if not sel.any():
            return np.zeros(0)
        a, b, c = a[sel].astype(np.float64), b[sel].astype(np.float64), c[sel].astype(np.float64)
        v0x, v0z = b[:, 0] - a[:, 0], b[:, 2] - a[:, 2]
        v1x, v1z = c[:, 0] - a[:, 0], c[:, 2] - a[:, 2]
        px, pz = x - a[:, 0], z - a[:, 2]
        den = v0x * v1z - v1x * v0z
        ok = np.abs(den) > 1e-9
        den = np.where(ok, den, 1.0)
        u = (px * v1z - v1x * pz) / den
        v = (v0x * pz - px * v0z) / den
        ins = ok & (u >= -1e-6) & (v >= -1e-6) & (u + v <= 1 + 1e-6)
        y = a[:, 1] + u * (b[:, 1] - a[:, 1]) + v * (c[:, 1] - a[:, 1])
        return y[ins]

    def _door_steps(self, tris: np.ndarray) -> None:
        """Steps down from a door whose sill stands more than a step (0.42 m) over what is outside it (a plinth, a
        raised floor): solid steps (rise <= 0.2 m, 0.3 m treads, the door's width + 0.4 m) from where the drop is,
        outward. A builder's own steps are found by the same scan (no drop left to fill: nothing added)."""
        for d in list(self.portals):
            if d.get("kind") != "door" or "walkFrom" not in d:
                continue
            c = np.array(d["pos"], float)
            yb = float(c[1])
            if yb <= LANE_STEP + 0.005 or yb > 1.6:
                continue
            f = np.array(d["walkFrom"], float)
            outv = np.array([f[0] - c[0], 0.0, f[2] - c[2]])
            L = float(np.linalg.norm(outv))
            if L < 1e-3:
                continue
            outv /= L
            cur = yb
            edge = None
            s = 0.05
            while s <= 3.0:
                q = c + outv * s
                ys = self._hits_y(tris, float(q[0]), float(q[2]))
                ys = ys[ys <= cur + 0.05]
                g = float(ys.max()) if len(ys) else 0.0
                if g < cur - LANE_STEP:
                    edge = (s, cur, g)
                    break
                cur = g
                s += 0.05
            if edge is None:
                continue
            s0, ytop, g = edge
            s0 -= 0.05                                              # back to the last point still on the sill / floor
            drop = ytop - g
            n = int(math.ceil(drop / 0.2 - 1e-6))
            rise = drop / n
            tread = 0.3
            w = float(d["w"]) + 0.4
            yaw = _yaw_of(-outv[2], outv[0])                        # local x along the door's width
            for k in range(1, n):                                   # step k's top is k rises below the sill
                t_ = ytop - k * rise
                a_, b_ = s0 + (k - 1) * tread, s0 + k * tread
                cc = c + outv * ((a_ + b_) / 2)
                self.box("plinth", (float(cc[0]), (t_ + g) / 2, float(cc[2])), (w, t_ - g, b_ - a_ + 0.002), ry=yaw)
            self.meta.setdefault("doorSteps", []).append({"door": d.get("id"), "steps": n - 1, "drop": round(drop, 3)})

    def _build_flues(self, tris: np.ndarray) -> None:
        """Each hearth / forge / furnace / still flue: up through the topmost roof over it, 0.9 m clear, capped (a
        stovepipe for a still); a short stack in the open; none where a stack of the builder's own already stands
        above the roof within 1.2 m."""
        vert = None
        if len(tris):
            nrm = np.cross(tris[:, 1] - tris[:, 0], tris[:, 2] - tris[:, 0])
            ln = np.linalg.norm(nrm, axis=1) + 1e-12
            vert = tris[np.abs(nrm[:, 1]) / ln < 0.3]
        for F in self._flues:
            if F.get("dropped"):
                continue
            x, z, y0 = F["x"], F["z"], F["y0"]
            R = rot_y(F["ry"])
            tops = []
            for (lx, lz) in ((0, 0), (-F["w"] / 2, -F["d"] / 2), (F["w"] / 2, -F["d"] / 2), (-F["w"] / 2, F["d"] / 2),
                             (F["w"] / 2, F["d"] / 2)):
                o = R @ np.array([lx, 0.0, lz])
                ys = self._hits_y(tris, x + o[0], z + o[2])
                ys = ys[ys > y0 + 0.3]
                if len(ys):
                    tops.append(float(ys.max()))
            roof = max(tops) if tops else None
            yc = self._hits_y(tris, x, z)
            yc = yc[yc > y0 + 0.3]
            # the builder's own stack: upright faces within 1.2 m rising 0.35 m over the roof straight above (a stack
            # beside the flue can itself be the highest of the five roof hits), or 1.4 m over the fire in the open.
            # stack_check=False (a builder that knows it drew none, e.g. under a crow-stepped gable, whose blocks
            # within 1.2 m read as a stack) skips the test
            ref = float(yc.min()) if len(yc) else (roof if roof is not None else y0 + 1.05)
            if vert is not None and len(vert) and F.get("stack_check", True):
                dx = vert[:, :, 0] - x
                dz = vert[:, :, 2] - z
                near = (np.hypot(dx, dz) < 1.2).all(axis=1) & (vert[:, :, 1].max(axis=1) > ref + 0.35)
                if near.any():
                    F["skipped"] = "own stack"
                    continue
            y1 = (roof + (0.7 if F["pipe"] else 0.9)) if roof is not None else y0 + (1.0 if F["pipe"] else 1.4)
            if F["pipe"]:
                self.tube("metal", (x, y0, z), (x, y1, z), 0.08, n=8)
                self.cyl("metal", x, y1 - 0.02, z, 0.17, 0.14, r_top=0.03, n=8, collide=False)
            else:
                w, d_ = F["w"], F["d"]
                ym = (roof - 0.05) if roof is not None else y0
                if ym > y0 + 0.02:
                    self.box(F["role"], (x, (y0 + ym) / 2, z), (w, ym - y0, d_), ry=F["ry"], collide=False)
                mas = "brick" if F["kind"] in ("furnace", "forge") else "stone"
                self.box(mas, (x, (ym + y1) / 2, z), (w + 0.04, y1 - ym, d_ + 0.04), ry=F["ry"], collide=False)
                self.box(mas, (x, y1 + 0.05, z), (w + 0.18, 0.1, d_ + 0.18), ry=F["ry"], collide=False)
            self.flues_rec.append({"kind": F["kind"], "pos": [round(x, 4), round(y1, 4), round(z, 4)],
                                   "from": round(y0, 4), "roof": None if roof is None else round(roof, 4)})

    @staticmethod
    def _seg_hits(tris: np.ndarray, a: np.ndarray, b: np.ndarray) -> bool:
        """Does the segment a->b cross any triangle (Moller-Trumbore, vectorised)?"""
        if len(tris) == 0:
            return False
        d = b - a
        lo = np.minimum(a, b) - 1e-3
        hi = np.maximum(a, b) + 1e-3
        tlo = tris.min(axis=1)
        thi = tris.max(axis=1)
        sel = (thi >= lo).all(axis=1) & (tlo <= hi).all(axis=1)
        if not sel.any():
            return False
        T = tris[sel].astype(np.float64)
        e1 = T[:, 1] - T[:, 0]
        e2 = T[:, 2] - T[:, 0]
        pv = np.cross(d, e2)
        det = (e1 * pv).sum(axis=1)
        ok = np.abs(det) > 1e-9
        inv = np.where(ok, 1.0 / np.where(ok, det, 1.0), 0.0)
        tv = a - T[:, 0]
        u = (tv * pv).sum(axis=1) * inv
        qv = np.cross(tv, e1)
        v = (qv * d).sum(axis=1) * inv
        t = (qv * e2).sum(axis=1) * inv
        return bool((ok & (u >= 0) & (v >= 0) & (u + v <= 1) & (t >= 0) & (t <= 1)).any())

    def _stairs_meta(self) -> List[Dict[str, Any]]:
        """Each flight's walk for the test's upstairs walks, on a line kept 0.64 m off a wall beside the flight (the walker's
        0.36 m, 0.03, and 0.25 for a town's voxelized walk boxes): from up to 0.6 m out in front of its first step (nearer,
        onto the first tread, when a wall stands behind it, else from beside the foot), via the head of the flight, to a clear spot on the upper floor (0.55 or 0.3 m straight on, 0.6 m to either side of the top
        step, or 1.45 m on, through a door ahead): a floor under it, nothing at the walker's height (1.74 m) over it, no
        wall between it and the flight's head."""
        tris = self._struct_tris()
        out = []
        for i, S in enumerate(self.stairs_rec):
            x, y0, z = S["foot"]
            dv = np.array([S["dv"][0], 0.0, S["dv"][1]], float)
            sv = np.array([-dv[2], 0.0, dv[0]])
            y1 = S["y1"]
            head = np.array([x, y1, z]) + dv * (S["run"] - 0.15)

            need = 0.36 + 0.03 + 0.25

            def clear(pt, head):
                ys = self._hits_y(tris, float(pt[0]), float(pt[2]))
                if not len(ys) or not ((ys > pt[1] - 0.35) & (ys < pt[1] + 0.25)).any():
                    if pt[1] > 0.3:
                        return False
                for (ox, oz) in ((0, 0), (0.3, 0.3), (-0.3, 0.3), (0.3, -0.3), (-0.3, -0.3)):
                    ys = self._hits_y(tris, float(pt[0] + ox), float(pt[2] + oz))
                    if ((ys > pt[1] + 0.45) & (ys < pt[1] + 1.84)).any():     # the walker, 1.74 m, + a 0.1 m voxel
                        return False
                dd = pt - head
                dd[1] = 0.0
                ln = float(np.linalg.norm(dd))
                if ln > 1e-6:
                    dd = dd / ln
                    pp = np.array([-dd[2], 0.0, dd[0]])
                    for hh in (0.3, 0.6, 0.95, 1.3, 1.6):   # lines 5 cm apart a walker wide (balusters, handrails, posts)
                        for so in np.linspace(-0.3, 0.3, 13):
                            a = head + np.array([0.0, hh, 0.0]) + pp * so
                            b = pt + np.array([0.0, hh, 0.0]) + pp * so + dd * 0.36
                            if self._seg_hits(tris, a, b):
                                return False
                return True
            # the walk line: the flight's centre, moved off a wall beside the flight (a town's walk boxes are the mesh
            # voxelized in 0.25 m cells: a wall can stand up to 0.25 m nearer than drawn, and the walker is r 0.36)
            foot0 = np.array([x, y0, z])
            need = 0.36 + 0.03 + 0.25

            def ray(base, d, hs=(0.6, 1.0, 1.6), mx=2.0):
                best = mx
                for hh in hs:
                    a0 = base + np.array([0.0, hh, 0.0])
                    if not self._seg_hits(tris, a0, a0 + d * mx):
                        continue
                    lo_, hi_ = 0.0, mx
                    for _ in range(12):
                        mid = (lo_ + hi_) / 2
                        if self._seg_hits(tris, a0, a0 + d * mid):
                            hi_ = mid
                        else:
                            lo_ = mid
                    best = min(best, hi_)
                return best
            dl = dr = 2.0
            for sf in (0.14, S["run"] / 4, S["run"] / 2, 3 * S["run"] / 4, S["run"] - 0.14):
                b0 = foot0 + dv * sf + np.array([0.0, (math.floor(sf / S["tread"]) + 1) * S["rise"], 0.0])
                dl = min(dl, ray(b0, sv, hs=(0.1, 0.3, 0.6, 1.0, 1.4, 1.7, 1.8)))
                dr = min(dr, ray(b0, -sv, hs=(0.1, 0.3, 0.6, 1.0, 1.4, 1.7, 1.8)))
            # the offset nearest the centre line with `need` clear on both sides, else the middle between them
            lo_o, hi_o = need - dr, dl - need
            o = float(np.clip(0.0, lo_o, hi_o)) if lo_o <= hi_o else (dl - dr) / 2
            o = float(np.clip(o, -(S["w"] / 2 - 0.15), S["w"] / 2 - 0.15))
            L = sv * o
            # the head: 0.15 m short of the top step, or short enough of a wall ahead of it for the walker
            ahead = ray(foot0 + L + dv * S["run"] + np.array([0.0, y1 - y0, 0.0]), dv, hs=(0.3, 1.0, 1.6))
            heads = [foot0 + L + dv * h_ + np.array([0.0, y1 - y0, 0.0])
                     for h_ in dict.fromkeys((min(S["run"] - 0.15, S["run"] + ahead - need), S["run"] - 0.15))]
            # the start: up to 0.6 m out in front of the first step, nearer (onto the first tread) when a wall stands
            # behind the foot, else beside the foot, walking round onto the first treads
            db = ray(foot0 + L, -dv, hs=(0.4, 1.0, 1.6))
            sb = db - need                     # how far back of the first step the walker can stand
            pre = []
            if sb >= -0.2:
                sf = -min(0.6, sb)
                foot = foot0 + L + dv * sf
                if sf > 0:                                      # on a tread: its top
                    foot = foot + np.array([0.0, (math.floor(sf / S["tread"]) + 1) * S["rise"], 0.0])
            else:
                # from beside the flight onto the first tread far enough from the wall behind for the walker
                sfs = float(np.clip(need - db, 0.14, max(0.14, S["run"] - 0.3)))
                ent = foot0 + L + dv * sfs + np.array([0.0, (math.floor(sfs / S["tread"]) + 1) * S["rise"], 0.0])
                foot = ent                                      # (no room beside either: from that tread)
                for sg in (1.0, -1.0):
                    side = ray(foot0 + L + dv * sfs, sv * sg, hs=(0.3, 0.6, 1.0, 1.6), mx=3.0)
                    back = ray(foot0 + L + dv * sfs + sv * sg * (S["w"] / 2 + 0.5), -dv, hs=(0.3, 0.6, 1.0, 1.6))
                    if side >= S["w"] / 2 + 0.5 + need and back >= need:
                        foot = foot0 + L + dv * sfs + sv * sg * (S["w"] / 2 + 0.5)
                        pre = [ent]
                        break
            land = None
            for head in heads:      # (a head pulled back off a wall ahead can lose its way out sideways past the rails)
                for cand in (head + dv * 0.7, head + dv * 0.45, head + sv * (S["w"] / 2 + 0.6), head - sv * (S["w"] / 2 + 0.6),
                             head + dv * 1.6):
                    if clear(cand, head):
                        land = cand
                        break
                if land is not None:
                    break
            if land is None:
                head = heads[0]
            rec = {"id": f"{self.key}.s{i}", "from": [round(float(v), 4) for v in foot],
                   "via": [[round(float(v), 4) for v in q] for q in pre + [head]], "w": round(S["w"], 3)}
            if land is None:
                rec["to"] = rec["via"][-1]
                rec["noLanding"] = True
                print(f"  WARNING {self.key}: stair {i} has no clear landing on its upper floor")
            else:
                rec["to"] = [round(float(v), 4) for v in land]
            out.append(rec)
        return out

    def _interior_box(self, lo, hi, H) -> List[float]:
        """The interior box (KratorKitLighting's indoor split and warm probe): the enclosed rooms clustered from the
        main door's room outward, leaving out a room whose union with the rest would take in an exterior roof or yard
        (a lower wing's roof beside a taller block lit warm through the probe)."""
        enc = [r for r in self.rooms if r["enclosed"]]
        if not enc:
            return [float(lo[0]), 0.0, float(lo[2]), float(hi[0]), H, float(hi[2])]
        boxes = [list(map(float, r["box"])) for r in enc]

        def union(bs):
            b = np.array(bs)
            return [float(b[:, 0].min()), float(b[:, 1].min()), float(b[:, 2].min()), float(b[:, 3].max()),
                    float(b[:, 4].max()), float(b[:, 5].max())]
        full = union(boxes)
        doors = [p_ for p_ in self.portals if p_.get("kind") == "door" and "walkTo" in p_]
        if not doors or len(boxes) == 1:
            return full
        wt = doors[0]["walkTo"]

        def inside(b, p, pad=0.05):
            return b[0] - pad <= p[0] <= b[3] + pad and b[1] - 0.3 <= p[1] <= b[4] + pad and b[2] - pad <= p[2] <= b[5] + pad
        seed = [i for i, b in enumerate(boxes) if inside(b, wt)]
        if not seed:
            return full

        def uncovered(bs):
            u = union(bs)
            g = np.stack(np.meshgrid(np.linspace(u[0] + 0.05, u[3] - 0.05, 9), np.linspace(u[1] + 0.05, u[4] - 0.05, 5),
                                     np.linspace(u[2] + 0.05, u[5] - 0.05, 9), indexing="ij"), -1).reshape(-1, 3)
            cov = np.zeros(len(g), bool)
            for b in bs:
                cov |= ((g[:, 0] >= b[0] - 0.3) & (g[:, 0] <= b[3] + 0.3) & (g[:, 1] >= b[1] - 0.3) & (g[:, 1] <= b[4] + 0.6)
                        & (g[:, 2] >= b[2] - 0.3) & (g[:, 2] <= b[5] + 0.3))
            return 1.0 - cov.mean()
        if uncovered(boxes) <= 0.12:
            return full
        cl = [boxes[seed[0]]]
        rest = [b for i, b in enumerate(boxes) if i != seed[0]]
        vol = lambda b: (b[3] - b[0]) * (b[4] - b[1]) * (b[5] - b[2])
        for b in sorted(rest, key=vol, reverse=True):
            if uncovered(cl + [b]) <= 0.12:
                cl.append(b)
        self.meta["interiorBoxRooms"] = len(cl)
        return union(cl)

    # -- lighting & meta --------------------------------------------------------------------------------------------
    def room(self, name: str, x0: float, z0: float, x1: float, z1: float, y0: float, y1: float, enclosed: bool = True,
             fixtures: int = 1, lamps: bool = False) -> Dict[str, Any]:
        """Record a room (the interior box part when enclosed) and its ceiling fixture(s) for KratorKitLighting."""
        r = {"name": name, "box": [round(v, 4) for v in (x0, y0, z0, x1, y1, z1)], "enclosed": enclosed}
        self.rooms.append(r)
        if fixtures > 0:
            w, d = x1 - x0, z1 - z0
            nx_ = max(1, int(round(math.sqrt(fixtures * w / max(d, 0.1)))))
            nz_ = max(1, int(math.ceil(fixtures / nx_)))
            # the light reaches the cell's corners and a little more (an omni light passes through walls: a wide
            # range lit the next roof down warm)
            rng_ = max(3.5, min(12.0, 0.75 * math.hypot(w / nx_, d / nz_) + 1.0))
            ring = (w / nx_) * (d / nz_) > 40.0 and LAMP_KIND.get(self.culture, "lantern") != "bowl"
            for i in range(nx_):
                for j in range(nz_):
                    fx = x0 + w * (i + 0.5) / nx_
                    fz = z0 + d * (j + 0.5) / nz_
                    self.fixture((fx, y1 - 0.35, fz), "ceiling", y0, y1, rng_, 1.0, interior=enclosed,
                                 has_mesh=None, lamp_kind="ring" if ring else None)
                    self.fixtures[-1]["_room"] = r
                    _ = lamps                     # every ceiling fixture draws its lamp now (fixture())
        return r

    def fixture(self, pos: Vec3, kind: str = "ceiling", floor_y: Optional[float] = None, ceil_y: Optional[float] = None,
                rng: float = 7.0, amp: float = 1.0, interior: bool = True, has_mesh: Optional[bool] = None,
                lamp_kind: Optional[str] = None) -> None:
        """A light for KratorKitLighting. A ceiling fixture draws the culture's own lamp hanging from ceil_y to pos (see
        lamp()) and is marked hasMesh (the runtime then puts its light at pos and draws no generic housing), except in
        the electrified cultures (ELECTRIC_CULTURES: the runtime's switchable electric / flame housings) or when
        has_mesh is given. Any other kind (a hearth, brazier, fire pit or lamp the builder draws itself) is hasMesh
        when the builder drew something at it: compile() looks for drawn geometry within FIRE_NEAR_R of pos, between
        the floor and FIRE_NEAR_UP over pos, and records hasMesh False (meta 'fixturesUndrawn') only where it finds
        none, so the runtime adds its own housing just to a light with nothing drawn under it. An explicit has_mesh
        is kept as given."""
        lamp_ = None
        drawn = False
        if has_mesh is None:
            has_mesh = False
            if kind == "ceiling" and self.culture not in ELECTRIC_CULTURES and self.culture not in OWN_LAMP_CULTURES:
                cy = min(float(ceil_y if ceil_y is not None else pos[1] + 0.35), float(pos[1]) + 0.6)
                lamp_ = (cy, lamp_kind)           # drawn at compile (a fixture of a room the builder forgets goes)
                has_mesh = True
            elif kind != "ceiling":
                has_mesh = drawn = True           # checked against the drawn geometry at compile (_settle_fixtures)
        self.fixtures.append({"pos": [round(float(v), 4) for v in pos], "floorY": round(float(floor_y if floor_y is not None else self.y0), 4),
                              "ceilY": round(float(ceil_y if ceil_y is not None else pos[1] + 0.35), 4), "hasMesh": has_mesh,
                              "kind": kind, "amp": amp, "range": round(rng, 3), "interior": interior})
        if lamp_ is not None:
            self.fixtures[-1]["_lamp"] = lamp_
        if drawn:
            self.fixtures[-1]["_drawn"] = True

    # -- finishing --------------------------------------------------------------------------------------------------
    def compile(self) -> Dict[str, Any]:
        """Compile the meshes (one primitive per material, triangles sorted by height) and the prototype meta: door
        steps under high sills, fittings out of the door lanes, flues through the roofs, the stairs' walks."""
        if not self._passes_done:
            self._passes_done = True
            tris = self._struct_tris()
            self._door_steps(tris)
            self._resolve_lanes()
            self._settle_fixtures()
            if self._flues:
                self._build_flues(tris)
        prims = self.mb.compile_primitives()
        assert prims, f"{self.key}: no geometry"
        allp = np.vstack([p["pos"] for p in prims])
        lo, hi = allp.min(axis=0), allp.max(axis=0)
        assert abs(float(lo[1])) < 0.005, f"{self.key}: min_y {lo[1]:.4f} != 0 (ground the piece at y = 0)"
        H = float(hi[1])
        out_prims = []
        for p in prims:
            tri = p["idx"].reshape(-1, 3)
            cy = p["pos"][tri].mean(axis=1)[:, 1]
            order = np.argsort(cy, kind="stable")
            tri = tri[order]
            cy = cy[order]
            q = [int(np.searchsorted(cy, H * k / 20.0, side="right")) for k in range(21)]
            q[-1] = len(tri)
            p = dict(p)
            p["idx"] = tri.reshape(-1).astype(np.uint32)
            p["quantiles"] = q
            out_prims.append(p)
        enc = [r for r in self.rooms if r["enclosed"]]
        ib = self._interior_box(lo, hi, H)
        levels = sorted({round(r["box"][1], 1) for r in self.rooms})
        doors = [p_ for p_ in self.portals if p_.get("kind") == "door"]
        windows = [p_ for p_ in self.portals if p_.get("kind") != "door"]
        lighting = {
            "enclosed": bool(enc), "sheltered": not bool(enc), "storeys": max(1, len(levels)),
            "habY0": round(min([r["box"][1] for r in self.rooms], default=self.y0), 4),
            "bounds": [round(float(v), 4) for v in (lo[0], lo[1], lo[2], hi[0], hi[1], hi[2])],
            "interiorBox": [round(v, 4) for v in ib],
            "fixtures": self.fixtures,
            "portals": doors + windows,
            "fountains": [], "flues": self.flues_rec,
        }
        meta = {
            "key": self.key, "v": self.v, "name": self.name,
            "w": round(float(hi[0] - lo[0]), 3), "d": round(float(hi[2] - lo[2]), 3), "h": round(H, 3),
            "native": True, "culture": self.culture, "venue": self.venue, "source": self.source,
            "family": self.family, "types": self.types, "wealth": self.wealth,
            "lighting": lighting, "floraSockets": [], "faunaSockets": [],
            "colliders": self.colliders, "wallProbes": self.wall_probes, "cellGates": self.cell_gates,
            "rooms": self.rooms,
            "doorH": round(min([d_["h"] for d_ in doors], default=self.style.door_h), 3),
        }
        if self.stairs_rec:
            meta["stairs"] = self._stairs_meta()
        if self.io:
            meta["io"] = self.io
        meta.update(self.meta)
        return {"prims": out_prims, "meta": meta}


# the fitted-interior methods are fittings (movable out of door walk lanes at compile; see Piece.fitting)
_FITTING_METHODS = ("counter", "bench", "table", "desk", "shelves", "pigeonholes", "strongbox", "chest", "bed", "bunk",
                    "hearth", "oven_beehive", "kiln", "furnace", "anvil", "forge", "vat", "tun", "still", "pit",
                    "hooks_rail", "block", "rack", "loom", "millstones", "churn", "cheese_rack", "crates", "sacks",
                    "barrel", "trough", "coop", "bier", "stele")


def _as_fitting(fn):
    def run(self, *a, **kw):
        with self.fitting(fn.__name__):
            return fn(self, *a, **kw)
    run.__name__, run.__doc__, run.__wrapped__ = fn.__name__, fn.__doc__, fn
    return run


for _nm in _FITTING_METHODS:
    if hasattr(Piece, _nm):
        setattr(Piece, _nm, _as_fitting(getattr(Piece, _nm)))


def _rect_minus(rects, holes):
    """Rectangles (x0,z0,x1,z1) minus hole rectangles, as a list of disjoint rectangles."""
    out = list(rects)
    for (hx0, hz0, hx1, hz1) in holes:
        nxt = []
        for (x0, z0, x1, z1) in out:
            if hx1 <= x0 or hx0 >= x1 or hz1 <= z0 or hz0 >= z1:
                nxt.append((x0, z0, x1, z1))
                continue
            cx0, cx1 = max(x0, hx0), min(x1, hx1)
            cz0, cz1 = max(z0, hz0), min(z1, hz1)
            if cx0 > x0:
                nxt.append((x0, z0, cx0, z1))
            if cx1 < x1:
                nxt.append((cx1, z0, x1, z1))
            if cz0 > z0:
                nxt.append((cx0, z0, cx1, cz0))
            if cz1 < z1:
                nxt.append((cx0, cz1, cx1, z1))
        out = [r for r in nxt if r[2] - r[0] > 1e-3 and r[3] - r[1] > 1e-3]
    return out


# ----------------------------------------------------------------------------------------------------------------------
# PACK WRITER
# ----------------------------------------------------------------------------------------------------------------------
def _bake_material(spec: PBRMatSpec) -> Tuple[bytes, bytes, bytes]:
    bspec = dataclasses.replace(spec, metallic=1.0 if spec.metallic > 0 else 0.0)
    res = spec.out_res
    out = tp.bake_pbr_textures(bspec, work_res=max(512, res))
    tp._SOURCE_CACHE.clear()          # keep the build lean: one library's maps in memory at a time
    return out


@contextlib.contextmanager
def _file_lock(lock: Path, what: str):
    """An exclusive lock file (several builders at once); a lock older than 300 s was left by a killed builder."""
    t_end = time.time() + 120
    while True:
        try:
            fd = os.open(str(lock), os.O_CREAT | os.O_EXCL | os.O_WRONLY)
            os.write(fd, str(os.getpid()).encode())
            os.close(fd)
            break
        except FileExistsError:
            try:
                if time.time() - lock.stat().st_mtime > 300:
                    lock.unlink()
                    continue
            except FileNotFoundError:
                continue
            assert time.time() < t_end, f"{what} lock {lock} held too long"
            time.sleep(0.25)
    try:
        yield
    finally:
        with contextlib.suppress(FileNotFoundError):
            lock.unlink()


def _write_tex_families(pack: str, fams: Dict[str, Dict[str, Any]], maps: Dict[str, Tuple[bytes, bytes, bytes]],
                        tex_dir: Path) -> None:
    """Merge one pack's families into <tex_dir>/pack.json under a lock: write the maps not there yet, record the pack
    on each of its families, take it off the others, and delete the families (and files) no pack uses any more."""
    tex_dir.mkdir(parents=True, exist_ok=True)
    path = tex_dir / "pack.json"
    with _file_lock(tex_dir / "pack.json.lock", "texDir pack.json"):
        doc = {"what": "native building packs' shared maps (godot/tools/_native_building_kit.py)", "size": 512,
               "build": "native", "families": {}}
        if path.exists():
            doc = json.loads(path.read_text(encoding="utf-8"))
        allf: Dict[str, Any] = doc.setdefault("families", {})
        for fk, F in allf.items():
            if fk not in fams and pack in F.get("packs", []):
                F["packs"] = [q for q in F["packs"] if q != pack]
        for fk, F in fams.items():
            for role, raw in zip(("map", "roughnessMap", "normalMap"), maps[fk]):
                fp = tex_dir / F["files"][role]
                if not fp.exists() or fp.stat().st_size != len(raw):
                    tmp = fp.with_name(fp.name + ".tmp")
                    tmp.write_bytes(raw)
                    os.replace(tmp, fp)
            old = allf.get(fk, {})
            entry = dict(F)
            entry["packs"] = sorted(set(old.get("packs", [])) | {pack})
            allf[fk] = entry
        for fk in [k for k, F in allf.items() if not F.get("packs")]:
            del allf[fk]
        keep = {fn for F in allf.values() for fn in F.get("files", {}).values()}
        for fp in tex_dir.iterdir():   # maps no family names any more (a dropped family, an older naming)
            if fp.suffix in (".jpg", ".png") and fp.name not in keep:
                with contextlib.suppress(FileNotFoundError):
                    fp.unlink()
        doc["families"] = {k: allf[k] for k in sorted(allf)}
        tmpj = path.with_name("pack.json.tmp")
        tmpj.write_bytes((json.dumps(doc, indent=1, allow_nan=False) + "\n").encode("utf-8"))
        os.replace(tmpj, path)


def _check_tex_families(glb_path: Path, tex_dir: Path) -> None:
    """Every material of the GLB names a family of the shared texDir with its three maps on disk; no embedded images."""
    raw = glb_path.read_bytes()
    jl = struct.unpack("<I", raw[12:16])[0]
    g = json.loads(raw[20:20 + jl])
    assert not g.get("images"), f"{glb_path.name}: embedded images (the maps belong in {tex_dir})"
    fams = json.loads((tex_dir / "pack.json").read_text(encoding="utf-8"))["families"]
    for m in g.get("materials", []):
        fk = (m.get("extras") or {}).get("fam", "")
        assert fk in fams, f"{glb_path.name}: material {m.get('name')} names no texDir family ({fk})"
        for role in ("map", "normalMap", "roughnessMap"):
            fn = fams[fk]["files"].get(role, "")
            assert fn and (tex_dir / fn).exists(), f"{glb_path.name}: family {fk} lacks its {role}"


def write_pack(pack: str, pieces: Sequence[Piece], title: Optional[str] = None, culture: Optional[str] = None,
               out_dir: Optional[Path] = None, manifest: bool = True, lineage: str = "native",
               verbose: bool = True) -> Tuple[Path, Path]:
    """Write godot/data/buildings/<pack>.glb + <pack>.glb.json (kit format) and merge the manifest entry."""
    out_dir = Path(out_dir) if out_dir else DATA_BUILDINGS
    out_dir.mkdir(parents=True, exist_ok=True)
    keys = [f"{p.key}#{p.v}" for p in pieces]
    assert len(set(keys)) == len(keys), f"{pack}: duplicate prototype keys {keys}"
    t0 = time.time()
    compiled = []
    for p in pieces:
        c = p.compile()
        compiled.append((p, c))
        if verbose:
            tris = sum(len(pr["idx"]) // 3 for pr in c["prims"])
            print(f"  {p.key}#{p.v}: {tris} tris, {len(c['prims'])} materials, {len(p.portals)} portals, "
                  f"{len(p.colliders)} colliders, {c['meta']['w']}x{c['meta']['d']}x{c['meta']['h']} m")
    # materials
    used: Dict[str, PBRMatSpec] = {}

    def _same(u, sp):
        return (u.lib_id, tuple(u.tint), u.keep, u.tile_m, u.metallic) == \
            (sp.lib_id, tuple(sp.tint), sp.keep, sp.tile_m, sp.metallic)
    for p, c in compiled:
        by_mat = {f"mat_{s_.name}": s_ for s_ in p.mats.values()}
        renamed: Dict[str, PBRMatSpec] = {}
        for pr in c["prims"]:
            m0 = str(pr["material"])
            spec = renamed.get(m0) or by_mat[m0]
            if spec.name in used and not _same(used[spec.name], spec):
                # one name, two specs (a builder's own 'brick' against the kernel's, two pieces): this piece's copy
                # gets its own name ('~' + a hash of the spec; the role is read without it)
                h4 = hashlib.sha1(repr((spec.lib_id, tuple(spec.tint), spec.keep, spec.tile_m, spec.metallic,
                                        spec.rough_bias, spec.out_res)).encode()).hexdigest()[:4]
                spec = dataclasses.replace(spec, name=f"{spec.name}~{h4}")
                renamed[m0] = spec
                if verbose:
                    print(f"  {p.key}: material {m0[4:]} differs from another piece's: written as {spec.name}")
            if m0 in renamed:
                pr["material"] = f"mat_{spec.name}"
                for r_, s_ in list(p.mats.items()):
                    if f"mat_{s_.name}" == m0:
                        p.mats[r_] = spec
            used[spec.name] = spec

    bad = [f"{n} ({sp.lib_id})" for n, sp in used.items() if not lib_ok(sp.lib_id)]
    assert not bad, f"{pack}: library folders without albedo+normal+roughness maps: {bad}"

    bin_chunks: List[bytes] = []
    bvs: List[Dict[str, Any]] = []
    accs: List[Dict[str, Any]] = []
    off = 0

    def add_bv(raw: bytes, target: Optional[int] = None) -> int:
        nonlocal off
        pad = (4 - len(raw) % 4) % 4
        bv = {"buffer": 0, "byteOffset": off, "byteLength": len(raw)}
        if target:
            bv["target"] = target
        bvs.append(bv)
        bin_chunks.append(raw + b"\x00" * pad)
        off += len(raw) + pad
        return len(bvs) - 1

    def add_acc(arr: np.ndarray, ctype: int, atype: str, target: int, minmax: bool = False) -> int:
        bi = add_bv(arr.tobytes(), target)
        a = {"bufferView": bi, "byteOffset": 0, "componentType": ctype, "count": int(arr.shape[0]), "type": atype}
        if minmax:
            a["min"] = [float(v) for v in arr.min(axis=0)]
            a["max"] = [float(v) for v in arr.max(axis=0)]
        accs.append(a)
        return len(accs) - 1

    materials = []
    mat_index: Dict[str, int] = {}
    tex_fams: Dict[str, Dict[str, Any]] = {}
    tex_maps: Dict[str, Tuple[bytes, bytes, bytes]] = {}
    tex_dir = REPO_ROOT / TEX_REL if out_dir == DATA_BUILDINGS else out_dir / "tex"
    for name in sorted(used):
        spec = used[name]
        alb, orm, nrm = _bake_material(spec)
        h8 = hashlib.sha1(alb + orm + nrm).hexdigest()[:8]
        fk = f"{name}.{h8}"

        def ext(b: bytes) -> str:
            return "jpg" if b[:2] == b"\xff\xd8" else "png"
        # files by content alone: the same maps under two cultures' names (bronze, fabric, metal...) are one file
        tex_fams[fk] = {"files": {"map": f"m{h8}.albedo.{ext(alb)}", "roughnessMap": f"m{h8}.orm.{ext(orm)}",
                                  "normalMap": f"m{h8}.normal.{ext(nrm)}"},
                        "lib": spec.lib_id, "scale": [1.0, 1.0], "metal": float(spec.metallic), "normalScale": 1.0,
                        "size": int(spec.out_res), "tint": {"mean": 0.5}, "native": True}
        tex_maps[fk] = (alb, orm, nrm)
        mat_index[f"mat_{name}"] = len(materials)
        materials.append({
            "name": name,
            "pbrMetallicRoughness": {"baseColorFactor": [1.0, 1.0, 1.0, 1.0],
                                     "metallicFactor": float(spec.metallic), "roughnessFactor": 1.0},
            "doubleSided": True,
            "extras": {"lib": spec.lib_id, "fam": fk, "uvMetres": True, "native": True},
        })
        if verbose:
            print(f"  material {name}: {spec.lib_id} -> family {fk} ({len(alb) // 1024} KB albedo)")
    _write_tex_families(pack, tex_fams, tex_maps, tex_dir)

    nodes: List[Dict[str, Any]] = [{"name": pack, "children": []}]
    meshes: List[Dict[str, Any]] = []
    protos: Dict[str, Any] = {}
    total_tris = 0
    for p, c in compiled:
        node_name = f"{p.key}__v{p.v}"
        prims_g = []
        surfaces = []
        for si, pr in enumerate(c["prims"]):
            mname = str(pr["material"])
            a_pos = add_acc(pr["pos"].astype(np.float32), 5126, "VEC3", 34962, True)
            a_nrm = add_acc(pr["nrm"].astype(np.float32), 5126, "VEC3", 34962)
            a_tan = add_acc(pr["tan"].astype(np.float32), 5126, "VEC4", 34962)
            a_uv = add_acc(pr["uv"].astype(np.float32), 5126, "VEC2", 34962)
            idx = pr["idx"]
            a_idx = add_acc(idx.astype(np.uint16) if len(pr["pos"]) <= 65535 else idx.astype(np.uint32),
                            5123 if len(pr["pos"]) <= 65535 else 5125, "SCALAR", 34963)
            nt = len(idx) // 3
            total_tris += nt
            prims_g.append({"attributes": {"POSITION": a_pos, "NORMAL": a_nrm, "TANGENT": a_tan, "TEXCOORD_0": a_uv},
                            "indices": a_idx, "material": mat_index[mname], "mode": 4})
            spec_name = mname[4:]
            role = spec_name.split(".", 1)[1] if "." in spec_name else spec_name
            role = role.split("~", 1)[0]
            q = pr["quantiles"]
            ph = [q[7], q[14] - q[7], nt - q[14]]
            sfam = f"{role}.{spec_name.split('.', 1)[0]}"
            if _thatch_lib(used[spec_name].lib_id) and not sfam.startswith("thatch"):
                sfam = "thatch." + sfam           # towns' KratorKitWalkBoxes leave 'thatch' fams out of the walk boxes
            surfaces.append({"surface": si, "tris": nt, "phases": ph, "fam": sfam,
                             "lib": used[spec_name].lib_id, "glass": False, "emissive": False,
                             "nonStructural": role in p.non_structural, "quantiles": q})
        meshes.append({"name": f"{node_name}_mesh", "primitives": prims_g})
        geo_idx = len(nodes)
        nodes.append({"name": f"{node_name}_geo", "mesh": len(meshes) - 1})
        proto_idx = len(nodes)
        nodes.append({"name": node_name, "children": [geo_idx]})
        nodes[0]["children"].append(proto_idx)
        meta = dict(c["meta"])
        meta["node"] = node_name
        meta["tris"] = sum(s["tris"] for s in surfaces)
        meta["surfaces"] = surfaces
        protos[f"{p.key}#{p.v}"] = {"node": node_name, **{k: v for k, v in meta.items() if k != "node"}}

    gltf = {"asset": {"version": "2.0", "generator": "godot/tools/_native_building_kit.py"}, "scene": 0,
            "scenes": [{"name": pack, "nodes": [0]}], "nodes": nodes, "meshes": meshes, "materials": materials,
            "accessors": accs, "bufferViews": bvs,
            "buffers": [{"byteLength": off}]}
    jb = json.dumps(gltf, separators=(",", ":"), allow_nan=False).encode("utf-8")
    jb += b" " * ((4 - len(jb) % 4) % 4)
    blob = b"".join(bin_chunks)
    glb_path = out_dir / f"{pack}.glb"
    tmp = glb_path.with_suffix(".glb.tmp")
    with open(tmp, "wb") as f:
        f.write(struct.pack("<III", 0x46546C67, 2, 12 + 8 + len(jb) + 8 + len(blob)))
        f.write(struct.pack("<II", len(jb), 0x4E4F534A))
        f.write(jb)
        f.write(struct.pack("<II", len(blob), 0x004E4942))
        f.write(blob)
    os.replace(tmp, glb_path)
    _check_tex_families(glb_path, tex_dir)
    cultures = sorted({p.culture for p in pieces})
    doc = {
        "format": "krator-kit-glb-meta", "version": 1, "kitId": pack, "pack": pack, "native": True,
        "title": title or pack, "cultures": cultures, "texDir": TEX_REL, "glbFile": f"{pack}.glb",
        "bytes": glb_path.stat().st_size, "protoCount": len(protos), "totalTris": total_tris,
        "generator": "godot/tools/_native_building_kit.py", "prototypes": protos,
    }
    check_pack_meta(doc)
    meta_path = out_dir / f"{pack}.glb.json"
    tmpj = meta_path.with_suffix(".json.tmp")
    tmpj.write_bytes((json.dumps(doc, indent=1, allow_nan=False) + "\n").encode("utf-8"))   # LF on every OS
    os.replace(tmpj, meta_path)
    if manifest:
        merge_manifest(pack, pieces, doc, title=title, culture=culture or (cultures[0] if len(cultures) == 1 else "mixed"),
                       lineage=lineage, out_dir=out_dir)
    if verbose:
        print(f"{pack}: {len(protos)} protos, {total_tris} tris, {glb_path.stat().st_size / 1e6:.1f} MB, "
              f"{time.time() - t0:.1f} s -> {glb_path}")
    return glb_path, meta_path


def check_pack_meta(doc: Dict[str, Any]) -> None:
    """The format the loaders and the test rely on (raises AssertionError)."""
    for k in ("format", "version", "kitId", "pack", "texDir", "glbFile", "bytes", "protoCount", "totalTris", "prototypes"):
        assert k in doc, f"pack meta lacks {k}"
    assert doc["format"] == "krator-kit-glb-meta" and doc["texDir"] == TEX_REL
    for pk, pm in doc["prototypes"].items():
        for k in ("node", "key", "v", "w", "d", "h", "tris", "lighting", "surfaces", "native", "culture", "venue", "source"):
            assert k in pm, f"{pk} lacks {k}"
        assert pk == f"{pm['key']}#{pm['v']}"
        L = pm["lighting"]
        for k in ("enclosed", "sheltered", "storeys", "habY0", "bounds", "interiorBox", "fixtures", "portals"):
            assert k in L, f"{pk}.lighting lacks {k}"
        assert abs(L["bounds"][1]) < 0.005, f"{pk}: not grounded (min y {L['bounds'][1]})"
        assert len(L["interiorBox"]) == 6
        assert any(p.get("kind") == "door" for p in L["portals"]), f"{pk}: no door portal"
        assert L["fixtures"], f"{pk}: no fixtures"
        assert pm["tris"] <= 60000, f"{pk}: {pm['tris']} tris (budget ~40k)"
        if pm["venue"] == "workshop":
            assert "io" in pm, f"{pk}: a workshop needs io"


def merge_manifest(pack: str, pieces: Sequence[Piece], doc: Dict[str, Any], title: Optional[str], culture: str,
                   lineage: str = "native", out_dir: Optional[Path] = None) -> None:
    """Merge one pack's entry into <out_dir>/kits-manifest.json under a lock file; other entries are untouched."""
    out_dir = Path(out_dir) if out_dir else DATA_BUILDINGS
    path = out_dir / "kits-manifest.json"
    with _file_lock(out_dir / "kits-manifest.json.lock", "manifest"):
        man = {"format": "krator-kits-manifest", "version": 1, "kits": {}}
        if path.exists():
            man = json.loads(path.read_text(encoding="utf-8"))
        door_hs = [pm.get("doorH", 2.4) for pm in doc["prototypes"].values()]
        entry = {
            "id": pack, "name": title or pack, "culture": culture, "lineage": lineage, "pack": pack,
            "native": True, "defaultDoorH": round(min(door_hs), 3) if door_hs else 2.4, "access": "ground",
            "pieceCount": 0, "tradeCount": 0, "order": [], "trades": {}, "pieces": {},
        }
        for p in pieces:
            pm = doc["prototypes"][f"{p.key}#{p.v}"]
            if p.key in entry["pieces"]:
                entry["pieces"][p.key]["variants"] += 1
                continue
            entry["order"].append(p.key)
            entry["pieces"][p.key] = {"name": p.name, "w": pm["w"], "d": pm["d"], "h": pm["h"], "variants": 1,
                                      "family": p.family, "wealth": p.wealth, "types": p.types, "doorH": pm["doorH"],
                                      "culture": p.culture, "venue": p.venue}
        entry["pieceCount"] = len(entry["order"])
        man.setdefault("kits", {})[pack] = entry
        man["kitCount"] = len(man["kits"])
        man["totalPieces"] = sum(len(k.get("order", [])) for k in man["kits"].values())
        tmp = path.with_suffix(".json.tmp")
        tmp.write_bytes((json.dumps(man, indent=1, sort_keys=False, allow_nan=False) + "\n").encode("utf-8"))
        os.replace(tmp, path)


# ----------------------------------------------------------------------------------------------------------------------
# TRADE LAYER
# ----------------------------------------------------------------------------------------------------------------------
TRADES_TABLES: Dict[str, str] = {
    "iziz-vernacular": "kits/iziz-vernacular/src/74z-vern-trades.js",
    "highlands-republican": "kits/highlands/src/89-hl-trades.js",
    "highlands-rustic": "kits/highlands/src/89-hl-trades.js",
    "dalab": "kits/dalab/src/77-dalab-trades.js",
    "eternian": "kits/eternian/src/68-et-trades.js",
    "xanadu": "kits/xanadu/src/89-xa-trades.js",
    "yuni": "settlements/yuni/src/67-yu-trades.js",
    "hykkousoi": "settlements/ys/src/89x-ys-trades.js",
    "zeijani": "kits/zeijani/src/55-zj-trades.js",
    "eastern-abyssal": "settlements/mungo/src/88d-mungo-trades.js",     # the Mungo are the eastern abyssal people
    "locus": "settlements/locus/src/67-lo-trades.js",
    "yeti": "kits/yeti/src/68-yt-trades.js",
    "lizardmen": "kits/lizardmen/src/59-lz-trades.js",
    "beast-riders": "kits/beast-riders/src/51-br-trades.js",
    "islanders": "kits/islanders/src/68-is-trades.js",
    "voth": "kits/iziz-vernacular/src/74z-vern-trades.js",              # VERN_TRADES' voth: column
    "dasri": "kits/dasri/src/68-ds-trades.js",
    "reedlake": "settlements/reedlake/src/82-rl-trades.js",
    "screamers": "settlements/screamers/src/96s-screamers-trades.js",
    "noahs-regret": "settlements/noahs-regret/src/63-nr-trades.js",
    "port": "kits/port/src/89x-port-trades.js",
    "scyvoi": "kits/scyvoi/src/60-sy-trades.js",
    "ash-nomads": "kits/ash-nomads/src/60-an-trades.js",
    "desert-nomads": "kits/desert-nomads/src/60-dn-trades.js",
    "dilihan": "kits/dilihan/src/73d-dil-trades.js",
    "marr": "kits/marr/src/75m-mar-trades.js",
    "ria": "kits/ria/src/72-ra-trades.js",
}

# trade form -> (census trade name, default io {inputs, outputs, station})
TRADE_IO: Dict[str, Tuple[str, Dict[str, Any]]] = {
    "bakery": ("bakers", {"inputs": ["flour", "water", "salt", "firewood"], "outputs": ["bread", "flatbread"], "station": "oven"}),
    "butcher": ("butchers", {"inputs": ["livestock", "salt"], "outputs": ["meat", "hides", "tallow", "bone"], "station": "butcher_block"}),
    "brewhouse": ("brewers", {"inputs": ["grain", "water", "firewood"], "outputs": ["beer", "spirits"], "station": "mash_tun"}),
    "tannery": ("tanners", {"inputs": ["hides", "bark", "lime", "water"], "outputs": ["leather"], "station": "tan_pit"}),
    "dairy": ("dairymen", {"inputs": ["milk", "salt"], "outputs": ["butter", "cheese"], "station": "churn"}),
    "mill": ("granary keepers and millers", {"inputs": ["grain"], "outputs": ["flour"], "station": "millstones"}),
    "boatyard": ("shipwrights and boatbuilders", {"inputs": ["timber", "pitch", "rope", "iron"], "outputs": ["boat"], "station": "slipway"}),
    "fish_dock": ("fishers", {"inputs": ["salt"], "outputs": ["fish", "salt_fish"], "station": "gutting_table"}),
    "healers": ("healers and nurses", {"inputs": ["herbs", "linen", "spirits"], "outputs": ["care"], "station": "cot"}),
    "funerary_court": ("priests and undertakers", {"inputs": ["linen", "lamp_oil"], "outputs": ["burial"], "station": "bier"}),
    "school": ("teachers and scholars", {"inputs": ["paper", "ink"], "outputs": ["schooling"], "station": "lectern"}),
    "barracks": ("soldiers", {"inputs": ["food", "arms"], "outputs": ["watch"], "station": "armoury_rack"}),
    "warehouse": ("porters and warehousemen", {"inputs": ["goods"], "outputs": ["goods"], "station": "bay"}),
    "orchard_shed": ("orchardmen", {"inputs": ["fruit"], "outputs": ["fruit", "dried_fruit"], "station": "drying_rack"}),
    "mine_head": ("miners", {"inputs": ["tools", "timber", "lamp_oil"], "outputs": ["ore"], "station": "shaft"}),
    "quarry": ("quarrymen and masons", {"inputs": ["tools"], "outputs": ["stone"], "station": "derrick"}),
    "guild_hall": ("guild officers and clerks", {"inputs": ["paper"], "outputs": ["contracts"], "station": "guild_table"}),
    "sty_coop": ("swineherds and duck keepers", {"inputs": ["fodder", "scraps"], "outputs": ["pork", "eggs", "fowl"], "station": "pen"}),
    "smithy": ("smiths and craftsmen", {"inputs": ["iron", "charcoal"], "outputs": ["tools", "iron_goods"], "station": "forge"}),
    "dye_yard": ("weavers and dyers", {"inputs": ["cloth", "dyestuff", "mordant", "water"], "outputs": ["dyed_cloth"], "station": "dye_vat"}),
    "weaver": ("weavers and dyers", {"inputs": ["wool", "yarn"], "outputs": ["cloth"], "station": "loom"}),
    "ferry_stage": ("ferrymen", {"inputs": ["fares"], "outputs": ["crossing"], "station": "ferry_landing"}),
    "market_stall": ("shopkeepers and assistants", {"inputs": ["goods"], "outputs": ["sales"], "station": "stall_counter"}),
    "market_raft": ("shopkeepers and assistants", {"inputs": ["goods"], "outputs": ["sales"], "station": "raft_counter"}),
    "shop": ("shopkeepers and assistants", {"inputs": ["goods"], "outputs": ["sales"], "station": "shop_counter"}),
    "guest": ("innkeepers and grooms", {"inputs": ["food", "fodder"], "outputs": ["lodging"], "station": "hearth"}),
    "warband": ("soldiers", {"inputs": ["food", "arms"], "outputs": ["escort"], "station": "armoury_rack"}),
    "mess": ("innkeepers and servers", {"inputs": ["food", "water", "firewood"], "outputs": ["meals"], "station": "hearth"}),
    "beacon": ("lighthouse keepers", {"inputs": ["lamp_oil", "firewood"], "outputs": ["light"], "station": "beacon_lamp"}),
}
# short / older form names -> their TRADE_IO form
TRADE_IO["sty"] = TRADE_IO["sty_coop"]
TRADE_IO["orchard"] = TRADE_IO["orchard_shed"]
TRADE_IO["lighthouse"] = TRADE_IO["beacon"]
# census names the tables once used (rows renamed to the 44-trade census): looked up under either
_TRADE_ALIASES = {"dairymen": ("dairy and herders",), "granary keepers and millers": ("millers",),
                  "orchardmen": ("orchardists",), "swineherds and duck keepers": ("swineherds and poultry",)}

_TRADES_CACHE: Dict[str, str] = {}


def trades_row(culture: str, trade: str) -> Optional[Dict[str, Any]]:
    """The culture's *_TRADES row for a census trade name, or None: {'trade', 'keys' (every key list in the row:
    keys / iziz / republican / rustic, plus a voth: key), 'note', 'gap', 'na', 'table'}."""
    rel = TRADES_TABLES.get(culture)
    if not rel:
        return None
    path = REPO_ROOT / rel
    if not path.exists():
        return None
    if rel not in _TRADES_CACHE:
        _TRADES_CACHE[rel] = path.read_text(encoding="utf-8", errors="replace")
    txt = _TRADES_CACHE[rel]
    m = None
    for nm in (trade,) + _TRADE_ALIASES.get(trade, ()):
        m = re.search(r"\{\s*trade\s*:\s*['\"]" + re.escape(nm) + r"['\"]", txt)
        if m:
            break
    if not m:
        return None
    # the object runs to its matching brace (strings may hold escaped quotes and braces)
    i, depth, q = m.start(), 0, None
    while i < len(txt):
        ch = txt[i]
        if q:
            if ch == "\\":
                i += 2
                continue
            if ch == q:
                q = None
        elif ch in "'\"`":
            q = ch
        elif ch == "{":
            depth += 1
        elif ch == "}":
            depth -= 1
            if depth == 0:
                break
        i += 1
    body = txt[m.start():i + 1]
    strq = r"'((?:[^'\\]|\\.)*)'|\"((?:[^\"\\]|\\.)*)\""

    def field(name):
        fm = re.search(r"\b" + name + r"\s*:\s*(?:" + strq + ")", body)
        if not fm:
            return None
        v = fm.group(1) if fm.group(1) is not None else fm.group(2)
        return v.replace("\\'", "'").replace('\\"', '"')

    keys: List[str] = []
    for am in re.finditer(r"\b(keys|iziz|republican|rustic|civic_keys)\s*:\s*\[(.*?)\]", body, re.S):
        keys += re.findall(r"['\"]([A-Za-z0-9_\-]+)['\"]", am.group(2))
    vk = field("voth")
    if vk and re.fullmatch(r"[A-Za-z0-9_\-]+", vk):
        keys.append(vk)
    if culture == "voth":                        # the Voth read only their own column (a key, or a plain note)
        keys = [vk] if vk and re.fullmatch(r"[A-Za-z0-9_\-]+", vk) else []
        return {"trade": trade, "keys": keys, "note": (vk if keys == [] and vk else ""), "gap": field("gap"),
                "na": field("na"), "table": rel}
    return {"trade": trade, "keys": keys, "note": field("note") or "", "gap": field("gap"), "na": field("na"), "table": rel}


def trade_io(culture: str, form: str, ruling: Optional[str] = None, **extra) -> Dict[str, Any]:
    """The io record for a trade form in a culture: the TRADE_IO default (census trade, inputs, outputs, station)
    plus the culture's *_TRADES row (keys, note, table) when one exists; `extra` overrides."""
    if form not in TRADE_IO:
        print(f"  WARNING trade_io: no TRADE_IO entry for form '{form}': io carries the form name only")
    trade, base = TRADE_IO.get(form, (form, {"inputs": [], "outputs": [], "station": form}))
    io = {"ruling": ruling or "tools/trades_census.json (44-trade Voth census)", "trade": trade,
          "inputs": list(base["inputs"]), "outputs": list(base["outputs"]), "station": base["station"]}
    row = trades_row(culture, trade)
    if row:
        io["tradesTable"] = row["table"]
        io["tradesKeys"] = row["keys"]
        if row["note"]:
            io["tradesNote"] = row["note"]
        if row.get("gap"):
            io["tradesGap"] = row["gap"]
    io.update(extra)
    return io


def _src(culture: str, form: str) -> str:
    return f"KIT-RIDE-ALONG-BUILDINGS.md (core trade closures, {culture}); trade form {form}"


@dataclasses.dataclass
class Shell:
    """What build_shell made: the inner rectangle (the rooms' floor area), floor ys and the door portal."""
    x0: float
    z0: float
    x1: float
    z1: float
    floors: List[float]
    top: float
    ox0: float
    oz0: float
    ox1: float
    oz1: float


def build_shell(p: Piece, w: float, d: float, storeys: int = 1, roof: Optional[str] = None,
                front: Optional[Sequence[Opening]] = None, back: Sequence[Opening] = (), left: Sequence[Opening] = (),
                right: Sequence[Opening] = (), storey_h: Optional[float] = None, stair: Optional[Dict[str, Any]] = None,
                roof_axis: Optional[str] = None, cx: float = 0.0, cz: float = 0.0, windows: bool = True,
                room_name: str = "hall", plinth: bool = True, fixtures: int = 0, roof_role: str = "roof",
                ladder: Optional[bool] = None) -> Shell:
    """A culture-styled rectangular shell (plinth, walls with the front door and windows, upper floors with a stair,
    the style's roof, cornice/band ornament) of OUTER size w x d centred at (cx, cz); records the rooms. Returns the
    Shell (inner rectangle, floor ys). Trade templates build on it; builders may too. On battered walls the flat roof,
    cornice and bands follow the lean (Piece.roof_flat / cornice / band read the walls). roof_role: the roof covering's
    material role ('thatch' for a thatched roof). ladder: lean a pole ladder up the front to a flat roof terrace
    (default: the style's `ladders`, the Kimr pueblos)."""
    st = p.style
    t = st.wall_t
    roof = roof or st.roof
    sh = storey_h or st.storey_h
    fr = list(front) if front is not None else [Opening(0.0, kind="door")]
    if True:
        # the ground storey must clear every opening's head (+0.4 m lintel/arch); doors default to the style's door_h
        def _top(o: Opening) -> float:
            if o.kind == "window":
                return (o.sill or st.window[2]) + (o.h or st.window[1])
            dh = st.door_h if o.kind != "gate" else max(st.door_h, 2.6)
            return o.sill + (o.h or dh) + (0.0 if (o.arch == "flat" or not st.arch_doors) else 0.0)
        sh = max([sh, st.door_h + 0.45] + [_top(o) + 0.4 for o in list(fr) + list(back) + list(left) + list(right)])
    ox0, oz0, ox1, oz1 = cx - w / 2, cz - d / 2, cx + w / 2, cz + d / 2
    x0, z0, x1, z1 = ox0 + t / 2, oz0 + t / 2, ox1 - t / 2, oz1 - t / 2   # centre line
    ix0, iz0, ix1, iz1 = ox0 + t, oz0 + t, ox1 - t, oz1 - t               # inner faces
    if plinth:
        p.ground_slab(ox0 - 0.15, oz0 - 0.15, ox1 + 0.15, oz1 + 0.15)
    y0 = p.y0
    # upper storeys: 2.2 m headroom over the floor slab and room for a window row
    uh = max(st.upper_h, 2.65, (st.window[2] + st.window[1] + 0.4) if windows and st.window[0] > 0 else 0.0)
    floors = [y0]
    for i in range(1, storeys):
        floors.append(floors[-1] + (sh if i == 1 else uh))
    top = floors[-1] + (sh if storeys == 1 else uh)
    # stairs: stair = {'x','z','dir','w'} -- the foot of the first flight (inside the shell); each further flight is
    # offset sideways by w + 0.15 so flights never overlap. The wells are cut from the upper floors.
    holes_by_floor: Dict[int, List[Tuple[float, float, float, float]]] = {}
    if stair and storeys > 1:
        dvx, dvz = {"+x": (1, 0), "-x": (-1, 0), "+z": (0, 1), "-z": (0, -1)}[stair["dir"]]
        for i in range(1, storeys):
            off = (i - 1) * (stair["w"] + 0.15)
            fx = stair["x"] + (abs(dvz) * off)
            fz = stair["z"] + (abs(dvx) * off)
            res = p.stairs(fx, fz, stair["dir"], stair["w"], floors[i - 1], floors[i])
            ex_, ez_ = res["top"]
            fl_ = (min(fx, ex_) - (stair["w"] / 2 if dvz else 0.0), min(fz, ez_) - (stair["w"] / 2 if dvx else 0.0),
                   max(fx, ex_) + (stair["w"] / 2 if dvz else 0.0), max(fz, ez_) + (stair["w"] / 2 if dvx else 0.0))
            assert ix0 - 0.06 <= fl_[0] and fl_[2] <= ix1 + 0.06 and iz0 - 0.06 <= fl_[1] and fl_[3] <= iz1 + 0.06, \
                f"{p.key}: stair flight {i} ({fl_}) leaves the shell"
            hx0, hz0, hx1, hz1 = max(res["hole"][0], ix0), max(res["hole"][1], iz0), min(res["hole"][2], ix1), min(res["hole"][3], iz1)
            holes_by_floor[i] = [(hx0, hz0, hx1, hz1)]
            p.balustrade((hx0, hz0) if dvz else (hx0, hz1), (hx0, hz1) if dvz else (hx1, hz1), floors[i])

    def win_row(length: float, avoid: Sequence[Opening], y_off: float = 0.0) -> List[Opening]:
        if not windows or st.window[0] <= 0:
            return []
        ww = st.window[0]
        n = max(0, int((length - 1.2) / (ww + 1.6)))
        out = []
        for i in range(n):
            u = -length / 2 + (length) * (i + 0.5) / n
            if any(abs(u - o.u) < (o.w or st.door_w) / 2 + ww / 2 + 0.6 for o in avoid):
                continue
            out.append(Opening(u, kind="window", sill=st.window[2] + y_off))
        return out

    sides = {"front": fr + win_row(x1 - x0, fr), "back": list(back) + win_row(x1 - x0, back),
             "left": list(left) + win_row(z1 - z0, left), "right": list(right) + win_row(z1 - z0, right)}
    # walls are built one storey band at a time, so every storey gets its own row of windows
    bands = floors[1:] + [top]
    bat = None if storeys == 1 else 0.0          # battered faces only on single-storey shells (no ledges at floors)
    p.rect_walls(x0, z0, x1, z1, bands[0] - y0, sides=sides, batter=bat)
    for i, fy in enumerate(floors[1:], start=1):
        up = {"front": win_row(x1 - x0, []), "back": win_row(x1 - x0, []), "left": win_row(z1 - z0, []),
              "right": win_row(z1 - z0, [])}
        p.rect_walls(x0, z0, x1, z1, bands[i] - fy, sides=up, y0=fy, probe=False, batter=bat)
    # the ground room first (rooms[0] of a shell piece is its ground floor: the shots' interior eye, the main door)
    p.room(room_name, ix0, iz0, ix1, iz1, y0, (floors[1] - 0.2) if storeys > 1 else top - 0.02, fixtures=max(1, fixtures or int(w * d / 30) + 1))
    for i, fy in enumerate(floors[1:], start=1):
        p.floor(ix0, iz0, ix1, iz1, fy, holes=holes_by_floor.get(i, []))
        p.room(f"{room_name}_{i}", ix0, iz0, ix1, iz1, fy, (floors[i + 1] if i + 1 < len(floors) else top) - 0.2,
               fixtures=max(1, fixtures))
    # roof
    rr = roof_role
    if roof == "flat":
        p.roof_flat(ox0, oz0, ox1, oz1, top, role=rr)
        if st.cornice:
            p.cornice(ox0, oz0, ox1, oz1, top - 0.25)
    elif roof == "gable":
        ax = roof_axis or ("x" if w >= d else "z")
        p.roof_gable(ox0, oz0, ox1, oz1, top, axis=ax, role=rr)
    elif roof == "hip":
        p.roof_hip(ox0, oz0, ox1, oz1, top, role=rr)
    elif roof == "shed":
        p.roof_shed(ox0, oz0, ox1, oz1, top, high="back", role=rr)
    elif roof == "vault":
        p.roof_vault(ox0, oz0, ox1, oz1, top, axis=roof_axis or ("x" if w >= d else "z"), role=rr)
    elif roof == "dome":
        p.roof_flat(ox0, oz0, ox1, oz1, top, parapet=st.parapet_h)
        p.roof_dome(cx, cz, min(w, d) * 0.32, top + 0.25, drum_h=0.6, role=rr)
    elif roof == "cone":
        p.roof_flat(ox0, oz0, ox1, oz1, top, parapet=0.0, role=rr)
    else:
        p.roof_gable(ox0, oz0, ox1, oz1, top, axis=roof_axis or ("x" if w >= d else "z"), role=rr)
    if (st.ladders if ladder is None else ladder) and roof in ("flat", "dome") and w >= 4.5:
        # a pueblo pole ladder up the front wall's right end to the terrace (poles 0.9 m past the parapet)
        lx = ox1 - 0.8
        lz = oz1 + 0.32
        p.ladder(lx, lz, 0.0, top + max(st.parapet_h, 0.0) + 0.9, ry=0.0, w=0.5)
    if st.ornament and roof in ("flat", "dome"):
        p.band(ox0, oz0, ox1, oz1, top - 0.75, 0.32)
    elif st.ornament and st.cornice:
        p.band(ox0, oz0, ox1, oz1, top - 0.42, 0.24)
    return Shell(ix0, iz0, ix1, iz1, floors, top, ox0, oz0, ox1, oz1)


def _new(key: str, culture: str, form: str, venue: str = "workshop", **kw) -> Piece:
    st = kw.pop("style", None) or style(culture)
    p = Piece(key, st, venue, kw.pop("source", None) or _src(culture, form), v=kw.pop("v", 0), name=kw.pop("name", None),
              family=kw.pop("family", form), types=kw.pop("types", [form]), wealth=kw.pop("wealth", 0.5))
    if venue == "workshop" or form in TRADE_IO:
        p.io = trade_io(culture, form, kw.pop("ruling", None))
    return p


def trade_bakery(key: str, culture: str, w: float = 9.0, d: float = 7.0, **kw) -> Piece:
    """Bakehouse: shop counter at the front, kneading table and flour bins, one or two beehive ovens at the back,
    peel, bread shelves, firewood stack."""
    p = _new(key, culture, "bakery", **kw)
    s = build_shell(p, w, d, roof=kw.get("roof"), room_name="bakehouse", fixtures=2)
    y = p.y0
    p.oven_beehive(s.x1 - 1.4, s.z0 + 1.4, r=1.0, ry=-math.pi / 4)
    if w > 8:
        p.oven_beehive(s.x0 + 1.4, s.z0 + 1.4, r=0.9, ry=math.pi / 4)
    p.table(0.0, (s.z0 + s.z1) / 2 - 0.3, 2.0, 0.9)
    # the shop counter beside the door's walk lane (door at u = 0: clear of x in +-(door/2 + 0.42 m lane))
    cl = max(1.0, min(2.6, s.x1 - 0.3 - 1.05))
    p.counter(1.05 + cl / 2, s.z1 - 1.3, cl, 0.6, 1.0, ry=0.0, y=y)
    p.shelves(s.x0 + 0.25, (s.z0 + s.z1) / 2 + 0.6, 1.6, 0.4, 1.8, ry=math.pi / 2, goods="none", n=4)
    p.sacks(s.x0 + 0.5, s.z1 - 1.5, 4)
    p.crates((s.x0 + s.x1) / 2 + 1.4, s.z0 + 0.6, 2, s=0.5)
    return p


def trade_butcher(key: str, culture: str, w: float = 8.0, d: float = 6.5, **kw) -> Piece:
    """Butcher's shop: open-front counter, hooks rail with joints, blocks, salting trough, hide pile, back cold room."""
    p = _new(key, culture, "butcher", **kw)
    s = build_shell(p, w, d, roof=kw.get("roof"), front=[Opening(-1.2, kind="door"), Opening(1.6, w=1.8, h=1.4, sill=0.9, kind="window", shutters=True)],
                    back=[Opening(-(w / 2 - 1.8), kind="door")], room_name="shop")
    y = p.y0
    p.counter(1.4, s.z1 - 1.0, 2.4, 0.7, 0.95)
    p.hooks_rail((s.x0 + 0.5, y + 2.4, s.z0 + 0.6), (s.x1 - 0.5, y + 2.4, s.z0 + 0.6), n=7, carcass=3)
    p.block(-1.0, (s.z0 + s.z1) / 2)
    p.block(1.2, (s.z0 + s.z1) / 2 - 0.3)
    p.trough(s.x0 + 0.7, (s.z0 + s.z1) / 2 + 0.4, 1.4, ry=math.pi / 2)
    p.box("hide", (s.x1 - 0.7, y + 0.15, (s.z0 + s.z1) / 2 + 0.6), (0.9, 0.3, 1.1), chamfer=True)
    return p


def trade_brewhouse(key: str, culture: str, w: float = 11.0, d: float = 8.0, still: bool = True, **kw) -> Piece:
    """Brewhouse/still-house: mash tun with a copper over its hearth, fermenting tuns, a pot still with its worm tub,
    a cask rack."""
    p = _new(key, culture, "brewhouse", **kw)
    s = build_shell(p, w, d, roof=kw.get("roof"), back=[Opening(0.0, kind="door", out=1)], room_name="brewhouse", fixtures=2)
    p.tun(s.x0 + 1.3, s.z0 + 1.3, 0.9, 1.3)
    p.tun(s.x0 + 1.3, s.z1 - 1.4, 0.85, 1.4)
    p.tun(s.x0 + 3.3, s.z0 + 1.3, 0.8, 1.3)
    if still:
        p.still(s.x1 - 2.6, s.z0 + 1.2, ry=0.0)
    for i in range(3):
        p.barrel(s.x1 - 0.6, s.z1 - 0.8 - 0.75 * i)
    p.tun(1.0, s.z1 - 1.0, 0.45, 2.0, ry=0.0, lying=True)
    return p


def trade_tannery(key: str, culture: str, w: float = 14.0, d: float = 11.0, **kw) -> Piece:
    """Tannery: a walled yard of tan/lime pits and a hide rack, with a beam house (fleshing beams, bark store)."""
    p = _new(key, culture, "tannery", **kw)
    st = p.style
    p.ground_slab(-w / 2, -d / 2, w / 2, d / 2, h=0.08, role="paving", top_role=None)
    hd = 5.0
    s = build_shell(p, w, hd, cx=0.0, cz=-d / 2 + hd / 2, plinth=False, roof=kw.get("roof") or ("shed" if st.roof in ("flat",) else st.roof),
                    front=[Opening(-w / 4, kind="door")], room_name="beam_house")
    p.compound_wall(-w / 2 + st.wall_t * 0.4, -d / 2 + hd, w / 2 - st.wall_t * 0.4, d / 2 - st.wall_t * 0.4, 2.4,
                    gates={"front": [Opening(0.0, kind="gate")]}, skip=("back",))
    # three pit columns clear of the beam house door's lane (x = -w/4) and the gate's (x = 0): pit half 0.9 + the
    # 0.42 m lane + 0.1 m
    cols: List[float] = []
    xc = -w / 2 + 1.3
    while xc < w / 2 - 4.2 and len(cols) < 3:
        if abs(xc + w / 4) >= 1.42 + 0.5 and abs(xc) >= 1.42 and (not cols or xc - cols[-1] >= 2.2):
            cols.append(xc)
        xc += 0.05
    for xc in cols:
        for j in range(2):
            p.pit(xc, -d / 2 + hd + 1.6 + j * 2.0, 1.8, 1.4, 0.65)
    p.rack(w / 2 - 2.0, d / 2 - 1.6, 2.4, 2.0, ry=math.pi / 2, hangs="hide")
    p.rack(w / 2 - 3.4, d / 2 - 1.6, 2.4, 2.0, ry=math.pi / 2, hangs="hide")
    p.table(s.x0 + 1.6, (s.z0 + s.z1) / 2, 1.8, 0.6, 0.95)
    p.sacks(s.x1 - 1.4, s.z0 + 0.4, 4)
    p.room("yard", -w / 2, -d / 2 + hd, w / 2, d / 2, p.y0, p.y0 + 3.0, enclosed=False, fixtures=0)
    return p


def trade_dairy(key: str, culture: str, w: float = 9.0, d: float = 7.0, **kw) -> Piece:
    """Dairy: churn room (churns, setting pans on a table, a cooling trough) and a cheese room behind a partition."""
    p = _new(key, culture, "dairy", **kw)
    s = build_shell(p, w, d, roof=kw.get("roof"), room_name="churn_room")
    mz = (s.z0 + s.z1) / 2 - 0.4
    p.wall((s.x0, mz), (s.x1, mz), s.top - p.y0 - 0.02, t=0.15, openings=[Opening(0.0, kind="door", w=1.0, out=-1, approach=1.2, inside=1.2)], role="wall_in", probe=False)
    for i in range(3):
        p.churn(s.x0 + 0.8 + i * 0.7, s.z1 - 0.6)
    p.table(1.2, (mz + s.z1) / 2 + 0.2, 1.8, 0.8)
    p.trough(s.x1 - 0.6, (mz + s.z1) / 2, 1.4, ry=math.pi / 2)
    p.cheese_rack(-1.0, s.z0 + 0.4, 2.4)
    p.cheese_rack(1.8, s.z0 + 0.4, 1.8)
    p.room("cheese_room", s.x0, s.z0, s.x1, mz - 0.08, p.y0, s.top - 0.02)
    return p


def trade_mill(key: str, culture: str, w: float = 9.0, d: float = 8.0, wheel: bool = True, **kw) -> Piece:
    """Watermill: two storeys (stone floor above, meal floor below is folded into one tall hall with a hurst), the
    millstones on the hurst, sack hoist, and a waterwheel on the side wall (the race is the town's to lay)."""
    p = _new(key, culture, "mill", **kw)
    s = build_shell(p, w, d, roof=kw.get("roof"), storey_h=p.style.storey_h + 1.2, room_name="mill_floor",
                    right=[Opening(0.0, w=0.6, h=0.6, sill=1.2, kind="window")])
    p.millstones(0.5, (s.z0 + s.z1) / 2 - 0.3, 0.7)
    p.sacks(s.x0 + 0.8, s.z1 - 1.4, 6)
    p.ladder(s.x0 + 0.6, s.z0 + 0.8, p.y0, s.top - 0.3)
    if wheel:
        p.waterwheel(s.ox1 + 0.6, (s.z0 + s.z1) / 2, r=2.0, w=0.8, axis="x", y=0.0)
    return p


def trade_boatyard(key: str, culture: str, w: float = 16.0, d: float = 20.0, **kw) -> Piece:
    """Boatyard: an open-sided building shed over a slipway with a hull on the stocks, a loft-store and a saw pit."""
    p = _new(key, culture, "boatyard", **kw)
    st = p.style
    p.ground_slab(-w / 2, -d / 2, w / 2, d / 2, h=0.1, role="paving", top_role=None)
    sx0, sx1 = -w / 2 + 1.0, w / 2 - 5.0
    sz0, sz1 = -d / 2 + 1.0, d / 2 - 0.5
    hpost = st.storey_h + 1.6
    # the shed roofs the back half of the slipway; the hull on the stocks runs out from under it toward the water
    # (+z), so its frames show
    zr = sz0 + 0.5 * (sz1 - sz0)
    for zz in np.linspace(sz0, zr, 3):
        for xx in (sx0, sx1):
            p.post(xx, zz, hpost, 0.24)
    p.roof_gable(sx0 - 0.12, sz0 - 0.12, sx1 + 0.12, zr + 0.12, p.y0 + hpost, axis="z", fill=(False, False))
    p.slipway(sx0 + 1.0, sz0, sx1 - 1.0, sz1)
    hl = min(11.0, sz1 - sz0 - 3)
    p.hull_frame((sx0 + sx1) / 2, min(zr + 0.6, sz1 - hl / 2 - 0.5), l=hl, b=2.6)
    # store/office with door: a small enclosed room
    ws = build_shell(p, 4.4, 6.0, cx=w / 2 - 2.4, cz=-d / 2 + 3.4, plinth=False, roof="shed" if st.roof == "flat" else st.roof,
                     front=[Opening(0.0, kind="door")], room_name="loft_store", windows=False)
    p.shelves(ws.x0 + 0.25, (ws.z0 + ws.z1) / 2, 2.4, 0.4, 2.0, ry=math.pi / 2, goods="none")
    p.box("timber", (w / 2 - 2.4, p.y0 + 0.3, d / 2 - 3.0), (0.9, 0.6, 3.0))
    p.room("shed", sx0, sz0, sx1, zr, p.y0, p.y0 + hpost, enclosed=False, fixtures=2)
    return p


def trade_fish_dock(key: str, culture: str, w: float = 10.0, d: float = 14.0, deck_y: float = 1.2, **kw) -> Piece:
    """Fish dock: a deck on piles running out (toward +z) with a gutting shed (tables, salting troughs, drying racks,
    barrels) at its root, steps up from the ground."""
    p = _new(key, culture, "fish_dock", **kw)
    p.deck(-w / 2, -d / 2, w / 2, d / 2, deck_y)
    p.y0 = deck_y
    p.stairs(0.0, -d / 2 - 1.9, "+z", 1.6, 0.0, deck_y)
    s = build_shell(p, w - 1.0, 6.0, cx=0.0, cz=-d / 2 + 3.4, plinth=False, roof=kw.get("roof") or ("shed" if p.style.roof == "flat" else p.style.roof),
                    front=[Opening(0.0, kind="door", w=1.8)], back=[Opening(0.0, kind="door")], room_name="gutting_shed")
    p.table(-1.5, (s.z0 + s.z1) / 2, 2.2, 0.8, 0.9)
    p.table(1.5, (s.z0 + s.z1) / 2, 2.2, 0.8, 0.9)
    p.trough(s.x0 + 0.6, s.z0 + 1.0, 1.4, ry=math.pi / 2)
    for i in range(3):
        p.barrel(s.x1 - 0.5, s.z0 + 0.6 + 0.7 * i)
    p.rack(-2.0, d / 2 - 2.0, 2.6, 1.9, hangs="hide")
    p.rack(2.0, d / 2 - 2.0, 2.6, 1.9, hangs="hide")
    for xx in (-w / 2 + 0.3, w / 2 - 0.3):
        p.post(xx, d / 2 - 0.3, 1.2, 0.2, y0=deck_y)
    return p


def trade_healers(key: str, culture: str, w: float = 12.0, d: float = 9.0, **kw) -> Piece:
    """House of healing: a ward of cots, an apothecary (jar shelves, mortar table), a washing basin, a hearth."""
    p = _new(key, culture, "healers", venue="healers", **kw)
    s = build_shell(p, w, d, roof=kw.get("roof"), room_name="ward", fixtures=2)
    for i in range(4):
        p.bed(s.x0 + 1.2 + i * 1.6, s.z0 + 1.3, ry=0.0)
    p.shelves(s.x1 - 0.25, (s.z0 + s.z1) / 2, 2.2, 0.4, 2.0, ry=-math.pi / 2, goods="jars")
    p.table(s.x1 - 1.6, s.z1 - 1.6, 1.4, 0.8)
    p.trough(s.x0 + 0.6, s.z1 - 1.6, 1.2, ry=math.pi / 2)
    p.hearth(0.0, s.z0 + 0.6 if w < 10 else s.z0 + 4.0, 1.2, 0.8, hood=False)
    return p


def trade_funerary_court(key: str, culture: str, w: float = 14.0, d: float = 12.0, **kw) -> Piece:
    """Funerary court: a walled court with stelae and a mortuary chapel (bier, lamp niches, offering table)."""
    p = _new(key, culture, "funerary_court", venue="funerary_court", **kw)
    st = p.style
    p.ground_slab(-w / 2, -d / 2, w / 2, d / 2, h=0.1, role="paving", top_role=None)
    cd = 5.5
    s = build_shell(p, w * 0.6, cd, cx=0.0, cz=-d / 2 + cd / 2, plinth=False, roof=kw.get("roof"), room_name="chapel")
    p.compound_wall(-w / 2 + 0.2, -d / 2 + cd, w / 2 - 0.2, d / 2 - 0.2, 2.6, gates={"front": [Opening(0.0, kind="gate")]},
                    skip=("back",))
    p.bier(0.0, (s.z0 + s.z1) / 2, ry=math.pi / 2)
    p.table(0.0, s.z0 + 0.6, 1.4, 0.5, 0.9)
    for i in range(5):
        p.stele(-w / 2 + 1.6 + i * (w - 3.2) / 4, d / 2 - 1.2, 1.6 + 0.3 * (i % 2))
    p.room("court", -w / 2, -d / 2 + cd, w / 2, d / 2, p.y0, p.y0 + 3.0, enclosed=False, fixtures=0)
    _ = st
    return p


def trade_school(key: str, culture: str, w: float = 11.0, d: float = 8.0, **kw) -> Piece:
    """School: rows of benches and writing boards facing the master's dais and lectern, a book press."""
    p = _new(key, culture, "school", venue="school", **kw)
    s = build_shell(p, w, d, roof=kw.get("roof"), room_name="schoolroom", fixtures=2)
    p.dais(0.0, s.z0 + 1.0, 3.0, 1.6, 0.3, steps=True)
    p.desk(0.0, s.z0 + 1.0, 1.2, 0.6, y=p.y0 + 0.3, papers=True)
    for r in range(3):
        zz = s.z0 + 3.2 + r * 1.3
        if zz > s.z1 - 1.0:
            break
        p.table(-1.8, zz, 2.6, 0.5, 0.7)
        p.table(1.8, zz, 2.6, 0.5, 0.7)
        p.bench(-1.8, zz + 0.55, 2.6, 0.35, 0.42)
        p.bench(1.8, zz + 0.55, 2.6, 0.35, 0.42)
    p.shelves(s.x0 + 0.25, (s.z0 + s.z1) / 2, 2.0, 0.4, 2.0, ry=math.pi / 2, goods="ledgers")
    return p


def trade_barracks(key: str, culture: str, w: float = 14.0, d: float = 8.0, **kw) -> Piece:
    """Barracks: a dormitory of bunks, an armoury rack of pole arms, a mess table and a hearth."""
    p = _new(key, culture, "barracks", venue="barracks", **kw)
    s = build_shell(p, w, d, roof=kw.get("roof"), room_name="dormitory", fixtures=3)
    n = int((s.x1 - s.x0 - 1.0) / 1.5)
    for i in range(n):
        p.bunk(s.x0 + 1.0 + i * 1.5, s.z0 + 1.1)
    p.table(-1.0, s.z1 - 1.6, 3.0, 0.9)
    p.bench(-1.0, s.z1 - 2.25, 3.0)
    p.bench(-1.0, s.z1 - 0.95, 3.0)
    p.rack(s.x1 - 0.5, s.z1 - 1.6, 1.8, 2.0, ry=math.pi / 2)
    for i in range(6):
        p.tube("timber", (s.x1 - 0.42, p.y0 + 0.05, s.z1 - 2.3 + i * 0.28), (s.x1 - 0.46, p.y0 + 2.4, s.z1 - 2.3 + i * 0.28), 0.02, n=4)
    p.hearth(s.x0 + 0.8, s.z1 - 1.4, 1.0, 0.7, ry=math.pi / 2, hood=False)
    return p


def trade_warehouse(key: str, culture: str, w: float = 16.0, d: float = 10.0, **kw) -> Piece:
    """Warehouse: one tall bay with a wide cart door, a loft on posts reached by a stair, crates, sacks, barrels and
    a tally desk."""
    p = _new(key, culture, "warehouse", venue="warehouse", **kw)
    s = build_shell(p, w, d, roof=kw.get("roof"), storey_h=max(p.style.storey_h + 1.4, 5.0),     # loft: 2.2 m clear
                    front=[Opening(0.0, kind="gate", w=2.8, h=3.0)],
                    room_name="bay", fixtures=3)
    ly = p.y0 + 2.8
    lx0 = s.x0
    lx1 = s.x0 + (s.x1 - s.x0) * 0.4
    p.box("plank", ((lx0 + lx1) / 2, ly - 0.08, (s.z0 + s.z1) / 2), (lx1 - lx0, 0.16, s.z1 - s.z0))
    for zz in (s.z0 + 0.3, s.z1 - 0.3):
        p.post(lx1 - 0.1, zz, 2.64, 0.22)
    p.balustrade((lx1 - 0.05, s.z0 + 1.4), (lx1 - 0.05, s.z1 - 0.2), ly)
    n_st = int(math.ceil((ly - p.y0) / 0.19))
    p.stairs(lx1 + 0.05 + n_st * 0.28, s.z0 + 0.7, "-x", 1.0, p.y0, ly)   # top step lands on the loft edge
    p.crates(lx1 + 2.0, s.z1 - 1.2, 5)
    p.sacks(s.x1 - 2.4, s.z0 + 2.2, 6)
    for i in range(4):
        p.barrel(s.x1 - 0.6, s.z1 - 0.8 - 0.75 * i)
    p.crates((lx0 + lx1) / 2, (s.z0 + s.z1) / 2, 4, y=ly)
    p.desk(s.x1 - 1.6, s.z1 - 3.6, 1.2, 0.6)
    return p


def trade_orchard_shed(key: str, culture: str, w: float = 8.0, d: float = 6.0, **kw) -> Piece:
    """Orchard/packing shed: open-fronted lean-to with drying racks, fruit crates, a fruit press, ladders."""
    p = _new(key, culture, "orchard_shed", **kw)
    s = build_shell(p, w, d, roof=kw.get("roof") or "shed", front=[Opening(0.0, kind="arch", w=min(4.0, w - 2.2), h=p.style.door_h, arch="flat")],
                    room_name="packing_shed")
    for i in range(2):
        p.rack(s.x0 + 1.4 + i * 2.0, s.z0 + 0.6, 1.6, 1.8, hangs="fabric", n=4)
    p.crates(s.x1 - 1.6, s.z1 - 1.0, 5, s=0.5)
    p.vat(s.x1 - 1.0, s.z0 + 1.0, 0.5, 0.8)
    p.ladder(s.x0 + 0.4, s.z1 - 0.8, p.y0, p.y0 + 2.6, ry=0.3)
    return p


def trade_mine_head(key: str, culture: str, w: float = 14.0, d: float = 12.0, **kw) -> Piece:
    """Mine head: shaft collar and headframe with winding wheel, a winding house (windlass drum), an ore bin, a lamp
    room/office."""
    p = _new(key, culture, "mine_head", **kw)
    p.ground_slab(-w / 2, -d / 2, w / 2, d / 2, h=0.1, role="paving", top_role=None)
    p.headframe(-w / 4, d / 4 - 1.0, h=6.5, shaft=2.0)
    s = build_shell(p, 6.0, 5.0, cx=w / 2 - 3.4, cz=-d / 2 + 2.9, plinth=False, roof=kw.get("roof"),
                    front=[Opening(0.0, kind="door")], room_name="winding_house")
    p.mb.add_cylinder("timber", 0.45, 0.45, 2.0, n_seg=14, center=((s.x0 + s.x1) / 2, p.y0 + 1.0, (s.z0 + s.z1) / 2),
                      rot=rot_z(math.pi / 2))
    for sx in (-1.1, 1.1):
        p.box("timber", ((s.x0 + s.x1) / 2 + sx, p.y0 + 0.5, (s.z0 + s.z1) / 2), (0.2, 1.0, 0.8))
    p.shelves(s.x0 + 0.25, s.z0 + 1.6, 1.6, 0.35, 1.8, ry=math.pi / 2, goods="jars")
    p.pit(w / 4 + 1.0, d / 2 - 1.6, 3.0, 2.0, 1.2, liquid=False, role="timber")
    p.sacks(w / 4 + 1.0, d / 2 - 1.2, 2, y=p.y0 + 1.1)
    return p


def trade_quarry(key: str, culture: str, w: float = 16.0, d: float = 12.0, **kw) -> Piece:
    """Quarry yard: a stepped rock face (benches), a derrick crane, dressed blocks, a banker table, a tool shed."""
    p = _new(key, culture, "quarry", **kw)
    p.ground_slab(-w / 2, -d / 2, w / 2, d / 2, h=0.08, role="paving", top_role=None)
    for k in range(3):
        p.box("stone", (0.0, 0.08 + (k + 1) * 0.9 / 2 + k * 0.0, -d / 2 + 1.0 + (2 - k) * 1.2 - 0.6), (w - 2 * k, (k + 1) * 0.9, 1.2))
    p.derrick(-w / 4, -1.0, h=6.0, ry=0.4)
    for i in range(5):
        p.box("stone", (w / 4 - 1.0 + (i % 3) * 1.3, 0.08 + 0.35 + (i // 3) * 0.7, 1.5 + (i % 2) * 0.2), (1.1, 0.7, 0.8), chamfer=True)
    p.table(-w / 4, d / 2 - 2.0, 1.8, 0.9, 0.85)
    s = build_shell(p, 4.0, 3.6, cx=w / 2 - 2.4, cz=d / 2 - 2.2, plinth=False, roof=kw.get("roof") or "shed",
                    front=[Opening(0.0, kind="door")], room_name="tool_shed", windows=False)
    p.rack((s.x0 + s.x1) / 2, s.z0 + 0.4, 1.8, 1.6)
    return p


def trade_guild_hall(key: str, culture: str, w: float = 16.0, d: float = 11.0, **kw) -> Piece:
    """Guild hall: two storeys; a hall with a long council table and the masters' dais below, the clerks' office
    above (desks, ledger presses), reached by a stair."""
    p = _new(key, culture, "guild_hall", venue="guild_hall", **kw)
    t = p.style.wall_t
    ix0, iz0 = -w / 2 + t, -d / 2 + t
    s = build_shell(p, w, d, storeys=2, roof=kw.get("roof"), room_name="council_hall", fixtures=2,
                    stair={"x": ix0 + 0.65, "z": iz0 + 0.05, "dir": "+z", "w": 1.1})
    fl1 = s.floors[1]
    p.dais(0.0, s.z0 + 1.0, 4.0, 1.6, 0.35)
    p.table(0.0, (s.z0 + s.z1) / 2 + 0.6, 4.2, 1.2)
    p.bench(0.0, (s.z0 + s.z1) / 2 - 0.25, 4.2)
    p.bench(0.0, (s.z0 + s.z1) / 2 + 1.45, 4.2)
    p.shelves(s.x1 - 0.25, (s.z0 + s.z1) / 2, 2.4, 0.4, 2.2, ry=-math.pi / 2)
    p.desk(-2.0, s.z1 - 1.4, y=fl1)
    p.desk(1.6, s.z1 - 1.4, y=fl1)
    p.shelves(s.x1 - 0.25, (s.z0 + s.z1) / 2, 3.0, 0.4, 2.2, ry=-math.pi / 2, y=fl1)
    p.pigeonholes(0.0, s.z0 + 0.25, 2.2, 1.2, y=fl1)
    return p


def trade_sty_coop(key: str, culture: str, w: float = 10.0, d: float = 8.0, **kw) -> Piece:
    """Sty and coop: a low shed (feed store, troughs) opening onto a railed pen, hen coops."""
    p = _new(key, culture, "sty_coop", **kw)
    s = build_shell(p, w, 4.0, cx=0.0, cz=-d / 2 + 2.0, roof=kw.get("roof") or ("shed" if p.style.roof == "flat" else p.style.roof),
                    storey_h=max(2.6, p.style.door_h + 0.4), windows=False, room_name="sty_shed",
                    front=[Opening(-w / 4, kind="door"), Opening(w / 4, kind="hole", w=1.2, h=1.1, arch="flat")])
    p.trough(-w / 4 + 1.2, s.z0 + 0.6, 1.6)
    p.sacks(s.x0 + 0.5, s.z0 + 0.3, 4)
    p.pen(-w / 2 + 0.2, -d / 2 + 4.1, w / 2 - 0.2, d / 2 - 0.2, gate_side="front", skip=("back",))
    p.trough(w / 4, d / 2 - 1.5, 1.6)
    p.coop(-w / 4, d / 2 - 1.4)
    p.coop(-w / 4 - 1.8, d / 2 - 1.6, ry=0.3)
    return p


def trade_smithy(key: str, culture: str, w: float = 9.0, d: float = 7.0, **kw) -> Piece:
    """Smithy: forge (hood, bellows, anvil, quench trough), tool rack, iron stock, a bench vice, a side yard door."""
    p = _new(key, culture, "smithy", **kw)
    s = build_shell(p, w, d, roof=kw.get("roof"), front=[Opening(0.0, kind="gate", w=2.2, h=2.6)], room_name="smithy", fixtures=1)
    p.forge(s.x0 + 2.0, s.z0 + 1.0, ry=0.0)
    p.table(s.x1 - 1.2, (s.z0 + s.z1) / 2, 0.8, 2.0, 0.9)
    p.box("metal", (s.x1 - 0.6, p.y0 + 0.35, s.z1 - 0.9), (0.6, 0.7, 1.0), chamfer=True)
    return p


def trade_dye_yard(key: str, culture: str, w: float = 13.0, d: float = 10.0, **kw) -> Piece:
    """Dye yard: dye vats over fire pits in a walled yard, drying racks hung with cloth, a mordant/stock room."""
    p = _new(key, culture, "dye_yard", **kw)
    p.ground_slab(-w / 2, -d / 2, w / 2, d / 2, h=0.08, role="paving", top_role=None)
    hd = 4.5
    build_shell(p, w * 0.6, hd, cx=-w * 0.2, cz=-d / 2 + hd / 2, plinth=False, roof=kw.get("roof"), room_name="stock_room",
                front=[Opening(0.0, kind="door")])
    p.compound_wall(-w / 2 + 0.2, -d / 2 + hd, w / 2 - 0.2, d / 2 - 0.2, 2.3, gates={"front": [Opening(0.0, kind="gate")]}, skip=("back",))
    for i in range(3):
        x = -0.2 + i * 1.8
        with p.fitting("dye vat"):
            p.box("stone", (x, p.y0 + 0.25, -d / 2 + hd + 1.6), (1.4, 0.5, 1.4))
            p.vat(x, -d / 2 + hd + 1.6, 0.55, 0.7, y=p.y0 + 0.5, role="bronze" if i == 1 else "plank")
    for i in range(3):
        p.rack(w / 2 - 1.6 - i * 1.9, d / 2 - 2.2, 1.6, 2.2, hangs="fabric", n=3)
    p.room("yard", -w / 2, -d / 2 + hd, w / 2, d / 2, p.y0, p.y0 + 3.0, enclosed=False, fixtures=0)
    return p


def trade_ferry_stage(key: str, culture: str, w: float = 6.0, d: float = 12.0, deck_y: float = 1.0, **kw) -> Piece:
    """Ferry stage: a landing deck on piles with mooring bollards, a ferryman's booth (fare counter, bell) at the root,
    steps from the bank."""
    p = _new(key, culture, "ferry_stage", venue="ferry_stage", **kw)
    p.deck(-w / 2, -d / 2, w / 2, d / 2, deck_y)
    p.y0 = deck_y
    # the steps come up beside the booth (which stands across the deck's root from x = -w/2 + 0.1 to -w/2 + 3.5)
    sw_ = 1.4 if w >= 5.6 else max(1.0, min(1.4, w / 2 - 1.0 - 0.1))
    p.stairs(w / 2 - sw_ / 2 - 0.1, -d / 2 - 1.5, "+z", sw_, 0.0, deck_y)
    s = build_shell(p, 3.4, 3.0, cx=-w / 2 + 1.8, cz=-d / 2 + 1.7, plinth=False, roof=kw.get("roof") or "shed",
                    front=[Opening(-0.6, kind="door", inside=1.2)], storey_h=max(2.6, p.style.door_h + 0.4), room_name="booth",
                    windows=False)
    p.counter(s.x1 - 0.35, (s.z0 + s.z1) / 2, min(1.4, s.z1 - s.z0 - 0.4), 0.5, 1.0, ry=math.pi / 2)
    for zz in (d / 2 - 0.5, 0.0):
        for xx in (-w / 2 + 0.3, w / 2 - 0.3):
            p.cyl("timber", xx, deck_y, zz, 0.16, 0.6, n=8)
    return p


def trade_market_stall(key: str, culture: str, w: float = 3.6, d: float = 3.2, **kw) -> Piece:
    """Market stall: a closed stall booth (lockable back door) with a counter front under an awning, goods shelves."""
    p = _new(key, culture, "market_stall", venue="market_stall", **kw)
    s = build_shell(p, w, d, roof=kw.get("roof") or "shed", storey_h=max(2.6, p.style.door_h + 0.4), windows=False,
                    room_name="stall", front=[Opening(0.0, kind="window", w=w - 1.2, h=1.0, sill=1.0, arch="flat", shutters=False)],
                    back=[Opening(0.0, kind="door", w=0.9, inside=0.8)])
    p.counter(0.0, s.z1 - 0.3, s.x1 - s.x0 - 0.3, 0.45, 1.0)
    for sx, xx in ((1, s.x0 + 0.2), (-1, s.x1 - 0.2)):
        p.shelves(xx, s.z0 + 0.1 + (s.z1 - s.z0 - 1.0) / 2, s.z1 - s.z0 - 1.0, 0.35, 1.8, ry=sx * math.pi / 2, goods="jars", n=4)
    p.awning(-w / 2 - 0.2, d / 2, w / 2 + 0.2, d / 2 + 1.4, p.y0 + 2.1, p.y0 + 2.4)
    return p


def trade_market_raft(key: str, culture: str, w: float = 6.0, d: float = 5.0, **kw) -> Piece:
    """Floating market raft: a log raft (y 0 .. 0.45) with a reed/canvas canopy stall, counter, baskets, a pole."""
    p = _new(key, culture, "market_raft", venue="market_stall", **kw)
    for i in range(int(w / 0.34)):
        x = -w / 2 + 0.17 + i * 0.34
        p.mb.add_cylinder("timber", 0.16, 0.16, d, n_seg=8, center=(x, 0.16, 0.0), rot=rot_x(math.pi / 2))
    p._collide_box((0.0, 0.16, 0.0), (w, 0.32, d), None)
    p.box("plank", (0.0, 0.36, 0.0), (w - 0.2, 0.08, d - 0.2))
    p.y0 = 0.4
    s = build_shell(p, w - 1.6, d - 1.6, plinth=False, roof=kw.get("roof") or "gable", storey_h=max(2.6, p.style.door_h + 0.4),
                    windows=False, front=[Opening(0.0, kind="arch", w=w - 3.0, h=max(2.25, p.style.door_h), arch="flat", inside=1.2)],
                    room_name="raft_stall")
    p.counter(s.x0 + 0.35, (s.z0 + s.z1) / 2 + 0.2, max(0.8, s.z1 - s.z0 - 1.2), 0.45, 0.9, ry=math.pi / 2)
    p.sacks(s.x0 + 0.2, s.z0 + 0.2, 2)
    p.tube("timber", (w / 2 - 0.3, 0.4, d / 2 - 0.3), (w / 2 - 0.1, 4.2, d / 2 - 0.1), 0.04, n=6)
    return p


def trade_shop(key: str, culture: str, w: float = 7.0, d: float = 8.0, storeys: int = 2, **kw) -> Piece:
    """Shop with the shopkeeper's rooms above: shop counter, wall shelves, a back store; stair to the upper floor."""
    p = _new(key, culture, "shop", venue="shop", **kw)
    t = p.style.wall_t
    ix0, iz0 = -w / 2 + t, -d / 2 + t
    s = build_shell(p, w, d, storeys=storeys, roof=kw.get("roof"), room_name="shop",
                    front=[Opening(-w / 4 + 0.4, kind="door"), Opening(w / 4, kind="window", w=1.6, h=1.4, sill=0.8, shutters=True)],
                    stair={"x": ix0 + 0.55, "z": iz0 + 0.05, "dir": "+z", "w": 1.0} if storeys > 1 else None)
    if storeys > 1:
        p.bed(s.x1 - 1.0, s.z0 + 1.3, y=s.floors[1])
        p.table(0.6, s.z1 - 1.4, 1.4, 0.8, y=s.floors[1])
    p.counter(0.8, (s.z0 + s.z1) / 2 + 0.6, 2.6, 0.6, 1.0)
    p.shelves(s.x1 - 0.25, (s.z0 + s.z1) / 2, 2.6, 0.4, 2.2, ry=-math.pi / 2, goods="jars")
    p.shelves(0.8, s.z0 + 0.25, 2.6, 0.4, 2.2, goods="bolts")
    p.crates(s.x1 - 1.0, s.z1 - 0.8, 2, s=0.5)
    return p


# -- shelters: tents, yurts, huts ---------------------------------------------------------------------------------------
def shelter_yurt(key: str, culture: str, r: float = 3.2, wall_h: Optional[float] = None, venue: str = "dwelling", **kw) -> Piece:
    """A ger/yurt: lattice wall (felt ring over a timber lattice), lacquered door frame, roof poles to a crown ring,
    felt roof cone, rugs, a central stove; round floor platform."""
    st = kw.pop("style", None) or style(culture)
    p = Piece(key, st, venue, kw.pop("source", None) or f"KIT-RIDE-ALONG-BUILDINGS.md s5.1 (nomad tents, {culture})",
              v=kw.pop("v", 0), name=kw.pop("name", None), family="tent", types=[venue])
    p.lathe("floor", [(0.0, 0.08), (r + 0.1, 0.08), (r + 0.1, 0.0), (0.0, 0.0)], 0.0, 0.0, 0.0, n=24, smooth=False)
    p._collide_box((0.0, 0.04, 0.0), (2 * r, 0.08, 2 * r), None)
    p.y0 = 0.08
    dw = 1.0
    dh = max(2.25, st.door_h) + 0.08               # the door frame: the walker's 2.2 m clear over the floor platform
    wall_h = wall_h if wall_h is not None else dh + 0.12
    p.ring_wall(0.0, 0.0, r, wall_h + 0.08, t=0.12, gaps=[(0.0, dw, Opening(0.0, kind="door", w=dw, h=min(dh, wall_h - 0.02),
                                                                           style="banded"))], n=24, role="felt", y0=0.0)
    ytop = wall_h + 0.08
    p.roof_cone(0.0, 0.0, r + 0.06, ytop, r * math.tan(math.radians(st.pitch_deg if st.pitch_deg else 24)), overhang=0.15,
                role="roof", t=0.08, n=24, inner_role="timber", finial=False)
    p.cyl("timber", 0.0, ytop + r * math.tan(math.radians(st.pitch_deg or 24)) - 0.25, 0.0, 0.45, 0.2, n=12, collide=False)
    p.cyl("metal", 0.0, p.y0, 0.0, 0.25, 0.6, n=10)
    p.tube("metal", (0.0, p.y0 + 0.6, 0.0), (0.0, ytop + r * math.tan(math.radians(st.pitch_deg or 24)) + 0.4, 0.0), 0.05, n=6)
    p.rug(0.0, -r * 0.45, 2.4, 1.6)
    p.room("ger", -r * 0.7, -r * 0.7, r * 0.7, r * 0.7, p.y0, ytop + 0.4, fixtures=0)
    p.fixture((r * 0.35, ytop - 0.1, -r * 0.3), "ceiling", p.y0, ytop + 0.4, 6.0, 1.0)    # clear of the stove pipe
    return p


def shelter_black_tent(key: str, culture: str, w: float = 9.0, d: float = 5.0, h: Optional[float] = None, venue: str = "dwelling",
                       **kw) -> Piece:
    """A black goat-hair tent (bayt/khaima): a ridge of poles, the roof sheet guyed out low at the back and propped up
    on front poles over the open front (the walk-in doorway portal), side curtains on three sides, a woven divider,
    rugs and a hearth."""
    st = kw.pop("style", None) or style(culture)
    p = Piece(key, st, venue, kw.pop("source", None) or f"KIT-RIDE-ALONG-BUILDINGS.md s5.1 (nomad tents, {culture})",
              v=kw.pop("v", 0), name=kw.pop("name", None), family="tent", types=[venue])
    p.box("floor", (0.0, 0.015, 0.0), (w - 0.4, 0.03, d - 0.4))
    p.y0 = 0.03
    ye = 1.5                                         # back eave (the low, guyed-out side)
    yf = max(2.5, st.door_h + 0.3)                   # front edge, propped on poles over the open front (2.3 m clear)
    h = h if h is not None else yf + 0.45
    for x in np.linspace(-w / 2 + 0.5, w / 2 - 0.5, 4):
        p.tube("timber", (x, 0.0, 0.0), (x, h, 0.0), 0.05, n=6)
        p.tube("timber", (x * 1.02, 0.0, d / 2), (x * 1.02, yf, d / 2), 0.04, n=6)
    p.quad("roof", [(-w / 2, h, 0.0), (w / 2, h, 0.0), (w / 2, ye, -d / 2), (-w / 2, ye, -d / 2)])
    p.quad("roof", [(-w / 2, h, 0.0), (w / 2, h, 0.0), (w / 2, yf, d / 2), (-w / 2, yf, d / 2)])
    # side curtains: back, left, right; the front open under a valance
    p.quad("wall", [(-w / 2, 0.0, -d / 2), (w / 2, 0.0, -d / 2), (w / 2, ye, -d / 2), (-w / 2, ye, -d / 2)])
    for xx in (-w / 2, w / 2):
        p.quad("wall", [(xx, 0.0, -d / 2), (xx, 0.0, d / 2), (xx, yf, d / 2), (xx, ye, -d / 2)])
        p.quad("wall", [(xx, ye, -d / 2), (xx, yf, d / 2), (xx, h, 0.0)])
        p._collide_box((xx, ye / 2, 0.0), (0.06, ye, d), None)
    p._collide_box((0.0, ye / 2, -d / 2), (w, ye, 0.06), None)
    p.box("trim", (0.0, yf - 0.1, d / 2 - 0.01), (w, 0.2, 0.01), collide=False)
    # the woven divider runs from the back curtain toward the middle, under the roof
    p.quad("trim", [(0.0, 0.03, -d / 2 + 0.05), (0.0, 0.03, -0.4), (0.0, ye + (h - ye) * (1 - 0.4 / (d / 2)) - 0.08, -0.4),
                    (0.0, ye - 0.08, -d / 2 + 0.05)])
    for s, ys in ((-1, ye), (1, yf)):
        for x in (-w / 2 + 0.5, w / 2 - 0.5):
            p.tube("trim", (x, ys, s * d / 2), (x * 1.15, 0.0, s * (d / 2 + 1.4)), 0.01, n=3)
    p.rug(-w / 4, 0.0, w / 2 - 0.8, d - 1.2)
    p.hearth(w / 4, d / 4, 0.8, 0.6, hood=False)
    p.portals.append({"id": f"{key}.d0", "pos": [-w / 4, p.y0, d / 2], "yaw": 0.0, "sign": 1, "w": 2.0, "h": round(yf - 0.2, 3),
                      "t": 0.07, "doorKind": "swing", "pair": False, "style": None, "archway": True, "explicit": True,
                      "kind": "door", "walkFrom": [-w / 4, p.y0, d / 2 + 2.4], "walkTo": [-w / 4, p.y0, d / 2 - 1.6]})
    p.room("tent", -w / 2 + 0.2, -d / 2 + 0.2, w / 2 - 0.2, d / 2 - 0.2, p.y0, h, fixtures=1)
    return p


def shelter_ridge_tent(key: str, culture: str, w: float = 6.0, d: float = 4.4, h: Optional[float] = None, venue: str = "dwelling",
                       **kw) -> Piece:
    """A ridge (wall) tent: canvas walls 1.4 m, pitched canvas roof on a ridge pole and two uprights, a door flap
    portal in the front gable, cots/rugs inside."""
    st = kw.pop("style", None) or style(culture)
    p = Piece(key, st, venue, kw.pop("source", None) or f"KIT-RIDE-ALONG-BUILDINGS.md s5.1 (nomad tents, {culture})",
              v=kw.pop("v", 0), name=kw.pop("name", None), family="tent", types=[venue])
    p.box("floor", (0.0, 0.015, 0.0), (w, 0.03, d))
    p.y0 = 0.03
    ye = 1.4
    dh = max(2.25, st.door_h)                        # the door flap: 2.2 m clear (Dalab 3.6)
    h = h if h is not None else max(2.9, dh + 0.75)
    dw = 1.2
    yd = dh + 0.05
    p.tube("timber", (0.0, 0.0, -d / 2 + 0.05), (0.0, h, -d / 2 + 0.05), 0.05, n=6)
    # the front upright would stand in the doorway: two door poles either side of the flap, a lintel bar over it and a
    # king post from the bar up to the ridge
    zf = d / 2 - 0.05
    for sx in (-1, 1):
        p.tube("timber", (sx * (dw / 2 + 0.12), 0.0, zf), (sx * (dw / 2 + 0.12), yd + 0.1, zf), 0.045, n=6)
    p.tube("timber", (-(dw / 2 + 0.16), yd + 0.1, zf), (dw / 2 + 0.16, yd + 0.1, zf), 0.045, n=6)
    p.tube("timber", (0.0, yd + 0.1, zf), (0.0, h, zf), 0.05, n=6)
    p.tube("timber", (0.0, h, -d / 2), (0.0, h, d / 2), 0.05, n=6)
    for s in (-1, 1):
        p.quad("roof", [(0.0, h, -d / 2 - 0.2), (0.0, h, d / 2 + 0.2), (s * (w / 2 + 0.2), ye - 0.1, d / 2 + 0.2), (s * (w / 2 + 0.2), ye - 0.1, -d / 2 - 0.2)])
        p.quad("wall", [(s * w / 2, 0.0, -d / 2), (s * w / 2, 0.0, d / 2), (s * w / 2, ye, d / 2), (s * w / 2, ye, -d / 2)])
        p._collide_box((s * w / 2, ye / 2, 0.0), (0.06, ye, d), None)
    p.quad("wall", [(-w / 2, 0.0, -d / 2), (w / 2, 0.0, -d / 2), (w / 2, ye, -d / 2), (0.0, h, -d / 2)])
    p.quad("wall", [(-w / 2, 0.0, -d / 2), (w / 2, ye, -d / 2), (0.0, h, -d / 2), (-w / 2, ye, -d / 2)])
    p._collide_box((0.0, h / 2, -d / 2), (w, h, 0.06), None)
    for (xa, xb) in ((-w / 2, -dw / 2), (dw / 2, w / 2)):
        ya, yb = ye + (h - ye) * (1 - abs(xa) / (w / 2)), ye + (h - ye) * (1 - abs(xb) / (w / 2))
        p.quad("wall", [(xa, 0.0, d / 2), (xb, 0.0, d / 2), (xb, yb, d / 2), (xa, ya, d / 2)])
        p._collide_box(((xa + xb) / 2, ye / 2, d / 2), (xb - xa, ye, 0.06), None)
    p.quad("wall", [(-dw / 2, ye + (h - ye) * (1 - dw / w), d / 2), (dw / 2, ye + (h - ye) * (1 - dw / w), d / 2), (0.0, h, d / 2)])
    assert ye + (h - ye) * (1 - dw / w) > yd, f"{key}: ridge tent door flap above the gable"
    p.portals.append({"id": f"{key}.d0", "pos": [0.0, p.y0, d / 2], "yaw": 0.0, "sign": 1, "w": dw, "h": round(dh, 3), "t": 0.07,
                      "doorKind": "swing", "pair": False, "style": None, "archway": True, "explicit": True, "kind": "door",
                      "walkFrom": [0.0, p.y0, d / 2 + 2.4], "walkTo": [0.0, p.y0, d / 2 - 1.6]})
    p.rug(0.0, 0.0, w - 1.2, d - 1.4)
    p.room("tent", -w / 2, -d / 2, w / 2, d / 2, p.y0, h - 0.2, fixtures=1)
    return p


def shelter_round_hut(key: str, culture: str, r: float = 3.0, wall_h: Optional[float] = None, venue: str = "dwelling", **kw) -> Piece:
    """A round hut: earth/reed/stone ring wall, conical thatch on rafters, a door, a central hearth."""
    st = kw.pop("style", None) or style(culture)
    p = Piece(key, st, venue, kw.pop("source", None) or f"round hut ({culture})", v=kw.pop("v", 0), name=kw.pop("name", None),
              family="hut", types=[venue])
    p.lathe("plinth", [(0.0, 0.15), (r + 0.25, 0.15), (r + 0.25, 0.0), (0.0, 0.0)], 0.0, 0.0, 0.0, n=24, smooth=False)
    p._collide_box((0.0, 0.075, 0.0), (2 * r, 0.15, 2 * r), None)
    p.y0 = 0.15
    dh = max(2.25, st.door_h) + 0.15
    wall_h = wall_h if wall_h is not None else dh + 0.3
    p.ring_wall(0.0, 0.0, r, wall_h + 0.15, gaps=[(0.0, st.door_w, Opening(0.0, kind="door", w=st.door_w, h=min(dh, wall_h + 0.05)))],
                n=24, y0=0.0)
    p.roof_cone(0.0, 0.0, r + st.wall_t / 2, wall_h + 0.15, r * 1.1, overhang=0.7, role="thatch", t=0.25)
    p.hearth(0.0, -r * 0.3, 0.9, 0.9, hood=False)
    p.room("hut", -r * 0.7, -r * 0.7, r * 0.7, r * 0.7, p.y0, wall_h + 0.1, fixtures=1)
    return p


def shelter_stilt_hut(key: str, culture: str, w: float = 6.0, d: float = 5.0, deck_y: float = 1.6, venue: str = "dwelling",
                      **kw) -> Piece:
    """A swamp stilt hut: a deck on piles, reed/plank walls, a steep thatched gable, a ladder-stair to the door, a
    front veranda."""
    st = kw.pop("style", None) or style(culture)
    p = Piece(key, st, venue, kw.pop("source", None) or f"stilt hut ({culture})", v=kw.pop("v", 0), name=kw.pop("name", None),
              family="hut", types=[venue])
    p.deck(-w / 2 - 0.2, -d / 2 - 0.2, w / 2 + 0.2, d / 2 + 1.4, deck_y)
    p.y0 = deck_y
    n = int(math.ceil(deck_y / 0.19))
    p.stairs(0.0, d / 2 + 1.4 + n * 0.28, "-z", 1.0, 0.0, deck_y)
    t = st.wall_t
    sh = max(st.storey_h, st.door_h + 0.45, st.window[2] + st.window[1] + 0.4)
    p.rect_walls(-w / 2 + t / 2, -d / 2 + t / 2, w / 2 - t / 2, d / 2 - t / 2, sh, y0=deck_y,
                 sides={"front": [Opening(0.0, kind="door")], "left": [Opening(0.0, kind="window")], "right": [Opening(0.0, kind="window")]})
    # rect_walls with y0 given measures openings from y0
    p.roof_gable(-w / 2, -d / 2, w / 2, d / 2, deck_y + sh, axis="z", role="thatch" if "thatch" in p.mats else "roof")
    p.room("hut", -w / 2 + t, -d / 2 + t, w / 2 - t, d / 2 - t, deck_y, deck_y + sh, fixtures=1)
    p.hearth(-w / 4, -d / 4, 0.8, 0.8, hood=False)
    return p


TENT_TRADES = {"butcher": "butcher", "weaver": "weaver", "brew": "brewhouse", "guest": "guest", "healer": "healers",
               "dairy": "dairy", "warband": "warband", "mess": "mess"}


def tent_trade(key: str, culture: str, trade: str, **kw) -> Piece:
    """A nomad trade tent: the culture's tent form (yurt for scyvoi, black tent for desert-nomads, ridge tent
    otherwise) fitted for the trade (butcher|weaver|brew|guest|healer|dairy|warband|mess), with io."""
    form = TENT_TRADES[trade]
    if culture == "scyvoi":
        p = shelter_yurt(key, culture, r=kw.pop("r", 3.4), venue="workshop", **kw)
        cx, cz, R = 0.0, 0.0, 2.2
        fit = [(-1.3, -1.0), (1.3, -1.0), (0.0, -1.9), (-1.6, 0.6), (1.6, 0.6)]
    elif culture == "desert-nomads":
        p = shelter_black_tent(key, culture, venue="workshop", **kw)
        fit = [(-2.6, -1.2), (-0.8, -1.2), (1.2, -1.2), (2.8, -1.0), (2.6, 0.6)]
    else:
        p = shelter_ridge_tent(key, culture, venue="workshop", **kw)
        fit = [(-1.8, -1.2), (0.0, -1.4), (1.8, -1.2), (-1.9, 0.6), (1.9, 0.6)]
    p.io = trade_io(culture, form)
    p.family = f"{trade}_tent"
    p.types = [f"{trade}_tent"]
    y = p.y0
    if trade == "butcher":
        p.hooks_rail((fit[0][0], y + 2.0, fit[0][1]), (fit[2][0], y + 2.0, fit[2][1]), n=5, carcass=2)
        p.block(*fit[3])
        p.trough(fit[4][0], fit[4][1], 1.0)
    elif trade == "weaver":
        p.loom(fit[1][0], fit[1][1] + 0.3)
        p.rack(fit[3][0], fit[3][1], 1.2, 1.6, hangs="fabric")
        p.sacks(fit[4][0], fit[4][1], 2)
    elif trade == "brew":
        p.vat(fit[0][0], fit[0][1], 0.5, 0.8)
        p.vat(fit[2][0], fit[2][1], 0.5, 0.8)
        p.still(fit[3][0], fit[3][1], scale=0.7)
    elif trade == "guest":
        p.bed(fit[0][0], fit[0][1], ry=math.pi / 2)
        p.bed(fit[2][0], fit[2][1], ry=math.pi / 2)
        p.rug(0.0, 0.2, 2.0, 1.2)
    elif trade == "healer":
        p.bed(fit[0][0], fit[0][1], ry=math.pi / 2)
        p.shelves(fit[2][0], fit[2][1] - 0.1, 1.2, 0.35, 1.4, goods="jars", n=3)
        p.table(fit[4][0], fit[4][1], 1.0, 0.6, 0.7)
    elif trade == "dairy":
        p.churn(*fit[0])
        p.churn(fit[0][0] + 0.6, fit[0][1])
        p.cheese_rack(fit[2][0], fit[2][1], 1.0)
    elif trade == "warband":
        p.rack(fit[1][0], fit[1][1], 1.6, 1.8)
        p.chest(*fit[3])
        p.chest(*fit[4])
    elif trade == "mess":
        p.table(fit[3][0] + 1.0, fit[3][1] + 0.2, 1.8, 0.8, 0.7)
        p.barrel(*fit[0])
        p.barrel(*fit[2])
    return p


TRADE_TEMPLATES = {
    "bakery": trade_bakery, "butcher": trade_butcher, "brewhouse": trade_brewhouse, "tannery": trade_tannery,
    "dairy": trade_dairy, "mill": trade_mill, "boatyard": trade_boatyard, "fish_dock": trade_fish_dock,
    "healers": trade_healers, "funerary_court": trade_funerary_court, "school": trade_school, "barracks": trade_barracks,
    "warehouse": trade_warehouse, "orchard_shed": trade_orchard_shed, "mine_head": trade_mine_head, "quarry": trade_quarry,
    "guild_hall": trade_guild_hall, "sty_coop": trade_sty_coop, "smithy": trade_smithy, "dye_yard": trade_dye_yard,
    "ferry_stage": trade_ferry_stage, "market_stall": trade_market_stall, "market_raft": trade_market_raft, "shop": trade_shop,
}


if __name__ == "__main__":
    bad = validate_presets()
    print("presets:", "OK" if not bad else bad)
    print("dalab bakers row:", trades_row("dalab", "bakers"))
