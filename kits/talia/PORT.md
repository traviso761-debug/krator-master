# kits/talia: port audit

*Written by `tools/audit_port.py` (GODOT-PLAN.md, section 3). Edit the **Tag** and **Note** cells and the text under "Notes": a rerun keeps them and refreshes the numbers. `--reset` retags everything.*

Tags: `[G data]` engine-neutral, port or export · `[G shader]` rewrite once as a .gdshader · `[G native]` Godot has it, keep for the preview · `[web]` host code, quarantine in `core/host/` · `[draw]` a three.js builder whose output crosses over as meshes. "split" in a note means the fragment mixes data with drawing or host code and needs a data pass and a draw pass.

| | [G data] | [G shader] | [G native] | [web] | [draw] |
|---|---|---|---|---|---|
| KB | 212 (95%) | 0 (0%) | 0 (0%) | 0 (0%) | 12 (5%) |

Columns: matching lines per API family. `canvas` is canvas 2D (texture painters), `DOM` and `events` and `loop` are the browser, `shader` is GLSL and shader hooks, `inst` is InstancedMesh, `ray` is Raycaster, `geom` is geometry-kit calls (BOX, F.box, kdef, *Geometry). `store` and `net` should stay 0.

| Fragment | KB | Tag | THREE | canvas | DOM | events | loop | geom | shader | inst | ray | store | net | Note |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `src/69t-tal-mat.js` | 11.6 | [draw] | 21 | 0 | 0 | 0 | 0 | 39 | 0 | 0 | 0 | 0 | 0 |  |
| `src/69u-tal-helpers.js` | 48.3 | [G data] | 2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/70t-tal-dwellings.js` | 16.4 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/70u-tal-rich.js` | 10.5 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/71t-tal-trade.js` | 36.8 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/72t-tal-uni.js` | 31.6 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/72u-tal-arts.js` | 14.4 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/73t-tal-civic.js` | 22.2 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/74t-tal-palace.js` | 25.1 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/88yt-tal-matlib.js` | 0.8 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `targets/kit/89z-rows.js` | 5.0 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `targets/kit/91z-views.js` | 1.3 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `targets/keepwell/87kw-kw-plan.js` | 14.9 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | KEEPWELL: the 800 by role, the house as six parts set out by core/hall, the precinct, the house's rules; no three.js, no DOM |
| `targets/keepwell/87kx-kw-draw.js` | 10.1 | [draw] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | Keepwell drawn: the Talei dress for vnhDraw/vncDraw, the Oidong Command and tower, the precinct wall; the defs tal_kw_* |
| `targets/keepwell/89z-rows.js` | 1.3 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | Keepwell's page: the house whole, then its ground and upper storeys opened |
| `targets/keepwell/91z-views.js` | 1.1 | [web] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | host: Keepwell's views |
| `tests/test-keepwell.js` | 2.7 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | node test: the 800, the parts, the switchboard, three negatives |

## Notes

Opt-in modular houses (`extra/` wired via `kit.json`):
- `extra/88p-tal-mod-record.js`: `[G data]` — `TALMOD` engine-neutral modular house record on `KMODHOUSE` (`kitId: 'talia'`, `lockedSlots: ['frame', 'F.roof', 'arch_family', 'orders']`).
- `extra/88q-tal-mod-parts.js`: `[draw]` — arched window/door, classical order, dome, chhatri & cobalt oculus part drawers (`TALMOD_DRAW`).
- `extra/88r-tal-mod-houses.js`: `[draw]` — `talModDraw` & `VERN.def` registrations (`tal_mod_poor`, `tal_mod_middle`, `tal_mod_rich`, `nv: 8`, seeds `39401..39439`, hollow interiors + `izGraftDraw`).
