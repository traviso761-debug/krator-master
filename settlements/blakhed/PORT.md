# settlements/blakhed: port audit

*Written by `tools/audit_port.py` (GODOT-PLAN.md, section 3). Edit the **Tag** and **Note** cells and the text under "Notes": a rerun keeps them and refreshes the numbers. `--reset` retags everything.*

Tags: `[G data]` engine-neutral, port or export · `[G shader]` rewrite once as a .gdshader · `[G native]` Godot has it, keep for the preview · `[web]` host code, quarantine in `core/host/` · `[draw]` a three.js builder whose output crosses over as meshes. "split" in a note means the fragment mixes data with drawing or host code and needs a data pass and a draw pass.

| | [G data] | [G shader] | [G native] | [web] | [draw] |
|---|---|---|---|---|---|
| KB | 113 (68%) | 0 (0%) | 0 (0%) | 50 (30%) | 3 (2%) |

Columns: matching lines per API family. `canvas` is canvas 2D (texture painters), `DOM` and `events` and `loop` are the browser, `shader` is GLSL and shader hooks, `inst` is InstancedMesh, `ray` is Raycaster, `geom` is geometry-kit calls (BOX, F.box, kdef, *Geometry). `store` and `net` should stay 0.

| Fragment | KB | Tag | THREE | canvas | DOM | events | loop | geom | shader | inst | ray | store | net | Note |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `src/00-head.html` | 1.2 | [web] | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | page shell |
| `src/69bm-bk-ground.js` | 9.3 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/69bn-bk-town.js` | 41.2 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/69bo-bk-ring.js` | 7.1 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/78-bk-sim.js` | 33.2 | [G data] | 0 | 0 | 0 | 0 | 0 | 3 | 0 | 0 | 0 | 0 | 0 | presented citizen SIM, outfits, Market Truce & ice-keeping |
| `src/89-rows.js` | 0.4 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/89zb-bk-site.js` | 7.7 | [G data] | 0 | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/90s-bk-world.js` | 47.3 | [web] | 18 | 4 | 0 | 0 | 6 | 16 | 3 | 0 | 0 | 0 | 0 |  |
| `src/90u-bk-life.js` | 3.3 | [draw] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | split: data candidate that also draws |
| `src/91z-bk-cut.js` | 0.9 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/92s-bk-views.js` | 4.4 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/93e-bk-export.js` | 4.1 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 0 |  |
| `src/99-host-z-blakhed.js` | 3.6 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `targets/chapter/88y-bkch-matlib.js` | 0.8 | [web] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | KMAT.bindMat for the chapter sheet: the Tungang pack's old stone wall and basalt on MAT.bkcRubble, MAT.bkcSlab |
| `targets/chapter/89z-rows.js` | 1.1 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | the chapter page's rows (SHEET): the Order's chapterhouse (HM-18), solid, ground cut, upper cut |
| `targets/chapter/91w-bkch-views.js` | 0.7 | [web] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | host: the chapter page's views (the gate and wind break, the slab cone and tower, the ice store) |

## Notes
- The Order's chapterhouse (`build.py --chapter`: `dist/blakhed-chapter.html`, core/hall PLAN-CHAPTERHOUSES.md HM-18), in `extra/`
  (the audit scans `src/` and `targets/`):
  - `extra/87hr-bk-hall-record.js`: `[G data]` — `BKHALL`, Blakhed's spec on core/hall (`KHALL.spec`): the chapter's record, its rooms, layout and lights; plain records, no three.js.
  - `extra/87hs-bk-halls.js`: `[draw]` — Blakhed's dress for the Vernacular helper layer's chapter drawer (`vncDraw`, kits/iziz-vernacular/extra/87hc): rubble on a talus, basalt-slab hips, the slab cone, the wind-break forecourt, the battered tower, the ice store; `VERN.def('bk_hall_chapter')`, seeds 38851-38999.
