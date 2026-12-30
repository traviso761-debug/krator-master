# Hand-off for Gemini: the citadel of Erehwon, what is left (2026-12-30)

The Xanadu citadel (palace, grounds, Pleasure Dome, household, the hill and the town below it) is **built and furnished from end to
end and can be walked**. What is left is checking, a list of known faults, and polish. Nothing has to be designed again.

- **Branch:** `claude/eloquent-carson-vwlgqz`, everything pushed. Push nowhere else and open no pull request unless the owner asks.
- **Scene:** `godot/citadel.tscn` (home screen: "The Citadel of Erehwon"). In the open world: `xanadu_open.gd -- --drawn --citadel`.
- **Size:** 35 zones, 172 rooms, 1,276 things to use, read, take or look at, 333 residents with a week of their own, 114 townspeople
  and 23 passers-by besides, 103 doors, 183 sounds.

## 1. Read first

1. `godot/citadel/README.md`: how to run it, what to do after which change, every test. It is short and it is current.
2. `godot/citadel/PLAN.md`: section 2 (the two fixed rules), **2a (tone and colour)**, 9 (things, notes, outlines), 10 (how it is built),
   11 (what only the owner decides). Do not read all of it at once: it is 120 KB.
3. `godot/citadel/critique/report3.md`: the critic's last report, picture by picture. `views.json` beside it holds the standpoint of
   each of its sixty pictures.
4. `godot/CLAUDE.md` and the skill `grand-interiors`.

## 2. What the owner has ruled (outranks everything below)

- *"I want something that would impress an architect, a video game designer, and Alejandro Jodorowsky himself."* Psychedelic through
  motifs, furnishing and light, but *"clearly a plausible building made out of locally available materials"*.
- *"I'd prefer to avoid it looking like a kid's show"*, and later: *"we don't need to desaturate the whole city. Xanadu is meant to be
  extravagant and colorful"*, *"The palace itself should be colorful and a bit psychedelic too"*. So: full colour, on real, worn
  surfaces. What makes a thing childish is its shape and its flatness, never its colour.
- The Pleasure Dome stays **black, white and gold**. It is a standalone scene first and must slot into the open-world site.
- *"this does not look like a useable staircase"*, *"flower bed on the left here looks flat"*: what is for use must look usable from
  where one first sees it, and **whatever is only painted on the ground is seen to be flat within about 40 m of a path**.
- The interface (E, Alt, Ctrl) belongs to the Sanctum (`godot/sanctum/sn_touch.gd`). Here is only its content.
- No hooked or whirling crosses, no sunburst emblem, no real-world script on anything; the household is a court with its politics,
  nothing sexual.

## 3. Tools

Everything takes a lane (`tools/harness.py`); the first two do that by themselves. Set `GODOT` if the executable has another name.

```
python3 godot/citadel/tools/look.py --views=67,83,114 --out=<folder>       # the critic's pictures again, from the same spots
python3 godot/citadel/tools/look.py --places=ice,dome --out=<folder>       # every room of these zones, as the list of places sets one down in it
python3 godot/citadel/tools/look.py ice a:-6.6,1.65,7.4:-13.4,1.8,13:62    # any standpoint: name:eye:target:fov:hour:prompt@seconds:day
python3 godot/citadel/tools/all_tests.py [walk hill ...] --out=<folder>    # every test, or those named, and what failed
godot --headless --path godot -s res://citadel/tools/chk.gd                # compiles all 370 scripts and shaders
```

The Python tools that draw or measure (`make_*.py`, `at_work.py`, `make_walk.py`) want `numpy`, `scipy` and `Pillow`.
On a machine with a small memory: `CD_TEX=2` in the environment halves every texture.

**After moving a floor, a solid or somebody's place**, the ways must be learnt anew (`<raw>` is any folder outside the repo):
```
godot --headless --path godot -s res://citadel/tools/dump_plan.gd -- <raw>/plan.json
godot --headless --path godot -s res://citadel/tools/walk_raw.gd  -- --no-gi --out=<raw>
godot --headless --path godot -s res://citadel/tools/drawn.gd     -- --no-gi --zones=<changed> --out=<raw>/drawn     # the first time: all zones
cd godot/citadel/tools && CITADEL_RAW=<raw> python3 make_walk.py && CITADEL_RAW=<raw> python3 at_work.py             # writes data/walk.json; who has nothing under the hands
python3 godot/citadel/tools/all_tests.py ways week
```

## 4. Tests: where they stand (30 December, on the state that is in the repo)

| Test | Result |
|---|---|
| compile (370 scripts and shaders) | all |
| plan | 33 passed, 0 failed |
| words (every note, every thing) | 34, 0 |
| hill (roads, waters, steps, crops, the town's people) | 12, 0 |
| walk (floors, rails, links, 1,495 things within reach, 189 places) | 6, 1: of the 189 places one stood in a pier of the Dome (`dome.hall`); it has been moved, and the test has to say so once more |
| ways (the walk graph against the solids) | 5, 0 |
| doors | 13, 0 |
| hand (use, read, open, take) | 35, 0 |
| mount (the seam with the open world, against a stand-in) | 29, 0 |
| sound | 39, 0 |
| the full week, 333 people | 24, 0 |
| town audit, seven days | 25, 0 |

`python3 godot/citadel/tools/all_tests.py` runs them all, two at a time (about 17 minutes on four cores), and prints what failed; with names it runs only those, `--help` lists them. They are not in the
nightly list of `tools/test_all.py`. A test of one zone (`--zones=dome`) says "no way leads there" of every room, because the way in is through the rest of the house.

## 5. Changed in code, not yet seen in a picture: look at these first

One command draws most of them: `look.py --views=68,69,75,82,83,88,96,111,114,115,116,117`.
Seen on 30 Dec and good: the eastern road that now joins at the head of the white water (67), the three real mirrors in the robing room.

| Picture | What was changed | What to look for |
|---|---|---|
| 68 | the verge and the crops beside the road up to the great stair | nothing grows out of the paving |
| 69 | small window panes that each lean a little; a young ginkgo with a trunk instead of a pillar of leaves | the window in the stone foot no longer reads as a hole |
| 82, 111 and every hoop lamp | the oil glasses are shorter and the flame stands over the lip (seen in the studio only) | no more "bulbs hanging head down" |
| 83 | corbels where the bridge meets the wall; the painted leaves under the stair laid without mirroring | the upper flight visibly rests on something |
| 88 | the scullery's outflow is a rope of water out of a copper gutter | no "blue plank"; the pail under it |
| 96 | the library's capitals have a core; its painted floor redone | |
| 114 | the Bowl's steps have pale edges, a gauge beside them | the steps read from above |
| 115 | the Night Garden's hour lamp: a copper pan with linen like a drum's skin; the hour stones' edges turned right side out | (20.5 h) |
| 116, 117 | a short weeping willow and a golden ginkgo in the household's court; greener flax, deeper oranges, brushed lime on the trunks, thinner cords in the orchard | |
| `decree` `closet` | the listening tube stood backwards in its wall and is turned round, its small end over the cushion; more lamp | one sees at once what the room is for: `look.py --places=decree.closet` |
| `mint`, `divan` ledger presses | dark blue lacquered doors instead of plain boards | |

Then the atlas: `look.py --places=<zone>` for the zones whose standpoints were moved but not looked at since: **wheel sultan divan kitchen
under harem dome mint seals guard temple envoys bath yard street sea ice way upper tower night rills forest chasm bowl vizier gate talar**.
(Seen and good: spine, court, waiting, cups, feast, decree.) A bad one is corrected by hand in `data/places.json`: `[x, y of the floor, z, yaw, pitch]` in world metres,
looking along (-sin yaw, sin pitch, -cos yaw).

## 6. Known faults still open

From the critic's third report; the numbers are the pictures'. **Broken things first, then what looks like a toy, then finish.**

1. **70, the city from the lake.** The most important single view, and still "a model railway": houses as equal cubes in level rows, an empty sky, no lake in the
   frame. Begun and not finished: a lower standpoint that has the water in it (eye 0,-166.5,-640 to 0,-100,-100, fov 46, 16.7 h); clouds (`sky.cover` 0.5 to 0.7: the shared sky
   shows none at its default of 0.32); more haze by distance; smoke over some roofs; tone and height varied from house to house (`cd_town.gd`, `shaders/cd_town.gdshader`).
2. 73: everybody in the great court stands in one loose row at the left. 74: a man in green without a neck. 117: nobody picks in the orchard. 116: nobody in the household's court in the
   afternoon. Many rooms are empty at the hour of their picture; `tools/rollcall.gd` says who is where.
3. 83: a root of the mulberry ends in a flat sawn disc. 87: onion strings like flat coins, chopping blocks bare stumps. 88: plates like rolls of cloth, a hoop without lights.
   69: flowers stand on the coping without soil. 68: crops grow out of the paving beside the road.
4. 78: white boards in the vault's upper half-windows. 81: the right half of the bedding store is bare. 89: the view through the hub's upper openings is flat blue bands.
   116: posts that end in onion knobs without a plinth. The strip beside the lower crossing (18,-153.9,-273 to 46,-156.4,-262, zone `walls`) may still be bare earth.
5. Patterns that break into dots or stairs at a distance: 75 (painted branches), 81 (railing), 86 (stepped inlay), 96 (far shelves), 114 (beds far off, silver leaves), 115 (raked lines).
6. Worn paint that reads as cowhide on the turquoise houses; the kitchens' apples too glossy, their blue very even.
7. Water: the sizes of the 32 foam patches (`Flow.foam`) were chosen without being seen; stones at the feet of the terraces' falls are not wet.
8. From the first two reports, in general: some amber light by day; soot tongues; traces of work half done; pictures at other hours than noon.

**Not faults, though they look like it:** white voids, pale patches or hanging wall ends where a neighbouring zone was not loaded (`--zones=`); a line "Error loading image" for the
moons, "RID" leaks and "Cannot set a buffer on a Multimesh" in the logs; the seven yak-tail standards on the gate; the bare, dim rooms that PLAN.md names (contrast on purpose).

## 7. Larger pieces not done

- **The rest of the critique.** Eleven pictures have never been criticised: 99, 106, 118 to 126 (the town's gardens, squares, still pool, stable, roof garden). Then a ranking over
  everything: the thirty worst faults, the ten strongest places, what is missing altogether. Give it to a fresh agent that has not seen the code.
- **`plans/section.jpg` is out of date** (it shows the old stair to the lake). `tools/draw_section.py`, about an hour without a graphics card, minutes with one.
  Idea, unbuilt: the whole north front as one drawing (`plans/north-front.jpg`) by the same camera.
- **Outlines** (`things.json`, what Alt draws) are older than some things: run `sanctum/tools/outline_boxes.gd -- --scene=res://citadel.tscn --no-gi --whole=16 --zones=<zone> --dump=<folder>`,
  one zone a run, for land chasm night street bowl decree kitchen harem waiting temple mint wheel ice sultan envoys dome divan talar court cups spine; then the words test.
- **Slits of light:** `tools/look_round.gd --holes` has been run for bowl, night, rills, forest, chasm, street and yard; not for court, upper, talar, temple, guard, bath, gate, sea, ice.
- **Cost.** Never measured on a real card. The heaviest views are the town's gardens (47,812 plants), the still pool and other mirrors (a second camera each) and the painted passage's
  wall shader. Every effect has an off switch (`--fx-off=`): `twin`, `cd_splash`, `cd_keen`, `cd_haze`, `cd_vine`, `cd_life`, `cd_squares`, `cd_baradari`. `tools/weigh.gd` counts triangles.

## 8. Only on the owner's machine

1. `python3 godot/citadel/tools/needs.py` names the texture sets that are still LFS pointers and prints the one command that fetches them. Do this before the first start.
2. The frame rate, first in the town's gardens and at the still pool.
3. The last walk in the real open world (`--drawn --citadel`): the drawn ground is not in git, so the seam has been proved against a stand-in only.
4. The sound has been measured and looked at as spectrograms. **Nobody has listened to it.**

## 9. Traps that cost the most time

- **Look at the picture.** Headless tests said yes to a stair nobody could climb and to foam that had been drawn face down for a week. Read the log beside each picture too:
  a failed shader is plain white, an unknown stuff magenta, and a script error silently ends one function and leaves the rest standing.
- **Read a room's notes before changing it** (`cd_words*.gd`, by `zone` and key). They name colours, counts and places ("thirty-one knives, and one of them is in the wrong place"), and the
  words test only checks some of them. If the thing changes, its note follows; nothing may be described that cannot be seen.
- Front faces wind clockwise. A hand-made buffer (`k.buf`) needs its order checked against its normal.
- A stuff belongs in `cd_mats.gd`'s table `CD`, a family of free colours (`"pt.#7a3a33"`) in `FAM`; a single stuff put into `FAM` is never found.
- Colours are multiplied, and warm lamps take the blue out: greens and blues are written greyer, reds on big sunlit walls at about 4:1 red to green, or they burn orange. PLAN.md section 7,
  "The colours, place by place", ends with the numbers.
- `make_fine.py` and `make_pebble.py` without a name draw **all** pictures anew. After `make_folk.py --some/--heads/--things` the last run before a commit is a full `--dress`.
- `make_walk.py` must have run before the paper simulation knows a new place, and a picture queued before that uses the old ways.
- Memory: the whole house headless is about 8 GB, `walls,land,shells` with people up to 14. One heavy render at a time.

## 10. For the owner

**Mine, and yours to strike:** in LORE.md 6.13 everything marked *proposed* (the house of Kolariji's 194 years and seventeen reigns, which reign each named Sultan had, the Dome black and
white in mourning); the narrator of all the notes, a valuer from the pawn-house by the harbour, and the story of the lost lamp; every invention of the rooms. PLAN.md section 11 has the rest.

**Open questions:** which arcology's people founded which kingdom (Gihon, Erewhon); what the Black Ninth fell out with the other Orders over; the present Sultan's name.

**Corrections to what I told you on the way:** the hill has eleven banks, not ten. The small door to the Sultan's lattice was never blocked; my measurement took its closed leaf for a wall. The
company at the gate is the Gate Company, not one "of the parasol". 333 people live and work here, not 303. The octagon went from 5,428 to 3,624 draw calls, not from 11,300. The kitchen's "dead
grill" was a black cloth with thirty-one knives that one could not see. Two people do turn the great wheel with a hand on the rail. That all places in the list can be stood on
was not so: when it was tested at last, two of the 189 (the Room of Tea, the Hall of Feasts) were wrong, and have been moved. The "brick-like steps" in the southern hill were my own sampling, not your data.
