# settlements/skywatch: port audit

*Written by `tools/audit_port.py` (GODOT-PLAN.md, section 3). Edit the **Tag** and **Note** cells and the text under "Notes": a rerun keeps them and refreshes the numbers. `--reset` retags everything.*

Tags: `[G data]` engine-neutral, port or export · `[G shader]` rewrite once as a .gdshader · `[G native]` Godot has it, keep for the preview · `[web]` host code, quarantine in `core/host/` · `[draw]` a three.js builder whose output crosses over as meshes. "split" in a note means the fragment mixes data with drawing or host code and needs a data pass and a draw pass.

| | [G data] | [G shader] | [G native] | [web] | [draw] |
|---|---|---|---|---|---|
| KB | 101 (57%) | 0 (0%) | 0 (0%) | 25 (14%) | 50 (28%) |

Columns: matching lines per API family. `canvas` is canvas 2D (texture painters), `DOM` and `events` and `loop` are the browser, `shader` is GLSL and shader hooks, `inst` is InstancedMesh, `ray` is Raycaster, `geom` is geometry-kit calls (BOX, F.box, kdef, *Geometry). `store` and `net` should stay 0.

| Fragment | KB | Tag | THREE | canvas | DOM | events | loop | geom | shader | inst | ray | store | net | Note |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `src/00-head.html` | 0.8 | [web] | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | page shell |
| `src/28-sw-model.js` | 9.5 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | baked Scale Model 5.1 elevation grid, 360-deg horizon & geology at (776, 470) |
| `src/30-sw-ground.js` | 10.1 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | bicubic 5.1 ground, <=4 cosine-eased deltas, cistern basins & KDRAWN grids |
| `src/32-sw-layout.js` | 59.4 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | Tiers I-V layout on KCITY, KHAMLET, KCAMP, KSPACE, KRAND & RES_ORE |
| `src/34-sw-rules.js` | 22.3 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | overlap, street, cistern, moot, solstice/horizon sightline checks & KTAGS registration |
| `src/45-sw-stage.js` | 14.4 | [web] | 22 | 5 | 1 | 0 | 0 | 2 | 0 | 0 | 1 | 0 | 0 | WebGL stage, KMASK ground shading, near & far terrain meshes |
| `src/82-sw-landmarks.js` | 35.7 | [draw] | 18 | 0 | 0 | 0 | 0 | 12 | 0 | 0 | 0 | 0 | 0 | Solstice Sanctuary, Horizon Ring, Beacons, Step-Cisterns, Wind-Furnaces & Silent Moot |
| `src/89z-sw-sky.js` | 1.1 | [web] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | ATMOS.skyBiome & ATMOS.bindHost at (776, 470) |
| `src/89zp-sw-place.js` | 14.4 | [draw] | 0 | 0 | 0 | 0 | 2 | 1 | 0 | 1 | 0 | 0 | 0 | places layout records through JJ, VERN/HL, WATER, KRUINS, BIO & KWALK |
| `src/99-sw-host.js` | 9.1 | [web] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | VIEWS (no apostrophes or colons), day/solstice/night states, hostChecks & KHOST.take |
| `src/99-tail.html` | 0.0 | [web] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | page shell |

## Notes

Read in place, not tagged here: `kits/ancients` runtime, `settlements/jimjam` (`JJ`), `kits/iziz-vernacular` + `kits/highlands` (`HL`), `kits/resources` (`42r`, `42s`), `biomes/nhighlands`, and core modules (`core/rand`, `core/mask`, `core/drawn`, `core/space`, `core/city`, `core/hamlet`, `core/camp`, `core/tags`, `core/furnish`, `core/door`, `core/walk`, `core/ruins`, `core/water`, `core/atmos`, `core/biome`, `core/lod`, `core/host`).
