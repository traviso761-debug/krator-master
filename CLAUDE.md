# Krator — notes for Claude

> **HTML PAGES ARE RETIRED (owner, 2026-12-15). GODOT IS THE ONLY TARGET.**
> Godot-only methods (shaders, addons, GDScript generators, engine features) are allowed and preferred from now on.
> New work goes in `godot/`; nothing new has to run in three.js or the browser, and nothing needs an HTML twin.
> Where a rule below asks for HTML/Godot parity, a three.js page, an HTML verify or a page rebuild for *new* work,
> this ruling overrides it. The existing pages, `build.py`s and `test_all.py` steps stay until the owner says how to
> wind them down: do not delete or stop building them unasked. Existing `src/` generators stay a source to port
> from or bake out of. `GODOT-PLAN.md` carries the same ruling.

> **EVERY GODOT RUN TAKES A LANE (owner, 2026-12-15): at most two Godot jobs on the machine at once.**
> Headless tests, bakes, imports and probes use either lane:
> `python tools/harness.py lock --desc "<session>: <what, in plain words>" --lane auto --stall 60 -- godot --headless ...`.
> Screenshots and perf runs go to the front of the RTX queue:
> `python tools/harness.py lock --desc "..." --priority --lane rtx -- godot ...` (a windowed non-RTX shot can take
> `--lane arc` with `--gpu-index 1`). **Every queued job names itself and its priority (owner, 2026-12-21):** `lock`
> refuses to run without `--desc` (or `KRATOR_GPU_DESC`), and the ticket and the lock's owner line carry the description
> and `priority` (front or normal), which `python tools/harness.py lanes` and the GPU queue pane show. Waiters queue
> first come, first served, priority jobs first. Never start Godot outside a lane, and don't wait on a free-memory rule
> instead: the lane is the gate. Until `--desc` is merged into `origin/main`, run the shared copy:
> `python C:\Users\travi\AppData\Local\Temp\claude\s\550591288708\scratchpad\lanes\harness.py lock --desc ...`.

Krator is a world in Godot 4.7.2 (`godot/`): its open world, biomes, settlements, simulation and combat. It began as a
set of procedural three.js worlds (settlements, building kits, biomes), each built from numbered `src/` fragments by its
own `build.py` into a single self-contained HTML file. Those builds are still here, as the source to port or bake from.

Read `README.md` first: it holds the design rules for every build (tagging,
modularity, the inspector and polygon tools, the standard skybox). `INDEX.md`
says which build holds what.

## Working rules (the roadmap's stages 0 to 2, merged into `main` 2026-10-14)

Three evaluations of the repo produced a roadmap (`ROADMAP.md`, and the owner's "Krator Roadmap" doc). Its stages 0
to 2 ran on the branch `full-refactor` and are merged; stage 3 (one interface for every settlement, `ROADMAP.md`
section 10) and the city-layout module (`core/city/PLAN.md`) are next. Every session follows these rules.

**Check before you push.** `python3 tools/test_all.py` runs the port lint, the insulation check, the encoding lint,
every node test under `core/`, a rebuild of every build and the hash baseline (`--no-build` skips the rebuilds;
`--nightly` adds `verify.py --assert` on the critical builds and the Godot tests), plus the ratcheted lints (`tools/ratchet.py`: each fails only on
what is new): `check_assembly` (clashes, order and missing fragments on the built pages; `tools/fragment_needs.json` declares a shared fragment's
needs), `check_source` (trailing `//`, `|| <number>`, shader text), `check_gd_lambdas` (a local changed inside a GDScript lambda: the change is lost),
`check_vendor`, `check_views`, `check_cells --ratchet`, `check_stale`, with `check_budgets`
hard. **Build with `python3 tools/build.py <build>`**: the same build, plus the LFS refusal, the page cap, the fragment needs and its
`build-inputs.json`; `python3 tools/reach.py <file>` says which pages a shared file reaches before you change it. CI runs it on pushes to `main`
and on pull requests, not on working branches, so run it yourself before a merge (`.github/workflows/`); the nightly job runs on `main`.
**A branch session does not run the full `test_all.py`** (owner, 2026-12-07): it runs the lints (`check_port`, `check_insulation`,
`check_encoding`, `check_core_use`), the node tests for what it touched, a rebuild and `verify.py --assert` of every build its change
reaches (`tools/reach.py`), and `port_baseline.py`. The integration session runs the full `test_all.py` before each push. A `verify.py` takes the shared harness (`tools/harness.py`:
the Chromium launcher, the local three.js, `smoke`, `walk`, `export`); do not paste a launcher into one. Every
`build*.py` imports `tools/build_sources.py` and calls `report()` before its first write, so `--list-sources` prints
what it reads; `tools/dep_graph.py` builds `DEPS.json` from those lists (a new build copies the pattern from the
nearest one; one without it falls back to the comment-counting text scan). Built pages,
bundles and texture packs are in Git LFS (`.gitattributes`): a checkout needs `git lfs`. **Disk use** (owner,
2026-12-31; `README.md`, "Disk use"): `.lfsconfig` leaves built pages, bundles and the raw Meshy sources as pointers
(fetch one with `git lfs pull -I <path> -X ""`); make a worktree outside the checkout (`../krator-wt/<branch>`, never
`.claude/worktrees/`) and remove it once merged; never write an image into JSON as a base64 data URL (a `world.json`
keeps its images as `tex/*.webp` files, `"from": "file"`).

**Two GPU lanes, a queue, a watchdog and a verify cache** (owner, 2026-11-02 and 2026-11-03; `tools/harness.py`, its docstring). `arc` is the Intel Arc 140T (`krator-verify-gpu.lock`, the lock older harness copies take); `rtx` is the RTX 5060 (`krator-verify-gpu-rtx.lock`; Chromium gets `--force_high_performance_gpu`, and the `gpu-renderer` assert checks the vendor). Pick with `KRATOR_GPU_LANE=arc|rtx|auto`: unset, a verify takes `auto` (whichever lane frees first) and a timing run (`--timing`, `perf_views.py`, `ground_shots`, `harness.py lock`) takes `arc`, so numbers stay comparable; a Godot GPU run takes `harness.py lock --lane rtx -- godot ...` (Godot picks the RTX by default; `--headless` tests use no GPU). Waiters queue first come first served (`python3 tools/harness.py lanes` shows holders and queues); do not take a lock in bash. **Cloud lanes** `vast0` and `vast1` (2026-11-10, `tools/CLOUD-LANE.md`): the two GPUs of a rented vast.ai machine, on while `harness.py cloud status` says so; a GPU `verify.py` then queues for them too (`auto`), or asks for one (`KRATOR_GPU_LANE=vast0`, or `cloud`). Its working tree goes up over SSH; uncommitted pages verify as they are. Timing runs and `harness.py lock` stay local. The machine bills by the hour while it runs: tell the owner when the queue is empty. A `verify.py` re-runs itself under the stall watchdog, as `harness.py lock` runs its command: no output and no file in `--out` for 25 minutes (`KRATOR_GPU_STALL_MIN`) kills the job's process tree, releases the lock and exits 124 "STALLED": rerun it. While the job progresses the owner file is touched each minute (only then: a job silent 20 minutes stops beating). A Godot job silent 60 s after its final summary is killed with the summary's result kept (`--exit-grace S`), and one printing the same script error 40 times is killed with 1. In Godot, the `KRunGuard` autoload (`godot/krator/run_guard.gd`) quits a `--script` run with 1 on a compile error or a looping script error, and joins tracked workers at exit: a fire-and-forget worker task goes through `KWorkers.track`, and an exit-time join through `KWorkers.join` (`godot/krator/kworkers.gd`; a plain join deadlocks a worker waiting on the render server). An `--assert` verify that passed on the same bytes (page, every file it loaded, verify.py, harness, arguments) prints "cached pass" and is skipped: `--no-cache` reruns, failures are never cached. **The heartbeat rule still holds for a holder without the watchdog** (an older harness copy, a bash holder): check a GPU job every 30 minutes: the process is alive and its output or page has moved since the last check. A job with no progress in 30 minutes is hung: stop it by PID and release the lock, then rerun or report it; this needs no one's permission. A session waiting on the lock may do the same to another holder's job after confirming the same way, and tells that session. Stop by PID or script name only, never by a match on the session id, and never stop a job that is merely slow but still moving. Never wrap a lane job in `timeout` (the watchdog and `--exit-grace` end it; a killed wrapper leaves the job holding the lane), never run `harness.py lock --help` (it queues for a lane), and commit before you queue a render, so a merge in a shared checkout cannot change what it draws (owner, 2026-12-16).

**The survey's checks (CORE-IMPROVEMENTS.md items 22-31, 2026-11-11): on for new builds, everywhere at the next ride-along.**
A lane lock without `KRATOR_GL=gpu` fails `gpu-renderer` hard (the harness prints the renderer in its first line); a pass on a
page whose sources moved since it was built prints "STALE PASS"; `check_stale` calls a docs or import-path change
"DOCS-ONLY" and does not fail on it. The rest is opt-in per build in `tools/checks_optin.json` (`recorded`, `minset`, `samplers`,
`drawn-ground`, `names`; `KRATOR_CHECKS=all` for one run): **a new build lists itself under each and starts its `build.py` and
`verify.py` from `tools/new_build/`**; the ride-along pass sets every list to `"*"` (TODO.md, "switch on checks 22-31
everywhere"). In a fresh worktree run `python3 tools/lfs_needs.py <build> --pull` first. Node tests: `tools/ktest.js`
(`T.ok`, `T.neg` with a fault and a fix, `T.done()`), never a local `ok`. Commit with `python3 tools/commit.py -F msg.txt`
(a message file, the staged text checked for a BOM, mojibake and CRLF). No apostrophe or colon in a view or check name.

**Interiors are read back as built (2026-12-07; `tools/asbuilt/FIX-PLANS.md` plan 3).** A build with interiors runs `tools/asbuilt`
on its page before it is called done, keeps `<build>/asbuilt/REVIEW.md` current, and joins `ASBUILT_NIGHTLY` in `test_all.py` with
its counts in `tools/asbuilt/budgets.json` (a count may only fall). A builder that draws walls round planned rooms cuts every
planned door and counts them in `globalThis.KDOORCUT` (`kits/interiors/API.md` section 7): `verify.py --assert` fails an uncut
door (`doors-cut`) unless `tools/asbuilt/doors_expected.json` records it. The set records pass `kits/interiors/tests/test-asbuilt-records.js`
and `test-furnish-floor.js` (both in `test_all`; their expected lists may only shrink). `README.md` has the rule.

**Merging and committing (the 2026-12-03 sweep; `HANDOFF-SESSION-ARCHITECTURE.md` section 9).** Merge with `git merge
--no-commit`, then `commit.py -F` (`--no-edit` skips it, and the merge loses its Co-Authored-By line). Generated files
(dist pages, tex packs, `build-inputs.json`, `page-packs.json`) take either side and are rebuilt, never hand-merged. After a
merge that touches `tools/scale-model`, check each raster and `model.json` against both parents (binary and one-line files
take one side whole) and `node --check` its `src/`. Never commit `.uid` files, never `git add -A` or a bare `git stash` in a
shared checkout. `test_all` rewrites `godot/data/sim/south_integration_sim.json`: `git checkout` it before committing.
In a shared checkout `commit.py` commits whatever is staged, another session's staging included (owner, 2026-12-16; the
2026-12-16 sweep): abort unless `git diff --cached --name-only` is empty before you stage; stage explicit paths; compare the
staged list with yours (for a merge, with `git diff --name-only <merge-base> <branch>`) and abort on anything extra; stage,
check and commit in one command. A worktree's `index.lock` is in its gitdir (`krator-master/.git/worktrees/<name>/`, not
`<worktree>/.git`): wait for it and retry, never delete it.

**Shared outputs, Windows edits, measurements and the exe (owner, 2026-12-16; `SWEEP-2026-12-16.md`).**
- Git-ignored outputs (kit packs, character pieces, gen bundles) can be hard links shared by several worktrees: a tool writes
  them to a temporary name and replaces the file, never in place (`kit_pack.py` since 733d55ef0). Before raising a ratchet's
  baseline for one kit, check `fsutil hardlink list <file>` and its time: another checkout's export may have written through.
- Before a scripted edit, detect the file's line ending and keep it; Python writes with `newline=''`.
- To measure a performance change, time the old default in the same session with an environment override (for example
  `KRATOR_VRAM=bptc`), not against a number from another day or machine.
- Find a change's reach by searching every `build-inputs.json` for its path (`tools/reach.py <file>`), before you change it.
- The exe folder (`krator-godot-exe`, detached): `git checkout` refuses over local edits even when they equal the target.
  Compare `git hash-object <f>` with `git rev-parse <target>:<f>`; reset only the equal ones, then check out. Keep the owner's
  own local edits there, and never `git checkout -- godot`.

**Who works where.** No separate economy session runs any more (owner, 2026-10-18): `core/simulation/` is edited
on `main` like any other core module, and **the isle demo (`settlements/isle-demo`) is the test case the economy is
tuned on as it is built** (two towns of one polity trading by sea; `settlements/isle-demo/PLAN.md` sections 5 and 7).
A change to `core/simulation` keeps Voth's stocks proof, `test-sim.js` and the baseline unchanged unless the change is
meant to move them. The city-layout module work owns `core/city/` and Voth's layout fragments (`15`, `30`-`35`); keep
out of its files, or ask.

**Audio (owner, 2026-11-09).** The Audio Lab and `core/audio` (code, cue, soundscape and music records, the catalogue's text, the
credits) are committed to this repo like any core module; the clips themselves (`krator-audio/`, outside the repo) go in only once a
cue, soundscape or piece the game plays names them. `core/audio/README.md`, "The rule".

**Rebuild what a shared change reaches.** On 2026-10-08, 29 committed pages and the hash baseline were behind
their sources because a change to `core/` was rebuilt into one build only. After editing anything under `core/`,
`kits/catalog/` or a kit other builds vendor, rebuild every build that takes it and commit those pages too. The
Throne's stations (`python3 build.py --station <name>` in `biomes/throne`) and every station kit's other stations
(`--station <name>`) are separate build commands (Girder's hero page is retired to `archive/girder-hero`, 2026-11-10); `kits/interiors` builds before `kits/ancients-interiors` (which loads its
`dist/interiors-core.js`). Then `python3 tools/port_baseline.py`; rewrite the baseline only for pages you changed
on purpose and checked. A change that rebuilds every build (or most of them) takes the items parked in `TODO.md`, "Ride along with the
next all-builds rebuild", with it.

**Goods have real storage and logistics (owner, 2026-12-04; `godot/krator/CARGO.md`).** In every build, a good is a
mass with a bulk density, and whatever holds it has a real capacity: a container holds what its volume and strength allow
(`min(cap_kg, cap_m3 x density)`), a store holds what its containers and floor hold, a cart or ship what its bed, hold and
draught allow. Nothing is abstracted into a box of infinite holding: no store, chest, bay or hold whose stock is not
bounded by the containers drawn for it, and no prop scaled to mean "less". Draw an amount with
`KratorItemCatalog.instantiate_cargo(good, kg, ...)`: it lays as many full-size units as the kilograms fill and reports an
overflow (more than the bed holds) as an error the sim must not make. A new good gets its density; a new cargo prop
declares what it holds (`cargo_amounts.json`).

**Write code that is the same on every machine and in Godot.**
- Every text-mode `open()` in a build.py names `encoding='utf-8'` (and `newline='\n'` when writing).
- A path written into a page or a manifest uses `/`, never `os.sep` (`os.path.relpath(...).replace(os.sep, '/')`):
  Verge's page differed between Windows and Linux builds because of this.
- New placement draws from `core/rand` (`KRAND`): a tile or cell is seeded from a hash of (world, cell, index,
  salt), never from how many draws came before it, and never from a `Math.sin` hash.
- Placement never reads canvas pixels (`getImageData`): use `core/mask` (`KMASK.canvas`). GPU and CPU canvases
  disagree.
- A numeric default is `x == null ? d : x`, not `x || d` (0 is a real seed, scale and renderOrder).
- **Every ruined structure is watched by `core/ruins`** (owner, 2026-11-10): once it is drawn, `KRUINS.watch(root, {name, ground})`; the verify
  harness asserts nothing floats and every wreck lies on its lowest points on the ground. Seat wreckage by its rotated extents, never at a fixed height.
- Everything placed is registered in `core/tags` before it is drawn; a builder draws a record, it does not decide
  where things go.
- Look a core signature up in `docs/CORE-API-INDEX.md` (`tools/make_core_api_index.py`) before grepping `core/` for it.
- Do not copy infrastructure into a build (camera, probe, PRNG, noise, terrainH, sky, verify harness): take the
  `core/` module, or ask before writing a new one. `GODOT-PLAN.md` section 6 has the full list.
  **This is checked, and it is the rule that gets dropped mid-session:** `README.md` "CORE MODULES ARE NOT OPTIONAL" has the table of
  what to take for what, and `tools/check_core_use.py` (a `test_all.py` step) fails a build that skips a module its kind needs or
  writes its own PRNG, noise, `getImageData`, water shader or sky dome. Start a new build from the nearest finished one, write its
  `Core adoption` section in `PLAN.md` first, and run the check before calling it done.
- A city's placement (streets, lots, infill) goes on `core/city` (`core/city/README.md`, "Porting a settlement"),
  not a new bespoke pass. Do not write another spatial hash or occupancy grid: use `core/space` (`KSPACE`), which the biome core
  already takes and `core/city` is moving onto (`core/city/PLAN.md`).
- **Voth is the city plan on `core/city`** (`settlements/voth`; owner, 2026-10-09; built in `settlements/streetlab` until
  2026-10-14). The first Voth's page is retired (`archive/voth-first`); its `src/` stays in `settlements/voth` as Voth's
  source library, which the build runs or lifts by name: port from it, do not add features to it.
- `core/city` will become the NPC-placement and quest-building tool and, later, the player's settlement builder, so
  it will run in Godot: keep its data side free of three.js and the DOM, its records keyed by stable ids, its edits
  kept as deltas by id, and its rules (overlap, frontage, slope) as plain functions on records.

**Fixed on the way (do not reintroduce).** `BIO.iridBarkMat` is one core material kind (`core/biome/30-core-foliage.js`).
The catalog furniture batch keeps indices when a build asks (`KF.batch({indexed:true})`, `KFURN.useBatch(...,
{indexed:true})`; every furnished build does): do not write new code that depends on triangle soup. Normal maps from
`tools/textures/pack.py` are lossless. Placement on `core/mask`, never `getImageData`, in every build ported so far.

**Godot is 4.7.2** (the owner's version). Every Godot test passes on it; the Dhelv navigation test (branch
`claude/zeijani`) fails on 4.5. Run `godot --headless --path godot --import` once in a fresh checkout before a
`--script` test, so the class names register.

## Layout

| Path | What |
|---|---|
| `settlements/<name>/` | one world per folder: `src/`, `build.py`, `verify.py`, docs, `dist/` |
| `kits/ancients/` | the Ancients building kit and its per-site targets |
| `kits/port/` | the Ancient Port kit (`settlements/port` until 2026-11-03): the Ancient Port segments and vessels (a sibling of `kits/ancients`), which will build Hook and may be reused on other coasts. Call it the Ancient Port kit |
| `kits/ringsea/` | the Ring Sea watercraft kit: 31 vessels, one fragment each |
| `kits/catalog/` | master catalog: 1883 furniture pieces (and the arms kit's racks and stands, made per culture) in the furniture SPEC shape, one file per culture (plus generic containers, food, drink, supplies and biome fruit). Verified: `build.py`, `verify.py --assert` |
| `kits/interiors/` | `ROOM()` and the furniture placer (engine-neutral, ported from Yuni), a catalog adapter, outline view and cut-away: a verified demo. Read `API.md` |
| `kits/ancients-interiors/` | the Ancients' ship interiors (backported from Noah's Regret) on `kits/interiors`: the ship's room kinds, ship's rooms and cabins, fourteen hall recipes in two dresses, each audited; bundled as `KratorAncientsInteriors` (`kit_bundle.bundle()`). Verified: `build.py`, `verify.py --assert`. Read `API.md` |
| `kits/furniture/` | scaffolding only: read `SPEC.md` |
| `kits/motor-vehicles/` | the Motor Vehicles kit: a `VEHICLE` registry on the catalog core, one file per culture (geomancer, republic, iziz, eastabyss, post-apoc: a buggy, an eight-wheeled crawler, a six-wheeler, a caravan truck, a tracked hab), bundled for any world as `KratorVehicles` (`vehicle_bundle.bundle()`), textured from the library as detail maps (`materials.json`, `tex/`). Verified: `build.py`, `verify.py --assert` |
| `kits/mechs/` | the Mechs kit: skinned, animated walkers (leg IK with planted feet, idle / walk / attack clips with fire and impact events, a z-fighting audit) on the catalog core and the motor-vehicles frame, bundled as `KratorMechs`; one file per mech (Iziz: seventeen walkers, from a hound-sized drone to a walking siege tower, the Castra in two variants; the Stalkers of the Catch: two, man-sized and sleek). Verified: `build.py`, `verify.py --assert`. Read `README.md`, `API.md` |
| `kits/metropolis/` | the metropolis test bed (`biomes/ancientsvalley/PLAN-ANOMALIES.md` section 13): sixteen Ancient towers designed for the range tiers, two built with audited interiors; `KSHELL`, the baked shell (polar and box heightfields, a prototype of `core/shell`). Read `PLAN.md`, `README.md` |
| `kits/iziz-vernacular/` | the Iziz Vernacular (from `settlements/iziz/src`, 2026-11-03): the settlers' houses, trades, civic, works, farms, guilds and frontier as `VERN.def` records on the `vn*` helpers, drawing through the Ancients core. Iziz, Pylon and Talia read it in place; Verge and the isle demo bundle it (`IZV`); Highlands, Dalab and Ys check their copies against it. Its sheet is still Iziz's `vernacular` target. Read `README.md` |
| `kits/highlands/` | the Highlands kit (from `settlements/highlands/src`, 2026-11-03): the Republican, Rustic and Tribal sets on a shared foundation (textures, materials, motifs, helpers, carving, frame, dress, trades table, furniture glue); `highlands.py` gives one culture's files (`culture_files('rustic')`). Highlands reads it in place (its sheet and Roketstad); Reed Lake, Dalab and Ys check their copies against it. Read `README.md` |
| `kits/xanadu/` | the Xanadu kit (from `settlements/xanadu/src`, 2026-11-03): the southern Sultanate's buildings (Tibetan massing, Indian, Turkish and Persian detail), and `kit_bundle.py` sealing them as `XAK` for another world (Longsong's villages). Xanadu reads it in place (its sheet and Erewhon). Read `README.md` |
| `kits/locus/`, `kits/eastern-abyssal/` | the Locus kit (the Geomancers' oil town's buildings, `64-locus-*`) and the Eastern Abyssal kit (`65-abyss-*`), from `settlements/locus/src` (2026-11-03), each with its notes and known issues. Both draw through Locus's fork of the Yuni engine, beside the Yuni kit's buildings. Locus reads them in place (its `locus-kit.html` and `abyss-kit.html` are their sheets), Mungo by name, Verge in `YKIT`. Read each `README.md` |
| `kits/yuni/` | the Yuni kit (from `settlements/yuni/src`, 2026-11-03): Yuni's Sahel-and-Gaudi buildings, poor to rich houses, the Emir's palace, the trades, the Order's civic buildings, park and library (`55`-`59c`, `ASSET` records through the frame `F`). They draw through the Yuni engine, which stays in each world that forked it (Yuni, Locus, Girder, Mav's Refuge: not a core module, MODULARITY-PLAN.md step 4b). Yuni reads it in place, Locus on its own frame (and through it Mungo and Verge's `YKIT`). Read `README.md` |
| `kits/pylon/` | the Pylon kit (culture `pylon`): Iziz's vassal arcology city round the ruined Monolith, post-Cataclysm buildings imitating the Ancients in white render and Iziz orange. Written on the Iziz Vernacular contract and built on its page (`settlements/iziz/build.py --kit`; the Vernacular stands beside it: the mixed street). Read `PLAN.md`; the contract shared with the Vernacular and `kits/talia` is `settlements/iziz/VASSAL-KITS.md` |
| `kits/qiblai/` | the Qiblai kit (culture `qiblai`, keys `qb_`): the Xanadu Sultanate's holy city of the Decree, Tibetan cubes with gilt crowns, a vassal kit of the Xanadu kit as Pylon is of the Vernacular. Built on Xanadu's page (`settlements/xanadu/build.py --kit`; the mixed street, its overlap audit in `verify.py --assert`). Q0-Q6 done; its city is `settlements/qiblai` (a target on Xanadu's page on core/city's `KCITY.squares`). Read `PLAN.md`, `README.md` |
| `kits/islanders/` | the Islanders kit (catalog culture `islander`): the Ring Sea Islanders in two styles, the West (rumah: horned saddle roofs on piles) and Kautoa (Sumba: spire roofs over thatch skirts), poor to rich houses, civic, trade, harbour and defence buildings, Kautoa's palace; a building for every Voth census trade in both sets, mines; scrap on the poor; forked from the Scyvoi engine (vendored). Verified: `build.py`, `verify.py --assert`. Read `API.md` |
| `kits/kimr/` | the Kimr kit (catalog culture `kimr`, 2026-11-11): the Labyrinth's people (LORE.md 6.24). So far the example house: a clan's pueblo on its rock, the room blocks `core/pueblo`'s (`KPUEBLO`), the rock, the round room under a glyptodont's shell, the bone-walled pen and the dress the kit's records, on `core/engine`. Its design sheet is `biomes/labyrinth/KIMR.md`. Verified: `build.py`, `verify.py --assert`. Read `README.md` |
| `kits/warden-cliff/` | the Warden cliff-town kit (2026-12-05; `openworld/SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md` section 3): the Warden Tribe, the Hall of Heroes' offshoot on the South Rim's risers. Seven pieces: the ochre-roofed eight-sided platform (everyday shingles, civic glazed tile; one or two roofs), the rock-cut chaitya portal and its hall, the alcove pueblo (`core/pueblo` rooms under an overhang), the cliff kiva (the Hall's `round_kiva` shape, `kits/kimr/src/45-km-kiva.js` read in place), the stilt gallery, the suspension bridge, the counterweight hoist. Verified: `build.py`, `verify.py --assert`. Read `PLAN.md`, `README.md` |
| `kits/beast-riders/` | the Beast Riders kit (catalog culture `beast-rider`): the mounts' buildings (raptor stable, great byre, rookery tower) as catalog ASSETs with the library's detail maps, beside Girder's and Mav's Refuge's buildings ported faithfully (their src read in place, their openings, glass and core/door doors; `verify.py --assert` matches each to its town); the catalog's inspector, hover and polygon tools. Verified: `build.py`, `verify.py --assert`. Read `README.md` |
| `kits/resources/` | the Resources kit: world content that belongs to no culture. So far the resource nodes (iron, copper, gold, tin, silver, rare earth, coal, sulfur, saltpeter, oil; three grades) that works draw on by the nearest-node rule (a mine; oil a derrick: Locus's pumpjack), the grade setting the yield. Runs on the Scyvoi engine read in place; building kits read its fragments in place. Verified: `build.py`, `verify.py --assert` |
| `kits/construction/` | the Construction kit (`KCONS`): a building site generic to every culture (the cleared plot, the bill's materials piled, the scaffold rising with the walls), drawn round a settlement's own kit piece, which core/city's `KCITY.constructMesh` (`core/city/54-city-host-construct.js`) reveals in build order (footing, frame before infill, roof last) without the kit's code changed. Read in place; the isle demo's empty lots use it. Read `README.md`, `API.md` |
| `kits/tents/` | the Tents kit: a generic tent set for camps and caravans of many peoples on `core/engine` (the Scyvoi tent toolkit read in place): 25 culture-neutral defs (`tn-<form>-<size>`), eleven dresses (Scyvoi, desert and ash nomads, Beast Riders, Iziz caravaners, Republican army, Xanadu silk, Islanders, post-apoc scrap, Eternians, generic), the role and the dress as placement options; interiors `kits/interiors/sets/tents.js`; `core/camp/50-camp-tents.js` maps (role, culture) to a tent and pitches a caravan halt. Verified: `build.py`, `verify.py --assert`, `tests/test-tents.js`. Read `README.md`, `API.md` |
| `kits/crops/` | the Crops kit: world content that belongs to no culture or biome. 123 crops (grain, pulse, tuber, nut, oil, vegetable, greens, mushroom, fruit, berry, spice, herb, sweetener, beverage, and fibre, dye, reagent and fuel) in 25 buckets, each a range on warmth, air pressure and aridity; the biome kits are zones on those axes, so a settlement calls `CROPS.forBiome`, `CROPS.at`, `CROPS.pick` or `CROPS.palette` for what its place could plausibly grow, irrigated or not, what a recipe's bucket may be, and which dyes and plaids it can make. Dark-grown fungus crops (alecap, pale fungi, the mat, glow mushroom) take a works, not a climate. Plain data and pure functions (`[G data]`); read the fragments in place. Verified: `build.py`, `tests/test-crops.js`, `verify.py --assert`. Read `PLAN.md`, `API.md` |
| `biomes/<name>/` | flora and fauna kits on the shared biome core |
| `openworld/<region>/` | a region of the scale model at 1:1, streamed, with the biome kits' flora: `isle-demo` (the Ring Sea isles; the first, `little-demo`, is retired to `archive/`). Its data comes from `tools/scale-model/extract_region.py` |
| `core/world/` | the open world's runtime (from `openworld/isle-demo/src/world`, 2026-11-09): `WORLD.H` (the scale model's land at 1:1), `ROADS`, the terrain, water, streamed flora and floor, camera and probe. Every `openworld/<region>` and every settlement placed on the map reads it in place. Sites from the map with settlements planned on its ground: `openworld/PLAN-SITES.md`. Read `core/world/README.md` |
| `openworld/outposts/` | the player's settlements (`KOUTPOST`, `[G data]`; "outpost" is the owner's shorthand for any settlement the player founds, camp to town): records with `ps-` ids, edited by an op log that is the player's save. NPC outposts and settlements stay apart (the scale model, `core/hamlet`, `core/camp`, `core/city`, `core/simulation`), reached only by `refs`. Biome kits offer candidate sites in `biomes/<kit>/outposts.json`, never drawn. Read `README.md`, `PLAN.md` |
| `core/coast/` | `KCOAST` (2026-11-11): natural coastlines for the open world. Per water body a seeded coast field (core/rand, core/mask's distance), a coast profile per stretch (sand, shingle, rock shelf, cliff, marsh: slope, geology, climate, exposure), sign-safe shaping of the land and the body's mask redrawn to match; the fields `coast`, `coastC`, `coast:<class>`. Bound to the world by `core/world/44c-world-coast.js`; the shore window's edge by the opt-in `core/water/farbed`. `[G data]`. Read `README.md`, `PLAN.md` |
| `core/materials/` | material fragments shared by the Ancients-lineage builds (`core/README.md`) |
| `core/terrain/` | carve patches (overhangs on a heightfield), opt-in by any build through `CORE_TERRAIN` in its `build.py` |
| `core/catalog/` | the catalog's engine (from `kits/catalog`, 2026-11-03): the furniture core, the page engine, the furniture kit, runtime, detail maps, the inspector. A build names its files as before and resolves each through `catalog.py` (`kcat.path`): an engine name to `core/catalog`, `krator-symbols.js` to `core/sockets/38-symbols.js`, a culture file to `kits/catalog`. Pages that load it at run time are served from the repo root |
| `core/engine/` | the building-kit engine (from `kits/scyvoi`, 2026-11-02): merged geometry by material key, `defBuilding` and its records, the sheet's scene, the host hand-over. Scyvoi, the nomads, Eternian, Islanders, Lizardmen, Yeti and Resources read it by path; a kit's own tables are its `31-alt-takes.js`. After changing it, rebuild those kits and run `python3 core/engine/fingerprint.py` (every page must read `same`). Zeijani and Noah's Regret still run forks of it |
| `core/furnish/` | the furniture placement pass (`KFURN`) Girder, Mav's Refuge, Locus, Highlands and Post-Apoc share; `fingerprint.py` proves a change moved no piece (`core/furnish/README.md`) |
| `core/charactermodels/` | a core module that is also a build of its own (`CORE_BUILDS` in the index tools): the characters every settlement's citizens are to be drawn from. The Cosmetic Lab (character editor, NPC crowds) and the Animation Lab (every clip on six bodies, with review marks): MakeHuman (MPFB2) bodies with morphing face, build and ancestry, library clothes, hair and beards that follow, skin and hair tint, and peoples (`data/peoples.json`) for drawing a culture's strangers; body mods any body can wear (a second pair of arms, flesh or cybernetic, on lower-arm joints every skeleton has; rib gills: `tools/mods.py`) and the Giants, the Dalab's and the Free Giants (`tools/giant.py`); Godot twin (`godot/krator/character/`, behind). Read `README.md`. Roadmap: its README, "A core module: where it goes next", and GODOT-PLAN.md Phase 5 |
| `core/city/` | the city builder and its infill (steps 6-12: civic, avenue lots, main streets, side streets, alleys, the infill of the blocks) as plain records, and their drawing. Voth's city plan (`settlements/voth`) and Verge's two levels (`settlements/verge`) are on it. **Every settlement should eventually be ported to it** (`core/city/README.md`, "Porting a settlement") |
| `core/hamlet/` | small settlements: resource villages (salt, mining, lumber, ranching) and fishing and farming villages, at most 500 people, placed with the resources they work (`KHAMLET.village`); fields from the biome kits' `gather` tag, timber from the trees' `harvest.wood`. Nomad camps are `core/camp`. Plain records (`[G data]`). Read `README.md`, `PLAN.md` |
| `core/camp/` | `KCAMP` (`PLAN.md`, owner's answers 2026-10-26; `README.md`): built so far the census and the ring/horseshoe pitch (`node core/camp/test-camp.js`) and the first camp, a Raptor band in the isle demo's east jungle (`openworld/isle-demo` 48k/88k, on the sim). Planned: the bands that move (nomad bands of 40-70 with their beasts, leaders' camps, the Beast Riders' bands and their seasonal homes, the flyers' canopy camps in trees) and the ventures (raids with balance caps, caravans as land `SIM.trade` carriers, expeditions, later armies); camp formations and pitch/strike as plain records; a world tick under the sim's levels; the record kinds go in `core/simulation/SCHEMA.md`. House names: `tools/names/izani.py` |
| `core/pueblo/` | `KPUEBLO` (2026-11-11, the owner: "we'll need it again for kimr"): pueblos as plain records (`[G data]`): room cells keyed by stable ids in blocks round plazas (shapes D, rect, U, L, line), storeys stepping back into terraces, doors onto terraces and roof hatches, ladders and a reach graph proving every room reachable, kivas, a stockade's ring, the census; the bar (a wall across a pass, gate and culvert passages under its rooms); each room's frame and its furniture as records (`KPUEBLO.furnish`); `KPUEBLO.register` into core/tags. Wildcat and Barricade (`kits/tungang`) draw it; the Kimr's pueblos next. Read `README.md`; test `node core/pueblo/test-pueblo.js` |
| `core/groundcover/` | `KGCOVER` (2026-11-29, HANDOFF-REBUILD.md B1): where grass grows inside a settlement, as data (`[G data]`): a cover grid of classes (open, yard, lawn, verge, orchard; bare; court, street, foot, floor, water never), from a core/city plan (`fromCity`: a lot split into footprint, front court or path and yard) or core/tags records (`fromTags`), every point of a grass cell clear of the denied shapes, exported for Godot; `KGCOVER.sward` binds it to core/biome's sward after the bake, `auditSward` is the verify check. Voth and Roketstad take it. Read `README.md`; test `node core/groundcover/test-gcover.js` |
| `core/hall/` | `KHALL` (2026-12-07; `core/modhouse/PLAN-GUILD-AND-MERCENARY-HALLS.md`, steps H0-H3 and the groundwork for H4): guild halls and mercenary halls (`[G data]`). A hall is a programme: the rooms and yards a guild needs by its trade and rank (lodge, hall, great hall, by the census of its masters) or a mercenary band by its tradition (`core/region/MERCENARIES-SCOPE.md`, `MC-01` to `MC-12`), each sized by a count, and the ten hiring bourses (`10`); set out as ranges round a yard or fitted into an Ancient shell (`20`: the Watch's police station, the Reliquary's laboratory, at Iziz's measures); every counted thing laid in its room and lit (`30`); a kit's halls are `KHALL.spec(def)` on `core/modhouse` (`40`: Xanadu `XHALL`, the Iziz Vernacular `IZHALL`, the Iron Republic `RHALL`; the two on the Vernacular's helpers share one drawer, `kits/iziz-vernacular/extra/87ha` `vnhDraw`); `50` is the town groundwork (halls by a census, as a city's kit pieces, a band's lodging, a board of notices), called by no page yet. Read `README.md`; tests `node core/hall/test-hall.js`, `test-hall-plan.js`, `test-hall-town.js` |
| `core/modhouse/` | `KMODHOUSE` (2026-12-05, the owner's ruling): the modular-house record engine every kit's ordinary houses share. A house is a frame cut into slots, a style, one part per slot, rules as plain functions, an edit as a delta by slot id, and the interior as a kits/interiors item from the record. A kit writes its spec with `KMODHOUSE.create(spec)` (Xanadu's `kits/xanadu/extra/88p` is the worked example; Qiblai, Yuni, the Fellgangs, the Lizardmen and Dalab are planned). Modular houses mix with each kit's fixed houses (`[G data]`). Read `README.md`; test `node core/modhouse/test-modhouse.js` |
| `core/quest/` | `KQUEST` (2026-12-14): quest hooks as records (`[G data]`): a premise a place offers the player, its giver and steps on the site's plan ids, needs and rewards; `hooks/<site>.json` is the one place hooks are tracked (Pinnacle Rock first); Godot reads them with `KQuestHooks` (`godot/krator/quest/`). Read `README.md`; test `node core/quest/test-quest.js` |
| `godot/` | **Krator itself**: the Godot 4.7.2 project, where new work goes (`godot/CLAUDE.md` has its rules): native scenes and simulation, importers for each export, shaders, `data/` exports made by `godot/tools/export_spike.py` (`godot/README.md`) |
| `gallery/` | the shareable gallery page and the script that publishes it |
| `host/` | the LAN site server: the gallery (`host/README.md`). The Menagerie is its own private repository (`JAT117/WorldMenagerie`, separated 2026-12-23) with its own server; nothing of it is served here. Core never references it: `tools/check_insulation.py` |
| `archive/` | old scratch and exported snippets. Do not build from it |
| `painting-to-3d-world.skill` | procedural 3D world, biome, settlement, open-world & sim design skill (`5b`–`5ad`), unpacked at `.claude/skills/painting-to-3d-world/SKILL.md` (mirrored in `.agents/skills/` and `.codex/skills/`). Read before starting a new build or large expansion |
| `.claude/skills/character-modeling/` | workflow and bug-prevention runbook for characters, procedural garments, RGB layer audits, sculpted 3D `plate_forge.py` armor & spherical helmets (`references/garments-and-armor.md`), procedural/Meshy arms, shields, tassels & Godot-native 1K PBR character kits (`references/arms-props-and-godot-native.md`), rig/animation/IK pitfalls (`references/pitfalls.md`), and setup (`core/charactermodels/CLAUDE.md` holds always-on guardrails). `character-modeling.skill` is the same, zipped |
| `.claude/skills/krator-props-and-furniture/` | design bar, coordinate contracts, pan-cultural `Socket_*` trade cargo (`godot/data/props/trade/`), animated multi-node hero stations, and Waves A–D zero-orphan runtime wiring (`references/pitfalls-and-wiring.md`) for `kits/catalog/`, `kits/interiors/`, and Godot world props (`kits/catalog/CLAUDE.md` holds always-on guardrails) |
| `.claude/skills/godot-worldbuilding/` | workflow and 20-pitfall reference (`references/pitfalls.md`) for Godot 4.7.2 hybrid settlements, embodied sims/vehicles, kit/vehicle/biome porting (`tools/kit_pack.py`, `tools/vehicles_pack.py`), Longsong-grade PBR interiors, canonical Krator script signage, volumetric/snapped-sector/battered geometry, and telescopic sky shaders (`godot/CLAUDE.md` holds always-on `godot/` guardrails) |
| `.claude/skills/grand-interiors/` | building a large walkable interior in Godot at the Sanctum's level (an arcology, a monastery, a palace): the plan audited as data first, one light idea a room, the mason's kit, residents on the sim, floors flooded by physics tests, the building drawing its own sections, a fresh agent's critique, the light recipes and the pitfalls met. The worked examples are `godot/sanctum/` and, on the Sanctum's host by seams and with nothing copied, `godot/black_ninth/` (the Black Ninth's monastery and fortress: 19 zones, traps, a week of raids and visitors); each has its `README.md`, `PLAN.md`, `NOTES.md` |
| `.claude/skills/sim-integration/` | bringing a Godot town's sim to Skywatch's rules: the Skywatch-rules audit test, goods in drawn containers with recorded holdings, a carrier for every move, KMoney accounts, the governor, spoilage, the trade screen, tracing the economy bounded stores expose; each town's parity and the module APIs (`references/modules-and-towns.md`), the traps met on Longsong and Esper (`references/pitfalls.md`) |

## Keep token use down

These files are big and generated. **Do not open or grep them:**
`dist/`, `voth.html`, `yuni*.html`, `.syntax*.js`, `.origin.html`,
`three.min.js`, `*.zip`, `shots/`, `archive/`, `host/site/`, `host/menagerie/`,
`godot/data/` (the spike's exports; `.ignore` keeps it out of searches).
Pass `--glob '!**/dist/**'` (or search a `src/` folder) when using Grep.

- **Edit only in `src/` and `targets/`.** The HTML is rebuilt from them.
- **Start at the build's `INDEX.md`,** which lists each fragment, its sections and
  size. Then read the build's `README.md`, `API.md` and `KNOWN_ISSUES.md` as needed.
- **Never read a fragment over ~30 KB whole.** Find the section with
  `grep -n '^/\* ====' <file>`, then read that range with an offset and limit.
- **Change code with targeted edits.** Do not regenerate a fragment to change part of it.
- **Take one screenshot per meaningful change,** not one per tweak.

## Textures (the material library)

`core/materials/library/` and `core/materials/patterns/` hold the shared texture sets (`albedo.jpg`, `normal.jpg`, `roughness.png`, `meta.json`,
about 3 MB each); `core/materials/PLAN.md` says what each is, and `core/materials/demo/` builds the page that shows them. The images are
binary, so searches skip them. **Open an image only when the task is graphics or performance** (judging a surface, a render run, a texture budget),
and then open the few you need, not a folder. Never read every `meta.json`; read `PLAN.md` first.

**A build adopts the library** through `<build>/materials.json` and `python3 tools/textures/pack.py <build>`, which writes
`<build>/tex/` (commit it); the code is `core/materials/record/` (`KMAT`, `TEX`). Girder is the worked example.

**The images are in Git LFS** (`core/materials/**/*.png` and `*.jpg`, about 570 MB). A clone for non-graphics work can skip them:
`GIT_LFS_SKIP_SMUDGE=1 git clone <url>` leaves small pointer files, and `git lfs pull --include="core/materials/library/<set>/*"` fetches only the sets a task needs.
**A session worktree the app creates is fully smudged** (about 18.6 GB). Re-point it in place: delete its smudged LFS files and check
them out again as pointers (about 3 GB; `HANDOFF-SESSION-ARCHITECTURE.md` section 9 has the commands), then `git lfs pull --include`
only what the task needs.
History was cleaned on 2026-10-05 (old built pages, screenshots and past image versions were dropped); the pre-cleanup history lives in the
owner's `krator-before-cleanup.bundle` and in the other branches on the remote, which were left on the old history.

**If a surface has no good texture, ask the owner to find one or generate one.** Name the gap and, for a generated image, give the prompt
(`core/materials/PLAN.md`, "Prompts for generated sources" has the template and per-culture rows). Do not paper over a missing texture with a
procedural stand-in without saying so.

**`core/materials/PROMPTS-NEEDED.md` is the one list of what is owed:** every texture still to source or generate, with its
paste-ready prompt; add a new gap there, and delete its entry when the set is delivered.

## Edit requests from the browser

The owner can Alt+click a spot in any world served by `python3 tools/edits/serve.py` and leave a note.
"Apply the pending edits" means: `python3 tools/edits/pending.py`, make each change in `src/`, rebuild, verify,
then `pending.py --done <id>`. See `tools/edits/README.md`.

## Build and verify

```
cd settlements/<name> && python3 build.py            # or kits/ancients, biomes/<kit>
python3 verify.py <built html> --assert ...           # see that build's README
```

Every build is deterministic. After a refactor, rebuild and run
`python3 tools/port_baseline.py`: it compares every built page with `PORT-BASELINE.json`.
Identical hashes prove nothing changed.

**The Godot port.** `GODOT-PLAN.md` is the plan. Each build's `PORT.md` tags its fragments
(`tools/audit_port.py` writes it; keep its Tag and Note cells current when you split or move a
fragment). `build.py` runs `tools/check_port.py` first: a fragment tagged `[G data]` must not touch
the browser. New browser-side code goes in the host fragments, not in data or builder fragments.

## Publishing

Godot is the canonical version of Krator (owner, 2026-12-07): do not update or republish the Krator Worlds
gallery any more, and do not ask whether to. The HTML builds are still rebuilt and checked as the rules above say.
The local copy that `host/` serves on port 8001 is separate: the owner keeps it running as a reference while the port goes on (2026-12-24).

## Shared and vendored code

- `core/materials/` holds one copy of the material fragments the Ancients-lineage
  builds share. Those builds' `build.py` read them from there. Edit them there,
  and rebuild every build that lists them.
- `core/furnish/` is one shared copy too: after changing it, run `node core/furnish/test-furnish.js`, rebuild the five
  builds that take it, and `python3 core/furnish/fingerprint.py` (every page must read `same`).
- `core/city/` is one shared copy too: a build lists its fragments by path (`settlements/voth/build.py` and
  `settlements/verge/build.py` `CITY_JS`). After changing it, rebuild and verify every build that takes it (Voth:
  `verify.py dist/voth-city.html --assert`; Verge: `verify.py dist/verge.html --assert`) and run `node core/city/test-city.js`.
- `core/terrain/36-core-carve.js` is one shared copy too: a build lists it in `CORE_TERRAIN`.
  Edit it there, run `node core/terrain/test-carve.js`, and rebuild every build that lists it.
- Other shared fragments are **vendored**: each build keeps its own copy, and
  `python3 build.py --vendor-check` reports drift from the upstream. Some drift is
  deliberate and recorded in that build's `KNOWN_ISSUES.md`. Fix upstream, then
  re-vendor. Do not silently re-sync a drifted file.
