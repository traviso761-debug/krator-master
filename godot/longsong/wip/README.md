# Longsong, the work in progress (saved 2026-12-29)

The revamp was paused by the owner to save usage. Everything is in the repo: finished parts at their own places under `godot/longsong/`, and here what is not proved yet.
Godot does not read this folder (`.gdignore`). The design is in `../PLAN.md`, `../ZONES.md`, `../NOTES.md` and `../BUILDING.md`; the lead's own notes, with the design of the fifteen hamlets, in `LEAD-NOTES.md`.

## 1. Where the 34 zones stand

| state | zones |
|---|---|
| finished, tested, looked at | front, asking, hall, glass, assembly, round, neck, chapels, red, catalogue, stacks, restore, deep, keepers, readers, testimony, school |
| built, all three quick tests pass, last night pictures not looked at | table, kitchen, cells, debate, garden |
| built, compile clean, some checks still fail (below) | chronicle, silence, abbot, hours |
| not begun (briefs `briefs/full_F2.txt`, `full_G1.txt`, `full_G2.txt`) | dojo, stillness, closed; welcome, tithe; press, hands, run |

Checks run on 2026-12-29 with `bash godot/longsong/tools/walk.sh <zones> reach|things|names` (passed/failed). `eyes`, `look` and `lamps` were not run again on the nine.

| zones | reach | things | names | what fails |
|---|---|---|---|---|
| table,kitchen,cells | 16/0 | 29/0 | 5/0 | nothing |
| debate,garden | 16/0 | 29/0 | 5/0 | nothing |
| chronicle,silence | 13/3 | 28/1 | 4/1 | a room not walked into, a prompt out of reach, something lying in the air, one text that speaks to the player |
| abbot,hours | 13/3 | 27/2 | 5/0 | a room not walked into, a prompt out of reach, floor outside the plan, a shape with nothing in it to outline, something lying in the air |

Some of the failures of `reach` may come from the neighbour not being built in that run (the way in from `red` or `round`): run it with the neighbours before mending.
Known besides: the windows of the Hall of Hours are dark by day and bright by night; the Neck's second bounce volume takes in 35 lamps of 32 (deep and keepers reach into it).

## 2. The residents (`../ls_sim_{plan,week,layer,goods,stage}.gd`, `../tools/sim_day.gd`, `godot/tests/longsong_house_sim_test.gd`, `godot/tests/sim/adapters/longsong_house.gd`)

All five stages are written: 1,673 people, meals, goods in containers, carriers, money, the week, visitors, tithe, Gifts. The scene starts with it (`--sim`, compiled clean on 2026-12-29).
The last full run was one version earlier: 4 of 41 checks of the house's own test failed (one novice's gap between meals, the keepers' table served too late, tea to it, novices sent behind the third ropes on Tarsḍē);
the town audit failed 2 of 25. **The mends for these are in the files but have not been tested.** Next: run the test and the audit; then the four lines for `someone_at` in `longsong.gd`
(`briefs/sim_report_notes.txt`) before the crowd goes in. Figures and state: `briefs/sim_progress.md`. `../data/walk.json` (the web of ways) is made by `tools/sim_export.gd` and must be made again when zones change.

## 3. The hamlets (`hamlets/`: same paths as under `godot/`, to be laid over the house's files)

- *Compiled and seen in pictures*: the valley's ground with natural lake shores (`ls_land.gd`, `ls_out.gd`), the stone model of the valley where the roads begin (`ls_roads.gd`), the fifteen landmarks as far marks and bronze castings
  (`ls_marks.gd`), a hamlet's ground, beasts and people (`ls_vale.gd`, `ls_beasts.gd`, `ls_hamlet_life.gd`), travelling to a hamlet, the lighter shadow layout (`longsong.gd`).
- *Written, never compiled*: the farmhouses (`ls_farm.gd`), their rooms (`ls_hearth.gd`), Jang's bridge and tower (`ls_jang.gd`), the village of Jang (`ls_h_jang.gd`), three shaders (chain, smoke, glimmer), the tune in `ls_valley.gd`.
- *Owed before Jang runs*: `func note(what, at, k, pitch)` in `longsong.gd`; `_chains` in `ls_marks.gd` with one tower, at the village's end; look at each file against the house's (`diff`): the house's went on.
- *Then*: the other fourteen by the designs in `LEAD-NOTES.md`; `HAMLETS.md` as their manual; Jang's row in `../PLAN.md` (about 1.0 km, bridge 184 m).

**Promised to the owner: the rectangle in the valley's ground goes away in both scenes.** It is cured in `ls_land.gd`; `LsLand.into_valley` must still be hooked into `godot/oidong.gd` `_setup_world`, together with taking the old monastery out
and dropping the lake `ov.tarn.13`.

## 4. The robes (`people/`)

`robes-2026-12-29.jpg` is the last picture: novices, monks, elders, a keeper, the abbot, a warden, travellers, servants, villagers. Two cuts (robe, tunic) for two bodies, simulated through 60 movements each and packed (`data/`, 88 MB).
- `lsfolk/`: what goes into the house: `ls_bodies.gd` (drawing), `ls_dress.gd` (wardrobe), `ls_folk.gd` (the residents' figures: compiles, never run with the sim), shaders, `tools/folk/` (studio, check). `data/` goes to `godot/longsong/data/folk/`.
- `tailor/`: the scripts that cut, drape, record, bake and pack. They need Python with numpy, scipy, Pillow and numba, and the borrowed files of `ref/FETCH.txt` (`restore.sh <folder> --with-people` fetches them).
  The recordings (1.1 GB) and the baked files (112 MB) are not kept: `record.py` makes them again (about an hour and a half for all four), then `bakeall.sh` (nine minutes), then `pack.py`. Needed only to change a cut, a neck or a trim's shape; dyes, bands and weave are in the shader and the wardrobe.
- *Still to mend*: small dark patches on the front of the men's necks. *Still to do*: children, the figures in the house, a picture beside the palace's people.

## 5. How to take it up again

1. `bash godot/longsong/wip/restore.sh <scratch folder>` lays out the private view (`leadproj`), the tools (`work/`) and the people. `work/vonce.sh`, `vshoot.py`, `vwalk.sh` compile, draw and test from that view.
2. Finish the four zones that still fail, then the eight that are not begun (one helper for two or three zones, with its brief; the briefs hold everything they need).
3. Test the residents; compile Jang; then the other hamlets and the ward outside the walls.
4. The second draft (`briefs/second_draft.md`), an outside critic, the mount in the valley's scene.

`ref/` holds three digests of the repo's lore (the Order, the valley, the world) made for the writing. Every run of Godot goes through a lane (`tools/harness.py lock --desc ...`).
