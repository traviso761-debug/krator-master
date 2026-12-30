---
name: grand-interiors
description: Method, tools, light recipes and pitfall list for building a large walkable interior in Godot at the Sanctum's level (an arcology, a monastery, a palace, a temple, a station): the plan audited as data before a wall is drawn, one light idea a room, a mason's kit instead of boxes, residents from the sim, floors flooded by physics tests, the building drawing its own sections, and a critique by a fresh agent. Activate whenever designing, building, extending or reviewing a multi-room interior in godot/, turning an interior plan into rooms, or when an interior looks flat, black, leaky, empty or cannot be walked.
---

# Grand interiors

How `godot/sanctum.tscn` (Fulcrum's arcology: 15 zones, 52 rooms, 467 residents, 328 things to use, read, look at, open or take, one walk from the road to the roof) was made, so
that the next arcology, monastery or palace starts where it ended. The Sanctum's own facts are in `godot/sanctum/NOTES.md` and its
plan in `godot/sanctum/PLAN.md`; read those two for a worked example. A second one, a monastery and fortress of 19 zones and 71 rooms on a hill of its own, stands on the same host by
the seams of step 0 below: `godot/black_ninth.tscn` (`godot/black_ninth/README.md`, `PLAN.md`, `NOTES.md`). And these when you need them:

- [references/briefs.md](references/briefs.md): the brief to write first; what an arcology, a monastery and a palace each want
- [references/stories.md](references/stories.md): how rooms tell something without text; arrivals, staff, twin rooms
- [references/building-a-zone.md](references/building-a-zone.md): the kit, the zone, the host; a small complete zone to copy
- [references/light.md](references/light.md): the light recipes, with the numbers that worked
- [references/critique.md](references/critique.md): the views, the brief for a fresh critic, what to do with its report, and what it will
  probably say. Read section 4 **before** the first draft
- [references/pitfalls.md](references/pitfalls.md): symptom, cause, cure
- [references/craft-and-crowds.md](references/craft-and-crowds.md): 3D architectural craft & load paths, solid section-cut poché, MakeHuman MPFB2 `KratorSimCrowd` runtime rules & seated staging, and clean batch-render / zero-coplanar gates

It stands beside `godot-worldbuilding` (settlements, kits, biomes) and `sim-integration` (a town's economy); their rules hold here.

## The order of work

**Step 0, for a building beside the first one: take the host, do not copy it.** `godot/black_ninth.gd` is the pattern: it extends `sanctum.gd`, and in `_init()` sets the plan, the builders, the
order, the zone's, touch's and sound's scripts and the names (`its_plan`, `its_builders`, `its_order`, `its_zone`, `its_touch`, `its_audio`, `its_name` ...). Its words, wares, ornament and
materials are its own files; kit, zone, light, goods, outlines and the tests are the Sanctum's, by the same kind of seam (`tests/black_ninth_walk_test.gd` extends `sanctum_walk_test.gd`).
Where a seam is missing, add one that leaves the first building as it was, and run its tests.

Each step has a gate. Do not start the next one with the gate open: every fault costs about ten times more one step later.

| | Step | Gate |
|---|---|---|
| 1 | **Read the plan and check it by arithmetic**: sky view down each shaft, front per dwelling, people per minute at each way out, structure per floor, walking times (`godot/sanctum/tools/audit_plan.py` is the pattern: no engine, under a second) | every number either holds or has a revision written beside it |
| 2 | **Say the building in one sentence**, and each zone in one image and one light (briefs.md) | a stranger could tell two zones apart from the sentence alone |
| 3 | **The plan as data** (`sn_plan.gd`): zones with frames, rooms as polygons with heights, links with widths; an `audit()` that finds a room in the outer wall, two rooms in one volume, a way too narrow, a room not reached or not left | 0 faults, in the engine, headless |
| 4 | **Two zones end to end**, the darkest and the brightest, with final materials and light. All the technical risk is here | both looked at, both walked |
| 5 | **The residents' plan as data** (`sn_sim_plan.gd`): walk graph, places, seats, stores, homes; people drawn by `KMover` from the first day | the shared town audit passes |
| 6 | **The other zones**, two to six views of each while the next is written | each has its hero frame and nothing broken behind it |
| 7 | **Flood the floors** (`krator/walk_audit.gd`) as soon as two zones join, then drive a visitor along the whole way with real keys and a real body | reach: 0 faults, every prompt within reach, every part beside its own rooms. Walk: unbroken, once, after every safety fix |
| 7b | **What no eye can check**, after every round of building, a minute or two each (pitfalls.md says how to read them): **look round from everywhere one can stand** (`tests/sanctum_walk_test.gd --part=look`, on `krator/look_audit.gd`: holes, backs of faces, drawn things one walks through; `its_across` asks the ways between two rooms too, and a test looks at **what the game draws together**, not at a zone alone), and the other way about: **is something drawn wherever one is stopped** (`--part=held`); **ask each lamp without a shadow whose room it lights** (`--part=lamps`: it shines through every wall in its reach); **ask each area lamp what gets through its shadow** (`sanctum/tools/folded.py`: the engine folds it); faces in **one plane** (`sanctum/tools/coplanar.py`, room by room and then with `--doors` every two rooms that are seen together; `--plan=` for another house's plan); things **inside out** (`inside_out.py`: the volume a piece encloses); scans **drawn out** (`stretched.py`). Then the reach test again, whatever was moved or given a body | nothing of two stuffs over 0.1 m2 in one plane; no hole, no back and nothing hollow from anywhere one can stand; a cure is checked by the same tool that found the fault: every round of cures here made a new one |
| 8 | **The building draws itself**: plans and sections by the scene's own camera, kilometres off, at a cut (`tools/draw_plan.py`) | an architect could read the sheets |
| 9 | **A fresh agent's critique** of 50 to 70 views and the sheets, with the brief of critique.md. Give it the idea and the laws, not your own list of faults | a ranked list you did not write |
| 10 | **Second draft**: fix by rank; layout before light, light before dressing; shoot the same views again. It cost as much as the first draft and is worth more | each finding fixed, or answered with a reason |
| 11 | **A second fresh critic**, who hears nothing of the first (critique.md 3b), and one round of cures | steps 7 and 7b once more, all of it: small cures all over a building break more than a new wing does |
| 12 | **The last look is for signs** (critique.md 3c): the whole set in sheets of four, and one question, what a stranger would take each thing for | no cross, letter, emblem or crucifix that nobody meant: two critics passed seven of them here |

Between 10 and 11, or as soon as the rooms stand still: **what a hand can do, and what is said**. One list (`z.use`) for the key, the outlines of Alt and Ctrl, the
notes, chests and loose things; a shape for each (building-a-zone.md, "What a hand can do"); the words by one person who lives there (stories.md, "What is said about a thing").
Gate: `--part=things` is green, somebody has looked through the contact sheets of the outlines, and all the notes have been read in a row.

Commit and push at the end of steps 4, 6, 7 and 10 at least. A cloud container can vanish.

## What makes it read as architecture

1. **One idea of movement for the whole building.** The Sanctum: one way up for people, six round for servants, six down for light.
2. **Compress, then release.** A 2.2 m passage before a 90 m shaft. Write the heights and the lux of the way in a row; if two
   neighbours are alike, change one (`draw_plan.py` draws that row: `00_route.jpg`).
3. **One light idea a room**, and it is never "bright enough". A backlit screen; one shaft on black water; names as lamps; slits of
   cold daylight on dust sheets. Say where the light comes from before you say what the room holds.
4. **Every threshold does something**: narrows, drops, turns, asks for something, takes something.
5. **Served and serving.** The second network (servants', machines', monks' night stair) is drawn and can be entered.
6. **Walls have thickness.** Openings with reveals and orders, piers with base and head, a coffer or a vault, a skirting, a string.
   A wall that is one plane with a texture is a wall not yet designed.
7. **A long view ends on something**, and what one sees through a door is composed as carefully as the room.
8. **Backstage.** Behind each spectacle, the room that makes it work: it is where a visitor learns what the building is for.
9. **One object met three times.** A form filled in in the first hall, on a wall, in the last room. It costs three small props and makes
   fifteen rooms one place.
10. **When a room fails, look at its composition before its lamps.** The Sanctum's worst room was cured by one axis across the way in
    (a bed under a crown at one end, a court with one tree at the other), an order of pilasters and panels, a lit cove, a pale shell
    with dark furniture, and, facing the door, a niche with the smallest thing that tells the story. The lamps came last.
11. **One thing runs through all of it.** A strip of white stone from the road to the hall's door ties four spaces into one sequence;
    before it, they were four pictures.
12. **A blank wall is a place for something true**: 4,511 tags, one for each case not answered, beats a tapestry.
13. **The way on shows itself**: lit unlike its neighbours, one inlaid line on a plain floor, somebody whose errand goes through it.
14. **The section moves.** Down three metres into the dark and up again by a ramp nobody explains. A building on one level is a plan.
15. **What stands outside belongs to the room.** Look out of every window from the middle of the floor, and along the line of its sun.
16. **Things meet by overlapping**, stone into stone by centimetres, never edge to edge in one plane; and every end has a piece made for it: a newel
    where a curved parapet meets a wall, a corbel under a beam, a pier at the last bay, a collar under a head.

## What makes it a place to play

- Something to do every 20 to 40 m, each with a verb of its own (push, ring, pour, wear, bow, ride, turn). Reading is not a verb: it comes on top, as what one is told when
  one stops for a thing, and it is somebody who tells it (stories.md).
- Alt shows what can be done here, Ctrl what holds things and what can be taken, and neither shows anything the key does not then do.
- A closed door opens from both sides, or says why not, on its own leaf: a sign of what it wants, and a word on the key. A one-way door is a story and needs a second way out.
- What is to be taken stands apart. One mask on a wall of fifty is not found, though the key outlines it: the outline goes round all fifty.
- The map in the corner shows the storey one stands on, drawn by the building itself (building-a-zone.md, "The map").
- What must not be entered is made interesting instead: people climbed the undercroft's kerb, so it got steps and a boat.
- The first room teaches the building's manners (here: bow) and a late one rewards them.
- A resident gives way when leaned on, turns when greeted, and is on the way to somewhere.
- What one did in one room changes another (a wheel turned on the roof takes the sun from the square 210 m below; a form given up in the first hall
  hangs on a wall two rooms on).
- A hidden room answers a gap that was shown earlier. A hidden thing is within reach of somebody who only looked closely.

## Reuse these; do not write them again

| Need | Take |
|---|---|
| Walls, openings, mouldings, stairs, vaults, lathes, colliders, repeated parts | `sanctum/sn_kit.gd`, which knows nothing of the Sanctum |
| Lamps, rails, benches, shelves, curtains, statues' niches, books, banners | `sanctum/sn_parts.gd` (Eternian in taste: recolour by material key) |
| A zone: its layer, lamps, bakes, probes, doors, movers, prompts | `sanctum/sn_zone.gd`, `sanctum/sn_light.gd` (the bake and its cache) |
| Materials by key, over the library | `sanctum/sn_mats.gd`, `sanctum/shaders/` |
| The host: walking, zones shown and hidden, air, figures, prompts, batch shots, cuts | `sanctum.gd` on `xanadu/xa_scene_base.gd` |
| E, Alt, Ctrl, a page, a caption, a bag, chests | `krator/interact/` (`README.md` there: `KInteract`, `khighlight.gd`, `kreading.gd`), `krator/items/kbag.gd`, `KratorFurnitureCompartments`; joined for one house in `sanctum/sn_touch.gd`. Shapes out of a room's one mesh: `sanctum/sn_things.gd` with `tools/outline_boxes.gd`, `outline_sheet.py` |
| People | `sn_sim_layer.gd` (the town modules, `KMover`; `CAST`, who has a dressed body), `sn_folk.gd` (the robed figures), `KratorSimCrowd` where the character pieces are installed; `tests/sanctum_people_test.gd` |
| The map in the corner | `sanctum/tools/dump_tris.gd`, `floor_maps.py` (a plan a storey, out of the triangles), `sanctum/sn_map.gd` on the host's `KratorMinimap` |
| Sound without recordings | `sanctum/sn_audio.gd` |
| Tests | `krator/walk_audit.gd` (where one can stand), `krator/look_audit.gd` (what one sees and walks into from there, and what is drawn that nobody can see), `tests/sanctum_walk_test.gd` (names, reach, look, lamps, unseen, walk), `tests/sanctum_sim_test.gd`, `tests/sim/town_audit.gd` |
| The same views after every round | `sanctum/views.json`, `sanctum/tools/views.py`; `beside.py` lays each beside the one that was approved. **And a view from every prompt**: the walk test writes them (`--part=reach --prompts=<folder>`; critique.md, "The views"). `view_zones.gd` with `view_miss.py`: which of them leave out something the game would draw there |
| Drawings | `sanctum/tools/dump_plan.gd`, `draw_plan.py`; `solid.py` says what of a cut is stone and what is air (`black_ninth/tools/draw_house.py` uses it: grey masonry with an edge, height lines, arrows on the stairs) |
| What a view costs, and when it has come to rest | `sanctum/tools/shadow_cost.gd` (draw calls for the picture and for the shadows, the lamps drawn anew in every frame and what moves in their reach: run it once per zone, no picture shows this), `settle.gd` (a patch of a view, frame by frame, after one has come from elsewhere) |
| Shaping one thing | `sanctum/tools/see_part.gd`: a statue, a curtain, a tree on a turntable, half a minute a try |
| One room, tried several ways | `black_ninth/tools/studio.gd`: a zone by itself with its own lamps, its own bounced light and its own exposure, in a tenth of the time and a third of the memory; each standard view of it once for every pass one names (another strength, another bake, some lamps left out). Good for "which of the two", never the last word: it has no neighbours, no sky and no people |
| A whole round by one command | `black_ninth/tools/shoot.py` (the views, the scenes with people, what every prompt sees, the drawings, contact sheets, before and after, a critic's folder) and `black_ninth/tools/check.py` (every test that needs no picture, beside what it says when all is well). They know that house; a third one starts from a copy with its own lists |
| What a view costs a real card | `sanctum/tools/frame_time.gd` (a table in milliseconds; needs a GPU) |
| Finding what is wrong with a picture | `sanctum/tools/`: `pixel.py` (what is behind this pixel: ask first), `whose_light.py` (the same for any number of points at once, and every lamp that lights them, through a wall or not: four seconds, and of thirty "lights without a lamp" that a critic found, it cleared all but five), `mirrored.py` (which lamp's own picture in a polished floor a burnt point is), `dark.py` (black holes: how much of each picture is under 12 of 255, and the largest black box; `--before` lays an older round beside it), `near.py` (what stands at this place), `peep.py` and `floor.py` (the view from a place, or the floor from above, in letters: a stuff each, `!` where one sees the back of it, `.` where there is nothing; seconds, and no renderer), `open_below.py` (from a roof or a balcony: every line that goes down and meets nothing), then `culprit.gd` (which lamp or effect makes the mark), `moods.gd` (a room in several lights, in one load); `dump_tris.gd` with `coplanar.py`, `plane.py`, `inside_out.py`, `stretched.py`, `folded.py` (the first four want the faces as they were laid: dump with `--fx-off=sn_folds`; the last one wants them as they are drawn), `cut_rooms.gd` (what each box of bounced light really covers, what it reaches into, which room lies in none), `bounces.gd` (how many lamps each zone can let bounce), `lamps_in.py` (lamps that stand inside something), `borders.py` (whose light stops where the next zone begins), `trespass.py` (whose things stand in another zone's room), `lying.py` (a stuff made to lie flat, a vat's liquid or a paving, hung upright), `view_miss.py` with `view_zones.gd` (what a standard view leaves out, because it was built with fewer zones than the game shows from there); `flood_map.gd` (one place, drawn by its floor); `find_holes.gd` with `holes.py`, `who.py` (the look test's finds as pictures) |

These still live in the Sanctum's folder. Two buildings stand on them now (`godot/sanctum/`, `godot/black_ninth/`), by seams, and there is no fork. **Their move** to `godot/krator/interior/`
(a rename of some hundred `preload` paths, then both houses' tests) is due when no branch is open on either: ask the owner.

## Working rhythm

- Render small and often: 960 x 540, two to six views a zone, about 20 s a view on a CPU renderer after a minute's start. Write the
  next zone meanwhile. One render at a time; one headless job beside it.
- Compute camera positions from the plan. A guessed camera stands in a wall one time in four.
- Compile-check a shared script before a queued render reads it (`--check-only`).
- **Know what a job weighs before starting a second.** On 16 GB two jobs of two large zones each go beside one another; one of three or more goes alone,
  or the system kills the younger (a headless test beside either is fine). A queue that looks at the memory free just now does not do it, for the other job may still be loading:
  write down what each takes at its largest, and start one only when the sum fits. Read the largest from the kernel (`VmHWM` in `/proc/<pid>/status`, every few seconds
  while it runs), not from a glance at it; and read the limit as well: in a container it can be lower than the machine's memory (`memory.limit_in_bytes` or `memory.max` of
  one's own cgroup; here 13.7 of 16 GB), and the job that dies for it says only 137.
- Look at every picture, and say what is wrong with it before what is right.
- **Flood and walk the whole house at least once, early.** Runs of parts leave out whatever lies beside a room and not in it (cells, niches), and whatever two far parts share (a flag of one name). It is cheap: nineteen zones headless are 2.2 GB and three minutes.
- **Walk each stretch with every zone it can throw one into.** What put a visitor to sleep in one storey woke them in a cell four storeys down, in a zone that was not shown, because the cell lay beside the plan's room;
  no test with the storeys alone could know. And when a walk ends "0 passed, 0 failed", it did not walk.
- **A test room for whatever is seen from one metre** (`--try=<zone>=<script>`: a script of rows and lamps in another zone's place): every robe in every
  pose, every statue in every metal, old beside new. One such picture settled what five rounds in the room had not.
- **Measure one change at a time.** When a lamp behaves strangely, a probe script that sets one number, reads the brightness up a wall and prints a line is
  quicker than looking (it is how 16 bits of shadow depth were found out).
- Cameras in the room's own axes, in a file, one line a view: a moved room keeps its views. Prompts can be pressed from the batch.
- **Every switch has an off** (`KFxSwitch`): a look that cannot be turned off cannot be judged, nor its cost measured.
- When a room is wrong, change the light first, then the largest surface, then the dressing.
- A test that finds nothing must have been seen to find something: feed it one fault on purpose. And it says who, when and what, not only how many.
- **Have on the machine what the player has.** Some assets are in no checkout because each machine builds them (here the dressed characters, `KratorSimCrowd.has_character_pieces()`), and the building runs
  without them, on something plainer. So there were 65 good views and a green test with stand-ins; and the owner, who has them, walked in and met people who were black, who turned into one another, whose
  hats were open and whose robes flapped. Ask at the start what the scene loads only if it is there, build it, and take the pictures with it.
- **Then play the first ten minutes as a stranger does**: from the start, on foot, at the speed one walks, with nothing said beforehand. A picture shows neither a man who becomes another nor a door one does not get through.
- Say in every report how the pictures were made (GPU or software), what was measured and what was only heard or seen by a machine.
