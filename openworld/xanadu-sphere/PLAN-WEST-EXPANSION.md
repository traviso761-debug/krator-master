# Greater Xanadu: the west expansion (the Rift, the rift rim, the Labyrinth, the Copper Glacier, Firebliss)

Session 4 of the owner's Greater Xanadu wave (2026-12-21), on `claude/gx-west-bbdc7f`, cut from the SE expansion's branch
(`claude/gx-bowl-se-00be0a`). Godot only. The method is the SE expansion's (`PLAN-SE-EXPANSION.md`): this file says what
differs. How the terrain is made, for another session: `handoffs/HANDOFF-TERRAIN-WEST.md`. Not merged as of 2026-12-23.

## 1. The ground

- **Source**: the scale model (map 5.1) through `XG.Land.raw` at 160 m, as the SE bake. The region polygons are the scale
  model's own: `rift`, `rift rim N`, `rift rim S`, `Labyrinth`, `copper glacier`, `Firebliss Range` (and, for the mask only,
  `w-rift-highland` as rim and the Kimr polygon as Labyrinth). The real ground east of px 790 is Greater Xanadu's and is not
  re-baked.
- **Tiles**: 16 new 16 km tiles west of Greater Xanadu's own (i -21..-17, j -7..-4): (-21,-7) (-20,-7) (-19,-7) (-21,-6)
  (-20,-6) (-19,-6) (-18,-6) (-17,-6) (-20,-5) (-19,-5) (-18,-5) (-17,-5) (-20,-4) (-19,-4) (-18,-4) (-17,-4). The drawn data
  now holds 46 tiles: Greater Xanadu's 16, the SE's 14, these 16.
- **The bake**: `openworld/xanadu-sphere/tools/bake_west_expansion.py` imports `bake_se_expansion.py` and runs its functions
  with its own regions, output folder (`godot/data/xanadu-drawn-west`, git-ignored), id prefix `gxw` and index block
  `west_expansion`. Land, water (one level a lake, the lowest), rivers, climate and lithology are the SE's code. Merging is
  idempotent and each expansion now leaves the other's tiles alone (two small additive edits to `bake_se_expansion.py`: its
  `gx_own_tiles` subtracts every `*_expansion` block, its merge removes only its own earlier tiles). `bake_drawn_ground.py`
  skips the west tiles in its terraces pass and re-merges the west after a full re-bake, as it does the SE. The natural land
  (`bake_natural_land.py`, PLAN-TERRAIN-ROLLOUT.md T4b) comes off before this bake and is made again after it.
- **Result**: 1016 s; 417 waters, 15 of them given one level from several; 1495 lake rows (100 over dry ground dropped), 92
  river runs. `--check` passes: seams to Greater Xanadu 0.00 m over 3 edges, new to new 0.00 m over 23, one level a lake,
  no lake row over a dry bed, the Rift under its rims (rift -927..533 m drawn, rim N -408..1148, rim S -577..1404).
- **The region mask** (`west_expansion.region_mask` in the index): a 256 m byte grid over the west's tiles, codes `rift-rim`,
  `rift`, `labyrinth`, `copper-glacier`, `firebliss`. Godot reads it with `godot/xanadu/xa_west.gd` (`code_at`, `name_at`,
  `near`, `palette_at`). It is what the flowers, the rocks' materials and the tests go by.
- **Seams against Greater Xanadu's fixed tiles** (the west side gives way, a one-sided feather): (-17,-6) east 14.6 m,
  (-17,-4) east 54.9 m, and **(-17,-5) east 473.5 m, feathered over 8 km**. That last one is the Rift's east wall: Greater
  Xanadu's own bake drew its west edge tiles from the 1:20 sphere, the west from the scale model, and the two disagree on
  where the wall stands. It reads as a long ramp, not a step. See the known issues.

## 2. The look

- **The surface** (second pass, 2026-12-22): the bake writes two more blocks to the index's `west_expansion`. `surface_mask`
  is three bytes a 128 m cell: bare-rock country, ice, copper. `lava` is two bytes an 8 m cell round the vent: the melt's
  cover and how far it has crusted. `godot/xanadu/xa_west.gd` reads both (`surface_at`, `lava_at`, `barren`) and binds them
  to `godot/esper/es_ground.gdshader`, whose `west_*` blocks draw rock at gentler slopes, the ice, the lava's bed and the
  Rift's far woods. They are gated by `west_on`, so a world without the west draws as before. Nothing grows where
  `barren` is true. The lithology classes are still set per region in the bake (`WestLand`, version `gxw v1`): to change
  them bump `LITHO_V` and run `bake_west_expansion.py --clim-only --merge`.
- **The open vent** (`godot/xanadu/xa_west_lava.gd`): the Copper-Fissure Vent is the only one that flows (the canon). Its
  crater holds a round lake in a spatter rampart, and a flow runs 1.5 km down its own drainage, both in
  `krator_lava.gdshader`. The cone is bare cinder to 470 m and holds no ice to 1000 m. Past 5.2 km the ground's own glow
  stands in for the meshes. No flow is drawn within 330 m of the vent: the lake's blended edge cells once made a ring there.
- **Far land**: `extend_wide` carries the wide layer 36 km further west (to drawn x -345.9 km), so the west's tiles no
  longer end on nothing.
- **Rocks** (`godot/xanadu/xa_west_rocks.gd`): the licensed rock packs (`godot/assets/third-party/licensed`) are absent in
  this worktree, so `KRockStream` draws nothing here. The west has its own boulder scatter: 96 m cells round the eye, three
  procedural boulder meshes, the library's rock sets by region (`rock.basalt.vesicular` the Rift, `rock.granite.tor` the
  rim and the glacier, `ground.slickrock` the Labyrinth, `rock.basalt.oxidised` Firebliss; a flat tint where a set is an
  LFS pointer). Every rock is seated on `height_at` and sunk 22 % of its height; none on ground steeper than 34 degrees,
  in a lake or wet ground, in a station's rectangle or a town's disc. `--no-west-rocks` turns it off. Where the licensed
  packs are present both draw: turn this one off there if it reads as too much.
- **Wildflowers** (the owner's brief): two new table palettes in `godot/krator/wildflowers/wildflowers.gd`, `fire` (reds,
  oranges, yellows) and `alien` (teal, violet, magenta-black, pale cyan, ultraviolet white), beside the existing `meadow`.
  `xa_flora.gd`'s wildflower layer asks `xa_west.gd` for a palette per point: the Rift `alien`, the Labyrinth `meadow`,
  Firebliss `fire`, the rim a mix (drifts of each kind, on smooth noise), the Copper Glacier none. The edges waver by
  200 m on smooth noise so no palette ends on a straight line. `KRATOR_WEST_WILDFLOWERS=0` turns the west's flowers off. This is
  additive: outside the west's box the layer is as it was.
- **Flora zones**: the Rift's open country grows the Rift's own trees and undergrowth, lent by its stations
  (`xa_west_sites.gd` `rift_library`, `xa_flora.gd` `lend_rift`, called after the flora layer's `setup`): 143 prototypes of
  13 species. The border wavers by 200 m by design. The other four regions still take `xa_flora.gd`'s zones by climate.
- **The Rift by night, from afar** (2026-12-25; `godot/xanadu/xa_rift_glow.gd`, `godot/shaders/rift_glow.gdshader`; the owner: "the rift flora is
  bioluminescent, so we may want some distant bioluminescent LOD at night"). The plants light themselves, but none is drawn past 1.5 km, and the woods
  painted on the ground beyond were black. Now **each far light is a tree of the plants' own lattice**: the shader throws the placer's dice again
  (which 12 m cell bears a tree, where in it, of which kind, how large) and lights it there, unless it is drawn already. The light one walks up to
  becomes that tree. The hot floor's gills are blue-green (204 km2), the cool heights' lanterns amber (70 km2). How bright each kind is, and
  from which side, was measured on its own meshes.
  - It is an additive overlay on the Rift's own pieces of ground, there from dusk to dawn only: by day nothing is drawn or set. At night it costs those
    pieces about a tenth of what the ground itself does (3,200 cycles a pixel to 29,600 by a card compiler's count; not yet timed on a card).
  - It turns the plants' own light up at night wherever one is; only the stations did that, near themselves. The lantern tree has its pods in the coarse
    mesh too, or it went dark 260 m off.
  - From some 300 m off the glowing linings of the hood palm and the lacecap lay on top of their caps, by day too: every mesh is simplified by itself.
    `rf_alien_flora.gd` thins a cap and its lining by the same rows and columns now, so the light stays under the cap.
  - `--no-rift-glow`: all of it as it was. `tests/xanadu_terrain_look.gd --states=dark,laid --hour=23` shoots both in one run.
  - **Keep in step**: the dice are `xa_flora.gd`'s (`_compute`, `_tree_species`, `_west_tree`). `xanadu_rift_glow_test.gd` compares them tree by tree.

## 3. What of the biome pages runs here (godot/CLAUDE.md rule 8)

`godot/xanadu/xa_west_sites.gd` places 28 stations with their own builders, on a sampler that reads the region's ground
(`RegionSampler`) and a lift per station (`dy`: the drawn ground under the station's hero view less the page's ground
there), as `xa_bowl_se_sites.gd` does.

| Biome | Builder (run in place) | Stations |
|---|---|---|
| the Rift | `rift/rf_station_look.gd` | floor, savannah, jungle, highland, plateau |
| the rift rim | `riftrim/rr_station_look.gd` | ledge, escarpment, lakes, hearths, fowlers, gorge, pass, barrens, icecut, ice |
| the Labyrinth | `labyrinth/lb_station_look.gd` | gate, paddocks, mesas, pits |
| the Copper Glacier | `mountain_volcano_glacier/mvg_region_look.gd` | snout, azurite, icefield, pass |
| Firebliss | `mountain_volcano_glacier/mvg_region_look.gd` | vale, glen, east, mons, glass |

Firebliss is on this branch (`biomes/firebliss`, the `mvg` look): nothing was read from `claude/firebliss-80cc25`.

**Left out, and why** (also in the host's header):
- the pages' own exported ground and far land: the region's drawn ground replaces them;
- the Rift's `maze` station: it is a fixed-site frame cut into its page's ground, which the drawn ground does not have;
- the overlay passes (`vl_lava_pass`, `rh_volcanic_pass`, `hg_thermosynth`): each rebuilds its page's ground mesh or
  reads its page's fields, so none can run on the region's tiles. Firebliss's flowing lava is `xa_west_lava.gd`'s instead;
  the Hearths' vents are still the builders' props only;
- Firebliss's trees: `mvg` plants them only under `KRATOR_LPLANT_FIREBLISS`, off by default, here as on its page;
- the Pit Tarn (Labyrinth, `pits`) is dug with `add_basin` at the page's place and level; the other page lakes are the
  drawn data's own. Here it lies in the foot of a cliff, so its bank goes on as a wall until it meets the ground (2026-12-25: it
  ended under a plumb drop of up to 308 m, which the ground's cells drew as teeth). The lake the bake drew beside it stood 24 m over
  the beck that feeds them both, one sheet of water over the other: it gives way, looked for as far as the dig goes (`xa_region_ground.gd`
  `drop_lakes`; on the new land only its far strips are left, at the edge of the dig, 413 m off and more), and the tarn is
  the region's own water, so no tree grows in it. `--old-pit-tarn`: as it was;

Ten station pins were moved off water, another station or a cliff face onto dry ground of their own region
(`tools/west_pins_moved.json`, each with its reason). Three stand on steep ground by their nature and stay: the Rift's
highland (30 degrees), the rim's Fowlers (44) and Ledge (35). Three rim and Rift stations (rift jungle, rift plateau,
rim ice) and the rim's pass fall on Greater Xanadu's own tiles and are placed there. The Rift's plateau shares its site
with the Pile (px 720, 1567): whoever builds the Pile owns that ground.

## 4. The pins (`openworld/xanadu-sphere/west-expansion-pins.json`)

75 pins, written by `tools/make_west_pins.py` and read back on the baked ground by `tools/west_pin_probe.py` (`--md` prints
these tables, `--near=PX,PY,R` finds dry gentle ground near a point). Scene x, z are metres from Erehwon's seat; "drawn
ground" is metres in the drawn frame. Stations are built by this session; every other pin is a place for a later session.

#### station

| Pin | Name | 5.1 px | Scene x, z (m) | Drawn ground (m) | Region | Who places it |
|---|---|---|---|---|---|---|
| `station:copperglacier:azurite` | copperglacier / azurite | 164, 1147.5 | -70208, -39709 | 466 | copper-glacier | built here |
| `station:copperglacier:icefield` | copperglacier / icefield | 214.02, 1224.52 | -65278, -31855 | 1036 | copper-glacier | built here |
| `station:copperglacier:pass` | copperglacier / pass | 319.66, 1248.19 | -54676, -29570 | 437 | rift-rim | built here |
| `station:copperglacier:snout` | copperglacier / snout | 148.5, 1141.5 | -71760, -40304 | 131 | copper-glacier | built here |
| `station:firebliss:east` | firebliss / east | 285.58, 1321.16 | -58214, -21946 | 35 | firebliss | built here |
| `station:firebliss:glass` | firebliss / glass | 178.08, 1337.69 | -69013, -20119 | 534 | firebliss | built here |
| `station:firebliss:glen` | firebliss / glen | 229.9, 1318.5 | -63799, -22157 | 78 | firebliss | built here |
| `station:firebliss:mons` | firebliss / mons | 205.2, 1282.56 | -66238, -25850 | 822 | firebliss | built here |
| `station:firebliss:vale` | firebliss / vale | 182.42, 1314.34 | -68557, -22539 | 113 | firebliss | built here |
| `station:labyrinth:gate` | labyrinth / gate | 376.5, 1473.46 | -49239, -6078 | -156 | labyrinth | built here |
| `station:labyrinth:mesas` | labyrinth / mesas | 257.16, 1590.12 | -61145, 6118 | 42 | labyrinth | built here |
| `station:labyrinth:paddocks` | labyrinth / paddocks | 245.67, 1479.51 | -62324, -5418 | 4 | labyrinth | built here |
| `station:labyrinth:pits` | labyrinth / pits | 147.17, 1465.5 | -72173, -6859 | 257 | labyrinth | built here |
| `station:rift:floor` | rift / floor | 646.19, 1467.62 | -22243, -6921 | -719 | rift | built here |
| `station:rift:highland` | rift / highland | 629.4, 1490.2 | -23951, -4364 | -96 | rift | built here |
| `station:rift:jungle` | rift / jungle | 690, 1584.2 | -17555, 6396 | -890 | Greater Xanadu's tile | built here |
| `station:rift:plateau` | rift / plateau | 719.58, 1567.08 | -14598, 4682 | -456 | Greater Xanadu's tile | built here |
| `station:rift:savannah` | rift / savannah | 641.17, 1496.64 | -22776, -3643 | -754 | rift | built here |
| `station:riftrim:barrens` | riftrim / barrens | 522.52, 1567.08 | -34582, 3958 | 692 | rift-rim | built here |
| `station:riftrim:escarpment` | riftrim / escarpment | 442.2, 1323.7 | -42459, -21939 | 404 | rift-rim | built here |
| `station:riftrim:fowlers` | riftrim / fowlers | 572.3, 1394.9 | -29493, -14713 | 243 | rift-rim | built here |
| `station:riftrim:gorge` | riftrim / gorge | 464.28, 1389.14 | -40364, -15083 | -342 | rift-rim | built here |
| `station:riftrim:hearths` | riftrim / hearths | 521.5, 1401 | -34632, -13930 | 508 | rift-rim | built here |
| `station:riftrim:ice` | riftrim / ice | 706.57, 1645.18 | -15402, 13110 | 435 | Greater Xanadu's tile | built here |
| `station:riftrim:icecut` | riftrim / icecut | 470.01, 1521.02 | -39887, -1030 | 451 | rift-rim | built here |
| `station:riftrim:lakes` | riftrim / lakes | 541.9, 1401.1 | -32578, -13965 | 487 | rift-rim | built here |
| `station:riftrim:ledge` | riftrim / ledge | 436.7, 1330.2 | -43028, -21246 | -311 | rift-rim | built here |
| `station:riftrim:pass` | riftrim / pass | 477.22, 1244.22 | -38712, -30324 | 1427 | Greater Xanadu's tile | built here |

#### camp

| Pin | Name | 5.1 px | Scene x, z (m) | Drawn ground (m) | Region | Who places it |
|---|---|---|---|---|---|---|
| `camp:drovers` | the drovers' camp (proposed) | 393, 1338 | -47444, -20346 | 418 | rift-rim | later |
| `camp:fellgang-gold-camp` | the Fellgang gold camp | 438, 1448 | -43073, -8804 | 263 | rift-rim | later |
| `camp:fowlers` | the Fowlers' camp | 571, 1397 | -29630, -14483 | 95 | rift-rim | later |
| `camp:ice-cutters` | the Ice-cutters' camp | 470, 1521 | -39888, -1032 | 451 | rift-rim | later |
| `camp:kimr-east` | the Kimr hunting camp at the East oasis | 284, 1318 | -58369, -22272 | 21 | firebliss | later |
| `camp:kimr-glen` | the Glen oasis | 238, 1322 | -62990, -21803 | 56 | firebliss | later |
| `camp:kimr-vale` | the Kimr hunting camp at the Vale oasis | 184, 1318 | -68402, -22162 | 92 | firebliss | later |
| `camp:pass-keepers` | the pass-keepers | 352, 1262 | -51439, -28196 | 166 | rift-rim | later |
| `camp:tungang-saltpeter-works` | the Tungang saltpeter works | 492, 1255 | -37235, -29244 | 1740 | Greater Xanadu's tile | later |
| `camp:west-bliss-cauldron` | the West Bliss Cauldron | 125, 1343 | -74335, -19528 | 174 | firebliss | later |

#### cliff-town

| Pin | Name | 5.1 px | Scene x, z (m) | Drawn ground (m) | Region | Who places it |
|---|---|---|---|---|---|---|
| `cliff-town:cleft-town` | Cleft-Town | 524, 1556 | -34451, 2768 | -21 | rift | later |
| `cliff-town:high-eave` | High-Eave | 568, 1572 | -30003, 4577 | 211 | rift | later |
| `cliff-town:skalphorn` | Skalphorn | 405, 1471 | -46388, -6347 | 384 | rift-rim | later |
| `cliff-town:spire-ledge` | Spire-Ledge | 708, 1598 | -15577, 8044 | -37 | Greater Xanadu's tile | later |
| `cliff-town:sun-shelf` | Sun-Shelf | 674, 1602 | -19105, 8258 | -83 | rift | later |
| `cliff-town:sunstep-bench` | Sunstep Bench | 482, 1474 | -38687, -6060 | -190 | rift-rim | later |
| `cliff-town:vent-gallery` | Vent-Gallery | 612, 1584 | -25529, 6006 | -232 | rift | later |

#### pueblo

| Pin | Name | 5.1 px | Scene x, z (m) | Drawn ground (m) | Region | Who places it |
|---|---|---|---|---|---|---|
| `pueblo:k1` | Tawn Leig Geid (proposed name) | 318, 1466 | -55088, -6846 | -61 | labyrinth | later |
| `pueblo:k2` | Tawn Shwfl (proposed name) | 308, 1514 | -56091, -1814 | 3 | labyrinth | later |
| `pueblo:k3` | Tawn Padyg (proposed name) | 251, 1483 | -61792, -5055 | -14 | labyrinth | later |
| `pueblo:k4` | Tawn Ffair (proposed name) | 279, 1415 | -58965, -12162 | 67 | labyrinth | later |
| `pueblo:k5` | Tawn Wo'r (proposed name) | 237, 1418 | -63170, -11824 | 62 | labyrinth | later |
| `pueblo:k6` | Tawn Rog (proposed name) | 292, 1478 | -57691, -5583 | -28 | labyrinth | later |
| `pueblo:k7` | Tawn Nob (proposed name) | 338, 1495 | -53092, -3805 | -106 | labyrinth | later |
| `pueblo:k8` | the eighth pueblo (unnamed) | 259, 1550 | -60982, 1936 | 28 | labyrinth | later |

#### ruin

| Pin | Name | 5.1 px | Scene x, z (m) | Drawn ground (m) | Region | Who places it |
|---|---|---|---|---|---|---|
| `ruin:ancient-mines` | the Ancient Mines | 168, 1146 | -69802, -39869 | 494 | copper-glacier | later |
| `ruin:the-pile` | the Pile (Cube; crowned by Loj Nahn) | 720, 1567 | -14554, 4676 | -454 | Greater Xanadu's tile | place-existing |
| `ruin:the-tubes` | The Tubes | 608, 1547 | -26038, 1935 | -424 | rift | later |
| `ruin:west-reliquary` | the west reliquary | 651.9, 1486.7 | -21698, -4772 | -604 | rift | later |

#### settlement

| Pin | Name | 5.1 px | Scene x, z (m) | Drawn ground (m) | Region | Who places it |
|---|---|---|---|---|---|---|
| `settlement:barricade` | Barricade | 283, 1341 | -58497, -19879 | 15 | firebliss | place-existing |
| `settlement:basilisk` | Basilisk (Sauropolis) | 765, 1596 | -9396, 8327 | -985 | Greater Xanadu's tile | later |
| `settlement:benchhold` | Benchhold | 476, 1389 | -39186, -15119 | -34 | rift | later |
| `settlement:blakhed` | Blakhed | 441, 1400 | -42719, -13896 | 414 | rift-rim | place-existing |
| `settlement:chimes` | Chimes | 468, 1392 | -39995, -14786 | -338 | rift | later |
| `settlement:copper-tarn` | the Copper Tarn outpost (cFlit-qBon) | 148, 1142 | -71811, -40252 | 130 | copper-glacier | later |
| `settlement:cthonos` | Cthonos | 526, 1503 | -34292, -2950 | 118 | rift | later |
| `settlement:gila` | Gila | 653, 1485 | -21586, -4966 | -693 | rift | later |
| `settlement:hall-of-heroes` | the Hall of Heroes | 376.5, 1473.5 | -49239, -6074 | -156 | labyrinth | place-existing |
| `settlement:iguana` | Iguana | 713, 1569 | -15270, 4849 | -487 | Greater Xanadu's tile | later |
| `settlement:komodo` | Komodo | 865, 1617 | 2670, 10896 | -955 | Greater Xanadu's tile | later |
| `settlement:kraghoul` | Kraghoul | 372, 1514 | -49691, -1803 | 48 | labyrinth | later |
| `settlement:ledge` | Ledge | 437, 1330 | -42997, -21267 | -297 | rift-rim | place-existing |
| `settlement:loj-twenny` | Loj Twenny | 457, 1269 | -40833, -27694 | 988 | rift-rim | place-existing |
| `settlement:nulab` | Nulab | 443, 1359 | -42450, -18229 | -326 | rift-rim | later |
| `settlement:skink` | Skink | 691, 1521 | -17763, -803 | -769 | Greater Xanadu's tile | later |
| `settlement:tuatara` | Tuatara | 818, 1554 | -3481, 4474 | -785 | Greater Xanadu's tile | later |
| `settlement:wildcat` | Wildcat | 427, 1453 | -44178, -8265 | 363 | rift-rim | place-existing |

### Notes for the sessions

- The Kimr camps at the Vale, Glen and East oases and the West Bliss Cauldron sit in their oasis lakes in the scale
  model's pixels: seat them on the shore (`west_pin_probe.py --near`).
- The Pile and the Rift's plateau station share px 720, 1567, on Greater Xanadu's own tile.
- `xa_west_sites.gd` appends a keep-out rectangle per station to the region's `site_keeps`; a settlement placed inside
  one must move or the station must be dropped from `KITS`.
- A pin's `session` field says who was expected to take it; `source` says which plan named it.

## 5. Known issues

### Closed in the second pass (2026-12-22)

- Ice shows on the ground of the Copper Glacier, with a sharp ragged edge, not only at its stations.
- Firebliss's open vent has its lake and its flow, by day and by night.
- The Rift grows its own plants between stations, and its far woods run down to the floor in their own colours. The hard
  line kilometres long, put down here first as a cloud shadow, was the far forest stopping at `forest_low` (-512 to
  -470 m, Erehwon's lake-flats rule) while the Rift's floor lies at about -719 m.
- Lakes to 24 km2 are drawn as sheets that follow the shore. `SHEET_MAX_TESTS` is gone: `_sheet_index` now limits the height
  reads (`SHEET_MAX_REACH`) and the grid (`SHEET_MAX_GRID`).
- **The SE bake's lake ids are by water too** (`water_ids(rows, prefix)` in `bake_se_expansion.py`, which the west calls).
- Flower drifts and station scatters thin out at their edges; no square patches.
- The far land goes on past the west's tiles.

### Open

- **The Rift's east wall is a ramp at the seam** ((-17,-5) east: 473.5 m over 8 km). The honest fix is to re-bake Greater
  Xanadu's two west edge tiles from the scale model too, which changes tiles other sessions build on: not done.
- **Fixed 2026-12-24: the two far-west tiles were smeared west of drawn x about -324.8 km** ((-21,-7) and (-21,-6), some 11 km
  each, and the far layer past them): the scale model ends at px 0 and `Land.base` repeats its edge column. In the game it was hard to see on
  foot; from the air it was long parallel ridges and a flat western horizon. The bake now lengthens its own copy of the map
  (`EdgeLand` in `bake_west_expansion.py`; the scale model is not changed): the edge's shape blurred further out, four octaves of made-up relief and
  `XG.Land`'s own relief on top, read west of px 8. It meets the old ground at 0.00 m; every other tile, and these two east of the join,
  are the bytes they were. `--check` now fails on ground that repeats a column or row (`smeared`).
- **The same fault to the south, NOT fixed (not the west's ground)**: the scale model also ends at its last row. South of drawn z about -38 to
  -45 km the far layer repeats that row over its whole width, and so do about 6 km of Greater Xanadu's own four south tiles, (-16,-3) to (-13,-3).
  Those come from `bake_drawn_ground.py`, and other sessions build on them. `--check` prints it as a NOTE.
- **The scale model has no climate near its west edge** (rain 0, -90 C): its first 0 to 19 columns on most rows, up to 270 on some. The
  ground there takes those values, as before; the made-up land carries on whatever the edge has.
- **A straight pink wall about 5 km long stands in the far west** (tile (-21,-7), drawn z about -97408, x -324 to -319 km):
  it was in the scale model. Fixed there by edit 56 (d5e897cc9b on `claude/map-keeper`, not merged as of 2026-12-23); the bake
  here is older and still has it, the two tiles baked again on 2026-12-24 too (x -324 to -319 km). Section 7, "With scale-model edit 56".
- ~~From more than about 900 m up, the ground under the camera shows square patches of another green (`rift_1`, `lake_1`).~~ Closed
  2026-12-25: `xa_region_ground.gd` `_near_step` picked the ground's build without the far woods by the distance on the map alone. It
  goes by the farthest corner with its height now, so nothing drawn from the ground changes (`--near-flat`: as it was; checked in
  `xanadu_geomorph_test.gd`).
- **The Rift's and the rim's walls** show more rock than before but are still partly smooth and green from the air.
- **Between stations the plants of the rim, the Labyrinth, the glacier's margin and Firebliss are by climate**, not their own.
- **No vent field on the rim's Hearths** beyond the builders' props (the overlay pass cannot run here).
- A few lake shores are still slightly angular. Few rocks are in frame on gentle ground.
- `rim_for_station` falls back for ice, icecut, fowlers and ledge in `rr_station_look.gd` (the page's own behaviour).
- `biomes/firebliss/PLAN.md` names patera stations its built set does not have: the built set is what runs.
- The licensed rock packs and the kit packs are not in a fresh worktree; the rocks in the shots are the west's own scatter.
- **Opal Valley's serac mesh is read with its page's presets on** (`xa_opal_sites.gd` `_station_item`): on the main thread, and the
  wind and clock it sets are the defaults, so nothing shows. `KratorWorld.build(wj, false)` would be right.
- **`SCRIPT ERROR: Cannot call method 'get_width' on a null value`** in every run of a checkout whose textures are LFS pointers.
- **The west's stations are all built at load**: they do not use the deferred build (`xa_site_gate.gd` `register_deferred`) that
  came to `claude/merge-1205` after this branch was cut.
- The `wind_now` error on a missing `base`, seen once, fits the cause of the crash in section 6 (the wind replaced
  while it was read) and has not been seen since the fix.

### Kept for the record

- Station fauna stepped in page coordinates (`rf_fauna.gd`, `rr_fauna.gd`, `lb_megafauna.gd` wrote `global_position`): off
  the origin every animal jumped to its page's place. They write `position` now, the same on the testbed.

## 6. Tests and shots

    python openworld/xanadu-sphere/tools/bake_west_expansion.py --check
    python tools/harness.py lock --desc "<who>: west test" --lane auto --stall 60 -- <godot> --headless --path godot --script res://tests/xanadu_west_test.gd -- --drawn --no-grass --start=-22243,-6921
    python tools/harness.py lock --desc "<who>: the Rift's glow" --lane auto --stall 60 -- <godot> --path godot --resolution 320x180 --script res://tests/xanadu_rift_glow_test.gd
    python openworld/xanadu-sphere/tools/west_shot_jobs.py <out dir>
    python tools/harness.py lock --priority --desc "<who>: west shots" --lane rtx -- <godot> --path godot res://xanadu_open.tscn -- --drawn --start=-22243,-6921 --shot-batch=<out dir>/jobs.json

Results. The three Godot tests ran on the final code on 2026-12-23, after the crash fix; the bake check and the shots are of 2026-12-22.

| Test | Result |
|---|---|
| `bake_west_expansion.py --check` | 94 PASS, 0 FAIL |
| `xanadu_west_test.gd` | 54 passed, 0 failed |
| `xanadu_bowl_se_test.gd` | 22 passed, 0 failed |
| `xanadu_twins_test.gd` | 18 passed, 0 failed |
| Shots (RTX, each inspected) | 28, then 12 reshot after the fixes, then 4 of the vent; no shader errors |

**Run again on 2026-12-24, after the far-west smear fix**: the bake check 97 PASS, 0 FAIL (three new checks); `xanadu_west_test` 54 of 54;
`xanadu_bowl_se_test` 22 of 22; `xanadu_twins_test` not run again. `xanadu_open_test --drawn --no-grass`: 23 passed, 2 failed. The same two
fail with the same numbers on the ground from before the fix, so they are older and still open: two places stand off their recorded ground
(`smarchw0001` -46.0 against -48.1, `sbeacon00001` 6.0 against -24.7), and four rivers have samples above the fall line
(Guli rrija 38 of 1287, Vapora Riba 3 of 2563, Gould Guli 4 of 231, Longa Bruk 3 of 106).

The west test's process peaks at 6.2 GB of committed memory (sampled every 45 s).

**A fresh worktree fails `xanadu_twins_test` 17/18 for want of LFS files, not for the code**: with
`godot/data/catch_bowl/*.glb`, `godot/data/frontier/*.glb` and `godot/data/props/trade/*.glb` as pointers the Red
Cistern's court is never built and its cargo reads 1.9 m off. `git lfs pull --include` those three first.
**The open world with the west loaded is heavy**: on the 16 GB machine with other sessions' jobs in the second lane,
runs die in an allocation (`Parameter "mem" is null`, then signal 11). Rerun.
**The crash on the first frames after loading: found and fixed (2026-12-23, d61fd01fee).** It hit 4 of 9 windowed runs, each on a
launch that rebuilt the plants' library: the library's worker built five Opal Valley pages, and each page's presets replaced
the Atmos autoload's weather, wind and clock while the main thread read them (signal 11 at a read of `Atmos.W`; reproduced
headless on the old code). `KratorWorld.build(path, false)` now keeps a page read for its parts off the autoload, and presets
loaded on any worker are applied on the main thread (`krator/atmos.gd`, as on `claude/merge-1205`). Four loads with the build
cache off ran clean; `tests/atmos/atmos_library_read_test.gd` repeats the race.

## 7. Merging this branch

A trial merge with `claude/merge-1205` (2026-12-23, `git merge-tree`; nothing written, nothing run) conflicts in three code files, and at the end of the
two skill files (sections added on both sides: keep all, fix the numbers in `.claude/skills`, then `tools/sync_skills.py`). Keep both sides in each:

| File | What meets |
|---|---|
| `godot/xanadu/xa_flora.gd` | two `preload` constants on one line's place: `XaWest` and `RockAO` |
| `godot/xanadu_open.gd` | the west sites' `place` block and the deferred stations' block: both, the west's first |
| `godot/esper/es_ground.gdshader` | the west's ground block (`west_glow` ...) and the lakes' beds (`bed_silt`): two separate blocks. The conflict ends inside both, and they share the closing braces after it: give each its own |

Then, in the merged checkout:

1. `python openworld/xanadu-sphere/tools/bake_se_expansion.py --index-only` (writes the lake ids by water and merges), then
   `bake_west_expansion.py` with no arguments (bakes the 16 tiles not on disk and merges), then `--check` on it. `--merge`
   alone is enough only where `godot/data/xanadu-drawn-west/` (347 MB with its work files, git-ignored) has been copied in. The exe folder needs the
   merged `xanadu-drawn` too.
2. `godot --headless --path godot --import`, then the tests of section 6 with `xanadu_open_test`, `xanadu_rivers_test`, `xanadu_flora_test` and `xanadu_opal_test`: the river grading there runs on the west's rivers too (`gxw.river.`), and has not been run on them.
3. One windowed load, since the shader does not compile headless, and the shots of section 6.

The crash fix (d61fd01fee) and the air test (f07de8f9f7) are already on `claude/merge-1205` as f48b5a6e91 and f782ff9d90.

### With scale-model edit 56

Merge the edit before the west is baked. The bake does not notice a changed model: `_work/real_h.npy` and `real_clim.npy` are keyed by box and
cell only, and a tile on disk is kept. In a `godot/data/xanadu-drawn-west/` baked before the edit (this branch's is), first
delete `_work/real_h.*`, `_work/real_clim.*` and the files of four tiles, `tiles/t_<i>_<j>_{h,c,w}.z` and `_work/tile_<i>_<j>.json`
for (-21,-7), (-20,-7), (-21,-6), (-20,-6) (the land past the edge, `_work/edge*`, notices the changed map by itself); then run `bake_west_expansion.py` with no arguments (its merge redoes the far layer,
`extend_wide`) and `--check`. A checkout that never baked the west needs none of this. Not run yet.
