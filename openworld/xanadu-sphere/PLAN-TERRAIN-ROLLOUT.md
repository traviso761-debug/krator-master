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
| T4 | Detailed land under the places that still stand on the coarse layer | **30 of 35 tiles are on `claude/gx-west-bbdc7f`**; five left |
| T5 | Cliffs with real shape near the eye (their light and colour are done) | after T3; the biggest gain left |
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

"Detail" is the share of the place on 16 m land, by its outline: today, and with the western branch merged. The rest stands on the 128 m
layer: it gets its soils now and its shape in T4.

| Place | Its ground | Its rock | Detail |
|---|---|---|---|
| Xanadu | dark forest soil under green-gold grass, pumice at the water, red scoria under cliffs | tuff and basalt, bedded | 100% |
| Oidong | granite grit and moss under meadow | pale granite with white marble | 94% |
| Opal Valley | brown ash and green moss, rust ironstone slopes, blue-white sinter in the wet | ochre tuff with opal seams, the station's own | 100% |
| Twins | black ash, rust scoria, grey dust in the hollows, almost no grass | basalt and obsidian, bedded | 100% |
| Catch | brown gravel, orange sand drawn out by the wind, white soda pans, dark varnished scree | pale lake beds | 100% |
| Bowl | warm sand and grit, cracked red playa, grass along its wet edge (over a metre of rain a year there) | red-ochre sandstone ledges | 0% → 100% |
| Stalker Range | grey broken rock, lichen low down, pale frost-split dust high up | gneiss with basalt, banded | 21% → 100% |
| SE outer wall | brown grit, gold tussock, river cobble | shattered grey and rust breccia | 62% → 100% |
| High Rift | brown gravel, red cobble, white travertine at the springs, black lava scree | russet beds cut by steel-dark fault faces | 0% |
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

**How the two join.** Tried in scratch on 2026-12-24 with everything on both branches. It compiles, and six views were drawn there with the
soils off and on: the lava vent from afar and near, a glacier's snout, the slot canyons, the Rift's jungle and a ledge of the rim. Off, that
branch's vent, lava and ice stand as it draws them. On, the vent lies in Firebliss's ash and red scoria, and the canyons have their dark
cap, red ribs and snow.

The ground's shader conflicts in three places. Keep that branch's lines as they are, and under `BIOME_SOILS`:

- the woods' share takes `bs_flats` where that branch takes `west.r`, and the biome's own share after it;
- its ice block is left out (the rules draw the ice), its vent, cinders and lava stay.

Without `--soils` the result is that branch's file to the letter. `xanadu_open.gd` conflicts once, over two blocks of stations: keep both.
Then **bake the control map again**: its relief is read from the wider coarse sheet, and it then keeps the new stations on their own ground.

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

**T4. The land itself.** The western branch has 30 more 16 km tiles and the wider coarse sheet. Five are left, for the High Rift and
Oidong's last corner: (-11,-4), (-12,-4), (-12,-3), (-10,-4) and (-11,-3). At the speed measured here (about 26 s a tile) that is a
few minutes' bake with that branch's own tool and a new list of tiles. Without them hills are smooth and cliffs are ramps.

**T5. Cliffs.** Beds, cracks and ledges are drawn now, but only as light and colour: against the sky, or from 30 m, a face is still smooth.
The western session found the same thing on its own and calls it the biggest gain left: detail that follows the fall line and the
strata. The rim's answer (`hero/PLAN.md` step 5.3) is real ledges near the eye. On the sphere that means pushing the drawn faces out by
the same ledges within about 200 m, so light and shape agree.

**T6. Wear.** One more map, baked like the first: trails, wheel ruts, banks and gravel bars, soot and runoff at the stations. It should hold
which way the ground drains, too: on a steep cone the soils lie in blots today, where scree and wash run down it in streaks.

**T7. The stations.** The testbed's scenes keep their own ground shader today. Reading the same rows would make a station and the open
world around it match.

## 6. The checks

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

1. **The Godthrone loses its white cap.** It is a landmark, seen from everywhere, and it turns black by its own plan (section 3: airless,
   "no snowfall to speak of"). To keep the cap its row needs an `ice_m` and one new key, since the rules lay no snow where none falls.
2. **Snow elsewhere** lies where the climate keeps it. Xanadu keeps none. The Labyrinth, the Copper Glacier and Firebliss gain most.
3. **Far woods.** Xanadu keeps them up every hill (the ruling of 2026-12-07). The rules take them off the Catch, the Bowl, the Stalker
   Range and the SE outer wall, and thin them elsewhere.
4. **Six stations stand outside their own biome's outline** on the scale model: Opal's Rift Mouth (746 m into Xanadu), the Twins' North
   Arch, Sinter Gate and Catch Lookout (up to 590 m into the Catch), and on the western branch the Copper Glacier's pass (770 m into the
   western rim) and the rim's pass (1.8 km past it). They get the neighbour's ground until the outline moves.
5. **The Stalker Range has no kit of its own**, so its row comes from the scale model's notes alone and needs an eye most.
6. **The ramp at the Rift's east wall.** The honest cure bakes Greater Xanadu's two western edge tiles again, and other sessions build on
   them. The hand-off asks for the owner's word first.
