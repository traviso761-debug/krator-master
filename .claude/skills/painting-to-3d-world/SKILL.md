---
name: "painting-to-3d-world"
description: "Turn a painting, concept sketch, or reference photo of a place into an explorable, procedurally generated 3D world (Three.js, single self-contained HTML file) — city, village, fortress, valley, coastline, ruin, camp, anything with a landscape and structures. Use this whenever the user shares an image of a place and wants to \"walk around in it\", \"make it 3D\", \"build a model\", \"explore it\", \"turn it into a game level\", or asks for landscape/architecture/terrain generation from art. Also use it for follow-up passes on such a world (detailing, vegetation, textures, animation, fixing overlaps, adding landmarks), even if the user doesn't say \"3D\"."
---

# Painting → explorable 3D world

You are building a **procedural generator**, not a static model. The image is a reference for massing, palette, silhouette and mood; the code rebuilds the world from rules + a seed on every load. This is the right product: it survives revision, it scales past what's visible in the frame, and it ports to a game engine later.

Deliverable: one self-contained `.html` (Three.js from CDN, all textures procedural), with preset camera views, orbit/pan/zoom/WASD controls, and an on-screen error panel. Verify every version in headless Chromium before presenting it (see `scripts/verify.py`).

> **2026-11-29 Transition Ruling (HTML Refresh → Godot `.exe` Viewing Host & Great Biome Port):** The Stage 8 all-builds rebuild is the **final full `.html` refresh** (preserving porting fidelity); standalone `.html` viewers then retire in favor of a **single packaged Godot `.exe` viewing host** for all builds. Every biome ports to native Godot 4.7.2 at `>= Oidong / High Rift` quality with denser canopies, thicker 3D foliage (zero "stick plants"), **all stages of plant growth** (seedling → sapling → juvenile → mature → ancient/emergent → snag/deadfall), open-world chunk scaffolding, and an **automated check guaranteeing 100% of biome features (travertines, prismatic springs, etc.) appear on the open-world map**. Standalone settlements port only when seated onto a cut open-world slice with live sim & economy (`Oidong/HR → Xanadu → Catch/Bowl → West Rift`, plus border-annealed testbeds → One Grand Planetary Sim).

## How this skill grows (read before adding to it)

This file is a reference, not a log. It was 164 KB of "lessons from" sections in 2026-10, and the same lesson was
written three to five times by sessions that could not read it all (CORE-IMPROVEMENTS item 18). So:

1. **A session's lessons go first into its own notes** (the build's `KNOWN_ISSUES.md`, `PLAN.md`, a side session's
   notes folder), not here.
2. **A lesson seen twice becomes a check request, not a third paragraph.** Add it to `CORE-IMPROVEMENTS.md` (or the
   module's `PROPOSAL.md`) as a tool or invariant that would have caught it.
3. **When a check lands, replace the prose with one line** in the checks catalogue below, naming the check and its
   command. A lesson no check can enforce goes in the short rules, one or two lines, under its topic; first look for
   the entry it duplicates and sharpen that instead.
4. A build's story (what it was, what the owner said, the numbers) goes in `references/stories-*.md` under its own
   section letter, and gets one line in the story index here.

## 0. Set up verification FIRST

Before writing any scene code, set up `scripts/verify.py` (in Krator, a build's `verify.py` takes `tools/harness.py`:
the Chromium launcher, the local three.js, `smoke`, `walk`, `export`). Every round: syntax-check, load in Chromium over
HTTP, read the error panel, screenshot the preset views, look at them. "It renders for me" is not verification.

- **A green build says nothing about syntax** if `node` is missing (the check prints "skipping" and passes) or a comment
  delimiter is stray (braces still balance). The browser error panel is the check that cannot lie; make it a hard fail.
- **SwiftShader forgives undefined GLSL that real drivers do not**: `pow()` of a slightly negative base is NaN on
  hardware (a black or missing mesh). Clamp anything feeding `pow`, `sqrt`, `asin`, `acos` or a divide.
- **A heavy world needs a patient harness**: past 3-4M triangles, long default timeouts, a `window._ready` flag instead
  of a sleep, named presets (never "click every button"), and three flags early: `--hour H`, `--cam "cx,cy,cz,tx,ty,tz"`
  (`--cam=-10,...` for a negative first number), `--eval "<js>"`. A stats dump of `window._*` must try/catch circular objects.
- **`--sweep` by bounding box is meaningless once the fabric is merged**: moving populations validate their own routes
  against the real obstacle fields and publish accepted / rejected counts.

Engine rules that cost the most time are in `references/threejs-pitfalls.md`; read it before scene code. The worst:
one InstancedMesh per material and none with zero instances; custom BufferGeometry needs UVs; coplanar faces z-fight
(offset ~0.05); presets and landmark heights are terrain-relative; hand-merging walks `geometry.index`; `linewidth` is
ignored (draw ribbons). The long form of this section is in `references/working-rules-detail.md`.

## 1. Interview before modelling

Ask about the image, then read the answers back as a bullet list and confirm. Don't guess at ambiguous features — every guess became a revision round.

- **Setting type**: dense city / village / fortress / rural valley / ruin / camp / coast. This decides which generator layers you need (a valley needs terrain + scattered structures + paths, not a street grid).
- **Each landmark in the frame**: name it, what it is, what's inside or underneath it, what it's made of. Dark patches, unusual shapes, and anything that "reads" oddly — ask specifically.
- **What's outside the frame**: how much bigger is the world than the view? What lies behind/left/right? Roads to where?
- **Architectural vocabulary**: list the influences (e.g. Mayan + Sumerian + art deco + cyberpunk + Bedouin). Ask for 2–3 adjectives per family and which districts they belong to.
- **Distinctive small forms**: towers, roofs, doorways, statues. Ask the user to describe their *shape* in words ("four-sided, tapering, no windows") — these are the features they'll notice first if wrong.
- **Terrain & water & vegetation**: hill, plateau, cliffs, moat, river, sea; jungle, desert scrub, alpine, none.
- **Sky/time of day**, suns/moons, weather — usually rendered as a skybox + sprites.
- **Life**: do they want people, vehicles, animals, flying craft? Where do they go?

**When the brief is already a numbered spec** (a dozen detailed paragraphs plus reference images), don't re-interview: read it back as decisions, state the assumptions you are making (scale, where it sits in the wider world, what "similar to <earlier world>" will be copied from), and start. Do go and find the earlier world's CURRENT source before promising "similar to it" — a saved bundle or notes doc may be many passes stale (the real one may live in a folder on the user's machine).

**Fix the unit and the scale arithmetic in the first five minutes.** "5× the area of a canton" or "redwood-sized or larger" only means something once a unit exists. Pick metres, a 1.75 m person, and derive every headline dimension (platform radius, trunk radius at deck height, bridge spans, storey heights) from the brief's ratios before any code — then write them into the contract. An earlier world in loose units cannot be copied by number.


## 2. Build order (each step is a pass; present after each)

1. **Constants + heightmap.** World size, plateau/hill/valley/chasm as smooth analytic functions plus noise. Add causeways/ramps where roads must cross grade changes. Everything else samples `terrainH(x,z)`.
2. **Ground canvas = the single source of truth.** Paint the ground onto a canvas (texture) AND a parallel mask canvas: roads, plazas, parks, precincts, reserved footprints (pads, arenas, landmarks). Placement, vegetation, and pedestrian navigation all read the mask. **Reserve a footprint in the mask before building anything on it** — every overlap bug came from skipping this.
3. **Landmarks as hand-built groups** from primitives (frustums, boxes, cylinders, custom rectangular frustums). Position from named constants. Compute window rows on tapered faces analytically (`half_width(y)`), never by eye. **Replicating an existing hand-built asset in a different code path** (e.g. an animated version of a static prop, or a moving-entity variant of a landmark builder)? Call its own underlying shape-generator functions with its own literal numbers — don't re-derive box/cylinder dimensions "by eye" from reading its emit calls. A from-scratch approximation that looks plausible in isolation reliably drifts from the original; reusing the actual generator is an exact match by construction and takes less code.
4. **Street/path network** painted onto the canvases: regular near the edge, increasingly irregular toward the center for an ancient core; boulevards to gates; paths for rural scenes. Roads painted *before* plazas so plazas override them.
5. **Sanity view**: a preset camera matching the reference image. Compare side by side. This is the acceptance test for massing. **When the user asks for a close match** ("as close to the reference as possible", "match the painting", "faithful", "recreate this view"), **score it, don't eyeball it.** When the image is a style guide or inspiration (mood, palette, "something like this", several images to borrow from), skip the scoring: compare by eye for massing and mood, and do not chase pixel agreement the user did not ask for. If it is unclear which, ask. Scoring: `scripts/score_view.py painting.jpg render.png --out cmp.png --history loop.json` gates the skyline and sky share (fix the camera until those pass, then the world), then scores massing, palette, zones, tone, edges and haze, and prints concrete defect tags (`zone-lower-left-darker`, `palette-missing-#5a3f7a`). Fix one tag per pass, stop when its loop policy says stop, and report what still differs. Re-score after every pass that touches terrain, landmarks, colour, light or fog. `references/scoring.md`.
6. **Infill in two phases.** Phase 1 decides lots (kind, footprint, height, colour) on a jittered grid, rejecting mask hits. Then **oriented-rectangle relaxation** (`references/placement.md`). Then rotate each lot so its door faces the nearest road/plaza. Phase 2 builds geometry. Families by district (core/mid/outer), with height rising toward the high point.
7. **Enclosure & edges**: walls, gates, bridges, moats, cliffs, shoreline — whatever the setting has.
8. **Detailing pass**: cornices, window strips, doors (opening + jambs + lintel + step, registered for pedestrians), awnings, roof furniture, signage, banners, lamps, fountains, statues, market tents.
9. **Vegetation from parts** (trunk + tiers/blobs/fronds as separate instanced meshes), 4–6 species, density by zone, a cleared sightline along the reference view.
10. **Textures**: procedural canvases (stone courses, ashlar, timber, shingle, concrete, metal, stripes, bark, leaf), grayscale so instance colours tint them, tiled in **world units** via the UV vertex hook. Ground: per-pixel choice of paving/grass/earth from the painted canvas colour.
11. **Glow & atmosphere**: additive point-sprite halos over every light; fog; skybox with sun/moon sprites.
12. **Life**: instanced pedestrians navigating the mask (walkable = paving/plaza pixels), door enter/exit behaviour; vehicles/craft on eased multi-leg routes with dwell; **run the clearance sweep** (`scripts/verify.py --sweep`) over every route. A vehicle's route can be right and its pose still wrong: check a walker's height where its path meets a structure (deck, quay, span), not only its 2D path.
13. **Schedule layer** (`references/schedule-and-life.md`): one clock → curves for sun, windows, street lamps, venue floods, doors, crowds, vehicles, events. Every light and crowd reads a curve; hours are then single constants.
14. **Audit pass**: `scripts/audit_placement.js` (assets in the kit that were never built; every footprint in a street; every tree inside a building), `scripts/audit_props.py` (every prop's rotated footprint vs every building), `scripts/verify.py --sweep` (routes), plus the in-page counters (overlaps, on-street, facing census, rejections by reason). Fix by reservation, not by nudging.
15. **Export/share**: file works from `file://` and hosted; offer glTF export only on request.


## 3. Generalising to other settings

- **Rural / valley**: no rings or grid; spline paths painted to the canvas; scattered clusters; fields as painted
  patches; terrain does more work (ridges as gaussians along a spine, rivers as carved perturbed splines).
- **Coast / harbour**: sea plane and shoreline from the heightmap; piers as reserved footprints; boats on eased routes.
  Coast coordinates (`u` inland down the wind, `v` along the shore) make every coastal band a one-liner (5u).
- **Ruins**: the same infill plus a decay pass (drop roofs, lower walls, tilt, rubble, vegetation invades the mask).
- **Fortress / single structure**: the landmark is the product; spend the budget on its detail and a small settlement.
- **Radial / ring-planned city**: PACK, do not relax a grid: walk each band by angle, choose a piece the band is deep
  enough for, step on by its width, give it one of the four radial yaws. `references/placement.md`.
- **Vertical / stacked settings** (tree city, cliff dwellings, an arcology): the ground mask stops being the truth. A
  layout fragment that builds no geometry owns every position (supports, platforms with `levels[]`, stair bays, lots,
  rooms, bridges, the walk GRAPH); polar frames per structure; a kit with full-rotation `BEAM(a->b)` and merged
  primitives; a light VOLUME, not a map; height-aware probe and inspector. `references/vertical-settings.md`.
- **A city on a saved site**: steps 0-5 from the owner's polygons, steps 6-12 from `core/city` (5m).
- **A region at 1:1**: one height function for everything, flora seeded by cell, settlements baked from their pages
  (`references/open-world.md`, 5g, 5q).
- **Different architecture**: families are builder functions with a footprint and a palette; assign by district.

The full section 3 (the vertical-settings list in detail) is in `references/working-rules-detail.md`.

## 4. Working with the user

- One pass per round; present it with a two-line summary of what changed and one honest caveat.
- A bug you cannot see: **instrument** (error panel, counters on `window`), do not guess.
- "X overlaps Y": a reservation in the mask, not a nudge.
- "X didn't make it in": believe it and audit the whole class (one missing building in Yuni was nine).
- Keep a list of open cosmetic issues and mention them; ask about desktop vs mobile before textures (mobile ~1/3 budget).
- **Show a mockup before applying a look to a whole class** (current / A / B from the same cameras, a temporary
  fragment never committed). A pattern that reads at one scale fails at another: palette and tile size per use.
- **"Fill out the grid" means the grid first, then the buildings.**
- **The owner repeats a look note** ("still too subtle", "you're not getting it"): ask for a reference photograph.
  Natural forms come from photographs, not from a formula that looks plausible (5l terraces, 5p buttes).
- **Ask the plan's open questions first, batched, before code** (5u); read a drawing for intent and list your guesses
  as questions (5q); pin a name the owner uses that the repo lacks, say so, and wait before retagging (5n).
- **A terse live-review note** ("wall-roof gap", "x/y fighting") wants the fix re-shown, not an explanation; zoom that
  exact wall from the owner's angle first, the defect was twice on the opposite side (5i).
- **Texture gaps**: ask the owner to find or generate a set (`core/materials/PROMPTS-NEEDED.md`, prompts before the
  first build: 5t); do not paper over it with a procedural stand-in without saying so.

## 5. If you delegate pieces to subagents

The procedure, brief template and recovery notes are in `references/subagent-briefs.md`; the full section in
`references/working-rules-detail.md`. In short:
- A narrow domain and a hard do-not-touch list per agent; keep cross-cutting machinery yourself; let an agent decline.
- **Write the contract (`API.md`) after a clean massing build and before fanning out**, with stub hooks (`TICKS`,
  `PATHVIZ`, `REGISTER`, the final sky/clock interface) so leaves never edit shared files. Finish ONE item end to end
  first (plan, node test, drawing, screenshot), then fan out with that as the worked example (5k, 5o).
- Each agent its own worktree, files, scratch folder and seed block; keep its harness in the repo, not the scratchpad.
- Agents die mid-file: write early and grow; after a failure diff each copy and run its build before assuming loss; a
  truncated file is finished by an agent told to READ it.
- The same bug shape recurs in every subsystem on the same formula: once found, check all of them.
- Assert per-pass budgets, not only the global ceiling; read every agent's "known gaps" for things that are yours.
- Ask each side session's brief for its lessons in its notes folder: they are this skill's raw material (5t).
- Many workstreams at once: cloud sessions, one branch each, merged into one integration branch by a coordinator; heavy
  pages rebuilt once after every source change to them is merged (`references/subagent-briefs.md`, "Parallel sessions"; 5v).
- Brief each session with its branch, the folders to keep out of, the failures already on main, the numbers it may use (model
  edits, reconcile keys, test sections, PROMPTS-NEEDED sections) and leave to take conservative defaults on the plan's open
  questions, each marked "owner to confirm" (5y).
- **A plan is a claim**: check every source the brief cites and grep every module, recipe and texture name the plan uses
  before building on it (5y: two wrong citation years; `core/sky`, `KBASIN` for pits, a `basalt` strata recipe).

## The checks catalogue

Each line: the lesson, what now enforces it, and the command. All of `tools/` below run in
`python3 tools/test_all.py --no-build` (the full run adds every rebuild and the hash baseline; `--nightly` adds
`verify.py --assert` on the critical builds and the Godot tests). When one of these fails, fix the cause, not the check.

**Build inputs and staleness**

| Lesson (where it was learned) | Enforced by | Command |
|---|---|---|
| A fresh worktree holds Git LFS pointers; a page built from them gets black surfaces silently (5p, 5r, 5t) | `pack.py` and the builds refuse LFS pointers | `git lfs pull --include="<build>/tex/*"`, then `python3 tools/textures/pack.py <build>` |
| A page reads other kits' tex/ and other builds' dist/ in place; ten sessions found the pointers one at a time (5w) | every LFS file a build or node test reads, in one pull; test_all names it for a node test | `python3 tools/lfs_needs.py <build> --pull`; `--test <test-*.js>` |
| A plain `build.py` leaves no `build-inputs.json`, so `check_stale` flags the page (5w) | the build re-runs itself through `tools/build.py`; an opted-in build refuses a plain run | `buildlib.through_tools_build(__file__)`; `tools/checks_optin.json` "recorded" |
| Docs and import-path folders as build inputs: a `KNOWN_ISSUES.md` edit or a new `tools/` file flagged pages nobody needed to rebuild (5w) | `check_stale` calls them DOCS-ONLY, never a failure | `python3 tools/check_stale.py --list` |
| A committed page passed verify while its sources had moved (5w) | the harness reads the page's `build-inputs.json`: "STALE PASS", "cached STALE pass" | any `verify.py --assert` |
| `tools/build.py --all` built each kit's default page only: about 100 station pages never rebuilt (5x) | test_all's `extra_builds` rebuilds every station (`build.py --station <name>`) except `baseOnly` stages | `python3 tools/test_all.py --list` names them; one kit: `python3 tools/build.py <kit> --station <name>` |
| A change to shared code was rebuilt into one build only; 29 pages fell behind (CLAUDE.md, 5n) | builds record their inputs; stale pages are listed | `python3 tools/build.py <build>`; `python3 tools/check_stale.py`; `python3 tools/reach.py <file>` (the pages a file reaches) |
| The hash baseline rehashed LFS pointer pages as if built; a stale baseline was rewritten whole (1b, 5p, 5r, 5t) | `port_baseline.py` says NOT BUILT for pointer pages; `--write` refuses a dirty tree | `python3 tools/port_baseline.py` (write only rows for pages you changed on purpose and checked) |
| `make_index.py` / `audit_port.py` rewrote five other builds' `INDEX.md` / `PORT.md` (1b, 5t) | both take a build and write only it | `python3 tools/audit_port.py <build>`; `python3 tools/make_index.py <build>` |
| Vendored copies drift and nothing acts on the report (CORE-IMPROVEMENTS 19; 1b "share what is identical") | drift ratchet: the drifted set may only shrink; an `ADAPTED` entry needs a reason | `python3 tools/check_vendor.py`; per build `python3 build.py --vendor-check` |

**Assembly and text traps**

| Lesson | Enforced by | Command |
|---|---|---|
| Bake order, registry order, shared-scope name clashes ("Identifier has already been declared" kills the page), a missing core fragment (1b, 5l) | fragment order, clashes, missing core fragments | `python3 tools/check_assembly.py` |
| A page listing core/biome by hand missed `31b-core-leafset.js` (`BIO.leafOn` is not a function: four sessions, 5w) | MISSING names the fragment to add; MINSET: the biome core's minimum set | `CORE_BIOME = buildlib.CORE_BIOME_MIN + [...]`; `tools/checks_optin.json` "minset" |
| Commit messages lost to `-m` and here-strings (nine sessions), BOMs and mojibake committed (5o, 5w) | the message from a file, cleaned; the staged text checked for a BOM, mojibake, CRLF | `python3 tools/commit.py -F msg.txt`; `python3 tools/check_text.py --install-hook` |
| An apostrophe or colon in a view or check name breaks single-quoted JS and file names (5w) | VIEW-NAME (ratchet); an opted-in build fails at build | `python3 tools/check_views.py`; "names" |
| An inserted `// note` on a packed line swallowed the rest of it (blank page; a vanished drum) (1b Scyvoi) | trailing `//` swallowing code | `python3 tools/check_comments.py`; in spliced text write `/* */` |
| `o.x \|\| 3` turns a real 0 (seed, scale, renderOrder, a station extra) into the default (5p, 5t) | numeric `\|\|` defaults | `python3 tools/check_defaults.py`; write `x == null ? d : x` |
| A build copies infrastructure (PRNG, noise, `getImageData`, water shader, sky dome) instead of taking core (5p, 5t) | core adoption by build kind | `python3 tools/check_core_use.py` (README "CORE MODULES ARE NOT OPTIONAL") |
| A `[G data]` fragment touched the browser | port lint, run by every `build.py` | `python3 tools/check_port.py` |
| Text-mode `open()` without `encoding='utf-8'`; core referencing the Menagerie (including comments and docstrings) | encoding lint; insulation check | `python3 tools/check_encoding.py`; `python3 tools/check_insulation.py` |
| Harvest tags (`HV`) and botanical species classifications drifting from the master botany census (5z) | botany audit hook in `tools/build.py` and `test_all.py` | `python3 tools/check_botany.py` |

**Shaders and colour**

| Lesson | Enforced by | Command |
|---|---|---|
| `cameraPosition` read in a material hook; a raw number spliced into GLSL (an int where a float was wanted; a closure constant shared by every material); a raw `texture2D` of a library layer skipping the sRGB decode (pale wrack: 5u) | shader lint | `python3 tools/check_shaders.py` |
| Packing height into albedo alpha overwrites cut-out transparency (`alphaTest > 0`); 6-bit normals band smooth curved highlights (5z) | Gate 1 cut-out alpha guard & Gate 3 normal-precision slice | `python3 tools/textures/pack.py <build>`; `python3 tools/textures/m1_slice.py --web`; `m1_slice_test.gd` |

**Verify, views and budgets**

| Lesson | Enforced by | Command |
|---|---|---|
| A station or preset with no verify views; view names that are not file-safe; screenshot every preset every round (1b, 5t) | every station has views, names file-safe | `python3 tools/check_views.py` |
| The 16 MB page cap; budgets drift up by pass and a soft OVER still says OK (5, 5t) | page cap; a `BUDGETS.json` raise needs a `why` | `python3 tools/check_budgets.py` |
| In-page invariants (no NaN, non-empty registered volumes, per-pass budgets, the error panel as a hard fail) (5c) | each build's `verify.py --assert` | `python3 verify.py <page> --assert` |
| A "GPU" verify that ran in SwiftShader: a lane lock alone does not pick the card (seven sessions, 5w) | a lane lock without `KRATOR_GL=gpu` fails `gpu-renderer` (never ratcheted); the renderer is the harness's first line | `KRATOR_GL=gpu python3 tools/harness.py lock --lane auto -- python3 verify.py <page> --assert` |
| A ground that vanished with no error: 16 texture units per program, ANGLE on the Arc fails AT 16; KHORIZON, rain cover and the shadow map take units silently (5w) | the universal `samplers` assert over every linked program: fail 16, warn 15 | `verify_page(..., checks=harness.SURVEY)` or "samplers" in `tools/checks_optin.json` |
| Bursts of link errors with empty logs that were a lost WebGL context or a loaded driver, chased as material bugs (5w, 5x) | the `gl-context` line (losses with time and canvas) and a `shader-errors` line saying which programs do not link now; "every program is valid now" means rerun with `--no-cache` | any `verify.py --assert`; `python3 tools/tests/test_gl_diagnosis.py` |
| Audits against `terrainH` while the eye sees the drawn triangles: cameras under the mesh, ribbons on bridged cells (5w) | `core/drawn` `KDRAWN.h` (strip cells, else the mesh's triangles); the eye check against it | `node core/drawn/test-drawn.js`; "drawn-ground" |
| Negatives written backwards; a local `ok` shadowed the helper and "all 26 passed" checked nothing (5w) | `tools/ktest.js`: refuses a local `ok`, a negative that passes the fault or fails the fix, a site that never ran | `const T = require('<to tools>/ktest.js')(__filename)`; `T.neg(name, check, faulty, fixed)`; `T.done()` |
| A shared module change (furnish, city, carve, KSTACKS) moved other builds' output | module tests and fingerprints | `node core/furnish/test-furnish.js` + `python3 core/furnish/fingerprint.py`; `node core/city/test-city.js`; `node core/terrain/test-carve.js` |
| A kit's pieces reached past their lots (hedges 3-4 m into the next tile for months; 56 defs over once measured) (5v) | footprint test: each def built alone, every instance's box against `w x d`, a KNOWN ratchet for the rest | `node kits/xanadu/tests/test-footprints.js` (copy it for a new kit, with the kit) |
| A building nobody can enter: sealed rooms, stairs into walls, doors cut off (5v) | the walk audit `KWALK.reach` as an assert on hand-planned buildings | `python3 verify.py <page> --assert --interiors`; the route's own reach assert (`golden-way-descent`) |
| Outdoor sun and sky ambient leak through shadow maps into closed windowless rooms (0.725 luma in a darkroom: 5z) | Gate 5 automated Sun-Leak Probe (`< 0.002` linear luma at noon vs paired negative `> 0.05`) + Godot export check | `stage7_interiors_test.gd`; `node core/interiors/test-roomlight.js`; `python3 tools/check_godot_exports.py` |
| Pages binding E, F, N, C or L outside the shared key map (5v) | one key map, `KHOST.keysCheck` / `walkCheck`; the harness's universal `one-key-map` and `walk` asserts | `core/host/92k-host-keys.js`; `python3 verify.py <page> --assert` |
| Multi-cluster plant sheets mapped whole onto cut-out cards, or crown cards floating off branch tips (Crook, 5z) | tight single-stem cells (`check_cells --strict`) and the harness's `leaf-stems` stem-to-bark distance assert | `python3 tools/check_cells.py <build> --strict`; `"leaf-stems"` in `tools/checks_optin.json` |
| Rivers (`WATER.flow`) running unclipped out over open sea (`WATER.open`) as flat ribbons above waves (Double Delta, Shroudhills, 5z) | the harness's `water-mouths` shoreline-clipping assert | `"water-mouths"` in `tools/checks_optin.json`; `python3 verify.py <page> --assert` |
| Packed detail maps and sidecars pushing texture memory past a mid-range card's budget (vertical-stack, 5z) | `BUDGETS.json` `samplers` and `vram_mb` enforced by the harness's `vram` assert | `"vram"` in `tools/checks_optin.json`; `BUDGETS.json` `vram_mb` |
| A biome station built or planned outside its biome polygon (`tiguantin` at `5.1 (1138,858)` sat `710 km` SE of `nhighlands` inside `ehighlands`), or `5.1` pixels passed to `SITE.sky` without subtracting `[272, 330]` (5ad) | point-in-polygon check against `51-region-store.js` + `legacy_shift` sky check | verify `(px, py)` inside target biome polygon in `tools/scale-model/model/src/51-region-store.js`; pass `px - 272, py - 330` (or `{latitude, subGiantLon}`) to `SITE.sky` |
| Signature biome features (travertines, prismatic springs, geysers, karst windows, seracs) stranded in showcase stations and absent from the cut open world, or sparse "stick-plant" biomes lacking growth stages (5ad) | open-world biome feature-parity & `>= Oidong/High Rift` density/growth-stage audit | every registered biome feature manifests at `>= 1` open-world map coordinates; every species family carries seedling/sapling/mature/ancient/snag stages |
| Blocky placeholder `MultiMesh` stickmen/carts left visible, citizens sleeping on bare ground, stacking carts, conjured blockade crafts, or asymmetric/unbounded social ties in embodied settlement sims (5ad) | headless settlement sim & walk suite (`skywatch_test.gd` pattern) | `box_npcs_vis == 0`, `off_bed_sleepers == 0`, `min_veh_sep >= 4.8 m`, `bldg_clips == 0`, `ledger_res == 0.00000`, `sym_err == 0`, `unguarded_children == 0` |
| Baked `figB`/`figH` peg townsfolk, `*Folk`/`*Animal`/`DFAUNA` helpers, `cls: 'life'` `kits/fauna` in building kits, or ungrounded/escaped kit clusters | static/manifest proxy lint + headless 3D connected-component grounding audit | `python3 tools/check_kit_proxies.py [<kitId ...>]`; `python3 tools/check_kit_floating.py [<kitId ...>]` |

## Short rules (no check enforces these yet)

Each is one lesson, deduplicated; the letter points at the story that holds the incident. The long form of the 1b
rules is in `references/working-rules-detail.md`.

**Core Working Rules Digest** (full incident-by-incident rules in `references/working-rules-recent.md` and `references/modular-house-architecture.md`)
- **Placement & terrain fit**: reserve footprints in masks/obstacles before dependent passes; test oriented boxes (`~4 m` grid) via `KSPACE`; fit doors/stairs/brackets to the *drawn* mesh (`KDRAWN.h`, raycasts), never analytic outlines; clip rivers at `WATER.open` and overlap `15–35 m` under inland pools; populate unpaved settlement parks/verges with masked 3D grass swards and multi-stage trees.
- **One building on many engines (5af)**: write it once as a record plus a drawing against a small adapter (`KHALL.drawChapter`), each engine only an adapter; test it in node through a recording adapter, at the largest and smallest record.
- **Geometry, kits & style**: stairs off `y = 0` take `flight(y0, y1)`; walkable domes need inward soffit shells or `DoubleSide`; build natural igneous tors from `IcosahedronGeometry(1, 3)` (`0` `BoxGeometry` rocks); split resize-invariant courses/paving (world-aligned shader) from curve-following voussoirs/gores (instanced geometry); set `nv: 1` for builders ignoring `o.v`.
- **Interiors, walkability & lighting**: author room rectangles, doors, and stairs as data before geometry; run `KWALK.reach` in Node (`< 3 s`); isolate closed rooms on `INDOOR_LAYER = 2` (`KROOMLIGHT`); attenuate `KCAVERN` vertex colours by distance from `C.opening`.
- **Modular house kits (`KMODHOUSE`)**: split `88p` (`[G data]`, zero DOM/`THREE`, `v == null ? d : v` for `ORNUM`, `lockedSlots` + `graftSlots`), `88q` (grounded part/graft drawers, `avoidSpans` over arches), and `88r` (`nv: 6..8`, `variantDims`, seed-keyed `H.interior` `<key>@<seed>`); pass the 3-suite fast Node gate (`test-modular`, `test-modular-draw`, `test-modular-interiors`) before browser/GPU runs (`references/modular-house-architecture.md`).
- **Deploying a modular kit (5ag)**: bundling `ETMOD`/`KMODHOUSE` is not using it: a grammar spreads each house and shop weight over the kit's fixed piece *and* the modular frames (`settlements/fulcrum/src/40-fu-plan.js` `SPREAD`), each house seeded from its own lot (`KRAND.child(world, site.id)`, not the def's six `v`), and a test asserts the modular share and the count of frames. A modular def's `w`/`d` is its lot with the yard: fit and footprint checks measure the frame's drawn plan (hex corners and flats, rect, podium, plus stair and bay).
- **Hex cities (5ag)**: a comb a corridor cut is a strip: build its lots as rows (`KCITY.hex` `S.rows`, `rowGrammarOf`) facing the nearest corridor, and leave open a strip beyond a porter's reach; a building that serves a point (a granary, a market hall) turns to it with `faceOf`, not a seeded sixth.
- **No baked townsfolk, stand-in fauna, or floating clusters**: never emit `figB`/`figH` mannequins, box/ball animals, or `cls: 'life'` `kits/fauna` into settlement building kits (`tools/check_kit_proxies.py`); enforce `pieceMinY <= 0.15 m`, footprint containment, `C.hollow.length === 0`, and connected-component grounding (`tools/check_kit_floating.py`).
- **Budgets, shaders & colours**: sRGB hex -> `convertSRGBToLinear()`; give every `InstancedMesh` an `instanceColor`; `{flip: true, pole: [0,1,0]}` on `psurf` outward domes; never write `ALPHA` in opaque `.gdshader`s; keep multi-kit capitals `<= 16` samplers via `KCITY.createSharedAtlas` (`DataTexture2DArray`).
- **Openings and doors (sweep 2026-12-07)**: a shell merged by material before its doors are known is drawn uncut at them: cut it at every planned door after placement (post-apoc `91g`, Drum, Torus; check every `core/engine` kit and fork); a dressing (a zellige panel, a door surround) frames the plan's opening, never covers it (Erewhon's dars); a floor polygon seen from both sides takes an underside (Strongbow's rings); a cutaway that draws a unit's partitions only when it is opened (Arcoforte's `ensureUnitView`) must let a probe open every unit; a builder counts its planned, cut and uncut doors for the harness (`KDOORCUT`, once its branch merges).
- **Reach, views and fragments (sweep 2026-12-07)**: a kit fragment's text is in every page that takes it, so even an option off by default makes them all stale: wrap the kit from the region's adapter to keep the reach small (`tools/reach.py`); give every building, village and trade room a camera view by rule, not by hand (Longsong 46 to 86; `goViews` getters for rooms seated late); list a folder on `main` before numbering a fragment (two branches took `85i`); a level's thin supports must stay a pixel wide at its draw distance (bough rods tapering to 8 cm from 110 m left leaf clumps floating).
- **Builders that check themselves (sweep 2026-12-08)**: a builder drawing from a plan checks what it drew against the plan as it draws and publishes `globalThis.KBUILDCHECK[check][builder] = {checked, bad, first}` on a plain load (not only behind `?interiors=1`), so the harness asserts it on every verify (`storey-y`, `slabs-drawn`, `floor-undersides`, `decor-gaps`: `tools/asbuilt/README.md`); answer "what is that" by querying the loaded page with one scratch script (JSON plus named shots), not by reading findings; a verify's own route can be the fault (Voth's Arena walk crossed the stair well); run a round as one background chain with a log per step and check each step's log and output timestamps, not the chain's last exit code; for builds with extra page commands (kits/xanadu `--halls`/`--temples`, kits/ancients targets) list the pages you expect to change and diff against `git diff --name-only`.
- **Plans, variants and dressing (sweep 2026-12-08)**: one generator holds every height for the sheets, the generated programme and the builder's skips (Theodiga's "THE DAM'S ONE PLAN"; pitch = slab + clear, never storey h = pitch); leave out what a plan unit inhabits and draw a thin shell round it rather than hollowing kit boxes; when removing things keep the `rng()` stream (mark `KIT.items[name].length`, filter after, decrement the cursor); a new state of a site is a branch of the one builder behind a flag, with the old states proved by a page fingerprint and every seed expression left as it was (Hub 01's dome holes moved); burnt and soot tints wash out under linear colour and strong lights (ledges took 0x0e0c0b) and kit door voids stay pale unless remapped; wall-run decoration (dado, tapestries, torches) is laid on the cut wall pieces and marked `userData.decor`, never on the plan's rect (Voth: 5,083 doors barred); a terrace exit ends at the first face with open air, never tunnelled through planters or bands; a constant a new block reads goes above the block in a packed fragment (TDZ ReferenceError at build); a headroom minimum is its own named constant, not a wall thickness reused; preset view names may hold apostrophes (Hub 02's VIEW-NAME FAIL); quest hooks are written as a want or tension between two named parties on kg / quds / crews, so `core/city`'s quest tool can fill them from records.
- **Names two fragments share (sweep 2026-12-08, integration)**: `check_assembly` flags any second top-level declaration (even `if(typeof X)var X`) and buildlib's shared-scope rule flags column-0 `var`/`function`; `globalThis.X = globalThis.X || function(){...}` passes both (`kFloraSocket` in the 69c-vern-helpers copies, 5bc9bf038); a page-scope `const` already reaches `page.evaluate`, so never re-declare it on `window` (Zeijani's `REG`). Before fixing a red, prove whose it is: smudge `main`'s page beside yours (`git show origin/main:<page> | git lfs smudge <page>`, bytes in Python) and run its verify (Thalaba's `thalaba-laid` failed the same on `main`).
- **Verify, shared code & git**: spend GPU time last (Node tests & fast lints first); every new check gets a negative control (`T.neg`); opt-in fragments must report `0` in `tools/reach.py`; fetch `origin/main` first, stage explicit paths (never `git add -A`), and commit via `python3 tools/commit.py -F msg.txt`; a file still an LFS pointer mid-merge (`git lfs checkout` refuses during a merge) is fetched (`git lfs fetch origin <rev>`) and copied from `.git/lfs/objects/<oid[0:2]>/<oid[2:4]>/<oid>` into place.
- **Openings, portals & arcades (sweeps 2026-12-07..08)**: cut merged shells at every planned door (`KDOORCUT`) and lay `userData.decor` surrounds on cut wall pieces (never over openings); widen central bays on 4-column porticos, half-step ring-veranda posts (`(k + 0.5)/n * TAU`), split forecourt pergolas clear of `x = 0`, recess ranges `>= 1.8 m` behind `{ open: true }` courtyard arcades, and never push rectangular spandrel boxes under pitched eaves (`references/modular-house-architecture.md` §§5–6).
- **As-built checks, plans & shared names (sweep 2026-12-08)**: publish `globalThis.KBUILDCHECK[check][builder]` on plain loads (`storey-y`, `slabs-drawn`, `floor-undersides`, `decor-gaps`); keep one height generator (`pitch = slab + clear`), preserve `rng()` streams (`dnSkipRng`), and share cross-fragment helpers via `globalThis.X = globalThis.X || function(){...}` (never a second top-level `var`/`function` or `window.REG` re-declare; full rules in `references/working-rules-recent.md`).
- **Kits that extend a kit (5ah, 5ai)**: wrap the host spec from the new page (LRMOD on `HLFR_MOD`, GEMOD on `YFMOD`, a patched getter only on that page) so `tools/reach.py` stays at one page; a plan is keyed by one id prefix wherever it is planned and furnished (the planner seeds from the id) and drawn round the placed plan, not one cached at the origin; a shared core one branch writes and others amend takes opt-in options only, and the merge takes their union.
- **Parallel threads (5ah, 5ai)**: before numbering a PROMPTS-NEEDED section, a `core/hamlet/ext` row or a `core/camp` file, list `main` and the open branches (101 was taken three times in one day); a scope delivers numbered questions with defaults so one word from the owner settles them; run `check_stale` after a merge, since a page can read a file another branch changed.
- **Cloud sessions (5ai)**: Godot 4.7.2 runs headless and renders on lavapipe under xvfb (`HANDOFF-PROJECT-LESSONS-2026-12-15.md` section 1); Python Playwright needs `pip install` and `KRATOR_CHROME=/opt/pw-browsers/chromium-1243/chrome-linux64/chrome`; no GPU lane, so say every verify was SwiftShader.
- **Verify, shared code & git**: spend GPU time last (Node tests & fast lints first); every new check gets a negative control (`T.neg`); opt-in fragments must report `0` in `tools/reach.py`; run `tools/build.py <build>` one target per command and omit `'--vendor-check'` from vendor-free `build.py` scripts; fetch `origin/main` first, stage explicit paths (never `git add -A`), commit via `python3 tools/commit.py -F msg.txt`, and copy mid-merge LFS blobs from `.git/lfs/objects/` after `git lfs fetch`.
- **Stands come from sight lines** (C-value over the eyes in front, clear of every opaque band, a cross-aisle where a band
  cuts); a VIP box is one row behind a low parapet. (the Thunderdome, 2026-12-17)

## Story index

The build stories moved to `references/`, under their original letters.

| | Story | File |
|---|---|---|
| 5b | Vegetation is its own discipline | `references/stories-biomes.md` (and `foliage-kit.md`) |
| 5c | A biome is a kit on climate fields (the Rift; SW and NW lowlands) | `references/stories-biomes.md` |
| 5d | Furniture is catalog data, not builder geometry | `references/stories-interiors.md` |
| 5e | A sister project, sorted by how its lessons port | `references/stories-sister-projects.md` |
| 5f | A code-only game remake: test the data layer without a browser | `references/stories-sister-projects.md` |
| 5g | A region at 1:1 with built settlements placed in it | `references/stories-settlements.md` (and `open-world.md`) |
| 5h | Large buildings: blueprint before the interior; an arcology as data | `references/stories-settlements.md` (and `large-buildings.md`) |
| 5i | A culture kit reviewed live: seven recurring defects (the Lizardmen) | `references/stories-kits.md` |
| 5j | Big interiors that feel lived in, walkable and enterable (Voth cantons) | `references/stories-interiors.md` |
| 5k | Animated machines: skinned rigs, planted feet, attack clips (Iziz mechs) | `references/stories-kits.md` |
| 5l | Thermal ground, water that reads, a loadable kit (Throne stations, geyser basin) | `references/stories-terrain-water.md` |
| 5m | A city plan on a saved site: the street method as `core/city` (Voth) | `references/stories-settlements.md` |
| 5n | A fauna kit: animals as data on shared builders | `references/stories-kits.md` |
| 5o | Rooms inside a kit someone else drew (the Ancients kit) | `references/stories-interiors.md` |
| 5p | Rock country: mesas, stacks and a town on the scale model (necanyons, Pinnacle Rock) | `references/stories-terrain-water.md` |
| 5q | Two towns, their hinterland and the export (the isle demo) | `references/stories-settlements.md` |
| 5r | A vassal kit on a host's contract; furniture from a delivered art set (Pylon, Talia) | `references/stories-kits.md` |
| 5s | A monastery in situ, its rooms as data (Longsong) | `references/stories-interiors.md` |
| 5t | A biome built as stations (Korona) | `references/stories-biomes.md` |
| 5u | A coast biome in a parallel session, the owner's live review (Farside) | `references/stories-biomes.md` |
| 5v | Fourteen sessions on one integration branch: the settlement-kits round (citadel, domes, Hall, tents, walk, doors) | `references/stories-rounds.md` |
| 5w | Sixty sessions asked what went wrong: the biome rebuild round's survey, by theme (GPU, LFS, drawn ground, shaders, flora, stations, objects, scale model, queue, Windows) | `references/stories-rounds.md` |
| 5x | Thirty-five more sessions asked: pitfalls, tips and unfixed bugs (2026-11-11 to 11-15), by theme (guards and fallbacks, stale bases, opt-in reach, check_stale, LFS, floors underground, sealed bundles, the pane, sim units, shells, integration); the bugs are `BUGS-2026-11-15.md` | `references/stories-rounds.md` |
| 5y | Eight biome sessions from one coordinator, merged into a main that had moved 3,000 commits: briefs, plan claims, black inputs, eclipses, model edits, the merge, the gallery in parts | `references/stories-rounds.md` |
| 5z | Vertical-stack kits, karst caverns, laccolith domes and coastal cinder cones (Ria, Springhollows, The Dome, Battered Isle): PMREM macro leaks, Lambert varyings, single `KTAGS` stores, spheroidal tors, river ends, cavern light | `references/stories-rounds.md` |
| 5z | The vertical-stack graphics pass (Stages 0–7) & pre-rebuild survey: mean-compensated micro-relief, 40 km horizon light, engine-split M1/M2 materials (`hemi-oct8` + `mipVariance`), indexed shells, closed-room lighting (`KROOMLIGHT` + Gate 5) & Godot 4.7.2 traps | `references/stories-rounds.md` |
| 5z | Continental settlements, 28-kit multi-culture `DataTexture2DArray` cities, stepped lock canals, live hydropower, and Scale Model `5.1` (`legacy_shift`, empirical `st`/`t` palettes, valley-flooded alpine lakes, `MSTRIDE=2` shore clipping) | `references/stories-rounds.md` |
| 5z | Two arcology vassal settlements, a shared kit, VM-drop recovery, and replacing baked-in placeholder buildings (sw-arcology, Drum, Torus) | `references/stories-settlements.md` |
| 5aa | Macrotidal estuaries (`KTIDE` + `ktide.gd`), a Voth-scale floating capital (`2,630` lots, `0` z-fights across `29k` tris), an inhabited arcology drydock (`Arcoforte` P0–P7), a 4-strand vernacular kit (`shore-kin`), and 92-day sea-nomad fleet campaigns | `references/stories-rounds.md` |
| 5ab | Utari-Kuran diaspora (`timpar-kuran`, `hueru-kuran` nautical totems, `hayrant` monumental Cyber-Totems), `painted-men` revamp (`psurf` dome-winding bug), `hush-kin` white-quartz spires, `dzagh-vardzi` wonders, 4 biomes (`edit_537`), and 15 custom textures | `references/stories-rounds.md` |
| 5ac | Priority 1 8-biome flora revamp (`thedome`, `springhollows`, `arcflow`, `spiderlake`, `compasshills`, `arachnoids`, `swbay`, `tiers`: `24-27` spp each, `36` station pages): `packUnsampled` (`KGROUND` & fringe-bleed `.src`), `sootItems` on linear vertex colours, `BIO.flareJoin` stem-twig anchors, `BIO.range` vs `BIO.grid({lod})`, `KFRONTIER` species promotion | `references/stories-rounds.md` |
| 5ad | Godot-native Skywatch (`720` citizens, `0.00000` ledger, `0` box NPCs, `10` caravaneer + `4` Sasquatch tiers), social/family `Phases A–C`, Equinox *Silent Moot*, split-axle carts + rigged beasts + sequential headway, Character Creator + 3rd-person avatar, `nhighlands` 3D flora + 6-mode weather, 353-station polygon audit (`tiguantin`), and the Godot `.exe` / Great Biome Port master plan | `references/stories-rounds.md` |
| 5af | One building on seven engines: the Order's chapterhouses (one record, one drawing against an adapter, a recording-adapter test, engine traps, subagent fan-out) | `references/stories-kits.md` |
| 5ag | A capital on a hexagonal grid (Fulcrum's first ward, the Forbidden City, the Star Arcology): `KCITY.hex` combs, strips built as quay rows, `faceOf`, `core/lod` on a furnished page, and a modular kit bundled but not placed | `references/stories-settlements.md` |
| 5ah | Five frontier tiers on `core/modhouse` in parallel threads, merged: shared lists, a cross-branch stale page, roof gaps, black voids, shared-wall stairs | `references/stories-rounds.md` (and `HANDOFF-FRONTIER-KITS.md`) |
| 5ai | Forty threads in a week: sixteen outlaw camps on `KCAMP.outlawHQ`, captured modular packs in Godot, ruin props, the Twins relief; Godot and Playwright in the cloud container | `references/stories-rounds.md` (and `HANDOFF-PROJECT-LESSONS-2026-12-15.md`) |

## 6. A second settlement in the same world: fork, don't restart

Fork the finished tree: keep the engine fragments, rewrite layout and massing, keep the old contract names, swap the
invariants for the new brief's, re-shoot every preset after the merge, assert route sanity (not only connectivity),
and keep a `KNOWN_ISSUES.md` the build prints. `references/forking-a-world.md`.
Share the village layout code between provinces (Theodiga's `settlements/theodiga/world/village_kit.js` serves Viridian
too) and prove the first province rebuilds to the same bytes after the split; give each estate its own mount and bake.
(sweep 2026-12-17)

## 7. Devtools the user will actually use

A path visualiser on a registry (`PATHVIZ.push`, ribbons with `depthTest:false`); an inspector over registered volumes
(`REGISTER`); a diagnostic surface on `window` (`_place`, `_life`, `_flora`: counts, rejections by reason); a click-probe
HUD with x, z and height; a plan editor in the page whose edits are saved as deltas applied at fixed layout steps (Voth).
In Krator these are core modules (`core/host`, `core/tags`, the inspector and polygon tools: the repo `README.md`).

## Resources

- `references/working-rules-recent.md` — full rules for placement, geometry, style, interiors, budgets, Three.js/Godot shaders, verification, shared code, cloud containers, text edits, and git/worktrees (rounds 1b–5ad).
- `references/modular-house-architecture.md` — 3-layer `KMODHOUSE` (`88p`/`88q`/`88r`) architecture, sub-registers vs. standalone kits, ideological orthodoxy, and the 3-suite Node test gate.
- `references/working-rules-recent.md` — full rules for placement, geometry, style, interiors, budgets, Three.js/Godot shaders, verification, shared code, cloud containers, text edits, and git/worktrees (rounds 1b–5ag & Dec 2026 sweeps).
- `references/modular-house-architecture.md` — 3-layer `KMODHOUSE` (`88p`/`88q`/`88r`) architecture, sub-registers vs. standalone kits, settlement deployment, portal/portico/drum doorway clearance, and the 3-suite Node test gate.
- `references/working-rules-detail.md` — the long form of sections 0, 1b and 3-7 with every incident, as of 2026-10-27.
- `references/stories-*.md` — the build stories (index above).
- `references/threejs-pitfalls.md` — engine rules that cost hours (GLSL `smoothstep` edges, offscreen targets, water
  Fresnel, plumes). Read before coding.
- `references/borrowed-lessons.md` — techniques from sister projects, tagged by how they port.
- `references/placement.md` — mask design, two-phase lots, OBB relaxation, door facing, navigation, tiled seeding,
  box-not-centre tests, spatial bucketing, the kit-coverage audit.
- `references/scene-recipes.md` — heightmap, ground canvas, frustum, wall builder, glow, UV hook, routes, orbit controls.
- `references/schedule-and-life.md` — day/night, shadows, scheduled lighting, pedestrians, crowds, vehicles, events.
- `references/vertical-settings.md` — stacked worlds; a city carved under a drawn ground (Dhelv).
- `references/subagent-briefs.md` — planner/subagent procedure, brief template, dead agents, build guards.
- `references/foliage-kit.md` — the vegetation module (§11 the Rift's kit on climate fields, §12 the lowland kits, §15 library cut-out cards held by their stems and the guards that check them).
- `references/forking-a-world.md` — reusing a finished world's engine for a sibling settlement.
- `references/open-world.md`, `references/large-buildings.md` — a region at 1:1; blueprints and large buildings as layouts.
- `references/scoring.md` with `scripts/score_view.py` — only for a close match to the reference.
- `references/example-api-contract.md`, `example-api-contract-girder.md`, `example-world-notes.md`,
  `example-known-issues.md`, `example-known-issues-yuni.md` — real contracts, notes and open-issue lists to copy.
- `scripts/verify.py`, `scripts/verify_heavy.py` — headless harnesses (the heavy one: ready flag, `--hour`, `--cam`,
  `--eval`, `--assert`, budgets, baselines; its invariants are world-specific).
- `scripts/audit_props.py`, `scripts/audit_placement.js` — prop footprint overlaps; unbuilt kit assets, footprints in
  streets, trees in buildings.
- `scripts/build_fragments.py` — fragment concatenator with reseed / palette / shared-scope guards and a sha1 manifest.
- `examples/` — finished worlds: `iziz.html` (the compact first one, 156 KB), `voth.html` (canal city, 4.3M tris),
  `mavs-refuge.html` + `-src/` (tree city; the vertical reference), `girder.html` + `-src/` (the fork example),
  `yuni.html` + `-src/` (radial city: `68-place.js` the packer, `84-life.js`, `87-pathviz.js`), `flora-module.js`.
