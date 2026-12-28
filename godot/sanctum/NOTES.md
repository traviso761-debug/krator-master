# The Sanctum's interior: the build log

How the scene was made, in order, with what it cost and what each step taught. The method drawn from it, freed of this building, is
the skill `.claude/skills/grand-interiors`; the plan is `PLAN.md`; how to run and test it is `README.md`.

## 1. In order (2026-12-23, one session, one container: 4 cores, no GPU)

| Hours in | What | What it taught |
|---|---|---|
| 0 to 0.5 | Read the source plan, the exterior's geometry, the lore, the nearest finished interiors. Audited the plan by arithmetic | the plan's two loveliest rooms could not both exist (18 findings in the end, `PLAN.md` 2). Half an hour here saved the Forum from being built on a floor that shuts its own light |
| 0.5 to 1.2 | The renderer in a container; materials; the mason's kit; the plan as data with its own audit | SDFGI is nearly black indoors and LightmapGI cannot be called: VoxelGI from plain stand-ins, cached by a hash, is the way |
| 1.2 to 2.7 | Two zones to the end (the Hall of Petitions, the Undercroft), then five more; the residents on `KMover` and the shared town modules | a zone takes 25 to 40 minutes once the kit exists: 300 to 600 lines, three to five rounds of pictures |
| 2.7 to 4.4 | The other eight zones; sounds; the way joined up; the flood test | the flood test found 23 faults in a building that looked finished: ways 2 m wide in the plan and 0.6 m wide in fact, a lift that stood 1.2 m off its door |
| 4.4 to 5.4 | One unbroken walk with real keys; the drawings; the residents give way | after ten minutes the residents are elsewhere, and two of them had the visitor by the elbows |
| 5.4 to 6.4 | Sixty-five views, the drawings and a brief to a fresh agent | it ranked 56 findings, and layout stood above everything I had been polishing |
| 6.4 to 27 | The second draft: layout, then light, then dressing; then every fault the tools could find from every place one can stand | the building took five hours and its faults twenty. Nearly half of them no picture had shown (section 5) |
| 27 to 31 | A second fresh agent, without a word of the first report; one round of cures | 41 findings, eight of them on both lists: those are the building's habits, not accidents (section 6) |
| 31 to 39 | Nobody asked any more, only tools: noon and the sky let into the Forum; a shadow under whatever stands on its floor; a picture from every prompt; a test for what is drawn and cannot be seen | the worst spot of the building was one that no picture had ever been taken from, and four ceilings had had gold lines in their plaster since the first day |

## 2. What it weighs

| | First draft | Second, after both critics |
|---|---|---|
| Whole building, every zone built | 3.07 M triangles, 13,601 parts, 3,639 colliders, 374 residents | 6.20 M triangles, 19,119 parts, 6,487 colliders, 816 lamps, 467 residents |
| Shown at once | the zone one is in and the ones it `sees`: 2 to 5 of 16 | the same; behind a lock whose outer door is shut, none |
| Time to build | 13 to 16 s on this CPU; a zone's bake 1 to 4 s, once | the same |
| Everything at once, as anybody starts it (first start, textures as set by default) | | 100 s to `SANCTUM ready` on four cores without a graphics card, 80 of them images and materials; 9 GB in memory, textures included. The Hall, the Register and the Forum drawn from it are the pictures made with a few zones (1.1, 0.5 and 3.1 of 255 apart: people, a spark in a tube, leaves and water) |
| A picture, software-rendered | 40 to 60 s to start, then 10 to 60 s a view at 1280 x 720 | a minute more a view, for the reflections to be made and the fog to settle |
| Script | about 14,000 lines | 25,200 lines, with 2,200 of shaders, 3,200 of tools and 2,700 of tests; about 9,300 of all that (the kit, the zone, the parts, the bake, the audits, the tools) know nothing of the Sanctum |

The heaviest zone is the well (1.98 M triangles, 197 lamps, seven storeys of it in sight at once), then the roof (1.09 M, nearly all of it leaves).

**What a view asks for.** The heaviest of each zone's standard views: draw calls and million triangles, shadows included, when the lamps still drew their shadows anew in every
frame, and now (pitfalls.md, "Shadows redrawn"; `tools/shadow_cost.gd` says for any view which lamps are drawn anew, and why).

| Zone | Draw calls, then | now | M triangles, then | now |
|---|---|---|---|---|
| Gate | 3,046 | 1,875 | 6.2 | 3.9 |
| Hall of Petitions | 4,751 | 2,654 | 10.0 | 5.6 |
| Register | 4,539 | 1,690 | 7.4 | 3.1 |
| Undercroft | 1,163 | 733 | 1.4 | 0.7 |
| Throat | 1,553 | 418 | 1.3 | 0.7 |
| Roll | 1,840 | 2,693 | 2.6 | 7.3 |
| Well and Forum | 1,857 | 2,719 | 3.4 | 6.7 |
| Refuge | 2,267 | 2,912 | 2.9 | 7.9 |
| Gold House | 4,101 | 810 | 2.7 | 2.3 |
| suite, kept | 4,170 | 3,231 | 3.5 | 5.4 |
| suite, held | 4,170 | 1,986 | 3.5 | 1.6 |
| Ancestors' Gallery | 5,949 | 1,321 | 3.6 | 2.3 |
| Last Light | 7,875 | 1,220 | 5.8 | 1.9 |
| Long Quiet | 1,872 | 736 | 2.2 | 2.2 |
| roof | 2,456 | 3,344 | 5.5 | 10.9 |

Textures in memory, uncompressed as these pictures were made: 1.9 GB at the most; compressed (the default) a quarter of that. Shadow maps 256 MB (`sn_atlas`).

**Never measured: a frame's time on a GPU.** `tools/frame_time.gd` does it for all 67 standard views in one run and writes the table; it needs a machine with a card. The likeliest
costs, in the order to look: the volumetric fog's froxels on the Forum, shadowed area lights (the petitions' hall has two), 130 residents within sight on the Forum, SSR on
black floors.

## 3. Decisions, and why

- **One continuous way, not a set of rooms.** The source plan has seven grammars; fifteen zones show one worked example of each, in
  the order a petitioner would never be allowed to see them. The building is understood by crossing it.
- **Compress and release** sets every height. The way's row, in metres: sky, 24, 29.5, 13, 25, 18 behind the screen and 5 in the lobbies beside it,
  14, 5, 26 (seen from a landing 3 m up), 7 (climbing 3), 90, 10, 30 with 210 more above it, 4, 12, 28, 9, 14, 6, 8, 9, 10 (14 at the crossing), 28,
  then 15, 8 and 4.6 with a turn between each two (4.6, 4.2, 3.8), 4.8, 4.6, 5.4, sky.
- **The light idea of each room was written before its walls**, one line each (`PLAN.md` 3). Where a room was reworked it was nearly
  always because its light had two ideas.
- **The kit draws masonry, not boxes.** An opening knows its orders and its reveal; a pier has a stepped plan. It is why a plain
  wall here has something at every height, and it is quick: the Hall of Petitions is 490 lines with its near side.
- **A render layer a zone.** The first attempt at joining two zones had lamps of one on the walls of the other. Layers end that for
  lamps and for the shadows they take.
- **The light keeps the hour of its place.** 08:40 at the gate, ten in the Gold House, noon under the last window and on the roof (`hour` in `sn_plan.gd`),
  however long the visitor takes: each room was made for one light, and the way up is the way through a morning. The residents have a clock of their own; it
  starts at 10:00 and runs on. So whoever stays all day sees people go to bed under a noon sun. A night would be new work, room by room.
- **Residents before dressing.** Desks face the way clerks walk because the walk graph existed first.
- **Sound is synthesised**, because the repo's rule is that no clip enters until a cue names it, and none was chosen here.
- **No character pieces in a container** (they are git-ignored), so residents near by are robed figures of our own, cut in cloth
  with folds; where the pieces are installed the same people wear them, through the shared pool.

## 4. Proposed, not canon

The Sunfall, the Descents, the Trunk's car, the two-axis suite, the Chamber as lift, the mask that lets one out, the wall of tallies
and the coin's name ("tally"), the Stillness at noon and at six, the names of residents' offices, every number in `PLAN.md`. The
owner rules on them (`PLAN.md` 6).

## 5. The critique, and the second draft

Sixty-five views of the frozen first draft, the drawings and a brief went to a fresh agent (the brief is in the skill, `references/critique.md`). It
opened every picture and came back with 56 findings, a mark for each zone and five things not to touch. Verdict: "As a story told in space it works. As a
building it does not work yet." Its layout findings, with what was done, are in `PLAN.md` 2; how it marked and what became of the marks is in `DELTA.md`.

What the second draft taught, beyond the single cures:

- **The plan's audit had a hole in it.** It compared floors. Two rooms stood in each other by the depth of a niche, and every test was green. Niches,
  alcoves and what a wall must be thick enough for are now in the data, with a case that must fail (`behind()` in `sn_plan.gd`).
- **An effect has to be explained by what stands behind it.** The giant's shadow was a picture painted on the front of a stone. Once the lamp, the flat
  figure and the visitor's own shadow stood on one line, the room behind it went from a store with a story attached to the best discovery in the building.
- **The ray first, then the openings.** The noon light through the funerary rooms had been placed by eye and could not have happened at any latitude. Drawn
  as `y(z)` it fixed three rooms, their doors and their lobbies in an hour. (And then a pinnacle of our own roof turned out to stand in front of the window.)
- **Four real faults were in the engine's defaults, not in the lamps**: 16 bits of depth for a lamp's shadow, eight samples for a soft one, a bounce
  that has room for 32 lamps, a fog that remembers the last room. Each looked like bad taste until it was measured.
- **A cure that works is not yet an explanation.** Halls entered second had no bounced light. "The engine loses it when a room is hidden", we wrote, set
  the volume up again each time, and it helped. It helped because that gave out the 32 places anew. The next hall was still dark beside a great
  neighbour, and only a probe with one gallery and a row of dark lamps (8, 28, 48 of them) showed the rule. Then every room could be given its own light,
  on purpose, and the cure was taken out again.
- **Faces in one plane** were everywhere (3,000 m2 in the well alone) and in no still. A tool finds them (`tools/dump_tris.gd`, `tools/coplanar.py`).
- **Holes** were in every zone but two, mostly floors missing in the thickness of a wall, and the two pale strips over the nave that
  everybody took for rooflights. Another tool finds those (`tools/find_holes.gd`, `tools/holes.py`).
- **A check sees only where it has eyes, and only what is built.** Every room of the plan passed; the Well's four covered walks are no rooms, so nobody had
  asked them. They held two walls in one place at three doors, a walk without a ceiling at its ends and a front that stopped in the open sky.
- **A wall between two rooms has two faces, and someone has to draw the other one.** The kit draws the face towards the room. For the Gold House's
  front that left a hole of 14 by 20 m in the side of the Well, seen from everywhere but the Forum, and no picture had been taken from there. What
  was put into it (a front, and in it the House's window lit from inside) is now the one thing in the Well that shows a visitor the way up.
- **What is switched off is still seen.** Only the rooms near one's own floor are drawn, or the Well would cost nine rooms. Each took its door with it,
  and across the Well stood five pale doorways with the sky in them. Every such room now has a stand-in for exactly that (`blind` in its script).
- **Backs** were the third kind and the best hidden. A solid wound inside out is not missing: one looks through its near side at the inside of its far one.
  The Throat's parapets had been like that from the first hour. The critic had seen their edge ("teeth"), the maker had treated the teeth. The same tool
  with `--backs` shows every face one sees from behind, and `tools/who.py` says whose it is: some forty things in fourteen zones, all of them "a little odd"
  in pictures that had been looked at and passed.
- **A room that is clean by itself can still be drawn twice at its door.** Every zone had passed the check for faces in one plane; compared two and two
  (`tools/coplanar.py --doors`) they shared a jamb, a sill or a floor at ten doorways, and at the Gold House a pier of the Well came through the wall and stood
  before the steps of its great window. Each doorway needs one line: here the one room's stone ends and the other's begins.
- **What nobody sees, nobody misses.** Seventeen palms, the loose leaves of a hundred and seventy hedges and most of the bronze heads on the front
  were set out in the first draft and never drawn: the engine hides a repeated part by the distance to the middle of the whole group, and these groups
  were strewn over a hundred metres. No picture can show it; a count can ("is each copy drawn for somebody three metres off?"), and that is a step
  of the reach test now. The same holds for the gaps in the corners behind the arcade's piers: whoever checks only the picture checks what is there.
- **An option that does nothing is worse than none.** The cornices of the tower's three terraces were swept inward. The call said `"flip": true`; the kit read
  that as the number one, which is "as it is". The tower had no edge from the road, in every picture since the first, and it passed for the design.
- **A mark is not always light.** Fine stripes on the walls of the drum looked like shadows, and an hour went into lamps: a probe that switches off one
  thing at a time and measures the same patch acquitted them one by one. Then a ray through the pixel (`tools/pixel.py`) said in a second what it was:
  the wall's own recesses, three steps of 14 cm, four pixels each from across the room. Two broad ones read as a moulding. **Ask what is there before
  asking what lights it.**
- **A check has to be checked.** The hole finder had passed three rooms whose eye stood inside a solid and saw nothing but its inside. It now wants a
  free sphere round the eye, steps aside, and says that it did. The check for drawn-out scans had been called twice without the zones' names, looked
  at none of them, printed nothing, and nothing was taken for "nothing found". It now takes them all, and says how many stuffs it looked at.
  **A check that finds nothing must say how much it looked at.**
- **The walk found what no flood could.** Every floor had been flooded with questions after each change, and was green. The whole way had not been walked
  since the second draft began. Walked again, the visitor stood still at the Gate's portal for a minute and a half with nothing in the way: a capsule's
  straight side is parallel to every jamb, and within a millimetre of one the engine calls the two stuck, whichever way one pushes. It had been so in
  every draft, and is so in every world that uses the same walker; a way had simply never led along an edge that exactly. The visitor has a round foot
  and a straight side now (`sn_walker.gd`), and `tests/walker_corner_test.gd` keeps the capsule as the case that must fail. **Walk it whole whenever a
  wall has moved.**
- **Asked from everywhere, the building had another hundred faults.** All the finders had looked from the middle and the corners of rooms. The last one takes the floor
  the flood has walked, 153,000 cells of it, and looks round from each with rays at the drawn triangles (`--part=look`): backs, slits, and things one stands
  inside. Its worst finds were not to be seen at all. The great piers in the Well's corners, the Undercroft's cisterns, the clipped trees on the roof were
  air; and in the servants' passage of both suites one could step out of the building through the back of a niche. The flood had walked out there from its
  first run on and printed it where nobody looked.
- **A thing made solid changes the way round it.** The first pier that got a body cut the Refuge off: a palm tub stood across from it, and what everybody had
  taken for the way round had led through the stone. Eight residents' ways went through the tub's next place. It took three tries to put six palms where a
  palace has them, in the corners.
- **The last look is a comparison.** With everything done, all 65 views were shot once more and each laid beside the one that had been approved
  (`tools/beside.py`). Nobody had meant to change any of these: the great hall was eleven steps brighter, in the very picture that was not to be touched; the
  giant's shadow had gone pale on its lamp's side; the held suite still woke at the old strength, because its animation had that number written into it a
  second time. **Good is not a state a building stays in.**
- **Five small faults can be one large one.** A glint on a post, a highlight that should not be there, a gold patch by a door, a stripe down a pier, a shadow that
  began a hand from its foot: each had been cured where it showed. Asked together, they had one cause, and it was arithmetic: what the engine forgives
  a shadow grows with the lamp's distance, and at 150 m it forgave a wall of 1.4 m. One line where lamps are made mended it in every room, and the
  cures came out again. The same distance explained the brown air of the closed rooms, which had been thinned three times. **The third cure of one kind is a
  sign that the cause is elsewhere.**
- **Taking a wrong effect out is half of it.** Without the false haze the sunlit rooms were clean and a little dead. What they had seemed to have (light
  hanging in the air) is now there for a reason: a shaft a window, worked out from the window's own outline. It took an hour, and did more for the
  library and the drum than all the lamps moved in a week.
- **The drawings had a fault of their own, and it was the engine's.** In the Register's plan the light stopped dead on a line across the hall. No such line is
  in the room. Switching off one thing at a time (`tools/culprit.gd`, which can now look at a drawing too) named the bounce light, and the engine's
  source the reason: under a parallel camera Godot 4.7.2 looks its bounce light up at a point mirrored about the line of sight, so every plan and
  section had been lit by the wrong half of its room. The drawings are taken from four kilometres off now, through a lens as narrow as the sheet: the
  same picture to a millimetre, and the right light. **A drawing is checked against the room, not only for its look.**
- **A picture does not show what it costs.** The noon drum was the best picture of the set, and it asked for 7,875 draw calls: 1,500 for what one sees, 6,400 for
  shadows that were drawn again in every frame though nothing in them had moved. A robe that breathes moves by its shader, and the engine cannot tell by
  how much, so every lamp that reaches the mesh starts anew; and the crowd was one mesh, as wide as the building. The dust in the sunbeam did the same. One small
  shadow a head and dust that casts none: 1,300 in all, and the same picture. Nobody had complained, because on this machine a picture takes a minute
  either way (`tools/shadow_cost.gd`). **Ask each view what it costs before calling it good.**
- **A drawing is another test, because it is alone.** Every standard view loads a room with its neighbours. The plan of the Long Quiet was drawn by itself, and had a
  bright magenta ring in it: that room drew with a material only its neighbour gives. The question "who else?" found that its felt had been
  everybody's felt whenever it was loaded. Both are a step of the walk test now (`--part=names`). **What is right in company is to be seen alone once.**
- **People were the least looked at.** Three rounds in the rooms did not show what one test room at one metre showed: a hole in every crown, a veil with
  ears, a sleeve that turned over in the elbow.
- **The best new rooms answered no finding**: the workshop for the giant's hands, the servant's cell, the gardeners' tea room, the seed drawers. They came of
  going back into rooms with the question "and who works here?".
- **What was declined**: a lens before the lamp (a bare arc explains it to anyone); lowering the noon sun to fit the openings (the site is where it is);
  taking the Heir's chair round to face the petitioners (nobody is in it, and it faces the stone they see from the other side).

What it cost: about as long as the first draft, and more pictures: the first draft was built in rooms, the second in faults.

## 6. The second look, and the last round

Another fresh agent got the same brief, the second draft's pictures and drawings, and not a word of the first report. It found 41 things and gave marks a mark lower than the maker's own (`DELTA.md` 2b to 4).
One round of cures was made of it, and no third critic was asked: what is open now no still can say.

- **Ask how one gets there.** What the first critic had called the best view in the building was from the gallery built for looking down on the square. No lift stopped at it, and no visitor could ever have stood where that camera
  stood. The plan had it, the residents used it, both critics judged the view. Every standard view is asked now whether one can stand in it; one that is to float would have to say why (`free` in `views.json`), and none does.
- **The room that got the most furniture lost a mark.** The Forum had been given a clock, a lantern and six shops, and fell from 6.5 to 5.5: it had been given no sun. A column of noon, sent down the
  shaft from hoop to hoop of mirror leaves, did more for it than all of them. **Before furnishing a room again, ask what its one light is.**
- **A shaft of light is a contrast.** For two rounds after that the column was still a haze. More dust in it made milk; a sharper edge did nothing. It was drowned by a light nobody had put there: the volume that keeps the square's
  bounced light ends 170 m below the top of the well and was not marked as an interior, so every ray that left it came back with the sky, and the white floor was lit bluer than the bluest lamp in the place. With that shut out and the
  fill lamps down to a tenth where the beams stand, they were there at once, the leaning ones too. They had been all along (`--fx-off=sn_noon` for the old state). **Before adding a light, look for the one that drowns it.** And after it, look at the views that are not about it: the new noon had been
  tuned on three pictures of the noon, and in the two beside them, people at a board and the arcade with its shops, everything had gone brown and black. The sky was missing, which comes down a well as well as the sun and lands on what lies flat. (With a shadow, thrown only by what stands on the floor: without one everybody hovered.)
- **A complaint about a thing may be a complaint about the way to it.** "From the water the fallen head is a pile of steps." The model was cut again, with ears, and it did not help: the boat only ever
  came at it from behind. The boat goes round by the face now, and it is the best picture of that hall.
- **A thing that looks flat may be a flat thing lit well.** The lit stone over the noon drum was a tiled stone stretched over one panel, whose UV runs from 0 to 1: a grey card. In metres, with a lamp at its foot
  and a grille before it, the same stone is the strongest thing in the room.
- **A lamp that is right in its own room can be wrong in the next** (`DELTA.md` 2b, the amber wall). It is the third thing that only a check over the whole building could find, after the holes and the backs, and the
  least visible of them: the picture was good.
- **The sun is not a lamp far away.** Its size, its bias, its haze and the depth of its shadow map have each been wrong once, and each time a rule of the engine that holds at three metres did not hold at 150.
- **A lamp with a shadow can shine through a ceiling too.** The engine keeps an area lamp's shadow in a folded map, and a face that is long beside its distance from the lamp does not cover itself there. All
  thirteen such lamps leaked, 6,100 m2 of other rooms' floors and ceilings between them. It took three explanations of the marks on one ceiling to find it: somebody's shadow; the net of light off the pool;
  and, right at last, the bars of the windows behind the wall. The kit cuts what stands before such a lamp now, and `tools/folded.py` asks (pitfalls.md, "Ask from everywhere one can stand").
- **A cure has a bill.** With no lamp shining through a wall any more, half of the sleeping suite's antechamber was black: its neighbours had been lighting it. Its eye is opened while it sleeps (`eye` in the
  zone's spec) and closes as the lamps come up. That costs nothing, and lights nothing that ought to be dark.
- **Stand where the building sends people.** The standard views are the maker's, and the maker stands where it is good. A picture from every one of the prompts (117 then), from where the body stands that presses it, cost
  two hours of a machine without a graphics card and found: at the Forum's clock, past which every way over the square leads, nothing but milk; under it a net of light off the pool that had been built, tuned and written
  about and had never once been on (a lamp that projects a picture is dark unless it casts a shadow); black holes in the heap of letters nobody had claimed; the great dead of the Gallery made from the figure for a crowd
  forty metres off; and in the House, over the words "count the lamps", a blank board.
- **Then ask what is drawn and cannot be seen.** The lamps of that board were there, all forty-two, inside the board. No picture shows what is not in it. So a test draws lines of sight to every front of every surface from
  wherever one can stand (`--part=unseen`): 8,800 things out of reach of any eye, nearly all of them honest, and among them the gold lines of four ceilings, in the plaster since the first day; a lamp above a lintel; books in a
  cushion. It had been the same mistake each time: an offset worked out by hand beside a profile that knew it.
- **What a sentence says must be there when it is read.** In the great atrium one is asked to look at the bales, and in the picture from that prompt there was a bare stone. The sim had 187 kg on it. Nobody had told the drawing,
  and once it was told, the goods lay there untouched all morning: the porters' loads had been planned before the day began, and the day began by clearing them. One prompt, one picture, and behind it three faults in two layers, each with a
  green test of its own. The sim's test now stands at that stone for a day and compares the kilograms with the sacks (`tests/sanctum_sim_test.gd`).
- **Look at a thing while it is not there.** The lift is in five of the standard pictures, and each time the cage is at home. The pictures from the prompts "Call the lift" are the first that were taken at a landing without
  it: at the farms a gate alone on an open floor, and anybody could have walked in under the cage; on the walks, two hundred metres up, a gate with eighteen centimetres of air to each hand; and on the Balconies one of the
  guide's brackets lay across the floor and through the rail. Behind the air there was a collider, so every test had been green. It has gateposts now, a pit, a rail, and a lever to pull.
- **Ask who ought to be there.** The letter-writer's counter stood empty in four rounds of pictures, before two critics and before me: nothing is wrong with a picture of an empty counter. The sim said why when it was asked.
  At the start everyone had been put in bed and asked what to do, and whoever lived far from his work found that the walk was no longer worth it and sat down to eat: no writer, nobody at the cloaks, nobody at the great main, and the
  Roll, the Forum's tea and two of its shops without their keepers, for the first hour and forty minutes of every visit. Eight of 467, and all of them people one goes to see.
- **The cures are where the new faults are.** Of the last round's own work the tests found a counter nobody could get behind, a stand across a way, two doors drawn inside out, a slit in a ceiling and a
  clock without a body. All of it was in pictures that had been looked at and passed.

## 7. The interface, and a visitor who is somebody

The owner walked it and asked for four things: E for whatever can be used, Alt to show it, Ctrl to show what holds things and what can be taken (with the party yard's inventory), and something to be said about what
is worth reading or looking at, "from the POV of a high ranking member of the state bureaucracy that has been granted special dispensation to visit the Sanctum". The building had 118 prompts; it has 328 things now.

- **One list.** Everything a hand can do was already a `use` of its zone. Notes, chests, drawers, loose things and the residents' stores became uses too, so E, Alt, Ctrl, the prompts and the tests all read the same list,
  and nothing can be outlined that E does not work on, or the other way round.
- **A room is one mesh, and a door in it has no shape of its own.** 220 of the things exist only as triangles in their room's mesh. A tool finds a box round each beforehand (it grows from the thing's own place over
  what touches it), and the outline is cut out of the room inside that box, joined up and drawn a second time over the world. The first run was right by its own numbers. On a contact sheet, every thing
  alone on grey, counters, desks and doors had been caught in part, and one row of books not at all. **No number had said so**; most were cured by a few centimetres of box or by one hint.
- **Darken the world, not brighten the line.** The first picture with Alt held was taken in the Gold House at its sunniest, and the outlines could hardly be seen. Stronger colours helped little.
  Now everything goes a step darker while the key is held, except the things themselves. It reads in the sun and in the cellar, and the room looks better for it.
- **Big things want an outline most.** The gold face, the cloth at the gate and the mirrors of the choir had only had a mark in the air, because they are looked at from far off and the tool had looked near by.
- **What holds a thing and what one sees in it are two questions.** All twenty-three drawers opened, gave and took what they should, and in fourteen of them things lay that nobody could see: the picture-maker had been asked
  for a model before the list of things was made, and remembered "none". The test asks both now, and looks for the mesh.
- **And whether one can see it is a third.** With models in every drawer, the picture of an open one was still empty: the drawer is a forearm deep, the two brass carriers lay on its floor behind its own front, and the hall
  is lamplit. Every drawer and every big chest has a lined tray now, a hand under the rim, things lie past what the front hides, and a breath of light stands in whatever is open, as much as the room's exposure asks for (`sn_glim`).
  What settled it was not the building. All six sorts of chest, opened one after the other in a small room in twenty seconds, showed in one sheet what three pictures of half an hour each had not.
- **Look at a thing from where nobody planned it.** A chest of drawers had an outline round each drawer's front, and from the side a name and no line at all. The giant's stone, the largest thing in the building, had none:
  it lies a metre deep in its arch, and its line ran behind the jambs. The case has a line of its own now, and the stone's is drawn at the front of its reveal (`"lift"`).
- **What one looks at is what one means.** The prompt had gone by nearness, with a little for the angle. That does for doors. With 22 loose things about, a finger on the sheet took the prompt of the hands it was cut for,
  and a brush that of the letter beside it. The whole walk stumbled over two of them. A test that looks straight at every thing from up to a dozen places round it, 3,755 looks in all, found twelve that lost their prompt to a
  neighbour more often than not. Now what the eye rests on goes first, the smaller of two before the larger, and each part of a thing counts for itself, so that nobody "looks at" the air between two rows of bales.
  Where two things can be done with one thing, each must be offered from somewhere: at the door that does not open to a face that looks at it, one is tempted from four metres off, and lowers one's eyes at three.
- **Nothing may lie where somebody only thought it would.** A place for a loose thing was looked for on the drawn triangles (is it flat, is it level, is it free, can an arm get there), and a test drops a line from each of its corners.
- **The residents' stores are looked into, and nothing leaves them.** Their sacks are the sim's, to the kilogram (`godot/krator/CARGO.md`). What a visitor may take was put there for a visitor, and is in no ledger.
- **A note is somebody looking.** The rules it was written by are in the skill (`references/stories.md`, "What is said about a thing"). The one that did most: begin at what is in the picture, and let the person who looks
  want something. The secretary has come to ask for a name. Only a few of the 123 notes touch on it, and it changes what the wall of masks is.
- **Read all of them in one go, aloud if need be.** One at a time each was good. In a row, too many of them turned on the same joke ("I signed for this, and thought it was something else").
- **A compile check sees neither a shader nor a cast.** A parameter with a uniform's name in a shader, `array[0] as Vector3` on what is an Array: both pass. One version was
  pushed in which every room had quietly lost all of its notes, and nothing had complained. **Count what was put in**, and compare it with what should be there.

## 8. The owner walks it with everyone dressed

The machine this was built on had no dressed characters (`godot/data/characters/pieces/`, which each machine builds for itself). There the residents were robed figures, the pictures were good and the tests green, and the test of the
dressed ones made do with a stand-in. The owner has them, and saw within minutes what no picture here could show. The pieces the Sanctum wears were then built here too, and everything below was seen, mended and measured with them.

| Seen | It was | Now |
|---|---|---|
| "the petitions are unstable and seem to teleport position or turn into different people" | the dressed bodies were dealt out twice a second to whoever stood nearest: 24 changes of person in twenty seconds of standing still at the gate, 179 in twenty of strolling | a fixed cast (`CAST`): 186 bodies, each one resident's for good, or one's of the near side and one's of the far side, 227 in all. No change of person in any run since; with the old way put back on purpose, the sim's test counts 3,425 |
| (seen in the first picture with everyone in a body of their own) sixty-four petitioners in one and the same bargeman's outfit | it had not shown while a handful of bodies went round | they come from all over the State, by lot and by their share of it (`COMMONS`): canal towns, kilns, wine cellars, glaziers, the Farside, the Hayrant, the dam basins, Farport; and say so when spoken to. Whoever's clothes are not on the machine wears the bargeman's |
| "the hats have a pac-man like slice taken out" | a plate whose grid goes once round was closed like an open one, with an edge at each end | `plate_forge.py` knows a ring and closes it; one function for the straw cone (`cone_hat_grid`). 20 pieces in five cultures had it. A machine gets them by `rebake.py --rings`, a minute |
| "these guys are very very dark in a lit room" | each zone's lamps light their own layer only, and the crowd was drawn on a layer no lamp here lights | `light_layers` on the crowd; and who is near throws a shadow of his own |
| "tail of these robes bounce uncontrollably while sitting" | cloth reckoned live between a leg and a seat | whoever sits has the seated shape laid in: the hem had jumped by up to 53 cm, and stands still |
| (seen while mending it) the clerks sat beside their stools and wrote on the air | the clip was recorded 18 cm beside its own origin | the seat knows it (`KSeats.ASIDE`), and the desk has a writing board that pulls out |
| "the minimap is blank" | the host's map draws open country, and nobody had given it a floor | fourteen plans out of the building's own triangles (`PLAN.md` 5), the one of the storey one is on |
| "this door is closed and it's not clear how to get thru" | the bronze door opens to whoever wears a mask; only a note beside it said so | every door with a condition says so on its own leaf, from the side one comes from (`tells()`): what it wants and where that is to be had. The Robing's carries the white face |
| "the mask to be taken blends in with the others when highlighted" | it was one of a wall of them | a servitor by the door holds the one mask out |
| (found by a test, after the doors had got their words) before two shut doors of the forecourt one was stopped a metre and a quarter short, by nothing | a wall's body went straight across the reveal | one goes up to the leaf, on a threshold |
| (so it was asked everywhere) at some sixty places one was stopped half a metre and more before anything that is drawn, and at fifty more by 30 to 40 cm: at the corners of piers, buttresses and masts, aslant in every wide doorway, between the ribs of the gate's passage | square bodies round stepped things | bodies with the outline that is drawn (`sol_prism`; the kit's walls cut their jambs back). `--part=held` asks it from now on |

What it cost to know: the first four are not in any picture that was ever taken here, because the thing itself was not here. **Ask first what the scene draws only if it is on the disk**, and get that before the first picture.
The other lesson is older and came back: a door that opens on a condition had been tested, from the side where the tester knew the condition.
