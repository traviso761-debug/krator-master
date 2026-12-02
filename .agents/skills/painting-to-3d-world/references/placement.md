# Placement, overlap, and navigation

## The mask is the single source of truth
Two canvases the same size (e.g. 1024² over the world extent), painted in lockstep by helpers that take both contexts:
- **visible canvas** → terrain texture (earth, roads gray, plazas sand, parks green, tarmac, water edges)
- **mask canvas** → `white` = buildable open ground, `black` = blocked (roads incl. a +3-unit margin, plazas, precincts, chasms, reserved footprints), `green` = park (trees only)

Read `getImageData` once after all painting. Everything consults `mask(x,z)`:
- building lots reject non-white
- jungle rejects non-white outside; only green inside
- pedestrians walk where the *visible* canvas is gray (paving) or sand (plaza)
- ground shader picks paving/grass/earth from the visible colour

**Reserve first.** Any new feature with a footprint (landing pad, arena, statue, fountain, hangar apron) gets a disc/polygon painted black into the mask *and* pushed into the lots list as a fixed obstacle before infill runs. Paint plazas/reserved areas *after* roads so they override them.

Painting order: ground → chasm/plateau polygons → roads → plazas/precincts/parks/reserved → spaceport-type outliers → read mask.

## Two-phase infill
**Phase 1 (decide):** iterate a grid with jitter that grows toward the center (irregular core, regular edge). For each candidate: inside enclosure? mask white? then decide `kind`, footprint half-extents `fx,fz` (matching what the builder will actually draw, plus porches/steps), height, rotation, colour. ~10% of cells become courtyards (greenery). Push `{x,z,fx,fz,ry,kind,...}`.

**Relaxation (oriented rectangles, not circles):** bounding circles flag two 6-wide boxes 9 apart as overlapping, so the solver has nowhere to go. Use SAT on the two rectangles' four axes; the minimum-overlap axis gives the translation vector. Loop up to ~40 rounds:
- accumulate pushes per lot (fixed obstacles push, never move)
- accept a move only if still inside the enclosure and mask-white; try full, half, quarter, then x-only / z-only
- add small jitter after ~20 rounds to break symmetric deadlocks
- lots still overlapping at the end are boxed in by roads: **shrink** the larger one just enough (never delete)
Expose the residual overlap count on `window` and read it in the harness.

**Face the street:** for each lot try the four 90° rotations; sample the mask 4 units beyond the door face; prefer road (black) > plaza > nothing. Rotating by 90° swaps `w↔d` and `fx↔fz`.

**Phase 2 (build):** switch on `kind`; every family draws a door via a shared `door()` helper (opening, jambs, lintel, step) that also **registers** `[x,y,z,ry]` for pedestrians.

## Pedestrians
- Instanced body + head; ~300 is cheap. Spawn on walkable pixels inside the enclosure.
- Per frame: probe 1.5 units ahead; if unwalkable, try headings ±0.5, ±1, ±1.6, ±2.4, else reverse. Small random heading noise.
- With low probability pick the nearest registered door within ~13 units (spatial grid), walk to its front, hide (scale→0) for 5–16 s, reappear facing out.
- Height from `terrainH` each frame; subtle bob.

## Vehicles / craft
- Multi-leg routes: one open CatmullRom per leg + a dwell time; ease the leg parameter with smoothstep so it decelerates into stops. Vertical descents (VTOL) onto pads avoid threading walls/towers; only a hangar needs a horizontal approach.
- Orientation from tangent (see pitfalls). Skip legs' first/last 0.5% for tangent sampling.
- **Sweep every route** against all scene bounding boxes (including instanced buildings taller than ~8) before presenting.

## Lessons added after the audit passes
- **Street furniture is an obstacle too.** Lamps, planters and banners along boulevards must be decided *before* the building pass and registered as small fixed rectangles, or buildings will sit on them.
- **Landmarks need oriented obstacles, not just a mask disc.** A statue's plinth, a dome's flank, a stair's run, a gun tower — register `{x,z,fx,fz,ry,fixed}` matching the real geometry. Ellipses: approximate with a cross of two rectangles (a single bounding rectangle's corners stick out and cause false collisions).
- **Wall band.** After all painting, stroke a wide black band along the wall (inside edge → far side of the moat) on the mask and class canvases. Parks and other discs painted earlier otherwise leak onto the rampart and into the chasm. Clip park planting to the same limit in code as well.
- **Re-validate after any rotation.** Facing rotations swap a lot's proportions; run the footprint checks again afterwards.
- **Street tolerance.** Sample footprint corners and edge midpoints against the true street surface; allow a corner in by ≤ ¼ street width (test a point 1.3 units toward the lot centre). Slivers between streets shrink down to kiosk size rather than blocking.
- **Facing priority** via a street-class canvas (plaza 1, park 2, boulevard 3, minor 4): sample beyond each face at 4/8/13 units; near a focal space, face its centre instead.
- **Foundations, not per-lot flattening.** Set each lot's base at its highest corner and drop a stone plinth to the lowest; do the same under gates, walls and towers ("create ground all the way down"). Reserve terrain flats only for plazas, pads, arenas and ponds (a pond is a flat *below* base height).
- **Post-relaxation greenery must be re-checked** against the final building footprints (the relaxation moves buildings onto spots chosen earlier).
- **Measure**: keep in-page counters — residual overlaps (non-fixed pairs), lots on street, facing census, dropped plantings — and read them from the harness every round.

## Ring-packed cities, and asking the BOX instead of the centre (Yuni)

A radial city — rings of street, bands between them, everything facing the hub, the wall or along
the ring — does not use the mask relaxation above. It PACKS: walk each band's mid-radius by angle,
choose a building the band is deep enough for, test it, step on by its own width. Different
architecture, and a different set of ways to be silently wrong.

- **Ask the oriented box, not the centre.** `onStreet(x, z, smallMargin)` about a building's centre
  says nothing about a 30 m box whose corners land in the carriageway. Measured across a finished
  city of 1,820 buildings: 399 had a box over a street edge, forty by more than 2.5 m, one market
  hall six metres into its own boulevard. The same blindness (a radius about the centre, and only
  in one of the five placement passes) left 31 avenue trees standing inside buildings. Sample the
  four corners and the four edge midpoints; return the penetration IN METRES rather than a boolean,
  so a caller can pick the least-bad position when no clean one exists. Allow about half a metre —
  a painted street edge is soft and a doorstep wants to meet it.
- **Ask it INSIDE the yaw search, not after it.** The same four-axis + nudge-table loop that finds a
  yaw should test neighbours, street and trees together. Asked afterwards, a failure can only
  discard the building; asked inside, the nudge table finds the metre that fixes it. Moving both
  tests inside took the road count from 399 to 4 and trees to 0 for 3% of the density.
- **Nudge before refusing.** A table of a dozen small offsets along and across the frontage
  (`[0,0], [0,±2.5], [±2.5,0], [0,±5], [±4,±2.5], [0,±8]`), each tried against all four yaws,
  recovered six hundred houses that were being thrown away for want of two metres — most of what
  made one quarter look thin.
- **Bucket every spatial query first.** These tests get asked tens of thousands of times (candidates
  × nudges × axes). Walking all 1,309 street edges and all 10,000 tree sites per call is what makes
  a fill take minutes of wall clock. One uniform grid built once — 64 m cells for street edges, 24 m
  for tree sites — makes each call a handful of comparisons, which is what makes it affordable to
  ask the right question everywhere instead of the cheap one.
- **Point-in-box the exact way:** rotate the tree into the building's frame (`lx = dx·cos − dz·sin`,
  `lz = dx·sin + dz·cos`), clamp to the half-extents, compare the distance to the trunk radius.
- **Give a fixed-position landmark exactly one legal freedom.** A schedule that cannot move at all
  puts a wall across a road. Let a scheduled plot slide a few metres in and out along its own radius
  while keeping its arc and its facing, and let a ring of halls hunt round their circle a few degrees
  at a time. Keep the least-bad fallback: a missing landmark is a far worse fault than a wide
  doorstep.
- **Formula placement vanishes silently when a test gets stricter.** Four market halls sat on the
  circle's fixed cross axes; the new box test refused two of them and they simply ceased to exist —
  no error, no count, and it was a screenshot that caught it. Anything placed by formula rather than
  by a scanning packer needs a hunt, and needs to complain out loud when the hunt fails.
- **Alignment is a per-district style choice, not a global law.** Holding mud compounds in the slums
  to the same four yaws as the palace refused ~700 candidates. Where the district's own chaos is
  high, let a refused house take a free yaw facing the nearest street. Then TAG those records and
  have the on-grid invariant count them apart — when a deliberate exception starts fighting an
  invariant, tag the exception rather than raising the threshold.

## The kit-coverage audit: assets that exist and are never built

Any world with an asset catalogue and a weighted fill can build a beautiful asset that is never once
placed, and nothing will say so. In Yuni nine of them, found only by explicitly comparing `PLACED`
against `ASSETS`:

- **A size filter no candidate could pass.** The packer chose with `f.d <= allow`, allow being half a
  band's depth (17–20 m). The three deepest works in the kit — a 26 m compound, 22 m terrace
  apartments, the 40 m Hall of Records — were therefore dropped by every row of every band in the
  city, silently, two of them carrying the heaviest weights in the list. The fix is a pass that
  sweeps a band for its deep pieces FIRST, giving them the band's whole depth, with the ordinary
  rows packing round them afterwards.
- **A family with no path at all.** Six park pieces had family `park`; the family-weight table had no
  `park` key, so the fabric chooser dropped them before it looked at anything else, and the parks
  were mask-reserved ground that every other pass refuses on sight. They needed their own pass — the
  one pass allowed to ignore the mask, because inside a park polygon the reserved ground is the point.

So: **make "every asset in the kit is placed at least once" a standing invariant**, print the
zero-count list, and **count every filter's rejections by reason** (too deep, in the road, on a tree,
no free yaw). A filter with no counter is invisible, and invisible filters are where whole families
of the kit go to die.

## Measure the sector before rebuilding it

A quarter that looks empty in one oblique screenshot may be exactly what the brief asked for. Bin the
buildings by sector and divide by each sector's real buildable area before touching the generator —
in Yuni the "broken" slums measured 12–14 buildings per hectare against 23–25 in the market quarter,
which is the intended wealth gradient, and most of the apparent emptiness was the butte's talus that
nothing may build on.

## Lessons from Roketstad (a capital on a kit, round 10)
- **Nearest-valid scan for "just outside X".** Grid-sample a window around the anchor (6 m steps), and for each point try several yaws: toward the nearest road, toward the site centre, then the four axes. Keep the valid box closest to the anchor. It is cheap once the ground test is a mask lookup, it finds the spot a spiral search from a guessed offset misses, and "nearest to the gate" is what the user meant.
- **Retry loops with a target, not fixed iteration counts** (`for(k=0;k<60&&placed<17;k++)`), and publish placed-vs-target. The port's yards, silo batteries and factory halls each fell short by half with fixed loops.
- **Big new compounds change what the later passes can find.** The guild compound took a spot a ruined factory had used the round before; the factory hunt moved on without complaint, because it is a hunt. Anything placed by fixed coordinates would have silently vanished.
- **Placement order is the priority order.** A landmark the user asked for goes in before the generic fills (yards, tanks, helipads) in the same pass, so they fill round it.
- **Variants the catalogue must show need their own defs.** The kit page builds `v:0` of each def, so a builder's second variant is invisible there. Two defs over one shared body works: the body is not named `build*`, and each thin builder calls its own `reseed(N)` before calling the body, which keeps the reseed guard satisfied.

## Lessons from Dalab (a mound-builder settlement on a kit, rounds 9–10)
- **The refusal histogram comes first.** Walk every road the way the walker does, test every slot, and count which test refused it (and the mask class at the failing point). Dalab's "sparse grid" was 460 of 504 radial slots refused by the mask with class *avenue* or *none* — the stroke's own anti-aliased edge — not a budget or a count.
- **Raster resolution is a placement parameter.** 2048 px over 4.4 km is 2.15 m per pixel: a road stroke `w+3` blocks 1.5 m past the kerb, anti-aliasing another ~1.7 m at a 200/255 threshold, and a 3 m setback has nothing left. Stroke `w+2.4`, threshold 235, setback 4.5 m made the slots come back; a 4096 canvas would have cost 200 MB of image data for the same result.
- **Grid-sample the box.** `groundOK` samples every plot on a ~4 m grid (corners included). The nine-point test let a lane's rounded end cap into a compound's side and a street through a 52 m compound between its 3×3 inner samples.
- **Precincts for the big things, and the grid stops at them.** The Halls (146 m), the ranch (126 m) and the priests' compounds (52 m) are precincts declared in LAYOUT (`S.big`), every ring and half radial is painted in runs that skip them, and the build places them by name with the ground test off. Spiral-searching a 146 m plot into a 65 m grid never terminates usefully; a precinct whose radius is less than the plot's half diagonal (the square ranch at r 72) leaves its corners on a street — use the half diagonal.
- **The connectivity pass must honour precincts in its fallback too.** The clear-link search did, the fallback for a component with no clear link did not, and laid a lane straight through the Halls. A cut-off ring stub with no clear link is a dead end; mark it `dead` and leave it.
- **Frontage can fail on a road that is no longer visible.** The three radials that became oak avenues still existed as street records under the avenue paint; the walker walked them, every slot read *avenue* and was refused. Harmless but it inflates the refusal counts; filter superseded roads out of the walker's list.
- **Level of detail with many origins is no level of detail.** The biome's hero radius was 800–1100 m from the nearest of seven plazas, which covered the whole map: 3,846 of 4,050 trees were heroes and the trees were 7.5 M of an 11 M budget. Scaling the distance (`BIO.lodD` ×1.5, from the host, without touching the vendored biome) kept every tree near a settlement a hero and gave the belts between towns the mid and far builds: −1.7 M. Lowering `quality` first saved 270 k, because it thins the forest the heroes were not in.
- **Fill the blocks after the frontage, from the road graph.** An infill pass that samples the settlement disc, keeps points 8–40 m from a non-avenue road, and spiral-places a small plot (well court, orchard, earth yard, hut) facing that road filled what the walker left open without a second street pass.

## When the world is cut into tiles (an open world, a streamed region)

A single-page world is built whole, in one order, every time, so order-dependent placement never shows. Cut it into tiles that build alone or stream in, and it shows at every seam. Four rules, from the procedural-world skill (n1ckyb/skills, MIT), checked against Krator's own blocker ("placement depends on build order, not on place", `biomes/WORLD.md`):

- **Seed by cell, and key on positions only.** Each grid cell draws from `hash(seed, pass, cellX, cellZ)`, never from one stream walked across the map. A key that mentions a side, a direction, a winding, an ordering or a loop counter is not global however global the rest looks: a lamp keyed on `(segment, side)` changes when the road is described from its other end, and the lamps flip at one tile seam with no error anywhere. Key on the feature's own world point.
- **One owner per feature, never split at a seam.** A road, river, wall or crown crossing a tile edge belongs to the tile holding its anchor (the lower-index endpoint, the trunk's base) and overhangs the neighbour. Split it and a joint appears mid-road; emit it from both and it doubles.
- **Repairs only add, never remove.** The OBB relaxation above, the occupancy checks and every "too close, drop it" pass decide in visit order. Across tiles that makes the result depend on which side built first, even with perfect seeds. A repair decides from position alone (the lower id keeps the spot), stays inside one owner tile, or adds. It never deletes elsewhere to fix here.
- **Test against the global functions, not against itself.** Build a tile alone, inside a full build and in two visit orders: the records must be identical. Reverse a road's segment order: the same features. "Each feature appears exactly once" passes with ownership shifted by one cell, so it proves nothing alone.

The load radius, the camera's far plane and the fog density are one decision: re-derive the other two when one changes, keep hysteresis between load and unload radius, and test the **peak** number of resident tiles during a long walk, not only the count after unloading.

Two cheap asserts worth keeping from the same source, tiles or not: **districts are keyed on a coarse region** (measure the share of adjacent blocks with the same district, require most), and **district parameters are actually distinct** (the tall district's minimum height clears the low one's maximum, so tuning cannot blur them into noise). And a landmark is a silhouette plus a light: test that its light is near the *top*, and leave its lit parts out of the fog.
