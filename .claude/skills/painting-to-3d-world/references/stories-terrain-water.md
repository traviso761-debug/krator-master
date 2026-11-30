# Build stories: thermal ground, water and rock

Geysers and springs, water that reads, mesas and stacks, a town on a mesa.

Moved out of `SKILL.md` on 2026-10-27 (CORE-IMPROVEMENTS item 18) with their original section
letters, so "skill 5p" and the like still resolve. Text unchanged. The lessons they hold are in `SKILL.md`'s
checks catalogue and short rules; read a story when you work on that kind of build.

## 5l. Thermal ground, water that reads, and a kit other worlds can load (the Throne's vents, glacier, caldera and tube; the geyser basin, Oct 2026)

Four Throne stations (a rift's vents and sulphur marsh, a glacier with ice caves, a caldera rim with its lava lake, a
lava tube) and a shared geyser kit (geysers on cycles, prismatic springs, travertine terraces, a dead forest; its
showcase a basin in the Steampits). What they taught:

**Lay the special ground out as data before the terrain exists.** The geyser kit's first fragment is pure maths: the
host hands `GEYSER.lay(spec)` its features and its ground *before* the thermal relief, and gets back records (geysers
and their cycles, springs, run-off, terrace pools), `relief(x,z,b)` for its terrain, `at(x,z)` for heat, sinter,
film, flow direction and the rest, and `waterAt` for its water. The host's terrain is then `ground + relief`, exactly,
because every spring's level is measured on that sum. That split is what lets another world (the open world, an isle)
load the kit from its own data or from one scale-model point (`GEYSER.cluster`), and what ports to Godot as is.
- Trace what flows (run-off, a creek) on the ground *before* the relief, and grade it: a bed is the running minimum
  of the ground under it, so it cuts its own ravine and never climbs. Water that ran uphill was the owner's first
  complaint at the vents.
- Scale a traced channel's length by its source. Every channel ran to the 500 m cap and the basin read as a road map;
  a small pool's run-off is tens of metres.
- A spring on a slope floats: its disc is level, its rim is not. Level the ground under the rim to the spring's own
  height (a sinter shield is flat-topped anyway), then cut the bowl.
- Many helpers on one kit object get wrapped by the kit registry (`BIO.kitEnd`), and terrainH calls the thermal
  functions a million times. Mark the pure ones as already wrapped (`f._kit='-'`) so they skip the registry switch.

**Life follows the heat, and the probe proves it.** Nothing roots over ~70 degC, in a spring, in the run-off's
sheet or on the sinter flats (they are nearly bare: multiply every living zone by `1 - smooth(.3,.7,sinter)`, or
kanuka will carpet them). The mats are Yellowstone's bands, drawn in the ground's shader by the water's temperature
and streaked along the flow. Check a tree's whole crown, not its foot: a crown over scalding ground failed the
"nothing on the scalding ground" check twice. Every such rule got a host check and a broken input that must fail it.

**Make water read: where it comes from, where it goes, and what it is.** The owner's two notes on the terraces were
"not clear where the water is coming from" and "nor does the bottom interface with the shore". Fixes: a source that
looks like one (a milky travertine spring on its own mound at the head, its channels visibly flowing); a thin flowing
sheet down every run-off channel, not only a wet stain; the last pools perched above the sea behind a wall standing
on the beach, with outfalls running across the sand into the surf. Ground cells "below the sea" are treated as the
sea (their ground left alone) so the flight ends instead of fading.

**Natural forms come from the owner's photographs, not from a formula that looks plausible.** Terraces built as bands
across the slope (quantised height, scalloped by `|sin|`) read as chevrons, then as dunes, whatever the tuning. Eight
reference photos (Pamukkale, Mammoth, Badab-e Surt) changed the model, not the numbers: pools as cells of a power
diagram (a third of the seeds dropped so sizes vary), each with its own level drawn hard toward tiers ~2.6 m apart
(tall walls between tiers, low rims within one), pools of nearly one level joined, the higher pool's rim bulging
into the lower one so every rim is a convex arc downhill, a quarter of the pools dry, uneven floors so the shallows
show pale. Rims and curtains are sized in metres (crest ~0.5, curtain ~2.2), never as a fraction of a step, or a
gentle reach grows wide rims instead of wide pools. Ask for references as soon as a natural form looks "off" twice.

**Draw shallow water in the ground's shader when it has many levels.** Each terrace vertex carries its pool's level
and the level squared; a triangle spanning two pools has a spread (`L2 - L*L > 0`) and draws no water, every other
fragment under its level is water. No water mesh, no slivers on the walls. It costs a faceted look close up on a
0.8 m grid; a deep pool would still want a mesh.

**Make anything that moves on a clock stateless.** An eruption is a Points cloud whose every drop is thrown again
and again: its age within its flight, launched at `now - age`, as hard as the geyser's cycle says it played at that
launch. The cycle is one function, in JS and the same in GLSL, so the column stands at once wherever the clock is
set: "Erupt" just moves the geyser's clock, a preset view can set one off eight seconds before its screenshot, and
Godot runs the same maths. Keep far drops at a minimum pixel size with their alpha scaled down, or a 50 m column
vanishes across the basin.

**Two kits on one page share a scope.** The hyperjungle (read in place from its folder, in its own registry) walls the
basin in, with the host's mask swapped per kit. Its globals fragment declares `TAU`, `clamp`, `fbm` at top level, so
the host must not declare them again ("Identifier has already been declared" kills the page silently: read the
console first), and two host fragments both named their uniforms `GU`. Prefix host names by fragment.

**Check the look on the GPU, prove it headless.** The app's browser pane builds the basin in ~8 s against 20-40
minutes a run under SwiftShader. Iterate there (a static server in `.claude/launch.json`, `javascript_tool` to set
views and run `hostChecks()`), and keep `verify.py --assert` for the end. A rebuild during a headless run invalidates
it: kill the run and start again. Engine traps from these stations are in `references/threejs-pitfalls.md`.

## 5p. Rock country: mesas, stacks and a town sited on the scale model (the north-eastern canyons, Pinnacle Rock, Oct 2026)

A canyonlands biome kit (`biomes/necanyons`) and the first settlement on it (`settlements/pinnacle-rock`: a Beast Rider
roost town on a 250 m red sandstone mesa). The owner judged the rock from screenshots for five rounds; most of what it
taught is about what weathered rock looks like and how to get to it in fewer rounds.

- **Ask for a reference photo before the second round of "make it look weathered".** "More weathered" was asked
  twice and both answers (ragged bed edges, then deeper ones) were wrong; the owner then sent Merrick Butte and said
  "you're not getting it". A Monument Valley butte is: a flat, usable caprock; under it a **shoulder** of thin ledges
  stepping back at 30-45 degrees; a vertical cliff of one massive bed, **fluted** (vertical grooves and buttresses that
  line up from bed to bed); and round the foot a **debris slope** at ~34 degrees, a third of the height, banded and
  strewn with blocks up to house size. Horizontal raggedness alone reads as a stacked cake or a pile of discs. When
  feedback on a look repeats, stop iterating on adjectives: ask for (or find) the picture.
- **A rock body is a pile of beds, and one footprint function makes both the height and the mesh** (`core/terrain`
  KSTACKS: `footR` for the outline at an angle, `at`/`topAt` for the height, `mesh` from the same calls). Then a plant's
  foot is always on the drawn rock, and every later feature (flutes, gullies, a shoulder, a cavern's hole) is a term in
  `footR`, not a second geometry to keep in step.
- **Continuity across beds is what makes a column, not a stack.** A spire drawn as beds each with its own radius looks
  like a pile of drums; carry the taper and the lean on (each bed's top meets the next bed's foot), and share the flute
  phase and the noise seed across a tier, so grooves run down the whole face.
- **Every overhang needs an underside.** A bed even half a metre wider than the one below it shows the sky through a
  slit from below; draw a downward disc at the foot of any bed that overhangs. The owner saw the "gaps between the bands"
  before any test did; the test now checks that an overhang over 0.5 m has an underside.
- **A precomputed distance field is capped somewhere: find the cap before widening a feature on it.** necanyons'
  foot-distance grid stopped at 60 m and returned 60 off the grid, so a 125 m debris slope applied everywhere (boulders
  over a 1.8 km square, the floor raised). Make the range an option (`footMax`) and say in the field's comment what it
  returns past it.
- **Fit nested bodies offline before building.** A third mesa among sixteen pinnacles had to hold three of them on its
  top and keep clear of the ring round it; its gullies (random notches up to a quarter of its radius) decided which
  seeds work. A 30-line node script (make the bodies with the real KSTACKS, sample each pinnacle's foot: on the top by a
  pad, or clear of the foot by a gap) tried a dozen seeds in seconds, against a 3-minute page build per try. Keep the
  stage's own check too (`footOn`): a later change to the weathering can move a gully, and the page then names the
  pinnacle that lost its footing.
- **Measure "more weathered" against the same body cut clean.** Raw raggedness (the spread of a bed's radius) is
  dominated by the plan's lobes; the departure from a twin built with `weather: 0` isolates the weathering, and its
  negative (the same body at the plain weather) fails as it should.
- **Site the town on the scale model first, then pull the far land from the same cut.** Check the place the lore names
  against the model's height, climate and neighbours (here a knoll 6 by 10 km, steepest east and south, the Inner Wall
  48 km north), cut the region (`tools/scale-model/extract_region.py`), make the page's floor the model's land (decoded
  at build time, no canvas), and draw the rest of the cut to 60 km as one ring mesh: the town then sits in a landscape
  the owner recognises. A kit's land fragment read in place takes the host's differences as hooks (`LAND`: cap height,
  LOD spine, cleared ground, debris slope, mesh resolution) instead of being forked.
- **Bands finer than the floor mesh do not show.** A 9 m ledge band on an 11 m floor mesh is smoothed away; the slope's
  roughness has to come from instances (fallen blocks, KRAND per cell) and from lumps at two cells or more.
- **Merging main into a branch can leave built pages committed as plain blobs.** Git LFS reports "files that should have
  been pointers"; `git add --renormalize <dist dirs>` before the merge commit stores them as pointers again. After a
  merge, `git checkout --` of other builds' pages restores LFS pointers into the working tree when their objects are not
  fetched: the hash baseline then reports a hundred changed pages that are not changes. Write only your own pages'
  baseline entries.

**The town on the rock (Pinnacle Rock P2 to P4's night, Oct 2026).** Roost decks, stairs, lifts, a town on core/city, farms,
the bands' camps, a cavern and rock-cut storerooms on the mesa; the owner reviewed each from screenshots.

- **Fit everything to the drawn wall, not the outline.** KSTACKS draws a wall up to 12 m inside its analytic outline
  (the beds step back, the flutes cut in). A stair, a deck's bracket, a carved door or a storeroom fitted to `footR`
  floats in the air or sinks into the rock. Model the drawn wall (`wallR(K, S, cx, cz, a, y)`, sampled from the mesh's
  own construction) and check every tread, bracket foot and facade by rays against the rendered rock; a ray's reach must
  be limited (12 m), or a far wall behind a cleft reads as a clip.
- **A stair round a rock is a search, not a formula.** Its start and its way round decide whether it clips: exclude the
  body it stands on from the neighbours (`B.top > D.foot + 2`), try the best few starts in both directions, and keep the
  climb with the fewest treads within 2 m of another body's wall (a cleft between fused pinnacles leaves no room). The
  owner caught "stairs not attached to anything" four times: landings and the last switchback are where it fails, so the
  check counts every tread and every bracket, with named clips in its detail.
- **A cavern in a heightfield world**: the ground is a heightfield, so a cliff in it meshes as long slivers that cross a
  doorway ("lines across the door"). Keep the cavern's own ground only inside its openings (drop every triangle with a
  ground vertex outside them) and cut the rock's mesh round the door and the light well yourself: refine the triangles
  that reach the hole toward its edge and drop the parts inside. Put a door where the drawn wall is flattest (a line
  fitted over the carved face's width, the spread under 0.2 m) and set the face at the proudest point.
- **Rock-cut facades along a wall** (storerooms): walk the drawn wall, take a stretch only where the wall lies within
  1.2 m of the piece's back over its width, and thin the takers (every fifth: 89 became 17); keep them clear of doors and
  of the ways up.
- **A town on a mesa top on core/city**: the zone is the cap less a rim band, with an exact per-cell rim test as well
  (lots poked into the band otherwise); keep the precinct, the camps and the cavern's band out of the zone before the
  infill runs, not after.
- **Farms in a ring**: smooth the ring's radii over several degrees before cutting cells (neighbouring rows overlapped),
  guard the overlap anyway, route each track along its gate's normal with a one-bend fallback clear of hedges and
  fields, and draw a thorn hedge as a light band: as pieces it was 17 million triangles.
- **A face drawn on both windings comes out black** (fields' tops and banks): wind once, with the normal up.
- **Night without the life: drive it from the host's hour, not a toggle.** core/host shows an hour slider when the
  sky takes `sky.hour(h)`; ease the key light (it becomes the giant's cold light), the sky light, the fill, the fog, the
  dome's tint and the exposure by core/atmos's night curve, and give N a flip through the clock (`clock.set`), so the
  slider, `?hour=` and every hour-driven thing agree. Place the lamps from the records (braziers on the square, a lantern
  at every shelter, beacons on the beacon towers, a fire before each chief's tent, the cavern's niches lit at every
  hour), each with core/atmos's hours, and check them at midnight and at noon: the flames burning and out, the dome and
  fog dark and light. One kit fragment (`89n-host-night.js`) serves the biome and the town that reads it in place.
- **core/atmos's onFrame wants seconds.** Its clock clamps a step to 0.1 s, so a host that feeds it the frame hooks'
  milliseconds runs the water's ripple at six times speed without an error. Bind it to the host's ticks (`fn(dt)`).
- **"Accommodate all the relevant core modules" is an audit against the most complete sibling.** List the sibling's
  core lists (sedesert: the whole viewer `khost.FULL` with the edits fragment, core/water with core/atmos and its export,
  core/biome's stage) and the lint's warnings (numeric `||` defaults), then take each one or say why not (the simulation,
  the schedule and the characters wait for the life). A fragment shared by a kit and a town switches on the module's
  presence (`typeof WATER`: records and the module draws them; else the old ribbon) instead of being forked.
