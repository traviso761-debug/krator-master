# Lessons from the "Yuni homestead modular building set" project, round 2 (2026-12-11 to 12-15)

The owner's project ran about forty cloud threads in a week, one branch each, merged by an integration thread
(PR 52, PRs 30 to 51, merged 2026-12-14; later PRs 53 to 58). They built the modular kits' Godot route (PRs 33, 34), the
guild halls in Godot (32), the Jimjam and Islanders modular kits (30), sixteen bandit and pirate camp kits on one shared
outlaw HQ (35 to 51), seven guarded and extraplanar Ancient ruins and their props (47, 48, 56), the Godot weather toggle
(53), the Twins relief (55) and the Yuni site plans (57). This file collects what those threads wrote down as tips,
pitfalls and bugs, so the next session reads it once instead of finding each again.

Round 1 (the five frontier kits, 2026-12-09 to 12-10) is in `HANDOFF-FRONTIER-KITS.md`; read that too. Nothing here
repeats it except where round 2 hit the same thing again (marked "again"): those are the candidates for a check
(`.claude/skills/painting-to-3d-world/SKILL.md`, "How this skill grows").

## 1. The cloud container

- **Python Playwright is not installed.** `pip install playwright` (one thread pinned `==1.63.0`), then run a verify with
  `PLAYWRIGHT_BROWSERS_PATH=/opt/pw-browsers KRATOR_CHROME=/opt/pw-browsers/chromium-1243/chrome-linux64/chrome`. A
  standalone script (not the harness) passes `executable_path` itself. Never `playwright install`. (Again: every thread.)
- **Rendering a page or an SVG to PNG**: `page.set_content(...)` with the executable path above; a `file://` screenshot hung.
- **Godot 4.7.2 runs in the container.** Download `Godot_v4.7.2-stable_linux.x86_64.zip` from the
  `godotengine/godot-builds` GitHub releases (the proxy allows it) to `/tmp`, run `godot --headless --path godot --import`
  once (a few minutes to ten), then `--headless -s res://tests/<x>_test.gd`. Screenshots:
  `VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json xvfb-run godot --rendering-driver vulkan ...` (forward_plus on lavapipe), or
  `--rendering-driver opengl3` under xvfb. A region station takes 5 to 10 minutes on lavapipe. The region host's flag is
  `--shot_batch` (underscore); the testbed's is `--shot-batch=jobs.json`.
- **No GPU lane, no cloud lane was on.** Every verify ran on SwiftShader with `KRATOR_GL` unset; say so in the PR, and
  leave the GPU-lane pass to the owner's machine. (Again.)
- **LFS pointers.** Pull what a build reads before it runs: `python3 tools/lfs_needs.py <build> --pull`, and the library
  sets a Godot render needs, or materials fall back silently. `git checkout` of a rebuilt page leaves a pointer: run
  `git lfs pull --include="<dir>/dist/*"` after it. The Greater Xanadu ground bake is git-ignored, so Xanadu weather was
  never rendered here.
- **Environmental failures that are not yours**: Godot `creature_fight_test` (no fauna glbs, then a null crash and a hang);
  every lizardmen town's `life-records` (kits/fauna LFS); `tg-box` on the tungang page; one `core/hamlet/test-hamlet.js`
  check (godshearth/opalvalley harvest tags); 8 node tests on a fresh checkout (core/audio x2, biome fungoid, hamlet x2,
  roomlight-host, materials class, m234). Prove a red is `main`'s before chasing it (smudge `main`'s page and run its verify).
- **Meshy and the owner's `.glb` packs** (kit_pack `--export-glb`, gitignored) run on the owner's machine, not here.

## 2. Build rules the threads tripped on

- `tools/build.py <path>` takes a path (`kits/lizardmen`, not `lizardmen`); `tools/build.py kits/ancients <target>`
  rebuilds every Ancients target, so list the pages you expect to change and diff `git diff --name-only`.
- **kits/ancients**: a new generated bundle goes in `SEALED`, a generative target fragment with no `rng()` in
  `DETERMINISTIC`, and every builder opens with a literal `reseed(N)`. `RE_SEED` in other builds wants a literal `seed:NNNN`
  or a non-literal expression.
- **View names**: no colon, no apostrophe, no comma (a sheet's view name is the asset name alone when `variants:1`, else
  `"<name> · variant A"`). Close-up: `verify.py --views "<def name> · variant A" --out <dir>`.
- **Tag vocabulary is closed**: no `ruin`, `defense`, `commercial`, `store`, `outlaw` type, no `faction` key. A new
  culture is pushed into `KTAGS` by a kit fragment until the all-builds rebuild.
- **Interior keys**: no `#` (breaks asbuilt sheet paths). Interiors kind `clinic` has no catalog pieces in the desert
  cultures (a ward is `dormitory`); `hall` and `audience` look empty or throne rooms (a mess hall is `tavern`); big rooms go
  sparse past 60 m2; pick kinds by how many pieces they get (guard 6, study 7).
- **asbuilt**: `--accept` rewrites `budgets.json` whole, so add your page's block by hand (under `"pages"`); `--png-only`
  needs an absolute `--out`; a static page needs the adapter header `asbuilt-root: repo`; drifts and buried geometry count
  as height, so keep them above ground; hangings across a doorway block the door probe.
- **Generated indexes**: `make_index.py`, `core/PORT.md` and `docs/CORE-API-INDEX.md` regenerated in an LFS-pointer
  checkout pull in unrelated drift: add your one row by hand. New fragments still need `tools/audit_port.py <dir>`.
- **check_assembly**: a new page with a known clash needs its `CLASH FIX` line in `check_assembly_baseline`.
- **Reach before you touch shared files** (`tools/reach.py`): `kits/tents` reads every top-level `core/camp` fragment
  (rebuild and verify tents with any `core/camp` change; subfolders such as `core/camp/outlaws/` are opt-in); a catalog
  culture file reaches about 700 pages and `77-sim-6-outlaws.js` 28 builds, so those ride the all-builds rebuild (stage
  the file, note it in `TODO.md`); `kits/islanders/src` reaches 8 builds; `kits/lizardmen/src` the six town pages; the
  tongues page 19, `core/names` 22, `peoples.json` 102. Building any islanders page rewrites `dist/islanders.tex.*` and
  `build-inputs.json`: check them out after.
- **Two branches numbering the same thing** (again): PROMPTS-NEEDED sections (101 was claimed three times), `core/hamlet/ext`
  prefixes, `core/camp/outlaws/5x` files. List `main` and the open branches first.

## 3. Kits on core/modhouse and the camp core

- **Wrap, don't edit, the host kit.** LRMOD and BWMOD wrap HLFR_MOD; GEMOD composes on YFMOD; BKCMOD wraps JJMOD; the
  Black Ninth's tower patches `XORDER.get` only on its own page; the hollow tower is an opt-in fragment. This keeps reach at
  the new page alone.
- **A Vernacular hollow page plans under two prefixes.** `69e vnIxStructure` plans as `local.` but `95i` furnishes a plan
  made under `iziz.<def>.<job>.`; the interiors planner seeds from the id, so stairs differ and furniture lands in
  stairwells. Set `VHOLLOW.plans[key]` with 95i's prefix before `vnIxStructure`; put the frame and the geometry in the key.
- **Plans cached at the origin, furnished where placed**: the planner's cuts flip with float noise in world coordinates.
  Draw round the placed plan (`xtLocalPlan`).
- **Stairs need a wall both storeys share** (again: the Iziz tower in round 1, the Black Ninth's battered tower here; use
  `levelPoly` from the top storey's back and west lines). An upper sill exactly at the lower body's top lands on the wrong
  body (+2 cm).
- **HLFR_MOD can give a soddy whose 3 m bedroom has a door at each end**: nothing can bed it. Skip such houses (`cramped()`).
- **Fallback colours multiply bound maps** (again): set a bound KMAT family's colour to white; felt, reed and iron with dark
  tints render near black; library verdigris is metal 0.25 and mirrors the sky white (Eternian roofs went to green glazed
  tile); `metal.ancient` reads as tiles at small scale and `.macro` as brick.
- **Opening rules** (again): `open:true` doors are voids; ieHouse front posts are evenly spaced, so a door must miss the
  middle post; yard props need `svNoWalk`.
- **Coplanar slabs** at y 0 and 0.004 z-fight in the Yonni audit: raise slabs to 0.011.
- **KCAMP.outlawHQ** (`core/camp/52`, contract `core/camp/PLAN-OUTLAW-HQ.md`) took five opt-in amendments from five branches
  (`o.absent`, `o.castes`, `o.vault`, `o.water`, `o.grain`, `o.areas`, `o.herd`): merge takes the union. Its tricks: run it
  twice, the second pass with bays sized to each slot's need, so smallest-fit lands every slot; water counts on the store's
  floor (a 180-day store overflows at 150 people); overflow yards need a site point outside the shell.
- **KCAMP.outlawCamp needs hiding ground**: on a flat page it finds no site; in-world it needs a coarse grid (50) and
  march (8) or it takes 10 to 20 s. **KCAMP.pirateCove**: a slot's length is area / strand width, so pass `o.areas` as
  (depth + path) x width; berths must be within 4 m of water (KCOAST cliffs much of the isle shore).
- **Sheet globals collide**: use a kit-unique name (`_ffSheet`; `_fgSheet` was overwritten). Sheet def options leak into
  piece options: pass a clean object.
- **Black voids** (again, the owner's rule): grates, jar stacks, real leaves; the verify's dark-void count should read 0.

## 4. Godot

- **Modular kits draw natively through captured packs.** `tools/modhouse/kit_capture.js` runs a kit's real def through its
  `kit_pack.py` sealed bundle in node, hooks `core/engine` emit before the merge, and writes `godot/data/modhouse/<kit>.json.gz`
  (rows in `tools/modhouse/captured.json`). Every allowed edit is precomputed as a delta; two edits deleting the same shape
  clash, so a kit whose pairs all clash (Jimjam) takes single edits. A memoised drawer needs a `captured.json` patch.
  Wrapping kits (LRMOD/BWMOD) need an adapter; fixed-piece kits go by kit_pack `.glb`. `kmod_kits_test` needs two or more
  kits on its command line. Textures are not captured (flat looks). Compare at 1 cm (float drift).
- **GDScript and JSON**: `JSON.stringify` sorts keys unless told not to (pass `sort_keys` false to match JS); `str(60.0)` is
  `"60.0"`. `commit.py` refuses a file with a BOM.
- **The Ancient ruin props**: the owner judged the catalog blockouts "low effort" and chose textured Godot models instead
  (`godot/tools/build_ancient_ruins_props.py`, needs `pip install manifold3d xatlas build123d`). For hero props, start in
  Godot with real materials, not boxes on a sheet.
- **One height source.** The Twins read flat because the scale model is 2 km a sample and the ground shader took its
  normals from that raster. The relief layer goes into `coast.shaped_height_at`, flora and grass snapshots carry it, the
  shaders read it through one include, and routes, stops, sites and camps are kept at zero relief. Raise the snowline with
  the relief, or everything turns white.
- **Setpieces on relief** seat on a 5x5 footprint and a plinth (single-point seating floated the Kolli slabs).
- **Weather**: a station's climate comes from its Koppen code, then the kits/crops axes, then the biome note, then words
  (93 of 396 stations fell to words: give them codes). Opt-in: the testbed starts off.

## 5. Working with the owner

- Scope threads deliver a Claude Doc with numbered open questions, each with a default; "agree with defaults" or "good"
  takes them all, and the thread says which reading it took. "Commence build" then runs the plan's steps in order.
- The owner corrects names and lore in one line ("Yonni", not Yuni; "Broadknuckle"); put the correction in the plan and
  memory at once, and re-read a scope row before reusing a pin (the Twins Wardenry pin was dropped by the owner).
- Close-up shots per piece, cropped off the UI panel, go to the project files; the owner reviews from them.
- Godot is canonical. Browser pages are still rebuilt and verified, but new features (weather, relief, props) go to Godot.

## 6. Still open (bugs and gaps, not fixed by the threads)

- Floating pieces after the merge: Sea-Rovers cove buildings, a Goldclaws seat, some guild-hall pieces.
- `kits/marr` build records list `settlements/marr` outputs (round 1; still a tooling gap).
- Edits that draw nothing in many kits (Dilihan windows, Zeijani lintels), found by the capture.
- Textures owed: dry-stone walling and red raddle (PROMPTS-NEEDED 101/104), Stalker plate, bear-grass thatch, sod blocks,
  diatomite, cardon ribs, vitrified earth.
- GPU-lane verify of every page built here; Godot packs for Dust-Devils, fell-fires, Goldclaws, lake pirates.

## 7. Skill updates made or proposed

- This branch: `.claude/skills/painting-to-3d-world` (and its `.agents`/`.codex` mirrors) gains story rows 5ah and 5ai
  (`references/stories-rounds.md`) and three short rules; `.claude/skills/godot-worldbuilding` gains the cloud-container
  line in its verification loop.
- The owner's account skills (proposed on a review card in the project thread): `painting-to-3d-world` (the general
  lessons: modular kits, no void openings, one roof per row, shared-wall stairs, parallel-thread numbering), and
  `character-modeling` (the kit moved from `kits/characters` to `core/charactermodels`; Godot 4.7.2; the Godot-native
  hero pattern), plus a new Krator cloud-session skill.
