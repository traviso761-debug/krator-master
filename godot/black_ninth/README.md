# The House of the Ninth Spoke (Godot)

The Black Ninth's monastery in the Dry Hollow, as one walk: up a gorge between eight leaning giants, through a gate whose wheel should be turned the wrong way, across two
courts, into a temple whose idol has its back to the door, and up a tower of nine storeys to the Shadow Abbot's table; and down, for whoever kneels on the cushion, to what the
house stands on. 19 zones (the outside among them), 72 rooms, twelve traps, 257 things to do, 463 to read or look at, 46 that hold something, and 118 residents and 33 visitors who keep a week of seven different days. `PLAN.md` says what it is and why; `NOTES.md` how it was
made and what is still open; `DELTA.md` what both critics said of it and what was done; the skill `.claude/skills/grand-interiors` is the method.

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
| `bn_mats.gd`, `shaders/` | the stuffs: 731 names on the material library and on what the tools below make; the signs and the Song in Xanadui (`tools/make_script.py`) |
| `bn_orn.gd`, `bn_vous.gd`, `bn_props.gd`, `bn_relics.gd`, `bn_arms.gd`, `bn_beds.gd` | the house's joinery, its arches of cut stones, furniture, stolen goods, weapons, beds |
| `bn_masks.gd`, `bn_sculpt.gd`, `bn_abbot.gd`, `bn_people.gd`, `bn_herbs.gd`, `bn_crag.gd`, `bn_roof.gd`, `bn_shadows.gd` | the nine faces; the carved figures; the Abbot's clothes with nobody in them; two hundred coats; bad herbs; rock; roofs; shadow play |
| `bn_z_<zone>.gd` and `bn_court_*`, `bn_kora_rooms`, `bn_dojo_rooms`, `bn_under_rooms`, `bn_quarters_rooms` | the zones |
| `bn_bounce.gd`, `bn_tread.gd` | which boxes of bounced light are lit from where one stands; where feet have worn the floors |
| `bn_wallway.gd`, `bn_glass.gd`, `bn_crooked.gd`, `bn_ancient.gd`, `bn_land.gd`, `bn_hill.gd` | the stair inside the wall; looking-glasses, a face of glass and water that mirrors; the wardrobe's false ones; the Ancients' machine; the hollow, the gorge, and what the hill is made of |
| `../krator/creature/nightmare_urchin.gd` | the Guest |
| `bn_words.gd`, `bn_wares.gd`, `bn_touch.gd`, `bn_stores.gd`, `things.json` | what is said about things, what can be taken and what holds it, the shapes that Alt and Ctrl outline |
| `bn_sim_*.gd`, `bn_folk.gd` | the residents, their week, the raids, the visitors, their loads |
| `bn_audio.gd`, `bn_grade.gd` | the sound, made at start-up; the colour table |
| `views.json`, `scenes.json` | 122 standard views; 34 scenes with people in them, each on its day and at its hour: for `tools/shoot.py` |
| `critique/` | the brief for a fresh critic, the first one's report, and what four of the second draft's makers wrote down, place by place (the fifth had the temple, the passage of masks, the Mouth and the top storey: `DELTA.md`) |
| `tools/` | **`shoot.py`** (every picture there is to take: the views, the scenes with people, what the prompts see, the drawings, contact sheets, a critic's folder), **`check.py`** (every test that needs no picture, by name, beside what it says when all is well) and **`studio.gd`** (one zone by itself, in minutes: which of two lights is the better one): the head of each says how. `white_sun.gd` (is every glow bounded?), `audit_plan.gd` (the plan), `name_clash.gd` (one name, two stuffs), `draw_house.py` (the drawings in `docs/`), `make_masks.py`, `make_sculpts.py`, `make_script.py`, `make_table.py` (the Sultanate in relief), `make_coins.py` (a heap of money), `make_coats.py` (the Abbot's floor), `make_hands.py`, `make_ghost.py`, `take_abbot.py` (his mask, from the tailor's file), `settle.py` (loose things laid down), `ask_land.gd` |

## Who lives there

118 residents with a bed each and 33 visitors, on the town modules (`krator/sim/town/`), from the weekday *Manḍē* on:

| Day | What a visitor can see |
|---|---|
| *Manḍē* | 18:05 the smugglers' mules on the road, 19:37 in the lower court, gone again after two in the morning |
| *Ṭyūsḍē* | before one the six Shadows of the great raid are back in their nets, by the ropes; 04:38 the raid itself comes home and is weighed in; feast at noon; the fence from half past eight in the evening |
| *Vensḍē* | dyeing day; 21:00 the small raid goes out on foot, by the cliff |
| *Tarsḍē* | 05:00 the small raid is back; 14:00 the course, before the whole house; at night two spies go up by the stair in the wall |
| *Firaiḍē* | 08:00 to 17:40 the market of other people's things; a caravan master buys his brother back |
| *Sa'arḍē* | before dawn two scouts leave as pilgrims; 07:00 to 18:00 the toll party is at the bar; silence |
| *Sanḍē* | 19:30 the Turning, the Abbot masked before his idol; 22:00 the great raid rides out |

What is carried is carried by somebody, in something with a volume and a weight, and the chest's money adds up. The residents take the stair inside the walls; a raid that is out leaves its nets, pegs
and arms racks empty. They can be spoken to; there is no trade window. A full crowd costs about a quarter of a millisecond a frame on one core; robes are simulated for the three nearest only
(`CLOTH` in `bn_sim_layer.gd`).

## Their outfits

Eleven dresses from raw wool to the Shadow Abbot's, on sheet cloth (`krator/character/kchar_cape.gd`, `kchar_skirt.gd`); what each rank wears is in `PLAN.md` section 6, the tiers are `bf11_*` and
`boss_shadow_abbot_bf11` in `data/characters/outlaw_bands.json`. **Their 204 pieces are git-ignored like every garment's and are in no bundle: a checkout makes them once, in about three minutes.** Without them these
figures fail to build.

```
cd godot/tools/godot_native_garments
python black_ninth_native.py                                                       # the garments, and four things carried in the hand
python patch_native_overlay.py out/z_outlaw_w9_black_ninth_manifest.json           # into the characters' tables; also what skin each covers
python outlaw_signature_clips.py                                                   # the Abbot's own movements, which the line before drops
```

Another checkout on the same disk can give them instead: `python godot/tools/link_pieces.py --from <checkout>`.

## Tests

```
L="python3 tools/harness.py lock --desc black-ninth --lane auto --stall 60 -- godot --headless --fixed-fps 60 --audio-driver Dummy --path godot"
$L --script res://black_ninth/tools/audit_plan.gd                                       # the plan: no two rooms in one volume, every way wide enough, every room reached and left
$L --script res://tests/black_ninth_walk_test.gd -- --part=reach                         # floods every floor; every prompt within reach of where one can stand
$L --script res://tests/black_ninth_walk_test.gd -- --part=things                        # everything has a shape and words, each drawer holds what it says
$L --script res://tests/black_ninth_walk_test.gd -- --part=walk [--from=s2 --to=s6]      # a visitor walks the whole way with real keys, through every trap
$L --script res://tests/black_ninth_walk_test.gd -- --part=doors                         # through every secret door, from both sides
$L --script res://tests/black_ninth_walk_test.gd -- --part=house                         # the house's own stair inside the walls, and that each stretch of it is short
$L --script res://tests/black_ninth_walk_test.gd -- --part=folk                          # a whole week of everybody who walks, two minutes at a time: is he in something solid?
$L --script res://tests/black_ninth_walk_test.gd -- --part=week --zones=court,shell      # the same in the lower court, with what each day of the week puts into it
$L --script res://tests/black_ninth_walk_test.gd -- --part=eyes --zones=s5,s6,s7 --in=s6   # look, lamps and unseen in one load: a room with everything that is drawn beside it
$L --script res://tests/black_ninth_walk_test.gd -- --part=settle --zones=s4             # where the loose things would come to lie (then tools/settle.py <log>)
$L --script res://tests/black_ninth_walk_test.gd -- --part=look|lamps|unseen|names       # as for the Sanctum (sanctum/README.md)
$L --script res://tests/black_ninth_walk_test.gd -- --part=reach --cells=/tmp/cells.json # also writes every walked place, for the first line below
# without a lane, on what sanctum/tools/dump_tris.gd wrote (--scene=res://black_ninth.tscn --no-gi --no-crowd --fx-off=sn_folds --out=<dump>):
python3 godot/sanctum/tools/trespass.py <dump> /tmp/cells.json                           # whose things stand where one walks; with --rooms=<audit_plan's --dump>, in a whole room
python3 godot/sanctum/tools/borders.py <dump> s4,s5                                      # lamps whose light stops where the next zone begins
python3 godot/sanctum/tools/view_miss.py <dump> godot/black_ninth/views.json <shown>     # what a standard view leaves out of what the game draws there (<shown>: sanctum/tools/view_zones.gd)
python3 godot/sanctum/tools/whose_light.py <dump> godot/black_ninth/views.json "28_ 625 385"   # which lamps light what stands behind these pixels of a view, and through which walls
python3 godot/sanctum/tools/mirrored.py <dump> godot/black_ninth/views.json "27_ 570 368"      # which lamp's own picture in the polished floor a burnt point is
python3 godot/sanctum/tools/dark.py <pictures>                                           # black holes: more than a fifth of a picture under 12 of 255, or one box of over 3 %
python3 godot/sanctum/tools/lying.py <dump>                                              # stuffs made for a floor or a vat, hung upright (dump with --hidden: also what one weekday alone brings)
$L --script res://tests/black_ninth_sound_test.gd                                        # every sound asked for exists, and is one
$L --script res://tests/black_ninth_sim_test.gd                                          # the residents and their week
$L --script res://tests/sim/town_audit.gd -- --town=black_ninth --days=2 --no-crowd --zones=none
$L --script res://tests/character/urchin_head_test.gd                                    # the Guest's face, as the characters wear it
python3 godot/sanctum/tools/open_below.py <dump> <zones> "x y z" ...                       # which lines of sight from this place go down and meet nothing: holes in roofs
$L --script res://tests/black_ninth_walk_test.gd -- --part=bounce                        # in every room: is its own bounced light lit, and nobody else's
$L --script res://sanctum/tools/cut_rooms.gd -- --scene=res://black_ninth.tscn --no-gi --no-crowd     # what each box of bounced light really covers, and which rooms lie in none
$L --script res://tests/two_houses_test.gd                                               # this house and the Sanctum in one run: neither changes the other's stuffs
```

All of these by one command each: `python3 godot/black_ninth/tools/check.py <folder> quick|house|sanctum|look|...` (what the looking tests find every time and somebody has let stand: `NOTES.md` section 7).

`--zones=a,b` after the `--` loads only those: a test of two or three zones takes half a minute. `--to=x` stops where stretch x begins. A flood of part of the house reports the doors into what is not
loaded as edges; and the four cells on the lowest giant's footing, which one can jump to and from.

## Switches

`--fx-off=<name>[,<name>]`, the Sanctum's (`sanctum/README.md`) and these: `bn_coarse` the coarser versions of large parts, `bn_glass` the looking-glasses, `bn_boxes` the choice of
the boxes of bounced light (without it all of them are lit, and the engine takes whichever two come first), `urchin_head` the Guest's own head on those who wear it; `sn_shafts` leaves out the spokes of light in the temple's air.

Pictures: `python3 godot/black_ninth/tools/shoot.py views <folder> all` (or `05,22b,crown`), `people`, `deeds`, `draw`. A batch by hand is the Sanctum's, with `do` words of its own: `day=186` (the sim goes to that day), `mask_on`, and the deep's `low`, `go=`, `hold=`, `lamp=`, `room=`, `time=`, `set`.

## What is not proven

- **GPU, sound, and second critique are done** (2026-12-29, NVIDIA GeForce RTX 5060 Laptop GPU 8 GB): all 122 standard views, 34 people scenes (`1280 x 720`), and 7 architectural drawings rendered on GPU; `1600 x 900` frame times measured (`4,628 MB` VRAM, `10.3–31.4 ms` GPU across 22 zone-peak views, `NOTES.md` §2); `white_sun.gd` proved on GPU (0/260 clamped); all 72 procedural sounds listened to by ear and refined; fresh blind second critic (`critique/SECOND-REPORT.md`) followed by one cure round and a 122-view sign audit (`DELTA.md` §2b).
- The 204 outfit pieces are git-ignored and generated locally by `black_ninth_native.py` (or linked via `link_pieces.py`).
- The house is its own standalone scene for owner inspection. It is not mounted in the open world yet (`xa_placed_sites_mount.gd` at Dry Hollow `1038, 1552`), and `godot/sanctum/` remains in place pending the owner's decision to move shared interior machinery to `godot/krator/interior/`.
