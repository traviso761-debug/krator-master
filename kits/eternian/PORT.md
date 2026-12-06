# kits/eternian: port audit

*Written by `tools/audit_port.py` (GODOT-PLAN.md, section 3). Edit the **Tag** and **Note** cells and the text under "Notes": a rerun keeps them and refreshes the numbers. `--reset` retags everything.*

Tags: `[G data]` engine-neutral, port or export · `[G shader]` rewrite once as a .gdshader · `[G native]` Godot has it, keep for the preview · `[web]` host code, quarantine in `core/host/` · `[draw]` a three.js builder whose output crosses over as meshes. "split" in a note means the fragment mixes data with drawing or host code and needs a data pass and a draw pass.

| | [G data] | [G shader] | [G native] | [web] | [draw] |
|---|---|---|---|---|---|
| KB | 32 (13%) | 0 (0%) | 0 (0%) | 1 (0%) | 213 (86%) |

Columns: matching lines per API family. `canvas` is canvas 2D (texture painters), `DOM` and `events` and `loop` are the browser, `shader` is GLSL and shader hooks, `inst` is InstancedMesh, `ray` is Raycaster, `geom` is geometry-kit calls (BOX, F.box, kdef, *Geometry). `store` and `net` should stay 0.

| Fragment | KB | Tag | THREE | canvas | DOM | events | loop | geom | shader | inst | ray | store | net | Note |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `src/00-head.html` | 1.2 | [web] | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | page shell |
| `src/26k-kit.js` | 4.9 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/28-et-mat.js` | 1.5 | [draw] | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |  |
| `src/38-et-alt.js` | 1.8 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/40-et-kit.js` | 10.4 | [draw] | 4 | 0 | 0 | 0 | 0 | 22 | 0 | 0 | 0 | 0 | 0 |  |
| `src/41-et-profile.js` | 8.4 | [draw] | 7 | 0 | 0 | 0 | 0 | 13 | 0 | 0 | 0 | 0 | 0 |  |
| `src/42-et-head.js` | 12.3 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/43-et-statue.js` | 4.8 | [draw] | 4 | 0 | 0 | 0 | 0 | 3 | 0 | 0 | 0 | 0 | 0 |  |
| `src/44-et-roof.js` | 11.3 | [draw] | 16 | 0 | 0 | 0 | 0 | 5 | 0 | 0 | 0 | 0 | 0 |  |
| `src/45-et-samples.js` | 5.6 | [draw] | 0 | 0 | 0 | 0 | 0 | 9 | 0 | 0 | 0 | 0 | 0 |  |
| `src/46-et-civic-kit.js` | 3.7 | [draw] | 4 | 0 | 0 | 0 | 0 | 10 | 0 | 0 | 0 | 0 | 0 |  |
| `src/50-et-dwell.js` | 12.3 | [draw] | 8 | 0 | 0 | 0 | 0 | 29 | 0 | 0 | 0 | 0 | 0 |  |
| `src/51-et-dwell-mid.js` | 7.4 | [draw] | 3 | 0 | 0 | 0 | 0 | 20 | 0 | 0 | 0 | 0 | 0 |  |
| `src/52-et-dwell-rich.js` | 9.0 | [draw] | 3 | 0 | 0 | 0 | 0 | 21 | 0 | 0 | 0 | 0 | 0 |  |
| `src/53-et-court.js` | 5.3 | [draw] | 5 | 0 | 0 | 0 | 0 | 18 | 0 | 0 | 0 | 0 | 0 |  |
| `src/54-et-dwell-hex.js` | 3.1 | [draw] | 2 | 0 | 0 | 0 | 0 | 5 | 0 | 0 | 0 | 0 | 0 |  |
| `src/60-et-state.js` | 12.3 | [draw] | 4 | 0 | 0 | 0 | 0 | 21 | 0 | 0 | 0 | 0 | 0 |  |
| `src/61-et-defence.js` | 14.1 | [draw] | 5 | 0 | 0 | 0 | 0 | 33 | 0 | 0 | 0 | 0 | 0 |  |
| `src/62-et-machine.js` | 10.4 | [draw] | 10 | 0 | 0 | 0 | 0 | 28 | 0 | 0 | 0 | 0 | 0 |  |
| `src/63-et-faith.js` | 9.2 | [draw] | 6 | 0 | 0 | 0 | 0 | 21 | 0 | 0 | 0 | 0 | 0 |  |
| `src/64-et-trade-kit.js` | 7.7 | [draw] | 3 | 0 | 0 | 0 | 0 | 15 | 0 | 0 | 0 | 0 | 0 |  |
| `src/65-et-works.js` | 6.3 | [draw] | 5 | 0 | 0 | 0 | 0 | 8 | 0 | 0 | 0 | 0 | 0 |  |
| `src/66-et-trades.js` | 14.4 | [draw] | 11 | 0 | 0 | 0 | 0 | 22 | 0 | 0 | 0 | 0 | 0 |  |
| `src/67-et-land.js` | 6.6 | [draw] | 13 | 0 | 0 | 0 | 0 | 18 | 0 | 0 | 0 | 0 | 0 | split: data candidate that also draws |
| `src/68-et-trades.js` | 6.2 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/69-et-coast.js` | 6.8 | [draw] | 12 | 0 | 0 | 0 | 0 | 20 | 0 | 0 | 0 | 0 | 0 |  |
| `src/70-et-canal.js` | 5.7 | [draw] | 3 | 0 | 0 | 0 | 0 | 13 | 0 | 0 | 0 | 0 | 0 |  |
| `src/71-et-harbour.js` | 10.9 | [draw] | 16 | 0 | 0 | 0 | 0 | 32 | 0 | 0 | 0 | 0 | 0 |  |
| `src/72-et-harbour-wood.js` | 20.9 | [draw] | 1 | 0 | 0 | 0 | 0 | 54 | 0 | 0 | 0 | 0 | 0 |  |
| `src/89-rows.js` | 3.1 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/91c-et-clock.js` | 2.9 | [draw] | 9 | 0 | 0 | 0 | 0 | 2 | 0 | 0 | 0 | 0 | 0 |  |
| `src/91d-et-water.js` | 2.2 | [draw] | 6 | 2 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 |  |
| `src/93e-et-export.js` | 4.0 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |  |
| `extra/88p-et-mod-record.js` | 42.0 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | ETMOD: Eternian modular record on core/modhouse; 85/15 hex + canal infill, 5 regions, Exile orthodoxy |
| `extra/88q-et-mod-parts.js` | 30.0 | [draw] | 8 | 0 | 0 | 0 | 0 | 55 | 0 | 0 | 0 | 0 | 0 | ETMOD_DRAW parts, double-sided flared/ogee soffits, Exile lintels & etDrawGrafts |
| `extra/88r-et-mod-houses.js` | 26.0 | [draw] | 6 | 0 | 0 | 0 | 0 | 28 | 0 | 0 | 0 | 0 | 0 | etModDraw & 9 et_mod_* defs (7021..7029) |
| `extra/89m-et-mod-rows.js` | 4.2 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | opt-in --modular showcase rows |
| `extra/92m-et-mod-views.js` | 1.6 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | opt-in --modular showcase views |

## Notes

(none yet: the split lists and the overrides go here)
