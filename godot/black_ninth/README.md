# The House of the Ninth Spoke (Godot)

The Black Ninth's monastery in the Dry Hollow, as one walk: up a gorge between eight leaning giants, through a gate whose wheel should be turned the wrong way, across two
courts, into a temple whose idol has its back to the door, and up a tower of nine storeys to the Shadow Abbot's table; and down, for whoever kneels on the cushion, to what the
house stands on. 20 zones, 71 rooms, twelve traps, about 150 people who keep a week of seven different days. `PLAN.md` says what it is and why; `NOTES.md` how it was
made and what is still open; the skill `.claude/skills/grand-interiors` is the method.

**In one sentence:** a prism run backwards: eight colours go in at the gate, and black comes out at the top.

It is the second house on the Sanctum's machinery (`godot/sanctum/`): the host, the mason's kit, the zone, the bake, the touch layer and the tests are the Sanctum's own files,
with seams where the two houses differ, and never copies.

![The tower, cut open](docs/01_tower.jpg)

## Run

```
godot --path godot res://black_ninth.tscn                            # start at the last bend of the road, and walk
godot --path godot res://black_ninth.tscn -- --zones=temple,kora     # only these zones (quicker to start)
godot --path godot res://black_ninth.tscn -- --no-gi                 # without the light bake; --rebake makes it anew
```

Every run takes a lane (`CLAUDE.md`: `python3 tools/harness.py lock --lane rtx --priority -- godot ...`). The first run bakes each zone's bounce and keeps it in `user://sanctum/`.

Walk with WASD, Shift to hurry, Space to jump; F to fly and back, H to hide the panel. The places in the menu go straight to a zone.

| Key (pad) | What it does |
|---|---|
| **E** (X) | what one looks straight at, or else the nearest thing one faces: use it, read it, look at it, open it, take it, speak to whoever it is. The line at the foot of the screen says which |
| **Alt**, held (LB) | outlines everything E works on: gold to use, green to read or look at, ivory to speak to, blue for what holds things, apricot for what can be taken |
| **Ctrl**, held (RB) | outlines only what holds things and what can be taken |
| **I** (up) | what one carries; an open drawer stands beside it |
| **Esc** (Back) | shuts what is open |

One comes as a pilgrim who has not been told anything: a strip of black yak hair for a pass, a cord of eight coloured threads, a bowl. The clock starts at a quarter to six on
the evening of a *Manḍē*; a game day is 72 minutes, so that a visit of forty minutes sees the smugglers come at seven, and is at the top of the tower at dawn.

**Nobody is told how the house works, but somebody wrote it down:** the notes on things are the numbered inventory of the Keeper of the Left-hand Book, a captive of eleven years. Whoever
wants to be spoilt reads `PLAN.md`, sections 1 to 3 and 9.

## Files

| File | What |
|---|---|
| `../black_ninth.gd`, `.tscn` | the host, on `../sanctum.gd`: the clock, the week, falling and being carried, what one owes, the neighbours one sees |
| `bn_plan.gd` | the plan as data: zones, frames, rooms, ways, storeys, colours, where two zones see each other, and its own audit |
| `bn_mats.gd`, `shaders/` | the stuffs: 300 names on the material library; the signs and the Song in Xanadui (`tools/make_script.py`) |
| `bn_orn.gd`, `bn_props.gd`, `bn_relics.gd`, `bn_arms.gd`, `bn_beds.gd` | the house's joinery, furniture, stolen goods, weapons, beds |
| `bn_masks.gd`, `bn_sculpt.gd`, `bn_abbot.gd`, `bn_people.gd`, `bn_herbs.gd`, `bn_crag.gd`, `bn_roof.gd`, `bn_shadows.gd` | the nine faces; the carved figures; the Abbot's clothes with nobody in them; two hundred coats; bad herbs; rock; roofs; shadow play |
| `bn_z_<zone>.gd` and `bn_court_*`, `bn_kora_rooms`, `bn_dojo_rooms`, `bn_under_rooms`, `bn_quarters_rooms` | the zones |
| `bn_wallway.gd`, `bn_glass.gd`, `bn_ancient.gd`, `bn_land.gd` | the stair inside the wall; looking-glasses; the Ancients' machine; the hollow, the hill and the gorge |
| `../krator/creature/nightmare_urchin.gd` | the Guest |
| `bn_words.gd`, `bn_wares.gd`, `bn_touch.gd`, `bn_stores.gd`, `things.json` | what is said about things, what can be taken and what holds it, the shapes that Alt and Ctrl outline |
| `bn_sim_*.gd`, `bn_folk.gd` | the residents, their week, the raids, the visitors, their loads |
| `bn_audio.gd`, `bn_grade.gd` | the sound, made at start-up; the colour table |
| `views.json` | 108 standard views, for `../sanctum/tools/views.py` |
| `tools/` | `audit_plan.gd` (the plan), `draw_house.py` (the drawings in `docs/`), `make_masks.py`, `make_sculpts.py`, `make_script.py`, `make_table.py` (the Sultanate in relief), `make_coats.py` (the Abbot's floor), `make_hands.py`, `make_ghost.py`, `take_abbot.py` (his mask, from the tailor's file), `settle.py` (loose things laid down), `ask_land.gd` |

## Tests

```
L="python3 tools/harness.py lock --desc black-ninth --lane auto --stall 60 -- godot --headless --fixed-fps 60 --audio-driver Dummy --path godot"
$L --script res://black_ninth/tools/audit_plan.gd                                       # the plan: no two rooms in one volume, every way wide enough, every room reached and left
$L --script res://tests/black_ninth_walk_test.gd -- --part=reach                         # floods every floor; every prompt within reach of where one can stand
$L --script res://tests/black_ninth_walk_test.gd -- --part=things                        # everything has a shape and words, each drawer holds what it says
$L --script res://tests/black_ninth_walk_test.gd -- --part=walk [--from=s2 --to=s6]      # a visitor walks the whole way with real keys, through every trap
$L --script res://tests/black_ninth_walk_test.gd -- --part=doors                         # through every secret door, from both sides
$L --script res://tests/black_ninth_walk_test.gd -- --part=settle --zones=s4             # where the loose things would come to lie (then tools/settle.py <log>)
$L --script res://tests/black_ninth_walk_test.gd -- --part=look|lamps|unseen|names       # as for the Sanctum (sanctum/README.md)
$L --script res://tests/black_ninth_sound_test.gd                                        # every sound asked for exists, and is one
$L --script res://tests/black_ninth_sim_test.gd                                          # the residents and their week
$L --script res://tests/sim/town_audit.gd -- --town=black_ninth --days=2 --no-crowd --zones=none
$L --script res://tests/character/urchin_head_test.gd                                    # the Guest's face, as the characters wear it
```

`--zones=a,b` after the `--` loads only those: a test of two or three zones takes half a minute.

## Switches

`--fx-off=<name>[,<name>]`, the Sanctum's (`sanctum/README.md`) and these: `bn_coarse` the coarser versions of large parts, `bn_glass` the looking-glasses, `urchin_head` the
Guest's own head on those who wear it; `sn_shafts` leaves out the spokes of light in the temple's air.

A picture batch is the Sanctum's, with `do` words of its own: `day=186` (the sim goes to that day), `mask_on`, and the deep's `low`, `go=`, `hold=`, `lamp=`, `room=`, `time=`, `set`.
