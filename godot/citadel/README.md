# The Citadel of Erehwon (Godot)

The Sultan of Xanadu's palace on its bluff over the lake: the palace itself, the Pleasure Dome, the household's court, the Grand Vizier's house, the bath, the
ministries, the guard, the yards that feed all of it, and the gardens between them. 35 zones, 172 rooms, 1,276 things a hand or an eye can do something with,
333 people who live there or come up from the town, for a week, and begin again. `PLAN.md` says what it is and why, and what in it is a proposal (*(p)*): names, rites and numbers are,
unless `LORE.md` has them.

What is left to do is in `HANDOFF-GEMINI-CITADEL-2026-12-30.md` (repo root): what has not been looked at yet, the known faults, what only a real graphics card can show.

## Run

```
godot --path godot res://citadel.tscn                            # start before the gate, and walk
godot --path godot res://citadel.tscn -- --zones=decree,feast    # only these zones (quicker to start; a door to a zone that is left out opens on the sky)
godot --path godot res://citadel.tscn -- --hour=21.2 --day=5     # another time: day 5 is the evening of the Feast
godot --path godot res://citadel.tscn -- --no-gi                 # without the light bake; --rebake makes it anew; --no-people leaves the house empty
```

Every run takes a lane (`CLAUDE.md`: `python3 tools/harness.py lock --lane rtx --priority -- godot ...`). The first run bakes each zone's bounce and keeps it.
The whole of it takes a minute and a half to build (four cores, no graphics card), behind Krator's loading screen, which says what is being set out just then
(`citadel.gd LOAD_STEPS`; a test or a picture run has everything at once; `--fx-off=cd_load` does without; `--load-shot=<png>` pictures the screen and the first look, and ends).
Whatever is not in the plan as a zone (`land`, `walls`, `shells`) is what one sees from outside; load the three for any view out of doors.

Walk with WASD, Shift to hurry, Space to jump; F to fly and back, H to hide the panel. The list in the panel has every room by its name, quarter by quarter, then seventeen places in the town below and
five views from the air: choosing one sets one down there. The map beside it (M) shows the house from above and, under a roof, the rooms of the storey one is on: a click on a room goes there, a click
elsewhere flies there, with Shift one is set down on the very spot. Its dots are the people, where they are at this minute; the golden one is the Sultan (`cd_guide.gd`, `data/places.json`; `--fx-off=cd_guide`).

| Key | What it does |
|---|---|
| **E** | what one looks straight at, or else the nearest thing one faces: use it, read it, look at it, open it, take it, sit or lie down on it, speak to whoever it is |
| **Alt**, held | outlines everything E works on: gold to use, green to read or look at, ivory to speak to, blue for what holds things, apricot for what can be taken |
| **Ctrl**, held | outlines only what holds things and what can be taken |
| **I** | what one carries, in the party yard's inventory; an open chest stands beside it |
| **Esc** | shuts what is open |

The interface is the Sanctum's (`godot/sanctum/sn_touch.gd`, `krator/interact/README.md`); here is only what it speaks of. The visitor is somebody: a valuer from
the pawn-house by the harbour steps, sent in to put a figure on every single thing. What is looked at is told as that person sees it (`cd_words.gd`).

**In the open world** it stands on its own bluff when `xanadu_open.gd` is run with `-- --drawn --citadel` (off without the flag: `PLAN.md` section 2). Its ways,
its water and its ground meet the town's; `tests/citadel_mount_test.gd` walks the seam. That has been proved against a stand-in of the town
(`tools/stand_in_world.tscn`), since the drawn ground is not in git: **the last walk through the real one, and any measure of its frame rate, has still to be done on a
machine that has it.**

It needs these Git LFS files in place: the picture sets its stuffs and plants name (`core/materials/library/` and `patterns/`: `python3 godot/citadel/tools/needs.py`
lists those that are still pointers in this checkout, and prints the one command that fetches them), `data/vehicles/catalog-props*.glb`, and `citadel/data/folk/*.bin`.
A set that is only a pointer shows as white squares (a leaf) or as one plain colour (a wall); a stuff that does not exist, in loud magenta, and is named in the log.

## When something has been changed

| Changed | Do |
|---|---|
| the plan (`cd_plan.gd`), the water (`cd_water.gd`) | the plan test; `tools/dump_plan.gd`, then `tools/draw_plan.py` for the two sheets in `plans/` |
| the axis (gate, court, palace, tower), the gardens, the roofs | `tools/draw_section.py`: the long section over the ground floor, and everything from above, drawn by the scene's own camera (`plans/section.jpg`, `plans/roofs.jpg`; an hour each without a graphics card) |
| the hill under the town (`cd_andenes.gd`, `cd_white.gd`, `cd_quarters.gd`, `cd_baradari.gd`, `cd_squares.gd`, `cd_lanes.gd`, `cd_ground.gd`, a lane, a house on it) | the hill test (it walks with everybody who lives there as well) |
| a plant, or the picture it is cut from | `tools/plants.gd`: every plant in a plot of its own with its name under it |
| a floor, a door, a piece of furniture | the walk test and the doors' test; then the ways: `tools/walk_raw.gd`, `tools/make_walk.py`, `tests/citadel_ways_test.gd`; then the chair's: `tools/chair_ways.gd` |
| a thing one can look at | its words, its outline (`PLAN.md` section 9), the words and the hand test |
| a window or a wall outside | `tools/dump_panes.gd` for that zone, `tools/shades.gd`, `tools/gi_gaps.gd` |
| the height of a ceiling or a vault | `tools/poke.py`: does it come up through the floor above? |
| a box of bounced light (`z.bounce`) | `tools/gi_gaps.gd`, `tools/gi_second.gd` |
| the kit's shapes, a catalogue piece | `tools/bad_points.gd` |
| walls, stairs, anything with a back | `tools/look_round.gd` for the zone and whatever one sees from it |
| the lowest floors, the outer wall | `tools/make_mount.py --check`, the mount test |
| who works where and when (`cd_sim_plan.gd`) | the week's test, the town audit |
| water, a fire, a wheel, a bell, a room's size | the sound's test; `tools/listen.gd` records what one hears at a place (`-- <folder> --sound --no-gi <name>=<zone>:<x>,<y>,<z>[:<hour>[:<day>]]`: see its head) |
| the figures (`tools/make_folk.py`) | `tools/folk.gd` draws them on a sheet: full figure, face, back, feet, throat, mouth (with `BY_SLOT=1` in the environment every layer of the clothes in a flat colour of its own). The carvings on the great stairs are measured from them: `tools/relief.gd`, then `tools/make_relief.py` (its head says how) |

## Tests

```
L="python3 tools/harness.py lock --lane auto --stall 90 -- godot --headless --path godot"
$L -s res://tests/citadel_plan_test.gd                                                             # the plan, the water and the Song as data
$L -s res://tests/citadel_walk_test.gd -- --no-gi --no-people                                      # a visitor's body in every room, down the steps to the road, at every thing, along every edge: three minutes, 8 GB
$L -s res://tests/citadel_doors_test.gd -- --no-gi --no-people                                     # every doorway has its door, it opens wide enough and shuts tight: two minutes
$L -s res://tests/citadel_sound_test.gd -- --no-gi --sound                                         # every sound is played by something, comes by the doors, and each room has its echo: two minutes
$L -s res://tests/citadel_words_test.gd                                                            # every thing has words, and what they name is there
$L -s res://tests/citadel_hand_test.gd -- --no-gi --zones=court,tower,under,vizier,street          # E, Alt, Ctrl, the bag, a purchase, the two endings
$L -s res://tests/citadel_ways_test.gd -- --no-gi --no-people                                      # the household's ways against the real floors
$L -s res://tests/citadel_sim_test.gd                                                              # a week lived: everybody where the plan wants them, fed and in bed; the Sultan carried
$L -s res://tests/sim/town_audit.gd -- --town=citadel --days=7 --no-crowd --zones=none             # the rules every town of the game keeps
$L -s res://tests/citadel_mount_test.gd -- --citadel --no-gi --zones=land,walls,shells,gate,court  # the seam with the open world
$L -s res://tests/citadel_hill_test.gd -- --no-gi --no-people --zones=land,walls,shells            # the hill is solid wherever it is drawn, every gardeners' stair on it can be climbed, and one can stand before all there is to look at: a minute
```

## Files

`PLAN.md` section 10 lists them. In short: `../citadel.gd` is the host; `cd_plan.gd`, `cd_water.gd` and `cd_song.gd` are the design as data; `cd_z_<zone>.gd` builds a
zone (the Wheel House's rooms are `cd_wheel_<room>.gd`) and `cd_shell_<place>.gd` the outside of a house; `cd_kit.gd`, `cd_parts.gd`, `cd_sets.gd`, `cd_craft.gd` and `cd_mats.gd` are what they build with, on the
Sanctum's mason's kit; `cd_words*.gd`, `cd_wares*.gd`, `cd_holds.gd` and `cd_shapes.gd` are what one reads, takes and opens; `cd_sim_*.gd`, `cd_folk*.gd`,
`cd_people.gd` and `cd_talk.gd` are the people.
