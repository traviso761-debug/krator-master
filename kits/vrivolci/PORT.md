# kits/vrivolci: port audit

*Written by `tools/audit_port.py` (GODOT-PLAN.md, section 3). Edit the **Tag** and **Note** cells and the text under "Notes": a rerun keeps them and refreshes the numbers. `--reset` retags everything.*

Tags: `[G data]` engine-neutral, port or export · `[G shader]` rewrite once as a .gdshader · `[G native]` Godot has it, keep for the preview · `[web]` host code, quarantine in `core/host/` · `[draw]` a three.js builder whose output crosses over as meshes. "split" in a note means the fragment mixes data with drawing or host code and needs a data pass and a draw pass.

| | [G data] | [G shader] | [G native] | [web] | [draw] |
|---|---|---|---|---|---|
| KB | 34 (18%) | 0 (0%) | 0 (0%) | 5 (3%) | 150 (80%) |

Columns: matching lines per API family. `canvas` is canvas 2D (texture painters), `DOM` and `events` and `loop` are the browser, `shader` is GLSL and shader hooks, `inst` is InstancedMesh, `ray` is Raycaster, `geom` is geometry-kit calls (BOX, F.box, kdef, *Geometry). `store` and `net` should stay 0.

| Fragment | KB | Tag | THREE | canvas | DOM | events | loop | geom | shader | inst | ray | store | net | Note |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `src/00-head.html` | 1.2 | [web] | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | page shell |
| `src/26k-kit.js` | 6.2 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/28-vr-mat.js` | 1.3 | [draw] | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | material hooks |
| `src/40-vr-kit.js` | 28.6 | [draw] | 5 | 0 | 0 | 0 | 0 | 78 | 0 | 0 | 0 | 0 | 0 | hybrid substrate + Gaulish roof & dual-scale toolkit |
| `src/41-vr-hybrid.js` | 4.9 | [draw] | 0 | 0 | 0 | 0 | 0 | 13 | 0 | 0 | 0 | 0 | 0 | defaced-Eye spirals, Torcs & Ogham-folk steles |
| `src/50-vr-dwell-poor.js` | 6.9 | [draw] | 1 | 0 | 0 | 0 | 0 | 6 | 0 | 0 | 0 | 0 | 0 | Giant drums & runaway freedman cots |
| `src/51-vr-dwell-mid.js` | 6.3 | [draw] | 0 | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | dual-scale steadings & shop-houses |
| `src/52-vr-dwell-rich.js` | 4.1 | [draw] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | Torc-captain bayt & trilithon dun |
| `src/53m-vr-mod-record.js` | 8.3 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | pure KMODHOUSE record |
| `src/54m-vr-mod-draw.js` | 5.3 | [draw] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | modular house drawer |
| `src/55-vr-freedmen.js` | 7.6 | [draw] | 0 | 0 | 0 | 0 | 0 | 6 | 0 | 0 | 0 | 0 | 0 | Nazari, Wingman, Dalabi & Tungang freedmen houses |
| `src/56-vr-terrace-street.js` | 3.3 | [draw] | 0 | 0 | 0 | 0 | 0 | 7 | 0 | 0 | 0 | 0 | 0 | Tallwalls terrace & rille street |
| `src/60-vr-cult.js` | 6.5 | [draw] | 0 | 0 | 0 | 0 | 0 | 7 | 0 | 0 | 0 | 0 | 0 | Hall of the Unchained & shrines |
| `src/61-vr-civic.js` | 11.2 | [draw] | 0 | 0 | 0 | 0 | 0 | 4 | 0 | 0 | 0 | 0 | 0 | Council of Torcs, bath & truce halls |
| `src/62-vr-defence.js` | 9.7 | [draw] | 0 | 0 | 0 | 0 | 0 | 16 | 0 | 0 | 0 | 0 | 0 | Tallwalls gate, ramparts & bastions |
| `src/62b-vr-citadel.js` | 8.6 | [draw] | 0 | 0 | 0 | 0 | 0 | 23 | 0 | 0 | 0 | 0 | 0 | citadel trilithon gate, clan roundhall & gorge bridges |
| `src/64-vr-works.js` | 11.7 | [draw] | 0 | 0 | 0 | 0 | 0 | 16 | 0 | 0 | 0 | 0 | 0 | four-arm rille-forge, dyeworks & mines |
| `src/64c-vr-undergate.js` | 13.0 | [draw] | 1 | 0 | 0 | 0 | 0 | 39 | 0 | 0 | 0 | 0 | 0 | Undergate 12.4 m wheel forge, nitre works & wall cells |
| `src/65-vr-trades.js` | 10.0 | [draw] | 1 | 0 | 0 | 0 | 0 | 7 | 0 | 0 | 0 | 0 | 0 | truce bazaar, trades & rille quay |
| `src/66-vr-farms.js` | 8.9 | [draw] | 0 | 0 | 0 | 0 | 0 | 10 | 0 | 0 | 0 | 0 | 0 | paddy mill, millipede barn & farms |
| `src/68-vr-trades.js` | 8.9 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 44-row Voth census trade mapping |
| `src/89-rows.js` | 3.1 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | sheet row families |
| `src/90s-vr-ground.js` | 2.3 | [draw] | 0 | 0 | 0 | 0 | 0 | 6 | 0 | 0 | 0 | 0 | 0 | KDRAWN, KSPACE & site aprons |
| `src/92s-vr-views.js` | 2.3 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | camera views |
| `src/93b-bio-45-vr-init.js` | 2.4 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | flora fields & BIO.init |
| `src/93b-bio-80-vr-flora.js` | 3.8 | [web] | 0 | 0 | 0 | 0 | 2 | 0 | 0 | 0 | 0 | 0 | 0 | flora build & texture hook |
| `src/93e-vr-export.js` | 2.7 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | core/export adapter |

## Notes

(none)
