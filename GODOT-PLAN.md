# Krator to Godot: the audit and the port plan

> **2026-12-15, owner: HTML pages are retired; Godot is the only target.** Godot-only methods (shaders, addons,
> GDScript generators) are allowed and preferred. The "three.js generates and previews" split below is superseded:
> new generators may be written in Godot directly, with no HTML twin. Existing pages and builds stay until the owner
> rules on winding them down. Same note at the top of `CLAUDE.md`.
>
> **2026-11-29 Owner Direction Update (Post-All-Builds Rebuild):**
> 1. **Final HTML Refresh -> Packaged Godot `.exe` Viewing Host:** The Stage 8 all-builds rebuild refreshes all `.html` pages one final time for porting fidelity; standalone `.html` viewers are then phased out in favor of a **single packaged Godot `.exe` viewing host** for all builds.
> 2. **Great Godot Biome Port + Kit Refresh (`>= Oidong / High Rift` Bar):** Immediately post-rebuild, port **all biomes** to native Godot 4.7.2 using Forward+ graphical headroom to the fullest — denser canopies, thicker 3D foliage (no stick plants), **all plant growth stages**, open-world cut deployment scaffolding, and an **automated check guaranteeing 100% of biome features (travertines, prismatic springs, etc.) appear on the open-world map** — alongside refreshing previously ported building & vehicle/object kits *(character models/props stay with the character/props session)*.
> 3. **Settlements Port With Open-World Slices -> One Grand Sim:** Standalone settlements are not ported ahead of their region unless already Godot-native or on an open-world cut. Extend **`Oidong / High Rift` -> `Xanadu`** (ported + live sim & economy) -> **`Catch / Bowl`** -> **`West Rift`**, annealing parallel mechanics testbeds (e.g. **`Jimjam` & environs**) as borders meet into **one unified Grand Simulation covering the entire map**. See `HANDOFF-REBUILD.md` (top section) and `TODO.md`.

The direction was first set in October 2026 (`biomes/WORLD.md`): three.js generates and previews, Godot runs the open
world. Since 2026-12-15 Godot does both, as the note above says. This file is the repo-wide plan for getting there. It says how to audit every module, which parts are
browser-native and get quarantined or retired, which parts cross over as data, and in what order. The per-module
contracts already written stay the authority for their modules: `biomes/GODOT.md` (flora), `core/atmos/GODOT.md`
(the air), `settlements/yuni/GAME_EXPORT.md` (buildings, doors, interiors). `TODO.md` tags each feature idea
with the same four tags this plan uses, and its first section, **"Port: next"**, is the one ordered list of port
work across this plan and the module plans (`biomes/WORLD.md`, `core/materials/PLAN.md`,
`core/simulation/PLAN.md`, `settlements/ys/GODOT.md`). When an item here moves, that list moves with it.

Survey numbers below were taken on 2026-10-02 from `src/`, `targets/` and `core/` (not `dist/`, `host/`,
`archive/`).

## 1. Where things stand

What already crosses over, or is scaffolded to:

| Module | State | Exporter / contract |
|---|---|---|
| `core/biome/` (flora, fauna) | engine-neutral placement on Float32 stores; a shader hook per material kind | `BIO.export()` writes items, buckets, materials, textures (PNG) as `krator-biome` JSON. `biomes/GODOT.md` maps items to MultiMesh, buckets to ArrayMesh |
| `core/atmos/` | presets are data, particles are stateless, time comes from one clock | `ATMOS.export()`: uniforms become global shader parameters, fx records become nodes. `core/atmos/GODOT.md` has the shader translation table |
| `kits/interiors/` core (`src/10-49`) | no THREE, no DOM, runs in node | the room graph, walls, openings and the furniture grid are plain objects |
| `settlements/yuni` fixtures | buildings, doors, windows, lights, interiors as tagged records with stable ids | `KRATOR_EXPORT.building()`, `.fixtures()`; glTF extras carry tags, `-col` names carry collision |
| `kits/catalog/` | 1503 furniture pieces as SPEC entries: family string plus colour, tags, size, anchor, role, `job` (`FURN_JOBS`) | no exporter yet; the entry shape is the data |
| Catalog furniture placements | six builds place every piece of furniture as a record `{key, variant, seed, local and world transform, building, room, setting}`: Highlands (`89y-hl-furnish.js`), Locus (`66-locus-furnish.js`), Girder and Mav's Refuge (`53-furnish.js`), Post-Apoc (`91f-furnish.js`), the catalog's buildings (`F.furn`) | no exporter yet; since 2026-10-05 one placement pass, `core/furnish/` (`KFURN`), with ids, room and job on every record; each build keeps a draw adapter |
| `core/sockets/` | a building declares sockets, a culture pack fills them | data side is the socket list; the packs draw with 2D canvas |
| `core/terrain/36-core-carve.js` | floor and blocker lists as the carve builds | node test exists; no exporter |
| `core/lod/` | runtime LOD over a finished scene | Godot-native; nothing to port |
| `core/rand/` (2026-10-02) | one stream (the lineages' mulberry32, proven equal), an integer hash and noise; golden vectors; node test; GDScript twin `krand.gd`, its arithmetic proven by a Python transliteration, passing in Godot 4.5 headless since 2026-10-05 (`godot/tests/rand/`) | Ys's city takes it for its placement pass |
| `core/clock/` (2026-10-02) | the world clock (Phase 1's contract); node test | Iziz's city runs on it; becomes `WorldClock.gd` |
| `core/simulation/` | `SIM` (Phase 1 built 2026-10-05: nine fragments, `test-sim.js`; Mungo and Shade run on it), plans in `ROADMAP.md`, `PLAN.md`, `SCHEMA.md` | `SIM.export()` (`krator-sim`); Verge keeps its own `SIM` with a Godot twin (`ROADMAP.md`, stage 5) |
| `settlements/ys` (the Hykkousoi capital; phases 0–2 built, the city not yet placed) | the layout, the land–sea lattice, the NAV grids and the ground stamps are records and Float32 grids with no three.js in them; every placed thing leaves a record (volumes, doors, windows, lights, rooms, spots, furniture) | no exporter yet. `settlements/ys/GODOT.md` reads the build against this plan: it takes `core/rand` and the terrain bake before its city pass, writes sim data instead of a life layer, and exports on the `KRATOR_EXPORT` shape |

**Field report (Travis, 2026-10-02).** A friend of Travis's imported the Voth city kit models into Godot. That
proves three.js geometry from these builds reaches Godot as meshes. It says nothing yet about materials, tags,
instancing, terrain, the atmosphere or the life layer, and the route he used is not in this repo (no build here has
a glTF exporter). Ask him for the route and the files: if it is three.js's `GLTFExporter` over the scene, it is the
cheapest mesh path Phase 4's converter could take, and the spike (Phase 7) should try it beside the JSON route.

What does not cross over today, by size:

| Hot spot | Measure | What it means |
|---|---|---|
| Host shells copied per build | `camera.js` in 16 builds, `sky.js` in 11, `probe.js` in 15, `stats.js` in 10, the `host-*` set in 10 biome kits | the browser-native code is not in one place; it is vendored into every build and drifts |
| Terrain field | 39 definitions of `terrainH` | every world's ground is a closure in JS, not a heightmap plus a rule |
| Random and noise | 26 definitions of the PRNG and noise family (`fbm`, `vnoise`, `h3`, `mulberry32`...) | a Godot generator cannot reproduce a placement unless it has the same bit-exact generator |
| Canvas-painted textures | about 700 `canvasTex` calls across builds; 86 in `kits/ancients` alone | 2D canvas is browser-only; each painter is code, not a texture definition |
| Shader hooks | `onBeforeCompile`, `ShaderMaterial` and GLSL in every build (65 in Voth, 63 in Yuni and Girder) | each is a hand rewrite into `.gdshader` |
| The life layer | Voth `78a..79c`, about 500 KB; Girder, Locus, Mav's Refuge, Yuni have their own | agents, nav grids and collision are written against THREE meshes and `Raycaster` (137 uses in Voth) |
| Materials | three incompatible vocabularies: `MAT` (Ancients lineage), `PAL`/`FAMMAT` (Voth, Yuni, Locus, Girder, Mav's), catalog family strings | no single material table to export |
| Three.js r128 | pinned in every page head | the API surface the port rewrites is fixed, which helps |
| Placement masks on canvas | Iziz (`85-city-paint.js`), Dalab (`85-city-paint.js`), Erewhon (`85-er-paint.js`) and Roketstad (`85-rk-paint.js`) paint roads and footprints into 2D canvases and read them back with `getImageData`; `canBuild` is a pixel threshold | where a city's buildings stand depends on how the browser anti-aliases a stroke. Godot cannot reproduce it, and GPU and CPU canvases already disagreed (Dalab placed 875 or 882) |

## 2. The four tags

Every fragment, and every top-level function inside a big fragment, gets exactly one of the tags `TODO.md` already
uses. The audit is the act of assigning them.

| Tag | Meaning | What happens to it |
|---|---|---|
| **[G data]** | an algorithm or data that is the same in any engine: layouts, placement rules, PRNG, noise, terrain fields, tags, schedules, nav grids, presets, the catalog entries | the valuable part. Keep it pure, give it a node test, export it, port the algorithm to GDScript where Godot must regenerate it (flora per tile), else ship the data |
| **[G shader]** | a shader trick | rewrite once into a shared `.gdshader` or `.gdshaderinc`; keep the three.js copy for preview |
| **[G native]** | Godot has it built in: LOD, frustum culling, fog, lights, day/night, picking, pointer lock, collision from meshes | keep for the three.js preview; port nothing; do not improve it further in three.js |
| **[web]** | browser or three.js only: DOM, canvas 2D, `requestAnimationFrame`, the camera, the inspector, the polygon tool, the probe, the error panel, verify harnesses | quarantine into one shared host shell (`core/host/`), so no build's own `src/` contains any. Retire whatever the shell makes redundant |

A fifth working label, **[draw]**, marks a three.js geometry builder (the `build*()` functions, `kdef()`, the
`mk*` kit). It is not a port target as code. Its *output* crosses over through the exporter as meshes. It is
listed so the audit can tell "builder" from "host" and from "data" inside one fragment. A builder is only a
problem when it does the data work too (decides *where* things go, or what they are), and the audit's main
finding per build will be the list of builders that need splitting into a data pass plus a draw pass.

## 3. The audit

### 3.1 The tool

`tools/audit_port.py`, run from the repo root like `tools/make_index.py`. For every build and `core/` module it:

1. Scans each fragment for API families and counts them: `THREE.`, canvas 2D (`getContext('2d')`,
   `canvasTex`, `CanvasTexture`), DOM (`document.`, `innerHTML`, `.style.`, `getElementById`), events
   (`addEventListener`, pointer lock), the frame loop (`requestAnimationFrame`, `performance.now`), shader
   hooks (`onBeforeCompile`, `ShaderMaterial`, `gl_FragColor`, `#include <`), `InstancedMesh`, `Raycaster`,
   storage and network (none today; the scan keeps them so it stays zero).
2. Assigns a provisional tag from the counts and the filename family (`camera`, `sky`, `probe`, `inspect`,
   `polytool`, `sheetui`, `stats`, `host-*` are [web]; `kit`, `kitdefs`, `*-mat`, `texture` are [draw] or
   [G shader]; `layout`, `registry`, `life*`, `nav`, `palette`, `presets`, `terrain` are candidates for
   [G data]).
3. Reads an override file per build, `PORT.md`, where a person confirms or corrects the tag per fragment and
   lists the functions to split. The tool rewrites the table in `PORT.md` and leaves the notes.
4. Writes `PORT-INDEX.md` at the root: one row per build with KB by tag, the drift score of its host shell
   against `core/host/`, and what it still lacks (no exporter, no tags, no node test).

The first survey (section 1) is the hand-run version of step 1. Step 2 is cheap and will be mostly right:
the browser-native code is concentrated. The top of the DOM-density list is nothing but `92-camera.js`,
`80-camera.js`, `90-host-camera.js`, `21-sky.js`, `93-polytool.js`, `89-sheetui.js`, `86-inspect.js`,
`83-walk.js` and `92-hover.js`.

One blind spot in the counts: a build whose geometry goes through its own kit hides `THREE.` from them. Ys's
builders draw through `hykPut`, `hykLathe` and `hykTube` and come out [G data] (five fragments, 100 KB, on its first
run); the same will hold for any build with a shell kit of its own. The hand pass over such a build comes first, not
last, and `PORT.md` carries the corrected tags.

### 3.2 What the audit answers per build

- Which fragments are host shell, and how far they have drifted from the others' copies.
- Which builders decide placement or identity inside the draw code (the split list).
- Which globals the build's data depends on that are not in `core/` (its own PRNG, noise, `terrainH`,
  palette, registry).
- What the build registers for the inspector (name, class, tags) and whether that registry is complete:
  the inspector's registry is the tag source for the export.
- Whether the build has an exporter, a probe (`window._api`, 41 builds do) and `verify.py --assert`
  invariants that can double as the port's golden test.
- Which textures its materials need, by painter: `h3`/`vnoise`/`fbm` only (shader-expressible), `rng()`
  (seeded; bake to PNG), image-like painters (bake to PNG).

### 3.3 Order of audit

Audit in the order the port will consume them, so each audit feeds a phase that starts right away:

1. `core/` (every module; most are already tagged by their READMEs).
2. The biome kits (nine, all on one core, the smallest delta per kit). Findings so far, and what this plan
   changes for them: `biomes/WORLD.md` ("Against the port plan") and `TODO.md` ("Biomes: the port plan's
   findings").
3. `kits/catalog`, `kits/interiors`, `kits/post-apoc`, `kits/ringsea` (self-contained, data-shaped).
4. The Ancients lineage (`kits/ancients`, `iziz`, `highlands`, `xanadu`, `reedlake`, `dalab`, `screamers`,
   `port`, `jimjam`, `ys`): one material and texture system, shared host shell. `ys` is the lineage's newest build
   and its only one with nothing placed yet; it waits for `core/rand` and the terrain bake before its city pass
   rather than moving rubble later (`settlements/ys/GODOT.md`). **Iziz first** (city kits review,
   Oct 2026): it is the M5 city, so its split list sets that milestone's scope. Two provisional tags there are
   wrong and should be corrected first: `targets/city/90b-city-build.js` (43 KB) and Dalab's
   `targets/city/90b-city-build.js` are tagged [web] but run the city's placement and build passes; they are
   [G data] + [draw] to split. Before the lineage's audit and its Phase 3 work, re-vendor the chain once
   (Ancients to Iziz to Highlands to Xanadu and Reed Lake, and Jimjam; open since main's Ancients work on
   2026-10-01, recorded in `settlements/iziz/KNOWN_ISSUES.md`), with a new hash baseline and a screenshot diff,
   so the tags and the material adapters are written against matching copies, not done twice.
5. The Voth lineage (`voth`, `yuni`, `locus`, `girder`, `mavs-refuge`): the life layers and `PAL`/`FAMMAT`.
6. `shade` (sedesert biome plus a settlement; the two kinds in one page).

**Scope of the hand pass (Travis, 2026-10-02).** A person's pass over 1,366 fragments will not happen, and most of
them are [draw] builders whose tag changes nothing. The hand pass covers only the builds on the critical path:
`core/` (done), the biome kits (M4), Iziz (M5), Girder (the Phase 3 pilot and M5's furniture), Voth (M6) and Ys (the
lineage's newest build, and `core/rand`'s first user). Every other build keeps its provisional tags; its `PORT.md`
is corrected in the session that next does port work on it, for the fragments that session touches. The order above
stays the order in which builds are touched. The pass on a build means: the [web]/[G data]/[draw] tags right for
every fragment over about 10 KB, a "split" note naming the data pass on every builder that decides placement, and a
Notes paragraph listing the build's own copies of PRNG, noise, `terrainH` and palette.

## 4. The phases

Each phase lists what it produces and what "done" means. Phase 0 is done. Phases 1 to 3 are independent of one
another and can run in parallel; 4 to 6 build on them. Phase 7, the Godot side, **starts now with a spike** (Phase 7,
"The spike") on the exports that already exist, and does not wait for Phases 1 to 4: the spike tells those phases
what the importer actually needs, which is cheaper to learn before the substrate is written than after.

### Phase 0: freeze and baseline (done 2026-10-02)

- **The hash baseline.** `PORT-BASELINE.json` holds the SHA-256 of every built page (103: every
  `dist/*.html` and the sockets example). `python3 tools/port_baseline.py` compares a fresh rebuild with it
  and exits 1 on any difference; `--write` records a new one. Every build is deterministic, so a refactor
  in the phases below must either leave this check green or show a screenshot diff before rewriting the
  baseline. (`kits/port/dist/` is gitignored but still hashed: the rebuild reproduces it.)
- **The audit tool.** `python3 tools/audit_port.py` writes a `PORT.md` per build (and one for `core/`) with
  one row per fragment: KB, the API-family counts, a tag and a note, and `PORT-INDEX.md` at the root with
  KB per tag per build, which builds have an exporter, a probe and `--assert`, and the host-shell copies
  table (how many builds carry each host family and how many byte-distinct versions). Tags are provisional
  from the counts and the filename family; a person corrects the Tag and Note cells and a rerun keeps them
  (`--reset` retags). The `core/` tags were set by hand from section 5. A note starting "split" marks a
  fragment that mixes data with drawing or host code: the audit's main finding per build.
- **The lint.** `python3 tools/check_port.py [build]`: a fragment tagged `[G data]` must not touch the
  browser (DOM, canvas 2D, input, `requestAnimationFrame`, `performance.now`, storage, network). A
  `[G data]` row noted "split" only warns until it is split. Every `build.py` runs it on its own folder
  before building and stops on a failure (`--no-checks` skips it, like the other checks). It is green on
  every build; on 2026-10-02 it had sixteen warnings in `core/`, thirteen of them the minimap's panel. The
  minimap was split that day (`88-core-minimap.js` [G data], `88a-core-minimap-host.js` [web]); two remain,
  `BIO.download()` and a timing read in the carver, which Phase 1 moves to the host.
- **Baseline coverage (fixed 2026-10-02).** The first baseline hashed `dist/*.html` only, which left out the whole
  Voth lineage: Voth, Yuni, Locus, Girder and Mav's Refuge write their pages beside `build.py`. Those ten pages are
  in it now (117 pages). `--write` keeps the entries of pages not built in the checkout (Port's and Ys's dist/ are
  gitignored); `--prune` drops them.

First numbers from the provisional tags (`PORT-INDEX.md`): 1,244 fragments, 16.1 MB of source; 28% `[G data]`,
46% `[draw]`, 21% `[web]`, 3% `[G shader]`, 3% `[G native]`; 125 fragments noted "split". Refreshed on 2026-10-02
after Ys joined main: 1,366 fragments, 18.6 MB, 143 noted "split"; by KB 13% `[G data]`, 69% `[draw]`, 13% `[web]`,
2% `[G shader]`, 3% `[G native]`. The index's exporter column now names each build's exporter (its own, or `biome`
and `atmos` taken from `core/`): all ten biome kits have one (nwbay joined the shared core on 2026-10-03),
plus Iziz (`atmos`) and Yuni (`fixtures`). The host-shell table confirms the drift: `camera` has 13 versions over
17 builds, `probe` 12 over 15, and every biome kit's `host-*` set is its own version.

Done when: ~~`PORT-INDEX.md` exists, every build has a `PORT.md`, the hash baseline is recorded.~~ Done.
What remains of the audit is the hand pass, scoped to the critical-path builds (section 3.3): the biome kits,
Iziz, Girder, Voth and Ys. Iziz's and Dalab's `90b-city-build.js` are corrected (2026-10-02: [draw], noted split).

### Phase 1: one host shell (the [web] quarantine)

The browser-native code becomes one module, `core/host/`, that a build takes the way it takes `core/lod/`
(a list in `build.py`; a local copy overrides, and the override is recorded in `KNOWN_ISSUES.md`):

| Fragment | Replaces | Notes |
|---|---|---|
| `90-host-camera.js` | 16 `camera.js` copies | fly and walk modes, pointer lock, key guards (the TODO's input guards land here once); the pin's pick is the ground unless the build hands `take({pick})` (Voth: the interior under the cutaway, 2026-10-16) |
| `91-host-loop.js` | the render loops | one frame loop with per-subsystem error isolation (TODO), `_ready`, N-frames-since-ready for verify |
| `92-host-panel.js` | error panel, stats, loader | |
| `93-host-inspect.js` | 5 `inspect.js`, `92-hover.js` | reads the tag registry (Phase 2) and nothing else |
| `94-host-polytool.js` | `93-polytool.js` copies, `93-polygon.js`, nhighlands' path tool | the biome tool's seed |
| `95-host-probe.js` | 15 `probe.js` copies | `window._api`, built from the registry and the exporters |
| `96-host-sheet.js` | `89-sheetui.js`, catalog sheet UI | |
| `97-host-minimap.js` | `core/minimap/88a-core-minimap-host.js` | split out 2026-10-02; moves in as it is |
| `tools/harness.py` | the harness block in 25 `verify.py` files (TODO) | one copy, imported by each `verify.py` |

The sky (`21-sky.js`, 11 copies, about 55 KB each) is [G native] plus one [G shader] (the gas giant and sun
discs) and moves to `core/atmos/` as a sky preset, not to the host.

Rules the shell enforces: the host owns the DOM, the camera, time, input and picking. A build hands it
`{scene, terrainH, registry, exporters}` and gets `{hour, clock, camera}` back. A build fragment that
touches `document` outside `core/host/` fails `check_port.py`.

**The world clock (contract; approved by Travis 2026-10-02).** Four time sources are about
to exist side by side: each life build's `SKY_T`/`skyHour()` with `TICKS.push(fn(dt, hour))`, `ATMOS.clock`,
`KSCHED` (pure functions of t), and `SIM`'s fixed-rate stepper (`core/simulation/PLAN.md` 4.5). They become one
clock, owned by `91-host-loop.js`, and everything else reads it. The clock itself is `core/clock/20-core-clock.js`
(`KCLOCK`, node test `test-clock.js`); Iziz's city is its first user. *Done 2026-10-02: this is the one piece of
Phase 1 that has landed.*

| Field | What | Read by |
|---|---|---|
| `dt` | real seconds since the last frame, capped at 0.1; 0 while paused or pinned | everything that eases (weather, fades) |
| `t` | **motion time**: seconds since load, `t += dt * scale`; `scale` 0 pauses, `fixed` pins it for shots | wind and gusts, particles, flags, `KSCHED` timelines, agents' `pose(t)` between decisions, walking speed |
| `hour`, `day` | **world time**: the hour of day (0..24) and a day count, advancing `rate` world hours per real hour (`rate` 0 holds the hour: today's preview default, set by the slider or `#hour=`) | the sky and sun, light schedules (`litAt`), weather's auto mode, `SIM.step()` once per simulated minute, life schedules |

- The two axes are separate on purpose: a fast day (`rate` 60, an hour a minute) must not make people walk or
  smoke rise 60 times faster. Motion keys off `t`; anything that cycles daily keys off `hour`.
- The host calls each subscriber as `fn(dt, clock)`. `ATMOS.init` already takes `dt` as the first argument of
  its `onFrame` call, and the life builds' `TICKS` already take `(dt, hour)`, so both bind without changes to
  their bodies. `ATMOS.clock` becomes a view onto the host's (`scale` and `fixed` move up); `SIM.init({hour,
  onTick})` takes the same; Shade, which has schedules and no clock, gets one by taking the host.
- Godot: one autoload, `WorldClock.gd`, advances the same fields in `_process(delta)` and sets the global shader
  parameters `atm_time` and `atm_hour`; `Atmos.gd` and the sim runtime read it. Saved games store `{t, day,
  hour, rate}`.
- **One world day is 72 real minutes** (Travis): `rate` 20, a world hour every 3 real minutes.
- **The preview pages hold the hour still by default** (Travis), and the viewer can run time and set it: an hour
  slider and a Run time / Hold time button (Iziz: the toolbar; `#time=run` starts it running). The host shell
  carries both controls once Phase 1 lands; until then each build that takes `core/clock` adds them.

Done when (narrowed 2026-10-02): the biome kits (the easiest: each reaches its host only through `BIO.init`) and
one settlement per lineage (Iziz, Voth) take `core/host/` and keep no `camera`, `probe`, `inspect`, `polytool`,
`stats` or `sheetui` fragment of their own, with unchanged screenshots. Every other build adopts the shell in the
next session that touches its host fragments, and every new build takes it from the start. Moving 31 builds onto
one shell in one push is the largest hygiene job in this plan and buys no Godot capability; it is not worth doing
ahead of need. `check_port.py` is on for the whole of `src/` in each build once that build is on the shell.

### Phase 2: the engine-neutral substrate

Five small `core/` modules, each with a node test (and, where Godot runs the same algorithm, a GDScript
twin) checked against the same golden vectors. Each ships with its **first consumer** in the same session (rule
11), named here:

| Module | First consumer | Status |
|---|---|---|
| `core/rand/` | Ys's city placement pass; then one biome kit in the reseeding event | **written 2026-10-02**: node test, golden vectors, `krand.gd` (arithmetic proven in Python; passing in Godot 4.5 since 2026-10-05); Ys's city takes it |
| `core/terrain/` field | one biome kit's stage (its `terrainH` closure baked) | **written 2026-10-08**: `KFIELD` (`30-core-field.js`, [G data]): a Float32 heightmap on a fixed grid with finer insets, named water surfaces and a land-cover byte grid; bilinear `h`, `normal`, the `krator-field` export (base64 little-endian Float32) and `load`; node test with golden vectors and negatives; the GDScript twin `kfield.gd` (`KField`) agrees with it to 2e-15 m in Godot 4.5. biomes/sedesert bakes its closure at load (8.9 m, half its mesh cell, plus a 1.5 m inset at the lip) and reads it for its ground, flora heights and export; `BIO.export`'s ground carries it as `field`, and `godot/krator/field_import.gd` builds a terrain mesh and HeightMapShape3D collision from it (the spike's `sedesert` case). Placement decisions stay on the closure until the reseeding event (`placeH`); measured errors in `biomes/sedesert/KNOWN_ISSUES.md`. Not yet: 16-bit PNG/EXR, carve floors and blockers, a land-cover map from a real build, the other 41 closures |
| `core/tags/` | Yuni's `FIX.*` records | **written 2026-10-05**: registry, vocabulary (the catalog's lists copied, drift a failing test), label, node test, the uid's GDScript twin `ktags.gd` (passing in Godot 4.5); Yuni on it (13044 records, zero unknown vocabulary, nothing drawn moved), its export carries `krator-tags` and the spike's `yuni` case puts each record on its node (`core/tags/README.md`); the five core/furnish builds register their furniture (step 3, fingerprints unchanged); Iziz's `REG` and Voth's `PLACED` are read in before the first frame (step 4). Next: the biome kits (`PROPOSAL.md`, order of adoption) |
| `core/furnish/` | Girder (the material pilot is there too) | **written 2026-10-05**: placement pass, draw helpers, host switches, node test; Girder, Mav's Refuge, Locus, Highlands and Post-Apoc on it with their furniture fingerprints unchanged (`core/furnish/README.md`). The catalog's own `F.furn` keeps its code |
| `core/mask/` | Iziz's city (M5) | **written 2026-10-05**: `KMASK.canvas`, a drop-in for the mask canvases, hard-edged by pixel centre; node test, GDScript twin replaying the ops bit for bit; Iziz, Dalab, Erewhon and Roketstad place from it (and Voth since 2026-10-08, its edges grown 0.55 px to match its old open threshold), each with the same placement and mask hashes on a GPU-canvas and a CPU-canvas load, rubble moved once with a screenshot pair (`core/mask/README.md`) |

1. **`core/rand/`**: one PRNG (a 32-bit integer generator, `mulberry32` or `sfc32`, so the arithmetic is
   exact in both engines), one hash (`h3`), value noise and `fbm`, with reseed and the per-cell seeding
   `biomes/GODOT.md` lists as not done. Golden file: the first 1000 draws for 20 seeds, and noise at 1000
   points. The 26 local copies are retired build by build; a build whose stream changes re-baselines its
   hash with a screenshot diff. *As built:* the stream is mulberry32 and equals the lineages' `rng()` bit for bit,
   so moving a build's draws onto `KRAND.stream` moves nothing; only the hash and the noise move rubble, and only
   when a build switches to them. Golden file `core/rand/golden.json` (digests plus first values). Note that Math-library noise (`Math.sin` based hashes) is not portable
   bit for bit; the port replaces it, so this is the one phase that is expected to move rubble.
   *Exception (Travis, 2026-10-05):* `settlements/yuni` keeps its own PRNG and noise. Its `rnd()` is Park-Miller
   (`seed*16807 % 2147483647`), not mulberry32, so `KRAND.stream` would move every placement in the city; it takes
   `core/rand` for `core/tags`' uid hash only, and its port carries Yuni's generator as it is (or bakes its
   placements) instead (`settlements/yuni/KNOWN_ISSUES.md`).
2. **`core/terrain/`** grows a `TERRAIN` field: a heightmap (Float32, metres, a grid at a fixed step) plus
   named carve patches and water levels, with `terrainH(x,z)` as bilinear sampling of it. A world either
   paints its heightmap from its present closure once (the 39 `terrainH` closures become bakes) or, for the
   open world, reads a tile of the scale model. Exports: 16-bit PNG or EXR heightmap, water level, the
   carver's floor and blocker list (Godot order item 1 in `TODO.md`), a land-cover map (item 2).
3. **`core/tags/`**: the registry. One record per placed thing: `id` (deterministic, in build order, like
   Yuni's), `name`, `class` (building, flora, fauna, furniture, prop, life, infrastructure), `tags`
   (culture, biome, Köppen, type, harvest, indoor/outdoor), `transform`, `footprint`, `parent`. The
   inspector reads it; the exporter writes it as glTF extras; the minimap draws from it. `BIO.register`,
   Voth's `PLACED`, Yuni's `FIX.*` and the catalog's entries all map onto it. *As built (2026-10-05):* two ids
   per record, the order id and a `uid` (a `KRAND.hash` of class, key and position in 10 cm steps, reproduced by
   `core/tags/ktags.gd`); `at`, `ry`, `size` for transform and footprint; `class` is `building part fixture furniture
   prop flora life landmark infrastructure feature` (`life` holds animals and citizens). Yuni is the first adopter.

4. **`core/furnish/`**: one furniture glue in place of the six copies (Oct 2026 review). A **placement pass**
   with no THREE and no DOM turns `FURNISH(key, lx, ly, lz, lry, {v, seed, setting})` and the interiors hook
   (`KratorInteriors.sets.furnish`) into records, written as `core/tags` entries of class `furniture` with a
   deterministic id, the building's id, the room's id and the piece's `job`. A **draw adapter** per build gives
   the frame (its local-to-world rule) and hands the records to the catalog runtime's batch for the preview. The
   `?interiors=1` / `?furniture=0` switches, the missing-key count, the sRGB-to-linear colour step (three of the
   six copies had to add it) and the frame-shift table (Mav's Refuge's `BRF_SHIFT`) live in it once. Each build
   keeps its `FURNISH` name, so no builder changes; the build's glue fragment shrinks to its adapter. Node test:
   a fixed list of calls gives the same records.

5. **`core/mask/`**: the cities' placement raster in place of the canvas masks (city kits review, Oct 2026).
   A Uint8 grid over the city at a fixed step, with integer stroke and polygon fill (roads at their width,
   footprints, precincts, water) and `canBuild(x,z)` as a grid read, so placement is [G data] and identical in
   node, any browser and GDScript. The four painters (`85-city-paint`, `85-er-paint`, `85-rk-paint`) keep
   their canvases only to draw the ground texture for the preview, from the same strokes. Node test: a fixed
   set of strokes gives the same grid hash. Expected to move rubble once per build (accept it with a screenshot
   diff, as for `core/rand`). It replaces the Dalab stopgap (`willReadFrequently` to keep the canvases on the
   CPU), and it is the likely fix for Erewhon's open plot failures (the plot's front-edge test points fall
   inside the road's anti-aliased stroke): do it before or with the Erewhon session.

Done when: each module has `test-*.js` passing in node and a `.gd` twin passing the same vectors in
Godot's headless test runner; at least one build of each lineage runs on all three. For `core/furnish/`: the six
builds take it, their hash baseline is unchanged, and `check_port.py` passes its placement pass as `[G data]`.
For `core/mask/`: Iziz, Dalab, Erewhon and Roketstad place from it, no `getImageData` is left in a placement
path, and a GPU and a CPU load give the same placement hash.

### Phase 3: textures and materials as data

- **Textures.** Every `canvasTex` painter is classified by the audit. Three dispositions:
  - painters on `h3`/`vnoise`/`fbm` only: express as a `TEX.def({kind, params})` record, painted in three.js
    by one of a handful of core painters and in Godot by one `.gdshader` per `kind` (or a
    `NoiseTexture2D` where it fits);
  - painters that call `rng()` or draw pictures (the culture symbols, signs, the gas giant): bake to PNG at
    export; the export already carries textures as PNG data URLs, so this is the cheap default;
  - painters only a dev tool uses: [web], no action.
  Rule for new work: a texture is a `TEX.def` record or a PNG bake; a bespoke painter is the exception and
  is tagged.
- **Materials.** One material vocabulary over the three in use: `{family, colour, map, roughness, metal,
  emissive, doubleSided, alphaTest, hook}` where `hook` names a shader from the shared library. `MAT`,
  `FAMMAT` and the catalog's family strings become adapters onto it; the export writes it; Godot reads it as
  a `StandardMaterial3D` or one of the library shaders.
- **The shader library.** `godot/shaders/lib/` (planned as `core/godot/shaders/`; built there 2026-10-13, status below): `atmos.gdshaderinc` (already specified), foliage card, bark,
  animated fauna body, world-unit UV (triplanar or world-space UV: `vWorldUV` is [G native] in Godot), the
  flag, the glass Fresnel, the water, `breakup` (world-space macro variety: shifted copy, brightness, roughness,
  grime), `coursing` (analytic ashlar and brick joints: no texture repeat, no mip smear). A detail normal is
  **not** a shader: it is `StandardMaterial3D`'s `detail_*` fields, fed from the record's `detail` field
  (`core/materials/PLAN.md`, "From spiderbench"). Each three.js hook in `core/` names the shader it corresponds to.
  Rules for writing it (checked against the godot-shaders-basics skill, thedivergentai/gd-agentic-skills, Oct 2026):
  - **`alphaTest` becomes alpha scissor, never alpha blending.** A cut-out (leaf card, frond, fence, wicker)
    maps to `ALPHA_SCISSOR_THRESHOLD` (or alpha hash for far cards that shimmer), so it keeps casting shadows and
    stays in the depth prepass. Blending a forest's cards loses both and sorts badly. `transparent` is for glass,
    water and smoke only.
  - **Per-instance values on a MultiMesh go in `COLOR` and `INSTANCE_CUSTOM`** (the packing in `biomes/GODOT.md`).
    Godot's `instance uniform` is per node and does not reach MultiMesh instances; use it only for things that
    are their own node (a hero tree, a landmark). Never clone a material to change one value.
  - **Variants share a texture array.** Bark or tile variants of one family are layers of one `sampler2DArray`,
    the layer picked by a per-instance value, so the variants stay one MultiMesh and one draw call.
  - **Colour hints follow the export.** Mark texture samplers `source_color` (the PNGs are sRGB). Colour uniforms
    fed from the linear biome export are **not** `source_color`, or the gamma is applied twice and the colours
    wash out; atmosphere colours (sRGB) are. Read `convention.colour` and decide once, in the importer.
  - **Options are uniforms, not `#define`s.** Each define is a separate shader to compile (rule 7 already keeps
    hooks to presets and global uniforms). Pre-compile the library at load (one hidden draw per shader and
    material kind) so a tile streaming in does not stutter the first time it shows a new material.
  - **Depth is reversed-Z (Godot 4.3+).** Water (shore foam, depth tint), fog volumes and any effect that rebuilds
    world position from the depth texture use the reversed-Z form, and a full-screen pass writes
    `POSITION = vec4(VERTEX.xy, 1.0, 1.0)`.
  - **Clamp what feeds `pow`, `sqrt`, `acos`, `asin` or a divide,** as in three.js: real GPUs return NaN where
    SwiftShader forgave it.

- **Catalog furniture in the pilot.** Girder's furniture is catalog furniture, so the Girder pilot also maps the
  catalog's family strings (`wood plank bark stone plaster concrete metal rust glass cloth rope thatch ...`, about
  30, `CATALOG_MATERIALS`) onto library ids. Furniture is tinted by its culture's palette (`FPAL`), so it needs the
  muted copies of the sets (`--mute`), not the full-colour Beast Rider ones. Furniture is **not** textured in
  three.js: the preview's merged batches keep no UVs, and Godot applies the library through its triplanar option.
  The export carries, per piece, the family and its library record, and states that the catalog's colours are
  sRGB (`convention.colour`).

- **The city kits** (city kits review, Oct 2026). Where the painters are, and the order that covers most builds
  per change:
  - Ancients lineage: about 300 canvas painters (Highlands 72, Dalab 70, Xanadu 60, Reed Lake 55, Iziz 39).
    `70-hl-tex.js` is one byte-identical copy in Highlands, Dalab and Reed Lake, so it is the first painter set
    to move onto `TEX.def` (section 7: promote a painter when several builds share it). Then the two versions
    of `69b-vern-mat.js` and `71-hl-mat.js` onto the record adapters, with `opt/69a-world-uv.js` as the
    world-UV hook.
  - Voth lineage: few painters, but `47-texture.js` exists in five builds as five versions and `40-ground.js`
    in three as three. Reconcile the copies (or record each difference) before the Girder pilot hooks its own,
    so the pilot's adapter is written once.
  - The **second pilot is Iziz** (M5), after Girder. The library sets every city needs are scan sets, CC0:
    `stone.cut`, `plaster`, `brick`, `paving`, `roof.tile`, `earth.adobe`. Source them with Girder's six.
  - Re-harvest Yuni's furniture into the catalog after the vocabulary exists, so the six pieces added on
    2026-10-01 and the new `container-item` / `container-food` types go in once, in their final shape
    (`settlements/yuni/KNOWN_ISSUES.md`).

Done when: a build's export carries a material table a Godot importer can apply without reading JS, and
no new `canvasTex` painter is added without a `TEX.def` or a bake.

*Status 2026-10-03:* the record system is built (`core/materials/record/`: `KMAT`, `TEX`, the browser loader, a
node test) with the pack tool `tools/textures/pack.py`, and **Girder is the pilot**: thirteen families on library
sets with colour, normal and roughness maps, the rest as `TEX.def` kinds, `window._materials` as its table,
`?mat=proc` identical to the old page. Not yet: an exporter that writes the table to a file (Phase 4), Iziz as the
second pilot, the shader-library ids for the hooks (`world-uv`, `cloth-sway` are named, not yet `.gdshader`s).

*Status 2026-10-13 (ROADMAP.md stage 2e, the shader half):* **the shader library exists**, in `godot/shaders/lib/`
rather than `core/godot/shaders/` (`res://` cannot reach outside `godot/`, and the spike's shaders live there; nothing
moved): `world-uv`, `breakup`, `foliage`, `bark`, `cloth-sway`, `flag`, `glass`, `coursing` and `water`, one guarded
`.gdshaderinc` each, each naming the three.js hook it answers; the hook table is `godot/README.md`'s "The shader
library" and `godot/krator/khooks.gd` (a record's `hook`, `+`-joined, with the biome kinds as aliases, selects them; an
unknown hook is reported). The spike's `library`, `foliage`, `bark` and `ground` shaders now draw through them, and a new
`water` shader draws core/export's new `water` section (core/water's open surfaces: waves in turns, the bed's bytes,
the twin's probes) with `lib/water`, `WATER.glsl`'s maths as uniforms; `krator/water.gd` (`KWater`) is its GDScript twin,
equal to `WATER.heightAt` within 1e-14 m (`tests/water/water_test.gd`), and the include within 0.5 mm of it on a GPU
(`tests/shaders/library_gpu_check.gd`). The M4 side-by-side's two gaps are closed on sedesert: its ground's crack and
detail layers travel as a `world-uv` material record (`EXPORT.groundLayers`) and its pond as a core/water surface.
Not yet: Iziz as the second material pilot (the other half of stage 2e); records that select `cloth-sway`, `flag`,
`glass` or `coursing` on an exported mesh (Girder and Iziz still export through glTF); `coursing`'s three.js TEX kind
(its pilot is Voth's); the `detail` record field (no shader by design: `StandardMaterial3D`'s
`detail_*`); bark variants as a texture array; pre-compiling the library at load.

*Status 2026-11-24 (Stage 8, the KHOOK layers named):* Stage 8 put KHOOK layers (`core/shader/06-core-khook.js`) on the
core's materials, and `core/biome/42-core-export.js` called every one of them `unnamed`, so `library_test` failed on
world-sedesert and the Longsong monastery. The export now names them (the kind, the biome core's own page-slot hooks by
their marks, then each layer less its parameter; `hookLayers` keeps the whole names; `core/biome/test-export-hooks.js`),
and `KHooks` has an entry for each: `atmos-cloudshade`, `atmos-heightfog`, `khorizon`, `lodfade`, `ground-ao`
(`godot/README.md`, "The shader library"). **Owed:** the cloud shade and the horizon shade on foliage, bark and the
library surface (terrain and the sward have them), the rain's darkening by porosity, the page's height-fog settings
carried to `KAir` by number, `klod` on the library surface, and the M4 grounding (`aGrY` per instance is not exported:
`ground-ao` is a documented no-op). Alpha-to-coverage cards (B4) now carry their cut-off (`alphaCut`), which
`foliage.gdshader` draws as its scissor with `ALPHA_ANTIALIASING_EDGE`.

*Status 2026-10-13 (ROADMAP.md stage 2e, the pilot half): **Iziz is the second pilot.*** Its vernacular, the Ancients MAT
and the Voth embassy were on the library since 2026-10-06; now the city's own materials too, as `city*` families of
`settlements/iziz/materials.json` bound through an alias table in `src/88y-iziz-matlib.js` (Verge, which packs Iziz's
families, leaves them out): the painting's walls, towers, gates and palace on `stone.cut.b` (the scan-style ashlar of
the Iziz delivery; `stone.cut` already serves the vernacular stone), its rock on `rock.rock_face`, the hills' escarpments
on `rock.sandstone`, every rust on `metal.rust.fine` (the isotropic rust the plate rusts could not be), the Ancient Iziz
style's planks and skins on the existing wood, white and concrete families. The other city sets the plan lists are in
use: `plaster` (the vernacular), `roof.tile` (the embassy), `brick` as `brick.red` (the Ancients MAT), `earth.banco` for
the banco (`earth.adobe` has no Iziz surface of its own), the paving as `concrete.ancient.b`. Every material is a KMAT
record naming its library hook (`world-uv`, `breakup`, `glass`), and Iziz's export carries them (Phase 4, "Iziz"). Two
surfaces have no good library texture and stay as they were, with prompts written for the owner
(`settlements/iziz/KNOWN_ISSUES.md`): a cast statue bronze (`metal.bronze.cast`) and a rust-streaked concrete
(`concrete.rust.streaked`). `verify --assert` unchanged; screenshots in that file. Not yet: a ground detail layer for
Iziz's painted streets; lib/glass wired into the library shader.

**Content and status: `core/materials/PLAN.md`.** That file holds the library itself: about 45 shared PBR
surfaces tinted per culture, culture pattern sheets, where each comes from (scan libraries, generated
images, procedural), the generation prompts, and the processing script `tools/textures/process.py`. Status
on 2026-10-02: nine Beast Rider sets processed into `core/materials/library/` and `patterns/`; next is the
Girder pilot (`TEX.def`, the record adapters, Girder's families pointed at the sets), then the six scan
sets and seven generated sets Girder still needs, listed with prompts in that file. Godot reads the sets
directly: colour, normal (OpenGL convention, which Godot expects) and roughness map onto
`StandardMaterial3D`, and world-unit tiling becomes its triplanar option.

### Phase 4: one exporter

Generalise `BIO.export()`, `ATMOS.export()` and `KRATOR_EXPORT` into `core/export/`: one `krator-world`
JSON per build (or per tile with `{box}`), with:

- `items` (instanced sets, unit geometry once, matrices, colours, extras) and `buckets` (merged meshes), as
  the biome export does today, for every build's `kbake`/`pbFlush`/`BIO.bake` output;
- `materials`, `textures` (Phase 3);
- `registry` (Phase 2) joined to items and buckets by id, so every mesh carries its tags;
- `terrain` (Phase 2), `atmos`, `fixtures` (Yuni's records), `interiors` (the room graph), `sockets`;
- `sim` (Phase 5).

- `furniture` (Oct 2026 review): the catalog's pieces and the placements of `core/furnish/`. Each piece is built
  once per variant and per **look**: a placement's seed is reduced to one of K looks per variant (K about 4, as the
  flora's baked variants), so placements share a mesh. A piece record carries its geometry, its entry (tags, anchor,
  size, role, job, family per material) and its lights as data; the catalog's painted panels (`F.decal`, canvas 2D)
  are baked to PNG. Placements are transforms by piece and look, which the importer turns into one MultiMesh per
  piece and look, far cheaper than the preview's merged batches. A catalog-only export (every piece, no
  placements) gives Godot the furniture library the interiors planner places from.

- Cities (city kits review, Oct 2026): `KRATOR_EXPORT` is the only city exporter, and its records (buildings,
  doors, windows, lights, interiors, furniture kit slots, each with a stable id and tags) are already the shape
  `core/tags` needs. Use it as the city template: give Iziz the same record shape for M5, from its `REGISTER`
  and its city placement records, rather than starting the city side of `core/export/` from the biome export.

Then the converter: `tools/godot/krator_import.py` writes `.glb` (meshes, MultiMesh instancing through
`EXT_mesh_gpu_instancing`, extras) plus a `.tscn` or a Godot `addons/krator/` importer that reads the JSON
directly. The verify harness drives the export headless, so every build's CI run can emit its tile.

Done when: one build per lineage (a biome kit, `iziz`, `voth`) opens in Godot from its export with the
right materials, tags on every node and the terrain under it.

**Built 2026-10-13 (ROADMAP.md stage 2d; `core/export/README.md`): the container and its first lineage.**
`core/export/07-core-export.js` ([G data]) is `EXPORT`: `register(section, fn, {by})`, `world({box, sections})` (one
`krator-world` object: `format`, `version`, `build`, `convention` (units, axes, handedness, the matrix layout, winding,
uv, colour spaces per table, ids, the box rule), a status per section, the contributors' `errors`, then the sections),
`check` (every id joins), `glb` (the meshes as one binary glTF with `EXT_mesh_gpu_instancing`, the rest as JSON),
`compact` (a tile's vertex list, finding 10) and `terrain`. A contributor that throws is reported and skipped; an
unknown section name is refused. What is filled and by whom:

| Section | Status | Filled by |
|---|---|---|
| `items`, `buckets` | done | the biome core (`core/biome/42-core-export.js`): `BIO.export`'s records with ids, a tile's buckets compacted; `BIO.export` is now a thin envelope over the same parts (byte-identical output) |
| `materials`, `textures` | done | the biome core: one vocabulary (core/materials/record's KMAT fields beside the biome's kind, key, options, sway); library maps **by reference** to the build's pack (`tex/pack.json`), PNGs for canvases and DataTextures; the KMAT adapter tables (Girder's) as `kmat:<build>:<name>` |
| `registry` | done | core/tags (`KTAGS.page.export()`), cropped to the tile's joins and box (an adapter in `core/export/09-core-export-adapters.js` until core/tags registers itself) |
| `terrain` | done | the biome core: the KFIELD cropped on its lattice where the build bakes one, the page's `h` on a grid, and probes off the lattice; `EXPORT.ground({terrainH, ...})` for any other build |
| `stage` | done | the biome core's host (`43-core-export-host.js`): `KSTAGE.capture` over the tile, on the terrain grid |
| `atmos` | done | an adapter over `ATMOS.export()` (unchanged) |
| `fixtures`, `interiors`, `furniture` | Iziz (M5); a stub elsewhere | Iziz's doors, windows and lamps as children of their buildings, its furniture slots; no interiors (its buildings are shells) |
| `sim` | stub | a written contract (`EXPORT.CONTRACTS`) |
| `city` | stub | `core/city` registers it for the isle demo's two plans (M6); only its registration point is here |
| `sockets` | not a section yet | — |

The harness writes it: `python3 tools/harness.py export <page> --out godot/data/<case>/ --box x0,z0,x1,z1` (the shared
Chromium launcher; `world.json`, `world.glb`, the library pack's files in `tex/`, `meta.json`; exit 1 on a section
error or a failed join). Godot reads it with `godot/krator/world_import.gd`, which composes the spike's importers
(GLTFDocument with `krator/gltf_instancing.gd`, `KratorBiome._material`, `KratorField`, `KratorAtmos.build_from`,
`stage.gd`) rather than forking them. Not yet: the Iziz and Voth lineages (M5, M6), the converter to `.tscn`, the
stubs, and the builds that do not list core/export (the Throne, Verge: the harness injects it).

**M5, 2026-10-13: the city lineage** (`core/export/README.md`, "Iziz"). Iziz is the second contributor
(`settlements/iziz/targets/city/94-city-export.js`), on the `KRATOR_EXPORT` record shape as this phase's "Cities" asks:
its `REG` as core/tags buildings (a building in a city placement takes its lot's yaw and size), the doors, windows and
lamps its vernacular draws as fixtures, children of their buildings (`src/69f-iziz-fixtures.js` notes them in the kit's
own transform), every baked kit item as an item set whose instances recompute their uid from the exported matrix, the
furniture slots; and the meshes (kit and biome instances with a per-instance `owners` side table, plain meshes by
material), the materials with their hooks, the library maps by reference, the sampled ground, the stage and the
atmosphere. `godot/krator/world_import.gd` reads it without an Iziz-only path (a three.js material record on
`shaders/library.gdshader`; a `Records` node of `Building_<id>` with its fixtures). The proof is a 240 m district inside
the south gate (`godot/data/world-iziz`, `godot/tests/export/iziz_test.gd`): 9,638 instances, the kit's 2,158 uids
recomputed in GDScript with 0 mismatches, 139 fixtures each under its building, every material and map resolving with
its hook, the ground through its samples to 0 m. Not yet: the isle demo (M6, ROADMAP section 11), the Ancients kit's
openings as fixtures, interiors, records on the biome sets in the city.

### Phase 5: the simulation layer as data

**This phase is owned by `core/simulation/PLAN.md`** (on `main` since 2026-10-02, with Travis's roadmap in
`core/simulation/ROADMAP.md`). That plan surveys every life layer, defines the shared vocabulary (`SIM`:
factions, places with activities and slots, roles and schedules, actors, the NAV contract, routes as functions
of time), keeps hand-edited `world/*.json` as a source that `SIM.load()` applies over what the geometry
implies, and makes `SIM.export()` (`krator-sim`, written headless by `verify.py` to `dist/<name>.sim.json`)
the fourth exporter beside atmos, biome and Yuni's fixtures. What follows is the shorter statement this
plan made before that one existed; where they differ, `core/simulation/PLAN.md` wins.

The README's rule ("never encode a world rule solely in the visual implementation") is the port's rule for
the life layer. Voth's is the reference and the biggest. Split it into:

- **data**: the nav grid (and the strider's), walk solids and collision volumes (the carver's list form),
  factions and sub-factions, jobs, schedules (hour to activity), activity sites (`Market: TRADE, capacity
  20`), routes, spawn tables, the door-transit rule's door list;
- **runtime**: the agent update, the A\* and local avoidance, the animation rigs.

The data goes through the exporter (`sim` key): the nav grid as a Godot `NavigationMesh` source or an A\*
grid resource, solids as collision shapes, schedules and factions as `.tres`. The runtime is rewritten once
in GDScript against the same data. The three.js runtime becomes the reference: for a fixed seed and N ticks,
the agents' positions are a golden trace the Godot runtime is tested against (loosely, within tolerance;
float paths differ).

Girder, Locus, Mav's Refuge and Yuni's layers are brought onto the same data shape, not ported separately.

Furniture feeds the places' slots: `core/simulation/PLAN.md` derives work and sleep slots from placed furniture
(`SIM.slotsFromFurniture`: a piece's `job` from `FURN_JOBS`, or an interiors walker target type: forge to SMITH,
bed to SLEEP, counter to SELL). The `core/furnish/` records (Phase 2) carry what that needs: a stable building
id, room id and job on every placement.

Done when: Voth's `78a-78j` and `79a-79c` fragments read their world from exported data and so can the
Godot runtime; one agent class (citizens) walks the same routes in both.

#### Bodies for the citizens (core/charactermodels, 2026-10-16)

The life layers draw their people as stand-ins today. `core/charactermodels` (moved from `kits/characters`) is what
replaces them, in both runtimes: MakeHuman bodies whose face, build and ancestry morph, clothes for each people by
class that follow the morphs, hair, beards and tint, body mods and the giants, about 140 clips with props and cloth,
and a Godot twin (`godot/krator/character/`: `KChar`, `KCharFigure`) held to the page by a golden file
(`tests/golden-mpfb.json`, `godot/tests/character/kchar_test.gd`). The work, in order:

1. **One citizen, one record.** A citizen's look is a `KCHAR` record drawn from its people with the citizen's id as
   the seed (`KCHAR.stranger`, `KCHAR.crowd`; `tools/npcs.js` draws the same outside the browser), its clothes by the
   class its job puts it in. The record goes into the `sim` export beside the citizen, so Godot draws the same person
   without redrawing. Data only: no rule of the world lives in the figure.
2. **Activities to clips.** Each activity (`core/simulation/ROADMAP.md` §26's primitives plus a build's own) maps to a
   clip, a prop and loop or one-shot, as data beside `data/clips.json`. The map is checked like the rest of the
   simulation's data: an activity with no clip is listed, not silently stood still. The gaps are filled from the
   libraries already in use (Meshy's animation library, Quaternius UAL), Mixamo clips the owner supplies, or made
   clips (`derive` in `data/clips.json`: the hammer, dig and thrusts are made that way).
3. **The figure as the embodiment.** `SIM.pose` (and `KSim.pose`) says where a citizen is and what it does; the
   figure plays the mapped clip there. The stand-in code in each build's life layer is replaced by the figure, one
   build at a time, Voth first (M6).
4. **A cost plan before crowds.** A figure is one skinned mesh per piece with morph data and cloth chains. Past a few
   dozen on screen it needs a cheaper form: shared morph states or a few baked body variants per people, impostors
   or a lighter body far off, cloth chains only near the camera, and a download budget for the pieces (about 240 MB
   served today).
5. **A quality pass first.** Clothing (skin and under-layers through garments at the slider ends, sleeves, hems in
   motion), posture (the retarget straightens MakeHuman's spine; a posture pass offsets it after each clip, from
   `data/posture.json`, which the Animation Lab's Posture panel writes) and animation (hands through hips on heavy
   builds, the made clips) are each due a pass before citizens use the bodies at scale.
   `core/charactermodels/KNOWN_ISSUES.md` lists what is open.

### Phase 6: retire what Godot does natively

Stop investing in, and where it simplifies the host shell, remove:

- `core/lod/` (keep as the preview's LOD; no port, no further features);
- per-build day/night light rigs, fog and glow layers once `core/atmos` presets cover the look;
- `Raycaster`-based picking and walk-mode collision in the life layers (Phase 5 moves them to data);
- the underground toggle, cut planes, shadow-map tricks (the TODO's [G native] items);
- furniture and interiors preview work (Oct 2026 review): lighter low-detail versions of heavy catalog pieces
  and other three.js furniture performance work (Godot instances each piece once and has its own LOD); new
  walk-mode features (ladders, edge rails, head collisions: Girder's `83-walk.js` and the interiors walk-through
  stay as they are); the after-load furnishing timing in Girder; re-exporting the interiors walk-through's
  building shells. The furniture budget lines in the builds' `verify.py` stay as guards for the preview.
- city preview work (city kits review, Oct 2026): `core/lod/` was rolled out to every settlement on
  2026-10-01 and the night lighting retuned in Mav's Refuge, Girder, Yuni, Locus and Voth. Both are [G native]:
  keep them as they are, with no further LOD tuning, no more night-light passes and no picking work in three.js.

Nothing in this phase is deleted while a build still needs it to preview. "Retire" means tag [G native],
freeze, and do not copy into new builds.

### Phase 7: the Godot project

**The spike (now; added 2026-10-02).** Before Phases 1 to 4, a minimal `godot/` project that:

1. runs `core/rand/krand_test.gd` headless and passes (the first bit-exactness proof inside Godot);
2. imports one biome kit's existing `BIO.export()` JSON (rift or swlowlands) as MultiMesh for items and ArrayMesh for
   buckets, per `biomes/GODOT.md`, with the PNG textures, on a flat plane;
3. reads one `ATMOS.export()` from Iziz into the global shader parameters per `core/atmos/GODOT.md`;
4. imports the Voth kit meshes by the route Travis's friend used (section 1), for comparison.

It needs no shell, no `core/tags` and no `core/export`. Its output is a short list in this file of what the importer
lacked (ids, tags, a material vocabulary, a terrain under the tile, a colour convention): that list sets the shape
of Phases 2 to 4 instead of this plan guessing it. Godot is not installed where the repo is built, so the spike runs
on Travis's (or his friend's) machine; `godot/README.md` should say how.

**The spike: first findings (2026-10-05).** `godot/` exists (`godot/README.md`; tomorrow's steps in
`godot/CHECKLIST.md`). Run in a cloud container with Godot 4.5-stable: headless for the imports, the Compatibility
renderer on a software GPU for screenshots. **Forward+ on a real GPU ran 2026-10-16 (findings 15 to 20); still to
run: the editor's import route and the perf table (ROADMAP section 11, item 4).**
Five cases, chosen to differ: hyperjungle and rift tiles (`krator-biome`), Girder and Iziz regions as glTF (three's
own `GLTFExporter`, the likely route of section 1's field report), Iziz's `krator-atmos`, Yuni's `KRATOR_EXPORT` records.
`godot --headless --path godot -- --check` prints each importer's gap list.

1. **`krand_test.gd` passes in Godot 4.5** (streams, hash, noise, cell): `core/rand` is bit-exact in both engines. Spike item 1 done.
2. **Fixed in the exporter:** `BIO.export` wrote no image for a DataTexture (every kit's leaf atlases), so cards came
   in solid. `BIO.texPNG` (in `43-core-export-host.js`, [web]) now encodes canvases, DataTextures and images, and each
   texture record carries `flipY` (canvases flip v, DataTextures do not). Ten biome pages rebuilt; only export code changed.
3. **Biome tiles clip buckets by triangle centroid,** so a hero tree on a tile edge is cut in half. Hero trees want
   to belong to the tile that holds their record (blocker 10's records), not be clipped by it. *Compensated
   2026-10-05:* a tile keeps whole bucket pieces (connected runs of triangles) by the foot of each piece
   (`opt.cut`, `'piece'` by default), so nothing is sliced and each piece lands in one tile. Records still replace it.
4. **No ids or tags** on biome items or buckets: node metadata can carry only name and label (`core/tags`). *Partly
   answered 2026-10-05:* `core/tags` exists and Yuni's records arrive as node metadata (`tags.json`); the biome kits
   adopt it last, once placement writes plant records (an item's record, `flora_00012#37` per instance).
   *Closed 2026-10-12 for the re-exported cases (ROADMAP stage 2c):* the biome kits register what they place
   (`core/tags/README.md`, "Item sets"); every biome item names its set and carries a uid per instance aligned with
   its matrices, every bucket the volumes it merges (`biomes/GODOT.md`, "Records"); glTF nodes carry their record in
   their extras and a MultiMesh a `krator_records` side table; the importers put them on node metadata, and
   `spike.gd --check` writes each case's `id_coverage`. A node that merges many records (Girder's furniture batch, one
   per material) still names none; Iziz's case is not re-exported yet.
5. **No ground in any export.** The spike samples `terrainH` into a heightfield (`krator-heightfield`, spike-only); the
   `core/terrain` bake (Phase 2 item 2) is what M4 needs first after tags. *Compensated 2026-10-05:* `BIO.export` writes
   a tile's `ground` (heights and water on a grid), and the importer builds it; the bake still replaces it. *Answered
   for one kit 2026-10-08:* biomes/sedesert's ground is a `core/terrain` field and its export carries it
   (`ground.field`, krator-field); the importer builds the mesh and a HeightMapShape3D from it. The other kits still
   sample their closures.
6. **Kit shader hooks with no core kind** come in plain: rift's iridescent bark and far impostors (their records have
   no `key` either, so the report cannot even name them). Fauna (`anim`, `aP0`/`aP1`) stand still at their path centre.
   *Compensated 2026-10-05:* every kit hook is named as data (`irid`, `gloss`, `far`, `hang`, `anim-phase`:
   `biomes/GODOT.md`); `irid`, `gloss`, `far` (both packings) and `hang` (the sway and the night glow) have Godot
   shaders (`bark.gdshader` modes 1 to 5). Open: both fauna kinds. *The `anim` kind done 2026-10-16* (finding 20); *`anim-phase` and the CPU-moved fauna
   the same day* (finding 20: baked motion).
7. **`swayW` is GLSL text** in the export. The three values the kits use map to `c + dot(w, position)`; make it data.
   *Done 2026-10-05:* the export adds `sway` as data.
8. **LOD is measured to the chunk's box in three and to a point in Godot:** the spike widens ranges by the chunk
   half-diagonal. Stand-ins and impostors are not LOD levels of what they replace.
9. **Colour spaces differ by table:** biome instance and vertex colours are linear, material colours are written as
   three holds them (the importer assumes sRGB), the atmosphere is sRGB. One `convention.colour` per table.
   *Done 2026-10-05, with a correction:* the pages render with `outputEncoding = sRGB`, so a material colour is linear
   as well, and the importer's sRGB assumption was wrong. `convention.colours` now says so per table.
10. **glTF (three r128 `GLTFExporter`) gets meshes and the library's textures across** and carries `userData` as
    extras, but: no instancing (every InstancedMesh merges into one mesh, no per-instance tags); every
    `onBeforeCompile` hook is lost (51 of Girder's 53 materials: the library's break-up, tint and contrast, wind, glow);
    custom attributes are dropped, so ~~stalls and~~ people come in near-white (`aGarb`, `aSkin`, `aPRO`); ShaderMaterials
    (water, sky, glow) have no glTF form. Good for a look at static architecture, not a pipeline. The exporter also
    drops a roughness map that has no matching metalness map. *Compensated 2026-10-05 for the library:* a library
    material keeps its name in the glTF extras (`lib`, `fam`), so `godot/krator/kmat.gd` rebuilds it from the build's
    pack (`tex/pack.json` and its maps) as `library.gdshader`, with roughness, normal, specular and the break-up.
    *Correction and compensation 2026-10-05:* the white stalls were the spike exporter's fault, not glTF's: three
    r128's `getX()` does not scale a normalized 8-bit colour, so the catalog's sRGB bytes clipped to white (Iziz's
    colours were washed out the same way). Fixed. Instancing now crosses: the exporter writes
    `EXT_mesh_gpu_instancing` (per-instance TRS and `_COLOR`), and since Godot 4.5 has no importer for it,
    `godot/krator/gltf_instancing.gd` (a `GLTFDocumentExtension`, also an editor plugin) makes MultiMeshes:
    Girder's region went from 21 to 18 MB, Iziz's from 33 to 12. Only the life layer's attributes stay lost.
11. **Godot 4.5's runtime `GLTFState.get_scene_node()` returned null for most nodes;** extras are mapped by node name instead.
12. **The atmosphere's lamp records** carry position and hours only: range, colour and energy are guessed. Halo gain
    needs retuning under a tonemapper. ~~`mist`'s `curve` layout is not stated~~ (it is, in the record's own `note`:
    radius from the origin at 64 even bearings). The weather state machine, fireflies, moths, the flag shader and
    the fountain jets are not ported. *Compensated 2026-10-05:* a lamp record names its halo (`glow`) and colour, and
    says three gives it no light. The halo's own hours (`on<0` dims by day, `on=0` always) are written into
    `core/atmos/GODOT.md` as `atm_glow_lit`; the plain `atm_lit` was right, and moths use it. The weather is ported
    to the `Atmos` autoload and matches the JavaScript on every vector (`godot/tests/atmos/`), and drawn: rain as
    camera-riding particles, the bolt and its flash (`godot/krator/weather_fx.gd`).
13. **Yuni's records import cleanly** (1770 buildings, 1842 doors, 6841 windows, 2591 lights, one compound's rooms,
    walls, furniture and nav links), and they say their frame. Gaps: no meshes (a second route is needed), MultiMesh
    instances cannot hold tags (doors and windows need a side table), wall openings need cutting, light units differ.

14. **The page's look as data** (2026-10-05, `biomes/GODOT.md` "The stage"): every export now carries `stage`
    (lights, fog, tonemapping, sky panorama, ground look) and `godot/krator/stage.gd` applies it, so the spike
    starts from the page's light instead of its own. Side by side from one camera (`godot/tools/compare_shots.py`),
    what still differed and is fixed: core/lod's render copies reach the glTF beside their originals (the importer
    drops them; the exporter should), instanced primitives tile their maps in world units (three's `applyWorldUV`,
    now a `library.gdshader` mode), no tangents in the glTF (a derivative frame), Godot's ACES scaling, the
    Compatibility renderer's colour space (`godot/README.md`). Open: the spike's shadows and specular are Godot's,
    not three's; Yuni's records case has no meshes to compare. *After main's atmos work (2026-10-05):* a page's
    `scene.environment` (the skylight) is in the record and Godot reflects the panorama for it; Girder's braziers
    burn on the page and sit dark in Godot (an unlit glow family not crossing: to find); Iziz's library pack holds
    only the two fauna sheets and its materials carry no `userData.lib`, so its export case takes no pack yet.
    *Later the same day:* the braziers' flames did cross (unlit, orange); what the page shows and the glTF cannot carry
    is its halo cloud (`81-glow.js`, a Points ShaderMaterial) and the night light volume its own shaders read. Girder's
    lamps now cross as data (`_api.lamps`, `lamps.json`, `krator/lamps_import.gd`: halos on `halo.gdshader`, the nearest
    32 as OmniLight3D; `compare_shots.py girder --hour=21` shows them burning and lighting the hall). Still open there:
    Godot's night is far darker than the page's (the page's night ambient and moonlight are not in the stage record) and
    its halos are fainter (gain 1.0, to tune against the page). The exporter skips core/lod's render copies at the source; a region's sky panorama starts at the
    region's edge, not the terrain's (Iziz: 80 m, was 530 m); the wave field is ported (`core/atmos/GODOT.md`). Iziz's
    pack waits on Iziz adopting the material library, which the Ancients re-vendor session gates (TODO.md, Port: next).

**The spike on a real GPU (2026-10-16, Travis's machine, Godot 4.7.2, Forward+; `godot/CHECKLIST.md`).** The headless
pre-flight passes on Windows (`krand_test`, `atmos_test`, `--check`: five cases, no script errors).

15. **hyperjungle.** Leaf cards cut out (1a), the right way up (1b), sway and lean together (1c), prism gum iridescent
    (1d); 30 to 60 fps with the whole tile in view (1f). Found and fixed the same day:
    - ~~the tile came in drowned~~: the page hands the biome no `waterH`, so the export wrote the core's default sea
      (y = 0) over a floor at -20 to -27 m, and the importer laid one sheet across the tile at the wet cells' mean.
      The page now hands in its brook (`45-host-stage.js`), and `kdata.gd` builds a quad per wet cell at its own level.
      Other kits whose floor dips below 0 without a `waterH` would export the same sea: check before their tiles.
    - ~~pale species grow brown limbs~~ (on the page too): the "pale" limb map was painted in ironbark's browns, so the
      limb tint (bole colour / map mean) clipped at white and ghostwood and baobab limbs rendered as raw brown streaks
      under pale boles. Now each hero's limbs wear its own bole's bark (`limb0`..`limb5`, the bole tint), at the
      bole's tile (the library's bark where the page has its pack), and each young tree's trunk wears its species' bark too
      (`saptrunk0`..`saptrunk5`): on the shared limb map a young ghostwood grew a red-brown trunk.
    - the slice held one prism gum hero and a ghostwood sapling: the tile is now [-750, -450, -390, -90] (a ghostwood
      and a gate baobab hero, saplings of all six species).
    - ~~the young ghostwood's leaves read dark and its twigs stuck straight out~~ (1a): the dark look was the water
      sheet; the twigs were two importer faults. The browser's PNG encoder stores a cut-out's clear texels black (the
      page fills them grey, `BIO.alphaTex`), so Godot's mipmaps outlined every leaf and stroke in black: `kdata.gd`
      refills them with the solid texels' mean. And scissored cards had no antialiasing: `foliage.gdshader` now uses
      alpha to coverage under the project's MSAA, so the thin twig strokes thin out as on the page. Godot's leaves
      are still a little flatter (less of the page's darker inner shading).
16. **rift.** No holes at range (2a), but the whole tile changed LOD at once: it lies inside one 1.2 km LOD chunk, and
    three switches per chunk too. Done in the importer (`biome_import.gd`, 2026-10-16; each item cell keeps its own slice of the core/tags records, a
    bucket's records stay on one node above its cells, and `world_import.gd`'s chunk-placed nodes keep the chunk's widening): each LOD-chunked item's
    instances are split into 150 m cells by position, and each bucket's connected pieces by centroid, one node per
    cell at its centre, ranges widened by the cell's half-diagonal (106 m, was the chunk's 849 m). The rift tile is
    now 175 item nodes and 47 bucket nodes over 12 cells (51 items, 9 buckets before), the same 48,432 instances
    and 186,920 triangles; shots flying out from 1,100 to 1,340 m show the far cells go to impostors first and the
    near ones follow. To recheck on the real GPU. The irid frill trees' frills
    work; the irid bark is not clearly right (2b, to compare against the page side by side). The far impostors keep
    their colours (2c) but are often massed wrongly: to look at (pack `c2-rule`, `bark.gdshader` mode 3).
17. **girder.** Library textures look right (3a); stalls and furniture keep their colours (3b). The friend's Voth route
    (3d): he had Claude do it and does not remember how, so section 1's field report stays unknown. The editor import
    route (3c) is next.
18. **iziz.** Lamps, halos, braziers and smoke at 19:30 (4a: the slice has no wall, so no searchlights); lights and
    sky follow the hour across dusk and dawn (4b); rain looks right (4d); halos and night look fine (4e, 4f), though
    the region is sparse: the 160 m box round (0, 0) brings in almost no buildings, so a wider or moved box (with a
    wall section) is wanted before judging halos against buildings. Fixed the same day: ~~no fog banks (4c)~~, the
    spike never switched the environment's volumetric fog on, which FogVolumes need (`spike.gd` now does when a case
    has any; to recheck); ~~Shift+W~~ for the weather also moved the camera: now `F3`.
19. ~~**yuni.** Opens as intended (translucent building boxes, doors and windows as small panels, the compound's rooms
    as open-topped boxes), but it cannot be judged by eye: there are no meshes, and a running game has no inspector
    for the metadata (5a to 5c unchecked). Wanted: an in-game click readout in the spike (the record under the
    cursor), and a scripted nav check (`bld_00005`: a path from one room to another through a door link) that prints
    pass or fail, so this case needs no editor work.~~ Done 2026-10-18 for the nav check: Yuni fills core/export's
    `interiors` section (`settlements/yuni/src/77-export.js`; `core/export/README.md`, "Interiors"), the `world-yuni`
    case builds every planned interior under its building (`krator/world_import.gd` on the spike's own builder), and
    `godot/tests/export/yuni_interiors_test.gd` paths from one room of `bld_00005` to another through its door links
    and the yard, with the links removed as the negative; it prints pass or fail and exits with it. Still open: the
    in-game click readout. Meshes for Yuni wait on its second route (gap 13).
20. **Fauna motion (2026-10-16).** The core's `anim` kind moves in Godot: `shaders/lib/anim.gdshaderinc` (orbit, flit,
    walk; wings, legs, billboards; `anim.gdshader`, and `anim_add.gdshader` for the additive motes), each instance's
    path radius and `aP1` packed by both importers. Its twin `krator/kanim.gd` matches `BIO.animHook`'s own GLSL run on a
    GPU (`tools/anim_golden.py`, 72 cases; `tests/anim/anim_test.gd`), and on the hyperjungle tile a butterfly pinned at
    the same clock (`--clock=T`, new) stands on the same pixel in the page and in Godot at 100 s and at 103 s. Not
    ported, because no shader holds their motion: fauna a kit moves on the CPU each tick (`BIO.dynamic`: eastabyss,
    sedesert's deer, swifts and striders, Shade), which export a snapshot; walkers of the `anim` kind (their host moves
    them); swbay's and nwbay's flocks (`anim-phase`), which no export carries. Those want their motion baked to data
    (keyframed paths, as Stage 5 plans for the sim's tasks) or their ticks ported to GDScript.
    *Baked, the same day* (`biomes/GODOT.md`, "Motion"): one mechanism, no kit's tick ported. The export pins the BIO
    clock on a grid (10 Hz by default), calls every tick the kits registered, and keeps each moving instance's matrix
    (and any per-instance attribute that moves) as a track on its item (`motion`; world.glb: the node's
    `extras.krator_motion`, arrays as accessors). An instance whose kit declares its period (sedesert's walkers: deer
    and coyotes) keeps one period and replays exactly at every clock; the rest keep a 120 s loop cross-faded (a
    smoothstep) over 2 s, exact between clock 0 and 118 s. `krator/kmotion.gd` replays it into each MultiMesh's
    buffer from `Atmos.t`, attached by both importers; `shaders/anim_phase.gdshader` draws swbay's and nwbay's beat
    (their flocks moved onto `BIO.dynamic`). Proof: `tests/motion/motion_test.gd` against the page's own ticks at nine
    pinned clocks (`tools/motion_golden.py`: sedesert's buck with antlers and legs and four swifts, four of swbay's
    soarers; on the grid to float32, between frames within 1.6 cm, the buck at 1000 s within 2 mm; five negatives),
    `core/biome/test-motion.js` (the bake, the purity check, the page restored), and sedesert's buck and herd on the
    same pixels in the page (`?t=`) and the spike (`--clock=`) at 100 s and 103 s. The core now takes core/host's
    motion time as its clock (`KHOST.host.clock.t`), so a page pinned with `?t=` pins the deer and the foliage too
    (before, `BIO.WIND.t` kept counting from load while the ticks read the pinned clock). *The stateful movers posed
    from the clock, the same day*: sedesert's walker is a core module (`core/biome/36-core-walker.js`: `BIO.walker`,
    `BIO.walkAt`, `BIO.walkLoop`; `core/biome/test-walker.js`), opt-in for a build. swbay's herd and stalker walk a
    loop laid out at build (their period declared), hyperjungle's striders are walkers with grazing stops on one
    `BIO.dynamic` mesh (no longer a baked item) whose gait is the `aP1` channel, and swbay's and nwbay's swimmers moved
    onto `BIO.dynamic` (each pod's circle its period). No mover in swbay, nwbay or hyperjungle is refused now; the
    golden gains swbay's herd and stalker and three striders (on the grid to float32, the gait in `INSTANCE_CUSTOM.x`
    exact, the periods holding at 1000 s within 4 cm). Open: eastabyss, Shade (vendored copies) and
    nwbay are not re-exported yet; Iziz's and Ys's vendored copies of the hyperjungle and nwbay fauna still run the old
    code (both already drift from upstream: a re-vendor). A loop's fade glides fast fliers across the gap between the loop's end and its
    start; a per-instance loop length chosen where the path nearly closes would shrink it. The player runs on the CPU
    (fine for a tile's hundreds; a world's thousands want it in the vertex shader).

What M4 needs first, on this evidence: ids and tags on biome records, the terrain bake, the kit hooks as core
material kinds with `swayW` as data, then fauna animation. (After the 2026-10-05 compensations: ids and tags, the
bake and fauna animation are what is left; `core/tags/PROPOSAL.md` drafts the first.)

The project, as it grows (Godot 4.x, Forward+; Compatibility only if a web export is wanted), in `godot/`:

- `addons/krator/`: the importer (Phase 4), the tag metadata, collision from `-col` and from the carver's
  list, `visibility_range` from the LOD records;
- `autoload/Atmos.gd` and the global shader parameters (`core/atmos/GODOT.md`);
- `shaders/` (Phase 3);
- `biome/`: the tile generator, a port of `core/biome` placement on `core/rand`, tested tile for tile against
  exported golden tiles (`biomes/GODOT.md`, "What a port is tested against");
- `sim/`: the agent runtime (Phase 5);
- `tests/`: the golden-vector tests of Phase 2 and the tile and trace comparisons.

Done when: a tile exported from a biome kit and a settlement load, stream and run in one scene, and the
golden tests pass in CI.

### Before an export: textures delivered but not wired

Library sets the owner has delivered but no build has re-packed yet. An export reads a build's packed `tex/`, so each of
these must be re-packed (`python3 tools/textures/pack.py <build>`), rebuilt and verified before its build is exported:

| Set (delivered) | Build to re-pack | Note |
|---|---|---|
| `library/ground.travertine.white` (2026-10-15, dry pools) | `biomes/geyser` (`ground.tufa`) | the redo without painted water |
| `library/hide.sleek` (2026-10-15, neutral grey) | `kits/fauna` (`sleek`) | drop the family's mute if it has one |
| `patterns/islander/storyboard`, `patterns/islander/gable-east-b` (2026-10-15) | `kits/islanders` (`patStory`, `patGableE2`) | |
| `patterns/common/grime-streaks` (2026-10-15) | not wired anywhere yet (the break-up hook's `grime`) | 20 x 8 cells, dark on white |

`core/materials/PROMPTS-NEEDED.md` section 0 has the same list. Strike a row when its build is re-packed.

### Before an export: what Voth's in-page pin and inspector read that the export must carry

On 2026-10-16 the city page's pin and inspector were made to work inside the cantons (`settlements/voth/targets/voth-city/
58-vc-tools.js` `VC.pickInterior`, `97-vc-host-take.js`, core/host's `take({pick})`). The picking itself is [web] and is
not ported (Phase 6: Godot raycasts against colliders natively, and its cutaway is [G native]). What it reads is [G data],
and Voth's export case (none yet; Phase 7) must carry it, or Godot's walker and inspector will not have it:
- **The rooms as tagged records.** The page's inspector names a canton room from `VC.INT.cantons[cn]` directly (its
  `name`, `bpKind`, `kind`, `decor`, `storey`, rect, `y`, `h`, `tallTo`; the census row of its kind), not from the tag
  registry Phase 1's `93-host-inspect.js` and Godot's inspector read. Register each room, hall and exit as a `core/tags`
  record (class `room`, the blueprint's sheet name as its name) so the export and the record-driven inspector name them.
- **The interior's floors, flights, walls and exits** (`P.floors`, `P.flights`, `P.boxes`, `P.tunnels`, `P.suite.exits`):
  KWALK's floors and solids today; Godot's walk collision and nav (Phase 5) take them as data, so a pin dropped in the
  throne room stands on its floor there too. The exits' tunnels run out to the tiers' real faces (`40e-vc-palace-doors.js`
  `VC.faceOut`), which the export must keep: the stack records alone put them 20 to 60 m inside the stone.
- **Godot's cutaway must cut the pick too.** The three.js raycast ignores clipping planes, so the page filters hits above
  the cut by hand; a Godot cutaway done with a shader clip has the same trap (hide the storeys above as nodes instead).

## 5. Disposition by module

| Module | Tag | Disposition |
|---|---|---|
| `core/biome/` 10, 20, 40 | [G data] | port placement to GDScript (Phase 7); stays the reference generator |
| `core/biome/` 30, 35 | [G shader] | foliage, bark, fauna shaders in the library |
| `core/biome/42-core-export.js` | [G data] | folds into `core/export/` |
| `core/biome/43-core-export-host.js` | [web] | `BIO.download()`, split out 2026-10-03; moves to `core/host/` |
| `core/atmos/` 0, 0p, 4 | [G data] | the autoload; presets as resources |
| `core/atmos/` 1, 2, 3, 5, 6 | [G shader] / [G native] | per the table in `core/atmos/GODOT.md` |
| `core/atmos/7-cull` | [G native] | retire |
| `core/atmos/8-export` | [G data] | folds into `core/export/` |
| `core/lod/` | [G native] | keep for preview; no port |
| `core/materials/20-textures.js` | [draw] | the painter set behind `TEX.def`; what it paints becomes records or bakes |
| `core/materials/22, 68, opt/69a` | [G shader] / [G native] | material table plus the world-UV shader |
| `core/sockets/37` | [G data] | socket declarations and packs as data |
| `core/sockets/38, 80` | [draw] | symbols and signs bake to PNG |
| `core/terrain/36-core-carve.js` | [G data] | export floors and blockers; first Godot order item |
| `core/hazard/` | [G data] | hazard records (`registry.hazards`, `krator-hazard`) to one `Area3D` per record and a `KHazard` autoload: the mapping is `core/hazard/GODOT.md` |
| `kits/interiors/` core | [G data] | already pure; add the export; port the planner later if rooms are to be generated in Godot |
| `kits/interiors/` demo, views | [web] | host shell |
| `kits/catalog/` entries | [G data] | export entries; the `mk*` geometry kit is [draw] and exports as meshes |
| `kits/catalog/` runtime and bundle (`krator-furniture-runtime.js`, `furniture_bundle.py`) | [draw] | the preview's batch; the exporter builds pieces through the same core (Phase 4) |
| Builds' furniture glue (`89y-hl-furnish`, `66-locus-furnish`, `53-furnish` x2, `91f-furnish`, `F.furn`) | [G data] + [draw] | split into `core/furnish/`'s placement pass and a per-build draw adapter (Phase 2) |
| Girder `56-interiors.js`, `83-walk.js` | [G data] + [web] | the per-building set items move to the placement pass; walk mode is [G native] (Phase 6) |
| `kits/catalog/` sheet, hover, polygon | [web] | host shell |
| `kits/post-apoc`, `kits/ringsea` | [draw] + [G data] | builders export as meshes; their `92-camera.js` goes to the host |
| `kits/ancients` and lineage | [draw] + [G data] + [G shader] | split builders (section 3.2); `MAT`/`TEX` onto Phase 3; `targets/` are data already |
| City placement painters (`85-city-paint` in Iziz and Dalab, `85-er-paint`, `85-rk-paint`) | [G data] + [web] | placement onto `core/mask/` (Phase 2); the canvas stays only for the preview's ground texture |
| City build passes (`90b-city-build` in Iziz and Dalab) | [G data] + [draw] | split; provisionally mis-tagged [web] |
| Voth lineage life layers | [G data] + [web] | Phase 5 |
| `core/charactermodels/` `10-rig.js`, `data/` | [G data] | records, morphs, strangers, peoples, clips, posture: twinned by `godot/krator/character/kchar.gd` (golden-tested) |
| `core/charactermodels/` `50-figure.js` | [draw] | the three.js figure; `kchar_figure.gd` is its Godot twin. Becomes the citizens' embodiment (Phase 5) |
| `core/charactermodels/` labs (`90-editor.js`, `92-animlab.js`) | [web] | the preview's tools; the Cosmetic Lab is the start of the player character editor |
| `21-sky.js` (11 copies) | [G native] + one [G shader] | sky preset in `core/atmos` |
| `gallery/`, `host/`, `host/WorldMenagerie/` | [web] | out of scope; the gallery stays the preview's front door |
| `settlements/ys` layout, shore lattice, NAV, ground stamps (`targets/city/84b, 87, 87b, 87c`) | [G data] | records and Float32 grids already; the `kind:'paint'` stamps are polygon fills read by signed distance, so they place nothing from a canvas and move onto `core/mask` unchanged |
| `settlements/ys` Hykkousoi shell kit and its 93 pieces (`src/61-66`, `70-79`) | [draw] + [G shader] | export as merged buckets (the biome export's shape); eight `fbm` painters bake to PNG; one hook (`hkNacreHook`) is one `.gdshader`. Growth (`hykAccrete`, `hykBridge` runners) decides placement inside draw code: split |
| `settlements/ys` furniture frame (`35-furn-frame.js`, `66-hyk-furniture.js`) | [G data] + [draw] | a seventh copy of the furniture glue with its own piece and placement records; onto `core/furnish` with catalog-shaped entries (Phase 2) |
| `archive/`, `wip/` | none | untouched |
| `tools/scale-model/` | [G data] | the world's heightmap source; feeds `core/terrain` |

## 6. Rules for new work, from now

These go into `README.md`'s design rules and `check_port.py` as they become enforceable:

1. No `document`, canvas 2D, `requestAnimationFrame` or input handling outside `core/host/`.
2. Random numbers and noise come from `core/rand/` only (`KRAND`; it exists since 2026-10-02). Existing builds
   keep their copies until their reseeding event; new placement passes never draw from them.
3. Ground height comes from `core/terrain/` only.
4. Everything placed is registered in `core/tags/` with its class and tags, before it is drawn.
5. A builder takes a record and draws it; it does not decide where it goes or what it is. Placement is a
   pass that writes records; drawing is a pass that reads them.
6. Textures are `TEX.def` records or PNG bakes. Materials use the shared vocabulary.
7. A shader hook names its library shader and reads only presets and global uniforms.
8. World rules are data: factions, schedules, activities, capacities, routes (the README's rule).
9. Any new `core/` module ships a node test, and a GDScript twin when Godot must run the same algorithm.
10. New builds take `core/host/`, `core/rand/`, `core/terrain/`, `core/tags/` and `core/export/` from the
    start; a build without an export is not finished.
11. A new `core/` module ships with its first consumer, in the same session: a build that uses it on a page
    that is built, baselined and checked (2026-10-02). `core/walk`, `core/sched` and `KRELIEF` were written ahead of
    any user and still have none; each gets one, or is left alone, before anything is added to it.

## 7. Risks and the calls already made

- **Determinism across engines.** JS doubles and GDScript floats differ; `Math.sin`-based hashes are not
  reproducible. The call: integer PRNG and integer hashes (Phase 2), tolerance-based golden tests for
  anything that touches trigonometry, and the three.js export as the reference rather than bit equality.
- **Bit-exactness is proven in node and Python, not yet in Godot.** `krand_test.gd` is the spike's first job.
  If Godot's JSON reader, `floori` or integer behaviour surprises, the fix lands in `krand.gd` and `test_rand.py`
  together, and the vectors do not change.
- **Moving rubble.** Replacing a build's PRNG changes that build's world. Do it one build at a time, with
  a before and after screenshot set, and accept the change; do not try to keep the old streams alive.
- **Colour space.** The biome export is linear, the atmosphere export is sRGB (each says so). The unified
  export (Phase 4) carries one `convention.colour` field per table and the importer converts once.
- **Scale of canvas painters.** About 700 painters is too many to rewrite. Bake by default; only promote a
  painter to a `TEX.def` kind when several builds share it.
- **Three material systems.** Do not merge them in three.js. Write adapters onto one export vocabulary and
  leave the pages as they are.
- **The life layers are big and bespoke.** Phase 5 is the largest single piece. Start with Voth's citizens
  (routes, schedules, the door-transit rule) and prove the data shape before touching ships and the arena.
- **Renderer.** Forward+ is assumed. If a web export of the Godot project is wanted, the sprite fallbacks
  in `core/atmos/GODOT.md` apply and `GPUParticles3D` features need checking per version.
- **Unique trees** (Travis, Oct 2026). Godot grows the flora at run time and ports no builder, so a tree is
  by default one of K baked variants of its species, placed by a ported placement pass. Hero trees, built
  unique by the kits' hero builders, stay as an opt-in: a placement record marked `hero` by a site whose
  architecture is fitted to its trees (Mav's Refuge) or by a hero zone (hyperjungle's hero disc) is baked per
  tile and streamed as a mesh, under a per-tile budget (`biomes/WORLD.md`, "Hero trees: an opt-in").
- **What is not worth porting.** The gallery, the LAN host, the Menagerie, the verify harnesses and the dev
  tools. They are the preview's tooling and stay in the browser.

## 8. Milestones

| Milestone | Proves |
|---|---|
| M1 audit | `PORT-INDEX.md`, a `PORT.md` per build, `check_port.py` running (Phase 0). **Done** |
| S spike | `krand_test.gd` passes in Godot; one biome export and one atmosphere export open in a Godot scene; the importer's gap list is written here (Phase 7, "The spike"). Comes right after M1. **Underway 2026-10-05:** `krand_test.gd` passes; five exports open headless with gap lists ("The spike: first findings"). **2026-10-16:** the GPU run (Forward+) is underway: hyperjungle, rift and girder checked (findings 15 to 17) |
| M2 shell | one `core/host/`, no camera/probe/inspector copies left, hashes or screenshots unchanged (Phase 1) |
| M3 substrate | `core/rand`, `core/terrain` field, `core/tags` with node tests and GDScript twins; `core/furnish` in the six furnished builds; `core/mask` under the four mask-placed cities (Phase 2) |
| M4 first tile | a biome kit's tile opens in Godot from `core/export` with materials and tags (Phases 3, 4, 7 start). **Done 2026-10-13:** sedesert's 300 m tile (`godot/data/world-sedesert`): 7,280 instances each with its uid (recomputed in GDScript from the glb, 0 mismatches), every material and map resolved (18 library maps by reference), the terrain the page's field (probes agree to 3e-12 m); `godot/tests/export/world_test.gd` |
| M5 first city | Iziz exports and opens: buildings, atmosphere, terrain, interiors (Phase 4); Girder's furnished rooms open from the `furniture` export; Iziz's export uses the `KRATOR_EXPORT` record shape and the library's city sets. **Iziz done 2026-10-13** (`core/export/README.md`, "Iziz"): a district inside the south gate (`godot/data/world-iziz`) opens from `core/export` with its buildings, doors, windows and lamps on the record shape, the kit's item sets (2,158 uids recomputed in GDScript, 0 differ), its materials on the library sets with their hooks, the sampled ground and the atmosphere (`tests/export/iziz_test.gd`). Open: interiors (Iziz has none), Girder's furnished rooms from `furniture` (waits on `wip/furniture-indexed`) |
| M6 first settlement | **The isle demo (`settlements/isle-demo`), since 2026-10-18 (ROADMAP section 11):** its two towns open in Godot from the canonical export under the build's profile (terrain as a field, city, buildings, fixtures, interiors, furniture, sim), their citizens drawn as `core/charactermodels` figures from their records and playing the clip mapped to each activity, the trade route's books balancing after a replayed week with one town abstract. Voth's 53k citizens are the scale test after it |
| M7 one world | a region streams in Godot from the scale model's terrain with its settlements at 1:1 between them (Phase 7, `biomes/WORLD.md`). **The case is `openworld/oidong-highrift` (the owner, 2026-11-16: "set up oidong/high rift/strongbow as a godot test"), in place of the isle demo's region. Proved 2026-11-16** (`godot/data/world-oidong-highrift`, `godot/tests/export/oidong_world_test.gd`, Godot 4.7.2 headless): <ul><li>**It streams:** a camera walks the Sultanate's road from Longsong to Strongbow (481 km, 242 steps of 2 km) through `krator/world_stream.gd`; every one of the road's 46 chunks (16 km, its ground every 64 m and the records standing in it) loads under it and is freed behind it, at most 8 held; each chunk's drawn ground passes through the page's samples and neighbours agree on their shared edge.</li><li>**Its settlements open at their own places:** Longsong in full (the Xanadu kit's pieces as buckets, its flora as items, its bridge), the Order's three houses in massing (a box a building, as the page draws them past 4 km), Strongbow's site (its ground and flora; the arcology is `settlements/strongbow`'s), each with its records resolved and its materials and maps.</li><li>**The roads join them:** 4 links site to site and 20 village roads to their sites or onto a trunk.</li><li>**The books:** the valley's books balance after a replayed week (25 settlements, 425 goods' books, every residual the page's).</li></ul><ul><li>**A floating origin** (2026-11-16): each case is written about its own origin (core/export README, "origin"; core/world 94: the flora's floating origin at a place, the box's centre for a chunk), its ground built about it; the stream moves its own origin with the camera every 4 km, so every chunk it holds stands within 39 km of it (91 moves along the road). The Order's houses' 120 buildings, 120 to 532 km out, stand on their records' positions to 0.2 mm (held as float32 in the region's frame: 2.7 cm off).</li><li>**The flora's uids:** each pool of the open world's flora (core/world 85) is a core/tags item set in the region's `flora` part, registered when the export reads it; every plant's uid is recomputed in Godot from its translation and the case's origin, bit for bit (4,134 plants in 105 sets).</li></ul><ul><li>**Strongbow's arcology at its site** (the owner, 2026-11-16: "far detail"): `kits/ancients`' `strongbow-today` page, exported from `settlements/strongbow`'s own branch (`claude/keen-swanson-68a311`, its worktree) as the page draws it from 3.5 km (core/lod's drawn copies: 336k of its 8.2M triangles, 18 MB), its lip 150 m in front of the pin, the page turned to face west, on the region's ground cut to its face (`openworld/oidong-highrift/src/48-world-site.js` OHR_CUT, the owner: "carve it" and "make sure this doesn't result in water flowing uphill"): a pad at the lip's level behind it (Strongbow's top: the page draws no plateau of its own there; falling 0.5 m to the lip), the 900 m step behind its cliff, its floor and a gorge falling 0.4 % west until the scarp meets it 8 km out; it only lowers, keeps 500-900 m off every channel, and `tests/test_cut.py` proves it drains (no water stands where it replaces the land; the cut holds a sixth of the land's water there; no river point moves; negatives). The ground stands within a few metres under the page's plateau and floor (negative: unturned).</li></ul>Owed: the page's own core/tags registry, so its pieces name records; the page re-exported once its branch is merged. Written by `openworld/oidong-highrift/tools/godot_case.py` (core/world 94) and `tools/export-sim.js` |
| M8 walk the road | the one world plays in Godot, on the owner's GPU, not only in headless tests (the owner, 2026-11-16: "Yes, plan M8"). **The case is M7's, `openworld/oidong-highrift`.** <ul><li>**A scene you can walk** (`godot/walk.tscn`, `krator/world_walk.gd`): KratorWorldStream round a walker (a CharacterBody3D) and a third-person camera, the sun and sky from the case's atmosphere, WASD to walk, a key to ride and one to fly; the stream loads round the walker and rebases its floating origin with it (the walker and camera carried across).</li><li>**Collision from the export:** every chunk's and place's ground as a static body (the importer's ground mesh, about the case's origin), the places' buildings (buckets) and Strongbow's page as trimesh bodies; flora and massing without.</li><li>**The proof, headless** (`godot/tests/export/oidong_walk_test.gd`, each check with a negative): a walker driven along stretches of the Sultanate's road (out of Longsong, the valley's middle, the last climb to Strongbow) keeps its feet on the ground (never under it, never falling), stays on the road, comes through every rebase without a jump, and walks Strongbow's plateau to its lip; negative: the same walk without collision falls through.</li><li>**The proof, on the GPU** (the RTX lane, `harness.py lock --lane rtx`): the same drive rendered, frame time (mean, 95th percentile, worst) and hitches (frames over 33 ms) per stretch and per chunk load, written as `godot/PERF-road.md`; the first numbers say where the work goes (threaded loading, LOD, draw calls).</li></ul>**First results (2026-11-17):** the headless walk passes (5 km a stretch, one rebase each, the largest jump 3 cm; Strongbow's top reached 62 m behind its lip at the lip's level; with no collision the walker falls 1,551 m); on the RTX 5060 at 1600x900 frames are 1.2-1.4 ms mean, 1.5-1.8 ms at the 95th percentile, and every chunk load is a 580-890 ms hitch on the main thread (`godot/PERF-road.md`). The walk found that Strongbow's page draws no plateau of its own (its far ground, left out of the export): the region's ground is its top, cut level with the lip. **Loading off the main thread (2026-11-17):** a worker thread builds each case (380-1,500 ms) and the main thread attaches it in at most 1.2 ms. The hitches left (8-21 a 3 km stretch, 170-360 ms the worst, up to 2.9 s in another run) are none of the stream's: `road_perf.gd` finds no pipeline compilation in any of them, only 4 within two frames of an attach, and the walker's physics at most 2 ms; they vary run to run on a machine other jobs share, the window in the background. Owed: profile them on a quiet machine (Godot's profiler, vsync on). **The seam (2026-11-17):** a place's square stands on the chunks' 64 m lattice and its ground's edge is stitched to the chunk's cell edges, so the walk crosses into Strongbow's square with no step-up. Owed too: the draw calls on Longsong's stretch (14) read against its items' LOD ranges (the drive heads away from Longsong, so its village may simply be behind the camera). Then M9 the valley alive (caravans on the road, Longsong's people: Phase 5) |
| M9 the valley alive | the one world's economy moves in Godot, as the page's books say it does (Phase 5; the owner, 2026-11-17: "Yes, plan M9"). **The case is M7's.** <ul><li>**Step 1, the roads' traffic** (`krator/valley_traffic.gd`, `KratorValleyTraffic`): every carrier of the valley's week (`sim.json`'s log: each `trade out` and its `trade in`, by route and carrier) on its road, the sim's routes mapped onto the index's road lines by the settlements' places and a shortest path over the road network (Longsong to the Singing Gjar by the Caldron House and the Mirror Grange; the Xanadu caravan on the map as far as Strongbow's lip, beyond it down the elevator, off the map); drawn round the walker in `walk.tscn` on a sim clock; checked headless (`tests/export/oidong_traffic_test.gd`, each check with a negative): every departure pairs with its arrival, every route lies on the roads, a carrier stands at its origin when it leaves, on its road between, at its destination when it lands, and on the ground. **Done 2026-11-17:** 489 trips (463 landed within the week, 26 under way at its end) on all 25 routes, laid on the roads (the network split at 20-odd junctions, the settlements as hubs); every landed trip leaves from its origin's end and lands at its destination's (to 0.00 m), on its road between (0.02 m), the fastest at 1.07 m/s; 15 carts round Longsong at day 1, 02:00 on the stream's ground.</li><li>**Step 2, the people:** the towns run at the abstract level in the valley, so the export carries no motion for their people; Longsong at the detailed level (core/simulation's levels) exports its actors' motion (`KSim.pose`, as Dhelv and the isle demo do) and its people walk its streets round the walker.</li><li>**Step 3, the live clock:** the GDScript twin of the valley's tick (core/region 50) so the week runs in Godot itself and its books match the page's, not a replay.</li></ul> |

**The must-pass set** (ROADMAP section 11, item 2): sedesert's tile (M4), Iziz's district (M5) and the isle demo's two
towns (M6). Each has an export profile, the sections it must fill, and the nightly fails it on a stubbed or missing
one. Every other build is preview-only until it meets a profile of its own.

M1 to M3 are repo hygiene and can be done without Godot installed. The spike is the first point where the Godot
project exists. **M4 no longer waits on M2 and M3** (2026-10-02): a biome tile needs the biome export, which exists,
plus what the spike finds missing. M2 (the shell) is narrowed to the biome kits and one settlement per lineage, and
can follow M4. M3's modules each land with their first consumer rather than as a set. Everything after M4 is
iteration on the same pipeline.
