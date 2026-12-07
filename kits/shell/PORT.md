# kits/shell: port audit

*Written by `tools/audit_port.py` (GODOT-PLAN.md, section 3). Edit the **Tag** and **Note** cells and the text under "Notes": a rerun keeps them and refreshes the numbers. `--reset` retags everything.*

Tags: `[G data]` engine-neutral, port or export · `[G shader]` rewrite once as a .gdshader · `[G native]` Godot has it, keep for the preview · `[web]` host code, quarantine in `core/host/` · `[draw]` a three.js builder whose output crosses over as meshes. "split" in a note means the fragment mixes data with drawing or host code and needs a data pass and a draw pass.

| | [G data] | [G shader] | [G native] | [web] | [draw] |
|---|---|---|---|---|---|
| KB | 22 (29%) | 0 (0%) | 0 (0%) | 0 (0%) | 53 (71%) |

Columns: matching lines per API family. `canvas` is canvas 2D (texture painters), `DOM` and `events` and `loop` are the browser, `shader` is GLSL and shader hooks, `inst` is InstancedMesh, `ray` is Raycaster, `geom` is geometry-kit calls (BOX, F.box, kdef, *Geometry). `store` and `net` should stay 0.

| Fragment | KB | Tag | THREE | canvas | DOM | events | loop | geom | shader | inst | ray | store | net | Note |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `src/69w-shl-mat.js` | 5.0 | [draw] | 8 | 0 | 0 | 0 | 0 | 19 | 0 | 0 | 0 | 0 | 0 | Shell brutalist ferrocrete, slab-iron, bronze & fluted clamshell materials + geometries |
| `src/69x-shl-helpers.js` | 12.2 | [draw] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | battered casemate, Anvil-Sun, anti-flyer roof & clamshell valve/shield helpers |
| `src/70w-shl-fixed.js` | 18.4 | [draw] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | shl_clamshell_arcology (6-tier) + shl_clamshell_tier, blast_furnace, peon_lockup, flyer_battery |
| `src/88p-shl-mod-record.js` | 17.7 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | pure SHLMOD record engine on KMODHOUSE.create; no three.js, no DOM |
| `src/88q-shl-mod-parts.js` | 10.6 | [draw] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | reusable Shell modular brutalist, anti-flyer & clamshell parts |
| `src/88r-shl-mod-houses.js` | 7.2 | [draw] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | shlmodDraw(H) + shl_mod_poor/middle/rich defs, hollow interiors & grafts |
| `targets/kit/89z-rows.js` | 3.0 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | Shell kit rows, Mixed Streets, Port Goto Mix & Arcology placement |
| `targets/kit/91z-views.js` | 1.4 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | Shell kit preset views & mega budget class for shl_clamshell_arcology |

## Notes

Brutalist Shell Province kit (`SHLMOD` + 6-tier `shl_clamshell_arcology`, seed block `8701–8899`).
