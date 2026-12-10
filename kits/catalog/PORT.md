# kits/catalog: port audit

*Written by `tools/audit_port.py` (GODOT-PLAN.md, section 3). Edit the **Tag** and **Note** cells and the text under "Notes": a rerun keeps them and refreshes the numbers. `--reset` retags everything.*

Tags: `[G data]` engine-neutral, port or export · `[G shader]` rewrite once as a .gdshader · `[G native]` Godot has it, keep for the preview · `[web]` host code, quarantine in `core/host/` · `[draw]` a three.js builder whose output crosses over as meshes. "split" in a note means the fragment mixes data with drawing or host code and needs a data pass and a draw pass.

| | [G data] | [G shader] | [G native] | [web] | [draw] |
|---|---|---|---|---|---|
| KB | 59 (1%) | 0 (0%) | 0 (0%) | 28 (1%) | 4285 (98%) |

Columns: matching lines per API family. `canvas` is canvas 2D (texture painters), `DOM` and `events` and `loop` are the browser, `shader` is GLSL and shader hooks, `inst` is InstancedMesh, `ray` is Raycaster, `geom` is geometry-kit calls (BOX, F.box, kdef, *Geometry). `store` and `net` should stay 0.

| Fragment | KB | Tag | THREE | canvas | DOM | events | loop | geom | shader | inst | ray | store | net | Note |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `krator-master-buildings-beast-rider.js` | 69.0 | [draw] | 0 | 0 | 0 | 0 | 0 | 508 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-buildings-voth.js` | 141.5 | [draw] | 0 | 0 | 0 | 0 | 0 | 1020 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-arms.js` | 54.1 | [draw] | 0 | 0 | 0 | 0 | 0 | 185 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-ashnomad.js` | 120.3 | [draw] | 0 | 0 | 0 | 0 | 0 | 608 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-beast-rider.js` | 101.8 | [draw] | 0 | 0 | 0 | 0 | 0 | 503 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-coyote.js` | 50.4 | [draw] | 0 | 0 | 0 | 0 | 0 | 275 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-dalab.js` | 58.0 | [draw] | 0 | 0 | 0 | 0 | 0 | 312 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-dasri.js` | 100.3 | [draw] | 0 | 0 | 0 | 0 | 0 | 494 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-dilihan.js` | 23.5 | [draw] | 0 | 0 | 0 | 0 | 0 | 126 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-dzagh-vardzi.js` | 22.9 | [draw] | 0 | 0 | 0 | 0 | 0 | 68 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-eastabyss.js` | 57.3 | [draw] | 0 | 0 | 0 | 0 | 0 | 277 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-eternian.js` | 68.0 | [draw] | 0 | 0 | 0 | 0 | 0 | 445 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-extraplanar.js` | 22.4 | [draw] | 0 | 0 | 0 | 0 | 0 | 120 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-fellgang.js` | 62.8 | [draw] | 0 | 0 | 0 | 0 | 0 | 317 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-fleetborn.js` | 52.9 | [draw] | 0 | 0 | 0 | 0 | 0 | 255 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-generic-fruit.js` | 92.7 | [draw] | 0 | 0 | 0 | 0 | 0 | 427 | 0 | 0 | 0 | 0 | 0 | split: data candidate that also draws |
| `krator-master-furniture-generic-goods.js` | 92.9 | [draw] | 0 | 0 | 0 | 0 | 0 | 586 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-generic.js` | 4.7 | [draw] | 0 | 0 | 0 | 0 | 0 | 9 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-geomancer.js` | 47.0 | [draw] | 0 | 0 | 0 | 0 | 0 | 247 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-glazier.js` | 27.7 | [draw] | 0 | 0 | 0 | 0 | 0 | 146 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-guari.js` | 57.6 | [draw] | 0 | 0 | 0 | 0 | 0 | 273 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-hayrant.js` | 31.8 | [draw] | 0 | 0 | 0 | 0 | 0 | 196 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-hill-talei.js` | 60.0 | [draw] | 0 | 0 | 0 | 0 | 0 | 285 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-hookfleet.js` | 22.9 | [draw] | 0 | 0 | 0 | 0 | 0 | 110 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-hykkousoi.js` | 57.8 | [G data] | 0 | 0 | 0 | 0 | 0 | 192 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `krator-master-furniture-islander.js` | 41.2 | [draw] | 0 | 0 | 0 | 0 | 0 | 177 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-iziz.js` | 54.4 | [draw] | 0 | 0 | 0 | 0 | 0 | 293 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-izpalace-depot.js` | 53.8 | [draw] | 0 | 0 | 0 | 0 | 0 | 340 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-izpalace.js` | 59.6 | [draw] | 0 | 0 | 0 | 0 | 0 | 382 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-jimjam.js` | 69.0 | [draw] | 0 | 0 | 0 | 0 | 0 | 383 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-jobs.js` | 20.0 | [draw] | 0 | 0 | 0 | 0 | 0 | 84 | 0 | 0 | 0 | 0 | 0 | split: data candidate that also draws |
| `krator-master-furniture-khaayken.js` | 20.8 | [draw] | 0 | 0 | 0 | 0 | 0 | 109 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-kimr.js` | 49.7 | [draw] | 0 | 0 | 0 | 0 | 0 | 199 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-korona.js` | 31.0 | [draw] | 0 | 0 | 0 | 0 | 0 | 142 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-kraghoul.js` | 18.0 | [draw] | 0 | 0 | 0 | 0 | 0 | 97 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-kulanewa.js` | 21.4 | [draw] | 0 | 0 | 0 | 0 | 0 | 57 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-lizardmen.js` | 54.4 | [draw] | 0 | 0 | 0 | 0 | 0 | 217 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-mantis-bowl.js` | 46.1 | [draw] | 0 | 0 | 0 | 0 | 0 | 199 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-marr.js` | 29.6 | [draw] | 0 | 0 | 0 | 0 | 0 | 166 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-nomad.js` | 112.9 | [draw] | 0 | 0 | 0 | 0 | 0 | 590 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-oidong.js` | 91.4 | [draw] | 0 | 0 | 0 | 0 | 0 | 439 | 0 | 0 | 0 | 0 | 0 | the Order of Historians at Longsong (24 pieces, from godot/tools/build_longsong_*.py and the Oidong trailside kit); crosses to Godot as meshes through the catalog export |
| `krator-master-furniture-painted.js` | 36.2 | [draw] | 0 | 0 | 0 | 0 | 0 | 157 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-pirates.js` | 22.2 | [draw] | 0 | 0 | 0 | 0 | 0 | 102 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-post-apoc.js` | 9.3 | [draw] | 0 | 0 | 0 | 0 | 0 | 23 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-pylon.js` | 27.7 | [draw] | 0 | 0 | 0 | 0 | 0 | 160 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-qiblai.js` | 44.3 | [draw] | 0 | 0 | 0 | 0 | 0 | 238 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-reedlake.js` | 12.7 | [draw] | 0 | 0 | 0 | 0 | 0 | 45 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-republican.js` | 74.7 | [draw] | 0 | 0 | 0 | 0 | 0 | 384 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-rustic.js` | 63.8 | [draw] | 0 | 0 | 0 | 0 | 0 | 343 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-scrap.js` | 97.5 | [draw] | 0 | 0 | 0 | 0 | 0 | 492 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-screamer.js` | 7.1 | [draw] | 0 | 0 | 0 | 0 | 0 | 13 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-scyvoi.js` | 104.4 | [draw] | 0 | 0 | 0 | 0 | 0 | 612 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-shumari.js` | 47.6 | [draw] | 0 | 0 | 0 | 0 | 0 | 306 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-sw-arcology.js` | 19.4 | [draw] | 0 | 0 | 0 | 0 | 0 | 90 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-tabisti.js` | 34.8 | [draw] | 0 | 0 | 0 | 0 | 0 | 169 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-talia.js` | 23.5 | [draw] | 0 | 0 | 0 | 0 | 0 | 134 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-talovolci.js` | 43.8 | [draw] | 0 | 0 | 0 | 0 | 0 | 238 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-timpar-kuran.js` | 50.7 | [draw] | 0 | 0 | 0 | 0 | 0 | 268 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-tungang.js` | 113.8 | [draw] | 0 | 0 | 0 | 0 | 0 | 594 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-voth.js` | 68.0 | [draw] | 0 | 0 | 0 | 0 | 0 | 382 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-vrivolci.js` | 26.4 | [draw] | 0 | 0 | 0 | 0 | 0 | 123 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-warcamp.js` | 67.6 | [draw] | 0 | 0 | 0 | 0 | 0 | 374 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-warden.js` | 26.6 | [draw] | 0 | 0 | 0 | 0 | 0 | 133 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-xanadu.js` | 524.0 | [draw] | 0 | 0 | 0 | 0 | 0 | 3045 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-yuni-common.js` | 1.0 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `krator-master-furniture-yuni.js` | 63.0 | [draw] | 0 | 0 | 0 | 0 | 0 | 326 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-yusar-wheel.js` | 25.6 | [draw] | 0 | 0 | 0 | 0 | 0 | 148 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture-zeijani.js` | 49.1 | [draw] | 0 | 0 | 0 | 0 | 0 | 251 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-furniture.js` | 293.8 | [draw] | 0 | 0 | 0 | 0 | 0 | 2328 | 0 | 0 | 0 | 0 | 0 |  |
| `krator-master-plants.js` | 91.7 | [draw] | 0 | 0 | 0 | 0 | 0 | 755 | 0 | 0 | 0 | 0 | 0 | split: data candidate that also draws |
| `src/00-head.html` | 4.1 | [web] | 0 | 0 | 4 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | page shell |
| `src/90-sheet.js` | 15.5 | [web] | 5 | 3 | 8 | 2 | 0 | 1 | 5 | 0 | 0 | 0 | 0 |  |
| `src/92-hover.js` | 3.3 | [web] | 2 | 0 | 8 | 3 | 0 | 0 | 0 | 0 | 2 | 0 | 0 |  |
| `src/93-polygon.js` | 4.7 | [web] | 6 | 0 | 9 | 9 | 0 | 2 | 0 | 0 | 1 | 0 | 0 |  |
| `src/99-tail.html` | 0.0 | [web] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | page shell |

## Notes

(none yet: the split lists and the overrides go here)
