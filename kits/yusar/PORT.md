# kits/yusar: port audit

*Written by `tools/audit_port.py` (GODOT-PLAN.md, section 3). Edit the **Tag** and **Note** cells and the text under "Notes": a rerun keeps them and refreshes the numbers. `--reset` retags everything.*

Tags: `[G data]` engine-neutral, port or export · `[G shader]` rewrite once as a .gdshader · `[G native]` Godot has it, keep for the preview · `[web]` host code, quarantine in `core/host/` · `[draw]` a three.js builder whose output crosses over as meshes. "split" in a note means the fragment mixes data with drawing or host code and needs a data pass and a draw pass.

| | [G data] | [G shader] | [G native] | [web] | [draw] |
|---|---|---|---|---|---|
| KB | 47 (31%) | 0 (0%) | 0 (0%) | 1 (1%) | 105 (69%) |

Columns: matching lines per API family. `canvas` is canvas 2D (texture painters), `DOM` and `events` and `loop` are the browser, `shader` is GLSL and shader hooks, `inst` is InstancedMesh, `ray` is Raycaster, `geom` is geometry-kit calls (BOX, F.box, kdef, *Geometry). `store` and `net` should stay 0.

| Fragment | KB | Tag | THREE | canvas | DOM | events | loop | geom | shader | inst | ray | store | net | Note |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `src/00-head.html` | 1.2 | [web] | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | page shell |
| `src/26k-kit.js` | 5.3 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/28-ysu-mat.js` | 2.0 | [draw] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | PBR tuning + fallback map binding + KratorInteriors bridge |
| `src/40-ysu-kit.js` | 37.3 | [draw] | 1 | 0 | 0 | 0 | 0 | 129 | 0 | 0 | 0 | 0 | 0 | Scrap-Eternian celadon slices, Faraday cages, steatite HV, vats, Latin stencils |
| `src/50-ysu-landmarks.js` | 16.8 | [draw] | 0 | 0 | 0 | 0 | 0 | 9 | 0 | 0 | 0 | 0 | 0 | 3 Yusar enclave landmarks (34511..34513) |
| `src/68-ysu-trades.js` | 7.6 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/88p-ysu-mod-record.js` | 29.7 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | YSUMOD non-hexagonal KMODHOUSE record & hollow KratorInteriors; no three.js, no DOM |
| `src/88q-ysu-mod-parts.js` | 12.7 | [draw] | 0 | 0 | 0 | 0 | 0 | 27 | 0 | 0 | 0 | 0 | 0 | YSUMOD_DRAW socketed parts & ysuDrawGrafts (Eternian/Pylon donor accents) |
| `src/88r-ysu-mod-houses.js` | 34.4 | [draw] | 1 | 0 | 0 | 0 | 0 | 19 | 0 | 0 | 0 | 0 | 0 | ysuModDraw 9-frame drawer & 4 ysu-mod-* defs (34501..34504) |
| `src/89-rows.js` | 1.8 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/90s-ysu-ground.js` | 2.2 | [draw] | 0 | 0 | 0 | 0 | 0 | 6 | 0 | 0 | 0 | 0 | 0 | split: KDRAWN/KSPACE audit + Dark-Shibuya ferroconcrete & copper-conduit streets |
| `src/92s-ysu-views.js` | 2.6 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |

## Notes

- `[G data]` fragments (`26k-kit.js`, `68-ysu-trades.js`, `88p-ysu-mod-record.js`, `89-rows.js`, `92s-ysu-views.js`) carry zero Three.js/DOM calls and zero `||` numeric defaults.
