# The Archmen houses, as built: review (2026-12-13)

`tools/asbuilt` (adapter `archmen`) on `kits/archmen/dist/archmen.html` (`?interiors=1`): the 30 houses of the sheet, 27 of
them lived in (3 abandoned houses have no rooms, their item a `skip`), and the three fixed pieces with rooms (the great
house's hall, the platform shrine's na, the greenstone workshop; `AMFIX.item`, 88q). Each interior is `AMMOD.interior`'s item (a round room
a hut, an oval na a platform room), planned and furnished at its placement by core/engine's `91i-interiors.js` through
core/furnish; xanadu.init.js keeps the sets (classify generic). `FINDINGS.md` lists every finding.

```
python3 tools/asbuilt/asbuilt.py kits/archmen/dist/archmen.html --adapter archmen --out kits/archmen/asbuilt --no-snap --no-png --assert tools/asbuilt/budgets.json
```

## The runs

| | first run | after the fixes |
|---|---|---|
| rooms | 54 | 57 (with the fixed pieces) |
| pieces | 301 | 318 |
| door (not opened) | 1 | 0 |
| reach (cut off) | 1 | 0 |
| height (shell inside) | 3 | 0 |
| height (shorter) | 3 | 0 |
| height (taller) | 49 | 53 |
| door (onto unclaimed) | 15 | 15 |
| unclaimed (enclosed) | 2 | 3 |

Every gated count is 0 (`budgets.json`). Every planned door is cut (`KDOORCUT.archmen`: 57 planned, 57 cut).

## What the first run found, and the fixes

- **The beehive and dome door holes were short on a raised floor.** `amShell` read a door gap's height as an absolute height,
  so a hut on a lake pad (floor 1.04 m) had a hole 0.7 m high behind a full-height leaf. The gap now runs from the profile's
  foot (`src/40-am-kit.js`). The strand and plateau huts' holes were 0.2 m short for the same reason.
- **The beehive rooms ran up into the dome.** The room's top was the dome's height; the dome closes in over the room. The
  record now stops a beehive's or a dome's room where the lining comes within 0.3 m of the room's outline
  (`AMMOD.domeRoomH`, from `AMMOD.DOME_LINE`, the same outline the drawer lathes).

## What stays, and why

- **height (taller), 53**: the room's top is the eave (or, under a dome, where the dome closes in); over it is the open
  thatch of the cone, the cap or the hipped roof, which no room claims. That is the house: the Archmen do not ceil their roofs.
- **door (onto unclaimed), 15**: the compound and tower huts open onto the court, which the eaves overhang; the court is not a
  room record. A court record (outdoor) would clear these.
- **unclaimed (enclosed), 3**: the roof space of the chief's tall cone, the great house's cone and the tower house's loft, over the rooms.
