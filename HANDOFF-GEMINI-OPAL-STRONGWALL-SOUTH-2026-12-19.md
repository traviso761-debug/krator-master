# Hand-off for Gemini: place Opal Valley, Strongwall, the gold mines and the rest of southern Xanadu on the open world (2026-12-19)

The owner wants the rest of southern Xanadu placed on the Godot open-world map (`godot/xanadu_open.tscn --drawn`, the
Xanadu sphere drawn at 1:20):
- Opal Valley's settlements;
- Strongwall;
- the gold mines (Kōlḍ-Lōḍ and the gold line);
- the other unplaced southern places.

**Out of scope:**
- **Strongbow:** the owner says leave it out for now. Don't touch `xa_strongbow_mount.gd` or the Oidong scarp.
- **Qiblai, Gihon, Kirstabal and The Landing:** they are in the sister hand-off,
  `HANDOFF-GEMINI-QIBLAI-GIHON-LOWER-LAKE-2026-12-19.md`. Read that one first. Its "How the towns already on the map were
  placed" and "Rules" sections apply here unchanged and are not repeated in full.

Ask the coordinator (the integration session) when something here is unclear or wrong; don't guess.

## The places

Drawn points are [x, z] in the drawn frame (`godot/data/xanadu-drawn/index.json`), with the drawn ground's height.

**Points marked ≈** have no row in the town table yet. They were converted from the old map pixel with
`openworld/xanadu-sphere/tools/world_map.py` `build().forward` and read off the drawn tiles. They are good enough for a
survey, not for a build: the real point comes with the row (step 0).

| Place | Id | What | People | Drawn point | Height | Row? | What exists |
|---|---|---|---|---|---|---|---|
| Strongwall | `sxan7r1sln` | the Master of Mines' fort, the gate of the gold, closing Kruk Gill's gorge | 250 + 80 Golden Tears | -230004, -51225 | -271 m | yes | page `settlements/strongwall` (`xa_fort_march`); a `strongwall` entry in `godot/xanadu_march_post.gd` |
| House of the Tempest | `stempest0001` | the Violet Storm's dzong on the West Arm crest | 600 | -232850, -53216 | -295 m | yes | page `settlements/tempest`; blueprint `settlements/strongwall/tempest/`; pack `godot/data/kits/tempest.glb` (`xa_tempest_outer`, `xa_tempest_inner`) |
| Lāitwāl | `slaitwal0001` | the Light Wall: a Glazier and Xanadui town under the valley's north fault | 5,000 | -217593, -50574 | -21 m | yes | standalone `godot/lightwall.gd` (`lightwall/lw_town.gd`, `lw_sim.gd`); test `godot/tests/lightwall_test.gd` |
| Rēnbō-Phāl | `siridesc0001` | the Iridescent Order's head house, at the outlet of Lāitwāl's lake | ~450 | -218857, -50299 | -140 m | yes | plan only: `settlements/iridescent/PLAN.md` (+ `survey_site.py`); no page, scene or pack |
| Ōpal-Phōrḍ | none | river town at the valley mouth; the Iridescent's second great house | 1,500 | ≈ -223705, -52247 | ≈ -420 m | **no** | page `settlements/opal-ford` (`PLAN.md` section 1, `iridescent/BLUEPRINT.md`); `godot/data/kits/opal-ford.glb` (cell and college ranges only) |
| Opal Valley Mines | `sjuarjbku0` | Lāitwāl's works village: black-opal adits | work camp | ≈ -216596, -49670 | ≈ -100 m | **no** | `settlements/xanadu-works` (a work camp on a flat sheet); `settlements/xanadu/WORKS-PLAN.md` section 2 |
| Kōlḍ-Lōḍ, the gold mines | `smgxtultfq` (the tune) or `sxangold01` (the scale model's pin): **settle which** | adit camp and mill camp on the ore road | 950 | ≈ -230259, -48653 | ≈ +675 m | **no** | standalone `godot/koldlod.gd` (`koldlod/kl_layout.gd`, `kl_props.gd`, `kl_ore_train.gd`, `kl_fine_ground.gd`); packs `godot/data/koldlod/kits` (tracked); test `godot/tests/koldlod_test.gd`; `WORKS-PLAN.md` section 1 |
| Strongwall's posts | `sswpostr1-3`, `sswpostg1-3` | the gold line's watch posts (G1, the Brow post, sits on a 60% slope) | small | ≈ near Strongwall | | **no** | scale-model pins (`tools/scale-model/model/src/60-settlements.js`) |
| The Tempest's lookout | `stempestlk01` | the west-brow lookout | small | | | **no** | |
| The Golden Tears' prospecting camp | `exp.rift-gold` | armed camp on the Rift floor in Lizard country (approximate) | 120 | | | **no** | `WORKS-PLAN.md` section 3 (no build) |

### Opal Valley itself
- The valley of the Sitār Ḍrāi (`xd.river.18`) runs from the Prism Glacier down three terraces to the Rift.
- **Outline:** `godot/data/xanadu-sphere/biomes/opal_valley.{png,json}`, box x -227728..-202544, z -56624..-42928.
- **Five stations:** glacier, upperbed, middlebed, lowerbed, riftmouth.
- **Its nature is already in the open world:**
  - `godot/xanadu/xa_opal.gd`: flora by station and the soft border.
  - `godot/xanadu/xa_opal_sites.gd`, nine feature kinds (`WANT`): the glacier tongue and its ice cave, seracs, calved
    blocks, tarns, sinter terraces, black-opal adits, canyon pools, and the Opal Cataract at riftmouth, plus the opal
    bands on the cliffs.
  - Fauna through `godot/opalvalley/ov_station_look.gd` and `XaFaunaWorld`.
  - Test: `godot/tests/xanadu_opal_test.gd`. Run it with `-- --drawn --no-grass`; without them it runs 0/0 on a null
    scene.
- **What's missing is the people's places:** Ōpal-Phōrḍ, the Mines, Rēnbō-Phāl and Lāitwāl.
- **Two clashes to settle in the survey:**
  - Ōpal-Phōrḍ stands about 360 m from the riftmouth station, where the Opal Cataract is placed.
  - The Mines' point is exactly the middlebed station, where `xa_opal_sites.gd` sites the black-opal adits.

  The settlements must be built around those features, not on top of them. The features' points exist only at run time
  (`report()`), so log them in the survey.

### Ground warnings, from reading the drawn tiles
- **Strongwall:** a bench to the north at about -300 m; the scarp climbs to +231 m within 600 m south. The fort's pad
  must sit against the rising scarp, closing the gorge's mouth.
- **Lāitwāl:** the pin is on the fault face, a 145% slope (+861 m 600 m north), with a flat at about -115 m just south.
  The scene builds on absolute heights: bench 1,330 m, lake 1,290 m, wall up to 2,100 m (`_compute_scarp_bench_height`).
  **There is no drawn lake within 3 km**, though the scene and its plan expect one to the south. Either the town brings
  its lake, or the map-edit session adds one. That is a proposal for the owner, not something to decide here.
- **Rēnbō-Phāl:** a 20% slope, 14 m from the river, 1.3 km from Lāitwāl.
- **Tempest:** a crest at -295 m, 7.9% slope.
- **Kōlḍ-Lōḍ:** high ground (≈ +675 m drawn). The real camp is above the tree line: check the flora keeps off it.
- **Known number errors in `godot/xanadu_march_post.gd`:** Strongwall's `elev` (-980) and the march-south and
  beacon-fort pixels disagree with the table. Use the table and the drawn ground, never that file's numbers.

## How each place should go on

There are three precedents. Read the sister hand-off's section on them first.

1. **A South Site** (Strongwall, the Tempest, the posts, the Tempest's lookout).
   - `tools/build_south_shore_sites_godot.py` lays the eight South Sites in Python on the drawn ground: lots from the
     kit packs, terrace cuts, a `-laid.json` and `-ground.{json,bin}` per site.
   - `godot/xanadu/xa_south_sites_mount.gd` mounts every site in `godot/data/south-sites/manifest.json`, with no change
     to `xanadu_open.gd`.
   - `build_watch_fort(G, cat, key, table_id, title, x, z, y_plat, is_march_fort)` already builds the Marches' forts
     from `xa_fort_march`, so Strongwall is a ninth call.
   - The Tempest needs the generator's `KitCatalog` to read `godot/data/kits/tempest.glb.json` as well as the lake kits.
   - **The walk test asserts exactly eight sites:** `godot/tests/xs_south_shore_sites_walk_test.gd`, around line 92.
     Raise it to the new count, and add a check that each new site's pad is on its ground.
2. **A standalone scene's builder hosted in place, Strongbow-style** (Lāitwāl, Kōlḍ-Lōḍ).
   - Read `godot/xanadu/xa_strongbow_mount.gd` as the pattern only; don't edit it.
   - A host node under the scene's anchor turns and shifts the builder's frame so its absolute heights land on the drawn
     ground, and gives the builder the open world's `height_at`.
   - `godot/CLAUDE.md` rule 8: run the scene's own builder (`lw_town.gd`, `kl_layout.gd`), not a copy.
   - Keep the standalone scenes working: run `lightwall_test.gd` and `koldlod_test.gd` after every change to a shared
     builder.
3. **A page's plan laid on the sampled ground, Theodiga/Phēr-style** (Ōpal-Phōrḍ, the Mines' camp, later Rēnbō-Phāl).
   - Sample the ground in the town's frame and run the page's town maker on it through a rigid placement chosen by
     search.
   - Test the laid records with negatives, then mount them on a worker like `godot/xanadu/xa_pher_mount.gd`.
   - Rēnbō-Phāl has no page: it needs a Godot-native build from its plan, which is later work (see step 6).

## The work, in order

Stop and report after step 2.

0. **Rows first, as proposals.**
   - A place without a row in `godot/data/xanadu-sphere/towns.json` and a point in `index.json` `towns{}` is dropped by
     `_load_towns`. The rows are a hand list in `openworld/xanadu-sphere/tools/bake_town_table.py`. A new row's drawn
     point is written by re-running `openworld/xanadu-sphere/tools/bake_drawn_ground.py`, which belongs to the terrain
     and map-edit owner.
   - Send the coordinator the rows to add, each with name, id, kind, people, map pixel and the reason:
     - Ōpal-Phōrḍ;
     - Opal Valley Mines;
     - Kōlḍ-Lōḍ, with the id settled: the tune's `smgxtultfq` or the pin's `sxangold01`;
     - the six posts;
     - the Tempest's lookout;
     - optionally the Golden Tears' camp.
   - Until the rows land, use the ≈ points for the survey only. Don't commit `index.json`, `towns.json` or any raster.
1. **Survey.**
   - Extend the sister hand-off's survey probe, or write `godot/tools/south_survey.gd` on the same lines. It loads
     `xanadu_open --drawn` with the other mounts off.
   - At each place, sample the drawn ground over its footprint and write the grid and a report:
     - relief and slope;
     - water: rivers, the Opal, any lake;
     - the trails' ends;
     - the Opal features within 1 km, with their run-time points from `xa_opal_sites.gd` `report()`.
   - Take three shots of each site's bare ground (noon, dusk, night) on the RTX lane.
   - Write `openworld/xanadu-sphere/SOUTH-SURVEY.md`. Per place, give the frame you propose, the cuts it needs, how it
     sits with the Opal features, and any pin or lake change for the map-edit session.
2. **Report** the survey, the proposed frames and the row proposals to the coordinator. Wait for the owner's go-ahead.
3. **Strongwall as South Site 9:**
   - its pad against the scarp, closing the gorge;
   - the walk test raised to nine, with Strongwall's checks and their negatives.

   Then the Tempest as site 10, once `KitCatalog` reads its pack, and the posts and the lookout once their rows exist.
4. **Kōlḍ-Lōḍ, hosted in place** (`godot/xanadu/xa_koldlod_mount.gd`, once its row and point exist):
   - **Frame:** set so the adit camp sits on the lode's outcrop and the mill camp down the valley at its stream, 0.95 km
     apart on the ore road.
   - **The ore road** to Strongwall (`road.sw-gold` in `WORKS-PLAN.md` section 1): propose it as a drawn trail if the
     trail set lacks it.
   - **The ore train** (`kl_ore_train.gd`) runs only if it stays on the road; otherwise leave it off and say so.
5. **Lāitwāl, hosted in place** (`godot/xanadu/xa_lightwall_mount.gd`):
   - The bench goes on the flat south of the fault face, not on the face.
   - The lake question goes to the owner (step 2) before you build its waterfront.
   - Its customs gate, the Potch Line, must meet the valley's trail.
6. **Ōpal-Phōrḍ and the Mines' camp, laid Theodiga-style,** once their rows land:
   - Ōpal-Phōrḍ beside the Opal Cataract, not over it.
   - The camp round the black-opal adits that `xa_opal_sites.gd` already places. Read their points; don't move the
     adits.

   **Rēnbō-Phāl:** write its build plan into the survey doc only.

**Done for this round:**
- the survey doc and its shots;
- the row proposals sent;
- Strongwall (and the Tempest, if its pack reads) mounted as South Sites;
- Kōlḍ-Lōḍ and Lāitwāl hosted in place, if their rows have landed;
- every new check paired with a negative (a `--no-<place>` run or a frame moved off the site);
- the perf stops measured;
- the tests below no worse than before;
- a sweep note.

## Each mount's tests and wiring

For every new mount, wire it into `xanadu_open.gd` exactly as Phēr is. The full list is in the sister hand-off:
- `setup` before the first chunks, with the cuts appended to `extra_cuts`;
- the flora keep-out;
- the one-worker-at-a-time update chain;
- the views (`_drawn_at`);
- the detail radii and LOD shells;
- `mount_now` for shots;
- a `--no-<place>` flag.

South Sites need none of this: the South Sites mount already does it.

Its test checks, each with its negative:
- collision under every lot;
- no lot more than 0.3 m off its ground;
- no lot in water;
- no tree inside a lot;
- the trail end meets a gate;
- it mounts inside `mount_r` and drops past `drop_r`;
- its view entry is listed.

**Perf:**
- Add stops to `godot/tests/xanadu_open_perf.gd` at Strongwall, Lāitwāl and Kōlḍ-Lōḍ, measured on the RTX lane at
  noon, 16:20 and 22:00. The gate is 50 fps or more.
- Compare with and without the new mount inside one run (`--ablate`): this laptop drifts 3-4 ms between runs.
- The south is getting crowded. Strongbow, and after the sister hand-off Qiblai and Gihon, all stand within about 12 km
  of these places, so measure with them mounted too.

## Tests to keep green (run before handing back)

- `xanadu_open_test.gd`;
- `xanadu_opal_test.gd` (`-- --drawn --no-grass`);
- `xs_south_shore_sites_walk_test.gd`;
- `xs_lake_towns_mount_test.gd`;
- `lightwall_test.gd`, `koldlod_test.gd`;
- your new tests.

Record each one's pass and fail counts before and after your change in the result file.

## Rules (short form: the sister hand-off has the full list)

- **Where to work:**
  - Your own worktree, branched from the local `claude/merge-1205`, with LFS smudge off and only `godot/**` pulled.
  - Hard-link the gitignored `godot/data` from `C:\Users\travi\Documents\krator-godot-exe\godot\data` and treat it as
    read-only.
  - If the sister hand-off's work runs at the same time, it is on its own branch. You both edit `xanadu_open.gd`'s
    mount chain, so keep your edits there small and well-marked: the coordinator merges both.
- **Running Godot:**
  - Every Godot run takes a GPU lane (`python tools/harness.py lock --lane auto --stall 90 -- ...`; shots and perf
    `--priority --lane rtx --stall 60`).
  - At most two Godot jobs at once on the machine.
  - Load one kit pack at a time.
  - Stop if C: falls under 15 GB free.
  - Kill only your own PIDs.
- **Map edits:** ground, pins, lakes and rows are proposals through the coordinator, never edits.
- **Committing:**
  - Commit with `python tools/commit.py` on your branch. Don't push, don't merge.
  - Never commit licensed packs, `.uid`/`.import` churn, the `building_kit` translation files the import rewrites, or
    shots.
  - Edit UTF-8 sources with your file tools or Python, never PowerShell `Get-Content`/`Set-Content`.

## Hand back

1. **A result file:** `openworld/xanadu-sphere/handoffs/RESULT-GEMINI-SOUTH.md`, with the branch, commits, tests
   before and after, perf numbers, shot paths, the row proposals and their status, and what is left.
2. **A sweep note:** `C:\Users\travi\AppData\Roaming\Claude\side-session-notes\sweep-2026-12-16\gemini-south.md`, with
   tips, pitfalls, bugs met and skill updates, each with its file and section.
