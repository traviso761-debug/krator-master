# The ground of Greater Xanadu, biome by biome (plan and first run, 2026-12-23; the western hand-off taken in, 2026-12-24)

The owner, 2026-12-23: "can we make a plan here for rolling oht the terrain improvements to the rest of the Greater Xanadu build? Let's
set up some transition / terrain rules for each biome, maybe do a small test run", with fifteen places named; and on 2026-12-24, that the
hand-off of branch `claude/gx-west-bbdc7f` "may help guide how we set up terrain in these regions" (section 4). This is step 5 of
`godot/krator/hero/PLAN.md` (the land, region by region) for the sphere.

What the ground is made of is now a table: one row a biome, one row a border. The ground's shader reads the table and a map of which
biome is where. A new biome is a new row, never a new block in the shader. It is built and tested, and **off by default**:
`xanadu_open.tscn -- --drawn --soils` turns it on. Without `--soils` the shader is the old file to the letter.

## 0. Status

| Step | What | State |
|---|---|---|
| T0 | The rules, the map, the shader, and a test run on the real land | done 2026-12-24, off by default |
| T1 | Time it on the owner's card | **needs the owner's machine** |
| T2 | Grass, bushes, trees and loose stones read the same rules | next |
| T3 | On by default | after T1 and T2 |
| T4 | Detailed land under all fifteen places | done 2026-12-24. **Each machine bakes its own** (section 5) |
| T5 | Shape near the eye: the ground, then the cliffs (their light and colour are done) | the ground: section 5. The cliffs: after T3; the biggest gain left |
| T6 | Wear: trails, banks, runoff | after T3 |
| T7 | The station scenes (the testbed) read the same table | last |

## 1. What was wrong

1. One set of four desert textures covered the whole sphere, whatever the biome.
2. Every biome's cliffs wore Xanadu's five volcanic colours, chosen by noise.
3. The far woods were painted on everything: on the Catch (110 mm of rain a year), on the Twins' lava, up every mountain. The tree line
   is a real height (2,640 m) held against drawn land, whose heights are squeezed 4.5 times, so nothing under 13,600 m rose above it.
4. The snow line has the same slip: 3,813 m held against the drawn land is 18,900 m. Only the Godthrone's top wore snow, and its own plan
   says "frost, not snow" up there. The Labyrinth's snow-capped bastions and Copper Glacier's ice had none.
5. Soils faded into one another like paint. Real ones meet stone by stone.
6. Only Opal Valley and the Twins had cliffs of their own, each a block of its own in the shader. All sheer faces shared one soft bump.

## 2. How it works

| File | What it holds |
|---|---|
| `godot/data/xanadu-sphere/terrain_rules.json` | **the rules: tune here.** Its `about` lines explain every key |
| `openworld/xanadu-sphere/tools/bake_terrain_control.py` | bakes the map from the rules and the land (40 s; `--check` holds the committed map to them) |
| `godot/data/xanadu-sphere/terrain_control.png`, `.json` | the map: 64 m cells; the nearest border, the metres to it, how hollow the ground is, the rain; and the frost line |
| `godot/tools/pack_biome_soils.py` | packs 38 soils and rocks out of `core/materials/library` (512 px, 15 MB in Git LFS) |
| `godot/krator/biome_soils.gd` | loads it all into the ground's material |
| `godot/shaders/lib/biome_soils.gdshaderinc` | draws it |

Each biome shares its ground among a floor, patches, hollows, slopes, scree, rock, high ground and grass, by slope, height, hollows and
rain. Near the eye a pixel draws the two soils that matter most there, and its rock from one side; where they overlap the higher relief
shows. Where a stone is smaller than a pixel they lie in ragged drifts instead, some forty metres long, frayed down to a metre and near the
eye to 0.3 m, each soil still on its share of the ground: mixed there by their shares they looked airbrushed. Past 600 m each soil is its mean colour. Changing a
colour, a soil, a share or a height needs no bake. Changing a border or an outline does.

**Cliffs take the light in steps.** A row picks one of three builds for its rock. *Bedded*: hard beds stand out as ledges, soft ones slope
back in their shade. *Jointed*: steep cracks, broken slabs, and the second rock in whole sheets, as dikes and ore veins run. *Banded*:
folded light and dark. Snow catches on the ledges. It is light and colour, not shape (that is T5), and it stands in for the old bump.

**Borders are shaped by the land, not by a line.** There are four ways to meet:

- **Tongues.** The upper side sheds loose rock onto the lower in long fans, which run down the real hollows.
- **Hollows.** The wetter side climbs the hollows and the other keeps the ribs.
- **Scarp.** A lip: one side ends at the edge, fallen rock lies under it, the other starts at the foot.
- **Mosaic.** Patches of each, fewer and fewer.

Most borders also have a soil of their own on the line. On a cliff the two rocks meet in level benches, as lava lies over lake beds. Where
three biomes meet, the change from one border to the next wanders with the soils' own drifts.
Woods and snow change over about two kilometres, because climate does: their share and their height come from one smooth map of 1 km cells,
made from the rules when the world loads.

**Snow lies where the scale model says it stays frozen**: `"ice_m": "climate"` is the height at which the warmest month falls to 0 °C. The
bake reads that height off the model's own ground near freezing and carries it on at 6.5 °C a kilometre. (Not off all of it: over its
highest walls the model has no climate, and a frost line read there lay under the sea.) It needs some snowfall too: none lies where the year
brings under 30 mm, so the highest dry tops stay bare. Where a biome's row says `ice`, it is a glacier: white firn, blue where it steepens,
ore veins if the row asks.

## 3. The biomes

"Detail" is the share of the place on 16 m land, by its outline: with this branch's own bakes on 2026-12-23, and now, with the western
branch's and the High Rift's (T4) run as well. What is not on it stands on the 128 m layer.

| Place | Its ground | Its rock | Detail |
|---|---|---|---|
| Xanadu | dark forest soil under green-gold grass, pumice at the water, red scoria under cliffs | tuff and basalt, bedded | 100% |
| Oidong | granite grit and moss under meadow | pale granite with white marble | 94% → 100% |
| Opal Valley | brown ash and green moss, rust ironstone slopes, blue-white sinter in the wet | ochre tuff with opal seams, the station's own | 100% |
| Twins | black ash, rust scoria, grey dust in the hollows, almost no grass | basalt and obsidian, bedded | 100% |
| Catch | brown gravel, orange sand drawn out by the wind, white soda pans, dark varnished scree | pale lake beds | 100% |
| Bowl | warm sand and grit, cracked red playa, grass along its wet edge (over a metre of rain a year there) | red-ochre sandstone ledges | 0% → 100% |
| Stalker Range | grey broken rock, lichen low down, pale frost-split dust high up | gneiss with basalt, banded | 21% → 100% |
| SE outer wall | brown grit, gold tussock, river cobble | shattered grey and rust breccia | 62% → 100% |
| High Rift | brown gravel, red cobble, white travertine at the springs, red-brown scree | russet rock cut by steel-dark fault faces | 0% → 100% |
| Rift | jungle litter and moss, ochre mud by the rivers, woods down to the floor | dark basalt with laterite | 42% → 100% |
| Rift rim, north (glass) | dark peat and pale lichen under short turf, tan scree | brown-grey gneiss | 27% → 100% |
| Rift rim, south (black) | blue-black gravel, black peat, dark turf | faces polished like steel | 33% → 100% |
| Rift rim, west (veiled) | moss everywhere, copper-red peat in the hollows | wet grey gneiss | 0% → 100% |
| Labyrinth | buff loess, dry gold steppe, reeds in the slot floors, snow on the bastions | grey and buff rubble with ribs baked red, under a dark basalt cap | 0% → 100% |
| Firebliss | black and brown ash, red scoria on the cones, sinter at the vents, green only in the warm vales, ice on the highest cones | flow-banded lava with obsidian | 0% → 100% |
| Copper Glacier | grey outwash and pale rock flour, rust gossan scree, and the ice: white firn, blue where it breaks | gneiss with green and blue ore | 0% → 100% |
| Godshearth | warm brown soil, white sinter aprons, orange mats in the runoff | black basalt with amber glass beds | 100% |

Three neighbours have rows too (the Godthrone, Ricochet Peaks, and "outland" for every place no outline claims), so no place is left
undrawn. Smaller provinces borrow the nearest row (`borrow` in the rules). The map's box holds every named outline; past it, where the
scale model itself ends in the west, the edge's own ground runs on.

## 4. The western hand-off

`openworld/xanadu-sphere/handoffs/HANDOFF-TERRAIN-WEST.md` on branch `claude/gx-west-bbdc7f` (2026-12-23) says how the Rift, its rims, the
Labyrinth, Firebliss and the Copper Glacier were baked and dressed there. It changed five rules here:

| What it does | The rule now |
|---|---|
| The Rift's woods run on down under the lake flats' line | that line is Xanadu's alone: `woods.off_the_flats` |
| Rock and scree show on gentler slopes in the Rift and on its rims | their slope, scree and rock rows start lower |
| The Labyrinth: red walls, pale floors, dark varnish | ribs baked red in grey and buff rubble, and a dark cap from 4,300 m up: `rock.cap_m` |
| Firebliss: dark lava, red scoria | red scoria on the cones' slopes |
| Ice where the warmest month stays frozen; firn, blue ice, ore veins | `ice_m: "climate"`, `ice.sheet`, `ice.ore_veins` |

It also moved the Labyrinth's gate onto the Labyrinth's ground: it stands in the Kimr's country, which now borrows that row.

**The two are one since 2026-12-24** (merge 89ee34c55). With the soils off, that branch's vent, lava and ice stand as it draws them: without
`--soils` the ground's shader is that branch's file to the letter. On, the vent lies in Firebliss's ash and red scoria, the canyons have
their dark cap, red ribs and snow, and the rules draw the ice in place of its own block. The control map was baked again on the wider
coarse sheet, and keeps the new stations on their own ground.

**Its list of weak points, and where they are met:**

| The hand-off's weak point | Here |
|---|---|
| Large cliffs are smooth: "the biggest gain available" | T5. Light and colour are done |
| Five rock classes for the whole world | gone under the rules: each biome names its own two rocks |
| No erosion: no fans, no scree cones | drawn as ground at the borders (tongues); as shape in T5 and T6 |
| Square patches of another green from above 900 m (`_near_step` ignores height) | not touched: that branch changes the same file |
| The far-west tiles are smeared past x -324.8 km | not touched: the scale model ends there |
| A 473 m ramp at the Rift's east wall | the owner's call (section 7) |

## 5. The steps

**T1. The timing gate.** New ground must replace old ground, not add to it, and there is no room to add: on the owner's laptop (RTX 5060
held at 40 W, 1920 x 1080) the high rift already takes the card 28 to 31 ms a frame (measured 2026-12-23). There is no card here, so the
shader's own work was estimated with Mesa's compiler set to an AMD card of that class:

| The whole ground shader | Cycles | Registers a pixel |
|---|---|---|
| Today's | 28,400 | 94 |
| The rules', first version | 86,600 | 194 |
| The rules', now | 30,600 | 93 |

That is 8% more work in fewer registers, and an estimate, not a time. (Over about 96 registers the card runs fewer pixels at once and
the estimate jumps by a quarter. What holds registers is any value worked out early and used again late, and the compiler joins equal
expressions by itself: work a value out where it is used, and write it a hair differently the second time.) This prints the milliseconds a
frame for both, from the same five eyes in one run, the high rift among them (the quotes are for PowerShell):

```
python tools/harness.py lock --desc "terrain rules timing" --priority --lane rtx '--' godot --path godot --resolution 1920x1080 --script res://tests/xanadu_terrain_look.gd '--' --drawn --frames=200
```

It passes if the rules' ground is within a millisecond of today's at every view. If it fails: draw one soil in place of two past 60 m
first, then take the slabs off the jointed rocks past 100 m. (With `--views=places` or `--views=borders` in place of `--frames=200` it takes
the pictures of the places and the borders instead, before and after, into `shots/xanadu-terrain-look`.)

**T2. Plants and stones.** Until this is done the blades and bushes still stand where the old ground was green, so the Catch would have
grass on its dunes. Four places to change, each to ask `BiomeSoils.at` and the biome's `sward` and `woods` rows:

- `xanadu/xa_sampler.gd` `kept_out` and `grass_fields`: the blades, by the same noise the ground uses (`xa_bushes.gd` already has it on
  the CPU), so grass stands exactly where the ground is green.
- `xanadu/xa_bushes.gd` `_place`, and the far bushes the ground paints.
- `xanadu/xa_flora.gd`: trees outside the biomes that have a kit. Their borders already use the same widths.
- `krator/rocks/krock_scatter.gd`: talus under each biome's own scree angle, in its own rock.

The western branch does part of this for its five regions, by a mask of its own (`xa_west.gd`): no grass on ice or lava (`barren`), flowers
by region (`palette_at`), the Rift's plants lent to the open country. Merge it first, let those three ask the table, and do the rest alike.

**T3. On by default.** `--soils` becomes `--no-soils`, and the Twins' and Opal Valley's own shader blocks move into their rows.

**T4. The land itself: done 2026-12-24.** All fifteen places stand on 16 m land: 53 tiles, seven of them new, under the High Rift, Oidong's last
corner and the Godthrone's. The tiles are git-ignored, so **each machine bakes its own, once, after the SE and the western bakes**:

```
python openworld/xanadu-sphere/tools/bake_high_rift_expansion.py
python openworld/xanadu-sphere/tools/bake_high_rift_expansion.py --check
```

(410 s here on four slow cores for the tiles, the seams and the merge, and 226 s more for a longer round of stitching, which a fresh run now
does in one go; that run whole has not been timed.) It cures what the owner saw there on 2026-12-24, "some linear and square artifact on high
rift", and most of it was in every place on the coarse layer:

| What was seen | Why | The cure |
|---|---|---|
| straight creases, saw teeth along rims | a height every 128 m, joined by straight lines | seven tiles; and `xa_region_ground.gd` reads the coarse layer as a smooth surface (a cubic B-spline) wherever it still shows |
| square and eight-sided pits, streams with corners | the scale model's own pixels, 100 m of drawn ground each | the tiles round its steps, let its outlines wander by less than a pixel, and stand each wall over its talus (`NaturalLand`) |
| walls sunk under the lakes' rims | the shore's grading, made for hills, cut cones back into 2,500 m walls | it shapes a wall's foot alone |
| a straight step of up to 924 m where the baked ground ends | nothing joined a tile's open side to the coarse layer | brought together: 0.15 m at most now |
| straight ridges to the horizon | the coarse layer stopped there and its last column ran on; so did the scale model past its south and east ends | 512 more columns, and a rolling upland past the map's end |
| stripes of climate, in 23 tiles and most of the coarse layer | each bake read rain and warmth in a box of its own | read again from the model (`mend_climate()`; no ground is moved) |
| rims drawn round as with a pen, even lines and rows of dots on the walls | black scree along every rim, a brick-bedded picture on rock without beds, cracks thinner than a pixel | the row's own colours and rock; a crack fades out as it goes under a pixel |

Left as they are: the SE's tiles (-11,-5) and (-12,-5) keep eight-sided pits, the southern part of (-16..-13,-3) lies past the map's end on
run-on heights, and two western edge tiles, (-21,-7) and (-21,-6), end in steps of 300 m. All are other bakes' tiles, and stations stand on
some: baking them again is the owner's word. The scree of the other rows was looked at for the same fault: none is as black against its rock
but the Catch's (varnished, by its notes) and the Godthrone's (black by ruling).

**T5. Cliffs.** Beds, cracks and ledges are drawn now, but only as light and colour: against the sky, or from 30 m, a face is still smooth.
The western session found the same thing on its own and calls it the biggest gain left: detail that follows the fall line and the
strata. The rim's answer (`hero/PLAN.md` step 5.3) is real ledges near the eye. On the sphere that means pushing the drawn faces out by
the same ledges within about 200 m, so light and shape agree.

**T6. Wear.** One more map, baked like the first: trails, wheel ruts, banks and gravel bars, soot and runoff at the stations. It should hold
which way the ground drains, too: on a steep cone the soils lie in blots today, where scree and wash run down it in streaks.

**T7. The stations.** The testbed's scenes keep their own ground shader today. Reading the same rows would make a station and the open
world around it match.

## 6. The checks

- `bake_high_rift_expansion.py --check` (24 checks, each with its negative): no seam steps over 0.2 m, no open side stands off the coarse
  layer, no crease along its cells, no more wall along the model's pixels than chance gives, no climate run on.
- `godot/tests/xanadu_wide_smooth_test.gd` (headless, 6 checks): the coarse layer's creases, against the straight reading.
- `bake_terrain_control.py --check` (20 checks, with their negatives): the map is the rules' own, every built station keeps its own ground,
  no border steps more than 0.30 in 60 m, scree falls from the upper side, what climbs by the hollows is in them, and snow lies where the
  model stays frozen (98.7% of the map).
- `godot/tests/xanadu_terrain_rules_test.gd` (headless, 33 checks): the rules name real soils, the table holds what the rules say, the
  map and the shader agree, a patch covers the share it is given, and the snow line passes from biome to biome without a step.
- `godot/tools/pack_biome_soils.py --check` (8 checks): where two soils meet each is drawn on its share, at any distance.
- `godot/tests/xanadu_terrain_swatches.gd`: every biome on the same small hill, a picture each, in under a minute; with `--wall`, every
  biome's cliff. **Use it to tune.**
- `godot/tests/xanadu_terrain_look.gd`: the real land, before and after, and the timing. It shoots at 8.6 h: from about 8.8 to 10 h the
  giant hides the sun, and every picture comes out dark. Without a graphics card (software Vulkan) set
  `GALLIVM_PERF=no_aos_sampling`: its quick filter rounds the map to 8 bits, and faint panels of 64 m show on the snow. They are gone with
  it, and a card filters in more bits than that.

## 7. For the owner to decide

1. **Decided, 2026-12-24: "godthrone tip will be ti-basalt black".** The white cap goes. From 13,000 m up the rock, its first bed and its scree
   are titanium basalt (`#040506` to `#17191f`). Close to, it is black; from 17 km the air between lightens it, as it does every far thing.
2. **Snow elsewhere** lies where the climate keeps it. Xanadu keeps none. The Labyrinth, the Copper Glacier and Firebliss gain most.
3. **Far woods.** Xanadu keeps them up every hill (the ruling of 2026-12-07). The rules take them off the Catch, the Bowl, the Stalker
   Range and the SE outer wall, and thin them elsewhere.
4. **Six stations stand outside their own biome's outline** on the scale model: Opal's Rift Mouth (746 m into Xanadu), the Twins' North
   Arch, Sinter Gate and Catch Lookout (up to 590 m into the Catch), and on the western branch the Copper Glacier's pass (770 m into the
   western rim) and the rim's pass (1.8 km past it). They get the neighbour's ground until the outline moves.
5. **The Stalker Range has no kit of its own**, so its row comes from the scale model's notes alone and needs an eye most.
6. **The ramp at the Rift's east wall.** The honest cure bakes Greater Xanadu's two western edge tiles again, and other sessions build on
   them. The hand-off asks for the owner's word first.
