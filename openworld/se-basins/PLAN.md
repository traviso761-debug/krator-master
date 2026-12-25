# The SE Tectonic Basins and Ricochet Peaks: an open-world region

Session 5 of the owner's Greater Xanadu wave (2026-12-21). The owner's order for this region: 1, hone the look; 2, place
settlements and bandit camps; 3, add the sim; 4, join (anneal) it to Greater Xanadu. This pass is the port and the look only.

## What it is

Four scale-model regions (`tools/scale-model/model/src/51-region-store.js`), the biome kits' own:

| Region | Kit | Scale-model px box | Stations (testbed) |
|---|---|---|---|
| Loom Chasms | `biomes/loom-chasms`, Godot `tectonic_basin/` | 1444-1794, 986-1295 | loom, cradle, monocline, caelum, whiteloom, spindle-fan |
| Siphon Pits | `biomes/siphon-pits`, Godot `tectonic_basin/` | 1456-1769, 1387-1628 | pitfloor, terraces, scarp, arete, polynya, gjar-siphon-hinge |
| The Slabfields | `biomes/slabfields`, Godot `tectonic_basin/` | 1476-1767, 1187-1431 | foot, leaner, halves, siphon-breach, warp-head, relay-corridor |
| Ricochet Peaks | `biomes/ricochetpeaks`, Godot `ricochetpeaks/` | 1097-1594, 1410-1643 | ringlake, notch, vents, glasssheet, highbowl |

"The SE tectonic basin trio" is taken to be Loom Chasms, Siphon Pits and the Slabfields: the three regions the Godot Tectonic
Basin pass (`godot/tectonic_basin/tb_region_look.gd`) builds together as the SE volcano-tectonic provinces.

## Files

| Path | What |
|---|---|
| `openworld/se-basins/stations.json` | the 23 stations' pins (scale-model px) and model ground. Ricochet's follow edit 37 (`edit_537_sw_wall_ricochet`), which moved and sank the craters after the kit's PLAN table was written. `gjar-siphon-hinge` and `relay-corridor` have no pin in their kits: placed by their summaries' height bands (each entry's `pin_note`) |
| `openworld/se-basins/tools/bake_se_drawn.py` | the bake: `python openworld/se-basins/tools/bake_se_drawn.py` (all), `--tiles=a:b`, `--index-only`, `--check`. Writes `godot/data/se-basins-drawn/` (git-ignored, ~30 tiles); its working cache `_work/` beside them |
| `godot/tools/ground_layer_sets/se-basins.json` | the ground layers (steppe, moss on the shores, tundra, desert pavement, flow-banded basalt, basalt flags): `python godot/tools/pack_ground_layers.py --set se-basins` |
| `godot/se_basins/frame/ground.json` | the scene frame (Greater Xanadu's: Erehwon's seat, px 841,1507.9) and the far land's climate |
| `godot/se_basins/sb_region_ground.gd` | Greater Xanadu's drawn-world ground (`krator/xa_region_ground.gd`) pointed at this bake; the station points, the region polygons, the real/drawn height map |
| `godot/se_basins/sb_sites.gd` | the 23 stations, each by its own builder, in place on the drawn ground (godot/CLAUDE.md rule 8) |
| `godot/se_basins/sb_flora.gd` | the kits' plants and boulders between the stations, streamed round the eye |
| `godot/se_basins_open.gd`, `.tscn` | the scene. `--start=<station>`, `--se-only=<a,b>`, `--no-se-sites`, `--no-se-flora`, `--no-rocks`, `--no-horizon`; shot batches by station (`"station"`, `"eye_st"`, `"at_st"`) |
| `godot/tests/se_basins_open_test.gd` | the headless test (each check with a negative) |

## The frame, and why it joins Greater Xanadu without a re-bake

The region is drawn exactly as Greater Xanadu's drawn world (`openworld/xanadu-sphere/tools/bake_drawn_ground.py`, as played
by `xanadu_open.gd --drawn`): `world_map` at K = 20 with Abora's lens, metres east and south of scale-model px 960,1540, heights
by version c (drawn = -520 + (real + 520) / sqrt 20), 16 km tiles of 16 m cells (32 m climate) on the same lattice and with the
same names (`tiles/t_<i>_<j>_<h|c|w>.z`), and the same scene frame (metres from Erehwon's seat). The SE tiles are i -14..-9,
j -8..-4 (drawn x -224..-128 km, z -128..-48 km); Greater Xanadu's drawn box ends near x -207 km, so the two share only the
column i -14 and part of -13 at the region's west edge (Ricochet's Glass Pan and Yuni-Gate).

The bake's own differences from Greater Xanadu's, each to be carried over at the join:

- the real ground is sampled on a 160 m grid of `XG.Land().raw` over the four polygons' box (+-30 px) rather than read whole;
- the lakes are the scale model's water pixels (Gaussian occupancy, the nearest lake pixel's level, a seam-consistent
  wobble) with no caldera mask, and the rivers are `XG.rivers_in` in that box. **One level a lake:** each connected water
  takes its lowest level (14 of the model's 417 waters hold more than one; the Old Ice-Bowl's 6,910 m level stood 1,600 m
  over its own rim beside its 5,094 m one). Greater Xanadu's bake takes the nearest pixel's level as it is: carry this rule
  over at the join, or fix the model's levels;
- the seams: each tile is baked from its own block (the tile and a 1,536 m margin), so a lake whose basin leaves the block
  can be filled on one side only (one seam of 49 in the first bake, 37 m). `stitch()` makes each seam one ground (the
  difference feathered over 768 m into both tiles), and lake rows left over dry ground at their centre are dropped (42 of
  1,586 at first);
- the climate grid is 1 km and its palette is the SE's (dark flood basalt, weathered basalt and grus, pale loess, oxidised red
  basalt, salt and sand);
- the ground layers are the SE's set (`ground_layers/se-basins/`).

### Joining (the owner's step 4)

1. Bake or copy the SE tiles into `godot/data/xanadu-drawn/tiles/` (the names do not clash: Greater Xanadu has none east of
   i -14; where both have a tile, i -14 and -13, keep Greater Xanadu's and re-run this bake's `--check` seam test against it).
   Since then its expansions hold more of them (i -14 to -11 at every j here, and i -10 at j -5 and -4). Ricochet Peaks, which lies whole on
   both, is the same ground on both: Greater Xanadu takes it from here (`bake_natural_land.py`, `TAKEN`; item 17), so either's tiles will do there.
2. Merge the index: `tile.list`, `lakes` (ids `se.lake.*` are unique), `streams_lines` / `rivers` (`se.river.*`), `se` (the
   stations and regions) under its own key. The wide layer: re-cut Greater Xanadu's `wide` to cover both, or teach
   `eh_region_ground.gd` a second wide layer (one array more; the fallback order wide-then-SE's).
3. The ground layers are one set a scene: either fold the SE's roles into Greater Xanadu's set, or let `eh_region_ground.gd`
   take a set per region polygon (the shader would need a second texture array; the cheaper first step is to fold).
4. Mount `se_basins/sb_sites.gd` and `sb_flora.gd` from `xanadu_open.gd` like the other station roots (`gh_sites`,
   `oh_sites`, `twins_sites`), gated by distance (`xanadu/xa_site_gate.gd`), and drop this scene, or keep it as the region's
   own test bed.
5. The neighbours this bake draws as a skirt and does not own: the Stalker Gate (1333-1554, 1093-1422) and the Stalker Peaks
   (1248-1420, 1284-1515), and the Bowl's east edge. Session `gx-bowl-se` extends Greater Xanadu over the Bowl, the SE wall and
   the Stalker range; at the join its tiles win over this skirt.

## Settlements and camps to come (step 2)

Pins still to place, from the kits' own notes (each kit publishes them as `core/tags` site records, none drawn yet):

- **Loom Chasms:** Spindle Fan (`sloomspindle01`, Yuni village, 1561,1140, 2,150 m: the `spindle-fan` station builds its edge
  homestead); the Weavers' Cradle village (53 Yuni site records hydrated by the `cradle` station); a trade post at the Great Chasm.
- **Siphon Pits:** Ostrukh-on-Water (1516,1471, the Yuni farming outpost on fresh Lake Ostrukh); the fortified tollhouse and
  caravansary under the basalt overhang; the roper base camp Pit-Head 04.
- **The Slabfields:** the Leaner's ramp settlement (a slab still tilting); player outposts at the springs; the Yuni outlaws'
  camps.
- **Ricochet Peaks:** `site:yuni-pioneer-homestead`, `site:yuni-bath-claim` (East Hearth), `site:yuni-glass-claim` (Glass Pan),
  `site:erebus-ice-refuge` (Old Ice-Bowl); the bandit rings `site:ricochet-bandit-gate` (the Skippers' toll-gate at the Notch) and
  `site:bandit-shore-camp`.

Then (step 3) the sim on `krator/sim/town` (the one town sim), and caravans on the Yuni road as carriers.

### Placed on the map (2026-12-23)

The owner (2026-12-23): "Layout the debris field, setpieces and settlement from confident Edison on the world map, and place all other
planned settlements"; Kyrene **at true scale** in the 1:20 drawn world; every settlement a **full town build**.

- **Where they stand:** `openworld/se-basins/settlements.json` lists all fourteen (Darling, Ostrukh-on-Water, Spindle Fan with the Weavers'
  Cradle, Pit-Head 04 with its rim gantries, the Sill, the Scarp Pass tollhouse, the Leaner, the Halves' outlaws,
  and Ricochet's homestead, bath claim, bandit shore camp, glass claim, ice refuge and bandit gate); `tools/places.py` carries them and
  Kyrene's pieces from model px to the drawn frame by the drawn world's own map (W.forward) into `godot/se_basins/places.json`, with the
  trail's 1,485 towers and a drawn-to-px lattice for the trail (`--check`: the lattice reads back to 0.001 px, with its negative).
- **Not here:** Singing Gjar Quartz (px 1572,1643) is the High Rift's station 5 (`biomes/highrift/PLAN.md`), south of the Siphon Pits'
  rows: its outpost goes with the High Rift's region, not this one.
- **Kyrene** (`godot/se_basins/sb_kyrene.gd`, `sb_kyrene_host.gd`, `sb_kyrene_trail.gd`; `openworld/kyrene-fall/PLAN.md` K6): the ten pieces
  by Kyrene's own builder in place, at true scale, on the drawn ground; the trail along the whole track (48 km drawn) streamed round the eye.
  The wreck slides back down its groove until its nose clears the east wall; a piece on a station's page or a settlement's ground moves clear.
- **The planned Yuni sites** (`openworld/PLAN-YUNI-SITES.md` 5.1, 5.3, 5.4; merged from the Yuni sites branch 2026-12-23): Spindle Fan,
  Ostrukh-on-Water and Pit-Head 04 are drawn from their YSITES records as they stand (`tools/ysites_export.js` -> `godot/se_basins/ysites.json`;
  the sites' own pieces in the `yuni-sites` pack, `python tools/kit_pack.py --export-glb yuni-sites --variants 4`), seated on the drawn ground;
  the records' ground fills (benches, risers, terraces, ramps, the quay's fill, the water) are not drawn. Pit-Head's rim part stands at the
  rim's point. Darling is Kyrene's (`PLAN-DARLING.md` replaces 5.2). The `yuni-sites` pack's coplanar check flags 22 pieces (the fills
  worst; buildings a few dm2 each): a pass for the kit.
- **Drawn by their stations' own builders** (godot/CLAUDE.md rule 8; `settlements.json` `drawn_by` says who draws each): the Sill (the Great
  Chasm's sill station, `greatchasm/gc_region_look.gd`, added to `sb_sites.gd` with its drawn point from `places.json`: the Yuni half,
  the Coyote half from the `coyote` pack, the qanat cistern and the boundary stones), the Scarp Pass tollhouse (scarp), the Halves' fortress
  (halves), and Ricochet's camps (ringlake: the homestead; notch: the Skippers' toll-gate; vents: the bath claim and the Skippers' shore
  camp; glasssheet: the Glass-Pan assay post; highbowl: the refuge). Each is drawn at its station's size: the bath claim's 90 people are
  one house and a tent there, the Skippers' 50 a tower and a tent. Growing them to their census is the station builders' next pass.
- **The one no one has planned** (`godot/se_basins/sb_towns.gd`, `sb_town_plan.gd`, `sb_town_specs.gd`): the Leaner's hamlet (the
  leaner station draws only the tilted watch ruin), laid out on the drawn ground by a Godot-native
  planner from its plan (main street on the contour, a square, lanes, the civic pieces round the square, its yards, its households from
  its people, a wall and towers where it is walled, pens and granaries outside), drawn from the kit packs on stone plinths with its streets,
  solid near the walker. A settlement whose station draws its edge (the polynya's quay, the scarp's tollhouse, Spindle Fan's homestead)
  stands just outside the station's page.
- **Tests:** `godot/tests/se_kyrene_open_test.gd`, `godot/tests/se_towns_open_test.gd` (each check with a negative).
- **State (2026-12-23):** the Kyrene test passes 16/0, the towns test 14/0 and the open test 58/0 (24 stations, the sill among them);
  the GPU shots (scratchpad batches 28 and 29) show the wreck at true scale in its groove, Darling and the trail, the YSITES towns, the
  Leaner on its slope (a back row 16 m behind each street where the front lots fall too far) and the Sill drawn by its station.
- **State (2026-12-24):** the three open issues of 12-23 closed. (1) The Great Chasm's feeder-dike fins were wound inside out (their
  back faces showed, near-black, on the station's own page too): wound clockwise from outside, and the flood basalt's 0.24 tint over an already-dark set raised to 0.9. (2) The station-drawn camps sleep their
  census: `godot/krator/station_camps.gd` lays each camp's dwellings, in its own culture's pack, on rings round its anchor (dry, level,
  clear, on its side of a split station, inside the page), called by Ricochet's builder (five stations, the vents' two rival halves), the
  Great Chasm's (the Sill's Yuni and Coyote halves) and the basins' (the scarp tollhouse on terrace plinths, the Halves' outlaws) through
  each builder's own seating. The open test checks all ten (60/0). (3) The yuni-sites fills, quay, ramp, river, seep and dry wall draw
  no plane twice (check_coplanar 89051 -> 686 dm2). Left: the room-drawn buildings' door and window leaves flush on their walls (14 keys,
  under 3 m2 each, in the 59v drawer) and the exporter's unshared materials (baselined across the kits).

**Kits the towns want** (the Ropers' kettles are Pit-Head's record's own, in the yuni-sites pack):
1. the frontier Yuni families (YFMOD: basalt, rammed earth, turf, felt; `kits/yuni` 59f-59h) as a pack: the city Yuni pack stands in;
2. Ricochet's boreal Yuni (snow-shingle hoods over the adobe; `biomes/ricochetpeaks/PLAN.md` section 5): no kit;
3. rooms for the Yuni pieces (and the yuni-sites pieces' own: YSROOMS is in ysites.json, not yet entered) (`res://data/hamlet-rooms/rooms.json` has Xanadu's and Qiblai's only), so the towns' houses can be entered;
4. the sims (step 3) on `krator/sim/town`.

## Look: state and open issues

The first GPU batch (2026-12-21, RTX lane, ten views: an overview and a ground view of each basin and of the peaks, two
aerials) and the headless test (`tests/se_basins_open_test.gd`, 28 checks).

**What reads.** The model's ground at 1:20 carries the trio's character on its own: the Loom Chasms' braided gullies and
pits under the wall, the Siphon Pits' field of round shafts with banded walls, the Slabfields' scarp and tilted slab
outliers, Ricochet's crater rims and the ice tarn. Lakes stand in their beds (one level a lake). Every station's builder
runs in place: 7,762 builder plants, 217 animals, 266 buildings, 43 landforms; the streamed flora keeps off cliffs and
water and Ricochet alone grows boreal trees.

**Open issues, worst first.**
1. ~~The floors are bare between stations.~~ (2026-12-25: issue 8's grass and, with `--soils`, item 17.)
   At walking height the basins are a tan, evenly tiled ground (the tiling reads
   as rows converging on the horizon) with the station's flora only round its pin. The streamed plants (`sb_flora.gd`,
   900 a 512 m block) are too sparse to dress the near ground and too few kinds: the red column plants dominate the
   Loom aerial. Wanted: 3D grass or low ground cover from the biome kits near the eye, a denser near ring. Part fixed
   (2026-12-21, second pass): the ground's slots were wrong (the rock slot empty, moss in the sand slot: below), and
   `desert_variety` is 1.0, so the desert pavement, drifts and iron stain lie over the loess in the macro field's patches.
   The near tiling (under 40 m the shader takes no second tap) is the shared `es_ground.gdshader`'s and stays as GX has it.
   The second batch (2026-12-21, `*_4.png`) shows no change at walking height: the macro field's patches are hundreds of
   metres across and the near floor is the loess alone. What is left is in the shared shader (a second, rotated tap under
   40 m, gated by a uniform so GX is unchanged) or near ground cover. The second tap is in (owner, 2026-12-21:
   `es_ground.gdshader` `near_detile`, off by default, on here). The third batch (`*_5.png`) shows the rows between 30 and
   150 m softened on the Loom and Siphon floors; faint rows remain past that and on the Slabfields' long slope, and the
   floor is still one colour. Dithered (owner, 2026-12-21): `near_detile` also mixes the two taps by a noise field
   jittered per pixel and mottles the albedo on the flats; the batch `*_6.png` shows the floor broken into light and dark
   patches near the eye, rows still faint farther out. Near ground cover (low plants, stones) is what is left.
   The rows are gone near and far (2026-12-25): the second tap left half the floor in rows, and gave way to cells that each begin in a corner
   of their own (`own_corner`; `--no-near-detile`). The drifts of light and dark are `near_mottle` now, on here only.
2. ~~Snow on every rim.~~ The snow line is Greater Xanadu's (owner, 2026-12-21: "snow line is same as neighboring
   regions"): `se_basins_open.gd` reads the climate's `snowline_m` as `xanadu_open.gd` does, and GX's drawn bake sets none,
   so neither holds ground snow. Shots `*_6.png`: the rims are bare.
3. **The streamed boulders read as dark lumps** (Slabfields foot): the bevelled rock was smooth and lit flat. Now faceted,
   flat-shaded clasts (`sb_flora.gd _clast`). The two round heaps in the Slabfields foot shot are the station's own
   builder's rocks, not these: still to judge the clasts in a shot between stations. The licensed rock packs are in
   (2026-12-21): the submodule `godot/assets/third-party/licensed` checked out (32e9526, its LFS objects from the local
   `krator-licensed` clone), and KRockStream streams them as in GX (tested: 359 at Pit Floor). None stood in frame in the
   floor shots yet.
4. ~~Steep crater walls streak~~ (2026-12-25: with `--soils`, item 17).
   Ricochet, High Bowl: the ground's texture stretches down the near-vertical walls of the
   model's craters. Cause found: the bake's index named the rock slot `caldera_rock`, a layer the SE set does not have, so
   `tex_rock` (and with it the triplanar rock on the walls) was never filled. The slots now take the set's names
   (`bake_se_drawn.py`, index rebaked). The second batch shows the crater walls as banded rock, no longer washed out; the
   bands still run in streaks down the steepest walls.
5. **The station landforms do not match the drawn ground.** Each page's landforms (a crater lake, a pit, a terrace) are
   built at the page's own heights and moved by one dy (the page's ground against the drawn ground, `sb_sites.gd`
   `_dy_for`); where the model's ground differs inside the page's box they float or sink (31 of 373 pieces off by more
   than 2.5 m: the Loom's cable anchors and gliders, the Monocline's terraces). Two fixes (2026-12-21): pieces placed at
   the page's height and nearer the drawn ground's are re-seated on it (`sb_sites.gd _reseat`: 6 moved, 92.5% now on it);
   and the Loom's slot canyon is cut into the drawn ground (owner: "dig the basins for the Loom's chasm pieces"). Round
   bowls (`add_basin`) cannot make a 120 m wide floor under sheer walls and benches, so the page's whole ground goes in as
   a shape (`add_shape`, as Strongbow's bay), 8 m nodes eased out over 80 m. Cut only (the lower of the page's ground and
   the drawn ground; filled, the page's mesa stood as a box) left no west wall; cut as depths under the drawn ground node
   by node, a 52 m one (the drawn ground falls ~130 m across the west bench). Now (2026-12-22) each node is the drawn
   ground's least-squares plane over the box less the page's depth under its mesa's plane: the slot, both 180 m walls
   and the benches whole, tilted as the drawn ground runs. One line in the shared `xa_region_ground.gd _carve_box`:
   shapes count as carves, or a shape with no scarp over it reached `height_at` but not the drawn chunks. The cable spans
   now hang 135-150 m over the canyon floor (the test's "off" list counts them: they span it, as on the page).
6. ~~Ricochet's hazards are off.~~ On (2026-12-21): `_register_hazards` writes cylinder records (the shape KHazard reads)
   through the look's transform into the set's frame; the set lives under the floating-origin anchor and the walker's feet
   are taken into it (`se_basins/sb_hazard_world.gd`). The thin-air fields (pressure, temperature) stay on the station
   page: in an open world a field is the whole set's air. Tested: 11 records on the drawn ground, met after a rebase.
7. **The Tectonic Basin's inversion deck never meets the sky**: its look reads `sky` from its parent, which the region
   does not set, and must not as it stands: each of the 18 basin looks would then rewrite the region's one environment
   (fog, aerial perspective) every frame for its own station. Wanted: the environment sync of the nearest station only,
   blended in by distance, as Greater Xanadu's site gate does for its stations.
   Half done (2026-12-24): the decks meet the sky. `sb_sites.gd tick_fog` reads the sun from the region's `sky` (the sky
   model's altitude, the light's direction) and hands every deck's sea and fog volume `u_daylight` (smoothstep over -6 to
   +6 degrees) and `u_sun_dir`; at night the decks are dark, with no glow (the shader's default of 1 had lit them white).
   Tested both ways (dark at 23 h, lit at 13 h; the shader default as negative).
   Done (2026-12-24): `sb_air.gd` asks each basin look's own `_sync_tb_env` for its haze once, on a scratch Environment, and
   blends the nearest into the region's by distance to its box (gone 900 m past it, and as the eye climbs 180 to 620 m):
   hue and density only, at the region's brightness, thinner once the maar's fog has burnt off. The Siphon floor stands in
   amber haze (`new_pitfloor_*_36.png`); at night it is no brighter than the region's.
8. ~~No collision on plants or boulders~~ (2026-12-24): `sb_flora.gd` builds bodies for the streamed blocks within 160 m of
   the eye (as `krock_stream.gd` does for the licensed rocks): every boulder of scale 0.8 and up a convex hull with its
   scale baked in, every tree of stage 2 and up a trunk cylinder; past 200 m they are freed. Tested at Ring Lake (bodies, a
   shape per record, hulls and trunks; the far blocks hold records and no bodies as negative).
   3D grass is in (2026-12-24): `sb_grass.gd` (Greater Xanadu's sward module) over `sb_sampler.gd`'s cover: closed and green
   on the maars' floors, straw tussocks in drifts on the open basins by the rain, cold turf in Ricochet's hollows up to its
   own plants' 5,600 m real; off lakes, rivers, steep ground, towns, Kyrene and every builder's footprint. It grows inside
   the stations' boxes too, where the floors were bare (issue 1). `--no-grass`. The blades and the tufts take the far ranges'
   shade (`grass_sward.gdshader range_shade`, `sb_tuft.gdshader`). Still open: the clasts and the kits' plants are
   StandardMaterials and stand sunlit in a mountain's shadow (High Bowl, 9.3 h); Greater Xanadu's own sward leaves
   `range_shade` at 0 and will show the same; the sward's frame cost here is not measured.
9. ~~Long diagonal light stripes in the Ricochet aerials; thin white lines on the Loom overview~~ (2026-12-24). The veil: the
   scene set up Greater Xanadu's look but never ran its frame, so 300 m of volumetric fog stood at its set-up density at
   every hour and height; `sb_air.gd` runs KratorAir and `xa_look.gd frame`, and the brown film on the near ground is gone
   (`base_*_35.png`, `new_*_36.png`; the hard stripes of 2026-12-21 were already gone from the baseline). The white lines:
   the foam of 6 m rivers, under a pixel wide from the air; it fades out by 1.4 km (`water_flow.gdshader foam_far`, 0
   elsewhere). To look at in Greater Xanadu: `xa_look.gd frame` reads the sun's height from the light's direction and takes the
   veil off by day; the SE follows whatever it does.
   Tests: `tests/se_basins_air_grass_test.gd`, two parts that run at once (its header has the two commands).
10. **Ricochet was a plain with craters in it** (owner, 2026-12-21: "make ricochet peaks an actual region of peaks and
    valleys/depressions - like twins set up but even more rugged"). Done in the bake (`bake_se_drawn.py RELIEF`): a
    ridged, domain-warped multifractal range (massifs on a 6 km field; horns 1.5-3 km apart; up to 640 drawn m) and closed
    basins 240 m deep, designed in drawn metres on the model's px and added to the real ground through the height version,
    so the tiles, the wide layer, the lakes and the rivers all carry it and it joins GX baked in (the Twins' relief is a
    runtime offset; this needs no runtime code). Zero past the polygon (eased over 1 km), within 500 m of every station's
    pin (full by 1.2 km), near the model's water and rivers. Ricochet's 10 tiles rebaked (`--redo=ricochetpeaks`, 13 min).
    Shots `ricochet_range_*_9.png`: peaks and bowls under haze. The peaks were smooth domes at the eye and the climate grid did not see the
    relief: both answered in item 17 (2026-12-25). The Ring Lake ground shot (`ricochet_ground_ringlake_*`) frames an empty flat plain
    since batch 6: its view or the ground under it is wrong, to trace.
12. ~~The Siphon Pits' and the Slabfields' landforms are mostly not there~~ (batch `*_12.png`). Built (2026-12-22,
    `se_basins/sb_landforms.gd`, recipes in `sb_sites.gd LANDFORMS`, after the owner's references, item 14): eleven
    stations get a landform cut and filled into the drawn ground as a shape round their centre. A **slab** (foot, leaner,
    halves' two blocks, relay-corridor's two, the scarp's mesa) is a plate lifted 220-280 m on one edge: a straight face
    with flutes and a wandering outline, a back slope with wrinkle ridges, a talus apron and a moat at the foot. A **maar**
    (pitfloor with its cone, terraces' six benches, polynya, gjar's twin, siphon-breach and warp-head breached) is a tuff
    ring over the plain, gullied inner walls, a flat floor at the region lake's level where one lies there, else at its
    depth. Nodes under a region lake keep the drawn ground, and a cut never takes dry ground under a lake box's level (the
    box is the sheet: the siphon-breach shot bared a rectangle of a neighbour's water). Shots `lf_*_13.png`: the slabs and
    the maars read. The white banks were the Siphon Pits builder's **inversion cloud deck**
    (`SiphonInversionFogDeck`) at the page's absolute lid, hanging over the new ground (its quads seen from under in the
    terraces maar): refitted to the landform (`sb_sites.gd _fit_deck`: a maar's lid 55% of the way from its floor to the
    plain round it, a slab's 30% of its lift over its foot; the fog volume's world heights follow). Tested: each part
    stands (a slab's edge over its foot by half its lift, a maar's crest over its floor), its negative, nothing of those
    stations hangs over its ground, and each deck's lid lies under the ground round it. The hang check then caught the
    builder's camel caravans 2.3-3.9 km up at every Siphon Pits station: `KratorCaravanSpawner.pose_along_polyline` sets
    its rigs' global transforms from a track in the builder's local frame, so each rig is moved by its parent's
    transform once (`sb_sites.gd _frame_rigs`; the shared spawner unchanged). Shots `lf_*_14.png`: the decks lie in the
    maars, the Loom has both walls (now cut level across the slot, 180 m each side). Where a cut met a lake box the kept
    ground stood as a stepped one-cell cliff (siphon-breach, polynya): the kept heights now fall out of the box at a talus
    slope (`sb_landforms.gd`, a chamfer pass). Still open: a flat grey sheet hanging in the sky over the terraces maar
    in `lf_terraces_hero_14.png`, not under the station's look (the hang check passes). See issue 16.
13. Ricochet's crags and scree (`RICOCHET_ROCKS`), done 2026-12-22. The weights changed nothing (31 outcrops with them,
    31 without): the planner already tries every slot, and the outcrop gate (a crest convex by 0.8 m over 12 m) refused
    most of Ricochet's smooth crests. `place_k`'s density now eases that gate in proportion (`krock_scatter.gd`, only
    where a caller passes `place_k`: se_basins alone), so the peaks carry 96 outcrops, 758 talus and 148 erratics, the
    biggest crag r 21.8 m; without the weights 31, 347 and 77 (the test's negative). The crag shots
    (`ricochet_crags_*_14.png`) are close on smooth flanks and show few of them: the next shots should stand back.
14. **The owner's landform references (2026-12-22)**, 20 images in the GX notes folder,
    `se-basins-refs-2026-12-22/` (numbered as sent). What each sets for these stations:
    - **Slabfields = Io's tilted crustal blocks** (6, 7, 12, 13, 14: Hi'iaka, Shamshu, the Zal Montes). A slab is a flat
      plate tilted up on one edge: a long straight bright scarp on the raised edge throwing a knife-edge shadow, a gentle
      back slope with wrinkle ridges, a moat at its foot, dark paterae near it. **Halves** is Hi'iaka: one block split and
      slid apart, two slabs across a gap with the water between them. **Leaner** is one slab tilted against the plain.
      **Foot** is the scarp's base with a debris apron. Mesa walls with fluted cliffs and stepped benches (4, 5) give the
      scarp's texture close up: vertical flutes over a talus bench.
    - **Siphon Pits = maars and crater lakes** (8-11, 15, 16, and 17's horseshoe moat round a raised table). A sharp rim
      a little above the plain (a tuff ring, 15), steep inner walls gullied in radial badland flutes (9), a flat floor
      with a salt pan or a coloured lake (8: white pan in rings; 10, 11: green acid lakes), sometimes a cone inside (16 D).
      **Pit Floor**, **Polynya** and **Siphon Breach** take this; **Siphon Breach** is a maar with one wall broken through.
      **Terraces**: stepped benches down a pit's side; **Scarp**: one straight step the height of a mesa wall (4).
    - **Ricochet Peaks = jagged pyramid peaks** (3, 18): sharp-crested peaks faced in bare rock with crags on every
      crest, scree fans and boulders at their feet, cracked mud floors in the bowls between (3).
    - **Ground and air** (1, 2, 17, 19, 20): hoodoo stacks and rock islands on a pale lilac-pink plain under dark scrub;
      a dust wall in the distance; mesas rising out of a fog sea in the basins (19); black gravel with red moss (20).
15. **Volcanic ground and the maars' microclimate** (the owner, 2026-12-22, seven more references: pink-mauve flats with dark
    boulders, red and black scoria cones and clasts, a red crater rim; "the open ground a bit rockier and less monotonously
    grey/brown ... the bottoms of the pits a lusher yellow/green ... native life understory and alien grass ... a unique
    microclimate"). Done:
    - `esper/es_ground.gdshader`, behind the opt-in `sbv_on` (off in every other region): mauve and ochre flats with red
      scoria and black cinder drifts, red banding on the rock faces, a grain of dark and red clasts within 150 m of the eye;
      round each landform maar (`sb_sites.gd` `pits`, sent by `se_basins_open.gd` `_set_pits`) an oxidised orange rim and a
      floor sward (olive, deep green, gold, bare cinder patches, moss up the lower walls).
    - `sb_flora.gd`: the pit floors' understory (the Siphon Pits' own low plants) and three procedural alien grasses
      (goldwire, rusttip, tealfan) in clumps of four tussocks; a sprinkle of single tussocks on the open basins (not
      Ricochet); a third of the boulders red scoria, more of them on the flats; a clast field of 0.15-0.95 m stones.
    - Checked in the test (pit plants on their floors with a negative; the open grass and clasts) and in shots 17-19.
    - The raised plate in Polynya's floor (the owner, 2026-12-22, "what is this blocky thing"): a region lake off the maar's
      centre kept its drawn ground while the floor round it was dug, so its outline stood as a chamfered block.
      `sb_landforms.gd` now sets a maar's floor to the highest lake level on 33 points of it, and cuts a node under a lake
      down to that lake's level (+0.6 m) instead of keeping it. Test: no raised block in a maar's floor (at most 2% of a
      9x9 grid per maar over the floor by 10 m; Pit Floor's cone skipped), with the plain round the maars as its negative.
      The lake now lies just under a dry floor: a crater lake that follows the floor would need a shaped water sheet.
    - Open: the Siphon Pits' cloud decks still hide most floors from the air (Polynya, Pit Floor); the grey diamond sheet
      in the sky over Terraces and Siphon Breach (issue 12) is still there.
      Both taken up in issue 16.
16. **The maars' fog by the hour, and the grey sheets in the sky** (the owner, 2026-12-23: "can we make the cloud vary with
    time of day according to realistic physics"). Done:
    - `se_basins/sb_inversion_fog.gd`: radiation fog as a cold-air pool's heat budget. Its deficit D (J/m2) is integrated
      over the 48 h before the hour from the sky model's own sun (`sky_state`: altitude and eclipse) and cloud cover:
      night longwave loss 22 W/m2 (cut 75% under full overcast), the sun's sensible heating 30% of its flux, the fog's
      albedo shading the floor once it forms. Fog forms past a dew deficit and fills to the pool's depth; the lid rises
      with the pool. Earth-like tuning: forming 21-22 h, full by midnight, densest at dawn, burnt off late morning, clear
      afternoons; an overcast night leaves little. `sb_sites.gd tick_fog` drives every deck from it each 0.02 h of game
      time (lid height, sea opacity, fog volume density); the builder is unchanged.
    - Each deck's sea is cut to the hollow that pools it (`_fit_sea`: the ground at 0.7 of its half-width within 28 m of the
      full pool's lid on 14 of 16 bearings); a deck over no hollow (arete's, on a ridge of the open world's ground) is
      hidden: it pools nothing. Arete's 6.2 km sheet had hung 144 m in the air past its page (found by `tests/sb_sky_probe.gd`).
    - Bake lakes over dug ground: the landforms and relief cut up to 190 m under some bake lakes (`se_lake_-13_-4_*`,
      level 44 m), and their 72 m rows hung stepped in the air. A lake now stands no higher than its lowest outlet:
      `se_basins_open.gd _dry_dug_lakes` takes the shore 12 m past each row's ends, lowers the lake to that shore's 10th
      percentile, and marks it dry (`_dry_ids`, so the stream draws a stub) when no row's middle lies under the new level.
      133 rows lowered, 44 of them dry. (The family key the region judges lakes by lumps a whole SE tile column, so its
      no-basin rule never fired here.)
    - The grey diamond over Terraces and Siphon Breach (issue 12): `se.lake.-11.-8.0`, drawn as one 15 x 74 km sheet at
      1,074 m, 1 km over Terraces. The shared lake index keys a lake by its id's first three parts (`xd.lake.<k>`); this
      bake names rows `se.lake.<tile i>.<tile j>.<n>`, so the key lumped a whole column of tiles, every lake at its own
      level, into one sheet at its first row's level. `sb_region_ground.gd _sheet_index` (SE only) keys a lake by tile and
      level; a group over 4 km is drawn by rows. Found by `tests/sb_sky_probe.gd -- --start=terraces` (it had started at
      the pit floor, where the sheet was not streamed).  `--no-horizon` had ruled out the horizon march.
    - From the air the arid basin read "nubby" (the owner): the shared ground shader's far forest drew a canopy of crowns
      on every slope under the tree line, rain or not. Under `sbv_on` (the SE only) the woods now need water: Koppen's
      dry line P = 20 T + 140 mm, none under 1.3 times it, full past twice it; Ricochet's wet boreal craters keep theirs.
      The woolly siphon left the open-ground flora tables (the Siphon Pits, the Loom): siphons grow in the pits only.
    - Tested: fog by the hour (dense at 06:30, gone at 13:00, forming at 23:00, an overcast dawn under half), no sea hangs
      past its station (with the builder's whole span as negative), no lake row hangs over dug ground (with the bake's rows
      as negative), each lake sheet one lake (the three-part key's mixed families as negative). Shots 21-27.
    - Fixed (2026-12-24): the fog at 09:00 was still full. At the SE (day 0) the sun peaks at 33 degrees and the giant
      eclipses it near noon, and the budget charged the full night longwave loss by day, so the pool held until 14:30. By
      day the sun-warmed floor now pays its own loss (`LW_DAY` 150 W/m2: the loss falls to none as the ground's absorbed
      sun reaches it): the fog thins from 10, is gone by 11 to 12, and re-forms from 21 h. Tested: fog at 11 h under that at 9 h
      and under half of dawn's. The dark at 11 h in the shots is the sky model's own eclipse, not the fog.
    - Kyrene's far wreck and dome glowed white at night (shots `fog_polynya_*_32`): its shaders add the distance haze as
      emission, dimmed only by the Kyrene page's own clock. `sb_kyrene.gd _haze_by_hour` now scales `haze_col` by the
      region's daylight and eclipse (2% at night). Tested in `se_kyrene_open_test.gd` (3 h dim, 15 h full).
17. **Natural land, a worn range and the biomes' soils** (the owner, 2026-12-24: "let's give its terrain an upgrade as well"): what Greater Xanadu
    got, here. `openworld/xanadu-sphere/PLAN-TERRAIN-ROLLOUT.md` has how it works; this is what is the basin's own.
    - **The land** (`openworld/xanadu-sphere/tools/bake_natural_land.py --land=se-basins`; run once, `bake_se_drawn.py` runs it again itself after
      every bake; `--check`, `--undo`): the scale model's 100 m pixels are out of all 30 tiles, their weave of straight lines, stairs and ruled
      river reaches with them. What stands keeps its ground to the byte: 24 stations, the five towns, Darling (`openworld/se-basins/stands.json`,
      which the game writes: `godot/tools/se_basins_stands.gd`; run it again when one is moved or added). 19 km2 is held, 98.9% of 7,660 km2 is new; 47% of the
      rivers' reaches ran dead straight and 3% do, and of 240 steps ruled along the map (32 km) 10 are left (1 km). 28 lakes whose water ended in the air, or whose rim let the game's flood through, have a lip of
      rock; flooded as the game floods them, their edge stood over lower ground along 9.64 km, and does along 0.18 now, where streams run out.
      Their rows go to where the bank comes up through the water (these lakes are drawn by their rows). At the High Rift's lake `se.lake.-12.-4`
      a stream comes in 28 m lower than the water: it stands a kilometre up that valley now.
    - **Ricochet Peaks is worn, not drawn** (`worn_range.py`; the open half of issue 10). The bake's relief is left as rain would leave it:
      streams cut back into a rough upland until only sharp crests stand between them, so every ridge branches and every valley drains. The summits
      fall away at 41 degrees (27 before), the twelve named craters keep their floors (within 80 m of their level) under walls of 900 to 2,300 m,
      59 of 62 bowls stay closed, and the ground under the stations is as it was. The tiles' climate goes with the heights. `--no-range` leaves
      the domes. Greater Xanadu's tiles hold the range too, and take it from this land, cell for cell but round what stands and flows there: after a
      bake here, run `bake_natural_land.py` for that land again (this land's run says so at its end).
    - **The ground, with `--soils`** (off until the rollout's step T3, as in Greater Xanadu): five rows in
      `godot/data/xanadu-sphere/terrain_rules.json`: Loom Chasms, Siphon Pits, Slabfields, Ricochet Peaks, and the maars' floors as a biome of
      their own (issue 15's microclimate), found by the landforms' discs. Their rain and heights come from the bake's own climate. The borders between them and
      with their neighbours are in the same table. The map: `godot/data/se-basins/terrain_control.png` (`bake_terrain_control.py --land=se-basins`,
      `--check`). Issue 15's block in `es_ground.gdshader` (`sbv_*`) is not drawn with it: its colours are in the rows.
    - **Grass, plants, field stones and the ground at the walker's feet** read the same rows (`krator/biome_lie.gd`, `krator/near_ground.gd`), each with its
      switch: `--no-rules-plants`, `--no-near-ground`. With or without `--soils` the far woods, the ground's patches and the far slopes' gullies lie turned against the grid, and the far
      meadows run in swells, not in scales (`woods_turn`, `--no-woods-turn`).
    - It answers issue 1 (one colour, rows of tiles), issue 4 (streaks down the steepest walls) and the rest of issue 10 (smooth domes).
11. Load time on this machine (15 GB, mostly paged out): the stations build in 20 s, but the first view's ground and plants
    took 2 to 13 minutes to settle while other sessions held the memory.

**Fixed in this pass.** Lakes with more than one level (the Old Ice-Bowl's sheet 1,600 m over High Bowl), Vents and High
Bowl re-pinned off their lakes, the seams stitched, a shot job reading its heights before the ground there was loaded
(Ringlake's ground shot stood under its ground).
