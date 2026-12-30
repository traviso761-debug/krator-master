# Hand-off for Gemini: what is left after the fold of sixty-nine branches, 2026-12-29

For a worker with no history in this. On 28 and 29 December 69 unmerged branches were folded into **`claude/gallant-edison-k45tuk`**. That was done in a
cloud container without a graphics card and without most of the git-ignored files (kits, figure pieces, props). This page has the work that needs the
owner's machine, and the open items that stand well on their own.

Read first: `AGENTS.md`, `godot/CLAUDE.md`, and `SWEEP-2026-12-28.md` (section 4 what is open, section 7 how the branch stands).

| Job | What | Needs | Branch to make |
|---|---|---|---|
| 1 | **The steps on the owner's machine**: bake the land, remake the figures' pieces, repeat the tests with every file there, time the new ground | graphics card, all files | `gemini/after-fold-checks` |
| 2 | **Nine small faults in the towns**, each with its place in the code and its check | mostly headless | `gemini/town-fixes` |
| 3 | **The owner's 26 notes on outfits**: most were fixed on 14 December. Shoot all, repair what is left | graphics card, figure pieces | `gemini/outfit-notes` |
| 4 | **Performance**: the three jobs of `HANDOFF-GEMINI-PERF-2026-12-28.md` | graphics card | `gemini/perf` |
| 5 | **Skywatch's carts, and the last tests**: what the cloud session stopped hunting for on 30 December | headless | `gemini/skywatch-traffic` |

Job 1 comes first: the others want its land and its pieces. After that the order is free. **One job at a time, all in the same worktree**: what job 1 makes
is not in git and stays there.

## Where to work

```powershell
$env:GIT_LFS_SKIP_SMUDGE = '1'
git fetch origin
git worktree add -b gemini/after-fold-checks ..\krator-gemini-after-fold origin/claude/gallant-edison-k45tuk
cd ..\krator-gemini-after-fold
git lfs pull --include="godot/**,core/materials/**,kits/**/tex/**,settlements/**/tex/**,biomes/**/tex/**"     # 14.5 GB
```

- **Start from `claude/gallant-edison-k45tuk`, not from `main`.** `main` has none of the 69 branches.
- The game reads its textures from `core/materials` and the kits' `tex` folders as well as from `godot/`. Where those are LFS pointers, surfaces are drawn
  plain and pictures mislead.
- **The next job gets a branch of its own in this same worktree**, once the last one is committed and pushed: `git fetch origin`, then
  `git switch -c gemini/town-fixes origin/claude/gallant-edison-k45tuk`.
- **Push your own `gemini/...` branch** when a job is done, and nothing else. The session that folds it runs in the cloud and cannot see your disk. No
  merge, no push to `main` or to `claude/gallant-edison-k45tuk`, no force-push, no pull request.
- **Git-ignored data** (kits, pieces, props) can be linked from `krator-godot-exe\godot\data` as before, read only. **Two things must be this
  worktree's own copies, never links**, because job 1 writes them: every `godot/data/xanadu-drawn*` and `godot/data/se-basins-drawn*` folder (2.4 GB
  in all), and both bodies' `godot/data/characters/pieces/`. `bake_drawn_ground.py` writes into its files in place: through a link it would change the land
  under every other session.
- Stop if C: falls under 15 GB free.

### Files to leave alone

Other sessions are changing these now. A job that needs one of them stops there and says in its result file what it needs.

| Files | Who has them |
|---|---|
| `godot/krator/character/kchar_figure.gd`, `kchar_cape.gd`, `kchar_extraplanar.gd`, `kchar_push_body.gdshaderinc`; `godot/krator/sim_crowd.gd`; `godot/krator/look_audit.gd`, `gallery_nav.gd`; `tools/test_all.py`; `godot/black_ninth/`, `godot/sanctum/`; the outlaws' garment builders and `patch_native_overlay.py` | the black monastery (`claude/pensive-noether-k36hkg`) |
| `godot/longsong/`, `godot/longsong.gd`; `godot/krator/interact/kreading.gd` | Longsong's house (`claude/busy-franklin-pxu0pt`) |
| `godot/citadel/`, `godot/citadel.gd`, `godot/krator/items/item_thumbs.gd` | the citadel (`claude/eloquent-carson-vwlgqz`) |
| `godot/krator/character/kchar.gd`, `kchar_far.gd`, `godot/krator/kseats.gd`, `godot/krator/interact/khighlight.gd` | the fulcrum (`claude/sweet-hypatia-i1m6hs`) |
| `godot/krator/glb_mips.gd`, `godot/erewhon/er_sim_layer.gd`, `godot/xanadu/xa_placed_erehwon_sim.gd`, `xa_erehwon_city_mount.gd` | the performance hand-off keeps them for Claude |

Leave `TODO.md` and `SWEEP-2026-12-28.md` alone as well: write what is done into your result file, and it is taken off the lists when your branch is folded.

## Rules in short

- **Every Godot run takes a lane and says what it is.** At most two on the machine at once. `<godot>` is the 4.7.2 console program. In PowerShell the
  double dash needs quotes:

  ```powershell
  python tools\harness.py lock --lane auto --stall 90 --desc "gemini: <what>" '--' <godot> --headless --path godot --script res://tests/<name>.gd
  python tools\harness.py lock --priority --lane rtx --stall 60 --desc "gemini: <what>" '--' <godot> --path godot <scene> '--' <its switches>
  ```

  `--stall` is in minutes without a line of output: give more to a test that prints only at its end. No `timeout` round it, no `lock --help` (it queues).
- Run `<godot> --headless --path godot --import` once in the new worktree, through a lane, before any `--script` run.
- Copy a test's switches from the head of its file. Twelve tests also need the engine's own `--fixed-fps` from there: without it they measure how fast the
  machine is, and fail.
- **Something seen is only done once a picture of it has been looked at**: shot without `--headless`, before and after, from the same spot.
- Commit with `python tools/commit.py -F <message file>`, one subject a commit, only the files you name. Never `.uid` or `.import` files, shots, licensed packs.
- The map (`tools/scale-model/`, pins, lakes, rivers) is proposals only. No paid generation (Meshy, Tripo). No English lettering on anything in the world.
- Never skip or weaken a test to get it green.

---

## Job 1: the steps on the owner's machine

**1a. Bake the drawn land.** One after another. The times are a cloud container's four cores. In a new worktree none of the tiles exist yet:

| `python openworld/xanadu-sphere/tools/...` | Took there |
|---|---|
| `bake_drawn_ground.py` | 21 minutes |
| `bake_west_expansion.py` | 6 minutes |
| `bake_se_expansion.py` (with `--merge` where its tiles are there already) | seconds with `--merge`; the first time was not measured |
| `bake_high_rift_expansion.py` | 4 minutes |
| `bake_natural_land.py --jobs=3` (each worker takes about 2 GB of memory) | 5 minutes |
| `bake_natural_land.py --land=se-basins --jobs=3`, for the south-east basin, a world of its own. First `python openworld/se-basins/tools/bake_se_drawn.py`, where `godot/data/se-basins-drawn/` does not exist | 4 minutes; the first bake was not measured |

Done when `--check` of `bake_natural_land.py` and of `bake_terrain_control.py` pass, both also with `--land=se-basins`: all four pass in the cloud.
`bake_drawn_ground.py --check` gives 53 passed and 11 failed there, about lakes, shores, one river's bed and the terraces; `main` fails the same eleven.

**1b. The figures' pieces.** Copy both bodies' `anims.glb` away first. Then, in this order:

```powershell
python core/charactermodels/tools/append_clips.py --kinds ringsea_throne climb_date_palm_harvest banquet_recline_toast cflit_trench_breaststroke_glide
python godot/tools/godot_native_garments/merge_native_overlay.py --base-only
python godot/tools/godot_native_garments/refresh_back_shapes.py
```

`core/charactermodels/README.md` ("Files") and `KNOWN_ISSUES.md` say what each does.

**1c. The tests, with every file there.** 535 of the 540 Godot tests have run to their end in the cloud, but many saw only part of the people, the kits and the props. In
this order:

1. `docs/archive/fold-tests-to-repeat-2026-12-29.txt`: the 190 tests that had a failing check there or were cut short, each with its switches and with what it
   gave on this branch and on `main`. Most should pass here, or pass more. **These are the ones that say something new.**
2. `tests/xanadu_sward_pace_test.gd`: it times the grass, needs the graphics card, and has never run on this branch.
3. `python tools/test_all.py --nightly --no-build --timeout 3600`, inside one lane (`--stall 90`), with `$env:GODOT` set to `<godot>`: the lints, the node tests
   and 85 of the Godot tests. Steps it starts take no second lane. A step without its file says COULDN'T CHECK.

Not without `--no-build`: that rebuilds every web page first and wants another 9 GB of LFS files. 545 page builds are behind their sources, nearly all of them
on `main` too, and the owner retired their rebuild on 14 December.

**Judge a failure against the same test in a checkout of `main`** before calling it the fold's. These fail on `main` too, and not for want of a file:

| | |
|---|---|
| Lints | `check_budgets` (the sheet of `kits/shumari` is over its cap), `check_streets`, `check_kit_floating` |
| Node | `kits/fauna/tests/test-models.js`: three animals without `lead`, `headRoot`, `tailRoot` |
| Land and water | `xanadu_open_test -- --drawn` (four rivers' beds), `water/river_widths_test`, the rivers' and the dam's tests in part, `core/world/test_residual.py` (five of twelve) |
| Towns and people | the towns' audit (`tests/sim/town_audit.gd '--' --town=<town>`) of Skywatch, Girder, Pinnacle Rock and Mav's Refuge: section 7 of the report has the counts, `item_models_test` (Esper's ten goods, job 2c), `destruct/rocket_test` (job 2d) |

`character/ground_sitters_test`, which `main` does not have, fails one check: a captive sits 2.4 cm in the floor. That is known.

**1d. Time the new ground.** `--soils` (scanned soils, land shaped near the eye, stones, turf, worn paths, light) stays off until it holds **50 frames a
second** on this laptop. Two runs, one after the other, nothing else running:

```powershell
python tools\harness.py lock --priority --lane rtx --stall 60 --desc "gemini: ground with soils" '--' <godot> --path godot --resolution 1920x1080 --script res://tests/xanadu_open_perf.gd '--' --drawn --soils --hours=12 '--only=meadow,forest_edge' '--out=shots/perf_soils'
python tools\harness.py lock --priority --lane rtx --stall 60 --desc "gemini: ground without soils" '--' <godot> --path godot --resolution 1920x1080 --script res://tests/xanadu_open_perf.gd '--' --drawn --hours=12 '--only=meadow,forest_edge' '--out=shots/perf_old'
```

The first run after an update takes minutes longer (the plants' library is built). Report frames a second, GPU time and render CPU for both stops, and look at
the pictures. **Do not switch it on**: that is the owner's choice.

---

## Job 2: nine small faults in the towns

One commit each, with its check run before and after.

| | Fault | Where | Done when |
|---|---|---|---|
| a | **Day and night are swapped** in the monastery's rooms and under water in the walk world: the sun's height is read with the wrong sign | `godot/walk.gd` lines 1098, 1812, 1892. The right reading is `KInteriorsLight.sun_up(sun)` (`godot/krator/kinteriors_light.gd`, its comment says why) | no `-sun.global_transform.basis.z.y` is left; a room and an underwater view shot at noon and at midnight, before and after |
| b | **Skywatch: 18 standing places lie in a table, a bench or a basin's edge** | `godot/skywatch/sw_sim_layer.gd`, the `"spots"` at lines 1255, 1332, 1343, 1410, 1434, 1461, 1485, 1556, 1576, 1753 | `tests/skywatch_spots_test.gd` (new: it prints each fault and what it lies in). Take a mended place off its `OPEN`; the list ends empty. With all kits on disk it may name others: mend those too |
| c | **Ten of Esper's goods have no picture in the inventory**: flour, fuelwood, iron, charcoal, tanbark, yarn, livestock, meat, tallow, bone | `res://prop_viewer.tscn '--' --bake-gaps` on the graphics card; a good without a stand-in needs its row in `godot/data/items/thumb_models.json` first | `tests/item_models_test.gd` passes, and all ten pictures have been looked at |
| d | **`rocket_test` holds old numbers**: the Rustic kit's stone house grew on 22 December (`5f83bca2f`) | `godot/tests/destruct/rocket_test.gd` lines 163 and 164: 19,173 triangles in 73 pieces, now 28,320 in 79 | read them anew with the kit as this machine has it, and the test passes |
| e | **Kautoa: 22 % of those on the squares stand inside a house or a monument** | `godot/isles/is_sim_layer.gd` lines 671 to 673: forty places in a spiral, with no look at what is there. Pass over those in a lot, a monument, its base or the sea, and go on outward | a test after the pattern of `skywatch_spots_test.gd` for Kautoa and Valapo, with a negative; `tests/sim/town_audit.gd '--' --town=kautoa` still 25/0 |
| f | **Mav's Refuge: a porter walks through the air**, up to 320 m in a straight line, from the lift's top to a stall, a hold or his bed | `godot/mavs_refuge/mr_sim_layer.gd` line 2344, `_step_porters_sim`, the `leg`. The citizens go by the walk graph (`_route_step`, line 2839) | a check that no porter is off the walk graph; `mavs_refuge_sim_test` still hauls its cargo end to end, and `tests/sim/town_audit.gd '--' --town=mavs_refuge` is no worse than 23/2 (the way is longer now) |
| g | **Pinnacle Rock: everybody walks in a straight line**, through the mesa's rock too | `godot/pinnacle_rock/pr_sim_layer.gd` line 21, `_uses_routes()` is false until its graph (`pr_layout.gd`, `nav`) has been looked over | the graph drawn over the town and looked at; then switched on, and `tests/clock/town_clock_test.gd '--' --town=pinnacle_rock` no longer prints NOT CHECKED |
| h | **Skyroost**: walkers inside one another; lunch across from an empty place; no food at meals; children at play who face nobody | `godot/skyroost/sk_town.gd`: `_route` (841), `_move` (876), `LUNCH_WALK_H` (29), `_work_spots` (500, "play"). Food that is drawn is food out of the stores (`godot/krator/CARGO.md`) | `tests/skyroost_test.gd` with a check for each, and pictures of the hearth deck at noon and in the evening |
| i | **Battered Port: feet go up to 17 cm into the treads** of the old cliff stair | `godot/battered_port/bp_town.gd`, `build_stairs` (line 653): each flight is solid as one plain slope (`_col_beam`, line 712), and its treads are drawn up to a riser, 17 cm, over that slope. Feet stand on the slope | a check like `skywatch_stairs_test`'s for this stair; `battered_port_test` and `battered_port_ways_test` as before |

If there is time left: in Skywatch the rails run across the terrace bridges, the residence's cots overlap the loft stair, and the tavern's bridge passage is
about 40 cm wide (`godot/skywatch/sw_citadel_builder.gd`).

---

## Job 3: the owner's 26 notes on outfits

The notes are in `core/charactermodels/data/comments.json` (21 of 14 December, five of 27 November, all on the man's body). **Most were worked on the same
day**, in `b7e808cc5`, `d269d5de3`, `eac08c7a3` and `e5eb00a12`, which are in `main`. The list was never emptied, and nobody has written down that the
owner looked again. `core/charactermodels/KNOWN_ISSUES.md`, "Open after the outfit review of 2026-12-14", has what was left.

| State | Outfits (`<people>.<outfit>`) |
|---|---|
| **Nothing on record: start here** | `northern_pass_caravaneers.pc_yuri_silkhead_mercenary` ("cape lies very strangely"); `yonni.pc_yonni_twinless_maiden` ("cape clips": only her headpiece was mended) |
| **Nothing on record for one half** | `extraplanar.singularity_archon` (the robe's lower layers; the ribbons were mended); `fellgangs.fowler_icecutter` (the hole at the top of the hat; the shoulders were mended); `screamers.sm_whistle_raider` (the elbows: the sleeves reach into the mitts in the code, but look; the neck was mended); `xanadu.grand_vizier_of_xanadu` (his cape was made again, without a word on what changed; the collar was mended) |
| **Left as it was, for the owner to judge** | `historians.abbot_chronicler` (the kilt stands out at the belly on the walk); `historians.printer_artisan` (a small cut at the collar); `historians.pc_historian_monk_08` (a few specks; the sash and the seams were mended) |
| **Robes that bounced on the walk: mended for every long robe** | `historians.astronomer_monk`, `.lu_tze_melon_monk` (his hat too), `.maritime_almanacker`, `.puna_excavator`, `.rc6_inquisitor`, `.verge_chronicler`; `chichani.almua_port_factor` (look whether the skirt still cuts through) |
| **Hoods, shields, guns, straps: mended** | `historians.agent`, `.elder` (hoods); `historians.hsn_ink_hooksword_chronicler`, `fellgangs.wildcat_boast_hero` (shields); `historians.pc_relic_lancer` (gun and pack), `iron_republic.crimson_technomancer`, `yuni.yuni_hero_qiblai_legate` (guns); `extraplanar.censer_revenant` (abdomen); `xanadu.monk_violet_storm` (strap) |

1. **Shoot them all**, five views each, with the tool made for that review:

   ```powershell
   python godot/tools/outfit_review_shots.py <out>
   python tools\harness.py lock --priority --lane rtx --stall 60 --desc "gemini: the owner's 26 outfits" '--' <godot> --path godot res://character_lab.tscn '--' --shot-batch=<out>/batch.json
   python godot/tools/outfit_review_shots.py <out> --sheets
   ```

   An outfit that still looks as its note says may only have an old piece on this disk: the pieces are git-ignored. `KNOWN_ISSUES.md` lists which were rebuilt.
   Look at the date of the `.glb`, build it again (`--rebuild` for the Longsong ones), and shoot once more before changing any code.
2. **Mend the capes in their own builders.** Yuri's: `godot/tools/godot_native_garments/heroes_dasri_silkhead_jimjam_native.py` lines 582 to 607. Zeni's:
   `heroes_iziz_yonni_native.py` line 819. From reading the code only: Yuri's is pushed out behind belt and legs row by row, and no row may come back in
   toward the body, so it may stand off like a board. Zeni's is fitted clear of the breastplate and of nothing below it. `cape_shots.gd`
   (`CAPE_PEOPLE`, `CAPE_TIER`, `CAPE_BODY=mpfb_male`) shows a cape through standing, walking, running and turning. The helper `dorsal_cloth_cape` serves
   72 capes: a change to it goes behind an argument. The cape's movement (`kchar_cape.gd`) is in the black monastery's hands.
   **A trap:** a mended garment can come out exactly as it was. Where `core/charactermodels/pieces/<body>/<id>.glb` has as many points and lies within 8.5 cm,
   `compiler.py` (about line 1611) keeps the old positions. Remake that copy first, as `KNOWN_ISSUES.md` tells ("Rebuilt on `claude/merge-1205`"), and
   do not commit what `register_entries` does to the other garments in both `kit.json` files.
3. **Do not take a note off the owner's list.** Send the sheets, before and after, and say which look done to you. The owner closes them.

---

## Job 4: performance

`HANDOFF-GEMINI-PERF-2026-12-28.md` stands as it is, with its order: the lake cities' draw calls, the first load, the video memory. If you have begun it,
carry on. What is different here:

- Work from `claude/gallant-edison-k45tuk`. The numbers in that page are `main`'s of 28 December, so measure your "before" anew, on this branch, in the
  same hour as your "after".
- Of the files named there this branch has changed four: `sim_crowd.gd`, `kchar_figure.gd`, `er_sim_layer.gd`, which you leave alone anyway, and three lines of
  `kmat.gd`.
- The code of figures and crowds has grown a good deal in the fold. In the cloud Battered Port's simulation cost 3 % more a frame than on `main`. What a
  full crowd costs on the graphics card has not been measured: one run of `godot/tests/perf/city_people_probe.gd` on `main` and one on this branch would
  tell.
- The new ground stays off for all of it (no `--soils`).

---

## Job 5: Skywatch's carts, and the last tests

All of it headless. It wants nothing from jobs 1 to 4 and can go before or between them; if it goes first, give the worktree this job's branch. One commit for each line
of the table. Line numbers are those of 30 December: job 2b moves them.

**Where it stands.** The fold had joined two sets of traffic rules so that Skywatch's carts stood in a jam from the first afternoon on. That is mended.
The carts bring 295 loads in two days (187 in the jam, 306 on `main`) and 1,100 in ten, and they wait for 13.5 % of their time on the way. `tests/skywatch_carts_test.gd` gives 11/0 and `tests/skywatch_hauls_test.gd` 14/0.

**The tool** is `tests/skywatch_traffic_probe.gd`: for every hour of the town how long the carts stand, which rule holds them, how many loads they have brought, and `TOUCH` where two
come too near. An hour of the town takes about two seconds. Its head has the switches. The same code gives the same numbers every time; any change to a rule shifts everything
that comes after it. So judge a change by ten whole days (`'--' --hours=240 --every=100000`), never by whether one bad hour is gone.

The rules are in `godot/skywatch/sw_sim_layer.gd`. `_in_the_way` (9317) asks them all for one cart and one step: `_crossing_taken` (9088), `_out_taken` (9113), `_cart_comes`
(9178), `_full_behind` (9243), `_caravan_comes` (9276), `_on_an_arc` (9299). `_cart_bay` (7761) gives out the bays, `_yard_open` (8396) says how many carts a yard is sent.

| | What | Known so far | Done when |
|---|---|---|---|
| a | **One bad hour in ten days.** Two carts wait for each other on the highway for 64 minutes, and everybody else queues up behind them, a caravan too | The probe shows it: `'--' --hours=185 --every=4 --from=181.6 --to=184.3`. Cart 6 has begun its turn into the bay before `sw_shop_weapons` (-4.4, 242.6) and waits for crossing 3, which the turn runs over. Cart 1 stands on crossing 3 at (-1.4, 231.9) and waits for cart 6 to finish the turn, since a turn belongs to whoever began it (`_on_an_arc`). They go only when they have been held for four times `DRIVE_HELD_MIN`. Likely mend: who is about to begin a turn into or out of a bay asks first for every crossing that it runs over, and waits short of the turn while one is taken. Hours 163 and 179 are the next worst (265 and 295 minutes held, against 619) and have not been looked into | in ten days no hour over 50 %, no `TOUCH`, no fewer than 1,100 loads; `skywatch_carts_test` and `skywatch_hauls_test` as before |
| b | **A porter keeps his load in his arms** where he stands at work in the full cellar. One check of the 14 in `tests/skywatch_loads_test.gd`, and it comes and goes with who works beside whom | He stands 61 cm from another porter and 1.14 m from the tally-keeper in `sw_mesa_provisions_cellar`. Of the 32 places round him where the load could stand, one is free, and the other porter's load seems to have that one, so he holds on to his as `KCharLoad` means him to. The cellar has four standing places (line 1556, which job 2b changes as well): more of them, further apart | the test gives 14/0, and still does when the clock is started an hour earlier and an hour later (`FROM` in the test) |
| c | **Skywatch's other tests on this last version** | Repeated in the cloud: the audit, `skywatch_sim_audit_test.gd '--' --days=2`, gives 44/2 where `main` gives 44/0. Its C9, a priest's late meal, is explained in section 7 of the report. Its C11 is new: the bread-baker Uma Gilhāsu (`cit_265`) carries the evening's shopping for 147 minutes, from 18:42 on day 45. Groups 5/0, stairs 75/0, money 19/0, storage 10/0, spots 4/0 and ground 10/0 pass; items 31/1, trade 11/1, doors 10/1, law 8/4 and `skywatch_test` 36/9 fail what they failed before. **Not repeated since the last change:** unrest (14/1 before), news (13/0), player_talk (17/0), indoor_walks (32/1), and the towns' audit, `tests/sim/town_audit.gd '--' --town=skywatch` (21/2/2; `main` 22/1/2) | it is found what holds the baker up, and mended; the five that are left give nothing worse than these numbers |
| d | **What the traffic costs.** One step of it (`_drive_to`, line 8883), every three seconds of play, took 2.5 ms in the cloud and 7.9 at most, with 18 carts on their way, before the last changes to the bays. `main`'s way of pushing carts apart was not timed beside it | time `_drive_to` here and `main`'s `_resolve_vehicle_headway`, one after the other, same machine | both numbers are in the result file. If a step costs more than 3 ms on this laptop, spread it over frames |
| e | **`tests/megalith_connected_test.gd` has never run to its end** on this branch. After 38 minutes in the cloud it had three passes and no failure. Nothing it loads differs from `main` | it says nothing for a long time between its lines: `--stall 90` | it has ended, whatever it says |

**Tried, and no help:** letting a cart pull out of its bay as soon as the one coming could still stop. Two carts ended up inside each other, and nobody waited less.

**Do not** give the carts `main`'s push back: it sets a cart down wherever there is room, off its way too, and a load is handed over only where its cart is drawn.

---

## Not in this hand-off, and why

- **Seats for Skywatch, children drawn as children** in Esper, Battered Port, Skywatch and the nomads' camps, sitters' tunics, a sack in the shoulder: they
  need the crowd's and the figure's code, which is taken until the black monastery is folded in.
- **The rivers**, four with ground over their water and two narrower at the mouth: they are the map's, and the owner decides.
- **Longsong's house and the black monastery**: the cloud session folds them in once both are finished.
- **Deleting the folded branches**: the owner has the two commands for it.

## What to send back

A result file for each job, in the repo's root on that job's branch: `RESULT-GEMINI-AFTER-FOLD-CHECKS.md`, `RESULT-GEMINI-TOWN-FIXES.md`,
`RESULT-GEMINI-OUTFIT-NOTES.md`, `RESULT-GEMINI-PERF.md`, `RESULT-GEMINI-SKYWATCH-TRAFFIC.md`. In it: the commits; each check before and after with its counts; the timings with the command, the
hour and the machine's state; where the pictures are; what you tried that did not help; what you left, and why; and anything here that turned out to be wrong.
