# The Sanctum's interior: the build log

How the scene was made, in order, with what it cost and what each step taught. The method drawn from it, freed of this building, is
the skill `.claude/skills/grand-interiors`; the plan is `PLAN.md`; how to run and test it is `README.md`.

## 1. In order (2026-12-23, one session, one container: 4 cores, no GPU)

| Hours in | What | What it taught |
|---|---|---|
| 0 to 0.5 | Read the source plan, the exterior's geometry, the lore, the nearest finished interiors. Audited the plan by arithmetic | the plan's two loveliest rooms could not both exist (17 findings, `PLAN.md` 2). Half an hour here saved the Forum from being built on a floor that shuts its own light |
| 0.5 to 1.2 | The renderer in a container; materials; the mason's kit; the plan as data with its own audit | SDFGI is nearly black indoors and LightmapGI cannot be called: VoxelGI from plain stand-ins, cached by a hash, is the way |
| 1.2 to 2.7 | Two zones to the end (the Hall of Petitions, the Undercroft), then five more; the residents on `KMover` and the shared town modules | a zone takes 25 to 40 minutes once the kit exists: 300 to 600 lines, three to five rounds of pictures |
| 2.7 to 4.4 | The other eight zones; sounds; the way joined up; the flood test | the flood test found 23 faults in a building that looked finished: ways 2 m wide in the plan and 0.6 m wide in fact, a lift that stood 1.2 m off its door |
| 4.4 to 5.4 | One unbroken walk with real keys; the drawings; the residents give way | after ten minutes the residents are elsewhere, and two of them had the visitor by the elbows |
| 5.4 on | 64 views to a fresh agent; the second draft | section 5 |

## 2. What it weighs

| | |
|---|---|
| Whole building, every zone built | 3.07 M triangles, 13,601 parts, 3,639 colliders, 374 residents |
| Shown at once | the zone one is in and the ones it `sees`: 2 to 5 of 16 |
| Time to build | 13 to 16 s on this CPU; a zone's bake 1 to 4 s, once |
| A picture, software-rendered | 40 to 60 s to start, then 10 to 60 s a view at 1280 x 720 |
| Script | about 14,000 lines, of which 2,900 (the kit, the zone, the bake, the walk audit) know nothing of the Sanctum |

**Never measured: a frame's time on a GPU.** The likeliest costs, in the order to look: the volumetric fog's froxels on the Forum,
shadowed area lights (the petitions' hall has two), 130 residents within sight on the Forum, SSR on black floors.

## 3. Decisions, and why

- **One continuous way, not a set of rooms.** The source plan has seven grammars; fifteen zones show one worked example of each, in
  the order a petitioner would never be allowed to see them. The building is understood by crossing it.
- **Compress and release** sets every height. The way's row, in metres: sky, 24, 29.5, 13, 25, 5 behind the screen, 14, 5, 26, 7, 90,
  10, 30 with 210 more above it, 4, 12, 28, 9, 14, 6, 10, 28, 15, 8, 4.6, 5.4, sky.
- **The light idea of each room was written before its walls**, one line each (`PLAN.md` 3). Where a room was reworked it was nearly
  always because its light had two ideas.
- **The kit draws masonry, not boxes.** An opening knows its orders and its reveal; a pier has a stepped plan. It is why a plain
  wall here has something at every height, and it is quick: the Hall of Petitions is 490 lines with its near side.
- **A render layer a zone.** The first attempt at joining two zones had lamps of one on the walls of the other. Layers end that for
  lamps and for the shadows they take.
- **Residents before dressing.** Desks face the way clerks walk because the walk graph existed first.
- **Sound is synthesised**, because the repo's rule is that no clip enters until a cue names it, and none was chosen here.
- **No character pieces in a container** (they are git-ignored), so residents near by are robed figures of our own, cut in cloth
  with folds; where the pieces are installed the same people wear them, through the shared pool.

## 4. Proposed, not canon

The Sunfall, the Descents, the Trunk's car, the two-axis suite, the Chamber as lift, the mask that lets one out, the wall of tallies
and the coin's name ("tally"), the Stillness at noon and at six, the names of residents' offices, every number in `PLAN.md`. The
owner rules on them (`PLAN.md` 6).
