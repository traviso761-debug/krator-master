# The Sanctum, inside (Godot)

The interior of Fulcrum's central arcology, the True Heirs' house, as one walk: from the forecourt under the clouds to the roof
garden over them. 15 zones, 52 rooms, 328 things a hand or an eye can do something with, 467 residents who live there by the sim layer's rules. `PLAN.md` says what it is and why;
`NOTES.md` says how it was made; `DELTA.md` what a critic thought of it, before and after; the skill `.claude/skills/grand-interiors` turns that into a method for the next one.

Its plan was `kits/ancients/targets/sanctum/PLAN-INTERIORS.md`; its outside is that folder's build. **Names, rites and numbers are
proposals**; nothing here is in `LORE.md`.

![The way through the house, to scale](docs/00_route.jpg)

## Run

```
godot --path godot res://sanctum.tscn                          # start on the forecourt, and walk
godot --path godot res://sanctum.tscn -- --zones=well,shell    # only these zones (quicker to start)
godot --path godot res://sanctum.tscn -- --no-gi               # without the light bake; --rebake makes it anew
```

Every run takes a lane (`CLAUDE.md`: `python3 tools/harness.py lock --lane rtx --priority -- godot ...`). The first run bakes each
zone's bounce (some seconds) and keeps it in `user://sanctum/`.

Walk with WASD, Shift to hurry, Space to jump; F to fly and back, H to hide the panel. The places in the menu go straight to a zone.

| Key (pad) | What it does |
|---|---|
| **E** (X) | what one looks straight at, or else the nearest thing one faces: use it, read it, look at it, open it, take it, speak to whoever it is. The line at the foot of the screen says which. At three rails it leans out over the drop, and the next step brings one back |
| **Alt**, held (LB) | outlines everything E works on: gold to use, green to read or look at, ivory to speak to, blue for what holds things, apricot for what can be taken. What one looks straight at is named |
| **Ctrl**, held (RB) | outlines only what holds things and what can be taken |
| **I** (up) | what one carries, in the party yard's inventory; an open drawer stands beside it. A double click moves a thing across, or reads a letter; what is dragged off the page is put down on the floor |
| **Esc** (Back) | shuts what is open |
| **M** | the map: a plan of the storey one stands on, with the rooms' names and the lifts. A click goes there, Shift and a click walks there |

The visitor is somebody: a high official of the Ministry of Offices, thirty-one years in service, let in once by a special dispensation (in the bag, with a
petition of their own). Whatever is looked at or read is told as that person sees it. The keys are the host map's (`krator/interact/kinput.gd`) and every one is
in the panel's `Shortcuts` as well; `krator/interact/README.md` says how another place takes the same interface.

If it ever stands still for good just after `SANCTUM ready` (seen on a machine of four cores, never tried on a larger one), every worker thread is waiting for
one shader's lock: write `[threading]` and `worker_pool/max_threads=20` into a local `godot/override.cfg` and keep that file out of git.

It needs these Git LFS files in place: `data/statues/eternian/`, `data/stations/eternian_state/`, `data/props/trade/`,
`data/vehicles/catalog-props.glb`, `-1` and `-3` (and `-2`, `-4` if a zone comes to use a piece in them) and the library sets named by each zone's `KEYS`. The residents wear the
game's character pieces where `data/characters/pieces/` is installed, and plain robes where it is not.

## The two acceptance frames

| Frame | Zone | Eye (zone's own metres) | Looks at | FOV |
|---|---|---|---|---|
| ground level | `petitions`, the nave | 0, 1.62, -9.5 | 0, 6.5, -60 | 70 |
| vista | `roof`, from behind the choir | 0, 4.02, 60.6 | 0, 10.6, 0 | 76 |

## Files

| File | What |
|---|---|
| `../sanctum.gd`, `.tscn` | the host: zones shown and hidden, air, figures, prompts, batch shots, drawings |
| `sn_plan.gd` | the plan as data: zones, frames, rooms, ways, and its own audit |
| `sn_kit.gd`, `sn_parts.gd`, `sn_mats.gd`, `shaders/` | the mason's kit, its repeated parts, the materials |
| `sn_face.gd`, `sn_smooth.gd` | faces, modelled (never a skull, eyes always shut); rough low-poly statues made round at load, their edges kept |
| `sn_colossus.gd` | the two gold colossi, cut for being seen from forty metres: the crowned head on the gate and the figure in the atrium's pool |
| `sn_zone.gd`, `sn_light.gd`, `sn_grade.gd` | a zone's lamps, bake, probes, doors, movers; the bake and its cache; the last colour table (no red) |
| `sn_z_<zone>.gd`, `sn_forum.gd` | the rooms themselves; the Forum's shops, water clock, lantern and green line |
| `sn_sim_plan.gd`, `sn_sim_layer.gd` | the residents' plan, and their sim on the shared town modules |
| `sn_touch.gd` | the interface: what E does, Alt and Ctrl, the bag, chests and drawers, joined out of the shared pieces in `krator/interact` and `krator/items` |
| `sn_lore.gd` | the 124 notes, and the 147 places they stand in: what is looked at and read, where it is, and what the visitor makes of it. Its head says who that is and how they speak |
| `sn_goods.gd`, `sn_goods_text.gd` | what can be taken and what holds it: 46 things, 17 chests with 23 drawers, lids and doors, 22 things that lie about |
| `sn_things.gd`, `things.json` | the shape of each thing for its outline: triangles cut out of the room's own mesh, inside boxes worked out beforehand by `tools/outline_boxes.gd` (run it again for a zone whose things have moved: `--of=<zones>`); `tools/outline_sheet.py` draws them all on contact sheets |
| `sn_map.gd`, `maps/` | the map in the corner of the screen: which plan belongs to the storey one is on (fourteen, and the Throat's stair has five of them), its names, and the floor under a click |
| `tools/floor_maps.py` | draws those plans out of the building's own triangles (`PLAN.md` 5). Run it again after a wall has moved: `--part=map` says when |
| `sn_walker.gd` | the visitor's body: a round foot and a straight side, because a capsule can be wedged at any upright edge |
| `sn_folk.gd`, `sn_person.gd`, `sn_servant.gd` | who one sees: the robed figures, the one they are, the steward. The dressed bodies are the game's own crowd (`KratorSimCrowd`), given out in `sn_sim_layer.gd` |
| `sn_audio.gd` | thirty sounds made at start-up; no recordings. `--fx-off=sn_sound` turns them off |
| `tools/audit_plan.py` | the plan's arithmetic |
| `docs/`, `tools/dump_plan.gd`, `tools/draw_plan.py` | the drawings: the route and the levels, then a section over a plan for each zone (`PLAN.md` 5) |
| `tools/dump_tris.gd`, `tools/coplanar.py` | finds faces that lie in one plane and would flicker (the skill's pitfalls.md says how to read it) |
| `tools/folded.py` | what an area lamp lights through a wall or a ceiling, because the engine folds its shadow: from the same `dump_tris.gd` |
| `shaders/sn_page.gdshader` | everything written: the book of those withdrawn, forms, answers, letters, desk papers (`page.*` in `sn_mats.gd`) |
| `../krator/walk_audit.gd`, `../krator/look_audit.gd` | know nothing of the Sanctum: every place where one can stand; what one sees and walks into from there (backs of faces, holes, things that are drawn and hollow); which lamps without a shadow light a room they are not in |
| `views.json`, `tools/views.py` | the standard set of 67 views, as batches for the scene's own camera |
| `tools/near.py` | what stands at a place: every drawn face within reach of a point, nearest first |
| `tools/flood_map.gd` | one place drawn by its floor, a letter a cell, and what is in the way there |
| `tools/find_holes.gd`, `tools/holes.py` | looks round from the middle of every room (with `--corners` from its corners; and from the places a zone names in its `look` meta) for places one sees out of the building through; with `--backs`, for faces one sees from behind (same file); `--rooms=<start of a name>` asks only those |
| `tools/who.py` | names the part, the stuff and the place behind each point those pictures mark |
| `tools/inside_out.py` | lists the small things whose faces enclose less than nothing: drawn inside out, or a lining (read it once, then compare) |
| `tools/stretched.py` | finds faces on which a scan is drawn out or laid at the wrong size, in every zone or in those named |
| `tools/plane.py` | names every face lying in one plane near one point: which two flicker, and which edge to move |
| `tools/pixel.py` | what stands behind a pixel of a picture (part, stuff, place, facing), or along a line of pixels: ask this first. `--also=<zone>` looks on through a door |
| `tools/beside.py` | the approved picture beside the new one; or all pairs, the most changed first: after the last change, before saying "done" |
| `tools/red.py` | the law that nothing is red, measured on pictures: the share of red in each, and where |
| `tools/culprit.gd` | stripes or a stain that no geometry explains: switches off effects and lamps one at a time and measures the mark, in a view or in a drawing (`cut`) |
| `tools/moods.gd` | one room in several lights from several places in one load, small and quick: any lamp's strength or colour by name, the bounced light, the eye. To choose a light by looking |
| `tools/shadow_cost.gd` | what a view asks for: draw calls for the picture and for the shadows, then every lamp that is drawn anew in every frame and what moves in its reach (`NOTES.md` 2) |
| `tools/settle.gd` | goes from view to view and prints how a patch of the picture settles, frame by frame: reflections, bounce, fog |
| `tools/key_clash.gd` | names of materials that two zones give to two stuffs (the last one loaded wins); the walk test's `--part=names` has it, and also finds what a zone draws with and only another gives |
| `tools/see_part.gd` | one thing out of the kit on a turntable, with one lamp and nothing round it: half a minute where its zone takes three |
| `tools/frame_time.gd` | what each of the 67 views costs a real graphics card, in milliseconds, as a table. **Not run yet: there was no card** |
| `tools/grade_preview.py` | tries the colour table on pictures already taken |
| `tools/zone_template.gd` | a room to start from |

## The residents

People are drawn only where `KMover` (`krator/kmover.gd`) puts them; the sim wishes, the mover walks. The town modules are the
shared ones (`krator/sim/town/`), the walk graph is `KTownWalk`, money is `KMoney`, trade `KTrade`, names `KSimNames`. A house keeps a
timetable, eats from drawn stores, and stops twice a day for five minutes. The visitor can greet, trade and be bowed to.

Where the character pieces are installed, 227 of the 467 have a dressed body, and always the same one (`CAST` in `sn_sim_layer.gd` says how many of each trade). The rest are
the robed figures, and stay so. Nobody is ever given another's body: that was tried first, by who stood nearest, and people changed their faces in plain view. A body may serve
one resident of the near side and one of the far side, who are never seen together, so 186 are enough. They are all dressed before the first frame. The petitioners wear
what the State's walks of life wear, by lot (`COMMONS`); clothes that are not on the machine are left out (`worn_tier`), and without any of them everybody is a robed figure.

## Tests

```
L="python3 tools/harness.py lock --lane auto --stall 10 -- godot --headless --audio-driver Dummy --path godot"
$L --script res://tests/sanctum_walk_test.gd -- --part=reach      # floods every floor, and looks straight at everything one can use from where one can stand: half a minute
$L --script res://tests/sanctum_walk_test.gd -- --part=reach --prompts=<folder>      # and writes a batch of pictures for each zone: from every [E] prompt, where a body stands for it
$L --script res://tests/sanctum_walk_test.gd -- --part=look --rays=0.3      # looks round from all of it: two and a half (0.05: one; a full million a zone: longer)
$L --script res://tests/sanctum_walk_test.gd -- --part=held       # and the other way about: is something drawn wherever one is stopped: a minute
$L --script res://tests/sanctum_walk_test.gd -- --part=lamps      # does a lamp shine through a wall into the next room? a minute and a half
$L --script res://tests/sanctum_walk_test.gd -- --part=unseen     # what is drawn that nobody can see, and what it lies in: two and a quarter, 3.2 GB
$L --script res://tests/sanctum_walk_test.gd -- --part=walk       # a visitor walks the whole way with real keys: two and a half
$L --script res://tests/sanctum_walk_test.gd -- --part=walk --from=roll --to=forum
$L --script res://tests/sanctum_walk_test.gd -- --part=things     # has everything a shape and words, does each drawer hold what it says, does what lies about lie; presses E, I, Alt, Ctrl and Esc: forty seconds
$L --script res://tests/sanctum_walk_test.gd -- --part=doors      # goes up to every door that wants something, from both sides, and asks what it says; finds the one mask that is to be taken: half a minute
$L --script res://tests/sanctum_walk_test.gd -- --part=map        # are the plans true: do the residents' ways lie on their floors, the doors on their brass, does a click put one down where it should: forty seconds
$L --script res://tests/sanctum_people_test.gd -- --side=near     # and =far: the dressed bodies themselves, lit, seated, never swapped, hands on what they carry. Only where the character pieces are: forty seconds
$L --script res://tests/walker_corner_test.gd                     # is a visitor ever held at a corner? ten seconds
$L --script res://tests/sanctum_sim_test.gd                       # the residents: half a minute
$L --script res://tests/sim/town_audit.gd -- --town=sanctum --days=2 --no-crowd --zones=none
python3 godot/sanctum/tools/audit_plan.py
```

## Switches

Each look that costs something can be left out: `--fx-off=<name>[,<name>]`. `sn_calm` the glitter's damping, `sn_depth32` the lamps' 32 bits of
shadow depth, `sn_soft` 24 samples in a soft shadow, `sn_full` reflections and bounced light at the screen's full size, `sn_sorted` the choice of lamps
that bounce, `sn_own` the visitor's shadow, `sn_round` the statues' rounding, `sn_grade` the colour table, `sn_airs` a room's own air, `sn_grille` the
openwork rails, `sn_shafts` the light one sees in the air (a window's sun, the column down the well, the beam behind the lit screen), `sn_atlas` shadow maps given out by size in 256 MB in place of 64, `sn_sunbias` the shadow allowance that no longer grows with a lamp's distance, `sn_sunedge` the edge of a window's sun as wide as the real one's,
`sn_folds` what stands before an area lamp laid in pieces, so that its light does not go through it, `sn_noon` the Forum's dim storeys behind the noon light, `sn_edges` leaves and openwork blended along their edges, `sn_sound` the sound, `sn_glim` the light in an open drawer, `khighlight` the outlines of Alt and Ctrl.

A picture batch (`--shot-batch=<file>.json`) takes a list of `{zone, eye, at, fov, out}` in world metres. A line may also `use` prompts, `run` for some
seconds, stage a state (`do`: `ring`, `wheel`, `show`, `tally`, `push`; `boat` with the metres it has gone, `bird` with the seconds since it was let go), wait `until` somebody comes by, say where the visitor stands whose shadow falls (`me`) or how strong the bounced light is
in this one picture (`gi`, a factor). For the interface: `hold` (`all` as if Alt were down, `goods` as if Ctrl were), `act` (the id of a thing, as if E had been pressed at it), `bag` (true: open). Before each picture the view is drawn 60 times at an eighth of its size (`rest`, a number), until every reflection in
sight has been made; then `wait` frames at full size, for the fog and the edges.

## Known limits

- Every picture so far is software-rendered (Mesa's llvmpipe). Frame time has not been measured on a GPU.
- The sounds have been measured, never heard by a person.
- Dressed people and robed figures stand in one queue. Close by one sees which is which.
- The light does not follow the clock: each zone keeps the hour it was made for, 08:40 at the gate to noon on the roof, while the residents' day runs on (`NOTES.md` 3).
- One house of thirty, one bay of six and one gallery stand for the rest. The doors to the others say so.
