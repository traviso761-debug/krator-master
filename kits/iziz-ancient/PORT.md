# kits/iziz-ancient: port audit

*Written by `tools/audit_port.py` (GODOT-PLAN.md, section 3). Edit the **Tag** and **Note** cells and the text under "Notes": a rerun keeps them and refreshes the numbers. `--reset` retags everything.*

Tags: `[G data]` engine-neutral, port or export · `[G shader]` rewrite once as a .gdshader · `[G native]` Godot has it, keep for the preview · `[web]` host code, quarantine in `core/host/` · `[draw]` a three.js builder whose output crosses over as meshes. "split" in a note means the fragment mixes data with drawing or host code and needs a data pass and a draw pass.

| | [G data] | [G shader] | [G native] | [web] | [draw] |
|---|---|---|---|---|---|
| KB | 32 (40%) | 0 (0%) | 0 (0%) | 0 (0%) | 48 (60%) |

Columns: matching lines per API family. `canvas` is canvas 2D (texture painters), `DOM` and `events` and `loop` are the browser, `shader` is GLSL and shader hooks, `inst` is InstancedMesh, `ray` is Raycaster, `geom` is geometry-kit calls (BOX, F.box, kdef, *Geometry). `store` and `net` should stay 0.

| Fragment | KB | Tag | THREE | canvas | DOM | events | loop | geom | shader | inst | ray | store | net | Note |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `src/88p-anc-mod-record.js` | 26.6 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | IZANC_MOD procedural Ancient Iziz low/midrise/sky_sm record |
| `src/88q-anc-mod-parts.js` | 18.8 | [draw] | 8 | 0 | 0 | 0 | 0 | 7 | 2 | 0 | 0 | 0 | 0 | crowns, windows, hollow lobby cores, lifecycle dressings & tripodMarket |
| `src/88r-anc-mod-houses.js` | 29.0 | [draw] | 4 | 0 | 0 | 0 | 0 | 7 | 0 | 0 | 0 | 0 | 0 | 14 Ancient massing builders & anc_mod_low/midrise/sky_sm defs |
| `targets/kit/89z-rows.js` | 4.1 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | showcase rows, lifecycle comparison & Mixed Iziz Metropolitan Street |
| `targets/kit/91z-views.js` | 1.5 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | preset views, KWALK hook & BUDGET.type entries |

## Notes

(none yet: the split lists and the overrides go here)
