# kits/highlands: port audit

*Written by `tools/audit_port.py` (GODOT-PLAN.md, section 3). Edit the **Tag** and **Note** cells and the text under "Notes": a rerun keeps them and refreshes the numbers. `--reset` retags everything.*

Tags: `[G data]` engine-neutral, port or export · `[G shader]` rewrite once as a .gdshader · `[G native]` Godot has it, keep for the preview · `[web]` host code, quarantine in `core/host/` · `[draw]` a three.js builder whose output crosses over as meshes. "split" in a note means the fragment mixes data with drawing or host code and needs a data pass and a draw pass.

| | [G data] | [G shader] | [G native] | [web] | [draw] |
|---|---|---|---|---|---|
| KB | 309 (38%) | 0 (0%) | 0 (0%) | 0 (0%) | 497 (62%) |

Columns: matching lines per API family. `canvas` is canvas 2D (texture painters), `DOM` and `events` and `loop` are the browser, `shader` is GLSL and shader hooks, `inst` is InstancedMesh, `ray` is Raycaster, `geom` is geometry-kit calls (BOX, F.box, kdef, *Geometry). `store` and `net` should stay 0.

| Fragment | KB | Tag | THREE | canvas | DOM | events | loop | geom | shader | inst | ray | store | net | Note |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `src/70-hl-tex.js` | 21.4 | [draw] | 0 | 19 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | canvas painters: TEX.def or bake |
| `src/71-hl-mat.js` | 8.9 | [draw] | 15 | 0 | 0 | 0 | 0 | 26 | 0 | 0 | 0 | 0 | 0 |  |
| `src/71b-hl-motif.js` | 32.4 | [draw] | 0 | 2 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | canvas painters: TEX.def or bake |
| `src/71c-hl-openings.js` | 5.5 | [draw] | 0 | 0 | 0 | 0 | 0 | 3 | 0 | 0 | 0 | 0 | 0 | real doors and glass: leaves registered in KDOOR (core/door) through IZDOOR.leaf (69e5), panes and room cards as kit items; stable door ids |
| `src/72-hl-helpers.js` | 14.1 | [draw] | 3 | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 |  |
| `src/72c-hl-plan.js` | 8.6 | [draw] | 0 | 0 | 0 | 0 | 0 | 3 | 0 | 0 | 0 | 0 | 0 |  |
| `src/73-hl-carve.js` | 32.1 | [draw] | 7 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | split: data candidate that also draws |
| `src/73b-hl-frame.js` | 32.0 | [draw] | 3 | 6 | 0 | 0 | 0 | 11 | 1 | 0 | 0 | 0 | 0 |  |
| `src/74-rep-dwell.js` | 32.9 | [draw] | 4 | 0 | 0 | 0 | 0 | 5 | 0 | 0 | 0 | 0 | 0 |  |
| `src/75-rep-trade.js` | 46.6 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/76-rep-civic.js` | 44.1 | [draw] | 12 | 0 | 0 | 0 | 0 | 14 | 0 | 0 | 0 | 0 | 0 |  |
| `src/76c-rep-capital.js` | 7.7 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/77-rep-guild.js` | 19.8 | [draw] | 0 | 0 | 0 | 0 | 0 | 3 | 0 | 0 | 0 | 0 | 0 |  |
| `src/77b-rep-guild2.js` | 16.7 | [draw] | 14 | 1 | 0 | 0 | 0 | 7 | 0 | 0 | 0 | 0 | 0 |  |
| `src/77c-rep-hydro.js` | 38.9 | [draw] | 60 | 0 | 0 | 0 | 0 | 44 | 0 | 0 | 0 | 0 | 0 |  |
| `src/78-rep-grand.js` | 58.6 | [draw] | 5 | 0 | 0 | 0 | 0 | 4 | 0 | 0 | 0 | 0 | 0 |  |
| `src/79-rep-land.js` | 27.6 | [draw] | 1 | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | split: data candidate that also draws |
| `src/79b-rep-salvage.js` | 15.1 | [draw] | 5 | 0 | 0 | 0 | 0 | 3 | 0 | 0 | 0 | 0 | 0 |  |
| `src/79c-rep-apoc.js` | 25.5 | [draw] | 2 | 0 | 0 | 0 | 0 | 4 | 0 | 0 | 0 | 0 | 0 |  |
| `src/79d-rep-scrap2.js` | 9.4 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/79e-rep-arco.js` | 12.9 | [draw] | 6 | 2 | 0 | 0 | 0 | 8 | 0 | 0 | 0 | 0 | 0 |  |
| `src/79f-rep-shipbreak.js` | 7.8 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/80-rus-dwell.js` | 22.6 | [draw] | 1 | 0 | 0 | 0 | 0 | 7 | 0 | 0 | 0 | 0 | 0 |  |
| `src/81-rus-village.js` | 28.8 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/81b-rus-salvage.js` | 11.4 | [G data] | 1 | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/81c-rus-trades.js` | 74.8 | [G data] | 1 | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/81d-rus-water.js` | 21.0 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/82-rus-baronial.js` | 66.6 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/88-hl-dress.js` | 10.4 | [draw] | 4 | 0 | 0 | 0 | 0 | 3 | 0 | 0 | 0 | 0 | 0 |  |
| `src/89-hl-trades.js` | 9.1 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | the Voth census table: plain data |
| `src/89y-hl-furnish.js` | 7.6 | [draw] | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | the draw adapter onto core/furnish (2026-10-05): the placement pass is core/furnish/50-core-furnish.js. Kept here: the seed rule (place in the list), the VERN frame, the murals' keep-clear boxes, full detail outside, world-placed town furniture (Roketstad), the shader colour step at kbake |
| `src/94-hl-anim.js` | 2.3 | [draw] | 4 | 0 | 0 | 0 | 0 | 1 | 0 | 1 | 0 | 0 | 0 |  |
| `targets/frontier/88y-hlfr-matlib.js` | 2.1 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | binds the highlands and northbasin packs onto MAT (as the sheet's 88y) |
| `targets/frontier/89z-rows.js` | 2.0 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | the frontier page's rows (SHEET): a row a frame, occupant or register |
| `targets/frontier/91t-hlfr-tags.js` | 2.9 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | the frontier page's REG as core/tags records (the sheet's spellings) |
| `targets/frontier/94f-hlfr-furnish.js` | 3.6 | [draw] | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | furnishes the homesteads' rooms (88r HLF_JOBS) through KratorInteriors and the catalog batch |
| `targets/halls/89z-rows.js` | 3.0 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | the halls page's rows (SHEET): a row a guild, the Frikompanier, the Roketstad kontor's bourse |
| `targets/lake-pirates/88y-lp-matlib.js` | 2.3 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | binds the highlands, northbasin and lakepirates packs onto MAT (as the frontier page's 88y) |
| `targets/lake-pirates/89z-rows.js` | 3.5 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | the lake pirates page's rows (SHEET): the Reaver frames, the Bargewreckers masked and unmasked, the pieces, the coves by stage |
| `targets/lake-pirates/91t-lp-tags.js` | 2.9 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | the page's REG as core/tags records (as the frontier page's 91t) |
| `targets/lake-pirates/94f-lp-furnish.js` | 3.6 | [draw] | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | furnishes the lake pirates' houses' rooms (88r-hl-fr HLF_JOBS) through KratorInteriors |
| `targets/frontier/94f-hlfr-furnish.js` | 3.6 | [draw] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | furnishes the homesteads' rooms (88r HLF_JOBS) through KratorInteriors and the catalog batch |
| `targets/reivers/88y-hlrv-matlib.js` | 2.1 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | binds the highlands and northbasin packs onto MAT (as the frontier's 88y; 88r's MAT.rv* keys) |
| `targets/reivers/89z-rows.js` | 2.5 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | the Reivers page's rows (SHEET): houses by stage and role, the code's pieces, lie-ups, the hold at five stages |
| `targets/reivers/91t-hlrv-tags.js` | 2.9 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | the Reivers page's REG as core/tags records (the frontier's 91t) |
| `targets/reivers/91u-hlrv-ruins.js` | 1.2 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | the shattered stage watched by core/ruins (each burnt house's lot, in the hold too) |
| `targets/reivers/94f-hlrv-furnish.js` | 3.5 | [draw] | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | furnishes the Reivers' rooms (88r RV_JOBS) through KratorInteriors and the catalog batch |
| `targets/sheet/88y-hlsheet-matlib.js` | 3.0 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `targets/sheet/89z-rows.js` | 1.4 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `targets/sheet/91t-hlsheet-tags.js` | 2.9 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |  |

## Notes

Moved with the files from `settlements/highlands/PORT.md` on 2026-11-03 (MODULARITY-PLAN.md step 4); the tags and notes are Highlands'.
The sheet's files (`targets/sheet/`) were added on 2026-11-09 for the kit's own sheet (README.md, "Its own sheet").
The halls' files (`extra/87h*`, `targets/halls/`) were added on 2026-12-07 for `dist/highlands-halls.html` (`build.py --halls`; core/hall, H3).
The frontier's files (`extra/88p-hl-fr-*`, `88q-hl-fr-*`, `88r-hl-fr-*`, `targets/frontier/`) were added on 2026-12-10 for `dist/highlands-frontier.html` (`build.py --frontier`; PLAN-FRONTIER.md HF1): 88p and 88q are [G data] (the record and the planner, plain primitives), 88r is [draw]. HF2 and HF3 (2026-12-10) added `extra/88s-hl-fr-civic.js` ([G data]: the four civic buildings as primitives) and `targets/frontier/94f-hlfr-furnish.js` ([draw]: the furnishing pass).

The Reivers' files (`extra/88p-hl-rv-*` RVMOD and `88q-hl-rv-*` RVPLAN, `88s-hl-rv-code.js` RVCODE and `88u-hl-rv-hold.js` RVHOLD, all [G data]; `88r-hl-rv-draw.js` [draw]; `targets/reivers/`) were added on 2026-12-14 for `dist/highlands-reivers.html` (`build.py --reivers`, PLAN-REIVERS.md). The extras are read by that page only, so they stay out of the table as the frontier's do.
