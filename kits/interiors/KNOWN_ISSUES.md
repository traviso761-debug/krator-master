# kits/interiors — known issues

- [ ] **`verify.py --sets --assert` fails 24 assertions on origin/main's sets** (checked 2026-12-10 by the towns session with and
      without its Dalab change: the same list). `dalab_shops`: its upper storey has no stair or ladder (no room for one), so the store
      cannot be reached from the street (4). Residences short of containers: `dalab_giant_hall` (4 units: 3 food, 2 item),
      `dalab_giant_household` (2 units: no food), `br_bldg_rock_room_front` and its twin (no food) (5). Heights:
      `khaayken_court_hanging` in `yt_chief_hall` and `khaayken_court_mask_board` in `yt_urasa` taller than the room (3). The run
      also stalls after its checks (the watchdog kills it at 25 min): read the log, not the exit code.

`verify.py --assert` passes on the demo, and `verify.py --sets --assert` on the building sets (978 rooms in 282
items of five sets, every residence holding a bed, a food container and an item container per household).
The demo: (37 rooms: 21 single rooms and 16 in 4 planned buildings, about 200
pieces a seed, 16 walkers; seeds 0–2, and seeds 0–7 with `--seeds 8`) with nothing deferred.
What follows is what the checks do not cover, or what the kit does not do yet.

## Open
- [ ] **42 build commands are stale until the joint all-builds rebuild** (2026-11-11, branch `claude/tungang-furniture-4a00dd`).
  The Tungang holds' pieces (`krator-master-furniture-tungang.js`), the culture-scoped `FAMILY_SPLITS` in
  `core/catalog/krator-furniture-core.js`, the `tg*` texture rows in `materials.json` and the new set `kits/interiors/sets/tungang.js`
  reach 44 build commands (`tools/reach.py`). Only kits/catalog and kits/interiors were rebuilt, verified on the GPU and given
  PORT-BASELINE rows. The coordinating session's ruling: the other builds, and their baseline rows, are rebuilt ONCE, after this branch
  and the Fellgang branch (`claude/tungang-fellgang-kits-a56ece`) merge, which is after Integration 2. Until then these pages are behind
  their sources (check_stale lists them):
  - settlements: dhelv, girder (build.py and build_hero.py), highlands (with roketstad), isle-demo (build.py and --accept), iziz, locus,
    longsong, mavs-refuge, mungo, noahs-regret, pinnacle-rock, screamers, span, verge, voth;
  - kits: ancients, ancients-interiors, ash-nomads, beast-riders, desert-nomads, eternian, islanders, lizardmen, mechs, metropolis,
    motor-vehicles, post-apoc, pylon, resources, scyvoi, talia, tungang (it also lists `core/furnish/`), yeti, zeijani;
  - biomes: ancientsvalley, catch (and its stations fan, lake, oasis); openworld/isle-demo.
  Nothing else changes for a culture other than `tungang`: the new splits name their culture, and no page but the interiors sets sheet
  lists `core/furnish/scale/54-core-furnish-scale.js`.
- [x] **A fixture with a short or missing front clearance voided its room (found 2026-11-11 by the Qiblai kit session).** A fixture
  is reachable unless it says `reach: false`, and the placer kept its use zone reachable; that zone was the declared
  `clearance.front` alone. At 0.2 m it lay inside the fixture's own footprint as the grid stamps it (grown by the agent), with no
  front clearance there was no zone at all, so no cell reached it and every floor piece failed the walk check: a shrine's altar
  or a hall's table came out `no-fit`. The audit (`48-audit.js`) and the life layer already gave a fixture the usable piece's
  0.45 m (`MIN_USE`); the placer now does too (`src/45-placer.js`), and a reachable fixture whose front has no walkable cell, or
  none the first door reaches, even in the empty room, is left out of the walk check and listed in `report.blockedFixtures`
  (not `report.missing`, which Longsong's and Voth's hosts count as failures: a cushion drawn up to its desk is not one). Builds
  whose hosts write fixtures without `reach: false` (Voth's palace rooms, `56-vc-interiors-host.js`; Longsong's columns and laid-out
  pieces, `57a-ls-interiors.js`) furnish rooms that had taken no floor piece. `tests/test-fixtures.js` (run by `verify.py
  --assert`) holds the case. **Not yet on the fix:** Dhelv, Girder (and its hero page), Locus (its kit sheets too), Mungo, Verge,
  Roketstad and Pinnacle Rock keep their committed pages: rebuilt on 2026-11-11 they took other sources main had moved on since
  (the biome core: `bk is not defined` in `BIO.geo.stemClump`, `BIO.animMat`, `BIO.fung`, the attach audit; `KratorSky`,
  `wkSupport`) and failed their verifies for those reasons, not this one. Rebuild them once those are fixed.
- [x] **`verify.py dist/interiors-sets.html --assert` and `dist/interiors-walk.html --assert` threw in the snapshot (2026-11-09).**
  Both ran the demo's checks: the demo's snapshot reads `window._interiors.walkers`, which neither page has (the sets sheet needs
  `--sets`; the walk mockup had no verify, only `tools/walkshots.py`). `verify.py` now takes the mode from the page's name
  (`interiors-sets*` runs as `--sets`; `interiors-walk*` gets its own check: coverage, `IX.audit` on every room, `IX.auditBuilding`
  on every building, and seed 0 hashing the same after seed 1, through the page's new `reseed`). Nothing in the kit's output was wrong.
- [ ] **A living room's food slot can be filled by a surface piece, which the residence rule does not count (2026-11-09).** With
  `--sets --assert` at the default three seeds, seed 2 fails one residence: `beast-rider.br_bldg_girder_dwelling` (at x 138, z -984 on
  the full sheet; alone, `?set=beast-rider`, it passes, the 0.2 m grid falling differently) places `br_h_stall_goods` (stack, role
  store) on its low table as the `food` need, and `IX.sets.auditResidence` skips surface pieces. The fix is `anchors: ['floor', 'wall']`
  on the food require of `cottage`, `living` and `kitchen` in `src/30-programs.js` (as sets/zeijani.js's `cell` has it), but that
  fragment reaches Dhelv, Girder (both pages), Highlands, Roketstad and the isle demo (`tools/reach.py`): it waits for a pass that
  rebuilds them. **Source done 2026-11-09** (`src/30-programs.js`); checked 2026-11-10 on a spot rebuild (not committed): seed 2
  passes the dwelling, the residence failures left at the three seeds are `kits/tents`' (a separate WIP set). The pages wait for
  the all-builds rebuild (TODO.md).
- [x] **Ladders and low plinths the walk could not climb (the stairs pass, 2026-11-03).** `IX.walk.register` wrote a ladder as one strip
  (about 2.7 m of rise a metre): core/walk's reach (0.45 m steps on 0.4 m cells, the reachability audit's) never got up one, so every
  storey a planner served with a ladder was unreached; it is rung floors 0.4 m apart now (`rungs()`, a flight steeper than 1.1 too).
  And a raised base got no entry flight within `step` 0.5 m of the ground, more than the 0.45 m the reach steps: the default is 0.45.
  `tests/test-walk.js` adds a reach check of every planned climb (246, 26 ladders: the 26 failed before). On the sets alone, each
  item on flat ground, `KWALK.reach` from outside its street doors: Highlands 388 -> 476 of 620 floors, Zeijani 138 -> 145 of 207,
  Eternian 119 -> 157 of 192, Locus 23 of 25 either way.
- [ ] **What is left unreached on the sets (same measure).** Most single misses are slivers of an upper floor cut by its stairwell
  (`minusHoles`: a 0.1 to 1.7 m2 strip between the well and a wall, too narrow for a walker), not rooms. The rest: explicit rooms
  over the ground with no stair or ladder declared (the Highlands container stacks' and radome tower's upper units, the kontor's and
  the tank house's upper rooms, the windmill's buck), bodies above `maxRise` (the market hall's council floor, the temple's
  sanctum: elevated, routed by the host), and Zeijani's carved galleries and estates, whose floors are the cavern's (`skipRoom`).
  A set item can give an explicit room a ladder or stair of its own; the planner only serves its planned bodies.
- [ ] **Building sets: geometry that precludes or bends rooms.** `sets/GEOMETRY.md` lists, for the kits' author,
  the buildings skipped because their geometry has no room (a drum with no floor, a solid trunk, cabins with no
  door) and the rooms planned on an assumption the builder does not draw (an assumed door, a floor laid in a
  lying tank, a stair the builder omits). Nothing in the kits was changed.
- [ ] **Building sets: fallbacks.** No set reports `none-in-catalog`, but poor rooms of every culture furnish
  largely from `generic` (the wealth band puts the poor sets first), `eastabyss` common is thin for homes
  (beds, chests, hearths fall back), and no Highland culture had an altar until the trade altar. The sets sheet
  prints every fallback per room (`verify.py --sets --assert --verbose`).
- [ ] **Building sets: the planner's limits show.** A storey cut never lands within about 1 m of a street door,
  so a centred door on a short front forbids splitting it; a straight stair blocks every cut across a narrow
  front (shop-row units are one room a storey); a straight flight needs about 6 m of wall. The set files work
  round these (two-kind ground floors, one body per storey with its own door) and say so in each `note`.
- [ ] **The walk mockup is a mockup.** `dist/interiors-walk.html` shows 14 buildings in their real geometry,
  cut out of each kit's page as flat-coloured triangles (`tools/export_shells.py`: textures dropped; exact float
  positions and each material's own sidedness, so nothing fights in depth). The real buildings draw no
  partitions or stairs, so the planner's are overlaid; a cut box per planned door and per flight opens the real
  shell there (its shader discards what lies inside: the kit's door panel and solid wall, the floor over a
  stair), so the opening shows the room but its jambs are hollow; a raised doorway (a stilt house, a deck) lifts the walker to its floor from the
  ground in front of it; collision is the rooms' walk grids, the door passages and the footprints, not the real
  geometry (porches, posts and outside stairs are walked through). Re-export after a kit changes a building.

- [ ] **The catalog is thin indoors, so many rooms run on fallbacks.** At seed 0, 10 required pieces
  come from another culture and 14 of 37 rooms are `thin` (fewer than 3 own-culture pieces for
  their kind): no hearth and no tavern furniture for Voth (the inn's kitchen and store borrow
  from salvage and Yuni), no workstation, study or bedroom set for the Ancients, an altar but
  nothing else for shrines. Yuni's own interior pieces (`64-interiors.js` "NEW PIECES") close
  most Yuni gaps once harvested. That is catalog work (kits/catalog), not placer work.
- [ ] **Surface pieces depend on the catalog.** The placer's surface path is ON in the demo: every
  room kind's programme ends with an optional `{ anchor: 'surface', max: 2 }` group, filtered by
  anchor, not by key, so whatever surface pieces the catalog has go on tables, counters, shelves
  and desks (37 pieces of 7 keys at seed 0 with the catalog as it stands). Which pieces, and how
  many, is up to the catalog; `tests/core_test.js` also covers the path with a fake catalog.
- [ ] **The planner cuts straight.** `planBuilding` splits each storey with cuts parallel to the
  building frame's axes (the street door's wall and its normal): rooms are rectangles, or Ls
  where the footprint is one; a footprint with slanted walls gets slanted rooms only along those
  walls. No corridors (rooms open into each other: one door per cut), no round bodies (Yuni's
  huts and domes), no setbacks unless a storey is given its own `poly`. A stair is a straight
  flight against an exterior wall with landings in line at both ends (about 6 m of wall for a
  3 m storey), else a ladder; when neither fits, the storey above is unreachable and the plan
  says so (`report.warnings`, failed by `auditBuilding`). When no cut fits, a storey gets fewer
  rooms than its programme (`report.dropped`).
- [ ] **The demo furnishes seven cultures.** The catalog now carries 24 (the interiors furniture pass:
  `kits/catalog/README.md` "Furniture by culture"), with a wealth band per piece (`tier`, `wealth`) that the
  placer honours: a room tries its culture's in-band pieces, then its other tiers, then the chain in
  `IX.CULTURE_FAMILY` (which ends in the generic poor sets). The demo rooms do not yet show a poor room
  falling back to `generic`, a court room with a tapestry, or any of the new cultures; add rooms to
  `70-demo.js` when those sets are placed in a world. `art` is a wall type with no walk-up access.
- [ ] **Walkers do not see each other.** Each walker's route is planned alone on the room grids, so
  two walkers can pass through each other or share a seat; doors stand open (the leaves are
  drawn at 75 degrees) and nobody opens them; a seated walker is a figure lowered onto the seat,
  a walker at a bed stands beside it. A stair is walked as a straight line from its foot to its
  top. Timing is deterministic (a pose is a pure function of t), so a host can add avoidance or
  scheduling on top without changing the routes.
- [ ] **The light pool lights rooms, not lamps.** With the catalog's lights stripped (the default),
  the demo moves a fixed pool of 6 point lights to the room centroids nearest the orbit target,
  every 15 frames, brighter where the room has lamps; the rooms beyond the pool have sun and
  ambient light only. The lamps' own positions are in the plans as data (`plan.lights`) for a
  host with a better scheme (light probes, baked light, a per-room budget).
- [ ] **Backtracking is exercised by the tests, not by the demo.** Every demo room furnishes in one
  greedy run (runs = rooms in the verify report); the bounded search is proven on a tight room in
  `tests/core_test.js` (greedy and three reorders leave it a piece short; the search fits it).
  The search refuses a piece's slot and everything within 0.6 m of it, at most 48 runs: a room
  that needs a piece moved less than 0.6 m, or more than 3 discrepancies, still reports `no-fit`.
- [ ] **`src/46-planner.js` is over 30 KB**: read it by section (its header lists the steps).

## By design

- **A seat may stand in its table's clearance.** That is what the zone is for; the placer and the
  audit both except a seat from the clearance of the table or desk it is drawn up to (`host`), and
  nothing else.
- **Windows** keep clear only what is taller than the sill (a 0.35 m deep band); a low chest may
  sit under a window, a shelf may not.
- **In the `cut` mode partitions drop to stubs** with the camera-facing exterior walls of the
  storey on show, so a planned building reads as a floor plan; the storeys below it stay whole.

## Limits of the checks

- **On a machine with little free memory (2026-10-06, 15 GB RAM, under 2 GB free)** the whole `--sets` run dies with a Python
  `MemoryError`; run it a set at a time: `verify.py dist/interiors-sets.html --sets --assert --seeds 1 --query "set=<name>"`.
  Iziz, Locus, Reed Lake, Yuni and Yuni town then pass. Abyss, Beast Rider, Highlands and post-apoc report a SwiftShader shader
  error with empty logs (`0 35715 false`): the page builds every building at once (Highlands: 742 rooms, 158 249 draw calls,
  14 M triangles) and the software renderer drops a compile; no program is left failed, and the page before the 2026-10-06
  catalog texture split fails the same way with identical counts. Judge those sets on a GPU (the in-app browser) instead.
  Highlands also has one real `residence` failure, the same before and after: `hl_rep_gasholder` holds 4 food containers for 5 units.
- **Measured-inside** takes every built vertex into the piece's own frame and tests the four corners
  of that box, shrunk by max(6 cm, 4 %), the catalog's own declared-size tolerance plus a
  centimetre. Within that a piece's real geometry may graze a wall.
- **Declared footprints** drive overlap, door and clearance checks. The catalog verifies that every
  piece fits its declared box (kits/catalog `verify.py`), so declared overlap-free means built
  overlap-free within that tolerance.
- **A door's swing zone** is a polygon that circumscribes the leaf's quarter disc (6 segments,
  radius leaf + 5 cm, pushed out by under 1 %), plus a 0.45 m threshold band: a piece may stand
  just outside the arc, nowhere inside it.
- **Reach** uses the kit's own grid code on a fresh grid built from the plan's data. It is an
  independent re-run, not an independent implementation. The ways into a room are its doors and
  the landings of its stair fixtures; every one must reach every other and every usable piece.
- **Walkers** are checked on their own routes: each walk segment is sampled every third of a cell
  on the room's grid, the door thresholds and stair flights between rooms are not (they are the
  links the planner made). The building's grid reach (`reach-grid`) routes from the first street
  door into every room.
- **Lights**: the budget check counts the point lights in the scene; with `?lights=keep` it checks
  instead that the real lights equal the lights the plans carry as data (53 at seed 0).
- **Seeds**: `--assert` audits seeds 0–2 (`--seeds N` for more); room seeds are hashes of room ids,
  so renaming a room re-furnishes it. Planned buildings do not depend on the furnishing seed.
- [x] **Things floated on tables, shelves and jars** (Dhelv, review 3: a jug and cups over the map table, a basket over a
      barrel, a bowl on a bottle). A host's surface was its declared height, often its tallest part (a table's 0.95 m over a
      0.82 m top). The adapters now measure a host's top on what is drawn (`IX.measureTop`, `catalog.top`: rays down on a 5 x 5
      grid, the commonest height; none when under a third meet it, a sack or a jar or an open vat) and pass the catalog's
      `surface: false`, which was never read; a host with no top hosts nothing. **Every build that furnishes with this kit places
      differently once rebuilt** (the surface pieces move onto the drawn tops or go elsewhere).
- [x] **Wall pieces stood on open sides** (Dhelv's cloisters: a rope rack in mid-air between the pillars). A room may name its
      open sides (`open: [[x, z], ...]`, a point on each): no piece stands or hangs on them.
- [x] **A cord of pennants was a 2.4 m fragment on a long wall.** A catalog piece marked `stretch` runs the free length of its
      wall (between its ends and its doors, up to 8 m, centred where the placer put it): the placement's `span`, which the builder draws to (`F.span`).
- [x] (2026-11-09) **The shell's leaves and glass were nobody's records.** `src/50-shell.js` registers each leaf it hangs in core/door
      where the page carries it (KDOOR '<room id>.d<n>', kind swing, style flat, standing open 75 degrees as hung; posed through
      `KDOORHOST.posed`), its panes KGLASS 'clear', and `IX.walk.room` (in the same fragment, plain records) puts a shell's floor
      and walls in core/walk gapped at its doors, so a sheet can run `KWALK.reach` (kits/ancients-interiors does;
      `tests/test-walk.js` checks two shells and a door between them, shut and open). A page with no core/door draws as before.
