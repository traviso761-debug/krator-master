# Hand-off for Gemini: start placing Qiblai, Gihon and the Lower Lake towns on the open world (2026-12-19)

The owner wants Qiblai, Gihon and the southern lake towns placed on the Godot open-world map (`godot/xanadu_open.tscn
--drawn`, the Xanadu sphere drawn at 1:20). This hand-off covers where they stand, how the towns already on the map
were placed, and the first round of work. Ask the coordinator (the integration session) when something here is unclear
or wrong; don't guess.

## What "the southern lake towns" means here

- **Lake Erehwon's 20 lake towns are already placed.** That includes the seven on its south shore (boatyard, weaver,
  saffron, tea-terraces, hot-bath, garden, quarry), plus the eight South Sites (Gret Ail, the three isles, the Flashing
  Eye, the Beacon, the two Marches posts). They are mounted by `godot/xsphere/xs_lake_towns_mount.gd` and
  `godot/xanadu/xa_south_sites_mount.gd`. Leave them alone.
- **The towns still missing are on Lake Qiblai, the Lower Lake,** the lake Qiblai and Gihon stand on:
  - **Kirstabal** (`sl758m2396`): the barge port, about 3,000 people, with the fishing hamlet Jāl and nine lake
    villages. HTML source is in `settlements/kirstabal/`; there is no Godot scene yet.
  - **The Landing** (`slanding001`): records only, in `settlements/gihon/src/43-gh-landing.js`.
  - **Gihon's ring** (4 villages and a ranch) and **the Ālph's five hamlets** (`settlements/gihon/src/42-gh-ring.js`).
    These have no rows in the town table yet.

If the owner meant something else by "the southern lake towns", the coordinator will say so. Qiblai and Gihon come first
either way.

## Where things stand

### The map frame
- **Town table:** `godot/data/xanadu-sphere/towns.json`, read by `xanadu_open.gd` `_load_towns()` (around line 763).
- **Drawn points:** with `--drawn`, each row's point is replaced by `region.drawn_point(id)`
  (`godot/krator/xa_region_ground.gd`). That reads `godot/data/xanadu-drawn/index.json` `towns{}` as [x, z, seat height,
  radius]. Use those numbers, not the table's x/z.
- **Scale:** the world is drawn at 1:20 (`index.json` `world.k` = 20). Older figures in the settlement docs are in
  1:30 or older frames and are stale; for example, `settlements/qiblai/WORLD.md`'s "world (-538000, 52000)".
- **Owner rule:** no town is held 1:1. Qiblai, Gihon and Erehwon "go on the shrunk ground and are rebuilt on it"
  (`openworld/xanadu-sphere/handoffs/01-TERRAIN-WORLD.md`, "Settled").
- **Ground and pins are not yours to edit.** A pin or ground change goes to the map-edit session as a proposal
  (coordinates and reason), sent through the coordinator. Never edit rasters or `index.json` in place: they don't merge.

| Place | Table id | Kind | Drawn point (x, z) | Seat height | Radius | mount_r / drop_r |
|---|---|---|---|---|---|---|
| Qiblai | `skm4jjo2vl` | city | -228512.7, -56050.3 | -826.42 m | 1500 m | 9000 / 16000 |
| Gihon | `sgihon00001` | city | -224226.1, -54926.1 | -725.02 m | 1500 m | 9000 / 16000 |
| Kirstabal | `sl758m2396` | town | -221797.7, -55821.6 | -779.3 m | 800 m | 6000 / 10667 |
| The Landing | `slanding001` | town | -226589.9, -54648.2 | -749.42 m | 800 m | 6000 / 10667 |

- **Lake Qiblai's drawn level is -780.48 m.** It spans x -227.2k to -221.3k at about z -56k.
- **Qiblai sits at the lake's west outlet.** It is the end of the Theodiga-to-Qiblai trail (`xd.trail.1`).
- **Gihon's seat is 55 m above the lake.** Its harbour must still reach the water.
- **Qiblai and Gihon are only about 4.4 km apart,** each inside the other's 9 km mount radius, so both will be built at
  once. Plan the memory for that (see "Machine and memory").

### Qiblai today
- **What it is:** the holy city of the Decree and seat of the Prismarchy. A mandala of nested walled squares round the
  Temple Mountain and the Rainbow Temple, with eight monastery spokes, about 11,777 people, and an outer wall 1.61 km
  square (`settlements/qiblai/README.md`, `WORLD.md`).
- **Godot port:**
  - `godot/qiblai.gd` / `qiblai.tscn`, built by `godot/qiblai/qb_city.gd` (with `qb_sim.gd` and
    `qb_grand_chapels.gd`).
  - It is a standalone scene (`xa_scene_base`) on its own heightfield, a flat plain at an absolute -1,900 m.
  - Packs: `res://data/qiblai/kits/qiblai.glb` (tracked) and `res://data/erewhon/kits/xanadu.glb` (tracked).
  - Test: `godot/tests/qiblai_test.gd`.
- **In the open world:** nothing is built. `xanadu_open.gd` says so beside `VIEW_DRAWN_R` ("The table's other cities
  (Qiblai, Gihon, Strongbow...) are not built in this world"). It has only a minimap label.
- **Known debts:**
  - `settlements/qiblai/KNOWN_ISSUES.md` (the open world, Q7f, is half done).
  - TODO.md and the skills' pitfalls: Qiblai's blocks are still solid in the Godot packs, and the pack needs a
    re-export.

### Gihon today
- **What it is:** a garrison town of 8,500 at the Opal River's mouth on the Lower Lake's south shore. It holds the
  Sultan's Mint, the assessors' seat, the Golden Tears' house, and a walled Forbidden City inside the walled square
  (`settlements/gihon/README.md`).
- **Godot port:**
  - `godot/gihon.gd` / `gihon.tscn`, built by `godot/gihon/gh_city.gd` (with `gh_sim.gd`).
  - It is a standalone scene on its own heightfield: the lake at an absolute -1,685 m, the city at -1,658 m.
  - Packs: `data/erewhon/kits` (xanadu), `data/xanadu-marches/kits` (xanadu-citadel) and `data/kits` (the qiblai
    venue). The Mint GLBs are in `data/xanadu/`.
  - Test: `godot/tests/gihon_test.gd`.
- **In the open world:** nothing is built.

## How the towns already on the map were placed

Read these before writing anything:
- `.claude/skills/painting-to-3d-world/references/open-world.md`, "Setting a page's town down on the real ground"
  (Theodiga). It names Qiblai, Gihon and the lake towns.
- `openworld/xanadu-sphere/handoffs/02-SETTLEMENTS.md`, step 1, "Mount what exists".
- The `open-world-deployment` and `godot-worldbuilding` skills (`.claude/skills/`), and `godot/CLAUDE.md` rule 8: an
  open-world site runs its own scene's builder, not a copy of it.

There are two precedents.

1. **Strongbow: a standalone scene's builder run in place.** This is the closest model for Qiblai and Gihon, and the
   quickest way onto the map.
   - `godot/xanadu/xa_strongbow_mount.gd` hosts `strongbow/sb_arcology.gd` under the scene's anchor.
   - Its transform rebases the builder's own frame: `FOOT_Y`, the builder's ground height, is set onto the drawn
     ground's height.
   - Its `height_at` reads the open world's ground through that frame, so every lot sits on the drawn ground.
   - It mounts within the table's `mount_r` and drops past `drop_r`, on the main thread.
   - It is created from `xanadu_open.gd` `_mount_strongbow`.
2. **Theodiga and Phēr: the page's plan laid on the sampled world ground, mounted on a worker.**
   - Sample the drawn ground in the town's frame (`godot/tools/theodiga_town_ground.gd`).
   - Run the page's town maker unchanged on that ground through a rigid placement chosen by search
     (`settlements/theodiga/world/lay_town.js`, `settlements/pher/world/lay_town.js`).
   - Test the laid records with negatives.
   - Mount the result from the town table on a worker:
     - `godot/xanadu/xa_pher_mount.gd` reads `data/pher/town-laid.json`, takes its landing frame in sphere coordinates,
       and writes the ground cuts (`cut_record`) and the keep-out bins for flora.
     - `xa_pher_town.gd` builds the town.

Every mount is wired into `xanadu_open.gd` in the same places. Follow Phēr's lines exactly:
- the preload and var at the top;
- `setup(region, anchor, towns_table)` in `_ready` (around lines 448-521), with its `cut_record`(s) appended to
  `extra_cuts` before `region.set_town_cuts`. That has to happen before the first chunks are built;
- the flora keep-out (`keep_plants`);
- the **one-worker-at-a-time** `update` chain in `_process` (around lines 1289-1309): add your mount's busy flag to every
  other mount's condition, or concurrent GLB parses will contend;
- `_drawn_at` (the views drop-down: a mounted town gets a view);
- `_narrow_detail_radii` and `XaTownLods` (shells beyond the detail radius);
- `mount_now` for shot jobs;
- a `--no-<town>` flag, so a test can run with and without it.

## The first round of work

Do this in order. Stop and report after step 2, before building anything heavy.

1. **Survey the sites. This step only reads.**
   - Write a headless probe (`godot/tools/lower_lake_survey.gd`) that loads `xanadu_open --drawn` with
     `--no-lake-towns --no-erehwon` and the other mounts off.
   - At each of the four drawn points, sample `region.height_at` over the town's footprint:
     - Qiblai: 1.7 km square.
     - Gihon: its page extent (`settlements/gihon/README.md` and `godot/gihon/gh_city.gd`).
     - Kirstabal and The Landing: radius 800 m.
   - Write each grid (int16, as Theodiga's) and a report:
     - relief, mean slope, and how much of the footprint is under the lake level;
     - where the drawn rivers cross it (the Opal at Gihon, the outlet at Qiblai);
     - the trail end's position.
   - Take three shots of the bare ground at each site from a view eye (noon, dusk, night), on the RTX lane.
   - Write `openworld/xanadu-sphere/LOWER-LAKE-SURVEY.md`: per site, what the ground offers, the frame you propose
     (centre, turn; north = -z for Qiblai, the waterfront on the shore for Gihon and Kirstabal), the cuts it would
     need, and any pin change you would ask the map-edit session for.
2. **Report** the survey and your proposed frames to the coordinator, and wait for the owner's go-ahead on them.
3. **Qiblai on the map, Strongbow-style** (`godot/xanadu/xa_qiblai_mount.gd`):
   - Host `qiblai/qb_city.gd` in place:
     - Transform: the city's centre on the drawn point, turned to the frame from step 1, with y shifted so the
       builder's -1,900 m plain lands at the drawn seat (-826.42 m).
     - Its `height_at` is the open world's ground read through that frame.
     - Its sim and crowd are not run here (the open world's sim layer will bring the people).
   - **Ground cuts:** a `cut_record` (Phēr's `_build_cut_record`) so the walled squares and lots stand on pads. No lot
     may float or sink.
   - **Flora keep-out bins** over its lots and streets.
   - **Packs:** load the xanadu pieces from the lake pack the open world already holds (`res://data/xanadu-lake/kits`)
     where they match, rather than a second copy of `erewhon/kits/xanadu.glb`. Report any piece missing from it.
   - **Test** `godot/tests/xanadu_qiblai_mount_test.gd`. Each check needs its negative (`--no-qiblai`, or a frame
     moved off the site):
     - collision under every lot;
     - no lot more than 0.3 m off the ground under it;
     - no lot in the lake;
     - no tree inside a lot;
     - the trail end meets a gate;
     - it mounts inside `mount_r` and drops past `drop_r`;
     - its view entry is listed.
   - **Perf:** add a `qiblai` stop to `godot/tests/xanadu_open_perf.gd`, as Theodiga's opt-in stop, and measure it on
     the RTX lane at noon, 16:20 and 22:00. The gate is 50 fps or more.
     - This laptop drifts 3-4 ms between runs, so compare with and without Qiblai inside one run
       (`--ablate`), never across runs.
     - Erehwon's city stop is already limited by render CPU at about 7,500 draws: keep Qiblai's draw count in check
       with the town LOD shells.
4. **Gihon, the same way** (`xa_gihon_mount.gd`, hosting `gihon/gh_city.gd`):
   - The page's lake (-1,685 m) must meet Lake Qiblai's drawn level (-780.48 m) at the harbour. Choose the frame so the
     waterfront follows the drawn shore.
   - Then cut the city's pads at its seat. If the shore can't be met without moving the pin, that is a proposal for the
     map-edit session, not a ground edit.
5. **The Lower Lake towns: propose only, this round.**
   - **Kirstabal** needs a Godot town. The Theodiga method fits it: lay its page plan (`settlements/kirstabal/src`) on
     the sampled ground and mount the laid records like Phēr.
   - **The Landing, Gihon's ring and the Ālph hamlets** need town-table rows first. The table is baked by
     `openworld/xanadu-sphere/tools/bake_town_table.py`: send the rows (name, id, point, kind, people) to the
     coordinator as a proposal.
   - Write the plan into the survey doc. Don't build these yet.

**Done for this round:**
- the survey doc and its shots;
- Qiblai and Gihon mounted on the drawn ground;
- their tests green with negatives;
- the perf stops measured;
- `xanadu_open_test.gd` no worse than before;
- a sweep note (below).

## Rules

### Where to work
- Work in your own worktree, branched from the local integration branch `claude/merge-1205` at `50c4e7f48` or later.
  That branch holds a fix not yet on `origin/main`: `kits/xanadu/mod-menu.json`'s lake-town slope forms. A re-export
  of the lake xanadu pack without it loses 230 house forms. Make the worktree with LFS smudge off, then pull only what
  you need. A full smudge is about 20 GB and the disk has about 20 GB free:
  ```powershell
  $env:GIT_LFS_SKIP_SMUDGE = '1'
  git worktree add -b gemini/lower-lake ..\krator-gemini-lower-lake claude/merge-1205
  cd ..\krator-gemini-lower-lake
  git lfs pull --include="godot/**"
  ```
- The gitignored `godot/data` (the drawn ground, the lake packs, the kit packs) is not in git. Hard-link it from
  `C:\Users\travi\Documents\krator-godot-exe\godot\data` and treat it as read-only. A copy would be over 30 GB.
- Run `godot --headless --path godot --import` once before any `--script` run. Run it again after adding a
  `class_name`: until the class cache refreshes, every script naming the class fails with
  "Identifier ... not declared".

### Machine and memory
- The machine has 15 GB of RAM and other sessions run beside you.
- **Every Godot run goes through a GPU lane:**
  - headless tests and probes:
    `python tools/harness.py lock --lane auto --stall 90 -- <godot command>`;
  - shots and perf:
    `python tools/harness.py lock --priority --lane rtx --stall 60 -- <command>`.
  - At most two Godot jobs at once across the machine. Don't run `harness.py lock --help`: it queues `--help` as a job.
- The open world already holds several 400-500 MB packs. Load one pack at a time, and check free memory before a run.
  Kit exports (`tools/kit_pack.py --export-glb`) die with `RangeError: Array buffer allocation failed` when RAM is low:
  export one kit at a time.
- Stop if C: falls under 15 GB free.
- Kill processes only by the PID of a job you started. Other sessions run the same tests and the same Krator build.
  A headless Godot test can hang at quit after printing its summary: stop only your own child.

### Files and commits
- Edit UTF-8 sources with your file tools or Python, never PowerShell `Get-Content`/`Set-Content`. PowerShell 5.1
  reads them as cp1252 and `tools/commit.py` rejects the mojibake.
- Commit with `python tools/commit.py` on your branch. Don't push and don't merge into `main` or `claude/merge-1205`:
  the coordinator merges.
- Never commit:
  - licensed asset packs (`godot/assets/third-party/licensed`);
  - Godot `.uid`/`.import` churn;
  - the `building_kit` translation files the import rewrites;
  - shots, or anything under an `asbuilt/` folder except REVIEW.md, findings.json and FINDINGS.md.

### Building rules
- No stand-in boxes and no untextured surfaces (GODOT-LOOK).
- A Godot change to a shared builder must keep the standalone scene working: run `qiblai_test.gd` and
  `gihon_test.gd` after every change to `qb_city.gd` or `gh_city.gd`.
- After any merge, and before handing back, run `--check-only` on every `.gd` file you changed. Ignore the
  autoload-only "Identifier not found" errors.

## Tests to keep green (run before handing back)

- `xanadu_open_test.gd`, `xs_lake_towns_mount_test.gd`, `xs_south_shore_sites_walk_test.gd`;
- `xanadu_dam_test.gd` and `xa_theodiga_town_test.gd`, since you share the update chain;
- `qiblai_test.gd`, `gihon_test.gd`;
- your new mount tests.

Record each one's pass and fail counts before and after your change in the result file.

## Hand back

1. **A result file:** `openworld/xanadu-sphere/handoffs/RESULT-GEMINI-LOWER-LAKE.md`, with the branch, its commits,
   the tests before and after, the perf numbers, the shots' paths, and what is left.
2. **A sweep note:** `C:\Users\travi\AppData\Roaming\Claude\side-session-notes\sweep-2026-12-16\gemini-lower-lake.md`,
   with the tips, the pitfalls, the bugs you met, and the skill updates you would make, each with its file and section
   (for example, `open-world-deployment` or `godot-worldbuilding` `references/pitfalls.md`).
