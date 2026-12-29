# The ground of Greater Xanadu, biome by biome (plan and first run, 2026-12-23; the western hand-off taken in, 2026-12-24)

The owner, 2026-12-23: "can we make a plan here for rolling oht the terrain improvements to the rest of the Greater Xanadu build? Let's
set up some transition / terrain rules for each biome, maybe do a small test run", with fifteen places named; and on 2026-12-24, that the
hand-off of branch `claude/gx-west-bbdc7f` "may help guide how we set up terrain in these regions" (section 4). This is step 5 of
`godot/krator/hero/PLAN.md` (the land, region by region) for the sphere.

What the ground is made of is now a table: one row a biome, one row a border. The ground's shader reads the table and a map of which
biome is where. A new biome is a new row, never a new block in the shader. It is built and tested, and **off by default**:
`xanadu_open.tscn -- --drawn --soils` turns it on. Without `--soils` the shader is the old file, but for Opal Valley's
seams, the outlines of its patches, gullies, far woods and far meadows, and the rows its two ground pictures lay in (T4b's second table;
`--no-opal-far`, `--no-woods-turn` and `--no-near-detile` give those back as they were).

## 0. Status

| Step | What | State |
|---|---|---|
| T0 | The rules, the map, the shader, and a test run on the real land | done 2026-12-24, off by default |
| T1 | Time it on the owner's card | **needs the owner's machine** |
| T2 | Grass, bushes, trees and loose stones read the same rules | done 2026-12-24, with `--soils`; the licensed rocks unseen (section 5) |
| T3 | On by default | after T1 and T2 |
| T4 | Detailed land under all fifteen places | done 2026-12-24. **Each machine bakes its own** (section 5) |
| T4b | The model's grid out of all the land | done 2026-12-24. **Each machine runs it once** (section 5) |
| T5 | Shape near the eye: the ground, then the cliffs | the ground: done 2026-12-24; the cliffs: 2026-12-25, both with `--soils` (section 5) |
| T6 | Wear: trails, banks, runoff | the trails and the beasts' tracks: done 2026-12-25, with `--soils`. Runoff and soot at the stations are left |
| T7 | The station scenes (the testbed) read the same table | last |
| T8 | The south-east tectonic basin, the same way | done 2026-12-25, its soils with `--soils`. **Each machine runs its land step once** (section 5) |
| T9 | What the walker sees past the feet: the land's middle shapes, standing rock, flowers, the light | done 2026-12-25, with `--soils` (section 5) |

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
| `godot/tools/pack_biome_soils.py` | packs 39 soils and rocks out of `core/materials/library` and the hero slice's own ground (512 px, 11.7 MB in Git LFS) |
| `godot/krator/biome_soils.gd` | loads it all into the ground's material |
| `godot/shaders/lib/biome_soils.gdshaderinc` | draws it |
| `godot/krator/land_shape.gd` | the land's shapes between the bake's 16 m posts and the ground underfoot (T9) |
| `godot/data/<land>/stands.json`, `solids.json`, `town_solids.json` | what stands, where a shape may not come: the stations' squares, and in them the pieces too stiff to lie on a hump and the floors the ground underfoot keeps off (`godot/tools/stand_pieces.gd` and `town_solids.gd` write down what is there, `openworld/xanadu-sphere/tools/stand_solids.py` picks them out, `--floors` last). **Run them again when a station is changed** |
| `godot/krator/land_ways.gd` | the trails as worn ground (T6) |
| `openworld/xanadu-sphere/trails.json`, `tools/lay_trail_lines.py` | where the two long trails run, and what lays and checks them (T6) |
| `godot/krator/trail_bench.gd` | the ledges they lie on in the loaded world (T6) |
| `godot/tools/hero_ground/bake_wide.py` | the three wide pictures: a rock wall, a meadow, a stony slope (T5b) |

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
`--soils` the ground's shader is that branch's file (but for Opal's seams, the far woods and the far meadows, T4b). On, the vent lies in Firebliss's ash and red scoria, the canyons have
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
| The rules', now | 31,500 | 95 |

That is 11% more work in one register more, and an estimate, not a time. (Over about 96 registers the card runs fewer pixels at once and
the estimate jumps by a quarter. What holds registers is any value worked out early and used again late, and the compiler joins equal
expressions by itself: work a value out where it is used, and write it a hair differently the second time.) This prints the milliseconds a
frame for both, from the same five eyes in one run, the high rift among them (the quotes are for PowerShell):

```
python tools/harness.py lock --desc "terrain rules timing" --priority --lane rtx '--' godot --path godot --resolution 1920x1080 --script res://tests/xanadu_terrain_look.gd '--' --drawn --frames=200
```

It passes if the rules' ground is within a millisecond of today's at every view. If it fails: draw one soil in place of two past 60 m
first, then take the slabs off the jointed rocks past 100 m. (With `--views=places` or `--views=borders` in place of `--frames=200` it takes
the pictures of the places and the borders instead, before and after, into `shots/xanadu-terrain-look`.)

That times the ground's shader alone. **The whole look on foot** (the land's shape, stones, crags, turf, shrubs and daylight that `--soils` has
brought since) is timed by the open world's own gate, once with `--soils` and once without: `godot/tests/xanadu_open_perf.md`, "The new ground
on foot", has the two commands. It passes if both stops hold 50 frames a second. If only one of these timings is run, it should be this one.

**T2. Plants and stones: done 2026-12-24, on with `--soils`** (`--no-rules-plants` leaves them as they were). `krator/biome_lie.gd` reads
the rules on the processor, by the same map, noises and limits as the ground's shader, so a blade stands where the ground is painted green.
On Xanadu's hillside the two agree square by square (56% of the ground against 55%, together 0.94). What asks it:

- the meadow (`krator/biome_testbed_grass.gd`): how much grows, its colour and how tall it stands. The Catch's dunes had 11,597 blades within 80 m
  and have none. (Its clumps were half a metre tall and yellow in every biome, so it began as a ring 50 m off, where the near ground's tussocks end);
- the bushes (`xanadu/xa_bushes.gd`), as strongly as the ground paints its far ones;
- the trees (`xanadu/xa_flora.gd`): none on bare rock or scree, in any biome; outside the biomes with a kit of their own they stand as thick
  as the biome's woods, so there are none in the Catch, the Bowl, the Stalker Range and on the SE outer wall;
- the undergrowth (`xa_flora.gd` too): none on bare rock or scree; Xanadu's own, where no kit has a list, as thick as the place is green,
  and so its boulders, each under a mat of moss: on the Catch's dunes that was a dark plate on every stone;
- the loose rocks (`krator/rocks/krock_scatter.gd`): talus from the biome's own scree angle, in its own kind and colour of rock. The rock
  packs are not in every checkout: `tests/third_party/rock_scatter_test.gd` checks it where they are, and **nobody has looked at it yet**.

**Nothing grows where it is too cold, with or without `--soils`** (`--flora-in-the-cold`: as it was). East of the High Rift, at -17 °C and
144 mm of rain, tree ferns, moss and toadstools stood on the snow: the plants' alpine zone ended at -13.5 °C and gave the ground back to the
valley's lists, and the summits (0 mm, -40 °C) were taken for cells with no data and guessed at 10 °C. The high ground is read as it is now:
the country's plants end between -8.5 and -13.5 °C, Oidong's and the High Rift's own floor between -15 and -22. On the drawn land that is at
some 700 to 1,000 m. Below 340 m the climate's odd cold cell is not believed, as before.

The western branch's own mask (`xa_west.gd`: `barren`, `palette_at`, the Rift's plants lent to the open country) still stands beside this and
does no harm; it can go when T3 turns the rules on for good.

**T3. On by default.** `--soils` becomes `--no-soils`, and the Twins' and Opal Valley's own shader blocks move into their rows. Two tests
ask for the old ground and need bounds of their own for the new one first (run with `--soils` on 2026-12-29): `xanadu_sward_speed_test`, because
the turf's tufts and gaps are made in the bulk reader alone (0.66 of the blades the slow way counts, and up to 0.16 m of height between them),
and `xanadu_oh_test`, because the ground laid at the High Rift's stations carries the land's low humps (up to 1.4 m where the check allows 0.3;
what stands there stands on them). Both pass in full without `--soils`.

**T4. The land itself: done 2026-12-24.** All fifteen places stand on 16 m land: 53 tiles, seven of them new, under the High Rift, Oidong's last
corner and the Godthrone's, and one, (-11,-5), baked again in place of the SE bake's (nothing stands on it). The tiles are git-ignored, so **each machine bakes its own, once, after the SE and the western bakes**:

```
python openworld/xanadu-sphere/tools/bake_high_rift_expansion.py
python openworld/xanadu-sphere/tools/bake_high_rift_expansion.py --check
```

(Eleven minutes here, on four slow cores with other work beside it.) It cures what the owner saw there on 2026-12-24, "some linear and square artifact on high
rift", and most of it was in every place on the coarse layer:

| What was seen | Why | The cure |
|---|---|---|
| straight creases, saw teeth along rims | a height every 128 m, joined by straight lines | seven tiles; and `xa_region_ground.gd` reads the coarse layer as a smooth surface (a cubic B-spline) wherever it still shows |
| square and eight-sided pits, streams with corners | the scale model's own pixels, 100 m of drawn ground each | the tiles round its steps, let its outlines wander by less than a pixel, and stand each wall over its talus (`NaturalLand`) |
| salt and pepper where snowy land folds away from the eye | a pixel there is sixty metres of ground long, and one look into it finds a drift or none | the mean of three looks along the pixel (`es_ground.gdshader`, the snow) |
| a dead straight row of blue dots across a plain | a river six metres wide seen from six kilometres off is thinner than a pixel, caught by one and missed by the next | it fades as it comes down to a pixel's width (`shaders/water_flow.gdshader` `use_thin`; `--no-water-thin`) |
| dark patches with hard edges, and rows of dots, on the Godthrone's black flanks | the gloss of a face turned from the eye is whole up to the edge of the light and gone past it, and black rock is all gloss | there it comes in with the light (`es_ground.gdshader`, `light()`) |
| a stream in straight and 45 degree pieces, a gorge with ruled walls | the river's line is the model's, and its walls were one slope drawn along it | the line goes where the ground round it has wandered to, its corners rounded; the walls run in and out and are cut by gullies |
| walls sunk under the lakes' rims | the shore's grading, made for hills, cut cones back into 2,500 m walls | it shapes a wall's foot alone |
| a straight step of up to 924 m where the baked ground ends | nothing joined a tile's open side to the coarse layer | brought together: 0.15 m at most now |
| straight ridges to the horizon | the coarse layer stopped there and its last column ran on; so did the scale model past its south and east ends | 512 more columns, and a rolling upland past the map's end |
| stripes of climate, in 23 tiles and most of the coarse layer | each bake read rain and warmth in a box of its own | read again from the model (`mend_climate()`; no ground is moved) |
| rims drawn round as with a pen, even lines and rows of dots on the walls | black scree along every rim, a brick-bedded picture on rock without beds, cracks thinner than a pixel | the row's own colours and rock; a crack fades out as it goes under a pixel |

What it left in the other bakes' tiles (eight-sided pits, terraces and run-on heights past the map's end, steps of 300 m at two western edge
tiles) went with T4b, but under and beside what stands. The scree of the other rows was looked at for the same fault: none is as black against its rock
but the Catch's (varnished, by its notes) and the Godthrone's (black by ruling).

**T4b. The grid out of all the land: done 2026-12-24.** The owner: "fix grid look everywhere". One more step after the four bakes, which stay as
they are:

```
python openworld/xanadu-sphere/tools/bake_natural_land.py            # four minutes here
python openworld/xanadu-sphere/tools/bake_natural_land.py --check    # half a minute
python openworld/xanadu-sphere/tools/bake_natural_land.py --undo     # the land as the bakes left it
```

**Run it once on each machine, after the others** (it bakes the High Rift first where that was never done). From then on each of the four bakes takes
it off before it starts and runs it again when it is done. The land as the bakes left it is kept, and the game still draws it:
`--drawn-dir=res://data/xanadu-drawn-natural/before/`.

- **Nothing that stands has moved.** The game writes down what stands (`godot/tools/xanadu_stands.gd`, into `stands.json`: 236 boxes, 232 discs and
  the trail). The ground there and 48 m round it keeps its heights to the last step and its climate; over the next 900 m it goes over into the new
  land. That holds 2% of the land. A town that lays its own ground is held as far as it lays it, its easing strip with it. The twenty lake towns
  bring theirs as files (`godot/data/xanadu-lake/ground/`, Git LFS): where those are pointers the game skips them without a word, and a list written
  there lacks them (the first one did; no house stood wrong, but the strip round the lots did, by up to 32 m at Hive). The script stops there now
  and says what to fetch. **After placing or moving a town, a station or Abora's trail, run that script, then the bake** (the two long trails are
  laid on the land after it: T6): `xanadu_natural_land_test.gd` fails until both are done. The game looks for some places itself, on the ground it finds (Opal Valley's canyon pools): if the script's `--check`
  then names one that went elsewhere, `--hold` writes the new place down as a "spare" that is held too, and the bake is run once more (two spares
  today).
- **Outlines**: every contour is rounded by its own bend, so stairs and saw teeth go while a wall stays as steep and a pit as wide; then the ground
  wanders by a pixel or two over kilometres, so nothing runs straight along the model's grid.
- **Streams and lakes** go with the ground. A stream loses its corners and its gorge follows it; its bed falls as it fell. A lake loses its square
  shores and keeps its level, its name and its size. No pond is lost. Where held ground had cut a lake off in a ruled line (five: the Gate-Bell tarn
  the plainest), its water runs on over that ground to the shore its own hollow gives it, no deeper than 8 m and no further than 170 (`run_on`).
  Where a lake's water ended in the air it has a lip of rock (76 lakes: at the head of a gorge the model holds a lake by its pixels alone, up to 300
  m over the ground beside it), and where the land ends, a shore. A stream that runs out there leaves over a sill; beside a gorge that only passes by
  the lip stands in the lake; and where a stream comes in lower than its lake, the water stands up its valley.
- **A brook bends by itself** (`brooks`). 100 m of brook are one pixel of the model, so between its corners it ran straight, and the bakes had cut its
  bed cell by cell: three cells of floor, then a first step of 7 m. Its banks ran in stairs or dead straight along the map's rows, and from a hill a
  row of even teeth stood along it. It has small bends now, every 100 to 200 m and up to 20 m out, and its channel is laid again round them: as deep
  as it was, its edges wandering, its bank gentler inside a bend and steeper outside. Not the corridor's rivers (`xd.river.`: the game cuts those), nor
  where one falls steeply, meets a lake, or runs by anything that stands.
- **A rim must hold the game's own flood** (found last, by looking: a plank of water hung along the outside of nine rims). The game floods a lake from
  its rows over any ground under its level, in steps of up to 16 m. A rim one cell wide let it through, and a row that reached past a rim began a
  second water beyond it. So a rim is two cells wide where the ground falls away behind, and every row ends on it (`lips`, `to_rim`); `spills` is
  the game's flood again, for the check. Its outer face wanders by itself, and a ruled wall of the model's close behind it goes under it (`walled`).
- **Slopes** get spurs and gullies that run downhill and join, and the fine relief the rounding took.
- **The map's end and the open sides**: past the scale model's edge the rolling upland instead of a flat sheet, and no step where the 16 m land ends.
- **The west's masks go on past its tiles.** Its bake lays the Rift's bare rock, woods and flowers on its own tiles only, and they stopped in a ruled
  line at x = -256 km. They now give out some five kilometres on, further along the ribs than in the hollows (`WEST_ON`). The Rift's eastern end keeps
  Xanadu's plants, as it had them.

| Land | The weave | Streams dead straight for 200 m | Streams within 3 degrees of a 45 degree way (13% by chance) |
|---|---|---|---|
| Middle: Erehwon, Oidong, the Twins (16 tiles) | 3.68 -> 1.00 | 59% -> 27% | 24% -> 15% |
| West: the Rift, its rims, the Labyrinth (16) | 2.24 -> 0.99 | 57% -> 5% | 44% -> 15% |
| South-east: the Bowl, the wall, the Stalkers (13) | 1.90 -> 0.98 | 44% -> 4% | 44% -> 17% |
| Godthrone's corner tile | 1.43 -> 1.00 | 40% -> 2% | 48% -> 18% |
| High Rift (7), its ground cured before | 1.08 -> 1.08 | 12% -> 1% | 19% -> 16% |

(The weave: how much stronger the ground's waves of one model pixel are along the map than across it; 1 is none.) What is left of it: 27% of the
length of the middle tiles' streams still run straight, most through held ground round the towns, and the corridor's rivers get no bends of their own.
Banks and drops one cell wide that keep to a row of the map for 100 m and more, in open land and in sight: 382 before, 53 km of them, and 16 now, 2
km. 36 more lie on held ground, which may not move. Flooded as the game floods them, the lakes ended over ground 1.5 m and more lower along 26.0 km of
their edge, 19.4 of it over a rim; now along 3.6 km, none of it over a rim: where a stream runs out on held ground or in the bed the game cuts itself
(the corridor's `xd.` lakes: a ruled end up to 22 m over the stream, still to do, in `carve_rivers`), and one lake at the Labyrinth's pit that the
game takes away. The pit was the game's own doing: its plumb rim, and that lake hung over its tarn, are cured where the game digs it
(PLAN-WEST-EXPANSION.md section 3's list). Of the 142 basins the game digs it was the only one.

**The same look came out of the shader too.** With the land clean, what still ran ruled across the pictures was painted there, and is cured there
(the first six are in the plain look, without `--soils`; the first five in every world on this ground shader, the sixth where a world asks):

| What was seen | Why | The cure |
|---|---|---|
| Opal Valley's far walls in even rows, like brickwork | its seams of opal lie at one even spacing, and a line thinner than a pixel is caught or missed by rows | they lie uneven, some left out, and go over into their mean as they come down to a pixel (`es_ground.gdshader` `opal_far`; `--no-opal-far`) |
| the far woods of a whole country in columns and rows, their edge in rows of dots where a slope runs away from the eye | the three sizes of the noise they are cut from all lay squared to the map, and the finest was thinner than a pixel | they lie turned against each other, and each goes over into its mean as it comes down to a pixel (`es_ground.gdshader` `woods_turn`; `--no-woods-turn`) |
| without `--soils`: bare soil, turf, flowers, snow, desert pavement and ice in blocks with straight sides; and every far mountainside lit as a lattice of squares, like a circuit board | the old look cuts each kind of ground, and the far slopes' gullies, out of one or two sizes of a noise that all lay squared to the map | each is turned and bent, and every kind of ground covers as much as it did, to a part in a thousand (`es_ground.gdshader` `patch()`; `--no-woods-turn`). The patches lie still now when the world's origin moves; they were read at the moved place |
| the woods above a lake's flats end in a dead level line all round the valley | the flats' line was one height | it rises and falls, by up to 130 m and only up from the flats (`low_y`; `--no-woods-turn`) |
| the meadows from about 150 m on in scales, like a reptile's skin | past the last drawn blade the grass was a low dome with a dark seam round it in every cell of a 2.2 m grid, all of one size | the swells of uneven grass, of four sizes from 1 to 12 m, each turned against the others, that run into one another; as light on the whole as the domes were, near and far (`es_ground.gdshader` `SWELL_*`, THE SWARD'S BODY; `--no-woods-turn`) |
| without `--soils`: turf, shingle and bare ground like woven cloth from 40 m up, and in rows to the horizon on foot | the plain look has two pictures for its open ground, a metre and a half wide, repeated square to the map, and their copies 6.3 times as large for the distance, repeated every 10 m | the ground is cut into bent, ragged cells as large as the picture, and each begins in a corner of its own: as many reads as before, and no more work for the card to speak of (29,922 cycles against 29,865 by the compiler's count, 96 registers; `es_ground.gdshader` `own_corner`; `--no-near-detile`). Turf and soil show no border between cells, but a pebble cut in two does, at a walker's feet: the stony picture lies whole within 7 m of the eye, and in its cells from 14 m on (`WHOLE`). Greater Xanadu and the south-east basins ask for it; a scene that does not is as it was |
| a wall of beds like a striped awning, and a fine hatching on it from afar | every fifth bed made a ledge from end to end, with snow on it, and its lip is a hard step | the ledges come and go along the wall, and are gone at four pixels a ledge, the snow on them sooner still (`bs_bed`) |
| patches of sand, gravel and snow with straight sides and square ends, from some kilometres off | a noise is made on a grid, and cut at a level it shows it, where all its sizes lie the same way or the finer ones have gone under a pixel | each size is turned against the others and bent by another (`bs_patches`, `bs_snow`, the forty-metre drifts; the plants' twin in `krator/biome_lie.gd`) |
| where two biomes' rocks meet, torn patches like old paint, or level panels with hard ends | the line between them was broken by noises ten times as long as they are tall, and level ones too where the rock has no beds | between bedded rocks the one thins out into the other in lenses thirty times as long as tall; where either is not bedded, in steep tongues, the three sizes of their noise leaning three ways: plumb, they were a row of posts on a far wall (`bs_ground`) |
| a far cliff of jointed rock in speckles, like knitted cloth | each slab leans its own way and has its own stain, and from a kilometre off that is a mosaic of tiles a few pixels wide | from there the wall's own ribs carry the light and the slabs a third of it, its stains run in long upright streaks, and where it leans back to a slope they keep their hue and lose nearly all their dark: there they lay like a leopard's spots (`bs_bed`) |
| a bank of bedded rock cut by upright joints at even steps, like a comb | its joints were ruled at one spacing | they lean, lie uneven, open and close, and some go through a whole bed and some through half (`bs_bed`) |
| the trees in flower in the far woods as pink and orange tiles, all square to the north | each was a cell of the map's own grid | each is a whole crown of the canopy (`woods_turn`) |
| a woven pattern over cobble, gneiss and salt, from the air | a soil's picture is a few metres wide, so from up there it lies across the view a hundred times, and the blotches left in its smallest copies line up | the small copies are drawn toward their mean where the pictures are cooked (`cook.gd` `calm`), so it costs nothing to draw; `--soil-weave` |
| far flowers on a slope as round discs in ruled rows (Oidong, Opal Valley, the Bowl; with or without `--soils`) | every patch lay at the middle of its cell, and the shader's dice ran out of digits a few kilometres from the map's middle, so all came out alike | they lie anywhere in the cell, each with its own size and outline, on dice that hold everywhere (`krator/wildflowers/README.md`, "Out of rows"; `--flower-rows`) |

The control map (`terrain_control.png`, which biome's ground is where) goes by the land's hollows and heights, so it was baked again on the new land and is
committed with it. On a machine that has not run the step yet the borders of `--soils` lie a pixel or so beside the old hollows, and nothing else differs.
Where one biome's loose rock runs down into the next it now keeps to the hollows a little more (`runout()`): on the rounder land it had spread too evenly.

The middle tiles may be baked anew (`bake_drawn_ground.py`): its river numbers are mended (2026-12-25; each river the game goes by keeps its number by its scale-model id, `bake_corridor.RIVER_NUMBERS`).

**T5a. The ground underfoot: done 2026-12-24, on with `--soils`** (`--no-near-ground` leaves the flat ground, `--no-near-grass` only the
blades). The owner: "i'd like to get the microterrain looking as impressive as the hero slice too". From a walker's eye the ground was a
flat sheet with stones painted on it. Within 58 m of the eye it now has a shape (`godot/krator/near_ground.gd`):

- **The ground itself** is drawn on six rings of ever finer cells, down to 3 cm at one's feet, with the ground's own shader. Each soil has its
  relief (a cobble stands 6 cm, a gravel 2) and a shape of its own over it: ripples on a dune, plates on a pan, tussocks on a steppe, clinker on lava,
  heave and lumps on the rest. On a slope the rain has cut rills.
- **It shades itself.** Two maps go with the walker, 32 m at 3 cm and 128 m at 12 cm. Each tile of them is worked out once, as one comes upon
  it: the relief, how stony it is, how much grass; then how much of the sun and the sky each spot sees past the lumps, stones and tussocks round it.
- **Loose stones** in four sizes, from the hero slice's scans, lie where the soil is stony, in drifts, half sunk, in the biome's own rock. Within 14 m they wear its two rocks' own
  pictures, pores, veins and small joints (`--smooth-stones`): without them they were pebbles of clay.
- **Grass:** tussocks and short growth where the rules paint grass, and in dry country single tussocks of bunchgrass. The short growth shades the soil it
  stands on, and a blade lets through nearly the light it gives back: seen against the sun a meadow had been dark hairs on a pale floor.
- **Hollows:** how much of one the turf takes is the biome's own (`"grass"` in its `hollow`). A pan and a bog are bare, a still mountain meadow is greenest there.
- **Past it** a plain was still a table top. From 1.7 m up a pixel 100 m off is 8 m of ground long, so only what stands up shows there. Field
  stones do: single ones and clusters, 0.6 to 3 m across, out to 420 m, as many as the soil is stony (89 a hectare on the High Rift's cobbles, 28 on
  the Rift's floor, 5 on Xanadu's grass), in the biome's own rubble. They are the repo's own seven scans in the rock stream (`krator/rocks/README.md`, "Field stones";
  `--no-field-stones`). Under them the soils' wide reading and low swells of the land lean the light.
- **Slopes** carried a noise cut at its middle: loops, each with a razor's edge for a rim. Water runs down, so the gullies do now
  (`bs_gully` in `shaders/lib/biome_soils.gdshaderinc`): three sets, 180, 64 and 24 m apart, each laid along the fall of the land as the
  wider ones have already cut it. The small ones run into the large from both sides, deep on the spurs, all but filled in the floors.
  They are light and shade on the land, not cut into it: against the sky a slope is as smooth as before (T5b).
- **Snow** lay in patches with straight sides and flat ends, all one way: its noises shared one grid. And they were laid in the frame that
  moves with the walker, so every 4 km all the patches changed. It lies in drifts now, drawn out along the region's wind (24 degrees, as
  the dunes), and stays longest between the swells, in the gullies' floors and in the shade. The ground beside it is wet. Where one row
  of pixels lies many metres from the next on the ground its edge is soft, or it breaks into rows of dots.
- **A drift is a thing, not a colour.** On foot some 12 cm of it stand over the bare ground, rippled across the wind, with the hollows the sun
  melts. One function (`bs_snow`) tells the paint and the ground's shape where it lies. They had one each, and the shape's pressed stones
  and relief flat in all snow country, drift or no drift: that was the grey carpet up there.
- **The high bare ground** was churned sand: the scree's picture was rounded gravel, where the frost breaks slabs. It is the library's
  `rock.basalt.frostshatter` now, standing 13 cm, and a biome whose high soil is fines has it for its patches up there: a fell field.
- **Where the high soil begins** lay above the ground that stays frozen in three rows. The south-east outer wall's comes in from 5,900 to 7,700 m now,
  Ricochet Peaks' and the borderland's from 5,700 to 7,300. And the High Rift's white spring crust covered half of every hollow, like a
  cow's hide: a quarter of it now.

Each soil's numbers are its `near` entry in `terrain_rules.json`; no bake. The field stones over a metre across are solid. The rest has no
collider: the walker's feet stand on the land as before, and whatever lies under them is pressed flat.

**The soils' relief is new.** The library's normal maps were made from the photographs' brightness, so a dark stone was a hole and a pale one a
bump: against the few sets that were really scanned they agree 0.12 (1 is the same, 0 is chance). A depth model reads the same photographs at 0.63 on
cobbles. `pack_biome_soils.py --relief` makes them again (it needs the model, about 400 MB, outside the repo; its results are kept in
`godot/data/ground_layers/biome-soils/relief/`, so nobody has to). The four sets that were scanned keep their own.

**What it costs is not known yet**: it needs the laptop (T1's command, with `--states=on`, times it with everything on). By the compiler's estimate the shader of the
ground underfoot takes 31,400 cycles in 95 registers against today's 28,600 in 95; the stones and the grass come on top.

**T5b. Cliffs, and the hillsides past the last blade: done 2026-12-25, on with `--soils`** (`--no-wide-ground` leaves both as they were). Between the grain of a
soil's picture (2 m a tile) and the land's posts (16 m) there was nothing: a cliff was a curtain with beds painted on it, and a hillside
from sixty metres off was airbrushed. Three pictures fill that gap (`godot/tools/hero_ground/bake_wide.py`, 40 s, from the hero slice's own scans):

- **A wall:** the scanned cliff and faces, some ninety side by side and one behind the other, on a square that repeats. It is laid on whatever is
  rock and steep, from the side, at three of four sizes at once (a tile of 43, 168, 654 or 2,550 m, by the metres in a pixel), so a face has its
  blocks at one's feet and its buttresses from over a valley. Ledges, joints and clefts lean the light and hold their own shade; the biome's beds colour them, and
  its snow lies on them. A wall that looks between north and east is read from both sides, the one passing into the other over some fifteen degrees: cut
  from one to the other it hung in strips, like torn posters.
- **A meadow and a stony slope,** seen from above, where the drawn grass and the near ground leave off (24 to 80 m): hummocks and tussocks, straw where they
  catch the light; or scanned stones by the thousand, as many as the soil is stony. None on a dune, a pan or a salt.
  Since 2026-12-26 a slope is read by its height and along its contours, twice as long as high: from above, a hillside seen along its valley, at some
  ten degrees, was brush strokes. And at a size at which a hummock or a stone is a few pixels wide: at the largest the picture's own pixels allow, one stone covered a whole
  run of rubble, so red screes lay flat on the hill. Rubble has the shadows between its stones, and its broadest reading runs down the slope, as it comes down.
- **Borders on a hillside** (2026-12-26): from afar and aslant all but the widest of the noises that tear a border average out, and rock, scree and turf met in soft
  blots, like spilled paint. There a tongue of forty metres by twelve, running down the slope, pushes the border to and fro, the rock's the other way from the
  soils', so rubble fans out between ribs of rock. All of it together costs 0.4 % more by the compiler's estimate, in the same registers.
- **No constant share of a second soil** (2026-12-26): where two soils lay at the same middling share all over (a tenth of cobbles in a meadow's hollows, a third of
  turf in pine litter), the blend by their reliefs let the same highest stones or tufts of the picture through in every tile: a paving, and rows of turf. What of a hollow
  grows no grass is now its lowest middle, and the lesser of any two soils stands in clumps of a step or two with the other between them.

A pixel is rock or it is meadow or it is rubble, so one read serves for all three. By the compiler's estimate it costs the shader 0.7% (32,193 cycles in 95 registers,
31,948 before); read one by one, in two registers more, it was a quarter. **Dropped:** pieces of scanned
cliff set on the walls themselves, in courses and as buttresses, to 2.2 km. From afar they were popcorn, from near they hung by their open undersides.
**Left:** against the sky a wall is still as smooth as its posts, 4 m apart at the nearest.

**T6. Wear: the trails done 2026-12-25, on with `--soils`** (`--old-trails`: the plain brown strips; `--no-tracks`: no beasts' tracks). They run where the drawn
land's index has them (`trails`: Erehwon to Theodiga to Qiblai, and Abora's).

- **A trail is ground** (`godot/krator/land_ways.gd` finds the nearest one; every shader and planner asks the same function): a tread worn a few centimetres deep and
  as wide as it is trodden, a wash down the middle where it is steep, low banks, and shoulders of land on either hand. Each biome names the soil that is laid
  bare (`"path"` in the rules).
- **What is kicked aside lies along the edges:** rubble in drifts, heaped here and gone there, by the hero slice's own path. Heaps are a rubble's sizes, 8 to 45 cm; a trail's stones were 6 cm across
  and lost in the grit.
- **The tread is a scanned trail** (2026-12-26): the hero slice's own path (Poly Haven's `rocky_trail`, CC0) is the last soil of the table, `trail`, and nineteen biomes lay it
  bare, in their own colours; Twins, Rift, Firebliss, Godthrone and the maars' floors keep their ash. Stones are trodden into it, and more of those along it are of the beds' colours and
  fewer of the scree's. Up to four crags stand by it in a stretch, and then none for a while.
- **A beast's track is worn smooth** and half as deep as a trail: with a trail's rubble in it, it was a dark ditch. It is 38 cm wide by and large, and ragged for its width: here the turf
  closes over it, there they have stepped off it (`BS_HOOF`). With a trail's own fray in small it was a runner of carpet, one width from end to end.
- **A trail winds** (2026-12-26): in 60 m it leaves the straight by 2.7 and 1.7 m on the two long ones, where the bake's lines did so by 0.7 and 0.4 and a path was a ruled
  strip past the first steps. Only where its bench is wide and level enough (`BENCH`), and not where it crosses a river (`CROSS`: 16 m from the river's own line; it runs straight for
  44 m to either side and winds in full from 80 m on). Beside a river it winds as elsewhere. (It was held straight wherever one ran within 44 m: three kilometres of the two trails for that reason alone.)
- **A bridge is a crossing, and runs from bank to bank** (`xanadu_open.gd` `_decks_of`): a stretch of up to 120 m that hangs over its ground and comes near a river gets its
  deck whole: five on the two long trails, none more than 4 m up. Its boards run straight from the top of one bank to the top of the other, or in one low arch where the
  banks are too low for it to clear the channel's floor, and out over the shallow edges to where the ground meets them, and there they come down to the path. They are cut
  on the angle where the way turns. They are solid (2026-12-28): a body for each bridge, made with its timber, so one walks over it, and F or the map sets one
  down on its boards, not in the river under them. At each end an unseen ramp goes down into the bank: the walker's ground (4 m cells) lies up to half a metre under the drawn
  one there, and without it he stood before the longest bridge as before a wall. Asked of each few metres by itself, eight ends stood in mid-air, and boards hung in pieces up
  to 189 m over the dam's gorge. The decks lie on the tread, wherever it winds. The river is the one the game has cut (`region_streams`), which meanders off the index's line:
  the Ḍhom Ḍrāi by 69 m where the first trail crosses it.
- **A bridge is laid of boards** (2026-12-28; `godot/xanadu/xa_trail_bridges.gd`; before, one brown strip), in the timber of the provinces' village bridges: a board every 26 cm or so
  (657 on the five), 16 to 31 cm wide, 2 cm between them and their ends sawn by hand, each one of the 13 boards in the picture `wood.weathered_brown_planks`; two beams of
  `wood.timber` under them, a sill on either bank, and posts in pairs under a cap. Where the way bends twice within 0.7 m, as Qiblai's spur does, the boards turn over the stretches
  round it too: between the two bends alone they were three wedges, 10 cm wide at one end and 38 at the other. **A gap fades with its distance**: a board's side is lit as its top is at
  the upper edge and dark 8 mm down, and one sees the less far down it the further off it is. Lit as sides are, the gaps were black against the sun and broke up into dashes that ran
  about as one walked, from 5 m on. From 45 m on a stretch is one slab with the boards painted on, as bright as the boards to 4 in 100.
- **The long trails lie on the land as the game leaves it** (2026-12-27). They were laid and benched on the baked land, and what cuts that land when the world loads (the lake
  villages' floors, the dam's gorge, the rivers' banks) had left them hanging: the first more than a metre for 3.9 km, up to 224 m, the second for 5.6 km, up to 198 m. The cuts
  are as deep as they are meant to be, and reach no further: a village's floor is whole within 30 m of its lots and gone 250 m from them; its box, 4 to 5 km across, is only its
  page's grid. The trails ran through the villages. So:
  - **They run on lines of their own**, kept in `openworld/xanadu-sphere/trails.json` (the bake had routed them anew each time, on land that knew of no village but Theodiga).
    `openworld/xanadu-sphere/tools/lay_trail_lines.py` laid them on the ground of the loaded game, which `godot/tools/xanadu_trail_ground.gd` writes down: clear of every lot, of
    the lakes, of the quay's face and of the gorge, and off the floors of Lake Erehwon's villages. **After placing or moving a town, a cut or a river by a trail, run that script,
    then the tool**: it says what is wrong with the lines, and lays a stretch again (`--lay=0 --from=2200 --to=4000`). Then the bake.
  - **The rim is shaped round the lines and round the old routes** (the index's `routes`). Lake Erehwon's rim has its valleys and raised spurs from the bake, and these keep off
    a trail: under a line the ground is the rim as it was before them, whatever else is done round it. The routes the bake used to lay the trails on still count, for every town
    and village was placed on what came of them. (Shaped round the lines alone, the land opened a valley 250 m deep beside Erehwon and moved under two thirds of her lots.) No
    benches are cut on them any more, save the one the dock village's fish racks were laid on, over the gorge (`village_ledges`). (Below the gorge one had cut into the Ālph's
    bank. The game lays a river's bed by the lowest of its banks, so for some 800 m there it lies up to 0.4 m higher now.) Those routes come out differently from one machine to
    the next, and with them the rim behind the villages: where one ran through a village no valley was cut down to it, and its floor went up to 224 m into the rim. A line that
    keeps off the floors lies well either way.
  - **The game lays their ledges last** (`godot/krator/trail_bench.gd`; `--no-trail-bench`: none): each trail graded again on the ground as every cut has left it, level for 5 m to
    either hand and eased out over 8 more, only where the ground does not lie so already. It climbs no steeper than 1 in 7 but where the land itself does for 100 m (the ramp up to
    Qiblai's gate). No river's bed is moved and no lot's ground; a river is crossed from the top of one bank to the top of the other. No ledge is cut or filled over 12 m (none
    comes to 4 now): where a later cut has taken the land from under a line, the trail hangs and `xanadu_trail_test.gd` says where, until that stretch is laid again. It is in
    `height_at` and in the drawn chunks alike (`krator/xa_region_ground.gd` `set_trail_bench`).
  - **Where they run now:** 15.6 km from Erehwon to Theodiga and 12.3 km on to Qiblai (20.5 and 19.3 before). The first sets out from the end of Erehwon's avenue and passes above
    the lake's villages. They meet at the Silt Road's head, up on Theodiga's plateau, and the second goes over the plateau and down the hillside east of the gorge, and crosses the
    Ālph under it. No trail comes to Gate Square any more: the town was laid again on 2026-12-17, and the square lies 300 m under the plateau's rim since.
- **The grass closes in from both sides**, and trees, bushes, flowers, field stones and crags stand off the tread.
- **Beasts' tracks**, narrow and winding, cross the grass on slopes.

**Left:** runoff and soot at the stations, and which way the ground drains on a steep cone, where the soils lie in blots and scree and wash run down in streaks.

**T7. The stations.** The testbed's scenes keep their own ground shader today. Reading the same rows would make a station and the open
world around it match.

**T8. The south-east tectonic basin: done 2026-12-25.** The owner: "let's give its terrain an upgrade as well". Its own scene
(`godot/se_basins_open.tscn`: Loom Chasms, Siphon Pits, Slabfields, Ricochet Peaks) stands on its own 30 tiles beside Greater Xanadu, and has now what
this plan gave the first land. `openworld/se-basins/PLAN.md` item 17 says what is the basin's own; what the tools learned for it:

- **One tool, two lands.** `bake_natural_land.py --land=se-basins` does there what T4b does here, with the same promises (what stands keeps its ground to
  the byte, every river still falls, no seam torn, `--undo`), and `bake_se_drawn.py` runs it again after itself. It takes about 4 minutes, the worn range
  among them.
- **A worn range** (`worn_range.py`; new, and only Ricochet Peaks asks for it). The scale model's range is a hundred domes; no smoothing makes peaks of
  those. So the tool wears it: from the bake's own relief as a rough upland, rain is let run off strewn points (no grid to follow), streams cut back in
  proportion to what they carry until the crests between them are sharp, the slopes stand at the rock's own angle, and craters, station ground, lakes
  and the region's border stay. Every ridge branches because the valleys do. `--no-range` leaves the domes. All of it lies on Greater Xanadu's tiles
  too. There its ground is taken from the basin's, cell for cell but round what stands and flows (`TAKEN`), so from either side one sees the same
  peaks: **make the basin's land first**. Without it the domes stay in Greater Xanadu and the tool says so.
- **Five rows and their borders** in `terrain_rules.json`, the basin's climates read off its own bake. A landform can be a biome: the maars' floors are
  found by their discs (`"discs": "pits"`), for the warm wet air that pools in them.
- **A map for each land** (`bake_terrain_control.py --land=`): both carry the table's hash, so `--check` tells when one is behind.
- **A border's pattern goes by its two names.** The rockfall tongues' seed was the border's place in the table, so the basin's new rows shuffled three
  borders in the west, and the two lands' maps would have drawn one border two ways. It is the names' own now: no row moves another.

**T9. Past the feet: done 2026-12-25, on with `--soils`.** The owner: "how does micro terrain look now? wanting to get every place up to the quality of the hero
slice". Sixteen places shot on foot beside the slice said: the ground at one's feet is mostly good, and the view round it isn't there yet.

- **The land's middle shapes** (`godot/krator/land_shape.gd`; `--no-land-shape`). The bake holds a height every 16 m, and the ground underfoot adds what is less than
  a stride across; swells, knolls, spurs, gullies and dry washes lie between, and were missing. They are worked out when asked for and added to the bake's own height before
  anything reads it, so the drawn chunks (to 4 km), the feet, the collision and all that grows have one ground. How much of each a biome has is its `"land"` row. What stands
  keeps its ground to the millimetre: no high shape within 40 m of a town, station, trail, cut or river, and only low humps, a metre at most, across a
  station's square (`--no-station-humps`). By and large 1.8 m, 11 m at most. The card pays nothing for them.
  The workers that lay the tiles do (2026-12-28, the whole world at the Rift, headless on a 2.1 GHz Xeon, the mean of nine tiles with the shapes and without): 39 ms a tile
  against 15 in the nearest ring, 127 against 36 in the next, 270 to 510 against 117 to 250 in the far ones, which carry few shapes themselves but are fitted to the
  true shoreline by tens of thousands of single heights. So a first start at a place is longer; a window keeps the tiles on disk (`krator/kbuild_cache.gd`) and the
  next start there reads them. Where nothing can lie (a lake and half a metre over it, the high shapes beside what stands) nothing is worked out.
- **Standing rock** (`godot/krator/rocks/krock_crag.gd`; `--no-crags`): the slice's scans, in the biome's own rock, let into the steep sides of knolls and here and there
  beside a trail, with what broke off them at the foot. `"crags"` in the biome's `"land"` says how many. The scans were taken from in front; the two thirds of a
  piece they do not show are made by `godot/tools/hero_ground/bake_crags.py`: a rounded back, split by joints, behind a broken edge (`crags.bin`; with
  `--old-crag-backs` the slice's own pieces, which are open behind and from above had a crown of crumpled paper). It wears the wall of scans of T5b, and the
  scan's picture goes over into that along the edge. Close by, all of it has the grain of the soils' granite, laid on from the sides as the world has them (laid on from the
  piece's own, it was a smear from edge to edge on every one turned a quarter round). Each scan is seated by its lowest points, by the
  lower edge of its front and by that edge's two corners, so none stands open at its foot, and one of which too little would show is left out.
- **Lone blocks** (2026-12-26, the same file and switch): scanned stones 0.7 to 3 m across, half sunk in the turf, a few near each other and then none. (The scans of small
  stones are drawn no wider than 1.9 m, and have the granite's joints: larger and smooth, one was a sawn log.) The sward's own boulders,
  smooth striped eggs lying on the grass, go where these come.
- **Rock that breaks out of the hillsides** (2026-12-26, the same file; `--no-ledges`): lines of low cliffs, 2 to 17 m, along the beds, each at one height all round its
  hill, or, where the rock has no beds, half of them ribs that run down the slope; to 2.2 km, as many as the biome has crags. On a slope seen at ten degrees every picture
  laid on the ground is drawn out: what stands on it shows how far off it is, and how steep. Xanadu's own rock comes out from 43 degrees (it was
  48; every other biome's comes out between 34 and 42), so its steep sides are pale beds of tuff over red scree and not one slope of red.
- **Shrubs as far as a kilometre** (2026-12-26, `godot/xanadu/xa_bushes.gd`; `--no-far-scrub`, `--old-scrub`): the ground paints a shrub on every cell of 8 m that has one, and to
  210 m a real one stood there. They stand to 1,150 m now (650 m with the plainest look), the far ones as plain lumps in the same light and tone, 108 triangles each and 24 past
  half a kilometre; the near ones have boughs of juniper, saltbush and shelf oak from the library's cards (`godot/tools/bake_scrub_leaves.py`) in place of leaves drawn a
  hand long, several to a shrub close by, all their boughs to 60 m and one in three past it and in the sun's shadow maps (at Oidong 2.1 million triangles there; the old
  shrubs had 2.6); and here and there they close to thickets some 30 m across. Most of the rest stand in drifts a few hundred metres long with open country between them: one in
  ten cells everywhere was a pattern to the horizon. **Cured on the way:** since the cells were baked to a tile of a kilometre (2026-12-11) no shrub had stood on its own paint,
  and the hills were strewn with the flat ovals of shrubs that were not there. **Close by they are leafy** (2026-12-26): each leaf of a bough has its own lean in the
  picture, so the light finds leaves and not a quilted sheet; a bough seen on its edge breaks up into leaves; between the boughs is a close wall of the same leaves,
  where there was a hole; and a bough turns with its shrub (its foot did not, so half of them stood off their own stems).
- **Flowers** (`godot/krator/wildflowers/flower_plants.gd`; `--old-flowers`): plants with leaves, stems and four shapes of head in place of crossed cards, in drifts that thin
  out at the edge in place of ruled beds. The palettes and the patches that read from afar are the owner's and stay.
- **The low plants** (2026-12-26, `godot/xanadu/xa_undergrowth.gd`; `--old-clusters`): what stands in every 5 m cell to 190 m. They came as the web pages drew them:
  ferns, moss and cobra lilies on flat mats that had gone black, rock rose and lavender as smooth domes, the garrigue's stones as striped discs, box as clipped balls. Opal Valley's were worse
  off: a stalk, its cup and its flower are three items there, set on one another and coloured by the page as it plants them, and here each was strewn by itself, and white.
  Fifty-two kinds are grown again in the same places and sizes, out of the library's own cards and skins (`godot/tools/bake_undergrowth_leaves.py` cuts 104 pieces into one
  picture): fronds that arch from a crown, tussocks, mounds of sprigs, pitchers in sedge, whole chalices and bells. What has a body has a round one (`Sheet.turned`): the
  garden's chalices were six-sided tubes, and are fluted trumpets with a ruffled lip; so are the jewel bells, the shade caps and the nacre lilies' cups. Snow lotuses, blue poppies and
  the cushions of the high ground have the leaves and heads their namesakes have. Their colours are the owner's. A cluster is one mesh and one material where it was three to
  five, and past 85 m a third of the corners. Five are left as they were: the three lotuses on the water, the mossed boulder (not laid beside the crags) and the ice.
  The Rift lends the west's open country five low plants of its own (`lend_rift`), and these had been passed over: its **crown barrel** was a smooth egg with a picture of lichen on it, its flowers sunk into
  it, and lay about the Rift and its west rim like black stones. Since 2026-12-28 it is what its design says, in the Rift's station and out of it (`rift/rf_station_look.gd`): cushions grown into one,
  violet-black under silver tufts, pink flowers round each, a night rosette beside them. The other four are the station's own still. **They stand on the slope:** a cluster is two to ten metres wide and was set level, so on a hillside half of it hung in the air, up to 2.9 m;
  each is leaned with the ground under its four sides now, its feet on the slope and its stems upright (`_lay`), as are the other kinds. The meadow's own stick flowers and
  shards of litter go where the ground underfoot brings real ones.
- **Trees stand in groves** (2026-12-26, `xanadu/xa_flora.gd` `stand_at`, `_kind`, `_thick`; `--no-stands`): every tree drew its kind for itself, so a wood was a dozen kinds shuffled,
  confetti from three hundred metres. The land falls into stands of some 60 to 140 m with wandering edges; two thirds to nineteen in twenty of a stand's trees are of one kind,
  the rest draw for themselves, and one stand is thicker than the next. Which kinds a place allows, and how much of each there is in all, are as they were. The Rift had stands of
  its own and keeps them. **And they gather** (2026-12-27, `gathered`): whether a cell of the lattice bears a tree was a draw of its own too, so an open plain's trees stood over it
  like an orchard's, one by one (the nearest neighbour at 1.07 times the distance chance would give). The draw leans on a field that wanders over some 30 m: few trees stand in clumps
  with lone ones and clear ground between (0.75 of chance's distance, half again as many empty squares), and a wood has glades. There are as many trees as before, whatever a land's
  share. `tests/xanadu_stands_test.gd` (10).
- **Leaves the size of leaves** (2026-12-26, `krator/lplant/lplant_xanadu.gd` `BOUGH`, `leafy`; `--old-leaves`): a card of the library is one twig, and a crown laid it over one to
  four metres, so an ironwood's leaf was 0.6 m across and a metre in the middle distance. Fourteen kinds of tree (the ironwood, both ginkgos, the white and the pink
  blossom, Oidong's maple, camphor and topiary, the agate, amethyst and beard trees; and the two oaks, whose card was a dense little bush of round leaves and lay on the
  crown like scales) wear boughs laid out of twigs now, seven sheets made by `tools/bake_plant_sheets.py`: leaves a third to a sixth as long. The gum, the olive, the wingnut, the lantern tree and the sage-leaved ones were tried and keep their twigs: that
  small, their leaves ran together into torn sheets from forty metres on. The five glossy-leaved ones (agate, amethyst, beard tree, camphor, topiary) wear the bough near by only
  (`BOUGH_NEAR`): from ninety metres on, where a crown has few and large cards, it went to rags and the twig stays crisp, so the middle shape has a material of its own.
  The far stand-ins of all kinds are remade once at the first start, as after every change to the grower's scripts.
- **Leaves** (`godot/shaders/lib/land_green.gdshaderinc`; `--no-land-green`): the green ones are drawn toward their biome's own grass (`"green"` in its `"woods"`), and none
  is lighter than nine tenths of it: turf lies flat to a low sun and a crown stands up to it, so at one lightness a crown shines twice as bright, and the middle distance
  was mint green, then lime, behind a dark meadow. Where the grass is straw the leaves go to olive, no lighter than turf (`krator/biome_lie.gd leafy`), not to gold.
  Purple, orange and white crowns keep their hue; no crown, of whatever colour, gives back more than four tenths of the light that falls on it, counted over the leaves
  about a place and not leaf by leaf, so a white one keeps its lights and darks (they burnt out to one flat shape, and the grade darkened the land for them). A plain
  colour gives back a quarter at most of the light it is seen by (`HUED_MOST`, a maple's red): at a white crown's lightness the tone curve washed the maples out to
  apricot and the gold trees to cream. A pale blossom is held as the white ones are. The far
  cards take the rule from the same leaves as the tree they stand for (45 kinds compared at 330 m by `tests/lplant/far_card_look.gd`: 35 within 1.18 over seven lights and 1.45 in any one of them; the desert rose is out by 1.26, the ironwood by 1.21,
  the ember palm by 1.20, the lantern tree by 1.19, and six, the cloud fern, two cacti and the red oak among them, in one light only, mostly against a low sun). In its own shade a crown keeps some
  of the sun; under a mountain's shadow it keeps none, near or far (`lib/crown_light.gdshaderinc`): woods stood sunlit on the dark floor of a valley. The sun's shadow maps end at 320 m, and past them
  a stem stood sunlit in the middle of its crown: there the crown itself shades its wood (`crown_inside`).
- **The high ground's conifers** (2026-12-26, `godot/krator/lplant/lplant_xanadu.gd` `RANGES`; `--old-conifers`): the agate pine, the mist spruce and the dwarf pine of the treeline hung
  three to five needle cards two and three metres long on each bough, and near ones were grey planks. They are grown now like the other twenty-seven trees. **And seven pictures of leaves
  have the stem at the top of the cell** (`STEM_ON_TOP`; `--old-sprays`): laid on as the rest, a spray hung by its tips with its cut end in the air. The Wollemi pine, the ring beech and
  Oidong's bamboo and maple had it too.
- **A conifer ends in a point** (2026-12-27, `lplant_xanadu.gd` `_flame`, `_cone`, `lplant_oidong.gd` `_cone`; `"tip"` in a record; `--old-conifers`): the flame cypress, the Wollemi,
  Oidong's cedars and the golden larch ended in a flat brush, clipped pillars on the plain. Their twigs were of one length to the very top, and a twig card is drawn half as large
  again near by and two and a half times as large from ninety metres on. They shorten now with the bough that bears them.
  The mist spruce was the other way about, too thin: under half of the few sprays about its stem were drawn near by, and from forty metres it was ivy on a pole. It has six boughs to a
  tier and thirteen sprays about the stem now, most of them drawn (18,800 triangles near by, 3,640 from ninety metres on; 9,200 and 2,600 before).
- **A tree stays itself, and a wood is not one tree** (2026-12-27, `godot/krator/lplant/lplant_swap.gd` `variant_of`, `godot/xanadu/xa_oh.gd` `give_tiers`; `--old-tree-tiers`): three
  shapes of every kind are grown, but which one a tree had came out of its key in such a way that all trees of a kind were the same one, turned and scaled, and at ninety metres, where
  the middle shape takes over, each became another. It threw that other one's shadow, too. A kind's trees go through its three shapes now, and each keeps its own from the foot to the horizon.
  Oidong's and the High Rift's own four kinds (cherry, golden larch, cedar, jade bamboo) had neither a middle shape nor a far card nor a shadow: some 3,200 of them stood in their near
  mesh, 8,000 to 10,000 triangles each, out to 1.5 km. They have all three. A far card is told its leaves' own colour (it had guessed it from its picture, taking the bark for brown, so
  the pink cherry came out pale and the bamboo dark), and is painted so far under its colours that none is cut off at white.
  **The first start paints the cards once more**, three to a kind now, several at a time (`_bake_cards`).
- **The far trees' leaves** (`godot/krator/kimpostor.gd` `leaf_grain`; `--no-card-grain`): a far tree is a picture 48 pixels across, and a tall one just past the 320 m covers a
  hundred and more of the screen's. One small picture of clumps of leaves, shared by all, breaks its outline and gives it lights and darks. 0.6 % more for a card's shader,
  and nothing to bake again.
- **The light** (`godot/xanadu/xa_look.gd` `DAY`; `--old-light`): by day a stronger, warmer sun, haze that takes the sky's colour, and the slice's own grade (`hero_grade.gd`) with
  this world's numbers. Dawn, night and the eclipse are as they were. In the shade there is the light that sunlit ground throws back, as warm as the ground
  is (`fill`: it goes with the sun's strength and height), beside the blue of the sky: without it whole valleys in a mountain's shade were blue and nearly
  black. It is the engine's plain ambient colour, so it costs nothing; bounce light worked out for real (SDFGI) stays with the `photo` tier. Seen from that shade a slope in the
  sun beyond burnt out, so the grade burns it in (`burn`, and the firmer the wider the frame is opened: `burn_open`): what is bright comes down by itself, smoothly, and the shade stays open. The motes and petals on the air
  are the size of motes and petals (they were 5 to 17 cm across, and read as snowballs against the sky). And the meter knows the sun (`in_the_sun`, `MEADOW`): the more of
  what one looks at stands in it, the nearer the exposure comes to what a sunlit meadow wants at that hour. By the frame's middle light alone the same turf under the same
  sun came out 1.6 times as bright beneath dark spruces as in the open, and pale as mint; it is 1.05 times now. A frame in the shade opens as far as it did.
- **The meadow in a mountain's shade** (2026-12-26, `biome_testbed_grass.gd shade_by_ranges`; `--no-grass-shade`): the blades of the middle distance, some 30 to 200 m off,
  took the clouds' shade and the shadow maps', which end at 320 m, and not the far ranges', as the ground under them does. In a mountain's shade they stood sunlit on dark
  turf: a stripe of glowing yellow green between the grass at one's feet and the woods. The basins' sward had it already (`se_basins/sb_grass.gd`).
- **And for what the engine lights itself** (2026-12-26, `krator/khorizon_sheet.gd`, `shaders/khorizon_sheet.gdshader`; `--no-shade-sheet`): people, beasts, wagons,
  bridges, water and every plain material know the clouds and the sun's shadow maps, not the ranges, and stood sunlit on a shaded valley's floor. A sheet of 20 m cells
  round the eye now lies 500 m toward the sun and only casts a shadow, solid where the ranges' shade is full some metres over the highest ground near: so the sun's own
  shadow map tells them all, the mist too, and no edge of it shows on what works its shade out for itself. A worker lays it again every 60 m or .36 degrees of the
  sun (35 to 70 ms); with the sun high or no range in its way there is none. Seen at Opal: figures and crates of plain material went from sunlit to shaded, and nothing else in
  the picture moved. `tests/xanadu_shade_sheet_test.gd -- --drawn` (9). In the shade's own soft edge (some 380 m deep for a range 3 km off) such things still stand sunlit.
- **The nearest water comes first** (2026-12-26, `krator/eh_region_ground.gd` `_update_water`, `krator/xa_region_ground.gd` `_lake_rank`; `--water-in-order`): after a jump the
  lakes are laid four a frame, and they came in the list's order, so the one beside the walker could be the thousandth and lie dry for some four seconds. Now the
  nearest come first; the rows of a sheet that draw nothing come last. `tests/xanadu_water_first_test.gd` (14).
- **The turf** (2026-12-26, `godot/shaders/near/near_lie`, `near_grass`, `near_shade`; `--old-meadow`): beside the hero slice the path held up and the meadow was an even green carpet.
  Turf that has grown over its own old tussocks lies in hummocks now, with wide lanes between them (`"lumps"` in a soil's `near`), each blade takes the light of the side of the
  hummock it stands on, and the field falls apart into straw and green, a few steps across and wandering (`"mottle"`). A soil's own tussocks are bells: as half balls they stood
  straight up from their rims, and under a low sun every one had a black pit behind it, a field of burrows. **The biome's own grass stands thinly on its other soils too**
  (`"blades"`): up through the moss, the lichen and the litter, longest in the lanes, and here and there on the gravel. Without a blade on them a mossy heath was green felt,
  and a meadow ended at its soil's edge as if cut out. Where the growth is thin each blade has the sun to itself: shaded like one deep in a meadow it was a black hair on a lit floor.
  Far off the short growth is lit as the ground it covers is: a blade whose normal leans to the sky, seen against the sun, faces neither to it nor away, and took a sixth of the moss's light.
- **Dry country's grass stands on the biome's own ground** (2026-12-26, a soil's `"cover"`, packed with the grass's share by `krator/biome_soils.gd`; `--old-meadow`): a steppe's or a puna's
  sward near the eye is tufts straight out of the sand or the stones, with a fifth to a third of the ground between them turf; farther off, where a pixel takes in both, the two become one. As a turf with
  an edge it lay on the Bowl's dunes like cut-out mats.
- **A turf is tufts, and what differs in it keeps its colour** (2026-12-26, `lib/near_ground.gdshaderinc` `ng_gap` and `ng_high`, `near/near_shade`, `near/near_grass`; `--old-meadow`): five steps
  off a blade is thinner than a pixel, so it is turned to face the eye. All of them were, and with the sun to one's side all of them were dark at once: hairs on green felt. Such a blade takes the light
  of the turf it stands in now. The short growth stands in tufts a hand or two across, and the shade map draws them (their side to the sun bright, the gaps and the old thatch between them dark), which
  costs a frame nothing. In a grass's picture what is far from its mean hue, a stone, a dead cushion, a tussock's red foot, keeps `"own"` of its colour (`terrain_rules.json`, a share; `BiomeSoils.table`,
  `bs_soil`); the rest is dyed with the biome's two greens as before, and the near picture's mean stays the far ground's.
- **A shrub's shade is not black** (2026-12-26, `near_scrub.gdshader`, `far_scrub.gdshader`): its side away from the sun keeps some of it, as a tree's crown does.
- **A rough ground seen along its face keeps its colour** (2026-12-26, `esper/es_ground.gdshader` `light()`, `lib/biome_soils` `bs_sheen`, `bs_back`; `--old-ground-light`): this was the root of the owner's "the
  medium distance ... too pastel-colored". The engine's light is a smooth sheet's, and from a walker's eye level ground lies edge on from some twenty metres off. Toward the sun 40 to 49 % of what the ground
  gave back from there on was a white sheen, against 12 % three metres off; with the sun behind one it stood 2.1 times as bright at 120 m as at 3. So every meadow turned pale and even past the near grass,
  whatever its soil. Turf and rubble hide both in their own hollows: a dry soil keeps .35 of its sheen now and brightens by a quarter at the most as it turns its edge to the eye; what is smooth, wet or
  frozen keeps its own. At Copper Glacier, looking toward the sun, the ground at 118 m was 37 % brighter than at 5 m and is 7 % now, and its colour is stronger by a quarter to a third all the way out.
- **A shrub is not clipped** (2026-12-26, `xanadu/xa_bushes.gd` `_reach`; `--old-scrub`): all the boughs of a lump ended at one distance from its middle, so a shrub was a set of balls, and the
  upright one a column. A lump swells and draws in by up to four tenths of its radius now, its dark body with it, one bough in seven of the upper ones is a shoot that stands clear of the rest, and the
  upright one is broader and lower. As many triangles as before, to within two in a hundred.
  A wide shrub is several grown together, and those at its edge were near as tall as the one in the middle: a box hedge. They are the lower the farther out they stand, so it is a mound; and a narrow
  shrub is a low one, where each had been about 2.4 m tall whatever its width, a column. Their leaves are read from a finer copy of their picture (`near_scrub`): from thirty metres a bough was a smooth lobe.
  The close wall of leaves behind the boughs had leaves twice as large as theirs, drawn out into straw where a face looks up or down: they are of one size with the boughs', laid on by the
  way each face really looks, and darker, as what lies inside a shrub is.
- **Copper Glacier's tundra is warm and stands in lumps** (2026-12-26, `terrain_rules.json`): its two greens were a grey khaki; the dry one is straw, the lush one olive, and the tundra has cushions and
  heaves with moss between them.
- **Where two soils meet the edge crumbles** (2026-12-26, `biome_soils.gdshaderinc` `bs_ground`, `bs_over`; `--hard-edges`): peat lay on the south rim's lichen like spilled paint, and in the Rift a
  beasts' track cut a patch of leaf litter along a ruled line a metre long. Where a soil's ramp ends it has no share left at all, so nothing that tears the shares can move that end, and what frays the
  ramps themselves went no finer than thirty centimetres. Within some fifteen metres of the eye they fray at two sizes more, a hand's length and three fingers. And the contact climbs slower there: three
  steps had each sharpened it (the patch's own ragged edge, the clumps of a step or two, the reliefs' own spread), and their product left the pictures' reliefs a say on two fingers' width. Turf comes
  apart over ash in tufts, playa breaks along its cracks, lichen grows over peat in mats. A share's mean is as it was, and so is the frame's cost (32,550 cycles by the compiler's count against 32,469, 95 registers).
- **The glacier's snow lies in drifts** (2026-12-26, `ov_glacier_ice.gdshader`, `xanadu/xa_opal_sites.gd` `_draw_glacier`): two sines had laid it on the snout at Opal in a lattice of lozenges, all of a
  size, and the tongue was snow to the ground beside the cave's bare ice, a ruled line between them. Its face there is ice now as the cave's shell is, with snow from the brow up.
- **A loose stone wears its soil's dust and has no black side** (2026-12-26, `lib/loose_stone.gdshaderinc`, `near/crag.gdshader`): a piece of the Catch's white bed was paler than snow, a scrap of paper on
  ochre gravel. None is paler than weathered limestone now, and where the soil is a dry land's the dust on it is the thicker the paler it is. And a third of two of the scanned rocks' sheets, what the scan
  never saw, had "no light" written on it: a boulder standing askew in the shade had a hole of pure black.
- **No field stone lies on its back** (2026-12-26, `krator/rocks/krock_scatter.gd`): six in ten of the smaller ones were turned any way up, and the scans have flat bellies and round backs, so overturned they lay in the turf
  like saucers. Any side to the front now, leaning as far as 65 degrees.
- **Volcanic ash has stones in it** (2026-12-26, the soil `ash` in `terrain_rules.json`; the floor of six biomes): it was a smooth brown cloth of small ripples; it lies in low lumps now, with cinders
  and a tuft of growth here and there.
- **What stands or sinks with its soil goes over to the next within a stride** (2026-12-26, `biome_soils.gdshaderinc` `BsGround.wide_a`, for the near ground's painter alone; `--old-meadow`): hummocks,
  banks, a dune's waves and the rain's rills. Cut off where the turf itself ends, a hummock was a wall 15 to 20 cm high, and with the sun low beside or before one
  a black pit lay by every bare spot, at Copper Glacier and round every small patch of grit on the Bowl's dunes.
- **The soils' pictures are scans where they matter most** (2026-12-26, `godot/tools/pack_biome_soils.py`; `"hero"` in a soil's row takes the hero slice's own): gravel, turf, peat and the trails
  from the hero slice, and moss too (that one is the owner's own picture, not a scan); the dry floors' earth `ground.dry_ground_rocks` and the woods' litter `ground.leafy_grass` (Poly Haven, CC0). The gravel had been fine coloured grit, and High Rift's bare ground was mud. The high ground's
  soil is that rubble too in fifteen biomes, where it was silt; and what is stony keeps more of its picture's own greys (`keep` .2 to .4), where the biome's two colours had dyed it all one brown.
- **The soils' edges** (2026-12-26, `godot/shaders/lib/biome_soils.gdshaderinc` `tear`): the finest of the noises that tear them weighs nearly as much as the broadest. With half of it turf ended on gravel, and
  grass on scree, along a line one could have cut with shears.
- **What stands on that relief stands on it** (2026-12-26, `godot/shaders/lib/near_lift.gdshaderinc`, `godot/krator/near_lift.gd`; `--no-near-lift`): the low plants, the shrubs and the meadow's blades
  are lifted with the ground at their own feet, and so are the walker's feet (`NearLift.at`: 32 by 32 places round them read back from the card). Trees need none: they have a foot
  under the ground.
- **The big plants near the paths** (2026-12-26, `godot/krator/lplant/lplant_xanadu.gd` `FAT`; `--old-succulents`): eleven of the garden's plants were still the web page's few faces: the ponytail palm,
  dragon fruit, prickly pear, desert rose, silver fan palm, tree fern, ember palm, violet plantain, traveller's palm, barrel frill and chasm frill. They are grown now like the trees, with
  swelling, ribbed or jointed bodies of their own (`#`, the grower's cross-section) and their own sheets of leaves (`godot/tools/bake_plant_sheets.py`), and stand as high as they did.
- **The garden's plants from close by** (2026-12-27, `godot/xanadu/xa_oriental_flora.gd` `near_on`; `--old-garden`): the eight kinds drawn after the owner's references keep their designs, colours and
  heights. At eight metres they showed what they were put together of: a braid that turned 42 degrees at every joint, parasols and bells whose lobes and flutes were caught by too few points, and a
  chrysanthemum with square, blurred petals. Near by (to 90 m) and as young plants they round their bends and have the sides their flutes need. The petals come to a point and wear a slice
  of the ribbed cap the parasols wear (material `silk_petal`), near and far, so nothing changes colour where one shape takes over; the royal plantain's leaf has lost the scraps of its neighbours
  that flew off its ends.
- **Fallen twigs** (2026-12-27, `biome_testbed_grass.gd` `_add_twig`; `--old-meadow`): three straight beams end to end, they are a stem that bends and thins, with two shoots.
- **Trunks** (2026-12-26, `godot/krator/lplant/lplant.gd` `FOOT`; `--old-trunks`): a near trunk was a post of five sides set on the ground. It is round now, and flares into its roots under it, and at its fork the boughs go up out of its wall, where they had all begun in one point. Paid for
  in the far stage's boughs: every kind keeps inside the grower's three budgets. **And the ribbonpine's needles** were a palm leaf, tinted, whose tips shone as an outline round every spray.
- **The clouds' undersides** (2026-12-26, `godot/xanadu/xa_look.gd` `_clouds`; `--old-light`): by day more of the sky's light reaches a cloud's base and the clouds are a little brighter over all. Their bases
  were nearly black slabs over a sunlit meadow. Under rain they are as dark as they were.
- **Stations and towns have the ground of their country** (2026-12-27, `godot/krator/near_ground.gd` `open_ground`; `--held-squares`, `--bare-lawns`). The ground underfoot kept out of a station's whole
  square, 480 to 1,160 m of it, and out of every town's (round Lake Erehwon each village's was 4 to 6 km wide), and the meadow's own near grass had been told to stand aside for it: so with `--soils` one
  walked there on a bare painted sheet, and the grass began 34 m off. Of the seventeen places this work was judged by, fourteen were such places (twelve in a station's square, two in a town's or a
  post's), and its pictures had left stations and towns out. Now it runs through a station's square and keeps off what lies flat there (`floors` in `solids.json`) and its pools; a town holds it off with
  its own ground, some 60 m round its lots, ways and fields, by the weight its cut has in the land (88 to 96 % of the lake villages' squares are open); and wherever it is held off, the meadow's near grass stands up to one's
  feet as it did. Theodiga and Strongbow have no such cut, so 1,380 m round each stays the meadow's. **After changing a station, run the two tools again**, or it stands on
  yesterday's floors. A station they have not looked at is held whole. The strewn rocks, crags
  and ledges go by a town's own ground too (from 140 m off its lots): the country round Lake Erehwon had none in those squares. In a station's square the land's loose stones lie as they
  do round it, off its floors, blocks and pools (`krock_scatter.gd` `LOOSE`; 2,918 of them in the High Rift's gjar, and 86 more would have lain on something); its standing rock is its builder's.
- **The stations' own stone has its colour** (2026-12-27, `--old-station-stone`). The Rift's crags and Copper Glacier's and Firebliss's ore ribs stood in full daylight as black holes, at 0.3 to 0.5 % of
  the light. The bark shader's `desat_gain` is a gain on a picture turned grey, and their builders wrote it as an amount to take out: .08 on malachite, azurite, sulphur and the thermal mats, .85 on
  a basalt whose picture reflects 1.2 %. Under .5 a picture keeps its own colours now (`mvg_region_look.gd` `_make_pbr_bark`), the Black Rim's
  tors and moraine come to a basalt's 4 % (`rr_station_look.gd` `_black_rock`), and where the Rift's own crags are still drawn they wear the library's bedded basalt at 7 %.
- **The stations' plain boulders are the land's scanned rock** (2026-12-28, `krator/rocks/krock_asks.gd`, the same switch). The builders lay them as squashed balls up to 9 m across,
  a dozen facets round, with one picture stretched about the whole: at the outer wall one stood in front of a blurred slab and saw no ground. Each is read back out of its
  mesh and a scan of its length and height laid there instead, in its biome's rock: the Rift's crags and kopjes, the north and west rims' tors, the Labyrinth's chaos blocks, the
  block fields of the Bowl, the Stalker Range and the outer wall. Ribs of ore, fault mirrors, the black tors under their iris lichen, rubbing stones and columns stay as they were built.
- **God's Hearth's pipes** (2026-12-26, `godot/shaders/hearth_fan_fold.gdshader`): the fans on their heads were peppered with black. A colour is worked out a little past its triangle's edge where a
  rib is thinner than a pixel, and ran under nothing; it is held to its own range now.

## 6. The checks

- `bake_high_rift_expansion.py --check` (26 checks, each with its negative): no seam steps over 0.2 m, no open side stands off the coarse
  layer, no crease along its cells, no more wall along the model's pixels than chance gives, no climate run on.
- `bake_natural_land.py --check` (39 checks, 34 on the basin's land, with their negatives): the ground under what stands and what lies on it are as they were, no weave,
  no dead straight rivers, no ruled steps, every river in its bed and every lake by its name and level, as large, each box of it with its middle on the water,
  and none ending in the air, by the map of its water and by the game's own flood; no seam, no step at an open side, no lake left dry, no mask cut
  off at its box.
- `godot/tests/xanadu_natural_land_test.gd` (headless, 7 checks): `stands.json` is what the game lays out today, the land was made round it, and
  the ground under it is the ground it was set on.
- `godot/tests/xanadu_wide_smooth_test.gd` (headless, 6 checks): the coarse layer's creases, against the straight reading.
- `bake_terrain_control.py --check` (20 checks, with their negatives): the map is the rules' own, every built station keeps its own ground,
  no border steps more than 0.30 in 60 m, scree falls from the upper side, what climbs by the hollows is in them, and snow lies where the
  model stays frozen (99.0% of the map).
- `godot/tests/xanadu_terrain_rules_test.gd` (headless, 53 checks): the rules name real soils, the table holds what the rules say, the
  map and the shader agree, a patch covers the share it is given, no noise that is cut at a level lies squared to the map, and the snow line passes from
  biome to biome without a step.
- `godot/tools/pack_biome_soils.py --check` (12 checks): where two soils meet each is drawn on its share, at any distance; the three wide pictures
  meet themselves at their edges, and the shader's means are theirs.
- `godot/tests/xanadu_near_ground_test.gd` (38 checks on the real land, with their negatives; never headless, it reads the maps back off the card): it
  stands on the land the chunks draw to 3 mm, the grass that stands is the grass that is painted, nothing of it lies in a yard, the ground one
  walks over stays as it lay, a snow drift has a thickness and no stones on it, and the plants ask the same ground.
- `godot/tests/xanadu_near_holds_test.gd` (headless, 29 checks, with their negatives): who grows the grass at one's feet: the meadow's sward on a town's
  lawn and a camp's floor, the near ground everywhere else and in a station's square; nothing of it comes up through a deck or in a pool.
- `godot/tests/xanadu_land_shape_test.gd -- --xanadu` (headless, 35 checks, with their negatives): nothing that stands moves by a millimetre, the
  trails, shores and rivers keep their level, a border does not step, and the chunks, the collision and `height_at` agree.
- `godot/tests/xanadu_ways_test.gd -- --soils` (headless, 20 checks): the trails as the near ground and the plants read them.
- `godot/tests/xanadu_trail_test.gd -- --drawn --no-flora --no-grass --no-life` (headless, 40 checks; 42 with `--soils`): the trails lie on their ground from end to end
  but at their bridges, level across the tread, in the chunks too, no river's bed has moved, and a deck runs level or in one arch from bank to bank.
  The game's own walker goes over every bridge, there and back.
  `godot/tests/trail_bench_test.gd` (20, a second) asks the same of a land made up for it, and `godot/tests/xa_trail_bridges_test.gd` (22, a second) lays a bridge over a river made up for
  it: board by board over every joint and bend, on posts that stand in the bed, solid as it is drawn.
- `godot/tests/xanadu_crags_test.gd` (headless, 36 checks): the crags stand in the ground, off the trails, out of the yards and the water,
  in their biome's rock.
- `godot/tests/xanadu_light_test.gd -- --soils` (headless, 18 checks; 11 with `--look=low`, 2 with `--old-light`): the day's light, and that the
  night, the giant's eclipse and every other scene keep theirs.
- `godot/tests/xanadu_stands_test.gd` (headless, 10 checks): stands of one kind 60 to 140 m wide, their mix as it was over the whole land; few trees in clumps, and as many as before; negative: `--no-stands`' shuffle. The
  boughs are checked in `tests/lplant/lplant_test.gd`.
- `godot/tests/xanadu_land_green_test.gd` (headless, 32 checks; 25 with `--no-land-green`): a leaf's green goes toward its land's, and no other colour; no crown burns out
  or washes out.
- `godot/tests/lplant/flower_plants_test.gd` (headless, 11 checks): the flowers as plants.
- The tests of a region run with `--soils` too: `xanadu_west_test` (63 checks so, 61 without), `xanadu_bowl_se_test` (27 and 25), `xanadu_opal_test`
  and `xanadu_godshearth_test` (18 each). The first two's rule
  for the tiles' seams, heights 16 m apart, is the bake's, and is asked with the land's shapes off; with them on, `godot/tests/seam_edges.gd` looks
  for an edge on the line itself, half a metre at a time.
- `godot/tests/xanadu_station_rock_test.gd` (headless, 14 checks, with their negatives): each plain boulder a station lays has a scan of its size
  in its place, in the ground; nothing else of the station's is taken.
- `godot/tests/xanadu_undergrowth_test.gd` (headless, 19 checks): the low plants, near and far, and the Rift's crown barrel among them.
- `godot/tests/xanadu_field_stones_test.gd` (headless, 14 checks on the real land, with their negatives): the field stones lie where the soil is
  stony, seated, in their biome's colours, and none on a steep slope, in water or in a yard.
- **The river tests do not all pass on the land of the cloud checkout this was written in** (baked there, 2026-12-24), and the natural land leaves
  them as they were: `xanadu_rivers_test` 12 of 18, the same six on the land as the bakes left it (water that climbs on four rivers, one stream out of
  its bed, two mouths that climb to their ponds), `river_widths_test` 11 of 12 (10 before), `river_rapids_test` 16 of 20 (17 before: the rocks' shapes
  not ready in time on four shared cores). Run them on the owner's land before looking for a fault. Two more miss there with the same figures on both
  lands: `xanadu_theodiga_shelf_test` (the dam's data is not in that checkout) and `xanadu_shore_drift_test`.
- `godot/tests/xanadu_near_ground_look.gd`: the ground from a walker's eye at six spots of the real land, on and off, two to five minutes a spot
  without a card.
- `godot/tests/xanadu_terrain_swatches.gd`: every biome on the same small hill, a picture each, in under a minute; with `--wall`, every
  biome's cliff. **Use it to tune.**
- `godot/tests/xanadu_terrain_look.gd`: the real land, before and after, and the timing. It shoots at 8.6 h: from about 8.8 to 10 h the
  giant hides the sun, and every picture comes out dark. Without a graphics card (software Vulkan) set
  `GALLIVM_PERF=no_aos_sampling`: its quick filter rounds the map to 8 bits, and faint panels of 64 m show on the snow. They are gone with
  it, and a card filters in more bits than that. **Nor does it filter a picture along the way it is foreshortened** (tested 2026-12-26; a card does, 16 x on the high
  tier): hillsides seen from a shallow angle, and the ground from some 10 m on, come out smeared in every picture made without a card. Judge those on a card.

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
7. **Decided, 2026-12-28: "take those ten backdrop mountains out of the open world".** The look of Oidong's and High Rift's stations builds
   ranges of its own (`ErodedAlpineRange_<n>`, `oidong_highrift/oh_region_look.gd`) for a scene that has no land behind it. In the open world nine of them, 125 to
   241 m over the ground, stood in the valley beside the drawn mountains; `xanadu/xa_oh_sites.gd` leaves them out there, and the headwall's waterfall with its mountain
   (`--station-ranges` brings them back). The tenth of that list is the Coulee's own lava lobe, 340 m long and 42 m high: no backdrop, and it stands. The
   stations' own pages keep theirs.
