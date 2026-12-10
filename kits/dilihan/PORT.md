# kits/dilihan: port audit

*Written by `tools/audit_port.py` (GODOT-PLAN.md, section 3). Edit the **Tag** and **Note** cells and the text under "Notes": a rerun keeps them and refreshes the numbers. `--reset` retags everything.*

Tags: `[G data]` engine-neutral, port or export · `[G shader]` rewrite once as a .gdshader · `[G native]` Godot has it, keep for the preview · `[web]` host code, quarantine in `core/host/` · `[draw]` a three.js builder whose output crosses over as meshes. "split" in a note means the fragment mixes data with drawing or host code and needs a data pass and a draw pass.

| | [G data] | [G shader] | [G native] | [web] | [draw] |
|---|---|---|---|---|---|
| KB | 24 (15%) | 0 (0%) | 0 (0%) | 6 (4%) | 124 (81%) |

Columns: matching lines per API family. `canvas` is canvas 2D (texture painters), `DOM` and `events` and `loop` are the browser, `shader` is GLSL and shader hooks, `inst` is InstancedMesh, `ray` is Raycaster, `geom` is geometry-kit calls (BOX, F.box, kdef, *Geometry). `store` and `net` should stay 0.

| Fragment | KB | Tag | THREE | canvas | DOM | events | loop | geom | shader | inst | ray | store | net | Note |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `src/69r-dil-mat.js` | 9.4 | [draw] | 15 | 3 | 0 | 0 | 0 | 27 | 0 | 0 | 0 | 0 | 0 | kiln-brick palette, deterministic fallback maps & kit items |
| `src/69s-dil-helpers.js` | 23.8 | [draw] | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | passive-cooling courtyard, jali, louver, shade-sail & monitor helpers |
| `src/70d-dil-dwell.js` | 25.5 | [draw] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 7 dwellings (poor dogtrot/yard, mid courtyard/veranda/windwell, rich villa/manor) |
| `src/71d-dil-trade.js` | 32.9 | [draw] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 12 markets, courtyard inns & ventilated monsoon workshops |
| `src/72d-dil-civic.js` | 32.0 | [draw] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 5 civic cooling baths, customs loggia, guildhall, barracks & sun-court shrine |
| `src/73d-dil-trades.js` | 6.4 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | Voth census trades table (DL_TRADES) & dlTradesAudit |
| `targets/frontier/88y-dlfr-matlib.js` | 2.2 | [web] | 1 | 0 | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | KMAT.bindMat (dilihan + northbasin packs) & KMAT.adapter for the frontier sheet |
| `targets/frontier/89z-rows.js` | 3.5 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 4 DLFMOD frontier rows (D1: vault rows, claims, bench houses, dome courts) |
| `targets/frontier/91t-dlfr-tags.js` | 2.2 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | KTAGS.page registration of frontier REG sites & IZFIX children |
| `targets/halls/89z-rows.js` | 1.0 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `targets/modular/88y-dlmod-matlib.js` | 1.7 | [web] | 1 | 0 | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | KMAT.bindMat & KMAT.adapter for the modular sheet |
| `targets/modular/89z-rows.js` | 3.2 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 3 DILMOD tier rows (6 seeds each) + Mixed Street detailMix row |
| `targets/modular/91t-dlmod-tags.js` | 2.2 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | KTAGS.page registration of modular REG sites & IZFIX children |
| `targets/modular/95j-dlmod-doors.js` | 0.4 | [web] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | records unlocked hollow doors on window._hollowDoors |
| `targets/sheet/88y-dlsheet-matlib.js` | 1.9 | [web] | 1 | 0 | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | KMAT.bindMat & KMAT.adapter for the kit sheet |
| `targets/sheet/89z-rows.js` | 3.0 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 4 showcase rows including Mixed Street - Dilihan and Iziz Vernacular |
| `targets/sheet/91t-dlsheet-tags.js` | 2.2 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | KTAGS.page registration of REG sites & IZFIX children |

## Notes

Read in place, not tagged here: `kits/ancients` runtime, `kits/iziz-vernacular` (`69b..74z` and `sheet.py` shell), and core modules (`core/rand`, `core/tags`, `core/walk`, `core/door`, `core/host`, `core/atmos/placeholder`, `core/materials`).

Opt-in modular houses (`extra/`, bundled under `python build.py --modular` -> `dist/dilihan-modular.html`):
- `extra/88p-dil-mod-record.js`: `[G data]` — `DILMOD` engine-neutral modular house record on `KMODHOUSE` (`kitId: 'dilihan'`, `lockedSlots: ['frame', 'F.roof', 'brick_bond', 'cooling']`).
- `extra/88q-dil-mod-parts.js`: `[draw]` — hollow-safe kiln-brick wing & louvered/jali/door part drawers (`DILMOD_DRAW`).
- `extra/88s-dil-frontier-record.js`: `[G data]` — `DLFMOD`, the north-basin frontier homesteads' record on `KMODHOUSE` (`kitId: 'dilihan-frontier'`; `PLAN-FRONTIER.md`, steps D0 and D1). Read by `dist/dilihan-frontier.html` (`build.py --frontier`).
- `extra/88t-dil-frontier-plan.js`: `[G data]` — `DLFPLAN`, a frontier record laid out as plain primitives (`NBHULK.P`, `kits/north-basin/src/40-nb-hulk-record.js`, read in place); a Godot importer reads the same list.
- `extra/88u-dil-frontier-houses.js`: `[draw]` — the primitives as kit items (`dlf_<kind>_<family>`), door leaves as `IZDOOR` doors, `MAT.nb*`; `VERN.def` `dil_fr_poor`, `dil_fr_middle`, `dil_fr_rich`, `dil_fr_civic`, `dil_fr_boatmurder`, `dil_fr_wreckcamp`.
- `tests/test-frontier-hollow.js`: the hollow plan (88t `{hollow}`): nothing inside a room, every planned door cut.
- `extra/88v-dil-boatmurder.js`: `[G data]` — `DLFBM`, Boatmurder in its pile of hulks (rooms in the holds, decks, gangways, the admiralty, the gate, the settler ring) and the Hull-Breakers' wreck camps, as records and as `NBHULK.P` primitives (`planTown`, `planCamp`).
- `targets/frontier/88y-dlfr-matlib.js`: `[web]` — binds the `dilihan` and `northbasin` packs onto `MAT` and writes the material records.
- `targets/frontier/89z-rows.js`: `[G data]` — the frontier page's rows (`SHEET`).
- `targets/frontier/91t-dlfr-tags.js`: `[G data]` — `KTAGS.page` registration of the frontier page's volumes and doors.
- `extra/88r-dil-mod-houses.js`: `[draw]` — `dilModDraw` & `VERN.def` registrations (`dil_mod_poor`, `dil_mod_middle`, `dil_mod_rich`, `nv: 8`, seeds `39801..39839`).
