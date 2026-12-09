# kits/chichani: port audit

*Written by `tools/audit_port.py` (GODOT-PLAN.md, section 3). Edit the **Tag** and **Note** cells and the text under "Notes": a rerun keeps them and refreshes the numbers. `--reset` retags everything.*

Tags: `[G data]` engine-neutral, port or export · `[G shader]` rewrite once as a .gdshader · `[G native]` Godot has it, keep for the preview · `[web]` host code, quarantine in `core/host/` · `[draw]` a three.js builder whose output crosses over as meshes. "split" in a note means the fragment mixes data with drawing or host code and needs a data pass and a draw pass.

| | [G data] | [G shader] | [G native] | [web] | [draw] |
|---|---|---|---|---|---|
| KB | 44 (27%) | 0 (0%) | 0 (0%) | 1 (1%) | 121 (73%) |

Columns: matching lines per API family. `canvas` is canvas 2D (texture painters), `DOM` and `events` and `loop` are the browser, `shader` is GLSL and shader hooks, `inst` is InstancedMesh, `ray` is Raycaster, `geom` is geometry-kit calls (BOX, F.box, kdef, *Geometry). `store` and `net` should stay 0.

| Fragment | KB | Tag | THREE | canvas | DOM | events | loop | geom | shader | inst | ray | store | net | Note |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `src/00-head.html` | 1.2 | [web] | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | page shell |
| `src/26k-kit.js` | 5.1 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/28-ch-mat.js` | 0.8 | [draw] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | roughness/metalness & bevel tuning |
| `src/40-ch-kit.js` | 40.4 | [draw] | 1 | 0 | 0 | 0 | 0 | 111 | 0 | 0 | 0 | 0 | 0 | archaic Chichani 3D architectural builders |
| `src/50-ch-plantation.js` | 24.3 | [draw] | 0 | 0 | 0 | 0 | 0 | 37 | 0 | 0 | 0 | 0 | 0 | Shim plantations & Blitrit dye-works companions (8811..8813) |
| `src/68-ch-trades.js` | 5.1 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/88p-ch-mod-record.js` | 30.2 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | CHICMOD KMODHOUSE record & hollow KratorInteriors; no three.js, no DOM |
| `src/88q-ch-mod-parts.js` | 15.8 | [draw] | 0 | 0 | 0 | 0 | 0 | 50 | 0 | 0 | 0 | 0 | 0 | CHICMOD_DRAW socketed parts & chDrawGrafts (voth donor accents) |
| `src/88r-ch-mod-houses.js` | 37.7 | [draw] | 1 | 0 | 0 | 0 | 0 | 45 | 0 | 0 | 0 | 0 | 0 | chModDraw 11-frame drawer & 4 chic-mod-* defs (8801..8804) |
| `src/89-rows.js` | 1.7 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/90s-ch-ground.js` | 2.0 | [draw] | 0 | 0 | 0 | 0 | 0 | 5 | 0 | 0 | 0 | 0 | 0 | split: KDRAWN/KSPACE audit + mossy sheet aprons |
| `src/92s-ch-views.js` | 2.3 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |

## Notes

- `[G data]` fragments (`26k-kit.js`, `68-ch-trades.js`, `88p-ch-mod-record.js`, `89-rows.js`, `92s-ch-views.js`) carry zero Three.js/DOM calls and zero `||` numeric defaults.
