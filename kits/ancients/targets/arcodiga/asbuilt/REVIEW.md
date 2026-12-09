# Arcodiga (the dam arcology and its refurbished centrepiece), as built: review (2026-12-07)

`tools/asbuilt` (adapter `ancients`, `--index-per-unit`) on `kits/ancients/dist/arcodiga.html` (origin/main dfee8f43c): every
interiors site the page plans (`AIK.sites[].plan`, 8zz-interiors.js and the target's 8zz3-arcodiga-host.js), three sites of six
blocks each (`arcodiga.<site>.<block>`: works, wing, ribs, spine, crest, dormant). Site 1 is a ruin (partitions broken, rooms
unfurnished); sites 0 and 3 are intact. `FINDINGS.md` lists every finding; `<unit>/NN-y<level>.png` are the sheets (505, not
committed: 117 MB). Nothing in the build was changed.

The run: page ready in 13 s, no page errors; 18 units, 3,319 rooms; 67,135 triangles indexed per unit; 13,066 findings.

## 0. The plan has no way in to most of its rooms (3,280 of 3,319 "cut off"): real, in the plan

The plates (`kits/ancients-interiors` 35-ai-plates.js) keep no stair record between storeys; a bar plate ends in a `core`
room (the stair and service core). The first run linked no core to the next and read 3,280 rooms cut off in 439 groups. The
rerun (adapter `ancients.js` `coreLinks`: each core linked to the nearest core over it, within 15 m and overlapping) joined
some of those groups (439 to 400) but reached **not one more room**: 39 of 3,319, from 39 entrances. Where cores stack, the
stack never reaches a storey with a street door; most cores stand over nothing (the wing's, the ribs', the works' storeys
move or change shape level by level). The groups are mostly single storeys (14 rooms: 546; 20: 260; 108: 216).

So the plan, as kits/interiors' life navigation (47-life.js `IX.life.nav({rooms, plans, stairs})`) would walk it, has no route
from the street to 99% of the rooms. Same as Stonebow (`kits/ancients/targets/stonebow/asbuilt/REVIEW.md` section 1). The plan
should carry its stairs (`B.stairs[].rooms` [lower, upper]) or stack its cores; one change in the plates (35-ai-plates.js) or
in the targets' plan fragments mends both. Not checked: whether the kit draws stairs or lifts the plan leaves out.

## 1. In the ruin, a broken partition's stub closes its doorway (259 "not opened"): real, the same fault as Arckibuz

259 of the 266 uncut doorways are in site 1 (`arcodiga.1.*`: works 73, ribs 49, wing 45, spine 37, crest 36, dormant 19), each
0.06 m from the record's door line: a door to the corridor (`>corr`) on every plate. This is Arckibuz's section 1
(`kits/ancients/targets/arckibuz/asbuilt/REVIEW.md`), from the shared ruin pass: 8zz-interiors.js `interiorPass` draws a
broken partition as a stub with `door: null`, so the stub runs across its doorway. One fix in 8zz-interiors.js mends both
arcologies (and Theodiga, Stonebow, whatever else draws its ruins there). The other 7 are in site 3's dormant block.

## 2. Ways out that meet a wall or land in unclaimed space (7 "into a wall", 18 "onto unclaimed")

- The spine's officers' hall (`adg.spine.officers.s0.hall>out`, every site) and the crest's lounge (`adg.crest.lounge.s0.hall
  >out`) run into mesh 0.4 to 0.5 m beyond their wall; one works room (`adg.works.indw.s1.r23>corr`) 0.33 m.
- Nine halls' street doors (the spine's council and gallery halls, the VTOL bridge, the ribs' prow messes) come out in
  enclosed space no room claims, 4.6 to 14.6 m above the floor under it: the door opens onto the block's interior volume,
  not onto a deck or the street. Either the hall's "out" is a door to a space the plan never recorded, or it opens onto a
  drop.

## 3. The interior storeys and the kit's floors disagree (2,224 "taller", 1,357 "shell inside", 78 "shorter")

- The kit's outer architecture stands inside 1,357 rooms, nearly all a floor plate 0.7 m under the record's top (the wing's
  hub at y 180.9 inside rooms 177 to 181.6), in every block: the kit's storey pitch and the plate's storey height disagree,
  as on Arckibuz (its section 3) but here the slab cuts through the room instead of over it.
- 2,224 rooms see their first ceiling far above their top: 320 by about 5 m, the rest by 17 to 52 m (median 31 m). In the
  wing's hub the upper storey (`.s1`, floor 181.2) has nothing drawn over it until 216: the plan stacks storeys inside a
  volume the kit draws as one tall space, the upper storeys' floors not drawn (or drawn as the slab of section 3, under
  the storey instead of at it).
- 16 rooms of the ribs (`adg.ribs.prow*.y116.s0.r*`) have nothing drawn over them within 80 m.
- 78 rooms (the spine's public rooms, the crest) have a ceiling 0.52 m under the record's top. Harmless for walking.
- Two floors stand 0.65 and 0.72 m over the record (`adg.ribs.ribw1.y124.s0.corr`, `adg.works.indw.s0.r21`): a step up at the
  door.

Decide which is right, the plate's storeys or the kit's floors, and make the other follow; then rerun.

## 4. Site 3's baths are empty (52 "unfurnished")

Every bath in site 3 (the ribs 28, the crest 16, the wing 8), about 50 m² each, holds no piece; site 0's baths are furnished.
Site 3's culture socket has no bath recipe or no pieces for it (8zz3-arcodiga-host.js's `AI.furnishPlan` wrapper picks the
socket per site).

## 5. Unclaimed volume (5,766 "enclosed")

Mostly the dormant blocks (about 740 a site) and the ribs: enclosed space no plan room claims, as on Arckibuz. The spine's
centre (x -2620 to -2580) holds 640 to 880 m² pockets 30 to 40 m tall with no room: check against the plan whether these
are the dam's solid mass (expected) or halls the plan forgot.
