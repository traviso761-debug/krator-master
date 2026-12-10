# The five frontier kits, merged: tips, pitfalls, bugs and skill updates (2026-12-10)

Branch `claude/project-thread-dpjb5y` merges, off `main` at `80de20799`, the five draft or open PRs of the owner's
"Yuni homestead modular building set" project. Each is a new spec on `core/modhouse` with its own page, its interiors read
back by `tools/asbuilt`, and an opt-in `core/hamlet` row:

| PR | Branch | Kit | Page (`tools/build.py ...`) | Plan |
|---|---|---|---|---|
| 24 | `claude/project-thread-f5fnpv` | Yuni SE-basin frontier, `YFMOD` | `kits/yuni --frontier` | `kits/yuni/PLAN-FRONTIER.md` |
| 25 | `claude/project-thread-4w7nlg` | Dilihan/Jimjam north-basin frontier, `DLFMOD`, Boatmurder, shared `kits/north-basin` | `kits/dilihan --frontier` | `kits/dilihan/PLAN-FRONTIER.md` |
| 26 | `claude/project-thread-y3x9i3` | Iziz Vernacular desert tier, `IZDMOD` | `kits/iziz-vernacular --desert` | `kits/iziz-vernacular/PLAN-DESERT.md` |
| 27 | `claude/project-thread-qjwn3u` | Highlander north-basin frontier, `HLFR_MOD` (reads `kits/north-basin`; contains PR 25 up to `3a13957fd`) | `kits/highlands --frontier` | `kits/highlands/PLAN-FRONTIER.md` |
| 28 | `claude/project-thread-cjfl63` | Voth Throne colonies, `VCMOD` | static `settlements/voth/catalog/colony-interiors.html` | `settlements/voth/catalog/PLAN-COLONY.md` |

The five PRs are left as they were. This branch is not merged into `main`.

## 1. The merge as done

Order: 25, 27, 24, 26, 28 (27 already held most of 25, so 25 first keeps its newer graveyard commit `2b1c793f8`).
Every merge was `git merge --no-commit`, then `tools/commit.py -F`, with `GIT_LFS_SKIP_SMUDGE=1` (the checkout is pointers).

Conflicts, all in shared lists, and how each was taken:

- `tools/test_all.py` `ASBUILT_NIGHTLY`: every PR appended its page at the same place. Kept all five.
- `tools/asbuilt/budgets.json`: two PRs added a page's block at the same place. Merged as JSON (a three-way merge of the
  dicts), never by hand on the text.
- `core/materials/PROMPTS-NEEDED.md`: PR 25 and PR 26 **both numbered their new section 98**. The north-basin sections keep
  98 (diatomite) and 99 (sod blocks); the Iziz desert's cardon ribs became **section 100** (`PLAN-DESERT.md` says so now), and
  the count line reads 12.
- `TODO.md` "Ride along with the next all-builds rebuild", `core/hamlet/README.md`'s row table, `core/PORT.md`: both sides kept.

Not a conflict, but worth knowing: **two hamlet rows share the prefix 25** (`core/hamlet/ext/25-hamlet-dilihan-frontier.js`
and `25-hamlet-iziz-desert.js`). Both are opt-in and read only by their tests today, so nothing breaks; renumber one
(the Iziz desert to `28`) before a page lists both. `core/hamlet/README.md` still has no row for either 25.

Rebuilt by the merge, verified on SwiftShader (`verify.py --assert`, then `tools/asbuilt ... --assert budgets.json`):

- `kits/dilihan --frontier`: **its page changed** because it reads the Iziz Vernacular's `src/71`-`73`, which PR 26 changed
  (dark plates made real). `check_stale` found it; neither PR alone could.
- `kits/highlands --frontier`: byte-identical page; only its `build-inputs.json` (the `kits/interiors/sets/` listing) moved.
- `kits/yuni --frontier`, `kits/iziz-vernacular --desert`: rebuilt after the two lint fixes below.
- `settlements/voth/catalog/colony-interiors.html`: static, no build; as-built gate passes.

Two lint failures each PR carried on its own, fixed here: `kits/yuni/src/59h` `st.risers||10` (check_source ORNUM) and
`kits/iziz-vernacular/targets/desert/88y2` assigning `window._materials` a second time (check_assembly CLASH: it now extends
88y's table in place).

Still red, and not from these PRs (red on `main` too): `core/hamlet/test-hamlet.js` (one biome `harvest.wood` tag check),
`check_budgets` page caps on `settlements/tempest` and `kits/shumari-modular`, `kit_pack --check-manifest` on eternian and
xanadu, `bake_mantis.js --check`.

**Left for the integration session (the full `test_all.py`):** about 70 pages read `kits/interiors/sets/` as a folder listing,
so PR 26's new `sets/iziz-desert.js` marks them STALE in `check_stale` though their bytes cannot change (the set is taken by
the desert page only). Rebuilding them only refreshes `build-inputs.json`; it rides with the next all-builds rebuild. The GPU
lanes have not seen any of the five pages (cloud sessions have no GPU).

## 2. Pitfalls and bugs the five threads hit

### Geometry and look

- **Roof and gable gaps between cells** (Voth colony, `ed9f5d96e`, `8aa0cac35`). A modular house drawn a roof per cell
  opens slits where cells meet. Fixes: a saddle end that another cell abuts is a *shared end* (no overhang, gable or horn; the
  strips run on to the neighbour's roof); ridge strips overlap 0.2 m; the gable fills up to the roof's own line; a horned
  roof's strips are as thick as their step to the next strip, so the sweep does not open; an end butted against a taller
  neighbour is *buried* (runs on under its slope, no gable); small annex roofs sit on their wall plates with boarded gables;
  an open shed on a gable end is a lean-to under the eave, not a roof of its own 0.8 m away; the main row draws **one roof**
  (material, horns, pitch), not a patchwork per cell; a tower's roof sits on its fighting storey, not through it.
- **Black void doors and windows** (the owner's standing rule: none, anywhere). Every thread had them: dark plates for doors,
  windows, badgir slots, arrow slits, oven and kiln mouths, cisterns, wells, drains, brazier beds, salvaged panels. Draw the
  real thing: a locked leaf with a stoop, shutters or louvres, gut panes, iron fire doors and grates, water, ash, earth,
  planks, a rolled-up felt or hide door, a lit room card. **Use the same `rng()` draws** when swapping a plate for a surface so
  nothing else moves (`0477516ad`). The Iziz verify counts dark voids; aim for 0 on every sheet.
- **A dark tint on a dark library map reads as a void.** The wood sets are dark; door leaves and timber are tinted light
  (`aa6ebbdd4`).
- **Fallback colours multiply the bound map** (Highlands `88r`/`88y`): a dark procedural fallback colour left on a material
  that later binds a library set draws that set near black. Set the bound family's colour to white (`88y` does for `hfBasalt`).
- **Doors in arches** (Yuni, `1b27d83b7`): a square plank leaf inside a parabola as wide as the leaf crosses the curve at its
  top corners. Spring the arch from jambs at the leaf's top over a tympanum (a flat lintel where the wall has no room), and
  give the door no reveal.
- **Barred doors, curtains, patches and wall dress block doorways** (Yuni `640464581`, Iziz D3 review, Voth `09caa5f36`): the
  bar leans beside the door, curtains are tied aside, repair patches keep clear of openings, bands and dress stop at doorways.
  The as-built pass finds these; read its findings before the owner's shots.

### Interiors and reach

- **Rooms nobody can reach.** Plan the interior as `kits/interiors` items from the record and test reach in node before any
  page: every frontier kit has a `test-*-interiors.js` over thousands of houses. Yuni joins cells by one 0.8 m doorway mid
  shared wall (`YFMOD.links`) so no planned partition lands where no wall is drawn; Dilihan's rule is "a door to every room".
- **The stair limit on stepped towers** (Iziz merchant tower, `02912d8fd`): the planner runs a stair or ladder only along a wall
  both storeys' inner polygons share (`kits/interiors/API.md`, "The planner's door and stair rules"). A tower that steps in on
  every side gets no stair above the first floor. Step it in on two sides only (front and east) with the back and west flush.
- **Order of rooms in a programme can put furniture over a ladder well** (the family storey lists kitchen before living to keep
  a court lamp off the well; as-built "piece over a void").
- **Count every planned door in `KDOORCUT`** and cut it in both cells' walls with one leaf; `verify.py --assert` fails an uncut
  door. Frontier totals: Yuni 81/81, Dilihan 120/120, Highlands 158/158.
- **A byre under 8 m2 has no catalog stable piece**: call it a fodder store, or the as-built pass flags it unfurnished.
- **Ruins**: a failing house's fallen vault or roof is watched by `core/ruins` (Iziz `IZDMOD.collapsed`, Voth's abandoned rows);
  never collapse the entrance, an iwan, a hall or a cell another opens through.

### Textures

- **Pink (magenta) wattle**: the library's `fibre.wicker` is a magenta-keyed cut-out, not a solid surface. Wattle is
  `fibre.cane` now (`kits/north-basin`, `3a13957fd`). Check a set's `meta.json` for a key colour before binding it to a wall.
- **Near-black basalt**: the basalt set read almost black; north-basin basalt is tinted to a mean of 0.56.
- **A kit's pack grows every page that carries it.** Adding the desert families to the Iziz Vernacular's pack would have grown
  Verge, Dilihan, Jimjam and Blakhed by about 4 MB. Give a tier its own pack (`desert/materials.json`, key `iziz-desert`; the
  north basin's `northbasin`) bound as a second pack beside the kit's.
- **New palette families change every page on the palette.** Yuni's basalt, rammed, turf and felt live on the frontier page
  only (`06-yf-families.js`) until the all-builds rebuild moves them into the Yuni and Locus palettes (the owner, 2026-12-10).
- **Meshy textures need a machine with the Meshy connector**: cloud sessions have none. Run
  `tools/textures/gen_meshy.py plan --ids rock.diatomite,wall.sod.blocks,wood.cactus.rib` on the owner's machine
  (`PROMPTS-NEEDED.md` sections 98-100).

### Tooling and environment

- **Rebuilding Marr leaves a bad build record.** `kits/marr`'s build mirrors its pages into `settlements/marr`, and its
  `build-inputs.json` then lists them as its own outputs; the next build fails `matlib_pack`'s page-packs check. Strip those
  rows after every `kits/marr` build until the tool is fixed (a tooling gap; not fixed here).
- **No GPU in cloud sessions.** Verify on SwiftShader (`KRATOR_GL` unset) and say so; the GPU-lane pass waits for the owner's
  machine. `pip install playwright` first; the harness launches `/opt/pw-browsers/chromium` itself, but a standalone script
  (Voth's `shoot.py`) needs `executable_path='/opt/pw-browsers/chromium'`, since the pip package pins a newer build.
- **A fresh checkout is LFS pointers.** `python3 tools/lfs_needs.py <build> --pages --pull` before a build or verify.
- **`check_stale` after a merge** finds pages a shared change reached across branches (the Dilihan page here). Compare its
  findings against `main`'s and each branch's to tell the merge's own from the old ones.
- **Stale pages on `main` that are not yours** (`iziz-vernacular-modular`, `dilihan-modular`, the `kits/interiors` sheets): do
  not commit their rebuilds on a kit branch.
- **Two sessions numbering the same thing** (PROMPTS-NEEDED sections, `core/hamlet/ext` prefixes): claim a number in the plan
  file and check the other open branches before taking it.
- **`tools/asbuilt` on a static page** served from the repo root needs the adapter header `asbuilt-root: repo` (added by PR 28).

## 3. Suggested skill updates

Proposals only: none of the skills was edited on this branch.

### `painting-to-3d-world` (`.claude/skills/painting-to-3d-world/SKILL.md`, and the account copy)

- Add a stories row: "5ah | Five frontier tiers on `core/modhouse` in parallel threads, merged: shared lists (ASBUILT_NIGHTLY,
  budgets, PROMPTS-NEEDED numbers, hamlet ext prefixes), a cross-branch stale page, roof gaps, black voids, stepped-tower stairs"
  pointing at this file.
- In "Modular house kits (`KMODHOUSE`)": a row of cells draws one roof; shared ends, buried ends, lean-to sheds; ridge strips
  overlap; the gable fills to the roof line (the Voth fixes above).
- In "Interiors, walkability & lighting": the stair rule (a stair needs a wall both storeys share), so a stepped tower steps on
  two sides; join cells by a doorway in the shared wall; count every planned door in `KDOORCUT`.
- In the pitfall table: "A black void opening" with its detector (the verify's dark-void count) and fix (a real leaf, shutter or
  surface on the same `rng()` draws); "a dark fallback colour multiplies a bound map to black"; "a magenta-keyed set bound to a
  solid wall".
- In "Texture gaps": give a tier its own pack rather than growing a shared kit's pack.

### `krator-props-and-furniture` (`.claude/skills/krator-props-and-furniture/SKILL.md`)

- The catalog has no stable piece under 8 m2; small byres are fodder stores.
- Furniture order in a programme can place a piece over a ladder or stair well; the as-built "piece over a void" finds it.
- Door dress (bars, curtains, patches) stands beside or aside, never across the opening.

### `godot-worldbuilding` (`.claude/skills/godot-worldbuilding/SKILL.md`)

- The five kits are three.js pages; only the Iziz desert has a Godot pack so far (`kit_pack --smoke iziz-vernacular`). Mantis's
  tower and shrine swap is done data-side but **not checked in Godot**. The roof-gap and black-void rules above apply to the
  `kit_pack.py` ports too.

### `character-modeling` (anthropic-skills and the repo copy)

- Nothing from these threads touches characters. The one shared lesson: Meshy work (textures as well as models) runs where the
  Meshy connector is, not in a cloud session.

### A repo `CLAUDE.md` line (for the owner to decide)

- "Before numbering a new `PROMPTS-NEEDED.md` section or a `core/hamlet/ext` row, check the open branches' numbers."
