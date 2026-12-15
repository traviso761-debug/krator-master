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
| `21-core-delve-xp.js` | `[G data]` | the extraplanar sites' openers: `wheel` and `strike` beside `station-pass`; `wheelState`, `wheelPortal`, `strikePortal`, `slack`, `inSlack` |
| `sites/31-delve-xanadu-xp.js` | `[G data]` | `KDELVE.SITES.xanaduXP()`: the Tethered Storm and the Long Minute (`openworld/xanadu-sphere/PLAN-EXTRAPLANAR-SITES.md`) |
| `22-core-delve-dress.js` | `[G data]` | the dressing (2026-12-15): `DRESS` (what each cell holds, as catalog furniture keys), `SETPIECES`, `dress(site, {dims})`, `keepOut`, `dressAudit`, `registerDress` (below) |
| `test-delve.js` | | `node core/delve/test-delve.js`: every rule with a negative (ktest) |
| `test-delve-dress.js` | | `node core/delve/test-delve-dress.js`: all seven sites dressed and audited, the cargo rule, the keep-outs, each with a negative |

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

## The extraplanar sites' openers (21-core-delve-xp.js)

The owner agreed on 2026-12-14 (`openworld/xanadu-sphere/PLAN-EXTRAPLANAR-SITES.md`, question 1) that extraplanar things may come
through outside the Ancient's Valley at three sites, each by its own opener, and nowhere else: the Begging Bowl (`station-pass`), the
Long Minute (`wheel`: a tear held by the History Monks' time-wheel; `KDELVE.wheelPortal(rate)` gives `shut` wound, `flicker` slack,
`open` stopped) and the Tethered Storm (`strike`: `KDELVE.strikePortal(sched, t)` is `open` for 2 s after each strike of the strike
hazard's own schedule, `KHAZ.strikeAt` in `core/hazard/26-core-hazard-xp.js`). Load order after this module's: `26-core-hazard-xp.js`,
`21-core-delve-xp.js`, `sites/31-delve-xanadu-xp.js`; test `node core/delve/test-delve-xp.js`.

A cell may carry `kept: <who>` (the Long Minute's lodge, leat house, porch and hall, kept by the Order of Longsong): a drawer keeps
its roof on, since someone mends it.

## The dressing (22-core-delve-dress.js)

The owner, 2026-12-15: "build the props and setpieces we need for the ancient ruins". `KDELVE.DRESS[site][cell]` lists what a
cell holds as catalog furniture keys (the catalog's Ancient set `ancients_*`, the ruins' own `anr_*` and the delvers' `dv_*`, staged
in `kits/ancients/furniture/` until the next all-builds rebuild, and the Order's `yuni_order_*`), each laid on a wall, on the floor
or at a set point. `KDELVE.dress(site, {dims})` lays them: wall pieces round the walls from a seeded wall, floor pieces at points
drawn from core/rand on (site, cell, index, try), never inside the keep-outs (`KDELVE.keepOut`: each opening's lane, the hazards with
a body, the guardians' stands, the portal, the finds still drawn as crates). The host passes `dims(key, variant)` from its own catalog
(`KratorFurniture.entryDims` and the piece's `holds.n`), so the data never copies the catalog's sizes; Godot passes its export's.

A piece that `holds` a find carries some of it, at most its cap (the cargo rule): the 24 seeding rockets are three racks of eight,
the 12 opal boules four tanks of three, the Rift plate lies on the plotting table. `res.held` says how much of each find is held; a
host draws a fully held find only in its holders. Six setpieces (`SETPIECES`) are scenes laid from the same records: the last lane
(Gun Prow), the Devisers' cold camp (Sighing Stack), the raided caravan (Kennels), the Historians' cordon (Begging Bowl), the halved
thief (Nowt), the burned party (Tethered Storm). `dressAudit` fails a piece outside its cell, two pieces overlapping, a piece on a
keep-out (unless `pass`: a body under a door), a holder over its cap, holders that do not add up to their find, a setpiece with
nothing laid; `registerDress` puts each piece (`prop`, kind `delve-prop`) and setpiece (`feature`, `delve-setpiece`) in core/tags.

