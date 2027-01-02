Note for all builds: when creating new flora or fauna, tag by biome (arid/mild/wet, hypertropic/tropic/temperate/cold, abyssal vs non, riparian vs non vs both), and harvestability/edibility. If making new flora to be part of a park or compound, don’t make it part of the building: make it a separate plant, with tags, then place it - if making a new building set without any biome specified, make a placeholder and expect it to be replaced later. When making furniture, tag by culture and type (table, chair etc); include outdoor furniture and decorations (fountains, statues, benches etc) as furniture for this purpose, tagged indoor, outdoor, or both. When making buildings, tag by culture, type (civic, market/shop, tavern/inn, industry, farm, single-family dwelling, multi-family dwelling, infrastructure, religious, funerary; buildings can have more than one tag eg a funerary temple would be funerary+religious). Keep dependencies as segregated as possible; the idea is it should be easy to swap in one culture's buildings or one biome’s flora without affecting anything else.  Modular is better! It should be as easy as possible for an agent to identify what components need to be exported to place an object in a different artifact.

**Krator is a Godot project now** (owner, 2026-12-07 and 2026-12-15): Godot 4.7.2 is the only target, new work goes in `godot/`, and nothing new needs an HTML page. The three.js builds stay as the source to port from, and are kept building until the owner says how to wind them down. The rules below about pages, `build.py` and `verify.py` apply to those existing builds; the design rules (tags, core modules, streets, sky, interiors) apply to both. `CLAUDE.md` has the rulings in full.

**Reconstructing `Krator.exe` (Windows zero-console Godot 4.7.2 launcher):** See **[BUILDING-KRATOR-EXE.md](BUILDING-KRATOR-EXE.md)** for full fresh-clone and quick-update instructions. In an existing checkout with `Godot_v4.7.2-stable_win64.exe` in `~/Downloads` (or `KRATOR_GODOT_EXE` set), pull `origin/main` + `git lfs pull` and run `py -3 tools/harness.py lock --desc "rebuild Krator.exe" --lane auto --stall 2 -- py -3 tools/build_krator_exe.py` (or `py -3 tools/build_krator_exe.py`) to regenerate `Krator.exe` and `Krator.pck`.

**CORE MODULES ARE NOT OPTIONAL** (a build that needs something `core/` already is takes the module; it does not write its own, copy it, or leave a "temporary" stand-in.  The rule is easy to drop halfway through a long session: re-read this table before each new fragment, and run the check at the end.)
- **Before the first fragment**, write a `Core adoption` section in the build's `PLAN.md`: the modules the build takes (by name) and, for each module it does not, one line of reason. Start `build.py` from the nearest finished build of the same kind, not from a blank file: a biome from `biomes/swbay` (atmos host binding, water on `core/water`, fruit, tags, the export profile) or `biomes/nhighlands`; a Throne-style station set from `biomes/throne`; a settlement from `settlements/pinnacle-rock` or `settlements/isle-demo` (`CORE-ADOPTION.md` has every build's checklist).
- **Before each new fragment**, ask whether a core module covers it, and read the table before you write it:

  | You need | Take |
  |---|---|
  | randomness, a seed, a hash of (world, cell, index, salt) | `core/rand` (`KRAND`): never `Math.random`, a hand-rolled PRNG or `fract(sin())` |
  | height, relief, strata, noise, rivers on the ground | `core/terrain` (and the scale model's fields), not your own `fbm` or `terrainH` |
  | the scale model's land at 1:1, an open-world region, a settlement on the map's ground | `core/world` (`WORLD.H`, `ROADS`, the streamed flora; `openworld/PLAN-SITES.md`), never a copy of it or a ground of your own |
  | the ground as drawn, for an audit or a camera (not `terrainH`) | `core/drawn` (`KDRAWN.h`: the strip cells, else the mesh's triangles) |
  | what is where, overlap tests, occupancy | `core/space` (`KSPACE`), `core/mask` (`KMASK.canvas`); never `getImageData` for placement |
  | sky, sun, fog, light, weather, cloud deck, the wave field | `core/atmos` (`ATMOS.bindHost` from `core/atmos/host`), the standard skybox plus local detail |
  | a sky for a kit's viewer page (its pieces are lit by their site's sky in the world) | the placeholder sky, `core/atmos/placeholder` (`KratorSky`), read by path through its `placeholder.py`: never a copy in `src/` |
  | the sea, a lake, a river, a fall, a pool, a hot spring, a geyser | `core/water` (open, shore, flow, fall, still, spring, geyser, terraces): no `MAT_WATER`, no ripple shader of your own |
  | camera, viewer, inspector, polygon tool, walk keys, probe, cut-away | `core/host` (`KHOST`), `core/walk`: do not write a camera or a probe |
  | underground: a follow camera that keeps out of the rock, a deck cut with caps, a band or section cut, a deck map and line map, a dither fade, an x-ray, the rock opened over each void's floor | `khost.UNDERGROUND` (`core/host/UNDERGROUND.md`: `91b` follow, `99-host-section` section, `97b` + `core/minimap/decks` map, `core/shader/aids` `KFADE`) and `core/terrain/host/39h-core-cavern-cut.js` (`KCAVERN.cutLayer`) on `KCAVERN`: never a cut shader or spring arm of your own |
  | records, tags, names, vocabulary | `core/tags` (`KTAGS`); everything placed is registered before it is drawn |
  | a building kit's engine (merged geometry by material, `defBuilding` and its records, the sheet's scene, the host hand-over) | `core/engine` (`engine.py`), read by path: a new kit starts from it, never from a copy of another kit's `src/` |
  | a culture's ordinary houses varied from a catalogue of parts (a frame of slots, a style, one part a slot, rules, the interior from the record) | `core/modhouse` (`KMODHOUSE.create(spec)`): a kit writes its spec on it (Xanadu's `extra/88p` is the worked example), never a record engine of its own |
  | furniture and interiors | `kits/catalog` (its engine `core/catalog`, names resolved by `core/catalog/catalog.py`) through `core/furnish`, with `kits/interiors` for rooms |
  | streets, lots, a town | `core/city`; a village or camp: `core/hamlet`; people and time: `core/simulation`, `core/sched`, `core/clock` |
  | flora, fauna, biome zones | `core/biome` and the biome kits (`kits/fauna`, `kits/crops`); new species go into the kit, not the page |
  | surfaces and textures | `core/materials` (the library through `materials.json` and `tools/textures/pack.py`) |
  | export, LOD, minimap | `core/export`, `core/lod`, `core/minimap` |
  | a ruined structure (a ruin, a wrecked machine, an engine, anything with fallen pieces) | `core/ruins` (`KRUINS.watch` it once drawn): the verify harness then asserts nothing floats and every wreck lies on the ground. The default for every ruined structure (the owner, 2026-11-10) |

- **If core lacks it, stop and say so.** Add the piece to core (an opt-in subfolder if builds that pool the folder would change: `core/water/geyser`, `core/atmos/host`) or ask; do not write a bespoke one in the build, and never leave a vendored copy of a core fragment.
- **A check enforces it.** `python3 tools/check_core_use.py` (a step of `tools/test_all.py`) fails on a build that does not list the core modules its kind needs, or whose own fragments write a PRNG, a `fract(sin())` hash, a value noise, `getImageData`, `MAT_WATER =`, a sky dome or a copy of the placeholder sky (`KratorSky`). It compares with `tools/core_use_baseline.json` (today's findings), so old code passes and new code cannot add to the pile. A deliberate exception is a line in the script with its reason: `NOT_APPLICABLE` (a module a build cannot use), `PLACED` (settlements already placed on the world map with their biome data: Pinnacle Rock, the isle demo, Hook, Longsong; the sky and water rules apply to them and they are rebuilt when the biome files change; every other settlement is left alone until it is placed), and `SINGLE_COMPLEX` / `CAVERN` (Longsong, Dhelv: exempt from "takes `core/simulation` therefore takes `core/city`" until `core/city` has a single-complex mode and a cavern setting). Run it before you say a build is done.
- **A new build takes the survey's checks from its first commit** (CORE-IMPROVEMENTS.md items 22-31, the survey of 2026-11-11): list it under every check in `tools/checks_optin.json`, start `build.py` and `verify.py` from `tools/new_build/` (`buildlib.through_tools_build`, `buildlib.CORE_BIOME_MIN`, `verify_page(..., checks=harness.SURVEY)`), write node tests on `tools/ktest.js`, run `python3 tools/lfs_needs.py <build> --pull` in a fresh worktree and commit with `python3 tools/commit.py -F msg.txt`. `tools/new_build/README.md` has the list. Old builds take them at the next all-builds rebuild (TODO.md, "switch on checks 22-31 everywhere").

**A BUILD WITH INTERIORS IS READ BACK AS BUILT BEFORE IT IS CALLED DONE** (tools/asbuilt/FIX-PLANS.md plan 3, K6; 2026-12-07).
The as-built reviews found doors planned but never cut through the walls a page draws, rooms whose records do not match
the drawn rooms, and thin furnishing, in every large build they read. So, as `tools/check_core_use.py` holds the core-module rule:

- run `tools/asbuilt` on the page (an adapter in `tools/asbuilt/adapters/`; `tools/asbuilt/README.md`) and keep its
  `<build>/asbuilt/REVIEW.md` current: what each finding is, real or the tool's reading, and what is fixed;
- add the page to `ASBUILT_NIGHTLY` in `tools/test_all.py` with its accepted counts in `tools/asbuilt/budgets.json`
  (`asbuilt.py ... --assert tools/asbuilt/budgets.json --accept`): the nightly fails when a door, floor, piece, reach,
  unfurnished or sparse count rises;
- a builder that draws walls round planned rooms cuts every planned door and counts them (`kits/interiors/API.md`, section 7:
  `globalThis.KDOORCUT`, the verify harness's `doors-cut` assert);
- the interior sets' records pass `kits/interiors/tests/test-asbuilt-records.js` (doors on outlines, every room reached,
  floors claimed) and `test-furnish-floor.js` (pieces per room against `tools/asbuilt/furnish_targets.json`), both in `test_all`.

We want new builds to reference core modules as much as possible rather than building bespoke systems for each build.

When placing streets, paths, and highways, make sure they connect to existing network unless otherwise specified. Ask if unclear.
By default, builds should use the standard Krator skybox with gas giant and sun, +/- relevant local details (distant mountains and volcano position, etc). This will eventually be replaced with a more fully rendered open world.
Open water (bays, lakes, the sea) uses the shared wave field, and standard (PBR) materials take their reflections from the build's own sky: both come from `core/atmos` (`#include <atmos_waves>`, `ATMOS.skylight`; `core/atmos/README.md` says how to take them). Do not write a build's own wave sum or environment map.

**DEV TOOLS**
Add inspector tool to all builds that is toggleable; when on, mousing over shows top level name of asset, classification (building vs flora vs furniture vs life layer etc), tags (biome, culture, .
Add polygon tool that allows user to create copy/pasteable coordinates for debugging and object placement.



**Life/simulation layer**
When building life layer, Voth currently has the most complete example. Its pathing layer should be incorporated into all new builds as soon as life layer is being designed. It also has the most complete and comprehensive collision system which can be used as an example. Never encode a world rule solely in the visual implementation if it could exist as simulation data!

Bad:

if (x > -500 && x < 200 && faction === "screamer") {
    spawnRaid();
}

Good:

Screamer faction
    territory: North Crater
    hostility: Player
    behavior:
        raid hostile settlements

Bad:

merchant walks to this coordinate

Good:

Merchant
    preferred activity: TRADE

Market
    activity: TRADE
    capacity: 20

Bad:

Mav's gatherers walk to these four coordinates.

Good:

Gatherer
    activity: GATHER_FOOD

Jungle region
    resource: FRUIT
    gatherable: true

That is the difference between a procedural scene generator and a procedural world simulator.

**Furniture that is not always drawn is data first.** When a build draws furniture only near the camera (interiors
streamed in and out, anything planned on demand), the drawing is never the furniture's only home. Always:
1. **Records apart from the drawing.** Each building's plan and pieces are a record (id, key, variant, seed, pose,
   room, type, job), computed once by a pure function of the building's inputs, kept whatever is drawn, and read by
   anything that needs them (the simulation's slots, an export) without waiting for the camera.
2. **A camera-independent index.** Every record exists without anyone looking: baked headless into a committed JSON
   file the build inlines (fingerprinted per building, so a stale entry is recomputed instead of trusted), with an
   idle-time fill for what the bake lacks. The lights the pieces carry come from the records too.
3. **Edits as an overlay.** Changes (the owner's, later the player's) are kept as deltas keyed by piece id, applied
   to every read of a record, so they survive a building being dropped and rebuilt; a delta names its piece's key and
   is skipped, not misapplied, when the catalog has changed under it.
Mav's Refuge is the worked example (`settlements/mavs-refuge/src/57a-interiors.js`, `bake_interiors.py`).

Give people and creatures a schedule, or at least the scaffolding for one, even if night/day is not implemented yet. A dummy schedule can have 'null' or the same activity for every hour.
Give them a primary faction (eg, Beast Riders) plus sub faction (eg, Quetzal Tribe) and a job (merchant, farmer, etc)

## Where things are
**Building on Windows:** a `build.py` must name `encoding='utf-8'` on every `open()` (and `newline='\n'`); without it
Python writes the local code page and the page's em dashes become byte 0x97 (Locus shipped so once, Oct 2026). Every
`build.py` names it since 2026-10-08, and `tools/check_encoding.py` (run by `tools/test_all.py` and CI) fails on one that does not.

**Checks and CI.** `python3 tools/test_all.py` runs every check the repo has (the port lint, the insulation check, the
encoding lint, every node test, a rebuild of every build and the hash baseline); `--nightly` adds the furniture
fingerprint, `verify.py --assert` on the critical-path builds and the Godot tests. GitHub Actions runs the first on every
push (`.github/workflows/checks.yml`, which also fails if a committed page is not what its sources build) and the second
nightly (`nightly.yml`). A verify.py takes its harness from `tools/harness.py`; `python3 tools/harness.py smoke <pages>`
loads any pages headless and reports their error panels.

**Verifying every page: `tools/verify_all.py`** (Stage 8's driver, STAGE-8/PLAN.md D5 and step 29). It lists every built
page (`port_baseline.py`'s pages plus the targets `tools/build.py --all` skips) with its `verify.py --assert` command
(biome and station pages `--all-views`; an override in `tools/verify_all.json`; else the gate its README or verify.py
documents; else `--assert`) and runs them, longest first, through the harness's lanes (arc, rtx, and the cloud lanes when
`harness.py cloud status` says a machine is on), with the lock, the queue, the watchdog and the verify cache, KRATOR_GL=gpu.
```powershell
python tools/verify_all.py --dry-run                 # the pages that differ from PORT-BASELINE.json, each command and where it came from
python tools/verify_all.py --all --workers 1 biomes/rift kits/crops   # run some (one headless Chrome at a time)
python tools/verify_all.py --detach                  # the whole run, detached; --resume carries it on after a crash
python tools/verify_all.py --resume --retry-failed   # rerun what failed, stalled or crashed
```
Tiering (`--tier auto`, the default): a page whose only moved inputs (its build manifest at `--since` and now) are proven
no-look core items (`tools/verify_all.json` "no_look", each with its proof) runs its main view only; every other page runs
its full command. A run lives in `%LOCALAPPDATA%/krator-verify-all/runs/<name>/`: `report.md` (pass, cached, known, fail,
and the owner's D30 list row by row), `report.json`, `results.tsv`, a log per job. A known failure is one whose every
failed item matches `verify_all.json` "known" (D30, STAGE-8/PLAN.md section 5; the HANDOFF-REBUILD carried list shown apart);
`STALE PASS` and a GPU pass with no renderer line do not count. The driver never starts, stops or prewarms a cloud
machine (the owner's priced yes); when a cloud lane ran a job its report says to tell the owner the queue is empty.
`tools/tests/test_verify_all.py` tests the page list, the arguments, the log reading and a resume.

**Built pages and texture packs are in Git LFS** (2026-10-08, like the texture library): every `dist/*.html` and
`dist/*.js`, the pages the Voth lineage writes beside `build.py`, and every packed `tex/*.webp`. A clone needs `git lfs`
to open a page; `GIT_LFS_SKIP_SMUDGE=1` plus `git lfs pull --include='*/*/tex/*'` is enough to build. LFS stores a
file once by content, so the same packed set in twenty builds costs one copy.

**Disk use** (owner, 2026-12-31). A full checkout was about 29 GB (5.6 GB of Git files, 23.7 GB of LFS files), and
the LFS store under `.git/lfs` held another 22 GB for the current files, up to 43 GB for every version ever pushed.
- **`.lfsconfig` keeps the retired side as pointers**: every built page and bundle (`dist/*.html`, `dist/*.js`, the
  Voth lineage's pages, `*.tex.*.js`) and `kits/fauna/rig/sources/**` (the raw Meshy meshes) are left out of checkout
  and `git lfs pull`, about 9 GB a worktree. A build rebuilds its own pages. To fetch some anyway, name them and clear
  the exclusion: `git lfs pull -I "biomes/sedesert/dist/*" -X ""` (`tools/lfs_needs.py --pull` does this for what a
  build reads). `git config lfs.fetchexclude ""` turns it off in one clone.
- **Worktrees go outside the repo folder**, for example `git worktree add ../krator-wt/<branch> -b <branch>`, never
  under `.claude/worktrees/` or another folder inside the checkout. Worktrees share `.git` and its LFS store, but
  each one has its own copy of every LFS file. Remove one when its branch is merged: `git worktree remove <path>`,
  then `git worktree prune`. On Windows, a Dev Drive (ReFS) shares identical file blocks between worktrees.
- **Prune the LFS store** now and then: `git lfs prune` deletes the LFS versions no recent commit and no unpushed
  branch needs (`git lfs prune --dry-run --verbose` shows what it would delete first). Every clone should point
  at one store (`git config lfs.storage <shared path>`) rather than download its own.
- **Images are not inlined in JSON**: a `world.json` stores its textures and its ground map as WebP files in `tex/`
  next to it (`"from": "file"`), not as `data:image/png;base64` strings.

There is an included skill file, painting-to-3d-world. Read before starting a new settlement or building kit, or when making large change or expansion to existing ones. When pushing changes to the main branch, reread the skill file, and update with any useful lessons from the build, including known pitfalls, ways to overcome them, and ways to better organize and implement builds. If you run into a particularly aggravating or repeat problem and solve it, note it in the file readme so future sessions without context can pick up the trick and note it in the skill file.

**Skills.** Two skills are kept with the repo, each in two copies: a folder Claude Code loads by itself and a zip
for uploading to claude.ai (or giving to someone else's Claude):

| Skill | Folder | Zip | Read it before |
|---|---|---|---|
| painting-to-3d-world | inside the zip | `painting-to-3d-world.skill` | a new settlement or kit, or a large expansion |
| character-modeling | `.claude/skills/character-modeling/` | `character-modeling.skill` | any work on `core/charactermodels` (bodies, clothes, clips, posture, the Godot twin) |

**Keep both copies of a skill up to date with lessons learned.** When a session solves a problem worth not solving
twice (a bug with a non-obvious cause, a pitfall in Blender, MPFB, Meshy or Godot, a better way to work with the owner's
feedback), add it to the skill before pushing to main: for character-modeling, the symptom, the cause and the fix go
in `references/pitfalls.md` under their area, and a change of method in `SKILL.md`. Then rebuild the zip from the
folder so the two match:

```
cd .claude/skills && rm -f ../../character-modeling.skill && zip -qr ../../character-modeling.skill character-modeling -x '*/__pycache__/*'
```

and commit the folder and the zip together. A zip that is older than its folder is out of date: `unzip -l
character-modeling.skill` lists what it holds.

`GODOT-PLAN.md` is the repo-wide plan for auditing every module, quarantining the
browser-native code and porting the rest to Godot; read it before adding a core module or
starting a build. `ROADMAP.md` (2026-10-08) is the synthesis of three evaluations of the repo (ChatGPT's and Gemini's are
in `evals/`): which of their claims hold, what they missed, and the order of work; its section 6 amends `TODO.md`'s "Port: next". `INDEX.md` lists every build and links to each build's own index. `CLAUDE.md`
holds the working rules for agents. `VISUAL-BAR.md` is the look every world is judged against:
the pillars, the banned outcomes, the measured gates, the delta loop and which engine carries
each part; read it before a new build or a lighting or texture pass. Settlements are in `settlements/`, building
kits in `kits/`, biomes in `biomes/`, shared code in `core/`, and open worlds (a region of the scale model at 1:1,
streamed, with the biome kits' flora, the built settlements placed in it as tiles baked from their own pages, and
highways between them) in `openworld/` (`openworld/isle-demo/README.md`; the first, the eastern desert, is retired: `archive/little-demo`). The gallery of the
three.js worlds is built from `gallery/` (see `gallery/README.md`).

**Do not update or republish the Krator Worlds gallery** (owner, 2026-12-07): Godot is the canonical version of Krator.
The local copy that `host/` serves is separate: the owner keeps it running as a reference while the port goes on (2026-12-24).

When making changes to an existing or in-progress build, particurly after change that has wide impact or when trying to revise broken geometry, provide a link to the local version of the .html render or a mock.html.
