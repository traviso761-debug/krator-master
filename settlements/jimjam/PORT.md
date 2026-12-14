# settlements/jimjam: port audit

*Written by `tools/audit_port.py` (GODOT-PLAN.md, section 3). Edit the **Tag** and **Note** cells and the text under "Notes": a rerun keeps them and refreshes the numbers. `--reset` retags everything.*

Tags: `[G data]` engine-neutral, port or export · `[G shader]` rewrite once as a .gdshader · `[G native]` Godot has it, keep for the preview · `[web]` host code, quarantine in `core/host/` · `[draw]` a three.js builder whose output crosses over as meshes. "split" in a note means the fragment mixes data with drawing or host code and needs a data pass and a draw pass.

| | [G data] | [G shader] | [G native] | [web] | [draw] |
|---|---|---|---|---|---|
| KB | 248 (25%) | 28 (3%) | 10 (1%) | 82 (8%) | 641 (64%) |

Columns: matching lines per API family. `canvas` is canvas 2D (texture painters), `DOM` and `events` and `loop` are the browser, `shader` is GLSL and shader hooks, `inst` is InstancedMesh, `ray` is Raycaster, `geom` is geometry-kit calls (BOX, F.box, kdef, *Geometry). `store` and `net` should stay 0.

| Fragment | KB | Tag | THREE | canvas | DOM | events | loop | geom | shader | inst | ray | store | net | Note |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `src/00-head.html` | 1.1 | [web] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | page shell |
| `src/10-core.js` | 3.0 | [web] | 0 | 0 | 2 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | split: data inside host code |
| `src/12-stats.js` | 1.2 | [web] | 0 | 0 | 0 | 0 | 0 | 1 | 0 | 1 | 0 | 0 | 0 |  |
| `src/30-kit.js` | 3.1 | [draw] | 9 | 0 | 0 | 0 | 0 | 2 | 2 | 5 | 0 | 0 | 0 |  |
| `src/32-surfaces.js` | 7.7 | [draw] | 16 | 0 | 0 | 0 | 0 | 8 | 0 | 0 | 0 | 0 | 0 |  |
| `src/34-kitdefs.js` | 9.9 | [draw] | 23 | 2 | 0 | 0 | 0 | 25 | 0 | 0 | 0 | 0 | 0 | split: data candidate that also draws |
| `src/36-decor.js` | 13.1 | [draw] | 11 | 0 | 0 | 0 | 0 | 3 | 0 | 1 | 0 | 0 | 0 |  |
| `src/37-sockets.js` | 2.2 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |  |
| `src/38-helpers2.js` | 7.8 | [draw] | 14 | 0 | 0 | 0 | 0 | 9 | 0 | 0 | 0 | 0 | 0 |  |
| `src/50-registry.js` | 0.6 | [draw] | 3 | 0 | 0 | 0 | 0 | 3 | 0 | 0 | 0 | 0 | 0 | split: data candidate that also draws |
| `src/54-mat-concrete.js` | 4.2 | [draw] | 8 | 2 | 0 | 0 | 0 | 4 | 0 | 0 | 0 | 0 | 0 |  |
| `src/60-jj-mat.js` | 22.2 | [G shader] | 30 | 2 | 0 | 0 | 0 | 1 | 2 | 0 | 0 | 0 | 0 |  |
| `src/61-jj-helpers.js` | 42.7 | [draw] | 28 | 0 | 0 | 0 | 0 | 13 | 0 | 0 | 0 | 0 | 0 |  |
| `src/62-jj-culture.js` | 14.9 | [draw] | 8 | 0 | 0 | 0 | 0 | 5 | 0 | 0 | 0 | 0 | 0 |  |
| `src/63-jj-zfix.js` | 12.0 | [web] | 0 | 0 | 0 | 0 | 2 | 2 | 0 | 0 | 0 | 0 | 0 | split: data inside host code |
| `src/69a5-jj-xf-keep.js` | 0.9 | [draw] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | keeps the sheet's useGroupXF, endGroupXF and kput before the Vernacular's 69c replaces them (the accessories open a world-frame group inside a building's) |
| `src/69c5-jj-xf-restore.js` | 0.3 | [draw] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | puts the three back after 69c (69a5) |
| `src/70-jj-housing.js` | 71.5 | [draw] | 12 | 0 | 0 | 0 | 0 | 9 | 0 | 0 | 0 | 0 | 0 |  |
| `src/70b-jj-housing-more.js` | 19.6 | [draw] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 9 extra poor/middle/rich housing varieties via jjHouse* |
| `src/71-jj-shops.js` | 51.2 | [draw] | 9 | 0 | 0 | 0 | 0 | 4 | 0 | 0 | 0 | 0 | 0 |  |
| `src/72-jj-hospitality.js` | 44.2 | [draw] | 8 | 0 | 0 | 0 | 0 | 4 | 0 | 0 | 0 | 0 | 0 |  |
| `src/73-jj-civic.js` | 26.4 | [draw] | 5 | 0 | 0 | 0 | 0 | 4 | 0 | 0 | 0 | 0 | 0 |  |
| `src/73b-jj-work.js` | 32.2 | [draw] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 20 Voth-census trade, kiln, glass, harbour, vessel & orchard assets |
| `src/73c-jj-economy.js` | 16.3 | [draw] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 10 SIM.economy smithy, pottery, oil-press, gypsum, tailor, sarraf & hamlet works |
| `src/74-jj-sacred.js` | 18.2 | [draw] | 11 | 0 | 0 | 0 | 0 | 7 | 0 | 0 | 0 | 0 | 0 |  |
| `src/74b-jj-celestial.js` | 23.2 | [draw] | 6 | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 |  |
| `src/75-jj-palace.js` | 22.1 | [draw] | 6 | 0 | 0 | 0 | 0 | 5 | 0 | 0 | 0 | 0 | 0 |  |
| `src/76-jj-military.js` | 34.5 | [draw] | 11 | 0 | 0 | 0 | 0 | 7 | 0 | 0 | 0 | 0 | 0 |  |
| `src/77-jj-agri.js` | 32.7 | [draw] | 11 | 0 | 0 | 0 | 0 | 5 | 0 | 0 | 0 | 0 | 0 |  |
| `src/78-jj-trades.js` | 7.7 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | the Voth census table: plain data |
| `src/80-cultures.js` | 15.3 | [draw] | 2 | 1 | 0 | 0 | 0 | 13 | 0 | 0 | 0 | 0 | 0 | split: data candidate that also draws |
| `src/81-sky.js` | 9.5 | [G native] | 23 | 4 | 0 | 0 | 0 | 3 | 6 | 0 | 0 | 0 | 0 | shader hook inside |
| `src/84-jj-furniture.js` | 8.1 | [draw] | 4 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |  |
| `src/85-jj-flora-placeholder.js` | 1.7 | [draw] | 3 | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 |  |
| `src/87hr-jj-hall-record.js` | 1.8 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | the Order's chapter HM-13 on core/hall (KHALL.spec, JJHALL): the owner, the Order's blue, the Jimjam strongbox; Godot reads core/hall's record as it is |
| `src/87hs-jj-halls.js` | 8.2 | [draw] | 7 | 0 | 0 | 0 | 0 | 8 | 0 | 0 | 0 | 0 | 0 | jj_hall_chapter: the dress (banded brick, Cut marble, cobalt band, flat roofs, the Tudor clustered stack, the jharokha) drawn by vncDraw inside JJ.place; a port takes the record and redraws the dress |
| `src/90-scene.js` | 3.9 | [web] | 9 | 0 | 1 | 0 | 0 | 2 | 1 | 0 | 0 | 0 | 0 | the shadow box follows core/host's orbit target (KHOST.cam.ctl) |
| `src/91-probe.js` | 6.5 | [web] | 4 | 0 | 0 | 0 | 0 | 0 | 1 | 2 | 2 | 0 | 0 |  |
| `src/91t-jj-tags.js` | 2.3 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | REG into core/tags before the take (core/tags/README.md); Jimjam's spellings mapped, 0 unknowns |
| `src/92-camera.js` | 1.4 | [web] | 0 | 0 | 3 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | what stays of the camera on core/host: ui, uiButton, setView with a view's sky, Labels (2026-10-15) |
| `src/93-labels.js` | 4.0 | [G shader] | 6 | 2 | 0 | 0 | 0 | 1 | 3 | 0 | 0 | 0 | 0 |  |
| `src/99-start.js` | 1.7 | [web] | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 1 | 0 | 0 | 0 | KHOST.take: views (a view's sky through onView), ground, records, inspector words, minimap; FRAME_HOOKS before the camera, the sky after it: host shell |
| `src/99-tail.html` | 0.0 | [web] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | page shell |
| `targets/city/00-head.html` | 1.0 | [web] | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | page shell |
| `targets/city/28-jj-model.js` | 11.7 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | baked Scale Model 5.1 elevation/wet grid, 360-deg horizon & geology at (745, 546) |
| `targets/city/30-jj-ground.js` | 19.5 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | Catmull-Rom 5.1 ground, Lotus Harbour cove, district/temple pads, canal & KDRAWN |
| `targets/city/32-jj-layout.js` | 91.0 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 11-zone 50k metropolis & handu layout, Dilihan/Izani mix, White-Pass compound |
| `targets/city/34-jj-rules.js` | 15.2 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | pin, solstice, palace seam, White-Pass, Dilihan mix, overlap & KTAGS rules |
| `targets/city/45-jj-stage.js` | 22.1 | [web] | 25 | 4 | 1 | 0 | 0 | 2 | 5 | 0 | 0 | 0 | 0 | WebGL stage, KMASK.canvas road/plaza field, KDRAWN-exact near & 30 km lake meshes |
| `targets/city/78-jj-sim.js` | 75.4 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `targets/city/82-jj-cityglue.js` | 4.3 | [draw] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | dual-kit JJ/VERN socket dispatch, KFURN catalog batch & Veil +-50 deg pylons |
| `targets/city/89z-jj-sky.js` | 1.7 | [web] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | ATMOS.skyBiome (-34.34 deg S, 56.27 deg, 1.506 atm) & ATMOS.bindHost |
| `targets/city/89zp-jj-place.js` | 73.3 | [draw] | 20 | 0 | 0 | 0 | 2 | 7 | 2 | 5 | 0 | 0 | 0 | JJ/Dilihan/Vernacular placement, KCONS, WATER, KWALK, nwlowlands flora & Double Dark |
| `targets/city/90-jj-interiors.js` | 33.1 | [draw] | 8 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | split: data candidate that also draws |
| `targets/city/92-jj-life.js` | 12.1 | [web] | 23 | 0 | 0 | 0 | 1 | 7 | 0 | 2 | 0 | 0 | 0 | split: data inside host code |
| `targets/city/94-jj-export.js` | 8.0 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |  |
| `targets/city/99-jj-host.js` | 14.4 | [web] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 8 preset VIEWS (no apostrophes or colons), solstice/Double-Dark clocks & KHOST.take |
| `targets/city/99-tail.html` | 0.0 | [web] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | page shell |
| `targets/kit/89z-rows.js` | 4.2 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `targets/kit/91z-views.js` | 2.1 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `targets/modular/88y-jjmod-matlib.js` | 2.1 | [G shader] | 1 | 0 | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 0 |  |
| `targets/modular/89z-rows.js` | 4.0 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `targets/modular/91t-jjmod-tags.js` | 2.2 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |  |
| `targets/modular/95j-jjmod-doors.js` | 0.4 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |  |

## Notes

(none yet: the split lists and the overrides go here)
