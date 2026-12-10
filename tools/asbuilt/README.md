# tools/asbuilt: the as-built blueprint

Reads a settlement's page **as it is drawn**, storey by storey, and works backwards to a plan: one labelled sheet per
storey of every building (the walls where the drawn geometry crosses the storey, the rooms from the records coloured by
use and named, the doors, a top-down picture of the storey under them), and a findings report of everything the drawing
and the records disagree on. It was written for Longsong after the Great Assembly Hall's drum turned out four storeys
taller than its room (an empty red cylinder with windows into nothing) and two doors on either side of a 1.6 m wall
opened at different x (owner, 2026-12-06: "working backwards to check if the layout makes sense and there aren't empty
spots").

```powershell
$env:KRATOR_GL='gpu'; python tools/harness.py lock --lane arc -- python tools/asbuilt/asbuilt.py settlements/longsong/dist/longsong.html --adapter longsong --out settlements/longsong/asbuilt
```

`--units white-palace,red-palace` limits the run to some units, `--skip-units <regex>` leaves out the units whose id matches; `--index-per-unit` indexes each unit's own rect
(30 m round it) before probing it, not the whole run's region at once (a city as Voth's runs the browser out of memory otherwise); `--no-snap` skips the pictures (the plans still draw the
cut walls); `--ppm` sets the pictures' pixels a metre; `--no-png` skips the PNG copies of the sheets, and `--png-only` redraws them
from the SVGs already in `--out` (no page opened). A whole Longsong run takes about six minutes on either lane (`arc` or
`rtx`): the page about a minute, the pictures (57 storeys) under two, the probe under a minute, the PNGs about two.
Browser work goes through the lane lock like any verify (the tool itself only opens the page; it changes nothing in it
that is kept, and writes only to `--out`).

## What it writes

- `<out>/<unit>/<NN>-y<level>.svg`: a sheet per storey of the unit (its levels as the page's cutaway knows them), and
  a sheet for any height **no storey is recorded at** where it found enclosed space (4.5 m steps over the top storey up
  to the drawn roofs, and through any gap of more than 6 m between storeys). Hover a room for its record (id, name, use,
  floor, height, area). A room drawn dashed is a taller room from the storey below reaching through.
- `<out>/<unit>/<NN>-y<level>.png`: the same sheet as a picture (drawn by the harness's browser from the SVG).
- `<out>/<unit>/y<level>.jpg`: the top-down picture under the sheet: an orthographic camera standing at the storey's
  floor + 2 m looking down (everything above the cut is behind it), only the architecture, the interiors with their
  furniture (the cutaway's floors for that storey) and the ground drawn.
- `<out>/FINDINGS.md`: the findings, by kind, each with its sheet, its code on the sheet, its room, page x, y, z.
- `<out>/findings.json`: the same as data, with every room's drawn floor and ceiling and its piece count.

## How it reads the drawing

`probe.js` runs in the page. It takes every triangle the adapter calls structure (`arch`: the buildings' outer shells;
`shell`: the interiors' walls, floors and ceilings, every floor built at once; `ground`: the land), in world space, into
an XZ grid (1 m cells), and casts its own double-sided rays on it: an inner face hit from behind still stops a ray, so a
wall is a wall whichever side it was drawn for. The floor and ceiling checks are the exception: they count only the
faces a person in the room would see (a face drawn for one side, met from behind, is skipped; a mirrored instance's side
is flipped), so a disc drawn facing away from the room does not read as its ceiling. Furniture is not structure; it is checked from the furnisher's records
against the drawn floors. No check reads a pixel (the pictures are only pictures, `CLAUDE.md`).

| kind | code | the test |
|---|---|---|
| unclaimed | U | at every storey (probe at floor + 1.5 m), on a 1 m grid over the unit: a point no room record claims, with drawn structure above it (not the ground: under the ground is rock), walls in all four directions within 80 m, at least 2 m clear on each axis, and at least 2 m between the structure over it and the floor under it (wall cores, the gaps between ranges and the inside of a thick roof slab drop out). Joined into 4-connected parts; parts of 4 m² and more are reported with their extent, the structure's height over them and the floor's depth under them, and the rooms beside them |
| height | H | per room, at its centre and four inner points: the drawn floor (down) and ceiling (up, walls only), each against the record (0.35 m and 0.5 m tolerance; a floor met only from behind, a pod's one-sided skin seen from inside, still counts, and a curved floor, sloped under half the samples or more, is right when the record lies within its range of heights); and the room's own interior walls above its top: horizontal rays from its centre at 1 m steps over the top, finding the shell at the room's wall line round space no room claims; and outer architecture standing inside the room (`shell inside`: faces of `arch` whose centres fall 0.3 m inside the room's outline and between its floor and top, 0.5 m² or more, named by material; the faces on a stair's footprint, the adapter's `stairs()`, are the room's own way up and left out) |
| door | D | per doorway (not the in-room wall stairs, nor a door standing more than 0.6 m inside its room's outline: a portal in the middle of a slab, counted per room as `midDoors`): a ray from 0.6 m inside, through the door at floor + 1 m: the room's own wall must be open (`not opened`), nothing may stand within the gap and 0.6 m beyond it (1.2 m for a way out) (`into a wall`); a door between rooms must come out in the room its record names (`onto no room`, `wrong room`); a way out must not come out in enclosed space no room claims (`onto unclaimed`) |
| piece | P | per piece the furnisher placed: a drawn floor under it (within its height over the room's floor + 0.7 m), and inside its room's outline |
| overlap | O | records only: two rooms that share more than 0.3 m of height and 0.3 m² of plan |
| reach | R | records only, after the probe: a walk from every room with a way out (a door `out`, or `entry`) through the doors between rooms and the adapter's `links` (stairs, open deck edges), both ways; a door the probe found `not opened` or `into a wall`, or a `locked` one, is no way through. A room the walk never reaches is reported with the size of the cut-off group it is in (roof records left out) |
| sparse | S | a furnished room of 60 m² or more with more floor per piece than the adapter's `sparseTarget(room)` gives for its kind (m² per piece; null: kept empty on purpose). With no adapter target, the table `furnish_targets.json` (by kind, after Longsong's) gives it |
| unfurnished | F | a room its record furnishes (the adapter's `shouldFurnish`) that holds no piece, or that the furnisher has no record for |

What it cannot see: a space with a window or an open door straight along one of its four rays reads as open, not
enclosed (its neighbours still catch most of a room-sized void); a fault smaller than the 1 m grid; walls drawn by
something the adapter does not call structure (a flag line over a court does not close it, on purpose).

## The checks that keep the faults from coming back (FIX-PLANS.md plan 3)

- **K4, the nightly gate.** `asbuilt.py <page> --adapter <name> ... --assert budgets.json` counts the real-fault kinds of the
  run (door not opened, into a wall, onto no room, wrong room; piece over a void; floor and no floor, as one; reach;
  unfurnished; sparse) and fails when one rises over the page's entry in `budgets.json` (a page's key: its path, adapter and
  `--units`/`--skip-units`). `--accept` writes the run's counts as the budget (every gated kind, 0 too; a kind missing from a
  budget only warns), `--gate-only` reads `--out`'s `findings.json` without opening the page. `tools/test_all.py --nightly`
  runs every page of `ASBUILT_NIGHTLY` so (no pictures, to `shots/asbuilt/<adapter>`, under the lane lock with KRATOR_GL=gpu).
  The budgets were seeded from the reviews' runs of 2026-12-07 (before K5): accept a page's first nightly run once checked.
- **K1, planned doors cut.** `globalThis.KDOORCUT` and the harness's `doors-cut` assert: `kits/interiors/API.md` section 7;
  the expected failures (Drum's and Torus's merged vernacular) and their counts are `doors_expected.json`.
- **K2, K3 on the records.** `kits/interiors/tests/test-asbuilt-records.js` (doors on outlines, reach, floor against rooms)
  and `test-furnish-floor.js` (the table `furnish_targets.json` on every set's rooms furnished in node), both in `test_all`.
- **K5, less noise.** The stair footprints, the back-face and curved floors and the mid-slab doors above; Drum's and Torus's
  adapters index the terrain (`userData.ground`, the city earth, the plinths, the terrace benches and lanes) as ground.
  Door leaves are closed doors, never walls, on every page (`AB.isLeaf`, before the adapter's `classify`): a mesh named
  `door leaves|glass|hardware ...`, one with `userData.doorLeaves`, or the kit's leaf items by geometry (`KIT.defs`
  `vDoorLeaf`/`vDoorGlass`/`vDoorHw`, the Vernacular's unnamed 0.08 m leaves; `KIT.meshes` `anLeaf`/`anLeafG`). A shut
  leaf in a cut gap then reads as opened; a leaf hung on an uncut wall still hits the wall. `index()` reports `leaves`.
- **N1-N3, N6, the builders' own checks.** A builder that draws from a plan checks what it drew against the plan as it draws,
  and publishes `globalThis.KBUILDCHECK[check][builder] = {checked, bad, first: [...]}`; the verify harness asserts each as
  `planned-<check> <builder>` (no colon in the name), its expected failures in `checks_expected.json` (a count may only fall).
  The checks: `decor-gaps` (N1: wall-run decoration, a dado, skirting or panel, crossing a planned door's interval), `storey-y`
  (N2: a drawn storey slab more than 0.35 m off its plan level), `slabs-drawn` (N3: a walkable slab of the plan with no drawn
  face within 0.1 m of its height), `floor-undersides` (N6: a storey floor over a room with no underside). In the tool, a
  mesh with `userData.decor` (or an adapter's `'decor'`) is decoration: never a wall or floor, and a doorway it crosses
  reads `door: barred by decoration` (gated, and no way through for reach) instead of "not opened".
- **N7, the tool's own fixtures.** `kits/interiors/tests/test-asbuilt-probe.js` (in `test_all`, a few seconds) runs `probe.js`
  in node on three.js r128 over scenes built for each false reading the tool once made: a shut leaf (by name, the kit's
  instanced `vDoorLeaf`, the Ancients' `anLeaf`) read as a wall; a slab on the leaf's shared unit box taken for a leaf;
  Voth's furniture known only by its own `userData.kind`; the vassal palaces' unnamed instanced leaves; the stair id matched
  by its end (`ASBUILT_IDEND`, `xanadu.base.js`); the index's memory (a merged mesh spanning the region, an instanced kit:
  only what lies inside is kept, the arrays start at no more than 1<<20 triangles; `index()` reports `cap`). A change to the
  probe or an adapter that brings a false reading back fails there first. The four governor's palaces and Voth
  (`--index-per-unit`) are in `ASBUILT_NIGHTLY`, their budgets accepted from the reviews.

## An adapter

`adapters/<name>.js` sets `window.ASBUILT_ADAPTER` with:

- `name`; `units()`: `[{id, name, rect: {x0, x1, z0, z1}, levels: [{y, name}], cell, onlyLevels}]` (the buildings or blocks, the floor
  heights the plan is read at; `cell`: the unclaimed check's sample spacing, 1 m unless set; `onlyLevels`: no planes between
  the levels or over the top one: a large unit, as Torus's arcology, otherwise outruns the harness's 25-minute stall watchdog);
- `rooms()`: `[{id, name, use, building, unit, drawn, y, h, poly | circle | box, doors: [{id, x, z, w, to, out, gap, inner, locked}], area,
  furnish, outdoor, roof, stair, noCeil, links, entry}]` (`noCeil`: an open deck, its floor checked and not its ceiling; `links`: the ids of
  rooms a walker reaches from it without a door; `entry`: a way in from outside without a door record);
- `pieces(id)`: the furnisher's pieces of a room `[{key, x, y, z, ry}]`, or null; `shouldFurnish(room)`; `sparseTarget(room)` (optional:
  m² of floor per piece, null not checked; else `furnish_targets.json`); `stairs()` (optional: `[{poly: [[x, z]..], y0, y1}]`, the planned
  stairs' footprints in world metres, left out of `shell inside`; `xanadu.base.js` gives the plans' stairs); `floorAt(room, x, z)` and
  `ceilAt(room, x, z)` (optional: the drawn floor's and ceiling's height at a point, null for the record's flat `y` and top): a room whose
  deck is not flat (the Hill's, rising and drooping across a deep room) gives them, and `shell inside` takes its band from them;
- `showFloor(unit, y)`: draw that storey's interiors (for the picture); `prepare()`: build every floor's interior shells
  at once (for the probe; it may leave the page in an export state);
- `classify(mesh, flags)` -> `'arch' | 'shell' | 'ground' | null` (flags: the userData of the mesh and its parents);
  `snapKeep(mesh, flags)`: what the picture draws; `label(mesh)` (optional): the name a finding gives what it hit.

The adapter's first lines may carry headers that `asbuilt.py` reads:

| header | what |
|---|---|
| `// asbuilt-query: ?interiors=1` | the query string the page opens with |
| `// asbuilt-init: <name>` | `adapters/<name>.init.js` runs before the page's own scripts (Playwright's init script): it can catch records a page builds and then throws away |
| `// asbuilt-keep: <regex>` | only the buildings whose key matches (handed to the init script as `window.__ASB_CFG.keep`) |
| `// asbuilt-base: <name>` | `adapters/<name>.base.js` is appended after the adapter: a shared adapter the page's own one configures |
| `// asbuilt-root: repo` | the page is served from the repo root, not its own folder: a page that reads its sources in place by relative path (`settlements/voth/catalog/colony-interiors.html`) |

`adapters/longsong.js` is the worked example (LS.ROOMS, LSIXD's units and cutaway, LSIX's records,
`buildShellsForExport`). Another settlement whose rooms are records (`core/city`'s interiors, Verge, Voth's palace)
needs only its own adapter.

### Pages on Xanadu's (Erewhon and the monasteries)

Pages built on Xanadu's `build.py` (and its `--kit` targets) plan their rooms with `kits/interiors` and keep only counts
once built, so `xanadu.init.js` hooks `KratorInteriors` (`sets.furnish`, `planBuilding`, `furnishRoom`) as the page loads
and keeps each room and its pieces. `xanadu.base.js` is the shared adapter: a page's adapter sets `window.ASBUILT_XA =
{name, trigger(), lots(), unitName(), keepBuilding(), extraUnits(), extraRooms()}` and names `xanadu` as its init and base. The walls are the kit's
instanced items in the `chunk:` groups and the `interior:` groups, never their LOD copies, glow cards or door leaves
(core/door's leaves are unlocked doors). The plan's stairs and ladders (`planBuilding`'s and a set's `stairs[].rooms`:
[lower, upper]) become `links` between the two rooms, so the reach check climbs them; runs before 2026-12-07 had no stair
links and counted every upper storey of these pages as cut off. The stairs a page registers only in core/walk (`KWALK.strip`
with `stair` in its tag or name) are linked too: the room the strip's foot stands in to the room its top lands in (a room
whose floor is within 0.6 m of the end and whose outline holds it or comes within 1 m; `walkStairs: false` turns it off).
A page whose walls are not in Xanadu's chunk groups sets `classify: 'generic'`: every mesh is a wall but furniture (by name
or userData, up the parents), door leaves, glow cards, sprites, points, the ground, people, flora and LOD copies. The sets
core/furnish places (`KFURN` `interior()`) go through `KratorInteriors.sets.furnish`, so they are kept as any set is.

| adapter | page | rooms from |
|---|---|---|
| `erewhon` | `settlements/xanadu/dist/erewhon.html` (`?interiors=1`; about 9 minutes to load) | the citadel's sets (`xa_cit_*`) and the Pleasure Dome of the Bay |
| `beacon` | `settlements/beacon/dist/beacon.html` | `BC_IX.T` (the Qiblai kit's types on each building) |
| `flashing-eye` | `settlements/flashing-eye/dist/flashing-eye.html` | `FE_IX.T` after `FE_IX.buildAll()` |
| `azure-dream` | `settlements/azure-dream/dist/azure-dream.html` | `AD_IX.lots` (every type built and placed) and the great monastery's rooms |
| `tempest` | `settlements/tempest/dist/tempest.html` | the `xanadu-tempest` set's wards (the walls: the group `The House of the Tempest`) |
| `drum` | `settlements/drum/dist/drum.html` (`?interiors=1`) | the interiors sets, and the stage-4 landmarks as units with no rooms (`DRUM_CUTAWAY_UNITS`) |
| `torus` | `settlements/torus/dist/torus.html` (`?interiors=1`) | as `drum` (`TORUS_CUTAWAY_UNITS`); the arcology from its plan (`TORUS_STAGE4.arcology`): a room per walkable slab, linked by shared edges and stairs, the plan's pieces on the slab under them, a unit per level (`arc_L1`..`arc_L5`) |
| `vassal-palace` | `settlements/iziz/dist/iziz-vernacular.html`, `kits/pylon/dist/pylon.html`, `kits/talia/dist/talia.html`, `kits/marr/dist/marr-kit.html` | the governor's palaces (`*_governor_palace`) as each page furnishes them; the walls are every mesh but furniture, door leaves (`KIT.meshes['vDoorLeaf.*']`, unnamed instanced items: each kit mesh is named by its item) and glow cards |
| `strongwall` | `settlements/strongwall/dist/strongwall.html` (`--index-per-unit`) | the fort's set (`xanadu-fort`; interiors on by default) |
| `opal-ford` | `settlements/opal-ford/dist/opal-ford.html` | `OF_IX.lots` (every type built and placed), as `azure-dream` |
| `qiblai-city` | `settlements/qiblai/dist/qiblai.html` (`--index-per-unit`) | `QC_LIX.lots` (every type built and placed) and the walk-in rooms of `QC_IX.buildAll()` |
| `jimjam` | `settlements/jimjam/dist/jimjam.html` (`--index-per-unit`) | the palace's, temples' and landmarks' rooms from `furnishRoom` (90-jj-interiors), the storeys joined by core/walk's stairs; generic walls |
| `dalab` | `settlements/dalab/dist/dalab-set.html` | the sets core/furnish places (`DAF.interior`); generic walls |
| `highlands` | `kits/highlands/dist/highlands.html` (`?interiors=1`) | the sets core/furnish places (`HLF.interior`: the fortress, the hall and the rest); generic walls |
| `forbidden-city` | `kits/forbidden-city/dist/forbidden-city.html` | `FC.asbuilt()`: `FC.rooms`' records (every storey of every star and range, the stairs as links, a `roof` record under every ring roof, crown and hipped roof); `FC.asbuiltPrepare()` furnishes every room and draws every storey's shells whole with the roofs on; the walls: the style groups (door leaves left out) and the rooms' own |

### Other pages

| adapter | page | rooms from |
|---|---|---|
| `iziz-palace` | `settlements/iziz/dist/iziz-palace.html` | `IZPAL_SITE.L.buildings[].storeys[].spaces`, each space's cell rects (`s.rects`); pieces from `core/tags` |
| `voth` | `settlements/voth/dist/voth-city.html` | `VC.INT.cantons` (every canton's rooms, halls and tunnels, each storey furnished and drawn by the trigger) |
| `strongbow` | `kits/ancients/dist/strongbow-today.html` | `sbRoomsPlan()` (13,800 rooms, no furniture); the trigger builds every bucket of `strongbow:rooms` and pins it shown |
| `ancients` | `kits/ancients/dist/arckibuz.html`, `theodiga-today.html`, `arcodiga.html`, `stonebow.html` (`--index-per-unit`) | `AIK.sites[].plan` (and on Theodiga, the town's quarters: `S.town.buildings`, drawn by the trigger without their furniture) |
| `cascade` | `kits/cascade/dist/cascade.html` | `AV.IX.recordsByState[site].byDeck` (every deck drawn by the trigger) |
| `hill` | `kits/ancients/dist/hill.html` (`--index-per-unit`) | `HILL_ROOMS[d]` (targets/hill 8ay0 `HILLROOMS.plan`, both sites at `HILL_SITE[d]`): the rooms behind the dwelling fronts as turned sectors, each bay's inner street a room, the facade door the way out; pieces from the drawing's probe points (`userData.probePoints` of `Stair rooms (walls)`), set on the deck (`HILLROOMS.floorY`). Its "shell inside" is mostly the deck crossing the room's flat band (the deck droops a metre and more across a deep room) |
| `arcoforte` | `kits/arcoforte/dist/arcoforte.html` | `ARCOFORTE_HOST.built.units[].storeys[].rooms` (kits/ancients-interiors plates); the trigger opens every cutaway unit at its top storey so every storey's partitions (`af:storey:*`, probeSkip on the page) are drawn and read; pieces from `furnishRoom` |

Dilihan (`settlements/dilihan`) keeps no room records: its landmarks (the governor's palace, `buildDlGovPalace`) are drawn
whole and furnished by KFURN pieces with no rooms, so it has nothing for this tool to read until it plans rooms.

The Ancients-kit pages load the texture packs `kits/ancients/dist/ancients.tex.*.js` beside them: in a skip-smudge checkout
pull them first (`git lfs pull --include="kits/ancients/dist/ancients.tex.*.js"`), or the page reports `Unexpected
identifier 'https'` (the LFS pointer read as a script) and draws untextured. Arcbeam and Theodiga's first page
(`theodiga.html`) keep no room records, so the tool has nothing to read on them.

## Recipes: blocked doors (the Arckibuz session, 2026-12-07)

- **Count blocked doors without the GPU.** `python tools/asbuilt/asbuilt.py kits/ancients/dist/arckibuz.html --adapter ancients
  --no-snap --out <scratch>` runs on the CPU renderer (about 8 min for Arckibuz's 18 units) and leaves the lane queue free. Then
  grep FINDINGS.md for `is not cut in the drawn wall` and group by sheet.
- **Read the cause from the offset to the door line.** About -0.06 m from the record's door line: the wall itself is uncut. 0.4 to
  0.6 m: something stands in front of the door (debris, dressing).
- **Find what stands in a door.** Load the page through `harness.open_page` and, for the room's `doors[].at`, list `KIT.items[*]`
  (name, `p`, `s`) within 3 m. The culprit (`rubble`, `shantyBox`, `waterButt`) is named directly; no screenshot needed.
- **A grid plate's bay doors live on the room (`R.doors`), not on a partition (`st.walls[].door`).** A check that collects
  doorways from walls alone misses them (`AI.gridPlate`).

## Recipes and known gaps (sweep 2026-12-08: `SWEEP-2026-12-08.md`)

- **Publish a builder's check on a plain load.** The harness asserts `planned-<check>` only when the default verify run sees
  the hook, so a `KBUILDCHECK` set only behind `?interiors=1` is never asserted. Torus's `slabs-drawn` (8bf, `SLAB_TOL = 0.1`),
  Strongbow's `floor-undersides` (8ax4), post-apoc's `storey-y` (`lgStoreyCheck`, 42-lg-dwell) and Marr's `storey-y` (69n) were
  confirmed on a plain load. An expected failure in `checks_expected.json` may only fall; drop the entry at 0.
- **A probe's query needs its leading `?`.** `verify.py` adds it, but `harness.verify_page(query=...)` takes the string as
  given: `'interiors=1'` timed out twice with "ready False" (about 70 minutes of the arc lane).
- **Query the loaded page instead of guessing from the findings.** One scratch script that loads the page through the lane lock,
  runs a JS function and returns JSON plus named camera shots answered every "what is that stone" question of Voth's round in one
  page load (4.5 to 5 minutes). Print summaries, never whole dumps. (A `--query file.js` mode would save each fix session writing
  its own: a follow-up.)
- **Tally a rerun against the committed `findings.json` by kind/sub and per unit** before reading any single finding: the counts
  show at once whether a fix moved what it should and nothing else. (A `--diff <old findings.json>` flag: a follow-up.)
- **Read a "doorless room" finding as an adapter question first.** Voth's Ancestry had 53 rooms with no door: gallery copies of
  a hall record (one rect, two records) and the tombs opening onto them. The adapter now reads them as one record (on
  `claude/voth-asbuilt-fixes`).
- **"overlap" from a double-height record under gallery records**: split the tall record into a well and aisles rather than
  lowering it (the vassal palaces).
- **Which pieces a room got**: load the page with `adapters/xanadu.init.js` as the init script and read
  `window.__ASB_ROOMS[].pieces[].key`; the sheets and `findings.json` don't name pieces.
- **Settle "shell inside" with triangle dumps**: patch a scratch copy of `probe.js` to print 3 triangles per finding and to split
  the area on the room's edge from the area inside it; make the final run with the unmodified tool.
- **A step in a chained script can exit 1 with no output** (the as-built step did, straight after verify released the lane; the
  rerun passed). Check each step's log length and the output files' timestamps, not the chain's last exit code: a previous
  cycle's `findings.json` is easy to read as this one's.
- **Commit only the three text files** (`REVIEW.md`, `FINDINGS.md`, `findings.json`); `**/asbuilt/**` is ignored otherwise, and
  branches whose history holds the renders (`claude/longsong-drum-fill`, `claude/longsong-asbuilt`) are not merged whole.
- **Open: "shell inside" on rotated rooms.** The 0.3 m inset is applied to the room's bbox, not its polygon, so a room's own
  partitions on its edges count as outer architecture on any room that is not axis-aligned (772 findings on Theodiga's arc
  gallery); the `ancients` adapter also classes the interiors pass's partitions (`aiPartW`, kits/ancients-interiors 8zz) as arch.
  Inset by polygon distance, or class partitions as shell. Check Hub, Ring, Crescent, Drum and Torus readings with this in mind.
- **Open: the `ancients` adapter has no stair links**, so every upper storey reads "cut off" (Theodiga: 1,556 on the dam, 2,189
  in the town); Strongbow's 13,450 reach findings are likely missing adapter links too.
- **Open: an untagged mesh shows as `?`** (Torus's catwalks: "drawn floor 112, record 111" from an unnamed mesh about 1 m up): it
  can't be traced to its builder until the builder names it.

## Recipes: rooms nobody can reach (the towns session, 2026-12-08)

- **Almost every room cut off, and `KDOORCUT` empty or missing: the cutter is not on the page.** Highlands' kit sheet (19 of 829
  rooms reached) never took the Vernacular's hollow walls (`69e`, `69e6`: `khl.HOLLOW` in its `build.py`); Opal Ford's town
  (176 of 178 once fixed) placed the Qiblai kit's clones without `qnIxCut`; Jimjam's city page never called `jjCarveOpenings`
  before its bake (the kit page does). Before reading single doors, check on the page that the builder's cutter ran at all:
  `KDOORCUT` (keys and counts), `JJ_OPENINGS.length` left over after the bake, or grep the built page for the cutter's call.
  Where else: any page that bakes a kit's pieces itself (a city target, a sheet with its own `build.py` list) rather than
  through the kit's own scene fragment.
- **Almost nothing read at all (rooms "unbuilt", no walls near a door): the page hides its chunks.** Opal Ford's (and Qiblai's
  city's) chunk groups are `visible=false` away from the camera; the probe skipped them. Set `indexHidden:true` in the adapter
  (`xanadu.base.js` passes it through) so the index reads hidden meshes. Where else: every page on Xanadu's chunk groups
  that streams by distance.
- **A sheet's own verify can call the interiors' unlocked leaves a fault.** `kits/iziz-vernacular/sheet_verify.py --interiors`
  loads the sheet with `?interiors=1`, where a hollow def's leaves are unlocked by design (69e6).
- **A drawn floor over the record's floor sinks every piece into the slab** ("floor" and "over a void" together). Read the
  drawn floor from the findings (`yf`) and set the record's storey to it; where the drawing is the builder's (a Vernacular
  block's foot), a build check (`KBUILDCHECK['storey-y']`) catches it at build time: Dalab's `89y` hooks `vnHollowFlush`.
