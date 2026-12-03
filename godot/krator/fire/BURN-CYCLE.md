# The burn-regrowth cycle (Godot)

What a wildfire does to the land in Godot, from the hour it runs to the years after it: the crater drylands' own cycle
(`biomes/crater-drylands/NOTES.md`, "Kiln country, which is also bloom country"; core/biome's KFIRE and its stages),
carried past the page's frozen mosaic into a world that keeps time.

## The model, as the page has it

The page draws a mosaic of burns of every age (KFIRE.history: a shortest-time spread of each past fire over a 20 m grid,
burnability x fuel x wind x slope, oldest first). Each cell has an **age**, in years since its last fire, and its plants are
drawn for the stage that age gives (KFIRE.stages, weights that overlap a little at their edges):

| stage | age (years) | what stands there (NOTES.md's table) |
|---|---|---|
| char | under ~0.75 | black ground going to grey ash; charred shrub skeletons, burnt stubble, black logs; fire lilies; the mallees' dead stems with red shoots at their root crowns; the frill-trees burst |
| bloom | 0.3 to 2.9 | drifts of fireweed, ash poppies, lupine, goldfields and flame plumes over a green flush; sword spires in flower; frill-tree seedlings in rings round their snags; epicormic shoots on the ghost gums |
| regrowth | 2 to 8 | young chaparral, ash broom in flower, proteas, red buckwheat, bunchgrass; the mallees growing back |
| mature | after 6 | the full scrub, and the fuel for the next fire |

**Fuel follows age** (KFIRE.fuelK: nothing until ~1 year, full by ~6, a little more past 10). A fresh burn will not carry a
new fire, which is why the land is a mosaic, and why a burn is a firebreak for years.

## What Godot keeps

`KFireFX` (`krator/fire/kfire_fx.gd`) holds the tile's grid, from the export's fire record
(`godot/tools/craterdry_fire_export.js`: the history's ages and burnability over the tile, and the page's preset fire's
front), and two clocks:

- **the fire's** (`t`, seconds since ignition; `speed` the fire seconds a real second): the live fire's arrival map, the
  flames, the smoke, the hazard record (`KHazard`'s KFIRE.run reads it on the same clock)
- **the world's** (`year`, years; `years_per_s` a time-lapse; a host can set `year` from its sim's day): the cycle

Per cell: `burn_year` (the world year it last burnt: the export's ages carried forward, `year - age`), and `live_year`
(the year this world's fire finished it, or none). A cell finishes when its smoulder is over (arrival + 30 s burning +
400 s smouldering): its `burn_year` and `live_year` become the year now, so its age restarts at 0 and its fuel is spent.
`light(x, z)` runs KFIRE.run on the fuel as it stands this year (every cell's age `year - burn_year`), so a second fire
stops at the first one's scar until it has grown back.

## What it draws

**The exported plants already show their own cell's history** (the page chose them by stage), so the cycle is drawn only
where this world's fire burnt (`live_year` set). Everything is one map and four shader globals
(`shaders/lib/fire.gdshaderinc`; `fire_map`, `fire_grid`, `fire_t`, `fire_year`; off while `fire_on` is 0, so every other
world is unchanged):

| | while it burns | char | bloom | regrowth | mature |
|---|---|---|---|---|---|
| ground | the flame line, char behind it, embers | black going to ash | a green flush over the ash, flower flecks (fire lily, fireweed, poppy, lupine, goldfields) | grown back to the ground it was | as it was |
| leaves below the flame height | glow, blacken, burn away | gone, the stubs black | gone (the bloom's own plants stand there) | back, thinning out of the burn from 2 to 7 years | as they were |
| crowns above the flame height | scorched brown at the heat's edge | browned | browning fading (1 to 3 years) | green | green |
| wood below the flame height (x1.3) | blackens, glows in streaks | black | black | the char weathering (3 to 9 years) | a scar left |
| the air | flame tongues along the front, smoke columns leaning downwind, a warm light | smoke from the smoulder | | | |

**The bloom's own plants** (the fire lilies, fireweed, flame plumes, poppies and lupine the page draws in its bloom cells)
are its instances, not the shader's: `KBurnCycle` takes them from the exported world by name and seeds copies into the
burnt cells as their bloom weight rises, by a hash of the cell (so the same plants come up in the same places), and lets
them go as the regrowth takes over. Their pools set the instance uniform `fire_skip` (foliage and bark), so the burn's char
and discard do not take the bloom's own plants.

**Three things the GPU shots taught** (keep them):

- *The map is sampled by hand.* A global `sampler2D` does not keep its `filter_linear` hint: it samples nearest, every
  20 m cell is one step of arrival time, and anything keyed to the arrival fills whole cells. `fire_tex` interpolates the
  four cells with `texelFetch`.
- *The flame line is measured in metres, not seconds.* Where the front races (about 10 s a cell downwind) a few seconds
  is many metres of ground; `fire_front_m` divides the seconds since arrival by the slope of the arrival time (from the
  bilinear patch's own four cells; a patch with a cell the fire never reaches takes a fair 0.3 s/m, since mixing 60000
  "never" into a neighbour's sample made the slope huge and lit whole cells). The line is 1 m ahead to 3.5 m behind the
  front, and the low leaves' glow the same.
- *KHazardLook stays off the fire record* (`look: false` on the record): its generic box would cover the whole burn.
  KFireFX draws the fire cell by cell.

## Buildings

A kit building on the burn is a `KBurnable` (`krator/fire/kburnable.gd`): its structure wears down under the fire on its
footprint (burning 1, smouldering 0.25) and the radiant heat of a front within 14 m, at its material's rate (fabric and
hide fast, timber slower, stone hardly). It chars as it goes (an overlay darkening its own materials, embers in the char
while the heat is on, flames off its top). Below 55% it is **unsafe**: a `collapse` hazard record (easily spotted: the
char shows), and a walker inside for half a second, or a blast, brings it down, as a weak floor in a ruin gives way
(`krator/hazard/kruin.gd`). At nothing left it comes down by itself: the shell slumps and leans as it sinks, the debris
crushes whoever is inside (`crushed`, which kparty_combat's ruins already answer), and a `rubble` record is left.
A building does not regrow: rubble stays rubble until someone rebuilds.

## Walkers

The fire is a hazard record (kind `fire`, `KFIRE.run` from its front), so `KHazardExposure` burns a walker in a burning
cell (the `burning` status, with its flames) and near one (the radiant heat), a side that has seen the front paths round
it (KHazardSet.path), and a fighter caught by it burns as in any fire.

## Not yet

- The page's per-cell radiant heat for a live fire (KFIRE.run's state uses the record's own radiant).
- Fauna fleeing the front, and the Scyvoi coming down to reap the bloom (NOTES.md): the bloom's harvest is the next step.
- The frill-tree's burst and its seedling rings as instances (the shader burns its fins; the snag and the ring are the
  page's drawing, not reproduced for live-burnt cells).
- Rebuilding a building after rubble.
