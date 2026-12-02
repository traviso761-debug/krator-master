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

## Short rules (no check enforces these yet)

Each is one lesson, deduplicated; the letter points at the story that holds the incident. The long form of the 1b
rules is in `references/working-rules-detail.md`.

**Placement**
- **Reserve before you build**: every footprint is in the mask and the obstacle list before the pass that could hit it.
- **The first pass owns the keep-out.** Flora runs before buildings and can only refuse them: leave parks' middles and
  scheduled plots unplanted in the flora pass itself (1b, 5b). Late passes are a chain: lamps, furniture, flora (5m).
- **Ask the oriented box, not the centre**, inside the yaw / nudge search, sampled on a ~4 m grid over the whole box,
  not corners plus midpoints (1b; `references/placement.md`).
- **A raster mask has a resolution**: every setback clears a pixel and a half past the stroke; a pixel the stroke
  touched is blocked (1b Dalab). Know when each mask snapshot was baked.
- **A fill that comes up short: histogram the refusals by test before touching a parameter**; loop to the target count
  or an attempt cap, never `if(!spot) continue`; publish achieved-vs-asked on `window` (1b Roketstad, Dalab).
- **Formula placement needs a hunt and a loud failure**; give a fixed landmark exactly one legal freedom and a
  least-bad fallback; tag deliberate exceptions (`free`) instead of loosening the invariant (1b).
- **Audit the kit against what was built**: placed-by-key vs the catalogue, the zero list as an invariant, every filter's
  rejections counted by reason (1b Yuni; `scripts/audit_placement.js`).
- **Fit to the DRAWN mesh, not the analytic outline.** KSTACKS walls stand up to 12 m inside `footR`; a battered wall's
  face is 20-60 m inside the interior's wall. Place doors, stairs, brackets, facades and anything hung on rock by rays
  against the rendered surface (reach limited to ~12 m), and record the distance so a check can measure it (5j, 5p, 5t).
  The same holds for the ground: its 10-16 m cells bridge anything narrower (a river ribbon z-fights, a camera sits under the
  mesh, a tree stands on a basalt step `terrainH` calls gentle): audits take `KDRAWN.h` (checks catalogue); draw a channel's
  cells finer with seams on the coarse neighbour's lines (5w).
- **Things on the ground lie on its slope** (tilt to the normal over the footprint, seat at the lowest point); a gate
  on a slope gets a cut-and-fill pad, then every cached copy of the ground is refreshed (5m, 5u).
- **Bucket every spatial query before making it exhaustive**: `core/space` (`KSPACE`), never a new grid (1b, 5u).
- **Placement draws from `core/rand`** by (world, cell, index, salt); a record's id is where it stands, to the cm (5q, 5u).
  `KRAND.hash` floors its arguments (a string id becomes 0) and folds seed XOR the first value (seed + k correlates): pass
  strings and derived seeds through `KRAND.child` (5x).
- **Two "parallel to X" rules can force a clash**: moor off the pier head, audit hull against pier (5m).
- **A place named relative to a landmark may belong to another pass**: place it from the pass that owns that ground (1b).
- **Every table-driven dispatch asserts completeness before the pass** (every species has a builder, every bucket
  exists); replacing a species is a four-place edit and a grep for zero (1b Rift).
- **Write the compass into the geometry header** (`x east, z south, north is -z`); views derive their targets from the
  builder's own selection, never from an index that matched once (1b).
- **Declare a footprint after the overhangs** (horns, eaves, stairs, guy anchors) (1b), **then measure it**: build each def
  alone, push small geometry's vertices through each instance matrix (a box of a box overstates ~1.5x), and fail on any
  piece past its lot. Crowns spread past trunks: give the planting helper the room to the lot line and fit the crown; ropes
  and pennant lines go to posts inside the lot; a plan laid round one anchor is checked whole, not part by part (5v).
- **Name the run axis of every strip helper** (hedge, rill, wall, fence) in its header, and use the same axis everywhere (5v).
- **A random size in another kit's stream** (a biome tree's crown) cannot be capped afterwards: seed that stream from yours,
  replay its first draws to learn the size, reset, call with a scale, and error if it still exceeds (5v).
- **Pinned lots that do not overlap can still differ in level** (18 m at Erewhon's palace and Dome): probe the level at
  every seam as soon as you pin, before views. Then probe the built faces' real gap, not the lots, before designing a
  connector; to join levels move a door, not a room; cut terrain on its grid's vertices; give the world's generic passes
  (retaining walls, tiles) an exclusion box; stand new walls 0.1 m proud of what they meet (5v).
- **A hold or skip that matches by place** (everything inside a polygon) catches too much: match by key, and prove the held
  thing still yields its rooms, furniture and floors with a counter the audit reads (5v).
- **On floating wards, hollow rings or notched piers, test all 4 rotated OBB corners** against the outer polygon, moon-pool/notch
  cutouts and bridge landings; clip every bridge or ramp to both outer rims by 2-step fixed-point ray exit (`rx = -atan2(dy, len)`
  in `'YXZ'`, truss/roof offsets rotated by `_q4`), never centre-to-centre (5aa).
- **In macrotidal or flood settings, coastal actors follow `eta(t)`** (`submergedNonDivers === 0` across low/high spring extremes,
  paired with a fault-injection negative), static shore flora checks against tidal datum, and dynamic fleets that sail away (`visible = false`)
  must not leave empty `REGISTER` volumes behind (`registered-volumes-non-empty`) (5aa).
- **Clip rivers at the sea, overlap them into inland pools**: fade `WATER.flow` at `WATER.open` shorelines (`water-mouths`),
  but overlap a chute 15-35 m *under* upstream and downstream `WATER.still` pools (1 cm below pool level, `endFade: 9`) with a
  $C^1$-continuous centreline (`sin(TAU*t)`, never an unclosed phase jump at the boundary) so dry bank gaps never show (5z).
- **One `KTAGS` store per biome page**: `BIO.init({ tags: '<name>' })` defers store creation to `BIO.bake()`, so a host fragment
  that calls `KTAGS.create` itself splits flora and landform tags across two stores (`export-profile` misses `flora_00000`);
  call `BIO.tagReg()` once after `50-core-tags.js` loads (5z).
- **Lock canals (`KCANAL`) are stepped horizontal water pounds, never an inclined ribbon**: clip `KCITY` street ways against
  the canal prism unless bridged, audit `soffit_y - pound_wlev >= vessel.airDraft + 0.35 m`, and seat overshot/breastshot
  waterwheels to live headrace (`wheel_top + 0.4 m`) and tailrace (`wheel_bottom - 0.15 m`) contours (5z).
- **Curtain walls meeting towers on sloped ground** gap on the downhill face if butted to the outer radius: socket wall
  endpoints `0.35 * R_tower` inside the tower core and carry footings below the lower endpoint (5z).
- **Grass belongs inside settlements too**: populate unpaved lawns, parks, orchards, courtyards and roadside verges inside
  settlements with wind-animated 3D grass swards, strictly masked off paved streets, building footprints, indoor floors and water
  channels; never ship trunkless foliage cones or sparse "stick plants" — couple 3D bark trunks/limbs with wind-reactive crowns
  across seedling, sapling, mature, emergent and deadfall growth stages (5ad).
- **Inset coplanar masonry soffits & clear peering hands**: inset marble/masonry soffits and spandrels `0.02–0.04 m` inside outer
  parapet faces to prevent distance Z-fighting, and clear held hand props (`{}`) + calibrate ocular height when NPCs peer into
  telescopes or walk-up instruments (5ad).
- **Toggleable 6-mode weather + surface snow accumulation**: expose `Auto | Clear | Rain | Storm | Fog | Snow` in dev HUDs, keep
  snow emitters tight round `cam + (0, 8, 0)` (`restart()` on toggle), and pair snowfall with surface snow accumulation on
  upward-facing terrain, roofs and props (5ad).

**Geometry and kits** (one line each; the incidents are in 1b and the stories)
- Replicating a hand-built asset elsewhere: call its own shape generators with its literal numbers, never re-derive (§2).
- Stairs that do not start on the ground take a `flight(y0, y1)`; outside stairs in runs of at most 16 with landings (1b, 5j).
- An instanced dome turned over is a bowl: check anything hung from below at eye level (1b). Single-sided roof domes vanish from
  inside: give walkable domes an inward-wound soffit shell or `DoubleSide` (5z).
- Rotating blades: Euler `'YXZ'` (yaw, then roll about the axle), not a beam basis that flips when vertical (1b).
- A modular wall is a contract: fixed segment length, parts inside `+-L/2`, joins proved by a demo that calls the builders (1b).
- Soft furnishings need a soft primitive (pillow, bolster); a dome exponent that is low is still boxy (1b).
- **Never draw natural igneous outcrops with `BoxGeometry` cubes**: even displaced and textured, boxes read as crates; build
  multi-lobe spheroidal tors from `IcosahedronGeometry(1, 3)` with 3D `KRAND.fbm` exfoliation, sheeting planes, triplanar world
  UVs and ~15% slope burial (5z).
- **Fuse two architectural traditions by structural zone, not by overwriting every part**: e.g. Classical/Near-Eastern stone
  podiums, peristyles, Ishtar portals and rotundas under Southeast Asian tiered roofs (`pyatthat`, `prasat`, `sala-nam`); and
  stand waterside colonnades on a continuous plinth and balustrade, never as bare columns in water (5z).
- One asset on two kit sheets: tag (`kit` as an array, per-sheet row overrides), never copy (1b).
- Parallel building agents: rows and presets from a `row` field, a fragment, prefix and seed block each (1b).
- A long dark line across a big sheet is usually the shadow map's edge: list long instances before fixing geometry (1b).
- Draw parts in their bone's frame and skin rigidly; plant feet in the world; measure pose directions numerically (5k).
- Things placed by a fraction of a curved room clip its wall: offset by the piece's own half-size (5i).
- A hollow body needs a ceiling and storey slabs that are rings; no dark voids, a real opening behind every hole (5r).
- Point a vocabulary test at every kit's source (a regex over `biomes/*/src`), not a list (1b, 5q).
- A correctness check that fires on nearly everything is usually too strict at a boundary (route endpoints at docks) (1b).
- Monopitch / shed roofs need triangular side-gable spandrel prisms (`[wallTop, eaves, ridge]`); flat parapet roofs step the
  slab `-0.08 m` below parapet bases and copings `+0.04 m` proud so rooftop views never z-fight (5z).
- Multi-kit cities seal each kit into `KRATOR_KITS[id]`, pack detail maps into one lazy `DataTexture2DArray` host (constant
  WebGL2 sampler count `<= 16`), and export one shared per-kit GLB library for Godot (5z).

**From reference images to a style** (5v, the Pleasure Domes and the citadel)
- **Read each reference for its rule, not its picture**: one line per image ("every voussoir a check, carried down the
  jambs"), then a table kind-of-room -> wall, floor and ceiling pattern, kept as data; a new reference becomes a row.
- **Split pattern in two**: a repeat that must not slide when a block is resized (courses, checkers, chevrons, paving) is a
  world-aligned shader (stone from world position and the face's dominant axis: one course runs unbroken round wall, pier
  and drum for no triangles); a repeat that follows a curve (voussoirs, receding orders, gores, treads) is instanced
  geometry, the stone chosen by instance colour.
- **Instance colour is a free data channel** on a patterned material (a per-building balance of black and white on one page):
  strip `color_fragment` so it is never shown as colour. Keep every look decision one constant: the owner reverses them.
- **Hollowing an existing solid exposes its hidden slabs** (a lathe dome's floor disc, cornice and band boxes): list every
  primitive crossing the new void and look straight up in the first shot. Indoor trees through a biome species come at the
  species' size: name it, pass a height, look at one first. Tune vein masks on a sunlit face.
- **Budgets bite on the sheet**: a def drawn in three variants costs three times, and builders that ignore `o.v` are still drawn
  `nv` times (`nv: 1` is the fix, not a raised cap); coarser arch curves and fewer gore and baluster segments are the cheap wins.

**Interiors and walkability** (5v; `references/large-buildings.md` for the blueprint method)
- **A large building is room data before geometry**: decide the lore forks first (who sits where, the chamber's shape),
  then rooms as rectangles with floor and height, doors linked to both rooms, a stairs list; ONE drawer builds walls, floors,
  doors and stairs from it, and the furnisher and `core/walk` read the same rooms, so drawing and audit cannot disagree.
- **Run the reach audit in node before a browser** (instantiate, `IX.walk`, stair strips, `KWALK.reach`): seconds, where a
  town page takes 10-30 minutes. `core/walk` takes `[x, z, y]`.
- **Lay out stairs before rooms and doors**: a flight stays inside the room its head reaches; its head needs an opening in
  the landing's wall; check every door against every flight on the same wall line; generate stair fixtures (ry, h, a clear
  front) from the stairs list, never by hand.
- **Doorways need a threshold strip through the wall** (room floors are inset); a tall room's walls cross the upper rooms'
  doors on the same line: walk-only gaps there, and sill floor on both sides of a door through two walls.
- **Overhead boxes become walk floors** (lintels, rails, beams): draw them walk-off. **Hollow only works where the plan's
  footprint matches the builder's blocks**: probe the built blocks' sizes before writing set items; a decorative entrance
  block (iwan, porch) becomes piers and a lintel with the real door in the hollow wall behind.
- **One source per structure**: where a builder draws its own walls, the set item only furnishes (its walk records and hollow
  wrap off), or two sources seal rooms and cover windows.
- **A piece built once at the origin and instanced** registers doors, tags and walk blocks at (0,0): hand them out as templates
  in the piece's frame, re-placed per instance under stable ids; give doors the placed copy, never the holder group.
- **Small round rooms are octagons** (a 16-gon's wall is narrower than a bed); decide early which buildings are residences.
- **Subterranean caverns (`KCAVERN`) with `KSHADOW` off at load receive full sun and hemiLight**: attenuate wall vertex colours
  by distance from `C.opening`, light the deep vault with shadowless `PointLight`s and emissive crystals, and stand the preset
  camera at the foot of the open skylight throat (`C.holeAt(x,z)`) looking into the nave rather than shooting a `cutLayer` hole
  from outside (5z).
- **Closed rooms need a light-cull layer, not a thicker roof**: shadow maps and sky ambient leak (~0.725 luma in a sealed vault).
  Put indoor meshes on an indoor layer bit (`INDOOR_LAYER = 2`, excluded from outdoor sun `light_cull_mask` and sky ambient),
  drive room bounce from a BFS doorway-portal table (`KROOMLIGHT`), chunk indoor `MultiMesh`es (~36 m cells) so shadowed hero
  lamps cull distant rooms, keep `cull_back` on thin partition walls, and drop shadowed ceiling lamps ~0.24 m below mounts (5z).

**Budgets and counting**
- **Count every pass before you look at it**: after any pass change print counts per item and triangles per item
  (instances x geometry triangles), fix the worst three. The small many items are the budget, not the hero trees
  (5b, 5c, 5u). Budget the forest per LOD band; every species needs a far form. Estimate cell x area x acceptance x triangles
  before the first build (a 3 m cell: 28.6M triangles); a fauna `density` is groups per cell (5y).
- **Measure a sector, a forest or a fill before rebuilding it**: the numbers usually say placement, not primitives (1b, 5b).
- **Budget furniture on its own line** (measured + 15%), triangles per type, not per sheet (5d, 5r).
- **Draw the way Godot would**: visibility ranges, baked proxies, texture arrays (Kautoa 1,016 draw calls to 172) (5q).
- **Split `.tex` sidecars before raising texture bit depth, and index merged geometry**: check `check_budgets.py` (`>= 85%` of
  the 16 MB cap) before promoting normals to 8-bit; turn `BIO.INDEX_ITEMS` and indexed shell/clump merges on (saved 500 MB VRAM
  on Ancient's Valley alone) (5z).
- **Multi-kit capitals stay under 16 samplers via `KCITY.createSharedAtlas` (`DataTexture2DArray`, ~5 samplers) and `v=0` prototype
  deduplication** (`2,630` lots in `680` calls); filter foreign kit/biome packs by explicit `keep`/`exclude` lists so zero unsampled
  families trigger `unsampled-pack` (5aa).

**Shaders, colour and the engine**
- **Colours are linear under an sRGB output**: hex on materials and vertex colours renders pale; convert once with
  `convertSRGBToLinear()`; check one known-colour piece first (1b twice, 5d).
- **three.js r128 traps**: `instanceColor` is not in the program cache key (give every InstancedMesh one, white where
  none); `onBeforeCompile` closures with different constants share a program (build the hook with `new Function`);
  no `BufferGeometry.applyQuaternion`; SkinnedMesh materials need `skinning: true`; PMREM `cube_uv_reflection_fragment`
  leaks `#define v0 0.339` and `#define v1 0.276` globally (prefix custom GLSL locals); inject sampler-reading helpers after
  `#include <clipping_planes_pars_fragment>`, never `#include <common>`; `MeshLambertMaterial` has no fragment `normal` in
  `emissivemap_fragment` (pass a vertex varying) (5g, 1b, 5u, 5k, 5z; `references/threejs-pitfalls.md`).
- **Black is a missing input, not a dark texture**: an attribute the shader reads that the item never declared (`attrs:['aN']`
  on leaf cards), a material made after `ATMOS.heightFogScene` ran (hook it again), a carve `fn` returning `0` for `[0]`,
  `vertexColors` with no colour attribute, a dark tint on a coloured card, a hook another hook replaced. Read the material (5y).
  And `BIO.kin` creates vertex-coloured `biome:far` chunk meshes with `!material.map` at `BIO.bake()`: bind a packed bark map
  after bake or exempt `biome:far` in strict texture audits (5z).
  no `BufferGeometry.applyQuaternion`; SkinnedMesh materials need `skinning: true` (5g, 1b, 5u, 5k;
  `references/threejs-pitfalls.md`). Pass per-material numbers as uniforms and key `customProgramCacheKey` on structural flags
  only (97 programs to ~10); tag `KHOOK` composites (`__khst`) so `m.clone()` copies named layers instead of running them twice;
  count linked `ACTIVE_UNIFORMS` samplers (`min(16, GL)`); dilate `alpha < 48` texels on a `{willReadFrequently: true}` canvas (5z).
- **Godot 4.7.2 traps**: never write `ALPHA` or `ALPHA_SCISSOR_THRESHOLD` in an opaque `.gdshader` (kills Early-Z and forces
  fragment-shaded shadow maps across 6 cube faces); `PackedVector3Array` / `PackedInt32Array` inside a `Dictionary` are
  value-copied on read (use reference `Array`s when bucketing); `OmniLight3D` needs `SHADOW_CUBE` on `opengl3` (`gl_compatibility`)
  vs `SHADOW_DUAL_PARABOLOID` on Forward+ (5z; `references/threejs-pitfalls.md`).
- **Split texture packing by engine, and gate POM to flat hero masonry**: inline HTML keeps 3-map `v1` WebP (RGBA lossless WebP
  inflates +89% against the 16 MB cap), while Godot `BC7` pays 1 B/px for RGB and RGBA alike so 2-map `v4`/`v2` cuts VRAM `-33.3%`;
  promote smooth curved surfaces (`roughness < 0.35`, `specular >= 0.45`) to 8-bit normals (`xy8` / `hemi-oct8`) + `mipVariance`;
  apply planar POM only to flat coursed masonry within 25 m; gate leaf backlight by leaf normal; mean-compensate masked erosion
  kernels (`< 5%` RMS bias) so `reliefMask` leaves no shelf at a town's edge (5z).
- **Black is a missing input, not a dark texture**: an attribute the shader reads that the item never declared (`attrs:['aN']`
  on leaf cards), a material made after `ATMOS.heightFogScene` ran (hook it again), a carve `fn` returning `0` for `[0]`,
  `vertexColors` with no colour attribute, a dark tint on a coloured card, a hook another hook replaced. Read the material (5y).
- **Z-fighting is an audit, not a hunt**: at `1–2 km` a 24-bit depth buffer quantizes to `~0.10–0.15 m`, so scan upward (`ny > 0.75`)
  world-space triangles across static + `InstancedMesh` draws by 2D Sutherland–Hodgman (`|dy| < 0.15 m` without `polygonOffset` fails);
  extrude hollow rings and mitered ribbons instead of overlapping wedges/arms, strip `max(y) <= 0.045 m` `BelowGrade` kit skirts on flat
  decks, use extruded gable prisms (never Z-scaled 4-sided `ConeGeometry` spears), and raise `camera.near` (`>= 1.6`) (5k, 5s, 5aa).
- **Frame order and export shapes**: in `91-host-loop.js`, `ticks` run before `SUBS.view`, so a clock-jump `ATMOS.skylight` recapture
  inside a tick must call `SKY.update(0)` before `SL.capture()`; `EXPORT.glb(w)` returns `{json, glb: Uint8Array, stats}` (pass
  `bytes.byteOffset` to `DataView` and skip `BIO.baked`/`WATER.drawn`/`GROUND`/`FAR` in `EXPORT.sceneReader`) (5aa).
- **Wind once with the normal up** (a face on both windings comes out black); prisms want anticlockwise outlines; check
  every new primitive's winding by cross product (5b, 5i, 5p). In `core/engine`, `psurf(mk, (u,v)=>[cos(u*TAU)*r, y, sin(u*TAU)*r])`
  sweeps *clockwise* round `+Y`, so rising `v` (`dy > 0, dr < 0`) faces **inward/downward** (`(-dy, dr)`) and `fixWind()` matches
  indices to that inverted normal (hiding it from universal `winding` while `FrontSide` culls the near dome wall as "reversed
  transparency"): always pass `{flip: true, pole: [0,1,0]}` on outward domes and add a separate inset (`>= 10–12 cm`) inward liner
  for walkable interiors (5ab).
- **Dither every ground layer** (hex-cell bomb, `kdither`); a library set's mean colour is what 500 m shows (5t, 5u).
- **Anything on a clock is a pure function of the clock** (eruptions, felling, traps): stateless, the same in GLSL and
  Godot (5l, 5q). `core/atmos`'s onFrame wants seconds, not milliseconds (5p); `ATMOS.libration` wants world days (5y). The
  shared sky owns the fog (5u). The giant eclipses the sun daily at many longitudes (`ATMOS.sunHidden`): open a page outside
  it, and trace a night at 08:30 to that before moving a preset (5y).
- **Textures**: fill mortar before bricks; re-tile instanced boxes per face in world UV; unroll cone UVs as a cut cone;
  merged furniture takes triplanar detail maps; measure a generated pattern's period before cropping (1b). Full-colour
  `"pattern": true` families (`keep: 0.92–0.96`) want neutral warm-white vertex colour (`0xf6f0ea`, never dark timber palette hexes
  that multiply polychrome formlines/PCBs to brown), whereas `"tint": true, "mute": 0.25` (`keep: 0.35–0.40`) takes palette tints;
  re-apply `svLibMat('plain'|'brass'|'bone'|'flag')` after `core/engine/27-mat.js` so `kits/resources` ore veins stay textured, and
  keep at least one sampled surface per packed family (`0` `packUnsampled`) when wiring replacement textures (5ab).
- **Flattening a kit piece loses** instance colours, size-relative tiling and post-build maps: compare raw, flattened and
  merged side by side under one light (5q). A kit builder may keep state between pieces: build one key twice (5q).

**Verify and probing**
- **Verify by measurement, not by eye**; query the live scene (`page.evaluate` of vertices, boxes, colours) instead of
  re-angling a camera; filter a probe's target by every property, not count alone (1b).
- **Every check gets a negative control that must fail**, on every station, and is proved against the reported bug
  (revert the fix, see it fail) (1b Ring Sea, 5l, 5t, 5u); in node, `T.neg` (checks catalogue).
- **A suspicious regression: same-methodology baseline first** (disable the change, re-run the same measurement) (1b).
- **A failing verify you did not cause: run the committed / upstream page first** (WebGL context loss under memory
  pressure, shader errors upstream) (1b, 5r). The reverse also bites: **a committed page that passes proves nothing about
  `src/`**; it may predate the checks. Rebuild through `tools/build.py` before verifying (5w).
- **Spend GPU time last**: node tests, build, `audit_port`, `make_index`, `check_source`, `check_assembly` (seconds), then a
  SwiftShader probe per page (no lock), then `--assert` once, then `--all-views`. The lock queue is hours (5w).
- **Wait for the run's exit code**, not a word it prints ("syntax OK" matched "OK"; a crashed run prints no FAIL) (5r, 5s).
- **Iterate looks on the GPU, prove headless**: the app's browser pane (a `launch.json` static server, `?v=` cache-bust)
  builds in seconds; a hidden pane runs no frames (drive `pump` and ticks by hand); headless on the real GPU is
  `--use-angle=d3d11`; the GPU verify lock is shared by every session (1b, 5j, 5l, 5q, 5u). In the pane a shot lags a frame
  after `setView` (take two, or load `?view=`); a hidden pane's drawing buffer is 1x1 (`renderer.setSize(800,600,false)`
  before a pixel probe) and core/lod turns every chunk off (`?lod=0`); close the pane before a GPU verify (5x, 13 sessions).
- **Run an assertion pass alone**: screenshots in the same run starve it (5n). A rebuild during a run invalidates it (5l).
- **What a verify reads must be on `window`**: a `var` inside a page's build closure never is, and the check silently never
  runs (Mav's walk-and-reach looked green for weeks; turned on, 370 floors unreached). Expose a probe handle under its own
  name (`window._fooApi`; `window.FOO` beside `var FOO` is an assembly clash) (5v).
- **Measure the number a fix is meant to move, before and after**, and write it down: a fix that built clean moved nothing
  (Locus 390/510 floors both times), and "done" without a number was wrong twice in one round (5v). A brief's suspect is a
  hypothesis: probe the page first (`verify.py <page> --eval`); a fix whose negative control still passes was not the cause (5x).
- **A guard catches only the case that prompted it, and a fallback hides the rest**: a table lookup with a default
  (`BIOME_STYLE[n]||'desert'` drew 17 of 33 open-world biomes as desert), a tolerance scaled to the item's size (sprigs 1 m off
  their twigs passed), a null returned with no error (two of Voth's embassies). Give a lookup a loud miss the verify asserts
  empty, and a guard a second negative from a sibling case, not only the reported one (5x).
- **Time everything that runs at load**: registering every wall in `core/walk` cost 259 s; register on demand (5v).
- **A new universal assert fails untouched pages**: record those as "new check", not regression (5v).
- **Views are code**: after any placement change look at every preset's shot; a camera inside a neighbour passes every
  assert. Probe geometry claims numerically (inside the wall polygon, distance to it, wall thickness) (5v).
- **Untinted metallic gold renders silver** with no environment map: always pass the tint, check the first shot (5v).
- **Huge `page.evaluate` results**: keep them on `window`, read 8 MB slices (100 MB was 28 minutes) (5g).
- **Preset views are found, then checked**, and name their clock and probe (a geyser set off, the night switched);
  a view at a plant's foot stands inside its crown (1b, 5c, 5t).
- **Hiding panels for a shot never hides the canvas's ancestor** (`!e.contains(renderer.domElement)`) (5j).
- **Test every walk key by script**; a key event on `document` bubbles to `window` and fires twice (5d, 5j).
- **Prove a refactor by hashes**: hash every page and manifest before, rebuild, compare; only the intended may differ;
  removing drawing code shifts the random stream (`rngSkip`) (1b, 5d, 5q, 5r).
- **Rooms from inside**: interiors expose the exterior's shortcuts (one block across several buildings is a wall
  through the hall): look from inside every big room (5s). The placer's optional fill in a crowded room takes minutes:
  skip it where a layout fills the room and time every room once before baking (5s).
- **What `--assert` misses, the eye catches**: an interior needs a luma or wall assert per view (an adit passed black inside);
  aim the export box at the feature's own records; measure a raised landform against the ground in a ring round it, and count
  the pits it dams upslope; run a shared kit's own verify after each thing you add to it (5y).

**Shared code and moves** (5v)
- **Moving a fragment into core: delete every per-build copy in the same commit** (a copy with the same name wins over core);
  a deliberate fork is declared `ADAPTED` with its reason and a KNOWN_ISSUES line, never a baseline entry.
- **Stopping a vendored copy** breaks tools that scan the build's `src/` (`check_trades` `EXTRA_SRC`, `dep_allowlist`'s
  vendored lines): grep `tools/` for them. A kit reading an engine from the world that forked it is a backwards edge: allow-list
  it with MODULARITY-PLAN's reason in the same commit.
- **Moving a registry entry** (a room kind into a shared programs file): grep every consumer that guards on the name first.
- **A guest bundle assumes its home page's globals**: grep it for names read outside its closure; guard optional host calls
  (`typeof KDOORHOST !== 'undefined'`). Take a kit's own core list (or `--list-sources`), never a hand-copied list.
- **New fragments only some builds take** go in those builds' `build.py`, not the kit's shared list (other worlds' bundles
  and their pages stay unchanged). `reach.py` counts any build that lists a folder: check `build-inputs.json` before rebuilding.
  Opt-in is a new file, never an edit, and only where no build reads the folder whole (`core/minimap/`, `core/shader/`,
  `core/simulation/77-sim-*.js`; `core/host/` is a listing input of every build importing `host.py`: one new file there read
  88 builds STALE): use the module's own folder or a subfolder, and `tools/reach.py <new file>` must say 0 (5x, ten sessions).
- **A stray `;` in a shared const list** made globals that clobbered another kit's helpers ("poly is not a function"): node
  tests passed; load a page that draws the path. Fix it in core, never by wrapping it in a build.

**Cloud containers and long runs** (5v)
- **A local worktree too**: `python3 tools/lfs_needs.py <build> --pull` (checks catalogue); `git lfs checkout` restores
  from the shared store offline (5w). Make it the first command, before any build: seventeen sessions still met pointers one
  folder at a time, and some builds pack them silently (kits/ancients' tex sidecar; "dmVyc2lvbi" in `textures-decoded` is
  "version https") (5x). When `/home` is a small 20 GB disk and `/tmp` is larger, point LFS storage at `/tmp` first
  (`git config lfs.storage /tmp/krator-git-lfs`) so multi-kit pulls do not fill `/home` (5z).
- **First**: `git lfs install --local`, then `git lfs pull --exclude="archive/**,godot/data/**,host/**"` (or the build's
  `--list-sources`), including run-time side files (`dist/kchar/*.js`, `interiors-core.js`): a pointer read as JS is
  "Unexpected identifier 'https'". `stash`, `checkout --theirs` and merges can turn pages back into pointers: `head -c 40`.
  `git lfs pull` can stage pointer files with no LFS attribute: add by path. `pip install playwright` if missing; a script
  with its own launcher takes `harness.launch_chromium` (the container's Chromium is `chrome-linux64`).
- **SwiftShader is slow and memory is the limit**: a verify takes 3-25 minutes, Erewhon ~4.4 GB and a 32-minute interiors
  audit. One heavy page at a time (never two concurrent headless Chromium processes in an 8 GiB no-swap VM, and at most 1-2
  stations per 10-minute command), from a queue script that writes one result line per page (resumable after a container
  restart or the 2-hour background limit); every `--eval` in the same load; `--cam=x,y,...` with the equals sign (5v, 5z).
  Because `KRATOR_GL=swiftshader` runs with `lane none`, serialize parallel agents' verifies with `flock /tmp/krator-swiftshader.lock`;
  shader program count (`165` vs `45` via `SharedAtlas`) multiplies universal `readPixels`/sampler check time `40x` on Subzero (5aa).
- **Before triaging a merged branch, run the suite on its merge base** in a worktree (16 of 20 failures were old); many tests
  failing together usually share an environmental cause (an unfetched file). A golden failing with no source change is
  Node 22 vs 24 last-bit drift: run it under the other Node before rewriting it. In a container a killed process stays a
  zombie that `kill(pid, 0)` still sees: read `/proc/<pid>/stat`.
- **Experiment in a worktree**, never by swapping a shared source while a batch builds; to attribute a fingerprint or hash
  difference, rebuild that one build with only your change reverted, at the same HEAD.

**Text traps and edits**
- **Assert every scripted edit applied exactly once over its whole block** (`assert s.count(old) == 1`, replace by the
  block's extent, reread the region) (1b twice).
- **Heredocs mangle backslashes and escaped quotes** (`newline='\n'`, `\\'`): use the Edit tool, or write the edit
  script to a scratch file and run it (1b, 5h, 5u). Ten more sessions lost an edit this way in 5x (a raw 0x08 in a regex,
  apostrophes in JS strings); PowerShell here-strings mangle the same text. Python `< 3.12` refuses backslashes inside `{...}`
  f-string expressions (`SyntaxError`) (5z).
- **A rename across builds is three edits**: prose (case-preserving), identifiers and data ids (leave them), the
  owner's quoted words (leave as said); ask the scope when it reaches shared code (1b).
- **Split a fragment over ~60 KB at its section markers into lettered parts**, byte-identical by hash; split interleaved
  code by parsing (espree), not by hand (1b).
- **Commit with `python3 tools/commit.py -F msg.txt`** (checks catalogue); edit text with the Edit tool, never a
  `Set-Content`/`Out-File` pipeline. Never `git commit -F -` or `-m @'...'@` in PowerShell: the message becomes pathspecs
  (eight more sessions in 5x, after the rule). In a PowerShell string `"$_:"` is a parse error: write `"${_}:"`.

**Git, worktrees and processes**
- **Cut from `origin/<branch>` after `git fetch`, never a local `main`**: four sessions reported pages broken "on main" that
  origin/main had fixed days before (stemClump, Verge, Voth, Roketstad, Dhelv). Check `git rev-list --count HEAD..origin/main`
  at the start, and a "broken on main" page on origin/main's tip before reporting it (5x).
- **Commit from your own worktree, based on the remote's main, and rebuild there**; carry edits as a patch
  (`git diff` then `git apply -3`), never as copied files; stage only your paths, never `git add -A`; read
  `git show --stat` before pushing (1b, 5d, 5i).
- **Another session's uncommitted or unpushed work**: never stash or overwrite it; cherry-pick your commits onto the
  remote tip in a temporary worktree; if its fragment is mid-edit, build a throwaway copy with that file from HEAD (1b, 5i, 5r).
- **Merging**: main first, then each branch; generated files (`dist/`, manifests, baseline, `INDEX.md`, `PORT.md`) are
  regenerated, never hand-merged; source conflicts are read; `git add --renormalize` built pages that landed as blobs (1b, 5p, 5t).
  After every merge grep for leftover markers and duplicate keys in Python tables, and run the fast lints (5v). Model data is
  never merged: restore main's folder whole (`--ours` on a folder keeps files the branch added) and run the edit script again
  on it; before a model edit runs, list the built stations whose model window it touches. "Ours then theirs" on an appended
  doc keeps the shared trailing lines once: recount fences. Check each failure against a clean worktree of origin/main (5y).
  Preview conflicts in 0.2 s with `git merge-tree --write-tree --name-only origin/main HEAD` without touching the worktree;
  remember `tools/build.py --all` walks only direct children of `settlements/`, `kits/`, `biomes/`, `openworld/` and skips
  `--preview`, `core/*` demos/charactermodels, `scale-model/model` and `godot/tools/export_spike.py` (5z).
  On `5.1` (`0 m = 1.6 atm`), calibrate `st.jpg` (`5.3–6.35 km` rose-granite, not white snow) and `t.jpg` (`1.5 km` chartreuse,
  `5.6–7.3 km` snow) separately from untouched neighbours and blend by `sstep(20, 240, |En - E_orig|) * perim_feather`; flood
  alpine lakes by carving U-valleys first (`En < wlev_m`, `En[lmask] = natural_bed`, never capsule polylines), carve dense `1 px`
  river chains below divides before `priority_fill`, and unpack `PA.relight` as `(dict, EoF, EnF)` (5z).
- **Never `--write-baseline` a ratchet on a shared branch**: it locks in every other session's findings; add only your own key.
  Never regenerate a shared index whole while other sessions edit it; never commit a diagnostic patch to a shared file (5v).
- **WIP is a claim, not a result**: commit it only behind the fast lints (`dep_graph`, `check_source`, `check_vendor`,
  `check_trades`, `check_assembly`, seconds each), label it, and re-verify it before calling it done (5v). Push it before a
  long verify: a session stopped by its limit loses what it held back (5y, Opal Valley's last two commits).
- **Process tools kill the run you wait on**: `pkill -f` matched its own shell (exit 144); kill by PID or anchored
  pattern, never by session id; stop orphaned headless Chromium by path (`ms-playwright`, `chrome-headless-shell`),
  never by name; one long run per command, absolute paths (1b twice, 5t). `TaskStop` stops the wrapper, not its python,
  node or git children (they verified stale bytes, held `index.lock`): find them by parent PID, `taskkill /T` (four sessions,
  5x). One build per folder at a time; OSError 22 or MemoryError on a loaded machine passes on a retry (seven sessions, 5x).
- **Keep throwaway output out of tracked directories**; keep a fan-out's partial files out of the build's glob (`wip/`),
  and check that `git mv -k` actually moved them (1b, 5o).
- **Publishing the gallery from several sessions**: read the live index right before publishing, replace only your
  card, log the version in `gallery/README.md`; join a part that has room; copy pages byte for byte (1b, 5r, 5t). A version
  holds 256 MiB: null a part's departing paths in the first call, then upload under 60 MB a call; pull every page the gallery
  copies (some sit at a build's root, not `dist/`) and count the parts after the pull (5y).
- **Never write an API key into a file**; a key pasted into chat should be rotated (5n).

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
| 5aa | Macrotidal estuaries (`KTIDE` + `ktide.gd`), a Voth-scale floating capital (`2,630` lots, `0` z-fights across `29k` tris), an inhabited arcology drydock (`Arcoforte` P0–P7), a 4-strand vernacular kit (`shore-kin`), and 92-day sea-nomad fleet campaigns | `references/stories-rounds.md` |
| 5ab | Utari-Kuran diaspora (`timpar-kuran`, `hueru-kuran` nautical totems, `hayrant` monumental Cyber-Totems), `painted-men` revamp (`psurf` dome-winding bug), `hush-kin` white-quartz spires, `dzagh-vardzi` wonders, 4 biomes (`edit_537`), and 15 custom textures | `references/stories-rounds.md` |
| 5ac | Priority 1 8-biome flora revamp (`thedome`, `springhollows`, `arcflow`, `spiderlake`, `compasshills`, `arachnoids`, `swbay`, `tiers`: `24-27` spp each, `36` station pages): `packUnsampled` (`KGROUND` & fringe-bleed `.src`), `sootItems` on linear vertex colours, `BIO.flareJoin` stem-twig anchors, `BIO.range` vs `BIO.grid({lod})`, `KFRONTIER` species promotion | `references/stories-rounds.md` |
| 5ad | Godot-native Skywatch (`720` citizens, `0.00000` ledger, `0` box NPCs, `10` caravaneer + `4` Sasquatch tiers), social/family `Phases A–C`, Equinox *Silent Moot*, split-axle carts + rigged beasts + sequential headway, Character Creator + 3rd-person avatar, `nhighlands` 3D flora + 6-mode weather, 353-station polygon audit (`tiguantin`), and the Godot `.exe` / Great Biome Port master plan | `references/stories-rounds.md` |

## 6. A second settlement in the same world: fork, don't restart

Fork the finished tree: keep the engine fragments, rewrite layout and massing, keep the old contract names, swap the
invariants for the new brief's, re-shoot every preset after the merge, assert route sanity (not only connectivity),
and keep a `KNOWN_ISSUES.md` the build prints. `references/forking-a-world.md`.

## 7. Devtools the user will actually use

A path visualiser on a registry (`PATHVIZ.push`, ribbons with `depthTest:false`); an inspector over registered volumes
(`REGISTER`); a diagnostic surface on `window` (`_place`, `_life`, `_flora`: counts, rejections by reason); a click-probe
HUD with x, z and height; a plan editor in the page whose edits are saved as deltas applied at fixed layout steps (Voth).
In Krator these are core modules (`core/host`, `core/tags`, the inspector and polygon tools: the repo `README.md`).

## Resources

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
