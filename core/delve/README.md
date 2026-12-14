# core/delve (`KDELVE`): small ruins to go into, as records

A delve site is a small place to explore: a battery, a vent station, a depot, a dish, a works. Its cells (rooms, pits, yards,
shafts), the openings between them, its hazards (core/hazard), its guardians (kits/mechs and kits/extraplanar keys with a role and
a routine), its portals, its finds (items with a mass), and who knows of it. Plain data and pure functions (`[G data]`): a page
draws from the records `KDELVE.register` puts in core/tags; the Godot dungeon framework
(`openworld/xanadu-sphere/handoffs/07-RUINS-DUNGEONS.md`) reads `KDELVE.export`.

Started 2026-12-14 for the guarded ruins of Greater Xanadu (`openworld/xanadu-sphere/PLAN-GUARDED-RUINS.md`; the owner agreed
the proposal's defaults and asked for the build).

| File | Tag | What |
|---|---|---|
| `20-core-delve.js` | `[G data]` | `KDELVE`: `site`, `reach`, `audit`, `register`, `portalState`, `export`; the vocabularies (`OPENINGS`, `ROLES`, `KEYS`, `LIGHTS`, `CELL_KINDS`) |
| `sites/30-delve-xanadu.js` | `[G data]` | `KDELVE.SITES.xanadu()`: the Gun Prow, the Sighing Stack, the Kennels, the Begging Bowl, Nowt |
| `test-delve.js` | | `node core/delve/test-delve.js`: every rule with a negative (ktest) |

Load order: core/rand, core/tags (50, 52), core/biome `37-core-traps.js`, core/hazard `20`, `22-core-hazard-bore.js`,
`25-core-hazard-ancient.js` (the made traps: sentry gun, blast door, fan draught and blades, beam wire, listening spike, cradle
discharge, dust, curing lamp), then this module and its sites.

## The audit's rules

| Rule | Fails when |
|---|---|
| `entrances` | no entrance, or an entrance is a cell inside |
| `openings` | a link's opening is not a drawn kind (no void doorway: every door, hatch, shutter, grille, gate, cage or ladder is drawn; the owner, 2026-12-10) or its state is unknown |
| `reach` | a cell cannot be reached from an entrance |
| `size` | fewer than 3 or more than 8 cells inside (a small ruin: the owner's default, 2026-12-14) |
| `haz-cell`, `tells` | a hazard sits in no cell, has no tell (a sign, fx or sound), a minefield has no sign, or a gun has no warning |
| `guardians`, `feigner` | an unknown key, role or cell; a hunter or feigner without its tell |
| `finds` | no cell, or no mass (the cargo rule: a good is a mass) |
| `portal` | an unknown portal key, opener or cell |
| `content` | no hazard, guardian or find |

## A Station-pass portal

`KDELVE.portalState(alt)` gives `shut` below 10 degrees of the Station's altitude over the site, `flicker` to 30, `open` above.
The altitude is core/atmos's (`sky/89-atmos-e-skymodel.js`, `A.skyStation`). The owner's default (2026-12-14): extraplanar
things may come through outside the Ancient's Valley at the Begging Bowl only, and only while the Station passes.
