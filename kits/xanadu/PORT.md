# kits/xanadu: port audit

*Written by `tools/audit_port.py` (GODOT-PLAN.md, section 3). Edit the **Tag** and **Note** cells and the text under "Notes": a rerun keeps them and refreshes the numbers. `--reset` retags everything.*

Tags: `[G data]` engine-neutral, port or export · `[G shader]` rewrite once as a .gdshader · `[G native]` Godot has it, keep for the preview · `[web]` host code, quarantine in `core/host/` · `[draw]` a three.js builder whose output crosses over as meshes. "split" in a note means the fragment mixes data with drawing or host code and needs a data pass and a draw pass.

| | [G data] | [G shader] | [G native] | [web] | [draw] |
|---|---|---|---|---|---|
| KB | 428 (54%) | 0 (0%) | 0 (0%) | 42 (5%) | 327 (41%) |

Columns: matching lines per API family. `canvas` is canvas 2D (texture painters), `DOM` and `events` and `loop` are the browser, `shader` is GLSL and shader hooks, `inst` is InstancedMesh, `ray` is Raycaster, `geom` is geometry-kit calls (BOX, F.box, kdef, *Geometry). `store` and `net` should stay 0.

| Fragment | KB | Tag | THREE | canvas | DOM | events | loop | geom | shader | inst | ray | store | net | Note |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `src/70-xa-tex.js` | 10.1 | [draw] | 0 | 13 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | canvas painters: TEX.def or bake |
| `src/71-xa-mat.js` | 11.3 | [draw] | 16 | 0 | 0 | 0 | 0 | 30 | 2 | 0 | 0 | 0 | 0 |  |
| `src/71c-xa-openings.js` | 3.4 | [draw] | 0 | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | real doors and glass: leaves registered in KDOOR (core/door) through IZDOOR.leaf (69e5), panes and room cards as kit items; stable door ids |
| `src/72-xa-helpers.js` | 43.0 | [draw] | 9 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |  |
| `src/74-xa-dwell.js` | 25.3 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/75-xa-trade.js` | 8.5 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/76-xa-farm.js` | 18.6 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/77-xa-sacred.js` | 11.3 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/78-xa-palace.js` | 10.3 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/78a-xa-pattern-data.js` | 6.3 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | the black-and-white pattern system's data (XPAT: the stones, each pattern's sizes, the room kinds' dress, the arch curves, the fret): a Godot ShaderMaterial per pattern reads the same table |
| `src/78b-xa-pattern.js` | 21.3 | [draw] | 20 | 0 | 0 | 0 | 0 | 18 | 4 | 0 | 0 | 0 | 0 | the patterns' materials (one onBeforeCompile hook on world position: rewrite once as a .gdshader per kind, [G shader]), their kit items and the helpers that draw with them (arches, voussoirs, orders, gores, rings, runner) |
| `src/78c-xa-dome-plan.js` | 12.5 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | the Pleasure Dome's plan: rooms, openings, and the walls worked out from them (xdomePlan); no three.js, no geometry, no DOM |
| `src/78d-xa-dome-in.js` | 28.2 | [draw] | 0 | 0 | 0 | 0 | 0 | 6 | 0 | 0 | 0 | 0 | 0 | draws 78c's plan through 78b's helpers; writes core/walk (KWALK) and core/door (IZDOOR.leaf) records as it draws |
| `src/78l-xa-moorish-data.js` | 4.9 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | XMOOR: the citadel's arch outlines, muqarnas cells, star ceilings, barrel section as plain numbers (Godot builds from them) |
| `src/78m-xa-moorish.js` | 21.9 | [draw] | 12 | 0 | 0 | 0 | 0 | 17 | 2 | 0 | 0 | 0 | 0 | the Moorish and Mughal materials, geometry items and helpers (arch heads, muqarnas, star ceilings, vaults, jali, iwan, water) |
| `src/78n-xa-citadel.js` | 39.4 | [web] | 0 | 0 | 1 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | the citadel's builders: walls, floors, doors and stairs drawn from the interior set's rooms (sets/xanadu-citadel.js); window._citadel |
| `src/78o-xa-golden-way.js` | 24.0 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/79-xa-guild.js` | 17.2 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/80-xa-military.js` | 16.8 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/80f-xa-fort-data.js` | 31.1 | [G data] | 0 | 0 | 0 | 0 | 0 | 6 | 0 | 0 | 0 | 0 | 0 | XFORT: the fort plan as records and its rules; no three.js, no DOM (node-tested: tests/test-fort.js; "box" is its own word, not geometry) |
| `src/80g-xa-fort.js` | 51.5 | [draw] | 4 | 0 | 0 | 0 | 0 | 6 | 0 | 0 | 0 | 0 | 0 | draws XFORT's plan; heaps through KRUBBLE |
| `src/81-xa-public.js` | 11.3 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/82-xa-hill.js` | 2.9 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/83-xa-turk.js` | 23.8 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/84-xa-grandbath.js` | 10.5 | [draw] | 2 | 2 | 0 | 0 | 0 | 2 | 0 | 0 | 0 | 0 | 0 |  |
| `src/85-xa-water.js` | 11.9 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/85b-xa-garden.js` | 21.2 | [draw] | 0 | 6 | 0 | 0 | 0 | 3 | 0 | 0 | 0 | 0 | 0 | canvas painters: TEX.def or bake |
| `src/86-xa-vizier.js` | 8.5 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/86b-xa-plants.js` | 5.5 | [draw] | 1 | 0 | 0 | 0 | 0 | 1 | 1 | 0 | 0 | 0 | 0 | split: data candidate that also draws |
| `src/87-xa-spicer.js` | 9.3 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/87b-xa-andean.js` | 12.4 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/87c-xa-erewhon.js` | 25.0 | [draw] | 9 | 0 | 0 | 0 | 0 | 4 | 0 | 0 | 0 | 0 | 0 |  |
| `src/87k-xa-lake-trades.js` | 11.3 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/87k2-xa-slate-wall.js` | 6.8 | [draw] | 2 | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 |  |
| `src/87s-xs-mat.js` | 3.9 | [draw] | 10 | 0 | 0 | 0 | 0 | 18 | 0 | 0 | 0 | 0 | 0 | Scrap Xanadu (opt-in, xanadu.py SCRAP): kit items over core/materials; the one-sheet panel UVs and the I-girder |
| `src/87t-xs-helpers.js` | 13.1 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | Scrap Xanadu: the xnXS* vocabulary (kput records only); per-panel variation from KRAND.hash |
| `src/87u-xs-build.js` | 31.2 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | Scrap Xanadu: the fifteen xa_scrap_* defs |
| `src/87v-xs-poor.js` | 19.6 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | Scrap Xanadu: the poor tier and the farm (tanks, silos, hull vaults, bottle walls, glint cones; kput records only) |
| `src/88-xa-dress.js` | 12.0 | [draw] | 3 | 6 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | canvas painters: TEX.def or bake |
| `src/88c-xa-caravanserai.js` | 4.9 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/88d-xa-lakecraft.js` | 5.8 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/88e-xa-stall.js` | 1.6 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/88f-xa-harbour.js` | 25.6 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/88g-xa-works.js` | 51.6 | [draw] | 2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |  |
| `src/88h-xa-gihon.js` | 9.3 | [G data] | 0 | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/88k-xa-landing.js` | 18.5 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/88l-xa-mine-works.js` | 9.9 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/89-xa-trades.js` | 4.7 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | the Voth census table: plain data |
| `extra/88s-xs-mod-record.js` | 15.6 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | XSMOD: Scrap Xanadu modular record on core/modhouse; no three.js, no DOM |
| `extra/88t-xs-mod-parts.js` | 8.9 | [draw] | 0 | 0 | 0 | 0 | 0 | 4 | 0 | 0 | 0 | 0 | 0 | XSMOD_DRAW parts & xsTankBody hollow tank shell |
| `extra/88u-xs-mod-houses.js` | 10.6 | [draw] | 0 | 0 | 0 | 0 | 0 | 4 | 0 | 0 | 0 | 0 | xsmodDraw & xa_scrap_mod_poor/middle/rich defs |
| `extra/77a-xa-statue-cast.js` | 822.5 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | the Prismatic Orders' statues, packed (settlements/xanadu/statues/pack_prismatic.py; there until 2026-12-07): arrays of numbers, xaStatueGeo |
| `extra/77b-xa-shrines.js` | 3.4 | [draw] | 5 | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | xnStatue: an Order's image as a mesh; the roadside shrines (xa_shrine_*). The temples' great sanctums draw the image through it |
| `extra/88v-xt-orders.js` | 10.3 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | XORDER: the eight Prismatic Orders as data (PLAN-MODULAR-TEMPLES.md); no three.js, no DOM; on dist/xanadu-temples.html (build.py --temples) |
| `extra/88w-xt-temple-record.js` | 51.3 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | XTEMPLE: the modular temples' record on core/modhouse (T0); no three.js, no DOM; on dist/xanadu-temples.html (build.py --temples) |
| `extra/88wab-xt-lore-books.js` | 2.5 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | XLORE: the Library of the Open Record's books, a title and a LORE.md section each; plain data |
| `extra/88wb-xt-temple-hall.js` | 17.2 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | XTEMPLE.hall: a temple's nave and sanctum laid out, every piece placed; no three.js, no DOM |
| `extra/88wc-xt-grand.js` | 4.1 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | XGRAND, XTEMPLE.grand: Qiblai's eight grand chapels as a seed and edits; no three.js, no DOM |
| `extra/88wd-xt-temple-lights.js` | 14.8 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | XTEMPLE.lights, lightFaults, porchLamps: a temple's lights as records and their rules; no three.js, no DOM |
| `extra/88we-xt-order-houses.js` | 4.7 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | XHOUSE, XTEMPLE.orderHouse: the History Monks' Grand Library of Longsong and the Singing Gjár's chapterhouse as a seed and edits; no three.js, no DOM |
| `extra/88x-xt-temple-parts.js` | 17.4 | [draw] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | XT_DRAW: the temples' crowns, fronts, flankers and windows on the kit's helpers |
| `extra/88xb-xt-temples.js` | 20.0 | [draw] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | xtDraw: a temple record's masses, roofs and approach; the defs xa_temple_chapel, xa_temple_town |
| `extra/88xc-xt-temple-hall-draw.js` | 24.8 | [draw] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | xtHall: a hall drawn from its layout; the def xa_temple_hall; the catalog's pieces handed to XT_FURN |
| `extra/88za-xh-hall-record.js` | 3.0 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | XHALL: the Xanadu kit's spec on core/hall (KHALL.spec: emblems, the catalog's Xanadu pieces, its own part ids); the set-out, layout and lights are core/hall's since 2026-12-07 (H3); no three.js, no DOM |
| `extra/88zc-xh-hall-draw.js` | 15.5 | [draw] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | xhDraw: a hall's ranges, gate, gallery and cuts; the defs xa_hall_* |
| `targets/temples/89z-rows.js` | 2.4 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | the temples page's rows (SHEET): a row an Order, a column a seed |
| `targets/temples/91v-xatemples-views.js` | 2.3 | [web] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | host: the temples page's camera views |
| `targets/temples/94t-xatemples-furnish.js` | 2.0 | [draw] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | the halls' furnishing pass: KratorFurniture builds XT_FURN, core/tags records them, the gloss set |
| `targets/halls/89z-rows.js` | 2.9 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | the halls page's rows (SHEET): a row a guild, the mercenaries of the Two Horns, the bourse |
| `targets/halls/91v-xahalls-views.js` | 1.4 | [web] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | host: the halls page's camera views |
| `targets/sheet/88y-xasheet-matlib.js` | 1.4 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `targets/sheet/89z-rows.js` | 1.6 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `targets/sheet/91t-xasheet-tags.js` | 2.7 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |  |
| `targets/sheet/91u-xasheet-ruins.js` | 0.8 | [web] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | host: KRUINS.watch on the sheet's scene |
| `targets/sheet/91v-xasheet-views.js` | 1.6 | [web] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | host: the sheet's camera views over the opt-in pieces (extra/88m, 88n) |

## Notes

(none yet: the split lists and the overrides go here)
