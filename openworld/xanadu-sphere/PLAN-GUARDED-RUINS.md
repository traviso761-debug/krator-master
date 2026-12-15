# Guarded Ancient ruins of Greater Xanadu (plan, proposal, 2026-12-14)

Asked 2026-12-14 (the owner): "can we scope 3-5 smaller ancient ruins around Greater Xanadu region that are
trapped/dangerous, and/or guarded by extraplanar entities or robots". This file is the build plan; the proposal, with
the lore and the open questions, is the doc "Guarded Ancient ruins of Greater Xanadu"
(https://claude.ai/artifact/2ypeSZUGSSfKB6FqJkP1D8). The owner agreed every default on 2026-12-14 ("sounds good, go ahead
and build"), so extraplanar visitors outside the Valley are allowed at the Begging Bowl only. Every name is a working name.

## 0. Status

| Step | What | State |
|---|---|---|
| R0 | this plan, the proposal doc | done |
| R1 | `core/delve` (`KDELVE`): the record, the audit, register into core/tags, the export | done: `node core/delve/test-delve.js` 36 |
| R2 | `core/hazard/25-core-hazard-ancient.js`: sentry, blast door, fan, beam wire, listening spike, discharge, dust, curing lamp | done: `test-hazard-ancient.js` 20 |
| R3-R7 | the five sites drawn: ONE `kits/ancients` target `guarded` (`dist/guarded.html`, a row a site) rather than five, from the R1 records | done, first pass: `verify.py dist/guarded.html --assert` passes (core/ruins watches each); what the page simplifies is in `targets/guarded/NOTES.md` |
| R8 | Godot | owed |
| R10 | the dressing (the owner, 2026-12-15): props, the traps' and keepers' dress, setpieces, as core/delve records (`22-core-delve-dress.js`) drawn from the catalog's Ancient set and 40 staged pieces (`kits/ancients/furniture/`) | done: `test-delve-dress.js` 28, `verify.py --assert` passes on both pages |
| R9 | `LORE.md` lines | done (6.13, after the Glaziers) |
| R9 | five `ruin` pins on the scale model; RELICS-SCOPE rows | owed (a map edit edition) |

## 1. The sites

Points are scale model 5.1 pixels (2 km a pixel), heights from `tools/scale-model/smodel/page.py` `heights(D)`, means
from the `tm` raster, read 2026-12-14. None is on the map yet (R9 adds them as `ruin` records).

| Id (proposed) | Name | px | Height | Mean | Neighbours | What it was | Main danger | Guardians |
|---|---|---|---|---|---|---|---|---|
| `gr-gunprow` | the Gun Prow | 890,1572 | 1,515 m | +13 C | Qiblai 79 km SE, the Beacon 84 km NW; the Rift floor ~-2,000 m 3.5 km below to the west | air-defence battery, command bunker, magazine, radar mast | a live minefield on the spur's neck; a sentry gun | `an_trooper` x2 (one the Loader), `an_wasp` x3 on cradles, an `an_mender` keeping the sentry |
| `gr-stack` | the Sighing Stack | 958,1523 | 2,631 m | +7 C | Theodiga 70 km SW along the bore; the Black Ninth's Dry Hollow 85 km | the Theodiga-Stair dead bore's ventilation and pump station; cage shaft ~1.1 km to a mid-bore platform | bad air, the fan's draught, seal doors, the shaft | keepers on their round (`an_mender`, `an_sweeper`, `an_lamplighter`, `an_watcher`), two feigners |
| `gr-kennels` | the Kennels | 1110,1475 | 3,453 m | +3 C | Lasso 54 km W, Bitta 59 km, Stair 66 km | a highway service depot: six charging cradles, a power mast, workshop, parts store | Stalkers home to recharge; listening spikes | `st_harpooner` + `st_blade`, `an_watcher` on the mast, one Stalker under the sand |
| `gr-bowl` | the Begging Bowl | 1170,1600 | 3,791 m | +1 C | Longsong 125 km E; above the Strongbow-Longsong valley road | a 60 m dish that talked to the Station, control block, cable gallery | a portal at the focus while the Station passes | `presence`, `void`, `xp_haloed` on a pass; the Historians' cordon outside |
| `gr-nowt` | Nowt, the Missing Number | 1034,1650 | 2,715 m | +7 C | Laitwal 13 km W, Opal Valley Mines 25 km | an optics works growing photonic opal: clean room, grow tanks, cutting bays | beam tripwires, crush doors, a glass floor, opal dust | `an_lamplighter` (one a feigner), `an_gardener` as a polisher |

Kept clear of: the Black Ninth's Dry Hollow (1038,1552), the Goldclaws' ravine (942,1623) and gold road, Strongbow,
Stair, Hub 01, Theodiga's sealed levels and the Caves of Ice (Xanadu sphere 07's first dungeons,
`handoffs/07-RUINS-DUNGEONS.md`). The owner's rule (2026-12-10): no black void doors or windows; every opening is a
blast door, shutter, grille or pane, open or shut.

## 2. Core adoption (written first, as the README asks)

| Module | Taken for |
|---|---|
| `core/rand` (`KRAND`) | every seeded choice: which mines are live, which keeper is a feigner, the midden's contents, a portal's flicker |
| `core/tags` | every site, room, hazard, guardian, portal and find registered before it is drawn |
| `core/hazard` (`KHAZ`) | `mine`, `trap`, `gas` (pooling, `21-core-hazard-flow.js`), `crush`, `fall`, the bore presets (`22-core-hazard-bore.js`), plus the Ancient presets of R2 |
| `core/ruins` (`KRUINS`) | `watch` on every ruined shell; the harness asserts nothing floats |
| `core/terrain` | `KRUBBLE` (`37c-core-rubble.js`) for scree and fallen stone; carve patches for the rooms cut into rock |
| `core/space` (`KSPACE`) | the guardians' and the hazards' index |
| `core/anomaly` (`KANOM`) | the Bowl's taint and its longer-inside corridor (space), only if the owner says yes to question 1 |
| `core/atmos` | the shared sky; `A.skyStation` (`sky/89-atmos-e-skymodel.js`) gives the Station's altitude for the Bowl's portal |
| `core/cavelight` | the dark inside, the dead cyan strips, the few that still glow |
| `core/door` | every door, hatch and shutter (no voids) |
| `kits/ancients` | the shells (battery, bunker, stack, depot, dish, works), as targets |
| `kits/interiors` | the rooms (`ROOM()`), cut doors counted in `KDOORCUT`; `tools/asbuilt` on each page |
| `kits/mechs` (`KratorMechs`) | the robots and the Stalkers, by key, role and routine |
| `kits/extraplanar` (`KratorExtraplanar`) | the Bowl only |
| `kits/catalog` | finds as cargo (`instantiate_cargo` in Godot): the AA steel by mass, the midden's bales |

## 3. Steps

- **R1 `core/delve` (`KDELVE`, `[G data]`).** A site record keyed by stable ids: `{id, px, entrances, cells: [{id, kind,
  size, light}], links: [{a, b, opening: door|hatch|shutter|grille|cage}], hazards: [KHAZ records], guardians: [{key,
  role, routine, tell, at}], portals: [XP records], finds: [{item, kg, rc, claim}], knows: {tier: [who]}}`.
  `KDELVE.audit(site)`: every cell reachable from an entrance, every opening a drawn kind (no void), every hazard a tell,
  every guardian a known mech key, every find a mass. `node core/delve/test-delve.js` on `tools/ktest.js`, each check
  with a negative. This is the record the Godot dungeon framework (sphere 07) reads.
- **R2 `core/hazard/25-core-hazard-ancient.js` (opt-in).** Presets on kinds the vocabulary has, as the bore file does:
  `KHAZ.minefield(poly, {density, live, seed})` (`mine`, live cells drawn per cell from `KRAND`), `sentry` (`trap`,
  `near` trigger, a sweep cycle with a tell), `blastDoor` (`crush` on a cycle), `fanDraught` (`move.pull` on a cycle),
  `beamWire` (`trap`, a state function a prism turns), `listenSpike` (danger 0, calls guardians), `discharge`. Test
  file beside it.
- **R3 The Gun Prow** (first: built kits only). A `kits/ancients` target `gunprow`: the pits, the bunker, the mast, the
  hangar, the minefield's craters and bone cairn; interiors on `kits/interiors`; the troopers, wasps and mender from
  `KratorMechs`; `verify.py --assert`: mines registered, sentry tell first, doors cut, nothing floats, budgets.
- **R4 The Sighing Stack.** Target `sighstack`: the stack, headframe, fan hall (the fan's draught), pump room, the
  shaft head and the cage (Godot reuses `cliff_lift.gd`); keepers on routines; the departure board.
- **R5 The Kennels.** Target `kennels`: the cradles' roof, the mast, workshop, the midden; the spikes; the buried Stalker;
  the cable trench running east (no Hub 01).
- **R6 Nowt.** Target `nowt`: the pressure door, clean room, glass floor over the tanks (`KRuin` in Godot), the beams
  and prisms, the strips that still glow.
- **R7 The Begging Bowl** (after question 1). Target `bowl`: the dish, the control block, the cordon's seals and watch
  hut; the portal's state from the Station's altitude; the presence, void and Haloed.
- **R8 Godot.** The sphere 07 framework takes the R1 records; captured packs for the shells as the modhouse packs do.
- **R9 Lore and map.** `LORE.md` lines for each site; five `ruin` records on the scale model; rows in
  `core/region/RELICS-SCOPE.md` (tier 2: Stack, Kennels, Nowt; tier 3: Prow, Bowl).

## 4. Owed

- Textures: none new expected (Ancient white render, board-formed concrete, rust, opal from Opal Valley's sets). A
  matte bone-grey set for the extraplanar things is already noted in `kits/extraplanar/PLAN.md` section 8.
- Xanadui forms of the names once the English is settled (`tools/names/tongues/xanadui.py`).
