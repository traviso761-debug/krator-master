# kits/iziz-vernacular: port audit

*Written by `tools/audit_port.py` (GODOT-PLAN.md, section 3). Edit the **Tag** and **Note** cells and the text under "Notes": a rerun keeps them and refreshes the numbers. `--reset` retags everything.*

Tags: `[G data]` engine-neutral, port or export · `[G shader]` rewrite once as a .gdshader · `[G native]` Godot has it, keep for the preview · `[web]` host code, quarantine in `core/host/` · `[draw]` a three.js builder whose output crosses over as meshes. "split" in a note means the fragment mixes data with drawing or host code and needs a data pass and a draw pass.

| | [G data] | [G shader] | [G native] | [web] | [draw] |
|---|---|---|---|---|---|
| KB | 340 (66%) | 3 (1%) | 0 (0%) | 15 (3%) | 159 (31%) |

Columns: matching lines per API family. `canvas` is canvas 2D (texture painters), `DOM` and `events` and `loop` are the browser, `shader` is GLSL and shader hooks, `inst` is InstancedMesh, `ray` is Raycaster, `geom` is geometry-kit calls (BOX, F.box, kdef, *Geometry). `store` and `net` should stay 0.

| Fragment | KB | Tag | THREE | canvas | DOM | events | loop | geom | shader | inst | ray | store | net | Note |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `extra/75-vern-hamlet-extra.js` | 5.7 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | opt-in rural hamlet pieces |
| `extra/88g-iziz-graft-draw.js` | 8.5 | [draw] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | shared 3D donor-accent drawer for H.grafts across Iziz-sphere modular kits |
| `extra/87hc-vnc-chapter-draw.js` | 11.4 | [draw] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | vncDraw: an Order chapterhouse (core/hall frame chapter) drawn for every kit on this layer: the Order's parts the same everywhere, the host's dress for walls, roofs, openings and the tower |
| `extra/87ha-vnh-hall-draw.js` | 18.6 | [draw] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | vnhDraw: a guild or mercenary hall drawn from its core/hall record in a kit's dress, for every kit on the Vernacular's helpers (the Republic reads it in place); an Ancient shell drawn to its measure; VNH_SITES, VNH_FURN |
| `extra/87hr-iz-hall-record.js` | 2.6 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | IZHALL: the Iziz Vernacular's spec on core/hall (KHALL.spec), reuse on: the Watch and the Reliquary in their Ancient shells; no three.js, no DOM |
| `extra/87hs-iz-halls.js` | 4.7 | [draw] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | the Vernacular's dress for vnhDraw and the defs vern_hall_* (lodge, town, great, company, watch, reliquary) |
| `extra/88p-iz-mod-record.js` | 20.7 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | pure IZMOD record engine on KMODHOUSE.create; no three.js, no DOM |
| `extra/88q-iz-mod-parts.js` | 13.7 | [draw] | 0 | 0 | 2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | reusable vernacular modular parts (cornices, strips, awnings, roofs, medallions) |
| `extra/88r-iz-mod-houses.js` | 12.7 | [draw] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | izmodDraw(H) + vern_mod_poor/middle/rich defs, hollow interiors & grafts |
| `src/00-vsheet-head.html` | 1.0 | [web] | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | page shell |
| `src/69b-vern-mat.js` | 14.3 | [draw] | 28 | 8 | 0 | 0 | 0 | 25 | 0 | 0 | 0 | 0 | 0 |  |
| `src/69c-vern-helpers.js` | 22.2 | [draw] | 5 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |  |
| `src/69e-vern-hollow.js` | 15.5 | [G data] | 0 | 0 | 0 | 0 | 0 | 2 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/69e5-iziz-openings.js` | 18.8 | [draw] | 6 | 0 | 0 | 0 | 0 | 2 | 0 | 0 | 0 | 0 | 0 |  |
| `src/69e6-vern-autobody.js` | 11.6 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/69f-iziz-fixtures.js` | 3.0 | [G data] | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | M5: notes the vernacular helpers' doors, windows and lamps in the world frame (THREE.Vector3 for the kit transform only); 91t registers them |
| `src/70-vern-dwellings.js` | 23.6 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/71-vern-trade.js` | 19.3 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/71a-vern-food.js` | 22.4 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/71b-vern-cloth.js` | 22.0 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/71c-vern-craft.js` | 28.2 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/72-vern-civic.js` | 40.4 | [G data] | 0 | 0 | 0 | 0 | 0 | 2 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/73-vern-infra.js` | 8.8 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/73b-vern-works.js` | 31.1 | [draw] | 2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |  |
| `src/73c-vern-land.js` | 34.9 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |  |
| `src/73d-vern-docks.js` | 29.5 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/74-vern-guilds.js` | 35.0 | [draw] | 0 | 0 | 0 | 0 | 0 | 5 | 0 | 0 | 0 | 0 | 0 |  |
| `src/74b-vern-frontier.js` | 37.7 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/74z-vern-trades.js` | 6.4 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/90-vsheet-scene.js` | 8.4 | [web] | 9 | 0 | 1 | 0 | 0 | 2 | 0 | 0 | 0 | 0 | 0 |  |
| `src/95-vsheet-doors.js` | 1.9 | [web] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | page shell: binds the doors to core/door's host and the frame |
| `src/99-vsheet-start.js` | 3.9 | [web] | 0 | 0 | 1 | 0 | 1 | 0 | 0 | 1 | 0 | 0 | 0 | split: data inside host code |
| `src/99-vsheet-tail.html` | 0.0 | [web] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | page shell |
| `extra/91v-vnh-hall-views.js` | 1.6 | [web] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | host: the halls pages' camera views (shared with the Republic's page) |
| `extra/94h-vnh-hall-furnish.js` | 1.4 | [draw] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | the halls' furnishing pass: VNH_FURN built with the catalog's code, registered in core/tags first (shared with the Republic's page) |
| `targets/halls/89z-rows.js` | 3.2 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | the halls page's rows (SHEET): a row a guild, the mercenaries of Iziz, the Watch and the Reliquary solid and cut |
| `targets/modular/88y-vsheet-matlib.js` | 1.3 | [G shader] | 1 | 0 | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | material library bind for modular sheet |
| `targets/modular/89z-rows.js` | 2.1 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | modular sheet rows & Cross-Kit Detail Mix showcase |
| `targets/modular/91t-vsheet-tags.js` | 1.8 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | REG into core/tags for modular sheet |
| `targets/modular/94m-vsheet-furnish.js` | 2.4 | [draw] | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | furnishes hollow modular dwellings on modular sheet |
| `targets/sheet/88y-vsheet-matlib.js` | 2.2 | [G shader] | 1 | 0 | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 0 |  |
| `targets/sheet/89z-rows.js` | 4.1 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `targets/sheet/91t-vsheet-tags.js` | 2.7 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |  |

## Notes

Moved with the files from `settlements/iziz/PORT.md` on 2026-11-03 (MODULARITY-PLAN.md step 4); the tags and notes are Iziz's.
The sheet's files (`targets/sheet/`, `src/*-vsheet-*`) were added on 2026-11-09 for the kit's own sheet (README.md, "Its own sheet").
